import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/exercise.dart';
import '../data/models/workout.dart';
import '../data/seed/seed_exercises.dart';

enum WorkoutPhase { exercise, rest }

class ActiveWorkoutState {
  const ActiveWorkoutState({
    required this.workout,
    required this.exerciseIndex,
    required this.completedSets,
    required this.skipped,
    required this.phase,
    required this.isPaused,
    required this.elapsedSeconds,
    required this.restRemaining,
    required this.restTotal,
    required this.startedAt,
    required this.completed,
  });

  final Workout workout;
  final int exerciseIndex;

  /// Completed set count per exercise (same order as [Workout.exercises]).
  final List<int> completedSets;
  final List<bool> skipped;
  final WorkoutPhase phase;
  final bool isPaused;
  final int elapsedSeconds;
  final int restRemaining;
  final int restTotal;
  final DateTime startedAt;
  final bool completed;

  bool get isRest => phase == WorkoutPhase.rest;
  WorkoutExercise get current => workout.exercises[exerciseIndex];
  Exercise get currentExercise =>
      exerciseSeedMap[current.exerciseId] ?? seedExercises.first;

  int get currentSetNumber => (completedSets[exerciseIndex] + 1).clamp(1, current.sets);
  int get currentSetsDone => completedSets[exerciseIndex];
  int get totalSets => workout.totalSets;
  int get completedSetsTotal => completedSets.fold(0, (sum, v) => sum + v);
  double get progress => totalSets == 0 ? 0 : completedSetsTotal / totalSets;

  int get exercisesCompleted {
    var count = 0;
    for (var i = 0; i < workout.exercises.length; i++) {
      if (completedSets[i] >= workout.exercises[i].sets) count++;
    }
    return count;
  }

  bool get isLastExercise => exerciseIndex >= workout.exercises.length - 1;

  Exercise? get nextExercise {
    final nextIndex = exerciseIndex + 1;
    if (nextIndex >= workout.exercises.length) return null;
    final next = workout.exercises[nextIndex];
    return exerciseSeedMap[next.exerciseId];
  }

  WorkoutExercise? get nextPrescription {
    final nextIndex = exerciseIndex + 1;
    if (nextIndex >= workout.exercises.length) return null;
    return workout.exercises[nextIndex];
  }

  ActiveWorkoutState copyWith({
    int? exerciseIndex,
    List<int>? completedSets,
    List<bool>? skipped,
    WorkoutPhase? phase,
    bool? isPaused,
    int? elapsedSeconds,
    int? restRemaining,
    int? restTotal,
    bool? completed,
  }) {
    return ActiveWorkoutState(
      workout: workout,
      exerciseIndex: exerciseIndex ?? this.exerciseIndex,
      completedSets: completedSets ?? this.completedSets,
      skipped: skipped ?? this.skipped,
      phase: phase ?? this.phase,
      isPaused: isPaused ?? this.isPaused,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      restRemaining: restRemaining ?? this.restRemaining,
      restTotal: restTotal ?? this.restTotal,
      startedAt: startedAt,
      completed: completed ?? this.completed,
    );
  }

  static ActiveWorkoutState initial(Workout workout) {
    return ActiveWorkoutState(
      workout: workout,
      exerciseIndex: 0,
      completedSets: List<int>.filled(workout.exercises.length, 0),
      skipped: List<bool>.filled(workout.exercises.length, false),
      phase: WorkoutPhase.exercise,
      isPaused: false,
      elapsedSeconds: 0,
      restRemaining: 0,
      restTotal: 0,
      startedAt: DateTime.now(),
      completed: false,
    );
  }
}

/// Outcome of a finished (or partially finished) session.
class ActiveWorkoutResult {
  const ActiveWorkoutResult({
    required this.workout,
    required this.completedAt,
    required this.durationSeconds,
    required this.setsCompleted,
    required this.totalSets,
    required this.exercisesCompleted,
    required this.exercisesTotal,
    required this.caloriesEstimate,
    required this.xpEarned,
    required this.completedSets,
    required this.skipped,
    required this.finishedAll,
  });

  final Workout workout;
  final DateTime completedAt;
  final int durationSeconds;
  final int setsCompleted;
  final int totalSets;
  final int exercisesCompleted;
  final int exercisesTotal;

  /// Model-based estimate derived from workout intensity, time trained and
  /// sets completed. This is never presented as a sensor measurement.
  final int caloriesEstimate;
  final int xpEarned;
  final List<int> completedSets;
  final List<bool> skipped;
  final bool finishedAll;

  double get completionRatio => totalSets == 0 ? 0 : setsCompleted / totalSets;
}

final activeWorkoutProvider =
    NotifierProvider<ActiveWorkoutNotifier, ActiveWorkoutState?>(ActiveWorkoutNotifier.new);

class ActiveWorkoutNotifier extends Notifier<ActiveWorkoutState?> {
  Timer? _timer;

  @override
  ActiveWorkoutState? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void start(Workout workout) {
    _timer?.cancel();
    state = ActiveWorkoutState.initial(workout);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final s = state;
    if (s == null || s.isPaused || s.completed) return;
    final elapsed = s.elapsedSeconds + 1;
    if (s.phase == WorkoutPhase.rest) {
      if (s.restRemaining <= 1) {
        state = s.copyWith(
          elapsedSeconds: elapsed,
          phase: WorkoutPhase.exercise,
          restRemaining: 0,
          restTotal: 0,
        );
      } else {
        state = s.copyWith(elapsedSeconds: elapsed, restRemaining: s.restRemaining - 1);
      }
    } else {
      state = s.copyWith(elapsedSeconds: elapsed);
    }
  }

  /// Marks the current set as complete. Moves into a rest period or advances
  /// to the next exercise. Finishing the final set marks the session complete.
  void completeSet() {
    final s = state;
    if (s == null || s.isPaused || s.completed) return;
    final index = s.exerciseIndex;
    final prescription = s.workout.exercises[index];
    final sets = List<int>.from(s.completedSets);
    final wasDone = sets[index] >= prescription.sets;
    sets[index] = (sets[index] + 1).clamp(0, prescription.sets);
    if (wasDone) return;

    final exerciseFinished = sets[index] >= prescription.sets;
    if (exerciseFinished && s.isLastExercise) {
      state = s.copyWith(completedSets: sets, completed: true, phase: WorkoutPhase.exercise, restRemaining: 0);
      return;
    }

    if (exerciseFinished) {
      // Advance to the next exercise and rest before starting it.
      final nextIndex = index + 1;
      final skipped = List<bool>.from(s.skipped)..[nextIndex] = false;
      state = s.copyWith(
        completedSets: sets,
        skipped: skipped,
        exerciseIndex: nextIndex,
        phase: WorkoutPhase.rest,
        restRemaining: prescription.restSeconds,
        restTotal: prescription.restSeconds,
      );
    } else {
      state = s.copyWith(
        completedSets: sets,
        phase: WorkoutPhase.rest,
        restRemaining: prescription.restSeconds,
        restTotal: prescription.restSeconds,
      );
    }
  }

  void skipRest() {
    final s = state;
    if (s == null || !s.isRest) return;
    state = s.copyWith(phase: WorkoutPhase.exercise, restRemaining: 0, restTotal: 0);
  }

  void addRestSeconds(int seconds) {
    final s = state;
    if (s == null || !s.isRest) return;
    state = s.copyWith(
      restRemaining: (s.restRemaining + seconds).clamp(0, 600),
      restTotal: s.restTotal + seconds,
    );
  }

  /// Goes back one set (or to the previous exercise if the current one has not
  /// been started yet).
  void previous() {
    final s = state;
    if (s == null) return;
    var index = s.exerciseIndex;
    final sets = List<int>.from(s.completedSets);
    if (index == 0 && sets[0] == 0) return;
    if (sets[index] == 0 && index > 0) index--;
    sets[index] = (sets[index] - 1).clamp(0, s.workout.exercises[index].sets);
    final skipped = List<bool>.from(s.skipped)..[index] = false;
    state = s.copyWith(
      exerciseIndex: index,
      completedSets: sets,
      skipped: skipped,
      phase: WorkoutPhase.exercise,
      restRemaining: 0,
      restTotal: 0,
      completed: false,
    );
  }

  /// Skips the current exercise. Skipping the final exercise completes the
  /// session so the user still gets credit for what they finished.
  void skipExercise() {
    final s = state;
    if (s == null || s.isPaused || s.completed) return;
    final skipped = List<bool>.from(s.skipped)..[s.exerciseIndex] = true;
    if (s.isLastExercise) {
      state = s.copyWith(
        skipped: skipped,
        completed: true,
        phase: WorkoutPhase.exercise,
        restRemaining: 0,
        restTotal: 0,
      );
      return;
    }
    state = s.copyWith(
      skipped: skipped,
      exerciseIndex: s.exerciseIndex + 1,
      phase: WorkoutPhase.exercise,
      restRemaining: 0,
      restTotal: 0,
    );
  }

  void togglePause() {
    final s = state;
    if (s == null || s.completed) return;
    state = s.copyWith(isPaused: !s.isPaused);
  }

  /// Builds the result for the current session without discarding state (the
  /// active screen navigates away immediately afterwards).
  ActiveWorkoutResult? finish() {
    final s = state;
    if (s == null) return null;
    _timer?.cancel();
    final setsCompleted = s.completedSetsTotal;
    final totalSets = s.totalSets;
    final setsRatio = totalSets == 0 ? 0.0 : setsCompleted / totalSets;
    final planned = s.workout.durationMinutes <= 0 ? 1 : s.workout.durationMinutes;
    final timeRatio = ((s.elapsedSeconds / 60.0) / planned).clamp(0.0, 1.0);
    final blend = (0.55 * setsRatio + 0.45 * timeRatio).clamp(0.0, 1.0);
    final calories = (s.workout.estCalories * blend).round().clamp(1, 5000);
    final exercisesCompleted = s.exercisesCompleted;
    final finishedAll = exercisesCompleted >= s.workout.exerciseCount && setsCompleted >= totalSets;
    final xp = 30 + setsCompleted * 5 + (calories / 10).round() + (finishedAll ? 60 : 0);
    return ActiveWorkoutResult(
      workout: s.workout,
      completedAt: DateTime.now(),
      durationSeconds: s.elapsedSeconds,
      setsCompleted: setsCompleted,
      totalSets: totalSets,
      exercisesCompleted: exercisesCompleted,
      exercisesTotal: s.workout.exerciseCount,
      caloriesEstimate: calories,
      xpEarned: xp,
      completedSets: List<int>.unmodifiable(s.completedSets),
      skipped: List<bool>.unmodifiable(s.skipped),
      finishedAll: finishedAll,
    );
  }

  void cancel() {
    _timer?.cancel();
    state = null;
  }
}
