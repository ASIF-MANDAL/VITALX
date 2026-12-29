/// Curated learning resources that accompany each exercise in the seed library.
///
/// Every exercise has one hand-picked YouTube tutorial (verified against the
/// YouTube oEmbed endpoint when this file was generated) plus helper links that
/// search YouTube for more tutorials and trusted fitness sites for written guides.
/// Links open in the device browser, so VITALX itself remains fully offline.
library;

/// A curated YouTube video tutorial for an exercise.
class ExerciseVideo {
  const ExerciseVideo({
    required this.videoId,
    required this.title,
    required this.channel,
  });

  /// YouTube video id (11 characters).
  final String videoId;
  final String title;
  final String channel;

  String get watchUrl => 'https://www.youtube.com/watch?v=$videoId';
}

/// External learning resources for one exercise.
class ExerciseGuide {
  const ExerciseGuide({required this.exerciseId, required this.exerciseName, this.video});

  final String exerciseId;
  final String exerciseName;
  final ExerciseVideo? video;

  /// Search URL for more video tutorials on YouTube.
  String get moreVideosUrl {
    final query = Uri.encodeQueryComponent('$exerciseName proper form tutorial');
    return 'https://www.youtube.com/results?search_query=$query';
  }

  /// Search URL for written guides from established fitness and health publishers.
  String get writtenGuideUrl {
    final query = Uri.encodeQueryComponent(
      '$exerciseName how to proper form technique site:verywellfit.com OR site:healthline.com OR site:acefitness.org OR site:muscleandstrength.com',
    );
    return 'https://www.google.com/search?q=$query';
  }
}

/// Hand-picked tutorials keyed by seed exercise id, in seed order.
const Map<String, ExerciseVideo> curatedExerciseVideos = <String, ExerciseVideo>{
  'pushUp': ExerciseVideo(
    videoId: 'WDIpL0pjun0',
    title: 'How to do a Push-Up | Proper Form & Technique | NASM',
    channel: 'National Academy of Sports Medicine (NASM)',
  ),
  'inclinePushUp': ExerciseVideo(
    videoId: 'cfns5VDVVvk',
    title: 'How To Do An Incline Push Up',
    channel: 'Train With Adby - Personal Training Gym',
  ),
  'closeGripPushUp': ExerciseVideo(
    videoId: 'J0DnG1_S92I',
    title: 'How To: Diamond Push-Up',
    channel: 'ScottHermanFitness',
  ),
  'dumbbellBenchPress': ExerciseVideo(
    videoId: 'O7ECGhZj_Hc',
    title: 'How to do flat dumbbell bench press',
    channel: 'Miles ',
  ),
  'dumbbellFly': ExerciseVideo(
    videoId: 'QENKPHhQVi4',
    title: 'How to Properly Do a DUMBBELL FLY | Mind Pump',
    channel: 'Mind Pump TV',
  ),
  'pullUp': ExerciseVideo(
    videoId: 'eGo4IYlbE5g',
    title: 'The Perfect Pull Up  - Do it right!',
    channel: 'Calisthenicmovement',
  ),
  'chinUp': ExerciseVideo(
    videoId: 'e1YSApl-QcM',
    title: 'PERFECT CHIN-UPS | The Only Chin-up Tutorial You\'ll Ever Need (Full Guide)',
    channel: 'Simonster Strength',
  ),
  'assistedPullUp': ExerciseVideo(
    videoId: 'B_VkNQS5YLs',
    title: 'How to do a Band Assisted Pull-Up | Proper Form & Technique | NASM',
    channel: 'National Academy of Sports Medicine (NASM)',
  ),
  'bentOverDumbbellRow': ExerciseVideo(
    videoId: '6gvmcqr226U',
    title: 'How To Do A Dumbbell Bent Over Row',
    channel: 'PureGym',
  ),
  'oneArmDumbbellRow': ExerciseVideo(
    videoId: 'dFzUjzfih7k',
    title: 'How to do the SINGLE ARM DUMBBELL ROW! | 2 Minute Tutorial',
    channel: 'Max Euceda',
  ),
  'overheadPress': ExerciseVideo(
    videoId: 'nNMR9fRGRjQ',
    title: 'How to Press: Proper Overhead Press Form (Step-by-Step Tutorial)',
    channel: 'Barbell Logic',
  ),
  'dumbbellShoulderPress': ExerciseVideo(
    videoId: 'qEwKCR5JCog',
    title: 'How To: Dumbbell Shoulder Press',
    channel: 'ScottHermanFitness',
  ),
  'lateralRaise': ExerciseVideo(
    videoId: '3VcKaXpzqRo',
    title: 'How To: Dumbbell Side Lateral Raise',
    channel: 'ScottHermanFitness',
  ),
  'pikePushUp': ExerciseVideo(
    videoId: 'lIZ_C4VJnmc',
    title: 'How to Master the Pike Pushup (Tutorial + Progressions)',
    channel: 'Chris Calisthenics',
  ),
  'dumbbellCurl': ExerciseVideo(
    videoId: 'XE_pHwbst04',
    title: 'Bicep Curls — (DUMBBELL FORM & TECHNIQUE)',
    channel: 'Fit Father Project - Fitness For Busy Fathers',
  ),
  'hammerCurl': ExerciseVideo(
    videoId: 'BRVDS6HVR9Q',
    title: 'How To Perform HAMMER CURLS | Biceps Exercise Tutorial',
    channel: 'Buff Dudes Workouts',
  ),
  'overheadTricepExtension': ExerciseVideo(
    videoId: 'fYqswDVbJDg',
    title: 'HOW TO: Overhead Triceps Extension (BEST EXERCISE FOR HUGE TRICEPS) || PERFECT FORM (POWERBOMB)',
    channel: 'ScottHermanFitness',
  ),
  'barbellBackSquat': ExerciseVideo(
    videoId: 'aOzrA4FgnM0',
    title: 'How to do the BARBELL BACK SQUAT! | 2 Minute Tutorial',
    channel: 'Max Euceda',
  ),
  'bodyweightSquat': ExerciseVideo(
    videoId: 'P-yaD24bUE8',
    title: 'Bodyweight Squat Tutorial - Proper Form and Technique',
    channel: 'Runna',
  ),
  'gobletSquat': ExerciseVideo(
    videoId: 'Mu7aVOjEBdA',
    title: 'How To: Goblet Squats',
    channel: 'Mobility Doc',
  ),
  'jumpSquat': ExerciseVideo(
    videoId: 'BRfxI2Es2lE',
    title: 'How To Jump Squat',
    channel: 'PureGym',
  ),
  'dumbbellLunge': ExerciseVideo(
    videoId: 'I34ysEkPK7w',
    title: 'Dumbbell Walking Lunge - How To',
    channel: 'Bobby Maximus',
  ),
  'bulgarianSplitSquat': ExerciseVideo(
    videoId: 'SkNsa3eBwLA',
    title: 'How to do the BULGARIAN SPLIT SQUAT! | 2 Minute Tutorial',
    channel: 'Max Euceda',
  ),
  'deadlift': ExerciseVideo(
    videoId: 'r4MzxtBKyNE',
    title: 'How To Perfect Your Deadlift | Form Check | Men\'s Health',
    channel: 'Men\'s Health',
  ),
  'romanianDeadlift': ExerciseVideo(
    videoId: '3VXmecChYYM',
    title: 'How to do the ROMANIAN DEADLIFT! | 2 Minute Tutorial',
    channel: 'Max Euceda',
  ),
  'gluteBridge': ExerciseVideo(
    videoId: 'Q_Bpj91Yiis',
    title: 'Glute Bridge Exercise - The correct way of doing it',
    channel: 'PostureFlow',
  ),
  'hipThrust': ExerciseVideo(
    videoId: 'SEdqd1n0cvg',
    title: 'How To: Hip Thrust',
    channel: 'ScottHermanFitness',
  ),
  'calfRaise': ExerciseVideo(
    videoId: 'SVtg-1loH4c',
    title: 'How to PROPERLY Standing Calf Raise | Tips & Common Mistakes',
    channel: 'Colossus Fitness',
  ),
  'wallSit': ExerciseVideo(
    videoId: 'eb7vLD6V-iU',
    title: 'How To Do A Wall Sit | Chelmsford Physio',
    channel: 'Chelmsford Physio',
  ),
  'plank': ExerciseVideo(
    videoId: 'A2b2EmIg0dA',
    title: 'How To Plank (Proper Form | Cues | Progressions)',
    channel: 'E3 Rehab',
  ),
  'sidePlank': ExerciseVideo(
    videoId: 'XeN4pEZZJNI',
    title: 'How To Do A Side Plank | The Right Way | Well+Good',
    channel: 'Well+Good',
  ),
  'mountainClimber': ExerciseVideo(
    videoId: 'ZhiCSdOVJp0',
    title: 'How to Do Mountain Climbers Properly - Great Core Exercise for Beginners',
    channel: 'Fit Father Project - Fitness For Busy Fathers',
  ),
  'bicycleCrunch': ExerciseVideo(
    videoId: 'HWX93vAoLvw',
    title: 'How to Do Bicycle Crunches: A Guide from Physical Therapists',
    channel: 'Hinge Health',
  ),
  'russianTwist': ExerciseVideo(
    videoId: 'fCHFQTBqm-U',
    title: 'How to PROPERLY Do Russian Twists For ABS (FIX THIS NOW!)',
    channel: 'Colossus Fitness',
  ),
  'legRaise': ExerciseVideo(
    videoId: '3oIpxsn6FxQ',
    title: 'Perfect Lying Leg Raises Form to Strengthen Your Core & Avoid Back Pain',
    channel: 'Mobility Doc',
  ),
  'deadBug': ExerciseVideo(
    videoId: '-gRN_JyVTLY',
    title: 'How To Do The Dead Bug Correctly',
    channel: 'Jack Hanrahan Fitness ',
  ),
  'hollowHold': ExerciseVideo(
    videoId: '0yPin8hSc8o',
    title: 'Hollow Body Hold | Proper Form Tutorial for Core Stability',
    channel: 'FIT.nl',
  ),
  'sitUp': ExerciseVideo(
    videoId: 's3PPU_2z9qo',
    title: 'How To Do Sit Ups Correctly For Beginners (AVOID 4 COMMON MISTAKES) | LiveLeanTV',
    channel: 'Live Lean TV',
  ),
  'birdDog': ExerciseVideo(
    videoId: 'ZdAHe9_HeEw',
    title: 'How to do a Bird Dog | Proper Form & Technique | NASM',
    channel: 'National Academy of Sports Medicine (NASM)',
  ),
  'hangingKneeRaise': ExerciseVideo(
    videoId: 'l7OroezzX9k',
    title: 'Hanging Knee Raise Tutorial - Proper Form and Technique',
    channel: 'Runna',
  ),
  'jumpingJack': ExerciseVideo(
    videoId: 'XR0xeuK5zBU',
    title: 'How to do Jumping Jacks exercise - Best Cardio Exercises video tutorial',
    channel: 'P4P WORKOUTS ',
  ),
  'highKnees': ExerciseVideo(
    videoId: 'FvjmPRU3zn4',
    title: 'How to do High Knees | Forever Living UK & Ireland',
    channel: 'Forever Living Products UK ',
  ),
  'burpee': ExerciseVideo(
    videoId: 'NCqbpkoiyXE',
    title: 'How To Burpee | Nuffield Health',
    channel: 'Nuffield Health',
  ),
  'skaterJump': ExerciseVideo(
    videoId: '9_jLW6VkU8A',
    title: 'Speed Skaters Exercise (Skater Hops): Proper Form',
    channel: 'BuiltLean®',
  ),
  'sprintIntervals': ExerciseVideo(
    videoId: 'F4FUZrjTWVQ',
    title: 'How To Improve YOUR Sprint Form',
    channel: 'AdamPlanetary',
  ),
  'stairClimb': ExerciseVideo(
    videoId: 'Zn1O9LcKW9E',
    title: 'Planet Fitness Stairmaster (STAIR CLIMBER TUTORIAL!)',
    channel: 'KevTheTrainer',
  ),
  'shadowBoxing': ExerciseVideo(
    videoId: 'fWfsbL2ulj8',
    title: 'How to Shadow Box 101 | Complete Shadowboxing Tutorial for Beginners',
    channel: 'Tony Jeffries',
  ),
  'kettlebellSwing': ExerciseVideo(
    videoId: 'ABQC4m5Rmo4',
    title: 'How To Kettlebell Swing Properly (Complete Beginner\'s Guide)',
    channel: 'Trevorsinstinct',
  ),
  'battleRopes': ExerciseVideo(
    videoId: 'z4ySEjuaYh8',
    title: 'How To Do Battle Rope Waves | The Gym Group',
    channel: 'TheGymGroup',
  ),
  'catCow': ExerciseVideo(
    videoId: '1Y0YjXS9sKI',
    title: 'How to Do a Cat Cow Stretch: A Guide from Physical Therapists',
    channel: 'Hinge Health',
  ),
  'downwardDog': ExerciseVideo(
    videoId: 'Y0GDgQqt-bA',
    title: 'How to do Downward Facing Dog | Yoga for Beginners Pose Tutorial',
    channel: 'SarahBethYoga',
  ),
  'cobraStretch': ExerciseVideo(
    videoId: 'Nd3j6Avtv6Q',
    title: 'COBRA STRETCH',
    channel: 'Atomic Athlete',
  ),
  'warriorTwo': ExerciseVideo(
    videoId: '4Ejz7IgODlU',
    title: 'Warrior 2 Yoga Pose - Yoga With Adriene',
    channel: 'Yoga With Adriene',
  ),
  'childsPose': ExerciseVideo(
    videoId: '_ZX_zTOBgp8',
    title: 'How to do a Child\'s Pose Stretch | Proper Form & Technique | NASM',
    channel: 'National Academy of Sports Medicine (NASM)',
  ),
  'hipFlexorStretch': ExerciseVideo(
    videoId: 'ktgtEWGhFd8',
    title: 'How to PROPERLY Perform the Kneeling Hip Flexor Stretch With Good Form (For Tight Hip Flexors)',
    channel: 'Gerardi Performance',
  ),
  'hamstringStretch': ExerciseVideo(
    videoId: 'aJvfeuu71gw',
    title: 'Hamstring Stretch Seated',
    channel: 'Hope Physical Therapy and Aquatics',
  ),
  'butterflyStretch': ExerciseVideo(
    videoId: 'v4OLkxi5-Q0',
    title: 'How to do a Static Butterfly Stretch | Proper Form & Technique | NASM',
    channel: 'National Academy of Sports Medicine (NASM)',
  ),
  'worldGreatestStretch': ExerciseVideo(
    videoId: '-CiWQ2IvY34',
    title: 'The World\'s Greatest Stretch (Mobility Exercise) by Squat University',
    channel: 'Squat University',
  ),
  'thoracicRotation': ExerciseVideo(
    videoId: 'TjAuwGwb7BU',
    title: 'Open Book Thoracic Rotation Exercise for Upper Back Mobility & Posture',
    channel: 'Moorooka Chiropractic Centre',
  ),
  'crunch': ExerciseVideo(
    videoId: 'MKmrqcoCZ-M',
    title: 'How to Do a Stomach Crunch Properly | Gym Workout',
    channel: 'Howcast',
  ),
  'reverseLunge': ExerciseVideo(
    videoId: '-Nr6dqEvz3Q',
    title: 'How To Do A Reverse Lunge Correctly',
    channel: 'Jack Hanrahan Fitness ',
  ),
  'widePushUp': ExerciseVideo(
    videoId: 'm3FTgWtJsFE',
    title: 'How To Wide-Hands Pushup | Nuffield Health',
    channel: 'Nuffield Health',
  ),
};

/// Builds the guide for an exercise, falling back to search links when no
/// curated video exists yet.
ExerciseGuide guideForExercise(String exerciseId, String exerciseName) {
  return ExerciseGuide(
    exerciseId: exerciseId,
    exerciseName: exerciseName,
    video: curatedExerciseVideos[exerciseId],
  );
}
