import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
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
