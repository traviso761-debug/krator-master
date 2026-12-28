# hero_cloth: tailoring for the hero

Clothes cut from flat patterns, sewn, put on the body and simulated through real motion, then stored as a small set of shapes a
shader plays back. Nothing here runs in the game.

| File | What |
|---|---|
| `pattern.py` | the cutting table: tunic, trousers, scarf, as flat panels in metres, with their seams and where they start on the body |
| `solver.py` | the cloth: position-based dynamics in numba. Wool's stretch, bias, bend and weight; contact with the skin, with what is worn beneath and with itself |
| `stage.py`, `herolib.py` | the moving body, glTF reading, skinning |
| `dress.py` | dresses him and runs a part of the motion: `idle`, `walks`, `runs` or `gusts` |
| `leather.py` | boots and belt, as distance fields round the body's own foot and the gathered tunic |
| `bake.py` | carries every frame back to the rest pose and reduces it to an average and 32 to 72 shapes a garment; normals, the light that reaches each point (traced with Embree) and the squeeze of the weave are fitted to the same amounts, and so is the answer to wind |
| `hair.py` | the crop, the beard, the brows and the lashes, grown strand by strand from his own skin |
| `tex.py` | weave and hide from the material library, the woven bands and roundels drawn thread by thread, the face map, skin's relief |
| `export.py` | everything into one file, `godot/data/hero/char/hero.bin`, and the textures beside it |

## A whole bake

`<body>` and `<anims>` are `base.glb` and `anims_trade.glb` of the character pieces (`godot/data/characters/pieces/mpfb_male/`, not in git);
`gaits.npz` comes from `../hero_motion/gaits.py`. Python with numpy, scipy, numba, scikit-image, libigl (built with Embree) and Pillow.

```
python tex.py <repo root> <body> <godot/data/hero/char/tex>
for part in idle walks runs gusts: python dress.py <body> <anims> gaits.npz sim/ $part      # one thread each; 13 min for the lot on four slow cores
python leather.py <body> <anims> kit.npz sim/sim_idle.npz
python hair.py <body> <anims> hair.npz
python bake.py <body> <anims> gaits.npz sim/ kit.npz bake.npz                               # 3 min
python export.py <body> <anims> gaits.npz kit.npz hair.npz bake.npz <godot/data/hero/char/hero.bin> <godot/data/hero/char/tex>
```

What the shapes lose against the simulation (2026-12-23, over 1,307 frames; how far off the points are, half of them and 95 in 100):
braccae 0.6 and 4.7 mm, tunica 2.5 and 11 mm, focale 0.7 and 4.8 mm, lacinia 2.3 and 10.2 mm.

A new outfit is a new cutting table in `pattern.py` and a row a garment in `hero_char.gd`'s `STUFF`. The tunic's side vents
have their facing drawn by the shader: move the cut (`slitR`) and move `vent()` in `hero_cloth.gdshader` with it. A new body needs the whole bake again: the
shapes hold for one figure, one build.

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
