import '../../core/models/models.dart';

class GuidesData {
  static const List<GuideStep> sunniWazuSteps = [
    GuideStep(
      title: '1. Niyyah & Bismillah',
      description: 'Make the intention for Wazu in your heart and begin in the name of Allah.',
      arabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      transliteration: 'Bismillahir Rahmanir Rahim',
      translation: 'In the name of Allah, the Most Gracious, the Most Merciful.',
    ),
    GuideStep(
      title: '2. Wash Both Hands (3x)',
      description: 'Wash both hands up to the wrists three times, ensuring water reaches between the fingers.',
    ),
    GuideStep(
      title: '3. Rinse Mouth (3x)',
      description: 'Take water into your mouth with your right hand, swirl thoroughly, and spit out three times.',
    ),
    GuideStep(
      title: '4. Clean Nose (3x)',
      description: 'Sniff water gently into the nostrils with the right hand and blow out with the left hand three times.',
    ),
    GuideStep(
      title: '5. Wash Face (3x)',
      description: 'Wash the entire face from hairline to chin and from ear to ear three times.',
    ),
    GuideStep(
      title: '6. Wash Both Arms (3x)',
      description: 'Wash the right arm from fingertips up to and including the elbow 3 times, then the left arm 3 times.',
    ),
    GuideStep(
      title: '7. Masah of Head & Ears (1x)',
      description: 'Wipe the wet hands over the head from front to back and back again once, then wipe inside and behind both ears.',
    ),
    GuideStep(
      title: '8. Wash Both Feet (3x)',
      description: 'Wash the right foot including the ankle three times (cleaning between toes), then the left foot three times.',
    ),
    GuideStep(
      title: '9. Dua After Wazu',
      description: 'Recite the testimony of faith after completing Wazu.',
      arabic: 'أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
      transliteration: "Ash-hadu alla ilaha illallahu wahdahu la sharika lahu wa ash-hadu anna Muhammadan 'abduhu wa rasuluh.",
      translation: 'I bear witness that there is no god worthy of worship except Allah alone, and Muhammad is His servant and Messenger.',
    ),
  ];

  static const List<GuideStep> shiaWazuSteps = [
    GuideStep(
      title: '1. Niyyah (Intention)',
      description: 'Make the intention of performing Wazu purely for the sake of Allah (Qurbatan ilallah). Optional: say Bismillah.',
      arabic: 'بِسْمِ اللَّهِ وَبِاللَّهِ',
      transliteration: 'Bismillahi wa billah',
      translation: 'In the name of Allah and by Allah.',
    ),
    GuideStep(
      title: '2. Wash Face Top-to-Bottom (1x Obligatory, 2x Recommended)',
      description: 'In Jafari (Shia) fiqh, pour water at the top of the hairline and wash downward to the chin (do NOT wash upward). Include the area spanned by thumb and middle finger horizontally.',
    ),
    GuideStep(
      title: '3. Wash Right Arm from Elbow Downward (1x/2x)',
      description: 'Pour water above the right elbow and wash strictly downward to the fingertips. Washing upward invalidates Shia Wazu.',
    ),
    GuideStep(
      title: '4. Wash Left Arm from Elbow Downward (1x/2x)',
      description: 'Pour water above the left elbow and wash strictly downward to the fingertips.',
    ),
    GuideStep(
      title: '5. Masah of Head (No New Water)',
      description: 'Using only the remaining wetness on the right hand (do NOT take new water), wipe the front quarter of the head downward toward the forehead.',
    ),
    GuideStep(
      title: '6. Masah of Right Foot (No New Water)',
      description: 'With the remaining wetness on the right hand, wipe the top of the right foot from the tip of the toes up to the ankle joint (do NOT wash feet in Shia Wazu).',
    ),
    GuideStep(
      title: '7. Masah of Left Foot (No New Water)',
      description: 'With the remaining wetness on the left hand, wipe the top of the left foot from the tip of the toes up to the ankle joint.',
    ),
    GuideStep(
      title: '8. Dua After Wazu',
      description: 'Recite the recommended supplication thanking Allah after Wazu.',
      arabic: 'اللَّهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ وَاجْعَلْنِي مِنَ الْمُتَطَهِّرِينَ',
      transliteration: "Allahummaj-'alni minat-tawwabina waj-'alni minal-mutatahhirin.",
      translation: 'O Allah, make me among those who constantly repent and those who purify themselves.',
    ),
  ];

  static const List<GuideStep> sunniNamazSteps = [
    GuideStep(
      title: '1. Niyyah & Takbir-e-Tahrimah',
      description: 'Stand facing Qibla, raise hands to earlobes (or shoulders), say Allahu Akbar, and fold hands (below navel in Hanafi / on chest in Shafi).',
      arabic: 'اللَّهُ أَكْبَرُ',
      transliteration: 'Allahu Akbar',
      translation: 'Allah is the Greatest.',
    ),
    GuideStep(
      title: '2. Sana & Surah Al-Fatihah',
      description: 'Recite Sana softly in the 1st rakat, then Surah Al-Fatihah followed by another Surah.',
      arabic: 'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ اسْمُكَ وَتَعَالَىٰ جَدُّكَ وَلَا إِلَٰهَ غَيْرُكَ',
      transliteration: 'Subhanakallahumma wa bihamdika wa tabarakasmuka wa ta-ala jadduka wa la ilaha ghayruk.',
      translation: 'Glory be to You, O Allah, and praise be to You.',
    ),
    GuideStep(
      title: '3. Ruku (Bowing)',
      description: 'Bow with back straight and hands on knees, reciting Subhana Rabbiyal Azim 3 times.',
      arabic: 'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
      transliteration: 'Subhana Rabbiyal Azim',
      translation: 'Glory be to my Lord, the Most Great.',
    ),
    GuideStep(
      title: '4. Qaumah (Standing from Ruku)',
      description: 'Stand upright saying Sami Allahu liman hamidah, Rabbana lakal hamd.',
      arabic: 'سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ، رَبَّنَا وَلَكَ الْحَمْدُ',
      transliteration: "Sami' Allahu liman hamidah. Rabbana wa lakal hamd.",
      translation: 'Allah hears those who praise Him. Our Lord, all praise is for You.',
    ),
    GuideStep(
      title: '5. Sujood (Prostration)',
      description: 'Prostrate with forehead, nose, palms, knees, and toes touching the ground. Recite 3 times.',
      arabic: 'سُبْحَانَ رَبِّيَ الْأَعْلَىٰ',
      transliteration: "Subhana Rabbiyal A'la",
      translation: 'Glory be to my Lord, the Most High.',
    ),
    GuideStep(
      title: '6. Tashahhud, Durood & Salam',
      description: 'In the final sitting, recite At-Tahiyyat, Durood Ibrahim, and turn the head right then left saying Assalamu Alaikum wa Rahmatullah.',
    ),
  ];

  static const List<GuideStep> shiaNamazSteps = [
    GuideStep(
      title: '1. Niyyah & Takbiratul Ihram',
      description: 'Stand facing Qibla with a natural Turbah (Mohr/clay tablet) placed where the forehead will touch. Raise hands to ears saying Allahu Akbar, then keep arms straight down at your sides (Irsal).',
      arabic: 'اللَّهُ أَكْبَرُ',
      transliteration: 'Allahu Akbar',
      translation: 'Allah is the Greatest.',
    ),
    GuideStep(
      title: '2. Qiyam (Al-Fatihah + Full Surah)',
      description: 'In the 1st and 2nd rakat, recite Surah Al-Fatihah followed by a complete Surah (e.g., Al-Ikhlas). Note: In Jafari fiqh, Bismillah is recited aloud in loud prayers.',
      arabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ قُلْ هُوَ اللَّهُ أَحَدٌ',
      transliteration: 'Bismillahir Rahmanir Rahim. Qul Huwallahu Ahad.',
      translation: 'Say: He is Allah, the One and Only.',
    ),
    GuideStep(
      title: '3. Qunoot (2nd Rakat before Ruku)',
      description: 'In the 2nd rakat after reciting the Surah and before Ruku, raise both palms upward in front of your face and recite any dua (commonly Rabbana atina).',
      arabic: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
      transliteration: 'Rabbana atina fid-dunya hasanatan wa fil-akhirati hasanatan wa qina azaban-nar.',
      translation: 'Our Lord, grant us good in this world and the Hereafter, and protect us from the Fire.',
    ),
    GuideStep(
      title: '4. Ruku & Sajdah on Turbah',
      description: 'Bow in Ruku saying Subhana Rabbiyal Azimi wa bihamdih (1x). Stand upright, then prostrate with your forehead specifically on a Turbah/earth/natural plant fiber saying Subhana Rabbiyal A-la wa bihamdih.',
      arabic: 'سُبْحَانَ رَبِّيَ الْأَعْلَىٰ وَبِحَمْدِهِ',
      transliteration: "Subhana Rabbiyal A'la wa bihamdih",
      translation: 'Glory be to my Lord, the Most High, and praise be to Him.',
    ),
    GuideStep(
      title: '5. Tasbihat al-Arba-ah (3rd & 4th Rakat)',
      description: 'In the 3rd and 4th rakat, recite Tasbihat al-Arba-ah (3x recommended) or Surah Al-Fatihah.',
      arabic: 'سُبْحَانَ اللَّهِ وَالْحَمْدُ لِلَّهِ وَلَا إِلَٰهَ إِلَّا اللَّهُ وَاللَّهُ أَكْبَرُ',
      transliteration: 'Subhanallahi wal-hamdulillahi wa la ilaha illallahu wallahu akbar.',
      translation: 'Glory be to Allah, all praise is for Allah, none is worthy of worship except Allah, and Allah is the Greatest.',
    ),
    GuideStep(
      title: '6. Tashahhud, Salam & 3x Takbir',
      description: 'In the final sitting, recite Tashahhud, Salawat, and Salam while facing forward (do NOT turn head side-to-side), then raise hands and say Allahu Akbar 3 times.',
      arabic: 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ',
      transliteration: 'Assalamu Alaikum wa Rahmatullahi wa Barakatuh.',
      translation: 'Peace, mercy, and blessings of Allah be upon you.',
    ),
  ];

  static const List<Map<String, String>> rakatTable = [
    {'prayer': 'Fajr', 'sunni': '2 Sunnah + 2 Fard', 'shia': '2 Wajib (+ 2 Nafilah)'},
    {'prayer': 'Dhuhr', 'sunni': '4S + 4F + 2S + 2N', 'shia': '4 Wajib (+ 8 Nafilah)'},
    {'prayer': 'Asr', 'sunni': '4S + 4F', 'shia': '4 Wajib (+ 8 Nafilah)'},
    {'prayer': 'Maghrib', 'sunni': '3F + 2S + 2N', 'shia': '3 Wajib (+ 4 Nafilah)'},
    {'prayer': 'Isha', 'sunni': '4S + 4F + 2S + 3W', 'shia': '4 Wajib (+ 2 Nafilah)'},
  ];
}
