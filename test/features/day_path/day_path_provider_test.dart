import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/repositories/words_repository.dart';
import 'package:noor/features/day_path/day_path_provider.dart';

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

  Future<void> seedDays(int dayCount) async {
    await db.batch((b) {
      b.insertAll(db.words, [
        for (var d = 1; d <= dayCount; d++)
          WordsCompanion.insert(
            arabic: 'ن$d',
            transliteration: 't$d',
            banglaMeaning: 'অর্থ',
            englishMeaning: 'meaning',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: d,
            orderInDay: 1,
          ),
      ]);
    });
  }

  test('empty DB → empty list', () async {
    final nodes = await container.read(dayPathProvider.future);
    expect(nodes, isEmpty);
  });

  test('day 7 and day 10 both flagged isMilestone; day 8 is not', () async {
    await seedDays(12);

    final nodes = await container.read(dayPathProvider.future);

    expect(nodes[6].dayNumber, 7);
    expect(nodes[6].isMilestone, isTrue);

    expect(nodes[9].dayNumber, 10);
    expect(nodes[9].isMilestone, isTrue);

    expect(nodes[7].dayNumber, 8);
    expect(nodes[7].isMilestone, isFalse);
  });

  test('every 10th day up to the seeded max is flagged', () async {
    await seedDays(45);

    final nodes = await container.read(dayPathProvider.future);
    final milestoneDays =
        nodes.where((n) => n.isMilestone).map((n) => n.dayNumber).toList();

    expect(milestoneDays, [7, 10, 20, 30, 40, 45]);
  });

  test('the final seeded day is always a milestone even when not a '
      'multiple of 10 (the real "all words complete" finish line)',
      () async {
    await seedDays(51);

    final nodes = await container.read(dayPathProvider.future);

    expect(nodes.last.dayNumber, 51);
    expect(nodes.last.isMilestone, isTrue);
    // 50 remains its own milestone too, distinct from 51.
    expect(nodes[49].dayNumber, 50);
    expect(nodes[49].isMilestone, isTrue);
  });

  test('states thread through from getAllDayStates unchanged', () async {
    await seedDays(3);

    final nodes = await container.read(dayPathProvider.future);

    expect(nodes[0].state, DayNodeState.current);
    expect(nodes[1].state, DayNodeState.locked);
    expect(nodes[2].state, DayNodeState.locked);
  });
}
