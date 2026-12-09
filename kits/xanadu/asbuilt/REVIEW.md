# Xanadu kit, the Atitlan stone houses: the as-built review

Read back from `kits/xanadu/dist/xanadu-atitlan.html` (`python tools/build.py kits/xanadu --atitlan`) by `tools/asbuilt` with the
adapter `xanadu-atitlan` (2026-12-09):

    $env:KRATOR_GL='gpu'; python tools/harness.py lock --lane arc -- python tools/asbuilt/asbuilt.py kits/xanadu/dist/xanadu-atitlan.html --adapter xanadu-atitlan --out kits/xanadu/asbuilt/atitlan

`atitlan/FINDINGS.md` and `atitlan/findings.json` are the run's own output; the per-unit sheets (`atitlan/atl.<n>/`) are not
committed (rerun the tool). The page is in `ASBUILT_NIGHTLY` (`tools/test_all.py`), its budget in `tools/asbuilt/budgets.json`.
Every gated kind is at 0.

## What is read

One unit is a house. It holds two kinds of rooms.

**The interiors** (2026-12-09; `ATITLAN.md`, "Interiors"). Each house's planned, furnished rooms: the undercroft's, each flat's
or the house's. `targets/atitlan/94a` keeps them in `window._atlRooms` with their doors and pieces, and keeps the houses' inside
stairs in `window._interiors.units`. The adapter gives:
- the rooms with their doors (a street door is a way out), furnished
- the inside stairs, as links between the rooms they join and as stair runs the probe leaves to the stairs

**The roof stair**, the timber back porch (`88od-xat-houses.js` `xatStair`, `G.userData.xatwalks[].rooms`):
- the foot (the entry): the yard, or the uphill street on a slope house
- each storey's two flights: stair rooms, whose floors are a slope
- the half landing between the flights, and the landing at the next floor
- the roof landing and the roof deck

These are linked from the foot to the deck and are open to the sky (`noCeil`). The flights' floors are measured by the walk
audit (`verify.py atitlan-stair-walk`), which this read-back does not repeat.

## The run of 2026-12-09

| kind | count | |
|---|---|---|
| height, piece, reach, overlap, unfurnished, sparse | 0 | every room's floor and ceiling where its record puts it; all 1737 rooms reached from 426 entrances (a rear door on every floor's porch) |
| door (gated sub-kinds) | 0 | every planned door cut and opening onto its room |
| door: onto unclaimed | 23 | not gated: a street door's outside lies in its own deep stone surround (lintel and jambs 0.45 m out), which the probe reads as enclosed |
| unclaimed | 243 | not gated: 216 beside the porches (the picket rails close the slot under a landing on four sides) and 27 in the solid cellars (a 1.2 m store, not planned) |

The interiors' first reads found four faults, now fixed:
- **The furnishing pass planned other houses than the ones drawn.** The planner seeds its picks from the rooms' ids, so its
  own prefix put the stairs on the other wall. The pass now plans with the drawn plan's prefix and renames the ids (`94a`).
- **The undercrofts stood in earth.** A slope lot's earth filled the cut under the house. It now stops at the ground floor
  under the house (`88od` `buildXatHill`).
- **Two pieces stood over a void, by the probe.** A chest was centred on the seam between two floor boxes, and a ray down a
  shared edge misses both. `tools/asbuilt/probe.js` now tries a miss again 2 cm round the piece.
- **19 tienda doors were counted uncut.** The counter's way in is now the door the record plans (`88ob`); `KDOORCUT` matches an
  opening wider than its door.

The walk audit's first run (2026-12-08) is the history behind the stair's zeros: it found 82 of the 84 stairs faulty
(`ATITLAN.md`, "The roof stair and the roof garden"), and the drawer and the record were fixed before the read-back.
