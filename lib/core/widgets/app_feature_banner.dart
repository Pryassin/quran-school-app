import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_primary_button.dart';

class AppFeatureBanner extends StatelessWidget {
  /// Small line above the title.
  final String? label;
  final String titlePrefix;
  final String titleHighlight;
  final String titleSuffix;
  final String subtitle;

  /// The longest line of the title and subtitle.
  final double textWidth;
  final String imagePath;
  final String actionLabel;
  final VoidCallback onAction;

  const AppFeatureBanner({
    super.key,
    this.label,
    required this.titlePrefix,
    required this.titleHighlight,
    this.titleSuffix = '',
    required this.subtitle,
    this.textWidth = 229,
    required this.imagePath,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(22));
    // Figma banner: 343 x 140, padding 16, corner radius 22, content clipped.
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 140),
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.heroCardBg,
        borderRadius: radius,
      ),
      // Drawn in front so the border also runs over the photo.
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: AppColors.heroCardBorder),
      ),
      child: Stack(
        children: [
          // Photo 131 x 144, flush with the top right corner, with a
          // large rounded bottom left corner. The text sits on top of it.
          Positioned(
            right: 0,
            top: 0,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(171),
              ),
              child: Image.asset(
                imagePath,
                width: 131,
                height: 144,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            // Figma: 24 above and 15 below the button. Both are 12 less here
            // because the button's touch area adds 12 px on each side.
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label case final label?) ...[
                  Text(label, style: AppTypography.cardMeta),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  width: textWidth,
                  child: Text.rich(
                    TextSpan(
                      style: AppTypography.bannerTitle,
                      children: [
                        TextSpan(text: titlePrefix),
                        TextSpan(
                          text: titleHighlight,
                          style: const TextStyle(color: AppColors.primaryGreen),
                        ),
                        TextSpan(text: titleSuffix),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: textWidth,
                  child: Text(subtitle, style: AppTypography.bodyMuted),
                ),
                const SizedBox(height: 12),
                AppPrimaryButton(label: actionLabel, onPressed: onAction),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
