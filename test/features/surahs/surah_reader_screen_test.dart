import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/surahs_repository.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/utils/bn_digits.dart';
import 'package:noor/features/surahs/surah_reader_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<int> seedWord(String arabic) {
    return db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: arabic,
            transliteration: 't',
            banglaMeaning: 'অর্থ',
            englishMeaning: 'meaning',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: 1,
            orderInDay: 1,
          ),
        );
  }

  Future<void> seedSurahWord({
    required int surahId,
    required int ayahNo,
    required int wordPosition,
    required String banglaGloss,
    int? linkedWordId,
  }) {
    return db.into(db.surahWords).insert(
          SurahWordsCompanion.insert(
            surahId: surahId,
            ayahNo: ayahNo,
            wordPosition: wordPosition,
            arabic: 'ك$ayahNo$wordPosition',
            transliteration: 'k$ayahNo$wordPosition',
            banglaGloss: banglaGloss,
            linkedWordId: linkedWordId == null
                ? const Value.absent()
                : Value(linkedWordId),
          ),
        );
  }

  /// Al-Ikhlas: 4 ayat, 11 total words across ayahs of varying length
  /// (3/2/4/2) — proves per-ayah word counts are correct, not just a
  /// flat total. 3 linked words are marked known.
  Future<int> seedAlIkhlas() async {
    final surahId = await db.into(db.surahs).insert(
          SurahsCompanion.insert(
            surahNo: 112,
            nameAr: 'الإخلاص',
            nameBn: 'আল-ইখলাস',
            nameMeaningBn: 'একনিষ্ঠতা',
            ayatCount: 4,
            revelation: 'মাক্কী',
            contextNoteBn: 'নোট',
          ),
        );

    final wKnown1 = await seedWord('ا১');
    final wKnown2 = await seedWord('ا২');
    final wKnown3 = await seedWord('ا৩');
    final wUnknown1 = await seedWord('ب১');

    // Ayah 1 — 3 words.
    await seedSurahWord(
        surahId: surahId, ayahNo: 1, wordPosition: 1, banglaGloss: 'g1a',
        linkedWordId: wKnown1);
    await seedSurahWord(
        surahId: surahId, ayahNo: 1, wordPosition: 2, banglaGloss: 'g1b');
    await seedSurahWord(
        surahId: surahId, ayahNo: 1, wordPosition: 3, banglaGloss: 'g1c');

    // Ayah 2 — 2 words.
    await seedSurahWord(
        surahId: surahId, ayahNo: 2, wordPosition: 1, banglaGloss: 'g2a',
        linkedWordId: wKnown2);
    await seedSurahWord(
        surahId: surahId, ayahNo: 2, wordPosition: 2, banglaGloss: 'g2b',
        linkedWordId: wUnknown1);

    // Ayah 3 — 4 words.
    await seedSurahWord(
        surahId: surahId, ayahNo: 3, wordPosition: 1, banglaGloss: 'g3a');
    await seedSurahWord(
        surahId: surahId, ayahNo: 3, wordPosition: 2, banglaGloss: 'g3b');
    await seedSurahWord(
        surahId: surahId, ayahNo: 3, wordPosition: 3, banglaGloss: 'g3c',
        linkedWordId: wKnown3);
    await seedSurahWord(
        surahId: surahId, ayahNo: 3, wordPosition: 4, banglaGloss: 'g3d');

    // Ayah 4 — 2 words.
    await seedSurahWord(
        surahId: surahId, ayahNo: 4, wordPosition: 1, banglaGloss: 'g4a');
    await seedSurahWord(
        surahId: surahId, ayahNo: 4, wordPosition: 2, banglaGloss: 'g4b');

    await db.into(db.ayahTranslations).insert(
          AyahTranslationsCompanion.insert(
            surahId: surahId,
            ayahNo: 1,
            banglaText: 'বলুন, তিনিই আল্লাহ, এক।',
          ),
        );

    // wKnown1, wKnown2, wKnown3 known; wUnknown1 deliberately left unlearned.
    final reviewsRepo = ReviewsRepository(db);
    for (final id in [wKnown1, wKnown2, wKnown3]) {
      await reviewsRepo.recordInitialLearning('w:$id', InitialConfidence.okay);
    }

    return surahId;
  }

  Future<void> pumpReader(WidgetTester tester, int surahId) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: SurahReaderScreen(surahId: surahId),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
      'renders all ayahs with correct word counts per ayah (3/2/4/2)',
      (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final surahId = await seedAlIkhlas();
    await pumpReader(tester, surahId);

    for (final label in ['আয়াত ১', 'আয়াত ২', 'আয়াত ৩', 'আয়াত ৪']) {
      expect(find.text(label), findsOneWidget);
    }

    const glossesByAyah = [
      ['g1a', 'g1b', 'g1c'],
      ['g2a', 'g2b'],
      ['g3a', 'g3b', 'g3c', 'g3d'],
      ['g4a', 'g4b'],
    ];
    for (final glosses in glossesByAyah) {
      for (final gloss in glosses) {
        expect(find.text(gloss), findsOneWidget);
      }
    }

    expect(find.text('বলুন, তিনিই আল্লাহ, এক।'), findsOneWidget);
  });

  testWidgets(
      "completion card's percentage matches getSurahKnownPercent's real "
      'computed value', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final surahId = await seedAlIkhlas();
    final expectedPercent =
        await SurahsRepository(db).getSurahKnownPercent(surahId);
    // 3 known / 4 linked = 75% — sanity-check the fixture before trusting
    // the widget assertion below to mean anything.
    expect(expectedPercent, 75.0);

    await pumpReader(tester, surahId);

    expect(find.text('${toBn(expectedPercent.round())}%'), findsOneWidget);
    expect(find.text('শব্দ আপনি আগে থেকেই জানতেন'), findsOneWidget);
  });

  testWidgets('sticky bar updates when পরের আয়াত is tapped', (tester) async {
    // Deliberately NOT resized — keep the viewport small enough that not
    // every ayah fits on screen, so advancing is a real scroll, not a
    // no-op.
    final surahId = await seedAlIkhlas();
    await pumpReader(tester, surahId);

    expect(find.text('আয়াত ১/৪'), findsOneWidget);

    await tester.tap(find.text('পরের আয়াত →'));
    await tester.pumpAndSettle();

    expect(find.text('আয়াত ২/৪'), findsOneWidget);
  });

  testWidgets("পরের আয়াত is disabled on the surah's last ayah",
      (tester) async {
    final surahId = await seedAlIkhlas();
    await pumpReader(tester, surahId);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('পরের আয়াত →'));
      await tester.pumpAndSettle();
    }
    expect(find.text('আয়াত ৪/৪'), findsOneWidget);

    final button = tester.widget<TextButton>(find.widgetWithText(TextButton, 'পরের আয়াত →'));
    expect(button.onPressed, isNull);
  });

  testWidgets(
      'tapping a linked word-cell opens the Word Detail sheet with that '
      "word's data", (tester) async {
    final surahId = await seedAlIkhlas();
    await pumpReader(tester, surahId);

    // 'g1a' is linked to wKnown1, seeded with arabic 'ا১'.
    await tester.tap(find.text('g1a'));
    await tester.pumpAndSettle();

    expect(find.text('ا১'), findsOneWidget);
  });

  testWidgets('tapping an unlinked word-cell does nothing (no sheet, no '
      'error)', (tester) async {
    final surahId = await seedAlIkhlas();
    await pumpReader(tester, surahId);

    // 'g1b' has no linkedWordId.
    await tester.tap(find.text('g1b'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // None of the seeded vocab words' Arabic forms should have appeared —
    // proves no sheet opened.
    expect(find.text('ا১'), findsNothing);
    expect(find.text('ا২'), findsNothing);
    expect(find.text('ا৩'), findsNothing);
  });
  testWidgets('renders without error in dark theme', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final surahId = await seedAlIkhlas();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: SurahReaderScreen(surahId: surahId),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
