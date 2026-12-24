# Hand-off for Gemini: carve the Twins' lava tubes into the open world, Route A first (2026-12-20)

The owner wants the underground parts of the Catch-Bowl Twins on the Godot open-world map (`godot/xanadu_open.tscn
--drawn`, the Xanadu sphere drawn at 1:20):
- the tubes, portals, skylights and halls of the Twins' caravan route, Route A (the Dark-Tube Road);
- then the region's two lava tubes as a whole, with their branches and caverns.

The owner already decided to build caverns rather than draw the route on the surface with closed doors. The quote,
2026-11-16, is in `openworld/xanadu-oidong-highrift/PLAN-TWINS-CROSSING.md` lines 142-163: *"Build open world caverns
now"*. That plan calls this step **W3**. Read its lines 20-30 and 60-70 first.

**Out of scope:**
- Route B, the Steaming-Stone Dash, is a surface trail.
- The stations above ground; `xanadu/xa_twins_sites.gd` already places all 21.
- The Ancients' dead Theodiga–Stair bore (`LORE.md` lines 107-111).
- Any change to the drawn ground itself: ground, pins and rows are proposals through the coordinator.

## What exists

### The plan (HTML biome, `biomes/twins/`)
- **Route A, the Dark-Tube Road** (`biomes/twins/PLAN.md` lines 162-180): four drained lava tubes and three open-air
  sprints. All points are 5.1 map px.

  | Leg | Kind | Points (px) | Notes |
  |---|---|---|---|
  | A1 | tube | 938,1496 → 952,1489 → 966,1479 → 978,1468 | the summit skylight well at 980,1467 |
  | Sprint 1 | open | → 982,1466 | |
  | A2 "Horn-Underpass" | tube | → 994,1467 → 1002,1469 | |
  | Sprint 2 | open | → 1006,1468 | |
  | A3 "Saddle Siphon" | tube, double-decked | → 1014,1464 → 1020,1461 | the Hall of the Tally-Marks (a cistern) at 1014,1464 |
  | Sprint 3 | open | → 1024,1459 | |
  | A4 "Stair Conduit" | tube | → 1038,1452 | ends at an 18 m basalt arch |

  - **The tubes:** 12-22 m wide, with 3.5 m chokes, and +8 to +16 °C warmer than outside.
  - **The south feeder:** `tube_xanadu_se_10`, 1010,1517 → 1028,1506 (PLAN.md line 180).
  - **The traps** (PLAN.md lines 226-238):
    - L1, the Red Cistern (992,1465): a decoy tube that ends at a 90 m lava sump.
    - L2, the Boiling Crucible (1035,1493): a 140 m funnel crater over a lava lake, fed from the upper branch of
      `tube_xanadu_se_10`.
- **The region's tubes** (`tools/scale-model/model/data/tubes.json`, lines 10-11):

  | Tube | Section | Depth | Length | Branches | Caverns |
  |---|---|---|---|---|---|
  | `tube_xanadu_nw_09` | 26 × 18 m | 60 m | 172 km | the Caravan Pyroduct (16 m), the NW-SE Saddle Fissure Dike Conduit | `cav_xanadu_nw_summit`, a skylight well at 980,1467 (210 × 145 × 52 m, 28 m skylight); `cav_alph_headwater` at 938,1496 |
  | `tube_xanadu_se_10` | 24 × 16 m | 42 m | 236 km | Bitta, Lasso | `cav_erebus_ice_field`, a bottle hall at 1042,1498 (190 × 125 × 40 m); `cav_bitta_spring` at 1078,1510; `cav_lasso_spring` at 1040,1566 |

  The records' keys are `id, name, width_m, height_m, depth_m, km, px, branches[], caverns[{id, kind, px, span_m,
  height_m, skylight_m, notes}]`.
- **How the HTML pages draw them:**
  - `stations/pyroduct/87-host-tube.js` builds tube A1 with KCAVERN (`core/terrain/39-core-cavern.js`):
    - the section is 18 × 13 m, with curb ledges 4 m up;
    - the skylight is a 26 m `C.shaft` with a `C.opening('well')` and a breakdown ramp of `C.monolith` tiers;
    - 900 m of A1 and 650 m of A2 are drawn, at a 1 m cell.
  - `stations/lavasump/87-host-sump.js` builds the decoy tube: 16 × 12 m, 620 m long at 6°, with a fork 400 m in and a
    guide's bench at +4 m. It uses a 1.5 m cell, and its hazards are `lavaLake`, `gasVent`, `crust` and `nightGas`.
  - The erebustwin station's steam caves are melted into the ice ("Subglacial Tube 10").
- **Life in the tubes** (PLAN.md lines 268-279; `src/50-biome-twins-species.js`):
  - nothing grows inside but cave lichen (Chrysothrix, 0-80 m in from an opening);
  - fumarole-ferns and steam-liverwort at the skylights;
  - Pyroduct Swifts and cave-crickets roost in `nw_09`;
  - `slot_glider`s in Route A's skylights (`biomes/FAUNA-CENSUS.md` lines 201, 680).

### The Godot open world
- **The relief:** `xanadu/xa_twins.gd` lays the Twins' range (`catch_bowl_relief.gd`) on `xa_region_ground` as the
  ground's first carve (`xa_region_ground.gd` `set_twins`, `_carve_h_world`).
  - It reads `godot/data/xanadu-sphere/biomes/twins.json` (frame "drawn metres east and south of px 960,1540", 16 m
    cells, and an inverse map `twins.inv.f32`).
  - Heights are drawn at `BASE + (h - BASE) / sqrt(K)`, with K = 20 and BASE = -520 (`xa_twins.gd` lines 21-29).
  - Underground routes are left out of the relief's keep (lines 232-234), so the range stands whole over Route A.
- **The stations:** `xanadu/xa_twins_sites.gd` places them with `TwStationLook`/`CtStationLook`.
  - `PAGE_GROUND` lays the page's own ground for choke-portal, first-breath, tally-hall and red-cistern.
  - **The Tally Hall's pieces already stand under the drawn ground**, inside where tube A1 should be, unseen. See
    `xanadu/TWINS-OPEN-WORLD.md` line 41 and `tw_station_look.gd` lines 615-660.
  - `xanadu_twins_test.gd`'s `SEAT_EXEMPT` lets them be under the ground.
- **The routes as data:** `godot/data/catch-bowl/meta.json` holds `twins.route_a` (kind "tube", `underground: true`,
  the 12 points above) and the stop `twins.hall` (`underground: true`). `catch_bowl_network.gd` draws underground routes
  only as dashed lines, hidden by default.
- **The compounds:** `godot/data/catch_bowl/twins_passes_compounds.glb`, written by
  `godot/tools/build_catch_twins_compounds.py`, has 14 roots, including:
  - `Twins_HallOfTallyMarksVault` (14 × 9 × 5.5 m);
  - `Twins_ChokeGaugeAndValePortal` (a 3.5 × 3.2 m opening);
  - `Twins_NorthBasaltArchMouth`;
  - `Twins_RockfallTimberGallery`.

  Use them for portals and halls before modelling anything new.
- **Nothing underground is drawn in the open world yet.**

### Machinery to reuse
- **`krator/kcavern.gd` (`KCavern`):** `build_from_files(json, datum_shift, rock_tex)` reads a baked `cavern.json` and
  `cavern.bin` as Surface-Nets chunks.
  - Its collision is Box and Cylinder shapes only, never trimesh (`_collide_tube`, `_hall`, `_shaft`, `_monolith`).
  - It has skylight and open-well cuts (`works.skylight`) and a headlamp (`update_lighting`). Its shader is
    `kcavern.gdshader`.
  - In use in `the_tubes.gd`, `tiguantin_viejo.gd`, `tiguantin/tv_archive.gd`, `loj_twenny/lt_hold.gd` and
    `hearths_gills/hg_crystal_caves.gd`.
- **Baking:** `godot/lizardmen/tools/bake_wr_g1_lizardmen.py` (`CAVERN_NODE_JS`) runs KCAVERN under node and exports a cavern.
  Copy that pattern for the tube bake.
- **Ground openings: the open world has none.**
  - `xa_region_ground`/`eh_region_ground` chunks use `HeightMapShape3D` with no holes and no collision cut.
  - The ground shader `esper/es_ground.gdshader` has one circular discard (`uniform vec3 skylight_hole`, lines 145 and
    302). The region ground's material doesn't set it.
  - The small-map grounds cut one hole for a single site, so they are not a model for many openings: see
    `es_ground.gd` lines 957-975 and `battered_port.gd` lines 240-243 with `bp_town.gd` `build_vault_hole_collision`.

### Skill guidance to read
- **`open-world-deployment` SKILL.md lines 30-34:** sited landforms are carved before `carve_rivers()`, and cave and
  tunnel portals are parented under the SceneAnchor (floating origin). `references/regional-biome-blueprints.md`
  lines 61-65 cover Catch and Twins.
- **`godot-worldbuilding` `references/pitfalls.md`:**
  - §41: Catch and Twins on the sphere. Line 363 is the cavern the station needs. It also covers the sqrt(K) needles
    and the test that hangs on quit.
  - §36: no trimesh colliders in the open world.
  - §5: one-sided concave walls.
- **`painting-to-3d-world` `references/stories-terrain-water.md` lines 138-142**, "A cavern in a heightfield world":
  keep the cavern's ground only inside its openings, and cut the rock mesh round each door and well yourself.

## How the tubes should go in

1. **One tube network record, generated, never hand-placed.** Write `godot/tools/build_twins_tubes.py`, which writes
   `godot/data/xanadu-sphere/tubes/twins-tubes.json`.
   - **Inputs:** `catch-bowl/meta.json` `route_a`, `tubes.json`, and the PLAN.md table above.
   - **Px to drawn metres:** take this from the same conversion `xa_twins_sites.gd` uses: `twins.json` `stations[*]` hold
     `{px, drawn}` pairs, and `xa_twins.gd` has `real_px` and the inverse map. Don't make up your own scale.
   - **Each leg** gets:
     - its centreline in drawn x, z;
     - its section (width, height, choke points);
     - its floor profile;
     - its portals, skylights and halls;
     - the station records it encloses.
2. **Full-size sections in a 1:20 world.** Towns and halls are drawn at 1:1, and the tubes must be walkable, so:
   - sections, chokes, ledges and halls are true size;
   - only the lengths follow the drawn map.

   Route A's waypoints span about 11 km of drawn ground. Say in your result what length each leg came to.
3. **The floor follows the drawn ground, not the plan's depth.**
   - Read the finished region ground, after the Twins relief and every carve, with `RegionSampler`/`height_at` along
     each centreline.
   - Set the tube roof at least `COVER` (start at 8 m) under it, at a lava-flow grade (2-6°, never over 10°).
   - **Where the ground falls away faster than the tube can follow, the tube comes out:** that is a portal, which is
     how the plan's sprints arise. Report every place where the drawn ground and the plan's sprints disagree.
     Don't move the ground.
4. **Bake each leg with KCAVERN; don't hand-model it.**
   - Bake each leg to its own `cavern.json`/`.bin` under `godot/data/xanadu-sphere/tubes/` at a 1 m cell (1.5 m for the
     decoy):
     - the tube (`C.build`);
     - curb ledges;
     - chokes;
     - skylight shafts with breakdown ramps;
     - the Hall of the Tally-Marks as a hall;
     - the A3 Saddle Siphon's upper deck as a second tube with a shaft between.
   - Load them with `KCavern.build_from_files` under the SceneAnchor.
   - Commit the baked files as the other caverns are: `data/lizardmen/tubes_cavern.bin` is 3.8 MB and
     `data/tiguantin-viejo/cavern.bin` 1.8 MB. If a leg's file passes about 10 MB, split the leg.
5. **Openings in the ground: portals first, holes only where there's no other way.**
   - **Portals** go into a slope as a trench: an `add_shape`/`town_cuts` notch down to the portal floor, so the
     heightfield never needs a hole. Frame the mouth with the compounds (`Twins_ChokeGaugeAndValePortal`,
     `Twins_NorthBasaltArchMouth`), with the rock mesh cut round the mouth.
   - **Skylights** need a real hole: a discard in the ground shader, and no ground collision inside the rim.
     - First, with a throwaway test, find out whether Godot 4.7.2's `HeightMapShape3D` takes NaN heights as holes.
     - If it does, put NaN under each skylight in the region ground's collision maps.
     - If it doesn't, leave the cells under a skylight out of that chunk's heightmap, and stand Box colliders round the
       rim.
   - Extend the ground shader's single `skylight_hole` to a short list of circles, at most 16 per chunk, set per
     chunk. The shader is shared with every region, so the default must change nothing anywhere else: prove that with
     a negative.
6. **Streaming:**
   - A leg builds on a worker when the eye comes within `mount_r` of any point of it, and drops past `drop_r`, like
     the town mounts.
   - Wire it into `xanadu_open.gd` exactly as Phēr is:
     - setup before the first chunks, with the portal notches added to `extra_cuts`;
     - the flora keep-out at portals and skylights;
     - the one-worker update chain;
     - the views (`_drawn_at`), one inside each tube and one at the summit skylight;
     - `mount_now`;
     - a `--no-twins-tubes` flag.
7. **Inside the tubes:**
   - **Light:** dark except at skylights and portals; `KCavern.update_lighting` gives the headlamp.
   - **Atmosphere:** no sky fog inside. Follow the sky-coupled rule, with no glow at night. The warmth is a figure for
     the sim later, not a look.
   - **Life:** lichen only 0-80 m from an opening, ferns and liverwort at skylights, and swift and cricket roosts in
     `nw_09`.
   - **Traps:** the Red Cistern's decoy ends at its sump, and its hazard is drawn but not yet run. That's step 4 below.
   - **Collision:** Box and Cylinder only (§36).

## The work, in order

1. **Read, then write a survey doc,** `godot/xanadu/TWINS-TUBES-SURVEY.md`:
   - each leg's drawn length, cover, grade and portal points;
   - where the drawn ground forces a portal the plan lacks, or buries a sprint;
   - where the Tally Hall stands.

   Take shots along the route from the RTX lane.
2. **Send the owner's questions** (step 6 of "How the tubes should go in" covers the wiring) **through the
   coordinator**, and carry on with the parts they don't block:
   - **The Tally Hall:** the plan puts it in A3 at 1014,1464 (as do `meta.json`'s `twins.hall` and
     `PLAN-TWINS-CROSSING.md` line 83). The station already placed stands in A1, near 979,1467, where the testbed export
     put it. Default: enclose it where it stands (its test asserts it) and propose the move.
   - **Any leg the drawn ground can't carry** at the cover and grade above.
3. **Route A, legs A1 to A4,** with their portals, the summit skylight, the Hall and the arch: baked, streamed and
   walkable. Done when a walker goes from the Vale portal to the basalt arch by tube and sprint without leaving the
   floor or passing through rock.
4. **The decoy and the south feeder:**
   - the Red Cistern's decoy tube to its sump;
   - `tube_xanadu_se_10`'s feeder from 1010,1517 to 1028,1506;
   - its upper branch to the Boiling Crucible.
5. **The region's tubes as a whole:**
   - `nw_09`'s and `se_10`'s full courses and branches, laid as sealed tubes, built only where a portal, skylight or
     cavern lets someone in;
   - the caverns: the summit well, Alph headwater, Erebus ice-field bottle hall, Bitta and Lasso springs.

   The erebustwin steam caves are today an above-ground grotto (`_build_subglacial_steam_cave`). Propose whether they
   should move into `se_10`; don't move them.
6. **Perf:** add stops inside A1, at the summit skylight and inside the Hall to `godot/tests/xanadu_open_perf.gd`.
   - Measure on the RTX lane at noon and 22:00, with and without the tubes (`--ablate`) in one run.
   - The gate is 50 fps.

## Tests

Write a new test, `godot/tests/xanadu_twins_tubes_test.gd`, headless, run with `-- --drawn --no-grass`. Pair each
check with its negative:
- **The walk:** a probe walks Route A's centreline and finds floor under every 2 m sample, and no rock in a 1.8 m
  capsule above it. Negative: shift the line 30 m sideways and it hits rock.
- **Cover:** every roof sample sits at least `COVER` under the region ground, except within a portal's or skylight's
  radius. Negative: lift a leg 20 m and it breaches.
- **Openings:**
  - a ray down through each skylight passes the ground and lands on the tube floor;
  - a ray 5 m outside the rim lands on the ground;
  - each portal's floor meets its notch within 0.3 m.
- **The stations:** the Tally Hall's pieces and the skylight ladder stand inside a tube or hall volume. Then remove
  them from `SEAT_EXEMPT`'s reason text; the exemption itself stays.
- **Streaming:** nothing builds with the eye past `mount_r`; it builds within it and drops past `drop_r`.
- **The shader:** with the tubes off, the ground's pixels are identical (`--no-twins-tubes` against before).
- **Collision:** no `ConcavePolygonShape3D` under the tubes' root.

**Keep green** (run before handing back, through the lanes):
- `xanadu_twins_test.gd`;
- `xanadu_open_test.gd`;
- `ground_holes_test.gd`;
- `xs_lake_towns_mount_test.gd`;
- the KCavern users' tests: `tiguantin_viejo_test.gd`, `loj_twenny_test.gd`, `crystal_caves_quality_test.gd`. `the_tubes.gd`
  has no test, so open it once and check that it still builds;
- `kways_test.gd`;
- your new tests.

## Rules (short form: `HANDOFF-GEMINI-QIBLAI-GIHON-LOWER-LAKE-2026-12-19.md` has the full list)

- **Where to work:**
  - Your own worktree, branched from the local `claude/merge-1205`, with LFS smudge off and only `godot/**` pulled.
  - Hard-link the gitignored `godot/data` from `C:\Users\travi\Documents\krator-godot-exe\godot\data` and treat it as
    read-only.
  - The two South hand-offs may run at the same time and also edit `xanadu_open.gd`'s mount chain. Keep your edits
    there small and well marked; the coordinator merges.
  - The ground shader and `xa_region_ground.gd` are shared by every region. Change them only behind defaults that
    leave other regions identical, and say so in the commit.
- **Running Godot:**
  - Every Godot run takes a GPU lane (`python tools/harness.py lock --lane auto --stall 90 -- ...`; shots and perf
    `--priority --lane rtx --stall 60`).
  - At most two Godot jobs at once.
  - Load one kit pack at a time.
  - Stop if C: falls under 15 GB free.
  - Kill only your own PIDs; the Twins test hangs after its summary, so stop it by its PID.
- **Map edits:** ground, pins, lakes and rows are proposals through the coordinator, never edits.
- **Committing:**
  - Commit with `python tools/commit.py` on your branch. Don't push, don't merge.
  - Never commit licensed packs, `.uid`/`.import` churn, the `building_kit` translation files the import rewrites,
    or shots.
  - Edit UTF-8 sources with your file tools or Python, never PowerShell `Get-Content`/`Set-Content`.

## Hand back

1. **A result file:** `openworld/xanadu-sphere/handoffs/RESULT-GEMINI-TWINS-TUBES.md`, with:
   - the branch and commits;
   - each leg's drawn length, cover and portals;
   - tests before and after;
   - perf numbers;
   - shot paths;
   - the owner's questions and their answers;
   - what is left.
2. **A sweep note:** `C:\Users\travi\AppData\Roaming\Claude\side-session-notes\sweep-2026-12-16\gemini-twins-tubes.md`,
   with tips, pitfalls, bugs met and skill updates, each with its file and section. Above all, record what you
   learned about holes in `HeightMapShape3D`.
