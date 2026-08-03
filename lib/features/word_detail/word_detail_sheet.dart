import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/reviews_repository.dart' show GardenState;
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import '../../shared/widgets/gold_pill.dart';
import 'word_detail_provider.dart';

/// The one integration point every screen should use to show a word's
/// detail — Surah Reader today, 99 Names and any future vocab browsing UI
/// later (TRACKER: universal word detail chunk).
Future<void> showWordDetailSheet(BuildContext context, int wordId) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _WordDetailSheet(wordId: wordId),
  );
}

class _Palette {
  const _Palette(this.isDark);

  final bool isDark;

  Color get sheetBg => isDark ? AppColors.darkSurface : AppColors.parchmentBright;
  Color get headingText => isDark ? AppColors.darkTextPri : AppColors.ink;
  Color get caption => isDark ? AppColors.darkTextSec : AppColors.inkSoft;
  Color get teal => isDark ? AppColors.darkTeal : AppColors.teal;
  Color get handle => isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
}

class _WordDetailSheet extends ConsumerWidget {
  const _WordDetailSheet({required this.wordId});

  final int wordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final dataAsync = ref.watch(wordDetailProvider(wordId));

    return Container(
      decoration: BoxDecoration(
        color: palette.sheetBg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      child: SafeArea(
        top: false,
        child: dataAsync.when(
          // Brief local-DB read — no spinner per the app's "never
          // spinners" convention; the content simply appears once
          // resolved.
          loading: () => const SizedBox(height: 120),
          error: (error, stackTrace) => const SizedBox(height: 120),
          data: (data) {
            if (data == null) return const SizedBox(height: 120);
            return _WordDetailContent(palette: palette, data: data);
          },
        ),
      ),
    );
  }
}

class _WordDetailContent extends StatelessWidget {
  const _WordDetailContent({required this.palette, required this.data});

  final _Palette palette;
  final WordDetailData data;

  @override
  Widget build(BuildContext context) {
    final word = data.word;
    final hasRoot = word.root != null && word.root != 'none';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: palette.handle,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          word.arabic,
          style: AppTextStyles.arabicLarge.colored(palette.headingText),
        ),
        const SizedBox(height: 6),
        Text(
          word.transliteration,
          style: AppTextStyles.bnCaption.colored(palette.caption),
        ),
        const SizedBox(height: 12),
        Text(
          word.banglaMeaning,
          style: AppTextStyles.bnHeading.colored(palette.teal),
        ),
        const SizedBox(height: 4),
        Text(
          word.englishMeaning,
          style: AppTextStyles.bnCaption.colored(palette.caption),
        ),
        if (hasRoot) ...[
          const SizedBox(height: 12),
          GoldPill(text: word.root!),
        ],
        const SizedBox(height: 20),
        Text(
          '${toBnFormatted(word.occurrenceCount)} বার কুরআনে এসেছে',
          style: AppTextStyles.numeralDisplay.sized(20).colored(palette.headingText),
        ),
        if (word.occurrenceNote != null) ...[
          const SizedBox(height: 4),
          Text(
            word.occurrenceNote!,
            style: AppTextStyles.bnCaption.colored(palette.caption),
          ),
        ],
        if (word.verificationStatus == 'pending') ...[
          const SizedBox(height: 4),
          Text(
            S.verificationPending,
            style: AppTextStyles.bnCaption.colored(palette.caption),
          ),
        ],
        const SizedBox(height: 20),
        _GardenStatusRow(palette: palette, data: data),
        const SizedBox(height: 12),
        Text(
          '${S.whereLearned}: দিন ${toBn(word.dayNumber)}',
          style: AppTextStyles.bnCaption.colored(palette.caption),
        ),
      ],
    );
  }
}

class _GardenStatusRow extends StatelessWidget {
  const _GardenStatusRow({required this.palette, required this.data});

  final _Palette palette;
  final WordDetailData data;

  @override
  Widget build(BuildContext context) {
    final Color dotColor;
    final String label;
    switch (data.gardenState) {
      case GardenState.healthy:
        dotColor = AppColors.sage;
        label = S.gardenHealthy;
      case GardenState.fading:
        dotColor = AppColors.goldLight;
        label = S.gardenFading;
      case GardenState.wilting:
        dotColor = AppColors.rubric;
        label = S.gardenWilting;
      case null:
        // Never attempted — a 4th case getGardenPreview's 3-state scheme
        // doesn't cover, since that preview only samples rows that
        // already exist.
        dotColor = palette.caption;
        label = S.gardenNotYetLearned;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: AppTextStyles.bnCaption.colored(palette.caption)),
      ],
    );
  }
}
