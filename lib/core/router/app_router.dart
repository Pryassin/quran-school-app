import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/student/presentation/homework_editor_screen.dart';
import '../../features/student/presentation/homework_preview_screen.dart';
import '../../features/student/presentation/homework_submission_screen.dart';
import '../../features/student/presentation/homework_submitted_screen.dart';
import '../../features/student/presentation/student_assignment_details_screen.dart';
import '../../features/student/presentation/student_assignments_screen.dart';
import '../../features/student/presentation/student_home_screen.dart';
import '../../features/student/presentation/student_shell.dart';
import '../widgets/coming_soon_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/student',
    routes: [
      GoRoute(
        path: '/student/homework-submitted',
        builder: (context, state) => const HomeworkSubmittedScreen(),
      ),
      // One branch per bottom tab, in the same order as in StudentShell.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            StudentShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/student',
                builder: (context, state) => const StudentHomeScreen(),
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
              // TODO: Replace with the profile screen
              GoRoute(
                path: '/student/profile',
                builder: (context, state) =>
                    const ComingSoonScreen(title: 'Profile'),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
