import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import 'surah_list_provider.dart';

class SurahListScreen extends ConsumerWidget {
  const SurahListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.noor;
    final surahsAsync = ref.watch(surahListProvider);
    final surahs = surahsAsync.asData?.value ?? const [];

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.salahSurahs),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      // Brief local-DB read — no spinner per the app's "never spinners"
      // convention; the list simply appears once resolved.
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: surahs.length,
        itemBuilder: (context, index) {
          final surah = surahs[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SurahRow(palette: palette, surah: surah),
          );
        },
      ),
    );
  }
}

class _SurahRow extends StatelessWidget {
  const _SurahRow({required this.palette, required this.surah});

  final NoorColors palette;
  final SurahListItem surah;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).pushNamed(
        AppRoutes.surahReader,
        arguments: surah.id,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: palette.cardBg,
            border: Border.all(color: palette.cardBorder, width: 1),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4, color: palette.rubric),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                surah.nameBn,
                                style: AppTextStyles.bnSubheading
                                    .colored(palette.headingText),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              surah.nameAr,
                              style: AppTextStyles.arabicInline
                                  .colored(palette.rubric),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _Tag(text: '${toBn(surah.ayatCount)} আয়াত', palette: palette),
                            const SizedBox(width: 8),
                            _Tag(text: surah.revelation, palette: palette),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: surah.completedRatio.clamp(0.0, 1.0),
                            minHeight: 6,
                            backgroundColor: palette.cardBorder,
                            valueColor: AlwaysStoppedAnimation(palette.rubric),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.palette});

  final String text;
  final NoorColors palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: palette.cardBorder,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: AppTextStyles.bnCaption.colored(palette.caption)),
    );
  }
}
