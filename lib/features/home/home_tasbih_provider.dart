import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/tasbih_sessions_repository.dart';

/// Home's always-on quick dhikr counter. Deliberately a SEPARATE notifier
/// from [PocketTasbihNotifier] (features/tasbih/pocket_tasbih_provider.dart)
/// rather than sharing it: Home is never disposed while the app is open
/// (BottomNavShell keeps every tab alive inside an IndexedStack), so a
/// single dispose()-time save — that screen's whole strategy — would
/// never fire here. Both notifiers write to the same `tasbih_sessions`
/// table, so today/all-time totals stay one source of truth regardless
/// of which surface counted the tap.
class HomeTasbihState {
  const HomeTasbihState({this.count = 0});

  final int count;

  HomeTasbihState copyWith({int? count}) =>
      HomeTasbihState(count: count ?? this.count);
}

class HomeTasbihNotifier extends StateNotifier<HomeTasbihState> {
  HomeTasbihNotifier({required TasbihSessionsRepository repository})
      : _repository = repository,
        super(const HomeTasbihState()) {
    _stopwatch.start();
  }

  final TasbihSessionsRepository _repository;
  final Stopwatch _stopwatch = Stopwatch();

  void increment() => state = state.copyWith(count: state.count + 1);

  /// Persists the accumulated count (if any) and zeroes it. Unlike
  /// [PocketTasbihNotifier.saveIfNeeded] (which fires once, right before
  /// its screen is torn down), this notifier lives for the whole app
  /// session and is expected to be called repeatedly — on backgrounding
  /// and as a dispose() fallback — so it MUST reset the count after each
  /// save, or the same taps would be written into history again on the
  /// next call.
  Future<void> saveIfNeeded() async {
    if (state.count <= 0) return;
    final count = state.count;
    final elapsedSeconds = _stopwatch.elapsed.inSeconds;
    state = state.copyWith(count: 0);
    _stopwatch
      ..reset()
      ..start();
    await _repository.saveSession(count: count, durationSeconds: elapsedSeconds);
  }

  /// Same persistence as [saveIfNeeded], but never assigns to `state`.
  /// Only safe entry point from a widget's OWN `dispose()`: assigning
  /// `state` there can throw a "defunct element" assertion, because
  /// Riverpod notifies listeners synchronously and this exact widget may
  /// still be registered as one mid-unmount. Skipping the reset is fine
  /// here in practice — dispose() firing at all means the whole provider
  /// container is going away (real app exit / hot restart), so nothing
  /// will ever read this notifier's `state` again regardless.
  Future<void> flushOnDispose() async {
    if (state.count <= 0) return;
    await _repository.saveSession(
      count: state.count,
      durationSeconds: _stopwatch.elapsed.inSeconds,
    );
  }
}

final homeTasbihProvider =
    StateNotifierProvider<HomeTasbihNotifier, HomeTasbihState>(
  (ref) => HomeTasbihNotifier(
    repository: ref.watch(tasbihSessionsRepositoryProvider),
  ),
);
