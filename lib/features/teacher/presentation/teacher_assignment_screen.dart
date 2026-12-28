import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/network/api_error.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_message_page.dart';
import '../../../core/widgets/app_messenger.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../../../core/widgets/skeleton_bone.dart';
import '../../../shared/models/homework_draft.dart';
import '../../../shared/models/teacher_assignment.dart';
import '../../../shared/providers/homework_draft_provider.dart';
import '../../../shared/widgets/homework_content.dart';
import '../../../shared/widgets/homework_header.dart';
import '../providers/teacher_assignments_provider.dart';

/// Homework as the teacher gave it, from the Figma frame "HW Preview".
class TeacherAssignmentScreen extends ConsumerWidget {
  final String assignmentId;

  /// Whether the teacher can change and delete it here. Not in Figma.
  final bool canEdit;

  const TeacherAssignmentScreen({
    super.key,
    required this.assignmentId,
    this.canEdit = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(teacherAssignmentsProvider),
      title: t('Assignment Preview'),
      onBack: () => context.pop(),
      skeleton: SkeletonPage(
        label: t('Loading the assignment'),
        children: const [
          SkeletonHeader(),
          SizedBox(height: 24),
          SkeletonBone(width: double.infinity, height: 420, radius: 12),
        ],
      ),
      errorMessage: t('The assignment could not be loaded'),
      onRetry: () => ref.invalidate(teacherAssignmentsProvider),
      builder: (assignments) {
        for (final assignment in assignments) {
          if (assignment.id != assignmentId) continue;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              _AssignmentCard(assignment: assignment),
              if (canEdit) ...[
                const SizedBox(height: 24),
                _AssignmentActions(assignment: assignment),
              ],
            ],
          );
        }
        return AppMessagePage(
          message: AppStateMessage(
            imagePath: 'assets/images/state_no_homework.png',
            imageSize: const Size(267.47, 212.86),
            title: t('Assignment not found'),
            message: t('It may have been removed'),
          ),
        );
      },
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  final TeacherAssignment assignment;

  const _AssignmentCard({required this.assignment});

  @override
  Widget build(BuildContext context) {
    final instructions = assignment.instructions;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          HomeworkHeader(
            name: '${assignment.className} - ${assignment.subjectName}',
            photoId: null,
            title: assignment.title,
            date: formatLongDate(assignment.dueDate),
          ),
          HomeworkContent(
            title: t('Instructions:'),
            // The title is in the header already.
            answer: WrittenAnswer(
              text: instructions.text,
              styles: instructions.styles,
              align: instructions.align,
            ),
            files: assignment.files,
          ),
        ],
      ),
    );
  }
}

class _AssignmentActions extends ConsumerStatefulWidget {
  final TeacherAssignment assignment;

  const _AssignmentActions({required this.assignment});

  @override
  ConsumerState<_AssignmentActions> createState() => _AssignmentActionsState();
}

class _AssignmentActionsState extends ConsumerState<_AssignmentActions> {
  bool _isDeleting = false;

  void _edit() {
    final assignment = widget.assignment;
    ref
        .read(homeworkDraftProvider(assignment.id).notifier)
        .start(assignment.toDraft());
    context.go('/teacher/assignments/${assignment.id}/edit');
  }

  Future<void> _delete() async {
    final messenger = ScaffoldMessenger.of(context);
    final isConfirmed = await showConfirmDialog(
      context,
      title: t('Delete this homework?'),
      message: t(
        'Your students will no longer see it, and what they sent for it is '
        'deleted too.',
      ),
      confirmLabel: t('Delete'),
      isDestructive: true,
    );
    if (!isConfirmed || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      await ref.read(deleteAssignmentProvider)(widget.assignment.id);
      messenger.showMessage(t('Homework deleted'));
      if (mounted) context.go('/teacher/assignments');
    } on DioException catch (error) {
      if (mounted) setState(() => _isDeleting = false);
      messenger.showMessage(
        error.isConnectionProblem
            ? t("Can't connect. Check your internet and try again.")
            : t('Could not delete this homework. Try again.'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8,
      children: [
        AppWideButton(label: t('Edit'), onPressed: _isDeleting ? null : _edit),
        AppWideButton(
          label: t('Delete'),
          color: AppColors.errorFill,
          isLoading: _isDeleting,
          onPressed: _delete,
        ),
      ],
    );
  }
}
