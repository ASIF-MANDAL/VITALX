import '../../data/models/enums.dart';
import '../../data/models/saved_state.dart';
import '../../data/models/user_profile.dart';
import '../../data/models/workout.dart';
import '../../data/models/workout_session.dart';
import '../../data/seed/seed_gamification.dart' show dayKey;

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime startOfWeek(DateTime d) {
  final day = dateOnly(d);
  return day.subtract(Duration(days: day.weekday - 1));
}

class DayActivity {
  const DayActivity({
    required this.day,
    required this.seconds,
    required this.calories,
    required this.sessions,
    required this.rest,
  });

  final DateTime day;
  final int seconds;
  final int calories;
  final int sessions;
  final bool rest;

  int get minutes => (seconds / 60).round();
}

/// Aggregated, purely derived training statistics. Nothing here is stored —
/// every number comes from completed sessions, goals and manual logs.
class FitnessStats {
  const FitnessStats({
    required this.totalWorkouts,
    required this.totalSeconds,
    required this.totalMinutes,
    required this.totalCalories,
    required this.currentStreak,
    required this.bestStreak,
    required this.avgDurationSeconds,
    required this.sessionsThisWeek,
    required this.weeklySeconds,
    required this.weeklyCalories,
    required this.weeklyMinutes,
    required this.weeklyStrengthSessions,
    required this.activeDaysThisWeek,
    required this.todaySeconds,
    required this.todayCalories,
    required this.todaySessions,
    required this.todaySteps,
    required this.last7,
    required this.last30,
    required this.categoryCounts,
    required this.categoryMinutes,
    required this.activeDays,
    required this.earliestSession,
  });

  final int totalWorkouts;
  final int totalSeconds;
  final int totalMinutes;
  final int totalCalories;
  final int currentStreak;
  final int bestStreak;
  final double avgDurationSeconds;
  final int sessionsThisWeek;
  final int weeklySeconds;
  final int weeklyCalories;
  final int weeklyMinutes;
  final int weeklyStrengthSessions;
  final int activeDaysThisWeek;
  final int todaySeconds;
  final int todayCalories;
  final int todaySessions;
  final int todaySteps;

  /// Seven entries, oldest first; the last entry is today.
  final List<DayActivity> last7;

  /// Thirty entries, oldest first; the last entry is today.
  final List<DayActivity> last30;
  final Map<WorkoutCategory, int> categoryCounts;
  final Map<WorkoutCategory, int> categoryMinutes;
  final int activeDays;
  final DateTime? earliestSession;

  double get avgDurationMinutes => avgDurationSeconds / 60.0;

  double weekProgress(int goalDays) => goalDays <= 0 ? 0 : (sessionsThisWeek / goalDays).clamp(0.0, 1.0);
}

FitnessStats computeStats({
  required List<WorkoutSession> sessions,
  required SavedState saved,
  required UserProfile profile,
  DateTime? reference,
}) {
  final now = reference ?? DateTime.now();
  final today = dateOnly(now);
  final weekStart = startOfWeek(today);
  final weekEnd = weekStart.add(const Duration(days: 7));

  final byDay = <String, List<WorkoutSession>>{};
  for (final s in sessions) {
    byDay.putIfAbsent(dayKey(s.completedAt), () => []).add(s);
  }

  var totalSeconds = 0;
  var totalCalories = 0;
  final categoryCounts = <WorkoutCategory, int>{};
  final categoryMinutes = <WorkoutCategory, int>{};
  DateTime? earliest;
  for (final s in sessions) {
    totalSeconds += s.durationSeconds;
    totalCalories += s.caloriesEstimate;
    categoryCounts[s.category] = (categoryCounts[s.category] ?? 0) + 1;
    categoryMinutes[s.category] = (categoryMinutes[s.category] ?? 0) + (s.durationSeconds / 60).round();
    if (earliest == null || s.completedAt.isBefore(earliest)) earliest = s.completedAt;
  }

  var weekSessions = 0;
  var weekSeconds = 0;
  var weekCalories = 0;
  var weekStrength = 0;
  final weekDays = <String>{};
  var todaySeconds = 0;
  var todayCalories = 0;
  var todaySessions = 0;

  for (final s in sessions) {
    final day = dateOnly(s.completedAt);
    if (!day.isBefore(weekStart) && day.isBefore(weekEnd)) {
      weekSessions++;
      weekSeconds += s.durationSeconds;
      weekCalories += s.caloriesEstimate;
      weekDays.add(dayKey(day));
      if (s.category == WorkoutCategory.strength ||
          s.category == WorkoutCategory.muscleBuilding ||
          s.category == WorkoutCategory.fullBody) {
        weekStrength++;
      }
    }
    if (day == today) {
      todaySeconds += s.durationSeconds;
      todayCalories += s.caloriesEstimate;
      todaySessions++;
    }
  }

  DayActivity activityFor(DateTime day) {
    final key = dayKey(day);
    final list = byDay[key] ?? const <WorkoutSession>[];
    var secs = 0;
    var cals = 0;
    for (final s in list) {
      secs += s.durationSeconds;
      cals += s.caloriesEstimate;
    }
    return DayActivity(
      day: day,
      seconds: secs,
      calories: cals,
      sessions: list.length,
      rest: saved.restDays.contains(key),
    );
  }

  final last7 = [for (var i = 6; i >= 0; i--) activityFor(today.subtract(Duration(days: i)))];
  final last30 = [for (var i = 29; i >= 0; i--) activityFor(today.subtract(Duration(days: i)))];

  // Active day = at least one session or a day explicitly marked as rest.
  bool isActive(DateTime day) {
    final key = dayKey(day);
    return byDay.containsKey(key) || saved.restDays.contains(key);
  }

  // Current streak: every consecutive active day ending today. If today has no
  // activity yet, the streak is still alive from yesterday until midnight.
  var currentStreak = 0;
  var cursor = today;
  if (!isActive(cursor)) cursor = today.subtract(const Duration(days: 1));
  while (isActive(cursor)) {
    currentStreak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  // Best streak across all recorded active days.
  final activeDaySet = <DateTime>{
    for (final s in sessions) dateOnly(s.completedAt),
    for (final key in saved.restDays)
      if (DateTime.tryParse(key) != null) dateOnly(DateTime.parse(key)),
  };
  final sortedDays = activeDaySet.where((d) => !d.isAfter(today)).toList()..sort();
  var bestStreak = 0;
  var run = 0;
  DateTime? previous;
  for (final day in sortedDays) {
    if (previous != null && day.difference(previous).inDays == 1) {
      run++;
    } else {
      run = 1;
    }
    if (run > bestStreak) bestStreak = run;
    previous = day;
  }
  if (currentStreak > bestStreak) bestStreak = currentStreak;

  return FitnessStats(
    totalWorkouts: sessions.length,
    totalSeconds: totalSeconds,
    totalMinutes: (totalSeconds / 60).round(),
    totalCalories: totalCalories,
    currentStreak: currentStreak,
    bestStreak: bestStreak,
    avgDurationSeconds: sessions.isEmpty ? 0 : totalSeconds / sessions.length,
    sessionsThisWeek: weekSessions,
    weeklySeconds: weekSeconds,
    weeklyCalories: weekCalories,
    weeklyMinutes: (weekSeconds / 60).round(),
    weeklyStrengthSessions: weekStrength,
    activeDaysThisWeek: weekDays.length,
    todaySeconds: todaySeconds,
    todayCalories: todayCalories,
    todaySessions: todaySessions,
    todaySteps: saved.stepsLog[dayKey(today)] ?? 0,
    last7: last7,
    last30: last30,
    categoryCounts: categoryCounts,
    categoryMinutes: categoryMinutes,
    activeDays: activeDaySet.length,
    earliestSession: earliest,
  );
}

/// Personalised ranking of the library based on goals, preferences, level and
/// available equipment. Deterministic so the dashboard is stable between loads.
List<Workout> recommendWorkouts({
  required UserProfile profile,
  required List<Workout> library,
  int limit = 8,
}) {
  final goalCategories = <WorkoutCategory>{
    for (final g in profile.goals) ...g.categories,
  };
  final favCategories = profile.preferredWorkouts.toSet();
  final owned = profile.equipment.toSet();
  final scored = <(Workout, double)>[];

  for (final w in library) {
    var score = 0.0;
    if (favCategories.contains(w.category)) score += 3.2;
    if (goalCategories.contains(w.category)) score += 2.4;

    final diff = (w.level.index - profile.experience.index).abs();
    if (diff == 0) {
      score += 1.6;
    } else if (diff == 1) {
      score += 0.4;
    } else {
      score -= 2.6;
    }
    if (profile.experience == ExperienceLevel.beginner && w.level == ExperienceLevel.advanced) {
      score -= 2.0;
    }

    final required = w.equipment.where((e) => e != Equipment.bodyweight).toSet();
    final missing = required.difference(owned).length;
    score += missing == 0 ? 1.8 : -1.2 * missing;
    if (required.every((e) => e == Equipment.bodyweight || e == Equipment.mat) &&
        !owned.contains(Equipment.mat)) {
      score += 0.6; // Mat-free floor work is still accessible.
    }

    if (w.isFeatured) score += 0.7;
    if (w.tag == 'STAFF PICK') score += 0.3;
    // Tiny deterministic tie-breaker.
    score += (w.id.hashCode.abs() % 100) / 1000.0;
    scored.add((w, score));
  }

  scored.sort((a, b) {
    final byScore = b.$2.compareTo(a.$2);
    return byScore != 0 ? byScore : a.$1.id.compareTo(b.$1.id);
  });

  return scored.take(limit).map((e) => e.$1).toList();
}

/// Friendly motivational line that reacts to progress.
String motivationFor({required FitnessStats stats, required DateTime now, required String name}) {
  if (stats.todaySessions > 0) {
    return 'Session logged. That is how momentum is built.';
  }
  if (now.hour < 12) return 'A strong morning sets the tone for everything.';
  if (now.hour < 18) return 'One session is all it takes to shift your day.';
  return 'Finish the day with a win you can feel tomorrow.';
}

String shortMotivation(FitnessStats stats) {
  final n = stats.currentStreak;
  if (n >= 7) return '$n-day streak. Keep the fire alive.';
  if (n >= 2) return '$n days strong. Do not break the chain.';
  return 'Your next level starts with one session.';
}
