import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';

/// Stub until the 99-names content is seeded (TRACKER Sprint 4.4).
class NamesRepository {
  NamesRepository(this._db);

  // ignore: unused_field
  final AppDatabase _db;

  Future<List<Name99>> getAllNames() async => [];
}

final namesRepositoryProvider = Provider<NamesRepository>(
  (ref) => NamesRepository(ref.watch(databaseProvider)),
);
