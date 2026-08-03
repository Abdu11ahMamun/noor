import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/router/app_router.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/day_path/day_path_screen.dart';
import 'package:noor/features/learn/learn_hub_screen.dart';
import 'package:noor/features/names/tasbih_ring_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<void> pumpHub(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const LearnHubScreen(),
        ),
      ),
    );
  }

  Future<void> seedWords(int count) async {
    await db.batch((b) {
      b.insertAll(db.words, [
        for (var i = 1; i <= count; i++)
          WordsCompanion.insert(
            arabic: 'ك$i',
            transliteration: 't$i',
            banglaMeaning: 'অর্থ',
            englishMeaning: 'meaning',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: 1,
            orderInDay: i,
          ),
      ]);
    });
  }

  testWidgets('fresh install: vocab/names unlocked with 0 totals, refrains/'
      'surahs locked with unlock-day text', (tester) async {
    await pumpHub(tester);
    await tester.pumpAndSettle();

    expect(find.text(S.vocab), findsOneWidget);
    expect(find.text(S.refrains), findsOneWidget);
    expect(find.text(S.salahSurahs), findsOneWidget);
    expect(find.text(S.namesOfAllah), findsOneWidget);

    // Vocab and names: unlocked, 0/0 real totals (empty DB).
    expect(find.text('০/০'), findsNWidgets(2));

    // Refrains locked at day 8, surahs at day 15.
    expect(find.text('৮${S.unlocksAfterDay}'), findsOneWidget);
    expect(find.text('১৫${S.unlocksAfterDay}'), findsOneWidget);

    expect(find.byIcon(Icons.lock_outline), findsNWidgets(2));
    expect(find.byIcon(Icons.chevron_right), findsNWidgets(2));
  });

  testWidgets(
      'tapping the unlocked vocab card navigates to the real DayPathScreen '
      '(TRACKER Sprint 3.4)', (tester) async {
    await pumpHub(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text(S.vocab));
    // DayPathScreen has no repeating animation with an empty (unseeded)
    // node list, so pumpAndSettle is safe here.
    await tester.pumpAndSettle();

    expect(find.byType(DayPathScreen), findsOneWidget);
  });

  testWidgets(
      'tapping the unlocked names card navigates to the real '
      'TasbihRingScreen (TRACKER Sprint 4.4)', (tester) async {
    await pumpHub(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text(S.namesOfAllah));
    // TasbihRingScreen's current-bead ring pulses forever, so a bounded
    // pump is used instead of pumpAndSettle (same reasoning as Day Path).
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(TasbihRingScreen), findsOneWidget);
  });

  testWidgets('tapping a locked card does not navigate', (tester) async {
    await pumpHub(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text(S.refrains));
    await tester.pumpAndSettle();

    // Still on the hub — the locked card ignored the tap.
    expect(find.byType(LearnHubScreen), findsOneWidget);
    expect(find.text(S.refrains), findsOneWidget);
  });

  testWidgets('unlocked segment shows real learned/total counts', (tester) async {
    await seedWords(5);
    final words = await db.select(db.words).get();
    await ReviewsRepository(db)
        .recordInitialLearning('w:${words[0].id}', InitialConfidence.okay);
    await ReviewsRepository(db)
        .recordInitialLearning('w:${words[1].id}', InitialConfidence.okay);

    await pumpHub(tester);
    await tester.pumpAndSettle();

    expect(find.text('২/৫'), findsOneWidget);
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
          home: const LearnHubScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(S.vocab), findsOneWidget);
  });
}
