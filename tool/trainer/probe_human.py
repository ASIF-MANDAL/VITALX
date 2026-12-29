import bpy
import sys
import os
import importlib
from mathutils import Vector

OUT = r"C:\Users\Asif Mandal\AppData\Local\Temp\opencode\blender\probe"
os.makedirs(OUT, exist_ok=True)

def dynamic_import(absolute_package_str, key):
    for amod in sys.modules:
        if amod.endswith(absolute_package_str):
            mpfb_mod = importlib.import_module(amod)
            if not hasattr(mpfb_mod, key):
                raise AttributeError(f"Module {amod} does not have attribute {key}")
            return getattr(mpfb_mod, key)
    raise ValueError(f"No module found with name ending in {absolute_package_str}")

HumanService = dynamic_import("mpfb.services.humanservice", "HumanService")
AssetService = dynamic_import("mpfb.services.assetservice", "AssetService")
HumanObjectProperties = dynamic_import("mpfb.entities.objectproperties", "HumanObjectProperties")
TargetService = dynamic_import("mpfb.services.targetservice", "TargetService")

bpy.ops.wm.read_factory_settings(use_empty=True)

human = HumanService.create_human()
print("HUMAN", human.name, human.type, [round(v, 3) for v in human.dimensions])
for key, val in [("gender", 0.0), ("muscle", 0.62), ("weight", 0.40), ("height", 0.55), ("proportions", 0.72), ("age", 0.42)]:
    try:
        HumanObjectProperties.set_value(key, val, entity_reference=human)
    except Exception as e:
        print("SET FAIL", key, e)
try:
    TargetService.reapply_macro_details(human)
except Exception as e:
    print("REAPPLY FAIL", e)

ASSET_ROOT = r"C:\Users\Asif Mandal\AppData\Roaming\Blender Foundation\Blender\5.3\mpfb\data"

def add_asset(subdir, fname, atype, **kw):
    path = os.path.join(ASSET_ROOT, subdir, fname.replace(".mhclo", "").replace(".mhmat", ""), fname)
    if not os.path.exists(path):
        path = os.path.join(ASSET_ROOT, subdir, fname)
    print("ASSET", subdir, fname, os.path.exists(path), path)
    if not os.path.exists(path):
        return None
    try:
        return HumanService.add_mhclo_asset(path, human, asset_type=atype, subdiv_levels=0, **kw)
    except Exception as e:
        print("ASSET FAIL", subdir, fname, e)
        return None

skin = os.path.join(ASSET_ROOT, "skins", "young_caucasian_female", "young_caucasian_female.mhmat")
print("SKIN", os.path.exists(skin))
if os.path.exists(skin):
    HumanService.set_character_skin(skin, human, skin_type="MAKESKIN")

rig = HumanService.add_builtin_rig(human, "default")
add_asset("eyes", "low-poly.mhclo", "Eyes")
add_asset("eyebrows", "eyebrow001.mhclo", "Eyebrows")
add_asset("eyelashes", "eyelashes01.mhclo", "Eyelashes")
add_asset("teeth", "teeth_base.mhclo", "Teeth")
add_asset("hair", "ponytail01.mhclo", "Hair")
add_asset("clothes", "female_sportsuit01.mhclo", "Clothes")
add_asset("clothes", "shoes01.mhclo", "Clothes")
print("PARENTS", [(o.name, o.parent.name if o.parent else None, [m.type for m in o.modifiers]) for o in bpy.data.objects])
bpy.context.view_layer.update()
print("RIG", rig.name, len(rig.data.bones))
print("OBJECTS", [(o.name, o.type, len(o.data.vertices) if o.type == 'MESH' else '') for o in bpy.data.objects])
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "human2.blend"))

scene = bpy.context.scene
scene.render.engine = 'BLENDER_EEVEE'
scene.render.resolution_x = 540
scene.render.resolution_y = 720
scene.render.film_transparent = False
cam_data = bpy.data.cameras.new("Cam")
cam = bpy.data.objects.new("Cam", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam
cam.location = (0, -4.2, 0.95)
cam.rotation_euler = (1.5708, 0, 0)
cam_data.lens = 60

def light(name, loc, energy, color=(1,1,1), size=3):
    ld = bpy.data.lights.new(name, 'AREA')
    ld.energy = energy
    ld.color = color
    ld.size = size
    ob = bpy.data.objects.new(name, ld)
    scene.collection.objects.link(ob)
    ob.location = loc
    d = Vector((0,0,1.0)) - Vector(loc)
    ob.rotation_euler = d.to_track_quat('-Z','Y').to_euler()
    return ob

light("Key", (2.2, -3.0, 3.2), 600, (1.0, 0.97, 0.92), 3.0)
light("Fill", (-2.5, -2.0, 1.8), 250, (0.7, 0.85, 1.0), 3.0)
light("Rim", (-1.0, 2.5, 2.8), 700, (0.75, 1.0, 0.45), 2.5)

world = bpy.data.worlds.new("World")
scene.world = world
world.use_nodes = True
bg = world.node_tree.nodes.get("Background")
if bg:
    bg.inputs[0].default_value = (0.035, 0.04, 0.05, 1)
    bg.inputs[1].default_value = 0.8

scene.render.image_settings.file_format = 'PNG'
scene.render.filepath = os.path.join(OUT, "probe.png")
bpy.ops.render.render(write_still=True)
print("RENDERED", scene.render.filepath)
