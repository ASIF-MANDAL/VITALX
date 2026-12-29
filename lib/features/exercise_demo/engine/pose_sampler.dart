import 'dart:math' as math;

import '../../../data/demo/exercise_demo.dart';
import '../../../data/demo/pose.dart';

/// A single evaluated moment of an exercise animation.
class PoseSample {
  const PoseSample({
    required this.pose,
    required this.keyframeIndex,
    required this.phaseProgress,
    required this.holding,
    required this.cycleProgress,
    required this.cycleMs,
  });

  final Pose pose;

  /// Index of the keyframe the animation is currently moving into or holding.
  final int keyframeIndex;

  /// 0..1 progress through the current keyframe's move (or hold).
  final double phaseProgress;

  /// True while paused at [keyframeIndex].
  final bool holding;

  /// 0..1 progress through the whole loop.
  final double cycleProgress;

  final int cycleMs;

  DemoKeyframe keyframe(DemoAnimation animation) =>
      animation.keyframes[keyframeIndex.clamp(0, animation.keyframes.length - 1)];
}

/// Easing curves applied to the movement between two keyframes.
double applyDemoEasing(DemoEasing easing, double t) {
  final x = t.clamp(0.0, 1.0).toDouble();
  switch (easing) {
    case DemoEasing.linear:
      return x;
    case DemoEasing.easeIn:
      return x * x;
    case DemoEasing.easeOut:
      return 1 - (1 - x) * (1 - x);
    case DemoEasing.easeInOut:
      return x < 0.5 ? 2 * x * x : 1 - math.pow(-2 * x + 2, 2) / 2;
    case DemoEasing.overshoot:
      const c1 = 1.70158;
      const c3 = c1 + 1;
      return 1 + c3 * math.pow(x - 1, 3) + c1 * math.pow(x - 1, 2);
  }
}

/// Evaluates the animation at [timeMs] (already scaled by playback speed).
///
/// The first keyframe is the starting position; it is held for its [holdMs]
/// and each following keyframe moves in over [moveMs] then holds for [holdMs].
/// Looping animations are authored so the final keyframe matches the first.
PoseSample sampleDemoAnimation(DemoAnimation animation, double timeMs) {
  final frames = animation.keyframes;
  final total = animation.cycleMs;
  if (frames.isEmpty || total <= 0) {
    return PoseSample(
      pose: Pose.standing,
      keyframeIndex: 0,
      phaseProgress: 0,
      holding: true,
      cycleProgress: 0,
      cycleMs: 1,
    );
  }
  final clampedTime = animation.loop ? timeMs % total : timeMs.clamp(0.0, total.toDouble());
  final cycleProgress = (clampedTime / total).clamp(0.0, 1.0).toDouble();

  var t = clampedTime;
  final first = frames.first;
  if (first.holdMs > 0 && t < first.holdMs) {
    return PoseSample(
      pose: first.pose,
      keyframeIndex: 0,
      phaseProgress: t / first.holdMs,
      holding: true,
      cycleProgress: cycleProgress,
      cycleMs: total,
    );
  }
  t -= first.holdMs;

  for (var i = 1; i < frames.length; i++) {
    final frame = frames[i];
    if (frame.moveMs > 0 && t < frame.moveMs) {
      final raw = t / frame.moveMs;
      final eased = applyDemoEasing(frame.easing, raw);
      return PoseSample(
        pose: Pose.lerp(frames[i - 1].pose, frame.pose, eased),
        keyframeIndex: i,
        phaseProgress: raw,
        holding: false,
        cycleProgress: cycleProgress,
        cycleMs: total,
      );
    }
    t -= frame.moveMs;
    if (frame.holdMs > 0 && t < frame.holdMs) {
      return PoseSample(
        pose: frame.pose,
        keyframeIndex: i,
        phaseProgress: t / frame.holdMs,
        holding: true,
        cycleProgress: cycleProgress,
        cycleMs: total,
      );
    }
    t -= frame.holdMs;
  }

  return PoseSample(
    pose: frames.last.pose,
    keyframeIndex: frames.length - 1,
    phaseProgress: 1,
    holding: true,
    cycleProgress: cycleProgress,
    cycleMs: total,
  );
}

/// A labelled segment of the loop, used to draw the phase timeline.
class TimelineSegment {
  const TimelineSegment({required this.keyframeIndex, required this.label, required this.startMs, required this.moveMs, required this.holdMs});

  final int keyframeIndex;
  final String label;
  final int startMs;
  final int moveMs;
  final int holdMs;

  int get endMs => startMs + moveMs + holdMs;
}

/// Start time of every keyframe segment within one cycle.
List<TimelineSegment> buildTimeline(DemoAnimation animation) {
  final frames = animation.keyframes;
  if (frames.isEmpty) return const [];
  final segments = <TimelineSegment>[];
  var cursor = 0;
  segments.add(
    TimelineSegment(
      keyframeIndex: 0,
      label: frames.first.label,
      startMs: 0,
      moveMs: 0,
      holdMs: frames.first.holdMs,
    ),
  );
  cursor += frames.first.holdMs;
  for (var i = 1; i < frames.length; i++) {
    final f = frames[i];
    segments.add(
      TimelineSegment(
        keyframeIndex: i,
        label: f.label,
        startMs: cursor,
        moveMs: f.moveMs,
        holdMs: f.holdMs,
      ),
    );
    cursor += f.moveMs + f.holdMs;
  }
  return segments;
}
