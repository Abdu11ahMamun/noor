import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import '../../shared/widgets/game_empty_state.dart';
import 'memory_match_provider.dart';

class MemoryMatchScreen extends ConsumerWidget {
  const MemoryMatchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.noor;
    final state = ref.watch(memoryMatchProvider);

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.memoryMatch),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      body: SafeArea(
        child: state.loading
            ? const Center(child: CircularProgressIndicator())
            : state.cards.isEmpty
                ? GameEmptyState(
                    message: S.notEnoughWordsHint,
                    color: palette.caption,
                  )
                : _GameBody(palette: palette, state: state),
      ),
    );
  }
}

class _GameBody extends ConsumerWidget {
  const _GameBody({required this.palette, required this.state});

  final NoorColors palette;
  final MemoryMatchState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${toBn(state.matchedPairs)}/${toBn(state.totalPairs)}'
                '${S.pairsMatchedSuffix}',
                style: AppTextStyles.bnSubheading
                    .colored(palette.goldText)
                    .weighted(FontWeight.bold),
              ),
              Text(
                '${toBn(state.attemptCount)}${S.attemptsSuffix}',
                style: AppTextStyles.bnCaption.colored(palette.caption),
              ),
            ],
          ),
          if (state.isComplete) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.sage.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.sage, width: 1),
              ),
              child: Column(
                children: [
                  Text(
                    S.memoryMatchComplete,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bnBody.colored(palette.headingText),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () =>
                          ref.read(memoryMatchProvider.notifier).newGame(),
                      child: const Text(S.memoryMatchNewGame),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: state.cards.length,
              itemBuilder: (context, index) {
                final card = state.cards[index];
                return _MatchTile(
                  key: ValueKey(card.id),
                  palette: palette,
                  card: card,
                  onTap: () =>
                      ref.read(memoryMatchProvider.notifier).flipCard(card.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    super.key,
    required this.palette,
    required this.card,
    required this.onTap,
  });

  final NoorColors palette;
  final MatchCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: card.isMatched ? null : onTap,
      child: _FlipCard(
        isFaceUp: card.isFaceUp,
        front: _CardFaceDown(palette: palette),
        back: _CardFaceUp(palette: palette, card: card),
      ),
    );
  }
}

/// A 3D rotateY card flip — no reusable flip animation was found anywhere
/// in flashcard_screen.dart (confirmed: it reveals words through a
/// multi-stage sequence, not a visual card flip), so this is written fresh.
/// Kept private here (first use); flag for extraction if a future screen
/// needs the same effect (same "extract on 2nd use" convention already
/// applied elsewhere in this codebase).
class _FlipCard extends StatefulWidget {
  const _FlipCard({
    required this.isFaceUp,
    required this.front,
    required this.back,
  });

  final bool isFaceUp;
  final Widget front;
  final Widget back;

  @override
  State<_FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<_FlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: widget.isFaceUp ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant _FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFaceUp != oldWidget.isFaceUp) {
      if (widget.isFaceUp) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final angle = _controller.value * pi;
        final showFront = angle < pi / 2;
        // Past the halfway point the back face would render mirrored —
        // subtracting pi flips it back to readable, standard flip-card fix.
        final tilt = showFront ? angle : angle - pi;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(tilt),
          child: showFront ? widget.front : widget.back,
        );
      },
    );
  }
}

class _CardFaceDown extends StatelessWidget {
  const _CardFaceDown({required this.palette});

  final NoorColors palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.cardBorder,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      // Closest built-in stand-in for the master spec's khatam-star motif
      // until a real illustrated asset lands (same reasoning as the badge
      // gallery's Material-icon placeholders). goldLight is deliberately
      // unbranched — it already equals darkGold's hex (see
      // docs/dark_mode_audit.md), so no NoorColors token would add anything.
      child: const Icon(Icons.star_rounded, color: AppColors.goldLight, size: 28),
    );
  }
}

class _CardFaceUp extends StatelessWidget {
  const _CardFaceUp({required this.palette, required this.card});

  final NoorColors palette;
  final MatchCard card;

  @override
  Widget build(BuildContext context) {
    if (card.isMatched) {
      return Opacity(
        opacity: 0.6,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.sage.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.sage, width: 1.5),
          ),
          alignment: Alignment.center,
          child: _CardText(card: card),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: palette.cardBg,
        borderRadius: BorderRadius.circular(16),
        // Deliberate: goldLight for the Arabic face, teal for the Bengali
        // face — a subtle, consistent "this position type = this
        // language" pattern for users to pick up on, not an arbitrary
        // color choice.
        border: Border.all(
          color: card.isArabicFace ? AppColors.goldLight : palette.teal,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: _CardText(card: card),
    );
  }
}

class _CardText extends StatelessWidget {
  const _CardText({required this.card});

  final MatchCard card;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Text(
        card.displayText,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textDirection:
            card.isArabicFace ? TextDirection.rtl : TextDirection.ltr,
        style: card.isArabicFace
            ? AppTextStyles.arabicInline.sized(16)
            : AppTextStyles.bnSubheading.sized(13),
      ),
    );
  }
}
