# The Dalab Trade Mission & Bio-Hub in Thalaba (`godot/thalaba_dalab/`)

Standalone playable Godot 4.7.2 landmark ("The Green Bench & House of the Radiating Eye") sized **1:1** to Thalaba's East Bench (`X: 358..469`, `Z: 44..148`, local origin at Thalaba `(412.0, +9.0, 96.0)`, `1,507 m` Cfb alpine climate, `0.96 bar`, `SITE_PX = (835.0, 1445.0)`).

## 1. Architecture & Spatial Layout (`8` Zones, `30` Rooms, `33` Links, `5` Vertical Levels)

| Zone | Script | Floor `y` | Key Rooms & Story Beats |
|---|---|---:|---|
| **I. Bench Court** | `td_z_bench_court.gd` | `0.0 m` | Tiwanaku Toll Trilithon (`4.8 m H × 3.4 m W`), Sulfur & Barley Weigh-Beam, Pack-Lizard Hitching Rail, South-Facing Sun-Basking Courtyard, Radiating Eye Medallion, Dagod's Token Exchange Post, Gentle Giant Ramp (`+0.0 → +0.6 m`) |
| **II. Healers' Hall & Counting-House** | `td_z_healers_trade.gd` | `0.0 m` | Public Healers' Hall (`2.45 m` human-only doors), Highland Herb & Root Store, Great Caravan Counting-House & Sultan's `10%/20%` Tithe Scales |
| **III. Reformation Clinic** | `td_z_reformation_clinic.gd` | `+0.4 m` / `+7.5 m` | Compressed Basalt Dromos (`2.6 m` H) → `5.19×` release into `13.5 m` Glazed Celadon Grafting Rotunda (live `KMods` Vat-Couch Rig), Amber Recovery Ward, Glassed Reagent Drum Bay, `+7.5 m` Ceremonial Observation Gallery |
| **IV. Biogel Vat Hall** | `td_z_biogel_vat.gd` | `0.0 m` / `+4.2 m` | Giant-order (`4.8 m × 3.2 m`) Vat Floor with 8 ribbed stoneware fermentation tuns, Salphar Sulfur-Slurry Furnace, Sulfur-Dosing Valve Manifold, Cold-Chain Packing Room (`09` batch plaques), Overhead Stirring Catwalk (`+4.2 m`) |
| **V. Gene-Garden** | `td_z_gene_garden.gd` | `0.0 m` | Translucent oiled-hide skylight conservatory, Living Pleached Root-Arch Bridge over steaming mineral rill, 4 heated caldera nursery beds (`hearthseed` saplings), Copper Thermal Flue Damper, Drying Shed, Botanist's Bench |
| **VI. Giant Guardhouse & Dispensary** | `td_z_giant_hall.gd` | `+0.6 m` | Monumental Giant Longhouse (`4.8 m` portal), Carved 4-Armed Dalab Monolith, Giant Armory & Spear Racks, Human-Only Hormone Dispensary (`09` cubbies + iron-barred pass-through hatch + summoning bell) |
| **VII. Seed Vault & Relic Shrine** | `td_z_seed_vault.gd` | `-3.6 m` | Thracian Turf-Mound Dromos Stair (`24` risers), Highland Seed Amphora Vault (`Sprouting Jar #217` + bronze-caged Pre-Cataclysm Cryo-Dewars), Smooth White-Enamel Pre-Cataclysm God-Terminal Relay Shrine (the **sole** fixed-width English stele in the Mission: `PLEASE ANSWER CAREFULLY / MAKE NO MISTAKES`) |
| **VIII. Backstage & Specimen Wing** | `td_z_specimen_wing.gd` | `-3.6 m` | Under-Bed Charcoal Flue Tunnel, Reagent Maintenance Stair, Unmentioned Conditioning & Skinchanger Hall (`Confiscated Travelers' Boot Rack #11` + Skinchanger's Disguise Mirror), Servants' Herb-Tea Closet |

### Dual-Scale Architectural Caste Enforcement
- **Giant-Order Spine (`>= 4.8 m H × 3.2 m W`):** `trilithon_gate`, `sun_courtyard`, `east_causeway`, `vat_floor`, `giant_longhouse`, `giant_armory` — traversed freely by `3.8 m` Dalab Giants (`3.6 m` collision capsule).
- **Human-Only Sancta (`2.25..2.50 m H`):** `healers_trade`, `reformation_clinic`, `gene_garden`, `hormone_dispensary`, `seed_vault`, `specimen_wing` — physically exclude Giant capsules while permitting `1.8 m` human traversal (verified automatically by `thalaba_dalab_walk_test.gd`).

## 2. Live Simulation, Real MakeHuman MPFB2 Crowd & `KMods`

- **Population (`60` Citizens via `td_sim_layer.gd` + `td_sim_plan.gd`):**
  - `6` towering `3.8 m` Dalab Giants (`4` two-armed + `2` four-armed via `mpfb_giant`), `34` Dalab Mission staff & Flesh-Shapers (`dalabite`), `20` Thalaba locals, drovers, and patients (`xanadu_highland`).
  - Named uniquely via `KSimNames` (`60/60` unique names).
- **Real Character Models (`KratorSimCrowd` + `td_sim_bodies.gd`):**
  - When gitignored `godot/data/characters/pieces/` is present, `thalaba_dalab_hub.gd` automatically spawns full animated MakeHuman MPFB2 skeletal figures via `KratorSimCrowd` (`external_sim_driven = true`), with `60/60` verified post-override outfits & animation clips in `thalaba_dalab_sim_test.gd`.
  - When `pieces/` is absent (e.g., headless CI or cloud VMs), `td_folk.gd` renders sculpted fallback Dalabite/Giant figures with hinged seated drapes.
- **Movement & Economy:**
  - Every NPC routes over `KTownWalk` via `KMover` at `KGamePace` speeds (`0` catchups across 7.5 simulated days; `0` route failures).
  - Conserved `KMoney` books (`mission_treasury`, `token_exchange`, `clinic_fees`, `player_purse`), live sulfur-to-biogel fermentation batches, and a full 7-day Xanadui calendar (`Mande`–`Sande`, shortcuts `F1`–`F7` in standalone preview) featuring Tyusde sun-basking, Vensde Giant hormone ration at the barred hatch, Tarsde tithe tally, Firaide expedition muster, Saarde Relic Shrine communion, and Sande covert Skinchanger activity.
- **Interactive Controls & 3 Cross-Zone Linkages:**
  - Standard `[E]` use / `[Alt]` highlight all / `[Ctrl]` highlight loot / `[I]` `KInventory` bag / `[Esc]` close (`td_touch.gd`, `td_words.gd`, `td_wares.gd`, `things.json`).
  - **Live Flesh-Shaper Clinic (`KMods`):** All 14 canonical bio-modifications installable at the Vat-Couch Rig using `KMoney` qud or Dagod's Eye-Tokens.
  - **Link #1:** Turning the Sulfur-Dosing Valve (`biogel_vat`) surges steam into the Gene-Garden beds (`gene_garden`) and agitates the Clinic Reagent Drum (`reformation_clinic`).
  - **Link #2:** Ringing the Dispensary Bell (`giant_hall`) summons a live Dalab Giant right up to the barred `#09` hatch.
  - **Link #3:** Querying the Pre-Cataclysm God-Terminal (`seed_vault`) spins its magnetic tape reels and unlatches the backstage vault hatch into the hidden Specimen Wing (`specimen_wing`).

## 3. Running & Automated Verification

```bash
# Interactive run (default Mande 11:24)
godot --path godot res://thalaba_dalab_hub.tscn

# Preview specific day/hour or skip VoxelGI bake
godot --path godot res://thalaba_dalab_hub.tscn -- --no-gi --day=3 --hour=8.2

# Automated verification suite (all headless)
python3 godot/thalaba_dalab/tools/audit_plan.py                                        # 24/24 arithmetic gates
godot --headless --path godot --script res://tests/thalaba_dalab_plan_test.gd          # 0 plan faults
godot --headless --path godot --script res://tests/thalaba_dalab_sim_test.gd           # 18/18 sim, MPFB2, KMover & KMoney checks
godot --headless --path godot --script res://tests/thalaba_dalab_walk_test.gd -- --no-gi  # 12/12 flood, Giant exclusion & LookAudit
godot --headless --path godot --script res://thalaba_dalab/tools/dump_tris.gd -- --out=/tmp/td_tris
python3 godot/sanctum/tools/coplanar.py /tmp/td_tris --min=0.50                        # 0 coplanar pairs across all 8 zones
```

## 4. Open-World Drop-In Anchor (`godot/xanadu/xa_thalaba_mount.gd`)

- **Local Origin:** Thalaba `(412.0, +9.0, 96.0)` (East Bench footprint `100 m × 82 m` inside `111 m × 104 m` bench clearance).
- **Subterranean Drainage:** Vault floors at local `y = -3.6 m` map to Thalaba `rel_y = +5.4 m` (above well-drained highland bedrock).
- **No Core Edits:** Built cleanly on top of `xa_scene_base.gd`, `sanctum/` shared kit/lighting/touch helpers, and `krator/` (`KMover`, `KTownWalk`, `KratorSimCrowd`, `KMoney`, `KInventory`, `KMods`, `KSimNames`) with zero edits to `godot/sanctum/`, `godot/krator/`, or `godot/xanadu/`.
