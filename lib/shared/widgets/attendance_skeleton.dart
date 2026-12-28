import 'package:flutter/material.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/skeleton_bone.dart';

/// Loading state of the My Attendance screen, from the Figma frame
/// "Attendance loading".
class AttendanceSkeleton extends StatelessWidget {
  const AttendanceSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: t('Loading attendance'),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: SkeletonHeader(),
            ),
            const _CardBone(),
            const _MonthBone(),
            const _CardBone(),
            const _MonthBone(),
            const _CardBone(),
            _CardBone(color: AppColors.background),
          ],
        ),
      ),
    );
  }
}

class _MonthBone extends StatelessWidget {
  const _MonthBone();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: SkeletonBone(width: 80, height: 12),
      ),
    );
  }
}

class _CardBone extends StatelessWidget {
  final Color? color;

  const _CardBone({this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 96,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: color ?? AppColors.skeletonCard,
      child: const Row(
        children: [
          SkeletonBone(width: 52, height: 52, radius: 26),
          SizedBox(width: 16),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              SkeletonBone(width: 143, height: 24),
              SkeletonBone(width: 143, height: 16),
              SkeletonBone(width: 80, height: 12),
            ],
          ),
          Spacer(),
          SkeletonBone(width: 32, height: 32, radius: 16),
        ],
      ),
    );
  }
}
