import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/grade_format.dart';
import '../../../core/widgets/app_button_page.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../../../shared/models/student_homework.dart';
import '../../../shared/widgets/homework_content.dart';
import '../../../shared/widgets/homework_header.dart';
import '../../../shared/widgets/titled_text.dart';
import 'widgets/group_homework_view.dart';

/// Homework of one student in full, from the Figma frame "HW Evaluation".
class TeacherHomeworkScreen extends StatelessWidget {
  final String groupId;
  final String homeworkId;

  const TeacherHomeworkScreen({
    super.key,
    required this.groupId,
    required this.homeworkId,
  });

  @override
  Widget build(BuildContext context) {
    final listPath = '/teacher/homework/$groupId';
    return GroupHomeworkView(
      groupId: groupId,
      homeworkId: homeworkId,
      onBack: () => context.go(listPath),
      builder: (homework) => AppButtonPage(
        button: AppWideButton(
          label: homework.isCorrected ? 'Change evaluation' : 'Evaluate',
          onPressed: () => context.go('$listPath/$homeworkId/grade'),
        ),
        children: [
          _HomeworkCard(
            homework: homework,
            onViewAssignment: () =>
                context.push('$listPath/assignment/${homework.assignmentId}'),
          ),
        ],
      ),
    );
  }
}

class _HomeworkCard extends StatelessWidget {
  final StudentHomework homework;
  final VoidCallback onViewAssignment;

  const _HomeworkCard({required this.homework, required this.onViewAssignment});

  @override
  Widget build(BuildContext context) {
    final grade = homework.grade;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          HomeworkHeader(
            name: homework.studentName,
            photoId: homework.studentPhotoId,
            title: homework.assignmentTitle,
            date: formatLongDate(homework.sentAt),
          ),
          HomeworkContent(
            title: 'Answer',
            answer: homework.submission.answer,
            files: homework.submission.files,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ActionChip(
              onPressed: onViewAssignment,
              avatar: const Icon(
                Icons.open_in_new,
                color: AppColors.assignmentText,
              ),
              label: const Text(
                'View homework',
                style: AppTypography.bodyMuted,
              ),
              backgroundColor: AppColors.selectedBg,
              side: BorderSide.none,
            ),
          ),
          if (grade != null) ...[
            const Divider(height: 1, color: AppColors.heroCardBorder),
            Row(
              children: [
                const Expanded(
                  child: Text('Grade', style: AppTypography.answerTitle),
                ),
                Text(
                  '${formatGrade(grade)}/100',
                  style: AppTypography.heading.copyWith(
                    color: AppColors.gradeGreen,
                  ),
                ),
              ],
            ),
          ],
          if (homework.remarks.isNotEmpty)
            TitledText(title: 'Feedback', text: homework.remarks),
        ],
      ),
    );
  }
}
