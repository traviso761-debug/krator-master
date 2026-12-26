# Kyrene's fall: the plan (2026-12-22, a proposal)

**The owner's brief (2026-12-22; the end point since moved, section 2):** crash Kyrene, "making a debris field smeared in a crash trajectory diagonally across the whole
of the SE tectonic basin, with chunks of debris ranging from car-sized to house sized to towering over the landscape like Mourn
from Kenshi, with the largest intact chunk coming to rest in the siphon pits' SE corner". The owner's four references: a rusted ribbed
drum with its hub and spokes over a walled town; hull arcs half drowned in dunes; a broken shell on a flat; a field of torn ribs.

**Status:** ground track, a seeded strewn field (`strewn-map.jpg`, `data/strewn.json`), **all ten big pieces at true scale**, **Darling as the
scrap town and hub of the basin** (2,000 people, laid out as records), **the debris trail along the whole track** and **the inside of the wreck** (`godot/kyrene_fall/kf_sites.tscn`).
Nothing is placed in the open world, and the scale model and `LORE.md` are untouched. *Proposed* marks what waits on the owner.

**Settled by the owner (2026-12-22):** it fell on **the day of the Cataclysm**; **true scale**; the placement (section 2) is fine; the field is
**a major scrap and artifact source for Yuni**; **more rusted out, with more wreckage strewn around**; the first sun tube and the terrace
move **"right next to Darling"**, which becomes **the scrap town** (`PLAN-DARLING.md`); lattice-1's overhanging arm **snaps off and lies on
the ground**. The main wreck stays a lonely ruin with nobody in it.

## 1. What fell

Kyrene is the World Menagerie's rotating habitat (`host/WorldMenagerie/src/hab/`, original work): a cylinder 19 km long and 6.4 km
across, three valleys between three window strips, terraced end caps, a sun tube down the axis, a dock at the north end. It is a
**design source only**: Krator's code never reads `host/` (`tools/check_insulation.py`), so the parts are rebuilt in Godot.

It is **not the Station**. The broken torus still orbits (`LORE.md` section 2), and the piece it lost is Hullfall's Tooth
(`kits/hullfall`, px 1204,901, about three centuries ago). Kyrene is a second Ancient habitat. Its name in the world is TBD.

## 2. The track (scale model 5.1, 2 km a px)

The first draft ended in the Siphon Pits' south-east corner. **The owner turned it the same day:** "orient it NE so the largest chunk is in
NE loom chasms, where there isn't much to visit currently".

| | |
|---|---|
| From | px 1464,1490, the Siphon Pits' south-west corner |
| To | px 1752,1104, the Loom-Chasms' north-east shelf, 1,449 m, about 1.33 atm |
| Length, bearing | 963 km, 37 degrees (north-east) |
| Crosses | the Pits' arable north-west, the Slabfields corner to corner, then the deep chasms and Lake Nim's playa |
| The rest site | a flat shelf, 1,406-1,460 m for the last 44 km, from the last chasm's rim to the wreck; the east wall starts 16 km past it and stands at 7,800 m by 44 km |
| Near the line | the White Loom station 2 km, Darling 11 km, the Pits' terraces station 44 km, Ostrukh-on-Water 61 km, the Loom station 73 km |

No settlement or station is planned on the shelf (the pins file and the three regions' plans).

## 3. Does it hold up? (`tools/entry.py`)

Drag-only point masses at a 1 degree entry, breaking up from 70 to 28 km. The ballistic coefficients are assumed.

| Class | Lands, km short of the wreck | Speed |
|---|---|---|
| Sheet metal | 1,770-253 | 38 m/s |
| Car-sized | 1,439-221 | 78 m/s |
| House-sized | 1,062-168 | 153 m/s |
| Tower-sized | 583-93 | 331 m/s |
| The wreck | 0 | touches down at 594 m/s, 25 degrees, then ploughs 44 km |

- **The brief's order is the physical one:** light pieces fall first, the heaviest goes furthest.
- **Size is not mass.** A window lattice kilometres wide is light for its area and drifts down early, so the Pits get towering pieces
  too, though the heavy ones all land further on.
- **The licence taken:** at 594 m/s a real hull would not stay whole. The long skid (a mean drag of 0.54 of its weight) is the story's
  excuse. It is a crash site, not an impact crater.

## 4. The field

| Tier | Size | Where | Drawn as |
|---|---|---|---|
| T0 litter | under 3 m | the whole track | a scatter density |
| T1 car | 3-8 m | the whole track | ten kinds of wreckage (`kf_scrap.gd` SMALL) |
| T2 house | 8-40 m | the whole track, almost none in the last 170 km | nine kinds (`kf_scrap.gd` BIG), each with its scar, its sand and what it shed |
| T3 tower | 60-300 m | the Slabfields and the Loom-Chasms; 1,485 placed one by one | the same nine at their size, with craters and drag marks |
| T4 landmark | 0.7-3.2 km | nine, below | built one by one |
| T5 the wreck | 6.4 km across | the Loom's north-east shelf | its own site |

**The nine landmarks** (`kf-*` in `data/strewn.json`): three window lattices in the Siphon Pits; a piece
of terraced end cap whose fields are still steps, beside Darling; two lengths of the sun tube, one beside Darling and one driven like a spear into
Lake Nim's playa; a slab of valley floor
with a town's street grid on it; the north dock and its bearing ring; half the north end cap, a broken bowl 3.2 km
across lying in a chasm about 1.1 km deep, so it can stand over the rims.

**The wreck.** The south end cap with about 5 km of barrel, on its side at the end of its groove: ring frames and longerons bare
where the windows were, the land strips' plating torn, the sun tube's stub and hub in the open end. Full width, crushed
to 2.5 km high over the ground with its keel buried, the open end sagging. **Nobody lives there.** **How far it reads** (an assumed 75 km
haze): it fills the view at 5 km, is a clear landmark at 20, a pale arch at 40 and almost lost at 80, because the east wall stands behind it.

**The trail** (`kf_trail.gd`): what lies in a cell is a hash of the class, the cell and the index, so any cell can be made alone and in any order.
How thick it lies follows section 3's landing ranges along the track and a spread across it, with clumps, and never thinner than about half the usual between them. At its thickest (raised
2026-12-23, judged by eye): 1,400 sheets, 260 car-sized and 30 house-sized pieces a km2, which is about 410,000 house-sized and 5.3 million
car-sized pieces in all, before what each house-sized piece shed (`spill`: up to 150 bits thrown on along the track). Nothing within 4 km of a settlement or a built station; thinner within 16 km of a settlement, where people have been picking.
Four stops along it are drawn (`trail-pits`, `-slabs`, `-rim`, `-chasms`).

## 4b. The scrap town, and the lonely wreck

**The scrap town is Darling**, built between the sun tube and the terrace: `PLAN-DARLING.md`.
One walks out of it into the field (2026-12-23): by the great gate, over what the town has not yet cut up, and from 4 km out onto the long trail
itself, whose towers stand on the horizon. `godot/tests/kyrene_darling_field_test.gd` walks from the stair to 1 km out and home.

**The wreckage can be searched** (2026-12-23; `kf_salvage.gd` the data, `kf_scavenge.gd` the player's side; `godot/tests/kyrene_salvage_test.gd`).
E searches the piece one faces, I shows what is carried. What a piece holds follows from what it was (a machine: motors and relays; fallen decks:
circuits and relics; a beam: scrap) and is rolled from its place, so it is the same on every visit and never refills. A piece over 10 m has two to eight sides, each
searched from where one stands. Within 16 km of a town (the trail's own `picked` places) sides are stripped already, three in four at the gate. The goods are
the trade goods' ids and unit masses; E takes what can be carried at a full pace, a double click takes the rest and slows the walker. Not yet: a buyer
in Darling (the economy is on another branch), salvage inside the other great wrecks (the main one has it: section 4d).

**It is kept between sessions** (2026-12-23; `kf_save.gd`, `godot/tests/kyrene_save_test.gd`): what is carried, each side searched and what was left there, the
doors opened, what is broken, where one stands and Darling's hour. Opened by itself, the scene writes its own file (`user://kyrene_fall.json`) as things happen; opened as a
game's place it writes the game's record (`godot/krator/kgame.gd`), on F5 only. `--kf-new` begins again and keeps the old file as `.old`.

**Why the wreck can stay lonely:** its shelf is hot desert (173 mm, all of it evaporating), the nearest fresh water is the snowmelt wash 9 km off,
seasonal, and no village is within 390 km. People could live there on the hull's rain (`tools/water.py`: 2% of the roof waters 4,200), so
the reason nobody does is the distance, not thirst. Its best artifacts are still in it for the same reason.

## 4c. Inside the wreck

**One way in, and it is a climb.** The sun tube fell from the hub and lies at 16 degrees, a pipe 68 m through from the sand to the hub. Its
service deck, gone to a single girder in places, is the road: 3.4 km and 776 m up, all the way to the high gallery.

- **The hub chamber,** 520 m across, about 670 m over the desert: a floor fallen in on both sides of the way through, two galleries with ramps
  up to them, the lamp that lit the valleys (a cage 140 m across on eight struts), the bulkhead with its one doorway, and the view back out.
- **The hanging town.** On the south-east wall a valley floor stands on edge with 446 houses still on it, sideways. Another 420 lie in the slope of
  rubble at its foot, half in the sand.

`godot/tests/kyrene_inside_test.gd` walks the route on the drawn mesh, a foot every 2 m: a floor, headroom, no step over 1 m. On foot (key F) the whole climb is walked, with three jumps near the top.

## 4d. The core

**Behind the hub's bulkhead, through its one doorway** (2026-12-23; `kf_core.gd` the rooms as records, `kf_fit.gd` the fittings): a closed block 235 m
long hung in the hub, dark, with a hand lamp that lights itself. A passage with the suit store, lamp control, stores, relay hall and cabins off it. Its roof has come
down half way; the way round is the pump hall, whose floor has dropped out over the desert 670 m below. At the end a locked door, a ramp and
**the memory**: a column of plates still partly lit, in aisles of racks.

- **What is in it:** 185 fittings to search (`kf_salvage.gd`), never searched before. The rarest goods, processor cores and archaeotech, are in the
  memory's racks; the column itself always has some. **The key** is in the safe in lamp control.
- **Checked** by `godot/tests/kyrene_core_test.gd`: every fitting on its floor, clear of doors, walls and each other; the fall in the passage passed only by the pump
  hall; the door shut without the key; the memory reached and searched.
- **A fall hurts**, here and anywhere else on foot (2026-12-23; `kf_hurt.gd` on the game's own body, `godot/krator/combat`; `godot/tests/kyrene_fall_hurt_test.gd`):
  4 m is a jump down, 10 m breaks a leg and puts one out for an hour, 30 m kills. The pump hall's hole is 665 m. A broken leg goes at under half pace until H splints
  it (a medkit, or a piece of scrap metal), then at three quarters until it has knit, about two days of the game's time. The dead go back to the last save.
- **The memory still has power** (the owner, 2026-12-23): the one living thing in a dead ship. *Open:* what it remembers.

## 5. How it would be built (Godot only)

1. **K0-K3, first pass: done** (2026-12-22): `kf_sites.gd` builds the wreck and the nine landmarks, one site at a time, on their own 5.1 ground
   with Krator's curve; `kf_shell.gd` is the one torn-shell builder they share: plate and ribs on a grid, broken by seeded noise, and a flood
   from the buried points that leaves out every piece holding on to nothing. `kf_steel.gdshader` rusts it at every range. Round each piece:
   towers, houses, cars and litter, seated on the lowest ground under them; the wreck has up to 240, 4,500 and 7,000.
   **Second pass on the field** (2026-12-23): nineteen kinds of wreckage with real thickness, each the thing it was part of (`kf_scrap.gd`: hull,
   floors, ring frames, corridor, keel and ribs, tank, valley slab, girder, heap; panel, beam, pipes, bottle, truss, crumpled sheet, window
   bay, machine, cable, hatch), fine and coarse; tilted, sunk, with sand banked on them, rust washed into it and the scar behind; the library's
   rust, flaked paint, gravelly sand and desert pavement close up (`tools/textures.py`). 
   **On foot** (2026-12-23, `kf_field.gd`; key F at any stop, landmark or the wreck): the field follows the walker, worked out on a worker thread
   every 60 m and put up a few milliseconds a frame, and is the same field however one comes to a place. Every piece of 0.9 m and up near the walker
   is solid, as are its sand and its scar. Three forms by distance, eight sectors to leave out what is behind the eye, no shadow from the furthest.
2. **Still to do on the pieces:** collision through the holes the shader rusts in plate (solid now), thickness on the landmarks' own plate, the living
   cables and other growth of a thousand years, other hazards inside the wreck, rooms off its galleries.
3. **The chasms.** They are one 2 km cell wide in the model, so the smoothed ground turns them into strings of pits: the north cap sits in a
   round hole, not across a chasm. It needs the Loom-Chasms' own carved walls before it is judged.
4. **K4 the scatter along the whole track: done as cells** (section 4), tested, and streamed round a walker
   with far versions (`godot/tests/kyrene_trail_walk_test.gd`).
5. **K5 the ground:** the groove, drag marks and craters carved before the rivers, as `openworld/xanadu-sphere` does.
6. **K6 the open world: placed** (2026-12-23, in the SE basins' open world, `godot/se_basins_open.gd`; `openworld/se-basins/PLAN.md`,
   "Placed on the map"). The owner: **true scale** in the 1:20 drawn world. Each piece is `kf_sites.gd`'s own builder in place
   (`godot/se_basins/sb_kyrene_host.gd`, a subclass with the region's ground and none of the scene's sky, camera or save), at its drawn point
   (`godot/se_basins/places.json`). The trail (`sb_kyrene_trail.gd`) is asked on the drawn map: a drawn point's density is the real place's,
   so the field is as thick and the track 48 km long; its cross-track spread is 26 km real, so 1.3 km drawn. **Not in the open world yet:**
   the site's own ground shaping (the groove, the banked sand, the craters and furrows: K5, to be carved into the drawn ground before the
   rivers), so every piece sits on the drawn ground as it is; the wreck's interior and Darling's people are built but not yet driven by the
   open world's walker and clock. The scene (`kf_sites.tscn`) stays as the test bed.

**Checks, each with a negative:** nothing floats and every piece is seated on its lowest points; no piece within 4 km of a pin or on
a station; the same seed gives the same field; frame time at the wreck and in the densest T2 ground.

## 6. For the owner

1. **The White Loom.** The line passes 2 km from that built station. Debris is kept 4 km off its centre; *proposed:* let the sun-tube
   spear show on its horizon, about 12 km away.

## Files

`tools/darling.js` with `tools/darling-dress.js` (writes `godot/kyrene_fall/darling.json`), `tools/darling_map.py` (writes `darling-map.jpg`), `tests/test-darling.js`,
`tools/entry.py` (the re-entry), `tools/water.py` (the wreck's water; prints), `tools/ground.py` (writes `godot/kyrene_fall/ground.bin` and `fall.json`), `tools/strewn.py` (writes `data/strewn.json` and `strewn-map.jpg`; deterministic). In the data, sheet, car and
house pieces are a sample's tally by region, not a full census; towers and landmarks are placed one by one. Landmark places are the
re-entry's; `ground.py` moves three that landed on chasm walls to a seat close by (the valley slab 7.5 km, the dock 7.8, the north cap 1.0).
