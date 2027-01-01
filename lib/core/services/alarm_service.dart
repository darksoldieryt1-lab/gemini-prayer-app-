import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../localization/app_localizations.dart';
import '../models/models.dart';

class AlarmService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static const _system = MethodChannel('com.muslimprayertimes.app/system');
  bool _initialized = false;

  /// Today and the coming days, used for offline scheduling
  List<PrayerSchedule> upcoming = [];

  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  Future<void> requestPermission() async {
    await init();
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> scheduleAllAlarms({
    required PrayerSchedule schedule,
    required AppSettings settings,
  }) async {
    await init();
    await _plugin.cancel(500); // hadith reminder only, keeps the countdown in place

    final strings = AppStrings(settings.languageCode);
    final now = DateTime.now();

    const messages = {
      'fajr': 'Prayer is better than sleep. Begin your day with Fajr.',
      'dhuhr': 'Pause your work and pray Dhuhr.',
      'asr': 'Do not let the afternoon pass without Asr.',
      'maghrib': 'The sun has set. It is time for Maghrib.',
      'isha': 'End your day in peace with Isha.',
    };
    final alarms = <Map<String, Object>>[];
    final days = upcoming.isEmpty ? [schedule] : upcoming;
    final countdown = <Map<String, Object>>[];
    for (final day in days) {
      for (final key in PrayerKey.values) {
        final t = day.times[key];
        if (t == null) continue;
        if (key != PrayerKey.sunrise) {
          countdown.add({'name': key.label, 'at': t.millisecondsSinceEpoch});
        }
        if (!(settings.alarmsEnabled[key] ?? false)) continue;
        alarms.add({
          'id': 101 + key.index,
          'at': t.millisecondsSinceEpoch,
          'title': '${key.label} Prayer Time',
          'body': messages[key.label.toLowerCase()] ?? 'It is time for ${key.label}.',
        });
      }
    }
    await _system.invokeMethod('scheduleAzan', jsonEncode(alarms));
    await _system.invokeMethod('nextPrayer', jsonEncode(countdown));

    // Daily Hadith Reminder Notification in selected/location language
    if (settings.dailyHadithEnabled) {
      final hadithTime = DateTime(
        now.year,
        now.month,
        now.day,
        settings.dailyHadithHour,
        settings.dailyHadithMinute,
      );
      final target = hadithTime.isAfter(now)
          ? hadithTime
          : hadithTime.add(const Duration(days: 1));

      const hadithDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_hadith_channel',
          'Daily Hadith Reminder',
          channelDescription: 'Daily reminder to read Hadith of the Day',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

      try {
        await _plugin.zonedSchedule(
          500,
          strings.dailyHadithNotificationTitle,
          strings.dailyHadithNotificationBody,
          tz.TZDateTime.from(target, tz.local),
          hadithDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (_) {}
    }
  }

  /// Starts the test Azan, or stops any Azan that is playing
  Future<void> showTestAzan() async {
    await requestPermission();
    await _system.invokeMethod('testAzan');
  }
}
