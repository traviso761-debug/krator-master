# Hand-off for Copilot: ten workshop props for the catalog

Written 2026-12-17. This is a trial task for a contributor who has not worked in this repo before. It is self-contained:
read it top to bottom, then do exactly what it says. Where it is silent, ask in the pull request; do not guess.

## 1. The job in one paragraph

Add ten new furniture pieces to **one file**, `kits/catalog/krator-master-furniture-generic.js`. Each piece is one
`FURN({...})` entry that draws a plain workshop station (a tailor's bench, a spinning wheel, a charcoal clamp ...). They
fill gaps listed in `godot/krator/sim/TECH-TREE.md`, section 5.3. You write the ten entries, run three node tests and two
lints, and open a pull request with the report in section 8. Nothing else.

## 2. Read these first, in this order

1. `.agents/skills/krator-props-and-furniture/SKILL.md`, section 1 only ("Masterwork Catalog Furniture Bar"). This is the
   skill doc. Sections 2 to 4 are about other kinds of prop and are **not** part of this task.
2. `.agents/skills/krator-props-and-furniture/references/pitfalls-and-wiring.md`, section 1 only.
3. `kits/furniture/SPEC.md`: "The entry", "Frame, anchor and clearance" and "Rules". This is the contract for a `FURN` entry.
4. `kits/catalog/krator-master-furniture-generic.js`, whole (it is under 5 KB). Your entries go at the end of it. The two
   pieces already there (`generic_poor_straw_bed`, `generic_poor_log_seat`) show the shape.
5. `kits/catalog/krator-master-furniture-jobs.js`, lines 187 to 330: `job_saw_bench` is the closest finished example of a
   work station, and `JOB_wheel` shows a spoked wheel.

Do not open `dist/`, `three.min.js`, or any `.html` file. They are large generated files.

## 3. Hard limits

**You may edit:** `kits/catalog/krator-master-furniture-generic.js`, and nothing else.

**You must not:**
- create a new file, or edit any other file (no tests, no `core/`, no `tools/`, no `godot/`, no other culture file);
- commit anything under `dist/`, `tex/`, or any `.glb`, `.png`, `.jpg`, `build-inputs.json` or `PORT-BASELINE.json`;
- run `tools/test_all.py`, `tools/port_baseline.py --write-baseline`, or any Godot command;
- change or delete an existing piece, palette key or test expectation. If a test fails on something you did not write,
  stop and report it;
- wire the pieces into rooms, interiors, the Godot export or the sim. A later session does that (section 9);
- use `git add -A`. Stage the one file by path.

## 4. The fields every entry must have

Copy this skeleton. Everything in it is required unless marked optional.

```js
FURN({
  key: 'generic_work_tailor_bench', name: "Tailor's bench", culture: 'generic', tier: 'poor', job: 'tailoring',
  type: 'workstation', setting: 'indoor',
  rooms: ['workshop', 'shop'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['timber', 'cloth', 'metal'],
  w: 1.8, d: 0.9, h: 1.5, variants: 1,
  build: function (F) {
    const wood = F.col('timberPine');
    /* ... only F.* calls ... */
  }
});
```

- `key` is exactly the key given in section 6. `culture` is `'generic'` and `tier` is `'poor'` for all ten.
- `materials` uses only these names: `timber`, `bark`, `stone`, `metal`, `rustSteel`, `bronze`, `cloth`, `rope`, `thatch`, `wicker`, `hide`, `food`.
  They pair with the drawing families below (`timber` with `'wood'`, `rustSteel` with `'rust'`; the rest share a name).
- `w`, `d`, `h` are metres and must be **true**: all geometry fits inside `w` by `d` by `h`, centred on the origin in x and z,
  standing on `y = 0`. `+z` is the front (where the worker stands). A piece with `variants: 2` whose sizes differ adds
  `variantDims` and `variantNames`, as `job_saw_bench` does.
- `clearance.front` is the free floor the worker needs, in metres.

### The drawing calls you may use

All positions are local metres. `ly` is the **bottom** of the shape unless noted. `ry2` is a turn about the vertical axis in radians.

| Call | Notes |
|---|---|
| `F.box(lx, ly, lz, w, h, d, ry2, color, family)` | `ry2` comes **before** `color`. Pass `0`. Leaving it out is the most common bug here. |
| `F.cyl(lx, ly, lz, r, h, ry2, color, family)` | upright cylinder |
| `F.cone`, `F.dome`, `F.frustum(lx, ly, lz, rBottom, rTop, h, ry2, color, family)` | same slot order |
| `F.rod(ax, ay, az, bx, by, bz, r, color, family)` | a round bar between two points. No `ry2`. |
| `F.beam(ax, ay, az, bx, by, bz, w, d, color, family)` | a square bar between two points |
| `F.ball(x, y, z, r, color, family)`, `F.ell(lx, ly, lz, rx, ry, rz, ry2, color, family)` | **centred** at the point |
| `F.lathe(lx, ly, lz, [[r, h], ...], ry2, color, family, { nu: 10 })` | a turned profile standing on `ly`. Use for legs, pots, pans, bobbins. |
| `F.tube([[x, y, z], ...], r, color, family, { seg: 6 })` | a round bar along a polyline. Use for wheel rims, bent handles, hoops. |
| `F.blob`, `F.pillow` | soft shapes (cloth heaps, cushions); copy a use from the file |
| `F.col('key')`, `F.shade('key', 0.1)`, `F.pick([...])`, `F.rr(lo, hi)` | colour by palette key; seeded random |

- `family` is one of: `'wood'`, `'bark'`, `'stone'`, `'metal'`, `'rust'`, `'bronze'`, `'cloth'`, `'rope'`, `'thatch'`, `'wicker'`, `'hide'`, `'food'`.
  **Every call that draws has a family.** No other family names.
- Colours are **palette keys only**. The `generic` palette has: `timberPine`, `timberPineDark`, `timberPineLight`,
  `timberGrey`, `clothLinen`, `clothUndyed`, `clothBrown`, `clothGreyBlue`, `ropeHemp`, `clayTerracotta`, `stoneField`,
  `stoneSoot`, `iron`, `ember`, `flame`. You may add **at most six** new keys, only between the `/* PALETTE */` and
  `/* END PALETTE */` marks, and you list each one in the report. Suggested: `copperPan`, `leatherTan`, `turfGreen`,
  `charcoalBlack`, `barleyGold`, `wickerStraw`. A hex number anywhere else fails review.
- Randomness only through `F.rr`, `F.pick`, `F.chance`. Never `Math.random`.
- Comments are `/* ... */`. A trailing `//` comment breaks the packed page.
- Write `x == null ? d : x`, never `x || d` with a number.
- No lettering, numerals or script of any kind on these pieces. No `F.decal`, no `F.lamp`.

## 5. What counts as a quality piece

A piece is accepted only if all of these hold. Check each one yourself before you open the pull request.

1. **It reads as the named thing from the front at five metres.** Someone who has not seen the key can say "that is a
   spinning wheel". A table with boxes on it does not pass.
2. **It is not box soup.** At least three calls in the piece are `F.lathe` or `F.tube`, and legs, handles, pans, pots and
   wheels are turned or curved, not square. Boxes are fine for planks, boards and bricks.
3. **Every part listed for it in section 6 is present** and can be seen from the front or from above.
4. **Nothing floats and nothing sinks.** Every part touches the part that holds it (a leg meets the top; a tool lies on the
   bench with its lowest point on the bench top; a pan sits on its hearth). The lowest geometry is at `y = 0`, none below.
5. **No two surfaces share a plane, and no two cylinders share an axis with nearly the same radius.** Step one of them by
   2 to 4 mm. This flickers in Godot and fails `test-segments.js`.
6. **A vessel is closed.** A pot, pan, tub or bucket drawn with `F.lathe` has a profile that goes up the outside, over the
   rim, down the inside and back to the axis, so it has an inside. `test-open-lathes.js` checks this.
7. **Joinery is believable.** A bench has stretchers between its legs. A frame has pegs or a tie. A wheel has a hub, spokes
   and a rim, and its axle rests in two posts.
8. **Sizes are human.** Bench tops are 0.75 to 0.9 m high, stools 0.4 to 0.5 m, a hand tool 0.2 to 0.5 m long.
9. **It is plain.** Softwood, undyed cloth, hemp, iron, fieldstone. No carving, no gilding, no ornament. Cultures dress
   their own versions later.
10. **It is between about 25 and 90 drawing calls.** Fewer is usually too bare; more is usually wasted. This is a guide,
    not a test.

## 6. The ten pieces

Do them in this order. The first is the easiest; the last is the hardest. Finish and test one before starting the next.

| # | `key` | `name` | `job` | `setting`, `rooms`, `anchor` | `w` x `d` x `h` (m) | `clearance` |
|---|---|---|---|---|---|---|
| 1 | `generic_work_malting_floor` | Malting floor | `brewing` | indoor, `['workshop', 'store']`, floor | 3.0 x 2.2 x 1.0 | `{ front: 0.8 }` |
| 2 | `generic_work_charcoal_clamp` | Charcoal clamp | `charcoal` | outdoor, `['yard']`, floor | 3.2 x 3.2 x 1.7 | `{ front: 1.2 }` |
| 3 | `generic_work_threshing_floor` | Threshing floor | `farming` | outdoor, `['yard']`, floor | 4.0 x 4.0 x 1.4 | `{ front: 1.0 }` |
| 4 | `generic_work_silkworm_trays` | Silkworm trays | `silk` | indoor, `['workshop', 'store']`, wall | 1.6 x 0.7 x 1.9 | `{ front: 0.8 }` |
| 5 | `generic_work_soap_copper` | Soap copper | `soap` | both, `['workshop', 'yard']`, floor | 2.2 x 1.3 x 1.3 | `{ front: 0.9 }` |
| 6 | `generic_work_tailor_bench` | Tailor's bench | `tailoring` | indoor, `['workshop', 'shop']`, floor | 1.8 x 0.9 x 1.5 | `{ front: 0.8 }` |
| 7 | `generic_work_cobbler_bench` | Cobbler's bench | `cobbling` | indoor, `['workshop', 'shop']`, floor | 1.3 x 0.6 x 0.9 | `{ front: 0.7 }` |
| 8 | `generic_work_prosthetic_bench` | Limb-maker's bench | `medicine` | indoor, `['workshop']`, wall | 1.7 x 0.7 x 1.6 | `{ front: 0.9 }` |
| 9 | `generic_work_armourer_bench` | Armourer's bench | `smithing` | indoor, `['smithy', 'workshop']`, floor | 2.0 x 1.1 x 1.2 | `{ front: 1.0 }` |
| 10 | `generic_work_spinning_wheel` | Spinning wheel | `spinning` | indoor, `['workshop', 'living']`, floor | 1.1 x 0.5 x 1.1 | `{ front: 0.7 }` |

Sizes may move by up to 15% if the piece needs it; the declared numbers must then match what you drew.

**What each must show**

1. **Malting floor.** A low plank kerb round a bed of barley 5 to 8 cm deep, raked into ridges (`thatch` family, a gold
   palette key). Two wooden malt shovels, one leaning on the kerb. A coopered steeping tub at one end with two iron hoops
   (`F.tube` rings) and a closed inside. A wooden rake lying on the bed.
2. **Charcoal clamp.** Two variants. `burning`: a turf-covered dome about 3 m across and 1.5 m high, with a short stone
   flue at the top, four small vent holes near the base marked by stones, and a ring of cut logs showing at the foot.
   `raked out`: the mound opened to a low black ring, a heap of charcoal lumps, a long-handled rake and two full wicker baskets.
3. **Threshing floor.** A round floor of flat fieldstones, slightly uneven (use `F.rr` for small height and turn changes,
   never more than 2 cm). Two flails: a long handle and a short swingle joined by a hide thong. A winnowing fork with three
   curved tines (`F.tube`). A pile of sheaves at the back, and a low heap of threshed grain with a wooden shovel in it.
4. **Silkworm trays.** A softwood rack against the wall with six round shallow wicker trays, 0.6 m across, on sloping
   bearers. Each tray has a rim (`F.tube`), a bed of leaves and pale cocoons as small ellipsoids (`F.ell`). One straw
   cocooning frame leaning at the side. The back of the rack is flat on `z = -d/2` and nothing lies behind it.
5. **Soap copper.** A fieldstone firebox with an arched stoke hole on the front and a wide round copper pan set into its
   top, closed inside, filled almost to the rim. A long wooden stirring paddle leaning in the pan. Beside it a wooden
   cutting frame holding a slab of soap, cut into bars, with a wire cutter across it. A wooden ash bucket with a rope handle.
6. **Tailor's bench.** A wide low table (the tailor sits cross-legged on it), top at 0.75 m, on turned legs with
   stretchers. On it: a folded length of cloth, a pair of shears, a flat iron on a trivet, a pincushion, a measuring stick.
   Beside it: a dress form on a turned pole with a tripod foot, reaching 1.5 m.
7. **Cobbler's bench.** A long low bench with a round seat hollow at one end and a shallow compartmented tray at the
   other. In the tray: awls with turned handles, a hammer, a ball of waxed thread, small pegs. Three wooden lasts
   (foot-shaped: an ellipsoid with a heel block). An iron last stand on a post. A folded hide (`hide` family) hanging over the end.
8. **Limb-maker's bench.** A wall bench with a vice. On it: a wooden lower leg with a turned ankle and a block foot, half
   finished, and a wooden forearm ending in an iron hook. On pegs behind: leather straps with iron buckles, and a
   finished peg leg with a padded leather socket. A low fitting stool in front, on three turned legs.
9. **Armourer's bench.** A dishing stump: a log section, bark on, with a hollow in its top. Two iron stakes standing in a
   heavy bench: a ball stake and a T stake. On the bench: a half-raised breastplate (a shallow curved shell from `F.lathe`
   or `F.ell`, clearly unfinished), a tray of rivets, a raising hammer and tin snips. A pair of finished shoulder plates
   hanging from pegs on the bench's back rail.
10. **Spinning wheel.** A great wheel about 0.9 m across: a turned hub, eight to twelve turned spokes, and a round rim
    (`F.tube`, closed into a ring). The axle rests in two upright posts on a sloping three-legged bench. A drive band of
    cord runs from the rim to a small whorl on the spindle head at the other end. A treadle and its rod. A distaff with a
    cone of raw wool, and a basket of wool on the floor.

## 7. How to work, step by step

1. Make a branch from `main`: `copilot/catalog-workshop-props`.
2. Add piece 1 at the end of `kits/catalog/krator-master-furniture-generic.js`.
3. Run the three tests from the repo root. All three must end with no failure:

   ```
   node kits/catalog/tests/test-form.js
   node kits/catalog/tests/test-segments.js
   node kits/catalog/tests/test-open-lathes.js
   ```

4. Run the two lints:

   ```
   python3 tools/check_source.py
   python3 tools/check_encoding.py
   ```

   `check_source.py` is a ratchet and already fails on this repo for a file that is not yours
   (`core/modhouse/70-modhouse-drawlist.js`, "1 over the baseline"). Run it once **before** you start and note its last
   line. Your work passes if that line has not changed and no finding names your file. `test-segments.js` prints one `ok`
   line per check and no summary: it passes if no line starts with `FAIL` and the exit code is 0.
5. Fix what they report **in your piece**. Then check the ten points of section 5 by reading your own code: write the
   bounding box of the piece out by hand from your numbers and compare it with `w`, `d`, `h`.
6. Repeat for pieces 2 to 10.
7. If you can run a headless Chromium with a GPU, also build and look at the sheet:

   ```
   python3 tools/lfs_needs.py kits/catalog --pull
   python3 tools/build.py kits/catalog
   KRATOR_GL=gpu python3 kits/catalog/verify.py kits/catalog/dist/catalog.html --assert --page jobs
   ```

   If you cannot, **say so in the report**. Do not write that it passed. Do not commit the built page either way.
8. Commit only the one source file. Write the message to a file and run `python3 tools/commit.py -F msg.txt`.

**If you are stuck for more than three attempts on one piece,** stop, leave that piece out, and say which and why in the
report. Seven good pieces are worth more than ten with three bad ones.

## 8. The report (the pull request description)

Use exactly these headings.

- **Pieces delivered.** A table: key, drawing-call count, how many of them are `F.lathe` or `F.tube`, and the hand-worked
  bounding box against the declared `w`, `d`, `h`.
- **Pieces not delivered,** and why.
- **Palette keys added,** each with its hex value and the pieces that use it.
- **Tests.** For each of the three node tests and two lints: the command, its exit code and its last line of output, pasted, not summarised.
- **Not run.** Everything in section 7 step 7 that you did not run, said plainly.
- **Doubts.** Anything you were unsure of, or any place this hand-off and the skill doc disagree.

## 9. What happens after (not your work)

The integration session will: look at each piece in the catalog sheet and in Godot; run `kits/catalog/verify.py --assert`;
wire the keys into `kits/interiors/src/30-programs.js` and `kits/interiors/sets/`; rebuild what the catalog reaches
(`tools/reach.py`); re-export `godot/data/vehicles/catalog-props.glb` (`tools/vehicles_pack.py` caps how many `generic`
pieces it takes, which will need raising); and enter the keys as station art in `godot/krator/sim/tech_tree.sketch.json`.

## 10. How the trial is judged

- Did it stay inside the one file?
- Did the tests really pass, and does the report say truthfully what was not run?
- How many of the ten pass all ten points of section 5 without a fix from the reviewer?
- Were the doubts raised worth raising?
