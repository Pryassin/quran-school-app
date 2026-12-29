import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// A text with a small title above it, on the card of a homework.
class TitledText extends StatelessWidget {
  final String title;
  final String text;

  const TitledText({super.key, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          title,
          style: AppTypography.cardMeta.copyWith(
            color: AppColors.assignmentText,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          text,
          style: AppTypography.cardBody.copyWith(
            color: AppColors.assignmentText,
          ),
        ),
      ],
    );
  }
}
