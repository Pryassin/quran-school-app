import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_initials_avatar.dart';

/// A teacher with the subject they teach. Figma: 40 px photo.
class TeacherTile extends StatelessWidget {
  final String name;
  final String subject;

  /// The size of [name] is 14 instead of 16, and [subject] is smaller too.
  final bool isCompact;
  final Widget? trailing;

  const TeacherTile({
    super.key,
    required this.name,
    required this.subject,
    this.isCompact = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        // TODO: Show the teacher's photo, as in Figma, once the API has it
        AppInitialsAvatar(name: name, size: 40),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.answerTitle.copyWith(
                  fontSize: isCompact ? 14 : 16,
                  height: 1.25,
                ),
              ),
              Text(
                subject,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: isCompact
                    ? AppTypography.caption
                    : AppTypography.bodyMuted,
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
