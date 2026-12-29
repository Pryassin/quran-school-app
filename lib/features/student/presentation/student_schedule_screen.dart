import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/models/lesson.dart';
import '../../../shared/screens/schedule_screen.dart';
import '../../../shared/widgets/day_lessons_card.dart';
import '../../../shared/widgets/school_images.dart';

/// The student's lessons, with a card for each of their groups.
class StudentScheduleScreen extends StatelessWidget {
  const StudentScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) => ScheduleScreen(
    onBack: () => context.go('/student'),
    cardsBuilder: _cardsOf,
  );

  static List<Widget> _cardsOf(List<Lesson> lessons, int weekday) {
    final byGroup = <String, List<Lesson>>{
      for (final lesson in lessons) lesson.className: [],
    };
    for (final lesson in lessons) {
      if (lesson.weekday == weekday) byGroup[lesson.className]!.add(lesson);
    }
    // Several groups: only those with lessons that day.
    final cards = [
      for (final MapEntry(key: name, value: lessons) in byGroup.entries)
        if (lessons.isNotEmpty || byGroup.length == 1)
          DayLessonsCard(
            title: name,
            photo: const GroupPhoto(),
            lessons: lessons,
          ),
    ];
    return cards.isEmpty ? const [DayLessonsCard(lessons: [])] : cards;
  }
}
