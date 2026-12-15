# tools/pack: asset packs from the game's own files

The pipeline of `ASSET-PACK-PLANS.md` section 1.2, as far as it is built (2026-12-15: pack 1, the trade goods, in
Godot's format). A pack is the game's GLBs renamed, pared and measured; nothing is modelled here. A pack is written
**outside the repo** and never committed. What stays in the repo is the binding list (`packs/<pack>/pieces.json`) and
these tools.

| File | What it does |
|---|---|
| `packs/<pack>/pieces.json` | the binding list: each source prop's pack id and category; `hold` (kept out, with the reason); `marks` (exported, with a drawn mark the owner is to rule on); the goods' pack names; the variant names |
| `krator_words.txt`, `words.py` | the words no shipped name may carry |
| `glb.py` | read, edit, prune and write binary glTF; bounds, counts, image headers (standard library only) |
| `export.py` | the pack's GLBs, `manifest.json`, `README.md`, `PIECES.md`, and `report.json` beside them (source to output: the one file that names Krator) |
| `../glb_lint.py` | reads every exported file back: container, scene, reach, names, mesh, material, image, pivot, sockets, budget, and the manifest against the files |
| `test_glb_lint.py` | a clean prop passes; 20 faults each fail under the check that names them |
| `sheet.py` | contact sheets of the base colour images, for reading stamped marks (needs Pillow) |
| `godot_check.py`, `engines/godot/check_pack.gd` | every file loaded by Godot's glTF reader and held against the manifest |
| `fingerprint.py` | the pack's private fingerprint registry (`packs/<pack>/fingerprints-<version>.json`, written by every export) and `match`, which reads a suspect GLB against it |
| `test_fingerprint.py` | a renamed copy and a rescaled, turned, mirrored, split and shuffled copy are found; another jar, a squashed jar and a plain box are not |

```
git lfs pull --include="godot/data/props/trade/*"
python tools/pack/export.py cargo --status
python tools/pack/export.py cargo --out <folder outside the repo>
python tools/glb_lint.py <folder>/Cargo --pack packs/cargo/pieces.json
python tools/pack/sheet.py <folder>/Cargo --out <folder>/sheets
python tools/harness.py lock --lane arc --stall 90 -- python tools/pack/godot_check.py <folder>/Cargo
python tools/pack/test_glb_lint.py
```

## What the exporter changes, and what it does not

It changes names and structure only. One root named as the file, at the origin; the mesh, materials and images named
from the pack id; the game's twin sockets (`Socket_Emblem` and `Socket_Emblem_Front`) under one name; whatever the scene
does not reach dropped. Vertices and images are copied byte for byte, so a mark painted into a texture is still there:
**names cannot find it, only eyes can.** Read `sheet.py`'s sheets after every export, and record what they show in the
binding list's `hold` or `marks`.

## The fingerprint registry

Evidence that a file found elsewhere is one of ours; it stops nobody, and it cannot tell a buyer from anyone else (that
is the sales list's job). Commit `packs/<pack>/fingerprints-<version>.json` with the release it describes: the commit
dates it. Never ship it. `python tools/pack/fingerprint.py match <file or folder>` answers in four strengths: the whole
file byte for byte; a mesh's vertex data byte for byte; a mesh's shape (what survives renaming, re-export, a uniform
rescale, right-angle turns, a mirror, split and reordered vertices); an image's look (what survives a resize and a
recompression).

Measured on pack 1, version 0.1.0 (2026-12-15): 201 of the 242 files have a mesh of 100 triangles or more, the least
a shape claim is made on (the other 41 are plain stack parts). No two different files of the pack are alike by shape.
25 props, each rescaled, turned, mirrored, split per triangle and shuffled, were all found. 26 models from four bought
packs gave no match. Shape marks do not survive a decimation, a remesh, a non-uniform scale or a mesh joined to
another; 35 of the 539 picture hashes belong to more than one prop (shared tile textures), so a picture alone names a
family, not a prop.

## Not built yet

FBX (wants Blender, which is not on this machine's PATH), collision meshes in the file (the manifest carries a box a
prop), LODs, textures shared between files, the scenes as instance lists, renders for a listing, a licence file, and
the Unity and Unreal import checks. A held prop is released by rebuilding it from its builder in `godot/tools/` with a
plain plaque, not by painting over its texture.
