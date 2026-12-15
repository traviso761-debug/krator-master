# Catch-Bowl Twins in the Xanadu open world: status (2026-12-15)

Branch `claude/catchbowl-openworld`, worktree `.claude/worktrees/xenodochial-poincare-0b255b`, commit 56f4a6c76 (WIP, unpushed).

Written, NOT yet compiled or run: for over two hours the machine never met the Godot rule (>= 2 GB free, <= 1 other
Godot job); it had 3-8 other Godot jobs and 0.3-1.1 GB free.

What is in it:
- `openworld/xanadu-sphere/tools/bake_biome_mask.py`: Twins and Catch station drawn points; `--inverse` bakes
  `twins.inv.f32` (drawn -> 5.1 px; round trip 0.000 m). Baked `godot/data/xanadu-sphere/biomes/twins.*`, `the_catch.*`.
- `godot/xanadu/xa_twins.gd`: catch_bowl_relief built as catch_bowl_test section 27 builds it; `offset_at` = relief / sqrt(20).
- `godot/krator/xa_region_ground.gd`: `set_twins`; the offset goes first in `_carve_h_world`, gated in `_carve_box`.
- `godot/xanadu/xa_twins_sites.gd`: 21 stations by their own builders (TwStationLook, CtStationLook) on a region sampler;
  page ground laid by add_shape for the four stations with exact_y.
- `godot/esper/es_ground.gdshader` twr_*: banded basalt range faces. `godot/xanadu_open.gd` wires it all (--no-twins-relief,
  --no-twins-sites, --twins-only=).
- `godot/tests/xanadu_twins_test.gd`: negative-paired audit.

Still to do, in order:
1. `godot --headless --path godot --import`, then
   `godot --headless --path godot --script res://tests/xanadu_twins_test.gd '--' --drawn --no-grass`; fix compile errors;
   note the relief's build ms (metrics twins_relief) and offset_texture's cost.
2. Check the Tally Hall (inside the page's tube A1, which the builder does not draw) and the Red Cistern's lava pond
   against the laid page ground; exempt the Tally Hall from the seat check with a note if it is buried.
3. `tests/xanadu_open_perf.gd` on the RTX lane before and after (`--no-twins-relief --no-twins-sites` as the before).
4. RTX shots (`harness.py lock --lane rtx -- godot --path godot res://xanadu_open.tscn -- --drawn --start=x,z
   --shot-batch=<json eye/at/wait/out>`) of the range, both cones and each station; inspect them.
