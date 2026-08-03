import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/reviews_repository.dart';
import '../../core/repositories/words_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import '../word_detail/word_detail_sheet.dart';

final _gardenPlantsProvider = FutureProvider.autoDispose<List<GardenPlant>>((
  ref,
) {
  final reviewsRepo = ref.watch(reviewsRepositoryProvider);
  final wordsRepo = ref.watch(wordsRepositoryProvider);
  return reviewsRepo.getAllGardenPlants(wordsRepo);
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
}

Color _plantColor(GardenState state) {
  switch (state) {
    case GardenState.wilting:
      return AppColors.rubric;
    case GardenState.fading:
      return AppColors.goldLight;
    case GardenState.healthy:
      return AppColors.sage;
  }
}

/// Groups plants into 10-day "beds" — boundaries computed from the actual
/// `dayNumber`s present, not a hardcoded assumption about how many days
/// are seeded. Returns beds in ascending order.
List<MapEntry<String, List<GardenPlant>>> _groupIntoBeds(
  List<GardenPlant> plants,
) {
  final byBed = <int, List<GardenPlant>>{};
  for (final plant in plants) {
    final bedIndex = (plant.dayNumber - 1) ~/ 10;
    byBed.putIfAbsent(bedIndex, () => []).add(plant);
  }
  final sortedIndices = byBed.keys.toList()..sort();
  return [
    for (final index in sortedIndices)
      MapEntry(
        '${toBn(index * 10 + 1)}-${toBn(index * 10 + 10)} দিন',
        byBed[index]!,
      ),
  ];
}

/// Opens the word detail sheet for the single most-overdue plant, as a
/// minimal functional stand-in for "সব যত্ন নিই" — TRACKER Sprint 5.1
/// deliberately does not build a full review-queue-running screen here;
/// that's a separate, later chunk. Does nothing if nothing is due.
Future<void> _careForMostOverdue(BuildContext context, WidgetRef ref) async {
  final reviewsRepo = ref.read(reviewsRepositoryProvider);
  final due = await reviewsRepo.getDueReviews(DateTime.now());
  final dueWordRef = due.map((r) => r.wordRef).firstWhere(
        (ref) => ref.startsWith('w:'),
        orElse: () => '',
      );
  if (dueWordRef.isEmpty) return;

  final wordId = int.tryParse(dueWordRef.substring(2));
  if (wordId == null || !context.mounted) return;
  await showWordDetailSheet(context, wordId);
}

/// A healthy plant's tap shows a lightweight informational popover — a
/// plain [Dialog], genuinely different from [showWordDetailSheet]'s
/// bottom sheet (not the same behavior recolored): a healthy plant needs
/// no review action, just a peek at what it is.
Future<void> _showHealthyPlantPopover(
  BuildContext context,
  GardenPlant plant,
) {
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(plant.arabic, style: AppTextStyles.arabicLarge),
            const SizedBox(height: 8),
            Text(plant.banglaMeaning, style: AppTextStyles.bnBody),
          ],
        ),
      ),
    ),
  );
}

class GardenScreen extends ConsumerWidget {
  const GardenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final plantsAsync = ref.watch(_gardenPlantsProvider);
    final plants = plantsAsync.asData?.value ?? const <GardenPlant>[];
    final needingCare = plants
        .where(
          (p) => p.state == GardenState.wilting || p.state == GardenState.fading,
        )
        .length;
    final beds = _groupIntoBeds(plants);

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.gardenTitle),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      needingCare > 0
                          ? '${toBn(plants.length)}টি গাছ · ${toBn(needingCare)}টির যত্ন প্রয়োজন'
                          : '${toBn(plants.length)}টি গাছ · ${S.gardenAllHealthy}',
                      style: AppTextStyles.bnBody.colored(palette.headingText),
                    ),
                  ),
                  TextButton(
                    onPressed:
                        needingCare > 0 ? () => _careForMostOverdue(context, ref) : null,
                    child: const Text(S.careForAll),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              for (final bed in beds) ...[
                Text(
                  bed.key,
                  style: AppTextStyles.bnSubheading.colored(palette.headingText),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final plant in bed.value)
                      _PlantDot(palette: palette, plant: plant),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PlantDot extends StatelessWidget {
  const _PlantDot({required this.palette, required this.plant});

  final _Palette palette;
  final GardenPlant plant;

  @override
  Widget build(BuildContext context) {
    final needsCare =
        plant.state == GardenState.wilting || plant.state == GardenState.fading;

    return GestureDetector(
      key: ValueKey('plant_${plant.wordId}'),
      onTap: () {
        if (needsCare) {
          showWordDetailSheet(context, plant.wordId);
        } else {
          _showHealthyPlantPopover(context, plant);
        }
      },
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: _plantColor(plant.state),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
