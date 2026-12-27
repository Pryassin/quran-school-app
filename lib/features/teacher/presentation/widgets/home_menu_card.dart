import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chevron.dart';

/// Full-width entry of the teacher's Home. Figma: 343 x 96, with a 52 px icon.
class HomeMenuCard extends StatelessWidget {
  final String title;
  final Color color;
  final String imagePath;
  final VoidCallback onTap;

  const HomeMenuCard({
    super.key,
    required this.title,
    required this.color,
    required this.imagePath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: color,
      radius: 22,
      onTap: onTap,
      child: Row(
        spacing: 12,
        children: [
          // The images have a transparent margin around the icon.
          Image.asset(
            imagePath,
            width: 64,
            height: 64,
            filterQuality: FilterQuality.medium,
          ),
          Expanded(child: Text(title, style: AppTypography.tileTitle)),
          const AppChevron(color: AppColors.primaryGreen),
        ],
      ),
    );
  }
}
