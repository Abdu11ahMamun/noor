import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/seeds/seed_ayah_translations.dart';
import 'package:noor/core/database/seeds/seed_ayahs.dart';
import 'package:noor/core/database/seeds/seed_names99.dart';
import 'package:noor/core/database/seeds/seed_refrain_groups.dart';
import 'package:noor/core/database/seeds/seed_refrains.dart';
import 'package:noor/core/database/seeds/seed_surah_words.dart';
import 'package:noor/core/database/seeds/seed_surahs.dart';
import 'package:noor/core/database/seeds/seed_words.dart';
import 'package:noor/core/database/seeds/seed_words_phase2.dart';
import 'package:noor/core/repositories/names_repository.dart';
import 'package:noor/core/repositories/refrains_repository.dart';
import 'package:noor/core/repositories/surahs_repository.dart';
import 'package:noor/core/repositories/words_repository.dart';

/// Mirrors main.dart's first-launch seeding order exactly, so this test
/// exercises the real seed data the app will ship with post-M4.
Future<AppDatabase> seedFreshDatabase() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  await db.batch((batch) {
    batch.insertAll(db.words, [...seedWordsPhase1, ...seedWordsPhase2]);
    batch.insertAll(db.refrainGroups, seedRefrainGroups);
    batch.insertAll(db.surahs, seedSurahs);
    batch.insertAll(db.refrains, seedRefrains);
    batch.insertAll(db.surahWords, seedSurahWords);
    batch.insertAll(db.ayahTranslations, seedAyahTranslations);
    batch.insertAll(db.exampleAyahs, seedAyahs);
    batch.insertAll(db.names99, seedNames99);
  });
  return db;
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = await seedFreshDatabase();
  });

  tearDown(() => db.close());

  test('250 words seeded (116 Phase 1 verified + 134 Phase 2 pending)',
      () async {
    final words = await db.select(db.words).get();
    expect(words, hasLength(250));

    final verified =
        words.where((w) => w.verificationStatus == 'verified').toList();
    final pending =
        words.where((w) => w.verificationStatus == 'pending').toList();
    expect(verified, hasLength(116));
    expect(pending, hasLength(134));

    // Position-based id assumption holds: #1 Allah, #250 Kallaa.
    final byId = {for (final w in words) w.id: w};
    expect(byId[1]!.arabic, 'اللَّه');
    expect(byId[1]!.banglaMeaning, 'আল্লাহ');
    expect(byId[250]!.transliteration, 'Kallaa');

    // Day range 1–51 covered, day 7 marks the Al-Fatiha milestone (5 words).
    expect(words.where((w) => w.dayNumber == 7), hasLength(5));
  });

  test('combined-count Phase 2 words keep both the summed count and note',
      () async {
    final words = await db.select(db.words).get();
    final qabl = words.firstWhere((w) => w.transliteration == 'Qabl');
    expect(qabl.occurrenceCount, 242); // 197 + 45
    expect(qabl.occurrenceNote, contains('১৯৭+৪৫'));
  });

  test('50 refrains across 8 groups, in group order', () async {
    final refrains = await db.select(db.refrains).get();
    expect(refrains, hasLength(50));
    expect(refrains.every((r) => r.verificationStatus == 'pending'), isTrue);

    final groups = await db.select(db.refrainGroups).get();
    expect(groups, hasLength(8));

    final countByGroup = <int, int>{};
    for (final r in refrains) {
      countByGroup[r.groupId] = (countByGroup[r.groupId] ?? 0) + 1;
    }
    expect(countByGroup, {1: 8, 2: 7, 3: 5, 4: 6, 5: 6, 6: 6, 7: 2, 8: 10});
  });

  test('5 surahs with correct ayah counts, matching surah_words data',
      () async {
    final surahs = await db.select(db.surahs).get();
    expect(surahs, hasLength(5));
    expect(surahs.map((s) => s.surahNo).toList(), [103, 108, 110, 112, 106]);
    expect(surahs.map((s) => s.ayatCount).toList(), [3, 3, 3, 4, 4]);

    final surahWords = await db.select(db.surahWords).get();
    for (final surah in surahs) {
      final ayahNumbers =
          surahWords.where((w) => w.surahId == surah.id).map((w) => w.ayahNo);
      expect(ayahNumbers.toSet().length, surah.ayatCount,
          reason: 'surah_words ayah count must match surahs.ayatCount for '
              'surah ${surah.surahNo}');
    }
  });

  test('surah word-bridge links point to real, matching words', () async {
    final surahWords = await db.select(db.surahWords).get();
    final linked = surahWords.where((w) => w.linkedWordId != null).toList();
    expect(linked, isNotEmpty);

    final words = await db.select(db.words).get();
    final wordsById = {for (final w in words) w.id: w};
    for (final sw in linked) {
      expect(wordsById.containsKey(sw.linkedWordId), isTrue,
          reason: '${sw.arabic} links to word id ${sw.linkedWordId}, '
              'which must exist');
    }

    // Spot check: Quraysh ayah 3's "রবের" links to Rabb (word #27).
    final rabbaWord = surahWords.firstWhere((w) => w.arabic == 'رَبَّ');
    expect(wordsById[rabbaWord.linkedWordId]!.transliteration, 'Rabb');
  });

  test('example ayahs only exist for words with real, sourced full text',
      () async {
    final ayahs = await db.select(db.exampleAyahs).get();
    expect(ayahs, hasLength(13));
    expect(ayahs.every((a) => a.arabicText != null), isTrue);
    expect(ayahs.every((a) => a.banglaTranslation != null), isTrue);
  });

  test('17 ayah translations seeded, matching each surah\'s ayatCount',
      () async {
    final translations = await db.select(db.ayahTranslations).get();
    expect(translations, hasLength(17));

    final surahs = await db.select(db.surahs).get();
    for (final surah in surahs) {
      final count =
          translations.where((t) => t.surahId == surah.id).length;
      expect(count, surah.ayatCount,
          reason: 'ayah_translations count must match surahs.ayatCount '
              'for surah ${surah.surahNo}');
    }

    // Spot checks against the source file, exact text.
    Future<String> textFor(int surahNo, int ayahNo) async {
      final surah = surahs.firstWhere((s) => s.surahNo == surahNo);
      return translations
          .firstWhere((t) => t.surahId == surah.id && t.ayahNo == ayahNo)
          .banglaText;
    }

    expect(await textFor(112, 1), 'বলুন, তিনি আল্লাহ, এক।'); // Al-Ikhlas 1
    expect(
      await textFor(103, 2), // Al-'Asr 2
      'নিশ্চয়ই মানুষ ক্ষতির মধ্যে রয়েছে।',
    );
    expect(
      await textFor(106, 4), // Quraysh 4
      'যিনি তাদের ক্ষুধার্ত অবস্থায় আহার দিয়েছেন এবং ভীতির মধ্যে '
      'নিরাপত্তা দিয়েছেন।',
    );
  });

  test('99 names, ~25 verified with a real occurrence count, As-Sabur '
      'force-pending', () async {
    final names = await db.select(db.names99).get();
    expect(names, hasLength(99));

    final verified =
        names.where((n) => n.verificationStatus == 'verified').toList();
    expect(verified.length, 25);
    expect(verified.every((n) => n.occurrenceCount != null), isTrue);

    final sabur = names.firstWhere((n) => n.transliteration == 'As-Sabur');
    expect(sabur.position, 99);
    expect(sabur.occurrenceCount, 0);
    expect(sabur.verificationStatus, 'pending',
        reason: 'disputed authenticity must never be marked verified');
  });

  test('repositories expose the seeded content correctly', () async {
    final wordsRepo = WordsRepository(db);
    final namesRepo = NamesRepository(db);
    final refrainsRepo = RefrainsRepository(db);
    final surahsRepo = SurahsRepository(db);

    expect(await wordsRepo.getAllWords(), hasLength(250));
    expect(await wordsRepo.getWordsForDay(1), hasLength(5));

    expect(await namesRepo.getAllNames(), hasLength(99));
    expect((await namesRepo.getNameByPosition(1))!.transliteration,
        'Ar-Rahman');

    final groups = await refrainsRepo.getAllGroups();
    expect(groups, hasLength(8));
    expect(groups.first.sort, 1);
    expect(await refrainsRepo.getRefrainsByGroup(groups.first.id),
        hasLength(8));

    final surahs = await surahsRepo.getAllSurahs();
    expect(surahs, hasLength(5));
    final ikhlas = surahs.firstWhere((s) => s.surahNo == 112);
    expect(await surahsRepo.getSurahById(ikhlas.id), isNotNull);
    expect(await surahsRepo.getSurahWords(ikhlas.id), hasLength(12));
  });
}
