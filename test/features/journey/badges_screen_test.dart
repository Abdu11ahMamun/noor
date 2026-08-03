import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/badges/badge_definitions.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/repositories/badges_repository.dart';
import 'package:noor/core/theme/app_colors.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/journey/badges_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<void> pumpBadges(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const BadgesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders all badges from allBadges', (tester) async {
    await pumpBadges(tester);

    for (final badge in allBadges) {
      expect(find.text(badge.titleBn), findsOneWidget);
    }
  });

  testWidgets(
      'earned vs unearned badges have a real visual style difference — '
      'gold ring + full opacity + no lock vs. dimmed + lock icon',
      (tester) async {
    await BadgesRepository(db).awardBadge('first_sprout');
    await pumpBadges(tester);

    final earnedDef = allBadges.firstWhere((b) => b.id == 'first_sprout');
    final unearnedDef = allBadges.firstWhere((b) => b.id == 'words_25');

    final earnedOpacity = tester.widget<Opacity>(
      find.descendant(
        of: find.ancestor(
          of: find.text(earnedDef.titleBn),
          matching: find.byType(Column),
        ),
        matching: find.byType(Opacity),
      ),
    );
    final unearnedOpacity = tester.widget<Opacity>(
      find.descendant(
        of: find.ancestor(
          of: find.text(unearnedDef.titleBn),
          matching: find.byType(Column),
        ),
        matching: find.byType(Opacity),
      ),
    );

    expect(earnedOpacity.opacity, 1.0);
    expect(unearnedOpacity.opacity, lessThan(1.0));
    expect(earnedOpacity.opacity, isNot(unearnedOpacity.opacity));

    final earnedContainer = earnedOpacity.child! as Container;
    final unearnedContainer = unearnedOpacity.child! as Container;
    final earnedBorder =
        (earnedContainer.decoration! as BoxDecoration).border! as Border;
    final unearnedBorder =
        (unearnedContainer.decoration! as BoxDecoration).border! as Border;

    expect(earnedBorder.top.color, AppColors.gold);
    expect(earnedBorder.top.color, isNot(unearnedBorder.top.color));

    // Lock icon appears only on the unearned tile.
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text(unearnedDef.titleBn),
          matching: find.byType(Column),
        ),
        matching: find.byIcon(Icons.lock),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text(earnedDef.titleBn),
          matching: find.byType(Column),
        ),
        matching: find.byIcon(Icons.lock),
      ),
      findsNothing,
    );
  });

  testWidgets('renders without error in dark theme', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: const BadgesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
