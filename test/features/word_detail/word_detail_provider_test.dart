import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/features/word_detail/word_detail_provider.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  final now = DateTime(2026, 8, 3, 10);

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

  Future<int> seedWord() {
    return db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: 'اللَّه',
            transliteration: 'Allah',
            banglaMeaning: 'আল্লাহ',
            englishMeaning: 'Allah',
            wordType: 'বিশেষ্য',
            occurrenceCount: 2550,
            dayNumber: 4,
            orderInDay: 1,
          ),
        );
  }

  test('known word (bucket >= 2) → isKnown true, bucket + garden state set',
      () async {
    final wordId = await seedWord();
    await ReviewsRepository(db).recordInitialLearning(
      'w:$wordId',
      InitialConfidence.okay,
      now: now,
    );

    final data = await container.read(wordDetailProvider(wordId).future);

    expect(data, isNotNull);
    expect(data!.isKnown, isTrue);
    expect(data.bucket, 2);
    expect(data.gardenState, isNotNull);
  });

  test('attempted but not yet known (bucket 1) → isKnown false, bucket set',
      () async {
    final wordId = await seedWord();
    await ReviewsRepository(db).recordInitialLearning(
      'w:$wordId',
      InitialConfidence.hard,
      now: now,
    );

    final data = await container.read(wordDetailProvider(wordId).future);

    expect(data, isNotNull);
    expect(data!.isKnown, isFalse);
    expect(data.bucket, 1);
    expect(data.gardenState, isNotNull);
  });

  test('never attempted (no review row) → isKnown false, bucket and '
      'gardenState both null', () async {
    final wordId = await seedWord();

    final data = await container.read(wordDetailProvider(wordId).future);

    expect(data, isNotNull);
    expect(data!.isKnown, isFalse);
    expect(data.bucket, isNull);
    expect(data.gardenState, isNull);
  });

  test('gardenState matches ReviewsRepository.classifyGardenState exactly',
      () async {
    final wordId = await seedWord();
    // Overdue → 'wilting'.
    await ReviewsRepository(db).recordInitialLearning(
      'w:$wordId',
      InitialConfidence.easy,
      now: now.subtract(const Duration(days: 30)),
    );

    final data = await container.read(wordDetailProvider(wordId).future);
    expect(data!.gardenState, GardenState.wilting);
  });

  test('unknown word id → null, not an error', () async {
    expect(await container.read(wordDetailProvider(9999).future), isNull);
  });
}
