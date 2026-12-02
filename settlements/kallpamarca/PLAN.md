# Kallpamarca — Northern Bench Seat & *Apu's Pasture* Expedition Gate (plan)

Status: **Stages K0–K4** for **Kallpamarca** (`id: sguarikallp1`, `T3` *Hanan Tiguantin* Northern Bench seat, `px = 1097, 832`, datum `~3,537 m` `Dfb`, `~1,067 mm`, `tm = +7.0 °C`), Guari's northern bench town (`~2,800` permanent urban residents across the Northern Huaca Plaza, *Hanan Tiguantin* Bench Hall, *Apu's Pasture* North Expedition Gatehouse, `2` *tower-honey* sealed-jar vaults, `3` downwind *ragbark* charcoal & iron-bloom yards, `14` *qollqas*, contact spring-house/canal & cloud-rim terraces + `12` `KHAMLET` Guari hamlets + `3` seasonal `wormwick`/`ragbark`/`cushion-wool` expedition camps + `2` live-toggleable **Apu's Pasture Expedition Muster** camps, `4` graded roads out, `KmHost` minimap & `[Shift+F]` Muster toggle, `2` mounted hero stations, and Stage K4 seasonal expedition sim).

Located **`158 km` NNE of Guari** (`1095, 911`), **`16 km` WSW of Umapampa** (`1104, 828`), and **`56 km` N of Tiguantin Viejo** (`1093, 860`), Kallpamarca anchors the northern cloud-terrace shoulder (`T3`, `iron 430.5`, `ragbark` timber charcoal, cliff `tower-honey`) and licenses seasonal harvesting expeditions climbing north into the sacred **Apu's Pasture** (`1119, 735`).

---

## 1. Site & Core Adoption

| Layer | Reused / Shared Module | Kallpamarca Implementation |
|---|---|---|
| **Terrain Bake** | `settlements/guari/tools/bake_ground.py` | Thin wrapper `settlements/kallpamarca/tools/bake_ground.py` at `(1097.0, 832.0)`, `datum = (3250.0, 3850.0)`, `ZONE_R = 540.0 m`, `+8 m` central bench crown, `spring = True`, `lakes = True` -> `godot/data/kallpamarca/`. |
| **Scene & Ground** | `godot/guari.gd` / `esper/es_ground.gd` | `godot/kallpamarca.tscn` + `godot/kallpamarca.gd` (`extends "res://guari.gd"`), `cloud_deck_m = 2150.0`, `_site_pressure() -> 1.03`, `_settlement_polity_id() -> "guari"`, `KratorHeroStationRig` (`guari_backstrap_loom_station`, `guari_blowpipe_furnace_station`). |
| **Architecture & Kit** | `godot/krator/kbuild.gd` + `godot/guari/gu_arch.gd` + `km_materials.gd` | Reuses Guari builders (`cancha`, `hall`, `qollqa`, `shrine`, `spring_house`, `basin`, `canal`, `terraces`) plus volumetric `km_northern_huaca`, `km_pasture_gate`, `km_charcoal_yard`, `km_honey_store`, and `km_expedition_tent` in `godot/kallpamarca/km_arch.gd`. |
| **Town & Country** | `core/city` (`KCITY`) + `core/world` (`ROADS`) + `core/hamlet` (`21-hamlet-guari.js`) + `core/camp` | `settlements/kallpamarca/src/40-km-town.js` + `42-km-country.js` -> `bake_kallpamarca.js` -> `godot/data/kallpamarca/kallpamarca-laid.json` (`~2.8k` urban, `4` roads, `12` hamlets `<= 500` each, `3` expedition harvester camps, `2` live-toggleable North Meadow muster camps). |
| **Seasonal Sim** | `core/simulation/77-sim-*.js` | `settlements/kallpamarca/src/44-km-sim.js` (Double Dark craft hold closing charcoal/bloom yards while Northern Huaca vigil holds; Apu's Pasture Expedition Muster pitching transient North Meadow camps, licensing outbound highland harvesters, taxing smuggled Hill Talei iron, `SIM.ledger` `0.00` residual). |

## 2. Stages
- **K0–K1:** Plan + terrain bake (`bake_ground.py --check`).
- **K2:** `~2.8k` urban layout, Northern Huaca, Bench Hall, Pasture Gate, `2` honey vaults, `3` charcoal/bloom yards, `14` *qollqas*, spring/canal/terraces, `4` roads (`Guari`, `Umapampa`, `Tiguantin Viejo`, `Apu's Pasture`), `12` hamlets, `3` harvester camps, `2` toggleable muster camps.
- **K3:** `km_materials.gd`, `km_arch.gd`, `km_town.gd`, `km_host.gd`, `kallpamarca.gd/.tscn`, `2` hero stations.
- **K4:** `44-km-sim.js` + `test-km-sim.js` (`5/5 PASS`), `kallpamarca_test.gd`, and GPU Vulkan POI inspection.
