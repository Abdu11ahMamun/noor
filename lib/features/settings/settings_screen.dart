import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/anchor_card.dart';
import 'settings_provider.dart';

/// The 4 discrete font-scale stops the slider offers, index-matched to
/// its `divisions: 3` (0..3).
const _fontScaleStops = [0.85, 1.0, 1.15, 1.3];

class _Palette {
  const _Palette(this.isDark);

  final bool isDark;

  Color get pageBg => isDark ? AppColors.darkBg : AppColors.parchment;
  Color get headingText => isDark ? AppColors.darkTextPri : AppColors.ink;
  Color get cardBg => isDark ? AppColors.darkSurface : AppColors.parchmentBright;
  Color get cardBorder =>
      isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
  Color get caption => isDark ? AppColors.darkTextSec : AppColors.inkSoft;
  Color get teal => isDark ? AppColors.darkTeal : AppColors.teal;
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.settings),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _SectionHeader(palette: palette, title: S.sectionLearningTime),
            const SizedBox(height: 12),
            for (final option in anchorOptions) ...[
              AnchorCard(
                key: ValueKey('anchor_${option.value}'),
                option: option,
                isSelected: settings.notifAnchor == option.value,
                onTap: () => notifier.setNotifAnchor(option.value),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 28),

            _SectionHeader(palette: palette, title: S.sectionDisplay),
            const SizedBox(height: 12),
            Text(
              S.themeLabel,
              style: AppTextStyles.bnBody.colored(palette.headingText),
            ),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'light', label: Text(S.themeLight)),
                ButtonSegment(value: 'dark', label: Text(S.themeDark)),
                ButtonSegment(value: 'system', label: Text(S.themeSystem)),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (selection) =>
                  notifier.setThemeMode(selection.first),
            ),
            const SizedBox(height: 24),
            Text(
              S.fontSizeLabel,
              style: AppTextStyles.bnBody.colored(palette.headingText),
            ),
            const SizedBox(height: 8),
            Slider(
              value: _fontScaleStops.indexOf(settings.fontScale).toDouble().clamp(
                    0,
                    _fontScaleStops.length - 1,
                  ),
              min: 0,
              max: (_fontScaleStops.length - 1).toDouble(),
              divisions: _fontScaleStops.length - 1,
              onChanged: (value) =>
                  notifier.setFontScale(_fontScaleStops[value.round()]),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: palette.cardBorder, width: 1),
              ),
              alignment: Alignment.center,
              // textScaler is applied explicitly here rather than relying
              // on the ambient MediaQuery — this preview must visibly
              // reflect the selected stop the instant it changes,
              // regardless of what wraps this screen (also makes the
              // effect directly testable without booting the whole app).
              child: Text(
                S.fontSizePreviewSample,
                key: const ValueKey('font_size_preview'),
                textScaler: TextScaler.linear(settings.fontScale),
                style: AppTextStyles.bnBody.colored(palette.headingText),
              ),
            ),
            const SizedBox(height: 28),

            _SectionHeader(palette: palette, title: S.sectionAudio),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                S.audioAutoplayLabel,
                style: AppTextStyles.bnBody.colored(palette.headingText),
              ),
              value: settings.audioAutoplay,
              onChanged: notifier.setAudioAutoplay,
            ),
            Text(
              S.audioComingSoonCaption,
              style: AppTextStyles.bnCaption.colored(palette.caption),
            ),
            const SizedBox(height: 28),

            _SectionHeader(palette: palette, title: S.sectionLanguage),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'bn', label: Text(S.languageBangla)),
                ButtonSegment(value: 'en', label: Text(S.languageEnglish)),
              ],
              selected: {settings.language},
              onSelectionChanged: (selection) =>
                  notifier.setLanguage(selection.first),
            ),
            const SizedBox(height: 8),
            Text(
              S.languageEnglishComingSoon,
              style: AppTextStyles.bnCaption.colored(palette.caption),
            ),
            const SizedBox(height: 36),

            Center(
              child: GestureDetector(
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
                child: Text(
                  S.about,
                  style: AppTextStyles.bnCaption.colored(palette.teal),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.palette, required this.title});

  final _Palette palette;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.bnSubheading.colored(palette.headingText),
    );
  }
}
