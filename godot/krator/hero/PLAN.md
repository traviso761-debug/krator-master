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
| His motion on a preset's own figure | `hero_gait.gd` | `--hero-gait` |

Nothing changes in any world unless one of these is asked for.

## Steps

### 0. Time it on the owner's card

Nothing after this should start before it: nobody has seen the slice run on a graphics card. One command walks and runs him along the path
at 1920x1080 and prints what the whole costs and what each part saves when it is left out (`tests/hero/hero_perf.gd` has the options):

```
git lfs pull --include="godot/data/hero/**"
python tools/harness.py lock --desc "hero slice timing" --priority --lane rtx '--' godot --path godot --resolution 1920x1080 --script res://tests/hero/hero_perf.gd
```

For scale, `GROUND-SHADER-PERF.md` has the open world's ground alone at 10 to 11 ms on an RTX 5060 Laptop at 1600x900, so the rim has to
come in as a replacement for that, not on top of it. If it does not fit, give things up in this order: the grass's far tiles, the sun's last
shadow split, coarser rocks sooner, the cloth's middle points beyond a few metres. What there is to draw (here): behind him where he starts,
at least 5.2 million triangles in 860 draws and 2.8 million more in 580 for the shadows, 0.46 million of it him, and as many again in each
shadow map he is in.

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

The fight's clock was put right the same day, at the owner's word (`tests/fight_clock_test.gd`). In a running game every brain in a fight was
ticked twice a frame, by `combat.step` and by its director's own `_process`, which `kparty_combat.gd` `setup` switched off before the
director was in the tree: Godot switches a script's `_process` on when its node gets ready, whatever was set before. So a blow landed in
half its clip's time, and a beast's while its clip, which went at its right speed, was not half way to the strike; stamina, bleeding and
statuses ran twice as fast; and a fight went on through a pause. It is ticked once now, as the headless tests always had it, and a blow
takes about twice as long as it did. What fighters think, wait and walk between blows was never doubled, so a bout in the arena is up to
three fifths longer, not twice as long.

One thing it tipped. From one blow to the next less of the shell beetle's time is that clock's than of a man's (1.8 s to 2.4), so he used
to get in a quarter more blows than it, and now they strike as often: with the arena's weapons one blade beat it in 39 bouts of 40, and
then in 10, where the arena's own odds (`arena_plan.gd` `STR`) give him 14. So its blows are a twenty-fifth lighter than its bulk makes them
(2026-12-24, at the owner's word; `hit`, in its row in `kcombat_bestiary.gd`), and he wins 17 of those 40, or 53 of 140 with a hundred more.
Its shell and its hit points are what they were, so a ridden one is as hard to kill.

The champion's card against that beetle and a lizard was not the beetle's to mend. He goes for the beetle, the nearer of the two, and is
felled while he is still at its shell: he won 6 bouts of 140, where the odds give him 35, and none of 40 against a beetle whose blows did no
harm at all. So he is tougher in the arena, 90 where he was 70 (the same day, at the owner's word; `thunderdome_arena.gd` `_skills`), and
wins 31 of 140. More are drawn, 20 where it was 8: he breaks and outruns them more often. His other two cards he still loses every time.

Then, the same day and at the owner's word, the pit was made to hold its fighters, and no fighter gives ground for ever any more
(`arena/README.md`, "The pit holds its fighters"; `kcombat_ai.gd`, `kcombat_director.gd`). Hardly a bout goes undecided now, at 60 steps a
second or at the 20 of a full house. But he can no longer outrun them, and beasts strike more often: he won 16 bouts of 100. So his guard in
the arena is 84 where it was 66, and he wins 24 of those 100, or 54 of 240 in all. The man against the beetle wins 52 of 120.

What the captured motion still adds: feet that hold to under half a centimetre and lie on the ground as it slopes, gaits blended with the
speed and not switched, a lean into turns and stops, and heels that come down. (The walk clip carries each bearing heel 8 to 9 cm up, on
the man and the woman alike: a tiptoe. Worth a repair of its own, whatever becomes of this step.)

`--hero-gait` holds on the man at three heights (about 1.45, 1.65 and 2 m) and on the woman (`tests/hero/hero_gait_test.gd`). Left: a look
at each preset standing and walking, then on by default for walkers. It costs 2 to 3 ms a figure in script (here), so it is for the player
and a few people near by. A crowd would need the solver moved out of script.

### 2. The shade and the grade in every world

`hero_light.gd` (a sky and a ground colour read from the sky, haze that takes the sky's colour) and `hero_grade.gd` (exposure read from the
frame, local tone, a white balance each for near sun, near shade and distance) are the rim's own. Each world has its ambient tuned
against the old look, so they go in one world at a time, with a shot before and after, by day, at dusk, at night and in the daily eclipse.
In those dark hours the sky's own colours leave the ground nearly black. What brought it back on the rim: the light `sky.gd` gives a night
(`night` and `ring` in `hero_light.gd`) and room for the exposure to rise (`most` in `hero_grade.gd`), with nothing glowing of itself.

One line of it is free: `directional_shadow_pancake_size` at 1 m in place of the engine's 20 took the lit specks out of the shade on his
hands, cuffs and boots. It matters only where the sun has a width, which in `look.gd` is the `photo` tier. Not tried there.

### 3. Clothes for the player characters

For each outfit: a cut (flat pieces and their seams, a function a garment in `tools/hero_cloth/pattern.py`; four garments are 270 lines
with the helpers), a simulation through every gait and through wind, a bake. Measured (here): 13 minutes of simulation, 4 of leather,
baking and export. The four garments come to 41 MB, 24 of it the long coat's shapes. The machine is not the slow part: this one outfit
went through five full rounds of simulation after a string of trial runs, to get the cut right. The fifth was for two faults that had stood
in every picture until someone looked closely: a cuff that hung beside its wrist, and a back stretched to twice its length at a run. Allow
for that look, close and from all sides, with the stretch drawn on the pattern, before an outfit is called done.

- The recruitable characters have fixed bodies, so each can be simulated on its own body: no blending, no compromise.
- For characters the player makes with sliders: simulate each outfit on a few bodies a sex and mix the shapes by build. Not tried. The
  shapes are linear, which is why it should work; a belt is where I would expect it to fail first.
- 28 characters at 41 MB are over a gigabyte. Half the points (the run time puts one in the middle of every edge anyway) and 40 shapes
  on the coat in place of 72 come to about 15 MB each by arithmetic. Not tried either: it needs looking at.
- Hair as strands goes with it: 25,000 for the crop, grown from the scalp by a script, not modelled.

### 4. Skin and faces

The library has no human skin close up (`core/materials/PROMPTS-NEEDED.md`, section 109); until it has, the pores come from a script. The
hero's own head moves only its eyes and lids. `KCharFigure` already has talking and brow shapes; his head wants the same.

### 5. The land, region by region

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
  has to follow them into a world, with that world's own numbers (step 2).
- **Instances for rocks.** One level of detail for the whole batch, so ten times the triangles. A node for each rock lets the engine choose.

Decided against without trying: a cloth solver running in the game for the whole outfit. The small folds need tens of thousands of
points, and a stored shape can be looked at and corrected before it ships.
