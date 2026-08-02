import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/features/refrains/refrains_hub_provider.dart';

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

  Future<int> seedGroup(String titleBn, String icon, int sort) {
    return db.into(db.refrainGroups).insert(
          RefrainGroupsCompanion.insert(titleBn: titleBn, icon: icon, sort: sort),
        );
  }

  Future<int> seedRefrain(int groupId) {
    return db.into(db.refrains).insert(
          RefrainsCompanion.insert(
            groupId: groupId,
            arabic: 'عربي',
            transliteration: 'arabi',
            bangla: 'বাংলা',
            english: 'english',
            occurrenceCount: 1,
            refSurah: 1,
            refAyah: 1,
          ),
        );
  }

  test('empty DB → empty list', () async {
    final summaries = await container.read(refrainsHubProvider.future);
    expect(summaries, isEmpty);
  });

  test('returns groups ordered by sort with correct icon/title carried '
      'through', () async {
    await seedGroup('গ্রুপ বি', 'globe', 2);
    await seedGroup('গ্রুপ এ', 'sparkles', 1);

    final summaries = await container.read(refrainsHubProvider.future);

    expect(summaries.map((s) => s.titleBn).toList(), ['গ্রুপ এ', 'গ্রুপ বি']);
    expect(summaries[0].icon, 'sparkles');
    expect(summaries[1].icon, 'globe');
  });

  test('learned/total counts reflect real per-group progress', () async {
    final g1 = await seedGroup('গ্রুপ ১', 'sparkles', 1);
    final r1 = await seedRefrain(g1);
    await seedRefrain(g1);

    await ReviewsRepository(db)
        .recordInitialLearning('r:$r1', InitialConfidence.okay);

    final summaries = await container.read(refrainsHubProvider.future);

    expect(summaries.single.learned, 1);
    expect(summaries.single.total, 2);
  });

  test('a group with zero learned refrains → 0/total, not an error',
      () async {
    final g1 = await seedGroup('গ্রুপ ১', 'sparkles', 1);
    await seedRefrain(g1);

    final summaries = await container.read(refrainsHubProvider.future);

    expect(summaries.single.learned, 0);
    expect(summaries.single.total, 1);
  });
}
