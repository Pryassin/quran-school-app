import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../shared/models/assignment_model.dart';

/// A graded assignment with the teacher's feedback, if any.
class GradeCard extends StatelessWidget {
  final StudentAssignment assignment;

  const GradeCard({super.key, required this.assignment});

  @override
  Widget build(BuildContext context) {
    final meta = AppTypography.cardMeta.copyWith(
      color: AppColors.assignmentText,
    );
    final remarks = assignment.remarks?.trim() ?? '';

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 16,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(assignment.subjectName, style: meta),
                    Text(
                      assignment.title,
                      style: AppTypography.cardTitle.copyWith(
                        color: AppColors.assignmentText,
                      ),
                    ),
                    Text(assignment.teacherName, style: meta),
                  ],
                ),
              ),
              Text(
                '${assignment.grade!.round()}%',
                style: AppTypography.heading.copyWith(
                  color: AppColors.gradeGreen,
                ),
              ),
            ],
          ),
          if (remarks.isNotEmpty) ...[
            const Divider(
              height: 17,
              thickness: 1,
              color: AppColors.heroCardBorder,
            ),
            const SizedBox(height: 20),
            Text('Feedback', style: meta.copyWith(fontWeight: FontWeight.w500)),
            const SizedBox(height: 16),
            Text(
              remarks,
              style: AppTypography.cardBody.copyWith(
                color: AppColors.assignmentText,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
