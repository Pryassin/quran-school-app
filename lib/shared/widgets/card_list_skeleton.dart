import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/skeleton_bone.dart';

/// Loading state of a list of cards with a photo and two lines, from the Figma
/// frames "Enrollments loading" and "HW groups loading".
class CardListSkeleton extends StatelessWidget {
  final String label;
  final int cardCount;

  const CardListSkeleton({super.key, required this.label, this.cardCount = 3});

  @override
  Widget build(BuildContext context) {
    return SkeletonPage(
      label: label,
      children: [
        const SkeletonHeader(),
        const SizedBox(height: 20),
        for (var card = 0; card < cardCount; card++)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: _CardBone(),
          ),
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
