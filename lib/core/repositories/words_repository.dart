import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';

enum DayNodeState { completed, current, locked }

class WordsRepository {
  WordsRepository(this._db);

  final AppDatabase _db;

  Future<List<Word>> getWordsForDay(int day) {
    return (_db.select(_db.words)
          ..where((w) => w.dayNumber.equals(day))
          ..orderBy([(w) => OrderingTerm.asc(w.orderInDay)]))
        .get();
  }

  Future<Word?> getWordById(int id) {
    return (_db.select(_db.words)..where((w) => w.id.equals(id)))
        .getSingleOrNull();
  }

  Future<List<Word>> getAllWords() {
    return (_db.select(_db.words)
          ..orderBy([
            (w) => OrderingTerm.asc(w.dayNumber),
            (w) => OrderingTerm.asc(w.orderInDay),
          ]))
        .get();
  }

  /// "Which day is the user on" — feeds both the Home screen's Today's
  /// Lesson card and the Day Path screen's node states (TRACKER Sprint
  /// 3.4, see [getAllDayStates]). A day counts as attempted (see
  /// [isDayComplete]) once every one of its words has a reviews row — any
  /// bucket, including a lapsed bucket 1, since this only tracks "shown
  /// to the user," not "mastered."
  ///
  /// The current day is the first not-yet-attempted day, in ascending
  /// order. If every seeded day is fully attempted, stays on the last
  /// valid day rather than pointing past the end of seeded content. If no
  /// days are seeded at all, defaults to 1.
  Future<int> getCurrentDayNumber() async {
    final dayRows = await (_db.selectOnly(_db.words, distinct: true)
          ..addColumns([_db.words.dayNumber])
          ..orderBy([OrderingTerm.asc(_db.words.dayNumber)]))
        .get();
    final days = dayRows.map((r) => r.read(_db.words.dayNumber)!).toList();

    if (days.isEmpty) return 1;

    for (final day in days) {
      if (!await isDayComplete(day)) return day;
    }

    return days.last;
  }

  /// One [DayNodeState] per seeded day, 1..maxSeededDay in order, for the
  /// Day Path screen (TRACKER Sprint 3.4). Days before [getCurrentDayNumber]
  /// are complete by that method's own "first incomplete day" definition,
  /// so only the current-day boundary needs an explicit [isDayComplete]
  /// check — needed to correctly render the very last seeded day as
  /// `completed` (not an orphan `current`) once every day is done, since
  /// [getCurrentDayNumber] clamps to that last day rather than pointing
  /// past the end of seeded content.
  Future<List<DayNodeState>> getAllDayStates() async {
    final dayRows = await (_db.selectOnly(_db.words, distinct: true)
          ..addColumns([_db.words.dayNumber])
          ..orderBy([OrderingTerm.asc(_db.words.dayNumber)]))
        .get();
    final days = dayRows.map((r) => r.read(_db.words.dayNumber)!).toList();
    if (days.isEmpty) return [];

    final currentDay = await getCurrentDayNumber();
    final states = <DayNodeState>[];
    for (final day in days) {
      if (day < currentDay) {
        states.add(DayNodeState.completed);
      } else if (day == currentDay) {
        states.add(
          await isDayComplete(day)
              ? DayNodeState.completed
              : DayNodeState.current,
        );
      } else {
        states.add(DayNodeState.locked);
      }
    }
    return states;
  }

  /// Any one word from [candidateIds] that has a non-null `hookFactBn` —
  /// used by the Home screen's Daily Ayah Spark fallback (TRACKER Sprint
  /// 2.3) when no ayah currently qualifies. Null if none of the
  /// candidates has a hook fact, or if [candidateIds] is empty.
  Future<Word?> getAnyWordWithHookFact(Set<int> candidateIds) async {
    if (candidateIds.isEmpty) return null;
    return (_db.select(_db.words)
          ..where(
            (w) => w.id.isIn(candidateIds) & w.hookFactBn.isNotNull(),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  /// Count of learned words (bucket >= 2, `w:` refs only) for the Learn
  /// Hub's vocabulary progress count (TRACKER Sprint 4.1). Mirrors the
  /// same prefix-parsing approach as
  /// [ReviewsRepository.getLearnedOccurrenceSum]/`getLearnedWordIds`,
  /// just counting instead of summing/collecting — kept here rather than
  /// on ReviewsRepository per this chunk's explicit placement.
  Future<int> getLearnedWordCount() async {
    final rows = await (_db.select(
      _db.reviews,
    )..where((r) => r.bucket.isBiggerOrEqualValue(2))).get();

    var count = 0;
    for (final row in rows) {
      if (!row.wordRef.startsWith('w:')) continue;
      if (int.tryParse(row.wordRef.substring(2)) != null) count++;
    }
    return count;
  }

  /// Refrains unlock once the user has reached day 8 (master spec §5.1:
  /// "৭ম দিনের পর খুলবে" — unlocks after day 7 is complete).
  Future<bool> isRefrainsUnlocked() async => (await getCurrentDayNumber()) >= 8;

  /// Surahs unlock once the user has reached day 15 (master spec §5.1).
  Future<bool> isSurahsUnlocked() async => (await getCurrentDayNumber()) >= 15;

  /// True if every word in [day] has a reviews row (any bucket).
  /// "Attempted," not "mastered" — this only decides what to serve next.
  Future<bool> isDayComplete(int day) async {
    final dayWords = await getWordsForDay(day);
    if (dayWords.isEmpty) return false;

    for (final word in dayWords) {
      final review = await (_db.select(
        _db.reviews,
      )..where((r) => r.wordRef.equals('w:${word.id}'))).getSingleOrNull();
      if (review == null) return false;
    }
    return true;
  }
}

final wordsRepositoryProvider = Provider<WordsRepository>(
  (ref) => WordsRepository(ref.watch(databaseProvider)),
);
