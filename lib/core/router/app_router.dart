import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/providers/session_provider.dart';
import '../../features/student/presentation/homework_editor_screen.dart';
import '../../features/student/presentation/homework_pdf_screen.dart';
import '../../features/student/presentation/homework_preview_screen.dart';
import '../../features/student/presentation/homework_submission_screen.dart';
import '../../features/student/presentation/homework_submitted_screen.dart';
import '../../features/student/presentation/student_assignment_details_screen.dart';
import '../../features/student/presentation/student_assignments_screen.dart';
import '../../features/student/presentation/student_attendance_screen.dart';
import '../../features/student/presentation/student_course_details_screen.dart';
import '../../features/student/presentation/student_edit_profile_screen.dart';
import '../../features/student/presentation/student_enrollments_screen.dart';
import '../../features/student/presentation/student_group_screen.dart';
import '../../features/student/presentation/student_home_screen.dart';
import '../../features/student/presentation/student_news_screen.dart';
import '../../features/student/presentation/student_profile_screen.dart';
import '../../features/student/presentation/student_progress_screen.dart';
import '../../features/student/presentation/student_schedule_screen.dart';
import '../../features/student/presentation/student_shell.dart';
import '../widgets/coming_soon_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/student',
    redirect: (context, state) {
      final session = ref.read(sessionProvider).value;
      final location = state.matchedLocation;
      if (session == null) return location == '/login' ? null : '/login';
      // Only students have screens so far.
      if (!session.isStudent) {
        return location == '/other-role' ? null : '/other-role';
      }
      return location.startsWith('/student') ? null : '/student';
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      // TODO: Replace with the teacher, parent and admin screens
      GoRoute(
        path: '/other-role',
        builder: (context, state) =>
            const ComingSoonScreen(title: 'Assahaba', showLogout: true),
      ),
      GoRoute(
        path: '/student/homework-submitted',
        builder: (context, state) => const HomeworkSubmittedScreen(),
      ),
      GoRoute(
        path: '/student/homework-pdf/:id',
        builder: (context, state) =>
            HomeworkPdfScreen(fileId: state.pathParameters['id']!),
      ),
      // One branch per bottom tab, in the same order as in StudentShell.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => StudentShell(
          navigationShell: navigationShell,
          location: state.uri.path,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/student',
                builder: (context, state) => const StudentHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'attendance',
                    builder: (context, state) =>
                        const StudentAttendanceScreen(),
                  ),
                  GoRoute(
                    path: 'progress',
                    builder: (context, state) => const StudentProgressScreen(),
                  ),
                  GoRoute(
                    path: 'group',
                    builder: (context, state) => const StudentGroupScreen(),
                  ),
                  GoRoute(
                    path: 'schedule',
                    builder: (context, state) => const StudentScheduleScreen(),
                  ),
                  GoRoute(
                    path: 'news/:id',
                    builder: (context, state) =>
                        StudentNewsScreen(newsId: state.pathParameters['id']!),
                  ),
                  GoRoute(
                    path: 'enrollments',
                    builder: (context, state) =>
                        const StudentEnrollmentsScreen(),
                    routes: [
                      GoRoute(
                        path: ':id',
                        builder: (context, state) => StudentCourseDetailsScreen(
                          courseId: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/student/assignments',
                builder: (context, state) => const StudentAssignmentsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => StudentAssignmentDetailsScreen(
                      assignmentId: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'submit',
                        builder: (context, state) => HomeworkSubmissionScreen(
                          assignmentId: state.pathParameters['id']!,
                        ),
                        routes: [
                          GoRoute(
                            path: 'preview',
                            builder: (context, state) => HomeworkPreviewScreen(
                              assignmentId: state.pathParameters['id']!,
                            ),
                          ),
                          // Above the tabs: the design has no bottom bar here.
                          GoRoute(
                            path: 'write',
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (context, state) => HomeworkEditorScreen(
                              assignmentId: state.pathParameters['id']!,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/student/profile',
                builder: (context, state) => const StudentProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) =>
                        const StudentEditProfileScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  // Checks the redirect again after a login or a logout.
  ref.listen(sessionProvider, (_, _) => router.refresh());
  ref.onDispose(router.dispose);
  return router;
});
