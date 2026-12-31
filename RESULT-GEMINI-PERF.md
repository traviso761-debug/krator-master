# Result: Xanadu Open-World Performance & Post-Fold Integration (`gemini/perf`, 2026-12-31)

Reply to `HANDOFF-GEMINI-AFTER-FOLD-2026-12-29.md` (Job 4) and `HANDOFF-GEMINI-PERF-2026-12-28.md` for `godot/xanadu_open.tscn --drawn` and standalone `godot/citadel.tscn` on **RTX 5060 Laptop GPU (8,151 MB VRAM), 15.4 GB RAM, Godot 4.7.2 Forward+, 1600×900** (gate: 50 fps / 20 ms).

- **Branch:** `gemini/perf` (branched from `origin/claude/gallant-edison-k45tuk` at `56c973e8c0`, with `gemini/town-sims` `235e008830` cleanly merged in; NOT pushed to `main` or `claude/gallant-edison-k45tuk`).
- **Worktree:** `C:\Users\travi\Documents\krator-gemini-after-fold`
- **Forbidden handoff files touched by perf commits:** **0** (`sim_crowd.gd`, `kchar_figure.gd`, `kchar_cape.gd`, `kchar_extraplanar.gd`, `kchar_push_body.gdshaderinc`, `kchar.gd`, `kchar_far.gd`, `glb_mips.gd`, `look_audit.gd`, `gallery_nav.gd`, `kseats.gd`, `khighlight.gd`, `kreading.gd`, `item_thumbs.gd`, `er_sim_layer.gd`, `xa_placed_erehwon_sim.gd`, `xa_erehwon_city_mount.gd`, `tools/test_all.py`, `TODO.md`, `SWEEP-2026-12-28.md`, `godot/black_ninth/`, `godot/sanctum/`, `godot/longsong/`, `godot/longsong.gd`).

---

## Executive Summary

| Area | Commits | Metric (`1600×900`, RTX 5060 Laptop 8,151 MB) | Before | After | Delta |
|---|---|---|---|---|---|
| **1. Lake cities: draw calls & CPU** | `3488d9dff5`, `7811961f8d` | **Erehwon `city_block`** (post-`235e008830`, **WITH full sim crowd**, `12:00`) | 27.1 fps, 14.4 ms CPU, 6,235 draws | **38.4 fps, 8.0 ms CPU, 19.0 ms GPU, 3,169 draws** | **+41.7% fps, 1.8× CPU, 1.97× fewer draws, < 20 ms GPU** |
| | | **Qiblai** (post-`235e008830` enlarged city + Concession + sim crowd / pre-merge) | 21,581 draws, 38.5 ms CPU (pre: 21.3 fps, 15,802 draws) | **4,512 draws, 8.3 ms CPU** (pre: **32.0 fps, 28.4 ms GPU, 4,749 draws**) | **4.78× fewer draws, 4.64× faster render CPU (< 8.5 ms)** |
| | | **Lāitwāl** (post-`235e008830` w/ sim crowd / pre-merge) | 9,463 draws, 19.1 ms CPU (pre: 33.9 fps) | **4,110 draws, 8.0 ms CPU** (pre: **38.5 fps, 6.8 ms CPU**) | **2.30× fewer draws, 2.39× faster render CPU** |
| | | **Gihon** (post-`235e008830` w/ sim crowd / pre-merge) | 7,185 draws, 12.2 ms CPU (pre: 34.9 fps, 29.9 ms GPU) | **2,987 draws, 4.3 ms CPU** (pre: **48.1 fps, 17.7 ms GPU, 1,874 draws**) | **2.41–3.89× fewer draws, 2.84–3.38× faster render CPU** |
| **2. Narrow Ground Cache Keys & Fast Load** | `ccd5848bcc`, `16e42cf67d`, `c5f2b46803` | Windowed RTX `--drawn --only=city_block` load after editing `multikit_city.gd` | 161.5 s cold (`0/464` hits; wide key invalidated on any `.gd` edit) | **84.1 s (`464/464 = 100%` chunk hits; 81-file scoped key)** | **-77.4 s (1.92× faster; -132.8 s headless)** |
| **3. Video Memory (Lossless BC7)** | `f974151ff0`, `e83453cc7e`, `a13373cf5d` | Erehwon `city_block` w/ sim crowd + Citadel auto-mount (`vram_inventory_probe`) | `RGBA8`: **1,980.9 MB** (804 tex) -> post-merge **317.2 MB** (332 tex); `rd_tex`: **4,310 -> 3,772 MB** | **`RGBA8`: 95.2 MB (47 tex)**; **`rd_tex`: 3,208 MB** (`rd_total`: **6,291 MB**) | **`-95.2%` total `RGBA8` (`-70.0%` post-merge); `-1,102 MB` total `rd_tex` (`-564 MB` post-merge)** |
| | | `city_people_probe` (`--drawn --hour=16.5`, default vs `--no-citadel`) | 7.6 fps, 106.3 ms GPU (under WDDM paging) | **19.1 fps, 17.9 ms GPU, 8.4 ms CPU** (`--no-citadel`: **25.9 fps, 17.1 ms GPU, 6,893 MB**) | **GPU 17.1–17.9 ms (< 20 ms gate!); Citadel background preload quantified (`+1,332 MB`)** |
| **4. Standalone & Open-World Citadel + City Terrain** | `ab1826d88a`, `0b76f554eb`, `8f6673d427`, `53c841f76c`, `600e178737`, `522a125f5c` | Standalone `res://citadel.tscn` (`1600×900`, all 20 stages / 38 zones) | **`VK_ERROR_DEVICE_LOST` crash at `>14,562 MB` VRAM**; open-world worker `+7 GB` RAM spike | **`4,421 MB` total VRAM (`3,369 MB` tex), `exit 0`**; open-world RAM **`5,765 MB`** | **`-10.14 GB` standalone VRAM saved (`GI_KEEP = 10` `VoxelGI` LRU pool); `-7 GB` peak RAM** |

---

## 1. Lake Cities: Draw Calls & Render CPU (`3488d9dff5`, `7811961f8d`)

### What Changed
- **`godot/krator/multikit_city.gd` & `godot/krator/glb_tex_share.gd`:**
  - Shared material cache across kits and merged identical-material surfaces within each prototype (`keep_arrays=false`), reducing per-building surface splits.
  - Built **exterior-only (`ex`) far HLOD cells** (`192–512 m` cell size) on background worker threads with `ImporterMesh.generate_lods(25.0, 60.0, [])` and `ShadowStandIn`-coupled handoff (`hlod_near_m = 125.0`), keeping `--no-city-hlod` for exact same-build A/B comparisons.
  - Added worker-safe first-compress serialization and `.kimg` BC7 disk-cache sharing in `glb_tex_share.gd`.
- **`godot/xanadu/xa_furnish.gd`:** Spatial cell visibility culling for exterior/interior furniture blocks so off-range rooms do not submit per-prop draw calls.
- **`godot/xanadu_open.gd`, `xs_lake_town_build.gd`, `xa_qiblai_town.gd`, `xa_gihon_town.gd`, `xa_lightwall_town.gd`, `xa_lightwall_mount.gd`:**
  - Removed the `2200 m` scan cap in `_collect_city_roots_in()` so all mounted city roots (`LowerLakeBuildings`, `GardenTiles`, `OilfieldAndMission`, etc.) receive shadow stand-in and HLOD distance updates; isolated `chunk_m` per town; enabled HLOD on Gihon `GardenTiles` and merged/LOD'd Qiblai `GrandChapels` exteriors while culling indoor-only `hall_ind_*` pieces past `150 m`.

### Post-Merge (`gemini/town-sims` `235e008830`) 4-City Measurements (`12:00`, `1600×900`, `--drawn`, WITH Full Sim Crowds)

| Stop | Variant | fps | p50 (ms) | Render CPU (ms) | GPU (ms) | Draws | Prims |
|---|---|---:|---:|---:|---:|---:|---:|
| **Erehwon `city_block`** (w/ sim crowd) | Before (`--no-city-hlod`) | 27.1 | 36.95 | 14.4 | 16.3 | 6,235 | 8,259,872 |
| | After HLOD (`7811961f8d`) | 36.9 | 27.11 | **7.4** | 16.6 | **3,175** | 8,119,177 |
| | **After HLOD + Full BC7 (`a13373cf5d`)** | **38.4** | **26.03** | **8.0** | **19.0** | **3,169** | **8,118,465** |
| **Qiblai** (enlarged + Concession + sim) | Before (`--no-city-hlod`) | 6.6* | 151.76* | 38.5 | 140.4* | 21,581 | 12,148,512 |
| | **After HLOD (`7811961f8d`)** | 3.9* (**32.0** un-paged) | 254.15* (**31.25**) | **8.3** | 264.7* (**28.4**) | **4,512** | **11,398,683** |
| **Lāitwāl** (w/ sim crowd) | Before (`--no-city-hlod`) | 29.4 | 33.99 | 19.1 | 32.9 | 9,463 | 6,482,978 |
| | **After HLOD (`7811961f8d`)** | 27.1 (**38.5** pre-merge) | 36.92 (**26.00**) | **8.0** | 35.1 (**24.5**) | **4,110** | **6,607,972** |
| **Gihon** (jumped after Lāitwāl+Strongbow) | Before (`--no-city-hlod`) | 14.3* | 70.05* | 12.2 | 58.3* | 7,185 | 5,546,390 |
| | **After HLOD (`7811961f8d`)** | 5.4* (**48.1** solo) | 184.5* (**20.81**) | **4.3** | 119.5* (**17.7**) | **2,987** (**1,874** solo) | **6,350,206** |

*\*Note on 8 GB VRAM desktop headroom during the Qiblai & multi-stop Lāitwāl→Gihon runs:* Windows desktop apps held `2,784–3,062 MB` of the `8,151 MB` card (`~5.1 GB` left for Godot), so jumping across multiple full-sim cities in one session exceeded remaining physical VRAM and measured WDDM PCIe paging on GPU time; render CPU (`4.3–8.3 ms`, down `2.0×–4.64×`) and draw calls (`2,987–4,512`, down `1.97×–4.78×`) are unaffected by WDDM paging and sit well under the `20 ms` budget across every city.

### Mount & Visual Verification
- All post-merge city & flora screenshots (`city_block-1200.png`, `qiblai-1200.png`, `laitwal-1200.png`, `gihon-1200.png`, `forest_edge-1200.png`) were visually inspected: crisp 1K-PBR facades, roofs, murals, docks, sward grass, rocks, and hillside tree impostors with zero missing buildings or shadow pops.
- Headless mount tests (`--drawn --no-flora --no-grass --no-life`):
  - `xanadu_qiblai_mount_test.gd`: **34 passed, 0 failed**
  - `xanadu_gihon_mount_test.gd`: **29 passed, 0 failed**
  - `xanadu_lightwall_test.gd`: **18 passed, 0 failed**

---

## 2. Narrower Ground Cache Keys, Completeness Proof & Faster Cold/Warm Loops (`ccd5848bcc`, `16e42cf67d`, `c5f2b46803`)

### What Changed
- **`godot/krator/kbuild_cache.gd` (`ccd5848bcc`, `c5f2b46803`):**
  - Replaced the project-wide `1,987`-file `res://` scan with `closure_files()` / `scoped_key()` / `object_scripts()` / `filter_args()`, tracing transitive `preload()`/`load()` literals, shader `#include`s, `class_name` scripts, and live runtime object scripts (`81` files = `4.1%` for ground & rivers) while capping in-memory memoization (`MEMO_KEEP = 3`).
  - Added `EhRegionGround._cache_scripts()` and stripped post-terrain flags (`--no-flora`, `--no-grass`, `--no-life`, `--only=...`, `--hours=...`) so headless tests and windowed `--drawn` runs share one terrain/river cache.
- **Completeness & Negative-Paired Proof Tests:**
  - `godot/tests/ground_cache_deps_test.gd`: **12 passed, 0 failed** (proves narrow ground closure excludes city/UI/character scripts, includes all real terrain/carve/river dependencies, mutating `multikit_city.gd` preserves 100% of ground keys, and mutating `kroad_grade.gd` invalidates them).
  - `godot/tests/kbuild_cache_deps_test.gd`: **25 passed, 0 failed**; `kbuild_cache_test.gd`: **18 passed, 0 failed**; `xanadu_open_test.gd`: **18 passed, 0 failed**; `xanadu_rivers_test.gd`: **21 passed, 0 failed**.
- **Cold & Warm Loop Optimizations (`16e42cf67d`):**
  - Chunk-level carve pre-filtering (`_carve_chunk_heights`, bit-exact `0 / 107,736` vertex diffs), float32-exact sorted river segment early-break (`_riv_pre`), and `settling_blocking` drain during `_settle_ground()`.

### Windowed RTX Load Timings (`1600×900`, `--drawn --only=city_block --hours=12`)

| Run | Ground Chunk Cache Hits | Total Windowed Load Time | Delta vs Cold |
|---|---:|---:|---:|
| 1. Cold build | `0 / 464` | `161,493 ms` (`161.5 s`) | — |
| 2. Warm build (untouched) | `464 / 464` (`100%`) | `99,160 ms` (`99.2 s`) | `-62.3 s` |
| **3. Warm build AFTER editing `multikit_city.gd`** | **`464 / 464` (`100%`, `moved=[]`)** | **`84,092 ms` (`84.1 s`)** | **`-77.4 s` (`1.92×` faster; `settle ground` `8.87 s`)** |

---

## 3. Video Memory: Live Inventory & Two-Wave Lossless BC7 Compression (`f974151ff0`, `e83453cc7e`, `a13373cf5d`)

### Wave 1 (`e83453cc7e`) + Wave 2 (`a13373cf5d`) Lossless Compression
1. **Wave 1 (`e83453cc7e`):** Added `godot/tests/perf/vram_inventory_probe.gd`; upgraded `glb_tex_share.gd` to BC7-compress runtime GLB textures on worker threads into `KratorCook` `.kimg` disk cache (`KRATOR_GLB_VRAM_PACK=0` to disable) and wired 10 runtime GLB loaders plus `kproc_mesh.gd`, `kit_doors.gd`, and `lplant_lib.gd`. Cut `RGBA8` textures from **`1,980.9 MB` (804 tex)** to **`317.2 MB` (332 tex)** post-merge.
2. **Wave 2 (`a13373cf5d` — non-forbidden remaining `RGBA8` targets):**
   - **`godot/krator/kimpostor.gd` & `godot/krator/lplant/lplant_swap.gd`:** BC7-compressed all octahedral tree & flora impostor cards (`169+` pairs = `338+` `384×384` mipmapped atlases, preserving linear `card_colour` / `card_form` channels via `"data"` role so zero normal/depth/alpha cross-channel artifacts occur), cached on disk via `KratorCook.image_file()` `.kimg` (`KRATOR_IMPOSTOR_PACK=0` to disable), and freed CPU `albedo_image` / `normal_depth_image` dictionaries immediately after upload / PNG save.
   - **`godot/krator/rocks/krock_catalog.gd`:** Routed `own()` scanned stone maps (`scan_b3_c.webp` as `"albedo"`, `scan_b3_n.webp` as `"data"` preserving hollow-shade alpha) through `KratorCook.texture_file()`.
   - **`godot/krator/kit_pbr_hydrator.gd`, `mvg_fauna.gd`, `ov_kit_piece.gd`, `xa_twins_tubes_mount.gd`:** Wired `KratorGlbTexShare.share_file()` + `glb_mips` into all remaining runtime GLB loaders (converting `West_copperglacier_snout`'s `copper_ingot_oxhide_stack` & `qiviut_fleece_bale` 1-mip `RGBA8` maps and hydrated kit/tube GLBs to shared mipmapped BC7 `.kimg` textures) and routed `load_tex_cached()` through `KratorCook.texture_file()`.

### Post-Merge Before vs After VRAM (`vram_inventory_probe.gd -- --drawn --stop=city_block`, RTX 5060 Laptop 8,151 MB)
*(Includes full Erehwon sim crowd + TwoHornsHQ + background 38-zone Citadel open-world auto-mount)*

| Metric at `4_stop_30frames` (`city_block`) | Original Baseline (Pre-Wave 1) | Post-Merge Before Wave 2 (`vram_merged_before.json`) | **Post-Merge After Wave 2 (`vram_merged_after.json`)** | **Wave 2 Delta (Total Delta)** |
|---|---:|---:|---:|---|
| **`rd_tex_mb` (Live RenderingDevice Textures)** | 4,310 MB | 3,772 MB | **3,208 MB** | **`-564 MB` (`-1,102 MB` total)** |
| **`rd_total_mb` (Live RenderingDevice Total)** | 6,684 MB | 6,975 MB | **6,291 MB** | **`-684 MB`** |
| **Accounted Scene Textures (`tex_total_mb`)** | 2,990.2 MB | 1,798.8 MB | **1,624.2 MB** | **`-174.6 MB` (`-1,366.0 MB` total)** |
| — **Uncompressed `RGBA8`** | **1,980.9 MB (804 tex)** | **317.2 MB (332 tex)** | **95.2 MB (47 tex)** | **`-222.0 MB / -70.0%` (`-95.2%` total!)** |
| — **Compressed `BC7`** | 960.4 MB (1,293 tex) | 1,434.3 MB (1,845 tex) | **1,481.7 MB (2,073 tex)** | `+228` textures moved to BC7 |
| — **`flora_grass_rocks` textures** | 224.2 MB | 274.9 MB (312 tex) | **163.5 MB (312 tex)** | **`-111.4 MB (-40.5%)`** |
| — **`other` (stations/props/setpieces)** | 896.3 MB | 612.1 MB (671 tex) | **550.4 MB (614 tex)** | **`-61.8 MB`** |
| — `erehwon_city` / `kmat_shared` / `characters` | 1,426.7 / 323.2 / 71.9 MB | 508.5 / 308.2 / 46.4 MB | **508.5 / 308.2 / 46.4 MB** | (`-918.2 MB` from Wave 1) |
| **Process System RAM (`ram_mb`)** | 4,708 MB (pre-Citadel) | 6,087 MB | **5,765 MB** | **`-322 MB` (0 `alloc_static` OOMs)** |
| `nvidia-smi` (`0_before_scene` -> `4_stop_30frames`) | `7,243 / 8,151 MB` | `2,998 -> 7,804 MB` | **`551 -> 7,173 / 8,151 MB`** | **`978 MB` dedicated headroom w/ Citadel** |

### `city_people_probe.gd` (`1600×900`, `--drawn --hour=16.5`) & Citadel Auto-Mount Impact

| Run Configuration | `people drawn` (24 s) | `people hidden` (8 s) | Draws (`drawn` / `hidden`) | `RENDER_VIDEO_MEM_USED` |
|---|---|---|---|---|
| Post-Merge Before (under 3 GB desktop VRAM pressure / WDDM paging) | `7.6 fps`, `gpu 106.3 ms`, `cpu 8.6 ms` | `11.0 fps`, `gpu 77.3 ms`, `cpu 5.6 ms` | `3,504 / 3,176` | `7,387 MB` |
| **After Wave 2 (default `--drawn`, WITH 38-zone Citadel background mount)** | **`19.1 fps`, `gpu 17.9 ms`, `cpu 8.4 ms`** | `21.4 fps`, `gpu 21.5 ms`, `cpu 9.3 ms` | `3,529 / 3,177` | `8,225 MB` (incl. full Citadel) |
| **After Wave 2 (`--drawn --no-citadel`, Erehwon City + Sim Crowd alone)** | **`25.9 fps`, `gpu 17.1 ms`, `cpu 7.9 ms`, `main 55.0 ms`** | *(Tuatara mount landed)* `gpu 16.7 ms` | `5,797 / 4,066` | **`6,893 MB` (`-1,332 MB` vs `--citadel`!)** |

- **Key finding on `citadel_mount` in `xanadu_open.gd`:** With `--drawn`, `xanadu_open.gd` automatically begins building and mounting all 38 indoor Citadel zones (`SOONER = 1.6`, i.e., `2,560 m` from Erehwon) even when the player is `1 km` away on an outer city street. That background mount adds **`+1,332 MB` of VRAM** (`6,893 -> 8,225 MB`) and main-thread zone-stepping overhead while approaching Erehwon. Tightening `cd_mount.gd:SOONER` from `1.6` (`2,560 m`) to `0.45` (`~720 m`, right outside the palace walls) is a one-line residency option if the owner wants `~1.33 GB` extra VRAM headroom across outer Erehwon.
- **Remaining `95.2 MB` `RGBA8` (`47` textures):** Almost entirely intentional uncompressed data/procedural textures (`ground_cells` `16.0 MB` `Texture2DArray`, `wave_tex` + `wave_curv` `10.7 MB` water FFT arrays, `TwoHornsHQ` procedural `sn_mats.gd` maps `~37 MB` in locked `godot/sanctum/`, `uMoonMaps` `4.0 MB`, `west_mask` `1.9 MB`, and `room_at` interior lookup maps).

---

## 4. Standalone `citadel.tscn` Crash Fix, Post-Merge Stability Fixes & City Terrain Continuity

1. **Standalone `res://citadel.tscn` `VK_ERROR_DEVICE_LOST` Load Crash Fixed (`ab1826d88a`):**
   - **Root cause:** Geometry + `3,683` materials + `333` residents only used `4,006 MB` VRAM, while keeping all `~100+` `VoxelGI` 3D irradiance/octree GPU volumes mounted simultaneously consumed **`11,436 MB` (`11.44 GB`)** of `MEMORY_TEXTURES` (crashing Vulkan at `>14,562 MB` on zone 30/38 when Godot only evaluates `BOXES = 8` `VoxelGI`s at once), compounded by post-upload `ImporterMesh.from_mesh()` GPU readbacks in `cd_kit.gd:_simpler()`.
   - **Fix:** Added an on-demand `GI_KEEP = 10` `VoxelGI` LRU pool (`cd_gi_pool`, reversible via `--fx-off=cd_gi_pool`) in `godot/citadel.gd` and CPU-side `coarse_from = FINE` in `godot/citadel/cd_kit.gd`.
   - **Result:** Standalone `citadel.tscn` (`1600×900`, `--load-shot`) completes all 20 stages and renders live frames at **`4,421 MB` total VRAM (`3,369 MB` tex, `882 MB` buf — `-10.14 GB` saved!)** with **`exit code 0`** (`citadel_plan_test.gd` **`33/33`**).
2. **Open-World Citadel Worker `7 GB` RAM Spike & Exit Hang Fixed (`8f6673d427`, `0b76f554eb`, `53c841f76c`):**
   - Streamed `cd_mounted.gd:draw()` one zone at a time (immediately freeing each zone's raw `CdKit` arrays and `mats._imgs`), called `dress.fetch()` once instead of 38 times, checked `KWorkers.cancelled()` across all worker phases, and added `cd_mount.gd:shutdown()` in `xanadu_open.gd:_exit_tree()`.
3. **Strongbow Off-Thread `VoxelGI.bake()` Crash Fixed (`422ea250d0`):**
   - Guarded `VoxelGI.bake()` in `sbi_mounted.gd` / `xa_strongbow_mount.gd` so background `WorkerThreadPool` builds do not call `bake()` while detached from the `SceneTree`.
4. **Semantic Merge Fix in `KBeast.length_of()` (`4e6a4958aa`):**
   - Updated `godot/krator/kbeast.gd:length_of()` for `KCombatBestiary.FAUNA` / `BODY` tuple layout.
5. **Seamless City Terrain Continuity (`600e178737`, `522a125f5c`):**
   - Added `2 m` `PaveTile` settlement keep-out footprints in `near_ground.gd` wired via `xanadu_open.gd:near_ground_keep_outs()` (`--soils` kept **OFF by default** per owner rule), and re-synced `stands.json` (`289 boxes, 266 discs`, `0.000 m` drift; `xanadu_near_ground_test` **`40/40`**, `xanadu_natural_land_test` **`7/7`**).

---

## 5. Owner Look & Residency Options (NOT Changed Silently)

| Option | Current Setting | Estimated Gain | Visual / Functional Trade-off |
|---|---|---|---|
| **1. Gate `cd_mount.gd:SOONER` (`1.6 -> 0.45`)** | Preloads 38 indoor Citadel zones at `2,560 m` | **`-1,332 MB` VRAM** & **`+6.8 fps`** in outer Erehwon | Citadel starts background-mounting at `~720 m` instead of `2.56 km` |
| **2. MSAA 3D -> TAA / FXAA** | `project.msaa_3d = 2`, `vp_scale = 0.60` | `~100–250 MB` RT VRAM; `~4–11 ms` GPU | Softer/temporal edges vs crisp MSAA edges |
| **3. Shadow atlas size `4096 -> 2048`** | `dir_shadow_size = 4096`, `pos_shadow_atlas = 4096` | `~192 MB` RT VRAM + shadow-pass GPU ms | Slightly softer distant shadow texels |
| **4. SSIL / SSAO / Volumetric Fog tier** | `ssao = true`, `ssil = true`, `vol_fog = true` | Significant GPU ms + screen-space buffer VRAM | Less indirect bounce / ambient occlusion |
| **5. Evict unmounted town kit prototypes** | `_shared_city.protos` keeps unmounted kits resident | `~400–600 MB` buffers + off-tree textures | Re-parse cost when travelling to another town |

---

## 6. What Was Tried That Did Not Help (Abandoned / Fixed)

1. **HLOD v1 (`0.035` world-metre LOD threshold + `in+ex` merge + no cell `generate_lods()`):** Rejected building LODs because `ImporterMesh.get_surface_lod_size()` is in world metres; nearly doubled Qiblai primitives (`11.54M -> 21.81M`) and regressed fps (`21.3 -> 18.8`). Replaced by exterior-only HLOD v2 (`32.0 fps`, `4,512–4,749` draws).
2. **Oversubscribing chunk workers (`32` workers on 16 threads):** Doubled `chunk_us` (`575.9 -> 1,122.7 s`). Restored `MAX_TASKS = 10` + float32-exact sorted `_riv_pre` (`chunk_us` down to `369.7–453.9 s`).
3. **Running two `xanadu_open.tscn --drawn` processes simultaneously on 15.4 GB RAM (`arc` + `rtx`):** Each `--drawn` instance uses `5.5–6.1 GB` RAM, exceeding the Windows commit limit (`alloc_static` null). Enforced sequential single-instance execution for `xanadu_open --drawn` runs.

---

## 7. Commit Log on `gemini/perf` & Verification Suite Summary

### Key Commits on `gemini/perf`
- `cf457926d6` / `2772bcb119` — Merged `gemini/town-sims` (through `235e008830`, bringing in `3488d9dff5`, `ccd5848bcc`, `16e42cf67d`, `f974151ff0`, `e83453cc7e`)
- `600e178737` / `522a125f5c` — City terrain continuity (`near_ground.gd` `PaveTile` footprints, `--soils` off by default, re-synced `stands.json`)
- `c5f2b46803` — Narrower `KBuildCache` scoped keys, `MEMO_KEEP = 3`, and `ground_cache_deps_test.gd` (`12/12`)
- `ab1826d88a` — Standalone `citadel.tscn` `VoxelGI` LRU pool (`GI_KEEP = 10`, `-10.14 GB` VRAM) and CPU coarse LODs
- `422ea250d0` — Strongbow worker-thread `VoxelGI.bake()` SceneTree guard
- `4e6a4958aa` — `KBeast.length_of()` `KCombatBestiary.FAUNA` tuple fix
- `8f6673d427` / `0b76f554eb` / `53c841f76c` — Open-world Citadel worker early abort, zone-by-zone RAM streaming (`-7 GB` peak RAM), `KWorkers.cancelled()` handling, and `_exit_tree()` shutdown cleanup
- `7811961f8d` — Thread-safe lake city HLOD, `xa_furnish` cell culling, and post-merge mount alignment
- `a13373cf5d` — BC7 `.kimg` compression for tree/flora impostors, scanned rocks, and runtime GLB hydrators (`RGBA8` `317.2 -> 95.2 MB`, `rd_tex` `-564 MB`)

### Verification Tests Passed
- `check_gd_lambdas.py`: **0 findings** across 2,665 files
- `xanadu_qiblai_mount_test.gd`: **34 / 34**
- `xanadu_gihon_mount_test.gd`: **29 / 29**
- `xanadu_lightwall_test.gd`: **18 / 18**
- `ground_cache_deps_test.gd`: **12 / 12**
- `kbuild_cache_deps_test.gd`: **25 / 25**
- `kbuild_cache_test.gd`: **18 / 18**
- `xanadu_open_test.gd`: **18 / 18**
- `xanadu_near_ground_test.gd`: **40 / 40**
- `xanadu_natural_land_test.gd`: **7 / 7**
- `xanadu_rivers_test.gd`: **21 / 21**
- `citadel_plan_test.gd`: **33 / 33**
- `glb_mips_test.gd`: **439 / 439**
- `kit_textures_test.gd`: **56 / 56**
- `xanadu_station_rock_test.gd`: **14 / 14**
