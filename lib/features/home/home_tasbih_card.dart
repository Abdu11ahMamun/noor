import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import '../../shared/widgets/bead_ring.dart';
import 'home_tasbih_provider.dart';

/// A live tap-to-count dhikr counter embedded directly on Home (TRACKER
/// Sprint 7.x follow-up — previously Pocket Tasbih only lived one level
/// deep inside আমার যাত্রা). Stateful (not just a `ConsumerWidget`) so it
/// can register a [WidgetsBindingObserver] and persist taps before the
/// app backgrounds — see [HomeTasbihNotifier]'s doc comment for why that
/// matters here specifically.
class HomeTasbihCard extends ConsumerStatefulWidget {
  const HomeTasbihCard({super.key});

  @override
  ConsumerState<HomeTasbihCard> createState() => _HomeTasbihCardState();
}

class _HomeTasbihCardState extends ConsumerState<HomeTasbihCard>
    with WidgetsBindingObserver {
  // Captured once in initState, not re-read in dispose() — same reasoning
  // as PocketTasbihScreenState: Riverpod tears down `ref` before
  // State.dispose() runs.
  late final HomeTasbihNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = ref.read(homeTasbihProvider.notifier);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _notifier.saveIfNeeded();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notifier.flushOnDispose();
    super.dispose();
  }

  void _handleTap() {
    final wasCount = ref.read(homeTasbihProvider).count;
    HapticFeedback.lightImpact();
    _notifier.increment();
    if ((wasCount + 1) % kTasbihLapSize == 0) {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkSurface : AppColors.parchmentBright;
    final cardBorder = isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
    final headingText = isDark ? AppColors.darkTextPri : AppColors.ink;
    final caption = isDark ? AppColors.darkTextSec : AppColors.inkSoft;
    final teal = isDark ? AppColors.darkTeal : AppColors.teal;
    final gold = isDark ? AppColors.darkGold : AppColors.gold;

    final count = ref.watch(homeTasbihProvider).count;
    final filledInLap =
        count == 0 ? 0 : ((count - 1) % kTasbihLapSize) + 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.fingerprint, size: 20, color: teal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  S.pocketTasbih,
                  style: AppTextStyles.bnSubheading.colored(headingText),
                ),
              ),
              GestureDetector(
                key: const ValueKey('home_tasbih_open_full'),
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.tasbih),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(Icons.open_in_full, size: 16, color: caption),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Center(
            child: GestureDetector(
              key: const ValueKey('home_tasbih_tap_area'),
              behavior: HitTestBehavior.opaque,
              onTap: _handleTap,
              child: BeadRing(
                totalBeads: kTasbihLapSize,
                filledCount: filledInLap,
                diameter: 140,
                centerChild: Text(
                  toBn(count),
                  style: AppTextStyles.numeralDisplay.colored(gold).sized(40),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            S.tasbihTapHint,
            textAlign: TextAlign.center,
            style: AppTextStyles.bnCaption.colored(caption),
          ),
        ],
      ),
    );
  }
}
