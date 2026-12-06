# New Dalab Settlements (South Dalab, Dual Arcologies & Chimes Frontier) — Godot-Native Build Plan

**Path:** `docs/west-rift-godot/02-NEW-DALAB-SETTLEMENTS-GODOT.md`  
**Parent Plan:** [00-MASTER-WEST-RIFT-GODOT-PLAN.md](./00-MASTER-WEST-RIFT-GODOT-PLAN.md)  
**Polity & Census:** `Realm of Dalab` — **`90,000` South Dalab (`SD1–SD3`, `85,861 cal-eq`)** + **`3,500` `ND3` Dalab share at `Shelf`** (`ΔPop = 0` inside Greater Dalab's locked `320,000` census; Tungang `Loj Tuu` `3,500` and `Loj Fower` `5,000` single-counted in `Tungang Union`)  
**Canonical Sources:** `core/region/DALAB-SCOPE.md`, `core/simulation/PROPOSAL-WEST-RIFT.md` (§3.3), `core/region/data/wr-tune.js`, `settlements/{nulab,ledge,shelf,blakhed,dalab-camp,dalab}/PLAN.md`, `openworld/SOUTH-RIFT-MULTI-REGION-PLAN.md`, `openworld/LEY-LINES-SCOPE.md`

---

## 1. Locked Dalabi Architectural, Biological & Economic Laws

1. **50/50 Dual-Culture Rim Arcology Split (`Shelf` & `Ledge`, Locked `2026-11-19`)**:
   - **`Shelf` (`461, 1161`, `7,000` combined = `3,500` Dalab `ND3` + `3,500` Tungang `TU1` `Loj Tuu`)** and **`Ledge` (`437, 1330`, `10,000` combined = `5,000` Dalab `SD1` + `5,000` Tungang `TU2` `Loj Fower`)** are true architectural hybrids:
     - **Dalabites & Caste Giants (`dalab.glb` + Ancient entrance bays)**: occupy the **surface terraced aprons (top road-head + foot/harbour shelf) PLUS the outer 1–2 arcology levels closest to the main entrances**, running `dalab_biogel_vat` fermentation courts, irrigated hanging gardens, bronze foundries, and customs bazaars.
     - **Tungangs (`tungang.glb` `tg-*` + `KCAVERN` / Ancient cores)**: occupy the **deep interior arcology decks, working elevator shafts, and adjoining `Rift line` spiral/graded mountain bores**, trading `rare-earth`s, `tin`, `iron`, recharged `energy-cells`, lift passage, and deep-sublevel salvaged **`ancient-biogel`** for Dalab surface `grain`, `vat-biogel` clinic treatments, `Drovers` `salt`, and `Nulab` `clay`/fireclay crucibles.
2. **Two-Tier Genecraft Biogel & Explicit `clay` Ledger (`Locked 2026-11-19 / 11-21`)**:
   - **Tier 1 (`ancient-biogel`)**: scarce pre-Cataclysm cryo-gel recovered from `Nulab`, `Ledge`, and `Chimes` Station-6 deep vaults — processed in cryo-stills inside Halls of Reformation (`Nulab`, `Ledge` Gene Bank) for `4A` Four-Armed Temple Giant (`2.3×` / `3.56 m`) elevation and masterwork `genecraft`.
   - **Tier 2 (`inferior-biogel` / `vat-biogel`)**: domestic fermentation of `15–20%` of South Dalab's crop harvest (`rice`, `taro`, `sugar-cane`, `emmer` + `salt`/`sulfur`/`lime` in **glazed `clay` tuns**) across `Nulab`, `Ledge`/`Shelf` aprons, and the `4` `SD2` Mound-Hundred market towns (`Kouldmauf`, `Chimsfod`, `Silbabruk`, `Kopafol`).
   - **`clay = 0` Escarpment Rule**: `Shelf` (`clay = 0` breccia) and `Ledge` cliff face (`clay = 0`) build in dressed breccia/stone, Ancient shell plate, and timber — **never local mudbrick** — and physically receive barge/pack shipments of fired brick, glazed biogel liners, and refractory **fireclay metallurgical crucibles** from `Nulab` (`clay:230`) and `Kleibruk` (`clay:254`).
3. **Giant Clearance, Basking Courts & Sacred Lantern Law**:
   - Every civic hall, mound gate, barracks, quarry sledgeway, arcology lift car, and `KHAMLET` Patrol-Giant post must enforce **`minDoorH >= 4.2 m`** (`dalab_giant_2a`) and **`>= 4.5 m`** (`dalab_giant_4a` in `Nulab`, `Ledge`, `Shelf`, `Sautgeit`), verified by a `3.6 m` `CharacterBody3D` walk test.
   - Domestic wards feature unroofed sunlit chloroplast basking courts (`food_mult = 0.92×`); **exterior `lit: true` night lanterns stand only on Genepriest mounds, Halls of Reformation, and arcology customs gates**.

---

## 2. Master Directory of New West-Rift Dalab Settlements

### 2.1 Dual Arcologies & Regional Lake Capital (Bespoke Godot Scenes)

| ID | Name | `5.1 px` | Elev & Air | Dalab Pop (`Dal/2A/4A`) | Godot Scene | Distinct Architectural & Gameplay Scope |
|---|---|---|---:|---:|---|---|
| `ssk1wsnjjd` | **`Nulab`** *(Great Lake Breadbasket Hub)* | `443, 1359` | `+344 m` / `1.53 atm` `Csa` (`+298 m` lake) | **`10,000`** regional (`9800/140/60`; `20,000` full 2-zone `core/city` cap) | `godot/nulab.tscn` | Clustered bay-harbour city (`~33%` denser inside outer earthen rampart w/ crop-lot infill) + palisaded ceremonial Genepriest Mound & `dalab_biogel_vat` court; river-outlet **Copper Works** (`175 t/yr`); **Line Quarter** w/ drowned lake viaduct stubs & `Loj Faiv` Station #5 portal; **pure `xanadu.glb` Two Horns / Great Caravan Embassy**; `es_nulab_quay` (`445, 1362` `LEY-5` eye-stone); Rising 8 (`WR_TUNE.rising`) Fellgang unrest mechanics. |
| `sxyznayzgc` | **`Ledge`** *(Station #4, 50/50 Cliff Arcology)* | `437, 1330` | `+1,563 m` head → `+298 m` lake dock (`1.32–1.54 atm`) | **`5,000`** (`4800/130/70`) *(`+5,000` `TU2` `Loj Fower` = `10,000`)* | `godot/ledge.tscn` | **Half-ruined `1,265 m` cliff-face arcology** crowned by `mg_ledge_brink` (`1.35×` `LEY-5` tuning-fork pylon): Dalab road-head town on rim + harbour town on `+298 m` shore + outer L1–L2 entrance vats, `#1` `27 t/yr` bronze foundry & Gene Bank; Tungang `Loj Fower` inner decks, **working multi-pack-beast freight elevators (`KratorCliffLift`)**, and **downward-sloping `Rift line` spiral bore (`KratorLineTrainSpline`)**. |
| `sw96wqyc7j` | **`Shelf`** *(Station #2, 50/50 Rim Ziggurat)* | `461, 1161` *(face `461.43, 1160.39`)* | `+3,680 m` top → `+2,830 m` shelf (`1.00 atm` `Dsb`) | **`3,500`** (`3350/100/50`) *(`+3,500` `TU1` `Loj Tuu` = `7,000`)* | `godot/shelf.tscn` | Re-aimed **`kits/ancients/targets/ledge`** 34-layer cantilevered inverted ziggurat (`1.64 km` front, `460 m` great prow) turned **`35° NE` toward Krator's northern sun** on an `850 m` `megabreccia` cut scarp: Dalab cold-steppe apron town at `+2,830 m` foot + L1–L2 entrance courts; Tungang `Loj Tuu` interior & `18 km` climbing rail spirals below. |

### 2.2 Bailiwick Market Towns, Chimes Shelf Frontier, Bore Forts & Hamlets

| Group / Host | Settlements (`5.1 px`, Elev, Pop) | Architecture, Kits & Simulation Couplings |
|---|---|---|
| **Four `SD2` Mound-Hundred Market Towns** (`godot/dalab_town.tscn`, `extends "res://esper.gd"`) | 1. **`Kouldmauf`** (`434, 1355`, `+351 m`, **`3,100`**: `3050/50/0`) — `Kould Riba` (`96 m³/s`) grain-barge quay & `Drovers` Changthang salt-receiving market.<br>2. **`Chimsfod`** (`460, 1380`, `+299 m`, **`2,900`**: `2850/50/0`) — `Chimes Riba` (`1,089 m³/s`) gorge-head ford, `copper:240` & `gold:140` fireclay-crucible smelter.<br>3. **`Silbabruk`** (`462, 1366`, `+826 m`, **`2,400`**: `2350/50/0`) — silver-lead cupellation furnaces, mist-tea & orchard stone terraces.<br>4. **`Kopafol`** (`436, 1375`, `+1,141 m`, **`2,200`**: `2150/50/0`) — SW skarn-foot `copper:240`, `sulfur` & `iron:210` roasting/smelting seat.<br>*(Plus mixed Fellgang–Dalab lakeshore villages **`Kouldmuth`** & **`Brodshor`**, blending `dalab.glb` & `tungang.glb` `fg-*` houses.)* | Each town is laid out on `core/city` (`> 500` rule) anchored by a *Da-Hundad* Genepriest mound (`lit: true`), sunlit basking green, `dalab_biogel_vat` glazed-tun fermentation yard, granary, and `50` resident `2A` Patrol Giants (`minDoorH: 4.2 m`) serving `12–16` surrounding `KHAMLET`s on *Godsday*. |
| **Chimes Shelf Warm Frontier & Station-6 Ruin** (`godot/chimes_shelf.tscn`) | - **`Benchhold`** (`476, 1389`, `+932 m` warm `32 × 20 km` shelf) + **`Ridhed`**, **`Scarpwatch`**, **`Brinkstead`** (fortified Dalab–Fellgang terrace settlements overlooking the `-1,700 m` Rift drop).<br>- **`Chimes` Excavation** (`468, 1392`, `+243 m`, `464 km²` ruined Station #6 arcology + **`mg_chimes_pinnacle`** blued-iron needle reliquary twins on `LEY-5`). | **Active Dungeon & Raid Flashpoint (`MR-4`):** Dalab Genepriest salvage teams & Tungang eastern bulkhead crews delve ruined Station #6 for `ancient-biogel`. Cycling the `mg_chimes_pinnacle` `LEY-5` amber lock opens cryo-vault doors (`KInteriorsLight` Layer 2/3) **and** alerts `Caiman` Lizardman Interpreters down-gorge (`01-LIZARDMAN-SETTLEMENTS-GODOT.md` §3.2)! |
| **Rim Bore-Terminals, Toll Posts & Seasonal Camp** (`stream_villages.gd` / `outposts`) | - **`Borgeit`** (`457, 1165`, `+4,464 m`, `800`: `750/30/20`) & **`Salpita`** (`482, 1192`, `+4,967 m`, `700`: `650/30/20`) — North portal & Crest Road Tunnel north fort.<br>- **`Sautgeit`** (`477, 1245`, `+5,580 m` road bore mouth, `100`: `50/30/20`) — sealed avalanche-gallery guardhouse.<br>- **`Skarnpit`** (`416, 1377`, `+3,583 m Dsb`, `475`: `425/50/0`) — high contact-skarn (`copper:240, iron:210`) Giant-winched sledgeway mining hamlet.<br>- **`Blaktol` / `dalab.blakhed`** (`449.2, 1392.8` & `441, 1400`, `25` stair-head customs officers / `160` w/ Blakhed factors' mission) — mounted directly inside `godot/blakhed.tscn`.<br>- **`Dalab Grove Expedition Camp`** (`835, 1390`, `+3,688 m`, `40` seasonal: `6` Genepriests + `34` Thalaba hires) — `kits/tents` Dalab dress + `dnGranary` seed store + `dnGodPost` pitched `4.5 km S` of Godshearth Grove **strictly off the `25–60 °C` warm vent discs** (`yd 302–57` only; empty off-season!). | Connects the `528 km` Giant-sledge Crest Road Tunnel (`Shelf -> Salpita -> Sautgeit -> Ledge`), the `Blakhed` stair tithe, and the `hearthseed` supply chain feeding Dalab's Reformation Labs via the Annual Great Caravan. |
| **`162` South Dalab `KHAMLET` Villages** (`core/hamlet/dalab` -> `stream_villages.gd`) | `90 × dalab:chinampa` (`+4.5 m` earthen mound + polder canals), `35 × dalab:levee` (`1.2 m` flood plinths + `dalab_fishdock` dip-net gantries), `24 × dalab:bench` (karst spring cistern + whorl-olive/agave press), `12 × dalab:works` (Giant incline sledgeway, `4.2 m` barracks), `1 × Skarnpit` (`59,275–64,275` rural souls). | Streamed on worker threads from deterministic `KRAND` seeds (`22-hamlet-dalab.js`) without per-hamlet scene files; `15–20%` of crop output routes to parent bailiwick town `dalab_biogel_vat` tuns on *Godsday*. |

---

## 3. Godot-Native Engineering Specification

1. **Dual-Arcology Shell & Hollow Entrance Decks (`godot/dalab/dl_arcology_hybrid.gd`)**:
   - For **`Shelf`**: import `kits/ancients/targets/ledge` shell geometry rotated to azimuth `35° NE`, stamp the `850 m` `KSTRATA` `megabreccia` cliff cut into `es_ground.gd`, carve hollow walkable entrance concourses on top deck (`+3,680 m`) and base apron (`+2,830 m`) (`layers = 3` for `KInteriorsLight`), and seal ruined mid-decks with weathered blast-bulkheads.
   - For **`Ledge`**: procedurally generate the half-ruined `1,265 m` cliff arcology from `settlements/ledge/PLAN.md` §9 records (`KBuild` volumetric slabs + fallen deck gaps), wire **two live `KratorCliffLift` vehicle-grade elevator cars** (`6.0 × 9.0 m` platform deck, `minDoorH = 4.6 m`, smooth kinematic `AnimatableBody3D` carrying `CharacterBody3D` player, `dalab_giant_2a/4a`, and hitched pack-lizards from `+298 m` harbour through `Loj Fower`'s mid-cliff Line station up to `+1,563 m` head), and connect `KratorLineTrainSpline` down the graded spiral tunnel from `Loj Twenny`.
2. **Animated Hero Stations (`KratorHeroStationRig`)**:
   - **`dalab_biogel_vat_rig`**: glazed terracotta fermentation tuns (`Pivot_AgitatorPaddle`, warm bubbling surface shader, operator anchor for Dalabite vat-tenders).
   - **`dalab_cryo_reformation_rig`**: salvaged Ancient glass-and-brass `ancient-biogel` cryo-still inside `Nulab` and `Ledge` Gene Bank (`layers = 3`, pre-Cataclysm chassis plate + Dalabi calibration plaque).
   - **`dalab_fishdock_gantry` & `giant_incline_winch`**: decoupled bounded-arc levers (`pitfalls.md`, `krator-props-and-furniture §3`).
3. **Great Lake Watercraft & Seasonal Gating**:
   - Wire `KratorWatercraftSpline` cargo barges (`dalab_lake_barge`, `waterline: true`, `+Z` bow) between `Nulab`, `Ledge` foot harbour, `Kouldmauf`, and `Chimsfod` across the `+298 m` Great Lake (`WATER.open`).
   - Gate `Dalab Grove Expedition Camp` (`835, 1390`) NPCs and tent cloth (`sim_crowd.flush_spawns()`) strictly to `GameClock` `yd 302..57` (`pitfalls.md §19`).

---

## 4. Verification & Acceptance Checklist (`02-New-Dalab`)

- [ ] **Census & `clay` / Biogel Gate (`test-dalab.js` + `nulab_sim_test.gd`)**: `SD1 + SD2 + SD3 == 90,000` (`ΔPop == 0`, `Loj Fower` & `Loj Tuu` counted `0×` in Dalab and `1×` in `TU`); zeroing `ancient-biogel` halts `reformation_masterwork` while `vat_biogel` continues; `Ledge` & `Shelf` import `clay`/crucibles with `ledger_res == 0.00000`.
- [ ] **Giant Headroom & Elevator Ride Gate (`ledge_walk_test.gd`)**: Both `1.75 m` human and `3.6 m` `dalab_giant_4a` `CharacterBody3D` walk unobstructed through `Nulab` mound gates, `Ledge`/`Shelf` entrance bazaars, and ride `KratorCliffLift` from `+298 m` dock to `+1,563 m` cliff head with `0` floor penetration or fall-throughs.
- [ ] **Sacred Lantern & Vulkan Visual Gate**: Night render at `Nulab` and `Kouldmauf` proves exterior `OmniLight3D` lanterns illuminate only Genepriest mounds/customs gates while domestic houses glow solely through moderate (`~0.48`) interior oil-lamp windows; `Shelf` (`35° NE` breccia ziggurat), `Ledge` (`LEY-5` waterfall cliff), and `Chimes` (`LEY-5` amber twins) inspected via `read_file`.
