import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_initials_avatar.dart';
import '../../../../shared/models/assignment_model.dart';

/// Teacher initials and name, title and due date, at the top of a card.
class AssignmentHeader extends StatelessWidget {
  final StudentAssignment assignment;
  final Color textColor;

  /// Covers the initials with gray, for submitted assignments in the list.
  final bool isFaded;

  const AssignmentHeader({
    super.key,
    required this.assignment,
    this.textColor = AppColors.assignmentText,
    this.isFaded = false,
  });

  @override
  Widget build(BuildContext context) {
    final metaStyle = AppTypography.cardMeta.copyWith(color: textColor);
    return Row(
      children: [
        // TODO: Show the teacher's photo, as in Figma, once the API has it
        AppInitialsAvatar(
          name: assignment.teacherName,
          size: 56,
          isFaded: isFaded,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(assignment.teacherName, style: metaStyle),
              Text(
                assignment.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.cardTitle.copyWith(color: textColor),
              ),
              Text(formatDate(assignment.dueDate), style: metaStyle),
            ],
          ),
        ),
      ],
    );
  }
}
