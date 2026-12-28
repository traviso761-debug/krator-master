# How many people can be on screen (the crowd's stress test, 2026-11-30)

The owner, 2026-11-30: *"let's do a stress test and probe the maximum number of npcs we can functionally have on screen
and work on increasing that number."*

The people are `krator/sim_crowd.gd`'s external pool: the rigged, dressed figures (`KCharFigure`, `crowd_lite`) that
Esper, Solta and the Bowl's bands draw. The test is `godot/tests/perf/crowd_stress.gd`.

## The test

```
python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/perf/crowd_stress.gd
```

A bare ground, a sun with shadows, the camera at eye height. N Dasri stand (three in five) and walk (two in five) in the
camera's view between 4 m and 90 m, spread evenly by area, every one bound and stepped each frame. For each N: 60 warm-up
frames, 200 measured, vsync off, three passes (everything; the pool not stepped; the sun's shadows off). The ceilings it
prints are the largest N whose frame time p95 is under 16.7 ms (60 fps) and under 33.3 ms (30 fps).

`CROWD_N` sets the levels, `CROWD_FAR` the field's far edge, `CROWD_ARGS` the crowd's switches (`key=value,...`),
`CROWD_SHOT` a path stem for a picture of each level, `CROWD_OUT` a JSON of the numbers.

The field is harder than a town: 6 % of the figures are within 22 m (60 of 1,000), which no street has.

## What a figure cost, as found

| | A figure, at any distance |
|---|---|
| Triangles | about 45,000 (the body alone 26,800, under its clothes) |
| Meshes and draw calls | 10 to 11 `MeshInstance3D`, 14 surfaces, each drawn again in every shadow cascade that reaches it |
| Skeleton | 185 to 218 joints; every one of its meshes takes the whole pose again on each update, shown or hidden |
| Pose | 15 microseconds a step far off, 150 with the near pose (hands on props, the garments' caps) within 18 m |
| Memory | about 1 MB, and 1.2 MB of video memory |
| Spawning | 100 to 200 ms each (1,000 take two to three minutes) |

## The numbers (RTX 5060 laptop, 1600x900; the machine's other GPU lanes busy with other sessions' verifies)

Frame time, p50 / p95, in milliseconds:

| People | Before | After |
|---|---|---|
| 100 | 10.6 / 18.3 | |
| 200 | 21.2 / 38.1 | 9.1 / 10.4 |
| 300 | 33.1 / 56.5 | |
| 400 | 53.3 / 71.7 | 16.8 / 23.0 |
| 600 | 141 / 179 | 21.3 / 24.7 |
| 800 | | 28.7 / 32.5 |
| 1,000 | | 41.2 / 46.4 |
| 1,500 | | 63.9 / 74.0 |
| 2,000 | | 77.1 / 89.8 |

| Ceiling | Before | After |
|---|---|---|
| 60 fps by the median frame | about 150 | just under 400 |
| 60 fps by p95 (the gate's rule) | under 100 | 200 |
| 30 fps by the median frame | 300 | 800 |
| 30 fps by p95 | 100 | 800 |

"After" is `far_mesh_dist=22, far_share_dist=38, near_ik_max=12`. The 600 row's "before" is from the first run, whose
test loop was heavier (see "What did not help").

In the builds: **Esper's gate passes for the first time with the full pool** (84 slots, from 48: the market at noon
p95 9.2 ms with 66 people drawn; it was 19.5 ms with 44), and **a band's whole 58-70 people are drawn** (the pool 72,
from 24) for 1.9 to 4.7 ms a frame.

## What was built

All of it is off unless a host asks (`far_mesh_dist` is 0 by default), so every other caller of the crowd is unchanged.

1. **The far mesh** (`krator/character/kchar_far.gd`; `sim_crowd.far_mesh_dist`). Past 22 m a figure is drawn as one
   mesh on its own skeleton: every worn piece decimated to about 7 % of its triangles (`ImporterMesh`'s LODs; the
   topology cached per piece), the skin hidden under the clothes dropped, each vertex coloured from its texture at its
   UV, one surface, one material, one skin of about 22 binds (the fingers' and the face's weights folded onto the hand
   and the head, the cloth chains' onto the legs: below, "The far mesh's coats"). The figure's own meshes are hidden **and taken off the skeleton**:
   hidden, they still took every pose. A far mesh takes about 12 ms to build once its pieces are cached; a host builds
   them over the frames they are first wanted in (4 ms a frame), or all at once (`build_far_meshes()`).
2. **Pose pacing.** A far figure's pose runs thirty times a second to 38 m, ten to 60 m, five beyond, each figure on its
   own phase so the updates are spread over the frames (p95 fell from about 1.7 times the median to about 1.15). Past 60 m
   a figure is looked at every third frame.
3. **Shared poses** (`sim_crowd.far_share_dist`). Crowd figures of one body are one skeleton (the crowd takes no morph),
   so past 38 m the far meshes of one body playing the same looping clip hang on one posed skeleton, six phases a clip:
   a distant crowd runs no animation of its own. A figure holding a prop, or playing a clip that plays once, keeps its
   own. Figures dressed alike share one `Skin`, so a shared skeleton feeds them from one upload.
4. **A cap on the near pose** (`sim_crowd.near_ik_max`): at most so many figures a frame get the 150-microsecond near
   pose; the rest within 18 m get the plain one.
5. **`cull_dist`**: a host with far meshes can draw its people past the pool's 98 m (the bands: 160 m).

`godot/tests/character/far_mesh_test.gd` (headless, 9/9) checks the mesh, the swap both ways, the shared poses, and that
nothing is built when the switch is off.

## What did not help

- A second animation library without the fingers' and the face's tracks: the clips already carry 23 tracks. Taken out.
- Micro-savings in the pool's loop (one camera lookup a frame, no transform set on a figure standing still): within the
  noise. Kept, since they change nothing.
- The first runs' "step" time was partly the test's own loop (a placement worked out for every figure every frame). The
  test now works each figure's place out once; the baseline was run again that way.

## What limits it now, and what would lift it

- **Near figures.** Within 22 m a figure is still 45,000 triangles and 14 draw calls, drawn again in each shadow
  cascade. A middle mesh for 10-22 m (the pieces merged, textures kept, a third of the triangles) would cut the draw
  calls of a street by half again. This is the next step for a market square.
- **The pool's loop** is GDScript: about 10 microseconds a figure a frame on average. Past about 2,000
  people the far tier wants one `MultiMesh` with a baked vertex-animation texture, not a node a person.
- **Spawning**: 100 to 200 ms a figure (the materials and the skin's hidden regions), so a thousand people take two to
  three minutes to load. A host needs to spread it, or the figures need a shared material per outfit.
- **Memory**: about 1.3 GB and 1.15 GB of video memory for a thousand figures (2.1 GB and 1.7 GB for two thousand).
- A far mesh has no cloth solve, no garment push, no gaze, and no shadow (the pool casts none past 28 m anyway).

## The far mesh mended and the middle mesh (2026-11-30, later the same day)

`tests/perf/far_compare_shots.gd` stands the full figure, the middle mesh and the far mesh side by side (3 m, 10 m, 16 m,
22 m). It showed the first far mesh's skirts collapsed to flat panels and its headdresses gone: worn pieces cut to 7 % and
under. **The far mesh now keeps 24 % of a worn piece** (`TARGET_WORN`; the body stays at 10 %, a piece never under 320
triangles, and never a LOD under two thirds of its target): skirts, hoods and baskets hold their shape. A far figure is
still under a fifth of the full one (the worst 19 %); the 200 and 400 rows did not move (9.2 / 11.2 and 15.1 / 17.8 ms).

**The middle mesh** (`krator/character/kchar_mid.gd`; `sim_crowd.mid_mesh_dist`, 0 = off): between it and the far mesh a
figure wears each piece at about half its triangles (51 %), on the same vertices, materials, textures and skin, so at 3 m
it is hard to tell from the full figure. One mid mesh a piece, shared by everyone who wears it. Measured with
`mid_mesh_dist=9`: 20 % fewer triangles in the frame (3.42 M to 2.73 M at 200; 6.78 M to 5.38 M at 400), but the frame
time did not clearly move (200: 9.2 to 8.0 ms; 400: 15.1 to 17.1 ms, inside the noise of a shared machine). Triangles are
not what limits the near figures: their 14 draw calls each, their skinning and the pool's loop are. So it is left **off**
in every build; the next lever for the near tier is merging a figure's pieces into fewer draws (a texture atlas an
outfit), not fewer triangles.

## The far mesh's coats (2026-12-24)

A coat's cloth joints were folded onto the joint they hang from, the hips or the waist, so a far figure's coat was a stiff
tube: it stood out behind whoever sat or bent, and a walker's thighs came through its front. **What hangs on cloth joints is
now given to the legs when the mesh is built** (`_with_legs`), as trousers are bound: from the hip joints down the thighs and
the shins, the two sides mixed across the middle; a cape the same, and what hangs from the head stays with it. It takes no
work a frame and none of the cloth's joints, so a far figure still takes a shared pose. Two things more, both at the build:

- The decimation is shown a coat bowed forward (`BOW`). Of a straight robe it kept a waist and a hem, 0.27 m without a row of
  vertices, and that does not bend over a lap; now no gap is over 0.10 m.
- What the coat covers is drawn in from its hem up (`UNDER`: trousers 3 cm, the skin in them 6), as the near figure's shader
  does it. A decimated coat lies closer on them than they on the leg, and they showed through it in patches at the hips.

How far the skirts stand off the thighs and shins at the worst, the middle of sixteen people in eight Dasri and Beast Rider
outfits: sitting on a chair 0.54 m before and 0.26 m now, cross-legged 0.50 and 0.20, harvesting 0.49 and 0.24, walking 0.28
and 0.21. A build costs what it did (headless on a 4-core cloud machine, the two in turn, twice: a dress's first 84 and 74 ms
before, 82 and 73 now; again 10.6 and 9.5 before, 10.5 and 9.2 now). `far_mesh_test.gd` (headless, 20/20) checks each of
these, and that a coat left on the hips would fail it.
