# The Gārdans-Brāit Trio-Megalith Shrine (*Sēh-Sang-e Charkh*)

**Scene:** `godot/gardans_brait_shrine.tscn`  
**Host Script:** `godot/gardans_brait_shrine.gd`  
**Blueprint:** `docs/xanadu-landmark-plans/plan_gardans_brait_megalith_shrine.md`  
**Role-Flag Spec:** `docs/xanadu-landmark-plans/spec_core_quest_role_flags.md` · `core/quest/roles/gardans-brait-megalith.json`

A multi-level, fully walkable Xanadu lakeside sanctuary perched on the western Gārdans-Brāit bluff (`10 km` west of Erehwon across Lake Erehwon), built to the Fulcrum Sanctum / Black Monastery / Thalaba Dalab architectural, simulation, and section-cut bar.

---

## 1. Architecture & Spatial Layout (`8` Zones · `31` Rooms · `42` Links)

| # | Zone ID | Script | Elevation | Signature Architecture & Purpose |
|---|---|---|---|---|
| I | `orchard_gate_rills` | `gb_z_orchard_gate_rills.gd` | `y = 0.0 m` | Terraced apricot & citrus forecourt, open-slat walnut pergolas, axial rill, 15-riser Pilgrims' Stair, **Spring-Head Bronze Rill Water-Weir Gatehouse** (3 branching sluices), Lake Erehwon bluff & Erehwon skyline |
| II | `kora_cloister` | `gb_z_kora_cloister.gd` | `y = +2.4 m` | 360° covered octagonal Kora ambulatory, 64 spinning hammered-copper prayer-wheel banks, Honey-Milk Sacramental Alms Niche, Gilded Great Kora Wheel Alcove |
| III | `triplet_sanctum` | `gb_z_triplet_sanctum.gd` | `y = +2.8 m` | Open-sky hypaethral court housing **3 Ancient Standing Megaliths** (`KMegalith`), central Black-Basalt Water-Mirror Dish, `17.5 m` suspended brass Meridian Sky-Ring with radial collector brackets, 12 Saffron Choir Braziers |
| IV | `ephemeris_gallery` | `gb_z_ephemeris_gallery.gd` | `y = +6.8 m` | Upper Meridian Watch-Deck, live Station-tracking Brass Armillary Astrolabe, East Ephemeris Chart & Transit Room crowned by a **hollow double-sided ribbed starry-cobalt Observatory Dome** on Persian squinches, brass spyglass aimed at Erehwon |
| V | `singers_amphitheater` | `gb_z_singers_amphitheater.gd` | `y = +2.4 m` | West acoustic choir hall with walnut-and-indigo coffers, brass candle chandelier, two-tier seated singing dais, **Parabolic Acoustic Focus Baffle**, and Singers' Vestry with Song-Scroll Locker |
| VI | `grammarians_house` | `gb_z_grammarians_house.gd` | `y = +2.4 m` | Temple Grammarians' Study & 400-Year Ephemeris Lectern on central dais, Kiln-Brick Honey-Milk Dairy (bronze crane-suspended copper cauldron over live fire, honeycomb & cheese racks), and Lakeside Visiting Monks' & Oidong Archivist's Guest Cells |
| VII | `villa_pavilion_annex` | `gb_z_villa_pavilion_annex.gd` | `y = +1.2 m` | Merchant Summer-Villa Tea Pavilion (veined marble floor, curbed indoor rill linked to the Weir, gilded Samovar & sealed dispatch) + Secret Heir-Emissary Parley Room with recessed `0.65 m` Lake-Launch Iron Postern |
| VIII | `resonator_crypt` | `gb_z_resonator_crypt.gd` | `y = -3.6 m` | Sub-Megalith Inductive Root Vault separated by a solid `1.40 m` bedrock slab: **3 copper-ceramic Inductive Roots** dead-plumb (`0.0000 m`) beneath the 3 Megaliths, glowing floor conduit triangle, Oidong Brass Galvanometer, and resonance-locked Historian's Field Chest |

---

## 2. Live Station Orbital Ephemeris (`sky.state["station"]`)

All three Megaliths, crown plasma arcs, Sanctum spotlights, Meridian Sky-Ring pointer, Water-Mirror Dish reflection, Upper Astrolabe sighting alidade, Crypt Inductive Root rings, and Oidong Galvanometer needle track `sky.state["station"]` live (`2.4689 h` orbital pass period):

- **Quiescent / Dormant (`station_alt < 14°`):** Mute carved basalt, faint residual hum (`pass_k = 0.00`).
- **Sunlit Station Overhead Pass (`up == 1, lit >= 0.25`):** Blazing electric cyan-turquoise fretwork, crown harmonic arcs bridging all three monoliths, clockwise 28-citizen Kora procession interrupt.
- **Umbra Shadow Pass (`up == 1, lit < 0.25`):** Urgent pulsing saffron-amber luminescence under the starfield & ringed giant planet, roaring Choir Braziers, 29-citizen Sanctuary vigil choir interrupt.

**CLI / Batch Overrides:** `--station-pass=dark|overhead|shadow`, `--hour=<float>`, `--day=<0..6>`, `--weir-mode=<0|1|2>`.

---

## 3. All 18 Physical-Verb Gadgets & 3 Cross-Zone Linkages

1. **Cross-Zone Link #1 (Astrolabe → Sanctum & Crypt):** Turning the Meridian Watch-Deck Brass Astrolabe aligns the sky-ring azimuth pointer, plays a live harmonic chord, and pulses the inductive root coils below.
2. **Cross-Zone Link #2 (Spring-Head Water-Weir → Villa Rill & Sanctum Water-Mirror Dish + In-World Event Flag):** Shifting the bronze sluice gate physically switches all 3 Weir outlet troughs (East Villa / West Poor Terraces / South Mirror Conduit), shifts the marble rill height inside `villa_pavilion_annex`, raises/lowers the Sanctum Water-Mirror Dish water level, and grants `event.gardans_water_arbitrator` in `KQuestFlags`!
3. **Cross-Zone Link #3 (Singers' Parabolic Baffle → Resonator Crypt Chest):** Tuning the hammered-bronze acoustic baffle in `singers_amphitheater` sends a resonant harmonic through the West Cloister wall, unlocking the Oidong Historian's resonance-sealed Field Chest in `resonator_crypt`.

Additional physical-verb gadgets (`18` total across `29` reachable prompts): Orchard Apricot Harvest Baskets, 64 Spinning Copper Prayer Wheels, Great Kora Wheel, Honey-Milk Sacramental Pitcher, Three Individual Ancient Megaliths (North/SW/SE), Water-Mirror Dish Gaze, 12 Saffron Choir Braziers, Meridian Alidade, Lakeside Refractor Spyglass, Singers' Song-Scroll Locker, 400-Year Ephemeris Ledger, Dairy Cauldron & Larder Chest, Oidong Archivist's Field Desk, Villa Tea Samovar & Sealed Dispatch, Lake-Launch Iron Postern, Crypt Brass Galvanometer, Inductive Floor Conduit, and Historian's Field Chest.

---

## 4. Simulation Stack & Opt-In Role Flags (`KQuestFlags`)

- **Population:** `60` uniquely named citizens (`KSimNames`), verified `60/60` MPFB2 post-override outfits & pose clips via `KratorSimCrowd` (`external_sim_driven = true`), with sculpted procedural fallback rigs (`gb_folk.gd`) when gitignored `godot/data/characters/pieces/` is absent.
- **Navigation & Economy:** `KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups across 7.5 simulated days, `0` route failures) + conserved `KMoney` books + `KInventory` (`[I]`) + `[E]`/`[Alt]`/`[Ctrl]` interaction & highlight system.
- **7-Day Weekly Choreography:** Mande Weir Confrontation (`8` citizens), Vensde Oidong Crypt Audit, Tarsde Grammarians' Seated Study (`4/4`), Firaide Singers' Vigil (`6/6`), Saarde Secret Villa Parley (`4/4`), plus live Station overhead & shadow pass interrupts.
- **Opt-In Role Flags:** Loads `core/quest/roles/gardans-brait-megalith.json` via `KQuestFlags` and parses `--quest-flag=...` via `apply_cli_args(OS.get_cmdline_user_args())`. Defaults to generic stranger dialogue/activities when `flags = {}`, unlocking `gardans.station_ephemeris_gloss`, `gardans.villa_coded_letter`, and `gardans.water_weir_reaction` only when their registered flags are active.

---

## 5. Ideal Meshy Hero-Prop Slots (When `MESHY_API_KEY` Is Available)

Because `MESHY_API_KEY` is unset in cloud CI/VM environments, all hero assets are currently crafted with procedural lathed/kit geometry and verified Krator PBR materials. Ideal drop-in sculpted GLB upgrades for future polish passes:

1. **Station-Tracking Brass Armillary Astrolabe** (`ephemeris_gallery`, `(0.0, 6.8, 16.2)`): Filigree engraved zodiac rings, astrolabe tympanum plates, and scrolled animal-foot cradle struts.
2. **Gilded Xanadu Tea Samovar & Teaset** (`villa_pavilion_annex`, `(33.0, 1.2, 22.7)`): Chased repoussé Samovar urn, curved spout, tray, and celadon porcelain cups.
3. **Burnished Copper Honey-Milk Cauldron & Forged Crane** (`grammarians_house`, `(18.0, 2.4, -32.55)`): Hammered dimpled copper kettle with riveted bronze ears and articulated wrought-iron pothook chain.
4. **Oidong Brass Galvanometer & Recording Desk** (`resonator_crypt`, `(-6.5, -3.6, 6.0)`): Glass-domed brass coil galvanometer with engraved scale dial and insulated copper binding posts.
5. **Hammered-Bronze Parabolic Acoustic Baffle & Tuning Forks** (`singers_amphitheater`, `(-36.2, 2.4, -4.5)`): Chased lotus-petalled parabolic resonator dish mounted in carved timber-and-bronze gimbals.
6. **Blossoming Apricot & Citrus Orchard Trees** (`orchard_gate_rills` & `villa_pavilion_annex`): Sculpted gnarled trunks, organic boughs, pink blossom clusters, and golden-orange fruit clusters.

---

## 6. Verification & Launch Commands

```bash
# 1. Plan & craft structural audit (24/24 PASS)
python3 godot/gardans_brait/tools/audit_plan.py

# 2. Spatial graph & room-link audit (0 faults)
godot --headless --path godot --script res://tests/gardans_brait_plan_test.gd

# 3. 7.5-day simulation, MPFB2 outfits/clips, KMover, KMoney & KQuestFlags test (19/19 PASS)
godot --headless --path godot --script res://tests/gardans_brait_sim_test.gd

# 4. Physics flood, LookAudit, live Station ephemeris & 18 gadgets / 3 links test (11/11 PASS)
godot --headless --path godot --script res://tests/gardans_brait_walk_test.gd -- --no-gi

# 5. Coplanar triangle audit (332,189 tris, 0 pairs across all 8 zones)
godot --headless --path godot --script res://gardans_brait/tools/dump_tris.gd -- --out=/tmp/gb_tris --no-gi
python3 godot/sanctum/tools/coplanar.py /tmp/gb_tris --min=0.50

# 6. Interactive launch (optionally with Station pass or quest flags)
godot --path godot res://gardans_brait_shrine.tscn -- --station-pass=shadow
godot --path godot res://gardans_brait_shrine.tscn -- --quest-flag=role.scholar
```
