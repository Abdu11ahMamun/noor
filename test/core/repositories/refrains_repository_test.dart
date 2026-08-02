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
}
