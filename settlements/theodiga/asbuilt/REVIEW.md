# Theodiga today (the shrine of the Decree and its town), as built: review (2026-12-07)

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
