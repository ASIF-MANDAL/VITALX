import 'exercise_demo.dart';

/// Speaking pace presets for the coach voice. Values map to `flutter_tts`
/// speech rates (0.5 is the platform default).
enum VoicePace {
  slow('Slow', 0.38),
  normal('Normal', 0.48),
  fast('Fast', 0.58);

  const VoicePace(this.label, this.rate);

  final String label;
  final double rate;

  static VoicePace fromName(String? name) {
    for (final pace in VoicePace.values) {
      if (pace.name == name) return pace;
    }
    return VoicePace.normal;
  }
}

/// User preferences for the guided exercise demonstrations and coach voice.
class DemoPrefs {
  const DemoPrefs({
    this.voiceEnabled = true,
    this.voicePace = VoicePace.normal,
    this.voiceInWorkout = true,
    this.animationSpeed = 1.0,
    this.cameras = const {},
    this.setups = const {},
  });

  static const List<double> speedOptions = [0.5, 1.0, 1.5];

  final bool voiceEnabled;
  final VoicePace voicePace;

  /// Whether the coach speaks exercise intros and cues during active workouts.
  final bool voiceInWorkout;

  /// Playback speed of the trainer animation (0.5x, 1x, 1.5x).
  final double animationSpeed;

  /// Last selected camera per demo id.
  final Map<String, String> cameras;

  /// Per-demo prescription overrides keyed by demo id.
  final Map<String, DemoSetup> setups;

  static double clampSpeed(double value) {
    if (value <= 0.6) return 0.5;
    if (value >= 1.25) return 1.5;
    return 1.0;
  }

  /// Resolves the camera to show for [demo], falling back to its default.
  DemoCamera cameraFor(ExerciseDemo demo) {
    final raw = cameras[demo.id];
    for (final camera in demo.cameras) {
      if (camera.name == raw) return camera;
    }
    return demo.defaultCamera;
  }

  /// Resolves the prescription for [demo], falling back to its authored setup.
  DemoSetup setupFor(ExerciseDemo demo) {
    final custom = setups[demo.id];
    if (custom == null) return demo.setup;
    return custom
        .copyWith(unit: demo.setup.unit, note: demo.setup.note)
        .clamped();
  }

  DemoPrefs copyWith({
    bool? voiceEnabled,
    VoicePace? voicePace,
    bool? voiceInWorkout,
    double? animationSpeed,
    Map<String, String>? cameras,
    Map<String, DemoSetup>? setups,
  }) {
    return DemoPrefs(
      voiceEnabled: voiceEnabled ?? this.voiceEnabled,
      voicePace: voicePace ?? this.voicePace,
      voiceInWorkout: voiceInWorkout ?? this.voiceInWorkout,
      animationSpeed: animationSpeed == null ? this.animationSpeed : clampSpeed(animationSpeed),
      cameras: cameras ?? this.cameras,
      setups: setups ?? this.setups,
    );
  }

  Map<String, dynamic> toJson() => {
        'voiceEnabled': voiceEnabled,
        'voicePace': voicePace.name,
        'voiceInWorkout': voiceInWorkout,
        'animationSpeed': animationSpeed,
        'cameras': cameras,
        'setups': setups.map((key, value) => MapEntry(key, value.toJson())),
      };

  factory DemoPrefs.fromJson(dynamic raw) {
    if (raw is! Map) return const DemoPrefs();
    final cameras = <String, String>{};
    final rawCameras = raw['cameras'];
    if (rawCameras is Map) {
      rawCameras.forEach((key, value) {
        if (value is String && DemoCamera.values.any((c) => c.name == value)) {
          cameras[key.toString()] = value;
        }
      });
    }
    final setups = <String, DemoSetup>{};
    final rawSetups = raw['setups'];
    if (rawSetups is Map) {
      rawSetups.forEach((key, value) {
        final setup = DemoSetup.fromJson(value);
        if (setup != null) setups[key.toString()] = setup;
      });
    }
    final rawSpeed = raw['animationSpeed'];
    final speed = rawSpeed is num && rawSpeed.isFinite ? rawSpeed.toDouble() : 1.0;
    final rawEnabled = raw['voiceEnabled'];
    final rawInWorkout = raw['voiceInWorkout'];
    final rawPace = raw['voicePace'];
    return DemoPrefs(
      voiceEnabled: rawEnabled is bool ? rawEnabled : true,
      voicePace: VoicePace.fromName(rawPace is String ? rawPace : null),
      voiceInWorkout: rawInWorkout is bool ? rawInWorkout : true,
      animationSpeed: clampSpeed(speed),
      cameras: cameras,
      setups: setups,
    );
  }
}
