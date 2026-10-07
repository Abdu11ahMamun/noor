import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/badges_repository.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/router/app_router.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/noor_colors.dart';
import 'package:noor/core/utils/bn_digits.dart';
import 'package:noor/features/quiz/quiz_screen.dart';
import 'package:noor/features/session/session_complete_screen.dart';

WordsCompanion _word(String arabic, String meaning, int order) {
  return WordsCompanion.insert(
    arabic: arabic,
    transliteration: 't$order',
    banglaMeaning: meaning,
    englishMeaning: 'e$order',
    root: const Value(null),
    wordType: 'বিশেষ্য',
    occurrenceCount: 100,
    dayNumber: 1,
    orderInDay: order,
    hookFactBn: const Value('হুক'),
  );
}

void main() {
  late AppDatabase db;
  late ReviewsRepository reviewsRepo;
  late List<Word> allWords;
  late List<Word> quizWords;

  final learnedAt = DateTime(2026, 7, 15, 9);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    reviewsRepo = ReviewsRepository(db);
    await db.batch((b) {
      b.insertAll(db.words, [
        for (var i = 1; i <= 8; i++) _word('আরবি$i', 'অর্থ$i', i),
      ]);
    });
    allWords = await db.select(db.words).get();
    quizWords = allWords.take(5).toList();

    // Simulate the flashcard flow: the 5 quiz words were just learned at
    // মোটামুটি → bucket 2.
    for (final w in quizWords) {
      await reviewsRepo.recordInitialLearning(
        'w:${w.id}',
        InitialConfidence.okay,
        now: learnedAt,
      );
    }
  });

  tearDown(() => db.close());

  Future<void> pumpQuiz(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          // Needed even for the base quiz flow now: the last question's
          // "next" tap navigates to AppRoutes.sessionComplete (TRACKER —
          // Session Complete is its own screen, no longer rendered inline).
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: QuizScreen(
            quizWords: quizWords,
            flashcardElapsedSeconds: 300,
            coverageBeforeSession: 10.0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> answer(
    WidgetTester tester, {
    required Word target,
    required bool confident,
    required bool correctly,
  }) async {
    await tester.tap(find.byKey(
        ValueKey(confident ? 'confidence_yes' : 'confidence_no')));
    await tester.pump();

    final int optionWordId;
    if (correctly) {
      optionWordId = target.id;
    } else {
      // Find any rendered option that is not the target.
      final wrong = allWords.firstWhere(
        (w) =>
            w.id != target.id &&
            tester.any(find.byKey(ValueKey('option_${w.id}'))),
      );
      optionWordId = wrong.id;
    }
    await tester.tap(find.byKey(ValueKey('option_$optionWordId')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('next')));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'full 5-question run-through writes the expected SRS bucket states',
      (tester) async {
    await pumpQuiz(tester);

    // Q1 correct + confident        → bucket 2 → 3
    // Q2 correct + NOT confident    → +1 → 3 (good, cap irrelevant)
    // Q3 wrong  + confident         → bucket 1, lapse
    // Q4 correct + confident        → 2 → 3
    // Q5 correct + confident        → 2 → 3
    await answer(tester, target: quizWords[0], confident: true, correctly: true);
    await answer(tester,
        target: quizWords[1], confident: false, correctly: true);
    await answer(tester,
        target: quizWords[2], confident: true, correctly: false);
    await answer(tester, target: quizWords[3], confident: true, correctly: true);
    await answer(tester, target: quizWords[4], confident: true, correctly: true);

    // The last question's "next" tap navigated to the real Session
    // Complete screen (no longer rendered inline) — positive framing
    // only, keyed off newLearned (quizWords.length), not correctCount.
    expect(find.byType(SessionCompleteScreen), findsOneWidget);
    expect(find.text(S.todayAchievement), findsOneWidget);
    expect(find.text('${toBn(5)}${S.wordsStrengthened}'), findsOneWidget);
    expect(find.text('${toBn(5)}${S.newSprouts}'), findsOneWidget);

    Future<Review> review(Word w) async =>
        (await reviewsRepo.getReview('w:${w.id}'))!;

    expect((await review(quizWords[0])).bucket, 3);
    expect((await review(quizWords[1])).bucket, 3);

    final lapsed = await review(quizWords[2]);
    expect(lapsed.bucket, 1);
    expect(lapsed.totalLapses, 1);

    expect((await review(quizWords[3])).bucket, 3);
    expect((await review(quizWords[4])).bucket, 3);

    // Every quiz word got exactly one quiz answer on top of its initial
    // learning record.
    for (final w in quizWords) {
      expect((await review(w)).totalReviews, 2);
    }
  });

  testWidgets('options stay locked until a confidence chip is tapped',
      (tester) async {
    await pumpQuiz(tester);

    final firstOption =
        find.byKey(ValueKey('option_${quizWords[0].id}'));
    // Any option button will do — all are disabled pre-confidence.
    final anyOption = tester
        .widgetList<TextButton>(find.byWidgetPredicate((w) =>
            w is TextButton &&
            (w.key?.toString().contains('option_') ?? false)))
        .toList();
    expect(anyOption.every((b) => b.onPressed == null), isTrue,
        reason: 'options must be locked before the confidence tap');

    await tester.tap(find.byKey(const ValueKey('confidence_yes')));
    await tester.pump();

    final unlocked = tester
        .widgetList<TextButton>(find.byWidgetPredicate((w) =>
            w is TextButton &&
            (w.key?.toString().contains('option_') ?? false)))
        .toList();
    expect(unlocked.every((b) => b.onPressed != null), isTrue);

    // Submit still disabled until an option is chosen.
    expect(
        tester
            .widget<ElevatedButton>(find.byKey(const ValueKey('submit')))
            .onPressed,
        isNull);

    if (tester.any(firstOption)) {
      await tester.tap(firstOption);
      await tester.pump();
      expect(
          tester
              .widget<ElevatedButton>(find.byKey(const ValueKey('submit')))
              .onPressed,
          isNotNull);
    }
  });

  group('redesigned quiz visuals (Sprint 1.1)', () {
    const noor = NoorColors.light;

    Future<void> pumpStyled(
      WidgetTester tester, {
      List<Word>? words,
      bool reduced = false,
    }) async {
      Widget app = ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: QuizScreen(
            quizWords: words ?? quizWords,
            flashcardElapsedSeconds: 1,
            coverageBeforeSession: 0,
          ),
        ),
      );
      if (reduced) {
        app = MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: app,
        );
      }
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
    }

    BoxDecoration cardDecoration(WidgetTester tester, int wordId) =>
        tester
            .widget<Container>(find.byKey(ValueKey('option_card_$wordId')))
            .decoration! as BoxDecoration;

    int anyOtherOptionId(WidgetTester tester, int notId) => allWords
        .firstWhere((w) =>
            w.id != notId &&
            tester.any(find.byKey(ValueKey('option_${w.id}'))))
        .id;

    Future<void> chooseConfident(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('confidence_yes')));
      await tester.pumpAndSettle();
    }

    testWidgets(
        'an option selected but not yet submitted is visibly different '
        'from a default option (teal 2px border + tint vs plain 1px)',
        (tester) async {
      await pumpStyled(tester);
      await chooseConfident(tester);

      final target = quizWords[0].id;
      final other = anyOtherOptionId(tester, target);
      await tester.tap(find.byKey(ValueKey('option_$target')));
      await tester.pumpAndSettle();

      final selected = cardDecoration(tester, target);
      final plain = cardDecoration(tester, other);
      final selectedBorder = (selected.border! as Border).top;
      final plainBorder = (plain.border! as Border).top;

      expect(selectedBorder.color, noor.teal);
      expect(selectedBorder.width, 2);
      expect(plainBorder.color, noor.cardBorder);
      expect(plainBorder.width, 1);
      expect(selected.color, isNot(plain.color),
          reason: 'selected card carries a faint teal tint');
      expect(plain.color, noor.cardBg);
    });

    testWidgets(
        'after a WRONG answer: correct option is sage + labelled, the '
        "user's wrong pick is a neutral heavy outline (not sage, not red)",
        (tester) async {
      await pumpStyled(tester);
      await chooseConfident(tester);

      final target = quizWords[0].id;
      final wrong = anyOtherOptionId(tester, target);
      await tester.tap(find.byKey(ValueKey('option_$wrong')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('submit')));
      await tester.pumpAndSettle();

      final correctDeco = cardDecoration(tester, target);
      final wrongDeco = cardDecoration(tester, wrong);
      final correctBorder = (correctDeco.border! as Border).top;
      final wrongBorder = (wrongDeco.border! as Border).top;

      expect(correctBorder.color, noor.sage);
      expect(correctDeco.color, isNotNull);
      expect(correctDeco.color, isNot(noor.cardBg),
          reason: 'sage-tinted background');

      expect(wrongBorder.color, noor.headingText);
      expect(wrongBorder.width, 2.5);
      expect(wrongDeco.color, isNull, reason: 'wrong pick has no fill');
      expect(wrongBorder.color, isNot(noor.sage));
      expect(wrongBorder.color, isNot(noor.rubric));

      expect(correctDeco, isNot(equals(wrongDeco)));
      // Inline label only on the correct option, shown exactly once.
      expect(find.text(S.correct), findsOneWidget);
      expect(
        find.descendant(
            of: find.byKey(ValueKey('option_card_$target')),
            matching: find.text(S.correct)),
        findsOneWidget,
      );
    });

    testWidgets(
        'a CORRECT pick gets the sage state + label and no hint card',
        (tester) async {
      await pumpStyled(tester);
      await chooseConfident(tester);

      final target = quizWords[0].id;
      await tester.tap(find.byKey(ValueKey('option_$target')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('submit')));
      await tester.pumpAndSettle();

      expect(((cardDecoration(tester, target).border!) as Border).top.color,
          noor.sage);
      expect(find.text(S.correct), findsOneWidget);
      expect(find.byKey(const ValueKey('quiz_hint_card')), findsNothing);
    });

    testWidgets(
        'options block is dimmed (40%) until a confidence chip is chosen, '
        'and options are inert meanwhile', (tester) async {
      await pumpStyled(tester);

      AnimatedOpacity block() => tester.widget<AnimatedOpacity>(
          find.byKey(const ValueKey('quiz_options_block')));
      expect(block().opacity, 0.4);

      await chooseConfident(tester);
      expect(block().opacity, 1.0);
    });

    testWidgets('hint card shows hookFactBn when present', (tester) async {
      await pumpStyled(tester); // every seeded test word has hookFactBn 'হুক'
      await chooseConfident(tester);
      final wrong = anyOtherOptionId(tester, quizWords[0].id);
      await tester.tap(find.byKey(ValueKey('option_$wrong')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('submit')));
      await tester.pumpAndSettle();

      final hint = find.byKey(const ValueKey('quiz_hint_card'));
      expect(hint, findsOneWidget);
      expect(find.descendant(of: hint, matching: find.text(S.memoryHint)),
          findsOneWidget);
      expect(find.descendant(of: hint, matching: find.text('হুক')),
          findsOneWidget);
    });

    testWidgets(
        'hint card falls back to the "correct answer" line when hookFactBn '
        'is null — never an empty card', (tester) async {
      final noHook = [
        for (final w in quizWords) w.copyWith(hookFactBn: const Value(null)),
      ];
      await pumpStyled(tester, words: noHook);
      await chooseConfident(tester);
      final wrong = anyOtherOptionId(tester, noHook[0].id);
      await tester.tap(find.byKey(ValueKey('option_$wrong')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('submit')));
      await tester.pumpAndSettle();

      final hint = find.byKey(const ValueKey('quiz_hint_card'));
      expect(hint, findsOneWidget);
      expect(find.descendant(of: hint, matching: find.textContaining(S.wrongCorrectWas)),
          findsOneWidget);
      expect(find.descendant(of: hint, matching: find.textContaining(noHook[0].banglaMeaning)),
          findsOneWidget);
      expect(find.descendant(of: hint, matching: find.text(S.memoryHint)),
          findsNothing);
    });

    /// Samples the pulse (scale of the correct card) and the shake (x
    /// offset of the wrong card) over the SAME 360ms window — both start on
    /// the same frame, so sequential windows would miss the shorter one.
    Future<({List<double> scales, List<double> shakes})> sampleFx(
        WidgetTester tester, int correctId, int wrongId) async {
      final scales = <double>[];
      final shakes = <double>[];
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 30));
        final s = find.byKey(ValueKey('option_fx_$correctId'));
        final w = find.byKey(ValueKey('option_fx_$wrongId'));
        if (tester.any(s)) scales.add(tester.widget<Transform>(s).transform.storage[0]);
        if (tester.any(w)) shakes.add(tester.widget<Transform>(w).transform.storage[12]);
      }
      return (scales: scales, shakes: shakes);
    }

    testWidgets(
        'normal motion: the correct option pulses and the wrong pick '
        'shakes (transform visibly leaves identity)', (tester) async {
      await pumpStyled(tester);
      await chooseConfident(tester);
      final target = quizWords[0].id;
      final wrong = anyOtherOptionId(tester, target);
      await tester.tap(find.byKey(ValueKey('option_$wrong')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('submit')));
      await tester.pump();

      final fx = await sampleFx(tester, target, wrong);
      expect(fx.scales.reduce(max), greaterThan(1.005));
      expect(fx.shakes.map((v) => v.abs()).reduce(max), greaterThan(1.0));
      await tester.pumpAndSettle(); // finite animations settle
    });

    testWidgets(
        'reduced motion: jumps straight to the end state — no pulse, no '
        'shake, no running animation', (tester) async {
      await pumpStyled(tester, reduced: true);
      await chooseConfident(tester);
      final target = quizWords[0].id;
      final wrong = anyOtherOptionId(tester, target);
      await tester.tap(find.byKey(ValueKey('option_$wrong')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('submit')));
      await tester.pump();

      // End state is already on screen on the very first frame.
      expect(((cardDecoration(tester, target).border!) as Border).top.color,
          noor.sage);
      expect(((cardDecoration(tester, wrong).border!) as Border).top.width, 2.5);

      final fx = await sampleFx(tester, target, wrong);
      expect(fx.scales, isNotEmpty);
      expect(fx.shakes, isNotEmpty);
      expect(fx.scales.every((s) => s == 1.0), isTrue);
      expect(fx.shakes.every((s) => s == 0.0), isTrue);
    });
  });

  group('badge ceremony on session completion (TRACKER Sprint 5.2)', () {
    Future<void> pumpQuizWithRouter(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            onGenerateRoute: AppRouter.onGenerateRoute,
            home: QuizScreen(
              quizWords: quizWords,
              flashcardElapsedSeconds: 300,
              coverageBeforeSession: 10.0,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> answerAllCorrectly(WidgetTester tester) async {
      for (final word in quizWords) {
        await answer(tester, target: word, confident: true, correctly: true);
      }
    }

    testWidgets(
        'completing a session that crosses the first_sprout threshold '
        'shows the ceremony dialog with the correct badge title',
        (tester) async {
      await pumpQuizWithRouter(tester);
      // The last question's "next" tap (inside answer()) navigates to
      // Session Complete; that screen's own trailing pumpAndSettle()
      // (inside answer() too) waits out the WHOLE reveal sequence,
      // including the badge ceremony's automatic post-settle trigger —
      // no separate "finish" button exists to tap anymore.
      await answerAllCorrectly(tester);

      // 5 words already bucket >= 2 from setUp → first_sprout is newly
      // eligible the moment this session's checkAndAwardEligibleBadges
      // runs, since the badges table starts empty each test.
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('প্রথম চারা'), findsOneWidget);
    });

    testWidgets(
        'completing a session that crosses no NEW threshold shows no '
        'dialog (first_sprout already earned beforehand)', (tester) async {
      await BadgesRepository(db).awardBadge('first_sprout');

      await pumpQuizWithRouter(tester);
      await answerAllCorrectly(tester);

      expect(find.byType(AlertDialog), findsNothing);
    });
  });
  testWidgets('renders without error in dark theme', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: QuizScreen(
            quizWords: quizWords,
            flashcardElapsedSeconds: 300,
            coverageBeforeSession: 10.0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
