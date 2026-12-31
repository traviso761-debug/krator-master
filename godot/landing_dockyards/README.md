# The Landing Dockyards & Quay (`godot/landing_dockyards/`)

Standalone walkable Godot 4.7.2 waterfront landmark and living harbour simulation on Lower Xanadu Lake (**Lake Qiblai**, `datum_m = -780.48 m`, Province P5 Siqarp, Af tropical rainforest climate `+31 °C`, `1.970 atm`), built to the **Fulcrum Sanctum / Black Monastery** grand-interior bar (`res://landing_dockyards.tscn`).

- **Plan Blueprint:** `docs/xanadu-landmark-plans/plan_landing_dockyards.md` (and `<artifact_dir>/plan_landing_dockyards.md`)
- **Role-Flag Contract:** `core/quest/roles/landing-dockyards.json` (`KQuestFlags`)
- **Blind AAA Critic Verdict:** **`PASS`** (`0` P0 blockers; Architect `8.7 / 10`, Game Designer `8.9 / 10`, Atmosphere `8.5 / 10`)

---

## Spatial Architecture (8 Zones · 34 Rooms · 47 Links · 6 Vertical Levels)

Vertical datum ladder: `-1.80 m` (Graving Drydock & Pump-Cellar) · `+0.20 m` (Contraband Stair, Under-Pier Vault & Sluice Vault) · `+2.40 m` (Shore Quay, Customs, Warehouses, Serai, Shipwright Yards) · `+3.60 m` (South Monumental Breakwater Pier) · `+7.20 m` (Upper Sail Loft, Chart Room & 44 m Rope-Walk) · `+18.50 m` (Octagonal Lighthouse Lantern Belfry).

| Zone | Module | Highlights |
|---|---|---|
| **I. `south_pier`** | `ld_z_south_pier.gd` | Monsoon-safe `+3.60 m` breakwater deck with travertine & bronze runner, animated **Opal & Bullion Wharf Crane** (`Cross-Zone Link #1`) over moored 22 m Gihon Bullion Barge at Berth `02`, pierhead mooring capstan, nautical signal-flag hoist mast, matched Twin North Pier & North Lighthouse across the uncut `35.0 m` `xd.river.16` cataract channel, rainforest buffer (`58.0 m` clear north of Qiblai Outer Wall) & distant Lake Qiblai ridges |
| **II. `lighthouse_tower`** | `ld_z_lighthouse_tower.gd` | Octagonal sandstone-and-kashi South Pierhead Lighthouse (`+3.60 -> +18.50 m`), 96-riser masonry spiral stair, 360° verdigris-domed Lantern Belfry with rotating bronze & Tungang-glass **Fresnel Oil-Beacon Lens** (`Cross-Zone Link #2`, `KLampGlow`), wet-basalt Contraband Stone Stair (`+2.40 -> +0.20 m`) with blue-glass smuggler lantern, Under-Pier Vaulted Arches with grounded basalt curb & numeric brass monsoon tide gauge (`0.0 / +1.8 / +2.6`), and Pierhead Sluice Vault |
| **III. `customs_escrow`** | `ld_z_customs_escrow.gd` | Deep-shaded `+2.40 m` teak & coral-limestone Verandah colonnade, Badgir-cooled Customs & Manifest Hall crowned by twin `+16.50 m` louvered Persian-Xanadui wind-catcher towers over hollow limestone evaporative cooling basins, animated **Bullion & Opal Assay Balance**, louver crank, Harbormaster's tally desk, symmetrical pilasters framing canonical non-Latin tariff plaque, and double-barred **Locked Manifest Vault & Treasury Escrow Strongroom** holding **Gihon Fifth Coffer #2** |
| **IV. `harbour_warehouses`** | `ld_z_harbour_warehouses.gd` | Heavy timber-trussed Bonded Warehouses & Trade Aisle with overhead beam hoist, Timbar timber stacks, hemp & cotton bales, live `KTrade` warehouse board (`04` bay plaque & canonical signage), and red-brick **Fire-Bunded Oil-Drum Yard** with containment bund walls, stacked steel drums & red overhead oil pipe manifold (`oil_manifold`) |
| **V. `portage_serai`** | `ld_z_portage_serai.gd` | East Waterfront Arcade, warm oil-lit **Boatmen's Taproom** (recessed brick hearth, solid-wall bracketed celadon & copper bottle shelves, copper tea samovar, crimson carpet, teak benches, crossed oars), two-story arcaded caravanserai courtyard with limestone oasis fountain, tropical palms & bronze **Convoy Dispatch Bell** pavilion, teamsters' stable arcade, and 22 km Rift **Portage Ox-Wagon Corrals** with sculpted ox-wagons, draft oxen & glowing iron-tire forge |
| **VI. `graving_drydock`** | `ld_z_graving_drydock.gd` | Sunken `-1.80 m` dark-basalt Graving Drydock basin (`4.20 m` draft below quay) closed by a braced red-decked caisson lock gate with twin valve wheels, keel-blocked 20 m Gihon barge hull with exposed starboard ribs, diagonal timber bilge-shores & shipwright scaffolding, twin 28-riser altar stairs, coping **Capstan Bilge-Pump** (`Cross-Zone Link #3`), and arched Pump-Cellar sump holding **Smashed Gihon Fifth Coffer #3** |
| **VII. `shipwright_yards`** | `ld_z_shipwright_yards.gd` | Ground-floor boatbuilding hall (`+2.40 m`) with freshly framed open-ribbed 8 m Xanadui fishing skiff on greased inclined **Launch Slipway Skids**, long timber plank **Steam-Box**, glowing brick **Pitch-Kettle Furnace**, and direct archways to the shore and drydock steps |
| **VIII. `sail_cordage_loft`** | `ld_z_sail_cordage_loft.gd` | Twin 30-riser timber switchback stair towers rising to the breezy `+7.20 m` louvered Sail-Making Floor (giant stitched triangular chalked lateen canvas sail, rolled canvas bolt, wide sailmaker sewing-bench aisle, window-aligned volumetric golden sunbeams), elevated **Harbourmaster's Lake Qiblai Depth Chart Room**, and unbroken **44 m Hemp Rope-Walk Gallery** with twisting jack & stretched triple-strand hawsers |

---

## Living Simulation, Economy, Cross-Zone Links & Role Flags

- **64 Named Citizens (`ld_sim_layer.gd`, `ld_sim_bodies.gd`, `ld_folk.gd`):** 100% unique `KSimNames` across 15 harbour roles (Harbormaster, Customs Clerks, Askari, Hired Northern Musketeers, Master Shipwright, Shipwrights, Caulkers, Sailmakers, Stevedores, Barge Pilots, Lighthouse Keepers, Lower-Quay Boatman, Portage Teamsters, Two Horns Factors, Visiting Traders).
- **Zero-Catchup 7-Day Harbour Cycle (`KMover` + `KTownWalk`):** Manḍē timber unloading (`16` crew), Ṭyūsḍē drydock caulking (`11` crew), Vensḍē 22 km portage convoy muster (`15` crew), Tarsḍē Gihon bullion barge arrival (musketeers at crane & escrow), Sa'arḍē armed coin convoy (`4/4` musketeers) and twilight beacon/taproom shift (`6/6` taproom seated, `2/2` belfry keepers) — verified **`0` catchups across 7.5 days** and **`0` route failures**.
- **Conserved Economy (`KTrade` + `KMoney`):** Live Bonded Warehouse trade board (`ld_wares.gd`) with verified buy/sell round-trips and zero `KMoney` ledger residuals (`errors=[]`).
- **Three Cross-Zone Interactive Linkages & "One Object Met Three Times" (Gihon Fifth Coffer):**
  1. **Wharf Crane Winch (`south_pier` → `customs_escrow`):** Swings **Gihon Fifth Coffer #1** from the moored barge over the customs hand-truck on South Pier.
  2. **Fresnel Beacon Lever (`lighthouse_tower` → `south_pier` / whole harbour):** Rotates and illuminates the `+18.50 m` volumetric beacon beam & twin North Lighthouse response across dusk/night Lake Qiblai.
  3. **Graving Drydock Sluice & Capstan Bilge-Pump (`graving_drydock` → `shipwright_yards`):** Drains the `-1.80 m` Pump-Cellar sump to expose **Smashed Gihon Fifth Coffer #3** and grants `event.landing_drydock_assist` in `KQuestFlags` in-world (unlocking `landing.shipwright_keel_council`).
- **Strict Opt-In Role Flags (`core/quest/roles/landing-dockyards.json`):**
  - Default (`flags = {}`): ordinary dockside stranger dialogue across all gatekeepers.
  - `landing.harbormaster_sealed_manifest`: unlocked by `--role-flag=quest.landing_harbor_manifest` or `quest.gihon_heir_summons`.
  - `landing.shipwright_keel_council`: unlocked by `--role-flag=origin.lake_boatman` or in-world `event.landing_drydock_assist`.
  - `landing.contraband_quay_whisper`: unlocked by `--role-flag=quest.landing_smuggler_signal`.

---

## Asset & Runtime Disclosures (Character Pipeline & Meshy Hero-Prop Slots)

- **MPFB2 `KratorSimCrowd` + Sculpted Fallback:** All 64 citizens bind to verified post-override Xanadu MakeHuman MPFB2 outfits and animation clips (`64/64` verified in `landing_dockyards_sim_test.gd`). When gitignored `godot/data/characters/pieces/` is absent, `ld_folk.gd` renders sculpted articulated Xanadui dockyard figures automatically; populating `pieces/` activates full MPFB2 meshes with zero code changes.
- **Meshy Hero-Prop Replacement Slots (`ld_parts.gd`):** Because `MESHY_API_KEY` is unset and no local Meshy `.glb` asset packs are bundled, hero setpieces are currently built from sculpted procedural geometry. Clean drop-in replacement slots (anchored to their existing `Node3D` pivots and `things.json` bounds):
  1. `wharf_crane` (`ld_parts.gd:wharf_crane_rig`) — slewing timber & iron wharf derrick
  2. `fresnel_beacon` (`ld_z_lighthouse_tower.gd`) — rotating brass & prismatic Tungang-glass Fresnel lens
  3. `assay_balance` (`ld_parts.gd:assay_balance`) — ornate Persian-Xanadui bullion & fire-opal balance scale
  4. `bullion_coffer` (`ld_parts.gd:bullion_coffer`) — iron-strapped Gihon Fifth bullion coffer (met 3×)
  5. `xanadu_barge` / `framed_fishing_skiff` (`ld_parts.gd`) — 22 m lake bullion barge & 8 m open-ribbed skiff
  6. `ox_wagon` & `draft_ox` (`ld_parts.gd`) — 22 km Rift Portage covered ox-wagons & mountain draft oxen
  7. `rope_walk_jack` (`ld_parts.gd:rope_walk_jack`) — geared hemp cordage twisting jack

---

## Automated Verification & Run Commands

```bash
# 1. Architectural invariants, slab/stair geometry, lamp budget & Zero-English-in-3D (22/22 PASS)
python3 godot/landing_dockyards/tools/audit_plan.py

# 2. Room graph, bounds & portal continuity (8 zones, 34 rooms, 47 links, 0 faults)
/tmp/godot --headless --path godot --script res://tests/landing_dockyards_plan_test.gd -- --no-gi

# 3. 64-citizen 7.5-day sim, KTrade/KMoney conservation & KQuestFlags neg+pos suite (18/18 PASS)
/tmp/godot --headless --path godot --script res://tests/landing_dockyards_sim_test.gd -- --no-gi

# 4. Walkable flood (20,019 cells / 5,005 m², 34/34 rooms, leaks=0), LookAudit (0/0/0) & 18 gadgets (11/11 PASS)
/tmp/godot --headless --path godot --script res://tests/landing_dockyards_walk_test.gd -- --no-gi

# 5. Coplanar triangle check across all 8 zones (227,431 triangles, 0 pairs >= 0.50 m²)
/tmp/godot --headless --path godot --script res://landing_dockyards/tools/dump_tris.gd -- --out=/tmp/ld_tris --no-gi
python3 godot/sanctum/tools/coplanar.py --min=0.50 /tmp/ld_tris

# Interactive / screenshot launch (serialize software Vulkan renders with flock!)
/tmp/godot --path godot res://landing_dockyards.tscn -- --day=4 --hour=10.5
/tmp/godot --path godot res://landing_dockyards.tscn -- --hour=20.2 --role-flag=quest.landing_harbor_manifest
```
