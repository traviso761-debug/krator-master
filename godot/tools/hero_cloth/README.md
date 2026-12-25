# hero_cloth: tailoring for the hero

Clothes cut from flat patterns, sewn, put on the body and simulated through real motion, then stored as a small set of shapes a
shader plays back. Nothing here runs in the game.

| File | What |
|---|---|
| `pattern.py` | the cutting table: tunic, trousers, scarf, as flat panels in metres, with their seams and where they start on the body |
| `solver.py` | the cloth: position-based dynamics in numba. Wool's stretch, bias, bend and weight; contact with the skin, with what is worn beneath and with itself |
| `fast.py` | the same frame, step for step, in one compiled function: a quarter of the time. `solver.py` runs it; `KRATOR_CLOTH=old` runs the one it was measured by |
| `stage.py`, `herolib.py` | the moving body, glTF reading, skinning |
| `dress.py` | dresses him and runs a part of the motion: `idle`, `walks`, `runs` or `gusts` |
| `leather.py` | boots and belt, as distance fields round the body's own foot and the gathered tunic |
| `bake.py` | carries every frame back to the rest pose and reduces it to an average and 32 to 72 shapes a garment; normals, the light that reaches each point (traced with Embree) and the squeeze of the weave are fitted to the same amounts, and so is the answer to wind |
| `hair.py` | the crop, the beard, the brows and the lashes, grown strand by strand from his own skin |
| `tex.py` | weave and hide from the material library, the woven bands and roundels drawn thread by thread, the face map, skin's relief |
| `export.py` | everything into one file, `godot/data/hero/char/hero.bin`, and the textures beside it |
| `fit.py` | what lets all of it follow another build: `godot/data/hero/char/fit.bin`, read by `krator/hero/hero_fit.gd` |
| `regrade.py` | folds of its own for one build, in about a minute: `godot/data/hero/char/folds/<name>.bin`, read by `krator/hero/hero_fit.gd` |

## A whole bake

`<body>` and `<anims>` are `base.glb` and `anims_trade.glb` of the character pieces (`godot/data/characters/pieces/mpfb_male/`, not in git);
`gaits.npz` comes from `../hero_motion/gaits.py`. Python with numpy, scipy, numba, scikit-image, libigl (built with Embree) and Pillow.

```
python tex.py <repo root> <body> <godot/data/hero/char/tex>
for part in idle walks runs gusts: python dress.py <body> <anims> gaits.npz sim/ $part      # one thread each; 13 min for the lot on four slow cores with the old solver, a quarter of that by `fast.py`
python leather.py <body> <anims> kit.npz sim/sim_idle.npz
python hair.py <body> <anims> hair.npz
python bake.py <body> <anims> gaits.npz sim/ kit.npz bake.npz                               # 3 min
python export.py <body> <anims> gaits.npz kit.npz hair.npz bake.npz <godot/data/hero/char/hero.bin> <godot/data/hero/char/tex>
python fit.py <man.glb> <man.morph.bin> <woman.glb> <woman.morph.bin> <godot/data/characters> <hero.bin> <godot/data/hero/char/fit.bin>    # 35 s
```

What the shapes lose against the simulation (2026-12-23, over 1,307 frames; how far off the points are, half of them and 95 in 100):
braccae 0.6 and 4.7 mm, tunica 2.5 and 11 mm, focale 0.7 and 4.8 mm, lacinia 2.3 and 10.2 mm.

A new outfit is a new cutting table in `pattern.py` and a row a garment in `hero_char.gd`'s `STUFF`. The tunic's side vents
have their facing drawn by the shader: move the cut (`slitR`) and move `vent()` in `hero_cloth.gdshader` with it.

## Other bodies

The clothes are simulated on one man. `fit.py` lets them follow any other build: Krator's man, woman and giant are one mesh of 13,380 points
in one order, so a build is a way those points went, and each point worn goes the way of the skin round it. It listens to 14 of 2,200 points
spread over the skin (a local fit, linear in where they went) and takes the slope of that fit too, which turns and stretches the cloth's own
directions. The game sums it once, when he is built or the preset changes: one matrix a point, laid on the rest shape before the bones
carry it. A new outfit on the same man needs this run again after `export.py`, no new simulation (boots, belt and the coat whose skirt the hands
hang beside are named in `fit.py`). The bodies are `base.glb` and `base.morph.bin` as `core/charactermodels` makes them; the second holds
where the sliders take each point, and neither is in git.

What it keeps from the bake: how many folds there are, where they fall and how they move. What it cannot do: a wide man's skirt is not cut
with more cloth, so it does not fall in more folds; a sleeve on a thick arm is as loose as it was, not looser. That is what `regrade.py` is for.

`python fit.py --check ... fit.bin` lays everything on 18 builds at the ends of the sliders and measures (2026-12-23): the room between cloth
and skin shrinks by 3.3 mm at the worst (a heavy, strong, tall man) and by under 2.5 on nearly all; no thread's edge grows past 1.48 of its
length, and that where the skin under it grows as much. The clothes as they were, on that same man, stand 30 to 107 mm inside him; the
check sees that too.

- **Which limb a point listens to matters more than how many points.** Let free, the scarf took its way from the upper arms and stretched to
  twice its length on the tallest man; a skirt's hem beside a wrist took a share of the forearm and flickered. `limbs` in `fit.py`.
- **The arms have to be told too.** On narrow shoulders and wide hips the hands hang in the skirt. `fit.py` measures how far each build's hand
  is from its own skirt (`room`), and `hero_motion.gd` holds the arms out by that much, whole when standing and half when walking.

## Folds of its own

One command for one build or a list of them. A build is a character record as `krator/character/kchar.gd` keeps it; of it the body, the sliders the
clothes feel and the ancestry count, to a hundredth:

```
python regrade.py <man.glb> <man.morph.bin> <woman.glb> <woman.morph.bin> <godot/data/characters> gaits.npz <godot/data/hero/char> <work folder> \
       '{"body": "mpfb_male", "morph": {"height": 1, "weight": 1, "muscle": 1}}' --jobs 2
```

It writes `folds/<16 letters>.bin` (10 MB, named after the build) beside `hero.bin`. The game takes it when it builds that figure (`hero_fit.gd`, `folds`) and
wears the refit when there is none; `--no-folds` leaves them all unread, and `--folds=<folder>` reads them from elsewhere, to see new ones before they go
in. A file made for another build, or before `hero.bin` was made anew, is refused.
To load it takes 0.20 to 0.26 s more than to load his alone, once, when the figure is built.

What it does: the flat pattern is let out or taken in by how much the body grew under each part of it, and laid flat again, on the same net. The
clothes start where the refit has them, moving as it moves, and are let fall through half a stride of each gait, a stride and a half of the jog and the
run, and then the one stride that is kept, and three short stands: 662 frames instead of 4,000. What they do otherwise than the refit is kept as an
average and 12 to 24 shapes a garment beside the first man's own, and last the skirt is moved clear of the trousers at the moments the game shows, with the
longer steps in which it walks up to 2.25 m/s and runs at 6 among them. The light, the wind, the boots and the belt stay his.

At a jog and a run the skirt flies, and a corner that once lies doubled under the panel stays there: its band came through the back, on the woman above
all, and in her full simulation too, because a cloth's own layers are kept apart point from point and were looked for 6 mm ahead, less than they move in a
frame. So at those two gaits the tunic's layers are kept 12 mm apart instead of 8 and looked for up to 24 mm ahead, and where the skirt's face turns more
than 53 degrees from the refit's it is led back to the refit's place, up to 12 in 100 of the way a frame. When the shapes are taken, the tool measures how
far the back of the skirt still goes through itself (cm of cut a moment, seen or not). Where that is a quarter and 3 cm more than the refit does, that
gait is gone through again in four other ways (`AGAIN`: layers farther apart, led back harder, longer to settle, smaller steps) and the one with the least
cut is kept; it costs 25 to 35 s. Which skirt catches a corner is chance: the last digits of a sum decide it, so no one setting is good for everybody. Only
where none of the ways comes clean does the skirt get the refit's folds back at that gait, and the log says so.

A hem that rides up to the belt behind as the leg goes back is not a fault: every body's does, for an eighth of the stride on either side. To judge one, look at the whole
stride, not at one moment of it beside another body's: they do not step in time.

**The player characters have theirs** (2026-12-24): the 28 of `krator/player_avatar.gd` (`RECRUITABLE_PC_SPECS`), 34 to 56 s each by four processes on four
slow cores, 284 MB in all. Five of them caught a corner at the run and wore the refit there until they were gone through again on 2026-12-25; all 28 have
their own folds at every gait now. cm of cut a moment at the run:

| | the refit | first | in the four other ways | kept |
|---|---|---|---|---|
| Ogadei | 18 | 64 | 45, 24, 16, 35 | 16 |
| Dawron | 18 | 36 | 7, 8, 14, 36 | 7 |
| Kira | 16 | 24 | 4, 17, 12, 48 | 4 |
| Rigo | 18 | 31 | 15, 23, 43, 87 | 15 |
| Howl Trickster Runner | 18 | 35 | 22, 18, 6, 46 | 6 |

Kiri's and Kamal's were made again on 2026-12-25 for the weight the roster gives them, 0: the game had
drawn their outfits', 0.48 and 0.54. Slim, both keep their own folds at every gait. `tests/hero/hero_folds_test.gd` fails when a character of the roster has none, so a new one, or an
old one with another build, wants these two lines:

```
python tools/harness.py lock --lane auto --stall 60 --desc hero -- godot --headless --path godot --script res://tools/hero_cloth/roster.gd -- --missing --out=<list.json>
python regrade.py ... <list.json> --jobs 4
```

To see them, the studio takes a character by its id, and more beside it: `hero_studio.gd -- --body=pc_styv --beside="pc_kira;pc_ogadei"`.

Measured on a heavy, strong, tall man (weight, muscle and height at 1), 2026-12-24, four slow cores with other jobs on them:

| Seconds | Old | New |
|---|---|---|
| idle, walks and runs in full, one processor each | 337, 594 and 467 | 79, 155 and 103 |
| the same, processor time in all | 1,337 | 321 |
| the quick way: cut, simulated by 2 processes (82 to 99 s of processor), shapes and lift, written | | 0.4 + 52.0 + 5.8 + 1.2 = 59; other runs, and the woman, 63 to 76 |
| once for all builds (the nets, cut and tied on the first man) | | 28 to 54 |

How far from the full simulation of that same man, with the pattern let out as here (mm; half of the points, and 95 in 100, over the gaits of each part):

| | walks: refit | walks: own folds | runs: refit | runs: own folds | standing: refit | standing: own folds |
|---|---|---|---|---|---|---|
| tunica | 24 to 27, 78 to 80 | 12 to 13, 44 to 52 | 26 to 29, 131 to 153 | 14, 87 to 111 | 23, 69 | 14, 74 |
| braccae | 12 to 13, 32 to 34 | 3 to 4, 12 to 13 | 11 to 12, 28 to 31 | 5, 15 to 16 | 7.5, 21 | 2, 15 |
| focale | 18 to 21, 48 to 51 | 12 to 13, 41 to 46 | 20 to 21, 54 | 16 to 23, 43 to 49 | 11, 34 | 10, 32 |
| lacinia | 37 to 43, 96 to 105 | 9 to 19, 23 to 65 | 48 to 91, 134 to 196 | 23 to 25, 60 to 83 | 24, 41 | 10, 22 |

Two full simulations of him, by the old solver and the new, are themselves 10 and 66 to 86 mm apart in the tunic at a run: it is chaotic, and no two
strides of it are the same. Trousers showing through the skirt, in 1,000 of its pixels over 558 of the game's own frames at nine paces: 8.0 with the
refit, 0.12 with his own folds; on the woman 1.9 and 0.08.

How far the skirt goes through itself where it shows from behind, cm of cut a moment, the mean of three views (and the worst moment of any):

| | woman, jog | woman, run | heavy man, jog | heavy man, run |
|---|---|---|---|---|
| refit | 10 (34) | 8 (40) | 14 (39) | 9 (47) |
| own folds, as first made | 19 (91) | 50 (129) | 16 (70) | 18 (67) |
| own folds, now | 4 (12) | 8 (23) | 3 (9) | 7 (33) |

What it does not do: the shapes are few, so the folds round the hem are 5 to 6 where the simulation has 6 to 7, at a walk and at a run (the first man's own
bake loses as many). In front, at a jog and a run, the skirt still goes through itself in the crease from the hip to the fork: a ragged line a hand or two
long on the inside of the lifted thigh, for some frames of each stride (38 to 98 cm of cut a moment, seen or not; as first made 113 to 383, the refit 6 to
11). From behind, the woman's right hem corner turns up on itself for a third of the run's stride, with its own band on it, and pinches at the vent.
Only the man and the woman have their way in `fit.bin`: a giant keeps the refit. Only this one build was simulated in full.

What it prints says how far the cut was let out, how far the clothes are from the refit and how much the few shapes leave untold.
`LOOK AT IT` means a skirt has caught on a hand: look, and if it has, let the arms out (`room` in `fit.py`).

Things learned, each of which cost a broken bake:

- **Dress on the skin first, then let the under layer fill out.** A layer that starts outside the one above it ties a knot.
- **Damp heavily while dressing.** Undamped cloth flies about a still-thin body and tangles.
- **A tied edge rides the body from the moment it is tied.** Held only by friction, a cuff or hem ratchets itself into a rope over a run.
- **Tie a cuff round the wrist before he grows into the sleeve.** Left to slip on, a sleeve cut longer than the arm runs out over the hand, the thumb
  goes through its side, and the cuff hangs beside the wrist from then on (`dress.py`, `cuffs`).
- **What bags over a belt keeps its rows in order.** In the air between two running steps the whole bag drops on the belt, its layers mesh like a zip,
  and the back is stretched to twice its length from that knot. No row may hang lower than it does at a walk (`solver.py`, `_ledge`).
- **Look at the stretch by region, not only over the whole garment.** The knot above showed as 1.5 at the 99th percentile, which one had put down to the
  knees; drawn on the pattern it was a red V from the belt to both shoulders.
- **Each trouser leg feels only its own leg.** The nearest skin to a knee can be the other knee.
- **Tight cloth needs contact at triangle centres too**, or a knee parts the weave.
- **Let go of pinched cloth.** Behind a bent knee the thigh and calf push at once; an edge past 1.42 of its length drops contact for a
  frame and a half. Never where the cloth hangs from the shoulders.
- **A sleeve is not a skirt.** What feels an arm or a hand is chosen by where a point lies in its pattern, not by how near it is.
- **Give the hands something to do.** The captures record no fingers: the poses in `gaits.py` close them with the pace, and the skirt has to feel them.
- **Air is as heavy as cloth.** Without its drag wool swings like chain; with all of it a scarf flies like silk. It is set a garment at a time (`dress.py`).
- **Tie the truth where the game ties.** A full simulation to measure by has to hold the cuffs, the neck and the belt line where the refit holds them, or the
  difference is all in the ties.
- **Look at the game's frames, not at the gaits' own.** At every phase of every gait the trousers were hidden; in the game they came through. It mixes two
  gaits, and half-way a leg stands on the arc between its two places and the skirt on the chord; it sets the feet on the ground, which turns a leg; and past
  a gait's own pace it lengthens the step, by a third for the woman at 6 m/s: her thigh came through the front until the lift had seen that too (`longer`).
- **Look as far ahead as the cloth can move.** At a run one layer went through another between two looks, and after that nothing knows which was to be on
  top. And a list of near pairs that is full drops the rest without a word: 200,000 were too few at a run, so it grows now (`fast.py`).
- **Move cloth as cloth.** Lifted off the thigh a point at a time, the skirt was pushed from both sides into the gap between the legs and crumpled there, and
  its corners at the slits with it. The sum is one for the whole skirt, in which a difference between neighbours counts (`lifted`, `HOLD`). And the way out
  is not always off the nearest face: deep between the legs that one looks at the other thigh (`fast.facing`).
- **A skirt can catch on a hand** and hang there for the rest of the run: one of the old solver's full simulations did, at a stroll.

A known fault, not mended: `bake.py`'s slopes of a triangle are turned the wrong way round (`slopes`, FAULT). It feeds the squeeze of the weave in
`hero.bin`, which places the shader's finest wrinkles, and nothing else. Put right, it wants a new bake and a new threshold in `hero_cloth.gdshader`.
