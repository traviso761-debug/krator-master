# Kyrene's fall: the plan (2026-12-22, a proposal)

**The owner's brief (2026-12-22; the end point since moved, section 2):** crash Kyrene, "making a debris field smeared in a crash trajectory diagonally across the whole
of the SE tectonic basin, with chunks of debris ranging from car-sized to house sized to towering over the landscape like Mourn
from Kenshi, with the largest intact chunk coming to rest in the siphon pits' SE corner". The owner's four references: a rusted ribbed
drum with its hub and spokes over a walled town; hull arcs half drowned in dunes; a broken shell on a flat; a field of torn ribs.

**Status:** plan, ground track, a seeded strewn field (`strewn-map.jpg`, `data/strewn.json`) and **all ten big pieces at true scale, rusted, with
wreckage round them** (`godot/kyrene_fall/kf_sites.tscn`, first pass). Nothing is placed in the open world, and the scale model and `LORE.md`
are untouched. *Proposed* marks what waits on the owner.

**Settled by the owner (2026-12-22):** it fell on **the day of the Cataclysm**; **true scale**; the placement (section 2) is fine; the field is
**a major scrap and artifact source for Yuni**; **more rusted out, with more wreckage strewn around**. The owner is "not sold" on a town in the
main wreck "as opposed to a lonely, hulking ruin for the player to discover", and is weighing "a scrap village in one of the other sections".
So **the wreck stands empty** and the village is drawn at the terrace (section 4b).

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
| T1 car | 3-8 m | the whole track | streamed instances from about 12 shapes |
| T2 house | 8-40 m | the whole track, almost none in the last 170 km | streamed instances from about 10 shapes, some to walk into |
| T3 tower | 60-300 m | the Slabfields and the Loom-Chasms; up to 160 placed | about 8 shapes, far impostors, craters and drag marks |
| T4 landmark | 0.7-3.2 km | nine, below | built one by one |
| T5 the wreck | 6.4 km across | the Loom's north-east shelf | its own site |

**The nine landmarks** (`kf-*` in `data/strewn.json`): three window lattices in the Siphon Pits; a piece
of terraced end cap whose fields are still steps; two lengths of the sun tube, one in the Slabfields and one driven like a spear into
Lake Nim's playa; a slab of valley floor
with a town's street grid on it; the north dock and its bearing ring; half the north end cap, a broken bowl 3.2 km
across lying in a chasm about 1.1 km deep, so it can stand over the rims.

**The wreck.** The south end cap with about 5 km of barrel, on its side at the end of its groove: ring frames and longerons bare
where the windows were, the land strips' plating torn, the sun tube's stub and hub in the open end. Full width, crushed
to 2.5 km high over the ground with its keel buried, the open end sagging. **Nobody lives there.** **How far it reads** (an assumed 75 km
haze): it fills the view at 5 km, is a clear landmark at 20, a pale arch at 40 and almost lost at 80, because the east wall stands behind it.

## 4b. The scrap village, and the lonely wreck

**The village is at `kf-terrace`** (*proposed*; px 1575,1348, 2,145 m, the Slabfields): a piece of end cap on its back, thirteen farm steps 27 m deep
still nearly level, its ribs standing behind them like a broken comb. The model makes the case (`tools/ground.py`):

- **20 km from Darling**, the walled caravan relay (700), so the scrap has a buyer and a road. The main wreck is 583 km from Darling and 390 km
  from Spindle Fan, the nearest Yuni village.
- **Water:** 282 mm of rain at 17 C, the Siphon-Breach's warm spring about 19 km off, the river Ostrukh Riba 20 km. Rain off the plate into
  cisterns is the daily supply; the steps hold the soil. Nearly flat ground.
- **Size**, *proposed:* 150-200 people. Drawn as stand-in huts on the lower steps and the ground before them, the upper steps free for fields.
  The real houses would be Darling's frontier Yuni kit with hull plate for roofs. The ground close by is picked clean.

**Why the wreck can stay lonely:** its shelf is hot desert (173 mm, all of it evaporating), the nearest fresh water is the snowmelt wash 9 km off,
seasonal, and no village is within 390 km. People could live there on the hull's rain (`tools/water.py`: 2% of the roof waters 4,200), so
the reason nobody does is the distance, not thirst. Its best artifacts are still in it for the same reason.

## 5. How it would be built (Godot only)

1. **K0-K3, first pass: done** (2026-12-22): `kf_sites.gd` builds the wreck and the nine landmarks, one site at a time, on their own 5.1 ground
   with Krator's curve; `kf_shell.gd` is the one torn-shell builder they share: plate and ribs on a grid, broken by seeded noise, and a flood
   from the buried points that leaves out every piece holding on to nothing. `kf_steel.gdshader` rusts it at every range. Round each piece:
   towers, houses, cars and litter from seven shapes, seated on the lowest ground under them; the wreck has up to 240, 4,500 and 7,000.
2. **Still to do on the pieces:** the library's rust textures close up (the shader is procedural), thickness on the plate, colliders, the living
   cables and other growth of a thousand years, interiors worth entering, the village's real houses.
3. **The chasms.** They are one 2 km cell wide in the model, so the smoothed ground turns them into strings of pits: the north cap sits in a
   round hole, not across a chasm. It needs the Loom-Chasms' own carved walls before it is judged.
4. **K4 the scatter along the whole track** (so far only round the ten pieces), seeded with KRand per cell.
5. **K5 the ground:** the groove, drag marks and craters carved before the rivers, as `openworld/xanadu-sphere` does.
6. **K6 the open world.** The basin is not yet on the continuous open-world map. Until it is, the site stands as its own scene.

**Checks, each with a negative:** nothing floats and every piece is seated on its lowest points; no piece within 4 km of a pin or on
a station; the same seed gives the same field; frame time at the wreck and in the densest T2 ground.

## 6. For the owner

1. **The village:** at the terrace near Darling (section 4b), or none at all?
2. **The White Loom.** The line passes 2 km from that built station. Debris is kept 4 km off its centre; *proposed:* let the sun-tube
   spear show on its horizon, about 12 km away.

## Files

`tools/entry.py` (the re-entry), `tools/water.py` (the wreck's water; prints), `tools/ground.py` (writes `godot/kyrene_fall/ground.json`), `tools/strewn.py` (writes `data/strewn.json` and `strewn-map.jpg`; deterministic). In the data, sheet, car and
house pieces are a sample's tally by region, not a full census; towers and landmarks are placed one by one. Landmark places are the
re-entry's; `ground.py` moves three that landed on chasm walls to a seat close by (the valley slab 7.5 km, the dock 7.8, the north cap 1.0).
