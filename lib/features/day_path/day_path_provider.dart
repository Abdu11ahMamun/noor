import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/words_repository.dart';

class DayNode {
  const DayNode({
    required this.dayNumber,
    required this.state,
    required this.isMilestone,
  });

  final int dayNumber;
  final DayNodeState state;
  final bool isMilestone;
}

/// Milestone days on the path: day 7 (Al-Fatiha's unique vocabulary
/// complete), every 10th day (10/20/30/40/50), and [maxDay] itself — the
/// actual "২৫০ শব্দ সম্পন্ন" finish line. [maxDay] isn't hardcoded to 50
/// because the real seeded content currently ends on day 51 (250 words
/// don't split evenly into 50 days of 5); flagging it dynamically means
/// this stays correct if the seed content is later rebalanced.
bool _isMilestoneDay(int day, int maxDay) {
  return day == 7 || day % 10 == 0 || day == maxDay;
}

/// Day Path screen's data (TRACKER Sprint 3.4) — one [DayNode] per
/// seeded day, composing [WordsRepository.getAllDayStates] with a
/// locally-computed milestone flag (pure day-number math, no DB call).
final dayPathProvider = FutureProvider.autoDispose<List<DayNode>>((ref) async {
  final wordsRepo = ref.watch(wordsRepositoryProvider);
  final states = await wordsRepo.getAllDayStates();
  final maxDay = states.length;

  return [
    for (var i = 0; i < states.length; i++)
      DayNode(
        dayNumber: i + 1,
        state: states[i],
        isMilestone: _isMilestoneDay(i + 1, maxDay),
      ),
  ];
});
