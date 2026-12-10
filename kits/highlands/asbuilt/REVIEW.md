# The Highlands kit, as built: review (rewritten 2026-12-08, after the fix)

`tools/asbuilt` (adapter `highlands`: the Xanadu base with `classify: 'generic'`, query `?interiors=1`) on
`kits/highlands/dist/highlands.html`, branch `claude/asbuilt-b-towns2-0c2ca2` (as-built session B). `FINDINGS.md` lists every
finding; the sheets are not committed. The first review (origin/main e28e98461) is in this file's history.

The run: page ready in 23 s, no page errors; 146 units, 829 rooms; the index read 289 meshes (3.03 M triangles); 1,603
findings (3,295 before); 146 s.

| | before | after |
|---|---|---|
| rooms reached | 19 of 829 (10 entrances) | **642 of 829** (183 entrances) |
| door: into a wall | 252 | 62 |
| door: not opened | 66 | 71 |
| door: onto unclaimed | 3 | 38 |
| piece over a void | 939 | 116 |
| height: floor / no floor | 185 / 12 | 39 / 6 |
| height: taller / shorter | 131 / 41 | 57 / 34 |
| height: shell inside | 295 | 406 |
| unclaimed: enclosed | 556 | 490 |
| sparse (new with K3, the furnishing floor) | | 103 |

## 0. FIXED: the street doors were not cut (the kit sheet never took the hollow walls)

The cause was not in the builders. `kits/highlands/build.py` took the Vernacular's openings (69e5) but **not its hollow walls**
(`69e-vern-hollow.js`, `69e6-vern-autobody.js`: `highlands.py` `HOLLOW`), which the Highlands settlement page and Ardent
take. So on the kit's own sheet every block stayed solid with `?interiors=1`, `vaWrapDoorway` was never defined (71c), and
the planned rooms stood inside solid boxes: the doors opened into the gap between the plan's wall line and the drawn face.
`globalThis.KDOORCUT` was empty on the page, which is what gave it away. Fix: `build.py` takes `khl.HOLLOW` (both
`highlands.html` and `highlands-halls.html`; nothing changes with the interiors off).

The guard: `verify.py dist/highlands.html --assert --interiors` (new: `kits/iziz-vernacular/sheet_verify.py --interiors`)
opens the page with the interiors on, so the harness's `doors-cut` assert reads `KDOORCUT.vauto`: 256 planned, 231 cut, 25
uncut, recorded in `tools/asbuilt/doors_expected.json` (`highlands.html`; a count may only fall). The sheet's `doors` check
now accepts unlocked leaves when the page runs with the interiors on.

## 1. STILL OPEN: 25 planned doors 69e6 leaves uncut

- **8 "off the footprint"**: the arcaded tenement's four shop doors (`hl_rep_house_mid_c` and its reclaimed twin). The
  record is right (the ground storey stands back behind the arcade: `levels[0].poly`); 69e6 `vaPlanDoors` measures a door
  against the body's `poly`, not its level-0 poly. One line in 69e6, but 69e6 reaches 46 builds: parked in `TODO.md`, "Ride
  along with the next all-builds rebuild".
- **17 "on no hollow face"**: the builder's block does not match the plan's shell, so it is drawn solid. The farmstead's
  byre (both twins, 6 doors: a 1.4 m rubble box under a 20 m Fach box, against a 17 m record trimmed where it meets the
  barn), the poor house B's lean-to (3), the arsenal's two fronts, the scavengers' depot, the wall tower (both twins), the
  two koshki towers, the saltpeter mill. Each wants its builder's block split to the record or the record moved to the
  block: per-builder work, not done here.

## 2. STILL OPEN: the doors the tool reads (62 "into a wall", 71 "not opened", 38 "onto unclaimed")

- "Into a wall": most meet a kit piece standing in front of the doorway, 0.15-0.65 m out: the tank and silo houses' own
  tanks (`hTankC`, `hSiloC`), porch columns (`hCol`), a pane (`kglass:clear`) in the Saxon townhouse's door. The stage
  tenement (5) and the forgehouse (5) lead.
- "Not opened": the bamboo row cottages' street doors 0.12 m off their line (`hBMatB`, the woven wall: `hl_rep_house_poor_c`,
  both twins, the 69e6 count calls them cut), the gasholder (9), the Hall (5), the fortress (5), inner doors of the Peles
  villa (`villa.hall>villa.kitchen`: a partition 69e drew uncut).
- "Onto unclaimed" (new now the doors open): a way out under the eaves of a roof that comes down past the door (the izba's
  shingles 0.82 m up, the merchant's gable) or onto a porch the plan does not record (the inns, 5 each; the hospital, the
  stables). Mostly the plan's: a porch or gallery is not a room.

## 3. STILL OPEN: 187 rooms cut off in 97 groups

They follow sections 1 and 2: the fortress (18), the Hall of the Republic (11), the forgehouse (10), the gasholder (9), the
Peles villa's reclaimed twin (7), the powder works (6). The rest are one to five rooms a building.

## 4. Floors, ceilings, the rest (smaller now, and as the first review read them)

- 116 pieces over a void: the large smithy (36, both twins), the stage tenement (13), the hull naust (13).
- 39 floors off the record, 6 rooms with no floor within 6 m (the lean-to, the lantern stall's shop and their kin: the
  blocks drawn solid in section 1).
- Ceilings: 57 taller (the rich house B's double-height chambers), 34 shorter (roof pitch cutting top storeys), 406 shell
  inside (sloped roofs and gables in the rooms' volume; more now the walls are hollow and the roof is read inside).
- 103 sparse rooms (K3): studies, workshops, stores and libraries under the catalog's target.
- 4 overlaps: the Hall's chamber and galleries, as before.
- 490 enclosed: volume no room claims, mostly the fortress, the Hall, the temple and the forgehouse.
