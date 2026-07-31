import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/sessions_repository.dart';
import 'package:noor/core/repositories/words_repository.dart';
import 'package:noor/features/home/home_provider.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  // getStreak() has no injectable clock (by design — it's the live home
  // screen's real streak), so sessions are seeded relative to the actual
  // wall clock rather than a fixed date.
  final now = DateTime.now();
  DateTime daysAgo(int n) => DateTime(now.year, now.month, now.day - n, 9);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() {
    container.dispose();
    db.close();
  });

  test('resolves streak and coverage from seeded data', () async {
    final wordsRepo = WordsRepository(db);
    final sessionsRepo = SessionsRepository(db);
    final reviewsRepo = ReviewsRepository(db);

    await db.batch((b) {
      b.insertAll(db.words, [
        WordsCompanion.insert(
          arabic: 'ا',
          transliteration: 'w1',
          banglaMeaning: 'অর্থ১',
          englishMeaning: 'w1',
          wordType: 'বিশেষ্য',
          occurrenceCount: 1000,
          dayNumber: 1,
          orderInDay: 1,
        ),
        WordsCompanion.insert(
          arabic: 'ب',
          transliteration: 'w2',
          banglaMeaning: 'অর্থ২',
          englishMeaning: 'w2',
          wordType: 'বিশেষ্য',
          occurrenceCount: 500,
          dayNumber: 1,
          orderInDay: 2,
        ),
      ]);
    });
    final words = await wordsRepo.getAllWords();

    // Both learned (bucket >= 2) → 1000 + 500 = 1500 occurrences.
    await reviewsRepo.recordInitialLearning(
        'w:${words[0].id}', InitialConfidence.okay,
        now: now);
    await reviewsRepo.recordInitialLearning(
        'w:${words[1].id}', InitialConfidence.easy,
        now: now);

    // 3-day streak: 2 days ago, yesterday, today all active.
    for (final day in [2, 1, 0]) {
      await sessionsRepo.logSession(
        date: daysAgo(day),
        newLearned: 5,
        reviewsDone: 0,
        quizCorrect: 0,
        quizTotal: 0,
        secondsSpent: 60,
      );
    }

    final summary = await container.read(homeSummaryProvider.future);

    expect(summary.streakDays, 3);
    expect(summary.learnedOccurrences, 1500);
    expect(
      summary.coveragePercent,
      closeTo(1500 / totalCorpusOccurrences * 100, 0.0001),
    );
  });

  test('empty database resolves to zeros, not an error', () async {
    final summary = await container.read(homeSummaryProvider.future);
    expect(summary.streakDays, 0);
    expect(summary.learnedOccurrences, 0);
    expect(summary.coveragePercent, 0);
  });
}
