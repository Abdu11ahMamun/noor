import 'package:drift/drift.dart' show Value;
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

  group('todayLessonProvider', () {
    Future<void> seedDay(int day, int count) async {
      await db.batch((b) {
        b.insertAll(db.words, [
          for (var i = 1; i <= count; i++)
            WordsCompanion.insert(
              arabic: 'ا$day$i',
              transliteration: 'd${day}w$i',
              banglaMeaning: 'অর্থ',
              englishMeaning: 'meaning',
              wordType: 'বিশেষ্য',
              occurrenceCount: 10,
              dayNumber: day,
              orderInDay: i,
            ),
        ]);
      });
    }

    test('incomplete: reports new/review counts and estimate, not done',
        () async {
      await seedDay(1, 3);
      final reviewsRepo = ReviewsRepository(db);
      final day1Words = await WordsRepository(db).getWordsForDay(1);

      // One of the 3 day-1 words was already attempted, and is due again
      // (nextDueAt in the past) — day 1 stays incomplete (2 of 3 have no
      // review row at all) but contributes to the review queue.
      await reviewsRepo.recordInitialLearning(
        'w:${day1Words.first.id}',
        InitialConfidence.hard,
        now: DateTime.now().subtract(const Duration(hours: 1)),
      );

      final lesson = await container.read(todayLessonProvider.future);

      expect(lesson.dayNumber, 1);
      expect(lesson.newWordCount, 3);
      expect(lesson.reviewCount, 1);
      expect(lesson.isComplete, isFalse);
      // round((3*75 + 1*20) / 60) = round(245/60) = 4.
      expect(lesson.estimatedMinutes, 4);
    });

    test(
        'complete: a session logged today → done state, even mid-'
        'curriculum (content-day is separate from calendar-day-done)',
        () async {
      await seedDay(1, 3);
      final sessionsRepo = SessionsRepository(db);

      // No words attempted at all — day 1 is nowhere near content-complete
      // — yet a session was logged today, which is what "done for today"
      // actually means.
      await sessionsRepo.logSession(
        date: DateTime.now(),
        newLearned: 5,
        reviewsDone: 0,
        quizCorrect: 4,
        quizTotal: 5,
        secondsSpent: 600,
      );

      final lesson = await container.read(todayLessonProvider.future);

      expect(lesson.dayNumber, 1);
      expect(lesson.isComplete, isTrue);
    });

    test('no session logged today → not complete, even if reviews exist',
        () async {
      await seedDay(1, 2);
      final reviewsRepo = ReviewsRepository(db);
      final day1Words = await WordsRepository(db).getWordsForDay(1);
      // Reviews recorded, but no session ROW logged — isComplete must
      // still be false; content-attempt history alone doesn't count.
      await reviewsRepo.recordInitialLearning(
        'w:${day1Words.first.id}',
        InitialConfidence.easy,
        now: DateTime.now(),
      );

      final lesson = await container.read(todayLessonProvider.future);
      expect(lesson.isComplete, isFalse);
    });

    test('minimum estimate is 1 minute even for a tiny lesson', () async {
      await seedDay(1, 0);
      // seedDay(1, 0) inserts nothing, so getWordsForDay(1) is empty and
      // getCurrentDayNumber falls back to 1 via the empty-table path.
      final lesson = await container.read(todayLessonProvider.future);
      expect(lesson.newWordCount, 0);
      expect(lesson.reviewCount, 0);
      expect(lesson.estimatedMinutes, 1);
    });
  });

  group('gardenPreviewProvider', () {
    test('is a thin pass-through to the repository', () async {
      final reviewsRepo = ReviewsRepository(db);
      await reviewsRepo.recordInitialLearning('w:1', InitialConfidence.hard,
          now: now.subtract(const Duration(days: 1)));

      final preview = await container.read(gardenPreviewProvider.future);
      expect(preview.states, [GardenState.wilting]);
      expect(preview.totalNeedingCare, 1);
    });

    test('empty database → empty preview, not an error', () async {
      final preview = await container.read(gardenPreviewProvider.future);
      expect(preview.states, isEmpty);
      expect(preview.totalNeedingCare, 0);
    });
  });

  group('dailyAyahSparkProvider / dailyFactFallbackProvider', () {
    test('ayah spark resolves when a qualifying ayah exists', () async {
      final surahId = await db.into(db.surahs).insert(
            SurahsCompanion.insert(
              surahNo: 112,
              nameAr: 'الإخلاص',
              nameBn: 'আল-ইখলাস',
              nameMeaningBn: 'একনিষ্ঠতা',
              ayatCount: 4,
              revelation: 'মাক্কী',
              contextNoteBn: 'নোট',
            ),
          );
      final wordId = await db.into(db.words).insert(
            WordsCompanion.insert(
              arabic: 'اللَّه',
              transliteration: 'Allah',
              banglaMeaning: 'আল্লাহ',
              englishMeaning: 'Allah',
              wordType: 'বিশেষ্য',
              occurrenceCount: 2550,
              dayNumber: 1,
              orderInDay: 1,
            ),
          );
      await db.into(db.surahWords).insert(
            SurahWordsCompanion.insert(
              surahId: surahId,
              ayahNo: 1,
              wordPosition: 1,
              arabic: 'اللَّهُ',
              transliteration: 'Allahu',
              banglaGloss: 'আল্লাহ',
              linkedWordId: Value(wordId),
            ),
          );
      await db.into(db.ayahTranslations).insert(
            AyahTranslationsCompanion.insert(
              surahId: surahId,
              ayahNo: 1,
              banglaText: 'তিনিই আল্লাহ।',
            ),
          );
      await ReviewsRepository(db)
          .recordInitialLearning('w:$wordId', InitialConfidence.okay, now: now);

      final spark = await container.read(dailyAyahSparkProvider.future);
      expect(spark, isNotNull);
      expect(spark!.banglaTranslation, 'তিনিই আল্লাহ।');
    });

    test('fact fallback resolves a learned word with a hook fact', () async {
      final wordId = await db.into(db.words).insert(
            WordsCompanion.insert(
              arabic: 'اللَّه',
              transliteration: 'Allah',
              banglaMeaning: 'আল্লাহ',
              englishMeaning: 'Allah',
              wordType: 'বিশেষ্য',
              occurrenceCount: 2550,
              dayNumber: 1,
              orderInDay: 1,
              hookFactBn: const Value('কুরআনের সবচেয়ে বেশিবার আসা নাম'),
            ),
          );
      await ReviewsRepository(db)
          .recordInitialLearning('w:$wordId', InitialConfidence.okay, now: now);

      // No surah content seeded at all — ayah spark must be null.
      expect(await container.read(dailyAyahSparkProvider.future), isNull);

      final fact = await container.read(dailyFactFallbackProvider.future);
      expect(fact, isNotNull);
      expect(fact!.hookFactBn, 'কুরআনের সবচেয়ে বেশিবার আসা নাম');
    });

    test('both null for a genuinely brand-new user', () async {
      expect(await container.read(dailyAyahSparkProvider.future), isNull);
      expect(await container.read(dailyFactFallbackProvider.future), isNull);
    });
  });
}
