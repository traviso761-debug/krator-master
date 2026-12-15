# Asset-pack notes (2026-12-15)

Notes from inspecting four bought packs, for `HANDOFF-ASSET-PACKS-2026-12-15.md`. Written from the files; nothing was
copied out of them, no script of theirs was run, and nothing of theirs is in the repo.

## What was inspected, and how

| Pack | Maker | Archive (in the owner's Downloads) |
|---|---|---|
| Aurelia, Ancient Rome | Sandial | `AncientRome_FBX_GLB.zip` |
| Duskvault Depths, dungeon | Sandial | `duskvault-depths-dungeon-mega-pack-prefabs-catalog.zip` |
| Meridian-9, cyberpunk city | Sandial | `CyberpunkCity_Pack_FBX_GLB_Prefabs.zip` |
| Maya Sacred Metropolis | V2KID | `maya-sacred-metropolis-fbx-glb.zip` |
| Sandial's sources for the three | Sandial | `AncientRome_Blender_Source.zip`, `duskvault-...-blender-source.zip`, `CyberpunkCity_Pack_Blender_Source_And_Scripts.zip`, `duskvault-...-glb-pack.zip` |
| Mecha Series 5, Crusher and Pillbox | V2KID | `Crusher-Pillbox-Mech-Pack-Godot.zip` |
| Tactical Cyber-Bots, 64 px | V2KID | `tactical-cyber-bots-px64-fbx-glb.zip`, `-godot-addon.zip`, `-starter-2-bots.zip` |
| Stylized Modular Stone Building Pack | Santucci Digital | `Stylized_Modular_Stone_Building_Pack.zip` |
| Egypt City (harbour structures) | 3D Tudor | `HarbourStructurePack.zip` (an Unreal 5.2 project), `Blender AssetRef.zip` |

C: was short of space, so every archive was listed in place and only manifests, guides, script text and 28 sample
models were extracted, to the session's scratch folder outside the repo. Each manifest was read whole; each sample
GLB's JSON and vertex data were read with a small reader written for the job. **Sandial's scripts were parsed for
their docstrings and function names, never run, and their bodies were not read**: only the Duskvault set (121 files),
the most developed of the three.

**Not done.** (1) No eye-level walk through a scene: the scene prefabs are FBX only. (2) The Egyptian set is Unreal
assets and one 413 MB `.blend`: it was read as a file listing only, no mesh was opened. (3) No `.blend` was opened.
(4) Nothing was rendered: the Godot 4.7.2 import of 13 samples ran headless (the section at the end).

## The four packs side by side

| | Aurelia | Duskvault | Meridian-9 | Maya (V2KID) |
|---|---|---|---|---|
| Assets | 159 in 12 categories | 347 in 21 | 356 in 21 | 38 in 4 families |
| Triangles, all assets | 267,844 | 307,150 | 444,064 | 124,188 |
| Triangles, median / largest | 944 / 17,724 | 600 / 8,694 | 646 / 15,738 | 1,912 / 22,136 |
| Kind of piece | 4 m modules, props, a few landmarks | 4 m modules, props | 4 m modules, props, 16 whole buildings | whole buildings up to 63 m across, 8 gate and wall pieces, 9 props and plants |
| Textures | 512 px, colour only | 512 px pixel art (16 texels a metre), colour only | 256 px, colour only | 17 sets at 1024 px: albedo, normal, height, roughness |
| Materials in the pack | 58 | 64 | 60 | 31 (22 textured, 9 flat colours) |
| Materials on one asset, median / most | 3 / 14 | 4 / 20 | 8 / 35 | 7 / 12 |
| Vertex colour | baked AO in `COLOR_0` | face shading (its guide; no single GLB to sample) | `COLOR_0` all white in the samples | none |
| Animated assets / clips | 20 / 43 | 115 / 198 | 91 / 144 | none |
| Collision shipped | one box, on 119 assets; FBX only | one box, on 217; FBX only | one box, on 223; FBX only | none: the manifest names a type (31 box, 7 trimesh) |
| Scenes (objects in them) | 6 (4,608) | 8 (6,413) | 8 (3,590) | 2, as lists of 38 and 25 instances |
| User guide | 77 lines | 174 lines | about the same size | 3 lines |
| Audit results shipped | yes (`scene_stats.json`) | yes | yes | no |

Sandial's manifests name the model that built each asset: Duskvault is 185 Claude Haiku, 151 Sonnet, 11 Opus, and its
guide credits Opus as lead (the kernel, the animation system, the standards, review). **His packs are made the way
Krator is.** What separates them from ours is the packaging and the audits, not the method.

## Sandial's packaging (the spec for our own packs)

- **Layout**: `fbx_individual/` and `glb_individual/` (one file an asset, at the origin), `Textures/` beside the FBX,
  `dioramas/<Pack>_<Scene>_Prefab.fbx` (one a scene), one `FullCatalog.fbx` and one `FullPack.glb` holding everything,
  four JSON files, one `README_USER_GUIDE.md`. The Duskvault download has no individual files although its guide lists
  them: the store page offers several downloads and this is the scenes-and-catalog one.
- **Names**: `<PREFIX>_<Group>_<Name>_<W>x<D>`, the suffix being the grid cells the piece is allotted in metres.
  Materials carry the same prefix, textures are `MAT_<material>.png`, collision is `UCX_<asset>_NN`, a rig is
  `<asset>_Rig`, a clip is `<AssetInCamelCase>_<Verb>`. Categories are numbered `01_` to `21_`.
- **`catalog_manifest.json`**: pack totals (assets, categories, materials, texture size, texel density, triangles,
  largest asset, animated assets, clips), a `registry_count` beside `asset_count` and a `missing` list (the export
  proves it wrote every registered asset), then per asset: category, triangles, vertices, size in metres, the local
  lowest point, materials, decal faces, collision boxes, the rig plan and the clips.
- **`animation_index.json`**: per animated asset its rig, bones, and each clip's length in frames, at 24 fps.
- **`scene_stats.json`**: objects per scene; from the scene placing pass, per scene, the objects, lights, lit props and
  animated props placed, the placements it refused, and how many pieces its overlap fix moved and how many pairs it
  left (always 0); then pack-wide lists that should be empty: z-fighting assets, bad pivots, assets over 15,000
  triangles, material faults, water faults, duplicate transforms.
- **The guide** (Duskvault's is the model): what the place is in one paragraph, a category table, the scenes with their
  object counts, scale and grid, a table of the height each class of piece is placed at, naming, then one section each
  for collision, animation, emissive and lights, transparency, vertex colour, with the exact setting to change in
  Unity, Unreal, Godot and Roblox; triangle budgets by class; the licence; credits with the AI disclosure.

## Sandial's pipeline, from the Duskvault scripts' own descriptions

- **One registry is the binding list**: every asset's name, builder tier, stage, triangle budget and a one-line brief,
  in a file with no Blender in it. A jobs tool splits it into one brief per subagent (Sonnet in chunks of 5 assets,
  Haiku in chunks of 8) and reports which assets are still missing.
- **A lead exemplar per category.** The lead session (Opus) writes the first few pieces of a category and, at the top
  of that file, the pattern the others copy: exact sizes, how far a raised detail sinks and stands proud, "never model
  what the texture shows". The part files (74 with the leads) are the subagents' and import one shared kernel of primitives
  and materials (the largest file by far).
- **One gateway to Blender**, under a file lock, with headless slots: several agents work at once and Blender runs one
  job at a time. The export runs headless so that a crashing exporter cannot take the live session down.
- **Each part file is validated alone** before it joins the kit: built into a private scene, checked against the
  registry (size against the name's suffix, coplanar overlaps, whether pieces that should chain really butt-join),
  review renders taken, and one line of JSON printed for the builder to act on.
- **Three z-fighting gates.** (1) Geometry: same-facing faces within a tolerance of one plane that overlap by more
  than a minimum area, inside each asset and between the objects of each scene. (2) A scene fix: the smaller object of
  each such pair is moved out along the shared normal, for up to eight rounds. (3) A render check: the camera is moved
  a fraction of a millimetre and the frame rendered again; flat surfaces whose pixels flip are z-fighting, and a shot
  passes under 0.05% flipped pixels. Gate 3 runs on every promo camera.
- **A material lint with rules learned from a review**: matte minerals (stone, plaster, tile, thatch, dirt) must be
  rough and barely specular, because stone at roughness 0.85 "glinted like wet stone under a low sun"; non-metals have
  no metallic; translucent materials are listed for a water check.
- **The steps are numbered and run in order by one script**: kit, scenes, audit and manifest, export, promo renders,
  asset close-ups, cover, trailer frames, then (outside Blender) posters, a trailer and a preview GIF, a labelled sheet
  per category, and the release folder with the cover, the banner, the guide and the zips split under 1 GB.
  **Every number on a poster or in the guide is read from the manifest and the scene statistics.**
- The trailer's music is synthesised by the script, so the pack carries no audio licence.
- Texture folders show the route: generated images, made seamless, aged, then reduced to the pixel look.
- The scripts cite a "module-asset-pack skill": he keeps his method in a skill, as Krator does.
- Aurelia's source is the earlier form (12 category files, one builder tier); Duskvault and Meridian-9 have the
  lead-and-parts split.

## Conventions, as the files show them

- **Pivot**: bottom centre holds in every sample (lowest vertex at 0, footprint centred). Deliberate exceptions are data:
  Duskvault records a lowest point below 0 for 28 pieces (pits, stairs down, a bridge).
- **The 4 m grid is an allotment, not a bound.** 19 of 347, 35 of 159 and 39 of 356 assets are larger than their name's
  cells (eaves, a podium corner at 4.25 m, a "1x1" pillar 1.6 m across). Only 45, 15 and 30 pieces are exactly 4.000 by
  4.000. Tiling rests on the floor and wall modules alone.
- **No coplanar faces by rule**: a wall module is 4.024 m tall and is placed 1.2 cm into the floor and the ceiling;
  layered parts keep 1.2 cm apart. The audit then reports 0.
- **UVs are in world units** and run outside 0..1, so one tileable texture serves every piece and continues across
  neighbours on the grid. Aurelia states 256 px a metre.
- **Collision is one bounding box an asset**, not convex hulls, and a quarter (Aurelia) to 37% of assets have none. It is in the FBX only: the
  GLB of the same wall has a single mesh node. The guide tells Godot users to rename or regenerate by hand.
- **Animation without material tricks**: a rigid armature, each part skinned whole to one bone (`Root`, `Body`, then
  `Door_L`, `Lid_01`, `Wheel_FL`, `Flicker_01`, `Chase_1`), clips in a fixed vocabulary (`Open`, `Close`, `OpenClose`
  at 37, 37 and 97 frames; `Lights` at 73; `Idle`, `Run`, `Drive`, `Sway`), first frame equal to the last. A flame or
  a window light goes dark by its bone scaling to 0.001, so it plays in any engine.

## Faults in the shipped files

Each is something a re-read of the exported file catches in seconds.

Sandial:
- Every Meridian-9 GLB sampled carries Blender's default `Cube` mesh and default `Material` in an extra scene. Every
  Sandial GLB sampled has two or three scenes, and its mesh is named `<asset>.002`.
- Meridian-9's and Duskvault's `COLOR_0` is 1.0 on every vertex of every sample and a `COLOR_1` is present: the baked
  shading landed in the second colour set, which engines ignore, so the face shading Duskvault's guide documents does
  not arrive through its GLBs. Aurelia's `COLOR_0` holds real values. None of his audits reads an exported file back.
- Each individual GLB embeds a full copy of every texture it uses: an 84-triangle wall is 679 KB, 98% of it texture,
  and Aurelia's 159 GLBs are 260 MB against 52 MB for the same assets in one file.
- Every material is double-sided, colour only (no normal or roughness map), one draw call each: the 26 m hotel is one
  skinned mesh with 30 materials, skinned so that its window lights can blink.
- The audit reports its own budget breaches and ships anyway (`over_15k_tris` lists one Aurelia and two Meridian-9
  assets; one Meridian-9 scene has a refused placement), and the guide's "landmarks 10k" sits beside a 17,724 arch.

V2KID:
- **The normal slot of every textured material points at the height map.** The proper `_normal.png` files are in
  `Textures/` and are used by nothing.
- The leaf materials sampled (fern, vine, palm) have no colour in the GLB: the manifest gives the fern a green, the
  file gives it none, so plants arrive white. The flat door-shadow material kept its colour, so it is the leaves' own fault.
- The FBX sampled holds material names and no texture links: 64 maps to wire by hand, with a three-line guide.
- Tiling is the standard `KHR_texture_transform` on UVs in 4 m units, but by the file's numbers the scale is 1 over the
  tile size where it should be 4 over it: the curtain wall's limestone repeats about every 18 m, not the manifest's
  4.5 m, which is about 57 px a metre from a 1024 px map. To confirm in a render.
- `modular_snap` is true on 22 of 38 pieces, among them houses 12.846 by 9.774 m. There is no grid.
- Meshes keep internal part names (`HD_TaludBlock.001` is the house and the wall alike); 38 GLBs are 286 MB.

## Four more packs

**V2KID, Mecha Series 5 (two rigged mechs, Godot download).** 6,860 and 7,940 triangles, 30 and 26 bones, rigid
skinning, 19 and 18 clips at 60 fps. The best-documented pack of the lot, and the opposite of his Maya kit's three lines.
- One download per engine: Blender sources, a Unity package with prefabs, a Godot folder with a scene per palette; the
  guide names the engine versions it was built and tested in.
- **Recolour is a texture swap**: four palettes on one UV layout, plus a glow mask and a weather mask (dirt, chipped
  paint and dust in the three channels) driving one slider on a toon shader shared by the whole series. Plain lit
  materials ship beside the toon ones.
- **Sockets are named bones** (`Weapon_Mount.R`, `Muzzle_AA`, `Exhaust_Out.L`), listed in the guide per mech.
- **Root-motion twins of the locomotion clips** (`Walk` and `Walk_Root`), and a combat vocabulary beyond idle and
  walk: hit, die, scan, strafe, turn, four fire clips.
- The outline is an inverted hull on smoothed normals kept in a second UV set.
- Fault: each palette's Godot scene holds its own copy of the eight meshes, the skin and all the clips as text (2 to
  2.6 MB a scene, ten scenes), where one scene with a material override would do.

**V2KID, Tactical Cyber-Bots (16 rigged bots).** 916 and 1,536 triangles and 13 and 24 bones in the two sampled, with anatomical leg names
(`Leg_BL_Coxa`, `Femur`, `Tibia`), four clips each at 30 fps (`Idle`, `Walk`, `Attack`, `Death`), three 64 px
skins on one UV layout, 130 to 310 KB a GLB. Five families: bipeds, wheels and tracks, drones, crawlers, emplacements.
A free two-bot starter sells the full set, and a Godot addon ships prefabs and a demo scene. Fault: the GLBs carry no
material and no texture, so a bot dragged into any engine is untextured until a skin is assigned by hand.

**Santucci Digital, Stylized Modular Stone Building Pack.** 75 pieces, 52 to 580 triangles, 18,796 in all.
- **One 512 px palette atlas and one material for the whole pack** (a 13 KB colour map and a packed
  occlusion-roughness-metal map): a GLB is 25 to 55 KB, and the pack is one draw call a piece.
- **Every piece in three grades**: Crude, Refined, Ornate (8 walls, 5 roofs, 3 foundations of each), the same slots at
  three levels of wealth.
- Pivot at the bottom corner, not the centre, on a 4 m grid. FBX, OBJ, GLB and a Unity package with a build report.
- A plain one-page guide with a full asset list and an honest line that no collision is included.
- Faults: the material is named `Material` and the meshes `Plane.003`, `Cube.012`; the crude wall is 4.044 m on a 4 m
  grid and starts 9.5 cm below its floor.

**3D Tudor, Egypt City.** 199 static meshes in 21 catalogs (walls, arches, balconies, roofs, docks, boats, stairs),
as an Unreal 5.2 project and a Blender asset library. 134 textures take 317 MB against 33 MB of meshes: one master
material with 23 instances, a texture set per category. Hand-modelled, conventional, heavy. Its note says the
assembled city in the promotional art is not included, and that imports "may require material, collision, scale and
LOD setup". Read as a listing only.

## Compare and contrast

- **Three ways to texture a kit, and what each costs.** One palette atlas for everything (Santucci, the cyber-bots,
  the mechs): tiny files, one draw call, recolour by swapping a texture, no surface detail. Tileable sets in world
  units (Sandial, V2KID's Maya, Krator): detail at any size, a draw call a material. A baked set per category
  (3D Tudor): the best surfaces, ten times the disk, no reuse.
- **Who documents and who does not is not a matter of skill.** V2KID's mech guide is the best here and his Maya guide
  the worst. Sandial's guides come out of a script that reads the manifest, so they are the same every time.
- **Sandial sells breadth and a system**: hundreds of small pieces that snap, move and light up, with a guide that
  answers each engine's first question and a file of audit results. Up close each piece is plain: 256 to 512 px colour
  maps, no normal maps, a box for collision.
- **V2KID sells a few hero buildings with better surfaces**: 1K PBR sets on world-sized tiling, materials declared as
  records (texture set, tile size in metres, roughness, metal, tint), scenes declared as instance lists with cameras
  and fire points. That is the better idea and the worse execution: the files were never read back, so the normal
  maps, the leaf colours and the FBX textures are all broken on arrival.
- **Krator's material is V2KID's kind** (whole buildings, a 1K PBR library, UVs in metres, materials as records) and
  already ahead of both on merging by material. What it lacks is Sandial's kind: the manifest, the guide, collision
  and textures that arrive with the file, and proof printed beside the pack. A Krator pack that is V2KID's content
  with Sandial's packaging, and neither one's faults, has no like among these four.
- Sandial and the Maya kit ship only loop clips on props, or nothing: no character, no creature, no LOD.
- **Krator's mechs against V2KID's.** `kits/mechs` has 31 skinned walkers with leg IK and planted feet against his two
  mechs and sixteen bots, and is ahead on motion. His are ahead as products: named socket bones, root-motion twins,
  a hit and a death clip, palettes and weathering as texture swaps, and a ready scene per engine.
- None of the seven packs read ships an LOD (the Egyptian set's note says LODs may need setting up), and only Sandial
  ships collision, as boxes, in FBX.

## Ideas for Krator build quality

1. **Read every exported GLB back and lint it.** A new `tools/glb_lint.py`, run by `tools/kit_pack.py --export-glb`
   and `tools/vehicles_pack.py`, ratcheted in `tools/ratchet.py`: one scene; no node, mesh or material the exporter
   did not name; a normal slot holds a normal map (its mean colour is blue), never a height map; an untextured
   material has a colour; `COLOR_0` is not constant where a bake was asked for; no image embedded twice; every
   `extras.lib` resolves to a set that exists. Every fault above is one of these.
2. **A per-piece manifest written at export.** `kit_pack.py` already writes a `.glb.json` beside each kit with
   per-surface triangles, build phases, family and library set; `kits/kits-manifest.json` has width, depth, height,
   variants, family and wealth. Add per piece the triangles, the bounds as exported, the lowest point, the materials,
   collision shapes and clips, and a `registered` against `written` count with a `missing` list.
3. **Check the pivot and the footprint.** Assert each exported piece's bounds against its `w`, `d`, `h` in
   `kits/kits-manifest.json`: base at 0, footprint centred, overhang beyond the stated footprint recorded as a number.
   A piece meant to reach below its floor declares it, as Duskvault's pits do. A ratcheted check beside
   `tools/check_assembly.py`.
4. **A coplanar audit on every kit, with its result written down.** `kits/mechs/verify.py` has one, and `kit_pack.py`
   removes coplanar duplicates inside a part (`_dedupePartCoplanar`); nothing audits across the parts of a building or
   between a building and its ground. Write the flagged list into the `.glb.json` and ratchet it down. The 1.2 cm
   seating rule (a wall goes into its floor, it does not rest on it) belongs in `core/engine` and `core/modhouse`.
5. **Scene statistics for every town.** From `core/tags` and the Godot town builders, a `scene_stats.json` a
   settlement: objects placed by kind, lights, animated props, placements refused, overlapping pairs left, with the
   last two asserted empty. `tools/asbuilt` reads interiors back already; this is the same idea for the whole site.
6. **Collision in the file.** One box an asset is all Sandial ships. `kit_pack.py` can write a box or a hull per piece
   as nodes Godot's importer turns into collision by name, so a piece collides in any engine and the game stops
   building shapes at run time.
7. **Tiling and textures the standard way, for every engine.** Export `extras.uvMetres` as `KHR_texture_transform`
   and, for a pack, resolve `extras.lib` to real maps; `godot/krator/kit_pbr_hydrator.gd` stays for the game. V2KID
   shows the form, and his scale error is a case for the lint in idea 1.
8. **Share textures between the files of a pack.** GLB with embedded maps costs five times the disk on Aurelia. A pack
   wants `.gltf` with one `Textures/` folder, or one GLB a kit, which is what `kit_pack.py` writes now.
9. **Bake Godot-driven motion into clips.** The animated stations move through `godot/krator/hero_station_rig.gd`
   and doors are opened by code: outside Krator they are still. A pack export bakes each to rigid bones with a fixed
   clip vocabulary and equal first and last frames, and a lamp that dims by a bone's scale.
10. **Budgets by class, reported per piece.** `tools/check_budgets.py` is hard on pages; add triangle and material
    count budgets by piece class (module, prop, furniture, landmark, whole building) to the manifest of idea 2. Sandial
    prints his breaches and ships them: ours should fail.
11. **A guide template.** `tools/package_itch_demo.py` packages a game demo with a player's README; an asset pack needs a buyer's guide. A template with
    Duskvault's sections, filled from the manifest (counts, categories, scenes, placement heights, clips), so the guide
    cannot disagree with the files as Aurelia's budget line does.

12. **A render-level z-fighting check in Godot.** Render a view twice with the camera moved a fraction of a
    millimetre and count the pixels that flip on flat surfaces. It needs no knowledge of the geometry, so it covers
    what a mesh audit skips: kit pieces against terrain, decals, water, interiors. A mode of the Godot shot tests
    (`godot/tests/`) and of `tools/harness.py`'s `smoke`, run on each town's fixed cameras.
13. **A lead exemplar and a per-part report for fan-out work.** When a kit is built by subagents, the lead writes the
    first pieces and the category's rules at the top of the file the others copy, and each part is checked alone with
    a one-line machine-readable result. `tools/new_build/` is where a kit's starting files live; the workflow belongs
    in `.claude/skills/painting-to-3d-world` and `godot-worldbuilding`.
14. **One registry a kit, with the budget and the brief on each piece**, and a status command that lists what is
    still missing. `kits/kits-manifest.json` is written after the fact; a kit's plan (`PLAN.md`) is prose. The
    registry is the plan in a form `tools/kit_pack.py` can check the export against (idea 2's `missing` list).
15. **A material lint on the library records.** Matte minerals rough and barely specular, non-metals with no metallic,
    metals fully so: a check over `core/materials/record/` (`KMAT`) and each build's `materials.json`, ratcheted.
16. **Sockets, root-motion twins and reaction clips on the mechs.** `kits/mechs` (`API.md`): name the attachment bones
    and list them per mech, add `_Root` twins of the walk clips for engines that drive motion from the clip, and a
    hit and a death clip beside idle, walk and attack.
17. **Palettes and wear as data on one UV layout.** For mechs and vehicles (`kits/mechs`, `kits/motor-vehicles`,
    `tools/vehicles_pack.py`): a mask texture for dirt, chipped paint and dust with one wear value, and cultures'
    liveries as swaps, in place of a texture set per state. The vehicles' four ruin states are the first use.
18. **Grades of one slot.** Santucci's Crude, Refined and Ornate are Krator's `wealth` made visible in the name and
    the asset list. `core/modhouse` parts already vary by style: a pack's listing should show every slot at each grade.
19. **Every number in a document comes from a file.** The guide, the store page and any poster read the manifest and
    the scene statistics. The catalog's count stands at four different figures in four of our documents (the
    hand-off's open discrepancy): `tools/make_index.py` and the README counts should read one generated number.

## Corrections to the hand-off

- Its repo counts hold at this commit: 104 kits and 3,743 pieces, 266 trade GLBs, 1,850 botany entries, 1,689 texture
  sets, 36 CMU clips, no top-level licence file, no FBX exporter, no collision or LOD in `kit_pack.py`. The audio
  count (489 of 1,216) was not rechecked.
- "Each ships its Blender Python generation scripts": true, as a separate source download per pack (121, 81 and 48
  scripts), since downloaded and read by docstring.
- "0 flagged assets" is true of his audits and they are real (three gates), but they check the Blender scene, not the
  exported files, which is where his faults are.
- "`UCX_` convex collision hulls": one box an asset at most, in the FBX only.
- "A per-piece manifest written at export" half exists: the `.glb.json` sidecar (idea 2).
- Sandial's licence, in his guide: use in any number of games and films; no resale or redistribution of the raw
  files, alone or in another pack. V2KID's is the same in two lines.

## Godot 4.7.2 import of the samples

Run 2026-12-15 on the `arc` lane, headless, default import settings: 13 GLBs (six of Aurelia, three of the Cyber set,
four of the Maya kit) imported, then each loaded and walked by a script. Nothing was rendered, so none of this judges
looks. All 13 imported with no error or warning.

**Sandial (nine samples).**
- A static prop is a `Node3D` root and one `MeshInstance3D`. An animated one (chest, door, cart, rotating sign, the
  hotel's lights) is a root, a `Skeleton3D` of 3 to 6 bones, one skinned mesh and an `AnimationPlayer`: the rigid-bone
  scheme read from the files is what Godot builds.
- **Every clip arrives with looping off and no autoplay**, the idle and drive loops included. A Godot buyer sets the
  loop by hand, clip by clip. The guide does not say so.
- Each clip is a whole number of seconds and one frame more (1.542, 2.042, 4.042, 8.042 s at 24 frames a second).
- Materials: a 512 px base colour, roughness and metalness as plain numbers, **no normal map on any surface**.
- Every surface has vertex colours, and Godot turns "vertex colour as albedo" on for every surface read except the
  first of each mesh (true of all nine; the first four surfaces of each were read). Aurelia's colours are real greys
  (39 values on the stucco wall), so one material of each prop is shaded differently from the rest as imported. The
  Cyber set's are white, so nothing shows. Why the first surface differs was not looked into.
- The hotel is one mesh of 30 surfaces: 30 draw calls for one building. The pool is a plane with no height, its water
  at 0.85 alpha, imported with the depth pre-pass transparency mode.
- No collision of any kind, as the files said.

**The Maya kit (four samples).**
- One `MeshInstance3D` a piece, no skeleton. Base colour and normal at 1024 px.
- Godot honours the texture transform (`uv1_scale` 0.208 to 0.417), so the repeat read from the file is the repeat
  drawn: about 19 m on the curtain wall (8.1 m wide, its UVs spanning 2, the scale 0.208).
- **The leaf materials (fern, vine, palm) arrive with no texture and a white colour**: white leaves, as read.

**For Krator.** Importing is a check of its own: three of these faults (loops off, the vertex-colour flag, the white
leaves) are invisible to a reader of the file's JSON until an engine's importer has had its say. Pack 1's first Godot
check found one of ours the same way: every file loaded with the right triangles, size, materials and sockets, under
a scene root called `<id>2`. Godot's reader wraps a glTF in a scene root named for the glTF scene (or for the file,
when the scene has no name or is called `Scene`) and puts the file's root under it; where the two names are the same
the wrapper gets a `2`. Four scene names were tried on one prop: only a scene named apart (`<id>_scene`) gives a
clean pair, wrapper `<id>_scene` over prop `<id>`. The exporter names it so, and `tools/glb_lint.py` fails the three
other cases (`tools/pack/godot_check.py`).
