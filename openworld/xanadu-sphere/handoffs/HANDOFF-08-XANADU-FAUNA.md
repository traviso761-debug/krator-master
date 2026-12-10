# Handoff to Xanadu Sphere `08` (`08-ECOLOGY-WEATHER.md`): 41-Species 5-Biome Fauna Library, Open-World Streamer, Danger Hooks & Food-Web Ledger

Ready-to-enable Godot modules and 425-check negative-paired verification suite covering the complete **41-species fauna roster** across **all 5 highland & caldera biomes** of the Xanadu Sphere (`1 = xanadu`, `2 = opal valley`, `3 = Oidong Valley`, `5 = godshearth`, `7 = High Rift`) in `res://biome_testbed.tscn`, `res://oidong.tscn`, `res://xanadu_open.tscn`, `res://xanadu_sphere.tscn`, and `xsphere/xs_world_sim.gd`.

---

## 1. Delivered & Upgraded Modules

| Module | Role |
|---|---|
| `godot/xanadu/xa_fauna.gd` | **41-species** `[G data]` ecology catalog (`SPECIES_CATALOG` with explicit `"biomes"`, `"temperament"`, `"aggression"`), `is_oidong_safe_record` & `species_for_biome` canon guards, 1K-PBR articulated `Node3D` rig builders (with unhydrated-LFS micro-grain fallback, skull-proud 3D glossy corneal gaze eyes `roughness = 0.032, clearcoat = 1.0`, diurnal `set_diurnal_glow(night_k)` toggling `0` daytime emissives to night photophore/thermal-copper glow, layer-1 `InspectPick` metadata), safe `land`/`crag`/`canopy`/`shallow_water`/`deep_water`/`flutter`/`sky` habitat finder, per-frame gait/fan/flutter/swim/soar/gape-jaw animation, and `KCombatBestiary` adapter (`XaFauna.combat_spec(species)`). |
| `godot/godshearth/gh_fauna.gd` & `gh_station_look.gd` | Upgraded all 7 native Hearths hexapods (`fin-mouse`, `fin-owl`, `hearth-stalker`, `sinter-strider`, `frost-trunker`, `cinder-crawler`, `cavern-leaper`) to genuine 1K-PBR `StandardMaterial3D` (`rock.basalt.columnar`, `stone.geyserite`, `ground.sinter.opaline`, `bark.lichen.crustose`), glossy corneal eyes, and live `work_k` (`max(night_k, ecl_k * 0.96)`) diurnal thermal-copper radiator glow (`0` daytime emission; warm copper glow at night and during giant eclipses), plus `build_rig_for_world(sp_key)` delegation into `XaFauna`. |
| `godot/xanadu/xa_fauna_world.gd` | Multi-biome sphere raster loader (`res://data/xanadu-sphere/` + live `XaRegion` overlay) active across polygons **`[1, 2, 3, 5, 7]`**, continuous hydrothermal vent field `hearth_heat_c(sx, sz, poly_idx)` (`GEOTHERMAL_VENTS_PX`), physical-field guild selector (`select_guild_and_pool` with strict `_filter_oidong_safe_pool` zero-aggression enforcement on `poly 3`), order-free deterministic `64 × 64 m` sphere-cell herd planner (`plan_cell`, `plan_box` via `KRand.hash_ints`), pure minute-indexed pose evaluator (`pose_at_minute`), `SceneAnchor` floating-origin ring-pooled `Node3D` streamer (`280 m / 320 m` walkers, flutterers & swimmers; `620 m / 680 m` soaring `bone_eater`, `fin_owl` & `lake_plesiosaur`), **7 `XsDanger` predator stretches** (`register_encounter_sources`), and **33-population 365-day Lotka-Volterra food-web & regional trade-good harvest ledger**. |
| `godot/opalvalley/ov_station_look.gd` | Live embodiment of `opal_tahr`, `opal_mussel`, `opal_damselfly`, `lamp_glider` (diurnal cyan photophores), `plateau_kiang`, `frost_trunker`, `bone_eater`, `cloud_leopard`, `ice_lake_char`, `lake_diver`, and `lake_plesiosaur` across all 5 Opal Valley stations (`glacier`, `upperbed`, `middlebed`, `lowerbed`, `riftmouth`) + curated `[Fauna]` POIs. |
| `godot/oidong_highrift/oh_region_look.gd` | Live embodiment of all peaceful Oidong endemics & domestic stock (`moon_bear`, `pool_deer`, `mist_crane`, `petal_moth`, pastel `lotus_carp`, `giant_honeybee`, `yak`, `alpaca`, `plateau_kiang`, `bone_eater`, plus peaceful Cold-Hearths `fin_mouse`, `fin_owl`, `cinder_crawler` on `oidong/hearths`; `0` predators) across all 4 Oidong stations, and full High Rift chasm, mineral-pool, Cold-Hearths & alpine fauna (`colonnade_pika`, `cinnabar_brine_shrimp`, `cavern_leaper`, `sinter_strider`, `fin_owl`, `fin_mouse`, `cinder_crawler`, `frost_trunker`, `reindeer`, `cloud_leopard`, `gapebill`, `ice_lake_char`, `bone_eater`) across all 5 High Rift stations including `highrift/gjar`. |
| `godot/oidong/ov_village.gd` & `godot/oidong.gd` | `ValleyVillage.populate_hamlet_fauna(people_root, lots, ...)` populates standalone Oidong monastery & village `xa_fishponds` (`lotus_carp`), `xa_apiary` (`giant_honeybee`), `xa_corral`/`ov_byre`/`xa_dairy` (`yak`), `xa_pens` (`alpaca`), `xa_orchard_plot` (`petal_moth`, `moon_bear`), and `xa_ghat` (`pool_deer`, `mist_crane`) under `people_root/HamletYardFauna` without altering `hamlets_node` batch counts. |
| `godot/krator/micro_fauna.gd` | Opaline/nacre and pastel Oidong ambient butterfly & dragonfly `MultiMesh` swarms enabled across `opalvalley` (below glacier) and `highrift` (`valley`, `mirror`) alongside `xanadu` and `oidong`. |
| `godot/tests/xanadu_fauna_test.gd` | **425-check** headless negative-paired test suite verifying all 41 rigs, PBR textures, corneal eyes, diurnal night/day emission toggle (`0` daytime emissives), Oidong zero-aggression canon invariants (+ planted predator/aggression negatives), polygons `1, 2, 3, 5, 7` streaming (+ Catch `poly 6` & town-core negatives), `populate_hamlet_fauna`, order-free `64 m` tile-split invariance, zero-leak ring-pool recycling, all 7 `XsDanger` stretches (+ Oidong 24h zero-encounter negative), and 33-population 365-day food-web equilibrium + regional trade-good yields + predator-removal prey expansion. |

---

## 2. Complete 41-Species Xanadu-Sphere Roster (`XaFauna.SPECIES_CATALOG`)

### A–F. Core Xanadu, Deep-Lake, Cold-Highland & Shared Serene Guild (23 Species)
1–5. **Signature Wave 1**: `yak`, `plateau_kiang`, `cloud_leopard` (`predator`), `bone_eater`, `ice_lake_char`
6–9. **Deep-Lake & River (`FA_WD_LAKE`)**: `lake_plesiosaur` (*"one to a lake"* at `PLESIOSAUR_CELLS`: Lake Erehwon, Lake Gihon, Opal Lake), `lake_sturgeon` (`roe`), `giant_pike`, `lake_diver`
10–12. **Cold-Highland Hexapods**: `frost_trunker`, `gapebill` (`predator`), `clubback`
13–14. **Highland Domestic Stock (`FA_WD_DH`)**: `alpaca`, `reindeer`
15–18. **Orientalist Vale & Canopy**: `imperial_peafowl`, `lotus_koi_carp` (3 brocade morphs), `cloud_gibbon`, `mandarin_teal`
19–23. **Shared Serene Highland Guild (`OhSereneFauna`)**: `shangri_crane`, `red_panda`, `cloud_musk_deer`, `eared_pheasant`, `golden_takin`

### G. Opal Valley Sinter-Terrace & Rift-Mouth Endemics (4 Species)
24. `opal_tahr` — Shimmer-Coated Opal Tahr (`grazer`, steep opaline sinter & moonglass-scarp caprid; yields `opal_wool`, `meat`, `hide`)
25. `opal_mussel` — Nacreous Opal Sinter Mussel (`filter_feeder`, rainbow-nacre shell clusters cemented along warm opaline cascade lips; yields `opal_pearl`, `nacre_shell`)
26. `opal_damselfly` — Iridescent Opaline Damselfly (`pollinator`, 4-winged prism-veined damselfly hovering over turquoise sinter pools)
27. `lamp_glider` — Rift-Mouth Lamp-Glider (`browser`, dense-air patagial canopy glider at the `1.68 atm` Rift-mouth forest with cyan photophores that kindle only at dusk/night)

### H. Oidong Valley Peaceful Endemics & Monastery Apiary Stock (6 Species — Strict `aggression == 0.0`)
28. `moon_bear` — Oidong Cream-Crescent Moon Bear (`browser`, docile glossy black orchard windfall & honeycomb browser with cream V-crescent chest blaze; `aggression: 0.0`)
29. `pool_deer` — Antlerless Oidong Pool Deer (`grazer`, graceful willow-shore & lotus-shallows cervid; `aggression: 0.0`)
30. `mist_crane` — Rose-Crowned Oidong Mist Crane (`grazer`, pearl-grey & mist-blue wading crane of the mirror pools; `aggression: 0.0`)
31. `petal_moth` — Giant Blossom Petal-Moth (`pollinator`, crepuscular cream-and-peach silk-winged moth with long plumose antennae; yields `silk_cocoon`)
32. `lotus_carp` — Pastel Oidong Lotus Carp (`water`, 3 serene pastel cream-blush, peach-pearl & mist-slate morphs schooling in Oidong mirror pools and `xa_fishponds`)
33. `giant_honeybee` — Docile Terrace Honeybee (`pollinator`, golden-banded monastery & orchard apiary bee; yields `honey`, `wax`)

### I. High Rift Basalt-Fissure & Hyper-Mineral Pool Specialists (2 Species)
34. `colonnade_pika` — Singing-Gjár Colonnade Pika (`grazer`, round-eared alpine lagomorph hay-piling on hexagonal basalt column ledges)
35. `cinnabar_brine_shrimp` — Cinnabar-Tint Sinter Brine-Swimmer (`filter_feeder`, translucent vermilion-and-turquoise phyllopod swarms in warm verdigris/cinnabar mineral pools)

### J. God's Hearth & Cold-Hearths Thermosynthetic Vent-Disc Hexapods (6 Delegated Species + `frost_trunker` = 7 Total)
36. `fin_mouse` — Tallow-Scraping Fin-Mouse (`grazer`, small 6-limbed hearth-stalk climber with twin dorsal copper radiator sails; yields `tallow_wax` trail sign; peaceful in Oidong Cold Hearths)
37. `fin_owl` — Thermal-Soaring Fin-Owl (`flyer`, 4-winged hexapod glider riding warm vent updrafts; docile sky-soarer, `aggression: 0.0`)
38. `hearth_stalker` — Coal-Moss Hearth-Stalker (`predator`, nocturnal 6-limbed black-plated ambush hexapod with retractable thermal-copper radiator vanes; **excluded from Oidong `poly 3`**)
39. `sinter_strider` — Prismatic Sinter-Strider (`grazer`, long-legged 6-limbed mineral-terrace wader grazing thermophilic bacterial mats in `godshearth` and `highrift`)
40. `cinder_crawler` — Armoured Cinder-Crawler (`grazer`, low basalt-plated fumarole-apron & ember-mat detritivore; peaceful in Oidong Cold Hearths)
41. `cavern_leaper` — Ring-Fault Cavern-Leaper (`grazer`, long-hindlimbed basalt-headwall & Singing-Gjár fissure wall-hopper)

---

## 3. Session `08` Drop-In Wiring Guide (4 Steps)

### Step A — Flip Multi-Biome Streamer Default-On in `godot/xanadu_open.gd`
`godot/xanadu_open.gd:L184` already mounts `XaFaunaWorld` under `anchor` (`SceneAnchor`), and `XaFaunaWorld.ACTIVE_SPHERE_POLYGONS` now streams polygons **`[1, 2, 3, 5, 7]`** (`xanadu`, `opal valley`, `Oidong Valley`, `godshearth`, `High Rift`) automatically whenever `allow_ecotone_neighbours = true` (default):
```gdscript
# Flip line 184 in godot/xanadu_open.gd (_setup_life) from opt-in --fauna to default-on:
if not OS.get_cmdline_user_args().has("--no-fauna"):
```
Test live right now with:
```powershell
$env:KRATOR_VRAM = "s3tc"
& "C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe" --resolution 1920x1080 --path godot res://xanadu_open.tscn '--' --drawn --fauna --start=erehwon
```

### Step B — Register All 7 Regional Predator Danger Stretches in `xs_world_sim.gd`
```gdscript
const XaFaunaWorld := preload("res://xanadu/xa_fauna_world.gd")

var ecology_ledger: Dictionary = XaFaunaWorld.make_default_ledger()
XaFaunaWorld.register_encounter_sources(encounters, party_ctx_fn, ecology_ledger)
```
This registers **7** non-flat `XsDanger.roll_fn` (`KPARAMS.encounterRate`) stretches (**0** in Oidong Valley, preserving canon Oidong sanctuary safety across all 24 hours):
1. `xa_pred_leopard_thalaba_hearth` (`cloud_leopard`, Xanadu Thalaba–Godshearth crags, crepuscular peak)
2. `xa_pred_leopard_strongbow_scarp` (`cloud_leopard`, Xanadu Strongbow–Mist-Gārdan scarp)
3. `xa_pred_gapebill_twins_alph` (`gapebill`, Xanadu Twins–Alph boulder pass)
4. `xa_pred_gapebill_gold_march` (`gapebill`, Xanadu Gold–Brow-Crag south march)
5. `gh_pred_hearth_stalker_caldera` (`hearth_stalker`, God's Hearth caldera coal-moss discs, **nocturnal** peak when radiator vanes open)
6. `ov_pred_leopard_laitwal_terraces` (`cloud_leopard`, Opal Valley Laitwal moonglass & sinter scarp)
7. `hr_pred_gapebill_singing_gjar` (`gapebill`, High Rift Dorsal Wedge & Singing Gjár basalt horst)

### Step C — Tick the 33-Population Food-Web & Regional Trade-Good Ledger in `xs_world_sim.gd`
```gdscript
XaFaunaWorld.step_food_web_days(ecology_ledger, 1)
```
Route `ecology_ledger["harvested_kg"]` into `03`/`04` settlement market stocks:
- **Xanadu**: `meat`, `fish`, `roe` (`lake_sturgeon` at Erehwon & Pher), `hide`, `wool` (`yak`, `alpaca`)
- **Opal Valley**: `opal_wool` (`opal_tahr` shimmer fleece at Laitwal/Renbo-Phal), `opal_pearl` (`opal_mussel` nacre pearls)
- **Oidong Valley**: `honey` & `wax` (`giant_honeybee` monastery apiaries; `0` hunting harvest in Oidong)
- **God's Hearth & Cold-Hearths Rim**: `tallow_wax` (hearth-stalk tallow beads gathered along `fin_mouse` trails)

### Step D — Enlist Wild Predators in `kparty_combat.gd`
`XaFauna.combat_spec(kind)` and `XaFauna.new().build_species_rig(kind)` now cover all three regional wild ambushers (`"cloud_leopard"`, `"gapebill"`, and God's Hearth `"hearth_stalker"`).

---

## 4. Verification Commands

```powershell
$env:KRATOR_VRAM = "s3tc"
& "C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path godot -s res://tests/xanadu_fauna_test.gd
& "C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path godot -s res://tests/xanadu_danger_test.gd
```
