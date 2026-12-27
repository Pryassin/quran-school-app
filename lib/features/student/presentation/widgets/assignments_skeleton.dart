import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Loading state of the My Assignments screen, from the Figma frame
/// "Assignment Loading".
class AssignmentsSkeleton extends StatelessWidget {
  const AssignmentsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading assignments',
      child: const SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _Bone(width: 32, height: 32, radius: 16),
                ),
                _Bone(width: 143, height: 24),
              ],
            ),
            SizedBox(height: 32),
            _SwitchBone(),
            SizedBox(height: 36),
            _ChipBones(),
            SizedBox(height: 40),
            _CardBone(),
            SizedBox(height: 24),
            _CardBone(),
          ],
        ),
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _Bone({required this.width, required this.height, this.radius = 10});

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

class _SwitchBone extends StatelessWidget {
  const _SwitchBone();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: AppColors.skeletonLight,
        borderRadius: BorderRadius.circular(100),
      ),
      child: const FractionallySizedBox(
        widthFactor: 0.5,
        heightFactor: 1,
        child: ColoredBox(color: AppColors.skeleton),
      ),
    );
  }
}

class _ChipBones extends StatelessWidget {
  const _ChipBones();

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
          _Bone(width: 67, height: 32, radius: 16),
          _Bone(width: 67, height: 32, radius: 16),
          _Bone(width: 67, height: 32, radius: 16),
          _Bone(width: 67, height: 32, radius: 16),
          _Bone(width: 67, height: 32, radius: 16),
        ],
      ),
    );
  }
}

class _CardBone extends StatelessWidget {
  const _CardBone();

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: const BoxDecoration(
        color: AppColors.assignmentCardBg,
        borderRadius: radius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: AppColors.heroCardBorder),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 12,
            children: [
              _Bone(width: 56, height: 56, radius: 28),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  _Bone(width: 86, height: 14),
                  _Bone(width: 143, height: 20),
                  _Bone(width: 86, height: 14),
                ],
              ),
            ],
          ),
          SizedBox(height: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              _Bone(width: 86, height: 14),
              _Bone(width: 263, height: 14),
              _Bone(width: 263, height: 14),
              _Bone(width: 177, height: 14),
              _Bone(width: 78, height: 24, radius: 14),
            ],
          ),
        ],
      ),
    );
  }
}
