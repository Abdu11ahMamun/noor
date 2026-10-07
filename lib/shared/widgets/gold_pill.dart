import 'package:flutter/material.dart';

import '../../core/theme/app_text_styles.dart';
import '../../core/theme/noor_colors.dart';

/// A small gold-outlined pill for a short Arabic label (root, etc.) —
/// extracted from flashcard_screen.dart's stage-2 reveal so Word Detail
/// can reuse the same visual pattern instead of duplicating it.
class GoldPill extends StatelessWidget {
  const GoldPill({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final noor = context.noor;
    final gold = noor.gold;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold, width: 1),
      ),
      child: Text(
        text,
        style: AppTextStyles.arabicInline
            .colored(noor.goldText)
            .sized(16)
            .weighted(FontWeight.bold),
      ),
    );
  }
}
