import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/badges_repository.dart';
import 'package:noor/core/repositories/names_repository.dart';
import 'package:noor/core/repositories/refrains_repository.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/sessions_repository.dart';
import 'package:noor/core/repositories/surahs_repository.dart';
import 'package:noor/core/repositories/words_repository.dart';

void main() {
  late AppDatabase db;
  late BadgesRepository repo;
  late WordsRepository wordsRepo;
  late SessionsRepository sessionsRepo;
  late SurahsRepository surahsRepo;
  late NamesRepository namesRepo;
  late RefrainsRepository refrainsRepo;
  late ReviewsRepository reviewsRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = BadgesRepository(db);
    wordsRepo = WordsRepository(db);
    sessionsRepo = SessionsRepository(db);
    surahsRepo = SurahsRepository(db);
    namesRepo = NamesRepository(db);
    refrainsRepo = RefrainsRepository(db);
    reviewsRepo = ReviewsRepository(db);
  });

  tearDown(() => db.close());

  Future<List<String>> check() {
    return repo.checkAndAwardEligibleBadges(
      wordsRepo: wordsRepo,
      sessionsRepo: sessionsRepo,
      surahsRepo: surahsRepo,
      namesRepo: namesRepo,
      refrainsRepo: refrainsRepo,
    );
  }

  Future<List<int>> seedWords(int count) async {
    final ids = <int>[];
    for (var i = 1; i <= count; i++) {
      final id = await db.into(db.words).insert(
            WordsCompanion.insert(
              arabic: 'ك$i',
              transliteration: 't$i',
              banglaMeaning: 'অর্থ$i',
              englishMeaning: 'meaning$i',
              wordType: 'বিশেষ্য',
              occurrenceCount: 10,
              dayNumber: i,
              orderInDay: 1,
            ),
          );
      ids.add(id);
    }
    return ids;
  }

  group('getEarnedBadgeIds / awardBadge', () {
    test('awardBadge is idempotent — calling twice does not duplicate or '
        'error', () async {
      await repo.awardBadge('first_sprout');
      await repo.awardBadge('first_sprout');

      expect(await repo.getEarnedBadgeIds(), {'first_sprout'});
    });

    test('empty table → empty set', () async {
      expect(await repo.getEarnedBadgeIds(), isEmpty);
    });
  });

  group('checkAndAwardEligibleBadges', () {
    test('crossing the words_25 threshold awards it; words_50 not yet '
        'awarded below its own threshold', () async {
      final ids = await seedWords(30);
      for (final id in ids) {
        await reviewsRepo.recordInitialLearning(
            'w:$id', InitialConfidence.okay);
      }

      final newlyEarned = await check();

      expect(newlyEarned, contains('words_25'));
      expect(newlyEarned, isNot(contains('words_50')));
      expect(await wordsRepo.getLearnedWordCount(), 30);
    });

    test('crossing words_50 awards both words_25 and words_50 together '
        'on the same check', () async {
      final ids = await seedWords(60);
      for (final id in ids) {
        await reviewsRepo.recordInitialLearning(
            'w:$id', InitialConfidence.okay);
      }

      final newlyEarned = await check();

      expect(newlyEarned, containsAll(['words_25', 'words_50']));
    });

    test('already-earned badges are NOT re-returned as "newly earned" on '
        'a second check, even though still eligible', () async {
      final ids = await seedWords(30);
      for (final id in ids) {
        await reviewsRepo.recordInitialLearning(
            'w:$id', InitialConfidence.okay);
      }

      final first = await check();
      expect(first, contains('words_25'));

      final second = await check();
      expect(second, isEmpty,
          reason: 'words_25 is already earned — must not fire again');

      // Confirm it's still recorded as earned, not lost.
      expect(await repo.getEarnedBadgeIds(), contains('words_25'));
    });

    test('streak badge checks against the real getStreak() value',
        () async {
      final today = DateTime.now();
      DateTime daysAgo(int n) =>
          DateTime(today.year, today.month, today.day - n, 9);

      for (final day in [6, 5, 4, 3, 2, 1, 0]) {
        await sessionsRepo.logSession(
          date: daysAgo(day),
          newLearned: 1,
          reviewsDone: 0,
          quizCorrect: 0,
          quizTotal: 0,
          secondsSpent: 60,
        );
      }
      expect(await sessionsRepo.getStreak(), 7);

      final newlyEarned = await check();
      expect(newlyEarned, contains('streak_7'));
      expect(newlyEarned, isNot(contains('streak_30')));
    });

    test('fresh DB → no badges eligible', () async {
      expect(await check(), isEmpty);
    });

    test('first_refrain_group: awarded only when a whole group is '
        'learned, vacuous-truth guarded against zero-refrain groups',
        () async {
      final emptyGroupId = await db.into(db.refrainGroups).insert(
            RefrainGroupsCompanion.insert(
              titleBn: 'খালি গ্রুপ',
              icon: 'sparkles',
              sort: 1,
            ),
          );
      final realGroupId = await db.into(db.refrainGroups).insert(
            RefrainGroupsCompanion.insert(
              titleBn: 'গ্রুপ ১',
              icon: 'globe',
              sort: 2,
            ),
          );
      final r1 = await db.into(db.refrains).insert(
            RefrainsCompanion.insert(
              groupId: realGroupId,
              arabic: 'عربي',
              transliteration: 'arabi',
              bangla: 'বাংলা',
              english: 'english',
              occurrenceCount: 1,
              refSurah: 1,
              refAyah: 1,
            ),
          );

      // Not yet learned — empty group must not vacuously satisfy this.
      var result = await check();
      expect(result, isNot(contains('first_refrain_group')));

      await reviewsRepo.recordInitialLearning('r:$r1', InitialConfidence.okay);
      result = await check();
      expect(result, contains('first_refrain_group'));
      expect(emptyGroupId, isNotNull); // seeded but deliberately never learned
    });
  });
}
