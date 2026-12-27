# Capes as sheets (2026-12-01)

The owner, 2026-12-01: *"let's try getting trailing capes to move realistically instead, without clipping, like on many
yonni models. do some web research on how games implement trailing ribbons and capes."*

## What was wrong

The Godot-native capes (`tools/godot_native_garments` `dorsal_cloth_cape`: the Yonni reef champion's, sun captain's,
crescent warden's and the like) are a 19 by 14 grid of vertices skinned to the hips and the spine, with no cloth joints.
They rode the back as a board through a walk, a run, a stop and a turn (`cape_shots.gd`, the baseline).

## What games do (the research; marks are the survey's own: V read on the page, S a search snippet)

- **Alan Wake's jacket** (V, gamedeveloper.com "The secrets of cloth simulation in Alan Wake"): Verlet on a low-res mesh;
  the length down the cloth solved top-down in one pass as a hard constraint; each vertex kept within a distance of its
  skinned place that grows lower down; simulated in the character's space with all of the skeleton's own motion and
  10-30 % of the motion through the world; extra damping on contact; freer edges.
- **Max distance and backstop** (V, NvCloth "motion" and "separation" constraints, Unreal's clothing tool, Magica Cloth 2):
  a particle stays in a sphere round its animated place, and outside a surface offset behind the animated normal. The
  backstop follows the skinned pose, so it holds when the trunk leans, and can stand in for colliders on the back.
- **A sheet, not strips** (V, KawaiiPhysics bone constraints, Magica's BoneCloth mesh): links across and on the diagonal.
- **Air** (S, course notes): drag on a face by the air's speed onto it, along its normal; a figure's own motion is wind.
- **Substeps over iterations** (S, Macklin 2019).
- **Street Fighter 6** (V, CEDEC 2024): authored wind per move, and cloth baked to joints where simulation fails.
- Godot: `SpringBoneSimulator3D` has no links between chains (no sheet); Jolt's `SoftBody3D` has no max distance or
  backstop; the Bone Cloth add-on (a KawaiiPhysics port) has them but is marked unstable and has no layering.

## What is built: `krator/character/kchar_cape.gd`

A back piece that is a grid in UV with no cloth joints is simulated as a sheet (every other column, every row: 10 by 14
particles) and shown **through the garment's own shader** as a displacement from the skinned pose, read at the cape's UV
from two small float textures (`kcape_d`, `kcape_n`; `kchar_push_body.gdshaderinc`). The mesh, its skin and its material
are untouched; off, the cape is the skinned board it was.

- Verlet at 120 Hz (at most four steps a frame) in the skeleton's space: all of the skeleton's motion, 30 % of the
  figure's motion through the world as a jolt, and all of the air that motion makes.
- Air: a push along the normal by the square of the air's speed onto the sheet; a ripple down the cloth that grows with
  the air's speed; the two edges and the hem freer.
- Constraints: the top rows driven to the animated pose; the length down each column exact, from the top; neighbours
  across and on the diagonals; max distance growing to the hem (1.45 m per metre of cloth above); a 4 mm backstop,
  applied last; the thighs', shins' and arms' capsules with friction.
- `KCharFigure.cape_sim` (on), `cape_wind` (the world's wind); only a figure stepped in full with `cloth` on (the hero
  tier) runs it. A crowd figure near enough for its near pose takes the distance tier, below.

`cape_test.gd` (headless, 11/11 with the distance tier's three and the strongbox): the sheet is made; standing it hangs by its animated place; run at 4.6 m/s the hem trails
0.22 m; nothing goes in past the backstop (4.0 mm); stopped it settles; off, the shader is not handed it. About 0.8 ms a
step headless, 2.3 ms in the windowed run. `cape_shots.gd` shoots a script of moves (stand, walk, run, stop, turn, run).

## The distance tier (2026-12-01)

A figure stepped as a crowd figure (`step_crowd_lod`, near enough for its near pose) calls `KCharCape.sway`: no
simulation. The shader (mode 3) leans the sheet out along its own normal by the air the figure's motion makes, more
toward the hem, lifts it as it leans and ripples it with the air's speed; air from behind does nothing, so it never
leans into the body. One transform and two uniforms a frame. Beyond the near pose the cape is the skinned board.

## Kilts and skirts: `krator/character/kchar_skirt.gd` (2026-12-01)

The owner: "that skirt looks god awful too, lumpy and stiff like a diaper". Measured on the reef champion's kilt
(`plate_forge.forged_pteruges_skirt`): the tube is a 65 by 16 grid in its own strip of the atlas; where the garment has
thigh plates (tassets, rigid to each thigh) the compiler wrapped the tube OVER them, so its rest shape stands 4 cm out
at the thighs and steps back in below (the lumps), and the tube is skinned a third to each thigh (the stiffness: two
bulbs in a stride). The plates were never seen. The same builder makes about 90 legs pieces a body, in many cultures;
about half have the plates (`skirt_sweep.gd` lists them).

- **The variant** (once a built piece, both the full and the crowd build): the tube is found (a closed grid in UV round
  the axis, its hem 16 cm or more below the hip joints: a trouser's seat is not one); down each column the cloth comes
  in to the line of everything below it, never closer than 1 cm to what the piece wears beneath, never outward; the
  plates it hid are left out; `still` keeps the piece's weights, `sim` gives the tube's leg weights to the hips; each
  tube vertex's place in the grid goes in CUSTOM2.
- **The ring** (a figure stepped in full): every fourth column and every other row (16 by 8), the cape's solver closed
  round the hips. Differences from the cape: a weak pull to the hanging cone in place of max-distance and backstop;
  round the ring the cloth may open a little toward the hem (8 %; at 45 % the columns parted round a raised thigh and
  it showed between them); bending down a column; the legs as
  tapered capsules with the bent knee's corner; **along its own way out a particle is never behind a leg** (taken square
  to the limb, and the limb's own top as the limb comes to point along it), which is what keeps the ring round both
  legs through a turn or a high knee; the length down a column is exact and applied last (as a limit only, the
  columns gathered on a raised thigh and the hem rode up it).
- **The shader** (mode 2): the displacement read at CUSTOM2, then each vertex kept out of the thighs and shins itself
  (`kcA`, `kcB`, `kcR` and the knee), so no leg shows between two particles.
- **What it wears under the tube is tucked in (2026-12-03):** the owner saw Kiri's and Kira's mail skirt with a ragged
  white-and-silver edge below the belt. The builder's pelvic seat band (`forged_pteruges_skirt`'s `sub[0]`, meant to
  lie inside the tube) stood 1-7 cm out through the tube's top at the hips, the two surfaces crossing (as built: the
  same with the kilt code off). A part of the piece that crosses the tube and goes round the body (70 % of the way or
  more: a seat band, a breeches' top) is brought 1 cm inside it, in the base and every blend shape; a part wholly
  outside (a belt) or reaching only part of the way round (a quiver at the hip, a panel, a rag) is left as built. 28 of
  the 90 kilts take it, 13 by 3 cm or more, each the seat band (`skirt_sweep.gd` reports it).
- **What the tube covers is left out (2026-12-03):** after the tuck two soft fleece patches still showed under Kiri's
  belt at the front: the breeches' tops, which ride the thighs while the tube rides the hips, came through in a step.
  A triangle of the piece's other parts lying wholly inside the tube and 4 cm or more above its hem is never seen, and
  is left out of both meshes (about 700 to 1800 triangles a kilt); the breeches below the hem stay.
- A figure not stepped in full wears `still`: the repaired tube riding the thighs as before.
- Not taken: a `loose` piece (the hull in `kc_push` has those) and a piece with cloth joints.

`skirt_test.gd` (headless, 15/15); about 0.7 ms a step headless, 1.2 ms windowed. `cape_shots.gd` shoots it
(`CAPE_LOOK` the height looked at, `SKIRT_OFF`).

## Not done

- **The twin banner** is two poles and two finials, rigid to the spine: there is no cloth on it. Every soft back piece
  without cloth joints on the female body (40) is a single grid and is taken as a sheet.
- A kilt's **hidden plates** are left out, not hung: belt-hung plates over the kilt want the garment rebuilt (they are
  rigid to the thighs and would cut through cloth that hangs from the hips).
- A long skirt's hem has no **foot** capsule; ankle-length pieces are held out by the shins only.
- At a full knee lift the hem rides up the thigh (the ring is a tube, not straps): the lower thigh shows.
- **Weapon tassels** (`KCharFigure._tassels`: two segments, kept out of the shaft) do not collide with the body.
- GDScript: a few caped or kilted heroes, not a crowd (the hero tier is 7.5 m, in front).

## Where else these apply: a survey of every hanging garment (2026-12-01)

Every torso, legs and back piece on the female body was swept for parts hanging below the hips (connected parts, their
UV grid, open or closed, the share of their weight on the legs, how far round the body they reach). Of 1431 pieces with
such a part, most are trouser legs. What hangs, and what moves it:

| Hanging garments | Pieces | Moved by |
|---|---|---|
| Robes, tunics, coats (torso tubes) | ~410 | the cloth chains (`_cloth_step`) |
| Skirts and kilts with chains (legs) | ~200 | the cloth chains |
| Cloaks and mantles with chains (back) | ~110 | the cloth chains |
| Godot-native kilts (`forged_pteruges_skirt`) | 90 | `kchar_skirt.gd` |
| Godot-native capes and mantles | 42 | `kchar_cape.gd` |
| Open skirts and breech-clouts skinned to the legs | 6 | nothing: the kilt's bloomers (`brt_f_huntress_skirts`, `vth_f_poison_gourd_tattered_skirt`, `dsr_f_herder_clout`, `dsr_f_oracle_kilt`, ...) |
| Narrow hanging panels without chains | ~5 | nothing (`brc_f_trapper_loin`, `dwr_f_osteoderm_tasset_kilt`, `ogm_f_gold_tasset_skirts`) |
| Ribbons in several parts | 2 | nothing (`ext_f_archon_ribbons`, `ext6_f_carillon_ribbons`; rigid to one bone, "floating") |
| Meshy coats and cloaks (no grid) | 3 | nothing (`iziz_f_phil_jacket`, `yusar_f_crescent_vigilant_cloak`, `rep_f_crimson_technomancer_coat`) |

- **The kilt's rest-shape repair is not needed elsewhere.** Of 542 hanging tubes centred on the body that move by
  chains, 2 stand out over their own hem line by more than 2 cm; the bulge was the native kilts' alone (their tube
  wrapped over hidden plates).
- **A bug found and fixed:** the cape solver took any back piece laid out on a UV grid, and 23 of the 67 it took were
  rigid gear (strongboxes, packs, racks, a shield, a signal dish), which would sag as cloth. A cape is one connected
  sheet; every such piece is two parts or more on one bone. `KCharCape` now takes one part only (42 left, all capes,
  mantles, shawls and cloaks). `cape_test.gd` checks a strongbox is not taken.
- **The crowd, done (2026-12-01):** the ~720 chain garments were stepped only for a figure in full (the hero tier,
  7.5 m in front); a crowd figure's chains hung as they last were. See "The cloth chains' crowd tier" below.
- **Next by size:** the 6 open skirts and clouts skinned to the legs want the kilt's treatment for open panels (the
  panels' leg weights to the hips, a sheet a panel, the legs pushing out); the narrow panels and the ribbons, a sheet a
  part; the Meshy coats, chains or a retopology (not this solver).

Scripts (scratch, not committed): the sweep reads each piece's GLB in Python (connected parts by welded triangles,
UV grid per part, weights by bone name).

## The cloth chains' crowd tier: `KCharFigure._chains_hang` (2026-12-01, 2026-12-24)

A figure stepped as a crowd figure (`step_crowd_lod`) runs no chains; `_chains_hang` sets each from where its top is:

- **The hang:** straight down in the shape the garment was made in, whichever way the hips or the waist lean (a chain on
  any other joint keeps to that joint; along a body that lies down they all do). Not in the shape the body's posture
  gives it (`_posed_rests`): only the full step turns the spine to that posture, and hung for it from a crowd figure's
  spine every man's coat stood out behind him, its hem 0.3 to 0.5 m from where it belongs.
- **Over the legs:** turned out as far as it takes the chain's line to pass outside a raised leg (the mid-thigh, the knee
  with its bend, the mid-shin, the ankle; each by its capsule's radius and 3.5 cm, 2.5 cm more a layer up, scaled by how
  far that part of the leg has come up from hanging), as far down the chain as the leg's far side: past the knee, or off
  the thigh's side, it falls again. Across a lap a chain takes some of its neighbours' lift; behind whoever kneels it
  falls straight to the shins and lies along them, and on one knee it lies over the other leg's thigh from its top. Without
  it the push shader alone shoved a robe's skirt out past its rigid back drape round a back leg kicked up, folding it and
  showing the drape's lining through it. A hanging leg is left to the shader (the skeleton's rest has the legs apart:
  measured against it, a standing robe was thrown out). One who sits lower than on 48 cm (`KCharFigure.seat_h`) has the
  thighs up higher: cloth that ends on them goes up with them, a long skirt falls over the knees.
- **On the ground** (`_chain_lies`, 2026-12-25 and 27): whoever sits there has the legs crossed under the lap, higher than
  where the strips begin. Each strip, at the sides and behind as in front, goes up over them joint by joint and down to
  the ground beyond, and there no further out: what is left of it is tucked in just under the ground's face
  (`CHAIN_UNDER`), all of it one way, and a joint tucked in stays so till it is 6 cm past where that begins
  (`CHAIN_TUCKED`). Hung straight, the strips behind went 20 to 31 cm into the ground; laid out flat, a long robe was a
  disc two metres wide, over the neighbours' laps; folded to and fro joint by joint, with less slack, a robe turned the
  rest of a strip over through the ground up to 70 times in ten seconds of drinking, and now and then at a breath.
- **On its way:** a chain goes to its place, 0.07 s up and 0.12 s down (`CHAIN_RISE`, `CHAIN_FALL`), and a leg's hold on it
  fades in and out: with how far the leg is raised, across the edge of its side, and as it comes up over the chain's top. A
  chain's end goes ten to eighteen times as far as the leg that slips off its side, so hung at once a small move threw it.
  In eleven clips (sitting, harvesting, planting, mending on one knee, a ladder, walking, running) an end went up to 1.08 m in
  a frame near the camera before, 0.80 in a run; now 0.21 m, and 0.17 past the near pose. The full step's own cloth goes 0.74.
- **The lean** (`_chains_sway`, near enough for the near pose, at most 30 times a second): out from the body by the air
  its own motion makes on that chain's side (a third at the top joint, the rest shared down the chain so it curves; 0.11
  rad a m/s, 0.75 rad at most), eased in and out over about a quarter second. A chain the air comes onto from behind does
  not lean in.
- The full step was tried for this (`_cloth_step` with `cloth` off: rigid hang, collisions, layering) and costs about
  10 ms a robe a frame in GDScript, mostly the layering and the collisions; not a crowd's.
- A figure stepped in full again starts its chains from their rest. Nothing is written while the body holds still and the
  air has settled.

**Past the near pose** (`_follow_legs`; farther than 18 m, or past a host's `near_ik_max`) the garments, trousers and boots
as well as coats, are held to where the push shader was last told the legs are (`_leg_caps`). They were told only as a clip
began: whoever sat down left their trousers standing in the air, and a walker's stayed in one stride. Now they are told, and
the coat hung again, when a joint has gone 2.5 cm from where it was told (twice that past 18 m, four times past 38: two
pixels), and once more when the body has come to rest. For an elbow gone 8 cm they are told, for a mantle's hem, and nothing
is hung again; for a waist turned as far over legs that stand (reaping, reaching) only the coat is hung again: held to the
waist till a leg moved, it swung round with the trunk by up to 31 degrees and dropped back at once (2026-12-27; now 10). One
who sits has the feet brought to the floor first, once a clip and seat (`_legs_far`), and what they wear follows. At most
`TOLD_A_ROUND` (8) figures a frame, the rest in turn; and whoever moves some twenty times a second past 18 m (`TOLD_GAP`),
twice past 38 (`TOLD_GAP_FAR`). Whoever has to wait has its trousers and boots left to the joints meanwhile (`_slacken`), not
drawn in to where the legs were. A figure drawn as its far mesh is told nothing and has nothing hung: that mesh has the cloth
on the legs (`tests/perf/CROWD-STRESS.md`, "The far mesh's coats").

Cost, on a 4-core cloud machine, the old code run in turn with it, twice (2026-12-27): the near pose 70 to 140 us a figure where
it took 115 to 190 (`_leg_caps` looks its joints and radii up once an outfit: two thirds of its time); past it, told every
step, 15 us sat on the ground, 21 standing, 48 walking and 79 running, where it took 8 to 13. The crowd's step for a hundred
people, two in five of them walking:

| ms a frame | before | now |
|---|---|---|
| from 4 to 90 m off | 3.2 | 3.0 |
| the same, with far meshes past 24 m | 3.2 | 2.8 |
| within 24 m, everyone within 18 m given the near pose | 12.9 | 10.2 |
| within 24 m, four given it (Skyroost, Girder, Mav's Refuge) | 2.6 | 3.9 |

The slowest twentieth of the first's frames began at 4.2 ms before and begins at 3.8 now: whoever is past 38 m is posed on a
phase of their own, as the far meshes are.

`chain_sway_test.gd` (headless, 7/7): at rest standing; the back swings out in a run and the front does not swing in; at rest
when stopped, when far off and with it off. `crowd_clothes_test.gd` (headless, 39/39): twelve people past the near pose
standing, sitting, on one knee, harvesting, mending, pushing, asleep, walking, 25 and 45 m off, as far meshes, running in the
near pose and stepped in full again. On lower chairs: `seat_heights_test.gd`; on the ground: `ground_sitters_test.gd`. Still
seen: a knee lifted forward makes a small notch at the front hem (the shader's capsule), as before.
