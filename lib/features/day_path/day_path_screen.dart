import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/words_repository.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import 'day_path_provider.dart';

/// Approximate per-row height used only to estimate the current day's
/// scroll offset on open — rows with a milestone caption (day 7) run
/// taller than this, so the jump lands "near" the current node rather
/// than pixel-exact. Good enough for a first pass (TRACKER Sprint 3.4);
/// exact positioning would need real per-item metrics from the list.
const _kApproxRowHeight = 88.0;

class _Palette {
  const _Palette(this.isDark);

  final bool isDark;

  Color get pageBg => isDark ? AppColors.darkBg : AppColors.parchment;
  Color get headingText => isDark ? AppColors.darkTextPri : AppColors.ink;
  Color get caption => isDark ? AppColors.darkTextSec : AppColors.inkSoft;
  Color get gold => isDark ? AppColors.darkGold : AppColors.gold;
  Color get teal => isDark ? AppColors.darkTeal : AppColors.teal;
  Color get lockedOutline =>
      isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
}

class DayPathScreen extends ConsumerStatefulWidget {
  const DayPathScreen({super.key});

  @override
  ConsumerState<DayPathScreen> createState() => _DayPathScreenState();
}

class _DayPathScreenState extends ConsumerState<DayPathScreen> {
  final _scrollController = ScrollController();
  bool _didAutoScroll = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _maybeAutoScroll(List<DayNode> nodes) {
    if (_didAutoScroll || nodes.isEmpty) return;
    _didAutoScroll = true;

    final currentIndex =
        nodes.indexWhere((n) => n.state == DayNodeState.current);
    if (currentIndex <= 0) return; // top of the list already, or none found

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final target = (currentIndex * _kApproxRowHeight)
          .clamp(0.0, _scrollController.position.maxScrollExtent);
      _scrollController.jumpTo(target);
    });
  }

  void _openDay(BuildContext context, int day) {
    Navigator.of(context).pushNamed(AppRoutes.flashcard, arguments: day);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final nodesAsync = ref.watch(dayPathProvider);

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.vocab),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      body: nodesAsync.when(
        // Brief local-DB read — no spinner per the app's "never spinners"
        // convention; the list simply appears once resolved.
        loading: () => const SizedBox.shrink(),
        error: (error, stackTrace) => const SizedBox.shrink(),
        data: (nodes) {
          _maybeAutoScroll(nodes);
          return ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            itemCount: nodes.length,
            itemBuilder: (context, index) => _DayRow(
              key: ValueKey('day_row_${nodes[index].dayNumber}'),
              palette: palette,
              node: nodes[index],
              onTap: _openDay,
            ),
          );
        },
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    super.key,
    required this.palette,
    required this.node,
    required this.onTap,
  });

  final _Palette palette;
  final DayNode node;
  final void Function(BuildContext context, int day) onTap;

  @override
  Widget build(BuildContext context) {
    final tappable = node.state != DayNodeState.locked;

    return Opacity(
      opacity: node.state == DayNodeState.locked ? 0.5 : 1,
      child: GestureDetector(
        // Most rows only paint a circle at the left — without `opaque`,
        // GestureDetector defers hit testing to the child's painted
        // content, so tapping anywhere right of the circle (most of the
        // row's width) would silently miss.
        behavior: HitTestBehavior.opaque,
        onTap: tappable ? () => onTap(context, node.dayNumber) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DayCircle(palette: palette, node: node),
              const SizedBox(width: 12),
              if (node.isMilestone)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Icon(Icons.auto_awesome, color: palette.gold, size: 18),
                ),
              if (node.dayNumber == 7) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      S.fatihaMilestoneCaption,
                      style: AppTextStyles.bnCaption.colored(palette.caption),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DayCircle extends StatelessWidget {
  const _DayCircle({required this.palette, required this.node});

  final _Palette palette;
  final DayNode node;

  @override
  Widget build(BuildContext context) {
    final isCurrent = node.state == DayNodeState.current;
    final size = isCurrent ? 68.0 : 56.0;

    Widget circle;
    switch (node.state) {
      case DayNodeState.completed:
        circle = Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: palette.gold, shape: BoxShape.circle),
          child: const Icon(Icons.check, color: Colors.white),
        );
      case DayNodeState.current:
        circle = Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: palette.teal, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            toBn(node.dayNumber),
            style: AppTextStyles.bnSubheading
                .colored(AppColors.parchmentBright)
                .weighted(FontWeight.bold),
          ),
        );
      case DayNodeState.locked:
        circle = Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: palette.lockedOutline, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            toBn(node.dayNumber),
            style: AppTextStyles.bnSubheading.colored(palette.caption),
          ),
        );
    }

    if (!isCurrent) return circle;

    return _PulseRing(color: palette.teal, size: size, child: circle);
  }
}

/// A soft pulsing ring behind the current-day node — the only place in
/// the app that needs a looping "you are here" animation, so a small
/// self-contained AnimatedBuilder opacity/scale pulse (no shared
/// animation widget exists elsewhere to reuse) is the right scope here.
class _PulseRing extends StatefulWidget {
  const _PulseRing({required this.color, required this.size, required this.child});

  final Color color;
  final double size;
  final Widget child;

  @override
  State<_PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<_PulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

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
        final scale = 1.0 + _controller.value * 0.18;
        final opacity = 0.35 * (1 - _controller.value);
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(
              scale: scale,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(alpha: opacity),
                ),
              ),
            ),
            child!,
          ],
        );
      },
      child: widget.child,
    );
  }
}
