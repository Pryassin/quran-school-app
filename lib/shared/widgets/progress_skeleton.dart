import 'package:flutter/material.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/skeleton_bone.dart';

/// Loading state of My progress, from the Figma frame "Progress loading".
class ProgressSkeleton extends StatelessWidget {
  const ProgressSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonPage(
      label: t('Loading progress'),
      children: const [
        SkeletonHeader(),
        SizedBox(height: 28),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  SkeletonBone(width: 80, height: 12),
                  SkeletonBone(width: 177, height: 20),
                  SkeletonBone(width: 143, height: 12),
                ],
              ),
            ),
            SkeletonBone(width: 72, height: 72, radius: 36),
          ],
        ),
        SizedBox(height: 32),
        SkeletonChips(),
        SizedBox(height: 40),
        _CardBone(),
        SizedBox(height: 24),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.skeletonCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          SkeletonBone(width: 86, height: 14),
          SkeletonBone(width: 143, height: 20),
          SkeletonBone(width: 86, height: 14),
          SizedBox(height: 16),
          SkeletonBone(width: 86, height: 14),
          SkeletonBone(width: double.infinity, height: 14),
          SkeletonBone(width: double.infinity, height: 14),
          SkeletonBone(width: 177, height: 14),
        ],
      ),
    );
  }
}
