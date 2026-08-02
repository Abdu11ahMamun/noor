import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/names_repository.dart';
import '../../core/repositories/refrains_repository.dart';
import '../../core/repositories/surahs_repository.dart';
import '../../core/repositories/words_repository.dart';

/// One Learn Hub segment card's data. `unlocksAtDay` is null when the
/// segment has no lock at all (vocab, names) — it is only meaningful
/// together with `isUnlocked == false`.
class SegmentSummary {
  const SegmentSummary({
    required this.learnedCount,
    required this.totalCount,
    required this.isUnlocked,
    required this.unlocksAtDay,
  });

  final int learnedCount;
  final int totalCount;
  final bool isUnlocked;
  final int? unlocksAtDay;
}

class LearnHubSummary {
  const LearnHubSummary({
    required this.vocab,
    required this.refrains,
    required this.surahs,
    required this.names,
  });

  final SegmentSummary vocab;
  final SegmentSummary refrains;
  final SegmentSummary surahs;
  final SegmentSummary names;
}

/// Refrains unlock after day 7 (master spec §5.1) — see
/// [WordsRepository.isRefrainsUnlocked].
const _refrainsUnlockDay = 8;

/// Surahs unlock after day 14 (master spec §5.1) — see
/// [WordsRepository.isSurahsUnlocked].
const _surahsUnlockDay = 15;

/// One-shot read of everything the Learn Hub screen's 4 cards need
/// (TRACKER Sprint 4.1). Vocab and names have no lock — they're available
/// from day 1 — so their `isUnlocked` is always true and `unlocksAtDay` is
/// always null.
final learnHubSummaryProvider = FutureProvider.autoDispose<LearnHubSummary>((
  ref,
) async {
  final wordsRepo = ref.watch(wordsRepositoryProvider);
  final refrainsRepo = ref.watch(refrainsRepositoryProvider);
  final surahsRepo = ref.watch(surahsRepositoryProvider);
  final namesRepo = ref.watch(namesRepositoryProvider);

  final learnedWords = await wordsRepo.getLearnedWordCount();
  final totalWords = (await wordsRepo.getAllWords()).length;
  final refrainsUnlocked = await wordsRepo.isRefrainsUnlocked();
  final learnedRefrains = await refrainsRepo.getLearnedRefrainCount();
  final totalRefrains = await refrainsRepo.getTotalRefrainCount();
  final surahsUnlocked = await wordsRepo.isSurahsUnlocked();
  final completedSurahs = await surahsRepo.getCompletedSurahCount();
  final totalSurahs = await surahsRepo.getTotalSurahCount();
  final learnedNames = await namesRepo.getLearnedNameCount();
  final totalNames = await namesRepo.getTotalNameCount();

  return LearnHubSummary(
    vocab: SegmentSummary(
      learnedCount: learnedWords,
      totalCount: totalWords,
      isUnlocked: true,
      unlocksAtDay: null,
    ),
    refrains: SegmentSummary(
      learnedCount: learnedRefrains,
      totalCount: totalRefrains,
      isUnlocked: refrainsUnlocked,
      unlocksAtDay: refrainsUnlocked ? null : _refrainsUnlockDay,
    ),
    surahs: SegmentSummary(
      learnedCount: completedSurahs,
      totalCount: totalSurahs,
      isUnlocked: surahsUnlocked,
      unlocksAtDay: surahsUnlocked ? null : _surahsUnlockDay,
    ),
    names: SegmentSummary(
      learnedCount: learnedNames,
      totalCount: totalNames,
      isUnlocked: true,
      unlocksAtDay: null,
    ),
  );
});
