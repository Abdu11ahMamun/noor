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

  Future<List<Refrain>> getRefrainsByGroup(int groupId) {
    return (_db.select(_db.refrains)..where((r) => r.groupId.equals(groupId)))
        .get();
  }

  Future<List<Refrain>> getAllRefrains() {
    return _db.select(_db.refrains).get();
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
