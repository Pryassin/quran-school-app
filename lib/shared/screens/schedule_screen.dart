import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_language.dart';
import '../../core/widgets/app_async_screen.dart';
import '../../core/widgets/app_refresh_indicator.dart';
import '../models/lesson.dart';
import '../providers/lessons_provider.dart';
import '../widgets/schedule_day_picker.dart';
import '../widgets/schedule_skeleton.dart';

/// My Schedule, from the Figma sections "Student Schedule" and "Teacher
/// Schedule". The lessons are the same every week.
class ScheduleScreen extends ConsumerWidget {
  final VoidCallback onBack;

  /// Builds the cards of one day from the lessons of the whole week.
  final List<Widget> Function(List<Lesson> lessons, int weekday) cardsBuilder;

  const ScheduleScreen({
    super.key,
    required this.onBack,
    required this.cardsBuilder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(lessonsProvider),
      title: t('My Schedule'),
      onBack: onBack,
      skeleton: const ScheduleSkeleton(),
      errorMessage: t('Your schedule could not be loaded'),
      onRetry: () => ref.invalidate(lessonsProvider),
      builder: (lessons) => _Schedule(
        cardsBuilder: (weekday) => cardsBuilder(lessons, weekday),
        onRefresh: () => ref.refresh(lessonsProvider.future),
      ),
    );
  }
}

class _Schedule extends StatefulWidget {
  final List<Widget> Function(int weekday) cardsBuilder;
  final Future<void> Function() onRefresh;

  const _Schedule({required this.cardsBuilder, required this.onRefresh});

  @override
  State<_Schedule> createState() => _ScheduleState();
}

class _ScheduleState extends State<_Schedule> {
  DateTime _day = DateUtils.dateOnly(DateTime.now());

  /// Opens the current month on today, and any other month on its first day.
  void _changeMonth(int offset) {
    final today = DateUtils.dateOnly(DateTime.now());
    final month = DateTime(_day.year, _day.month + offset);
    setState(() => _day = DateUtils.isSameMonth(month, today) ? today : month);
  }

  @override
  Widget build(BuildContext context) {
    final cards = widget.cardsBuilder(_day.weekday);
    return Column(
      children: [
        ScheduleDayPicker(
          day: _day,
          onDayChanged: (day) => setState(() => _day = day),
          onMonthChanged: _changeMonth,
        ),
        Expanded(
          child: AppRefreshIndicator(
            onRefresh: widget.onRefresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              itemCount: cards.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (_, index) => cards[index],
            ),
          ),
        ),
      ],
    );
  }
}
