import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_language.dart';
import '../../core/widgets/app_async_screen.dart';
import '../../core/widgets/app_filter_chips.dart';
import '../../core/widgets/app_state_message.dart';
import '../models/assignment_model.dart';
import '../widgets/grade_card.dart';
import '../widgets/green_header_page.dart';
import '../widgets/progress_header.dart';
import '../widgets/progress_skeleton.dart';

/// The progress of a student, from the Figma section "Progress": the graded assignments.
class ProgressScreen extends ConsumerWidget {
  final FutureProvider<List<StudentAssignment>> provider;
  final String title;
  final String errorMessage;
  final String emptyMessage;
  final VoidCallback onBack;

  /// The name of the student, when somebody else looks.
  final String? studentName;

  const ProgressScreen({
    super.key,
    required this.provider,
    required this.title,
    required this.errorMessage,
    required this.emptyMessage,
    required this.onBack,
    this.studentName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(provider).whenData(_graded),
      title: title,
      onBack: onBack,
      skeleton: const ProgressSkeleton(),
      errorMessage: errorMessage,
      onRetry: () => ref.invalidate(provider),
      hasHeader: (_) => false,
      builder: (graded) => _Grades(
        graded: graded,
        emptyMessage: emptyMessage,
        onRefresh: () => ref.refresh(provider.future),
        header: ProgressHeader(
          title: title,
          onBack: onBack,
          average: _average(graded),
          studentName: studentName,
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

class _Grades extends StatefulWidget {
  final List<StudentAssignment> graded;
  final String emptyMessage;
  final Future<void> Function() onRefresh;
  final Widget header;

  const _Grades({
    required this.graded,
    required this.emptyMessage,
    required this.onRefresh,
    required this.header,
  });

  @override
  State<_Grades> createState() => _GradesState();
}

class _GradesState extends State<_Grades> {
  String? _subject;

  @override
  Widget build(BuildContext context) {
    final graded = widget.graded;
    final subjects = {for (final item in graded) item.subjectName};
    // Ignore a filter whose subject disappeared after a refresh.
    final subject = subjects.contains(_subject) ? _subject : null;

    return GreenHeaderPage(
      onRefresh: widget.onRefresh,
      children: [
        widget.header,
        if (graded.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 108),
            child: AppStateMessage(
              imagePath: 'assets/images/state_no_grades.png',
              imageSize: const Size(159, 188),
              title: t('There is no grades yet!'),
              message: widget.emptyMessage,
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
