import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/tasbih_sessions_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import '../../shared/widgets/bead_ring.dart';
import 'pocket_tasbih_provider.dart';

/// Brightness-derived color roles — mirrors the other pushed screens'
/// own `_Palette`.
class _Palette {
  const _Palette(this.isDark);

  final bool isDark;

  Color get pageBg => isDark ? AppColors.darkBg : AppColors.parchment;
  Color get headingText => isDark ? AppColors.darkTextPri : AppColors.ink;
  Color get caption => isDark ? AppColors.darkTextSec : AppColors.inkSoft;
  Color get gold => isDark ? AppColors.darkGold : AppColors.gold;
}

/// Today's/all-time totals — a thin read-only pass-through to
/// [TasbihSessionsRepository], screen-local glue (not reusable business
/// logic), same pattern as daily_challenge_screen.dart's
/// `_todayStatusProvider`.
final _totalsProvider =
    FutureProvider.autoDispose<({int today, int allTime})>((ref) async {
  final repo = ref.watch(tasbihSessionsRepositoryProvider);
  final today = await repo.getTodayTotalCount();
  final allTime = await repo.getAllTimeTotalCount();
  return (today: today, allTime: allTime);
});

class PocketTasbihScreen extends ConsumerStatefulWidget {
  const PocketTasbihScreen({super.key});

  @override
  ConsumerState<PocketTasbihScreen> createState() =>
      _PocketTasbihScreenState();
}

class _PocketTasbihScreenState extends ConsumerState<PocketTasbihScreen> {
  // Captured once, in initState — NOT read again in dispose(). Riverpod
  // tears down a ConsumerStatefulElement's ref binding before State.dispose()
  // runs, so `ref.read(...)` inside dispose() throws ("Cannot use ref
  // after the widget was disposed"); holding a plain reference to the
  // notifier sidesteps that entirely, since it doesn't need `ref` at all
  // once captured.
  late final PocketTasbihNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = ref.read(pocketTasbihProvider.notifier);
  }

  @override
  void dispose() {
    // Saving is automatic on exit — there is no explicit save button by
    // design (TRACKER Sprint 7.1). Intentionally fire-and-forget since
    // dispose() can't be awaited; it only touches values already captured
    // synchronously inside the notifier (count, elapsedSeconds).
    _notifier.saveIfNeeded();
    super.dispose();
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(S.confirmAreYouSure),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(S.cancel),
          ),
          TextButton(
            key: const ValueKey('confirm_reset'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(S.tasbihReset),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _notifier.reset();
    }
  }

  void _handleTap() {
    final wasCount = ref.read(pocketTasbihProvider).count;
    HapticFeedback.lightImpact();
    _notifier.increment();
    if ((wasCount + 1) % kTasbihLapSize == 0) {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final count = ref.watch(pocketTasbihProvider).count;
    final totalsAsync = ref.watch(_totalsProvider);
    final totals = totalsAsync.asData?.value ?? (today: 0, allTime: 0);
    final filledInLap = count == 0 ? 0 : ((count - 1) % kTasbihLapSize) + 1;

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.pocketTasbih),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                '${S.tasbihTodayLabel}: ${toBn(totals.today)} ${S.timesUnit}   '
                '${S.tasbihAllTimeLabel}: ${toBn(totals.allTime)} ${S.timesUnit}',
                style: AppTextStyles.bnCaption.colored(palette.caption),
              ),
            ),
            Expanded(
              child: GestureDetector(
                key: const ValueKey('tasbih_tap_area'),
                behavior: HitTestBehavior.opaque,
                onTap: _handleTap,
                child: Center(
                  child: BeadRing(
                    totalBeads: kTasbihLapSize,
                    filledCount: filledInLap,
                    diameter: 280,
                    centerChild: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          toBn(count),
                          style: AppTextStyles.numeralDisplay
                              .colored(palette.gold)
                              .sized(76),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${S.tasbihCompletedCycles}: '
                          '${toBn(count ~/ kTasbihLapSize)}',
                          style: AppTextStyles.bnCaption.colored(palette.caption),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  key: const ValueKey('reset_button'),
                  onPressed: _confirmReset,
                  child: const Text(S.tasbihReset),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
