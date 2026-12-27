import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_action_tile.dart';
import '../../../core/widgets/app_feature_banner.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_section_header.dart';
import '../providers/student_school_provider.dart';
import 'widgets/home_news.dart';

class StudentHomeScreen extends ConsumerWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: AppRefreshIndicator(
          onRefresh: () => ref.refresh(newsProvider.future),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _BrandHeader(),
                      const SizedBox(height: 24),
                      AppFeatureBanner(
                        titlePrefix: 'See your ',
                        titleHighlight: 'Enrollments',
                        subtitle: 'View your enrolled courses and continue learning journey',
                        imagePath: 'assets/images/banner_enrollments.jpg',
                        actionLabel: 'See Now',
                        onAction: () => context.go('/student/enrollments'),
                      ),
                      // Figma: 16 px between the banner and the tiles.
                      const SizedBox(height: 16),

                      GridView(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: AppActionTile.heightOf(context),
                          mainAxisSpacing: 17,
                          crossAxisSpacing: 23,
                        ),
                        children: [
                          AppActionTile(
                            title: 'Your\nProgress',
                            backgroundColor: AppColors.cardCoral,
                            assetPath: 'assets/images/tile_progress.png',
                            iconWidth: 81,
                            iconHeight: 76,
                            iconTop: 18,
                            onTap: () => context.go('/student/progress'),
                          ),
                          AppActionTile(
                            title: 'Your\nAttendance',
                            backgroundColor: AppColors.cardPurple,
                            assetPath: 'assets/images/tile_attendance.png',
                            iconWidth: 74,
                            iconHeight: 76,
                            iconTop: 19,
                            onTap: () => context.go('/student/attendance'),
                          ),
                          AppActionTile(
                            title: 'Your\nGroup',
                            backgroundColor: AppColors.cardBlue,
                            assetPath: 'assets/images/tile_group.png',
                            iconWidth: 83,
                            iconHeight: 67,
                            iconTop: 27,
                            onTap: () => context.go('/student/group'),
                          ),
                          AppActionTile(
                            title: 'See\nSchedule',
                            backgroundColor: AppColors.cardMint,
                            assetPath: 'assets/images/tile_schedule.png',
                            iconWidth: 79,
                            iconHeight: 80,
                            iconTop: 14,
                            onTap: () => context.go('/student/schedule'),
                          ),
                        ],
                      ),
                      // Figma: 24 px between the tiles and the News header.
                      const SizedBox(height: 24),

                      const AppSectionHeader(title: 'News'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const HomeNews(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset('assets/images/logo.png', width: 40, height: 39),
        const SizedBox(width: 8),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ASSAHABA', style: AppTypography.brandTitle),
              Text(
                'Centre Communautaire Islamic',
                style: AppTypography.brandSubtitle,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
