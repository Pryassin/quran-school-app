import 'package:flutter/material.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_badge.dart';
import '../../core/widgets/app_user_avatar.dart';
import '../models/attendance_model.dart';

/// Whether the student was at one class. Figma: full width, 96 high, 52 px photo.
class AttendanceCard extends StatelessWidget {
  final AttendanceRecord record;

  const AttendanceCard({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.absenceCardBg,
      child: Row(
        spacing: 16,
        children: [
          AppUserAvatar(
            name: record.teacherName,
            photoId: record.teacherPhotoId,
            size: 52,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.teacherName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.answerTitle.copyWith(
                    color: AppColors.navSelected,
                  ),
                ),
                Text(
                  record.subjectName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.listBody,
                ),
                Text(
                  formatDate(record.date),
                  style: AppTypography.listBody.copyWith(
                    fontSize: 11,
                    height: 20 / 11,
                  ),
                ),
              ],
            ),
          ),
          record.isAbsent
              ? AppBadge(label: t('Absent'), color: AppColors.absentBg)
              : AppBadge(label: t('Present'), color: AppColors.selectedBg),
        ],
      ),
    );
  }
}
