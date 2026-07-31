import '../app_database.dart';

/// The 5 surahs from quran-surah-breakdown-batch1-5surahs.md.
///
/// Source's own sourcing note: Al-Ikhlas's word analysis was directly
/// verified against the Quranic Arabic Corpus in-session; the other 4
/// follow the same method but weren't live-verified this session (well-
/// known, uncontroversial, simple texts — still recommended for Hafiz
/// sign-off, same as everything else in this project).
///
/// Row IDs are relied on in seed_surah_words.dart to equal 1-based list
/// position, on the assumption these 5 rows are inserted first, in order,
/// into an empty table.
final List<SurahsCompanion> seedSurahs = [
  SurahsCompanion.insert(
    surahNo: 103,
    nameAr: 'العصر',
    nameBn: 'আল-আসর',
    nameMeaningBn: 'সময়',
    ayatCount: 3,
    revelation: 'মাক্কী',
    contextNoteBn: 'কুরআনের সংক্ষিপ্ততম সূরাগুলোর একটি — সাফল্যের ৪টি শর্ত '
        'একত্রে বর্ণিত হয়েছে: ঈমান, সৎকর্ম, সত্যের প্রচার, ধৈর্য।',
  ),
  SurahsCompanion.insert(
    surahNo: 108,
    nameAr: 'الكوثر',
    nameBn: 'আল-কাওসার',
    nameMeaningBn: 'প্রাচুর্য',
    ayatCount: 3,
    revelation: 'মাক্কী',
    contextNoteBn: 'কুরআনের সবচেয়ে ছোট সূরা — মাত্র ১০টি আরবি শব্দ, অথচ প্রতি '
        'রাকাতে সবচেয়ে বেশি পঠিত সূরাগুলোর একটি।',
  ),
  SurahsCompanion.insert(
    surahNo: 110,
    nameAr: 'النصر',
    nameBn: 'আন-নাসর',
    nameMeaningBn: 'সাহায্য',
    ayatCount: 3,
    revelation: 'মাদানী',
    contextNoteBn: 'নবীজির জীবনের শেষ দিকে অবতীর্ণ পূর্ণাঙ্গ সূরা — বিজয়ের '
        'মুহূর্তেও আল্লাহর কাছে ক্ষমা চাওয়ার শিক্ষা দেয়।',
  ),
  SurahsCompanion.insert(
    surahNo: 112,
    nameAr: 'الإخلاص',
    nameBn: 'আল-ইখলাস',
    nameMeaningBn: 'একনিষ্ঠতা',
    ayatCount: 4,
    revelation: 'মাক্কী',
    contextNoteBn: 'কুরআনের ১/৩ সমতুল্য বলে হাদিসে বর্ণিত — মাত্র ১৫টি শব্দে '
        'সম্পূর্ণ তাওহীদের সারমর্ম।',
  ),
  SurahsCompanion.insert(
    surahNo: 106,
    nameAr: 'قريش',
    nameBn: 'কুরাইশ',
    nameMeaningBn: 'কুরাইশ (গোত্রের নাম)',
    ayatCount: 4,
    revelation: 'মাক্কী',
    contextNoteBn: 'কুরাইশ গোত্রের প্রতি আল্লাহর অনুগ্রহের বর্ণনা — সূরা '
        'আল-ফীলের ঠিক পরেই আসে এবং একই ঘটনার ধারাবাহিকতা বহন করে।',
  ),
];
