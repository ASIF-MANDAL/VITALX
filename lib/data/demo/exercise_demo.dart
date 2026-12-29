import '../models/enums.dart';
import 'anatomy.dart';
import 'pose.dart';

/// Broad movement families used to organise the trainer library.
enum DemoCategory {
  lowerBody('Lower Body', 'Squat, hinge, lunge and calf patterns'),
  upperBody('Upper Body', 'Push, pull and shoulder patterns'),
  core('Core', 'Bracing, rotation and anti-extension'),
  fullBody('Full Body', 'Conditioning and compound lifts');

  const DemoCategory(this.label, this.subtitle);

  final String label;
  final String subtitle;
}

/// Camera presets available for a demonstration.
enum DemoCamera {
  front('Front'),
  threeQuarter('3/4 View'),
  side('Side');

  const DemoCamera(this.label);

  final String label;

  /// Orbit angle around the vertical axis, in degrees.
  double get yaw => switch (this) {
        DemoCamera.front => 0,
        DemoCamera.threeQuarter => 38,
        DemoCamera.side => 90,
      };
}

/// Equipment drawn by the trainer renderer around the rig.
enum DemoProp { mat, dumbbells, barbell, barbellBack, kettlebell, bench }

/// Timing curves available to keyframes.
enum DemoEasing { linear, easeIn, easeOut, easeInOut, overshoot }

/// One keyframe of an exercise loop.
class DemoKeyframe {
  const DemoKeyframe({
    required this.label,
    required this.cue,
    required this.pose,
    required this.moveMs,
    this.holdMs = 0,
    this.easing = DemoEasing.easeInOut,
  });

  /// Short phase name shown on the stage, e.g. "Lowering".
  final String label;

  /// Spoken instruction for this phase.
  final String cue;

  final Pose pose;

  /// Time to travel from the previous keyframe into this one.
  final int moveMs;

  /// Time to pause in this position before moving on.
  final int holdMs;

  final DemoEasing easing;

  int get durationMs => moveMs + holdMs;
}

class DemoAnimation {
  const DemoAnimation({required this.keyframes, this.loop = true});

  final List<DemoKeyframe> keyframes;
  final bool loop;

  /// Total duration of one full cycle, including the opening hold.
  int get cycleMs {
    if (keyframes.isEmpty) return 0;
    var total = keyframes.first.holdMs;
    for (var i = 1; i < keyframes.length; i++) {
      total += keyframes[i].moveMs + keyframes[i].holdMs;
    }
    return total;
  }
}

/// Recommended starting prescription for an exercise.
class DemoSetup {
  const DemoSetup({
    required this.sets,
    required this.reps,
    required this.restSeconds,
    this.unit = 'reps',
    this.note,
  });

  final int sets;
  final int reps;
  final int restSeconds;

  /// `reps` or `sec` (timed holds).
  final String unit;
  final String? note;

  bool get isTimed => unit == 'sec';

  String get targetLabel => isTimed ? '$reps sec' : '$reps reps';

  DemoSetup clamped() {
    return copyWith(
      sets: sets.clamp(1, 8),
      reps: isTimed ? reps.clamp(10, 180) : reps.clamp(1, 50),
      restSeconds: restSeconds.clamp(0, 300),
    );
  }

  DemoSetup copyWith({int? sets, int? reps, int? restSeconds, String? unit, String? note}) {
    return DemoSetup(
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      restSeconds: restSeconds ?? this.restSeconds,
      unit: unit ?? this.unit,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'sets': sets,
        'reps': reps,
        'rest': restSeconds,
        'unit': unit,
      };

  static DemoSetup? fromJson(dynamic raw, {String? fallbackUnit, String? note}) {
    if (raw is! Map) return null;
    final rawSets = raw['sets'];
    final rawReps = raw['reps'];
    final rawRest = raw['rest'];
    if (rawSets is! num || rawReps is! num || rawRest is! num) return null;
    if (!rawSets.isFinite || !rawReps.isFinite || !rawRest.isFinite) return null;
    final unit = raw['unit'] is String ? raw['unit'] as String : (fallbackUnit ?? 'reps');
    return DemoSetup(
      sets: rawSets.toInt(),
      reps: rawReps.toInt(),
      restSeconds: rawRest.toInt(),
      unit: unit == 'sec' ? 'sec' : 'reps',
      note: note,
    ).clamped();
  }

  @override
  bool operator ==(Object other) =>
      other is DemoSetup &&
      other.sets == sets &&
      other.reps == reps &&
      other.restSeconds == restSeconds &&
      other.unit == unit;

  @override
  int get hashCode => Object.hash(sets, reps, restSeconds, unit);
}

/// A structured instruction step, e.g. "Starting Position" or "Movement".
class InstructionStep {
  const InstructionStep({required this.label, required this.detail, required this.voice});

  final String label;
  final String detail;

  /// Spoken version of the cue, written for the ear rather than the eye.
  final String voice;
}

/// Recognisable form faults, each with a visual fault pose in the renderer.
enum FaultKind {
  kneeCave,
  heelLift,
  forwardLean,
  shallowDepth,
  roundedBack,
  hipSag,
  hipRise,
  elbowFlare,
  shoulderShrug,
  swinging,
  halfRep,
  neckStrain,
  footPosition,
  kneeOverToe,
  earlyArmBend,
  saggingCore,
  lockedKnees,
  wristBend,
  lossOfControl,
  kneeBend,
}

/// A common mistake with a correction and a visual fault illustration.
class CommonMistake {
  const CommonMistake({
    required this.title,
    required this.detail,
    required this.correction,
    required this.fault,
    this.baseFrame = 1,
    this.camera,
  });

  final String title;
  final String detail;
  final String correction;
  final FaultKind fault;

  /// Index of the keyframe the fault pose is derived from.
  final int baseFrame;

  /// Camera override for the fault diagram (defaults to the demo's default).
  final DemoCamera? camera;
}

/// Everything needed to teach, demonstrate and coach one exercise.
class ExerciseDemo {
  const ExerciseDemo({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.level,
    required this.equipment,
    required this.exerciseIds,
    required this.muscles,
    required this.instructions,
    required this.breathing,
    required this.tempo,
    required this.coachCues,
    required this.mistakes,
    required this.easier,
    required this.harder,
    required this.setup,
    required this.animation,
    required this.cameras,
    required this.defaultCamera,
    required this.props,
    required this.voiceIntro,
    this.isUnilateral = false,
  });

  final String id;
  final String title;
  final String summary;
  final DemoCategory category;
  final ExperienceLevel level;
  final List<Equipment> equipment;

  /// Seed exercise ids this demonstration powers. The first entry is the
  /// primary exercise used for practice sessions.
  final List<String> exerciseIds;

  final MuscleMap muscles;
  final List<InstructionStep> instructions;
  final String breathing;
  final String tempo;
  final List<String> coachCues;
  final List<CommonMistake> mistakes;
  final String easier;
  final String harder;
  final DemoSetup setup;
  final DemoAnimation animation;
  final List<DemoCamera> cameras;
  final DemoCamera defaultCamera;
  final Set<DemoProp> props;

  /// Spoken introduction played at the start of a coached workout set.
  final String voiceIntro;

  /// True when the prescription applies per side (lunges, side plank…).
  final bool isUnilateral;

  String get primaryExerciseId => exerciseIds.first;

  String get prescriptionLabel {
    final base = '${setup.sets} × ${setup.targetLabel}';
    return isUnilateral ? '$base / side' : base;
  }
}

/// Maps a list of raw seed ids to demo ids for fast lookup.
Map<String, String> buildExerciseDemoIndex(Iterable<ExerciseDemo> demos) {
  final index = <String, String>{};
  for (final demo in demos) {
    for (final exerciseId in demo.exerciseIds) {
      index[exerciseId] = demo.id;
    }
  }
  return index;
}
