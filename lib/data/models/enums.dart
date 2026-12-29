import 'package:flutter/material.dart';

enum FitnessGoal {
  buildMuscle(
    'Build muscle',
    'Sculpt lean mass with progressive resistance.',
    Icons.fitness_center_rounded,
  ),
  loseFat(
    'Lose fat',
    'Burn energy and sharpen your conditioning.',
    Icons.local_fire_department_rounded,
  ),
  gainStrength(
    'Gain strength',
    'Move heavier and master the big lifts.',
    Icons.bolt_rounded,
  ),
  endurance(
    'Endurance',
    'Raise your engine and go the distance.',
    Icons.favorite_rounded,
  ),
  flexibility(
    'Flexibility',
    'Move better, recover faster, feel lighter.',
    Icons.self_improvement_rounded,
  ),
  generalFitness(
    'General fitness',
    'Feel stronger and healthier every day.',
    Icons.verified_user_rounded,
  );

  const FitnessGoal(this.label, this.description, this.icon);
  final String label;
  final String description;
  final IconData icon;

  List<WorkoutCategory> get categories => switch (this) {
        FitnessGoal.buildMuscle => const [WorkoutCategory.muscleBuilding, WorkoutCategory.strength, WorkoutCategory.fullBody],
        FitnessGoal.loseFat => const [WorkoutCategory.fatLoss, WorkoutCategory.hiit, WorkoutCategory.cardio, WorkoutCategory.fullBody],
        FitnessGoal.gainStrength => const [WorkoutCategory.strength, WorkoutCategory.fullBody, WorkoutCategory.muscleBuilding],
        FitnessGoal.endurance => const [WorkoutCategory.cardio, WorkoutCategory.hiit, WorkoutCategory.fullBody],
        FitnessGoal.flexibility => const [WorkoutCategory.yoga, WorkoutCategory.flexibility],
        FitnessGoal.generalFitness => const [WorkoutCategory.fullBody, WorkoutCategory.core, WorkoutCategory.cardio, WorkoutCategory.beginner],
      };
}

enum ExperienceLevel {
  beginner(
    'Beginner',
    'New to training or returning after a break.',
    Icons.signal_cellular_alt_1_bar_rounded,
  ),
  intermediate(
    'Intermediate',
    'Training consistently for 6+ months.',
    Icons.signal_cellular_alt_2_bar_rounded,
  ),
  advanced(
    'Advanced',
    'Years of structured, intense training.',
    Icons.signal_cellular_alt_rounded,
  );

  const ExperienceLevel(this.label, this.description, this.icon);
  final String label;
  final String description;
  final IconData icon;

  int get rank => index;
}

enum Equipment {
  bodyweight('Bodyweight', 'No equipment', Icons.accessibility_new_rounded),
  dumbbells('Dumbbells', 'Dumbbells', Icons.fitness_center_rounded),
  barbell('Barbell', 'Barbell', Icons.straighten_rounded),
  kettlebell('Kettlebell', 'Kettlebell', Icons.sports_gymnastics_rounded),
  resistanceBands('Resistance bands', 'Bands', Icons.waves_rounded),
  pullUpBar('Pull-up bar', 'Pull-up bar', Icons.horizontal_rule_rounded),
  bench('Bench', 'Bench', Icons.weekend_rounded),
  gymAccess('Full gym', 'Gym access', Icons.apartment_rounded),
  mat('Exercise mat', 'Mat', Icons.crop_portrait_rounded),
  jumpRope('Jump rope', 'Jump rope', Icons.sync_rounded);

  const Equipment(this.label, this.shortLabel, this.icon);
  final String label;
  final String shortLabel;
  final IconData icon;
}

enum WorkoutCategory {
  strength('Strength Training', 'Strength', Icons.fitness_center_rounded),
  muscleBuilding('Muscle Building', 'Muscle', Icons.sports_martial_arts_rounded),
  fatLoss('Fat Loss', 'Fat Loss', Icons.local_fire_department_rounded),
  cardio('Cardio', 'Cardio', Icons.monitor_heart_rounded),
  hiit('HIIT', 'HIIT', Icons.bolt_rounded),
  yoga('Yoga', 'Yoga', Icons.self_improvement_rounded),
  core('Core Training', 'Core', Icons.adjust_rounded),
  fullBody('Full Body', 'Full Body', Icons.accessibility_new_rounded),
  flexibility('Flexibility', 'Flexibility', Icons.spa_rounded),
  beginner('Beginner Workouts', 'Beginner', Icons.flag_rounded);

  const WorkoutCategory(this.label, this.shortLabel, this.icon);
  final String label;
  final String shortLabel;
  final IconData icon;
}

enum MuscleGroup {
  chest('Chest', true, false),
  back('Back', false, true),
  shoulders('Shoulders', true, true),
  biceps('Biceps', true, false),
  triceps('Triceps', false, true),
  forearms('Forearms', true, true),
  core('Core', true, false),
  glutes('Glutes', false, true),
  quads('Quads', true, false),
  hamstrings('Hamstrings', false, true),
  calves('Calves', false, true),
  cardio('Cardio', false, false),
  mobility('Mobility', false, false);

  const MuscleGroup(this.label, this.onFront, this.onBack);
  final String label;
  final bool onFront;
  final bool onBack;
}

enum UnitSystem {
  metric('Metric (kg, cm)'),
  imperial('Imperial (lb, ft)');

  const UnitSystem(this.label);
  final String label;
}

enum ThemePref {
  dark('Dark', Icons.dark_mode_rounded),
  light('Light', Icons.light_mode_rounded),
  system('System', Icons.brightness_auto_rounded);

  const ThemePref(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum DurationBucket {
  any('Any length'),
  short('Under 20 min'),
  medium('20–35 min'),
  long('35+ min');

  const DurationBucket(this.label);
  final String label;

  bool matches(int minutes) => switch (this) {
        DurationBucket.any => true,
        DurationBucket.short => minutes < 20,
        DurationBucket.medium => minutes >= 20 && minutes <= 35,
        DurationBucket.long => minutes > 35,
      };
}

enum ChallengeMetric {
  workouts('workouts'),
  minutes('active minutes'),
  calories('calories'),
  strength('strength sessions'),
  activeDays('active days');

  const ChallengeMetric(this.unit);
  final String unit;
}
