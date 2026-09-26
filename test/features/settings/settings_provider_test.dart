import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/settings_repository.dart';
import 'package:noor/features/settings/settings_provider.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = SettingsRepository(db);
  });

  tearDown(() => db.close());

  SettingsNotifier makeNotifier() => SettingsNotifier(repository: repo);

  Future<AppSettings> ready(SettingsNotifier n) async {
    // _load()'s awaits are plain Future-based DB reads, not timers — a
    // short poll works fine in a plain test() (no fake-async zone here).
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return n.state;
  }

  test('fresh DB (nothing set at all) → every field is a sensible default',
      () async {
    final n = makeNotifier();
    final settings = await ready(n);

    expect(settings.notifAnchor, 'fajr');
    expect(settings.fontScale, 1.0);
    expect(settings.themeMode, 'system');
    expect(settings.audioAutoplay, isTrue);
    expect(settings.language, 'bn');
  });

  test('only notif_anchor set (the real onboarding-only scenario) → every '
      'other field still returns its correct default, not null/crash',
      () async {
    await repo.setSetting('notif_anchor', 'isha');

    final n = makeNotifier();
    final settings = await ready(n);

    expect(settings.notifAnchor, 'isha');
    expect(settings.fontScale, 1.0);
    expect(settings.themeMode, 'system');
    expect(settings.audioAutoplay, isTrue);
    expect(settings.language, 'bn');
  });

  group('setters persist immediately and survive a simulated restart', () {
    test('setNotifAnchor', () async {
      final n = makeNotifier();
      await ready(n);
      await n.setNotifAnchor('custom');
      expect(n.state.notifAnchor, 'custom');

      final restarted = makeNotifier();
      final settings = await ready(restarted);
      expect(settings.notifAnchor, 'custom');
    });

    test('setFontScale', () async {
      final n = makeNotifier();
      await ready(n);
      await n.setFontScale(1.3);
      expect(n.state.fontScale, 1.3);

      final restarted = makeNotifier();
      final settings = await ready(restarted);
      expect(settings.fontScale, 1.3);
    });

    test('setThemeMode', () async {
      final n = makeNotifier();
      await ready(n);
      await n.setThemeMode('dark');
      expect(n.state.themeMode, 'dark');

      final restarted = makeNotifier();
      final settings = await ready(restarted);
      expect(settings.themeMode, 'dark');
    });

    test('setAudioAutoplay', () async {
      final n = makeNotifier();
      await ready(n);
      await n.setAudioAutoplay(false);
      expect(n.state.audioAutoplay, isFalse);

      final restarted = makeNotifier();
      final settings = await ready(restarted);
      expect(settings.audioAutoplay, isFalse);
    });

    test('setLanguage', () async {
      final n = makeNotifier();
      await ready(n);
      await n.setLanguage('en');
      expect(n.state.language, 'en');

      final restarted = makeNotifier();
      final settings = await ready(restarted);
      expect(settings.language, 'en');
    });
  });
}
