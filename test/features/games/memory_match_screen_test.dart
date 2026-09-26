import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/words_repository.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/games/memory_match_provider.dart';
import 'package:noor/features/games/memory_match_screen.dart';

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

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<Map<int, Word>> seedLearned(int count) async {
    await db.batch((b) {
      b.insertAll(db.words, [for (var i = 1; i <= count; i++) _word(i)]);
    });
    final all = await WordsRepository(db).getAllWords();
    final reviewsRepo = ReviewsRepository(db);
    for (final w in all) {
      await reviewsRepo.recordInitialLearning(
          'w:${w.id}', InitialConfidence.okay);
    }
    return {for (final w in all) w.id: w};
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    // GridView.builder only builds children within the viewport — the
    // default test window is too short to fit all 12 cards (4 rows × 3
    // cols), so off-screen cards would randomly (depending on shuffle
    // order) fail `find.byKey`. Same fix as badges_screen_test.dart's
    // grid-overflow issue.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const MemoryMatchScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  ProviderContainer containerOf(WidgetTester tester) {
    final element = tester.element(find.byType(MemoryMatchScreen));
    return ProviderScope.containerOf(element);
  }

  testWidgets('0 learned words → warm empty-state message, no crash',
      (tester) async {
    await pumpScreen(tester);

    expect(find.text(S.notEnoughWordsHint), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a matching pair keeps both face-up with matched '
      'styling', (tester) async {
    final wordsById = await seedLearned(6);
    await pumpScreen(tester);

    final container = containerOf(tester);
    final wordId = container.read(memoryMatchProvider).cards.first.wordId;
    final word = wordsById[wordId]!;

    await tester.tap(find.byKey(ValueKey('w$wordId-ar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('w$wordId-bn')));
    await tester.pumpAndSettle();

    final state = container.read(memoryMatchProvider);
    final ar = state.cards.firstWhere((c) => c.id == 'w$wordId-ar');
    final bn = state.cards.firstWhere((c) => c.id == 'w$wordId-bn');
    expect(ar.isMatched, isTrue);
    expect(bn.isMatched, isTrue);
    expect(ar.isFaceUp, isTrue);
    expect(bn.isFaceUp, isTrue);
    expect(find.text(word.arabic), findsOneWidget);
    expect(find.text(word.banglaMeaning), findsOneWidget);
  });

  testWidgets(
      'tapping 2 non-matching cards flips them back down after the delay',
      (tester) async {
    final wordsById = await seedLearned(6);
    await pumpScreen(tester);

    final container = containerOf(tester);
    final distinctIds =
        container.read(memoryMatchProvider).cards.map((c) => c.wordId).toSet().toList();
    final wordA = wordsById[distinctIds[0]]!;
    final wordB = wordsById[distinctIds[1]]!;

    await tester.tap(find.byKey(ValueKey('w${wordA.id}-ar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('w${wordB.id}-ar')));
    await tester.pumpAndSettle();

    // Immediately after the 2nd flip: both still visibly face-up.
    expect(find.text(wordA.arabic), findsOneWidget);
    expect(find.text(wordB.arabic), findsOneWidget);

    // Advance past the 800ms mismatch delay, then let the flip-back
    // animation settle — not a wall-clock wait, the fake test clock.
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    expect(find.text(wordA.arabic), findsNothing);
    expect(find.text(wordB.arabic), findsNothing);
    final state = container.read(memoryMatchProvider);
    expect(state.cards.every((c) => !c.isMatched), isTrue);
  });

  testWidgets('completing the only pair shows the completion message',
      (tester) async {
    await seedLearned(1); // 1 word → 1 pair → the whole game in one match.
    await pumpScreen(tester);

    final container = containerOf(tester);
    final wordId = container.read(memoryMatchProvider).cards.first.wordId;

    await tester.tap(find.byKey(ValueKey('w$wordId-ar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('w$wordId-bn')));
    await tester.pumpAndSettle();

    expect(find.text(S.memoryMatchComplete), findsOneWidget);
    expect(find.text(S.memoryMatchNewGame), findsOneWidget);
  });

  testWidgets('নতুন খেলা resets to a fresh, re-shuffled game', (tester) async {
    await seedLearned(1);
    await pumpScreen(tester);

    final container = containerOf(tester);
    final wordId = container.read(memoryMatchProvider).cards.first.wordId;
    await tester.tap(find.byKey(ValueKey('w$wordId-ar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('w$wordId-bn')));
    await tester.pumpAndSettle();
    expect(find.text(S.memoryMatchComplete), findsOneWidget);

    await tester.tap(find.text(S.memoryMatchNewGame));
    await tester.pumpAndSettle();

    expect(find.text(S.memoryMatchComplete), findsNothing);
    final state = container.read(memoryMatchProvider);
    expect(state.matchedPairs, 0);
    expect(state.attemptCount, 0);
    expect(state.cards.every((c) => !c.isFaceUp && !c.isMatched), isTrue);
  });

  testWidgets('renders without error in dark theme', (tester) async {
    await seedLearned(6);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: const MemoryMatchScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
