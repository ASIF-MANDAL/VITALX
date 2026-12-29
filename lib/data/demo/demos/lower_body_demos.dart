import '../../models/enums.dart';
import '../anatomy.dart';
import '../exercise_demo.dart';
import '../pose.dart';
import 'demo_kit.dart';

/// Lower-body demonstrations: squat, lunge and hinge patterns plus calves.

// ───────────────────────── Barbell Back Squat ─────────────────────────

const _backRack = ArmPose(forward: -35, out: 45, elbow: 135, twist: 160);

final _squatTop = Pose.both(
  torsoPitch: 6,
  headPitch: -4,
  arms: _backRack,
  legs: LegPose(out: 9, knee: 5),
);

final _squatHalf = Pose.both(
  torsoPitch: 24,
  headPitch: -18,
  arms: _backRack,
  legs: LegPose(forward: 42, out: 12, knee: 62),
);

final _squatBottom = Pose.both(
  torsoPitch: 36,
  headPitch: -28,
  arms: _backRack,
  legs: LegPose(forward: 78, out: 15, knee: 108),
);

final barbellBackSquatDemo = ExerciseDemo(
  id: 'barbell-back-squat',
  title: 'Barbell Back Squat',
  summary: 'The king of lower-body lifts: sit the hips down between your feet with the bar racked on your upper back, then drive the floor away.',
  category: DemoCategory.lowerBody,
  level: ExperienceLevel.intermediate,
  equipment: const [Equipment.barbell],
  exerciseIds: const ['barbellBackSquat'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.quads, AnatomyMuscle.glutes],
    secondary: [AnatomyMuscle.adductors, AnatomyMuscle.hamstrings, AnatomyMuscle.lowerBack],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.upperBack, AnatomyMuscle.calves],
  ),
  instructions: [
    step(
      'Starting Position',
      'Set the bar across your upper back on the traps, not your neck. Grip just outside the shoulders, brace your core, and stand with feet shoulder-width apart and toes turned out slightly.',
      'Set the bar high on your upper back and brace your core. Feet shoulder width, toes turned out slightly.',
    ),
    step(
      'Movement',
      'Break at the hips and knees together. Keep your chest proud and knees tracking in line with your toes as you lower.',
      'Break at the hips and knees together. Sit down between your feet, keeping your chest up and knees in line with your toes.',
    ),
    step(
      'Bottom Position',
      'Descend until your hip crease drops to the top of your knees. Your whole foot stays planted and your spine stays neutral.',
      'Lower until your hip crease reaches the top of your knees. Keep your whole foot planted.',
    ),
    step(
      'Return',
      'Drive through the middle of your foot and push the floor away. Keep the bar over midfoot and finish tall without leaning back.',
      'Drive through the middle of your foot and stand tall. Keep the bar over midfoot.',
    ),
    step(
      'Breathing',
      'Take a big breath into your belly at the top and brace hard. Hold it through the bottom and exhale once you are standing tall.',
      'Breathe into your belly at the top, hold your brace through the rep, and exhale at the top.',
    ),
  ],
  breathing: 'Inhale and brace at the top, hold through the rep, exhale above the sticking point.',
  tempo: '3 seconds down · 1 second pause · drive up powerfully',
  coachCues: const [
    'Spread the floor with your feet to keep the knees tracking out.',
    'Keep the bar stacked over midfoot through the whole rep.',
    'Own the bottom — no bouncing.',
  ],
  mistakes: [
    mistake(
      'Knees collapsing inward',
      'The knees buckle towards each other as you drive out of the bottom, stressing the knee joint.',
      'Think "spread the floor": push the knees out over the little toes and keep the arch in your feet.',
      FaultKind.kneeCave,
      baseFrame: 2,
      camera: DemoCamera.front,
    ),
    mistake(
      'Heels lifting',
      'Weight rolls onto the balls of your feet, so the knees shoot forward and your balance drifts forward.',
      'Sit back into the hips and press the whole foot into the floor. If heels still lift, widen your stance slightly.',
      FaultKind.heelLift,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
    mistake(
      'Excessive forward lean',
      'The chest drops towards the floor, turning the squat into a good morning and loading the lower back.',
      'Keep the chest proud and brace harder. Lead with your upper back and let the hips travel straight down.',
      FaultKind.forwardLean,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
    mistake(
      'Loss of control',
      'You drop too fast, wobble or bounce out of the bottom instead of owning the position.',
      'Slow the descent to three seconds, pause briefly, and drive up smoothly under control.',
      FaultKind.lossOfControl,
      baseFrame: 2,
      camera: DemoCamera.front,
    ),
    mistake(
      'Wrong foot position',
      'Feet are too narrow, staggered or one foot turns out more than the other, causing uneven tracking.',
      'Set both feet level and symmetrical, shoulder-width apart, with toes turned out about 15 to 30 degrees.',
      FaultKind.footPosition,
      baseFrame: 0,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Squat to a box or bench to learn the depth, or reduce the load to an empty bar.',
  harder: 'Add load gradually, pause for two seconds in the bottom, or slow the descent to four seconds.',
  setup: const DemoSetup(sets: 4, reps: 8, restSeconds: 120, note: 'Use a load you can control with two reps in reserve.'),
  animation: DemoAnimation(
    keyframes: [
      kf('Stand tall', 'Brace, chest up, bar stacked over midfoot.', _squatTop, 0, holdMs: 600),
      kf('Lowering', 'Hips and knees break together, knees tracking over the toes.', _squatHalf, 850),
      kf('Bottom position', 'Hip crease below the knees, whole foot planted, spine neutral.', _squatBottom, 750, holdMs: 550),
      kf('Driving up', 'Push the floor away and keep the chest rising with the hips.', _squatHalf, 650),
      kf('Stand tall', 'Finish tall with hips and knees locked in, bar over midfoot.', _squatTop, 700, holdMs: 100),
    ],
  ),
  cameras: const [DemoCamera.threeQuarter, DemoCamera.side, DemoCamera.front],
  defaultCamera: DemoCamera.threeQuarter,
  props: const {DemoProp.barbellBack},
  voiceIntro: 'Barbell back squat. Set the bar high on your upper back, brace your core, and sit down between your feet. Knees track over the toes and drive through midfoot.',
);

// ───────────────────────── Bodyweight Squat ─────────────────────────

final _bwTop = Pose.both(
  torsoPitch: 4,
  arms: ArmPose(forward: 8, out: 10, elbow: 12),
  legs: LegPose(out: 10, knee: 5),
);

final _bwBottom = Pose.both(
  torsoPitch: 24,
  headPitch: -16,
  // Arms reach straight out at chest height (relative to the leaning torso) to
  // counterbalance the hips.
  arms: ArmPose(forward: 108, out: 12, elbow: 10),
  legs: LegPose(forward: 76, out: 14, knee: 106),
);

final bodyweightSquatDemo = ExerciseDemo(
  id: 'bodyweight-squat',
  title: 'Bodyweight Squat',
  summary: 'The foundational squat pattern. Master the hip hinge, knee tracking and depth here before adding load.',
  category: DemoCategory.lowerBody,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.bodyweight],
  exerciseIds: const ['bodyweightSquat'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.quads, AnatomyMuscle.glutes],
    secondary: [AnatomyMuscle.adductors, AnatomyMuscle.hamstrings],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.calves, AnatomyMuscle.lowerBack],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand tall with feet shoulder-width apart, toes turned out slightly. Extend your arms in front of you for balance.',
      'Stand tall with feet shoulder width apart and toes turned out slightly.',
    ),
    step(
      'Movement',
      'Push your hips back and bend your knees at the same time, lowering smoothly as if sitting into a chair.',
      'Push your hips back and bend your knees together, lowering smoothly.',
    ),
    step(
      'Bottom Position',
      'Lower until your thighs are at least parallel to the floor, keeping your heels down and chest lifted.',
      'Lower until your thighs are parallel to the floor, heels planted and chest lifted.',
    ),
    step(
      'Return',
      'Drive through your whole foot, squeeze your glutes and stand back up tall.',
      'Drive through your feet and squeeze your glutes to stand tall.',
    ),
    step(
      'Breathing',
      'Inhale as you lower, then exhale as you drive back up.',
      'Inhale on the way down, exhale as you stand up.',
    ),
  ],
  breathing: 'Inhale on the descent, exhale as you stand up.',
  tempo: '2 seconds down · 2 seconds up',
  coachCues: const [
    'Sit back and down, not just down.',
    'Keep your heels glued to the floor.',
    'Knees track in line with your second toe.',
  ],
  mistakes: [
    mistake(
      'Knees caving inward',
      'The knees roll towards each other on the way up.',
      'Push the knees out over the toes and spread the floor with your feet.',
      FaultKind.kneeCave,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Heels lifting',
      'Heels come off the floor, tipping your weight forward.',
      'Sit the hips further back until your heels stay down. Try a slightly wider stance.',
      FaultKind.heelLift,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Excessive forward lean',
      'The chest collapses towards the thighs.',
      'Keep your chest tall and lift your arms as a counterbalance.',
      FaultKind.forwardLean,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Half squats',
      'You stop well above parallel, leaving the glutes and quads underworked.',
      'Lower until the hip crease reaches the top of the knee, even if you need to hold a doorframe at first.',
      FaultKind.shallowDepth,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Loss of control',
      'You drop quickly, bounce at the bottom or wobble on the way up instead of staying in charge of the descent.',
      'Lower slowly for two to three seconds, pause briefly at the bottom, then stand up smoothly.',
      FaultKind.lossOfControl,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Wrong foot position',
      'Feet are too narrow, staggered or turned out unevenly, so the knees track to different angles.',
      'Stand with both feet level and symmetrical, shoulder-width apart, toes turned out roughly 15 degrees.',
      FaultKind.footPosition,
      baseFrame: 0,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Squat to a chair or bench, lightly touching it before standing back up.',
  harder: 'Slow the descent to three seconds, pause at the bottom, or hold a dumbbell at your chest.',
  setup: const DemoSetup(sets: 3, reps: 15, restSeconds: 45),
  animation: DemoAnimation(
    keyframes: [
      kf('Stand tall', 'Feet shoulder-width, arms reaching forward for balance.', _bwTop, 0, holdMs: 550),
      kf('Lowering', 'Hips back, knees bending, heels heavy on the floor.', _bwBottom, 1000, holdMs: 350),
      kf('Driving up', 'Push through the whole foot and squeeze the glutes.', _bwTop, 900, holdMs: 150),
    ],
  ),
  cameras: const [DemoCamera.threeQuarter, DemoCamera.side, DemoCamera.front],
  defaultCamera: DemoCamera.threeQuarter,
  props: const {},
  voiceIntro: 'Bodyweight squat. Stand tall with feet shoulder width apart. Push your hips back and bend your knees until your thighs are parallel. Drive through your feet to stand tall.',
);

// ───────────────────────── Jump Squat ─────────────────────────

final _jumpStand = Pose.both(torsoPitch: 4, arms: ArmPose(forward: 4, out: 8, elbow: 10), legs: LegPose(out: 10, knee: 5));

final _jumpLoad = Pose.both(
  torsoPitch: 24,
  headPitch: -16,
  arms: ArmPose(forward: -26, out: 10, elbow: 22),
  legs: LegPose(forward: 44, out: 13, knee: 66),
);

final _jumpLaunch = Pose.both(
  torsoPitch: 6,
  headPitch: -4,
  arms: ArmPose(forward: 100, out: 14, elbow: 16),
  legs: LegPose(out: 8, knee: 6, ankle: 26),
  contacts: const {GroundContact.toes},
  air: 0.05,
);

final _jumpPeak = Pose.both(
  torsoPitch: 2,
  arms: ArmPose(forward: 142, out: 18, elbow: 18),
  legs: LegPose(forward: 16, out: 10, knee: 34, ankle: 24),
  contacts: const {GroundContact.toes},
  air: 0.36,
);

final _jumpLand = Pose.both(
  torsoPitch: 22,
  headPitch: -14,
  arms: ArmPose(forward: 72, out: 14, elbow: 20),
  legs: LegPose(forward: 46, out: 14, knee: 68, ankle: 4),
);

final jumpSquatDemo = ExerciseDemo(
  id: 'jump-squat',
  title: 'Jump Squat',
  summary: 'A bodyweight squat turned explosive: load the hips, jump as high as you can, and absorb the landing softly.',
  category: DemoCategory.lowerBody,
  level: ExperienceLevel.intermediate,
  equipment: const [Equipment.bodyweight],
  exerciseIds: const ['jumpSquat'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.quads, AnatomyMuscle.glutes],
    secondary: [AnatomyMuscle.calves, AnatomyMuscle.hamstrings],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.lowerBack],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand with feet shoulder-width apart and arms at your sides.',
      'Stand with feet shoulder width apart and arms by your sides.',
    ),
    step(
      'Movement',
      'Dip into a quarter squat, swing your arms back, then explode upward, driving your arms overhead as your feet leave the floor.',
      'Dip into a quarter squat, swing your arms back, then jump explosively upward.',
    ),
    step(
      'Bottom Position',
      'Your lowest point is a loaded quarter squat with hips back and chest up. In the air, keep your body long with soft knees.',
      'At the lowest point, hips are back and chest is up. In the air, keep the body long and knees soft.',
    ),
    step(
      'Return',
      'Land on the balls of your feet, then sink back through the hips and knees to absorb the impact before standing.',
      'Land softly on the balls of your feet and sink into the hips to absorb the landing.',
    ),
    step(
      'Breathing',
      'Inhale as you dip, then exhale sharply as you jump.',
      'Inhale as you dip, exhale sharply as you jump.',
    ),
  ],
  breathing: 'Inhale on the dip, exhale forcefully on take-off.',
  tempo: 'Explosive jump · soft, quiet landing',
  coachCues: const [
    'Jump for height, not distance.',
    'Land quietly — that means your muscles absorb the force.',
    'Reset your balance before the next jump.',
  ],
  mistakes: [
    mistake(
      'Landing with locked knees',
      'Stiff legs on landing send the impact straight into the knees and lower back.',
      'Let the knees bend as you land, sitting back into the hips like a mini squat.',
      FaultKind.lockedKnees,
      baseFrame: 4,
      camera: DemoCamera.side,
    ),
    mistake(
      'Knees caving in',
      'The knees buckle inward on the dip or landing.',
      'Push the knees out over the toes throughout the dip and landing.',
      FaultKind.kneeCave,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Shallow dip',
      'You barely bend your knees, so the legs cannot produce real power.',
      'Load the hips to about a quarter squat before jumping.',
      FaultKind.shallowDepth,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Chest collapsing',
      'The torso folds forward on landing and the chest drops.',
      'Keep the chest up and look forward, letting the hips absorb the landing.',
      FaultKind.forwardLean,
      baseFrame: 4,
      camera: DemoCamera.side,
    ),
    mistake(
      'Heels lifting',
      'The weight rolls onto the toes as you load or land, tipping you forward and straining the knees.',
      'Sit the hips back slightly so the whole foot stays planted before you jump and as you land.',
      FaultKind.heelLift,
      baseFrame: 4,
      camera: DemoCamera.side,
    ),
    mistake(
      'Landing out of control',
      'You land heavy and off balance, with the knees collapsing or the torso tipping to one side.',
      'Jump lower and focus on landing softly through the whole foot, absorbing the landing before standing.',
      FaultKind.lossOfControl,
      baseFrame: 4,
      camera: DemoCamera.threeQuarter,
    ),
    mistake(
      'Wrong foot position',
      'Feet land narrow, staggered or turned out unevenly, making the landing unstable.',
      'Set up with feet level and hip-width apart, and land in the same stance you took off from.',
      FaultKind.footPosition,
      baseFrame: 0,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Do a quick squat with a heel raise instead of leaving the floor.',
  harder: 'Add a tuck jump at the peak, or increase to 4 sets of 12.',
  setup: const DemoSetup(sets: 3, reps: 12, restSeconds: 75, note: 'Stop the set if landing quality drops.'),
  animation: DemoAnimation(
    keyframes: [
      kf('Stand tall', 'Stand tall, arms by your sides, ready to load.', _jumpStand, 0, holdMs: 450),
      kf('Load', 'Dip and swing the arms back, hips sitting into a quarter squat.', _jumpLoad, 380, holdMs: 110),
      kf('Take-off', 'Drive through the floor and throw the arms up.', _jumpLaunch, 170),
      kf('Peak', 'Full extension in the air, body long, knees soft.', _jumpPeak, 250, holdMs: 60),
      kf('Landing', 'Land on the balls of your feet and sink into the hips.', _jumpLand, 250, holdMs: 40),
      kf('Absorb', 'Chest up, knees tracking over the toes.', _jumpLoad, 130, holdMs: 80),
      kf('Stand tall', 'Stand tall and reset before the next jump.', _jumpStand, 420, holdMs: 100),
    ],
  ),
  cameras: const [DemoCamera.threeQuarter, DemoCamera.side, DemoCamera.front],
  defaultCamera: DemoCamera.threeQuarter,
  props: const {DemoProp.mat},
  voiceIntro: 'Jump squat. Dip into a quarter squat, swing your arms back, then jump explosively. Land softly on the balls of your feet and sink back into the hips.',
);

// ───────────────────────── Dumbbell Lunge ─────────────────────────

const _bellArms = ArmPose(forward: 4, out: 14, elbow: 10);

final _lungeStand = Pose.both(arms: _bellArms, legs: LegPose(out: 8, knee: 5));

/// Left foot forward, torso upright, front thigh parallel and both knees bent.
const _leftLunge = Pose(
  torsoPitch: 12,
  headPitch: -8,
  leftArm: _bellArms,
  rightArm: _bellArms,
  leftLeg: LegPose(forward: 82, out: 7, knee: 100),
  rightLeg: LegPose(forward: -12, out: 7, knee: 56, ankle: 30),
  contacts: {GroundContact.feet, GroundContact.toes},
);

/// Right foot forward.
final _rightLunge = _leftLunge.mirrored().copyWith(
      leftArm: _bellArms,
      rightArm: _bellArms,
      leftLeg: _leftLunge.rightLeg,
      rightLeg: _leftLunge.leftLeg,
      contacts: const {GroundContact.feet, GroundContact.toes},
    );

/// Weight shifting onto the lead foot mid-step, before lowering.
const _leftStepFwd = Pose(
  torsoPitch: 6,
  headPitch: -4,
  leftArm: _bellArms,
  rightArm: _bellArms,
  leftLeg: LegPose(forward: 34, out: 7, knee: 34),
  rightLeg: LegPose(forward: -6, out: 7, knee: 14, ankle: 20),
  contacts: {GroundContact.feet, GroundContact.toes},
);

final _rightStepFwd = _leftStepFwd.mirrored().copyWith(
      leftArm: _bellArms,
      rightArm: _bellArms,
      contacts: const {GroundContact.feet, GroundContact.toes},
    );

final dumbbellLungeDemo = ExerciseDemo(
  id: 'dumbbell-lunge',
  title: 'Dumbbell Lunge',
  summary: 'A single-leg stride and dip that builds leg strength, balance and hip stability. Step forward, lower under control, and push back to standing.',
  category: DemoCategory.lowerBody,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.dumbbells],
  exerciseIds: const ['dumbbellLunge'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.quads, AnatomyMuscle.glutes],
    secondary: [AnatomyMuscle.hamstrings, AnatomyMuscle.adductors],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.calves, AnatomyMuscle.forearms, AnatomyMuscle.upperBack],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand tall holding a dumbbell in each hand at your sides. Feet hip-width apart, shoulders back and core braced.',
      'Stand tall with a dumbbell in each hand at your sides.',
    ),
    step(
      'Movement',
      'Step one foot forward and lower straight down until both knees are bent to about ninety degrees.',
      'Step forward with one foot and lower straight down until both knees are bent to ninety degrees.',
    ),
    step(
      'Bottom Position',
      'Front thigh is parallel to the floor with the front knee stacked over the ankle. Back knee hovers just above the floor.',
      'At the bottom, the front thigh is parallel to the floor and the back knee hovers above the ground.',
    ),
    step(
      'Return',
      'Push through the front heel to stand back up, bringing the back foot forward to meet the front. Alternate legs each repetition.',
      'Push through the front heel to stand up, then alternate legs.',
    ),
    step(
      'Breathing',
      'Inhale as you step and lower, exhale as you push back up.',
      'Inhale as you lower, exhale as you push back up.',
    ),
  ],
  breathing: 'Inhale on the way down, exhale as you drive up.',
  tempo: '2 seconds down · 1 second up · controlled step',
  coachCues: const [
    'Step onto a rail — keep the front foot flat and solid.',
    'Lower straight down, not forward.',
    'Keep your torso tall and ribs stacked over your hips.',
  ],
  mistakes: [
    mistake(
      'Front knee caving in',
      'The front knee drifts inward as you push back up.',
      'Keep the front knee tracking over the middle toes and press through the whole foot.',
      FaultKind.kneeCave,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Leaning forward',
      'The chest tips over the front thigh, loading the back.',
      'Stay tall through the torso and brace the core before you step.',
      FaultKind.forwardLean,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Short stride',
      'A narrow stride jams the front knee way past the toes and lifts the back heel high.',
      'Take a longer step so the front shin stays close to vertical at the bottom.',
      FaultKind.kneeOverToe,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Uneven feet',
      'Feet are turned out or staggered inconsistently, twisting the knees.',
      'Point both feet straight ahead or at the same slight angle, with the back foot rolling onto its toes.',
      FaultKind.footPosition,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Drop the dumbbells and hold a wall or chair for balance, or do reverse lunges instead.',
  harder: 'Hold heavier dumbbells, pause for two seconds at the bottom, or finish each rep with a step-through lunge.',
  setup: const DemoSetup(sets: 3, reps: 10, restSeconds: 75, unit: 'reps', note: '10 reps per leg.'),
  animation: DemoAnimation(
    keyframes: [
      kf('Stand tall', 'Dumbbells at your sides, core braced, chest tall.', _lungeStand, 0, holdMs: 500),
      kf('Step forward', 'Take a long step forward and plant the whole front foot.', _leftStepFwd, 400),
      kf('Left lunge', 'Lower straight down. Front thigh parallel, back knee hovering.', _leftLunge, 520, holdMs: 420),
      kf('Push back', 'Drive through the front heel and bring the back foot forward.', _lungeStand, 700, holdMs: 220),
      kf('Step forward', 'Other leg steps forward and plants the whole foot.', _rightStepFwd, 400),
      kf('Right lunge', 'Lower with the same control on the other side.', _rightLunge, 520, holdMs: 420),
      kf('Push back', 'Push through the front heel and stand tall.', _lungeStand, 700, holdMs: 100),
    ],
  ),
  cameras: const [DemoCamera.threeQuarter, DemoCamera.side, DemoCamera.front],
  defaultCamera: DemoCamera.threeQuarter,
  props: const {DemoProp.dumbbells},
  voiceIntro: 'Dumbbell lunge. Stand tall with a dumbbell in each hand. Step forward and lower straight down until the front thigh is parallel to the floor. Push through the front heel to stand up, then alternate legs.',
  isUnilateral: true,
);

// ───────────────────────── Reverse Lunge ─────────────────────────

/// Left leg stepped back, right leg loaded in front.
const _leftBackLunge = Pose(
  torsoPitch: 14,
  headPitch: -10,
  leftArm: _bellArms,
  rightArm: _bellArms,
  rightLeg: LegPose(forward: 82, out: 7, knee: 100),
  leftLeg: LegPose(forward: -14, out: 7, knee: 58, ankle: 30),
  contacts: {GroundContact.feet, GroundContact.toes},
);

final _rightBackLunge = _leftBackLunge.mirrored().copyWith(
      leftArm: _bellArms,
      rightArm: _bellArms,
      leftLeg: _leftBackLunge.rightLeg,
      rightLeg: _leftBackLunge.leftLeg,
      contacts: const {GroundContact.feet, GroundContact.toes},
    );

/// Left foot reaching back with the heel lifted, before lowering.
const _leftStepBack = Pose(
  torsoPitch: 12,
  headPitch: -6,
  leftArm: _bellArms,
  rightArm: _bellArms,
  rightLeg: LegPose(forward: 14, out: 8, knee: 20),
  leftLeg: LegPose(forward: -18, out: 6, knee: 16, ankle: 24),
  contacts: {GroundContact.feet, GroundContact.toes},
);

final _rightStepBack = _leftStepBack.mirrored().copyWith(
      leftArm: _bellArms,
      rightArm: _bellArms,
      leftLeg: _leftStepBack.rightLeg,
      rightLeg: _leftStepBack.leftLeg,
      contacts: const {GroundContact.feet, GroundContact.toes},
    );

final reverseLungeDemo = ExerciseDemo(
  id: 'reverse-lunge',
  title: 'Reverse Lunge',
  summary: 'Step backwards into a lunge instead of forwards. The reverse lunge is kinder to the knees and easier to keep upright while still training both legs hard.',
  category: DemoCategory.lowerBody,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.dumbbells],
  exerciseIds: const ['reverseLunge'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.glutes, AnatomyMuscle.quads],
    secondary: [AnatomyMuscle.hamstrings, AnatomyMuscle.adductors],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.calves, AnatomyMuscle.hipFlexors, AnatomyMuscle.forearms],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand tall with a dumbbell in each hand, feet hip-width apart and core braced.',
      'Stand tall with a dumbbell in each hand and brace your core.',
    ),
    step(
      'Movement',
      'Step one foot straight back and lower your body until both knees form right angles.',
      'Step one foot straight back and lower until both knees form right angles.',
    ),
    step(
      'Bottom Position',
      'The front thigh is parallel to the floor with the shin roughly vertical. The back knee hovers above the ground and the back heel is lifted.',
      'Front thigh parallel to the floor, back knee hovering above the ground.',
    ),
    step(
      'Return',
      'Push through the front heel and step the back foot forward to return to standing. Alternate sides.',
      'Push through the front heel and step back up to standing. Alternate sides.',
    ),
    step(
      'Breathing',
      'Inhale as you step back and lower, exhale as you drive back to standing.',
      'Inhale stepping back, exhale as you drive up.',
    ),
  ],
  breathing: 'Inhale on the step back, exhale as you return to standing.',
  tempo: 'Step back · 2 seconds down · 1 second up',
  coachCues: const [
    'Step back onto a line to keep your hips square.',
    'Let the front shin stay nearly vertical.',
    'Push the floor away with the front heel.',
  ],
  mistakes: [
    mistake(
      'Front knee caving in',
      'The front knee rolls inward on the way up.',
      'Track the front knee over the middle toes and keep the foot planted.',
      FaultKind.kneeCave,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Leaning forward',
      'The chest drops over the front thigh and the hips shift backwards.',
      'Stay stacked and lower straight down; keep your gaze forward.',
      FaultKind.forwardLean,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Front heel lifting',
      'Weight shifts onto the front toes, overloading the knee.',
      'Sit back into the front heel and take a slightly longer step back.',
      FaultKind.heelLift,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Feet in a tight line',
      'The feet cross onto a tightrope, making balance wobbly.',
      'Keep a hip-width gap between your feet like walking on train tracks.',
      FaultKind.footPosition,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Do bodyweight reverse lunges while holding a wall or chair for balance.',
  harder: 'Pause for two seconds at the bottom or hold heavier dumbbells.',
  setup: const DemoSetup(sets: 3, reps: 10, restSeconds: 75, note: '10 reps per leg.'),
  animation: DemoAnimation(
    keyframes: [
      kf('Stand tall', 'Dumbbells at your sides, ribs stacked over hips.', _lungeStand, 0, holdMs: 500),
      kf('Step back', 'Reach one foot straight back, weight staying over the front leg.', _leftStepBack, 520),
      kf('Left lunge', 'Lower until the front thigh is parallel and the back knee hovers.', _leftBackLunge, 520, holdMs: 420),
      kf('Push back', 'Drive through the front heel and step the back foot forward.', _lungeStand, 720, holdMs: 220),
      kf('Step back', 'Other foot reaches straight back onto the same line.', _rightStepBack, 520),
      kf('Right lunge', 'Lower under control, torso tall, front knee over the toes.', _rightBackLunge, 520, holdMs: 420),
      kf('Push back', 'Push through the front heel and stand tall.', _lungeStand, 720, holdMs: 100),
    ],
  ),
  cameras: const [DemoCamera.threeQuarter, DemoCamera.side, DemoCamera.front],
  defaultCamera: DemoCamera.threeQuarter,
  props: const {DemoProp.dumbbells},
  voiceIntro: 'Reverse lunge. Stand tall with dumbbells at your sides. Step one foot straight back and lower until the front thigh is parallel to the floor. Push through the front heel to return to standing, then alternate sides.',
  isUnilateral: true,
);

// ───────────────────────── Bulgarian Split Squat ─────────────────────────

const _bulgarianStand = Pose(
  rootZ: 0.04,
  torsoPitch: 8,
  headPitch: -4,
  leftArm: _bellArms,
  rightArm: _bellArms,
  rightLeg: LegPose(forward: 38, out: 7, knee: 60),
  leftLeg: LegPose(forward: -20, out: 7, knee: 94, ankle: 26),
  contacts: {GroundContact.feet},
);

const _bulgarianBottom = Pose(
  rootZ: 0.04,
  torsoPitch: 26,
  headPitch: -18,
  leftArm: _bellArms,
  rightArm: _bellArms,
  rightLeg: LegPose(forward: 84, out: 7, knee: 102),
  leftLeg: LegPose(forward: -42, out: 8, knee: 108, ankle: 26),
  contacts: {GroundContact.feet},
);

final bulgarianSplitSquatDemo = ExerciseDemo(
  id: 'bulgarian-split-squat',
  title: 'Bulgarian Split Squat',
  summary: 'A rear-foot-elevated split squat that hammers one leg at a time: quads, glutes and balance all in a single, humbling rep.',
  category: DemoCategory.lowerBody,
  level: ExperienceLevel.advanced,
  equipment: const [Equipment.dumbbells, Equipment.bench],
  exerciseIds: const ['bulgarianSplitSquat'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.quads, AnatomyMuscle.glutes],
    secondary: [AnatomyMuscle.adductors, AnatomyMuscle.hamstrings],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.calves, AnatomyMuscle.lowerBack, AnatomyMuscle.hipFlexors],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand a stride in front of a bench. Place the top of one foot on the bench behind you and hold a dumbbell in each hand.',
      'Stand a stride in front of a bench, rest one foot on it behind you, and hold a dumbbell in each hand.',
    ),
    step(
      'Movement',
      'Lower straight down by bending the front knee and letting the back knee travel towards the floor.',
      'Lower straight down, bending the front knee and letting the back knee travel towards the floor.',
    ),
    step(
      'Bottom Position',
      'Front thigh is parallel to the floor, front shin close to vertical and the back knee just above the ground.',
      'At the bottom, the front thigh is parallel to the floor and the back knee is just above the ground.',
    ),
    step(
      'Return',
      'Drive through the whole front foot to stand back up, squeezing the front glute at the top. Complete all reps, then switch legs.',
      'Drive through the front foot to stand up and squeeze the glute. Finish the set, then switch legs.',
    ),
    step(
      'Breathing',
      'Inhale as you lower, exhale as you drive back up.',
      'Inhale on the way down, exhale as you drive up.',
    ),
  ],
  breathing: 'Inhale on the descent, exhale on the drive up.',
  tempo: '3 seconds down · brief pause · 1 second up',
  coachCues: const [
    'Most of your weight stays through the front foot.',
    'Lean your torso slightly forward to keep the glute loaded.',
    'Keep the front knee tracking over the middle toes.',
  ],
  mistakes: [
    mistake(
      'Front knee caving in',
      'The front knee dives inward under load.',
      'Push the knee out over the toes and spread the front foot into the floor.',
      FaultKind.kneeCave,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Pushing off the back foot',
      'The back leg does most of the work, taking tension off the front leg.',
      'Think of the back foot as a kickstand only — drive through the front leg.',
      FaultKind.halfRep,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Leaning too far forward',
      'The chest collapses towards the front knee.',
      'Stay tall and lower straight down instead of pushing forward.',
      FaultKind.forwardLean,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Front heel lifting',
      'Weight rolls onto the toes of the front foot.',
      'Sit back slightly and keep the whole front foot glued to the floor.',
      FaultKind.heelLift,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Dropping out of control',
      'Rushing the descent throws off balance and bangs the back knee into the floor.',
      'Take a full three seconds down, kiss the bottom softly, and pause before driving up.',
      FaultKind.lossOfControl,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Stance too narrow or too close',
      'Standing on a tightrope ruins balance and crowds the front knee past the toes.',
      'Step out to hip width and far enough forward that the front shin stays near vertical.',
      FaultKind.footPosition,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Use bodyweight only, hold one dumbbell, or lower the bench height.',
  harder: 'Pause for two seconds at the bottom or increase the dumbbell weight.',
  setup: const DemoSetup(sets: 3, reps: 8, restSeconds: 90, note: '8 reps per leg.'),
  animation: DemoAnimation(
    keyframes: [
      kf('Split stance', 'Front foot flat, rear foot resting on the bench, chest tall.', _bulgarianStand, 0, holdMs: 600),
      kf('Lowering', 'Sink straight down; the front knee bends and the back knee drops.', _bulgarianBottom, 1000, holdMs: 500),
      kf('Driving up', 'Push through the whole front foot and squeeze the glute.', _bulgarianStand, 850, holdMs: 150),
    ],
  ),
  cameras: const [DemoCamera.side, DemoCamera.threeQuarter, DemoCamera.front],
  defaultCamera: DemoCamera.side,
  props: const {DemoProp.bench, DemoProp.dumbbells},
  voiceIntro: 'Bulgarian split squat. Rest the top of one foot on a bench behind you. Lower straight down until the front thigh is parallel to the floor, then drive through the front foot to stand up.',
  isUnilateral: true,
);

// ───────────────────────── Glute Bridge ─────────────────────────


const _bridgeBottom = Pose(
  bodyPitch: -90,
  headPitch: 6,
  leftArm: ArmPose(forward: 0, out: 24, elbow: 10),
  rightArm: ArmPose(forward: 0, out: 24, elbow: 10),
  leftLeg: LegPose(forward: 62, out: 12, knee: 112, ankle: 90),
  rightLeg: LegPose(forward: 62, out: 12, knee: 112, ankle: 90),
  contacts: {GroundContact.feet, GroundContact.glutes, GroundContact.back},
);

const _bridgeTop = Pose(
  bodyPitch: -122,
  headPitch: 10,
  leftArm: ArmPose(forward: -10, out: 14, elbow: 10),
  rightArm: ArmPose(forward: -10, out: 14, elbow: 10),
  leftLeg: LegPose(forward: -4, out: 12, knee: 96, ankle: 172),
  rightLeg: LegPose(forward: -4, out: 12, knee: 96, ankle: 172),
  contacts: {GroundContact.feet, GroundContact.back},
);

final gluteBridgeDemo = ExerciseDemo(
  id: 'glute-bridge',
  title: 'Glute Bridge',
  summary: 'A floor-based hip extension that wakes up the glutes and hamstrings without loading the spine. Perfect as a warm-up or finisher.',
  category: DemoCategory.lowerBody,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.bodyweight, Equipment.mat],
  exerciseIds: const ['gluteBridge'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.glutes, AnatomyMuscle.hamstrings],
    secondary: [AnatomyMuscle.lowerBack],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.quads, AnatomyMuscle.calves],
  ),
  instructions: [
    step(
      'Starting Position',
      'Lie on your back with knees bent and feet flat on the floor, hip-width apart. Arms rest at your sides, palms down.',
      'Lie on your back with knees bent and feet flat on the floor, about hip width apart.',
    ),
    step(
      'Movement',
      'Squeeze your glutes and press through your heels to lift your hips towards the ceiling.',
      'Squeeze your glutes and press through your heels to lift your hips.',
    ),
    step(
      'Bottom Position',
      'At the top, your hips, knees and shoulders form a straight line from knees to shoulders. Hold the squeeze without arching your lower back.',
      'At the top, your body forms a straight line from knees to shoulders and your glutes are fully squeezed.',
    ),
    step(
      'Return',
      'Lower your hips slowly back to the floor until you feel a light stretch, then repeat.',
      'Lower your hips slowly back to the floor and repeat.',
    ),
    step(
      'Breathing',
      'Exhale as you lift your hips, inhale as you lower them.',
      'Exhale as you lift, inhale as you lower.',
    ),
  ],
  breathing: 'Exhale on the lift, inhale on the lower.',
  tempo: '1 second up · 2 second squeeze · 2 seconds down',
  coachCues: const [
    'Push the floor away with your heels.',
    'Think "tuck and lift" — don\'t hyperextend your lower back.',
    'Squeeze the glutes as if holding a coin between them.',
  ],
  mistakes: [
    mistake(
      'Overarching the lower back',
      'The hips lift by arching the lower back rather than extending the hips.',
      'Tuck the pelvis slightly and stop when hips, knees and shoulders form a straight line.',
      FaultKind.hipRise,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Not lifting high enough',
      'A small, partial lift never reaches full hip extension.',
      'Drive your hips up until your body forms a straight line from knees to shoulders.',
      FaultKind.halfRep,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Feet too far away',
      'With feet reaching far forward, the hamstrings cramp and the glutes switch off.',
      'Bring your heels closer so your shins are roughly vertical at the top.',
      FaultKind.kneeBend,
      baseFrame: 0,
      camera: DemoCamera.side,
    ),
    mistake(
      'Knees flaring or caving',
      'Knees fall in or splay wide at the top.',
      'Keep the knees tracking over the toes with feet hip-width apart.',
      FaultKind.kneeCave,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Reduce the range and lift only halfway, or hold the top for one second.',
  harder: 'Pause for three seconds at the top, or do single-leg bridges with one foot lifted.',
  setup: const DemoSetup(sets: 3, reps: 15, restSeconds: 45),
  animation: DemoAnimation(
    keyframes: [
      kf('Set up', 'Knees bent, feet flat, arms resting by your sides.', _bridgeBottom, 0, holdMs: 550),
      kf('Lifting', 'Press through the heels and squeeze the glutes to lift the hips.', _bridgeTop, 850, holdMs: 650),
      kf('Lowering', 'Lower the hips slowly back towards the floor.', _bridgeBottom, 950, holdMs: 150),
    ],
  ),
  cameras: const [DemoCamera.side, DemoCamera.threeQuarter, DemoCamera.front],
  defaultCamera: DemoCamera.side,
  props: const {DemoProp.mat},
  voiceIntro: 'Glute bridge. Lie on your back with knees bent and feet flat on the floor. Squeeze your glutes and press through your heels to lift your hips until your body forms a straight line from knees to shoulders, then lower slowly.',
);

// ───────────────────────── Standing Calf Raise ─────────────────────────

final _calfDown = Pose.both(arms: ArmPose(forward: 2, out: 8, elbow: 14), legs: LegPose(out: 6, knee: 3));

final _calfUp = Pose.both(
  arms: ArmPose(forward: 2, out: 8, elbow: 14),
  legs: LegPose(out: 6, knee: 3, ankle: 44),
  contacts: const {GroundContact.toes},
);

final calfRaiseDemo = ExerciseDemo(
  id: 'calf-raise',
  title: 'Standing Calf Raise',
  summary: 'Rise onto the balls of your feet, pause at the top, and lower for a deep stretch to build resilient calves and ankles.',
  category: DemoCategory.lowerBody,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.bodyweight],
  exerciseIds: const ['calfRaise'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.calves],
    secondary: [AnatomyMuscle.quads],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.glutes],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand tall with feet hip-width apart, toes pointing forward and hands on your hips or lightly on a wall for balance.',
      'Stand tall with feet hip width apart and toes pointing forward.',
    ),
    step(
      'Movement',
      'Press through the balls of your feet and lift your heels as high as you can.',
      'Press through the balls of your feet and lift your heels as high as you can.',
    ),
    step(
      'Bottom Position',
      'Pause briefly at the very top, balancing on the big toe side of the ball of each foot.',
      'Pause at the top for a moment, keeping your weight over the big toe side.',
    ),
    step(
      'Return',
      'Lower your heels slowly, taking three seconds to reach the floor, then repeat.',
      'Lower your heels slowly over three seconds and repeat.',
    ),
    step(
      'Breathing',
      'Exhale as you rise, inhale as you lower.',
      'Exhale as you rise, inhale as you lower.',
    ),
  ],
  breathing: 'Exhale on the rise, inhale on the slow lower.',
  tempo: '1 second up · 1 second squeeze · 3 seconds down',
  coachCues: const [
    'Reach for the ceiling with your heels.',
    'Keep the ankles tracking straight, not rolling out.',
    'Use a wall only for balance, not for support.',
  ],
  mistakes: [
    mistake(
      'Partial range',
      'You only rise halfway, so the calves never fully shorten.',
      'Rise as high as you can onto your toes and pause for a full second.',
      FaultKind.halfRep,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Rolling onto the outer toes',
      'The ankles roll outward onto the little toes, stressing the ankle ligaments.',
      'Keep weight centred on the big toe side and press straight up.',
      FaultKind.footPosition,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Bending the knees',
      'The knees bend to help lift the heels.',
      'Keep a soft but fixed knee angle and move only at the ankles.',
      FaultKind.kneeBend,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Bouncing the reps',
      'Fast bouncing uses the Achilles tendon like a spring instead of loading the muscle.',
      'Pause at the top and take three seconds to lower each rep.',
      FaultKind.shallowDepth,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
  ],
  easier: 'Hold a wall or chair for balance, or do the raises seated with knees on a pad.',
  harder: 'Do them on a step for extra range, pause at the top for two seconds, or hold a dumbbell in one hand.',
  setup: const DemoSetup(sets: 4, reps: 15, restSeconds: 45),
  animation: DemoAnimation(
    keyframes: [
      kf('Stand tall', 'Feet hip-width, toes forward, weight balanced.', _calfDown, 0, holdMs: 450),
      kf('Rising', 'Press through the balls of your feet and lift your heels as high as you can.', _calfUp, 480, holdMs: 700),
      kf('Lowering', 'Lower the heels slowly, feeling a stretch at the bottom.', _calfDown, 1050, holdMs: 150),
    ],
  ),
  cameras: const [DemoCamera.side, DemoCamera.threeQuarter, DemoCamera.front],
  defaultCamera: DemoCamera.side,
  props: const {},
  voiceIntro: 'Standing calf raise. Stand tall with feet hip width apart. Press through the balls of your feet to lift your heels as high as you can, pause, then lower slowly over three seconds.',
);

final lowerBodyDemos = <ExerciseDemo>[
  barbellBackSquatDemo,
  bodyweightSquatDemo,
  jumpSquatDemo,
  dumbbellLungeDemo,
  reverseLungeDemo,
  bulgarianSplitSquatDemo,
  gluteBridgeDemo,
  calfRaiseDemo,
];
