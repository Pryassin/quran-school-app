import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_message_page.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../shared/widgets/attendance_list.dart';
import '../../../shared/widgets/attendance_skeleton.dart';
import '../providers/student_attendance_provider.dart';

/// My Attendance, from the Figma section "Attendence" (node 1-19694). The
/// design only lists the classes the student missed.
class StudentAttendanceScreen extends ConsumerWidget {
  const StudentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(studentAbsencesProvider),
      title: t('My Attendance'),
      onBack: () => context.go('/student'),
      skeleton: const AttendanceSkeleton(),
      errorMessage: t('Your attendance could not be loaded'),
      onRetry: () => ref.invalidate(studentAbsencesProvider),
      builder: (absences) => AppRefreshIndicator(
        onRefresh: () => ref.refresh(studentAbsencesProvider.future),
        child: absences.isEmpty
            ? AppMessagePage(
                message: AppStateMessage(
                  imagePath: 'assets/images/state_no_absence.png',
                  imageSize: const Size(205, 264),
                  title: t('No absent marked!'),
                  message: t("It seems you haven't missed a single class yet!"),
                ),
              )
            : AttendanceList(records: absences),
      ),
    );
  }
}
