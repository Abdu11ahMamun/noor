import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/repositories/reviews_repository.dart';
import '../../core/repositories/words_repository.dart';

/// One word's presentation data for the universal Word Detail sheet
/// (used by Surah Reader today, 99 Names and any future vocab browsing
/// UI later).
class WordDetailData {
  const WordDetailData({
    required this.word,
    required this.isKnown,
    required this.bucket,
    required this.gardenState,
  });

  final Word word;

  /// True iff a review row exists AND its bucket >= 2 — the same "known"
  /// definition used everywhere else in the app (Learn Hub, Surah Reader).
  final bool isKnown;

  /// Null if the word has never been attempted (no reviews row at all).
  final int? bucket;

  /// See [ReviewsRepository.classifyGardenState], or null if the word has
  /// never been attempted — a 4th case [GardenPreview]'s 3-state scheme
  /// doesn't need to cover, since that preview only ever samples rows
  /// that already exist, while a tapped word here might have none.
  final GardenState? gardenState;
}

/// Word Detail sheet's data (TRACKER: universal word detail chunk) — null
/// if [wordId] doesn't exist.
final wordDetailProvider =
    FutureProvider.autoDispose.family<WordDetailData?, int>((
  ref,
  wordId,
) async {
  final wordsRepo = ref.watch(wordsRepositoryProvider);
  final reviewsRepo = ref.watch(reviewsRepositoryProvider);

  final word = await wordsRepo.getWordById(wordId);
  if (word == null) return null;

  final review = await reviewsRepo.getReview('w:$wordId');

  return WordDetailData(
    word: word,
    isKnown: review != null && review.bucket >= 2,
    bucket: review?.bucket,
    gardenState:
        review == null ? null : reviewsRepo.classifyGardenState(review),
  );
});
