import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/router/app_router.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/utils/bn_digits.dart';
import 'package:noor/features/surahs/surah_list_screen.dart';
import 'package:noor/features/surahs/surah_reader_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<int> seedSurah(String nameBn, int surahNo, {int ayatCount = 10}) {
    return db.into(db.surahs).insert(
          SurahsCompanion.insert(
            surahNo: surahNo,
            nameAr: 'عربي$surahNo',
            nameBn: nameBn,
            nameMeaningBn: 'অর্থ',
            ayatCount: ayatCount,
            revelation: surahNo.isEven ? 'মাদানী' : 'মাক্কী',
            contextNoteBn: 'নোট',
          ),
        );
  }

  Future<void> pumpList(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const SurahListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('5 seeded surahs render with correct names/counts',
      (tester) async {
    // 5 rows need a taller viewport than the test default (800x600) to
    // lay out without scrolling.
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (var i = 1; i <= 5; i++) {
      await seedSurah('সূরা $i', i, ayatCount: i * 4);
    }

    await pumpList(tester);

    for (var i = 1; i <= 5; i++) {
      expect(find.text('সূরা $i'), findsOneWidget);
      expect(find.text('عربي$i'), findsOneWidget);
      expect(find.text('${toBn(i * 4)} আয়াত'), findsOneWidget);
    }
  });

  testWidgets('tapping a row navigates to SurahReaderScreen with the '
      "correct surah's id", (tester) async {
    await seedSurah('সূরা এক', 1);
    final secondId = await seedSurah('সূরা দুই', 2);

    await pumpList(tester);

    await tester.tap(find.text('সূরা দুই'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<SurahReaderScreen>(find.byType(SurahReaderScreen)).surahId,
      secondId,
    );
  });

  testWidgets('empty DB → empty list, not an error', (tester) async {
    await pumpList(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders without error in dark theme', (tester) async {
    await seedSurah('সূরা এক', 1);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const SurahListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
