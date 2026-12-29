import 'enums.dart';
import 'exercise.dart';

class Workout {
  const Workout({
    required this.id,
    required this.title,
    required this.tagline,
    required this.description,
    required this.category,
    required this.level,
    required this.durationMinutes,
    required this.estCalories,
    required this.muscles,
    required this.equipment,
    required this.exercises,
    required this.cover,
    this.tag = '',
    this.isFeatured = false,
    this.isCustom = false,
    this.createdAt,
  });

  final String id;
  final String title;
  final String tagline;
  final String description;
  final WorkoutCategory category;
  final ExperienceLevel level;
  final int durationMinutes;

  /// Estimated energy expenditure for a typical session. This is a model-based
  /// estimate, not a measurement from a heart-rate sensor.
  final int estCalories;
  final List<MuscleGroup> muscles;
  final List<Equipment> equipment;
  final List<WorkoutExercise> exercises;
  final String cover;
  final String tag;
  final bool isFeatured;
  final bool isCustom;
  final DateTime? createdAt;

  int get exerciseCount => exercises.length;
  int get totalSets => exercises.fold(0, (sum, e) => sum + e.sets);
  int get restSecondsTotal => exercises.fold(0, (sum, e) => sum + e.restSeconds * (e.sets - 1));

  /// Rough XP reward for completing the full session.
  int get baseXp => 40 + totalSets * 5 + (estCalories / 10).round() + 60;

  String get difficultyLabel => level.label;

  Workout copyWith({
    String? id,
    String? title,
    String? tagline,
    String? description,
    WorkoutCategory? category,
    ExperienceLevel? level,
    int? durationMinutes,
    int? estCalories,
    List<MuscleGroup>? muscles,
    List<Equipment>? equipment,
    List<WorkoutExercise>? exercises,
    String? cover,
    String? tag,
    bool? isFeatured,
    bool? isCustom,
    DateTime? createdAt,
  }) {
    return Workout(
      id: id ?? this.id,
      title: title ?? this.title,
      tagline: tagline ?? this.tagline,
      description: description ?? this.description,
      category: category ?? this.category,
      level: level ?? this.level,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      estCalories: estCalories ?? this.estCalories,
      muscles: muscles ?? this.muscles,
      equipment: equipment ?? this.equipment,
      exercises: exercises ?? this.exercises,
      cover: cover ?? this.cover,
      tag: tag ?? this.tag,
      isFeatured: isFeatured ?? this.isFeatured,
      isCustom: isCustom ?? this.isCustom,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'tagline': tagline,
        'description': description,
        'category': category.name,
        'level': level.name,
        'durationMinutes': durationMinutes,
        'estCalories': estCalories,
        'muscles': muscles.map((m) => m.name).toList(),
        'equipment': equipment.map((e) => e.name).toList(),
        'exercises': exercises.map((e) => e.toJson()).toList(),
        'cover': cover,
        'tag': tag,
        'isFeatured': isFeatured,
        'isCustom': isCustom,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Custom workout',
      tagline: json['tagline'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: WorkoutCategory.values.firstWhere(
        (v) => v.name == json['category'],
        orElse: () => WorkoutCategory.fullBody,
      ),
      level: ExperienceLevel.values.firstWhere(
        (v) => v.name == json['level'],
        orElse: () => ExperienceLevel.beginner,
      ),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 20,
      estCalories: (json['estCalories'] as num?)?.toInt() ?? 150,
      muscles: _musclesFrom(json['muscles']),
      equipment: _equipmentFrom(json['equipment']),
      exercises: (json['exercises'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => WorkoutExercise.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      cover: json['cover'] as String? ?? 'assets/images/img_dumbbells_floor.jpg',
      tag: json['tag'] as String? ?? '',
      isFeatured: json['isFeatured'] as bool? ?? false,
      isCustom: json['isCustom'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }

  static List<MuscleGroup> _musclesFrom(dynamic raw) {
    if (raw is! List) return const [MuscleGroup.core];
    return raw
        .map((m) => MuscleGroup.values.firstWhere(
              (v) => v.name == m.toString(),
              orElse: () => MuscleGroup.core,
            ))
        .toList();
  }

  static List<Equipment> _equipmentFrom(dynamic raw) {
    if (raw is! List) return const [Equipment.bodyweight];
    return raw
        .map((m) => Equipment.values.firstWhere(
              (v) => v.name == m.toString(),
              orElse: () => Equipment.bodyweight,
            ))
        .toList();
  }
}
