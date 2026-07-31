import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/words_repository.dart';

WordsCompanion _word({
  required String arabic,
  required int day,
  required int order,
}) {
  return WordsCompanion.insert(
    arabic: arabic,
    transliteration: 't',
    banglaMeaning: 'অর্থ',
    englishMeaning: 'meaning',
    root: const Value(null),
    wordType: 'বিশেষ্য',
    occurrenceCount: 10,
    dayNumber: day,
    orderInDay: order,
    hookFactBn: const Value('হুক'),
  );
}

void main() {
  late AppDatabase db;
  late WordsRepository repo;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = WordsRepository(db);
    await db.batch((b) {
      b.insertAll(db.words, [
        _word(arabic: 'ب', day: 1, order: 2),
        _word(arabic: 'ا', day: 1, order: 1),
        _word(arabic: 'ج', day: 2, order: 1),
      ]);
    });
  });

  tearDown(() => db.close());

  test('getWordsForDay filters by day and orders by orderInDay', () async {
    final words = await repo.getWordsForDay(1);
    expect(words.map((w) => w.arabic).toList(), ['ا', 'ب']);
  });

  test('getWordsForDay returns empty for a day with no words', () async {
    expect(await repo.getWordsForDay(50), isEmpty);
  });

  test('getWordById returns the word or null', () async {
    final all = await repo.getAllWords();
    final found = await repo.getWordById(all.first.id);
    expect(found?.arabic, all.first.arabic);
    expect(await repo.getWordById(9999), isNull);
  });

  test('getAllWords orders by day then orderInDay', () async {
    final all = await repo.getAllWords();
    expect(all.map((w) => w.arabic).toList(), ['ا', 'ب', 'ج']);
  });
}
