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
}

final namesRepositoryProvider = Provider<NamesRepository>(
  (ref) => NamesRepository(ref.watch(databaseProvider)),
);
