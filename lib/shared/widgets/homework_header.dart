import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_user_avatar.dart';

/// Photo and name of a person, with the title and date of a homework, at the
/// top of a card.
class HomeworkHeader extends StatelessWidget {
  final String name;
  final String? photoId;
  final String title;
  final String date;
  final Color? textColor;

  /// Covers the photo with gray, for submitted assignments in the list.
  final bool isFaded;

  /// Next to the text.
  final Widget? trailing;

  const HomeworkHeader({
    super.key,
    required this.name,
    required this.photoId,
    required this.title,
    required this.date,
    this.textColor,
    this.isFaded = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = this.textColor ?? AppColors.assignmentText;
    final metaStyle = AppTypography.cardMeta.copyWith(color: textColor);
    return Row(
      children: [
        AppUserAvatar(name: name, photoId: photoId, size: 56, isFaded: isFaded),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(name, style: metaStyle),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.cardTitle.copyWith(color: textColor),
              ),
              Text(date, style: metaStyle),
            ],
          ),
        ),
        if (trailing case final trailing?) ...[
          const SizedBox(width: 12),
          trailing,
        ],
      ],
    );
  }
}
