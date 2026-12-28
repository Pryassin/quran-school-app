import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;

import '../theme/app_colors.dart';
import 'app_tappable.dart';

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

  /// Shows gray circles instead of the items. They still work as tabs.
  final bool isLoading;

  /// How far the row of items runs past each screen edge, as a fraction of
  /// the screen width. Moves the outer items closer to the edges.
  final double itemOverflow;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.isLoading = false,
    this.itemOverflow = 0,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _NavSkeleton(
        currentIndex: currentIndex,
        items: items,
        onTap: onTap,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth * (1 + 2 * itemOverflow);
        return ClipRect(
          child: OverflowBox(
            fit: OverflowBoxFit.deferToChild,
            minWidth: width,
            maxWidth: width,
            child: _buildBar(),
          ),
        );
      },
    );
  }

  Widget _buildBar() {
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
              icon: Image.asset(
                item.icon,
                width: 24,
                height: 24,
                color: AppColors.textMuted,
              ),
              selectedIcon: Image.asset(
                item.selectedIcon,
                width: 24,
                height: 24,
                color: AppColors.navSelected,
              ),
              label: item.label,
            ),
          )
          .toList(),
    );
  }
}

/// Loading bar from Figma: 64 high, 16 side padding, 30 px circles.
class _NavSkeleton extends StatelessWidget {
  final int currentIndex;
  final List<AppNavItem> items;
  final ValueChanged<int> onTap;

  const _NavSkeleton({
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.skeletonNavBar,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (final (index, item) in items.indexed)
                Expanded(
                  child: Semantics(
                    label: item.label,
                    selected: index == currentIndex,
                    child: AppTappable(
                      onTap: () => onTap(index),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        height: 64,
                        padding: const EdgeInsets.only(top: 15),
                        alignment: Alignment.topCenter,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.skeleton,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
