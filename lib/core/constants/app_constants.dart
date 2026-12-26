class AppConstants {
  static const String appName = 'Muslim Prayer Times';

  // Online APIs
  static const String prayerApiBaseUrl = String.fromEnvironment(
    'PRAYER_API_BASE_URL',
    defaultValue: 'https://api.aladhan.com/v1',
  );
  static const String hadithApiBaseUrl = String.fromEnvironment(
    'HADITH_API_BASE_URL',
    defaultValue: 'https://api.hadith.gading.dev',
  );
  static const String visionApiKey = String.fromEnvironment(
    'VISION_API_KEY',
    defaultValue: '',
  );

  // Google AdMob Production IDs (strictly only 2 ads)
  static const String bannerAdUnitProd = 'ca-app-pub-1252489152446938/5659766497';
  static const String rewardedReviveAdUnitProd = 'ca-app-pub-1252489152446938/9650360277';

  // Official Google AdMob Test IDs (used automatically in debug mode)
  static const String bannerAdUnitTest = 'ca-app-pub-3940256099942544/6300978111';
  static const String rewardedAdUnitTest = 'ca-app-pub-3940256099942544/5224354917';

  // AlAdhan Calculation Methods (Includes Sunni & Shia Jafari / Ithna Ashari)
  static const Map<int, String> calculationMethods = {
    1: 'University of Islamic Sciences, Karachi (Sunni)',
    0: 'Shia Ithna-Ashari, Leva Institute, Qum (Jafari)',
    7: 'Institute of Geophysics, Tehran (Shia)',
    3: 'Muslim World League (MWL)',
    2: 'Islamic Society of North America (ISNA)',
    4: 'Umm al-Qura University, Makkah',
    5: 'Egyptian General Authority of Survey',
  };

  // Country code -> default language code (23 supported languages)
  static const Map<String, String> countryToLanguage = {
    'PK': 'ur',
    'IN': 'hi',
    'BD': 'bn',
    'IR': 'fa',
    'AF': 'ps',
    'TR': 'tr',
    'ID': 'id',
    'MY': 'ms',
    'BN': 'ms',
    'SA': 'ar',
    'AE': 'ar',
    'EG': 'ar',
    'IQ': 'ar',
    'KW': 'ar',
    'QA': 'ar',
    'BH': 'ar',
    'OM': 'ar',
    'JO': 'ar',
    'LB': 'ar',
    'SY': 'ar',
    'YE': 'ar',
    'PS': 'ar',
    'MA': 'ar',
    'DZ': 'ar',
    'TN': 'ar',
    'LY': 'ar',
    'SD': 'ar',
    'FR': 'fr',
    'DE': 'de',
    'ES': 'es',
    'MX': 'es',
    'RU': 'ru',
    'UZ': 'uz',
    'SO': 'so',
    'KE': 'sw',
    'TZ': 'sw',
    'NG': 'ha',
  };

  static const Set<String> rtlLanguages = {'ar', 'ur', 'fa', 'ps', 'sd'};

  static const Map<String, String> supportedLanguages = {
    'en': 'English',
    'ur': 'اردو (Urdu)',
    'ar': 'العربية (Arabic)',
    'hi': 'हिन्दी (Hindi)',
    'bn': 'বাংলা (Bengali)',
    'id': 'Bahasa Indonesia',
    'ms': 'Bahasa Melayu',
    'tr': 'Türkçe',
    'fa': 'فارسی (Persian)',
    'fr': 'Français',
    'de': 'Deutsch',
    'es': 'Español',
    'ru': 'Русский',
    'ta': 'தமிழ் (Tamil)',
    'te': 'తెలుగు (Telugu)',
    'ml': 'മലയാളം (Malayalam)',
    'pa': 'ਪੰਜਾਬੀ (Punjabi)',
    'ps': 'پښتو (Pashto)',
    'sd': 'سنڌي (Sindhi)',
    'sw': 'Kiswahili',
    'so': 'Soomaali',
    'ha': 'Hausa',
    'uz': 'Oʻzbekcha',
  };

  static const List<Map<String, String>> hadithBooks = [
    {'id': 'bukhari', 'name': 'Sahih al-Bukhari'},
    {'id': 'muslim', 'name': 'Sahih Muslim'},
    {'id': 'abu-daud', 'name': 'Sunan Abu Dawud'},
    {'id': 'tirmidzi', 'name': 'Jami at-Tirmidhi'},
    {'id': 'nasai', 'name': "Sunan an-Nasa'i"},
    {'id': 'ibnu-majah', 'name': 'Sunan Ibn Majah'},
    {'id': 'malik', 'name': 'Muwatta Malik'},
  ];
}
