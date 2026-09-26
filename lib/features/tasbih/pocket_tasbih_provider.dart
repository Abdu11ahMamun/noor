import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/tasbih_sessions_repository.dart';

/// [currentCount] is a per-SESSION counter — it resets to 0 every time the
/// screen opens (a fresh [PocketTasbihNotifier] instance), it is NOT the
/// cumulative today/all-time totals shown at the top of the screen (those
/// come straight from [TasbihSessionsRepository]).
class PocketTasbihState {
  const PocketTasbihState({this.count = 0});

  final int count;

  PocketTasbihState copyWith({int? count}) {
    return PocketTasbihState(count: count ?? this.count);
  }
}

class PocketTasbihNotifier extends StateNotifier<PocketTasbihState> {
  PocketTasbihNotifier({required TasbihSessionsRepository repository})
      : _repository = repository,
        super(const PocketTasbihState()) {
    _stopwatch.start();
  }

  final TasbihSessionsRepository _repository;

  /// Starts the moment this notifier is created — i.e. when the screen
  /// opens (TRACKER Sprint 7.1: "start on screen open").
  final Stopwatch _stopwatch = Stopwatch();

  int get elapsedSeconds => _stopwatch.elapsed.inSeconds;

  void increment() => state = state.copyWith(count: state.count + 1);

  /// Zeroes the count WITHOUT saving — a manual reset, distinct from
  /// [saveIfNeeded], which is the only path that ever writes history.
  void reset() => state = state.copyWith(count: 0);

  /// Persists the current session if any taps were counted — called when
  /// the screen is left (back navigation/dispose), since this design has
  /// no explicit save button. A count of 0 is not worth a history row.
  Future<void> saveIfNeeded() async {
    if (state.count <= 0) return;
    await _repository.saveSession(
      count: state.count,
      durationSeconds: elapsedSeconds,
    );
  }
}

final pocketTasbihProvider =
    StateNotifierProvider.autoDispose<PocketTasbihNotifier, PocketTasbihState>(
  (ref) => PocketTasbihNotifier(
    repository: ref.watch(tasbihSessionsRepositoryProvider),
  ),
);
