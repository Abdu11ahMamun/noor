import 'package:flutter/material.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/noor_colors.dart';

/// One notification-anchor choice (ফজরের পরে / এশার পরে / নিজে ঠিক করব).
/// [value] is the raw `notif_anchor` setting value ('fajr'/'isha'/'custom').
class AnchorOption {
  const AnchorOption(this.value, this.label);

  final String value;
  final String label;
}

/// The 3 anchor choices, in the same order the master spec and onboarding
/// have always shown them.
const anchorOptions = [
  AnchorOption('fajr', S.afterFajr),
  AnchorOption('isha', S.afterIsha),
  AnchorOption('custom', S.ownChoice),
];

/// A selectable anchor-choice card — extracted from OnboardingScreen on
/// its 2nd use (Settings' "শেখার সময়" section needs the exact same
/// picker to let a user change their anchor after onboarding, TRACKER
/// Sprint 7.2), same "extract on 2nd use" convention as GoldPill/PulseRing.
class AnchorCard extends StatelessWidget {
  const AnchorCard({
    super.key,
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final AnchorOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final noor = context.noor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: isSelected
              ? noor.teal.withValues(alpha: 0.08)
              : noor.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? noor.teal : noor.cardBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          option.label,
          style: isSelected
              ? AppTextStyles.bnBody.colored(noor.teal).weighted(FontWeight.w600)
              : AppTextStyles.bnBody.colored(noor.headingText),
        ),
      ),
    );
  }
}
