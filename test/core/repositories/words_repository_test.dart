import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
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
}
