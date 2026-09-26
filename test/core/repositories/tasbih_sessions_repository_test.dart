import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/tasbih_sessions_repository.dart';

void main() {
  late AppDatabase db;
  late TasbihSessionsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = TasbihSessionsRepository(db);
  });

  tearDown(() => db.close());

  final today = DateTime(2026, 8, 21, 14);
  final yesterday = DateTime(2026, 8, 20, 9);

  group('getTodayTotalCount', () {
    test('no sessions → 0', () async {
      expect(await repo.getTodayTotalCount(now: today), 0);
    });

    test('multiple sessions the same day sum correctly', () async {
      await repo.saveSession(count: 33, durationSeconds: 60, date: today);
      await repo.saveSession(count: 99, durationSeconds: 120, date: today);
      await repo.saveSession(count: 12, durationSeconds: 30, date: today);

      expect(await repo.getTodayTotalCount(now: today), 33 + 99 + 12);
    });

    test('a different day is excluded', () async {
      await repo.saveSession(count: 50, durationSeconds: 60, date: yesterday);
      await repo.saveSession(count: 10, durationSeconds: 30, date: today);

      expect(await repo.getTodayTotalCount(now: today), 10);
    });
  });

  group('getAllTimeTotalCount', () {
    test('no sessions → 0', () async {
      expect(await repo.getAllTimeTotalCount(), 0);
    });

    test('accumulates across different days', () async {
      await repo.saveSession(count: 33, durationSeconds: 60, date: yesterday);
      await repo.saveSession(count: 99, durationSeconds: 120, date: today);
      await repo.saveSession(count: 12, durationSeconds: 30, date: today);

      expect(await repo.getAllTimeTotalCount(), 33 + 99 + 12);
    });
  });

  test('saveSession defaults date to now when omitted', () async {
    await repo.saveSession(count: 7, durationSeconds: 15);
    final rows = await db.select(db.tasbihSessions).get();
    expect(rows, hasLength(1));
    expect(rows.single.count, 7);
    expect(rows.single.durationSeconds, 15);
  });
}
