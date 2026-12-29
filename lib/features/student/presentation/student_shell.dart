import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_tab_shell.dart';
import '../../../shared/providers/lessons_provider.dart';
import '../../../shared/providers/news_provider.dart';
import '../providers/student_assignments_provider.dart';
import '../providers/student_attendance_provider.dart';
import '../providers/student_school_provider.dart';

/// The tabs of the student.
class StudentShell extends ConsumerWidget {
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
    const isFirstLoad = AppTabShell.isFirstLoad;
    final isAssignments =
        navigationShell.currentIndex == AppTabShell.assignmentsTab;
    return AppTabShell(
      navigationShell: navigationShell,
      // Only watched on their own page, so Home does not start loading them.
      isLoading: switch (location.split('/').elementAtOrNull(2)) {
        'assignments' ||
        'progress' => isFirstLoad(ref, studentAssignmentsProvider),
        'attendance' => isFirstLoad(ref, studentAbsencesProvider),
        'enrollments' || 'group' => isFirstLoad(ref, studentClassesProvider),
        'schedule' => isFirstLoad(ref, lessonsProvider),
        'news' => isFirstLoad(ref, newsProvider),
        _ => false,
      },
      // Figma: items are 137.33 wide on My Assignments, 18.5 past each edge.
      itemOverflow: isAssignments ? 18.5 / 375 : 0,
    );
  }
}
