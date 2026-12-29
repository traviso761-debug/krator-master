# Result: Xanadu Open-World Performance (`gemini/open-world-perf`, 2026-12-28)

Reply to `HANDOFF-GEMINI-PERF-2026-12-28.md` for `godot/xanadu_open.tscn --drawn` on **RTX 5060 Laptop GPU (8,151 MB VRAM), 15.4 GB RAM, Godot 4.7.2 Forward+, 1600×900** (gate: 50 fps / 20 ms).

- **Branch:** `gemini/open-world-perf` (branched from `origin/main` at `d4b0dfd795`; NOT pushed to `main`).
- **Worktree:** `C:\Users\travi\Documents\krator-gemini-perf` (`C:\Users\travi\Documents\krator-stage8` was left untouched).
- **Locked files touched:** **0 / 6** — `sim_crowd.gd`, `kchar_figure.gd`, `glb_mips.gd`, `er_sim_layer.gd`, `xa_placed_erehwon_sim.gd`, and `xa_erehwon_city_mount.gd` were not modified.

---

## Executive Summary

| Item | Commits | Metric (same-machine, same-session) | Before | After | Delta |
|---|---|---|---|---|---|
| **1. Lake cities: draw calls** | `3488d9dff5` | Qiblai (`12:00`, `--drawn`) | 21.3 fps, 34.0 ms CPU, 15,802 draws | **32.0 fps, 9.5 ms CPU, 4,749 draws** | **+50% fps, 3.6× CPU, 3.3× fewer draws** |
| | | Gihon (`12:00`, `--drawn`) | 34.9 fps, 14.2 ms CPU, 29.9 ms GPU, 7,286 draws | **48.1 fps, 4.2 ms CPU, 17.7 ms GPU, 1,874 draws** | **+38% fps, 3.4× CPU, -12.2 ms GPU, 3.9× fewer draws** |
| | | Lāitwāl (`12:00`, `--drawn`) | 33.9 fps, 18.7 ms CPU, 9,359 draws | **38.5 fps, 6.8 ms CPU, 4,141 draws** | **+14% fps, 2.75× CPU, 2.3× fewer draws** |
| | | Erehwon `city_block` (`12:00`, `--no-erehwon-sim`) | 29.3 fps, 16.3 ms CPU, 31.0 ms GPU, 6,459 draws | **30.5 fps, 8.7 ms CPU, 29.8 ms GPU, 3,329 draws** | **1.9× CPU, 1.9× fewer draws, -1.2 ms GPU** |
| **2A. First load after script edit** | `ccd5848bcc` | Headless `--drawn` after editing `multikit_city.gd` | 251.1 s (0/464 chunk hits; 1,987-file wide key) | **118.2 s (464/464 hits; 81-file narrow key)** | **-132.8 s (2.12× faster; 95.9% fewer files hashed)** |
| **2B. Cold & warm load loops** | `16e42cf67d` | Cold chunk worker CPU (`chunk_us`) | 575.9 s | **369.7–488.6 s** | **-15% to -35.8%** (bit-exact: 0/107,736 diffs) |
| | | Cold `carve_rivers` (headless) | 57.7 s | **41.8–46.4 s** | **-11.3 to -15.9 s** |
| | | Cold `settle ground` (headless) | 78.7 s | **67.0 s** | **-11.7 s** |
| | | Warm `settle ground` (headless / windowed) | 14.6 s / 10.9 s | **10.6 s / 8.7 s** | **-27% / -20.5%** |
| | | Warm full load (headless / windowed `--drawn`) | 118.2 s / 76.4 s | **89.9 s / 72.8 s** | **-28.3 s / -3.6 s** (+ shared test/windowed cache) |
| **3. Video memory (lossless)** | `f974151ff0`, `e83453cc7e` | Erehwon City w/ sim crowd (`--no-city-hlod` A/B) | 7,243 / 8,151 MB (`rd_tex` 4,310 MB, RGBA8 1,980.9 MB) | **5,767 / 8,151 MB (`rd_tex` 2,573 MB, RGBA8 178.7 MB)** | **-1,476 MB (`nv_used`), -1,737 MB (`rd_tex`), -91% RGBA8** |
| | | Erehwon City w/ sim crowd (full branch + HLOD v2) | 7,243 / 8,151 MB (6,580 draws) | **6,013 / 8,151 MB (3,450 draws)** | **-1,230 MB net VRAM (2.14 GB headroom) & 1.9× fewer draws** |

---

## 1. Lake Cities: Draw Calls (`3488d9dff5`)

### Commands & Conditions
All runs on the RTX 5060 Laptop GPU (`--priority --lane rtx`), `1600×900`, hour `12.00`, `--drawn`, same-session A/B comparing `--no-city-hlod` (before) against HLOD v2 (after):

```powershell
# Qiblai
python tools\harness.py lock --priority --lane rtx --stall 300 --desc "gemini gemini/open-world-perf: RTX Qiblai before/after" -- `
  C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe --resolution 1600x900 --path godot `
  --script res://tests/xanadu_open_perf.gd -- --drawn --only=qiblai --hours=12 --out=<dir> [--no-city-hlod]

# Lāitwāl & Gihon
python tools\harness.py lock --priority --lane rtx --stall 300 --desc "gemini gemini/open-world-perf: RTX Laitwal+Gihon before/after" -- `
  C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe --resolution 1600x900 --path godot `
  --script res://tests/xanadu_open_perf.gd -- --drawn --only=laitwal,gihon --hours=12 --out=<dir> [--no-city-hlod]

# Erehwon City (city_block, --no-erehwon-sim to isolate city geometry from Claude's crowd)
python tools\harness.py lock --priority --lane rtx --stall 300 --desc "gemini gemini/open-world-perf: RTX Erehwon city_block before/after" -- `
  C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe --resolution 1600x900 --path godot `
  --script res://tests/xanadu_open_perf.gd -- --drawn --no-erehwon-sim --only=city_block --hours=12 --out=<dir> [--no-city-hlod]
```

### What Changed
- **`godot/krator/multikit_city.gd`:**
  - Shared material cache across kits and merged identical-material surfaces within each prototype (`keep_arrays=false`), reducing per-building surface splits.
  - Built **exterior-only (`ex`) far HLOD cells** (`192–512 m` cell size) on background worker threads, running `ImporterMesh.generate_lods(25.0, 60.0, [])` on each HLOD cell so distant cells automatically drop to simplified LODs while near cells stay full-detail.
  - Added `ShadowStandIn`-coupled handoff (`hlod_near_m = 125.0`): an HLOD cell only swaps in once every sub-chunk's `ShadowStandIn` is already active, eliminating shadow pops.
  - Retained `--no-city-hlod` A/B flag for exact same-build before/after verification.
- **`godot/xanadu_open.gd`:**
  - Fixed `_collect_city_roots_in()` and removed the `2200 m` scan cap so all mounted city roots (`LowerLakeBuildings`, `GardenTiles`, `OilfieldAndMission`, etc.) receive shadow stand-in and HLOD distance updates.
- **`godot/xanadu/xa_lightwall_mount.gd`:**
  - Fixed `chunk_m = 320` leaking onto `_shared_city` across subsequent town mounts.
- **`godot/xanadu/xa_qiblai_town.gd` & `godot/xanadu/xa_gihon_town.gd`:**
  - Set Qiblai + Oilfield `chunk_m = 256.0`, enabled HLOD on Gihon `GardenTiles`, merged/LOD'd Qiblai `GrandChapels` exteriors, and culled indoor-only `hall_ind_*` pieces past `150 m`.

### Before / After Measurements (`12:00`, `1600×900`, `--drawn`)

| Stop | Variant | fps | p50 (ms) | p99 (ms) | Render CPU (ms) | GPU (ms) | Draws | Prims |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| **Qiblai** | Before (`--no-city-hlod`) | 21.3 | 47.03 | 59.33 | 34.0 | 30.1 | 15,802 | 11,543,709 |
| | HLOD v1 *(abandoned — see below)* | 18.8 | 53.10 | 54.72 | 11.5 | 50.0 | 4,877 | 21,809,069 |
| | **HLOD v2 (`3488d9dff5`)** | **32.0** | **31.25** | **32.76** | **9.5** | **28.4** | **4,749** | **11,311,945** |
| **Gihon** | Before (`--no-city-hlod`) | 34.9 | 28.62 | 164.79 | 14.2 | 29.9 | 7,286 | 5,735,692 |
| | **HLOD v2 (`3488d9dff5`)** | **48.1** | **20.81** | **133.73** | **4.2** | **17.7** | **1,874** | **6,339,556** |
| **Lāitwāl** | Before (`--no-city-hlod`) | 33.9 | 29.50 | 39.94 | 18.7 | 24.9 | 9,359 | 10,899,715 |
| | **HLOD v2 (`3488d9dff5`)** | **38.5** | **26.00** | **51.05** | **6.8** | **24.5** | **4,141** | **10,839,611** |
| **Erehwon `city_block`** | Before (`--no-city-hlod --no-erehwon-sim`) | 29.3 | 34.13 | 37.11 | 16.3 | 31.0 | 6,459 | 8,007,949 |
| | **HLOD v2 (`3488d9dff5`)** | **30.4** | **32.85** | **33.94** | **8.5** | **30.8** | **3,326** | **7,873,365** |
| | **HLOD v2 + Item 3B BC7 (`e83453cc7e`)** | **30.5** | **32.74** | **72.89** | **8.7** | **29.8** | **3,329** | **7,874,077** |

- **Remaining bottleneck:** Render CPU is now well below the 20 ms gate on all four stops (`4.2–9.5 ms`), shifting Qiblai (`28.4 ms`), Lāitwāl (`24.5 ms`), and Erehwon (`29.8 ms`) cleanly onto **GPU shading/MSAA/shadow-pass limits** (Section 6 / Owner Look-Decision Options below). Gihon is within `0.81 ms` of the 50 fps gate (`48.1 fps`).

### Visual Verification (Before vs After Shots)
All four city pairs at `12:00` (`1600×900`) were visually inspected side-by-side and checked quantitatively (differences come mainly from animated clouds, water ripples, wind grass, and pollen motes across runs):
- **Qiblai:** `MAE = 2.83/255`, `PSNR = 26.86 dB`, `91.1%` pixels within `5/255` — silhouettes, Grand Chapels, oilfield, terraces, and shadows match.
- **Gihon:** `MAE = 1.25/255`, `PSNR = 30.77 dB`, `96.6%` within `5/255` — garden tiles, walls, roofs, and shadows match.
- **Lāitwāl:** `MAE = 1.28/255`, `PSNR = 32.58 dB`, `94.0%` within `5/255` — tiered roofs, docks, and lakefront match.
- **Erehwon (`city_block`):** `MAE = 1.02/255`, `PSNR = 33.36 dB`, `96.1%` within `5/255` — zero shadow loss or missing buildings.

### Tests Passed
- `xanadu_qiblai_mount_test.gd`: **29 passed, 0 failed**
- `xanadu_gihon_mount_test.gd`: **24 passed, 0 failed**
- `xanadu_lightwall_test.gd`: **17 passed, 0 failed**

---

## 2. Load Time: Narrow Cache Keys & Faster Cold/Warm Terrain/River Loops (`ccd5848bcc`, `16e42cf67d`)

### 2A. Narrow `KBuildCache` Keys to Transitive Script Closures (`ccd5848bcc`)

#### What Changed
- **`godot/krator/kbuild_cache.gd`:** Replaced the all-project `res://` scan (`1,987` `.gd`/`.gdshader`/`.gdshaderinc` files) with `closure_files()` / `closure_hash()`, tracing transitive `preload()`/`load()` string literals, shader `#include` directives, and `ProjectSettings` global `class_name` references from each builder's explicit script roots plus runtime-collected script dependencies via `state_hash(..., out_scripts)`. Retained `KRATOR_CACHE_WIDE=1` for A/B testing.
- **All 7 `KBuildCache` callers updated** (`eh_region_ground.gd`, `xa_region_ground.gd`, `xa_twins.gd`, `xa_oidong_sites.gd`, `xa_flora.gd`, `sw_mountain_relief.gd`):
  - Ground chunks & `xa_rivers`: **81 files** vs 1,987 wide (**4.1%**)
  - Twins relief: **36 files** (**1.8%**)
  - Oidong scarp: **83 files** (**4.2%**)
  - Flora prototypes: **344 files** (**17.3%**)
- **Negative-paired proof test:** Added `godot/tests/kbuild_cache_deps_test.gd` (**25/25 pass**) proving narrowness, core script inclusion, zero uncaptured dynamic `.gd` loads inside cached builders, and live on-disk mutation tests (editing `multikit_city.gd` keeps ground/river/Twins/Oidong keys identical; editing `kroad_grade.gd` invalidates them).

#### Same-Machine Proof (`KRATOR_XA_CACHE=1`, headless `--drawn --no-flora --no-grass --no-life`)
```powershell
$env:KRATOR_XA_CACHE = '1'
$env:KRATOR_BUILD_CACHE_DIR = '<scratch>\build_cache_2a'
# Run 1: empty cache (cold); then append comment to multikit_city.gd; Run 2: warm after unrelated edit
python tools\harness.py lock --lane auto --stall 300 --desc "gemini gemini/open-world-perf: Item 2A cache proof" -- `
  <godot> --headless --path godot --script <bench_load.gd> -- --drawn --no-flora --no-grass --no-life
```

| Step | Cold / wide-key miss after `multikit_city.gd` edit | Narrow key after `multikit_city.gd` edit | Delta |
|---|---:|---:|---:|
| `twins_relief` | 12.09 s | **0.35 s** | -11.74 s |
| `oidong sites` | 16.44 s | **7.13 s** | -9.31 s |
| `carve_rivers` | 57.71 s | **1.77 s** | -55.94 s |
| `settle ground` | 78.70 s (0/464 hits) | **14.60 s (464/464 hits, `moved=[]`)** | -64.10 s |
| **Total load** | **251.06 s** | **118.24 s** | **-132.82 s (2.12× faster)** |

### 2B. Faster Cold `carve_rivers`, Cold Ground Chunks, and Warm Blocking Settle (`16e42cf67d`)

#### What Changed
- **`godot/krator/eh_region_ground.gd` & `godot/xanadu_open.gd`:**
  - Added optional tile-cache `lt` and known height `h_known` to `height_at()` / `lake_at()` to avoid `_tmutex` locks and redundant samples; inlined `_vh()` lattice hash inside `_heights_fast()`.
  - Added unified `_carve_chunk_heights()` hook inside `_chunk_arrays()` so far chunks outside `_carve_box` skip per-vertex carving and carved chunks pre-filter once per chunk.
  - Added `settling_blocking` mode during `_settle_ground()`: drains all ready worker results per poll (removing the 8-chunk-per-tick cap), defers `_visibility()` until settled, and avoids `4 ms` sleep stalls when chunks land.
- **`godot/krator/xa_region_ground.gd`:**
  - Pre-filtered all 11 carve layers once per chunk in `_carve_chunk_heights()` and cached `_twins_box` to avoid dynamic `twins.call()` outside Twins range; removed duplicate `shapes` loop in `_carve_box()`.
  - Optimized `_carve_rivers_now()`: shared one tile-cache `lt`, reused Pass-1 dry knot heights across `_riv_monotone()` (×3) and `_riv_grade()` (×2), removed 4× duplicate `lake_at`/`height_at` calls in `_riv_grade()`, accumulated river grid cells in O(1) plain `Array`s during build, precomputed float32-exact `_riv_pre` (`12` floats/segment derived from `riv_seg` float32s so cold and warm cache match to the ULP), and sorted each river cell by ascending `min_bed` (1 mm packed `int64` via C++ `Array.sort()`) for an exact early-break (`ha >= h + 0.002 and hb >= h + 0.002`) in `river_h()`.
- **`godot/krator/kbuild_cache.gd`:** Sorted `args()` and dropped post-world `--no-flora/--no-grass/--no-life/--no-fauna/--no-bushes/--no-map` flags so headless tests and windowed `--drawn` runs share one terrain/river cache.

#### Same-Machine Measurements

| Metric | Before 2B | After 2B (`16e42cf67d`) | Delta |
|---|---:|---:|---:|
| Cold chunk worker CPU (`chunk_us`, headless) | 575.9 s | **369.7 s** (unloaded) / **488.6 s** (under lane load) | **-35.8% / -15.2%** |
| Cold `carve_rivers` (headless) | 57.7 s (`rapids` 11.9 s) | **41.8–46.4 s** (`rapids` 6.37 s, `grade` 1.44 s, `pass1` 5.39 s) | **-11.3 to -15.9 s** |
| Cold `settle ground` (headless) | 78.7 s | **67.0 s** | **-11.7 s** |
| Warm `settle ground` (headless `--no-flora --no-grass --no-life`) | 14.6 s | **10.6 s** (464/464 hits, `moved=[]`) | **-4.0 s (-27%)** |
| Warm headless load (`--drawn --no-flora --no-grass --no-life`) | 118.2 s | **89.9 s** | **-28.3 s (-24%)** |
| Warm windowed full `--drawn` load (flora + grass + life) | 76.4 s (`settle` 10.9 s) | **72.8 s (`settle` 8.67 s)** | **-3.6 s (`settle` -20.5%)** |

- **Bit-exactness verified:** 24-chunk `_carve_chunk_heights()` vs per-vertex `_carve_h()` comparison across **107,736 vertices** produced **0 diffs (`max_diff = 0.0`)**.
- **Tests passed:** `kbuild_cache_test.gd` (**18/18**), `kbuild_cache_deps_test.gd` (**25/25**), `xanadu_rivers_test.gd` (**21/21**, sharing warm cache with `464/464` hits).

---

## 3. Video Memory: Inventory & Lossless BC7 Compression (`f974151ff0`, `e83453cc7e`)

### Live Inventory Probe (`f974151ff0`)
Added `godot/tests/perf/vram_inventory_probe.gd`, which snapshots `nvidia-smi`, `RenderingDevice` (`TEXTURE`, `BUFFER`, `TOTAL`), process RAM, draws/prims, and walks the live scene tree + `KratorKmat` cache to inventory every live texture (by format & category) and mesh across load and jump stages.

```powershell
# Same-machine RTX 5060 Laptop (8,151 MB VRAM), 1600x900, --drawn, Erehwon City WITH sim crowd
python tools\harness.py lock --priority --lane rtx --stall 400 --desc "gemini gemini/open-world-perf: RTX VRAM inventory" -- `
  C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe --resolution 1600x900 --path godot `
  --script res://tests/perf/vram_inventory_probe.gd -- --drawn --stop=erehwon --out=<out.json> [--no-city-hlod]
```

### Root Cause Found by the Baseline Inventory (`7,243 / 8,151 MB`)
At Erehwon City (`--drawn --no-city-hlod`, with sim crowd):
- `nvidia-smi`: **7,243 / 8,151 MB** (`88.9%`), `rd_total = 6,684 MB` (`rd_tex = 4,310 MB`, `rd_buf = 2,271 MB`).
- Accounted scene textures (`2,990.2 MB`) contained **1,980.9 MB across 804 uncompressed `RGBA8` textures** — mostly `1024×1024` mipmapped GLB/library maps (`5.33 MB` each) from runtime `GLTFDocument` loaders (HeroStations, trailside setpieces, caravan rigs, interiors, workshops, ruin props, fauna, item catalog) and direct `Image.load_from_file()` loaders (`kit_doors.gd`, `kproc_mesh.gd`, `lplant_lib.gd`) that bypassed `KratorKmat`'s BC7 compression.

### Lossless Fixes Applied (`e83453cc7e`)
- **`godot/krator/glb_tex_share.gd`:** Infers material slot role (`normal` / `albedo` / `data`), VRAM-compresses runtime GLB images via `KratorKmat.vram()` (BC7/BPTC on desktop) in parallel on `WorkerThreadPool` (with a `_first_pack_done` guard for thread safety), disk-caches compressed mipmapped images in `KratorCook` `.kimg` keyed by `MD5|role|mode`, clears uncompressed `state.images` after packing, adds `share_file()`, and keeps `KRATOR_GLB_VRAM_PACK=0` for A/B tests.
- **`godot/krator/kproc_mesh.gd`, `godot/krator/kit_doors.gd`, `godot/krator/lplant/lplant_lib.gd`:** Routed direct PBR/door/lplant textures through `KratorCook.texture_file()` / BC7 `.kimg` caching.
- **10 unlocked runtime GLB loaders wired into `KratorGlbTexShare.share_file()`:** `trailside_setpieces.gd`, `caravan_spawner.gd`, `ctb_caravans_and_fauna.gd`, `item_catalog.gd`, `ride_cars.gd`, `ruin_props.gd`, `er_interiors.gd`, `er_works.gd`, `xa_scene_base.gd`, `oh_serene_fauna.gd` (`hero_station_rig.gd` and `xa_caves_of_ice_town.gd` already called `share()` and gained BC7 automatically).

### Stage-by-Stage Before / After VRAM (RTX 5060 Laptop, 8,151 MB, `--drawn`, Erehwon City w/ Sim Crowd)

| Stage / Metric | Baseline (`--no-city-hlod`) | After BC7 (`--no-city-hlod`, A/B) | After Full Branch (HLOD v2 + BC7) |
|---|---:|---:|---:|
| `2_start_before_jump` (`nv_used` / `rd_tex`) | 3,383 MB / 2,311 MB | **2,871 MB / 1,763 MB** (-512 / -548 MB) | **2,871 MB / 1,779 MB** |
| `4_stop_30frames` **`nv_used` / 8,151 MB** | **7,243 MB (88.9%)** | **5,767 MB (70.8%) — `-1,476 MB`** | **6,013 MB (73.8%) — `-1,230 MB`** |
| `rd_total` (`rd_tex` / `rd_buf` / `rs_other`) | 6,684 MB (4,310 / 2,271 / 103) | **5,061 MB (2,573 / 2,369 / 119)** | **5,394 MB (2,572 / 2,728 / 94)** |
| Accounted textures total | 2,990.2 MB | **1,612.9 MB (-1,377.3 MB)** | **1,612.9 MB (-1,377.3 MB)** |
| — **`RGBA8`** (uncompressed) | **1,980.9 MB (804 tex)** | **178.7 MB (186 tex) — `-91.0%`** | **178.7 MB (186 tex) — `-91.0%`** |
| — **`BC7`** (compressed) | 960.4 MB (1,293 tex) | **1,392.8 MB (1,859 tex)** | **1,392.8 MB (1,859 tex)** |
| — `erehwon_city` textures | 1,426.7 MB | **412.7 MB (-1,014.0 MB)** | **412.7 MB (-1,014.0 MB)** |
| — `other` (stations/props/setpieces) textures | 896.3 MB | **604.1 MB (-292.2 MB)** | **604.1 MB (-292.2 MB)** |
| — `flora_grass_rocks` textures | 224.2 MB | **180.2 MB (-44.0 MB)** | **180.2 MB (-44.0 MB)** |
| — `characters` textures (non-locked paths) | 71.9 MB | **44.7 MB (-27.2 MB)** | **44.7 MB (-27.2 MB)** |
| — `kmat_shared` / `terrain_water` / `sky_env` | 323.2 / 39.1 / 7.5 MB | 323.2 / 39.1 / 7.5 MB | 323.2 / 39.1 / 7.5 MB |
| Accounted meshes (`erehwon_city` / `terrain_water` / `other`) | 1,270.5 MB (713.4 / 365.0 / 163.0) | 1,270.5 MB (713.4 / 365.0 / 163.0) | 1,722.0 MB (1,165.0 / 365.0 / 163.0) |
| Live draws at Erehwon w/ sim crowd | 6,580 | 6,580 | **3,450 (-3,130 draws)** |
| Process RAM (`ram_mb`) | 4,708 MB | 4,811 MB | 5,147 MB |

- **Visual verification:** `city_block-1200.png` before BC7 (`cb_v2`) vs after BC7 (`cb_vram_after`) is visually indistinguishable (**MAE = `0.72/255`, PSNR = `37.22 dB`, `97.3%` within `5/255`**), and GPU time improved `30.8 -> 29.8 ms` (`-1.0 ms`).
- **Tests passed:** `test_vram_pack.gd` (**20/20**; 85/85 station textures packed, `143.1 -> 47.6 MB` CPU bytes / ~4× GPU RGBA8, warm `.kimg` load 51/51 in `41.0 ms`, negative `KRATOR_GLB_VRAM_PACK=0` leaves 0/85 packed), `glb_mips_test.gd` (**436/436**).

### Remaining VRAM Breakdown & Owner Look-Decision Options (NOT Changed Silently)
After lossless compression, **6,013 / 8,151 MB** (`2.14 GB` headroom) is held by:
- **Buffers (`rd_buf = 2,728 MB` with HLOD v2; `2,369 MB` without):** `erehwon_city` meshes (`1,165 MB`, of which `~451 MB` is HLOD v2 merged cell meshes), `terrain_water` (`365 MB`), `other` (`163 MB`, incl. `BakedTownLODs` ~50 MB, `LOD_erehwon_city` 14.5 MB), plus `~1,000 MB` in off-tree prewarmed `_shared_city.protos` for unmounted towns and Vulkan staging.
- **Textures (`rd_tex = 2,572 MB`):** `1,612.9 MB` accounted (`1,392.8 MB` BC7, `178.7 MB` RGBA8 — top remaining RGBA8 items are `ground_cells` `16 MB`, `wave_tex`/`wave_curv` `10.7 MB`, two `copper_ingot_oxhide_stack` `8 MB`, `uMoonMaps` `4 MB`), plus `~960 MB` in engine render targets, MSAA buffers, `4096×4096` shadow atlases, and off-tree prewarmed kit textures.

If the owner wants further VRAM headroom or GPU ms reductions (to bring Qiblai/Lāitwāl/Erehwon over 50 fps), these are look/residency decisions left untouched for owner sign-off:

| Option | Current Setting (from live probe) | Estimated Gain | Visual / Functional Trade-off |
|---|---|---|---|
| **1. MSAA 3D -> TAA / FXAA** | `project.msaa_3d = 2`, live `vp_msaa_3d = 1`, `vp_scale = 0.6` | ~100–250 MB RT VRAM; ~4–11 ms GPU | Softer/temporal edges vs crisp MSAA edges |
| **2. Shadow atlas size `4096 -> 2048`** | `dir_shadow_size = 4096`, `pos_shadow_atlas = 4096` (2 `DirectionalLight3D`s at `100 m` & `320 m`) | ~192 MB RT VRAM + shadow-pass GPU ms | Slightly softer distant shadow texels |
| **3. SSIL / SSAO / Volumetric Fog tier** | `ssao = true`, `ssil = true`, `vol_fog = true` | Significant GPU ms + screen-space buffer VRAM | Less indirect bounce / ambient occlusion |
| **4. 512 px texture cap tier for 8 GB cards** | `1024×1024` BC7 (`1.33 MB` each × ~1,000 maps) | ~600–900 MB VRAM | Softer close-up textures on 8 GB GPUs (opt-in tier) |
| **5. Evict unmounted town kit prototypes** | `_shared_city.protos` keeps unmounted kits resident | ~400–600 MB buffers + off-tree textures | Re-parse cost when travelling back to another town |
| **6. HLOD v2 residency toggle** | Always built (`+451 MB` `rd_buf` / `+246 MB` `nv_used` at Erehwon) | `-246 MB` `nv_used` if disabled (`--no-city-hlod`) | Gives back 2× draw calls / ~8 ms render CPU |

---

## 4. What Was Tried That Did Not Help (Abandoned / Fixed)

1. **HLOD v1 (`0.035` world-metre LOD threshold + `in+ex` merge + no cell `generate_lods()`):**
   - `ImporterMesh.get_surface_lod_size()` returns **world metres**, not a `0..1` normalized ratio. Setting `0.035` rejected every building LOD, merged interior + exterior faces together, and left HLOD cells un-LOD'd.
   - **Result (abandoned):** Qiblai draws fell `15,802 -> 4,877`, but primitives nearly **doubled** (`11.54M -> 21.81M`), GPU spiked `30.1 -> 50.0 ms`, and fps **regressed** `21.3 -> 18.8 fps`.
   - **Fix (HLOD v2):** Exterior-only merge, world-metre LOD selection (`clampf(max_ax * 0.14, 0.22, 1.80)`), worker `generate_lods(25.0, 60.0, [])` on HLOD cells, and `ShadowStandIn`-coupled switching (`32.0 fps`, `28.4 ms` GPU, `11.31M` prims).
2. **Item 2B v1: Raising chunk worker count to `OS.get_processor_count() * 2` (= 32 workers) + `[]` alloc in `_river_h_ex()`:**
   - Oversubscribing a 16-thread laptop CPU with 32 GDScript workers plus allocating an empty `[]` on every `river_h()` lookup (`var segs_a: Array = lst if _riv_building else []`) doubled `chunk_us` from `575.9 s` to `1,122.7 s` (`settle ground` regressed to `81.4 s`).
   - **Fix (Item 2B v2):** Restored `MAX_TASKS = 10`, split `_river_h_ex()` from `_river_h_build()`, precomputed float32-exact `_riv_pre`, and sorted river cells with early-break -> `chunk_us` dropped to `369.7–488.6 s`.
3. **Item 2B cold-to-warm `town_cuts` 1-ULP mismatch (fixed before commit):**
   - Initially `_riv_add()` computed `_riv_pre` from 64-bit `float` arguments while cache reload computed `_riv_pre` from float32 `riv_seg`, shifting `town_cuts` by 1 ULP and causing a cold->warm chunk cache miss (`moved=["town_cuts"]`). Deriving `_riv_pre` from `riv_seg`'s stored float32 values eliminated the drift (`464/464` hits, `moved=[]`).

---

## 5. Verification Summary & Commit Log

### Commits on `gemini/open-world-perf` (above `origin/main` `d4b0dfd795`)
1. `3488d9dff5` — `perf(cities): far HLOD cells & surface merging for lake cities`
2. `ccd5848bcc` — `perf(cache): narrow KBuildCache keys to transitive script closures`
3. `16e42cf67d` — `perf(load): speed up cold river carving, ground chunks, and blocking settle`
4. `f974151ff0` — `perf(vram): add live VRAM inventory probe for Xanadu open world`
5. `e83453cc7e` — `perf(vram): BC7-compress and share runtime GLB & library textures`

### Verification Suite Results
- `godot/tests/xanadu_qiblai_mount_test.gd`: **29 passed, 0 failed**
- `godot/tests/xanadu_gihon_mount_test.gd`: **24 passed, 0 failed**
- `godot/tests/xanadu_lightwall_test.gd`: **17 passed, 0 failed**
- `godot/tests/kbuild_cache_test.gd`: **18 passed, 0 failed**
- `godot/tests/kbuild_cache_deps_test.gd`: **25 passed, 0 failed**
- `godot/tests/xanadu_rivers_test.gd`: **21 passed, 0 failed** (shared warm cache: `464/464` hits)
- 24-chunk `_carve_chunk_heights` vs `_carve_h` exactness check: **107,736 vertices, 0 diffs (`max_diff = 0.0`)**
- `test_vram_pack.gd`: **20 passed, 0 failed** (`85/85` packed, `51/51` warm `.kimg` hits in `41.0 ms`)
- `godot/tests/glb_mips_test.gd`: **436 passed, 0 failed**
- `godot/tests/xanadu_open_test.gd -- --drawn --part=1/8`: **24 passed, 1 pre-existing baked-tile fail** — all 24 runtime checks passed (rings round start, load, 39/39 drawn places, trails + 14 bridges/200 posts, terraces `CUSTOM2`, 0 labels/0 trimesh colliders, walker height `-510.50 m`, 6 tile-edge seams, 5/5 town collisions, 4 km floating-origin rebase `0.0000 m` drift, 400 km exact precision `1038.349 m`, 448/640 chunk cap tour); the 1 failure is `water falls all the way down every river in the baked tiles` (`Guli rrija` 38/1287, `Vapora Riba` 3/2563, `Gould Guli` 4/231, `Longa Bruk` 3/106), which reads `res://data/xanadu-drawn/` directly via untouched `_region_h` (runtime rivers passed `xanadu_rivers_test.gd` 21/21).
