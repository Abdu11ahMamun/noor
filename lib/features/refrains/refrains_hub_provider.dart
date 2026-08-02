import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/refrains_repository.dart';

class RefrainGroupSummary {
  const RefrainGroupSummary({
    required this.id,
    required this.titleBn,
    required this.icon,
    required this.learned,
    required this.total,
  });

  final int id;
  final String titleBn;

  /// Lucide-style icon name (e.g. `sparkles`) as seeded — see
  /// seed_refrain_groups.dart. Mapped to a Material stand-in at render
  /// time (see refrains_hub_screen.dart's `_iconFor`).
  final String icon;

  final int learned;
  final int total;
}

/// Refrains Hub's 8 group cards (TRACKER Sprint 4.2).
final refrainsHubProvider =
    FutureProvider.autoDispose<List<RefrainGroupSummary>>((ref) async {
  final repo = ref.watch(refrainsRepositoryProvider);
  final groups = await repo.getAllGroups();

  return [
    for (final group in groups)
      RefrainGroupSummary(
        id: group.id,
        titleBn: group.titleBn,
        icon: group.icon,
        learned: await repo.getGroupLearnedCount(group.id),
        total: await repo.getGroupTotalCount(group.id),
      ),
  ];
});
