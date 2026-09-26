import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/settings_repository.dart';

/// All user-adjustable app settings, backed 1:1 by string rows in the
/// `settings` table (key/value). Defaults here are what a FRESH install
/// gets before the user ever touches Settings — a fresh DB only has
/// `notif_anchor`/`onboarding_done` (written by onboarding), so every
/// other field must have a sensible default rather than null/crash.
class AppSettings {
  const AppSettings({
    this.notifAnchor = 'fajr',
    this.fontScale = 1.0,
    this.themeMode = 'system',
    this.audioAutoplay = true,
    this.language = 'bn',
  });

  /// 'fajr' | 'isha' | 'custom' — set during onboarding; Settings is the
  /// first place a user can ever change it afterward (TRACKER Sprint 7.2
  /// closed this real gap).
  final String notifAnchor;

  /// 0.85 | 1.0 | 1.15 | 1.3 — the 4 discrete stops offered by the
  /// Settings screen's slider.
  final double fontScale;

  /// 'light' | 'dark' | 'system'.
  final String themeMode;

  /// Not wired to any real audio playback yet — no audio assets exist in
  /// this build (see Settings screen's honest caption) — but the setting
  /// itself exists now so it isn't a missing piece to retrofit later.
  final bool audioAutoplay;

  /// 'bn' | 'en'. Saved for real, but 'en' does not yet change any
  /// rendered UI text — there is no English string set in this codebase
  /// yet (see Settings screen's caption). A genuine stub, not overstated.
  final String language;

  AppSettings copyWith({
    String? notifAnchor,
    double? fontScale,
    String? themeMode,
    bool? audioAutoplay,
    String? language,
  }) {
    return AppSettings(
      notifAnchor: notifAnchor ?? this.notifAnchor,
      fontScale: fontScale ?? this.fontScale,
      themeMode: themeMode ?? this.themeMode,
      audioAutoplay: audioAutoplay ?? this.audioAutoplay,
      language: language ?? this.language,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier({required SettingsRepository repository})
      : _repository = repository,
        super(const AppSettings()) {
    _load();
  }

  final SettingsRepository _repository;

  Future<void> _load() async {
    final notifAnchor = await _repository.getSetting('notif_anchor');
    final fontScaleRaw = await _repository.getSetting('font_scale');
    final themeMode = await _repository.getSetting('theme_mode');
    final audioAutoplayRaw = await _repository.getSetting('audio_autoplay');
    final language = await _repository.getSetting('language');

    if (!mounted) return;
    state = AppSettings(
      notifAnchor: notifAnchor ?? state.notifAnchor,
      fontScale: fontScaleRaw == null
          ? state.fontScale
          : double.tryParse(fontScaleRaw) ?? state.fontScale,
      themeMode: themeMode ?? state.themeMode,
      audioAutoplay: audioAutoplayRaw == null
          ? state.audioAutoplay
          : audioAutoplayRaw == 'true',
      language: language ?? state.language,
    );
  }

  /// Every setter applies AND persists immediately — there is no separate
  /// "save" button anywhere in this screen by design.
  Future<void> setNotifAnchor(String value) async {
    state = state.copyWith(notifAnchor: value);
    await _repository.setSetting('notif_anchor', value);
  }

  Future<void> setFontScale(double value) async {
    state = state.copyWith(fontScale: value);
    await _repository.setSetting('font_scale', value.toString());
  }

  Future<void> setThemeMode(String value) async {
    state = state.copyWith(themeMode: value);
    await _repository.setSetting('theme_mode', value);
  }

  Future<void> setAudioAutoplay(bool value) async {
    state = state.copyWith(audioAutoplay: value);
    await _repository.setSetting('audio_autoplay', value.toString());
  }

  Future<void> setLanguage(String value) async {
    state = state.copyWith(language: value);
    await _repository.setSetting('language', value);
  }
}

/// Deliberately NOT autoDispose — this is global app configuration
/// (main.dart watches it for theme/font-scale for as long as the app
/// runs), not a screen-scoped session.
final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>(
  (ref) => SettingsNotifier(repository: ref.watch(settingsRepositoryProvider)),
);
