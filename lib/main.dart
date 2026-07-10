import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/database/app_database.dart';
import 'core/database/database_provider.dart';
import 'core/database/seed_data.dart';
import 'core/theme/app_colors.dart';
import 'features/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();
  final existingWords = await database.select(database.words).get();
  if (existingWords.isEmpty) {
    await database.batch((batch) {
      batch.insertAll(database.words, seedWords);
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
      title: 'নূর',
      debugShowCheckedModeBanner: false,
      theme: _lightTheme(),
      darkTheme: _darkTheme(),
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
    );
  }

  ThemeData _lightTheme() => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.parchment,
    colorScheme: const ColorScheme.light(
      primary: AppColors.teal,
      secondary: AppColors.gold,
      surface: AppColors.parchmentBright,
      error: AppColors.rubric,
    ),
    fontFamily: 'NotoSansBengali',
  );

  ThemeData _darkTheme() => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.darkBg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.darkTeal,
      secondary: AppColors.darkGold,
      surface: AppColors.darkSurface,
      error: AppColors.darkRubric,
    ),
    fontFamily: 'NotoSansBengali',
  );
}
