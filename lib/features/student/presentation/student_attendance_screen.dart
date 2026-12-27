import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_message_page.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../shared/models/attendance_model.dart';
import '../providers/student_attendance_provider.dart';
import 'widgets/absence_card.dart';
import 'widgets/attendance_skeleton.dart';

/// My Attendance, from the Figma section "Attendence" (node 1-19694). The
/// design only lists the classes the student missed.
class StudentAttendanceScreen extends ConsumerWidget {
  const StudentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(studentAbsencesProvider),
      title: 'My Attendance',
      onBack: () => context.go('/student'),
      skeleton: const AttendanceSkeleton(),
      errorMessage: 'Your attendance could not be loaded',
      onRetry: () => ref.invalidate(studentAbsencesProvider),
      builder: (absences) => AppRefreshIndicator(
        onRefresh: () => ref.refresh(studentAbsencesProvider.future),
        child: absences.isEmpty
            ? const AppMessagePage(
                message: AppStateMessage(
                  imagePath: 'assets/images/state_no_absence.png',
                  imageSize: Size(205, 264),
                  title: 'No absent marked!',
                  message: "It seems you haven't missed a single class yet!",
                ),
              )
            : _AbsenceList(absences: absences),
      ),
    );
  }
}

/// Absences under the name of their month. The current month has no name, as
/// in Figma.
class _AbsenceList extends StatelessWidget {
  final List<AttendanceRecord> absences;

  const _AbsenceList({required this.absences});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: absences.length,
      itemBuilder: (context, index) {
        final absence = absences[index];
        final month = formatMonth(absence.date);
        final previousMonth = formatMonth(
          index == 0 ? DateTime.now() : absences[index - 1].date,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (month != previousMonth)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  month,
                  style: AppTypography.cardMeta.copyWith(
                    color: AppColors.assignmentText,
                  ),
                ),
              ),
            AbsenceCard(absence: absence),
          ],
        );
      },
    );
  }
}
