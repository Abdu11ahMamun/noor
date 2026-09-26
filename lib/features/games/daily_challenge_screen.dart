import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/daily_puzzle_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import '../../shared/widgets/game_empty_state.dart';
import '../quiz/quiz_provider.dart' show QuizQuestionType;
import 'daily_challenge_provider.dart';

/// Brightness-derived color roles — mirrors the other pushed screens'
/// own `_Palette`.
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

/// Today's completed/streak status — a thin read-only pass-through to
/// [DailyPuzzleRepository], screen-local glue (not reusable business
/// logic), same pattern as share_card_screen.dart's private
/// `_fatihaCompleteProvider`.
final _todayStatusProvider =
    FutureProvider.autoDispose<({bool completed, int streak})>((ref) async {
  final repo = ref.watch(dailyPuzzleRepositoryProvider);
  final completed = await repo.isTodayCompleted();
  final streak = await repo.getPuzzleStreak();
  return (completed: completed, streak: streak);
});

class DailyChallengeScreen extends ConsumerStatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  ConsumerState<DailyChallengeScreen> createState() =>
      _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends ConsumerState<DailyChallengeScreen> {
  // Same single-fire idiom as quiz_screen.dart's _FinishedState: a boolean
  // checked-then-set before the irreversible completeToday() call, so a
  // rapid double-tap can't double-record it (completeToday is idempotent
  // regardless, but this also disables the button visually).
  bool _completing = false;
  int? _finalStreak;

  Future<void> _finish(int correctCount, int totalCount) async {
    if (_completing) return;
    setState(() => _completing = true);

    final repo = ref.read(dailyPuzzleRepositoryProvider);
    // Deliberately only touches daily_puzzle_log — never
    // ReviewsRepository.recordReviewAnswer. Daily Challenge is lightweight
    // bonus practice, not a second review mechanism competing with the
    // Leitner schedule (TRACKER Sprint 6.3's explicit constraint).
    await repo.completeToday(correctCount: correctCount, totalCount: totalCount);
    final streak = await repo.getPuzzleStreak();
    if (!mounted) return;
    setState(() => _finalStreak = streak);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final statusAsync = ref.watch(_todayStatusProvider);

    Widget body;
    if (_finalStreak != null) {
      body = _StreakBanner(
        palette: palette,
        text: '${S.dailyChallengeNewStreakPrefix}${toBn(_finalStreak!)}'
            '${S.dailyChallengeNewStreakSuffix}',
      );
    } else {
      body = statusAsync.when(
        data: (status) {
          if (status.completed) {
            return _StreakBanner(
              palette: palette,
              text: '${S.dailyChallengeCompletedToday}${toBn(status.streak)}'
                  '${S.dailyChallengeStreakSuffix}',
            );
          }
          return _QuestionFlow(
            palette: palette,
            completing: _completing,
            onFinish: _finish,
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        // DB-backed, read-only — an error here reflects a real local
        // failure, not a network hiccup; the empty-state message is a
        // reasonable, non-alarming fallback rather than a raw error dump.
        error: (error, stackTrace) => GameEmptyState(
          message: S.notEnoughWordsHint,
          color: palette.caption,
        ),
      );
    }

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.dailyChallenge),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      body: SafeArea(child: body),
    );
  }
}

class _StreakBanner extends StatelessWidget {
  const _StreakBanner({required this.palette, required this.text});

  final _Palette palette;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.gold, width: 1),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.bnSubheading
                .colored(palette.headingText)
                .weighted(FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

class _QuestionFlow extends ConsumerWidget {
  const _QuestionFlow({
    required this.palette,
    required this.completing,
    required this.onFinish,
  });

  final _Palette palette;
  final bool completing;
  final Future<void> Function(int correctCount, int totalCount) onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dailyChallengeProvider);
    final notifier = ref.read(dailyChallengeProvider.notifier);

    if (state.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.questions.isEmpty) {
      return GameEmptyState(
        message: S.notEnoughWordsHint,
        color: palette.caption,
      );
    }
    if (state.finished) {
      return _ReadyToFinish(
        palette: palette,
        completing: completing,
        onFinish: () =>
            onFinish(state.correctCount, state.questions.length),
      );
    }
    return _QuestionCard(palette: palette, state: state, notifier: notifier);
  }
}

class _ReadyToFinish extends StatelessWidget {
  const _ReadyToFinish({
    required this.palette,
    required this.completing,
    required this.onFinish,
  });

  final _Palette palette;
  final bool completing;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ElevatedButton(
          key: const ValueKey('daily_challenge_finish'),
          onPressed: completing ? null : onFinish,
          child: const Text(S.dailyChallengeFinish),
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.palette,
    required this.state,
    required this.notifier,
  });

  final _Palette palette;
  final DailyChallengeState state;
  final DailyChallengeNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final question = state.currentQuestion!;
    final isMeaning = question.type == QuizQuestionType.meaningRecognition;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          '${S.questionOf} ${toBn(state.currentIndex + 1)}/'
          '${toBn(state.questions.length)}',
          style: AppTextStyles.bnCaption.colored(palette.caption),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: palette.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.cardBorder, width: 1),
          ),
          child: Column(
            children: [
              Text(
                isMeaning ? S.meaningQuestion : S.wordQuestion,
                style: AppTextStyles.bnCaption.colored(palette.caption),
              ),
              const SizedBox(height: 12),
              Text(
                isMeaning ? question.word.arabic : question.word.banglaMeaning,
                textAlign: TextAlign.center,
                textDirection:
                    isMeaning ? TextDirection.rtl : TextDirection.ltr,
                style: isMeaning
                    ? AppTextStyles.arabicLarge
                    : AppTextStyles.bnHeading.colored(palette.headingText),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _ConfidenceChip(
                key: const ValueKey('confidence_yes'),
                label: S.confident,
                selected: state.isConfident == true,
                onTap: () => notifier.setConfidence(true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ConfidenceChip(
                key: const ValueKey('confidence_no'),
                label: S.notConfident,
                selected: state.isConfident == false,
                onTap: () => notifier.setConfidence(false),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < question.options.length; i++) ...[
          _OptionTile(
            key: ValueKey('option_${question.options[i].id}'),
            palette: palette,
            text: isMeaning
                ? question.options[i].banglaMeaning
                : question.options[i].arabic,
            isArabic: !isMeaning,
            selected: state.selectedOption == i,
            enabled: state.isConfident != null && !state.answered,
            onTap: () => notifier.selectOption(i),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 12),
        if (!state.answered)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: const ValueKey('submit'),
              onPressed: state.canSubmit ? notifier.submit : null,
              child: const Text(S.submit),
            ),
          )
        else ...[
          Text(
            state.lastCorrect!
                ? S.correct
                : '${S.wrongCorrectWas} ${isMeaning ? question.word.banglaMeaning : question.word.arabic}',
            textAlign: TextAlign.center,
            style: AppTextStyles.bnBody.colored(
              state.lastCorrect! ? AppColors.sage : palette.caption,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: const ValueKey('next'),
              onPressed: notifier.next,
              child: const Text(S.nextQuestion),
            ),
          ),
        ],
      ],
    );
  }
}

class _ConfidenceChip extends StatelessWidget {
  const _ConfidenceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.teal.withValues(alpha: 0.12) : null,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.teal : AppColors.goldLight,
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.bnCaption.colored(
            selected ? AppColors.teal : AppColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.palette,
    required this.text,
    required this.isArabic,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final _Palette palette;
  final String text;
  final bool isArabic;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled || selected ? 1 : 0.5,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.parchmentBright,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.gold : palette.cardBorder,
              width: selected ? 2 : 1,
            ),
          ),
          child: Text(
            text,
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            style: isArabic
                ? AppTextStyles.arabicInline.sized(18)
                : AppTextStyles.bnBody.colored(palette.headingText),
          ),
        ),
      ),
    );
  }
}
