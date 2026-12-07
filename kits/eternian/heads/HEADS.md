# MPFB heads for the Eternian statuary: a feasibility study

*2026-12-07. A study, not a change: nothing in the kit reads these files yet. It stops here for the owner's go-ahead.*

**Question.** Can the MakeHuman (MPFB2) bodies that `core/charactermodels` builds give the Eternian kit's heads,
figures and masks better heads than the faceted generator?

**Answer.** Yes, cheaply and with no new tools: one headless Blender script (`make_head.py`) builds a body, closes
its eyes with the default rig's lid bones, cuts the head and neck at the generator's neck foot, caps it, decimates it
and writes it in the generator's own frame and format. The open questions are style (a realistic face against the
kit's Deco-cubist brief) and the headdress seat, not the pipeline.

![The kit's faceted head beside the MPFB prototype's levels](sheets/heads-compare.jpg)

![Six MPFB people in the kit's metals; the stepped crown on them; the planar pass](sheets/heads-people.jpg)

## What the kit does now

| | |
|---|---|
| Generator | `src/42-et-head.js` (`[G data]`): `etHeadParams(seed)` (long, broad, aged, soft; eyes closed or open; headdress step, fan, ring or none; mask) and `etHeadGeo(p)`, a non-indexed triangle list `{pos, uv, eyes}` in a unit frame (chin at y 0, crown at 1, neck foot at -0.16, face +z), front-projected uv. `etFigureGeo` puts the same head on a figure; `etVeilGeo` covers it |
| Triangles | 396 bare (372 without the neck), 432 with the stepped crown, 452 ring, 504 fan; a mask 250; a figure 624; a veil 832 |
| Drawing | `src/43-et-statue.js`: `etEmitGeo` gives every triangle its face normal (flat), scales it into place and `emit`s it into the Scyvoi material bucket of its metal (`ET_METALS`: gold, silver, bronze, gunmetal, stone, terracotta, lead, titanium). Heads are merged geometry, not instances; each is noted on its building's REG record (`heads`: metal, eyes, veiled) for `verify.py --assert`'s `closed-eyes` (64 faces on the sheet, 3 open) |
| Runtimes | three.js. Godot gets the heads baked into the export's buckets (`93e-et-export.js`, `godot/tests/export/eternian_test.gd`): Godot runs no generator of its own |
| Readers | `kits/ancients` `podium` and `sanctum` targets read `42-et-head.js` in place (`kits/ancients/build.py`, `TARGET_READS`): a change to the generator reaches them |

## The prototype

`make_head.py` (Blender 4.5.14 + MPFB 2.0.18, the copy at `C:\Users\travi\Tools\blender-4.5`):

1. `HumanService.create_human` with the macro sliders and ancestry of a person (six: `VARIANTS`), a few MakeHuman face
   targets, then the **default** rig (not the kits' Mixamo rig: only the default has lid and jaw bones).
2. **Closed eyes**: each upper lid bone (`orbicularis03.L/R`) turned 0.55 rad, the sign chosen by measuring that the
   lid's vertices fall (they fall 7.6 to 7.9 mm on every body). The eyeballs are not loaded, so nothing shows through.
   The result reads as a sleeper's closed eyes, the kit's dead.
3. The armature and helper mask applied; the **cut** a horizontal plane at the generator's neck foot (0.16 head heights
   below the chin), whatever is not joined to the crown dropped, the hole capped and triangulated.
4. Into the generator's frame (chin 0, crown 1, face +z, centred on the neck's axis), then **decimated** (collapse,
   X-symmetric) to 400, 1200 and 3000 triangles, and a **planar pass** (3000, then near-flat neighbours under 30°
   dissolved into planes and re-triangulated: about 1250).
5. Written as `proto/mpfb-head-<person>-<level>.json` (`{pos, uv, eyes}`: exactly what `etHeadGeo` returns, so it can
   go through `etEmitGeo` unchanged) and a GLB of the 1200 level.

The full cut head is about 8700 triangles on every body.

`render_heads.py` draws both sheets above (Cycles on the CPU: no GPU lane needed). `dump_et_head.js` writes the
generator's heads as OBJ for it.

### What the shots show

- **1200 triangles is the level that reads as a person**: brow, closed lids, nose, lips, ears, a jaw line. 400 keeps
  the proportions but loses the lids and splits the lips (the mouth's inner lining collapses into a dark slot: weld the
  lips or delete the mouth's inside before decimating). 3000 adds little at a statue's distance.
- **The planar pass is the one that fits the brief** (PLAN.md section 2: "the faceted cubist head"): broad flat planes
  on the brow, temples and cheeks, as cast metal is cut, but a real person's face under them. At ~1250 triangles it
  costs three times the faceted head.
- **Ancestry, age and sex carry** through the decimation: the six people read as six people. Bald women read as men;
  women's heads need hair (below).
- **The neck flares** into the trapezius at the cut: right for a bust, too wide for the generator's narrow neck in a
  niche. Cut higher, or taper the cut ring toward a cylinder.
- **Proportions differ**: the faceted head is 0.42 head heights half-wide; a real head about 0.33. The kit scales the
  generator by `h*0.92` sideways, so drop-in heads come out narrower than today's.
- **The stepped crown does not seat**: the generator places it for its own skull (wider, shallower), so on a real
  cranium it floats behind and the scalp shows through its front step. Headdresses need a seat measured on each base
  head (the cranium's top and its front and back), not the generator's constants.

## Options and trade-offs

**Static heads or keep the morphs.**
- *Static* (recommended first): bake a set of base heads (say twelve people: sex, age, ancestry spread across the
  Eternians' range) at two levels, the planar pass (~1250) for heads, gallery busts and colossi, and 400 for figures'
  heads, which are 0.15 of a figure and never seen close. The seed picks a base; the generator's `long`, `broad`,
  `aged` stay as the cheap scale deformations they are today, so twelve bases still give a hundred faces.
- *Morphs*: one base head per level plus per-target deltas, summed by seed (the way `core/charactermodels` does it for
  whole bodies), gives endless variety. Each target costs about 3.6 KB per level (600 vertices x 3 x int16), so 20
  targets are ~75 KB. The catch: decimation moves vertices, so deltas must be carried onto the decimated mesh
  (barycentric on the full mesh's nearest triangle), and the planar pass is not stable under morphs (its planes are
  chosen per shape). Worth it only if heads must vary past what twelve bases and the scale knobs give.

**Helmets, headdresses and hair.** The three headdresses (step, fan, ring) and the veil are drawn for the faceted
skull: each needs a seat measured from the base head (store crown height, brow line, front and back with each base).
MPFB hair is alpha cards and cannot be cast metal; statues need **sculpted hair shells**: a few made once (a cap, a
bun, braids, a long fall) as `[G data]` arrays seated the same way, or the veil and headdresses doing that job, as
they already hide most crowns. Beards the same. Open-eyed heads (the living, under a tenth) are a second bake of each
base with the lids left open and no eyeball (a blank cast eye), or the faceted generator kept for them.

**The neck seam.** No seam exists in a statue: the head is one closed mesh with a capped neck standing on a plinth or
a figure's neck box. On a figure the cap sits inside the robe's shoulders, as the faceted head's does. The only fit
work is the neck's width (above).

**Masks.** The door masks are a face shell with a flat back. From an MPFB head: keep the vertices in front of the ears'
plane, flatten the back to a plate (`etHeadGeo`'s mask branch does the same to its own grid). ~600 triangles at the
1200 level.

**Licence.** The prototype uses only MakeHuman's base mesh and its macro and face targets: no skins, no hair, no
clothes, no community assets. Those are CC0 (the MakeHuman project's system assets; `core/charactermodels/CREDITS.md`
records the same and lists the CC-BY items, none of which this touches). MPFB itself is GPL-3.0 (its
`blender_manifest.toml`), which covers the add-on's code, not the meshes it outputs. Checked against the local
install and the repo's credits, not the MakeHuman site: confirm before shipping.

**Godot parity.** Nothing to do for the kit as it is: the heads reach Godot inside the exported buckets, whatever made
them. If baked heads ship as `[G data]` arrays (the recommendation), a Godot-native generator later reads the same
arrays, as it would read `etHeadGeo`'s output. The GLB loads in Godot as is.

**Page size and draw cost.** As JSON a 1200 head is 139 KB, too big; indexed and quantised (int16 positions, uint16
indices) it is 10.5 KB, 14 KB as base64. Twelve bases at the planar and 400 levels: about 230 KB on the page
(`dist/eternian.html`; the Sanctum and Podium pages too, since they read the generator). Triangles: about +850 per
head and about +30 per figure head at the 400 level; the sheet's 64 faces add at most about 50k triangles, inside the merged
buckets (no new draw calls).

**A reusable head-only asset from `core/charactermodels`.** Worth doing once a second build wants it (the Shining
Kingdom's Podium and Sanctum already share the Eternian generator; Voth's and Iziz's statuary would be next).
`make_head.py` is written so it can move there as `tools/make_head.py`, writing a head pack (bases, levels, seats,
licence line) any kit reads, the way kits read `core/charactermodels`' peoples. Until a second caller exists, keep it
in the kit.

## Recommendation

1. **Static planar heads, as a style of the generator, not a replacement**: `etHeadParams` gains `style: 'cast'`
   (the MPFB bases) beside the faceted default, so the owner can put both on the sheet and choose per role (heads,
   gallery busts, colossi on `cast`; door masks and the small figures' heads could stay faceted).
2. Twelve bases from `make_head.py` at the planar level and 400, closed-eyed, with their seats; the mouth welded and
   the neck tapered before decimating; packed as one `[G data]` fragment (`42b-et-head-cast.js`), indexed and
   quantised.
3. Headdresses and the veil seated from each base's measurements; three or four sculpted hair shells for the women's
   and the bareheaded heads.
4. Rebuild the kit and the `podium` and `sanctum` targets; `verify.py --assert` (the `closed-eyes` count) and the port
   baseline for those pages.
5. Morphs and a `core/charactermodels` head pack only when a second culture asks for heads.

**Waiting for the owner's go-ahead before any of it is wired.**

## Rebuild

```powershell
cd C:\Users\travi\Documents\krator-heads\kits\eternian\heads
node dump_et_head.js proto
& $env:BLENDER_PATH -b --factory-startup --python make_head.py -- "$PWD\proto"
& $env:BLENDER_PATH -b --factory-startup --python render_heads.py -- "$PWD\proto" "$PWD\sheets"
```

About a minute for the six heads and a minute and a half for the two sheets. The sheets come out as PNG; the
committed ones are JPEG copies. `.gitignore` keeps the A head's levels and the reports and leaves the rest out.
