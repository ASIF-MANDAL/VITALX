"""Upper-body exercise motions (8 demos) for VITALX IK trainer rig."""
import math
from mathutils import Vector
from ik_rig import (
    FLAT_ANKLE_Z, WRIST_FLOOR_Z, ankle_for_flat_foot, ankle_for_ball_contact,
    eval_periodic_series, lerp,
)


def _push_up_common(u, hand_half_w=0.255, elbow_out=0.68, elbow_back=0.72):
    # Lower chest smoothly to hover ~4cm above mat while BOTH palms & toes stay glued to z=0.000!
    depth = eval_periodic_series([
        (0.00, 0.0), (0.18, 0.0), (0.48, 1.0), (0.64, 1.0), (0.90, 0.0),
    ], u, mode="smooth")
    # Straight-leg plank geometry: ball of foot at exact straight-leg distance behind pelvis (+0.825)
    pel_y = 0.02
    pel_z = lerp(0.275, 0.145, depth)
    pitch = lerp(74.0, 85.0, depth)
    ball_y = lerp(0.79, 0.81, depth)
    foot_L = ankle_for_ball_contact(0.115, ball_y, heel_lift_deg=76.0, yaw_deg=0.0)
    foot_R = ankle_for_ball_contact(-0.115, ball_y, heel_lift_deg=76.0, yaw_deg=0.0)

    # Hands planted directly under shoulders (palms flat on mat at z = WRIST_FLOOR_Z)
    hand_y = -0.455
    hand_L = Vector((hand_half_w, hand_y, WRIST_FLOOR_Z))
    hand_R = Vector((-hand_half_w, hand_y, WRIST_FLOOR_Z))

    # Slight scapula retraction at bottom, protraction at top
    protr = lerp(12.0, -14.0, depth)

    return {
        "pelvis_pos": (0.0, pel_y, pel_z),
        "pelvis_rot": (pitch, 0.0, 0.0),
        "spine_rot": (1.5, 0.0, 0.0),
        "head_rot": (-36.0, 0.0, 0.0),
        "clav_L": (-4.0, protr),
        "clav_R": (-4.0, protr),
        "foot_L": foot_L,
        "foot_R": foot_R,
        "foot_pitch_L": 76.0,
        "foot_pitch_R": 76.0,
        "knee_pole_L": Vector((0.06, 0.0, 1.0)),
        "knee_pole_R": Vector((-0.06, 0.0, 1.0)),
        "hand_L": hand_L,
        "hand_R": hand_R,
        "elbow_pole_L": Vector((elbow_out, elbow_back, 0.25)),
        "elbow_pole_R": Vector((-elbow_out, elbow_back, 0.25)),
        "wrist_dir_L": Vector((0.06, -1.0, 0.0)).normalized(),
        "wrist_dir_R": Vector((-0.06, -1.0, 0.0)).normalized(),
        "wrist_up_L": Vector((0.0, 0.0, 1.0)),
        "wrist_up_R": Vector((0.0, 0.0, 1.0)),
        "grip": 0.04,
    }


def push_up(u, rig=None):
    return _push_up_common(u, hand_half_w=0.255, elbow_out=0.68, elbow_back=0.72)


def wide_push_up(u, rig=None):
    return _push_up_common(u, hand_half_w=0.385, elbow_out=0.92, elbow_back=0.35)


def close_grip_push_up(u, rig=None):
    return _push_up_common(u, hand_half_w=0.145, elbow_out=0.30, elbow_back=0.95)


def dumbbell_shoulder_press(u, rig=None):
    # cycleMs = 2550: start at shoulder rack -> press overhead to lockout -> controlled lower
    press = eval_periodic_series([
        (0.00, 0.0), (0.16, 0.0), (0.44, 1.0), (0.62, 1.0), (0.88, 0.0),
    ], u, mode="smooth")
    breath = math.sin(u * 2.0 * math.pi) * 0.003

    hand_x = lerp(0.32, 0.17, press)
    hand_y = lerp(-0.08, -0.02, press)
    hand_z = lerp(1.36, 1.75, press) + breath
    elev = lerp(0.0, 18.0, press)

    return {
        "pelvis_pos": (0.0, -0.02, 0.812 + breath),
        "pelvis_rot": (2.0, 0.0, 0.0),
        "spine_rot": (1.0, 0.0, 0.0),
        "head_rot": (-2.0, 0.0, 0.0),
        "clav_L": (elev, 0.0),
        "clav_R": (elev, 0.0),
        "foot_L": ankle_for_flat_foot(0.18, -0.02),
        "foot_R": ankle_for_flat_foot(-0.18, -0.02),
        "foot_yaw_L": 12.0,
        "foot_yaw_R": 12.0,
        "knee_pole_L": Vector((0.20, -1.0, 0.0)),
        "knee_pole_R": Vector((-0.20, -1.0, 0.0)),
        "hand_L": Vector((hand_x, hand_y, hand_z)),
        "hand_R": Vector((-hand_x, hand_y, hand_z)),
        "elbow_pole_L": Vector((0.85, -0.30, -0.40)),
        "elbow_pole_R": Vector((-0.85, -0.30, -0.40)),
        "wrist_dir_L": Vector((0.0, -0.1, 1.0)).normalized(),
        "wrist_dir_R": Vector((0.0, -0.1, 1.0)).normalized(),
        "grip": 0.98,
    }


def dumbbell_curl(u, rig=None):
    # cycleMs = 2520: elbows pinned at ribs, zero swing, full curl to shoulder front
    curl = eval_periodic_series([
        (0.00, 0.0), (0.16, 0.0), (0.44, 1.0), (0.62, 1.0), (0.88, 0.0),
    ], u, mode="smooth")
    ang = math.radians(lerp(-8.0, 128.0, curl))
    # Forearm sweeps in arc around fixed elbow at (±0.23, -0.03, 1.08)
    elbow_L = Vector((0.235, -0.035, 1.09))
    elbow_R = Vector((-0.235, -0.035, 1.09))
    L_f = 0.226
    dy = -L_f * math.sin(ang)
    dz = -L_f * math.cos(ang)
    hand_L = elbow_L + Vector((0.015, dy, dz))
    hand_R = elbow_R + Vector((-0.015, dy, dz))

    return {
        "pelvis_pos": (0.0, -0.02, 0.812),
        "pelvis_rot": (2.0, 0.0, 0.0),
        "spine_rot": (1.0 - curl * 1.5, 0.0, 0.0),
        "head_rot": (-2.0, 0.0, 0.0),
        "foot_L": ankle_for_flat_foot(0.17, -0.02),
        "foot_R": ankle_for_flat_foot(-0.17, -0.02),
        "foot_yaw_L": 10.0,
        "foot_yaw_R": 10.0,
        "knee_pole_L": Vector((0.18, -1.0, 0.0)),
        "knee_pole_R": Vector((-0.18, -1.0, 0.0)),
        "hand_L": hand_L,
        "hand_R": hand_R,
        "elbow_pole_L": Vector((0.55, 0.72, -0.45)),
        "elbow_pole_R": Vector((-0.55, 0.72, -0.45)),
        "grip": 0.98,
    }


def overhead_tricep_extension(u, rig=None):
    # cycleMs = 2600: upper arms locked vertically overhead beside ears, forearms flex behind head
    flex = eval_periodic_series([
        (0.00, 0.0), (0.16, 0.0), (0.44, 1.0), (0.62, 1.0), (0.88, 0.0),
    ], u, mode="smooth")
    hand_y = lerp(-0.01, 0.24, flex)
    hand_z = lerp(1.78, 1.43, flex)

    return {
        "pelvis_pos": (0.0, -0.02, 0.812),
        "pelvis_rot": (2.0, 0.0, 0.0),
        "spine_rot": (2.0, 0.0, 0.0),
        "head_rot": (-4.0, 0.0, 0.0),
        "clav_L": (16.0, 0.0),
        "clav_R": (16.0, 0.0),
        "foot_L": ankle_for_flat_foot(0.175, -0.02),
        "foot_R": ankle_for_flat_foot(-0.175, -0.02),
        "foot_yaw_L": 10.0,
        "foot_yaw_R": 10.0,
        "knee_pole_L": Vector((0.18, -1.0, 0.0)),
        "knee_pole_R": Vector((-0.18, -1.0, 0.0)),
        "hand_L": Vector((0.065, hand_y, hand_z)),
        "hand_R": Vector((-0.065, hand_y, hand_z)),
        "elbow_pole_L": Vector((0.35, -0.85, 0.30)),
        "elbow_pole_R": Vector((-0.35, -0.85, 0.30)),
        "grip": 0.94,
    }


def lateral_raise(u, rig=None):
    # cycleMs = 2650: raise arms smoothly out to sides (slight scapular plane forward angle) to shoulder height
    raise_t = eval_periodic_series([
        (0.00, 0.0), (0.16, 0.0), (0.44, 1.0), (0.62, 1.0), (0.88, 0.0),
    ], u, mode="smooth")
    ang = math.radians(lerp(12.0, 88.0, raise_t))
    reach = 0.445
    hand_x = 0.175 + reach * math.sin(ang)
    hand_z = 1.32 - reach * math.cos(ang)
    hand_y = lerp(-0.06, -0.14, raise_t)

    return {
        "pelvis_pos": (0.0, -0.02, 0.812),
        "pelvis_rot": (3.0, 0.0, 0.0),
        "spine_rot": (2.0, 0.0, 0.0),
        "head_rot": (-3.0, 0.0, 0.0),
        "clav_L": (lerp(0.0, 8.0, raise_t), 0.0),
        "clav_R": (lerp(0.0, 8.0, raise_t), 0.0),
        "foot_L": ankle_for_flat_foot(0.17, -0.02),
        "foot_R": ankle_for_flat_foot(-0.17, -0.02),
        "foot_yaw_L": 10.0,
        "foot_yaw_R": 10.0,
        "knee_pole_L": Vector((0.18, -1.0, 0.0)),
        "knee_pole_R": Vector((-0.18, -1.0, 0.0)),
        "hand_L": Vector((hand_x, hand_y, hand_z)),
        "hand_R": Vector((-hand_x, hand_y, hand_z)),
        "elbow_pole_L": Vector((0.15, 0.70, -0.65)),
        "elbow_pole_R": Vector((-0.15, 0.70, -0.65)),
        "grip": 0.98,
    }


def bent_over_dumbbell_row(u, rig=None):
    # cycleMs = 2500: flat 45-deg hip hinge, pull elbows straight back past ribs
    pull = eval_periodic_series([
        (0.00, 0.0), (0.16, 0.0), (0.44, 1.0), (0.62, 1.0), (0.88, 0.0),
    ], u, mode="smooth")
    hand_y = lerp(-0.41, -0.15, pull)
    hand_z = lerp(0.68, 0.96, pull)
    hand_x = lerp(0.24, 0.255, pull)

    return {
        "pelvis_pos": (0.0, 0.14, 0.765),
        "pelvis_rot": (42.0, 0.0, 0.0),
        "spine_rot": (6.0, 0.0, 0.0),
        "head_rot": (-28.0, 0.0, 0.0),
        "clav_L": (lerp(0.0, 4.0, pull), lerp(8.0, -18.0, pull)),
        "clav_R": (lerp(0.0, 4.0, pull), lerp(8.0, -18.0, pull)),
        "foot_L": ankle_for_flat_foot(0.18, -0.02),
        "foot_R": ankle_for_flat_foot(-0.18, -0.02),
        "foot_yaw_L": 12.0,
        "foot_yaw_R": 12.0,
        "knee_pole_L": Vector((0.22, -1.0, 0.0)),
        "knee_pole_R": Vector((-0.22, -1.0, 0.0)),
        "hand_L": Vector((hand_x, hand_y, hand_z)),
        "hand_R": Vector((-hand_x, hand_y, hand_z)),
        "elbow_pole_L": Vector((0.35, 0.72, 0.60)),
        "elbow_pole_R": Vector((-0.35, 0.72, 0.60)),
        "grip": 0.98,
    }


UPPER_MOTIONS = {
    "push-up": push_up,
    "wide-push-up": wide_push_up,
    "close-grip-push-up": close_grip_push_up,
    "dumbbell-shoulder-press": dumbbell_shoulder_press,
    "dumbbell-curl": dumbbell_curl,
    "overhead-tricep-extension": overhead_tricep_extension,
    "lateral-raise": lateral_raise,
    "bent-over-dumbbell-row": bent_over_dumbbell_row,
}
