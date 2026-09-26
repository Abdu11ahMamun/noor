import 'package:flutter/material.dart';

import '../../features/about/about_screen.dart';
import '../../features/day_path/day_path_screen.dart';
import '../../features/flashcard/flashcard_screen.dart';
import '../../features/games/daily_challenge_screen.dart';
import '../../features/games/memory_match_screen.dart';
import '../../features/games/scramble_screen.dart';
import '../../features/journey/badges_screen.dart';
import '../../features/journey/garden_screen.dart';
import '../../features/journey/share_card_screen.dart';
import '../../features/names/tasbih_ring_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/refrains/refrain_detail_screen.dart';
import '../../features/refrains/refrains_hub_screen.dart';
import '../../features/quiz/quiz_screen.dart';
import '../../features/session/session_complete_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/surahs/surah_list_screen.dart';
import '../../features/surahs/surah_reader_screen.dart';
import '../../features/tasbih/pocket_tasbih_screen.dart';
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
        // Day Path (TRACKER Sprint 3.4) passes a day number as arguments;
        // every other caller (Home's start button, onboarding) pushes with
        // no arguments and gets FlashcardScreen's own day-1 default.
        final dayArg = settings.arguments;
        return FlashcardScreen(day: dayArg is int ? dayArg : 1);
      case AppRoutes.quiz:
        final args = settings.arguments;
        if (args is QuizScreenArgs) {
          return QuizScreen(
            quizWords: args.quizWords,
            flashcardElapsedSeconds: args.flashcardElapsedSeconds,
            coverageBeforeSession: args.coverageBeforeSession,
          );
        }
        return const ComingSoonPlaceholder(pageName: 'Quiz');
      case AppRoutes.sessionComplete:
        final scArgs = settings.arguments;
        if (scArgs is SessionCompleteArgs) {
          return SessionCompleteScreen(
            newLearned: scArgs.newLearned,
            correctCount: scArgs.correctCount,
            totalQuestions: scArgs.totalQuestions,
            flashcardElapsedSeconds: scArgs.flashcardElapsedSeconds,
            coverageBeforeSession: scArgs.coverageBeforeSession,
          );
        }
        return const ComingSoonPlaceholder(pageName: S.todayAchievement);
      case AppRoutes.home:
      case AppRoutes.shell:
        // Home and the bottom-nav shell are the same destination — the
        // shell's হোম tab IS the real Home screen (TRACKER Sprint 2.1);
        // `home` is kept as the route name every existing navigation
        // call site already uses (splash, onboarding, flashcard→quiz
        // completion), `shell` as the standalone page-07 entry.
        return const BottomNavShell();
      case AppRoutes.dayPath:
        return const DayPathScreen();
      case AppRoutes.refrains:
        return const RefrainsHubScreen();
      case AppRoutes.refrainDetail:
        // No sensible default refrain id — every real caller (Refrains
        // Hub) always passes one; falls back to a placeholder rather
        // than crashing if ever reached without arguments.
        final refrainIdArg = settings.arguments;
        if (refrainIdArg is int) {
          return RefrainDetailScreen(refrainId: refrainIdArg);
        }
        return const ComingSoonPlaceholder(pageName: S.refrains);
      case AppRoutes.surahs:
        return const SurahListScreen();
      case AppRoutes.surahReader:
        // No sensible default surah id — every real caller (Surah List)
        // always passes one; falls back to a placeholder rather than
        // crashing if ever reached without arguments.
        final surahIdArg = settings.arguments;
        if (surahIdArg is int) {
          return SurahReaderScreen(surahId: surahIdArg);
        }
        return const ComingSoonPlaceholder(pageName: S.salahSurahs);
      case AppRoutes.names:
        return const TasbihRingScreen();
      case AppRoutes.journey:
        // Home's garden strip pushes this — lands on আমার যাত্রা directly,
        // same "route → full shell" pattern as AppRoutes.home/shell,
        // rather than pushing JourneyScreen's bare content with no
        // bottom-nav chrome.
        return const BottomNavShell(initialIndex: 3);
      case AppRoutes.garden:
        return const GardenScreen();
      case AppRoutes.scramble:
        return const ScrambleScreen();
      case AppRoutes.memoryMatch:
        return const MemoryMatchScreen();
      case AppRoutes.dailyChallenge:
        return const DailyChallengeScreen();
      case AppRoutes.tasbih:
        return const PocketTasbihScreen();
      case AppRoutes.settings:
        return const SettingsScreen();
      case AppRoutes.about:
        return const AboutScreen();

      // ── Not built yet → shared placeholder ─────────────────────────
      case AppRoutes.learn:
        return const ComingSoonPlaceholder(pageName: S.learn);
      case AppRoutes.nameDetail:
        return const ComingSoonPlaceholder(pageName: S.namesOfAllah);
      case AppRoutes.games:
        // খেলা tab's own body is the real GamesHubScreen (BottomNavShell) —
        // this named route is unreachable in normal navigation, same as
        // AppRoutes.learn/journey; kept as a placeholder so the route
        // inventory entry still resolves to something if ever pushed
        // directly.
        return const ComingSoonPlaceholder(pageName: S.games);
      case AppRoutes.badges:
        return const BadgesScreen();
      case AppRoutes.shareCard:
        return const ShareCardScreen();
      case AppRoutes.wordDetail:
        return const ComingSoonPlaceholder(pageName: S.appName);

      default:
        return ComingSoonPlaceholder(pageName: settings.name ?? '?');
    }
  }
}
