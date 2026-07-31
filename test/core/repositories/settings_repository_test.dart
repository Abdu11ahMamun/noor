import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/settings_repository.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = SettingsRepository(db);
  });

  tearDown(() => db.close());

  test('missing key returns null', () async {
    expect(await repo.getSetting('nope'), isNull);
  });

  test('set then get round-trips', () async {
    await repo.setSetting('notif_anchor', 'fajr');
    expect(await repo.getSetting('notif_anchor'), 'fajr');
  });

  test('setting an existing key overwrites it', () async {
    await repo.setSetting('theme', 'light');
    await repo.setSetting('theme', 'dark');
    expect(await repo.getSetting('theme'), 'dark');
  });
}
