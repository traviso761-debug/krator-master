# Talia's governor's palace (`tal_governor_palace`), as built: review (2026-12-07)

`tools/asbuilt` (adapter `vassal-palace`) on `kits/talia/dist/talia.html` (origin/main dfee8f43c): Talia's palace as the page
plans and furnishes it (`IX.sets.instantiate`, 95i's `IX.furnishRoom`), on the shared vassal palace blueprint
(`settlements/iziz/VASSAL-KITS.md` section 3). `FINDINGS.md` lists every finding; `<unit>/NN-y<level>.svg` are the sheets.
Nothing in the build was changed.

The run: 49 rooms on two storeys (y 1.2 and 6.7); 250,468 triangles; 65 findings. Earlier runs read the kit's door leaves
(`vDoorLeaf.*`, unnamed instanced items) as walls (80 false "not opened") and did not climb the plan's stairs; this one leaves
the leaves out and climbs the stairs. Marr's palace is the same blueprint and has the same pavilion faults
(`kits/marr/palace/asbuilt/REVIEW.md`).

## 1. The four upper pavilions cannot be reached: real

Each corner pavilion's upper room has one door, and none is open:
- **`pavCh1`** (chancellery side) and **`pavCo1`** (city side): the doors from the reception rooms (`recP`, `envP`) are not
  cut in the plaster wall (`vPlaster`), and from the pavilion side they run into plaster 0.42 m beyond the wall line.
- **`pavDi1`** and **`pavFa1`**: the doors from the dressing room and the spouse's apartment (`dress`, `spoA`) are not cut on
  either side.

So four of the palace's best rooms upstairs are shut in (R1 to R4 on the y 6.7 sheet).

## 2. The ground pavilions: a second wall behind the door

The ground doors from the chancellery and city wings into their pavilions (`chanP > pavCh0`, `cityP > pavCo0`) are cut, then
run into plaster 0.3 m beyond (0.46 m from the pavilion side). The pavilion appears to stand its own wall 0.3 to 0.46 m outside
the palace's, with the doorway cut in only one of them. Not checked by ray in this run; the sheet for y 1.2 shows the two wall
lines. The reach check still reaches the ground pavilions by their other doors.

## 3. Ways out that are not

- The service room's and the A shrine's ways out (`serv > out#2`, `shrA > out#1`) are not cut in the outer wall.
- The vestibule's third way out (`vest > out#3`) and, upstairs, the bath's and the stair top's (`bath > out#1`,
  `pstTop > out#1`) come out under marble or plaster 2.8 m up, in enclosed space no room claims: a loggia or a gallery the
  plan expects is not drawn open, or the room there is missing.

## 4. Heights and furnishing

- **The hall** is drawn double height (ceiling at 10.63) over a one-storey record (top 6.45): 4.2 m over it that no room
  claims. If the hall is meant to rise through both storeys, its record should say so.
- **The stair top** (`pstTop`, an "antechamber" of 1.04 m²) holds no piece: a landing given a room's kind. Marr's has the same.

## 5. Smaller

- **31 unclaimed pockets, 905 m²**: 13 on the ground storey (small closets of 4 to 10 m² between the pavilions and the main
  block, under the marble), 10 upstairs, 8 in the roofs and the towers' tops.
- **11 "shell inside"**, 4 to 30 m² each: the pavilions' second walls (section 2) and the stair's and the service room's
  partitions inside the records.
