# sedesert: the Bowl (detailed plan, 2026-10-23)

**The Bowl** is the south-eastern desert's abyssal end: a salt basin under dense air, the hottest ground in the east,
with one great salt lake fed by four rivers that never reach the sea. The owner (2026-10-23): the Bowl is a redraw or
overlay over the south-eastern desert, as it is more abyssal than most; a detailed plan was asked for. It is **station 2
of the sedesert kit** (`PLAN-STATIONS.md`), not a kit of its own: the kit's species, ground and fauna carry over, changed
by the air, the heat and the salt. Its Earth model is **the Dasht-e Lut**: the hottest surface on Earth, its salt lake
basin, its yardangs (*kaluts*) and its dunes.

**Status (2026-10-26): B0-B3 built, B4 in part, B5 verified** (`python3 build.py --station bowl` -> `dist/sedesert-bowl.html`,
`stations/bowl/`; section 10 says what is built and what is left).

## 0. What it is

| | |
|---|---|
| Page | `dist/sedesert-bowl.html`, `python3 build.py --station bowl` (stations in `stations/bowl/`, as the Throne's) |
| Polygon | the biome polygon `the bowl` (122,000 km², px 641-983 by 712-863); smaller than `sedesert`, so it wins the overlap in the open world (`extract_region.py`) |
| Shares | the kit's species, builders, fauna, ground painter and fields; the strata module (`core/terrain/STRATA-PLAN.md`) on the rim's walls |
| New | the lake and its salt rings, the deltas, the halophytes (section 4), the yardangs and dense-air forms of the kit's trees, the heat shimmer |

## 1. The ground (4.21, surveyed 2026-10-23)

| Band | km² | Air | Rain (p10-p90) | Mean (warm/cold) | Extremes | Climate |
|---|---|---|---|---|---|---|
| Floor, under -1,000 m | 15.7k | 1.83 atm | 235 mm (156-407) | +29 (37/20) | **47 / 10 °C** | BWh 74%, BSh 12%, XW 11% |
| -1,000 to -500 m | 50.3k | 1.79 | 219 (156-517) | +28 (35/20) | 46 / 9 | BWh 78%, BSh 16% |
| -500 to +500 m | 17.3k | 1.61 | 266 (141-1,237) | +24 (33/15) | 44 / 4 | BWh 48%, BSh 34%, Cfa 15% |
| +500 to +1,500 m | 16.5k | 1.42 | 235 | +19 (29/9) | 39 / -3 | BWh 41%, BSh 36%, Cfa 12% |
| The rim, over 1,500 m | 12.4k | 1.24 | 172 | +13 (24/2) | 35 / -11 | BSk, BWk, BSh, BWh |

- **63% is the model's salt-basin zone** (72,000 km² of it dry land).
- **The lake**: one great salt lake, **9,600 km²** (px 762-948 by 783-846, about 370 by 125 km), its surface about -990 m
  over a bed of -1,000 to -1,230 m; three small salt pans of 32-64 km² round it. 4.21 grew and joined the Bowl's old lakes
  into it and painted it in the Bowl's own look (`tools/scale-model/README.md`, `LAKE_STYLE`): **an ochre salt rim** about
  10 km wide inside the shore, **a teal core**, and **a pale salt flat** reaching 16-28 km outside the shore.
- **The rivers**, all endorheic: **The Bowl river** (111 m³/s, in from the east), **The Bowl river 2** (78 m³/s, from the
  south), two streams of 30 and 27 m³/s from the south-east, and **Istrim Bidar** (10 m³/s, from the north-west into its
  own pan). Each makes a **delta** across the salt flat: the only green on the floor.
- **Settlements**: **Mantis** (village, px 841,834, -976 m) and **Arcbeam** (arcology, px 744,728, 2,133 m, on the
  north-western rim, +12 °C, ~850 mm: above the heat). **Mantis is an oasis town**: it stands 2 km from the water in the
  wettest of **two green pockets on the south-west shore** (~330 and ~240 km², px 831-846 by 812-844), monsoon forest and
  savanna (Am, Aw) at ~1,000-1,550 mm in a shore that is hot desert elsewhere: the savanna the old model had there,
  surviving. (Its point stood inside the 4.21 lake at 831,816 and was moved on 2026-10-23, to the owner's "the most
  temperate place by the lake": the temperatures are alike all round the shore, mean +28 °C, so the water decided.)
  It is an Iziz holding that grew under Yuni's influence and was later taken over by Izani merchant houses, named after the **Bowl mantis**, a large predator of the region (`LORE.md` §6.2). It may want a vassal kit of
  its own, on the Iziz Vernacular contract (`settlements/iziz/VASSAL-KITS.md`), with Yuni's look under the merchants'.
- **The climate is corrected on the model in 4.22** (`tools/scale-model/README.md`, "4.22", item 5): 4.21 gave the lake
  no lake effect, so its shore was hot desert to the water. The abyss's lake effect damped to 0.22 of its lift turns the
  shore and the deltas to hot steppe and savanna: within 20 km of the water the downwind south-east shore 251 -> **560 mm**
  (BSh, Aw), the upwind 220 -> **313 mm**; Mantis's green pocket keeps its Am and Aw (659 -> 864 mm in its box), and the
  shore's highs are 1.5 °C lower, its lows 1.5 higher. The zones below
  assume the corrected climate.
- **Neighbours**: the sedesert proper to the west and north (4,700 km² of shared border), the eastern badlands on the
  east, godstep valley and the eastern Inner Wall on the north.

## 2. Air, heat and scale

The floor's 1.8 atm is abyssal air, as the hyperjungle's: plants in it run large and squat, and the light is thick and
hazy. The extremes reach **47 °C**: the hottest ground in the east. Heat shimmer over the flats, mirages over the salt
(the far shore floating), a white-hot sky by noon; a cool, clear dawn. Dust devils on the reg.

## 3. Zones (by distance from the shore, salt and height)

| Zone | Where | Ground | What grows |
|---|---|---|---|
| `lake` | the open water | teal hypersaline water, the shallows **banded pink, teal and ochre** by the algae and brine shrimp of each salinity (as Lake Hillier and the Lut's and Uyuni's pans), the bands shifting with the season | brine algae; nothing rooted |
| `rim` | 0-10 km inside the shore | the ochre salt rim: iron-stained crust, salt ridges | nothing |
| `flat` | 0-28 km outside the shore | the pale salt flat: polygonal crust (`ground.salt`), efflorescence, salt pans, mud cracks at the edge | nothing on the crust; glasswort carpets in the damp hollows |
| `oasis` | Mantis's two pockets on the south-west shore | moist loam behind a reed shore, springs | monsoon forest and savanna: wadi palms, the hyperjungle's savanna trees, figs, the town's gardens and date groves: the one place on the shore with shade |
| `delta` | where each river crosses the flat | silt fans, braided channels, reed beds | salt reed, tamarisk, wadi palms, the kit's mesquite: green fingers across the white |
| `halo` | the flat's outer edge | saline sand and silt | the halophyte belt: saltbush, saxaul woods, tamarisk, glasswort |
| `reg` | the floor beyond, to -500 m | gravel desert, sand sheets, dune fields, **yardangs** | the kit's Socotran flora in its dense-air forms, sparse; the river lines with gallery trees |
| `slope` | -500 to +1,500 m | the kit's own desert | the kit's flora as on station 1 |
| `rimwall` | over 1,500 m | the strata walls (the `canyon` recipe), cold desert | the kit's mountain agave, puyas, Joshua trees |

## 4. The flora

**The kit's species in their dense-air forms** (a habit variant, `abyssal:true`, as the hyperjungle's scaling by air):
the **dragon tree** squatter, its umbrella wider and flatter; the **bottle tree** swollen to baobab size; the **desert
rose** with a caudex like a boulder; the **giant candelabra** and **cardon** shorter and thicker-armed; the **quiver tree**
and **boojum** rarer (they want the slopes). The **wadi palm** and **mesquite** line the rivers.

**New, for the salt** (Earth models named):

| Key | Name | Model | Zone | Harvest |
|---|---|---|---|---|
| `saxaul` | Saxaul | *Haloxylon* of the Central Asian salt deserts: twisted, nearly leafless small trees in open woods | `halo` | the densest firewood there is; charcoal |
| `saltbush` | Saltbush | *Atriplex*: silver-grey mounded shrubs | `halo` | grazing; the leaves as salty greens |
| `glasswort` | Glasswort | *Salicornia*: jointed succulent carpets, green in spring, **crimson** by autumn | `flat` (hollows), `halo` | **the vegetable** (sea asparagus) and **an oil seed** (as *Salicornia bigelovii*) |
| `tamarisk` | Tamarisk | *Tamarix*: feathery grey-green trees with plumes of flowers; salt crystals on the leaves | `delta`, `halo` | **manna**: the sweet secretion the scale insects leave on its twigs, the Bible's manna (a sweetener); timber |
| `saltreed` | Salt reed | *Phragmites* in brackish water | `delta` | thatch, mats |
| `brinelamp` | Brine lamp (Krator's) | a succulent whose salt glands crust its leaves in crystal, so a stand glitters at low sun | `halo` | **the medicine**: the crystal-crusted leaf, steeped, is a salt-and-bitters remedy for heat sickness |

`kits/crops`: `sedesert` gains `salt` (warmth [4, 5], arid [0, 1], salt, atm 2), `delta` (wet) and `halo` zones; records
for glasswort, tamarisk manna, saxaul (fuel) and brine lamp. **The Bowl's salt** itself is a trade good: Mantis is the
place for `core/hamlet`'s salt village (`KHAMLET.village`, the salt kind).

## 5. Landforms

- **The lake and its rings** (section 3), the shore's beach ridges where the lake stood higher.
- **Yardangs** (the Lut's *kaluts*): long, wind-carved ridges of old lake-bed silt, tens of metres high, aligned with the
  wind, in fields on the floor north and west of the lake. Their soft beds take the strata module's pale `badland`
  recipe. A `core/terrain` relief stamp, oriented by the wind.
- **Dune fields** downwind of the flats, the deltas' silt fans, salt polygons and pressure ridges on the crust.
- **The rim's walls** in the `canyon` recipe, formations stacked up to the Inner Wall.

## 6. Fauna

The kit's six kinds where they fit (the floor is too hot for the deer). Added, for `kits/fauna` later: **the Bowl mantis**
(the region's large predator, which Mantis is named for: an ambush hunter of the halo and the deltas, coloured like the
salt scrub), brine flies in clouds at the shore, a long-legged wading bird on the brine (feeding on the brine shrimp),
salt beetles on the crust.

## 7. Textures

In the library: `ground.salt`, `ground.efflorescence`, `ground.playa.red`, `ground.clay.popcorn`,
`rock.sandstone.bedded.red`, the kit's own sets. To source or generate (prompts into `core/materials/PROMPTS-NEEDED.md`):
the ochre salt rim (a top-down tile), the banded pink, teal and ochre shallows (water tints by salinity band, not a texture), cards for saxaul, saltbush,
glasswort (green and crimson), tamarisk in flower, brine lamp; a yardang-silt rock tile, or the strata module's recipe.

**The prompts**: `core/materials/PROMPTS-NEEDED.md` section 11 (2026-10-23).

## 8. Settled (2026-10-23)

- **Mantis moved** on the model to the heart of the south-west shore's green pocket (px 841,834), its notes on the
  record: an oasis town and an Iziz holding (section 1).
- **The brine** is banded pink, teal and ochre (section 3).
- **The lake effect** is corrected on the model in 4.22 (section 1).

- **2026-10-26 (the owner):** the site is the proposed one (the south shore at the Bowl river 2's delta, px 866,826); the rings
  are **compressed** into the station as a showcase (the lake's banded shallows and ochre rim, the white flat, the delta, the
  halophyte belt and a yardang field all in it, each a few hundred metres to a kilometre, in the order they lie from the water);
  the page opens in the **late afternoon** (the clock runs through the day); Mantis is **a far glimpse** (its own build later).

## 9. Order of work

- **B0.** The owner answers section 8; the site chosen (proposed: the south shore at the Bowl river 2's delta, about px
  866,826 (-1,082 m, 4 km from the water), showing the delta, the salt flat, the lake and the far rim; Mantis's oasis 50 km west along the shore); texture prompts; the model's 4.22 lake effect.
- **B1.** The station's ground: the lake, the rim, the salt flat, the delta from the river's record, the halo.
- **B2.** The halophytes and the dense-air forms of the kit's trees.
- **B3.** Yardangs and dunes; the heat shimmer and mirages; the light.
- **B4.** Mantis seen from the station (its own build, or a vassal kit, is a settlement's work); the crops wiring.
- **B5.** `verify.py --assert` for the station, `PORT.md`, the gallery (a fix to one kit republishes only its files).

## 10. Core adoption, and what is built (2026-10-26)

| Module | What it does on the Bowl's page |
|---|---|
| core/biome | the kit's species, builders, floor helpers and fauna (50-75), the bake; the Bowl's passes on `SEDESERT.PASSES` and `SEDESERT.buildFloor` |
| core/rand (KRAND) | the kaluts' lattice (one ridge per cell, from the cell's hash), Mantis's houses; the passes keep the kit's seeded stream per pass |
| core/tags | every item set, instance and registered volume (`BIO.init({tags:'sedesert-bowl'})`) |
| core/terrain | KBASIN (40): the lake's high stand at -930 m falling to -990, its strandlines as benches, its silt, salt and the yardangs' ground; KRELIEF.river (38): the delta's water levels; KFIELD (30): the baked ground the page and the export read |
| core/space | the halophyte trees' keep-clear (KSPACE), and the core's own keep-clear |
| core/water | the lake (two open surfaces: the station's with its bed and the banded tint field, the far lake masked to the water) and the river with its five distributaries (flows) |
| core/atmos | the shared sky at px 866,826 (1.83 atm, dusty, the Inner Wall and the rim as ridges), its light, fog and cloud shadows; the skylight in the water; ATMOS.bindHost |
| core/host | the camera, loop, panel, probe, inspector, minimap; the frame is the heat pass's (`draw`) |
| core/materials | the 'bowl' pack (`stations/bowl/materials.json`): nine ground layers and eight cards and barks (section 7), beside the kit's own pack |
| core/mask | not taken: nothing places from a canvas (the ground's paint is drawn from the fields, placement reads the fields) |

**Built.** B1: the lake (banded ochre, pink, ochre-orange and teal shallows over the depth ramp), the ochre rim's crust ridges in
the shallows, the white flat (salt polygons, soda crust, efflorescence, damp hollows), the delta (the river from the south edge to
an apex 1.4 km from the water, five distributaries on levees, its silt fan), the halo. B2: saxaul woods, saltbush, glasswort
(crimson where the salt is strongest), tamarisk with its plumes, salt reed in the channels' shallows, brine lamps, rank grass and
blooms on the delta; the kit's species in their dense-air forms (`SEDESERT.ABYSSAL`: the dragon tree squat and wide, the bottle tree
a baobab, the rose's caudex a boulder, the candelabra and cardon short and thick, the quiver tree and boojum rare). B3: the kaluts
(flat-topped, fluted ridges along the wind on the old lake silt of a raised western plateau, their beds in the kit's strata shader
in a pale badland palette), dunes downwind of the flat, the heat shimmer and the inferior mirage (by the hour, gone at dawn and
dusk and as the eye climbs), the late-afternoon light. B4: Mantis's far glimpse (compressed to 12 km and drawn looming). B5: the
station's views and checks in `verify.py`.

**Left.** The crops wiring (`kits/crops`: `sedesert`'s `salt`, `delta` and `halo` zones and the glasswort, manna, saxaul and
brine lamp records) and the salt village at Mantis (`core/hamlet`); the fauna of section 6 (`kits/fauna`); the strata module
(`core/terrain/STRATA-PLAN.md`) is not built, so the rim walls are the sky's ridges and the kaluts use the kit's own strata
shader; the brine's bands do not shift with the season yet (the tint is baked once); the gallery (a publish is the owner's call).

## 11. Station 2b: Mantis's pocket (2026-10-26)

The owner (2026-10-26): a second station, near Mantis, "where the flora actually gets somewhat lush"; **a unique Socotran-style
monsoon forest** (not another kit's trees); **the town's edge only** (its own build is a settlement's work); the stations' ceiling
raised to **21M triangles**. `python3 build.py --station mantis` -> `dist/sedesert-mantis.html`, `stations/mantis/` (it inherits the
Bowl's files through `station.json` "base" and writes its own layout, regions, forest, floor, build and views).

**The site**: the wetter green pocket on the south-west shore, a few km north-east of Mantis (px ~838,830): a diagonal shore with the
lake to the north-east (its banded shallows, the springs' plumes in them), a reed shore, four springs at the foot of the rise feeding
streams to the lake, savanna between, the pocket thinning to saltbush, saxaul and the reg in the south-east, the town's walled
gardens and houses in the south-west.

**The forest** (`57-biome-sedesert-forest.js`; Socotra's own wet woodland as the model): the **Mantis fig** (*Ficus vasta*: a fused,
buttressed grey bole, limbs running out level, a dark dome forty metres across, aerial roots, figs, beard lichen), **Socotran
frankincense** (*Boswellia*: papery bark, pinnate leaves; the resin the Izani merchant houses came for), the **cucumber tree**
(*Dendrosicyos*: a swollen trunk), the **Socotran pomegranate** (*Punica protopunica*), the **sterculia**; the kit's dragon's blood
trees in close groves; beard lichen (*Usnea*) on the forest's limbs. The floor (`67-biome-sedesert-pocket.js`): tall monsoon grass,
croton, kalanchoe, aloes, ferns at the springs. **The town's edge** (`88-host-build.js`): outlying mud-brick houses, a merchant
house's tower with its wind-catcher, a domed shrine, walled gardens (date groves in rows, fig gardens, kitchen beds), as hashed
records (core/rand), registered and drawn as one mesh.

**Left**: the town's own build (core/city; its look: Yuni's under the Izani merchants'); textures for the houses (vertex colours now);
the forest's fauna; a fig card (the library's `card.broadleaf` is a monstera bunch: the figs use the kit's procedural small-leaf map).

## 12. Scale-Model 5.1 Strandline Strata Binding (`2026-11-13`)
- **The Bowl Paleolake Benches (`evaporite-strand`):** Where Section 10's kaluts and raised western paleolake benches step down toward the hypersaline `WX` terminal floor around **Mantis** (5.1 px `1113, 1164`, the model's pin `1114, 1164`, legacy `841, 834`; the town's site, legacy `838, 830`, is 5.1 `1110, 1160`; corrected 2026-11-29 from legacy 4.23 pixels under this 5.1 heading), the recession rims and wave-cut salt terraces bind to `KSTRATA` **`evaporite-strand`** (`core/terrain/35-core-strata.js` — `0.4–1.5 m` crisp horizontal aragonite/tufa strandline steps, glittering selenite `gypsum` crusts, and high-albedo halite/borate salt-pan laminations), complementing `canyon` redbeds on the surrounding basin walls.
