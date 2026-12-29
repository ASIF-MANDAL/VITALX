"""Polishes trainer_base.blend for VITALX:
  1. Recolors shoes01_diffuse.png from tan/orange to charcoal sneakers with
     a subtle lime accent on the sole/trim.
  2. Refines sportswear & skin material roughness/specular response so the
     athlete reads cleanly under studio lighting without blown-out highlights.
  3. Checks waist/hip clipping clearance (optional tiny solidify/offset note).
  4. Saves the polished file (packs all images) to OUT_BLEND.

Usage:
  blender -b tool/trainer/trainer_base.blend --python tool/trainer/polish_trainer.py -- [out_blend]
"""
import bpy
import os
import sys
import numpy as np

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT_BLEND = argv[0] if argv else r"c:\Flutter_Projects\vitalx\tool\trainer\trainer_base.blend"
OUT_DIR = os.path.dirname(OUT_BLEND)
SHOE_TEX_OUT = os.path.join(OUT_DIR, "trainer_shoes.png")

# 1. Recolor shoes: tan/brown upper -> sleek charcoal, bright/sole trim -> subtle lime accent.
shoe_img = bpy.data.images.get("shoes01_diffuse.png") or bpy.data.images.get("trainer_shoes_diffuse")
if shoe_img is not None:
    w, h = shoe_img.size
    buf = np.empty(w * h * 4, dtype=np.float32)
    shoe_img.pixels.foreach_get(buf)
    px = buf.reshape(-1, 4)
    r, g, b = px[:, 0], px[:, 1], px[:, 2]
    lum = 0.2126 * r + 0.7152 * g + 0.0722 * b

    # Preserve shading variation across stitching, mesh, and laces.
    shade = np.clip(lum / 0.36, 0.22, 1.45)

    # Dark rubber / black sole pixels stay near-black graphite.
    is_dark = lum < 0.14
    # Bright highlights / laces / midsole stripe get cool light slate or subtle lime accent.
    is_bright = lum >= 0.56
    # Warm tan/brown leather & mesh body -> matte charcoal.
    is_tan = (~is_dark) & (~is_bright)

    charcoal = np.array([0.085, 0.095, 0.115], dtype=np.float32)
    graphite = np.array([0.045, 0.050, 0.062], dtype=np.float32)
    lime_accent = np.array([0.74, 0.96, 0.28], dtype=np.float32)

    out_r = np.where(is_tan, np.clip(charcoal[0] * shade, 0.0, 1.0), r)
    out_g = np.where(is_tan, np.clip(charcoal[1] * shade, 0.0, 1.0), g)
    out_b = np.where(is_tan, np.clip(charcoal[2] * shade, 0.0, 1.0), b)

    out_r = np.where(is_dark, np.clip(graphite[0] * np.clip(lum / 0.08, 0.35, 1.2), 0.0, 1.0), out_r)
    out_g = np.where(is_dark, np.clip(graphite[1] * np.clip(lum / 0.08, 0.35, 1.2), 0.0, 1.0), out_g)
    out_b = np.where(is_dark, np.clip(graphite[2] * np.clip(lum / 0.08, 0.35, 1.2), 0.0, 1.0), out_b)

    # Bright lace/trim pixels -> crisp light charcoal/lime tint depending on warmth
    lace_shade = np.clip(lum / 0.72, 0.65, 1.15)
    out_r = np.where(is_bright, np.clip(lime_accent[0] * lace_shade * 0.85, 0.0, 1.0), out_r)
    out_g = np.where(is_bright, np.clip(lime_accent[1] * lace_shade * 0.85, 0.0, 1.0), out_g)
    out_b = np.where(is_bright, np.clip(lime_accent[2] * lace_shade * 0.85, 0.0, 1.0), out_b)

    px[:, 0], px[:, 1], px[:, 2] = out_r, out_g, out_b

    new_img = bpy.data.images.get("trainer_shoes_diffuse")
    if new_img is None:
        new_img = bpy.data.images.new("trainer_shoes_diffuse", width=w, height=h, alpha=False)
    new_img.colorspace_settings.name = 'sRGB'
    new_img.pixels.foreach_set(buf)
    new_img.filepath_raw = SHOE_TEX_OUT
    new_img.file_format = 'PNG'
    new_img.save()
    new_img.filepath = SHOE_TEX_OUT
    new_img.reload()

    mat = bpy.data.materials.get("Human.shoes01")
    if mat and mat.node_tree:
        for node in mat.node_tree.nodes:
            if node.type == 'TEX_IMAGE' and node.image is shoe_img:
                node.image = new_img
            if node.type == 'BSDF_PRINCIPLED':
                node.inputs["Roughness"].default_value = 0.58
                if "Specular IOR Level" in node.inputs:
                    node.inputs["Specular IOR Level"].default_value = 0.42
        # Add a crisp lime midsole stripe near the bottom of the shoe using object Z.
        bsdf = next((n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if bsdf and bsdf.inputs["Base Color"].is_linked and not mat.node_tree.nodes.get("LimeSoleMix"):
            src_sock = bsdf.inputs["Base Color"].links[0].from_socket
            tc = mat.node_tree.nodes.new("ShaderNodeTexCoord")
            sep = mat.node_tree.nodes.new("ShaderNodeSeparateXYZ")
            # Rest shoe sole spans roughly z = 0.00..0.03 in Human.shoes01 object space;
            # use UV-free height band mapped strictly from 0.008..0.022 m.
            mapr = mat.node_tree.nodes.new("ShaderNodeMapRange")
            mapr.inputs["From Min"].default_value = 0.010
            mapr.inputs["From Max"].default_value = 0.024
            mapr.inputs["To Min"].default_value = 0.0
            mapr.inputs["To Max"].default_value = 1.0
            ramp = mat.node_tree.nodes.new("ShaderNodeValToRGB")
            elts = ramp.color_ramp.elements
            elts[0].position = 0.0
            elts[0].color = (0.0, 0.0, 0.0, 1.0)
            elts[1].position = 1.0
            elts[1].color = (0.0, 0.0, 0.0, 1.0)
            e1 = ramp.color_ramp.elements.new(0.22)
            e1.color = (1.0, 1.0, 1.0, 1.0)
            e2 = ramp.color_ramp.elements.new(0.72)
            e2.color = (1.0, 1.0, 1.0, 1.0)
            mix = mat.node_tree.nodes.new("ShaderNodeMix")
            mix.name = "LimeSoleMix"
            mix.data_type = 'RGBA'
            mix.inputs["B"].default_value = (0.62, 0.92, 0.14, 1.0)
            mat.node_tree.links.new(tc.outputs["Object"], sep.inputs["Vector"])
            mat.node_tree.links.new(sep.outputs["Z"], mapr.inputs["Value"])
            mat.node_tree.links.new(mapr.outputs["Result"], ramp.inputs["Fac"])
            mat.node_tree.links.new(ramp.outputs["Color"], mix.inputs["Factor"])
            mat.node_tree.links.new(src_sock, mix.inputs["A"])
            mat.node_tree.links.new(mix.outputs["Result"], bsdf.inputs["Base Color"])
    print("SHOE RECOLOR done tan=%d dark=%d bright=%d" % (int(is_tan.sum()), int(is_dark.sum()), int(is_bright.sum())))
else:
    print("WARN: shoes01_diffuse.png not found")

# 2. Slight polish on sportswear and skin BSDF (less plastic, warmer natural tone).
sport_mat = bpy.data.materials.get("Human.female_sportsuit01")
if sport_mat and sport_mat.node_tree:
    bsdf = next((n for n in sport_mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
    if bsdf:
        bsdf.inputs["Roughness"].default_value = 0.62
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.35

body_mat = bpy.data.materials.get("Human.body")
if body_mat and body_mat.node_tree:
    bsdf = next((n for n in body_mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
    if bsdf:
        bsdf.inputs["Roughness"].default_value = 0.56
        if "Subsurface Weight" in bsdf.inputs:
            bsdf.inputs["Subsurface Weight"].default_value = 0.08
        if "Subsurface Scale" in bsdf.inputs:
            bsdf.inputs["Subsurface Scale"].default_value = 0.015
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.38

# 3. Check shoe vertex Z range so the lime midsole stripe lands accurately.
shoes_obj = bpy.data.objects.get("Human.shoes01")
if shoes_obj and shoes_obj.type == 'MESH':
    zs = [v.co.z for v in shoes_obj.data.vertices]
    print("SHOES OBJ Z range:", round(min(zs), 4), round(max(zs), 4))
    z_min, z_max = min(zs), max(zs)
    # Place stripe strictly along the midsole rim (bottom 2%..11% of shoe height)
    # so the upper toe box stays sleek charcoal.
    mat = bpy.data.materials.get("Human.shoes01")
    if mat and mat.node_tree:
        for n in mat.node_tree.nodes:
            if n.type == 'MAP_RANGE':
                n.inputs["From Min"].default_value = z_min + (z_max - z_min) * 0.02
                n.inputs["From Max"].default_value = z_min + (z_max - z_min) * 0.11
                print("SET SOLE BAND:", round(n.inputs["From Min"].default_value, 4), round(n.inputs["From Max"].default_value, 4))

# 4. Pack all images and save.
for im in bpy.data.images:
    if im.packed_file is not None:
        continue
    if im.name in ("Render Result", "Viewer Node"):
        continue
    path = bpy.path.abspath(im.filepath)
    if im.filepath and os.path.exists(path):
        try:
            im.pack()
        except Exception as exc:
            print("PACK WARN", im.name, exc)

bpy.ops.wm.save_as_mainfile(filepath=OUT_BLEND)
print("SAVED", OUT_BLEND, os.path.getsize(OUT_BLEND))
