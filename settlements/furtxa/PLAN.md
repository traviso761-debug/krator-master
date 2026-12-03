# Furtxa ("The Forge") — Hill Talei Crest Iron Works, Cyclopean *Nuraghe* & *Tumak* Approach (plan)

Status: **Stages F0–F4** for **Furtxa** (`id: stalei000005`, `px = 1038, 1024`, datum `~3,652 m`, peak upland iron ore `180/255`, `~628 mm`, `tm = +5.0 °C`), the Hill Talei crest iron-works village (`~300–350` permanent ironworkers & tower guards across `baserri` & `txabola` dwellings, commanding cyclopean *nuraghe*, `4` crest `wind_bloomery` shaft furnaces, `2` stream-leat `burdinola` waterwheel forges, *Meri* way-shrine, *Tumak* painted sandstone cliff-tomb spur toward `1030, 1027`, `6` iron-tally/ore/charcoal `store`s, `2` *Estunerrina* circles, `4` *Uriurestuna* stelae, and `2` Megalith sets + `4` upland `KHAMLET` mining/ranch hamlets + `2` charcoal/ore camps + `3` drove roads out to `Airuna`, `Tumak`, and `Samarfera`).

Every iron ingot smelted here is subject to the Empire's tally at `Airuna` / `Nurzkeita` (`iron sealed to outsiders`), while surplus blooms slip north down night mule paths to the Guari (`Tiguantin`).

---

## 1. Site & Core Adoption
- **Ground:** `settlements/furtxa/tools/bake_ground.py` wrapping `settlements/guari/tools/bake_ground.py` at `(1038.0, 1024.0)`, `ZONE_R = 440.0 m`, `datum = (3350.0, 3950.0)`, `zone_grade = 0.16`, Hill Talei iron-ore & bedded sandstone palette -> `godot/data/furtxa/`.
- **Scene:** `godot/furtxa.gd` (`extends "res://airuna.gd"`) + `godot/furtxa.tscn`, overriding `_mount_ht_hero_stations()` to place `htalei_burdinola_forge_station` and `htalei_txalaparta_station` beside Furtxa's main forge yard & Nuraghe plaza.
- **Sim:** `settlements/furtxa/src/44-fx-sim.js` (`5/5 PASS`, Izani 30-day tally closure vs covert Guari iron smelting, `SIM.ledger` `0.00` residual).
