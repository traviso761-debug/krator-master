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
python tools/vehicles_pack.py --export-glb catalog-props --variants 4 --out godot/data/theodiga/props --only <the bake's keys, comma-separated>
```
```powershell
$env:KRATOR_GL='gpu'; python tools/harness.py lock --lane rtx '--' python tools/harness.py export kits/ancients/dist/theodiga-today.html --out godot/data/theodiga/dam --query '?thworld=1' --box=330,-760,1970,660 --sections items,buckets,materials,textures,water --inject core/export/10-core-export-scene.js --inject openworld/xanadu-sphere/tools/theodiga-export.js --before '(async()=>{await new Promise(r=>setTimeout(r,3000));return window._thExport;})()'
```

Tests: `node settlements/theodiga/world/test-th-arc-world.js` (the plan at 0.7 and the bake), Godot
`res://tests/xa_theodiga_test.gd` (drawn, furnished, walked: doors, ways out, walls, stairs) and
`res://tests/xanadu_dam_test.gd` (the ruin on the ground).

## Not done yet

- The town re-laid on the east bench and the terrace (waits on xs01's terrace cut), the descent, and the mount from the
  town table (the old seat `s4zvgepuru` is now under the reservoir).
- The gallery's six units without a core have no stair: they are reached by their own doors at each level.
