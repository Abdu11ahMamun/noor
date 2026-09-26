import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'pulse_ring.dart';

/// Beads per traditional tasbih lap — shared by the Home quick-counter
/// card and the full Pocket Tasbih screen so both wrap the ring (and
/// celebrate a completed lap) at the same count.
const kTasbihLapSize = 33;

/// A ring of small "beads" — [filledCount] of [totalBeads] are gold-filled
/// (already counted), the rest are hollow outlines, and the most recently
/// filled bead pulses. Extracted once both Home's quick counter card and
/// the full Pocket Tasbih screen needed the same visual (a physical
/// tasbih's rhythm of beads filling as you count), rather than
/// duplicating the ring math twice. Purely presentational — tap handling
/// is the caller's responsibility.
class BeadRing extends StatelessWidget {
  const BeadRing({
    super.key,
    required this.totalBeads,
    required this.filledCount,
    required this.diameter,
    this.centerChild,
    this.filledColor = AppColors.gold,
    this.pulseColor = AppColors.tealDeep,
  });

  final int totalBeads;
  final int filledCount;
  final double diameter;
  final Widget? centerChild;
  final Color filledColor;
  final Color pulseColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outline = isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
    final center = diameter / 2;
    final trackRadius = center * 0.86;
    final baseBeadSize = diameter * 0.07;

    return SizedBox(
      width: diameter,
      height: diameter,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (centerChild != null) centerChild!,
          for (var i = 0; i < totalBeads; i++)
            _positionedBead(
              index: i,
              center: center,
              trackRadius: trackRadius,
              baseBeadSize: baseBeadSize,
              outline: outline,
            ),
        ],
      ),
    );
  }

  Widget _positionedBead({
    required int index,
    required double center,
    required double trackRadius,
    required double baseBeadSize,
    required Color outline,
  }) {
    final isFilled = index < filledCount;
    final isActive = filledCount > 0 && index == filledCount - 1;
    final size = isActive ? baseBeadSize * 1.7 : baseBeadSize;
    final angle = index / totalBeads * 2 * pi - pi / 2;
    final dx = center + trackRadius * cos(angle) - size / 2;
    final dy = center + trackRadius * sin(angle) - size / 2;

    Widget dot = Container(
      key: ValueKey('bead_ring_dot_$index'),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isFilled ? filledColor : null,
        border: Border.all(color: outline, width: 1.5),
      ),
    );

    if (isActive) {
      dot = PulseRing(color: pulseColor, size: size, child: dot);
    }

    return Positioned(left: dx, top: dy, child: dot);
  }
}
