import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_bottom_nav.dart';
import '../providers/student_assignments_provider.dart';
import '../providers/student_attendance_provider.dart';
import '../providers/student_school_provider.dart';

/// Shows the selected student tab above the shared bottom navigation bar.
class StudentShell extends ConsumerWidget {
  static const _assignmentsTab = 1;

  final StatefulNavigationShell navigationShell;

  /// Path of the page that is open.
  final String location;

  const StudentShell({
    super.key,
    required this.navigationShell,
    required this.location,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAssignments = navigationShell.currentIndex == _assignmentsTab;
    // Only watched on their own page, so Home does not start loading them.
    final isLoading = switch (location.split('/').elementAtOrNull(2)) {
      'assignments' ||
      'progress' => _isFirstLoad(ref, studentAssignmentsProvider),
      'attendance' => _isFirstLoad(ref, studentAbsencesProvider),
      'enrollments' || 'group' => _isFirstLoad(ref, studentClassesProvider),
      'schedule' => _isFirstLoad(ref, studentLessonsProvider),
      'news' => _isFirstLoad(ref, newsProvider),
      _ => false,
    };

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

  static bool _isFirstLoad<T>(
    WidgetRef ref,
    FutureProvider<List<T>> provider,
  ) => ref.watch(provider.select((a) => a.isLoading && !a.hasValue));
}
