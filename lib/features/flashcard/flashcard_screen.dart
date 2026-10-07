import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/reviews_repository.dart';
import '../../core/repositories/words_repository.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/utils/bn_digits.dart';
import '../../shared/widgets/gold_pill.dart';
import '../home/home_provider.dart' show totalCorpusOccurrences;
import '../quiz/quiz_screen.dart';

const _placeholderAyah = 'قُلْ هُوَ اللَّهُ أَحَدٌ';

final _dayWordsProvider =
    FutureProvider.autoDispose.family<List<Word>, int>((ref, day) {
  return ref.watch(wordsRepositoryProvider).getWordsForDay(day);
});

class FlashcardScreen extends ConsumerStatefulWidget {
  const FlashcardScreen({super.key, this.day = 1});

  /// Which content day's words to serve. Defaults to 1 to preserve every
  /// existing caller (Home's start button, onboarding) that still pushes
  /// [AppRoutes.flashcard] with no arguments — only the Day Path screen
  /// (TRACKER Sprint 3.4) threads a real day through, via route
  /// `arguments` (see [AppRouter.onGenerateRoute]'s flashcard case).
  final int day;

  @override
  ConsumerState<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends ConsumerState<FlashcardScreen> {
  // Set fresh at the top of every build() — every _buildXxx/_stageN helper
  // below is a private instance method called synchronously within that
  // same build(), so a plain field (not a constructor param threaded
  // through each one) is the least invasive way to make them all
  // theme-aware (Sprint 7.4 — this whole screen had NO brightness
  // awareness at all before; see docs/dark_mode_audit.md).
  late NoorColors _palette;

  int _wordIndex = 0;
  int _stage = 1;
  bool _stage4Ready = false;
  bool _completed = false;

  // Captured on first build for the session's secondsSpent — see
  // _onConfidence, where the session row is logged exactly once.
  final DateTime _sessionStartedAt = DateTime.now();

  // Kicked off in initState — i.e. before this session's own words get
  // any recordInitialLearning() calls — so this is a genuine "before"
  // snapshot of coverage%, not a value recomputed after the fact. Stored
  // as the Future itself (not an eagerly-awaited double) so the query
  // that PRODUCES it is guaranteed to have started at mount time
  // regardless of when the completion button later awaits it; whenever
  // that await resolves, it's still this exact early-started query's
  // result, never a fresh one.
  late final Future<double> _coverageBeforeSession;

  Future<double> _captureCoverageBeforeSession() async {
    final wordsRepo = ref.read(wordsRepositoryProvider);
    final reviewsRepo = ref.read(reviewsRepositoryProvider);
    final learnedOccurrences =
        await reviewsRepo.getLearnedOccurrenceSum(wordsRepo);
    return (learnedOccurrences / totalCorpusOccurrences) * 100;
  }

  @override
  void initState() {
    super.initState();
    _coverageBeforeSession = _captureCoverageBeforeSession();
  }

  void _goToStage(int stage) {
    setState(() {
      _stage = stage;
      if (stage == 4) {
        _stage4Ready = false;
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted && _stage == 4) setState(() => _stage4Ready = true);
        });
      }
    });
  }

  void _handleCtaTap() {
    if (_stage < 4) {
      _goToStage(_stage + 1);
    } else {
      _goToStage(5);
    }
  }

  Future<void> _onConfidence(
    Word word,
    InitialConfidence confidence,
    int wordCount,
  ) async {
    await ref
        .read(reviewsRepositoryProvider)
        .recordInitialLearning('w:${word.id}', confidence);
    if (!mounted) return;

    if (_wordIndex + 1 >= wordCount) {
      // The session row is no longer logged here — it now fires once the
      // QUIZ finishes (TRACKER Sprint 1.3), so reviewsDone/quizCorrect/
      // quizTotal reflect real numbers instead of hardcoded zeros.
      // Elapsed time is still tracked (_sessionStartedAt) and carried
      // forward into the quiz route's arguments.
      setState(() => _completed = true);
    } else {
      setState(() {
        _wordIndex++;
        _stage = 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    _palette = context.noor;
    final wordsAsync = ref.watch(_dayWordsProvider(widget.day));

    return Scaffold(
      backgroundColor: _palette.pageBg,
      body: SafeArea(
        child: wordsAsync.when(
          data: (words) {
            if (_completed) return _buildCompletion(context, words);
            if (words.isEmpty) {
              return Center(
                child: Text(
                  'আজকের কোনো শব্দ পাওয়া যায়নি',
                  style: AppTextStyles.bnBody.colored(_palette.headingText),
                ),
              );
            }
            final word = words[_wordIndex];
            return Center(child: _buildCard(word, words.length));
          },
          loading: () => Center(
            child: CircularProgressIndicator(color: _palette.teal),
          ),
          error: (error, stackTrace) => Center(
            child: Text(
              'ত্রুটি: $error',
              style: AppTextStyles.bnBody.colored(_palette.headingText),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(Word word, int wordCount) {
    return SingleChildScrollView(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _palette.cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _palette.cardBorder, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDots(),
            const SizedBox(height: 24),
            _buildStageContent(word),
            const SizedBox(height: 32),
            if (_stage <= 4)
              _buildCta(
                _ctaLabel(_stage),
                enabled: _stage != 4 || _stage4Ready,
                onTap: _handleCtaTap,
              ),
            if (_stage == 5) _buildConfidenceRow(word, wordCount),
          ],
        ),
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (i) {
        final stageNum = i + 1;
        final reached = stageNum <= _stage;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: reached ? _palette.teal : _palette.cardBorder,
          ),
        );
      }),
    );
  }

  String _ctaLabel(int stage) {
    switch (stage) {
      case 1:
        return S.seeWord;
      case 2:
        return S.seeInAyah;
      case 3:
        return S.sayInOwnWords;
      default:
        return S.understood;
    }
  }

  Widget _buildCta(
    String label, {
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return AnimatedOpacity(
      opacity: enabled ? 1 : 0,
      duration: const Duration(milliseconds: 400),
      child: IgnorePointer(
        ignoring: !enabled,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: enabled ? onTap : null,
            child: Text(label),
          ),
        ),
      ),
    );
  }

  Widget _buildStageContent(Word word) {
    switch (_stage) {
      case 1:
        return _stage1NumberHook(word);
      case 2:
        return _stage2Reveal(word);
      case 3:
        return _stage3Context(word);
      case 4:
        return _stage4SelfExplain();
      default:
        return _stage5Prompt();
    }
  }

  Widget _stage1NumberHook(Word word) {
    return Column(
      children: [
        Text(
          S.wordAppearedInQuran,
          textAlign: TextAlign.center,
          style: AppTextStyles.bnCaption.colored(_palette.caption),
        ),
        const SizedBox(height: 16),
        TweenAnimationBuilder<int>(
          key: ValueKey('count_${word.id}'),
          tween: IntTween(begin: 0, end: word.occurrenceCount),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOut,
          builder: (context, value, child) => Text(
            toBnFormatted(value),
            // Large numeral (40sp bold) on cardBg: brand gold (3.18:1) clears the
            // 3:1 large-text bar, so it deliberately keeps `gold`, not `goldText`.
            style: AppTextStyles.numeralDisplay.colored(_palette.gold),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          S.timesExclaim,
          textAlign: TextAlign.center,
          style: AppTextStyles.bnCaption.colored(_palette.caption),
        ),
      ],
    );
  }

  Widget _stage2Reveal(Word word) {
    final hasRoot = word.root != null && word.root != 'none';
    return Column(
      children: [
        // Audio button removed — will add when audio files are ready
        Text(
          word.arabic,
          style: AppTextStyles.arabicHero.colored(_palette.headingText),
        ),
        const SizedBox(height: 8),
        Text(
          word.transliteration,
          style: AppTextStyles.bnCaption.colored(_palette.caption),
        ),
        const SizedBox(height: 12),
        Text(
          word.banglaMeaning,
          style: AppTextStyles.bnHeading.colored(_palette.teal),
        ),
        const SizedBox(height: 4),
        Text(
          word.englishMeaning,
          style: AppTextStyles.bnCaption.colored(_palette.caption),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            if (hasRoot) GoldPill(text: word.root!),
            _Chip(palette: _palette, text: word.wordType),
          ],
        ),
      ],
    );
  }

  Widget _stage3Context(Word word) {
    return Column(
      children: [
        Text(
          S.usedInAyah,
          style: AppTextStyles.bnCaption.colored(_palette.goldText).weighted(FontWeight.w600),
        ),
        const SizedBox(height: 20),
        _highlightedAyah(word),
        const SizedBox(height: 16),
        Text(
          'বলুন, তিনিই আল্লাহ, এক ও অদ্বিতীয়।',
          textAlign: TextAlign.center,
          style: AppTextStyles.bnBody.colored(_palette.headingText),
        ),
        const SizedBox(height: 8),
        Text(
          'সূরা আল-ইখলাস, আয়াত ১',
          style: AppTextStyles.bnCaption.colored(_palette.rubric),
        ),
      ],
    );
  }

  Widget _highlightedAyah(Word word) {
    if (!_placeholderAyah.contains(word.arabic)) {
      return Text(
        _placeholderAyah,
        textAlign: TextAlign.center,
        style: AppTextStyles.arabicLarge.sized(28).colored(_palette.headingText),
      );
    }

    final parts = _placeholderAyah.split(word.arabic);
    final spans = <TextSpan>[];
    for (var i = 0; i < parts.length; i++) {
      spans.add(TextSpan(text: parts[i]));
      if (i != parts.length - 1) {
        spans.add(
          TextSpan(
            text: word.arabic,
            style: TextStyle(
              color: _palette.teal,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }
    }

    return Text.rich(
      TextSpan(
        style: AppTextStyles.arabicLarge.sized(28).colored(_palette.headingText),
        children: spans,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _stage4SelfExplain() {
    return Column(
      children: [
        Icon(Icons.edit_outlined, size: 48, color: _palette.gold),
        const SizedBox(height: 20),
        Text(
          S.selfExplainPrompt,
          textAlign: TextAlign.center,
          style: AppTextStyles.bnBody.colored(_palette.headingText),
        ),
        const SizedBox(height: 8),
        Text(
          S.selfExplainHint,
          textAlign: TextAlign.center,
          style: AppTextStyles.bnCaption.colored(_palette.caption),
        ),
      ],
    );
  }

  Widget _stage5Prompt() {
    return Text(
      S.confidencePrompt,
      textAlign: TextAlign.center,
      style: AppTextStyles.bnBody.colored(_palette.headingText),
    );
  }

  Widget _buildConfidenceRow(Word word, int wordCount) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Row(
        children: [
          Expanded(
            child: _ConfidenceButton(
              label: S.hard,
              color: _palette.rubric,
              onTap: () =>
                  _onConfidence(word, InitialConfidence.hard, wordCount),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ConfidenceButton(
              label: S.okay,
              color: _palette.gold,
              textColor: _palette.goldText,
              onTap: () =>
                  _onConfidence(word, InitialConfidence.okay, wordCount),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ConfidenceButton(
              label: S.easy,
              color: _palette.sage,
              onTap: () =>
                  _onConfidence(word, InitialConfidence.easy, wordCount),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletion(BuildContext context, List<Word> words) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'আজকের ৫টি শব্দ শেষ! ✦',
              textAlign: TextAlign.center,
              style: AppTextStyles.bnHeading.colored(_palette.teal),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final coverageBefore = await _coverageBeforeSession;
                  if (!context.mounted) return;
                  Navigator.of(context).pushReplacementNamed(
                    AppRoutes.quiz,
                    arguments: QuizScreenArgs(
                      quizWords: words,
                      flashcardElapsedSeconds: DateTime.now()
                          .difference(_sessionStartedAt)
                          .inSeconds,
                      coverageBeforeSession: coverageBefore,
                    ),
                  );
                },
                child: const Text(S.continueToQuiz),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.palette, required this.text});

  final NoorColors palette;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: palette.cardBorder,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: AppTextStyles.bnCaption.colored(palette.caption),
      ),
    );
  }
}

class _ConfidenceButton extends StatelessWidget {
  const _ConfidenceButton({
    required this.label,
    required this.color,
    this.textColor,
    required this.onTap,
  });

  final String label;

  /// Border + tinted fill.
  final Color color;

  /// Label color when it must differ from [color] (brand gold is a fill/
  /// border color only; its label uses `goldText`). Defaults to [color].
  final Color? textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.1),
          side: BorderSide(color: color, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.bnCaption.colored(textColor ?? color).weighted(FontWeight.w600).sized(14),
        ),
      ),
    );
  }
}