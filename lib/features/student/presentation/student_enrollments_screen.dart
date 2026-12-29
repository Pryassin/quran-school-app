import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_message_page.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../shared/models/school_class.dart';
import '../../../shared/widgets/card_list_skeleton.dart';
import '../../../shared/widgets/photo_card.dart';
import '../../../shared/widgets/school_images.dart';
import '../providers/student_school_provider.dart';

/// My enrollments, from the Figma section "Enrollment": the courses of every
/// class the student is in.
class StudentEnrollmentsScreen extends ConsumerWidget {
  const StudentEnrollmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(studentClassesProvider),
      title: t('My enrollments'),
      onBack: () => context.go('/student'),
      skeleton: CardListSkeleton(label: t('Loading enrollments')),
      errorMessage: t('Your enrollments could not be loaded'),
      onRetry: () => ref.invalidate(studentClassesProvider),
      builder: (classes) {
        final courses = [for (final item in classes) ...item.courses];
        return AppRefreshIndicator(
          onRefresh: () => ref.refresh(studentClassesProvider.future),
          child: courses.isEmpty
              ? AppMessagePage(
                  message: AppStateMessage(
                    imagePath: 'assets/images/state_no_homework.png',
                    imageSize: const Size(267.47, 212.86),
                    title: t('No enrolled courses'),
                    message: t('You are not enrolled in any course yet'),
                  ),
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: courses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, index) => CourseCard(course: courses[index]),
                ),
        );
      },
    );
  }
}

class CourseCard extends StatelessWidget {
  final Course course;

  const CourseCard({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return PhotoCard(
      photo: const CircleAvatar(radius: 26, backgroundImage: courseImage),
      title: course.subjectName,
      detail: course.teacherName,
      onTap: () => context.go('/student/enrollments/${course.id}'),
    );
  }
}
