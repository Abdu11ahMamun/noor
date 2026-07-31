import '../app_database.dart';

/// Full-ayah Bengali translations ("সম্পূর্ণ অর্থ" lines) for the 5 seeded
/// surahs, transcribed exactly from
/// quran-surah-breakdown-batch1-5surahs.md — the same source file used
/// for seed_surahs.dart/seed_surah_words.dart. 17 ayahs total.
///
/// This is a distinct thing from `example_ayahs.banglaTranslation` (which
/// covers only 13 individual WORDS' example ayahs) and from
/// `surah_words.banglaGloss` (word-by-word glosses) — this table holds
/// the translation of each ayah as one coherent sentence, for the Daily
/// Ayah Spark card (TRACKER Sprint 2.3).
///
/// `surahId` values (1–5) rely on seed_surahs.dart's 5 rows being
/// inserted first, in order, into an empty table — same assumption
/// seed_surah_words.dart already depends on.
final List<AyahTranslationsCompanion> seedAyahTranslations = [
  // Surah 1: Al-'Asr (surahId 1) — 3 ayahs
  _t(1, 1, 'সময়ের শপথ।'),
  _t(1, 2, 'নিশ্চয়ই মানুষ ক্ষতির মধ্যে রয়েছে।'),
  _t(1, 3,
      'তবে তারা ব্যতীত যারা ঈমান এনেছে, সৎকর্ম করেছে, একে অপরকে সত্যের '
      'উপদেশ দিয়েছে এবং একে অপরকে ধৈর্যের উপদেশ দিয়েছে।'),

  // Surah 2: Al-Kawthar (surahId 2) — 3 ayahs
  _t(2, 1, 'নিশ্চয়ই আমি আপনাকে কাওসার দান করেছি।'),
  _t(2, 2, 'কাজেই আপনার প্রতিপালকের উদ্দেশ্যে নামায পড়ুন এবং কুরবানী করুন।'),
  _t(2, 3, 'নিশ্চয়ই আপনার শত্রুই তো লেজবিহীন (নির্বংশ, স্মৃতিহীন)।'),

  // Surah 3: An-Nasr (surahId 3) — 3 ayahs
  _t(3, 1, 'যখন আল্লাহর সাহায্য ও বিজয় এসে যাবে।'),
  _t(3, 2, 'এবং তুমি মানুষকে দলে দলে আল্লাহর দ্বীনে প্রবেশ করতে দেখবে।'),
  _t(3, 3,
      'সুতরাং আপনি আপনার প্রতিপালকের সপ্রশংস পবিত্রতা ঘোষণা করুন এবং '
      'তাঁর কাছে ক্ষমা প্রার্থনা করুন। নিশ্চয়ই তিনি তওবা কবুলকারী।'),

  // Surah 4: Al-Ikhlas (surahId 4) — 4 ayahs
  _t(4, 1, 'বলুন, তিনি আল্লাহ, এক।'),
  _t(4, 2,
      'আল্লাহ অমুখাপেক্ষী (সকলে তাঁর মুখাপেক্ষী, তিনি কারো মুখাপেক্ষী নন)।'),
  _t(4, 3, 'তিনি কাউকে জন্ম দেননি এবং তাঁকেও জন্ম দেওয়া হয়নি।'),
  _t(4, 4, 'এবং তাঁর সমতুল্য কেউ নেই।'),

  // Surah 5: Quraysh (surahId 5) — 4 ayahs
  _t(5, 1, 'কুরাইশের (নিরাপদ বাণিজ্য) অভ্যাসের খাতিরে।'),
  _t(5, 2, 'তাদের শীত ও গ্রীষ্মকালীন (বাণিজ্য) সফরের অভ্যাসের কারণে।'),
  _t(5, 3, 'সুতরাং তারা যেন এই ঘরের (কাবার) রবের ইবাদত করে।'),
  _t(5, 4,
      'যিনি তাদের ক্ষুধার্ত অবস্থায় আহার দিয়েছেন এবং ভীতির মধ্যে '
      'নিরাপত্তা দিয়েছেন।'),
];

AyahTranslationsCompanion _t(int surahId, int ayahNo, String banglaText) {
  return AyahTranslationsCompanion.insert(
    surahId: surahId,
    ayahNo: ayahNo,
    banglaText: banglaText,
  );
}
