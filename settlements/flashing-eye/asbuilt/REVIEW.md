# The Red Monastery (the Order of the Flashing Eye), as built: review (2026-12-07)

`tools/asbuilt` (adapter `flashing-eye`) on `settlements/flashing-eye/dist/flashing-eye.html` (origin/main 9280ab8dd): every
building `FE_ROOMS` lists, built with `FE_IX.buildAll()` (targets/cone/90fk-fe-interiors.js: the Qiblai kit's types planned on
each building's shell, `FE_IX.T`; seven at load, the rest near the camera). `FINDINGS.md` lists every finding;
`<building>/NN-y<level>.png` are the sheets. Nothing in the build was changed.

The run: page ready in 17 s; 48 buildings, 185 rooms, 1,643 pieces; 637,000 triangles indexed; 362 findings: 42 doors, 6
floors, 1 unfurnished room, and the rest the tool's reading or minor (sections 5 and 6).

## 1. A way out of almost every building is a door drawn on a solid block (38 "into a wall" + 4 "not opened"): real

Each building's mass is one of the kit's boxes scaled to its footprint (the shrine's 5 x 3.2 x 5 m, the gate's 10 x 3.8 x
9 m, in the `chunk:` groups), and the interior is planned inside it. Where the planner's way out meets an opening the kit cut,
the door works (the first way out of most buildings). At one way out of nearly every building it does not: a ray through the
doorway at 1 m meets the block's own face 0.42 to 0.49 m beyond the interior's wall, and the kit has stood a door panel
(1.27 x 2.27 m at the shrines, 2.35 x 3.37 m at the gate) at that face. Checked on the page with a ray at Shrine 6 and the Gate
of the Open Eye. From inside, the block's faces are culled and the doorway looks open; from outside it is a door painted on a
solid wall.

- the **only** way out: the six shrines of the Way of Shrines, the four corner towers (tw.nw, ne, sw, se), g.rift, g.mule,
  g.breath, the ember hall, the ember shaft, the post's dormitory
- a **second** way out (`>out#1`, `>out#2`): the granary, infirmary, kitchen, refectory, bath, woodstore, chapter, school,
  shelter, the four novices' houses, tw.labrang, the hut, and the monastery's gate, its five ranges (sw, se, w, e, n) and its hall
- **not cut at all** (the lip houses): the second way out of the Mirror, Book and Guest Houses and the Labrang meets the
  interior's own wall, 0.06 m from the door line

Whether a walker passes is core/walk's (the doorway's blocks), which this tool does not read; the picture is wrong either way.
The fix belongs where the kit hollows a block round an interior (as Xanadu's 69e6 does with the interiors on): cut the block
at every door the type plans, not only at the kit's own.

## 2. The cone comes up through the lip houses' lowest floors (6 "floor"): real

In the four lip houses the storey at y -4.14 stands on the cone's terrain, not on a floor: the drawn floor is 0.5 to 1.13 m over
the record (the Book House's second and third libraries, the Guest House's two dormitories, the Mirror House's signals room,
the Labrang's dormitory; `lip.books/01-ym4_14.png`). A walker on the record's floor is inside the hill; furniture at the
record's height is buried. Raise those rooms onto the rock or carve the cone under the houses.

## 3. The bath holds no piece (1 "unfurnished")

The bath house's bath (83.8 m²) is furnished by its record but the furnisher placed nothing: a bath programme with no piece
that fits, probably. The bath house has 5 pieces in 2 rooms.

## 4. Furnishing is thin

1,643 pieces in 185 rooms is 8.9 a room. The gate towers hold 17 pieces in 3 rooms, the shrines 3 or 4 each, g.rift 3. The
Longsong plan (`settlements/longsong/FURNISH-PLAN.md`) applies through the Qiblai kit's programmes.

## 5. Minor: storeys taller than the house (71 "shorter")

In most buildings the top storey's record runs 0.5 to 0.8 m above the drawn roof (the lip houses: ceiling 7.45, the record's top
8.26). Harmless under 3 m; tall pieces may poke into the roof.

## 6. The tool's reading, not faults

- **124 "shell inside"**: mostly the kit's mass block itself (section 1), whose faces sit round the rooms (25 m² at the shrine,
  94 m² at the gate), and the Qiblai kit's stair (118.48 m², 1.47 m over the floor of the room it rises from, as on the
  Beacon).
- **118 unclaimed**: the lip's covered walk between the houses and the parapet, the spaces between a block's face and the
  interior's walls, the ember shaft above its rooms. None is a missing room.
