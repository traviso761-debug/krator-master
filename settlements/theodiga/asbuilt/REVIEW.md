# Theodiga today (the shrine of the Decree and its town), as built: review (2026-12-07)

## Status after the fixes (2026-12-08, branch `claude/quizzical-heisenberg-e025de`)

Rerun with `tools/asbuilt` at 338f400b1 on the rebuilt page (`FINDINGS.md`, `findings.json` here are that run's; no page
errors, 18 units, 6,085 rooms). The tool now also checks reach (`cut off`), which the first run did not: those counts are new,
not regressions.

| | first run | now |
|---|---:|---:|
| dam: doors not opened / into a wall / onto unclaimed | 110 / 13 / 2 | 0 / 1 / 13 |
| dam: overlaps | 500 | 0 |
| dam: floor / shorter / taller | 249 / 327 / 8 | 0 / 0 / 8 |
| dam: shell inside | 2,104 | 777 (772 the probe's, below) |
| dam: unclaimed | 945 | 560 |
| town: doors into a wall / not opened | 699 / 9 | 8 / 3 |
| town: doors onto unclaimed | 0 | 370 |
| town: shell inside / walls above / unclaimed | 433 / 90 / 1,437 | 436 / 90 / 1,460 |

- **Sections 2 and 3, the dam: done, on one plan.** `theodiga_blueprint.py` ("THE DAM'S ONE PLAN") gives the records and
  the drawing the same units:
  - **Crest:** the crest blocks at buildDam's sizes. Block A stops at 416.5 m, under the Dome's deck, which it ran 1.5 m into.
  - **Fin heads:** ten storeys from 368.4 m, on the fins' drawn slabs. They start clear of the dam's face and of the B blocks;
    the fin −138 limit now counts block −7, which the Notch left standing.
  - **Gallery:** its units come from one table and stop short of the Stair of Descent (x 294.4); block +13B does too.
  - **Storeys:** `src/43-th-arc.js` plans storeys at that pitch, each with its slab under it, and gives every door level a
    lobby way out.
  - **Shell:** the new `src/8zz0-th-arc-shell.js` draws the walls round each storey, opened at its ways out, and the roof.
  - **What buildDam leaves out:** the inhabited crest blocks, the fin heads above their first floor, and the dam's inner skin
    through the gallery.
  - **Dressing:** buildDam takes its moss, vines and stains back out of the units' rooms after drawing them, so no `rng()` draw
    moves. The crest's light-tunnel slots and the six cultural domes sit on the plan's roofs.
- **Section 1, the town's doors: done.** The new `src/8ay1b-th-town-doors.js` cuts each scrap kind's prototype at the ways out
  planned for that kind, as `kits/post-apoc/src/91g-door-cut.js` does, and lines each cut with jambs and a head.
  `src/46-th-town-rooms.js` plans each kind once, so the doors cut and the rooms planned are the same set.
- **What is left:**
  - **Town, 370 "onto unclaimed":** the space 0.6 m outside these opened doors lies under the kit's own door leaf
    (`vDoorLeaf`, 196) or a painted panel (`xPaint`, 154). The probe reads that cover as enclosed space. This has not been
    looked at on the page.
  - **Town, 11 door findings left:** 6 into an earth wall (`xEarthB`), 2 into a washed one (`xWashB`), 3 not opened.
  - **Dam, 772 gallery "shell inside":** the rooms' own partitions. The probe insets a room by its bounding box, which on the
    gallery's arc-shaped rooms leaves the partition on the room's own edge inside; checked triangle by triangle, nothing else
    stands there.
  - **Dam, the dome:** its 5 "shell inside", 8 "taller" and the unclaimed space under the re-glazed frame are the first run's.
  - **Dam, the crest:** the doors onto the walk between the A and B blocks come out under the Dome's deck (13 "onto
    unclaimed"); the walk is a covered street that no room claims.
  - **Dam, the Long Gallery:** no floor or ceiling is seen at its sample points on the thin arc (4 each), and it has no way in
    of its own.
  - **Reach (1,556 dam, 2,189 town cut off):** the adapter has no stair links, so every upper storey is cut off.
- **Section 4: unchanged** (the counts in the table).

`tools/asbuilt` (adapter `ancients`) on `kits/ancients/dist/theodiga-today.html` (origin/main 9280ab8dd): the Ancient dam
arcology's plan (`AIK.sites[].plan`: the dam's crest, gallery and fins, the dome) and the town's quarters (`S.town.buildings`:
the reclaimed Xanadu scrap set, `xanadu-scrap`, in the bazaar, the farmers' and the works' quarters), the town drawn by the
trigger without its furniture, so the town's pieces are not checked. `FINDINGS.md` lists every finding;
`<unit>/NN-y<level>.png` are the sheets (137 MB in all: not committed, a rerun rebuilds them). Nothing in the build was changed.

The run: page ready in 19 s, no page errors; 18 units, 6,159 rooms, 37,495 pieces; 4.45 M triangles indexed; 6,941 findings.
The first run read the kit's door leaves as walls (2,527 false "not opened" on the dam); this run leaves them out. Thirty
doors were checked afterwards on the page (origin/main dfee8f43c) with rays in four directions from the door point.

## 1. The town: one way out of most scrap houses meets the house's own mass (699 "into a wall", 9 "not opened"): real

The scrap rows (375), houses (160), bazaar stalls (55), courts (42), stores (30), serais (19) and the rest. Checked by ray at 22
of them: from the door point the ray meets the house's battered mass wall (`xWashB`, `xBatW92`) 0.6-0.7 m away on both sides
along the door's axis, with a door leaf (`vDoorLeaf`) drawn on its face. The interior's second way out (`>out#1`) is planned
through a part of the house the kit drew as a solid block, and only a leaf is stood on it: the Qiblai monasteries' fault
(`settlements/flashing-eye/asbuilt/REVIEW.md`, section 1) in the Xanadu scrap kit. The courts' front stores (`>out#1`) are
closed by a scrap panel (`xsPanelV`) 0.05 m off the door line: boarded up, which may be meant; if so, the plan should not
count it as a way out. The serais' stable-to-store doors meet the mass 0.55 m away: an inner door through solid wall.

## 2. The dam: doors not cut (110 "not opened", 13 "into a wall"): real

68 of the crest's street doors and the gallery's (`th.arc.crest.*.s0.hall>out`, `th.arc.gallery.*`) meet a wall at 0.0 m in
every direction: the dam's crest and gallery are drawn without these doorways. Some crest rooms' doors to their corridor meet a
wall 0.5-1.25 m beyond (`+7B.s3.r2`, `-6A.s0.r0`), and one dome door runs into a wall 0.32 m beyond.

## 3. The dam's records against the drawing

- **500 overlaps** (9,774 m²): the gallery's and the crest's records run through the fins' rooms. One of the two plans
  claims the other's space.
- **249 "floor"**: the fins' rooms stand 0.58 m and 1.31 m under the drawn floor; **327 "shorter"**: the drawn ceilings 0.94
  to 1.67 m under the records' tops.
- **2,104 "shell inside"**: the dam's own structure inside the fins' and crest's records: the same mismatch from the other side.
- **945 unclaimed** inside the dam, and **4 rooms with no floor**, **9 with no ceiling**.

## 4. The town, smaller

- **1,437 unclaimed**: the voids between the scrap buildings' masses and their interiors, and the yards under awnings. Look
  at one row's sheet (`town.bazaar/`) before treating them as missing rooms.
- **433 "shell inside"**, **90 "walls above"**: the kit's mass inside the interiors, and the masses' walls running on over
  the top storey (a parapet or the battered top).
