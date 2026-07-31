import 'package:drift/drift.dart';

import '../app_database.dart';

/// The 99 Names of Allah, ported from asma-ul-husna-tasbih-journey.jsx's
/// `NAMES` array (the standard popular/Tirmidhi-based enumeration).
///
/// **Authenticity caveat (see asma-ul-husna-notes-and-sourcing.md):** the
/// hadith that Allah has 99 names is authentic (Bukhari 6410/7392, Muslim
/// 2677). The specific enumerated LIST and its order — the one on every
/// poster and app, reproduced here — comes from a hadith in Tirmidhi
/// (3507) that at-Tirmidhi himself graded gharib (questionable), which
/// several major scholars consider a later addition. It's used here
/// because it's what users already know, not because its exact wording is
/// as firmly established as the core hadith. #99 As-Sabur is the clearest
/// case: it does not appear in this exact form in the Quran text at all.
///
/// `verificationStatus`: 'verified' when a real sourced occurrence count
/// exists for that name (≈25 of 99 — close to, though not identical to,
/// the source note's own "~22" estimate; the difference is because this
/// file operationalizes "sourced" as "has a citable occurrence count",
/// which is the single most checkable per-name claim, rather than
/// re-deriving the note's informal count). As-Sabur (#99) is force-set to
/// 'pending' regardless, because its "occurrence count" of 0 is a
/// disputed-authenticity flag, not a real sourced number — see its `fact`
/// text.
///
/// `occurrenceCount` for approximate source values (prefixed "~", e.g.
/// "~92") is stored as the plain integer with the approximation dropped —
/// Names99 has no note column for this nuance (unlike Words), and adding
/// one for ~13 rows was judged out of scope for this pass; flagged here
/// and in the M4 report.
final List<Names99Companion> seedNames99 = [
  _n(1, 'الرَّحْمَٰن', 'Ar-Rahman', 'পরম করুণাময়', 'The Most Gracious', 57,
      '১:১',
      fact: '১১৩টি সূরার মধ্যে ১১৩টিই এই নাম দিয়ে শুরু হয় (বিসমিল্লাহ্‌র '
          'মাধ্যমে) — একমাত্র ব্যতিক্রম সূরা আত-তাওবাহ।'),
  _n(2, 'الرَّحِيم', 'Ar-Raheem', 'পরম দয়ালু', 'The Most Merciful', 116, '১:১',
      fact: 'রাহমান ও রাহীম — একই মূল (র-হ-ম) থেকে দুটি ভিন্ন গভীরতার দয়া '
          'বোঝাতে আলাদা নাম, একসাথে ব্যবহৃত হয় প্রতিটি সূরার শুরুতে।'),
  _n(3, 'الْمَلِك', 'Al-Malik', 'প্রকৃত অধিপতি', 'The King', null, '৫৯:২৩'),
  _n(4, 'الْقُدُّوس', 'Al-Quddus', 'পরম পবিত্র', 'The Most Holy', 2, '৬২:১',
      fact: 'ফেরেশতারা রুকু-সিজদায় "সুব্বুহুন কুদ্দুস" বলে তাসবীহ পাঠ '
          'করতেন — নবীজিও এই বাক্য শিখিয়েছেন।'),
  _n(5, 'السَّلَام', 'As-Salam', 'শান্তিদাতা', 'The Source of Peace', 1,
      '৫৯:২৩',
      fact: 'এই একই মূল থেকে "সালাম" শব্দ — মুসলিমদের দৈনন্দিন অভিবাদন '
          'সরাসরি আল্লাহর এই নাম থেকে উৎসারিত।'),
  _n(6, 'الْمُؤْمِن', 'Al-Mu\'min', 'নিরাপত্তাদাতা', 'The Granter of Security',
      1, '৫৯:২৩'),
  _n(7, 'الْمُهَيْمِن', 'Al-Muhaymin', 'রক্ষণাবেক্ষণকারী', 'The Guardian',
      null, '৫৯:২৩'),
  _n(8, 'الْعَزِيز', 'Al-Aziz', 'পরাক্রমশালী', 'The Almighty', 92, '৩:৬'),
  _n(9, 'الْجَبَّار', 'Al-Jabbar', 'মহাপরাক্রমশালী', 'The Compeller', 1,
      '৫৯:২৩'),
  _n(10, 'الْمُتَكَبِّر', 'Al-Mutakabbir', 'মহিমান্বিত', 'The Supreme', 1,
      '৫৯:২৩',
      fact: 'নাম #৬ থেকে #১০ পর্যন্ত পাঁচটি নামই একটিমাত্র আয়াতে (৫৯:২৩) '
          'পরপর এসেছে — কুরআনের সবচেয়ে ঘন নাম-সমাহার।'),
  _n(11, 'الْخَالِق', 'Al-Khaliq', 'সৃষ্টিকর্তা', 'The Creator', null,
      '৫৯:২৪'),
  _n(12, 'الْبَارِئ', 'Al-Bari\'', 'সুবিন্যাসকারী', 'The Evolver', null,
      '৫৯:২৪'),
  _n(13, 'الْمُصَوِّر', 'Al-Musawwir', 'রূপদানকারী', 'The Fashioner', null,
      '৫৯:২৪'),
  _n(14, 'الْغَفَّار', 'Al-Ghaffar', 'বার বার ক্ষমাকারী', 'The Ever-Forgiving',
      null, '২০:৮২'),
  _n(15, 'الْقَهَّار', 'Al-Qahhar', 'পরম দমনকারী', 'The Subduer', null,
      '১৩:১৬'),
  _n(16, 'الْوَهَّاب', 'Al-Wahhab', 'প্রকৃত দাতা', 'The Bestower', null,
      '৩৮:৯'),
  _n(17, 'الرَّزَّاق', 'Ar-Razzaq', 'রিযিকদাতা', 'The Provider', null,
      '৫১:৫৮'),
  _n(18, 'الْفَتَّاح', 'Al-Fattah', 'বিজয়দাতা', 'The Opener/Judge', null,
      '৩৪:২৬'),
  _n(19, 'الْعَلِيم', 'Al-Alim', 'সর্বজ্ঞ', 'The All-Knowing', 157, '২:৩২'),
  _n(20, 'الْقَابِض', 'Al-Qabid', 'সংকোচনকারী', 'The Constrictor', null,
      '২:২৪৫'),
  _n(21, 'الْبَاسِط', 'Al-Basit', 'প্রসারণকারী', 'The Expander', null,
      '২:২৪৫'),
  _n(22, 'الْخَافِض', 'Al-Khafid', 'অবনতকারী', 'The Abaser', null, null),
  _n(23, 'الرَّافِع', 'Ar-Rafi\'', 'উন্নতকারী', 'The Exalter', null, '৬:৮৩'),
  _n(24, 'الْمُعِزّ', 'Al-Mu\'izz', 'সম্মানদাতা', 'The Honourer', null,
      '৩:২৬'),
  _n(25, 'الْمُذِلّ', 'Al-Mudhill', 'অপমানকারী', 'The Humiliator', null,
      '৩:২৬'),
  _n(26, 'السَّمِيع', 'As-Sami\'', 'সর্বশ্রোতা', 'The All-Hearing', 45,
      '২:১২৭'),
  _n(27, 'الْبَصِير', 'Al-Basir', 'সর্বদ্রষ্টা', 'The All-Seeing', 42, '৪:৫৮'),
  _n(28, 'الْحَكَم', 'Al-Hakam', 'বিচারক', 'The Judge', null, null),
  _n(29, 'الْعَدْل', 'Al-\'Adl', 'ন্যায়বিচারক', 'The Just', null, null),
  _n(30, 'اللَّطِيف', 'Al-Latif', 'সূক্ষ্মদর্শী', 'The Subtle', null,
      '৬৭:১৪'),
  _n(31, 'الْخَبِير', 'Al-Khabir', 'সম্যক অবগত', 'The All-Aware', 45, '৬:১৮'),
  _n(32, 'الْحَلِيم', 'Al-Halim', 'সহনশীল', 'The Forbearing', null, '২:২৩৫'),
  _n(33, 'الْعَظِيم', 'Al-\'Azim', 'মহান', 'The Magnificent', 9, '২:২৫৫',
      fact: '৩৩ নম্বর বেড — একটি ঐতিহ্যবাহী তসবীহতে ঠিক এখানেই প্রথম '
          'বিভাজক দানা থাকে।'),
  _n(34, 'الْغَفُور', 'Al-Ghafur', 'ক্ষমাশীল', 'The Oft-Forgiving', 91,
      '২:১৭৩'),
  _n(35, 'الشَّكُور', 'Ash-Shakur', 'গুণগ্রাহী', 'The Most Appreciative', null,
      '৩৫:৩০'),
  _n(36, 'الْعَلِيّ', 'Al-\'Aliyy', 'সমুন্নত', 'The Most High', null,
      '২:২৫৫'),
  _n(37, 'الْكَبِير', 'Al-Kabir', 'বৃহৎ', 'The Most Great', null, '১৩:৯'),
  _n(38, 'الْحَفِيظ', 'Al-Hafiz', 'সংরক্ষণকারী', 'The Preserver', null,
      '১১:৫৭'),
  _n(39, 'الْمُقِيت', 'Al-Muqit', 'রিযিক ও শক্তিদাতা', 'The Sustainer', null,
      '৪:৮৫'),
  _n(40, 'الْحَسِيب', 'Al-Hasib', 'হিসাবগ্রহণকারী', 'The Reckoner', null,
      '৪:৬'),
  _n(41, 'الْجَلِيل', 'Al-Jalil', 'মর্যাদাবান', 'The Majestic', null, '৫৫:২৭'),
  _n(42, 'الْكَرِيم', 'Al-Karim', 'মহানুভব দাতা', 'The Generous', 27, '৮২:৬'),
  _n(43, 'الرَّقِيب', 'Ar-Raqib', 'পর্যবেক্ষক', 'The Watchful', null, '৪:১'),
  _n(44, 'الْمُجِيب', 'Al-Mujib', 'দোয়া কবুলকারী', 'The Responsive', null,
      '১১:৬১'),
  _n(45, 'الْوَاسِع', 'Al-Wasi\'', 'প্রশস্ত/উদার', 'The All-Encompassing', 6,
      '২:১১৫'),
  _n(46, 'الْحَكِيم', 'Al-Hakim', 'প্রজ্ঞাময়', 'The All-Wise', 84, '২:৩২'),
  _n(47, 'الْوَدُود', 'Al-Wadud', 'স্নেহময়', 'The Loving', null, '১১:৯০'),
  _n(48, 'الْمَجِيد', 'Al-Majid', 'মহিমান্বিত', 'The Glorious', null,
      '১১:৭৩'),
  _n(49, 'الْبَاعِث', 'Al-Ba\'ith', 'পুনরুত্থানকারী', 'The Resurrector', null,
      '২২:৭'),
  _n(50, 'الشَّهِيد', 'Ash-Shahid', 'সাক্ষী', 'The Witness', null, '৪:৭৯'),
  _n(51, 'الْحَقّ', 'Al-Haqq', 'সত্য', 'The Truth', 10, '২২:৬'),
  _n(52, 'الْوَكِيل', 'Al-Wakil', 'কর্মবিধায়ক', 'The Trustee', null, '৩:১৭৩'),
  _n(53, 'الْقَوِيّ', 'Al-Qawiyy', 'শক্তিশালী', 'The Most Strong', null,
      '২২:৪০'),
  _n(54, 'الْمَتِين', 'Al-Matin', 'সুদৃঢ়', 'The Firm', null, '৫১:৫৮'),
  _n(55, 'الْوَلِيّ', 'Al-Waliyy', 'অভিভাবক', 'The Protecting Friend', 86,
      '৪২:২৮'),
  _n(56, 'الْحَمِيد', 'Al-Hamid', 'প্রশংসিত', 'The Praiseworthy', null,
      '১৪:৮'),
  _n(57, 'الْمُحْصِي', 'Al-Muhsi', 'গণনাকারী', 'The Accounter', null,
      '৭২:২৮'),
  _n(58, 'الْمُبْدِئ', 'Al-Mubdi\'', 'সূচনাকারী', 'The Originator', null,
      '৮৫:১৩'),
  _n(59, 'الْمُعِيد', 'Al-Mu\'id', 'পুনরাবর্তনকারী', 'The Restorer', null,
      '৮৫:১৩'),
  _n(60, 'الْمُحْيِي', 'Al-Muhyi', 'জীবনদাতা', 'The Giver of Life', null,
      '৩০:৫০'),
  _n(61, 'الْمُمِيت', 'Al-Mumit', 'মৃত্যুদাতা', 'The Bringer of Death', null,
      '৩:১৫৬'),
  _n(62, 'الْحَيّ', 'Al-Hayy', 'চিরঞ্জীব', 'The Ever-Living', 5, '২:২৫৫',
      fact: 'সবসময় "আল-কাইয়্যুম"-এর সাথে জোড়ায় আসে — কখনো একা নয়। '
          'নবীজি কষ্টের সময় "ইয়া হাইয়্যু ইয়া কাইয়্যুম" বলে দোয়া করতেন।'),
  _n(63, 'الْقَيُّوم', 'Al-Qayyum', 'চিরস্থায়ী রক্ষক', 'The Self-Subsisting',
      3, '২:২৫৫',
      fact: 'কুরআনে ঠিক ৩ বার এসেছে — প্রতিবারই "আল-হাইয়্যু"-এর ঠিক পরে, '
          'কখনো একা নয়।'),
  _n(64, 'الْوَاجِد', 'Al-Wajid', 'প্রাচুর্যশীল', 'The Perceiver', null,
      null),
  _n(65, 'الْمَاجِد', 'Al-Majid', 'সম্মানিত', 'The Illustrious', null,
      '১১:৭৩'),
  _n(66, 'الْوَاحِد', 'Al-Wahid', 'একক', 'The One', null, '১৩:১৬',
      fact: 'বেড #৬৬ — তসবীহর দ্বিতীয় ঐতিহ্যবাহী বিভাজক দানা এখানেই, '
          '"একত্ব"-এর নামে।'),
  _n(67, 'الْأَحَد', 'Al-Ahad', 'অদ্বিতীয়', 'The Unique', 1, '১১২:১',
      fact: 'সূরা আল-ইখলাসে ঠিক একবার এসেছে — অথচ এটিই তাওহীদের সবচেয়ে '
          'ঘনীভূত ঘোষণা।'),
  _n(68, 'الصَّمَد', 'As-Samad', 'অমুখাপেক্ষী', 'The Eternal Refuge', 1,
      '১১২:২',
      fact: 'পুরো কুরআনে ঠিক একবারই এসেছে — সূরা আল-ইখলাসে, "আহাদ"-এর ঠিক '
          'পরের আয়াতে।'),
  _n(69, 'الْقَادِر', 'Al-Qadir', 'ক্ষমতাবান', 'The Able', 45, '৬:৬৫'),
  _n(70, 'الْمُقْتَدِر', 'Al-Muqtadir', 'পূর্ণ ক্ষমতাবান', 'The Powerful',
      null, '৫৪:৪২'),
  _n(71, 'الْمُقَدِّم', 'Al-Muqaddim', 'অগ্রবর্তীকারী', 'The Expediter', null,
      null),
  _n(72, 'الْمُؤَخِّر', 'Al-Mu\'akhkhir', 'পশ্চাদবর্তীকারী', 'The Delayer',
      null, null),
  _n(73, 'الْأَوَّل', 'Al-Awwal', 'অনাদি', 'The First', null, '৫৭:৩',
      fact: 'এই ৪টি নাম (#৭৩-৭৬) একটিমাত্র আয়াতে (৫৭:৩) একসাথে আসে — "তিনিই '
          'প্রথম, তিনিই শেষ, তিনিই প্রকাশ্য, তিনিই গোপন"।'),
  _n(74, 'الْآخِر', 'Al-Akhir', 'অনন্ত', 'The Last', null, '৫৭:৩',
      fact: 'দেখুন #৭৩-এর নোট — চারটি "cosmic" নামের একটি, একই আয়াতে '
          'একত্রে।'),
  _n(75, 'الظَّاهِر', 'Az-Zahir', 'প্রকাশ্য', 'The Manifest', null, '৫৭:৩',
      fact: 'দেখুন #৭৩-এর নোট।'),
  _n(76, 'الْبَاطِن', 'Al-Batin', 'গুপ্ত', 'The Hidden', null, '৫৭:৩',
      fact: 'দেখুন #৭৩-এর নোট — এই চারটি নাম একসাথে "সময় ও স্থানের ঊর্ধ্বে '
          'আল্লাহ" ধারণাটি সম্পূর্ণ করে।'),
  _n(77, 'الْوَالِي', 'Al-Wali', 'পরিচালক', 'The Governor', null, '১৩:১১'),
  _n(78, 'الْمُتَعَالِي', 'Al-Muta\'ali', 'অতি উচ্চ', 'The Most Exalted',
      null, '১৩:৯'),
  _n(79, 'الْبَرّ', 'Al-Barr', 'কল্যাণকারী', 'The Source of Goodness', null,
      '৫২:২৮'),
  _n(80, 'التَّوَّاب', 'At-Tawwab', 'তওবা কবুলকারী', 'The Ever-Relenting', 6,
      '২:৩৭',
      fact: 'আপনার Refrain সেগমেন্টের #৪ ("আত-তাওয়াবুর রাহীম")-এর সাথে '
          'সরাসরি যুক্ত।'),
  _n(81, 'الْمُنْتَقِم', 'Al-Muntaqim', 'প্রতিশোধগ্রহণকারী', 'The Avenger',
      null, '৩২:২২'),
  _n(82, 'الْعَفُوّ', 'Al-\'Afuww', 'ক্ষমাকারী', 'The Pardoner', null,
      '৪:৯৯'),
  _n(83, 'الرَّءُوف', 'Ar-Ra\'uf', 'অতি স্নেহশীল', 'The Compassionate', null,
      '২:১৪৩'),
  _n(84, 'مَالِكُ الْمُلْك', 'Malik-ul-Mulk', 'সার্বভৌম অধিপতি',
      'Owner of Sovereignty', null, '৩:২৬'),
  _n(85, 'ذُو الْجَلَالِ وَالْإِكْرَام', 'Dhul-Jalali wal-Ikram',
      'মহিমা ও সম্মানের অধিকারী', 'Lord of Majesty and Honour', null,
      '৫৫:২৭'),
  _n(86, 'الْمُقْسِط', 'Al-Muqsit', 'ন্যায্যতাদানকারী', 'The Equitable', null,
      '২১:৪৭'),
  _n(87, 'الْجَامِع', 'Al-Jami\'', 'একত্রকারী', 'The Gatherer', null,
      '৩:৯'),
  _n(88, 'الْغَنِيّ', 'Al-Ghani', 'অভাবমুক্ত', 'The Self-Sufficient', null,
      '২:২৬৭'),
  _n(89, 'الْمُغْنِي', 'Al-Mughni', 'অভাবমুক্তকারী', 'The Enricher', null,
      '৯:২৮'),
  _n(90, 'الْمَانِع', 'Al-Mani\'', 'প্রতিরোধকারী', 'The Preventer', null,
      null),
  _n(91, 'الضَّار', 'Ad-Darr', 'ক্ষতিসাধনকারী', 'The Distresser', null, null),
  _n(92, 'النَّافِع', 'An-Nafi\'', 'উপকারদাতা', 'The Propitious', null, null),
  _n(93, 'النُّور', 'An-Nur', 'আলো', 'The Light', null, '২৪:৩৫'),
  _n(94, 'الْهَادِي', 'Al-Hadi', 'পথপ্রদর্শক', 'The Guide', null, '২২:৫৪'),
  _n(95, 'الْبَدِيع', 'Al-Badi\'', 'অভিনব স্রষ্টা', 'The Incomparable', null,
      '২:১১৭'),
  _n(96, 'الْبَاقِي', 'Al-Baqi', 'চিরস্থায়ী', 'The Everlasting', null,
      '৫৫:২৭'),
  _n(97, 'الْوَارِث', 'Al-Warith', 'উত্তরাধিকারী', 'The Inheritor', null,
      '১৫:২৩'),
  _n(98, 'الرَّشِيد', 'Ar-Rashid', 'সঠিক পথনির্দেশক', 'The Guide to Right Path',
      null, null),
  _n(99, 'الصَّبُور', 'As-Sabur', 'পরম ধৈর্যশীল', 'The Patient', 0, '—',
      fact: '⚠️ সততার খাতিরে: এই শব্দটি হুবহু এই রূপে কুরআনে নেই। এটি "সবর" '
          '(ধৈর্য) ধারণা থেকে পণ্ডিতদের অনুমিত — জনপ্রিয় তালিকায় থাকলেও '
          'এর সরাসরি কুরআনি ভিত্তি নেই। Hafiz expert-এর সিদ্ধান্ত নেওয়া '
          'জরুরি এটি রাখা হবে কিনা।'),
];

Names99Companion _n(
  int position,
  String arabic,
  String transliteration,
  String bangla,
  String english,
  int? occurrenceCount,
  String? ref, {
  String? fact,
}) {
  final verified = position != 99 && occurrenceCount != null;
  return Names99Companion.insert(
    position: position,
    arabic: arabic,
    transliteration: transliteration,
    bangla: bangla,
    english: english,
    occurrenceCount: occurrenceCount == null
        ? const Value.absent()
        : Value(occurrenceCount),
    refText: ref == null ? const Value.absent() : Value(ref),
    hookFactBn: fact == null ? const Value.absent() : Value(fact),
    verificationStatus: Value(verified ? 'verified' : 'pending'),
  );
}
