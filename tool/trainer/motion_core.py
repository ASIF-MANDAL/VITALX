"""Core exercise motions (7 demos) for VITALX IK trainer rig."""
import math
from mathutils import Vector
from ik_rig import (
    FLAT_ANKLE_Z, WRIST_FLOOR_Z, ankle_for_flat_foot, ankle_for_ball_contact,
    eval_periodic_series, lerp,
)


def plank(u, rig=None):
    # Forearm plank: subtle breathing brace, straight line head-shoulders-hips-heels!
    breath = math.sin(u * 2.0 * math.pi) * 0.008
    foot_L = ankle_for_ball_contact(0.115, 0.80, heel_lift_deg=76.0)
    foot_R = ankle_for_ball_contact(-0.115, 0.80, heel_lift_deg=76.0)

    return {
        "pelvis_pos": (0.0, 0.02, 0.255 + breath),
        "pelvis_rot": (78.0, 0.0, 0.0),
        "spine_rot": (1.5, 0.0, 0.0),
        "head_rot": (-32.0, 0.0, 0.0),
        "foot_L": foot_L,
        "foot_R": foot_R,
        "foot_pitch_L": 76.0,
        "foot_pitch_R": 76.0,
        "knee_pole_L": Vector((0.06, 0.0, 1.0)),
        "knee_pole_R": Vector((-0.06, 0.0, 1.0)),
        # Forearms planted parallel ahead on mat; elbows directly under shoulders
        "hand_L": Vector((0.18, -0.60, 0.036)),
        "hand_R": Vector((-0.18, -0.60, 0.036)),
        "elbow_pole_L": Vector((0.15, 0.30, -1.0)),
        "elbow_pole_R": Vector((-0.15, 0.30, -1.0)),
        "wrist_dir_L": Vector((0.0, -1.0, 0.0)),
        "wrist_dir_R": Vector((0.0, -1.0, 0.0)),
        "grip": 0.65,
    }


def side_plank(u, rig=None):
    # Right forearm grounded on mat, body facing -Y (front camera sees full lateral silhouette!)
    breath = math.sin(u * 2.0 * math.pi) * 0.008
    return {
        "pelvis_pos": (0.0, 0.0, 0.29 + breath),
        "pelvis_rot": (0.0, 76.0, 0.0),
        "spine_rot": (0.0, -2.0, 0.0),
        "head_rot": (0.0, -8.0, 0.0),
        # Stacked legs extending to +X (athlete's right side down on -X elbow)
        "foot_L": Vector((0.76, -0.02, 0.145)),
        "foot_R": Vector((0.76, -0.02, 0.055)),
        "foot_pitch_L": 10.0,
        "foot_pitch_R": 10.0,
        "knee_pole_L": Vector((0.0, -1.0, 0.15)),
        "knee_pole_R": Vector((0.0, -1.0, 0.05)),
        # Supporting right forearm straight ahead on mat
        "hand_R": Vector((-0.48, -0.26, 0.038)),
        "elbow_pole_R": Vector((-0.25, 0.15, -1.0)),
        "wrist_dir_R": Vector((0.0, -1.0, 0.0)),
        # Top left arm straight up toward ceiling
        "hand_L": Vector((-0.34, -0.04, 0.88 + breath)),
        "elbow_pole_L": Vector((0.30, 0.85, 0.20)),
        "grip": 0.22,
    }


def crunch(u, rig=None):
    # Supine spinal flexion (NOT a full sit-up): lower back stays glued to mat!
    curl = eval_periodic_series([
        (0.00, 0.0), (0.16, 0.0), (0.44, 1.0), (0.62, 1.0), (0.88, 0.0),
    ], u, mode="smooth")
    # Spine curve: lumbar stays flat, thoracic curls upward smoothly!
    c_ang = lerp(0.0, 38.0, curl)
    curve = [
        (0.0, 0.0, 0.0),
        (c_ang * 0.12, 0.0, 0.0),
        (c_ang * 0.30, 0.0, 0.0),
        (c_ang * 0.32, 0.0, 0.0),
        (c_ang * 0.26, 0.0, 0.0),
    ]
    hand_z = lerp(0.14, 0.36, curl)
    hand_y = lerp(0.54, 0.35, curl)

    return {
        "pelvis_pos": (0.0, 0.06, 0.105),
        "pelvis_rot": (-88.0, 0.0, 0.0),
        "spine_curve": curve,
        "head_rot": (lerp(4.0, 18.0, curl), 0.0, 0.0),
        "foot_L": ankle_for_flat_foot(0.165, -0.44),
        "foot_R": ankle_for_flat_foot(-0.165, -0.44),
        "knee_pole_L": Vector((0.18, -0.2, 1.0)),
        "knee_pole_R": Vector((-0.18, -0.2, 1.0)),
        # Fingertips lightly behind ears
        "hand_L": Vector((0.14, hand_y, hand_z)),
        "hand_R": Vector((-0.14, hand_y, hand_z)),
        "elbow_pole_L": Vector((0.92, -0.25, 0.25)),
        "elbow_pole_R": Vector((-0.92, -0.25, 0.25)),
        "grip": 0.12,
    }


def bicycle_crunch(u, rig=None):
    # Alternating opposite elbow-to-knee!
    sw = math.sin(u * 2.0 * math.pi)  # +1 = L elbow to R knee, -1 = R elbow to L knee
    twist_yaw = sw * 34.0
    curl = 28.0
    curve = [
        (curl * 0.05, 0.0, twist_yaw * 0.08),
        (curl * 0.15, 0.0, twist_yaw * 0.14),
        (curl * 0.28, 0.0, twist_yaw * 0.26),
        (curl * 0.28, 0.0, twist_yaw * 0.28),
        (curl * 0.24, 0.0, twist_yaw * 0.24),
    ]
    # Left leg bends in when sw < 0; extends straight out when sw > 0
    ext_L = (sw + 1.0) * 0.5   # 0 bent in, 1 extended
    ext_R = 1.0 - ext_L
    foot_L = Vector((0.15, lerp(-0.28, -0.78, ext_L), lerp(0.32, 0.24, ext_L)))
    foot_R = Vector((-0.15, lerp(-0.28, -0.78, ext_R), lerp(0.32, 0.24, ext_R)))

    # Hands behind head, following torso twist
    rad = math.radians(twist_yaw)
    base_y, base_z = 0.37, 0.32
    hand_L = Vector((0.13 * math.cos(rad), base_y - 0.13 * math.sin(rad), base_z + max(0, sw) * 0.06))
    hand_R = Vector((-0.13 * math.cos(rad), base_y + 0.13 * math.sin(rad), base_z + max(0, -sw) * 0.06))

    return {
        "pelvis_pos": (0.0, 0.06, 0.105),
        "pelvis_rot": (-84.0, 0.0, 0.0),
        "spine_curve": curve,
        "head_rot": (16.0, 0.0, twist_yaw * 0.3),
        "foot_L": foot_L,
        "foot_R": foot_R,
        "foot_pitch_L": lerp(20.0, 50.0, ext_L),
        "foot_pitch_R": lerp(20.0, 50.0, ext_R),
        "knee_pole_L": Vector((0.12, -0.2, 1.0)),
        "knee_pole_R": Vector((-0.12, -0.2, 1.0)),
        "hand_L": hand_L,
        "hand_R": hand_R,
        "elbow_pole_L": Vector((0.75, -0.55, 0.35)),
        "elbow_pole_R": Vector((-0.75, -0.55, 0.35)),
        "grip": 0.10,
    }


def leg_raise(u, rig=None):
    # Supine on mat, hands under glutes/sides, straight legs lift smoothly to vertical (~88 deg)
    lift = eval_periodic_series([
        (0.00, 0.0), (0.14, 0.0), (0.45, 1.0), (0.60, 1.0), (0.90, 0.0),
    ], u, mode="smooth")
    ang = math.radians(lerp(8.0, 86.0, lift))
    L_leg = 0.77
    ankle_y = -L_leg * math.cos(ang)
    ankle_z = 0.105 + L_leg * math.sin(ang)

    return {
        "pelvis_pos": (0.0, 0.06, 0.105),
        "pelvis_rot": (-88.0, 0.0, 0.0),
        "spine_rot": (2.0, 0.0, 0.0),
        "head_rot": (6.0, 0.0, 0.0),
        "foot_L": Vector((0.11, ankle_y, max(0.075, ankle_z))),
        "foot_R": Vector((-0.11, ankle_y, max(0.075, ankle_z))),
        "foot_pitch_L": lerp(45.0, 10.0, lift),
        "foot_pitch_R": lerp(45.0, 10.0, lift),
        "knee_pole_L": Vector((0.10, 0.25, 1.0)),
        "knee_pole_R": Vector((-0.10, 0.25, 1.0)),
        "hand_L": Vector((0.26, -0.02, 0.036)),
        "hand_R": Vector((-0.26, -0.02, 0.036)),
        "elbow_pole_L": Vector((0.90, 0.10, 0.25)),
        "elbow_pole_R": Vector((-0.90, 0.10, 0.25)),
        "wrist_dir_L": Vector((0.0, -1.0, 0.0)),
        "wrist_dir_R": Vector((0.0, -1.0, 0.0)),
        "grip": 0.05,
    }


def russian_twist(u, rig=None):
    # Seated V-balance: clear ~45-deg backward lean AND unmistakable ribcage rotation left <-> right!
    twist_t = eval_periodic_series([
        (0.00, 0.0), (0.14, 1.0), (0.28, 1.0), (0.50, 0.0), (0.64, -1.0), (0.78, -1.0), (0.94, 0.0),
    ], u, mode="smooth")
    yaw_deg = twist_t * 48.0  # Real torso/ribcage twist!
    rad = math.radians(yaw_deg)

    # Hands clasped in front of sternum, swinging solidly WITH the rotating ribcage
    hand_center_x = -0.30 * math.sin(rad)
    hand_center_y = -0.26 * math.cos(rad) + 0.14
    hand_center_z = 0.34 - abs(twist_t) * 0.04

    return {
        "pelvis_pos": (0.0, 0.08, 0.125),
        "pelvis_rot": (-38.0, 0.0, 0.0),
        "spine_rot": (-4.0, 0.0, yaw_deg),
        "head_rot": (12.0, 0.0, yaw_deg * 0.45),
        # Knees bent, heels lightly hovered/planted together for clear seated V-sit
        "foot_L": Vector((0.12, -0.46, 0.14)),
        "foot_R": Vector((-0.12, -0.46, 0.14)),
        "foot_pitch_L": -15.0,
        "foot_pitch_R": -15.0,
        "knee_pole_L": Vector((0.16, -0.25, 1.0)),
        "knee_pole_R": Vector((-0.16, -0.25, 1.0)),
        "hand_L": Vector((hand_center_x + 0.04, hand_center_y, hand_center_z)),
        "hand_R": Vector((hand_center_x - 0.04, hand_center_y, hand_center_z)),
        "elbow_pole_L": Vector((0.65, 0.65, -0.35)),
        "elbow_pole_R": Vector((-0.65, 0.65, -0.35)),
        "grip": 0.45,
    }


def mountain_climber(u, rig=None):
    # Strong high plank, hands firmly planted flat on mat, knees drive alternately to chest!
    sw = math.sin(u * 2.0 * math.pi)
    drive_L = max(0.0, sw)
    drive_R = max(0.0, -sw)

    # Planted foot ball rests on floor at y=+0.72; driving knee brings foot forward & slightly lifted
    ball_y_L = lerp(0.80, 0.14, drive_L)
    ball_y_R = lerp(0.80, 0.14, drive_R)
    z_L = lerp(0.0, 0.075, drive_L)
    z_R = lerp(0.0, 0.075, drive_R)

    foot_L = ankle_for_ball_contact(0.115, ball_y_L, heel_lift_deg=lerp(76.0, 52.0, drive_L), floor_z=z_L)
    foot_R = ankle_for_ball_contact(-0.115, ball_y_R, heel_lift_deg=lerp(76.0, 52.0, drive_R), floor_z=z_R)

    return {
        "pelvis_pos": (0.0, 0.02, 0.275 + abs(sw) * 0.015),
        "pelvis_rot": (74.0, 0.0, 0.0),
        "spine_rot": (2.0, 0.0, 0.0),
        "head_rot": (-34.0, 0.0, 0.0),
        "foot_L": foot_L,
        "foot_R": foot_R,
        "foot_pitch_L": lerp(76.0, 52.0, drive_L),
        "foot_pitch_R": lerp(76.0, 52.0, drive_R),
        "knee_pole_L": Vector((0.06, 0.0, 1.0)),
        "knee_pole_R": Vector((-0.06, 0.0, 1.0)),
        "hand_L": Vector((0.24, -0.455, WRIST_FLOOR_Z)),
        "hand_R": Vector((-0.24, -0.455, WRIST_FLOOR_Z)),
        "elbow_pole_L": Vector((0.45, 0.85, 0.25)),
        "elbow_pole_R": Vector((-0.45, 0.85, 0.25)),
        "wrist_dir_L": Vector((0.0, -1.0, 0.0)),
        "wrist_dir_R": Vector((0.0, -1.0, 0.0)),
        "wrist_up_L": Vector((0.0, 0.0, 1.0)),
        "wrist_up_R": Vector((0.0, 0.0, 1.0)),
        "grip": 0.04,
    }


CORE_MOTIONS = {
    "plank": plank,
    "side-plank": side_plank,
    "crunch": crunch,
    "bicycle-crunch": bicycle_crunch,
    "leg-raise": leg_raise,
    "russian-twist": russian_twist,
    "mountain-climber": mountain_climber,
}
