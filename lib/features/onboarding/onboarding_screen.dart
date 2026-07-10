import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../../core/database/repositories.dart';
import '../../core/theme/app_colors.dart';
import '../flashcard/flashcard_screen.dart';

final _selectedAnchorProvider = StateProvider.autoDispose<String?>(
  (ref) => null,
);

class _AnchorOption {
  const _AnchorOption(this.value, this.label);

  final String value;
  final String label;
}

const _anchorOptions = [
  _AnchorOption('fajr', 'ফজরের পরে'),
  _AnchorOption('isha', 'এশার পরে'),
  _AnchorOption('custom', 'নিজে ঠিক করব'),
];

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedAnchor = ref.watch(_selectedAnchorProvider);

    return Scaffold(
      backgroundColor: AppColors.parchment,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 48),
              const Text(
                '৫০ দিনে কুরআনের ৭৫% শব্দ চিনুন',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'NotoSerifBengali',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'প্রতিদিন মাত্র ৫টি শব্দ শিখুন — যে শব্দগুলো আপনি প্রতিদিন নামাযে পড়েন।',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'NotoSansBengali',
                  fontSize: 15,
                  color: AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 40),
              for (final option in _anchorOptions) ...[
                _AnchorCard(
                  option: option,
                  isSelected: selectedAnchor == option.value,
                  onTap: () => ref.read(_selectedAnchorProvider.notifier).state =
                      option.value,
                ),
                const SizedBox(height: 12),
              ],
              const Spacer(),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: selectedAnchor == null
                      ? null
                      : () => _start(context, ref, selectedAnchor),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    disabledBackgroundColor: AppColors.teal.withValues(
                      alpha: 0.4,
                    ),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'শুরু করি →',
                    style: TextStyle(
                      fontFamily: 'NotoSansBengali',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _start(
    BuildContext context,
    WidgetRef ref,
    String anchor,
  ) async {
    final db = ref.read(databaseProvider);
    await setSetting(db, 'notif_anchor', anchor);
    await setSetting(db, 'onboarding_done', 'true');
    if (!context.mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const FlashcardScreen()),
    );
  }
}

class _AnchorCard extends StatelessWidget {
  const _AnchorCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final _AnchorOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.teal.withValues(alpha: 0.08)
              : AppColors.parchmentBright,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.teal : AppColors.parchmentDeep,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          option.label,
          style: TextStyle(
            fontFamily: 'NotoSansBengali',
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? AppColors.teal : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
