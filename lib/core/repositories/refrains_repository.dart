import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';

class RefrainsRepository {
  RefrainsRepository(this._db);

  final AppDatabase _db;

  Future<List<RefrainGroup>> getAllGroups() {
    return (_db.select(_db.refrainGroups)
          ..orderBy([(g) => OrderingTerm.asc(g.sort)]))
        .get();
  }

  /// Ordered by id — the table has no per-refrain sort column, and
  /// insertion order (seed_refrains.dart lists each group's refrains in
  /// the source's own intended reading order) is otherwise lost without
  /// an explicit orderBy.
  Future<List<Refrain>> getRefrainsByGroup(int groupId) {
    return (_db.select(_db.refrains)
          ..where((r) => r.groupId.equals(groupId))
          ..orderBy([(r) => OrderingTerm.asc(r.id)]))
        .get();
  }

  Future<Refrain?> getRefrainById(int id) {
    return (_db.select(_db.refrains)..where((r) => r.id.equals(id)))
        .getSingleOrNull();
  }

  Future<List<Refrain>> getAllRefrains() {
    return _db.select(_db.refrains).get();
  }

  /// Refrains in [groupId] with a learned (bucket >= 2) `r:` review row —
  /// the Refrains Hub group card's numerator (TRACKER Sprint 4.2).
  Future<int> getGroupLearnedCount(int groupId) async {
    final refrainIds =
        (await getRefrainsByGroup(groupId)).map((r) => r.id).toSet();
    final rows = await (_db.select(
      _db.reviews,
    )..where((r) => r.bucket.isBiggerOrEqualValue(2))).get();

    var count = 0;
    for (final row in rows) {
      if (!row.wordRef.startsWith('r:')) continue;
      final id = int.tryParse(row.wordRef.substring(2));
      if (id != null && refrainIds.contains(id)) count++;
    }
    return count;
  }

  /// Total refrains in [groupId] — the Refrains Hub group card's
  /// denominator.
  Future<int> getGroupTotalCount(int groupId) async =>
      (await getRefrainsByGroup(groupId)).length;

  /// Words linked to [refrainId] via a substring match of each seeded
  /// vocab word's bare Arabic form against the refrain's Arabic phrase.
  ///
  /// There is no real join table or foreign key connecting refrains to
  /// individual vocab words (confirmed against both the schema and
  /// seed_refrains.dart — the source data doesn't encode this
  /// relationship at all). This mirrors the same best-effort substring-
  /// match approach already accepted elsewhere in this codebase (see
  /// seed_ayahs.dart's documented caveat on flashcard_screen.dart's ayah
  /// highlighting): a vocab word's bare/lemma Arabic form won't match a
  /// grammatically-inflected form that appears in the refrain's actual
  /// text, so this can under-match — it is a heuristic, not a verified
  /// data link. It also can't over-match short common function words
  /// coincidentally being substrings, since the seeded vocab word list
  /// itself is deliberately mostly content words.
  Future<List<Word>> getLinkedWordsForRefrain(int refrainId) async {
    final refrain = await getRefrainById(refrainId);
    if (refrain == null) return [];

    final allWords = await _db.select(_db.words).get();
    return [
      for (final word in allWords)
        if (refrain.arabic.contains(word.arabic)) word,
    ];
  }

  /// Total seeded refrains — the Learn Hub segment card's denominator
  /// (TRACKER Sprint 4.1).
  Future<int> getTotalRefrainCount() async =>
      (await getAllRefrains()).length;

  /// Count of learned refrains (bucket >= 2, `r:` refs only).
  Future<int> getLearnedRefrainCount() async {
    final rows = await (_db.select(
      _db.reviews,
    )..where((r) => r.bucket.isBiggerOrEqualValue(2))).get();

    var count = 0;
    for (final row in rows) {
      if (!row.wordRef.startsWith('r:')) continue;
      if (int.tryParse(row.wordRef.substring(2)) != null) count++;
    }
    return count;
  }
}

final refrainsRepositoryProvider = Provider<RefrainsRepository>(
  (ref) => RefrainsRepository(ref.watch(databaseProvider)),
);
