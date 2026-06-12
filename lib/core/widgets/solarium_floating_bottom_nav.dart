import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';

import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';

class SolariumFloatingBottomNav extends StatelessWidget {
  const SolariumFloatingBottomNav({
    super.key,
    required this.child,
    this.horizontalPadding = 0,
    this.bottomPadding = 0,
  });

  final Widget child;
  final double horizontalPadding;
  final double bottomPadding;

  static double contentBottomClearance(
    BuildContext context, {
    double navHeight = 75,
    double bottomPadding = 0,
    double extraSpacing = 44,
  }) {
    return navHeight +
        bottomPadding +
        extraSpacing +
        MediaQuery.viewPaddingOf(context).bottom;
  }

  @override
  Widget build(BuildContext context) {
    return SolariumBackground(
      showOrbs: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          0,
          horizontalPadding,
          MediaQuery.viewPaddingOf(context).bottom + bottomPadding,
        ),
        child: child,
      ),
    );
  }
}

class SolariumCurvedBottomNavItem {
  const SolariumCurvedBottomNavItem({
    required this.icon,
    required this.label,
    this.isAction = false,
  });

  final IconData icon;
  final String label;
  final bool isAction;
}

class SolariumCurvedBottomNav extends StatelessWidget {
  const SolariumCurvedBottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    required this.isDark,
    required this.accentColor,
    this.navigationKey,
  });

  final List<SolariumCurvedBottomNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final bool isDark;
  final Color accentColor;
  final Key? navigationKey;

  @override
  Widget build(BuildContext context) {
    assert(items.isNotEmpty);

    final effectiveSelectedIndex =
        selectedIndex >= 0 && selectedIndex < items.length ? selectedIndex : 0;
    final navColor = AppColors.navBarBackground(isDark);
    final inactiveIconColor = AppColors.navBarInactiveIcon(isDark);
    return CurvedNavigationBar(
      key: navigationKey,
      index: effectiveSelectedIndex,
      height: 75,
      backgroundColor: Colors.transparent,
      color: navColor,
      buttonBackgroundColor: accentColor,
      animationCurve: Curves.easeOutCubic,
      animationDuration: const Duration(milliseconds: 360),
      onTap: onTap,
      items: [
        for (var i = 0; i < items.length; i++)
          Tooltip(
            message: items[i].label,
            child: Semantics(
              label: items[i].label,
              button: true,
              selected: i == effectiveSelectedIndex,
              child: Icon(
                items[i].icon,
                size: i == effectiveSelectedIndex ? 24 : 22,
                color:
                    i == effectiveSelectedIndex
                        ? Colors.white
                        : items[i].isAction
                        ? accentColor
                        : inactiveIconColor,
              ),
            ),
          ),
      ],
    );
  }
}
