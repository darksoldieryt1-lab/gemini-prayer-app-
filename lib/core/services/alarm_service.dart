import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../localization/app_localizations.dart';
import '../models/models.dart';

class AlarmService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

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
    await _plugin.cancelAll();

    final strings = AppStrings(settings.languageCode);
    final now = DateTime.now();

    const prayerChannel = AndroidNotificationDetails(
      'azan_alarm_v2',
      'Prayer Azan Alarms',
      channelDescription: 'Exact prayer time alarms with custom Azan sound',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('custom_azan'),
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      ongoing: false,
      autoCancel: true,
    );

    const details = NotificationDetails(android: prayerChannel);

    int id = 100;
    for (final key in PrayerKey.values) {
      id++;
      if (!(settings.alarmsEnabled[key] ?? false)) continue;
      final t = schedule.times[key];
      if (t == null) continue;
      final target = t.isAfter(now) ? t : t.add(const Duration(days: 1));
      try {
        await _plugin.zonedSchedule(
          id,
          '${key.label} Time',
          'It is time for ${key.label} (${settings.locationLabel})',
          tz.TZDateTime.from(target, tz.local),
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (_) {}
    }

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

  Future<void> showTestAzan() async {
    await requestPermission();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'azan_alarm_v2',
        'Prayer Azan Alarms',
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('custom_azan'),
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      ),
    );
    await _plugin.show(
      999,
      'Azan Alarm Test',
      'Your background Azan alarm channel is ready.',
      details,
    );
  }
}
