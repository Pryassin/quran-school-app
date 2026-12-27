import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../shared/models/assignment_model.dart';
import '../providers/student_assignments_provider.dart';
import '../../../core/widgets/app_filter_chips.dart';
import 'widgets/grade_card.dart';
import '../../../shared/widgets/green_header_page.dart';
import 'widgets/progress_header.dart';
import 'widgets/progress_skeleton.dart';

/// My progress, from the Figma section "Progress": the graded assignments.
class StudentProgressScreen extends ConsumerWidget {
  static const _title = 'My progress';

  const StudentProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void goBack() => context.go('/student');

    return AppAsyncScreen(
      value: ref.watch(studentAssignmentsProvider).whenData(_graded),
      title: _title,
      onBack: goBack,
      skeleton: const ProgressSkeleton(),
      errorMessage: 'Your progress could not be loaded',
      onRetry: () => ref.invalidate(studentAssignmentsProvider),
      hasHeader: (_) => false,
      builder: (graded) => _Grades(
        graded: graded,
        header: ProgressHeader(
          title: _title,
          onBack: goBack,
          average: _average(graded),
        ),
      ),
    );
  }

  static List<StudentAssignment> _graded(List<StudentAssignment> items) => [
    for (final item in items)
      if (item.status == AssignmentStatus.graded) item,
  ];

  /// Null without grades.
  static double? _average(List<StudentAssignment> graded) {
    if (graded.isEmpty) return null;
    final total = graded.fold(0.0, (sum, item) => sum + item.grade!);
    return total / graded.length;
  }
}

class _Grades extends ConsumerStatefulWidget {
  final List<StudentAssignment> graded;
  final Widget header;

  const _Grades({required this.graded, required this.header});

  @override
  ConsumerState<_Grades> createState() => _GradesState();
}

class _GradesState extends ConsumerState<_Grades> {
  String? _subject;

  @override
  Widget build(BuildContext context) {
    final graded = widget.graded;
    final subjects = {for (final item in graded) item.subjectName};
    // Ignore a filter whose subject disappeared after a refresh.
    final subject = subjects.contains(_subject) ? _subject : null;

    return GreenHeaderPage(
      onRefresh: () => ref.refresh(studentAssignmentsProvider.future),
      children: [
        widget.header,
        if (graded.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 108),
            child: AppStateMessage(
              imagePath: 'assets/images/state_no_grades.png',
              imageSize: Size(159, 188),
              title: 'There is no grades yet!',
              message: "you still didn't receive any grades from your teacher",
            ),
          )
        else ...[
          AppFilterChips(
            options: subjects.toList(),
            selected: subject,
            onChanged: (value) => setState(() => _subject = value),
          ),
          for (final item in graded)
            if (subject == null || item.subjectName == subject)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: GradeCard(assignment: item),
              ),
        ],
      ],
    );
  }
}
