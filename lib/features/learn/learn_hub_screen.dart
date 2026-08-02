import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import 'learn_hub_provider.dart';

/// Brightness-derived color roles for this screen — mirrors HomeScreen's
/// `_Palette` (see its doc comment for why this isn't a shared constant).
class _Palette {
  const _Palette(this.isDark);

  final bool isDark;

  Color get pageBg => isDark ? AppColors.darkBg : AppColors.parchment;
  Color get headingText => isDark ? AppColors.darkTextPri : AppColors.ink;
  Color get cardBg => isDark ? AppColors.darkSurface : AppColors.parchmentBright;
  Color get cardBorder =>
      isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
  Color get caption => isDark ? AppColors.darkTextSec : AppColors.inkSoft;
}

class _SegmentDef {
  const _SegmentDef({
    required this.title,
    required this.accent,
    required this.route,
    required this.summary,
  });

  final String title;

  /// Left accent border color — vocab=teal, refrains=gold, surahs=rubric,
  /// names=tealDeep per the master spec. `tealDeep` has no dark-mode
  /// counterpart defined in app_colors.dart, so it's reused as-is in both
  /// themes rather than inventing a new token — flagged as a low-contrast
  /// risk in dark mode until a `darkTealDeep` token is added.
  final Color accent;

  final String route;
  final SegmentSummary summary;
}

class LearnHubScreen extends ConsumerWidget {
  const LearnHubScreen({super.key});

  static const _zeroSegment = SegmentSummary(
    learnedCount: 0,
    totalCount: 0,
    isUnlocked: true,
    unlocksAtDay: null,
  );

  static const _zeroSummary = LearnHubSummary(
    vocab: _zeroSegment,
    refrains: _zeroSegment,
    surahs: _zeroSegment,
    names: _zeroSegment,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final summaryAsync = ref.watch(learnHubSummaryProvider);

    // Same avoid-a-jump principle as HomeScreen: loading/error states show
    // the zero/locked shape rather than a spinner.
    final summary = summaryAsync.when(
      data: (value) => value,
      loading: () => _zeroSummary,
      error: (error, stackTrace) => _zeroSummary,
    );

    final segments = [
      _SegmentDef(
        title: S.vocab,
        accent: AppColors.teal,
        route: AppRoutes.dayPath,
        summary: summary.vocab,
      ),
      _SegmentDef(
        title: S.refrains,
        accent: AppColors.gold,
        route: AppRoutes.refrains,
        summary: summary.refrains,
      ),
      _SegmentDef(
        title: S.salahSurahs,
        accent: AppColors.rubric,
        route: AppRoutes.surahs,
        summary: summary.surahs,
      ),
      _SegmentDef(
        title: S.namesOfAllah,
        accent: AppColors.tealDeep,
        route: AppRoutes.names,
        summary: summary.names,
      ),
    ];

    // No Scaffold here — content only, hosted as the শেখা tab's body
    // inside BottomNavShell (matches HomeScreen's established pattern). No
    // own page heading either — the bottom nav tab already labels this
    // screen "শেখা" (S.navLearn == S.learn), and repeating it here would
    // be a redundant duplicate directly above the same label.
    return Container(
      color: palette.pageBg,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final segment in segments) ...[
                _SegmentCard(palette: palette, segment: segment),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentCard extends StatelessWidget {
  const _SegmentCard({required this.palette, required this.segment});

  final _Palette palette;
  final _SegmentDef segment;

  @override
  Widget build(BuildContext context) {
    final unlocked = segment.summary.isUnlocked;

    return Opacity(
      opacity: unlocked ? 1 : 0.5,
      child: GestureDetector(
        onTap: unlocked
            ? () => Navigator.of(context).pushNamed(segment.route)
            : null,
        // A BoxDecoration's borderRadius requires a uniform-color Border —
        // the left accent stripe can't be a colored BorderSide alongside
        // the plain cardBorder sides. ClipRRect + a separate colored strip
        // Container gets the same look without that restriction.
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              color: palette.cardBg,
              border: Border.all(color: palette.cardBorder, width: 1),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 4, color: segment.accent),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  segment.title,
                                  style: AppTextStyles.bnSubheading
                                      .colored(palette.headingText),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  unlocked
                                      ? '${toBn(segment.summary.learnedCount)}/'
                                          '${toBn(segment.summary.totalCount)}'
                                      : '${toBn(segment.summary.unlocksAtDay ?? 0)}'
                                          '${S.unlocksAfterDay}',
                                  style: AppTextStyles.bnCaption
                                      .colored(palette.caption),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            unlocked
                                ? Icons.chevron_right
                                : Icons.lock_outline,
                            color: palette.caption,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
