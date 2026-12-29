import 'package:flutter/material.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/utils/grade_format.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_file_icon.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_user_avatar.dart';
import '../../../../shared/models/student_homework.dart';

/// Homework of one student. Figma: 343 x 124, with a 36 px photo.
class HomeworkCard extends StatelessWidget {
  final StudentHomework homework;
  final VoidCallback onOpen;

  const HomeworkCard({super.key, required this.homework, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final grade = homework.grade;
    final files = homework.submission.files;
    return AppCard(
      onTap: onOpen,
      // The button adds 12 px above and below itself.
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        children: [
          Row(
            spacing: 8,
            children: [
              AppUserAvatar(
                name: homework.studentName,
                photoId: homework.studentPhotoId,
                size: 36,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      homework.assignmentTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle.copyWith(
                        color: AppColors.assignmentText,
                      ),
                    ),
                    Text(
                      homework.studentName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardMeta.copyWith(
                        color: AppColors.assignmentText,
                      ),
                    ),
                  ],
                ),
              ),
              AppBadge(
                label: grade == null
                    ? t('Pending')
                    : '${formatGrade(grade)}/100',
                color: grade == null
                    ? AppColors.pendingBg
                    : AppColors.selectedBg,
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Text(
                      formatLongDate(homework.sentAt),
                      style: AppTypography.bodyMuted.copyWith(
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    if (files.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (files.any((file) => file.isImage))
                            _FileTag(
                              icon: 'file_image',
                              label: t('Homework.IMG'),
                            ),
                          if (files.any((file) => !file.isImage))
                            _FileTag(
                              icon: 'file_pdf',
                              label: t('Homework.PDF'),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              AppPrimaryButton(
                label: homework.isCorrected ? t('View') : t('Evaluate'),
                onPressed: onOpen,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Says that the homework has photos or a PDF.
class _FileTag extends StatelessWidget {
  final String icon;
  final String label;

  const _FileTag({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.panelBg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          AppFileIcon(icon, size: 12),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.attachment,
            ),
          ),
        ],
      ),
    );
  }
}
