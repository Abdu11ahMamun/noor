import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/features/names/tasbih_provider.dart';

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

  Future<int> seedName(int position) {
    return db.into(db.names99).insert(
          Names99Companion.insert(
            position: position,
            arabic: 'عربي$position',
            transliteration: 't$position',
            bangla: 'বাংলা',
            english: 'english',
            occurrenceCount: const Value(null),
          ),
        );
  }

  test('empty DB → empty bead list', () async {
    expect(await container.read(tasbihBeadsProvider.future), isEmpty);
  });

  test('beads carry correct isCounted and isDivider flags', () async {
    for (var p = 1; p <= 67; p++) {
      await seedName(p);
    }
    final n1 = await (db.select(db.names99)
          ..where((n) => n.position.equals(1)))
        .getSingle();
    await ReviewsRepository(db)
        .recordInitialLearning('n:${n1.id}', InitialConfidence.okay);

    final beads = await container.read(tasbihBeadsProvider.future);

    expect(beads, hasLength(67));
    expect(beads[0].position, 1);
    expect(beads[0].isCounted, isTrue);
    expect(beads[0].isDivider, isFalse);

    expect(beads[1].isCounted, isFalse); // position 2, never reviewed

    final divider33 = beads.firstWhere((b) => b.position == 33);
    final divider66 = beads.firstWhere((b) => b.position == 66);
    expect(divider33.isDivider, isTrue);
    expect(divider66.isDivider, isTrue);

    final nonDivider = beads.firstWhere((b) => b.position == 34);
    expect(nonDivider.isDivider, isFalse);
  });

  test('tasbihCurrentPositionProvider matches '
      "NamesRepository.getCurrentBeadPosition's real value", () async {
    for (var p = 1; p <= 5; p++) {
      final id = await seedName(p);
      if (p <= 2) {
        await ReviewsRepository(db)
            .recordInitialLearning('n:$id', InitialConfidence.okay);
      }
    }

    final current = await container.read(tasbihCurrentPositionProvider.future);
    expect(current, 3);
  });

  test('viewedBeadPositionProvider defaults to 1 before any explicit set',
      () {
    expect(container.read(viewedBeadPositionProvider), 1);
  });

  test('viewedBeadPositionProvider can be set and read back', () {
    container.read(viewedBeadPositionProvider.notifier).state = 42;
    expect(container.read(viewedBeadPositionProvider), 42);
  });
}
