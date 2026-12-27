import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_screen_header.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../../../shared/models/assignment_model.dart';
import '../providers/student_assignments_provider.dart';
import 'widgets/assignment_attachments.dart';
import 'widgets/assignment_details_skeleton.dart';
import 'widgets/assignment_header.dart';
import 'widgets/assignments_load_error.dart';
import 'widgets/submitted_homework.dart';

/// One assignment in full, from the Figma frame "Assignment Details".
class StudentAssignmentDetailsScreen extends ConsumerWidget {
  final String assignmentId;

  const StudentAssignmentDetailsScreen({super.key, required this.assignmentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignments = ref.watch(studentAssignmentsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: 'Assignment Details',
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go('/student/assignments'),
            ),
            Expanded(
              child: switch (assignments) {
                AsyncValue(value: final items?) => _content(context, items),
                AsyncValue(isLoading: true) =>
                  const AssignmentDetailsSkeleton(),
                _ => AssignmentsLoadError(
                  error: assignments.error,
                  onRetry: () => ref.invalidate(studentAssignmentsProvider),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, List<StudentAssignment> items) {
    for (final item in items) {
      if (item.id == assignmentId) {
        return _DetailsView(
          assignment: item,
          onNext: () => context.push('/student/assignments/${item.id}/submit'),
        );
      }
    }
    return const SingleChildScrollView(
      padding: EdgeInsets.only(top: 96, bottom: 24),
      child: AppStateMessage(
        imagePath: 'assets/images/state_no_homework.png',
        imageSize: Size(267.47, 212.86),
        title: 'Assignment not found',
        message: 'It may have been removed by your teacher',
      ),
    );
  }
}

class _DetailsView extends StatelessWidget {
  final StudentAssignment assignment;
  final VoidCallback onNext;

  const _DetailsView({required this.assignment, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 0, 16, assignment.canSubmit ? 28 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DetailsCard(assignment: assignment),
          // Submitted work cannot be sent again, so it has no "Next".
          if (assignment.canSubmit) ...[
            // Figma: 64 px. The button adds 4 px above and below itself.
            const SizedBox(height: 60),
            AppWideButton(label: 'Next', onPressed: onNext),
          ] else if (assignment.status == AssignmentStatus.pending) ...[
            const SizedBox(height: 24),
            // Not in Figma; the backend refuses late homework.
            const Text(
              'The deadline has passed. Homework can no longer be sent.',
              textAlign: TextAlign.center,
              style: AppTypography.loginNote,
            ),
          ],
        ],
      ),
    );
  }
}

/// Figma: 343 wide, radius 12, padding 16 x 24.
class _DetailsCard extends StatelessWidget {
  final StudentAssignment assignment;

  const _DetailsCard({required this.assignment});

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));
    final grade = assignment.grade;
    final remarks = assignment.remarks;
    final submission = assignment.submission;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: const BoxDecoration(
        color: AppColors.assignmentCardBg,
        borderRadius: radius,
      ),
      // In front, so the border does not add to the padding.
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: AppColors.heroCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AssignmentHeader(assignment: assignment),
          const SizedBox(height: 24),
          _Section(title: 'Instructions:', text: assignment.description),
          if (assignment.attachments.isNotEmpty) ...[
            const SizedBox(height: 8),
            AssignmentAttachments(attachments: assignment.attachments),
          ],
          if (submission != null && !submission.isEmpty) ...[
            const SizedBox(height: 24),
            SubmittedHomework(submission: submission),
          ],
          // Not in Figma; the requirements ask for the grade and remarks.
          if (grade != null) ...[
            const SizedBox(height: 24),
            _Section(title: 'Grade:', text: '${_formatGrade(grade)}/100'),
          ],
          if (remarks != null && remarks.isNotEmpty) ...[
            const SizedBox(height: 24),
            _Section(title: 'Teacher remarks:', text: remarks),
          ],
        ],
      ),
    );
  }

  /// 18.0 becomes "18", 17.5 stays "17.5".
  static String _formatGrade(double grade) =>
      grade == grade.roundToDouble() ? grade.toStringAsFixed(0) : '$grade';
}

class _Section extends StatelessWidget {
  final String title;
  final String text;

  const _Section({required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          title,
          style: AppTypography.cardMeta.copyWith(
            color: AppColors.assignmentText,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          text,
          style: AppTypography.cardBody.copyWith(
            color: AppColors.assignmentText,
          ),
        ),
      ],
    );
  }
}
