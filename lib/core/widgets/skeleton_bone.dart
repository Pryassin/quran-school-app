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
