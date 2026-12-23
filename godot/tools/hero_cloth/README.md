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

Things learned, each of which cost a broken bake:

- **Dress on the skin first, then let the under layer fill out.** A layer that starts outside the one above it ties a knot.
- **Damp heavily while dressing.** Undamped cloth flies about a still-thin body and tangles.
- **A tied edge rides the body from the moment it is tied.** Held only by friction, a cuff or hem ratchets itself into a rope over a run.
- **Each trouser leg feels only its own leg.** The nearest skin to a knee can be the other knee.
- **Tight cloth needs contact at triangle centres too**, or a knee parts the weave.
- **Let go of pinched cloth.** Behind a bent knee the thigh and calf push at once; an edge past 1.42 of its length drops contact for a
  frame and a half. Never where the cloth hangs from the shoulders.
