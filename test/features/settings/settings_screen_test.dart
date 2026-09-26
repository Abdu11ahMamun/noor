import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/settings_repository.dart';
import 'package:noor/core/router/app_router.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/about/about_screen.dart';
import 'package:noor/features/settings/settings_provider.dart';
import 'package:noor/features/settings/settings_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<void> pumpScreen(WidgetTester tester) async {
    // This screen is intentionally long (4 sections, generous spacing) —
    // the default test viewport is too short to build every ListView
    // child as an element, so off-screen ones would fail `find` calls.
    // Same fix as the earlier grid-overflow issues (badges/memory match).
    tester.view.physicalSize = const Size(800, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  ProviderContainer containerOf(WidgetTester tester) {
    final element = tester.element(find.byType(SettingsScreen));
    return ProviderScope.containerOf(element);
  }

  testWidgets('renders all 4 sections with correct default control state',
      (tester) async {
    await pumpScreen(tester);

    expect(find.text(S.sectionLearningTime), findsOneWidget);
    expect(find.text(S.sectionDisplay), findsOneWidget);
    expect(find.text(S.sectionAudio), findsOneWidget);
    expect(find.text(S.sectionLanguage), findsOneWidget);

    // শেখার সময় — all 3 anchor cards present.
    expect(find.text(S.afterFajr), findsOneWidget);
    expect(find.text(S.afterIsha), findsOneWidget);
    expect(find.text(S.ownChoice), findsOneWidget);

    // থিম defaults to system.
    final segmented = tester.widget<SegmentedButton<String>>(
      find.byType(SegmentedButton<String>).first,
    );
    expect(segmented.selected, {'system'});

    // অটোপ্লে defaults to on, with the honest "coming soon" caption.
    final switchTile =
        tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(switchTile.value, isTrue);
    expect(find.text(S.audioComingSoonCaption), findsOneWidget);

    // ভাষা: the English-support caption is always visible, regardless of
    // which is selected — it's genuinely true either way right now.
    expect(find.text(S.languageEnglishComingSoon), findsOneWidget);
  });

  testWidgets('tapping an anchor card updates and persists notif_anchor',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text(S.afterIsha));
    await tester.pumpAndSettle();

    final container = containerOf(tester);
    expect(container.read(settingsProvider).notifAnchor, 'isha');
    expect(await SettingsRepository(db).getSetting('notif_anchor'), 'isha');
  });

  testWidgets('changing theme updates the provider and persists',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text(S.themeDark));
    await tester.pumpAndSettle();

    final container = containerOf(tester);
    expect(container.read(settingsProvider).themeMode, 'dark');
    expect(await SettingsRepository(db).getSetting('theme_mode'), 'dark');
  });

  testWidgets(
      'font-scale changes are reflected in the preview text\'s actual '
      'RENDERED size, not just the stored value', (tester) async {
    await pumpScreen(tester);
    final notifier = containerOf(tester).read(settingsProvider.notifier);

    await notifier.setFontScale(0.85);
    await tester.pumpAndSettle();
    final small =
        tester.getSize(find.byKey(const ValueKey('font_size_preview')));

    await notifier.setFontScale(1.3);
    await tester.pumpAndSettle();
    final large =
        tester.getSize(find.byKey(const ValueKey('font_size_preview')));

    expect(large.height, greaterThan(small.height));
    expect(large.width, greaterThan(small.width));
    expect(await SettingsRepository(db).getSetting('font_scale'), '1.3');
  });

  testWidgets('toggling অটোপ্লে updates the provider and persists',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    final container = containerOf(tester);
    expect(container.read(settingsProvider).audioAutoplay, isFalse);
    expect(await SettingsRepository(db).getSetting('audio_autoplay'), 'false');
  });

  testWidgets(
      'selecting English saves the preference but the coming-soon '
      'caption still shows (it genuinely changes no UI text yet)',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text(S.languageEnglish));
    await tester.pumpAndSettle();

    final container = containerOf(tester);
    expect(container.read(settingsProvider).language, 'en');
    expect(await SettingsRepository(db).getSetting('language'), 'en');
    // Still in Bengali — selecting 'en' didn't translate anything.
    expect(find.text(S.sectionLanguage), findsOneWidget);
    expect(find.text(S.languageEnglishComingSoon), findsOneWidget);
  });

  testWidgets('tapping সম্পর্কে ও উৎস navigates to the real AboutScreen',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text(S.about));
    await tester.pumpAndSettle();

    expect(find.byType(AboutScreen), findsOneWidget);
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
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
