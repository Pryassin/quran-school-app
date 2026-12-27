import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

/// Logo and name of the school, at the top of Home.
class AppBrandHeader extends StatelessWidget {
  const AppBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset('assets/images/logo.png', width: 40, height: 39),
        const SizedBox(width: 8),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ASSAHABA', style: AppTypography.brandTitle),
              Text(
                'Centre Communautaire Islamic',
                style: AppTypography.brandSubtitle,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
