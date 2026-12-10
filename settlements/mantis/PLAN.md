# Mantis: the Bowl's second city on its fresh lake, and the incense village in its hinterland, native Godot (plan, 2026-11-30)

The owner, 2026-11-30: *"Do the Mantis build and add an incense plantation village within its hinterlands."* The blueprint is
`openworld/catch-bowl/PLAN-BLUEPRINTS.md` section 4 (`blueprints/fig-mantis.png`); the site plan is `PLAN-SITES.md` section 4;
the census, the works and the trade are `core/region/data/bowl-tune.js`'s (`slw9dufqfs`, 15,000 people, `kind: 'city'`, a
ring of 9,000; `make` 70,000 kg of frankincense and 55,000 kg of resin a year beside its dates, figs, fish, shrimp, cloth and
tools; `trade.jabal.mantis`).

The same pipeline as Esper and Solta (`settlements/esper/PLAN.md`, `settlements/solta/PLAN.md`), **data once, Godot builds
and runs**: the ground baked in Python, the town laid on `core/city` and the village on `core/hamlet` in node, Godot building
everything from those records on Esper's site-aware modules. What Mantis adds is its own: three kits in one town by quarter,
a wall open to its lake, the walled gardens, the green pocket's woodland, and **Resinmonger Estates**, the incense village (named, and given to the Resinmongers, by the owner the same day: section 6).

## 1. What Mantis is

The Catch-Bowl's oasis town and its second city: the one green pocket on a hot-desert shore (1,553 mm of rain, a fresh lake
at its foot), an Iziz holding that grew under Yuni's influence and was then **taken over by Izani merchant houses**. Its
history is its three fabrics:

- **the old Dasri town** on the shore terrace round the souq, the lake margin's fishers and the walled gardens: the oasis and
  village register (`ds_vil_*`), with Jabal's tower-houses, souq rows and call tower where the town grew dense;
- **Yuni's layer** inside the Caravan Gate: the market hall, the baths, the bell tower, the smiths and the older merchant
  houses (`kits/yuni`);
- **the Izani merchant houses** on the high ground east-south-east: the three houses' seats, their towers, counting houses and
  resin stores, the shrine at the crown (`kits/iziz-vernacular`).

Its goods are **frankincense and resin** (the houses' tappers go out to the groves), **dates and figs** from the walled
gardens in the monsoon window, and the lake's fish and shrimp. It buys its salt from the Train of Jabal, which is the
grievance in the books (`BOWL_TUNE.rivals`).

## 2. The site (measured: `openworld/catch-bowl/tools/site_survey.py` and the ground bake)

| | |
|---|---|
| Pin | px **1113,1164**, **-978 m**, 1.81 atm, Am, 1,553 mm; warm month 34 °C, cold 22 °C, record 39 °C |
| The lake | fresh, level **-1,071 m**, 176 km². The model's cell west of the pin is water; the ground falls to that level **1,900 m west of the pin** |
| The slope | 4.6 % falling west under the town (-994 m at the Caravan Gate, -1,065 m at the strand): a street can climb it everywhere |
| The roads | the four highways meet **2 km east of the pin**: Yuni's (`yuni.mantis`) from the east and north-east, the three Izani roads south along px 1114 |
| The slopes | the ground climbs east to -862 m by 6.5 km (the blueprint's "+107 m rise 4.5 km ESE" is this slope's shoulder) |

**The frame.** Metres east (`x`) and south (`z`) of **the town's datum, px 1112.425,1164**, 1,150 m west of the pin, `y` up
in metres above sea level; Godot's `-Z` is north. The pin marks a 2 km cell; the town stands in that cell between the pin and
its lake, so the datum is where the town is: the souq is at (90, 60), the pin at (1,150, 0), the shore at about x -780.

**The blueprint at town scale.** The blueprint places its parts on the 2 km model, so its "quarter on the rise 4.5 km ESE"
and "gardens 3.5 km south" are cells, not distances. Here they keep their bearings and their order at the size a town of
15,000 has (1.46 km by 0.8 km): the lake margin on the strand, the old town above it, the gardens in the wall's southern
lobe, Yuni's quarter at the east gate, the Izani houses on the highest ground inside the wall, east-south-east.

## 3. Architecture

| Layer | Where | What |
|---|---|---|
| **Ground** | `settlements/mantis/tools/bake_ground.py` → `godot/data/mantis/ground.json`, `near.bin`, `mid.bin`, `near_wet.bin`, `mid_wet.bin` | near 4 m ±2,400 m (the town, the strand, the lake's edge), mid 32 m ±9,600 m (the highways' meeting, the slopes, the village and its groves); the model's heights bicubic, seeded relief eased under the town and the village's pad; the lake as the ground's own level set at -1,071 m, its bed cut 3 m under; four springs at the terrace's foot with their rills; the wet field; the model's highways, the gates' roads out to them and the village's lane |
| **Town** | `src/40-mn-town.js` (core/city, `KCITY.create`, `rand: 'krand'`), baked by `bake_mantis.js` → `godot/data/mantis/mantis-laid.json` | the lots (kit key, footprint, ry, people, district, role), the ways, the wall and its wings, the gates, the garden plots and lanes, the strand's boats and frames, the shrimp ponds, the woodland patches, the census |
| **Village** | `src/45-mn-incense.js` (core/hamlet, `KHAMLET.village`, the Dasri row's `incense` focus: `core/hamlet/ext/24-hamlet-dasri.js`) | Resinmonger Estates' two settlements (in the same `lots`, district `village`), their lanes, the factor and his weigh yard, the grove parcels and every tree, the yield, the factor's lane to the merchant quarter, the year's books; the crops read from `kits/crops` |
| **Kits** | `python tools/kit_pack.py --export-glb dasri iziz-vernacular yuni desert-nomads --out godot/data/kits` | the packed `.glb`s (gitignored: rebuilt by that command); `yuni.glb` is new to this branch's Godot builds |
| **Scene** | `godot/mantis.tscn`, `godot/mantis.gd` (extends `esper.gd`), `godot/mantis/mn_*.gd` | Esper's composition on Mantis's site: the sky at Mantis's pin and air, the ground, the kit buildings, the wall, the streets, the gardens (Esper's town module), then Mantis's own: the lake, the springs, the strand, the fig gardens, the woodland and the groves (the region's flora module) |
| **Tests** | `node settlements/mantis/test-mn-town.js`, `node core/hamlet/ext/test-hamlet-dasri.js`, `godot/tests/mantis_test.gd` (headless) | section 7 |

**Shared, changed for Mantis (each off by default, so Esper and Solta build as before; their tests rerun, section 10):**
- `godot/esper/es_town.gd`: `yuni` joins the list of kits a site's lots may name (loaded only when a lot names it).
- `godot/esper/es_ground.gdshader`: the `verdure` uniform (0 by default): the desert floor turned toward loam under grass.
- `core/hamlet/ext/24-hamlet-dasri.js`: a new opt-in row; no page lists it yet but Mantis's loader.

Everything else is Mantis's own, by extension: `mantis.gd` extends `esper.gd`, `mn_host.gd` extends `es_host.gd`,
`mn_flora.gd` extends `es_desert.gd` (its exclusion grid, rocks, stones and worker-thread rings; Mantis's plants).

## 4. The town (the layout's brief): 15,000

One `core/city` instance. The quarters are by place (`MN_TOWN.quarter`), each with **its own class tables**
(`old.poor`, `yuni.middle`, `izani.rich` ...), and the choosers (`rules.choosers`) draw a class of the quarter the frontage
stands in, so a quarter's houses and shops are its own kit's. Houses front the avenues and main streets shoulder to
shoulder, yards behind (no side-street lots or alleys: Esper's rule).

| District | Where (frame) | Fabric | People (blueprint) | Laid |
|---|---|---|---:|---:|
| **The old Dasri town** | round the souq, x -330..330, north of the gardens | `ds_vil_house_*`, `ds_vil_compound`, `ds_jabal_house_*`, souq rows, bakeries, weaver-dyers, kilns; civic: the resin khan (`ds_jabal_spice_khan`), the cistern-hammam, the call tower, wells, granaries, the salt store | 5,500 | 5,870 |
| **The lake margin** | x < -330, down to the strand | `ds_vil_*`; civic: two fish landings and the boatyard (`vern_fish_landing`, `vern_boatyard`), drying and salting sheds (`ds_vil_salt_shed`), net lofts | 2,000 | 2,262 |
| **Yuni's quarter** | x > 330 north of z 30, and the north-east corner | `mid_*`, `poor_*`, `rich_*`, `trade_*`; civic: the market hall, the baths, the bell tower, smiths and taverns; the two old Dasri serais | 2,500 | 2,296 |
| **The Izani merchant quarter** | x > 330 south of z 30: the highest ground inside the wall | `vern_house_*`, shops, workshops; civic: the three houses' seats (the Resinmongers' nearest the Izani Gate; Saltroda and Istberar, `tools/names/izani.py`), their towers, the counting houses, three resin stores, the market, the watch house, the shrine at the crown | 3,000 | 2,986 |
| **The walled gardens** | the wall's southern lobe: the keepers' row (z 150-262), then the plots | `ds_vil_*`; **205 plots** of 24 x 18 m in blocks of three by two with garden lanes between: 122 dates, 39 figs, 44 kitchen beds; wells and date stores | 2,000 | 1,750 |
| **Total** | | 1,340 buildings, 326 streets | **15,000** | **15,164** |

**The wall** runs round the town (69 runs, 8 towers) and is **open to the lake**: from each end of the gap a wing runs due
west down to the water (47 runs), so the lake is the wall there. **Gates**: the Caravan Gate (east, Yuni's highway;
`trade.jabal.mantis` comes in here), the Izani Gate (south-east, the three Izani roads; the incense lane comes in here), the
Shrimp Gate (north, the ponds and the north fields); the Lake Street ends on the strand.

**Outside the wall**: the strand's boats and drying frames, six shrimp ponds north on the shore, four springs with their
rills, and the woodland in four patches: **frankincense, dragon's blood and fig woodland on the south and south-east
slopes**, savanna to the north, palms and figs along the shore.

## 5. The stages

| Stage | What | Check |
|---|---|---|
| **M0 — data** | the ground bake; the town on core/city; the village on core/hamlet, its groves, yield, lane and books; the Dasri hamlet row | `test-mn-town.js`, `test-hamlet-dasri.js`; the bake's own checks |
| **M1 — the scene** | `mantis.tscn`: the sky, the ground, the kit buildings of three kits, the wall and its wings, the streets, the gardens, the lake, the springs, the strand, the woodland and the groves, the village in its hinterland; the walker, the host, CLI and `--shot-batch` | headless: every lot placed, the village drawn, the walker stands in the souq and in the village, 0 English `Label3D`; GPU shots |
| **M2 — the ground's works** | the terrace for Yuni's own serai (96 x 72 m: `trade_caravanserai` back in the civic list), garden terraces and their channels from the wells, the strand's docks on `core/water`, 3D grass on the verges, the shrimp ponds' bunds | headless: the serai's fall under 0.5 m; water never uphill |
| **M3 — the sim** | `mn_sim_layer.gd` on Esper's: households by district, the dawn fish market (05-10), the souq at the Caravan Gate, the gardens in the monsoon window, the tappers' rounds (the houses' org, `wary` of the Train), the midday rest; the village on the same sim: tapping by the day in the dry months, the sorting floors, the strings of eight camels down the lane every five days, grain back | headless: 15,000 on the books at the region's scale and the embodied share near the camera, 0 homeless, the ledger at 0.00000, the village's books as section 6's |
| **M4 — the raids** | BF-05's HQ in the silt east of the rise (`KCAMP.outlawCamp`, 8-20 km east, north of the highway): the incense strings and the caravans on Yuni's highway its marks; the village's watch post and bell | headless: a forced raid on a string, the take booked as stolen |
| **M5 — performance** | Esper's gate (draw calls < 2,500, primitives < 6 M, p95 < 16.7 ms) at the souq, over the town and in the village: a town of 1,340 buildings will want distance tiers the 210-building Esper did not (far quarters as merged LODs) | `mantis_perf.gd` on the RTX lane |

## 6. Resinmonger Estates, the incense village

**The owner, 2026-11-30**: *"name will be Resinmonger Estates, major holding of the resinmonger new izani merchant group.
add a merchant factor and expand the pop to 500-700. add frankincense to the crops kit"*. (The first draft's name, Jruf
al-Insans, and its holder, house Goldanda, are gone.)

**The name and the holder.** **Resinmonger Estates** is the name for records and the HUD; nothing puts English on a
building. It is the major holding of **the Resinmongers**, a **new Izani merchant group**, recorded among Mantis's Izani
merchant houses (`BOWL_TUNE.factions`, `mantishouses.houses`: id `resinmongers`, Izani *Rrezinmoñgarz* by
`tools/names/izani.py`), with their seat in the merchant quarter nearest the Izani Gate.

**Where.** On the dry slope **7.8 km south-east of the souq** (frame 5,550, 5,600; -862 m), where the ground climbs out of
the green pocket onto stonier ground with 1,224 mm of rain: the blueprint's "frankincense, dragon's blood" slopes. The
Izani highway passes 2.4 km west of it.

**Two settlements, one record.** `core/hamlet` lays no settlement over 500 people (`KHAMLET.POP_MAX`), so the estate is one
record of **620 people** dealt four parts to one (`spec.share`): **the estate village** (496), the factor's seat, and
**the upper hamlet** (124) a kilometre up the slope among the groves, 8.8 m higher, joined by a lane of 0.8 km.

**The factor.** The Resinmongers' man on the estate, a census role of one, at the head of the estate village. His
**house and counting room** is the one Iziz Vernacular building among the Dasri mudbrick: `vern_customs_house`, a
**stand-in** (a dwelling over a counting room is what the piece is; a proper factor's house is `PROPS-NEEDED.md` #47).
The **estate's three resin stores** (`ds_vil_granary`, the row's warehouses) stand beside it on the lane the strings load
on (the furthest 68 m off), and his **weigh yard**, an 18 x 13 m apron with the weigh beam (a native stand-in, #48),
lies 21 m from his door, clear of every building and lane. The lane to Mantis is his (`lane.owner`, `lane.factor`).

| | |
|---|---|
| People | **620** in 104 households (122 buildings): the estate village 496, the upper hamlet 124; 278 at work, 244 of them at the resin |
| Works | the village: 7 sorting floors (`ds_vil_shade_loggia`), 4 floor stores and the factor's 3 estate stores (`ds_vil_granary`), 6 carriers' compounds, 5 wells, a watch post, the call tower, the stalls and the cookhouse. The hamlet: a headman, its own watch post, call tower, stalls and cookhouse (core/hamlet gives every settlement its services), 3 carriers' compounds, 2 stores, 2 wells |
| Groves | **465 parcels** of 160 m (2.56 ha each, 1,190 ha) within 2.5 km of either settlement: 387 frankincense (121 resting this year, about one in three) and 78 myrrh on the stonier cells; **18,072 trees**, each seeded from a hash of its parcel |
| Tappers | **122**: every resin hand of the hamlet (41) and two in five of the village's (81; the rest sort, store and carry), 110 trees each: 10,361 frankincense and 3,101 myrrh trees tapped this year |
| Yield | **22,794 kg of frankincense** (2.2 kg a tree) and **4,031 kg of myrrh** (1.3 kg) a year: **32.6 % of Mantis's 70,000 kg** of frankincense: the major holding, not the whole trade |
| Season | the dry months, year days 250 to 140: it stops for the tune's monsoon (150-240), when the gardens want the hands |
| The lane | `lane.mn.estates`, the factor's: the village's lane 2.4 km down to the Izani highway, the highway north, the road in by **the Izani Gate**, to the nearest resin store of the merchant quarter: **8.3 km, 164 minutes**. A string of **12 pack camels** (1,800 kg) every five days: resin down; grain, salt, tea, tools and cloth back (114 t a year: the estate grows no grain; the first draft's string of 8 could not carry 620 people's bread) |
| Books | opening + tapped - carried - closing = 0 to the gram for both resins; the most ever waiting in store 526 kg against 36 t of room; every string's back-load fits |

**The crops are `kits/crops`' own.** Myrrh was there; **frankincense was added on 2026-11-30** (`20-crop-records.js`,
beside myrrh: a tree, `medicine`, also fuel and reagent, home `sedesert`). `MN_INCENSE` reads both records from the kit
(the loader runs the kit's core and records in place) and refuses to lay the estate on a crop the kit lacks; the copy
this file first carried is deleted. The tapping figures (kg a tree, trees a tapper, the rest year) are this build's.
What the kit change reached and what was rebuilt: section 10.

## 7. Checks

`node settlements/mantis/test-mn-town.js` (62, each check paired with negatives): no two lots overlap and none stands in a
street; every lot inside the wall, over the lake, on a fall of 2.5 m or less (Yuni's 96 m serai on the bare slope is the
negative); each quarter built of its own kit; the gates on their avenues and where the ground bake's roads begin (the Python
and node zone formulas agree); the wall open to the lake and both wings in the water; the plots clear of lots and streets;
the census within a twentieth of the tune and each district within a quarter of the blueprint; the estate's 620 people
dealt over two settlements (one of 620 is over core/hamlet's ceiling), its holder recorded in the tune, its buildings; the
factor (one, at the head of the village, in the one Vernacular building), his stores beside him, his weigh yard clear of
every building and lane; the groves (off the lanes and the highway, none on another), every tree in its parcel and 4 m
from the next, the yield the trees' own, the tappers' count, the share of the tune's make (a major holding: a fifth to
under a half), the factor's lane ending at a resin store of the Izani quarter, the books closing (forty kilos gone is
caught; the old string of eight camels is caught), the tapping season against the monsoon, the crops read from
`kits/crops` (an estate on a kit without frankincense is refused), the same records twice, the baked file fresh. `node core/hamlet/ext/test-hamlet-dasri.js` (11): the Dasri row.

## 8. Core adoption

| Module | Use |
|---|---|
| `core/city` (`KCITY`) | the town: one instance, `rand: 'krand'`, `index: {order: 'insertion'}`; the site's steps 0-5 here, steps 6-12 the defaults; quarters through `rules.choosers`, `rules.wealth`, `rules.vacant`, the civic `near` scorers; no bespoke street or lot pass |
| `core/hamlet` (`KHAMLET`) | the village: `KHAMLET.village` with the Dasri row (`ext/24-hamlet-dasri.js`, opt-in, new) and its `incense` focus |
| `core/rand` (`KRAND`, `KRand` in Godot) | every seed; a grove's trees from `KRAND.stream(KRAND.hash(child(seed, 'grove'), i, j))`; integer hashes elsewhere |
| `core/space` (`KSPACE`) | through core/city and core/hamlet |
| `core/region` (`BOWL_TUNE`) | the census, the make, the village diet, the monsoon window, read; the Resinmongers added as a named house on the `mantishouses` faction (a list on the row: still one faction on the books; `test-bowl.js` unchanged) |
| `kits/crops` | the frankincense and myrrh records, read in place (frankincense added to the kit 2026-11-30) |
| `kits/dasri`, `kits/yuni`, `kits/iziz-vernacular` | the three fabrics, through `kits/kits-manifest.json` in node and the packed `.glb`s in Godot |
| The region's Godot modules | `krator/catch_bowl_flora.gd` (the woodland, the groves and the fig gardens: its species, meshes and LOD buckets), `krator/catch_bowl_rocks.gd` (through Esper's desert module), `krator/sky.gd`, `krator/multikit_city.gd`, `krator/host_ui.gd`, the water shaders |
| Esper's site-aware modules | `esper/es_ground.gd`, `es_town.gd`, `es_host.gd`, `es_desert.gd`, `esper.gd`: Mantis runs on them as Solta does |

Rules kept: records in, nodes out (a builder draws a record); no English `Label3D`; no box NPCs (the Vernacular's baked
figures are stripped, Esper's rule); integer hashes only; water never uphill (the springs' rills fall to the lake; the
lake is a level sheet over ground cut under it).

## 9. Stand-ins and what is owed

- ~~**The Izani merchant tower with its wind-catcher** and **the domed shrine**~~: swapped 2026-12-10 for the Vernacular's own
  (`vern_merchant_tower`, the three houses' towers; `vern_shrine`, the crown), which replaced Yuni's `rich_tower_house` and
  `civic_sankore_spire` (`kits/iziz-vernacular/PLAN-DESERT.md` D4). The layout reflowed round the new footprints; the old
  town's vacant share went from 0.1 to 0.15 to keep the census on the tune (15,246; 1,474 lots). Not yet looked at in Godot.
- **The myrrh tree**: the region's flora has no Commiphora; drawn with `desert_ironwood` (a low thorny tree of the right
  habit). The **garden fig** is the region's `mantis_fig` at a garden tree's size.
- **The factor's house** (`vern_customs_house`) and **the weigh beam** (native timber): `PROPS-NEEDED.md` #47, #48.
- **Yuni's own serai** (`trade_caravanserai`): out until M2 cuts its terrace; two old Dasri serais stand in.
- **The green ground**: the region's ground layers are desert layers; Mantis's ground is tinted toward loam by a shader
  uniform until a savanna-loam layer exists (`core/materials/PROMPTS-NEEDED.md`).
- **Tapping scars, resin tears on trays, tappers' tools, boats and drying frames**: native stand-in geometry or none;
  `PROPS-NEEDED.md` lists them.
- **The lake's north end**: on the 2 km model the fresh lake at -1,071 m stands beside lower salt flats 10 km north; the
  lake's sheet is cut off at the model's lake cells, out of sight of the town.

## 10. Progress

**M0 done** (2026-11-30). The ground (`tools/bake_ground.py`, Esper's helpers imported): near 1201 x 1201 (-1,117 to
-938 m), mid 601 x 601; the datum at -1,035 m, the shore at x -780 on the datum's row, the village's pad at -862 m; the bake's checks (the
wall above the lake, the town's row under 9 %, every rill falling, the village's pad gentle and held by the mid grid);
the shore rolled into bays and points by a seeded field (the model's contour is ruled straight through its 2 km cells).
The town on core/city in 1.4 s: 1,340 buildings, 15,164 people, 326 streets, 205 plots, 1 lot dropped. The village on
core/hamlet with the new Dasri row: 327 people, 253 groves, 9,789 trees, 14.3 t of resin a year, the books closed.
`test-mn-town.js` 50/50, `test-hamlet-dasri.js` 11/11.

**M1 done** (2026-11-30). `godot/mantis.tscn` (`mantis.gd` extends `esper.gd`): Esper's ground, town and host modules
on Mantis's data, and Mantis's own:
- the town: 1,417 kit pieces placed (1,340 lots of three kits, 66 of the village, 3 gate-houses, 8 towers), none a
  massing box; the wall's 69 runs and its two wings to the water; 346 street strips; 205 plots and 732 date palms; the
  kits' lamps and doors; built headless in 38 s;
- `mantis/mn_works.gd`: the lake (one still sheet at -1,071 m over ground cut under it), 4 spring pools and their rills on
  the flow shader, 14 boats and 10 drying frames on the strand (native stand-ins), the village's own collision heightmap
  (the mid grid's is set 0.35 m under the drawn ground);
- `mantis/mn_flora.gd`: the 9,789 baked grove trees and 234 garden figs indexed and streamed within 1 km (hero mesh
  within 290 m), the woodland patches and the savanna between them, the understorey; none inside the wall but the figs,
  none in the lake, none on a village building; the stone fields kept out of the village and off its lane;
- `mantis/mn_host.gd`: the map framed on the egg and the strand, the lake painted;
- `godot/tests/mantis_test.gd`: **29/29 headless** (the walker 137 m up the Caravan Gate's avenue and on the village's
  green). Esper's test 53/53, Solta's 24/24, the bands' 21/21 after the shared changes.
- GPU shots on the RTX lane (1600 x 900, Vulkan Forward+), looked at: the town from over the lake, the merchant
  quarter with its towers and shrine, the souq, the strand and its boats, the gardens, inside the Caravan Gate, the
  town at night (the kits' lamps lit), the wall's wing, a spring and its rill, the lake margin, the village from its
  green and from above, the groves from above and from the ground. About 3,200-5,200 draw calls over the town: over
  Esper's gate, as section 5's M5 expects.

Seen in the shots and left for later stages: the gardens' figs and the woodland stop 1 km from the camera (M5's
distance tiers); the ground inside the town is the same loam as outside (M2: packed earth between the houses); the
boats stand on their keels with nothing under the bilge (the stand-in hull); Yuni's tower-houses read as blue-and-white
towers beside the Vernacular's roofs, which is the stand-in for the merchant towers showing. The minimap and the POI
menu were not opened in a shot (the shots hide the UI).

Next: M2 (the serai's terrace, the garden channels, the docks, the ponds), M3 (the sim), M4 (the raids), M5 (the gate).

**Revised for the owner's answers** (2026-11-30, section 6): the village is **Resinmonger Estates**, the Resinmongers'
major holding, 620 people in an estate village and an upper hamlet under a factor; frankincense is in `kits/crops`.
- Data: the ground bake gains the hamlet's pad and the lane up to it; `45-mn-incense.js` rewritten on `spec.share`;
  `test-mn-town.js` **62/62**; `test-hamlet-dasri.js` 11/11. `BOWL_TUNE`'s `mantishouses` faction carries the house by
  name: `core/region/tests/test-bowl.js` 37/37 with it.
- Godot: 1,473 kit pieces placed (the estate's 122 among them), a collision heightmap for each of the estate's two
  settlements, the weigh yard's apron and beam, the flora kept off both settlements and both lanes;
  `mantis_test.gd` **31/31 headless**. GPU shots on the RTX lane, looked at: the factor's house with the weigh yard and
  beam before it, the beam close, the estate village from above (the factor's red roof on the lane to the highway), the
  upper hamlet and its lane, both settlements with the lane between them. The estate's green from the ground was shot
  and not opened. Seen: the yard lies behind the stand-in house (its blank wall faces the apron: the proper piece has
  its weighing porch on that side), and the groves still stop 1 km from the camera.
- `kits/crops`: the record added beside myrrh; `kits/crops/tests/test-crops.js` passes, the kit's page rebuilt and
  `verify.py dist/crops.html --assert` passes. The record reaches 100 build commands (`tools/reach.py`); all 100 were run
  (99 built; `settlements/azure-dream` failed its page cap). **Kept: the kit's page and four builds** whose pages matched
  their sources before (`biomes/arcflow`, `compasshills`, `spiderlake`, `springhollows`: 21 pages, each differing from
  its old page by that one record; `PORT-BASELINE.json` updated for those 22 pages only). **Not kept: 32 builds** whose
  committed pages were already behind their sources on this branch, so their rebuilds carried unrelated changes: they
  were restored to their committed pages and are listed in `TODO.md`, "Ride along".
