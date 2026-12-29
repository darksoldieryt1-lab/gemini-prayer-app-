import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class StorageService {
  static const _settingsKey = 'mpt_settings_v1';
  static const _scheduleKey = 'mpt_schedule_v1';
  static const _bookmarksKey = 'mpt_bookmarks_v1';
  static const _streakCountKey = 'mpt_streak_count_v1';
  static const _bestStreakKey = 'mpt_best_streak_v1';
  static const _brokenStreakKey = 'mpt_broken_streak_v1';
  static const _lastCompletedDayKey = 'mpt_last_completed_day_v1';
  static const _todayPrayersKey = 'mpt_today_prayers_v1';
  static const _historyKey = 'mpt_history_v1';
  static const _hashesKey = 'mpt_photo_hashes_v1';
  static const _retriesKey = 'mpt_retries_v1';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  AppSettings loadSettings() {
    final raw = _prefs.getString(_settingsKey);
    if (raw == null) return AppSettings.defaults();
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return AppSettings.defaults();
    }
  }

  Future<void> saveSettings(AppSettings s) async {
    await _prefs.setString(_settingsKey, jsonEncode(s.toJson()));
  }

  Map<String, dynamic> loadDays() {
    try {
      return jsonDecode(_prefs.getString('mpt_days_v1') ?? '{}') as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<void> saveDays(Map<String, dynamic> value) async {
    await _prefs.setString('mpt_days_v1', jsonEncode(value));
  }

  PrayerSchedule? loadCachedSchedule() {
    final raw = _prefs.getString(_scheduleKey);
    if (raw == null) return null;
    try {
      return PrayerSchedule.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCachedSchedule(PrayerSchedule schedule) async {
    await _prefs.setString(_scheduleKey, jsonEncode(schedule.toJson()));
  }

  List<String> loadBookmarks() => _prefs.getStringList(_bookmarksKey) ?? [];

  Future<void> saveBookmarks(List<String> ids) async {
    await _prefs.setStringList(_bookmarksKey, ids);
  }

  int get streakCount => _prefs.getInt(_streakCountKey) ?? 0;
  set streakCount(int v) => _prefs.setInt(_streakCountKey, v);

  int get bestStreak => _prefs.getInt(_bestStreakKey) ?? 0;
  set bestStreak(int v) => _prefs.setInt(_bestStreakKey, v);

  int get brokenStreakBackup => _prefs.getInt(_brokenStreakKey) ?? 0;
  set brokenStreakBackup(int v) => _prefs.setInt(_brokenStreakKey, v);

  String get lastCompletedDay => _prefs.getString(_lastCompletedDayKey) ?? '';
  set lastCompletedDay(String v) => _prefs.setString(_lastCompletedDayKey, v);

  Map<String, List<String>> loadHistory() {
    final raw = _prefs.getString(_historyKey);
    if (raw == null) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map.map((k, v) => MapEntry(k, List<String>.from(v as List)));
    } catch (_) {
      return {};
    }
  }

  Future<void> saveHistory(Map<String, List<String>> history) async {
    await _prefs.setString(_historyKey, jsonEncode(history));
  }

  List<String> loadTodayPrayers(String dayKey) {
    final raw = _prefs.getString(_todayPrayersKey);
    if (raw == null) return [];
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      if (map['day'] != dayKey) return [];
      return List<String>.from(map['prayers'] as List);
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTodayPrayers(String dayKey, List<String> prayers) async {
    await _prefs.setString(
      _todayPrayersKey,
      jsonEncode({'day': dayKey, 'prayers': prayers}),
    );
  }

  List<String> loadPhotoHashes() => _prefs.getStringList(_hashesKey) ?? [];

  Future<void> addPhotoHash(String hash) async {
    final list = loadPhotoHashes();
    if (!list.contains(hash)) {
      list.add(hash);
      if (list.length > 200) list.removeAt(0);
      await _prefs.setStringList(_hashesKey, list);
    }
  }

  int getRetries(String daySlotKey) {
    final raw = _prefs.getString(_retriesKey);
    if (raw == null) return 0;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map[daySlotKey] as int? ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> incrementRetries(String daySlotKey) async {
    final raw = _prefs.getString(_retriesKey);
    Map<String, dynamic> map = {};
    if (raw != null) {
      try {
        map = jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {}
    }
    map[daySlotKey] = (map[daySlotKey] as int? ?? 0) + 1;
    await _prefs.setString(_retriesKey, jsonEncode(map));
  }
}
