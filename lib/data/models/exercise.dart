import 'enums.dart';

/// A single movement in the VITALX exercise database.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.muscles,
    required this.equipment,
    required this.image,
    required this.steps,
    required this.tip,
    this.met = 5.0,
  });

  final String id;
  final String name;
  final List<MuscleGroup> muscles;
  final List<Equipment> equipment;

  /// Asset path relative to the project root (e.g. `assets/images/...`).
  final String image;
  final List<String> steps;
  final String tip;

  /// Metabolic equivalent, used only for estimated energy expenditure.
  final double met;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'muscles': muscles.map((m) => m.name).toList(),
        'equipment': equipment.map((e) => e.name).toList(),
        'image': image,
        'steps': steps,
        'tip': tip,
        'met': met,
      };

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Exercise',
      muscles: _musclesFrom(json['muscles']),
      equipment: _equipmentFrom(json['equipment']),
      image: json['image'] as String? ?? 'assets/images/img_dumbbell_row.jpg',
      steps: (json['steps'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      tip: json['tip'] as String? ?? '',
      met: (json['met'] as num?)?.toDouble() ?? 5.0,
    );
  }

  static List<MuscleGroup> _musclesFrom(dynamic raw) {
    if (raw is! List || raw.isEmpty) return const [MuscleGroup.core];
    return raw
        .map((m) => MuscleGroup.values.firstWhere(
              (v) => v.name == m.toString(),
              orElse: () => MuscleGroup.core,
            ))
        .toList();
  }

  static List<Equipment> _equipmentFrom(dynamic raw) {
    if (raw is! List || raw.isEmpty) return const [Equipment.bodyweight];
    return raw
        .map((m) => Equipment.values.firstWhere(
              (v) => v.name == m.toString(),
              orElse: () => Equipment.bodyweight,
            ))
        .toList();
  }
}

/// Prescription of an exercise inside a workout.
class WorkoutExercise {
  const WorkoutExercise({
    required this.exerciseId,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    this.note,
  });

  final String exerciseId;
  final int sets;

  /// Free-form target, e.g. `12`, `8–10`, `40 sec`.
  final String reps;
  final int restSeconds;
  final String? note;

  WorkoutExercise copyWith({int? sets, String? reps, int? restSeconds, String? note}) {
    return WorkoutExercise(
      exerciseId: exerciseId,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      restSeconds: restSeconds ?? this.restSeconds,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'sets': sets,
        'reps': reps,
        'restSeconds': restSeconds,
        'note': note,
      };

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) {
    return WorkoutExercise(
      exerciseId: json['exerciseId'] as String? ?? '',
      sets: (json['sets'] as num?)?.toInt() ?? 3,
      reps: json['reps'] as String? ?? '10',
      restSeconds: (json['restSeconds'] as num?)?.toInt() ?? 45,
      note: json['note'] as String?,
    );
  }
}
