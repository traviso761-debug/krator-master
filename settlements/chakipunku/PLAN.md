# Chakipunku (*Chaki Punku*) — Eastern Lee-Slope Oasis & Dasri Salt-Fair Gate (plan)

Status: **Stage C0–C1 in progress** for **Chakipunku** (`id: sguarichak1`, `T4` *Chaki Punku* Bench seat, `px = 1170, 867`, datum `~2,366 m`), Tiguantin's eastern lee-slope oasis town (`~1,300` permanent urban residents across Salt-Fair Plaza, Bench & Weigh-House, Oasis Spring-House & Terraces, East-Gate Dasri Caravan Serai, and `4` downwind Saltpeter Nitre-Evaporator Yards + `9` lee-slope `KHAMLET` Guari hamlets + `2` saltpeter/thorn-gum camps + `2` live-toggleable **Dasri Autumn Salt-Fair** camps, `4` roads out, `CkHost` minimap & `[F]` Fair toggle, `3` mounted hero stations, and Stage C4 seasonal salt-fair sim).

Located **`174 km` ESE of Guari** (`1095, 911`) and **`139 km` NNW of the Dasri `W4` Oasis** (`1184, 935`), Chakipunku sits on a sheltered spring-fed alluvial fan (`Cfa 486 mm`) carved out of the arid `BSk/BWk` (`141 mm`) eastern escarpment (`saltpeter 180.5`, `iron 59.5`, `turquoise 7.0`). Because `Tiguantin` lacks domestic rock halite, **Dasri camel caravans** climb here every autumn to exchange desert pan-salt, dried dates, and hides for Guari *frostoat*/*chuno*, refined saltpeter, forged iron hardware, and warm *cushion-wool* saddle-blankets outside Izani customs at Talia.

---

## 1. Site & Core Adoption

| Layer | Reused / Shared Module | Chakipunku Implementation |
|---|---|---|
| **Terrain Bake** | `settlements/guari/tools/bake_ground.py` | Thin wrapper `settlements/chakipunku/tools/bake_ground.py` at `(1170.0, 867.0)`, `datum = (2100.0, 2650.0)`, `ZONE_R = 480.0 m`, `+10 m` central oasis-fan crown, `spring = True`, `lakes = True` -> `godot/data/chakipunku/`. |
| **Scene & Ground** | `godot/guari.gd` / `esper/es_ground.gd` | `godot/chakipunku.tscn` + `godot/chakipunku.gd` (`extends "res://guari.gd"`), `cloud_deck_m = 1500.0` (clear below `2,366 m` seat), `_settlement_polity_id() -> "guari"`, `KratorHeroStationRig` (`dasri_saqiya_salt_rake_rig`, `dasri_copper_mezcal_alembic_rig`, `guari_backstrap_loom_station`). |
| **Architecture & Kit** | `godot/krator/kbuild.gd` + `godot/guari/gu_arch.gd` + `ck_materials.gd` | Reuses Guari builders (`cancha`, `hall`, `qollqa`, `shrine`, `spring_house`, `terraces`, `canal`) plus custom volumetric builders (`ck_salt_huaca`, `ck_dasri_serai`, `ck_nitre_yard`, `ck_dasri_tent`) in `godot/chakipunku/ck_arch.gd`. |
| **Town & Country** | `core/city` (`KCITY`) + `core/world` (`ROADS`) + `core/hamlet` (`21-hamlet-guari.js`) + `core/camp` | `settlements/chakipunku/src/40-ck-town.js` + `42-ck-country.js` -> `bake_chakipunku.js` -> `godot/data/chakipunku/chakipunku-laid.json` (`4` roads out, `9` hamlets `<= 500` each, `2` saltpeter/gum camps, `2` live-toggleable Dasri Autumn Salt-Fair camps). |
| **Seasonal Sim** | `core/simulation/77-sim-*.js` | `settlements/chakipunku/src/44-ck-sim.js` (`~85 t` pan-salt, `~22 t` dates, `~14 t` hides bartered at the `30 d` Autumn Dasri Salt Fair outside Izani customs; `double-dark` highland-only taboo pauses Guari nitre/loom craft while `ck.serai.dasri` stays open; `SIM.ledger` `0.00` residual). |

## 2. Urban Precincts (`~1,300` Permanent)
1. **Salt-Fair Plaza & *Chaki Punku* Bench (`ck.huaca.salt`, `ck.hall.bench`, `ck.guild.weighers`):** Sun-bleached carbonate limestone two-tier salt-tribute *huaca*, Eastern Bench Hall (*Chaki Punku*), and Salt & Wool Weigh-House.
2. **Oasis Spring-House & Irrigated *Emmer*/Pistachio Terraces (`ck.spring`, terraced canals):** Contact spring feeding stone cisterns and contour green terraces on the sheltered western fan.
3. **East-Gate Dasri Caravan Serai (`ck.serai.dasri`):** Walled east-rim caravan compound with camel arcades, watering trough, stacked pan-salt blocks, and mounted `dasri_copper_mezcal_alembic_rig`.
4. **Lee-Rim Saltpeter Nitre-Vats (`ck.nitre.0..3`) & *Qollqas* (`12`):** Four terraced drystone leaching/evaporator basins + `dasri_saqiya_salt_rake_rig` + `12` north-rise *qollqa* granaries/salt-stores.
5. **East Maidan Dasri Salt-Fair Camps (`ck.fair_camp.0..1`, `[F]` / `--fair=1`):** Striped nomad *beit sha'ar* goat-hair pavilions (`ck_dasri_tent`) pitched outside the East Gate during the autumn fair.

## 3. Stages
- **C0–C1:** Plan + terrain bake (`bake_ground.py --check`).
- **C2:** `~1.3k` town, Salt Huaca, Bench Hall, Weigh-House, Dasri Serai, 4 nitre yards, 12 *qollqas*, canals/terraces, 4 roads (`Guari`, `Umapampa`, `Dasri Nomad Country`, `Dasri W4 Oasis`), 9 hamlets, 2 saltpeter/gum camps, 2 toggleable Dasri fair camps.
- **C3:** `ck_materials.gd`, `ck_arch.gd`, `ck_town.gd`, `ck_host.gd`, `chakipunku.gd/.tscn`, 3 hero stations.
- **C4:** `44-ck-sim.js` + `test-ck-sim.js` (`5/5 PASS`), `chakipunku_test.gd`, and GPU Vulkan POI inspection.
