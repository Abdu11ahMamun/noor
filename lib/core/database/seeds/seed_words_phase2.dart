import 'package:drift/drift.dart';

import '../app_database.dart';

/// Phase 2 vocabulary — words 117–250, days 25–51.
///
/// Source: quran-250-words-phase2-words117-250.md. Per that file's own
/// caveat: Arabic script, transliteration, and occurrence counts come
/// directly from the Quranic Arabic Corpus (corpus.quran.com); root
/// letters, part-of-speech, and Bengali/English meanings are the source
/// author's own additions, not corpus data — hence
/// `verificationStatus: pending` for all of Phase 2 (vs. `verified` for
/// Phase 1). A Hafiz reviewer should check every row before it is trusted
/// in production.
///
/// **Combined-count words:** several entries show two counts joined with
/// "+" (e.g. "197+45") — the source explains this as the corpus counting
/// related grammatical forms of a word separately. For these,
/// `occurrenceCount` is the SUM of both forms (the number a learner cares
/// about: "how many times does this word, in any of its forms, appear"),
/// and the original split is preserved verbatim in `occurrenceNote` so
/// nothing is silently lost. Do not use these summed values to compute a
/// cross-phase coverage percentage — the source explicitly warns Phase 1
/// and Phase 2 counting methodologies aren't compatible for that.
///
/// Word IDs are relied on elsewhere (surah word-bridge links) to equal
/// 116 + this list's 1-based position, on the assumption seed_words.dart's
/// 116 rows are inserted immediately before these, into an empty table.
final List<WordsCompanion> seedWordsPhase2 = [
  // Day 25 (117–121)
  _w('كُلّ', 'Kull', 'সকল/প্রত্যেক', 'All/every', 'ك ل ل', 'বিশেষ্য', 358, 25,
      1),
  _w('ثُمّ', 'Thumma', 'অতঃপর', 'Then', null, 'অব্যয়', 338, 25, 2),
  _w('عَذَاب', '\'Adhaab', 'শাস্তি/আজাব', 'Punishment', 'ع ذ ب', 'বিশেষ্য',
      322, 25, 3),
  _w('بَيْن', 'Bayn', 'মধ্যে (দুইয়ের)', 'Between', null, 'অব্যয়', 243, 25, 4),
  _w('قَبْل', 'Qabl', 'পূর্বে/আগে', 'Before', 'ق ب ل', 'বিশেষ্য', 242, 25, 5,
      note: '১৯৭+৪৫ — noun ও particle রূপ একত্রে (Quranic Arabic Corpus)'),

  // Day 26 (122–126)
  _w('أَمْر', 'Amr', 'বিষয়/আদেশ', 'Matter/command', 'أ م ر', 'বিশেষ্য', 166,
      26, 1),
  _w('بَعْض', 'Ba\'d', 'কিছু/কতক', 'Some/part', 'ب ع ض', 'বিশেষ্য', 157, 26,
      2),
  _w('لَمَّا', 'Lammaa', 'যখন', 'When (as soon as)', null, 'অব্যয়', 156, 26,
      3),
  _w('نَار', 'Naar', 'আগুন', 'Fire', 'ن و ر', 'বিশেষ্য', 145, 26, 4),
  _w('أَم', 'Am', 'অথবা/নাকি', 'Or/whether', null, 'অব্যয়', 137, 26, 5),

  // Day 27 (127–131)
  _w('مُوسَىٰ', 'Musa', 'মূসা (আ.)', 'Musa (Moses)', null, 'নাম', 136, 27, 1),
  _w('دُون', 'Dun', 'ছাড়া/ব্যতীত', 'Besides/other than', 'د و ن', 'বিশেষ্য',
      135, 27, 2),
  _w('آخِر', 'Aakhir', 'শেষ/আখিরাত', 'Last/the Hereafter', 'أ خ ر', 'বিশেষ্য',
      133, 27, 3),
  _w('بَعْد', 'Ba\'d', 'পরে', 'After', 'ب ع د', 'বিশেষ্য', 199, 27, 4,
      note: '১৩৩+৬৬ — দুটি ব্যাকরণগত রূপ একত্রে (Quranic Arabic Corpus)'),
  _w('قَلْب', 'Qalb', 'হৃদয়/অন্তর', 'Heart', 'ق ل ب', 'বিশেষ্য', 132, 27, 5),

  // Day 28 (132–136)
  _w('عَبْد', '\'Abd', 'বান্দা/দাস', 'Servant/slave', 'ع ب د', 'বিশেষ্য', 131,
      28, 1),
  _w('أَهْل', 'Ahl', 'পরিবার/অধিবাসী', 'Family/people', 'أ ه ل', 'বিশেষ্য',
      127, 28, 2),
  _w('لَعَلّ', 'La\'alla', 'যাতে/সম্ভবত', 'So that/perhaps', null, 'অব্যয়',
      123, 28, 3),
  _w('بَل', 'Bal', 'বরং', 'Rather', null, 'অব্যয়', 122, 28, 4),
  _w('يَد', 'Yad', 'হাত', 'Hand', 'ي د ي', 'বিশেষ্য', 120, 28, 5),

  // Day 29 (137–141)
  _w('أَجْر', 'Ajr', 'প্রতিদান/পুরস্কার', 'Reward', 'أ ج ر', 'বিশেষ্য', 105,
      29, 1),
  _w('ظَالِم', 'Dhaalim', 'জালিম/অত্যাচারী', 'Wrongdoer', 'ظ ل م', 'বিশেষ্য',
      105, 29, 2),
  _w('عِلْم', '\'Ilm', 'জ্ঞান', 'Knowledge', 'ع ل م', 'বিশেষ্য', 105, 29, 3),
  _w('عَلِيم', '\'Aleem', 'সর্বজ্ঞ', 'All-Knowing', 'ع ل م', 'বিশেষণ', 163, 29,
      4, note: '১০১+৬২ — দুটি ব্যাকরণগত রূপ একত্রে (Quranic Arabic Corpus)'),
  _w('جَنَّة', 'Jannah', 'জান্নাত/বেহেশত', 'Paradise', 'ج ن ن', 'বিশেষ্য', 147,
      29, 5,
      note: '৯৬+৫১ — দুটি ব্যাকরণগত রূপ একত্রে (Quranic Arabic Corpus)'),

  // Day 30 (142–146)
  _w('حَتَّىٰ', 'Hattaa', 'পর্যন্ত', 'Until', null, 'অব্যয়', 142, 30, 1,
      note: '৯৫+৪৭ — দুটি ব্যাকরণগত রূপ একত্রে (Quranic Arabic Corpus)'),
  _w('قَوْل', 'Qawl', 'কথা/বাণী', 'Speech', 'ق و ل', 'বিশেষ্য', 92, 30, 2),
  _w('ذُو', 'Dhu', 'অধিকারী', 'Possessor of', 'ذ و ي', 'বিশেষ্য', 90, 30, 3),
  _w('مَثَل', 'Mathal', 'উদাহরণ/দৃষ্টান্ত', 'Example/parable', 'م ث ل',
      'বিশেষ্য', 87, 30, 4),
  _w('مَال', 'Maal', 'সম্পদ', 'Wealth', 'م و ل', 'বিশেষ্য', 86, 30, 5),

  // Day 31 (147–151)
  _w('وَلِىّ', 'Waliyy', 'অভিভাবক/বন্ধু', 'Protector/guardian', 'و ل ي',
      'বিশেষ্য', 86, 31, 1),
  _w('هُدًى', 'Huda', 'হেদায়াত', 'Guidance', 'ه د ي', 'বিশেষ্য', 85, 31, 2),
  _w('حَكِيم', 'Hakeem', 'প্রজ্ঞাময়', 'All-Wise', 'ح ك م', 'বিশেষণ', 84, 31,
      3),
  _w('فَضْل', 'Fadl', 'অনুগ্রহ', 'Favor/grace', 'ف ض ل', 'বিশেষ্য', 84, 31, 4),
  _w('لَيْل', 'Layl', 'রাত', 'Night', 'ل ي ل', 'বিশেষ্য', 82, 31, 5),

  // Day 32 (152–156)
  _w('بُنَىّ', 'Bunayya', 'প্রিয় বৎস', '"My dear son"', 'ب ن ي', 'বিশেষ্য',
      80, 32, 1),
  _w('كَيْف', 'Kayfa', 'কীভাবে', 'How', null, 'অব্যয়', 80, 32, 2),
  _w('أَصْحَٰب', 'As-haab', 'অধিবাসী/সঙ্গীগণ', 'Companions/people of',
      'ص ح ب', 'বিশেষ্য', 78, 32, 3),
  _w('أَكْثَر', 'Akthar', 'অধিকাংশ', 'Most', 'ك ث ر', 'বিশেষ্য', 78, 32, 4),
  _w('جَهَنَّم', 'Jahannam', 'জাহান্নাম', 'Hell', null, 'নাম', 77, 32, 5),

  // Day 33 (157–161)
  _w('حَيَوٰة', 'Hayaah', 'জীবন', 'Life', 'ح ي ي', 'বিশেষ্য', 76, 33, 1),
  _w('ذِكْر', 'Dhikr', 'স্মরণ/যিকর', 'Remembrance', 'ذ ك ر', 'বিশেষ্য', 76, 33,
      2),
  _w('زَوْج', 'Zawj', 'জোড়া/স্ত্রী/স্বামী', 'Spouse/pair', 'ز و ج', 'বিশেষ্য',
      76, 33, 3),
  _w('أَخ', 'Akh', 'ভাই', 'Brother', 'أ خ و', 'বিশেষ্য', 75, 33, 4),
  _w('مِثْل', 'Mithl', 'অনুরূপ/সদৃশ', 'Like/similar', 'م ث ل', 'বিশেষ্য', 75,
      33, 5),

  // Day 34 (162–166)
  _w('خَٰلِد', 'Khaalid', 'চিরস্থায়ী', 'Abiding forever', 'خ ل د', 'বিশেষ্য',
      74, 34, 1),
  _w('دُّنْيَا', 'Dunya', 'পার্থিব/দুনিয়া', 'Worldly/this world', 'د ن و',
      'বিশেষণ', 115, 34, 2,
      note: '৭৪+৪১ — দুটি ব্যাকরণগত রূপ একত্রে (Quranic Arabic Corpus)'),
  _w('فِرْعَوْن', 'Fir\'awn', 'ফিরআউন', 'Pharaoh', null, 'নাম', 74, 34, 3),
  _w('أَلِيم', 'Aleem', 'যন্ত্রণাদায়ক', 'Painful', 'أ ل م', 'বিশেষণ', 72, 34,
      4),
  _w('مُّبِين', 'Mubeen', 'সুস্পষ্ট', 'Clear/manifest', 'ب ي ن', 'বিশেষ্য',
      119, 34, 5,
      note: '৭২+৪৭ — দুটি ব্যাকরণগত রূপ একত্রে (Quranic Arabic Corpus)'),

  // Day 35 (167–171)
  _w('وَجْه', 'Wajh', 'মুখ/চেহারা', 'Face', 'و ج ه', 'বিশেষ্য', 71, 35, 1),
  _w('قِيَٰمَة', 'Qiyaamah', 'কিয়ামত', 'Resurrection', 'ق و م', 'বিশেষ্য', 70,
      35, 2),
  _w('يَوْمَئِذ', 'Yawma-idhin', 'সেদিন', 'That Day', 'ي و م', 'অব্যয়', 70,
      35, 3),
  _w('إِبْرَاهِيم', 'Ibraheem', 'ইবরাহীম (আ.)', 'Ibrahim', null, 'নাম', 69, 35,
      4),
  _w('بَيْت', 'Bayt', 'ঘর', 'House', 'ب ي ت', 'বিশেষ্য', 65, 35, 5),

  // Day 36 (172–176)
  _w('لَٰكِن', 'Laakin', 'কিন্তু', 'But/however', null, 'অব্যয়', 122, 36, 1,
      note: '৬৫+৫৭ — দুটি ব্যাকরণগত রূপ একত্রে (Quranic Arabic Corpus)'),
  _w('يَمِين', 'Yameen', 'ডান হাত/শপথ', 'Right hand/oath', 'ي م ن', 'বিশেষ্য',
      65, 36, 2),
  _w('آبَاء', 'Aabaa', 'পূর্বপুরুষগণ', 'Forefathers', 'أ ب و', 'বিশেষ্য', 64,
      36, 3),
  _w('أُمَّة', 'Ummah', 'উম্মত/জাতি', 'Nation/community', 'أ م م', 'বিশেষ্য',
      64, 36, 4),
  _w('ٱبْن', 'Ibn', 'পুত্র', 'Son', 'ب ن ي', 'বিশেষ্য', 63, 36, 5),

  // Day 37 (177–181)
  _w('عَزِيز', '\'Azeez', 'সম্মানিত/পরাক্রমশালী', 'Mighty/honorable', 'ع ز ز',
      'বিশেষ্য', 101, 37, 1,
      note: '৬৩+৩৮ — দুটি ব্যাকরণগত রূপ একত্রে (Quranic Arabic Corpus)'),
  _w('مَآء', 'Maa\'', 'পানি', 'Water', 'م و ه', 'বিশেষ্য', 63, 37, 2),
  _w('غَفُور', 'Ghafoor', 'ক্ষমাশীল', 'Oft-Forgiving', 'غ ف ر', 'বিশেষ্য', 91,
      37, 3,
      note: '৬২+২৯ — দুটি ব্যাকরণগত রূপ একত্রে (Quranic Arabic Corpus)'),
  _w('أَوَّل', 'Awwal', 'প্রথম', 'First', 'أ و ل', 'বিশেষ্য', 61, 37, 4),
  _w('صَادِق', 'Saadiq', 'সত্যবাদী', 'Truthful', 'ص د ق', 'বিশেষ্য', 59, 37,
      5),

  // Day 38 (182–186)
  _w('نِسَآء', 'Nisaa', 'নারীগণ', 'Women', 'ن س و', 'বিশেষ্য', 59, 38, 1),
  _w('نَذِير', 'Nadheer', 'সতর্ককারী', 'Warner', 'ن ذ ر', 'বিশেষ্য', 58, 38,
      2),
  _w('عَيْن', '\'Ayn', 'চোখ/ঝর্ণা', 'Eye/spring', 'ع ي ن', 'বিশেষ্য', 57, 38,
      3),
  _w('قَرْيَة', 'Qaryah', 'জনপদ/গ্রাম', 'Town/village', 'ق ر ي', 'বিশেষ্য', 57,
      38, 4),
  _w('نَهَار', 'Nahaar', 'দিন (দিবাভাগ)', 'Daytime', 'ن ه ر', 'বিশেষ্য', 56,
      38, 5),

  // Day 39 (187–191)
  _w('وَلَد', 'Walad', 'সন্তান', 'Child', 'و ل د', 'বিশেষ্য', 56, 39, 1),
  _w('بَيِّنَة', 'Bayyinah', 'সুস্পষ্ট প্রমাণ', 'Clear proof', 'ب ي ن',
      'বিশেষ্য', 55, 39, 2),
  _w('رِزْق', 'Rizq', 'রিযিক/জীবিকা', 'Provision', 'ر ز ق', 'বিশেষ্য', 55, 39,
      3),
  _w('نَهَر', 'Nahr', 'নদী', 'River', 'ن ه ر', 'বিশেষ্য', 54, 39, 4),
  _w('جَمِيع', 'Jamee\'', 'সকল/সমস্ত', 'All/altogether', 'ج م ع', 'বিশেষ্য',
      53, 39, 5),

  // Day 40 (192–196)
  _w('أَجَل', 'Ajal', 'নির্ধারিত সময়', 'Appointed time', 'أ ج ل', 'বিশেষ্য',
      52, 40, 1),
  _w('خَلْق', 'Khalq', 'সৃষ্টি', 'Creation', 'خ ل ق', 'বিশেষ্য', 52, 40, 2),
  _w('سُوٓء', 'Soo\'', 'মন্দ/ক্ষতি', 'Evil/harm', 'س و أ', 'বিশেষ্য', 50, 40,
      3),
  _w('مَوْت', 'Mawt', 'মৃত্যু', 'Death', 'م و ت', 'বিশেষ্য', 50, 40, 4),
  _w('نِعْمَة', 'Ni\'mah', 'নিয়ামত/অনুগ্রহ', 'Blessing', 'ن ع م', 'বিশেষ্য',
      50, 40, 5),

  // Day 41 (197–201)
  _w('عَدُوّ', '\'Aduww', 'শত্রু', 'Enemy', 'ع د و', 'বিশেষ্য', 49, 41, 1),
  _w('غَيْب', 'Ghayb', 'অদৃশ্য/গায়েব', 'The unseen', 'غ ي ب', 'বিশেষ্য', 49,
      41, 2),
  _w('مُتَّقِين', 'Muttaqeen', 'মুত্তাকীগণ', 'The God-conscious', 'و ق ي',
      'বিশেষ্য', 49, 41, 3),
  _w('وَعْد', 'Wa\'d', 'প্রতিশ্রুতি/ওয়াদা', 'Promise', 'و ع د', 'বিশেষ্য', 49,
      41, 4),
  _w('بَصَر', 'Basar', 'দৃষ্টি', 'Sight', 'ب ص ر', 'বিশেষ্য', 48, 41, 5),

  // Day 42 (202–206)
  _w('تَحْت', 'Taht', 'নিচে', 'Beneath', null, 'বিশেষ্য', 48, 42, 1),
  _w('دَار', 'Daar', 'ঘর/আবাস', 'Home/abode', 'د و ر', 'বিশেষ্য', 48, 42, 2),
  _w('مُلْك', 'Mulk', 'রাজত্ব/সাম্রাজ্য', 'Dominion', 'م ل ك', 'বিশেষ্য', 48,
      42, 3),
  _w('سَاعَة', 'Saa\'ah', 'কিয়ামতের মুহূর্ত', 'The Hour', 'س و ع', 'বিশেষ্য',
      47, 42, 4),
  _w('أَبٌ', 'Ab', 'পিতা', 'Father', 'أ ب و', 'বিশেষ্য', 46, 42, 5),

  // Day 43 (207–211)
  _w('إِيمَٰن', 'Eemaan', 'ঈমান/বিশ্বাস', 'Faith', 'أ م ن', 'বিশেষ্য', 45, 43,
      1),
  _w('آخَر', 'Aakhar', 'অন্য/আরেকটি', 'Another', 'أ خ ر', 'বিশেষ্য', 44, 43,
      2),
  _w('أَمَّا', 'Ammaa', 'পক্ষান্তরে', 'As for', null, 'অব্যয়', 44, 43, 3),
  _w('قَدِير', 'Qadeer', 'সর্বশক্তিমান', 'All-Powerful', 'ق د ر', 'বিশেষ্য',
      44, 43, 4),
  _w('مُجْرِم', 'Mujrim', 'অপরাধী', 'Criminal', 'ج ر م', 'বিশেষ্য', 44, 43, 5),

  // Day 44 (212–216)
  _w('إِسْرَائِيل', 'Israa\'eel', 'ইসরাঈল', 'Israel (Jacob)', null, 'নাম', 43,
      44, 1),
  _w('قَلِيل', 'Qaleel', 'অল্প', 'Little/few', 'ق ل ل', 'বিশেষ্য', 43, 44, 2),
  _w('نُوح', 'Nooh', 'নূহ (আ.)', 'Nuh (Noah)', null, 'নাম', 43, 44, 3),
  _w('نُور', 'Noor', 'আলো/নূর', 'Light', 'ن و ر', 'বিশেষ্য', 43, 44, 4),
  _w('جَزَآء', 'Jazaa', 'প্রতিফল', 'Recompense', 'ج ز ي', 'বিশেষ্য', 42, 44,
      5),

  // Day 45 (217–221)
  _w('سَوْف', 'Sawfa', 'শীঘ্রই', 'Will (future marker)', null, 'অব্যয়', 42,
      45, 1),
  _w('كَثِير', 'Katheer', 'অনেক/প্রচুর', 'Much/many', 'ك ث ر', 'বিশেষ্য', 42,
      45, 2),
  _w('بَحْر', 'Bahr', 'সমুদ্র', 'Sea', 'ب ح ر', 'বিশেষ্য', 41, 45, 3),
  _w('شَهِيد', 'Shaheed', 'সাক্ষী/শহীদ', 'Witness', 'ش ه د', 'বিশেষ্য', 40, 45,
      4),
  _w('لَوْلَآ', 'Lawlaa', 'যদি না হতো', 'Were it not for', null, 'অব্যয়', 75,
      45, 5, note: '৪০+৩৫ — দুটি ব্যাকরণগত রূপ একত্রে (Quranic Arabic Corpus)'),

  // Day 46 (222–226)
  _w('وَيْل', 'Wayl', 'দুর্ভোগ', 'Woe', 'و ي ل', 'বিশেষ্য', 40, 46, 1),
  _w('إِذْن', 'Idhn', 'অনুমতি', 'Permission', 'أ ذ ن', 'বিশেষ্য', 39, 46, 2),
  _w('أَلَآ', 'Alaa', 'সাবধান/শোনো', 'Now indeed/listen', null, 'অব্যয়', 39,
      46, 3),
  _w('جَبَل', 'Jabal', 'পর্বত', 'Mountain', 'ج ب ل', 'বিশেষ্য', 39, 46, 4),
  _w('سَمِيع', 'Samee\'', 'সর্বশ্রোতা', 'All-Hearing', 'س م ع', 'বিশেষ্য', 39,
      46, 5),

  // Day 47 (227–231)
  _w('حِسَاب', 'Hisaab', 'হিসাব', 'Reckoning', 'ح س ب', 'বিশেষ্য', 38, 47, 1),
  _w('ضَلَٰل', 'Dalaal', 'পথভ্রষ্টতা', 'Misguidance', 'ض ل ل', 'বিশেষ্য', 38,
      47, 2),
  _w('مُحْسِن', 'Muhsin', 'সৎকর্মপরায়ণ', 'Doer of good', 'ح س ن', 'বিশেষ্য',
      38, 47, 3),
  _w('بَشَر', 'Bashar', 'মানুষ', 'Human being', 'ب ش ر', 'বিশেষ্য', 37, 47, 4),
  _w('ذَنب', 'Dhanb', 'গুনাহ/পাপ', 'Sin', 'ذ ن ب', 'বিশেষ্য', 37, 47, 5),

  // Day 48 (232–236)
  _w('سُلْطَٰن', 'Sultaan', 'কর্তৃত্ব/দলিল', 'Authority', 'س ل ط', 'বিশেষ্য',
      37, 48, 1),
  _w('كُفْر', 'Kufr', 'কুফর/অবিশ্বাস', 'Disbelief', 'ك ف ر', 'বিশেষ্য', 37, 48,
      2),
  _w('سَيِّـَٔات', 'Sayyi\'aat', 'মন্দ কাজসমূহ', 'Bad deeds', 'س و أ',
      'বিশেষ্য', 36, 48, 3),
  _w('شَدِيد', 'Shadeed', 'কঠোর', 'Severe', 'ش د د', 'বিশেষণ', 36, 48, 4),
  _w('إِثْم', 'Ithm', 'পাপ', 'Sin/wrongdoing', 'أ ث م', 'বিশেষ্য', 35, 48, 5),

  // Day 49 (237–241)
  _w('مَتَٰع', 'Mataa\'', 'ভোগসামগ্রী', 'Provision/enjoyment', 'م ت ع',
      'বিশেষ্য', 35, 49, 1),
  _w('أُمّ', 'Umm', 'মা', 'Mother', 'أ م م', 'বিশেষ্য', 34, 49, 2),
  _w('فِتْنَة', 'Fitnah', 'পরীক্ষা/ফিতনা', 'Trial', 'ف ت ن', 'বিশেষ্য', 34, 49,
      3),
  _w('مُّرْسَل', 'Mursal', 'প্রেরিত (রাসূল)', 'Messenger (sent one)',
      'ر س ل', 'বিশেষ্য', 34, 49, 4),
  _w('مَرْيَم', 'Maryam', 'মারইয়াম (আ.)', 'Maryam (Mary)', null, 'নাম', 34,
      49, 5),

  // Day 50 (242–246)
  _w('مَّعْرُوف', 'Ma\'roof', 'সৎকাজ', 'That which is right', 'ع ر ف',
      'বিশেষ্য', 34, 50, 1),
  _w('مَّيِّت', 'Mayyit', 'মৃত', 'Dead', 'م و ت', 'বিশেষ্য', 34, 50, 2),
  _w('نَصِير', 'Naseer', 'সাহায্যকারী', 'Helper', 'ن ص ر', 'বিশেষ্য', 34, 50,
      3),
  _w('ءَالَآء', 'Aalaa', 'অনুগ্রহসমূহ', 'Favors/blessings', 'ا ل و',
      'বিশেষ্য', 34, 50, 4),
  _w('أَعْلَم', 'A\'lam', 'অধিক জ্ঞাত', 'Most knowing', 'ع ل م', 'বিশেষ্য', 33,
      50, 5),

  // Day 51 (247–250) — Milestone: 250 words complete
  _w('شَمْس', 'Shams', 'সূর্য', 'Sun', 'ش م س', 'বিশেষ্য', 33, 51, 1),
  _w('فَرِيق', 'Fareeq', 'দল/গোষ্ঠী', 'Group', 'ف ر ق', 'বিশেষ্য', 33, 51, 2),
  _w('كَذِب', 'Kadhib', 'মিথ্যা', 'Lie', 'ك ذ ب', 'বিশেষ্য', 33, 51, 3),
  _w('كَلَّا', 'Kallaa', 'কখনো না', 'Nay/never', null, 'অব্যয়', 33, 51, 4),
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
  int orderInDay, {
  String? note,
}) {
  return WordsCompanion.insert(
    arabic: arabic,
    transliteration: transliteration,
    banglaMeaning: banglaMeaning,
    englishMeaning: englishMeaning,
    root: root == null ? const Value.absent() : Value(root),
    wordType: wordType,
    occurrenceCount: occurrenceCount,
    occurrenceNote: note == null ? const Value.absent() : Value(note),
    dayNumber: dayNumber,
    orderInDay: orderInDay,
    verificationStatus: const Value('pending'),
  );
}
