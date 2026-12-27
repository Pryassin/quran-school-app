import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_bottom_nav.dart';
import '../providers/student_assignments_provider.dart';

/// Shows the selected student tab above the shared bottom navigation bar.
class StudentShell extends ConsumerWidget {
  static const _assignmentsTab = 1;

  final StatefulNavigationShell navigationShell;

  const StudentShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAssignments = navigationShell.currentIndex == _assignmentsTab;
    // Only watched on its own tab, so Home does not start loading it.
    final isLoading =
        isAssignments &&
        ref.watch(
          studentAssignmentsProvider.select((a) => a.isLoading && !a.hasValue),
        );

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: navigationShell.currentIndex,
        isLoading: isLoading,
        // Figma: items are 137.33 wide on My Assignments, 18.5 past each edge.
        itemOverflow: isAssignments ? 18.5 / 375 : 0,
        // Tapping the current tab again returns to its first page.
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        items: const [
          AppNavItem(
            icon: 'assets/icons/nav_home.png',
            selectedIcon: 'assets/icons/nav_home_filled.png',
            label: 'Home',
          ),
          AppNavItem(
            icon: 'assets/icons/nav_assignments.png',
            selectedIcon: 'assets/icons/nav_assignments_filled.png',
            label: 'Assignments',
          ),
          AppNavItem(
            icon: 'assets/icons/nav_profile.png',
            selectedIcon: 'assets/icons/nav_profile_filled.png',
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
