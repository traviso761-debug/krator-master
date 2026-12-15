# Catch-Bowl Twins in the Xanadu open world: status (2026-12-15)

Branch `claude/catchbowl-openworld`, worktree `.claude/worktrees/xenodochial-poincare-0b255b` (unpushed).

## What is in it

- `openworld/xanadu-sphere/tools/bake_biome_mask.py`: the Twins' and the Catch's station drawn points; `--inverse` bakes
  `twins.inv.f32` (drawn -> 5.1 px; round trip 0.000 m). Baked `godot/data/xanadu-sphere/biomes/twins.*`, `the_catch.*`.
- `godot/xanadu/xa_twins.gd`: catch_bowl_relief built as catch_bowl_test section 27 builds it, carried through the
  inverse map. **The drawn offset** (1:20): the relief split on its own 500 m grid, its broad part (three 11-cell box
  blurs, about 2.7 km sigma, weighted by the relief's keep) at the drawn world's height scale (/ sqrt(20)), its detail
  (the ridges, spurs, crags) at the ground's own (/ 20, its real slopes). The whole relief / sqrt(20) stood the 2.3 km
  ridges up as needles 4.5 times steeper than they are (the first RTX shots).
- `godot/krator/xa_region_ground.gd`: `set_twins`; the offset goes first in `_carve_h_world`, gated in `_carve_box`;
  `site_keeps` (circles `dam_keep` returns, so the open world's plants and grass keep off a station's own pond).
- `godot/xanadu/xa_twins_sites.gd`: the 21 stations by their own builders (TwStationLook, CtStationLook) on a region
  sampler; the page ground laid by add_shape for the four stations whose builders place at absolute heights (exact_y);
  the Red Cistern's lava pond kept clear of the open world's plants (`POND_KEEP`).
- `godot/esper/es_ground.gdshader` twr_*: banded basalt range faces, the bands' phase broken at 2 km and 60 m and their
  weight varied at 25 m (one 2 km phase drew every drawn hill in even stripes). `godot/xanadu_open.gd` wires it all
  (`--no-twins-relief`, `--no-twins-sites`, `--twins-only=`).
- `godot/tests/xanadu_twins_test.gd`: negative-paired audit (each station's 5.1 point; the ground takes the offset; the
  cones' offset is catch_bowl_relief's broad height / sqrt(20); no needles past 70 degrees; Route B and the north arch kept
  at the model's height, Route A's stops on the raised range over tube A1 with their pages' ground laid; every element
  seated by its builder's own rule; the Tally Hall and the First Breath's skylight ladder under the ground, in the tube).
- `godot/tests/xanadu_twins_shots.gd`: RTX shots of the range, both cones and every station, eyes set from the drawn
  ground. `--only=`, `--no-grass`; about 7 GB private for all 24 views with grass, so run it in parts.

## Results

- Perf (`tests/xanadu_open_perf.gd --drawn`, RTX 5060): 8 of 15 stop-hours at >= 50 fps with the Twins off
  (`--no-twins-relief --no-twins-sites`) and on; draws and prims identical at every stop, frame times within noise. The
  gate's failures (city_block, water_ground, forest_edge by day) are there before this change.
- The relief builds in 11-18 s (metrics `twins_relief`), the stations in about 70 s (`twins_sites`).

## Known issues (follow-ups)

- A page ground (the four exact_y stations: choke portal, first breath, Tally Hall, Red Cistern) is the page's own 1:1
  metres in a 1:20 world: its eased band (60-65 m) bridges tens of metres to the relieved ground round it, and from 2 km
  the bands read as banded scars in the forest.
- The Tally Hall is inside tube A1, which no builder draws in the open world: its pieces stand under the ground, unseen.
  A view of it needs the tube (KCAVERN) laid from its page.
- Set pieces on the drawn world's steep slopes stand on tall plinths (the builder's 2026-12-14 seat rule): Kolli, Erebus.
- The test hangs on quit after printing its summary (the same exit hang as xanadu_sward_speed_test): stop it by PID.
