import '../../models/enums.dart';
import '../anatomy.dart';
import '../exercise_demo.dart';
import '../pose.dart';
import 'demo_kit.dart';

/// Full-body demonstrations: conditioning staples and the two classic hinges.

// ------------------------- Burpee -------------------------

final _burpeeStand = Pose.both(
  torsoPitch: 3,
  arms: ArmPose(forward: 4, out: 8, elbow: 10),
  legs: LegPose(out: 9, knee: 5),
);

final _burpeeSquat = Pose.both(
  rootY: -0.28,
  torsoPitch: 58,
  headPitch: -34,
  arms: ArmPose(forward: 76, out: 16, elbow: 8),
  legs: LegPose(forward: 74, out: 14, knee: 112, ankle: 12),
);

final _burpeePlank = Pose.both(
  bodyPitch: 84,
  torsoPitch: 2,
  headPitch: -36,
  arms: ArmPose(forward: 84, out: 16, elbow: 6),
  legs: LegPose(forward: 4, out: 8, knee: 8, ankle: 25),
  contacts: const {GroundContact.hands, GroundContact.toes},
);

final _burpeeTuck = Pose.both(
  air: 0.16,
  torsoPitch: 34,
  headPitch: -20,
  arms: ArmPose(forward: 8, out: 12, elbow: 20),
  legs: LegPose(forward: 86, out: 16, knee: 116, ankle: 16),
  contacts: const {GroundContact.toes},
);

final _burpeeJump = Pose.both(
  air: 0.34,
  torsoPitch: 2,
  arms: ArmPose(forward: 168, out: 16, elbow: 8),
  legs: LegPose(out: 8, knee: 8, ankle: 28),
  contacts: const {GroundContact.toes},
);

final burpeeDemo = ExerciseDemo(
  id: 'burpee',
  title: 'Burpee',
  summary: 'A squat, a plank, a hop and a jump stacked into one full-body conditioning rep. Move with rhythm and keep every position controlled.',
  category: DemoCategory.fullBody,
  level: ExperienceLevel.intermediate,
  equipment: const [Equipment.bodyweight, Equipment.mat],
  exerciseIds: const ['burpee'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.quads, AnatomyMuscle.glutes, AnatomyMuscle.chest],
    secondary: [AnatomyMuscle.triceps, AnatomyMuscle.shoulders, AnatomyMuscle.calves],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.lowerBack, AnatomyMuscle.obliques],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand tall with feet hip-width apart and arms by your sides. Brace your core and set your gaze ahead.',
      'Stand tall with feet hip width apart and arms by your sides.',
    ),
    step(
      'Movement',
      'Squat down and place both hands on the floor just outside your feet. Jump or step your feet back to a strong high plank with hands under your shoulders.',
      'Squat down, plant your hands on the floor, then jump or step your feet back to a high plank.',
    ),
    step(
      'Bottom Position',
      'In the plank your chest is over your hands and your body forms a straight line. From there jump both feet back towards your hands, landing in a compact squat.',
      'Hold a strong plank with your chest over your hands, then jump your feet back under you into a compact squat.',
    ),
    step(
      'Return',
      'Drive through your whole foot, stand tall and finish with a small jump, reaching both arms overhead. Land softly with bent knees and reset.',
      'Drive up out of the squat, jump with your arms overhead, and land softly with bent knees.',
    ),
    step(
      'Breathing',
      'Exhale as you plant your hands and kick back. Take a quick breath in the plank, then exhale sharply as you jump up.',
      'Exhale as you kick back, inhale briefly in the plank, and exhale as you jump up.',
    ),
  ],
  breathing: 'Exhale on the kick-back and the jump, inhale briefly in the plank.',
  tempo: 'Controlled descent into the plank, then a fast, rhythmic jump out.',
  coachCues: const [
    'Hands stay under your shoulders in the plank.',
    'Keep your belly tight so the lower back does not dip.',
    'Land quietly with soft knees before the next rep.',
  ],
  mistakes: [
    mistake(
      'Hips sagging',
      'The belly drops towards the floor when you hit the plank, loading the lower back.',
      'Brace hard before your feet land and squeeze your glutes so shoulders, hips and heels stay in one line.',
      FaultKind.hipSag,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
    mistake(
      'Hips piking up',
      'The hips shoot high in the plank, so the shoulders and arms do not carry the load.',
      'Lower your hips until your chest, hips and heels form a straight line from head to heels.',
      FaultKind.hipRise,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
    mistake(
      'Elbows flaring',
      'Elbows turn out to ninety degrees in the plank, putting extra strain on the shoulders.',
      'Keep your elbows at about forty-five degrees with your chest directly between your hands.',
      FaultKind.elbowFlare,
      baseFrame: 2,
      camera: DemoCamera.front,
    ),
    mistake(
      'Landing stiff-legged',
      'You land from the jump with straight, locked knees and a heavy thud.',
      'Land on the middle of your feet, let your hips and knees bend to absorb the impact, then stand tall.',
      FaultKind.lockedKnees,
      baseFrame: 4,
      camera: DemoCamera.threeQuarter,
    ),
    mistake(
      'Rounded lower back in the squat',
      'The spine curls as you fold down to put your hands on the floor.',
      'Hinge at the hips first, keep your chest long, and step your feet wider if you cannot reach the floor cleanly.',
      FaultKind.roundedBack,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
  ],
  easier: 'Step one foot back at a time, skip the jump at the top and simply stand tall with arms overhead.',
  harder: 'Add a push-up in the plank, speed up the rhythm, or finish each rep with a tuck jump.',
  setup: const DemoSetup(sets: 3, reps: 10, restSeconds: 75, note: 'Keep each rep crisp; stop when your plank position starts to break down.'),
  animation: DemoAnimation(
    keyframes: [
      kf('Stand tall', 'Feet hip-width, core braced, eyes ahead.', _burpeeStand, 0, holdMs: 450),
      kf('Hands down', 'Hinge and squat to plant both hands under your shoulders.', _burpeeSquat, 520),
      kf('High plank', 'Kick both feet back; straight line from head to heels.', _burpeePlank, 440, holdMs: 220),
      kf('Feet back in', 'Snap both feet under your hips into a compact squat.', _burpeeSquat, 420),
      kf('Jump and reach', 'Drive up, jump tall and sweep your arms overhead.', _burpeeJump, 360, holdMs: 140),
      kf('Soft landing', 'Land with soft knees, absorb the landing.', _burpeeTuck, 300, holdMs: 80),
      kf('Stand tall', 'Stand back up tall, arms by your sides, ready for the next rep.', _burpeeStand, 420, holdMs: 100),
    ],
  ),
  cameras: const [DemoCamera.threeQuarter, DemoCamera.side, DemoCamera.front],
  defaultCamera: DemoCamera.side,
  props: const {DemoProp.mat},
  voiceIntro: 'Burpee. From standing, squat down and plant your hands under your shoulders. Kick your feet back to a strong plank, jump them back in, then drive up and jump with your arms overhead. Land softly and repeat.',
);

// ------------------------- Jumping Jacks -------------------------

final _jackClosed = Pose.both(
  torsoPitch: 2,
  arms: ArmPose(forward: 2, out: 6, elbow: 8),
  legs: LegPose(out: 4, knee: 4),
);

final _jackPush = Pose.both(
  air: 0.06,
  torsoPitch: 2,
  arms: ArmPose(forward: 6, out: 72, elbow: 22),
  legs: LegPose(out: 14, knee: 18, ankle: 16),
  contacts: const {GroundContact.toes},
);

final _jackOpen = Pose.both(
  air: 0.16,
  torsoPitch: 1,
  arms: ArmPose(forward: 4, out: 152, elbow: 6),
  legs: LegPose(out: 27, knee: 6, ankle: 22),
  contacts: const {GroundContact.toes},
);

final _jackLand = Pose.both(
  torsoPitch: 4,
  arms: ArmPose(forward: 4, out: 122, elbow: 20),
  legs: LegPose(out: 22, knee: 28, ankle: 2),
);

final jumpingJackDemo = ExerciseDemo(
  id: 'jumping-jack',
  title: 'Jumping Jacks',
  summary: 'A classic full-body warm-up: jump the feet wide while sweeping the arms overhead, then jump back to the start in a steady rhythm.',
  category: DemoCategory.fullBody,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.bodyweight],
  exerciseIds: const ['jumpingJack'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.calves, AnatomyMuscle.shoulders],
    secondary: [AnatomyMuscle.quads, AnatomyMuscle.adductors, AnatomyMuscle.glutes],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.upperBack],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand tall with feet together, arms relaxed at your sides and elbows softly bent. Brace your core and keep your chest lifted.',
      'Stand tall with feet together and arms by your sides.',
    ),
    step(
      'Movement',
      'Push through the balls of your feet and jump the feet out to about shoulder-width or slightly wider while sweeping both arms out and overhead.',
      'Jump your feet out wide as you sweep both arms out to the sides and overhead.',
    ),
    step(
      'Bottom Position',
      'The open position is the bottom of the jack: knees softly bent, feet landed flat and arms reaching high without arching your back.',
      'Land softly with feet wide and arms reaching high, without arching your back.',
    ),
    step(
      'Return',
      'Push off again and jump the feet back together while bringing the arms back down to your sides. Keep the rhythm smooth and even.',
      'Jump back to the start, bringing your feet together and your arms down to your sides.',
    ),
    step(
      'Breathing',
      'Breathe steadily throughout. Inhale as the arms rise and exhale as they come back down.',
      'Keep breathing steadily. Inhale as your arms rise and exhale as they come down.',
    ),
  ],
  breathing: 'Steady rhythm: inhale arms up, exhale arms down.',
  tempo: 'Two smooth jumps per second, keeping the landing light.',
  coachCues: const [
    'Land softly on the middle of your foot, then push off again.',
    'Sweep the arms out wide rather than lifting them straight in front.',
    'Keep the knees soft and the ribcage down.',
  ],
  mistakes: [
    mistake(
      'Locked knees on landing',
      'The legs stay rigid as you land, sending the impact straight into the knees and lower back.',
      'Let the knees bend slightly as your feet touch down and sink into the landing like a soft spring.',
      FaultKind.lockedKnees,
      baseFrame: 3,
      camera: DemoCamera.front,
    ),
    mistake(
      'Shrugging the shoulders',
      'The shoulders creep up towards the ears as the arms lift overhead.',
      'Keep the shoulders down away from your ears and let the shoulder blades rotate upward as the arms rise.',
      FaultKind.shoulderShrug,
      baseFrame: 2,
      camera: DemoCamera.front,
    ),
    mistake(
      'Arms only half way',
      'The hands stop around shoulder height, so the movement becomes a small arm swing.',
      'Sweep the arms all the way overhead with soft elbows so the hands nearly meet above your head.',
      FaultKind.halfRep,
      baseFrame: 2,
      camera: DemoCamera.front,
    ),
    mistake(
      'Hunched posture',
      'The upper back rounds and the head pokes forward during the movement.',
      'Stand tall, lengthen the back of your neck, and keep your gaze straight ahead.',
      FaultKind.roundedBack,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
    mistake(
      'Uneven or narrow landing',
      'The feet land unevenly or barely wider than the hips, making the landing wobbly.',
      'Aim to land with both feet level and outside hip width, with toes pointing forward.',
      FaultKind.footPosition,
      baseFrame: 3,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Step one foot out at a time and raise the arms without jumping, or do half jacks with a smaller range.',
  harder: 'Increase the pace, add a light resistance band around the thighs, or perform plyo jacks with a deeper squat landing.',
  setup: const DemoSetup(sets: 3, reps: 30, restSeconds: 45, unit: 'sec', note: 'Use a steady pace you can keep for the full interval.'),
  animation: DemoAnimation(
    keyframes: [
      kf('Feet together', 'Stand tall, arms by your sides, knees soft.', _jackClosed, 0, holdMs: 280),
      kf('Pushing off', 'Load the ankles and start sweeping the arms out.', _jackPush, 240),
      kf('Open position', 'Feet wide and arms overhead in a tall star.', _jackOpen, 260, holdMs: 110),
      kf('Falling', 'Bring the arms down as the feet travel back in.', _jackPush, 240),
      kf('Soft landing', 'Feet together, knees absorb the landing.', _jackLand, 220),
      kf('Reset', 'Stand tall and immediately load for the next jump.', _jackClosed, 260, holdMs: 60),
    ],
  ),
  cameras: const [DemoCamera.front, DemoCamera.threeQuarter, DemoCamera.side],
  defaultCamera: DemoCamera.front,
  props: const {},
  voiceIntro: 'Jumping jacks. Start tall with your feet together. Jump your feet out wide while sweeping your arms overhead, then jump back to the start. Land softly and keep a steady rhythm.',
);

// ------------------------- High Knees -------------------------

final _kneeDriveL = Pose(
  rootY: 0.03,
  torsoPitch: 8,
  headPitch: -4,
  leftLeg: const LegPose(forward: 94, out: 4, knee: 102, ankle: 14),
  rightLeg: const LegPose(forward: -12, out: 4, knee: 22, ankle: 26),
  leftArm: const ArmPose(forward: -32, out: 8, elbow: 88),
  rightArm: const ArmPose(forward: 46, out: 8, elbow: 96),
  contacts: const {GroundContact.toes},
  air: 0.025,
);

final _kneeDriveR = _kneeDriveL.mirrored();

final _kneeLand = Pose.both(
  torsoPitch: 10,
  headPitch: -6,
  arms: ArmPose(forward: 12, out: 8, elbow: 86),
  legs: LegPose(out: 5, knee: 26, ankle: 16),
  contacts: const {GroundContact.toes},
);

final highKneesDemo = ExerciseDemo(
  id: 'high-knees',
  title: 'High Knees',
  summary: 'A fast-paced running drill in place: drive each knee to hip height, pump the opposite arm and stay light on your feet.',
  category: DemoCategory.fullBody,
  level: ExperienceLevel.beginner,
  equipment: const [Equipment.bodyweight],
  exerciseIds: const ['highKnees'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.hipFlexors, AnatomyMuscle.quads, AnatomyMuscle.calves],
    secondary: [AnatomyMuscle.abs, AnatomyMuscle.glutes, AnatomyMuscle.hamstrings],
    stabilizers: [AnatomyMuscle.lowerBack, AnatomyMuscle.shoulders],
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand tall with feet hip-width apart, elbows bent at ninety degrees and weight on the balls of your feet.',
      'Stand tall with feet hip width apart, elbows bent and weight on the balls of your feet.',
    ),
    step(
      'Movement',
      'Drive one knee up towards your chest while pumping the opposite arm forward. Quickly switch legs, landing lightly on the ball of your foot.',
      'Drive one knee up toward your chest and pump the opposite arm. Switch legs quickly and land lightly.',
    ),
    step(
      'Bottom Position',
      'At the top of each stride the thigh is at least parallel to the floor and the torso stays upright over your hips.',
      'At the top of each stride, lift your thigh to parallel and keep your torso tall.',
    ),
    step(
      'Return',
      'Lower the raised foot under control and immediately drive the other knee up. Stay springy and land quietly on each switch.',
      'Switch legs with a light, quiet landing and immediately drive the other knee up.',
    ),
    step(
      'Breathing',
      'Keep a short, rhythmic breathing pattern. Exhale sharply with every knee drive and avoid holding your breath.',
      'Keep a short, steady rhythm and avoid holding your breath.',
    ),
  ],
  breathing: 'Quick, rhythmic breaths in time with your stride.',
  tempo: 'Fast feet: two to three steps per second with tall posture.',
  coachCues: const [
    'Drive the knee up rather than kicking the heel back.',
    'Pump from the elbows and keep the hands relaxed.',
    'Stay tall and land on the ball of your foot.',
  ],
  mistakes: [
    mistake(
      'Leaning back',
      'The chest leans back and the hips push forward as the knees come up.',
      'Lean slightly forward from the ankles, brace your abs and keep your ribs stacked over your hips.',
      FaultKind.forwardLean,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Low knees',
      'The knees only reach halfway up, turning the drill into a slow shuffle.',
      'Drive the knees to at least hip height so the thighs reach parallel to the floor.',
      FaultKind.halfRep,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Slumped posture',
      'The upper back rounds and the head drops as fatigue sets in.',
      'Keep your chest proud, shoulders back and eyes ahead of you.',
      FaultKind.roundedBack,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Heavy flat-footed landings',
      'You land hard on your heels, making the drill slow and noisy.',
      'Stay on the balls of your feet and land quietly with soft ankles and knees.',
      FaultKind.heelLift,
      baseFrame: 3,
      camera: DemoCamera.side,
    ),
    mistake(
      'Swinging the arms across the body',
      'The hands cross the midline and the elbows flare, wasting energy.',
      'Drive the arms straight forward and back like pistons, keeping the elbows close to your ribs.',
      FaultKind.elbowFlare,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'March in place with high knees one side at a time, or reduce the speed and focus on knee height.',
  harder: 'Increase the pace, hold a light pair of dumbbells, or add a short sprint interval after each set.',
  setup: const DemoSetup(sets: 4, reps: 30, restSeconds: 45, unit: 'sec', note: 'Keep the pace quick but controlled for the whole interval.'),
  animation: DemoAnimation(
    keyframes: [
      kf('Left knee drive', 'Drive the left knee to hip height and punch the right arm forward.', _kneeDriveL, 0, holdMs: 120),
      kf('Switch', 'Feet pass each other lightly over the floor.', _kneeLand, 170),
      kf('Right knee drive', 'Right thigh to parallel, left arm forward, torso tall.', _kneeDriveR, 170, holdMs: 120),
      kf('Switch', 'Land softly and reset the elbows at ninety degrees.', _kneeLand, 170),
      kf('Left knee drive', 'Back to the first side with the same knee height.', _kneeDriveL, 170, holdMs: 40),
    ],
  ),
  cameras: const [DemoCamera.threeQuarter, DemoCamera.side, DemoCamera.front],
  defaultCamera: DemoCamera.threeQuarter,
  props: const {},
  voiceIntro: 'High knees. Stand tall with your elbows bent. Drive one knee up to hip height as you pump the opposite arm, then switch legs quickly. Stay light on your feet and keep your chest tall.',
);

// ------------------------- Barbell Deadlift -------------------------

// The feet stay planted at the same spot through the whole lift (rootZ keeps
// the ankles fixed while the hips travel back and forward), so the bar rises
// and falls on one vertical line over midfoot.
final _deadTop = Pose.both(
  rootZ: 0.144,
  torsoPitch: 5,
  headPitch: -4,
  arms: ArmPose(forward: -7, out: 10, elbow: 6, wrist: 0),
  legs: LegPose(out: 9, knee: 6),
);

final _deadMid = Pose.both(
  rootZ: -0.136,
  torsoPitch: 48,
  headPitch: -29,
  arms: ArmPose(forward: 40, out: 11, elbow: 5),
  legs: LegPose(forward: 42, out: 11, knee: 50),
);

final _deadSetup = Pose.both(
  rootZ: -0.264,
  torsoPitch: 74,
  headPitch: -44,
  arms: ArmPose(forward: 68, out: 11, elbow: 4),
  legs: LegPose(forward: 68, out: 11, knee: 74),
);

final deadliftDemo = ExerciseDemo(
  id: 'deadlift',
  title: 'Barbell Deadlift',
  summary: 'The foundational hip hinge: load the bar over midfoot, brace hard, then stand tall by driving the floor away and locking the hips and knees together.',
  category: DemoCategory.fullBody,
  level: ExperienceLevel.intermediate,
  equipment: const [Equipment.barbell],
  exerciseIds: const ['deadlift'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.glutes, AnatomyMuscle.hamstrings, AnatomyMuscle.lowerBack],
    secondary: [AnatomyMuscle.quads, AnatomyMuscle.adductors, AnatomyMuscle.upperBack],
    stabilizers: [AnatomyMuscle.abs, AnatomyMuscle.lats, AnatomyMuscle.forearms, AnatomyMuscle.calves],
  ),
  instructions: [
    step(
      'Starting Position',
      'Set the bar over midfoot with feet hip-width apart and toes slightly out. Hinge at the hips and bend the knees until you can grip the bar just outside your legs, arms straight and shoulders directly over the bar.',
      'Set the bar over midfoot and stand with feet hip width apart. Hinge down and grip the bar just outside your legs, with shoulders over the bar and arms straight.',
    ),
    step(
      'Movement',
      'Take a big breath and brace your core. Push the floor away with your legs, keeping the bar in contact with your legs and your back flat as it breaks from the floor.',
      'Brace hard, push the floor away, and keep the bar close to your legs as your hips and shoulders rise together.',
    ),
    step(
      'Bottom Position',
      'The bottom is the setup: hips below shoulders, shins near vertical, bar over midfoot and a neutral spine. There is no bounce; every rep starts from a dead stop.',
      'At the bottom, the bar is over midfoot, your back is flat and your hips are below your shoulders.',
    ),
    step(
      'Return',
      'Once the bar passes the knees, drive the hips forward and stand tall with glutes squeezed. Lower by hinging at the hips, keeping the bar close until it reaches the floor.',
      'Drive your hips forward to stand tall, then hinge back down, keeping the bar close to your legs until it rests on the floor.',
    ),
    step(
      'Breathing',
      'Inhale and brace before you pull. Hold your breath through the lift, then exhale at the top. Re-brace before every rep.',
      'Inhale and brace before you pull. Hold through the lift and exhale at the top.',
    ),
  ],
  breathing: 'Inhale and brace before the pull, hold through the rep, exhale at lockout.',
  tempo: 'Controlled pull off the floor, powerful through the middle, two seconds to lower.',
  coachCues: const [
    'Keep the bar in contact with your legs the whole way up.',
    'Chest up, back flat, armpits tense over the bar.',
    'Push the floor away instead of yanking the bar.',
  ],
  mistakes: [
    mistake(
      'Rounded lower back',
      'The spine flexes as you pull, putting high shear load on the lumbar discs.',
      'Brace hard, lift your chest, and reduce the load until you can keep a flat back from start to finish.',
      FaultKind.roundedBack,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
    mistake(
      'Hips shooting up first',
      'The hips rise before the bar leaves the floor, turning the pull into a stiff-legged good morning.',
      'Keep the chest and hips rising at the same rate and push the floor away with your legs.',
      FaultKind.hipRise,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
    mistake(
      'Bar drifting away from the legs',
      'The bar swings forward, increasing the lever arm on the lower back.',
      'Pull the bar back towards your shins and squeeze your lats to keep it close.',
      FaultKind.swinging,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Knees caving in',
      'The knees collapse towards each other as you drive up, stressing the knee joint.',
      'Turn your toes out slightly and push your knees out over your feet as you lift.',
      FaultKind.kneeCave,
      baseFrame: 1,
      camera: DemoCamera.front,
    ),
    mistake(
      'Hyperextending at lockout',
      'You lean back and arch the lower back at the top instead of standing tall.',
      'Finish with hips and knees locked, glutes squeezed and ribs stacked over your hips.',
      FaultKind.forwardLean,
      baseFrame: 0,
      camera: DemoCamera.side,
    ),
  ],
  easier: 'Elevate the bar on blocks or use lighter plates, or practise the hip hinge with a dowel before adding load.',
  harder: 'Add load while keeping the same flat-back position, add a two-second pause just below the knee, or slow the lowering phase.',
  setup: const DemoSetup(sets: 4, reps: 6, restSeconds: 150, note: 'Use a load that lets you keep a flat back on every rep.'),
  animation: DemoAnimation(
    keyframes: [
      kf('Setup', 'Bar resting on the floor over midfoot, shins close, chest up, back flat, arms straight.', _deadSetup, 0, holdMs: 600),
      kf('First pull', 'Push the floor away and drive the chest up; keep the bar brushing your legs.', _deadMid, 560),
      kf('Lockout', 'Squeeze the glutes and stand tall with ribs stacked over hips.', _deadTop, 560, holdMs: 480),
      kf('Lowering', 'Push the hips back and slide the bar down your thighs.', _deadMid, 560),
      kf('Reset', 'Set the bar down over midfoot and re-brace before the next rep.', _deadSetup, 540, holdMs: 200),
    ],
  ),
  cameras: const [DemoCamera.side, DemoCamera.threeQuarter, DemoCamera.front],
  defaultCamera: DemoCamera.side,
  props: const {DemoProp.barbell},
  voiceIntro: 'Barbell deadlift. Set the bar over midfoot and grip just outside your legs. Brace hard, push the floor away, and keep the bar close to your legs as you stand tall. Then hinge back down under control.',
);

// ------------------------- Kettlebell Swing -------------------------

final _swingTop = Pose.both(
  torsoPitch: 4,
  headPitch: -2,
  arms: ArmPose(forward: 82, out: 11, elbow: 14),
  legs: LegPose(out: 10, knee: 6),
);

final _swingFloat = Pose.both(
  torsoPitch: 12,
  headPitch: -8,
  arms: ArmPose(forward: 46, out: 11, elbow: 12),
  legs: LegPose(forward: 8, out: 10, knee: 18, ankle: 8),
);

final _swingHinge = Pose.both(
  rootY: -0.17,
  torsoPitch: 58,
  headPitch: -30,
  arms: ArmPose(forward: -6, out: 11, elbow: 12),
  legs: LegPose(forward: 28, out: 11, knee: 40, ankle: 6),
);

final kettlebellSwingDemo = ExerciseDemo(
  id: 'kettlebell-swing',
  title: 'Kettlebell Swing',
  summary: 'An explosive hip hinge: hike the kettlebell back between your legs, then snap your hips forward to float it to chest height. The arms guide, the hips power.',
  category: DemoCategory.fullBody,
  level: ExperienceLevel.intermediate,
  equipment: const [Equipment.kettlebell],
  exerciseIds: const ['kettlebellSwing'],
  muscles: const MuscleMap(
    primary: [AnatomyMuscle.glutes, AnatomyMuscle.hamstrings],
    secondary: [AnatomyMuscle.lowerBack, AnatomyMuscle.shoulders, AnatomyMuscle.abs],
    stabilizers: [AnatomyMuscle.forearms, AnatomyMuscle.lats, AnatomyMuscle.calves],
    // glutes/hamstrings drive the hinge, shoulders guide the float.
  ),
  instructions: [
    step(
      'Starting Position',
      'Stand with feet slightly wider than shoulder-width, toes turned out slightly. Hinge at the hips, grip the kettlebell handle with both hands and hike it back between your legs like a football.',
      'Stand with feet slightly wider than your shoulders. Hinge at the hips and hike the kettlebell back between your legs.',
    ),
    step(
      'Movement',
      'Snap your hips forward and squeeze your glutes to drive the kettlebell up. Keep your arms long and relaxed, letting the hips launch the weight rather than lifting it with your shoulders.',
      'Snap your hips forward to drive the kettlebell up. Keep your arms long and relaxed so the hips do the work.',
    ),
    step(
      'Bottom Position',
      'At the top of the swing the kettlebell floats to about chest height, your body is tall and your glutes are locked. At the back of the swing, the bell passes between your thighs as you hinge deeply.',
      'At the top, the bell floats to chest height and your body is tall. At the back, hinge deeply and guide the bell between your thighs.',
    ),
    step(
      'Return',
      'Let the kettlebell fall back by gravity and hinge at the hips before it pulls your arms down. Keep your shins near vertical and your spine long through the backswing.',
      'Let the bell fall and hinge at the hips before it pulls your arms down. Keep your spine long and shins fairly vertical.',
    ),
    step(
      'Breathing',
      'Inhale and hike the bell back on the backswing. Exhale sharply with a "tss" as you snap your hips forward at the top.',
      'Inhale on the backswing and exhale sharply as you snap your hips forward.',
    ),
  ],
  breathing: 'Inhale on the hike back, exhale sharply with the hip snap.',
  tempo: 'Explosive hip snap up, relaxed arms at the top, controlled hinge back.',
  coachCues: const [
    'Hips power the swing, arms are just ropes.',
    'Snap the glutes and stand tall at the top.',
    'Hinge back early so the bell does not drag your arms down.',
  ],
  mistakes: [
    mistake(
      'Squatting the swing',
      'The knees bend deeply and the movement turns into a front squat with the arms lifting the bell.',
      'Push your hips back and keep your shins fairly vertical. The swing is a hip hinge, not a squat.',
      FaultKind.kneeBend,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
    mistake(
      'Lifting with the shoulders',
      'The arms raise the kettlebell in front of the body instead of guiding it.',
      'Keep the arms long and relaxed. Snap the hips and let the bell float to chest height.',
      FaultKind.shoulderShrug,
      baseFrame: 1,
      camera: DemoCamera.threeQuarter,
    ),
    mistake(
      'Rounded back',
      'The spine rounds at the bottom of the hinge, loading the lower back.',
      'Hinge at the hips with a proud chest and flat back. Stop the backswing before your spine curls.',
      FaultKind.roundedBack,
      baseFrame: 2,
      camera: DemoCamera.side,
    ),
    mistake(
      'Losing control at the top',
      'The bell yanks the arms overhead or the torso leans back at the top.',
      'Keep the bell to chest height, ribs stacked over hips and glutes squeezed. Reduce the weight if you cannot stop it at the top.',
      FaultKind.lossOfControl,
      baseFrame: 1,
      camera: DemoCamera.side,
    ),
    mistake(
      'Knees caving in',
      'The knees fall inward during the hip snap, reducing power and stressing the knees.',
      'Keep the knees tracking over your toes and push the feet apart as you hinge.',
      FaultKind.kneeCave,
      baseFrame: 2,
      camera: DemoCamera.front,
    ),
  ],
  easier: 'Practise the hip hinge without weight, or use a light kettlebell and stop the swing at waist height.',
  harder: 'Use a heavier kettlebell for lower reps, add a one-arm swing, or finish the last rep with a controlled overhead hold.',
  setup: const DemoSetup(sets: 4, reps: 15, restSeconds: 75, note: 'Choose a bell you can snap to chest height without shrugging.'),
  animation: DemoAnimation(
    keyframes: [
      kf('Float at the top', 'Stand tall, glutes squeezed, kettlebell floating at chest height.', _swingTop, 0, holdMs: 200),
      kf('Backswing', 'Let the bell fall and hinge at the hips before your arms drop.', _swingFloat, 300),
      kf('Loaded hinge', 'Kettlebell hiked back between your thighs, spine long, shins vertical.', _swingHinge, 300, holdMs: 170),
      kf('Hip snap', 'Drive the hips forward and squeeze the glutes to launch the bell.', _swingFloat, 240),
      kf('Float at the top', 'Guide the bell to chest height without shrugging the shoulders.', _swingTop, 280, holdMs: 80),
    ],
  ),
  cameras: const [DemoCamera.side, DemoCamera.threeQuarter, DemoCamera.front],
  defaultCamera: DemoCamera.side,
  props: const {DemoProp.kettlebell},
  voiceIntro: 'Kettlebell swing. Hinge at the hips and hike the kettlebell back between your legs. Snap your hips forward to float the bell to chest height, keeping your arms relaxed. Let it fall back, hinge, and repeat.',
);

final fullBodyDemos = <ExerciseDemo>[
  burpeeDemo,
  jumpingJackDemo,
  highKneesDemo,
  deadliftDemo,
  kettlebellSwingDemo,
];
