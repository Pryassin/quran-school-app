import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/grade_format.dart';
import '../../core/widgets/app_screen_header.dart';
import '../../core/widgets/app_state_message.dart';
import '../../core/widgets/app_wide_button.dart';
import '../models/assignment_model.dart';
import '../widgets/assignment_details_skeleton.dart';
import '../widgets/assignments_load_error.dart';
import '../widgets/homework_content.dart';
import '../widgets/homework_header.dart';
import '../widgets/titled_text.dart';

/// One assignment in full, from the Figma frame "Assignment Details".
class AssignmentDetailsScreen extends ConsumerWidget {
  final FutureProvider<List<StudentAssignment>> provider;
  final String assignmentId;
  final String errorMessage;

  /// Above what the student sent.
  final String homeworkTitle;

  /// The path of the list of assignments.
  final String listPath;

  /// Whether homework can be sent from here.
  final bool canSubmit;

  const AssignmentDetailsScreen({
    super.key,
    required this.provider,
    required this.assignmentId,
    required this.errorMessage,
    required this.homeworkTitle,
    required this.listPath,
    this.canSubmit = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignments = ref.watch(provider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: t('Assignment Details'),
              onBack: () =>
                  context.canPop() ? context.pop() : context.go(listPath),
            ),
            Expanded(
              child: switch (assignments) {
                AsyncValue(value: final items?) => _content(context, items),
                AsyncValue(isLoading: true) =>
                  const AssignmentDetailsSkeleton(),
                _ => AssignmentsLoadError(
                  error: assignments.error,
                  message: errorMessage,
                  onRetry: () => ref.invalidate(provider),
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
          homeworkTitle: homeworkTitle,
          onNext: canSubmit && item.canSubmit
              ? () => context.push('$listPath/${item.id}/submit')
              : null,
        );
      }
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 96, bottom: 24),
      child: AppStateMessage(
        imagePath: 'assets/images/state_no_homework.png',
        imageSize: const Size(267.47, 212.86),
        title: t('Assignment not found'),
        message: t('It may have been removed by the teacher'),
      ),
    );
  }
}

class _DetailsView extends StatelessWidget {
  final StudentAssignment assignment;
  final String homeworkTitle;

  /// Null when homework cannot be sent.
  final VoidCallback? onNext;

  const _DetailsView({
    required this.assignment,
    required this.homeworkTitle,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 0, 16, onNext != null ? 28 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DetailsCard(assignment: assignment, homeworkTitle: homeworkTitle),
          // Submitted work cannot be sent again, so it has no "Next".
          if (onNext != null) ...[
            // Figma: 64 px. The button adds 4 px above and below itself.
            const SizedBox(height: 60),
            AppWideButton(label: t('Next'), onPressed: onNext),
          ] else if (assignment.status == AssignmentStatus.pending &&
              assignment.isPastDue) ...[
            const SizedBox(height: 24),
            // Not in Figma; the backend refuses late homework.
            Text(
              t('The deadline has passed. Homework can no longer be sent.'),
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
  final String homeworkTitle;

  const _DetailsCard({required this.assignment, required this.homeworkTitle});

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));
    final grade = assignment.grade;
    final remarks = assignment.remarks;
    final submission = assignment.submission;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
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
          HomeworkHeader(
            name: assignment.teacherName,
            photoId: assignment.teacherPhotoId,
            title: assignment.title,
            date: formatDate(assignment.dueDate),
          ),
          const SizedBox(height: 24),
          HomeworkContent(
            title: t('Instructions:'),
            answer: assignment.instructions,
            files: assignment.files,
          ),
          if (submission != null && !submission.isEmpty) ...[
            const SizedBox(height: 24),
            HomeworkContent(
              title: homeworkTitle,
              answer: submission.answer,
              files: submission.files,
            ),
          ],
          // Not in Figma; the requirements ask for the grade and remarks.
          if (grade != null) ...[
            const SizedBox(height: 24),
            TitledText(title: t('Grade:'), text: '${formatGrade(grade)}/100'),
          ],
          if (remarks != null && remarks.isNotEmpty) ...[
            const SizedBox(height: 24),
            TitledText(title: t('Teacher remarks:'), text: remarks),
          ],
        ],
      ),
    );
  }
}
