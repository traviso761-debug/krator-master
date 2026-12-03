# Plan: Eastern Highlands Open-World Polygon (`openworld/ehighlands`)

1. Cut `e highlands` (`rmvkaq9fftvpp`) via `tools/scale-model/cut_site.py ehighlands` into `openworld/ehighlands/data/region.json` covering all 11 settlements (6 Guari, 5 Hill Talei).
2. Wire `biomes/ehighlands` (`EHIGH`) into `core/world` with cold puna, bog, scree, cloud-forest, and subalpine zonation toward the Giant (`az 66`).
3. Export Godot rasters + metadata (`openworld/ehighlands/tools/export_godot.py`) to `godot/data/ehighlands-world/`:
   - `height.png`, `wlevel.png`, `water.png`, `geology.png`, `temp.png`, `rain.png`, `inside.png`, `polygons.png`
   - Ancient highways clipped from `openworld/network-proposal/net51.json` & `openworld/roads-supplement-gemini.json`
   - Least-cost highland trail segments & ridge-crest apacheta cairns connecting all 11 settlements & `Apu's Pasture`
   - All 26 `MR-0` megaliths, 3 wayside Eye-Stones, `LEY-1`/`LEY-2`/`LEY-3` chords, and 15 `MR-0` spurs from `openworld/ley_lines_scope.json`
   - Coupled with `godot/data/ehighlands-world/ehighlands_sim.json` (11 settlements, 4 gates, 17 goods, 21 caravan routes).
