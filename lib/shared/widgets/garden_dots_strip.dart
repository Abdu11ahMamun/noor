import 'package:flutter/material.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/reviews_repository.dart' show GardenPreview, GardenState;
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/utils/bn_digits.dart';

// Sprint 7.4: wilting/healthy used to return a fixed light-mode
// `AppColors.rubric`/`sage` regardless of theme. `rubric` measured 2.37:1
// against darkSurface — below even the 3:1 accent floor (see
// docs/dark_mode_audit.md Q2) — now routed through `NoorColors`. `sage`
// has no dark variant by design (4.28:1 unchanged, already fine) and
// `goldLight` happens to already equal `darkGold`'s hex, so neither of
// those needed to change — kept as direct `AppColors` reads rather than
// bent to fit a token that would just duplicate the same value.
Color _dotColor(GardenState state, NoorColors noor) {
  switch (state) {
    case GardenState.wilting:
      return noor.rubric;
    case GardenState.fading:
      return AppColors.goldLight;
    case GardenState.healthy:
      return noor.sage;
  }
}

/// The garden-teaser strip's visual content (title + colored dots +
/// needs-care/all-healthy caption) — extracted from Home's garden card
/// (Sprint 2.3/H3) so Journey Hub can reuse the same rendering for its
/// own strip (this is its 2nd use, same "extract on 2nd use" call
/// already made for `GoldPill`/`PulseRing`). Deliberately has no `onTap`
/// baked in — Home taps through to Journey, Journey Hub taps through to
/// the full Garden screen, so navigation stays the caller's decision.
class GardenDotsStrip extends StatelessWidget {
  const GardenDotsStrip({
    super.key,
    required this.preview,
    required this.titleColor,
  });

  final GardenPreview preview;

  /// Color for the "🌱 আপনার শব্দ বাগান" label — the caller supplies this
  /// (already theme-resolved) since the two call sites use their own
  /// screen's accent teal, not a color this widget should hardcode.
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    final noor = context.noor;
    final needsCare = preview.totalNeedingCare > 0;
    return Row(
      children: [
        Text(
          S.gardenTitle,
          style: AppTextStyles.bnCaption.colored(titleColor),
        ),
        const SizedBox(width: 8),
        for (final state in preview.states)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _dotColor(state, noor),
                shape: BoxShape.circle,
              ),
            ),
          ),
        const Spacer(),
        Flexible(
          child: Text(
            needsCare
                ? '${toBn(preview.totalNeedingCare)}${S.gardenNeedsCare}'
                : S.gardenAllHealthy,
            textAlign: TextAlign.right,
            style: AppTextStyles.bnCaption
                .colored(needsCare ? noor.rubric : noor.sage),
          ),
        ),
      ],
    );
  }
}
