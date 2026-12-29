import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/screens/homework_preview_screen.dart';
import '../providers/student_assignments_provider.dart';
import 'widgets/homework_answer_field.dart';
import 'widgets/pending_assignment_view.dart';

/// Last check before a student sends homework.
class StudentHomeworkPreviewScreen extends ConsumerWidget {
  final String assignmentId;

  const StudentHomeworkPreviewScreen({super.key, required this.assignmentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) => HomeworkPreviewScreen(
    draftId: assignmentId,
    fields: HomeworkAnswerField(assignmentId: assignmentId),
    findProblem: findHomeworkProblem,
    onSubmit: () => ref.read(submitHomeworkProvider)(assignmentId),
    onSent: () => context.go('/student/homework-submitted'),
    layout: (header, content) => PendingAssignmentView(
      assignmentId: assignmentId,
      header: header,
      child: content,
    ),
  );
}
