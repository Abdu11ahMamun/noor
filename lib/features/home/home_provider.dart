import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/reviews_repository.dart';
import '../../core/repositories/sessions_repository.dart';
import '../../core/repositories/words_repository.dart';

/// Total word-occurrence count across the whole Quran, per the Quranic
/// Arabic Corpus (see master spec §8.2 / TRACKER C.3). This is the
/// denominator for the coverage-percent meter — it must never silently
/// change without updating this comment and re-checking every screen
/// that displays a coverage percentage.
const int totalCorpusOccurrences = 77430;

class HomeSummary {
  const HomeSummary({
    required this.streakDays,
    required this.coveragePercent,
    required this.learnedOccurrences,
  });

  final int streakDays;
  final double coveragePercent;
  final int learnedOccurrences;
}

/// One-shot read of everything the Home screen's top section needs.
final homeSummaryProvider = FutureProvider.autoDispose<HomeSummary>((
  ref,
) async {
  final sessionsRepo = ref.watch(sessionsRepositoryProvider);
  final reviewsRepo = ref.watch(reviewsRepositoryProvider);
  final wordsRepo = ref.watch(wordsRepositoryProvider);

  final streakDays = await sessionsRepo.getStreak();
  final learnedOccurrences = await reviewsRepo.getLearnedOccurrenceSum(
    wordsRepo,
  );
  final coveragePercent = (learnedOccurrences / totalCorpusOccurrences) * 100;

  return HomeSummary(
    streakDays: streakDays,
    coveragePercent: coveragePercent,
    learnedOccurrences: learnedOccurrences,
  );
});

class TodayLesson {
  const TodayLesson({
    required this.dayNumber,
    required this.newWordCount,
    required this.reviewCount,
    required this.estimatedMinutes,
    required this.isComplete,
  });

  final int dayNumber;
  final int newWordCount;
  final int reviewCount;
  final int estimatedMinutes;
  final bool isComplete;
}

/// New words take ~75s each, reviews ~20s each (master spec §4.1).
int _estimateMinutes(int newWordCount, int reviewCount) {
  final seconds = newWordCount * 75 + reviewCount * 20;
  return max(1, (seconds / 60).round());
}

/// Today's lesson summary — day number (which 5-word batch to serve) is
/// approximated by [WordsRepository.getCurrentDayNumber] until the real
/// Day Path screen (TRACKER Sprint 3.4) replaces it. `isComplete` is a
/// SEPARATE question — "has the user already done a session today" — and
/// comes from [SessionsRepository.hasLoggedSessionToday], a real calendar
/// day check, not from whether the content-day's words are all attempted
/// (that would only flip once the whole day's batch is done, which can
/// span multiple calendar days and never reflects "done for today").
final todayLessonProvider = FutureProvider.autoDispose<TodayLesson>((
  ref,
) async {
  final wordsRepo = ref.watch(wordsRepositoryProvider);
  final reviewsRepo = ref.watch(reviewsRepositoryProvider);
  final sessionsRepo = ref.watch(sessionsRepositoryProvider);

  final day = await wordsRepo.getCurrentDayNumber();
  final newWords = await wordsRepo.getWordsForDay(day);
  final reviewCount = await reviewsRepo.getReviewQueueCount();
  final isComplete = await sessionsRepo.hasLoggedSessionToday();

  return TodayLesson(
    dayNumber: day,
    newWordCount: newWords.length,
    reviewCount: reviewCount,
    estimatedMinutes: _estimateMinutes(newWords.length, reviewCount),
    isComplete: isComplete,
  );
});
