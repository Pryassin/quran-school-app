import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chevron.dart';

/// Card of a list that opens a page. Figma: 343 x 84, with a 52 px photo.
class PhotoCard extends StatelessWidget {
  final Widget photo;
  final String title;
  final String detail;

  /// In place of the arrow.
  final Widget? trailing;
  final VoidCallback onTap;

  const PhotoCard({
    super.key,
    required this.photo,
    required this.title,
    required this.detail,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: 16,
        children: [
          photo,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.answerTitle,
                ),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.listBody,
                ),
              ],
            ),
          ),
          trailing ?? const AppChevron(color: AppColors.primaryGreen),
        ],
      ),
    );
  }
}
