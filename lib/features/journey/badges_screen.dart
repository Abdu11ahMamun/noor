import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/badges/badge_definitions.dart';
import '../../core/l10n/strings_bn.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'badges_provider.dart';

/// Maps a [BadgeDefinition.icon] name string to a Material [IconData] —
/// design-track will replace these with real illustrated badge assets
/// later (see badge_definitions.dart's own doc comment).
IconData iconForBadge(String name) {
  switch (name) {
    case 'eco':
      return Icons.eco;
    case 'auto_awesome':
      return Icons.auto_awesome;
    case 'star_border':
      return Icons.star_border;
    case 'star_half':
      return Icons.star_half;
    case 'star':
      return Icons.star;
    case 'military_tech':
      return Icons.military_tech;
    case 'workspace_premium':
      return Icons.workspace_premium;
    case 'auto_stories':
      return Icons.auto_stories;
    case 'local_fire_department':
      return Icons.local_fire_department;
    case 'whatshot':
      return Icons.whatshot;
    case 'import_contacts':
      return Icons.import_contacts;
    case 'diamond':
      return Icons.diamond;
    case 'travel_explore':
      return Icons.travel_explore;
    default:
      return Icons.emoji_events;
  }
}

class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.noor;
    final earnedAsync = ref.watch(earnedBadgeIdsProvider);
    final earned = earnedAsync.asData?.value ?? const <String>{};

    return Scaffold(
      backgroundColor: palette.pageBg,
      appBar: AppBar(
        title: const Text(S.badges),
        backgroundColor: palette.pageBg,
        foregroundColor: palette.headingText,
        elevation: 0,
      ),
      body: SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 16,
            crossAxisSpacing: 12,
            childAspectRatio: 0.8,
          ),
          itemCount: allBadges.length,
          itemBuilder: (context, index) {
            final badge = allBadges[index];
            return _BadgeTile(
              palette: palette,
              badge: badge,
              isEarned: earned.contains(badge.id),
            );
          },
        ),
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({
    required this.palette,
    required this.badge,
    required this.isEarned,
  });

  final NoorColors palette;
  final BadgeDefinition badge;
  final bool isEarned;

  @override
  Widget build(BuildContext context) {
    final ringColor = isEarned ? palette.gold : palette.cardBorder;
    final iconColor = isEarned ? palette.gold : palette.caption;

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: isEarned ? 1 : 0.4,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: ringColor, width: 2),
                ),
                alignment: Alignment.center,
                child: Icon(iconForBadge(badge.icon), color: iconColor, size: 28),
              ),
            ),
            if (!isEarned)
              Positioned(
                bottom: 0,
                right: 0,
                child: Icon(Icons.lock, size: 16, color: palette.caption),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          badge.titleBn,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bnCaption.colored(
            isEarned ? palette.headingText : palette.caption,
          ),
        ),
      ],
    );
  }
}
