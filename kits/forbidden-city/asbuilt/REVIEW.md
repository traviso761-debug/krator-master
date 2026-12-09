# The Forbidden City as built: four runs and what they changed (2026-12-08)

`tools/asbuilt/asbuilt.py kits/forbidden-city/dist/forbidden-city.html --adapter forbidden-city` on the page of
`claude/wizardly-archimedes-q5n8pg`. 104 units (every star and range), 2,830 rooms on five storeys, **6 findings**
(`FINDINGS.md`). The first run, on the page as it was pushed (37d772ee6: the ground floor's 512 rooms), had 2,472.
`FINDINGS.md` is a fifth run, made after the last fix below (the stairheads): the same six.

| kind | first run | second | third | this run |
|---|---|---|---|---|
| rooms | 512 | 1,621 | 2,830 | 2,830 |
| U unclaimed | 968 | 529 | 120 | 4 |
| H height | 430 | 2 | 0 | 0 |
| D door | 562 | 122 | 0 | 0 |
| R reach (rooms cut off) | 512 | 0 | 0 | 0 |
| P piece over no floor | 0 | 0 | 0 | 0 |
| O overlap | 0 | 0 | 30 | 0 |
| F unfurnished | 0 | 0 | 0 | 0 |
| S sparse | not checked | 427 | 36 | 2 |

The page passes `verify.py dist/forbidden-city.html --assert --all-views`, and the records pass
`node tests/test-forbidden-city.js` (44 checks).

## What the first run said

The page drew a plan cut, not rooms: a floor and a 2.4 m stub of wall for one room in each part of a ground floor.
So the tool found every room without a ceiling (430), no doorway cut in any shell (562: the star and range hulls were
whole, the doors were records only), so no room reached from outside (512), and every upper floor, roof space and the
rest of each ground floor enclosed and claimed by nothing (968).

## Fixed

1. **Every storey is rooms** (`42c`). A star's tier is a chamber in its valleys, an aisle between each two points cut
   across into rooms, each point cut across into rooms and a tip; a tier too small for that is one star-shaped room. A
   range is a room to a bay (two cells to a bay in a cells range), and on an upper storey a gallery along the court side
   with a room to a bay off it. 512 rooms became 2,830 (1,441 on the ground, 1,195 on the second storey, 194 above).
2. **Rooms are drawn whole** (`57`): floor, walls to the ceiling with a gap for each door, the doorway's jambs,
   threshold and soffit through the wall's depth, the ceiling. Roofs off hides what is over 2 m (`up` buckets) and shows
   the cut's own faces (`cut` buckets); the probe reads the rooms whole.
3. **The shells are cut for their doors** (`kits/star-arcology/src/52`, `53`). `SA.wallWithDoors` cuts a star's ground
   tier and a range's court wall at each way out (`FC.openings`): jambs, lintel and a bronze leaf. 1,062 doorways. With
   no doors asked the Star Arcology's own page is unchanged.
4. **Stairs** (`42c`). 88 stairs and one ladder as fixtures with `links` both ways; a stair is searched for on a grid
   of places in the rooms it joins, clear of doors. A range's is a steep flight along its back wall. The tool did not
   catch one fault here: a stairhead in `fc.n.bureau.war` opened 0.5 m from a wall. The furnisher's own audit did, and
   only when every room was furnished (1 of 2,653): a flight's foot and head must now each open on floor of their own
   room, and a range that finds no stair fails the record audit (it used to get a link with no stair drawn).
5. **Roof spaces are records**: 129 `loft` rooms (`roof: true`, not furnished) fill the void under each ring roof, crown
   and pitched range roof.
6. **Rooms the size of their programmes.** The second run found 427 rooms too bare: a 600 m2 aisle held a bureau's one
   desk. Aisles and points are cut across at about 9 m, a cell is at most 36 m2, and a room over 75 m2 takes its kind's
   programme scaled (`FC.FURN`: required pieces twice, optional ones once per 58 m2, to nine times).
7. **A valley pier** in the stars without aisles, a **battered wall foot** 10 cm inside two ranges (`42b`: a range
   stands 1.2 m further off a Founding wall).
8. **What is not a room is said so** (`FC.asbuilt`, undrawn records the probe claims space by and does not check):
   the strip under each building's eaves (out of doors), the core of each curtain wall and gatehouse pier (masonry,
   drawn as its faces), the slab between two storeys. Of the 968, 365 were these: 529 less 120 for eaves and wall cores
   in the third run, 116 for gatehouse piers and slabs in this one. They were laid over one another at the wall corners
   in the third run (30 overlaps); a wall's core now stops at the face of one already laid and the eaves' strip is as
   deep as the masonry beside it lets it be.

## What stays open

- **U, 4: the finials.** `fc.s.hall`, `fc.sw.hall`, `fc.n.hall` (the gilt lantern over each crown) and `fc.sw.tube`: a
  2 m by 2 m hollow inside a finial, over the roof space's record. Drawn as a shell, holds nothing; not worth a record.
- **S, 2: two guard rooms** (`fc.nw.armoury.room.0`, 230.8 m2, one piece per 10.03 m2; `fc.nw.quiet.room.0`, 270.3 m2,
  per 10.4) against a target of 10 for a barracks. The barracks programme's optional pieces run out before its floor
  does; within a hair of the target and left.
- **The sparse targets are this adapter's own** (`FC.SPARSE`: 16 m2 a piece for an audience hall, shrine or
  antechamber, 9 to 14 for living rooms, 11 otherwise). A great hall's chamber (`tall`) is not checked: it is kept open
  for a court to stand in.
- **What the tool does not see.** A stairwell is a dark patch with a rail on three sides: the slab over a stair is not
  cut, so the flight meets a ceiling. `fc.se.hall` has a ladder where no stair fits. Gatehouses and corner towers have
  no rooms (claimed as masonry). The plan cut is not walked: the rooms are not in `core/walk`.
- **Cost.** Furnished whole the precinct is 2,653 rooms and 45,067 pieces; a court's storey is 190 rooms, some 4,400
  pieces and 1.8 M triangles. It is not drawn whole: the furniture is batched in 36 m cells and comes by distance
  (`FC.LOD`, the owner's ask): a walker in the South court's hall is shown 0.72 M, a camera 200 m over the court the
  large pieces only (0.61 M), the far side of the precinct none. A piece has no cheaper far form yet.
- **What this taught the next build** is `kits/ancients/targets/sanctum/PLAN-INTERIORS.md`, section 1.
