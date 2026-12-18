# Hand-off: open-world frame rate (Xanadu sphere), 2026-12-14

For an outside reviewer (another model or engineer) with no history in this project. The goal is to find
further optimizations that keep the look. Everything below was measured on the integration branch as pushed
with this file.

## What we are trying to hit

- **Gate:** 50 fps (20 ms frame) at five camera stops, at three hours of the day (12:00, 16:20, 22:00).
  The gate is `godot/tests/xanadu_open_perf.gd`.
- **Machine:** NVIDIA GeForce RTX 5060 Laptop GPU, Godot 4.7.2 stable, Vulkan Forward+, vsync off,
  1600 x 900 viewport. The laptop GPU drifts 3–4 ms between runs and over a run, as it heats up and
  changes clocks. Compare options inside one run (the ablation tool below), not across separate runs.
- **Status:**
  - The full gate passed 6 of 15 the last time it was run with everything on, before MSAA dropped to 2x.
  - **door_transition** (62–77 fps) and **meadow** (54–63 fps) pass.
  - **city_block**, **water_ground** and **forest_edge** run 32–40 fps at noon and in the afternoon. They pass
    or come close at 22:00, when the sun's shadow work drops.

Latest single-hour numbers (noon, one run each, so expect a few ms of drift between rows):

| stop | MSAA 4x (before) | MSAA 2x (now the default) | GPU ms | render CPU ms | draws | primitives |
|---|---|---|---|---|---|---|
| city_block | 35.9 fps | 38.5 fps | 21–26 | 12–14 | 5,712 | 7.2 M |
| water_ground | 40.4 | 39.6 | 19–24 | 9–10 | 4,107 | 7.5 M |
| forest_edge | 37.0 | 37.4 | 23–27 | 8–9 | 3,271 | 5.7 M |
| meadow | 62.6 | 55.7 | 13 | 5 | 2,039 | 5.2 M |

The MSAA saving is clearer measured inside one run: about 5 ms of GPU at city_block and about 2.3 ms at
water_ground (see below). Both GPU and CPU are over budget at city_block. At the other two failing stops
the GPU is the limit.

## How to run things

All commands run from a checkout's root, in PowerShell. `godot` below is the Godot 4.7.2 console executable.

```powershell
# the gate (every stop, every hour): exit 1 = gate failed (plus engine leak noise at exit, ignore it)
godot --path godot --script res://tests/xanadu_open_perf.gd -- --drawn --groups --out=<dir>

# a narrower run while hunting
godot --path godot --script res://tests/xanadu_open_perf.gd -- --drawn --groups --only=city_block --hours=12 --out=<dir>

# the ablation: at the last stop, hide each scene group / switch each render setting in turn, with a baseline
godot --path godot --script res://tests/xanadu_open_perf.gd -- --drawn --groups --only=city_block --hours=12 --ablate --out=<dir>

# the ground's own A/B, a baseline measured beside every step; pick the steps
godot --path godot --script res://tests/xanadu_open_perf.gd -- --drawn --groups --only=city_block --hours=12 --ablate=ground --ablate-keys=msaa2,gshader:const7,gshader:file=C:/path/variant.gdshader --out=<dir>
```

- **Ablation steps** (`--ablate-keys=`, all in `_setting` / `_ground_variant` of the perf test):
  - render settings: `msaa`, `msaa2`, `sun_shadow`, `sdfgi`, `ssao` and the rest;
  - `ground:<bits>`: the ground shader's `perf_off` uniform;
  - `gshader:const<bits>`: the same blocks compiled out;
  - `gshader:base`: the ground with its base texture only;
  - `gshader:noshadow`: the ground casting no shadow;
  - `gshader:file=<path>`: any other build of the ground shader;
  - `gshader:farlite_off`: switches the far-rings trial off.
- **Look switches:** `--msaa=0|2|4|8`, `--shadow=<m>`, `--atlas=<px>`, `--scale=`, `--fsr1` and others
  (`godot/krator/look.gd`, header).
- **Open-world switches:** `--no-grass --no-flora --no-life` (lighter runs), `--no-shadow-stand-ins`,
  `--far-lite=<ring>` (trial, off by default).

## Where the time goes (city_block, noon)

Measured by hiding things in turn (the ablation). Before the shadow stand-ins the baseline was GPU 30 ms and
render CPU 15 ms; since then it is GPU 22–28 ms and render CPU 12–13 ms.

**GPU:**
- **The ground:** hiding it (TerrainRoot) saves about 14 ms of GPU.
  - Drawn with only its base texture, it still costs about 6.5 ms. That part is its triangles (about 1.3 M on
    screen) and MSAA, not the shader.
  - Its detail shader costs about 7 ms more. Compiling out the five optional blocks saves about 5 ms.
    Switching them off with a uniform saves only about 1.5 ms, because the compiler sizes registers for the
    heaviest path.
  - Three blocks hold that cost, about 4 ms together: the far sward's tussock and bush cells (bit 1), the far
    forest's canopy cells (bit 2) and the slope relief (bit 4). The opal strata (16) and Abora's gullies (8)
    cost nothing at the city.
  - The ground's own shadow casting costs nothing measurable.
- **MSAA:** 4x → off saves about 6 ms of GPU; 4x → 2x saves about 3–5 ms. 2x is now the default.
- **The sun's shadows:** KratorSky's sun, when hidden, drops primitives from 12.1 M to 4.95 M. That was before
  the stand-ins below.

**Render CPU:**
- **The city** (ErehwonCity): render CPU drops from 15 ms to 1.6 ms when it is hidden. Of that, the
  buildings' MultiMeshes are about 8.7 ms (about 24.7 k nodes, culled one by one). The garden tiles are
  about 5–6 ms.
- **Street lamps:** about 4 M primitives before they were simplified.

## What has been done (all on the branch)

- **Shadow stand-ins for the city** (`godot/krator/multikit_city.gd`, `_build_shadow_stand_ins`,
  `update_shadow_stand_ins`):
  - Past 150 m, a city chunk's buildings stop casting sun shadows. A per-chunk MultiMesh of boxes casts
    in their place.
  - Shadow-casting surfaces went from 22,174 to 1,009, with the same look in shots.
- **Small casters off:** meshes under 1 m tall cast no shadow (`shadow_min_h`).
- **Lamps simplified:** fewer segments, and the glass casts no shadow.
- **MSAA 2x** in the open world (`godot/xanadu/xa_look.gd`; `--msaa=` overrides).
- **Ground ablation tools** as above.
- **Far-rings lighter ground** (`--far-lite=<ring>`, off by default). Rings from `<ring>` out draw a build of
  the ground shader with blocks 1, 2 and 4 compiled out; the nearer rings fade those blocks out first.
  - It saves only about 1.4 ms at city_block and about 0.8 ms at water_ground.
  - It visibly loses Abora's gully relief on the far view, so it stays off.

## Tried and found to give nothing measurable

- **A cheaper value-noise hash:** the corner hashes sharing their multiplies, giving bit-identical values.
  This was about 35 `vn()` calls a pixel, against a baseline that drifts by more than any gain. The driver
  probably already does this.
- **Opal and gully blocks per region:** compiled out on chunks away from their sites. They cost nothing at
  the slow stops.
- **The ground not casting shadows:** no change.

## Constraints for any suggestion

- **The look is owned:** several ground features were asked for by the owner, by date, in the shader
  comments:
  - the far sward's tussocks and bushes;
  - the canopy cells of the far woods;
  - the relief on far slopes and on Abora;
  - the meadow's colour patches.
  An idea that drops one of them is a look decision to be shown in before/after shots, not a free win.
- **Noise and hashes are shared:** the ground shader's noise fields and cell hashes are mirrored on the CPU.
  Bush placement in `godot/xanadu/xa_bushes.gd`, the baked cells from `godot/tools/bake_ground_cells.py`,
  and the gully cut in `godot/krator/xa_region_ground.gd` must stay bit-for-bit in step. Some tests read the
  shader text to check this (`tests/xanadu_bushes_test.gd`, `tests/xanadu_gully_test.gd`). Moving the noise
  to a texture would move the woods, clearings and bushes.
- **Floating origin:** the scene is rebased every 4 km (`xa_region_ground.gd` `rebase_to`). The shader keys
  its noise to the scene frame through `noise_off`.
- **Godot 4.7.2** Forward+ is the target. No engine patches.

## Open ideas, roughly by expected gain

1. **City render CPU: merge chunk meshes.**
   - The buildings are about 24.7 k MultiMesh nodes, culled one by one (about 8.7 ms).
   - Merging each 96 m chunk's static parts into fewer meshes per material, or using visibility ranges /
     HLODs per chunk, would cut culling and draw submission.
   - Code: `godot/krator/multikit_city.gd` `build_plan` (chunk_m 96, mesh LODs, lazy lights and doors).
2. **The ground's fixed 6.5 ms.**
   - The geometry rings are nested squares with 64 x 64 cells a chunk, from 4 m cells to 1024 m cells
     (`godot/krator/eh_region_ground.gd`, header and `_plan`).
   - It may be worth checking for overdraw from skirts and from fallback chunks left under finer rings,
     the vertex cost of its 7 varyings (about 25 floats), and the depth prepass on the ground.
   - A coarser near ring, or fewer far-ring triangles, would be a look trade.
3. **The ground's 7 ms of shading.**
   - The fragment is one long shader (`godot/esper/es_ground.gdshader`, about 770 lines: about 35 `vn()`
     calls, 18 texture reads and baked-cell lookups a pixel).
   - Lossless ideas would be welcome: lower register pressure, fewer dependent texture reads, splitting
     rarely used paths into separate builds per chunk. Compiling blocks out is the only thing that has
     measurably helped so far.
4. **Shadows.**
   - The sun's cascades redraw the scene's casters (the city's stand-ins, the flora, the ground's rings 0–1).
   - The cascade splits, the reach and the atlas are per-region settings in `godot/xanadu/xa_look.gd`.
   - A cheaper far cascade, or no far-flora casting, are candidates.
5. **Resolution scaling (FSR 1 or 2) at the city.** A look decision; `--scale=` and `--fsr1` exist to try it.

## Later the same day: the fresh gate, the ring audit, the 4 Hz spikes

**Fresh full gate with MSAA 2x: 8 of 15 pass** (it was 6 of 15).

| stop | 12:00 | 16:20 | 22:00 |
|---|---|---|---|
| city_block | 36.2 fail | 36.0 fail | 42.0 fail |
| water_ground | 41.8 fail | 41.2 fail | 57.0 pass |
| forest_edge | 45.2 fail | 43.6 fail | 55.1 pass |
| door_transition | 75.1 pass | 76.1 pass | 88.7 pass |
| meadow | 63.6 pass | 63.0 pass | 61.2 pass |

**Ground ring audit** (`--rings`; ablation steps `ring:<n>`):
- No ring double-draws: no coarse chunk is drawn under a finer ring at any stop.
- Skirts are about 6 % of the triangles.
- About 1.3 M ground triangles are in view at every stop, spread fairly evenly over all nine rings (about 80–280 k
  each), including rings 16–260 km away.
- Hiding the whole ground saves about 13.5 ms of GPU at city_block, about 8 ms at water_ground and about 4 ms at
  forest_edge.
- A single pass of hiding one ring at a time was swamped by the GPU's drift. Repeating each ring three times
  (city_block, noon), each against a baseline beside it, gives:

  | ring hidden | GPU saved (3 runs) | mean |
  |---|---|---|
  | whole ground | | 9.4 ms |
  | ring 0 (4 m cells, nearest) | 6.5 / 7.3 / 7.8 | 7.2 ms |
  | ring 1 | 3.4 / 4.2 / 1.8 | 3.1 ms |
  | rings 2–8 | within ±3 ms of noise | about 0 |

  The far rings' million triangles cost next to nothing. The ground's cost is shading the near ground's pixels,
  which fill much of the screen (rings 0–1 also cast the ground's shadows, but turning those off saved nothing
  earlier).
- The ground shader's `discard` (the skylight hole, set only in Tiguantin Viejo) was suspected of switching off
  early depth testing, so the ground would be shaded under the buildings too. Compiled out (`gshader:nodiscard`)
  and measured four times at each of three stops: no gain beyond the drift.

**The 4 Hz main-thread spikes:** about every ninth frame at city_block spent 14–16 ms in node processing. This was
the city's 4 Hz tick (`esper.gd` → `KratorMultikitCity.update_lighting`); `--light-prof` prints its parts per tick.
- The lazy doors' `stream()` walked every door in the city each tick: 6 ms. It now uses a grid (`krator/kit_doors.gd`)
  and takes 0.2 ms, building and freeing exactly the same doors (`tests/kit_doors_stream_test.gd`).
- The lazy lighting rig walked every building each tick. It now visits about 416 near the eye, through a grid
  (`krator/kit_lighting.gd` `_lazy_near`), lighting exactly the same buildings (`tests/kit_lighting_lazy_test.gd`).
- The rig still costs about 1.5 ms a tick for its 31 lit buildings and 126 lights. Setting their values only when
  they change made no measurable difference.
- About 1 tick in 11 still takes 15–30 ms: a single wait of about one frame, landing at whichever point of the
  building loop makes calls to the rendering server (the bulb colours; with those switched off, a light's setters).
  The engine renders on the main thread here (thread model 1, "Safe"), so these calls aren't queued. Capping the
  worker pool from 16 threads to 12 changed nothing, so it isn't the CPU being shared out. The cause is still not
  known. These waits do not fall in the gate's measured frames: after the fix, none of city_block's spike frames
  has node time over 15 ms (19–21 per hour before). Every remaining spike is a render-bound GPU frame.
- Full gate rerun after the fix: still 8 of 15 (the same stops). City_block's 1% worst frames:

  | city_block | 12:00 | 16:20 | 22:00 |
  |---|---|---|---|
  | before the fix | 37.0 ms | 38.4 ms | 35.8 ms |
  | after the fix | 31.4 ms | 31.7 ms | 27.5 ms |

**Where city_block's median frame goes now:** 26.9 ms at noon against 18.7 ms of GPU. The limit is the main thread,
not the GPU: the engine renders on the main thread (thread model 1, "Safe"), so about 9 ms of node processing and
about 12 ms of render CPU run back to back each frame. Candidates:
- thread model 2 ("Separate": rendering on its own thread, overlapping the node processing). Trialled 2026-12-14
  with an `override.cfg` (`[rendering] driver/threads/thread_model=2`). **No reliable gain; the default stays.**
  - The first trial's stalls (the main thread waiting 45–60 ms about every fifth frame) were the perf tool's own
    per-frame renderer reads (render times, draw counts, video memory). Each one waits for the render thread in
    this mode. `--rs-light` turns them off; with it, the meadow's 1% worst frame was 15.6 ms.
  - The city never loaded on the separate thread because the city builder read every kit surface back from the
    renderer, twice. That was also about 100 s of the default model's 134 s city build. Fixed (below).
  - With both fixed, a full gate on each model (both `--rs-light`, run back to back):

    | | passes | city_block fps (12 / 16:20 / 22) | first stop's towns |
    |---|---|---|---|
    | default (thread model 1) | 8 of 15 | 36.9 / 38.5 / 46.5 | 46 s |
    | separate (thread model 2) | 7 of 15 | 35.0 / 35.4 / 46.0 | 123 s |

    The separate thread was slower at almost every stop (1–20 fps; it ran second, on a warmer GPU). A city-only
    run earlier showed +3 to +5 fps, so the effect is within the noise or negative.
  - It still logs one texture updated with an empty image at the end of loading (source not found: the weather
    host and the item thumbnails were checked and are clear), and two shutdown errors. Loading is still slower:
    other renderer readbacks remain (for example `krator/character/kchar_far.gd` reads mesh arrays and
    textures back).

**Kit loading fix (68eba6402):** `KratorMultikitCity` read every kit surface back from the renderer
(`ArrayMesh.surface_get_arrays`, a GPU readback) in `KratorKmat.winds_against` and in the prototype table. It now
reads them from the glTF import data (`importer_meshes`, `cpu_surface_arrays`).
- Where the import data has no tangents (about 6% of surfaces) it falls back to the readback, as the renderer's
  compressed copy always carries them.
- `tests/kit_cpu_arrays_test.gd` (needs the GPU): the arrays agree within the renderer's compression (positions
  1 mm, colours clamped to 0–1), and `winds_against` is identical on all 3,215 meshes of three kits.
- City_block's town build went from 134 s to 36–46 s. Pictures differ from the old path no more than two runs of
  the same build.
- `--kit-gpu-arrays` restores the old path for A/B tests.

- cut the 9 ms of per-frame node processing (the perf tool's `--groups` and `--ablate` break it down);
- cut the render CPU (draw calls: 5,712 at noon).

## Key files

| area | file |
|---|---|
| the gate, ablation and A/B | `godot/tests/xanadu_open_perf.gd` |
| the open world scene | `godot/xanadu_open.gd` (its `_process`; `_active_city_roots`) |
| the ground's rings | `godot/krator/eh_region_ground.gd` (base), `godot/krator/xa_region_ground.gd` (Xanadu, floating origin, far-lite) |
| the ground's shader | `godot/esper/es_ground.gdshader` |
| the city | `godot/krator/multikit_city.gd`, `godot/xsphere/xs_lake_town_build.gd` |
| the look tiers and switches | `godot/krator/look.gd`, `godot/xanadu/xa_look.gd` |
| the per-frame city lighting | `godot/esper.gd` `_process` → `KratorMultikitCity.update_lighting` (4 Hz) |

## 2026-12-17: Erehwon after the day's merges (rocks, FX, clouds in the radiance map, fauna, stands, the near build)

**Correction (later on 12-17): the first numbers here were taken without the lake kit pack.** `godot/data/xanadu-lake/kits`
is git-ignored and was missing in this checkout, so `xs_lake_town_build.gd` fell back to `data/erewhon/kits` and more than
half the city drew as MassingFallback boxes (2,340 draws). With the pack copied in from the exe folder, the whole city:

| city_block, --drawn | 12:00 | 16:20 | 22:00 | GPU ms (noon) | render CPU ms (noon) | draws | primitives |
|---|---|---|---|---|---|---|---|
| MSAA 2x (today) | 33.4 fail | 32.1 fail | 37.3 fail | 29.7 | 16.1 | 7,495 | 7.42 M |
| MSAA off + FXAA | 35.9 fail | 37.0 fail | 40.0 fail | 16.9 | 20.1 | 7,495 | 7.42 M |
| MSAA off + SMAA | 35.8 fail | 38.3 fail | 42.1 fail | 18.3 | 19.5 | 7,495 | 7.42 M |

door_transition passes in all three (67-89 fps with MSAA, 78-106 without). So city_block is **CPU-bound on render
submission** with the full city: about 7,500 draws cost 16-20 ms of render CPU, and dropping MSAA takes 11-13 ms off the
GPU but only 2-5 fps off the frame. The next win is fewer draws (merging or instancing the lake town's kit pieces, a
coarser far city), not the look settings. SMAA keeps edges closest to MSAA; FXAA softens the far edges a little.

The without-the-pack measurements below are kept for their relative findings (each was an A/B in one run):

Where city_block's noon GPU goes now (hidden in turn, one ablation): the ground (TerrainRoot) 18.0 to 7.1 ms; MSAA 2x
off 4.8 ms; the city (ErehwonCity) 3.3 ms, of which its Buildings group 2.1; the city's Plinths (one mesh for the whole
town, about 1.85 M primitives with its shadow passes) about 0.3; the sun's shadows about 1; everything else within the
drift.

**The near build (this date):** the far forest's block in es_ground.gdshader cost 1.6-2.0 ms over the whole ground
(compiled out, twice, each against a baseline beside it). Within orest_fade.x (900 m) its share is 0 to the pixel, so the
chunks wholly that near now draw a build with it compiled out (NEAR_BUILD, xa_region_ground.gd THE NEAR BUILD;
--no-near-lite off; the gate's gshader:nearlite_off). Measured: 0.4 ms of GPU in each of three A/B pairs (most of the
block's cost is past 900 m, where the forest draws); shots with and without it differ less than two runs of the same build.
city_block noon 48.6 to 49.5 fps.

What was left before the correction: look decisions for the owner: MSAA 2x off (4.8 ms; or off with FXAA), a lighter far
forest (up to about 1.3 ms more), resolution scaling (--scale=, --fsr1), or a coarser near ring. The 1% worst frames
of 1-4 s in one run were phases physics and present (the machine, not the scene): the ablation run's 1% worst was 21 ms.

## 2026-12-17 (later): the add-on ideas measured at city_block (claude/addon-ideas-00a301)

Two runs on the RTX, `xanadu_open_perf.gd -- --drawn --groups --only=city_block --hours=12 --ablate=ground
--ablate-keys=cloud_screen,cloud_ta,cloud_front,ground_ctl`: each step switched off with a baseline beside it. **Neither
run is comparable with the 49.6 fps above**: the worktree drew 7,260-7,497 draws (2,340 above; it lacked git-ignored data,
the town LOD models in the first run and character pieces in both) and other sessions' Godot jobs shared the machine (the
second run's render CPU 18-28 ms). Only the deltas against the baselines beside them mean anything.

GPU ms, step off against the baselines either side:

| step switched off | run 1 (33.5 fps, GPU 26.2) | run 2 (32.5 fps, busier) |
|---|---|---|
| (baselines) | 26.39, 26.39, 26.25, 26.38, 25.77, 26.25 | 22.55, 25.21, 23.21, 21.64, 21.90, 22.41 |
| cloud_screen (history and front: the sky's own march, as before) | 26.00 | 24.41 |
| cloud_ta (the history only) | 26.48 | 22.42 |
| cloud_front (the clouds in front of the scene only) | **24.90** | 21.62 |
| ground_ctl (the control map: the value noise per pixel, as before) | **24.65** | 21.50 |

- **The screen clouds**: in run 1, the front pass cost about 1.4 ms and the screen clouds together about 0.4 ms (the history
  roughly paying for itself against the sky's march); run 2 is within its own drift. At city_block the front pass only draws
  cloud against far high ground that rises into the layer, so it is now **off by default** (`krator/sky.gd front_clouds`;
  Skyroost turns it on, where riders fly into the clouds' foot; `--cloud-front=1|0` either way). The history stays on.
- **The ground control map** (Terrain3D's idea: the ground's slow fields baked at 1 m round the eye into seven 1024 px
  tiles, read in place of the value noise): no saving. Run 1 it cost about 1.1-1.7 ms (off was faster), run 2 within the
  drift (0.1-0.4 ms). Shots with it on and off differ less than two runs of the same build (mean 1.45-2.37 against 2.32).
  **Not kept**: the code is in the branch's history (its commit, then its removal), to start from if the ground's noise is
  taken up again; the bake's own GPU test (`tests/ground_ctl_test.gd`) was never run.
- **The roads** (junction patches, the road grade): with both off (`--no-junctions --no-road-grade`) the stop drew the same
  draws and fps (32.9 against 32.2-34.0 for two runs with them on).
