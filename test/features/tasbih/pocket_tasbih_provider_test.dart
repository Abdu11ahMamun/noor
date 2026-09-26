import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/tasbih_sessions_repository.dart';
import 'package:noor/features/tasbih/pocket_tasbih_provider.dart';

void main() {
  late AppDatabase db;
  late TasbihSessionsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = TasbihSessionsRepository(db);
  });

  tearDown(() => db.close());

  PocketTasbihNotifier makeNotifier() =>
      PocketTasbihNotifier(repository: repo);

  test('starts at 0', () {
    final n = makeNotifier();
    expect(n.state.count, 0);
  });

  test('increment increases the count', () {
    final n = makeNotifier();
    n.increment();
    n.increment();
    n.increment();
    expect(n.state.count, 3);
  });

  test('reset zeroes the count WITHOUT touching saved history', () async {
    final n = makeNotifier();
    n.increment();
    n.increment();
    n.reset();

    expect(n.state.count, 0);
    // reset() must never call the repository — confirm nothing was saved.
    expect(await repo.getAllTimeTotalCount(), 0);
  });

  group('saveIfNeeded', () {
    test('count > 0 → saves a session with the current count', () async {
      final n = makeNotifier();
      n.increment();
      n.increment();

      await n.saveIfNeeded();

      expect(await repo.getAllTimeTotalCount(), 2);
      final rows = await db.select(db.tasbihSessions).get();
      expect(rows, hasLength(1));
      expect(rows.single.count, 2);
    });

    test('count == 0 → does not save anything', () async {
      final n = makeNotifier();

      await n.saveIfNeeded();

      expect(await db.select(db.tasbihSessions).get(), isEmpty);
    });

    test('after reset (count back to 0) → does not save', () async {
      final n = makeNotifier();
      n.increment();
      n.reset();

      await n.saveIfNeeded();

      expect(await db.select(db.tasbihSessions).get(), isEmpty);
    });
  });
}
