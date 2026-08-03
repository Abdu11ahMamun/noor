import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/journey/share_card_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<void> pumpShareCard(
    WidgetTester tester, {
    Future<void> Function(Uint8List)? shareOverride,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: ShareCardScreen(shareOverride: shareOverride),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<int> seedWord({int dayNumber = 1}) {
    return db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: 'ا',
            transliteration: 't',
            banglaMeaning: 'অর্থ',
            englishMeaning: 'meaning',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: dayNumber,
            orderInDay: 1,
          ),
        );
  }

  testWidgets('0 words learned → only the coverage template is offered',
      (tester) async {
    await pumpShareCard(tester);

    expect(find.byIcon(Icons.pie_chart), findsOneWidget);
    expect(find.byIcon(Icons.emoji_events), findsNothing);
    expect(find.byIcon(Icons.auto_awesome), findsNothing);
  });

  testWidgets('totalWordsLearned > 0 → milestone template appears',
      (tester) async {
    final wordId = await seedWord();
    await ReviewsRepository(db)
        .recordInitialLearning('w:$wordId', InitialConfidence.okay);

    await pumpShareCard(tester);

    expect(find.byIcon(Icons.emoji_events), findsOneWidget);
  });

  testWidgets('day 7 complete → fatiha template appears', (tester) async {
    // Days 1-7, one word each, all attempted → day 7 complete.
    for (var day = 1; day <= 7; day++) {
      final wordId = await seedWord(dayNumber: day);
      await ReviewsRepository(db)
          .recordInitialLearning('w:$wordId', InitialConfidence.hard);
    }

    await pumpShareCard(tester);

    expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
  });

  testWidgets('day 7 NOT complete → fatiha template does not appear',
      (tester) async {
    // Day 1 seeded but never attempted → day 7 can't be complete.
    await seedWord(dayNumber: 1);

    await pumpShareCard(tester);

    expect(find.byIcon(Icons.auto_awesome), findsNothing);
  });

  testWidgets(
      'tapping শেয়ার করি triggers the capture-and-share flow with real '
      'PNG bytes', (tester) async {
    Uint8List? captured;
    await pumpShareCard(
      tester,
      shareOverride: (bytes) async {
        captured = bytes;
      },
    );

    // RenderRepaintBoundary.toImage() does real (non-fake-clock) async
    // image encoding, which flutter_test's normal pump loop can't drive —
    // runAsync plus a real delay is required for it to actually complete
    // in a test (pumpAndSettle alone isn't enough for this kind of
    // genuinely-async, not-frame-scheduling work).
    await tester.runAsync(() async {
      await tester.tap(find.text(S.shareCta));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await tester.pump();
    });

    expect(captured, isNotNull);
    expect(captured, isNotEmpty);
    // PNG magic bytes.
    expect(captured![0], 0x89);
    expect(captured![1], 0x50);
  });

  testWidgets('renders without error in dark theme', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: const ShareCardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
