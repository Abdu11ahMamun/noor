import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';

class NamesRepository {
  NamesRepository(this._db);

  final AppDatabase _db;

  Future<List<Name99>> getAllNames() {
    return (_db.select(_db.names99)
          ..orderBy([(n) => OrderingTerm.asc(n.position)]))
        .get();
  }

  Future<Name99?> getNameByPosition(int position) {
    return (_db.select(_db.names99)..where((n) => n.position.equals(position)))
        .getSingleOrNull();
  }

  /// Total seeded names — the Learn Hub segment card's denominator
  /// (TRACKER Sprint 4.1).
  Future<int> getTotalNameCount() async => (await getAllNames()).length;

  /// Count of learned names (bucket >= 2, `n:` refs only).
  Future<int> getLearnedNameCount() async {
    final rows = await (_db.select(
      _db.reviews,
    )..where((r) => r.bucket.isBiggerOrEqualValue(2))).get();

    var count = 0;
    for (final row in rows) {
      if (!row.wordRef.startsWith('n:')) continue;
      if (int.tryParse(row.wordRef.substring(2)) != null) count++;
    }
    return count;
  }

  /// The "current" tasbih bead — the lowest [Name99.position] whose
  /// review (`n:<id>`, keyed by the row's own id, not its position) is
  /// missing or below bucket 2 (TRACKER Sprint 4.4). Purely position-based
  /// — unlike [WordsRepository.getCurrentDayNumber], there's no "day"
  /// concept here, so this is written fresh rather than adapted from it.
  ///
  /// If every seeded name is already counted, falls through to
  /// `names.length + 1` clamped to 99 — the real maximum, so a fully
  /// completed 99-name table correctly returns 99 (not 100), while a
  /// smaller seeded set (as in tests) still returns "one past the last
  /// seeded position" rather than always jumping to 99.
  Future<int> getCurrentBeadPosition() async {
    final names = await getAllNames();

    final reviews = await _db.select(_db.reviews).get();
    final bucketByRef = {for (final r in reviews) r.wordRef: r.bucket};

    for (final name in names) {
      final bucket = bucketByRef['n:${name.id}'];
      if (bucket == null || bucket < 2) return name.position;
    }
    return (names.length + 1).clamp(1, 99);
  }
}

final namesRepositoryProvider = Provider<NamesRepository>(
  (ref) => NamesRepository(ref.watch(databaseProvider)),
);
