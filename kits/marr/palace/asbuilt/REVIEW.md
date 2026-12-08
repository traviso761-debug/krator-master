# Marr's governor's palace (`mar_governor_palace`), as built: review (2026-12-07)

`tools/asbuilt` (adapter `vassal-palace`) on `kits/marr/dist/marr-kit.html` (origin/main dfee8f43c): Marr's palace as the page
plans and furnishes it (`IX.sets.instantiate`, 95i's `IX.furnishRoom`), on the shared vassal palace blueprint
(`settlements/iziz/VASSAL-KITS.md` section 3), the same plan as Talia's (`kits/talia/palace/asbuilt/REVIEW.md`).
`FINDINGS.md` lists every finding; `<unit>/NN-y<level>.svg` are the sheets. Nothing in the build was changed.

The run: 49 rooms on two storeys (y 1.2 and 6.7); 141,810 triangles; 103 findings. The kit's door leaves are left out and the
plan's stairs climbed (earlier runs did neither).

## 1. The storeys are drawn off the plan: real

- **The upper floor is drawn 1.19 m high**: every one of the 20 upper rooms has its drawn floor at 7.89 against the record's
  6.7. A walker on the plan's floor is over a metre under the boards; the furniture stands on the record.
- **The ground rooms' ceilings are drawn 2.08 m low**: 18 rooms have a timber ceiling (`vWood`) at 4.37 against the record's
  6.45. The hall holds 1,938 m² of that timber inside its record ("shell inside").

Between the ground ceiling at 4.37 and the upper floor at 7.89 is a 3.5 m layer that no room claims. Marr's drawing has a
low ground storey and a timber deck where the blueprint has one tall storey; one of the two needs to move.

## 2. The upper pavilions cannot be reached: real

As at Talia's: the upper corner pavilions on the chancellery and city sides (`pavCh1`, `pavCo1`) have one door each, from the
reception rooms (`recP`, `envP`), and it runs into the cantera (`maCantera`) 0.2 m beyond the pavilion's wall and 0.32 m
beyond the reception room's (R1, R2). Unlike Talia's, the other two upper pavilions are reached.

## 3. The ground pavilions: a second wall behind the door

The ground doors from the chancellery and city wings into their pavilions (`chanP > pavCh0`, `cityP > pavCo0`) run into cantera
0.32 m beyond (0.2 m from the pavilion side): the pavilion's own wall standing outside the palace's, the doorway cut in one.
Not checked by ray in this run.

## 4. Ways out onto enclosed space

The kitchen's, the service room's and the A shrine's ways out (`kitch0 > out`, `serv > out#2`, `shrA > out#1`) come out
under the dome tiles or the cantera 4 to 4.4 m up, and the stair top's (`pstTop > out#1`) under plaster 2.8 m up: enclosed
space no room claims, where the plan expects a yard or a gallery.

## 5. Smaller

- **The stair top** (`pstTop`, an "antechamber" of 1.04 m²) holds no piece, as at Talia's.
- **39 unclaimed pockets, 728 m²**: 15 on the ground storey (closets between the pavilions and the main block), 15 in the layer
  of section 1, 9 in the roofs and the towers' tops.
- **10 more "shell inside"** (4 to 35 m²): the pavilions' second walls and the partitions round the stair and the service room.
