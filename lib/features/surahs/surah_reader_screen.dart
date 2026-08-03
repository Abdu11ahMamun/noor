import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/repositories/reviews_repository.dart';
import '../../core/repositories/surahs_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import '../word_detail/word_detail_sheet.dart';

class _AyahGroup {
  const _AyahGroup({
    required this.ayahNo,
    required this.words,
    required this.translation,
  });

  final int ayahNo;

  /// In wordPosition order.
  final List<SurahWord> words;
  final String? translation;
}

class _SurahReaderBundle {
  const _SurahReaderBundle({
    required this.surah,
    required this.ayahs,
    required this.learnedWordIds,
    required this.knownPercent,
  });

  final Surah surah;

  /// In ayahNo order.
  final List<_AyahGroup> ayahs;

  /// Learned (bucket >= 2) word ids — same source of truth as every other
  /// "known word" check in this app ([ReviewsRepository.getLearnedWordIds]).
  final Set<int> learnedWordIds;

  final double knownPercent;
}

final _surahReaderProvider =
    FutureProvider.autoDispose.family<_SurahReaderBundle?, int>((
  ref,
  surahId,
) async {
  final repo = ref.watch(surahsRepositoryProvider);
  final reviewsRepo = ref.watch(reviewsRepositoryProvider);

  final surah = await repo.getSurahById(surahId);
  if (surah == null) return null;

  final words = await repo.getSurahWords(surahId);
  final byAyah = <int, List<SurahWord>>{};
  for (final word in words) {
    byAyah.putIfAbsent(word.ayahNo, () => []).add(word);
  }
  final ayahNos = byAyah.keys.toList()..sort();

  final ayahs = <_AyahGroup>[];
  for (final ayahNo in ayahNos) {
    final translation = await repo.getAyahTranslation(surahId, ayahNo);
    ayahs.add(
      _AyahGroup(
        ayahNo: ayahNo,
        words: byAyah[ayahNo]!,
        translation: translation?.banglaText,
      ),
    );
  }

  return _SurahReaderBundle(
    surah: surah,
    ayahs: ayahs,
    learnedWordIds: await reviewsRepo.getLearnedWordIds(),
    knownPercent: await repo.getSurahKnownPercent(surahId),
  );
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
  Color get rubric => isDark ? AppColors.darkRubric : AppColors.rubric;
  Color get gold => isDark ? AppColors.darkGold : AppColors.gold;
}

class SurahReaderScreen extends ConsumerStatefulWidget {
  const SurahReaderScreen({super.key, required this.surahId});

  final int surahId;

  @override
  ConsumerState<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<SurahReaderScreen> {
  final _scrollController = ScrollController();
  List<GlobalKey> _ayahKeys = [];
  int _currentAyahIndex = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateCurrentAyah);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateCurrentAyah);
    _scrollController.dispose();
    super.dispose();
  }

  void _ensureKeys(int count) {
    if (_ayahKeys.length == count) return;
    _ayahKeys = List.generate(count, (_) => GlobalKey());
  }

  /// Finds the topmost ayah block whose top has scrolled to (or past) the
  /// app bar, by measuring each ayah's actual on-screen RenderBox
  /// position rather than an estimated per-item height. Ayah blocks vary
  /// hugely in rendered height (word count differs ayah-to-ayah, unlike
  /// Day Path's near-uniform day rows), so a fixed-height estimate would
  /// drift badly here — real measurement is the only reliable option.
  void _updateCurrentAyah() {
    if (_ayahKeys.isEmpty || !mounted) return;
    final topThreshold =
        MediaQuery.of(context).padding.top + kToolbarHeight + 40;

    var current = 0;
    for (var i = 0; i < _ayahKeys.length; i++) {
      final box =
          _ayahKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      final y = box.localToGlobal(Offset.zero).dy;
      if (y <= topThreshold) current = i;
    }
    if (current != _currentAyahIndex) {
      setState(() => _currentAyahIndex = current);
    }
  }

  void _goToNextAyah(int totalAyahs) {
    if (_currentAyahIndex >= totalAyahs - 1) return;
    final nextIndex = _currentAyahIndex + 1;
    final nextContext = _ayahKeys[nextIndex].currentContext;
    if (nextContext == null) return;
    Scrollable.ensureVisible(
      nextContext,
      duration: const Duration(milliseconds: 300),
      alignment: 0.0,
    );
    setState(() => _currentAyahIndex = nextIndex);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final bundleAsync = ref.watch(_surahReaderProvider(widget.surahId));

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: Text(bundleAsync.asData?.value?.surah.nameBn ?? ''),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      body: bundleAsync.when(
        // Brief local-DB read — no spinner per the app's "never spinners"
        // convention; the content simply appears once resolved.
        loading: () => const SizedBox.shrink(),
        error: (error, stackTrace) => const SizedBox.shrink(),
        data: (bundle) {
          if (bundle == null) return const SizedBox.shrink();
          _ensureKeys(bundle.ayahs.length);
          return SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _QuickFactsCard(palette: palette, surah: bundle.surah),
                const SizedBox(height: 20),
                for (var i = 0; i < bundle.ayahs.length; i++) ...[
                  _AyahBlock(
                    key: _ayahKeys[i],
                    palette: palette,
                    ayah: bundle.ayahs[i],
                    learnedWordIds: bundle.learnedWordIds,
                  ),
                  const SizedBox(height: 20),
                ],
                _CompletionCard(palette: palette, knownPercent: bundle.knownPercent),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: bundleAsync.asData?.value == null
          ? null
          : _StickyBar(
              palette: palette,
              current: _currentAyahIndex + 1,
              total: bundleAsync.asData!.value!.ayahs.length,
              onNext: () => _goToNextAyah(bundleAsync.asData!.value!.ayahs.length),
            ),
    );
  }
}

class _QuickFactsCard extends StatelessWidget {
  const _QuickFactsCard({required this.palette, required this.surah});

  final _Palette palette;
  final Surah surah;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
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
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        surah.nameAr,
                        style: AppTextStyles.arabicHero.colored(palette.headingText),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        surah.nameBn,
                        style: AppTextStyles.bnSubheading.colored(palette.headingText),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        surah.nameMeaningBn,
                        style: AppTextStyles.bnCaption.colored(palette.caption),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _Tag(text: '${toBn(surah.ayatCount)} আয়াত', palette: palette),
                          const SizedBox(width: 8),
                          _Tag(text: surah.revelation, palette: palette),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.palette});

  final String text;
  final _Palette palette;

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

class _AyahBlock extends StatelessWidget {
  const _AyahBlock({
    super.key,
    required this.palette,
    required this.ayah,
    required this.learnedWordIds,
  });

  final _Palette palette;
  final _AyahGroup ayah;
  final Set<int> learnedWordIds;

  @override
  Widget build(BuildContext context) {
    final fullArabic = ayah.words.map((w) => w.arabic).join(' ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'আয়াত ${toBn(ayah.ayahNo)}',
          style: AppTextStyles.bnCaption.colored(palette.rubric).weighted(FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Directionality(
          textDirection: TextDirection.rtl,
          child: Text(
            fullArabic,
            textAlign: TextAlign.right,
            style: AppTextStyles.arabicLarge.colored(palette.headingText),
          ),
        ),
        const SizedBox(height: 12),
        Directionality(
          textDirection: TextDirection.rtl,
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final word in ayah.words)
                _WordCell(
                  palette: palette,
                  word: word,
                  isKnown: word.linkedWordId != null &&
                      learnedWordIds.contains(word.linkedWordId),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.parchmentBright,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.cardBorder, width: 1),
          ),
          child: Text(
            ayah.translation ?? '',
            style: AppTextStyles.bnBody.colored(AppColors.ink),
          ),
        ),
      ],
    );
  }
}

class _WordCell extends StatelessWidget {
  const _WordCell({
    required this.palette,
    required this.word,
    required this.isKnown,
  });

  final _Palette palette;
  final SurahWord word;
  final bool isKnown;

  @override
  Widget build(BuildContext context) {
    final cell = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border(
          bottom: BorderSide(
            color: isKnown ? AppColors.sage : Colors.transparent,
            width: 2,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(word.arabic, style: AppTextStyles.arabicInline.colored(palette.headingText)),
          const SizedBox(height: 2),
          Text(
            word.banglaGloss,
            style: AppTextStyles.bnCaption.colored(
              isKnown ? AppColors.sage : palette.caption,
            ),
          ),
        ],
      ),
    );

    // Cells with no vocab-list link stay non-interactive — there's
    // nothing to show for them in the Word Detail sheet.
    final linkedWordId = word.linkedWordId;
    if (linkedWordId == null) return cell;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showWordDetailSheet(context, linkedWordId),
      child: cell,
    );
  }
}

class _CompletionCard extends StatelessWidget {
  const _CompletionCard({required this.palette, required this.knownPercent});

  final _Palette palette;
  final double knownPercent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: palette.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.gold, width: 1.5),
      ),
      child: Column(
        children: [
          Icon(Icons.star, color: palette.gold, size: 20),
          const SizedBox(height: 16),
          Text(
            '${toBn(knownPercent.round())}%',
            style: AppTextStyles.numeralDisplay.colored(palette.gold),
          ),
          const SizedBox(height: 8),
          Text(
            'শব্দ আপনি আগে থেকেই জানতেন',
            textAlign: TextAlign.center,
            style: AppTextStyles.bnBody.colored(palette.headingText),
          ),
        ],
      ),
    );
  }
}

class _StickyBar extends StatelessWidget {
  const _StickyBar({
    required this.palette,
    required this.current,
    required this.total,
    required this.onNext,
  });

  final _Palette palette;
  final int current;
  final int total;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final isLast = current >= total;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: palette.cardBg,
          border: Border(top: BorderSide(color: palette.cardBorder, width: 1)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'আয়াত ${toBn(current)}/${toBn(total)}',
              style: AppTextStyles.bnCaption.colored(palette.caption),
            ),
            TextButton(
              onPressed: isLast ? null : onNext,
              child: const Text('পরের আয়াত →'),
            ),
          ],
        ),
      ),
    );
  }
}
