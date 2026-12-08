# Drum (Voth's vassal city), as built: review (2026-12-07)

`tools/asbuilt` (adapter `drum`) on `settlements/drum/dist/drum.html?interiors=1` (origin/main 9280ab8dd): the interiors sets
Xanadu's interiors plan and furnish on the vernacular buildings (kept by `xanadu.init.js`), and the stage-4 landmarks as units
with no rooms (`DRUM_CUTAWAY_UNITS`: the arcology, the garrison and ordinator fortresses, the gladiatorial arena), read for
enclosed volume only. `FINDINGS.md` lists every finding; `<building>/NN-y<level>.png` are the sheets (277 MB in all: see the
note at the end). Nothing in the build was changed.

The run: page ready in 53 s, no page errors; 852 buildings with rooms, 1,522 rooms, 9,284 pieces (6.1 a room); 14.6 M
triangles indexed; 8,603 findings, of which 3,983 are the landmarks' unplanned volume (section 4).

## 1. One way out of most vernacular buildings is not cut (743 "not opened" + 450 "into a wall"): real

The vernacular buildings are drawn as one merged shell (`drum_pa_and_swa_merged`: the post-apocalyptic and south-west kits'
houses), and the interiors are planned inside it. At one door of almost every building, the shell has no opening: rays from
the door point in all four directions meet the shell within 0.35 m (checked on the page at one door of each of 22 building
types). Where core/door has stood a leaf (`door leaves plank+ring`), the leaf is behind the uncut wall.

| type | buildings | rooms | not opened | into a wall |
|---|---|---|---|---|
| dw-stilt (stilt cottages) | 90 | 90 | 90 (every one: the only door) | |
| dw-bus (bus homes) | 62 | 124 | 124 | |
| dw-box (box cottages) | 60 | 120 | 60 | 60 |
| dw-silo | 69 | 69 | | 69 (the only door) |
| dw-bottle | 60 | 120 | | 60 |
| dw-tire (tyre huts) | 55 | 55 | | 55 (the only door) |
| farmhouse | 47 | 282 | 94 | 94 |
| mess | 42 | 84 | 84 | |
| lg-stack | 11 | 77 | 66 | |
| gen-fuel, gen-wind sheds | 68 | 68 | 68 | |
| warehouse | 16 | 48 | 48 | |
| dw-tank, lg-twinsilo, shaman, granary, cages | | | 109 | 112 |

For the stilt cottages, the silos, the tyre huts and the sheds this is the building's only door: the interior cannot be
entered. The fix is in the merge: cut the shell at every door the interiors plan, as Xanadu's 69e6 does with the interiors on.

## 2. Upper storeys that do not meet their floor

- **The twin silos' upper rooms** (`lg-twinsilo.siloE-up`, `siloW-up`, 17 buildings): the record's floor at 4.09, the drawn
  floor at 2.98 (1.11 m lower), and 184 pieces standing on nothing within 0.7 m. The record or the silo's mezzanine is a metre
  out.
- **The tank pods** (`dw-tank.pod`, 62): the record's floor at 1.0; no floor drawn within 6 m under 33 of them, and 289 pieces
  over nothing. The pod may be a cylinder seen from inside (its bottom culled for a ray from above); check one pod in the page.
- **The shamans' domes** (46): the record at ground level, no floor drawn under it, 92 pieces over nothing. The dome stands on the
  terrain, which this run did not index as ground: probably the tool's reading, not a fault.

## 3. Smaller

- **357 "taller", 179 "shorter"**: record heights 1 to 2 m off the drawn ceilings (the warehouses 1.78 m under their roofs, the
  silos' drums 1 m over theirs).
- **12 cages' antechambers** (6.16 m²): furnished by the record, no piece placed.
- **220 ways out "onto unclaimed"**: the mess halls' and shops' street doors under their porches.
- **703 "shell inside"**: the vernacular shells' posts and roof frames inside the rooms.

## 4. The landmarks (no rooms)

The arcology (150 planes, 3,791 unclaimed findings), the garrison fortress (73), the ordinator fortress (39) and the
gladiatorial arena (80) have no room records: the stage-4 hand plans keep none. Their findings say only how much enclosed volume
each holds; the sheets show where. They need interior plans before this tool can say more.

Note: the arcology unit took 1,100 s on its own. Torus's took longer and was cut off by the harness's 25-minute stall watchdog,
so Torus ran without it (`--skip-units arcology`).
