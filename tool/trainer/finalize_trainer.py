"""Builds the stable trainer base blend with VITALX-branded sportswear.

Usage:
  blender -b <rigged_human.blend> --python tool/trainer/finalize_trainer.py -- <out_blend>
"""
import bpy
import os
import sys
import numpy as np

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT_BLEND = argv[0] if argv else r"C:\Flutter_Projects\vitalx\tool\trainer\trainer_base.blend"
OUT_DIR = os.path.dirname(OUT_BLEND)
TEX_OUT = os.path.join(OUT_DIR, "trainer_sportswear.png")

# 1. Recolor sportswear diffuse: royal blue -> charcoal, orange trim -> lime.
img = bpy.data.images["female_sportsuit01_diffuse.png"]
w, h = img.size
buf = np.empty(w * h * 4, dtype=np.float32)
img.pixels.foreach_get(buf)
px = buf.reshape(-1, 4)
r, g, b = px[:, 0], px[:, 1], px[:, 2]

blue = (b > r * 1.28 + 0.03) & (b > g * 1.06) & (b > 0.10)
orange = (r > 0.40) & (r > b * 1.7) & (g < r * 0.86) & (g > 0.15)

lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
shade = np.clip(lum / 0.30, 0.15, 1.6)
charcoal = np.array([0.105, 0.118, 0.145], dtype=np.float32)
for c in range(3):
    px[:, c] = np.where(blue, np.clip(charcoal[c] * shade, 0.0, 1.0), px[:, c])

shade_o = np.clip(r / 0.90, 0.3, 1.3)
lime = np.array([0.776, 1.0, 0.302], dtype=np.float32)
for c in range(3):
    px[:, c] = np.where(orange, np.clip(lime[c] * shade_o, 0.0, 1.0), px[:, c])

print("RECOLOR blue=%d orange=%d of %d" % (int(blue.sum()), int(orange.sum()), w * h))

new_img = bpy.data.images.new("trainer_sportswear_diffuse", width=w, height=h, alpha=False)
new_img.colorspace_settings.name = 'sRGB'
new_img.pixels.foreach_set(buf)
new_img.filepath_raw = TEX_OUT
new_img.file_format = 'PNG'
new_img.save()
new_img.filepath = TEX_OUT
new_img.reload()

mat = bpy.data.materials.get("Human.female_sportsuit01")
if mat and mat.use_nodes:
    for node in mat.node_tree.nodes:
        if node.type == 'TEX_IMAGE' and node.image is img:
            node.image = new_img

# 2. Pack every texture so the base blend is self-contained.
for im in bpy.data.images:
    if im.packed_file is not None:
        continue
    if im.name == "Render Result" or im.name == "Viewer Node":
        continue
    path = bpy.path.abspath(im.filepath)
    if im.filepath and os.path.exists(path):
        try:
            im.pack()
        except Exception as exc:
            print("PACK WARN", im.name, exc)
    else:
        print("MISSING IMAGE", im.name, im.filepath)

for im in bpy.data.images:
    if im.name == "trainer_sportswear_diffuse":
        print("TEX", im.name, im.filepath, bool(im.packed_file))

bpy.ops.wm.save_as_mainfile(filepath=OUT_BLEND)
print("SAVED", OUT_BLEND, os.path.getsize(OUT_BLEND))
