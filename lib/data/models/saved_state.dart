import '../demo/demo_prefs.dart';
import 'workout.dart';

class PrPoint {
  const PrPoint({required this.date, required this.value});
  final DateTime date;
  final double value;

  Map<String, dynamic> toJson() => {'date': date.toIso8601String(), 'value': value};
  factory PrPoint.fromJson(Map<String, dynamic> json) => PrPoint(
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        value: (json['value'] as num?)?.toDouble() ?? 0,
      );
}

/// A manually logged personal record with its progression history.
class PersonalRecord {
  const PersonalRecord({
    required this.id,
    required this.exercise,
    required this.unit,
    required this.history,
  });

  final String id;
  final String exercise;

  /// `kg` or `reps` (unit is stored in metric; UI converts for display).
  final String unit;
  final List<PrPoint> history;

  double get value => history.isEmpty ? 0 : history.last.value;
  DateTime? get achievedAt => history.isEmpty ? null : history.last.date;

  PersonalRecord copyWith({List<PrPoint>? history}) => PersonalRecord(
        id: id,
        exercise: exercise,
        unit: unit,
        history: history ?? this.history,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'exercise': exercise,
        'unit': unit,
        'history': history.map((p) => p.toJson()).toList(),
      };

  factory PersonalRecord.fromJson(Map<String, dynamic> json) => PersonalRecord(
        id: json['id'] as String? ?? '',
        exercise: json['exercise'] as String? ?? 'Lift',
        unit: json['unit'] as String? ?? 'kg',
        history: (json['history'] as List? ?? const [])
            .whereType<Map>()
            .map((e) => PrPoint.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

/// Everything the user curates or unlocks outside of sessions and body entries.
class SavedState {
  const SavedState({
    required this.savedWorkoutIds,
    required this.favoriteExerciseIds,
    required this.customWorkouts,
    required this.restDays,
    required this.stepsLog,
    required this.claimedChallenges,
    required this.unlockedAchievements,
    required this.bonusXp,
    required this.prs,
    required this.sampleSeeded,
    this.demoPrefs = const DemoPrefs(),
  });

  final Set<String> savedWorkoutIds;
  final Set<String> favoriteExerciseIds;
  final List<Workout> customWorkouts;

  /// Day keys (`yyyy-MM-dd`) marked as intentional recovery days.
  final Set<String> restDays;

  /// Manually logged daily steps keyed by `yyyy-MM-dd`.
  final Map<String, int> stepsLog;

  /// `${weekKey}:${challengeId}` keys already claimed.
  final Set<String> claimedChallenges;

  /// Achievement id -> unlock timestamp.
  final Map<String, DateTime> unlockedAchievements;
  final int bonusXp;
  final List<PersonalRecord> prs;
  final bool sampleSeeded;
  final DemoPrefs demoPrefs;

  factory SavedState.initial() => const SavedState(
        savedWorkoutIds: {},
        favoriteExerciseIds: {},
        customWorkouts: [],
        restDays: {},
        stepsLog: {},
        claimedChallenges: {},
        unlockedAchievements: {},
        bonusXp: 0,
        prs: [],
        sampleSeeded: false,
      );

  SavedState copyWith({
    Set<String>? savedWorkoutIds,
    Set<String>? favoriteExerciseIds,
    List<Workout>? customWorkouts,
    Set<String>? restDays,
    Map<String, int>? stepsLog,
    Set<String>? claimedChallenges,
    Map<String, DateTime>? unlockedAchievements,
    int? bonusXp,
    List<PersonalRecord>? prs,
    bool? sampleSeeded,
    DemoPrefs? demoPrefs,
  }) {
    return SavedState(
      savedWorkoutIds: savedWorkoutIds ?? this.savedWorkoutIds,
      favoriteExerciseIds: favoriteExerciseIds ?? this.favoriteExerciseIds,
      customWorkouts: customWorkouts ?? this.customWorkouts,
      restDays: restDays ?? this.restDays,
      stepsLog: stepsLog ?? this.stepsLog,
      claimedChallenges: claimedChallenges ?? this.claimedChallenges,
      unlockedAchievements: unlockedAchievements ?? this.unlockedAchievements,
      bonusXp: bonusXp ?? this.bonusXp,
      prs: prs ?? this.prs,
      sampleSeeded: sampleSeeded ?? this.sampleSeeded,
      demoPrefs: demoPrefs ?? this.demoPrefs,
    );
  }

  Map<String, dynamic> toJson() => {
        'savedWorkoutIds': savedWorkoutIds.toList(),
        'favoriteExerciseIds': favoriteExerciseIds.toList(),
        'customWorkouts': customWorkouts.map((w) => w.toJson()).toList(),
        'restDays': restDays.toList(),
        'stepsLog': stepsLog,
        'claimedChallenges': claimedChallenges.toList(),
        'unlockedAchievements':
            unlockedAchievements.map((k, v) => MapEntry(k, v.toIso8601String())),
        'bonusXp': bonusXp,
        'prs': prs.map((p) => p.toJson()).toList(),
        'sampleSeeded': sampleSeeded,
        'demoPrefs': demoPrefs.toJson(),
      };

  factory SavedState.fromJson(Map<String, dynamic> json) {
    final base = SavedState.initial();
    return SavedState(
      savedWorkoutIds: (json['savedWorkoutIds'] as List? ?? const []).map((e) => e.toString()).toSet(),
      favoriteExerciseIds:
          (json['favoriteExerciseIds'] as List? ?? const []).map((e) => e.toString()).toSet(),
      customWorkouts: (json['customWorkouts'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => Workout.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      restDays: (json['restDays'] as List? ?? const []).map((e) => e.toString()).toSet(),
      stepsLog: (json['stepsLog'] as Map? ?? const {}).map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
      claimedChallenges:
          (json['claimedChallenges'] as List? ?? const []).map((e) => e.toString()).toSet(),
      unlockedAchievements: (json['unlockedAchievements'] as Map? ?? const {}).map(
        (k, v) => MapEntry(k.toString(), DateTime.tryParse(v.toString()) ?? DateTime.now()),
      ),
      bonusXp: (json['bonusXp'] as num?)?.toInt() ?? base.bonusXp,
      prs: (json['prs'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => PersonalRecord.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      sampleSeeded: json['sampleSeeded'] as bool? ?? base.sampleSeeded,
      demoPrefs: DemoPrefs.fromJson(json['demoPrefs']),
    );
  }
}
