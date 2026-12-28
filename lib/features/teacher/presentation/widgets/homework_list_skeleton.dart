import 'package:flutter/material.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/widgets/skeleton_bone.dart';

/// Loading state of My Homeworks, from the Figma frame "HW Loading".
class HomeworkListSkeleton extends StatelessWidget {
  const HomeworkListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonPage(
      label: t('Loading homeworks'),
      children: [
        const SkeletonHeader(),
        const SizedBox(height: 24),
        const SkeletonBone(width: double.infinity, height: 32, radius: 16),
        const SizedBox(height: 32),
        const SkeletonChips(),
        const SizedBox(height: 32),
        for (var card = 0; card < 4; card++)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: SkeletonBone(
              width: double.infinity,
              height: 124,
              radius: 12,
            ),
          ),
      ],
    );
  }
}
