# Result — Gemini Town Sims onto Shared Recipes & `KBeast` (2026-12-29)

Branch: `gemini/town-sims` (worktree `C:\Users\travi\Documents\krator-gemini-town-sims`, cut from `claude/town-audit-adapters-c95cc8` at `ec2522de05`, not pushed and not merged).

## 1. What Was Done (Commits in Order)

1. **`cde76f42e1` — Mav's Refuge (`godot/mavs_refuge/`)**
   - Authored plain-data `godot/mavs_refuge/mr_works.gd` and migrated `mr_sim_layer.gd` onto `KTownLines` (`place`, `come_due`, `held`, `run`, `govern_view`) gated by `beast_riders` (`spider_silk`) for the Confederacy's works and `yuni` (`chemistry_3`) for Yuni Oil Lease IV's prism-oil refinery.
   - Added 13 intermediate and gathered goods previously missing from Mav's Refuge (`grain`, `flour`, `bread`, `fruit`, `fodder`, `livestock`, `raw_hides`, `leather`, `bone`, `fuelwood`, `charcoal`, `timber`, `tanbark`), drew bounded roadside convoy yards (`hold_yard_*`) within 9 m of each stop clear of roads and crops, added 20 canopy porters with reserved larder shelves and central canopy beds, assigned valley-gorge fungus hands by routed lift walk and Enclave workers to nearby Lease IV beds, and walked `livestock` on the hoof rather than in crates.
   - Moved Mav's Refuge pack convoys (`mr_sim_layer.gd`), root/valley pasture herds (`mr_fauna_stations.gd`), and nomad moot tethered ground mounts (`mr_nomad_camp.gd`, flyers left alone) onto `KBeast` (`on_road`, `graze`, `go`, `lie`, `legs`) with measured spine pack heights (`_back_y`).
   - Added `_mavs_refuge(reg)` positive and negative checks to `godot/tests/sim/ktown_registry_test.gd` and visually inspected 6 noon RTX Vulkan Forward+ screenshots of yards, moving/staged trains, pastures, nomad mounts, and Crown stalls.

2. **`2dd6d243ac` — Skywatch (`godot/skywatch/`)**
   - Authored plain-data `godot/skywatch/sw_works.gd` (`POLITY := "jimjam"`) and migrated Skywatch's 38 works places in `sw_sim_layer.gd` alone onto `KTownLines` (`place`, `come_due`, `run`, `govern_view`), removing every inline `"recipe"` rate and input/output dictionary from `_register_all_places()` while leaving the rest of the 12k-line file untouched.
   - Preserved kg <-> unit conversion through `SkywatchItemCatalog`, section-capacity clamping (`_hold_room`), either-or input binding to each place's drawn container sections, and Jimjam's `instruments_2` tech gate (mounting imported Roketstad `lens-blanks` and `precision-parts` passes; grinding raw lens blanks at `instruments_3` is refused).
   - Added `_skywatch(reg)` positive and negative checks to `godot/tests/sim/ktown_registry_test.gd`.

3. **`33e839f82a` — Esper (`godot/esper/`)**
   - Replaced Esper's private `_place_lines`, `_worker_rec`, `_split_hands`, `held`, `_produce_hour`, and `_govern_hour` logic in `godot/esper/es_sim_layer.gd` with shared `KTownLines` (`place`, `come_due`, `held`, `run`, `govern_view`), keeping `func _produce_hour()` inside `_slice` (`H2`) and achieving exact line-for-line 10-day `town_audit` parity before and after.
   - Moved Esper's caravan pack dromedaries (`_update_camels`) onto `KBeast` (`on_road`, `go`, `lie`, with `terrain_h` on `es_ground.gd`), standing still when the clock is held and holding `>= 5.0 m` sequential headway (`min_camel_sep = 5.00 m >= 4.8 m`).
   - Added `_esper(reg)` positive and negative checks to `godot/tests/sim/ktown_registry_test.gd` and visually inspected noon RTX Vulkan Forward+ screenshots of the north-track camel train on `KBeast`, the caravan halt outside the North Gate, and the open market's stalls and sacks.

4. **`57f30dae7f` — Fifth Registry Check (`godot/krator/sim/town/ktown_registry.gd`, `godot/tests/sim/ktown_registry_test.gd`)**
   - Implemented TECH-TREE §6.4's fifth check (`check_town_source` and `check_town_files`): no migrated town script (`TOWN_WORKS_FILES`, 15 scripts across all migrated towns) may state its own production rate, time (`per_hr`, `per_hour`, `rate_kg_hr`, `min`, `hold_h`, etc.), inline `"recipe": {...}` map, or `KTownWork.recipe(...)` call for any recipe or made good in `registry.json` (including local aliases in `NAMES`, while allowing gathered-only non-recipe draws such as `water`).
   - Verified all 15 migrated town files pass (`0` violations) and added negative test cases that fail as required (`ktown_registry_test`: `64 passed, 0 failed`).

5. **Classification of Remaining 8 Towns (`godot/krator/sim/RECONCILE.md`) & This Report**
   - Classified **Ys, Gihon, Qiblai, Strongbow, Lightwall, Deep Ward, Warden, Lizardmen** in `RECONCILE.md` and stopped to ask the owner which should become full sims.

---

## 2. Ten-Day `town_audit` Lines (Before & After) and Companion Checks

Every run below was executed through `python tools/harness.py lock` and verified free of `"mem" is null` (`0` occurrences).

### Mav's Refuge (`--town=mavs_refuge --days=10`)
- **Before**: `town_audit mavs_refuge: 22 passed, 3 failed, 0 missing`
  - `walking: 9.6%`; `127155 citizens' meals, 135900 drinks`; `28989 kg made, 1542 kg spoiled, 1746 convoy deliveries, 147 porter deliveries, 9080 stall sales`
  - Failed: `C9 meals (215)`, `C11 stacked (77281)`, `G1 ungoverned (1: prism_resin 598 to 4254 kg)`
- **After**: **`town_audit mavs_refuge: 25 passed, 0 failed, 0 missing`**
  - `walking: 12.4%`; `131117 citizens' meals, 132979 drinks`; `30352 kg made, 2350 kg spoiled, 224 kg beast feed, 153 kg wear; 1032 convoy deliveries, 1018 porter deliveries, 5841 stall sales`; `4424 lift rides, 0 route failures`
- **Companion suites**: `mavs_refuge_sim_test` `14/0`, `mavs_refuge_test` `40/0`, `mavs_refuge_society_party_test` `10/0`, `kbeast_test` `29/0`.

### Skywatch (`--town=skywatch --days=10`, works-only scope)
- **Before**: `town_audit skywatch: 18 passed, 5 failed, 2 missing`
  - `walking: 14.6%`; `720 citizens, 14462 meals (276 eaten out), 14918 drinks, 30943 errands, 320 bags home; 221 porter hauls, 1218 cart deliveries, 127 caravan trades, 0 route failures`
  - Failed: `C7 work (4)`, `C9 meals (2)`, `I2 teleport (55)`, `I5 cart over (323)`, `G1 ungoverned (1: qiviut_wool 33 to 138)`
- **After**: **`town_audit skywatch: 19 passed, 4 failed, 2 missing`**
  - `walking: 14.6%`; `720 citizens, 14462 meals (281 eaten out), 14904 drinks, 39318 errands, 325 bags home; 165 porter hauls, 1047 cart deliveries, 127 caravan trades, 0 route failures`
  - **`I5 cart over` improved from 323 failures to PASS**; remaining non-works failures: `C7 work (17)`, `C9 meals (2)`, `I2 teleport (56)`, `G1 ungoverned (3)`.
- **Companion suites**: `skywatch_sim_audit_test` (`--days=2`) **`44 passed, 0 failed`**; `skywatch_test` passed all 15 simulation assertions (`0.00000` goods/money residuals, `0` container overflows, `0.00` optics & almanacs under 36 h blockade; 1 pre-existing non-sim `wind_astrolabes` single-frame wheel-rotation check in `sw_celestial.gd` failed).

### Esper (`--town=esper --days=10`)
- **Before**: `town_audit esper: 24 passed, 1 failed, 0 missing`
  - `walking: 12.8%`; `755 citizens, 138 households, 26789 meals, 40691 drinks, 1147 purchases, 5 doles, 0 hungry`; `20 caravan trades, 2424 carried loads (39144 kg), 884 porter trips`
  - Failed: `C6a stuck walking (20)` (20 lancers walking back to `es.lot.0` at 174 min after day 38's far raid all-clear; allowed in `esper_sim_audit_test.gd`)
- **After**: **`town_audit esper: 24 passed, 1 failed, 0 missing`** *(identical line for line)*
  - `walking: 12.8%`; `755 citizens, 138 households, 26789 meals, 40691 drinks, 1147 purchases, 5 doles, 0 hungry`; `20 caravan trades, 2424 carried loads (39144 kg), 884 porter trips`
  - Failed: `C6a stuck walking (20)` (same 20 lancers on day 38 09:01)
- **Companion suites**: `esper_sim_audit_test` (`--no-desert --days=2`) **`24 passed, 0 failed`**; `esper_test` **`56 passed, 0 failed`** (`min_camel_sep = 5.00 m >= 4.8 m`); `ktown_registry_test` **`64 passed, 0 failed`**.

---

## 3. New `"basis": "estimate"` Recipes & `gathered` Entries for Owner Review

Added to `godot/krator/sim/registry.json` (`check()` passes with 0 errors):

| Recipe / Entry | Town | Inputs -> Outputs (kg) | `min` / `hold_h` | Station & Gate |
|---|---|---|---|---|
| `dyed_silk` | Mav's Refuge | `spider-silk\|silk-cloth` 1.0, `siphon-wax\|dye-tropical` 0.25, `fuelwood` 0.5, `water` 4.0 -> `dyed-silk` 1.0 | 30 min, 24 h hold | `dye_vat`, `textiles_1` |
| `charcoal_wood` | Skywatch | *(forest felling + clamp)* -> `charcoal` 1.0 | 15 min | `charcoal_clamp`, `extraction_1` |
| `birch_tar_wood` | Skywatch | *(bark stripping + retort)* -> `pitch-tar` 1.0 | 36 min | `tar_kiln`, `chemistry_1` |
| `tandoor_bread` | Skywatch | `flour` 1.0, `water` 0.6, `salt` 0.02, `charcoal` 0.35 -> `flatbread` 1.3 | 12 min | `hearth` / `bread_oven`, `food_1` |
| `samovar_chai` | Skywatch | `tea\|herbs` 0.03, `water` 1.0, `charcoal` 0.1 -> `chai` 1.0 | 12 min | `hearth` / `kitchen`, `food_1` |
| `pass_arrack` | Skywatch | `grain` 2.0, `fruit` 1.5, `water` 4.0, `charcoal` 1.0 -> `spirits` 1.0 | 60 min | `pot_still`, `food_2` |
| `tar_poultice` | Skywatch | `herbs` 0.5, `pitch-tar` 0.4, `salt` 0.1 -> `poultice` 1.0 | 60 min | `apothecary_bench`, `medicine_1` |
| `cotton_cloth` | Skywatch | `cotton` 1.2 -> `cloth` 1.0 | 600 min | `loom`, `textiles_2` |
| `bronze_tools` | Skywatch | `bronze` 1.15, `charcoal` 0.9, `pitch-tar` 0.1 -> `tools` 1.0 | 360 min | `forge`, `metal_2` |
| `brass_optics_cast` | Skywatch | `bronze` 0.7, `lens-blanks` 0.35, `charcoal` 0.5 -> `instruments` 1.0 | 60 min | `clockmaker_bench` / `forge`, `instruments_2` |
| `optics_fitted` | Skywatch | `lens-blanks` 0.4, `precision-parts` 0.4, `bronze` 0.3 -> `instruments` 1.0 | 60 min | `clockmaker_bench`, `instruments_2` |
| `almanacs_folio` | Skywatch | `palm-folio` 1.1, `charcoal` 0.1 -> `books` 1.0 | 45 min | `print_press` / `scribe_desk`, `paper_2` |
| `almanacs_observatory` | Skywatch | `palm-folio` 1.0, `lens-blanks\|precision-parts` 0.15 -> `books` 1.0 | 60 min | `print_press` / `scribe_desk`, `instruments_2` |
| `gathered`: `lens-blanks`, `palm-folio`, `precision-parts` | Skywatch | Imported Roketstad optical/escapement blanks & Jimjam palm-paper reams | — | `gathered` list |

---

## 4. What Is Open (Decision Needed from the Owner)

1. **Which of the 8 remaining thin town layers should become full sims?**
   None of the eight towns without an adapter is a real sim today (classified in `godot/krator/sim/RECONCILE.md`):
   - **Ys** (`godot/ys/ys_sim_layer.gd`): *a crowd with a small ledger* (780 static citizen records, a 6-hour setup-only 9-good float loop, and `KratorSimCrowd` waypoint loops).
   - **Gihon** (`godot/gihon/gh_sim.gd`), **Qiblai** (`godot/qiblai/qb_sim.gd`), **Strongbow** (`godot/strongbow/sb_sim.gd`), **Lightwall** (`godot/lightwall/lw_sim.gd`), **Warden** (`godot/warden/wd_sim.gd`), **Lizardmen** (`godot/lizardmen/lz_sim_layer.gd`): *a crowd with a small ledger* (16–40 `KratorSimCrowd` two-waypoint walkers and a 4-pot zero-sum float loop).
   - **Deep Ward** (`godot/deep_ward/dw_sim.gd` + `dw_life.gd`): *a replay of a precomputed 91-day macro fleet-and-ledger table* (`KCAMP.fleetWorld` over `golden-tide.json`) paired with decorative crowd/fauna loops.
2. **Pre-existing non-works items left untouched by rule:**
   - Skywatch's non-works `town_audit` checks (`C7`, `C9`, `I2`, `G1` on imported `qiviut_wool` / `cotton_bale` / `ancient_salvage`) and `sw_celestial.gd`'s single-frame `wind_astrolabes` rotation threshold (`0.0014 < 0.002 rad`), left untouched per *"do its works alone, touch nothing else in it"*.
   - Esper's day-38 `C6a` in `town_audit.gd` (the 20 lancers walking home from a far raid all-clear at `174 min`, which `esper_sim_audit_test.gd` explicitly exempts).
