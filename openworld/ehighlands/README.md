# openworld/ehighlands: Eastern Highlands Plateau (`e highlands`)

1:1 open-world cut of the Eastern Highlands polygon (`e highlands`, `rmvkaq9fftvpp`) from Scale Model 5.1, built on `core/world` + `biomes/ehighlands` (`EHIGH`) and exported to Godot (`godot/data/ehighlands-world/`).

## Build & Export

- Cut from scale model: `python tools/scale-model/cut_site.py ehighlands`
- Build 1:1 web page: `python tools/build.py openworld/ehighlands`
- Export Godot open-world data (heights, water, masks, Ancient highways, trail pieces & apachetas, MR-0 megaliths, eye-stones & ley lines): `python openworld/ehighlands/tools/export_godot.py`
- Export Highlands economic simulation (`ehighlands_sim.json`): `node core/region/tools/export-ehighlands.js`

## Included Settlements (11)

- **Guari Confederation (6):** Guari, Tiguantin Viejo, Qoripata, Umapampa, Kallpamarca, Chakipunku
- **Hill Talei Clans (5):** Airuna, Samarfera, Nurzkeita, Uintarfera, Furtxa
