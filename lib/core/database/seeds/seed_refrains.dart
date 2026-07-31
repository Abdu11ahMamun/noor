import 'package:drift/drift.dart';

import '../app_database.dart';

/// All 50 refrains from quran-refrains-segment-v2-50.md, in the source's
/// own group order (A–H), transcribed exactly.
///
/// `verificationStatus: pending` for all 50 — the source's own methodology
/// note explains occurrence counts come from an automated substring tool
/// (Quran Analysis LCS) and are reasonably solid, but the Bengali/English
/// glosses are "my own concise renderings" the source explicitly asks a
/// Hafiz expert to verify before publishing. Per the master spec's hard
/// constraint #6, unverified religious content must carry that status.
///
/// Two counts carry a source annotation beyond the plain number
/// (refrain #21: "১৫ (পূর্ণ রূপ)" — count for the full-length form; #27:
/// "৩৪ (রব্বিল আলামীন)" — count for that specific phrase within a longer
/// ayah). The Refrains table has no note column for this nuance (unlike
/// Words.occurrenceNote for combined counts) — the plain number is stored
/// and the parenthetical is dropped. Flagged in the M4 report; add a note
/// column here too if this nuance turns out to matter for display.
///
/// `groupId` values (1–8) rely on seed_refrain_groups.dart's 8 rows being
/// inserted first, in order, into an empty table.
final List<RefrainsCompanion> seedRefrains = [
  // Group A: আল্লাহর গুণবাচক জোড়া নাম (Divine Attribute Pairs) — 8
  _r(1, 'غَفُورٌ رَّحِيمٌ', 'Ghafūrur Raḥīm', 'ক্ষমাশীল, পরম দয়ালু',
      'Oft-Forgiving, Most Merciful', 42, 2, 173),
  _r(1, 'الْعَزِيزُ الْحَكِيمُ', 'Al-\'Azīzul Ḥakīm', 'পরাক্রমশালী, প্রজ্ঞাময়',
      'Exalted in Might, All-Wise', 29, 2, 209),
  _r(1, 'سَمِيعٌ عَلِيمٌ', 'Samī\'un \'Alīm', 'সর্বশ্রোতা, সর্বজ্ঞ',
      'All-Hearing, All-Knowing', 15, 2, 227),
  _r(1, 'عَلِيمٌ حَكِيمٌ', '\'Alīmun Ḥakīm', 'সর্বজ্ঞ, প্রজ্ঞাময়',
      'All-Knowing, All-Wise', 15, 12, 83),
  _r(1, 'التَّوَّابُ الرَّحِيمُ', 'At-Tawwābur Raḥīm',
      'তওবা কবুলকারী, পরম দয়ালু', 'Oft-Returning, Most Merciful', 6, 2, 37),
  _r(1, 'الْعَزِيزُ الرَّحِيمُ', 'Al-\'Azīzur Raḥīm', 'পরাক্রমশালী, পরম দয়ালু',
      'Exalted in Might, Merciful', 13, 26, 9),
  _r(1, 'وَاسِعٌ عَلِيمٌ', 'Wāsi\'un \'Alīm', 'মহাদানশীল, সর্বজ্ঞ',
      'All-Encompassing, All-Knowing', 6, 2, 115),
  _r(1, 'عَالِمُ الْغَيْبِ وَالشَّهَادَةِ', '\'Ālimul Ghaybi wash-Shahādah',
      'অদৃশ্য ও প্রকাশ্যের জ্ঞানী', 'Knower of the unseen and witnessed', 10,
      9, 94),

  // Group B: তাওহীদ, সৃষ্টি ও ক্ষমতা (Tawhid, Creation & Power) — 7
  _r(2, 'عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ', '\'Alā Kulli Shay\'in Qadīr',
      'তিনি সকল বিষয়ে ক্ষমতাবান', 'He has power over all things', 33, 2, 20),
  _r(2, 'لَا إِلَٰهَ إِلَّا هُوَ', 'Lā Ilāha Illā Huwa',
      'তিনি ব্যতীত কোনো উপাস্য নেই', 'There is no god but Him', 29, 2, 255),
  _r(2, 'خَلَقَ السَّمَاوَاتِ وَالْأَرْضَ', 'Khalaqa as-Samāwāti wal Arḍ',
      'তিনি আকাশমণ্ডলী ও পৃথিবী সৃষ্টি করেছেন',
      'He created the heavens and the earth', 28, 7, 54),
  _r(2, 'كُنْ فَيَكُونُ', 'Kun Fayakūn', '"হও", তাতে তা হয়ে যায়',
      '"Be," and it is', 6, 2, 117),
  _r(2, 'السَّمَاوَاتُ وَالْأَرْضُ', 'As-Samāwātu wal Arḍ',
      'আকাশমণ্ডলী ও পৃথিবী', 'The heavens and the earth', 133, 21, 30),
  _r(2, 'إِنَّ اللَّهَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
      'Innallāha \'Alā Kulli Shay\'in Qadīr',
      'নিশ্চয়ই আল্লাহ সকল বিষয়ে ক্ষমতাবান',
      'Indeed Allah has power over all things', 11, 2, 106),
  _r(2, 'مُلْكُ السَّمَاوَاتِ وَالْأَرْضِ', 'Malaku as-Samāwāti wal Arḍ',
      'আকাশমণ্ডলী ও পৃথিবীর রাজত্ব', 'Dominion of the heavens and the earth',
      19, 3, 189),

  // Group C: নিদর্শন ও চিন্তার আহ্বান (Signs & Reflection) — 5
  _r(3, 'إِنَّ فِي ذَٰلِكَ لَآيَاتٍ', 'Inna Fī Dhālika La-Āyātin',
      'নিশ্চয়ই এতে নিদর্শনসমূহ রয়েছে', 'Indeed, in that are signs', 24, 16,
      11),
  _r(3, 'إِنَّ فِي ذَٰلِكَ لَآيَةً', 'Inna Fī Dhālika La-Āyatan',
      'নিশ্চয়ই এতে একটি নিদর্শন রয়েছে', 'Indeed, in that is a sign', 20, 16,
      65),
  _r(3, 'أَفَلَا تَعْقِلُونَ', 'A-Falā Ta\'qilūn',
      'তবুও কি তোমরা বুঝবে না?', 'Then will you not reason?', 13, 2, 44),
  _r(3, 'اللَّيْلُ وَالنَّهَارُ', 'Al-Laylu wan-Nahār', 'রাত ও দিন',
      'The night and the day', 17, 3, 190),
  _r(3, 'كُلُّ نَفْسٍ', 'Kullu Nafsin', 'প্রত্যেক প্রাণী/আত্মা', 'Every soul',
      21, 3, 185),

  // Group D: জান্নাত ও জাহান্নামের বর্ণনা (Paradise & Hellfire) — 6
  _r(4, 'جَنَّاتٍ تَجْرِي مِن تَحْتِهَا الْأَنْهَارُ خَالِدِينَ فِيهَا',
      'Jannātin Tajrī... Khālidīna Fīhā',
      'জান্নাত, যার তলদেশে নদী প্রবাহিত, চিরস্থায়ীভাবে',
      'Gardens beneath which rivers flow, abiding forever', 15, 2, 25),
  _r(4, 'أَصْحَابُ النَّارِ', 'Aṣḥābun-Nār', 'জাহান্নামী',
      'Companions of the Fire', 20, 2, 39),
  _r(4, 'خَوْفٌ عَلَيْهِمْ وَلَا هُمْ يَحْزَنُونَ',
      'Khawfun \'Alayhim wa Lā Hum Yaḥzanūn',
      'তাদের কোনো ভয় নেই, তারা দুঃখিতও হবে না',
      'No fear upon them, nor will they grieve', 12, 2, 38),
  _r(4, 'لَا يُظْلَمُونَ شَيْئًا', 'Lā Yuẓlamūna Shay\'an',
      'তাদের প্রতি বিন্দুমাত্র অন্যায় করা হবে না',
      'They will not be wronged in the least', 11, 4, 40),
  _r(4, 'مِثْقَالَ ذَرَّةٍ', 'Mithqāla Dharratin', 'অণু পরিমাণ',
      'The weight of an atom', 6, 99, 7),
  _r(4, 'وَعْدَ اللَّهِ حَقًّا', 'Wa\'dallāhi Ḥaqqan',
      'আল্লাহর প্রতিশ্রুতি সত্য', 'Allah\'s promise is true', 8, 30, 6),

  // Group E: প্রশংসা ও সম্বোধন (Praise & Vocative Openers) — 6
  _r(5, 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
      'Al-Ḥamdu Lillāhi Rabbil \'Ālamīn',
      'সমস্ত প্রশংসা জগৎসমূহের প্রতিপালক আল্লাহর জন্য',
      'All praise is for Allah, Lord of the worlds', 34, 1, 2),
  _r(5, 'يَا أَيُّهَا الَّذِينَ آمَنُوا', 'Yā Ayyuhal Ladhīna Āmanū',
      'হে যারা ঈমান এনেছ', 'O you who have believed', 89, 2, 104),
  _r(5, 'يَا أَيُّهَا النَّاسُ', 'Yā Ayyuhan-Nās', 'হে মানবজাতি', 'O mankind',
      21, 4, 1),
  _r(5, 'يَا أَهْلَ الْكِتَابِ', 'Yā Ahlal Kitāb', 'হে কিতাবীগণ',
      'O People of the Scripture', 12, 3, 64),
  _r(5, 'يَا بَنِي إِسْرَائِيلَ', 'Yā Banī Isrā\'īl', 'হে বনী ইসরাঈল',
      'O Children of Israel', 6, 2, 40),
  _r(5, 'يَا قَوْمِ', 'Yā Qawmi', 'হে আমার সম্প্রদায়', 'O my people', 38, 7,
      59),

  // Group F: মুমিন ও কাফিরের বৈশিষ্ট্য (Believer vs. Disbeliever Traits) — 6
  _r(6, 'الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ',
      'Alladhīna Āmanū wa \'Amilūṣ-Ṣāliḥāt', 'যারা ঈমান এনেছে ও সৎকর্ম করেছে',
      'Those who believe and do righteous deeds', 36, 2, 25),
  _r(6, 'أُولَٰئِكَ هُمُ الْمُفْلِحُونَ', 'Ulā\'ika Humul Mufliḥūn',
      'তারাই সফলকাম', 'It is they who are successful', 12, 2, 5),
  _r(6, 'بِاللَّهِ وَالْيَوْمِ الْآخِرِ', 'Billāhi wal Yawmil Ākhir',
      'আল্লাহ ও শেষ দিবসের প্রতি (বিশ্বাস)', 'In Allah and the Last Day', 19,
      2, 8),
  _r(6, 'الَّذِينَ كَفَرُوا', 'Alladhīna Kafarū', 'যারা কুফরী করেছে',
      'Those who disbelieved', 130, 2, 6),
  _r(6, 'أَهْلُ الْكِتَابِ', 'Ahlul-Kitāb', 'কিতাবীগণ (ইহুদী-খ্রিস্টান)',
      'The People of the Scripture', 31, 3, 64),
  _r(6, 'بَنِي إِسْرَائِيلَ', 'Banī Isrā\'īl', 'বনী ইসরাঈল',
      'Children of Israel', 33, 2, 40),

  // Group G: নবীদের আহ্বান (Prophetic Exhortations) — 2
  _r(7, 'فَاتَّقُوا اللَّهَ وَأَطِيعُونِ', 'Fattaqullāha wa Aṭī\'ūni',
      'অতএব আল্লাহকে ভয় করো এবং আমার আনুগত্য করো',
      'So fear Allah and obey me', 10, 26, 108),
  _r(7, 'اللَّهُ وَرَسُولُهُ', 'Allāhu wa Rasūluhu', 'আল্লাহ ও তাঁর রাসূল',
      'Allah and His Messenger', 41, 9, 62),

  // Group H: তাসবীহ, অভিবাদন ও উদ্দেশ্য-বাক্য
  // (Tasbih, Greetings & Purpose Clauses) — 10
  _r(8, 'سُبْحَانَ اللَّهِ', 'Subḥānallāh', 'আল্লাহ পবিত্র/মহান',
      'Glory be to Allah', 5, 17, 1),
  _r(8, 'سُبْحَانَهُ وَتَعَالَىٰ', 'Subḥānahu wa Ta\'ālā',
      'তিনি পবিত্র ও মহিমান্বিত', 'Glorified and Exalted is He', 6, 9, 31),
  _r(8, 'سَلَامٌ عَلَيْكُمْ', 'Salāmun \'Alaykum',
      'তোমাদের উপর শান্তি বর্ষিত হোক', 'Peace be upon you', 6, 16, 32),
  _r(8, 'لَعَلَّكُمْ تَتَّقُونَ', 'La\'allakum Tattaqūn',
      'যাতে তোমরা মুত্তাকী হতে পারো', 'So that you may become righteous', 6,
      2, 183),
  _r(8, 'لَعَلَّكُمْ تَشْكُرُونَ', 'La\'allakum Tashkurūn',
      'যাতে তোমরা কৃতজ্ঞ হও', 'So that you may be grateful', 5, 2, 52),
  _r(8, 'عَلَىٰ صِرَاطٍ مُّسْتَقِيمٍ', '\'Alā Ṣirāṭin Mustaqīm',
      'সরল পথের উপর', 'Upon a straight path', 6, 36, 4),
  _r(8, 'إِلَىٰ صِرَاطٍ مُّسْتَقِيمٍ', 'Ilā Ṣirāṭin Mustaqīm',
      'সরল পথের দিকে', 'To a straight path', 16, 2, 142),
  _r(8, 'إِلَىٰ يَوْمِ الْقِيَامَةِ', 'Ilā Yawmil Qiyāmah',
      'কিয়ামত দিবস পর্যন্ত', 'Until the Day of Resurrection', 12, 2, 85),
  _r(8, 'رَبُّ السَّمَاوَاتِ وَالْأَرْضِ', 'Rabbus-Samāwāti wal Arḍ',
      'আকাশমণ্ডলী ও পৃথিবীর প্রতিপালক', 'Lord of the heavens and the earth',
      13, 19, 65),
  _r(8, 'أَصْحَابُ الْجَنَّةِ', 'Aṣḥābul-Jannah', 'জান্নাতী',
      'Companions of Paradise', 13, 7, 42),
];

RefrainsCompanion _r(
  int groupId,
  String arabic,
  String transliteration,
  String bangla,
  String english,
  int occurrenceCount,
  int refSurah,
  int refAyah,
) {
  return RefrainsCompanion.insert(
    groupId: groupId,
    arabic: arabic,
    transliteration: transliteration,
    bangla: bangla,
    english: english,
    occurrenceCount: occurrenceCount,
    refSurah: refSurah,
    refAyah: refAyah,
    verificationStatus: const Value('pending'),
  );
}
