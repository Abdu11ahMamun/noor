import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/reviews_repository.dart' show GardenPreview;
import '../../core/repositories/surahs_repository.dart' show AyahSpark;
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import '../../shared/widgets/garden_dots_strip.dart';
import 'home_provider.dart';
import 'home_tasbih_card.dart';

/// Brightness-derived color roles for this screen. AppTextStyles bakes in
/// light-mode colors by default (see its doc comment), so dark-mode
/// correctness here means explicitly overriding with `.colored(...)` at
/// each use site — there is no dark-aware style constant to fall back on.
class _Palette {
  const _Palette(this.isDark);

  final bool isDark;

  Color get pageBg => isDark ? AppColors.darkBg : AppColors.parchment;
  Color get greetingText => isDark ? AppColors.darkTextPri : AppColors.ink;
  Color get gearIcon => isDark ? AppColors.darkTextSec : AppColors.inkSoft;
  Color get cardBg => isDark ? AppColors.darkSurface : AppColors.parchmentBright;
  Color get cardBorder =>
      isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
  Color get gold => isDark ? AppColors.darkGold : AppColors.gold;
  Color get track => isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
  Color get caption => isDark ? AppColors.darkTextSec : AppColors.inkSoft;
  Color get teal => isDark ? AppColors.darkTeal : AppColors.teal;
  Color get rubric => isDark ? AppColors.darkRubric : AppColors.rubric;
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _zeroSummary = HomeSummary(
    streakDays: 0,
    coveragePercent: 0,
    learnedOccurrences: 0,
  );

  static const _zeroLesson = TodayLesson(
    dayNumber: 1,
    newWordCount: 0,
    reviewCount: 0,
    estimatedMinutes: 1,
    isComplete: false,
  );

  static const _zeroGarden = GardenPreview(states: [], totalNeedingCare: 0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final summaryAsync = ref.watch(homeSummaryProvider);
    final lessonAsync = ref.watch(todayLessonProvider);
    final gardenAsync = ref.watch(gardenPreviewProvider);
    final ayahSparkAsync = ref.watch(dailyAyahSparkProvider);
    final factFallbackAsync = ref.watch(dailyFactFallbackProvider);

    // Design spec: loading (and error) states show the card with 0/0
    // values rather than a spinner, so the layout never jumps once real
    // data arrives — the progress bar's own animation then carries the
    // 0→coverage% motion. The same avoid-a-jump principle is applied to
    // the Today's Lesson and garden-strip cards below, which the spec
    // doesn't call out explicitly but doesn't contradict either.
    final summary = summaryAsync.when(
      data: (value) => value,
      loading: () => _zeroSummary,
      error: (error, stackTrace) => _zeroSummary,
    );
    final lesson = lessonAsync.when(
      data: (value) => value,
      loading: () => _zeroLesson,
      error: (error, stackTrace) => _zeroLesson,
    );
    final garden = gardenAsync.when(
      data: (value) => value,
      loading: () => _zeroGarden,
      error: (error, stackTrace) => _zeroGarden,
    );

    // Unlike the cards above, the daily-spark section has no sensible
    // "zero" placeholder — an ayah/fact card can't be faked. While either
    // query is still loading it simply doesn't render yet (both resolve
    // near-instantly against the local DB); once resolved, ayah wins over
    // the fact fallback, and the section is omitted entirely if neither
    // is available (a genuinely brand-new user).
    final ayahSpark = ayahSparkAsync.asData?.value;
    final factFallback = factFallbackAsync.asData?.value;

    // No Scaffold here — HomeScreen is content only. It's hosted as the
    // হোম tab's body inside BottomNavShell's own Scaffold (which owns the
    // background + bottom nav bar); painting the background here too
    // keeps this widget correct if ever pumped standalone (e.g. tests).
    return Container(
      color: palette.pageBg,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _GreetingRow(palette: palette),
              const SizedBox(height: 16),
              _StreakCoverageCard(palette: palette, summary: summary),
              const SizedBox(height: 12),
              _TodayLessonCard(palette: palette, lesson: lesson),
              const SizedBox(height: 12),
              const HomeTasbihCard(),
              const SizedBox(height: 12),
              _GardenStripCard(palette: palette, preview: garden),
              if (ayahSpark != null) ...[
                const SizedBox(height: 12),
                _AyahSparkCard(palette: palette, spark: ayahSpark),
              ] else if (factFallback != null) ...[
                const SizedBox(height: 12),
                _DailyFactCard(palette: palette, word: factFallback),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GreetingRow extends StatelessWidget {
  const _GreetingRow({required this.palette});

  final _Palette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          S.greeting,
          style: AppTextStyles.bnSubheading.colored(palette.greetingText),
        ),
        GestureDetector(
          // Root cause of the real-device "gear icon doesn't work" report
          // (TRACKER Sprint 7.2 follow-up): the Sprint 7.2 fix wrapped the
          // bare Icon in a GestureDetector but never set `behavior`, which
          // defaults to HitTestBehavior.deferToChild — that only accepts a
          // tap where the CHILD itself hit-tests true, which for a plain
          // 24×24 Icon is exactly that tiny box, regardless of any Padding
          // placed around it (Padding doesn't hit-test-self, so it adds no
          // tappable area on its own). A precise center-tap (mouse click,
          // or a widget test's default tester.tap) always lands inside
          // that box and "works," which is exactly why this shipped
          // looking fixed — but a real finger rarely lands on an exact
          // 24px target. Same root cause already found and fixed once in
          // this codebase for the Day Path rows (see TRACKER's note on
          // that fix). Fixed the same way: HitTestBehavior.opaque so the
          // GestureDetector's own (now-padded, ~48×48) box is tappable,
          // not just the icon glyph inside it.
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.settings),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(
              Icons.settings_outlined,
              size: 24,
              color: palette.gearIcon,
            ),
          ),
        ),
      ],
    );
  }
}

class _StreakCoverageCard extends StatelessWidget {
  const _StreakCoverageCard({required this.palette, required this.summary});

  final _Palette palette;
  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_fire_department,
                size: 20,
                color: palette.gold,
              ),
              const SizedBox(width: 8),
              Text(
                '${S.streakLabel}: ${toBn(summary.streakDays)} ${S.daysUnit}',
                style: AppTextStyles.bnSubheading.colored(palette.gold),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _CoverageBar(
                  palette: palette,
                  targetPercent: summary.coveragePercent,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${toBn(summary.coveragePercent, decimals: 0)}%',
                style: AppTextStyles.uiLabel
                    .weighted(FontWeight.bold)
                    .colored(palette.gold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${S.coveragePrefix} ${toBnFormatted(summary.learnedOccurrences)} '
            '${S.coverageSuffix}',
            style: AppTextStyles.bnCaption.colored(palette.caption),
          ),
        ],
      ),
    );
  }
}

class _TodayLessonCard extends StatelessWidget {
  const _TodayLessonCard({required this.palette, required this.lesson});

  final _Palette palette;
  final TodayLesson lesson;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${S.todayLesson} · ${toBn(lesson.dayNumber)}${S.dayOrdinalSuffix}',
            style: AppTextStyles.bnSubheading.colored(palette.greetingText),
          ),
          const SizedBox(height: 8),
          Text(
            '${toBn(lesson.newWordCount)}${S.newWords} + '
            '${toBn(lesson.reviewCount)}${S.reviews} · '
            '${S.approxMinutes} ${toBn(lesson.estimatedMinutes)} ${S.minutes}',
            style: AppTextStyles.bnCaption.colored(palette.caption),
          ),
          const SizedBox(height: 16),
          if (lesson.isComplete)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.sage.withValues(alpha: 0.12),
                border: Border.all(color: AppColors.sage),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  S.todayLessonDone,
                  style: AppTextStyles.bnBody
                      .colored(AppColors.sage)
                      .weighted(FontWeight.w600),
                ),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.flashcard),
                child: Text(S.startCta),
              ),
            ),
        ],
      ),
    );
  }
}

class _GardenStripCard extends StatelessWidget {
  const _GardenStripCard({required this.palette, required this.preview});

  final _Palette palette;
  final GardenPreview preview;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.journey),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.cardBorder, width: 1),
        ),
        child: GardenDotsStrip(preview: preview, titleColor: palette.teal),
      ),
    );
  }
}

class _AyahSparkCard extends StatelessWidget {
  const _AyahSparkCard({required this.palette, required this.spark});

  final _Palette palette;
  final AyahSpark spark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.cardBg,
        borderRadius: BorderRadius.circular(20),
        // Gold border (not the usual cardBorder) signals "special" —
        // this is the one card on the screen carrying live Quran text.
        border: Border.all(color: palette.gold, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.dailySpark,
            style: AppTextStyles.bnCaption.colored(palette.gold),
          ),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final w in spark.words)
                  Text(
                    w.word.arabic,
                    style: AppTextStyles.arabicInline.colored(
                      w.isKnown ? palette.teal : palette.caption,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            spark.banglaTranslation,
            style: AppTextStyles.bnBody.colored(palette.greetingText),
          ),
          const SizedBox(height: 8),
          Text(
            '${spark.surahNameBn} ${toBn(spark.surahNo)}:'
            '${toBn(spark.ayahNo)}',
            style: AppTextStyles.bnCaption.colored(palette.rubric),
          ),
        ],
      ),
    );
  }
}

class _DailyFactCard extends StatelessWidget {
  const _DailyFactCard({required this.palette, required this.word});

  final _Palette palette;
  final Word word;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.didYouKnow,
            style: AppTextStyles.bnCaption.colored(palette.gold),
          ),
          const SizedBox(height: 8),
          Text(
            word.hookFactBn ?? '',
            style: AppTextStyles.bnBody.colored(palette.greetingText),
          ),
          const SizedBox(height: 8),
          Text(
            '${word.arabic} · ${word.banglaMeaning}',
            style: AppTextStyles.bnCaption.colored(palette.caption),
          ),
        ],
      ),
    );
  }
}

class _CoverageBar extends StatelessWidget {
  const _CoverageBar({required this.palette, required this.targetPercent});

  final _Palette palette;
  final double targetPercent;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: targetPercent),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Container(
          height: 10,
          decoration: BoxDecoration(
            color: palette.track,
            borderRadius: BorderRadius.circular(999),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: (value / 100).clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.gold, AppColors.goldLight],
                ),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        );
      },
    );
  }
}
