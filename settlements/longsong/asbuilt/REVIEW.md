# Longsong as built: the third run, after the open issues (2026-12-07)

`tools/asbuilt/asbuilt.py --adapter longsong` on the page of `claude/longsong-asbuilt-fixes-769473` with
`claude/longsong-drum-fill` through P7 (34a7f7cd3, the Grand Library) merged in. 25 units, 747 rooms, 69 sheets,
**236 findings** (`FINDINGS.md`; codes below are `<sheet> <code>`). The first run (dbbcb8999, 728 rooms) had 363, the
second 263.

| kind | first run | second run | this run |
|---|---|---|---|
| U unclaimed | 114 | 99 | 98 |
| H height | 156 | 111 | 94 (every one "the outer architecture stands inside the room") |
| D door | 81 | 25 | 16 |
| P piece over no floor | 10 | 0 | 0 |
| O overlap | 1 | 0 | 0 |
| F unfurnished | 1 | 0 | 0 |
| S sparse | - | 28 | 28 |

The same page passes `verify.py dist/longsong.html --assert` (110 checks).

## Fixed in the third run

- **The granite face in the ward houses' ground-floor rooms** was the ward terraces' retaining wall, drawn straight
  through every house standing over a step: it stops at a house now (`64`).
- **The Closed Ward's fields**: the farm lays no bed or pool under a building (`40b`).
- **The printing house's walk**: the box of rooms is narrower (.72 of the oval, from .8), so the walk is a ring; its nine
  door findings are one (the east walk's way out, below).
- **The open vault's shelves** stood across its four doorways (the closed vault's, the Oath Room's, the Sealed Library's,
  the Cistern's): no bay stands in a doorway (`66`). Not an as-built finding: Godot's navmesh found it.
- **Window reveals through a room** (`87`): a facade's window within 4 m of a wall was taken for that wall's window even
  with another room between, so the L3 passages to the front range had the north window's reveal across them 1.4 m over
  the floor (and no walker reached the 82 L3 outer cells). A window is a wall's only when no room lies between.
- **A flight and the doors beside it** (`57a`): a flight blocks its room's floor only where its underside is under 2.3 m.
  The rooms short of a required piece went from 11 to 7.

## Fixed in the second run (the first run's faults, by its numbers)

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

- **The Red Vestibule and the Assembly** (`white-palace/02-y40` D2): the 3.8 m between them is a record now
  (`rp.k0.assembly-way`, the brick passage `64` draws) and both doors name it, but the record is open ground to the tool,
  so the Assembly's door still reads "enclosed space no room claims". The doors are cut and walked.
- **The printing house's east walk** (`printing-house/00-ym7_5` D1): its way out reads the eave over it.
- **The Lower Gate's hall** (`02-y40` D1) and the ward gates (`smithy`, `barracks`, `caravanserai` D1): the way out
  comes out under the gate's own timber 1.1 m up. Not looked at in the page: a porch or the gate's leaf.
- **"The stair down" doors** of the ward houses' upper floors (10 D): the tool cannot tell (the stair is not a room).
- **Unclaimed space**: in front of the base, behind the Red Palace's south kora, both pylons of the gatehouse from
  y -2.7 to 20.7 (the towers are hollow over their rooms), the Eastern Watch's roof storeys, the Hall of Forms' roof
  space, the drum's cone. No records were added: each would be a new room id in the sim's and Godot's data for space
  nobody enters.
- **Sparse rooms** (S, 28): most within 1.5 times the target (the adapter's `sparseTarget`, FURNISH-PLAN.md section 4).
- **7 rooms short of a required piece** in the bake (the verify allows 13): `rp.k0.deep-stair` (its door stands at the
  shaft's edge), the caravanserai's and the Geomancers' stairs on both floors (the way out to the court opens under the
  low half of the flight: 1.7 to 2.5 m of headroom, a real fault of those two houses' plans), and the L4 masters'
  corridors (`wp.k4.cells-ie.corridor`, `-iw`: a door at the corridor's end stands in the stair's opening).
- **Window and door frames** (most of the 94 H, under 15 m2): the tool. The hit is window glass and its frame 0.3 m
  inside the record's wall line.

## Next

The rerun is one command (`tools/asbuilt/README.md`). The record splits FURNISH-PLAN proposes (the Chroniclers' cells,
the masters' room, the service stairs) are not done: their ids are in the sim's and Godot's data.
