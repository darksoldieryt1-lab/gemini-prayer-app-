import '../constants/app_constants.dart';

class AppStrings {
  final String code;
  const AppStrings(this.code);

  bool get isRtl => AppConstants.rtlLanguages.contains(code);

  String _pick(Map<String, String> m) => m[code] ?? m['en']!;

  String get greeting => _pick({
        'en': 'Assalamu Alaikum',
        'ur': 'السلام علیکم',
        'ar': 'السلام عليكم',
        'hi': 'अस्सलामु अलैकुम',
        'bn': 'আসসালামু আলাইকুম',
        'fa': 'سلام علیکم',
        'tr': 'Selamün Aleyküm',
        'id': 'Assalamualaikum',
        'ms': 'Assalamualaikum',
        'fr': 'Assalamu Alaykum',
        'de': 'Assalamu Alaykum',
        'es': 'Assalamu Alaykum',
        'ru': 'Ассаляму алейкум',
      });

  String get subtitle => _pick({
        'en': 'A calm space for prayer, reflection, and daily remembrance.',
        'ur': 'نماز، ذکر اور روزانہ کی رہنمائی کے لیے پرسکون جگہ۔',
        'ar': 'مساحة هادئة للصلاة والتأمل والذكر اليومي.',
        'hi': 'नमाज़, ज़िक्र और रोज़ाना हिदायत के लिए सुकून भरी जगह।',
        'bn': 'নামাজ, জিকির ও প্রতিদিনের স্মরণের জন্য শান্ত একটি স্থান।',
        'fa': 'فضایی آرام برای نماز، تفکر و ذکر روزانه.',
      });

  String get hadithOfTheDay => _pick({
        'en': 'HADITH OF THE DAY',
        'ur': 'آج کی حدیث',
        'ar': 'حديث اليوم',
        'hi': 'आज की हदीस',
        'bn': 'আজকের হাদিস',
        'fa': 'حدیث روز',
        'tr': 'GÜNÜN HADİSİ',
        'id': 'HADITS HARI INI',
      });

  String get nextPrayer => _pick({
        'en': 'NEXT PRAYER',
        'ur': 'اگلی نماز',
        'ar': 'الصلاة القادمة',
        'hi': 'अगली नमाज़',
        'bn': 'পরবর্তী নামাজ',
        'fa': 'نماز بعدی',
        'tr': 'SONRAKİ NAMAZ',
        'id': 'SHALAT BERIKUTNYA',
      });

  String get dailyHadithNotificationTitle => _pick({
        'en': 'Daily Hadith Reminder',
        'ur': 'آج کی حدیث کی یاد دہانی',
        'ar': 'تذكير بحديث اليوم',
        'hi': 'आज की हदीस',
        'bn': 'আজকের হাদিস',
        'fa': 'یادآوری حدیث روز',
        'tr': 'Günün Hadisi',
        'id': 'Pengingat Hadits Harian',
      });

  String get dailyHadithNotificationBody => _pick({
        'en': "Have you read today's Hadith?",
        'ur': 'کیا آپ نے آج کی حدیث پڑھی؟',
        'ar': 'هل قرأت حديث اليوم؟',
        'hi': 'क्या आपने आज की हदीस पढ़ी?',
        'bn': 'আপনি কি আজকের হাদিস পড়েছেন?',
        'fa': 'آیا حدیث امروز را خوانده‌اید؟',
        'tr': 'Bugünün hadisini okudunuz mu?',
        'id': 'Sudahkah Anda membaca hadits hari ini?',
        'ms': 'Sudahkah anda membaca hadis hari ini?',
        'fr': "Avez-vous lu le hadith d'aujourd'hui ?",
        'de': 'Haben Sie den heutigen Hadith gelesen?',
        'es': '¿Has leído el hadiz de hoy?',
        'ru': 'Вы читали сегодняшний хадис?',
        'ta': 'இன்றைய ஹதீஸைப் படித்தீர்களா?',
        'te': 'ఈరోజు హదీస్ చదివారా?',
        'ml': 'ഇന്നത്തെ ഹദീസ് വായിച്ചോ?',
        'pa': 'ਕੀ ਤੁਸੀਂ ਅੱਜ ਦੀ ਹਦੀਸ ਪੜ੍ਹੀ?',
        'ps': 'آیا تاسو د نن حدیث لوستی؟',
        'sd': 'ڇا توهان اڄ جي حديث پڙهي؟',
        'sw': 'Je, umesoma hadithi ya leo?',
        'so': 'Ma akhriday xadiiska maanta?',
        'ha': 'Shin kun karanta hadisin yau?',
        'uz': 'Bugungi hadisni oʻqidingizmi?',
      });

  String get privacyNote => _pick({
        'en': 'Photos are only verified in real time and are never saved or stored.',
        'ur': 'تصویر صرف فوری تصدیق کے لیے استعمال ہوتی ہے، کبھی محفوظ نہیں کی جاتی۔',
        'ar': 'يتم التحقق من الصورة فورياً فقط ولا يتم حفظها أبداً.',
        'hi': 'तस्वीर सिर्फ़ तुरंत जाँच के लिए उपयोग होती है, कभी सेव नहीं की जाती।',
        'bn': 'ছবি শুধুমাত্র তাৎক্ষণিক যাচাইয়ের জন্য ব্যবহৃত হয়, কখনো সংরক্ষণ করা হয় না।',
        'fa': 'تصویر فقط لحظه‌ای بررسی می‌شود و هرگز ذخیره نمی‌گردد.',
      });

  String get reviveStreak => _pick({
        'en': 'Revive Streak (Watch Ad)',
        'ur': 'اسٹریک بحال کریں (ایڈ دیکھیں)',
        'ar': 'استعادة السلسلة (شاهد إعلاناً)',
        'hi': 'स्ट्रीक वापस लाएँ (विज्ञापन देखें)',
        'bn': 'স্ট্রিক ফিরিয়ে আনুন (বিজ্ঞাপন দেখুন)',
        'fa': 'بازیابی زنجیره (مشاهده تبلیغ)',
      });

  String get navHome => _pick({'en': 'Home', 'ur': 'ہوم', 'ar': 'الرئيسية', 'hi': 'होम', 'bn': 'হোম'});
  String get navGuides => _pick({'en': 'Guides', 'ur': 'طریقہ', 'ar': 'الأدلة', 'hi': 'तरीक़ा', 'bn': 'নিয়ম'});
  String get navHadith => _pick({'en': 'Hadith', 'ur': 'حدیث', 'ar': 'الحديث', 'hi': 'हदीस', 'bn': 'হাদিস'});
  String get navStreak => _pick({'en': 'Streak', 'ur': 'اسٹریک', 'ar': 'السلسلة', 'hi': 'स्ट्रीक', 'bn': 'স্ট্রিক'});
  String get navSettings => _pick({'en': 'Settings', 'ur': 'ترتیبات', 'ar': 'الإعدادات', 'hi': 'सेटिंग्स', 'bn': 'সেটিংস'});

  String get fixPermissions => _pick({
        'en': 'Fix Permissions & Battery Restrictions',
        'ur': 'اجازتیں اور بیٹری پابندی ہٹائیں',
        'ar': 'إصلاح الأذونات وقيود البطارية',
        'hi': 'अनुमति और बैटरी प्रतिबंध हटाएँ',
        'bn': 'অনুমতি ও ব্যাটারি সীমা সরান',
        'fa': 'رفع محدودیت باتری و دسترسی‌ها',
      });
}
