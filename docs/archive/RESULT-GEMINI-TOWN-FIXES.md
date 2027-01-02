# Result — Job 2: Nine Small Faults in the Towns (`gemini/town-fixes`)

- **Branch:** `gemini/town-fixes` (branched from `origin/claude/gallant-edison-k45tuk` at `56c973e8c0`)
- **Date:** 2026-12-30
- **Machine:** Windows 11 laptop, NVIDIA RTX 5060 Laptop GPU (8 GB) + Intel Arc integrated GPU, Godot 4.7.2 Forward+, full kits & character pieces on disk.
- **Lint:** `python tools/check_gd_lambdas.py` → `2149 files, 0 findings in 0 keys, 0 over the baseline`.

## Summary Table

| Item | Commit | Check(s) | Before | After |
|---|---|---|---|---|
| **2a** Walk world inverted sun sign | `bbb7cda4be` | `walk.gd` grep + RTX noon/midnight room & underwater shots | 3 `-sun.global_transform.basis.z.y` sites; noon dark & midnight bright (`shots/job2a_before/`) | 0 sites left (`KInteriorsLight.sun_up(sun)`); noon bright & midnight dark (`shots/job2a_after/`) |
| **2b** Skywatch colliding standing spots | `1307feb6cb` | `tests/skywatch_spots_test.gd` | 18 known in `OPEN` + 10 full-kit collisions on disk (28 total) | **`4 passed, 0 failed`** (`OPEN := {}`, 0 of 466 spots colliding, negative passes) |
| **2c** 10 missing Esper inventory thumbs | `d23ac93f16` | `tests/item_models_test.gd` + contact sheet | `32 passed, 3 failed` (10 missing Esper thumbs, 2 missing `thumb_models.json` rows) | **`35 passed, 0 failed`** (9.2 s); all 10 baked 112x112 PNGs visually verified |
| **2d** `rocket_test` Rustic house counts | `944a404bf3` | `tests/destruct/rocket_test.gd` | `20 passed, 2 failed` (`19173` tris / `73` chunks stale) | **`22 passed, 0 failed`** (`28462` tris / `79` chunks, 29.3 s) |
| **2e** Kautoa & Valapo square spots | `7a6167ef8e` | `tests/isle_spots_test.gd` (new) + `town_audit --town=kautoa` | Kautoa `404/1,560` bad (25.9%); Valapo `339/2,560` bad (13.2%); Kautoa audit `25/0` | **`isle_spots_test` 9/0** (Kautoa `0/1,560`, Valapo `0/2,560`, 5 negatives pass); **Kautoa audit `25/0`** (507.7 s) |
| **2f** Mav's Refuge canopy porters off graph | `6b65d3fad6` | `tests/mavs_refuge_sim_test.gd` + `town_audit --town=mavs_refuge` | `mavs_refuge_sim_test` `15/0` (porters flew straight up to 320 m); audit `23/2/0` | **`mavs_refuge_sim_test` `17/0`** (`1,236/1,236` routed, worst off-node `26.6 m`, neg `70.7 m`, residual `0.000000`); **audit `23/2/0`** (723.5 s, unchanged) |
| **2g** Pinnacle Rock nav graph & routing | `3efad44595` | `tests/clock/town_clock_test.gd --town=pinnacle_rock` + RTX nav overlay | `0 fails` with **2 `NOT CHECKED`** lines; 26 edges > 120 m cutting mesa; 457 farmers up to `256.8 m` off ways | **`0 fails`, zero `NOT CHECKED`** (393 citizens ≤ `59 m` off ways, 16 nomads ≤ `24 m`); 0 mesa-cutting edges (`shots/job2g_nav_after/`) |
| **2h** Skyroost walkers, lunch, food stores, play | `c059893045` | `tests/skyroost_test.gd` + RTX noon/evening hearth shots | `130 checks, 0 failed`; overlapping walkers, lone noon seats, no food stores/props, outward-facing children (`shots/job2h_before/`) | **`139 checks, 0 failed`** (all 7 trades ≤ 14% walk & ≥ 93% sleep; all 4 fixes + negatives pass); RTX shots verified (`shots/job2h_after/`) |
| **2i** Battered Port cliff stair collider | `10b30a8f8c` | `tests/battered_port_stairs_test.gd` (new) + `ways` + `test` | `stairs` `3/3` (old `_col_beam` worst sink `16.0 cm`, 19 buried treads); `ways` `17/0`; `test` `26/1` | **`stairs` `6/0`** (638 treads, midpoint offset **`0.0 cm`**, worst sink **`7.5 cm`**, worst float **`7.5 cm`**, walker `20/20` `7.4 cm`); **`ways` `17/0`**; **`test` `26/1`** (same pre-existing interior shape 2429) |

---

## Detailed Notes & Visual Verification

### 2a — Walk World Sun Sign (`bbb7cda4be`)
- Replaced all three `-sun.global_transform.basis.z.y` checks in `godot/walk.gd` (lines 1098, 1812, 1892) with `KInteriorsLight.sun_up(sun)`.
- **Pictures:** `shots/job2a_before/{room_noon,room_midnight,underwater_noon,underwater_midnight}.png` vs `shots/job2a_after/{room_noon,room_midnight,underwater_noon,underwater_midnight}.png`.
- **Visual inspection:** Great Assembly Hall interior and Monastery Reservoir underwater fog switched from dark-at-noon / bright-at-midnight to bright sunlit noon and dark midnight.

### 2b — Skywatch Standing Spots (`1307feb6cb`)
- Cleared all 18 original `OPEN` spots plus 10 additional full-kit collisions (including `sw_west_windmill` and `sw_caravanserai`) in `godot/skywatch/sw_sim_layer.gd`, and set `OPEN := {}` in `godot/tests/skywatch_spots_test.gd`.
- **What did not help initially:** Two intermediate rings for `sw_caravanserai` (`(38.0, 234.0) r=3.8` and `(37.4, 234.0) r=3.1`) still grazed the west rim of the central courtyard water tank (centered at `COURT = (0, 6.5)` → world `(46.5, 234.0)`, radius ~6.5 m). Tightening the ring to `(36.7, y0 + 0.06, 234.0), r = 2.4` inside the open west courtyard cleared all 14 spots.

### 2c — Ten Missing Esper Inventory Thumbnails (`d23ac93f16`)
- Added `"yarn": "golden_sea_byssus_skein_bale"` and `"livestock": "ironwood_arena_beast_cage"` to `godot/data/items/thumb_models.json` and baked the 10 missing 112x112 thumbnails (`godot/data/items/thumbs/esper_{bone,charcoal,flour,fuelwood,iron,livestock,meat,tallow,tanbark,yarn}.png`) via `res://prop_viewer.tscn -- --bake-gaps` on RTX (reverting the 50 pre-existing untouched thumbnails so only the 10 new PNGs were committed).
- **Visual inspection:** All 10 thumbnails verified on a contact sheet (`scratch/job2c_esper_thumbs.png`) — distinct, properly framed, non-blank renders.

### 2d — `rocket_test` Counts (`944a404bf3`)
- Updated `DEFAULT_TRIS := 28462` and `DEFAULT_CHUNKS := 79` in `godot/tests/destruct/rocket_test.gd` (lines 163–164) to match the current Rustic kit stone house on disk.

### 2e — Kautoa & Valapo Square Spots (`7a6167ef8e`)
- Replaced the blind spiral in `godot/isles/is_sim_layer.gd` (`_register_places`) with `_square_spot_clear()`, `_fill_square_spots()`, and asynchronous post-flora `_sync_square_trees()` so spots stay clear of sea (`< 0.7 m`), `ie-square`/`iw-square` internal monuments/galleries/tombs/fires, all lots & battered footings, and `TownTrees` trunks placed by `IsleFlora`'s worker thread.
- **What did not help initially:** Sampling `FloraRoot/TownTrees` only inside `_register_places()` left 21 Valapo spots hitting tree trunks because `IsleFlora` populates `TownTrees` asynchronously in `_process()` after `_register_places()` returns. Adding `_sync_square_trees()` once `IsleFlora.done` flips true (and calling `flora.finish_now()` in `isle_spots_test.gd`) dropped Valapo from `21` to `0` bad spots without stalling startup.

### 2f — Mav's Refuge Canopy Porters on Walk Graph (`6b65d3fad6`)
- Routed every canopy porter leg (`out`, `fetch`, `eat`, `sleep`, `back`) in `godot/mavs_refuge/mr_sim_layer.gd` (`_step_porters_sim`) via `_route_step(pt, to_p, spd_l)`, with `_route_drop(pt)` on transitions and clock jumps, and ranked holds/beds by `route_m()`.
- Added minute-by-minute porter routing verification (360 sim minutes, `1,236/1,236` routed, worst `26.6 m` off graph) and a straight-air midpoint negative control (`70.7 m` off graph) to `godot/tests/mavs_refuge_sim_test.gd`.

### 2g — Pinnacle Rock Nav Graph & Routed Walking (`3efad44595`)
- Built an RTX 3D nav-graph inspection script before switching `_uses_routes()` on (`shots/job2g_nav/` vs `shots/job2g_nav_after/`). Found and fixed three graph defects in `godot/pinnacle_rock/pr_layout.gd`:
  1. `ground_trails` connected across the 250 m sandstone mesa (up to 1,253 m straight through rock). Added `_valley_seg_clears_mesa()` using `PRPlan.foot_d` and `_valley_chain()` (`<= 48 m` subdivision).
  2. Floor farm terraces lacked nav lanes (457 Terrace Farmers up to `256.8 m` off ways). Added farm-terrace lanes across all 6 terraces (`0..5`, `36 m` spacing, `foot_d >= 4.0 m`) and ranch nav nodes.
  3. Deep Root cavern had a `120.3 m` unsubdivided segment.
- **What did not help initially:** Sampling only terraces `[0, 2, 4]` left 11 farmers at `92.8 m`, and `[0, 1, 3, 5]` still left one citizen barely at `90 m`. Including all 6 terraces at `36 m` spacing brought the worst off-way distance down to `59 m`.

### 2h — Skyroost Walkers, Noon Lunch, Food Stores & Child Play (`c059893045`)
- Updated `godot/skyroost/sk_town.gd` and `godot/tests/skyroost_test.gd`:
  - Deterministic lateral walking lanes on deck/ground nodes + 8-pass tangential-safe `_separate_walkers()` decoupled from `nav_pos` (zero impact on lift entry or trade schedules).
  - Contiguous face-to-face noon lunch pairing (`_assign_lunch_seats()`, `_lunch_seat()`), with a 3-way facing circle when odd.
  - Real bounded `CARGO.md` stores `"hearth"` (`grain_bin` + `larder_chest` + synced grain cargo on Deck 1) and `"granary"` (`grain_bin` + synced cargo on the farm floor) sized via `KratorItemCatalog.good_density()`. Meals draw `MEAL_KG = 0.45 kg` and show held bowls/bread/kumis horns only when store stock is available.
  - Paired the 6 children into 3 face-to-face play pairs on Deck 0.
- **What did not help initially:**
  1. Mutating `p["pos"]` directly in `_separate_walkers()` nudged walkers off vertical lift shafts (`Vector2(to.x, to.z).length() >= 0.3`), dropping cook sleep to 36% and raising roost-keeper walk time to 19%. Decoupling displayed `pos` from `nav_pos` restored all schedules (`sleep >= 93%`, `walking <= 14%`).
  2. Clamping deck separation purely by `absf(y - d["y"]) < 0.35` without checking radius `[r_in - 1.5, r_out + 1.5]` snapped limb-platform walkers onto the central deck boundary (`min sep 0.00 m`). Adding the radius guard and tangential push fixed it cleanly (`139/0`).
- **Pictures:** `shots/job2h_before/{noon,evening}/` vs `shots/job2h_after/{noon,evening}/` (`skyroost_hearth_h12.png`, `skyroost_people_deck_h12.png`, `skyroost_hearth_h18.png`). Visually verified grain bin, woven larder chest, grain sacks, face-to-face noon & evening pairs, and visible bowls, bread, and drinking horns in diners' hands.

### 2i — Battered Port Cliff Stair Collider (`10b30a8f8c`)
- Replaced `_col_beam` in `godot/battered_port/bp_town.gd` (`build_stairs`) with `BpShore.tread_line(ya, yb, steps)` + `_col_hull(solid)`, and added a 3-pass cliff-interior terrain clearance pass (skipping segments within 3 m of a street) so convex cliff shoulders no longer poke `NearHeightMap_N` through drawn treads.
- **What did not help initially:**
  1. Raising the `sm` lower clamp globally created a 15 cm step lip right at the rim street entrance (`(-53.0, -341.7)`), stalling `battered_port_test`'s walker there.
  2. Restricting terrain clearance to `|Δy| > 0.17 m` left a 1-step cliff landing (`seg 38`) 6.6 cm below terrain. Switching the guard to `on_street(a_c, 3.0) or on_street(b_c, 3.0)` kept the street entrance flush (`battered_port_test` `26/1`, identical pre-existing `Interiors/InteriorColliders shape 2429` at `(-52.3, 114.99, -333.3)`) while achieving `0.0 cm` midpoint offset across all 638 treads.
