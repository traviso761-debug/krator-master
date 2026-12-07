# Torus (Voth's vassal city), as built: review (2026-12-07)

`tools/asbuilt` (adapter `torus`) on `settlements/torus/dist/torus.html?interiors=1` (origin/main 9280ab8dd): the interiors sets
on the vernacular buildings, and the stage-4 landmarks as units with no rooms (`TORUS_CUTAWAY_UNITS`). The arcology's cutaway
unit was left out (`--skip-units arcology`): alone it ran past the harness's 25-minute stall watchdog (Drum's took 18 minutes),
and with no rooms it would say only how much volume it encloses. `FINDINGS.md` lists every finding; `<building>/NN-y<level>.png`
are the sheets. Nothing in the build was changed.

The run: page ready in 84 s, no page errors; 423 buildings with rooms, 800 rooms, 4,810 pieces (6.0 a room); 7.9 M triangles
indexed; 2,846 findings.

Torus is built from Drum's kit (the merged post-apocalyptic and south-west vernacular, `drum_pa_and_swa_merged`'s twin), and it
has Drum's faults at the same rate a building: read `settlements/drum/asbuilt/REVIEW.md` for the cause, checked there by ray.

## 1. One way out of most buildings is not cut (363 "not opened" + 241 "into a wall"): real

| type | buildings | not opened | into a wall |
|---|---|---|---|
| dw-stilt | 46 | 46 (the only door) | |
| dw-bus | 27 | 54 | |
| dw-box | 29 | 29 | 29 |
| dw-silo | 38 | | 38 (the only door) |
| dw-bottle | 34 | | 34 |
| dw-tire | 23 | | 23 (the only door) |
| farmhouse | 38 | 76 | 76 |
| mess | 12 | 24 | |
| gen-fuel, gen-wind | 41 | 41 (the only door) | |
| lg-stack, warehouse, cages | 20 | 55 | |
| dw-tank, shaman, lg-twinsilo, granary | 55 | 38 | 41 |

## 2. Upper storeys and floors

As at Drum: the twin silos' upper rooms stand 1.1 m over their drawn floor (68 pieces over nothing); the tank pods' floors
are missing under the record (116 pieces; possibly the pod's curved bottom culled from inside); the shamans' domes stand on the
terrain the run did not index (34 pieces: the tool's reading).

## 3. Smaller

- 10 cages' antechambers hold no piece.
- 121 "taller" and 78 "shorter": record heights 1 to 2 m off the drawn ceilings.
- 28 ways out "onto unclaimed": street doors under porches.
- 402 "shell inside": posts and roof frames.

## 4. The landmarks (no rooms)

The cider hall (38 unclaimed), the board hall (35), the emissary's house (33) and the ordinators' hall (21) have no room
records; the arcology was not run. They need interior plans before this tool can say more.
