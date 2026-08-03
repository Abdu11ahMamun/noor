import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/repositories/surahs_repository.dart';

class ScrambleState {
  const ScrambleState({
    this.ayah,
    this.tiles = const [],
    this.slots = const [],
    this.success = false,
    this.loading = true,
  });

  final ScrambleAyah? ayah;

  /// Words not yet placed into a slot, in their current (shuffled) order.
  final List<SurahWord> tiles;

  /// One entry per word in the ayah — index 0 is the ayah's 1st word,
  /// filled first (rendered rightmost by the screen's RTL layout). Null
  /// means that slot is still empty.
  final List<SurahWord?> slots;

  final bool success;
  final bool loading;

  bool get allSlotsFilled => slots.isNotEmpty && slots.every((s) => s != null);

  ScrambleState copyWith({
    ScrambleAyah? ayah,
    bool clearAyah = false,
    List<SurahWord>? tiles,
    List<SurahWord?>? slots,
    bool? success,
    bool? loading,
  }) {
    return ScrambleState(
      ayah: clearAyah ? null : (ayah ?? this.ayah),
      tiles: tiles ?? this.tiles,
      slots: slots ?? this.slots,
      success: success ?? this.success,
      loading: loading ?? this.loading,
    );
  }
}

class ScrambleNotifier extends StateNotifier<ScrambleState> {
  ScrambleNotifier({
    required SurahsRepository surahsRepository,
    Random? random,
  })  : _surahsRepository = surahsRepository,
        _random = random ?? Random(),
        super(const ScrambleState()) {
    newGame();
  }

  final SurahsRepository _surahsRepository;
  final Random _random;

  /// Fetches a fresh [ScrambleAyah] and re-shuffles its tiles — called on
  /// first load and by the "নতুন খেলা" button. Genuinely re-shuffles every
  /// time (not a fixed order reused across games).
  Future<void> newGame() async {
    state = state.copyWith(loading: true, clearAyah: true, tiles: const []);

    final ayah = await _surahsRepository.getRandomScrambleAyah();
    if (!mounted) return;

    if (ayah == null) {
      state = const ScrambleState(loading: false);
      return;
    }

    final shuffled = [...ayah.wordsInOrder]..shuffle(_random);
    state = ScrambleState(
      ayah: ayah,
      tiles: shuffled,
      slots: List<SurahWord?>.filled(ayah.wordsInOrder.length, null),
      loading: false,
    );
  }

  /// Moves the tile at [tileIndex] (within [ScrambleState.tiles]) into the
  /// next empty slot.
  void placeTile(int tileIndex) {
    if (state.success || state.ayah == null) return;
    final nextEmpty = state.slots.indexWhere((s) => s == null);
    if (nextEmpty == -1) return;

    final tile = state.tiles[tileIndex];
    final newTiles = [...state.tiles]..removeAt(tileIndex);
    final newSlots = [...state.slots];
    newSlots[nextEmpty] = tile;

    state = state.copyWith(tiles: newTiles, slots: newSlots);
  }

  /// Returns the word in [slotIndex] back to the tile pool.
  void returnTile(int slotIndex) {
    if (state.success) return;
    final word = state.slots[slotIndex];
    if (word == null) return;

    final newSlots = [...state.slots];
    newSlots[slotIndex] = null;

    state = state.copyWith(tiles: [...state.tiles, word], slots: newSlots);
  }

  /// Empties every slot back into the tile pool.
  void clearSlots() {
    if (state.success || state.ayah == null) return;
    final wordsFromSlots = state.slots.whereType<SurahWord>().toList();
    if (wordsFromSlots.isEmpty) return;

    state = state.copyWith(
      tiles: [...state.tiles, ...wordsFromSlots],
      slots: List<SurahWord?>.filled(state.slots.length, null),
    );
  }

  /// Checks the current slot arrangement against the real ayah word order.
  /// Returns false (and leaves [ScrambleState.success] false) if any slot
  /// is empty or any word is out of place — the caller shows a shake, not
  /// a red X, per the master spec.
  bool checkAnswer() {
    final ayah = state.ayah;
    if (ayah == null || !state.allSlotsFilled) return false;

    for (var i = 0; i < ayah.wordsInOrder.length; i++) {
      if (state.slots[i]?.wordPosition != ayah.wordsInOrder[i].wordPosition) {
        return false;
      }
    }

    state = state.copyWith(success: true);
    return true;
  }
}

final scrambleProvider =
    StateNotifierProvider.autoDispose<ScrambleNotifier, ScrambleState>(
  (ref) => ScrambleNotifier(
    surahsRepository: ref.watch(surahsRepositoryProvider),
  ),
);
