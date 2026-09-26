import 'dart:math';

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

  /// Up to [count] random learned words (bucket >= 2, `w:` refs only) — the
  /// Memory Match game's pair source (TRACKER Sprint 6.2). Same bucket>=2 +
  /// `w:` prefix parsing already established in [getLearnedWordCount], not
  /// reinvented. If fewer than [count] learned words exist, returns
  /// however many ARE available — never padded with unlearned words, never
  /// throws; the caller (the game screen) handles a smaller/empty game.
  Future<List<Word>> getRandomLearnedWords({int count = 6}) async {
    final rows = await (_db.select(
      _db.reviews,
    )..where((r) => r.bucket.isBiggerOrEqualValue(2))).get();

    final ids = <int>[];
    for (final row in rows) {
      if (!row.wordRef.startsWith('w:')) continue;
      final id = int.tryParse(row.wordRef.substring(2));
      if (id != null) ids.add(id);
    }

    final words = <Word>[];
    for (final id in ids) {
      final word = await getWordById(id);
      if (word != null) words.add(word);
    }

    words.shuffle(Random());
    return words.take(count).toList();
  }

  /// Up to [count] learned words (bucket >= 2, `w:` refs only) chosen
  /// DETERMINISTICALLY from [date] — the Daily Challenge game's question
  /// source (TRACKER Sprint 6.3). Same calendar day + same learned-word
  /// pool always produces the SAME selection (a `Random` seeded from the
  /// date's own integer encoding, NOT `DateTime.now()`, which would change
  /// on every call) — this is what makes the puzzle "of the day" rather
  /// than a fresh random draw each time it's opened, and what lets it work
  /// fully offline with no server-side puzzle fetch. Same bucket>=2 + `w:`
  /// prefix parsing as [getLearnedWordCount]/[getRandomLearnedWords], not
  /// reinvented. Fewer than [count] learned words → however many ARE
  /// available, never padded, never throws.
  Future<List<Word>> getDailyChallengeWords({
    DateTime? date,
    int count = 4,
  }) async {
    final d = date ?? DateTime.now();
    final seed = d.year * 10000 + d.month * 100 + d.day;
    final random = Random(seed);

    final rows = await (_db.select(
      _db.reviews,
    )..where((r) => r.bucket.isBiggerOrEqualValue(2))).get();

    final ids = <int>[];
    for (final row in rows) {
      if (!row.wordRef.startsWith('w:')) continue;
      final id = int.tryParse(row.wordRef.substring(2));
      if (id != null) ids.add(id);
    }
    // Sorted so the pre-shuffle order is deterministic on its own — a
    // plain unordered table scan isn't guaranteed stable across calls,
    // and determinism here must come from the seed, not incidental row
    // order.
    ids.sort();

    final words = <Word>[];
    for (final id in ids) {
      final word = await getWordById(id);
      if (word != null) words.add(word);
    }

    words.shuffle(random);
    return words.take(count).toList();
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
