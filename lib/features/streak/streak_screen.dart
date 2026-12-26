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

    final photo = await _picker.pickImage(source: source, imageQuality: 75);
    if (photo == null) return;

    setState(() {
      _verifying = prayer;
      _statusMessage = 'Verifying photo (max 10s)...';
    });

    final result = await p.submitPrayerPhoto(prayer, photo.path);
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
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  height: 96,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 9,
                        backgroundColor: AppTheme.emerald.withValues(alpha: 0.14),
                        valueColor: const AlwaysStoppedAnimation(AppTheme.gold),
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
                          Text(
                            '${p.streakCount} Day Streak',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800),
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
          ),
        ),

        if (p.canReviveStreak) ...[
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.gold,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: _revivingAd ? null : _onRevivePressed,
            icon: const Icon(Icons.play_circle_fill_rounded),
            label: Text(
              _revivingAd ? 'Loading ad...' : p.strings.reviveStreak,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],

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
