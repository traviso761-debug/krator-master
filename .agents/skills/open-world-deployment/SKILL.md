---
name: open-world-deployment
description: >-
  Architecture, 7-stage xs01 terrain-streaming pipeline, 8 station-to-sphere authoring
  contracts, and negative-paired verification runbook for deploying Godot biome punch-ups
  (godot/<biome>/) onto continuous floating-origin open-world maps (godot/xanadu_open.gd,
  xa_region_ground.gd, es_ground.gdshader, xa_flora.gd, and sibling sphere regions).
  Activate whenever authoring biome punch-ups for open-world readiness, baking L8 SDF
  biome masks, wiring pre-river sited landforms, porting cliff/glacier/volcanic strata
  into es_ground.gdshader, streaming multi-stage flora/impostors/fauna across floating-origin
  rings, or writing xanadu_<biome>_test.gd suites.
---

# Open-World Biome Deployment (`xs01` Floating-Origin Architecture)

A biome deployed into an open-world sphere region (`godot/xanadu_open.gd` and sibling sphere hosts) **runs its stations' own builders in place** on the drawn terrain (`region.height_at`, `region.add_basin`) — never downgraded or re-drawn stand-ins. Thin open-world adapters (`godot/xanadu/xa_<biome>.gd` + `xa_<biome>_sites.gd`) exist solely to bridge `L8` SDF polygon masks, pre-river landform carving, and streamed chunk lattices.

Read [references/regional-biome-blueprints.md](./references/regional-biome-blueprints.md) for per-region open-world integration specs across all completed Krator biomes (physical field equations, SDF mask slugs, sub-biome splits, strata modes, sited landmarks, and fauna ring guilds).

## 1. The 7-Stage `xs01` Deployment Pipeline

1. **Bake Drawn-Frame `L8` SDF Masks & Station Anchors (`bake_biome_mask.py`)**:
   - Register canonical scale-model `5.1` (`2,000 m/px`) station anchors in `openworld/xanadu-sphere/tools/bake_biome_mask.py` and run:
     ```powershell
     python openworld/xanadu-sphere/tools/bake_biome_mask.py --biome="<region name>" --cell=16 --check
     ```
   - Emits `godot/data/xanadu-sphere/biomes/<slug>.png` (`round(128 + sd / 16.0)`, `±2,032 m` range, negative inside) + `<slug>.json` (sphere-frame bounds, neighbours, drawn-frame station anchors).
   - Never collapse distinct sub-provinces into one mask (e.g. keep `rift_rim_n`, `rift_rim_s`, and `w_rift_highland` separate; keep `loom_chasms`, `siphon_pits`, and `slabfields` separate with flexural hinge/relay ecotone bands).
   - Perturb `d_at(sx, sz)` with deterministic FBM `JITTER` (`120–180 m`) across `BAND` (`260–420 m`) so cliff strata, trees, understory, and 3D grass cross organic multi-hundred-metre ecotones (`max_step <= 0.30` per `60 m` bin).

2. **Carve Sited Landforms *Before* `region.carve_rivers()` (`xa_<biome>_sites.gd`)**:
   - `Sites.place(region)` **must execute before `region.carve_rivers()`** and before chunk cooking in `xanadu_open.gd :: _setup_world`.
   - Carve maars, caldera hot lakes, Mammoth rimstone steps, cataract plunge pools, travertine dams, oasis water-table bowls, and glacier snouts via `region.add_basin(...)` / `region.set_carve(...)` first so `carve_rivers()` grades monotonic downhill beds (`np.minimum.accumulate`) into and out of them with zero uphill steps.
   - Parent 3D hero geological/architectural meshes (scalloped glacier ice-cave portals, walk-in amethyst geodes, Ancient tunnel portals, living `KSPAN` catenary cables, sturzstrom megablock caves, oasis microstations) under `SceneAnchor` so floating-origin rebases (`64 m` snap past `4 km`) move them rigidly with the ground.

3. **Port Rebase-Safe & Geomorph-Safe Strata into `es_ground.gdshader`**:
   - Terrain vertices morph toward parent LOD rings via `CUSTOM3.xy` over `[0.655 .. 0.725] * 256.0 * cell_m` using `MAIN_CAM_INV_VIEW_MATRIX[3].xyz` (keeping shadow cascades locked to main-view geometry).
   - **Mandatory Coordinate Law**: Evaluate all 3D cliff strata, boulder-opal seams, Pele's-Amber beds, fault-mirror glazes, copper-skarn veins, maar tuff/bole rings, and dip-projected flood-basalt slabs at world-stable `vec3 ps0 = vec3(v_w.x + noise_off.x, v_w.y, v_w.z + noise_off.y)` — **never** raw rebased `VERTEX`, or strata swim on every floating-origin rebase.
   - Gate each biome's strata block by `<slug>_box` and `<slug>_mask` (`smoothstep(band, -band, d + jitter)`), and attenuate high-frequency octaves with camera distance across Near (`0–260 m`), Mid (`260–1,400 m`), and Far (`1.4–9+ km`) to prevent horizon Nyquist shimmer.

4. **Off-Thread `WorkerThreadPool` Flora Cooking + Shared `tex_cache` PBR Dress (`xa_flora.gd`)**:
   - Keep `static func build_prototypes(protos: Dictionary, by_species: Dictionary)` 100% pure `SurfaceTool` / `ArrayMesh` math (`0` `SceneTree`, `FileAccess`, or `RenderingServer` texture calls) covering all 5 growth stages (`seedling`..`veteran`) so `xa_flora.gd` cooks meshes off-thread.
   - Call `static func dress_materials(protos, repo, shared_tex_cache, dream_k)` once on the main thread in `_adopt_lib()`, sharing a single global `tex_cache: Dictionary` across all biomes.
   - Register tall architectural species (`H >= 7 m`) with `KratorImpostor` octahedral far-cards and match `xa_bushes.gd` / `forest_far` canopy albedo & normal tints to the biome's crown palette.

5. **Drive Selection by Continuous Physical Fields (Never `match station_id:` Alone)**:
   - Parameterize flora guilds, stage caps, snow/thermal melt, rock/serac tiers, heat shimmer, sand devils, and fauna habitats by continuous sphere-frame fields:
     - Barometric pressure (`xa_climate_hud.gd`): $P(y) = 1.60 \cdot \exp(-y / 8000.0)\ \text{atm}$
     - Live air temperature: $T(sx, sz, y, \text{day}, \text{hour})$ (`-6.5 °C/km` lapse + diurnal/seasonal swing)
     - Geothermal soil heat (`KTHERM`): `heat_at(sx, sz)` (`°C` above ambient)
     - Geochemical / ore / pH fields (`KRES` `geology.json`, `GALV_PHYS` pH `1.6..4.5`, evaporite brine proximity, basalt hardness `h >= 0.45` for `KSPAN` cable anchors)
     - Slope, cavity AO, sun azimuth (South-Rim heliotropic `rr_sun_rosette`), and prevailing wind vector (`rr_sailwort`, krummholz, barchan/star dune slipfaces).
   - **Mandatory Bare-Strata Cliff Exclusion (`1 - cliff`) & 5-Layer `KSTRATA` Budget**: Multiply tree and floor-plant guild weights by `1.0 - smoothstep(0.80, 0.96, slope) * smoothstep(0.30, 0.60, rock)` so canyon walls, escarpments, and layered badland faces remain bare bedded rock (verified with a steep-strata negative probe), keep splat grounds within the `5`-layer `KSTRATA`/`KGROUND` limit, and cast distant sky/horizon silhouettes strictly from real regional terrain (`0` painted volcano/mountain backdrop landmarks).

6. **3-Tier Near / Mid / Far Geological LOD & Sky-Coupled Zero-Glow Atmosphere**:
   - Stream 3D rock, yardang, hoodoo, serac, needle, and megablock MultiMeshes across Near (`0–260 m`), Mid (`260–1,100 m`), and Far ridge/skyline silhouettes (`1.1–2.4+ km`) with slope-hugging basal skirts (`catch_bowl_rock.gdshader`) and float32 `far_nc_tex` normals + multi-ring cavity AO.
   - Interpolate local fog tint/density and daytime thermal mirages/shimmer smoothly by camera altitude, insolation, & SDF weight while keeping `volumetric_fog_emission = Color.BLACK` and `volumetric_fog_emission_energy = 0.0` at all hours (`0` night-sky haze glow).

7. **Floating-Origin Ring-Pooled Fauna, Caravans, Food-Web Ledger & `KHazardWorld` (`280 m` / `620 m` Dual Rings)**:
   - Never instantiate thousands of `Node3D` animals or caravans across a `100 km` map at boot.
   - Partition the active disk around the walker into order-free deterministic `64 × 64 m` sphere cells `(ci, cj) = floor(sphere_xz / 64.0)` seeded via `KRand.cell(BIOME_SALT, ci, cj)` (`plan_cell`, `pose_at_minute` in `xa_fauna_world.gd`), using dual rings: `280 m` active / `320 m` recycle for walkers & swimmers and `620 m` active / `680 m` recycle for high-soaring flyers & large lake swimmers.
   - Acquire/recycle pooled articulated `Node3D` rigs (`ensure_prototypes` separated from `_spawn_animal`), stand feet on drawn mesh triangles (`a,b,c` / `b,d,c`), couple predator populations to `XsDanger` encounter rates and an annual Lotka-Volterra food-web ledger (`step_food_web_days`), respect `KHazardWorld` (`heat`, `acid`, `poison`, `sink`, deep water), and step animation LOD at `60 Hz` (`< 90 m`), `20 Hz` (`90–200 m`), and `6 Hz` (`> 200 m`).

## 2. The 8-Point Open-World Readiness Checklist (For Every Biome Build)

- [ ] `build_prototypes(protos, by_species)` is stateless, off-thread safe, and emits all 5 growth stages (`seedling`..`veteran`).
- [ ] `dress_materials(protos, repo, tex_cache, dream_k)` uses 100% 1K PBR maps via caller-supplied `tex_cache` (`0` untextured primitives, `0` illegal emissive materials).
- [ ] Guild selection runs on continuous `(P_atm, T_c, heat_c, slope, moisture, ore_pH)` helpers rather than `station_id` switches.
- [ ] Ground/cliff strata evaluate at world-stable `ps0` with Near/Mid/Far octave damping.
- [ ] 3-tier Near / Mid / Far rock, yardang, serac, or megablock MultiMeshes prevent bald `1–2.5 km` skylines.
- [ ] `xa_<biome>_sites.gd :: place(region)` runs *before* `carve_rivers()` and returns `{want, placed, outside, notes}` with `outside == 0`.
- [ ] Fauna & caravan spawners separate prototype loading from pooled ring spawning, project glossy 3D eyes (`roughness <= 0.04`), and enforce cultural/biome fauna boundaries.
- [ ] **5-Part Negative-Paired Audit (`godot/tests/xanadu_<biome>_test.gd`) + 1080p Vulkan Forward+ Visual Audit**:
  1. SDF mask inside at all canonical station anchors (*negative*: `3–4 km` outside -> `weight == 0.0, d > 0`).
  2. Full species/guild coverage (*negative*: `1,200` picks `4 km` outside -> `0` biome picks; zero guild leakage across Rift horst scarps or treeless `> 6.5 km` / hyper-saline / `>= 62 °C` zones).
  3. Streamed lattice instantiation via `flora._compute_staged_lattice(scene_pt)` (*negative*: `4 km` outside -> `0` instances).
  4. Ecotone border smoothness across `60 m` bins (`max_step <= 0.30`, `>= 3` mixed bins; *negative*: `band = 0, jitter = 0` -> step `> 0.40`).
  5. Sited landmarks `outside == 0` + non-headless `1920×1080` Vulkan Forward+ RTX screenshots inspected via `read_file` at every station anchor, ecotone border, and `01:30` night sky.

## 3. Sweep 2026-12-16 Additions (the water rollout on the drawn Xanadu sphere)

- **Measure a "seamless" claim as a number, with its negative (§2)**: the one-Ālph check measures the run's first row against the cascade's foot (22 m) and the worst gap between rows (21 m); its negative removes the lead and re-measures (379 m). (sweep 2026-12-16, water-rollout)
- **Stage 2, river carve: water dipped under stepped beds**: a carved bed falls in steps, and ribbon rows 8 m apart ran straight from over a step's lip to below its foot, so ground broke through the water (the Girin headwater, the Keb Riwa). `es_ground._ribbon_fill` adds rows wherever the ground between two rows stands over the straight water (01fc6ae80). Check any ribbon or polyline water laid over a non-monotone bed (`catch_bowl_network`, `ehighlands_network` ribbons). (sweep 2026-12-16, water-rollout)
- **Stage 3, strata on sheer faces**: a heightfield wall that falls hundreds of metres in one cell, oblique to the grid, shades in vertical stripes. Shade it by its own face (class a triangle steeper than about 55° by its face on `rock_triplanar` grounds; face-laid mottle and merged beds in the shader), and square sited sheer walls with a `_wall_normal` hook (71fc467b6, c32562b11; detail in godot-worldbuilding pitfalls §42). (sweep 2026-12-16, water-rollout)
- **Stage 7, perf: collision without a hitch**: build collision point sets on a `KWorkers.track` worker, add shapes within a 3 ms frame budget, and bring the ground in as four quarter heightmaps on a new body swapped whole (e890ba014: 121 ms to 3.9 ms worst frame; `river_rapids_test` 20/20). (sweep 2026-12-16, water-rollout)
- **Environment check before trusting a `--drawn` run**: the junction `godot/data/xanadu-drawn` pointed into a deleted worktree, so every `--drawn` run loaded with no ground and wrote a 1 GB log of `p_offset` errors. Check the ground loaded, filter `p_offset < 0` lines, and cap each log at 50 MB. (sweep 2026-12-16, water-rollout)

## 4. Sweep 2026-12-17 Additions (the rocks, the air at dusk)

- **The rock packs stream through `KRockStream`** (`krator/rocks/`, README there): planned per cell from the ground's own queries (talus, meadow, riverbed near; erratic and outcrop far), never on a face (`up < 0.80 - slope_shift`, the ground shader's own line), a keep-out, a trail or under water; seated with every low support point at or under the ground. A world gives it keep-out rects (every station's box: rule 8, its own builder places its rock; the town cuts) and discs (the towns' footprints). Stations placed by another pass (xanadu_open's Twins and Catch, `twins_sites`) are not in the region's `sites`: add their boxes to the keep-outs. The meshes are licensed: without the submodule the streamer stays idle. (sweep 2026-12-17, asset-intake)
- **The mist in xanadu_open**: the mist floor is `KratorAir.floor_round` on the region's `height_at` and `lake_at`: the second-lowest of 17 samples within 1.2 km of the camera, re-sampled every 60 m (5d684103e; `--mist-lake-floor` is the old `min(ground, -520)` within 30 km, for an A/B). `xa_look.gd` scales the mist by 0.85, and by a further `mist_evening` 0.22 after noon. Read both before tuning `kair.keys()` for Xanadu. `lake_at` answers inside a lake's bounding box, not only over its water (below Theodiga's dam it returns -530 where the ground is -720): never use it to decide whether a point is wet. (sweep 2026-12-17, dusk-mist, dusk-mist-open)

- **A block that is exactly 0 near the eye can be compiled out of the near chunks** (THE NEAR BUILD, 2026-12-17): the ground's far forest is 0 within `forest_fade.x`, so chunks wholly nearer (flat distance to the farthest corner, under the shader's 3D `eye_d0`) draw `es_ground.gdshader` with `NEAR_BUILD` true (`xa_region_ground.gd`; `--no-near-lite`; the gate's `gshader:nearlite_off`). A uniform that only skips a block saves little: the compiler sizes the shader for its heaviest path. Prove such a build two ways: an A/B against a baseline beside it in one run (0.4 ms here), and shots on and off that differ less than two runs of the same build. Erehwon's city_block with its full lake pack is bound by render CPU (about 7,500 draws, 16-20 ms), so MSAA off gains only 2-5 fps: HANDOFF-OPEN-WORLD-PERF-2026-12-14.md, its 12-17 section. **Before measuring a settlement, check its git-ignored kit pack is there** (`godot/data/xanadu-lake/kits` for Erehwon): without it the city draws as MassingFallback boxes, the draws halve and every number is wrong. (sweep 2026-12-17, Erehwon perf)
- **An overcast stop**: `--cover=<0..1>` (`xa_look.gd`) sets the sky's cover with no rain fx; use it for overcast shots and as a perf stop (`xanadu_open_perf.gd -- --drawn --cover=0.85`). Since 53a1f023f the lake and glossy surfaces reflect the cloud deck and the ambient dims under it. (sweep 2026-12-17, cloud-reflections)
- **The FX effects in the open world are on by default and switchable**: `--fx-off=a,b|all` (`KFxSwitch`): town fire picks (at most 8 a town), the bonfire's heat haze, rain splashes, weather cover (60 m round the camera, off on the low tier), lightning, the aurora in cold climates, playa cracks. door_transition with all on: 97.2 fps against 97.6 off. (sweep 2026-12-17, fx-shaders)
- **Rocks in the Eastern Highlands and kept out of the drawn world's stations**: `ehighlands_open.gd` runs `KRockStream` on the Highlands' region ground (`--no-rocks`), kept out of every settlement's seat box, the cairns and megaliths, and off the trails (`EhTrails.trail_near`, an optional callable the scatter takes; `tests/third_party/ehighlands_rocks_test.gd`: 471 rocks, none in a keep-out, and the negative puts 53 in keep-outs). In xanadu_open the keep-outs are every station's gate box (`station_keep_rects`, `tests/third_party/xanadu_rock_keepouts_test.gd`), since the drawn region's `sites` is empty. `xanadu_sphere` (2 km samples) and `walk` have no region ground the planner reads. (sweep 2026-12-17, asset-intake)

## 5. Sweep 2026-12-17 Additions (the add-on ideas: roads, clouds, the ground's noise)

- **A town's ways as a graph and lanes** (`krator/kways.gd`, `KWays`): a laid plan's ways become a graph with junction mouths, trimmed strips, and keep-right lanes carts and caravans follow (`KWays.route`, `KWays.Follower`); Esper-style towns draw one patch per junction instead of overlapping strips (`es_town.gd`, `--no-junctions`). (sweep 2026-12-17, addon-ideas)
- **The road grade** (`krator/kroad_grade.gd`): a town's avenue and main ways levelled across through the region ground's carve hook (`set_road_grade`; `xa_region_ground.gd _carve_h` runs the town cuts, then the grade), so the chunks, the collision and `height_at` all agree; never over a river's bed or under the lake's edge, and never inside a building lot's footprint (`keep`). Erehwon builds it after its cuts (`xanadu_open.gd`, `--no-road-grade`); `tests/xs_erehwon_city_walk_test.gd` audits the cross-fall and the lots. (sweep 2026-12-17, addon-ideas)
- **Clouds in front of the scene are a host's choice**: `krator/sky.gd front_clouds` (off by default; Skyroost on). At a street-level stop the front pass draws only against far high ground and cost about 1.4 ms at Erehwon's city block; turn it on where one flies or peaks rise into the layer, and time it there. The sky's history pass (no fixed dither) is on everywhere. Skyroost's default cover (0.3) shows no clouds in its views: shoot clouds at `--cover=0.75`. (sweep 2026-12-17, addon-ideas)
- **The ground's value noise is not worth baking at 1 m**: a control map of its slow fields (seven 1024 px tiles round the eye) saved nothing at city_block (commit 2c750e796, removed in 28ca178a5; numbers in `HANDOFF-OPEN-WORLD-PERF-2026-12-14.md`). Look for the ground's cost elsewhere (its far forest, MSAA) before trying again. (sweep 2026-12-17, addon-ideas)

## 6. Sweep 2026-12-20 Additions (KLPLANT & Biome-Kit Fruit in the Open World)

- **Procedural tree fruit & hanging pods (`KFruit`, `godot/krator/fruit/`, 211ba5c18)**: `KLPlantSwap` attaches `KFruit` Hero (`0..25 m`) and normal-mapped Mid (`25..95 m`) surfaces by default (`KRATOR_LPLANT_FRUIT`, `=0` off; baked into `> 320 m` octahedral impostors via `IMP_VER`), and both `KratorBiome` (`biome_import.gd`) and `KratorWorld` (`world_import.gd`) upgrade exported 3D biome-kit fruit/hanging-pod `MultiMesh` items by default (`KRATOR_KIT_FRUIT`, `=0` off). Whenever porting a regional tree guild to KLPLANT, cross-check `biomes/FRUIT.md` and wire each fruiting species' `"fruit"` spec (`"bole"` for true cauliflory welded `0.06..0.10 m` inside trunk, `"branches"` for limb-hung pods like `cacao`, `"under_crown"`, or `"twig_tips"`).

## 7. Sweep 2026-12-22 Additions (the F1 dev note box, claude/dev-notes-box 8947070d2)

- **Fix it where you see it (`godot/krator/dev_notes.gd`)**: F1 in the open Xanadu grabs the frame, then opens a one-line box (Enter saves, Escape drops); the walker, camera and the host's F1 are held while it is open. A note is `notes/new/<stamp>.md` (the eye in the scene, sphere and local frames, the look and the ground it meets, hour, weather, fps, every town mount's state, the git head, the run's args, two repro command lines, the last 40 log lines), `<stamp>.png` and `<stamp>.shot.json` (one `--shot-batch` job at the same scene-frame eye and aim). On in the editor and repo runs; in `Krator.exe` only with `--notes` or `KRATOR_NOTES=1`; never headless. `tools/notes_watch.py` waits on `notes/new/` and prints `NOTE <path>`; the loop (read, reproduce with the note's shot command, fix, move to `notes/done/`) is in `godot/README.md`. A note's "mounted" means the mount's holder has children, not that the town is drawn yet (its LOD boxes may still show).

## 8. Adding a Region to Greater Xanadu (gx-west, `claude/gx-west-bbdc7f`, 2026-12-23)

- **The order that worked** (`openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md`): pins from the scale model, `bake_<region>.py` on `bake_se_expansion.py`'s functions with its own output folder and its own block in the drawn index, `--check`, then `--merge`; a region mask the ground shader, the flora and the flowers all read; the stations by their own builders (`xa_west_sites.gd`: `lay_grounds` before the rivers are carved, `place` after); rocks and lava as their own nodes; a test with negatives; shots.
- **Everything new is off without the region's index block** (`west_on` in the shader, `_west_on()` in the flora): a checkout that has not merged the bake draws what it drew.
- **The drawn data is git-ignored**: merging the code brings no ground. A fresh checkout runs the bake in full (`--merge` only merges tiles already in the bake's own output folder; `--index-only` rewrites ids, lakes and pins without touching a tile). Without it the region is silently absent.

## 9. Initial-Build Open-World Load-Time, Streaming & As-Built Spawn-Town Practices (sweep 2027-01-02)

- **Sub-60s Warm Interactive Open-World Startup Architecture**:
  1. **Final Viewport Specialization First**: Enable final `VoxelGI`, shadow settings, `VolumetricFog`, and AA *before* `KWarmup` (`dedup_base_materials = true`, `fast_proxy = true`), hold `LoadScreen.uncap_vsync_push()` / `reassert_uncap()` across all `_ready` setup stages, and throttle `RenderingServer.force_sync()` to `<= 30 Hz` during threaded resource loads.
  2. **Strictly Local Sync Settlement**: Settle only `settle_max_tile_lv = 0` (`START_SYNC_R <= 1.8 km`, `is_near_settled(1)`), defer `> 3.2 km` biome stations via `SiteGate.register_deferred` in interactive GPU runs (eager in `--headless` / `--shot-batch`), parse multi-MB `world.json` station heightmaps lazily on build, hoist thread-local tile lookups out of inner terrain sampling loops, cache derived town cuts/kits in `KBuildCache`, and honor `KWorkers.cancelled()` in background workers.
  3. **Spawn-Town Interiors Overlapped at High Priority & Background Megastructure Gating**: When spawning inside or near a major city (`d < 2.6 km`), launch its exterior + walkable colliders + raised 1K PBR interiors + shop signs + furnishings on a `high_priority = true` worker overlapped with terrain chunk `settle` (deferring 60+ individual `GLTFDocument` outdoor setpieces to post-Frame-1 streaming), snap `--start` walkers onto raised plinth floors (`_snap_walker_above_erehwon_floor`), gate heavy neighboring megastructures (`CitadelMount`) until the spawn city's living pass finishes, attach unseen indoor megastructure zones with `visible = false` *before* `add_child`, and defer BPTC `cook_rest` until within `320 m`.
  4. **Spatial-Chunked `visibility_range_end` (`64–128 m` Cells) & `O(1)` City-Scale Indexing**: Never put a `80–150 m` `visibility_range_end` on a city-wide `MultiMeshInstance3D` (Godot 4 measures distance from `transformed_aabb.get_center()`). Chunk into `64–128 m` cells and add `+ cell_m * 0.90` for 3D sloped terrain elevation spans. Bucket city-wide seat/fixture/household registries (`KSeats`, `RxLivingWorld`) by `room_id` and `16 m` spatial cells (`0` `O(N^2)` linear scans across 50k+ fixtures), and call `region.cache_end()` on exit during `fast_settle` runs so chunk caches flush even before far `16 km` rings finish.
  5. **As-Built Audit + Live `LoadScreen` Frame-1 Gate**: Audit every open-world city's as-drawn geometry against `O/H/D/R/U/P/F/S == 0` (`tests/erehwon_asbuilt_probe.gd`) and verify Frame 1 via interactive `LoadScreen` (`--windowed --resolution 1600x900 --no-focus ... --load-shot=<path>.png --quit-after-load`), never `--shot-batch` / `mount_now()` alone.
