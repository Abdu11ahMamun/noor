import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/l10n/strings_bn.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/utils/bn_digits.dart';
import '../session/session_complete_screen.dart';
import 'quiz_provider.dart';

/// Route-argument bundle for [AppRoutes.quiz] (see app_router.dart).
///
/// `newLearned` isn't carried here — it's always `quizWords.length`, since
/// a quiz session is defined as running over exactly the words flashcard
/// just taught (see quiz_provider.dart's own doc comment), so threading a
/// second, always-equal count would just be redundant state to keep in
/// sync. `flashcardElapsedSeconds` genuinely can't be derived here, so it
/// is threaded through explicitly for the eventual logSession() call.
/// `coverageBeforeSession` is likewise threaded through unchanged (a
/// pre-session snapshot captured by FlashcardScreen — see its own doc
/// comment) — Session Complete's animated counter needs it, and nothing
/// between here and there can recompute it after the fact.
class QuizScreenArgs {
  const QuizScreenArgs({
    required this.quizWords,
    required this.flashcardElapsedSeconds,
    required this.coverageBeforeSession,
  });

  final List<Word> quizWords;
  final int flashcardElapsedSeconds;
  final double coverageBeforeSession;
}

class QuizScreen extends ConsumerWidget {
  const QuizScreen({
    super.key,
    required this.quizWords,
    required this.flashcardElapsedSeconds,
    required this.coverageBeforeSession,
  });

  final List<Word> quizWords;

  /// Elapsed seconds from the flashcard portion of this session — see
  /// TRACKER Sprint 1.3 for why this is folded into the session's
  /// `secondsSpent` rather than also measuring quiz time separately.
  final int flashcardElapsedSeconds;

  /// Pre-session coverage% snapshot, forwarded straight through to
  /// Session Complete — see [QuizScreenArgs]'s doc comment.
  final double coverageBeforeSession;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(quizSessionProvider(quizWords));
    final notifier = ref.read(quizSessionProvider(quizWords).notifier);

    // Session Complete is its own screen now (TRACKER Part B, item 05) —
    // navigate to it the moment the quiz transitions into its finished
    // state (the last question's "next" tap), rather than rendering
    // anything inline here. ref.listen (not a build-time check) is the
    // correct place for a one-shot side effect like a navigation push in
    // a ConsumerWidget — `previous?.finished` guards against firing again
    // on unrelated rebuilds once already finished.
    ref.listen<QuizState>(quizSessionProvider(quizWords), (previous, next) {
      if (next.finished && !(previous?.finished ?? false)) {
        Navigator.of(context).pushReplacementNamed(
          AppRoutes.sessionComplete,
          arguments: SessionCompleteArgs(
            newLearned: quizWords.length,
            correctCount: next.correctCount,
            totalQuestions: next.questions.length,
            flashcardElapsedSeconds: flashcardElapsedSeconds,
            coverageBeforeSession: coverageBeforeSession,
          ),
        );
      }
    });


    final noor = context.noor;
    return Scaffold(
      backgroundColor: noor.pageBg,
      body: SafeArea(
        child: (state.loading || state.finished)
            ? Center(child: CircularProgressIndicator(color: noor.teal))
            : _Question(state: state, notifier: notifier),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({required this.state, required this.notifier});

  final QuizState state;
  final QuizNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final noor = context.noor;
    final reduced = MediaQuery.of(context).disableAnimations;
    final question = state.currentQuestion!;
    final isMeaning = question.type == QuizQuestionType.meaningRecognition;
    final waiting = state.isConfident == null;
    final total = state.questions.length;
    final answerText = isMeaning
        ? question.word.banglaMeaning
        : question.word.arabic;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ProgressRow(
                  noor: noor,
                  current: state.currentIndex + 1,
                  total: total,
                  reduced: reduced,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ConfidenceChip(
                        key: const ValueKey('confidence_yes'),
                        noor: noor,
                        label: S.confident,
                        selected: state.isConfident == true,
                        onTap: () => notifier.setConfidence(true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ConfidenceChip(
                        key: const ValueKey('confidence_no'),
                        noor: noor,
                        label: S.notConfident,
                        selected: state.isConfident == false,
                        onTap: () => notifier.setConfidence(false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _QuestionCard(
                  noor: noor,
                  question: question,
                  isMeaning: isMeaning,
                ),
                const SizedBox(height: 12),
                // Reads as "waiting", not broken, until a confidence chip
                // is chosen (the provider's §4.5 metacognition gate).
                AnimatedOpacity(
                  key: const ValueKey('quiz_options_block'),
                  opacity: waiting ? 0.4 : 1,
                  duration: reduced
                      ? Duration.zero
                      : const Duration(milliseconds: 250),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < question.options.length; i++) ...[
                        _OptionCard(
                          key: ValueKey('option_${question.options[i].id}'),
                          noor: noor,
                          word: question.options[i],
                          isMeaning: isMeaning,
                          phase: _phaseFor(state, question, i),
                          onTap: waiting || state.answered
                              ? null
                              : () => notifier.selectOption(i),
                        ),
                        if (i != question.options.length - 1)
                          const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
                if (state.answered && state.lastCorrect == false) ...[
                  const SizedBox(height: 12),
                  _HintCard(
                    noor: noor,
                    hook: question.word.hookFactBn,
                    answerText: answerText,
                    answerIsArabic: !isMeaning,
                  ),
                ],
              ],
            ),
          ),
        ),
        // Action pinned below the scrolling content so Submit / Next never
        // slide off-screen on short phones, however tall the hint card is.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: state.answered
              ? ElevatedButton(
                  key: const ValueKey('next'),
                  onPressed: notifier.next,
                  child: const Text(S.nextQuestion),
                )
              : ElevatedButton(
                  key: const ValueKey('submit'),
                  onPressed: state.canSubmit ? notifier.submit : null,
                  child: const Text(S.submit),
                ),
        ),
      ],
    );
  }

  _OptionPhase _phaseFor(QuizState state, QuizQuestion question, int i) {
    final isCorrectOption = question.options[i].id == question.word.id;
    if (state.answered) {
      if (isCorrectOption) return _OptionPhase.correct;
      if (state.selectedOption == i) return _OptionPhase.wrongPick;
      return _OptionPhase.other;
    }
    return state.selectedOption == i
        ? _OptionPhase.selected
        : _OptionPhase.normal;
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.noor,
    required this.current,
    required this.total,
    required this.reduced,
  });

  final NoorColors noor;
  final int current;
  final int total;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final fraction = total == 0 ? 0.0 : (current / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${S.questionOf} ${toBn(current)}/${toBn(total)}',
          style: AppTextStyles.bnCaption.colored(noor.caption),
        ),
        const SizedBox(height: 8),
        // Brand gold is a FILL here (never text); track is the theme border.
        Container(
          key: const ValueKey('quiz_progress_track'),
          height: 6,
          decoration: BoxDecoration(
            color: noor.cardBorder,
            borderRadius: BorderRadius.circular(999),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) => Align(
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                key: const ValueKey('quiz_progress_fill'),
                duration:
                    reduced ? Duration.zero : const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                width: constraints.maxWidth * fraction,
                height: 6,
                decoration: BoxDecoration(
                  color: noor.gold,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfidenceChip extends StatelessWidget {
  const _ConfidenceChip({
    super.key,
    required this.noor,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final NoorColors noor;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final onTeal = Theme.of(context).colorScheme.onPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? noor.teal : noor.cardBg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? noor.teal : noor.cardBorder,
              width: selected ? 2 : 1,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.bnBody
                .colored(selected ? onTeal : noor.headingText)
                .weighted(FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.noor,
    required this.question,
    required this.isMeaning,
  });

  final NoorColors noor;
  final QuizQuestion question;
  final bool isMeaning;

  @override
  Widget build(BuildContext context) {
    // The gold corner flourish from the design is deliberately omitted:
    // lib/shared/widgets/corner_flourish.dart is still an empty (0-byte)
    // stub, and a throwaway version would just be redone later.
    return Container(
      key: const ValueKey('quiz_question_card'),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: noor.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: noor.cardBorder, width: 1),
      ),
      child: Column(
        children: [
          if (isMeaning)
            Text(
              question.word.arabic,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.arabicHero
                  .copyWith(height: 1.5)
                  .colored(noor.headingText),
            )
          else
            Text(
              question.word.banglaMeaning,
              textAlign: TextAlign.center,
              style: AppTextStyles.bnHeading.colored(noor.headingText),
            ),
          const SizedBox(height: 2),
          Text(
            isMeaning ? S.meaningQuestion : S.wordQuestion,
            textAlign: TextAlign.center,
            style: AppTextStyles.bnCaption.colored(noor.caption),
          ),
        ],
      ),
    );
  }
}

enum _OptionPhase { normal, selected, correct, wrongPick, other }

class _OptionCard extends StatefulWidget {
  const _OptionCard({
    super.key,
    required this.noor,
    required this.word,
    required this.isMeaning,
    required this.phase,
    required this.onTap,
  });

  final NoorColors noor;
  final Word word;
  final bool isMeaning;
  final _OptionPhase phase;
  final VoidCallback? onTap;

  @override
  State<_OptionCard> createState() => _OptionCardState();
}

class _OptionCardState extends State<_OptionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this);

  @override
  void didUpdateWidget(covariant _OptionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.phase == oldWidget.phase) return;
    if (MediaQuery.of(context).disableAnimations) return;
    if (widget.phase == _OptionPhase.correct) {
      _controller.duration = const Duration(milliseconds: 350);
      _controller.forward(from: 0);
    } else if (widget.phase == _OptionPhase.wrongPick) {
      _controller.duration = const Duration(milliseconds: 300);
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final noor = widget.noor;
    final phase = widget.phase;

    Color fill = noor.cardBg;
    Color borderColor = noor.cardBorder;
    double borderWidth = 1;
    switch (phase) {
      case _OptionPhase.selected:
        fill = Color.alphaBlend(noor.teal.withValues(alpha: 0.10), noor.cardBg);
        borderColor = noor.teal;
        borderWidth = 2;
      case _OptionPhase.correct:
        fill = Color.alphaBlend(noor.sage.withValues(alpha: 0.12), noor.cardBg);
        borderColor = noor.sage;
        borderWidth = 2;
      case _OptionPhase.wrongPick:
        // Neutral, not red — a heavier outline, no fill.
        borderColor = noor.headingText;
        borderWidth = 2.5;
      case _OptionPhase.normal:
      case _OptionPhase.other:
        break;
    }

    final text = widget.isMeaning ? widget.word.banglaMeaning : widget.word.arabic;
    final label = widget.isMeaning
        ? AppTextStyles.bnBody.colored(noor.headingText)
        : AppTextStyles.arabicInline
            .copyWith(height: 1.5)
            .colored(noor.headingText);

    final card = Container(
      key: ValueKey('option_card_${widget.word.id}'),
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 18 - borderWidth,
        vertical: 12 - borderWidth,
      ),
      decoration: BoxDecoration(
        color: phase == _OptionPhase.wrongPick ? null : fill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              textAlign: widget.isMeaning ? TextAlign.start : TextAlign.center,
              textDirection:
                  widget.isMeaning ? TextDirection.ltr : TextDirection.rtl,
              style: label,
            ),
          ),
          if (phase == _OptionPhase.correct) ...[
            const SizedBox(width: 8),
            Text(
              S.correct,
              style: AppTextStyles.bnCaption
                  .colored(noor.headingText)
                  .weighted(FontWeight.w600),
            ),
          ],
        ],
      ),
    );

    return AnimatedBuilder(
      animation: _controller,
      child: TextButton(
        onPressed: widget.onTap,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: card,
      ),
      builder: (context, child) {
        final t = _controller.value;
        if (phase == _OptionPhase.correct) {
          return Transform.scale(
            key: ValueKey('option_fx_${widget.word.id}'),
            scale: 1 + 0.02 * sin(t * pi),
            child: child,
          );
        }
        if (phase == _OptionPhase.wrongPick) {
          return Transform.translate(
            key: ValueKey('option_fx_${widget.word.id}'),
            offset: Offset(4 * sin(t * pi * 4) * (1 - t), 0),
            child: child,
          );
        }
        return child!;
      },
    );
  }
}

class _HintCard extends StatelessWidget {
  const _HintCard({
    required this.noor,
    required this.hook,
    required this.answerText,
    required this.answerIsArabic,
  });

  final NoorColors noor;
  final String? hook;
  final String answerText;
  final bool answerIsArabic;

  @override
  Widget build(BuildContext context) {
    final hookText = hook?.trim();
    final hasHook = hookText != null && hookText.isNotEmpty;

    return Container(
      key: const ValueKey('quiz_hint_card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: noor.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: noor.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasHook) ...[
            Text(
              S.memoryHint,
              style: AppTextStyles.bnCaption
                  .colored(noor.goldText)
                  .weighted(FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              hookText,
              style: AppTextStyles.bnBody.colored(noor.headingText),
            ),
          ] else
            Text.rich(
              TextSpan(
                style: AppTextStyles.bnBody.colored(noor.headingText),
                children: [
                  const TextSpan(text: '${S.wrongCorrectWas} '),
                  TextSpan(
                    text: answerText,
                    style: answerIsArabic
                        ? AppTextStyles.arabicInline.colored(noor.headingText)
                        : null,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
