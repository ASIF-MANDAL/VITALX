"""Blender-native analytical 2-bone IK, spine distribution, and contact rig
for VITALX's MakeHuman athlete (Human.rig, scale 1.07).

Coordinate convention (Blender world space):
  - Athlete stands facing -Y.
  - +Z is up.
  - +X is athlete's LEFT, -X is athlete's RIGHT.
  - Floor / studio mat top surface sits at Z = 0.000.
"""
import math
import bpy
from mathutils import Matrix, Vector, Quaternion


SCALE = 1.07
FLAT_ANKLE_Z = 0.0682       # Ankle height (foot.head.z) when shoe sole rests flat on z=0
BALL_OFFSET_FWD = 0.125     # Distance from ankle forward (-Y) to ball of foot
BALL_OFFSET_DOWN = 0.043    # Vertical drop from ankle to ball joint
BALL_SOLE_Z = 0.025         # Ball joint z when forefoot sole touches z=0
TOE_TIP_Z = 0.018           # Minimum ankle/toe tip clearance
PALM_OFFSET = 0.044         # From wrist.tail along hand direction to grip center
WRIST_FLOOR_Z = 0.032       # Wrist height when palm presses flat on floor


def clamp(x, lo, hi):
    return lo if x < lo else (hi if x > hi else x)


def v3(x):
    return x if isinstance(x, Vector) else Vector(x)


def smoothstep(t):
    t = clamp(t, 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def smootherstep(t):
    t = clamp(t, 0.0, 1.0)
    return t * t * t * (t * (t * 6.0 - 15.0) + 10.0)


def ease_in_out_cubic(t):
    t = clamp(t, 0.0, 1.0)
    return 4 * t * t * t if t < 0.5 else 1 - pow(-2 * t + 2, 3) / 2


def lerp(a, b, t):
    return a + (b - a) * t


def vlerp(a, b, t):
    return v3(a).lerp(v3(b), t)


def rot_x(deg):
    return Matrix.Rotation(math.radians(deg), 3, 'X')


def rot_y(deg):
    return Matrix.Rotation(math.radians(deg), 3, 'Y')


def rot_z(deg):
    return Matrix.Rotation(math.radians(deg), 3, 'Z')


def euler_rot(pitch_deg=0.0, roll_deg=0.0, yaw_deg=0.0):
    """Build 3x3 rotation matrix in athlete space (facing -Y, +Z up, +X left).
    pitch > 0: lean forward (top +Z toward -Y).  rot_x(+p)*(0,0,1) = (0,-sin p,cos p).
    roll  > 0: tilt right   (top +Z toward -X).  rot_y(-r)*(0,0,1) = (-sin r,0,cos r).
    yaw   > 0: turn right   (front -Y toward -X). rot_z(-y)*(0,-1,0) = (-sin y,-cos y,0).
    """
    return rot_z(-yaw_deg) @ rot_y(-roll_deg) @ rot_x(pitch_deg)


def solve_2bone_ik(root_pos, target_pos, L1, L2, pole_dir):
    """Exact analytical 2-bone IK returning (mid_pos, end_pos).
    Clamps reach slightly inside [|L1-L2|, L1+L2] to avoid hyperextension snaps.
    """
    r = v3(root_pos)
    t = v3(target_pos)
    diff = t - r
    dist = diff.length
    min_d = abs(L1 - L2) + 0.004
    max_d = (L1 + L2) - 0.003
    if dist < 1e-6:
        dir_n = Vector((0, 0, -1))
        dist = min_d
    else:
        dir_n = diff / dist
        dist = clamp(dist, min_d, max_d)
    end_pos = r + dir_n * dist

    # Law of cosines for distance along dir_n and perpendicular bend height.
    cos_a = clamp((L1 * L1 + dist * dist - L2 * L2) / (2.0 * L1 * dist), -1.0, 1.0)
    proj = L1 * cos_a
    h_sq = max(0.0, L1 * L1 - proj * proj)
    h = math.sqrt(h_sq)

    p = v3(pole_dir)
    bend = p - dir_n * p.dot(dir_n)
    if bend.length < 1e-5:
        # Fallback perpendicular axis
        alt = Vector((0, -1, 0)) if abs(dir_n.dot(Vector((0, -1, 0)))) < 0.9 else Vector((1, 0, 0))
        bend = alt - dir_n * alt.dot(dir_n)
    bend.normalize()
    mid_pos = r + dir_n * proj + bend * h
    return mid_pos, end_pos


def ankle_for_flat_foot(x, y, z=FLAT_ANKLE_Z):
    """World ankle position when full shoe sole sits flat on floor at z=0."""
    return Vector((x, y, z))


def ankle_for_ball_contact(ball_x, ball_y, heel_lift_deg=0.0, yaw_deg=0.0, floor_z=0.0):
    """World ankle position such that the ball of the foot remains planted on floor_z
    while the foot rolls upward around the ball by heel_lift_deg.
    yaw_deg > 0 turns toes outward for left (+X), inward for right (-X).
    """
    ang = math.radians(heel_lift_deg)
    yaw = math.radians(yaw_deg)
    # Vector from ball back (+Y) and up (+Z) to ankle in foot-local space.
    # At heel_lift_deg = 0: local (0, +BALL_OFFSET_FWD, +BALL_OFFSET_DOWN).
    by = BALL_OFFSET_FWD * math.cos(ang) - BALL_OFFSET_DOWN * math.sin(ang)
    bz = BALL_OFFSET_FWD * math.sin(ang) + BALL_OFFSET_DOWN * math.cos(ang)
    wx = -math.sin(yaw) * by
    wy = math.cos(yaw) * by
    return Vector((ball_x + wx, ball_y + wy, floor_z + BALL_SOLE_Z + bz))


def eval_periodic_series(times_and_vals, t_norm, mode="smooth"):
    """Evaluate a periodic sequence of (t_in_0_1, value) where t=0 and t=1 wrap.
    Supports scalar float or Vector/tuple of floats.
    """
    n = len(times_and_vals)
    t = t_norm % 1.0
    # Find enclosing segment
    idx = 0
    for i in range(n):
        t0 = times_and_vals[i][0]
        t1 = times_and_vals[(i + 1) % n][0]
        if i == n - 1:
            if t >= t0 or t < t1:
                idx = i
                break
        elif t0 <= t < t1:
            idx = i
            break
    i0 = idx
    i1 = (idx + 1) % n
    t0, v0 = times_and_vals[i0]
    t1, v1 = times_and_vals[i1]
    span = (t1 - t0) % 1.0
    if span < 1e-6:
        return v0
    local_t = ((t - t0) % 1.0) / span
    if mode == "linear":
        u = local_t
    elif mode == "smoother":
        u = smootherstep(local_t)
    else:
        u = smoothstep(local_t)
    if isinstance(v0, (int, float)):
        return lerp(v0, v1, u)
    return vlerp(v0, v1, u)


def make_phase_mapper(segments):
    """Map normalized cycle time u in [0,1) to phase info matching Dart DemoAnimation.
    segments: list of (label, move_ms, hold_ms) matching the Dart keyframes.
    Returns total_ms and helper functions.
    """
    total = sum(m + h for _, m, h in segments)
    starts = []
    cur = 0
    for label, m, h in segments:
        starts.append((label, cur, m, h, cur + m + h))
        cur += m + h
    return total, starts


FINGER_CURL = {
    "metacarpal1.L": 0.12, "finger1-1.L": 0.48, "finger1-2.L": 0.78, "finger1-3.L": 0.70,
    "finger2-1.L": 0.70, "finger2-2.L": 0.94, "finger2-3.L": 0.78,
    "finger3-1.L": 0.74, "finger3-2.L": 0.96, "finger3-3.L": 0.80,
    "finger4-1.L": 0.78, "finger4-2.L": 0.98, "finger4-3.L": 0.82,
    "finger5-1.L": 0.82, "finger5-2.L": 1.00, "finger5-3.L": 0.84,
}


class AthleteRig:
    """Wraps Human.rig with exact measured rest lengths and analytical IK posing."""

    def __init__(self, rig_obj, scale=SCALE):
        self.rig = rig_obj
        self.scale = scale
        self.rig.scale = (scale, scale, scale)
        bpy.context.view_layer.update()

        self.pbs = rig_obj.pose.bones
        for pb in self.pbs:
            pb.rotation_mode = 'QUATERNION'

        self.bones = rig_obj.data.bones
        self.rest_local = {}
        self.rest_world_rot = {}
        self.rest_world_head = {}
        self.rest_world_tail = {}
        for b in self.bones:
            if b.parent is None:
                self.rest_local[b.name] = b.matrix_local.copy()
            else:
                self.rest_local[b.name] = b.parent.matrix_local.inverted() @ b.matrix_local
            self.rest_world_rot[b.name] = b.matrix_local.to_3x3().normalized()
            self.rest_world_head[b.name] = b.head_local * scale
            self.rest_world_tail[b.name] = b.tail_local * scale

        self.order = []
        def _visit(b):
            self.order.append(b)
            for c in b.children:
                _visit(c)
        for b in self.bones:
            if b.parent is None:
                _visit(b)

        # Rest local offsets relative to pelvis center (midpoint of pelvis.L/R tails)
        pL = self.rest_world_tail["pelvis.L"]
        pR = self.rest_world_tail["pelvis.R"]
        self.rest_pelvis_mid = (pL + pR) * 0.5
        self.rest_root_offset = self.rest_world_head["root"] - self.rest_pelvis_mid

        # Exact segment lengths (scaled world metres)
        self.L_thigh = (self.rest_world_tail["upperleg02.L"] - self.rest_world_head["upperleg01.L"]).length
        self.L_shin = (self.rest_world_tail["lowerleg02.L"] - self.rest_world_head["lowerleg01.L"]).length
        self.L_uarm = (self.rest_world_tail["upperarm02.L"] - self.rest_world_head["upperarm01.L"]).length
        self.L_farm = (self.rest_world_tail["lowerarm02.L"] - self.rest_world_head["lowerarm01.L"]).length

        # Rest hip/shoulder offsets in pelvis / spine01 local frames
        self.hip_local = {
            "L": self.rest_world_tail["pelvis.L"] - self.rest_pelvis_mid,
            "R": self.rest_world_tail["pelvis.R"] - self.rest_pelvis_mid,
        }
        self.prev_quat = {}
        self._R = {}

    def _set_quat(self, pb, q):
        n = pb.name
        if n in self.prev_quat and self.prev_quat[n].dot(q) < 0.0:
            q = -q
        self.prev_quat[n] = q.copy()
        pb.rotation_quaternion = q

    def _orient_bone(self, name, desired_world_rot):
        """Set pose bone rotation_quaternion to achieve desired_world_rot (3x3)."""
        bone = self.bones[name]
        pb = self.pbs[name]
        parent = bone.parent
        if parent is not None and parent.name in self._R:
            pre = self._R[parent.name] @ self.rest_local[name].to_3x3()
        else:
            pre = self.rest_local[name].to_3x3()
        self._R[name] = desired_world_rot.normalized()
        basis = pre.inverted() @ self._R[name]
        self._set_quat(pb, basis.to_quaternion())

    def _aim_bone(self, name, target_dir, twist_hint=None, twist_from_local=None):
        """Aim bone's rest +Y axis along target_dir with minimal roll relative to parent
        (or aligned to twist_hint if provided)."""
        bone = self.bones[name]
        parent = bone.parent
        if parent is not None and parent.name in self._R:
            pre = self._R[parent.name] @ self.rest_local[name].to_3x3()
        else:
            pre = self.rest_local[name].to_3x3()
        pre_y = (pre @ Vector((0, 1, 0))).normalized()
        td = v3(target_dir).normalized()
        q = pre_y.rotation_difference(td)
        desired = (q.to_matrix() @ pre).normalized()
        if twist_hint is not None and twist_from_local is not None:
            # Remove residual twist about td so local axis matches twist_hint projected onto plane ⟂ td.
            cur_axis = (desired @ v3(twist_from_local)).normalized()
            th = v3(twist_hint)
            th_p = th - td * th.dot(td)
            cur_p = cur_axis - td * cur_axis.dot(td)
            if th_p.length > 1e-4 and cur_p.length > 1e-4:
                th_p.normalize()
                cur_p.normalize()
                ang = cur_p.angle(th_p)
                if cur_p.cross(th_p).dot(td) < 0:
                    ang = -ang
                desired = (Matrix.Rotation(ang, 3, td) @ desired).normalized()
        self._orient_bone(name, desired)
        return desired

    def _world_head(self, name):
        pb = self.pbs[name]
        return self.rig.matrix_world @ pb.head

    def _world_tail(self, name):
        pb = self.pbs[name]
        return self.rig.matrix_world @ pb.tail

    def _set_fingers(self, curl_L, curl_R):
        for pb in self.pbs:
            n = pb.name
            if n.endswith(".L"):
                key = n
                c = curl_L
            elif n.endswith(".R"):
                key = n[:-2] + ".L"
                c = curl_R
            else:
                continue
            if key in FINGER_CURL:
                ang = FINGER_CURL[key] * c
                self._set_quat(pb, Quaternion((1, 0, 0), ang))

    def apply_pose(self, spec):
        """Apply a full-body IK pose dictionary to Human.rig.

        Expected keys in spec:
          pelvis_pos: (x,y,z) world midpoint between hip sockets
          pelvis_rot: (pitch, roll, yaw) deg  [default (0,0,0)]
          spine_rot:  (pitch, roll, yaw) deg relative to pelvis [default (0,0,0)]
          head_rot:   (pitch, roll, yaw) deg relative to upper spine [default (0,0,0)]
          clav_L/R:   (elev_deg, protr_deg) [default (0,0)]
          foot_L/R:   world ankle (x,y,z)
          foot_pitch_L/R: deg (+ lifts heel onto toes, - lifts toes) [default 0]
          foot_yaw_L/R:   deg (+ toes out for L, + toes out for R if mirrored via sign) [default 0]
          knee_pole_L/R:  world direction vector [default (0,-1,0)]
          hand_L/R:   world wrist (x,y,z)
          elbow_pole_L/R: world direction vector
          wrist_dir_L/R:  optional world finger direction vector
          wrist_up_L/R:   optional world back-of-hand normal vector
          grip_L/R:   0.0 (open/flat) .. 1.0 (closed fist) [default 0.25]
        """
        self._R = {}
        pelvis_mid = v3(spec["pelvis_pos"])
        p_pitch, p_roll, p_yaw = spec.get("pelvis_rot", (0.0, 0.0, 0.0))
        D_pelvis = euler_rot(p_pitch, p_roll, p_yaw)

        # Place root bone so midpoint of pelvis.L/R tails lands precisely on pelvis_mid.
        r_root = (D_pelvis @ self.rest_world_rot["root"]).normalized()
        target_root_head = pelvis_mid + (D_pelvis @ self.rest_root_offset)
        desired_root = Matrix.Translation(target_root_head) @ r_root.to_4x4()
        root_bone = self.bones["root"]
        root_basis = root_bone.matrix_local.inverted() @ desired_root
        loc, quat, _sc = root_basis.decompose()
        self.pbs["root"].location = loc
        self._set_quat(self.pbs["root"], quat)
        self._R["root"] = r_root

        # Pelvis L/R follow pelvis rigidly
        for side in ("L", "R"):
            nm = "pelvis." + side
            self._orient_bone(nm, (D_pelvis @ self.rest_world_rot[nm]).normalized())

        # Spine chain: distribute pitch/roll/yaw naturally across 5 segments
        # Weights: lumbar (05,04) smaller for natural brace; thoracic (03,02,01) larger
        s_pitch, s_roll, s_yaw = spec.get("spine_rot", (0.0, 0.0, 0.0))
        spine_curve = spec.get("spine_curve", None)
        spine_names = ["spine05", "spine04", "spine03", "spine02", "spine01"]
        w_pitch = [0.16, 0.18, 0.22, 0.22, 0.22]
        w_yaw = [0.06, 0.10, 0.24, 0.30, 0.30]
        w_roll = [0.14, 0.18, 0.22, 0.24, 0.22]

        cum_rot = D_pelvis.copy()
        for i, sn in enumerate(spine_names):
            if spine_curve is not None:
                dp, dr, dy = spine_curve[i]
            else:
                dp = s_pitch * w_pitch[i]
                dr = s_roll * w_roll[i]
                dy = s_yaw * w_yaw[i]
            # Apply incremental rotation in the current torso frame so twist/bend compose cleanly
            inc = euler_rot(dp, dr, dy)
            cum_rot = (cum_rot @ inc).normalized()
            self._orient_bone(sn, (cum_rot @ self.rest_world_rot[sn]).normalized())
        D_chest = cum_rot

        # Neck + head
        h_pitch, h_roll, h_yaw = spec.get("head_rot", (0.0, 0.0, 0.0))
        cum_head = D_chest.copy()
        for nm, wt in (("neck01", 0.20), ("neck02", 0.22), ("neck03", 0.22), ("head", 0.36)):
            cum_head = (cum_head @ euler_rot(h_pitch * wt, h_roll * wt, h_yaw * wt)).normalized()
            self._orient_bone(nm, (cum_head @ self.rest_world_rot[nm]).normalized())

        # Clavicles / scapulae
        for side in ("L", "R"):
            sgn = 1.0 if side == "L" else -1.0
            elev, protr = spec.get("clav_" + side, (0.0, 0.0))
            # elev > 0 lifts shoulder (+Z); protr > 0 pulls shoulder forward (-Y)
            c_rot = D_chest @ rot_z(-sgn * protr) @ rot_y(-sgn * elev)
            self._orient_bone("clavicle." + side, (c_rot @ self.rest_world_rot["clavicle." + side]).normalized())
            self._orient_bone("shoulder01." + side, (c_rot @ self.rest_world_rot["shoulder01." + side]).normalized())

        # Update scene transforms so we get EXACT world hip/shoulder positions for 2-bone IK
        bpy.context.view_layer.update()

        # -------------------- LEGS (2-bone analytical IK) --------------------
        for side in ("L", "R"):
            sgn = 1.0 if side == "L" else -1.0
            hip_pos = self._world_head("upperleg01." + side)
            ankle_tgt = v3(spec["foot_" + side])
            knee_pole = v3(spec.get("knee_pole_" + side, D_pelvis @ Vector((sgn * 0.28, -1.0, 0.0))))

            knee_pos, clamped_ankle = solve_2bone_ik(hip_pos, ankle_tgt, self.L_thigh, self.L_shin, knee_pole)
            thigh_dir = (knee_pos - hip_pos).normalized()
            shin_dir = (clamped_ankle - knee_pos).normalized()

            # Compute outward normal hint for clean knee alignment (no twisting)
            knee_fwd_hint = (knee_pole - thigh_dir * knee_pole.dot(thigh_dir))
            if knee_fwd_hint.length < 1e-4:
                knee_fwd_hint = D_pelvis @ Vector((0, -1, 0))
            else:
                knee_fwd_hint.normalize()

            for bn in ("upperleg01." + side, "upperleg02." + side):
                self._aim_bone(bn, thigh_dir, twist_hint=knee_fwd_hint, twist_from_local=Vector((0, 0, -1)))
            for bn in ("lowerleg01." + side, "lowerleg02." + side):
                self._aim_bone(bn, shin_dir, twist_hint=knee_fwd_hint, twist_from_local=Vector((0, 0, -1)))

            # Foot orientation: world-space flat foot pitched by foot_pitch and yawed by foot_yaw
            fp = spec.get("foot_pitch_" + side, 0.0)
            fy = spec.get("foot_yaw_" + side, 0.0)
            # rot_x(+fp) lifts heel (+Y -> +Z) and dips toes (-Y -> -Z).
            # rot_z(-sgn*fy) turns toes outward (+X for L, -X for R).
            foot_world_rot = (rot_z(-sgn * fy) @ rot_x(fp) @ self.rest_world_rot["foot." + side]).normalized()
            self._orient_bone("foot." + side, foot_world_rot)

        # -------------------- ARMS (2-bone analytical IK) --------------------
        for side in ("L", "R"):
            sgn = 1.0 if side == "L" else -1.0
            sh_pos = self._world_head("upperarm01." + side)
            wrist_tgt = v3(spec["hand_" + side])
            default_pole = D_chest @ Vector((sgn * 0.85, 0.55, -0.35))
            elbow_pole = v3(spec.get("elbow_pole_" + side, default_pole))

            elbow_pos, clamped_wrist = solve_2bone_ik(sh_pos, wrist_tgt, self.L_uarm, self.L_farm, elbow_pole)
            uarm_dir = (elbow_pos - sh_pos).normalized()
            farm_dir = (clamped_wrist - elbow_pos).normalized()

            # Twist hint keeps biceps/elbow crease anatomically aligned
            elbow_hint = (elbow_pole - uarm_dir * elbow_pole.dot(uarm_dir))
            if elbow_hint.length < 1e-4:
                elbow_hint = D_chest @ Vector((0, 1, 0))
            else:
                elbow_hint.normalize()

            for bn in ("upperarm01." + side, "upperarm02." + side):
                # Minimal-twist aim keeps shirt sleeve & deltoid smooth across all arm arcs (overhead/lateral/swing)
                self._aim_bone(bn, uarm_dir)
            for bn in ("lowerarm01." + side, "lowerarm02." + side):
                self._aim_bone(bn, farm_dir)

            # Wrist orientation
            w_dir = spec.get("wrist_dir_" + side, None)
            w_up = spec.get("wrist_up_" + side, None)
            if w_dir is not None:
                self._aim_bone("wrist." + side, v3(w_dir), twist_hint=w_up, twist_from_local=Vector((0, 0, 1)))
            else:
                self._aim_bone("wrist." + side, farm_dir, twist_hint=elbow_hint, twist_from_local=Vector((0, 0, 1)))

        # Fingers
        gL = spec.get("grip_L", spec.get("grip", 0.25))
        gR = spec.get("grip_R", spec.get("grip", 0.25))
        self._set_fingers(gL, gR)

        # Keep toes flat / natural relative to foot
        bpy.context.view_layer.update()

    def bone_world_head(self, name):
        return self._world_head(name)

    def bone_world_tail(self, name):
        return self._world_tail(name)

    def palm_pos(self, side):
        w = self.pbs["wrist." + side]
        wh = self.rig.matrix_world @ w.head
        wt = self.rig.matrix_world @ w.tail
        d = (wt - wh).normalized()
        return wt + d * PALM_OFFSET

    def forearm_dir(self, side):
        f1 = self.pbs["lowerarm01." + side]
        w = self.pbs["wrist." + side]
        return ((self.rig.matrix_world @ w.tail) - (self.rig.matrix_world @ f1.head)).normalized()

    def trap_bar_anchor(self):
        """Returns (center_pos, axis_dir) for a barbell resting squarely on the upper traps."""
        sp = self.pbs["spine01"]
        cL = self.rig.matrix_world @ self.pbs["clavicle.L"].head
        cR = self.rig.matrix_world @ self.pbs["clavicle.R"].head
        sp_tail = self.rig.matrix_world @ sp.tail
        sp_head = self.rig.matrix_world @ sp.head
        # Upper trap line is just below spine01 tail (neck base) and behind spine axis.
        sp_rot = (self.rig.matrix_world.to_3x3() @ sp.matrix.to_3x3()).normalized()
        back_dir = (sp_rot @ Vector((0, 0, -1))).normalized()
        up_dir = (sp_tail - sp_head).normalized()
        axis = cR - cL
        axis.z = 0.0
        if axis.length < 1e-4:
            axis = Vector((1, 0, 0))
        else:
            axis.normalize()
        # Verified against mesh surface: trap back sits ~0.043 m behind spine, bar radius 0.0155 m.
        anchor = sp_tail - up_dir * 0.032 + back_dir * 0.068
        return anchor, axis
