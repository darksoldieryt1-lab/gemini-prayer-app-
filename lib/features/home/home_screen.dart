import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import '../../core/models/models.dart';
import '../../core/providers/app_provider.dart';
import '../../core/theme/app_theme.dart';
import '../hadith/hadith_list_ad.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenHadith;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenStreak;

  const HomeScreen({
    super.key,
    required this.onOpenHadith,
    required this.onOpenSettings,
    required this.onOpenStreak,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  PrayerKey _nextPrayer(PrayerSchedule? schedule) {
    if (schedule == null) return PrayerKey.fajr;
    for (final k in PrayerKey.values) {
      final t = schedule.times[k];
      if (t != null && t.isAfter(_now)) return k;
    }
    return PrayerKey.fajr;
  }

  String _formatRemaining(PrayerSchedule? schedule, PrayerKey next) {
    final t = schedule?.times[next];
    if (t == null) return '--:--:--';
    final target = t.isAfter(_now) ? t : t.add(const Duration(days: 1));
    final diff = target.difference(_now);
    final h = diff.inHours.toString().padLeft(2, '0');
    final m = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final s = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final strings = p.strings;
    final hadith = p.dailyHadith;
    final schedule = p.schedule;
    final next = _nextPrayer(schedule);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final perms = p.permissions;

    return RefreshIndicator(
      color: AppTheme.emerald,
      onRefresh: p.refreshPrayerTimes,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        children: [
          // Top Greeting + Location Chip
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.greeting,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      strings.subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isDark ? AppTheme.mutedDark : AppTheme.mutedLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: p.detectLocationAndLanguage,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? const Color(0xFF213A34) : const Color(0xFFE3EAE6),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 16, color: AppTheme.emerald),
                      const SizedBox(width: 4),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 110),
                        child: Text(
                          p.settings.locationLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Top Daily Hadith Banner
          InkWell(
            onTap: widget.onOpenHadith,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? const Color(0xFF213A34) : const Color(0xFFE6ECE8),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.gold.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.menu_book_rounded,
                        color: AppTheme.gold, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${strings.hadithOfTheDay}  •  ${hadith.bookName} ${hadith.number}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: AppTheme.gold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hadith.arabic,
                          textDirection: TextDirection.rtl,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.amiri(
                            fontSize: 17,
                            height: 1.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppTheme.emeraldDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hadith.translation,
                          textDirection: RegExp(r'[\u0600-\u06FF]').hasMatch(hadith.translation)
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark ? AppTheme.mutedDark : AppTheme.mutedLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      size: 14, color: AppTheme.gold),
                ],
              ),
            ),
          ),

          HadithListAd(hadithId: 'daily-${p.dailyHadith.id}'),
          const SizedBox(height: 10),

          // Hero Next Prayer Card (Exact Mosque Photo Theme)
          Container(
            height: 205,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: AppTheme.emeraldDark,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/prayer-mosque.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        AppTheme.emeraldDark.withValues(alpha: 0.94),
                        AppTheme.emerald.withValues(alpha: 0.72),
                        AppTheme.emeraldDark.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppTheme.gold,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${strings.nextPrayer}  •  ${p.settings.tradition == Tradition.shia ? "SHIA (JAFARI)" : "SUNNI"}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            DateFormat('MMM d').format(_now),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        next.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.schedule_rounded,
                              size: 16, color: AppTheme.gold),
                          const SizedBox(width: 6),
                          Text(
                            '${_formatRemaining(schedule, next)} remaining',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              schedule?.hijriDate ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: widget.onOpenSettings,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black.withValues(alpha: 0.35),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: const BorderSide(color: Colors.white24),
                              ),
                            ),
                            icon: const Icon(Icons.alarm_rounded, size: 15),
                            label: const Text('Reminders',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (perms != null && !perms.allAlarmChecksReady) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.gold.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.gold.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.battery_alert_rounded, color: AppTheme.gold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Enable exact alarm & remove battery restrictions so Azan rings when app is closed.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white : AppTheme.emeraldDark,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await p.permissionService.fixNextMissingRestriction();
                      await p.refreshPermissions();
                    },
                    child: const Text('Fix'),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Prayer Times',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              TextButton.icon(
                onPressed: widget.onOpenSettings,
                icon: const Icon(Icons.tune_rounded, size: 16),
                label: const Text('Adjust ±90m'),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // 6 Prayer Times Grid (Fajr, Sunrise optional, Dhuhr, Asr, Maghrib, Isha)
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.25,
            children: PrayerKey.values.map((key) {
              final dt = schedule?.times[key];
              final timeStr = dt != null ? DateFormat('h:mm a').format(dt) : '--:--';
              final isNext = key == next;
              final enabled = p.settings.alarmsEnabled[key] ?? false;

              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isNext
                      ? AppTheme.emerald.withValues(alpha: isDark ? 0.35 : 0.1)
                      : (isDark ? AppTheme.darkCard : Colors.white),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isNext
                        ? AppTheme.emerald
                        : (isDark
                            ? const Color(0xFF213A34)
                            : const Color(0xFFE6ECE8)),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          key.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isNext
                                ? AppTheme.emerald
                                : (isDark ? Colors.white70 : AppTheme.mutedLight),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          enabled
                              ? Icons.notifications_active_rounded
                              : Icons.notifications_off_outlined,
                          size: 12,
                          color: enabled ? AppTheme.gold : Colors.grey,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      timeStr,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 14),

          // Quick Streak Summary Card
          InkWell(
            onTap: widget.onOpenStreak,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? const Color(0xFF213A34) : const Color(0xFFE6ECE8),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_fire_department_rounded,
                      color: AppTheme.gold, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Namaz Streak: ${p.streakCount} day${p.streakCount == 1 ? "" : "s"}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        Text(
                          '${p.todayCompletedPrayers.length}/5 prayers verified today',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppTheme.mutedDark : AppTheme.mutedLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
