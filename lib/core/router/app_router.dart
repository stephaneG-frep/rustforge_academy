import 'package:go_router/go_router.dart';

import '../../features/courses/presentation/courses_screen.dart';
import '../../features/courses/presentation/level_detail_screen.dart';
import '../../features/courses/presentation/lesson_screen.dart';
import '../../features/courses/presentation/project_detail_screen.dart';
import '../../features/errors/presentation/error_detail_screen.dart';
import '../../features/errors/presentation/error_list_screen.dart';
import '../../features/exercises/presentation/exercise_screen.dart';
import '../../features/exercises/presentation/exercises_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/more/presentation/more_screen.dart';
import '../../features/playground/presentation/playground_screen.dart';
import '../../features/progress/presentation/progress_screen.dart';
import '../../features/reference/presentation/reference_screen.dart';
import '../../features/revision/presentation/revision_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../shared/presentation/app_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/courses',
            builder: (context, state) => const CoursesScreen(),
            routes: [
              GoRoute(
                path: 'level/:levelId',
                builder: (context, state) => LevelDetailScreen(
                  levelId: state.pathParameters['levelId']!,
                ),
              ),
              GoRoute(
                path: 'lesson/:lessonId',
                builder: (context, state) => LessonScreen(
                  lessonId: state.pathParameters['lessonId']!,
                ),
              ),
              GoRoute(
                path: 'project/:projectId',
                builder: (context, state) => ProjectDetailScreen(
                  projectId: state.pathParameters['projectId']!,
                ),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/exercises',
            builder: (context, state) => const ExercisesScreen(),
            routes: [
              GoRoute(
                path: ':exerciseId',
                builder: (context, state) => ExerciseScreen(
                  exerciseId: state.pathParameters['exerciseId']!,
                ),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/playground',
            builder: (context, state) => const PlaygroundScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/more',
            builder: (context, state) => const MoreScreen(),
            routes: [
              GoRoute(
                path: 'revision',
                builder: (context, state) => const RevisionScreen(),
              ),
              GoRoute(
                path: 'reference',
                builder: (context, state) => const ReferenceScreen(),
              ),
              GoRoute(
                path: 'errors',
                builder: (context, state) => const ErrorListScreen(),
                routes: [
                  GoRoute(
                    path: ':errorId',
                    builder: (context, state) => ErrorDetailScreen(
                      errorId: state.pathParameters['errorId']!,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: 'progress',
                builder: (context, state) => const ProgressScreen(),
              ),
              GoRoute(
                path: 'settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ]),
      ],
    ),
  ],
);
