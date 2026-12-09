# The Iziz palace (the House's palace on the mesa), as built: review (2026-12-07)

`tools/asbuilt` (adapter `iziz-palace`) on `settlements/iziz/dist/iziz-palace.html` (origin/main 9280ab8dd): every space of the
layout (`IZPAL_SITE.L.buildings[].storeys[].spaces`, targets/palace/78q), a room under a void read as its ceiling pieces (78r
`s.ceil`, each at its own height), the pieces from core/tags. `FINDINGS.md` lists every finding; `<building>/NN-y<level>.png`
are the sheets. Nothing in the build was changed.

The run: page ready in 10 s, no page errors; 12 buildings, 394 room records, 5,684 pieces (14.4 a room: the best furnished
of the pages reviewed this round); 279,000 triangles indexed; 723 findings, of which about 30 are faults (sections 1 to 4).

## 1. The D3 storey's two corridors stand 0.5 m off their doors (8 "into a wall" + 7 "not opened"): real

On the palace's D3 storey (y 63.33) the corridors `c14` (x -25, z -3.5 to -44.5) and `c15` are drawn about half a metre from
where the plan puts them. From each room, the doorway goes through the room's wall and meets the corridor's own wall 0.52 m
beyond; from the corridor, its wall stands 0.56 m from the door line, uncut. Rooms D3.3, 9, 10 (both cells) and 11 open onto
`c14`; D3.6, 7 and 8 onto `c15`. Every room on that side of the storey is reached only through these doors. Cut the corridor's
wall at the plan's doors, or draw its liner on the plan's line.

## 2. Single faults

- **The Aula Regia's door from the Imperial Guard** (H storey, y 68: `H.13` to `H.8`, x 11, z -24): not cut, the wall 0.31 m
  off the door line, and from the Aula's side 0.18 m beyond (`palace/06-y68.png`, D1 and D6).
- **A mesa door** (`mesa.U1.1` to the corridor `U1.c25`): not cut, 0.14 m off the line.
- **The service buildings' street doors** (the praetorium, the embassies, the kitchens, the stables): each runs into a wall
  0.57 to 0.84 m beyond its own; the kitchens and the stables have one room each, so it is their only door.
- **G1.25 on the ground storey** (y 40): four of its ceiling pieces rise to 67.6 by the plan, but something is drawn across it at
  y 54 (a storey's floor over the hall the void does not reach, or a gallery). Check that the void above G1.25 is open where the
  plan says.

## 3. Three rooms with no piece

The vestibule (16 m²), the H storey's small council room (`H.6#0`, 5.5 m²) and the treasury on T3 (8.5 m²): furnished by the
record, nothing placed. Small rooms, probably too small for their programme's pieces. Five pieces stand just outside their
room's outline (two beds and their hangings in D1.10 and D2.10, at x -13.5).

## 4. Minor

Six ceilings 0.8 to 2.6 m under the record's top (H.6, H.c9, two on A, two on the tower): drawn ceilings under coffering or a
lower roof.

## 5. The tool's reading, not faults

- **13 doors "onto no room", 1 "wrong room"** (H and A storeys): the Hangar Hall is its own block south of the Aula, with a
  2.5 m strip between their walls that no room claims (`palace/06-y68.png`). The doorways through the strip are cut, but the
  tool looks 0.6 m beyond the door and lands in the strip. The A storey is the same.
- **303 "shell inside"**: the kit's baked liners and columns inside the halls.
- **358 unclaimed**: wall voids and the mesa's rock spaces (207 on the mesa), and the strips between blocks.
- **7 ways out "onto unclaimed"**: street doors under an arcade.
