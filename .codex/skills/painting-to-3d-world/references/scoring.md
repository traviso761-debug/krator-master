# Scoring the sanity view against the painting

**Use this only when the user wants the result as close to the reference as possible**: "match the painting",
"as faithful as you can", "recreate this exact view", a reference they call the target. **Do not use it when the
images are a style guide or inspiration** (mood, palette, "in the spirit of", several images to borrow from, a
world that extends far beyond the frame): there, matching one view's pixels is the wrong goal, and chasing the
score would trade away what the user actually wants. Compare by eye for massing and mood instead. If the request
does not say which, ask once before setting up the scoring loop.

"Compare side by side" is the acceptance test for massing (SKILL.md §2 step 5), but done by eye it drifts:
each pass looks closer than the last, and a confident "that matches now" is the most common false report.
`scripts/score_view.py` puts numbers on it, so the eye is spent only on a render that has already passed the
cheap, deterministic checks. The method is adapted from the img2threejs skill (jangtrinh/design-os-3d-blender,
Apache-2.0), whose rule is **deterministic first, model last**: a vision judgement is never consulted on a render
that fails a hard gate. Its metrics are for a single object against a plain background; these are for a whole
scene seen from the painting's camera.

## 1. Get the camera right first

Every metric assumes the render is taken from where the painter stood. Before scoring anything:

1. Estimate the **horizon row**: where the eye level sits in the frame (in a scene with no visible horizon, the
   vanishing point of parallel ground lines). A horizon at 40% down the frame and a camera pitched level put the
   camera's target at the horizon height.
2. Estimate the **field of view** from a known size: a door, a person, a tree whose real height you have
   decided. Paintings often have a wide field of view (60–75°) with no lens distortion. Most landscape
   paintings are taken from 1.6–30 m above the ground, not from the air.
3. Add it as a **named preset view** ("Painting") and shoot it at the **reference's aspect ratio**
   (`verify_heavy.py --cam "cx,cy,cz,tx,ty,tz" --size WxH`). The scorer centre-crops a mismatched render and
   says so, but a crop changes the framing.

The skyline gate is the camera check: a camera that is too high, too low or the wrong field of view fails it
before anything else is worth looking at. Move the camera, not the mountains, until the skyline's *shape* lines
up. Then change the world.

## 2. Run it

```
python3 scripts/score_view.py refs/painting.jpg shots/Painting.png --out shots/cmp-painting.png \
    --history shots/score-loop.json --note "first full massing pass"
```

| Output | Meaning |
|---|---|
| `REJECT` | a hard gate failed. Fix that first; the soft scores are not worth reading yet |
| `REFINE` | gates pass, fidelity below target or defect tags open. Fix the worst tag |
| `PROBE`  | the signals disagree by more than 0.35: open the comparison sheet and look yourself |
| `PASS`   | fidelity at or above the target, no defect tags |

The exit code is 1 on `REJECT`, so a subagent's hand-off can be gated on it.

### The gates

| Gate | What | Limit |
|---|---|---|
| skyline | per column, where the sky ends; mean difference as a fraction of frame height | 0.06 |
| sky share | fraction of the frame that is sky | ±0.08 |

Sky is found as the **smooth region connected to the top edge** (low local texture, colour near the smooth
top-edge pixels). A painting whose top edge is canopy, rock or an interior has no sky, the skyline gate is
skipped (with a note), and sky share becomes a tag instead of a gate: a render that shows sky there is still
flagged (`sky-share-too-much`), but a hazy or out-of-focus canopy that merely *reads* as smooth does not block.

### The soft signals (0..1, weighted into `fidelity`)

| Signal | Weight | What it catches |
|---|---|---|
| massing | 0.22 | correlation of the large-scale light and dark pattern: the big shapes are in the right places |
| palette | 0.17 | CIEDE2000 between the painting's 6 dominant colours and the render's nearest; tags a missing colour by hex |
| zones | 0.17 | CIEDE2000 of the mean colour in each third of the frame; tags it as lighter, darker, warmer, cooler, greener |
| structure | 0.12 | windowed luma SSIM: detail in the right places (low on any painting; read it as a trend) |
| edges | 0.12 | strong edges within 2 px of each other: the linework (ridges, rooflines, trunks) |
| tone | 0.12 | luma histogram: overall key and contrast |
| haze | 0.08 | contrast falloff toward the horizon: the aerial perspective the painter used for distance |

**The default target is 0.70, not 0.85.** A procedural world will never match brushwork, and structure and
edges stay low on any painting. Calibrate once per world: score the painting against a slightly blurred,
slightly recoloured copy of itself and against an unrelated render, and put the target between the two.

### Defect tags are the to-do list

`skyline-high-left`, `sky-share-too-much`, `zone-lower-right-darker-cooler`, `palette-missing-#5a3f7a`,
`haze-too-little`, `tone-brighter`, `massing-off`. Fix one tag per pass, and keep the pass small enough that
the next score says whether it worked.

## 3. The loop and when to stop

`--history FILE` appends each run and applies a stop policy (img2threejs's, adapted). First match wins:

1. **success**: verdict `PASS`.
2. **probe**: the signals disagree; look at the sheet before changing anything else.
3. **repeated defect**: the same tag survived two fixes with no gain. The approach is wrong, not the
   amount: rethink it, or ask the user.
4. **oscillation**: two fixes were reverted (`--reverted`), or the score went up, down and up again.
5. **plateau**: gain under 0.02 while below the target. Show the user and ask what matters most.
6. **ceiling**: 6 iterations. This cannot be bypassed.

When it says stop, stop. Then report honestly: the final scores, the sheet, and **what still differs and why**
("the far ridge is 4% of the frame too high on the left; lowering it would cut the path the user asked for").
Never report "matches the painting" over an open tag or a failed gate.

## 4. What it cannot see

- **3D realism.** It scores one 2D view. A façade can match in silhouette and be a flat card. The orbit views and
  walk mode still need looking at.
- **Intent.** A painter exaggerates (a looming mountain, a too-bright doorway). A gap the user wants kept is
  recorded in KNOWN_ISSUES.md as deliberate, not chased.
- **Small detail.** It works at 256 px wide. A missing window row will not move it.
- **Moving things.** Shoot with the clock paused (`--hour`) and life frozen, or crowds and birds add noise.
