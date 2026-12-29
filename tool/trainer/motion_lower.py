"""Lower-body exercise motions (8 demos) for VITALX IK trainer rig.

Each function returns a pose spec dict for AthleteRig.apply_pose(spec) at
normalized cycle time u in [0, 1), keeping exact sync with Dart keyframe phases.
"""
import math
from mathutils import Vector
from ik_rig import (
    FLAT_ANKLE_Z, ankle_for_flat_foot, ankle_for_ball_contact,
    eval_periodic_series, smoothstep, smootherstep, lerp, vlerp,
)


def _squat_hands_on_bar(rig, spec, grip_half_w=0.33):
    """After applying body pose once, solve exact hand targets glued to the upper-back bar."""
    anchor, axis = rig.trap_bar_anchor()
    hand_L = anchor + axis * grip_half_w
    hand_R = anchor - axis * grip_half_w
    spec["hand_L"] = hand_L
    spec["hand_R"] = hand_R
    # Elbows tucked moderately back & down under the bar
    spec["elbow_pole_L"] = Vector((0.62, 0.72, -0.32))
    spec["elbow_pole_R"] = Vector((-0.62, 0.72, -0.32))
    spec["wrist_dir_L"] = Vector((0.0, -0.55, 0.84)).normalized()
    spec["wrist_dir_R"] = Vector((0.0, -0.55, 0.84)).normalized()
    spec["grip"] = 0.96
    return spec


def barbell_back_squat(u, rig=None):
    # Dart cycleMs = 4200:
    # 0.00-0.143 hold top (600ms)
    # 0.143-0.345 lowering half (850ms)
    # 0.345-0.524 bottom (750ms)
    # 0.524-0.655 hold bottom (550ms)
    # 0.655-0.810 driving up half (650ms)
    # 0.810-0.976 stand tall (700ms)
    # 0.976-1.000 hold top (100ms)
    depth = eval_periodic_series([
        (0.00, 0.0), (0.14, 0.0), (0.35, 0.52), (0.52, 1.0),
        (0.65, 1.0), (0.81, 0.48), (0.97, 0.0),
    ], u, mode="smooth")
    breath = math.sin(u * 2.0 * math.pi * 2.0) * 0.004 * (1.0 - depth * 0.5)

    # Sit hips back and slightly down (hip crease clearly below knee height)
    pel_z = lerp(0.812, 0.430, depth) + breath
    pel_y = lerp(-0.02, 0.175, depth)
    # Athletic forward lean ~34 deg total at bottom (neutral spine, proud chest)
    p_pitch = lerp(4.0, 26.0, depth)
    s_pitch = lerp(2.0, 8.0, depth)
    h_pitch = lerp(-4.0, -24.0, depth)

    spec = {
        "pelvis_pos": (0.0, pel_y, pel_z),
        "pelvis_rot": (p_pitch, 0.0, 0.0),
        "spine_rot": (s_pitch, 0.0, 0.0),
        "head_rot": (h_pitch, 0.0, 0.0),
        "clav_L": (4.0, -14.0),  # Slight scapula retraction creates solid trap shelf
        "clav_R": (4.0, -14.0),
        "foot_L": ankle_for_flat_foot(0.215, -0.02),
        "foot_R": ankle_for_flat_foot(-0.215, -0.02),
        "foot_yaw_L": 22.0,
        "foot_yaw_R": 22.0,
        "knee_pole_L": Vector((0.52, -1.0, 0.08)),
        "knee_pole_R": Vector((-0.52, -1.0, 0.08)),
        # Initial hand targets (refined on second pass if rig supplied)
        "hand_L": Vector((0.36, pel_y + 0.12, pel_z + 0.48)),
        "hand_R": Vector((-0.36, pel_y + 0.12, pel_z + 0.48)),
        "elbow_pole_L": Vector((0.62, 0.72, -0.32)),
        "elbow_pole_R": Vector((-0.62, 0.72, -0.32)),
        "grip": 0.96,
    }
    if rig is not None:
        rig.apply_pose(spec)
        _squat_hands_on_bar(rig, spec, grip_half_w=0.36)
    return spec


def bodyweight_squat(u, rig=None):
    # cycleMs = 2950: top hold -> down -> bottom hold -> up -> top hold
    depth = eval_periodic_series([
        (0.00, 0.0), (0.16, 0.0), (0.44, 1.0), (0.60, 1.0), (0.88, 0.0),
    ], u, mode="smooth")
    breath = math.sin(u * 2.0 * math.pi) * 0.004
    pel_z = lerp(0.812, 0.420, depth) + breath
    pel_y = lerp(-0.02, 0.185, depth)
    p_pitch = lerp(3.0, 24.0, depth)
    s_pitch = lerp(2.0, 7.0, depth)
    h_pitch = lerp(-3.0, -22.0, depth)

    # Counterbalance arms sweep forward to chest height as hips drop
    arm_y = lerp(-0.14, -0.52, depth)
    arm_z = lerp(0.92, pel_z + 0.44, depth)
    arm_x = lerp(0.24, 0.18, depth)

    return {
        "pelvis_pos": (0.0, pel_y, pel_z),
        "pelvis_rot": (p_pitch, 0.0, 0.0),
        "spine_rot": (s_pitch, 0.0, 0.0),
        "head_rot": (h_pitch, 0.0, 0.0),
        "clav_L": (lerp(0, 4, depth), lerp(0, 10, depth)),
        "clav_R": (lerp(0, 4, depth), lerp(0, 10, depth)),
        "foot_L": ankle_for_flat_foot(0.205, -0.02),
        "foot_R": ankle_for_flat_foot(-0.205, -0.02),
        "foot_yaw_L": 20.0,
        "foot_yaw_R": 20.0,
        "knee_pole_L": Vector((0.50, -1.0, 0.06)),
        "knee_pole_R": Vector((-0.50, -1.0, 0.06)),
        "hand_L": Vector((arm_x, arm_y, arm_z)),
        "hand_R": Vector((-arm_x, arm_y, arm_z)),
        "elbow_pole_L": Vector((0.55, 0.35, -0.75)),
        "elbow_pole_R": Vector((-0.55, 0.35, -0.75)),
        "grip": 0.18,
    }


def jump_squat(u, rig=None):
    # cycleMs = 2440: load squat -> explosive jump -> soft landing -> stand tall
    pel_z = eval_periodic_series([
        (0.00, 0.845), (0.12, 0.835), (0.34, 0.460), (0.43, 0.460),
        (0.58, 1.070), (0.67, 1.040), (0.80, 0.520), (0.96, 0.845),
    ], u, mode="smooth")
    air_phase = eval_periodic_series([
        (0.00, 0.0), (0.44, 0.0), (0.58, 1.0), (0.67, 0.90), (0.76, 0.0),
    ], u, mode="smooth")
    depth = eval_periodic_series([
        (0.00, 0.0), (0.12, 0.05), (0.34, 1.0), (0.43, 1.0),
        (0.56, 0.0), (0.69, 0.0), (0.80, 0.82), (0.96, 0.0),
    ], u, mode="smooth")
    heel_lift = eval_periodic_series([
        (0.00, 0.0), (0.42, 0.0), (0.50, 32.0), (0.60, 42.0), (0.72, 22.0), (0.80, 0.0),
    ], u, mode="smooth")

    pel_y = lerp(-0.02, 0.14, depth)
    p_pitch = lerp(2.0, 26.0, depth)
    s_pitch = lerp(2.0, 6.0, depth)

    air_lift = max(0.0, pel_z - 0.86)
    if air_phase > 0.05:
        foot_L = ankle_for_ball_contact(0.20, -0.145, heel_lift_deg=heel_lift, yaw_deg=15.0, floor_z=air_lift * 1.15)
        foot_R = ankle_for_ball_contact(-0.20, -0.145, heel_lift_deg=heel_lift, yaw_deg=-15.0, floor_z=air_lift * 1.15)
    else:
        foot_L = ankle_for_flat_foot(0.20, -0.02)
        foot_R = ankle_for_flat_foot(-0.20, -0.02)

    # Arms swing back in the load squat, drive UP violently into the jump
    arm_y = eval_periodic_series([
        (0.00, -0.10), (0.34, 0.24), (0.43, 0.22), (0.58, -0.18), (0.67, -0.15), (0.80, 0.18), (0.96, -0.10),
    ], u, mode="smooth")
    arm_z = eval_periodic_series([
        (0.00, 0.90), (0.34, 0.62), (0.43, 0.64), (0.58, 1.56), (0.67, 1.52), (0.80, 0.72), (0.96, 0.90),
    ], u, mode="smooth")
    arm_x = eval_periodic_series([
        (0.00, 0.23), (0.34, 0.26), (0.58, 0.26), (0.80, 0.25), (0.96, 0.23),
    ], u, mode="smooth")

    return {
        "pelvis_pos": (0.0, pel_y, pel_z),
        "pelvis_rot": (p_pitch, 0.0, 0.0),
        "spine_rot": (s_pitch, 0.0, 0.0),
        "head_rot": (-p_pitch * 0.65, 0.0, 0.0),
        "foot_L": foot_L,
        "foot_R": foot_R,
        "foot_pitch_L": heel_lift,
        "foot_pitch_R": heel_lift,
        "foot_yaw_L": 15.0,
        "foot_yaw_R": 15.0,
        "knee_pole_L": Vector((0.46, -1.0, 0.08)),
        "knee_pole_R": Vector((-0.46, -1.0, 0.08)),
        "hand_L": Vector((arm_x, arm_y, arm_z)),
        "hand_R": Vector((-arm_x, arm_y, arm_z)),
        "elbow_pole_L": Vector((0.55, 0.55, -0.45)),
        "elbow_pole_R": Vector((-0.55, 0.55, -0.45)),
        "grip": 0.20,
    }


def _lunge_pose(u, reverse=False):
    # Alternates Left then Right cleanly over full cycle
    # 0.00-0.08 stand -> 0.08-0.25 step & lower L -> 0.25-0.36 hold L -> 0.36-0.50 return
    # 0.50-0.58 stand -> 0.58-0.75 step & lower R -> 0.75-0.86 hold R -> 0.86-1.00 return
    if u < 0.50:
        side = "L"
        phase = eval_periodic_series([
            (0.00, 0.0), (0.08, 0.0), (0.24, 1.0), (0.35, 1.0), (0.49, 0.0), (0.50, 0.0),
        ], u * 2.0 % 1.0 if False else (u * 2.0), mode="smooth")
    else:
        side = "R"
        phase = eval_periodic_series([
            (0.00, 0.0), (0.08, 0.0), (0.24, 1.0), (0.35, 1.0), (0.49, 0.0), (0.50, 0.0),
        ], (u - 0.50) * 2.0, mode="smooth")

    # Simpler direct phase per half cycle
    lu = (u % 0.50) / 0.50
    depth = eval_periodic_series([
        (0.00, 0.0), (0.14, 0.0), (0.42, 1.0), (0.62, 1.0), (0.90, 0.0), (1.00, 0.0),
    ], lu, mode="smooth")
    step_t = eval_periodic_series([
        (0.00, 0.0), (0.10, 0.0), (0.32, 1.0), (0.68, 1.0), (0.88, 0.0), (1.00, 0.0),
    ], lu, mode="smooth")

    pel_z = lerp(0.812, 0.520, depth)
    if not reverse:
        # Forward lunge: front foot steps forward (-Y)
        pel_y = lerp(-0.02, -0.24, step_t)
        lead_y = lerp(-0.02, -0.58, step_t)
        trail_ball_y = lerp(-0.145, 0.22, step_t)
    else:
        # Reverse lunge: rear foot steps back (+Y)
        pel_y = lerp(-0.02, 0.16, step_t)
        lead_y = -0.02
        trail_ball_y = lerp(-0.145, 0.44, step_t)

    heel_lift = lerp(0.0, 56.0, depth * step_t)
    # Foot arc when stepping (subtle clearance so shoe never scrapes mat!)
    step_arc = math.sin(clamp((lu - 0.10) / 0.22, 0.0, 1.0) * math.pi) * 0.045 if (0.10 < lu < 0.32) else 0.0
    if 0.68 < lu < 0.88:
        step_arc = math.sin(((lu - 0.68) / 0.20) * math.pi) * 0.040

    if side == "L":
        foot_L = ankle_for_flat_foot(0.145, lead_y, FLAT_ANKLE_Z + (step_arc if not reverse else 0.0))
        foot_R = ankle_for_ball_contact(-0.145, trail_ball_y, heel_lift_deg=heel_lift, yaw_deg=0.0,
                                        floor_z=(step_arc if reverse else 0.0))
        fp_L, fp_R = 0.0, heel_lift
    else:
        foot_R = ankle_for_flat_foot(-0.145, lead_y, FLAT_ANKLE_Z + (step_arc if not reverse else 0.0))
        foot_L = ankle_for_ball_contact(0.145, trail_ball_y, heel_lift_deg=heel_lift, yaw_deg=0.0,
                                        floor_z=(step_arc if reverse else 0.0))
        fp_L, fp_R = heel_lift, 0.0

    p_pitch = lerp(2.0, 8.0, depth)
    s_pitch = lerp(2.0, 4.0, depth)
    # Dumbbells hang straight vertically at sides just clear of hips/thighs
    hand_z = pel_z + 0.02
    hand_y = pel_y - 0.04
    return {
        "pelvis_pos": (0.0, pel_y, pel_z),
        "pelvis_rot": (p_pitch, 0.0, 0.0),
        "spine_rot": (s_pitch, 0.0, 0.0),
        "head_rot": (-6.0 * depth, 0.0, 0.0),
        "foot_L": foot_L,
        "foot_R": foot_R,
        "foot_pitch_L": fp_L,
        "foot_pitch_R": fp_R,
        "foot_yaw_L": 4.0,
        "foot_yaw_R": 4.0,
        "knee_pole_L": Vector((0.20, -1.0, 0.0)),
        "knee_pole_R": Vector((-0.20, -1.0, 0.0)),
        "hand_L": Vector((0.275, hand_y, hand_z)),
        "hand_R": Vector((-0.275, hand_y, hand_z)),
        "elbow_pole_L": Vector((0.75, 0.55, -0.30)),
        "elbow_pole_R": Vector((-0.75, 0.55, -0.30)),
        "grip": 0.96,
    }


def clamp(x, lo, hi):
    return lo if x < lo else (hi if x > hi else x)


def dumbbell_lunge(u, rig=None):
    return _lunge_pose(u, reverse=False)


def reverse_lunge(u, rig=None):
    return _lunge_pose(u, reverse=True)


def bulgarian_split_squat(u, rig=None):
    # cycleMs = 3100: default cam = side; props = bench, dumbbells
    # Front (right) foot firmly planted forward on floor; rear (left) foot instep rests on bench top (z~0.38m)
    depth = eval_periodic_series([
        (0.00, 0.0), (0.16, 0.0), (0.45, 1.0), (0.62, 1.0), (0.90, 0.0),
    ], u, mode="smooth")
    pel_z = lerp(0.810, 0.505, depth)
    pel_y = lerp(-0.04, 0.06, depth)
    p_pitch = lerp(8.0, 18.0, depth)
    s_pitch = lerp(3.0, 6.0, depth)

    # Rear foot (L) rests elevated on bench behind athlete (y = +0.52, toes pointing back/down)
    foot_L = Vector((0.15, 0.56, 0.44))
    # Front foot (R) flat on floor forward
    foot_R = ankle_for_flat_foot(-0.15, -0.28)

    # Dumbbells hang vertically at sides
    hand_z = pel_z + 0.03
    return {
        "pelvis_pos": (0.0, pel_y, pel_z),
        "pelvis_rot": (p_pitch, 0.0, 0.0),
        "spine_rot": (s_pitch, 0.0, 0.0),
        "head_rot": (-(p_pitch + s_pitch) * 0.65, 0.0, 0.0),
        "foot_L": foot_L,
        "foot_R": foot_R,
        "foot_pitch_L": 72.0,
        "foot_pitch_R": 0.0,
        "foot_yaw_L": 0.0,
        "foot_yaw_R": 6.0,
        "knee_pole_L": Vector((0.14, -1.0, -0.25)),
        "knee_pole_R": Vector((-0.20, -1.0, 0.05)),
        "hand_L": Vector((0.28, pel_y - 0.08, hand_z)),
        "hand_R": Vector((-0.28, pel_y - 0.08, hand_z)),
        "elbow_pole_L": Vector((0.75, 0.50, -0.25)),
        "elbow_pole_R": Vector((-0.75, 0.50, -0.25)),
        "grip": 0.96,
    }


def glute_bridge(u, rig=None):
    # cycleMs = 3150: supine on mat, feet flat, knees bent ~90 deg, drive hips to straight shoulder-knee line
    lift = eval_periodic_series([
        (0.00, 0.0), (0.18, 0.0), (0.44, 1.0), (0.64, 1.0), (0.90, 0.0),
    ], u, mode="smooth")
    pel_z = lerp(0.115, 0.345, lift)
    pel_y = lerp(0.05, 0.02, lift)
    # Supine: pelvis tilted back ~ -88 deg at bottom, straighter line to shoulders at top
    # Head lies toward +Y, feet toward -Y!
    p_pitch = lerp(-86.0, -112.0, lift)
    s_pitch = lerp(4.0, 22.0, lift)  # upper back stays anchored on mat

    return {
        "pelvis_pos": (0.0, pel_y, pel_z),
        "pelvis_rot": (p_pitch, 0.0, 0.0),
        "spine_rot": (s_pitch, 0.0, 0.0),
        "head_rot": (8.0 * (1.0 - lift * 0.4), 0.0, 0.0),
        "foot_L": ankle_for_flat_foot(0.165, -0.42),
        "foot_R": ankle_for_flat_foot(-0.165, -0.42),
        "foot_yaw_L": 10.0,
        "foot_yaw_R": 10.0,
        "knee_pole_L": Vector((0.18, -0.2, 1.0)),
        "knee_pole_R": Vector((-0.18, -0.2, 1.0)),
        # Arms flat along sides, palms pressing mat
        "hand_L": Vector((0.28, -0.05, 0.036)),
        "hand_R": Vector((-0.28, -0.05, 0.036)),
        "elbow_pole_L": Vector((0.90, 0.10, 0.25)),
        "elbow_pole_R": Vector((-0.90, 0.10, 0.25)),
        "wrist_dir_L": Vector((0.0, -1.0, 0.0)),
        "wrist_dir_R": Vector((0.0, -1.0, 0.0)),
        "wrist_up_L": Vector((0.0, 0.0, 1.0)),
        "wrist_up_R": Vector((0.0, 0.0, 1.0)),
        "grip": 0.05,
    }


def calf_raise(u, rig=None):
    # cycleMs = 2830: smooth rise high onto balls of feet, hold peak squeeze, lower cleanly
    lift = eval_periodic_series([
        (0.00, 0.0), (0.18, 0.0), (0.44, 1.0), (0.64, 1.0), (0.90, 0.0),
    ], u, mode="smooth")
    heel_deg = lerp(0.0, 46.0, lift)
    foot_L = ankle_for_ball_contact(0.145, -0.148, heel_lift_deg=heel_deg, yaw_deg=0.0)
    foot_R = ankle_for_ball_contact(-0.145, -0.148, heel_lift_deg=heel_deg, yaw_deg=0.0)
    # Pelvis rises vertically with the ankles (straight strong legs, micro-softness at knee)
    pel_z = 0.812 + (foot_L.z - FLAT_ANKLE_Z)
    pel_y = lerp(-0.02, -0.045, lift)

    return {
        "pelvis_pos": (0.0, pel_y, pel_z),
        "pelvis_rot": (2.0, 0.0, 0.0),
        "spine_rot": (2.0, 0.0, 0.0),
        "head_rot": (-3.0, 0.0, 0.0),
        "foot_L": foot_L,
        "foot_R": foot_R,
        "foot_pitch_L": heel_deg,
        "foot_pitch_R": heel_deg,
        "knee_pole_L": Vector((0.12, -1.0, 0.0)),
        "knee_pole_R": Vector((-0.12, -1.0, 0.0)),
        "hand_L": Vector((0.25, pel_y - 0.05, pel_z + 0.01)),
        "hand_R": Vector((-0.25, pel_y - 0.05, pel_z + 0.01)),
        "elbow_pole_L": Vector((0.80, 0.55, -0.25)),
        "elbow_pole_R": Vector((-0.80, 0.55, -0.25)),
        "grip": 0.22,
    }


LOWER_MOTIONS = {
    "barbell-back-squat": barbell_back_squat,
    "bodyweight-squat": bodyweight_squat,
    "jump-squat": jump_squat,
    "dumbbell-lunge": dumbbell_lunge,
    "reverse-lunge": reverse_lunge,
    "bulgarian-split-squat": bulgarian_split_squat,
    "glute-bridge": glute_bridge,
    "calf-raise": calf_raise,
}
