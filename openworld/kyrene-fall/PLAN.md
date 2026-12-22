# Kyrene's fall: the plan (2026-12-22, a proposal)

**The owner's brief (2026-12-22; the end point since moved, section 2):** crash Kyrene, "making a debris field smeared in a crash trajectory diagonally across the whole
of the SE tectonic basin, with chunks of debris ranging from car-sized to house sized to towering over the landscape like Mourn
from Kenshi, with the largest intact chunk coming to rest in the siphon pits' SE corner". The owner's four references: a rusted ribbed
drum with its hub and spokes over a walled town; hull arcs half drowned in dunes; a broken shell on a flat; a field of torn ribs.

**Status:** plan, ground track and a seeded strewn field (`strewn-map.jpg`, `data/strewn.json`). Nothing is modelled or placed in
Godot, and the scale model and `LORE.md` are untouched. *Proposed* marks what waits on the owner.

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
where the windows were, the land strips' plating torn, the sun tube's stub and hub in the open end. *Proposed:* full width, crushed
and sunk to about 2.5 km high. At that height it clears Krator's horizon from about 155 km over open ground, so it works as the
region's landmark from the west; the east wall hides it from the abyss.

## 5. How it would be built (Godot only)

1. **K0 blockout:** the wreck and one lattice as grey massing on the rest site's ground, shots at 1.7 m eye height from 0.5, 5, 20 and 80 km.
   **The owner judges scale here, before any detail.**
2. **K1 the parts:** `godot/kyrene_fall/`: ring frame, longeron, skin plate, window mullion, terrace, sun tube, radiator, bearing ring; torn
   by one seeded break function. `godot/shaders/rusted_hulk_pbr.gdshader` is the starting surface.
3. **K2 the wreck**, then **K3 the landmarks**, then **K4 the T1-T3 scatter**, seeded with KRand per cell.
4. **K5 the ground:** the groove, drag marks and craters carved before the rivers, as `openworld/xanadu-sphere` does.
5. **K6 the open world.** The basin is not yet on the continuous open-world map. Until it is, the site stands as its own scene.

**Checks, each with a negative:** nothing floats and every piece is seated on its lowest points; no piece within 4 km of a pin or on
a station; the same seed gives the same field; frame time at the wreck and in the densest T2 ground.

## 6. For the owner

1. **When did it fall?** *Proposed:* on the day of the Cataclysm, over a thousand years ago: rusted, half buried, the region's living
   cables and siphons grown over it. A recent fall would be scorched and bare, and Hullfall already tells that story.
2. **How big is the wreck?** *Proposed:* true scale, 6.4 km across and about 2.5 km high. Mourn's own scale would be about a tenth of this.
3. **Who lives there?** *Proposed:* a walled scavenger town in the open end, as in the first reference, with Darling an old
   salvage town living off its stretch of the field.
4. **The White Loom.** The line passes 2 km from that built station. Debris is kept 4 km off its centre; *proposed:* let the sun-tube
   spear show on its horizon, about 12 km away.

## Files

`tools/entry.py` (the re-entry), `tools/strewn.py` (writes `data/strewn.json` and `strewn-map.jpg`; deterministic). In the data, sheet, car and
house pieces are a sample's tally by region, not a full census; towers and landmarks are placed one by one. Landmark places are the
re-entry's and are not yet checked against slopes, pits or the biome stations.
