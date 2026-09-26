import 'package:flutter/material.dart';

import '../../core/theme/app_text_styles.dart';

/// A centered, warm "not ready yet" message for any Games Hub screen that
/// needs to gracefully degrade when the user hasn't learned enough words
/// yet — extracted on 2nd use (Word Scramble had this pattern first;
/// Memory Match is the 2nd, TRACKER Sprint 6.2), same convention already
/// applied to GoldPill/PulseRing/GardenDotsStrip.
class GameEmptyState extends StatelessWidget {
  const GameEmptyState({super.key, required this.message, required this.color});

  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.bnBody.colored(color),
        ),
      ),
    );
  }
}
