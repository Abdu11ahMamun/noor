import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/tasbih_sessions_repository.dart';
import 'package:noor/features/home/home_tasbih_provider.dart';

void main() {
  late AppDatabase db;
  late TasbihSessionsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = TasbihSessionsRepository(db);
  });

  tearDown(() => db.close());

  HomeTasbihNotifier makeNotifier() =>
      HomeTasbihNotifier(repository: repo);

  test('starts at 0', () {
    final n = makeNotifier();
    expect(n.state.count, 0);
  });

  test('increment increases the count', () {
    final n = makeNotifier();
    n.increment();
    n.increment();
    expect(n.state.count, 2);
  });

  group('saveIfNeeded', () {
    test('count > 0 → saves a session AND resets the count to 0 — unlike '
        "PocketTasbihNotifier, this one must reset because it's called "
        'repeatedly across one long-lived instance (Home never disposes)',
        () async {
      final n = makeNotifier();
      n.increment();
      n.increment();
      n.increment();

      await n.saveIfNeeded();

      expect(n.state.count, 0);
      expect(await repo.getAllTimeTotalCount(), 3);
      final rows = await db.select(db.tasbihSessions).get();
      expect(rows, hasLength(1));
      expect(rows.single.count, 3);
    });

    test('count == 0 → does not save anything', () async {
      final n = makeNotifier();

      await n.saveIfNeeded();

      expect(await db.select(db.tasbihSessions).get(), isEmpty);
    });

    test('calling saveIfNeeded twice in a row only saves the taps once — '
        'proves the reset actually prevents double-counting the same taps',
        () async {
      final n = makeNotifier();
      n.increment();
      n.increment();

      await n.saveIfNeeded();
      await n.saveIfNeeded(); // No new taps since the first save.

      expect(await repo.getAllTimeTotalCount(), 2);
      expect(await db.select(db.tasbihSessions).get(), hasLength(1));
    });

    test('taps after a save start a fresh session on the next save',
        () async {
      final n = makeNotifier();
      n.increment();
      await n.saveIfNeeded();

      n.increment();
      n.increment();
      await n.saveIfNeeded();

      expect(await repo.getAllTimeTotalCount(), 3);
      expect(await db.select(db.tasbihSessions).get(), hasLength(2));
    });
  });

  group('flushOnDispose', () {
    test('count > 0 → saves a session but does NOT reset state — safe to '
        "call from a widget's dispose() without touching provider state",
        () async {
      final n = makeNotifier();
      n.increment();
      n.increment();

      await n.flushOnDispose();

      expect(await repo.getAllTimeTotalCount(), 2);
      expect(n.state.count, 2, reason: 'flushOnDispose never resets state');
    });

    test('count == 0 → does not save anything', () async {
      final n = makeNotifier();

      await n.flushOnDispose();

      expect(await db.select(db.tasbihSessions).get(), isEmpty);
    });
  });
}
