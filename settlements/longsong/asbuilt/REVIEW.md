# Longsong as built: the second run, after the fixes (2026-12-07)

`tools/asbuilt/asbuilt.py --adapter longsong` on the page of `claude/longsong-asbuilt-fixes-769473` with
`claude/longsong-drum-fill` (729ebb0b1) merged in, 114 s. 25 units, 746 rooms, 69 sheets, **263 findings**
(`FINDINGS.md`; codes below are `<sheet> <code>`). The first run (dbbcb8999, 728 rooms) had 363.

| kind | first run | this run |
|---|---|---|
| U unclaimed | 114 | 99 |
| H height | 156 | 111 (every one "the outer architecture stands inside the room"; no ceiling or floor is off any more) |
| D door | 81 | 25 |
| P piece over no floor | 10 | 0 |
| O overlap | 1 | 0 |
| F unfurnished | 1 | 0 |
| S sparse (new check) | - | 28 |

The same page passes `verify.py dist/longsong.html --assert` (110 checks).

## Fixed (the first run's faults, by its numbers)

1. **The Hall of Pillars' twig band** is a band round the walls again, not a plane across the base (`62`).
2. **The L2 front range**: the slab at 49.8 and the hip roof inside the Testimony are gone (`64`).
3. **The Assembly drum**: the drum branch's `ring()` and the drum without cap discs; no brick ceiling in its three
   rooms. The cone over the top room is still an attic no record claims (`white-palace/09-y68_76` U1 346 m2,
   `10-y73_26` U1 154 m2).
4. **The L1 front range's ceiling** meets its records' tops.
5. **The Red Palace's roof rooms and the wings' top rooms**: no ceiling, paint or granite inside them.
6. **Doors.** The front drums' stairs (the paired drums are gone; the Lower Gate's rooms open on the front range's
   rooms either side), novices / arrival, gallery / library, the cell corridors' end doors, the Red wings' stairs, the
   stair hall, the Vault's top (the Deep Stair's doors, the Archivist's door off the slot), the barracks' armoury and
   drill-master, the Geomancers' bath: all cut, or the record moved to where the wall is open. The School's k0/k1
   corridors and the drill hall open by the drum branch's `frontDoor()`.
7. **One record for the Deep Stair** (`rp.k0.deep-stair`; the Vault's keeps the shaft below).
8. **No piece over no floor**: a stair's opening is a void the placer, the wall dress and the hung lanterns keep clear
   of (`57a`, `floorHoles`).
9. **The Room of Slow Water** has its ring of cushions round the basin.
10. **The Eastern Watch** is its room's height. Its roof's four storeys above stay unrecorded (U).
11. **The gatehouse**: the guard room's ceiling is the record's; the pylons' inner faces open where the hall passes;
    the ward wall stops at the pylons instead of inside their rooms.

Records for drawn space: the Debate Court's gallery at k0 and k1 and its roof at k2 (with the doors that led to a
name now links to them), the court's head either side, the printing house's covered walk.

## Still open

- **The printing house's walk** (`printing-house/00-ym7_5` D1-D9): the box of rooms nearly touches the oval of glass
  at its four corners (0.5 m), so the walk is four lenses, not a ring: the corner ways between them are not there, and
  the east walk's way out reads the eave over it. Either the box loses a metre at its corners or the walks get doors
  from the rooms. The fin that stood in the middle of the east doorway is gone.
- **The Red Vestibule and the Assembly** (`white-palace/02-y40` D2, `red-palace/00-y40` D1): each other's way out
  still comes out in 3.8 m no record claims between them. A link between a round room and a rectangle; not done.
- **The Lower Gate's hall** (`02-y40` D1) and the ward gates (`smithy`, `barracks`, `caravanserai` D1): the way out
  comes out under the gate's own timber 1.1 m up. Not looked at in the page: a porch or the gate's leaf.
- **Unclaimed space**: in front of the base (`00-y31` U1 413 m2, `01-y35_5` U1 196 m2), behind the Red Palace's
  south kora (`red-palace/00-y40` U2 318 m2, `01-y44_5` U2 262 m2), both pylons of the gatehouse from y -2.7 to
  20.7 (`gatehouse/01..` U1, U2: the towers are hollow over their rooms), the Eastern Watch's roof, the Hall of Forms'
  roof space, the drum's cone.
- **Sparse rooms** (S, 28): most within 1.5 times the target. The furthest: `base.k-1.passage-w` (one piece per 26
  m2, target 12), `wp.k3.records` (18.7, target 14), `wp.k0.e.in.copper` (13, target 7), the caravanserai's stables
  (14.5, target 9), the smithy's forge and glass shop (12, target 7), `wp.k2.testimony` (13, target 9). The targets
  are the adapter's `sparseTarget` (FURNISH-PLAN.md section 4).
- **11 rooms short of a required piece** in the bake (a door beside a stair's foot: `gate.k0.guard-w`, the specimen
  hall's, the caravanserai's, the Geomancers', the printing house's and the servants' stairs, `rp.k0.deep-stair`, the
  L4 cell corridors); the verify's limit is 13.

## The first run's "probably the tool" items, one example of each looked at in the page

- **Granite in the ward houses** (`carpenters` H2, H3, `infirmary` H1-H3 and the others, 115-201 m2): **real
  geometry.** In the barracks kitchen a granite face stands about 0.5 m high through the room. What draws it was not
  found; open.
- **Window and door frames** (most of the 111 H, under 15 m2): **the tool.** At `wp.k0.stair-east` and a k4 cell the
  hit is window glass and its frame 0.3 m inside the record's wall line.
- **The Closed Ward's fields**: **real.** Under `closed-ward` guest-w1 the floor hit is "The fields" 0.5 m under the
  room: the farm's plots run under the ward's rooms (or those meshes are tagged as architecture). Not fixed: the
  fields are the plan's, not the rooms'.
- **"The stair down" doors** of the ward houses' upper floors (12 D): **the tool cannot tell.** At the barracks
  captain's room the ray meets lime render 1.5 m on: the stairwell's far wall. The stair is not a room.
- `rw.k4.scholars`: the palace's limewash stands 0.09 m inside the record's east edge: real, and too small to matter.

## Next

The rerun is one command (`tools/asbuilt/README.md`). The record splits FURNISH-PLAN proposes (the Chroniclers'
cells, the masters' room, the service stairs) are not done: their ids are in the sim's and Godot's data.
