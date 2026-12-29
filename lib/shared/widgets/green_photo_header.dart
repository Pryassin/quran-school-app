import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_screen_header.dart';

/// Green header with a 120 px photo, half over the gray panel below it.
class GreenPhotoHeader extends StatelessWidget {
  static const photoSize = 120.0;

  final String title;
  final VoidCallback onBack;

  /// Round, with a size of [photoSize].
  final Widget photo;

  const GreenPhotoHeader({
    super.key,
    required this.title,
    required this.onBack,
    required this.photo,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.selectedBg,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            top: -44,
            left: 0,
            right: 0,
            child: SvgPicture.asset(
              'assets/images/login_pattern.svg',
              colorFilter: AppColors.patternFilter,
              excludeFromSemantics: true,
            ),
          ),
          Container(
            height: photoSize / 2 + 1,
            decoration: BoxDecoration(
              color: AppColors.panelBg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
          ),
          Column(
            children: [
              AppScreenHeader(title: title, onBack: onBack),
              const SizedBox(height: 16),
              Container(
                width: photoSize,
                height: photoSize,
                foregroundDecoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.heroCardBorder),
                ),
                child: photo,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
