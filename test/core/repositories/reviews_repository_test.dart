import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/words_repository.dart';

void main() {
  late AppDatabase db;
  late ReviewsRepository repo;

  final now = DateTime(2026, 7, 15, 10);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = ReviewsRepository(db);
  });

  tearDown(() => db.close());

  Future<Review> get(String ref) async => (await repo.getReview(ref))!;

  /// Seeds a review at [bucket] via the public API: initial learning at
  /// easy (bucket 3), then rated good until [bucket] is reached.
  Future<void> seedAtBucket(String ref, int bucket) async {
    await repo.recordInitialLearning(ref, InitialConfidence.hard, now: now);
    for (var b = 1; b < bucket; b++) {
      await repo.recordReviewAnswer(
        ref,
        ReviewRating.good,
        wasConfident: true,
        now: now,
      );
    }
    expect((await get(ref)).bucket, bucket, reason: 'seed helper sanity');
  }

  group('recordInitialLearning', () {
    test('কঠিন → bucket 1, due in 10 minutes', () async {
      await repo.recordInitialLearning('w:1', InitialConfidence.hard,
          now: now);
      final r = await get('w:1');
      expect(r.bucket, 1);
      expect(r.nextDueAt, now.add(const Duration(minutes: 10)));
      expect(r.totalReviews, 1);
      expect(r.totalLapses, 0);
    });

    test('মোটামুটি → bucket 2, due in 1 day', () async {
      await repo.recordInitialLearning('w:1', InitialConfidence.okay,
          now: now);
      final r = await get('w:1');
      expect(r.bucket, 2);
      expect(r.nextDueAt, now.add(const Duration(days: 1)));
    });

    test('সহজ → bucket 3, due in 3 days', () async {
      await repo.recordInitialLearning('w:1', InitialConfidence.easy,
          now: now);
      final r = await get('w:1');
      expect(r.bucket, 3);
      expect(r.nextDueAt, now.add(const Duration(days: 3)));
    });
  });

  group('recordReviewAnswer — again', () {
    test('drops to bucket 1 from any bucket and counts a lapse', () async {
      await seedAtBucket('w:1', 4);
      await repo.recordReviewAnswer('w:1', ReviewRating.again,
          wasConfident: true, now: now);
      final r = await get('w:1');
      expect(r.bucket, 1);
      expect(r.nextDueAt, now.add(const Duration(minutes: 10)));
      expect(r.totalLapses, 1);
    });

    test('lapses accumulate', () async {
      await seedAtBucket('w:1', 2);
      await repo.recordReviewAnswer('w:1', ReviewRating.again,
          wasConfident: true, now: now);
      await repo.recordReviewAnswer('w:1', ReviewRating.again,
          wasConfident: false, now: now);
      expect((await get('w:1')).totalLapses, 2);
    });
  });

  group('recordReviewAnswer — hard', () {
    test('stays in bucket, interval × 0.6', () async {
      await seedAtBucket('w:1', 3); // bucket 3 = 3 days
      await repo.recordReviewAnswer('w:1', ReviewRating.hard,
          wasConfident: true, now: now);
      final r = await get('w:1');
      expect(r.bucket, 3);
      // 3 days × 0.6 = 1.8 days = 155520 s
      expect(r.nextDueAt, now.add(const Duration(days: 3) * 0.6));
      expect(r.totalLapses, 0);
    });

    test('hard in bucket 1 shortens the 10-minute interval', () async {
      await repo.recordInitialLearning('w:1', InitialConfidence.hard,
          now: now);
      await repo.recordReviewAnswer('w:1', ReviewRating.hard,
          wasConfident: true, now: now);
      final r = await get('w:1');
      expect(r.bucket, 1);
      expect(r.nextDueAt, now.add(const Duration(minutes: 10) * 0.6));
    });
  });

  group('recordReviewAnswer — good', () {
    test('advances one bucket with the new interval', () async {
      await seedAtBucket('w:1', 2);
      await repo.recordReviewAnswer('w:1', ReviewRating.good,
          wasConfident: true, now: now);
      final r = await get('w:1');
      expect(r.bucket, 3);
      expect(r.nextDueAt, now.add(const Duration(days: 3)));
    });

    test('bucket 5 → M (6)', () async {
      await seedAtBucket('w:1', 5);
      await repo.recordReviewAnswer('w:1', ReviewRating.good,
          wasConfident: true, now: now);
      final r = await get('w:1');
      expect(r.bucket, ReviewsRepository.masteredBucket);
      expect(r.nextDueAt, now.add(const Duration(days: 60)));
    });

    test('good at M stays at M (ceiling)', () async {
      await seedAtBucket('w:1', 6);
      await repo.recordReviewAnswer('w:1', ReviewRating.good,
          wasConfident: true, now: now);
      expect((await get('w:1')).bucket, 6);
    });
  });

  group('recordReviewAnswer — easy', () {
    test('advances two buckets', () async {
      await seedAtBucket('w:1', 2);
      await repo.recordReviewAnswer('w:1', ReviewRating.easy,
          wasConfident: true, now: now);
      final r = await get('w:1');
      expect(r.bucket, 4);
      expect(r.nextDueAt, now.add(const Duration(days: 7)));
    });

    test('easy from bucket 5 caps at M, not 7', () async {
      await seedAtBucket('w:1', 5);
      await repo.recordReviewAnswer('w:1', ReviewRating.easy,
          wasConfident: true, now: now);
      expect((await get('w:1')).bucket, 6);
    });

    test('easy at M stays at M', () async {
      await seedAtBucket('w:1', 6);
      await repo.recordReviewAnswer('w:1', ReviewRating.easy,
          wasConfident: true, now: now);
      expect((await get('w:1')).bucket, 6);
    });
  });

  group('confidence cap — correct while "নিশ্চিত না"', () {
    test('easy without confidence advances only +1', () async {
      await seedAtBucket('w:1', 2);
      await repo.recordReviewAnswer('w:1', ReviewRating.easy,
          wasConfident: false, now: now);
      final r = await get('w:1');
      expect(r.bucket, 3, reason: 'guessed-right must not jump buckets');
      expect(r.nextDueAt, now.add(const Duration(days: 3)));
    });

    test('good without confidence still advances +1 (unaffected)', () async {
      await seedAtBucket('w:1', 2);
      await repo.recordReviewAnswer('w:1', ReviewRating.good,
          wasConfident: false, now: now);
      expect((await get('w:1')).bucket, 3);
    });

    test('again without confidence still drops to 1', () async {
      await seedAtBucket('w:1', 4);
      await repo.recordReviewAnswer('w:1', ReviewRating.again,
          wasConfident: false, now: now);
      expect((await get('w:1')).bucket, 1);
    });

    test('hard without confidence still stays with ×0.6', () async {
      await seedAtBucket('w:1', 4);
      await repo.recordReviewAnswer('w:1', ReviewRating.hard,
          wasConfident: false, now: now);
      final r = await get('w:1');
      expect(r.bucket, 4);
      expect(r.nextDueAt, now.add(const Duration(days: 7) * 0.6));
    });
  });

  group('bookkeeping', () {
    test('totalReviews increments on every answer', () async {
      await repo.recordInitialLearning('w:1', InitialConfidence.okay,
          now: now);
      await repo.recordReviewAnswer('w:1', ReviewRating.good,
          wasConfident: true, now: now);
      await repo.recordReviewAnswer('w:1', ReviewRating.hard,
          wasConfident: true, now: now);
      final r = await get('w:1');
      expect(r.totalReviews, 3);
    });

    test('re-learning an existing word resets to the chosen bucket', () async {
      await seedAtBucket('w:1', 5);
      await repo.recordInitialLearning('w:1', InitialConfidence.hard,
          now: now);
      final r = await get('w:1');
      expect(r.bucket, 1);
      expect(r.totalReviews, 1);
    });

    test('unseen ref is treated as bucket-1 history (defensive)', () async {
      await repo.recordReviewAnswer('w:99', ReviewRating.good,
          wasConfident: true, now: now);
      final r = await get('w:99');
      expect(r.bucket, 2);
      expect(r.totalReviews, 1);
    });
  });

  group('getDueReviews / getReviewQueueCount', () {
    test('returns only due items, oldest first', () async {
      await repo.recordInitialLearning('w:1', InitialConfidence.hard,
          now: now.subtract(const Duration(hours: 2))); // due 110 min ago
      await repo.recordInitialLearning('w:2', InitialConfidence.hard,
          now: now.subtract(const Duration(hours: 1))); // due 50 min ago
      await repo.recordInitialLearning('w:3', InitialConfidence.easy,
          now: now); // due in 3 days — not due

      final due = await repo.getDueReviews(now);
      expect(due.map((r) => r.wordRef).toList(), ['w:1', 'w:2']);
      expect(await repo.getReviewQueueCount(now: now), 2);
    });

    test('caps at 25 even when more are due', () async {
      for (var i = 1; i <= 30; i++) {
        await repo.recordInitialLearning('w:$i', InitialConfidence.hard,
            now: now.subtract(Duration(minutes: 30 + i)));
      }
      final due = await repo.getDueReviews(now);
      expect(due, hasLength(25));
      // Oldest-due first: w:30 was learned earliest so it is due earliest.
      expect(due.first.wordRef, 'w:30');
      // The uncapped count still reports the full backlog.
      expect(await repo.getReviewQueueCount(now: now), 30);
    });

    test('empty table → empty queue and zero count', () async {
      expect(await repo.getDueReviews(now), isEmpty);
      expect(await repo.getReviewQueueCount(now: now), 0);
    });
  });

  group('getLearnedOccurrenceSum', () {
    late WordsRepository wordsRepo;

    setUp(() async {
      wordsRepo = WordsRepository(db);
      await db.batch((b) {
        b.insertAll(db.words, [
          WordsCompanion.insert(
            arabic: 'ا',
            transliteration: 'one',
            banglaMeaning: 'এক',
            englishMeaning: 'one',
            wordType: 'বিশেষ্য',
            occurrenceCount: 100,
            dayNumber: 1,
            orderInDay: 1,
          ),
          WordsCompanion.insert(
            arabic: 'ب',
            transliteration: 'two',
            banglaMeaning: 'দুই',
            englishMeaning: 'two',
            wordType: 'বিশেষ্য',
            occurrenceCount: 200,
            dayNumber: 1,
            orderInDay: 2,
          ),
          WordsCompanion.insert(
            arabic: 'ج',
            transliteration: 'three',
            banglaMeaning: 'তিন',
            englishMeaning: 'three',
            wordType: 'বিশেষ্য',
            occurrenceCount: 300,
            dayNumber: 1,
            orderInDay: 3,
          ),
        ]);
      });
    });

    test('only counts bucket >= 2 words\' occurrence counts', () async {
      final words = await wordsRepo.getAllWords();
      // word[0] → bucket 1 (hard), word[1] → bucket 2 (okay),
      // word[2] → bucket 3 (easy).
      await repo.recordInitialLearning(
          'w:${words[0].id}', InitialConfidence.hard,
          now: now);
      await repo.recordInitialLearning(
          'w:${words[1].id}', InitialConfidence.okay,
          now: now);
      await repo.recordInitialLearning(
          'w:${words[2].id}', InitialConfidence.easy,
          now: now);

      final sum = await repo.getLearnedOccurrenceSum(wordsRepo);
      expect(sum, 500, reason: '200 (bucket 2) + 300 (bucket 3), not 100');
    });

    test('ignores non-"w:" refs (refrains/names)', () async {
      final words = await wordsRepo.getAllWords();
      await repo.recordInitialLearning(
          'w:${words[0].id}', InitialConfidence.okay,
          now: now);
      await repo.recordInitialLearning('r:1', InitialConfidence.easy,
          now: now);
      await repo.recordInitialLearning('n:1', InitialConfidence.easy,
          now: now);

      expect(await repo.getLearnedOccurrenceSum(wordsRepo), 100);
    });

    test('empty reviews table → zero', () async {
      expect(await repo.getLearnedOccurrenceSum(wordsRepo), 0);
    });
  });

  group('getAllGardenPlants', () {
    late WordsRepository wordsRepo;

    setUp(() async {
      wordsRepo = WordsRepository(db);
      await db.batch((b) {
        b.insertAll(db.words, [
          for (var i = 1; i <= 4; i++)
            WordsCompanion.insert(
              arabic: 'ك$i',
              transliteration: 't$i',
              banglaMeaning: 'অর্থ$i',
              englishMeaning: 'meaning$i',
              wordType: i.isEven ? 'ক্রিয়া' : 'বিশেষ্য',
              occurrenceCount: 10,
              dayNumber: i,
              orderInDay: 1,
            ),
        ]);
      });
    });

    test(
        'bucket 1 IS included — this is deliberately NOT the bucket >= 2 '
        '"known" rule used everywhere else (Learn Hub, getLearnedWordCount, '
        'getLearnedOccurrenceSum) — a regression here (e.g. someone later '
        '"fixing" this to match) must fail this test', () async {
      final words = await wordsRepo.getAllWords();
      // bucket 1 (hard, never advanced) / 2 / 3 / M(6).
      await repo.recordInitialLearning(
          'w:${words[0].id}', InitialConfidence.hard, now: now);
      await repo.recordInitialLearning(
          'w:${words[1].id}', InitialConfidence.okay, now: now);
      await repo.recordInitialLearning(
          'w:${words[2].id}', InitialConfidence.easy, now: now);
      await seedAtBucket('w:${words[3].id}', 6);

      final plants = await repo.getAllGardenPlants(wordsRepo, now: now);

      expect(plants.map((p) => p.bucket).toSet(), {1, 2, 3, 6},
          reason: 'bucket 1 must appear — the garden shows every '
              'attempted word, not just "known" (bucket >= 2) ones');
      expect(plants, hasLength(4));
    });

    test('carries word data through (arabic, banglaMeaning, wordType, '
        'dayNumber)', () async {
      final words = await wordsRepo.getAllWords();
      await repo.recordInitialLearning(
          'w:${words[0].id}', InitialConfidence.hard, now: now);

      final plants = await repo.getAllGardenPlants(wordsRepo, now: now);
      final plant = plants.single;

      expect(plant.wordId, words[0].id);
      expect(plant.arabic, words[0].arabic);
      expect(plant.banglaMeaning, words[0].banglaMeaning);
      expect(plant.wordType, words[0].wordType);
      expect(plant.dayNumber, words[0].dayNumber);
    });

    test('carries the classified garden state through, matching '
        'classifyGardenState exactly', () async {
      final words = await wordsRepo.getAllWords();
      // Overdue → wilting.
      await repo.recordInitialLearning(
        'w:${words[0].id}',
        InitialConfidence.hard,
        now: now.subtract(const Duration(days: 5)),
      );

      final plants = await repo.getAllGardenPlants(wordsRepo, now: now);
      expect(plants.single.state, GardenState.wilting);
    });

    test('ignores non-"w:" refs (refrains/names)', () async {
      final words = await wordsRepo.getAllWords();
      await repo.recordInitialLearning(
          'w:${words[0].id}', InitialConfidence.okay, now: now);
      await repo.recordInitialLearning('r:1', InitialConfidence.easy,
          now: now);
      await repo.recordInitialLearning('n:1', InitialConfidence.easy,
          now: now);

      expect(await repo.getAllGardenPlants(wordsRepo, now: now), hasLength(1));
    });

    test('empty reviews table → empty list', () async {
      expect(await repo.getAllGardenPlants(wordsRepo, now: now), isEmpty);
    });
  });

  group('getGardenPreview', () {
    test('all 3 states classified correctly', () async {
      // wilting: overdue by 2 days.
      await repo.recordInitialLearning('w:1', InitialConfidence.hard,
          now: now.subtract(const Duration(days: 2, minutes: 10)));
      // fading: due in 5 hours (within the 24h window).
      await repo.recordInitialLearning('w:2', InitialConfidence.okay,
          now: now.subtract(const Duration(hours: 19)));
      // healthy: due in 3 days.
      await repo.recordInitialLearning('w:3', InitialConfidence.easy,
          now: now);

      final preview = await repo.getGardenPreview(now: now);

      expect(preview.states, [GardenState.wilting, GardenState.fading, GardenState.healthy]);
      expect(preview.totalNeedingCare, 1);
    });

    test('totalNeedingCare counts ALL overdue reviews, even beyond the '
        'sample limit', () async {
      // 8 overdue words, but limit defaults to 5.
      for (var i = 1; i <= 8; i++) {
        await repo.recordInitialLearning('w:$i', InitialConfidence.hard,
            now: now.subtract(Duration(days: 1, minutes: i)));
      }

      final preview = await repo.getGardenPreview(now: now);

      expect(preview.states, hasLength(5),
          reason: 'sample is capped at the default limit');
      expect(preview.states.every((s) => s == GardenState.wilting), isTrue);
      expect(preview.totalNeedingCare, 8,
          reason: 'the count must reflect all 8, not just the 5 sampled');
    });

    test('custom limit is respected', () async {
      for (var i = 1; i <= 4; i++) {
        await repo.recordInitialLearning('w:$i', InitialConfidence.hard,
            now: now.subtract(Duration(days: 1, minutes: i)));
      }
      final preview = await repo.getGardenPreview(limit: 2, now: now);
      expect(preview.states, hasLength(2));
      expect(preview.totalNeedingCare, 4);
    });

    test('empty reviews table → empty states, zero needing care', () async {
      final preview = await repo.getGardenPreview(now: now);
      expect(preview.states, isEmpty);
      expect(preview.totalNeedingCare, 0);
    });

    test('oldest/most-overdue sorts first in the sample', () async {
      await repo.recordInitialLearning('w:1', InitialConfidence.hard,
          now: now.subtract(const Duration(days: 1, minutes: 5)));
      await repo.recordInitialLearning('w:2', InitialConfidence.hard,
          now: now.subtract(const Duration(days: 3)));

      final due = await (repo.getGardenPreview(now: now));
      // w:2 (3 days overdue) is more overdue than w:1 (1 day) — its
      // nextDueAt is earlier, so it must come first.
      expect(due.states, [GardenState.wilting, GardenState.wilting]); // both wilting; order
      // checked via the repository's own due-ordering query directly:
      final ordered = await repo.getDueReviews(now);
      expect(ordered.map((r) => r.wordRef).toList(), ['w:2', 'w:1']);
    });
  });
}
