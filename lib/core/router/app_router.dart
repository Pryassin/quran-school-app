import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/agreements/presentation/agreement_form.dart';
import '../../features/agreements/presentation/agreement_screen.dart';
import '../../features/agreements/presentation/agreements_screen.dart';
import '../../features/agreements/presentation/privacy_policy_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/providers/session_provider.dart';
import '../../features/parent/presentation/parent_assignment_details_screen.dart';
import '../../features/parent/presentation/parent_assignments_screen.dart';
import '../../features/parent/presentation/parent_attendance_screen.dart';
import '../../features/parent/presentation/parent_home_screen.dart';
import '../../features/parent/presentation/parent_profile_screen.dart';
import '../../features/parent/presentation/parent_progress_screen.dart';
import '../../features/parent/presentation/parent_shell.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/student/presentation/homework_submission_screen.dart';
import '../../features/student/presentation/student_assignment_details_screen.dart';
import '../../features/student/presentation/student_assignments_screen.dart';
import '../../features/student/presentation/student_attendance_screen.dart';
import '../../features/student/presentation/student_course_details_screen.dart';
import '../../features/student/presentation/student_enrollments_screen.dart';
import '../../features/student/presentation/student_group_screen.dart';
import '../../features/student/presentation/student_home_screen.dart';
import '../../features/student/presentation/student_homework_preview_screen.dart';
import '../../features/student/presentation/student_progress_screen.dart';
import '../../features/student/presentation/student_schedule_screen.dart';
import '../../features/student/presentation/student_shell.dart';
import '../../features/teacher/presentation/teacher_assignment_form_screen.dart';
import '../../features/teacher/presentation/teacher_assignment_preview_screen.dart';
import '../../features/teacher/presentation/teacher_assignment_screen.dart';
import '../../features/teacher/presentation/teacher_assignments_screen.dart';
import '../../features/teacher/presentation/teacher_attendance_screen.dart';
import '../../features/teacher/presentation/teacher_grade_screen.dart';
import '../../features/teacher/presentation/teacher_group_list_screen.dart';
import '../../features/teacher/presentation/teacher_groups_screen.dart';
import '../../features/teacher/presentation/teacher_home_screen.dart';
import '../../features/teacher/presentation/teacher_homework_list_screen.dart';
import '../../features/teacher/presentation/teacher_homework_screen.dart';
import '../../features/teacher/presentation/teacher_schedule_screen.dart';
import '../../features/teacher/presentation/teacher_shell.dart';
import '../../features/teacher/providers/teacher_assignments_provider.dart';
import '../../shared/screens/homework_editor_screen.dart';
import '../../shared/screens/news_screen.dart';
import '../../shared/screens/pdf_screen.dart';
import '../../shared/screens/photo_screen.dart';
import '../l10n/app_language.dart';
import '../widgets/app_success_screen.dart';
import '../widgets/coming_soon_screen.dart';

/// The form of an assignment, with its preview and text editor.
GoRoute _assignmentFormRoute(
  String path,
  GlobalKey<NavigatorState> rootNavigatorKey,
) {
  String draftIdOf(GoRouterState state) =>
      state.pathParameters['id'] ?? newAssignmentId;
  return GoRoute(
    path: path,
    builder: (context, state) =>
        TeacherAssignmentFormScreen(draftId: draftIdOf(state)),
    routes: [
      GoRoute(
        path: 'preview',
        builder: (context, state) =>
            TeacherAssignmentPreviewScreen(draftId: draftIdOf(state)),
      ),
      GoRoute(
        path: 'write',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => HomeworkEditorScreen(
          draftId: draftIdOf(state),
          hint: t('Instructions'),
        ),
      ),
    ],
  );
}

GoRoute _newsRoute(String homePath) => GoRoute(
  path: 'news/:id',
  builder: (context, state) => NewsScreen(
    newsId: state.pathParameters['id']!,
    onBack: () => context.go(homePath),
  ),
);

final _editProfileRoute = GoRoute(
  path: 'edit',
  builder: (context, state) => const EditProfileScreen(),
);

final _agreementsRoute = GoRoute(
  path: 'agreements',
  builder: (context, state) => const AgreementsScreen(),
  routes: [
    GoRoute(
      path: 'new',
      builder: (context, state) {
        void close() => context.go('/parent/profile/agreements');
        return AgreementForm(onBack: close, onAgreed: close);
      },
    ),
    GoRoute(
      path: ':id',
      builder: (context, state) =>
          AgreementScreen(id: state.pathParameters['id']!),
      routes: [
        GoRoute(
          path: 'agree',
          builder: (context, state) => AgreementScreen(
            id: state.pathParameters['id']!,
            isAgreeing: true,
          ),
        ),
        GoRoute(
          path: 'text',
          builder: (context, state) => AgreementTextScreen(
            onBack: () => context.go(
              '/parent/profile/agreements/${state.pathParameters['id']}',
            ),
          ),
        ),
      ],
    ),
  ],
);

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/student',
    redirect: (context, state) {
      final session = ref.read(sessionProvider).value;
      final location = state.matchedLocation;
      if (session == null) return location == '/login' ? null : '/login';
      final home = session.homePath ?? '/other-role';
      final isAllowed =
          location.startsWith(home) || location.startsWith('/files/');
      return isAllowed ? null : home;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      // TODO: Replace with the admin screens
      GoRoute(
        path: '/other-role',
        builder: (context, state) => const ComingSoonScreen(
          title: 'The Companions School',
          showLogout: true,
        ),
      ),
      GoRoute(
        path: '/student/homework-submitted',
        builder: (context, state) => AppSuccessScreen(
          message: t('Your work has been successfully submitted'),
          actionLabel: t('Back to home'),
          onDone: () => context.go('/student'),
        ),
      ),
      GoRoute(
        path: '/teacher/homework-graded/:groupId',
        builder: (context, state) => AppSuccessScreen(
          message: t('Your feedback has been successfully submitted'),
          actionLabel: t('Back to homeworks'),
          onDone: () => context.go(
            '/teacher/homework/${state.pathParameters['groupId']}',
          ),
        ),
      ),
      GoRoute(
        path: '/teacher/assignment-sent',
        builder: (context, state) => AppSuccessScreen(
          message: t('Your homework has been successfully sent'),
          actionLabel: t('Back to recent'),
          onDone: () => context.go('/teacher/assignments'),
        ),
      ),
      // Outside the tabs: parents also open it before they agreed.
      GoRoute(
        path: '/parent/privacy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/files/pdf/:id',
        builder: (context, state) =>
            PdfScreen(fileId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/files/photo/:id',
        builder: (context, state) =>
            PhotoScreen(fileId: state.pathParameters['id']!),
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
                  _newsRoute('/student'),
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
                            builder: (context, state) =>
                                StudentHomeworkPreviewScreen(
                                  assignmentId: state.pathParameters['id']!,
                                ),
                          ),
                          // Above the tabs: the design has no bottom bar here.
                          GoRoute(
                            path: 'write',
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (context, state) => HomeworkEditorScreen(
                              draftId: state.pathParameters['id']!,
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
                builder: (context, state) => const ProfileScreen(),
                routes: [_editProfileRoute],
              ),
            ],
          ),
        ],
      ),
      // One branch per bottom tab, as above.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => TeacherShell(
          navigationShell: navigationShell,
          location: state.uri.path,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/teacher',
                builder: (context, state) => const TeacherHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'homework',
                    builder: (context, state) => const TeacherGroupListScreen(
                      path: '/teacher/homework',
                      showsPending: true,
                    ),
                    routes: [
                      GoRoute(
                        path: ':groupId',
                        builder: (context, state) => TeacherHomeworkListScreen(
                          groupId: state.pathParameters['groupId']!,
                        ),
                        routes: [
                          GoRoute(
                            path: 'assignment/:id',
                            builder: (context, state) =>
                                TeacherAssignmentScreen(
                                  assignmentId: state.pathParameters['id']!,
                                  canEdit: false,
                                ),
                          ),
                          GoRoute(
                            path: ':id',
                            builder: (context, state) => TeacherHomeworkScreen(
                              groupId: state.pathParameters['groupId']!,
                              homeworkId: state.pathParameters['id']!,
                            ),
                            routes: [
                              GoRoute(
                                path: 'grade',
                                builder: (context, state) => TeacherGradeScreen(
                                  groupId: state.pathParameters['groupId']!,
                                  homeworkId: state.pathParameters['id']!,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'attendance',
                    builder: (context, state) => const TeacherGroupListScreen(
                      path: '/teacher/attendance',
                    ),
                    routes: [
                      GoRoute(
                        path: ':groupId',
                        builder: (context, state) => TeacherAttendanceScreen(
                          groupId: state.pathParameters['groupId']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'groups',
                    builder: (context, state) => const TeacherGroupsScreen(),
                  ),
                  GoRoute(
                    path: 'schedule',
                    builder: (context, state) => const TeacherScheduleScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/teacher/assignments',
                builder: (context, state) => const TeacherAssignmentsScreen(),
                routes: [
                  _assignmentFormRoute('new', rootNavigatorKey),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => TeacherAssignmentScreen(
                      assignmentId: state.pathParameters['id']!,
                    ),
                    routes: [_assignmentFormRoute('edit', rootNavigatorKey)],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/teacher/profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [_editProfileRoute],
              ),
            ],
          ),
        ],
      ),
      // One branch per bottom tab, as above.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => ParentShell(
          navigationShell: navigationShell,
          location: state.uri.path,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/parent',
                builder: (context, state) => const ParentHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'progress',
                    builder: (context, state) => const ParentProgressScreen(),
                  ),
                  GoRoute(
                    path: 'attendance',
                    builder: (context, state) => const ParentAttendanceScreen(),
                  ),
                  _newsRoute('/parent'),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/parent/assignments',
                builder: (context, state) => const ParentAssignmentsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => ParentAssignmentDetailsScreen(
                      assignmentId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/parent/profile',
                builder: (context, state) => const ParentProfileScreen(),
                routes: [_editProfileRoute, _agreementsRoute],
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
