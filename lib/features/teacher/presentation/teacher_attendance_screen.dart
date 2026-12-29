import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/network/api_error.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_calendar_sheet.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_form_error.dart';
import '../../../core/widgets/app_message_page.dart';
import '../../../core/widgets/app_messenger.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../../../shared/models/group_attendance.dart';
import '../../../shared/models/teacher_group.dart';
import '../../../shared/widgets/attendance_totals.dart';
import '../../../shared/widgets/card_list_skeleton.dart';
import '../providers/teacher_attendance_provider.dart';
import '../providers/teacher_school_provider.dart';
import 'widgets/copy_attendance_dialog.dart';
import 'widgets/date_chip.dart';
import 'widgets/student_attendance_row.dart';

/// Marks who is absent on a day, and shows the days that were marked. From the
/// Figma section "Attendence".
class TeacherAttendanceScreen extends ConsumerWidget {
  final String groupId;

  const TeacherAttendanceScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(teacherGroupsProvider);
    final attendance = ref.watch(groupAttendanceProvider(groupId));
    return AppAsyncScreen<List<Object>>(
      // The groups have the names of the students.
      value: groups.hasValue ? attendance : groups,
      title: t('Student Attendance'),
      onBack: () => context.go('/teacher/attendance'),
      skeleton: CardListSkeleton(label: t('Loading attendance'), cardCount: 5),
      errorMessage: t('The attendance could not be loaded'),
      onRetry: () {
        ref.invalidate(teacherGroupsProvider);
        ref.invalidate(groupAttendanceProvider(groupId));
      },
      builder: (_) {
        for (final group in groups.requireValue) {
          if (group.id == groupId && group.students.isNotEmpty) {
            return _AttendanceView(
              group: group,
              markedDays: attendance.requireValue,
            );
          }
        }
        return AppMessagePage(
          message: AppStateMessage(
            imagePath: 'assets/images/state_no_absence.png',
            imageSize: const Size(205, 264),
            title: t('No student list'),
            message: t('There are no students in this group yet'),
          ),
        );
      },
    );
  }
}

class _AttendanceView extends ConsumerStatefulWidget {
  final TeacherGroup group;
  final List<GroupAttendance> markedDays;

  const _AttendanceView({required this.group, required this.markedDays});

  @override
  ConsumerState<_AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends ConsumerState<_AttendanceView> {
  DateTime _day = DateUtils.dateOnly(DateTime.now());

  /// The students that the teacher tapped.
  Set<String> _absentIds = {};

  /// Whether the teacher changes a day that was marked before.
  bool _isCorrecting = false;
  bool _isSaving = false;
  String? _error;

  GroupAttendance? get _marked {
    for (final marked in widget.markedDays) {
      if (DateUtils.isSameDay(marked.date, _day)) return marked;
    }
    return null;
  }

  Future<void> _chooseDay() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final day = await showCalendarSheet(
      context,
      selected: _day,
      firstDay: DateTime(today.year - 1),
      lastDay: today,
    );
    if (day == null || !mounted || day == _day) return;
    setState(() {
      _day = day;
      _absentIds = {};
      _isCorrecting = false;
      _error = null;
    });
  }

  void _toggle(String studentId) => setState(() {
    _error = null;
    if (!_absentIds.remove(studentId)) _absentIds.add(studentId);
  });

  Future<void> _confirm() async {
    final absentCount = _absentIds.length;
    final isConfirmed = await showConfirmDialog(
      context,
      title: t('Are you sure?'),
      message: switch (absentCount) {
        0 => t('If you tap yes, every student will be marked present.'),
        1 => t('If you tap yes, 1 student will be marked absent.'),
        _ => t('If you tap yes, {count} students will be marked absent.', {
          'count': absentCount,
        }),
      },
      confirmLabel: t('Yes'),
    );
    if (!isConfirmed || !mounted) return;

    setState(() {
      _isSaving = true;
      _error = null;
    });
    // What is on the screen can change after the first save.
    final day = _day;
    final absentIds = {..._absentIds};
    var others = const <TeacherGroup>[];
    try {
      final isLoaded = await ref.read(markAttendanceProvider)(
        widget.group,
        day,
        absentIds,
      );
      if (!mounted) return;
      if (isLoaded) {
        others = await ref.read(unmarkedSubjectsProvider)(widget.group, day);
        if (!mounted) return;
      }
      setState(() {
        // What was marked before is out of date when loading failed.
        if (isLoaded) {
          _isCorrecting = false;
        } else {
          _error = t('Saved, but the list could not be loaded again.');
        }
      });
    } on DioException catch (error) {
      if (!mounted) return;
      setState(
        () => _error = error.isConnectionProblem
            ? t("Can't connect. Check your internet and try again.")
            : t('Could not save the attendance. Try again.'),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
    if (others.isNotEmpty) await _copyTo(others, day, absentIds);
  }

  /// Offers the same attendance for the [others], and saves it for the chosen
  /// ones. One that fails does not stop the next one.
  Future<void> _copyTo(
    List<TeacherGroup> others,
    DateTime day,
    Set<String> absentIds,
  ) async {
    final chosen = await showCopyAttendanceDialog(
      context,
      marked: widget.group,
      others: others,
    );
    if (chosen.isEmpty || !mounted) return;

    setState(() => _isSaving = true);
    final mark = ref.read(markAttendanceProvider);
    final saved = <String>[];
    final failed = <String>[];
    for (final group in chosen) {
      try {
        await mark(group, day, absentIds);
        saved.add(group.subjectName);
      } on DioException {
        failed.add(group.subjectName);
      }
    }
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      if (failed.isNotEmpty) {
        _error = t('Not saved for {subjects}. Open that group to try again.', {
          'subjects': failed.join(', '),
        });
      }
    });
    if (saved.isNotEmpty) {
      ScaffoldMessenger.of(context).showMessage(
        t('Also saved for {subjects}', {'subjects': saved.join(', ')}),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final marked = _marked;
    final isMarking = marked == null || _isCorrecting;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverToBoxAdapter(
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      DateChip(day: _day, onTap: _isSaving ? null : _chooseDay),
                      if (isMarking)
                        Text(
                          t('Tap who is absent'),
                          style: AppTypography.listBody,
                        ),
                    ],
                  ),
                ),
              ),
              SliverList.list(
                children: isMarking
                    ? [
                        for (final student in widget.group.students)
                          StudentAttendanceRow(
                            name: student.fullName,
                            photoId: student.photoId,
                            detail: widget.group.subjectName,
                            isAbsent: _absentIds.contains(student.id),
                            onTap: _isSaving ? null : () => _toggle(student.id),
                          ),
                      ]
                    : [
                        for (final record in marked.records)
                          StudentAttendanceRow.marked(
                            name: record.studentName,
                            photoId: record.studentPhotoId,
                            detail: widget.group.subjectName,
                            isAbsent: record.isAbsent,
                          ),
                      ],
              ),
              // Just above the button when the list is short, as in Figma.
              if (!isMarking)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: AttendanceTotals(
                        total: marked.records.length,
                        absent: marked.absentIds.length,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppFormError(_error),
              const SizedBox(height: 12),
              if (isMarking)
                AppWideButton(
                  label: t('Confirm'),
                  isLoading: _isSaving,
                  onPressed: _confirm,
                )
              else
                AppWideButton(
                  label: t('Change attendance'),
                  onPressed: () => setState(() {
                    _absentIds = marked.absentIds;
                    _isCorrecting = true;
                  }),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
