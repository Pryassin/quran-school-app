import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../shared/widgets/card_list_skeleton.dart';
import '../../../shared/widgets/photo_card.dart';
import '../../../shared/widgets/school_images.dart';
import '../providers/teacher_school_provider.dart';
import 'widgets/no_groups_page.dart';

/// First step of the homework and the attendance: choosing a group. From the
/// Figma sections "HW groups" and "Attendence".
class TeacherGroupListScreen extends ConsumerWidget {
  /// The page of a group is below this path.
  final String path;

  /// Whether a group shows how many homeworks wait for a grade.
  final bool showsPending;

  const TeacherGroupListScreen({
    super.key,
    required this.path,
    this.showsPending = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(teacherGroupsProvider),
      title: t('My Groups'),
      onBack: () => context.go('/teacher'),
      skeleton: CardListSkeleton(label: t('Loading groups'), cardCount: 4),
      errorMessage: t('Your groups could not be loaded'),
      onRetry: () => ref.invalidate(teacherGroupsProvider),
      builder: (groups) => AppRefreshIndicator(
        onRefresh: () => ref.refresh(teacherGroupsProvider.future),
        child: groups.isEmpty
            ? const NoGroupsPage()
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: groups.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (_, index) => PhotoCard(
                  photo: const GroupPhoto(size: 52),
                  title: groups[index].className,
                  detail: groups[index].subjectName,
                  badge: showsPending && groups[index].homeworkToGrade > 0
                      ? AppBadge(
                          label: t('{count} pending', {
                            'count': groups[index].homeworkToGrade,
                          }),
                          color: AppColors.pendingBg,
                        )
                      : null,
                  onTap: () => context.go('$path/${groups[index].id}'),
                ),
              ),
      ),
    );
  }
}
