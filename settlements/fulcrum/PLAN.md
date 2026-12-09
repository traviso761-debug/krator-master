# Fulcrum: the city round the Forbidden City (scope)

*2026-12-08. A scope: nothing here is built. The owner asked for it: "scope the city of Fulcrum itself to build with a
hexagonal grid, making preferential use of the Eternian kit's hexagonal buildings, as the imperial capital and center of
the canal network", with a few kept Ancient buildings, a city rebuilt from severe destruction, districts of low-rise
skyscrapers for accessory government and the favoured human caste, quest hooks in the fabric, resident delegations, and
an embodied sim layer planned ahead. What the owner said is marked `[the owner, date]`; everything else was* proposed,
*and the owner ruled on its forks the same day (section 15).*

The centre is already scoped and built as a kit: the Sanctum (`kits/ancients/targets/sanctum`, its interiors
`PLAN-INTERIORS.md`) inside the Forbidden City (`kits/forbidden-city`). This plan starts at the Forbidden City's six
ramp feet (`FC.portals(plan)`) and goes outward.

## 0. What is ruled, and what this plan takes from it

| Ruling | Source | What the plan does with it |
|---|---|---|
| The capital stands round the arcology at scale model 5.1 px 409,621, beside the Līng-Mā, on rich iron and Cfa farmland | the owner, 2026-11-12 (`LORE.md` 6.19) | The site (section 2) |
| A hexagonal grid; the Eternian kit's hexagonal buildings first | the owner, 2026-12-08 | Sections 3 and 5 |
| The imperial capital and the centre of the canal network | the owner, 2026-12-08 | Section 4 |
| Much of the Ancient city was destroyed; more was torn down over the centuries for scrap; the core was unscathed. A few well-maintained Ancient buildings stand in the dense city | the owner, 2026-12-08 | Section 7 |
| A few districts hold low-rise skyscrapers and smaller buildings: accessory government and suites of the favoured human caste; new modular models may be wanted | the owner, 2026-12-08 | Sections 6 and 8 |
| Distinct and varied districts | the owner, 2026-12-08 | Section 6 |
| The Geomancers and the Seers keep **sealed** resident delegations | the owner, 2026-12-08 | Section 9. Amends the count in `core/region/ESPIONAGE-DIPLOMACY-SCOPE.md` (rulings 111 to 114): states still keep no embassy in Fulcrum; these two are orders the State buys from |
| The Order of Historians has **no house** in Fulcrum (its one tolerated chapterhouse is at Lux, HM-16), but it runs an **intelligence network** in the city | the owner, 2026-12-08 | Section 10. Supersedes the `et_historians_house` that `core/simulation/PROPOSAL-ETERNIANS.md` put in Fulcrum's ministry compounds |
| **75,000** people | the owner, 2026-12-08 | Section 6. Supersedes the proposal's 85,000 and its "concentric octagonal canal rings" (the rings are hexagons) |
| 5,000 Heirs in the State, each with a suite in the Sanctum by right, many living elsewhere | the owner, 2026-12-08 | 1,560 of them resident (the Sanctum plan); the rest are the city's absent landlords |

## 1. Core adoption

Written first, as `README.md` "CORE MODULES ARE NOT OPTIONAL" asks. The nearest finished builds are
`settlements/eternian-canal` (the Eternian kit on `core/city` with `KCANAL`) and `settlements/qiblai` (a planned city as
a new `core/city` grid, drawn in chunks); Fulcrum starts from them and from `tools/new_build/`.

| Module | What Fulcrum takes |
|---|---|
| `core/rand` | `KRAND`: every lot, comb and ward seeded from a hash of (world, ward, comb, lot, salt) |
| `core/tags` | every record registered before it is drawn: culture `eternian`, plus `ancient` (kept), `geomancer`, `seer`, `hayrant` |
| `core/city` | the layout. **A new grid, `KCITY.hex`** (section 3), beside `KCITY.squares`, `radial` and `grid`: plan, ground, steps, infill, as plain records (`[G data]`). `KCITY.multikit` for the wards of other kits. `KCITY.constructMesh` for the staked lots |
| `core/space`, `core/mask` | `KSPACE` for every overlap and reach query; `KMASK` for the raster. No new spatial hash, no `getImageData` |
| `core/world` | `WORLD.H` (the ground at 1:1), `ROADS` for the State highway's last kilometres, `BRIDGES`; the river from the region's data |
| `core/terrain` | the level pads of the wards and the cut of the canals (`CORE_TERRAIN`) |
| `core/water` | `WATER.flow` for the trunks and the river, `WATER.still` for basins and the moats, `WATER.rideAt` for craft |
| `kits/transit` | `KCANAL`: pounds, gauges (`canal_trunk` 20 m right of way, `canal_ward` 14 m, `canal_feeder` 10 m), lock flights, vessel poses; the Eternian craft (`et_canal_barge` 45 t, `et_tow_scow` 30 t, `et_inspection_launch`) |
| `core/engine`, `core/modhouse`, `core/hall` | the Eternian kit as `ETK` (`kits/eternian/kit_bundle.py`, `modular=True`); `ETMOD` for ordinary houses and the new towers; `KHALL` for guild halls, the bourse, the delegations' programmes and the kept shells (`KHALL.SHELLS`) |
| `kits/ancients` | the kept pass (`targets/kept/8aq5-kept-pass.js`) on Ancient builders, read in place |
| `kits/forbidden-city` | `FC.portals(plan)` as the join; the Forbidden City and the Sanctum as a baked far form on this page (section 13) |
| `kits/interiors`, `core/furnish`, `kits/catalog` | interiors by `ROOM` and `furnishRoom` from the Eternian catalog; drawn by distance in cells, as the Forbidden City's are (`FC.LOD`) |
| `core/groundcover` | `KGCOVER.fromCity`: grass only in courts, gardens and verges |
| `core/ruins` | `KRUINS.watch` on every stripped frame and ruin of the Scrapfields |
| `kits/construction` | `KCONS` on the staked lots of the outer belt |
| `kits/crops` | `CROPS.forBiome` for the market gardens and the courts' trees |
| `core/atmos`, `core/host`, `core/walk`, `core/drawn`, `core/lod`, `core/minimap`, `core/export` | sky, camera, the drawn-ground check, far forms, the map, the export |
| `core/simulation`, `core/sched`, `core/clock`, `core/region` | section 12. `KREGION` `40`-`49` already turn a city plan into sim places, nav and people |
| `tools/asbuilt` | an adapter for the page; a run per district before it is called done |

**Not taken:** `core/hamlet` and `core/camp` (the city is a `core/city` plan; the villages that feed it are the region's),
`core/coast`, `core/biome` beyond the sward and the trees `KGCOVER` binds.

**What the first ward's page takes so far (2026-12-08; `build.py` `CORE_TAKEN`):** `core/shader`, `core/rand`, `core/tags`, `core/space`,
`core/mask`, `core/drawn`, `core/sched`, `core/materials`, `core/furnish`, `core/water` (`WATER.still`), `core/atmos`,
`core/door`, `core/walk`, `core/export`, `core/host`, `core/engine`, `core/modhouse`, `core/city` (`KCITY.hex` only), `core/lod`,
`kits/transit` and `kits/interiors`. The Eternian kit is read in place on `core/engine`, as `settlements/eternian-canal`
reads it, not bundled as `ETK`: one page, one kit, no second copy of the engine. Owed from the table above: `core/world`,
`core/terrain`, `WATER.flow`, `core/hall`, `kits/ancients`, `kits/forbidden-city`, `core/groundcover`, `core/ruins`,
`kits/construction`, `kits/crops`, `core/minimap`, `core/simulation`, `core/region`, `tools/asbuilt`.

**`KCITY.hex` is a new file in `core/city`** (it adds a fragment and edits none), written with the owner's leave
[2026-12-08].

## 2. The site

- **Where.** Scale model px 409,621; ground about +44 m, 1.59 atm, 26°, 941 mm. The Līng-Mā (1,518 m³/s) drains the
  Mirror Sea (lake 102, +45.9 m) from the south-east and runs past the city to the north-west.
- **The model cannot say more.** One pixel is 2 km; the city inside its second ring canal is 3.4 km across. Which side
  of the core the river passes, and the fall of the ground, come from `tools/scale-model/extract_region.py` at 1:1
  (step F0). *Proposed until then:* the river passes on the south-west, 2.6 km from the centre at its nearest.
- **Two State canals already end here** (`tools/scale-model/edit_526_canals.py`): the **Līng-Kǒu Grand Outlet Canal**
  (`cn_et_lingkou`, 22 m, 45 t barges, six locks) arriving from the south-east, and the **Lower Līng-Mā Lateral**
  (`cn_et_lingma_lateral`) leaving west-north-west for Farport. The lake loop to Lux runs 119 barges.
- **The centre.** The Forbidden City is a hexagram: valleys at 520 m, tips at 900.7 m on the gate axes (north, south
  and the four diagonals), an outer moat of 56 m following the star, 139.6 ha inside the wall. Its ramps land 918 m out:
  22 m wide to the south (Petitions), 12 m on the four sides, 6 m and out only to the north (Ancestors).

## 3. The hexagonal grid

Four sizes of hexagon, each five or seven of the one below, each turned 30° from the one below. Two families of axes
run through the whole city: the six **gate axes** (the Forbidden City's gates) and, between them, the six **water axes**
(the star's valleys).

| Level | Size | Rule |
|---|---|---|
| **Lot** | pitch 12 m (a hexagon of radius 6.93 m, 124.7 m²) | One building. `et_hex_house` (radius 4.4 m) leaves 2.2 m all round, so the gaps between houses are the footways: a honeycomb of lanes 4.4 m wide |
| **Comb** (the block) | pitch 84 m = 7 lots | 37 lots in a hexagon of side 4: thirty-six buildings round one court lot. 75.5% of a comb's cell is lots; the rest is the street round it |
| **Ward** | pitch 420 m = 5 combs (15.28 ha) | 19 combs in a hexagon of side 3, with 16 m left all round for half a canal and a quay street. A ward is an island |
| **City** | the ring canals | A straight-sided hexagon of side *k* ward radii (242.5 m) holds exactly *k*² ward cells when *k* is odd, half-wards along its edges and all. *k* = 5, 7, 9 are the three Waters (section 4) |

What falls out of it:

- **The street is serrated.** A comb's edge is a row of lot corners, so the building line is a saw-tooth: every house on
  a street shows two faces to it, and each notch is a small triangular forecourt (a stall, a tree, a well, a shrine).
  The street is 8 m between lot points and 15 m at the notches.
- **Three-way junctions everywhere.** Lanes, streets and ward canals all meet in threes at 120°. Only the six Ways and
  the ring canals are straight for long.
- **Corners are places.** A comb leaves a 6 m triangle at each of its corners and a ward a 32 m triangle at each of its
  own: the first is a lamp and a well; the second is cut away for the basin where three canals meet.
- **The join with the Forbidden City is exact.** The First Water crosses each gate axis at 1,050 m, so each ramp foot
  (918 m) opens on a **gate square** 132 m deep before its bridge; the Water's corners stand on the water axes.
- **A hexagonal building first.** A lot takes a hexagonal piece wherever the kit has one for the use (section 5). A
  rectangular piece is allowed in three places: a row on a ring canal's or a trunk's quay, a hall that takes a comb
  whole, and a kept Ancient building.

Lineage, for the look of a decreed hexagonal rebuilding: Grammichele (rebuilt on a hexagon after the earthquake of
1693), the judges' plan of Detroit after the fire of 1805, and Lutyens's Delhi (an imperial capital on hexagons and
triangles with the officials' houses placed by rank).

**What the records came to** (`KCITY.hex.plan({id: 'fu'})`, 80 ms): 543 combs and 19,778 lots inside the Second Water
(the Belt 351 combs and 12,806 lots in 42 ward parts: a quay half-ward and a harbour half 7 combs each, a Way ward 16;
the Close 192 combs before its towers and gardens replace them), 315 strips where a canal or a Way cut a comb (the
ground for quay rows), 120 reaches meeting in 72 basins (three canals at each, six at the First Water's corners), 102
bridges, 48 landings. The Belt's 52,000 people on 351 combs is 148 a comb: it needs the `dense` grammar in the Petitions
and Brush sextants, which is what section 6 gives them.

**`KCITY.hex` (new, `core/city/hex/38-city-hex.js`, `[G data]`).** `KCITY.hex.plan(spec)` returns records:
`rings` (the Waters), `trunks`, `reaches` (every canal edge: gauge, pound, ends), `basins`, `wards` (cell, ring, sextant,
district, whole or half), `combs` (ward, grammar, use), `lots` (comb, slot, use, wealth), `ways` (avenue, street, lane,
quay), `bridges`, `landings`, `squares`. Then `.ground` and `.steps` as `KCITY.squares` has them, and the infill by
grammar (section 6). Stable ids throughout (`fu.w.<q>.<r>`, `fu.w.<q>.<r>.c<n>`, `...l<n>`), edits as deltas by id,
rules as plain functions, so it runs in Godot later as the rest of `core/city` must.

## 4. The canals

Fulcrum is one level pound with a lock at every way out: the hub the State's canals meet in.

| Water | Geometry | Gauge | Length |
|---|---|---|---|
| The Forbidden City's outer moat | follows the star (already built in the kit), +1.2 m over the plain behind its dike | not navigable | 6.2 km |
| **Close inlets** (6) | on the water axes from the First Water's corners in to a basin 970 m out, under the star's valleys | `canal_ward` | 1.5 km |
| **The First Water** | a straight hexagon, corners at 1,212 m on the water axes, crossing the gate axes at 1,050 m | `canal_trunk` | 7.3 km |
| **Trunks** (6) | straight on the water axes from the First Water's corners to the Second's, each widening to a harbour basin in the ward it splits | `canal_trunk` (the Grand Outlet at its own 22 m) | 2.9 km |
| **The Second Water** | a straight hexagon, corners at 1,697 m, crossing the gate axes at 1,470 m. The city's edge | `canal_trunk` | 10.2 km |
| **Ward canals** | every ward edge not already a ring or a trunk | `canal_ward` (7.6 m of water: two 3.6 m barges pass) | 14.5 km (60 reaches) |
| **The Third Water** | a straight hexagon, corners at 2,182 m: decreed and dug in parts, never finished | `canal_trunk` | 13.1 km decreed |

- **Water gates.** A trunk leaves through the Second Water's corner by a lock and a hexagonal lock fort (`et_fort`,
  `et_lock`, `et_customs_house`). The south-south-east gate takes the Grand Outlet from the Mirror Sea; the west gate
  the Lateral to Farport; the south-south-west gate a lock flight down to the river port. The other three end in the
  outer belt: the kiln staithes, the timber basin, the garden cut.
- **Through traffic keeps out of the middle.** A barge bound from the Mirror Sea to Farport rounds the Second Water's
  southern reaches; the First Water is the court's and the city's.
- **The water comes from the core.** The Forbidden City's moat is perched 1.2 m over the plain; it spills by six
  `et_spillway` steps into the close basins, so the city's water visibly descends from the Sanctum. A kept Ancient pump
  house on the river front lifts the makeup water (section 7).
- **Bridges.** One at the middle of every ward canal edge (`et_bridge`, air draft 2.6 m by the gauge), two on each Way
  (22 m wide on the Way of Petitions), one at each quay ward and each harbour: 102 in all.
- **Landings.** Every ward has one landing comb on its canal: two scow berths, a crane, a cart stand, the ward's
  granary, fuel yard and market hall (section 12 sizes them).
- **Records.** `KCANAL` pounds and reaches from `KCITY.hex`'s `reaches`; `core/city` has no canal records, and gains
  none: the hex grid hands `KCANAL` the lines.

## 5. The buildings: what fills a lot

| Use | Hexagonal piece (first choice) | When rectangular |
|---|---|---|
| Poor dwelling | `et_hex_hut` (radius 3 m) with a yard; `et_mod_poor` hex frames | never |
| Common dwelling | `et_hex_house` (radius 4.4 m, two storeys): the staple, about two lots in three; `et_mod_common` hex frames | `et_canal_row` on a quay |
| Dense dwelling | **the comb house** (new, section 8): three storeys, party walls, seven lots round a light court | never |
| Rich dwelling | `et_hex_villa` (24 m, walled garden) on a flower of seven lots | never |
| Food and drink | `et_tea_house`, the hexagonal bakehouse, brewhouse, inn and shophouse variants | never |
| Trades | `et_kiln` (12.4 m), the hexagonal smithy and weaver, `et_healer`; `KHALL.guild` for a guild's hall | a works that needs a long shed (`et_foundry`, `et_printer`, `et_machine`) |
| Store and market | `et_granary` (5 m), `et_warehouse` (7.5 m), `et_market_hall` (10 m); **the comb granary** (new) | never |
| Civic | `et_examination_hall`, `et_tube_station`, `et_registry`, `et_clock`; **the stack tower** (new) | `et_ministry` (27 × 22 × 46 m) on a comb of its own |
| Faith and the dead | `et_ancestor_gallery`, `et_withdrawal_house`, `et_mask_house`, `et_relic_hall` | as the kit has them |
| Defence | `et_fort`, `et_wall_tower`, `et_barracks`, `et_gate` | `et_wall` runs |
| Water | `et_canal`, `et_bridge`, `et_lock`, `et_quay`, `et_dock`, landings; **the canal fork** (new: three canals at 120° round a basin) | |

`ET_TRADES` covers 44 of Voth's census trades and carries 41 in buildings; the three not carried and any trade Fulcrum
adds get a row before F4. `etDims(DEFS)` gives `core/city` its `kit.dims`.

## 6. The districts

75,000 people [the owner, 2026-12-08], *split as proposed:*

| Part | Ground | People | Density |
|---|---|---|---|
| The core: the Sanctum and the Forbidden City | 175 ha with the moat | 4,400 living in (1,560 Heirs; 2,850 of the court) | |
| **The Close**: six grounds between the star and the First Water | 203 ha (33.8 ha each) | 13,600 | 67 /ha |
| **The Belt**: between the First and the Second Water | 367 ha (24 ward cells: 12 whole wards and 24 half-wards) | 52,000 | 142 /ha |
| **The Outer Belt**: beyond the Second Water | parts of 489 ha | 5,000 | |

The Forbidden City holds 12,593 by day and 2,847 by night (`FC.sizing`): about 9,700 people cross the six ramps each
morning and back each evening. The gate squares and the Ways are sized for that.

**Comb grammars.** A district is a mix of these, a height cap, a canal character and a dress. Variety comes from the
grammar, not from noise.

| Grammar | What stands on its 37 lots | People |
|---|---|---|
| `comb` | 30 houses and 6 huts round a court lot with a well and a tree | 180 |
| `dense` | three comb houses (seven lots each, a trefoil on alternate corners of the second ring: all a comb of 37 lots holds beside its middle lot), the court lot, fifteen single lots of shops, cells and yards. *First written as five comb houses and 320 people; five flowers do not pack* | 250 |
| `garden` | three villas on flowers of seven lots (the trefoil), or one on the middle flower; the lots between a shared garden | 30 |
| `yard` | one works on the centre flower, twelve shophouses on the rim with rooms over, yards between | 60 |
| `hall` | one building and its forecourt: a ministry, a hall, a market, a guild's house | 10 |
| `tower` | one tower on the middle flower, or three on the trefoil (section 8) | 100 to 350 |
| `row` | a quay row on the canal side, houses behind | 150 |
| `store` | a comb granary or warehouses on a crane quay | 20 |
| `sealed` | walled, one gate, a watch loft over it | by its programme |
| `frame` | a stripped Ancient frame with houses hung in it (section 8) | 260 |
| `void` | a garden, a pond, a memorial, a market garden, a staked and empty comb | 0 |

**A packing correction (2026-12-08, found when `KCITY.hex.infill`'s `blocks` was written).** A comb of 37 lots holds one
flower on its middle seven lots, or three on alternate corners of its second ring (a trefoil round the middle lot), never
five or seven: the rows for `dense`, `garden` and `tower` above are corrected to that. A dense comb is then about 250
people, not 320. The Belt's average of 148 a comb is still cleared where the Petitions and Brush are dense, but the
district sums below were made with the first figures and **are owed a recount** before the 75,000 is claimed.

**The Close** (inside the First Water; each ground lies between two of the Forbidden City's courts and has a basin on
its water axis):

| Ground | Character | Grammars | Height |
|---|---|---|---|
| **The Suites** (east, between Call and Household) | The quarter of the Favored, the Dutiful, the Preceptors: suite towers singly and in threes (a comb holds no more: section 6, the packing correction) over gardens and a basin promenade. The skyline of the city after the Sanctum | `tower`, `garden`, `void` | to 16 storeys |
| **The Offices** (south-south-east, between Household and Petitions) | Accessory government: bureau towers for what the six ministries cannot hold, the Canal Intendancy with its table model of the State's eight canals, the granary board, the customs court | `tower`, `hall` | to 12 storeys |
| **The Examination Close** (south-south-west, between Petitions and Brush) | The examination hall, a thousand candidates' cells in combs, and the Registry's stack towers: windowless shafts of paper with alabaster seams | `hall`, `dense`, `tower` | stacks to 10 storeys |
| **The Sealed Close** (west, between Brush and Wardens) | Strangers by leave: the two delegations, the Censorate's house, the bonded basin, the strangers' lodge (section 9) | `sealed`, `hall`, `store` | 3 storeys |
| **The Wardens' Close** (north-north-west, between Wardens and Ancestors) | Barracks, the drill ground, the arsenal, a kept Ancient station of the Watch | `hall`, `yard`, `void` | 3 storeys |
| **The Quiet Close** (north-north-east, between Ancestors and Call) | Withdrawal houses, an ancestor gallery, the mask house, a kept Ancient hospital, walled gardens. Heirs who will not live in the Sanctum live here unannounced | `garden`, `hall`, `void` | 2 storeys |

**The Belt** (six sextants, each one Way ward on its gate axis, four half-wards on the two Waters and a half of each
harbour ward beside it: 61 ha and about 8,700 people). Each takes its trade from the court behind its gate.

| Sextant | Character | What is seen only here |
|---|---|---|
| **Petitions** (south) | The densest wards. Inns and lodging houses for petitioners who wait weeks; scribes, proxies for hire, pawnshops, tea houses; the queue on the 22 m Way | `dense` combs; queue rails and shelters down the Way; proxies' masks hung out as shop signs |
| **Brush** (south-west) | The paper wards: mulberry yards, paper mills on the ward canals, printers, binders, ink makers, the pulping mill that takes the State's waste paper | drying lofts over every roof; canals run white below the mills |
| **Wardens** (north-west) | The iron wards: foundry, smiths, armourers, machine shops, the barge fitters; soot and noise; the Lateral's harbour | `yard` combs; tall stacks; iron plate underfoot |
| **Ancestors** (north) | The quiet wards: garden combs of the guild masters, stone carvers, mask makers, funerary trades; the 6 m Way the dead leave by | `garden` combs; no shop signs on the Way; closed-eyed heads on every gate post |
| **Call** (north-east) | The lantern wards: the electrified guilds (electrics, lathe shops, clock and tube fitters) round a kept Ancient substation; lit at night when the rest of the city is dark | street lamps on every comb corner; overhead wire on insulators; a tube station per ward |
| **Household** (south-east) | The provision wards: the State granaries on the Grand Outlet's harbour, the great market, bakers, brewers, weavers, the palace's purveyors | `store` combs; the comb granaries; the busiest quays |

**The Outer Belt** (not a ring of wards: six different edges):

| Edge | What it is |
|---|---|
| **The River Front** (south-west) | The lock flight down to the Līng-Mā, the river port, the barge yard (the State's ship timber comes down from Sheritu), the fish quay, the kept pump house |
| **The Timber Basin** (west) | Rafts and seasoning ponds, and the raftsmen's quarter in their own style (`kits/hayrant`, the State's conquered subjects), the one place in Fulcrum that is plainly not Eternian-built |
| **The Kiln Reach** (north-west) | Kilns, coal staithes, the brickfields: everything that smokes, below the city on the river |
| **The Ancestor Fields** (north) | The necropolis at the end of the Ancestors' Way, an avenue of closed-eyed heads, the stone yards |
| **The Staked Wards** (north-east) | Canals dug and lots staked for a city that was decreed larger than it is: market gardens on hexagonal beds, fed by the city's night soil, with a few combs building (`KCONS`) |
| **The Scrapfields** (east and south-east) | What is left of the Ancient city (section 7): stripped frames, flooded pits, the Frame Ward where the poor live inside one, and the Unbuilt Ward |

## 7. The Ancient city under it

Much of the Ancient city was destroyed; more was pulled down over the centuries for scrap; the core was unscathed
[the owner, 2026-12-08]. *Proposed, how the fabric shows it:*

1. **The plan is a decree.** One hand drew the hexagons over cleared ground, so the whole city is of one age and one
   idea. Guild date stones count from the Rebuilding.
2. **The Fill.** The city stands on 2.4 m of levelled rubble. Canal cuts show it in section in the quay walls: brick
   and stone above, a band of crushed Ancient material below.
3. **The kept buildings stand low.** Each of the few Ancient buildings sits at the old ground level, in a sunken
   forecourt with steps down from the street.
4. **They stand askew.** The Ancient city was a square grid on another bearing (*proposed* 11° east of north; F0 may
   find a better one in the region's ruin ground). Every kept building and every stripped frame shares that bearing, so
   the old city can be read through the new one. One Ancient street survives as a diagonal lane through four wards,
   **the Old Straight**.
5. **Scrap made the basins.** The six close basins and the harbour basins are the pits the great Ancient frames were
   dug out of. The State imports 4,716 t of scrap a year now; its own capital was mined out long ago.
6. **Spolia.** Ancient panels and sections reused in plinths, quay copings and lock gates, through the material
   library's Ancient sets.
7. **One ward was never built on.** The Unbuilt Ward: a comb-less hexagon of grass inside the Second Water. Why is not
   said (hook 3).
8. **The Scrapfields** are the last of it: frames stripped to the height a crane reaches, watched by `core/ruins`.

**The kept Ancient buildings** (eight; the kept pass on Ancient builders). *Proposed rule:* a building was kept only if
it does something the State cannot rebuild, so each has a job in the sim.

| Kept | Where | Its job |
|---|---|---|
| The Substation | Call sextant | Power to the lantern wards, off the Sanctum's busbar |
| The Tube Exchange | The Offices | The hub of the pneumatic network: every `et_tube_station` in the city hangs from it |
| The Pump House | The River Front | Holds the city pound's level |
| The Old Hospital | The Quiet Close | Medicine; the machines that still work |
| The Watch | The Wardens' Close | `KHALL.SHELLS` police station |
| The Reliquary | The Offices | `KHALL.SHELLS` laboratory: what is dug from the Fill comes here |
| The Deep Archive | The Examination Close | An Ancient library kept as the Registry's oldest stacks |
| The Transit Hall | Household sextant | An Ancient concourse kept as the great market's roof |

## 8. New models

The kit has no tower, no dense dwelling and no store larger than a 7.5 m warehouse. *Proposed additions*, each a
record on `core/modhouse` or `core/hall` in `kits/eternian/extra/`, hexagonal in plan, in the kit's dress (white lime
on a dark plinth, fluted bays in steel glazing carried past the roof, stepped heads, the mask over the door, the
oculus in the stepped crown).

| Model | Shape | Parts (one per slot) | Where |
|---|---|---|---|
| **Suite tower** (`et_tower_suite`, **built**) | a hexagonal shaft of radius 9 to 12 m, 9 to 16 storeys | podium (two storeys, arcade); suite storey (one suite, or three); setback; crown (stepped, lantern, roof garden); bridge (to a neighbour at a setback) | The Suites. A suite by rank, as the Heirs' are in the Sanctum: the higher floor is the higher grade |
| **Bureau tower** (`et_tower_bureau`, **built**) | two shafts and a link bar, 8 to 12 storeys | podium with a public hall; office storey (rooms off a ring corridor); record storey; crown with a clock or a tube head | The Offices |
| **Stack tower** (`et_tower_stack`, **built**) | a windowless shaft of radius 8 m, 8 to 10 storeys, alabaster seams | plinth with a reading room; stack storey; crown | The Examination Close. Its stock is paper by the tonne in drawn presses (section 12) |
| **Comb house** (`et_mod_comb`, **built**) | six dwellings round a light court on seven lots, three storeys, party walls | ground (shop or workroom); dwelling storey; roof (loft, drying rack, garden) | `dense` combs |
| **Comb granary** (`et_mod_granary`, **built**: seven bins; the nineteen owed) | seven or nineteen hexagonal bins of radius 5 m under one roof, a crane and a quay | bin; head house; crane bay | `store` combs. 2,100 t of grain in seven bins |
| **Frame house** (`et_mod_frame`) | a stripped Ancient frame (a kept builder's skeleton) with timber dwellings hung in its bays | bay dwelling; stair; walkway | The Frame Ward |
| **Canal fork** (`et_canal_fork`) | three canals meeting at 120° round a hexagonal basin, in the three gauges | arm; basin; corner stair | every ward corner |
| **Seal wall and seal gate** (`et_seal_wall`, `et_seal_gate`) | a comb's wall with one gate and a watch loft over it | run; corner; gate | `sealed` combs |
| **Lock fort** | `et_fort` over `et_lock` with `et_customs_house`: a composition, not a new piece | | the six water gates |

*Height cap, proposed:* no human roof stands higher than the Sanctum podium's parapet ("height is rank"); the number
is read from the Sanctum's records in F2, and the tallest suite tower is set a storey under it.

**Built so far (2026-12-08): the three towers.** They are one record engine of their own, `ETTOWER`
(`kits/eternian/extra/88t-et-tower-record.js`, on `KMODHOUSE.create`), not frames inside `ETMOD`: `ETMOD`'s 130 KB of records
and their digests stay as they were. `ETTOWER.house({seed, wealth: 'suite' | 'bureau' | 'stack', storeys})` gives the frame, the
slots and the floors as data (`floorsOf`: level, radius, use, suites, grade), and `H.need` the suites, people, desks and stack
area the census and the sim read. Measured on the kit's modular page: a 16-storey suite tower stands 59.7 m (20 suites, 113
people), a 12-storey bureau 44.1 m (312 desks), a 10-storey stack 34.5 m (1,400 m2 of presses).

**The parapet, read (2026-12-08), and a fork it opens.** `SANCTUM.DIM` (`kits/ancients/targets/sanctum/8ar0-sanctum-plan.js`):
the podium is six storeys of 5 m, its roof at `YP` = 30 m, its parapet boxes 1.2 and 1.32 m (`8ar3-sanctum-draw.js`,
`hexParapet`), so the parapet's top is 31.3 m over the Sanctum's ground, which is the Forbidden City's and the city's datum.
The stalk rises nine storeys from the podium's roof; the solid's underside is `YS0` = 75 m. Two rules agreed in the answers
disagree: "a storey under the Sanctum podium's parapet" caps a tower near 27 m (about seven storeys), and "9 to 16 storeys"
needs 34 to 60 m. *Fork, for the owner:* (a) the podium's parapet is the cap, and towers are five to seven storeys;
(b) the cap is the solid's underside (75 m): no human roof rises into the Heirs' solid, and towers keep 9 to 16 storeys;
(c) the parapet is the cap only within sight of the Sanctum (the Close), and the belt's towers keep 9 to 16. **Default
taken until the owner rules: (b)**, which is what the page draws now (the tallest tower 59.7 m, the old 62 m placeholder
under 75 m), so nothing moves. What the first cut leaves out is in `kits/eternian/KNOWN_ISSUES.md`: rooms inside a
floor, the ring corridor, the clock or tube head on a bureau's crown, the bridge joined to a neighbour.

## 9. The sealed delegations

Sealed [the owner, 2026-12-08]: each is a walled comb in the Sealed Close with one gate on a street and one water
stair on the bonded basin, a Censorate watch loft over both, and no member abroad in the city without a proxy.
`legation` records with `sealed: true` and the scope's `suspicion` meter (`ESPIONAGE-DIPLOMACY-SCOPE.md` section 1).

| | The Geomancers | The Seers |
|---|---|---|
| Why the State has them | Oil. Eternia has almost none and is the continent's largest buyer; the Geomancers' factor contracts the distillate (about 650 t a year through Palewharf) | Superconductors for the Sanctum's machines, and the forecast the State wants read to it and no one else |
| House | `civic_geomancer_chapterhouse` (48 × 42 × 27 m, `kits/locus`, bundled as Verge bundles it): a foreign building inside an Eternian wall | **New.** No Seers kit exists. *Proposed:* built by the State's masons to the Seers' rule, on Eternian hexagonal frames in a `seer` dress: bronze cramps, pegged timber, glass and stone, no iron. A needle tower (a hexagonal shaft with a slot roof) and a reckoning cell |
| People | 30: the factor, assayers, two diviners, clerks, tank men | 18: the needle's keepers, a reckoner, lay servants |
| What is stored | The bonded tanks: five of 40 m³ on the basin (160 t: a quarter's deliveries), dipped and sealed by the customs court | Superconductor in sealed cases; almost nothing by mass |
| The rule that shapes the ground | The tanks stand 30 m from any roof | **No iron within 60 m.** The house stands on an island in the close basin, the Needle Isle; watchers leave arms and keys at the bridge; the bridge is pegged timber |
| Friction built in | The State hires the diviners to say what lies under the Fill (hook 4) | Iron barges pass on the west trunk 400 m away; the Seers and the Order of Historians hate each other, and the Order watches this house (section 10) |

## 10. The Order's network

No house, no monk in a habit, no radio (the Censorate's arches at Lux and Veil catch emissions; in Fulcrum a
transmitter is a death sentence). *Proposed:* eleven cells, each a cover trade on a real lot, each knowing two others
at most; everything they learn leaves as paper on the Lux barges, three to five days to the chapterhouse (HM-16).
Records `{id, org: 'order', cover: <lot id>, role, reads, links}`, tagged `covert`, never drawn differently from their
neighbours.

| Cell | Cover and place | Role |
|---|---|---|
| The Sorter | The pulping mill, Brush: the State's waste paper is read before it is pulped | eye |
| The Copyist | A petition writer's stall on the Way of Petitions: every grievance in the State passes under one pen | eye |
| The Tea Master | A tea house facing the examination hall | ear |
| The Orderly | The Old Hospital, the Quiet Close | ear |
| The Night-Soil Man | The one trade that enters a sealed comb every morning | eye inside the Sealed Close |
| The Fitter | A tube station's maintenance man who knows a branch the Exchange lists as dead | dead drop |
| The Binder | A bookbinder, Brush: the cipher is in the stitching | press |
| The Bell Man | A ward clock house, Call: a late stroke is a signal | signal |
| The Skipper | A barge on the Lux run | courier |
| The Widow | A house on the Old Straight with a cellar that goes down into the Fill | safe house |
| The Surveyor | A clerk of the Canal Intendancy with access to the table model | the one who is placed highest, and known to one cell only |

The Censorate hunts it with the same meter (`network.suspicion`): an arrest cuts a link, and the records say which
cells go dark.

## 11. Quest hooks in the fabric

Each hook is a record `{id: 'quest:fulcrum_<slug>', anchor: <plan id>, giver, needs, state}`; `needs` is what the plan
must physically reserve, and a verify check asserts every anchor exists. All *proposed*.

| # | Hook | Anchor in the plan | What it needs built |
|---|---|---|---|
| 1 | **The Old Straight.** The cellars along the Ancient street join up under four wards; someone is using them | the diagonal lane; cellar rooms under 30 lots | cellars as `ROOM` records below the Fill |
| 2 | **The Low Door.** A kept building's forecourt has a door below the Fill line that no key on the ring opens | the Deep Archive's forecourt | a sealed door record and what is behind it |
| 3 | **The Unbuilt Ward.** Lights at night on ground nobody may build on | the void ward | a shaft under the grass |
| 4 | **What the diviners found.** The Geomancers were paid to dowse the Fill and reported nothing. They lied | the Sealed Close; a comb in Household | a buried Ancient thing under a granary |
| 5 | **Short measure.** The bonded tanks' dip and the customs book disagree | the bonded tanks | the sim: a real stock that can be short (section 12) |
| 6 | **Iron on the Needle Isle.** Someone is burying nails in the Seers' garden to spoil the needle | the Needle Isle | the 60 m cordon as a record; an iron count |
| 7 | **The Forecast.** A Seer wants a sealed forecast carried out of the Close, past the Censorate and past the Order | the Seers' house; the water stair | two ways out of a sealed comb |
| 8 | **The Petition.** Carry a village's petition from the queue to the Paper Floor; proxies sell places in the line | the Way of Petitions; the gate square | the queue as a sim place with slots |
| 9 | **The Wrong Face.** A minister's masked proxy is not the man who was hired | the mask house; a suite tower | a suite with two sets of belongings |
| 10 | **The Dead Line.** A canister arrives at a ward tube station from a branch that does not exist | a tube station; the Exchange | the tube network as a graph with one extra edge |
| 11 | **The Slow Clock.** A ward clock runs four minutes late, and the lock that opens by it lets one barge through unseen each night | a clock house in Call; a water gate | lock hours on `core/clock` |
| 12 | **The Barge that Stayed.** The lock books show a barge entering the city pound that never left | the lock forts; a harbour basin | the lock log; a hull moored where it should not be |
| 13 | **The Broken Seal.** A State granary's seal is whole and a bin is empty | a comb granary | bins as drawn containers the player can count |
| 14 | **The Suite on the Ninth Floor.** An Heir lives in a human tower under a human name | a suite tower in the Suites | one suite furnished from the Sanctum's catalog |
| 15 | **The Sorter's Page.** One sheet in the pulping mill's sacks should not exist, and three services want it | the pulping mill | the waste-paper run as a daily cart route |
| 16 | **The Frame Ward's Rent.** An absent Heir owns the frame; the tenants have found what its last unstripped floor holds | the Frame Ward | one sealed Ancient floor in a stripped frame |

Hooks 5, 11, 12 and 13 are read off the sim's own books, so they can also arise unscripted: a theft is a stock that
is short, and a quest is the audit.

## 12. The embodied sim, planned ahead

Nothing here is built by this plan. The point is that the layout carries what the sim will need, so the city is not
laid out twice. The rule is the repo's (`godot/krator/CARGO.md`): a good is a mass with a density, a store holds what
its drawn containers hold, `min(cap_kg, cap_m3 × density)`, and nothing is an infinite box.

**What the city eats** (*planning figures, to be replaced by `SIM`'s own tables in F7*):

| Flow | Per head per day | For 75,000 |
|---|---|---|
| Grain and rice | 0.55 kg | 41 t/day |
| Other food and drink | 0.65 kg | 49 t/day |
| Fuel (coal, charcoal) | 1.0 kg | 75 t/day |
| Trades' inputs, timber, building | | 60 t/day |
| The court and the Sanctum | | 10 t/day |
| **In** | 3.1 kg | **235 t/day** (86,000 t a year) |
| Night soil out to the gardens and farms | 1.1 kg | 82 t/day (the barges' return cargo) |
| Ash, rubbish, goods made | | 60 t/day |

**What moves it:**

| Leg | Carrier | Load | A day |
|---|---|---|---|
| The State's canals to a harbour ward | `et_canal_barge`, in strings with `et_tow_scow` | 45 t, 30 t | about 6 barges in, 4 out; 20 lock movements with empties |
| Harbour to a ward landing | `et_tow_scow` on the ward canals | 30 t | a ward takes 7 t and gives 3: one scow serves four wards; about 15 scows working |
| Landing to a lot | handcart, porter | 150 kg, 40 kg | about 45 cart trips a ward; no lot is more than 300 m from a landing of its ward |
| Inside the Forbidden City | by the four side ramps, from the close basins | | 10 t/day |

The trunks are nowhere near full; **storage and the last 300 m are what bind**, which is where an embodied sim is
worth watching.

**What holds it** (*proposed policy days, the same caveat*):

| Store | Holds | Sized for |
|---|---|---|
| Three comb granaries on the Grand Outlet's harbour | 2,100 t each (seven bins of 387 m³ at 780 kg/m³) | 150 days of grain for the city: the State reserve |
| A ward granary (`et_granary`) | 70 t in four bins | 58 days for a ward of 2,170; policy 14 |
| Coal staithes at the Kiln Reach; a fuel yard a ward | 2,250 t; 30 t | 30 days; 14 days |
| The bonded tanks | 160 t in five tanks | a quarter's distillate |
| A stack tower | paper by the press | the Registry's intake |

**What the layout carries for it, from the first record:**

1. Every lot has `use`, `beds`, `jobs` and `stores` (each store's capacity summed from the containers `kits/interiors`
   lays in it). `KREGION` `40`-`49` make the sim's places, nav and people from those.
2. The water is a graph: reaches (gauge, length, pound), basins, landings with a berth count, bridges with their air
   draft, locks with a cycle time. The land is a graph: ways with a width and a class (cart, handcart, foot).
3. Every ward reserves its landing comb: two berths, a crane spot, a stand for six carts, the granary, the fuel yard,
   the market hall, and a night-soil stair at the downstream corner.
4. Every canal fork has a basin a 16.5 m barge can turn in (radius 12 m on ward canals, 24 m on trunks).
5. One clock. Lock hours, shifts and the examination calendar are read from `core/clock`; the ward clock houses are
   its faces.
6. Ids are stable and the plan's edits are deltas by id, so a built lot, a burned comb or a new bridge is a save, not
   a relayout.

**Levels** (`77-sim-7-lod.js`): the whole city as records (75,000 people in households with a bed each, as Voth holds
53,000); each ward's books at the abstract level; the presented level, embodied, in **the player's comb and the six
round it** (about 1,270 people, 1.8 times Skywatch's 720), with every barge and scow in the city embodied (they are
few). The hand-over between levels keeps a zero residual.

**Checks the sim will be held to** (written now so the fabric can pass them): `beds cover the census` per comb;
`stores equal their containers`; `storage days` per good against policy; `every lot within 300 m of a landing`;
`no berth over its count`; `books balance over a week` at the abstract level; cart headway 4.8 m.

**Known trouble:** `PROPOSAL-ETERNIANS.md` runs Fulcrum at 250 people to an abstract actor, in scaled tonnes. An
embodied ward runs at 1:1 in kilograms. The two must reconcile at the ward's edge or the books will not close; F7
settles the unit before anything is tuned.

## 13. The page and its budgets

- **A city is data; a page draws part of it.** About 12,000 buildings (Voth 8,000; Jimjam 9,254 at 48 M triangles).
  The plan is cheap as records. Drawing is by ward: the ward is the chunk (420 m, as Qiblai's are 400 m), instanced by
  (piece, dress, turn) through the city host's three levels, with a baked far form per ward.
- **The Forbidden City and the Sanctum are a far form here** (a baked shell after `kits/metropolis`'s `KSHELL`), and
  the city is a far form on the Forbidden City's page; the six portals are the seam.
- **Interiors by distance in cells**, as the Forbidden City's (`FC.LOD`: 36 m cells, a big and small split, a build
  budget per tick). That pattern wants lifting into `core/lod` before a second build copies it (fork 9).
- **Budgets** (`BUDGETS.json`, set in F3 from one ward measured): a ward whole, a ward far, the page's cap of 16 MB.

## 14. Steps

| Step | What | Gate |
|---|---|---|
| **F0** | The site at 1:1: ground, river, the two State canals, the old city's bearing. The river's side settled | a site sheet; the city pound's level and the lock drops known |
| **F1** | `KCITY.hex` as records, and `core/city/hex/test-city-hex.js` (`tools/ktest.js`). **The records half is done** (2026-12-08): 28 checks. **The infill by grammar is done** (`KCITY.hex.infill` and `fillCheck`, `core/city/hex/39-city-hex-infill.js`, 24 checks). Owed: the steps that stamp the plan on a bound `KCITY` instance, and lot records for the strips | 49 cells inside the Second Water; no two lots overlap; no lot on a canal, a Way or the core; every ward a landing and a bridge; the six ramp feet met within 0.5 m; one plan, one hash |
| **F2** | The new models on the Eternian kit's sheet (section 8), interiors furnished, an as-built run each. **Done: the suite, bureau and stack towers (`ETTOWER`), the comb house (`ETCOMB`) and the comb granary (`ETGRAN`, seven bins).** Owed: the frame house, canal fork, seal wall and gate, the Seers' dress and needle | `kits/eternian` `verify.py --assert`; the height cap read and held |
| **F3** | One common ward drawn whole: combs, canal, forks, bridges, landing, interiors by distance. **The first ward is drawn** (2026-12-08; `README.md`): a quay ward of the Petitions, 149 buildings on 7 combs (two of them dense: six comb houses; a comb granary of 2,031 t by the landing), its waters, 4 bridges, a landing with two craft; `verify.py --assert` and `tests/test-fulcrum.js` pass. Owed before it is called done: interiors by distance (`FC.LOD` into `core/lod`), the strips, a textured ground on the site's `WORLD.H`, `BUDGETS.json`, the as-built run (`KNOWN_ISSUES.md`) | budgets set from it; `tools/asbuilt` clean |
| **F4** | The grammars: one comb of each on a district sheet, then one ward of each district | each district told apart in a plain render at 400 m |
| **F5** | The Close: the towers, the Sealed Close and both houses, the eight kept buildings in their sunken forecourts | the seal's two exits only; no iron in the cordon; every kept building on the old bearing |
| **F6** | The whole city by ward, the far forms, the Outer Belt, the views | `verify.py --assert`; nothing on a street, in water or across a ward's edge |
| **F7** | Sim records: census, households, beds, jobs, stores, the two graphs; a week at the abstract level | section 12's checks; the unit question settled |
| **F8** | The delegations, the network and the hooks as records | every hook's anchor exists; no cell knows more than two |
| **F9** | The export profile, and one ward embodied in Godot with its scows and carts | the Godot invariants (`godot/CLAUDE.md`) on one ward |
| **F10** | Its seat in the open world (`openworld/PLAN-SITES.md`) | |

## 15. Rulings

The owner ruled on this plan's forks on 2026-12-08 (thirty-nine questions; an answer of "agree" took the default).

| # | Ruled [the owner, 2026-12-08] |
|---|---|
| 1 | `KCITY.hex` is written in `core/city` |
| 2 | Order of work: the grid, the new models, then one ward |
| 3 | The measures stand: lot 12 m, comb 84 m, ward 420 m |
| 4 | Every ward edge is a canal: a ward is an island |
| 5 | No city wall: the Second Water, the lock forts and the customs are the boundary |
| 6 | The city was decreed larger than it was built: the Third Water dug in parts, lots staked, gardens on them |
| 7 | The river passes on the south-west (*tentative*, until F0) |
| 8 | 4,400 in the core, 13,600 in the Close, 52,000 in the Belt, 5,000 beyond |
| 9 | The favoured human caste: **the Favored, the Dutiful, the Preceptors** (recorded as given). **One caste under three names, not three grades** [the owner, 2026-12-08]: a suite's grade is its floor, not its name |
| 10 | Their suites are ranked by floor: the higher, the higher the grade |
| 11 | A few Heirs live in the city itself |
| 12 | The Hayrant raftsmen have a quarter at the Timber Basin in their own style |
| 13-18 | Six closes and six sextants; towers in the Suites, the Offices and the Examination Close only; 9 to 16 storeys, a storey under the Sanctum podium's parapet; the sextants' trades as section 6 has them; electricity in the Call sextant only; handcarts and porters in the wards, carts on the Ways only |
| 19 | The Cataclysm destroyed the Ancient city |
| 20-21 | The eight kept buildings, each kept for a job the State cannot rebuild |
| 22 | The Fill (2.4 m), the sunken forecourts, the old bearing |
| 23 | The Unbuilt Ward and the Frame Ward |
| 24 | The basins are the pits the Ancient frames were scrapped out of |
| 25 | Both delegations in the one Sealed Close, the Seers on an island in its basin |
| 26 | The Geomancers' house is their own chapterhouse behind an Eternian wall |
| 27 | The Seers' house is State-built to their rule |
| 28 | 30 Geomancers, 18 Seers |
| 29 | The Order's network: eleven cells, paper by barge to Lux, no radio |
| 30-39 | As the plan had them: the Censorate suspects the network and hunts it; all sixteen hooks, four of them able to arise from the books; the planning figures until the sim's tables replace them; seven combs and every vessel embodied; night soil as the return cargo; the unit question left to F7; `FC.LOD` lifted into `core/lod` before F3; the Forbidden City a far form on this page; the new models in `kits/eternian` |

Still open: the name of the favoured caste's three words (one caste or three grades); the river's side and the old
city's bearing, which F0 reads off the ground.
