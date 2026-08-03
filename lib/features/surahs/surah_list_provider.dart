import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/surahs_repository.dart';

class SurahListItem {
  const SurahListItem({
    required this.id,
    required this.nameAr,
    required this.nameBn,
    required this.ayatCount,
    required this.revelation,
    required this.completedRatio,
  });

  final int id;
  final String nameAr;
  final String nameBn;
  final int ayatCount;

  /// "মাক্কী" or "মাদানী" — stored verbatim, already Bengali.
  final String revelation;

  /// 0.0–1.0 — [SurahsRepository.getSurahKnownPercent] / 100.
  final double completedRatio;
}

/// Surah List's rows (TRACKER Sprint 4.3).
final surahListProvider = FutureProvider.autoDispose<List<SurahListItem>>((
  ref,
) async {
  final repo = ref.watch(surahsRepositoryProvider);
  final surahs = await repo.getAllSurahs();

  return [
    for (final surah in surahs)
      SurahListItem(
        id: surah.id,
        nameAr: surah.nameAr,
        nameBn: surah.nameBn,
        ayatCount: surah.ayatCount,
        revelation: surah.revelation,
        completedRatio: (await repo.getSurahKnownPercent(surah.id)) / 100,
      ),
  ];
});
