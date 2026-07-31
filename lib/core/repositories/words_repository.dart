import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';

class WordsRepository {
  WordsRepository(this._db);

  final AppDatabase _db;

  Future<List<Word>> getWordsForDay(int day) {
    return (_db.select(_db.words)
          ..where((w) => w.dayNumber.equals(day))
          ..orderBy([(w) => OrderingTerm.asc(w.orderInDay)]))
        .get();
  }

  Future<Word?> getWordById(int id) {
    return (_db.select(_db.words)..where((w) => w.id.equals(id)))
        .getSingleOrNull();
  }

  Future<List<Word>> getAllWords() {
    return (_db.select(_db.words)
          ..orderBy([
            (w) => OrderingTerm.asc(w.dayNumber),
            (w) => OrderingTerm.asc(w.orderInDay),
          ]))
        .get();
  }
}

final wordsRepositoryProvider = Provider<WordsRepository>(
  (ref) => WordsRepository(ref.watch(databaseProvider)),
);
