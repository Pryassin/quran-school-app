import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Gray rounded block shown in place of content that is loading.
class SkeletonBone extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const SkeletonBone({
    super.key,
    required this.width,
    required this.height,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.skeleton,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Bones of a screen header: the back arrow and the centered title.
class SkeletonHeader extends StatelessWidget {
  const SkeletonHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: SkeletonBone(width: 32, height: 32, radius: 16),
        ),
        SkeletonBone(width: 143, height: 24),
      ],
    );
  }
}
