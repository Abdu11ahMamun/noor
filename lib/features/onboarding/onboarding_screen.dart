import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../../core/database/repositories.dart';
import '../../core/l10n/strings_bn.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../flashcard/flashcard_screen.dart';

final _selectedAnchorProvider = StateProvider.autoDispose<String?>(
  (ref) => null,
);

class _AnchorOption {
  const _AnchorOption(this.value, this.label);

  final String value;
  final String label;
}

final _anchorOptions = [
  _AnchorOption('fajr', S.afterFajr),
  _AnchorOption('isha', S.afterIsha),
  _AnchorOption('custom', S.ownChoice),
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
              Text(
                S.onboardingHeadline,
                textAlign: TextAlign.center,
                style: AppTextStyles.bnHeading.sized(24),
              ),
              const SizedBox(height: 12),
              Text(
                S.onboardingSubtext,
                textAlign: TextAlign.center,
                style: AppTextStyles.bnBody.colored(AppColors.inkSoft),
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
              ElevatedButton(
                onPressed: selectedAnchor == null
                    ? null
                    : () => _start(context, ref, selectedAnchor),
                child: Text(S.onboardingCta),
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
          style: isSelected
              ? AppTextStyles.bnBody.colored(AppColors.teal).weighted(FontWeight.w600)
              : AppTextStyles.bnBody,
        ),
      ),
    );
  }
}