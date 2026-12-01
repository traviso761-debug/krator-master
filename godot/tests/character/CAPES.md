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
  tier) runs it. A crowd figure wears the skinned cape.

`cape_test.gd` (headless, 7/7): the sheet is made; standing it hangs by its animated place; run at 4.6 m/s the hem trails
0.22 m; nothing goes in past the backstop (4.0 mm); stopped it settles; off, the shader is not handed it. About 0.8 ms a
step headless, 2.3 ms in the windowed run. `cape_shots.gd` shoots a script of moves (stand, walk, run, stop, turn, run).

## Not done

- The **twin banner** and other back pieces whose UV is not the grid (516 vertices, an atlas) are not made sheets.
- **Ribbons and tassels**: nothing yet (two-chain strips with twist, by the research).
- **Skirts and kilts** (the reef champion's is skinned a third to each thigh and reads as bloomers): the same solver
  wants a ring round the hips, a target carried by the hips alone and a parameter a vertex can be found by; its mesh is
  an atlas of parts, not a grid.
- The **crowd tier**: no sway or baked cycle; the cape is the board at a distance.
- GDScript: a few caped heroes, not a crowd.
