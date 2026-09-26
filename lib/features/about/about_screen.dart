import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Where "ভুল রিপোর্ট করুন" sends its report — confirmed directly with the
/// app's owner rather than guessed, since nothing in the repo or
/// TRACKER.md specified a support address.
const _supportEmail = 'almamun613@gmail.com';

class _Palette {
  const _Palette(this.isDark);

  final bool isDark;

  Color get pageBg => isDark ? AppColors.darkBg : AppColors.parchment;
  Color get headingText => isDark ? AppColors.darkTextPri : AppColors.ink;
  Color get cardBg => isDark ? AppColors.darkSurface : AppColors.parchmentBright;
  Color get cardBorder =>
      isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
  Color get caption => isDark ? AppColors.darkTextSec : AppColors.inkSoft;
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, this.launchOverride});

  /// Test seam: when provided, called instead of the real url_launcher
  /// platform channel (which has no test-harness implementation) — same
  /// pattern as ShareCardScreen's `shareOverride`.
  final Future<bool> Function(Uri uri)? launchOverride;

  Future<void> _reportError() async {
    final uri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      query: 'subject=${Uri.encodeComponent(S.reportErrorSubject)}',
    );
    if (launchOverride != null) {
      await launchOverride!(uri);
      return;
    }
    await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.about),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                S.appName,
                textAlign: TextAlign.center,
                style: AppTextStyles.bnHeading.colored(palette.headingText),
              ),
              const SizedBox(height: 8),
              Text(
                S.missionStatement,
                textAlign: TextAlign.center,
                style: AppTextStyles.bnBody.colored(palette.caption),
              ),
              const SizedBox(height: 24),
              // Deliberately placed right after the mission statement,
              // near the top — not buried at the bottom (TRACKER's
              // explicit instruction for this button).
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const ValueKey('report_error_button'),
                  onPressed: _reportError,
                  icon: const Icon(Icons.flag_outlined),
                  label: const Text(S.reportError),
                ),
              ),
              const SizedBox(height: 36),
              Text(
                S.sourcesHeading,
                style: AppTextStyles.bnSubheading.colored(palette.headingText),
              ),
              const SizedBox(height: 12),
              _InfoCard(
                palette: palette,
                lines: const [S.sourceQuranicCorpus, S.sourceWordlistBasis],
              ),
              const SizedBox(height: 12),
              Text(
                S.contentReviewNote,
                style: AppTextStyles.bnCaption.colored(palette.caption),
              ),
              const SizedBox(height: 36),
              Text(
                '${S.versionLabel}: ${S.versionNumber}',
                textAlign: TextAlign.center,
                style: AppTextStyles.bnCaption.colored(palette.caption),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.palette, required this.lines});

  final _Palette palette;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < lines.length; i++) ...[
            Text(
              lines[i],
              style: AppTextStyles.bnBody.colored(palette.headingText),
            ),
            if (i != lines.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
