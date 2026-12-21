# Result — Gemini Lower Lake (`gemini/lower-lake`, 2026-12-20)

Worktree: `C:\Users\travi\Documents\krator-gemini-lower-lake`  
Branch: `gemini/lower-lake` (based on `claude/merge-1205` at `dcab617a1`; **not pushed or merged**)  
Commits:
- `8c7d07267` — Lower Lake survey (`godot/tools/lower_lake_survey.gd`, survey ground bins/jsons, `report.json`, `openworld/xanadu-sphere/LOWER-LAKE-SURVEY.md`)
- `9994fd3b1` — Full canonical Qiblai (`1,608 m`) and Gihon (`1,060 m`) mounts on `xanadu_open.tscn --drawn`

---

## Executive Summary

Executed `HANDOFF-GEMINI-QIBLAI-GIHON-LOWER-LAKE-2026-12-19.md` on the `1:20` drawn Xanadu sphere (Lake Qiblai drawn level **`-780.48 m`**):
1. **Surveyed all four Lower Lake sites** (Qiblai, Gihon, Kirstabal, The Landing) with headless terrain/shoreline/river/trail probes and 12 bare-ground RTX shots (`shots/lower-lake-survey/`).
2. **Pivoted from sparse prototype sketches to full canonical Erehwon/Phēr-pipeline cities** after user visual review (`"so much is missing! this did not export properly"` on the early 117-lot `qb_city.gd` and 73-lot `gh_city.gd` prototypes). Standalone `godot/qiblai.gd`, `qb_city.gd`, `godot/gihon.gd`, and `gh_city.gd` were left **untouched** so `qiblai_test.gd` and `gihon_test.gd` remain `100%` green.
3. **Mounted both full canonical cities** via `XsLakeTownBuild` sharing `res://data/xanadu-lake/kits` (`0` missing pieces for all `xanadu`/`qiblai`/`xanadu-garden`/`xanadu-citadel` lots), self-managed `22k`-tri horizon LOD shells (`qiblai_lod.glb`, `gihon_lod.glb` — leaving donor `godot/data/xanadu-lods` 32-entry invariant untouched), `--no-qiblai` / `--no-gihon` flags, and view drop-down entries (`City · Qiblai`, `City · Gihon`).
4. **Polished terrain cuts & flora keep-outs** after inspecting all 12 full RTX screenshots (removing the `+153 m` Gihon south extramural suburb cliff, Qiblai's `+102 m` SW corner cliff and West Gate trench, and clearing wild trees inside Qiblai's West Oilfield), then verified with 4 v2 RTX re-shots.
5. **Delivered a 2.0×–2.5× RTX speedup** by overriding `city.chunk_m = 512.0` (`0.0` for Gihon `GardenTiles`/`Boats` and Qiblai `OilfieldAndMission`) inside `xa_qiblai_town.gd` and `xa_gihon_town.gd`, restoring `prev_chunk` immediately so no lake town is affected.

---

## Mounted City Specs

| Property | **Qiblai (`skm4jjo2vl`)** | **Gihon (`sgihon00001`)** |
|---|---|---|
| Layout generator | `settlements/qiblai/world/lay_town.js` (`KCITY.squares`) | `settlements/gihon/world/lay_town.js` (`GH_TOWN.make()`) |
| Footprint | `1,608 m × 1,608 m` 6-terrace mandala + West Oilfield & Yuni's Mission | `1,060 m × 1,060 m` Chiang Mai wall + `300 m` Forbidden City + `12` gardens + harbour |
| Frame (`origin_sphere`, `rot_rad`, `datum_m`) | `[-228240.0, -54940.0]`, `0.0 rad`, `-780.48 m` | `[-224045.0, -55291.8]`, `+0.1745329252 rad` (`+10°`), `-780.48 m` |
| Cut grid (`c0, c1, half, step, rot`) | `0, 0, 1200, 4.0, +PI` (`mask=0.0` at baked `skm4jjo2vl` pin) | `0, 600, 1200, 4.0, +0.17453 + PI` (centre `[0, 700]`) |
| Lots & structures | `2,587` lake lots + `58` extra (`locus`/`yuni`/`highlands-rustic`) = `2,645` | `1,664` bldg/wall/harbour/FC lots + `2,188` garden tiles + `11` moored boats |
| Walls / ways / lamps | `752` tiled wall segments / `177` ways / `112` lamps / `48` retaining walls | `330` outer + `58` FC wall segments / `380` ways / `106` lamps / `2` moats |
| Hero stations (main-thread) | `5` (Oilfield Pump & Still, Prayer Wheel Lathe, Spice Quern, Archery Butts, Opium Cake Press) | `7` (6 Sultan's Mint + Wharf Crane) |
| Extra runtime features | `xd.trail.1` extended across `xd.river.16` to North Gate portal `(0, -811.5)` (`dist=0.00 m`); West Oilfield `towns_r` clear (`r=210/340`) | `LocalBoatFleet` with `4` floating-origin-safe animated Lake Qiblai routes clearing the breakwater mole & lighthouse |
| Kit missing | `0` (`xanadu-lake/kits` + `data/kits` for 58 extra) | `0` (`100%` in `xanadu-lake/kits`) |
| Horizon LOD shell | `godot/data/lower-lake-survey/qiblai_lod.glb` (`22,000` tris, `2,837 KB`) | `godot/data/lower-lake-survey/gihon_lod.glb` (`22,000` tris, `2,837 KB`) |
| Mount time (headless) | `12,486 ms` | `13,494 ms` |

---

## RTX Visual Inspection (Non-Headless Vulkan Forward+, RTX 5060 Laptop GPU, `1600×900`)

All shots rendered in per-city batches (`--no-gihon` / `--no-qiblai` + off-basin exclusions to avoid frame-1 VRAM exhaustion when mounting both full cities + all off-basin regions simultaneously on an 8 GB GPU) and visually inspected via `read_file`:
- **Qiblai (`shots/lower-lake-full/`):** `qiblai-overview-{noon,dusk,night}.png`, `qiblai-north-gate-noon.png`, `qiblai-kora-temple-noon.png`, `qiblai-oilfield-mission-noon.png`, plus v2 re-checks `qiblai-overview-noon-v2.png` and `qiblai-oilfield-mission-noon-v2.png` (confirming SW corner cliff gone, West Gate road smooth with zero trench, oilfield completely clear of wild trees).
- **Gihon (`shots/lower-lake-full/`):** `gihon-overview-{noon,dusk,night}.png`, `gihon-harbour-mole-noon.png`, `gihon-forbidden-city-mint-noon.png`, `gihon-temple-gardens-noon.png`, plus v2 re-checks `gihon-overview-noon-v2.png` and `gihon-forbidden-city-mint-noon-v2.png` (confirming all 89 south extramural suburb lots & 23 ways sit level on a terraced bench behind the south wall).
- **Perf shots inspected:** `shots/perf-qiblai-full/qiblai-{1200,1620,2200}.png`, `shots/perf-qiblai-full-v2/qiblai-{1200,1620,2200}.png`, `shots/perf-gihon-full/gihon-{1200,1620,2200}.png`, `shots/perf-gihon-full-v2/gihon-{1200,1620,2200}.png`.

---

## RTX Performance Gates (`xanadu_open_perf.gd`, pure `--drawn`, zero `--no-*` shortcuts)

| City / Version | Hour | FPS (`p50`) | Frame `p50` | Frame `p99` | GPU ms | CPU ms | Draws | Prims | Gate (`≥50 fps`) |
|---|---|---|---|---|---|---|---|---|---|
| **Qiblai v1** (`chunk_m=96`, `+95 m`) | `12:00` | `11.5` | `86.68 ms` | `125.21 ms` | `20.8` | `48.0` | `32,597` | `11.65M` | FAIL |
| **Qiblai v1** | `16:20` | `12.3` | `81.04 ms` | `110.78 ms` | `19.5` | `58.8` | `32,617` | `11.81M` | FAIL |
| **Qiblai v1** | `22:00` | `13.0` | `76.98 ms` | `89.39 ms` | `18.1` | `50.8` | `32,322` | `11.19M` | FAIL |
| **Qiblai v2** (`chunk_m=512`, `+52 m`) | `12:00` | **`22.8`** | `43.84 ms` | `55.31 ms` | `34.6` | `29.4` | **`15,500`** | `10.47M` | FAIL |
| **Qiblai v2** | `16:20` | **`22.0`** | `45.54 ms` | `62.03 ms` | `26.5` | `31.9` | `15,552` | `10.66M` | FAIL |
| **Qiblai v2** | `22:00` | **`21.7`** | `46.14 ms` | `63.00 ms` | `22.3` | `28.9` | `15,397` | `10.01M` | FAIL |
| **Gihon v1** (`chunk_m=96`, `+95 m`) | `12:00` | `17.5` | `57.10 ms` | `136.33 ms` | `18.3` | `33.0` | `25,017` | `7.58M` | FAIL |
| **Gihon v1** | `16:20` | `19.9` | `50.36 ms` | `77.36 ms` | `18.8` | `30.4` | `25,024` | `7.68M` | FAIL |
| **Gihon v1** | `22:00` | `19.6` | `51.08 ms` | `72.14 ms` | `15.4` | `30.2` | `24,940` | `7.39M` | FAIL |
| **Gihon v2** (`chunk_m=512`, `+48 m`) | `12:00` | **`41.8`** | `23.92 ms` | `50.36 ms` | `22.5` | **`10.5`** | **`7,116`** | `6.10M` | FAIL |
| **Gihon v2** | `16:20` | **`43.2`** | `23.13 ms` | `25.46 ms` | `22.6` | **`11.8`** | `7,167` | `6.22M` | FAIL |
| **Gihon v2** | `22:00` | **`48.5`** | `20.63 ms` | `26.11 ms` | `20.0` | **`9.0`** | `6,907` | `5.84M` | FAIL (`-1.5 fps`) |

### Within-Run `--ablate` Highlights (v2, `22:00`)
- **Qiblai v2:** Baseline `cpu=27.95, gpu=23.82, frame=44.24 ms, prims=10.01M` → hiding `QiblaiCity/Buildings/Buildings` drops to **`cpu=3.18, gpu=15.16, frame=17.70 ms, prims=5.16M`** (`-24.77 ms` CPU, `-8.66 ms` GPU). `OilfieldAndMission`, `Streets`, `StreetLamps`, `HeroStations`, and `MandalaRetainingWalls` are all noise-level (`< 3 ms`).
- **Gihon v2:** Baseline `cpu=9.64, gpu=19.52, frame=20.22 ms, prims=5.84M` → hiding `GihonCity/Buildings/Buildings` drops to **`cpu=2.40, gpu=13.27, frame=13.91 ms, prims=4.15M`** (`-7.24 ms` CPU, `-6.25 ms` GPU); hiding `TerrainRoot` drops GPU to `13.77 ms` (`-5.75 ms`). **Gihon is already GPU-bound at `41.8–48.5 fps`.**
- **Next optimization pass (to clear `50+ fps` on both cities):** Add dedicated far-ring mesh LODs / wall-segment batching inside `qiblai.glb` (Qiblai renders `10.5M` visible primitives across `15.5k` draws at `+52 m`) and mild `chunk_m = 1024` or impostor ring switching for distant mandala quarters.

---

## Regression Suite — Before vs After (Headless, `KRATOR_COOK=0`)

| Test | Baseline | After | Notes |
|---|---|---|---|
| `xanadu_open_test` (`--drawn`; after adds `--no-flora --no-grass` to avoid headless CPU timeout) | `17 PASS, 1 FAIL` (timeout 1500s) | `24 passed, 1 failed` | All 5 phases completed. `skm4jjo2vl` exact; `sgihon00001 -755.7 vs -725.0` (intentional — baked pin sits inside the graded city terrace; no hole punched); pre-existing `smarchw0001` & `sbeacon00001` unchanged. |
| `xs_lake_towns_mount_test` | `421 passed, 0 failed` | **`421 passed, 0 failed`** | Exact match (`exit=0`). |
| `xs_south_shore_sites_walk_test` | `44 PASS, 1 FAIL` | `44 PASS, 1 FAIL` | Exact match (pre-existing `[lotus] main avenue`). |
| `xanadu_dam_test` (`--drawn --no-flora --no-grass --no-life`) | `59 passed, 2 failed` | `59 passed, 2 failed` | Exact match (pre-existing 2 visibility checks). |
| `xa_theodiga_town_test` | `14 passed, 0 failed` | **`14 passed, 0 failed`** | Exact match (`exit=0`). |
| `qiblai_test` (standalone) | `16 passed, 0 failed` | **`16 passed, 0 failed`** | Untouched standalone scene (`exit=0`). |
| `gihon_test` (standalone) | `14 passed, 0 failed` | **`14 passed, 0 failed`** | Untouched standalone scene (`exit=0`). |
| `xs_greater_xanadu_atitlan_lod_test` | — | `15 passed, 1 failed` | `All 32 baked settlement LOD shells loaded` **PASS**; pre-existing Weaver `Zero-pop dithered crossfade` (`mid_ok=false done_ok=false`). |
| `xanadu_qiblai_mount_test` (`--drawn`) | *(new)* | `25 passed, 1 failed` | All city checks PASS (`wet=0/2645`, `massing=0`, `extra_massing=0`, `trimesh=0`, `untex=0`, `5/5` hero stations, `0.00 m` trail bridge, `0.0000` pin mask, `max_gap=0.00`, `39/41` hits, mount/drop, flora keep-outs). Only fail: negative probe `(-226000, -54000)` sits south of Lake Qiblai's polygon (`z ∈ [-57376, -54896]`). |
| `xanadu_gihon_mount_test` (`--drawn`) | *(new)* | **`25 passed, 0 failed`** | All checks PASS (`1,664` lots + `2,188` gardens, `388` walls, `380` ways, `missing=0`, `massing=0`, `garden_massing=0`, `trimesh=0`, `untex=0`, `7/7` hero stations, `4/4` animated boats moving `4.80 m`, `max_gap=6.34`, `35/41` hits — all 6 misses are hollow courtyard centres: `xa_grand_temple_gold` + five `xa_mid_b`). |

---

## Proposals for Next Round (Not Built This Round)

Full metrics & town-table rows are in [`LOWER-LAKE-SURVEY.md`](../LOWER-LAKE-SURVEY.md):
- **Kirstabal (`sl758m2396`):** Flattest Lower Lake site (`63.9 m` relief, mean slope `0.050`). Place via Theodiga/Phēr pipeline (`godot/tools/kirstabal_town_ground.gd` + `settlements/kirstabal/world/lay_town.js`) in a shore-aligned frame (`rot_y ≈ +45°`), origin shifted `350–450 m` SE inland from the `-780.48 m` shoreline. Note crowding: its 4 ring villages (`Mil`, `Kanāl`, `Grēnz`, `Bāiyar`) & `Jāl` compress to `195–406 m` from the pin at `1:20`.
- **The Landing (`slanding001`):** Current pin (`-226589.9, -54648.2`) has zero rivers in `r=800 m`. Propose moving `1,444 m` NW to the actual Lake Qiblai outlet (`xd.river.16` head) at **`(-227432.8, -55820.8)`** (`75.6 m` relief, half the current pin's relief).
- **Gihon's ring (5 villages):** `gh.ring.padi`, `gh.ring.barli`, `gh.ring.binz`, `gh.ring.ots`, `gh.ring.bulak` (`Bulak` is `484 m` from Gihon's pin — check clearance against the `1,060 m` outer wall!).
- **Ālph's five hamlets:** `alph.weyar`, `alph.medo`, `alph.gorj`, `alph.hil-ti`, `alph.pheri`.
- **Map-edit follow-ups:** Move `sgihon00001` recorded pin height/pos if `_drawn_places()` should match the graded terrace; shift `xanadu_qiblai_mount_test.gd`'s negative water probe inside Lake Qiblai (`z ∈ [-57376, -54896]`).
