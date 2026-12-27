import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/student/presentation/student_assignment_details_screen.dart';
import '../../features/student/presentation/student_assignments_screen.dart';
import '../../features/student/presentation/student_home_screen.dart';
import '../../features/student/presentation/student_shell.dart';
import '../widgets/coming_soon_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/student',
    routes: [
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
                      // TODO: Replace with the homework submission screen
                      GoRoute(
                        path: 'submit',
                        builder: (context, state) =>
                            const ComingSoonScreen(title: 'Submit homework'),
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
