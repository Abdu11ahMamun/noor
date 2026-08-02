import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/features/learn/learn_hub_provider.dart';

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

  /// Seeds [dayCount] days with 1 word each, then marks days
  /// 1..(targetDay - 1) as reviewed so getCurrentDayNumber() lands exactly
  /// on [targetDay] — mirrors the helper in words_repository_test.dart.
  Future<void> seedToDay(int targetDay, int dayCount) async {
    await db.batch((b) {
      b.insertAll(db.words, [
        for (var d = 1; d <= dayCount; d++)
          WordsCompanion.insert(
            arabic: 'ك$d',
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

    for (var d = 1; d < targetDay; d++) {
      final word = await (db.select(db.words)
            ..where((w) => w.dayNumber.equals(d)))
          .getSingle();
      await db.into(db.reviews).insert(
            ReviewsCompanion.insert(
              wordRef: 'w:${word.id}',
              bucket: 1,
              lastReviewedAt: DateTime(2026, 1, 1),
              nextDueAt: DateTime(2026, 1, 2),
            ),
          );
    }
  }

  test(
      'fresh DB → all zeros; vocab/names unlocked, refrains/surahs locked '
      'with correct unlocksAtDay', () async {
    final summary = await container.read(learnHubSummaryProvider.future);

    expect(summary.vocab.learnedCount, 0);
    expect(summary.vocab.totalCount, 0);
    expect(summary.vocab.isUnlocked, isTrue);
    expect(summary.vocab.unlocksAtDay, isNull);

    expect(summary.names.learnedCount, 0);
    expect(summary.names.totalCount, 0);
    expect(summary.names.isUnlocked, isTrue);
    expect(summary.names.unlocksAtDay, isNull);

    expect(summary.refrains.isUnlocked, isFalse);
    expect(summary.refrains.unlocksAtDay, 8);

    expect(summary.surahs.isUnlocked, isFalse);
    expect(summary.surahs.unlocksAtDay, 15);
  });

  test('day progressed past 15 → both refrains and surahs unlocked',
      () async {
    await seedToDay(16, 16);

    final summary = await container.read(learnHubSummaryProvider.future);

    expect(summary.refrains.isUnlocked, isTrue);
    expect(summary.refrains.unlocksAtDay, isNull);
    expect(summary.surahs.isUnlocked, isTrue);
    expect(summary.surahs.unlocksAtDay, isNull);
  });

  test('segment counts reflect real totals and learned progress', () async {
    await db.batch((b) {
      b.insertAll(db.words, [
        WordsCompanion.insert(
          arabic: 'ا',
          transliteration: 'w1',
          banglaMeaning: 'অর্থ',
          englishMeaning: 'meaning',
          wordType: 'বিশেষ্য',
          occurrenceCount: 10,
          dayNumber: 1,
          orderInDay: 1,
        ),
        WordsCompanion.insert(
          arabic: 'ب',
          transliteration: 'w2',
          banglaMeaning: 'অর্থ',
          englishMeaning: 'meaning',
          wordType: 'বিশেষ্য',
          occurrenceCount: 10,
          dayNumber: 1,
          orderInDay: 2,
        ),
      ]);
      b.insertAll(db.names99, [
        Names99Companion.insert(
          position: 1,
          arabic: 'ا',
          transliteration: 't',
          bangla: 'ব',
          english: 'e',
        ),
        Names99Companion.insert(
          position: 2,
          arabic: 'ب',
          transliteration: 't',
          bangla: 'ব',
          english: 'e',
        ),
      ]);
    });
    final words = await db.select(db.words).get();
    final names = await db.select(db.names99).get();

    final reviewsRepo = ReviewsRepository(db);
    await reviewsRepo.recordInitialLearning(
        'w:${words[0].id}', InitialConfidence.okay);
    await reviewsRepo.recordInitialLearning(
        'n:${names[0].id}', InitialConfidence.easy);

    final summary = await container.read(learnHubSummaryProvider.future);

    expect(summary.vocab.learnedCount, 1);
    expect(summary.vocab.totalCount, 2);
    expect(summary.names.learnedCount, 1);
    expect(summary.names.totalCount, 2);
  });
}
