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
