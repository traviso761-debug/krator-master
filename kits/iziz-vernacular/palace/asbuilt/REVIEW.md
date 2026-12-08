# The Iziz Vernacular's governor's palace (`vern_governor_palace`), as built: review (2026-12-08, after the fixes)

`tools/asbuilt` (adapter `vassal-palace`, the tool as on `claude/asbuilt-checks-2`) on `settlements/iziz/dist/iziz-vernacular.html`,
rebuilt on `claude/iziz-palaces-asbuilt-83a1b1` (from origin/main 8d0f8b7eb): the palace and its lodge as the page plans and
furnishes them (69e's hollow job, `IX.sets.instantiate`, 95i's `IX.furnishRoom`), on the shared vassal palace blueprint
(`settlements/iziz/VASSAL-KITS.md` section 3). `FINDINGS.md` lists every finding; `<unit>/NN-y<level>.svg` are the sheets.

The run: 15 rooms, every one furnished; 16,046 triangles; 15 findings (29 before the fixes): no door, reach or ceiling finding.

## What was fixed (2026-12-08)

- **The kitchen's and the study's doors were not cut**: both stood inside the front pavilion's back wall. The pavilion's hollow
  bodies overlapped the main block by 3.6 m, so its back wall ran through the T-plan's rooms. With the rooms on (`74b`), the
  pavilion's two planned storeys are drawn from the block's face out, and the faces between the block and the pavilion are
  open between the pavilion's side walls. Solid (no rooms), the house is drawn as it was.
- **The ground storey's ceilings were 0.65 m low** (6.2 against 6.85): the cornice between the storeys was a solid slab across
  the block. With the rooms on it is a ring on the wall (the block's open where the pavilion meets it, the pavilion's a U), so
  the ground rooms' ceiling is the plan's upper floor.

## Left for the owner

Nothing in the doors, reach or storeys.

## Smaller (unchanged)

- **8 "shell inside"**: the plan's own partitions (`vPlaster`, 38 to 129 m² of faces at y 9.2) and the hall's stair (`vWood`,
  178 m² at 3.5), drawn by 69e's `vnIxStructure`, which the tool reads as outer architecture. The battered walls' and the
  pavilion's stone, inside the rooms before, are gone.
- **7 unclaimed pockets**: the strips between the rooms and the battered outer wall on the ground storey, the roof space under
  the copper hip roof (by design), a closet in the lodge.
