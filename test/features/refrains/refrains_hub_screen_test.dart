import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/router/app_router.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/refrains/refrain_detail_screen.dart';
import 'package:noor/features/refrains/refrains_hub_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<int> seedGroup(String titleBn, String icon, int sort) {
    return db.into(db.refrainGroups).insert(
          RefrainGroupsCompanion.insert(titleBn: titleBn, icon: icon, sort: sort),
        );
  }

  Future<int> seedRefrain(int groupId, String arabic) {
    return db.into(db.refrains).insert(
          RefrainsCompanion.insert(
            groupId: groupId,
            arabic: arabic,
            transliteration: 'arabi',
            bangla: 'বাংলা',
            english: 'english',
            occurrenceCount: 1,
            refSurah: 1,
            refAyah: 1,
          ),
        );
  }

  Future<void> seedAllGroups() async {
    const icons = [
      'sparkles', 'globe', 'eye', 'flame', 'megaphone', 'users', 'scroll',
      'moon-star',
    ];
    for (var i = 0; i < 8; i++) {
      final groupId = await seedGroup('গ্রুপ ${i + 1}', icons[i], i + 1);
      await seedRefrain(groupId, 'عربي$i');
    }
  }

  Future<void> pumpHub(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const RefrainsHubScreen(),
        ),
      ),
    );
  }

  testWidgets('renders 8 cards with real seeded titles', (tester) async {
    // A 4x2 grid needs a taller viewport than the test default (800x600)
    // to lay out every card without scrolling.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await seedAllGroups();
    await pumpHub(tester);
    await tester.pumpAndSettle();

    for (var i = 1; i <= 8; i++) {
      expect(find.text('গ্রুপ $i'), findsOneWidget);
    }
    expect(find.text('০/১ শেখা'), findsNWidgets(8));
  });

  testWidgets('tapping a group card navigates to RefrainDetailScreen for '
      "that group's first refrain", (tester) async {
    final g1 = await seedGroup('গ্রুপ ১', 'sparkles', 1);
    final r1 = await seedRefrain(g1, 'عربي১');
    await seedRefrain(g1, 'عربي২');

    await pumpHub(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('গ্রুপ ১'));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<RefrainDetailScreen>(find.byType(RefrainDetailScreen))
          .refrainId,
      r1,
    );
  });

  testWidgets('empty DB → empty grid, not an error', (tester) async {
    await pumpHub(tester);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders without error in dark theme', (tester) async {
    await seedAllGroups();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const RefrainsHubScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
