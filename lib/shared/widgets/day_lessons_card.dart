import 'package:flutter/material.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_picture.dart';
import '../../core/widgets/app_user_avatar.dart';
import '../models/lesson.dart';
import 'person_tile.dart';
import 'school_images.dart';

/// The lessons of one day below a [title], or "No classes".
class DayLessonsCard extends StatelessWidget {
  final String? title;

  /// Shown before the [title]. Figma: 40 px.
  final Widget? photo;
  final List<Lesson> lessons;

  /// Shows the group of each lesson instead of its teacher.
  final bool showGroups;

  const DayLessonsCard({
    super.key,
    this.title,
    this.photo,
    required this.lessons,
    this.showGroups = false,
  });

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Row(
              spacing: 8,
              children: [
                ?photo,
                Expanded(child: Text(title, style: AppTypography.answerTitle)),
                if (lessons.isNotEmpty)
                  Text(
                    lessons.length == 1
                        ? t('1 Class')
                        : t('{count} Classes', {'count': lessons.length}),
                    style: AppTypography.caption,
                  ),
              ],
            ),
            Divider(height: 25, thickness: 1, color: AppColors.heroCardBorder),
          ],
          if (lessons.isEmpty)
            const _NoLessons()
          else
            for (final (index, lesson) in lessons.indexed)
              Padding(
                padding: EdgeInsets.only(top: index == 0 ? 0 : 12),
                child: LessonTile(lesson: lesson, showGroup: showGroups),
              ),
        ],
      ),
    );
  }
}

/// Figma: 311 x 56, radius 12.
class LessonTile extends StatelessWidget {
  final Lesson lesson;

  /// Shows the group instead of the teacher.
  final bool showGroup;

  const LessonTile({super.key, required this.lesson, this.showGroup = false});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.panelBg,
      padding: const EdgeInsets.fromLTRB(8, 8, 24, 8),
      child: PersonTile(
        photo: showGroup
            ? const GroupPhoto()
            : AppUserAvatar(
                name: lesson.teacherName,
                photoId: lesson.teacherPhotoId,
                size: 40,
              ),
        name: showGroup ? lesson.className : lesson.teacherName,
        detail: lesson.subjectName,
        isCompact: true,
        trailing: Text(
          '${lesson.startTime}\n${lesson.endTime}',
          semanticsLabel: t('From {start} to {end}', {
            'start': lesson.startTime,
            'end': lesson.endTime,
          }),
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
          const AppPicture(
            'assets/images/state_no_classes.png',
            width: 124,
            height: 103,
          ),
          Text(
            t('No classes'),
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
