import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/database/app_database.dart';
import 'core/database/database_provider.dart';
import 'core/database/seeds/seed_ayah_translations.dart';
import 'core/database/seeds/seed_ayahs.dart';
import 'core/database/seeds/seed_names99.dart';
import 'core/database/seeds/seed_refrain_groups.dart';
import 'core/database/seeds/seed_refrains.dart';
import 'core/database/seeds/seed_surah_words.dart';
import 'core/database/seeds/seed_surahs.dart';
import 'core/database/seeds/seed_words.dart';
import 'core/database/seeds/seed_words_phase2.dart';
import 'core/l10n/strings_bn.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();
  final existingWords = await database.select(database.words).get();
  if (existingWords.isEmpty) {
    // Order matters: words must be inserted before surah_words (whose
    // linkedWordId assumes word ids 1–250 already exist) and before
    // ayahs (wordId is a real foreign key); refrain_groups before
    // refrains (groupId); surahs before surah_words (surahId).
    await database.batch((batch) {
      batch.insertAll(database.words, [
        ...seedWordsPhase1,
        ...seedWordsPhase2,
      ]);
      batch.insertAll(database.refrainGroups, seedRefrainGroups);
      batch.insertAll(database.surahs, seedSurahs);
      batch.insertAll(database.refrains, seedRefrains);
      batch.insertAll(database.surahWords, seedSurahWords);
      batch.insertAll(database.ayahTranslations, seedAyahTranslations);
      batch.insertAll(database.exampleAyahs, seedAyahs);
      batch.insertAll(database.names99, seedNames99);
    });
  }

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: const NoorApp(),
    ),
  );
}

ThemeMode _themeModeFromSetting(String value) {
  switch (value) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}

class NoorApp extends ConsumerWidget {
  const NoorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // watch, not read — the Settings screen has no separate save button
    // (TRACKER Sprint 7.2), so theme/font-scale changes must reach the
    // running MaterialApp live, the moment the user taps a control.
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: S.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeModeFromSetting(settings.themeMode),
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (context, child) => AppTextScaleWrapper(
        fontScale: settings.fontScale,
        child: child!,
      ),
    );
  }
}

/// Applies [fontScale] on top of whatever ambient text scale already
/// exists (e.g. an OS accessibility setting) — MediaQuery's textScaler is
/// the Flutter-native mechanism for this, rather than threading a scale
/// factor through every individual TextStyle in the app. Kept as its own
/// public, testable widget (used by MaterialApp.builder above) rather
/// than inlined, so its actual effect on rendered text size can be
/// measured directly in a test without booting the whole app/splash flow.
class AppTextScaleWrapper extends StatelessWidget {
  const AppTextScaleWrapper({
    super.key,
    required this.fontScale,
    required this.child,
  });

  final double fontScale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final effectiveScale = mediaQuery.textScaler.scale(1.0) * fontScale;
    return MediaQuery(
      data: mediaQuery.copyWith(textScaler: TextScaler.linear(effectiveScale)),
      child: child,
    );
  }
}