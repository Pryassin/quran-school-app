import 'package:flutter/material.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_badge.dart';
import '../../core/widgets/app_tappable.dart';
import '../models/assignment_model.dart';
import 'homework_header.dart';

/// Assignment card. Figma: 343 x 252, radius 12, padding 16 x 24. The whole
/// card is tappable; "See more" only shows that, on pending assignments.
/// Submitted assignments are faded, or have a badge with [showsStatus].
class AssignmentCard extends StatelessWidget {
  static const _fade = 0.72;

  final StudentAssignment assignment;

  /// Whether a badge says how far the homework is.
  final bool showsStatus;
  final VoidCallback onTap;

  const AssignmentCard({
    super.key,
    required this.assignment,
    this.showsStatus = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));
    final isPending = assignment.status == AssignmentStatus.pending;
    final opacity = isPending || showsStatus ? 1.0 : _fade;
    final textColor = AppColors.assignmentText.withValues(alpha: opacity);

    return AppTappable(
      onTap: onTap,
      borderRadius: radius,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        decoration: BoxDecoration(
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
            HomeworkHeader(
              name: assignment.teacherName,
              photoId: assignment.teacherPhotoId,
              title: assignment.title,
              date: formatDate(assignment.dueDate),
              textColor: textColor,
              isFaded: !isPending && !showsStatus,
              trailing: showsStatus ? _statusBadge() : null,
            ),
            const SizedBox(height: 24),
            Text(
              t('Instructions:'),
              style: AppTypography.cardMeta.copyWith(
                color: textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              // Submitted cards keep the space of the "See more" button.
              constraints: BoxConstraints(
                minHeight: showsStatus
                    ? 0
                    : isPending
                    ? 60
                    : 92,
              ),
              child: Text(
                _preview(assignment.instructions.text),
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

  Widget _statusBadge() => switch (assignment.status) {
    AssignmentStatus.graded => AppBadge(
      label: t('Graded'),
      color: AppColors.selectedBg,
    ),
    AssignmentStatus.submitted => AppBadge(
      label: t('Sent'),
      color: AppColors.pendingBg,
    ),
    AssignmentStatus.pending when assignment.isPastDue => AppBadge(
      label: t('Overdue'),
      color: AppColors.absentBg,
    ),
    AssignmentStatus.pending => AppBadge(
      label: t('Not sent'),
      color: AppColors.pendingBg,
    ),
  };

  /// The first paragraph. Dots show that the details have more, as in Figma.
  static String _preview(String description) {
    final text = description.trim();
    final end = text.indexOf('\n\n');
    return end < 0 ? text : '${text.substring(0, end)}....';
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
        color: AppColors.greenFill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        t('See more'),
        textAlign: TextAlign.center,
        style: AppTypography.cardAction,
      ),
    );
  }
}
