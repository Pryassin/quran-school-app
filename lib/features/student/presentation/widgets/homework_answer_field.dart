import 'package:flutter/material.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/models/homework_draft.dart';
import '../../../../shared/widgets/written_text_card.dart';

/// The written answer to an assignment.
class HomeworkAnswerField extends StatelessWidget {
  final String assignmentId;

  const HomeworkAnswerField({super.key, required this.assignmentId});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Text(
          t('Use this section to provide your written submission'),
          style: AppTypography.sectionTitle.copyWith(
            color: AppColors.assignmentText,
          ),
        ),
        WrittenTextCard(
          draftId: assignmentId,
          editorPath: '/student/assignments/$assignmentId/submit/write',
        ),
      ],
    );
  }
}

/// Null when the homework can be sent.
String? findHomeworkProblem(HomeworkDraft draft) =>
    draft.isEmpty ? t('Add an answer, a photo or a PDF first.') : null;
