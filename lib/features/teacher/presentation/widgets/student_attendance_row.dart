import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_user_avatar.dart';
import '../../../../shared/widgets/person_tile.dart';

/// One student of the group. Figma: full width, 84 high, 52 px photo.
class StudentAttendanceRow extends StatelessWidget {
  final String name;
  final String? photoId;
  final String detail;
  final bool isAbsent;
  final VoidCallback? onTap;

  /// Whether the attendance was saved. Before that, only the absent students
  /// have a badge.
  final bool isMarked;

  /// A row that can be tapped, for a day that is not saved yet.
  const StudentAttendanceRow({
    super.key,
    required this.name,
    required this.photoId,
    required this.detail,
    required this.isAbsent,
    required this.onTap,
  }) : isMarked = false;

  const StudentAttendanceRow.marked({
    super.key,
    required this.name,
    required this.photoId,
    required this.detail,
    required this.isAbsent,
  }) : isMarked = true,
       onTap = null;

  @override
  Widget build(BuildContext context) {
    final isSelected = isAbsent && !isMarked;
    return Semantics(
      button: !isMarked,
      selected: isSelected,
      child: Material(
        color: isSelected ? AppColors.absentRowBg : AppColors.absenceCardBg,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: PersonTile(
              photo: isSelected
                  ? const CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.error,
                      child: Icon(Icons.close, color: Colors.white),
                    )
                  : AppUserAvatar(name: name, photoId: photoId, size: 52),
              name: name,
              detail: detail,
              trailing: isAbsent
                  ? const AppBadge(label: 'Absent', color: AppColors.absentBg)
                  : isMarked
                  ? const AppBadge(
                      label: 'Present',
                      color: AppColors.selectedBg,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
