import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../shared/models/lesson.dart';
import 'school_images.dart';
import 'teacher_tile.dart';

/// The lessons of a group on one day, or "No classes".
class DayLessonsCard extends StatelessWidget {
  final String? groupName;
  final List<Lesson> lessons;

  const DayLessonsCard({super.key, this.groupName, required this.lessons});

  @override
  Widget build(BuildContext context) {
    final groupName = this.groupName;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (groupName != null) ...[
            Row(
              spacing: 8,
              children: [
                const CircleAvatar(radius: 20, backgroundImage: groupImage),
                Expanded(
                  child: Text(groupName, style: AppTypography.answerTitle),
                ),
                if (lessons.isNotEmpty)
                  Text(
                    lessons.length == 1
                        ? '1 Class'
                        : '${lessons.length} Classes',
                    style: AppTypography.caption,
                  ),
              ],
            ),
            const Divider(
              height: 25,
              thickness: 1,
              color: AppColors.heroCardBorder,
            ),
          ],
          if (lessons.isEmpty)
            const _NoLessons()
          else
            for (final (index, lesson) in lessons.indexed)
              Padding(
                padding: EdgeInsets.only(top: index == 0 ? 0 : 12),
                child: LessonTile(lesson: lesson),
              ),
        ],
      ),
    );
  }
}

/// Figma: 311 x 56, radius 12.
class LessonTile extends StatelessWidget {
  final Lesson lesson;

  const LessonTile({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.panelBg,
      padding: const EdgeInsets.fromLTRB(8, 8, 24, 8),
      child: TeacherTile(
        name: lesson.teacherName,
        subject: lesson.subjectName,
        isCompact: true,
        trailing: Text(
          '${lesson.startTime}\n${lesson.endTime}',
          semanticsLabel: 'From ${lesson.startTime} to ${lesson.endTime}',
          style: AppTypography.bodyMuted,
        ),
      ),
    );
  }
}

class _NoLessons extends StatelessWidget {
  const _NoLessons();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 56, 0, 72),
      child: Column(
        spacing: 8,
        children: [
          Image.asset(
            'assets/images/state_no_classes.png',
            width: 124,
            height: 103,
            filterQuality: FilterQuality.medium,
          ),
          Text(
            'No classes',
            style: AppTypography.cardMeta.copyWith(
              color: AppColors.cardText,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
