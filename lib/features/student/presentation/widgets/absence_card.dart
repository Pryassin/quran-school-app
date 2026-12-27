import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_user_avatar.dart';
import '../../../../shared/models/attendance_model.dart';

/// One missed class. Figma: full width, 96 high, 52 px photo.
class AbsenceCard extends StatelessWidget {
  final AttendanceRecord absence;

  const AbsenceCard({super.key, required this.absence});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.absenceCardBg,
      child: Row(
        spacing: 16,
        children: [
          AppUserAvatar(
            name: absence.teacherName,
            photoId: absence.teacherPhotoId,
            size: 52,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  absence.teacherName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.answerTitle.copyWith(
                    color: AppColors.navSelected,
                  ),
                ),
                Text(
                  absence.subjectName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.listBody,
                ),
                Text(
                  formatDate(absence.date),
                  style: AppTypography.listBody.copyWith(
                    fontSize: 11,
                    height: 20 / 11,
                  ),
                ),
              ],
            ),
          ),
          const AppBadge(label: 'Absent', color: AppColors.absentBg),
        ],
      ),
    );
  }
}
