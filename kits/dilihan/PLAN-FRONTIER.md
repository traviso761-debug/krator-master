# Dilihan/Jimjam frontier homesteads and Boatmurder: the plan (2026-12-09)

A frontier tier of Dilihan houses for the **north basin**: the drained dam-lake beds and the walking steppe north of Jimjam
(`biomes/nsemiarid`, overlays `biomes/dambasins` and `biomes/scablands`), both the west and the east bed. A second spec on
`core/modhouse` (`DLFMOD`) beside `DILMOD` (`extra/88p`-`88r`), as the Yuni frontier's `YFMOD` sits beside `YMOD`. It also
builds **Boatmurder**, the free town in a pile of boats. The pieces both north-basin frontier kits use (the hulk parts and
the material table) go in a new shared kit, `kits/north-basin`, which the highlander frontier kit reads too. This is a plan
only: no source, page or baseline changes until a step is taken (section 9). The owner's working copy is the doc
"Dilihan/Jimjam frontier homesteads: north basin kit proposal" (https://claude.ai/artifact/1dYgEN1zQ86TB2N5NGYMk6).

**The owner's decisions (2026-12-09).** The basin is the north basin, both beds. Hulks: 1 house in 2 on the strandlines,
1 in 10 elsewhere on the bed; no wooden hulks. One shared set of hulk parts for this kit and the highlander frontier kit,
in a new kit both read. The fire house lights from Jimjam's fire, carried upstream. Diatomite is added, its texture from
Meshy. Boatmurder is an anarchic free settlement of about 2,000, ruled by an elected "Admiral" who takes the title tongue in
cheek on a dry lakebed, and increasingly taken over by the Hull-Breakers, to many settlers' consternation. Everything else
as proposed: the settlers, brick vaults and domes, the occupants, the civic plans and the steps.

## 1. The idea

The beds give endless silt and marl, and the dense low air (about 1.45 to 1.6 atm) lets a clamp kiln fire brick on dung,
reed and poplar trimmings (LORE.md 6.14: in dense air a kiln burns hot on little fuel). Timber is short. So the frontier
builds as Jimjam's masons would with no timber: **mud-brick and clinker-brick vaults and domes laid without centring**, on a
cell grid one vault wide. Dilihan brings the courtyard, the zeer jars, the jali screen and the wind-catcher, which suit a
hot, windy steppe (BSh, 228 W/m2 of wind). Jimjam's white marble trim becomes **gypsum plaster** burnt from the beds' own
gypsum. The stranded steel lake boats (`biomes/dambasins/src/50-db-wrecks.js`: trawler, coaster, barge, tug, 18 to 82 m)
give plate, fittings and, now and then, a whole hull section to live in.

**Who settles (owner: as proposed).** Jimjam plot-takers (*hanḍu*), boat-breakers who cut steel from the hulks for Jimjam's
smiths (Jimjam's salvage frontier, LORE.md 6.14), and the younger sons of Dilihan's veterans taking plots as their fathers did.

## 2. Where it sits

**Ground, shared with the highlander frontier kit** (split agreed between the two plans, unconfirmed by the owner): this kit
takes the trough's east shore and the beds round Jimjam; the highlanders the west basin's south shore, the scablands coulees
and the uplands; they meet at the trough's west shore and the west remnant lake. Domes, vaults and whole-hull dwellings are
this kit's; the highlanders take only small hulk parts. Boatmurder (px 766,404 on the 5.1 map, 769 m, the west basin's
fast-drain band) is on the highlanders' side but drawn by this kit.

| File (new) | What | Tag |
|---|---|---|
| `kits/north-basin/materials.json` | the shared material table (section 4) | data |
| `kits/north-basin/src/40-nb-hulk-record.js` | `NBHULK`: the hulk parts as records and plain primitives (section 5) | `[G data]` |
| `kits/dilihan/extra/88s-dil-frontier-record.js` | `DLFMOD`: parts, menus by wealth, cell frames, style, rules, interior item, Boatmurder's frames | `[G data]` |
| `kits/dilihan/extra/88t-dil-frontier-plan.js` | `DLFPLAN`: a record laid out as plain primitives (vaults, domes, gypsum trim; later the bandit parts) | `[G data]` |
| `kits/dilihan/extra/88u-dil-frontier-houses.js` | the drawer: primitives to kit items, real doors; defs `dil_fr_poor`, `dil_fr_middle`, `dil_fr_rich` (`dil_fr_civic` in D3) | draw |
| `kits/dilihan/targets/frontier/` | the page's material binding (both packs), rows and tags | web, data |
| `kits/dilihan/tests/test-frontier*.js` | record, draw and interiors tests on `tools/ktest.js` | test |

- A page of its own: `python3 tools/build.py kits/dilihan --frontier` writes `dist/dilihan-frontier.html`, as `--halls` does.
  The sheet page is unchanged.
- `hullSection` reuses the wrecks' hull shape: `DBW` exports `hullOf` (one line in `biomes/dambasins/src/50-db-wrecks.js`),
  read in place, so a house's hull matches the wrecks on the bed.
- Wealth keys stay `poor` / `middle` / `rich`.

## 3. Snapping grid

The Yuni frontier's grid, so the frontier kits snap alike: a **0.6 m plan module**, a **0.3 m course**. Spans come from brick.

| Measure | Value | Why |
|---|---|---|
| Vault span | 2.4 / 3.0 / 3.6 m | a vault without centring stays under about 3.6 m (guess) |
| Dome span | 3.0 to 4.2 m; 4.8 m rich and civic, on squinches | Jimjam's domes scaled to mud |
| Poplar span | 2.4 / 3.0 m | short, crooked poles |
| Hull span | the hull's beam, 6 to 9 m | the hull carries itself |
| Storey | 2.7 m to the springing (poor), 3.0 m (middle, rich) | heat |
| Storeys | 1; 2 on rich, the tower and civic | vaulted floors are heavy |
| Wall | mud brick 0.6, fired 0.45, rubble footing 0.6, reed 0.12, plate 0.02 m | the shell insets rooms by it |
| Door | 0.8-0.9 x 1.9 m, arched or under a poplar lintel | |
| Window | slit 0.2 x 0.6 to 0.6 x 0.9 m; jali panels up to 0.9 x 1.2 m | heat and dust |

**Sockets.** `<cell>.<edge>.<n>` for openings, `<cell>.roof`, `<cell>.top.<n>`, `yard.<edge>.<n>`, `ann.<n>`, `cool.<n>`,
`dress.<n>`; a hull's ends are `hull.N` / `hull.S`, its roof `hull.roof`.

## 4. Materials

One north-basin table in `kits/north-basin/materials.json`, shared with the highlander frontier kit and named as its plan names
them. Dilihan's own brick and tile families (`dlBrick`, `dlBrickOchre`, `dlTile`, ...) stay in `kits/dilihan/materials.json`.

| Family | Used for | Library set |
|---|---|---|
| `adobe` | sun-dried mud brick and mud plaster: walls, vaults and domes of the poor | `brick.mud.coursed`, `earth.adobe`, `earth.banco` |
| `brick` | clamp-fired red (silt) and yellow (marl) brick: middle walls, arches, dome rings | `brick.red`, `brick.ochre` (Dilihan's `dlBrick*` on its pages) |
| `clinker` | over-fired, warped clamp brick: plinths, patches | `brick.dark` |
| `plaster` | gypsum plaster and alabaster: the white trim, sills, string courses, cast jali | `rock.gypsum.bedded`, `stone.alabaster`, `plaster` |
| `diatomite` | pale light blocks for walls and dugout fronts | `rock.diatomite` (**new, Meshy**) |
| `reed` | reed bundles and mats on poplar, screens, fences | `reed.bundle`, `reed.mat.woven`, `roof.thatch.reed` |
| `poplar` | lintels, short spans, pergolas | `bark.poplar.euphrates`, `wood.lash` |
| `salvage` | rusted hull plate, riveted and painted | `metal.rust.plate`, `metal.plate.riveted.painted`, `metal.painted.chipped` |
| `turf` | sod: `roof.turf` on roofs, cut sod-block walls (highlander soddies) | `roof.turf`, `wall.sod.blocks` (**new, Meshy**) |
| `basalt`, `rammed`, `wattle`, `felt`, `salt` | the highlander kit's families, in the same table | as its plan says |

Also used as they are: `timber` (imported Jimjam planks, middle and rich doors), `tarp` and `cloth` (`cloth.canvas.sail`,
`cloth.oilskin.tarred_seams`), `stone` and `rubbleK` (footings), zeer jars on `dlTile`, `earth.dung.stack`. Every hulk is
steel: no deck timber. **By site:** on the bed, mud brick and diatomite; on the strandlines, plate and clinker; on basalt
benches, rubble footings under brick; by the lakes, poplar and reed.

## 5. The shared hulk parts (`kits/north-basin`, `NBHULK`)

| Key | What | Who uses it |
|---|---|---|
| `hullSection` | a cut length (6 to 14 m) of trawler, tug or barge hull stood on its keel, ends walled with a door and a slit | this kit |
| `wheelhouse` | a wheelhouse set on a plinth as a room, windows kept or boarded | this kit |
| `plateLean` | a one-pitch roof of hull plate; a plate byre or shed | both |
| `plateLeaf`, `plateShutter` | a door leaf and a shutter cut from plate, on strap hinges | both |
| `plateFence`, `platePalisade` | plate on posts: a yard fence, a defensive palisade | both |
| `porthole`, `hatch` | a ship's scuttle as a window, a watertight door | both |
| `funnelChimney`, `boilerStove` | a funnel as a chimney, a ship's boiler as a stove | both |
| `gangway`, `crowsNest` | plank or ladder between decks, a lookout on a mast stump | Boatmurder |

Each part is a record (`NBHULK.PARTS[key]`: slot, tris, name) and a list of plain primitives (`NBHULK.part(key, {at, w, h,
d})`: boxes, drums, vaults, domes, jali, hips, wind-catchers, each with a family from section 4), which each kit's host
turns into meshes, so there is no separate draw file and a Godot importer can read the same list; a kit's spec names the
keys in its menus. A part may carry a painted hull name or number (`dress`).

## 6. Kit pieces (8 frames, 54 parts)

| Frame | Cells | Site | Wealth | Reads as |
|---|---|---|---|---|
| `vaultRow` | 1-4 barrel-vaulted cells in a row | bed | poor, middle | the plain frontier house |
| `domeCourt` | 3-6 domed and vaulted cells round a walled court, zeer jars, a cistern | bed, bench | middle, rich | Dilihan's courtyard house in mud, a Jimjam dome over the main room |
| `windTower` | 2-4 cells and a brick malqaf | east bed | middle, rich | the hot bed's house |
| `reedHouse` | 1-3 cells, mud walls, poplar and reed roofs | lake margins | poor | fishers and reed-cutters |
| `hulkStead` | a hull section or a wheelhouse, plus 0-3 brick cells | strandlines, bed | any | the hulk house |
| `claim` | 1 cell: tarp or plate on poplar, or a single vault | any | poor | a first shelter, a salvager's camp |
| `musterTower` | a 2-3 storey brick tower with vaulted floors, plus 1-3 low cells | bench, bed edge | middle, rich | a veteran's strongpoint; an outlaw's hold |
| `civic` | a fixed plan per building | any | civic | section 7 |

| Slot | Parts |
|---|---|
| wall body (6) | `mud`, `fired`, `bandedFired`, `clinker`, `reed`, `plate` |
| door (7) | `poplarLintel`, `brickArch`, `curtain`, `plateLeaf`, `hatch`, `barred`, `zaguan` (DILMOD, rich) |
| window (6) | `slit`, `jaliMud`, `jaliGypsum`, `porthole`, `plateShutter`, `louver` (DILMOD, rich) |
| roof (7) | `vault`, `dome`, `domeBanded`, `flatReed`, `plateLean`, `hullSection`, `tile` (DILMOD `roof_tile_hip`, rich) |
| roof top (7) | `vent`, `malqaf` (DILMOD, scaled), `funnelChimney`, `chimney`, `clusterChimney` (rich), `ladder`, `pennant` (veterans) |
| cooling (5) | `zeer`, `jaliYard`, `sail`, `cistern`, `windwell` (DILMOD, rich) |
| annex (6) | `leanTo`, `byre`, `granary`, `clamp`, `salvageYard`, `wheelhouse` |
| yard (5) | `mudWall`, `plateFence`, `reedFence`, `gate`, `pen` |
| dress (5) | `dungStack`, `gypsumBand`, `sunDisc`, `patch`, `rustVine` (the n semiarid kit's vine; guess) |

**Style axes:** `site` (bed, strand, bench, lake); `age` (claim, settled, old); `wear` (sound, patched, failing); `faction`
(`free` or `BF-01`, Boatmurder only, section 8).

## 7. Occupants and civic buildings

| Occupant | Where | Frames (weight) | Must have |
|---|---|---|---|
| farmer | springs and channels on the bed | vaultRow 4, domeCourt 3, reedHouse 1 | granary, cistern, pen |
| herder | the steppe off the bed | vaultRow 3, claim 3, domeCourt 1 | pen, yard wall |
| boat-breaker | the strandlines | hulkStead 5, claim 3, vaultRow 2 | salvageYard |
| fisher, reed-cutter | the remnant lakes' margins | reedHouse 5, hulkStead 2, vaultRow 2 | drying rack, boat drawn up |
| brick-burner | where clay and fuel meet | vaultRow 4, domeCourt 2 | clamp |
| veteran's family | benches, road crossings | musterTower 4, domeCourt 4 | barred door, cistern, pennant |
| outlaw | far strandlines | hulkStead 4, musterTower 3, claim 3 | barred door, no window under 1.8 m |

Hulks (owner): `hulkStead` is 1 house in 2 on the strandlines and 1 in 10 elsewhere on the bed; none off the bed. A plate
scrap or porthole in about 1 house in 3 within a day's walk of the bed (guess).

**Civic.** The **fire house**: a small banded-brick dome over a hearth lit from Jimjam's fire, carried upstream; every
frontier fire is lit from it; a gypsum sun disc over the door. The **muster hall**: a vaulted hall, a brick tower, orange
pennants and an Iziz shade sail. The **granary and clamp yard**: domed granaries round a common clamp. The **hulk hall**: a
whole barge hull on its keel, ends walled, a market or meeting hall in the larger villages by the beds (guess).

## 8. Boatmurder

An anarchic free settlement of about 2,000 in the pile of boats at the east breach's mouth, ruled by an elected Admiral who
takes the title tongue in cheek, and increasingly taken over by the **Hull-Breakers** (`BF-01`,
`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md`: rotten naval coats, ship ranks, a brass pass-token sold as "Dry-Dock Tonnage
Dues", hull scrap fenced, spirits run), to many settlers' consternation.

| Frame | What |
|---|---|
| `shipPile` | the town's core: the graveyard pile's hulks, holds and cabins as rooms, decks joined by gangways into streets on two or three levels |
| `admiralty` | the Admiral's hall in the biggest hulk: an assembly deck where the town votes, the Admiral's cabin, the pass-token office (civic) |
| `wreckCamp` | a Hull-Breaker outpost of 12 to 30: one or two hulks, claims and a toll gate on a road |
| settler frames | section 6's houses round the pile's edge and on the bed below |

Bandit parts (in `88t`, with `NBHULK`'s): `boardingNet`, `rampCut` (a door cut low in a hull), `gunPort`, `tollHouse` (a
wheelhouse at the gate), `still`, `cuttingShed`, `ensign`, `nameBoard`, `rankLamps`, `bellPost`.

- **The kit does not place hulks.** Boatmurder's hulks are `biomes/dambasins`' graveyard hulks (its `graveyard` station
  piles 13 in a notch); the town takes those records and fits rooms, gangways and parts into them on `core/sockets`, as the
  dam basins plan says.
- **Two peoples in one town.** Each house carries `faction`: `free` (mixed origins, Jimjam and Dilihan touches, painted hull
  names kept as house names) or `BF-01` (ensigns, rank lamps, palisades). A quarter's `breakerShare` (0 to 1, guess) sets how
  many have gone over: settlers' houses get new bars, shutters and yard walls against their neighbours; taken houses have
  ensigns over settler doors and settler dress half stripped. The scope doc's five-stage bandit lifecycle can drive it.
- **The naval joke** (guess): quarters called decks, the gate a "harbour" with a harbourmaster for caravans, a ship's bell
  for the assembly, the Admiral's coat a size too grand.

## 9. Rules, record, interiors

- no vault over 3.6 m, no dome over 4.2 m (4.8 m rich and civic, on squinches), no poplar span over 3.0 m;
- a vault or dome stands only on `mud`, `fired`, `bandedFired` or `clinker` walls;
- a `hullSection` sits on its keel on level ground, both ends walled, its keel within 0.3 m of the ground (nothing floats);
- hulk parts only with `nearBed`; at most one `hullSection` and one `wheelhouse` a house;
- fired brick on middle and above, or as a door arch; `tile` and `louver` only on rich;
- every house has a fuel stack, a zeer or a cistern, and a yard wall on its windward side;
- outlaw and `BF-01` houses have no window under 1.8 m; veterans' houses have a barred door;
- in Boatmurder, every room inside a hull or a cell, every gangway joining two decks;
- caps (guess; measured in D1): poor 4,000, middle 8,000, rich 16,000, civic 22,000 triangles.

```js
DLFMOD.house({id:'df-5120', world:0, wealth:'poor', seed:5120, occupant:'breaker', site:'strand', nearBed:true}) ->
{id:'df-5120', wealth:'poor', seed:5120, lot:{w:16,d:12},
 frame:{kind:'hulkStead', module:.6, hull:{kind:'trawler', len:9.6, beam:7.2, depth:4.6, cut:[.38,.62]},
   cells:[{id:'c0', x:-6.6, z:0, len:3.0, span:3.0, h:2.7, wall:'mud', use:'hearth'}]},
 style:{site:'strand', age:'settled', wear:'patched', faction:'free', occupant:'breaker'},
 slots:{'hull.N':'plateLeaf', 'hull.S':'curtain', 'hull.roof':'hullSection', 'c0.S.0':'poplarLintel', 'c0.W.0':'porthole',
        'c0.roof':'vault', 'c0.top.0':'funnelChimney', 'ann.0':'salvageYard', 'yard.W.0':'plateFence', 'cool.0':'zeer',
        'dress.0':'dungStack', 'dress.1':'patch'},
 need:{front:1.2}, tris:3100}
```

The record's key and hash take `occupant`, `site`, `nearBed` and `faction`. **Interiors:** `DLFMOD.interior(H)`, a
kits/interiors item keyed `dil_fr_<wealth>@<seed>`, one body per cell inset by its wall, a door at every door slot, culture
`dilihan-frontier`, `residence: true`; a hull section is one room on a floor laid flat at the bilge. Furniture from the
catalog's generic and Iziz pieces, and likely a frontier set of 12 to 15 (a ship's bunk, a cut-down chart table, a plate
stove, zeer stands). The kit has interiors, so `tools/asbuilt` runs on its page before it is called done (CLAUDE.md).

## 10. Steps

**D1 as built (2026-12-10).** The planner is engine-neutral: `88t` (`DLFPLAN.plan(H)`) lays a record out as `NBHULK.P`
primitives in its lot's frame (the lot centred, +z the front) and `88u` only turns primitives into kit items, so there is
no `NBHULK_DRAW` file. The record's lot gained an annex strip 3.6 m wide on the east and a least depth of 7.2 m (the
annexes and the pen stack there, back to front; `DLFMOD.ANNEX`). The cells are solid masses until D3. A hulk stead draws
`NBHULK`'s stand-in hull (a plated block on its keel) until D2. Door leaves are real doors (core/door through `IZDOOR`), shut
and locked. The north-basin families are a second pack, `northbasin`, on the frontier page only; `88u` makes `MAT.nb*` keys
and `targets/frontier/88y` binds them by alias, so the kit's other pages are unchanged. Planned triangles over 3,000 seeds a
wealth: poor 2,444, middle 3,796, rich 4,236, well under the caps. The diatomite and sod-block sets are not generated yet
(no Meshy connector in a cloud session; `PROMPTS-NEEDED.md` sections 98 and 99): both families are optional in
`materials.json` and nothing draws them yet. The page: `python3 tools/build.py kits/dilihan --frontier`, then
`python3 kits/dilihan/verify.py kits/dilihan/dist/dilihan-frontier.html --assert` (passed on SwiftShader; a GPU lane pass is
D3's).

**D2 as built (2026-12-10).** `DBW` (`biomes/dambasins/src/50-db-wrecks.js`) exports `hullOf`; the frontier page reads that
file in place. `NBHULK` gained two primitives, `hullCut` (stations t0..t1 of a wreck's hull, stretched to the cut's length)
and `hullCap` (the section at one station, a flat wall), and `hullSection` is a cut on its keel (basalt chocks when the keel
stands clear) with both ends walled in mud brick (fired brick on the rich). A door cut in the plating stands 1 m up, above
the bilge's turn, with timber steps; the rust vine climbs the west end. Rows: hulk steads on the strandline, reed houses by
the lake. The dam basins' three pages and the highline station were rebuilt (byte changes only from the export) and
verified; the east page's `leaf-stems` failure is on `main` already (the committed page fails it the same way).

**D3 as built (2026-12-10).** Every room has its own door (rule `a door to every room` replaced `one door`): each cell of a
row opens onto the yard, each wing cell of a dome court onto the court (`cell.face`), the door cell's door is the front door.
The muster tower is a domed 4.2 m cell (room inside for a ladder) beside cells vaulted at 3.6. `DLFMOD.interior(H)` (and so
`H.interior`) is a kits/interiors item keyed `dil_fr_<wealth>@<seed>`: one body per cell (a level per storey) and the hull as
one room floored 1 m up; `tests/test-frontier-interiors.js` instantiates it through kits/interiors in node and finds every
room reached. `DLFMOD.civic(kind, seed)` makes the four civic buildings (`fireHouse`, `musterHall`, `granaryYard`,
`hulkHall`) as fixed plans on the rich menu; def `dil_fr_civic`. Rows: wind and muster towers, the civic buildings.
**Not yet:** the page draws the houses solid, so the interiors are not on the page, `tools/asbuilt` has nothing to read and
the build does not join `ASBUILT_NIGHTLY`; a hollow drawing (walls cut round the planned doors, `KDOORCUT`) is the next step
for interiors on the page. A GPU-lane `verify.py --assert` and the owner's look at a shot a row are still owed.

**D4 as built (2026-12-10).** `core/hamlet/ext/25-hamlet-dilihan-frontier.js` (`[G data]`, opt-in) adds the row
`dilihan_frontier`: houses `dil_fr_poor`, `dil_fr_middle`, `dil_fr_rich` (head), services all `dil_fr_civic`; foci farming,
ranch, fishing and the row's own `breaking` (boat-breakers on a strandline) and `brick` (brick-burners). `KHAMLET.DLF.house(rec,
spec)` gives a placed record's DLFMOD options (the seed a hash of world, village and index; occupant and site from the focus; a
village's head a veteran one time in three; a civic record's building from its service: fire house, muster hall, hulk hall,
granary yard), and `KHAMLET.DLF.pick(DLFMOD, rec, spec)` the house, the first of its seeds whose lot fits the box.
`core/hamlet/ext/test-hamlet-dilihan-frontier.js`: five foci lay villages, all 222 records draw valid houses inside their
boxes, the breakers' village has its hulk steads and hulk hall, the same village draws the same houses twice. No page takes the
row yet (a north-basin region page would, as `openworld/isle-demo` takes the others).

**D5 as built (2026-12-10).** The record carries `faction` (free or `BF-01`) and `breakerShare`, and ten bandit parts
(`rampCut`, `gunPort`, `platePalisade`, `tollHouse`, `still`, `cuttingShed`, `boardingNet`, `ensign`, `rankLamps`, plus the free
settlers' `nameBoard` and `bellPost`), allowed only on a Hull-Breaker house (the wreck camp's toll house excepted) and the hull
parts only on a hull. `extra/88v-dil-boatmurder.js` (`DLFBM`, `[G data]`) fits the town into a pile of hulk records: rooms in
the holds level over level and shacks on the decks, each deck a quarter with its breakerShare, gangways (a spanning tree plus
every gap under 6 m), the admiralty on the biggest hulk (assembly, the Admiral's cabin, the pass-token office, the bell), the
gate ramp, and a ring of settler houses round the pile; `DLFBM.check` proves rooms in their hulls, gangways on decks, every hulk
reached from the gate, no house on another or on the pile. `wreckCamp(seed)` is one or two outlaw hulk steads and two to four
claims, 12 to 30 Hull-Breakers, with a toll house. `planTown` and `planCamp` give the primitives; `88u` draws them as defs
`dil_fr_boatmurder` and `dil_fr_wreckcamp`, two new rows on the page, and `verify.py` checks them (`boatmurder-town`).
`tests/test-boatmurder.js`.

**Known issues pass (2026-12-10, Travis: "implement known issues pass and interior implementation").** Boatmurder holds about
2,000: with no pile given, the breakers' yard grows by four hulks until the census reaches it (1,900 to 2,200 over 40 seeds;
34 to 42 hulks). The yard stands at the head of a boat graveyard (Travis: "use the dambasins hulks to design a boat
graveyard"): `kits/north-basin/src/42-nb-graveyard.js` (`NBGRAVE`, `[G data]`) lays the dam basins' wrecks (DBW records:
trawler, coaster, barge, tug; whole, snapped, in pieces, half sunk) on six strandlines, the oldest the most broken, and along a
dredged channel to the old water, clear of the town; the page draws them with `DBW.draw`. The interiors are drawn: every
house, tower and civic building on the sheet is hollow (88t `{hollow}`: cells walled round their rooms, the hull's plating cut
at its door, a floor and ceiling in the hold), its storeys and ladders drawn by 69e and its rooms furnished by 95i; every
planned door is cut (`KDOORCUT`, 120 of 120); `tools/asbuilt` reads the page (`asbuilt/REVIEW.md`, in the nightly). Still
solid: Boatmurder's settler houses and the wreck camps (their rooms are records), and the hold rooms are openings in the
plating, not walked rooms.

| Step | What | Done when |
|---|---|---|
| D0 | `88s` record; `tests/test-frontier.js` (`T.neg`: a dome on reed walls, a 4.8 m vault, a hull off the bed) | every rule holds over 10,000 seeds a wealth |
| D1 | `kits/north-basin` (materials table, `NBHULK` records); the diatomite and sod-block sets from Meshy; `88t`, `88u` for `vaultRow`, `domeCourt`, `claim`; the `--frontier` page; headless draw test | 24 seeds a wealth draw, under the caps |
| D2 | `hulkStead` and `NBHULK_DRAW` (`DBW` exports `hullOf`; `biomes/dambasins` rebuilt and verified); `reedHouse` | keels on the ground; the dam basins page changed only by the export |
| D3 | `windTower`, `musterTower`, the four civic plans; interiors, `tests/test-frontier-interiors.js`, `tools/asbuilt`; `verify.py --assert` on a GPU lane | every door into a room, every room reached; the owner looks at one shot a row |
| D4 | a hamlet extension (`core/hamlet/ext/2x-hamlet-dilihan.js`) so north-basin villages draw `dil_fr_*` by lot, occupant and site | a lot draws the same house build after build |
| D5 | Boatmurder: `shipPile`, `admiralty`, `wreckCamp`, the bandit parts, `faction` and `breakerShare`, fitted to the graveyard hulks on `core/sockets`; a Boatmurder view on the frontier page | every room in a hull or cell, every gangway joins two decks, nothing floats |

D1 changes only the Dilihan kit's pages (checked with `tools/reach.py` first). D2 touches `biomes/dambasins`, a shared file:
its page is rebuilt and verified in the same commit. The highlander frontier kit reads `kits/north-basin` in place.
