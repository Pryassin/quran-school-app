import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../l10n/app_language.dart';
import '../theme/app_typography.dart';

/// Logo and name of the school, at the top of Home.
class AppBrandHeader extends StatelessWidget {
  const AppBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(
          'assets/images/school_logo.svg',
          width: 40,
          height: 40,
          excludeFromSemantics: true,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t('THE COMPANIONS SCHOOL'), style: AppTypography.brandTitle),
              Text(
                'Assahaba Islamic Center',
                style: AppTypography.brandSubtitle,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
