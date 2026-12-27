import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

class AppSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const AppSectionHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(title, style: AppTypography.sectionTitle)),
        if (trailing != null) trailing!,
      ],
    );
  }
}
