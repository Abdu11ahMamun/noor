// ── DELIBERATELY UNSTYLED DEV SCREEN ──────────────────────────────────────
// This screen exists only to prove quiz_provider logic works via manual
// testing and widget tests. It uses plain default Material widgets on
// purpose so it is obviously a placeholder. It will be completely rebuilt
// visually in the M3 design pass (sage/shake feedback, মাখতুতা styling,
// hook-fact on wrong answers, etc.) — do not polish it before then.
// ──────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/l10n/strings_bn.dart';
import '../../core/router/app_router.dart';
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

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz (dev)')),
      body: Builder(
        builder: (context) {
          if (state.loading || state.finished) {
            return const Center(child: CircularProgressIndicator());
          }
          return _Question(state: state, notifier: notifier);
        },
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
    final question = state.currentQuestion!;
    final isMeaning = question.type == QuizQuestionType.meaningRecognition;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '${S.questionOf} ${toBn(state.currentIndex + 1)}/'
          '${toBn(state.questions.length)}',
        ),
        const SizedBox(height: 8),
        Text(isMeaning ? S.meaningQuestion : S.wordQuestion),
        const SizedBox(height: 8),
        Text(
          isMeaning ? question.word.arabic : question.word.banglaMeaning,
          style: const TextStyle(fontSize: 28),
          textAlign: TextAlign.center,
        ),
        const Divider(),
        Row(
          children: [
            TextButton(
              key: const ValueKey('confidence_yes'),
              onPressed: () => notifier.setConfidence(true),
              child: Text(
                state.isConfident == true ? '● ${S.confident}' : S.confident,
              ),
            ),
            TextButton(
              key: const ValueKey('confidence_no'),
              onPressed: () => notifier.setConfidence(false),
              child: Text(
                state.isConfident == false
                    ? '● ${S.notConfident}'
                    : S.notConfident,
              ),
            ),
          ],
        ),
        const Divider(),
        for (var i = 0; i < question.options.length; i++)
          TextButton(
            key: ValueKey('option_${question.options[i].id}'),
            // Options unlock only after the confidence tap (§4.5 gate).
            onPressed:
                state.isConfident == null ? null : () => notifier.selectOption(i),
            child: Text(
              (state.selectedOption == i ? '▸ ' : '') +
                  (isMeaning
                      ? question.options[i].banglaMeaning
                      : question.options[i].arabic),
            ),
          ),
        const SizedBox(height: 16),
        if (!state.answered)
          ElevatedButton(
            key: const ValueKey('submit'),
            onPressed: state.canSubmit ? notifier.submit : null,
            child: Text(S.submit),
          )
        else ...[
          Text(
            state.lastCorrect!
                ? S.correct
                : '${S.wrongCorrectWas} ${isMeaning ? question.word.banglaMeaning : question.word.arabic}',
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            key: const ValueKey('next'),
            onPressed: notifier.next,
            child: Text(S.nextQuestion),
          ),
        ],
      ],
    );
  }
}
