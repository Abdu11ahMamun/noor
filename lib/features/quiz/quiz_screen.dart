// ── DELIBERATELY UNSTYLED DEV SCREEN ──────────────────────────────────────
// This screen exists only to prove quiz_provider logic works via manual
// testing and widget tests. It uses plain default Material widgets on
// purpose so it is obviously a placeholder. It will be completely rebuilt
// visually in the M3 design pass (sage/shake feedback, মাখতুতা styling,
// hook-fact on wrong answers, etc.) — do not polish it before then.
// ──────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/badges/badge_definitions.dart';
import '../../core/database/app_database.dart';
import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/badges_repository.dart';
import '../../core/repositories/names_repository.dart';
import '../../core/repositories/refrains_repository.dart';
import '../../core/repositories/sessions_repository.dart';
import '../../core/repositories/surahs_repository.dart';
import '../../core/repositories/words_repository.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/bn_digits.dart';
import 'quiz_provider.dart';

/// Route-argument bundle for [AppRoutes.quiz] (see app_router.dart).
///
/// `newLearned` isn't carried here — it's always `quizWords.length`, since
/// a quiz session is defined as running over exactly the words flashcard
/// just taught (see quiz_provider.dart's own doc comment), so threading a
/// second, always-equal count would just be redundant state to keep in
/// sync. `flashcardElapsedSeconds` genuinely can't be derived here, so it
/// is threaded through explicitly for the eventual logSession() call.
class QuizScreenArgs {
  const QuizScreenArgs({
    required this.quizWords,
    required this.flashcardElapsedSeconds,
  });

  final List<Word> quizWords;
  final int flashcardElapsedSeconds;
}

class QuizScreen extends ConsumerWidget {
  const QuizScreen({
    super.key,
    required this.quizWords,
    required this.flashcardElapsedSeconds,
  });

  final List<Word> quizWords;

  /// Elapsed seconds from the flashcard portion of this session — see
  /// TRACKER Sprint 1.3 for why this is folded into the session's
  /// `secondsSpent` rather than also measuring quiz time separately.
  final int flashcardElapsedSeconds;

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
            return _Finished(
              state: state,
              newLearned: quizWords.length,
              flashcardElapsedSeconds: flashcardElapsedSeconds,
            );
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

class _Finished extends ConsumerStatefulWidget {
  const _Finished({
    required this.state,
    required this.newLearned,
    required this.flashcardElapsedSeconds,
  });

  final QuizState state;
  final int newLearned;
  final int flashcardElapsedSeconds;

  @override
  ConsumerState<_Finished> createState() => _FinishedState();
}

class _FinishedState extends ConsumerState<_Finished> {
  // Same single-fire idiom as flashcard_screen.dart's _completed guard: a
  // boolean checked-then-set before the irreversible action, so a rapid
  // double-tap can't log two session rows. Also disables the button once
  // set, which flashcard's own version doesn't need (its trigger isn't a
  // button tap that could be double-tapped the same way).
  bool _finishing = false;

  Future<void> _finishSession() async {
    if (_finishing) return;
    setState(() => _finishing = true);

    // reviewsDone/quizCorrect/quizTotal come straight from the provider's
    // own tracked state — not recomputed here. secondsSpent folds in only
    // the flashcard portion (see TRACKER Sprint 1.3 note on why quiz's own
    // elapsed time isn't separately measured yet).
    await ref.read(sessionsRepositoryProvider).logSession(
          date: DateTime.now(),
          newLearned: widget.newLearned,
          reviewsDone: widget.state.totalAnswered,
          quizCorrect: widget.state.correctCount,
          quizTotal: widget.state.questions.length,
          secondsSpent: widget.flashcardElapsedSeconds,
        );
    if (!mounted) return;

    // Badge-award checks hook in right after the same logSession() call
    // that already exists (TRACKER Sprint 1.3) — not a new trigger point.
    final newlyEarned =
        await ref.read(badgesRepositoryProvider).checkAndAwardEligibleBadges(
              wordsRepo: ref.read(wordsRepositoryProvider),
              sessionsRepo: ref.read(sessionsRepositoryProvider),
              surahsRepo: ref.read(surahsRepositoryProvider),
              namesRepo: ref.read(namesRepositoryProvider),
              refrainsRepo: ref.read(refrainsRepositoryProvider),
            );

    // One ceremony dialog per newly-earned badge, sequential (awaited one
    // at a time) rather than stacked — minimal for this chunk, no ember
    // particles yet (that's later design polish).
    for (final badgeId in newlyEarned) {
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

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  BadgeDefinition? _findBadge(String id) {
    for (final badge in allBadges) {
      if (badge.id == id) return badge;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Positive framing only — never "X wrong" (master spec §4.5).
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(S.quizDone),
          const SizedBox(height: 8),
          Text('${toBn(widget.state.correctCount)}${S.wordsStrengthened}'),
          const SizedBox(height: 16),
          ElevatedButton(
            key: const ValueKey('quiz_finish'),
            onPressed: _finishing ? null : _finishSession,
            child: Text(S.goHome),
          ),
        ],
      ),
    );
  }
}
