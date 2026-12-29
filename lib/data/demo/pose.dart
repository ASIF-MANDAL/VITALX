/// Pose language for the virtual trainer.
///
/// A [Pose] is a compact, human-readable description of an athletic body
/// position: whole-body orientation, spine bend and per-side shoulder, elbow,
/// hip, knee and ankle angles. The engine turns it into a 3D skeleton with
/// forward kinematics, so one authored pose can be rendered from any camera
/// angle and interpolated smoothly between keyframes.
///
/// Angles are degrees; distances are metres. Positive hip/shoulder "forward"
/// moves the limb towards the direction the character faces. Positive "out"
/// abducts away from the midline. Knee and elbow angles are flexion (0 = straight).
library;

class ArmPose {
  const ArmPose({
    this.forward = 0,
    this.out = 0,
    this.elbow = 0,
    this.wrist = 0,
    this.twist = 0,
  });

  /// Shoulder flexion: 90 points the upper arm straight forward.
  final double forward;

  /// Shoulder abduction: 90 points the upper arm straight out to the side.
  final double out;

  /// Elbow flexion: 0 is straight, 145 is a full curl.
  final double elbow;

  /// Wrist flexion, used for gripping and hand alignment.
  final double wrist;

  /// Rotates the elbow's bend plane around the upper-arm axis. 0 bends the
  /// forearm forwards (a curl); 90 with the arm abducted points the forearm
  /// straight up (the top of a shoulder press); 180 bends it backwards (hands
  /// behind the neck for a back squat).
  final double twist;

  static const down = ArmPose(forward: 2, out: 5, elbow: 8);

  ArmPose copyWith({double? forward, double? out, double? elbow, double? wrist, double? twist}) {
    return ArmPose(
      forward: forward ?? this.forward,
      out: out ?? this.out,
      elbow: elbow ?? this.elbow,
      wrist: wrist ?? this.wrist,
      twist: twist ?? this.twist,
    );
  }

  static ArmPose lerp(ArmPose a, ArmPose b, double t) {
    return ArmPose(
      forward: _lerp(a.forward, b.forward, t),
      out: _lerp(a.out, b.out, t),
      elbow: _lerp(a.elbow, b.elbow, t),
      wrist: _lerp(a.wrist, b.wrist, t),
      twist: _lerp(a.twist, b.twist, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ArmPose &&
      other.forward == forward &&
      other.out == out &&
      other.elbow == elbow &&
      other.wrist == wrist &&
      other.twist == twist;

  @override
  int get hashCode => Object.hash(forward, out, elbow, wrist, twist);
}

class LegPose {
  const LegPose({
    this.forward = 0,
    this.out = 0,
    this.knee = 0,
    this.ankle = 0,
    this.toe = 0,
  });

  /// Hip flexion: 90 points the thigh straight forward.
  final double forward;

  /// Hip abduction: 90 points the thigh straight out to the side.
  final double out;

  /// Knee flexion: 0 is straight, 90 is a right angle.
  final double knee;

  /// Ankle angle: 0 keeps the sole flat on the floor, positive lifts the heel
  /// (plantarflexion, pointing the toes down), negative lifts the toes.
  final double ankle;

  /// Toe bend used for heel raises and toe-off positions.
  final double toe;

  static const stand = LegPose(out: 4, knee: 4);

  LegPose copyWith({double? forward, double? out, double? knee, double? ankle, double? toe}) {
    return LegPose(
      forward: forward ?? this.forward,
      out: out ?? this.out,
      knee: knee ?? this.knee,
      ankle: ankle ?? this.ankle,
      toe: toe ?? this.toe,
    );
  }

  static LegPose lerp(LegPose a, LegPose b, double t) {
    return LegPose(
      forward: _lerp(a.forward, b.forward, t),
      out: _lerp(a.out, b.out, t),
      knee: _lerp(a.knee, b.knee, t),
      ankle: _lerp(a.ankle, b.ankle, t),
      toe: _lerp(a.toe, b.toe, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LegPose &&
      other.forward == forward &&
      other.out == out &&
      other.knee == knee &&
      other.ankle == ankle &&
      other.toe == toe;

  @override
  int get hashCode => Object.hash(forward, out, knee, ankle, toe);
}

/// Points the grounding solver uses to place the figure on the floor.
enum GroundContact { feet, toes, hands, forearms, back, glutes, knees, head }

class Pose {
  const Pose({
    this.rootX = 0,
    this.rootY = 0,
    this.rootZ = 0,
    this.bodyPitch = 0,
    this.bodyRoll = 0,
    this.bodyYaw = 0,
    this.torsoPitch = 0,
    this.torsoRoll = 0,
    this.torsoYaw = 0,
    this.headPitch = 0,
    this.headYaw = 0,
    this.shrug = 0,
    this.leftArm = ArmPose.down,
    this.rightArm = ArmPose.down,
    this.leftLeg = LegPose.stand,
    this.rightLeg = LegPose.stand,
    this.contacts = const {GroundContact.feet},
    this.air = 0,
  });

  /// Pelvis offsets from the default standing hip position (metres).
  final double rootX;
  final double rootY;
  final double rootZ;

  /// Whole-body rotation around the pelvis. Pitch 90 lays the body face-down
  /// (plank), pitch -90 lays it face-up, roll 90 lies on the side.
  final double bodyPitch;
  final double bodyRoll;
  final double bodyYaw;

  /// Additional spine bend relative to the pelvis.
  final double torsoPitch;
  final double torsoRoll;
  final double torsoYaw;

  final double headPitch;
  final double headYaw;

  /// Shoulder elevation in metres (positive shrugs the shoulders up).
  final double shrug;

  final ArmPose leftArm;
  final ArmPose rightArm;
  final LegPose leftLeg;
  final LegPose rightLeg;

  /// Contact points used to place the body on the floor.
  final Set<GroundContact> contacts;

  /// Extra height after grounding, used for jumps and running flight phases.
  final double air;

  static const standing = Pose();

  /// Shorthand for a pose with identical left and right limbs.
  static Pose both({
    double rootX = 0,
    double rootY = 0,
    double rootZ = 0,
    double bodyPitch = 0,
    double bodyRoll = 0,
    double bodyYaw = 0,
    double torsoPitch = 0,
    double torsoRoll = 0,
    double torsoYaw = 0,
    double headPitch = 0,
    double headYaw = 0,
    double shrug = 0,
    ArmPose arms = ArmPose.down,
    LegPose legs = LegPose.stand,
    Set<GroundContact> contacts = const {GroundContact.feet},
    double air = 0,
  }) {
    return Pose(
      rootX: rootX,
      rootY: rootY,
      rootZ: rootZ,
      bodyPitch: bodyPitch,
      bodyRoll: bodyRoll,
      bodyYaw: bodyYaw,
      torsoPitch: torsoPitch,
      torsoRoll: torsoRoll,
      torsoYaw: torsoYaw,
      headPitch: headPitch,
      headYaw: headYaw,
      shrug: shrug,
      leftArm: arms,
      rightArm: arms,
      leftLeg: legs,
      rightLeg: legs,
      contacts: contacts,
      air: air,
    );
  }

  Pose copyWith({
    double? rootX,
    double? rootY,
    double? rootZ,
    double? bodyPitch,
    double? bodyRoll,
    double? bodyYaw,
    double? torsoPitch,
    double? torsoRoll,
    double? torsoYaw,
    double? headPitch,
    double? headYaw,
    double? shrug,
    ArmPose? leftArm,
    ArmPose? rightArm,
    LegPose? leftLeg,
    LegPose? rightLeg,
    Set<GroundContact>? contacts,
    double? air,
  }) {
    return Pose(
      rootX: rootX ?? this.rootX,
      rootY: rootY ?? this.rootY,
      rootZ: rootZ ?? this.rootZ,
      bodyPitch: bodyPitch ?? this.bodyPitch,
      bodyRoll: bodyRoll ?? this.bodyRoll,
      bodyYaw: bodyYaw ?? this.bodyYaw,
      torsoPitch: torsoPitch ?? this.torsoPitch,
      torsoRoll: torsoRoll ?? this.torsoRoll,
      torsoYaw: torsoYaw ?? this.torsoYaw,
      headPitch: headPitch ?? this.headPitch,
      headYaw: headYaw ?? this.headYaw,
      shrug: shrug ?? this.shrug,
      leftArm: leftArm ?? this.leftArm,
      rightArm: rightArm ?? this.rightArm,
      leftLeg: leftLeg ?? this.leftLeg,
      rightLeg: rightLeg ?? this.rightLeg,
      contacts: contacts ?? this.contacts,
      air: air ?? this.air,
    );
  }

  /// Mirrors left and right limbs and lateral angles.
  Pose mirrored() {
    ArmPose mirrorArm(ArmPose arm) => arm.copyWith(out: -arm.out);
    LegPose mirrorLeg(LegPose leg) => leg.copyWith(out: -leg.out);
    return copyWith(
      rootX: -rootX,
      bodyRoll: -bodyRoll,
      bodyYaw: -bodyYaw,
      torsoRoll: -torsoRoll,
      torsoYaw: -torsoYaw,
      headYaw: -headYaw,
      leftArm: mirrorArm(rightArm),
      rightArm: mirrorArm(leftArm),
      leftLeg: mirrorLeg(rightLeg),
      rightLeg: mirrorLeg(leftLeg),
    );
  }

  static Pose lerp(Pose a, Pose b, double t) {
    return Pose(
      rootX: _lerp(a.rootX, b.rootX, t),
      rootY: _lerp(a.rootY, b.rootY, t),
      rootZ: _lerp(a.rootZ, b.rootZ, t),
      bodyPitch: _lerp(a.bodyPitch, b.bodyPitch, t),
      bodyRoll: _lerp(a.bodyRoll, b.bodyRoll, t),
      bodyYaw: _lerp(a.bodyYaw, b.bodyYaw, t),
      torsoPitch: _lerp(a.torsoPitch, b.torsoPitch, t),
      torsoRoll: _lerp(a.torsoRoll, b.torsoRoll, t),
      torsoYaw: _lerp(a.torsoYaw, b.torsoYaw, t),
      headPitch: _lerp(a.headPitch, b.headPitch, t),
      headYaw: _lerp(a.headYaw, b.headYaw, t),
      shrug: _lerp(a.shrug, b.shrug, t),
      leftArm: ArmPose.lerp(a.leftArm, b.leftArm, t),
      rightArm: ArmPose.lerp(a.rightArm, b.rightArm, t),
      leftLeg: LegPose.lerp(a.leftLeg, b.leftLeg, t),
      rightLeg: LegPose.lerp(a.rightLeg, b.rightLeg, t),
      contacts: t < 0.5 ? a.contacts : b.contacts,
      air: _lerp(a.air, b.air, t),
    );
  }

  /// Structural equality, used to verify that looping demos start and end in
  /// the same position.
  bool sameAs(Pose other, {double tolerance = 0.001}) {
    bool near(double a, double b) => (a - b).abs() <= tolerance;
    bool nearArm(ArmPose a, ArmPose b) =>
        near(a.forward, b.forward) &&
        near(a.out, b.out) &&
        near(a.elbow, b.elbow) &&
        near(a.wrist, b.wrist) &&
        near(a.twist, b.twist);
    bool nearLeg(LegPose a, LegPose b) =>
        near(a.forward, b.forward) &&
        near(a.out, b.out) &&
        near(a.knee, b.knee) &&
        near(a.ankle, b.ankle) &&
        near(a.toe, b.toe);
    return near(rootX, other.rootX) &&
        near(rootY, other.rootY) &&
        near(rootZ, other.rootZ) &&
        near(bodyPitch, other.bodyPitch) &&
        near(bodyRoll, other.bodyRoll) &&
        near(bodyYaw, other.bodyYaw) &&
        near(torsoPitch, other.torsoPitch) &&
        near(torsoRoll, other.torsoRoll) &&
        near(torsoYaw, other.torsoYaw) &&
        near(headPitch, other.headPitch) &&
        near(headYaw, other.headYaw) &&
        near(shrug, other.shrug) &&
        nearArm(leftArm, other.leftArm) &&
        nearArm(rightArm, other.rightArm) &&
        nearLeg(leftLeg, other.leftLeg) &&
        nearLeg(rightLeg, other.rightLeg) &&
        near(air, other.air) &&
        contacts.length == other.contacts.length &&
        contacts.containsAll(other.contacts);
  }
}

double _lerp(double a, double b, double t) => a + (b - a) * t;
