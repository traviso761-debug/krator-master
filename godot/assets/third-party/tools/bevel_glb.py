"""Blender (4.5, headless, autoexec off): a bevel on the hard edges of GLBs, in place.

    blender -b --factory-startup --disable-autoexec --python bevel_glb.py -- <pieces dir> [--only a,b] [--width 0.006] [--segments 1]

For a set that keeps its pack's own maps (`own_maps`), which the library shader's crease bevel cannot reach: the edges
are bevelled in the mesh. Edges sharper than 30 degrees only, the width clamped to 2 percent of a part's size so small
parts are not eaten, normals hardened. The UVs follow the bevel; the embedded maps are written back unchanged.
"""
import math
import os
import sys

import bpy

args = sys.argv[sys.argv.index("--") + 1:]
DIR = args[0]
WIDTH = float(args[args.index("--width") + 1]) if "--width" in args else 0.006
SEG = int(args[args.index("--segments") + 1]) if "--segments" in args else 1
ONLY = set(args[args.index("--only") + 1].split(",")) if "--only" in args else None

for f in sorted(os.listdir(DIR)):
    if not f.endswith(".glb") or (ONLY is not None and f[:-4] not in ONLY):
        continue
    p = os.path.join(DIR, f)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=p)
    n0 = n1 = 0
    for o in [o for o in bpy.context.scene.objects if o.type == "MESH"]:
        n0 += len(o.data.polygons)
        d = max(o.dimensions)
        m = o.modifiers.new("bevel", "BEVEL")
        m.width = min(WIDTH, d * 0.02) / max(max(o.scale), 1e-6)
        m.segments = SEG
        m.limit_method = "ANGLE"
        m.angle_limit = math.radians(30)
        m.use_clamp_overlap = True
        m.harden_normals = True
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier=m.name)
        n1 += len(o.data.polygons)
    bpy.ops.export_scene.gltf(filepath=p, export_format="GLB", export_image_format="AUTO", export_animations=False,
                              export_cameras=False, export_lights=False)
    print("BEVEL", f[:-4], n0, "->", n1)
