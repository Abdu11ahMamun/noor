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

class NoorApp extends ConsumerWidget {
  const NoorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: S.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}