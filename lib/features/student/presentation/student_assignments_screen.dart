import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/models/assignment_model.dart';
import '../providers/student_assignments_provider.dart';

class StudentAssignmentsScreen extends ConsumerWidget {
  const StudentAssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignments = ref.watch(studentAssignmentsProvider);
    final pending = assignments
        .where((a) => a.status == AssignmentStatus.pending)
        .toList();
    final past = assignments
        .where((a) => a.status != AssignmentStatus.pending)
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Assignments'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Past & Graded'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _AssignmentList(
              items: pending,
              emptyMessage: 'No pending assignments.',
            ),
            _AssignmentList(
              items: past,
              emptyMessage: 'No submitted or graded assignments yet.',
            ),
          ],
        ),
      ),
    );
  }
}

class _AssignmentList extends StatelessWidget {
  final List<StudentAssignment> items;
  final String emptyMessage;

  const _AssignmentList({required this.items, required this.emptyMessage});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(child: Text(emptyMessage));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        return _AssignmentCard(assignment: item);
      },
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  final StudentAssignment assignment;

  const _AssignmentCard({required this.assignment});

  @override
  Widget build(BuildContext context) {
    final due =
        '${assignment.dueDate.year}-${assignment.dueDate.month.toString().padLeft(2, '0')}-${assignment.dueDate.day.toString().padLeft(2, '0')}';

    final radius = BorderRadius.circular(AppSpacing.radiusLg);

    // Material holds the background so the tap ripple is visible on top.
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: () => context.push(
          '/student/assignments/${assignment.id}',
          extra: assignment,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '${assignment.subjectName} • ${assignment.className}',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(
                    status: assignment.status,
                    grade: assignment.grade,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                assignment.title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text('Due: $due', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final AssignmentStatus status;
  final double? grade;

  const _StatusBadge({required this.status, this.grade});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      AssignmentStatus.pending => ('Pending', AppColors.statusPending),
      AssignmentStatus.submitted => ('Submitted', AppColors.statusSubmitted),
      AssignmentStatus.graded => (
        '${grade?.toStringAsFixed(0) ?? '-'}/20',
        AppColors.statusGraded,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
