"""Renders 2D trainer sprite frames from the rigged MakeHuman athlete.

Staging: every demo is performed on a visible charcoal + lime studio mat
(never floating), viewed by a slightly elevated orthographic camera, with
layered soft blob contact shadows under every floor contact and a broad
ambient shadow beneath the body. Includes VITALX-styled 3D equipment props
(dumbbells, barbell, back-squat barbell, kettlebell, bench), corrected
finger grip curl, balanced studio lighting, and tight prop-aware framing.

Usage:
  blender -b tool/trainer/trainer_base.blend --python tool/trainer/render_trainer.py -- \
      --demo <id> --cam threeQuarter --out <frames dir> [--preview-only] [--no-props]
"""
import bpy
import bmesh
import json
import math
import os
import sys
import numpy as np
from mathutils import Matrix, Vector, Quaternion

ROOT = r"C:\Flutter_Projects\vitalx"
CACHE = os.path.join(ROOT, "tool", "trainer", "cache")

SCALE = 1.07
RES_X, RES_Y = 400, 500
GRID_COLS, GRID_ROWS = 8, 6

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
CAM_ELEV_DEG = float(arg("--elev", "10.5"))

with open(os.path.join(CACHE, DEMO_ID + ".json"), "r", encoding="utf-8") as fh:
    DEMO = json.load(fh)

FRAME_COUNT = DEMO["frameCount"]
DEMO_PROPS = set() if NO_PROPS else set(DEMO.get("props", []))
os.makedirs(OUT_DIR, exist_ok=True)

rig = bpy.data.objects["Human.rig"]
rig.scale = (SCALE, SCALE, SCALE)
bpy.context.view_layer.update()

# Pose bones and rest data.
pbs = rig.pose.bones
for pb in pbs:
    pb.rotation_mode = 'QUATERNION'

rest_local = {}
for bone in rig.data.bones:
    if bone.parent is None:
        rest_local[bone.name] = bone.matrix_local.copy()
    else:
        rest_local[bone.name] = bone.parent.matrix_local.inverted() @ bone.matrix_local

# Hierarchy order (parents first).
order = []
def visit(bone):
    order.append(bone)
    for child in bone.children:
        visit(child)
for bone in rig.data.bones:
    if bone.parent is None:
        visit(bone)

DEFORM_MESHES = [o for o in bpy.data.objects if o.type == 'MESH' and o.name in (
    "Human", "Human.shoes01", "Human.female_sportsuit01", "Human.ponytail01")]

def min_z_world():
    deps = bpy.context.evaluated_depsgraph_get()
    minz = 1e9
    for obj in DEFORM_MESHES:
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

TARGET_BONES = {
    "spine05": "spine", "spine04": "spine", "spine03": "spine", "spine02": "spine", "spine01": "spine",
    "neck01": "spine", "neck02": "spine", "neck03": "spine", "head": "head",
    "upperarm01.L": "armL", "upperarm02.L": "armL", "lowerarm01.L": "foreL", "lowerarm02.L": "foreL", "wrist.L": "foreL",
    "upperarm01.R": "armR", "upperarm02.R": "armR", "lowerarm01.R": "foreR", "lowerarm02.R": "foreR", "wrist.R": "foreR",
    "upperleg01.L": "thighL", "upperleg02.L": "thighL", "lowerleg01.L": "shinL", "lowerleg02.L": "shinL", "foot.L": "footL",
    "upperleg01.R": "thighR", "upperleg02.R": "thighR", "lowerleg01.R": "shinR", "lowerleg02.R": "shinR", "foot.R": "footR",
}

FOOT_REST_TILT = Matrix.Rotation(math.radians(27.0), 3, 'X')

# Finger curl. Positive local X rotation curls fingers inward into the palm
# (previously -1.0 curled them backwards into open claws).
FINGER_CURL = {
    "metacarpal1.L": 0.10, "finger1-1.L": 0.45, "finger1-2.L": 0.72, "finger1-3.L": 0.65,
    "finger2-1.L": 0.65, "finger2-2.L": 0.88, "finger2-3.L": 0.72,
    "finger3-1.L": 0.70, "finger3-2.L": 0.90, "finger3-3.L": 0.75,
    "finger4-1.L": 0.74, "finger4-2.L": 0.92, "finger4-3.L": 0.78,
    "finger5-1.L": 0.78, "finger5-2.L": 0.94, "finger5-3.L": 0.80,
}

# For closed fist grips around dumbbells/bars/kettlebells we curl tightly;
# for open floor pushing poses we keep a softer natural curl.
CLOSED_GRIP_DEMOS = {
    "barbell-back-squat", "dumbbell-lunge", "reverse-lunge", "bulgarian-split-squat",
    "dumbbell-shoulder-press", "dumbbell-curl", "overhead-tricep-extension", "lateral-raise",
    "bent-over-dumbbell-row", "deadlift", "kettlebell-swing",
}
SOFT_GRIP_DEMOS = {
    "push-up", "wide-push-up", "close-grip-push-up", "burpee",
    "mountain-climber", "plank", "side-plank", "russian-twist",
}
if DEMO_ID in CLOSED_GRIP_DEMOS:
    GRIP = 1.0
elif DEMO_ID in SOFT_GRIP_DEMOS:
    GRIP = 0.25
else:
    GRIP = 0.22

def set_fingers(curl):
    for pb in pbs:
        n = pb.name
        if not (n.endswith(".L") or n.endswith(".R")):
            continue
        key = n[:-2] + ".L"
        if key in FINGER_CURL:
            # Left and right bones are mirrored so local X bends both inward with +1.0.
            ang = FINGER_CURL[key] * curl
            pb.rotation_mode = 'QUATERNION'
            pb.rotation_quaternion = Quaternion((1, 0, 0), ang)

root_bone = rig.data.bones["root"]
root_pb = pbs["root"]
rest_root_rot = root_bone.matrix_local.to_3x3()

prev_quat = {}

def set_euler_compat(pb, q):
    name = pb.name
    if name in prev_quat and prev_quat[name].dot(q) < 0:
        q = -q
    prev_quat[name] = q.copy()
    pb.rotation_quaternion = q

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

MAT_RUBBER = make_mat("PropRubber", (0.048, 0.054, 0.066), metallic=0.05, roughness=0.62)
MAT_STEEL = make_mat("PropSteel", (0.62, 0.66, 0.72), metallic=0.92, roughness=0.28)
MAT_DARK_STEEL = make_mat("PropDarkSteel", (0.11, 0.125, 0.15), metallic=0.72, roughness=0.38)
MAT_LIME = make_mat("PropLime", (0.64, 0.96, 0.16), metallic=0.1, roughness=0.35, emission=(0.64, 0.96, 0.16), emission_strength=0.35)
# Matte rubber pads: no specular sheen, so the elevated camera reads them as flat charcoal.
MAT_PAD_BASE = make_mat("PropPadBase", (0.0040, 0.0044, 0.0056), metallic=0.0, roughness=0.95, specular=0.0)
MAT_PAD_TOP = make_mat("PropPadTop", (0.0095, 0.0105, 0.0135), metallic=0.0, roughness=0.95, specular=0.0)
MAT_PAD_LIME = make_mat("PropPadLime", (0.58, 0.90, 0.16), metallic=0.0, roughness=0.6, emission=(0.58, 0.90, 0.16), emission_strength=0.75, specular=0.0)
MAT_BENCH_PAD = make_mat("PropBenchPad", (0.012, 0.0135, 0.017), metallic=0.0, roughness=0.9, specular=0.1)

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
    """Hex dumbbell aligned along local X axis, centered at origin (grip midpoint)."""
    root = bpy.data.objects.new(name, None)
    prop_col.objects.link(root)
    # Brushed steel handle
    add_cyl_part(root, name + "_handle", 0.017 * scale, 0.14 * scale, MAT_STEEL, segs=20)
    # Hex rubber heads + lime accent rings
    for s in (-1, 1):
        add_cyl_part(root, f"{name}_head_{s}", 0.064 * scale, 0.074 * scale, MAT_RUBBER,
                     loc=(s * 0.106 * scale, 0, 0), segs=6, smooth=False)
        add_cyl_part(root, f"{name}_ring_{s}", 0.036 * scale, 0.008 * scale, MAT_LIME,
                     loc=(s * 0.066 * scale, 0, 0), segs=24)
        add_cyl_part(root, f"{name}_cap_{s}", 0.044 * scale, 0.008 * scale, MAT_DARK_STEEL,
                     loc=(s * 0.145 * scale, 0, 0), segs=6, smooth=False)
    return root

def build_barbell(name, plate_radius=0.205):
    """Olympic barbell aligned along local X axis, centered at origin."""
    root = bpy.data.objects.new(name, None)
    prop_col.objects.link(root)
    # Bar shaft
    add_cyl_part(root, name + "_shaft", 0.0155, 1.40, MAT_STEEL, segs=24)
    # Sleeves + bumper plates + lime collars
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
    """Cast-iron kettlebell hanging along local -Z from the grip handle at origin."""
    root = bpy.data.objects.new(name, None)
    prop_col.objects.link(root)
    # Main bell sphere below the handle (handle top is at origin z=0).
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=28, v_segments=18, radius=0.105)
    for v in bm.verts:
        if v.co.z < -0.075:
            v.co.z = -0.075  # flat base
    bell = new_mesh_obj(name + "_bell", bm, MAT_RUBBER, parent=root)
    bell.location = (0, 0, -0.175)
    # Lime equator band
    add_cyl_part(root, name + "_band", 0.108, 0.018, MAT_LIME, loc=(0, 0, -0.175), rot=(0, 0, 0), segs=28)
    # Curved tubular handle built from a torus arc
    bm_h = bmesh.new()
    segs_ring = 14
    segs_arc = 22
    r_major = 0.068
    r_minor = 0.0165
    verts_grid = []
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
        verts_grid.append(ring)
    for i in range(segs_arc):
        for j in range(segs_ring):
            jn = (j + 1) % segs_ring
            bm_h.faces.new((verts_grid[i][j], verts_grid[i + 1][j], verts_grid[i + 1][jn], verts_grid[i][jn]))
    bmesh.ops.recalc_face_normals(bm_h, faces=bm_h.faces)
    new_mesh_obj(name + "_handle", bm_h, MAT_DARK_STEEL, parent=root)
    return root

def build_bench(name, width=0.30, length=1.08, height=0.40):
    """Flat gym bench seated at z=0, centered in XY."""
    root = bpy.data.objects.new(name, None)
    prop_col.objects.link(root)
    # Top cushion
    add_box_part(root, name + "_pad", width, length, 0.062, MAT_BENCH_PAD, loc=(0, 0, height - 0.031), bevel=0.014)
    # Subtle lime trim stripe along pad sides
    add_box_part(root, name + "_stripe", width + 0.004, length * 0.88, 0.008, MAT_LIME, loc=(0, 0, height - 0.056), bevel=0.002)
    # Center steel spine
    add_box_part(root, name + "_spine", 0.065, length * 0.78, 0.055, MAT_DARK_STEEL, loc=(0, 0, height - 0.09), bevel=0.006)
    # Legs and rubber feet
    for sy in (-1, 1):
        ly = sy * length * 0.36
        add_box_part(root, f"{name}_post_{sy}", 0.055, 0.055, height - 0.08, MAT_DARK_STEEL, loc=(0, ly, (height - 0.08) / 2 + 0.025), bevel=0.005)
        add_box_part(root, f"{name}_foot_{sy}", width * 1.18, 0.055, 0.036, MAT_RUBBER, loc=(0, ly, 0.018), bevel=0.007)
    return root

def build_platform(name, width, length):
    """Charcoal studio mat with lime perimeter inlay. Top surface sits at z=0.

    Built from a dark rounded base slab, a lighter rubber top panel and
    luminous lime trim strips around the rim so the platform reads as a real
    grounded object from the elevated camera.
    """
    root = bpy.data.objects.new(name, None)
    prop_col.objects.link(root)
    thick = 0.08
    add_box_part(root, name + "_base", width, length, thick, MAT_PAD_BASE, loc=(0, 0, -thick / 2 - 0.006), bevel=0.022)
    add_box_part(root, name + "_top", width - 0.10, length - 0.10, 0.012, MAT_PAD_TOP, loc=(0, 0, -0.006), bevel=0.008)
    inset = 0.054
    trim_w = 0.016
    for sx in (-1, 1):
        add_box_part(root, f"{name}_trim_x{sx}", trim_w, length - inset * 2, 0.008, MAT_PAD_LIME,
                     loc=(sx * (width / 2 - inset), 0, -0.0035), bevel=0.002)
    for sy in (-1, 1):
        add_box_part(root, f"{name}_trim_y{sy}", width - inset * 2, trim_w, 0.008, MAT_PAD_LIME,
                     loc=(0, sy * (length / 2 - inset), -0.0035), bevel=0.002)
    return root

def build_blob_shadow(name, strength, soft_core=0.42):
    """Soft radial alpha blob lying on the mat (darkens towards the centre)."""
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

# Instantiate only the props needed for this demo.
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

SHADOW_BODY = build_blob_shadow("ShadowBody", 0.70, soft_core=0.58)
SHADOW_CONTACTS = [build_blob_shadow(f"ShadowContact{i}", 0.96, soft_core=0.40) for i in range(8)]
ALL_SHADOWS = [SHADOW_BODY] + SHADOW_CONTACTS
SHADOW_REST_Z = 0.0025

def orient_x_to(vec, up_hint=Vector((0, 0, 1))):
    x = vec.normalized()
    if abs(x.dot(up_hint)) > 0.96:
        up_hint = Vector((0, 1, 0))
    y = up_hint.cross(x).normalized()
    z = x.cross(y).normalized()
    m = Matrix((
        (x.x, y.x, z.x),
        (x.y, y.y, z.y),
        (x.z, y.z, z.z),
    ))
    return m.to_quaternion()

def palm_pos(side):
    """World-space center of the athlete's palm grip."""
    w = pbs["wrist." + side]
    wh = rig.matrix_world @ w.head
    wt = rig.matrix_world @ w.tail
    dir_h = (wt - wh).normalized()
    return wt + dir_h * 0.042

def forearm_dir(side):
    f1 = pbs["lowerarm01." + side]
    w = pbs["wrist." + side]
    return ((rig.matrix_world @ w.tail) - (rig.matrix_world @ f1.head)).normalized()

def place_shadows(frame_index):
    """Keyframes the broad ambient shadow and the tight contact blobs."""
    f = DEMO["frames"][frame_index]
    air = max(0.0, float(f.get("air", 0.0)))
    mw = rig.matrix_world

    def bone_pt(name, tail=False):
        pb = pbs[name]
        return mw @ (pb.tail if tail else pb.head)

    # Broad ambient shadow under the whole body footprint.
    key_pts = [bone_pt(n) for n in (
        "root", "spine03", "head", "foot.L", "foot.R", "wrist.L", "wrist.R",
        "lowerleg01.L", "lowerleg01.R", "lowerarm01.L", "lowerarm01.R")]
    xs = [p.x for p in key_pts]
    ys = [p.y for p in key_pts]
    pel = bone_pt("root")
    cx = ((min(xs) + max(xs)) * 0.5) * 0.55 + pel.x * 0.45
    cy = ((min(ys) + max(ys)) * 0.5) * 0.55 + pel.y * 0.45
    spread_x = max(xs) - min(xs)
    spread_y = max(ys) - min(ys)
    grow = (1.0 + air * 0.45) * (0.86 if air > 0.02 else 1.0)
    sx = max(0.30, min(1.05, spread_x * 0.42 + 0.20)) * grow
    sy = max(0.26, min(1.05, spread_y * 0.42 + 0.18)) * grow
    SHADOW_BODY.location = (cx, cy, SHADOW_REST_Z + 0.0006)
    SHADOW_BODY.scale = (sx, sy, 1.0)

    # Tight contact blobs under every body part that touches or hovers over the mat.
    cands = []
    def add(x, y, r, w):
        cands.append((w, x, y, r))

    for side in ("L", "R"):
        a = bone_pt("foot." + side)
        t = bone_pt("foot." + side, True)
        m = (a + t) * 0.5
        low = min(a.z, t.z)
        if low < 0.16:
            add(m.x, m.y, 0.26 + low * 0.35, 1.0 - min(0.5, low * 2.0))
    for side in ("L", "R"):
        w = bone_pt("wrist." + side, True)
        if w.z < 0.15:
            add(w.x, w.y, 0.19 + w.z * 0.5, 0.95 - min(0.5, w.z * 2.0))
    for names, base_r, zmax, w in (
        (("lowerarm01.L", "lowerarm01.R"), 0.20, 0.10, 0.9),
        (("lowerarm02.L", "lowerarm02.R"), 0.18, 0.10, 0.85),
        (("lowerleg01.L", "lowerleg01.R"), 0.20, 0.11, 0.9),
        (("upperleg01.L", "upperleg01.R"), 0.16, 0.075, 0.7),
        (("root",), 0.30, 0.17, 0.85),
        (("spine04",), 0.28, 0.16, 0.75),
        (("head",), 0.20, 0.20, 0.7),
    ):
        for nm in names:
            p = bone_pt(nm, tail=(nm == "head"))
            if p.z < zmax:
                add(p.x, p.y, base_r + p.z * 0.55, w * (1.0 - min(0.6, p.z * 2.2)))
    # Hovering torso line (plank / push-up) still throws a soft shadow.
    for nm, rr in (("spine03", 0.26), ("root", 0.26)):
        p = bone_pt(nm)
        if 0.12 <= p.z < 0.62:
            add(p.x, p.y + 0.02, rr + (p.z - 0.12) * 0.55, 0.55)

    cands.sort(key=lambda c: -c[0])
    cands = cands[:len(SHADOW_CONTACTS)]
    for i, ob in enumerate(SHADOW_CONTACTS):
        if i < len(cands):
            _w, x, y, r = cands[i]
            ob.location = (x, y, SHADOW_REST_Z)
            ob.scale = (r, r, 1.0)
        else:
            ob.location = (0, 0, -1.0)
            ob.scale = (0.0001, 0.0001, 1.0)

def place_props_for_frame(frame_index):
    place_shadows(frame_index)
    if "db_L" in prop_objs and "db_R" in prop_objs:
        for side, key in (("L", "db_L"), ("R", "db_R")):
            ob = prop_objs[key]
            p = palm_pos(side)
            fd = forearm_dir(side)
            # Dumbbell bar runs perpendicular to the forearm in the wrist's palm plane.
            w = pbs["wrist." + side]
            w_rot = (rig.matrix_world.to_3x3() @ w.matrix.to_3x3()).normalized()
            grip_axis = (w_rot @ Vector((1, 0, 0))).normalized()
            # Keep dumbbell visually perpendicular to the forearm direction.
            grip_axis = (grip_axis - fd * grip_axis.dot(fd))
            if grip_axis.length < 1e-4:
                grip_axis = Vector((1, 0, 0))
            else:
                grip_axis.normalize()
            ob.location = p
            ob.rotation_mode = 'QUATERNION'
            ob.rotation_quaternion = orient_x_to(grip_axis, up_hint=fd)

    if "db_shared" in prop_objs:
        ob = prop_objs["db_shared"]
        pL, pR = palm_pos("L"), palm_pos("R")
        mid = (pL + pR) * 0.5 + Vector((0, 0.055, 0))
        ob.location = mid
        # Vertical dumbbell held by the top head behind the head.
        ob.rotation_mode = 'QUATERNION'
        ob.rotation_quaternion = orient_x_to(Vector((0, 0, 1)), up_hint=Vector((0, 1, 0)))

    if "barbell" in prop_objs:
        ob = prop_objs["barbell"]
        pL, pR = palm_pos("L"), palm_pos("R")
        mid = (pL + pR) * 0.5
        axis = pR - pL
        axis.z = 0.0
        if axis.length < 1e-4:
            axis = Vector((1, 0, 0))
        ob.location = mid
        ob.rotation_mode = 'QUATERNION'
        ob.rotation_quaternion = orient_x_to(axis)

    if "barbellBack" in prop_objs:
        ob = prop_objs["barbellBack"]
        sp = pbs["spine01"]
        cL = rig.matrix_world @ pbs["clavicle.L"].head
        cR = rig.matrix_world @ pbs["clavicle.R"].head
        mid = (rig.matrix_world @ sp.tail + rig.matrix_world @ sp.head) * 0.5
        # Offset slightly behind the upper traps (toward +Y in athlete standing space).
        sp_rot = (rig.matrix_world.to_3x3() @ sp.matrix.to_3x3()).normalized()
        back_dir = (sp_rot @ Vector((0, 0, -1))).normalized()
        axis = cR - cL
        axis.z = 0.0
        if axis.length < 1e-4:
            axis = Vector((1, 0, 0))
        # Rest slightly behind/above the shoulder line.
        ob.location = mid + Vector((0, 0, 0.075)) + back_dir * 0.095
        ob.rotation_mode = 'QUATERNION'
        ob.rotation_quaternion = orient_x_to(axis)

    if "kettlebell" in prop_objs:
        ob = prop_objs["kettlebell"]
        pL, pR = palm_pos("L"), palm_pos("R")
        mid = (pL + pR) * 0.5
        fd = (forearm_dir("L") + forearm_dir("R")).normalized()
        # Handle sits at the hands; bell hangs outward/down along the swinging arm line.
        swing_down = (fd * 0.88 + Vector((0, 0, -0.35))).normalized()
        # Local -Z of kettlebell points along swing_down, local X along L->R hands.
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
        ob.rotation_quaternion = Matrix((
            (x.x, y.x, up.x),
            (x.y, y.y, up.y),
            (x.z, y.z, up.z),
        )).to_quaternion()

# ------------------------- Rig animation baker -------------------------

def apply_frame(frame):
    f = DEMO["frames"][frame]
    R = {}
    dm = f["rot"]
    D = Matrix(((dm[0], dm[1], dm[2]), (dm[3], dm[4], dm[5]), (dm[6], dm[7], dm[8])))
    r_root = D @ rest_root_rot
    target_head = Vector(f["root"]) * SCALE
    desired_root = Matrix.Translation(target_head) @ r_root.to_4x4()
    root_basis = root_bone.matrix_local.inverted() @ desired_root
    loc, quat, _scale = root_basis.decompose()
    root_pb.location = loc
    set_euler_compat(root_pb, quat)
    R["root"] = r_root

    targets = {}
    for bone_name, key in TARGET_BONES.items():
        d = Vector(f[key])
        if key.startswith("foot"):
            d = FOOT_REST_TILT @ d
        targets[bone_name] = d.normalized()

    for bone in order:
        name = bone.name
        if name == "root":
            continue
        pb = pbs[name]
        parent = bone.parent
        if parent is not None and parent.name in R:
            pre = R[parent.name] @ rest_local[name].to_3x3()
        else:
            pre = rest_local[name].to_3x3()
        target = targets.get(name)
        if target is not None:
            pre_y = (pre @ Vector((0, 1, 0))).normalized()
            q = pre_y.rotation_difference(target)
            desired = q.to_matrix() @ pre
        else:
            desired = pre
        R[name] = desired
        basis = pre.inverted() @ desired
        set_euler_compat(pb, basis.to_quaternion())
    set_fingers(GRIP)

    bpy.context.view_layer.update()
    minz = min_z_world()
    dz = -minz + float(f.get("air", 0.0)) * SCALE + 0.004
    shift_arm = Vector((0, 0, dz / SCALE))
    root_pb.location = root_pb.location + root_bone.matrix_local.to_3x3().inverted() @ shift_arm
    bpy.context.view_layer.update()

    place_props_for_frame(frame)

def key_frame(frame_number, frame_index):
    apply_frame(frame_index)
    root_pb.keyframe_insert(data_path="location", frame=frame_number)
    root_pb.keyframe_insert(data_path="rotation_quaternion", frame=frame_number)
    for pb in pbs:
        if pb.name == "root":
            continue
        pb.keyframe_insert(data_path="rotation_quaternion", frame=frame_number)
    for ob in DYNAMIC_PROPS:
        ob.keyframe_insert(data_path="location", frame=frame_number)
        ob.keyframe_insert(data_path="rotation_quaternion", frame=frame_number)
    for ob in ALL_SHADOWS:
        ob.keyframe_insert(data_path="location", frame=frame_number)
        ob.keyframe_insert(data_path="scale", frame=frame_number)

scene.render.fps = 30
for i in range(FRAME_COUNT):
    key_frame(i + 1, i)

# Place static props (always-on studio mat + optional bench) using the full animated footprint.
MAJOR_BONES = [b.name for b in rig.data.bones if not any(t in b.name for t in (
    "toe", "finger", "metacarpal", "oris", "tongue", "levator", "special", "eye", "orbicularis", "temporalis", "risorius", "oculi", "jaw", "breast"))]

def prop_world_corners(root_obj):
    pts = []
    objs = [root_obj] + list(root_obj.children_recursive)
    for ob in objs:
        if ob.type != 'MESH':
            continue
        mw = ob.matrix_world
        for corner in ob.bound_box:
            pts.append(mw @ Vector(corner))
    return pts

all_xs, all_ys, all_zs = [], [], []
rear_foot_pts = []
for i in range(FRAME_COUNT):
    scene.frame_set(i + 1)
    bpy.context.view_layer.update()
    for bname in MAJOR_BONES:
        pb = pbs[bname]
        for pt in (rig.matrix_world @ pb.head, rig.matrix_world @ pb.tail):
            all_xs.append(pt.x)
            all_ys.append(pt.y)
            all_zs.append(pt.z)
    for ob in DYNAMIC_PROPS:
        for pt in prop_world_corners(ob):
            all_xs.append(pt.x)
            all_ys.append(pt.y)
            all_zs.append(pt.z)
    # Track left foot position in case bench is needed (Bulgarian split squat elevates rear foot).
    rear_foot_pts.append(rig.matrix_world @ pbs["foot.L"].tail)

static_props = []
mat_cx = (min(all_xs) + max(all_xs)) * 0.5
mat_cy = (min(all_ys) + max(all_ys)) * 0.5
action_span_x = max(all_xs) - min(all_xs)
action_span_y = max(all_ys) - min(all_ys)
pad_w = min(1.95, max(1.10, action_span_x + 0.56))
pad_l = min(2.90, max(1.58, action_span_y + 0.56))
if not NO_FLOOR:
    stage_mat = build_platform("StudioMat", width=pad_w, length=pad_l)
    stage_mat.location = (mat_cx, mat_cy, 0.0)
    static_props.append(stage_mat)

if "bench" in DEMO_PROPS:
    # For Bulgarian split squat, place bench directly under the elevated rear foot.
    avg_x = sum(p.x for p in rear_foot_pts) / len(rear_foot_pts)
    avg_y = sum(p.y for p in rear_foot_pts) / len(rear_foot_pts)
    min_foot_z = min(p.z for p in rear_foot_pts)
    bench_h = max(0.28, min(0.44, min_foot_z + 0.015))
    bench_ob = build_bench("FlatBench", width=0.32, length=0.80, height=bench_h)
    bench_ob.location = (avg_x, avg_y + 0.24, 0.0)
    static_props.append(bench_ob)

# Linear interpolation between baked frames.
for ob in [rig] + DYNAMIC_PROPS + ALL_SHADOWS:
    action = ob.animation_data.action if ob.animation_data else None
    if action is not None:
        try:
            for fc in action.fcurves:
                for kp in fc.keyframe_points:
                    kp.interpolation = 'LINEAR'
        except Exception:
            pass

# ------------------------- Camera and lighting setup -------------------------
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
    scene.view_settings.exposure = -0.18
except Exception as exc:
    print("VIEW WARN", exc)

CAM_YAWS = {"front": 0.0, "threeQuarter": 36.0, "side": 90.0}
yaw = math.radians(CAM_YAWS.get(CAM, 36.0))
elev = math.radians(CAM_ELEV_DEG)
horiz = Vector((-math.sin(yaw), -math.cos(yaw), 0.0))  # target -> camera (horizontal part)
view_dir = Vector((horiz.x * math.cos(elev), horiz.y * math.cos(elev), math.sin(elev)))  # target -> camera
cam_right = Vector((math.cos(yaw), -math.sin(yaw), 0.0))
cam_up = cam_right.cross(-view_dir).normalized()

# Fit camera across all frames using bone joints AND prop bounding boxes.
xs, ys, zs = [], [], []
for i in range(FRAME_COUNT):
    scene.frame_set(i + 1)
    bpy.context.view_layer.update()
    for name in MAJOR_BONES:
        pb = pbs[name]
        for pt in (rig.matrix_world @ pb.head, rig.matrix_world @ pb.tail):
            xs.append(pt.dot(cam_right))
            ys.append(pt.dot(cam_up))
            zs.append(pt.dot(view_dir))
    for ob in DYNAMIC_PROPS:
        for pt in prop_world_corners(ob):
            xs.append(pt.dot(cam_right))
            ys.append(pt.dot(cam_up))
            zs.append(pt.dot(view_dir))

# Include static props once (bench & studio mat).
for ob in static_props:
    for pt in prop_world_corners(ob):
        xs.append(pt.dot(cam_right))
        ys.append(pt.dot(cam_up))
        zs.append(pt.dot(view_dir))

pad_x = 0.05
pad_top = 0.065
pad_bottom = 0.045
min_x, max_x = min(xs) - pad_x, max(xs) + pad_x
min_y, max_y = min(ys) - pad_bottom, max(ys) + pad_top
cx = (min_x + max_x) / 2
cy = (min_y + max_y) / 2
span_x = max_x - min_x
span_y = max_y - min_y
aspect = RES_X / RES_Y
ortho_scale = max(span_x / aspect, span_y)

cam_data = bpy.data.cameras.new("TrainerCam")
cam_data.type = 'ORTHO'
cam_data.ortho_scale = ortho_scale
cam = bpy.data.objects.new("TrainerCam", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam
target = cam_right * cx + cam_up * cy
depth = 8.0
cam.location = target + view_dir * depth
look = -view_dir
quat = look.to_track_quat('-Z', 'Y')
cam.rotation_euler = quat.to_euler()

meta = {
    "demoId": DEMO_ID,
    "camera": CAM,
    "yawDeg": CAM_YAWS.get(CAM, 36.0),
    "elevDeg": CAM_ELEV_DEG,
    "padW": round(pad_w, 3),
    "padL": round(pad_l, 3),
    "frameCount": FRAME_COUNT,
    "columns": GRID_COLS,
    "rows": GRID_ROWS,
    "cellW": RES_X,
    "cellH": RES_Y,
    "orthoWidth": ortho_scale * aspect,
    "orthoHeight": ortho_scale,
    "centerX": cx,
    "centerY": cy,
    "cycleMs": DEMO["cycleMs"],
    "props": sorted(DEMO_PROPS),
}
if not NO_RENDER:
    with open(os.path.join(OUT_DIR, "meta.json"), "w", encoding="utf-8") as fh:
        json.dump(meta, fh)

def add_area(name, loc, energy, color, size):
    ld = bpy.data.lights.new(name, 'AREA')
    ld.energy = energy
    ld.color = color
    ld.size = size
    ob = bpy.data.objects.new(name, ld)
    scene.collection.objects.link(ob)
    ob.location = loc
    q = (Vector((0, 0, 1.0)) - Vector(loc)).to_track_quat('-Z', 'Y')
    ob.rotation_euler = q.to_euler()
    return ob

def cam_point(right, toward_cam, up):
    return cam_right * right + view_dir * toward_cam + Vector((0, 0, up))

# Balanced studio lighting: natural skin tones + crisp charcoal/lime separation.
add_area("Key", cam_point(2.0, 3.2, 3.0), 460, (1.0, 0.94, 0.87), 2.8)
add_area("Fill", cam_point(-2.6, 2.4, 1.5), 210, (0.70, 0.85, 1.0), 3.0)
add_area("Rim", cam_point(-1.4, -2.6, 2.9), 860, (0.70, 1.0, 0.34), 2.2)
add_area("Kicker", cam_point(1.9, -2.2, 2.0), 310, (1.0, 0.48, 0.24), 2.0)
add_area("Top", cam_point(0.0, 0.3, 4.2), 120, (1.0, 1.0, 1.0), 3.5)

world = bpy.data.worlds.new("TrainerWorld")
scene.world = world
world.use_nodes = True
bg = world.node_tree.nodes.get("Background")
if bg:
    bg.inputs[0].default_value = (0.30, 0.33, 0.38, 1.0)
    bg.inputs[1].default_value = 0.38

if NO_RENDER:
    print("FIT_DONE", json.dumps(meta))
    sys.exit(0)

frames_to_render = list(range(1, FRAME_COUNT + 1))
if ONLY_FRAMES:
    frames_to_render = [int(x) for x in ONLY_FRAMES.split(",") if x.strip()]
if PREVIEW_ONLY:
    frames_to_render = [1, 6, 11, 16, 21, 26]

for i in frames_to_render:
    scene.frame_set(i)
    bpy.context.view_layer.update()
    scene.render.filepath = os.path.join(OUT_DIR, "frame_%03d.png" % i)
    bpy.ops.render.render(write_still=True)
    print("RENDERED_FRAME", i)

print("RENDER_DONE", DEMO_ID, CAM, len(frames_to_render))
