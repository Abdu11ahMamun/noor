import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/words_repository.dart';

WordsCompanion _word({
  required String arabic,
  required int day,
  required int order,
}) {
  return WordsCompanion.insert(
    arabic: arabic,
    transliteration: 't',
    banglaMeaning: 'অর্থ',
    englishMeaning: 'meaning',
    root: const Value(null),
    wordType: 'বিশেষ্য',
    occurrenceCount: 10,
    dayNumber: day,
    orderInDay: order,
    hookFactBn: const Value('হুক'),
  );
}

void main() {
  late AppDatabase db;
  late WordsRepository repo;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = WordsRepository(db);
    await db.batch((b) {
      b.insertAll(db.words, [
        _word(arabic: 'ب', day: 1, order: 2),
        _word(arabic: 'ا', day: 1, order: 1),
        _word(arabic: 'ج', day: 2, order: 1),
      ]);
    });
  });

  tearDown(() => db.close());

  test('getWordsForDay filters by day and orders by orderInDay', () async {
    final words = await repo.getWordsForDay(1);
    expect(words.map((w) => w.arabic).toList(), ['ا', 'ب']);
  });

  test('getWordsForDay returns empty for a day with no words', () async {
    expect(await repo.getWordsForDay(50), isEmpty);
  });

  test('getWordById returns the word or null', () async {
    final all = await repo.getAllWords();
    final found = await repo.getWordById(all.first.id);
    expect(found?.arabic, all.first.arabic);
    expect(await repo.getWordById(9999), isNull);
  });

  test('getAllWords orders by day then orderInDay', () async {
    final all = await repo.getAllWords();
    expect(all.map((w) => w.arabic).toList(), ['ا', 'ب', 'ج']);
  });

  group('getCurrentDayNumber / isDayComplete', () {
    // Shared setUp seeds day 1 (2 words: 'ا', 'ب') and day 2 (1 word: 'ج').

    Future<void> markReviewed(int wordId) async {
      await db.into(db.reviews).insert(
            ReviewsCompanion.insert(
              wordRef: 'w:$wordId',
              bucket: 1,
              lastReviewedAt: DateTime(2026, 1, 1),
              nextDueAt: DateTime(2026, 1, 2),
            ),
          );
    }

    test('(a) fresh DB (no reviews at all) → day 1', () async {
      expect(await repo.getCurrentDayNumber(), 1);
      expect(await repo.isDayComplete(1), isFalse);
    });

    test('(b) day 1 fully reviewed → day 2', () async {
      final day1Words = await repo.getWordsForDay(1);
      for (final w in day1Words) {
        await markReviewed(w.id);
      }

      expect(await repo.isDayComplete(1), isTrue);
      expect(await repo.getCurrentDayNumber(), 2);
    });

    test('(c) day 1 partially reviewed → still day 1', () async {
      final day1Words = await repo.getWordsForDay(1);
      await markReviewed(day1Words.first.id); // only one of two

      expect(await repo.isDayComplete(1), isFalse);
      expect(await repo.getCurrentDayNumber(), 1);
    });

    test('(d) isDayComplete is false for a day with no words', () async {
      expect(await repo.isDayComplete(99), isFalse);
    });

    test(
        '(e) every seeded day complete → stays on the last valid day, '
        'never a day with no words', () async {
      final allWords = await repo.getAllWords();
      for (final w in allWords) {
        await markReviewed(w.id);
      }

      expect(await repo.isDayComplete(1), isTrue);
      expect(await repo.isDayComplete(2), isTrue);
      // Max seeded day is 2 — must NOT return 3.
      expect(await repo.getCurrentDayNumber(), 2);
    });

    test('empty words table → getCurrentDayNumber defaults to 1', () async {
      final emptyDb = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(emptyDb.close);
      final emptyRepo = WordsRepository(emptyDb);
      expect(await emptyRepo.getCurrentDayNumber(), 1);
    });
  });

  group('getLearnedWordCount', () {
    test('only counts bucket >= 2, w: refs only', () async {
      final all = await repo.getAllWords();
      final reviewsRepo = ReviewsRepository(db);
      // all[0] -> bucket 2 (okay), all[1] -> bucket 1 (hard, not counted).
      await reviewsRepo.recordInitialLearning(
          'w:${all[0].id}', InitialConfidence.okay);
      await reviewsRepo.recordInitialLearning(
          'w:${all[1].id}', InitialConfidence.hard);
      await reviewsRepo.recordInitialLearning('r:1', InitialConfidence.easy);

      expect(await repo.getLearnedWordCount(), 1);
    });

    test('empty reviews table → zero', () async {
      expect(await repo.getLearnedWordCount(), 0);
    });
  });

  group('getRandomLearnedWords', () {
    test('fewer than count learned → returns all available, no padding',
        () async {
      final all = await repo.getAllWords();
      final reviewsRepo = ReviewsRepository(db);
      await reviewsRepo.recordInitialLearning(
          'w:${all[0].id}', InitialConfidence.okay);
      await reviewsRepo.recordInitialLearning(
          'w:${all[1].id}', InitialConfidence.okay);
      // all[2] deliberately left unlearned.

      final result = await repo.getRandomLearnedWords(count: 6);

      expect(result, hasLength(2));
      expect(result.map((w) => w.id).toSet(), {all[0].id, all[1].id});
    });

    test('zero learned words → empty list, not a crash', () async {
      expect(await repo.getRandomLearnedWords(count: 6), isEmpty);
    });

    test('only bucket >= 2, w: refs count as learned', () async {
      final all = await repo.getAllWords();
      final reviewsRepo = ReviewsRepository(db);
      await reviewsRepo.recordInitialLearning(
          'w:${all[0].id}', InitialConfidence.okay); // bucket 2 — counts
      await reviewsRepo.recordInitialLearning(
          'w:${all[1].id}', InitialConfidence.hard); // bucket 1 — excluded
      await reviewsRepo.recordInitialLearning(
          'r:1', InitialConfidence.easy); // not a w: ref — excluded

      final result = await repo.getRandomLearnedWords(count: 6);

      expect(result.map((w) => w.id).toList(), [all[0].id]);
    });

    test('6+ learned → returns exactly 6, genuinely varying across calls',
        () async {
      final freshDb = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(freshDb.close);
      final freshRepo = WordsRepository(freshDb);
      final reviewsRepo = ReviewsRepository(freshDb);

      await freshDb.batch((b) {
        b.insertAll(freshDb.words, [
          for (var i = 1; i <= 10; i++) _word(arabic: 'ك$i', day: 1, order: i),
        ]);
      });
      final all = await freshRepo.getAllWords();
      for (final w in all) {
        await reviewsRepo.recordInitialLearning(
            'w:${w.id}', InitialConfidence.okay);
      }

      final orders = <String>{};
      for (var trial = 0; trial < 10; trial++) {
        final result = await freshRepo.getRandomLearnedWords(count: 6);
        expect(result, hasLength(6));
        orders.add(result.map((w) => w.id).join(','));
      }

      expect(orders.length, greaterThan(1),
          reason: 'across 10 calls with 10 candidates for 6 slots, the '
              'selection should genuinely vary — a fixed/non-random '
              'selection would produce the same result every time');
    });
  });

  group('getDailyChallengeWords', () {
    Future<WordsRepository> repoWithLearnedWords(int count) async {
      final freshDb = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(freshDb.close);
      final freshRepo = WordsRepository(freshDb);
      final reviewsRepo = ReviewsRepository(freshDb);

      await freshDb.batch((b) {
        b.insertAll(freshDb.words, [
          for (var i = 1; i <= count; i++) _word(arabic: 'ك$i', day: 1, order: i),
        ]);
      });
      for (final w in await freshRepo.getAllWords()) {
        await reviewsRepo.recordInitialLearning(
            'w:${w.id}', InitialConfidence.okay);
      }
      return freshRepo;
    }

    test('same date + same DB state → identical word list, proven not '
        'assumed', () async {
      final repo = await repoWithLearnedWords(10);
      final date = DateTime(2026, 8, 21);

      final first = await repo.getDailyChallengeWords(date: date, count: 4);
      final second = await repo.getDailyChallengeWords(date: date, count: 4);

      expect(first.map((w) => w.id).toList(), second.map((w) => w.id).toList(),
          reason: 'identical order, not just identical membership');
    });

    test('different dates → selections differ across several samples',
        () async {
      final repo = await repoWithLearnedWords(10);

      final results = <String>{};
      for (var day = 1; day <= 8; day++) {
        final words = await repo.getDailyChallengeWords(
            date: DateTime(2026, 8, day), count: 4);
        results.add(words.map((w) => w.id).join(','));
      }

      expect(results.length, greaterThan(1),
          reason: 'across 8 different calendar dates, at least some '
              'selections should differ — identical results every day '
              'would indicate a broken (e.g. constant) seed');
    });

    test('fewer than count learned words → returns available count, no '
        'crash', () async {
      final repo = await repoWithLearnedWords(2);

      final words =
          await repo.getDailyChallengeWords(date: DateTime(2026, 8, 21));

      expect(words, hasLength(2));
    });

    test('zero learned words → empty list, not a crash', () async {
      final repo = await repoWithLearnedWords(0);

      expect(
          await repo.getDailyChallengeWords(date: DateTime(2026, 8, 21)),
          isEmpty);
    });
  });

  group('isRefrainsUnlocked / isSurahsUnlocked', () {
    /// Seeds [dayCount] days with 1 word each into a fresh DB, marks days
    /// 1..(targetDay - 1) fully attempted so getCurrentDayNumber() lands
    /// exactly on [targetDay].
    Future<WordsRepository> repoAtDay(int targetDay, int dayCount) async {
      final freshDb = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(freshDb.close);
      final freshRepo = WordsRepository(freshDb);

      await freshDb.batch((b) {
        b.insertAll(freshDb.words, [
          for (var d = 1; d <= dayCount; d++)
            _word(arabic: 'ك$d', day: d, order: 1),
        ]);
      });

      for (var d = 1; d < targetDay; d++) {
        final word = (await freshRepo.getWordsForDay(d)).single;
        await freshDb.into(freshDb.reviews).insert(
              ReviewsCompanion.insert(
                wordRef: 'w:${word.id}',
                bucket: 1,
                lastReviewedAt: DateTime(2026, 1, 1),
                nextDueAt: DateTime(2026, 1, 2),
              ),
            );
      }
      return freshRepo;
    }

    test('day < 8 → refrains locked', () async {
      final repo = await repoAtDay(3, 10);
      expect(await repo.getCurrentDayNumber(), 3);
      expect(await repo.isRefrainsUnlocked(), isFalse);
      expect(await repo.isSurahsUnlocked(), isFalse);
    });

    test('day == 8 → refrains unlocked, surahs still locked', () async {
      final repo = await repoAtDay(8, 16);
      expect(await repo.getCurrentDayNumber(), 8);
      expect(await repo.isRefrainsUnlocked(), isTrue);
      expect(await repo.isSurahsUnlocked(), isFalse);
    });

    test('day == 15 → both unlocked', () async {
      final repo = await repoAtDay(15, 16);
      expect(await repo.getCurrentDayNumber(), 15);
      expect(await repo.isRefrainsUnlocked(), isTrue);
      expect(await repo.isSurahsUnlocked(), isTrue);
    });

    test('day 7 (just below threshold) → refrains still locked', () async {
      final repo = await repoAtDay(7, 10);
      expect(await repo.getCurrentDayNumber(), 7);
      expect(await repo.isRefrainsUnlocked(), isFalse);
    });
  });

  group('getAllDayStates', () {
    Future<(WordsRepository, AppDatabase)> freshRepoWithDays(int dayCount) async {
      final freshDb = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(freshDb.close);
      final freshRepo = WordsRepository(freshDb);

      await freshDb.batch((b) {
        b.insertAll(freshDb.words, [
          for (var d = 1; d <= dayCount; d++)
            _word(arabic: 'ن$d', day: d, order: 1),
        ]);
      });
      return (freshRepo, freshDb);
    }

    Future<void> markComplete(WordsRepository repo, AppDatabase db, int day) async {
      final words = await repo.getWordsForDay(day);
      for (final w in words) {
        await db.into(db.reviews).insert(
              ReviewsCompanion.insert(
                wordRef: 'w:${w.id}',
                bucket: 1,
                lastReviewedAt: DateTime(2026, 1, 1),
                nextDueAt: DateTime(2026, 1, 2),
              ),
            );
      }
    }

    test('fresh DB → day 1 current, rest locked', () async {
      final (repo, _) = await freshRepoWithDays(5);

      final states = await repo.getAllDayStates();

      expect(states, hasLength(5));
      expect(states[0], DayNodeState.current);
      expect(states.sublist(1), everyElement(DayNodeState.locked));
    });

    test('day 1 complete → day 1 completed, day 2 current, rest locked',
        () async {
      final (repo, db) = await freshRepoWithDays(5);
      await markComplete(repo, db, 1);

      final states = await repo.getAllDayStates();

      expect(states[0], DayNodeState.completed);
      expect(states[1], DayNodeState.current);
      expect(states.sublist(2), everyElement(DayNodeState.locked));
    });

    test('all days complete → last day stays completed, never current',
        () async {
      final (repo, db) = await freshRepoWithDays(5);
      for (var d = 1; d <= 5; d++) {
        await markComplete(repo, db, d);
      }

      final states = await repo.getAllDayStates();

      expect(states, everyElement(DayNodeState.completed));
      expect(states.last, isNot(DayNodeState.current));
    });

    test('empty words table → empty list', () async {
      final emptyDb = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(emptyDb.close);
      final emptyRepo = WordsRepository(emptyDb);
      expect(await emptyRepo.getAllDayStates(), isEmpty);
    });
  });
}
