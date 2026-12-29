import 'enums.dart';

/// A completed (or sample) training session.
class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.workoutId,
    required this.title,
    required this.category,
    required this.cover,
    required this.completedAt,
    required this.durationSeconds,
    required this.caloriesEstimate,
    required this.exercisesCompleted,
    required this.exercisesTotal,
    required this.setsCompleted,
    required this.setsTotal,
    required this.xpEarned,
    this.isSample = false,
  });

  final String id;
  final String workoutId;
  final String title;
  final WorkoutCategory category;
  final String cover;
  final DateTime completedAt;
  final int durationSeconds;

  /// Model-based calorie estimate (never a sensor measurement).
  final int caloriesEstimate;
  final int exercisesCompleted;
  final int exercisesTotal;
  final int setsCompleted;
  final int setsTotal;
  final int xpEarned;

  /// Demo history supplied so analytics can be explored from day one.
  final bool isSample;

  double get durationMinutes => durationSeconds / 60.0;
  bool get isFullSession => exercisesCompleted >= exercisesTotal && setsTotal > 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'workoutId': workoutId,
        'title': title,
        'category': category.name,
        'cover': cover,
        'completedAt': completedAt.toIso8601String(),
        'durationSeconds': durationSeconds,
        'caloriesEstimate': caloriesEstimate,
        'exercisesCompleted': exercisesCompleted,
        'exercisesTotal': exercisesTotal,
        'setsCompleted': setsCompleted,
        'setsTotal': setsTotal,
        'xpEarned': xpEarned,
        'isSample': isSample,
      };

  factory WorkoutSession.fromJson(Map<String, dynamic> json) {
    return WorkoutSession(
      id: json['id'] as String? ?? '',
      workoutId: json['workoutId'] as String? ?? '',
      title: json['title'] as String? ?? 'Workout',
      category: WorkoutCategory.values.firstWhere(
        (v) => v.name == json['category'],
        orElse: () => WorkoutCategory.fullBody,
      ),
      cover: json['cover'] as String? ?? '',
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ?? DateTime.now(),
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      caloriesEstimate: (json['caloriesEstimate'] as num?)?.toInt() ?? 0,
      exercisesCompleted: (json['exercisesCompleted'] as num?)?.toInt() ?? 0,
      exercisesTotal: (json['exercisesTotal'] as num?)?.toInt() ?? 0,
      setsCompleted: (json['setsCompleted'] as num?)?.toInt() ?? 0,
      setsTotal: (json['setsTotal'] as num?)?.toInt() ?? 0,
      xpEarned: (json['xpEarned'] as num?)?.toInt() ?? 0,
      isSample: json['isSample'] as bool? ?? false,
    );
  }
}
