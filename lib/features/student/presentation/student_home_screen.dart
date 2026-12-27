import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_action_tile.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_feature_banner.dart';
import '../../../core/widgets/app_news_card.dart';
import '../../../core/widgets/app_section_header.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  int _currentIndex = 0;

  // Temporary feedback until the destination screens exist.
  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature is coming soon')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // TODO: Replace the placeholder with the Assignments and Profile screens
      body: _currentIndex != 0
          ? const Center(child: Text('Coming soon'))
          : SafeArea(
              child: SingleChildScrollView(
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
                            // TODO: Navigate to Enrollments / Classes
                            onAction: () => _showComingSoon('Enrollments'),
                          ),
                          // Figma: 16 px between the banner and the tiles.
                          const SizedBox(height: 16),

                          GridView(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisExtent: AppActionTile.heightOf(
                                    context,
                                  ),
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
                                onTap: () => _showComingSoon('Progress'),
                              ),
                              AppActionTile(
                                title: 'Your\nAttendance',
                                backgroundColor: AppColors.cardPurple,
                                assetPath: 'assets/images/tile_attendance.png',
                                iconWidth: 74,
                                iconHeight: 76,
                                iconTop: 19,
                                onTap: () => _showComingSoon('Attendance'),
                              ),
                              AppActionTile(
                                title: 'Your\nGroup',
                                backgroundColor: AppColors.cardBlue,
                                assetPath: 'assets/images/tile_group.png',
                                iconWidth: 83,
                                iconHeight: 67,
                                iconTop: 27,
                                onTap: () => _showComingSoon('Group'),
                              ),
                              AppActionTile(
                                title: 'See\nSchedule',
                                backgroundColor: AppColors.cardMint,
                                assetPath: 'assets/images/tile_schedule.png',
                                iconWidth: 79,
                                iconHeight: 80,
                                iconTop: 14,
                                onTap: () => _showComingSoon('Schedule'),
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
                    // Scrolls past the right edge of the screen, as in Figma.
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        spacing: 24,
                        children: [
                          // TODO: Replace the sample news with data from the API
                          AppNewsCard(
                            title: 'Get ready to join us online',
                            image: const AssetImage(
                              'assets/images/news_online.jpg',
                            ),
                            onTap: () => _showComingSoon('News'),
                          ),
                          AppNewsCard(
                            title: 'Welcome back, Ready to succeed!',
                            image: const AssetImage(
                              'assets/images/news_welcome.jpg',
                            ),
                            onTap: () => _showComingSoon('News'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          AppNavItem(
            icon: 'assets/icons/nav_home.png',
            selectedIcon: 'assets/icons/nav_home_filled.png',
            label: 'Home',
          ),
          AppNavItem(
            icon: 'assets/icons/nav_assignments.png',
            selectedIcon: 'assets/icons/nav_assignments_filled.png',
            label: 'Assignments',
          ),
          AppNavItem(
            icon: 'assets/icons/nav_profile.png',
            selectedIcon: 'assets/icons/nav_profile_filled.png',
            label: 'Profile',
          ),
        ],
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
