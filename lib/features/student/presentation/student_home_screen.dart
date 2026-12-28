import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_action_tile.dart';
import '../../../core/widgets/app_brand_header.dart';
import '../../../core/widgets/app_feature_banner.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_section_header.dart';
import '../../../shared/providers/news_provider.dart';
import '../../../shared/widgets/home_news.dart';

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
                      const AppBrandHeader(),
                      const SizedBox(height: 24),
                      AppFeatureBanner(
                        title: t('See your *Enrollments*'),
                        subtitle: t(
                          'View your enrolled courses and continue learning journey',
                        ),
                        imagePath: 'assets/images/banner_enrollments.jpg',
                        actionLabel: t('See Now'),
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
                            title: t('Your\nProgress'),
                            backgroundColor: AppColors.cardCoral,
                            assetPath: 'assets/images/tile_progress.png',
                            iconWidth: 81,
                            iconHeight: 76,
                            iconTop: 18,
                            onTap: () => context.go('/student/progress'),
                          ),
                          AppActionTile(
                            title: t('Your\nAttendance'),
                            backgroundColor: AppColors.cardPurple,
                            assetPath: 'assets/images/tile_attendance.png',
                            iconWidth: 74,
                            iconHeight: 76,
                            iconTop: 19,
                            onTap: () => context.go('/student/attendance'),
                          ),
                          AppActionTile(
                            title: t('Your\nGroup'),
                            backgroundColor: AppColors.cardBlue,
                            assetPath: 'assets/images/tile_group.png',
                            iconWidth: 83,
                            iconHeight: 67,
                            iconTop: 27,
                            onTap: () => context.go('/student/group'),
                          ),
                          AppActionTile(
                            title: t('See\nSchedule'),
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

                      AppSectionHeader(title: t('News')),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const HomeNews(homePath: '/student'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
