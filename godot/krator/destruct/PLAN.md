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
| blast | at, radius, force (kPa at the centre: KRuin's existing force numbers read as kPa) | pressure at a chunk `force (1 - d/r)^2`; hp lost `p / rupture_kpa[mat] x thick_ref / thick`; at 0 it breaks, flung from the blast; behind masonry that holds, a tenth of it (`LEE`; a window or door lets it in) |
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
rendered wall's structure is the wall under the render (`KDestructCut._backing`; since 2026-12-22 judged on what lies
beside the render when wood or metal is the largest class: a kit's floors and stairs had turned stone houses to wood); radiant heat must not light a
tiled roof (`ign_heat`, the least heat a class catches from); a fast-forwarded scene with no frames shows every
landing's dust at once (`dust_on`).

Then (2026-12-04, the coordinator's four):
- **5, a settlement through the swap: the Party Yard.**
  - `party_yard.gd houses()` sets out three kit houses as a settlement's lots: islanders shelter, Yuni mud house,
    Highland stone house. It uses `KratorMultikitCity.build_plan`, so they are MultiMesh batches, and
    `KDestructWorld.swap_lot` turns each into a KDestructible. Each is given to the fight by `add_ruin`, and their kit
    doors go in a KratorKitDoors rig.
  - `--demo=houses`: raiders come in round them; an incendiary sets the shelter burning, and a frag goes off at the mud
    house.
  - GPU shots at 14 s and 70 s, inspected: the shelter burns, and by 70 s its thatch and walls lie flat round the
    standing frame. The mud house holds against a frag, as the test says earth does.
- **The fight test: `tests/destruct/destruct_fight_test.gd`.**
  - The houses are in the fight as ruins, and a raider comes in round their walls, never through them.
  - The fight's own frag breaks the timber wall; the same frag breaks no masonry of the stone house.
  - An incendiary's burning ground lights the shelter; one 25 m off lights nothing.
  - The mud house, pushed over, crushes Kiri against it.
  - A fighter stands on its debris.
  - For the incendiary: a hazard's burn dose now heats the chunks at its foot (`FIRE.hazard_burn`, adopted: a dose of
    3/s is full heat, the incendiary's own burning ground; never the ambient `hot` day).
- **A door falls with its wall: `KDestructible.attach_doors(rig, entries)`.**
  - Each kit door is tied to the wall chunk nearest its leaf.
  - When that chunk breaks, the door leaves the rig: it no longer opens and loses its collision. It topples outward
    from its frame on a pivot of its own and lies flat. `door_fell(door_id, chunk_id)` is sent.
  - `destruct_yard.tscn --scene=door`: GPU shots before and falling, with the leaf on the doorstep, inspected.
- **Walkable debris.**
  - A landed chunk tips over onto its broadest face (a slab does not stand on its edge), over 0.35 s.
  - `floor_at` gives the top of what lies there, a step up at most (KRuin.STEP), so the fight's `stand_y` stands
    fighters on it, and `covers` takes in the debris.
  - With collision on, each piece lying is a StaticBody box under its pivot.
- A building stepped by a KDestructWorld ignores the fight's own `KRuin.step(dt)` call, so it is not stepped twice.
  The world steps it on after the fight ends, so a fire goes on burning.

Then (2026-12-04, the three known issues, owner's yes):
- **A fallen chunk rests on its real hull, not its box.**
  - `KDestructCut.rest_points(ch)`: the mesh's extreme vertices in 64 directions, plus its centre of mass (the faces'
    area-weighted centroid).
  - `KDestructible.settle_pose` drops the piece on them over the real support: the ground, plus the standing footing
    under it as a heightfield (`support_at`).
    - First the landing's push rolls it over its leading edge, as far as the push pays for the weight's rise.
    - Then it turns about the nearest contact edge toward its weight, by an exact turn to the next touch, until the
      weight is inside its contacts.
    - The weight must have a margin of 0.35 x its height over an area of contacts. On a line of contacts it must sit
      no higher than 0.25 m (a log lies; a frame on its posts' tips rolls over).
  - `rest_pose` then checks the piece's underside against the support and adds the points where the footing comes up
    through a face, so a slab does not sink into a plinth.
  - The collision body is the convex hull of the rest points. `floor_at` and `covers` read the piece's own faces as a
    heightfield (`KDestructCut.grid`).
  - Test `posts()`: the stone house's `roof:0:-2` (balcony brackets) laid as a box has its weight 2.69 m off its feet
    (the negative). From that pose `rest_pose` is stable and grounded, and so is every real break and fall.
- **A door lies on its steps, not in them.**
  - A falling leaf settles on dense samples of both its faces (every 0.2 m) against the same support (ground plus
    footing), and its rest is kept in `door_rest`.
  - Test `door_step()`: the stone house's door is blasted. Its leaf's least gap over the 1.49 m footing is above
    -0.03 m. The old flat-on-the-ground pose cuts 1.49 m into the steps (the negative).
- **Tall debris is a nav obstacle; low debris is walked on.**
  - A landed piece's cells more than a step (KRuin.STEP, 0.7 m) over what is under them make a block: their convex
    hull, in `_blocks`. `nav_blocks()` gives them to `KNav.bake`, which adds them as projected obstructions (an
    additive loop over any ruin that has the method).
  - `nav_rev` counts landings, and `kparty_combat._nav_path` adds it to its rebake key.
  - Test `nav_debris()`: a mud wall thrown out lands as a block, and the KNav path goes round it. With the blocks
    cleared, the path goes straight through (the negative). A walker does not step onto it.
  - A low piece from a second house makes no block: the path goes straight across it and a walker stands on it.
- `kparty_combat`'s dust on `piece_fell` reads a KDestructible's rest point `c` as well as a KRuin's box (it raised
  a script error on every landing in a fight since a10808b86).
- GPU shots, inspected: `12_post_frame` (the shelter's corner frame lies as a beam, not on its post tips),
  `13_door_on_step` (the stone house's door leaning on its steps in the heap), `14_heap_path` (`party_yard --demo=heap`:
  a raider's path, in yellow, goes round the stone house's heap and its blocks, in red).

Then (2026-12-04, the owner: "a demo where a rocket launcher blows holes in a building"):
- **`KDestructRockets`** (`kdestruct_rockets.gd`): a rocket flies from its launcher toward its mark and on past it.
  Each step's flight is tested against every building's standing pieces by `KDestructible.ray` (their own triangles,
  so a window or door opening is open) and the ground. Where it strikes, its warhead is a blast on the world: 320 kPa
  over 1.2 m, through the same `blast` every cause uses. Stone breaks within about 0.47 m of the strike, earth 0.68 m,
  timber 0.86 m. Its look: a body, a motor flame and light, a soft smoke trail laid by distance flown, and
  `KCombatFx.blast` at the strike. `make_launcher(at, mark)` is a tube on a tripod.
- **A finer cut** for a building that is to take holes: `take(..., {"cut": {"cell": 1.25, "band": 1.5}})`
  (`KDestructCut.cut`'s `fine`, cached apart). Its wall cells start at the building's own corner, so a wall on the edge
  is not sliced into a skin and a core. The stone house cuts to 297 pieces in about 0.63 s; the default cut (73) is
  unchanged.
- **A material's span in metres** (`KDestructParams.SPAN_M`, PROPOSED to the Sim master): stone, brick, earth and
  paving 1.3 m (masonry arches over an opening a metre and a bit wide). Everything else spans its slack x 2.5 m, and
  the support pass turns a span into hops of the cut's own cell (`span_hops`). At the default cut every material spans
  exactly its slack, so nothing cut the default way stands or falls differently. Cut fine, stone spans a one-cell hole.
- `destruct_yard.tscn --scene=rocket`: the stone house, cut fine, takes a six-rocket volley from 24 m. The marks are
  three low, two high and one in the gable, each at a cell's middle, and each checked by a ray from the launcher (a mark
  whose line goes through a window moves a cell). Live, a left click fires at the spot clicked, V switches between
  the launcher's view and the wall's, and R builds the yard again.
- Test `tests/destruct/rocket_test.gd` (17 checks):
  - The ray meets the wall's face; past the side it meets nothing (negative).
  - A rocket holes the wall within its reach and the house stands.
  - One aimed past the house breaks nothing of it (negative).
  - A second rocket at the hole flies on through it.
  - The same warhead holes earth wider than stone.
  - The default cut spans every material's slack and keeps its 73 pieces and 11735 triangles, as before.
  - Cut fine, a hole is one cell and the wall over it stands; with no span the wall over it falls (negative).
- GPU shots, inspected: `15_rocket_flight` (the launcher, the trail, a rocket striking the wall) and `16_rocket_holes`
  (the house standing after the volley: a hole through the gable, holes into the ground floor, the wall over each spanning
  it).

Then (2026-12-04, the owner: "a larger rocket that blows up the whole house", and the launcher "as an equippable option
so it can be aimed in first person view"):
- **Warheads** (`KDestructRockets.WARHEADS`, `fire(from, mark, kind)`):
  - `hole` is the shaped charge above.
  - `heavy` is a demolition round, twice the size, on a delay fuse. It goes 1.6 m on into what it strikes before it bursts,
    and its 2.4 MPa over 11 m breaks stone outright within about 7 m. The support pass brings down the rest.
  - One heavy round at the stone house's wall levels it (all but its footing); a house 40 m off is untouched.
- **`KDestructLauncherArm`** (`kdestruct_launcher_arm.gd`): the launcher as a carried weapon.
  - An item (`ancient_launcher_hand`, two-handed, 7.5 kg), the id of its character prop (below), so the figure holds it
    like any prop. A view model of the same tube sits under the camera in first person.
  - `fire(inv, eye, look)`: in first person, a round from the view model's mouth at the point the look meets (a
    building's piece, else the ground, else 220 m out), so it strikes under the crosshair; on her shoulder, from the held
    tube's mouth along its own axis. Refused without it in hand and for 2.4 s while it is reloaded.
- **The party yard:** the launcher is in Kira's kit and the test wizard's. Equip it in the equipment screen (E), go into her
  own eyes (F), and a left click fires; X turns the warhead. A round's blast also hurts whoever is near (the director's
  explosion, 3 m or 9 m). `--demo=launcher` / `--demo=launcher-heavy` builds the yard's kit houses, equips it, and fires
  one round at the stone house from 16 m.
- Tests:
  - `tests/destruct/launcher_arm_test.gd` (17 checks): equip; the look meets the wall; a look away meets nothing, a look
    down the ground; with no launcher, or reloading, nothing fires (negatives); it strikes under the crosshair; the hole
    warhead leaves the house standing and the heavy one brings it down; the launcher on its legs keeps the props' contract,
    and one without its Aim breaks it (negative).
  - The props are the Ancients' (`KAncientLauncher`, `krator/combat/kancient_launcher.gd`, made by a props session,
    731032cac): `make_launcher` is their crew-served launcher on its legs (the mouth its `Aim/Muzzle`), the rocket in flight
    theirs with the flame and light at its `Exhaust`, and the arm's view model their handheld tube (below) with a round
    in its mouth. In first person the trail starts 8 m out and the backblast behind her, so neither sits over the view.
  - `rocket_test.gd` (22 checks): adds an unknown warhead refused (negative), the heavy round's burst inside the wall, the
    house down, and the house 40 m off untouched (negative).

Then (2026-12-04, the owner: "Implement launcher with proper grip and 1P view, and add it to props list"): the
shoulder-fired tube (`KAncientLauncher.handheld()`, the props session's de3e02b99) replaces the crew tube carried on her
shoulder (83244740c); the tripod stays the crew-served one.
- **A character prop.** Its row is in `data/characters/godot_native_props.json` (id `ancient_launcher_hand`, kind
  `rifle`, grip `trigger`, the forend its `support`, the pad its `stock`) and in
  `tools/godot_native_garments/out/ancient_ordnance_props_manifest.json`, so `merge_native_overlay.py` keeps it. Its model,
  `pieces/props/ancient_launcher_hand.glb`, is git-ignored like every prop model: `tools/export_ancient_launcher.gd` makes
  it, and `KDestructLauncherArm.register_item()` makes it when it is missing. The glb carries plain palette colours, its
  materials named `ancient_<key>`, and its markers (Muzzle, Breech, GripL, Shoulder). The arm puts the library's
  triplanar materials back on the figure's copy, and a round in its mouth while it is loaded.
- **The hold.** `KCharFigure.hold()` loads it from the row like any prop. The right hand's fingers close round the grip
  (the trigger grip), and the left hand takes the forend (`_two_hands`, the row's support). Each frame out of her own
  eyes, the arm:
  - turns her trunk 0.8 rad, the left shoulder forward (`KCharFigure.turn_trunk`, the neck turned back);
  - lays the tube's grip frame so the pad rests on her right shoulder, level along her facing (from her hips);
  - calls `KCharFigure.aim_hold(xf, pole)`, which reaches her right arm to that frame (the elbow down and out) and gives the
    left hand the forend again.
  A square stance left the forend out of the left hand's reach: it pulled the right hand 0.12 m off the grip.
  The arm lays it for **everyone who holds one** (`step(..., others)`, `lay(fig)`), not only the one under the player's
  hand: `hold()` alone leaves the trigger grip a rifle at her hip, pointing across her (2026-12-05: Kira with the tube
  once another was selected, its axis 0.09 along her facing, 15 degrees down, the pad 0.31 m off her shoulder).
- `tests/destruct/launcher_hold_test.gd` (24 checks, with the fixes below):
  - the row and the model; equipped, the figure holds it in both hands, loaded through `hold()` from its model, with its
    markers, its library materials and a round;
  - the right grip frame within 0.009 m of the grip; her fingers closed round the handle (0.02 m); the left hand on the
    forend; the hands uncrossed;
  - the pad on its seat on the right shoulder; the tube level along her facing; 0.063 m between the skull and the shell;
    her left forearm, crossing under the tube to the forend, 0.024 m clear of her face;
  - a round from the tube's mouth;
  - negatives: no skeleton gives no lay, a grip 2 m out is reported short, and put away it is gone.
  `launcher_carry_test.gd` is renamed and rewritten as this test.

Known, not fixed:
- Fixed after (the owner: "work on open issues"):
  - The handheld's sight pod was on the tube's outer side, away from her eye (in the grip frame, +Z forward and +Y up,
    her left is +X; the model had it at -X). It and the cyan strip are mirrored in `KAncientLauncher.handheld()`. The
    props branch's later refactor (bcc3fdd44) leaves these lines as they were, so the merge is clean. The sight is now
    on the face side of the tube, 0.036 m clear of her head.
  - The prop's model is made again when it is older than `KDestructLauncherArm.PROP_REV` (a `.rev` file beside it).
  - Her left forearm crossed her chin: measured from the head joint and the skull it looked clear (0.024 m), but a
    chin point (0.1 m ahead of the head joint) showed it 0.008 m into her chin. Her trunk now turns 1.0 rad (was 0.8),
    which buys the left arm its reach. `aim_hold` slides the left hand 0.7 of the way along the forend (`support_at`;
    `_two_hands` left it at the rear end) and drops the left elbow under the tube (`pole_l`). The forearm is now
    0.027 m clear of the chin, head and skull together; without these it was 0.018 m, the test's negative.
  - The first-person view model sits further out and to the right (its mouth 1.42 m ahead of the eye).
  - Seen from below and ahead (`37_fix_hands_under`), her left gauntlet still crosses in front of her mouth: it is about
    0.13 m out from her chin, as a shooter holds a forend at eye height. Shots `32_fix_1p`, `33_fix_3p_threequarter`,
    `35_fix_sight_left`, `36_fix_3p_threequarter`, `37_fix_hands_under`, `38_fix_hands_left`.
- Shots: `25_hold_3p_threequarter`, `28_hold_3p_side`, `29_hold_3p_threequarter_back`, `26_hold_1p`,
  `30_hold_hands_front`, `31_hold_hands_under` (`--demo=launcher-3p --cam-yaw= --cam-dist= --cam-pitch= --focus-y=`).
- The yard's kit houses exist only in its house demos (`--demo=houses`, `heap`, `launcher`); in the plain yard a round
  strikes the ground.
- A heavy round's blast is one `blast` over the whole house: the stone house's 64 pieces break in one frame, so expect a
  hitch on that frame.
- A rocket's hole is a whole cell of the cut (1.25 m by 1.5 m at its finest), not the warhead's own round hole.
- A building cut fine has four times the pieces: its cut costs about 0.6 s at first use, and a full collapse of it will
  cost more than the default's.
- Settling costs time: the stone house's worst frame at full collapse is about 300 ms (about 160 ms before).
- The centre of mass is the faces' centroid (a hollow shell's), not a solid's.
- A piece rests on the ground, the standing footing and the rubble heap (`KDestructHeap`), never on another piece's
  own faces, so whole pieces can still cross one another in the heap.
- A nav block is the convex hull of a piece's tall cells, so an L-shaped piece blocks its inside corner too.
- The heap's path is timing-dependent: the collapse differs run to run, so the raider goes round one side or the other.

## Proposed numbers (to the Sim master)

All in `kdestruct_params.gd`. The Sim master ruled them on 2026-12-04: they are its registry's `destruct.*` (8bf529895
on claude/sim-master-1203), `STATUS := "adopted"`. `KDestructParams.on` is off by default and a host turns it on. At
integration they are read from `KParams.value("destruct.*")` and `adopt()` goes.

The fire runs on the game clock, like needs and wounds. One real second at 1x is 0.5 game minutes
(`game_min_per_s`), times the host's clock step (`clock_rate`), so a 5x clock burns five times as fast in real time,
and the look at 1x is unchanged.

Per material class (KratorWeather's):

| class | thick m | kg/m3 | rupture kPa | break J/m2 | slack | ign_heat | ign_min | fuel_min | burn /min |
|---|---|---|---|---|---|---|---|---|---|
| stone, paving | 0.4, 0.3 | 2300, 2200 | 120 | 30000 | 0 | never | | | |
| brick | 0.3 | 1900 | 70 | 15000 | 0 | never | | | |
| earth (mud brick, rammed) | 0.4 | 1700 | 60 | 10000 | 0 | never | | | |
| plaster, painted (a skin: stands on the wall's backing class) | 0.15 | 1400 | 40 | 5000 | 0 | never | | | |
| wood | 0.1 | 600 | 25 | 4000 | 1 | 0.35 | 6 | 45 | 0.04 |
| furniture | 0.05 | 600 | 15 | 1500 | 1 | 0.3 | 4 | 30 | 0.06 |
| plain (no family named) | 0.1 | 900 | 30 | 5000 | 1 | 0.4 | 10 | 30 | 0.03 |
| roof (tile or slate on battens) | 0.08 | 1200 | 15 | 2500 | 1 | 0.7 | 10 | 35 | 0.024 |
| thatch | 0.25 | 150 | 8 | 500 | 1 | 0.15 | 1 | 17.5 | 0.1 |
| cloth (canvas, hide, felt) | 0.005 | 600 | 3 | 100 | 0 | 0.1 | 0.5 | 7.5 | 0.24 |
| metal | 0.01 | 7800 | 200 | 40000 | 2 | never | | | |
| glazed (glass, glazed tile) | 0.01 | 2500 | 4 | 300 | 0 | never | | | |

Fire:
- A burning chunk heats what touches it by 0.6.
- Radiant heat to other buildings is 0.6 x (1 - d/14 m)^2 (KBurnable's 14 m).
- A burning ground cell gives 1.0 and a smouldering one 0.25, to a chunk whose foot is within 2 m of the ground.
- Out of the heat a chunk cools 0.2 a game minute.
- A hazard's burn dose of 3 a second (an incendiary's burning ground) is full heat on a chunk at its foot
  (`hazard_burn` 3.0, adopted as `destruct.fire.hazard_burn`, 2026-12-04; clamped to 1, so a fire or lava record is
  full heat, and a plain `heat` record of dose 1 gives 0.33: cloth, thatch and furniture, not timber).
- The condition on it: only heat, fire and lava records count, never the ambient fields. A `hot` day (dose 0.5 at
  70 C) would give 0.17, over thatch's and cloth's ignition, and light every roof and tent. It lives in
  `KHazardSet.fields`, which a building never reads. The test: a 70 C day lights nothing in two minutes.

Bodies, crush and blasts:
- `break_j` is spent by the body's ½ m v² over its cross-section (the face its box meets).
- A body with no mass is its box x 450 kg/m3: the centurion, 4 x 7 x 4.2 m, is 52.7 t. This is a fallback; walkers
  should carry their own mass.
- Crush on landing is 0.5 x sqrt(mass x speed). It is kept for now; debris on bodies moves to the Sim master's harm
  model from kinetic energy.
- Blast force is read as kPa at the centre. kparty_combat's mine numbers (frag 70, incendiary 55, stun 15, cryo 20)
  stay as they are.

What they give (the headless test, `tests/destruct/destruct_test.gd`):
- A frag 2 m off a timber wall breaks 14 chunks, and none of a stone one.
- A 400 kPa charge holes the stone house's ground floor, and the wall over it falls.
- A 10 t walker at 3.6 m/s goes through a timber wall at 3.3 m/s, and at 2.2 m/s stops at stone.
- A thatch roof burns through at 20 s and its timber at 70 s (1x).
- A canvas tent 6 m off catches in 5 s; the stone house beside it chars and stands.
- The 52.7 t centurion at a run goes through the mud house, which loses 28 of its 36 chunks.
## Content gaps

- Open-shell broken edges: **done by (a), the owner's choice (2026-12-04).** Caps are generated at cut time.
  - `KDestructCut._cap` closes every torn edge: an edge a chunk uses once and another chunk also uses.
  - The cap is a break face back into the wall (first in that surface's own material; since 2026-12-05 in its broken
    core's, below). Its depth is the class's
    `thick`, or half the chunk's thinnest extent for a wall drawn as two faces.
  - The face is cut every 0.3 m, each step's inner point set back and inset roughly by place, so it is rough and sits
    a little inside the edge. Caps are cached with the cut.
  - Tested: every torn edge of the mud house and the shelter is met by a break face, and the open cut fails the same
    check.
  - A GPU shot of the centurion's hole through the mud house was inspected (`11_mech_hole_caps_*`).
  - Cost: the stone house's cut went from 82 ms to about 400 ms, once per prototype.
  - Option (b), authored fracture pieces per culture, stays open as an upgrade.
  - **Straight cuts (2026-12-05).** The cut used to give each whole triangle to the cell its centroid lay in, so a
    hole's rim, and every seam between cells, was a row of triangle teeth. The single-sided teeth stood out of the wall
    like paper flaps, with their caps along them. Now a triangle across a cell's side is cut along it
    (`KDestructCut._straddle`, `_split`, `Pool.cross`: one new point per edge and plane, shared by both triangles on
    it). Every chunk lies inside its cell and band, and rims are straight lines. The default cut of the stone house
    went from 11735 to 19173 triangles.
  - A layer drawn over a face (a render over its backing, thatch a hair apart) is cut along the same line. Its
    triangles on a torn edge lie the same way off it and do not close it, so both layers are capped (`torn_edges`,
    `LAYER_COS`).
  - A cap's inset into the face is at most half its depth; past that the break face leans out along the face. Where
    a strip's stored normals lie along its face, the face's own normal sets the cap.
  - **Broken cores (2026-12-05).** A structural wall's break faces are a surface of their own, in a rough core
    material by class: `KDestructCut.CORES`, triplanar over the material library at 1:1, darker than the face.
    - stone, plaster and plain: `wall.rubble.limewash`;
    - brick: `brick`;
    - earth: `earth.adobe`;
    - wood and furniture: `wood.endgrain`;
    - roof: `ground.rubble.demolition`.

    A render's core is its building's backing's (`_cores` after `_backing`), so a limewashed stone wall shows rubble
    where it tore, not plaster. Glass, cloth and non-structural fittings break in their own material. A checkout
    without the library's images gets the tint alone.
  - **Break faces only where it broke (2026-12-05).** The stone house's gable is one sheet of stone with nothing behind
    it, so its caps ran 0.4 m into the room at every seam between standing chunks: 30 m2 of them in one cell, in
    plaster before and in dark rubble after. Now:
    - each chunk's core break faces are kept by the chunk across their edge (`cap_parts`, from the cut's edge owners);
    - a standing chunk draws its faces alone (`faces`), plus a `Caps` child of only the break faces toward chunks
      that have gone (`KDestructCut.caps_mesh`, `KDestructible._show_caps`, made again as each neighbour falls);
    - a falling piece draws all of its own (`mesh`).

    A cap also goes back no further than half way to the wall's other face, where a ray finds one in the chunk
    (`_reach` over a hash of its triangles), and stays inside its own cell and band (`_cell_box`). A face lying in a
    cell's side goes to the cell behind it (`_owner_point`).
    - A roof and a wall meet at a joint, not a tear. The ends of the stone house's ceiling and the gable's ledges are
      set into the gable; once it fell, their break faces (a stone's depth up from each) stood as a 13 m2 sheet in the
      gable's plane, a dark curtain across the hole. Break faces toward the other phase are kept under a `~` key, which
      a standing chunk never shows; the falling piece still draws its own. Tested in `heap_test` (negative: drawn as
      tears, 458 triangles across the hole).
    - A battered wall's break face lies a few degrees off the face it closes, so the caps check in `destruct_test`
      counts a face as a layer only when it lies within 0.999 of the same way.

    The stone house's cut costs about 0.5 s, its fine cut about 1.3 s, once a
    prototype.
  - Tested in `tests/destruct/heap_test.gd`. The negatives:
    - the prototype's own triangles cross the cells' sides;
    - a tent's canvas has no core.
- Rubble heaps: **started (2026-12-05), one heap for every masonry class.** `KDestructHeap` is a heightfield over the
  building's plan.
  - Each fallen chunk of a mineral class puts its loose volume (solid volume x `BULK` 1.0) down as a mound round where
    it lies. The mound's radius follows the chunk's size. Rubble bulks about 1.5, and about a third stays in the
    pieces still drawn.
  - The heap slumps to rubble's angle of repose (35 degrees) and loses no volume.
  - `support_at` adds it, so later pieces land on the heap and its growth buries their feet. A walker climbs it a step
    at a time (`floor_at`), and `covers` takes it in.
  - It is drawn as one mesh, made again when it grows, in `ground.rubble.demolition` (`earth.adobe` for mud), tinted to its walls (below).
  - Tested:
    - it holds what fell in (the mud house: 88.7 m3, 2.1 m high);
    - it is no steeper than repose (negative: no slump stands at 5.4);
    - later pieces lie on it, 22 of 36 (negative: heap off, 2);
    - it is walked on its slope but not stepped onto from the ground.
  - A crush now falls where the piece comes to lie, tipped over, not where it first struck.
  - **Done (2026-12-05, the owner: "work on open issues"):**
    - Larger pieces break up on landing. A masonry piece longer than `SHATTER_SIZE` (1.6 m) breaks where it lands
      when it lands faster than `SHATTER_V` (3 m/s), as hard as its middle fell (a toppled wall), or comes down with
      the whole house: a ground storey's wall the house fell on no longer stands whole in the rubble. Its pieces are
      its cell's halves in the building's half-cell cut (`KDestructCut.frag_cut`: half the cell, the band and the
      roof cell, roofs in bands too, on the same grid; long edges kept, coarser break faces). That cut is made with
      the building (`take`: 1.4 s for the stone house, 0.2 s for the mud house, once a prototype), so a landing costs
      no cut. The `FRAG_KEEP` (4) largest are drawn (the rest is in the heap), laid on their broadest face, turned and
      tipped a little (fixed by their ids), let down onto the heap and sunk in by half their least size: a heap with
      a few slabs on it, not a field of plates on edge. Their heightfield is the piece's (walked on, steered round),
      their hulls its collision. The stone house down: 60 pieces broke into 230, none longer than half a cell; the
      fall took 12.8 s headless against 11.9 s whole. A wall cut finely (a rocket's) does not break up.
    - The heap is in the save record (`state_record()["heap"]`: the nodes that hold rubble, to the millimetre, and
      what it holds by class; `apply_state` puts it back, drawn and walked on, without the pieces on it).
    - Each heap is its own walls' colour: the rubble set by class is tinted so its mean is the mean of the building's
      masonry library sets (`wall_mean`, `lib_mean` from each set's albedo, in linear light): the Highlands stone
      grey, Yuni's banco red. Without the images, the class's fixed tint.
    - Tested in `heap_test` (39): breaking up (negatives: off, 60 whole slabs over 1.6 m; in the pivot's pose, 200
      of 230 on edge), the save (negative: the
      record without its heap, bare ground), the look (negative: the fixed tint 0.39 off the walls' colour).
  - Still open: the pieces lying on a loaded heap (it holds their volume, they are not put back); timber heaps
    (wood is not rubble: a timber house leaves its beams whole).
- Dust and debris particles beyond KCombatFx's puffs; fire, crack, crash and dust cues for the audio session.
