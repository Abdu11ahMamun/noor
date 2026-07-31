import 'package:drift/drift.dart';

import '../app_database.dart';

/// Word-by-word breakdown for the 5 seeded surahs, transcribed exactly
/// from quran-surah-breakdown-batch1-5surahs.md.
///
/// `linkedWordId` implements the spec's "word bridge" — it's set whenever
/// the source's "চেনা শব্দ" (known word) column names a specific vocab-list
/// word. The source cites words as "Phase1 #N" / "Phase2 #N", and both
/// phases use ONE continuous 1–250 numbering (confirmed against both word
/// list files), so the cited N is used directly as `linkedWordId` — it
/// equals the seeded Word's id under the position-based assumption
/// documented in seed_words.dart / seed_words_phase2.dart.
///
/// Three data-fidelity notes (nothing silently dropped, but flagging the
/// simplifications):
/// 1. A few source cells name TWO vocab words at once for one Arabic
///    phrase (e.g. Al-Ikhlas 3:1 "لَمْ يَلِدْ" cites both Phase1 #83 "lam"
///    and Phase2 #187 "walad"; Quraysh 4:3 "مِّن جُوعٍ" cites Phase1 #44
///    "min" only, leaving "jū'" uncited). `linkedWordId` is a single
///    nullable column, so only the FIRST-cited word is linked; the rest
///    of the phrase's link is not captured. A `linkedWordIds` (plural)
///    column would be needed to fix this properly.
/// 2. Rows the source marks "(পুনরাবৃত্তি)" (repetition) — i.e. the same
///    Arabic phrase recurring within one ayah without a fresh citation —
///    are seeded with `linkedWordId: null` even though they repeat an
///    earlier linked word, since the source itself doesn't restate the
///    citation for that occurrence.
/// 3. An-Nasr 3:7 "تَوَّابًا" is cited by the source as "Refrain #৪" (a
///    refrains-segment cross-reference, not a vocab word) — this can't be
///    represented by `linkedWordId` (which only references Words), so it
///    is left unlinked here.
///
/// `root` is nullable and only set where the source gives one (particles/
/// pronouns and a few nouns have none).
///
/// `surahId` values (1–5) rely on seed_surahs.dart's 5 rows being
/// inserted first, in order, into an empty table.
final List<SurahWordsCompanion> seedSurahWords = [
  // ── Surah 1: Al-'Asr (surahId 1) ──────────────────────────────────
  // Ayah 1 — وَالْعَصْرِ
  _n(1, 1, 1, 'وَالْعَصْرِ', 'Wal-\'Aṣr', 'শপথ সময়ের (কালের)', 'ع ص ر'),

  // Ayah 2 — إِنَّ الْإِنْسَانَ لَفِي خُسْرٍ
  _k(1, 2, 1, 'إِنَّ', 'Inna', 'নিশ্চয়ই', null, 50),
  _k(1, 2, 2, 'الْإِنْسَانَ', 'Al-Insāna', 'মানুষ', null, 63),
  _k(1, 2, 3, 'لَفِي', 'Lafī', 'অবশ্যই মধ্যে আছে', null, 54),
  _n(1, 2, 4, 'خُسْرٍ', 'Khusrin', 'ক্ষতির (মধ্যে)', 'خ س ر'),

  // Ayah 3 — إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا
  // بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ
  _k(1, 3, 1, 'إِلَّا', 'Illā', 'ব্যতীত', null, 64),
  _k(1, 3, 2, 'الَّذِينَ', 'Alladhīna', 'যারা', null, 31),
  _k(1, 3, 3, 'آمَنُوا', 'Āmanū', 'ঈমান এনেছে', 'أ م ن', 65),
  _k(1, 3, 4, 'وَعَمِلُوا', 'wa \'Amilū', 'এবং কাজ করেছে', 'ع م ل', 93),
  _k(1, 3, 5, 'الصَّالِحَاتِ', 'Aṣ-Ṣāliḥāt', 'সৎকর্মসমূহ', 'ص ل ح', 23),
  _n(1, 3, 6, 'وَتَوَاصَوْا', 'wa Tawāṣaw', 'এবং একে অপরকে উপদেশ দিয়েছে',
      'و ص ي'),
  _k(1, 3, 7, 'بِالْحَقِّ', 'Bil-Ḥaqq', 'সত্যের ব্যাপারে', 'ح ق ق', 66),
  _n(1, 3, 8, 'وَتَوَاصَوْا', 'wa Tawāṣaw', 'এবং একে অপরকে উপদেশ দিয়েছে',
      'و ص ي'), // (পুনরাবৃত্তি)
  _n(1, 3, 9, 'بِالصَّبْرِ', 'Biṣ-Ṣabr', 'ধৈর্যের ব্যাপারে', 'ص ب ر'),

  // ── Surah 2: Al-Kawthar (surahId 2) ───────────────────────────────
  // Ayah 1 — إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ
  _n(2, 1, 1, 'إِنَّا', 'Innā', 'নিশ্চয়ই আমরা', null),
  _n(2, 1, 2, 'أَعْطَيْنَاكَ', 'A\'ṭaynāka', 'আমরা তোমাকে দিয়েছি', 'ع ط و'),
  _n(2, 1, 3, 'الْكَوْثَرَ', 'Al-Kawthar', 'কাওসার (প্রাচুর্য/জান্নাতের নদী)',
      'ك ث ر'),

  // Ayah 2 — فَصَلِّ لِرَبِّكَ وَانْحَرْ
  _k(2, 2, 1, 'فَصَلِّ', 'Fa Ṣalli', 'অতএব নামায পড়ো', 'ص ل و', 106),
  _k(2, 2, 2, 'لِرَبِّكَ', 'Li Rabbika', 'তোমার রবের উদ্দেশ্যে', 'ر ب ب', 27),
  _n(2, 2, 3, 'وَانْحَرْ', 'wan-Ḥar', 'এবং কুরবানী করো', 'ن ح ر'),

  // Ayah 3 — إِنَّ شَانِئَكَ هُوَ الْأَبْتَرُ
  _k(2, 3, 1, 'إِنَّ', 'Inna', 'নিশ্চয়ই', null, 50),
  _n(2, 3, 2, 'شَانِئَكَ', 'Shāni\'aka', 'তোমার শত্রু', 'ش ن أ'),
  _k(2, 3, 3, 'هُوَ', 'Huwa', 'সে-ই', null, 3),
  _n(2, 3, 4, 'الْأَبْتَرُ', 'Al-Abtar', 'নির্বংশ/বিচ্ছিন্ন', 'ب ت ر'),

  // ── Surah 3: An-Nasr (surahId 3) ───────────────────────────────────
  // Ayah 1 — إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ
  _k(3, 1, 1, 'إِذَا', 'Idhā', 'যখন', null, 75),
  _k(3, 1, 2, 'جَاءَ', 'Jā\'a', 'এসেছে/আসে', 'ج ي ء', 76),
  _k(3, 1, 3, 'نَصْرُ', 'Naṣru', 'সাহায্য (এর)', 'ن ص ر', 85),
  _k(3, 1, 4, 'اللَّهِ', 'Allāhi', 'আল্লাহর', null, 1),
  _k(3, 1, 5, 'وَالْفَتْحُ', 'wal-Fatḥ', 'এবং বিজয়', 'ف ت ح', 80),

  // Ayah 2 — وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا
  _n(3, 2, 1, 'وَرَأَيْتَ', 'wa Ra\'ayta', 'এবং তুমি দেখবে', 'ر أ ي'),
  _k(3, 2, 2, 'النَّاسَ', 'An-Nāsa', 'মানুষদেরকে', null, 77),
  _n(3, 2, 3, 'يَدْخُلُونَ', 'Yadkhulūna', 'তারা প্রবেশ করছে', 'د خ ل'),
  _k(3, 2, 4, 'فِي', 'Fī', 'মধ্যে', null, 54),
  _k(3, 2, 5, 'دِينِ', 'Dīni', 'দ্বীনের (মধ্যে)', 'د ي ن', 25),
  _k(3, 2, 6, 'اللَّهِ', 'Allāhi', 'আল্লাহর', null, 1),
  _n(3, 2, 7, 'أَفْوَاجًا', 'Afwājan', 'দলে দলে', 'ف و ج'),

  // Ayah 3 — فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ إِنَّهُ كَانَ تَوَّابًا
  _k(3, 3, 1, 'فَسَبِّحْ', 'Fa Sabbiḥ', 'অতএব তাসবীহ পড়ো', 'س ب ح', 109),
  _k(3, 3, 2, 'بِحَمْدِ', 'Bi Ḥamdi', 'তোমার রবের প্রশংসাসহ', 'ح م د', 16),
  _k(3, 3, 3, 'رَبِّكَ', 'Rabbika', 'তোমার রবের', 'ر ب ب', 27),
  _k(3, 3, 4, 'وَاسْتَغْفِرْهُ', 'was-Taghfirhu', 'এবং তাঁর কাছে ক্ষমা চাও',
      'غ ف ر', 179),
  _k(3, 3, 5, 'إِنَّهُ', 'Innahu', 'নিশ্চয়ই তিনি', null, 50),
  _n(3, 3, 6, 'كَانَ', 'Kāna', 'ছিলেন/আছেন', 'ك و ن'),
  // Cited by source as "Refrain #৪" (at-Tawwab), not a vocab word — see
  // file-level note 3; left unlinked.
  _n(3, 3, 7, 'تَوَّابًا', 'Tawwāban', 'তওবা কবুলকারী', 'ت و ب'),

  // ── Surah 4: Al-Ikhlas (surahId 4) ─────────────────────────────────
  // Ayah 1 — قُلْ هُوَ اللَّهُ أَحَدٌ
  _k(4, 1, 1, 'قُلْ', 'Qul', 'বলো', 'ق و ل', 81),
  _k(4, 1, 2, 'هُوَ', 'Huwa', 'তিনি', null, 3),
  _k(4, 1, 3, 'اللَّهُ', 'Allāhu', 'আল্লাহ', null, 1),
  _k(4, 1, 4, 'أَحَدٌ', 'Aḥad', 'এক/অদ্বিতীয়', null, 82),

  // Ayah 2 — اللَّهُ الصَّمَدُ
  _k(4, 2, 1, 'اللَّهُ', 'Allāhu', 'আল্লাহ', null, 1),
  _n(4, 2, 2, 'الصَّمَدُ', 'Aṣ-Ṣamad', 'অমুখাপেক্ষী/চিরস্থায়ী', 'ص م د'),

  // Ayah 3 — لَمْ يَلِدْ وَلَمْ يُولَدْ
  // Cites BOTH Phase1 #83 (lam) and Phase2 #187 (walad) — see file-level
  // note 1; only the first-cited word (83) is linked.
  _k(4, 3, 1, 'لَمْ يَلِدْ', 'Lam Yalid', 'তিনি জন্ম দেননি', 'و ل د', 83),
  _n(4, 3, 2, 'وَلَمْ يُولَدْ', 'wa Lam Yūlad', 'এবং তিনি জন্মগ্রহণ করেননি',
      'و ل د'), // (পুনরাবৃত্তি)

  // Ayah 4 — وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ
  _k(4, 4, 1, 'وَلَمْ يَكُن', 'wa Lam Yakun', 'এবং কখনো ছিল না', 'ك و ن', 83),
  _k(4, 4, 2, 'لَّهُ', 'Lahu', 'তাঁর জন্য', null, 43),
  _n(4, 4, 3, 'كُفُوًا', 'Kufuwan', 'সমতুল্য', 'ك ف أ'),
  _k(4, 4, 4, 'أَحَدٌ', 'Aḥad', 'কেউ', null, 82),

  // ── Surah 5: Quraysh (surahId 5) ───────────────────────────────────
  // Ayah 1 — لِإِيلَافِ قُرَيْشٍ
  _n(5, 1, 1, 'لِإِيلَافِ', 'Li Īlāfi', 'পরিচিতি/নিরাপত্তার কারণে', 'أ ل ف'),
  _n(5, 1, 2, 'قُرَيْشٍ', 'Quraysh', 'কুরাইশ (গোত্রের নাম)', null),

  // Ayah 2 — إِيلَافِهِمْ رِحْلَةَ الشِّتَاءِ وَالصَّيْفِ
  _n(5, 2, 1, 'إِيلَافِهِمْ', 'Īlāfihim', 'তাদের অভ্যস্ত (নিরাপত্তা)', 'أ ل ف'),
  _n(5, 2, 2, 'رِحْلَةَ', 'Riḥlata', 'সফর/যাত্রা', 'ر ح ل'),
  _n(5, 2, 3, 'الشِّتَاءِ', 'Ash-Shitā\'i', 'শীতকালের', 'ش ت و'),
  _n(5, 2, 4, 'وَالصَّيْفِ', 'waṣ-Ṣayf', 'ও গ্রীষ্মকালের', 'ص ي ف'),

  // Ayah 3 — فَلْيَعْبُدُوا رَبَّ هَٰذَا الْبَيْتِ
  _k(5, 3, 1, 'فَلْيَعْبُدُوا', 'Falya\'budū', 'সুতরাং তারা যেন ইবাদত করে',
      'ع ب د', 88),
  _k(5, 3, 2, 'رَبَّ', 'Rabba', 'রবের', 'ر ب ب', 27),
  _k(5, 3, 3, 'هَٰذَا', 'Hādhā', 'এই', null, 68),
  _k(5, 3, 4, 'الْبَيْتِ', 'Al-Bayt', 'ঘরের (কাবাঘর)', 'ب ي ت', 171),

  // Ayah 4 — الَّذِي أَطْعَمَهُم مِّن جُوعٍ وَآمَنَهُم مِّنْ خَوْفٍ
  _k(5, 4, 1, 'الَّذِي', 'Alladhī', 'যিনি', null, 57),
  _n(5, 4, 2, 'أَطْعَمَهُم', 'Aṭ\'amahum', 'তাদের খাদ্য দিয়েছেন', 'ط ع م'),
  // "min" is cited (Phase1 #44); "jū'" itself isn't separately cited —
  // see file-level note 1.
  _k(5, 4, 3, 'مِّن جُوعٍ', 'Min Jū\'', 'ক্ষুধা থেকে', 'ج و ع', 44),
  _k(5, 4, 4, 'وَآمَنَهُم', 'wa Āmanahum', 'এবং তাদের নিরাপদ করেছেন', 'أ م ن',
      65),
  _k(5, 4, 5, 'مِّنْ خَوْفٍ', 'Min Khawf', 'ভয় থেকে', 'خ و ف', 44),
];

SurahWordsCompanion _k(
  int surahId,
  int ayahNo,
  int wordPosition,
  String arabic,
  String transliteration,
  String banglaGloss,
  String? root,
  int linkedWordId,
) {
  return SurahWordsCompanion.insert(
    surahId: surahId,
    ayahNo: ayahNo,
    wordPosition: wordPosition,
    arabic: arabic,
    transliteration: transliteration,
    banglaGloss: banglaGloss,
    root: root == null ? const Value.absent() : Value(root),
    isKnownWord: const Value(true),
    linkedWordId: Value(linkedWordId),
  );
}

SurahWordsCompanion _n(
  int surahId,
  int ayahNo,
  int wordPosition,
  String arabic,
  String transliteration,
  String banglaGloss,
  String? root,
) {
  return SurahWordsCompanion.insert(
    surahId: surahId,
    ayahNo: ayahNo,
    wordPosition: wordPosition,
    arabic: arabic,
    transliteration: transliteration,
    banglaGloss: banglaGloss,
    root: root == null ? const Value.absent() : Value(root),
    isKnownWord: const Value(false),
  );
}
