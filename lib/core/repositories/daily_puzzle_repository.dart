import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../utils/date_utils.dart';

/// Daily Challenge's own completion/streak tracking (TRACKER Sprint 6.3),
/// backed by `daily_puzzle_log` (date PK, completed, streakAfter — from M1
/// Task 2). Deliberately separate from [SessionsRepository]'s main-lesson
/// streak: different table, different date math, never merged.
class DailyPuzzleRepository {
  DailyPuzzleRepository(this._db);

  final AppDatabase _db;

  String _isoDate(DateTime d) {
    final date = dateOnly(d);
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  /// True if today's puzzle is already completed — gates whether the
  /// screen offers a fresh puzzle or just shows the "already done" state
  /// (it's daily, not infinitely repeatable).
  Future<bool> isTodayCompleted({DateTime? now}) async {
    final today = _isoDate(now ?? DateTime.now());
    final row = await (_db.select(_db.dailyPuzzleLog)
          ..where((t) => t.date.equals(today)))
        .getSingleOrNull();
    return row?.completed ?? false;
  }

  /// Consecutive-day streak of completed daily puzzles, ending at [now].
  ///
  /// This is a SIMPLE consecutive-day counter — NOT the main lesson
  /// streak's one-day "mercy rule" ([computeStreak]/[streakStatus] in
  /// date_utils.dart). TRACKER doesn't specify a mercy rule for this
  /// streak, and a missed day here genuinely means the user skipped an
  /// optional bonus game (not their core daily lesson), so a plain reset
  /// is the more honest signal — no grace period. Any gap day resets the
  /// count: the completion that follows a gap restarts the streak at 1.
  Future<int> getPuzzleStreak({DateTime? now}) async {
    final today = dateOnly(now ?? DateTime.now());

    final rows = await (_db.select(_db.dailyPuzzleLog)
          ..where((t) => t.completed.equals(true)))
        .get();
    final completedDays = rows.map((r) => dateOnly(DateTime.parse(r.date))).toSet();

    var streak = 0;
    var cursor = today;
    while (completedDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Marks today's puzzle complete and stores the resulting streak.
  /// Idempotent (insertOnConflictUpdate) — safe to call more than once for
  /// the same day without double-counting the streak.
  ///
  /// [correctCount]/[totalCount] are accepted for API symmetry with other
  /// completion calls (e.g. `logSession`) but `daily_puzzle_log` has no
  /// columns for them (confirmed against the M1 Task 2 schema before
  /// writing this) — only `date`/`completed`/`streakAfter` are persisted.
  Future<void> completeToday({
    required int correctCount,
    required int totalCount,
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    final todayIso = _isoDate(at);

    // Mark completed first (streakAfter filled with a placeholder) so
    // getPuzzleStreak — which reads completed rows back out of the table —
    // naturally includes today when computing the real value right after.
    await _db.into(_db.dailyPuzzleLog).insertOnConflictUpdate(
          DailyPuzzleLogCompanion.insert(
            date: todayIso,
            completed: true,
            streakAfter: 0,
          ),
        );

    final streak = await getPuzzleStreak(now: at);

    await (_db.update(_db.dailyPuzzleLog)..where((t) => t.date.equals(todayIso)))
        .write(DailyPuzzleLogCompanion(streakAfter: Value(streak)));
  }
}

final dailyPuzzleRepositoryProvider = Provider<DailyPuzzleRepository>(
  (ref) => DailyPuzzleRepository(ref.watch(databaseProvider)),
);
