import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_async_screen.dart';
import '../../../../core/widgets/app_message_page.dart';
import '../../../../core/widgets/app_state_message.dart';
import '../../../../core/widgets/skeleton_bone.dart';
import '../../../../shared/models/student_homework.dart';
import '../../providers/teacher_homework_provider.dart';

/// An "Evaluation" page of one homework of a group, with its loading and error
/// states.
class GroupHomeworkView extends ConsumerWidget {
  final String groupId;
  final String homeworkId;
  final VoidCallback onBack;
  final Widget Function(StudentHomework homework) builder;

  const GroupHomeworkView({
    super.key,
    required this.groupId,
    required this.homeworkId,
    required this.onBack,
    required this.builder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = groupHomeworkProvider(groupId);
    return AppAsyncScreen(
      value: ref.watch(provider),
      title: 'Evaluation',
      onBack: onBack,
      skeleton: const SkeletonPage(
        label: 'Loading the homework',
        children: [
          SkeletonHeader(),
          SizedBox(height: 24),
          SkeletonBone(width: double.infinity, height: 420, radius: 12),
          SizedBox(height: 80),
          SkeletonBone(width: double.infinity, height: 40, radius: 12),
        ],
      ),
      errorMessage: 'The homework could not be loaded',
      onRetry: () => ref.invalidate(provider),
      builder: (items) {
        for (final item in items) {
          if (item.id == homeworkId) return builder(item);
        }
        return const AppMessagePage(
          message: AppStateMessage(
            imagePath: 'assets/images/state_no_homework.png',
            imageSize: Size(267.47, 212.86),
            title: 'Homework not found',
            message: 'It may have been removed',
          ),
        );
      },
    );
  }
}
