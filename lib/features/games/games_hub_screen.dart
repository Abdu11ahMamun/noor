import 'package:flutter/material.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/theme/app_text_styles.dart';

class _GameDef {
  const _GameDef({required this.title, required this.icon, required this.route});

  final String title;
  final IconData icon;
  final String route;
}

/// খেলা tab's real content. All 3 cards are playable now: Word Scramble
/// (Sprint 6.1), Memory Match (Sprint 6.2), Daily Challenge (Sprint 6.3) —
/// this closes Sprint 6 entirely.
///
/// Every card is always shown unlocked rather than gated behind a "has the
/// user learned enough words yet" pre-check: that check would just be
/// [SurahsRepository.getRandomScrambleAyah]/
/// [WordsRepository.getRandomLearnedWords]/
/// [WordsRepository.getDailyChallengeWords] run a second time for no
/// reason, since each game screen already has to run its own query once
/// to build its own empty-state — duplicating it here to lock/unlock a
/// card would add a second source of truth for the exact same question
/// instead of reusing the one the screen already needs. Same philosophy
/// for all 3 cards, deliberately not a different gating strategy per card.
class GamesHubScreen extends StatelessWidget {
  const GamesHubScreen({super.key});

  static const _games = [
    _GameDef(
      title: S.scramble,
      icon: Icons.shuffle,
      route: AppRoutes.scramble,
    ),
    _GameDef(
      title: S.memoryMatch,
      icon: Icons.grid_view,
      route: AppRoutes.memoryMatch,
    ),
    _GameDef(
      title: S.dailyChallenge,
      icon: Icons.emoji_events_outlined,
      route: AppRoutes.dailyChallenge,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.noor;

    // No Scaffold here — content only, hosted as the খেলা tab's body inside
    // BottomNavShell (matches Home/Learn Hub's pattern). No own page
    // heading either — the bottom nav tab already labels this screen
    // "খেলা" (S.navGames), same reasoning as Learn Hub/Journey Hub.
    return Container(
      color: palette.pageBg,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final game in _games) ...[
                _GameCard(palette: palette, game: game),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.palette, required this.game});

  final NoorColors palette;
  final _GameDef game;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(game.route),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.cardBorder, width: 1),
        ),
        child: Row(
          children: [
            Icon(game.icon, color: palette.teal, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                game.title,
                style: AppTextStyles.bnSubheading.colored(palette.headingText),
              ),
            ),
            Icon(Icons.chevron_right, color: palette.caption),
          ],
        ),
      ),
    );
  }
}
