import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../utils/date_utils.dart';

class SessionsRepository {
  SessionsRepository(this._db);

  final AppDatabase _db;

  Future<void> logSession({
    required DateTime date,
    required int newLearned,
    required int reviewsDone,
    required int quizCorrect,
    required int quizTotal,
    required int secondsSpent,
  }) async {
    await _db
        .into(_db.sessions)
        .insert(
          SessionsCompanion.insert(
            date: date,
            newLearned: newLearned,
            reviewsDone: reviewsDone,
            quizCorrect: quizCorrect,
            quizTotal: quizTotal,
            secondsSpent: secondsSpent,
          ),
        );
  }

  /// Consecutive-day streak with the mercy rule (see date_utils.dart).
  Future<int> getStreak({DateTime? now}) async {
    final rows = await _db.select(_db.sessions).get();
    return computeStreak(rows.map((s) => s.date), now ?? DateTime.now());
  }

  /// Whether the streak is active / paused / broken relative to [now].
  Future<StreakStatus> getStreakStatus({DateTime? now}) async {
    final rows = await _db.select(_db.sessions).get();
    return streakStatus(rows.map((s) => s.date), now ?? DateTime.now());
  }

  /// True if any session was logged on the same calendar day as [now] —
  /// "is today's lesson already done," as distinct from
  /// [WordsRepository.getCurrentDayNumber]/`isDayComplete`, which answer
  /// "which 5-word batch is next" and can legitimately stay on the same
  /// content-day across multiple calendar days.
  Future<bool> hasLoggedSessionToday({DateTime? now}) async {
    final today = dateOnly(now ?? DateTime.now());
    final rows = await _db.select(_db.sessions).get();
    return rows.any((s) => dateOnly(s.date) == today);
  }
}

final sessionsRepositoryProvider = Provider<SessionsRepository>(
  (ref) => SessionsRepository(ref.watch(databaseProvider)),
);
