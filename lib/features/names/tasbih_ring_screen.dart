import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/names_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import '../../shared/widgets/gold_pill.dart';
import '../../shared/widgets/pulse_ring.dart';
import 'tasbih_provider.dart';

final _nameAtPositionProvider =
    FutureProvider.autoDispose.family<Name99?, int>((ref, position) {
  return ref.watch(namesRepositoryProvider).getNameByPosition(position);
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
  Color get uncountedOutline =>
      isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
}

class TasbihRingScreen extends ConsumerStatefulWidget {
  const TasbihRingScreen({super.key});

  @override
  ConsumerState<TasbihRingScreen> createState() => _TasbihRingScreenState();
}

class _TasbihRingScreenState extends ConsumerState<TasbihRingScreen> {
  bool _didInitViewedPosition = false;

  /// [viewedBeadPositionProvider] can't await [getCurrentBeadPosition]
  /// itself (StateProvider initializers are synchronous), so this sets
  /// it once, the first time the async current-position resolves, and
  /// never again — later taps/prev-next moves are the user's own choice
  /// and must not get silently overridden back to "current."
  void _maybeInitViewedPosition(int? current) {
    if (_didInitViewedPosition || current == null) return;
    _didInitViewedPosition = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(viewedBeadPositionProvider.notifier).state = current;
    });
  }

  void _move(int delta) {
    final next = (ref.read(viewedBeadPositionProvider) + delta).clamp(1, 99);
    ref.read(viewedBeadPositionProvider.notifier).state = next;
  }

  /// Swipe left → next bead, swipe right → previous — the same standard
  /// carousel/page-view convention used everywhere else on the platform
  /// (swipe left reveals what's next). This screen's own chrome is LTR-
  /// oriented despite the Arabic name content being RTL: the progress
  /// counter counts up left-to-right, and the existing prev/next buttons
  /// already sit "← আগের" on the left / "পরের বেড →" on the right — so
  /// swipe-left-for-next matches both platform convention AND this
  /// screen's own existing visual direction, not just a coin flip.
  /// Reuses [_move]'s existing clamp — swiping past 1 or 99 is a no-op.
  void _handleSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity < 0) {
      _move(1);
    } else if (velocity > 0) {
      _move(-1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final beadsAsync = ref.watch(tasbihBeadsProvider);
    final currentAsync = ref.watch(tasbihCurrentPositionProvider);
    _maybeInitViewedPosition(currentAsync.asData?.value);

    final viewedPosition = ref.watch(viewedBeadPositionProvider);
    final nameAsync = ref.watch(_nameAtPositionProvider(viewedPosition));
    final beads = beadsAsync.asData?.value ?? const [];
    final countedTotal = beads.where((b) => b.isCounted).length;
    final progressPercent =
        beads.isEmpty ? 0 : ((countedTotal / beads.length) * 100).round();

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.tasbihJourney),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      body: SafeArea(
        // Wraps the whole scrollable content (ring + name card + buttons),
        // not just the name card — a thumb swiping anywhere on this screen
        // should move between beads, matching where a user's hand
        // naturally rests. A horizontal drag recognizer coexists fine
        // alongside the ScrollView's own vertical one since they claim
        // orthogonal axes; this is purely additive — tapping a bead and
        // the prev/next buttons keep working completely unchanged.
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragEnd: _handleSwipe,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              children: [
                Text(
                  '${toBn(viewedPosition)}/৯৯ · অগ্রগতি ${toBn(progressPercent)}%',
                  style: AppTextStyles.bnCaption.colored(palette.caption),
                ),
                const SizedBox(height: 20),
                _BeadRing(
                  palette: palette,
                  beads: beads,
                  viewedPosition: viewedPosition,
                  onTapBead: (position) =>
                      ref.read(viewedBeadPositionProvider.notifier).state =
                          position,
                ),
                const SizedBox(height: 24),
                if (nameAsync.asData?.value != null)
                  _NameCard(palette: palette, name: nameAsync.asData!.value!),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: viewedPosition > 1 ? () => _move(-1) : null,
                      child: const Text(S.previous),
                    ),
                    TextButton(
                      onPressed: viewedPosition < 99 ? () => _move(1) : null,
                      child: const Text(S.nextBead),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The angle (radians) the whole ring must be rotated by so that
/// [position]'s own bead — naturally placed at
/// `(position - 1) / 99 * 2π - π/2` — lands exactly at the top (−π/2).
/// Exposed for testing: the widget itself only ever reads this via
/// [_BeadRing]'s rotation TweenAnimationBuilder, but the formula is worth
/// locking down with a plain unit test independent of widget rendering.
@visibleForTesting
double ringRotationForPosition(int position) =>
    -(position - 1) / 99 * 2 * pi;

class _BeadRing extends StatelessWidget {
  const _BeadRing({
    required this.palette,
    required this.beads,
    required this.viewedPosition,
    required this.onTapBead,
  });

  static const _radius = 140.0;
  static const _boxSize = 340.0;

  final _Palette palette;
  final List<BeadState> beads;
  final int viewedPosition;
  final ValueChanged<int> onTapBead;

  @override
  Widget build(BuildContext context) {
    const center = _boxSize / 2;
    final rotation = ringRotationForPosition(viewedPosition);

    return SizedBox(
      width: _boxSize,
      height: _boxSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Rotates the whole ring of beads so the currently-viewed one
          // is always pinned at the top — swiping/tapping/prev-next all
          // now visually "spin" the ring to its new position instead of
          // instantly snapping, like turning a real tasbih. begin==end is
          // intentional: TweenAnimationBuilder animates from whatever
          // value it last settled at toward the new `end` on its own —
          // the `begin` here is only ever used for the very first frame.
          TweenAnimationBuilder<double>(
            key: const ValueKey('bead_ring_rotation'),
            tween: Tween(begin: rotation, end: rotation),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Transform.rotate(angle: value, child: child);
            },
            child: SizedBox(
              width: _boxSize,
              height: _boxSize,
              child: Stack(
                children: [
                  for (final bead in beads) _positionedBead(center, bead),
                ],
              ),
            ),
          ),
          // Stays fixed and upright — only the ring of beads behind it
          // rotates.
          Text(
            toBn(viewedPosition),
            style: AppTextStyles.numeralDisplay.colored(palette.headingText),
          ),
        ],
      ),
    );
  }

  Widget _positionedBead(double center, BeadState bead) {
    final isViewed = bead.position == viewedPosition;
    final baseSize = bead.isDivider ? 14.0 : 10.0;
    final size = isViewed ? baseSize * 1.8 : baseSize;
    final angle = (bead.position - 1) / 99 * 2 * pi - pi / 2;
    final dx = center + _radius * cos(angle) - size / 2;
    final dy = center + _radius * sin(angle) - size / 2;

    Widget circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bead.isCounted ? AppColors.gold : null,
        border: Border.all(
          color: bead.isDivider ? AppColors.tealDeep : palette.uncountedOutline,
          width: bead.isDivider ? 2 : 1.5,
        ),
      ),
    );

    if (isViewed) {
      circle = PulseRing(color: AppColors.tealDeep, size: size, child: circle);
    }

    return Positioned(
      left: dx,
      top: dy,
      child: GestureDetector(
        key: ValueKey('bead_${bead.position}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => onTapBead(bead.position),
        child: circle,
      ),
    );
  }
}

class _NameCard extends StatelessWidget {
  const _NameCard({required this.palette, required this.name});

  final _Palette palette;
  final Name99 name;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: palette.cardBg,
          border: Border.all(color: palette.cardBorder, width: 1),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: AppColors.tealDeep),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        name.arabic,
                        style: AppTextStyles.arabicHero.colored(palette.headingText),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        name.transliteration,
                        style: AppTextStyles.bnCaption.colored(palette.caption),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        name.bangla,
                        style: AppTextStyles.bnHeading.colored(AppColors.tealDeep),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        name.english,
                        style: AppTextStyles.bnCaption.colored(palette.caption),
                      ),
                      const SizedBox(height: 16),
                      if (name.verificationStatus == 'pending')
                        Text(
                          S.verificationPending,
                          style: AppTextStyles.bnCaption.colored(palette.caption),
                        )
                      else if (name.occurrenceCount != null) ...[
                        GoldPill(text: '${toBnFormatted(name.occurrenceCount!)} বার'),
                        if (name.refText != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            name.refText!,
                            style: AppTextStyles.bnCaption.colored(palette.caption),
                          ),
                        ],
                      ],
                      if (name.hookFactBn != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          S.didYouKnow,
                          style: AppTextStyles.bnCaption.colored(AppColors.gold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          name.hookFactBn!,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bnBody.colored(palette.headingText),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
