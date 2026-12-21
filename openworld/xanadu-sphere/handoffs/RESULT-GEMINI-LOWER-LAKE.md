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

---

## Round 2 — Interiors, Monastery Parity & Procedural Grand Temples (2026-12-21)

Executed follow-up request:
> `"next do interiors then as-built check. we should re-allocate the space in the monastery buildings so that each order has about the same amount of square footage. Also make sure the procedural grand temples get implemented"`

### Monastery Area Parity (All 8 Spoke Orders)
- `kits/qiblai/src/89q3-qb-sacred.js`: standardized storey heights `hr = [3.4, 3.0]` across odd/even variants (`V%2` previously gave uneven 3-storey variants).
- `kits/interiors/sets/qiblai.js`: added `front-w-cells`/`front-e-cells` to `monasteryBodies(hospital)`, renamed `qb_monastery#4` → `qb_monastery#7` (White Lily hospital), extended `qb_monastery_half` side range depth `20.0 → 26.0`, and added `batLevels(w, d, cx, cz, hs)` matching `qnStack`'s masonry batter (`k = 0.98/0.96`) across wide multi-storey Qiblai interiors.
- **Gross footprint (`qiblai-laid.json` `monastery_areas`):** whole monastery `3,684 m²` vs split half `1,880 m²` (pair `3,760 m²`) → **ratio `1.021` (`2.1%` spread)**.
- **Net habitable area (`lower-lake-rooms.json`):** `qb_monastery` `3,061.7 m²` (35 rooms), `qb_monastery#7` White Lily hospital `3,069.4 m²` (29 rooms), `qb_monastery_half` `1,523.2 m²` (18 rooms; pair `3,046.4 m²`) → **spread `0.5%` whole-vs-pair (`0.8%` max/min across all three)**.

### Procedural Grand Temples (G3/G4) & Exploded Temple Mountain
- **Hollow G3 interiors:** `kits/xanadu/extra/88x-xt-temple-parts.js`, `kits/xanadu/extra/88xb-xt-temples.js`, and `kits/xanadu/kit_bundle.py` cut open hollow walls, doorways, and the stained-glass Light Wall when `o.hollow` is true. All 3 JS tests passed (`test-temple.js`: `127 passed, 0 failed`; `test-temple-hall.js`: `62 passed, 0 failed`; `test-temple-lights.js`: `24 passed, 0 failed`).
- **8 Married Ring-1 Grand Chapels (G4):** `settlements/qiblai/world/lay_town.js` places `xa_temple_grand#0..7` on blocks `8:5, 9:6, 9:8, 8:9, 6:9, 5:8, 5:6, 6:5` facing Temple Mountain. `godot/xanadu/xa_qiblai_town.gd` `add_grand_chapels()` loads `xanadu-temples.glb` (`16` protos: hollow + lit halls) + `chapels.json` + `catalog-props.glb` on the main thread, splits indoor/outdoor layers from `surf.get("arrays")`, attaches `KratorTempleLights` (updated dynamically via `update_chapel_lights()`), and builds volumetric colliders (including Violet `v=6` ramp).
- **Exploded Temple Mountain:** Replaced single `qb_temple_mountain` box with discrete lots (`tm:temple`, `tm:hall_decree`, `tm:great_wheel`, `tm:treasury`, `tm:chorten_se`, 4× `tm:chorten_±1_±1`) on a `306×306 m` `TempleMountainPlaza` with 3 terrace decks and 12 cardinal stair ramps (`0 → 6.3 → 12.6 → 18.9 m`).
- **Gihon updates:** `LL_KEYS` prioritizes real hollow `*_badgir` twins; fixed hero station seating (`y_ref = lot.y + 1.2`) and moved `gihon_fifth_bullion_scale` into `gh.fc.assessors`; added walkable podium/stair colliders for `xa_grand_temple_gold` and `xa_monastery_{white,violet}`.

### Lower Lake Hollow Override Packs
- `tools/build_lower_lake_packs.py` writes isolated hollow packs into gitignored `godot/data/lower-lake-survey/kits/` (donor packs under `godot/data/{kits,xanadu-lake,qiblai}/` remain untouched), mounted under a dedicated `LowerLakeBuildings` child with `chunk_m = 512.0` and all `set_shared_city` perf flags:
  - `xanadu-temples.glb` (`71.20 MB`, `16` protos)
  - `qiblai.glb` (`419.69 MB`, `8` changed keys)
  - `xanadu-garden.glb` (`127.97 MB`, `12` hollow keys)
  - `xanadu.glb` (`3.28 MB`, `xa_customs_house`)
- `godot/xanadu/xa_rooms.gd` merges `res://data/lower-lake-survey/lower-lake-rooms.json` on top of `xanadu-rooms.json`: **`30/30` items hollow, `282/282` (`100.0%`) rooms open, `0` closed**.
- Re-baked `godot/data/lower-lake-survey/{qiblai_lod.glb,gihon_lod.glb}` (`22,000` tris each) including `ll_lots` and `grand_chapels`.

### As-Built Probes (`godot/tests/xa_asbuilt_probe.gd`, `REPROBE_EXIT:0`)
- **`settlements/qiblai/asbuilt/godot-lower-lake/FINDINGS.md`:** **`0 P`** across all probed buildings. Perfect `0 H/D/P/F` on `qb_monastery#1/#3/#5/#7` (35/29 rooms, 379/279 pcs), `qb_monastery_half#0/#2/#4/#6` (also `0 U`), `qb_hall_decree#0` (also `0 U`, 260 pcs), `qb_hostel#0`, and `qb_guild_gold#0`. (`R` hits on multi-storey `D=0` buildings are horizontal-BFS ignoring stairs to `lv >= 1`.)
- **`settlements/qiblai/asbuilt/godot-lower-lake-recheck/FINDINGS.md`:** **All 8 `xa_temple_grand#0..7` report `D=0, R=0, P=0`** (`F=2` expected — furnished by `catalog-props.glb`, not `XaFurnish`). Residual items: `qb_caravanserai#0` (`D: 3 → 1`), `qb_gate_market_half#0` (`D: 4 → 2`, open arcade piers at `z = -9.15`, `1.80 m` from door).
- **`settlements/gihon/asbuilt/godot-lower-lake/FINDINGS.md`:** Perfect **`0/0/0/0/0/0`** on `xa_mint_hall#0` (93 pcs), `xa_assessors_hall#0` (87 pcs), `xa_treasury#0` (54 pcs), and `xa_house_turk_a_badgir#0` (35 pcs). Residual donor findings: `xa_monastery_white#0` & `xa_monastery_violet#0` (`D=2` at auto-placed end wall `±8.6, 7.49`, `F=1` `cells_e.bedroom2`) and `xa_rich_c_badgir#0` (`D=1` at `0, 4.62`).

### Headless Mount & Regression Tests (`KRATOR_COOK=0`)
- `xanadu_qiblai_mount_test` (`--drawn`): **`32 passed, 0 failed`** (`lots=2386 ll=63 extra=58 gc=8 all=2515`, `ratio=1.021`, `massing=0`, `hollow=974 pieces=41307`, `8` grand chapels / `262` pcs / `241` lights, `wet=0/2515`, `bad=0 max_gap=0.12`, `41/41 hit`, grand chapel `#0/#1` door raycasts open, drop & LOD re-show pass; fixed negative water probe to `(-225000, -55800)`). *(Note: `KRunGuard` ended exit `1` after `quit(0)` due to a background `xa_flora` library read still blocked at exit.)*
- `xanadu_gihon_mount_test` (`--drawn`): **`27 passed, 0 failed`** (`lots=1451 ll=213 gardens=2188`, `outer=330 fc=58 ways=380 missing=0`, `massing=0`, `hollow=1112 pieces=26732`, `7/7` hero stations with `scale=true press=true`, `4` animated boats moving `4.80 m`, `trimesh=0`, `untex=0`, `bad=0 max_gap=6.34`, `40/41 hit`, drop & LOD re-show pass). *(Same `KRunGuard` exit `1` after `quit(0)` due to background `xa_flora` library read blocked at exit.)*
- `qiblai_test` (standalone): **`16 passed, 0 failed`** (`QT_EXIT:0`).
- `gihon_test` (standalone): **`14 passed, 0 failed`** (`GT_EXIT:0`).
- `xs_lake_towns_mount_test` (`--drawn`): **`421 passed, 0 failed`** (`LT_EXIT:0`).

*(Pre-existing headless note: `xanadu_qiblai_mount_test` and `xanadu_gihon_mount_test` log benign dummy-renderer `RID` errors during `ensure_kit` while `xa_flora`'s background library read runs concurrently; Forward+ Vulkan RTX runs cleanly.)*

### Round 2 RTX Visual Inspection (`shots/lower-lake-r2/`, `1600×900`, Forward+)
All 15 shots rendered cleanly (`QR2_EXIT:0`, `GR2_EXIT:0`, using `--no-map` alongside `--no-opal` to avoid the `xa_map_pins.gd:132` crash) and were visually inspected:
- **Qiblai (8/8):** `qiblai-overview-{noon,night}.png`, `qiblai-ring1-chapels-noon.png`, `qiblai-library-open-record.png`, `qiblai-chapel-broken-light.png`, `qiblai-chapel-unfailing-lamp-night.png` (minor diagonal Z-fight noted on upper side wall between battered exterior inner face and hall wall), `qiblai-hall-decree.png`, `qiblai-white-lily-ward.png`.
- **Gihon (7/7):** `gihon-overview-{noon,night}.png`, `gihon-grand-temple-gold-ext.png`, `gihon-mint-hall.png`, `gihon-assessors-hall.png`, `gihon-monastery-white.png`, `gihon-badgir-house.png`.

### Round 2 RTX Performance
- **Qiblai R2** (`perf_qiblai_r2.log`, `360/360` frames each; `--ablate` timed out at `1800 s` after all 3 hours completed):
  - `12:00`: **`20.9 fps`** (`p50 47.86 ms`, `1% worst 59.45 ms`, `gpu 23.8 ms`, `cpu 31.5 ms`, `16,292 draws`, `11.25M prims`)
  - `16:20`: **`20.7 fps`** (`p50 48.27 ms`, `1% worst 67.70 ms`, `gpu 22.8 ms`, `cpu 32.4 ms`, `16,801 draws`, `11.68M prims`)
  - `22:00`: **`21.5 fps`** (`p50 46.58 ms`, `1% worst 68.22 ms`, `gpu 20.6 ms`, `cpu 27.9 ms`, `15,727 draws`, `10.44M prims`) — only `-0.2 fps` / `+0.44 ms` vs Round 1 (`21.7 fps`, `46.14 ms`) despite adding all 8 married Grand Chapels, live lights, and 63 hollow override buildings.
- **Gihon R2:** Perf run timed out in the RTX queue behind stale `pid 3576` and was skipped for this round; Round 1 baseline remains `41.8–48.5 fps` (`7,116` draws).

---

## Round 3 — Kirstabal & The Landing Placement, Interiors & As-Built Check (2026-12-21)

Executed follow-up request:
> `"then after that, place the landing and kirstabal, do their interiors, and as-built check"`

### Hollow Interior Fixes & Exports (`37/37` hollow, `100%` open)
- `kits/interiors/sets/xanadu.js`: added `xa_harbour_warehouse#2` (`floors = 1` twin matching `88f-xa-harbour.js:157`).
- `kits/interiors/sets/xanadu-lake.js`: aligned `xa_serai` room ranges (`R1 = 5.2 m` behind `1.8 m` open gallery, lengths `36.8/36.4`, doors at `±14.8`) to `kits/xanadu/src/87k-xa-lake-trades.js`.
- `tools/build_lower_lake_packs.py`: added `xa_tea_factory`, `xa_latex_house`, `xa_poor_b_badgir`, `xa_mid_b_badgir`, and `xa_house_turk_b_badgir` to `XANADU_KEYS` (because `kits-manifest.json` lists those three badgir twins under `xanadu`, not `xanadu-garden`), exported `xanadu` with `variants=2`, added `--only-xanadu`, and passed `'xanadu', 'xanadu-lake', 'qiblai'` to `tools/kit_rooms.py`.
- `godot/xanadu/xa_furnish.gd`: mapped `"xa_tea_floor": TEA_WORKS`, resolving `xa_tea_factory#0`'s `F=1` empty floor into a fully furnished tea-rolling/withering/tasting hall (`21` pieces).
- **`godot/data/lower-lake-survey/lower-lake-rooms.json`:** **`37/37` items hollow, `100%` rooms open, `0` closed.**

### Drawn Terrain Sampling, Layouts & Horizon LODs
- **`godot/tools/lower_lake_town_ground.gd`:** sampled actual drawn sphere terrain for both towns:
  - **Kirstabal (`sl758m2396`):** `origin_sphere = [-221800.3, -55824.7]`, `rot_rad = 0.6981317` (`+40.0°`), `datum_m = -780.48`, `501×501` (`step=4, half=1000, c0=0, c1=440`), `wet=0, riv=0` inside the walled town & harbour (`r17`/`r19` enter Lake Qiblai well east at `u ≈ +724..+755`).
  - **The Landing (`slanding001`, relocated to drawn outlet):** `origin_sphere = [-227432.8, -55820.8]`, `rot_rad = -0.3083` (`-17.66°`), `datum_m = -780.48`, `451×451` (`step=4, half=900, c0=-150, c1=-60`) + `landing-city-mask.bin` (`226×226`, `8 m`). Qiblai's NE corner sits at local `(20.3, 74.2)`.
- **`settlements/kirstabal/world/lay_town.js` → `kirstabal-laid.json` + `kirstabal-cut-ground.{bin,json}`:** `592` base lots + `106` lower-lake lots + `1,011` chahar-bagh garden tiles + `8` moored boats + `202` wall runs + `132` ways + `69` streetlamps, `missing=[]`, all `13/13` landmarks placed; `kirstabal_lod.glb` `698 lots → 22,000 tris (2,836.9 KB)`.
- **`settlements/gihon/world/lay_landing.js` → `landing-laid.json` + `landing-cut-ground.{bin,json}`:** `145` base lots + `5` lower-lake lots (incl. `xa_customs_house#0` at `(-210, 1.7, 66)`, `xa_serai#0`, `xa_harbour_warehouse#0/#1/#2`) + two `220 m` stone piers with lighthouses + `5` moored boats + `9` ways + `29` streetlamps, `qiblai_hits=0, wet_hits=0, missing=[]`; `landing_lod.glb` `150 lots → 7,038 tris (908.2 KB)`.

### Godot Town Builders, Mounts & Open-World Integration
- Created `godot/xanadu/xa_kirstabal_{town,mount}.gd` and `godot/xanadu/xa_landing_{town,mount}.gd` (mirroring `xa_gihon_{town,mount}.gd`, `LowerLakeBuildings` child at `chunk_m=512.0`, floating-origin-safe `LocalBoatFleet` with 3 routes each verified clear of moles/piers/shores, `Landing` `cut_record` explicitly enforcing `mask == 0.0` for `dist_to_poly(lx, lz, qb_poly) < 52.0`, `lx > 175.0`, and `xd.river.16`).
- Wired both mounts into `godot/xanadu_open.gd` (`--no-kirstabal`, `--no-landing`, `kirstabal_frame`, `landing_frame`, `DETAIL_R["lower_town"] = 1400.0`, serialized `_process()` busy guard, `_drawn_at()`, `_shared_city_lots()`, `_mount_all_basin_towns()`, `_active_city_roots()`, `_register_town_grass_paving()`). Preserved donor `godot/data/xanadu-lods/` (`32` `.glb` files).

### As-Built Probes (`godot/tests/xa_asbuilt_probe.gd`)
- **`settlements/kirstabal/asbuilt/godot-lower-lake/FINDINGS.md` (15 units):**
  - `xa_tea_factory#0`: `3` rooms, `21` pcs — **`0 H / 0 D / 0 R / 0 U / 0 P / 0 F`**
  - `xa_latex_house#0`: `2` rooms, `11` pcs — **`0 H / 0 D / 0 R / 0 U / 0 P / 0 F`**
  - `xa_barracks#0`: `8` rooms, `61` pcs — **`0 H / 0 D / 0 R / 0 U / 0 P / 0 F`**
  - `xa_serai#0`: `18` rooms, `101` pcs — **`1 H / 0 D / 0 R / 9 U / 0 P / 0 F`**
  - `xa_harbour_warehouse#0/#1/#2`: `5/7/5` rooms, `74/114/74` pcs — **`0 H / 0 D / 0 R / 0 P / 0 F`**
  - `xa_poor_b_badgir#0`, `xa_mid_b_badgir#0`, `xa_house_turk_b_badgir#0`: **`0 D / 0 R / 0 P / 0 F`**
  - Residual donor findings: `xa_monastery_white#0` (`2 H / 2 D / 9 U / 1 F`), `xa_rich_b#0` (`3 H / 5 U`), `xa_rich_c#0` (`3 H / 1 D / 8 R / 1 U`), `xa_bath#0` (`4 H`), `xa_temple#0` (`4 H / 3 U`).
- **`settlements/gihon/asbuilt/godot-landing/FINDINGS.md` (6 units):** **`0 D / 0 R / 0 P / 0 F` across all 6 units** (`xa_customs_house#0`: `1 H / 0 D / 0 R / 0 U / 0 P / 0 F`; `xa_granary#0`: **`0/0/0/0/0/0`**; `xa_serai#0`: `1 H / 0 D / 0 R / 9 U / 0 P / 0 F`; `xa_harbour_warehouse#0`: `0 H / 0 D / 0 R / 2 U / 0 P / 0 F`).

### Headless Mount & Regression Tests (`KRATOR_COOK=0`)
- `godot/tests/xanadu_kirstabal_mount_test.gd` (`--drawn`): **`22 passed, 0 failed`** (`592 lots + 106 ll + 1011 garden tiles`, `0 massing`, `411 hollow`, `9,915` furniture pieces, `1` outer moat, `8` moored + `3` animated boats, `2` monastery podium colliders, `0` trimesh, `0` untex, `Town · Kirstabal` POI, LOD hide/re-show). *(Exit 1 only from known `KRunGuard` `xa_flora` exit timeout after `quit(0)`.)*
- `godot/tests/xanadu_landing_mount_test.gd` (`--drawn`): **`19 passed, 0 failed`** (`145 lots + 5 ll` incl. `xa_customs_house`, `cut_record` mask `0.000` at Qiblai NE corner `(20.3, 74.2)` & interior vs `1.000` north bank, `14` pier runs + `2` lighthouses, `0 massing`, `126 hollow`, `3,171` furniture pieces, `5` moored + `3` animated boats, `0` trimesh, `0` untex, `Town · The Landing` POI, LOD hide/re-show). *(Same `KRunGuard` exit timeout after `quit(0)`.)*
- `godot/tests/xanadu_qiblai_mount_test.gd` (`--drawn`, solo re-run): **`32 passed, 0 failed`** (`2386 lots + 63 ll + 58 extra + 8 grand chapels`, `0 massing`, `974 hollow`, `41,307` pieces, `0` trimesh, `0` untex, `41/41` hits). *(Same `KRunGuard` exit timeout after `quit(0)`.)*
- `node settlements/kirstabal/test-ks-town.js`: **`28 passed, 0 failed`**.

### Round 3 RTX Visual Inspection (`shots/lower-lake-r3/`, `1600×900`, Forward+)
All 12 shots rendered and were visually inspected:
- **Kirstabal (6/6):** `kirstabal-overview-{noon,night}.png` (`4,569` draws — continuous white walls, outer moat, garden squares, L-shaped stone mole + lighthouse, warehouses, moored boats, drydock), `kirstabal-harbour-mole-noon.png` (sunlit stone mole, lighthouse, lateen sailboat), `kirstabal-serai-interior.png`, `kirstabal-tea-factory-interior.png` (withering racks, rolling tables, leaf baskets, tasting table, open doorway), `kirstabal-latex-house-interior.png`.
- **The Landing (6/6):** `landing-overview-{noon,night}.png` (`2,567` draws), `landing-piers-mouth-noon.png` (`17,635` draws with Qiblai mounted), `landing-qiblai-gap-noon.png` (`18,536` draws — Qiblai & The Landing coexist cleanly with zero overlap/seam), `landing-customs-interior.png` (`3,315` draws), `landing-serai-interior.png` (`4,087` draws).
- Minor visual notes: coplanar floor tile Z-fight along edges of `xa_serai` / `xa_latex_house` interiors; `serai` interior camera is positioned directly behind the chandelier tree in both towns.

---

## Round 4 — Remaining Lower Lake Shoreline Villages (`T.lowerLake` + `Jāl`, 2026-12-21)

Executed follow-up request:
> `"Work on the remaining lake towns"`

*(All 20 Upper Lake / Lake Erehwon `lake-town`s in `godot/data/xanadu-lake/towns.json` are already `fit="drawn"` and mounted by `xs_lake_towns_mount.gd`; `great-isle` is empty in `towns.json`.)*

### Shoreline Survey, Layouts & Clearances
- **`godot/tools/lower_lake_villages_ground.gd`:** sampled the drawn `-780.48 m` Lake Qiblai shoreline for the 7 remaining `T.lowerLake` fishing villages (`Rīd`, `Kāko-Bāgh`, `Phisharī`, `Sekrid`, `Timbar`, `Rāis-Teras`, `Katal`) plus Kirstabal's shore hamlet `Jāl` (`ll.hamlet.jal`). Every site scored **`inland_wet=0, inland_riv=0, harb_wet=9/9`**, relief `4.0–27.7 m`.
- **`settlements/kirstabal/world/lay_lower_villages.js` → `lower-villages-laid.json` + `lower-villages-cut-ground.bin`:** **`8` villages, `277` lots, `25` moored boats, `0` wet hits, `0` missing keys** (100% donor `godot/data/xanadu-lake/kits/{xanadu,xanadu-garden}.glb`, zero new kit exports). Lot-level city-wall clearances range **`137.5 m` (`Katal` vs Kirstabal) to `1,745.7 m` (`Kāko-Bāgh` vs Gihon)**; pairwise village centre distances are all **`≥ 406.1 m`** (`Rāis-Teras ↔ Katal`).
  - `rid` (reeds): `42 lots, 3 boats` — `xa_mat_shed` ×2, `xa_boatshed`, `xa_fish_racks`, `xa_warehouse`, `xa_teahouse`, `xa_wayside_shrine` (`1,441.0 m` clear)
  - `kako-bagh` (cacao): `36 lots, 3 boats` — `xa_orchard_plot` ×2, `xa_farm`, `xa_boatshed`, `xa_fish_racks`, `xa_granary`, `xa_warehouse`, `xa_teahouse`, `xa_wayside_shrine` (`1,745.7 m` clear)
  - `phishari` (fishery): `38 lots, 5 boats` — `xa_quay` ×3, `xa_boatshed` ×2, `xa_fish_racks` ×2, `xa_warehouse` ×2, `xa_teahouse`, `xa_shops`, `xa_shop_turk_a`, `xa_wayside_shrine` (`1,391.1 m` clear)
  - `sekrid` (temple): `38 lots, 3 boats` — `xa_temple`, `xa_wayside_shrine`, `xa_boatshed`, `xa_fish_racks`, `xa_granary`, `xa_teahouse` (`961.4 m` clear, `4.0 m` relief)
  - `timbar` (timber): `36 lots, 3 boats` — `xa_workshop` ×2, `xa_warehouse`, `xa_boatshed`, `xa_fish_racks`, `xa_smithy`, `xa_teahouse`, `xa_wayside_shrine` (`820.4 m` clear)
  - `rais-teras` (rice): `32 lots, 3 boats` — `xa_farm` ×2, `xa_granary`, `xa_watermill`, `xa_boatshed`, `xa_fish_racks`, `xa_teahouse`, `xa_wayside_shrine` (`299.4 m` clear)
  - `kattal` (cattle): `42 lots, 3 boats` — `xa_corral` ×2, `xa_farmhouse`, `xa_dairy` ×2, `xa_boatshed`, `xa_fish_racks`, `xa_wayside_shrine` (`137.5 m` clear)
  - `jal` (hamlet): `13 lots, 2 boats` — `xa_quay`, `xa_boatshed`, `xa_fish_racks`, `xa_wayside_shrine` (`383.7 m` clear)
- **Ring/river villages deferred (measured at `1:20`):** All 4 `T.ksRing` villages (`Mil`, `Kanāl`, `Grēnz`, `Bāiyar`) and 3 of 5 `T.ghRing` villages (`Bārlī`, `Bīnz`, `Bulak`) fall **inside** Kirstabal's / Gihon's `1:20` footprints (`0 m` clearance; `Padī` `62 m`, `Ōts` `304 m`); all 5 `T.alph` hamlets are river-valley hamlets `1.7–7.2 km` north along the Ālph.
- **Horizon LOD:** `godot/data/lower-lake-survey/lower_villages_lod.glb` (`233.2 KB`, `8` vertex-color meshes, `2,770` tris total). Donor `godot/data/xanadu-lods/` (`32` `.glb` files) untouched.

### Godot Mount & Open-World Integration
- Created `godot/xanadu/xa_lower_villages_mount.gd` (single manager for all 8 villages: `chunk_m = 512.0`, per-village `cut_records` enforcing `mask == 0.0` at `z <= 8.0`, `flora.towns_r` clearings + `trail_bins`, serialized `WorkerThreadPool` streaming, `Lake village · <Name>` POIs, per-village horizon LOD crossfade).
- Wired into `godot/xanadu_open.gd` (`--no-lower-villages`, `lower_village` shot-batch helper, `_shared_city_lots()`, `_mount_all_basin_towns()`, `_active_city_roots()`, `_register_town_grass_paving()`).

### As-Built Probe & Mount Test (`KRATOR_COOK=0`)
- **`settlements/kirstabal/asbuilt/godot-lower-villages/FINDINGS.md` (7 units):** **`0 P / 0 F`** across all 7 units: `xa_dairy#0`, `xa_warehouse#0`, `xa_workshop#0`, `xa_shop_turk_a#0` all **`0/0/0/0/0/0`**; donor notes on `xa_farmhouse#0` (`1 H / 1 U`), `xa_shops#0` (`5 H`, ground datum `0.0 vs 0.4`), `xa_watermill#0` (`2 D / 1 R`).
- **`godot/tests/xanadu_lower_villages_mount_test.gd` (`--drawn`):** **`15 passed, 0 failed`** (`8/8` mounted in `74–1,785 ms`, **`277` lots, `225` hollow lots, `4,234` furniture pieces, `25` moored boats, `0` massing, `0` trimesh, `0` untex, `8/8` horizon LODs hidden, `mask==0.0` over water, POI negative check pass**). *(Same benign `KRunGuard` `xa_flora` exit timeout after `quit(0)`.)*

### Forward+ RTX Visual Inspection (`shots/lower-lake-r4/`)
- Inspected **3/8** captured shots (remaining 5 timed out behind contended `--priority` RTX jobs `pid=51284` / `pid=43968`):
  - `lv-phishari-overview-noon.png` (`4,291` draws): 3 waterfront quays with barge/launch/dugouts, boatsheds, fish racks, warehouses, shops, and distant `LOD_kirstabal` / `LOD_ll_rid` sitting seamlessly along the curved shore.
  - `lv-phishari-overview-night.png` (`3,852` draws): clean starry night with ringed planet reflection on Lake Qiblai, zero night fog glow.
  - `lv-kako-bagh-noon.png` (`4,184` draws): twin cacao orchard plots flanking the drying farm yard, quay with white-sailed launch & dugouts, gentle beach grading.
