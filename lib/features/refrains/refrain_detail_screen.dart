import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/refrains_repository.dart';
import '../../core/repositories/reviews_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';

/// Arabic phrases at or under this length (incl. spaces/diacritics) look
/// intentional at the flashcard's hero size; longer ones are cramped at
/// that size and read better at arabicLarge. A judgment-call threshold,
/// not a sourced constant.
const _kShortPhraseThreshold = 20;

class _RefrainDetailBundle {
  const _RefrainDetailBundle({
    required this.refrain,
    required this.groupRefrains,
    required this.linkedWords,
    required this.learnedWordIds,
  });

  final Refrain refrain;

  /// Every refrain in this refrain's group, in the same order as
  /// [RefrainsRepository.getRefrainsByGroup] — drives prev/next.
  final List<Refrain> groupRefrains;

  final List<Word> linkedWords;

  /// Learned (bucket >= 2) word ids — used to style word-bridge chips.
  final Set<int> learnedWordIds;
}

final _refrainDetailProvider =
    FutureProvider.autoDispose.family<_RefrainDetailBundle?, int>((
  ref,
  refrainId,
) async {
  final refrainsRepo = ref.watch(refrainsRepositoryProvider);
  final reviewsRepo = ref.watch(reviewsRepositoryProvider);

  final refrain = await refrainsRepo.getRefrainById(refrainId);
  if (refrain == null) return null;

  final groupRefrains = await refrainsRepo.getRefrainsByGroup(refrain.groupId);
  final linkedWords = await refrainsRepo.getLinkedWordsForRefrain(refrainId);
  final learnedWordIds = await reviewsRepo.getLearnedWordIds();

  return _RefrainDetailBundle(
    refrain: refrain,
    groupRefrains: groupRefrains,
    linkedWords: linkedWords,
    learnedWordIds: learnedWordIds,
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
  Color get gold => isDark ? AppColors.darkGold : AppColors.gold;
  Color get teal => isDark ? AppColors.darkTeal : AppColors.teal;
}

class RefrainDetailScreen extends ConsumerStatefulWidget {
  const RefrainDetailScreen({super.key, required this.refrainId});

  final int refrainId;

  @override
  ConsumerState<RefrainDetailScreen> createState() =>
      _RefrainDetailScreenState();
}

class _RefrainDetailScreenState extends ConsumerState<RefrainDetailScreen> {
  late int _currentId = widget.refrainId;

  @override
  Widget build(BuildContext context) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final bundleAsync = ref.watch(_refrainDetailProvider(_currentId));

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.refrains),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      // Brief local-DB read — no spinner per the app's "never spinners"
      // convention; the card simply appears once resolved.
      body: bundleAsync.when(
        data: (bundle) => bundle == null
            ? const SizedBox.shrink()
            : _DetailBody(
                palette: palette,
                bundle: bundle,
                onNavigate: (id) => setState(() => _currentId = id),
              ),
        loading: () => const SizedBox.shrink(),
        error: (error, stackTrace) => const SizedBox.shrink(),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.palette,
    required this.bundle,
    required this.onNavigate,
  });

  final _Palette palette;
  final _RefrainDetailBundle bundle;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final refrain = bundle.refrain;
    final index = bundle.groupRefrains.indexWhere((r) => r.id == refrain.id);
    final hasPrev = index > 0;
    final hasNext = index >= 0 && index < bundle.groupRefrains.length - 1;
    final isShort = refrain.arabic.length <= _kShortPhraseThreshold;
    final isPending = refrain.verificationStatus == 'pending';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: palette.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.cardBorder, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                refrain.arabic,
                textAlign: TextAlign.center,
                style: isShort
                    ? AppTextStyles.arabicHero
                    : AppTextStyles.arabicLarge,
              ),
              const SizedBox(height: 8),
              Text(
                refrain.transliteration,
                textAlign: TextAlign.center,
                style: AppTextStyles.bnCaption.colored(palette.caption),
              ),
              const SizedBox(height: 12),
              Text(
                refrain.bangla,
                textAlign: TextAlign.center,
                style: AppTextStyles.bnHeading.colored(palette.teal),
              ),
              const SizedBox(height: 4),
              Text(
                refrain.english,
                textAlign: TextAlign.center,
                style: AppTextStyles.bnCaption.colored(palette.caption),
              ),
              const SizedBox(height: 16),
              _OccurrencePill(
                palette: palette,
                refrain: refrain,
                isPending: isPending,
              ),
              if (bundle.linkedWords.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  S.wordBridgeCaption,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bnCaption.colored(palette.caption),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final word in bundle.linkedWords)
                      _WordBridgeChip(
                        palette: palette,
                        word: word,
                        isLearned: bundle.learnedWordIds.contains(word.id),
                      ),
                  ],
                ),
              ],
              if (refrain.teachingNoteBn != null) ...[
                const SizedBox(height: 20),
                Text(
                  refrain.teachingNoteBn!,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bnCaption.colored(palette.caption),
                ),
              ],
              const SizedBox(height: 24),
              _PrevNextRow(
                position: '${toBn(index + 1)}/${toBn(bundle.groupRefrains.length)}',
                palette: palette,
                onPrev: hasPrev
                    ? () => onNavigate(bundle.groupRefrains[index - 1].id)
                    : null,
                onNext: hasNext
                    ? () => onNavigate(bundle.groupRefrains[index + 1].id)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OccurrencePill extends StatelessWidget {
  const _OccurrencePill({
    required this.palette,
    required this.refrain,
    required this.isPending,
  });

  final _Palette palette;
  final Refrain refrain;
  final bool isPending;

  @override
  Widget build(BuildContext context) {
    final reference =
        'সূরা ${toBn(refrain.refSurah)}, আয়াত ${toBn(refrain.refAyah)}';
    final countText =
        isPending ? S.verificationPending : '${toBn(refrain.occurrenceCount)} বার';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: palette.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.gold, width: 1),
      ),
      child: Text(
        '$countText · $reference',
        style: AppTextStyles.bnCaption
            .colored(palette.gold)
            .weighted(FontWeight.bold),
      ),
    );
  }
}

class _WordBridgeChip extends StatelessWidget {
  const _WordBridgeChip({
    required this.palette,
    required this.word,
    required this.isLearned,
  });

  final _Palette palette;
  final Word word;
  final bool isLearned;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isLearned
            ? AppColors.sage.withValues(alpha: 0.15)
            : palette.cardBorder,
        borderRadius: BorderRadius.circular(20),
        border: isLearned ? Border.all(color: AppColors.sage, width: 1) : null,
      ),
      child: Text(
        word.banglaMeaning,
        style: AppTextStyles.bnCaption.colored(
          isLearned ? AppColors.sage : palette.caption,
        ),
      ),
    );
  }
}

class _PrevNextRow extends StatelessWidget {
  const _PrevNextRow({
    required this.position,
    required this.palette,
    required this.onPrev,
    required this.onNext,
  });

  /// "{current}/{total}" within the group, Bengali digits.
  final String position;
  final _Palette palette;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: onPrev,
          icon: const Icon(Icons.chevron_left),
          color: onPrev == null
              ? palette.caption.withValues(alpha: 0.4)
              : palette.headingText,
        ),
        Text(position, style: AppTextStyles.bnCaption.colored(palette.caption)),
        IconButton(
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
          color: onNext == null
              ? palette.caption.withValues(alpha: 0.4)
              : palette.headingText,
        ),
      ],
    );
  }
}
