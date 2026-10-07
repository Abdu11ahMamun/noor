import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/theme/app_colors.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/utils/bn_digits.dart';
import 'package:noor/features/refrains/refrain_detail_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<int> seedGroup() {
    return db.into(db.refrainGroups).insert(
          RefrainGroupsCompanion.insert(
            titleBn: 'গ্রুপ ১',
            icon: 'sparkles',
            sort: 1,
          ),
        );
  }

  Future<int> seedRefrain({
    required int groupId,
    String arabic = 'عربي',
    String verificationStatus = 'verified',
    String? teachingNoteBn,
  }) {
    return db.into(db.refrains).insert(
          RefrainsCompanion.insert(
            groupId: groupId,
            arabic: arabic,
            transliteration: 'transliteration text',
            bangla: 'বাংলা অর্থ',
            english: 'english meaning',
            occurrenceCount: 42,
            refSurah: 2,
            refAyah: 255,
            teachingNoteBn: Value(teachingNoteBn),
            verificationStatus: Value(verificationStatus),
          ),
        );
  }

  Future<int> seedWord(String arabic, String banglaMeaning) {
    return db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: arabic,
            transliteration: 't',
            banglaMeaning: banglaMeaning,
            englishMeaning: 'meaning',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: 1,
            orderInDay: 1,
          ),
        );
  }

  Future<void> pumpDetail(WidgetTester tester, int refrainId) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: RefrainDetailScreen(refrainId: refrainId),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders a refrain\'s full content correctly', (tester) async {
    final groupId = await seedGroup();
    final refrainId = await seedRefrain(
      groupId: groupId,
      teachingNoteBn: 'শিক্ষামূলক নোট',
    );

    await pumpDetail(tester, refrainId);

    expect(find.text('عربي'), findsOneWidget);
    expect(find.text('transliteration text'), findsOneWidget);
    expect(find.text('বাংলা অর্থ'), findsOneWidget);
    expect(find.text('english meaning'), findsOneWidget);
    expect(find.textContaining('${toBn(42)} বার'), findsOneWidget);
    expect(find.textContaining('সূরা ${toBn(2)}, আয়াত ${toBn(255)}'),
        findsOneWidget);
    expect(find.text('শিক্ষামূলক নোট'), findsOneWidget);
  });

  testWidgets(
      'pending-verification refrain shows the caption instead of a bare '
      'number', (tester) async {
    final groupId = await seedGroup();
    final refrainId =
        await seedRefrain(groupId: groupId, verificationStatus: 'pending');

    await pumpDetail(tester, refrainId);

    expect(find.textContaining(S.verificationPending), findsOneWidget);
    expect(find.textContaining('${toBn(42)} বার'), findsNothing);
  });

  testWidgets(
      'word-bridge chips reflect actual learned status, not just presence',
      (tester) async {
    final groupId = await seedGroup();
    final learnedWordId = await seedWord('هُوَ', 'সে');
    await seedWord('اللَّه', 'আল্লাহ'); // deliberately left unlearned
    final refrainId = await seedRefrain(
      groupId: groupId,
      arabic: 'لَا إِلَٰهَ إِلَّا هُوَ اللَّه',
    );
    await ReviewsRepository(db)
        .recordInitialLearning('w:$learnedWordId', InitialConfidence.okay);

    await pumpDetail(tester, refrainId);

    expect(find.text('আপনি ইতিমধ্যে এই শব্দগুলো জানেন'), findsOneWidget);

    final learnedChipText = tester.widget<Text>(find.text('সে'));
    final unlearnedChipText = tester.widget<Text>(find.text('আল্লাহ'));

    // The distinction must be real, not just "both chips render": the
    // learned chip is sage-colored, the unlearned one is not.
    expect(learnedChipText.style?.color, AppColors.sage);
    expect(unlearnedChipText.style?.color, isNot(AppColors.sage));

    final learnedContainer = tester.widget<Container>(
      find.ancestor(of: find.text('সে'), matching: find.byType(Container)).first,
    );
    final unlearnedContainer = tester.widget<Container>(
      find
          .ancestor(of: find.text('আল্লাহ'), matching: find.byType(Container))
          .first,
    );
    final learnedDecoration = learnedContainer.decoration as BoxDecoration;
    final unlearnedDecoration = unlearnedContainer.decoration as BoxDecoration;
    expect(learnedDecoration.border, isNotNull);
    expect(unlearnedDecoration.border, isNull);
  });

  testWidgets(
      'prev/next navigation moves between refrains and disables at '
      'boundaries', (tester) async {
    final groupId = await seedGroup();
    await seedRefrain(groupId: groupId, arabic: 'اول');
    final r2 = await seedRefrain(groupId: groupId, arabic: 'دوم');
    await seedRefrain(groupId: groupId, arabic: 'سوم');

    await pumpDetail(tester, r2);

    // Middle refrain: both prev and next enabled.
    expect(find.text('اول'), findsNothing);
    expect(find.text('دوم'), findsOneWidget);

    final prevButton = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_left),
    );
    final nextButton = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_right),
    );
    expect(prevButton.onPressed, isNotNull);
    expect(nextButton.onPressed, isNotNull);

    await tester.tap(find.widgetWithIcon(IconButton, Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('سوم'), findsOneWidget);

    // Now at the last refrain — next must be disabled.
    final nextAtEnd = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_right),
    );
    expect(nextAtEnd.onPressed, isNull);

    await tester.tap(find.widgetWithIcon(IconButton, Icons.chevron_left));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithIcon(IconButton, Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('اول'), findsOneWidget);

    // Now at the first refrain — prev must be disabled.
    final prevAtStart = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_left),
    );
    expect(prevAtStart.onPressed, isNull);
  });

  testWidgets('renders without error in dark theme', (tester) async {
    final groupId = await seedGroup();
    final refrainId = await seedRefrain(groupId: groupId);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: RefrainDetailScreen(refrainId: refrainId),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
