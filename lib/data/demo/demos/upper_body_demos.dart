import '../../models/enums.dart';
import '../anatomy.dart';
import '../exercise_demo.dart';
import '../pose.dart';
import 'demo_kit.dart';

/// Upper-body demonstrations: push, press, curl, extension, raise and row.

// ───────────────────────── Shared push-up poses ─────────────────────────

Pose _plankPose({
  required ArmPose arms,
  required LegPose legs,
  double hip = 0.0,
  double pitch = 82,
  double torso = 2,
  double head = -36,
}) {
  return Pose.both(
    bodyPitch: pitch,
    rootY: hip,
    torsoPitch: torso,
    headPitch: head,
    arms: arms,
    legs: legs,
    contacts: const {GroundContact.hands, GroundContact.toes},
  );
}

final _pushLegs = const LegPose(forward: 4, out: 7, knee: 8, ankle: 25);

// ───────────────────────── Push-Up ─────────────────────────

final _pushTop = _plankPose(arms: const ArmPose(forward: 84, out: 18, elbow: 6), legs: _pushLegs);
final _pushMid = _plankPose(hip: -0.10, arms: const ArmPose(forward: 64, out: 22, elbow: 52), legs: _pushLegs);
final _pushBottom = _plankPose(hip: -0.17, arms: const ArmPose(forward: 42, out: 28, elbow: 98), legs: _pushLegs);

const _pushLegsAlt = LegPose(forward: 4, out: 7, knee: 8, ankle: 25);

final pushUpDemo = ExerciseDemo(
  id: 'push-up',
  title: 'Push-Up',
  summary: 'The classic bodyweight press. A rigid plank from head to heels, elbows tracking back at forty-five degrees, chest lowering to just above the floor.',
  category: DemoCategory.upperBody,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.bodyweight, Equipment.mat],
  exerciseIds: const ['pushUp'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.chest, AnatomyMuscle.triceps, AnatomyMuscle.shoulders],
    secondary: [AnatomyMuscle.abs, AnatomyMuscle.obliques],
    stabilizers: [AnatomyMuscle.upperBack, AnatomyMuscle.forearms, AnatomyMuscle.lowerBack],
  ),
  instructions: [
    step(
      'Starting Position',
      'Start in a high plank with hands slightly wider than your shoulders and directly under them. Squeeze your glutes and brace your core so your body forms one straight line.',
      'Start in a high plank with hands under your shoulders. Squeeze your glutes and brace your core so your body is one straight line.',
    ),
    step(
      'Movement',
      'Bend your elbows to about forty-five degrees from your sides and lower your chest towards the floor as one rigid unit.',
      'Bend your elbows back at about forty five degrees and lower your chest towards the floor, keeping your body rigid.',
    ),
    step(
      'Bottom Position',
      'Your chest hovers just above the floor, elbows are tucked at roughly forty-five degrees and hips stay level with your shoulders.',
      'At the bottom, your chest hovers just above the floor and your hips stay in line with your shoulders.',
    ),
    step(
      'Return',
      'Press through the floor, pushing your hands away and driving your body back up to the high plank without letting your hips sag.',
      'Press through the floor to return to a high plank, keeping your hips level.',
    ),
    step(
      'Breathing',
      'Inhale as you lower, exhale as you press back up.',
      'Inhale lowering down, exhale pressing up.',
    ),
  ],
  breathing: 'Inhale on the way down, exhale on the press.',
  tempo: '2 seconds down · 1 second up',
  coachCues: const [
    'Push the floor away from you.',
    'Squeeze your glutes and pull your ribs down to stop the hips sagging.',
    'Elbows at forty-five degrees, not flared to ninety.',
  ],
  mistakes: [
    mistake(
      'Hips sagging',
      'The lower back arches and the belly drops towards the floor.',
      'Squeeze your glutes and brace your abs before every rep — stop when the line breaks.',
      FaultKind.hipSag,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
    mistake(
      'Hips too high',
      'The hips pike upwards, turning the push-up into a downward dog.',
      'Lower your hips until your body forms a straight line from head to heels.',
      FaultKind.hipRise,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
    mistake(
      'Elbows flaring out',
      'Elbows stick out at ninety degrees, stressing the shoulder joint.',
      'Tuck the elbows to about forty-five degrees from your ribs.',
      FaultKind.elbowFlare,
      baseFrame: 2,
      camera: DemoCamera.front,
    ),
    mistake(
      'Neck craning forward',
      'The chin pokes towards the floor and the neck strains.',
      'Keep your head in line with your spine and look just ahead of your hands.',
      FaultKind.neckStrain,
      baseFrame: 0,
      camera: DemoCamera.side,
    ),
    mistake(
      'Half reps',
      'You barely bend your elbows, so the chest never gets a full stretch.',
      'Lower until the chest is a fist above the floor. Elevate your hands if needed.',
      FaultKind.halfRep,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
  ],
  easier: 'Elevate your hands on a bench or step, or drop to your knees while keeping a straight line from head to knees.',
  harder: 'Slow the descent to four seconds, pause at the bottom, or add reps with feet elevated.',
  setup: const DemoSetup(sets: 3, reps: 12, restSeconds: 60),
  animation: DemoAnimation(
    keyframes: [
      kf('High plank', 'Hands under shoulders, body in one straight line, core braced.', _pushTop, 0, holdMs: 500),
      kf('Lowering', 'Bend the elbows back at forty-five degrees and lower the chest.', _pushMid, 650),
      kf('Bottom position', 'Chest just above the floor, hips level, elbows tucked.', _pushBottom, 500, holdMs: 300),
      kf('Pressing up', 'Push the floor away and return to a strong plank.', _pushTop, 700, holdMs: 100),
    ],
  ),
  cameras: const [DemoCamera.threeQuarter, DemoCamera.side, DemoCamera.front],
  defaultCamera: DemoCamera.threeQuarter,
  props: const {DemoProp.mat},
  voiceIntro: 'Push-up. Start in a high plank with hands under your shoulders and your body in a straight line. Bend your elbows back at forty five degrees, lower your chest to just above the floor, then press back up.',
);

// ───────────────────────── Wide Push-Up ─────────────────────────

final _wideTop = _plankPose(arms: const ArmPose(forward: 84, out: 40, elbow: 6), legs: _pushLegsAlt);
final _wideBottom = _plankPose(hip: -0.17, arms: const ArmPose(forward: 48, out: 52, elbow: 98), legs: _pushLegsAlt);

final widePushUpDemo = ExerciseDemo(
  id: 'wide-push-up',
  title: 'Wide Push-Up',
  summary: 'A wider hand placement shifts more of the work onto the outer chest and shoulders. Great for chest emphasis once standard push-ups feel solid.',
  category: DemoCategory.upperBody,
  level: ExperienceLevel.intermediate,
  equipment: const [Equipment.bodyweight, Equipment.mat],
  exerciseIds: const ['widePushUp'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.chest, AnatomyMuscle.shoulders],
    secondary: [AnatomyMuscle.triceps],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.upperBack, AnatomyMuscle.forearms],
  ),
  instructions: [
    step(
      'Starting Position',
      'Set up in a high plank with hands placed about one and a half shoulder-widths apart, well outside your shoulders. Brace your core and squeeze your glutes.',
      'Set up in a high plank with hands one and a half shoulder widths apart. Brace your core.',
    ),
    step(
      'Movement',
      'Lower your chest towards the floor, keeping your body rigid and letting the elbows angle out at about sixty degrees.',
      'Lower your chest towards the floor, keeping your body rigid and the elbows angling out at about sixty degrees.',
    ),
    step(
      'Bottom Position',
      'The chest hovers just above the floor between your hands and your shoulders stay stacked over your elbows.',
      'At the bottom, your chest hovers above the floor and shoulders stay over your elbows.',
    ),
    step(
      'Return',
      'Press through the floor, bringing your chest back up to the high plank without shrugging or dipping your hips.',
      'Press through the floor to return to a high plank without shrugging.',
    ),
    step(
      'Breathing',
      'Inhale as you lower, exhale as you press up.',
      'Inhale lowering down, exhale pressing up.',
    ),
  ],
  breathing: 'Inhale on the descent, exhale on the press.',
  tempo: '2 seconds down · 1 second up',
  coachCues: const [
    'Hands wider than standard, but not so wide that your wrists hurt.',
    'If your shoulders pinch, bring your hands in an inch.',
    'Keep the body in one long plank.',
  ],
  mistakes: [
    mistake(
      'Hands too wide',
      'Hands are placed so far out that the shoulders are forced into a painful stretch.',
      'Use about one and a half shoulder-widths — wide enough to feel the chest, narrow enough to stay pain-free.',
      FaultKind.elbowFlare,
      baseFrame: 0,
      camera: DemoCamera.front,
    ),
    mistake(
      'Hips sagging',
      'The belly drops and the lower back arches.',
      'Squeeze your glutes and brace your abs to lock the plank.',
      FaultKind.hipSag,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Short range',
      'You only lower halfway, missing the chest stretch.',
      'Lower until the chest is a fist from the floor, or do the wide push-up from an incline.',
      FaultKind.halfRep,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Shrugging the shoulders',
      'The shoulders creep up towards the ears, pinching the neck.',
      'Pull the shoulder blades down and back away from your ears.',
      FaultKind.shoulderShrug,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Place your hands on a bench or step to reduce the load on the shoulders.',
  harder: 'Pause for two seconds at the bottom, or slow the lowering phase to four seconds.',
  setup: const DemoSetup(sets: 3, reps: 10, restSeconds: 60),
  animation: DemoAnimation(
    keyframes: [
      kf('High plank', 'Wide hands, body in one line, shoulders pulled down from the ears.', _wideTop, 0, holdMs: 520),
      kf('Lowering', 'Chest travels towards the floor between your hands.', _wideBottom, 1000, holdMs: 300),
      kf('Pressing up', 'Press the floor away and squeeze the chest at the top.', _wideTop, 900, holdMs: 120),
    ],
  ),
  cameras: const [DemoCamera.front, DemoCamera.threeQuarter, DemoCamera.side],
  defaultCamera: DemoCamera.front,
  props: const {DemoProp.mat},
  voiceIntro: 'Wide push-up. Place your hands about one and a half shoulder widths apart. Lower your chest towards the floor with elbows angled out around sixty degrees, then press back up without shrugging.',
);

// ───────────────────────── Diamond / Close-Grip Push-Up ─────────────────────────

final _diamondTop = _plankPose(arms: const ArmPose(forward: 84, out: 4, elbow: 6), legs: _pushLegsAlt);
final _diamondBottom = _plankPose(hip: -0.17, arms: const ArmPose(forward: 48, out: 6, elbow: 98), legs: _pushLegsAlt);

final closeGripPushUpDemo = ExerciseDemo(
  id: 'close-grip-push-up',
  title: 'Diamond Push-Up',
  summary: 'Hands together under the chest turns the push-up into a triceps powerhouse. Also known as a close-grip or triangle push-up.',
  category: DemoCategory.upperBody,
  level: ExperienceLevel.intermediate,
  equipment: const [Equipment.bodyweight, Equipment.mat],
  exerciseIds: const ['closeGripPushUp'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.triceps, AnatomyMuscle.chest],
    secondary: [AnatomyMuscle.shoulders, AnatomyMuscle.abs],
    stabilizers: [AnatomyMuscle.forearms, AnatomyMuscle.upperBack, AnatomyMuscle.lowerBack],
  ),
  instructions: [
    step(
      'Starting Position',
      'Start in a high plank and bring your hands close together under the centre of your chest so thumbs and index fingers form a diamond. Brace your core.',
      'Start in a high plank and bring your hands together under your chest so thumbs and index fingers form a diamond.',
    ),
    step(
      'Movement',
      'Keep your elbows brushing past your ribs as you lower your chest towards your hands.',
      'Keep your elbows close to your ribs as you lower your chest towards your hands.',
    ),
    step(
      'Bottom Position',
      'Your chest lowers to just above your hands, elbows stay tucked in and your body stays in one straight line.',
      'At the bottom, your chest hovers above your hands with your elbows tucked close to your ribs.',
    ),
    step(
      'Return',
      'Press through the floor and extend your elbows fully, squeezing your triceps at the top.',
      'Press through the floor and squeeze your triceps at the top.',
    ),
    step(
      'Breathing',
      'Inhale as you lower, exhale as you press back up.',
      'Inhale lowering down, exhale pressing up.',
    ),
  ],
  breathing: 'Inhale on the descent, exhale on the press.',
  tempo: '2 seconds down · 1 second up',
  coachCues: const [
    'Elbows stay glued close to your body.',
    'Keep your wrists stacked under your shoulders.',
    'If the diamond is uncomfortable, just put your hands together.',
  ],
  mistakes: [
    mistake(
      'Elbows flaring wide',
      'Elbows drift out to the sides, turning it back into a narrow standard push-up.',
      'Keep the elbows brushing your ribs throughout the rep.',
      FaultKind.elbowFlare,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Hips riding high',
      'The hips pike up as the triceps fatigue.',
      'Drop the hips until your body is one straight line from head to heels.',
      FaultKind.hipRise,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Half reps',
      'You stop halfway down, leaving the triceps short of a full stretch.',
      'Lower until the chest is just above your hands, or drop to your knees to complete the range.',
      FaultKind.halfRep,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Wrists bending back',
      'The wrists roll backwards under the load.',
      'Keep the wrists straight with fingers spread and press evenly through the whole hand.',
      FaultKind.wristBend,
      baseFrame: 1,
      camera: DemoCamera.threeQuarter,
    ),
  ],
  easier: 'Do the push-up from your knees or with hands elevated on a bench.',
  harder: 'Pause for two seconds at the bottom, or slow the descent to four seconds.',
  setup: const DemoSetup(sets: 3, reps: 8, restSeconds: 75),
  animation: DemoAnimation(
    keyframes: [
      kf('High plank', 'Hands together under your chest, elbows close to your ribs.', _diamondTop, 0, holdMs: 520),
      kf('Lowering', 'Chest lowers towards your hands, body in one straight line.', _diamondBottom, 1000, holdMs: 300),
      kf('Pressing up', 'Extend the elbows and squeeze the triceps at the top.', _diamondTop, 900, holdMs: 120),
    ],
  ),
  cameras: const [DemoCamera.threeQuarter, DemoCamera.front, DemoCamera.side],
  defaultCamera: DemoCamera.threeQuarter,
  props: const {DemoProp.mat},
  voiceIntro: 'Diamond push-up. Bring your hands together under your chest to make a diamond. Keep your elbows close to your ribs as you lower your chest towards your hands, then press back up and squeeze your triceps.',
);

// ───────────────────────── Dumbbell Shoulder Press ─────────────────────────

const _pressRack = ArmPose(forward: 62, out: 22, elbow: 104, twist: 62);
const _pressOverhead = ArmPose(forward: 172, out: 14, elbow: 8, twist: 20);

final _pressBottom = Pose.both(
  torsoPitch: 2,
  headPitch: 0,
  arms: _pressRack,
  legs: LegPose(out: 8, knee: 5),
);

final _pressTop = Pose.both(
  torsoPitch: 0,
  arms: _pressOverhead,
  legs: LegPose(out: 8, knee: 4),
);

final dumbbellShoulderPressDemo = ExerciseDemo(
  id: 'dumbbell-shoulder-press',
  title: 'Dumbbell Shoulder Press',
  summary: 'Press two dumbbells from shoulder height to locked out overhead. Builds strong, capped shoulders and a rock-solid trunk.',
  category: DemoCategory.upperBody,
  level: ExperienceLevel.intermediate,
  equipment: const [Equipment.dumbbells],
  exerciseIds: const ['dumbbellShoulderPress'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.shoulders, AnatomyMuscle.triceps],
    secondary: [AnatomyMuscle.chest, AnatomyMuscle.upperBack],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.lowerBack, AnatomyMuscle.forearms],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand tall with a dumbbell in each hand at shoulder height, palms facing forward. Brace your core and squeeze your glutes.',
      'Stand tall with a dumbbell in each hand at shoulder height, palms facing forward. Brace your core.',
    ),
    step(
      'Movement',
      'Press the dumbbells straight up over your head, keeping your ribs down and your torso upright.',
      'Press the dumbbells straight up over your head, keeping your torso upright.',
    ),
    step(
      'Bottom Position',
      'At the top, arms are fully extended overhead with the dumbbells stacked over your shoulders and ears. This is the lockout.',
      'At the top, arms are fully extended with the dumbbells stacked over your shoulders.',
    ),
    step(
      'Return',
      'Lower the dumbbells under control back to shoulder height, elbows finishing just in front of your torso.',
      'Lower the dumbbells under control back to shoulder height.',
    ),
    step(
      'Breathing',
      'Inhale to lower the weights, exhale as you press overhead.',
      'Inhale lowering the weights, exhale as you press overhead.',
    ),
  ],
  breathing: 'Inhale on the way down, exhale on the press.',
  tempo: '2 seconds down · 1 second up',
  coachCues: const [
    'Ribs down, glutes tight — don\'t arch your back to press.',
    'Press the dumbbells slightly towards each other at the top.',
    'Wrists stay stacked over your elbows.',
  ],
  mistakes: [
    mistake(
      'Elbows flaring wide',
      'Elbows point straight out to the sides, shoulder height.',
      'Keep the elbows slightly in front of your body, about forty-five degrees from your ribs.',
      FaultKind.elbowFlare,
      baseFrame: 0,
      camera: DemoCamera.front,
    ),
    mistake(
      'Using momentum',
      'You bend the knees and heave the dumbbells up with a bounce.',
      'Keep your legs still and press smoothly using your shoulders.',
      FaultKind.swinging,
      baseFrame: 0,
      camera: DemoCamera.side,
    ),
    mistake(
      'Stopping short of lockout',
      'The arms stop bending halfway, never fully extending overhead.',
      'Press until your arms are straight and your biceps are beside your ears.',
      FaultKind.halfRep,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Wrists bending back',
      'The wrists fold backwards under the dumbbells.',
      'Keep the wrists neutral and stacked directly over the elbows.',
      FaultKind.wristBend,
      baseFrame: 1,
      camera: DemoCamera.threeQuarter,
    ),
  ],
  easier: 'Seat yourself on a bench with back support, or use lighter dumbbells.',
  harder: 'Pause for two seconds overhead, or slow the lowering phase to three seconds.',
  setup: const DemoSetup(sets: 3, reps: 10, restSeconds: 75),
  animation: DemoAnimation(
    keyframes: [
      kf('Front rack', 'Dumbbells at shoulder height, core braced, glutes tight.', _pressBottom, 0, holdMs: 450),
      kf('Pressing', 'Drive the dumbbells straight up, ribs staying down.', _pressTop, 700, holdMs: 380),
      kf('Lowering', 'Lower under control back to shoulder height.', _pressBottom, 900, holdMs: 120),
    ],
  ),
  cameras: const [DemoCamera.front, DemoCamera.threeQuarter, DemoCamera.side],
  defaultCamera: DemoCamera.threeQuarter,
  props: const {DemoProp.dumbbells},
  voiceIntro: 'Dumbbell shoulder press. Hold a dumbbell in each hand at shoulder height. Brace your core and press the dumbbells straight overhead until your arms are fully extended, then lower under control.',
);

// ───────────────────────── Dumbbell Bicep Curl ─────────────────────────

const _curlLow = ArmPose(forward: 8, out: 14, elbow: 12);
const _curlTop = ArmPose(forward: 10, out: 14, elbow: 134);

final _curlBottomPose = Pose.both(torsoPitch: 2, headPitch: -2, arms: _curlLow, legs: LegPose(out: 8, knee: 5));
final _curlTopPose = Pose.both(torsoPitch: 2, headPitch: -2, arms: _curlTop, legs: LegPose(out: 8, knee: 5));

final dumbbellCurlDemo = ExerciseDemo(
  id: 'dumbbell-curl',
  title: 'Dumbbell Bicep Curl',
  summary: 'A strict elbow flexion that isolates the biceps. Elbows stay pinned to your sides while the dumbbells travel from full stretch to a hard squeeze.',
  category: DemoCategory.upperBody,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.dumbbells],
  exerciseIds: const ['dumbbellCurl'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.biceps],
    secondary: [AnatomyMuscle.forearms],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.shoulders, AnatomyMuscle.upperBack],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand tall with a dumbbell in each hand, arms hanging at your sides and palms facing forward. Elbows close to your ribs, shoulders back.',
      'Stand tall with a dumbbell in each hand, arms by your sides and palms forward.',
    ),
    step(
      'Movement',
      'Bend your elbows and curl the dumbbells up towards your shoulders, keeping your upper arms still.',
      'Bend your elbows and curl the dumbbells towards your shoulders, keeping your upper arms still.',
    ),
    step(
      'Bottom Position',
      'At the top, the dumbbells are near shoulder height, elbows stay tucked by your ribs and the biceps are fully contracted.',
      'At the top, the dumbbells are near your shoulders and the biceps are fully squeezed.',
    ),
    step(
      'Return',
      'Lower the dumbbells slowly to a full stretch, keeping tension without letting the weights drop.',
      'Lower the weights slowly until your arms are straight, then repeat.',
    ),
    step(
      'Breathing',
      'Exhale as you curl up, inhale as you lower.',
      'Exhale as you curl up, inhale as you lower.',
    ),
  ],
  breathing: 'Exhale on the curl, inhale on the lower.',
  tempo: '1 second up · squeeze · 3 seconds down',
  coachCues: const [
    'Elbows stay pinned to your sides like hinges.',
    'Only the forearms move.',
    'Squeeze at the top for a full second.',
  ],
  mistakes: [
    mistake(
      'Swinging the weights',
      'The shoulders move forward and the body rocks to heave the dumbbells up.',
      'Stand tall, brace your core and lighten the load until you can curl without moving your upper arms.',
      FaultKind.swinging,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Half curls',
      'The dumbbells stop halfway up, so the biceps never fully shorten.',
      'Curl until the dumbbells almost reach your shoulders and the biceps are fully squeezed.',
      FaultKind.halfRep,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Elbows drifting forward',
      'The elbows travel forward and flare out, turning it into a shoulder raise.',
      'Keep your elbows fixed at your sides and close to your ribs.',
      FaultKind.elbowFlare,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Shrugging the shoulders',
      'The shoulders rise towards the ears on each curl.',
      'Keep your shoulders relaxed and pulled down away from your ears.',
      FaultKind.shoulderShrug,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Curl one dumbbell at a time or use a lighter weight with a strict tempo.',
  harder: 'Pause for two seconds at the top, or lower for four seconds on the way down.',
  setup: const DemoSetup(sets: 3, reps: 12, restSeconds: 60),
  animation: DemoAnimation(
    keyframes: [
      kf('Arms straight', 'Dumbbells at your sides, elbows pinned to your ribs.', _curlBottomPose, 0, holdMs: 450),
      kf('Curling up', 'Squeeze the biceps and lift the dumbbells towards your shoulders.', _curlTopPose, 620, holdMs: 380),
      kf('Lowering', 'Lower slowly to a full stretch, keeping tension on the biceps.', _curlBottomPose, 950, holdMs: 120),
    ],
  ),
  cameras: const [DemoCamera.front, DemoCamera.threeQuarter, DemoCamera.side],
  defaultCamera: DemoCamera.threeQuarter,
  props: const {DemoProp.dumbbells},
  voiceIntro: 'Dumbbell bicep curl. Stand tall with a dumbbell in each hand, palms facing forward. Keep your elbows pinned to your sides and curl the dumbbells towards your shoulders, squeeze, then lower slowly.',
);

// ───────────────────────── Overhead Tricep Extension ─────────────────────────

const _extStretch = ArmPose(forward: 170, out: 16, elbow: 112, twist: 14);
const _extLockout = ArmPose(forward: 174, out: 12, elbow: 8, twist: 18);

final _extBottomPose = Pose.both(torsoPitch: 2, headPitch: -2, arms: _extStretch, legs: LegPose(out: 8, knee: 5));
final _extTopPose = Pose.both(torsoPitch: 2, headPitch: -2, arms: _extLockout, legs: LegPose(out: 8, knee: 5));

final overheadTricepExtensionDemo = ExerciseDemo(
  id: 'overhead-tricep-extension',
  title: 'Overhead Tricep Extension',
  summary: 'Hold a dumbbell overhead and lower it behind your head, stretching the long head of the triceps before extending to a full lockout.',
  category: DemoCategory.upperBody,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.dumbbells],
  exerciseIds: const ['overheadTricepExtension'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.triceps],
    secondary: [AnatomyMuscle.forearms],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.shoulders, AnatomyMuscle.upperBack, AnatomyMuscle.lowerBack],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand tall holding one dumbbell with both hands. Press it overhead with arms extended and elbows pointing forward.',
      'Stand tall holding a dumbbell overhead with both hands and your arms extended.',
    ),
    step(
      'Movement',
      'Keep your upper arms pointing at the ceiling and bend your elbows to lower the dumbbell behind your head.',
      'Keep your upper arms still and bend your elbows to lower the dumbbell behind your head.',
    ),
    step(
      'Bottom Position',
      'The dumbbell reaches a deep stretch behind your head with elbows pointing forward and close together.',
      'Lower until you feel a deep stretch in the back of your arms.',
    ),
    step(
      'Return',
      'Extend your elbows to press the dumbbell back overhead, squeezing the triceps hard at lockout.',
      'Extend your elbows to press the dumbbell back overhead and squeeze.',
    ),
    step(
      'Breathing',
      'Inhale as you lower the dumbbell, exhale as you press it back up.',
      'Inhale lowering the dumbbell, exhale pressing it back up.',
    ),
  ],
  breathing: 'Inhale on the stretch, exhale on the extension.',
  tempo: '3 seconds down · 1 second up',
  coachCues: const [
    'Keep your ribs down and your core braced.',
    'Elbows point forward and stay close together.',
    'Only the forearms move.',
  ],
  mistakes: [
    mistake(
      'Elbows flaring wide',
      'The elbows splay out to the sides as the dumbbell lowers.',
      'Point your elbows forward and keep them close to your head.',
      FaultKind.elbowFlare,
      baseFrame: 0,
      camera: DemoCamera.front,
    ),
    mistake(
      'Leaning forward',
      'The chest drops forward to help press the weight up.',
      'Stay tall and let the triceps do the work.',
      FaultKind.forwardLean,
      baseFrame: 0,
      camera: DemoCamera.side,
    ),
    mistake(
      'Short, partial reps',
      'The elbows barely bend, so the triceps never lengthen.',
      'Lower until the elbows are fully bent and you feel a strong stretch.',
      FaultKind.halfRep,
      baseFrame: 0,
      camera: DemoCamera.side,
    ),
    mistake(
      'Swinging with the torso',
      'The body heaves the weight up and the elbows drift forward.',
      'Lighten the load and keep your upper arms still throughout.',
      FaultKind.swinging,
      baseFrame: 0,
      camera: DemoCamera.side,
    ),
  ],
  easier: 'Sit on a bench with back support, or use a single lighter dumbbell.',
  harder: 'Pause for two seconds in the stretched position, or slow the lowering phase to four seconds.',
  setup: const DemoSetup(sets: 3, reps: 12, restSeconds: 60),
  animation: DemoAnimation(
    keyframes: [
      kf('Overhead lockout', 'Dumbbell overhead, arms extended, elbows pointing forward.', _extTopPose, 0, holdMs: 450),
      kf('Lowering', 'Bend only the elbows and lower the dumbbell behind your head.', _extBottomPose, 800, holdMs: 380),
      kf('Extending', 'Press back to lockout and squeeze the triceps.', _extTopPose, 850, holdMs: 120),
    ],
  ),
  cameras: const [DemoCamera.threeQuarter, DemoCamera.side, DemoCamera.front],
  defaultCamera: DemoCamera.threeQuarter,
  props: const {DemoProp.dumbbells},
  voiceIntro: 'Overhead tricep extension. Hold a dumbbell overhead with both hands. Keep your upper arms still and bend your elbows to lower the dumbbell behind your head, then extend to lockout and squeeze your triceps.',
);

// ───────────────────────── Dumbbell Lateral Raise ─────────────────────────

const _raiseLow = ArmPose(forward: 4, out: 10, elbow: 8);
const _raiseTop = ArmPose(forward: 4, out: 88, elbow: 6);

final _raiseBottomPose = Pose.both(torsoPitch: 2, headPitch: -2, arms: _raiseLow, legs: LegPose(out: 8, knee: 5));
final _raiseTopPose = Pose.both(torsoPitch: 2, headPitch: -2, arms: _raiseTop, legs: LegPose(out: 8, knee: 5));

final lateralRaiseDemo = ExerciseDemo(
  id: 'lateral-raise',
  title: 'Dumbbell Lateral Raise',
  summary: 'Lift the dumbbells out to your sides to shoulder height with soft elbows to sculpt the side delts. Control matters far more than weight.',
  category: DemoCategory.upperBody,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.dumbbells],
  exerciseIds: const ['lateralRaise'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.shoulders],
    secondary: [AnatomyMuscle.upperBack],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.forearms, AnatomyMuscle.lowerBack],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand tall with light dumbbells at your sides, palms facing your thighs, a slight bend in the elbows and a braced core.',
      'Stand tall with light dumbbells at your sides, palms facing in, and a slight bend in the elbows.',
    ),
    step(
      'Movement',
      'Raise the dumbbells out to the sides, leading with your elbows until your arms are parallel to the floor.',
      'Raise the dumbbells out to your sides, leading with your elbows.',
    ),
    step(
      'Bottom Position',
      'At the top, hands and elbows are at shoulder height, arms forming a wide T and the wrists staying level.',
      'At the top, your hands and elbows are at shoulder height with wrists level.',
    ),
    step(
      'Return',
      'Lower the dumbbells slowly back to your sides, resisting gravity all the way down.',
      'Lower the dumbbells slowly back to your sides.',
    ),
    step(
      'Breathing',
      'Exhale as you raise, inhale as you lower.',
      'Exhale raising the weights, inhale lowering them.',
    ),
  ],
  breathing: 'Exhale on the raise, inhale on the lower.',
  tempo: '2 seconds up · brief pause · 3 seconds down',
  coachCues: const [
    'Lead with your elbows, not your hands.',
    'Stay tall — no rocking or leaning back.',
    'Light weights, strict form.',
  ],
  mistakes: [
    mistake(
      'Shrugging the shoulders',
      'The shoulders creep up towards the ears as the arms lift.',
      'Keep your shoulders relaxed and think about pushing the dumbbells away from your sides.',
      FaultKind.shoulderShrug,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Swinging the weights',
      'The arms drift forward and the body rocks to generate momentum.',
      'Raise purely out to the sides with a slow, controlled tempo.',
      FaultKind.swinging,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Halfway raises',
      'The dumbbells stop well below shoulder height.',
      'Raise until the arms are parallel to the floor, using lighter weight if needed.',
      FaultKind.halfRep,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Bending the elbows too much',
      'The elbows fold to ninety degrees, turning the raise into a front press.',
      'Keep a soft, fixed bend in the elbows — about ten to fifteen degrees.',
      FaultKind.earlyArmBend,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Use very light dumbbells, or raise one arm at a time holding a chair for balance.',
  harder: 'Pause for two seconds at shoulder height, or slow the lowering phase to four seconds.',
  setup: const DemoSetup(sets: 3, reps: 15, restSeconds: 45),
  animation: DemoAnimation(
    keyframes: [
      kf('Arms down', 'Dumbbells at your sides, soft elbows, shoulders relaxed.', _raiseBottomPose, 0, holdMs: 450),
      kf('Raising', 'Lead with the elbows, arms sweeping out to a wide T.', _raiseTopPose, 780, holdMs: 320),
      kf('Lowering', 'Lower slowly, keeping tension on the side delts.', _raiseBottomPose, 980, holdMs: 120),
    ],
  ),
  cameras: const [DemoCamera.front, DemoCamera.threeQuarter, DemoCamera.side],
  defaultCamera: DemoCamera.front,
  props: const {DemoProp.dumbbells},
  voiceIntro: 'Dumbbell lateral raise. Hold light dumbbells at your sides with a slight bend in the elbows. Raise them out to your sides, leading with your elbows, until your arms are parallel to the floor, then lower slowly.',
);

// ───────────────────────── Bent-Over Dumbbell Row ─────────────────────────

const _rowHang = ArmPose(forward: 56, out: 14, elbow: 8);
const _rowPull = ArmPose(forward: 26, out: 20, elbow: 92);

final _rowBottomPose = Pose.both(
  torsoPitch: 54,
  headPitch: -38,
  arms: _rowHang,
  legs: LegPose(forward: 16, out: 9, knee: 24),
);

final _rowTopPose = Pose.both(
  torsoPitch: 52,
  headPitch: -36,
  arms: _rowPull,
  legs: LegPose(forward: 16, out: 9, knee: 24),
);

final bentOverDumbbellRowDemo = ExerciseDemo(
  id: 'bent-over-dumbbell-row',
  title: 'Bent-Over Dumbbell Row',
  summary: 'Hinge over with a flat back and row the dumbbells to your ribs, building a thick back and strong, braced hips.',
  category: DemoCategory.upperBody,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.dumbbells],
  exerciseIds: const ['bentOverDumbbellRow'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.lats, AnatomyMuscle.upperBack],
    secondary: [AnatomyMuscle.biceps, AnatomyMuscle.forearms],
    stabilizers: [AnatomyMuscle.lowerBack, AnatomyMuscle.abs, AnatomyMuscle.hamstrings, AnatomyMuscle.glutes],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand with feet hip-width apart and a dumbbell in each hand. Hinge at the hips until your torso is about forty-five degrees, keeping a flat back, soft knees and arms hanging straight down.',
      'Hinge at the hips with a flat back until your torso is about forty five degrees, arms hanging straight down.',
    ),
    step(
      'Movement',
      'Pull the dumbbells up towards your ribs by driving your elbows back and squeezing your shoulder blades together.',
      'Drive your elbows back and pull the dumbbells towards your ribs, squeezing your shoulder blades together.',
    ),
    step(
      'Bottom Position',
      'At the top of the row, elbows pass your torso, dumbbells sit near your waist and the back stays flat and still.',
      'At the top, the dumbbells are near your waist and your back stays still and flat.',
    ),
    step(
      'Return',
      'Lower the dumbbells slowly to straight arms, letting your shoulder blades spread without rounding your back.',
      'Lower the dumbbells slowly to straight arms without rounding your back.',
    ),
    step(
      'Breathing',
      'Exhale as you row the dumbbells up, inhale as you lower them.',
      'Exhale as you row up, inhale as you lower.',
    ),
  ],
  breathing: 'Exhale on the row, inhale on the lower.',
  tempo: '1 second up · squeeze · 2 seconds down',
  coachCues: const [
    'Flat back like a tabletop — no rounding.',
    'Pull your elbows back towards your hips, not out to the sides.',
    'Keep your neck neutral, gaze slightly forward.',
  ],
  mistakes: [
    mistake(
      'Rounding the back',
      'The spine curls forward under the load.',
      'Set your back flat and brace your core before each rep. Reduce the weight if you cannot hold it.',
      FaultKind.roundedBack,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Half reps',
      'The dumbbells only travel a few inches, never reaching the ribs.',
      'Pull until the elbows pass your torso and the dumbbells touch near your waist.',
      FaultKind.halfRep,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Shrugging the shoulders',
      'The shoulders lift towards the ears instead of the shoulder blades squeezing together.',
      'Start each pull by drawing the shoulder blades together and down.',
      FaultKind.shoulderShrug,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Swinging the torso',
      'The chest heaves up and down to help lift the weights.',
      'Keep your torso locked in place and row with your arms only.',
      FaultKind.swinging,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
  ],
  easier: 'Use lighter dumbbells or support your non-working hand on a bench with one-arm rows.',
  harder: 'Pause for two seconds at the top of each row, or slow the lowering to three seconds.',
  setup: const DemoSetup(sets: 3, reps: 10, restSeconds: 75),
  animation: DemoAnimation(
    keyframes: [
      kf('Hinge and hang', 'Flat back, soft knees, dumbbells hanging straight down.', _rowBottomPose, 0, holdMs: 520),
      kf('Row up', 'Drive the elbows back and squeeze the shoulder blades together.', _rowTopPose, 620, holdMs: 360),
      kf('Lowering', 'Lower slowly to straight arms, keeping the back perfectly still.', _rowBottomPose, 880, holdMs: 120),
    ],
  ),
  cameras: const [DemoCamera.side, DemoCamera.threeQuarter, DemoCamera.front],
  defaultCamera: DemoCamera.side,
  props: const {DemoProp.dumbbells},
  voiceIntro: 'Bent over dumbbell row. Hinge at the hips with a flat back until your torso is about forty five degrees. Pull the dumbbells towards your ribs by driving your elbows back, squeeze your shoulder blades, then lower slowly.',
);

final upperBodyDemos = <ExerciseDemo>[
  pushUpDemo,
  widePushUpDemo,
  closeGripPushUpDemo,
  dumbbellShoulderPressDemo,
  dumbbellCurlDemo,
  overheadTricepExtensionDemo,
  lateralRaiseDemo,
  bentOverDumbbellRowDemo,
];
