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
| Readers | `kits/ancients` `podium` and `sanctum` targets read `42-et-head.js` in place (`kits/ancients/build.py`, `TARGET_READS`), the `sanctum` target and `kits/forbidden-city` also `42b` and `43b`: a change to the generator or the casts reaches them |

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

## Twelve cast heads (step 2, 2026-12-07)

The owner asked for the twelve base heads. They are built and packed; **still not wired**: the fragment sits in
`heads/`, not `src/`, so no page changes and the port baseline does not move.

![The twelve cast heads, planar level](sheets/cast-planar.jpg)

![The twelve cast heads, 400 triangles](sheets/cast-400.jpg)

| Id | Who | Planar | 400 |
|---|---|---|---|
| `m25` | man, 25, lowlands, square jaw | 1290 | 400 |
| `m35` | man, 35, broad and heavy | 1310 | 400 |
| `m55` | man, 55, lean, hooked nose | 1358 | 400 |
| `m70` | man, 70, gaunt | 1308 | 398 |
| `m20` | man, 20, asian, round-faced | 1314 | 399 |
| `m45` | man, 45, african, broad nose | 1316 | 400 |
| `w20` | woman, 20, lowlands | 1231 | 400 |
| `w30` | woman, 30, asian, oval | 1276 | 400 |
| `w45` | woman, 45, heavy, round | 1286 | 398 |
| `w65` | woman, 65, aged | 1254 | 400 |
| `w25` | woman, 25, african | 1280 | 400 |
| `w40` | woman, 40, lean, high cheekbones | 1304 | 398 |

The people are `CAST` in `make_head.py` (macro sliders, ancestry, MakeHuman head-shape and face targets). Over the
study's cut, `--set cast` adds:

- **The mouth closed.** Faces near the mouth that see out through under 6 % of 40 rays over the front half-sphere are
  the mouth's inside and go (130 to 220 per head); the lips' open edge is closed on a seam (upper and lower vertices
  at the same x meet at their mean and merge), and whatever the seam leaves is capped. From outside every mouth is
  shut; the planar level reads as closed lips. At 400 a dark crease stays between the lips on some heads: a fold
  of the decimation, not a hole (no open edge at the lips). On the seven heads with the deepest mouths a ring of
  open edges stays inside the head, 7 cm behind the sealed lips, where nothing can see it.
- **The neck tapered.** Below 0.08 head heights under the chin the neck keeps, angle by angle, the width it has
  there (with a 4 % swell to the foot): 36 to 84 vertices moved per head, no flare into the shoulders.
- **Seats** for the headdresses, measured on the planar level (`pack_cast.py`): the outline at y 0.84 (half-width
  `w`, front `zf`, back `zb`), the brow's front at y 0.62 and the crown's `top`. Decimation lowers the crown to
  0.95 to 1.0 head heights; each level records its own `top`, so a headdress can sit on the real crown.

**`42b-et-head-cast.js`** (`[G data]`, 246 KB, all of it base64): `ET_CAST_HEADS` (id, note, sex, age, seat, and
per level an indexed mesh: int16 positions at 20000 per head height, uint16 indices), `etCastHeadGeo(k, level)`
returning `{pos, uv, eyes}` exactly as `etHeadGeo` does (so `etEmitGeo` takes it unchanged), and
`etCastPick(seed, {sex})` on `core/rand`. Its own base64 reader, no `atob`. Nothing in it touches the browser (the
port lint's patterns). **`test-cast.js`** (node): every head and level decodes to its source mesh within the quantum
(the sources are checked where they exist; a fresh checkout has only the pack), sits in the frame, has a sane seat,
and the picks spread over all twelve and hold to a sex: 64 checks pass.

**Still open, for the wiring:** `style: 'cast'` in `etHeadParams` and the call in `etHeadGeo` (with `long`, `broad`,
`aged` as scale deformations); the headdresses and veil placed from `seat`; hair shells for the women; the fragment
into `src/`, then the kit and the `podium` and `sanctum` targets rebuilt, `verify.py --assert`, the port baseline,
and a Godot export check. 246 KB is the page cost; dropping the 400 level for the figures (keeping the faceted head
there) would save about 70 KB.

## Wired (step 3, 2026-12-07)

On the owner's "Yes, wire them" the fragment moved to `src/42b-et-head-cast.js`, and `42-et-head.js` draws from it:

- `etHeadParams` gains `style`: `'cast'` wherever `ET_CAST_HEADS` is loaded and the head is a closed-eyed whole head;
  masks and open-eyed faces (the living) stay faceted, so `verify.py`'s `closed-eyes` count does not move.
  `o.style: 'faceted'` keeps the old head; `o.cast`, `o.sex`, `o.level` choose. The head is `etCastPick(seed)`.
- `etCastGeo`: the head a tenth narrower or broader with `long` and `broad`, and its headdress (step, fan, ring)
  placed from its `seat`: the stepped crown a band round the brow under two steps over the real crown, the fan's fins
  and the ring behind the real skull. `etVeilGeo` takes `dz` so the veil hangs over a cast head's skull.
- Figures (`etFigureGeo`, the Clock's parade) take the 400 level.
- **Nothing else moves:** `heads/faceted-hash.js` hashes every faceted head, mask, figure and veil over 64 seeds; it
  reads the same (`cacfe735…`) before the change, after it without the cast fragment (the Sanctum and the Podium,
  which read `42-et-head.js` alone and so still draw faceted), and after it with `style: 'faceted'`.

The kit rebuilt (deterministic: the same hash twice), `verify.py --assert` passes every check (318 heads, figures and
masks; 3 of 205 faces open-eyed), the baseline's entry for `dist/eternian.html` rewritten (1035 KB to 1296 KB). The
sheet went from 494k to 658k triangles (+164k; heaviest building 69.5k to 87k), the build from 0.9 to 1.2 s.

![The sheet's row of heads, before (faceted) and after (cast)](sheets/page-heads-before-after.jpg)

![The figures with their cast heads at 400](sheets/page-figures.jpg)

Open (also in `KNOWN_ISSUES.md`): hair shells for the women; the Podium on cast heads (one line in
`kits/ancients/build.py` `TARGET_READS`, then its rebuild and verify); the Godot export of the sheet not rerun.

Taken up since (2026-12-08): the Sanctum (`kits/ancients/targets/sanctum`, which now reads `42b` and `43b`: its podium
heads, the gold faces on the star's six points and on the ministries, and the atria's ancestors are cast) and the
Forbidden City (`kits/forbidden-city/src/54-fc-cast.js`: 397 heads and 24 statues drawn from `etHeadGeo` and
`etFigureGeo` into its own buckets by rank metal).

## Rebuild

```powershell
cd C:\Users\travi\Documents\krator-heads\kits\eternian\heads
node dump_et_head.js proto
& $env:BLENDER_PATH -b --factory-startup --python make_head.py -- "$PWD\proto"
& $env:BLENDER_PATH -b --factory-startup --python render_heads.py -- "$PWD\proto" "$PWD\sheets"
# the twelve cast heads, their pack and test, their sheets
& $env:BLENDER_PATH -b --factory-startup --python make_head.py -- "$PWD\cast" --set cast
python pack_cast.py
node test-cast.js
& $env:BLENDER_PATH -b --factory-startup --python render_heads.py -- "$PWD\cast" "$PWD\sheets" cast cast400
```

About a minute for the six heads, a minute for the twelve, and a minute and a half for each pair of sheets. The sheets come out as PNG; the
committed ones are JPEG copies. `.gitignore` keeps the A head's levels and the reports and leaves the rest out.

## Statues (prototype, 2026-12-07)

Whole statues from the same MPFB bodies, in a robe that is meant to be blocky: `make_statue.py` (Blender, headless) and
`render_statues.py` (the sheet, `sheets/statues.jpg`). Not wired into the kit.

- **The body.** A cast person (make_head.py's `CAST`, read from that script), on the default rig, eyes closed as the
  heads are. Arms posed by aiming the arm bones in world space: `stand` (at the sides), `fold` (crossed at the waist),
  `offer` (forearms held out).
- **The robe** is a grid, not a cloth: a cell is filled when it lies inside the posed body or within 2.2 cm of the torso
  and legs (4.2 cm of the arms: the sleeves). Below the hips, the hips' section is filled across and flared 9 cm to the
  hem. The grid is mirrored in x, then closed (2 cells) and opened (1 cell) in plan, so it reads as cut rather than as
  noise. Cells near a hand are left empty, so the hands come out of the sleeves. Only the boundary faces are written,
  with coplanar faces merged. There are two grids: `blocks` (3.5 cm cubes) and `slabs` (2.6 cm in plan by 7 cm high,
  which reads as stacked courses).
- **What shows of the body** is the head, the neck and the hands. A body face goes when all its corners fall in filled
  cells. The rest is decimated to about 4200 triangles, then planar-dissolved at 25 degrees, which leaves about 2100.
- **The plinth** has two steps around the robe's footprint.
- **The sheet** uses `stone.alabaster` and `stone.chiselled`, box-projected. Do not use `stone.cut.b`: its ashlar
  courses read as masonry on a figure.

Six statues come to 5800 to 6900 triangles: robe 3800 to 4700, body about 2100, plinth 24. Open items:

- The robe's merged faces triangulate into slivers. A greedy-quad mesher (rectangles per face plane) would roughly
  halve the robe.
- The hands keep MPFB's rest pose: the fingers are splayed, which looks spidery on the folded arms. They need a curl
  pose (the finger bones) or a mitten cut.
- The shoulders come out square, and the neck rises straight from a flat collar. A stepped collar, or a mantle course,
  would suit the kit's Deco crowns. The cast heads' headdresses could sit on the body's head through the same
  `etHeadSeat`.
- To wire them, pack them as the cast heads were packed, or build the grid in JS from a packed posed body. The grid
  pass is plain arithmetic on records, so it could run at load time in the kit or in Godot.

Rebuild (PowerShell):

```powershell
& $env:BLENDER_PATH -b --factory-startup --python kits/eternian/heads/make_statue.py -- kits/eternian/heads/statues
```

```powershell
& $env:BLENDER_PATH -b --factory-startup --python kits/eternian/heads/render_statues.py -- kits/eternian/heads/statues kits/eternian/heads/sheets/statues.png
```

### The Deco robe (`--style deco`, the owner's pick over the blocks, 2026-12-07)

The grid read as toy bricks. The `deco` robe is cut as a carver would, in a few large planes with fixed directions:

- **The column** is made of 24-sided rings at the hem, knee, hip, waist, chest and shoulder. Each side's plane passes
  through the farthest point of the body near that level, plus a stand-off. The rings are lofted straight, so each
  band is one pane.
- **The skirt** grows from the hip's ring to cover the legs and flares toward the hem. Pleats fan out from the hip:
  alternate corners are pushed out, 7 cm at the hem, deeper in front.
- **The shoulders** have a mantle: the shoulder ring is drawn in toward the neck in a second plane. A low ring collar
  sits round the neck.
- **The sleeves** are an eight-sided prism per arm bone, sized by the arm's farthest point from the bone. The cuff
  flares 1.25 times and stops short of the wrist, so the hand comes out.
- **Hidden body faces** are cut by a strict test: a point is inside when it lies behind every face of one piece. A
  nearest-face test cut holes in a face beside a sleeve's edge.

Each statue is about 2800 triangles (the robe 540, the body 2200), against 5800 to 6900 for the grid robes. The sheet
is `sheets/statues-deco.jpg`; `statues/m70-offer-deco.glb` is kept.

Polish, 2026-12-07:

- **Fingers** curl toward the palm: the clasp at 1.0, hands at the sides 0.75, the offering hands 0.45. The palm is
  the side of the hand's plane the thumb lies on. Each finger tries a bend and keeps the sign that moves its tip that
  way, because the rig's rolls differ by side. The thumb closes toward the index's root.
- **Pleats** are 10 cm deep at the hem.
- **The upper sleeves** start at 0.45 of their size, set in under the mantle, so the sleeve grows out of the shoulder
  slope instead of standing beside it as a box.
- With the curled hands, a statue is about 2850 to 3100 triangles.

Still open:

- The pleats are subtle in a straight front view; a raking light shows them.
- The neck ring is thin, and a heavier stepped collar might suit the kit's crowns.
- The two grid styles stay in the script (`blocks`, `slabs`) for comparison.

```powershell
& $env:BLENDER_PATH -b --factory-startup --python kits/eternian/heads/make_statue.py -- kits/eternian/heads/statues --style deco
```

### Elbows, poses, and the wiring (2026-12-07)

- **Elbows.** Each sleeve is a prism on the upper arm and one on the forearm, now with one section carried from the
  upper arm's frame into the forearm's by the bend. The two meet on a shared ring in the plane that halves the bend,
  so a bent arm reads as one sleeve folded at the elbow. A sharp bend is clamped to two radii.
- **Poses** (`ARMS` in make_statue.py; `--poses` builds the sheet `sheets/statues-poses.jpg`, one pose each on nine
  people):
  - `stand`, `fold`, `offer`, `pray`.
  - `orans`: arms raised, palms out.
  - `cross`: forearms crossed on the breast, the head bowed.
  - `heart`: the right hand on the breast.
  - `bless`: the right forearm raised.
  - `tablet`: a slab of stone held upright between the palms.
- **Palms and heads.** Each palm is turned to face its pose's direction: the wrist is rolled about the hand's axis.
  `BOW` bows the head on the neck and the head bone, with the sign that lowers the jaw.
- **The wiring.** `--kit --body 1600` builds 26 statues at a lighter body level, about 1800 triangles each:
  `stand` and `fold` on six people, the other seven poses on a man and a woman each.
  - `pack_statues.py` packs them, without plinths, into `src/43b-et-statue-cast.js` (569 KB).
  - Each statue keeps its head frame: chin origin, axes, height, and the seat at y .84 measured on the head. This lets
    `etHeaddressGeo` (split out of `etCastGeo`) set the kit's step, fan or ring on a statue's own head, bowed or not.
  - `etFigureGeo` draws a statue for every closed-eyed pose the pack has. `seat` and `lintel` stay the generator's.
  - `test-statues.js` (67 checks) tests the decode, the frame, the head frames, the picks and the generator's choice.
  - The page shot is `sheets/page-statues.jpg`.

```powershell
& $env:BLENDER_PATH -b --factory-startup --python kits/eternian/heads/make_statue.py -- kits/eternian/heads/statues/kit --kit --body 1600
```

```powershell
python kits/eternian/heads/pack_statues.py
```

```powershell
node kits/eternian/heads/test-statues.js
```

