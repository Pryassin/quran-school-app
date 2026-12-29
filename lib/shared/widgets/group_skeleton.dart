import 'package:flutter/material.dart';

import '../../core/l10n/app_language.dart';
import '../../core/widgets/skeleton_bone.dart';

/// Loading state of My Groups, from the Figma frame "Groups Loading".
class GroupSkeleton extends StatelessWidget {
  const GroupSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonPage(
      label: t('Loading groups'),
      children: [
        const SkeletonHeader(),
        const SizedBox(height: 40),
        const Center(child: SkeletonBone(width: 120, height: 120, radius: 60)),
        const SizedBox(height: 16),
        const Center(child: SkeletonBone(width: 120, height: 20)),
        const SizedBox(height: 40),
        for (final (width, height, gap) in const [
          (80.0, 12.0, 8.0),
          (143.0, 20.0, 40.0),
          (80.0, 12.0, 8.0),
          (240.0, 20.0, 8.0),
          (177.0, 12.0, 16.0),
          (240.0, 20.0, 8.0),
          (177.0, 12.0, 16.0),
          (240.0, 20.0, 8.0),
          (177.0, 12.0, 0.0),
        ])
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(bottom: gap),
              child: SkeletonBone(width: width, height: height),
            ),
          ),
      ],
    );
  }
}
