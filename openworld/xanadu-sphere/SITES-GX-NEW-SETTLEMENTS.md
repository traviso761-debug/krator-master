# The GX wave's new settlements: ready to place (2026-12-21)

Session 3 of the Greater Xanadu wave (branch `claude/gx-new-settlements-a899ee`) built five settlements as Godot scenes.
Session 1 (`claude/gx-bowl-se-2b023f`) owns the open world's SE expansion and its pin list
(`PLAN-SE-EXPANSION.md`). It had no commits past main when this was written, so no site is placed in
`godot/xanadu_open.gd` yet. Each site is ready to place: its ground is baked in its own frame, and its records are laid
on that ground.

## The frame every site uses

- **Origin.** Each site's `godot/data/<site>/ground.json` gives `px`, the scale-model pixel at its origin (2,000 m a
  pixel; `m_per_px`).
- **Axes.** x is east, z is south, in metres. Eidolon's frame is turned by `yaw_deg`.
- **Heights.** `datum_m` is the height of the site's level ground above sea level.
- **Grids.** The near grid is 4 m cells over ±2,400 m, the mid grid 32 m cells over ±9,600 m; both are float32le.
- **Placing a site.** Put the frame's origin at `px`, turned by `yaw_deg` about the vertical. Then either take the site's
  near grid as the ground within its pad, or seat the records (`<site>-laid.json`: every lot has x, z, y) on the open
  world's own ground and dig the site's cuts with `add_basin`.

## The sites

| Site | Scene | px | yaw | datum | What it needs from the region |
|---|---|---|---|---|---|
| Jabal (15,000) | `godot/jabal.tscn` | 1224.665, 1150.75 | 0 | -1,161.6 m | its rise, its two rivers and the levee (ground.json `rise`, `rivers`); the Hmm bridge's deck at `bridge.y` |
| Eidolon (10,078) | `godot/eidolon.tscn` | 1016.0, 1058.0 | 24° | 2,119.0 m | the pad (±620 × ±560 m), the Citadel's pit (half 114 m, floor 2,091.2 m), the King's Trench |
| Ruinsgate (450) | `godot/ruinsgate.tscn` | 970.0, 1186.0 | 0 | 1,711.0 m | the bench (x -280 to 420, z ±260; cut and fill balanced), the Arckibuz pit and its rain lake at 1,686.05 m, the megalith overlook at (4000, -4000) |
| W5, Wadi Winda (450) | `godot/wadi_winda.tscn` | 1176.06, 1039.69 | 0 | 165.4 m | the terrace (r 220 m) over the Winda Riba (r267), the leat from its weir 2.4 km upstream (`streams_lines`) |
| Upsprings (380) | `godot/upsprings.tscn` | 1280.0, 1106.0 | 0 | 1,184.5 m | the bench (r 240 m, graded at 40 % of the fan's 11 % fall), the spring's pool and its runnel (`spring`, `runnel`) |

**Where the pins moved:**
- Ruinsgate, Eidolon and Jabal sit on their pins.
- W5's well-head is 8.1 km west and 4.6 km south of its map pin (ground.json `pin_m`). The bake picked the river
  terrace; see `settlements/wadi-winda/PLAN.md`.
- Upsprings stays on its pin: the fan is equally steep for 3 km round it.

**No sim layer.** None of the five has one (the wave's brief). Their roads are in each ground.json `tracks`, as
least-cost tracks on the mid grid out to ±9 km. When the region's own roads arrive, those tracks give the join points.

## Placed (2026-12-23)

All five are mounted in the open world by `godot/xanadu/xa_placed_sites_mount.gd`. Where each stands, what was left out and why:
`PLAN-SE-EXPANSION.md` section 8, "The five new settlements".
