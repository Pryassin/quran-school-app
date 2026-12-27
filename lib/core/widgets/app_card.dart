import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'app_tappable.dart';

/// Bordered surface with a corner radius of 12, as on most Figma screens.
class AppCard extends StatelessWidget {
  static const _radius = BorderRadius.all(Radius.circular(12));

  final EdgeInsets padding;
  final Color color;
  final VoidCallback? onTap;
  final Widget child;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = AppColors.assignmentCardBg,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(color: color, borderRadius: _radius),
      // In front, so the border does not add to the padding.
      foregroundDecoration: BoxDecoration(
        borderRadius: _radius,
        border: Border.all(color: AppColors.heroCardBorder),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return AppTappable(onTap: onTap, borderRadius: _radius, child: card);
  }
}
