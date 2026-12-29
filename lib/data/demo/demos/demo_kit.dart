import '../exercise_demo.dart';
import '../pose.dart';

/// Tiny authoring helpers that keep the demo files focused on coaching
/// content and body positions.

DemoKeyframe kf(
  String label,
  String cue,
  Pose pose,
  int moveMs, {
  int holdMs = 0,
  DemoEasing easing = DemoEasing.easeInOut,
}) {
  return DemoKeyframe(
    label: label,
    cue: cue,
    pose: pose,
    moveMs: moveMs,
    holdMs: holdMs,
    easing: easing,
  );
}

InstructionStep step(String label, String detail, String voice) {
  return InstructionStep(label: label, detail: detail, voice: voice);
}

CommonMistake mistake(
  String title,
  String detail,
  String correction,
  FaultKind fault, {
  int baseFrame = 1,
  DemoCamera? camera,
}) {
  return CommonMistake(
    title: title,
    detail: detail,
    correction: correction,
    fault: fault,
    baseFrame: baseFrame,
    camera: camera,
  );
}
