import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/repositories/refrains_repository.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/bn_digits.dart';
import 'refrains_hub_provider.dart';

class _Palette {
  const _Palette(this.isDark);

  final bool isDark;

  Color get pageBg => isDark ? AppColors.darkBg : AppColors.parchment;
  Color get headingText => isDark ? AppColors.darkTextPri : AppColors.ink;
  Color get cardBg => isDark ? AppColors.darkSurface : AppColors.parchmentBright;
  Color get cardBorder =>
      isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
  Color get caption => isDark ? AppColors.darkTextSec : AppColors.inkSoft;
  Color get gold => isDark ? AppColors.darkGold : AppColors.gold;
}

/// Lucide-style icon names as seeded (seed_refrain_groups.dart) mapped to
/// the closest built-in Material stand-in — same "swap for real Lucide
/// SVGs when the asset pipeline lands" note as bottom_nav_shell.dart.
IconData _iconFor(String key) {
  switch (key) {
    case 'sparkles':
      return Icons.auto_awesome;
    case 'globe':
      return Icons.public;
    case 'eye':
      return Icons.visibility;
    case 'flame':
      return Icons.local_fire_department;
    case 'megaphone':
      return Icons.campaign;
    case 'users':
      return Icons.groups;
    case 'scroll':
      return Icons.history_edu;
    case 'moon-star':
      return Icons.nights_stay;
    default:
      return Icons.menu_book_outlined;
  }
}

class RefrainsHubScreen extends ConsumerWidget {
  const RefrainsHubScreen({super.key});

  Future<void> _openGroup(
    BuildContext context,
    WidgetRef ref,
    int groupId,
  ) async {
    final refrains =
        await ref.read(refrainsRepositoryProvider).getRefrainsByGroup(groupId);
    if (refrains.isEmpty || !context.mounted) return;
    Navigator.of(context)
        .pushNamed(AppRoutes.refrainDetail, arguments: refrains.first.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = _Palette(Theme.of(context).brightness == Brightness.dark);
    final groupsAsync = ref.watch(refrainsHubProvider);
    final groups = groupsAsync.asData?.value ?? const [];

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.refrains),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      // Brief local-DB read — no spinner per the app's "never spinners"
      // convention; the grid simply appears once resolved (an empty grid
      // very briefly beforehand, on real local-DB data this is instant).
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.95,
        ),
        itemCount: groups.length,
        itemBuilder: (context, index) {
          final group = groups[index];
          return _GroupCard(
            palette: palette,
            group: group,
            onTap: () => _openGroup(context, ref, group.id),
          );
        },
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.palette,
    required this.group,
    required this.onTap,
  });

  final _Palette palette;
  final RefrainGroupSummary group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.cardBorder, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: palette.gold.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(_iconFor(group.icon), color: palette.gold, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              group.titleBn,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bnCaption
                  .weighted(FontWeight.w600)
                  .colored(palette.headingText),
            ),
            const SizedBox(height: 6),
            Text(
              '${toBn(group.learned)}/${toBn(group.total)}${S.learnedSuffix}',
              style: AppTextStyles.bnCaption.colored(palette.caption),
            ),
          ],
        ),
      ),
    );
  }
}
