# From the slice to the rest of Krator

`README.md` beside this file says what the slice is and how it works. This is what it would take to bring the rest up to it, in the order
that pays best, with what was measured on the way and what was tried and dropped.

Figures marked (here) were measured on a four-core machine without a graphics card, drawing in software: they say what a thing costs to
make and how much there is to draw, never how fast it plays. No step carries a duration: none of them has been done yet, so there is
nothing to base one on.

## What the reference does that Krator did not

Read from the source of the game that set the bar (a small downhill longboard game):

1. **Clothes are cloth.** Simulated beforehand over every clip and played back as a mean and a few dozen shapes, with a coarse live net
   for the difference. Folds fall where gravity and the body put them, and change as the rider moves. A garment modelled on a body and
   skinned to it has none of that, and light alone does not put it back (tried: see "Tried and dropped").
2. **Motion is captured, then disturbed.** Real strides, some thirty springs on top, hips first, shoulders after, arms last, a head
   steadier than the chest, feet that do not slide.
3. **One palette.** Every scan is regraded toward the land's own colours: the ground keeps about a quarter of what its photograph had,
   a cliff about an eighth.
4. **Shade has a colour and a direction.** Sky above, warm ground below, traced beforehand; distance takes the colour of the sky behind it.
5. **Everything has something at the next smaller scale:** cliff, block, ledge, crack, lichen; meadow, tussock, blade; coat, fold, weave.

## What there is now

| | Where | Asked for with |
|---|---|---|
| The rim: land, light, sky, grade | `hero_rim.tscn` | its own scene |
| The man: body, clothes, hair, motion | `hero_walk.tscn`, `hero_studio.tscn` | their own scenes |
| Him in any world | `hero_stand_in.gd` | `--hero-pc` |
| Him on the preset's body, his clothes refitted | `hero_fit.gd` | the same, with a preset of another build |
| His motion on a preset's own figure | `hero_gait.gd` | `--hero-gait` |

Nothing changes in any world unless one of these is asked for.

## Steps

### 0. Time it on the owner's card

**Timed once, on 2026-12-23 at 4a3302e0d, and to be timed again:** what follows from it is built, and none of that has run on a card yet.
The owner's laptop, an RTX 5060 held at 40 W with a Core Ultra 7 255H, at 1920x1080, other programs running beside it:

| | High tier | Low tier |
|---|---|---|
| Frames a second | 25 to 29 | 26 to 30 |
| The card | 29 to 38 ms | 13 to 16 ms |
| The engine's own work on the processor | 30 to 34 ms | 30 to 35 ms |
| His script | 1.0 to 1.5 ms | the same |
| Video memory | 1,015 MB | 722 MB |

It loads in 5.1 s (20.8 the first time, when the pictures are compressed) and stands at 21,557 nodes. What came of it:

- **The processor's 30 ms: one line, called in every frame.** `hero_light.gd` told the engine how finely to read the sun's shadows, and the
  engine answers that call by throwing away every pipeline it has finished, even if nothing changed. Counted (here): 75 pipelines built again
  in each frame, none since the line runs only when the look changes. It fits what the timing could not explain, that the man cost 7 to 17 ms
  to draw in the slice and nothing in the high rift, where nobody makes that call. How much of the 30 ms goes on the laptop has to be read
  there. `tests/hero/hero_pace_test.gd` keeps it at none; `hero_perf.gd` prints it beside each time (`pipes`).
- **The look now follows the card** (`hero_pace.gd`). A tier's name cannot know a laptop's power limit, so the slice takes the card's own
  time at the start and gives things up a rung at a time until a frame fits 60 a second: finer edges and shadows first, then pixels (0.87,
  0.77), then half the shadow maps. `--tier=high` still draws all of it, whatever it takes.
- **He is built with the world**, not at his first step on screen, where building him stopped the game for about a second (`--hero-pc`).
- **The standing foot that crept** (the gait test's one failure there, 57 mm/s on a tall, thin man). The engine's shortest turn between two
  directions is no turn at all under a 25th of a degree. That is 0.6 mm at the end of a leg, and a held foot jumped by it. The legs now use
  an exact one (`arc` in `hero_motion.gd`): 36 to 43 mm/s on four builds here before, 0 on five now.

Left out one at a time on the high tier, the parts saved the card: the sun's shadows 10 to 15 ms, half the pixels 9 to 12, the grass 7 to 10;
rocks, bushes, wall, far land and the man 3 or less each; the grade nothing. They overlap, so they do not add up. The sky alone takes 3 to 5.

**The next run** (the first line fetches what it needs; the second is for the whole and its parts, the third prices each cheaper look
`hero_pace.gd` could take, or, with `--ask=rungs --shots` in its place, each rung it does take, with its picture; the last lets the slice
settle and times what it settled on):

```
git lfs pull --include="godot/data/hero/**"
python tools/harness.py lock --desc "hero slice timing" --priority --lane rtx '--' godot --path godot --resolution 1920x1080 --script res://tests/hero/hero_perf.gd
python tools/harness.py lock --desc "hero slice savings" --priority --lane rtx '--' godot --path godot --resolution 1920x1080 --script res://tests/hero/hero_perf.gd '--' --ask=savings --view=walking
python tools/harness.py lock --desc "hero slice settled" --priority --lane rtx '--' godot --path godot --resolution 1920x1080 --script res://tests/hero/hero_perf.gd '--' --tier=auto --view=walking
```

What to do next depends on it. If the processor is still over: the 9,762 rocks and their shadows are a node each, and the small ones could go
in tiles. If the card is: a plainer copy of him for the shadow maps, where he is 1.0 to 1.45 of 2.3 to 2.9 million triangles; the grass
thinned sooner; then the order of the rungs. For scale, `GROUND-SHADER-PERF.md` has the open world's ground alone at 10 to 11 ms on this same
card at 1600x900, so the rim has to come in as a replacement for that, not on top of it.

### 1. The motion on every player character

The nearest to done, and it touches every preset at once. The skating that this step was first for is gone without it (2026-12-23): a
player's figure, and the party's, takes its walk or its run by the speed it goes at and plays it at (that speed / the clip's own on its
own legs), `krator/character/kchar_stride.gd`. The foot that bears it then drifts under 4 cm a step from 1.5 to 6.5 m/s on a man, a woman,
a tall man, a short woman and a giant (`tests/character/walker_feet_test.gd`), where at the 6 m/s the worlds' walker goes without Shift it
slid some 2 m a step in a walk. (That speed stays, as a run: the owner, 2026-12-23.) With Shift no clip keeps up: 1 to 44 cm a step at Skywatch's 11.8 m/s, some 2 m at a region's 30.
The run, now what a walker is mostly seen in, threw its heels up to its own seat, the shin 54 degrees over level, and out through the tail
of any long coat: the shin now comes to level and no further, as the captured runner's does (`_low_heel` in `kchar_figure.gd`; for everyone
who runs, and nothing of the leg that bears is changed).

A fighter's feet hold too, on a `KFightBody` with no fight on and in one (2026-12-23; the same test): 0.4 to 1.7 cm a step, where in a
running game a run slid 50 to 68, a walk 25 to 44 and a guarded advance 10 to 24. In a fight the brain has the figure's clock, so
`kparty_combat.gd` `_pose` gives it the pace (`legs_rate`) and how long the body has gone (`legs_dt`), and it takes them only while it
stands or closes in: every blow lands on the frame it did. Two things still slide, for the player and the party as well: the quarter second
in which a gait fades in or a run drops to a walk, the foot going with the body, which in a fight is about half the time on the legs; and a
step to the side or back, 3 % of it, nearly all while the body turns about. No clip is right for those: `walk_back` (some 1.5 m/s by the
man's foot) is there and not used, and `fight_step_l` and `fight_step_r` go as far ahead as they go aside. Missing are loops that walk and
run straight to the left and to the right, and a run backwards. One walked by hand in first person faces where it looks and needs them most.

The fight's clock was put right the same day, at the owner's word (`tests/fight_pace_test.gd`). In a running game every brain in a fight was
ticked twice a frame, by `combat.step` and by its director's own `_process`, which `kparty_combat.gd` `setup` switched off before the
director was in the tree: Godot switches a script's `_process` on when its node gets ready, whatever was set before. So a blow landed in
half its clip's time, and a beast's while its clip, which went at its right speed, was not half way to the strike; stamina, bleeding and
statuses ran twice as fast; and a fight went on through a pause. It is ticked once now, as the headless tests always had it, and a blow
takes about twice as long as it did. What fighters think, wait and walk between blows was never doubled, so a bout in the arena is up to
three fifths longer, not twice as long.

One thing it tipped, the arena's cards: from one blow to the next less of the shell beetle's time is that clock's than of a man's (1.8 s to
2.4). At the owner's word (2026-12-24) the beetle's blows were made a twenty-fifth lighter than its bulk makes them (`hit`, in its row in
`kcombat_bestiary.gd`) and the champion tougher; then the pit was made to hold its fighters, and no fighter gives ground for ever any more
(`arena/README.md`, "The pit holds its fighters"; `kcombat_ai.gd`, `kcombat_director.gd`). The counts all this was set by were fought by men
without their outfits, and an outfit is armour in a fight. So the same day all eight cards were set once more, on the arena's own bouts and
each to its odds, by numbers that are the pit's alone (`thunderdome_arena.gd` `_skills`, `_beast`): `arena/README.md`, "The odds".

What the captured motion still adds: feet that hold to under half a centimetre and lie on the ground as it slopes, gaits blended with the
speed and not switched, and a lean into turns and stops. Heels that come down were on this list too: the walk clip carried each bearing heel
8 to 9 cm up, on the man and the woman alike, a tiptoe. It is put right for everybody as the clips are loaded (2026-12-23,
`krator/character/kchar_tread.gd`): a step lands on the heel, lies flat and leaves by the toes.

`--hero-gait` holds on the man at three heights (about 1.45, 1.65 and 2 m) and on the woman (`tests/hero/hero_gait_test.gd`). Left: a look
at each preset standing and walking, then on by default for walkers. It adds well under 1 ms a figure in script on the owner's laptop (2 to
3 ms here), so it is for the player and a few people near by. A crowd would need the solver moved out of script. (The figures themselves
are the dearer part: about 6 ms of script for the player's and 13 to 16 for a party of three, with these changes or without.)

### 2. The shade and the grade in every world

`hero_light.gd` (a sky and a ground colour read from the sky, haze that takes the sky's colour) and `hero_grade.gd` (exposure read from the
frame, local tone, a white balance each for near sun, near shade and distance) are the rim's own. Each world has its ambient tuned
against the old look, so they go in one world at a time, with a shot before and after, by day, at dusk, at night and in the daily eclipse.
In those dark hours the sky's own colours leave the ground nearly black. What brought it back on the rim: the light `sky.gd` gives a night
(`night` and `ring` in `hero_light.gd`) and room for the exposure to rise (`most` in `hero_grade.gd`), with nothing glowing of itself.

**Greater Xanadu has the grade (2026-12-25; `godot/xanadu/xa_look.gd` `DAY`, `--old-light` for the look before it).** With numbers of its own, by day only: the
sun up to 2.6 times as strong when it is low and 1.7 when it is high, the exposure let up to `most` where one stands in a mountain's shade, and in that
shade the light sunlit ground throws back (`fill`). It is laid on after `sky.gd` has set the hour (`sky.dress`), so another world can take it with a table of
its own. Left there as they were: dawn, night and the eclipse.

One line of it is free: `directional_shadow_pancake_size` at 1 m in place of the engine's 20 took the lit specks out of the shade on his
hands, cuffs and boots. It matters only where the sun has a width, which in `look.gd` is the `photo` tier. Not tried there.

### 3. Clothes for the player characters

For each outfit: a cut (flat pieces and their seams, a function a garment in `tools/hero_cloth/pattern.py`; four garments are 270 lines
with the helpers), a simulation through every gait and through wind, a bake. Measured (here): 13 minutes of simulation (a quarter of that
since 2026-12-24, `fast.py`), 4 of leather, baking and export. The four garments come to 41 MB, 24 of it the long coat's shapes. The
machine is not the slow part: this one outfit went through five full rounds of simulation after a string of trial runs, to get the cut
right. The fifth was for two faults that had stood in every picture until someone looked closely: a cuff that hung beside its wrist, and a
back stretched to twice its length at a run. Allow for that look, close and from all sides, with the stretch drawn on the pattern, before an
outfit is called done.

**Clothes that fit any body**, in stages, each better than the last. The first two are done.

1. **Refit (done, 2026-12-23: `hero_fit.gd`, `tools/hero_cloth/fit.py`).** Everything worn goes the way of the skin under it, on every body and
   every end of every slider, when he is built. Skin, joints, eyes, hair, boots and belt too. It costs 9.3 MB once, not a file per body, and
   0.02 to 0.2 s at the start. The room between cloth and skin shrinks by 3.3 mm at the worst of 18 builds; the clothes unfitted stood 30 to
   107 mm inside the heaviest. What it does not do is drape again: the folds are the first man's.
2. **Folds of its own (done, 2026-12-24: `tools/hero_cloth/regrade.py`; the game: `hero_fit.gd`, `folds`; off: `--no-folds`).** The cut let out or
   taken in to the body, and the cloth let fall again from where the refit has it. **59 to 76 s a body** (here, two processes on a loaded machine),
   unattended, and half a minute once for all, where a whole bake was put at 17 minutes. 10 MB a body in place of 41. It needs no thought:
   a build without a file wears the refit. Against one full simulation of a heavy, strong, tall man the coat is 12 to 14 mm off (half of its points;
   the refit 23 to 29), and the trousers hardly come through the skirt any more (0.1 in 1,000 of its pixels over all paces, none at a walk; the refit 8).
   It has 5 to 6 folds round the hem where the simulation has 6 to 7. From behind, at a jog and a run, the band of the side vent no longer comes through
   the back panel. Where a skirt still goes through itself there more than the refit's does, the tool gives it the refit's folds back at that gait and
   says so (of four bodies tried, the heavy woman's run). `tools/hero_cloth/README.md`, "Folds of its own".
3. **Which figures get a file.** The 28 player characters (`RECRUITABLE_PC_SPECS`) are 28 builds: about half an hour of one unattended run and 280 MB
   in git LFS. Two are made so far, to try it by: that heavy man and the plain woman, neither of them a player character. Not run for the rest, because
   the size is the owner's to say, and because a change to the outfit makes every file anew. A character the player makes gets the refit; the same
   tool could run in the background when they save it, but it is Python, and nothing of it ships with the game.
4. **Blend.** The files of a few bodies a sex, their shapes mixed by the sliders, for characters the player makes. The shapes are linear, which is
   why it should work; a belt is where I would expect it to fail first. Not tried, and less needed now that a file is a minute's work.

Beside those, the older clothes: the 6,600 pieces of the wardrobe already follow the sliders (they were made on a body that does), so nothing above is
for them. Their trouble is that they have no folds of their own; that is this step's cutting and simulating, an outfit at a time.

- Hair as strands goes with it: 25,000 for the crop, grown from the scalp by a script, not modelled.

### 4. Skin and faces

The library has no human skin close up (`core/materials/PROMPTS-NEEDED.md`, section 110); until it has, the pores come from a script. The
hero's own head moves only its eyes and lids. `KCharFigure` already has talking and brow shapes; his head wants the same.

### 5. The land, region by region

**Greater Xanadu has its own plan: `openworld/xanadu-sphere/PLAN-TERRAIN-ROLLOUT.md` (2026-12-23).** Points 1 and 2 below are built there
as a table, a row a biome and a row a border, and run on the real land behind `-- --drawn --soils`. Its steps T2, T4 and T5 are points 4
and 3.

Most of the rim's recipe does not depend on the rim: six regraded soils laid over one another by their relief, grass and stones placed by
the vertex stage from cover maps, scanned boulders with their light traced into them, the far land worked out in the pixel. To bring it
to `es_ground.gdshader`:

1. The cover maps for a region from its climate fields, in place of the rim's hand-tuned ones.
2. The same six soil slots with a regraded set for each biome.
3. Cliffs where the scale model is steep. This is the hard one: the rim's wall was made for this one place, with 670 m of it in close
   detail. Pieces of wall that meet without a seam are something `bake_wall.py` cannot make yet.
4. Grass and stones replace the near ring only; the far ring keeps what it has.
5. The region's own plants. The rim was dressed as dry grassland, after the reference; today it is a green meadow under giant trees in
   blossom. Those trees and flowers need what the grass got: colours from the land's own palette, shade worked into the crowns, blades and
   leaves that hold up at a metre. Not started, and until it is, a region would gain good ground and lose its look.
6. The gate at each step is `tests/ground_shader_perf.gd`, on the owner's card.

### 6. The moves he does not have

Jump, land, climb, sit, ride, swim, fight, carry. Each needs a capture or two and a rule for when it may start; the springs and the foot
solver serve all of them. Until a move exists the figure's own clip plays it, as in a saddle now.

## Tried and dropped

- **The hero's light on the garments Krator has.** The cloth and skin terms (a soft edge to the light, fibres against the sun, red bleeding
  past the shadow) were put on `kchar_push` and `kchar_skin` behind a switch and shot against the plain ones from four sides in a low sun.
  The skin came out a little softer and some white specks went; otherwise the clothes could hardly be told apart, and the knit's stripes
  got harsher where the light grazes it. What those garments lack is folds, seams and an edge with a thickness, and that is in the mesh.
  Taken out again. The garments in that container were an older export: worth one more look with the current ones.
- **The rim's grade over the open world as it is.** Tried on the high rift's meadow at five in the afternoon: the grass and the lit ground
  came alive, but the trees in shade went black and the sky by the horizon burnt out. It is tuned to the rim's own shade and haze, so it
  has to follow them into a world, with that world's own numbers (step 2; done since for Greater Xanadu).
- **Instances for rocks.** One level of detail for the whole batch, so ten times the triangles. A node for each rock lets the engine choose.

Decided against without trying: a cloth solver running in the game for the whole outfit. The small folds need tens of thousands of
points, and a stored shape can be looked at and corrected before it ships.
