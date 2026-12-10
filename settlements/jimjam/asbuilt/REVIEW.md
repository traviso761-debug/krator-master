# Jimjam (the city's palace, temples, landmarks and sample houses), as built: review (2026-12-10)

`tools/asbuilt` (adapter `jimjam`, `--index-per-unit`) on `settlements/jimjam/dist/jimjam.html`: the rooms
targets/city/90-jj-interiors.js furnishes (`ROOM()` through `KratorInteriors.furnishRoom`), the storeys joined by the stairs it
registers in core/walk (`KWALK.strip`, tag `stair`). 12 units: nine landmarks (`lm.*`) and three sample houses (`lot.*`).
`FINDINGS.md` lists every finding; the sheets are not committed. 353 findings after the caravanserai's 70 cells were recorded (228 before them, 303 on 2026-12-07); `verify.py --assert` passes
(VRAM 989 of 1,024 MB).

## Fixed (the towns session, 2026-12-08 to 12-10)

- **The city page never cut a door or a window.** The builders register every door, window and bay (`jjRegOpening`,
  `JJ_OPENINGS`), but the city page baked the walls without `jjCarveOpenings` (the kit page runs it in `jjZFix`). It now
  carves before its bake (`89zp-jj-place.js` `jjCityCarve`: 42,526 wall boxes cut). The full scan, every wall box against every
  opening, did not load in 15 minutes on the whole city, so the city carves tile by tile (48 m tiles, each against the openings
  within its reach): the same cut, loaded in about the old time. A construction prototype's openings (at the origin) are dropped.
- **Floors set to the drawing.** Every storey's `dy` now stands at the drawn floor (25 "floor" findings to 4): the palace's three
  storeys, the temple, the Raja's Eye, the chapterhouse, the court, the Izani ruin, the rich and middle houses.
- **Rooms set on the builders' plans.** The court's two benches are the builder's two blocks (they stand 0.4 m apart: the door
  between them is gone; each has its own street door). The rich house's rooms are its ranges round the court, the court a room
  (`yard`) they all open into, the bedroom over the back range. The school's ranges are solid masses, so its rooms are the cloister
  court, entered by the gate passage; its dormitory stood over no floor and is dropped until the ranges are hollow.

Rooms cut off: 7 to 2. Doors not cut: 5 to 2. Doors into a wall: 2 to 0.

## Still open

- **The Raja's Eye** (`lm.rajas_eye`): the rotunda's street door meets the builder's brick drum (`jj_cyl_brick_8`, 0.4 m from the
  door line), which the carve does not cut (it cuts boxes only), so the rotunda and the vault are cut off. Its drawn floor reads
  0.76 m over the record (two readings on the drum's steps). Needs a door in the drum or the record's door moved to an opening.
- **The caravanserai** (`lm.caravanserai_cut`; laid on its bays 2026-12-10, the owner's ruling): 70 cells, a ground and an upper
  cell in each of the four ranges' nine bays (the gate passage in the front and back ranges' middle ground bay), each between its
  party walls' and its outer and front walls' centre lines, its door the builder's (`jjCaravanseraiCells` in 90-jj-interiors;
  the builder's own cell furnishing, role `cell`, is left out on the city page by 89zp, so kits/interiors furnishes each cell
  once). All 70 are reached, on their floors (ground 0.06, gallery 5.0), under their ceilings. Open: every cell's way out comes
  out in its iwan (the 1.4 m recess between the arcade's piers, under its lintel), which no room claims (70 "onto unclaimed":
  the court, the iwans and the galleries are not records; the upper galleries are reached by the four court stairs, which are
  not registered in core/walk); and the builder's mid-side buttress towers, the back corners' and the gate's two spires stand
  into 11 ground cells (22 "shell inside", 0.5 to 37 m2): the drawing's, not the records'.
- **Upper storeys with no floor drawn:** the middle house's bedroom (3.14 m over the drawing).
- **Ceilings under the records:** the temple's undercroft, archive, antechamber and sanctuary (2.9 to 4.1 m): lower the records'
  `h` or raise the drawn ceilings.
- **No ceiling:** the school's cloister (open to the sky by design), the Whitepass compound (a sunk
  compound with no roof drawn).
- **Ways out onto unclaimed space** (73: the caravanserai's 70 above): the palace's vestibule street door (3.54 m up: the
  plinth's stair is not a room), the rich house's upper bedroom (onto the open court, no gallery drawn).
- **Pieces over a void** (41) and **shell inside** (31): mostly the slabs and steps under the landmarks' rooms where the floor is
  stepped; **enclosed** (99): the landmarks' halls the interiors do not plan.
