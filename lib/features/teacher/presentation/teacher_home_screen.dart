import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_brand_header.dart';
import '../../../core/widgets/app_feature_banner.dart';
import '../../../core/widgets/app_inline_note.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/skeleton_bone.dart';
import '../providers/teacher_school_provider.dart';
import 'widgets/home_menu_card.dart';

/// Home tab of the teacher, from the Figma section "Home screen".
class TeacherHomeScreen extends ConsumerWidget {
  const TeacherHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AppRefreshIndicator(
          onRefresh: () => ref.refresh(teacherGroupsProvider.future),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppBrandHeader(),
                const SizedBox(height: 24),
                const _HomeworkBanner(),
                for (final (title, page, color, image) in [
                  (
                    t('Your\nHomeworks'),
                    'homework',
                    AppColors.menuCoral,
                    'tile_progress',
                  ),
                  (
                    t('Your\nAttendance'),
                    'attendance',
                    AppColors.menuPurple,
                    'tile_attendance',
                  ),
                  (
                    t('Your\nGroups'),
                    'groups',
                    AppColors.menuBlue,
                    'tile_group',
                  ),
                  (
                    t('Your\nSchedule'),
                    'schedule',
                    AppColors.menuMint,
                    'tile_schedule',
                  ),
                ])
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: HomeMenuCard(
                      title: title,
                      color: color,
                      imagePath: 'assets/images/$image.png',
                      onTap: () => context.go('/teacher/$page'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Says how many homeworks wait for a grade.
class _HomeworkBanner extends ConsumerWidget {
  const _HomeworkBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(teacherGroupsProvider);
    if (!groups.hasValue) {
      return groups.isLoading
          ? const SkeletonBone(width: double.infinity, height: 164, radius: 22)
          : AppInlineNote(
              t('Your homeworks could not be loaded'),
              onRetry: () => ref.invalidate(teacherGroupsProvider),
            );
    }
    final count = groups.requireValue.fold(
      0,
      (sum, group) => sum + group.homeworkToGrade,
    );
    return AppFeatureBanner(
      label: t('For you'),
      title: switch (count) {
        0 => t('No new *Homeworks*'),
        1 => t('1 new *Homework*'),
        _ => t('{count} new *Homeworks*', {'count': count}),
      },
      subtitle: switch (count) {
        0 => t('You have no homework to grade at this moment'),
        1 => t('You have 1 homework waiting for you'),
        _ => t('You have {count} homeworks waiting for you', {'count': count}),
      },
      imagePath: 'assets/images/banner_enrollments.jpg',
      actionLabel: t('Check Now'),
      onAction: () => context.go('/teacher/homework'),
    );
  }
}
