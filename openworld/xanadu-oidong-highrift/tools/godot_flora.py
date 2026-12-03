#!/usr/bin/env python3
"""The Xanadu kit's flora library for Godot's native Erehwon (godot/erehwon_vale.tscn).

    KRATOR_GL=gpu python3 tools/harness.py lock -- python3 openworld/xanadu-oidong-highrift/tools/godot_flora.py

Writes godot/data/xanadu-flora/ from the built page (dist/xanadu-oidong-highrift.html, which carries core/export and core/world
94): every species of every kit the page grows (the Xanadu kit's, through XANADU_WORLD, and the Oidong kit's), each as hero
(lv 2), mid (lv 1) and sapling prototypes, plus the undergrowth clusters, one unit instance each at the origin:
  world.json, world.glb   the prototypes as krator-world items (KratorWorld.build reads them, as godot/oidong/ov_flora.gd does
                          openworld/oidong-highrift's library)
  protos.json             krator-flora-protos: each prototype's key, kit, species, name, variant, level, height and crown
  tex/                    the library packs the materials draw from
  meta.json               what was exported, from which page
The export is openworld/oidong-highrift/tools/godot_case.py's own (_export_flora_lib_async), pointed at this region's page.
The export needs the GPU (KRATOR_GL=gpu): under SwiftShader the page's start fails on a shader."""
import asyncio, importlib.util, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REGION_DIR = os.path.dirname(HERE)
ROOT = os.path.normpath(os.path.join(REGION_DIR, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools'))

PAGE = 'openworld/xanadu-oidong-highrift/dist/xanadu-oidong-highrift.html'
OUT = os.path.join(ROOT, 'godot', 'data', 'xanadu-flora')

_spec = importlib.util.spec_from_file_location(
    'ohr_godot_case', os.path.join(ROOT, 'openworld', 'oidong-highrift', 'tools', 'godot_case.py'))
GC = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(GC)


def main():
    if not os.path.isfile(os.path.join(ROOT, PAGE)):
        sys.exit('godot_flora: build the page first (python3 tools/build.py openworld/xanadu-oidong-highrift)')
    GC.PAGE = PAGE   # the export reads its page from the module's PAGE
    asyncio.run(GC._export_flora_lib_async(OUT))


if __name__ == '__main__':
    main()
