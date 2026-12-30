# Job 1 Result: After-Fold Owner-Machine Checks (`gemini/after-fold-checks`)

- **Branch:** `gemini/after-fold-checks` (branched from `origin/claude/gallant-edison-k45tuk` at `56c973e8c0`)
- **Worktree:** `C:\Users\travi\Documents\krator-gemini-after-fold`
- **Machine:** Intel Core Ultra 7 255H (16 logical cores), 15.4 GB RAM, NVIDIA GeForce RTX 5060 Laptop GPU (8 GB, `rtx` lane) + Intel Arc 140T (`arc` lane), Windows, Godot `v4.7.2-stable_win64_console.exe`
- **Data setup:** All 27,091 LFS textures/materials/godot files pulled/hard-linked; git-ignored kits and character pieces linked from `krator-godot-exe`/`krator-stage8` (`0` missing); `iziz-halls`, `republic-halls`, `xanadu-halls` exported via `tools/kit_pack.py --export-glb`; `godot/data/xanadu-drawn*`, `godot/data/se-basins-drawn*`, and `godot/data/characters/pieces/` kept as local worktree copies (never shared links); `tools/doctor_worktree.py godot/xanadu_open.tscn` passed `OK (0 findings)`; `--headless --path godot --import` run once through a lane.
- **Commits on this branch:**
  1. Consolidated single-lock Godot test-suite runner (`godot/tests/suite_fixture.gd`, `godot/tests/suite_test_base.gd`, `godot/tests/suite_runner.gd`, `tools/godot_suite.py`, `tools/tests/test_godot_suite.py`) — built at the owner's request to consolidate per-test Godot startups and GPU-lane round-trips.
  2. This report (`RESULT-GEMINI-AFTER-FOLD-CHECKS.md`).

---

## 1a. Drawn & Natural Land Bakes

All 7 bake stages ran into local worktree directories (`--jobs=2` on `bake_natural_land.py` to fit 15.4 GB RAM):

| Step | Command | Result | Wall Time | Notes |
|---|---|---|---:|---|
| 1 | `python openworld/xanadu-sphere/tools/bake_drawn_ground.py` | `rc=0` | 45.1 min | 16 tiles, 701 lake rows, 23 rivers, 39 places |
| 2 | `python openworld/xanadu-sphere/tools/bake_west_expansion.py` | `rc=0` | 12.1 min | +16 tiles (32 total) |
| 3 | `python openworld/xanadu-sphere/tools/bake_se_expansion.py` | `rc=0` | 10.6 min | +14 tiles (46 total) |
| 4 | `python openworld/xanadu-sphere/tools/bake_high_rift_expansion.py` | `rc=0` | 10.9 min | +8 tiles (53 total) |
| 5 | `python openworld/xanadu-sphere/tools/bake_natural_land.py --jobs=2` | `rc=0` | 8.7 min | Initial run (before `se-basins` existed) |
| 6 | `python openworld/se-basins/tools/bake_se_drawn.py` | `rc=0` | 21.5 min | 30 tiles, 1,381 lake rows, 196 river runs |
| 7 | `python openworld/xanadu-sphere/tools/bake_natural_land.py --land=se-basins --jobs=2` | `rc=0` | 5.9 min | Printed notice that Xanadu imports `Ricochet Peaks` from `se-basins` |
| 8 | `python openworld/xanadu-sphere/tools/bake_natural_land.py --jobs=2` (rerun) | `rc=0` | 7.1 min | Pulled `Ricochet Peaks` (`793 km²`) from `se-basins-drawn` into Xanadu |

### Bake Checks

| Check Command | Result | Details |
|---|---|---|
| `bake_natural_land.py --land=se-basins --check` | **PASS (`rc=0`)** | All checks passed |
| `bake_natural_land.py --check` (Xanadu, after step 8) | **40 PASS, 1 FAIL** | All 7 Ricochet Peaks checks PASS; 1 fail: `xd.lake.494 (-383.58)` and `xd.lake.888 (-50.63)` lost |
| `bake_terrain_control.py --land=se-basins --check` | **1 FAIL** | `the committed frost line is this bake's` — **0 / 7,680 raw cell diffs** (Windows vs Linux `zlib.compress(..., 9)` differs by 1 byte: 4,236 vs 4,235 bytes on byte-identical arrays) |
| `bake_terrain_control.py --check` (Xanadu) | **2 FAIL** | Same Windows vs Linux zlib frost diff (**0 / 18,414 raw cell diffs**, 9,961 vs 9,959 bytes) + `xanadu to opal` sharpest border `0.31 > 0.30` |
| `bake_drawn_ground.py --check` | **53 PASS, 11 FAIL** | Exact match with cloud & `main` (lakes, shores, one river bed, terraces) |

---

## 1b. Figures' Pieces

Backed up both bodies' `anims.glb` before running:

1. `python core/charactermodels/tools/append_clips.py --kinds ringsea_throne climb_date_palm_harvest banquet_recline_toast cflit_trench_breaststroke_glide`: **`rc=0`** — `mpfb_male` & `mpfb_female` both updated to 389 clips (26.1 MiB, 17 clips written); 0 git diff on `skeleton.json`.
2. `python godot/tools/godot_native_garments/merge_native_overlay.py --base-only`: **`rc=0`** — `mpfb_male` (8,418 items / 3,033 regions), `mpfb_female` (8,171 / 2,984), `mpfb_giant` (49 / 47).
3. `python godot/tools/godot_native_garments/refresh_base_cover.py --check`: **PASS (`rc=0`)**.
4. `python godot/tools/godot_native_garments/refresh_back_shapes.py --workers 2`: refreshed **5,043** pieces across female/giant/male. Re-check confirms **`0 behind`** on all 3 bodies.
   - Pre-existing warnings/errors reported by the tool: 15 vertex/shape-count mismatch errors (`order_{f,m}_warden_cuirass`, `xan_{f,m}_askari_{cuirass,helm}`, `xan_{f,m}_{priest,vizier}_robe`, and 5 `dalab_m_*` pieces on `mpfb_giant`), plus 17 female / 15 male packs unknown to `back_part_moves.json`.

---

## 1c. Tests With Every File Present

### 1c.1 `docs/archive/fold-tests-to-repeat-2026-12-29.txt` (190 entries)

- **Coverage:** **188 / 188** non-third-party entries executed (`0` missing; 2 `tests/third_party/` licensed-pack tests skipped), plus 14 extra multi-town runs (`tied_beasts`, `isle_town --town=valapo`, `porter_loads -- mavs_refuge`, `town_doings`, `town_click`).
- **Flipped from FAIL/cut in cloud → PASS here:** **121 / 188** (64.4%), including:
  - **Drawn-land & open-world:** `xs_south_shore_sites_walk_test` (86/0 vs 47/39), `xs_lake_towns_mount_test` (421/0 vs 381/40), `xs_pher_town_test` (28/0), `xs_thalaba_town_test` (25/0), `xanadu_lake_towns_test` (153/0), `xanadu_longsong_test` (27/0), `xanadu_lakes_test --drawn` (4/0), `ehighlands_open_test` (14/0), `megalith_connected_test` (**PASS** in 881.9 s — also satisfies Job 5e!).
  - **Towns, kits, parties, waves:** `arena/arena_host_test --scene` (75/0 in 548.8 s), `native_buildings_test` (4694/0), `halls/guild_halls_test` (15/0), `kits/kits_lighting_test` (0/206 → PASS), `kit_textures_test` (56/0), `esper_test` (56/0), `battered_port_sim_test` (48/0), `kautoa_sim_audit_test` (23/0), `isle_town_test --town=kautoa` (19/0), `kyrene_*` (all PASS), `party_test` (49/0), `party_combat_test` (40/0), `party_law_test` (18/0), `party_spawn_test` (17/0), `qiblai_test` (17/0), `rift_war_stations_test` (102/0), `vehicles_test` (12/0), `wave1/2/4/5/6/7/8`, `waves_3_4_*`, `west_rift/wr_g1_test`, `ys_lagoon_test` (40/0).
  - **Characters (with full pieces):** `character/cape_test` (11/0), `carried_load_test`, `chain_sway_test` (8/0), `character_lab_studio_test` (41/0), `clip_upright_test`, `far_mesh_test` (20/0), `kchar_test`, `outlaw_heroes_test` (1100/504 → PASS), `seat_heights_test`, `sip_contact_test`, `skirt_test` (22/0), `town_doings_test -- esper` (23/0).

- **Notable remaining failures (67 non-PASS out of 188, comparing vs cloud & `main`):**
  - **Full-checkout regressions/findings invisible in cloud:**
    - `tests/skywatch_carts_test.gd`: **`9/2` standalone** (cloud saw `11/0` without full kit colliders) — detects 2 cart/wagon overlaps (`cart_03`/`cart_20`, `cart_18`/`caravan_2` wagon 0) + **69 building/wall collider clips** (`sw_wall_n_16/17`, `sw_north_teamster_serai`, `sw_town_caravan_gate`). Directly informs Job 5.
    - `tests/skywatch_sim_audit_test.gd --days=2`: **`43/3` standalone** (cloud `44/2`, `main` `44/0`) — `C9 meals: 1`, `C11 bag slow home: 1`, plus **`C13 porter idle: 1`**.
    - `tests/skywatch_doors_test.gd`: **`8/3` standalone** (cloud `10/1`) — `sw_caravanserai_d22` 84% open + ladder feet/hands checks.
    - `tests/skywatch_loads_test.gd`: **`13/1` standalone** (matches cloud `13/1`, Job 5b: Mesa Undercroft Porter 93 at `sw_mesa_provisions_cellar`).
    - `tests/character/ground_sitters_test.gd`: **`45/12` standalone** (cloud `37/4` / handoff expected `56/1`) — with all garments present, `xan_{m,f}_sultan_robe`, `xan_m_town_tunic`, and `xan_f_pleasure_caftan` sink 5.5–7.8 cm and flare 83–102 cm.
    - `tests/character/coat_hang_test.gd`: **`16 FAIL`** (cloud `134/1`) — `order_{m,f}_elder_robe`, `xan_f_rich_jama` hems + far-mesh lag.
    - `tests/character/seated_lap_test.gd`: **`48/24` standalone** (new vs `main`).
    - `tests/character/ground_sit_test.gd`: **`181/1` standalone** (`voth_f_trade_skirt`, `ual_sit_talk`, hem `-24 mm`).
    - `tests/character/crowd_acts_test.gd`: **`22/1` standalone** (tavern exit kit mismatch).
    - `tests/captives_test.gd`: **`36/4`** (cloud `35/1`, `main` `20/1`); `tests/captive_seat_test.gd`: **`86/2`** (cloud `72/4`).
    - `tests/character/crowd_child_test.gd`: **`77/63`** (cloud `64/76`), `lying_test`: `100/4`, `clip_end_test`: `74/3`, `feet_elsewhere_test`: `0/1`, `setting_off_test`: `0/1`, `upright_test`: `0/2`, `ground_places_test`: `0/2`, `town_click_test -- erewhon`: `8/2`.
    - `tests/fight_pace_test.gd`: **`14/1` standalone** (matches cloud `14/1`).
  - **Known `main` / Job 2 / reduced-count failures:**
    - `item_models_test.gd`: `32/3` (cloud `29/6`, Job 2c); `destruct/rocket_test.gd`: `20/2` (Job 2d); `battered_port_test.gd`: `26/1` (Job 2i related); `biome_testbed_test.gd`: dropped from `198/24` → **`219/3`**; `erewhon_test.gd`: `52/7` → **`58/1`**; `skywatch_test.gd`: `36/9` → **`43/2`**; `skywatch_items_test.gd`: `32/2`; `skywatch_law_test.gd`: `8/4`; `skywatch_trade_test.gd`: `11/1`; `skywatch_unrest_test.gd`: `14/1`; `xanadu_gold_stations_test`: `148/85` → **`/3`**; `xanadu_guild_stations_test`: `72/31` → **`/2`**; `wave3_tiers_greatchasm_test`: `48/5` → **`52/1`**; `wheeled_test`: `46/4` → **`63/1`**; `p0_p1_fauna_and_economy_test`: `19/8` → **`25/2`**; `rift_war_fauna_test`: `14/6` → **`31/1`**; `world_plan/waves_abc_integration_test`: `13/9` → **`20/2`**; `water/river_rapids_test --drawn`: `20/1`; `water/river_widths_test --drawn`: `11/1`; `xanadu_open_test --drawn`: `24/1`; `xanadu_party_test`: `76/1`; `xanadu_travel_test`: `74/1`; `xanadu_strongbow_test`: `171/2`; `xs_erehwon_city_walk_test`: `27/5` → **`31/1`**; `xs_north_shore_towns_walk_test`: `59/2`; `pinnacle_rock_test`: `60/2`; `kits/kkit_test`: `8/1` (kitCount 109); `mech_crew_test`: `18/4`; `ground_holes_test`: `3/1`; `west_rift/wr_g0_test`: `0/4`; `shaders/terrain_and_jungle_shader_test`: `0/3`; `phase1_pbr_bevel_test`: `20/1`; `godot_native_kits_test`: `9/2`; `furniture_compartments_test`: `kinventory.gd` missing `count_of()` (fails on `main` too).
  - **Teardown / headless timeout items:**
    - `xanadu_placed_sites_test.gd`: passed all **142/0** checks before a Windows teardown crash (`0xC0000005`).
    - 8 of the 10 `xanadu_*_test.gd` entries whose `-- --drawn` flags were omitted in `fold-tests-to-repeat-2026-12-29.txt` (`xanadu_dam_test` reached `56/3`, `xanadu_gihon_mount_test` `12/0`, `xanadu_landing_mount_test` `8/0`, plus `kirstabal_mount`, `lower_villages_mount`, `oh_flora`, `qiblai_mount`, `rivers`), plus `sanctum_walk_test` (`147/0`) and `xs_greater_xanadu_atitlan_lod_test` (`5/0`), hit the `300 s` standalone timeout during uncached headless sphere load (`xanadu_lakes_test --drawn` passed `4/0` in 285.7 s; `xanadu_theodiga_shelf_test --drawn` finished `9/1` in 273.5 s). `tools/godot_suite.py` has now been updated to auto-assign `900 s` minimum timeout and standalone process isolation for `xanadu_* --drawn` tests.

### 1c.2 `tests/xanadu_sward_pace_test.gd --drawn --gate` (RTX 5060)

Ran on RTX 5060 (note: `character/setting_off_test.gd` was running concurrently on `arc` during this run):

| Speed | Gate | `near_bare_frac` | Frame p50 | Frame p99 | Hover p50 |
|---:|---|---:|---:|---:|---:|
| 20 m/s | **PASS** | `0.0%` | 17.91 ms | 159.38 ms | 16.03 ms |
| 40 m/s | **PASS** | `0.0%` | 16.14 ms | 191.64 ms | 16.56 ms |
| 80 m/s | **FAIL** | `31.6%` | 19.25 ms | 843.51 ms | 16.71 ms |
| 160 m/s | **FAIL** | `75.6%` | 96.04 ms | 1484.76 ms | 19.31 ms |
| 296 m/s | **FAIL** | `96.2%` | 213.91 ms | 1676.63 ms | 26.68 ms |

### 1c.3 Nightly Suite (`tools/test_all.py --nightly --no-build` equivalent)

- **All 85 `GODOT_TESTS` (via `tools/godot_suite.py --preset nightly-godot`):** **80 PASS, 5 FAIL** (`0 COULDN'T CHECK`, with `kfield_test.gd` passing `8/0` in 0.2 s and `yuni_interiors_test.gd` passing `15/0` standalone). All 5 failures were confirmed identically standalone: `crowd_acts_test` (22/1), `seated_lap_test` (48/24), `ground_sitters_test` (45/12), `ground_sit_test` (181/1), and `fight_pace_test` (14/1).
- **All 682 non-Godot lints, `tools/tests/test_*.py`, and Node tests:** **620 PASS, 45 FAIL, 17 SKIP/COULDN'T** (retired Playwright Chromium verifies omitted).
  - Key real findings among the 45 non-Godot failures:
    - `tools/tests/test_cache_key.py`: fails because `tools/harness.py:830` adds `grace / 4` to `tick = max(0.5, min(15.0, stall / 4, ...))`.
    - `tools/tests/test_bridges.py`, `tools/tests/test_gpu_lanes.py` failed; `test_verify_page.py` timed out at 600 s.
    - Full-kit ratchets above baseline: `check_cells` (+20), `check_kit_floating` (+15, known on `main`), `glb_readback` (+15), `check_pivots` (+252), `check_coplanar` (+149), `check_streets` (+31, known on `main`), `check_piece_budgets` (8 pieces over cap), `check_stale` (+545, retired HTML builds), `dep_graph` (`MODULARITY-PLAN.md`), `test-furnish-floor.js --all`, `tools/peer_check.js --run`.
    - Unpulled retired `dist/*.html` / `interiors-core.js` / `krator-vehicles.js` LFS pointers account for `check_budgets`, `test_route_and_budgets.py`, `test-ride*.js`, `test-fixtures.js`, `test-xanadu-scrap.js`.
    - Known `main` Node failure: `kits/fauna/tests/test-models.js`.

### 1c.4 Consolidated Godot Test-Suite Runner (New Tooling)

Built at the owner's request to avoid hundreds of separate Godot startups and GPU-lane round-trips:
- Files: `godot/tests/suite_fixture.gd`, `godot/tests/suite_test_base.gd`, `godot/tests/suite_runner.gd`, `tools/godot_suite.py`, `tools/tests/test_godot_suite.py` (untouched reserved files including `tools/test_all.py`).
- Runs compatible `extends SceneTree` tests sequentially inside one Godot process under one `tools/harness.py lock`, preserving `--fixed-fps` / GPU buckets, auto-isolating scene-CLI (`--drawn`, `--soils`, etc.) and `NavigationServer3D.map_get_iteration_id()` tests, recovering from native crashes, and auto-re-verifying any in-process failure standalone (`--verify-fails`).
- Self-test (`python tools/tests/test_godot_suite.py`): **9 / 9 PASS** in `4.44 s` (verifies parent-child inheritance, async `await process_frame` + per-test CLI args, `_process -> bool`, negative failure exit code, shared `SuiteFixture` reuse `hit_count == 1`, `KResult` `rc=77`, and `_init()` + `resource_path` literal + early CLI args).
- Validated on 92 tests in one Godot process (`0` crashes, exact check-for-check parity with standalone; e.g. `seated_lap_test` 7.3 s in-process vs 45.9 s standalone, `ground_sitters_test` 18.3 s vs 37.6 s, `sip_contact_test` 5.9 s vs 68 s).

---

## 1d. Timing the New Ground (`--soils` vs Old Ground)

- **Gate:** `>= 50 fps` (p50 frame time `<= 20 ms`) at 1920x1080 on RTX 5060 Laptop GPU, vsync off. **`--soils` was NOT switched on.**
- **Date / local hour:** `2026-12-30` `04:34:42` → `05:01:09` (back-to-back inside one `--priority --lane rtx` lock).
- **Commands:**
  ```powershell
  Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1920x1080 --script res://tests/xanadu_open_perf.gd -- --drawn --soils --hours=12 --only=meadow,forest_edge --out=shots/perf_soils
  Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1920x1080 --script res://tests/xanadu_open_perf.gd -- --drawn --hours=12 --only=meadow,forest_edge --out=shots/perf_old
  ```
- **Machine state:** RTX 5060 Laptop GPU held exclusively by this job; note that the separate `arc` lane was occupied by headless tests at the start of each run (`black ninth` stair check at 04:34; `eloquent-carson-vwlgqz` reverify at 04:50; `arc` became `(free)` before completion at 05:01). Both runs were heavily **GPU-bound** (`render_gpu_ms` 46–61 ms vs `render_cpu_ms` 3–16 ms).

| Stop (12:00) | Mode | FPS (p50) | Frame p50 | 1% Worst | GPU Time | Render CPU | Draws | Primitives | Trees / Blades | Load Time |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|---:|
| `forest_edge` | **WITH `--soils`** | **14.7 fps** | 68.14 ms | 70.99 ms | **61.1 ms** | 15.6 ms | 4,046 | 9.15 M | 6,572 / 19,030 | 312.8 s |
| `forest_edge` | **WITHOUT `--soils`** | **19.6 fps** | 50.96 ms | 157.38 ms | **46.2 ms** | 16.6 ms | 3,899 | 6.61 M | 6,679 / 20,062 | 257.6 s |
| `meadow` | **WITH `--soils`** | **16.6 fps** | 60.24 ms | 153.20 ms | **50.6 ms** | 5.7 ms | 1,276 | 7.71 M | 8,709 / 26,018 | — |
| `meadow` | **WITHOUT `--soils`** | **22.0 fps** | 45.39 ms | 131.27 ms | **55.8 ms** | 3.2 ms | 1,008 | 6.05 M | 9,345 / 62,543 | — |

### Visual Inspection of Screenshots (`shots/perf_soils/`, `shots/perf_old/`)
All four 1920x1080 PNGs were inspected directly:
- **`meadow-1200.png`:** `--soils` produces a large visual jump in ground detail — sculpted dirt/soil micro-relief with real scattered pebbles/stones, stratified red-and-chalk outcrop on the opposite ridge, richer deeper sky blue, and higher-contrast tree lighting. It thins the uniform pale grass carpet (`62,543` blades in old → `26,018` in `--soils`, visibly sparser on the hillside) to expose the scanned earth and green moss patches (foreground-right moss normal map looks slightly high-frequency/bubbly up close).
- **`forest_edge-1200.png`:** Full kit textures rendered cleanly on Gārdans-Brāit's painted timber-stair buildings in both shots. `--soils` adds mottled soil grain on the dirt road, deeper grass saturation, sharper distant mountain strata, and stronger sunlight/shadow contrast.
- **Verdict:** Neither mode currently reaches 50 fps at 1920x1080 on this laptop, and `--soils` costs roughly **-25% FPS** (+15–17 ms p50, +1.65–2.54 M primitives, +147–268 draws). `--soils` remains off.

---

## Things in the Handoff / Fold List That Turned Out to Be Wrong

1. **Job 1a bake order:** `HANDOFF-GEMINI-AFTER-FOLD-2026-12-29.md` lists Xanadu's `bake_natural_land.py` before `se-basins`. Because Xanadu copies `Ricochet Peaks` (`793 km²`) out of `se-basins-drawn`, `bake_se_drawn.py` + `bake_natural_land.py --land=se-basins` must run **before** Xanadu's `bake_natural_land.py` (otherwise Xanadu must be rerun afterward, as we did).
2. **`bake_terrain_control.py --check` frost check on Windows:** Line 626 compares compressed base64 `zlib` strings (`have.get('frost') == doc['frost']`) instead of decompressed cell arrays. Both `se-basins` (`0 / 7,680` cells differ) and `xanadu` (`0 / 18,414` cells differ) are mathematically identical to the committed data, failing only because Windows vs Linux `zlib.compress(..., 9)` differs by 1–2 bytes.
3. **`docs/archive/fold-tests-to-repeat-2026-12-29.txt` omitted `-- --drawn` switches on 10 Xanadu tests:** `xanadu_dam_test`, `xanadu_gihon_mount_test`, `xanadu_kirstabal_mount_test`, `xanadu_lakes_test`, `xanadu_landing_mount_test`, `xanadu_lower_villages_mount_test`, `xanadu_oh_flora_test`, `xanadu_qiblai_mount_test`, `xanadu_rivers_test`, and `xanadu_theodiga_shelf_test` all require `-- --drawn` (and `--no-flora`/`--no-grass` etc.) in their script headers, which the fold table left out.
4. **Full-checkout failures hidden in the cloud run:** With all kit colliders and character garments present, `skywatch_carts_test.gd` is `9/2` (not `11/0`, catching 69 building/wall collider clips + 2 overlaps), `skywatch_sim_audit_test.gd --days=2` is `43/3` (adding `C13 porter idle`), `skywatch_doors_test.gd` is `8/3` (not `10/1`), `character/ground_sitters_test.gd` is `45/12` (not `56/1`), and `character/coat_hang_test.gd` has `16 FAIL` (not `134/1`).
