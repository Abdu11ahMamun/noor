import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/games/scramble_provider.dart';
import 'package:noor/features/games/scramble_screen.dart';

void main() {
  late AppDatabase db;

  final now = DateTime(2026, 8, 1, 10);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<int> seedWord(String arabic) async {
    return db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: arabic,
            transliteration: arabic,
            banglaMeaning: 'অর্থ',
            englishMeaning: 'meaning',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: 1,
            orderInDay: 1,
          ),
        );
  }

  Future<int> seedSurah() async {
    return db.into(db.surahs).insert(
          SurahsCompanion.insert(
            surahNo: 999,
            nameAr: 'عربي',
            nameBn: 'সূরা টেস্ট',
            nameMeaningBn: 'অর্থ',
            ayatCount: 1,
            revelation: 'মাক্কী',
            contextNoteBn: 'নোট',
          ),
        );
  }

  Future<void> seedSurahWord({
    required int surahId,
    required int wordPosition,
    required String arabic,
    int? linkedWordId,
  }) async {
    await db.into(db.surahWords).insert(
          SurahWordsCompanion.insert(
            surahId: surahId,
            ayahNo: 1,
            wordPosition: wordPosition,
            arabic: arabic,
            transliteration: arabic,
            banglaGloss: 'শব্দ',
            linkedWordId: linkedWordId == null
                ? const Value.absent()
                : Value(linkedWordId),
          ),
        );
  }

  Future<void> markKnown(int wordId) async {
    await ReviewsRepository(db)
        .recordInitialLearning('w:$wordId', InitialConfidence.okay, now: now);
  }

  /// Seeds one fully-known 4-word ayah — 100% known ≥ 80% threshold,
  /// qualifies for the scramble game. Each word uses a distinct Arabic
  /// character so tests can target tiles by their text regardless of
  /// shuffle order.
  Future<void> seedReadyAyah() async {
    final surahId = await seedSurah();
    final w1 = await seedWord('ا');
    final w2 = await seedWord('ب');
    final w3 = await seedWord('ج');
    final w4 = await seedWord('د');
    await seedSurahWord(
        surahId: surahId, wordPosition: 1, arabic: 'ا', linkedWordId: w1);
    await seedSurahWord(
        surahId: surahId, wordPosition: 2, arabic: 'ب', linkedWordId: w2);
    await seedSurahWord(
        surahId: surahId, wordPosition: 3, arabic: 'ج', linkedWordId: w3);
    await seedSurahWord(
        surahId: surahId, wordPosition: 4, arabic: 'د', linkedWordId: w4);
    await db.into(db.ayahTranslations).insert(
          AyahTranslationsCompanion.insert(
            surahId: surahId,
            ayahNo: 1,
            banglaText: 'পরীক্ষার অনুবাদ',
          ),
        );
    await markKnown(w1);
    await markKnown(w2);
    await markKnown(w3);
    await markKnown(w4);
  }

  Future<void> pumpScramble(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const ScrambleScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Taps tiles in ascending Arabic-position order (ا, ب, জ, দ) — since
  /// placeTile always fills the earliest empty slot regardless of which
  /// tile was tapped, tapping in this order always yields the CORRECT
  /// arrangement no matter how the tiles were shuffled.
  Future<void> placeCorrectly(WidgetTester tester) async {
    for (final char in ['ا', 'ب', 'ج', 'د']) {
      await tester.tap(find.text(char));
      await tester.pumpAndSettle();
    }
  }

  testWidgets(
      'no words learned yet → warm empty-state message, no crash',
      (tester) async {
    await pumpScramble(tester);

    expect(find.text(S.scrambleNotReady), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'shuffled tiles are actually shuffled — re-shuffles on every new '
      'game, not a fixed order reused every time', (tester) async {
    await seedReadyAyah();
    await pumpScramble(tester);

    const chars = ['ا', 'ب', 'ج', 'د'];
    String currentOrder() =>
        // At the initial (nothing-placed) state, empty slots render as a
        // CustomPaint (no Text), so every Text widget whose data is one
        // of the 4 ayah characters can only come from the tile pool — no
        // need to disambiguate against the slots row's own Wrap.
        tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data)
            .where((d) => d != null && chars.contains(d))
            .join(',');

    // pumpWidget with an isomorphic tree reuses the existing Element (and
    // therefore the same live ScrambleNotifier) rather than tearing it
    // down — so re-shuffling is exercised the same way the "নতুন খেলা"
    // button does it: calling newGame() again on the live notifier.
    final element = tester.element(find.byType(ScrambleScreen));
    final container = ProviderScope.containerOf(element);

    final orders = <String>{currentOrder()};
    for (var trial = 0; trial < 8; trial++) {
      await container.read(scrambleProvider.notifier).newGame();
      await tester.pumpAndSettle();
      orders.add(currentOrder());
    }

    expect(orders.length, greaterThan(1),
        reason: 'across 9 shuffles (initial + 8 new games), the tile pool '
            'order should vary — a fixed/non-shuffled order would produce '
            'the same string every time');
  });

  testWidgets('correct placement triggers the success state', (tester) async {
    await seedReadyAyah();
    await pumpScramble(tester);

    await placeCorrectly(tester);
    await tester.tap(find.text(S.scrambleCheck));
    await tester.pumpAndSettle();

    expect(find.text('ا ب ج د'), findsOneWidget);
    expect(find.text(S.scrambleNewGame), findsOneWidget);
  });

  testWidgets(
      'incorrect placement triggers a shake and does not false-positive '
      'as success', (tester) async {
    await seedReadyAyah();
    await pumpScramble(tester);

    // Reverse order guarantees a wrong arrangement (word 4 lands in the
    // slot meant for word 1, etc.).
    for (final char in ['د', 'ج', 'ب', 'ا']) {
      await tester.tap(find.text(char));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text(S.scrambleCheck));
    await tester.pump();
    // Mid-shake (400ms total): pump to 150ms, avoiding the 25%-multiple
    // instants where sin(4·π·t) is exactly 0.
    await tester.pump(const Duration(milliseconds: 150));

    // Several Material widgets have their own internal Transforms, so
    // check that AT LEAST ONE (ours) shows a nonzero x-displacement,
    // rather than assuming our shake is the only Transform in the tree.
    final anyShaking = tester
        .widgetList<Transform>(find.byType(Transform))
        .any((t) => t.transform.storage[12] != 0);
    expect(anyShaking, isTrue,
        reason: 'the shake animation should have visibly displaced the '
            'slots row mid-animation');

    expect(find.text(S.scrambleNewGame), findsNothing);
    expect(find.text('ا ب ج د'), findsNothing);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('নতুন খেলা resets the puzzle back to a fresh playable state',
      (tester) async {
    await seedReadyAyah();
    await pumpScramble(tester);

    await placeCorrectly(tester);
    await tester.tap(find.text(S.scrambleCheck));
    await tester.pumpAndSettle();
    expect(find.text(S.scrambleNewGame), findsOneWidget);

    await tester.tap(find.text(S.scrambleNewGame));
    await tester.pumpAndSettle();

    expect(find.text(S.scrambleNewGame), findsNothing);
    expect(find.text(S.scrambleCheck), findsOneWidget);
    expect(find.text(S.scrambleClear), findsOneWidget);
  });

  testWidgets('renders without error in dark theme', (tester) async {
    await seedReadyAyah();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: const ScrambleScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
