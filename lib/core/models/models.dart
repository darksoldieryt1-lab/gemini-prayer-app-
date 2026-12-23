enum PrayerKey { fajr, sunrise, dhuhr, asr, maghrib, isha }

extension PrayerKeyExt on PrayerKey {
  String get label {
    switch (this) {
      case PrayerKey.fajr:
        return 'Fajr';
      case PrayerKey.sunrise:
        return 'Sunrise';
      case PrayerKey.dhuhr:
        return 'Dhuhr';
      case PrayerKey.asr:
        return 'Asr';
      case PrayerKey.maghrib:
        return 'Maghrib';
      case PrayerKey.isha:
        return 'Isha';
    }
  }

  bool get isObligatory => this != PrayerKey.sunrise;
}

enum Tradition { sunni, shia }

class PrayerSchedule {
  final String dateKey;
  final Map<PrayerKey, DateTime> times;
  final String hijriDate;
  final String locationLabel;

  PrayerSchedule({
    required this.dateKey,
    required this.times,
    required this.hijriDate,
    required this.locationLabel,
  });

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'hijriDate': hijriDate,
        'locationLabel': locationLabel,
        'times': times.map((k, v) => MapEntry(k.name, v.toIso8601String())),
      };

  factory PrayerSchedule.fromJson(Map<String, dynamic> json) {
    final raw = (json['times'] as Map<String, dynamic>);
    final map = <PrayerKey, DateTime>{};
    for (final key in PrayerKey.values) {
      if (raw[key.name] != null) {
        map[key] = DateTime.parse(raw[key.name] as String);
      }
    }
    return PrayerSchedule(
      dateKey: json['dateKey'] as String? ?? '',
      hijriDate: json['hijriDate'] as String? ?? '',
      locationLabel: json['locationLabel'] as String? ?? 'Unknown location',
      times: map,
    );
  }
}

class HadithItem {
  final String id;
  final String bookId;
  final String bookName;
  final int number;
  final String arabic;
  final String translation;

  const HadithItem({
    required this.id,
    required this.bookId,
    required this.bookName,
    required this.number,
    required this.arabic,
    required this.translation,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookId': bookId,
        'bookName': bookName,
        'number': number,
        'arabic': arabic,
        'translation': translation,
      };

  factory HadithItem.fromJson(Map<String, dynamic> json) => HadithItem(
        id: json['id'] as String? ?? '',
        bookId: json['bookId'] as String? ?? 'bukhari',
        bookName: json['bookName'] as String? ?? 'Hadith',
        number: json['number'] as int? ?? 1,
        arabic: json['arabic'] as String? ?? '',
        translation: json['translation'] as String? ?? '',
      );
}

class GuideStep {
  final String title;
  final String description;
  final String arabic;
  final String transliteration;
  final String translation;

  const GuideStep({
    required this.title,
    required this.description,
    this.arabic = '',
    this.transliteration = '',
    this.translation = '',
  });
}

class AppSettings {
  final String languageCode;
  final bool darkMode;
  final Tradition tradition;
  final int calculationMethod;
  final int asrSchool; // 0 = Shafi, 1 = Hanafi (ignored for Shia method 0/7)
  final Map<PrayerKey, bool> alarmsEnabled;
  final Map<PrayerKey, int> offsets; // -90 to +90 minutes
  final int dailyHadithHour;
  final int dailyHadithMinute;
  final bool dailyHadithEnabled;
  final double? latitude;
  final double? longitude;
  final String locationLabel;
  final bool onboardingDone;

  AppSettings({
    required this.languageCode,
    required this.darkMode,
    required this.tradition,
    required this.calculationMethod,
    required this.asrSchool,
    required this.alarmsEnabled,
    required this.offsets,
    required this.dailyHadithHour,
    required this.dailyHadithMinute,
    required this.dailyHadithEnabled,
    this.latitude,
    this.longitude,
    required this.locationLabel,
    required this.onboardingDone,
  });

  factory AppSettings.defaults() => AppSettings(
        languageCode: 'en',
        darkMode: false,
        tradition: Tradition.sunni,
        calculationMethod: 1, // Karachi default
        asrSchool: 1, // Hanafi default
        alarmsEnabled: {
          PrayerKey.fajr: true,
          PrayerKey.sunrise: false, // 6th alarm optional!
          PrayerKey.dhuhr: true,
          PrayerKey.asr: true,
          PrayerKey.maghrib: true,
          PrayerKey.isha: true,
        },
        offsets: {for (final k in PrayerKey.values) k: 0},
        dailyHadithHour: 9,
        dailyHadithMinute: 0,
        dailyHadithEnabled: true,
        latitude: 31.5204,
        longitude: 74.3587,
        locationLabel: 'Lahore, Pakistan',
        onboardingDone: false,
      );

  AppSettings copyWith({
    String? languageCode,
    bool? darkMode,
    Tradition? tradition,
    int? calculationMethod,
    int? asrSchool,
    Map<PrayerKey, bool>? alarmsEnabled,
    Map<PrayerKey, int>? offsets,
    int? dailyHadithHour,
    int? dailyHadithMinute,
    bool? dailyHadithEnabled,
    double? latitude,
    double? longitude,
    String? locationLabel,
    bool? onboardingDone,
  }) =>
      AppSettings(
        languageCode: languageCode ?? this.languageCode,
        darkMode: darkMode ?? this.darkMode,
        tradition: tradition ?? this.tradition,
        calculationMethod: calculationMethod ?? this.calculationMethod,
        asrSchool: asrSchool ?? this.asrSchool,
        alarmsEnabled: alarmsEnabled ?? Map<PrayerKey, bool>.from(this.alarmsEnabled),
        offsets: offsets ?? Map<PrayerKey, int>.from(this.offsets),
        dailyHadithHour: dailyHadithHour ?? this.dailyHadithHour,
        dailyHadithMinute: dailyHadithMinute ?? this.dailyHadithMinute,
        dailyHadithEnabled: dailyHadithEnabled ?? this.dailyHadithEnabled,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        locationLabel: locationLabel ?? this.locationLabel,
        onboardingDone: onboardingDone ?? this.onboardingDone,
      );

  Map<String, dynamic> toJson() => {
        'languageCode': languageCode,
        'darkMode': darkMode,
        'tradition': tradition.name,
        'calculationMethod': calculationMethod,
        'asrSchool': asrSchool,
        'alarmsEnabled': alarmsEnabled.map((k, v) => MapEntry(k.name, v)),
        'offsets': offsets.map((k, v) => MapEntry(k.name, v)),
        'dailyHadithHour': dailyHadithHour,
        'dailyHadithMinute': dailyHadithMinute,
        'dailyHadithEnabled': dailyHadithEnabled,
        'latitude': latitude,
        'longitude': longitude,
        'locationLabel': locationLabel,
        'onboardingDone': onboardingDone,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final def = AppSettings.defaults();
    final alarmsRaw = (json['alarmsEnabled'] as Map<String, dynamic>?) ?? {};
    final offsetsRaw = (json['offsets'] as Map<String, dynamic>?) ?? {};
    return AppSettings(
      languageCode: json['languageCode'] as String? ?? def.languageCode,
      darkMode: json['darkMode'] as bool? ?? def.darkMode,
      tradition: (json['tradition'] as String?) == 'shia' ? Tradition.shia : Tradition.sunni,
      calculationMethod: json['calculationMethod'] as int? ?? def.calculationMethod,
      asrSchool: json['asrSchool'] as int? ?? def.asrSchool,
      alarmsEnabled: {
        for (final k in PrayerKey.values)
          k: alarmsRaw[k.name] as bool? ?? def.alarmsEnabled[k]!,
      },
      offsets: {
        for (final k in PrayerKey.values)
          k: ((offsetsRaw[k.name] as int?) ?? 0).clamp(-90, 90),
      },
      dailyHadithHour: json['dailyHadithHour'] as int? ?? def.dailyHadithHour,
      dailyHadithMinute: json['dailyHadithMinute'] as int? ?? def.dailyHadithMinute,
      dailyHadithEnabled: json['dailyHadithEnabled'] as bool? ?? def.dailyHadithEnabled,
      latitude: (json['latitude'] as num?)?.toDouble() ?? def.latitude,
      longitude: (json['longitude'] as num?)?.toDouble() ?? def.longitude,
      locationLabel: json['locationLabel'] as String? ?? def.locationLabel,
      onboardingDone: json['onboardingDone'] as bool? ?? def.onboardingDone,
    );
  }
}

class VerificationResult {
  final bool valid;
  final String category;
  final String reason;

  const VerificationResult({
    required this.valid,
    required this.category,
    required this.reason,
  });
}
