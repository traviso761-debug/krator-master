# The Iziz Vernacular's governor's palace (`vern_governor_palace`), as built: review (2026-12-07)

`tools/asbuilt` (adapter `vassal-palace`) on `settlements/iziz/dist/iziz-vernacular.html` (origin/main dfee8f43c): the palace
and its lodge as the page plans and furnishes them (69e's hollow job, `IX.sets.instantiate`, 95i's `IX.furnishRoom`), on the
shared vassal palace blueprint (`settlements/iziz/VASSAL-KITS.md` section 3). `FINDINGS.md` lists every finding;
`<unit>/NN-y<level>.svg` are the sheets. Nothing in the build was changed.

The run: 15 rooms (7 on the ground storey at y 1.63, 7 on the upper at y 7.1, the lodge's antechamber), every one furnished;
15,782 triangles; 29 findings. Two earlier runs were the tool's errors and are superseded: the first read the kit's door leaves
(`vDoorLeaf.*`, unnamed instanced items) as walls, the second did not climb the plan's stairs and counted the whole upper
storey cut off.

## 1. Two inner doors are not cut: real

- **The kitchen's only door**, to the signals room (`iz_vassal_kitchen > iz_vassal_signals`), is not cut in the stone wall
  (`vStone`), and from the signals side it runs into stone 0.17 m beyond the wall line. The reach check reaches the kitchen
  only by the plan's stair (a stair link, not a door), so on the ground storey a walker cannot get from the signals room
  into the kitchen.
- **The study's only door**, to the second bedroom (`study > bedroom2`), is not cut either: the study, on the upper storey,
  **cannot be reached** (R1 on the y 7.1 sheet).

## 2. The ground storey's ceilings are drawn 0.65 m low

All six ground rooms' drawn ceiling is at 6.2 against the record's 6.85; the upper floor's slab sits in the top 0.65 m of the
record. Harmless to a walker, but the furnisher reads the record's height for tall pieces.

## 3. Smaller

- **11 "shell inside"**: the stone and timber of the outer mass inside the rooms (89 to 448 m² of faces at y 4.4 to 9.3): the
  battered walls' inner faces and the upper floor's beams standing inside the records. Read with the sheets before acting.
- **323 m² unclaimed** in 7 pockets: three strips of 34 to 46 m² round the ground storey (118 m², between the rooms and the
  battered outer wall), 196 m² in the roof space over the upper storey (y 11.6 and 16.1, under the copper hip roof), and a
  9 m² closet in the lodge. The roof space is by design; the ground strips are wall thickness the plan does not allow for.
