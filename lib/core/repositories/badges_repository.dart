import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../badges/badge_definitions.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';
import 'names_repository.dart';
import 'refrains_repository.dart';
import 'sessions_repository.dart';
import 'surahs_repository.dart';
import 'words_repository.dart';

class BadgesRepository {
  BadgesRepository(this._db);

  final AppDatabase _db;

  Future<Set<String>> getEarnedBadgeIds() async {
    final rows = await _db.select(_db.badgesEarned).get();
    return rows.map((r) => r.badgeId).toSet();
  }

  /// Safe to call repeatedly for the same [badgeId] — updates `earnedAt`
  /// rather than erroring or duplicating the row.
  Future<void> awardBadge(String badgeId, {DateTime? now}) {
    return _db.into(_db.badgesEarned).insertOnConflictUpdate(
          BadgesEarnedCompanion.insert(
            badgeId: badgeId,
            earnedAt: now ?? DateTime.now(),
          ),
        );
  }

  /// Compares current progress against every [allBadges] threshold using
  /// the existing repository methods that already track each stat — no
  /// counting logic is duplicated here. Awards anything newly eligible
  /// that isn't already in [getEarnedBadgeIds] and returns just those
  /// newly-earned ids (the ceremony trigger list); already-earned badges
  /// are never re-returned even if still eligible.
  Future<List<String>> checkAndAwardEligibleBadges({
    required WordsRepository wordsRepo,
    required SessionsRepository sessionsRepo,
    required SurahsRepository surahsRepo,
    required NamesRepository namesRepo,
    required RefrainsRepository refrainsRepo,
  }) async {
    final earned = await getEarnedBadgeIds();
    final newlyEarned = <String>[];

    Future<void> check(String id, bool eligible) async {
      if (!eligible || earned.contains(id)) return;
      await awardBadge(id);
      newlyEarned.add(id);
    }

    final wordCount = await wordsRepo.getLearnedWordCount();
    final streak = await sessionsRepo.getStreak();
    final completedSurahs = await surahsRepo.getCompletedSurahCount();
    final learnedNames = await namesRepo.getLearnedNameCount();
    final fatihaComplete = await wordsRepo.isDayComplete(7);

    await check('first_sprout', wordCount >= 1);
    await check('fatiha_complete', fatihaComplete);
    await check('words_25', wordCount >= 25);
    await check('words_50', wordCount >= 50);
    await check('words_100', wordCount >= 100);
    await check('words_150', wordCount >= 150);
    await check('words_200', wordCount >= 200);
    await check('words_250', wordCount >= 250);
    await check('streak_7', streak >= 7);
    await check('streak_30', streak >= 30);
    await check('streak_100', streak >= 100);
    await check('first_surah', completedSurahs >= 1);
    await check('names_33', learnedNames >= 33);
    await check('names_66', learnedNames >= 66);
    await check('names_99', learnedNames >= 99);

    // first_refrain_group: any single group fully learned. Vacuous-truth
    // guarded — a group with zero refrains never counts as "complete"
    // (same guard shape as SurahsRepository.getCompletedSurahCount).
    final groups = await refrainsRepo.getAllGroups();
    var anyGroupComplete = false;
    for (final group in groups) {
      final total = await refrainsRepo.getGroupTotalCount(group.id);
      if (total == 0) continue;
      final learnedInGroup = await refrainsRepo.getGroupLearnedCount(group.id);
      if (learnedInGroup == total) {
        anyGroupComplete = true;
        break;
      }
    }
    await check('first_refrain_group', anyGroupComplete);

    return newlyEarned;
  }
}

final badgesRepositoryProvider = Provider<BadgesRepository>(
  (ref) => BadgesRepository(ref.watch(databaseProvider)),
);
