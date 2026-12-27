import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_bone.dart';

/// Loading state of the homework screens, from the Figma frame
/// "HW Submission Loading".
class HomeworkSubmissionSkeleton extends StatelessWidget {
  const HomeworkSubmissionSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading homework',
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: SkeletonBone(width: 32, height: 32, radius: 16),
                ),
                SkeletonBone(width: 143, height: 24),
              ],
            ),
            const SizedBox(height: 25),
            const SkeletonBone(width: double.infinity, height: 14),
            const SizedBox(height: 6),
            const Align(
              alignment: Alignment.centerLeft,
              child: SkeletonBone(width: 126, height: 14),
            ),
            const SizedBox(height: 19),
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.skeletonCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        SkeletonBone(width: 48, height: 14),
                        SkeletonBone(width: 64, height: 14),
                      ],
                    ),
                  ),
                  SkeletonBone(width: 24, height: 24, radius: 12),
                ],
              ),
            ),
            const SizedBox(height: 71),
            const _UploadBones(),
            const SizedBox(height: 82),
            const _UploadBones(),
            const SizedBox(height: 129),
            const SkeletonBone(width: double.infinity, height: 40, radius: 12),
          ],
        ),
      ),
    );
  }
}

class _UploadBones extends StatelessWidget {
  const _UploadBones();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          SkeletonBone(width: 24, height: 24, radius: 12),
          SizedBox(height: 8),
          SkeletonBone(width: 61, height: 14),
          SizedBox(height: 10),
          SkeletonBone(width: double.infinity, height: 24, radius: 5),
        ],
      ),
    );
  }
}
