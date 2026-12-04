# Building destruction on the real kit buildings (Godot)

The owner, 2026-12-03: fire burning kit buildings down, buildings coming down in whole or in part, by an explosion or
a mech bursting through a wall. This session's module is `godot/krator/destruct/`. Its numbers are proposals for the
Sim master (`core/simulation/params/`), kept behind one table (`KDestructParams`) until they are adopted.

## 1. What a kit building is at run time (the survey)

- **The pack.** `godot/data/kits/<kit>.glb` + `<kit>.glb.json` (git-ignored; `tools/kit_pack.py --export-glb`).
  A prototype (`"<key>#<v>"`) is one node `<key>__v<v>` with **one mesh surface per material**. Its record
  holds `w d h`, `lighting` (`storeys`, `habY0`, `bounds`, `interiorBox`, `portals`: each door's `pos`, `hinge`,
  `yaw`, `w`, `h`, `doorKind`) and per surface `fam` (`canvas`, `wood`, `f_thatch`, `earth`, ...), `lib` (the
  library set: `roof.thatch`, `wood.beam`, `cloth.canvas.tent`, ...), `nonStructural`, and
  **`phases: [nFoot, nWall, nRoof]`**.
- **The index buffer of every surface is sorted in build order** (`KCITY.constructKeys`: footing, then frame and
  walls, then roof), which is how `KratorMultikitCity` slices a lot under construction. So the first `nFoot`
  triangles of a surface are its footing, the next `nWall` its walls and frame, the last `nRoof` its roof. **The
  pack already says which triangle is roof, wall or footing, and what it is made of.** Nothing has to be guessed
  from normals.
- **Placed.** `KratorMultikitCity.protos[pid]["surfaces"]` keeps each surface's arrays; a settlement draws its
  standing lots as `MultiMeshInstance3D` batches per (proto, surface), its constructing lots as sliced meshes. A
  building in a MultiMesh is one instance among many: it cannot char or break by itself.
- **Collision.** `build_plan` gives buildings none. Esper and Battered Isle add one `BoxShape3D` per lot in a shared
  `TownCollision` body (`es_town.build_colliders`; walk-in lots get wall rings, `bp_town._walk_in_colliders`);
  Skywatch gives each building its own `Body` with a trimesh (`sw_town_builder._spawn_jimjam_kit_piece`). The
  kits inspector does the same (trimesh, backface on).
- **Ids.** A lot's `id` (or `tag`) from the settlement's laid JSON; the MultiMesh instances carry none
  (`bp_town.burn_lot` finds them by position, scales them to 0.001 and draws a sooted 72% slice: the swap this
  plan reuses). Skywatch names each lot node by `lot_id` (`krator_piece_record` meta).
- **Material classes.** `KratorWeather.class_of(lib, fam)` (`krator/kweather.gd`) already maps a library family to
  stone, plaster, brick, wood, roof, thatch, paving, earth, metal, cloth, ...; the destruct table is keyed on those
  classes, so a new kit needs no new mapping.
- **Doors.** `KDoor` is static helpers; the moving doors are `KratorKitDoors` (`krator/kit_doors.gd`): each door
  portal a node with its leaves' colliders, re-posed as it opens. The audio events go there (section 5).
- **Today's destructibles.** `KBurnable` (one number, the whole shell slumps: the crater camp) and `KRuin`
  (storeys of floor pieces, weak pieces, blast integrity, a top-down collapse, rubble; the fight and `KNav` know
  it: `kparty_combat.add_ruin`, `KNav.bake` reads `pieces`, `ramps`, and `walls`/`columns` as BoxMesh obstacles).

## 2. The choice: pre-cut chunks from the pack, not runtime booleans

A building is cut into **chunks when it is first taken** (a bake at load; cached per prototype, so every copy of
a house shares one cut): each surface's triangles are split by phase (footing, wall, roof) and by a grid cell in
the building's own frame (walls: a plan cell along the wall x a storey band; roof: a plan cell). A chunk is one
`ArrayMesh` with one surface per material it holds, its id stable (`<proto>/<phase>/<cell>`), its bounds, area,
mass and material mix.

Why: the triangles are already labelled; a cut along whole triangles at load is deterministic, cheap (a few ms a
house) and needs no new content; a runtime boolean needs closed meshes (kit meshes are open shells) and costs a
frame. What it gives up: the break line follows the kit's triangles, not a crack; the chunk edges are open (no
inner faces). Close-up, a broken edge shows as a thin shell: the content gap list asks for jamb and rubble pieces.

A settlement keeps its MultiMesh batches. A building is **swapped to its chunked copy on its first hurt** (a blast
in reach, a ram, heat over its threshold), its MultiMesh instance zero-scaled. Cost stays where the damage is.

## 3. The model: `KDestructible` extends `KRuin`

So the fight, the crush signal and `KNav` take it as they take a ruin, with no change to them.

- **Chunks** (its own list): `{id, phase, mats: {class: share}, aabb (local), area, mass, hp, hp_max, fuel,
  burning, char, state: standing | falling | rubble, node, under: [ids], beside: [ids], allow}`.
- **Load paths.** A chunk is held by the chunks under it (bounds overlapping in plan, top within 0.35 m of its
  bottom) and by the chunks beside it. Support cost: from the ground through `under` free, each `beside` hop 1. A
  chunk stands while its cost is at most its **allowance**: the cost it had whole plus its material's span slack
  (stone 0, timber 1, ...). So a whole building always stands, and a chunk that loses what held it falls; a roof
  falls when its walls are gone, a wall over a hole stands if its material can span it. Enough loss brings the
  rest down by the same rule, no separate "whole" rule.
- **Nav.** Each standing wall chunk keeps a hidden BoxMesh proxy in `walls` (KNav's obstacles). A broken wall chunk
  drops its proxy: **a hole is a doorway** at the next bake. Fallen chunks raise a `rubble` record (KHazardSet:
  hard going) over what lies on the ground, one per building, regrown as pieces land.
- **Falling.** A broken chunk falls (KRuin's ballistic step: gravity, spin, a push away from the cause); a falling
  chunk landing hard emits `crushed(at, radius, damage)` from its mass and speed; where it lands it stays, darkened.
- **State by id.** `state_record()` -> `{id, proto, broken: [chunk ids], hp: {id: v}, char: {id: v}}`, and
  `apply_state(rec)` (broken chunks are rubble at once, no fall): a sim or a save holds a building's damage.

## 4. The causes (outcomes from inputs, never a per-building factor)

| cause | inputs | rule |
|---|---|---|
| blast | at, radius, force (kPa at the centre: KRuin's existing force numbers read as kPa) | pressure at a chunk `force (1 - d/r)^2`; hp lost `p / rupture_kpa[mat] x thick_ref / thick`; at 0 it breaks, flung from the blast |
| ram | body mass (kg), velocity (m/s), radius (m), at | energy `1/2 m v^2` meets the wall chunks in the body's path; each takes `break_j_m2[mat] x area`; while the energy lasts they break and the body goes on, slowed (`v' = sqrt(2 E_left / m)`); spent, it stops at the wall and what is left is damage |
| fire | KFireFX state under a chunk, a burning neighbour chunk, radiant heat from another building | a chunk of a burnable class ignites at heat over `ignite[mat]`; it burns its fuel (`fuel_s[mat]`) and its structure (`burn_hp[mat]`); a burning chunk heats its neighbours, so the thatch catches first, the timber frame after, stone only chars |
| load | a walker on a weak chunk (KRuin's rule) | as KRuin |

Mass from the chunk's area x the material's `thick` x `density`. A mech's or a creature's mass, where the pack
gives none, from its size (proposed: its box volume x a fill density); a host can pass the real one.

## 5. What is added, what is touched

- New: `krator/destruct/kdestruct_params.gd` (the material table, a switch: `KDestructParams.on`, and
  `adopt(dict)` for the Sim master's values), `kdestruct_cut.gd` (the bake: proto -> chunks, cached),
  `kdestructible.gd` (the model above), `kdestruct_world.gd` (steps every destructible, fire between buildings,
  the swap from a MultiMesh lot), `godot/destruct_yard.gd` (the test scene), `tests/destruct/*` (headless, each
  with a negative).
- Not touched: KHazardSet, KHazardLook (06's branch changes them), KFireFX, KRuin's behaviour (KDestructible
  overrides `damage`, `collapse`, `step`), KBurnable (it stays the whole-shell model for tents and the camp).
- Doors: the moving doors are `KratorKitDoors` already. It now sends the audio events: `door.opened` as a door leaves
  shut, `door.closed` as it comes to shut, to `rig["on_event"]` (a Callable(name, door id, world place)), nothing
  without one (`tests/destruct/door_events_test.gd`). The parts model reads the portals: a wall chunk's nav box is cut
  round its door. Owed: a door whose wall chunk breaks should fall with it (the rig and the building are apart today).
- Touched, additively: `kparty_combat._nav_path` counts a ruin's walls in its rebake key (a KRuin's never change, so
  nothing moves for one); `kit_doors.gd` the events above.

## 6. Order and proof

1. The cut, headless: a thatch-roofed timber house and a stone house cut; every triangle in exactly one chunk; the
   whole building stands; negatives (a chunk with no support falls; a stone lintel over a three-cell hole falls).
2. Fire: thatch before timber before stone; spread to a neighbour 6 m off, not to one 40 m off.
3. Blast and ram: a frag at 2 m breaks a wattle wall, not a stone one; a mech at 3.6 m/s through timber leaves a hole
   KNav paths through; a mech at walking pace into stone stops.
4. The yard: four real buildings (thatch-and-timber, stone, tent, mud brick), GPU shots on a lane: before, burning,
   collapsing, rubble; a blast hole; a mech through a wall.
5. Then one settlement (the Party Yard or Battered Isle) through the swap.

### Where it stands (2026-12-04)

Done: 1 to 4. `tests/destruct/destruct_test.gd` (24 checks, each cause with a negative) and
`tests/destruct/door_events_test.gd` (5) pass headless; the fire, hazard and nav tests pass unchanged. The yard's GPU
shots (`godot/destruct_yard.tscn`, the six of them: before, burning, collapsing, rubble, a blast hole, the centurion
through the mud house) were inspected; copies are in the coordinator's notes folder, `destruct-shots/`.

Learnt on the way (keep): a packed array read out of a Dictionary is a copy (the cut's buckets came out empty and its
vertex pool was copied on every split: an inner class whose methods append to their own members); a chunk's box
reaches past its cell (triangles go by centroid), so what bears on what is judged on the box clipped to its cell; a
rendered wall's structure is the wall under the render (`KDestructCut._backing`); radiant heat must not light a
tiled roof (`ign_heat`, the least heat a class catches from); a fast-forwarded scene with no frames shows every
landing's dust at once (`dust_on`).

Not yet: 5 (`KDestructWorld.swap_lot` is written, not run in a settlement); a fight test with a KDestructible through
`kparty_combat.add_ruin`; a door falling with its wall; debris that is walked on (fallen chunks have no collision,
only the rubble record).

## Proposed numbers (to the Sim master)

All in `kdestruct_params.gd` (`KDestructParams`, `STATUS := "proposed"`, the switch `KDestructParams.on`, `adopt(dict)`
for adopted values). Per material class (KratorWeather's):

| class | thick m | kg/m3 | rupture kPa | break J/m2 | slack | ign_heat | ign_s | fuel_s | burn /s |
|---|---|---|---|---|---|---|---|---|---|
| stone, paving | 0.4, 0.3 | 2300, 2200 | 120 | 30000 | 0 | never | | | |
| brick | 0.3 | 1900 | 90 | 15000 | 0 | never | | | |
| earth (mud brick, rammed) | 0.4 | 1700 | 60 | 10000 | 0 | never | | | |
| plaster, painted (a skin: stands on the wall's backing class) | 0.15 | 1400 | 40 | 5000 | 0 | never | | | |
| wood | 0.1 | 600 | 25 | 4000 | 1 | 0.35 | 12 | 90 | 0.02 |
| furniture | 0.05 | 600 | 15 | 1500 | 1 | 0.3 | 8 | 60 | 0.03 |
| plain (no family named) | 0.1 | 900 | 30 | 5000 | 1 | 0.4 | 20 | 60 | 0.015 |
| roof (tile or slate on battens) | 0.08 | 1200 | 15 | 2500 | 1 | 0.7 | 20 | 70 | 0.012 |
| thatch | 0.25 | 150 | 8 | 500 | 1 | 0.15 | 2 | 35 | 0.05 |
| cloth (canvas, hide, felt) | 0.005 | 600 | 3 | 100 | 0 | 0.1 | 1 | 15 | 0.12 |
| metal | 0.01 | 7800 | 200 | 40000 | 2 | never | | | |
| glazed (glass, glazed tile) | 0.01 | 2500 | 4 | 300 | 0 | never | | | |

Fire: a burning chunk heats what touches it 0.6; radiant 0.6 x (1 - d/14 m)^2 to other buildings (KBurnable's 14 m);
a burning ground cell 1.0 and a smouldering one 0.25 to a chunk whose foot is within 2 m of the ground; out of the heat
a chunk cools 0.1 a second. A body with no mass: its box x 450 kg/m3 (the centurion, 4 x 7 x 4.2 m: 52.7 t). Crush on
landing: 0.5 x sqrt(mass x speed). Blast force is read as kPa at the centre: kparty_combat's mine numbers (frag 70,
incendiary 55, stun 15, cryo 20) stay as they are.

What they give (the headless test, `tests/destruct/destruct_test.gd`): a frag 2 m off a timber wall breaks 14 chunks
and none of a stone one; a 400 kPa charge holes the stone house's ground floor and the wall over it falls; a 10 t walker
at 3.6 m/s goes through a timber wall at 3.3 m/s, and at 2.2 m/s stops at stone; a thatch roof burns through at 20 s,
its timber at 70 s, a canvas tent 6 m off catches in 5 s, the stone house beside it chars and stands; the 52.7 t
centurion at a run goes through the mud house, which loses 28 of its 36 chunks.

## Content gaps

- Open-shell broken edges. A chunk is a piece of the kit's shell, so where it breaks off you see into the wall: there
  is no thickness and no inside face. The owner picks one of two fixes:
  - (a) Caps generated at cut time. KDestructCut closes each chunk's cut boundary with a slab as thick as its
    class's `thick`, rough-edged, in the chunk's own material. This costs no content and works for every kit, but
    every break looks alike.
  - (b) Authored fracture pieces. Per culture: jambs, splintered beam ends and broken brick courses, placed along the
    open edge. These look better but are content to make.
  (a) first and (b) as an upgrade is possible.
- Rubble heaps per culture (brick, stone, mud, timber), to stand in for the fallen chunks once they settle.
- Dust and debris particles beyond KCombatFx's puffs; fire, crack, crash and dust cues for the audio session.
