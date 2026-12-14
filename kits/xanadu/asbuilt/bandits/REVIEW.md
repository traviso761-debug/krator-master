# Xanadu kit, the Black Ninth camp kit: the as-built review

Read back from `kits/xanadu/dist/xanadu-bandits.html` (`python tools/build.py kits/xanadu --bandits`) by `tools/asbuilt` with the
adapter `xanadu-bandits` (2026-12-14, PLAN-BANDITS.md XB4):

    $env:KRATOR_GL='gpu'; python tools/harness.py lock --lane arc -- python tools/asbuilt/asbuilt.py kits/xanadu/dist/xanadu-bandits.html --adapter xanadu-bandits --out kits/xanadu/asbuilt/bandits

`FINDINGS.md` and `findings.json` are the run's own output; the per-unit sheets (`xbh.<n>/`) are not committed (rerun the tool).
The page is in `ASBUILT_NIGHTLY` (`tools/test_all.py`), its budget in `tools/asbuilt/budgets.json`. Every gated kind is at 0.

## What is read

One unit a hollow piece: every standing house of the sheet's rows and of the Hold (the HQ's sub-placed houses), the dojo and the
ronin's range (57 units, 206 rooms). `targets/bandits/94b` keeps the rooms in `window._xbRooms` with their doors and pieces and
the units in `window._interiors.units` with their inside ladders. The adapter gives:
- the built houses' planned rooms (hut, house, hold; the dojo): a level a storey, its outline the storey's head, every level on
  the top storey's back and west lines (`88ze` `levelPoly`), the planner's ladders linking them
- the explicit rooms: a tent's floor where the cloth stands 1.85 m clear, a cave's cells, the range's cells (a cottage below and
  a dormitory above, each with its own door; the upper ones open onto the gallery)

A shattered house is drawn solid and not furnished; the Tower of the Ninth Spoke is not read (its halls wait on the modular
temples' T3).

## The run of 2026-12-14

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
