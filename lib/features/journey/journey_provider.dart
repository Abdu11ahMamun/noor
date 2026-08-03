import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/reviews_repository.dart';
import '../../core/repositories/sessions_repository.dart';
import '../../core/repositories/words_repository.dart';

class JourneySummary {
  const JourneySummary({
    required this.totalWordsLearned,
    required this.currentStreak,
    required this.totalPlantsInGarden,
    required this.plantsNeedingCare,
  });

  /// Bucket >= 2 — reuses [WordsRepository.getLearnedWordCount] verbatim.
  final int totalWordsLearned;

  /// Reuses [SessionsRepository.getStreak] verbatim.
  final int currentStreak;

  final int totalPlantsInGarden;

  /// Count of garden plants currently wilting or fading — deliberately
  /// excludes healthy ones, since "needing care" is the whole point of
  /// this stat.
  final int plantsNeedingCare;
}

/// আমার যাত্রা tab's top-level stats (TRACKER Sprint 5.1).
final journeySummaryProvider = FutureProvider.autoDispose<JourneySummary>((
  ref,
) async {
  final wordsRepo = ref.watch(wordsRepositoryProvider);
  final sessionsRepo = ref.watch(sessionsRepositoryProvider);
  final reviewsRepo = ref.watch(reviewsRepositoryProvider);

  final totalWordsLearned = await wordsRepo.getLearnedWordCount();
  final currentStreak = await sessionsRepo.getStreak();
  final plants = await reviewsRepo.getAllGardenPlants(wordsRepo);
  final plantsNeedingCare = plants
      .where(
        (p) => p.state == GardenState.wilting || p.state == GardenState.fading,
      )
      .length;

  return JourneySummary(
    totalWordsLearned: totalWordsLearned,
    currentStreak: currentStreak,
    totalPlantsInGarden: plants.length,
    plantsNeedingCare: plantsNeedingCare,
  );
});
