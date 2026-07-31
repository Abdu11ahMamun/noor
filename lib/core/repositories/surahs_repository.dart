import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';

class SurahsRepository {
  SurahsRepository(this._db);

  final AppDatabase _db;

  Future<List<Surah>> getAllSurahs() {
    return (_db.select(_db.surahs)
          ..orderBy([(s) => OrderingTerm.asc(s.surahNo)]))
        .get();
  }

  Future<Surah?> getSurahById(int id) {
    return (_db.select(_db.surahs)..where((s) => s.id.equals(id)))
        .getSingleOrNull();
  }

  Future<List<SurahWord>> getSurahWords(int surahId) {
    return (_db.select(_db.surahWords)
          ..where((w) => w.surahId.equals(surahId))
          ..orderBy([
            (w) => OrderingTerm.asc(w.ayahNo),
            (w) => OrderingTerm.asc(w.wordPosition),
          ]))
        .get();
  }
}

final surahsRepositoryProvider = Provider<SurahsRepository>(
  (ref) => SurahsRepository(ref.watch(databaseProvider)),
);
