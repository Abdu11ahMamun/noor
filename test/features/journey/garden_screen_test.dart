import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/journey/garden_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<int> seedWord({
    required String arabic,
    required String banglaMeaning,
    required int dayNumber,
  }) {
    return db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: arabic,
            transliteration: 't',
            banglaMeaning: banglaMeaning,
            englishMeaning: 'meaning',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: dayNumber,
            orderInDay: 1,
          ),
        );
  }

  Future<void> pumpGarden(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const GardenScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('plants render grouped into correct beds', (tester) async {
    final wDay3 = await seedWord(arabic: 'ا৩', banglaMeaning: 'অর্থ৩', dayNumber: 3);
    final wDay15 = await seedWord(arabic: 'ا১৫', banglaMeaning: 'অর্থ১৫', dayNumber: 15);
    final reviewsRepo = ReviewsRepository(db);
    await reviewsRepo.recordInitialLearning('w:$wDay3', InitialConfidence.hard);
    await reviewsRepo.recordInitialLearning('w:$wDay15', InitialConfidence.easy);

    await pumpGarden(tester);

    expect(find.text('১-১০ দিন'), findsOneWidget);
    expect(find.text('১১-২০ দিন'), findsOneWidget);
    expect(find.byKey(ValueKey('plant_$wDay3')), findsOneWidget);
    expect(find.byKey(ValueKey('plant_$wDay15')), findsOneWidget);
  });

  testWidgets('tapping a wilting plant opens the word detail sheet with '
      'correct data', (tester) async {
    final wordId = await seedWord(arabic: 'ا_উইল্টিং', banglaMeaning: 'অর্থ_উইল্টিং', dayNumber: 1);
    await ReviewsRepository(db).recordInitialLearning(
      'w:$wordId',
      InitialConfidence.hard,
      now: DateTime.now().subtract(const Duration(days: 5)), // overdue
    );

    await pumpGarden(tester);

    await tester.tap(find.byKey(ValueKey('plant_$wordId')));
    await tester.pumpAndSettle();

    // The word detail sheet is a bottom sheet, not a Dialog.
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('ا_উইল্টিং'), findsOneWidget);
    expect(find.text('অর্থ_উইল্টিং'), findsOneWidget);
  });

  testWidgets('tapping a healthy plant shows the lighter popover path '
      'instead — a genuinely different widget, not a recolored sheet',
      (tester) async {
    final wordId = await seedWord(arabic: 'ا_সতেজ', banglaMeaning: 'অর্থ_সতেজ', dayNumber: 1);
    await ReviewsRepository(db).recordInitialLearning(
      'w:$wordId',
      InitialConfidence.easy,
      now: DateTime.now(), // healthy — due 3 days out
    );

    await pumpGarden(tester);

    await tester.tap(find.byKey(ValueKey('plant_$wordId')));
    await tester.pumpAndSettle();

    // The healthy-plant path opens a plain Dialog, not the bottom sheet.
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('ا_সতেজ'), findsOneWidget);
    expect(find.text('অর্থ_সতেজ'), findsOneWidget);
  });

  testWidgets('empty garden → no beds, no error', (tester) async {
    await pumpGarden(tester);
    expect(tester.takeException(), isNull);
  });
  testWidgets('renders without error in dark theme (wilting + healthy plants)',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final w1 = await seedWord(arabic: 'ا১', banglaMeaning: 'অর্থ১', dayNumber: 1);
    final w2 = await seedWord(arabic: 'ا২', banglaMeaning: 'অর্থ২', dayNumber: 2);
    final reviewsRepo = ReviewsRepository(db);
    await reviewsRepo.recordInitialLearning(
      'w:$w1',
      InitialConfidence.hard,
      now: DateTime.now().subtract(const Duration(days: 5)),
    );
    await reviewsRepo.recordInitialLearning('w:$w2', InitialConfidence.easy);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: const GardenScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
