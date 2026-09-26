import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/words_repository.dart';

/// One face of one word — each learned word produces exactly 2 cards
/// (one Arabic-faced, one Bengali-faced), and a "match" is finding both
/// faces of the same word.
class MatchCard {
  const MatchCard({
    required this.id,
    required this.wordId,
    required this.isArabicFace,
    required this.displayText,
    this.isMatched = false,
    this.isFaceUp = false,
  });

  /// Unique per card INSTANCE, not per word — e.g. `w12-ar`/`w12-bn`.
  final String id;
  final int wordId;
  final bool isArabicFace;
  final String displayText;
  final bool isMatched;
  final bool isFaceUp;

  MatchCard copyWith({bool? isMatched, bool? isFaceUp}) {
    return MatchCard(
      id: id,
      wordId: wordId,
      isArabicFace: isArabicFace,
      displayText: displayText,
      isMatched: isMatched ?? this.isMatched,
      isFaceUp: isFaceUp ?? this.isFaceUp,
    );
  }
}

class MemoryMatchState {
  const MemoryMatchState({
    this.cards = const [],
    this.flippedIds = const [],
    this.mismatchedIds = const [],
    this.matchedPairs = 0,
    this.totalPairs = 0,
    this.attemptCount = 0,
    this.loading = true,
  });

  final List<MatchCard> cards;

  /// Currently face-up, unmatched cards — max 2 at a time.
  final List<String> flippedIds;

  /// The 2 card ids currently showing a wrong-guess mismatch, about to
  /// flip back face-down. UI-only signal (e.g. for styling); cleared once
  /// the flip-back actually happens.
  final List<String> mismatchedIds;

  final int matchedPairs;
  final int totalPairs;
  final int attemptCount;
  final bool loading;

  bool get isComplete => totalPairs > 0 && matchedPairs == totalPairs;

  MemoryMatchState copyWith({
    List<MatchCard>? cards,
    List<String>? flippedIds,
    List<String>? mismatchedIds,
    int? matchedPairs,
    int? totalPairs,
    int? attemptCount,
    bool? loading,
  }) {
    return MemoryMatchState(
      cards: cards ?? this.cards,
      flippedIds: flippedIds ?? this.flippedIds,
      mismatchedIds: mismatchedIds ?? this.mismatchedIds,
      matchedPairs: matchedPairs ?? this.matchedPairs,
      totalPairs: totalPairs ?? this.totalPairs,
      attemptCount: attemptCount ?? this.attemptCount,
      loading: loading ?? this.loading,
    );
  }
}

class MemoryMatchNotifier extends StateNotifier<MemoryMatchState> {
  MemoryMatchNotifier({
    required WordsRepository wordsRepository,
    Random? random,
  })  : _wordsRepository = wordsRepository,
        _random = random ?? Random(),
        super(const MemoryMatchState()) {
    newGame();
  }

  final WordsRepository _wordsRepository;
  final Random _random;

  /// Bumped on every [newGame]/[_resolvePair] call so a stale delayed
  /// flip-back (from a mismatch whose 800ms hasn't elapsed yet when a new
  /// game starts) can detect it's no longer relevant and no-op instead of
  /// mutating a reset/newer state.
  int _resolveToken = 0;

  /// Fetches a fresh set of learned-word pairs and reshuffles — called on
  /// first load and by "নতুন খেলা". Fewer than 6 learned words → however
  /// many ARE available (smaller grid), never padded, never a crash.
  Future<void> newGame() async {
    _resolveToken++;
    state = const MemoryMatchState(loading: true);

    final words = await _wordsRepository.getRandomLearnedWords(count: 6);
    if (!mounted) return;

    final cards = <MatchCard>[];
    for (final word in words) {
      cards.add(MatchCard(
        id: 'w${word.id}-ar',
        wordId: word.id,
        isArabicFace: true,
        displayText: word.arabic,
      ));
      cards.add(MatchCard(
        id: 'w${word.id}-bn',
        wordId: word.id,
        isArabicFace: false,
        displayText: word.banglaMeaning,
      ));
    }
    cards.shuffle(_random);

    state = MemoryMatchState(
      cards: cards,
      totalPairs: words.length,
      loading: false,
    );
  }

  /// Flips [cardId] face-up. No-op if 2 cards are already face-up (must
  /// resolve first), or the card is already matched/face-up.
  void flipCard(String cardId) {
    if (state.flippedIds.length >= 2) return;

    final card = state.cards.firstWhere((c) => c.id == cardId);
    if (card.isMatched || card.isFaceUp) return;

    final newCards = [
      for (final c in state.cards)
        c.id == cardId ? c.copyWith(isFaceUp: true) : c,
    ];
    final newFlipped = [...state.flippedIds, cardId];
    state = state.copyWith(cards: newCards, flippedIds: newFlipped);

    if (newFlipped.length == 2) _resolvePair(newFlipped);
  }

  Future<void> _resolvePair(List<String> flippedIds) async {
    final token = ++_resolveToken;
    final c1 = state.cards.firstWhere((c) => c.id == flippedIds[0]);
    final c2 = state.cards.firstWhere((c) => c.id == flippedIds[1]);
    final isMatch = c1.wordId == c2.wordId && c1.isArabicFace != c2.isArabicFace;

    if (isMatch) {
      final newCards = [
        for (final c in state.cards)
          flippedIds.contains(c.id) ? c.copyWith(isMatched: true) : c,
      ];
      state = state.copyWith(
        cards: newCards,
        flippedIds: const [],
        matchedPairs: state.matchedPairs + 1,
        attemptCount: state.attemptCount + 1,
      );
      return;
    }

    state = state.copyWith(
      mismatchedIds: flippedIds,
      attemptCount: state.attemptCount + 1,
    );

    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted || token != _resolveToken) return;

    final newCards = [
      for (final c in state.cards)
        flippedIds.contains(c.id) ? c.copyWith(isFaceUp: false) : c,
    ];
    state = state.copyWith(
      cards: newCards,
      flippedIds: const [],
      mismatchedIds: const [],
    );
  }
}

final memoryMatchProvider =
    StateNotifierProvider.autoDispose<MemoryMatchNotifier, MemoryMatchState>(
  (ref) => MemoryMatchNotifier(
    wordsRepository: ref.watch(wordsRepositoryProvider),
  ),
);
