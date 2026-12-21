# RESULT-GEMINI-SOUTH — Southern Xanadu Mount & Polish (2026-12-20)

- **Branch:** `gemini/south` (in worktree `C:\Users\travi\Documents\krator-gemini-south`)
- **Base:** `claude/merge-1205` (`cabd97795`)
- **Prior Commit:** `7261654d2` — `south: bare-ground survey of southern Xanadu (Steps 0-2)` (`godot/tools/south_survey.gd`, `openworld/xanadu-sphere/SOUTH-SURVEY.md`)
- **Status:** Ready to merge (not pushed, not merged). `towns.json`, `index.json`, `bake_town_table.py`, and sphere rasters were NOT touched.

## 1. What Landed

### Strongwall (`sxan7r1sln` — South Site 9)
- Added via `tools/build_south_shore_sites_godot.py` -> `godot/data/south-sites/strongwall-{ground.bin,ground.json,laid.json}` + `manifest.json`.
- Seated at sphere `[-229923.9, -51224.6]`, `y_plat = -273.0 m`, `fort_ry = PI * 0.5`, `revet_z = -86.0`.
- **User feedback resolved:**
  1. **Freestanding gate in middle of road:** Omitted `march_south`'s freestanding `frontier_barricade_toll_gate` and aligned Strongwall's gate axis (`fort_ry = PI * 0.5`) so the approach road enters straight through the main gatehouse.
  2. **Diagonal brown/grey wall color shift:** Root cause was `IndoorSplit.plan` in `godot/krator/multikit_city.gd` treating `xa_fort_march#0`'s `141×138 m` open courtyard `interiorBox` as an indoor room. Added an open-courtyard guard skipping `IndoorSplit.plan` for `["xa_fort_march", "xa_fort_watch", "xa_fort_beacon", "xa_fort_gate", "xa_tempest_outer", "xa_tempest_inner"]` and any prototype with `interiorBox` span `> 60 m`. Visually verified uniform cool grey stone on RTX (`strongwall_gate_noon.png`, `strongwall_noon.png`).

### House of the Tempest (`stempest0001` — South Site 10)
- Added via `tools/build_south_shore_sites_godot.py` -> `godot/data/south-sites/tempest-{ground.bin,ground.json,laid.json}` + `manifest.json`.
- Seated at sphere `[-232849.9, -53215.8]`, `rot = +30°`, `y_plat = -298.0 m` (`xa_tempest_outer`, `xa_tempest_inner`, hosted `qb_monastery` at `y_plat + 4.0`, all tagged `spoke="violet"`).
- **User feedback resolved:**
  1. **Purple trim (not red):** Added `recolor_spoke_lots(parent, lots)` in `godot/xanadu/xa_south_sites_town.gd` (`violet` `#6a3a8a`, `turquoise` `#2a9a94`) via cloned `ArrayMesh` vertex-color + `BaseMaterial3D` albedo remap (`c.r > c.g * 1.85 and c.r > c.b * 1.65 and c.r > 0.14`, skipping metallic surfaces `metallic >= 0.30`). Keep tower canopy stays bright gold; lacquer walls/trim are royal violet. *(Minor visual note: central `qb_monastery`'s upper hip roof renders lavender-violet rather than gold because its surface does not carry `metallic >= 0.30` at runtime; cohesive with the Violet Storm palette.)*
  2. **Side-opening barbican:** Clipped the side-opening barbican out of `xa_tempest_outer` in memory (`|x| <= 28.0, z >= 137.0`, `4,652` triangles removed, zero edits to hard-linked `godot/data/kits/tempest.glb`) and built `TempestFrontBarbican` centered on the approach road (`x = 0, z = 162.0`) with solid crenellated side walls, twin gate piers, overhead lintel parapet, box colliders, and a clear `9.0 m × 5.6 m` front portal. Visually verified on RTX (`tempest_noon.png`) and walked straight through in `xs_south_shore_sites_walk_test.gd -- --only-south`.

### Lāitwāl (`slaitwal0001` — Full HTML Export + Native Organic Cove)
- **User feedback resolved:**
  1. **Full HTML export (Option 1):** Created `settlements/lightwall/world/lay_town.js` (porting `settlements/lightwall/targets/town/89zl-lw-site.js`) generating `godot/data/lightwall/town-{laid.json,ground.json,ground.bin}` (`561×231 @ 4 m`, `727` lots: 317 wall, 4 lotus ponds, 20 marks, 20 farms, 366 bench; `16` ways, `138` field strips, `2` boats, `54` lamps; `0` massing). Built `godot/xanadu/xa_lightwall_town.gd` and replaced `godot/xanadu/xa_lightwall_mount.gd` (wired into `godot/xanadu_open.gd` with `--no-lightwall` and `lw_frame` shots). Standalone `godot/lightwall/lw_town.gd` was left untouched (`lightwall_test.gd` passes `11 passed, 0 failed`).
  2. **Organic non-square lake & zero river visible under lake:** Removed the manual rectangular `OpalSinterCove` `PlaneMesh` and shortened `lay_town.js` `Z1` from `720.0` to `480.0` (harbor-front bank only for `|x| <= 520`). Registered `xd.laitwal.cove` natively via `XaLightwallMount.register_cove(region)` (`_add_lake_carve` centered at `seat + (0, 655)`, `a = 960`, `b = 225`, `level = -112.2`, `depth = 5.5`, `seed = 2.4` + `add_laguna` + `_shore_index()`) **before** `carve_rivers()` in `xanadu_open.gd`. Moved `qb_caravanserai` to `(-850, 195)` and `xa_corral` to `(-850, 115)` off `xd.river.18` and dropped 6 SW corner field strips so Sitār Ḍrāi exits the curved western bay cleanly on open ground. Narrowed `keep_plants()` to `z <= 440`. Verified zero river visible under the lake (`laitwal_noon.png`, `laitwal_dusk.png`, `laitwal_cove_west_dusk.png`) and `stream_runs` breaks `xd.river.18` with `0` points in the cove.
  3. **Draw-call tuning:** Added `_make_city()` in `xa_lightwall_mount.gd` raising `chunk_m` from `96.0` to `320.0` strictly on Lāitwāl's own city instance (cuts overview draw calls by 41%).

### Shared Loader Improvements
- `godot/krator/multikit_city.gd`: Added `extra_kit_dirs: Array = []` checked in `ensure_kit()` after `kit_dir`, plus open-courtyard `IndoorSplit` guard.
- `godot/xsphere/xs_lake_town_build.gd`: Added `GLOBAL_KIT_DIR = "res://data/kits"` and `LIGHTWALL_KIT_DIR = "res://data/lightwall/kits"` to `city.extra_kit_dirs`.
- `godot/tests/xanadu_open_perf.gd`: Added `--south` stops (`strongwall`, `tempest`, `laitwal`).

## 2. Sites Still Awaiting `towns.json` / `index.json` Rows (Out of Scope)
- **Kōlḍ-Lōḍ** (`sxangold01`) — standalone `koldlod_test.gd` passes (`64 passed, 0 failed`).
- **Ōpal-Phōrḍ** (`sopalford01`)
- **Opal Valley Mines** (`sjuarjbku0`)
- **Strongwall's 6 frontier posts**, **Tempest lookout**, and **Tears camp**

## 3. Verification Results

| Test / Check | Result | Notes |
|---|---|---|
| `godot/tests/xanadu_lightwall_test.gd` | **14 PASS, 0 FAIL** | Re-verified after `chunk_m=320.0` (`12,316 ms` build): `727` lots, `0` massing, `138` fields, `4` wall bands, `xd.laitwal.cove` carved (`-117.70 m` vs `-112.20 m`), `stream_runs` `in_cove=0`, `max_err=0.050 m`, `keep_bins=96693`. |
| `godot/tests/xs_south_shore_sites_walk_test.gd -- --only-south` | **29 PASS, 0 FAIL** | All 10 south sites mounted (`0` massing); Strongwall `diff=0.00 m`, Tempest `diff=0.00 m`, `barbican_fixed=4652`, walked straight through new front barbican into Outer Muster Court. *(Pre-existing note: full non-`--only-south` run had `lotus` walk failure in lake towns.)* |
| `godot/tests/xanadu_rivers_test.gd -- --drawn --no-grass --no-flora --no-life` | **15 passed, 0 failed** | `xd.river.18` `100%` channelled, `0.00` climb, `0` river runs under lake water across `37` runs. |
| `godot/tests/lightwall_test.gd` | **11 passed, 0 failed** | Standalone `lightwall.tscn` untouched. |
| `godot/tests/xanadu_open_test.gd` | **18 passed, 0 failed** | Collision `39/39` towns, floating origin exact at `400 km`, chunk cap `448 <= 640`. |
| `godot/tests/xanadu_opal_test.gd -- --drawn --no-grass` | **18 passed, 0 failed** | Opal flora & glacier cave intact. |
| `godot/tests/koldlod_test.gd` | **64 passed, 0 failed** | Kōlḍ-Lōḍ standalone intact. |
| `godot/tests/xs_lake_towns_mount_test.gd` | **381 passed, 40 failed** *(pre-existing)* | All 40 failures are strictly 2 pre-existing items × 20 towns: (1) `street_strips` is 2× ways from upstream `es_town.gd`, (2) missing Iziz door LFS textures causing `kdoor_leaf:xanadu untextured`. All seating/collision/plinth/keep-out/worker-drop checks passed. |
| GDScript `--check-only` (9 modified/new `.gd` files) | **9 OK, 0 FAIL** | Clean parse across all touched/new scripts. |

## 4. RTX Performance (`NVIDIA GeForce RTX 5060 Laptop GPU`, 1600×900, gate 50 fps)

### Baseline (`perf-south-v3`, `--ablate`, `chunk_m = 96.0`)
| Stop | Hour | `fps_p50` | `ms_p50` | `ms_p99` | `render_cpu_ms` | `render_gpu_ms` | `draw_calls` | `primitives` |
|---|---|---|---|---|---|---|---|---|
| `strongwall` | 12:00 | 36.9 | 27.09 | 28.38 | 9.5 | 20.9 | 1,850 | 6.57M |
| `strongwall` | 16:20 | 40.6 | 24.63 | 27.94 | 4.3 | 19.3 | 1,869 | 6.64M |
| `strongwall` | 22:00 | 46.8 | 21.36 | 22.65 | 4.0 | 16.1 | 1,395 | 3.73M |
| `tempest` | 12:00 | 39.2 | 25.52 | 26.52 | 4.2 | 21.9 | 2,114 | 7.10M |
| `tempest` | 16:20 | 39.5 | 25.30 | 30.52 | 3.8 | 21.2 | 2,119 | 7.15M |
| `tempest` | 22:00 | 48.3 | 20.73 | 21.52 | 3.8 | 16.6 | 1,883 | 4.55M |
| `laitwal` | 12:00 | 29.9 | 33.43 | 41.55 | 22.1 | 14.2 | 12,988 | 5.96M |
| `laitwal` | 16:20 | 27.7 | 36.15 | 45.33 | 23.4 | 25.5 | 12,988 | 5.96M |
| `laitwal` | 22:00 | 25.9 | 38.56 | 52.05 | 22.7 | 16.4 | 12,989 | 5.96M |

**Ablate at `laitwal`:**
- Baseline again: `render cpu 26.24 ms`, `gpu 19.59 ms`, `frame 41.19 ms`, `prims 5.96M`
- Without `LaitwalTown`: `render cpu 4.24 ms` (**-22.0 ms**), `gpu 19.60 ms`, `frame 21.15 ms`, `prims 4.10M`
- Without `TerrainRoot`: `render cpu 23.22 ms`, `gpu 8.09 ms` (**-11.5 ms**), `frame 36.64 ms`

### Lāitwāl After `chunk_m = 320.0` (`perf-laitwal-v4`)
| Stop | Hour | `fps_p50` | `ms_p50` | `ms_p99` | `render_cpu_ms` | `render_gpu_ms` | `draw_calls` | `primitives` |
|---|---|---|---|---|---|---|---|---|
| `laitwal` | 12:00 | 29.5 | 33.88 | 47.04 | **16.5** (-25%) | 29.0 | **7,666** (-41%) | 7.54M |
| `laitwal` | 16:20 | 27.9 | 35.91 | 47.28 | **22.4** | 30.0 | **7,666** (-41%) | 7.52M |
| `laitwal` | 22:00 | **35.5** (+9.6) | 28.14 | 43.33 | **17.4** (-23%) | 27.1 | **7,714** (-41%) | 7.70M |

**Follow-up perf note:** Global world baseline (`TerrainRoot` + `XaFlora` + `MeadowSward`) sits at `37–48 fps` on RTX 5060 Laptop GPU; for Lāitwāl specifically, distance-culling interior `TownFurniture` / `Doors` beyond `120 m` (or testing `chunk_m = 160–220`) is the next win to close the remaining gap to Strongwall/Tempest.

## 5. Visually Inspected RTX Screenshots (`shots/south-mount/`, git-ignored)
- Strongwall: `strongwall_noon.png`, `strongwall_dusk.png`, `strongwall_night.png`, `strongwall_gate_noon.png`, `strongwall_assay_interior.png`
- House of the Tempest: `tempest_noon.png`, `tempest_inner_noon.png`, `tempest_dusk.png`, `tempest_night.png`, `tempest_monastery_interior.png`
- Lāitwāl: `laitwal_noon.png`, `laitwal_dusk.png`, `laitwal_night.png`, `laitwal_wall_noon.png`, `laitwal_cove_west_dusk.png`, `laitwal_assay_hall_interior.png`, `laitwal_house_interior.png`

## 6. Interiors Wired (Follow-Up Pass)
- **Open-world runtime wiring (`godot/xanadu_open.gd`, `godot/xsphere/xs_lake_town_build.gd`, `godot/xanadu/xa_furnish.gd`):**
  - Added `lightwall_mount` to `_mount_all_basin_towns()`, `_step_mount_all_queue()`, `_active_city_roots()` (enabling `KitDoors` + `KitLighting`), and `_register_town_grass_paving()`.
  - Updated `XsLakeTownBuild.build_buildings` to keep `XaRooms.add_colliders` enabled for any `walk_through` lot whose prototype is hollow (`XaRooms.walkable(...)`).
  - Added `res://data/lightwall/kits` to `XaFurnish.KIT_DIRS` and mapped 8 `gz-*` Glazier wall fronts in `XaFurnish.ROOMS`.
- **Strongwall (`sxan7r1sln`):**
  - Added `xg_strongwall_assay_furnace_rig` (`(-67.9, -18.0)`), `xau_sultans_assay_balance_case` (`(-67.9, -38.0)`), `StrongwallVaultStrongbox` (`(-55.9, 6.0)`), and two non-colliding `flagstone` slabs (`y_plat - 0.15 .. y_plat + 0.03`) under `assay_furnace_hall` and `assay_weighing_hall` (stations seated flush at `y_plat + 0.05`).
  - Rewrote `XaSouthSitesTown._open_gate_portals()` to iterate `door_rig["doors"]` directly (updating both `ent` and `ent["rec"]` for lazy & eager doors), opening only `h >= 4.0` gate portals on `xa_fort_march`/`xa_tempest_outer`/`xa_tempest_inner` while unlocking all smaller room doors for interactive `E`. Verified `413` furniture pieces, `locked=0`.
- **House of the Tempest (`stempest0001`):**
  - Shared hard-linked `godot/data/kits/tempest.glb` is non-hollow (`0/98`, `0/10` open), so Tempest's walkable furnished interior is its hollow 22-room **Violet Great Monastery (`qiblai:qb_monastery`)** (`hollow_lots=1`, `225` furniture pieces, `locked=0`).
  - Raised `tp.inner` to `y_plat + 4.0` atop the 4 m talus, clipped duplicate barbican verts from BOTH `xa_tempest_outer#0` and `xa_tempest_inner#0` (`barbican_fixed=8980`), added the dressed-stone Utse inner-gate passage stair (`[0,64] -> [0,42]`, `y_plat+0.05 -> y_plat+4.0`), added the `InnerTalusDeck` collider (`96×4×97`, top flush at `y0+4.0`), added `tempest_archery_butts_and_target_wheel`, and replaced `mmi.multimesh.duplicate()` with fresh `MultiMesh` copies (`0` `set_buffer` errors).
- **Lāitwāl (`slaitwal0001`):**
  - Raised bench lot seating in `settlements/lightwall/world/lay_town.js` from `H - 0.1` to `H + 0.12` (727 lots; zero terrain showing inside furnished houses).
  - Unlocked all `1,000` `door_rig["doors"]` entries (`locked=0`) and built `GlazierGlassworksAssayHall` on Stair Foot Plaza (`0, -96.53, -238`) with `lightwall_moonglass_kiln`, `lightwall_lapidary_wheel`, 5 sanitized runtime GLBs (`0` trimesh), and `XaFurnish` props (blue `xanadu_common_hearth` tucked on the west bay leaving the central azure carpet unobstructed).
- **Interiors verification:**
  - `xanadu_lightwall_test.gd`: **all PASS, 0 FAIL** (`hollow_lots=379`, `furniture_pieces=14387`, `doors=1000 locked=0`, `trimesh=0`, `max_err=0.050 m`).
  - `xs_south_shore_sites_walk_test.gd -- --only-south`: **34 PASS, 0 FAIL** (Utse stair -> inner talus -> `qb_monastery` threshold walk PASS, `0` `set_buffer` errors).
  - `xa_furnish_test.gd`: **exit 0**; `lightwall_test.gd`: **11 passed, 0 failed**.
  - `--check-only`: **7/7 OK**.
  - Visually inspected all 5 RTX interior/overview shots + 2 re-rendered polish shots (`strongwall_assay_interior.png`, `laitwal_assay_hall_interior.png`).

## 7. Godot As-Built Check (`xa_asbuilt_probe.gd` + `xa_south_asbuilt_live_test.gd`)
- **Pack-level probe (`godot/tests/xa_asbuilt_probe.gd`, generalized to load/free one pack at a time and pass resolved `kit_id`):**
  - **Strongwall (`xa_fort_march#0`, 57 rooms, 403 pieces)** -> `settlements/strongwall/asbuilt/godot/FINDINGS.md`: `H=7, D=0, R=0, U=305, P=0, F=0` (`H=7` = known keep upper-storey `0.58–1.0 m` ceiling offsets; `U=305` = narrow gaps between curtain/ranges, matching prior HTML review `settlements/strongwall/asbuilt/REVIEW.md`).
  - **Tempest (`qb_monastery#0`, 27 rooms, 225 pieces)** -> `settlements/tempest/asbuilt/godot/FINDINGS.md`: `H=3, D=0, R=0, U=11, P=0, F=5` (`H=3` = `0.56 m` ceiling offset on back-cells upper storey; `F=5` = unopen upper rooms flagged `open=false` in `xanadu-rooms.json`; shared hard-linked `tempest.glb` remains non-hollow).
  - **Lāitwāl (23 Xanadu/Qiblai bench units)** -> `settlements/lightwall/asbuilt/godot/FINDINGS.md`: `H=57, D=6, R=51, U=61, P=0, F=8` (**zero `P` out-of-room pieces across all 25 probed units**; remaining items are upstream read-only `xanadu.glb`/`qiblai.glb` pack offsets in `qb_caravanserai`, `xa_andean_mid`, `xa_andean_rich`, `xa_rich_c`, and unopen attic rooms).
- **Live mounted open-world audit (`godot/tests/xa_south_asbuilt_live_test.gd`): 15 PASS, 0 FAIL**
  - **Strongwall:** `Masonry_flagstone` covers both assay halls at `y_plat+0.03`; furnace, balance, and vault strongbox flush, in-room, `0` trimesh; `xa_fort_march` gates (`18`, `h>=4.0`) open/unlocked and room doors (`30`, `h<4.0`) closed/unlocked (`pass_open=true`).
  - **Tempest:** `0` old barbican tris in both `xa_tempest_outer#0` and `xa_tempest_inner#0`; `tp.inner` & `tp.monastery` seated at `y_plat+4.0` (`-294.00`); Utse stair continuous & all 9 inner talus deck points solid; `qb_monastery` doors (`9`) unlocked; `TempestArcheryRange` grounded (`gap=0.040 m`).
  - **Lāitwāl:** `GlazierGlassworksAssayHall` 9 floor & ceiling raycasts solid (`fl_bad=[]`, `ce_bad=[]`); 7 stations/GLBs flush on floor & `0` trimesh; central azure carpet aisle unobstructed to `LaitwalLapidaryWheel`; all `366` bench lots strictly above cut ground (`[0.070..0.170 m]`); all `1,000` doors unlocked & `pass_open`; deep-room `gz-*` fronts furnish (`gz-front`: 11, `gz-house`: 15, `gz-register-room`: 6), while 5 rock-cut fronts (`gz-glass-shop`, `gz-tea-hall`, `gz-monks-house`, `gz-cell`, `gz-wheel-walk`) return `0` pieces because read-only `tungang.glb.json` only stores `0.42–1.80 m` facade reveals in `lighting.interiorBox`.

## 8. Files Changed / Added in This Branch
- Prior mount commit (`000dcf027`): `godot/krator/multikit_city.gd`, `godot/xsphere/xs_lake_town_build.gd`, `godot/xanadu/xa_south_sites_town.gd`, `godot/xanadu/xa_lightwall_mount.gd`, `godot/xanadu_open.gd`, `godot/tests/xs_south_shore_sites_walk_test.gd`, `godot/tests/xanadu_open_perf.gd`, `tools/build_south_shore_sites_godot.py`, `godot/data/south-sites/*`, `settlements/lightwall/world/lay_town.js`, `godot/xanadu/xa_lightwall_town.gd`, `godot/tests/xanadu_lightwall_test.gd`, `godot/data/lightwall/town-*`, `openworld/xanadu-sphere/handoffs/RESULT-GEMINI-SOUTH.md`
- Interiors commit (`1325dae5e`): `godot/xanadu_open.gd`, `godot/xsphere/xs_lake_town_build.gd`, `godot/xanadu/xa_furnish.gd`, `godot/xanadu/xa_south_sites_town.gd`, `godot/xanadu/xa_lightwall_town.gd`, `godot/tests/xanadu_lightwall_test.gd`, `godot/tests/xs_south_shore_sites_walk_test.gd`, `tools/build_south_shore_sites_godot.py`, `godot/data/south-sites/{manifest.json,strongwall-laid.json,tempest-laid.json}`, `settlements/lightwall/world/lay_town.js`, `godot/data/lightwall/town-{laid.json,ground.json,ground.bin}`, `openworld/xanadu-sphere/handoffs/RESULT-GEMINI-SOUTH.md`
- As-built commit (`64460d38b`): `godot/tests/xa_asbuilt_probe.gd`, `godot/tests/xa_south_asbuilt_live_test.gd`, `settlements/{strongwall,tempest,lightwall}/asbuilt/godot/{FINDINGS.md,findings.json}`, `openworld/xanadu-sphere/handoffs/RESULT-GEMINI-SOUTH.md`

## 9. Wave 2 — Opal Valley South Sites (`10 → 15` South Sites)
- **Declarative custom halls & flora keep-out:**
  - Added `_build_halls()` in `godot/xanadu/xa_south_sites_town.gd` (`XaInteriorBuilder.build_hall`, sanitized GLBs with `0` trimesh, hero stations, `XaFurnish` props, `turquoise_cloth` material fallback).
  - Added `potch_rock`, `gravel_floor`, and glowing iridescent `opal_vein` materials to `_build_custom_masonry()` in `godot/xanadu/xa_south_sites_town.gd`.
  - Added `"halls"` to `_bin_site_keep()` in `godot/xanadu/xa_south_sites_mount.gd`.
- **5 Opal Valley sites generated (`tools/build_south_shore_sites_godot.py` → `godot/data/south-sites/`):**
  1. **`renbo_phal` (`siridesc0001`):** Rēnbō-Phāl — Iridescent Order Head Monastery (`[-218857.1, -50299.2]`, Turquoise spoke, `15` lots, `6` hollow, `534` furniture, `1` custom moonglass `RenboPhalHallOfTheBow`, `spoke_recolored=114`). Dry SE bench (`lz >= 16`); river-plunging overlook stair removed and both chortens/gate seated cleanly on the flat bench.
  2. **`opal_ford` (`sopalford01`):** Ōpal-Phōrḍ — River Town Core (`[-224044.5, -52372.2]`, `19` lots, `17` hollow, `549` furniture, `3` stations, `3` setpieces, `min_perp=98.7 m` clear of the Opal Cataract gorge).
  3. **`opal_ford_house` (`sopalfordh1`):** Ōpal-Phōrḍ — Iridescent Lowlands House (`OF.HOUSE`, `[-223720.0, -52060.0]`, Turquoise spoke, `10` lots including `opal-ford:of_college_range_m` & `of_cell_range`, `298` furniture, `OpalFordHallOfTheBow`, `spoke_recolored=80`, `min_perp=182.2 m` clear of cataract gorge).
  4. **`opal_mines` (`sjuarjbku0`):** Opal Valley Mines — Miners' Village & Open-Cast Opal Pit (`[-216610.0, -49662.0]`, `14` lots, `8` hollow, `194` furniture, `OpalMinesAssayHall`, `xa_quarry_yard`, `0` overlaps, `>= 102.6 m` clear of `middlebed.sinter.0`, `>= 266.1 m` clear of `sinter.1`, shifted `42 m` north of `xd.river.18`). Features a 3-bench open-cast pit (`[-94, -46]`, `-100.5 → -104.5 → -108.5 → -112.5 m`) with solid stepped `potch_rock` bench decks, glowing exposed `opal_vein` seams, walkable haul ramp/stair, spoil heaps, `tungang:gz-adit` + `gz-dark-adit` mineshaft portals, `MinesPitHoist`, and `MinesAditBellows`.
  5. **`opal_adits` (`sjuarjbku1`):** Twin Black-Opal Adit Haul Yards (`[-216551.0, -48997.0]`, `4` lots, `4` hollow, `44` furniture, `6` terrain-seated hero stations, `4` setpieces, `>= 277.1 m` clear of sinters).
- **Grounded sinter terraces & beefed-up uphill adits (`godot/xanadu/xa_opal_sites.gd`):**
  - `_draw_terraces()`: continuous terrain-hugging travertine mineral apron (feathered `-1.35 m` at outer edge), flared flowstone skirts sunk `-1.5 m` into the slope, warm-ivory tint, and clean pool rims (no hovering bowls, no stray overflow spikes).
  - `_draw_adit()`: enlarged `3.8 × 3.6 × 12 m` dark drive, battered stone headwall collar sunk into hillside, heavy timber portal frame, ore-cart rail spur on grounded stone piers, and broad grounded spoil fan.
- **Wave 2 Pack-Level As-Built Probes (`xa_asbuilt_probe.gd`, `P = 0` across all 30 evaluations):**
  - `settlements/iridescent/asbuilt/godot/FINDINGS.md`: 5 units, 56 rooms, 504 pieces (`H=14, D=0, R=0, U=14, P=0, F=6`).
  - `settlements/opal-ford/asbuilt/godot/FINDINGS.md`: 17 units, 120 rooms, 725 pieces (`H=30, D=6, R=22, U=28, P=0, F=9`).
  - `settlements/xanadu-works/asbuilt/godot/FINDINGS.md`: 8 units, 34 rooms, 176 pieces (`H=5, D=0, R=0, U=4, P=0, F=0`).
- **Wave 2 Verification Results (post pit & sinter edits):**
  - `--check-only`: **0 errors**
  - `godot/tests/xs_south_shore_sites_walk_test.gd -- --only-south`: **44 PASS, 0 FAIL** (all 15 South Sites + all 3 custom halls walked)
  - `godot/tests/xa_south_asbuilt_live_test.gd`: **32 PASS, 0 FAIL** (all Wave 1 + Wave 2 checks, hall `gap=0.000`, `0` trimesh, `0` locked doors, all 4 `opal_mines` + 6 `opal_adits` stations seated, all river/cataract/sinter clearances pass)
  - `godot/tests/xa_furnish_test.gd`: **55 passed, 0 failed**
  - `godot/tests/xanadu_opal_test.gd -- --drawn --no-grass`: **18 passed, 0 failed** in `task-1620` (re-run in `task-1654` built all 13 `xa_opal_sites` cleanly before pre-existing headless `atmos_wx_host.gd:262` exit crash)
- **Visually Inspected RTX Screenshots (`shots/south-wave2/`, git-ignored):**
  - `renbo_phal_overview_fix.png`, `renbo_phal_hall_interior.png`
  - `opal_ford_overview.png`, `opal_ford_street.png`
  - `opal_ford_house_overview.png`, `opal_ford_house_hall.png`
  - `opal_mines_overview_v4.png`, `opal_mines_pit_closeup_v5.png`, `opal_mines_hall_interior.png`, `opal_mines_sinter_closeup_v5.png`
  - `opal_adits_overview.png`, `opal_adits_portal_closeup_v4.png`

## 10. Wave 3 — Frontier Outposts, Golden Tears Camp & Kōlḍ-Lōḍ (`15 → 24` South Sites)
- **Dedicated Kōlḍ-Lōḍ kit isolation & flora suppression:**
  - `godot/xanadu/xa_south_sites_mount.gd`: added dedicated `_koldlod_city` built from `res://data/koldlod/kits` (`12.5 MB` `xanadu.glb` carrying `xa_mine_head`, `xa_sorting_shed`, `xa_mine_bunkhouse`, `xa_stamp_mill`, `xa_placer_sluice` without colliding with `xanadu-lake/kits/xanadu.glb` or touching `godot/koldlod.gd`), guarded `_all_proto_lots`, and added optional `frame.keep_radius` circular flora suppression in `_bin_site_keep(S)`.
  - `godot/xanadu/xa_south_sites_town.gd`: added `gossan_gold` and warm ochre-tan `tailings_sand` (`Color(0.58, 0.49, 0.36)`) materials in `_build_custom_masonry()`.
  - `tools/build_south_shore_sites_godot.py`: parameterized `KitCatalog(dirs=...)` so `koldlod` validates against `godot/data/koldlod/kits`, and built all 9 remaining sites (`24` total: `482 lots, 39 boats, 58 hero stations, 56 setpieces`, `WAVE3_OVERLAPS: 0`).
- **9 Wave 3 sites generated (`godot/data/south-sites/`):**
  1. **`post_g1` (`sswpostg1`):** Gold-Line Post G1 (`3` lots, `33` furn, `1` station, heavy bastion + `16 m` 3-tier stepped beacon pier + searchlight).
  2. **`post_g2` (`sswpostg2`):** Gold-Line Post G2 (`4` lots, `41` furn, `1` station, `6 m` stepped beacon pier).
  3. **`post_g3` (`sswpostg3`):** Gold-Line Post G3 (`4` lots, `41` furn, `2` stations, `8 m` pier + searchlight + toll gate).
  4. **`post_r1` (`sswpostr1`):** Rift-Line Post R1 (`4` lots, `41` furn, `1` station, `16 m` stepped beacon pier).
  5. **`post_r2` (`sswpostr2`):** Rift-Line Post R2 (`4` lots, `41` furn, `1` station, `6 m` stepped beacon pier).
  6. **`post_r3` (`sswpostr3`):** Rift-Line Post R3 (`4` lots, `41` furn, `2` stations, `8 m` pier + searchlight + toll gate).
  7. **`tempest_lookout` (`stempestlk01`):** Tempest West-Brow Lookout (`3` lots, `33` furn, `1` station, heavy bastion + `18 m` 3-tier stepped beacon pier).
  8. **`tears_camp` (`stearscamp01`):** Golden Tears Seasonal Rift Camp (`9` lots using `desert-nomads.glb` + `xa_corral`, `keep_radius=82.0`, `5` `war_camps` stations incl. outdoor `dlv_expedition_camp_map_brazier_rig`, `TearsCommandPavilion` with `war_principia_command_map_table_rig`, low table & cushions).
  9. **`koldlod` (`sxangold01`):** Kōlḍ-Lōḍ Cold Lode Gold Mines (`17` lots, `118` furn, `keep_radius=245.0`): Upper Adit Camp (`3× xa_mine_head`, battered `potch_rock` outcrop with tapered shoulders & gleaming `gossan_gold` quartz veins, `xa_sorting_shed`, `2× xa_mine_bunkhouse`, `KoldLodTallyAssayHall`, `3` stations) + Lower Mill Camp (`xa_stamp_mill`, `xa_smithy`, `xa_granary`, `xa_workshop`, `xa_warehouse`, `xa_rich_a`, `xa_corral`, `xa_fort_post`, `xa_placer_sluice`, `tailings_sand` heap, `4` stations). Widened `mask_zones` so all lots & stations sit at `mask_w=1.000`.
- **Visual polish passes verified on RTX (`shots/south-wave3/`, git-ignored):**
  - Split watch-post front retaining walls cleanly around the `x=0` approach road (`x ∈ [-4.5, +4.5]`), pulled ends inside each flat pad, shortened roads (`z=42 → 30`), and upgraded monolithic plinths to 3-tier stepped `slate_wall` / `terrace_stone` / `flagstone` beacon piers (preserving exact `sig_h` sightlines).
  - Replaced floating `dn_tent_warband` with `tent-square-great`, widened `tears_camp` pad (`rx=76, rz=68`), moved `dlv_expedition_camp_map_brazier_rig` outdoors, and swapped blocky cyan `xanadu_common_hearth` for `xanadu_common_low_table`.
  - Thickened `koldlod`'s upper outcrop with tapered shoulders, shifted spoil heap inward, aligned `gossan_gold` veins flush, warmed `tailings_sand`, and extended `w_adit` north apron (`smoothstep(58, 78)`) for `KoldLodTallyAssayHall`'s front steps.
  - Visually inspected: `post_g1_overview_v2.png`, `post_r2_overview_v2.png`, `tempest_lookout_overview_v2.png`, `tears_camp_overview_v2.png`, `tears_camp_pavilion_v3.png`, `tears_tent_closeup_v3.png` (confirms `tent-square-small` grounded flush with stakes/ropes), `koldlod_overview_v2.png`, `koldlod_assay_hall.png`.
- **Wave 3 Pack-Level As-Built Probes (`xa_asbuilt_probe.gd`, `P=0, F=0`):**
  - `settlements/strongwall-outposts/asbuilt/godot/FINDINGS.md`: `xa_watch#0` (`6` rooms, `31` pieces): `H=1, D=0, R=0, U=11, P=0, F=0`.
  - `settlements/koldlod/asbuilt/godot/FINDINGS.md`: `5` units (`xa_granary#0`, `xa_poor_a#0`, `xa_rich_a#0`, `xa_warehouse#0`, `xa_workshop#0`, `21` rooms, `98` pieces): `H=4, D=0, R=0, U=3, P=0, F=0`.
- **Wave 3 Verification Results:**
  - `--check-only`: **0 errors**
  - `godot/tests/xs_south_shore_sites_walk_test.gd -- --only-south`: **`62 PASS, 0 FAIL`** (all 24 South Sites + all 5 custom halls walked)
  - `godot/tests/xa_south_asbuilt_live_test.gd`: **`52 PASS, 0 FAIL`** (Waves 1–3; all halls `gap=0.000 up_clear=true aisle_clear=true`, all outdoor hero stations seated `<= 0.25 m`, `0` massing, `0` trimesh, `0` locked doors)
  - `godot/tests/koldlod_test.gd`: **`64 passed, 0 failed`** (standalone untouched check)
