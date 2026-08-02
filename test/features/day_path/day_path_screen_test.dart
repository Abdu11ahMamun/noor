import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/router/app_router.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/day_path/day_path_screen.dart';
import 'package:noor/features/flashcard/flashcard_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<void> seedDays(int dayCount) async {
    await db.batch((b) {
      b.insertAll(db.words, [
        for (var d = 1; d <= dayCount; d++)
          WordsCompanion.insert(
            arabic: 'ن$d',
            transliteration: 't$d',
            banglaMeaning: 'অর্থ',
            englishMeaning: 'meaning',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: d,
            orderInDay: 1,
          ),
      ]);
    });
  }

  Future<void> markDayComplete(int day) async {
    final word = await (db.select(db.words)
          ..where((w) => w.dayNumber.equals(day)))
        .getSingle();
    await db.into(db.reviews).insert(
          ReviewsCompanion.insert(
            wordRef: 'w:${word.id}',
            bucket: 1,
            lastReviewedAt: DateTime(2026, 1, 1),
            nextDueAt: DateTime(2026, 1, 2),
          ),
        );
  }

  // The current-day node's pulse ring repeats forever by design, so
  // pumpAndSettle (which waits for all animations to stop) never
  // returns once it's mounted — including on routes pushed on top of it,
  // since the previous route stays alive underneath. A couple of bounded
  // pumps are enough to resolve the FutureProvider, run the post-frame
  // auto-scroll callback, and finish any page-transition animation.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const DayPathScreen(),
        ),
      ),
    );
  }

  testWidgets(
      'tapping a completed day node opens FlashcardScreen for that day',
      (tester) async {
    await seedDays(3);
    await markDayComplete(1); // day 1 complete, day 2 current, day 3 locked
    await pumpScreen(tester);
    await settle(tester);

    await tester.tap(find.byKey(const ValueKey('day_row_1')));
    await settle(tester);

    expect(
      tester.widget<FlashcardScreen>(find.byType(FlashcardScreen)).day,
      1,
    );
  });

  testWidgets('tapping the current day node opens FlashcardScreen for that '
      'day, not day 1', (tester) async {
    await seedDays(3);
    await markDayComplete(1); // day 2 becomes current
    await pumpScreen(tester);
    await settle(tester);

    await tester.tap(find.byKey(const ValueKey('day_row_2')));
    await settle(tester);

    expect(
      tester.widget<FlashcardScreen>(find.byType(FlashcardScreen)).day,
      2,
    );
  });

  testWidgets('tapping a locked day node does not navigate', (tester) async {
    await seedDays(3);
    await markDayComplete(1); // day 3 stays locked
    await pumpScreen(tester);
    await settle(tester);

    await tester.tap(find.byKey(const ValueKey('day_row_3')));
    await settle(tester);

    expect(find.byType(FlashcardScreen), findsNothing);
    expect(find.byType(DayPathScreen), findsOneWidget);
  });

  testWidgets('auto-scrolls near the current day node on load when it is '
      'off-screen', (tester) async {
    await seedDays(30);
    for (var d = 1; d < 25; d++) {
      await markDayComplete(d);
    }
    // Day 25 is current, 24 rows above it — well past one screen's worth.
    await pumpScreen(tester);
    await settle(tester);

    final scrollable = tester.widget<Scrollable>(find.byType(Scrollable));
    final controller = scrollable.controller!;
    expect(controller.offset, greaterThan(0));
  });

  testWidgets('does not auto-scroll (or scrolls to 0) when the current day '
      'is already near the top', (tester) async {
    await seedDays(3); // day 1 current, well within view already
    await pumpScreen(tester);
    await settle(tester);

    final scrollable = tester.widget<Scrollable>(find.byType(Scrollable));
    final controller = scrollable.controller!;
    expect(controller.offset, 0);
  });

  testWidgets('day 7 milestone shows the Fatiha caption', (tester) async {
    await seedDays(10);
    await pumpScreen(tester);
    await settle(tester);

    expect(find.textContaining('সূরা ফাতিহার সব শব্দ'), findsOneWidget);
  });

  testWidgets('renders without error in dark theme', (tester) async {
    await seedDays(5);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const DayPathScreen(),
        ),
      ),
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
