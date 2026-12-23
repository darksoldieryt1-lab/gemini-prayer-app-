import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../models/models.dart';

class HadithService {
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

  Future<List<HadithItem>> fetchBookPage({
    required String bookId,
    required int page,
    int pageSize = 20,
  }) async {
    final start = ((page - 1) * pageSize) + 1;
    final end = start + pageSize - 1;
    final uri = Uri.parse(
      '${AppConstants.hadithApiBaseUrl}/books/$bookId?range=$start-$end',
    );
    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return fallbackHadiths;
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final bookName = json['data']['name'] as String? ?? bookId;
      final items = (json['data']['hadiths'] as List<dynamic>);
      return items.map((h) {
        final m = h as Map<String, dynamic>;
        final num = m['number'] as int? ?? 1;
        return HadithItem(
          id: '$bookId-$num',
          bookId: bookId,
          bookName: bookName,
          number: num,
          arabic: m['arab'] as String? ?? '',
          translation: m['id'] as String? ?? '',
        );
      }).toList();
    } catch (_) {
      return fallbackHadiths;
    }
  }
}
