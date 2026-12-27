import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_initials_avatar.dart';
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
          // TODO: Show the teacher's photo, as in Figma, once the API has it
          AppInitialsAvatar(name: absence.teacherName, size: 52),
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
          const _AbsentBadge(),
        ],
      ),
    );
  }
}

/// Figma: 46 x 19, radius 16.
class _AbsentBadge extends StatelessWidget {
  const _AbsentBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.absentBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Text('Absent', style: AppTypography.badge),
    );
  }
}
