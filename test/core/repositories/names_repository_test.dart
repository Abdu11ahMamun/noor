import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/names_repository.dart';
import 'package:noor/core/repositories/reviews_repository.dart';

void main() {
  late AppDatabase db;
  late NamesRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = NamesRepository(db);
  });

  tearDown(() => db.close());

  Future<int> seedName(int position) {
    return db.into(db.names99).insert(
          Names99Companion.insert(
            position: position,
            arabic: 'عربي',
            transliteration: 'arabi',
            bangla: 'বাংলা',
            english: 'english',
            occurrenceCount: const Value(null),
          ),
        );
  }

  Future<void> markKnown(String wordRef) async {
    await ReviewsRepository(db)
        .recordInitialLearning(wordRef, InitialConfidence.okay);
  }

  group('getAllNames / getNameByPosition', () {
    test('getAllNames orders by position', () async {
      await seedName(3);
      await seedName(1);
      await seedName(2);

      final names = await repo.getAllNames();
      expect(names.map((n) => n.position).toList(), [1, 2, 3]);
    });

    test('getNameByPosition returns the name or null', () async {
      await seedName(1);
      expect((await repo.getNameByPosition(1))?.position, 1);
      expect(await repo.getNameByPosition(99), isNull);
    });
  });

  group('getTotalNameCount', () {
    test('counts all seeded names', () async {
      await seedName(1);
      await seedName(2);
      await seedName(3);

      expect(await repo.getTotalNameCount(), 3);
    });

    test('empty names table → zero', () async {
      expect(await repo.getTotalNameCount(), 0);
    });
  });

  group('getLearnedNameCount', () {
    test('only counts bucket >= 2, n: refs — ignores w: and lower buckets',
        () async {
      final n1 = await seedName(1);
      final n2 = await seedName(2);
      final n3 = await seedName(3);

      await markKnown('n:$n1'); // learned
      await ReviewsRepository(db)
          .recordInitialLearning('n:$n2', InitialConfidence.hard); // bucket 1
      await markKnown('w:$n3'); // wrong prefix, must not count

      expect(await repo.getLearnedNameCount(), 1);
    });

    test('partial progress: some names learned, some not', () async {
      final n1 = await seedName(1);
      await seedName(2); // never reviewed at all

      await markKnown('n:$n1');

      expect(await repo.getLearnedNameCount(), 1);
      expect(await repo.getTotalNameCount(), 2);
    });

    test('empty reviews table → zero', () async {
      await seedName(1);
      expect(await repo.getLearnedNameCount(), 0);
    });
  });
}
