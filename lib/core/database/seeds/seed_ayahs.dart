import 'package:drift/drift.dart';

import '../app_database.dart';

/// Example ayahs — deliberately a SMALL, honest subset.
///
/// The master word lists give a reference ayah POINTER (surah:ayah number)
/// for most Phase 1 words, but not the ayah's full Arabic text or Bengali
/// translation — only the number. Full, verified ayah text only exists
/// (as of this seed) for the 5 surahs in seed_surahs.dart /
/// seed_surah_words.dart.
///
/// So this file seeds a real example_ayahs row ONLY for the words whose
/// declared reference ayah happens to fall inside one of those 5 surahs
/// (13 words, cross-checked by hand against
/// quran-250-words-master-list.md's রেফ. column). For every other word,
/// no row is seeded — do NOT fabricate Quran text to fill the gap. Once a
/// full ayah-text data source is integrated (e.g. Tanzil project text),
/// the remaining ~237 reference pointers can be resolved into real rows.
///
/// Word IDs are the same position-based assumption used in the seed_words
/// files: word #N in Phase 1 is Words.id == N, because seed_words.dart's
/// 116 rows are inserted first, in order, into an empty table.
///
/// KNOWN CAVEAT: the vocab list's Arabic form is the bare/lemma form
/// (e.g. "الْإِنْسَان"), while the word as it actually appears in the ayah
/// may carry a grammatical case ending (e.g. "الْإِنْسَانَ" — accusative).
/// The flashcard screen's current highlight logic does an exact substring
/// match, so highlighting will silently fail to highlight these forms
/// until that matching is normalized — a UI-layer follow-up, not a data
/// error.
final List<ExampleAyahsCompanion> seedAyahs = [
  // Surah 112 Al-Ikhlas, ayah 1 — قُلْ هُوَ اللَّهُ أَحَدٌ
  // "বলুন, তিনি আল্লাহ, এক।"
  _a(wordId: 1, surahNo: 112, ayahNo: 1), // Allah
  _a(wordId: 3, surahNo: 112, ayahNo: 1), // Huwa
  _a(wordId: 81, surahNo: 112, ayahNo: 1), // Qul
  _a(wordId: 82, surahNo: 112, ayahNo: 1), // Ahad

  // Surah 112 Al-Ikhlas, ayah 3 — لَمْ يَلِدْ وَلَمْ يُولَدْ
  // "তিনি কাউকে জন্ম দেননি এবং তাঁকেও জন্ম দেওয়া হয়নি।"
  _a(wordId: 83, surahNo: 112, ayahNo: 3), // Lam

  // Surah 103 Al-'Asr, ayah 2 — إِنَّ الْإِنْسَانَ لَفِي خُسْرٍ
  // "নিশ্চয়ই মানুষ ক্ষতির মধ্যে রয়েছে।"
  _a(wordId: 63, surahNo: 103, ayahNo: 2), // Al-Insaan

  // Surah 103 Al-'Asr, ayah 3 — إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا
  // الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ
  // "তবে তারা ব্যতীত যারা ঈমান এনেছে, সৎকর্ম করেছে, একে অপরকে সত্যের
  // উপদেশ দিয়েছে এবং একে অপরকে ধৈর্যের উপদেশ দিয়েছে।"
  _a(wordId: 64, surahNo: 103, ayahNo: 3), // Illaa
  _a(wordId: 65, surahNo: 103, ayahNo: 3), // Aamanoo
  _a(wordId: 66, surahNo: 103, ayahNo: 3), // Al-Haqq

  // Surah 110 An-Nasr, ayah 1 — إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ
  // "যখন আল্লাহর সাহায্য ও বিজয় এসে যাবে।"
  _a(wordId: 75, surahNo: 110, ayahNo: 1), // Idhaa
  _a(wordId: 76, surahNo: 110, ayahNo: 1), // Jaa'a
  _a(wordId: 85, surahNo: 110, ayahNo: 1), // Nasr

  // Surah 110 An-Nasr, ayah 2 — وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ
  // اللَّهِ أَفْوَاجًا
  // "এবং তুমি মানুষকে দলে দলে আল্লাহর দ্বীনে প্রবেশ করতে দেখবে।"
  _a(wordId: 77, surahNo: 110, ayahNo: 2), // An-Naas
];

const _ayahText = {
  '112:1': 'قُلْ هُوَ اللَّهُ أَحَدٌ',
  '112:3': 'لَمْ يَلِدْ وَلَمْ يُولَدْ',
  '103:2': 'إِنَّ الْإِنْسَانَ لَفِي خُسْرٍ',
  '103:3':
      'إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ',
  '110:1': 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
  '110:2': 'وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا',
};

const _ayahTranslation = {
  '112:1': 'বলুন, তিনি আল্লাহ, এক।',
  '112:3': 'তিনি কাউকে জন্ম দেননি এবং তাঁকেও জন্ম দেওয়া হয়নি।',
  '103:2': 'নিশ্চয়ই মানুষ ক্ষতির মধ্যে রয়েছে।',
  '103:3':
      'তবে তারা ব্যতীত যারা ঈমান এনেছে, সৎকর্ম করেছে, একে অপরকে সত্যের উপদেশ দিয়েছে এবং একে অপরকে ধৈর্যের উপদেশ দিয়েছে।',
  '110:1': 'যখন আল্লাহর সাহায্য ও বিজয় এসে যাবে।',
  '110:2': 'এবং তুমি মানুষকে দলে দলে আল্লাহর দ্বীনে প্রবেশ করতে দেখবে।',
};

ExampleAyahsCompanion _a({
  required int wordId,
  required int surahNo,
  required int ayahNo,
}) {
  final key = '$surahNo:$ayahNo';
  return ExampleAyahsCompanion.insert(
    wordId: wordId,
    surahNo: surahNo,
    ayahNo: ayahNo,
    arabicText: Value(_ayahText[key]),
    banglaTranslation: Value(_ayahTranslation[key]),
  );
}
