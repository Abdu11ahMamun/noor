import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/reviews_repository.dart';
import '../../core/repositories/words_repository.dart';
import '../quiz/quiz_provider.dart' show QuizQuestion, buildQuizQuestions;

/// Mirrors [QuizState]'s shape (progress/confidence-gate/answer flow) but
/// is a deliberately separate, smaller state — see daily_challenge_provider
/// doc comment on [DailyChallengeNotifier] for why this isn't literally
/// [QuizState] reused.
class DailyChallengeState {
  const DailyChallengeState({
    this.questions = const [],
    this.currentIndex = 0,
    this.isConfident,
    this.selectedOption,
    this.answered = false,
    this.lastCorrect,
    this.correctCount = 0,
    this.totalAnswered = 0,
    this.finished = false,
    this.loading = true,
  });

  final List<QuizQuestion> questions;
  final int currentIndex;
  final bool? isConfident;
  final int? selectedOption;
  final bool answered;
  final bool? lastCorrect;
  final int correctCount;
  final int totalAnswered;
  final bool finished;
  final bool loading;

  QuizQuestion? get currentQuestion =>
      loading || finished || questions.isEmpty ? null : questions[currentIndex];

  bool get canSubmit =>
      !loading &&
      !finished &&
      !answered &&
      isConfident != null &&
      selectedOption != null;

  DailyChallengeState copyWith({
    List<QuizQuestion>? questions,
    int? currentIndex,
    bool? isConfident,
    int? selectedOption,
    bool? answered,
    bool? lastCorrect,
    int? correctCount,
    int? totalAnswered,
    bool? finished,
    bool? loading,
    bool resetPerQuestion = false,
  }) {
    return DailyChallengeState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      isConfident: resetPerQuestion ? null : (isConfident ?? this.isConfident),
      selectedOption:
          resetPerQuestion ? null : (selectedOption ?? this.selectedOption),
      answered: resetPerQuestion ? false : (answered ?? this.answered),
      lastCorrect: resetPerQuestion ? null : (lastCorrect ?? this.lastCorrect),
      correctCount: correctCount ?? this.correctCount,
      totalAnswered: totalAnswered ?? this.totalAnswered,
      finished: finished ?? this.finished,
      loading: loading ?? this.loading,
    );
  }
}

/// Daily Challenge's question flow (TRACKER Sprint 6.3) — a quiz VARIANT,
/// not a second quiz engine. Question generation (the 2 question types,
/// distractor selection) calls the exact same [buildQuizQuestions] function
/// [QuizNotifier] uses, so the two can never drift out of sync.
///
/// What's deliberately NOT shared with [QuizNotifier]: the confidence-gate/
/// answer-flow state machine here is its own small copy rather than a
/// forced common base class, because the two notifiers' `submit()`
/// behavior is genuinely different in a way that matters — [QuizNotifier]
/// writes to the SRS via `recordReviewAnswer`; this one MUST NOT (Daily
/// Challenge is lightweight bonus practice, not a second review mechanism
/// competing with the Leitner schedule). Unifying ~15 lines of navigation
/// glue behind an abstraction just to avoid that duplication would be a
/// worse trade than the small, obvious copy.
class DailyChallengeNotifier extends StateNotifier<DailyChallengeState> {
  DailyChallengeNotifier({
    required WordsRepository wordsRepository,
    required ReviewsRepository reviewsRepository,
    DateTime? date,
    Random? random,
  })  : _wordsRepository = wordsRepository,
        _reviewsRepository = reviewsRepository,
        _date = date,
        _random = random ?? Random(),
        super(const DailyChallengeState()) {
    _init();
  }

  final WordsRepository _wordsRepository;
  final ReviewsRepository _reviewsRepository;
  final DateTime? _date;
  final Random _random;

  Future<void> _init() async {
    final words = await _wordsRepository.getDailyChallengeWords(date: _date);
    final allWords = await _wordsRepository.getAllWords();
    final seenRefs = await _reviewsRepository.getAllReviewedRefs();

    final questions = buildQuizQuestions(
      words: words,
      allWords: allWords,
      seenRefs: seenRefs,
      random: _random,
    );

    if (!mounted) return;
    state = state.copyWith(questions: questions, loading: false);
  }

  void setConfidence(bool confident) {
    if (state.answered || state.finished || state.loading) return;
    state = state.copyWith(isConfident: confident);
  }

  void selectOption(int index) {
    if (state.answered || state.finished || state.loading) return;
    state = state.copyWith(selectedOption: index);
  }

  /// Records the answer LOCALLY only — deliberately never calls
  /// [ReviewsRepository.recordReviewAnswer]. Daily Challenge answers must
  /// never alter any word's SRS bucket/next-due-date.
  void submit() {
    if (!state.canSubmit) return;
    final question = state.currentQuestion!;
    final correct =
        question.options[state.selectedOption!].id == question.word.id;

    state = state.copyWith(
      answered: true,
      lastCorrect: correct,
      correctCount: state.correctCount + (correct ? 1 : 0),
      totalAnswered: state.totalAnswered + 1,
    );
  }

  void next() {
    if (!state.answered || state.finished) return;
    if (state.currentIndex + 1 >= state.questions.length) {
      state = state.copyWith(finished: true, resetPerQuestion: true);
    } else {
      state = state.copyWith(
        currentIndex: state.currentIndex + 1,
        resetPerQuestion: true,
      );
    }
  }
}

final dailyChallengeProvider =
    StateNotifierProvider.autoDispose<DailyChallengeNotifier, DailyChallengeState>(
  (ref) => DailyChallengeNotifier(
    wordsRepository: ref.watch(wordsRepositoryProvider),
    reviewsRepository: ref.watch(reviewsRepositoryProvider),
  ),
);
