import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_calendar_sheet.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../shared/models/homework_draft.dart';
import '../../../../shared/models/teacher_group.dart';
import '../../../../shared/providers/homework_draft_provider.dart';
import '../../../../shared/widgets/written_text_card.dart';
import '../../providers/teacher_assignments_provider.dart';
import '../../providers/teacher_school_provider.dart';
import 'group_sheet.dart';

/// The form of the draft with this id.
String assignmentFormPath(String draftId) => draftId == newAssignmentId
    ? '/teacher/assignments/new'
    : '/teacher/assignments/$draftId/edit';

/// Says what is still missing. Null when the assignment can be sent.
String? findAssignmentProblem(HomeworkDraft draft) {
  if (draft.groupId == null) return t('Select a group first.');
  if (draft.dueDate == null) return t('Select a date first.');
  if (draft.answer.title.trim().isEmpty) return t('Write a title first.');
  return null;
}

/// Group, date, title and instructions of an assignment.
class AssignmentFields extends ConsumerWidget {
  final String draftId;

  const AssignmentFields({super.key, required this.draftId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(homeworkDraftProvider(draftId));
    final notifier = ref.read(homeworkDraftProvider(draftId).notifier);
    final groups = ref.watch(teacherGroupsProvider).value ?? const [];
    final dueDate = draft.dueDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSelectField(
          label: t('Select a group'),
          hint: t('Group'),
          value: _nameOf(groups, draft.groupId),
          // An assignment stays with its group.
          onTap: draftId == newAssignmentId
              ? () async {
                  final group = await showAppSheet<TeacherGroup>(
                    context,
                    const GroupSheet(),
                  );
                  if (group != null) notifier.setGroup(group.id);
                }
              : null,
        ),
        const SizedBox(height: 24),
        AppSelectField(
          label: t('Select a date'),
          hint: t('Date'),
          value: dueDate == null ? null : formatDate(dueDate),
          onTap: () async {
            final day = await _askDueDate(context, dueDate);
            if (day != null) notifier.setDueDate(day);
          },
        ),
        const SizedBox(height: 24),
        Text(
          t('Select a title and instructions'),
          style: AppTypography.listBody,
        ),
        const SizedBox(height: 8),
        WrittenTextCard(
          draftId: draftId,
          hint: t('Instructions'),
          editorPath: '${assignmentFormPath(draftId)}/write',
        ),
      ],
    );
  }

  static String? _nameOf(List<TeacherGroup> groups, String? id) {
    for (final group in groups) {
      if (group.id == id) return group.name;
    }
    return null;
  }

  /// From today on. A date that is over already can stay.
  static Future<DateTime?> _askDueDate(
    BuildContext context,
    DateTime? selected,
  ) {
    final today = DateUtils.dateOnly(DateTime.now());
    final isOver = selected != null && selected.isBefore(today);
    return showCalendarSheet(
      context,
      selected: selected ?? today,
      firstDay: isOver ? selected : today,
      lastDay: DateTime(today.year + 1, today.month, today.day),
    );
  }
}
