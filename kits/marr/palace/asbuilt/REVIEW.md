# Marr's governor's palace (`mar_governor_palace`), as built: review (2026-12-08, after the fixes)

`tools/asbuilt` (adapter `vassal-palace`, the tool as on `claude/asbuilt-checks-2`) on `kits/marr/dist/marr-kit.html`, rebuilt
on `claude/iziz-palaces-asbuilt-83a1b1` (from origin/main 8d0f8b7eb): Marr's palace as the page plans and furnishes it, on the
shared vassal palace blueprint (`settlements/iziz/VASSAL-KITS.md` section 3), the same plan as Talia's
(`kits/talia/palace/asbuilt/REVIEW.md`). `FINDINGS.md` lists every finding; `<unit>/NN-y<level>.svg` are the sheets.

The run: 53 rooms (the 49 of 2026-12-07, the two stair wells now recorded as stair rooms, and the hall's two aisles);
140,346 triangles; 43 findings, down from 101 on the same tool before the fixes: no reach finding, no unfurnished room, no
overlap, no planned door uncut, and the storeys on the plan.

## What was fixed (2026-12-08)

- **The storeys were drawn off the plan** (the upper floor 1.19 m high at 7.89, the ground ceilings 2.08 m low at 4.37). Neither
  was Marr's design: 69n's `maHollowTidy` guessed storeys for every hollow body and laid a whole-block timber deck at each
  (959 m² each, tops 4.55 and 7.89), over the plan's own upper floor at 6.7. For a body whose item plans its storeys the tidy
  now takes the plan's levels and draws no deck. **The N2 hook**: the palace publishes `KBUILDCHECK['storey-y'].marr` on the
  page's default load (every storey slab, pavilion disc and the roof's ceiling, each within 0.35 m of a planned floor or
  storey top): 31 checked, **0 bad**. `verify.py --assert` fails it as `planned-storey-y marr`.
- **The upper pavilions `pavCh1` and `pavCo1` were cut off, and the ground ones had a second wall behind the door**: the doors
  stood where the block's face meets the drum's ring wall. The four pavilion doors on both storeys moved to v = ±16.6
  (`kits/interiors/sets/marr.js`), inside the drum's disc. (Marr's own column-cut flush never had Talia's stacking fault.)
- **The stair top's way out led into a stairwell**: the wells `pstV`, `bstV` are stair rooms (a full `stairwell` fixture), and
  `pstTop` is a `stair_landing`, not a 1 m² antechamber left unfurnished.
- **The hall is double height in its record** (the owner, 2026-12-08: "records say double"): the audience hall rises through
  both storeys to the block's roof ceiling (10.98; the decks hid it before), and the set's record now says so
  (`kits/interiors/sets/marr.js`, top LV[1].y + LV[1].h + 0.03), so the drawing stands and the +4.53 m finding is gone. As at Talia's, the record is the
  well between the upper galleries, with two one-storey aisles under them (`hallAL`, `hallAR`), so no record overlaps. The
  open sides have no leaf (`swing: 'none'`): a 13.6 m door's swing covered the whole well and the table and seats found no
  place (kits/interiors `verify.py`).
- **The stair rooms' doors had no walkable cell inside them** (kits/interiors `verify.py`): the stairwell fixture covered the
  whole room. It now stops 0.9 m short of every side a door is on; the stair top keeps none.

## Accepted by the owner (2026-12-08, "by design")

- **Three ways out "into enclosed space"**, inside the walled grounds: the kitchen's (`kitch0 > out`, under the kitchen dome's
  rim 4.4 m up), the service room's and the A shrine's (`serv > out#2`, `shrA > out#1`, under the balcony and the mirador,
  1.0 to 1.2 m deep, 4 m up): covered doors onto the yard. They stay as they are.

## Smaller (unchanged)

- 32 unclaimed pockets: closets between the pavilions and the block, the roofs and the towers' tops.
- "Shell inside" in the hall (the dais and the ring) and the two stair rooms (the plan's own stairs).
- 5 sparse rooms.
