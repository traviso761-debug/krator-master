# Talia's governor's palace (`tal_governor_palace`), as built: review (2026-12-08, after the fixes)

`tools/asbuilt` (adapter `vassal-palace`, the tool as on `claude/asbuilt-checks-2`) on `kits/talia/dist/talia.html`, rebuilt
on `claude/iziz-palaces-asbuilt-83a1b1` (from origin/main 8d0f8b7eb): Talia's palace as the page plans and furnishes it
(`IX.sets.instantiate`, 95i's `IX.furnishRoom`), on the shared vassal palace blueprint (`settlements/iziz/VASSAL-KITS.md`
section 3). `FINDINGS.md` lists every finding; `<unit>/NN-y<level>.svg` are the sheets.

The run: 54 rooms (the 49 of 2026-12-07, the loggia, the two stair wells now recorded as stair rooms, and the hall's two
aisles); 248,896 triangles; 39 findings, down from 61 on the same tool before the fixes: no reach finding, no unfurnished
room, no overlap, no planned door uncut.

## What was fixed (2026-12-08)

- **The upper corner pavilions were shut in, and the ground ones had a second wall behind the door.** Two causes. The hollow
  block was one two-storey body, and 69e's `vnHollowFlush` cannot cut two openings stacked on one face (the first's wall
  over it runs to the body's top), so the upper doors over the ground ones were never cut: the block is now drawn as one
  body per storey (`74t`, with the rooms on). And the pavilion doors stood where the block's face meets the drum's ring
  wall, so the doorway ran into the ring's jamb 0.3 to 0.46 m beyond: the four pavilion doors on both storeys moved to
  v = ±16.6 (`kits/interiors/sets/talia.js`), where the way through lies inside the drum's disc.
- **The service room's and the A shrine's ways out** were not cut (the same stacking): cut now.
- **The vestibule's third way out came out in a sealed box**: the loggia's front screen was a solid plaster block. With the
  rooms on, the screen is six arches on piers with the wall above their springing, the arcade's leaves unlocked, and the
  loggia is a room of the set (an antechamber, furnished), its three arches the terrace doors.
- **The bath's and the stair top's ways out led into the stairwells** (`bstV`, `pstV`), which no room claimed: the wells are
  now stair rooms (with a full `stairwell` fixture, so nothing is furnished in them), and the stair top `pstTop` is a
  `stair_landing`, not a 1 m² antechamber left unfurnished.
- With the block split, Talia's tidy (`69u`'s `tanHollowTidy`) would have closed the ground storey's body with a ceiling at
  6.48 across the hall's well and the stairwells: a body with its storey drawn on it (`noCeil`) gets none.
- **The hall is double height in its record** (the owner, 2026-12-08: "records say double"): the audience hall rises through
  both storeys to its coffered ceiling over the well (10.63), and the set's record now says so (`kits/interiors/sets/talia.js`,
  top LV[1].y + LV[1].h - 0.32), so the drawing stands and the +4.18 m finding is gone. The record is the well between the
  upper galleries (v -5.5 .. 5.5); the strips under the galleries are two one-storey aisles open to it (`hallAL`, `hallAR`),
  so the hall overlaps no gallery record. The open sides have no leaf (`swing: 'none'`): a 13.6 m door's swing would cover
  the whole well, and the seat of state and the council table found no place (kits/interiors `verify.py`). The well holds 21
  pieces, as the one record did.
- **The stair rooms' doors had no walkable cell inside them** (kits/interiors `verify.py`): the stairwell fixture covered the
  whole room. It now stops 0.9 m short of every side a door is on; the stair top keeps none.

## Accepted by the owner (2026-12-08, "by design")

- **The service room's and the A shrine's ways out** (`serv > out#2`, `shrA > out#1`) come out "in enclosed space": under the
  roof cornice's 0.37 m lip 10.7 m up, between the pavilions' drums and the terrace walls. They are open doors onto the
  grounds; the tool takes a cornice lip that high for a roof. They stay as they are.

## Smaller (unchanged)

- 29 unclaimed pockets: closets between the pavilions and the main block, the roofs and the towers' tops.
- "Shell inside" in the hall (the dais, 13.6 m²) and in the two stair rooms (the stairs' stringers and treads): the tool reads
  the plan's own stairs as outer architecture.
- 5 sparse rooms (the loggia among them: an open arcade with a few benches).
