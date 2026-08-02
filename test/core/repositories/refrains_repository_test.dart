import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/refrains_repository.dart';
import 'package:noor/core/repositories/reviews_repository.dart';

void main() {
  late AppDatabase db;
  late RefrainsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = RefrainsRepository(db);
  });

  tearDown(() => db.close());

  Future<int> seedGroup(String titleBn, int sort) {
    return db.into(db.refrainGroups).insert(
          RefrainGroupsCompanion.insert(
            titleBn: titleBn,
            icon: 'icon',
            sort: sort,
          ),
        );
  }

  Future<int> seedRefrain(int groupId, {int refSurah = 1, int refAyah = 1}) {
    return db.into(db.refrains).insert(
          RefrainsCompanion.insert(
            groupId: groupId,
            arabic: 'عربي',
            transliteration: 'arabi',
            bangla: 'বাংলা',
            english: 'english',
            occurrenceCount: 1,
            refSurah: refSurah,
            refAyah: refAyah,
          ),
        );
  }

  Future<void> markKnown(String wordRef) async {
    await ReviewsRepository(db)
        .recordInitialLearning(wordRef, InitialConfidence.okay);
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

  group('getAllRefrains', () {
    test('returns every seeded refrain', () async {
      final groupId = await seedGroup('গ্রুপ ১', 1);
      await seedRefrain(groupId);
      await seedRefrain(groupId);

      expect(await repo.getAllRefrains(), hasLength(2));
    });

    test('empty refrains table → empty list', () async {
      expect(await repo.getAllRefrains(), isEmpty);
    });
  });

  group('getTotalRefrainCount', () {
    test('counts all seeded refrains regardless of group', () async {
      final g1 = await seedGroup('গ্রুপ ১', 1);
      final g2 = await seedGroup('গ্রুপ ২', 2);
      await seedRefrain(g1);
      await seedRefrain(g1);
      await seedRefrain(g2);

      expect(await repo.getTotalRefrainCount(), 3);
    });

    test('empty refrains table → zero', () async {
      expect(await repo.getTotalRefrainCount(), 0);
    });
  });

  group('getLearnedRefrainCount', () {
    test('only counts bucket >= 2, r: refs — ignores w: and lower buckets',
        () async {
      final groupId = await seedGroup('গ্রুপ ১', 1);
      final r1 = await seedRefrain(groupId);
      final r2 = await seedRefrain(groupId);
      final r3 = await seedRefrain(groupId);

      await markKnown('r:$r1'); // learned
      await ReviewsRepository(db)
          .recordInitialLearning('r:$r2', InitialConfidence.hard); // bucket 1
      await markKnown('w:$r3'); // wrong prefix, must not count

      expect(await repo.getLearnedRefrainCount(), 1);
    });

    test('partial progress: some refrains learned, some not', () async {
      final groupId = await seedGroup('গ্রুপ ১', 1);
      final r1 = await seedRefrain(groupId);
      await seedRefrain(groupId); // never reviewed at all

      await markKnown('r:$r1');

      expect(await repo.getLearnedRefrainCount(), 1);
      expect(await repo.getTotalRefrainCount(), 2);
    });

    test('empty reviews table → zero', () async {
      final groupId = await seedGroup('গ্রুপ ১', 1);
      await seedRefrain(groupId);

      expect(await repo.getLearnedRefrainCount(), 0);
    });
  });

  group('getRefrainById', () {
    test('returns the refrain or null', () async {
      final groupId = await seedGroup('গ্রুপ ১', 1);
      final r1 = await seedRefrain(groupId);

      expect((await repo.getRefrainById(r1))?.id, r1);
      expect(await repo.getRefrainById(9999), isNull);
    });
  });

  group('getRefrainsByGroup ordering', () {
    test('ordered by id, not insertion-agnostic', () async {
      final g1 = await seedGroup('গ্রুপ ১', 1);
      final g2 = await seedGroup('গ্রুপ ২', 2);
      final r1 = await seedRefrain(g1);
      await seedRefrain(g2); // different group — must not appear
      final r2 = await seedRefrain(g1);
      final r3 = await seedRefrain(g1);

      final refrains = await repo.getRefrainsByGroup(g1);
      expect(refrains.map((r) => r.id).toList(), [r1, r2, r3]);
    });
  });

  group('getGroupTotalCount / getGroupLearnedCount', () {
    test('counts only refrains within the given group', () async {
      final g1 = await seedGroup('গ্রুপ ১', 1);
      final g2 = await seedGroup('গ্রুপ ২', 2);
      await seedRefrain(g1);
      await seedRefrain(g1);
      await seedRefrain(g2);

      expect(await repo.getGroupTotalCount(g1), 2);
      expect(await repo.getGroupTotalCount(g2), 1);
    });

    test('a group with zero learned refrains → 0', () async {
      final groupId = await seedGroup('গ্রুপ ১', 1);
      await seedRefrain(groupId);
      await seedRefrain(groupId);

      expect(await repo.getGroupLearnedCount(groupId), 0);
    });

    test('a group with partial progress → correct count, ignores other '
        "groups' learned refrains", () async {
      final g1 = await seedGroup('গ্রুপ ১', 1);
      final g2 = await seedGroup('গ্রুপ ২', 2);
      final r1 = await seedRefrain(g1);
      await seedRefrain(g1); // not learned
      final r3 = await seedRefrain(g2);

      await markKnown('r:$r1');
      await markKnown('r:$r3'); // learned, but in a different group

      expect(await repo.getGroupLearnedCount(g1), 1);
      expect(await repo.getGroupTotalCount(g1), 2);
      expect(await repo.getGroupLearnedCount(g2), 1);
    });

    test('a group where every refrain is learned → fully counted', () async {
      final groupId = await seedGroup('গ্রুপ ১', 1);
      final r1 = await seedRefrain(groupId);
      final r2 = await seedRefrain(groupId);
      await markKnown('r:$r1');
      await markKnown('r:$r2');

      expect(await repo.getGroupLearnedCount(groupId), 2);
      expect(await repo.getGroupTotalCount(groupId), 2);
    });
  });

  group('getLinkedWordsForRefrain', () {
    test('returns vocab words whose Arabic form is a substring of the '
        "refrain's Arabic phrase", () async {
      final groupId = await seedGroup('গ্রুপ ১', 1);
      final w1 = await seedWord('هُوَ');
      await seedWord('اللَّه'); // not present in this refrain's text
      final refrainId = await db.into(db.refrains).insert(
            RefrainsCompanion.insert(
              groupId: groupId,
              arabic: 'لَا إِلَٰهَ إِلَّا هُوَ',
              transliteration: 'Lā Ilāha Illā Huwa',
              bangla: 'বাংলা',
              english: 'english',
              occurrenceCount: 1,
              refSurah: 2,
              refAyah: 255,
            ),
          );

      final linked = await repo.getLinkedWordsForRefrain(refrainId);
      expect(linked.map((w) => w.id).toList(), [w1]);
    });

    test('a refrain with no matching vocab words → empty list', () async {
      final groupId = await seedGroup('গ্রুপ ১', 1);
      await seedWord('اللَّه');
      final refrainId = await seedRefrain(groupId); // arabic: 'عربي'

      expect(await repo.getLinkedWordsForRefrain(refrainId), isEmpty);
    });

    test('unknown refrain id → empty list, not an error', () async {
      expect(await repo.getLinkedWordsForRefrain(9999), isEmpty);
    });
  });
}
