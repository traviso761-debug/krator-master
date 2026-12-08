# Marr's governor's palace (`mar_governor_palace`), as built: review (2026-12-08, after the fixes)

`tools/asbuilt` (adapter `vassal-palace`, the tool as on `claude/asbuilt-checks-2`) on `kits/marr/dist/marr-kit.html`, rebuilt
on `claude/iziz-palaces-asbuilt-83a1b1` (from origin/main 8d0f8b7eb): Marr's palace as the page plans and furnishes it, on the
shared vassal palace blueprint (`settlements/iziz/VASSAL-KITS.md` section 3), the same plan as Talia's
(`kits/talia/palace/asbuilt/REVIEW.md`). `FINDINGS.md` lists every finding; `<unit>/NN-y<level>.svg` are the sheets.

The run: 51 rooms (the 49 of 2026-12-07 and the two stair wells now recorded as stair rooms); 140,346 triangles; 52 findings,
down from 101 on the same tool before the fixes: no reach finding, no unfurnished room, no planned door uncut, and the storeys
on the plan.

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

## Left for the owner

- **The hall is drawn double height** (ceiling 10.98, the record's top 6.45: +4.53 m), as at Talia's: the decks hid it before.
  The record says one storey; the builder draws the audience hall through both.
- **Three ways out "into enclosed space"**, inside the walled grounds: the kitchen's (`kitch0 > out`, under the kitchen dome's
  rim 4.4 m up), the service room's and the A shrine's (`serv > out#2`, `shrA > out#1`, under the balcony and the mirador,
  1.0 to 1.2 m deep, 4 m up). Read as by design: covered doors onto the yard.

## Smaller (unchanged)

- 39 unclaimed pockets: closets between the pavilions and the block, the roofs and the towers' tops.
- "Shell inside" in the hall (the dais and the ring) and the two stair rooms (the plan's own stairs).
- 6 sparse rooms.
