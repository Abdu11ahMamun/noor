import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../utils/date_utils.dart';

/// Pocket Tasbih's session log (TRACKER Sprint 7.1), backed by
/// `tasbih_sessions` (id, date, count, durationSeconds — from M1 Task 2).
/// One-repository-per-domain-table, same convention as every other
/// repository in this codebase.
class TasbihSessionsRepository {
  TasbihSessionsRepository(this._db);

  final AppDatabase _db;

  Future<void> saveSession({
    required int count,
    required int durationSeconds,
    DateTime? date,
  }) async {
    await _db.into(_db.tasbihSessions).insert(
          TasbihSessionsCompanion.insert(
            date: date ?? DateTime.now(),
            count: count,
            durationSeconds: durationSeconds,
          ),
        );
  }

  /// Sum of `count` across every session logged today — a user might open
  /// the Pocket Tasbih screen more than once in a day, so this sums every
  /// session rather than just returning the most recent one.
  Future<int> getTodayTotalCount({DateTime? now}) async {
    final today = dateOnly(now ?? DateTime.now());
    final rows = await _db.select(_db.tasbihSessions).get();
    return rows
        .where((r) => dateOnly(r.date) == today)
        .fold<int>(0, (sum, r) => sum + r.count);
  }

  /// Sum of `count` across every session ever logged.
  Future<int> getAllTimeTotalCount() async {
    final rows = await _db.select(_db.tasbihSessions).get();
    return rows.fold<int>(0, (sum, r) => sum + r.count);
  }
}

final tasbihSessionsRepositoryProvider = Provider<TasbihSessionsRepository>(
  (ref) => TasbihSessionsRepository(ref.watch(databaseProvider)),
);
