import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'app_tappable.dart';

/// Bordered surface. Its corner radius is 12 on most Figma screens.
class AppCard extends StatelessWidget {
  final EdgeInsets padding;

  /// The usual card color by default.
  final Color? color;
  final double radius;
  final VoidCallback? onTap;
  final Widget child;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.radius = 12,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;
    final borderRadius = BorderRadius.circular(radius);
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.assignmentCardBg,
        borderRadius: borderRadius,
      ),
      // In front, so the border does not add to the padding.
      foregroundDecoration: BoxDecoration(
        borderRadius: borderRadius,
        border: Border.all(color: AppColors.heroCardBorder),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return AppTappable(onTap: onTap, borderRadius: borderRadius, child: card);
  }
}
