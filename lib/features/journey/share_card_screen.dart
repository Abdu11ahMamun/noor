import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/words_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import '../home/home_provider.dart' show homeSummaryProvider;
import 'journey_provider.dart';

enum ShareTemplate { coverage, milestone, fatiha }

/// Whether day 7 (Al-Fatiha's unique vocabulary) is complete — gates the
/// fatiha template. Reuses [WordsRepository.isDayComplete] directly
/// rather than any derived/cached value.
final _fatihaCompleteProvider = FutureProvider.autoDispose<bool>((ref) {
  return ref.watch(wordsRepositoryProvider).isDayComplete(7);
});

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

class ShareCardScreen extends ConsumerStatefulWidget {
  const ShareCardScreen({super.key, this.shareOverride});

  /// Test seam: when provided, called with the captured PNG bytes instead
  /// of invoking the real OS share sheet — lets tests verify the
  /// capture-and-share flow actually runs without hitting a platform
  /// channel that has no test-harness implementation.
  final Future<void> Function(Uint8List pngBytes)? shareOverride;

  @override
  ConsumerState<ShareCardScreen> createState() => _ShareCardScreenState();
}

class _ShareCardScreenState extends ConsumerState<ShareCardScreen> {
  final _previewKey = GlobalKey();
  ShareTemplate _selected = ShareTemplate.coverage;

  Future<void> _handleShare() async {
    final boundary = _previewKey.currentContext!.findRenderObject()
        as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();

    if (widget.shareOverride != null) {
      await widget.shareOverride!(bytes);
      return;
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(bytes, mimeType: 'image/png', name: 'noor_share.png'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final coverageAsync = ref.watch(homeSummaryProvider);
    final journeyAsync = ref.watch(journeySummaryProvider);
    final fatihaAsync = ref.watch(_fatihaCompleteProvider);

    final coveragePercent = coverageAsync.asData?.value.coveragePercent ?? 0.0;
    final totalWordsLearned = journeyAsync.asData?.value.totalWordsLearned ?? 0;
    final fatihaComplete = fatihaAsync.asData?.value ?? false;

    final available = <ShareTemplate>[
      ShareTemplate.coverage,
      if (totalWordsLearned > 0) ShareTemplate.milestone,
      if (fatihaComplete) ShareTemplate.fatiha,
    ];
    if (!available.contains(_selected)) _selected = ShareTemplate.coverage;

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.shareCard),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final template in available) ...[
                    _TemplateThumb(
                      palette: palette,
                      template: template,
                      selected: _selected == template,
                      onTap: () => setState(() => _selected = template),
                    ),
                    const SizedBox(width: 12),
                  ],
                ],
              ),
              const SizedBox(height: 24),
              RepaintBoundary(
                key: _previewKey,
                child: _SharePreviewCard(
                  template: _selected,
                  coveragePercent: coveragePercent,
                  totalWordsLearned: totalWordsLearned,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleShare,
                  child: const Text(S.shareCta),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TemplateThumb extends StatelessWidget {
  const _TemplateThumb({
    required this.palette,
    required this.template,
    required this.selected,
    required this.onTap,
  });

  final _Palette palette;
  final ShareTemplate template;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon {
    switch (template) {
      case ShareTemplate.coverage:
        return Icons.pie_chart;
      case ShareTemplate.milestone:
        return Icons.emoji_events;
      case ShareTemplate.fatiha:
        return Icons.auto_awesome;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? AppColors.gold.withValues(alpha: 0.15) : null,
          border: Border.all(
            color: selected ? AppColors.gold : palette.cardBorder,
            width: selected ? 2 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          _icon,
          color: selected ? AppColors.gold : palette.caption,
        ),
      ),
    );
  }
}

class _SharePreviewCard extends StatelessWidget {
  const _SharePreviewCard({
    required this.template,
    required this.coveragePercent,
    required this.totalWordsLearned,
  });

  final ShareTemplate template;
  final double coveragePercent;
  final int totalWordsLearned;

  String get _statLine {
    switch (template) {
      case ShareTemplate.coverage:
        return 'আমি এখন কুরআনের ${toBn(coveragePercent.round())}% শব্দ চিনি';
      case ShareTemplate.milestone:
        return '${toBn(totalWordsLearned)} শব্দ শিখেছি ✓';
      case ShareTemplate.fatiha:
        return 'আমি এখন সূরা ফাতিহার প্রতিটি শব্দ বুঝি';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.parchmentBright,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.parchmentDeep, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            S.appName,
            style: AppTextStyles.bnSubheading.colored(AppColors.teal),
          ),
          const SizedBox(height: 20),
          Text(
            _statLine,
            textAlign: TextAlign.center,
            style: AppTextStyles.bnHeading.colored(AppColors.ink),
          ),
          const SizedBox(height: 20),
          Text(
            'বিনামূল্যে · অফলাইন',
            style: AppTextStyles.bnCaption.colored(AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}
