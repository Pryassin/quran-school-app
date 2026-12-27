import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_tappable.dart';
import '../../../../shared/models/assignment_model.dart';

/// Assignment card. Figma: 343 x 252, radius 12, padding 16 x 24. The whole
/// card is tappable; "See more" only shows that. Submitted assignments are
/// faded and have no "See more".
class AssignmentCard extends StatelessWidget {
  static const _fade = 0.72;

  final StudentAssignment assignment;
  final VoidCallback onTap;

  const AssignmentCard({
    super.key,
    required this.assignment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));
    final isPending = assignment.status == AssignmentStatus.pending;
    final opacity = isPending ? 1.0 : _fade;
    final textColor = AppColors.assignmentText.withValues(alpha: opacity);

    return AppTappable(
      onTap: onTap,
      borderRadius: radius,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        decoration: const BoxDecoration(
          color: AppColors.assignmentCardBg,
          borderRadius: radius,
        ),
        // In front, so the border does not add to the padding.
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: AppColors.heroCardBorder.withValues(alpha: opacity),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardHeader(
              assignment: assignment,
              textColor: textColor,
              isPending: isPending,
            ),
            const SizedBox(height: 24),
            Text(
              'Instructions:',
              style: AppTypography.cardMeta.copyWith(
                color: textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              // Submitted cards keep the space of the "See more" button.
              constraints: BoxConstraints(minHeight: isPending ? 60 : 92),
              child: Text(
                assignment.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.cardBody.copyWith(color: textColor),
              ),
            ),
            if (isPending) ...[const SizedBox(height: 8), const _SeeMore()],
          ],
        ),
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  final StudentAssignment assignment;
  final Color textColor;
  final bool isPending;

  const _CardHeader({
    required this.assignment,
    required this.textColor,
    required this.isPending,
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
          foregroundDecoration: isPending
              ? null
              : const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x807C7C7C),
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

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }
}

class _SeeMore extends StatelessWidget {
  const _SeeMore();

  @override
  Widget build(BuildContext context) {
    // Figma: 78 x 24, horizontal padding 16, radius 14.
    return Container(
      constraints: const BoxConstraints(minWidth: 78, minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5.5),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text(
        'See more',
        textAlign: TextAlign.center,
        style: AppTypography.cardAction,
      ),
    );
  }
}
