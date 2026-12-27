import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_screen_header.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../shared/models/assignment_model.dart';
import '../providers/student_assignments_provider.dart';
import 'widgets/assignment_card.dart';
import 'widgets/assignment_filters.dart';
import 'widgets/assignments_load_error.dart';
import 'widgets/assignments_skeleton.dart';

/// My Assignments, from the Figma section "Assignment" (node 1-20529).
class StudentAssignmentsScreen extends ConsumerWidget {
  const StudentAssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignments = ref.watch(studentAssignmentsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: switch (assignments) {
          AsyncValue(value: final items?) => _AssignmentsView(items: items),
          AsyncValue(isLoading: true) => const AssignmentsSkeleton(),
          _ => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Header(),
              Expanded(
                child: AssignmentsLoadError(
                  error: assignments.error,
                  onRetry: () => ref.invalidate(studentAssignmentsProvider),
                ),
              ),
            ],
          ),
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return AppScreenHeader(
      title: 'My Assignments',
      // This is a bottom tab, so "back" returns to the Home tab.
      onBack: () => context.go('/student'),
    );
  }
}

class _AssignmentsView extends ConsumerStatefulWidget {
  final List<StudentAssignment> items;

  const _AssignmentsView({required this.items});

  @override
  ConsumerState<_AssignmentsView> createState() => _AssignmentsViewState();
}

class _AssignmentsViewState extends ConsumerState<_AssignmentsView> {
  bool _showSubmitted = false;
  late String? _subject = _mostUrgentSubject();

  /// The design opens with one subject selected: the one due first that can
  /// still be sent.
  String? _mostUrgentSubject() {
    StudentAssignment? first;
    for (final item in widget.items) {
      if (item.canSubmit &&
          (first == null || item.dueDate.isBefore(first.dueDate))) {
        first = item;
      }
    }
    return first?.subjectName;
  }

  Future<void> _refresh() async {
    try {
      ref.invalidate(studentAssignmentsProvider);
      await ref.read(studentAssignmentsProvider.future);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not refresh. Try again.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final subjects = {for (final item in widget.items) item.subjectName};
    // Ignore a filter whose subject disappeared after a refresh.
    final subject = subjects.contains(_subject) ? _subject : null;
    final visible = [
      for (final item in widget.items)
        if ((item.status != AssignmentStatus.pending) == _showSubmitted &&
            (subject == null || item.subjectName == subject))
          item,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Header(),
        AssignmentStatusSwitch(
          showSubmitted: _showSubmitted,
          onChanged: (value) => setState(() => _showSubmitted = value),
        ),
        if (subjects.isNotEmpty)
          SubjectFilter(
            subjects: subjects.toList(),
            selected: subject,
            onChanged: (value) => setState(() => _subject = value),
          ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primaryGreen,
            onRefresh: _refresh,
            child: visible.isEmpty
                ? const SingleChildScrollView(
                    physics: AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(top: 96, bottom: 24),
                    child: AppStateMessage(
                      imagePath: 'assets/images/state_no_homework.png',
                      imageSize: Size(267.47, 212.86),
                      title: 'No recent homeworks',
                      message: 'There is no homeworks at this moment',
                    ),
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 24),
                    itemBuilder: (context, index) => AssignmentCard(
                      assignment: visible[index],
                      onTap: () => context.push(
                        '/student/assignments/${visible[index].id}',
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
