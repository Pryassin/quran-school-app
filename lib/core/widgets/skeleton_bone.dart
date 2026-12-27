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

/// Page of bones, for the loading state of a screen. Read aloud as [label].
class SkeletonPage extends StatelessWidget {
  final String label;
  final EdgeInsets padding;
  final List<Widget> children;

  const SkeletonPage({
    super.key,
    required this.label,
    required this.children,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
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

/// Bones of a row of filter chips.
class SkeletonChips extends StatelessWidget {
  const SkeletonChips({super.key});

  @override
  Widget build(BuildContext context) {
    // The last chip runs past the right edge of the screen, as in Figma.
    return const SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: NeverScrollableScrollPhysics(),
      clipBehavior: Clip.none,
      child: Row(
        spacing: 8,
        children: [
          SkeletonBone(width: 67, height: 32, radius: 16),
          SkeletonBone(width: 67, height: 32, radius: 16),
          SkeletonBone(width: 67, height: 32, radius: 16),
          SkeletonBone(width: 67, height: 32, radius: 16),
          SkeletonBone(width: 67, height: 32, radius: 16),
        ],
      ),
    );
  }
}
