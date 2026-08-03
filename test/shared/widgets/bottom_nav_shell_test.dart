import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/theme/app_colors.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/games/games_hub_screen.dart';
import 'package:noor/features/home/home_screen.dart';
import 'package:noor/features/learn/learn_hub_screen.dart';
import 'package:noor/shared/widgets/bottom_nav_shell.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<void> pumpShell(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const BottomNavShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Color? iconColorFor(WidgetTester tester, String label) {
    final iconFinder = find.descendant(
      of: find.ancestor(
        of: find.text(label),
        matching: find.byType(Column),
      ).first,
      matching: find.byType(Icon),
    );
    return tester.widget<Icon>(iconFinder).color;
  }

  testWidgets('all 4 tab labels render, home is embedded and active by '
      'default', (tester) async {
    await pumpShell(tester);

    expect(find.text(S.navHome), findsOneWidget);
    expect(find.text(S.navLearn), findsOneWidget);
    expect(find.text(S.navGames), findsOneWidget);
    expect(find.text(S.navJourney), findsOneWidget);

    // HomeScreen's own content is embedded (not routed to separately).
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.textContaining('আসসালামু আলাইকুম'), findsOneWidget);

    expect(iconColorFor(tester, S.navHome), AppColors.teal);
    expect(iconColorFor(tester, S.navLearn),
        AppColors.inkSoft.withValues(alpha: 0.55));
  });

  testWidgets('tapping a tab switches the active indicator, no navigation '
      'push occurs', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.text(S.navLearn));
    await tester.pumpAndSettle();

    expect(iconColorFor(tester, S.navLearn), AppColors.teal,
        reason: 'শেখা should now be active');
    expect(iconColorFor(tester, S.navHome),
        AppColors.inkSoft.withValues(alpha: 0.55),
        reason: 'হোম should no longer be active');

    // Still on the same BottomNavShell — no route was pushed. শেখা now
    // embeds the real Learn Hub screen (TRACKER Sprint 4.1), not the
    // ComingSoonPlaceholder — so this asserts its content is present
    // instead of the old "coming soon" text.
    expect(find.byType(BottomNavShell), findsOneWidget);
    expect(find.byType(LearnHubScreen), findsOneWidget);
    expect(find.text(S.vocab), findsOneWidget);
  });

  testWidgets(
      'খেলা tab embeds the real GamesHubScreen (TRACKER Sprint 6.1 — was '
      'the last ComingSoonPlaceholder tab)', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.text(S.navGames));
    await tester.pumpAndSettle();

    expect(find.byType(GamesHubScreen), findsOneWidget);
    expect(find.text(S.scramble), findsOneWidget);
  });

  testWidgets('renders without error in dark theme', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: const BottomNavShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(iconColorFor(tester, S.navHome), AppColors.darkTeal);
  });
}
