import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/achievements/achievements_screen.dart';
import '../../features/exercise_demo/exercise_demo_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/legal/legal_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/history_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/settings_screen.dart';
import '../../features/progress/body_progress_screen.dart';
import '../../features/progress/goals_screen.dart';
import '../../features/progress/progress_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/workouts/active_workout_screen.dart';
import '../../features/workouts/create_workout_screen.dart';
import '../../features/workouts/saved_workouts_screen.dart';
import '../../features/workouts/workout_complete_screen.dart';
import '../../features/workouts/workout_detail_screen.dart';
import '../../features/workouts/workouts_screen.dart';
import '../../data/legal/legal_docs.dart';
import '../../state/actions.dart';
import '../../state/providers.dart';

/// Application router. Tab destinations live inside a [StatefulShellRoute] so
/// each tab keeps its own navigation stack and scroll state; detail flows are
/// pushed above the shell without the bottom navigation bar.
final routerProvider = Provider<GoRouter>((ref) {
  final store = ref.read(storeProvider);
  final onboarded = store.readProfile().onboardingComplete;

  final router = GoRouter(
    navigatorKey: GlobalKey<NavigatorState>(debugLabel: 'root'),
    initialLocation: onboarded ? '/' : '/onboarding',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                pageBuilder: (context, state) => const NoTransitionPage(child: HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/workouts',
                pageBuilder: (context, state) => const NoTransitionPage(child: WorkoutsScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progress',
                pageBuilder: (context, state) => const NoTransitionPage(child: ProgressScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                pageBuilder: (context, state) => const NoTransitionPage(child: ProfileScreen()),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      // Static workout routes must be declared before `/workouts/:id`.
      GoRoute(
        path: '/exercises/:id',
        builder: (context, state) => ExerciseDemoScreen(exerciseId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/workouts/saved',
        builder: (context, state) => const SavedWorkoutsScreen(),
      ),
      GoRoute(
        path: '/workouts/create',
        builder: (context, state) => const CreateWorkoutScreen(),
      ),
      GoRoute(
        path: '/workouts/:id/active',
        builder: (context, state) => ActiveWorkoutScreen(workoutId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/workouts/:id/complete',
        builder: (context, state) {
          final extra = state.extra;
          return WorkoutCompleteScreen(
            workoutId: state.pathParameters['id']!,
            completion: extra is SessionCompletion ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/workouts/:id',
        builder: (context, state) => WorkoutDetailScreen(workoutId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/progress/body',
        builder: (context, state) => const BodyProgressScreen(),
      ),
      GoRoute(
        path: '/progress/goals',
        builder: (context, state) => const GoalsScreen(),
      ),
      GoRoute(
        path: '/achievements',
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/profile/history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/profile/legal/:doc',
        builder: (context, state) => LegalScreen(
          document: legalDocumentById(state.pathParameters['doc']!) ?? privacyPolicy,
        ),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
