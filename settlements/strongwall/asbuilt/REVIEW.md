# Strongwall's fort, as built: review (2026-12-08)

`tools/asbuilt` (adapter `strongwall`: the Xanadu base with `classify: 'generic'`, `--index-per-unit`) on
`settlements/strongwall/dist/strongwall.html` (origin/main e28e98461): the fort of the march (`fort_march`), its 57 rooms
furnished by the Xanadu kit. `FINDINGS.md` lists every finding; the sheets (8) are not committed. Nothing in the build was
changed.

The first run (base classify) indexed no walls: the fort stands outside Xanadu's chunk groups, so every room read roofless.
This run takes the generic classify; the fort's walls, floors and ceilings are read (drawn ceilings found over the rooms,
pieces over drawn floors but four).

The run: page ready in 6 s, no page errors; 1 unit, 57 rooms on 9 planes (y 760.4 to 793.2); 260 findings; 106 s.

## Summary: the fort is sound

Every room is reached (57 of 57 from 23 entrances); no door runs into a wall or is left uncut; no rooms overlap.

## 1. Ceilings 0.81 m low (31 "shorter", 32 "shell inside")

The ground storey's workshops and stores (the furnace workshop, the smithy, the strongroom's store, the shop ...): the
drawn ceiling stands 0.81 m under the record's top every time (766.59 against 767.4; 764.59 against 765.4), and the
shell's faces stand inside those rooms (75 to 464 m²). One constant: the kit's slab or roof sits 0.81 m lower than the
plan's storey height, or the records add a slab the drawing does not. A tall piece (a forge hood, a shelf) goes through it.

## 2. The keep's upper rooms: four pieces over no floor

The audience room's azure lamp (y 771.2), and the keep's bedroom (y 775.75): a locker and a candelabra over nothing within
0.7 to 2.55 m. Either the keep's upper floors are not drawn under those spots (a stair well or a gallery's void) or the
pieces stand past the floor's edge.

## 3. Ways out and unclaimed space

- The furnace workshop's door and the keep hall's first door come out in enclosed space (1.1 and 3.2 m up): a covered
  yard or the keep's own volume, not recorded as a room.
- 191 "enclosed": strips about 1 m wide (x -69.9 to -68.9, z -148 to -107 ...) under mesh 7.4 m up: the curtain wall's
  wall-walk and the gaps between the ranges and the wall. Expected.

## Status (the towns session, 2026-12-10)

Accepted as sound; nothing in the build was changed and the run was not repeated. Open, low priority:
- The 0.81 m ceiling offset (section 1) is one constant across every ground-storey room: the Xanadu kit draws its slab or
  roof lower than the plan's storey height. It is the kit's, not the fort's: other Xanadu-kit pages may show it (Opal Ford's
  rooms under the Qiblai kit's roofs read a like constant, 0.67 m). Fix it in the kit's storey height or the plan's, then
  rerun every page that takes the kit.
- The keep's four pieces over no floor (section 2): check the keep's upper floors under the audience room's lamp and the
  bedroom's locker and candelabra.