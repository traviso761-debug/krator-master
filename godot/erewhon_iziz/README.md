# Custom Iziz Embassy & Trade Mission in Erewhon

**"The Copper-Domed House of the Sun and Orb, Rare-Earth Strongroom & Mech-Parts Fondaco"**

- **Main Scene:** `godot/erewhon_iziz_embassy.tscn` (`godot/erewhon_iziz_embassy.gd`)
- **Blueprint:** `docs/xanadu-landmark-plans/plan_erewhon_iziz_embassy.md`
- **Role-Gate Contract (read-only):** `core/quest/roles/erewhon-iziz-embassy.json`
- **Site Fit:** Erewhon District D7 East (`X in [-44, +44]`, `Z in [-38, +38]` = `88.0 m × 76.0 m`, directly east of the Dasri Spice-Khan; Lake Erewhon datum `-520.0 m`, `1.71 atm`, `26.9 °C`, `SITE_PX = (841.0, 1507.9)`).

---

## 1. Architecture, Palette & Canon Guarantees

- **Canonical Palette (zero pure `#ffffff`):** Warm desert-sandstone render (`#e9cb8c` / `#f1ece0`), vivid Iziz Orange (`#e07a2a` / `#c4641e`) quoins, banners, and awnings, ribbed verdigris copper dome (`#4e8d7e`), dark oiled hardwood jettied galleries (`#4a2e1c`), teal niche bands (`#2f8f8a`), gilt Sun-and-Orb finials (`#d2a84a`), and warm electric filament sconces (`#ffcf8a`) fed from Erewhon's municipal `xa_generator` across Fondaco Avenue.
- **Twins Choke-Gauge & Zero Siege Mechs:** Both Mech Bay shipping arches carry the exact **`3.50 m W × 3.20 m H`** Twins Pass choke-gauge frame painted in Iziz orange. The workshop services the compact hound-sized **`iz_catulus` survey drone** (`0.60 × 1.10 m`) on a hydraulic service cradle alongside the cream-and-orange **`iz_six_wheeler` Courier** convoy truck — strictly **zero `13 m` siege mechs**.
- **Zero English in 3D:** Every exterior/interior lintel, frieze, and drafting board uses 27 straight-cut geometric Izani capitals, Sun-and-Orb medallions, or Tocharian border steles (`Label3D` / `TextMesh` count = `0`).
- **Lamp Budget:** **25** scene `OmniLight3D` fixtures (`<= 26 / 32` budget), with shadow-casting containment in the Badgir Tower (`iz_z_badgir_tower.gd`) and zero slab/ceiling light bleed.

---

## 2. Eight Zones / 32 Rooms (`-3.6 m` to `+22.0 m`)

| # | Zone ID | Elevation | Highlights |
|---|---|---|---|
| 1 | `iz_forecourt` | `0.0 m` | South Fondaco Gate, Dasri Spice-Khan west flank, `Diplomacy_TierB_FondacoLimitStele`, `IzizDasriEmbassyMast`, Watch check-post, `iz_six_wheeler` Courier bay & Two Horns `4%` split-tally board |
| 2 | `iz_mech_bay` | `0.0 m` | Twins `3.50 × 3.20 m` orange choke-gauge arches, overhead traveling hoist crane, `iz_catulus` survey drone on hydraulic cradle, slotted steel actuator racks, Forgemaster caliper bench, munitions & refined-oil store |
| 3 | `iz_audience` | `+0.6 m` | Elevated veined-marble podium over Pouch Vault, `11.2 m` octagonal ribbed verdigris-copper dome with electric great chandelier, Emperor Vinzenda IX bust lararium with Hook-recapture victory laurel, Sun-Ray lectern, West Diplomatic Banquet *klinae* aisle, East 4-pane glass Clockwork Vitrine Gallery |
| 4 | `iz_bourse` | `0.0 m` | Rival **House Getmastarz** (crimson) vs. **House Goldanda** (emerald) trade counters, `20 quds = 1 Izani Talent` bullion exchange scale, `MC-02` hired-musketeer contract archive desk |
| 5 | `iz_solar_chapel` | `0.0 m` | Whitewashed Solar *flamen* sanctuary cupola on stone corner squinches, Watch barracks & copper-sallet rack, municipal `xa_generator` electric transformer closet with overhead busbars & master knife-switch breaker |
| 6 | `iz_chancery` | `+4.4 m` | Dark oiled-hardwood jettied lake-view gallery (Dalab attaché tea bench), Legate's Crater-Map Salon with Hook–Voth pins & brass armillary, Art Deco fan-screen secret latch -> **Watch Intelligence "Quiet-Copy" Cipher Attic** (emerald lamp, disassembled Iron Republic spyglass, Rare Devisers sonic rubbing & cracked crescent-nick pouch seal) |
| 7 | `iz_badgir_tower` | `+4.4 / +11.0 / +22.0 m` | 7-flight switchback masonry tower, `+11.0 m` **Repaired Ancient-Radio Relay Console** & four-sided *badgir* damper wheel, upper 3-bay louvered wind-catcher plenum, `+22.0 m` **Roof Optical Heliograph Deck** overlooking Lake Erewhon & Devisers Quarter |
| 8 | `iz_pouch_vault` | `-3.6 m` | Iron-barred subterranean vault directly beneath the Audience Dome podium: Rare-Earth Spectral Assay Bench & **`0.5 t` Customs-Immune Diplomatic Pouch Weigh-Cage** (`498.0 / 500.0 kg` tampered crescent-nick black crate) |

---

## 3. Interactive Gadgets (`19` `[E]` Uses + `4` Loot Chests + `3` Cross-Zone Links)

Controls: `[E]` interact, `[Alt]` highlight all interactive things, `[Ctrl]` highlight loot containers, `[I]` open inventory (`KInventory`), `[Esc]` close modals. Spatial highlight AABBs live in `godot/erewhon_iziz/things.json`.

- **Cross-Zone Mechanical Links:**
  1. **Municipal Electric Master Breaker** (`municipal_transformer` in `iz_solar_chapel` / `dome_chandelier_switch` in `iz_audience`) toggles compound-wide municipal `xa_generator` filament illumination vs. backup oil-amber lighting across all 8 zones.
  2. **Catulus Optical Sweep** (`catulus_survey_drone` in `iz_mech_bay`) pulses the tactical survey beacon on the Legate's Crater-Map Table in `iz_chancery` (`+4.4 m`).
  3. **Ancient-Radio Relay Lock** (`ancient_radio_console` at `+11.0 m` in `iz_badgir_tower`) triggers a fresh illuminated cipher strip inside the Watch Intelligence "Quiet-Copy" Attic (`iz_chancery`).
- **23 Registered Prompts (`things.json`):** `fondaco_limit_stele`, `courier_six_wheeler`, `catulus_survey_drone`, `actuator_caliper_bench`, `chest_mech_spares`, `vinzenda_bust_lararium`, `sun_ray_lectern`, `dome_chandelier_switch`, `factors_exchange_scale`, `musketeer_contract_desk`, `chest_bourse_strongbox`, `solar_chapel_altar`, `municipal_transformer`, `crater_map_table`, `legate_armillary_shelves`, `quiet_copy_fan_latch`, `chest_chancery_cipher`, `ancient_radio_console`, `badgir_louver_wheel`, `roof_heliograph_sight`, `spectral_assay_bench`, `pouch_weigh_cage`, `chest_vault_samples`.

---

## 4. Embodied Simulation, Schedule & Opt-In Role Flags

- **66 Named NPCs (`iz_sim_layer.gd`, `iz_sim_bodies.gd`, `iz_sim_plan.gd`):** 52 authentic Izani-named mission staff (`KSimNames`), Erewhon/Xanadu traders & porters, plus **2 green-skinned (`#9cae78..#4c6436`) Dalab reciprocal attachés**. Verified for `66/66` MPFB2 post-override outfits and pose clips via `KratorSimCrowd`, with procedural sculpted fallback (`iz_folk.gd`) when external `pieces/` assets are unmounted.
- **7-Day Schedule & Economy:** Full `KMover`/`KTownWalk` routing (`0` catchups over 7.5 simulated days) and `KMoney` books (`0` residual, exact `20 quds = 1 Izani Talent` exchange), including **Vensḍē** Dalab Attaché Tea in the Jettied Gallery, **Tarsḍē** Diplomatic Pouch Sealing Day in the `-3.6 m` Weigh-Cage, and **Sa'arḍē** Evening Electric Banquet on the four *klinae*.
- **Opt-In Role Gates (`KQuestFlags` site `"erewhon-iziz-embassy"`):** Reads `core/quest/roles/erewhon-iziz-embassy.json` without editing `core/quest/`. Default `flags = {}` strictly gates the Legate Salon (`iziz_embassy.legate_salon_audience`), Pouch Vault (`iziz_embassy.strongbow_caravan_pouch`), and Watch "Quiet-Copy" salvage parley (`iziz_embassy.deviser_salvage_parley`) to generic diplomatic courtesy; both negative and positive gate states are asserted in `erewhon_iziz_sim_test.gd`.

---

## 5. Verification & Rendering Commands

All 5 automated verification gates pass on final code:

```bash
# 1. Blueprint, palette, Twins gauge, zero-siege-mech & lamp-budget audit (26/26 PASS)
python3 godot/erewhon_iziz/tools/audit_plan.py

# 2. Plan topology & room non-overlap test (0 faults)
/tmp/godot --headless --path godot --script res://tests/erewhon_iziz_plan_test.gd

# 3. 66-NPC MPFB2, green-skin Dalab, KQuestFlags neg+pos, KMover & KMoney test (17/17 PASS)
/tmp/godot --headless --path godot --script res://tests/erewhon_iziz_sim_test.gd

# 4. Full -3.6 m..+22.0 m flood walk, prompt reach, LookAudit & 19-gadget test (10/10 PASS)
/tmp/godot --headless --path godot --script res://tests/erewhon_iziz_walk_test.gd -- --no-gi

# 5. Coplanar triangle check across all 8 zones (0 pairs)
/tmp/godot --headless --path godot --script res://erewhon_iziz/tools/dump_tris.gd -- --out=/tmp/iz_tris --no-gi
python3 godot/sanctum/tools/coplanar.py --min=0.50 /tmp/iz_tris
```

Serialized 20-shot Vulkan screenshot render (always pass an **absolute** path to `--shot-batch=`):

```bash
flock /tmp/krator-godot-render.lock env VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json \
  xvfb-run -a /tmp/godot --rendering-driver vulkan --resolution 960x540 --path godot \
  res://erewhon_iziz_embassy.tscn -- --no-gi \
  --shot-batch=/home/antigravity/traviso761-debug/krator-master/godot/erewhon_iziz/tools/shots.json
```

---

## 6. Meshy Hero Prop Replacement Slots

Because `MESHY_API_KEY` was unset during authoring, all hero props are cleanly modularized in `godot/erewhon_iziz/iz_parts.gd` and can be swapped 1:1 with high-poly `.glb` meshes while preserving colliders, rigs, and `things.json` AABBs:

| Slot | Procedural Builder (`iz_parts.gd`) | Zone & World Anchor | Notes |
|---|---|---|---|
| **Emperor Vinzenda IX Bust** | `iz_z_audience.gd` lararium plinth | `iz_audience` `(-5.8, 1.85, -15.4)` | Marble imperial bust wearing fresh green Hook-recapture victory laurel |
| **`iz_catulus` Survey Drone** | `add_catulus_drone_cradle()` | `iz_mech_bay` `(32.0, 0.0, 26.5)` | Articulated hound-sized (`0.6×1.1 m`) quadruped optics drone; keep `head` & `lens_mat` rig hooks |
| **`iz_six_wheeler` Courier Truck** | `add_courier_six_wheeler()` | `iz_forecourt` `(-10.8, 0.0, 19.2)` | Cream-and-Iziz-orange 6×6 armoured courier truck (`2.80×3.25 m` clearing `4.8×4.4 m` gate) |
| **Brass Armillary Sphere** | `add_armillary_sphere()` | `iz_chancery` `(5.6, 4.4, -20.8)` & `iz_audience` vitrine | Multi-ring ecliptic brass armillary on mahogany plinth |
| **Repaired Ancient-Radio Console** | `add_ancient_radio_console()` | `iz_badgir_tower` `(35.8, 11.0, -33.6)` | Vacuum-tube brass/bakelite relay transceiver; keep `crt_mat` emission hook |
| **Roof Optical Heliograph** | `add_heliograph_rig()` | `iz_badgir_tower` `(31.2, 22.0, -30.0)` | Gimbaled brass mirror & shutter sight on tripod; keep `mirror_mat` flash hook |
| **0.5 t Pouch Weigh-Cage & Black Crate** | `iz_z_pouch_vault.gd` weigh-cage | `iz_pouch_vault` `(-1.6, -3.6, -1.8)` | Hanging iron weigh-cage holding tampered `498 kg` crescent-nick sealed crate |

---

## 7. Honest VM Environment Disclosures

- Visual verification screenshots were rendered via Mesa CPU Vulkan `llvmpipe` with `--no-gi` (`960×540`), disabling hardware SDFGI/VoxelGI bounce light and SSR.
- External MPFB2 body/garment assets (`godot/data/characters/pieces/`) are absent in this VM, so screenshots display the procedural sculpted fallback (`iz_folk.gd`); full 66/66 MPFB2 outfit/clip/Dalab-tint resolution is verified headlessly in `godot/tests/erewhon_iziz_sim_test.gd`.
- `MESHY_API_KEY` is unset in this VM; all hero props use procedural `iz_parts.gd` meshes ready for 1:1 `.glb` substitution above.
