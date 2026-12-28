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

## The cloth chains' crowd tier: `KCharFigure._crowd_cloth` (2026-12-01, rewritten 2026-12-24)

A figure stepped as a crowd figure (`step_crowd_lod`) runs no cloth step. Its chains are hung on the pose its clip has just
left, and the push shader is given the legs as they are in it, once a joint has moved (3 mm at the near pose, 10 mm past
it). One that stands still, or is drawn as its far mesh, is left be.

- **The hang** (`_chains_hang`): of each chain, the first link that ends below the hip joints hangs straight down as the
  garment was cut, facing as the hips do, from its own place on the hips. The links above it go with the body, those
  under it hang on in its line. One turn serves every chain bound to one joint.
- **Which way** (`_hang_way`): straight down for one who is up; along the body, as it was cut, once the thighs are level
  (one lies) or the hips upside down (a roll). The way turns at most 8 radians a second (`LAP_RATE`): one is down on the
  ground in a tenth of a second, and a hem set there at once went 80 cm in one step.
- **Over what is under it** (`_clear_of`, once an outfit): a chain that hangs over another garment is moved out clear of
  it as both were cut, so a shirt hangs outside the kilt under it.
- **The legs** (`_caps_prep` once an outfit, `_caps_set` each time): the shader pushes the cloth clear of the thighs and
  the shins, and draws a trouser leg in to the leg.
- **The lean**, at the near pose: out from the body by the air the figure's own motion makes on that chain's side (a third
  at the top joint, the rest shared down the chain so it curves; 0.11 rad a m/s, 0.75 rad at most), eased in and out over
  about a quarter second. A chain the air comes onto from behind does not lean in. With `chain_sway` off none leans.
- **One who sits, kneels, crouches or lunges** has a lap instead: the next section.
- The full step was tried for this (`_cloth_step` with `cloth` off: rigid hang, collisions, layering) and costs about 10 ms
  a robe a frame in GDScript, mostly the layering and the collisions; not a crowd's.

**What was wrong before 2026-12-24**, from where the full step ends (6.5 to 7.5 m) to the far mesh, and up close too where a
host solves no cloth (`cloth_hero_dist` 0: Esper, Skywatch, Ys, Erewhon, the bands and most others):

- **A long coat hung swept back on one who stood or walked**, the legs bare in front. The chains rode the spine, which the
  clips lean about 17 degrees forward (the full step's posture stands it up; the light step takes none): 0.35 to 0.40 m at
  a man's hem.
- **A walker's tight trousers were pinched to spikes at the shins**: the shader's capsules stayed where the last near step
  had left them.
- **The seat's two capsules pushed cloth into the body** at the back of a standing figure's hips. That is in the shader the
  full step shares (`kchar_push.gdshaderinc`); five outfits solved in full, standing and walking, look the same as before.
- **Hems sprang** as one sat down, fell or rolled. Of 283 clips in each of two outfits a hem went more than 45 cm in a
  thirtieth of a second in 140 of the 566; now in 7.

**Thighs under cloth as drawn** (the shader's push reckoned in; the 97 long garments of both bodies, past the near pose),
per cent, the mean and in brackets the worst garment, before and after: standing 94 (33) and 100 (100), walking 98 (83) and
100 (100), running 84 (33) and 100 (92), at an anvil 88 (42) and 100 (100), bent over a repair 86 (81) and 99 (94). (Reckon
the push in: the chains hang straight through a thigh that is only just raised, and posed alone a walker's kilt covers as
little as 83 where 96 is drawn.)

**Cost a step**, microseconds, headless, the mean of five outfits, before and after: at the near pose standing 113 and 30,
walking 127 and 39, running 153 and 39, seated 118 and 40; past it standing 8 and 12, walking 8 and 28, running 8 and 27,
seated 32 and 52. Most of the near pose's went on `_leg_caps` finding its joints and radii by name each step.

`crowd_hang_test.gd` (headless, 56/56; 13 of them before): both bodies, grown and nine years old, in coats, a shirt over a
kilt and a shirt over a skirt: hung from the hips as cut, over what is under them, the thighs covered, the trousers on the
legs at each step of a walk, hanging again after a seat, no hem springing. `chain_sway_test.gd` (headless, 8/8, in whichever
robe is in the checkout): at rest standing; the back swings out in a run and the front does not swing in; at rest when
stopped, when far off and with it off; one who sat close by leaves the lap behind walking on.

**Left as it is:**

- One bent double (`ual_harvest`) has the backs of the thighs bare: the cloth hangs straight down from the hips.
- A coat leaves the legs bare for a tenth or two of a second as its wearer falls.
- A full spin with a sword (`ual_sword_heavy`) still moves a hem up to 72 cm in a thirtieth of a second (121 before).
- A jog (`ual_jog`, which no town plays) bares part of the raised thigh: at the least 75 % of the thighs are under a kilt,
  62 % in the full step.
- On the middle meshes (20 to 24 m) a skirt can show through the tunic over it as its wearer walks, the full step's too.

## The lap: a seated crowd figure's cloth, `KCharFigure._chains_lap` (2026-12-24, two sessions' joined 2026-12-28)

Past its near pose a seated crowd figure's chains hung at their rest, down through the thighs: over 47 long garments (the
hem a fifth of the shin past the knee or more; both bodies, six seats) 26 to 35 % of a sitter's thighs were under cloth. At
its near pose each chain was turned as one line to clear the raised leg, and stood out past the knee like a tent, by up to
1.7 lengths of the thigh. Of the two cures, photographed side by side in four poses, the full step's own lap (`_lay_lap`) is
the tidier on whoever sits, and the other's, link by link, does for the poses the full step has no lap for.

- **When** (`_seated`), the hips upright: both thighs more than 45 degrees out from hanging and neither behind the figure
  (one sits, rides, rows, squats), or one of them before it, more than 57 degrees with the hips low (a lunge, a crouch) or
  more than 78 (one kneels, climbs), till it is under 41. Of the 539 clips 45 have a lap throughout and 157 for a part
  of the way; a walk or a run never has.
- **Whoever sits, on something or on the ground** (`_lap_frame`: the thighs out together, the trunk up, the weight behind the
  heels) has the strips where the full step lets them settle (`_lap_crowd`): along the thighs, over the knees and down, the
  back's sat on. On the ground, what reaches it lies out along it, gathered up. The shader is told which garments lie so
  (`kcLp`): it spans the cloth from thigh to thigh, and holds it over the floor (`kcLf`).
- **Whoever rides, kneels, squats or climbs** has each chain turned joint by joint. A link hangs from the one above it as the
  garment was cut, turned out from the body by the least that keeps it off the thighs, the knees and the shins (balls along
  them). A chain over a thigh goes the thigh's way. The lean for the air is added as above.
- **On its way** no link turns faster than 8 radians a second (`LAP_RATE`), 7 as the cloth is laid on a lap or let off it
  (`LAP_TURN`), and none is drawn along the one above it by more than half a metre a second (`LAP_DRAW`): laid at once, a hem
  sprang half a metre as its wearer sat down. What it is eased from is where the last lap put it (`_links_at`), not where the
  joint is found: the posture has moved that meanwhile (`_shift_joint`), and the strips went off a little further every step.
- **Where:** wherever the figure's own meshes are drawn, the near pose and the middle meshes. The lap is laid again only
  when a knee or an ankle has moved 12 mm from the hips.
- **The far mesh** (`KCharFar._cloth_rides`) hangs a chain's bones on the joints its garment is weighed to (the hips, the
  thighs, the shins; the shares cubed, so the heaviest leads), not on the hips or the spine the chain hangs from. That
  covers a sitter, and also a walker, whose legs came through a closed skirt there.
- **What hangs under a loose garment is drawn in** by 8 % of the thigh there (`KCharFar._hems`, `UNDER_IN`; 3.5 cm on a man):
  what the legs wear under a loose top, down to its hem, and the skin under both, to the knee at most. Near by the shader
  keeps the layers apart; decimated and without it they cut through each other. Of the trousers under five long coats 13 to
  47 % showed through, now 0 to 6 %; of the skin of grown thighs 9 to 44 % through four skirts and kilts and the top over
  them, now 0 to 3 % (cross-legged and on a camel 6 and 8 % in one of them).
- **Thighs under cloth**, before the joining (means a seat): past the near pose, the 47 long garments 26-35 % and 92-100 %,
  81 shorter ones 27-46 % and 78-83 %. In the far mesh, long garments: seated 26-37 % and 93-100 %, walking 81-87 % and
  100 % (after: 13 of them tried).
- **Thighs with cloth on them** (no farther than a hand over the skin), of one who sits cross-legged or talks on the ground,
  link by link and with the full step's lap: a long skirt 58-61 % and 92-97 %, a kilt to the knee 67-75 % and 61-81 %, two
  long coats 89-100 % (after).
- **Cost a step**, microseconds, the mean of five outfits, link by link and with the full step's lap, on one machine in turn:
  standing (50), walking (56) and running (55) at the near pose the same. Seated on a bench 29 and 28 to 56, drinking there 40
  and 52 to 90, talking on the ground 67 and 125; past the near pose 14 and 24, 23 and 32, 40 and 79. A far mesh whose
  garments are cached takes about 6.1 ms to build (5.8 before).

`crowd_lap_test.gd` (headless): grown men and women in a long coat, a kilt or a skirt, children of nine in the kilt or the
skirt: the thighs covered and the cloth falling from the knees at the near pose and past it, the far mesh of a sitter and of
a walker, nothing under a garment showing through it there. That the cloth hangs again once the figure is up is
`crowd_hang_test.gd`'s. `seated_lap_test.gd` (headless): the Beast Riders' elders on a stool and cross-legged, in the full step,
the near pose and past it: the coat laid on the lap, no strip folded or under the ground, hanging again once up; no lap in a
walk or a crouch; and a sitter who leans and shifts past the near pose never a leg far from under it. `ground_sit_test.gd`: on
the ground, the garment on the legs and over the floor as the shader draws it, and going down and up with its wearer.

**Left as it is:** in the last step of getting up from the ground, as the cloth goes back to hanging (or to the full step), a
long coat's hem still goes up to 29 cm in a thirtieth of a second (35 before): the strips lie over the forward leg till then.
