import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chevron.dart';

/// Figma: 343 x 56, with a 24 px icon. Shows [value], and an arrow when it
/// can be tapped.
class ProfileRow extends StatelessWidget {
  final String icon;
  final String label;
  final String? value;
  final Color? color;
  final VoidCallback? onTap;

  const ProfileRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    final color = this.color ?? AppColors.assignmentText;
    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: 16,
        children: [
          SvgPicture.asset(
            'assets/icons/$icon.svg',
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),
          Expanded(
            child: Text(
              label,
              style: AppTypography.field.copyWith(color: color),
            ),
          ),
          if (value != null)
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: AppTypography.field.copyWith(color: AppColors.textMuted),
              ),
            ),
          if (onTap != null) AppChevron(color: AppColors.primaryGreen),
        ],
      ),
    );
  }
}
