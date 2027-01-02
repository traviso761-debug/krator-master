# Result — Job 5: Skywatch's Carts and the Last Tests (`gemini/skywatch-traffic`)

Base commit: `origin/claude/gallant-edison-k45tuk` (`56c973e8c0`)
Worktree: `C:\Users\travi\Documents\krator-gemini-after-fold` (full LFS + local `kits/` and character pieces on disk)
Godot binary: `C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe`

---

## 1. Commits

| Item | Commit | Summary |
|---|---|---|
| **5a** | `42346094af` | `skywatch: mend 10-day cart traffic standoffs and bay overlaps (5a)` |
| **5b** | `ce2ff684a6` | `skywatch: space out undercroft cellar and dock porter spots (5b)` |
| **5c** | `53fb90349b` | `skywatch: mend same-home BUY bag delivery and porter fair-turn unload (5c)` |
| **5d / 5e** | *(this commit)* | Timings (`5d`), `megalith_connected_test` completion record (`5e`), and `RESULT-GEMINI-SKYWATCH-TRAFFIC.md` |

---

## 2. Checks Before and After

| Check / Command | Before (`56c973e8c0` on this full-kit disk) | After (`gemini/skywatch-traffic`) |
|---|---|---|
| **5a.** `tests/skywatch_traffic_probe.gd '--' --hours=240 --every=100000` | **9 `TOUCH`** events (`135.68, 137.97, 138.40, 159.00, 178.43, 186.17, 186.70, 186.75, 208.88 h`); **6 active hours ≥ 50%** (`h165: 60%`, `h186: 52%`, `h187: 50%`, `h208: 57%`, `h209: 81%`, `h238: 51%`); `1,145` deliveries; `42 min` squeezed by | **0 `TOUCH`** events; **0 active hours > 50%** (worst active hours: `h02: 44%`, `h136: 42%`, `h162: 39%`, `h95: 38%`, `h160: 37%`; 2 empty night boundary ticks `h55, h223` show `100%` with `held 0 min`, down from 3 before); **`1,144` deliveries** (≥ 1,100); **`2 min` squeezed by** |
| **5a.** `tests/skywatch_hauls_test.gd` | `14/0` (cloud baseline) | **`14/0` PASS** (`158 sent, 5 for nothing`; `8` dock loads brought, `5` carried in) |
| **5a.** `tests/skywatch_carts_test.gd` | `11/0` in cloud (no `kits/jimjam` on disk); `10/1` on full-kit disk (`sw_town_builder.gd` spawns Jimjam wall/gate/windmill colliders) | **`10/1`** on full-kit disk (`0` jumps, `0` spins, `0` pairs in each other, `22,137 min` driven / `3,697` waited = `16.7%`, **`39%` worst hour**, `3` max on freight apron; only fail is pre-existing full-kit gate/wall/windmill mesh intersections) |
| **5b.** `tests/skywatch_loads_test.gd` (`FROM = 7.6`) | **`13/1` FAIL** (`Mesa Undercroft Porter 93, WORK at sw_mesa_provisions_cellar in stand_walk_pack, his rice 0.89 m over the ground`) | **`14/0` PASS** (`1,958` on-him looks, `1,499` beside-him, `7,296` hands-free, `9` hauls) |
| **5b.** `tests/skywatch_loads_test.gd` (`FROM = 6.6`, `-1h`) | failed | **`14/0` PASS** |
| **5b.** `tests/skywatch_loads_test.gd` (`FROM = 8.6`, `+1h`) | failed | **`14/0` PASS** (`2,180` on-him looks, `1,756` beside-him, `6,502` hands-free, `9` hauls) |
| **5b.** `tests/skywatch_spots_test.gd` | `sw_mesa_provisions_cellar` listed in `OPEN` (`[0, 1]` inside refectory tables) | `sw_mesa_provisions_cellar` removed from `OPEN`; **0 overlaps** across all 489 spots in mesa/undercroft halls (`mended: []`; remaining 10 `fresh` hits are full-kit `jimjam` buildings fixed on `gemini/town-fixes` in Job `2b`) |
| **5c.** `tests/skywatch_sim_audit_test.gd '--' --days=2` | **`43/3/1` FAIL** on full-kit disk (`44/2` in cloud): `C9 meals` (`sw_priest_summit`), `C11 bag slow home` (`cit_265` Uma Gilhāsu, 147 min from `d45 18:42`), `C13 porter idle` (`cit_088` Gopal Kōttai day 1) | **`45/1/1`** — **`C11 bag slow home` PASS**, **`C13 porter idle` PASS**; only known `C9 meals: 1` (`sw_priest_summit`) remains |
| **5c.** `tests/skywatch_unrest_test.gd` | `14/1` (before last traffic changes) | **`14/1`** |
| **5c.** `tests/skywatch_news_test.gd` | `13/0` | **`13/0` PASS** |
| **5c.** `tests/skywatch_player_talk_test.gd` | `17/0` | **`17/0` PASS** |
| **5c.** `tests/skywatch_indoor_walks_test.gd` | `32/1` (cloud, without `kits/jimjam`) | **`46/1`** (full kits on disk: 14 more indoor bed/stair checks run and pass; only fail is known stale `sw_caravanserai` GLB bed-path count) |
| **5c.** `tests/sim/town_audit.gd '--' --town=skywatch` | `21/2/2` | **`21/2/2`** (`C9 meals (1)`, `I2 teleport (3)`, missing `C10 seats` & `C11 stacked`) |
| **5e.** `tests/megalith_connected_test.gd` | Cut short at 38 min in cloud (`3/0` so far) | **`5/0` PASS** in **`881.9 s`** (`14.7 min`, run under `--stall 90` on this branch in Job `1c`) |
| **Lint.** `python tools\check_gd_lambdas.py` | `0` findings | **`0` findings** across `2,147` files |

---

## 3. Root Causes Fixed

### 5a — Cart Standoffs and `TOUCH` Events
1. **Crossing ownership on bay arcs (`_cart_on`, `_cart_comes`):** Added `track["in_k"]` so a cart turning off the road across/beside a crossing claims that crossing, extended `out_k` to check `out_m` and `out_m + 4.5 m`, and checked crossings along `0 .. arc + 2` with capped cart lookahead in `_cart_comes`.
2. **Pre-turn and post-crossing yielding (`_turn_in_taken`, `_full_behind`, `_queue_stopped`):** Added `_turn_in_taken` so left-turning carts wait in their own lane while oncoming traffic (excluding stopped caravans' `o >= real` ghost lookahead points) clears the turn-in arc; added `_queue_stopped` (`+7.6 m` pitch probe) and a bounded (`k >= 2`, `held_min < DRIVE_HELD_MIN`) post-crossing turn-in check in `_full_behind` so carts do not enter a crossing behind a cart about to brake or into an oncoming cart rolling up to the wait line.
3. **Squeeze-by safety & track entry (`_in_the_way`, `sw_tracks.gd`):** Kept `_crossing_taken`, `_out_taken`, `_full_behind`, and `_turn_in_taken` enforced past `4 * DRIVE_HELD_MIN` (only `_on_an_arc` and stopped-cart clearance relax), prevented same-direction rear-ending (`same_dir`), cleared `was_by` once `at[o][2]` starts moving (fixing caravan rear-endings), and added a `+2.5 m` reversal cost in `SkywatchTracks.join` so carts pull forward into roadside bays instead of overshooting and U-turning across adjacent bay noses.
4. **Bay geometry (`_keeps_bay`, `_depot_dock_slot`, `_bay_stands`):** Recorded final `track["yaw_end"]` on `bay_at` and enforced `5.5 m` horizontal center separation in `_keeps_bay`; bounded `sw_caravanserai` (`< 5` East Ring, `z >= 181`) and `sw_serai_cart_yard` (`7.0 m` spacing) south of `WALL_Z_N = 168`; gave `sw_kraal_wheelwright`, `sw_salt_bond_booth`, and `sw_yak_switch_corral` west-shoulder South Highway bays (`z = 354..368` + flat `347` / `382+` overflow) so they are no longer pushed 60 m north into town by `sw_south_wayfarer_inn`'s caravan lane.

### 5b — Undercroft Cellar & Dock Porter Standing Places
- `sw_mesa_provisions_cellar` had only 4 spots, two of which (`(16.8, 16.54, ±3.0)`) sat inside the refectory trestle tables at `(16.8, ±4.5)` while 4 tally-keepers and visiting porters competed for them, leaving Porter 93 no clear floor candidate in `KCharLoad._finds`. Replaced with 12 clear floor spots spaced `≥ 4.5 m` apart.
- At `FROM = 6.6` (`-1h`), 3 waking early-shift porters (`87, 90, 93`) stacked onto `sw_mesa_cliff_vault`'s 3 shared `st_spots[2 + idx % 3]` positions, blocking Porter 90's back so hoisting a `charcoal_fuel` pack required a 180° turn (`0.44 m < 0.45 m` at `1.50 s`). Expanded `sw_mesa_cliff_vault` store spots to 10 (`1` per porter) and added 4 open spots each to `sw_mesa_optics_cellar` and `sw_mesa_almanac_depository`.

### 5c — Baker `cit_265` (`C11`) and Porter `cit_088` (`C13`)
- **`cit_265` Uma Gilhāsu (`C11 bag slow home`, 147 min):** Uma's `home_id` is `sw_shop_general`. When she ran `BUY` (`ekind == "food"`) at `sw_shop_general` at `18:42`, `_deliver_bag` at line 5158 had already run *before* line 5168 filled `c["bag"]`, and `_task_bag_home` skipped returning home because `c["place_id"] == hid`, leaving 16.8 kg of snowpotatoes in her hands during an evening walk to `sw_forecourt_plaza`. Fixed by calling `_deliver_bag(c, pid)` immediately after `BUY` food when `pid == hid_b`.
- **`cit_088` Gopal Kōttai (`C13 porter idle`, day 1):** `_porter_unload_task(c)` ran before the daily fair-turn check (`o_loads < my_loads`), letting Porter 86 (already at 1 load) claim an incoming cart unload ahead of resting Porter 88 (0 loads). Moved the fair-turn check above `_porter_unload_task`.

---

## 4. Traffic Cost Timings (`5d`)

- **Date & Local Hour:** `2026-12-30`, `13:21:08–13:23:51` (`-06:00`), back-to-back in the same 3-minute window.
- **Machine State:** Both GPU lanes (`arc` and `rtx`) completely idle (`held by: (free)` before launch; no background builds or tests). Run under `--priority --lane rtx` headless.
- **Workload:** `res://skywatch.tscn`, Day `45.0` at `09:48` and `15:30`, 20 warmup steps + `1,200` measured steps (`600` morning + `600` afternoon, `0.20` game min = `3.0 s` of play per step, up to `22` active carts + caravans).
- **Commands:**
  ```powershell
  python tools\harness.py lock --priority --lane rtx --stall 90 --desc "gemini skywatch-traffic: 5d time _drive_to" '--' C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe --headless --path godot --script res://tests/_bench_5d_tmp.gd
  # followed immediately on detached origin/main (f6c9f9f1ba) by:
  python tools\harness.py lock --priority --lane rtx --stall 90 --desc "gemini skywatch-traffic: 5d time main _resolve_vehicle_headway" '--' C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe --headless --path godot --script res://tests/_bench_5d_tmp.gd
  ```

| Implementation | Subset | Steps (`n`) | Active Carts (avg / max) | Mean | Median (`p50`) | `p95` | Max | Cost per `3 s` of 1x Play |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| **`_drive_to`** (`gemini/skywatch-traffic`, `53fb90349b`) | All steps | `1,200` | `17.4` / `22` | **`1.542 ms`** | `1.393 ms` | `3.256 ms` | `7.445 ms` | **`1.542 ms`** (1 step / 3 s) |
| **`_drive_to`** (`gemini/skywatch-traffic`, `53fb90349b`) | **Active ≥ 18 carts** | `828` | `18.0+` / `22` | **`1.868 ms`** | `1.663 ms` | `3.552 ms` | `7.445 ms` | **`1.868 ms`** (1 step / 3 s) |
| **`_resolve_vehicle_headway`** (`origin/main`, `f6c9f9f1ba`) | All steps | `1,200` | `18.3` / `22` | **`0.690 ms`** | `0.642 ms` | `1.017 ms` | `2.220 ms` | `20.70 ms` (30 calls / 3 s at 10 Hz) |
| **`_resolve_vehicle_headway`** (`origin/main`, `f6c9f9f1ba`) | **Active ≥ 18 carts** | `815` | `18.0+` / `22` | **`0.722 ms`** | `0.675 ms` | `1.042 ms` | `2.171 ms` | `21.66 ms` (30 calls / 3 s at 10 Hz) |

- Because a step of `_drive_to` on this laptop costs **`1.868 ms` mean (`1.663 ms` median)** with 18+ carts on their way (`1.542 ms` mean overall) — well under the `3.0 ms` threshold (and faster than the `2.5 ms` cloud measurement) — `_drive_to` was kept synchronous rather than split across frames.

---

## 5. Pictures

Job 5 is 100% headless (`HANDOFF-GEMINI-AFTER-FOLD-2026-12-29.md`, line 215: *"All of it headless"*); no screenshots were required or generated for this branch.

---

## 6. Tried and Did Not Help

1. **Yielding to departing bay carts inside `_turn_in_taken` (`leaves_o` / `transient_bay_o`):** Created a mutual deadlock at `h116` against `_cart_comes` (which looks further ahead along the road than `0 .. out_m`), while the actual `90.25 h` bay-nose `TOUCH` came from 180° U-turn bay entries in `sw_tracks.gd`.
2. **Placing `sw_serai_cart_yard` West Ring overflow at `z = 266.0`:** Landed inside Crossing 5's north wait zone (`(-96, 276)`), deadlocking West Ring traffic; moved West Ring bays to `z = 240..184` and `294..322`.
3. **Waiting on all `o >= real` caravan lookahead points in `_turn_in_taken`:** When a caravan stopped behind traffic at `h181`, its 18+ projected lookahead points sat on empty road ahead of its lead wagon, freezing oncoming left-turning carts forever. Skipping `o >= real` when `not at[o][2]` eliminated the lockup.
4. **Unbounded moving-cart lookahead in `_full_behind` across all crossings (`k = 0..1` included):** Caused mutual yielding at the freight apron (`k <= 1`) in `h02`. Gating the lookahead to `k >= 2` and `held_min < DRIVE_HELD_MIN` prevented apron lockups while eliminating the `227.48 h` Crossing 4 turn-in `TOUCH`.
5. **Broad `near_c` crossing-distance bias in `_generic_bay_frame`:** Flipping bay-row directions across town (`|x| < 90`) or around `tw_m_250`/`tw_m_294` either pushed warehouse/shop rows away from town (dropping 10-day deliveries from `~1,145–1,201` down to `1,053`) or faced `sw_rivet_yak_tavern` head-on into `sw_pilgrim_inn`'s northward bay row.

---

## 7. What Was Left, and What Turned Out Different from the Handoff

- **Full-kit colliders in `skywatch_carts_test.gd` (`10/1` locally vs `11/0` in cloud) and `skywatch_spots_test.gd`:** In the cloud container, `kits/jimjam` is absent (git-ignored), so `sw_town_builder.gd:873` (`not kit_builder.protos.has(pid)`) returns `null` and spawns **no** town walls, city gates, or windmills. With `kits/jimjam` present on this laptop, `skywatch_carts_test.gd` detects pre-existing route intersections with `sw_town_caravan_gate`, `sw_wall_gate_north`, `sw_wall_corner_nw`, `sw_town_windmill`, and `sw_west_windmill` (`10/1`), while `skywatch_indoor_walks_test.gd` runs 14 extra indoor checks and improves from `32/1` to **`46/1`**. (Our new `sw_caravanserai` and `sw_serai_cart_yard` bays were kept clear of `sw_wall_n_16/17` and `sw_north_teamster_serai`; the 10 full-kit standing spots in `skywatch_spots_test.gd` were already mended on `gemini/town-fixes` in Job `2b`.)
- **Known `C9 meals` (`sw_priest_summit`) and `town_audit` (`21/2/2`):** Left as documented in section 7 of the fold report.
- **Baseline 10-day probe on `56c973e8c0`:** The handoff noted one bad hour (`h183`) from an earlier bay layout; after `56c973e8c0`'s last bay adjustments, the unmodified baseline on this machine actually had **6 active hours ≥ 50%** (peaking at `h209: 81%`) and **9 `TOUCH`es**, plus an extra `C13 porter idle` failure (`cit_088`) in `skywatch_sim_audit_test.gd -- --days=2` (`43/3/1`). All of those are now resolved (`0 TOUCH`, max `44%`, `45/1/1`).
