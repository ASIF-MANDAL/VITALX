import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../models/achievement.dart';
import '../models/body_entry.dart';
import '../models/enums.dart';
import '../models/saved_state.dart';
import '../models/user_profile.dart';
import '../models/workout.dart';
import '../models/workout_session.dart';

/// Achievement catalogue — unlocked automatically as real stats grow.
const List<AchievementDef> achievementDefs = [
  AchievementDef(
    id: 'first-rep',
    title: 'First Rep',
    description: 'Complete your very first workout. Every transformation starts with a single session.',
    icon: Icons.fitness_center_rounded,
    tier: 1,
    metric: AchievementMetric.totalWorkouts,
    threshold: 1,
    xp: 60,
  ),
  AchievementDef(
    id: 'momentum',
    title: 'Momentum',
    description: 'Complete 5 workouts. You are building something real.',
    icon: Icons.trending_up_rounded,
    tier: 1,
    metric: AchievementMetric.totalWorkouts,
    threshold: 5,
    xp: 100,
  ),
  AchievementDef(
    id: 'habit-formed',
    title: 'Habit Formed',
    description: 'Complete 15 workouts. Consistency is now your superpower.',
    icon: Icons.event_available_rounded,
    tier: 2,
    metric: AchievementMetric.totalWorkouts,
    threshold: 15,
    xp: 180,
  ),
  AchievementDef(
    id: 'relentless',
    title: 'Relentless',
    description: 'Complete 40 workouts. The rare few make it this far.',
    icon: Icons.workspace_premium_rounded,
    tier: 3,
    metric: AchievementMetric.totalWorkouts,
    threshold: 40,
    xp: 350,
  ),
  AchievementDef(
    id: 'on-fire',
    title: 'On Fire',
    description: 'Keep a 7-day streak alive — rest days count when you mark them.',
    icon: Icons.local_fire_department_rounded,
    tier: 1,
    metric: AchievementMetric.currentStreak,
    threshold: 7,
    xp: 90,
  ),
  AchievementDef(
    id: 'unbreakable',
    title: 'Unbreakable',
    description: 'Reach a 21-day streak. Showing up is who you are now.',
    icon: Icons.whatshot_rounded,
    tier: 2,
    metric: AchievementMetric.currentStreak,
    threshold: 21,
    xp: 220,
  ),
  AchievementDef(
    id: 'iron-will',
    title: 'Iron Will',
    description: 'Hold a 60-day streak. Elite consistency, no shortcuts.',
    icon: Icons.shield_rounded,
    tier: 3,
    metric: AchievementMetric.currentStreak,
    threshold: 60,
    xp: 500,
  ),
  AchievementDef(
    id: 'calorie-crusher',
    title: 'Calorie Crusher',
    description: 'Burn an estimated 3,000 kcal across your training sessions.',
    icon: Icons.bolt_rounded,
    tier: 2,
    metric: AchievementMetric.totalCalories,
    threshold: 3000,
    xp: 160,
  ),
  AchievementDef(
    id: 'ten-hour-club',
    title: 'Ten Hour Club',
    description: 'Accumulate 600 minutes of training time.',
    icon: Icons.hourglass_bottom_rounded,
    tier: 2,
    metric: AchievementMetric.totalMinutes,
    threshold: 600,
    xp: 200,
  ),
  AchievementDef(
    id: 'vitalx-elite',
    title: 'VITALX Elite',
    description: 'Earn 2,500 XP through training, challenges and milestones.',
    icon: Icons.military_tech_rounded,
    tier: 3,
    metric: AchievementMetric.totalXp,
    threshold: 2500,
    xp: 300,
  ),
  AchievementDef(
    id: 'architect',
    title: 'Program Architect',
    description: 'Build your own custom workout in the Workout Studio.',
    icon: Icons.construction_rounded,
    tier: 1,
    metric: AchievementMetric.customWorkouts,
    threshold: 1,
    xp: 80,
  ),
  AchievementDef(
    id: 'data-driven',
    title: 'Data Driven',
    description: 'Log 3 body check-ins to track how your body is changing.',
    icon: Icons.monitor_heart_rounded,
    tier: 2,
    metric: AchievementMetric.bodyCheckIns,
    threshold: 3,
    xp: 110,
  ),
  AchievementDef(
    id: 'dawn-patrol',
    title: 'Dawn Patrol',
    description: 'Finish 3 workouts before 8:00 AM.',
    icon: Icons.wb_twilight_rounded,
    tier: 2,
    metric: AchievementMetric.earlyBirdSessions,
    threshold: 3,
    xp: 120,
  ),
  AchievementDef(
    id: 'all-rounder',
    title: 'All-Rounder',
    description: 'Train 5 different workout categories.',
    icon: Icons.category_rounded,
    tier: 2,
    metric: AchievementMetric.categoryVariety,
    threshold: 5,
    xp: 140,
  ),
  AchievementDef(
    id: 'record-breaker',
    title: 'Record Breaker',
    description: 'Log 5 personal records across your key lifts.',
    icon: Icons.emoji_events_rounded,
    tier: 2,
    metric: AchievementMetric.personalRecords,
    threshold: 5,
    xp: 150,
  ),
  AchievementDef(
    id: 'week-winner',
    title: 'Week Winner',
    description: 'Complete 4 workouts inside a single calendar week.',
    icon: Icons.flag_rounded,
    tier: 1,
    metric: AchievementMetric.workoutsThisWeek,
    threshold: 4,
    xp: 70,
  ),
];

const List<WeeklyChallengeDef> weeklyChallengeDefs = [
  WeeklyChallengeDef(
    id: 'show-up-3',
    title: 'Show Up',
    description: 'Complete 3 workouts this week.',
    metric: AchievementMetric.workoutsThisWeek,
    target: 3,
    xp: 120,
    icon: Icons.event_available_rounded,
    accent: Vx.lime,
  ),
  WeeklyChallengeDef(
    id: 'move-150',
    title: 'Move 150',
    description: 'Log 150 active minutes this week.',
    metric: AchievementMetric.weeklyMinutes,
    target: 150,
    xp: 140,
    icon: Icons.timer_rounded,
    accent: Vx.cyan,
  ),
  WeeklyChallengeDef(
    id: 'strength-2',
    title: 'Strength Standard',
    description: 'Complete 2 strength sessions this week.',
    metric: AchievementMetric.strengthSessions,
    target: 2,
    xp: 100,
    icon: Icons.fitness_center_rounded,
    accent: Vx.violet,
  ),
  WeeklyChallengeDef(
    id: 'torch-1200',
    title: 'Calorie Torch',
    description: 'Burn an estimated 1,200 kcal this week.',
    metric: AchievementMetric.weeklyCalories,
    target: 1200,
    xp: 110,
    icon: Icons.local_fire_department_rounded,
    accent: Vx.ember,
  ),
];

/// Baseline personal records for a new athlete (metric units).
List<PersonalRecord> defaultPersonalRecords(DateTime now) {
  DateTime weeksAgo(int weeks) => now.subtract(Duration(days: weeks * 7));
  PersonalRecord build(String id, String exercise, String unit, List<double> values) {
    const weeks = [10, 8, 6, 4, 2, 0];
    return PersonalRecord(
      id: id,
      exercise: exercise,
      unit: unit,
      history: [
        for (var i = 0; i < values.length; i++)
          PrPoint(date: weeksAgo(weeks[weeks.length - values.length + i]), value: values[i]),
      ],
    );
  }

  return [
    build('pr-bench', 'Bench Press', 'kg', [62.5, 65, 67.5, 70, 72.5]),
    build('pr-squat', 'Back Squat', 'kg', [90, 95, 97.5, 102.5, 105]),
    build('pr-deadlift', 'Deadlift', 'kg', [110, 117.5, 122.5, 130, 132.5]),
    build('pr-press', 'Overhead Press', 'kg', [40, 42.5, 42.5, 45, 47.5]),
    build('pr-pullup', 'Pull-Up', 'reps', [6, 7, 9, 10, 12]),
  ];
}

class SampleData {
  const SampleData({
    required this.sessions,
    required this.restDays,
    required this.stepsLog,
    required this.bodyEntries,
  });

  final List<WorkoutSession> sessions;
  final Set<String> restDays;
  final Map<String, int> stepsLog;
  final List<BodyEntry> bodyEntries;
}

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Generates a realistic four-week training history so analytics and the home
/// dashboard feel alive from the first launch. All entries are flagged as
/// sample data and clearly labelled in the UI.
SampleData buildSampleData({
  required UserProfile profile,
  required List<Workout> library,
  DateTime? reference,
}) {
  final now = reference ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  final daysPerWeek = profile.weeklyGoalDays.clamp(3, 6);
  const patterns = <int, Set<int>>{
    3: {0, 2, 5},
    4: {0, 2, 4, 6},
    5: {0, 1, 2, 4, 6},
    6: {0, 1, 2, 3, 4, 5},
  };
  final pattern = patterns[daysPerWeek] ?? patterns[4]!;

  final goalCategories = <WorkoutCategory>{
    for (final g in profile.goals) ...g.categories,
    ...profile.preferredWorkouts,
  };

  final allowedLevels = switch (profile.experience) {
    ExperienceLevel.beginner => {ExperienceLevel.beginner, ExperienceLevel.intermediate},
    ExperienceLevel.intermediate => {ExperienceLevel.intermediate, ExperienceLevel.beginner},
    ExperienceLevel.advanced => {ExperienceLevel.advanced, ExperienceLevel.intermediate},
  };

  final pool = library
      .where((w) => w.id != 'steel-core-15' && allowedLevels.contains(w.level))
      .toList()
    ..sort((a, b) {
      final aScore = (goalCategories.contains(a.category) ? 0 : 1);
      final bScore = (goalCategories.contains(b.category) ? 0 : 1);
      if (aScore != bScore) return aScore.compareTo(bScore);
      return a.id.compareTo(b.id);
    });
  final fallbackPool = pool.isEmpty ? library.where((w) => w.id != 'steel-core-15').toList() : pool;

  final sessions = <WorkoutSession>[];
  final restDays = <String>{};
  final restWeekday = pattern.reduce((a, b) => a < b ? a : b);
  final restWeekday2 = (restWeekday + (daysPerWeek == 3 ? 2 : 3)) % 7;

  var sessionOrdinal = 0;
  for (var offset = 27; offset >= 0; offset--) {
    final day = today.subtract(Duration(days: offset));
    final key = dayKey(day);
    final isSessionDay = pattern.contains(offset % 7);
    if (!isSessionDay) {
      if (offset <= 11) restDays.add(key);
      continue;
    }

    Workout workout;
    if (offset == 0) {
      workout = library.firstWhere(
        (w) => w.id == 'steel-core-15',
        orElse: () => fallbackPool.isNotEmpty ? fallbackPool.first : library.first,
      );
    } else {
      final candidates = fallbackPool.isEmpty ? library : fallbackPool;
      workout = candidates[(sessionOrdinal * 5 + offset) % candidates.length];
    }

    final seed = (offset * 37 + sessionOrdinal * 13) % 100;
    final ratio = offset == 0 ? 0.9 : 0.78 + seed / 500.0; // 0.78 – 0.98
    final durationSeconds = ((workout.durationMinutes * ratio * 60).round()) + (seed % 7) * 12;
    final calories = (workout.estCalories * ratio).round();
    final minuteJitter = (seed * 7) % 25;

    DateTime completedAt;
    if (offset == 0) {
      final earlier = now.subtract(const Duration(hours: 2, minutes: 20));
      completedAt = earlier.year == today.year && earlier.month == today.month && earlier.day == today.day
          ? earlier
          : today.add(const Duration(minutes: 5));
    } else if (fieldDay(day, restWeekday2 + 2)) {
      completedAt = DateTime(day.year, day.month, day.day, 7, 10 + minuteJitter);
    } else {
      completedAt = DateTime(day.year, day.month, day.day, 18, 20 + minuteJitter);
    }
    if (completedAt.isAfter(now)) {
      completedAt = now.subtract(const Duration(minutes: 30));
    }

    final sets = workout.totalSets;
    sessions.add(
      WorkoutSession(
        id: 'sample-$key-$sessionOrdinal',
        workoutId: workout.id,
        title: workout.title,
        category: workout.category,
        cover: workout.cover,
        completedAt: completedAt,
        durationSeconds: durationSeconds,
        caloriesEstimate: calories,
        exercisesCompleted: workout.exerciseCount,
        exercisesTotal: workout.exerciseCount,
        setsCompleted: sets,
        setsTotal: sets,
        xpEarned: 40 + sets * 5 + (calories / 10).round() + 60,
        isSample: true,
      ),
    );
    sessionOrdinal++;
  }

  // Manually logged steps for the last seven days (sample values).
  final stepsBase = [3120, 7420, 6890, 8460, 5230, 7810, 6240];
  final stepsLog = <String, int>{
    for (var i = 0; i < 7; i++) dayKey(today.subtract(Duration(days: i))): stepsBase[i],
  };

  // Body check-ins trending toward the current weight.
  final goalDirection = profile.goals.contains(FitnessGoal.loseFat)
      ? -1.0
      : profile.goals.contains(FitnessGoal.buildMuscle)
          ? 1.0
          : 0.0;
  final weightNow = profile.weightKg;
  final weeks = [8, 6, 4, 2, 1, 0];
  final offsetsKg = [goalDirection * 2.6, goalDirection * 2.0, goalDirection * 1.4, goalDirection * 0.8, goalDirection * 0.3, 0.0];
  final bodyEntries = <BodyEntry>[];
  for (var i = 0; i < weeks.length; i++) {
    final weight = double.parse((weightNow - offsetsKg[i]).toStringAsFixed(1));
    final date = i == 0 ? today : DateTime(today.year, today.month, today.day - weeks[i] * 7, 7, 30);
    bodyEntries.add(
      BodyEntry(
        id: 'sample-body-${dayKey(date)}',
        date: date,
        weightKg: weight,
        bodyFatPct: double.parse((18.5 - i * 0.35 + (goalDirection > 0 ? 1.5 : 0)).toStringAsFixed(1)),
        chestCm: double.parse((profile.heightCm * 0.56 + (weight - 70) * 0.35 + i * (goalDirection > 0 ? -0.2 : 0.25)).toStringAsFixed(1)),
        waistCm: double.parse((profile.heightCm * 0.44 + (weight - 70) * 0.6 - offsetKgGoal(goalDirection) * (5 - i) * 0.25).toStringAsFixed(1)),
        hipsCm: double.parse((profile.heightCm * 0.54 + (weight - 70) * 0.4).toStringAsFixed(1)),
        armCm: double.parse((profile.heightCm * 0.2 + (weight - 70) * 0.12 + i * (goalDirection > 0 ? -0.08 : 0.05)).toStringAsFixed(1)),
        thighCm: double.parse((profile.heightCm * 0.32 + (weight - 70) * 0.18 + i * (goalDirection > 0 ? -0.1 : 0.08)).toStringAsFixed(1)),
        isSample: true,
      ),
    );
  }

  return SampleData(
    sessions: sessions,
    restDays: restDays,
    stepsLog: stepsLog,
    bodyEntries: bodyEntries,
  );
}

double offsetKgGoal(double direction) => direction == 0 ? 0.1 : direction.abs();

/// Deterministic flag so some sample sessions land in the early morning.
bool fieldDay(DateTime day, int seed) {
  final epochDay = day.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  return (epochDay + seed) % 3 == 0 || day.weekday == DateTime.saturday;
}
