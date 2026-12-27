import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../localization/app_localizations.dart';
import '../models/models.dart';
import '../services/alarm_service.dart';
import '../services/hadith_service.dart';
import '../services/permission_service.dart';
import '../services/prayer_service.dart';
import '../services/storage_service.dart';
import '../services/vision_service.dart';

class AppProvider extends ChangeNotifier {
  final StorageService storage = StorageService();
  final PrayerService prayerService = PrayerService();
  final HadithService hadithService = HadithService();
  final AlarmService alarmService = AlarmService();
  final PermissionService permissionService = PermissionService();
  final VisionService visionService = VisionService();

  AppSettings settings = AppSettings.defaults();
  PrayerSchedule? schedule;
  List<String> bookmarks = [];
  List<String> todayCompletedPrayers = [];
  Map<String, List<String>> history = {};
  PermissionStatusSnapshot? permissions;

  bool loadingPrayer = false;
  String? errorMsg;

  AppStrings get strings => AppStrings(settings.languageCode);
  HadithItem? _daily;
  String _dailyKey = '';
  HadithItem get dailyHadith => _daily ?? hadithService.getDailyHadith();

  String get _hadithLanguage => settings.onboardingDone
      ? settings.languageCode
      : PlatformDispatcher.instance.locale.languageCode;

  Future<void> loadDailyHadith() async {
    final key = '$todayKey-$_hadithLanguage';
    if (key == _dailyKey) return;
    _dailyKey = key;
    final item = await hadithService.fetchDaily(todayKey, _hadithLanguage);
    if (item == null) {
      _dailyKey = ''; // retry later
    } else {
      _daily = item;
      notifyListeners();
    }
  }

  /// Handles a new day while the app stays open
  void syncDay() {
    todayCompletedPrayers = storage.loadTodayPrayers(todayKey);
    _checkStreakRollover();
    notifyListeners();
    loadDailyHadith();
  }

  String get todayKey => DateFormat('yyyy-MM-dd').format(DateTime.now());

  int get streakCount => storage.streakCount;
  int get bestStreak => storage.bestStreak;
  bool get canReviveStreak =>
      storage.streakCount == 0 && storage.brokenStreakBackup > 0;

  Future<void> init() async {
    await storage.init();
    settings = storage.loadSettings();
    schedule = storage.loadCachedSchedule();
    bookmarks = storage.loadBookmarks();
    history = storage.loadHistory();
    todayCompletedPrayers = storage.loadTodayPrayers(todayKey);
    _checkStreakRollover();
    notifyListeners();
    loadDailyHadith();

    await alarmService.init();
    await refreshPermissions();
    await refreshPrayerTimes();
  }

  void _checkStreakRollover() {
    final yesterdayKey = DateFormat('yyyy-MM-dd')
        .format(DateTime.now().subtract(const Duration(days: 1)));
    final lastDay = storage.lastCompletedDay;
    if (lastDay.isNotEmpty &&
        lastDay != todayKey &&
        lastDay != yesterdayKey &&
        storage.streakCount > 0) {
      // Missed at least one full day -> break streak & save backup for Rewarded Revive
      storage.brokenStreakBackup = storage.streakCount;
      storage.streakCount = 0;
    }
  }

  Future<void> refreshPermissions() async {
    permissions = await permissionService.checkAll();
    notifyListeners();
  }

  Future<void> detectLocationAndLanguage() async {
    loadingPrayer = true;
    notifyListeners();
    try {
      final loc = await prayerService.detectLocation();
      if (loc != null) {
        String lang = settings.languageCode;
        if (!settings.onboardingDone && loc.countryCode.isNotEmpty) {
          lang = AppConstants.countryToLanguage[loc.countryCode] ?? 'en';
        }
        settings = settings.copyWith(
          latitude: loc.latitude,
          longitude: loc.longitude,
          locationLabel: loc.label,
          languageCode: lang,
          onboardingDone: true,
        );
        await storage.saveSettings(settings);
      }
      await refreshPrayerTimes();
    } catch (e) {
      errorMsg = e.toString();
    } finally {
      loadingPrayer = false;
      notifyListeners();
    }
  }

  Future<void> refreshPrayerTimes() async {
    loadingPrayer = true;
    errorMsg = null;
    notifyListeners();
    try {
      final fetched = await prayerService.fetchSchedule(settings);
      schedule = fetched;
      await storage.saveCachedSchedule(fetched);
      await alarmService.scheduleAllAlarms(schedule: fetched, settings: settings);
    } catch (e) {
      errorMsg = 'Offline mode: showing cached prayer times.';
    } finally {
      loadingPrayer = false;
      notifyListeners();
    }
  }

  Future<void> updateSettings(AppSettings updated, {bool refetch = false}) async {
    settings = updated;
    await storage.saveSettings(settings);
    notifyListeners();
    loadDailyHadith();
    if (refetch) {
      await refreshPrayerTimes();
    } else if (schedule != null) {
      await alarmService.scheduleAllAlarms(schedule: schedule!, settings: settings);
    }
  }

  Future<void> toggleBookmark(String hadithId) async {
    if (bookmarks.contains(hadithId)) {
      bookmarks.remove(hadithId);
    } else {
      bookmarks.add(hadithId);
    }
    await storage.saveBookmarks(bookmarks);
    notifyListeners();
  }

  Future<VerificationResult> submitPrayerPhoto(
      PrayerKey prayer, String imagePath) async {
    syncDay();
    final slotKey = '$todayKey-${prayer.name}';
    if (storage.getRetries(slotKey) >= 3) {
      return const VerificationResult(
        valid: false,
        category: 'limit',
        reason: 'Max 3 verification attempts reached for this prayer today.',
      );
    }

    // Reward protection uses prayer history and time, never the image itself
    if (todayCompletedPrayers.contains(prayer.name)) {
      return const VerificationResult(
        valid: false,
        category: 'limit',
        reason: 'This prayer is already verified today.',
      );
    }
    final startsAt = schedule?.times[prayer];
    if (startsAt != null) {
      final now = DateTime.now();
      final todayStart =
          DateTime(now.year, now.month, now.day, startsAt.hour, startsAt.minute);
      if (now.isBefore(todayStart)) {
        return VerificationResult(
          valid: false,
          category: 'limit',
          reason: '${prayer.label} time has not started yet.',
        );
      }
    }

    final bytes = await visionService.compressPhoto(imagePath);
    final result = await visionService.verifyPrayerPhoto(bytes);
    // Service and network failures do not use up an attempt
    if (result.category != 'error' && result.category != 'timeout') {
      await storage.incrementRetries(slotKey);
    }
    if (result.valid) {
      if (!todayCompletedPrayers.contains(prayer.name)) {
        todayCompletedPrayers.add(prayer.name);
        await storage.saveTodayPrayers(todayKey, todayCompletedPrayers);
        history[todayKey] = List<String>.from(todayCompletedPrayers);
        await storage.saveHistory(history);

        if (todayCompletedPrayers.length == 5 &&
            storage.lastCompletedDay != todayKey) {
          storage.streakCount = storage.streakCount + 1;
          storage.brokenStreakBackup = 0;
          storage.lastCompletedDay = todayKey;
          if (storage.streakCount > storage.bestStreak) {
            storage.bestStreak = storage.streakCount;
          }
        }
        notifyListeners();
      }
    }
    return result;
  }

  void reviveStreakFromAd() {
    if (storage.brokenStreakBackup > 0) {
      storage.streakCount = storage.brokenStreakBackup;
      storage.brokenStreakBackup = 0;
      storage.lastCompletedDay = DateFormat('yyyy-MM-dd')
          .format(DateTime.now().subtract(const Duration(days: 1)));
      notifyListeners();
    }
  }
}
