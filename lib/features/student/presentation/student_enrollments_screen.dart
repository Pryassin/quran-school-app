import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chevron.dart';
import '../../../core/widgets/app_message_page.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../shared/models/school_class.dart';
import '../providers/student_school_provider.dart';
import 'widgets/enrollments_skeleton.dart';
import 'widgets/school_images.dart';

/// My enrollments, from the Figma section "Enrollment": the courses of every
/// class the student is in.
class StudentEnrollmentsScreen extends ConsumerWidget {
  const StudentEnrollmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(studentClassesProvider),
      title: 'My enrollments',
      onBack: () => context.go('/student'),
      skeleton: const EnrollmentsSkeleton(),
      errorMessage: 'Your enrollments could not be loaded',
      onRetry: () => ref.invalidate(studentClassesProvider),
      builder: (classes) {
        final courses = [for (final item in classes) ...item.courses];
        return AppRefreshIndicator(
          onRefresh: () => ref.refresh(studentClassesProvider.future),
          child: courses.isEmpty
              ? const AppMessagePage(
                  message: AppStateMessage(
                    imagePath: 'assets/images/state_no_homework.png',
                    imageSize: Size(267.47, 212.86),
                    title: 'No enrolled courses',
                    message: 'You are not enrolled in any course yet',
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

/// Figma: 343 x 84, with a 52 px photo.
class CourseCard extends StatelessWidget {
  final Course course;

  const CourseCard({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.go('/student/enrollments/${course.id}'),
      child: Row(
        spacing: 16,
        children: [
          const CircleAvatar(radius: 26, backgroundImage: courseImage),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  course.subjectName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.answerTitle,
                ),
                Text(
                  course.teacherName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.listBody,
                ),
              ],
            ),
          ),
          const AppChevron(color: AppColors.primaryGreen),
        ],
      ),
    );
  }
}
