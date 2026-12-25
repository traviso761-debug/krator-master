# Site plans for the Yuni Emirate's settlements (scope, 2026-12-15)

Travis asked (2026-12-15): "Can we scope site plans for all inbuilt Yuni settlements". Read here as: every settlement the
world data already gives to the Yuni Emirate (the scale model's pins, `openworld/populations-gemini.json`,
`openworld/east-abyss/data/region.json`, `tools/scale-model/model/src/60-settlements.js`), not new ones. This is a scope:
nothing is built. Each plan says the site's ground, its people, the layout engine, the kit tier, its districts and key
buildings, what to check, and what is open.

The rules every plan keeps: no black void doors or windows (every opening a door, shutter or pane: `kits/yuni/README.md`,
"Openings"); Gaudi work only on civic buildings; glass is a rich-only import in the basin (gut panes and shutters
elsewhere); placement on `core/rand`, `core/space`, `core/tags` before drawing; a builder draws a record; goods in drawn
containers (`godot/krator/CARGO.md`). Godot is canonical (owner, 2026-12-07), so every plan is a `[G data]` record set
(core/hamlet or core/city) that Godot reads and draws natively (`godot/krator/modhouse/kmod_draw.gd` for YMOD and YFMOD
houses; fixed ASSETs through `tools/kit_pack.py`).

## 0. The inventory

Probed on the 5.1 height grid (`tools/scale-model/smodel/page.py`, 1 px = 2 km): elevation at the pin, relief within
+-2 px and +-6 px, median slope within +-3 px.

| # | Site (id) | Px | Ground | Slope | People (pin; owner where marked) | Role | Has a layout today |
|---|---|---|---|---|---|---|---|
| 1 | **Yuni** (`ss0il0ejb7`) | 1263,1089 | 636 m, Cfa, 1.48 atm | 15 m/km | 10,000 (LORE) | capital, the Vault, the Guild | **yes**: `settlements/yuni` (its own radial pass; core/city PLAN: "Yuni stays as it is") |
| 2 | **Verge, lower city** (`sduqx62i09`) | 1268,949 | -1,685 m bench | 40 m/km | 8,000 both levels | customs, the scarp hoist | **yes**: `settlements/verge` on core/city |
| 3 | **Locus** (`sx4srhrf5g`) | 1267,1043 | -2,403 m, XA, 2.16 atm | 96 m/km | 2,650 (LORE) | the Geomancers' oil town | **yes**: `settlements/locus` (on-map pass, `PLAN-ONMAP.md`) |
| 4 | **Upsprings** (`supspring1`) | 1280,1106 | 1,185 m | 65 m/km | 380 (owner, 11-25) | where caravans muster and leave the valley | no |
| 5 | **Downback** (`sdownback1`) | 1250,1065 | -753 m, on the wall | 113 m/km | 420 (owner, 11-25) | relay on the Yuni-Locus highway | no |
| 6 | **Bissa** (`syuninrth1`) | 1268,994 | -1,887 m, delta | 8 m/km | 850 (pin) | Geomancer oil and coal patch | no |
| 7 | **Sista Riba** (`sr72acbono`) | 1311,982 | 1,048 m, Csa, 768 mm | 20 m/km | 600 | river-valley farm village | no |
| 8 | **Ranger HQ** (`sz85a8i5js`) | 1420,1242 | 1,982 m, Lake Vapora | 16 m/km | 500 (owner, 11-24) | the Stalker-watch fort | no (plan: `catch-bowl/PLAN-SITES.md` 10) |
| 9 | **Lasso** (no Yuni pin; Catch oasis) | 1083,1474 | 1,509 m | 75 m/km | ~100 | the Guild's and the Geomancers' compounds at the last water | no (plan: `catch-bowl/PLAN-SITES.md` 6) |
| 10 | **Spindle Fan** + the Weavers' Cradle farms (`sloomspindle01`) | 1561,1140 | 2,150 m, Cwb, 1.22 atm | 3 m/km | 300 | farm and spring outpost, base for the Loom | stand-ins only (`biomes/loom-chasms` station 1) |
| 11 | **Darling** (`sc3dsw9tjl`) | 1582,1341 | 2,026 m, Slabfields bench | 4 m/km | 2,000 (owner, 2026-12-22; was 700) | caravan relay of the mid-basin | no |
| 12 | **Ostrukh-on-Water** (`sostrukhyuni01`) | 1516,1471 | 1,988 m, Lake Ostrukh | 3 m/km | 300 | grain and fodder town, staging for the Siphon Pits, the Order's priory (HM-07) | edge only (`biomes/siphon-pits` station 14) |
| 13 | **Pit-Head 04 / Siphon Maar Works** (`sk9e4psl4b`) | 1687,1555 (one table: 1678,1542) | 2,277 m maar floor; 4,269 m at the other px | 69 / 208 m/km | 400 | the Siphon-Ropers' machine-wax works | no |

**Not in the list** (and why): Mantis is an Iziz holding now (it keeps `kits/yuni` as one of three fabrics, `catch-bowl`);
Quintagon is an uninhabited ruin (a salvage camp is only proposed); the Stalker Gate's waystations are fixture sets on a
trail, not sites (`catch-bowl/PLAN.md` 2a); White Loom Salt, the Sill's serai ward and a Quintagon salvage camp appear
only in `core/simulation/PROPOSAL-EAST-ABYSS-YUNI.md` and have no pin. Section 7 asks whether to add them.

## 1. Which kit tier draws what

| Tier | Pieces | Where |
|---|---|---|
| **City Yuni** | `kits/yuni` 56-59 (mid, poor, rich, civic ASSETs), `YMOD` modular houses (`yu_mod_poor/middle/rich`, 59m-59o), the caravanserai and market (56), the Order's chapter (`--chapters`, `KHALL.chapter`) | the valley and its roads: Upsprings, Downback, Sista Riba, Ranger HQ, Lasso's Guild compound |
| **Frontier Yuni** | `YFMOD` (`yu_fr_poor/middle/rich/civic`, 59f-59h), the basalt, rammed, turf and felt families, occupants farmer, herder, roper, outlaw, salt | the SE basin: Spindle Fan, Darling, Ostrukh-on-Water, Pit-Head 04 |
| **Geomancer** | `kits/locus` (`64-locus-*`: pumpjacks, tanks, stills, sheet-metal compounds) on Locus's frame; `kits/resources` oil and coal nodes | Bissa, Lasso's Geomancer compound, the Geomancer yard at Ostrukh |
| **Neighbours' fabric** | `kits/eastern-abyssal` (Tabisti), `kits/dasri` | a quarter at Downback and Sista Riba; Lasso's caravan halt |

**Layout engine by size.** core/hamlet (`KHAMLET.village`, at most 500 people) for Upsprings, Downback, Lasso, Spindle Fan,
Ostrukh-on-Water; its work camp (`spec.camp`) for Pit-Head 04 and Bissa; `KHAMLET.tradePost` for each serai. core/city for
the walled or larger ones: Ranger HQ and Darling (`KCITY.grid`, the walled irregular square) and Sista Riba
(`frontage-courts` along the river road). Downback's benches take core/city's `hillside` strategy.

## 2. Shared groundwork (S0, before any site)

1. **A city-Yuni hamlet row for towns on the roads**: `ext/21`'s row has foci `farming` and `ranch` only. Add `caravan`
   (serai, stables, farrier, water) and `relay` (inn, fodder store, toll) foci, and put the YMOD keys beside the fixed
   houses (as `ext/29` mixes ISMOD with the Islanders' kit).
2. **Frontier foci**: `ext/23` has `farming`, `ranch`, `salt`. Add `roper` (Pit-Head 04, the Loom crews) and `caravan`
   (Darling).
3. **The four frontier families into the Yuni and Locus palettes**: waits on the all-builds rebuild (Travis, 2026-12-10).
   Until then the basin's sites draw on the frontier page's fallbacks, which Godot's captured pack already carries.
4. **Pin hygiene** (section 7, Q4-Q6): one px for Pit-Head 04, Downback's ground, Ostrukh's move.
5. **Site records**: each site a `SITES.json` entry with `culture`, `reach_km` and `page: null` until it has one, so the
   open world marks it; `openworld/east-abyss` already lists Upsprings, Downback, Bissa, Sista Riba.

## 3. The valley and the road down (city Yuni)

### 3.1 Yuni (built)
No new plan: the city's radial pass, its gates, districts and farm belt are `settlements/yuni/NOTES.md`, and core/city's
plan leaves it as it is. Owed only on the open-world side: the city's footprint as a site on its pin, and the valley
floor round it, where the census puts a large rural population (qanat wadis, date-palm fans), drawn as farmsteads from
`ext/21`'s `farming` row along the Waita Riba between the walls and Upsprings.

### 3.2 Upsprings (380): the muster ground
- **Ground**: 1,185 m where the valley meets the Stalker Range; 65 m/km, so flat ground is searched (`KSITES.groundOk`).
- **Layout**: a spring head with a stone basin and runnels; the village on the fan below it; a big **muster yard** (the
  `tradePost` serai straddling the Stalker Gate road, a stall per beast) where trains wait for a Ranger escort; the
  outbound road leaves past the last house.
- **Districts**: the spring and the Order's well-house (civic, the one Gaudi piece); the serai and muster yard; the trades
  (farrier, harness, water-skin and cask makers, a chandler); houses, middling near the spring, poor down the fan.
- **Kit**: `trade_caravanserai`, `trade_shop_house`, YMOD middle and poor, `poor_compound`, a gate gun on a post at the
  muster yard (LORE 6.11: the Rangers' gate guns stand at important places).
- **Checks**: the yard's halt pitched outside the houses; every lane end on a way; the spring within 200 m of the yard.

### 3.3 Downback (420): the relay on the wall
- **Ground**: the pin stands at -753 m on a 113 m/km face, ~1,650 m above Locus's lake; its note says "south shore of
  Locus's salt lake". Q5 asks which. **Default: keep the pin** and make it the scarp relay it sits on: the highway's
  switchback stop halfway down, the way Verge has rest stops on its descent.
- **Layout** (`hillside`): two or three benches cut into the wall, joined by the highway's legs; the relay on the widest
  bench; houses stepped on terraces above it; a cistern fed by a seep. A toll and gate at each end of the village.
- **Kit**: city Yuni on the upper benches, a Tabisti quarter of `kits/eastern-abyssal` on the lower (the dense air and
  heat of the abyss start here); a Geomancer drum shed for oil going up.
- **Checks**: each building's stance (`KCITY.stance`), nothing on the road's legs, the road at its grade.

### 3.4 Sista Riba (600): the farm village on the river
- **Ground**: 1,048 m, Csa, 768 mm, 20 m/km; the best farmland in the Emirate's north (264 km2-eq).
- **Culture**: TRADE-SCOPE 2.5d (owner, 2026-11-12) makes it a Yuni farm village; the east-abyss cut's note (11-25) calls
  it a Tabisti village. Q3. **Default: Yuni landholders and a Tabisti tenant quarter.**
- **Layout** (`frontage-courts`): a single river road with courtyard lots both sides; orchards, olive and vine terraces on
  the valley sides; a mill on a leat; a threshing floor and granary at the downstream end; a ford or bridge.
- **Kit**: `mid_courtyard_house`, `mid_washed_house`, YMOD middle, `poor_compound`, `prop_granary_store`; the Tabisti
  quarter in `kits/eastern-abyssal`; civic: the Order's small chapter house.

### 3.5 Bissa (850): the Geomancers' patch
- **Ground**: -1,887 m on the Bruk Lona delta, flat (8 m/km), between Lower Verge and Locus.
- **Layout** (work camp): the oil field as `kits/resources` nodes with pumpjacks; a tank farm and a still on the bank; a
  coal drift and its tip; the workers' lines (Locus's houses) in rows off one street; a drum yard on the highway for the
  trucks; a fenced Geomancer compound (office, relief table, store).
- **Kit**: `kits/locus` throughout; Yuni houses only for the Emirate's tax man. Bissa is listed `culture: yuni` in the cut:
  Q9.

## 4. The forts and compounds (city Yuni)

### 4.1 Ranger HQ (500): the Stalker-watch
**Built 2026-12-15** as records on the Yuni kit's sites page (`kits/yuni --sites`, `extra/59s` YSITES): 70 pieces; the
west range became two barracks. Interiors built the same day (Travis: "build interiors"): the hall, barracks, store, smithy,
infirmary, commander's and officers' houses and family rows have furnished rooms (`extra/59u`-`59v`, `66`); then the six
towers and the gate got guard rooms and the hall became the mess and muster hall. Still owed: its own
ground on the map (flat here), the lake.
Follows `openworld/catch-bowl/PLAN-SITES.md` section 10 and `PLAN-SIM.md` 4a, which already fix its parts.
- **Ground**: 1,982 m on Lake Vapora's shore, 16 m/km, water 2 km off; the one habitable spot in the Stalker Range.
- **Layout** (`KCITY.grid`, a walled square on the valley's shoulder): one gate toward the Stalker Gate road; four corner
  towers and two more on the east and south walls (sightlines are the point of the place); a parade ground in the middle.
- **Districts**: the rangers' hall and the White-Blade Watch's armoury; the quartermaster's stores (food comes up the pass:
  big bounded granaries and a cistern); smithy, surgeon, charcoal store; the families' quarter along the inside of the
  wall; the bounty board at the gate; the salvage yard (Stalker hulls, harpoons, cells) inside the wall; outside it the
  caravan yard (`KWCAMPS` halt) where trains wait for an escort.
- **Kit**: city Yuni civic for the hall (the one Gaudi piece), YMOD middle for officers, poor for the families' rows,
  `prop_hangar` for the yard, gate guns on the gate and two towers. Timber is scarce at 1,982 m: masonry and earth.
- **Checks**: walled and gated toward the pass; each tower's line clear east and south (ray-marched, as `KCAMP.lookout`);
  the halt outside the wall; negative: a tower with the valley wall across its line fails.

### 4.2 Lasso (~100): two compounds at the last water
**Built 2026-12-15** on the same page: 60 pieces, with three oasis groves. Still owed: the fan-toe ground. The `dasri`
huts are four mud huts with a brush ramada in the Dasri manner, on the Yuni engine (kits/dasri is on another). Interiors built
the same day: the Guild's caravanserai and counting house, the Geomancers' survey house and workshop, the hired hands' huts.
`openworld/catch-bowl/PLAN-SITES.md` section 6: two keepers, two compounds, one well.
- **Ground**: 1,509 m on a fan's toe, 75 m/km: search for two flat shelves.
- **Layout**: the Guild's compound (city Yuni: a small serai, a counting house, a water store, a stable) and the
  Geomancers' (kits/locus: drum store, workshop, a ley-compass stone at the Eye-Stone `es_lasso_ford`), set apart by more
  than their own width; the shared well between them; a `dasri` row of huts for the hired hands; a halt in season.
- **Checks**: compounds apart, one well record, each on good ground.

## 5. The SE basin (frontier Yuni)

### 5.1 Spindle Fan and the Weavers' Cradle (300)
- **Ground**: 2,150 m, Cwb, 439 mm, flat (3 m/km) loess fan; Aina Bruk's spring 6 km west; copper and saltpeter near.
- **Roofs and walls**: loess, so rammed earth and banco, flat mud roofs, loess dugouts for the poor (Dec 9 rules).
- **Layout** (`yuni_frontier`, `farming` with a `roper` share): the spring outpost on the fan: a frontier waystation
  (civic, Gaudi) as the expedition base, with a rope store for the Loom's cable crews and a salt shed (White Loom salt
  comes in); a granary (civic); homesteads in a loose line along the irrigation leat; claims and dugouts at the edges;
  terraced fields, windbreak hedges and the few introduced trees.
- **The Cradle's farms**: `biomes/loom-chasms` station 1 already places a `KHAMLET` village of stand-ins on `ext/21`;
  switch it to `ext/23` so the farms are frontier homesteads (the owner's "frontier tier", 2026-12-09).

### 5.2 Darling (700): the walled caravan relay
**Superseded (owner, 2026-12-22):** Darling is the scrap town and the hub of the basin, 2,000 people, built between two pieces of the fallen
habitat Kyrene: `openworld/kyrene-fall/PLAN-DARLING.md`. The rest of this section is the earlier scope.
- **Ground**: 2,026 m on a flat basalt bench (4 m/km) of the Slabfields; the Siphon-Breach maar springs 15 km SE.
- **Roofs and walls**: basalt, so dry-stone basalt with sod and turf roofs.
- **Layout** (`KCITY.grid`): a basalt wall (the Slabfields' outlaws, `Ranjos`/`Bushis`, raid the road), two gates on the
  Ranger HQ to Ostrukh road; a serai yard inside the south gate; the frontier hall and waypost (civic) on the square; a
  granary; homesteads inside, claims and pens outside the wall; a cistern and the spring's leat.
- **Kit**: YFMOD (herder and farmer homesteads, a big house for the factor), frontier civic (waystation, hall, granary).

### 5.3 Ostrukh-on-Water (300): the lake town
- **Ground**: 1,988 m on Lake Ostrukh, flat at the pin; the geothermal polynya keeps the harbour open in winter; loess to the
  north-west.
- **Layout** (`yuni_frontier`, `farming`): terraces and qanats stepping down to the shore; a fodder and grain quay on the
  polynya; ghaunt-ox byres and a breaking yard; the Order's **priory** (HM-07, `KHALL.chapter` on `kits/yuni --chapters`,
  "Yuni earth on Xanadu terraces"); the staging yard for the Siphon Pits' trains; a Geomancer factor's yard.
- **Kit**: YFMOD homesteads and a rich big house (the agronomist), YMOD middle on the quay (older, more settled), frontier
  civic granary. The priory is the one piece the chapters page already plans.

### 5.4 Pit-Head 04 / Siphon Maar Works (400): the Ropers' works
- **Ground**: the 60-settlements pin is the maar floor (2,277 m, under a 4,269 m rim); the trade tables still carry the rim
  saddle (1678,1542). Q4. **Default: one site in two parts**: the camp and rendering works on the floor, the windlass
  gantries on the Arete Way rim above.
- **Layout** (work camp, `roper` focus): felt and canvas claims (frontier poor, felt family) round the rendering kettles;
  an ingot store bounded by its racks; a fodder and food store; the gantry foot with its hoist basket; on the rim, the
  windlass houses and a bothy.
- **Kit**: YFMOD poor and the frontier waystation; copper kettles and racks from `kits/catalog`.

## 6. Order of work (proposed)

| Step | What | Size |
|---|---|---|
| S0 | groundwork (section 2): hamlet foci, pin fixes, site records | small |
| S1 | Ranger HQ (fixed by its region plan already) | medium |
| S2 | Upsprings and Downback (the valley road) | medium: **built 2026-12-21** on the sites page (`kits/yuni --sites`, `YSITES.upsprings`, `downback`) |
| S3 | Spindle Fan and the Cradle (switch the stand-ins) | small: **built 2026-12-21** (`YSITES.spindleFan`; the Cradle's farms on ext/23) |
| S4 | Darling and Ostrukh-on-Water | medium: **built 2026-12-21** (`YSITES.darling`, `ostrukh`) |
| S5 | Sista Riba and Bissa | medium: **built 2026-12-21** (`YSITES.sistaRiba`, `bissa`; Bissa in the Geomancers' manner on the Yuni engine, not `kits/locus` yet) |
| S6 | Pit-Head 04 and Lasso | small: **built 2026-12-21** (`YSITES.pitHead`, the floor camp and the rim drawn side by side; Lasso was built in 4.2) |
| S7 | the Godot pass: each site's records exported and drawn natively; captured packs for YMOD and YFMOD exist | medium: **begun 2026-12-23** for the SE basin's sites (Spindle Fan, Ostrukh, Pit-Head) in `godot/se_basins_open.gd` (`openworld/se-basins/PLAN.md`, "Placed on the map"); the `yuni-sites` pack; rooms not yet entered in Godot |

Each step: `node` tests for its hamlet or city records (each check with a negative), verify on the page that draws it,
`tools/asbuilt` for interiors, and `port_baseline.py`.

## 7. Open questions (defaults in bold)

1. **Scope**: the three built cities get no new layout, only their open-world site and hinterland. **Yes.**
2. **Populations**: pins and the owner's numbers (Ranger HQ 500, Downback 420, Upsprings 380), not the sim proposal's larger
   ones; the extra rural people live off-screen. **Pins.**
3. **Sista Riba**: Yuni village, Tabisti village, or both? **Yuni landholders with a Tabisti quarter.**
4. **Pit-Head 04's px**: **one site, floor camp plus rim gantries; fix the trade tables to 1687,1555.**
5. **Downback**: keep it on the wall as a switchback relay, or move it to the lake shore? **Keep it on the wall.**
6. **Ostrukh's move** to 1520,1465 (sim proposal): **keep the pin** unless the shore needs it.
7. **Unpinned places** (Quintagon salvage camp, White Loom Salt, the Sill's serai ward): **list only until pinned.**
8. **Darling walled**: **yes** (the basin's outlaws).
9. **Bissa's culture**: the cut says `yuni`; it is a Geomancer patch. **Geomancer, on `kits/locus`.**
10. **Where to build them**: a sheet page of site plans on the Yuni kit (`kits/yuni --sites`) for the HTML side, or straight
    into Godot? **Godot first, with the records tested in node.**
