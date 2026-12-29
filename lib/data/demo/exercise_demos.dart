import 'demos/core_demos.dart';
import 'demos/full_body_demos.dart';
import 'demos/lower_body_demos.dart';
import 'demos/upper_body_demos.dart';
import 'exercise_demo.dart';

/// The complete guided-trainer library, in display order.
final List<ExerciseDemo> exerciseDemos = <ExerciseDemo>[
  ...lowerBodyDemos,
  ...upperBodyDemos,
  ...coreDemos,
  ...fullBodyDemos,
];

/// Seed exercise id -> demo id.
final Map<String, String> exerciseDemoIndex = buildExerciseDemoIndex(exerciseDemos);

/// Demo id -> demo.
final Map<String, ExerciseDemo> exerciseDemoById = <String, ExerciseDemo>{
  for (final demo in exerciseDemos) demo.id: demo,
};

/// Resolves a demo from either a seed exercise id or a demo id.
ExerciseDemo? demoForExercise(String id) {
  final demoId = exerciseDemoIndex[id] ?? id;
  return exerciseDemoById[demoId];
}
