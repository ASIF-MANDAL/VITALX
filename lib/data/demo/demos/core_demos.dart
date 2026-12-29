import '../../models/enums.dart';
import '../anatomy.dart';
import '../exercise_demo.dart';
import '../pose.dart';
import 'demo_kit.dart';

/// Core demonstrations: anti-extension, side bracing, flexion, rotation and
/// conditioning.

// ───────────────────────── Plank ─────────────────────────

const _plankToes = LegPose(forward: 4, out: 6, knee: 4, ankle: 8);

final _highPlank = Pose.both(
  bodyPitch: 82,
  torsoPitch: 2,
  headPitch: -34,
  arms: const ArmPose(forward: 84, out: 16, elbow: 6),
  legs: _plankToes,
  contacts: const {GroundContact.hands, GroundContact.toes},
);

final _forearmPlank = Pose.both(
  bodyPitch: 84,
  torsoPitch: 2,
  headPitch: -38,
  arms: const ArmPose(forward: 86, out: 14, elbow: 90),
  legs: _plankToes,
  contacts: const {GroundContact.forearms, GroundContact.toes},
);

final plankDemo = ExerciseDemo(
  id: 'plank',
  title: 'Forearm Plank',
  summary: 'A full-body isometric hold: elbows under shoulders, body in one long line from head to heels, glutes and abs working together.',
  category: DemoCategory.core,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.bodyweight, Equipment.mat],
  exerciseIds: const ['plank'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.abs, AnatomyMuscle.obliques],
    secondary: [AnatomyMuscle.shoulders, AnatomyMuscle.glutes],
    stabilizers: [AnatomyMuscle.lowerBack, AnatomyMuscle.quads, AnatomyMuscle.upperBack],
  ),
  instructions: [
    step(
      'Starting Position',
      'Start in a high plank with hands under your shoulders. Lower onto your forearms one at a time so your elbows sit directly below your shoulders.',
      'Start in a high plank, then lower onto your forearms so your elbows sit directly below your shoulders.',
    ),
    step(
      'Movement',
      'Extend your legs behind you, tuck your toes and lift your hips until your body forms one straight line. Squeeze your glutes and brace your abs.',
      'Extend your legs behind you and lift your hips until your body forms one straight line. Squeeze your glutes and brace your abs.',
    ),
    step(
      'Bottom Position',
      'Hold the position with forearms flat, elbows under shoulders, hips level and your head in line with your spine.',
      'Hold the plank with elbows under shoulders, hips level and your body in one straight line.',
    ),
    step(
      'Return',
      'Hold for the target time without letting your hips drop, then lower your knees to the mat to finish.',
      'Hold for the target time without letting your hips drop, then lower your knees to finish.',
    ),
    step(
      'Breathing',
      'Breathe slowly and steadily — inhale through your nose for four counts, exhale for four. Never hold your breath.',
      'Breathe slowly and steadily. Inhale for four counts, exhale for four counts, and never hold your breath.',
    ),
  ],
  breathing: 'Slow, steady nasal breaths — four counts in, four counts out.',
  tempo: 'Hold 30–60 seconds with perfect alignment',
  coachCues: const [
    'Push the floor away with your forearms.',
    'Squeeze your glutes and pull your belly button up.',
    'Tuck your chin slightly and look at the floor.',
  ],
  mistakes: [
    mistake(
      'Hips sagging',
      'The belly drops towards the floor and the lower back arches.',
      'Squeeze your glutes and brace your abs hard. If the hips still sag, drop to your knees.',
      FaultKind.hipSag,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Hips too high',
      'The hips pike upwards, taking the load off the abs.',
      'Lower your hips until your body is one straight line from head to heels.',
      FaultKind.hipRise,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Neck straining',
      'The head lifts up to look ahead, straining the neck.',
      'Keep your head neutral with your gaze on the floor slightly ahead of your hands.',
      FaultKind.neckStrain,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Shrugging the shoulders',
      'The shoulders creep towards the ears, collapsing the pose.',
      'Push the floor away and keep your shoulder blades spread across your back.',
      FaultKind.shoulderShrug,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Do the plank from your knees, or with your forearms on a bench.',
  harder: 'Lift one foot off the floor at a time, or extend your arms from the shoulders (a plank walkout).',
  setup: const DemoSetup(sets: 3, reps: 45, restSeconds: 45, unit: 'sec'),
  animation: DemoAnimation(
    keyframes: [
      kf('High plank', 'Hands under shoulders, body in one straight line.', _highPlank, 0, holdMs: 550),
      kf('Forearm plank', 'Lower onto your forearms, elbows under shoulders, glutes tight.', _forearmPlank, 800, holdMs: 1500),
      kf('High plank', 'Press back up to the start without dropping your hips.', _highPlank, 800, holdMs: 100),
    ],
  ),
  cameras: const [DemoCamera.threeQuarter, DemoCamera.side, DemoCamera.front],
  defaultCamera: DemoCamera.threeQuarter,
  props: const {DemoProp.mat},
  voiceIntro: 'Forearm plank. Start in a high plank, then lower onto your forearms with your elbows directly below your shoulders. Squeeze your glutes and brace your abs so your body forms one straight line. Breathe slowly and steadily.',
);

// ───────────────────────── Side Plank ─────────────────────────

final _sidePlankLow = Pose(
  bodyRoll: 73.5,
  torsoRoll: 0,
  headPitch: -4,
  headYaw: 0,
  leftArm: const ArmPose(forward: 4, out: 95, elbow: 90, twist: 0),
  rightArm: const ArmPose(forward: 2, out: 4, elbow: 12),
  leftLeg: const LegPose(forward: 2, out: 0, knee: 3, ankle: 18),
  rightLeg: const LegPose(forward: 4, out: 10, knee: 10, ankle: 18),
  contacts: const {GroundContact.forearms, GroundContact.feet},
);

final _sidePlankUp = _sidePlankLow.copyWith(
  rightArm: const ArmPose(forward: 2, out: 86, elbow: 4),
);

final sidePlankDemo = ExerciseDemo(
  id: 'side-plank',
  title: 'Side Plank',
  summary: 'A lateral core hold on one forearm. Builds the obliques and hip stabilisers that protect your lower back and sharpen your balance.',
  category: DemoCategory.core,
  level: ExperienceLevel.intermediate,
  equipment: const [Equipment.bodyweight, Equipment.mat],
  exerciseIds: const ['sidePlank'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.obliques, AnatomyMuscle.abs],
    secondary: [AnatomyMuscle.shoulders, AnatomyMuscle.glutes],
    stabilizers: [AnatomyMuscle.lats, AnatomyMuscle.lowerBack, AnatomyMuscle.quads],
  ),
  instructions: [
    step(
      'Starting Position',
      'Lie on your left side with your forearm flat on the mat, elbow directly under your shoulder. Stack your feet and rest your top hand on your hip.',
      'Lie on your left side with your forearm on the mat and your elbow directly under your shoulder. Stack your feet.',
    ),
    step(
      'Movement',
      'Press your forearm into the floor and lift your hips until your body forms a straight line from your head to your feet.',
      'Press your forearm into the floor and lift your hips until your body forms a straight line from head to feet.',
    ),
    step(
      'Bottom Position',
      'Squeeze your glutes and raise your top arm towards the ceiling, keeping your chest open and hips high.',
      'At the top, squeeze your glutes, keep your hips high and reach your top arm towards the ceiling.',
    ),
    step(
      'Return',
      'Hold for the target time without dropping your hips, then lower under control and switch sides.',
      'Hold for the target time, then lower under control and switch sides.',
    ),
    step(
      'Breathing',
      'Take slow, steady breaths — inhale as you lift, and keep breathing evenly through the hold.',
      'Breathe slowly and steadily throughout the hold.',
    ),
  ],
  breathing: 'Steady breaths — inhale on the lift, never hold your breath.',
  tempo: 'Hold 20–40 seconds per side',
  coachCues: const [
    'Push the floor away with your bottom forearm.',
    'Lift your bottom hip towards the ceiling.',
    'Imagine your body pressed between two panes of glass.',
  ],
  mistakes: [
    mistake(
      'Hips sagging',
      'The bottom hip drops towards the mat and the waist bends.',
      'Lift your hips higher than feels natural and squeeze your glutes and obliques.',
      FaultKind.saggingCore,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Elbow not under the shoulder',
      'The supporting arm reaches forward or drifts away from vertical, overloading the shoulder.',
      'Stack your elbow directly beneath your shoulder before lifting your hips.',
      FaultKind.elbowFlare,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Shrugging the shoulder',
      'The supporting shoulder climbs towards the ear, pinching the neck.',
      'Press the floor away and keep the shoulder blade pulled down your back.',
      FaultKind.shoulderShrug,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Head dropping',
      'The head hangs towards the floor, breaking the line of the body.',
      'Keep your head in line with your spine and look straight ahead.',
      FaultKind.neckStrain,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Bend your bottom knee and rest it on the floor, or do the side plank from your knee.',
  harder: 'Hold for longer, lift your top leg, or add slow hip dips while keeping your torso square.',
  setup: const DemoSetup(sets: 3, reps: 30, restSeconds: 45, unit: 'sec', note: '30 seconds per side.'),
  animation: DemoAnimation(
    keyframes: [
      kf('Set up', 'Forearm under shoulder, feet stacked, top hand resting along your side.', _sidePlankLow, 0, holdMs: 600),
      kf('Lift and reach', 'Press the floor away, lift your hips and reach your top arm to the ceiling.', _sidePlankUp, 850, holdMs: 1400),
      kf('Lower', 'Lower your hips and top arm under control.', _sidePlankLow, 850, holdMs: 150),
    ],
  ),
  cameras: const [DemoCamera.front, DemoCamera.threeQuarter, DemoCamera.side],
  defaultCamera: DemoCamera.front,
  props: const {DemoProp.mat},
  voiceIntro: 'Side plank. Lie on your side with your forearm on the mat and elbow under your shoulder. Press the floor away and lift your hips until your body forms a straight line, then reach your top arm to the ceiling.',
  isUnilateral: true,
);

// ───────────────────────── Crunch ─────────────────────────

const _crunchLegs = LegPose(forward: 62, out: 11, knee: 112, ankle: 88);

const _crunchHands = ArmPose(forward: 14, out: 72, elbow: 118, twist: 34);

const _crunchDown = Pose(
  bodyPitch: -90,
  headPitch: 4,
  leftArm: _crunchHands,
  rightArm: _crunchHands,
  leftLeg: _crunchLegs,
  rightLeg: _crunchLegs,
  contacts: {GroundContact.glutes, GroundContact.back},
);

const _crunchUp = Pose(
  bodyPitch: -90,
  torsoPitch: 40,
  headPitch: 8,
  leftArm: ArmPose(forward: 26, out: 68, elbow: 122, twist: 34),
  rightArm: ArmPose(forward: 26, out: 68, elbow: 122, twist: 34),
  leftLeg: _crunchLegs,
  rightLeg: _crunchLegs,
  contacts: {GroundContact.glutes},
);

final crunchDemo = ExerciseDemo(
  id: 'crunch',
  title: 'Crunch',
  summary: 'A controlled spinal flexion that targets the abdominals. Curl your ribs towards your pelvis without yanking on your neck or sitting all the way up.',
  category: DemoCategory.core,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.bodyweight, Equipment.mat],
  exerciseIds: const ['crunch'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.abs],
    secondary: [AnatomyMuscle.obliques],
    stabilizers: [AnatomyMuscle.hipFlexors, AnatomyMuscle.lowerBack],
  ),
  instructions: [
    step(
      'Starting Position',
      'Lie on your back with knees bent and feet flat on the floor, hip-width apart. Rest your fingertips lightly behind your head with elbows wide.',
      'Lie on your back with knees bent and feet flat on the floor. Rest your fingertips lightly behind your head.',
    ),
    step(
      'Movement',
      'Exhale and curl your ribs towards your pelvis, lifting your head and shoulder blades off the floor.',
      'Exhale and curl your ribs towards your pelvis, lifting your head and shoulder blades off the floor.',
    ),
    step(
      'Bottom Position',
      'At the top, the shoulder blades clear the floor, the lower back stays pressed down and your chin stays off your chest.',
      'At the top, your shoulder blades clear the floor and your lower back stays pressed down.',
    ),
    step(
      'Return',
      'Lower your shoulders back to the floor under control until your upper back lightly touches, then repeat.',
      'Lower your shoulders back to the mat under control and repeat.',
    ),
    step(
      'Breathing',
      'Exhale as you crunch up and inhale as you lower.',
      'Exhale as you crunch up and inhale as you lower.',
    ),
  ],
  breathing: 'Exhale on the way up, inhale on the way down.',
  tempo: '2 seconds up · 1 second squeeze · 2 seconds down',
  coachCues: const [
    'Lift with your abs, not your neck.',
    'Keep your elbows wide, not wrapped around your ears.',
    'Leave a fist-width gap between chin and chest.',
  ],
  mistakes: [
    mistake(
      'Pulling on the neck',
      'The hands yank the head forward and the chin jams into the chest.',
      'Keep your fingertips light behind your head and let your abs lift your shoulders.',
      FaultKind.neckStrain,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Half crunch',
      'The shoulders barely leave the floor.',
      'Curl until your shoulder blades clear the floor and hold for a second at the top.',
      FaultKind.halfRep,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Using momentum',
      'You rock back and forth and fling your arms and head to get up.',
      'Slow down to a two-second lift and two-second lower, letting the abs do the work.',
      FaultKind.swinging,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Sitting all the way up',
      'The hips lift and the hip flexors take over from the abs.',
      'Keep your lower back on the floor and only lift your shoulder blades.',
      FaultKind.hipRise,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
  ],
  easier: 'Reduce the range and lift only your head and shoulders slightly.',
  harder: 'Pause for two seconds at the top, or hold a light weight on your chest.',
  setup: const DemoSetup(sets: 3, reps: 15, restSeconds: 45),
  animation: DemoAnimation(
    keyframes: [
      kf('Lie back', 'Knees bent, feet flat, fingertips light behind your head.', _crunchDown, 0, holdMs: 550),
      kf('Crunch up', 'Exhale and curl your ribs towards your pelvis.', _crunchUp, 720, holdMs: 380),
      kf('Lower', 'Lower your shoulder blades slowly back to the mat.', _crunchDown, 900, holdMs: 120),
    ],
  ),
  cameras: const [DemoCamera.side, DemoCamera.threeQuarter, DemoCamera.front],
  defaultCamera: DemoCamera.side,
  props: const {DemoProp.mat},
  voiceIntro: 'Crunch. Lie on your back with knees bent and feet flat on the floor. Exhale and curl your ribs towards your pelvis, lifting your shoulder blades off the mat, then lower under control.',
);

// ───────────────────────── Bicycle Crunch ─────────────────────────

const _bikeArms = ArmPose(forward: 24, out: 68, elbow: 120, twist: 34);

final _bikeLeft = Pose(
  bodyPitch: -90,
  torsoPitch: 34,
  torsoYaw: 20,
  headPitch: 8,
  leftArm: _bikeArms,
  rightArm: _bikeArms,
  rightLeg: const LegPose(forward: 96, out: 6, knee: 118, ankle: 78),
  leftLeg: const LegPose(forward: 26, out: 9, knee: 12, ankle: 62),
  contacts: const {GroundContact.glutes},
);

final _bikeRight = _bikeLeft.mirrored().copyWith(
      leftArm: _bikeArms,
      rightArm: _bikeArms,
      contacts: const {GroundContact.glutes},
    );

final bicycleCrunchDemo = ExerciseDemo(
  id: 'bicycle-crunch',
  title: 'Bicycle Crunch',
  summary: 'A rotating crunch where opposite elbow and knee meet over your midline, training the abs and obliques through flexion and rotation at once.',
  category: DemoCategory.core,
  level: ExperienceLevel.intermediate,
  equipment: const [Equipment.bodyweight, Equipment.mat],
  exerciseIds: const ['bicycleCrunch'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.abs, AnatomyMuscle.obliques],
    secondary: [AnatomyMuscle.hipFlexors],
    stabilizers: [AnatomyMuscle.lowerBack, AnatomyMuscle.quads],
  ),
  instructions: [
    step(
      'Starting Position',
      'Lie on your back with fingertips lightly behind your head, knees bent and feet lifted off the floor, shins parallel to the ground.',
      'Lie on your back with fingertips behind your head and your knees bent at ninety degrees, feet lifted off the floor.',
    ),
    step(
      'Movement',
      'Curl your shoulder blades up and rotate your torso so one elbow reaches towards the opposite knee while the other leg extends.',
      'Curl up and rotate your torso so one elbow reaches towards the opposite knee while the other leg extends.',
    ),
    step(
      'Bottom Position',
      'At each rotation, the elbow and knee meet over your midline, the extended leg hovers straight and the lower back stays down.',
      'At each rotation, elbow and opposite knee meet over your midline while the other leg hovers straight.',
    ),
    step(
      'Return',
      'Switch sides in a smooth pedal motion, keeping your shoulders off the floor and your hips steady throughout.',
      'Switch sides in a smooth pedalling motion, keeping your shoulders off the floor.',
    ),
    step(
      'Breathing',
      'Exhale as you rotate and crunch towards each knee, inhale as you switch sides.',
      'Exhale as you rotate towards each knee, inhale as you switch.',
    ),
  ],
  breathing: 'Exhale with each twist, inhale between sides.',
  tempo: 'Slow and controlled — two seconds per side',
  coachCues: const [
    'Rotate from your ribcage, not just your elbows.',
    'Keep your lower back pressed into the mat.',
    'Move slowly — speed kills the burn, not the abs.',
  ],
  mistakes: [
    mistake(
      'Pulling on the neck',
      'The hands pull the head towards the knee instead of the ribs rotating.',
      'Keep the fingertips light and think about bringing your shoulder towards the opposite knee.',
      FaultKind.neckStrain,
      baseFrame: 0,
      camera: DemoCamera.side,
    ),
    mistake(
      'Speeding through reps',
      'Fast, sloppy cycling with little torso rotation.',
      'Slow down so the elbow clearly travels to the knee and pause briefly on each side.',
      FaultKind.halfRep,
      baseFrame: 0,
      camera: DemoCamera.threeQuarter,
    ),
    mistake(
      'Lower back lifting',
      'The lower back arches off the mat as the legs extend.',
      'Keep the lower back pressed down and raise the extended leg a little higher.',
      FaultKind.hipRise,
      baseFrame: 0,
      camera: DemoCamera.side,
    ),
    mistake(
      'Elbows creeping forward',
      'Arms reach forward to pull the torso up instead of rotating.',
      'Keep the elbows wide and rotate your chest so the elbow travels to the knee.',
      FaultKind.swinging,
      baseFrame: 0,
      camera: DemoCamera.threeQuarter,
    ),
  ],
  easier: 'Keep your feet on the floor for the first few reps, or hold the back of your thighs.',
  harder: 'Slow the tempo to three seconds per side, or hold the extended leg a few inches off the floor.',
  setup: const DemoSetup(sets: 3, reps: 20, restSeconds: 45, note: '20 total reps, alternating sides.'),
  animation: DemoAnimation(
    keyframes: [
      kf('Left elbow to right knee', 'Rotate your torso and bring your left elbow towards your right knee.', _bikeLeft, 0, holdMs: 380),
      kf('Switch sides', 'Pedal the legs and rotate your torso through the middle.', _bikeRight, 520, holdMs: 380),
      kf('Return', 'Pedal back to the first side under control.', _bikeLeft, 520, holdMs: 100),
    ],
  ),
  cameras: const [DemoCamera.side, DemoCamera.threeQuarter, DemoCamera.front],
  defaultCamera: DemoCamera.side,
  props: const {DemoProp.mat},
  voiceIntro: 'Bicycle crunch. Lie on your back with knees bent and feet lifted, hands lightly behind your head. Curl up and rotate your torso to bring one elbow towards the opposite knee while extending the other leg. Alternate slowly and smoothly.',
);

// ───────────────────────── Lying Leg Raise ─────────────────────────

const _raiseArms = ArmPose(forward: 0, out: 24, elbow: 8);

Pose _legRaisePose(double forward, double ankle) => Pose(
      bodyPitch: -90,
      headPitch: 4,
      leftArm: _raiseArms,
      rightArm: _raiseArms,
      leftLeg: LegPose(forward: forward, out: 8, knee: 6, ankle: ankle),
      rightLeg: LegPose(forward: forward, out: 8, knee: 6, ankle: ankle),
      contacts: const {GroundContact.glutes, GroundContact.back},
    );

final _legRaiseTop = _legRaisePose(86, 58);
final _legRaiseMid = _legRaisePose(46, 52);
final _legRaiseLow = _legRaisePose(15, 46);

final legRaiseDemo = ExerciseDemo(
  id: 'leg-raise',
  title: 'Lying Leg Raise',
  summary: 'Lower-body control from your abs: lift straight legs to vertical, then lower them slowly without letting your lower back arch off the mat.',
  category: DemoCategory.core,
  level: ExperienceLevel.intermediate,
  equipment: const [Equipment.bodyweight, Equipment.mat],
  exerciseIds: const ['legRaise'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.abs, AnatomyMuscle.hipFlexors],
    secondary: [AnatomyMuscle.quads],
    stabilizers: [AnatomyMuscle.obliques, AnatomyMuscle.lowerBack],
  ),
  instructions: [
    step(
      'Starting Position',
      'Lie on your back with arms resting by your sides and palms down. Press your lower back gently into the mat and brace your abs.',
      'Lie on your back with arms by your sides. Press your lower back into the mat.',
    ),
    step(
      'Movement',
      'Lift your legs up towards the ceiling until they are vertical, keeping them straight and pressed together.',
      'Lift your legs up towards the ceiling, keeping them straight and together.',
    ),
    step(
      'Bottom Position',
      'At the top your legs are vertical over your hips; during the lowering phase your heels hover a few inches above the floor.',
      'At the top your legs are vertical. Lower them until your heels hover just above the floor.',
    ),
    step(
      'Return',
      'Lower your legs slowly as one unit, then lift them again without letting your feet touch down between reps.',
      'Lower your legs slowly as one unit, then lift them again without touching down.',
    ),
    step(
      'Breathing',
      'Exhale as you lift your legs, inhale as you lower them.',
      'Exhale as you lift your legs, inhale as you lower them.',
    ),
  ],
  breathing: 'Exhale on the lift, inhale on the lower.',
  tempo: '2 seconds up · 3 seconds down',
  coachCues: const [
    'Move from the hips, not by swinging your legs.',
    'Keep your lower back glued to the mat.',
    'Stop lowering as soon as your back starts to arch.',
  ],
  mistakes: [
    mistake(
      'Stopping halfway',
      'The legs only lower to halfway, never reaching a real challenge.',
      'Lower until the heels hover just above the floor, stopping earlier if your back arches.',
      FaultKind.halfRep,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
    mistake(
      'Bending the knees',
      'The knees bend to make the raise easier.',
      'Keep your legs straight and lower them only as far as you can control.',
      FaultKind.kneeBend,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
    mistake(
      'Straining the neck',
      'The head lifts off the mat and the neck strains.',
      'Rest your head heavy on the mat and keep your neck relaxed.',
      FaultKind.neckStrain,
      baseFrame: 0,
      camera: DemoCamera.side,
    ),
    mistake(
      'Swinging the legs',
      'The legs are thrown up and dropped with momentum.',
      'Slow the lowering to three seconds and pause briefly at the top and bottom.',
      FaultKind.swinging,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
  ],
  easier: 'Bend your knees and lower to a tabletop position, or hold your hands under your lower back for support.',
  harder: 'Pause for two seconds with legs hovering above the floor, or add a slight hip lift at the top.',
  setup: const DemoSetup(sets: 3, reps: 12, restSeconds: 45),
  animation: DemoAnimation(
    keyframes: [
      kf('Legs up', 'Legs vertical, lower back pressed into the mat.', _legRaiseTop, 0, holdMs: 450),
      kf('Lowering', 'Lower both legs slowly as one unit.', _legRaiseMid, 650),
      kf('Hover', 'Heels hover a few inches above the floor without touching down.', _legRaiseLow, 650, holdMs: 350),
      kf('Lift up', 'Exhale and lift the legs back to vertical.', _legRaiseTop, 800, holdMs: 100),
    ],
  ),
  cameras: const [DemoCamera.side, DemoCamera.threeQuarter, DemoCamera.front],
  defaultCamera: DemoCamera.side,
  props: const {DemoProp.mat},
  voiceIntro: 'Lying leg raise. Lie on your back with arms by your sides and press your lower back into the mat. Lift your straight legs to vertical, then lower them slowly until your heels hover just above the floor, and lift them again.',
);

// ───────────────────────── Russian Twist ─────────────────────────

// Torso leans back 46 degrees; the upper arms stay close to the ribs and the
// forearms point forward so the clasped hands sit together in front of the
// chest (and sweep beside each hip as the ribcage rotates).
const _twistArms = ArmPose(forward: 26, out: -18, elbow: 46, twist: -16);

Pose _twistPose(double yaw) => Pose(
      bodyPitch: -46,
      torsoYaw: yaw,
      headPitch: 6,
      headYaw: -yaw * 0.2,
      leftArm: _twistArms,
      rightArm: _twistArms,
      leftLeg: const LegPose(forward: 85, out: 10, knee: 102, ankle: 50),
      rightLeg: const LegPose(forward: 85, out: 10, knee: 102, ankle: 50),
      contacts: const {GroundContact.glutes},
    );

final _twistCenter = _twistPose(0);
final _twistLeft = _twistPose(36);
final _twistRight = _twistPose(-36);

final russianTwistDemo = ExerciseDemo(
  id: 'russian-twist',
  title: 'Russian Twist',
  summary: 'Sit with your torso leaned back and rotate side to side under control, building obliques, spinal rotation and a braced trunk.',
  category: DemoCategory.core,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.bodyweight, Equipment.mat],
  exerciseIds: const ['russianTwist'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.obliques, AnatomyMuscle.abs],
    secondary: [AnatomyMuscle.hipFlexors, AnatomyMuscle.lowerBack],
    stabilizers: [AnatomyMuscle.shoulders, AnatomyMuscle.quads],
  ),
  instructions: [
    step(
      'Starting Position',
      'Sit on the mat with knees bent and feet on the floor. Lean your torso back to about forty-five degrees and clasp your hands in front of your chest.',
      'Sit on the mat with knees bent and feet on the floor. Lean your torso back to about forty five degrees and clasp your hands in front of your chest.',
    ),
    step(
      'Movement',
      'Keeping your hips still, rotate your ribcage to one side and bring your hands towards the floor beside your hip.',
      'Keep your hips still and rotate your ribcage to one side, bringing your hands towards the floor beside your hip.',
    ),
    step(
      'Bottom Position',
      'At the end of each twist, your chest turns with your hands and your back stays long and straight.',
      'At the end of each twist, your chest turns with your hands and your back stays long.',
    ),
    step(
      'Return',
      'Rotate through the centre to the other side, keeping the movement smooth and controlled. That is one rep.',
      'Rotate through the centre to the other side. One twist each way is one rep.',
    ),
    step(
      'Breathing',
      'Exhale as you rotate to each side and inhale as you pass through the centre.',
      'Exhale as you rotate to each side, inhale through the centre.',
    ),
  ],
  breathing: 'Exhale into each twist, inhale passing through the centre.',
  tempo: '1 second per side · no bouncing',
  coachCues: const [
    'Turn your ribcage, not just your arms.',
    'Sit tall — imagine a string pulling the crown of your head up.',
    'Keep your feet light on the floor as a balance point.',
  ],
  mistakes: [
    mistake(
      'Rounding the back',
      'The spine slumps into a C-curve as you twist.',
      'Lengthen your spine and lean back from the hips, not by rounding your back.',
      FaultKind.roundedBack,
      baseFrame: 0,
      camera: DemoCamera.side,
    ),
    mistake(
      'Tiny range of motion',
      'The hands barely move side to side and the torso does not rotate.',
      'Rotate far enough that your chest turns and your hands pass beside your hip.',
      FaultKind.halfRep,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Swinging with momentum',
      'The arms and torso fling side to side with a bounce.',
      'Slow down and reverse direction under control at the end of each twist.',
      FaultKind.swinging,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Neck craning',
      'The head strains forward ahead of the torso.',
      'Keep your head stacked over your shoulders and let your gaze follow your hands gently.',
      FaultKind.neckStrain,
      baseFrame: 1,
      camera: DemoCamera.threeQuarter,
    ),
  ],
  easier: 'Keep your feet anchored on the floor and lean back less, or sit with your back near a wall for posture.',
  harder: 'Lift your feet a few inches off the floor, hold a light weight in both hands, or pause for a second on each side.',
  setup: const DemoSetup(sets: 3, reps: 20, restSeconds: 45, note: '20 total reps, alternating sides.'),
  animation: DemoAnimation(
    keyframes: [
      kf('Sit tall', 'Lean back to forty-five degrees, hands together in front of your chest.', _twistCenter, 0, holdMs: 420),
      kf('Twist left', 'Rotate your ribcage to the left, hands travelling beside your hip.', _twistLeft, 460, holdMs: 180),
      kf('Twist right', 'Rotate through the centre to the right side under control.', _twistRight, 720, holdMs: 180),
      kf('Return centre', 'Come back through the centre, chest tall and spine long.', _twistCenter, 460, holdMs: 100),
    ],
  ),
  cameras: const [DemoCamera.front, DemoCamera.threeQuarter, DemoCamera.side],
  defaultCamera: DemoCamera.front,
  props: const {DemoProp.mat},
  voiceIntro: 'Russian twist. Sit with knees bent and feet on the floor. Lean your torso back to about forty five degrees and clasp your hands. Keeping your hips still, rotate your ribcage side to side and bring your hands beside each hip.',
);

// ───────────────────────── Mountain Climber ─────────────────────────

const _climbLegsOut = LegPose(forward: 4, out: 7, knee: 8, ankle: 22);
const _climbLegsIn = LegPose(forward: 92, out: 7, knee: 110, ankle: 28);
const _climbArms = ArmPose(forward: 84, out: 16, elbow: 6);

final _climbPlank = Pose.both(
  bodyPitch: 84,
  torsoPitch: 2,
  headPitch: -36,
  arms: _climbArms,
  legs: _climbLegsOut,
  contacts: const {GroundContact.hands, GroundContact.toes},
);

final _climbLeft = _climbPlank.copyWith(leftLeg: _climbLegsIn);
final _climbRight = _climbPlank.copyWith(rightLeg: _climbLegsIn);

final mountainClimberDemo = ExerciseDemo(
  id: 'mountain-climber',
  title: 'Mountain Climber',
  summary: 'Drive your knees towards your chest from a high plank at pace. A core and conditioning staple that spikes the heart rate without any equipment.',
  category: DemoCategory.core,
  level: ExperienceLevel.intermediate,
  equipment: const [Equipment.bodyweight, Equipment.mat],
  exerciseIds: const ['mountainClimber'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.abs, AnatomyMuscle.hipFlexors, AnatomyMuscle.shoulders],
    secondary: [AnatomyMuscle.quads, AnatomyMuscle.chest],
    stabilizers: [AnatomyMuscle.triceps, AnatomyMuscle.obliques, AnatomyMuscle.forearms],
  ),
  instructions: [
    step(
      'Starting Position',
      'Start in a high plank with hands directly under your shoulders, arms straight and body in one long line. Brace your core and squeeze your glutes.',
      'Start in a high plank with hands under your shoulders, arms straight and core braced.',
    ),
    step(
      'Movement',
      'Drive one knee towards your chest while keeping your hips level and your supporting leg extended.',
      'Drive one knee towards your chest while keeping your hips level and the other leg extended.',
    ),
    step(
      'Bottom Position',
      'At the top of each drive, the knee is under your chest and your shoulders stay stacked over your wrists.',
      'At the top of each drive, the knee is under your chest and shoulders stay over your wrists.',
    ),
    step(
      'Return',
      'Return that foot to the plank and immediately drive the other knee forward, alternating in a controlled rhythm.',
      'Return the foot to the plank and drive the other knee forward, alternating in a controlled rhythm.',
    ),
    step(
      'Breathing',
      'Breathe rhythmically — short exhales as each knee drives in, inhale as it extends back.',
      'Breathe rhythmically, exhaling as each knee drives in and inhaling as it extends back.',
    ),
  ],
  breathing: 'Short rhythmic breaths with each knee drive.',
  tempo: 'Controlled pace — hips stay level, no bouncing',
  coachCues: const [
    'Push the floor away so your shoulders stay over your wrists.',
    'Drive the knee forward, not just the foot up.',
    'Keep your hips low and level — no piking.',
  ],
  mistakes: [
    mistake(
      'Hips rising',
      'The hips pike up towards the ceiling as the knee comes in.',
      'Lower your hips so your body stays in one straight line, and drive the knee under your chest.',
      FaultKind.hipRise,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Hips sagging',
      'The belly drops as you fatigue, straining the lower back.',
      'Brace your abs and squeeze your glutes; stop or slow down if the line breaks.',
      FaultKind.hipSag,
      baseFrame: 0,
      camera: DemoCamera.side,
    ),
    mistake(
      'Shrugging the shoulders',
      'The shoulders creep up towards the ears as you push.',
      'Press the floor away and keep your shoulder blades spread across your back.',
      FaultKind.shoulderShrug,
      baseFrame: 0,
      camera: DemoCamera.front,
    ),
    mistake(
      'Elbows flaring out',
      'The elbows bow outward under load.',
      'Keep your elbows soft and pointing back, roughly forty-five degrees from your body.',
      FaultKind.elbowFlare,
      baseFrame: 0,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Slow the pace and drive one knee at a time, placing the foot back down each rep, or do it with hands on a bench.',
  harder: 'Increase the pace, or add a cross-body knee drive towards the opposite elbow.',
  setup: const DemoSetup(sets: 3, reps: 20, restSeconds: 45, note: '20 total drives, alternating sides.'),
  animation: DemoAnimation(
    keyframes: [
      kf('High plank', 'Shoulders over wrists, hips level, core braced.', _climbPlank, 0, holdMs: 350),
      kf('Left knee drive', 'Drive the left knee towards your chest without lifting the hips.', _climbLeft, 290, holdMs: 110),
      kf('High plank', 'Return the left foot to the plank.', _climbPlank, 250, holdMs: 70),
      kf('Right knee drive', 'Drive the right knee towards your chest with the same control.', _climbRight, 290, holdMs: 110),
      kf('High plank', 'Return the right foot and keep the plank strong.', _climbPlank, 250, holdMs: 80),
    ],
  ),
  cameras: const [DemoCamera.side, DemoCamera.threeQuarter, DemoCamera.front],
  defaultCamera: DemoCamera.side,
  props: const {DemoProp.mat},
  voiceIntro: 'Mountain climber. Start in a high plank with your shoulders over your wrists. Drive one knee towards your chest while keeping your hips low and level, return it, then alternate legs at a controlled pace.',
);

final coreDemos = <ExerciseDemo>[
  plankDemo,
  sidePlankDemo,
  crunchDemo,
  bicycleCrunchDemo,
  legRaiseDemo,
  russianTwistDemo,
  mountainClimberDemo,
];
