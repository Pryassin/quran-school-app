import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_chevron.dart';
import 'app_tappable.dart';

/// News card from the Figma Student Home design: 275 x 128, with a
/// 275 x 96 image (corner radius 12) above a caption and an arrow.
class AppNewsCard extends StatelessWidget {
  static const double width = 275;

  final String title;

  /// Null while it loads, or when there is none.
  final ImageProvider? image;
  final VoidCallback onTap;

  const AppNewsCard({
    super.key,
    required this.title,
    required this.image,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));
    final image = this.image;
    return AppTappable(
      onTap: onTap,
      borderRadius: radius,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 96,
              decoration: BoxDecoration(
                borderRadius: radius,
                color: AppColors.skeletonLight,
                image: image == null
                    ? null
                    : DecorationImage(image: image, fit: BoxFit.cover),
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: AppColors.newsCardBorder, width: 0.5),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.newsTitle,
                  ),
                ),
                const SizedBox(width: 8),
                const AppChevron(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
