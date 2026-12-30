# The second draft: The road, the gorge, the courts, the tower from without, the mountains (`gorge`, `court`, `shell`)

*Written by the maker of this part for whoever goes on with it. The bold numbers are the first critic's findings (`FIRST-REPORT.md`), the letters A to C their rank there, two-figure numbers in the text the standard views (`../views.json`), D1 to D13 what the drawings showed him.
Not for a critic's eyes before he has written his own report.*

For whoever goes on with it, with a real graphics card and none of our memory. State of 29 December 2026, 14:00 UTC; the last change to a file of the outside is of 13:49 (commit 7ab9d3bbc).

**How to read this.** Numbers of brightness are 0 to 255, the mean of a named patch of a picture. "Before" is the critic's set of the first draft. All pictures were drawn by the processor
(llvmpipe) at 800 x 450; nobody has seen the outside on a card yet. "Whole picture" means the standard view with all its zones loaded; "one-room look" a small picture of the real geometry and
lamps of one zone; "shell alone" the house from outside without courts and gorge. Views are the rows of `views.json`.
The numbers of the findings are the critic's (60 of them; the ones of the outside stand here in their own words). The packages of this draft: A temple, kora, Mouth, crown and shared stuffs; B this one; C library,
counting house, garden, school and course; D wardrobe, sleepers, veil, white room; E undercroft, quarters, the deep.

```bash
python godot/black_ninth/tools/shoot.py views <folder> 01,02,03,04,05,06,07,07b,08,09,10,11,12,13,13b,14,15,16,17,18,19,40,53,54,76c
```

```bash
python godot/black_ninth/tools/check.py <folder> quick --zones=gorge,court,shell,temple,kora,dojo,quarters --in=gorge,court,shell
```

**Look first at** 14, 15, 16 and 01 (the mountains and the haze are new since the last whole pictures), 17 and 18 (the larches), 54 and 76c (snow on the roofs), 05 (snow on the stair), 11 to 13b.

**Leave as they are:** the lower court at dusk (10) and the porch's look back (21) as compositions: the dark ninth lantern on the axis, the empty wet paving, the planet beside the axis.

## The findings

| Finding | What was done, and where | What was seen |
|---|---|---|
| **7** (A) the black house is sand by day and denim by night | One air for the whole outside, reckoned by hand in `shaders/bn_air.gdshaderinc` for the land, the rim and the white range; `bn_land.gd` `air()` sets it for the hour, called from `black_ninth.gd` `_after_sky`. At the tower from 100 m it takes 5.5 % (wanted: at most 10), from the crown at 300 m 16 to 21 % (at most 35). The planet's light loses 60 % of its blue (`_paler`). The lanterns are thrown back from under the eaves by `_under_eaves` (`bn_z_shell.gd`) | Whole pictures. 15 (13.4 h): tower 101 before, 58 now; the black house 54 before, 41 now; sky 132. 01 (17.7 h): the black house 21 under a sky of 97. 18 (18.3 h): 6.6 % black, before 10.3 |
| **8** (A) there is no hollow under the house | Feet of the cliffs paler than their tops; a low mist by dusk and dawn, gone by noon (`air()`, `still`); a ring of mountains with their own strata (`tools/make_rim.py` makes `tex/rim.bin.gz`; `tools/rim_sheet.py` draws it unrolled); upright joints in the rock (`bn_crag.gd` `_grid`); fans of scree at 35 degrees (`bn_hill.gd` `FALLS`); a road 4 m wide with cairns and a lamp at the last bend; on the floor a dry river with blown snow, a frozen pan with the ice cutters' camp, a stone fold for goats, the goats' ways (`shaders/bn_land.gdshader`, `bn_land.gd` `marks`, `bn_hill.gd` `_ice`, `_fold`, `_black_tent`) | Whole picture 01 (17.7 h): right cliff 73 above and 84 at its foot (before 68 and 43), mist 72, sky 97; 05: 62 and 66. That was before the floor had river, pan and fold. Those: fold, tent and pan in one-room looks by day; river, pan, road and camp in the mist from the crown at 6.6, 12.0 and 17.9 h (shell alone). Not seen: in 01 to 05, and from 53 and 54 with everything loaded |
| **9** (14) the black third of the muster | A second fire against the wall that holds the upper court (`bn_court_low.gd` `lamps`), and what it shows: walls, niches, hangings, the west front with its lit windows, the beasts and their people. The pool by the fire mirrors it | Whole picture 14 (21.0 h): 15.1 % black, before 21.4; 6.8 of the 15.1 are the night sky; mean 57, before 54 |
| **11** the giants have no heads | A neck, a collar of pale chiselled stone round every mask, iron with rust (`shaders/bn_visage.gdshader`, `bn_z_gorge.gd` `_visage`), eight bolts, the chin lit by the little tower in his own hands (`LAMP_R` 14.2 m, so that it reaches the face). The same iron on the faces over the courts' doors, on the gate and on the tower | Whole pictures 03, 04, 05 (17.8 to 17.95 h) |
| **12** the gate hides its emblem | Rim and eight spokes gilt, the ninth in iron, lower and clear of the frieze, one six-sided lamp under it (`bn_z_shell.gd` `_gate`) | Whole picture 07 (18.05 h); it also stands in the puddle before the gate |
| **15** the landing nobody sees | A real landing in the great stair (`bn_court_low.gd` `_rest`), its parapet broken by two posts that carry the two lamps; sticks of eleven lengths at different leans, three fallen, the oar above all, an open parasol, a novice's board. Two nodes of the walking net lie on it (`bn_sim_plan.gd` `st.a`, `st.b`) | Whole picture 10 (18.2 h) |
| **17** (12) columns before the cubicle doors | The common room's posts stand between two doors, half a bay on, against the wall (`bn_court_rooms.gd`) | One-room look with its light (18.2 h) |
| **18** (17, 18) the banner pole before the porch | It stands at (-9.75, -3.0) of the court's own axes, on the upper court (`bn_court_up.gd` `_mast`); the way to the porch is free | Whole pictures 17 and 18 |
| **24** the shell's side of the porch | Nothing of the shell stands in the vault. The honeycomb is the temple's | Whole picture 17; 20 and 21 were not drawn by me |
| **25** the ninth niche is a stain | A hollow of 1.0 m in the rock itself, in the shape of a standing man, with a hard edge (`bn_z_gorge.gd` `_ninth`, `bn_crag.gd` `inset`), the iron cramps out in the air, butter lights on the empty plinth. Its note (No. 553) says so now | Whole picture 06 (18.0 h): hollow 37, rock beside it 47, where the lamp falls on it 74 |
| **32**, **D6** nobody lives on this hill | `bn_hill.gd`: the kitchen's yard door and ash hatch in the outer wall, a landing with a stair of two flights on dry stone, 48 logs, a trough (`_kitchen`); under the chute a second hill, a fan of ash with slides in it and 190 shards, 26 m long; a goats' way round the hill, a house of ease over the drop (`_guard`), fuel against the south wall (`_fuel`), the stable's dung hole (`_stable`), cairns with rags along the road. In the gorge, at the first seat, handprints in lime and four butter lights. Twelve beds of rock come through the hill (`_ledges`), and grass in three ways of standing (`_grass`) | The stable's side in a one-room look by day; the ash hill and the south side only small, in 76c. No standard view stands before the kitchen's yard door: see "The next round" |
| **33** (01, 02, 11, 17, 40) pools of light without a lamp | 01 and 02: the giants' lamps end at their own rock. 11: it was the common room's four lanterns, mirrored through the wall in the undersides of the windows over the gallery; they give no gloss any more. 40, the pools under the bridge: no cure of mine. 17: the white patches on the right of the porch's honeycomb, not cured by me, but gone in the last whole picture | 01 and 02 (17.7 and 17.75 h) and 17 (18.2 h) whole: gone; in 17 one sees the inside of the temple in its door, red and gold. 11 and 40: not seen since |
| **38** the first word is burnt out | A boulder with the letters cut in the mesh, a stone of a third the tone, the lamp to one side (`bn_z_gorge.gd` `_word`) | Whole picture 02 (17.75 h) |
| **42** the twig-work has no twigs | `bn_orn.gd` `eave` has a band of bundled twigs seen end on (`shaders/bn_ends.gdshader`), dark maroon and matt, with a boss of the wheel and a white line under it. Its options are as they were | Whole pictures 10, 17, 18 |
| **46** (06, 07, 11, 15) puddles and snow like cut paper | One shader for all paving (`shaders/bn_yard.gdshader`): 20 cm of dark damp margin, and the water mirrors what stands over it. Snow lies in ovals the wind has made, with torn edges | Whole pictures: walls and tower in 10 and 17, eight cloths in 15, the fires in 14, the gate's red leaves in 06. 11 not seen since |
| **51** (08, 09, 12, 13) tiles one can count | The shared stuffs are `loose` (package A); every stuff of the courts is made from one of them and takes that with it | 08 and 09 whole (18.2 h); 12 and 13 as one-room looks |
| **54** treads of dough; choice **05**, snow or plaster | Decided: worn stone. A straight edge, a hollow worn in the middle (`bn_z_gorge.gd` `_tread`). Snow lies on one tread in five, a torn patch along the foot of the next, and two larger ones on each landing (`_blown`) | Whole picture 05 (17.95 h): tread 34 to landing 22, 1.53 to 1 (before 77 to 22). It still had hard white wedges of snow; what replaced them was seen in a one-room look |
| **55** a stable for no animal | A manger, a gutter with its fall, hay racks, the arm of a lantern; the straw at half its brightness (`bn_court_rooms.gd` `_mules`, `_gutter`, `_hayrack`) | One-room look with its light |
| **60** (09) a mask wider than its pigeonhole | Pigeonholes of 45 cm, the masks in them narrower (`bn_court_gate.gd` `_holes`) | Whole picture 09 |
| **D10** painted light | `Roof.slit(.., shut)`: the false windows are closed lattice at a third of the light | Whole pictures 17, 18 |
| **D11** air under both courts | `bn_hill.gd` `_underfoot`: ground to 30 cm under the paving, battered walls founded in the rock | By the triangles, not by a picture |
| **D2** (the shell's side) | The parapet of the ninth roof is open on the south for \|x\| < 1.42 | By the triangles; from the crown nothing stands there |

## New since the last whole pictures

**The mountains (14, 15, 16, 01, everything seen from the roof).** My own find, and it was worse than in the first draft: brick by day, a flat sheet of slate by night, the far white range black.
The cause was the engine's depth fog: 0.000248 a metre is nothing in a court and takes two thirds of the light over four and a half kilometres, and its colour up here is nearly black (`sanctum.gd` keeps, in `_air0`, the
colour of the first place one stands in, so it also differed from start to start). The cure:
- `shaders/bn_rim.gdshader` and the new `shaders/bn_white.gdshader` (the range beyond, ten to fourteen kilometres off) are `unshaded, fog_disabled` and reckon their light themselves; `bn_land.gd` `far_light()` gives them the
  sky, the sun and the planet; by night all of it times 0.31, because the eye is open for a yard with lanterns.
- `_after_sky`: `env.fog_density *= 0.0 if zones.has("shell") else 0.62`. In the courts that is at most 3.9 % (the tower from the lower court, 160 m), from the road's last bend 7.9 % on the house.
  Where the shell is not loaded nothing has changed.
- `Land.veil()`: the lamps' own (volumetric) fog is ninety metres deep and still lies over the hollow's floor, but not over a shader without fog. So a hard line ran round the hollow where its floor ends and the
  mountains begin, plainest from the roof at dusk. As much of that fog as there is where one stands is now laid over the mountains by a uniform, `veil`. Seen from the roof at 17.9 h: a soft edge. It costs the
  mountains 5 to 7 % by night from the court.
- Seen, mountains and land without the house, before the veil: 13.4 h rock (105, 120, 140), snow to 175, the white range (146, 162, 182) under a sky of (144, 169, 192); 17.7 h rock (88, 99, 116); 21.0 h rock (31, 35, 40),
  snow ledges about 65; 18.2 and 6.6 h good as well. The session that led the work has looked at the same five and taken them. With the house in front of them they were seen at 6.6, 12.0, 17.9 and 23.6 h, without the courts. In the whole pictures 14, 15, 16, 01 they are not seen yet.
- If the night is too bright or too dark on a card: the 0.31 in `far_light`. If the day is: the 1.33 there (the whole sky against the sky over the rim).

**The two larches (17, 18)** were lit from within. Two stuffs now, in `bn_court_bits.gd` `materials()`: `lf.larch` (dye times 0.90) stands on the boughs, `lf.larch.d` (times 0.28) hangs under them and round the
stem; whorls 60 cm apart (`larch()`). Seen from 17 at 18.2 h: (93, 62, 13) at first, then (52, 34, 14), which was too dark; the last step, a third brighter in the scene, is reckoned and not seen.
Wanted there: about (62, 42, 14), with dark between the boughs.

**Old snow on the roofs** (`bn_roof.gd` `_old_snow`, option `snow` of `skirt` and `hip`): under the ridges, in tongues down the pans with the rolls coming up through it, and along the hips; more to the south
and east, since the sun goes round by the north. Nave, portal, gatehouse, the three ranges, the dojo's lean-to; not the nine roofs of the tower, which are seen from below. It was meant to break the black
box of 54 (5.4 % of the picture). Seen in the pictures of the shell alone: from the crown at 6.6 h (76c), at noon and at 17.9 h it reads as what it is, a band along each ridge that runs down between the rolls,
rose on the side of the sunrise and blue on the other; from the outer stair by night (54, 23.6 h) the great front's ridge is a pale line with a scalloped edge under the slope. What that leaves of the black box with
the courts' lamps burning is not known.

**The new flats and gables beside the great front** (package A's, `bn_z_shell.gd` `_temple`): read, and one drift of old snow laid against the foot of each gable, which has no sun all day (`Roof._old_snow` with a floor for its slope). Seen from the crown at 6.6 h: the gables with their gilt rays and nothing wrong about them. The drifts lie on their far side from there: no picture shows them.

**The light boxes in the gatehouse, the common room and the stable**: seven one-room looks with them (18.2 h): nothing too bright, nothing lost; brightest channel 28 in the mean at the shelves (13b) to 54 at the
tally (09). Out of doors no dark rectangle, neither before the gate's inner arch nor before the ranges' doors (10, 17, 18). The court takes 23 lamps into its bake (`bn_plan.gd`, `bounces`).

## Smaller things, asked for on the way

| Question | Answer |
|---|---|
| Two dark squares beside the lanterns on the rock (06, 07) | Not shadows, and there were three. `Crag.inset` turned the normals of its seam one by one toward the giants; on the end wall, which stands square to that, three cells were turned round and stayed black in any light. One way round for the whole sheet now, as in `_grid`. Seen gone |
| The gate's passage, which no standard view showed | New view `07b_gate_from_within`. Coming in: 46.3 % black before, 16.2 now; looking back: 26.2 before, 3.8 in the whole picture. A small lantern over the front leaves (`bn_court_gate.gd` `SEEN`); the yak hair is brown, every ninth lock dyed, and hangs 53 cm farther in, because the open leaves ran through its pole |
| The loft over the stable | New view `13b_shelves`; a third of it was black in the one-room look |
| Three places in the week's tests | A pilgrim stood in the invisible border across the road; two carriers' last legs went straight through the mules. Way points round the beasts, the border at its old measure |
| The view from the crown | Snow torn at its edges instead of white rectangles; broken rock over the course's cleft instead of a pale slab; grass the colour of straw |
| The stable's heap of dung, never seen in the first draft | It lay face down, and so did three smaller sheets of the hill (ash, tent, fold). None does now. The dung is a trodden heap, no stacked cakes |
| The strip of the ninth roof for the gangway, the hole in the flags for the hatch, `outside(k)` of s9 | As they were given; nothing of mine stands there. The ring round the wheel (r 4.9 to 5.8) is free: the nearest solid thing is the dark ninth lamp, 6.4 m from the wheel's middle |

## Tried, and not good

- **Haze through the engine's fog**, depth or volumetric: at two hundred metres it is either nothing or black, and red lanterns colour it for the whole horizon. A shader that writes `FOG` by itself loses the glow round the lamps as
  well. Hence the air by hand, at the end of each shader of the land.
- **One stuff for a tree of needles**: at any brightness the inside of the crown is as bright as its outside. Two stuffs, and fewer whorls.
- **Snow as a decal with an even edge**, and as a wedge in the corner of each tread: cut paper, and fifteen times the same stencil. It has to be torn by the thing it lies on (rolls, joints, risers).
- **More ambient light against black** in 14 and in the passage: grey, and still no edges. A fire with something pale behind the dark thing did it.
- **Turning a sheet's normals cell by cell** toward a viewer: one cell in a hundred is square to him and flips. Turn the whole sheet.
- **`(rows[r] as PackedVector3Array).append(..)`**: works on a copy. Build the row, then put it in (22 errors in one build).

## Tests (13:10 to 13:28 UTC; what changed after that has no collider)

- `black_ninth_walk_test.gd`: things in gorge and court 14 passed, 0 failed; reach in court, gorge and shell, with temple, kora, dojo and quarters loaded, 22 passed, 0 failed (146,991 cells of floor, 337 prompts); at most 32 lamps in a bake.
- The same test of things once more at 13:50 with the mountains' light and the veil: 14 passed, 0 failed.
- Build of court, shell and gorge: no script error. Outlines of court (71 things) and gorge (20): `things.json` unchanged.
- The week (7 passed) and the crowd's places (77,697 asked, 0 inside something) are of the morning; no way of anybody has changed since.
- `coplanar.py`: largest pair 2.0 m2 in the court (`n.bas.b` and `n.lac` under the window sills, strips of 2 dm2 at most, both black), 0.7 in the shell, 0.3 in the gorge; no snow in the plane of a slate. `inside_out.py`: nothing the
  wrong way round. `trespass.py`: only the shell's reveal of the gate's front door in the passage (11 m2 of `n.lac`), which is meant.
- `trespass.py` over the whole house also finds the land inside `und.vats`, the back of the temple block inside `mou.cave` and `mou.gullet`, and the dojo's roof edge inside `doj.hall`: from none of these rooms is the shell drawn beside them.

## Draw calls and triangles (800 x 450)

| View | calls | M triangles | | View | calls | M triangles |
|---|---|---|---|---|---|---|
| 01 | 2946 | 4.6 | | 08 | 1693 | 3.1 |
| 04 | 3537 | 12.3 | | 09 | 2040 | 3.3 |
| 05 | 3894 | 11.7 | | 10 | 4485 | 8.3 |
| 06 | 5023 | 13.2 | | 14 | 3547 | 6.7 |
| 07 | 6025 | 12.3 | | 15 | 5251 | 9.0 |
| 07b | 3268 | 6.2 | | 17 | 3342 | 5.4 |
| | | | | 18 | 3633 | 5.8 |

07 is the heaviest: the giants, the gate and the near rock together. The larches are 4,400 triangles in two stuffs; the snow on the roofs about 15,000, in a stuff the shell had already (`n.snow`), so no further draw call.

## What I decline, and why

- **More light in the seven rooms of the courts.** They are dark rooms with one lamp each and read as that.
- **The pieces `inside_out.py` calls "open"** (backs of niches, bells): open on the side that lies against a wall.
- **`n.lac` in one plane with `n.bas.b`** under the sills: black on black.
- **Snow on the nine roofs of the tower**: from below one does not see it, and from the crown it would be nine white rings.

## Not seen, not tried

- In whole pictures since the last changes: 11, 12, 13, 13b, 16, 19, 40, 53, 54, 76c. And 01 to 07, 14, 15 since the mountains, the hollow's floor and the haze are new; 10, 17, 18 since the haze is off (reckoned: at most
  2 of 255) and the larches are darker.
- The two drifts at the gables' feet; the kitchen's yard door and the ash hill from near by.
- The hours 3.0 and 12.0 on the approach; the courts at noon with snow; anybody walking down there in daylight.
- The speed on a card.

## The next round, if it were mine

1. **On a card, first 14, 15, 16, 01 and 54.** Wanted: night rock 30 to 40 and snow ledges 60 to 80 in 14; the white range a little darker than the sky in 15; in 54 no black patch over 3 % of the picture. If the ranges' roofs are still one
   black patch there, `snow` at their hips in `bn_z_shell.gd` from 1.0 to 1.6, or a gloss on the slate toward the planet (`n.slate`, roughness 0.5 on wet pans).
2. **13b, the loft: a third of it is black.** The loft's lantern and the butter lamp in `bn_court_rooms.gd` `lamps` a third stronger, and the line of the ceiling (`_loft`) in a paler wood.
3. **A view of the kitchen's yard door** (world about (-59, -5, 80), from the west): the best of the hill is behind the house and no picture shows it.
4. **Tracks in the snow of the two courts**, along the ways the week's people take; the paving's shader is given the ways already (`bn_court_bits.gd` `_yard`, argument `ways`; `shaders/bn_yard.gdshader`), it wants a darker, trodden margin on them.
5. **The goats' fold is a black oval from the roof at dawn** (76c, on the right: 28 where the land beside it has 75; at noon a brown one). Its floor (`bn_hill.gd` `_fold`, stuff `hl.muck`) and the tent have none of the air that lies
   over the land round them. Either a stuff of its own, two to three times as pale (frozen dung with hoar on it), or no sheet at all and the land's shader draws it, as it draws the pan (`bn_land.gd` `marks`).
6. **The plain to the south-west at noon** is one brown with an even ripple, a third of the picture from the roof. It wants what the south-east has: a second arm of the dry river, or snow in the lee of the larger waves.
7. **The near land by night** is a little flat (the floor of the hollow from 54: brown, about 25, with nothing on it to hold the eye). The fold's fire and the ice cutters' lamp should be the two sparks down there; their reach is in `bn_hill.gd` `_fire`.
8. Somebody at the first seat of the gorge, once a week.

## Files

Changed: `godot/black_ninth.gd` (`_after_sky`, `_paler`); in `godot/black_ninth/`: `bn_land.gd`, `bn_crag.gd`, `bn_roof.gd`, `bn_z_shell.gd`, `bn_z_gorge.gd`, `bn_z_court.gd`, `bn_court_bits.gd`, `bn_court_week.gd`,
`bn_court_low.gd`, `bn_court_up.gd`, `bn_court_rooms.gd`, `bn_court_gate.gd`; `bn_orn.gd` (only `eave`, `rafters`, `eave_end` and their parts); `bn_mats.gd` (`n.ends`, `n.endsk`, `n.lath`, `n.tip`);
`bn_plan.gd` (`JOINTS`, s9 to court, 9.0 to 13.0); `bn_sim_plan.gd` (nodes `st.a`, `st.b`, the mast's spot); `things.json` (gorge, court, shell); `shaders/bn_land.gdshader`, `shaders/bn_yard.gdshader`;
`tools/make_ghost.py`, `tex/ghost.png`; `views.json` (`07b`, `13b`); `godot/tests/black_ninth_walk_test.gd` (one number).

New: `bn_hill.gd`, `shaders/bn_air.gdshaderinc`, `shaders/bn_rim.gdshader`, `shaders/bn_white.gdshader`, `shaders/bn_ends.gdshader`, `shaders/bn_visage.gdshader`, `tools/make_rim.py`, `tools/rim_sheet.py`, `tex/rim.bin.gz`, `tex/ninth.png`.
