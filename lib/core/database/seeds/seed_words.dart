import 'package:drift/drift.dart';

import '../app_database.dart';

/// Phase 1 vocabulary — words 1–116, days 1–24.
///
/// Source: quran-250-words-master-list.md, transcribed exactly. Every
/// Arabic form, root, occurrence count, and reference ayah comes directly
/// from Dr. Abdulazeez Abdulraheem's published "125 Words of the Qur'an"
/// (Understand Al-Qur'an Academy) per that file's own sourcing note —
/// hence `verificationStatus: verified`.
///
/// NOT sourced (left null, no per-word data exists in the source):
/// - `hookFactBn` — the source has no per-word curiosity fact, only a few
///   whole-list observations (e.g. the Al-Fatiha day-7 milestone). Do not
///   invent one; a future content pass should add these deliberately.
/// - `occurrenceNote` — unused here; Phase 1 has no combined-count words
///   (unlike Phase 2). See seed_words_phase2.dart.
///
/// Word IDs are relied on elsewhere (surah word-bridge links) to equal
/// this list's 1-based position, on the assumption these rows are
/// inserted first, in this exact order, into an empty table. See
/// main.dart's seeding order and seed_surah_words.dart's linkedWordId
/// comments.
final List<WordsCompanion> seedWordsPhase1 = [
  // Day 1 (1–5)
  _w('اللَّه', 'Allah', 'আল্লাহ', 'Allah', null, 'বিশেষ্য', 2550, 1, 1),
  _w('الشَّيْطَان', 'Ash-Shaytaan', 'শয়তান', 'Satan', 'ش ط ن', 'বিশেষ্য', 88, 1,
      2),
  _w('هُوَ', 'Huwa', 'সে/তিনি', 'He', null, 'অব্যয়', 481, 1, 3),
  _w('هُمْ', 'Hum', 'তারা', 'They', null, 'অব্যয়', 444, 1, 4),
  _w('أَنْتَ', 'Anta', 'তুমি', 'You', null, 'অব্যয়', 81, 1, 5),

  // Day 2 (6–10)
  _w('أَنَا', 'Anaa', 'আমি', 'I', null, 'অব্যয়', 68, 2, 1),
  _w('أَنْتُمْ', 'Antum', 'তোমরা', 'You (pl.)', null, 'অব্যয়', 135, 2, 2),
  _w('نَحْنُ', 'Nahnu', 'আমরা', 'We', null, 'অব্যয়', 86, 2, 3),
  _w('مَنْ', 'Man', 'কে/যে', 'Who', null, 'অব্যয়', 831, 2, 4),
  _w('هَلْ', 'Hal', 'কি (প্রশ্নবোধক)', 'Is/Do/Are', null, 'অব্যয়', 93, 2, 5),

  // Day 3 (11–15)
  _w('خَيْر', 'Khayr', 'উত্তম/কল্যাণ', 'Best/Good', 'خ ي ر', 'বিশেষ্য', 176, 3,
      1),
  _w('اِسْم', 'Ism', 'নাম', 'Name', 'س م و', 'বিশেষ্য', 39, 3, 2),
  _w('الرَّحْمَٰن', 'Ar-Rahman', 'পরম করুণাময়', 'The Most Gracious', 'ر ح م',
      'বিশেষ্য', 57, 3, 3),
  _w('الرَّحِيم', 'Ar-Raheem', 'পরম দয়ালু', 'The Most Merciful', 'ر ح م',
      'বিশেষ্য', 116, 3, 4),
  _w('الْكَرِيم', 'Al-Kareem', 'সম্মানিত/মহানুভব', 'The Generous', 'ك ر م',
      'বিশেষ্য', 27, 3, 5),

  // Day 4 (16–20) — Al-Fatiha begins
  _w('الْحَمْد', 'Al-Hamd', 'সমস্ত প্রশংসা ও ধন্যবাদ', 'All praise & thanks',
      'ح م د', 'বিশেষ্য', 149, 4, 1),
  _w('لِلَّه', 'Lillaahi', 'আল্লাহর জন্য', 'For Allah', null, 'বিশেষ্য', 149, 4,
      2),
  _w('الْعَالَمِين', 'Al-\'Aalameena', 'জগৎসমূহ', 'The worlds', 'ع ل م',
      'বিশেষ্য', 73, 4, 3),
  _w('مُسْلِم', 'Muslim', 'মুসলিম (আত্মসমর্পণকারী)', 'Muslim', 'س ل م',
      'বিশেষ্য', 42, 4, 4),
  _w('مُؤْمِن', 'Mu\'min', 'মুমিন (বিশ্বাসী)', 'Believer', 'أ م ن', 'বিশেষ্য',
      230, 4, 5),

  // Day 5 (21–25)
  _w('مُشْرِك', 'Mushrik', 'মুশরিক', 'Polytheist', 'ش ر ك', 'বিশেষ্য', 49, 5,
      1),
  _w('كَافِر', 'Kaafir', 'কাফির (অবিশ্বাসী)', 'Disbeliever', 'ك ف ر',
      'বিশেষ্য', 134, 5, 2),
  _w('صَالِح', 'Saalih', 'সৎকর্মশীল', 'Righteous person', 'ص ل ح', 'বিশেষ্য',
      136, 5, 3),
  _w('يَوْم', 'Yawm', 'দিন', 'Day', 'ي و م', 'বিশেষ্য', 405, 5, 4),
  _w('الدِّين', 'Ad-Deen', 'প্রতিফল', 'Judgment/Requital', 'د ي ن', 'বিশেষ্য',
      92, 5, 5),

  // Day 6 (26–30)
  _w('إِيَّاكَ', 'Iyyaaka', 'শুধু তোমাকেই', 'You Alone', null, 'অব্যয়', 24, 6,
      1),
  _w('رَبّ', 'Rabb', 'রব (প্রতিপালক)', 'Lord', 'ر ب ب', 'বিশেষ্য', 971, 6, 2),
  _w('مَا', 'Maa', 'যা/কী', 'That which', null, 'অব্যয়', 2154, 6, 3),
  _w('الصِّرَاط', 'As-Siraat', 'পথ', 'The path', 'ص ر ط', 'বিশেষ্য', 45, 6, 4),
  _w('الْمُسْتَقِيم', 'Al-Mustaqeem', 'সরল/সঠিক', 'The straight', 'ق و م',
      'বিশেষ্য', 37, 6, 5),

  // Day 7 (31–35) — Al-Fatiha's unique vocabulary complete
  _w('الَّذِينَ', 'Alladhina', 'যারা', 'Those who', null, 'অব্যয়', 1080, 7, 1),
  _w('غَيْر', 'Ghayr', 'ব্যতীত/নয়', 'Not/Other than', 'غ ي ر', 'অব্যয়', 147, 7,
      2),
  _w('لَا', 'Laa', 'না', 'Not/No', null, 'অব্যয়', 1687, 7, 3),
  _w('الضَّالِّين', 'Ad-Daalleen', 'পথভ্রষ্টরা', 'Those who go astray',
      'ض ل ل', 'বিশেষ্য', 14, 7, 4),
  _w('هِيَ', 'Hiya', 'সে(তা)/এটি', 'It/She', null, 'অব্যয়', 64, 7, 5),

  // Day 8 (36–40)
  _w('كِتَاب', 'Kitaab', 'কিতাব/গ্রন্থ', 'A book', 'ك ت ب', 'বিশেষ্য', 261, 8,
      1),
  _w('أَنْزَلْنَا', 'Anzalnaa', 'আমরা নাযিল করেছি', 'We revealed', 'ن ز ل',
      'ক্রিয়া', 55, 8, 2),
  _w('آيَة', 'Aayat', 'নিদর্শন/আয়াত', 'Sign/verse', null, 'বিশেষ্য', 382, 8, 3),
  _w('الْأَرْض', 'Al-Ard', 'পৃথিবী/জমিন', 'The earth', 'أ ر ض', 'বিশেষ্য', 461,
      8, 4),
  _w('السَّمَاء', 'As-Samaa', 'আকাশ', 'The heaven', 'س م و', 'বিশেষ্য', 310, 8,
      5),

  // Day 9 (41–45)
  _w('أُولُوا', 'Uloo', '(জ্ঞান-) সম্পন্নগণ', 'Those possessing...', null,
      'অব্যয়', 43, 9, 1),
  _w('لَوْ', 'Law', 'যদি', 'If', null, 'অব্যয়', 201, 9, 2),
  _w('لِ', 'Li', 'জন্য', 'For', null, 'অব্যয়', 1361, 9, 3),
  _w('مِنْ', 'Min', 'থেকে', 'From', null, 'অব্যয়', 3215, 9, 4),
  _w('عَنْ', '\'An', 'সম্পর্কে/থেকে', 'About/From', null, 'অব্যয়', 416, 9, 5),

  // Day 10 (46–50)
  _w('لَقَدْ / قَدْ', 'Laqad/Qad', 'নিশ্চয়ই/ইতিমধ্যে', 'Certainly/Already',
      null, 'অব্যয়', 406, 10, 1),
  _w('الْقُرْآن', 'Al-Qur\'an', 'কুরআন', 'The Qur\'an', 'ق ر أ', 'বিশেষ্য', 70,
      10, 2),
  _w('إِنْ', 'In', 'যদি', 'If', null, 'অব্যয়', 691, 10, 3),
  _w('شَاء', 'Shaa\'a', 'চায়/ইচ্ছা করে', 'He wills', 'ش ي ء', 'ক্রিয়া', 56,
      10, 4),
  _w('إِنَّ', 'Inna', 'নিশ্চয়ই', 'Indeed', null, 'অব্যয়', 1534, 10, 5),

  // Day 11 (51–55)
  _w('إِنَّمَا', 'Innamaa', 'শুধুমাত্র', 'Only', null, 'অব্যয়', 145, 11, 1),
  _w('عَمَل', '\'Amal', 'আমল/কাজ', 'Deed', 'ع م ل', 'বিশেষ্য', 41, 11, 2),
  _w('بِ', 'Bi', 'সাথে/মাধ্যমে', 'With/By', null, 'অব্যয়', 510, 11, 3),
  _w('فِي', 'Fee', 'মধ্যে', 'In/Into', null, 'অব্যয়', 1684, 11, 4),
  _w('السَّبِيل', 'As-Sabeel', 'পথ', 'The way', null, 'বিশেষ্য', 176, 11, 5),

  // Day 12 (56–60)
  _w('عَلَىٰ', '\'Alaa', 'উপর', 'On/Upon', null, 'অব্যয়', 1423, 12, 1),
  _w('الَّذِي', 'Alladhi', 'যে/যিনি', 'The one who', null, 'অব্যয়', 304, 12,
      2),
  _w('أَيّ', 'Ayyun', 'কোনটি', 'Which', null, 'অব্যয়', 59, 12, 3),
  _w('أَحْسَن', 'Ahsan', 'উত্তম/সর্বোত্তম', 'Best', 'ح س ن', 'বিশেষ্য', 36, 12,
      4),
  _w('إِلَىٰ', 'Ilaa', 'দিকে/পর্যন্ত', 'To/Towards', null, 'অব্যয়', 736, 12,
      5),

  // Day 13 (61–65)
  _w('مَعَ', 'Ma\'a', 'সাথে', 'With', null, 'অব্যয়', 163, 13, 1),
  _w('عِنْدَ', '\'Inda', 'কাছে', 'Near/With', null, 'অব্যয়', 197, 13, 2),
  _w('الْإِنْسَان', 'Al-Insaan', 'মানুষ', 'Mankind', null, 'বিশেষ্য', 65, 13,
      3),
  _w('إِلَّا', 'Illaa', 'ব্যতীত', 'Except', null, 'অব্যয়', 664, 13, 4),
  _w('آمَنُوا', 'Aamanoo', 'তারা ঈমান এনেছে', 'They believed', 'أ م ن',
      'ক্রিয়া', 258, 13, 5),

  // Day 14 (66–70)
  _w('الْحَقّ', 'Al-Haqq', 'সত্য', 'The truth', 'ح ق ق', 'বিশেষ্য', 247, 14,
      1),
  _w('أَوْ', 'Aw', 'অথবা', 'Or', null, 'অব্যয়', 280, 14, 2),
  _w('هَٰذَا', 'Haadhaa', 'এই', 'This', null, 'অব্যয়', 225, 14, 3),
  _w('هَٰذِهِ', 'Haadhihi', 'এই (স্ত্রীবাচক)', 'This (fem.)', null, 'অব্যয়',
      47, 14, 4),
  _w('ذَٰلِكَ', 'Dhaalika', 'সেই', 'That', null, 'অব্যয়', 478, 14, 5),

  // Day 15 (71–75)
  _w('تِلْكَ', 'Tilka', 'সেই/সেসব', 'That/These', null, 'অব্যয়', 43, 15, 1),
  _w('هَٰؤُلَاء', 'Haa\'ulaa\'i', 'এরা', 'These', null, 'অব্যয়', 46, 15, 2),
  _w('أُولَٰئِكَ', 'Ulaa\'ika', 'তারা/ঐসব লোক', 'Those', null, 'অব্যয়', 204,
      15, 3),
  _w('إِذْ', 'Idh', 'যখন', 'When (past)', null, 'অব্যয়', 239, 15, 4),
  _w('إِذَا', 'Idhaa', 'যখন', 'When (conditional)', null, 'অব্যয়', 423, 15,
      5),

  // Day 16 (76–80)
  _w('جَاء', 'Jaa\'a', 'সে এসেছে', 'He came', 'ج ي ء', 'ক্রিয়া', 171, 16, 1),
  _w('النَّاس', 'An-Naas', 'মানুষ (সকল)', 'The people', null, 'বিশেষ্য', 241,
      16, 2),
  _w('فَعَلَ', 'Fa\'ala', 'সে করেছে', 'He did', 'ف ع ل', 'ক্রিয়া', 100, 16, 3),
  _w('جَعَلَ', 'Ja\'ala', 'সে বানিয়েছে', 'He made/set', 'ج ع ل', 'ক্রিয়া', 344,
      16, 4),
  _w('فَتَحَ', 'Fataha', 'সে খুলেছে/প্রকাশ করেছে', 'He opened/revealed',
      'ف ت ح', 'ক্রিয়া', 25, 16, 5),

  // Day 17 (81–85)
  _w('قُلْ', 'Qul', 'বলো', 'Say', 'ق و ل', 'ক্রিয়া', 332, 17, 1),
  _w('أَحَد', 'Ahad', 'একক/অদ্বিতীয়', 'The One', null, 'বিশেষ্য', 74, 17, 2),
  _w('لَمْ', 'Lam', 'না (অতীত নেতিবাচক)', 'Not (past)', null, 'অব্যয়', 384, 17,
      3),
  _w('لَنْ', 'Lan', 'কখনো না', 'Never', null, 'অব্যয়', 106, 17, 4),
  _w('نَصْر', 'Nasr', 'সাহায্য/বিজয়', 'Help/Victory', 'ن ص ر', 'বিশেষ্য', 80,
      17, 5),

  // Day 18 (86–90)
  _w('خَلَقَ', 'Khalaqa', 'তিনি সৃষ্টি করেছেন', 'He created', 'خ ل ق',
      'ক্রিয়া', 237, 18, 1),
  _w('ذَكَرَ', 'Dhakara', 'সে স্মরণ করেছে', 'He remembered', 'ذ ك ر',
      'ক্রিয়া', 151, 18, 2),
  _w('عَبَدَ', '\'Abada', 'সে ইবাদত করেছে', 'He worshipped', 'ع ب د',
      'ক্রিয়া', 142, 18, 3),
  _w('شَيْء', 'Shay\'', 'বস্তু/জিনিস', 'Thing', 'ش ي ء', 'বিশেষ্য', 283, 18,
      4),
  _w('ضَرَبَ', 'Daraba', 'সে আঘাত করেছে', 'He struck', 'ض ر ب', 'ক্রিয়া', 50,
      18, 5),

  // Day 19 (91–95)
  _w('سَمِعَ', 'Sami\'a', 'সে শুনেছে', 'He heard', 'س م ع', 'ক্রিয়া', 98, 19,
      1),
  _w('عَلِمَ', '\'Alima', 'সে জেনেছে', 'He knew', 'ع ل م', 'ক্রিয়া', 562, 19,
      2),
  _w('عَمِلَ', '\'Amila', 'সে করেছে (আমল)', 'He did (a deed)', 'ع م ل',
      'ক্রিয়া', 318, 19, 3),
  _w('حَدِيث', 'Hadeeth', 'কথা/বর্ণনা', 'Statement/Story', 'ح د ث', 'বিশেষ্য',
      23, 19, 4),
  _w('إِلَٰه', 'Ilaah', 'উপাস্য/ইলাহ', 'The god', 'أ ل ه', 'বিশেষ্য', 145, 19,
      5),

  // Day 20 (96–100)
  _w('صَدْر', 'Sadr', 'বুক/অন্তর', 'Chest', 'ص د ر', 'বিশেষ্য', 44, 20, 1),
  _w('مَلَك', 'Malak', 'ফেরেশতা', 'Angel', 'م ل ك', 'বিশেষ্য', 88, 20, 2),
  _w('جِنَّة', 'Jinnah', 'জিন', 'Jinn', 'ج ن ن', 'বিশেষ্য', 32, 20, 3),
  _w('يَا', 'Yaa', 'হে/ওহে', 'O/Oh', null, 'অব্যয়', 361, 20, 4),
  _w('قَوْم', 'Qawm', 'সম্প্রদায়/জাতি', 'People/Nation', 'ق و م', 'বিশেষ্য',
      383, 20, 5),

  // Day 21 (101–105)
  _w('أَيُّهَا', 'Ayyuhaa', 'হে (সম্বোধনসূচক)', 'O/Oh (vocative)', null,
      'অব্যয়', 153, 21, 1),
  _w('أَنْ', 'An', 'যে (সংযোজক)', 'That (conj.)', null, 'অব্যয়', 571, 21, 2),
  _w('أَنَّ', 'Anna', 'যে (নির্দিষ্ট সংযোজক)', 'That (specific)', null,
      'অব্যয়', 359, 21, 3),
  _w('مُحَمَّد', 'Muhammad', 'মুহাম্মাদ', 'Muhammad', 'ح م د', 'বিশেষ্য', 4, 21,
      4),
  _w('رَسُول', 'Rasool', 'রাসূল/দূত', 'Messenger', 'ر س ل', 'বিশেষ্য', 332, 21,
      5),

  // Day 22 (106–110)
  _w('الصَّلَاة', 'As-Salaah', 'সালাত/নামায', 'The prayer', null, 'বিশেষ্য',
      83, 22, 1),
  _w('شَرِيك', 'Shareek', 'শরীক/অংশীদার', 'Partner', 'ش ر ك', 'বিশেষ্য', 40,
      22, 2),
  _w('مَاذَا', 'Maadhaa', 'কী (প্রশ্নবোধক)', 'What', null, 'অব্যয়', 41, 22, 3),
  _w('سُبْحَان', 'Subhaana', 'পবিত্র/মহিমান্বিত', 'Glory be to', 'س ب ح',
      'বিশেষ্য', 41, 22, 4),
  _w('الْعَظِيم', 'Al-\'Azeem', 'মহান', 'The Great', 'ع ظ م', 'বিশেষ্য', 107,
      22, 5),

  // Day 23 (111–115)
  _w('طَيِّبَات', 'Tayyibaat', 'পবিত্র/উত্তম বস্তুসমূহ', 'Good things',
      'ط ي ب', 'বিশেষ্য', 46, 23, 1),
  _w('سَلَام', 'Salaam', 'শান্তি', 'Peace', 'س ل م', 'বিশেষ্য', 42, 23, 2),
  _w('النَّبِيّ', 'An-Nabi', 'নবী', 'The Prophet', 'ن ب أ', 'বিশেষ্য', 75, 23,
      3),
  _w('رَحْمَة', 'Rahmah', 'রহমত/দয়া', 'Mercy', 'ر ح م', 'বিশেষ্য', 114, 23, 4),
  _w('عِبَاد', '\'Ibaad', 'বান্দাগণ/দাসগণ', 'Servants', 'ع ب د', 'বিশেষ্য',
      125, 23, 5),

  // Day 24 (116)
  _w('نَفْس', 'Nafs', 'আত্মা/নফস', 'Self/Soul', 'ن ف س', 'বিশেষ্য', 42, 24, 1),
];

WordsCompanion _w(
  String arabic,
  String transliteration,
  String banglaMeaning,
  String englishMeaning,
  String? root,
  String wordType,
  int occurrenceCount,
  int dayNumber,
  int orderInDay,
) {
  return WordsCompanion.insert(
    arabic: arabic,
    transliteration: transliteration,
    banglaMeaning: banglaMeaning,
    englishMeaning: englishMeaning,
    root: root == null ? const Value.absent() : Value(root),
    wordType: wordType,
    occurrenceCount: occurrenceCount,
    dayNumber: dayNumber,
    orderInDay: orderInDay,
    verificationStatus: const Value('verified'),
  );
}
