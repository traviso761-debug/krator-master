# Xanadu kit, the Atitlan stone houses: the as-built review

Read back from `kits/xanadu/dist/xanadu-atitlan.html` (`python tools/build.py kits/xanadu --atitlan`) by `tools/asbuilt` with the
adapter `xanadu-atitlan` (2026-12-09):

    $env:KRATOR_GL='gpu'; python tools/harness.py lock --lane arc -- python tools/asbuilt/asbuilt.py kits/xanadu/dist/xanadu-atitlan.html --adapter xanadu-atitlan --out kits/xanadu/asbuilt/atitlan

`atitlan/FINDINGS.md` and `atitlan/findings.json` are the run's own output; the per-unit sheets (`atitlan/h<n>/`) are not
committed (rerun the tool). The page is in `ASBUILT_NIGHTLY` (`tools/test_all.py`), its budget in `tools/asbuilt/budgets.json`.
Every gated kind is at 0.

## What is read

The houses have no interiors yet: each storey is drawn as a solid block of stone (`ATITLAN.md`, Follow-ups). What the tool reads
back is the way up outside them, the roof stair and the roof deck it serves. Each stair records its rooms on its group
(`88od-xat-houses.js` `xatStair`, `G.userData.xatwalks[].rooms`):
- **The foot** (the entry): the yard, or the uphill street on a slope house.
- **Each storey's two flights**: stair rooms, whose floors are a slope.
- **The landings**: the half landing between the flights, and the landing at the next floor.
- **The roof landing and the roof deck.**

The rooms are linked from the foot to the deck. The landings and the deck are open to the sky (`noCeil`), so their drawn
floors are checked and their ceilings are not. The flights' floors are measured by the walk audit (`verify.py
atitlan-stair-walk`), which this read-back does not repeat.

## The run of 2026-12-09

| kind | count | |
|---|---|---|
| height | 0 | every landing's and deck's drawn floor is where its record puts it |
| reach | 0 | 1184 of 1184 rooms reached from 84 entrances, none cut off |
| overlap | 0 | no two stairs (a row's neighbours' landings meet on the lot line) share volume |
| door, piece, unfurnished, sparse | 0 | no doors, pieces or furnished rooms are recorded yet |
| unclaimed | 315 | the storeys' solid blocks: one each per storey of each house, the probe 1.1 m under a block's top and 1.5 m over its bottom. Not gated. They become rooms when the houses get interiors |

The walk audit's first run (2026-12-08) is the history behind these zeros: it found 82 of the 84 stairs faulty (`ATITLAN.md`,
"The roof stair and the roof garden"), and the drawer and record were fixed before this read-back.
