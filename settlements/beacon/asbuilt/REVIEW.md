# The Beacon, as built: review (2026-12-07)

## Rerun after the fixes (2026-12-07, branch `claude/monastery-asbuilt-fixes-8f96c0`)

The Qiblai kit's interiors (`kits/qiblai/src/89q5f`, `89q5s`) were changed for the monasteries (as-built plan 1, M1-M4, M6): the
furnisher's caps scale with a room's area (`qnWithCaps`, up to 3x a 30 m2 room's), every planned door is cut in the kit's blocks
and counted (`KDOORCUT.qiblai`), and the ground is dug out of the shells. The Beacon's page was rebuilt (and given a page-pack
record, which took it from 16.06 MB, over its cap, to 11.2 MB).

| | first run | rerun |
|---|---|---|
| rooms | 71 | 71 |
| pieces | 596 (8.4 a room) | 1,401 (19.7 a room) |
| door, piece, overlap, unfurnished | 0 | 0 |
| height ("shell inside") | 15 | 15 |
| unclaimed | 4 | 4 |
| reach (cut off) | not checked | 35 |

- Section 1 (thin furnishing): **fixed** by the caps by area.
- Sections 2 and 3: unchanged, and not faults (stairs read as shell; the plinth and tower spaces).
- The 35 "cut off" are the tool's: the Xanadu/Qiblai adapters give the reach check no stair links, so every upper storey reads as
  cut off (as-built plan 3).

---

The first run (2026-12-07, origin/main 9280ab8dd), as written then:

`tools/asbuilt` (adapter `beacon`) on `settlements/beacon/dist/beacon.html` (origin/main 9280ab8dd): the fifteen buildings whose
interiors are the Qiblai kit's types (90w-bc-interiors.js, B8), each planned on its building's shell and placed as the group
`interior:<id>` (`BC_IX.T`). `FINDINGS.md` lists every finding; `<building>/NN-y<level>.png` are the sheets. Nothing in the
build was changed.

The run: page ready in 13 s; 15 buildings, 71 rooms, 596 pieces; 49,000 triangles of interior walls and floors indexed; 20
findings, none of them a door, a piece or an overlap.

| building | rooms | pieces | findings |
|---|---|---|---|
| plinth (under the Beacon's tower) | 8 | 51 | 3 height, 4 unclaimed (the tower shaft) |
| guests | 7 | 60 | 1 |
| granary | 5 | 34 | 1 |
| labrang | 17 | 148 | 3 |
| household | 3 | 17 | 1 |
| novrange (the novices' range) | 5 | 59 | 1 |
| novmaster | 2 | 17 | 1 |
| infirmary | 5 | 47 | 1 |
| school | 5 | 54 | 1 |
| kitchen | 3 | 17 | 1 |
| lights | 3 | 34 | 1 |
| refectory, butter, generator, workshop | 2 each | 20, 16, 11, 11 | 0 |

## What is right

Every doorway the planner records is cut in the drawn wall and comes out in the room its record names (the green dots on
every sheet), every piece stands on a drawn floor inside its room, and no room record overlaps another. The Beacon is the
cleanest page the tool has read so far.

## 1. Thin furnishing (the one thing worth work): fixed (caps by area; 19.7 a room)

596 pieces in 71 rooms is 8.4 a room; the labrang's two cells hold 2 pieces each, the small service buildings (butter,
generator, workshop, kitchen, household) 5 to 8 a room. The same remedy as Longsong's (`settlements/longsong/FURNISH-PLAN.md`:
a station per bay, caps by area, `decor()` in every room over 150 m², surface items) applies, through the Qiblai kit's
programmes (`program` in `BC_IX.T[id]`).

## 2. The stairs read as "shell inside" (11 findings): not a fault

In eleven buildings one ground-storey room (the labrang's lobby, the kitchen's kitchen, the lights' shrine, the guests' hall)
has about 118.5 m² of the interior's own faces 1.47 m over its floor, at the room's stair (the same 118.48 m² appears at
the stairs of the Red Monastery's lip houses). It is the Qiblai kit's stair standing in the room it rises from: the tool
counts it as structure inside the room. Not a fault; the tool should leave a room's own stair out (a follow-up for it).

## 3. The plinth and the tower

The plinth's rooms are right; above them the Beacon's tower rises to y 1,748, and the tool cut its drawn volume every 4.5 m
(sheets 04 to 195, "unrecorded"): the four small enclosed spaces it reports (54 to 77 m², x -5..6, z -8..-1) are inside the
tower's shaft, which no room claims. That is by design unless the shaft is meant to be walked.

## What the tool may misread here

Only the interiors' own walls are indexed (the buildings' outer masses are not in the `interior:` groups), so a way out is
checked against the interior's shell alone.
