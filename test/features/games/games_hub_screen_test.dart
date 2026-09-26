import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/router/app_router.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/games/daily_challenge_screen.dart';
import 'package:noor/features/games/games_hub_screen.dart';
import 'package:noor/features/games/memory_match_screen.dart';
import 'package:noor/features/games/scramble_screen.dart';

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
          home: const GamesHubScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('all 3 game cards render', (tester) async {
    await pumpHub(tester);

    expect(find.text(S.scramble), findsOneWidget);
    expect(find.text(S.memoryMatch), findsOneWidget);
    expect(find.text(S.dailyChallenge), findsOneWidget);
  });

  testWidgets('tapping শব্দ সাজাই navigates to ScrambleScreen', (tester) async {
    await pumpHub(tester);

    await tester.tap(find.text(S.scramble));
    await tester.pumpAndSettle();

    expect(find.byType(ScrambleScreen), findsOneWidget);
  });

  testWidgets('tapping জোড়া মেলাই navigates to MemoryMatchScreen',
      (tester) async {
    await pumpHub(tester);

    await tester.tap(find.text(S.memoryMatch));
    await tester.pumpAndSettle();

    expect(find.byType(MemoryMatchScreen), findsOneWidget);
  });

  testWidgets('tapping আজকের ধাঁধা navigates to DailyChallengeScreen',
      (tester) async {
    await pumpHub(tester);

    await tester.tap(find.text(S.dailyChallenge));
    await tester.pumpAndSettle();

    expect(find.byType(DailyChallengeScreen), findsOneWidget);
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
          home: const GamesHubScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
