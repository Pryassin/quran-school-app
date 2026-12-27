import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_bottom_nav.dart';

/// Shows the selected student tab above the shared bottom navigation bar.
class StudentShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const StudentShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: navigationShell.currentIndex,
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
