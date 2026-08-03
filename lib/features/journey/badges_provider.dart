import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/badges_repository.dart';

/// Which badge ids the user has earned (TRACKER Sprint 5.2) — thin
/// pass-through, shared between Journey Hub's inline preview and the
/// full Badge Gallery.
final earnedBadgeIdsProvider = FutureProvider.autoDispose<Set<String>>((ref) {
  return ref.watch(badgesRepositoryProvider).getEarnedBadgeIds();
});
