import 'exercise_demo.dart';

/// The phase of a demo animation at a point in time.
class DemoPhase {
  const DemoPhase({
    required this.index,
    required this.label,
    required this.cue,
    required this.holding,
    required this.total,
  });

  /// Index into [DemoAnimation.keyframes].
  final int index;
  final String label;
  final String cue;

  /// True while paused in the keyframe's hold window, false while travelling.
  final bool holding;
  final int total;

  bool get isFirst => index == 0;

  @override
  bool operator ==(Object other) =>
      other is DemoPhase &&
      other.index == index &&
      other.holding == holding &&
      other.total == total;

  @override
  int get hashCode => Object.hash(index, holding, total);
}

/// Start timestamp (ms) at which keyframe [index] begins to be approached.
double demoPhaseStartMs(DemoAnimation animation, int index) {
  final keyframes = animation.keyframes;
  if (keyframes.isEmpty || index <= 0) return 0;
  var t = keyframes.first.holdMs.toDouble();
  for (var i = 1; i <= index && i < keyframes.length; i++) {
    if (i == index) return t;
    t += keyframes[i].moveMs + keyframes[i].holdMs;
  }
  return t;
}

/// Resolves which keyframe / hold is active at [ms] within the loop.
DemoPhase demoPhaseAt(DemoAnimation animation, double ms) {
  final keyframes = animation.keyframes;
  if (keyframes.isEmpty) {
    return const DemoPhase(index: 0, label: '', cue: '', holding: true, total: 0);
  }
  final cycle = animation.cycleMs;
  var t = cycle > 0 ? ms % cycle : 0.0;
  if (t < 0) t += cycle;
  if (t < keyframes.first.holdMs) {
    return DemoPhase(
      index: 0,
      label: keyframes.first.label,
      cue: keyframes.first.cue,
      holding: true,
      total: keyframes.length,
    );
  }
  t -= keyframes.first.holdMs;
  for (var i = 1; i < keyframes.length; i++) {
    final kf = keyframes[i];
    if (t < kf.moveMs) {
      return DemoPhase(index: i, label: kf.label, cue: kf.cue, holding: false, total: keyframes.length);
    }
    t -= kf.moveMs;
    if (t < kf.holdMs) {
      return DemoPhase(index: i, label: kf.label, cue: kf.cue, holding: true, total: keyframes.length);
    }
    t -= kf.holdMs;
  }
  final last = keyframes.last;
  return DemoPhase(
    index: keyframes.length - 1,
    label: last.label,
    cue: last.cue,
    holding: true,
    total: keyframes.length,
  );
}
