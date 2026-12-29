import 'package:flutter/material.dart';

import '../../core/theme/app_typography.dart';

/// A person or a group with a line below the name. Figma: 40 px photo.
class PersonTile extends StatelessWidget {
  final Widget photo;
  final String name;
  final String detail;

  /// The size of [name] is 14 instead of 16, and [detail] is smaller too.
  final bool isCompact;
  final Widget? trailing;

  const PersonTile({
    super.key,
    required this.photo,
    required this.name,
    required this.detail,
    this.isCompact = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        photo,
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
                detail,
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
