import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/models/assignment_model.dart';

/// Teacher photo and name, title and due date, at the top of a card.
class AssignmentHeader extends StatelessWidget {
  final StudentAssignment assignment;
  final Color textColor;

  /// Covers the photo with gray, for submitted assignments in the list.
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
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image: AssetImage(assignment.teacherPhoto),
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
          ),
          foregroundDecoration: isFaded
              ? const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x807C7C7C),
                )
              : null,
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
              Text(_formatDate(assignment.dueDate), style: metaStyle),
            ],
          ),
        ),
      ],
    );
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }
}
