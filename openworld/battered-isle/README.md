# Battered Isle (open-world region, Godot-native)

The far land round Bè-tõ-pò (`settlements/battered-port`, site `sbattered1` at 5.1 px 435,259): the scale model's heights at
its 2 km cells over Battered Isle (biome polygon `rmwetgzft4x9d`), the tidal sound and the Shroudhills / Tsunami Coast shore
east of it. No HTML step and no cut: the region is data for Esper's ground module (`godot/esper/es_ground.gd`), as the eastern
highlands' is for Guari (`settlements/battered-port/PLAN-GODOT.md` section 1; `openworld/SITES.json` region `battered-isle`).

| What | Command | Writes |
|---|---|---|
| the far land | `python openworld/battered-isle/tools/export_godot.py` | `godot/data/battered-isle/` (`height.f32`, `height.png`, `water.png`, `wlevel.png`, `temp.png`, `rain.png`, `inside.png`, `meta.json`) |
| the site's ground | `python settlements/battered-port/tools/bake_ground.py` | `godot/data/battered-port/` (`ground.json`, `near/mid/wide.bin`, `*_wet.bin`, `*_clim.bin`) |
| the ground layers | `python godot/tools/pack_ground_layers.py --set batteredisle` | `godot/data/ground_layers/batteredisle/` |
| the test | `node settlements/battered-port/tests/test-bp-ground.js` | |

Both Python scripts take `--check` (bake again in memory, fail if the written files differ). The site's ground reads the
region's `height.f32` as its far ring (`ground.json` `region`, `far`); bake the region first when the model moves.

The box is px 395..530 x 200..305 (270 x 210 km): the pin's 80 km far ring fits inside it west, north and south. The sea is
the model's water at 0 m; the site's ground carries it as one still water over the far ring (`ground.json` `lakes`: `bp.sea`).
