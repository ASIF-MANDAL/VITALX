"""Renders 2D VITALX trainer sprite frames using the Blender-native IK rig.

Uses analytical 2-bone IK with explicit pole vectors, multi-segment spine
distribution, plant-locked foot/palm contacts, periodic smooth splines,
exact prop anchors, numerical contact auditing, balanced studio lighting,
and tight prop-aware orthographic framing.

Usage:
  blender -b tool/trainer/trainer_base.blend --python tool/trainer/render_trainer.py -- \
      --demo <id> --cam threeQuarter --out <frames dir> [--only 1,7,13,...] [--audit]
"""
import bpy
import bmesh
import json
import math
import os
import sys
import numpy as np
from mathutils import Matrix, Vector

ROOT = r"C:\Flutter_Projects\vitalx"
TRAINER_DIR = os.path.join(ROOT, "tool", "trainer")
CACHE = os.path.join(TRAINER_DIR, "cache")
if TRAINER_DIR not in sys.path:
    sys.path.insert(0, TRAINER_DIR)

from ik_rig import AthleteRig, SCALE
from motions import ALL_MOTIONS

RES_X, RES_Y = 400, 500
GRID_COLS, GRID_ROWS = 8, 6
FRAME_COUNT = 48

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []

def arg(name, default=None):
    if name in argv:
        return argv[argv.index(name) + 1]
    return default

DEMO_ID = arg("--demo", "bodyweight-squat")
CAM = arg("--cam", "threeQuarter")
OUT_DIR = arg("--out", os.path.join(r"C:\Users\Asif Mandal\AppData\Local\Temp\opencode\blender\frames", DEMO_ID, CAM))
PREVIEW_ONLY = "--preview-only" in argv
ONLY_FRAMES = arg("--only", None)
NO_RENDER = "--no-render" in argv
NO_PROPS = "--no-props" in argv
NO_FLOOR = "--no-floor" in argv
AUDIT_ONLY = "--audit" in argv
CAM_ELEV_DEG = float(arg("--elev", "10.5"))

if DEMO_ID not in ALL_MOTIONS:
    raise ValueError(f"Unknown demo id '{DEMO_ID}'. Available: {sorted(ALL_MOTIONS.keys())}")

# Load metadata (cycleMs, props, defaultCamera) from manifest/cache JSON
with open(os.path.join(CACHE, DEMO_ID + ".json"), "r", encoding="utf-8") as fh:
    DEMO_META = json.load(fh)

CYCLE_MS = DEMO_META["cycleMs"]
DEMO_PROPS = set() if NO_PROPS else set(DEMO_META.get("props", []))
MOTION_FN = ALL_MOTIONS[DEMO_ID]
os.makedirs(OUT_DIR, exist_ok=True)

rig_obj = bpy.data.objects["Human.rig"]
athlete = AthleteRig(rig_obj, scale=SCALE)
pbs = athlete.pbs

DEFORM_MESHES = [o for o in bpy.data.objects if o.type == 'MESH' and o.name in (
    "Human", "Human.shoes01", "Human.female_sportsuit01", "Human.ponytail01")]


def mesh_min_z(obj_names=None):
    deps = bpy.context.evaluated_depsgraph_get()
    minz = 1e9
    for obj in DEFORM_MESHES:
        if obj_names and obj.name not in obj_names:
            continue
        ev = obj.evaluated_get(deps)
        me = ev.to_mesh()
        n = len(me.vertices)
        if n == 0:
            ev.to_mesh_clear()
            continue
        co = np.empty(n * 3, dtype=np.float32)
        me.vertices.foreach_get("co", co)
        co = co.reshape((n, 3))
        mat = np.array(ev.matrix_world)
        world = co @ mat[:3, :3].T + mat[:3, 3]
        minz = min(minz, float(world[:, 2].min()))
        ev.to_mesh_clear()
    return minz


# ------------------------- Prop materials & builders -------------------------

scene = bpy.context.scene
prop_col = bpy.data.collections.new("TrainerProps")
scene.collection.children.link(prop_col)


def make_mat(name, color, metallic=0.0, roughness=0.45, emission=None, emission_strength=0.0, specular=0.5):
    mat = bpy.data.materials.get(name)
    if mat is None:
        mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = specular
    if emission is not None and "Emission Color" in bsdf.inputs:
        bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
        bsdf.inputs["Emission Strength"].default_value = emission_strength
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


MAT_RUBBER = make_mat("PropRubber", (0.042, 0.047, 0.058), metallic=0.05, roughness=0.60)
MAT_STEEL = make_mat("PropSteel", (0.64, 0.68, 0.74), metallic=0.92, roughness=0.26)
MAT_DARK_STEEL = make_mat("PropDarkSteel", (0.10, 0.115, 0.14), metallic=0.72, roughness=0.38)
MAT_LIME = make_mat("PropLime", (0.66, 0.98, 0.18), metallic=0.1, roughness=0.34,
                    emission=(0.66, 0.98, 0.18), emission_strength=0.40)
MAT_PAD_BASE = make_mat("PropPadBase", (0.0040, 0.0044, 0.0056), metallic=0.0, roughness=0.96, specular=0.0)
MAT_PAD_TOP = make_mat("PropPadTop", (0.0095, 0.0108, 0.0140), metallic=0.0, roughness=0.95, specular=0.0)
MAT_PAD_LIME = make_mat("PropPadLime", (0.60, 0.94, 0.18), metallic=0.0, roughness=0.55,
                        emission=(0.60, 0.94, 0.18), emission_strength=0.82, specular=0.0)
MAT_BENCH_PAD = make_mat("PropBenchPad", (0.012, 0.0135, 0.017), metallic=0.0, roughness=0.88, specular=0.12)


def new_mesh_obj(name, bm, mat, parent=None, smooth=True):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    if smooth:
        for p in me.polygons:
            p.use_smooth = True
    ob = bpy.data.objects.new(name, me)
    ob.data.materials.append(mat)
    prop_col.objects.link(ob)
    if parent is not None:
        ob.parent = parent
    return ob


def add_cyl_part(parent, name, radius, depth, mat, loc=(0, 0, 0), rot=(0, math.pi / 2, 0), segs=24, smooth=True):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=radius, radius2=radius, depth=depth)
    ob = new_mesh_obj(name, bm, mat, parent=parent, smooth=smooth)
    ob.location = loc
    ob.rotation_euler = rot
    return ob


def add_box_part(parent, name, sx, sy, sz, mat, loc=(0, 0, 0), bevel=0.006):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(sx, sy, sz), verts=bm.verts)
    if bevel > 0:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=2, affect='EDGES', clamp_overlap=True)
    ob = new_mesh_obj(name, bm, mat, parent=parent, smooth=False)
    ob.location = loc
    return ob


def build_dumbbell(name, scale=1.0):
    root = bpy.data.objects.new(name, None)
    prop_col.objects.link(root)
    add_cyl_part(root, name + "_handle", 0.017 * scale, 0.14 * scale, MAT_STEEL, segs=20)
    for s in (-1, 1):
        add_cyl_part(root, f"{name}_head_{s}", 0.062 * scale, 0.072 * scale, MAT_RUBBER,
                     loc=(s * 0.104 * scale, 0, 0), segs=6, smooth=False)
        add_cyl_part(root, f"{name}_ring_{s}", 0.036 * scale, 0.008 * scale, MAT_LIME,
                     loc=(s * 0.065 * scale, 0, 0), segs=24)
        add_cyl_part(root, f"{name}_cap_{s}", 0.044 * scale, 0.008 * scale, MAT_DARK_STEEL,
                     loc=(s * 0.142 * scale, 0, 0), segs=6, smooth=False)
    return root


def build_barbell(name, plate_radius=0.205):
    root = bpy.data.objects.new(name, None)
    prop_col.objects.link(root)
    add_cyl_part(root, name + "_shaft", 0.0155, 1.40, MAT_STEEL, segs=24)
    for s in (-1, 1):
        add_cyl_part(root, f"{name}_collar_in_{s}", 0.034, 0.022, MAT_DARK_STEEL, loc=(s * 0.61, 0, 0), segs=24)
        add_cyl_part(root, f"{name}_sleeve_{s}", 0.025, 0.30, MAT_STEEL, loc=(s * 0.77, 0, 0), segs=24)
        add_cyl_part(root, f"{name}_plate1_{s}", plate_radius, 0.052, MAT_RUBBER, loc=(s * 0.665, 0, 0), segs=32)
        add_cyl_part(root, f"{name}_lime1_{s}", plate_radius * 0.56, 0.055, MAT_LIME, loc=(s * 0.665, 0, 0), segs=32)
        add_cyl_part(root, f"{name}_hub1_{s}", plate_radius * 0.48, 0.057, MAT_DARK_STEEL, loc=(s * 0.665, 0, 0), segs=32)
        add_cyl_part(root, f"{name}_plate2_{s}", plate_radius * 0.78, 0.038, MAT_RUBBER, loc=(s * 0.725, 0, 0), segs=32)
        add_cyl_part(root, f"{name}_lock_{s}", 0.036, 0.026, MAT_LIME, loc=(s * 0.775, 0, 0), segs=24)
    return root


def build_kettlebell(name):
    root = bpy.data.objects.new(name, None)
    prop_col.objects.link(root)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=28, v_segments=18, radius=0.102)
    for v in bm.verts:
        if v.co.z < -0.072:
            v.co.z = -0.072
    bell = new_mesh_obj(name + "_bell", bm, MAT_RUBBER, parent=root)
    bell.location = (0, 0, -0.172)
    add_cyl_part(root, name + "_band", 0.105, 0.018, MAT_LIME, loc=(0, 0, -0.172), rot=(0, 0, 0), segs=28)
    bm_h = bmesh.new()
    segs_ring, segs_arc = 14, 22
    r_major, r_minor = 0.068, 0.0165
    grid = []
    for i in range(segs_arc + 1):
        ang = math.radians(-20.0 + 220.0 * (i / segs_arc))
        cx = r_major * math.cos(ang)
        cz = r_major * math.sin(ang) - 0.068
        ring = []
        for j in range(segs_ring):
            phi = 2.0 * math.pi * (j / segs_ring)
            nx = math.cos(ang) * math.cos(phi)
            ny = math.sin(phi)
            nz = math.sin(ang) * math.cos(phi)
            ring.append(bm_h.verts.new((cx + r_minor * nx, r_minor * ny, cz + r_minor * nz)))
        grid.append(ring)
    for i in range(segs_arc):
        for j in range(segs_ring):
            jn = (j + 1) % segs_ring
            bm_h.faces.new((grid[i][j], grid[i + 1][j], grid[i + 1][jn], grid[i][jn]))
    bmesh.ops.recalc_face_normals(bm_h, faces=bm_h.faces)
    new_mesh_obj(name + "_handle", bm_h, MAT_DARK_STEEL, parent=root)
    return root


def build_bench(name, width=0.30, length=0.92, height=0.38):
    root = bpy.data.objects.new(name, None)
    prop_col.objects.link(root)
    add_box_part(root, name + "_pad", width, length, 0.062, MAT_BENCH_PAD, loc=(0, 0, height - 0.031), bevel=0.014)
    add_box_part(root, name + "_stripe", width + 0.004, length * 0.88, 0.008, MAT_LIME, loc=(0, 0, height - 0.056), bevel=0.002)
    add_box_part(root, name + "_spine", 0.065, length * 0.78, 0.055, MAT_DARK_STEEL, loc=(0, 0, height - 0.09), bevel=0.006)
    for sy in (-1, 1):
        ly = sy * length * 0.36
        add_box_part(root, f"{name}_post_{sy}", 0.055, 0.055, height - 0.08, MAT_DARK_STEEL,
                     loc=(0, ly, (height - 0.08) / 2 + 0.025), bevel=0.005)
        add_box_part(root, f"{name}_foot_{sy}", width * 1.18, 0.055, 0.036, MAT_RUBBER, loc=(0, ly, 0.018), bevel=0.007)
    return root


def build_platform(name, width, length):
    root = bpy.data.objects.new(name, None)
    prop_col.objects.link(root)
    thick = 0.075
    add_box_part(root, name + "_base", width, length, thick, MAT_PAD_BASE, loc=(0, 0, -thick / 2 - 0.006), bevel=0.022)
    add_box_part(root, name + "_top", width - 0.10, length - 0.10, 0.012, MAT_PAD_TOP, loc=(0, 0, -0.006), bevel=0.008)
    inset, trim_w = 0.054, 0.016
    for sx in (-1, 1):
        add_box_part(root, f"{name}_trim_x{sx}", trim_w, length - inset * 2, 0.008, MAT_PAD_LIME,
                     loc=(sx * (width / 2 - inset), 0, -0.0035), bevel=0.002)
    for sy in (-1, 1):
        add_box_part(root, f"{name}_trim_y{sy}", width - inset * 2, trim_w, 0.008, MAT_PAD_LIME,
                     loc=(0, sy * (length / 2 - inset), -0.0035), bevel=0.002)
    return root


def build_blob_shadow(name, strength, soft_core=0.42):
    bm = bmesh.new()
    bmesh.ops.create_circle(bm, cap_ends=True, radius=1.0, segments=48)
    mat = bpy.data.materials.new(name + "Mat")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    tc = nt.nodes.new("ShaderNodeTexCoord")
    grad = nt.nodes.new("ShaderNodeTexGradient")
    grad.gradient_type = 'QUADRATIC_SPHERE'
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    els = ramp.color_ramp.elements
    els[0].position = 0.0
    els[0].color = (0.0, 0.0, 0.0, 1.0)
    els[1].position = 1.0
    els[1].color = (1.0, 1.0, 1.0, 1.0)
    mid = ramp.color_ramp.elements.new(0.45)
    mid.color = (soft_core, soft_core, soft_core, 1.0)
    mul = nt.nodes.new("ShaderNodeMath")
    mul.operation = 'MULTIPLY'
    mul.inputs[1].default_value = strength
    mul.use_clamp = True
    mix = nt.nodes.new("ShaderNodeMixShader")
    transp = nt.nodes.new("ShaderNodeBsdfTransparent")
    dark = nt.nodes.new("ShaderNodeEmission")
    dark.inputs["Color"].default_value = (0.0, 0.0, 0.0, 1.0)
    dark.inputs["Strength"].default_value = 1.0
    nt.links.new(tc.outputs["Object"], grad.inputs["Vector"])
    nt.links.new(grad.outputs["Fac"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], mul.inputs[0])
    nt.links.new(mul.outputs["Value"], mix.inputs["Fac"])
    nt.links.new(transp.outputs["BSDF"], mix.inputs[1])
    nt.links.new(dark.outputs["Emission"], mix.inputs[2])
    nt.links.new(mix.outputs["Shader"], out.inputs["Surface"])
    for attr, val in (("surface_render_method", 'BLENDED'), ("blend_method", 'BLEND')):
        try:
            setattr(mat, attr, val)
        except Exception:
            pass
    try:
        mat.use_transparency_overlap = True
    except Exception:
        pass
    ob = new_mesh_obj(name, bm, mat, smooth=False)
    try:
        ob.visible_shadow = False
    except Exception:
        pass
    return ob


# Instantiate props
prop_objs = {}
DYNAMIC_PROPS = []
if "dumbbells" in DEMO_PROPS:
    if DEMO_ID == "overhead-tricep-extension":
        prop_objs["db_shared"] = build_dumbbell("DumbbellShared", scale=1.08)
        DYNAMIC_PROPS.append(prop_objs["db_shared"])
    else:
        prop_objs["db_L"] = build_dumbbell("DumbbellL", scale=1.0)
        prop_objs["db_R"] = build_dumbbell("DumbbellR", scale=1.0)
        DYNAMIC_PROPS.extend([prop_objs["db_L"], prop_objs["db_R"]])
if "barbell" in DEMO_PROPS:
    prop_objs["barbell"] = build_barbell("Barbell", plate_radius=0.205)
    DYNAMIC_PROPS.append(prop_objs["barbell"])
if "barbellBack" in DEMO_PROPS:
    prop_objs["barbellBack"] = build_barbell("BarbellBack", plate_radius=0.195)
    DYNAMIC_PROPS.append(prop_objs["barbellBack"])
if "kettlebell" in DEMO_PROPS:
    prop_objs["kettlebell"] = build_kettlebell("Kettlebell")
    DYNAMIC_PROPS.append(prop_objs["kettlebell"])

SHADOW_BODY = build_blob_shadow("ShadowBody", 0.68, soft_core=0.56)
SHADOW_CONTACTS = [build_blob_shadow(f"ShadowContact{i}", 0.94, soft_core=0.40) for i in range(8)]
ALL_SHADOWS = [SHADOW_BODY] + SHADOW_CONTACTS
SHADOW_REST_Z = 0.0025


def orient_x_to(vec, up_hint=Vector((0, 0, 1))):
    x = vec.normalized()
    if abs(x.dot(up_hint)) > 0.96:
        up_hint = Vector((0, 1, 0))
    y = up_hint.cross(x).normalized()
    z = x.cross(y).normalized()
    return Matrix(((x.x, y.x, z.x), (x.y, y.y, z.y), (x.z, y.z, z.z))).to_quaternion()


def place_shadows():
    mw = rig_obj.matrix_world
    def bpt(name, tail=False):
        pb = pbs[name]
        return mw @ (pb.tail if tail else pb.head)

    key_pts = [bpt(n) for n in (
        "root", "spine03", "head", "foot.L", "foot.R", "wrist.L", "wrist.R",
        "lowerleg01.L", "lowerleg01.R", "lowerarm01.L", "lowerarm01.R")]
    xs = [p.x for p in key_pts]
    ys = [p.y for p in key_pts]
    pel = bpt("root")
    cx = ((min(xs) + max(xs)) * 0.5) * 0.55 + pel.x * 0.45
    cy = ((min(ys) + max(ys)) * 0.5) * 0.55 + pel.y * 0.45
    sx = max(0.30, min(1.05, (max(xs) - min(xs)) * 0.42 + 0.20))
    sy = max(0.26, min(1.05, (max(ys) - min(ys)) * 0.42 + 0.18))
    SHADOW_BODY.location = (cx, cy, SHADOW_REST_Z + 0.0006)
    SHADOW_BODY.scale = (sx, sy, 1.0)

    cands = []
    def add(x, y, r, w):
        cands.append((w, x, y, r))

    for side in ("L", "R"):
        a = bpt("foot." + side)
        t = bpt("foot." + side, True)
        m = (a + t) * 0.5
        low = min(a.z, t.z)
        if low < 0.16:
            add(m.x, m.y, 0.25 + low * 0.35, 1.0 - min(0.5, low * 2.0))
    for side in ("L", "R"):
        w = bpt("wrist." + side, True)
        if w.z < 0.15:
            add(w.x, w.y, 0.19 + w.z * 0.5, 0.96 - min(0.5, w.z * 2.0))
    for names, base_r, zmax, w in (
        (("lowerarm01.L", "lowerarm01.R"), 0.20, 0.12, 0.9),
        (("lowerarm02.L", "lowerarm02.R"), 0.18, 0.12, 0.85),
        (("lowerleg01.L", "lowerleg01.R"), 0.20, 0.12, 0.9),
        (("root",), 0.30, 0.17, 0.85),
        (("spine04",), 0.28, 0.16, 0.75),
        (("head",), 0.20, 0.20, 0.7),
    ):
        for nm in names:
            p = bpt(nm, tail=(nm == "head"))
            if p.z < zmax:
                add(p.x, p.y, base_r + p.z * 0.55, w * (1.0 - min(0.6, p.z * 2.2)))

    cands.sort(key=lambda c: -c[0])
    for i, ob in enumerate(SHADOW_CONTACTS):
        if i < len(cands):
            _w, x, y, r = cands[i]
            ob.location = (x, y, SHADOW_REST_Z)
            ob.scale = (r, r, 1.0)
        else:
            ob.location = (0, 0, -1.0)
            ob.scale = (0.0001, 0.0001, 1.0)


def place_props():
    place_shadows()
    if "db_L" in prop_objs and "db_R" in prop_objs:
        for side, key in (("L", "db_L"), ("R", "db_R")):
            ob = prop_objs[key]
            p = athlete.palm_pos(side)
            fd = athlete.forearm_dir(side)
            w = pbs["wrist." + side]
            w_rot = (rig_obj.matrix_world.to_3x3() @ w.matrix.to_3x3()).normalized()
            grip_axis = (w_rot @ Vector((1, 0, 0))).normalized()
            grip_axis = grip_axis - fd * grip_axis.dot(fd)
            if grip_axis.length < 1e-4:
                grip_axis = Vector((1, 0, 0))
            else:
                grip_axis.normalize()
            ob.location = p
            ob.rotation_mode = 'QUATERNION'
            ob.rotation_quaternion = orient_x_to(grip_axis, up_hint=fd)

    if "db_shared" in prop_objs:
        ob = prop_objs["db_shared"]
        pL, pR = athlete.palm_pos("L"), athlete.palm_pos("R")
        ob.location = (pL + pR) * 0.5 + Vector((0, 0.05, 0))
        ob.rotation_mode = 'QUATERNION'
        ob.rotation_quaternion = orient_x_to(Vector((0, 0, 1)), up_hint=Vector((0, 1, 0)))

    if "barbell" in prop_objs:
        ob = prop_objs["barbell"]
        pL, pR = athlete.palm_pos("L"), athlete.palm_pos("R")
        mid = (pL + pR) * 0.5
        # Clamp barbell center so bumper plates (r=0.205) NEVER sink below floor z=0.000
        if mid.z < 0.205:
            mid.z = 0.205
        axis = pR - pL
        axis.z = 0.0
        if axis.length < 1e-4:
            axis = Vector((1, 0, 0))
        ob.location = mid
        ob.rotation_mode = 'QUATERNION'
        ob.rotation_quaternion = orient_x_to(axis)

    if "barbellBack" in prop_objs:
        ob = prop_objs["barbellBack"]
        anchor, axis = athlete.trap_bar_anchor()
        ob.location = anchor
        ob.rotation_mode = 'QUATERNION'
        ob.rotation_quaternion = orient_x_to(axis)

    if "kettlebell" in prop_objs:
        ob = prop_objs["kettlebell"]
        pL, pR = athlete.palm_pos("L"), athlete.palm_pos("R")
        mid = (pL + pR) * 0.5
        fd = (athlete.forearm_dir("L") + athlete.forearm_dir("R")).normalized()
        swing_down = (fd * 0.80 + Vector((0, 0, -0.50))).normalized()
        axis = pR - pL
        axis.z = 0.0
        if axis.length < 1e-4:
            axis = Vector((1, 0, 0))
        else:
            axis.normalize()
        up = (-swing_down).normalized()
        y = up.cross(axis).normalized()
        x = y.cross(up).normalized()
        ob.location = mid
        ob.rotation_mode = 'QUATERNION'
        ob.rotation_quaternion = Matrix(((x.x, y.x, up.x), (x.y, y.y, up.y), (x.z, y.z, up.z))).to_quaternion()


# ------------------------- Bake 48 frames + Numerical Audit -------------------------

scene.render.fps = 30
audit_foot_L_z, audit_foot_R_z = [], []
audit_hand_L_z, audit_hand_R_z = [], []
audit_prop_z = []
audit_pel_pos = []

for i in range(FRAME_COUNT):
    u = i / float(FRAME_COUNT)
    spec = MOTION_FN(u, rig=athlete)
    athlete.apply_pose(spec)
    # Gentle safety clamp ONLY if a mesh vertex sinks below mat (z < -0.006); NEVER lifts grounded feet!
    minz = mesh_min_z()
    if minz < -0.006:
        dz = (-minz - 0.002) / SCALE
        athlete.pbs["root"].location = athlete.pbs["root"].location + athlete.bones["root"].matrix_local.to_3x3().inverted() @ Vector((0, 0, dz))
        bpy.context.view_layer.update()
    place_props()

    # Audit metrics
    audit_foot_L_z.append(athlete.bone_world_head("foot.L").z)
    audit_foot_R_z.append(athlete.bone_world_head("foot.R").z)
    audit_hand_L_z.append(athlete.bone_world_tail("wrist.L").z)
    audit_hand_R_z.append(athlete.bone_world_tail("wrist.R").z)
    audit_pel_pos.append(athlete.bone_world_head("root").copy())
    if "barbell" in prop_objs:
        audit_prop_z.append(prop_objs["barbell"].location.z - 0.205)  # plate bottom z
    elif "barbellBack" in prop_objs:
        pL, pR = athlete.palm_pos("L"), athlete.palm_pos("R")
        bar_c = prop_objs["barbellBack"].location
        gap = abs(((pL + pR) * 0.5 - bar_c).length)
        audit_prop_z.append(gap)

    fn = i + 1
    athlete.pbs["root"].keyframe_insert(data_path="location", frame=fn)
    athlete.pbs["root"].keyframe_insert(data_path="rotation_quaternion", frame=fn)
    for pb in pbs:
        if pb.name == "root":
            continue
        pb.keyframe_insert(data_path="rotation_quaternion", frame=fn)
    for ob in DYNAMIC_PROPS:
        ob.keyframe_insert(data_path="location", frame=fn)
        ob.keyframe_insert(data_path="rotation_quaternion", frame=fn)
    for ob in ALL_SHADOWS:
        ob.keyframe_insert(data_path="location", frame=fn)
        ob.keyframe_insert(data_path="scale", frame=fn)

seam_err = (audit_pel_pos[0] - audit_pel_pos[-1]).length
print(f"AUDIT [{DEMO_ID}] footL_z=[{min(audit_foot_L_z):.3f},{max(audit_foot_L_z):.3f}] "
      f"footR_z=[{min(audit_foot_R_z):.3f},{max(audit_foot_R_z):.3f}] "
      f"handL_z=[{min(audit_hand_L_z):.3f},{max(audit_hand_L_z):.3f}] "
      f"handR_z=[{min(audit_hand_R_z):.3f},{max(audit_hand_R_z):.3f}] "
      f"seam_root_delta={seam_err:.4f}m"
      + (f" prop_metric=[{min(audit_prop_z):.3f},{max(audit_prop_z):.3f}]" if audit_prop_z else ""))

if AUDIT_ONLY:
    sys.exit(0)

# Static props (studio mat + optional bench)
MAJOR_BONES = [b.name for b in rig_obj.data.bones if not any(t in b.name for t in (
    "toe", "finger", "metacarpal", "oris", "tongue", "levator", "special", "eye",
    "orbicularis", "temporalis", "risorius", "oculi", "jaw", "breast"))]

def prop_world_corners(root_obj):
    pts = []
    for ob in [root_obj] + list(root_obj.children_recursive):
        if ob.type != 'MESH':
            continue
        mw = ob.matrix_world
        for corner in ob.bound_box:
            pts.append(mw @ Vector(corner))
    return pts

all_xs, all_ys = [], []
rear_foot_pts = []
for i in range(FRAME_COUNT):
    scene.frame_set(i + 1)
    bpy.context.view_layer.update()
    for bname in MAJOR_BONES:
        pb = pbs[bname]
        for pt in (rig_obj.matrix_world @ pb.head, rig_obj.matrix_world @ pb.tail):
            all_xs.append(pt.x)
            all_ys.append(pt.y)
    for ob in DYNAMIC_PROPS:
        for pt in prop_world_corners(ob):
            all_xs.append(pt.x)
            all_ys.append(pt.y)
    rear_foot_pts.append(rig_obj.matrix_world @ pbs["foot.L"].tail)

static_props = []
mat_cx = (min(all_xs) + max(all_xs)) * 0.5
mat_cy = (min(all_ys) + max(all_ys)) * 0.5
pad_w = min(2.05, max(1.12, (max(all_xs) - min(all_xs)) + 0.54))
pad_l = min(2.90, max(1.56, (max(all_ys) - min(all_ys)) + 0.54))
if not NO_FLOOR:
    stage_mat = build_platform("StudioMat", width=pad_w, length=pad_l)
    stage_mat.location = (mat_cx, mat_cy, 0.0)
    static_props.append(stage_mat)

if "bench" in DEMO_PROPS:
    avg_x = sum(p.x for p in rear_foot_pts) / len(rear_foot_pts)
    avg_y = sum(p.y for p in rear_foot_pts) / len(rear_foot_pts)
    min_foot_z = min(p.z for p in rear_foot_pts)
    bench_h = max(0.30, min(0.42, min_foot_z - 0.01))
    bench_ob = build_bench("FlatBench", width=0.32, length=0.80, height=bench_h)
    bench_ob.location = (avg_x, avg_y + 0.24, 0.0)
    static_props.append(bench_ob)

for ob in [rig_obj] + DYNAMIC_PROPS + ALL_SHADOWS:
    action = ob.animation_data.action if ob.animation_data else None
    if action is not None:
        try:
            for fc in action.fcurves:
                for kp in fc.keyframe_points:
                    kp.interpolation = 'LINEAR'
        except Exception:
            pass

# ------------------------- Camera & Balanced Studio Lighting -------------------------
for ob in list(bpy.data.objects):
    if ob.type in ('CAMERA', 'LIGHT'):
        bpy.data.objects.remove(ob, do_unlink=True)

scene.render.engine = 'BLENDER_EEVEE'
scene.render.resolution_x = RES_X
scene.render.resolution_y = RES_Y
scene.render.resolution_percentage = 100
scene.render.film_transparent = True
scene.render.image_settings.file_format = 'PNG'
scene.render.image_settings.color_mode = 'RGBA'
scene.render.image_settings.color_depth = '8'
scene.render.image_settings.compression = 30
try:
    scene.eevee.taa_render_samples = 16
except Exception:
    pass
try:
    scene.view_settings.view_transform = 'AgX'
    scene.view_settings.look = 'AgX - Medium High Contrast'
    scene.view_settings.exposure = -0.32
except Exception:
    pass

CAM_YAWS = {"front": 0.0, "threeQuarter": 36.0, "side": 90.0}
yaw = math.radians(CAM_YAWS.get(CAM, 36.0))
elev = math.radians(CAM_ELEV_DEG)
horiz = Vector((-math.sin(yaw), -math.cos(yaw), 0.0))
view_dir = Vector((horiz.x * math.cos(elev), horiz.y * math.cos(elev), math.sin(elev)))
cam_right = Vector((math.cos(yaw), -math.sin(yaw), 0.0))
cam_up = cam_right.cross(-view_dir).normalized()

xs, ys = [], []
for i in range(FRAME_COUNT):
    scene.frame_set(i + 1)
    bpy.context.view_layer.update()
    for name in MAJOR_BONES:
        pb = pbs[name]
        for pt in (rig_obj.matrix_world @ pb.head, rig_obj.matrix_world @ pb.tail):
            xs.append(pt.dot(cam_right))
            ys.append(pt.dot(cam_up))
    for ob in DYNAMIC_PROPS:
        for pt in prop_world_corners(ob):
            xs.append(pt.dot(cam_right))
            ys.append(pt.dot(cam_up))
for ob in static_props:
    for pt in prop_world_corners(ob):
        xs.append(pt.dot(cam_right))
        ys.append(pt.dot(cam_up))

pad_x, pad_top, pad_bottom = 0.05, 0.065, 0.045
min_x, max_x = min(xs) - pad_x, max(xs) + pad_x
min_y, max_y = min(ys) - pad_bottom, max(ys) + pad_top
cx, cy = (min_x + max_x) / 2, (min_y + max_y) / 2
aspect = RES_X / RES_Y
ortho_scale = max((max_x - min_x) / aspect, max_y - min_y)

cam_data = bpy.data.cameras.new("TrainerCam")
cam_data.type = 'ORTHO'
cam_data.ortho_scale = ortho_scale
cam = bpy.data.objects.new("TrainerCam", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam
target = cam_right * cx + cam_up * cy
cam.location = target + view_dir * 8.0
cam.rotation_euler = (-view_dir).to_track_quat('-Z', 'Y').to_euler()

def add_area(name, loc, energy, color, size):
    ld = bpy.data.lights.new(name, 'AREA')
    ld.energy = energy
    ld.color = color
    ld.size = size
    ob = bpy.data.objects.new(name, ld)
    scene.collection.objects.link(ob)
    ob.location = loc
    ob.rotation_euler = (Vector((0, 0, 1.0)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    return ob

def cam_point(right, toward_cam, up):
    return cam_right * right + view_dir * toward_cam + Vector((0, 0, up))

# Tuned lighting: softer skin highlights, crisp lime rim separation, readable charcoal legs.
add_area("Key", cam_point(2.1, 3.2, 2.8), 380, (1.0, 0.94, 0.88), 3.0)
add_area("Fill", cam_point(-2.7, 2.5, 1.4), 240, (0.72, 0.86, 1.0), 3.2)
add_area("Rim", cam_point(-1.4, -2.5, 2.8), 900, (0.72, 1.0, 0.34), 2.2)
add_area("Kicker", cam_point(1.9, -2.2, 1.9), 300, (1.0, 0.50, 0.28), 2.0)
add_area("Top", cam_point(0.0, 0.3, 4.2), 110, (1.0, 1.0, 1.0), 3.5)

world = bpy.data.worlds.new("TrainerWorld")
scene.world = world
world.use_nodes = True
bg = world.node_tree.nodes.get("Background")
if bg:
    bg.inputs[0].default_value = (0.30, 0.33, 0.38, 1.0)
    bg.inputs[1].default_value = 0.40

if NO_RENDER:
    print("FIT_DONE", DEMO_ID, CAM, f"ortho={ortho_scale:.3f}")
    sys.exit(0)

frames_to_render = list(range(1, FRAME_COUNT + 1))
if ONLY_FRAMES:
    frames_to_render = [int(x) for x in ONLY_FRAMES.split(",") if x.strip()]
if PREVIEW_ONLY:
    frames_to_render = [1, 7, 13, 19, 25, 31, 37, 43]

for i in frames_to_render:
    scene.frame_set(i)
    bpy.context.view_layer.update()
    scene.render.filepath = os.path.join(OUT_DIR, "frame_%03d.png" % i)
    bpy.ops.render.render(write_still=True)
    print("RENDERED_FRAME", i)
