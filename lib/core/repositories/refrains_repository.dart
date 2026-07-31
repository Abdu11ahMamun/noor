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
}

final refrainsRepositoryProvider = Provider<RefrainsRepository>(
  (ref) => RefrainsRepository(ref.watch(databaseProvider)),
);
