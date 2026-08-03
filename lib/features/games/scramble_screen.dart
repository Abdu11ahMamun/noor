import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/l10n/strings_bn.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'scramble_provider.dart';

/// Brightness-derived color roles — mirrors the other pushed screens'
/// own `_Palette`.
class _Palette {
  const _Palette(this.isDark);

  final bool isDark;

  Color get pageBg => isDark ? AppColors.darkBg : AppColors.parchment;
  Color get headingText => isDark ? AppColors.darkTextPri : AppColors.ink;
  Color get cardBg => isDark ? AppColors.darkSurface : AppColors.parchmentBright;
  Color get cardBorder =>
      isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
  Color get caption => isDark ? AppColors.darkTextSec : AppColors.inkSoft;
  Color get teal => isDark ? AppColors.darkTeal : AppColors.teal;
}

class ScrambleScreen extends ConsumerStatefulWidget {
  const ScrambleScreen({super.key});

  @override
  ConsumerState<ScrambleScreen> createState() => _ScrambleScreenState();
}

class _ScrambleScreenState extends ConsumerState<ScrambleScreen>
    with SingleTickerProviderStateMixin {
  // A newly-written shake — no existing shake animation was found anywhere
  // in flashcard/quiz. First use, so kept private here rather than
  // extracted; flag for extraction if a second screen ever needs one (same
  // "extract on 2nd use" call made for GoldPill/PulseRing/GardenDotsStrip).
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    // Built eagerly here rather than as a `late final` field initializer:
    // if the loading/empty state renders first and never references the
    // controller, a lazy initializer wouldn't run until dispose() touches
    // it for the first time — by then the widget is deactivated and
    // `vsync: this` fails (caught by the games hub navigation test).
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _handleCheck() {
    final correct = ref.read(scrambleProvider.notifier).checkAnswer();
    if (!correct) _shakeController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final state = ref.watch(scrambleProvider);

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.scramble),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      body: SafeArea(
        child: state.loading
            ? const Center(child: CircularProgressIndicator())
            : state.ayah == null
                ? _EmptyState(palette: palette)
                : _PuzzleBody(
                    palette: palette,
                    state: state,
                    shakeController: _shakeController,
                    onCheck: _handleCheck,
                  ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.palette});

  final _Palette palette;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          S.scrambleNotReady,
          textAlign: TextAlign.center,
          style: AppTextStyles.bnBody.colored(palette.caption),
        ),
      ),
    );
  }
}

class _PuzzleBody extends ConsumerWidget {
  const _PuzzleBody({
    required this.palette,
    required this.state,
    required this.shakeController,
    required this.onCheck,
  });

  final _Palette palette;
  final ScrambleState state;
  final AnimationController shakeController;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ayah = state.ayah!;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.parchmentBright,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.cardBorder, width: 1),
            ),
            child: Text(
              ayah.banglaTranslation,
              textAlign: TextAlign.center,
              style: AppTextStyles.bnBody.colored(
                state.success ? palette.teal : palette.headingText,
              ),
            ),
          ),
          const SizedBox(height: 28),
          if (state.success) ...[
            Text(
              ayah.wordsInOrder.map((w) => w.arabic).join(' '),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.arabicLarge,
            ),
            const SizedBox(height: 24),
          ],
          AnimatedBuilder(
            animation: shakeController,
            builder: (context, child) {
              final t = shakeController.value;
              final dx = sin(t * pi * 4) * (1 - t) * 8;
              return Transform.translate(offset: Offset(dx, 0), child: child);
            },
            child: _SlotsRow(
              slots: state.slots,
              glow: state.success,
              onTapSlot: (i) =>
                  ref.read(scrambleProvider.notifier).returnTile(i),
            ),
          ),
          const SizedBox(height: 28),
          if (state.success)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => ref.read(scrambleProvider.notifier).newGame(),
                child: const Text(S.scrambleNewGame),
              ),
            )
          else ...[
            _TilePool(
              tiles: state.tiles,
              onTapTile: (i) =>
                  ref.read(scrambleProvider.notifier).placeTile(i),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        ref.read(scrambleProvider.notifier).clearSlots(),
                    child: const Text(S.scrambleClear),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: state.allSlotsFilled ? onCheck : null,
                    child: const Text(S.scrambleCheck),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SlotsRow extends StatelessWidget {
  const _SlotsRow({
    required this.slots,
    required this.glow,
    required this.onTapSlot,
  });

  final List<SurahWord?> slots;
  final bool glow;
  final ValueChanged<int> onTapSlot;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      textDirection: TextDirection.rtl,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < slots.length; i++)
          GestureDetector(
            onTap: slots[i] == null ? null : () => onTapSlot(i),
            child: _Slot(word: slots[i], glow: glow),
          ),
      ],
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.word, required this.glow});

  final SurahWord? word;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final box = SizedBox(
      width: 56,
      height: 56,
      child: word == null
          ? CustomPaint(painter: _DashedBorderPainter())
          : Container(
              decoration: BoxDecoration(
                color: glow ? AppColors.gold.withValues(alpha: 0.15) : null,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: glow ? AppColors.gold : AppColors.goldLight,
                  width: glow ? 2 : 1,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                word!.arabic,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.arabicInline.sized(18),
              ),
            ),
    );
    return box;
  }
}

/// A dashed rounded-rect border for empty scramble slots — no dashed-border
/// widget exists anywhere else in the app and pulling in a new package for
/// one cosmetic border isn't warranted, so this is a small local painter.
class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.goldLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(20),
    );
    final source = Path()..addRRect(rrect);

    const dashWidth = 5.0;
    const dashGap = 4.0;
    final dest = Path();
    for (final metric in source.computeMetrics()) {
      var distance = 0.0;
      var draw = true;
      while (distance < metric.length) {
        final len = draw ? dashWidth : dashGap;
        final end = (distance + len).clamp(0.0, metric.length);
        if (draw) {
          dest.addPath(metric.extractPath(distance, end), Offset.zero);
        }
        distance += len;
        draw = !draw;
      }
    }
    canvas.drawPath(dest, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) => false;
}

class _TilePool extends StatelessWidget {
  const _TilePool({required this.tiles, required this.onTapTile});

  final List<SurahWord> tiles;
  final ValueChanged<int> onTapTile;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      textDirection: TextDirection.rtl,
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < tiles.length; i++)
          GestureDetector(
            onTap: () => onTapTile(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.parchmentBright,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.goldLight, width: 1),
              ),
              child: Text(
                tiles[i].arabic,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.arabicInline.sized(18),
              ),
            ),
          ),
      ],
    );
  }
}
