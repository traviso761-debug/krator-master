# Build quality from the asset-pack review

The review of eight bought asset packs (`ASSET-PACK-NOTES.md`, "Ideas for Krator build quality", on branch
`claude/handoff-asset-packs-review-42d97e`) proposed 19 ways to catch defects in our own builds early. The owner asked for
the first wave on 2026-12-15. **Licence rule:** we take ideas from the packs, never files. Nothing of theirs is in the repo.

## Wave 1: done

Each check is ratcheted (`tools/ratchet.py`): today's findings are recorded and pass, and a new finding fails. Each check
has tests in `tools/tests/test_build_checks.py` (37 checks), and `tools/test_all.py` runs all of them.

| Idea | Check | Baseline | Runs in |
|---|---|---|---|
| 1, GLB read-back lint | `tools/glb_readback.py`: every written GLB is read back with `tools/glb_lint.py` in the game's profile. It checks one scene, a wrapper name that clashes with a top node, reach, mesh, material, a normal slot holding a real normal map, an untextured material having a colour, a dead colour bake, an image embedded twice, every `lib` resolving, and a socket written as a skin joint | `tools/glb_readback_baseline.json` | `kit_pack.py --export-glb`, `vehicles_pack.py --export-glb`, `test_all` |
| 3, pivots and footprints | `tools/check_pivots.py`: each kit piece's bounds, read from the GLB, against `w`, `d` and `h` in `kits/kits-manifest.json`. It checks that the base sits at 0, the footprint is centred, and how far the piece overhangs or rises past its size (in dm, so a fault cannot grow). A piece meant to reach below its floor declares it in `kits/below-floor.json` | `tools/check_pivots_baseline.json` | `kit_pack.py --export-glb` (the full kit), `test_all` |
| 15, material lint | `tools/check_materials.py`: the library records (`meta.json` `record`, which KMAT starts from) and every build's `materials.json` families. It flags half-metals, metal on non-metals, bare metals recorded dull, glossy or specular matte minerals, and sets missing from the library | `tools/check_materials_baseline.json` | `test_all` |
| 12, rendered z-fighting | `godot/tests/qa/zfight_run.gd`: a town's fixed cameras (`site_pois()` or `poi_list`) are rendered as three still frames and two frames with the camera moved 0.3 mm. It counts the pixels that flip, leaving out pixels that move by themselves, and writes `zfight.json` and a red flip mask for each view. `tools/check_zfight.py` is the ratchet: flips per 100k pixels, with GPU slack | `tools/check_zfight_baseline.json` | on demand, on the `rtx` lane |

What the baselines hold when written (2026-12-15):

- **Read-back:** 116 keys, re-based on the integration line's exports (`krator-stage8`, 98 kit GLBs and the vehicles).
  Most are a material written more than once *identically*: `kit_pack.py` does not share one material between pieces
  (beast-riders 328 copies, dalab 219, ancients 179). Two materials under one name that differ (one sided and double
  sided) are both needed and are not counted. A file the machine has no memory to read is reported "not checked",
  never a finding: the loader reads through a memory map (`glb.view`), and the pivot check reads the JSON chunk alone.
  There are also 59 sockets written as skin joints in 9 rigged fauna files, 29 `lib` names in `ringsea-pirates` and 27 in `yusar` that name no set, the slavic procedural `lib` in two Highlands kits, six kits whose colour bake is all white (arcoforte, beast-riders, korona, voth, voth-colony, voth-scrap), and spare materials and images, untextured primitives and primitives with no material in `rift_war_carts`.
- **Pivots:** re-based on the integration line's exports (4,041 keys there). The first count, on this worktree, was 4,070 keys: 3,516 bases, 2,182 overhangs, 1,574 off-centre and 868 over height. Most of the bases are
  deliberate footings or stilts. They belong in `kits/below-floor.json` as each kit is next touched.
- **Materials:** 597 keys: half-metals, sets owed (the Ring Sea pirates' set list), and glossy or specular minerals.

### The two findings checked in the game

**(a) Sockets as skin joints.** Godot makes every glTF skin joint a `Skeleton3D` bone. Measured in Godot 4.7.2
(`godot/tests/gltf_names_test.gd`): a joint that has a child node in the file gets a `BoneAttachment3D` named after it,
so `find_child("Socket_Halter")` still finds the donkey's halter. A joint with no child node in the file gets no node,
and `find_child` returns null. The read-back found it in 9 rigged fauna files: `Socket_Rider`, `Socket_Halter`, `Socket_LeadRope`,
`Socket_Handler`, `HitchSocket`, `Slot_Tack_AshNomad` and `Slot_Cage_CauldronWild`. `fauna_rigged.glb` alone has 11 of
them.

The new `godot/krator/gltf_names.gd` (`KratorGltfNames`) handles this. `socket(root, name)` returns the node when there
is one, and otherwise a `BoneAttachment3D` on the bone of that name. `caravan_spawner.gd` now finds `HitchSocket` and a
preset's `beast_hitch` through it. Before, a hitch written as a joint fell back to a guessed position.
`apply_slot_visibility` now also shows or folds away the tack weighted to a slot bone, by the bone's scale. Before, those
slots could not be hidden. `kmount.gd` reads no socket, because its saddles are measured numbers. The rigs' exporters
(`godot/tools/build_*_fauna_rigged.py` and the cluster builders) still write sockets as joints. Moving them to empties
under their bones is later work (idea 16).

**(b) The wrapper's name.** Godot names the scene root it wraps a glTF in after the glTF scene, or after the file when
the scene is unnamed. When that name is also a top node's, the wrapper is the one renamed: measured in Godot 4.7.2, a scene `box` over a
top node `box` reads as `box2[box]`, and an unnamed scene over a top node named as the file gives `<file>2[<file>]`.
The top node keeps its name. The read-back found one live case:
`cluster1_wagons.glb`, whose scene and top node were both `locus_naphtha_tank_wagon`. Its scene is renamed
`..._scene`, both in the file and in its exporter (`build_cluster1_stations_and_trailside.py`).

No code reads the wrapper's own name, and because the top node keeps its name, the top-node lookups held. They now go
through `KratorGltfNames.find_named` all the same. It also takes a top node renamed with a number of 2 or more, so the
lookups no longer depend on which of the two the reader renames:

- `caravan_spawner.gd` and `ride_cars.gd` (twice each)
- `sw_sim_layer.gd`
- `kcombat_stalker.gd`
- `ov_kit_piece.gd`
- `xa_scene_base.gd`

`godot/tests/gltf_names_test.gd` builds the clash cases and reads `fauna_rigged.glb`.

Not changed, for the same reason: several prototype dictionaries are keyed by a top child's name. They are in `korona/kr_region_look.gd`,
`krator/catch_bowl_network.gd`, `krator/item_catalog.gd`, `krator/ruin_props.gd`, `krator/trailside_setpieces.gd`,
`catch_twins_bowl/ctb_caravans_and_fauna.gd`, `oidong_highrift/oh_serene_fauna.gd`, `krator/kit_pbr_hydrator.gd` and
`clivobredos/cb_region_look.gd`. The read-back's scene rule now keeps the clash out of every exported kit and vehicle, so
these are safe while the rule holds.

## Wave 2: done (2026-12-16)

| Idea | What it is |
|---|---|
| 2, a per-piece manifest at export | `tools/glb_manifest.py`. After every `kit_pack.py --export-glb`, each prototype in `<kit>.glb.json` gains an `export` block measured from the written GLB: triangles, bounds, lowest point, materials by name, colliders (nodes Godot's importer turns into shapes by name) and clips. The kit gains `pieces`: registered, written, `missing`, `unregistered`, and `partial` for a cut export. `python tools/glb_manifest.py [kit]` annotates sidecars exported before it. |
| 14, one registry per kit | The registry is the kit's entry in `kits/kits-manifest.json` (each piece's brief is its `name`, size and types) with its ceilings in `kits/piece-budgets.json`. `python tools/kit_status.py` prints one line a kit (registered, written, missing, unregistered, over class, pivot dm, read-back findings); `python tools/kit_status.py <kit>` lists every piece with its brief, class, triangles and materials against its ceiling. It fails nothing. |
| 10, budgets by class | `tools/check_piece_budgets.py`, hard like `check_budgets.py`, in `test_all` and after `--export-glb`. Classes come from the registry: prop 8,000 triangles and 8 materials, furniture 6,000 / 8, module (a modular menu entry) 25,000 / 24, works and building 60,000 / 32, landmark 250,000 / 64. A piece past its class needs an entry with a `why` and a `raised` date, and a raise needs a new `why`. |

What they found (2026-12-16):

- **154 pieces past their class**, written as entries at their measured size with a `why` saying they came before the
  budgets (133 buildings, 11 works, 7 props, 3 landmarks). The largest: Noah's Regret's arcology (841k triangles, a
  works by its type), the Ancient hexahedron arcology in the Screamers' kit (685k), Viridian's physic garden (587k)
  and the Palace of Kautoa in the Islanders' kit (460k). Each is to be cut, or given its real reason.
- **On the integration line, 46 registered pieces are not exported** (zeijani, among others) and 3 exported pieces are
  not registered (yuni). The status table names them.
- `check_pivots.py` still measures the GLB itself; it could read the `export` block now, but measuring is cheap (the
  JSON chunk only) and keeps it right for a sidecar exported before the block existed.

## Wave 3: done (2026-12-16)

| Idea | What it is |
|---|---|
| 4, a coplanar audit | `tools/check_coplanar.py`, ratcheted, in `test_all` and after a full `--export-glb` (which writes each piece's result into its sidecar as `export.coplanar`). It reads every piece's triangles (numpy over a memory map) and finds two faults. **parts**: faces of two different materials, facing the same way, in one plane (2 mm) and overlapping; a byte-identical copy of a material counts as the same one, and two materials that both blend write no depth and are skipped. **ground**: upward faces within 1.2 cm of y = 0, where the town draws its ground. Counts are areas in dm2; 98 kits take about four minutes. |
| 4, the seating rule | `PART_SEAT = 0.012` with `partSpan(y0, y1)` and `partLift(d)` in `core/engine/30-geo.js` and on `KMODHOUSE` (`core/modhouse/10-core-modhouse.js`): a wall goes 1.2 cm into its floor and ceiling, a layer stands 1.2 cm off its face, a floor stands 1.2 cm over its ground or goes into it. Defined, not yet applied: no piece moved, so no fingerprint changes. Each kit moves to it as the audit names its pieces. |
| 5, scene statistics | `godot/tests/qa/scene_stats_run.gd` (headless, on a lane) builds a town, waits for its tree to stop growing and writes `scene_stats.json`: placements by kind (a node with `krator_piece_record`, or a kit prototype's copy `<key>__v<n>`), mobile placements (rigged, or fauna, mechs, carts, boats, crowds: counted, never paired), lights, animated nodes, meshes, the builder's refusals (when its `stats` keeps one) and overlapping pairs: fixed placements whose turned footprints overlap by more than 0.5 m2 and that interpenetrate by more than 0.5 m in height. `tools/check_scene_stats.py` ratchets refusals and overlaps. |

What they found (2026-12-16):

- **Coplanar parts in 2,714 pieces (731,000 m2) and faces on the ground in 380 (154,000 m2)**, over 105 kits (this
  worktree's and the integration line's exports). The worst: the Screamers' hexahedron arcology (257,000 m2: concrete
  flush on its slabs and soffits), Voth's canton port (83,000) and palace (27,000), the Ancient Port's pier lying on the
  ground (36,000), the Ancients' datacenter (32,000) and the Qiblai temple mountain (28,000). Yuni's library has
  331 m2 of mosaic flush on adobe. These are geometric findings; the render check (idea 12) has confirmed only Airuna so
  far.
- **Scene statistics for four towns:** Skywatch 434 placements of 102 kinds and 34 overlapping pairs (houses through its
  inns, tavern and court; the orrery rotunda and library against the mesa's bounds, which hold courts a box cannot tell
  from walls); Mav's Refuge 483 and Girder 324 placements, none overlapping; Airuna 9, because its builder marks few
  pieces. The files are in the session notes folder (`scene-stats-2026-12-16`). No builder keeps a refusal count yet.
- Airuna's second run crashed on quitting (exit 139) after writing its file; its first quit cleanly. Not looked into.

## Wave 4: done (2026-12-16): waves 1 to 3 finished

| Item | What changed |
|---|---|
| Read-back of props and stations | `tools/glb_readback.py --props --stations`, and in its default run (`test_all`): the 503 committed GLBs in `godot/data/props` and `godot/data/stations`, written by the `godot/tools/build_*.py` scripts. 517 findings in 489 keys, baselined: 405 a top node named as its file (Godot renames one `<name>2`), 66 samplers the scene never reaches, 12 images embedded twice in one file (the trade cargo's `cultural_packaging_kit`: the Eternian e1 sets), and normal maps whose blue channel is near 0 (`mat_coopered`, `mat_verdigris_glaze`: a two-channel map in the normal slot) in 11 files: Xanadu's gold and guild stations and three bandits' trailside kits. |
| Deliberate footings declared | 1,528 pieces moved from the pivot baseline into `kits/below-floor.json` (4,220 keys to 2,692): 1,370 that go 1.5 m or less into their ground and less than half their height, and every sunk piece of three kits whose sources draw a root-skirt (Dzagh-Vardzi `dvRootSkirt`, Yonni `ynRootSkirt`, Molu-Che's 7 m loess skirt). The 302 base keys left (the Ancient Port's 24 m quays, Xanadu-Atitlan, Islanders, Zeijani and others) wait for someone to read their sources. `check_pivots` now measures `h` over the floor, so a declared footing does not count as height. |
| Z-fighting on 21 towns | `zfight_run.gd` on the `rtx` lane for Skywatch, Girder, Mav's Refuge and the 18 other Esper-composition towns: 159 views baselined (`tools/check_zfight_baseline.json`). Worst views, in flips per 100k pixels: Erewhon's waterfront 860 (speckle over the near ground) and caravan halt 361, Mav's Refuge's silk loft 315 (the dye vats' liquid lies flush on the vat tops), Deep Ward's ward ring 204, Skywatch's grand library 165, Oidong's valley view 125. The best: Airuna, Kallpamarca, Qoripata, Nurzkeita, all 10 or under. Masks in the session notes folder (`zfight-towns-2026-12-16`). |
| Airuna's gable | Not two surfaces: the Hill Talei mural packed its codes into UV.x (up to ~32,000), and at that size the interpolated coordinate moved ~1 cm on the wall under a 0.3 mm camera move, so the pattern crawled. The codes now ride in UV2 (`KBuild` writes UV2 when a UV function returns a Vector4; `ht_painted_stone.gdshader` reads it). The hero stations view fell from 251 to 5, the baserri lanes from 182 to 5. `airuna_test` checks the UV stays small. |

## Arena seats, sight lines and walking (pack lessons job A, ideas 33 and 34): done (2026-12-17)

`tools/check_sightlines.py` (ratcheted, in `test_all.py`; pieces listed in `kits/sightlines.json`) reads a place people
watch from in its kit GLB:
- **Sight:** it walks eight lines out from the stage. A place is a flat spot with 1.5 m of headroom. From an eye 1.2 m up it
  casts to three chest-height points over the stage. Glass and netting count as clear.
- **Walk:** a 0.2 m grid of floors with 1.7 m clear over them, from the street outside, in 0.45 m steps (KWALK's), with doors
  open.
- **Fails:** a piece fails when fewer than half its places see, or fewer than 90% are walked to.
- **Seats from your own scene:** `seats_see(tris, clear, seats, stage, stage_r)` checks a seat list.
- **voth_bldg_arena:**
  - Was 25 of 585 places seeing, and none reached. The four tiers that stepped inwards became 21 rows rising outwards,
    0.45 m each, behind a 1.6 m podium.
  - Four stairs climb the outside of the wall from beside the pavilions to a promenade on the wall top. Eight aisles have
    a half-step per row.
  - Now 106 of 106 see and are walked to.
- **iz_anc_arena:**
  - Was 0 of 148 seeing. Each tier now rises at its outer edge instead of its inner, in both 77z copies.
  - `78u`'s aisles follow the tiers: 8 steps from the floor, then at each tier a landing at its seats and nine steps up its rise (the owner: "a landing at each level").
  - The pack builds it as the city does: at 0.82 scale (the scale its ring of bays and aisles are drawn at), and hollow
    (`IZS_HOLLOW.arena`, declared inside the bundle's closure: its `globalThis` is a proxy).
  - Now 54 of 54 see and are walked to.
- **Recorded in the baseline as they are:** the Molu-Che council pit, Yonni's ring court and the Ys amphitriton are blind.
  Some other pieces have no way in from the street (their counts are in `tools/check_sightlines_baseline.json`).

## Later: the rest of the ideas

1. **Idea 16, sockets on the rigs.** Write sockets as empties under their bones in the fauna and mech exporters, list
   them per animal and per mech, and add `_Root` twins of the walk clips plus a hit and a death clip. The read-back's
   joint rule then shrinks to nothing.
2. **Idea 6, collision in the file.** `kit_pack.py` writes a box or hull per piece as nodes that Godot's importer turns
   into colliders by name, so the game stops building shapes at run time.
3. **Idea 7, textures the standard way.** Export `extras.uvMetres` as `KHR_texture_transform`, and for a pack resolve
   `extras.lib` to real maps. `kit_pbr_hydrator.gd` stays for the game.
4. **Idea 8, shared textures in a pack.** `.gltf` with one `Textures/` folder, or one GLB per kit.
5. **Idea 9, Godot-driven motion baked into clips** for packs: stations and doors as rigid bones with a fixed clip
    vocabulary, first and last frames equal.
6. **Idea 17, palettes and wear as data** for mechs and vehicles: one wear mask and one wear value, liveries as swaps.
    The four ruin states are the first use.
7. **Idea 18, grades of one slot.** A pack's listing shows every `core/modhouse` slot at each wealth grade.
8. **Idea 11, a buyer's guide template** filled from idea 2's manifest, so the guide cannot disagree with the files.
9. **Idea 19, every number in a document comes from a file.** `make_index.py` and the README counts read one generated
    number. The catalog count currently appears as four different figures.
10. **Idea 13, a lead exemplar and per-part reports for fan-out kit work.** This is a workflow note for
    `.claude/skills/painting-to-3d-world` and `godot-worldbuilding`, and a `tools/new_build/` template.

**First z-fighting run** (2026-12-15, `rtx` lane, Airuna, 8 fixed cameras at 1280x720): 1 to 2,319 flipped pixels a
view. The two worst views are the Txalaparta and Burdinola hero stations (0.25%) and the baserri lanes (0.18%). On the
station's gable the flips follow its painted spiral pattern, which is a pattern layer fighting its wall. The baseline
holds those 7 views. The masks are in the session notes folder (`zfight-airuna-2026-12-15`). That checkout's library
textures were LFS pointers, so surfaces drew untextured. That does not change where two surfaces fight.

Small items for whoever touches these files next:

- Read the sources of the 302 sunk pieces still in the pivot baseline, and declare or fix each.
- The worst z-fighting views: Erewhon's near ground, Mav's Refuge's dye vats (lift the liquid under the rim), Deep Ward's
  ward ring and Skywatch's library. A texture coordinate as large as Airuna's mural had can look the same as two surfaces
  fighting: check a builder's UVs before moving geometry.
