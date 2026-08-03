import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/sessions_repository.dart';
import 'package:noor/features/journey/journey_provider.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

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

  Future<int> seedWord(int i) {
    return db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: 'ك$i',
            transliteration: 't$i',
            banglaMeaning: 'অর্থ$i',
            englishMeaning: 'meaning$i',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: i,
            orderInDay: 1,
          ),
        );
  }

  test('fresh DB → all zeros', () async {
    final summary = await container.read(journeySummaryProvider.future);

    expect(summary.totalWordsLearned, 0);
    expect(summary.currentStreak, 0);
    expect(summary.totalPlantsInGarden, 0);
    expect(summary.plantsNeedingCare, 0);
  });

  test('mixed garden states → correct counts, plantsNeedingCare only '
      'counts wilting + fading, not healthy', () async {
    // journeySummaryProvider calls getAllGardenPlants with no fixed `now`,
    // so it classifies against the real wall clock — seed dates are
    // anchored to DateTime.now() (not a hardcoded date) so the expected
    // classification holds regardless of when this test actually runs.
    final wallNow = DateTime.now();
    final reviewsRepo = ReviewsRepository(db);
    final w1 = await seedWord(1);
    final w2 = await seedWord(2);
    final w3 = await seedWord(3);

    // bucket 1 (hard, 10-min interval), seeded 5 days ago → nextDueAt is
    // far in the past → wilting.
    await reviewsRepo.recordInitialLearning(
      'w:$w1',
      InitialConfidence.hard,
      now: wallNow.subtract(const Duration(days: 5)),
    );
    // bucket 2 (okay, 1-day interval), seeded 23h ago → nextDueAt is ~1h
    // from now → within the 24h fading window.
    await reviewsRepo.recordInitialLearning(
      'w:$w2',
      InitialConfidence.okay,
      now: wallNow.subtract(const Duration(hours: 23)),
    );
    // bucket 3 (easy, 3-day interval), seeded now → nextDueAt is 3 days
    // out → healthy.
    await reviewsRepo.recordInitialLearning(
      'w:$w3',
      InitialConfidence.easy,
      now: wallNow,
    );

    final summary = await container.read(journeySummaryProvider.future);

    expect(summary.totalPlantsInGarden, 3);
    // Only w1 (bucket 1) is below the "known" (bucket >= 2) threshold —
    // w2 (bucket 2) and w3 (bucket 3) both count as learned.
    expect(summary.totalWordsLearned, 2);
    expect(summary.plantsNeedingCare, 2,
        reason: 'w1 (wilting) + w2 (fading); w3 is healthy and must not '
            'be counted');
  });

  test('currentStreak reuses SessionsRepository.getStreak', () async {
    final sessionsRepo = SessionsRepository(db);
    final today = DateTime.now();
    await sessionsRepo.logSession(
      date: today,
      newLearned: 5,
      reviewsDone: 0,
      quizCorrect: 0,
      quizTotal: 0,
      secondsSpent: 60,
    );

    final summary = await container.read(journeySummaryProvider.future);
    expect(summary.currentStreak, 1);
  });
}
