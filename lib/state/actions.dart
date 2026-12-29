import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/utils/gamification.dart';
import '../data/models/achievement.dart';
import '../data/models/body_entry.dart';
import '../data/models/user_profile.dart';
import '../data/models/workout.dart';
import '../data/models/workout_session.dart';
import '../data/seed/seed_gamification.dart';
import '../data/seed/seed_workouts.dart';
import 'active_workout_provider.dart';
import 'providers.dart';

class SessionCompletion {
  const SessionCompletion({
    required this.session,
    required this.result,
    required this.newlyUnlocked,
    required this.levelBefore,
    required this.levelAfter,
  });

  final WorkoutSession session;
  final ActiveWorkoutResult result;
  final List<AchievementDef> newlyUnlocked;
  final LevelInfo levelBefore;
  final LevelInfo levelAfter;
}

/// Records a finished workout and evaluates achievement unlocks.
SessionCompletion commitSession(WidgetRef ref, ActiveWorkoutResult result) {
  final now = DateTime.now();
  final levelBefore = ref.read(levelProvider);
  final session = WorkoutSession(
    id: 's-${now.microsecondsSinceEpoch}',
    workoutId: result.workout.id,
    title: result.workout.title,
    category: result.workout.category,
    cover: result.workout.cover,
    completedAt: now,
    durationSeconds: result.durationSeconds,
    caloriesEstimate: result.caloriesEstimate,
    exercisesCompleted: result.exercisesCompleted,
    exercisesTotal: result.exercisesTotal,
    setsCompleted: result.setsCompleted,
    setsTotal: result.totalSets,
    xpEarned: result.xpEarned,
    isSample: false,
  );
  ref.read(sessionsProvider.notifier).add(session);
  final unlocked = syncAchievements(ref);
  final levelAfter = ref.read(levelProvider);
  return SessionCompletion(
    session: session,
    result: result,
    newlyUnlocked: unlocked,
    levelBefore: levelBefore,
    levelAfter: levelAfter,
  );
}

/// Checks which achievements are now satisfied and persists the unlocks.
List<AchievementDef> syncAchievements(WidgetRef ref) {
  final ctx = ref.read(metricContextProvider);
  final pending = pendingUnlocks(ctx);
  if (pending.newlyUnlocked.isEmpty) return const [];
  final now = DateTime.now();
  ref.read(savedProvider.notifier).recordUnlocks(
        {for (final def in pending.newlyUnlocked) def.id: now},
        pending.bonusXp,
      );
  return pending.newlyUnlocked;
}

/// Seeds demo history, baseline PRs and starter body entries, then unlocks any
/// achievements already satisfied by the seeded progress.
void seedNewUser(WidgetRef ref, UserProfile answers) {
  final now = DateTime.now();
  final profile = answers.copyWith(onboardingComplete: true, createdAt: answers.createdAt);
  ref.read(profileProvider.notifier).complete(profile);

  final sample = buildSampleData(profile: profile, library: seedWorkouts, reference: now);
  ref.read(sessionsProvider.notifier).replaceAll(sample.sessions);
  ref.read(bodyProvider.notifier).replaceAll(sample.bodyEntries);
  ref.read(savedProvider.notifier).applySampleSeed(
        restDays: sample.restDays,
        stepsLog: sample.stepsLog,
        prs: defaultPersonalRecords(now),
        welcomeXp: kWelcomeXp,
      );

  final pending = pendingUnlocks(ref.read(metricContextProvider));
  if (pending.newlyUnlocked.isNotEmpty) {
    ref.read(savedProvider.notifier).recordUnlocks(
          {for (final def in pending.newlyUnlocked) def.id: now},
          pending.bonusXp,
        );
  }
  ref.read(workoutFilterProvider.notifier).clear();
}

/// Logs a manual body check-in and keeps the profile weight in sync.
void logBodyEntry(WidgetRef ref, BodyEntry entry) {
  ref.read(bodyProvider.notifier).add(entry);
  ref.read(profileProvider.notifier).setWeight(entry.weightKg);
  syncAchievements(ref);
}

/// Wipes every stored value and returns the app to onboarding.
void resetAllData(WidgetRef ref) {
  ref.read(activeWorkoutProvider.notifier).cancel();
  ref.read(storeProvider).clearAll();
  ref.read(sessionsProvider.notifier).replaceAll([]);
  ref.read(savedProvider.notifier).reset();
  ref.read(bodyProvider.notifier).replaceAll([]);
  ref.read(workoutFilterProvider.notifier).clear();
  ref.read(profileProvider.notifier).reset();
}

/// Removes only the generated demo history.
void clearSampleHistory(WidgetRef ref) {
  ref.read(savedProvider.notifier).clearSampleData();
  // Re-evaluate stats-driven elements; nothing else to persist.
}

/// Starts (or resumes) an active workout session and opens the player.
void launchWorkout(WidgetRef ref, BuildContext context, Workout workout) {
  final active = ref.read(activeWorkoutProvider);
  if (active == null || active.workout.id != workout.id || active.completed) {
    ref.read(activeWorkoutProvider.notifier).start(workout);
  }
  context.push('/workouts/${workout.id}/active');
}

/// Small helper so completed-set badges can be built from a result.
bool isExerciseComplete(ActiveWorkoutResult result, int index) {
  if (index < 0 || index >= result.completedSets.length) return false;
  if (result.skipped[index]) return false;
  return result.completedSets[index] >= result.workout.exercises[index].sets;
}
