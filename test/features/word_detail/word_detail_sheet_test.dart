import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/word_detail/word_detail_sheet.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<int> seedWord({
    String root = 'ر ب ب',
    String? occurrenceNote,
    String verificationStatus = 'verified',
  }) {
    return db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: 'رَبّ',
            transliteration: 'Rabb',
            banglaMeaning: 'প্রতিপালক',
            englishMeaning: 'Lord',
            root: Value(root),
            wordType: 'বিশেষ্য',
            occurrenceCount: 971,
            occurrenceNote: occurrenceNote == null
                ? const Value.absent()
                : Value(occurrenceNote),
            dayNumber: 6,
            orderInDay: 2,
            verificationStatus: Value(verificationStatus),
          ),
        );
  }

  Future<void> pumpAndOpen(WidgetTester tester, int wordId) async {
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          navigatorKey: navKey,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showWordDetailSheet(context, wordId),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('known word: shows meaning, root pill, occurrence, healthy '
      'garden status', (tester) async {
    final wordId = await seedWord();
    await ReviewsRepository(db)
        .recordInitialLearning('w:$wordId', InitialConfidence.easy);

    await pumpAndOpen(tester, wordId);

    expect(find.text('رَبّ'), findsOneWidget);
    expect(find.text('Rabb'), findsOneWidget);
    expect(find.text('প্রতিপালক'), findsOneWidget);
    expect(find.text('Lord'), findsOneWidget);
    expect(find.text('ر ب ب'), findsOneWidget);
    expect(find.text('৯৭১ বার কুরআনে এসেছে'), findsOneWidget);
    expect(find.text(S.gardenHealthy), findsOneWidget);
    expect(find.text('${S.whereLearned}: দিন ৬'), findsOneWidget);
  });

  testWidgets('pending-verification word shows the caption instead of a '
      'bare number claim', (tester) async {
    final wordId = await seedWord(verificationStatus: 'pending');
    await pumpAndOpen(tester, wordId);

    expect(find.text(S.verificationPending), findsOneWidget);
  });

  testWidgets('occurrenceNote shown when present', (tester) async {
    final wordId = await seedWord(occurrenceNote: '১৫ (পূর্ণ রূপ)');
    await pumpAndOpen(tester, wordId);

    expect(find.text('১৫ (পূর্ণ রূপ)'), findsOneWidget);
  });

  testWidgets('never-attempted word: 4th garden state, no bucket claim',
      (tester) async {
    final wordId = await seedWord();
    await pumpAndOpen(tester, wordId);

    expect(find.text(S.gardenNotYetLearned), findsOneWidget);
    expect(find.text(S.gardenHealthy), findsNothing);
    expect(find.text(S.gardenFading), findsNothing);
    expect(find.text(S.gardenWilting), findsNothing);
  });

  testWidgets('no root → no pill rendered', (tester) async {
    final wordId = await seedWord(root: 'none');
    await pumpAndOpen(tester, wordId);

    expect(find.text('none'), findsNothing);
  });
}
