# Xanadu kit, the Black Ninth camp kit: the as-built review

Read back from `kits/xanadu/dist/xanadu-bandits.html` (`python tools/build.py kits/xanadu --bandits`) by `tools/asbuilt` with the
adapter `xanadu-bandits` (2026-12-14, PLAN-BANDITS.md XB4):

    $env:KRATOR_GL='gpu'; python tools/harness.py lock --lane arc -- python tools/asbuilt/asbuilt.py kits/xanadu/dist/xanadu-bandits.html --adapter xanadu-bandits --out kits/xanadu/asbuilt/bandits

`FINDINGS.md` and `findings.json` are the run's own output; the per-unit sheets (`xbh.<n>/`) are not committed (rerun the tool).
The page is in `ASBUILT_NIGHTLY` (`tools/test_all.py`), its budget in `tools/asbuilt/budgets.json`. Every gated kind is at 0.

## What is read

One unit a hollow piece: every standing house of the sheet's rows and of the Hold (the HQ's sub-placed houses), the dojo and the
ronin's range, the Tower of the Ninth Spoke (hollow through the temples' opt-in, `extra/88xd`) and the monastery's four
works ranges (`extra/88zl`) (74 units, 432 rooms). `targets/bandits/94b` keeps the rooms in `window._xbRooms` with their doors and pieces and
the units in `window._interiors.units` with their inside ladders. The adapter gives:
- the built houses' planned rooms (hut, house, hold; the dojo): a level a storey, its outline the storey's head, every level on
  the top storey's back and west lines (`88ze` `levelPoly`), the planner's ladders linking them
- the explicit rooms: a tent's floor where the cloth stands 1.85 m clear, a cave's cells, the range's cells (a cottage below and
  a dormitory above, each with its own door; the upper ones open onto the gallery)

- the tower: its shaft one body of nine storeys (each pair sharing one wall line, west, back, east in turn), the nave and the gate
  hall explicit rooms, the nave's columns fixtures

A shattered house is drawn solid and not furnished.

## The run of 2026-12-14 (the tower and the works)

Every gated kind at 0; all 432 rooms reached from 176 entrances; KDOORCUT 188 of 188. Not gated: unclaimed 92 (the battered
storeys' wall-side strips, now in the tower's nine storeys too), door onto unclaimed 26, shell inside 7, shorter 1.

The first reads found, and the fixes:
- **The nave's ceiling 0.76 m low**: the black band under the nave's roof (`xnBand`) was a solid slab across the room. Drawn hollow
  it is a ring in the wall's head (`88xd`), as the string courses between the shaft's stages are.
- **Sparse rooms** (the nave 825 m² as a hall; the shaft's guard, armoury, study at 60-100 m²): the nave is a drill floor
  (`gallery`, benches along it); each storey's program is kinds the furnishing floor holds at any size the planner gives them.
- **The Hold's tower: a storey's doors 0.4 m off its drawn partitions, two rooms cut off.** 69e plans an item once at the origin;
  the furnisher plans it again where it stands, and the planner's cuts on a near-square storey move with the float noise of the
  world's coordinates (`IX.sets.instantiate` rounds world points to the millimetre). The tower's walls are now drawn round the plan
  made where it stands (`88xd` `xtLocalPlan`), and the item key carries the geometry (the Hold's tower and the sheet's shared an id).

## The run of 2026-12-14 (the houses)

| kind | count | |
|---|---|---|
| height:floor, piece, reach, overlap, unfurnished, sparse | 0 | every room's floor where its record puts it; all 206 rooms reached from 122 entrances |
| door (gated sub-kinds) | 0 | every planned door cut and opening onto its room (KDOORCUT: 124 of 124) |
| door: onto unclaimed | 20 | not gated: a ground cell's or a range cell's way out lies under the gallery above it, which the probe reads as enclosed; a hold's back door in its deep battered reveal |
| height: shell inside | 2 | not gated: the great tents' middle pole (0.53 m² of faces), a fixture the furniture keeps clear of |
| unclaimed | 34 | not gated: the wall-side strips a battered storey leaves outside its level's outline (the outline is the storey's head, on the top storey's back and west lines), and the tents' eaves |

The first reads found, and the fixes:
- **Every door blocked**: a felt or brocade hanging drawn across the doorway. On a hollow face it is now pulled aside to the left
  jamb (`88zf` `xbHanging`), as a tent's flap is tied back.
- **No ladder between storeys** (61 then 82 rooms cut off): the planner runs a stair only along a wall both storeys share, and each
  level's outline was its own storey's head, centred, so no wall was shared. The levels now share the top storey's back and west
  lines (`88ze`; the test `test-xb-mod.js` checks it, with a negative).
- **The tents' rooms**: first under the eaves' height (the ceiling 0.75 m over the record), then to the ridge (the roof's slopes
  inside the room). The room is now the floor where the cloth stands 1.85 m clear.
- **Sparse dojo rooms**: the dojo's ground storey is three training halls and their store; its upper storey three dormitories,
  the master's study and a store.
