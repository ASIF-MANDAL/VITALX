import 'dart:math' as math;

import '../../../data/demo/pose.dart';

/// Minimal 3D vector used by the trainer rig and camera.
class Vec3 {
  const Vec3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  static const zero = Vec3(0, 0, 0);
  static const up = Vec3(0, 1, 0);
  static const down = Vec3(0, -1, 0);
  static const right = Vec3(1, 0, 0);
  static const forward = Vec3(0, 0, 1);

  Vec3 operator +(Vec3 other) => Vec3(x + other.x, y + other.y, z + other.z);
  Vec3 operator -(Vec3 other) => Vec3(x - other.x, y - other.y, z - other.z);
  Vec3 operator *(double s) => Vec3(x * s, y * s, z * s);
  Vec3 operator -() => Vec3(-x, -y, -z);

  double get length => math.sqrt(x * x + y * y + z * z);

  Vec3 get normalized {
    final l = length;
    return l < 1e-9 ? this : Vec3(x / l, y / l, z / l);
  }

  double dot(Vec3 o) => x * o.x + y * o.y + z * o.z;

  Vec3 lerp(Vec3 other, double t) => Vec3(x + (other.x - x) * t, y + (other.y - y) * t, z + (other.z - z) * t);

  static Vec3 between(Vec3 a, Vec3 b, double t) => a.lerp(b, t);

  /// Rotation about the lateral (x) axis. Positive pitches "up" forward (+z).
  Vec3 rotateX(double degrees) {
    final r = degrees * math.pi / 180;
    final c = math.cos(r), s = math.sin(r);
    return Vec3(x, y * c - z * s, y * s + z * c);
  }

  /// Rotation about the vertical (y) axis. Positive turns forward (+z) to +x.
  Vec3 rotateY(double degrees) {
    final r = degrees * math.pi / 180;
    final c = math.cos(r), s = math.sin(r);
    return Vec3(x * c + z * s, y, -x * s + z * c);
  }

  /// Rotation about the forward (z) axis. Positive moves "down" to +x.
  Vec3 rotateZ(double degrees) {
    final r = degrees * math.pi / 180;
    final c = math.cos(r), s = math.sin(r);
    return Vec3(x * c - y * s, x * s + y * c, z);
  }

  @override
  String toString() => 'Vec3(${x.toStringAsFixed(3)}, ${y.toStringAsFixed(3)}, ${z.toStringAsFixed(3)})';
}

/// Fixed body proportions (metres) of the VITALX trainer: an athletic 1.78 m
/// figure with realistic limb-to-torso ratios.
class RigDims {
  static const double hipHeight = 0.94;
  static const double thigh = 0.44;
  static const double shin = 0.42;
  static const double footHeel = 0.055;
  static const double footToe = 0.18;
  static const double upperArm = 0.29;
  static const double forearm = 0.26;
  static const double hand = 0.10;
  static const double shoulderWidth = 0.42;
  static const double hipWidth = 0.28;
  static const double torso = 0.42;
  static const double neck = 0.10;
  static const double headCenter = 0.115;
}

/// 3D skeleton produced from a [Pose].
class RigPose {
  RigPose({
    required this.pose,
    required this.pelvis,
    required this.waist,
    required this.chest,
    required this.neckBase,
    required this.headCenter,
    required this.headTop,
    required this.headUp,
    required this.headForward,
    required this.spineUp,
    required this.spineSide,
    required this.spineForward,
    required this.bodyForward,
    required this.bodySide,
    required this.shoulderL,
    required this.shoulderR,
    required this.elbowL,
    required this.elbowR,
    required this.wristL,
    required this.wristR,
    required this.handL,
    required this.handR,
    required this.handTipL,
    required this.handTipR,
    required this.hipL,
    required this.hipR,
    required this.kneeL,
    required this.kneeR,
    required this.ankleL,
    required this.ankleR,
    required this.heelL,
    required this.heelR,
    required this.toeL,
    required this.toeR,
    required this.contacts,
    required this.groundShift,
  });

  final Pose pose;

  final Vec3 pelvis;
  final Vec3 waist;
  final Vec3 chest;
  final Vec3 neckBase;
  final Vec3 headCenter;
  final Vec3 headTop;
  final Vec3 headUp;
  final Vec3 headForward;
  final Vec3 spineUp;
  final Vec3 spineSide;
  final Vec3 spineForward;
  final Vec3 bodyForward;
  final Vec3 bodySide;

  final Vec3 shoulderL, shoulderR;
  final Vec3 elbowL, elbowR;
  final Vec3 wristL, wristR;
  final Vec3 handL, handR;
  final Vec3 handTipL, handTipR;

  final Vec3 hipL, hipR;
  final Vec3 kneeL, kneeR;
  final Vec3 ankleL, ankleR;
  final Vec3 heelL, heelR;
  final Vec3 toeL, toeR;

  /// Contact points per [GroundContact] after grounding.
  final Map<GroundContact, List<Vec3>> contacts;

  /// Vertical shift applied by the grounding solver (metres).
  final double groundShift;

  Vec3 get upperBack => chest - spineForward * 0.075 + spineUp * 0.015;
  Vec3 get chestFront => chest + spineForward * 0.085 - spineUp * 0.01;
  Vec3 get pelvisBack => pelvis - bodyForward * 0.085;
  Vec3 get pelvisFront => pelvis + bodyForward * 0.075;

  /// All joints, used for camera framing and bounds.
  List<Vec3> get allPoints => [
        pelvis,
        waist,
        chest,
        neckBase,
        headCenter,
        headTop,
        shoulderL,
        shoulderR,
        elbowL,
        elbowR,
        wristL,
        wristR,
        handL,
        handR,
        handTipL,
        handTipR,
        hipL,
        hipR,
        kneeL,
        kneeR,
        ankleL,
        ankleR,
        heelL,
        heelR,
        toeL,
        toeR,
      ];

  /// Lowest floor contact among the pose's contact set.
  double get floorY {
    var minY = double.infinity;
    for (final pts in contacts.values) {
      for (final p in pts) {
        if (p.y < minY) minY = p.y;
      }
    }
    return minY.isFinite ? minY : 0;
  }
}

/// Forward-kinematics solver turning authored poses into a 3D skeleton placed
/// on the floor.
class Rig {
  const Rig._();

  static RigPose solve(Pose pose) {
    Vec3 upper(Vec3 v) => v
        .rotateX(pose.torsoPitch)
        .rotateZ(pose.torsoRoll)
        .rotateY(pose.torsoYaw)
        .rotateX(pose.bodyPitch)
        .rotateZ(pose.bodyRoll)
        .rotateY(pose.bodyYaw);

    Vec3 body(Vec3 v) => v.rotateX(pose.bodyPitch).rotateZ(pose.bodyRoll).rotateY(pose.bodyYaw);

    final pelvis = Vec3(pose.rootX, RigDims.hipHeight + pose.rootY, pose.rootZ);

    final spineUp = upper(Vec3.up);
    final spineSide = upper(Vec3.right);
    final spineForward = upper(Vec3.forward);
    final bodyForward = body(Vec3.forward);
    final bodySide = body(Vec3.right);

    final waist = pelvis + spineUp * 0.11;
    final chest = pelvis + spineUp * RigDims.torso + spineForward * 0.012;
    final neckBase = chest + spineUp * RigDims.neck;

    // Head.
    final headLocalUp = Vec3.up.rotateX(pose.headPitch).rotateY(pose.headYaw);
    final headLocalFwd = Vec3.forward.rotateX(pose.headPitch).rotateY(pose.headYaw);
    final headUp = upper(headLocalUp);
    final headForward = upper(headLocalFwd);
    final headCenter = neckBase + headUp * RigDims.headCenter;
    final headTop = headCenter + headUp * 0.10;

    // Shoulders.
    final shoulderL = chest + spineUp * 0.045 - spineSide * (RigDims.shoulderWidth / 2) + spineUp * pose.shrug;
    final shoulderR = chest + spineUp * 0.045 + spineSide * (RigDims.shoulderWidth / 2) + spineUp * pose.shrug;

    Vec3 armDir(ArmPose arm, double sign, {required bool forearm}) {
      if (!forearm) {
        return upper(Vec3.down.rotateX(-arm.forward).rotateZ(sign * arm.out));
      }
      // The forearm bends around the upper arm's own lateral axis, rotated by
      // [ArmPose.twist], then the whole arm is swung into place.
      final bent = Vec3.down
          .rotateX(-arm.elbow)
          .rotateY(sign * arm.twist)
          .rotateX(-arm.forward)
          .rotateZ(sign * arm.out);
      return upper(bent);
    }

    final upperArmL = armDir(pose.leftArm, -1, forearm: false);
    final upperArmR = armDir(pose.rightArm, 1, forearm: false);
    final foreArmL = armDir(pose.leftArm, -1, forearm: true);
    final foreArmR = armDir(pose.rightArm, 1, forearm: true);

    final elbowL = shoulderL + upperArmL * RigDims.upperArm;
    final elbowR = shoulderR + upperArmR * RigDims.upperArm;
    final wristL = elbowL + foreArmL * RigDims.forearm;
    final wristR = elbowR + foreArmR * RigDims.forearm;
    final handL = wristL + foreArmL * (RigDims.hand * 0.5);
    final handR = wristR + foreArmR * (RigDims.hand * 0.5);
    final handTipL = wristL + foreArmL * RigDims.hand;
    final handTipR = wristR + foreArmR * RigDims.hand;

    // Hips.
    final hipL = pelvis - bodySide * (RigDims.hipWidth / 2);
    final hipR = pelvis + bodySide * (RigDims.hipWidth / 2);

    Vec3 legDir(LegPose leg, double sign, {required bool shin}) {
      final thighLocal = Vec3.down.rotateX(-leg.forward).rotateZ(sign * leg.out);
      final local = shin ? thighLocal.rotateX(leg.knee) : thighLocal;
      return body(local);
    }

    final thighL = legDir(pose.leftLeg, -1, shin: false);
    final thighR = legDir(pose.rightLeg, 1, shin: false);
    final shinL = legDir(pose.leftLeg, -1, shin: true);
    final shinR = legDir(pose.rightLeg, 1, shin: true);

    final kneeL = hipL + thighL * RigDims.thigh;
    final kneeR = hipR + thighR * RigDims.thigh;
    final ankleL = kneeL + shinL * RigDims.shin;
    final ankleR = kneeR + shinR * RigDims.shin;

    Vec3 footDir(LegPose leg) => body(Vec3.forward.rotateX(leg.ankle));
    final fL = footDir(pose.leftLeg);
    final fR = footDir(pose.rightLeg);
    final heelL = ankleL - fL * RigDims.footHeel - Vec3.up * 0.048;
    final heelR = ankleR - fR * RigDims.footHeel - Vec3.up * 0.048;
    final toeL = ankleL + fL * RigDims.footToe - Vec3.up * 0.056;
    final toeR = ankleR + fR * RigDims.footToe - Vec3.up * 0.056;

    // Contact points before grounding.
    List<Vec3> contactPts(GroundContact c) {
      switch (c) {
        case GroundContact.feet:
          return [heelL, toeL, heelR, toeR];
        case GroundContact.toes:
          return [toeL, toeR];
        case GroundContact.hands:
          return [handL - Vec3.up * 0.035, handR - Vec3.up * 0.035];
        case GroundContact.forearms:
          return [
            (elbowL + wristL) * 0.5 - Vec3.up * 0.04,
            (elbowR + wristR) * 0.5 - Vec3.up * 0.04,
          ];
        case GroundContact.back:
          return [chest - spineForward * 0.075 - Vec3.up * 0.01, waist - spineForward * 0.07];
        case GroundContact.glutes:
          return [pelvis - bodyForward * 0.085 - Vec3.up * 0.035];
        case GroundContact.knees:
          return [kneeL - Vec3.up * 0.055, kneeR - Vec3.up * 0.055];
        case GroundContact.head:
          return [headCenter - headUp * 0.10];
      }
    }

    final rawContacts = <GroundContact, List<Vec3>>{};
    var minY = double.infinity;
    for (final c in pose.contacts) {
      final pts = contactPts(c);
      rawContacts[c] = pts;
      for (final p in pts) {
        if (p.y < minY) minY = p.y;
      }
    }
    final shift = minY.isFinite ? -minY + pose.air : pose.air;
    final d = Vec3(0, shift, 0);
    Vec3 s(Vec3 v) => v + d;

    return RigPose(
      pose: pose,
      pelvis: s(pelvis),
      waist: s(waist),
      chest: s(chest),
      neckBase: s(neckBase),
      headCenter: s(headCenter),
      headTop: s(headTop),
      headUp: headUp,
      headForward: headForward,
      spineUp: spineUp,
      spineSide: spineSide,
      spineForward: spineForward,
      bodyForward: bodyForward,
      bodySide: bodySide,
      shoulderL: s(shoulderL),
      shoulderR: s(shoulderR),
      elbowL: s(elbowL),
      elbowR: s(elbowR),
      wristL: s(wristL),
      wristR: s(wristR),
      handL: s(handL),
      handR: s(handR),
      handTipL: s(handTipL),
      handTipR: s(handTipR),
      hipL: s(hipL),
      hipR: s(hipR),
      kneeL: s(kneeL),
      kneeR: s(kneeR),
      ankleL: s(ankleL),
      ankleR: s(ankleR),
      heelL: s(heelL),
      heelR: s(heelR),
      toeL: s(toeL),
      toeR: s(toeR),
      contacts: {for (final e in rawContacts.entries) e.key: e.value.map(s).toList()},
      groundShift: shift,
    );
  }
}
