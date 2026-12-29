import 'package:flutter/material.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/skeleton_bone.dart';

/// Loading state of My Schedule, from the Figma frame "Schedule loading".
class ScheduleSkeleton extends StatelessWidget {
  const ScheduleSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonPage(
      label: t('Loading schedule'),
      children: [
        const SkeletonHeader(),
        const SizedBox(height: 40),
        const SkeletonHeader(),
        const SizedBox(height: 32),
        const SkeletonChips(),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.skeletonCard,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              const SkeletonBone(width: 177, height: 20),
              for (var row = 0; row < 4; row++)
                const SkeletonBone(width: double.infinity, height: 56),
            ],
          ),
        ),
      ],
    );
  }
}
