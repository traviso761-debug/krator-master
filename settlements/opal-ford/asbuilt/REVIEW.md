# Ōpal-Phōrḍ (the Iridescent Order's house), as built: review (rewritten 2026-12-08, after the fix)

`tools/asbuilt` (adapter `opal-ford`) on `settlements/opal-ford/dist/opal-ford.html`, branch `claude/asbuilt-b-towns2-0c2ca2`
(as-built session B). `FINDINGS.md` lists every finding; the sheets are not committed. The first review (2026-12-07, the page
did not load) is in this file's history.

The run: page ready in 24 s, no page errors; 30 units (every building type built and every lot placed by the adapter's
trigger), 178 rooms; the index read 480 meshes (554 k triangles); 202 findings; about 80 s.

## 0. FIXED (on origin/main before this session): the page did not load

`require is not defined` at `kits/qiblai/src/89q6a-qb-mod-record.js:12`: Opal Ford's `kit.json` takes core/modhouse now, and
the page loads and verifies.

## 1. FIXED: the tool read nothing (adapter)

The first run on the loading page read 178 rooms, all reached, and 2,722 "no drawn floor" findings: the index held one mesh,
the ground. The town's walls stand in Xanadu's chunk groups (`chunk:order:4`, `:5`), which the page **hides** until the
camera comes near, and the probe skips hidden meshes. `adapters/xanadu.base.js` now passes `indexHidden` through, and
`adapters/opal-ford.js` sets it (the generic classify was tried first and is not needed: the walls are in chunk groups).

## 2. FIXED: no street door was cut (0 of 178 rooms reached)

With the walls read, every building's street door (29 "into a wall" and one "not opened") met the kit's solid block 0.39
to 0.51 m beyond the room's wall line. `targets/town/90s-of-interiors.js` placed each type's clone on its lot but never
called the Qiblai cutter, as the Azure Dream's `90ai` does. It now calls `qnIxCut(T, g)` on every placement.

Rerun: **176 of 178 rooms reached from 29 entrances**. The cutter's own count (`KDOORCUT.qiblai`, every lot placed): 30
planned, 14 cut, 16 uncut, every one "a face of kit #n crosses the doorway, not parallel to it" (a jamb or pier the cutter
will not cut across); the walker gets through all but one. Recorded in `tools/asbuilt/doors_expected.json`
(`opal-ford.html`, 16; a verify places only the lots near its camera and reads 3 of 5).

## 3. STILL OPEN

- **house:33's hall door** (`qiblai.type.*.1049476103.hall>out`): "not cut in the drawn wall" at the record's line, the
  piece the cutter left (`kit cut`) standing in it; its two rooms are cut off. One of the 16 above.
- **9 ways out onto unclaimed space**: the cell ranges' bedrooms (houses 5, 7, 9, 11: 0.6 m up, under the block's own
  top), the workshops (28-30, under the cut piece 0.44 m up), the hall (2.07 m up), house 34. The cut opens the block's
  face but the step or porch beyond it is drawn as part of the block, and no room claims it. A design question for the
  Qiblai kit's cut (open the porch too) rather than for Opal Ford.
- **89 ceilings 0.67 m short**: the cell ranges' top storeys (10 each in houses 5, 7, 9, 11) and the college ranges' (4
  each): the drawn roof at 27.63 against the record's 28.3. The Qiblai kit's planner (`qnShellOf`) takes the storey heights
  from the stacks; the roof slab sits inside the top storey. Kit-wide (`kits/qiblai`), left for a Qiblai pass.
- 40 "shell inside" (the same roofs, 526 m² in the cell ranges), 54 enclosed, 7 sparse (studies and a kitchen).
