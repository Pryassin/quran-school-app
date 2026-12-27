import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppNavItem {
  /// 24 x 24 PNG asset paths, with 2x, 3x and 4x variants. PNG rather than
  /// SVG because vector paths have jagged edges on renderers without
  /// anti-aliasing (seen on the Android emulator). Colors are in the files.
  final String icon;
  final String selectedIcon;
  final String label;

  const AppNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppNavItem> items;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    // Figma: 375 x 64, fill #FEF7FF, no border.
    // Label colors come from AppTheme's NavigationBarThemeData.
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      height: 64,
      backgroundColor: AppColors.navBarBg,
      elevation: 0,
      indicatorColor: Colors.transparent,
      destinations: items
          .map(
            (item) => NavigationDestination(
              icon: Image.asset(item.icon, width: 24, height: 24),
              selectedIcon: Image.asset(
                item.selectedIcon,
                width: 24,
                height: 24,
              ),
              label: item.label,
            ),
          )
          .toList(),
    );
  }
}
