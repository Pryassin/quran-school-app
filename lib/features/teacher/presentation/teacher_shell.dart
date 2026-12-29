import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_tab_shell.dart';
import '../../../shared/providers/lessons_provider.dart';
import '../providers/teacher_assignments_provider.dart';
import '../providers/teacher_attendance_provider.dart';
import '../providers/teacher_homework_provider.dart';
import '../providers/teacher_school_provider.dart';

/// The tabs of the teacher.
class TeacherShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  /// Path of the page that is open.
  final String location;

  const TeacherShell({
    super.key,
    required this.navigationShell,
    required this.location,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const isFirstLoad = AppTabShell.isFirstLoad;
    return AppTabShell(
      navigationShell: navigationShell,
      isLoading: switch (Uri.parse(location).pathSegments) {
        ['teacher', 'homework', final groupId, ...] => isFirstLoad(
          ref,
          groupHomeworkProvider(groupId),
        ),
        ['teacher', 'attendance', final groupId] => isFirstLoad(
          ref,
          groupAttendanceProvider(groupId),
        ),
        ['teacher', 'homework' || 'attendance' || 'groups', ...] => isFirstLoad(
          ref,
          teacherGroupsProvider,
        ),
        ['teacher', 'assignments', ...] => isFirstLoad(
          ref,
          teacherAssignmentsProvider,
        ),
        ['teacher', 'schedule'] => isFirstLoad(ref, lessonsProvider),
        _ => false,
      },
    );
  }
}
