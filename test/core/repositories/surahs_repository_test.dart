import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/surahs_repository.dart';

void main() {
  late AppDatabase db;
  late SurahsRepository repo;

  final now = DateTime(2026, 8, 1, 10);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = SurahsRepository(db);
  });

  tearDown(() => db.close());

  Future<int> seedWord(String arabic) async {
    final id = await db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: arabic,
            transliteration: arabic,
            banglaMeaning: 'অর্থ',
            englishMeaning: 'meaning',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: 1,
            orderInDay: 1,
          ),
        );
    return id;
  }

  Future<int> seedSurah(String nameBn, int surahNo) async {
    return db.into(db.surahs).insert(
          SurahsCompanion.insert(
            surahNo: surahNo,
            nameAr: 'عربي',
            nameBn: nameBn,
            nameMeaningBn: 'অর্থ',
            ayatCount: 10,
            revelation: 'মাক্কী',
            contextNoteBn: 'নোট',
          ),
        );
  }

  Future<void> seedSurahWord({
    required int surahId,
    required int ayahNo,
    required int wordPosition,
    int? linkedWordId,
  }) async {
    await db.into(db.surahWords).insert(
          SurahWordsCompanion.insert(
            surahId: surahId,
            ayahNo: ayahNo,
            wordPosition: wordPosition,
            arabic: 'كلمة$wordPosition',
            transliteration: 'kalima$wordPosition',
            banglaGloss: 'শব্দ',
            linkedWordId: linkedWordId == null
                ? const Value.absent()
                : Value(linkedWordId),
          ),
        );
  }

  Future<void> seedTranslation(int surahId, int ayahNo, String text) async {
    await db.into(db.ayahTranslations).insert(
          AyahTranslationsCompanion.insert(
            surahId: surahId,
            ayahNo: ayahNo,
            banglaText: text,
          ),
        );
  }

  Future<void> markKnown(int wordId) async {
    await ReviewsRepository(db)
        .recordInitialLearning('w:$wordId', InitialConfidence.okay, now: now);
  }

  test('(a) fresh DB, nothing learned at all → null', () async {
    final surahId = await seedSurah('সূরা টেস্ট', 999);
    final w1 = await seedWord('ا');
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1,
        linkedWordId: w1);
    await seedTranslation(surahId, 1, 'অনুবাদ');

    expect(await repo.getDailyAyahSpark(), isNull);
  });

  test(
      '(b) one qualifying ayah (75% known) → returned with correct '
      'known/unknown flags per word, in position order', () async {
    final surahId = await seedSurah('সূরা টেস্ট', 999);
    final w1 = await seedWord('ا');
    final w2 = await seedWord('ب');
    final w3 = await seedWord('ج');
    final w4 = await seedWord('د');

    // 5 words: 4 linked (w1-w4), 1 unlinked (particle). w1-w3 known,
    // w4 NOT known → 3/4 = 75% ≥ 60% threshold.
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1,
        linkedWordId: w1);
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 2,
        linkedWordId: w2);
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 3,
        linkedWordId: w3);
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 4,
        linkedWordId: w4);
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 5);
    await seedTranslation(surahId, 1, 'এই আয়াতের অনুবাদ');

    await markKnown(w1);
    await markKnown(w2);
    await markKnown(w3);
    // w4 deliberately left unlearned.

    final spark = await repo.getDailyAyahSpark();

    expect(spark, isNotNull);
    expect(spark!.surahId, surahId);
    expect(spark.ayahNo, 1);
    expect(spark.surahNameBn, 'সূরা টেস্ট');
    expect(spark.surahNo, 999);
    expect(spark.banglaTranslation, 'এই আয়াতের অনুবাদ');

    expect(spark.words, hasLength(5));
    expect(spark.words.map((w) => w.word.wordPosition).toList(),
        [1, 2, 3, 4, 5]);
    expect(spark.words[0].isKnown, isTrue); // w1
    expect(spark.words[1].isKnown, isTrue); // w2
    expect(spark.words[2].isKnown, isTrue); // w3
    expect(spark.words[3].isKnown, isFalse); // w4 — linked but not known
    expect(spark.words[4].isKnown, isFalse); // unlinked — always false
  });

  test('ayah below the 60% threshold does not qualify', () async {
    final surahId = await seedSurah('সূরা টেস্ট', 999);
    final w1 = await seedWord('ا');
    final w2 = await seedWord('ب');

    // 2 linked words, only 1 known → 50% < 60%.
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1,
        linkedWordId: w1);
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 2,
        linkedWordId: w2);
    await markKnown(w1);

    expect(await repo.getDailyAyahSpark(), isNull);
  });

  test('an ayah with zero linked words never qualifies, even at 0 vs. '
      'nothing else to compare against', () async {
    final surahId = await seedSurah('সূরা টেস্ট', 999);
    // Only unlinked (particle) words — nothing to rate.
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1);
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 2);

    expect(await repo.getDailyAyahSpark(), isNull);
  });

  test('(c) tie-break: equal 100% ratio → the SHORTER ayah wins', () async {
    final surahId = await seedSurah('সূরা টেস্ট', 999);
    final w1 = await seedWord('ا');
    final w2 = await seedWord('ب');
    final w3 = await seedWord('ج');
    final w4 = await seedWord('د');

    // Ayah 1: 4 words, all linked, all known → ratio 1.0, length 4.
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1,
        linkedWordId: w1);
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 2,
        linkedWordId: w2);
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 3,
        linkedWordId: w3);
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 4,
        linkedWordId: w4);
    await seedTranslation(surahId, 1, 'দীর্ঘ আয়াত');

    // Ayah 2: 2 words, all linked, all known → ratio 1.0, length 2 (SHORTER).
    await seedSurahWord(surahId: surahId, ayahNo: 2, wordPosition: 1,
        linkedWordId: w1);
    await seedSurahWord(surahId: surahId, ayahNo: 2, wordPosition: 2,
        linkedWordId: w2);
    await seedTranslation(surahId, 2, 'ছোট আয়াত');

    await markKnown(w1);
    await markKnown(w2);
    await markKnown(w3);
    await markKnown(w4);

    final spark = await repo.getDailyAyahSpark();

    expect(spark, isNotNull);
    expect(spark!.ayahNo, 2, reason: 'the 2-word ayah must beat the 4-word '
        'one at an equal 100% ratio');
    expect(spark.banglaTranslation, 'ছোট আয়াত');
  });

  test('higher ratio wins outright over a longer/lower-ratio ayah',
      () async {
    final surahId = await seedSurah('সূরা টেস্ট', 999);
    final w1 = await seedWord('ا');
    final w2 = await seedWord('ب');
    final w3 = await seedWord('ج');

    // Ayah 1: 2 words linked, 1 known → 50% (below threshold, excluded).
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1,
        linkedWordId: w1);
    await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 2,
        linkedWordId: w2);

    // Ayah 2: 1 word linked, known → 100%.
    await seedSurahWord(surahId: surahId, ayahNo: 2, wordPosition: 1,
        linkedWordId: w3);
    await seedTranslation(surahId, 2, 'নিশ্চিত আয়াত');

    await markKnown(w1);
    await markKnown(w3);

    final spark = await repo.getDailyAyahSpark();
    expect(spark, isNotNull);
    expect(spark!.ayahNo, 2);
  });

  group('getTotalSurahCount / getCompletedSurahCount', () {
    test('getTotalSurahCount counts all seeded surahs', () async {
      await seedSurah('সূরা এক', 1);
      await seedSurah('সূরা দুই', 2);
      await seedSurah('সূরা তিন', 3);

      expect(await repo.getTotalSurahCount(), 3);
    });

    test('getTotalSurahCount is zero on an empty surahs table', () async {
      expect(await repo.getTotalSurahCount(), 0);
    });

    test(
        'vacuous-truth guard: a surah with zero linked words (only '
        'unlinked particles) never counts as completed', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      // Only unlinked surah_words rows — nothing to learn, nothing known.
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 2);

      expect(await repo.getCompletedSurahCount(), 0,
          reason: 'an empty every() is vacuously true — must be guarded '
              'against explicitly, not just rely on .every() directly');
    });

    test('a surah with all linked words known → completed', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      final w1 = await seedWord('ا');
      final w2 = await seedWord('ب');
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1,
          linkedWordId: w1);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 2,
          linkedWordId: w2);
      await markKnown(w1);
      await markKnown(w2);

      expect(await repo.getCompletedSurahCount(), 1);
    });

    test(
        'a surah with partial progress (some linked words not yet known) '
        '→ not completed', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      final w1 = await seedWord('ا');
      final w2 = await seedWord('ب');
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1,
          linkedWordId: w1);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 2,
          linkedWordId: w2);
      await markKnown(w1);
      // w2 deliberately left unlearned.

      expect(await repo.getCompletedSurahCount(), 0);
    });

    test(
        'a surah with unlinked particle words mixed in among fully-known '
        'linked words still counts as completed (unlinked rows are '
        'ignored, not required to be "known")', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      final w1 = await seedWord('ا');
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1,
          linkedWordId: w1);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 2);
      await markKnown(w1);

      expect(await repo.getCompletedSurahCount(), 1);
    });

    test(
        'mixed set: completed, partial, and zero-linked surahs together → '
        'only the fully-known one is counted', () async {
      // Surah A: fully completed.
      final surahA = await seedSurah('সূরা এ', 1);
      final wa = await seedWord('ا');
      await seedSurahWord(surahId: surahA, ayahNo: 1, wordPosition: 1,
          linkedWordId: wa);
      await markKnown(wa);

      // Surah B: partial progress.
      final surahB = await seedSurah('সূরা বি', 2);
      final wb1 = await seedWord('ب');
      final wb2 = await seedWord('ج');
      await seedSurahWord(surahId: surahB, ayahNo: 1, wordPosition: 1,
          linkedWordId: wb1);
      await seedSurahWord(surahId: surahB, ayahNo: 1, wordPosition: 2,
          linkedWordId: wb2);
      await markKnown(wb1);

      // Surah C: zero linked words.
      final surahC = await seedSurah('সূরা সি', 3);
      await seedSurahWord(surahId: surahC, ayahNo: 1, wordPosition: 1);

      expect(await repo.getTotalSurahCount(), 3);
      expect(await repo.getCompletedSurahCount(), 1);
    });
  });

  group('getAyahTranslation', () {
    test('returns the translation for the given surah/ayah', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      await seedTranslation(surahId, 1, 'প্রথম আয়াতের অনুবাদ');
      await seedTranslation(surahId, 2, 'দ্বিতীয় আয়াতের অনুবাদ');

      expect((await repo.getAyahTranslation(surahId, 1))?.banglaText,
          'প্রথম আয়াতের অনুবাদ');
      expect((await repo.getAyahTranslation(surahId, 2))?.banglaText,
          'দ্বিতীয় আয়াতের অনুবাদ');
    });

    test('no translation seeded → null, not an error', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      expect(await repo.getAyahTranslation(surahId, 1), isNull);
    });
  });

  group('getSurahKnownPercent', () {
    test(
        'unlinked words affect the ratio neither as known nor unknown — '
        'only linked words count toward numerator and denominator',
        () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      final w1 = await seedWord('ا'); // linked, known
      final w2 = await seedWord('ب'); // linked, NOT known
      await seedSurahWord(
          surahId: surahId, ayahNo: 1, wordPosition: 1, linkedWordId: w1);
      await seedSurahWord(
          surahId: surahId, ayahNo: 1, wordPosition: 2, linkedWordId: w2);
      // 3 unlinked (particle) words — must not shift the ratio either way.
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 3);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 4);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 5);
      await markKnown(w1);

      // 1 known / 2 linked = 50%, NOT 1/5 = 20% — proves the 3 unlinked
      // words were excluded from the denominator, not counted as unknown.
      expect(await repo.getSurahKnownPercent(surahId), 50.0);
    });

    test('a surah with zero linked words → 0.0, not a divide-by-zero '
        'crash', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1);

      expect(await repo.getSurahKnownPercent(surahId), 0.0);
    });

    test('a surah with no words seeded at all → 0.0', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      expect(await repo.getSurahKnownPercent(surahId), 0.0);
    });

    test('every linked word known → 100.0', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      final w1 = await seedWord('ا');
      final w2 = await seedWord('ب');
      await seedSurahWord(
          surahId: surahId, ayahNo: 1, wordPosition: 1, linkedWordId: w1);
      await seedSurahWord(
          surahId: surahId, ayahNo: 1, wordPosition: 2, linkedWordId: w2);
      await markKnown(w1);
      await markKnown(w2);

      expect(await repo.getSurahKnownPercent(surahId), 100.0);
    });
  });

  group('getRandomScrambleAyah', () {
    test('DB with no words learned at all → null', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      final w1 = await seedWord('ا');
      final w2 = await seedWord('ب');
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1,
          linkedWordId: w1);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 2,
          linkedWordId: w2);

      expect(await repo.getRandomScrambleAyah(), isNull);
    });

    test(
        'an ayah with all linked words known (100% ≥ 80%) is returned, '
        'words in position order', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 999);
      final w1 = await seedWord('ا');
      final w2 = await seedWord('ب');
      final w3 = await seedWord('ج');
      await seedSurahWord(surahId: surahId, ayahNo: 3, wordPosition: 1,
          linkedWordId: w1);
      await seedSurahWord(surahId: surahId, ayahNo: 3, wordPosition: 2,
          linkedWordId: w2);
      await seedSurahWord(surahId: surahId, ayahNo: 3, wordPosition: 3,
          linkedWordId: w3);
      await seedTranslation(surahId, 3, 'অনুবাদ টেস্ট');
      await markKnown(w1);
      await markKnown(w2);
      await markKnown(w3);

      final ayah = await repo.getRandomScrambleAyah();
      expect(ayah, isNotNull);
      expect(ayah!.surahId, surahId);
      expect(ayah.ayahNo, 3);
      expect(ayah.banglaTranslation, 'অনুবাদ টেস্ট');
      expect(ayah.wordsInOrder.map((w) => w.wordPosition).toList(), [1, 2, 3]);
    });

    test(
        'boundary: exactly 80% qualifies, 75% (just below) does not — '
        'off-by-one prone, tested precisely', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);

      // Ayah 1: 5 linked words, 4 known → 4/5 = 0.8 exactly → qualifies.
      final a1 = await seedWord('ا১');
      final a2 = await seedWord('ا২');
      final a3 = await seedWord('ا৩');
      final a4 = await seedWord('ا৪');
      final a5 = await seedWord('ا৫');
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1,
          linkedWordId: a1);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 2,
          linkedWordId: a2);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 3,
          linkedWordId: a3);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 4,
          linkedWordId: a4);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 5,
          linkedWordId: a5);
      await markKnown(a1);
      await markKnown(a2);
      await markKnown(a3);
      await markKnown(a4);
      // a5 deliberately left unlearned.

      // Ayah 2: 4 linked words, 3 known → 3/4 = 0.75 → just below, excluded.
      final b1 = await seedWord('ب১');
      final b2 = await seedWord('ب২');
      final b3 = await seedWord('ب৩');
      final b4 = await seedWord('ب৪');
      await seedSurahWord(surahId: surahId, ayahNo: 2, wordPosition: 1,
          linkedWordId: b1);
      await seedSurahWord(surahId: surahId, ayahNo: 2, wordPosition: 2,
          linkedWordId: b2);
      await seedSurahWord(surahId: surahId, ayahNo: 2, wordPosition: 3,
          linkedWordId: b3);
      await seedSurahWord(surahId: surahId, ayahNo: 2, wordPosition: 4,
          linkedWordId: b4);
      await markKnown(b1);
      await markKnown(b2);
      await markKnown(b3);
      // b4 deliberately left unlearned.

      final ayah = await repo.getRandomScrambleAyah();
      expect(ayah, isNotNull);
      expect(ayah!.ayahNo, 1,
          reason: 'only the exactly-80% ayah should qualify, the 75% one '
              'must not');
    });

    test('an ayah with only 1 total word never qualifies, even at 100% known',
        () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      final w1 = await seedWord('ا');
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1,
          linkedWordId: w1);
      await markKnown(w1);

      expect(await repo.getRandomScrambleAyah(), isNull,
          reason: 'a 1-word ayah cannot be meaningfully scrambled');
    });

    test('an ayah with zero linked words never qualifies', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 2);

      expect(await repo.getRandomScrambleAyah(), isNull);
    });

    test(
        'wordsInOrder includes unlinked words too — the puzzle needs the '
        'FULL ayah text, not just the vocab-tracked subset', () async {
      final surahId = await seedSurah('সূরা টেস্ট', 1);
      final w1 = await seedWord('ا');
      final w2 = await seedWord('ب');
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 1,
          linkedWordId: w1);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 2,
          linkedWordId: w2);
      await seedSurahWord(surahId: surahId, ayahNo: 1, wordPosition: 3);
      await markKnown(w1);
      await markKnown(w2);

      final ayah = await repo.getRandomScrambleAyah();
      expect(ayah, isNotNull);
      expect(ayah!.wordsInOrder, hasLength(3));
    });
  });
}
