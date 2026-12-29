import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_language.dart';
import '../../core/widgets/app_filter_chips.dart';
import '../../core/widgets/app_refresh_indicator.dart';
import '../../core/widgets/app_screen_header.dart';
import '../../core/widgets/app_segmented_switch.dart';
import '../../core/widgets/app_state_message.dart';
import '../models/assignment_model.dart';
import '../widgets/assignment_card.dart';
import '../widgets/assignments_load_error.dart';
import '../widgets/assignments_skeleton.dart';

/// The assignments of a student, from the Figma section "Assignment" (node
/// 1-20529).
class AssignmentsScreen extends ConsumerWidget {
  final FutureProvider<List<StudentAssignment>> provider;
  final String title;
  final String errorMessage;

  /// Home is here, and an assignment below its "assignments" path.
  final String homePath;

  /// Whether somebody other than the student looks: badges say how far each
  /// homework is, and no subject is selected at first.
  final bool isForParent;

  const AssignmentsScreen({
    super.key,
    required this.provider,
    required this.title,
    required this.errorMessage,
    required this.homePath,
    this.isForParent = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignments = ref.watch(provider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: switch (assignments) {
          AsyncValue(value: final items?) => _AssignmentsView(
            items: items,
            screen: this,
          ),
          AsyncValue(isLoading: true) => const AssignmentsSkeleton(),
          _ => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(screen: this),
              Expanded(
                child: AssignmentsLoadError(
                  error: assignments.error,
                  message: errorMessage,
                  onRetry: () => ref.invalidate(provider),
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
  final AssignmentsScreen screen;

  const _Header({required this.screen});

  @override
  Widget build(BuildContext context) {
    return AppScreenHeader(
      title: screen.title,
      // This is a bottom tab, so "back" returns to the Home tab.
      onBack: () => context.go(screen.homePath),
    );
  }
}

class _AssignmentsView extends ConsumerStatefulWidget {
  final List<StudentAssignment> items;
  final AssignmentsScreen screen;

  const _AssignmentsView({required this.items, required this.screen});

  @override
  ConsumerState<_AssignmentsView> createState() => _AssignmentsViewState();
}

class _AssignmentsViewState extends ConsumerState<_AssignmentsView> {
  bool _showSubmitted = false;
  late String? _subject = widget.screen.isForParent
      ? null
      : _mostUrgentSubject();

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

  @override
  Widget build(BuildContext context) {
    final screen = widget.screen;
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
        _Header(screen: screen),
        AppSegmentedSwitch(
          firstLabel: t('Pending'),
          secondLabel: t('Submitted'),
          isSecond: _showSubmitted,
          onChanged: (value) => setState(() => _showSubmitted = value),
        ),
        if (subjects.isNotEmpty)
          AppFilterChips(
            options: subjects.toList(),
            selected: subject,
            onChanged: (value) => setState(() => _subject = value),
          ),
        Expanded(
          child: AppRefreshIndicator(
            onRefresh: () => ref.refresh(screen.provider.future),
            child: visible.isEmpty
                ? SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 96, bottom: 24),
                    child: AppStateMessage(
                      imagePath: 'assets/images/state_no_homework.png',
                      imageSize: const Size(267.47, 212.86),
                      title: t('No recent homeworks'),
                      message: t('There is no homeworks at this moment'),
                    ),
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 24),
                    itemBuilder: (context, index) => AssignmentCard(
                      assignment: visible[index],
                      showsStatus: screen.isForParent,
                      onTap: () => context.push(
                        '${screen.homePath}/assignments/${visible[index].id}',
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
