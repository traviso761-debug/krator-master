# tools/pack: asset packs from the game's own files

The pipeline of `ASSET-PACK-PLANS.md` section 1.2, as far as it is built (2026-12-15: pack 1, the trade goods, and
the carriers of pack 2, in Godot's format). A pack is the game's GLBs renamed, pared and measured; nothing is modelled
here (one harness of pack 2 is refitted to other animals, below). A pack is written
**outside the repo** and never committed. What stays in the repo is the binding list (`packs/<pack>/pieces.json`) and
these tools.

| File | What it does |
|---|---|
| `packs/<pack>/pieces.json` | the binding list: each source prop's pack id and category; `hold` (kept out, with the reason); `marks` (exported, with a drawn mark the owner is to rule on); the goods' pack names; the variant names |
| `krator_words.txt`, `words.py` | the words no shipped name may carry |
| `glb.py` | read, edit, prune and write binary glTF; bounds, counts, image headers (standard library only) |
| `export.py` | the pack's GLBs, `manifest.json`, `README.md`, `PIECES.md`, and `report.json` beside them (source to output: the one file that names Krator) |
| `../glb_lint.py` | reads every exported file back: container, scene, reach, names, mesh, material, image, pivot, sockets, budget, the rig and clips of a pack that ships them, and the manifest against the files (clips, bones, load beds) |
| `test_glb_lint.py` | a clean prop and a clean rig pass; 38 faults each fail under the check that names them (among them a colour image with no normal map, and none with no ORM image); a side load's socket may lie out beside the animal, no further than half a metre (52 checks) |
| `sheet.py` | contact sheets of the base colour images, for reading stamped marks (needs Pillow) |
| `godot_check.py`, `engines/godot/check_pack.gd` | every file loaded by Godot's glTF reader and held against the manifest |
| `fingerprint.py` | the pack's private fingerprint registry (`packs/<pack>/fingerprints-<version>.json`, written by every export) and `match`, which reads a suspect GLB against it |
| `test_fingerprint.py` | a renamed copy and a rescaled, turned, mirrored, split and shuffled copy are found; another jar, a squashed jar and a plain box are not |
| `lfs.py` | a source's real bytes: the file itself, or the repository's LFS store when the worktree holds a pointer (no `git lfs pull`, no second copy on disk) |
| `export_rigs.py` | pack 2's exporter: one root of a collection GLB as one file, with its skeleton, clips, wheels and sockets; a body with one harness a file; load beds as sockets; `LOADS.md` and `loads.json` when the cargo pack is beside it |
| `loads.py` | the loading rule (the game's `_cargo_layout`: columns, rows and layers on a bed, cut at the carrier's mass) and the table of every cargo prop on every carrier |
| `finish.py` | the last step of both exporters: every image not a power of two resampled to the nearest one (within the pack's texture budget; a normal map renormalised), and a TANGENT on every primitive whose material has a normal map (from its UVs, the glTF sign convention) |
| `test_finish.py` | tangents on plain, mirrored, UV-less and tilted triangles; power-of-two sizing; a resampled GLB; idempotence |
| `carts.py` | bakes a cart the game draws from the material library (its vertex colours times a library detail map, `godot/krator/vehicles_loader.gd`) into ordinary textured materials, cuts its wheels out as `Wheel_*` nodes and places its hitch and bed |
| `tents.py` | bakes a building of a kit pack (`godot/data/kits/<kit>.glb` and its `.glb.json`, git-ignored: link them into the worktree) from the kit's own processed maps: one material a family, the vertex colour kept as COLOR_0 (glTF multiplies it in as the game's shader does), UVs as the game samples them, doors, hearths and lamps as sockets, the interior's box in the manifest |
| `camp.py` | a camp from a head count (standard library only; shipped in the pack as `Tools/camp_layout.py`): four styles, four formations (ring, horseshoe, rows, halt), records of piece, x, z and turn, audited for overlaps by exact turned boxes |
| `engines/godot/camp_layout.gd`, `engines/csharp/CampLayout.cs` | the camp rule in GDScript (with `place` and `place_scene`) and in C# 5 (with a small JSON reader), shipped in `Tools/` |
| `csharp_check.py`, `engines/csharp/CheckCamps.cs` | the shipped C# built (C# 5) and run on every camp of a pack, held against the files |
| `scenes.py` | pack 2's four scenes: camps dressed with gear, beasts and wagons, lights and cameras, audited for overlaps |
| `godot_shots.py`, `engines/godot/shot_scenes.gd` | each scene built in Godot with the shipped `place_scene` and shot from its cameras on the GPU (a window, not headless) |
| `test_camp.py` | the camp rule on a made-up manifest: the program for 12 and 120 heads, every style and formation placed with no overlap and its latrines and pickets within 25 m of a tent, the same camp twice, doors to the hearth, the rows' head at the far end, the audit catching an overlap (116 checks) |
| `preview.py` | a software render of each piece (side, top, quarter) with its sockets and load beds drawn, and `--load`: carriers drawn loaded by the rule. For reading a pack by eye without a GPU lane (needs Pillow) |

```
python tools/pack/export.py cargo --status
python tools/pack/export.py cargo --out <folder outside the repo>
python tools/glb_lint.py <folder>/Cargo --pack packs/cargo/pieces.json
python tools/pack/sheet.py <folder>/Cargo --out <folder>/sheets
python tools/harness.py lock --lane arc --stall 90 -- python tools/pack/godot_check.py <folder>/Cargo
python tools/pack/test_glb_lint.py

python tools/pack/export_rigs.py caravan --status
python tools/pack/export_rigs.py caravan --out <the same folder: Cargo beside it gives LOADS.md>
python tools/glb_lint.py <folder>/Caravan --pack packs/caravan/pieces.json
python tools/pack/preview.py <folder>/Caravan --out <folder>/caravan-preview
python tools/pack/preview.py <folder>/Caravan --out <folder>/caravan-preview --views quarter --load <folder>/Cargo=powder_keg,antiscurvy_chest
```

A source that is an LFS pointer is read from the store; if its object is not there the exporter stops with the
`git lfs fetch --include` line to run.

## What Godot does with a pack file (4.7.2, measured 2026-12-15)

- Its glTF reader wraps the file in a scene root named for the glTF **scene** (or for the file, when the scene has no
  name or is called `Scene`), with the file's root under it. If the two names clash the wrapper is called `<id>2`. So
  the exporters name the scene `<id>_scene`: the wrapper is `<id>_scene`, the prop `<id>`. The lint fails a scene
  named as its root, unnamed, or called `Scene`.
- An `AnimationPlayer` with the file's clips is a second child of the wrapper.
- **Every joint of a skin becomes a bone, and a bone is not a node.** The game's rigs list some sockets among their
  joints; Godot then gave no node for them (23 of pack 2's files). `export_rigs.py` takes a socket out of its skin
  (`unbone_sockets`), and the lint fails a `Socket_*` joint. A socket under a bone arrives as a `Node3D` under a
  `BoneAttachment3D`.
- Pack 1, version 0.1.0: 242 files load, each against its manifest (root, triangles, size, materials with base
  colour, normal and roughness, sockets): 0 failed. Headless: nothing was looked at.
- Pack 2, version 0.1.0: 54 files load, each against its manifest (the above, and bones, clips by name and length,
  parts, wheel pivots, every socket of every load bed): 0 failed, after 23 failed on the sockets above. Headless
  too: no clip was watched playing, and no load was seen on a bed in the engine.

## What the exporter changes, and what it does not

It changes names and structure only. One root named as the file, at the origin; the mesh, materials and images named
from the pack id; the game's twin sockets (`Socket_Emblem` and `Socket_Emblem_Front`) under one name; whatever the scene
does not reach dropped. Vertices and images are copied byte for byte, so a mark painted into a texture is still there:
**names cannot find it, only eyes can.** Read `sheet.py`'s sheets after every export, and record what they show in the
binding list's `hold` or `marks`.

## Pack 2's carriers (`export_rigs.py`, `packs/caravan/pieces.json`)

The sources are collections: one GLB holds 18 animals, each with its skeleton, clips and several harnesses that the
game shows one at a time. The binding list's `rigs` name each pack file as a root of a collection and the mesh nodes
it keeps (`parts`); every root and every mesh under a bound root must be bound, held with a reason, or dropped by a
pattern, or the export stops. What it does beyond pack 1's exporter:

- **Sockets by the pack's names** (`nodes`): `Socket_Hitch`, `Socket_Lead`, `Socket_Halter`, `Socket_Rider`, and
  wheels as `Wheel_*` nodes that turn about their own origin (the manifest lists each wheel's pivot and radius).
- **Load beds** (`load`): a socket at the middle of a bed's floor and, in the manifest, the bed's width, length and
  depth and the mass the carrier takes. A wagon's bed is measured from its drawn deck and side boards; an animal's is
  a `Socket_Load_Top` on its `Spine` bone, over the top of its harness (`over`), so a load rides the walk. The bed
  sizes on animals are the game's `PACK_BED`; the masses are the game's `pack_kg` where it has one, and marked
  "set for this pack" in the report where it has none (llama, pony, the three wagons).
- **`borrow`**: one harness refitted to another animal of the same file. The hill mule's empty pannier saddle is
  moved to each back's height, widened to each barrel (what hangs outside keeps its size), stretched by the two
  skeletons' pelvis-to-chest lengths and bound to the same-named bones. This is the one place a pack's vertices are
  not the game's: the report notes the factors a piece (width x0.98 to x1.78). Check each by eye on `preview.py`.
- **`redact`**: a cell of a shared atlas that carries writing is painted flat on export (base colour, normal,
  roughness), by source material and UV rectangle. Pack 2 has one: the sledge's sign plate and tally chart. The image
  is written again, so its bytes are not the game's.
- **`bake: "library"`** (`carts.py`): the game's plain carts (`carts-sleds.glb`) carry no images; the game shades them
  at run time with a library set per material family. The bake does that once: per family and colour an albedo
  (the library's detail map as `pack.py` tints it, times the vertex colour, both per `kits/catalog/tex/pack.json`),
  the family's normal map and an ORM image, all 512 px, and UVs scaled as the game scales them. The wheels are found
  by shape (a ring standing on the ground, off the centre line), cut out with the pieces inside them and named
  `Wheel_L`/`Wheel_R` or `Wheel_FL`..`Wheel_RR`; the hitch goes at the front of the body unless the binding gives it.
  Ten carts and sledges have beds this way; their masses are set for this pack (review). `drop_fams` takes a drawn
  load off (the farm cart's sacks, the open wagon's hood), `drop_nodes` a part (the camel cart's static camel).
- **Side loads** (`beside`): a pack saddle has `Socket_Load_Left` and `Socket_Load_Right` beside it as well as
  `Socket_Load_Top`; `strip_panniers` takes the saddle's own drawn boxes off so the goods hang in their place. The
  rule fills the side beds in turn, one unit each, before the top, so a load the mass cuts is still even.
- **`bake: "kit"`** (`tents.py`): the camp half's tents come from the tents kit's export (`godot/data/kits/tents.glb`,
  written by `tools/kit_pack.py`; hard-link it and its `.glb.json` from a checkout that has them). The game shades a
  kit building with the kit's processed maps (`kits/tents/tex/pack.json`) times the vertex colour
  (`godot/krator/multikit_city.gd`); the bake writes those maps into the file and keeps the vertex colour, so a glTF
  reader draws the same. Metre UVs are divided by the family's tile, other UVs turned over in v (the game's
  `flip_v`). A surface with no UVs (lamp glass) is box-projected. `fam_names` renames families whose keys carry a
  word of the world (the pattern sets). The kit's default doorway is a socket only where there is an interior.
  A family whose kit map is colour only takes the library set's normal and roughness, as the game does (the lint
  now fails a material with a colour image and no normal or ORM image). Each enclosed tent gets a canvas flap at
  each doorway (`Flap`, `Flap_2`..., in its main fabric): propped open at rest, with the clips `flap_close` and
  `flap_open` in the file; the door records name it.
- **Camp gear** (`kind: "prop"`, `bake: "library"`): 41 pieces from the catalog props' export
  (`godot/data/vehicles/catalog-props*.glb`, in LFS; the source's `only` lists the roots taken, so the other
  thousand are not listed as unbound). A prop gets no hitch and no wheel search, and keeps its colours as COLOR_0
  over one material a family (`vertex_colour`): the image is the detail map times g, the colour over g, g chosen so
  neither leaves 0..1. Split by colour, as the carts are, the same props took up to 23 materials.
- **Camps** (`camp.py`): written into `Camps/` with `CAMPS.md` and `Camps/styles.json` when the pack has tents; an
  overlap or a piece left out stops the export. The rule ships three times, as `Tools/camp_layout.py`,
  `Tools/camp_layout.gd` (`engines/godot/`) and `Tools/CampLayout.cs` (`engines/csharp/`, C# 5 and System only).
  `check_pack.gd` places every camp from Godot's own reading of the files (overlaps; each door faces the hearth or
  the road) and lays each out again with the shipped GDScript; `csharp_check.py` builds the C# with the compiler
  Windows ships (C# 5) and lays each out again. Both must match the files to 2 mm.
- **Scenes** (`scenes.py`): four camps dressed by rule (the common at the hearth, the well at the road's end or a
  parade ground at the head of the streets; gear by each tent's role; beasts at the picket rails; a herd downwind;
  wagons by the way in), with point lights at every hearth, lamp and fire and three cameras (eye level, wide,
  overview; each kept clear of every piece), into `Scenes/`. Every
  piece keeps 0.35 m from every other; `check_pack.gd` audits them from Godot's footprints. `godot_shots.py`
  (`engines/godot/shot_scenes.gd`) builds each in Godot with the shipped `place_scene` and shoots it on the GPU.
- **The loading rule** is the game's (`godot/krator/item_catalog.gd` `_cargo_layout`), restated in the pack's README
  so a buyer's code can lay goods without ours. `LOADS.md` is the proof: every cargo prop on every carrier.

With the camp half and its open issues worked (2026-12-15): 142 files, 309 MB, 709,552 triangles, 0 lint errors, 7
warnings (the four carts' material budget; the well head's 9 materials, over the gear's 8; the two wedge tents' gear
stands to one side, so their bounds are not centred). 37 tents, shelters and struck tents, 28 with an interior box
and a door flap at each of 31 doors; 41 pieces of camp gear; 48 camps and 4 scenes, 0 overlaps; the C# rule matches
all 48 camps. The tents kit export used is of 2026-12-08: the kit has gained a dress since (`b9aac529d`), not in it.

Before that, with the first camp half (2026-12-15): 101 files, 228 MB, 623,166 triangles, 0 lint errors, 6 warnings;
37 tents; 48 camps.

Measured on version 0.1.0 (2026-12-15, after the weak-areas pass): 64 files, 104 MB, 333,600 triangles (196 to
14,896 a file), 50 of them with clips, 0 lint errors; 4 warnings, each a baked cart or sledge with 5 or 6 materials
over the budget of 4. Every image a power of two, every normal-mapped mesh with tangents (the first count was 54
files and 115 warnings: 98 atlases not powers of two, 17 meshes with no tangents). 22 carriers have 40 beds: 3,106 of
the 3,806 carrier and prop pairs fit, and each of the 173 cargo props fits at least one carrier. Pack 1 after
`finish.py`: 242 files, 0 errors, 5 warnings (budget only; it had 71).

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
