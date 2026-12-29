import 'package:flutter/material.dart';

/// Metrics an achievement or challenge can be evaluated against.
enum AchievementMetric {
  totalWorkouts,
  currentStreak,
  totalCalories,
  totalMinutes,
  totalXp,
  workoutsThisWeek,
  customWorkouts,
  bodyCheckIns,
  earlyBirdSessions,
  categoryVariety,
  personalRecords,
  strengthSessions,
  activeDaysThisWeek,
  weeklyMinutes,
  weeklyCalories,
}

class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.tier,
    required this.metric,
    required this.threshold,
    required this.xp,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;

  /// 1 = Foundation, 2 = Performance, 3 = Elite.
  final int tier;
  final AchievementMetric metric;
  final double threshold;
  final int xp;

  String get tierLabel => switch (tier) {
        1 => 'Foundation',
        2 => 'Performance',
        _ => 'Elite',
      };
}

class AchievementStatus {
  const AchievementStatus({
    required this.def,
    required this.current,
    required this.unlockedAt,
  });

  final AchievementDef def;
  final double current;
  final DateTime? unlockedAt;

  bool get unlocked => unlockedAt != null;
  double get progress => def.threshold <= 0 ? 0 : (current / def.threshold).clamp(0.0, 1.0);
  double get remaining => (def.threshold - current).clamp(0.0, double.infinity);

  AchievementStatus copyWith({DateTime? unlockedAt}) => AchievementStatus(
        def: def,
        current: current,
        unlockedAt: unlockedAt ?? this.unlockedAt,
      );
}

class WeeklyChallengeDef {
  const WeeklyChallengeDef({
    required this.id,
    required this.title,
    required this.description,
    required this.metric,
    required this.target,
    required this.xp,
    required this.icon,
    required this.accent,
  });

  final String id;
  final String title;
  final String description;
  final AchievementMetric metric;
  final double target;
  final int xp;
  final IconData icon;
  final Color accent;
}

class WeeklyChallengeStatus {
  const WeeklyChallengeStatus({
    required this.def,
    required this.current,
    required this.claimed,
    required this.weekKey,
  });

  final WeeklyChallengeDef def;
  final double current;
  final bool claimed;
  final String weekKey;

  double get progress => (current / def.target).clamp(0.0, 1.0);
  bool get complete => current >= def.target;
  String get claimKey => '$weekKey:${def.id}';
}
