import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_language.dart';
import 'app_bottom_nav.dart';

/// Shows the selected tab above the bottom navigation bar with Home,
/// Assignments and Profile. The router has one branch for each, in this order.
class AppTabShell extends StatelessWidget {
  static const assignmentsTab = 1;

  final StatefulNavigationShell navigationShell;

  /// Shows the loading state of the bar.
  final bool isLoading;

  /// Whether opening another tab shows its first page, instead of the page
  /// that was open there.
  final bool resetsTabs;

  /// See [AppBottomNav.itemOverflow].
  final double itemOverflow;

  const AppTabShell({
    super.key,
    required this.navigationShell,
    required this.isLoading,
    this.resetsTabs = false,
    this.itemOverflow = 0,
  });

  /// Whether [provider] has nothing to show yet.
  static bool isFirstLoad<T>(WidgetRef ref, FutureProvider<List<T>> provider) =>
      ref.watch(provider.select((a) => a.isLoading && !a.hasValue));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: navigationShell.currentIndex,
        isLoading: isLoading,
        itemOverflow: itemOverflow,
        // Tapping the current tab again returns to its first page.
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: resetsTabs || index == navigationShell.currentIndex,
        ),
        items: [
          AppNavItem(
            icon: 'assets/icons/nav_home.png',
            selectedIcon: 'assets/icons/nav_home_filled.png',
            label: t('Home'),
          ),
          AppNavItem(
            icon: 'assets/icons/nav_assignments.png',
            selectedIcon: 'assets/icons/nav_assignments_filled.png',
            label: t('Assignments'),
          ),
          AppNavItem(
            icon: 'assets/icons/nav_profile.png',
            selectedIcon: 'assets/icons/nav_profile_filled.png',
            label: t('Profile'),
          ),
        ],
      ),
    );
  }
}
