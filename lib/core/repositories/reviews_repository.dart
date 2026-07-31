import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';
import 'words_repository.dart';

/// How the user rated a word right after first learning it (flashcard
/// stage 5: কঠিন / মোটামুটি / সহজ). Sets the STARTING bucket only.
enum InitialConfidence { hard, okay, easy }

/// How a review/quiz answer went for an already-learned word
/// (আবার / কঠিন / ঠিক আছে / সহজ).
enum ReviewRating { again, hard, good, easy }

/// Leitner-6 spaced-repetition engine (master spec §4.4, TRACKER C.4).
///
/// Buckets: 1 → 10 min, 2 → 1 day, 3 → 3 days, 4 → 7 days, 5 → 21 days,
/// 6 ("M", mastered) → 60 days maintenance.
///
/// word_ref format (TRACKER C.1): `w:<id>` words, `r:<id>` refrains,
/// `n:<id>` names.
class ReviewsRepository {
  ReviewsRepository(this._db);

  final AppDatabase _db;

  /// Bucket "M" — mastered, 60-day maintenance interval.
  static const int masteredBucket = 6;

  /// Daily review cap (master spec §4.4): overflow rolls to tomorrow,
  /// oldest-due first — prevents an avalanche after a break.
  static const int dailyReviewCap = 25;

  static const Map<int, Duration> bucketIntervals = {
    1: Duration(minutes: 10),
    2: Duration(days: 1),
    3: Duration(days: 3),
    4: Duration(days: 7),
    5: Duration(days: 21),
    masteredBucket: Duration(days: 60),
  };

  /// Called once, right after flashcard stage 5. Sets the starting bucket:
  /// কঠিন → 1, মোটামুটি → 2, সহজ → 3.
  ///
  /// [now] is injectable for tests; defaults to the wall clock.
  Future<void> recordInitialLearning(
    String wordRef,
    InitialConfidence confidence, {
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    final bucket = switch (confidence) {
      InitialConfidence.hard => 1,
      InitialConfidence.okay => 2,
      InitialConfidence.easy => 3,
    };

    await _db.into(_db.reviews).insertOnConflictUpdate(
          ReviewsCompanion.insert(
            wordRef: wordRef,
            bucket: bucket,
            lastReviewedAt: at,
            nextDueAt: at.add(bucketIntervals[bucket]!),
            totalReviews: const Value(1),
            totalLapses: const Value(0),
          ),
        );
  }

  /// Called whenever an already-learned word is tested again (review queue
  /// or quiz).
  ///
  /// Transitions:
  /// - again → bucket 1 (lapse)
  /// - hard  → same bucket, next interval × 0.6
  /// - good  → +1 (capped at M)
  /// - easy  → +2 (capped at M)
  /// - correct while "নিশ্চিত না" ([wasConfident] == false) → the increase is
  ///   capped at +1 regardless of rating: guessed-right is not known.
  Future<void> recordReviewAnswer(
    String wordRef,
    ReviewRating rating, {
    required bool wasConfident,
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    final existing = await (_db.select(
      _db.reviews,
    )..where((r) => r.wordRef.equals(wordRef))).getSingleOrNull();

    // Defensive baseline: the flow guarantees recordInitialLearning ran
    // first, but if a ref arrives unseen, treat it as bucket 1 history.
    final currentBucket = existing?.bucket ?? 1;

    final int newBucket;
    final Duration nextInterval;
    switch (rating) {
      case ReviewRating.again:
        newBucket = 1;
        nextInterval = bucketIntervals[1]!;
      case ReviewRating.hard:
        newBucket = currentBucket;
        nextInterval = bucketIntervals[currentBucket]! * 0.6;
      case ReviewRating.good:
      case ReviewRating.easy:
        var increase = rating == ReviewRating.easy ? 2 : 1;
        if (!wasConfident && increase > 1) increase = 1;
        newBucket = (currentBucket + increase).clamp(1, masteredBucket);
        nextInterval = bucketIntervals[newBucket]!;
    }

    await _db.into(_db.reviews).insertOnConflictUpdate(
          ReviewsCompanion.insert(
            wordRef: wordRef,
            bucket: newBucket,
            lastReviewedAt: at,
            nextDueAt: at.add(nextInterval),
            totalReviews: Value((existing?.totalReviews ?? 0) + 1),
            totalLapses: Value(
              (existing?.totalLapses ?? 0) +
                  (rating == ReviewRating.again ? 1 : 0),
            ),
          ),
        );
  }

  /// Everything due at [now], oldest first, capped at [dailyReviewCap].
  Future<List<Review>> getDueReviews(DateTime now) {
    return (_db.select(_db.reviews)
          ..where((r) => r.nextDueAt.isSmallerOrEqualValue(now))
          ..orderBy([(r) => OrderingTerm.asc(r.nextDueAt)])
          ..limit(dailyReviewCap))
        .get();
  }

  /// Uncapped count of due reviews (badge/UI use).
  Future<int> getReviewQueueCount({DateTime? now}) async {
    final at = now ?? DateTime.now();
    final countExp = _db.reviews.wordRef.count();
    final query = _db.selectOnly(_db.reviews)
      ..addColumns([countExp])
      ..where(_db.reviews.nextDueAt.isSmallerOrEqualValue(at));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<Review?> getReview(String wordRef) {
    return (_db.select(_db.reviews)
          ..where((r) => r.wordRef.equals(wordRef)))
        .getSingleOrNull();
  }

  /// All learned word refs (any bucket) — used by the quiz to prefer
  /// previously-seen words as distractors.
  Future<Set<String>> getAllReviewedRefs() async {
    final rows = await _db.select(_db.reviews).get();
    return rows.map((r) => r.wordRef).toSet();
  }

  /// Sum of `occurrenceCount` for every word "learned" for coverage
  /// purposes — bucket >= 2 (bucket 1 is brand-new/just-lapsed, not yet
  /// counted). Only `w:<id>` refs count toward Quran word coverage;
  /// refrains (`r:`) and names (`n:`) are skipped. Used by the home
  /// screen's coverage meter (TRACKER C.3).
  Future<int> getLearnedOccurrenceSum(WordsRepository wordsRepo) async {
    final rows = await (_db.select(
      _db.reviews,
    )..where((r) => r.bucket.isBiggerOrEqualValue(2))).get();

    var sum = 0;
    for (final row in rows) {
      if (!row.wordRef.startsWith('w:')) continue;
      final id = int.tryParse(row.wordRef.substring(2));
      if (id == null) continue;
      final word = await wordsRepo.getWordById(id);
      if (word != null) sum += word.occurrenceCount;
    }
    return sum;
  }
}

final reviewsRepositoryProvider = Provider<ReviewsRepository>(
  (ref) => ReviewsRepository(ref.watch(databaseProvider)),
);
