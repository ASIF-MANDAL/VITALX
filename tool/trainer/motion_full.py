"""Full-body exercise motions (5 demos) for VITALX IK trainer rig.

Includes the hero deadlift, kettlebell swing, burpee, jumping jack, and high knees.
"""
import math
from mathutils import Vector
from ik_rig import (
    FLAT_ANKLE_Z, WRIST_FLOOR_Z, ankle_for_flat_foot, ankle_for_ball_contact,
    eval_periodic_series, lerp, vlerp,
)


def deadlift(u, rig=None):
    # cycleMs = 3500:
    # Barbell plate radius = 0.205 -> floor bar center sits at z = 0.205!
    # Vertical bar path right over midfoot (y = -0.105).
    lift = eval_periodic_series([
        (0.00, 0.0), (0.14, 0.0), (0.44, 1.0), (0.60, 1.0), (0.88, 0.0),
    ], u, mode="smooth")
    breath = math.sin(u * 2.0 * math.pi) * 0.003

    # Hinge hips back & slightly down (NOT a deep squat!)
    pel_z = lerp(0.555, 0.812, lift) + breath
    pel_y = lerp(0.245, -0.020, lift)
    p_pitch = lerp(42.0, 1.5, lift)
    s_pitch = lerp(12.0, 1.5, lift)
    h_pitch = lerp(-30.0, -2.0, lift)

    # Bar height: floor rest at z=0.205 (plates touch mat!) -> hip lockout at z=0.72
    bar_z = lerp(0.205, 0.720, lift) + breath
    bar_y = lerp(-0.105, -0.115, lift)

    return {
        "pelvis_pos": (0.0, pel_y, pel_z),
        "pelvis_rot": (p_pitch, 0.0, 0.0),
        "spine_rot": (s_pitch, 0.0, 0.0),
        "head_rot": (h_pitch, 0.0, 0.0),
        "clav_L": (-4.0, -8.0),  # Lats packed back and down!
        "clav_R": (-4.0, -8.0),
        "foot_L": ankle_for_flat_foot(0.165, -0.02),
        "foot_R": ankle_for_flat_foot(-0.165, -0.02),
        "foot_yaw_L": 10.0,
        "foot_yaw_R": 10.0,
        "knee_pole_L": Vector((0.22, -1.0, 0.0)),
        "knee_pole_R": Vector((-0.22, -1.0, 0.0)),
        # Straight arms gripping bar shaft just outside shins/thighs
        "hand_L": Vector((0.275, bar_y, bar_z)),
        "hand_R": Vector((-0.275, bar_y, bar_z)),
        "elbow_pole_L": Vector((0.65, 0.70, -0.25)),
        "elbow_pole_R": Vector((-0.65, 0.70, -0.25)),
        "grip": 0.99,
    }


def kettlebell_swing(u, rig=None):
    # cycleMs = 1570: true explosive HIP HINGE (minimal knee bend!), NOT a squat!
    # u=0.00 lockout top -> 0.45 deep hinge backswing -> 0.92 snap up to chest height
    hinge = eval_periodic_series([
        (0.00, 0.0), (0.14, 0.0), (0.48, 1.0), (0.60, 1.0), (0.90, 0.0),
    ], u, mode="smooth")

    pel_z = lerp(0.812, 0.675, hinge)
    pel_y = lerp(-0.02, 0.22, hinge)
    p_pitch = lerp(0.0, 48.0, hinge)
    s_pitch = lerp(1.0, 8.0, hinge)
    h_pitch = lerp(-2.0, -32.0, hinge)

    # Hands swing smoothly from chest-height float down between thighs!
    arm_y = lerp(-0.56, 0.04, hinge)
    arm_z = lerp(1.18, 0.56, hinge)

    return {
        "pelvis_pos": (0.0, pel_y, pel_z),
        "pelvis_rot": (p_pitch, 0.0, 0.0),
        "spine_rot": (s_pitch, 0.0, 0.0),
        "head_rot": (h_pitch, 0.0, 0.0),
        "clav_L": (-2.0, -6.0),
        "clav_R": (-2.0, -6.0),
        "foot_L": ankle_for_flat_foot(0.225, -0.02),
        "foot_R": ankle_for_flat_foot(-0.225, -0.02),
        "foot_yaw_L": 18.0,
        "foot_yaw_R": 18.0,
        "knee_pole_L": Vector((0.35, -1.0, 0.0)),
        "knee_pole_R": Vector((-0.35, -1.0, 0.0)),
        "hand_L": Vector((0.065, arm_y, arm_z)),
        "hand_R": Vector((-0.065, arm_y, arm_z)),
        "elbow_pole_L": Vector((0.55, 0.70, -0.35)),
        "elbow_pole_R": Vector((-0.55, 0.70, -0.35)),
        "grip": 0.96,
    }


def burpee(u, rig=None):
    # cycleMs = 3450:
    # 0.00-0.13 stand tall
    # 0.13-0.28 hands down (squat to plant hands flat)
    # 0.28-0.47 high plank (BOTH hands & toes planted flat on mat — ZERO floating feet!)
    # 0.47-0.59 feet back in (squat)
    # 0.59-0.74 jump and reach (airborne, arms overhead!)
    # 0.74-0.85 soft landing squat
    # 0.85-1.00 stand tall
    pel_pos = eval_periodic_series([
        (0.00, Vector((0.0, -0.02, 0.850))),
        (0.12, Vector((0.0, -0.02, 0.850))),
        (0.27, Vector((0.0, 0.08, 0.360))),
        (0.41, Vector((0.0, 0.02, 0.275))),
        (0.48, Vector((0.0, 0.02, 0.275))),
        (0.60, Vector((0.0, 0.08, 0.380))),
        (0.73, Vector((0.0, -0.02, 1.120))),
        (0.79, Vector((0.0, -0.02, 1.060))),
        (0.88, Vector((0.0, 0.05, 0.560))),
        (0.97, Vector((0.0, -0.02, 0.850))),
    ], u, mode="smooth")

    p_pitch = eval_periodic_series([
        (0.00, 2.0), (0.12, 2.0), (0.27, 46.0), (0.41, 74.0), (0.48, 74.0),
        (0.60, 42.0), (0.73, 0.0), (0.79, 2.0), (0.88, 22.0), (0.97, 2.0),
    ], u, mode="smooth")
    s_pitch = eval_periodic_series([
        (0.00, 2.0), (0.12, 2.0), (0.27, 10.0), (0.41, 1.5), (0.48, 1.5),
        (0.60, 10.0), (0.73, 0.0), (0.79, 1.0), (0.88, 6.0), (0.97, 2.0),
    ], u, mode="smooth")
    h_pitch = eval_periodic_series([
        (0.00, -2.0), (0.27, -28.0), (0.41, -36.0), (0.48, -36.0),
        (0.60, -26.0), (0.73, -4.0), (0.88, -14.0), (0.97, -2.0),
    ], u, mode="smooth")

    # Feet transition cleanly from flat standing -> balls kicked back in plank -> jump air -> soft land!
    foot_L = eval_periodic_series([
        (0.00, ankle_for_flat_foot(0.17, -0.02)),
        (0.12, ankle_for_flat_foot(0.17, -0.02)),
        (0.27, ankle_for_flat_foot(0.18, -0.02)),
        (0.41, ankle_for_ball_contact(0.115, 0.80, heel_lift_deg=76.0)),
        (0.48, ankle_for_ball_contact(0.115, 0.80, heel_lift_deg=76.0)),
        (0.60, ankle_for_flat_foot(0.18, -0.02)),
        (0.73, ankle_for_ball_contact(0.15, -0.14, heel_lift_deg=42.0, floor_z=0.28)),
        (0.79, ankle_for_ball_contact(0.15, -0.14, heel_lift_deg=34.0, floor_z=0.22)),
        (0.88, ankle_for_flat_foot(0.17, -0.02)),
        (0.97, ankle_for_flat_foot(0.17, -0.02)),
    ], u, mode="smooth")
    foot_R = Vector((-foot_L.x, foot_L.y, foot_L.z))

    fp = eval_periodic_series([
        (0.00, 0.0), (0.27, 0.0), (0.41, 76.0), (0.48, 76.0),
        (0.60, 0.0), (0.73, 42.0), (0.79, 34.0), (0.88, 0.0),
    ], u, mode="smooth")

    hand_L = eval_periodic_series([
        (0.00, Vector((0.24, -0.08, 0.90))),
        (0.12, Vector((0.24, -0.08, 0.90))),
        (0.27, Vector((0.24, -0.46, WRIST_FLOOR_Z))),
        (0.41, Vector((0.25, -0.455, WRIST_FLOOR_Z))),
        (0.48, Vector((0.25, -0.455, WRIST_FLOOR_Z))),
        (0.60, Vector((0.24, -0.42, WRIST_FLOOR_Z + 0.04))),
        (0.73, Vector((0.22, -0.12, 1.98))),
        (0.79, Vector((0.22, -0.12, 1.90))),
        (0.88, Vector((0.24, -0.22, 0.88))),
        (0.97, Vector((0.24, -0.08, 0.90))),
    ], u, mode="smooth")
    hand_R = Vector((-hand_L.x, hand_L.y, hand_L.z))

    grip = eval_periodic_series([
        (0.00, 0.22), (0.24, 0.04), (0.50, 0.04), (0.64, 0.16), (0.95, 0.22),
    ], u, mode="smooth")

    return {
        "pelvis_pos": pel_pos,
        "pelvis_rot": (p_pitch, 0.0, 0.0),
        "spine_rot": (s_pitch, 0.0, 0.0),
        "head_rot": (h_pitch, 0.0, 0.0),
        "foot_L": foot_L,
        "foot_R": foot_R,
        "foot_pitch_L": fp,
        "foot_pitch_R": fp,
        "knee_pole_L": Vector((0.26, -1.0, 0.0)),
        "knee_pole_R": Vector((-0.26, -1.0, 0.0)),
        "hand_L": hand_L,
        "hand_R": hand_R,
        "elbow_pole_L": Vector((0.68, 0.65, 0.20)),
        "elbow_pole_R": Vector((-0.68, 0.65, 0.20)),
        "grip": grip,
    }


def jumping_jack(u, rig=None):
    # Smooth rhythmic jump-out with arms sweeping all the way overhead and soft knee landing!
    open_t = eval_periodic_series([
        (0.00, 0.0), (0.14, 0.0), (0.44, 1.0), (0.58, 1.0), (0.88, 0.0),
    ], u, mode="smooth")
    hop = math.sin(min(1.0, open_t * 1.15) * math.pi) * 0.075 if 0.08 < u < 0.44 else 0.0
    if 0.58 < u < 0.88:
        hop = math.sin(((u - 0.58) / 0.30) * math.pi) * 0.065

    foot_x = lerp(0.115, 0.365, open_t)
    heel_deg = lerp(0.0, 16.0, open_t) if hop > 0.01 else 0.0
    foot_L = ankle_for_ball_contact(foot_x, -0.145, heel_lift_deg=heel_deg, yaw_deg=lerp(4.0, 18.0, open_t), floor_z=hop)
    foot_R = ankle_for_ball_contact(-foot_x, -0.145, heel_lift_deg=heel_deg, yaw_deg=lerp(-4.0, -18.0, open_t), floor_z=hop)

    # Arms sweep in clean lateral arc from hips to overhead clap!
    ang = math.radians(lerp(12.0, 168.0, open_t))
    reach = 0.445
    hand_x = 0.165 + reach * math.sin(ang)
    hand_z = 1.32 - reach * math.cos(ang) + hop
    hand_y = lerp(-0.04, -0.08, open_t)

    # Soft knee absorption at bottom of landing
    pel_z = 0.812 + hop - lerp(0.0, 0.065, open_t)

    return {
        "pelvis_pos": (0.0, -0.02, pel_z),
        "pelvis_rot": (2.0, 0.0, 0.0),
        "spine_rot": (1.0, 0.0, 0.0),
        "head_rot": (-2.0, 0.0, 0.0),
        "clav_L": (lerp(0.0, 16.0, open_t), 0.0),
        "clav_R": (lerp(0.0, 16.0, open_t), 0.0),
        "foot_L": foot_L,
        "foot_R": foot_R,
        "foot_pitch_L": heel_deg,
        "foot_pitch_R": heel_deg,
        "foot_yaw_L": lerp(4.0, 18.0, open_t),
        "foot_yaw_R": lerp(4.0, 18.0, open_t),
        "knee_pole_L": Vector((0.30, -1.0, 0.0)),
        "knee_pole_R": Vector((-0.30, -1.0, 0.0)),
        "hand_L": Vector((hand_x, hand_y, hand_z)),
        "hand_R": Vector((-hand_x, hand_y, hand_z)),
        "elbow_pole_L": Vector((0.40, 0.70, -0.50)),
        "elbow_pole_R": Vector((-0.40, 0.70, -0.50)),
        "grip": 0.15,
    }


def high_knees(u, rig=None):
    # Fast alternating sprint march: knee drives cleanly up to hip height with opposite arm pump!
    sw = math.sin(u * 2.0 * math.pi)  # +1 = L knee high, -1 = R knee high
    lift_L = max(0.0, sw)
    lift_R = max(0.0, -sw)

    # Planted foot on ball of foot with subtle athletic bounce
    bounce = abs(sw) * 0.035
    foot_L = ankle_for_ball_contact(0.145, lerp(-0.14, -0.26, lift_L),
                                    heel_lift_deg=lerp(18.0, 32.0, lift_L),
                                    floor_z=lerp(0.0, 0.42, lift_L) + bounce * 0.4)
    foot_R = ankle_for_ball_contact(-0.145, lerp(-0.14, -0.26, lift_R),
                                    heel_lift_deg=lerp(18.0, 32.0, lift_R),
                                    floor_z=lerp(0.0, 0.42, lift_R) + bounce * 0.4)

    # Opposite arm pump (L arm drives forward when R knee drives up)
    pump = -sw
    hand_L = Vector((0.23, lerp(0.08, -0.28, (pump + 1.0) * 0.5), lerp(0.95, 1.24, (pump + 1.0) * 0.5)))
    hand_R = Vector((-0.23, lerp(0.08, -0.28, (-pump + 1.0) * 0.5), lerp(0.95, 1.24, (-pump + 1.0) * 0.5)))

    return {
        "pelvis_pos": (0.0, -0.02, 0.822 + bounce),
        "pelvis_rot": (5.0, 0.0, -sw * 5.0),
        "spine_rot": (3.0, 0.0, sw * 10.0),
        "head_rot": (-5.0, 0.0, -sw * 4.0),
        "foot_L": foot_L,
        "foot_R": foot_R,
        "foot_pitch_L": lerp(18.0, 32.0, lift_L),
        "foot_pitch_R": lerp(18.0, 32.0, lift_R),
        "knee_pole_L": Vector((0.18, -1.0, 0.25)),
        "knee_pole_R": Vector((-0.18, -1.0, 0.25)),
        "hand_L": hand_L,
        "hand_R": hand_R,
        "elbow_pole_L": Vector((0.55, 0.72, -0.45)),
        "elbow_pole_R": Vector((-0.55, 0.72, -0.45)),
        "grip": 0.40,
    }


FULL_MOTIONS = {
    "deadlift": deadlift,
    "kettlebell-swing": kettlebell_swing,
    "burpee": burpee,
    "jumping-jack": jumping_jack,
    "high-knees": high_knees,
}
