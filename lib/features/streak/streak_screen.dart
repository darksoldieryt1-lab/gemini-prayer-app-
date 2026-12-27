import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/models/models.dart';
import '../../core/providers/app_provider.dart';
import '../../core/services/ad_service.dart';
import '../../core/theme/app_theme.dart';

class StreakScreen extends StatefulWidget {
  const StreakScreen({super.key});

  @override
  State<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends State<StreakScreen> {
  final ImagePicker _picker = ImagePicker();
  PrayerKey? _verifying;
  String? _statusMessage;
  bool _revivingAd = false;

  Future<void> _captureAndVerify(PrayerKey prayer) async {
    if (_verifying != null) return;
    final p = context.read<AppProvider>();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    // Camera permission is needed only for the camera option
    if (source == ImageSource.camera) {
      final allowed = await p.permissionService.requestCameraOnlyForStreak();
      if (!allowed) {
        setState(() => _statusMessage = 'Camera permission is needed to take a photo.');
        return;
      }
    }

    XFile? photo;
    try {
      photo = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 85);
    } catch (_) {
      if (mounted) setState(() => _statusMessage = 'Could not open the photo.');
    }
    if (photo == null || !mounted) return;

    setState(() {
      _verifying = prayer;
      _statusMessage = 'Verifying photo...';
    });

    VerificationResult result;
    try {
      result = await p.submitPrayerPhoto(prayer, photo.path);
    } catch (_) {
      result = const VerificationResult(
          valid: false, category: 'error', reason: 'Something went wrong. Please try again.');
    }
    if (!mounted) return;
    setState(() {
      _verifying = null;
      _statusMessage = result.valid
          ? '${prayer.label} verified! ${result.reason}'
          : 'Rejected: ${result.reason}';
    });
  }

  void _onRevivePressed() {
    final p = context.read<AppProvider>();
    setState(() => _revivingAd = true);
    AdService.showStreakReviveRewardedAd(
      onRewardEarned: () {
        p.reviveStreakFromAd();
        if (mounted) {
          setState(() {
            _revivingAd = false;
            _statusMessage = 'Streak revived successfully!';
          });
          showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              icon: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: const Icon(Icons.local_fire_department_rounded,
                    size: 72, color: AppTheme.gold),
              ),
              title: const Text('Streak revived!'),
              content: Text('Your ${p.streakCount} day streak is back.',
                  textAlign: TextAlign.center),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
              ],
            ),
          );
        }
      },
      onFailed: (msg) {
        if (mounted) {
          setState(() {
            _revivingAd = false;
            _statusMessage = msg;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final completed = p.todayCompletedPrayers;
    final obligatory = PrayerKey.values.where((k) => k.isObligatory).toList();
    final progress = completed.length / 5.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const Text(
          'Namaz Streak',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),

        // Big Streak Progress Ring Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
            Row(
              children: [
                SizedBox(
                  width: 96,
                  height: 96,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: progress),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) => SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: v,
                            strokeWidth: 9,
                            backgroundColor: AppTheme.emerald.withValues(alpha: 0.14),
                            valueColor: const AlwaysStoppedAnimation(AppTheme.gold),
                          ),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${completed.length}/5',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800),
                          ),
                          const Text('today', style: TextStyle(fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.local_fire_department_rounded,
                              color: AppTheme.gold),
                          const SizedBox(width: 4),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 500),
                            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                            child: Text(
                              '${p.streakCount} Day Streak',
                              key: ValueKey(p.streakCount),
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('Best Streak: ${p.bestStreak} days'),
                      const SizedBox(height: 6),
                      Text(
                        'Complete all 5 prayers in a day for +1 streak. Missing even 1 breaks the streak.',
                        style: TextStyle(
                            fontSize: 11.5, color: Theme.of(context).hintColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: Text(
                completed.length >= 5
                    ? '5/5 Completed ✅ May Allah accept your prayers.'
                    : const [
                        'One prayer at a time.',
                        'Keep going!',
                        "You're building consistency.",
                        'May Allah accept your prayers.',
                        'Keep going! Only one left.',
                      ][completed.length],
                key: ValueKey(completed.length),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 12),
            _ReviveButton(
              enabled: p.canReviveStreak && !_revivingAd,
              label: _revivingAd ? 'Loading ad...' : p.strings.reviveStreak,
              onPressed: _onRevivePressed,
            ),
            if (!p.canReviveStreak)
              const Text('Available only if your streak is lost.',
                  style: TextStyle(fontSize: 11)),
            ]),
          ),
        ),

        if (_statusMessage != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.emerald.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(_statusMessage!, style: const TextStyle(fontSize: 13)),
          ),
        ],

        const SizedBox(height: 14),

        // Privacy Note
        Row(
          children: [
            const Icon(Icons.lock_outline_rounded, size: 16, color: AppTheme.emerald),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                p.strings.privacyNote,
                style: TextStyle(fontSize: 11.5, color: Theme.of(context).hintColor),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // 5 Prayer Verification Slots
        ...obligatory.map((prayer) {
          final done = completed.contains(prayer.name);
          final busy = _verifying == prayer;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: done
                    ? AppTheme.emerald
                    : AppTheme.emerald.withValues(alpha: 0.12),
                child: Icon(
                  done ? Icons.check_rounded : Icons.camera_alt_outlined,
                  color: done ? Colors.white : AppTheme.emerald,
                ),
              ),
              title: Text(
                prayer.label,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                done
                    ? 'Verified today'
                    : 'Add a janamaz or mosque photo',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: done ? Colors.grey : AppTheme.emerald,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: done ? null : () => _captureAndVerify(prayer),
                      child: Text(done ? 'Done' : 'Verify'),
                    ),
            ),
          );
        }),

        const SizedBox(height: 14),
        const Text(
          'Last 7 Days',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (i) {
            final d = DateTime.now().subtract(Duration(days: 6 - i));
            final key = DateFormat('yyyy-MM-dd').format(d);
            final count = (p.history[key] ?? []).length;
            final full = count == 5;
            return Column(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: full
                        ? AppTheme.emerald
                        : (count > 0
                            ? AppTheme.gold.withValues(alpha: 0.35)
                            : Colors.grey.withValues(alpha: 0.2)),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: full ? Colors.white : null,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(DateFormat('E').format(d),
                    style: const TextStyle(fontSize: 11)),
              ],
            );
          }),
        ),
      ],
    );
  }
}

/// Pulses only while it can be tapped, so it costs no battery otherwise
class _ReviveButton extends StatefulWidget {
  final bool enabled;
  final String label;
  final VoidCallback onPressed;
  const _ReviveButton(
      {required this.enabled, required this.label, required this.onPressed});

  @override
  State<_ReviveButton> createState() => _ReviveButtonState();
}

class _ReviveButtonState extends State<_ReviveButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(seconds: 1));

  void _sync() {
    if (widget.enabled) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse.reset();
    }
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_ReviveButton old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, child) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: widget.enabled
              ? [
                  BoxShadow(
                      color: color.withValues(alpha: 0.25 + 0.35 * _pulse.value),
                      blurRadius: 6 + 12 * _pulse.value)
                ]
              : const [],
        ),
        child: child,
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: widget.enabled ? widget.onPressed : null,
          icon: const Icon(Icons.play_circle_fill_rounded),
          label: Text(widget.label),
        ),
      ),
    );
  }
}
