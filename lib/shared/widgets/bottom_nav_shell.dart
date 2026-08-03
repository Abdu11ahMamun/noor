import 'package:flutter/material.dart';

import '../../core/l10n/strings_bn.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../features/home/home_screen.dart';
import '../../features/journey/journey_screen.dart';
import '../../features/learn/learn_hub_screen.dart';
import 'coming_soon_placeholder.dart';

class _TabDef {
  const _TabDef({required this.label, required this.icon, required this.body});

  final String label;

  /// Flutter's Material icon set has no exact "book-open"/"puzzle"/
  /// "sprout" glyphs (the master spec's Lucide icons) — these are the
  /// closest built-in stand-ins; swap for real Lucide SVGs when the
  /// asset pipeline for custom icons lands.
  final IconData icon;

  final Widget body;
}

/// The 4-tab shell (TRACKER Sprint 2.1 / Part B page 07). Tabs are kept
/// alive as IndexedStack siblings — switching tabs never pushes a route,
/// it just changes which sibling is visible — so শেখা/খেলা/আমার যাত্রা
/// show the SAME `ComingSoonPlaceholder` widget the router uses for
/// those routes, embedded directly rather than navigated to.
class BottomNavShell extends StatefulWidget {
  const BottomNavShell({super.key, this.initialIndex = 0});

  /// Which tab to land on — used by [AppRoutes.journey] (pushed from
  /// Home's garden strip) to open directly on আমার যাত্রা instead of
  /// always restarting at হোম, matching [AppRoutes.home]/[AppRoutes.shell]'s
  /// existing "route → full shell" pattern rather than pushing a bare
  /// content-only widget with no bottom nav chrome.
  final int initialIndex;

  @override
  State<BottomNavShell> createState() => _BottomNavShellState();
}

class _BottomNavShellState extends State<BottomNavShell> {
  late int _index = widget.initialIndex;

  late final List<_TabDef> _tabs = [
    const _TabDef(
      label: S.navHome,
      icon: Icons.home_outlined,
      body: HomeScreen(),
    ),
    const _TabDef(
      label: S.navLearn,
      icon: Icons.menu_book_outlined,
      body: LearnHubScreen(),
    ),
    _TabDef(
      label: S.navGames,
      icon: Icons.extension_outlined,
      body: const ComingSoonPlaceholder(pageName: S.navGames),
    ),
    const _TabDef(
      label: S.navJourney,
      icon: Icons.eco_outlined,
      body: JourneyScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.parchment,
      body: IndexedStack(
        index: _index,
        children: [for (final tab in _tabs) tab.body],
      ),
      bottomNavigationBar: _NavBar(
        tabs: _tabs,
        currentIndex: _index,
        isDark: isDark,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({
    required this.tabs,
    required this.currentIndex,
    required this.isDark,
    required this.onTap,
  });

  final List<_TabDef> tabs;
  final int currentIndex;
  final bool isDark;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? AppColors.darkSurface : AppColors.parchmentBright;
    final borderColor = isDark ? AppColors.darkElevated : AppColors.parchmentDeep;
    final activeColor = isDark ? AppColors.darkTeal : AppColors.teal;
    final goldColor = isDark ? AppColors.darkGold : AppColors.gold;
    final inactiveColor =
        (isDark ? AppColors.darkTextSec : AppColors.inkSoft).withValues(
      alpha: 0.55,
    );

    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: bg,
        border: Border(top: BorderSide(color: borderColor, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (var i = 0; i < tabs.length; i++)
              Expanded(
                child: _NavItem(
                  tab: tabs[i],
                  active: i == currentIndex,
                  activeColor: activeColor,
                  inactiveColor: inactiveColor,
                  dotColor: goldColor,
                  onTap: () => onTap(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.active,
    required this.activeColor,
    required this.inactiveColor,
    required this.dotColor,
    required this.onTap,
  });

  final _TabDef tab;
  final bool active;
  final Color activeColor;
  final Color inactiveColor;
  final Color dotColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? activeColor : inactiveColor;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(tab.icon, size: 24, color: color),
          const SizedBox(height: 2),
          Text(
            tab.label,
            style: AppTextStyles.uiLabel.sized(11).colored(color),
          ),
          const SizedBox(height: 3),
          Container(
            width: 3,
            height: 3,
            decoration: BoxDecoration(
              color: active ? dotColor : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
