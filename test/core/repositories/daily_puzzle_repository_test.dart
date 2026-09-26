import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/daily_puzzle_repository.dart';

void main() {
  late AppDatabase db;
  late DailyPuzzleRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DailyPuzzleRepository(db);
  });

  tearDown(() => db.close());

  final day1 = DateTime(2026, 8, 20, 9);
  final day2 = DateTime(2026, 8, 21, 9); // consecutive
  final day4 = DateTime(2026, 8, 23, 9); // day3 skipped — a gap

  group('isTodayCompleted', () {
    test('nothing logged → false', () async {
      expect(await repo.isTodayCompleted(now: day1), isFalse);
    });

    test('true after completeToday for that day', () async {
      await repo.completeToday(correctCount: 3, totalCount: 4, now: day1);
      expect(await repo.isTodayCompleted(now: day1), isTrue);
    });

    test('a different day is unaffected', () async {
      await repo.completeToday(correctCount: 3, totalCount: 4, now: day1);
      expect(await repo.isTodayCompleted(now: day2), isFalse);
    });
  });

  group('getPuzzleStreak / completeToday', () {
    test('fresh DB → streak 0', () async {
      expect(await repo.getPuzzleStreak(now: day1), 0);
    });

    test('completing today when yesterday was also completed increments '
        'the streak', () async {
      await repo.completeToday(correctCount: 4, totalCount: 4, now: day1);
      await repo.completeToday(correctCount: 4, totalCount: 4, now: day2);

      expect(await repo.getPuzzleStreak(now: day2), 2);
    });

    test('a gap day resets the streak — simple consecutive-day reset, no '
        'mercy rule', () async {
      await repo.completeToday(correctCount: 4, totalCount: 4, now: day1);
      // day2 deliberately skipped, then day3 (2026-08-22) also skipped —
      // day4 is 2 days after day1, i.e. a genuine gap.
      await repo.completeToday(correctCount: 4, totalCount: 4, now: day4);

      expect(await repo.getPuzzleStreak(now: day4), 1,
          reason: 'a gap must reset to 1 on the next completion, not '
              'continue counting from day1 (that would be a mercy rule, '
              'which this streak deliberately does not have)');
    });

    test('streakAfter is stored on the row, not left null/stale', () async {
      await repo.completeToday(correctCount: 4, totalCount: 4, now: day1);
      await repo.completeToday(correctCount: 4, totalCount: 4, now: day2);

      final row = await (db.select(db.dailyPuzzleLog)
            ..where((t) => t.date.equals('2026-08-21')))
          .getSingle();
      expect(row.streakAfter, 2);
      expect(row.completed, isTrue);
    });

    test('calling completeToday twice for the same day is idempotent — '
        'no double-counting', () async {
      await repo.completeToday(correctCount: 4, totalCount: 4, now: day1);
      await repo.completeToday(correctCount: 4, totalCount: 4, now: day1);

      expect(await repo.getPuzzleStreak(now: day1), 1);
      final rows = await db.select(db.dailyPuzzleLog).get();
      expect(rows, hasLength(1));
    });

    test('3 consecutive days → streak 3', () async {
      await repo.completeToday(
          correctCount: 4, totalCount: 4, now: DateTime(2026, 8, 19, 9));
      await repo.completeToday(correctCount: 4, totalCount: 4, now: day1);
      await repo.completeToday(correctCount: 4, totalCount: 4, now: day2);

      expect(await repo.getPuzzleStreak(now: day2), 3);
    });
  });
}
