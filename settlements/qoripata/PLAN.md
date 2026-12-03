# Qoripata — Silver-Smelters' Town & Southern Izani Tollhouse (plan)

Status: **Stages Q0–Q4 built & verified (2026-12-02)** for **Qoripata** (`id: sguariqori1`, `px = 1097, 919`, datum `3,407.7 m`), Guari's silver-smelting and silversmiths' seat under the **`Qollana Guari`** Bench (`2,279` urban inhabitants across Silver Plaza, Downwind Blowpipe Smelters' Quarter, Mines & South Izani Tollhouse + `636` rural across `6` Guari hamlets + `127` across `4` seasonal charcoal/prospector camps, `4` roads out with `Guari` reaching inside `36 km`, `QpHost` minimap, `guari_blowpipe_furnace_station` & `guari_backstrap_loom_station` hero stations, and Stage Q4 seasonal/smelting/caravan `44-qp-sim.js` verified `5/5 PASS` with `0.00` `SIM.ledger` residual).

Located **`17 km` south of Guari** (`1095, 911`) along the paved southern llama highway toward **Talia** (`1073, 939`), Qoripata smelts silver-bearing galena veined out of the carbonate escarpment, casts **"Apu's sweat"** plaques and ceremonial crescent crests (`kits/guari/PLAN.md` §3–§6), and collects southbound/northbound Izani tolls — though gold and silver remain sacred tribute ("Apu's sweat"), never coin.

---

## 1. Site & Core Adoption

| Layer | Reused / Shared Module | Qoripata Implementation |
|---|---|---|
| **Terrain Bake** | `settlements/guari/tools/bake_ground.py` | Thin wrapper `settlements/qoripata/tools/bake_ground.py` at `(1097.0, 919.0)`, `datum = (3150.0, 3650.0)`, `ZONE_R = 520.0 m`, `+14 m` central shelf crown keeping Silver Plaza dry -> `godot/data/qoripata/`. |
| **Scene & Ground** | `godot/guari.gd` / `esper/es_ground.gd` | `godot/qoripata.tscn` + `godot/qoripata.gd` (`extends "res://guari.gd"`), mounting `ehighlands` far terrain, puna climate shader, llama fauna, and `KratorHeroStationRig` (`guari_blowpipe_furnace_station` & `guari_backstrap_loom_station`). |
| **Architecture & Kit** | `godot/krator/kbuild.gd` + `godot/guari/gu_arch.gd` + `gu_materials.gd` | Reuses Guari builders (`cancha`, `hall`, `qollqa`, `shrine`, `tollhouse`, `terraces`, `canal`) plus custom volumetric builders (`qp_silver_huaca`, `qp_smelter_yard`, `qp_mine_adit`, `qp_camp_tent`) in `godot/qoripata/qp_arch.gd`. |
| **Town & Country** | `core/city` (`KCITY`) + `core/world` (`ROADS`) + `core/hamlet` (`21-hamlet-guari.js`) + `core/camp` | `settlements/qoripata/src/40-qp-town.js` + `42-qp-country.js` -> `bake_qoripata.js` -> `godot/data/qoripata/qoripata-laid.json` (`4` roads out incl. Guari, `6` hamlets, `4` seasonal charcoal/prospector camps). |
| **Seasonal Sim** | `core/simulation/77-sim-*.js` | `settlements/qoripata/src/44-qp-sim.js` (`double-dark` furnace lockout in Smelters Quarter while Tollhouse Yard packers stay open, `30 d` Talia caravan fair & covert Hill Talei iron trade closing `SIM.ledger` at `0.00`). |

## 2. Urban Precincts (`~2,100` Permanent)
1. **Central Silver Plaza & Apu's Sweat Platform (`qp.huaca.silver`, `qp.hall.assay`, `qp.guild.silversmiths`):** Compact two-tier painted *huaca* with inlaid silver frieze bands, flanking **Assay Hall** (*Qollana* weight-master), and **Silversmiths' Guildhall** where *Apu's sweat* plaques and crescent crests are hammered.
2. **Downwind Blowpipe Smelters' Quarter (`qp.smelter.0..3`, East Rim):** Four walled drystone *huayra* wind-furnace yards perched along the lee eastern rim so lead-silver fumes drift clear of residential *canchas*, alongside a live interactive `guari_blowpipe_furnace_station`.
3. **Rock-Cut Mine Adits & NW *Qollqa* Ore Rise (`qp.adit.0..1`, `16` `qollqa`):** Timber-shored stone adits cut into megabreccia outcrops outside town plus round *qollqa* storehouses stocking galena ore, mountain *ragbark* charcoal, and *chuno* rations.
4. **South Izani Road Tollhouse (`qp.tollhouse.izani`):** White limewashed Talia-style gatehouse guarding the southern descent toward **Talia** and **Nurzkeita**.

## 3. Stages
- **Q0–Q1:** Plan + terrain bake (`bake_ground.py --check`).
- **Q2:** `~2.1k` town, Silver Huaca, Assay/Silversmith halls, 4 downwind smelter yards, 2 mine adits, Talia tollhouse, 16 *qollqas*, canals/terraces.
- **Q3:** `4` graded roads (`Guari` reachable inside `36 km`, `Talia`, `Chakipunku`, `Nurzkeita`), `6` hamlets, `4` charcoal/prospector camps, `qp_town.gd`, `qp_host.gd`, `qoripata.gd/.tscn`.
- **Q4:** `44-qp-sim.js` + `test-qp-sim.js`, `qoripata_test.gd`, and GPU Vulkan POI inspection.
