import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_load_error.dart';
import '../../../core/widgets/app_user_avatar.dart';
import '../../../shared/widgets/article_view.dart';
import '../../../shared/widgets/school_images.dart';
import '../providers/student_school_provider.dart';

/// Course details, from the Figma section "Enrollment".
class StudentCourseDetailsScreen extends ConsumerWidget {
  final String courseId;

  const StudentCourseDetailsScreen({super.key, required this.courseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void reload() => ref.invalidate(studentClassesProvider);

    return AppAsyncScreen(
      value: ref.watch(studentClassesProvider),
      title: t('Course details'),
      onBack: () => context.go('/student/enrollments'),
      skeleton: ArticleSkeleton(label: t('Loading course')),
      errorMessage: t('The course could not be loaded'),
      onRetry: reload,
      builder: (classes) {
        final course = classes
            .expand((item) => item.courses)
            .where((item) => item.id == courseId)
            .firstOrNull;
        if (course == null) {
          return AppLoadError(
            error: null,
            message: t('You are no longer enrolled in this course'),
            onRetry: reload,
          );
        }
        return ArticleView(
          image: courseImage,
          title: course.subjectName,
          text: course.description,
          details: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              spacing: 16,
              children: [
                AppUserAvatar(
                  name: course.teacherName,
                  photoId: course.teacherPhotoId,
                  size: 52,
                ),
                Expanded(
                  child: Text(
                    course.teacherName,
                    style: AppTypography.answerTitle,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
