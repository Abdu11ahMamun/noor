import 'package:flutter/material.dart';

import '../../features/flashcard/flashcard_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/quiz/quiz_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../shared/widgets/bottom_nav_shell.dart';
import '../../shared/widgets/coming_soon_placeholder.dart';
import '../l10n/strings_bn.dart';

/// All named routes in one place (TRACKER Part B, 26 pages).
///
/// Notes:
/// - Flutter's named routes don't support `:id` path parameters, so detail
///   pages use a fixed name and take their subject via route `arguments`
///   (TRACKER's `/learn/refrains/:id` → [refrainDetail] + argument).
/// - Name Detail (15) and Word Detail (26b) are specced as bottom sheets;
///   their routes below are dev-only placeholders so every inventory entry
///   is reachable, and will be dropped when the real sheets land on their
///   host screens.
class AppRoutes {
  AppRoutes._();

  static const splash = '/'; // 01
  static const onboarding = '/onboarding'; // 02
  static const flashcard = '/flashcard'; // 03
  static const quiz = '/quiz'; // 04 — arguments: QuizScreenArgs
  static const sessionComplete = '/session-complete'; // 05
  static const home = '/home'; // 06 — BottomNavShell (হোম tab active)
  static const shell = '/shell'; // 07 — same destination as [home]
  static const learn = '/learn'; // 08
  static const dayPath = '/learn/path'; // 09
  static const refrains = '/learn/refrains'; // 10
  static const refrainDetail = '/learn/refrains/detail'; // 11 — arg: id
  static const surahs = '/learn/surahs'; // 12
  static const surahReader = '/learn/surahs/reader'; // 13 — arg: id
  static const names = '/learn/names'; // 14
  static const nameDetail = '/learn/names/detail'; // 15 — becomes a sheet
  static const games = '/games'; // 16
  static const scramble = '/games/scramble'; // 17
  static const memoryMatch = '/games/match'; // 18
  static const dailyChallenge = '/games/daily'; // 19
  static const journey = '/journey'; // 20
  static const garden = '/journey/garden'; // 21
  static const badges = '/journey/badges'; // 22
  static const shareCard = '/journey/share'; // 23
  static const tasbih = '/tasbih'; // 24
  static const settings = '/settings'; // 25
  static const about = '/about'; // 26
  static const wordDetail = '/word-detail'; // 26b — becomes a sheet
}

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => _buildPage(settings),
    );
  }

  static Widget _buildPage(RouteSettings settings) {
    switch (settings.name) {
      // ── Built screens ──────────────────────────────────────────────
      case AppRoutes.splash:
        return const SplashScreen();
      case AppRoutes.onboarding:
        return const OnboardingScreen();
      case AppRoutes.flashcard:
        return const FlashcardScreen();
      case AppRoutes.quiz:
        final args = settings.arguments;
        if (args is QuizScreenArgs) {
          return QuizScreen(
            quizWords: args.quizWords,
            flashcardElapsedSeconds: args.flashcardElapsedSeconds,
          );
        }
        return const ComingSoonPlaceholder(pageName: 'Quiz');
      case AppRoutes.home:
      case AppRoutes.shell:
        // Home and the bottom-nav shell are the same destination — the
        // shell's হোম tab IS the real Home screen (TRACKER Sprint 2.1);
        // `home` is kept as the route name every existing navigation
        // call site already uses (splash, onboarding, flashcard→quiz
        // completion), `shell` as the standalone page-07 entry.
        return const BottomNavShell();

      // ── Not built yet → shared placeholder ─────────────────────────
      case AppRoutes.sessionComplete:
        return const ComingSoonPlaceholder(pageName: S.todayAchievement);
      case AppRoutes.learn:
        return const ComingSoonPlaceholder(pageName: S.learn);
      case AppRoutes.dayPath:
        return const ComingSoonPlaceholder(pageName: S.vocab);
      case AppRoutes.refrains:
        return const ComingSoonPlaceholder(pageName: S.refrains);
      case AppRoutes.refrainDetail:
        return const ComingSoonPlaceholder(pageName: S.refrains);
      case AppRoutes.surahs:
        return const ComingSoonPlaceholder(pageName: S.salahSurahs);
      case AppRoutes.surahReader:
        return const ComingSoonPlaceholder(pageName: S.salahSurahs);
      case AppRoutes.names:
        return const ComingSoonPlaceholder(pageName: S.namesOfAllah);
      case AppRoutes.nameDetail:
        return const ComingSoonPlaceholder(pageName: S.namesOfAllah);
      case AppRoutes.games:
        return const ComingSoonPlaceholder(pageName: S.games);
      case AppRoutes.scramble:
        return const ComingSoonPlaceholder(pageName: S.scramble);
      case AppRoutes.memoryMatch:
        return const ComingSoonPlaceholder(pageName: S.memoryMatch);
      case AppRoutes.dailyChallenge:
        return const ComingSoonPlaceholder(pageName: S.dailyChallenge);
      case AppRoutes.journey:
        return const ComingSoonPlaceholder(pageName: S.myJourney);
      case AppRoutes.garden:
        return const ComingSoonPlaceholder(pageName: S.gardenTitle);
      case AppRoutes.badges:
        return const ComingSoonPlaceholder(pageName: S.badges);
      case AppRoutes.shareCard:
        return const ComingSoonPlaceholder(pageName: S.shareCard);
      case AppRoutes.tasbih:
        return const ComingSoonPlaceholder(pageName: S.tasbihJourney);
      case AppRoutes.settings:
        return const ComingSoonPlaceholder(pageName: S.settings);
      case AppRoutes.about:
        return const ComingSoonPlaceholder(pageName: S.about);
      case AppRoutes.wordDetail:
        return const ComingSoonPlaceholder(pageName: S.appName);

      default:
        return ComingSoonPlaceholder(pageName: settings.name ?? '?');
    }
  }
}
