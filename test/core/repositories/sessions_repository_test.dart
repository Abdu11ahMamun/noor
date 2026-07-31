import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/sessions_repository.dart';
import 'package:noor/core/utils/date_utils.dart';

void main() {
  late AppDatabase db;
  late SessionsRepository repo;

  final today = DateTime(2026, 7, 15, 20);

  Future<void> logOn(DateTime date) => repo.logSession(
        date: date,
        newLearned: 5,
        reviewsDone: 3,
        quizCorrect: 4,
        quizTotal: 5,
        secondsSpent: 600,
      );

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = SessionsRepository(db);
  });

  tearDown(() => db.close());

  test('logSession writes a row with all fields', () async {
    await logOn(today);
    final rows = await db.select(db.sessions).get();
    expect(rows, hasLength(1));
    expect(rows.single.newLearned, 5);
    expect(rows.single.reviewsDone, 3);
    expect(rows.single.quizCorrect, 4);
    expect(rows.single.quizTotal, 5);
    expect(rows.single.secondsSpent, 600);
  });

  test('no sessions → streak 0', () async {
    expect(await repo.getStreak(now: today), 0);
  });

  test('consecutive days build a streak', () async {
    await logOn(DateTime(2026, 7, 13, 9));
    await logOn(DateTime(2026, 7, 14, 9));
    await logOn(DateTime(2026, 7, 15, 9));
    expect(await repo.getStreak(now: today), 3);
  });

  test('mercy rule: one missed day pauses instead of resetting', () async {
    await logOn(DateTime(2026, 7, 12, 9));
    await logOn(DateTime(2026, 7, 13, 9));
    // 14th missed, today (15th) not yet done.
    expect(await repo.getStreak(now: today), 2);
    expect(await repo.getStreakStatus(now: today), StreakStatus.paused);
  });

  test('two full missed days reset the streak', () async {
    await logOn(DateTime(2026, 7, 11, 9));
    await logOn(DateTime(2026, 7, 12, 9));
    // 13th and 14th both missed.
    expect(await repo.getStreak(now: today), 0);
    expect(await repo.getStreakStatus(now: today), StreakStatus.broken);
  });

  test('two sessions on the same day count as one streak day', () async {
    await logOn(DateTime(2026, 7, 15, 8));
    await logOn(DateTime(2026, 7, 15, 21));
    expect(await repo.getStreak(now: today), 1);
  });

  group('hasLoggedSessionToday', () {
    test('no sessions at all → false', () async {
      expect(await repo.hasLoggedSessionToday(now: today), isFalse);
    });

    test('a session logged yesterday only → false (not today)', () async {
      await logOn(DateTime(2026, 7, 14, 9));
      expect(await repo.hasLoggedSessionToday(now: today), isFalse);
    });

    test('a session logged today, any time of day → true', () async {
      await logOn(DateTime(2026, 7, 15, 0, 1)); // just after midnight
      expect(await repo.hasLoggedSessionToday(now: today), isTrue);
    });

    test('a late-night session logged today → still true near midnight',
        () async {
      await logOn(DateTime(2026, 7, 15, 23, 59));
      expect(await repo.hasLoggedSessionToday(now: today), isTrue);
    });

    test('yesterday and tomorrow logged, but not today → false', () async {
      await logOn(DateTime(2026, 7, 14, 9));
      await logOn(DateTime(2026, 7, 16, 9));
      expect(await repo.hasLoggedSessionToday(now: today), isFalse);
    });
  });
}
