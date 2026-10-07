import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/settings_repository.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/noor_colors.dart';
import '../../shared/widgets/anchor_card.dart';

final _selectedAnchorProvider = StateProvider.autoDispose<String?>(
  (ref) => null,
);

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedAnchor = ref.watch(_selectedAnchorProvider);
    final palette = context.noor;

    return Scaffold(
      backgroundColor: palette.pageBg,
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
                style: AppTextStyles.bnBody.colored(palette.caption),
              ),
              const SizedBox(height: 40),
              for (final option in anchorOptions) ...[
                AnchorCard(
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
    final settingsRepo = ref.read(settingsRepositoryProvider);
    await settingsRepo.setSetting('notif_anchor', anchor);
    await settingsRepo.setSetting('onboarding_done', 'true');
    if (!context.mounted) return;

    Navigator.of(context).pushReplacementNamed(AppRoutes.flashcard);
  }
}