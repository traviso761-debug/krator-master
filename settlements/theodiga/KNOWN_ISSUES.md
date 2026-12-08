# settlements/theodiga: known issues

The pages are built by `kits/ancients` (`--target theodiga`, `--target theodiga-today`); their running notes are in
`kits/ancients/KNOWN_ISSUES.md`. Started by the 2026-12-07 sweep (`SWEEP-2026-12-07.md`); updated by the 2026-12-08 sweep from
6f5265dbc (`claude/quizzical-heisenberg-e025de`, on `main`; review: `asbuilt/REVIEW.md`, "Status after the fixes").

- [x] **The dam's plans disagreed** (the generated `TH_ARC_PROGRAM` against the drawn dam): the dam is on one plan now
  (`theodiga_blueprint.py`, "THE DAM'S ONE PLAN": the sheets, `TH_ARC_PROGRAM` (`--export`) and buildDam's skips read it;
  `8zz0-th-arc-shell.js` draws the storeys' shells). `43-th-arc-program.js` is generated: don't hand-edit it.
- [x] **Theodiga today: the scrap houses' interiors were planned inside solid battered blocks**, the door leaf on the face. The
  12-07 fix (`hollow=True` in `th_xak()`) changed no finding and was reverted: hollow mode does not cover the scrap houses' `xBatW`.
  Fixed by door cuts on the flattened prototypes (`8ay1b-th-town-doors.js`, called in `8ay1-th-town.js` `proto()`).
- [ ] **The plates' storeys are cut off for want of stairs** (`kits/ancients/KNOWN_ISSUES.md`, "As built"), and the `ancients`
  as-built adapter has no stair links: every upper storey reads "cut off" (1,556 on the dam, 2,189 in the town). A tool gap
  (`tools/asbuilt/README.md`).
- [ ] **"Shell inside" on the arc gallery** (772): the probe insets the room's bbox, not its polygon, and the adapter classes the
  interiors pass's partitions (`aiPartW`) as arch. Expected until the probe is fixed (`tools/asbuilt/README.md`).
- [ ] **370 opened town doors come out under the kit's `vDoorLeaf` or `xPaint`**, 0.7-0.9 m above the probe point: not looked at on
  the page; the leaf or panel may hang in front of the new opening.
- [ ] **The Long Gallery** (a thin 454 m arc) shows no floor or ceiling at its 4 sample points each, and has no door of its own.

Constraints met fixing the dam (keep them in step when the plan changes):
- Storey h equal to the pitch puts the next slab's underside inside the room ("shorter" or "shell inside"): clear = pitch - 0.3.
- The inner crest blocks ran into the Dome's deck (THEODOME deck 420 m, 3.5 m thick, r 124): crest A stops at 416.5 (blueprint:58).
- buildDam's `notch()` test uses fbm: block -7 stands although the comments said the Notch took -13..-7; `fin_head_z0` counts it.
- The Stair of Descent's flights and block (41-th-descent.js: x >= 294.4, foot 40 m down) hit the gallery's east units and +13B:
  `STAIR_X`.
- A Vestry shrunk to clear a stair lost a pallet and failed the interiors audit (`dam/dome store: pallet 3 < 4`): keep a room's
  area when moving it.
- Ruin dressing scatters onto every FACE surface, the crest deck included (`mossOnSurface`, `vinesFromLedge`, `vinesOnRing` at
  H+12 with 60 m vines), so it lands in inhabited rooms; things that sat on the old solid blocks float once they are hollow (the
  light-tunnel slots `boxD`, which KRUINS catches; the cultural domes at H+12).
- Remove dressing without moving the stream: mark `KIT.items[name].length` before the call, filter after, decrement `tcur()`
  (77-dam.js).
