# The Sinyuas-Rilz Moving Reed Shrine (*Charkh-e Sinyuas*, "The Drifting Wheel of the Rills")

**Scene:** `godot/sinyuas_reed_shrine.tscn`  
**Host Script:** `godot/sinyuas_reed_shrine.gd`  
**Blueprint:** `docs/xanadu-landmark-plans/plan_sinyuas_rilz_reed_shrine.md`  
**Role-Flag Spec:** `core/quest/roles/sinyuas-rilz-reed-shrine.json`

A buoyant, physically moving bundled-reed floating cathedral moored within the shallow turquoise marsh bay of Sinyuas-Rilz (`43 km` west of Erehwon across Lake Erehwon, datum `-520.0 m`, `1.707 atm`), built to the Fulcrum Sanctum / Black Monastery / Gārdans-Brāit AAA architectural, simulation, and section-cut standard.

---

## 1. Architecture & Spatial Layout (`8` Zones · `32` Rooms · `44` Links · `4` Cardinal Berths)

| # | Zone ID | Script | Elevation | Signature Architecture & Purpose |
|---|---|---|---|---|
| I | `knoll_ghat` | `sr_z_knoll_ghat.gd` | `y = +4.5 m / +0.9 m` | Weavers' Knoll Panoramic Overlook, 24-riser Stepped Ghat Stair, **Berth A Town Ghat Pier** (1-ring indigo buoy, Reed-Ring Bell, Channel Bell Tower, articulated Berth A Mooring Gate), Boatman's Punt Ferry Dock (`jj_kulam_lotus_punt`), dynamic hull-cutout turquoise Lake Erehwon water shader, shoreline totora reed-beds & marsh willows |
| II | `mat_weaving_sheds` | `sr_z_mat_weaving_sheds.gd` | `y = +0.9 m / +1.1 m / +2.7 m` | West Timber Stilt Boardwalk & shade pergola, Great Reed-Mat Vertical Loom Hall (4 checkerboard ochre-and-indigo looms), Reed Dye & Molten Beeswax Lantern-Dipping Workshop (indigo/ochre/wax vats + glowing drying lanterns), and Split-Level Reed-Curing & Bale Loft (`+2.7 m`) |
| III | `blue_lotus_ponds` | `sr_z_blue_lotus_ponds.gd` | `y = +0.9 m` | **Berth B Blue-Lotus Pier** (2-ring buoy, Bell, Mooring Gate), Four Walled Blue-Lotus Basins (crystalline turquoise water, emerald pads, cobalt lotus, golden koi), Pleasure-Dome Steward's Crimson-Lacquered Pavilion & Triple-Gold Balance Scales, and Azure Dream Fishermonks' Tea Hut with **Cross-Zone Link #3 Sliding Woven-Reed Channel Blind** |
| IV | `rill_mouth_berths` | `sr_z_rill_mouth_berths.gd` | `y = +0.9 m` | South-East Marsh Footbridge, East Reed Boardwalk, **Berth C Rill-Mouth Current-Race Pier** (3-ring buoy, Bell, Mooring Gate), **Cross-Zone Link #2 Qorī Rill-Mouth Timber Weir Sluice Gate & Foaming Surge Canal**, North-East Mist Dike, and **Berth D Outer Mist-Reed Lantern Ring** (4-ring buoy, hooded mist-lantern poles, 16 Floating Candle-Lotus Vigil Rafts) |
| V | `shrine_mudhif_nave` | `sr_z_shrine_mudhif_nave.gd` | `y = +1.5 m` (**Moving Vessel**) | Multi-layer totora-reed flotation flanks & upturned bow prow horns (zero cut stone on the raft!), Hinged Cedar Bow Gangplank (`±0.00 cm` alignment at Berths A/B/C/D), braided compression porch releasing into **9 giant parabolic bent-reed *mudhif* cathedral arches** (`9.2 m` apex) with dual open skylight oculi, central sunken **Lake-Water Reflection Well** (`2.8 x 2.8 m`), flanking Honey & Milk Altars, Woven Inner Sanctum (role-gated brocade curtains) & **Damsel of the Rills** niche, Keeper's Floating Tea-Hearth & Guest Sleepers, East Offering Gallery |
| VI | `shrine_rudder_deck` | `sr_z_shrine_rudder_deck.gd` | `y = +1.5 m / +4.3 m` (**Moving Vessel**) | Pole-Wardens' Stern Steering Capstan, gilt-capped **Helm-Pin** (role-gated!), overhead bronze Departure Bell, twin sweeping cedar rudder oars, **Twin Submerged Rotating Wave-Wheel Prayer Drums** with Continuous Song / Silent Drift dog-clutch, 18-riser Choir Stair up to the `+4.3 m` **15-Pipe Reed Wind-Organ Choir Loft**, crowned by the `+12.8 m` **Wave-Wheel Lantern Spire** |
| VII | `shrine_pontoon_hold` | `sr_z_shrine_pontoon_hold.gd` | `y = -0.85 m` (**Moving Vessel**) | Watertight pitch-caulked cedar under-deck pontoon bilge (`2.10 m` headroom; dynamic lagoon water-shader hull cutout keeps bilge dry at all 4 berths & mid-lagoon transit!), central glowing Reflection-Well shaft, brass-rimmed **Underwater Moonglass Viewing Port** overlooking submerged ancient stone pier footings & koi, buoyancy reed-bundle lasher, perforated basalt anchor-stones, and hidden **Blue-Lotus Seed Ark** |
| VIII | `azure_hermit_cove` | `sr_z_azure_hermit_cove.gd` | `y = +0.9 m` | Hidden northwest refuge for visiting *Grēṭ-Āil* night-fishermonks: U-shaped Skiff Shed with moored dark-indigo fishing skiff & locker, **Sleeping-Wheel Doctrinal Debate Bench (`4/4` seated)**, **Azure Dream Lotus-Mortar & Copper Kettle Hearth**, indigo Decree banners, and West Indigo Lantern Gallery |

---

## 2. Live 4-Berth Articulated Moving Shrine Mechanism

All three vessel zones (`shrine_mudhif_nave`, `shrine_rudder_deck`, `shrine_pontoon_hold`) share a single unified `AnimatableBody3D` (`VesselBody`) and rigid transform `vessel_xf`. Across the 7-day cycle (or on player berth-shift / helm command), the `14.8 x 27.0 m` floating cathedral glides and rotates smoothly across the `52 x 52 m` lagoon (`R_DOCK = 9.50 m`):

- **Berth A (South, Town Ghat, `yaw = 0°`):** `Sunḍē` & `Manḍē` — mat-tithe hauling and fresh buoyancy-bundle re-lashing.
- **Berth B (West, Blue-Lotus Ponds, `yaw = -90°`):** `Tyusḍē` & `Vensḍē` — blue-lotus harvest & Palace Triple-Gold Scales dispute.
- **Berth C (East, Qorī Rill-Mouth Weir, `yaw = +90°`):** `Tarsḍē` & `Firaiḍē` — current-race surge driving the Wave-Wheels and Wind-Organ choir.
- **Berth D (North, Outer Mist-Reed Ring, `yaw = 180°`):** `Sa'arḍē` — dusk and nocturnal floating candle-lotus vigil (`16` glowing rafts).
- **Articulated Continuity:** At every docked berth, the hinged bow gangplank lands flush (`0.000 cm` alignment error) onto the shore pier (`y = +0.90 m`) while the active berth's `AnimatableBody3D` Mooring Gate drops open and the 3 unoccupied berths remain gated shut (`leaks = 0` at every berth!).
- **CLI / Interactive Overrides:** Keys `1–5` dock at Berths A/B/C/D or sail mid-lagoon (`TRANSIT`); CLI supports `--berth=A|B|C|D|transit`, `--day=0..6`, `--hour=<float>`, `--weir=0|1`, `--blind=0|1`, `--vigil=0|1`, `--role-flag=<id>`.

---

## 3. All 18+ Physical-Verb Gadgets & 3 Cross-Zone Linkages

1. **Cross-Zone Link #1 (Stern Helm-Pin & Bow Bollard → 4-Berth Circuit & All Mooring Gates):** Riding the Pole-Warden Berth Shift across all 4 berths A/B/C/D moves the entire 3-zone shrine across the lagoon, opens/closes the corresponding shore Mooring Gates, updates the lagoon water hull-cutout shader live, and grants `event.sinyuas_berth_witness` in `KQuestFlags`.
2. **Cross-Zone Link #2 (Qorī Rill-Mouth Timber Weir Sluice → 3× Wave-Wheels & Wind-Organ Glow):** Raising the eastern weir sluice boards floods Qorī's canal with foaming turquoise surge water, tripling the rotation speed of the shrine's twin submerged Wave-Wheels and brightening the upper Reed Wind-Organ resonator pipes.
3. **Cross-Zone Link #3 (Sliding Woven-Reed Channel Blind → Azure Hermit Cove & Sect Standing):** Sliding open the camouflaged reed screen behind the Fishermonks' Tea Hut opens the direct indigo-lit shortcut into Azure Hermit Cove and raises standing with `sinyuas_drift_sect`.

Across `27` reachable interactive prompts (`[E]` / `[Alt]` / `[Ctrl]` / `[I]`): Weavers' Knoll Overlook, Berths A/B/C/D Indigo-Ring Bells, Poling Lotus-Punt Ferry, Bow Mooring Bollard, Central Lake-Water Reflection Well (honey-milk pour), Damsel of the Rills Niche (role-gated liturgy), Keeper's Floating Tea-Hearth, Stern Steering Capstan & Helm-Pin (role-gated `requires_all`), Submerged Wave-Wheel Clutch, Reed Wind-Organ Bellows, Qorī Timber Weir Sluice, Vertical Mat-Weaving Loom, Indigo/Ochre/Beeswax Vats, Weavers' Guild Mat-Bale Chest, Walled Blue-Lotus Harvest Baskets, Triple-Gold Balance Scales, Sliding Channel Blind, Under-Deck Buoyancy Reed-Truss Lasher, Hidden Blue-Lotus Seed Ark, Underwater Moonglass Viewing Port, Azure Dream Lotus-Mortar Hearth, Sleeping-Wheel Debate Bench, Floating Candle-Lotus Vigil Rafts, and Night-Fishermonks' Skiff Locker.

---

## 4. Simulation Stack & Opt-In Role Flags (`KQuestFlags`)

- **Population & Bodies:** `58` uniquely named citizens (`KSimNames`), verified `58/58` post-override MakeHuman MPFB2 outfits & pose clips via `KratorSimCrowd` (`external_sim_driven = true`), with sculpted articulated Sinyuas lakeside fallback figures (`sr_folk.gd`) when gitignored `godot/data/characters/pieces/` is absent on cloud VMs.
- **Navigation & Conservation:** `KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups across 7.5 simulated days & 5 multi-berth voyages, `0` route failures) + conserved `KMoney` books across 6 accounts (`0` errors) + `KInventory` (`[I]`) + `sr_touch.gd` highlights & zero-code-ID prompts.
- **Strict Opt-In Role Flags (`core/quest/roles/sinyuas-rilz-reed-shrine.json`):**
  - Default (`flags = {}`): strictly generic lakeside greeting and locked helm-pin refusal.
  - Riding all 4 seasonal berths in-world grants `event.sinyuas_berth_witness` → unlocks `sinyuas.sect_inner_liturgy` (parts the Inner Sanctum woven curtains & reveals Drift-Sect cosmology).
  - Earning `standing.sinyuas_sect_trusted` (`sinyuas_drift_sect >= 1.0`, via buoyancy truss lashing & channel blind aid) alongside `event.sinyuas_berth_witness` satisfies `requires_all` on `sinyuas.shrine_helm_stewardship` → unlocks direct Sworn Pole-Warden Berth Command at the Helm-Pin!

---

## 5. Honest Disclosures & Meshy Hero-Prop Replacement Slots

Because `MESHY_API_KEY` is unset in this cloud VM (and gitignored MPFB2 `godot/data/characters/pieces/` is absent), all hero props are built with sculpted procedural geometry and verified non-LFS Krator PBR materials (`93` loaded, `missing = []`), and visual verification runs under software Vulkan `llvmpipe` (`LLVM 20.1.2, 256 bits`) with `--no-gi` and sculpted `sr_folk.gd` lakeside characters (while `58/58` MPFB2 post-override outfits & pose clips via `KratorSimCrowd` are verified in `sinyuas_shrine_sim_test.gd`). Ideal drop-in Meshy GLB hero upgrades when `MESHY_API_KEY` is set:

1. **Damsel of the Rills Celadon & Gilt Sanctuary Statue** (`shrine_mudhif_nave`, local `(0.0, 1.5, -4.45)`): Flowing sculpted river-goddess drapery cradling a chased gilt water-urn with pouring glass stream.
2. **Reed-Canopied Lotus-Punt Ferry (`jj_kulam_lotus_punt`)** (`knoll_ghat`, `(-20.55, 0.0, 22.02)`): Hand-bound totora gunwales, bent bamboo shade ribs, woven awning thatch, and carved prow finial.
3. **Submerged Twin Wave-Wheel Prayer Drums** (`shrine_rudder_deck`, local `(±8.2, 0.42, -10.8)`): Embossed hammered-copper Xanadu decree prayer cylinders with lacquered teal paddle blades.
4. **Stern Steering Capstan & Carved Gilt Helm-Pin** (`shrine_rudder_deck`, local `(-1.2, 1.5, -11.4)`): Turned cedar capstan barrel with filigree bronze pawls and lotus-finial removable helm-pin.
5. **Pleasure-Dome Steward's Triple-Gold Balance Scales** (`blue_lotus_ponds`, `(-45.0, 0.9, -14.8)`): Chased gilt double-beam merchant scale with chased silver qud weights and cobalt lotus blooms.
6. **Azure Dream Carved Stone Lotus-Mortar & Hammered Copper Kettle** (`azure_hermit_cove`, `(-45.0, 0.9, -37.2)`): Relief-carved lotus-petal basalt mortar, turned pestle, and repoussé copper tea kettle.

---

## 6. Verified Gate Results & Gold-Standard Blind Visual Audit

### Automated Verification Gates (5/5 Green)
- **Gate 1 — `audit_plan.py`:** `17/17 PASS` (`24 <= 24` lamps, `0.000 cm` 4-berth alignment, Zero English in 3D).
- **Gate 2 — `tests/sinyuas_shrine_plan_test.gd`:** `PASS` (`zones=8`, `rooms=32`, `links=44`, `berths=4`, `faults=0`).
- **Gate 3 — `tests/sinyuas_shrine_sim_test.gd`:** `17/17 PASS` (`58/58` MPFB2 outfits & pose clips, `KMover` `0` catchups across 7.5 days & 5 voyages, `KTownWalk` `0` route failures, `KMoney` 6 accounts conserved, `KQuestFlags` negative + positive verified).
- **Gate 4 — `tests/sinyuas_shrine_walk_test.gd -- --no-gi`:** `12/12 PASS` (`93` materials loaded `missing=[]`, `32/32` rooms flooded across Berths A/B/C/D with `leaks=0`, `27/27` prompts reachable, `LookAudit` `holes=0, backs=0, insides=0`, 18 gadgets + 3 cross-zone links + 4-berth helm unlock).
- **Gate 5 — `dump_tris.gd` + `coplanar.py --min=0.50`:** `PASS` (`0` coplanar pairs across all 8 zones; `305,330` total triangles audited).

### Independent Blind Critic Audit (Citadel / Black Ninth Gold-Standard Rubric — Round 6)
- **Architect:** `9.2 / 10`
- **Game Designer:** `9.1 / 10`
- **Atmosphere:** `8.8 / 10`
- **Issues:** `0` P0 blockers, `0` Major P1s (`3` Minor P1s: far-shore broadleaf foliage cluster breakup, stiff starboard sweep tackle attachment, slight reed crowding beside punt stern; `4` minor P2s).
- **Verdict:** **`VERDICT: PASS`**

---

## 7. Verification & Launch Commands

```bash
# 1. Plan & craft structural audit (17/17 PASS)
python3 godot/sinyuas_shrine/tools/audit_plan.py

# 2. Spatial graph & 4-berth room-link audit (0 faults)
godot --headless --path godot --script res://tests/sinyuas_shrine_plan_test.gd

# 3. 7.5-day sim, 58/58 MPFB2 outfits/clips, KMover, KMoney & KQuestFlags test (17/17 PASS)
godot --headless --path godot --script res://tests/sinyuas_shrine_sim_test.gd

# 4. 4-berth physics flood, LookAudit (holes=0, backs=0, insides=0) & 18+ gadgets / 3 links (12/12 PASS)
godot --headless --path godot --script res://tests/sinyuas_shrine_walk_test.gd -- --no-gi

# 5. Coplanar triangle audit (0 pairs across all 8 zones)
godot --headless --path godot --script res://sinyuas_shrine/tools/dump_tris.gd -- --out=/tmp/sr_tris --no-gi
python3 godot/sanctum/tools/coplanar.py /tmp/sr_tris --min=0.50

# 6. Interactive launch (optional berth / vigil / role-flag overrides)
godot --path godot res://sinyuas_reed_shrine.tscn
godot --path godot res://sinyuas_reed_shrine.tscn -- --berth=D --day=6 --hour=21.2 --vigil=1
godot --path godot res://sinyuas_reed_shrine.tscn -- --role-flag=quest.sinyuas_reed_pilgrim
```
