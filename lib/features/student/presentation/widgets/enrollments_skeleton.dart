import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_bone.dart';

/// Loading state of My enrollments, from the Figma frame "Enrollments
/// loading".
class EnrollmentsSkeleton extends StatelessWidget {
  const EnrollmentsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkeletonPage(
      label: 'Loading enrollments',
      children: [
        SkeletonHeader(),
        SizedBox(height: 20),
        _CardBone(),
        SizedBox(height: 16),
        _CardBone(),
        SizedBox(height: 16),
        _CardBone(),
      ],
    );
  }
}

class _CardBone extends StatelessWidget {
  const _CardBone();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.skeletonCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        spacing: 16,
        children: [
          SkeletonBone(width: 52, height: 52, radius: 26),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                SkeletonBone(width: 177, height: 20),
                SkeletonBone(width: 143, height: 14),
              ],
            ),
          ),
          SkeletonBone(width: 32, height: 32, radius: 16),
        ],
      ),
    );
  }
}
