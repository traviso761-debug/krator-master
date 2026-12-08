# The Highlands kit, as built: review (2026-12-08)

`tools/asbuilt` (adapter `highlands`: the Xanadu base with `classify: 'generic'`, query `?interiors=1`) on
`kits/highlands/dist/highlands.html` (origin/main e28e98461): every building of the kit (Republic `hl_rep_*` and Rus
`hl_rus_*`, each with its `_reclaimed` twin) and the rooms core/furnish's `interior()` furnishes (kept through
`sets.furnish`). The interiors are off by default; without `?interiors=1` the adapter reads no rooms (asbuilt.py now stops
with a message). `FINDINGS.md` lists every finding; the sheets (390) are not committed. Nothing in the build was changed.

The run: page ready in 24 s, no page errors (the `tex/` and `dist/highlands.tex.*.js` bundles pulled from LFS first); 146
units, 829 rooms, every one furnished (6,196 pieces); the index read 290 meshes (2.88 M triangles) as architecture;
3,295 findings; 133 s.

## 0. Read first: the street doors are not cut in the drawn outer wall (252 "into a wall"), so nearly nothing is reached

Reach: 19 of 829 rooms from 10 entrances; 810 cut off in 256 groups. 233 of the 252 "into a wall" doors are ways out,
meeting mesh 0.15 to 0.82 m beyond their wall line (median 0.35 m): the poor izba's cottage (0.3), the houses, the inns,
the fortress, the barracks, the Hall of the Republic (28). Two of them meet glass (`kglass:clear`): a glazed door leaf or
a window pane standing in the doorway.

**This is the build's fault** (checked by the as-built checks session on `claude/asbuilt-checks-2` 80d7744ac, whose probe
takes the kit's door leaves, `vDoor*`, as leaves by mesh: reach stays 19 of 829). Each street door meets the house's own
wall face, uncut, about 0.3 m outside the record's door line: the izba's log face (`hLogB`, x -353.3) and the tenement's
14 m plaster facade (`vPlaster`) among them: the izba's is one uncut quad along the whole 6.8 m wall at full height. The
two glass hits are the build's too: a 1.9 by 2.1 m pane (`kglass:clear`) standing in the middle house A's doorway. The kit draws the building's outer wall a step outside the plan's, and cuts
no opening in it where the plan's door is: the plan's doors open into the gap between the plan's wall and the drawn one.
Fix in the Highlands sets: cut the street doors through the drawn face (or put the plan's outer wall on the drawn face).
Dalab's same pattern was mostly the tool (closed leaves the probe missed); not the Highlands'.

## 1. Doors not cut (66 "not opened")

The Hall of the Republic (10), the gasholder (9), the three-unit poor terrace (`hl_rep_house_poor_c`: every cottage's
street door 0.12 m off its line), the container stack and shops, the radome tower, the kontor, the large smithy, the
fortress, the shipbreaker's: no opening on the record's door line.

## 2. Floors and pieces (939 "over a void", 185 "floor", 12 "no floor")

- Upper storeys recorded over a floor the kit does not draw: the rich house B's bedroom 3 and study at 5.55 over a drawn
  floor at 2.2 (-3.35 m: the chambers are a double-height room, or a mezzanine is missing), and so on through the Hall of
  the Republic (144 pieces), the fortress (67), the inns (44 and 39), the bourse, the scavengers' guild, the distillery.
  Most of the 939 floating pieces are on such storeys.
- Ground floors drawn over the records (+0.7 m in the rich house C's hall, and its kin): the pieces sunk in the slab.
- 12 rooms with no floor at all within 6 m: the poor house B's lean-to workshop (and its reclaimed twin), the lantern
  stall's shop, the large smithy, four rooms of the fortress.

## 3. Ceilings (131 "taller", 41 "shorter", 295 "shell inside")

- "Taller" (+3.3 to +3.6 m in the rich house B): the same double-height rooms as section 2.
- "Shorter": the rich house C's top-storey bedrooms 0.8 m under their records (10.2 against 11), the theater, the
  tenements, the taverns, the foundry: the roof's pitch cutting the room. A tall piece goes through it.
- 295 rooms with the shell inside them (70 to 75 m² in the tenement's bedrooms and kitchen): sloped roofs and gables in
  the rooms' volume.

## 4. The rest

- The Hall of the Republic's chamber overlaps both its galleries (97 m² each) and its vestibule overlaps the west landing:
  the galleries are recorded inside the chamber's footprint at its height.
- The fortress's bridge has nothing over it (open, if meant).
- 3 ways out onto enclosed space: the arsenal's front antechamber and barracks (2.7 m up), the hull naust's workshop.
- 556 "enclosed": volume no room claims, most in the fortress, the Hall, the temple and the forgehouse.
