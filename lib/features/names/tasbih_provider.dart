import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/names_repository.dart';
import '../../core/repositories/reviews_repository.dart';

class BeadState {
  const BeadState({
    required this.position,
    required this.isCounted,
    required this.isDivider,
  });

  final int position;

  /// True iff bucket >= 2 for this name's review — the same "known"
  /// definition used everywhere else in the app.
  final bool isCounted;

  /// The two traditional third-markers on the ring (33, 66).
  final bool isDivider;
}

/// All 99 beads' states in one call — the ring renders from a single
/// list, not 99 independent per-bead provider watches (TRACKER Sprint
/// 4.4).
final tasbihBeadsProvider = FutureProvider.autoDispose<List<BeadState>>((
  ref,
) async {
  final namesRepo = ref.watch(namesRepositoryProvider);
  final reviewsRepo = ref.watch(reviewsRepositoryProvider);

  final names = await namesRepo.getAllNames();
  final beads = <BeadState>[];
  for (final name in names) {
    final review = await reviewsRepo.getReview('n:${name.id}');
    beads.add(
      BeadState(
        position: name.position,
        isCounted: review != null && review.bucket >= 2,
        isDivider: name.position == 33 || name.position == 66,
      ),
    );
  }
  return beads;
});

/// The current/furthest-incomplete bead ([NamesRepository.getCurrentBeadPosition])
/// — the Tasbih Ring screen uses this once, to seed
/// [viewedBeadPositionProvider]'s initial value on first load.
final tasbihCurrentPositionProvider = FutureProvider.autoDispose<int>((
  ref,
) {
  return ref.watch(namesRepositoryProvider).getCurrentBeadPosition();
});

/// Which bead the user is currently BROWSING — deliberately separate from
/// "counted" progress, since the master spec's Tasbih Ring is explorable
/// (any bead, regardless of learned state), not strictly linear. A
/// [StateProvider] can't await async data in its own initializer, so this
/// defaults to 1 here; the screen sets it to
/// [tasbihCurrentPositionProvider]'s resolved value once, the first time
/// that future completes, then leaves it alone for the rest of the
/// session so the user's own taps/prev-next navigation always win.
final viewedBeadPositionProvider = StateProvider.autoDispose<int>((ref) => 1);
