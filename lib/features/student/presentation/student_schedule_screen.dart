import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../shared/models/lesson.dart';
import '../providers/student_school_provider.dart';
import 'widgets/day_lessons_card.dart';
import 'widgets/schedule_day_picker.dart';
import 'widgets/schedule_skeleton.dart';

/// My Schedule, from the Figma section "Student Schedule". The lessons are the
/// same every week.
class StudentScheduleScreen extends ConsumerWidget {
  const StudentScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(studentLessonsProvider),
      title: 'My Schedule',
      onBack: () => context.go('/student'),
      skeleton: const ScheduleSkeleton(),
      errorMessage: 'Your schedule could not be loaded',
      onRetry: () => ref.invalidate(studentLessonsProvider),
      builder: (lessons) => _Schedule(lessons: lessons),
    );
  }
}

class _Schedule extends ConsumerStatefulWidget {
  final List<Lesson> lessons;

  const _Schedule({required this.lessons});

  @override
  ConsumerState<_Schedule> createState() => _ScheduleState();
}

class _ScheduleState extends ConsumerState<_Schedule> {
  DateTime _day = DateUtils.dateOnly(DateTime.now());

  /// Opens the current month on today, and any other month on its first day.
  void _changeMonth(int offset) {
    final today = DateUtils.dateOnly(DateTime.now());
    final month = DateTime(_day.year, _day.month + offset);
    setState(() => _day = DateUtils.isSameMonth(month, today) ? today : month);
  }

  @override
  Widget build(BuildContext context) {
    final byGroup = <String, List<Lesson>>{
      for (final lesson in widget.lessons) lesson.className: [],
    };
    for (final lesson in widget.lessons) {
      if (lesson.weekday == _day.weekday) {
        byGroup[lesson.className]!.add(lesson);
      }
    }
    // Several groups: only those with lessons that day.
    final shown = [
      for (final MapEntry(key: name, value: lessons) in byGroup.entries)
        if (lessons.isNotEmpty || byGroup.length == 1)
          DayLessonsCard(groupName: name, lessons: lessons),
    ];

    return Column(
      children: [
        ScheduleDayPicker(
          day: _day,
          onDayChanged: (day) => setState(() => _day = day),
          onMonthChanged: _changeMonth,
        ),
        Expanded(
          child: AppRefreshIndicator(
            onRefresh: () => ref.refresh(studentLessonsProvider.future),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              children: [
                if (shown.isEmpty)
                  const DayLessonsCard(lessons: [])
                else
                  for (final (index, card) in shown.indexed)
                    Padding(
                      padding: EdgeInsets.only(top: index == 0 ? 0 : 16),
                      child: card,
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
