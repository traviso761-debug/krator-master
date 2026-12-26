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

## The cloth chains' crowd tier: `krator/character/kchar_hang.gd` (2026-12-01; where they hang and farther off: 2026-12-26)

A figure stepped as a crowd figure (`step_crowd_lod`) hangs each cloth chain and turns it about its top point, 30 times a
second near enough for its near pose and 15 times farther off:

- **The hang:** the chain's top where the garment's own weights have it on the body, and from there down in the shape it
  was fitted in, turned with the way the hips face only: what the full step has at rest (`_rigid`). Until 2026-12-26 a
  chain rode the joint it hangs from, for most the lowest of the spine, which the men's clips lean back: a man's coat stood
  out behind him by 30 to 50 cm, a woman's by 5 to 15, in most towns at any distance (they set `cloth_hero_dist` to 0).
- **The lean:** out from the body by the air its own motion makes on that chain's side (a third at the top joint, the
  rest shared down the chain so it curves; 0.11 rad a m/s, 0.75 rad at most), eased in and out over about a quarter
  second. A chain the air comes onto from behind does not lean in.
- **The clear:** at least as far as it takes the chain's line to pass outside a raised leg (the mid-thigh, the knee
  with its bend, the mid-shin, the ankle; each by its capsule's radius and 3.5 cm, 2.5 cm more a layer up, scaled by how
  far that part of the leg has come up from hanging). Without it the push shader alone shoved a robe's skirt out past
  its rigid back drape round a back leg kicked up, folding it and showing the drape's lining through it. A hanging leg
  is left to the shader (the skeleton's rest has the legs apart: measured against it, a standing robe was thrown out).
  What lies past the hem or beside the chain counts less and less, so that nothing jumps; and past a knee that it lies on,
  a chain falls again (a robe in the lap of somebody who sits), on somebody who sits on the floor as far as that, and then
  along it.
- **What the shader is told (`kchar_caps.gd`):** the legs, the seat, the arms and the hips, at every distance: at every step
  near by, farther off 15 times a second if a joint of them has moved 4 mm, and nothing of whoever is drawn as his far mesh.
  Right under the belt the cloth is the body's, not a chain's: farther off, where the shader had been told nothing, the
  thighs of somebody who sits came through it (100 to 360 cm2 of trousers at 25 m), and so did the seat of every man who
  stands as soon as a crowd's hips tipped as the posture has them (`kchar_posture.gd`). Told nothing the shader also draws
  trousers in towards the skeleton's axis, down to ragged ends at the boots.
- **Who lies:** a chain on the side of him that is up settles onto his legs, with no gap; the full step's rest had stood
  the hem up over his ankles.
- The full step was tried for this (`_cloth_step` with `cloth` off: rigid hang, collisions, layering) and costs about
  10 ms a robe a frame in GDScript, mostly the layering and the collisions; not a crowd's.
- With `chain_sway` off the chains hang and nothing more. Over 0.4 s the full step's hang goes over into the crowd's; the
  full step swings on from where the crowd's left the chains (`hangs`).
- Farther off nothing is hung again while hips, legs and air stay as they are (4 mm). Near by it always is: in steps of
  2 to 4 mm the hem of somebody who only breathes was seen to go.
- Cost: an update of a 17-chain robe 0.04 ms, near by and farther off alike. What a coat costs a person a frame, against
  the same person without one: near by 60 to 70 us, where it had been 116 (most of that was telling the shader of the legs:
  `kchar_caps.gd` finds the joints and radii once an outfit and each joint's place once a call, 25 us for 85); farther off
  23 us standing and 25 walking, where it had been 15 and 23. Girder's whole frame, everybody in a coat, is the same within
  what two runs of the same code differ by; Skywatch's, with 53 people drawn, is 0.1 to 0.3 ms longer, by the posture.
- The far mesh (`kchar_far.gd`) has no chains: its cloth takes the body weights of the points of the chain it hung on,
  under the knee the shins', and trousers that a closed coat covers are cut off 10 cm above its hem.

`coat_hang_test.gd` (headless): the hang on a man and a woman in five garments each, near and far, sitting down, asleep,
and as the camera comes and goes, and what the shader is told of the legs. `chain_sway_test.gd` (headless, 7/7): at rest standing; the back swings out in a run, near and
far, and the front does not swing in; at rest when stopped and with it off. Still seen: a knee lifted forward makes a small
notch at the front hem (the shader's capsule), as before.
