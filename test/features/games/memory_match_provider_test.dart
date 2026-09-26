import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/words_repository.dart';
import 'package:noor/features/games/memory_match_provider.dart';

WordsCompanion _word(int i) {
  return WordsCompanion.insert(
    arabic: 'আরবি$i',
    transliteration: 't$i',
    banglaMeaning: 'অর্থ$i',
    englishMeaning: 'e$i',
    root: const Value(null),
    wordType: 'বিশেষ্য',
    occurrenceCount: 10,
    dayNumber: 1,
    orderInDay: i,
  );
}

void main() {
  late AppDatabase db;
  late WordsRepository wordsRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    wordsRepo = WordsRepository(db);
  });

  tearDown(() => db.close());

  Future<void> seedLearned(int count) async {
    await db.batch((b) {
      b.insertAll(db.words, [for (var i = 1; i <= count; i++) _word(i)]);
    });
    final all = await wordsRepo.getAllWords();
    final reviewsRepo = ReviewsRepository(db);
    for (final w in all) {
      await reviewsRepo.recordInitialLearning(
          'w:${w.id}', InitialConfidence.okay);
    }
  }

  MemoryMatchNotifier makeNotifier({int seed = 1}) {
    return MemoryMatchNotifier(
      wordsRepository: wordsRepo,
      random: Random(seed),
    );
  }

  Future<MemoryMatchState> ready(MemoryMatchNotifier n) async {
    while (n.state.loading) {
      await Future<void>.delayed(Duration.zero);
    }
    return n.state;
  }

  test('fewer than 6 learned words → a valid smaller game, not a crash',
      () async {
    await seedLearned(3);
    final n = makeNotifier();
    final state = await ready(n);

    expect(state.totalPairs, 3);
    expect(state.cards, hasLength(6));
  });

  test('zero learned words → an empty (but non-crashing) game', () async {
    final n = makeNotifier();
    final state = await ready(n);

    expect(state.totalPairs, 0);
    expect(state.cards, isEmpty);
  });

  test('correct match sets both cards matched and keeps them face-up',
      () async {
    await seedLearned(6);
    final n = makeNotifier();
    await ready(n);

    final wordId = n.state.cards.first.wordId;
    n.flipCard('w$wordId-ar');
    n.flipCard('w$wordId-bn');

    final ar = n.state.cards.firstWhere((c) => c.id == 'w$wordId-ar');
    final bn = n.state.cards.firstWhere((c) => c.id == 'w$wordId-bn');
    expect(ar.isMatched, isTrue);
    expect(bn.isMatched, isTrue);
    expect(ar.isFaceUp, isTrue);
    expect(bn.isFaceUp, isTrue);
    expect(n.state.matchedPairs, 1);
    expect(n.state.attemptCount, 1);
    expect(n.state.flippedIds, isEmpty);
  });

  testWidgets(
      'incorrect match flips both back face-down after the delay, not '
      'immediately', (tester) async {
    await seedLearned(6);
    final n = makeNotifier();
    // The initial load's `ready()` polling loop uses a real
    // Future.delayed(Duration.zero), which — unlike a plain test() body —
    // creates a fake, never-auto-firing timer inside testWidgets' fake
    // async zone. runAsync steps outside that zone so genuine async DB
    // work resolves normally (same pattern as the RepaintBoundary capture
    // in share_card_screen_test.dart); the later 800ms mismatch delay is
    // deliberately left inside the fake zone so `tester.pump` can drive it.
    await tester.runAsync(() => ready(n));

    final distinctWordIds = n.state.cards.map((c) => c.wordId).toSet().toList();
    final wordA = distinctWordIds[0];
    final wordB = distinctWordIds[1];

    n.flipCard('w$wordA-ar');
    n.flipCard('w$wordB-ar'); // different word → guaranteed mismatch

    // Immediately after the 2nd flip: still face-up, flagged mismatched,
    // attempt already counted — the flip-back hasn't happened yet.
    expect(
        n.state.cards.firstWhere((c) => c.id == 'w$wordA-ar').isFaceUp,
        isTrue);
    expect(
        n.state.cards.firstWhere((c) => c.id == 'w$wordB-ar').isFaceUp,
        isTrue);
    expect(n.state.mismatchedIds, unorderedEquals(['w$wordA-ar', 'w$wordB-ar']));
    expect(n.state.attemptCount, 1);

    // Pump the real 800ms delay via flutter_test's fake clock — not a
    // wall-clock wait — same pattern already used for the flashcard
    // screen's stage-4 delay (test/integration/flashcard_session_to_home_test.dart).
    await tester.pump(const Duration(milliseconds: 800));

    expect(
        n.state.cards.firstWhere((c) => c.id == 'w$wordA-ar').isFaceUp,
        isFalse);
    expect(
        n.state.cards.firstWhere((c) => c.id == 'w$wordB-ar').isFaceUp,
        isFalse);
    expect(n.state.mismatchedIds, isEmpty);
    expect(n.state.flippedIds, isEmpty);
  });

  testWidgets(
      'attempt count increments on every 2-card comparison, match or not',
      (tester) async {
    await seedLearned(6);
    final n = makeNotifier();
    await tester.runAsync(() => ready(n));

    final distinctWordIds = n.state.cards.map((c) => c.wordId).toSet().toList();
    final wordA = distinctWordIds[0];
    final wordB = distinctWordIds[1];
    final wordC = distinctWordIds[2];

    // Attempt 1: correct match (both faces of the same word).
    n.flipCard('w$wordA-ar');
    n.flipCard('w$wordA-bn');
    expect(n.state.attemptCount, 1);

    // Attempt 2: incorrect match (2 different words' Arabic faces).
    n.flipCard('w$wordB-ar');
    n.flipCard('w$wordC-ar');
    expect(n.state.attemptCount, 2);

    await tester.pump(const Duration(milliseconds: 800));
    expect(n.state.attemptCount, 2);
  });

  test('newGame() fetches a fresh set and resets progress counters',
      () async {
    await seedLearned(6);
    final n = makeNotifier();
    await ready(n);

    final wordId = n.state.cards.first.wordId;
    n.flipCard('w$wordId-ar');
    n.flipCard('w$wordId-bn');
    expect(n.state.matchedPairs, 1);

    await n.newGame();

    expect(n.state.matchedPairs, 0);
    expect(n.state.attemptCount, 0);
    expect(n.state.totalPairs, 6);
    expect(n.state.cards.every((c) => !c.isFaceUp && !c.isMatched), isTrue);
  });
}
