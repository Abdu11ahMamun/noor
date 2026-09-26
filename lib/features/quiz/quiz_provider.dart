import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/repositories/reviews_repository.dart';
import '../../core/repositories/words_repository.dart';

/// The two v1 question types (TRACKER Sprint 1.1). The other two from the
/// master spec (audio, ayah-blank) arrive with audio assets and ayah content.
enum QuizQuestionType {
  /// Arabic shown → pick the Bengali meaning (অর্থ চেনা).
  meaningRecognition,

  /// Bengali shown → pick the Arabic word (শব্দ চেনা).
  wordRecognition,
}

class QuizQuestion {
  const QuizQuestion({
    required this.word,
    required this.type,
    required this.options,
  });

  final Word word;
  final QuizQuestionType type;

  /// Exactly one option is [word]; the rest are distractors.
  final List<Word> options;
}

class QuizState {
  const QuizState({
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

  /// null until the user taps নিশ্চিত / নিশ্চিত না — answering is locked
  /// until this is set (metacognition gate, master spec §4.5).
  final bool? isConfident;

  final int? selectedOption;
  final bool answered;
  final bool? lastCorrect;

  /// For the session log only — never shown to the user as "X wrong".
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

  QuizState copyWith({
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
    return QuizState(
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

/// Question count offered as options per question (1 target + 3 distractors).
const int quizOptionCount = 4;

/// Builds one [QuizQuestion] per word in [words] — the SAME 2-question-type
/// alternation and distractor-selection rules used by both the regular
/// quiz and Daily Challenge (TRACKER Sprint 6.3). Pulled out as a pure,
/// synchronous function (no repository/async calls of its own) so both
/// callers share one implementation instead of two copies that could
/// silently drift apart.
///
/// Never repeats the same question type twice in a row for the same word
/// if it reappears in [words]. [allWords] is the full word pool to draw
/// distractors from; [seenRefs] marks which are already-reviewed (preferred
/// as distractors, since wrong options double as passive review exposure).
List<QuizQuestion> buildQuizQuestions({
  required List<Word> words,
  required List<Word> allWords,
  required Set<String> seenRefs,
  required Random random,
}) {
  final lastTypeByRef = <String, QuizQuestionType>{};
  final questions = <QuizQuestion>[];
  for (var i = 0; i < words.length; i++) {
    final word = words[i];
    final ref = 'w:${word.id}';
    var type = i.isEven
        ? QuizQuestionType.meaningRecognition
        : QuizQuestionType.wordRecognition;
    if (lastTypeByRef[ref] == type) {
      type = type == QuizQuestionType.meaningRecognition
          ? QuizQuestionType.wordRecognition
          : QuizQuestionType.meaningRecognition;
    }
    lastTypeByRef[ref] = type;

    questions.add(QuizQuestion(
      word: word,
      type: type,
      options: _buildOptions(word, allWords, seenRefs, random),
    ));
  }
  return questions;
}

/// 3 distractors from OTHER words, preferring already-seen words (wrong
/// options double as passive review exposure), topped up with unseen ones.
List<Word> _buildOptions(
  Word target,
  List<Word> allWords,
  Set<String> seenRefs,
  Random random,
) {
  final candidates = allWords.where((w) => w.id != target.id).toList();
  final seen = candidates.where((w) => seenRefs.contains('w:${w.id}')).toList()
    ..shuffle(random);
  final unseen = candidates.where((w) => !seenRefs.contains('w:${w.id}')).toList()
    ..shuffle(random);

  final distractors = [...seen, ...unseen].take(quizOptionCount - 1).toList();
  final options = [target, ...distractors]..shuffle(random);
  return options;
}

class QuizNotifier extends StateNotifier<QuizState> {
  QuizNotifier({
    required WordsRepository wordsRepository,
    required ReviewsRepository reviewsRepository,
    required List<Word> quizWords,
    Random? random,
  })  : _wordsRepository = wordsRepository,
        _reviewsRepository = reviewsRepository,
        _random = random ?? Random(),
        super(const QuizState()) {
    _init(quizWords);
  }

  final WordsRepository _wordsRepository;
  final ReviewsRepository _reviewsRepository;
  final Random _random;

  static const int optionCount = quizOptionCount;

  Future<void> _init(List<Word> quizWords) async {
    final allWords = await _wordsRepository.getAllWords();
    final seenRefs = await _reviewsRepository.getAllReviewedRefs();

    final questions = buildQuizQuestions(
      words: quizWords,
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

  /// Records the answer against the SRS. No-op unless the confidence gate
  /// has been passed and an option is selected.
  Future<void> submit() async {
    if (!state.canSubmit) return;
    final question = state.currentQuestion!;
    final wasConfident = state.isConfident!;
    final correct =
        question.options[state.selectedOption!].id == question.word.id;

    // Correct → good (bucket +1; the wasConfident flag lets the repository
    // apply the guessed-right cap). Wrong → again (bucket 1, lapse).
    await _reviewsRepository.recordReviewAnswer(
      'w:${question.word.id}',
      correct ? ReviewRating.good : ReviewRating.again,
      wasConfident: wasConfident,
    );

    if (!mounted) return;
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

/// One quiz session over the given words (passed in from flashcard
/// completion).
final quizSessionProvider = StateNotifierProvider.autoDispose
    .family<QuizNotifier, QuizState, List<Word>>(
  (ref, quizWords) => QuizNotifier(
    wordsRepository: ref.watch(wordsRepositoryProvider),
    reviewsRepository: ref.watch(reviewsRepositoryProvider),
    quizWords: quizWords,
  ),
);
