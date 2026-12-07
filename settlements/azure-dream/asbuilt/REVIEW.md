# Grēṭ-Āil (the Order of the Azure Dream), as built: review (2026-12-07, rerun after the fixes)

**Rerun on `claude/monastery-asbuilt-fixes-8f96c0` (tools/asbuilt/FIX-PLANS.md plan 1), after the fixes below.** The first
run's text follows, each section marked **fixed** or **still open**. The rerun: 598 rooms; 620 findings.

| finding | first run | rerun |
|---|---|---|
| door into a wall | 80 | 0 |
| piece over a void | 10 | 0 |
| floor (terrain through a store) | 1 | 0 |
| taller (the gate hall's record) | 1 | 0 |
| shell inside | 45 | 37 |
| door onto unclaimed | 0 | 20 (new: section 6) |
| reach cut off | (no check) | 388 (the tool's: section 6) |

The fixes: the Qiblai kit's block cut at every planned door (`qnIxCut`, kits/qiblai/src/89q5s-qb-shells.js; targets/isle/90ai and,
for the great monastery's rooms, 90aj with the rooms' own doors); the ground dug out of each shell over its floor
(`qnIxExcavate`); each storey of a battered type planned on its own block's top where the lean is over 0.25 m a side (the top
storey's rooms ran past the range's west end; a plan whose stairs do not fit that way is planned on the base, as before); the
gate hall's record the tower's height (`_adGreat`, 90aj); caps by area in the furnishing (89q5f).


`tools/asbuilt` (adapter `azure-dream`) on `settlements/azure-dream/dist/azure-dream.html` (origin/main 9280ab8dd): every
interiors lot `AD_IX.lots` lists (the Qiblai kit's types planned on each building's shell, built with `AD_IX.buildType` /
`place`, and the great monastery's five ranges with `_adGreat.buildAll`). `FINDINGS.md` lists every finding;
`<building>/NN-y<level>.png` are the sheets. Nothing in the build was changed.

The run: page ready in 22 s, no page errors; 79 buildings, 590 rooms, 4,452 pieces (7.5 a room); 1.47 M triangles indexed;
302 findings: 80 doors, 10 pieces, 2 heights, and the rest the tool's reading or minor (sections 4 and 5).

## 1. One way out of every building is a door drawn on its solid block (80 "into a wall"): fixed

The Red Monastery's fault (`settlements/flashing-eye/asbuilt/REVIEW.md`, section 1), in the same kit: each building's mass is
one of the kit's boxes scaled to its footprint, and the interior is planned inside it. At one way out of **every one** of the 79
buildings, a ray through the doorway at 1 m meets the block's own face 0.41 to 0.51 m beyond the interior's wall (75 of 80 at
about 0.5 m), where the kit stood only a door panel.

- the **second** way out (`>out#1`, 67; `>out#2`, 2): the great monastery's five ranges' shrines, the hostels, the lay houses,
  the cells, the dairies, the boatwrights, the ferry house, the prior houses and the rest
- the **first** way out (11): the fishermonks' house, the hall of fasting, the granary, the lower gate, the blue gate, the
  novices' college, the cup house, the waking range, the relay lamp, the assembly (`ix_assembly`) and the gate hall
  (`ix_gatehall`, both its ways out)

The fix is the Red Monastery's: where the kit hollows a block round an interior, cut it at every door the type plans, not only
at the kit's own. One fix in the Qiblai kit's block cutter mends both monasteries (and the Beacon, if a building there is ever
given a second door).

## 2. Pieces over no floor in the great monastery's top storey (10 "over a void"): fixed

Seven in range 0's dormitory 4 (a candle, a chest, a jug and the rest at x -25.2, against the range's west end), one each in
ranges 1 and 2 and the fishermonks' house: nothing drawn within 0.7 m under them. The top storey's floor (y 101.66) stops short
of the range's end wall where the record's room runs on to it. Either the floor slab or the room's outline is short by about
0.8 m.

## 3. Two heights: both fixed

- `cells:east:11`, store 3: the terrain rises 0.63 m through the record's floor (y 103.66; the drawn floor 104.29). The cone's
  fault at the Red Monastery's lip houses, once.
- The gate hall's record is 4.4 m tall under a 11.7 m drawn hall: 7.33 m above it that no room claims (a void meant to be the
  hall's height, probably; give the record the hall's height).

## 4. Minor: storeys taller than the house (39 "shorter")

The top storey's record runs 0.5 to 0.7 m above the drawn roof (range 0: ceiling 103.59, the record's top 104.26), as at the Red
Monastery. Harmless under 3 m; tall pieces may poke into the roof.

## 5. The tool's reading, not faults

- **45 "shell inside"**: the kit's mass block's own faces round the rooms, and its stair (as at the Beacon and the Red Monastery).
- **126 unclaimed**: the spaces between a block's face and the interior's walls (2 to 6 m² strips along the ranges, under the
  range's roof), the net loft's and relay lamp's unrecorded top storeys, the prismarch house's roof space. None is a missing
  room.

## 6. New in the rerun

- **20 "onto unclaimed"**: ways out that now open (they met the block before) onto space no room record claims: the cells'
  halls onto the cloister under the eaves (15), the workshops, the granary, the assembly hall. Real spaces with no record.
- **388 "cut off"**: the tool's reach check (new since the first run) has no stair links for the Qiblai types, so every
  storey above an entrance reads as cut off. Plan 3's.
