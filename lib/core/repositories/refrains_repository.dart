import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';

/// Stub until the refrains content is seeded (TRACKER Sprint 4.2).
class RefrainsRepository {
  RefrainsRepository(this._db);

  // ignore: unused_field
  final AppDatabase _db;

  Future<List<Refrain>> getRefrainsByGroup(int groupId) async => [];
}

final refrainsRepositoryProvider = Provider<RefrainsRepository>(
  (ref) => RefrainsRepository(ref.watch(databaseProvider)),
);
