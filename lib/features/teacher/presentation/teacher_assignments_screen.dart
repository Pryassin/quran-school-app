import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_message_page.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../shared/widgets/card_list_skeleton.dart';
import '../../../shared/widgets/photo_card.dart';
import '../../../shared/widgets/school_images.dart';
import '../providers/teacher_assignments_provider.dart';

/// Homework that the teacher gave, from the Figma section "Assignment".
class TeacherAssignmentsScreen extends ConsumerWidget {
  const TeacherAssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(teacherAssignmentsProvider),
      title: t('Recent Homeworks'),
      onBack: () => context.go('/teacher'),
      skeleton: CardListSkeleton(label: t('Loading homeworks'), cardCount: 4),
      errorMessage: t('The homeworks could not be loaded'),
      onRetry: () => ref.invalidate(teacherAssignmentsProvider),
      builder: (assignments) => Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.go('/teacher/assignments/new'),
          backgroundColor: AppColors.greenFill,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: Text(t('New'), style: AppTypography.wideButtonLabel),
        ),
        body: AppRefreshIndicator(
          onRefresh: () => ref.refresh(teacherAssignmentsProvider.future),
          child: assignments.isEmpty
              ? AppMessagePage(
                  message: AppStateMessage(
                    imagePath: 'assets/images/state_no_homework.png',
                    imageSize: const Size(267.47, 212.86),
                    title: t('No recent homeworks'),
                    message: t('Tap New to give homework to a group'),
                  ),
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  // The last card can be scrolled above the button.
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  itemCount: assignments.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (_, index) {
                    final assignment = assignments[index];
                    return PhotoCard(
                      photo: const GroupPhoto(size: 52),
                      title: assignment.className,
                      detail: assignment.title,
                      // Large text wraps instead of hiding the title.
                      trailing: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 96),
                        child: Text(
                          formatDate(assignment.dueDate),
                          style: AppTypography.caption,
                        ),
                      ),
                      onTap: () =>
                          context.go('/teacher/assignments/${assignment.id}'),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
