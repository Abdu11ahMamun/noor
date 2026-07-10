import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/database/repositories.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/bn_digits.dart';
import '../home/home_screen.dart';

const _placeholderAyah = 'قُلْ هُوَ اللَّهُ أَحَدٌ';

final _dayWordsProvider = FutureProvider.autoDispose<List<Word>>((ref) {
  final db = ref.watch(databaseProvider);
  return getWordsForDay(db, 1);
});

class FlashcardScreen extends ConsumerStatefulWidget {
  const FlashcardScreen({super.key});

  @override
  ConsumerState<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends ConsumerState<FlashcardScreen> {
  int _wordIndex = 0;
  int _stage = 1;
  bool _stage4Ready = false;
  bool _completed = false;

  void _goToStage(int stage) {
    setState(() {
      _stage = stage;
      if (stage == 4) {
        _stage4Ready = false;
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted && _stage == 4) setState(() => _stage4Ready = true);
        });
      }
    });
  }

  void _handleCtaTap() {
    if (_stage < 4) {
      _goToStage(_stage + 1);
    } else {
      _goToStage(5);
    }
  }

  Future<void> _onConfidence(Word word, int bucket, int wordCount) async {
    final db = ref.read(databaseProvider);
    await recordReview(db, wordRef: 'word_${word.id}', bucket: bucket);
    if (!mounted) return;

    if (_wordIndex + 1 >= wordCount) {
      setState(() => _completed = true);
    } else {
      setState(() {
        _wordIndex++;
        _stage = 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final wordsAsync = ref.watch(_dayWordsProvider);

    return Scaffold(
      backgroundColor: AppColors.parchment,
      body: SafeArea(
        child: wordsAsync.when(
          data: (words) {
            if (_completed) return _buildCompletion(context);
            if (words.isEmpty) {
              return const Center(
                child: Text(
                  'আজকের কোনো শব্দ পাওয়া যায়নি',
                  style: TextStyle(fontFamily: 'NotoSansBengali'),
                ),
              );
            }
            final word = words[_wordIndex];
            return Center(child: _buildCard(word, words.length));
          },
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.teal),
          ),
          error: (error, stackTrace) => Center(
            child: Text(
              'ত্রুটি: $error',
              style: const TextStyle(fontFamily: 'NotoSansBengali'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(Word word, int wordCount) {
    return SingleChildScrollView(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.parchmentBright,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDots(),
            const SizedBox(height: 24),
            _buildStageContent(word),
            const SizedBox(height: 32),
            if (_stage <= 4)
              _buildCta(
                _ctaLabel(_stage),
                enabled: _stage != 4 || _stage4Ready,
                onTap: _handleCtaTap,
              ),
            if (_stage == 5) _buildConfidenceRow(word, wordCount),
          ],
        ),
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (i) {
        final stageNum = i + 1;
        final reached = stageNum <= _stage;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: reached ? AppColors.teal : AppColors.parchmentDeep,
          ),
        );
      }),
    );
  }

  String _ctaLabel(int stage) {
    switch (stage) {
      case 1:
        return 'শব্দটি দেখি';
      case 2:
        return 'আয়াতে দেখি';
      case 3:
        return 'নিজের ভাষায় বলি';
      default:
        return 'বুঝেছি →';
    }
  }

  Widget _buildCta(
    String label, {
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return AnimatedOpacity(
      opacity: enabled ? 1 : 0,
      duration: const Duration(milliseconds: 400),
      child: IgnorePointer(
        ignoring: !enabled,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: enabled ? onTap : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'NotoSansBengali',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStageContent(Word word) {
    switch (_stage) {
      case 1:
        return _stage1NumberHook(word);
      case 2:
        return _stage2Reveal(word);
      case 3:
        return _stage3Context(word);
      case 4:
        return _stage4SelfExplain();
      default:
        return _stage5Prompt();
    }
  }

  Widget _stage1NumberHook(Word word) {
    return Column(
      children: [
        const Text(
          'কুরআনে এই শব্দটি এসেছে —',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'NotoSansBengali',
            fontSize: 14,
            color: AppColors.inkSoft,
          ),
        ),
        const SizedBox(height: 16),
        TweenAnimationBuilder<int>(
          key: ValueKey('count_${word.id}'),
          tween: IntTween(begin: 0, end: word.occurrenceCount),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOut,
          builder: (context, value, child) => Text(
            toBnFormatted(value),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: AppColors.gold,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          '…বার! কী হতে পারে শব্দটি?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'NotoSansBengali',
            fontSize: 14,
            color: AppColors.inkSoft,
          ),
        ),
      ],
    );
  }

  Widget _stage2Reveal(Word word) {
    final hasRoot = word.root != null && word.root != 'none';
    return Column(
      children: [
        _AudioButton(onTap: () {}),
        const SizedBox(height: 20),
        Text(
          word.arabic,
          style: const TextStyle(
            fontFamily: 'Amiri',
            fontSize: 44,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          word.transliteration,
          style: const TextStyle(
            fontFamily: 'NotoSansBengali',
            fontSize: 14,
            color: AppColors.inkSoft,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          word.banglaMeaning,
          style: const TextStyle(
            fontFamily: 'NotoSerifBengali',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppColors.teal,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          word.englishMeaning,
          style: const TextStyle(
            fontFamily: 'NotoSansBengali',
            fontSize: 13,
            color: AppColors.inkSoft,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            if (hasRoot) _GoldPill(text: word.root!),
            _Chip(text: word.wordType),
          ],
        ),
      ],
    );
  }

  Widget _stage3Context(Word word) {
    return Column(
      children: [
        const Text(
          'আয়াতে ব্যবহার',
          style: TextStyle(
            fontFamily: 'NotoSansBengali',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.gold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 20),
        _highlightedAyah(word),
        const SizedBox(height: 16),
        const Text(
          'বলুন, তিনিই আল্লাহ, এক ও অদ্বিতীয়।',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'NotoSansBengali',
            fontSize: 15,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'সূরা আল-ইখলাস, আয়াত ১',
          style: TextStyle(
            fontFamily: 'NotoSansBengali',
            fontSize: 13,
            color: AppColors.rubric,
          ),
        ),
      ],
    );
  }

  Widget _highlightedAyah(Word word) {
    if (!_placeholderAyah.contains(word.arabic)) {
      return const Text(
        _placeholderAyah,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: 28,
          color: AppColors.ink,
        ),
      );
    }

    final parts = _placeholderAyah.split(word.arabic);
    final spans = <TextSpan>[];
    for (var i = 0; i < parts.length; i++) {
      spans.add(TextSpan(text: parts[i]));
      if (i != parts.length - 1) {
        spans.add(
          TextSpan(
            text: word.arabic,
            style: const TextStyle(
              color: AppColors.teal,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }
    }

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: const TextStyle(
          fontFamily: 'Amiri',
          fontSize: 28,
          color: AppColors.ink,
        ),
        children: spans,
      ),
    );
  }

  Widget _stage4SelfExplain() {
    return const Column(
      children: [
        Icon(Icons.edit_outlined, size: 48, color: AppColors.gold),
        SizedBox(height: 20),
        Text(
          'নিজের ভাষায় বলুন — এই শব্দের অর্থ কী?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'NotoSansBengali',
            fontSize: 16,
            color: AppColors.ink,
          ),
        ),
        SizedBox(height: 8),
        Text(
          '(জোরে বলুন বা মনে মনে ভাবুন)',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'NotoSansBengali',
            fontSize: 13,
            color: AppColors.inkSoft,
          ),
        ),
      ],
    );
  }

  Widget _stage5Prompt() {
    return const Text(
      'এই শব্দটি মনে রাখা আপনার জন্য —',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: 'NotoSansBengali',
        fontSize: 16,
        color: AppColors.ink,
      ),
    );
  }

  Widget _buildConfidenceRow(Word word, int wordCount) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Row(
        children: [
          Expanded(
            child: _ConfidenceButton(
              label: 'কঠিন',
              color: AppColors.rubric,
              onTap: () => _onConfidence(word, 1, wordCount),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ConfidenceButton(
              label: 'মোটামুটি',
              color: AppColors.gold,
              onTap: () => _onConfidence(word, 2, wordCount),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ConfidenceButton(
              label: 'সহজ',
              color: AppColors.sage,
              onTap: () => _onConfidence(word, 3, wordCount),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletion(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'আজকের ৫টি শব্দ শেষ! ✦',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'NotoSerifBengali',
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'হোমে ফিরি',
                  style: TextStyle(
                    fontFamily: 'NotoSansBengali',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AudioButton extends StatelessWidget {
  const _AudioButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 48,
        height: 48,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.teal,
        ),
        child: const Icon(Icons.play_arrow, color: Colors.white),
      ),
    );
  }
}

class _GoldPill extends StatelessWidget {
  const _GoldPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold, width: 1),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Amiri',
          fontSize: 16,
          color: AppColors.gold,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.parchmentDeep,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'NotoSansBengali',
          fontSize: 13,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }
}

class _ConfidenceButton extends StatelessWidget {
  const _ConfidenceButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.1),
          side: BorderSide(color: color, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'NotoSansBengali',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }
}
