import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/badges/badge_definitions.dart';
import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/reviews_repository.dart' show GardenPreview;
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import '../../shared/widgets/garden_dots_strip.dart';
import '../home/home_provider.dart' show gardenPreviewProvider;
import 'badges_provider.dart';
import 'badges_screen.dart' show iconForBadge;
import 'journey_provider.dart';

/// Brightness-derived color roles — mirrors HomeScreen's `_Palette`.
class _Palette {
  const _Palette(this.isDark);

  final bool isDark;

  Color get pageBg => isDark ? AppColors.darkBg : AppColors.parchment;
  Color get headingText => isDark ? AppColors.darkTextPri : AppColors.ink;
  Color get cardBg => isDark ? AppColors.darkSurface : AppColors.parchmentBright;
  Color get cardBorder =>
      isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
  Color get caption => isDark ? AppColors.darkTextSec : AppColors.inkSoft;
  Color get teal => isDark ? AppColors.darkTeal : AppColors.teal;
}

class JourneyScreen extends ConsumerWidget {
  const JourneyScreen({super.key});

  static const _zeroGarden = GardenPreview(states: [], totalNeedingCare: 0);
  static const _zeroSummary = JourneySummary(
    totalWordsLearned: 0,
    currentStreak: 0,
    totalPlantsInGarden: 0,
    plantsNeedingCare: 0,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final gardenAsync = ref.watch(gardenPreviewProvider);
    final summaryAsync = ref.watch(journeySummaryProvider);
    final earnedIdsAsync = ref.watch(earnedBadgeIdsProvider);
    final earnedIds = earnedIdsAsync.asData?.value ?? const <String>{};
    final earnedBadges =
        allBadges.where((b) => earnedIds.contains(b.id)).toList();

    // Same avoid-a-jump principle as Home: loading/error states show the
    // zero shape rather than a spinner.
    final garden = gardenAsync.when(
      data: (value) => value,
      loading: () => _zeroGarden,
      error: (error, stackTrace) => _zeroGarden,
    );
    final summary = summaryAsync.when(
      data: (value) => value,
      loading: () => _zeroSummary,
      error: (error, stackTrace) => _zeroSummary,
    );

    // No Scaffold here — content only, hosted as the আমার যাত্রা tab's
    // body inside BottomNavShell (matches Home/Learn Hub's pattern). No
    // own page heading either — the bottom nav tab already labels this
    // screen "আমার যাত্রা" (S.myJourney), and repeating it here would be a
    // redundant duplicate directly above the same label (same call made
    // for LearnHubScreen in Sprint 4.1).
    return Container(
      color: palette.pageBg,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.garden),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: palette.cardBorder, width: 1),
                  ),
                  child: GardenDotsStrip(preview: garden, titleColor: palette.teal),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      palette: palette,
                      label: S.learnedWordsLabel,
                      value: toBn(summary.totalWordsLearned),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      palette: palette,
                      label: S.streakLabel,
                      value: '${toBn(summary.currentStreak)} ${S.daysUnit}',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      palette: palette,
                      label: S.gardenPlantsLabel,
                      value: toBn(summary.totalPlantsInGarden),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Pocket Tasbih's simple entry point (TRACKER Sprint 7.1) —
              // Journey Hub is the most natural home among what's already
              // built: no Settings screen exists yet to host it, and this
              // screen already gathers every other "personal practice"
              // surface (garden, stats, badges, share card).
              GestureDetector(
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.tasbih),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.cardBorder, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.fingerprint, color: palette.teal, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          S.pocketTasbih,
                          style: AppTextStyles.bnBody.colored(palette.headingText),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: palette.caption),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    S.badges,
                    style: AppTextStyles.bnSubheading.colored(palette.headingText),
                  ),
                  GestureDetector(
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.badges),
                    child: Text(
                      S.seeAll,
                      style: AppTextStyles.bnCaption.colored(palette.teal),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (earnedBadges.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.cardBorder, width: 1),
                  ),
                  child: Text(
                    S.badgeSystemComingSoon,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bnCaption.colored(palette.caption),
                  ),
                )
              else
                SizedBox(
                  height: 88,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final badge in earnedBadges.take(5))
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Column(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.gold, width: 2),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  iconForBadge(badge.icon),
                                  color: AppColors.gold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              SizedBox(
                                width: 64,
                                child: Text(
                                  badge.titleBn,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bnCaption
                                      .colored(palette.caption)
                                      .sized(10),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.shareCard),
                  child: const Text(S.shareCard),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.palette,
    required this.label,
    required this.value,
  });

  final _Palette palette;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.parchmentBright,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.cardBorder, width: 1),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.bnSubheading
                .colored(palette.teal)
                .weighted(FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.bnCaption.colored(palette.caption),
          ),
        ],
      ),
    );
  }
}
