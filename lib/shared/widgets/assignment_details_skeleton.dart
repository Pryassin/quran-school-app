import 'package:flutter/material.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/skeleton_bone.dart';

/// Loading state below the header of the assignment details, from the Figma
/// frame "Assignment Details Loading".
class AssignmentDetailsSkeleton extends StatelessWidget {
  static const _lineWidths = <double>[
    ...[86, 311, 311, 184],
    ...[86, 263, 263, 263, 144],
    ...[86, 263, 263, 263, 194],
    ...[86, 263, 263, 226],
    ...[86, 263, 263, 263, 120],
  ];

  const AssignmentDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: t('Loading assignment'),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 606,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              decoration: BoxDecoration(
                color: AppColors.skeletonCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _HeaderBones(),
                  const SizedBox(height: 24),
                  for (final width in _lineWidths) ...[
                    SkeletonBone(width: width, height: 10),
                    const SizedBox(height: 8),
                  ],
                  const Row(
                    spacing: 8,
                    children: [
                      SkeletonBone(width: 72, height: 54, radius: 6),
                      SkeletonBone(width: 72, height: 54, radius: 6),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 60),
            const SkeletonBone(width: double.infinity, height: 40, radius: 12),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _HeaderBones extends StatelessWidget {
  const _HeaderBones();

  @override
  Widget build(BuildContext context) {
    return const Row(
      spacing: 12,
      children: [
        SkeletonBone(width: 56, height: 56, radius: 28),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            SkeletonBone(width: 86, height: 10),
            SkeletonBone(width: 143, height: 20),
            SkeletonBone(width: 86, height: 14),
          ],
        ),
      ],
    );
  }
}
