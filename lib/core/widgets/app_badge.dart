import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

/// Small rounded label. Figma: 19 high, radius 16.
class AppBadge extends StatelessWidget {
  final String label;
  final Color color;

  const AppBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(label, style: AppTypography.badge),
    );
  }
}
