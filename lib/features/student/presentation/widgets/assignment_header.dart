import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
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
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.selectedBg,
          ),
          foregroundDecoration: isFaded
              ? const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x807C7C7C),
                )
              : null,
          // TODO: Show the teacher's photo, as in Figma, once the API has it
          child: ExcludeSemantics(
            child: Text(
              _initials(assignment.teacherName),
              textScaler: TextScaler.noScaling,
              style: AppTypography.cardTitle.copyWith(
                color: AppColors.primaryGreen,
              ),
            ),
          ),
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

  /// "Dr. Mohamed Abdelli" becomes "MA".
  static String _initials(String name) {
    final words = [
      for (final word in name.trim().split(RegExp(r'\s+')))
        if (word.isNotEmpty && !word.endsWith('.')) word.characters.first,
    ];
    if (words.length < 2) return words.join().toUpperCase();
    return '${words.first}${words.last}'.toUpperCase();
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }
}
