import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';

Map<int, String> _parseEdition(String body) {
  final out = <int, String>{};
  for (final h in (jsonDecode(body)['hadiths'] as List<dynamic>)) {
    final n = h['hadithnumber'] as num;
    final text = (h['text'] as String? ?? '').trim();
    if (n == n.toInt() && text.isNotEmpty) out[n.toInt()] = text;
  }
  return out;
}

class HadithPage {
  final List<HadithItem> items;
  final bool usedEnglish;
  final bool offline;
  const HadithPage(this.items, {this.usedEnglish = false, this.offline = false});
}

class HadithService {
  /// Languages that have a published translation in the source
  static const Map<String, String> editionCodes = {
    'en': 'eng', 'ur': 'urd', 'ar': 'ara', 'bn': 'ben', 'fr': 'fra',
    'id': 'ind', 'ru': 'rus', 'ta': 'tam', 'tr': 'tur',
  };

  static const Map<String, String> _bookSlugs = {
    'abu-daud': 'abudawud',
    'tirmidzi': 'tirmidhi',
    'ibnu-majah': 'ibnmajah',
  };

  final Map<String, Map<int, String>> _cache = {};

  Future<Map<int, String>?> _edition(String name) async {
    final cached = _cache[name];
    if (cached != null) return cached;
    try {
      final res = await http
          .get(Uri.parse(
              'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/$name.min.json'))
          .timeout(const Duration(seconds: 40));
      if (res.statusCode != 200) return null;
      final parsed = await compute(_parseEdition, utf8.decode(res.bodyBytes));
      _cache[name] = parsed;
      return parsed;
    } catch (_) {
      return null;
    }
  }

  static const List<HadithItem> fallbackHadiths = [
    HadithItem(
      id: 'tirmidzi-2516',
      bookId: 'tirmidzi',
      bookName: 'Jami at-Tirmidhi',
      number: 2516,
      arabic: 'احْفَظِ اللَّهَ يَحْفَظْكَ، احْفَظِ اللَّهَ تَجِدْهُ تُجَاهَكَ',
      translation: 'Be mindful of Allah and He will protect you. Be mindful of Allah and you will find Him before you.',
    ),
    HadithItem(
      id: 'bukhari-1',
      bookId: 'bukhari',
      bookName: 'Sahih al-Bukhari',
      number: 1,
      arabic: 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى',
      translation: 'Actions are judged by intentions, and every person will get what they intended.',
    ),
    HadithItem(
      id: 'muslim-223',
      bookId: 'muslim',
      bookName: 'Sahih Muslim',
      number: 223,
      arabic: 'الطُّهُورُ شَطْرُ الإِيمَانِ، وَالْحَمْدُ لِلَّهِ تَمْلأُ الْمِيزَانَ',
      translation: 'Cleanliness is half of faith, and Alhamdulillah fills the scale.',
    ),
    HadithItem(
      id: 'bukhari-528',
      bookId: 'bukhari',
      bookName: 'Sahih al-Bukhari',
      number: 528,
      arabic: 'أَرَأَيْتُمْ لَوْ أَنَّ نَهْرًا بِبَابِ أَحَدِكُمْ يَغْتَسِلُ فِيهِ كُلَّ يَوْمٍ خَمْسًا',
      translation: 'If there were a river at the door of one of you in which he bathed five times a day, would any dirt remain on him? That is the likeness of the five daily prayers.',
    ),
    HadithItem(
      id: 'tirmidzi-1987',
      bookId: 'tirmidzi',
      bookName: 'Jami at-Tirmidhi',
      number: 1987,
      arabic: 'اتَّقِ اللَّهَ حَيْثُمَا كُنْتَ، وَأَتْبِعِ السَّيِّئَةَ الْحَسَنَةَ تَمْحُهَا',
      translation: 'Be conscious of Allah wherever you are, and follow a bad deed with a good one to wipe it out.',
    ),
    HadithItem(
      id: 'muslim-2588',
      bookId: 'muslim',
      bookName: 'Sahih Muslim',
      number: 2588,
      arabic: 'مَا نَقَصَتْ صَدَقَةٌ مِنْ مَالٍ، وَمَا زَادَ اللَّهُ عَبْدًا بِعَفْوٍ إِلَّا عِزًّا',
      translation: 'Charity does not decrease wealth, and Allah only increases a forgiving servant in honor.',
    ),
  ];

  HadithItem getDailyHadith() {
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    return fallbackHadiths[dayOfYear % fallbackHadiths.length];
  }

  Future<String?> _aiTranslate(String english, String languageCode) async {
    final apiKey = AppConstants.visionApiKey.trim();
    final language = AppConstants.supportedLanguages[languageCode];
    if (apiKey.isEmpty || language == null) return null;
    try {
      final res = await http
          .post(
            Uri.parse(
                'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent?key=$apiKey'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {
                      'text': 'Translate this hadith faithfully into $language. Add nothing, '
                          'omit nothing, keep names. Reply with the translation only.\n\n$english'
                    }
                  ]
                }
              ]
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) return null;
      final parts = jsonDecode(utf8.decode(res.bodyBytes))['candidates'][0]['content']['parts'] as List;
      final out = parts.map((x) => x['text'] ?? '').join().trim();
      return out.isEmpty ? null : out;
    } catch (_) {
      return null;
    }
  }

  /// One hadith per day, cached for that day and language. Falls back to English.
  Future<HadithItem?> fetchDaily(String day, String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'v2-$day-$languageCode';
    HadithItem fromList(List<String> v) => HadithItem(
        id: 'bukhari-${v[1]}', bookId: 'bukhari', bookName: 'Sahih Bukhari',
        number: int.parse(v[1]), arabic: v[2], translation: v[3]);
    final cached = prefs.getStringList('daily_hadith');
    if (cached != null && cached[0] == key) return fromList(cached);

    Future<String?> text(String edition, int n) async {
      final res = await http
          .get(Uri.parse(
              'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/$edition-bukhari/$n.min.json'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return null;
      final t = (jsonDecode(utf8.decode(res.bodyBytes))['hadiths'][0]['text'] as String).trim();
      return t.isEmpty ? null : t;
    }

    try {
      final date = DateTime.parse(day);
      final n = 1 + (date.difference(DateTime(2020)).inDays * 37) % 7000;
      final arabic = await text('ara', n);
      if (arabic == null) return null;
      final code = editionCodes[languageCode] ?? 'eng';
      var translation = code == 'ara' ? '' : await text(code, n);
      translation ??= await text('eng', n) ?? '';
      var complete = true;
      // No published edition for this language: translate the English with AI
      if (editionCodes[languageCode] == null && translation.isNotEmpty) {
        final ai = await _aiTranslate(translation, languageCode);
        if (ai == null) {
          complete = false; // show English now and try again later
        } else {
          translation = '$ai\n\n(AI translation, may contain mistakes)';
        }
      }
      final value = [key, '$n', arabic, translation];
      if (complete) await prefs.setStringList('daily_hadith', value);
      return fromList(value);
    } catch (_) {
      return null;
    }
  }

  Future<HadithPage> fetchBookPage({
    required String bookId,
    required int page,
    required String languageCode,
    int pageSize = 20,
  }) async {
    final slug = _bookSlugs[bookId] ?? bookId;
    final arabic = await _edition('ara-$slug');
    if (arabic == null) return const HadithPage(fallbackHadiths, offline: true);

    final code = editionCodes[languageCode];
    Map<int, String>? translation;
    if (code == 'ara') {
      translation = <int, String>{};
    } else if (code != null) {
      translation = await _edition('$code-$slug');
    }
    var usedEnglish = false;
    if (translation == null) {
      translation = await _edition('eng-$slug');
      usedEnglish = languageCode != 'en';
    }
    if (translation == null) return const HadithPage(fallbackHadiths, offline: true);

    final name = AppConstants.hadithBooks
        .firstWhere((b) => b['id'] == bookId)['name']!;
    final numbers = arabic.keys.toList()..sort();
    final items = numbers
        .skip((page - 1) * pageSize)
        .take(pageSize)
        .map((n) => HadithItem(
              id: '$bookId-$n',
              bookId: bookId,
              bookName: name,
              number: n,
              arabic: arabic[n]!,
              translation: translation![n] ?? '',
            ))
        .toList();
    return HadithPage(items, usedEnglish: usedEnglish);
  }
}
