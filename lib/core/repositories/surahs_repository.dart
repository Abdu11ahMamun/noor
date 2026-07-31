import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';

/// Stub until the surah content is seeded (TRACKER Sprint 4.3).
class SurahsRepository {
  SurahsRepository(this._db);

  // ignore: unused_field
  final AppDatabase _db;

  Future<Surah?> getSurahById(int id) async => null;
}

final surahsRepositoryProvider = Provider<SurahsRepository>(
  (ref) => SurahsRepository(ref.watch(databaseProvider)),
);
