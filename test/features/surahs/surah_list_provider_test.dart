import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/features/surahs/surah_list_provider.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() {
    container.dispose();
    db.close();
  });

  Future<int> seedSurah(String nameBn, int surahNo) {
    return db.into(db.surahs).insert(
          SurahsCompanion.insert(
            surahNo: surahNo,
            nameAr: 'عربي$surahNo',
            nameBn: nameBn,
            nameMeaningBn: 'অর্থ',
            ayatCount: surahNo * 3,
            revelation: 'মাক্কী',
            contextNoteBn: 'নোট',
          ),
        );
  }

  Future<int> seedWord(String arabic) {
    return db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: arabic,
            transliteration: 't',
            banglaMeaning: 'অর্থ',
            englishMeaning: 'meaning',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: 1,
            orderInDay: 1,
          ),
        );
  }

  test('empty DB → empty list', () async {
    expect(await container.read(surahListProvider.future), isEmpty);
  });

  test('ordered by surahNo, carries names/ayatCount/revelation through',
      () async {
    await seedSurah('সূরা দুই', 2);
    await seedSurah('সূরা এক', 1);

    final items = await container.read(surahListProvider.future);

    expect(items.map((i) => i.nameBn).toList(), ['সূরা এক', 'সূরা দুই']);
    expect(items[0].ayatCount, 3);
    expect(items[0].revelation, 'মাক্কী');
    expect(items[0].nameAr, 'عربي1');
  });

  test('completedRatio reflects real getSurahKnownPercent / 100', () async {
    final surahId = await seedSurah('সূরা টেস্ট', 1);
    final w1 = await seedWord('ا');
    final w2 = await seedWord('ب');
    await db.into(db.surahWords).insert(
          SurahWordsCompanion.insert(
            surahId: surahId,
            ayahNo: 1,
            wordPosition: 1,
            arabic: 'ا',
            transliteration: 't',
            banglaGloss: 'শব্দ',
            linkedWordId: Value(w1),
          ),
        );
    await db.into(db.surahWords).insert(
          SurahWordsCompanion.insert(
            surahId: surahId,
            ayahNo: 1,
            wordPosition: 2,
            arabic: 'ب',
            transliteration: 't',
            banglaGloss: 'শব্দ',
            linkedWordId: Value(w2),
          ),
        );
    await ReviewsRepository(db)
        .recordInitialLearning('w:$w1', InitialConfidence.okay);

    final items = await container.read(surahListProvider.future);

    expect(items.single.completedRatio, 0.5);
  });

  test('a surah with zero linked words → completedRatio 0.0', () async {
    await seedSurah('সূরা টেস্ট', 1);
    final items = await container.read(surahListProvider.future);
    expect(items.single.completedRatio, 0.0);
  });
}
