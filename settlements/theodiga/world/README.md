# Theodiga at its real site (the Godot port)

The dam arcology at its real place in the Ālph's gorge, on the Xanadu sphere (`openworld/xanadu-sphere`, xs01's ground).
Owner's rulings (2026-12-08): the town goes on the **east bench plus a terrace at crest level** (option A+, the notes folder's
`theodiga-town-sites.md`); the dam stands at **0.7** of the page (xs01's `DAM_S`) with **full-size storeys** inside it,
so there are fewer storeys.

## The pieces

| What | Made by | Drawn by |
|---|---|---|
| The ruin and the Dome today, without the clergy's levels or the town | `kits/ancients/dist/theodiga-today.html?thworld=1` (`TH_WORLD` in `targets/theodiga-today/89z-rows.js`; `77-dam.js` and `8zz1-th-arc-host.js` skip their parts), exported to `godot/data/theodiga/dam` (below) | `godot/xanadu/xa_dam.gd` at `DAM_S` |
| The clergy's levels: floors, partitions, shell, roofs, stairs | `bake_arc.py` → `godot/data/theodiga/theodiga-arc.json` | `godot/xanadu/xa_theodiga.gd`, beside the ruin, at scale 1 |
| Their furniture (6,673 pieces, 164 kinds) | the same bake (`AI.furnishPlan`, culture xanadu) | `XaFurnish.draw` with its own subset pack `godot/data/theodiga/props` |
| The ground over the east bench, in the dam frame (4 m, int16 dm) | `godot/tools/theodiga_town_ground.gd` → `godot/data/theodiga/town-ground.json/.bin` | read by the bake and the drawer |
| Today's town (423 lots, 3,941 people on the 1:20 ground) on the east bench | `lay_town.js` → `godot/data/theodiga/town-laid.json` (`src/40-th-town.js` unchanged, set down at (1260, −40) turned −35° on the 1:20 ground) | `godot/xanadu/xa_theodiga_town.gd` (on `esper/es_town.gd`: the scrap Xanadu set and Qiblai through `KratorMultikitCity`), mounted by `xa_theodiga_mount.gd` |

**The town.** The page's `TH_TOWN.make` runs in its own frame on the bench's ground, fed through a rigid placement, so the
page's design (the kora, the quarters, the farms beyond it) is kept whole and every lot stands on the drawn ground. The
placement was chosen by `lay_town.js --search-census`, by the census the laid town keeps (a land-only score lost the
salvagers to a gully). The mount reads `mount_r` and `drop_r` from the town table's entry and builds the town on a worker,
adding it whole; a shot job with `"dam_frame": true` (eye and at in this frame) builds it at once.

**One plan.** `theodiga_blueprint.py --export --scale 0.7` writes `world/43-th-arc-program-s0.7.js` from the same
`arc_units()` the page uses (`--export` alone still writes `src/43-th-arc-program.js` byte for byte). Every extent is
scaled by S. Each storeyed unit's band (n × pitch × S) is refilled with full-size storeys: `n = floor(band / 3.6)`. That
gives crest A 3 × 3.85 m, crest B 3 × 3.73, gallery 3 × 4.2, fin heads 7 × 4.0, and the Dome's rooms 1. Because each band is
kept, the ruin's exterior at 0.7 and the world's interiors agree. `src/43-th-arc.js` reads `TH_ARC_FRAME` (bow, half-span)
when the program sets it.

**Stairs.** The plates keep none (`kits/ancients-interiors` KNOWN_ISSUES). `bake_arc.js` puts a scissor flight in every
core below a top storey: 162 flights, 0.19 m risers, 0.26 m treads, 1.1 m wide. Successive storeys alternate between two
strips at the back of the core. The floor above is opened over the flight alone. In Godot the steps are drawn as tread
blocks and walked on a ramp box, because a `CharacterBody3D` does not step up risers on its own. On the gallery's ends the
core's back is a chord that the curved outline bows inside of, so the strips are inset until the flight lies inside the
outline.

## Commands (from the worktree root)

```powershell
python settlements/theodiga/theodiga_blueprint.py --export --scale 0.7
```
```powershell
python settlements/theodiga/world/bake_arc.py
```
```powershell
& $godot --headless --path godot --script res://tools/theodiga_town_ground.gd '--' --drawn --no-flora --no-grass --no-life --no-dam-town
```
```powershell
node settlements/theodiga/world/lay_town.js
```
```powershell
python tools/vehicles_pack.py --export-glb catalog-props --variants 4 --out godot/data/theodiga/props --only <the bake's keys, comma-separated>
```
```powershell
$env:KRATOR_GL='gpu'; python tools/harness.py lock --lane rtx '--' python tools/harness.py export kits/ancients/dist/theodiga-today.html --out godot/data/theodiga/dam --query '?thworld=1' --box=330,-760,1970,660 --sections items,buckets,materials,textures,water --inject core/export/10-core-export-scene.js --inject openworld/xanadu-sphere/tools/theodiga-export.js --before '(async()=>{await new Promise(r=>setTimeout(r,3000));return window._thExport;})()'
```

Tests: `node settlements/theodiga/world/test-th-arc-world.js` (the plan at 0.7 and the bake), Godot
`res://tests/xa_theodiga_test.gd` (drawn, furnished, walked: doors, ways out, walls, stairs) and
`res://tests/xanadu_dam_test.gd` (the ruin on the ground, the levels in it, the town's ground and mount; run it with
`'--' --drawn --no-flora --no-grass --no-life`); the town: `node settlements/theodiga/world/test-th-town-world.js` (the laid
records) and `res://tests/xa_theodiga_town_test.gd` (drawn from the kits, seated, collided, walked).

## When the sphere's ground changes (a new bake, a new foot or lake, a new scale)

The town is laid on the ground, so it is re-laid with the ground. In order: rebake the ground (the command above, with
`--no-dam-town`, or the exit hangs), then `node settlements/theodiga/world/lay_town.js --search-census` and set `PLACE` to a
placement that keeps every quarter within 35%, then `lay_town.js` and `test-th-town-world.js`, then the Godot tests. The
dam, the levels and the crest terrace are in the dam's frame (the foot, the axis, the river's way), so they follow the dam;
check the terrace's floor and ease in `xanadu_dam_test`. The terrace's u and w bounds are page metres x DAM_S and hold while
DAM_S does.

**The corridor trails read the laid town** (xs01's `bake_corridor.theodiga_arrival`, 2026-12-09). They arrive at the outer
kora's point nearest Gate Square's middle, and keep off the lots. Keep these stable in `town-laid.json`:
- the landmark ids `th.town.square`, `th.town.head.silt` and `th.town.head.salvage`;
- the way tagged `the outer kora`;
- the lots' `x`, `z`, `w`, `d` and `ry` fields.

After a re-lay, ask the sphere's terrain session (xs01) for a new drawn bake, so the trails meet the new gate.

**Since 2026-12-27 the trails' lines are kept** (`openworld/xanadu-sphere/trails.json`) and do not follow the town by themselves. They meet
at the Silt Road's head (`th.town.head.silt`), up on the plateau: Gate Square has lain 300 m under its rim since the town was laid again on
2026-12-17. After a re-lay, lay their ends again: `openworld/xanadu-sphere/tools/lay_trail_lines.py`, its header.

## Not done yet

- The crest terrace is cut (`xa_region_ground.gd` `set_theodiga_terrace`); Gate Square, the Warden's House and the hostels are
  not yet moved onto it (moving Gate Square moves the trails' arrival: rebake the corridors with it). The descent from the bench, the salvage yards and silt fields on the gorge
  floor, and the table entry's seat (`../KNOWN_ISSUES.md`, "The Godot port").
- The gallery's six units without a core have no stair: they are reached by their own doors at each level.
