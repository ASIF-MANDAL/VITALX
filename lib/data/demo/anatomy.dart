/// Anatomical muscle groups used by the virtual trainer's muscle map.
///
/// These are intentionally finer grained than [MuscleGroup] (which powers the
/// workout summaries): a squat needs to distinguish the quadriceps from the
/// adductors, and a row needs the lats separate from the upper back.
library;

enum AnatomyRegion { front, back, both }

enum AnatomyMuscle {
  quads(
    'Quadriceps',
    'Front thigh',
    'Extends the knee and is the main driver out of the bottom of a squat or lunge.',
    AnatomyRegion.front,
  ),
  hipFlexors(
    'Hip flexors',
    'Deep front hip',
    'Lifts the thigh and controls how far the hip extends behind you.',
    AnatomyRegion.front,
  ),
  adductors(
    'Adductors',
    'Inner thigh',
    'Pulls the legs together and stabilises the hip under load.',
    AnatomyRegion.front,
  ),
  glutes(
    'Glutes',
    'Hip extensors',
    'Drives the hips forward and locks out squats, bridges and deadlifts.',
    AnatomyRegion.back,
  ),
  hamstrings(
    'Hamstrings',
    'Back thigh',
    'Bends the knee and extends the hip; brakes the descent in hinges.',
    AnatomyRegion.back,
  ),
  calves(
    'Calves',
    'Lower leg',
    'Pushes the toes into the floor and keeps the ankle stable.',
    AnatomyRegion.back,
  ),
  abs(
    'Abdominals',
    'Front trunk',
    'Braces the spine and resists extension so the torso stays controlled.',
    AnatomyRegion.front,
  ),
  obliques(
    'Obliques',
    'Side trunk',
    'Rotates and side-bends the trunk, and resists unwanted twist.',
    AnatomyRegion.front,
  ),
  lowerBack(
    'Lower back',
    'Spinal erectors',
    'Holds the spine neutral and transfers force between hips and shoulders.',
    AnatomyRegion.back,
  ),
  lats(
    'Lats',
    'Mid-back sweep',
    'Pulls the arms down and back, and keeps the bar close to the body.',
    AnatomyRegion.back,
  ),
  upperBack(
    'Upper back',
    'Traps & rhomboids',
    'Retracts the shoulder blades and keeps posture stacked under load.',
    AnatomyRegion.back,
  ),
  chest(
    'Chest',
    'Pectorals',
    'Pushes the arms forward and across the body in pressing movements.',
    AnatomyRegion.front,
  ),
  shoulders(
    'Shoulders',
    'Deltoids',
    'Raises and stabilises the arm in every pressing, raising and swinging pattern.',
    AnatomyRegion.both,
  ),
  biceps(
    'Biceps',
    'Front upper arm',
    'Bends the elbow and turns the palm up; assists shoulder flexion.',
    AnatomyRegion.front,
  ),
  triceps(
    'Triceps',
    'Back upper arm',
    'Extends the elbow and locks out presses, push-ups and extensions.',
    AnatomyRegion.back,
  ),
  forearms(
    'Forearms',
    'Grip & wrist',
    'Grips the load and steadies the wrist through every rep.',
    AnatomyRegion.both,
  );

  const AnatomyMuscle(this.label, this.shortLabel, this.description, this.region);

  final String label;
  final String shortLabel;
  final String description;
  final AnatomyRegion region;

  bool get onFront => region == AnatomyRegion.front || region == AnatomyRegion.both;
  bool get onBack => region == AnatomyRegion.back || region == AnatomyRegion.both;
}

enum MuscleRole {
  primary('Primary movers', 'Do the majority of the work.'),
  secondary('Secondary', 'Assist the movement and share the load.'),
  stabilizer('Stabilizers', 'Hold position and keep the joints aligned.');

  const MuscleRole(this.label, this.description);

  final String label;
  final String description;
}

/// Three-tier muscle map for a single movement.
class MuscleMap {
  const MuscleMap({
    required this.primary,
    this.secondary = const [],
    this.stabilizers = const [],
  });

  final List<AnatomyMuscle> primary;
  final List<AnatomyMuscle> secondary;
  final List<AnatomyMuscle> stabilizers;

  MuscleRole? roleOf(AnatomyMuscle muscle) {
    if (primary.contains(muscle)) return MuscleRole.primary;
    if (secondary.contains(muscle)) return MuscleRole.secondary;
    if (stabilizers.contains(muscle)) return MuscleRole.stabilizer;
    return null;
  }

  List<AnatomyMuscle> get all => [...primary, ...secondary, ...stabilizers];

  List<AnatomyMuscle> forRole(MuscleRole role) => switch (role) {
        MuscleRole.primary => primary,
        MuscleRole.secondary => secondary,
        MuscleRole.stabilizer => stabilizers,
      };

  bool get isEmpty => primary.isEmpty && secondary.isEmpty && stabilizers.isEmpty;
}
