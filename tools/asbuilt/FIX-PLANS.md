# What the as-built reviews ask for: three pieces of work (2026-12-07)

Plans for three sessions, from the reviews `tools/asbuilt` wrote on 2026-12-07 (each `<build>/asbuilt/REVIEW.md`). Every run
read origin/main 9280ab8dd. Since then origin/main has taken b3907f57c (Xanadu and Qiblai kit packs exported hollow, for
Godot) and fbebca53c (Xanadu's furnishing pass in Godot). Both are Godot-side and are not expected to change the web pages'
faults below, so **each session starts by rerunning the tool on current origin/main** and works from what is still there.

Common to all three:

- The tool is on `claude/longsong-asbuilt` (f8882cb19, not pushed). A session's worktree starts from origin/main and merges
  that branch. `claude/longsong-asbuilt-fixes-769473` (Longsong's fixes) adds a `sparse` finding (S) to `tools/asbuilt` and
  may conflict in `probe.js` and `asbuilt.py`; take both sides.
- Run it as the README says: `$env:KRATOR_GL='gpu'; python tools/harness.py lock --lane arc -- python tools/asbuilt/asbuilt.py
  <page> --adapter <name> --out <build>/asbuilt`. One browser job at a time; stop if C: has under 20 GB free.
- Fix in `src/` and `targets/` only. Rebuild every build a shared change reaches (`CLAUDE.md`, "Rebuild what a shared change
  reaches"), then `python tools/port_baseline.py`, `verify.py --assert`, and rerun the tool. A fix is done when its findings
  are gone from the rerun, and the review is rewritten as fixed / still open.
- The Godot side reads the same records (`tools/kit_rooms.py` -> `godot/data/xanadu/rooms/xanadu-rooms.json`,
  `godot/xanadu/xa_rooms.gd`, `xa_furnish.gd`). A change to a set's rooms or doors re-runs `kit_rooms.py` and the Godot
  room tests (`xa_furnish_test`).
- Other work touches these builds (check the branch before editing): Flashing Eye's people (`claude/flashing-eye-people`),
  the Tempest blueprint (`claude/tempest-blueprint-139453`), the Erewhon citadel blueprint sheets (`settlements/xanadu/citadel`),
  Xanadu's modular cities (`claude/xanadu-modular-plan-982fd6`). Merge from them or keep to other files.

## 1. The monasteries (the Red Monastery, the Azure Dream, the Beacon, the Tempest)

Reviews: `settlements/flashing-eye/asbuilt`, `settlements/azure-dream/asbuilt`, `settlements/beacon/asbuilt`,
`settlements/tempest/asbuilt`.

| # | fault | where | rerun count to beat |
|---|---|---|---|
| M1 | One way out of almost every building is a door panel on the kit's solid mass block (the block's face 0.4-0.5 m past the interior's wall). The only way out of the shrines, corner towers, g.rift, g.mule, g.breath, the ember hall and shaft and the post's dormitory | the Qiblai kit's block round a planned interior: `kits/qiblai/src/89q*` (qnCube and the mass blocks), each page's interiors fragment (`flashing-eye/targets/cone/90fk-fe-interiors.js`, `azure-dream/targets/isle/90ai-ad-interiors.js`, `beacon/targets/house/90w-bc-interiors.js`); Xanadu's 69e6 is the worked example of cutting a block at every planned door | 42 (FE) + 80 (AD) door findings |
| M2 | The lip houses' second door (Mirror, Book, Guest Houses, the Labrang) not cut in the interior's own wall (0.06 m) | the type's door against its wall in the Qiblai types | 4 |
| M3 | The cone's terrain comes up through the lip houses' lowest storey (0.5-1.13 m) and one Azure Dream store | raise the rooms onto the rock or carve the cone (`core/terrain` carve patches) | 7 |
| M4 | The Azure Dream's great monastery: the top storey's floor stops 0.8 m short of the range's west end (10 pieces over a void); the gate hall's record 4.4 m under an 11.7 m hall | `_adGreat`, the gate hall type | 12 |
| M5 | The Tempest: 90 back doors open into a 0.7-1.2 m slot behind the ranges (a dead end); `utse`: two inner doors not cut, one into a wall, 7 pieces over a short upper floor | `settlements/tempest/src/80v-tp-interiors.js` (the `xanadu-tempest` set): move the second door to the court side, or make the slot a recorded passage with ends | 90 + 10 |
| M6 | Thin furnishing: 7.5-8.9 pieces a room; the FE bath holds none; the shrines 3-4, the labrang's cells 2 | the Qiblai kit's programmes (`program` in the types), after `settlements/longsong/FURNISH-PLAN.md` (a station per bay, caps by area, `decor()` over 150 m², surface items) and the `sparse` finding | F 1, S (new) |

Order: M1 and M2 first (one fix in the kit's block cutter mends both Qiblai pages and the Beacon), then M3-M5, then M6.
The Qiblai kit is vendored or read by other builds (Qiblai's city, Gihon, Lightwall, Strongbow's march posts): rebuild them
and check their pages are unchanged or better. Not in scope: the Qiblai kit's stair counted as "shell inside" (the tool's
reading: plan 3, C1).

## 2. Erewhon's citadel and the Pleasure Dome of the Bay

Review: `settlements/xanadu/citadel/asbuilt/REVIEW.md`. Page `settlements/xanadu/dist/erewhon.html?interiors=1` (about nine
minutes to load; adapter `erewhon`).

| # | fault | where | rerun count to beat |
|---|---|---|---|
| C1 | **208 inner doorways not cut**: every citadel building's partitions are drawn whole (the planner's doors are in the records and in core/walk, the drawn wall is solid 0.04 m short of the door line). Whole upper storeys (the Grand Vizier's library, chancery, stair lobby) have no way in a walker can see | the citadel's builder `kits/xanadu` 78n (`xa_cit_*`) draws partitions from the planned rooms without the planner's doors; 89y (`settlements/xanadu/src/89y-xa-interiors.js`) lets the citadel's own defs build their walls. Cut a doorway and stand a core/door leaf at every planned door between two rooms (`planDoors`, `window._interiors`) | 208 "not opened" |
| C2 | The Dome's rooms are each the largest rectangle inside an L-shaped drawn room: the arcaded hall round the font (1,134 m² unclaimed), the south-east bath court (924 m²), the music room's and kitchen's arms, two rooms by the hospital, the round pavilion | `kits/interiors/sets/xanadu.js` (the Dome's item) and 78c/78d: give the rooms their full polygon, or record the arcade and the bath court as rooms of their own, so they are furnished and audited | 59 unclaimed |
| C3 | The Dome's 28 street doors meet a second wall face 0.28 m beyond the first (an inner lining the door does not cut) | 78d's doubled walls | 28 |
| C4 | Ground-storey ceilings drawn 1.3-2.4 m under the record's top (the next storey's floor package): tall pieces stand into it | the set's storey heights or 78n's floor thickness; check the furnisher's tall pieces | 133 "shell inside" (minor) |

Order: C1 (the one fault a player meets), C2, C3; C4 only if tall pieces are seen clipping. kits/xanadu is vendored by
many builds: 78n and 78c/78d reach Erewhon and the sheet (`kits/xanadu`), and whatever else takes the citadel defs; rebuild
them all. Then re-export the Xanadu pack and rerun `tools/kit_rooms.py` so Godot's doors match.

## 3. Checks that keep these faults from coming back

The faults above share three causes: a builder that draws walls from the planned rooms without the planned doors (C1, M1,
Drum and Torus's 1,800 uncut doors); records that do not match what is drawn (rectangles in L rooms, storeys 1 m off); and
thin or missing furnishing. Each gets a check at the cheapest place it can be caught.

| # | check | where | cost |
|---|---|---|---|
| K1 | **Planned doors cut.** The hollow-wall builders count, for every planned door, whether they cut the wall it is on; the build fails if a planned door is uncut (a `cut === planned` assert on `VAUTO.planDoors`, the Qiblai block cutter, 78n, Drum/Torus's merge) | in the builders, asserted by each page's `verify.py --assert` | none at run time |
| K2 | **Records against the walk.** A data-only node test (no browser): every room's door lies on its outline and leads to a room or out; every room is reached from an entrance over the door graph (the tool's R, on records alone); a room's record area against the core/walk floor under it (catches the Dome's rectangles) | `kits/interiors` (beside `test-rooms`), run by `tools/test_all.py` | seconds |
| K3 | **Furnishing floor.** Pieces per room by kind and area, against a target table (Longsong's `sparseTarget`, the `sparse` finding): the furnisher reports rooms under target, the test fails over a set number | `core/furnish` / `kits/interiors` summary, `test_all` | seconds |
| K4 | **The tool as a nightly gate.** `asbuilt.py --assert <budgets.json>`: per page, the counts of the real-fault kinds (door not opened / into a wall, piece over a void, floor, reach, unfurnished, sparse) may not rise above the last accepted run's; wired into `test_all.py --nightly` for the pages with adapters, one at a time on the lane lock | `tools/asbuilt`, `tools/test_all.py`, `.github/workflows` nightly | minutes a page on the GPU lane |
| K5 | **Less noise first**, so a gate can be trusted: leave a room's own stair out of "shell inside"; index the terrain as ground on the Drum/Torus pages (the shamans' domes); a tank pod's curved floor; a door standing mid-slab (Torus's portals) | `tools/asbuilt/probe.js`, the adapters | |
| K6 | **The rule.** `CLAUDE.md` and `README.md`: a build with interiors runs `tools/asbuilt` before it is called done and keeps its `asbuilt/REVIEW.md` current, as `tools/check_core_use.py` holds the core-module rule; `kits/interiors/API.md` says a builder that draws walls must cut every planned door | docs | |

Order: K5, then K1 and K2 (they would have caught every door fault in these reviews without a browser), K3, K4, K6.
This session owns `tools/asbuilt` and `tools/test_all.py`; the fix sessions (1, 2) leave those files to it. Merge
`claude/longsong-asbuilt` and the Longsong fixes branch's `tools/asbuilt` changes first.
