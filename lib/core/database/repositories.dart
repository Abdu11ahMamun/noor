import 'package:drift/drift.dart';

import 'app_database.dart';

Future<String?> getSetting(AppDatabase db, String key) async {
  final row = await (db.select(
    db.settings,
  )..where((s) => s.key.equals(key))).getSingleOrNull();
  return row?.value;
}

Future<void> setSetting(AppDatabase db, String key, String value) async {
  await db
      .into(db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
}

Future<List<Word>> getWordsForDay(AppDatabase db, int day) {
  return (db.select(db.words)
        ..where((w) => w.dayNumber.equals(day))
        ..orderBy([(w) => OrderingTerm.asc(w.orderInDay)]))
      .get();
}

/// Maps a confidence bucket (1 = কঠিন, 2 = মোটামুটি, 3 = সহজ) to the next
/// review interval, following a simple spaced-repetition schedule.
const Map<int, Duration> _bucketIntervals = {
  1: Duration(days: 1),
  2: Duration(days: 3),
  3: Duration(days: 7),
};

Future<void> recordReview(
  AppDatabase db, {
  required String wordRef,
  required int bucket,
}) async {
  final existing = await (db.select(
    db.reviews,
  )..where((r) => r.wordRef.equals(wordRef))).getSingleOrNull();

  final now = DateTime.now();
  final nextDueAt = now.add(_bucketIntervals[bucket]!);

  await db
      .into(db.reviews)
      .insertOnConflictUpdate(
        ReviewsCompanion.insert(
          wordRef: wordRef,
          bucket: bucket,
          lastReviewedAt: now,
          nextDueAt: nextDueAt,
          totalReviews: Value((existing?.totalReviews ?? 0) + 1),
          totalLapses: Value(
            (existing?.totalLapses ?? 0) + (bucket == 1 ? 1 : 0),
          ),
        ),
      );
}
