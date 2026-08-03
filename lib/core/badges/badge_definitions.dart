/// Fixed badge rules (TRACKER Sprint 5.2) — these are DEFINITIONS, not
/// seeded content, so they live as static Dart data rather than a DB
/// table. `BadgesEarned` (schema, from M1) only ever stores which of
/// these `id`s the user has earned and when.
class BadgeDefinition {
  const BadgeDefinition({
    required this.id,
    required this.titleBn,
    required this.icon,
  });

  final String id;
  final String titleBn;

  /// Material icon name string — design-track will replace this with
  /// real illustrated badge assets later; see badges_screen.dart for the
  /// current name → IconData mapping.
  final String icon;
}

/// The master spec's "বাগানের মালী" (Garden Keeper) badge — "cleared a
/// 10+ item review queue in one sitting" — is deliberately NOT included
/// here. There's no clean existing data point for "reviews done in one
/// continuous sitting" (sessions log daily totals, not review-queue-
/// clearing streaks within a session), and forcing a fragile heuristic
/// onto data that doesn't actually capture this would be worse than
/// leaving it out. Deferred until a real trigger exists.
const List<BadgeDefinition> allBadges = [
  BadgeDefinition(id: 'first_sprout', titleBn: 'প্রথম চারা', icon: 'eco'),
  BadgeDefinition(
    id: 'fatiha_complete',
    titleBn: 'ফাতিহার আলো',
    icon: 'auto_awesome',
  ),
  BadgeDefinition(id: 'words_25', titleBn: '২৫ শব্দ', icon: 'star_border'),
  BadgeDefinition(id: 'words_50', titleBn: '৫০ শব্দ', icon: 'star_half'),
  BadgeDefinition(id: 'words_100', titleBn: '১০০ শব্দ', icon: 'star'),
  BadgeDefinition(id: 'words_150', titleBn: '১৫০ শব্দ', icon: 'military_tech'),
  BadgeDefinition(
    id: 'words_200',
    titleBn: '২০০ শব্দ',
    icon: 'workspace_premium',
  ),
  BadgeDefinition(
    id: 'words_250',
    titleBn: '২৫০ — পূর্ণ অভিধান',
    icon: 'auto_stories',
  ),
  BadgeDefinition(
    id: 'streak_7',
    titleBn: '৭ দিনের ধারা',
    icon: 'local_fire_department',
  ),
  BadgeDefinition(id: 'streak_30', titleBn: '৩০ দিনের ধারা', icon: 'whatshot'),
  BadgeDefinition(
    id: 'streak_100',
    titleBn: '১০০ দিনের ধারা',
    icon: 'local_fire_department',
  ),
  BadgeDefinition(
    id: 'first_surah',
    titleBn: 'প্রথম সূরা',
    icon: 'import_contacts',
  ),
  BadgeDefinition(id: 'names_33', titleBn: '৩৩ নাম', icon: 'diamond'),
  BadgeDefinition(id: 'names_66', titleBn: '৬৬ নাম', icon: 'diamond'),
  BadgeDefinition(
    id: 'names_99',
    titleBn: '৯৯ নাম',
    icon: 'workspace_premium',
  ),
  BadgeDefinition(
    id: 'first_refrain_group',
    titleBn: 'রিফ্রেইন সন্ধানী',
    icon: 'travel_explore',
  ),
];
