# Handoff to Xanadu Sphere `08` (`08-ECOLOGY-WEATHER.md`): Xanadu 23-Species Fauna Library, Open-World Streamer, Danger Hooks & Food-Web Ledger

Ready-to-enable Godot modules and negative-paired verification suite for Xanadu's complete 23-species fauna roster across `res://biome_testbed.tscn`, `res://xanadu_open.tscn`, `res://xanadu_sphere.tscn`, and `xsphere/xs_world_sim.gd`.

---

## 1. Delivered Modules

| Module | Role |
|---|---|
| `godot/xanadu/xa_fauna.gd` | 23-species `[G data]` ecology catalog (`SPECIES_CATALOG`), 1K-PBR articulated `Node3D` rig builders (with unhydrated-LFS micro-grain fallback, skull-proud 3D glossy corneal gaze eyes `roughness = 0.032, clearcoat = 1.0`, `0` emissive surfaces, layer-1 `InspectPick` metadata), safe land/crag/canopy/water/sky habitat finder, per-frame gait/fan/swim/soar/gape-jaw animation (`pose_rig_at_time`), and `KCombatBestiary` adapter (`XaFauna.combat_spec(species)`). |
| `godot/xanadu/xa_fauna_world.gd` | Sphere raster loader (`res://data/xanadu-sphere/` + live `XaRegion` overlay), continuous physical-field guild selector (`select_guild_and_pool`), order-free deterministic `64 × 64 m` sphere-cell herd planner (`plan_cell`, `plan_box` via `KRand.hash_ints`), pure minute-indexed pose evaluator (`pose_at_minute`), `SceneAnchor` floating-origin ring-pooled `Node3D` streamer (`280 m / 320 m` walkers & swimmers; `620 m / 680 m` soaring `bone_eater` & `lake_plesiosaur`; `60 / 20 / 6 Hz` animation LOD), `XsDanger` predator encounter registrar (`register_encounter_sources`), and 365-day Lotka-Volterra food-web & harvest ledger (`make_default_ledger`, `step_food_web_days`). |
| `godot/xanadu/xa_station_look.gd` | Live embodiment of all 23 Xanadu species and curated `[Fauna]` POIs across all 7 Xanadu testbed stations (`steppe`, `floor`, `cloud`, `descent`, `ranges`, `gills`, `alph-head`). |
| `godot/xanadu_open.gd` | Preloads `XaFaunaWorld` and mounts `XanaduFaunaWorld` under `SceneAnchor` in `_setup_life()` when `--fauna` is passed (`--no-fauna` forces off). |
| `godot/tests/xanadu_fauna_test.gd` | 224-check headless negative-paired test suite verifying all 23 rigs, PBR textures, glossy eyes, `0` emissives, `KCombatBestiary` specs, sphere guilds, town-core & polygon negatives, order-free `64 m` tile-split invariance, ring-pool zero-leak recycling, `XsDanger` dusk/stealth/extirpation behavior, and 365-day food-web equilibrium + predator-removal prey expansion. |

---

## 2. Complete 23-Species Xanadu Roster (`XaFauna.SPECIES_CATALOG`)

### A. Canonical `kits/fauna` East Rift Highlands / Xanadu Signature Wave 1 (`BIOME-FAUNA-PLAN.md`)
1. `yak` — Shaggy Xanadu Yak (`grazer`, domestic/pasture; yields `meat`, `milk`, `hide`, `wool`, `hair`)
2. `plateau_kiang` — Chestnut Plateau Kiang (`grazer`, mare-led upland equid bands)
3. `cloud_leopard` — Xanadu Cloud Leopard (`predator`, crepuscular crag & cloud-forest ambush felid)
4. `bone_eater` — Bearded Bone-Eater / Lammergeier (`flyer`, 2.5 m cliff & sky-burial thermal soarer + perched crag mode)
5. `ice_lake_char` — Red-Bellied Ice-Lake Char (`water`, cold caldera-lake & glacial-stream salmonid)

### B. Canonical `FA_WD_LAKE` Deep-Lake & River Guild (`krator-fauna-wild.js`)
6. `lake_plesiosaur` — Xanadu Lake Plesiosaur (`water`, 5.2 m four-flippered deep-lake legend; *"one to a lake"* at `PLESIOSAUR_CELLS` in Lake Erehwon, Lake Gihon, and Opal Lake)
7. `lake_sturgeon` — Armoured Lake Sturgeon (`water`, 3.0 m scute-plated bottom cruiser; Erehwon/Pher `roe` delicacy)
8. `giant_pike` — Giant Reed-Pike (`water`, 1.9 m lotus-stem & reed-margin ambush fish)
9. `lake_diver` — Crested Lake Diver (`water`, chestnut-collared caldera diving waterbird)

### C. Canonical Native Six-Limbed Cold-Highland Hexapods (`krator-fauna-wild.js`)
10. `frost_trunker` — Woolly Frost Trunker (`grazer`, 6-limbed yak-furred alpine cushion & lichen browser with flexible trunk)
11. `gapebill` — Highland Gapebill (`predator`, 800 kg 6-limbed centaur-gait boulder ambusher with splitting toothed cobalt-blue beak)
12. `clubback` — Dry-Margin Clubback (`grazer`, 4.5 t 6-limbed dry-spur browser with spade snout & 4 dorsal display clubs)

### D. Canonical Highland Domestic Pasture Stock (`FA_WD_DH`)
13. `alpaca` — Plateau Fleece Alpaca (`grazer`, domestic camelid)
14. `reindeer` — Highland Antlered Reindeer (`grazer`, palmate-antlered cold-highland herded deer)

### E. New Orientalist Vale, Palace-Garden, Canopy & Lotus-Pool Species (Covering Xanadu's Absences)
15. `imperial_peafowl` — Xanadu Imperial Peafowl (`grazer`, royal sapphire neck, 5-pin coronet, and articulated 11-plume 3D-ocelli emerald/bronze display wheel)
16. `lotus_koi_carp` — Imperial Brocade & Lotus Carp (`water`, 3 brocade color morphs: `kohaku`, `yamabuki`, `jade_sanke` schooling in lotus shallows & garden basins)
17. `cloud_gibbon` — Silken Cloud-Gibbon (`browser`, cream-browed golden & charcoal canopy ape perched in tree crowns)
18. `mandarin_teal` — Jade-Winged Mandarin Duck (`water`, jewel-plumaged pairs with twin upright burnt-amber sail-vanes)

### F. Shared Peaceful Oidong / High-Rift Guild (Unified via `OhSereneFauna`)
19. `shangri_crane` — Black-Necked / Red-Crowned Shangri-La Crane
20. `red_panda` — Cloud-Bamboo Red Panda
21. `cloud_musk_deer` — Tufted Cloud Musk-Deer
22. `eared_pheasant` — Imperial White-Eared Cloud-Pheasant
23. `golden_takin` — Golden Cloud-Takin

*(Note: on `xanadu/gills` and `xanadu/alph-head`, the native White Gills tidal-breath hexapods `breathrider`, `beadrunner`, and `throatmaw` remain active via `godot/hearths_gills/hg_thermosynth_and_gills.gd`.)*

---

## 3. Session `08` Drop-In Wiring Guide (4 Steps)

### Step A — Flip Default-On in `godot/xanadu_open.gd`
`godot/xanadu_open.gd:L184` already mounts `XaFaunaWorld` under `anchor` (`SceneAnchor`) so floating-origin 4 km rebases move zero animal nodes:
```gdscript
# Current opt-in gate in godot/xanadu_open.gd (_setup_life):
if OS.get_cmdline_user_args().has("--fauna") and not OS.get_cmdline_user_args().has("--no-fauna"):
```
To test immediately:
```powershell
$env:KRATOR_VRAM = "s3tc"
& "C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe" --resolution 1920x1080 --path godot res://xanadu_open.tscn '--' --drawn --fauna --start=erehwon
```
When `08` signs off on region-wide streaming alongside Oidong (`moon_bear`, `pool_deer`, `mist_crane`, `petal_moth`) and Opal Valley (`opal_tahr`, `opal_mussel`), flip line 184 to `if not OS.get_cmdline_user_args().has("--no-fauna"):`.

### Step B — Register Non-Flat Predator Danger Stretches in `xs_world_sim.gd`
In `xsphere/xs_world_sim.gd` (where `encounters` and `party_ctx_fn` are initialized):
```gdscript
const XaFaunaWorld := preload("res://xanadu/xa_fauna_world.gd")

# During sim setup:
var ecology_ledger: Dictionary = XaFaunaWorld.make_default_ledger()
XaFaunaWorld.register_encounter_sources(encounters, party_ctx_fn, ecology_ledger)
```
This registers 4 non-flat `XsDanger.roll_fn` (`KPARAMS.encounterRate`) stretches:
- `xa_pred_leopard_thalaba_hearth` (`cloud_leopard`, Thalaba–Godshearth crags, crepuscular peak at dawn/dusk)
- `xa_pred_leopard_strongbow_scarp` (`cloud_leopard`, Strongbow–Mist-Gārdan scarp)
- `xa_pred_gapebill_twins_alph` (`gapebill`, Twins–Alph boulder pass)
- `xa_pred_gapebill_gold_march` (`gapebill`, Gold–Brow-Crag south march)

Each registered source carries `src["combat_spec"] = XaFauna.combat_spec(sp_key)` and scales `src["groups"]` dynamically by `populations[sp] / carrying_cap[sp]` (extirpating a predator drops its encounter probability to `0.0`).

### Step C — Tick the Daily Food-Web & Harvest Ledger in `xs_world_sim.gd`
Once per simulated game day in `xs_world_sim.gd`:
```gdscript
XaFaunaWorld.step_food_web_days(ecology_ledger, 1)
# Re-sync predator encounter group counts if populations shifted meaningfully:
# XaFaunaWorld.register_encounter_sources(...) or update src["groups"]
```
And route `ecology_ledger["harvested_kg"]` (`meat`, `fish`, `roe`, `hide`, `wool`) into `03`/`04` town settlement market stocks (especially `lake_sturgeon` `roe` at Erehwon and Pher, `ice_lake_char` `fish` at lakeshore docks, and `yak`/`alpaca` `wool` & `meat` at upland pastures).

### Step D — Enlist Wild Predators in `kparty_combat.gd`
When `encounters.roll(at, hour, "road")` rolls a `cloud_leopard` or `gapebill` encounter, fetch its combat stats via:
```gdscript
const XaFauna := preload("res://xanadu/xa_fauna.gd")
var spec: Dictionary = XaFauna.combat_spec(enc_rec["kind"]) # "cloud_leopard" or "gapebill"
```
and build its visual 3D combat rig via `XaFauna.new().build_species_rig(enc_rec["kind"])` (100% LFS-independent 1K-PBR articulated `Node3D`).

---

## 4. Verification Commands

```powershell
$env:KRATOR_VRAM = "s3tc"
& "C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path godot -s res://tests/xanadu_fauna_test.gd
& "C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path godot -s res://tests/xanadu_danger_test.gd
```
