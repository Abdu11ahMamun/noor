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
}

final namesRepositoryProvider = Provider<NamesRepository>(
  (ref) => NamesRepository(ref.watch(databaseProvider)),
);
