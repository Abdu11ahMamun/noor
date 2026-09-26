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
import 'package:noor/features/journey/garden_screen.dart';
import 'package:noor/features/journey/journey_screen.dart';
import 'package:noor/features/journey/share_card_screen.dart';
import 'package:noor/features/tasbih/pocket_tasbih_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<void> pumpJourney(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const JourneyScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('fresh install: empty garden, zero stats, badge placeholder',
      (tester) async {
    await pumpJourney(tester);

    expect(find.text('০'), findsWidgets); // zero stats tiles
    expect(find.text(S.badgeSystemComingSoon), findsOneWidget);
    expect(find.text(S.gardenAllHealthy), findsOneWidget);
  });

  testWidgets('shows real learned/streak/garden counts', (tester) async {
    final wordId = await db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: 'ا',
            transliteration: 't',
            banglaMeaning: 'অর্থ',
            englishMeaning: 'meaning',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: 1,
            orderInDay: 1,
          ),
        );
    await ReviewsRepository(db)
        .recordInitialLearning('w:$wordId', InitialConfidence.okay);

    await pumpJourney(tester);

    expect(find.text('১'), findsWidgets); // learned words / garden count
  });

  testWidgets('tapping the garden strip navigates to GardenScreen',
      (tester) async {
    await pumpJourney(tester);

    await tester.tap(find.text(S.gardenTitle));
    await tester.pumpAndSettle();

    expect(find.byType(GardenScreen), findsOneWidget);
  });

  testWidgets(
      'tapping শেয়ার কার্ড তৈরি করি navigates to the real ShareCardScreen '
      '(TRACKER Sprint 5.3b — was the coming-soon placeholder before)',
      (tester) async {
    await pumpJourney(tester);

    await tester.tap(find.text(S.shareCard));
    await tester.pumpAndSettle();

    expect(find.byType(ShareCardScreen), findsOneWidget);
  });

  testWidgets(
      'tapping পকেট তসবীহ navigates to the real PocketTasbihScreen '
      '(TRACKER Sprint 7.1)', (tester) async {
    await pumpJourney(tester);

    await tester.tap(find.text(S.pocketTasbih));
    await tester.pumpAndSettle();

    expect(find.byType(PocketTasbihScreen), findsOneWidget);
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
          home: const JourneyScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
