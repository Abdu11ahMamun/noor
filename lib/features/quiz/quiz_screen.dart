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
import '../../core/utils/bn_digits.dart';
import 'quiz_provider.dart';

class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key, required this.quizWords});

  final List<Word> quizWords;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(quizSessionProvider(quizWords));
    final notifier = ref.read(quizSessionProvider(quizWords).notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz (dev)')),
      body: Builder(
        builder: (context) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.finished) {
            return _Finished(state: state);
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

class _Finished extends StatelessWidget {
  const _Finished({required this.state});

  final QuizState state;

  @override
  Widget build(BuildContext context) {
    // Positive framing only — never "X wrong" (master spec §4.5).
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(S.quizDone),
          const SizedBox(height: 8),
          Text('${toBn(state.correctCount)}${S.wordsStrengthened}'),
        ],
      ),
    );
  }
}
