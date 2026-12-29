import 'dart:math' as math;

import 'enums.dart';

class UserProfile {
  const UserProfile({
    required this.onboardingComplete,
    required this.name,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.experience,
    required this.goals,
    required this.preferredWorkouts,
    required this.equipment,
    required this.weeklyGoalDays,
    required this.dailyCalorieGoal,
    required this.dailyMinutesGoal,
    required this.dailyStepsGoal,
    required this.units,
    required this.theme,
    required this.notifications,
    required this.reminderTime,
    required this.privateProfile,
    required this.shareStats,
    required this.analytics,
    required this.createdAt,
  });

  final bool onboardingComplete;
  final String name;
  final int age;
  final double heightCm;
  final double weightKg;
  final ExperienceLevel experience;
  final List<FitnessGoal> goals;
  final List<WorkoutCategory> preferredWorkouts;
  final List<Equipment> equipment;
  final int weeklyGoalDays;
  final int dailyCalorieGoal;
  final int dailyMinutesGoal;
  final int dailyStepsGoal;
  final UnitSystem units;
  final ThemePref theme;

  /// Keys: workoutReminders, achievementAlerts, weeklyReport, restDayNudges.
  final Map<String, bool> notifications;

  /// 24h `HH:mm` preferred training time.
  final String reminderTime;
  final bool privateProfile;
  final bool shareStats;
  final bool analytics;
  final DateTime createdAt;

  factory UserProfile.initial() {
    final now = DateTime.now();
    return UserProfile(
      onboardingComplete: false,
      name: '',
      age: 27,
      heightCm: 175,
      weightKg: 74,
      experience: ExperienceLevel.beginner,
      goals: const [FitnessGoal.generalFitness],
      preferredWorkouts: const [],
      equipment: const [Equipment.bodyweight, Equipment.dumbbells],
      weeklyGoalDays: 4,
      dailyCalorieGoal: 500,
      dailyMinutesGoal: 40,
      dailyStepsGoal: 8000,
      units: UnitSystem.metric,
      theme: ThemePref.dark,
      notifications: const {
        'workoutReminders': true,
        'achievementAlerts': true,
        'weeklyReport': true,
        'restDayNudges': false,
      },
      reminderTime: '18:00',
      privateProfile: true,
      shareStats: false,
      analytics: false,
      createdAt: now,
    );
  }

  double get bmi {
    final h = heightCm / 100.0;
    if (h <= 0) return 0;
    return weightKg / (h * h);
  }

  String get bmiCategory {
    final v = bmi;
    if (v < 18.5) return 'Underweight';
    if (v < 25) return 'Healthy range';
    if (v < 30) return 'Overweight';
    return 'Obese range';
  }

  /// Height formatted for the active unit system.
  String heightLabel(UnitSystem system) {
    if (system == UnitSystem.imperial) {
      final totalInches = heightCm / 2.54;
      final feet = totalInches ~/ 12;
      final inches = (totalInches % 12).round();
      return '$feet\'${inches.toString().padLeft(2, '0')}"';
    }
    return '${heightCm.round()} cm';
  }

  String weightLabel(UnitSystem system) {
    if (system == UnitSystem.imperial) {
      return '${(weightKg * 2.20462).toStringAsFixed(1)} lb';
    }
    return weightKg >= 100 ? '${weightKg.round()} kg' : '${weightKg.toStringAsFixed(1)} kg';
  }

  UserProfile copyWith({
    bool? onboardingComplete,
    String? name,
    int? age,
    double? heightCm,
    double? weightKg,
    ExperienceLevel? experience,
    List<FitnessGoal>? goals,
    List<WorkoutCategory>? preferredWorkouts,
    List<Equipment>? equipment,
    int? weeklyGoalDays,
    int? dailyCalorieGoal,
    int? dailyMinutesGoal,
    int? dailyStepsGoal,
    UnitSystem? units,
    ThemePref? theme,
    Map<String, bool>? notifications,
    String? reminderTime,
    bool? privateProfile,
    bool? shareStats,
    bool? analytics,
    DateTime? createdAt,
  }) {
    return UserProfile(
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      name: name ?? this.name,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      experience: experience ?? this.experience,
      goals: goals ?? this.goals,
      preferredWorkouts: preferredWorkouts ?? this.preferredWorkouts,
      equipment: equipment ?? this.equipment,
      weeklyGoalDays: weeklyGoalDays ?? this.weeklyGoalDays,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      dailyMinutesGoal: dailyMinutesGoal ?? this.dailyMinutesGoal,
      dailyStepsGoal: dailyStepsGoal ?? this.dailyStepsGoal,
      units: units ?? this.units,
      theme: theme ?? this.theme,
      notifications: notifications ?? this.notifications,
      reminderTime: reminderTime ?? this.reminderTime,
      privateProfile: privateProfile ?? this.privateProfile,
      shareStats: shareStats ?? this.shareStats,
      analytics: analytics ?? this.analytics,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'onboardingComplete': onboardingComplete,
        'name': name,
        'age': age,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'experience': experience.name,
        'goals': goals.map((g) => g.name).toList(),
        'preferredWorkouts': preferredWorkouts.map((w) => w.name).toList(),
        'equipment': equipment.map((e) => e.name).toList(),
        'weeklyGoalDays': weeklyGoalDays,
        'dailyCalorieGoal': dailyCalorieGoal,
        'dailyMinutesGoal': dailyMinutesGoal,
        'dailyStepsGoal': dailyStepsGoal,
        'units': units.name,
        'theme': theme.name,
        'notifications': notifications,
        'reminderTime': reminderTime,
        'privateProfile': privateProfile,
        'shareStats': shareStats,
        'analytics': analytics,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final base = UserProfile.initial();
    List<T> parseList<T extends Enum>(List<T> values, dynamic raw, List<T> fallback) {
      if (raw is! List) return fallback;
      final out = <T>[];
      for (final item in raw) {
        for (final v in values) {
          if (v.name == item.toString() && !out.contains(v)) out.add(v);
        }
      }
      return out.isEmpty ? fallback : out;
    }

    final rawNotifications = json['notifications'];
    final notifications = <String, bool>{...base.notifications};
    if (rawNotifications is Map) {
      rawNotifications.forEach((key, value) {
        if (value is bool) notifications[key.toString()] = value;
      });
    }

    return UserProfile(
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
      name: json['name'] as String? ?? base.name,
      age: (json['age'] as num?)?.toInt() ?? base.age,
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? base.heightCm,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? base.weightKg,
      experience: ExperienceLevel.values.firstWhere(
        (v) => v.name == json['experience'],
        orElse: () => base.experience,
      ),
      goals: parseList(FitnessGoal.values, json['goals'], base.goals),
      preferredWorkouts: parseList(WorkoutCategory.values, json['preferredWorkouts'], const []),
      equipment: parseList(Equipment.values, json['equipment'], base.equipment),
      weeklyGoalDays: (json['weeklyGoalDays'] as num?)?.toInt() ?? base.weeklyGoalDays,
      dailyCalorieGoal: (json['dailyCalorieGoal'] as num?)?.toInt() ?? base.dailyCalorieGoal,
      dailyMinutesGoal: (json['dailyMinutesGoal'] as num?)?.toInt() ?? base.dailyMinutesGoal,
      dailyStepsGoal: (json['dailyStepsGoal'] as num?)?.toInt() ?? base.dailyStepsGoal,
      units: UnitSystem.values.firstWhere(
        (v) => v.name == json['units'],
        orElse: () => base.units,
      ),
      theme: ThemePref.values.firstWhere(
        (v) => v.name == json['theme'],
        orElse: () => base.theme,
      ),
      notifications: notifications,
      reminderTime: json['reminderTime'] as String? ?? base.reminderTime,
      privateProfile: json['privateProfile'] as bool? ?? base.privateProfile,
      shareStats: json['shareStats'] as bool? ?? base.shareStats,
      analytics: json['analytics'] as bool? ?? base.analytics,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? base.createdAt,
    );
  }

  /// Personalised targets derived from the onboarding answers.
  static Map<String, int> deriveTargets({
    required double weightKg,
    required ExperienceLevel experience,
    required List<FitnessGoal> goals,
    required int weeklyGoalDays,
  }) {
    final minutes = switch (experience) {
      ExperienceLevel.beginner => 30,
      ExperienceLevel.intermediate => 45,
      ExperienceLevel.advanced => 60,
    };
    var calorieGoal = (weightKg * 6.5).round();
    if (goals.contains(FitnessGoal.loseFat) || goals.contains(FitnessGoal.endurance)) {
      calorieGoal += 120;
    }
    if (goals.contains(FitnessGoal.flexibility) && goals.length == 1) {
      calorieGoal = (weightKg * 3.5).round();
    }
    calorieGoal = ((calorieGoal / 10).round() * 10).clamp(200, 900);
    final steps = goals.contains(FitnessGoal.loseFat) ? 10000 : 8000;
    return {
      'minutes': minutes,
      'calories': calorieGoal,
      'steps': steps,
      'weeklyDays': math.max(2, weeklyGoalDays),
    };
  }
}
