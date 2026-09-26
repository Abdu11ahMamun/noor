import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/badges/badge_definitions.dart';
import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/badges_repository.dart';
import '../../core/repositories/names_repository.dart';
import '../../core/repositories/refrains_repository.dart';
import '../../core/repositories/reviews_repository.dart';
import '../../core/repositories/sessions_repository.dart';
import '../../core/repositories/surahs_repository.dart';
import '../../core/repositories/words_repository.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import '../home/home_provider.dart' show totalCorpusOccurrences;

/// Route-argument bundle for [AppRoutes.sessionComplete] — everything this
/// screen needs is either already known at the moment the quiz finishes
/// (newLearned/correctCount/totalQuestions/flashcardElapsedSeconds) or was
/// captured even earlier (coverageBeforeSession, from FlashcardScreen —
/// see its doc comment). Nothing here is recomputed.
class SessionCompleteArgs {
  const SessionCompleteArgs({
    required this.newLearned,
    required this.correctCount,
    required this.totalQuestions,
    required this.flashcardElapsedSeconds,
    required this.coverageBeforeSession,
  });

  final int newLearned;
  final int correctCount;
  final int totalQuestions;
  final int flashcardElapsedSeconds;
  final double coverageBeforeSession;
}

/// Everything [_SessionCompleteScreenState] needs from its one background
/// data load: the session row is written, badges are checked, "coverage
/// after" is queried fresh, and tomorrow's teaser number is resolved — all
/// before the counter animation and teaser card can show real data.
class _SessionData {
  const _SessionData({
    required this.coverageAfter,
    required this.newlyEarnedBadgeIds,
    required this.tomorrowOccurrence,
  });

  final double coverageAfter;
  final List<String> newlyEarnedBadgeIds;

  /// Null means the curriculum is fully complete — no "tomorrow" word
  /// exists to tease (see [_SessionCompleteScreenState._loadAndRecord]).
  final int? tomorrowOccurrence;
}

class _Palette {
  const _Palette(this.isDark);

  final bool isDark;

  Color get pageBg => isDark ? AppColors.darkBg : AppColors.parchment;
  Color get headingText => isDark ? AppColors.darkTextPri : AppColors.ink;
  Color get caption => isDark ? AppColors.darkTextSec : AppColors.inkSoft;
  Color get cardBg => isDark ? AppColors.darkSurface : AppColors.parchmentBright;
  Color get cardBorder =>
      isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
  Color get gold => isDark ? AppColors.darkGold : AppColors.gold;
  Color get teal => isDark ? AppColors.darkTeal : AppColors.teal;
  Color get sage => AppColors.sage;
}

class SessionCompleteScreen extends ConsumerStatefulWidget {
  const SessionCompleteScreen({
    super.key,
    required this.newLearned,
    required this.correctCount,
    required this.totalQuestions,
    required this.flashcardElapsedSeconds,
    required this.coverageBeforeSession,
  });

  final int newLearned;
  final int correctCount;
  final int totalQuestions;
  final int flashcardElapsedSeconds;
  final double coverageBeforeSession;

  @override
  ConsumerState<SessionCompleteScreen> createState() =>
      _SessionCompleteScreenState();
}

class _SessionCompleteScreenState extends ConsumerState<SessionCompleteScreen>
    with SingleTickerProviderStateMixin {
  static const int _emberCount = 18;
  static const _emberDuration = Duration(milliseconds: 1800);
  static const _counterDuration = Duration(milliseconds: 900);
  static const _fadeDuration = Duration(milliseconds: 600);

  late final Future<_SessionData> _dataFuture;
  late final AnimationController _emberController;
  late final List<_EmberSpec> _emberSpecs;

  bool _sequenceInitialized = false;
  bool _reduced = false;
  bool _ceremonyShown = false;

  bool _showHeading = false;
  bool _showCoverage = false;
  bool _showWords = false;
  bool _showPlants = false;
  bool _showTeaser = false;
  bool _showGratitude = false;
  bool _showActions = false;

  @override
  void initState() {
    super.initState();
    // Fires immediately on entry, alongside (not blocking) the visual
    // sequence below — the resequencing this chunk explicitly asks for.
    _dataFuture = _loadAndRecord();

    _emberController = AnimationController(vsync: this, duration: _emberDuration);
    _emberSpecs = List.generate(_emberCount, (_) => _EmberSpec.random());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sequenceInitialized) return;
    _sequenceInitialized = true;
    _reduced = MediaQuery.of(context).disableAnimations;
    _startSequence();
  }

  @override
  void dispose() {
    _emberController.dispose();
    super.dispose();
  }

  // ── Data load (Task 2: relocated data-writing logic, unchanged) ──────

  Future<_SessionData> _loadAndRecord() async {
    // reviewsDone/quizCorrect/quizTotal come straight from what the quiz
    // provider already tracked (forwarded via widget fields) — not
    // recomputed here. secondsSpent folds in only the flashcard portion
    // (see TRACKER Sprint 1.3 note on why quiz's own elapsed time isn't
    // separately measured yet).
    await ref.read(sessionsRepositoryProvider).logSession(
          date: DateTime.now(),
          newLearned: widget.newLearned,
          reviewsDone: widget.totalQuestions,
          quizCorrect: widget.correctCount,
          quizTotal: widget.totalQuestions,
          secondsSpent: widget.flashcardElapsedSeconds,
        );

    // Badge-award checks hook in right after the same logSession() call
    // that already existed (TRACKER Sprint 1.3) — not a new trigger point.
    final newlyEarned =
        await ref.read(badgesRepositoryProvider).checkAndAwardEligibleBadges(
              wordsRepo: ref.read(wordsRepositoryProvider),
              sessionsRepo: ref.read(sessionsRepositoryProvider),
              surahsRepo: ref.read(surahsRepositoryProvider),
              namesRepo: ref.read(namesRepositoryProvider),
              refrainsRepo: ref.read(refrainsRepositoryProvider),
            );

    final wordsRepo = ref.read(wordsRepositoryProvider);
    final reviewsRepo = ref.read(reviewsRepositoryProvider);

    // "Coverage after" — a REAL fresh query, not the before-value plus an
    // estimate. This session's reviews are already recorded by this point
    // (flashcard's recordInitialLearning + quiz's recordReviewAnswer both
    // fire well before this screen is ever reached), so this reflects the
    // true post-session state.
    final learnedAfter = await reviewsRepo.getLearnedOccurrenceSum(wordsRepo);
    final coverageAfter = (learnedAfter / totalCorpusOccurrences) * 100;

    // Tomorrow's teaser number — withholding the word itself by design
    // (master spec's open-loop teaser). getCurrentDayNumber() clamps to
    // the last seeded day once everything is complete (see its own doc
    // comment) rather than ever pointing past the end of seeded content,
    // so "no tomorrow word left" is detected as "the day it returns is
    // ALREADY fully complete" — not as an empty word list, which would
    // never actually happen via this method's own clamp behavior.
    final day = await wordsRepo.getCurrentDayNumber();
    final curriculumComplete = await wordsRepo.isDayComplete(day);
    int? tomorrowOccurrence;
    if (!curriculumComplete) {
      final dayWords = await wordsRepo.getWordsForDay(day);
      if (dayWords.isNotEmpty) {
        tomorrowOccurrence = dayWords.first.occurrenceCount;
      }
    }

    return _SessionData(
      coverageAfter: coverageAfter,
      newlyEarnedBadgeIds: newlyEarned,
      tomorrowOccurrence: tomorrowOccurrence,
    );
  }

  // ── Visual sequence ────────────────────────────────────────────────

  void _startSequence() {
    if (_reduced) {
      setState(() {
        _showHeading = true;
        _showCoverage = true;
        _showWords = true;
        _showPlants = true;
        _showTeaser = true;
        _showGratitude = true;
        _showActions = true;
      });
      // Nothing left to "settle" toward — show any ceremony as soon as
      // the data backing it is ready, rather than waiting on a timer.
      _dataFuture.whenComplete(_maybeShowBadgeCeremony);
      return;
    }

    _emberController.forward();
    _reveal(() => _showHeading = true, const Duration(milliseconds: 440));
    _reveal(() => _showCoverage = true, const Duration(milliseconds: 620));
    _reveal(() => _showWords = true, const Duration(milliseconds: 1650));
    _reveal(() => _showPlants = true, const Duration(milliseconds: 1780));
    _reveal(() => _showTeaser = true, const Duration(milliseconds: 2080));
    _reveal(() => _showGratitude = true, const Duration(milliseconds: 2300));
    _reveal(() => _showActions = true, const Duration(milliseconds: 2500));
    Future.delayed(const Duration(milliseconds: 2900), _maybeShowBadgeCeremony);
  }

  void _reveal(void Function() setFlag, Duration delay) {
    Future.delayed(delay, () {
      if (!mounted) return;
      setState(setFlag);
    });
  }

  // ── Badge ceremony (Task 2: relocated, unchanged loop) ────────────────
  //
  // Triggered automatically once the main sequence has settled to its
  // final static state (~2.9s in) — chosen over gating it behind the
  // হোমে ফিরি tap because that button means "I'm done, take me home,"
  // and popping a ceremony dialog in response to an explicit exit action
  // reads as an interruption. Landing it as the sequence's own last quiet
  // beat instead makes it feel like part of the same moment, not a
  // surprise on the way out. The homeward tap below still calls this
  // (guarded, so it's a no-op if already shown) purely as a safety net —
  // an impatient tap before ~2.9s must never silently swallow an earned
  // badge.
  Future<void> _maybeShowBadgeCeremony() async {
    if (_ceremonyShown) return;
    _ceremonyShown = true;

    final data = await _dataFuture;
    for (final badgeId in data.newlyEarnedBadgeIds) {
      if (!mounted) return;
      final badge = _findBadge(badgeId);
      if (badge == null) continue;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(badge.titleBn),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(S.alhamdulillah),
            ),
          ],
        ),
      );
    }
  }

  BadgeDefinition? _findBadge(String id) {
    for (final badge in allBadges) {
      if (badge.id == id) return badge;
    }
    return null;
  }

  Future<void> _handleGoHome() async {
    await _maybeShowBadgeCeremony();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);

    return Scaffold(
      backgroundColor: palette.pageBg,
      body: SafeArea(
        child: Stack(
          children: [
            if (!_reduced)
              Positioned.fill(
                key: const ValueKey('ember_layer'),
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _emberController,
                    builder: (context, _) => CustomPaint(
                      painter: _EmberPainter(
                        progress: _emberController.value,
                        specs: _emberSpecs,
                        color: palette.gold,
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  _fadeSection(
                    show: _showHeading,
                    child: Text(
                      S.todayAchievement,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bnHeading.colored(palette.headingText),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _fadeSection(
                    show: _showCoverage,
                    child: _CoverageCounter(
                      before: widget.coverageBeforeSession,
                      dataFuture: _dataFuture,
                      reduced: _reduced,
                      duration: _counterDuration,
                      palette: palette,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _fadeSection(
                    show: _showWords,
                    child: _StatLine(
                      dotColor: palette.gold,
                      text: '${toBn(widget.newLearned)}${S.wordsStrengthened}',
                      textColor: palette.headingText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _fadeSection(
                    show: _showPlants,
                    child: _StatLine(
                      dotColor: palette.sage,
                      text: '${toBn(widget.newLearned)}${S.newSprouts}',
                      textColor: palette.headingText,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _fadeSection(
                    show: _showTeaser,
                    child: _TeaserCard(dataFuture: _dataFuture, palette: palette),
                  ),
                  const SizedBox(height: 24),
                  _fadeSection(
                    show: _showGratitude,
                    child: _Gratitude(palette: palette),
                  ),
                  const Spacer(),
                  _fadeSection(
                    show: _showActions,
                    child: _Actions(
                      palette: palette,
                      onGoHome: _handleGoHome,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fadeSection({required bool show, required Widget child}) {
    if (_reduced) return child;
    return AnimatedOpacity(
      opacity: show ? 1 : 0,
      duration: _fadeDuration,
      curve: Curves.easeOut,
      child: child,
    );
  }
}

class _CoverageCounter extends StatelessWidget {
  const _CoverageCounter({
    required this.before,
    required this.dataFuture,
    required this.reduced,
    required this.duration,
    required this.palette,
  });

  final double before;
  final Future<_SessionData> dataFuture;
  final bool reduced;
  final Duration duration;
  final _Palette palette;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_SessionData>(
      future: dataFuture,
      builder: (context, snapshot) {
        final after = snapshot.data?.coverageAfter;

        Widget numeral(double value) {
          return Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: palette.gold.withValues(alpha: 0.28),
                  blurRadius: 48,
                  spreadRadius: 10,
                ),
              ],
            ),
            padding: const EdgeInsets.all(28),
            child: Text(
              '${toBn(value, decimals: 0)}%',
              style: AppTextStyles.numeralDisplay.colored(palette.gold),
            ),
          );
        }

        if (after == null || reduced) {
          return numeral(after ?? before);
        }

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: before, end: after),
          duration: duration,
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => numeral(value),
        );
      },
    );
  }
}

class _StatLine extends StatelessWidget {
  const _StatLine({
    required this.dotColor,
    required this.text,
    required this.textColor,
  });

  final Color dotColor;
  final String text;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
        ),
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.bnBody.colored(textColor),
          ),
        ),
      ],
    );
  }
}

class _TeaserCard extends StatelessWidget {
  const _TeaserCard({required this.dataFuture, required this.palette});

  final Future<_SessionData> dataFuture;
  final _Palette palette;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_SessionData>(
      future: dataFuture,
      builder: (context, snapshot) {
        final data = snapshot.data;
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: palette.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.gold, width: 1),
          ),
          child: data == null
              ? const SizedBox(height: 20)
              : (data.tomorrowOccurrence == null
                  ? Text(
                      S.allWordsLearnedTeaser,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bnBody
                          .colored(palette.gold)
                          .weighted(FontWeight.w600),
                    )
                  : Text.rich(
                      TextSpan(
                        style: AppTextStyles.bnBody.colored(palette.headingText),
                        children: [
                          const TextSpan(text: '✦ ${S.tomorrowTeaser} '),
                          TextSpan(
                            text: toBnFormatted(data.tomorrowOccurrence!),
                            style: AppTextStyles.bnBody
                                .colored(palette.gold)
                                .weighted(FontWeight.w700),
                          ),
                          const TextSpan(text: ' ${S.times}'),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    )),
        );
      },
    );
  }
}

class _Gratitude extends StatelessWidget {
  const _Gratitude({required this.palette});

  final _Palette palette;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          S.alhamdulillah,
          style: AppTextStyles.bnCaption.colored(palette.gold),
        ),
        const SizedBox(height: 4),
        Text(
          'الحمد لله',
          textDirection: TextDirection.rtl,
          style: AppTextStyles.arabicInline.colored(palette.caption).sized(18),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.palette, required this.onGoHome});

  final _Palette palette;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            key: const ValueKey('share_button'),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.shareCard),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: palette.teal),
              foregroundColor: palette.teal,
            ),
            child: const Text(S.shareCta),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            key: const ValueKey('go_home_button'),
            onPressed: onGoHome,
            style: ElevatedButton.styleFrom(backgroundColor: palette.teal),
            child: const Text(S.goHome),
          ),
        ),
      ],
    );
  }
}

/// One ember particle's randomized motion parameters — computed once per
/// particle at screen entry, then driven purely by [AnimationController]
/// progress (no per-particle Timer/controller of its own), so the whole
/// burst is one Ticker, not eighteen.
class _EmberSpec {
  _EmberSpec({
    required this.startFraction,
    required this.span,
    required this.xFraction,
    required this.dx,
    required this.rise,
    required this.size,
    required this.peakOpacity,
  });

  factory _EmberSpec.random([Random? random]) {
    final r = random ?? Random();
    return _EmberSpec(
      startFraction: r.nextDouble() * 0.7,
      span: 0.3 + r.nextDouble() * 0.3,
      xFraction: 0.12 + r.nextDouble() * 0.76,
      dx: (r.nextDouble() * 2 - 1) * 28,
      rise: 140 + r.nextDouble() * 120,
      size: 3 + r.nextDouble() * 4,
      peakOpacity: 0.45 + r.nextDouble() * 0.4,
    );
  }

  /// Where in the overall [0,1] controller progress this particle starts
  /// rising (a stagger across the burst window, not all-at-once).
  final double startFraction;

  /// How much of the [0,1] progress range this particle's own rise+fade
  /// takes, starting from [startFraction].
  final double span;

  final double xFraction;
  final double dx;
  final double rise;
  final double size;
  final double peakOpacity;

  /// This particle's own local progress (0 before it starts, 1 once its
  /// own rise+fade is done), derived from the shared controller value.
  double localProgress(double controllerValue) {
    if (controllerValue <= startFraction) return 0;
    final t = (controllerValue - startFraction) / span;
    return t.clamp(0.0, 1.0);
  }
}

/// Renders every ember particle in one paint pass off a single shared
/// [progress] value — small circles drifting upward and fading, "like
/// light rising," never confetti. A CustomPainter (not per-particle
/// widgets) keeps ~18 particles cheap on low-end devices.
class _EmberPainter extends CustomPainter {
  _EmberPainter({
    required this.progress,
    required this.specs,
    required this.color,
  });

  final double progress;
  final List<_EmberSpec> specs;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    for (final spec in specs) {
      final t = spec.localProgress(progress);
      if (t <= 0 || t >= 1) continue;

      final opacity = t < 0.15
          ? spec.peakOpacity * (t / 0.15)
          : spec.peakOpacity * (1 - ((t - 0.15) / 0.85));
      final scale = 1 - t * 0.6;

      final dx = spec.xFraction * size.width + spec.dx * t;
      final dy = size.height - spec.rise * t;

      final paint = Paint()
        ..color = color.withValues(alpha: opacity.clamp(0.0, 1.0))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      canvas.drawCircle(Offset(dx, dy), (spec.size * scale).clamp(0.5, 20), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _EmberPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
