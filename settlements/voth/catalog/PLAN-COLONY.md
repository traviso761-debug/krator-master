# Voth Throne colonies: the plan (2026-12-10)

The owner, 2026-12-10: "a voth modular settlement kit for the Throne colonies that takes influence from West Islander
architecture." A third Voth spec on `core/modhouse` (`VCMOD`) beside Imperial Voth (`VMOD`) and Scrap Voth (`VSMOD`), for
the colonists, planters, garrisons and their labour on the Throne (`biomes/throne`). This is a plan only: no source, page
or baseline changes until a step is taken (section 9). The owner's working copy is the doc "Voth Throne colonies: modular
kit proposal" (https://claude.ai/artifact/UoMwCQeEuSDXEsYkUEvoMc).

**The owner's decisions (2026-12-10).**
- **Where:** the wet south-west flank round Zey'danin (the spice-frontier station's plantations and clearings), Temora
  and the inner isles' landings, and the **contested frontier**: the south-flank savanna and the windward cloud belt.
- **Who:** Chichani colonists sent by the crown, planters, Ordinator and garrison posts, Vothic traders, and some
  Islander and Zeijani servants, converts and mixed households living in the colony's houses.
- **Labour:** slaves (Nazarites, Wingmen, and captives taken round the Ring Sea), indentured Islanders, poor Chichani
  settlers and hired natives.
- **Look:** a Vothic stone ground storey under an Islander timber storey on posts, a steep saddle roof whose horns end
  in Vothic diamonds (the Philippine *bahay na bato*). Agreed as proposed.
- **Flat roofs** are dropped except on stone towers; Voth's roof life moves to the veranda and a drying loft under the eaves.
- **Horns** on middle and rich houses only (a borrowed prestige form); the poor build a plain saddle.
- **Kiln and copper only if geologically plausible.** Both are (section 4): the ash weathers to clay, and Zey'danin's
  ground is the world's richest copper field (`openworld/RESOURCES-SETTLEMENTS.md`: copper 80, 1,440 km2 rich, volcanic).
- **Defence:** a stockade or blockhouse on about one plantation in three, a cleared kill zone, shutters, no openings
  under 2 m on a guarded house. Agreed.
- **State axis** (new, working, failing, abandoned, converted) with the crop's works. Agreed.
- **Scrap:** little; some ship salvage near the harbours only.

## 1. The idea

**Ash-country builders in a rainforest, borrowing from the people they displaced.** Voth builds for a dry, ashen bay:
battered stone, flat lived-in roofs, low hips. On the Throne's south-west flank it rains 4 m a year at +27 degC; flat
roofs leak, stone floors flood and sweat, and the Islanders' houses on piles under steep overhanging saddles plainly work.
Colonists who despise the natives still copy their roofs.

- **Below, Vothic:** a battered ground storey of basalt, tuff or laterite (store, kitchen, a lahar-proof plinth), the
  diamond on the door and the gable, the Sun's niche, purple and gold only on the rich and the crown's buildings.
- **Above, Islander:** a timber living storey, a deep veranda, a steep saddle with overhanging gables, horns on the
  better houses, carved bargeboards painted in Vothic ochre, ash grey and purple instead of red, black and white.

Earth analogues: the *bahay na bato*; the Dutch perkenier houses of the Banda Islands (nutmeg planters under a volcano,
the case `biomes/throne/NOTES.md` names); the Indies country house with its wrap-round veranda; the frontier blockhouse.

## 2. Where it sits

Its own spec on `KMODHOUSE.create`. VMOD's slots are keyed by facade and its frames are city blocks; the colony needs
cell frames like the other frontier kits (`kits/yuni` `YFMOD`, `kits/highlands` `HLFR_MOD`), so no VMOD or VSMOD record
changes.

| File (new) | What | Tag |
|---|---|---|
| `mod/voth-colony-mod-record.js` | `VCMOD`: parts, menus by wealth and zone, cell frames, style, fill, rules, signature, interior item | `[G data]` |
| `registry/voth-colony-modular.js` | the drawer and the new parts on the catalog engine (`F`); defs `vc_poor`, `vc_middle`, `vc_rich`, `vc_civic`, `vc_lines` | draw |
| `mod/voth-colony-roof.js` | the horned saddle and the horned hip as thick shells on the catalog engine, after `kits/islanders/src/41-is-roof.js` | draw |
| `tests/test-voth-colony*.js` | record, headless draw and interior tests on `tools/ktest.js` | test |

- The Islanders kit runs on `core/engine` and this catalog on `core/catalog`, so the horned roof is ported (its profile,
  sag and horn curve as numbers), not read in place. `KNOWN_ISSUES.md` records it as a deliberate copy if a shared roof
  module comes later.
- Opt-in on the catalog page as a `voth-colony-modular` row (`layout.js` `ORDER`, `TEXSRC`, `MODSRC`), never in the
  city build's kit, so `core/city` does not place colony houses in Voth.
- Plan module 0.6 m, course 0.25 m, shared with the other frontier kits so lots line up.
- **On the map:** the spice-frontier station (`biomes/throne/stations/frontier`), Zey'danin's plantations and Vothic
  edge (`settlements/zeydanin/PLAN.md`), Temora, the inner isles' landings (`stations/isle`), the savanna
  (`stations/savanna`) and the cloud belt (`stations/cloudforest`). Shim's plantation entries (`settlements/shim/PLAN.md`
  section 1) are mainland Voth; their rooms can be shared.

## 3. Zones and the snapping grid

The zone is a style axis the caller sets from where the lot is. It moves the materials, the roof pitch and the guard rate.

| Zone | Climate (NOTES.md) | Builds in | Roof | Guard (one in) |
|---|---|---|---|---|
| `wet` (SW flank, Zey'danin, the station) | Af, 4 m, +27 degC | basalt, tuff, laterite under hardwood, palm thatch | 45-55 deg | 3 |
| `isle` (Temora, the inner isles' landings) | Af, the shore | coral rag and lime, basalt; more `stilt` | 45-55 deg | 4 |
| `savanna` (the south shoulder, contested) | Aw/BSh, dry season, fire | laterite, lahar boulders, kopje basalt under grass thatch; tile on stores (fire) | 35-45 deg | 2 |
| `cloud` (the windward cloud belt, ~3 km, contested) | Cfb, mist most days, cool nights | basalt and tuff to the eaves on the windward side, small timber (elfin woods; hardwood hauled up), grass thatch or tile | 40-50 deg | 2 |

| Measure | Value | Why |
|---|---|---|
| Plan module | 0.6 m | shared with `YFMOD`, `HLFR_MOD` |
| Cell clear span | 3.0 to 4.8 m on hardwood; 3.6 m max in `cloud` | cleared hypertrees give long timber; the cloud belt's are dwarfed |
| Cell length | 3.0 to 7.2 m | |
| Ground storey | 2.4 m (stone); none on `clearing` and `stilt` | lahars, damp, defence |
| Living storey | 2.7 m to the eaves | air under a steep roof |
| Wall | basalt rubble 0.6, tuff 0.45, laterite 0.4, coral 0.45, boards 0.05, bamboo 0.08, mats 0.03 m | the shell insets rooms by it |
| Door | 0.9 x 2.0 m | |

**Sockets.** `<cell>.<edge>.<n>` for openings, `<cell>.lower` and `<cell>.upper` walls, `<cell>.roof`, `<cell>.ridge`,
`ver.<n>`, `ann.<n>`, `yard.<edge>.<n>`, `dress.<n>`. Cells join edge to edge; a shared edge is one wall, drawn once.

## 4. Materials

New families in `settlements/voth/catalog/materials.json` (packed with `tools/textures/pack.py settlements/voth/catalog`).
Every row maps to a set already in the library; no texture has to be sourced first. Rows marked (guess) are not in the
Throne's notes.

| Material | Source on the Throne | Used for | Family | Library set |
|---|---|---|---|---|
| Basalt rubble, lime-set | the headland, flow fronts, lahar boulders, kopjes | ground storeys, plinths, lahar walls, blockhouses | `cBasalt` | `rock.basalt.vesicular`, `rock.basalt.oxidised` |
| Columnar basalt | the gorges | gateposts, jambs, posts under rich houses | `cColumn` | `rock.basalt.polygonal`, `stone.flag.basalt` |
| Tuff ashlar | welded ash flows (the Zeijani's rock), cut by Zeijani and slave masons (guess) | dressed ground storeys, the chapel | `cTuff` | `stone.ashlar.tuff`, `stone.tuff.hewn` |
| Laterite blocks | the red ground under the arch palms; cut wet, hardened in air | ground storeys (wet, savanna), yard walls | `cLaterite` | `rock.laterite` |
| Coral rag | the Ring Sea's reefs round the isles | `isle` ground storeys | `cCoral` | `stone.coral.colonial`, `rock.coral_stone_wall` |
| Lime render and washes | coral burnt in a lime kiln, ash as pozzolan (guess) | rendered storeys; ochre, purple on the rich | `cRender` | `wall.rubble.limewash`, `plaster.voth.ochre`, `stucco.voth.fret` (rich) |
| Hypertree hardwood | the clearings' giants, pit-sawn | posts, beams, floors, boards, carved bargeboards | `cTimber`, `cCarved` | `wood.mahogany`, `wood.timber`, `wood.carved.reddish` |
| Tarred boards | the same | the living storey's walls | `cTarred` | `wood.tarred`, `wood.tarred.b` |
| Bamboo | the windward gullies (the scale model grows bamboo rice at Zey'danin) | poor walls, lattices, rafters, pipes | `cBamboo` | `wood.bamboo_wall`, `fibre.bamboo.lattice`, `bark.bamboo.bored` |
| Palm thatch | arch palms, coconut palms, screwpine (`wet`, `isle`) | most roofs | `cPalm` | `leaf.palm.thatch`, `roof.thatch.neutral` |
| Grass thatch | the savanna's tall grass, the cloud belt's heath | `savanna` and `cloud` roofs | `cGrass` | `roof.thatch`, `roof.thatch.reed` |
| Palm and rattan mats | the same palms | wall panels, partitions, blinds | `cMat` | `weave.matting.palm`, `fibre.rattan` |
| Fired clay tiles | ash weathered to clay (the vents' steam valleys rot rock to white clay, NOTES.md station 8), a kiln at Zey'danin | rich roofs, civic, stores in the savanna | `cTile` | `roof.clay_roof_tiles`, `roof.scale.terracotta` |
| Green copper | Zey'danin's copper field, smelted locally (`RESOURCES-SETTLEMENTS.md`) | rich and civic roofs, finials, flashing, the chapel | `cCopper` | `metal.copper.weathered.streaked` |
| Pumice blocks | pumice rafts on the shore (guess) | light infill, the resin strongroom's vault | `cPumice` | `stone.pumice` |
| Sailcloth, oilcloth | the harbour | blinds, rain flaps, awnings | `cCloth` | `cloth.weave.canvas`, `cloth.oilskin.tarred_seams` |
| Ship salvage | wrecks near the harbours | patches, a boat-hull roof on a poor shed | `cSalvage` | `wood.reclaimed`, `wood.siding` |

**Colour.** Voth's ashen palette stays (`src/05-palette.js`). Islander bargeboard colours become Vothic ochre, ash grey
and purple; gold only on the rich and the crown's buildings. Copper is local, so green copper reaches rich houses, not
only the crown's; the gold and purple rule does not move.

## 5. Kit pieces (7 frames, 62 parts)

| Frame | Cells | Wealth | Reads as |
|---|---|---|---|
| `clearing` | 1 or 2 on 1.2 m posts, bamboo and mats, plain saddle | poor | the first year's claim in the burnt slash |
| `stilt` | 2 to 4 on 2 m piles, boards, a front gallery | poor, middle | an Islander pile house in Vothic dress: fishers, boatmen, converts, traders at the landings |
| `bahay` | 2 to 4: a stone ground storey, a timber living storey over it, a veranda on one or two sides | middle, rich | the colonist's house, the kit's signature |
| `planter` | 4 to 6 over an arcaded stone basement, a wrap-round veranda, a horned hip, a rear service wing with servants' rooms | rich | the perkenier's house over the groves |
| `lines` | 4 to 10 in a row on posts under one long roof | labour | slave lines (in a stockade) or open lines for the indentured and hired |
| `blockhouse` | a 2-storey stone tower, a timber fighting storey jettied over it, a steep roof (the one flat roof: the tower top under it) | middle, rich, civic | the guard post at the forest edge |
| `civic` | a fixed plan per record | civic | Sun chapel, garrison post, resin house, waystation |

| Slot | Parts |
|---|---|
| lower wall (6) | `basalt`, `tuff`, `laterite`, `coral`, `render`, `open` (piles, no ground storey) |
| upper wall (6) | `tarred`, `batten`, `bamboo`, `mat`, `carved` (rich), `shutterWall` (the whole wall opens) |
| posts (4) | `pile`, `column` (columnar basalt), `stonePier`, `arcade` (pointed Vothic arches, planter) |
| door (6) | `plank`, `mat`, `diamond` (diamond-panelled leaf), `arched` (pointed stone arch, rich), `barred`, `trap` (hatch and ladder up from the ground storey) |
| window (6) | `flap` (top-hung rain flap), `slatted` (louvres), `blind` (rattan), `slit`, `lancet` (pointed, glazed, rich), `blank` |
| roof (7) | `palm`, `grass`, `horned`, `hornedTile`, `hipHorned` (planter), `shed`, `copper` |
| ridge and finial (5) | `plain`, `diamond`, `hornDiamond`, `sunDisc` (chapel), `tiered` (rich) |
| veranda (4) | `none`, `front`, `wrap`, `gallery` (upper gallery and drying loft under the eaves) |
| annex (10) | `kitchen` (separate cookhouse), `resinShed`, `dryingFloor` (coffee), `boilingHouse` (sugar), `granary` (on posts with rat guards), `cistern`, `boatShed`, `privy`, `watchtower`, `servants` (a quarters range) |
| yard (6) | `bamboo` fence, `laterite` wall, `stockade`, `lahar` wall (uphill side), `gate`, `killZone` (a cleared margin, 30 m, guess) |
| dress (7) | `sunNiche`, `diamondMark`, `ancestorPost` (converts' households), `resinRack`, `jars`, `rainChain`, `patch` (salvage) |

**Style axes:** `zone` (wet, isle, savanna, cloud); `ground` (basalt, tuff, laterite, coral: what the ground storey is
built of, weighted by zone); `blend` (how Islander the upper storey reads, 0 to 1; a convert's household runs high);
`state` (new, working, failing, abandoned, converted); `crop` (ranj, coffee, sugar, none); `guard` (none, stockade,
blockhouse); `wear` (sound, mouldering, patched).

## 6. Occupants and civic buildings

| Occupant | Where | Frames (weight, guess) | Must have | Rooms |
|---|---|---|---|---|
| planter | over the groves, on the spur | planter 5, bahay 3 | the crop's works, kitchen, servants' range, guard on one in three (two in savanna and cloud) | hall, chambers, office, store, kitchen house |
| colonist (smallholder) | the clearings, the cart road | bahay 4, clearing 3, stilt 1 | granary, kitchen | living room, sleeping room, ground-storey store |
| overseer and soldier | forest edge, road crossings, the contested zones | blockhouse 5, bahay 2 | barred door, slits, watchtower or stockade | guard room, bunks, armoury, lookout |
| trader and factor | landings, Zey'danin's edge, Temora | bahay 4, stilt 3 | warehouse ground storey, boat shed near water | counting room, store, living storey |
| fisher and boatman | the black-sand landings | stilt 5, clearing 2 | boat shed, net racks | living room, net store |
| convert household (Islander or Zeijani in Vothic service) | the colony's edges, servants' lanes | stilt 4, bahay 2, clearing 2 | Sun niche and ancestor post both | living room, sleeping room |
| labourer | the plantations | lines | none of their own | a bay each, a shared cookhouse |

**Lines** take a `labour` option: `slave` (Nazarites, Wingmen, Ring Sea captives: locked doors, a stockade, an overseer's
post in sight, no window under 2 m), `indentured` (Islanders: open, a shared cookhouse, a fence), `hired` (natives and
poor Chichani: open, no fence).

**Civic (four fixed plans):** the **Sun chapel** (a tuff mission chapel under a horned tile or copper roof with a sun
disc and a bell frame, the Temple of the Sun's country cousin); the **garrison post** (a blockhouse, a barracks range and
a drill yard in a stockade); the **resin house** (a stone curing and grading house with a pumice-vaulted strongroom,
where the crown weighs the Ranj); the **waystation** on the cart road (a bahay with a stable range and a cistern).

## 7. Rules, record, interiors

**Rules** (plain functions, `validate`, each with a negative):
- no roofed span over 4.8 m, 3.6 m in `cloud`;
- roof pitch within the zone's band (section 3), except `shed` (35 deg) and `copper` on the chapel;
- no flat roof but a blockhouse tower's top under its own roof;
- every `bahay`, `planter` and `blockhouse` has a stone lower wall; `stilt` and `clearing` never do;
- every house of middle wealth and up has a separate `kitchen` annex;
- `horned`, `hornedTile`, `hipHorned` and `hornDiamond` only on `middle` and `rich` (and civic), and only where `blend`
  is at least 0.4; `lancet`, `carved`, `tiered`, `arched` and gold only on `rich` or civic;
- `crop` decides the works: `resinShed` for ranj, `dryingFloor` for coffee, `boilingHouse` for sugar;
- `state: 'abandoned'` takes `wear: 'mouldering'`, no ground-storey doors and a fallen roof on one cell in two;
  `failing` takes a patched roof and a dead stand;
- `guard` is not `none` on one plantation in three in `wet` (0.30 to 0.36 over 10,000 seeds), one in two in `savanna`
  and `cloud` (0.45 to 0.55), always on `overseer`;
- no opening under 2 m on a guarded house's outer walls but the barred door;
- `lines` with `labour: 'slave'` always stand in a stockade with a `watchtower` or blockhouse in sight;
- `patch` (salvage) only on `isle` lots or within reach of a harbour; at most one a house;
- caps: poor 4,000, middle 9,000, rich 18,000, civic 24,000 triangles (guess; measured in VC1).

```js
VCMOD.house({id:'vc-4410', world:0, wealth:'middle', seed:4410, occupant:'colonist', zone:'wet', ground:'tuff',
             blend:.6, state:'failing', crop:'ranj'}) ->
{id:'vc-4410', wealth:'middle', seed:4410, lot:{w:22,d:20},
 frame:{kind:'bahay', module:.6, cells:[
   {id:'c0', x:0,   z:0, len:4.8, span:4.2, lower:'tuff',   upper:'tarred', use:'living'},
   {id:'c1', x:4.8, z:0, len:4.2, span:4.2, lower:'tuff',   upper:'mat',    use:'sleep'},
   {id:'c2', x:9.0, z:0, len:3.6, span:3.6, lower:'render', upper:'batten', use:'store'}]},
 style:{zone:'wet', ground:'tuff', blend:.6, state:'failing', crop:'ranj', guard:'none', wear:'patched', occupant:'colonist'},
 slots:{'c0.S.0':'diamond', 'c0.S.1':'slatted', 'c1.S.0':'flap', 'c0.roof':'horned', 'c1.roof':'horned', 'c2.roof':'palm',
        'c0.ridge':'hornDiamond', 'ver.0':'front', 'ann.0':'kitchen', 'ann.1':'resinShed', 'ann.2':'granary',
        'yard.S.0':'bamboo', 'dress.0':'sunNiche', 'dress.1':'resinRack', 'dress.2':'jars'},
 need:{front:2.4}, tris:7600}
```

The record's key and hash take `occupant`, `zone`, `ground`, `blend`, `state`, `crop` and `labour` (core/modhouse
README: every option that changes the house).

**Interiors.** `VCMOD.interior(H)`: a `kits/interiors` item keyed `vc_<wealth>@<seed>`, the ground storey and the living
storey as two floors, a door at every door slot, the `trap` hatch as a ladder edge, culture `voth-colony`,
`residence: true` (not on `lines` with `labour: 'slave'`). Furnished from the Voth catalog's pieces and the Islander sets'
mats and chests, plus about 10 new catalog pieces (resin rack, curing trays, planter's desk and strongbox, hammock, rain
barrel, coffee rake; guess). Goods keep the cargo rule (`godot/krator/CARGO.md`): the resin strongroom, the granary and
the stores hold what their containers hold. The kit has interiors, so it runs `tools/asbuilt`, keeps
`asbuilt/REVIEW.md`, joins `ASBUILT_NIGHTLY` and counts its cut doors in `globalThis.KDOORCUT`.

## 8. Core adoption

Builds on `core/modhouse` (the spec), `core/rand` (every draw by seed, slot and salt), `core/tags` (every house
registered before it is drawn), `core/door` (real leaves), `core/materials` (the families through
`tools/textures/pack.py`), `kits/interiors`, `core/ruins` (`KRUINS.watch` on every abandoned house's fallen parts), and
`core/hamlet` for placement (VC4). No new PRNG, noise, sky or harness; `tools/check_core_use.py` runs before each step
is called done.

## 9. Steps

**As built in VC0.** 72 parts (the plan's 62 plus a plain tile saddle, a fallen roof for abandoned houses, an empty doorway,
two ground-storey windows, the four access parts and ship salvage split from patching). Slots add `<cell>.lower` or
`<cell>.posts`, `<cell>.upper`, ground-storey openings `<cell>.<edge>.g<n>` and `access.0`; each cell carries its roof pitch.
A house that is not a plantation is `working` or `abandoned`; the other states belong to plantations. Lots: poor 24 x 18
(lines widen to fit), middle 30 x 26, rich 46 x 38 m. Measured over 10,000 seeds a wealth: guarded plantations wet 0.31,
isle 0.25, savanna 0.49, cloud 0.51; record triangles at most 3,780 / 5,320 / 11,450 (lines 5,500).

**As built in VC1.** The drawer is `registry/voth-colony-modular.js` (no separate roof file: the horned saddle is its
`saddle()`, strips along the ridge with the sag and the horns' sweep, the horn carried on past the gable in two rods and
crowned with a diamond on the middle and rich). Three opt-in rows on the catalog page (`voth-colony-modular`, after the scrap
rows): clearing and stilt houses (6 poor), stone-and-timber houses (6 middle), planters' houses (4 rich). `plan(H)` is the one
measure of a house for record, lot and drawer alike: walls, veranda and its pent roof, eaves, horn tips (1.9 m past the gable),
the way up, the yard dress, annexes with their real heights (`ANN_TOP`), the yard lines. Lots grew to poor 27 x 19,
middle 35 x 24, rich 40 x 32 m. `shoot.py --audit --src voth-colony`: 16 builds, none broken, no size flag; drawn triangles
1,650 to 5,050. Every opening has a leaf, shutter, blind, pane or a split-bamboo screen behind it (no black voids);
an abandoned house's door hangs off one hinge.
After the owner's notes on the shots: a saddle's end that another cell abuts runs on into the neighbour's roof (no
overhang, gable or horn there), and an open shed on a gable end is a lean-to under the eave.

**As built in VC2.** `VCMOD.interior(H)` makes a kits/interiors set item (set `voth-colony`) from the record: the main row
of cells is one body (a stone house's first level is its stone storey, the living storey above it on the planner's stair;
a house on piles stands on its deck), a blockhouse's tower and a planter's service range and store are bodies of their own
(the range one tall room open to its rafters; a tower under 3.1 m inside plans its ground storey only, its trap ladder in the
notes). Doors come from `VCMOD.openingAt`, which the drawer now reads too, so every planned door is a drawn one; an outside
stair's top door is a `to: 'balcony'` door for core/walk. A storey's programme is fitted by the hook (`VCMOD.setFit`): the
full list, one room fewer, one room (a cottage upstairs). New doors in the record: the planter's range and store open on the
yard; an outside stair to a stone house ends at a door into the living storey. Blockhouse ranges grew to 4.8-6 m a cell.
`tests/test-voth-colony-interiors.js`: 3,180 houses (every wealth, zone, frame and planter state), 13,321 rooms, none
dropped, no planner warning, every room reached, every door on its outline and opening into a ground room, every home a
home by its planned rooms; 3 negatives. Not yet: the hollow interiors drawn on a page, and so `tools/asbuilt` on it; both go
with the verify page in VC3.

**As built in VC3.** The planter, lines and blockhouse frames draw on the catalog page with their crop works as annexes
(the boat shed and resin shed are lean-tos against a gable end, so no shed stands under its own roof beside the house).
The four civic buildings are records of their own (`VCMOD.CIVIC`, every one rich, its occupants the priest, the garrison,
the resin factor and the waystation keeper): the chapel (a nave of 16 to 20 modules on a stone basement, lancet windows,
a bell frame, a sun disc on its gable, a sacristy), the garrison (a 4.8 m tower and three range cells round a stockaded
drill yard), the resin house (a strongroom and two timber cells) and the waystation (three cells, a stable and a cistern).
A rule keeps civic parts on civic buildings, each its own. The `state` axis dresses a house as struggling or abandoned (a
fallen roof, a door hanging off one hinge, shutters gone); every abandoned variant is watched by `core/ruins` on the page and
the catalog audit fails a floating or buried wreck. Rows `voth_colony_lines`, `voth_colony_blockhouse`, `voth_colony_civic`;
the audit reads 29 colony builds, none broken, no size flag. Not yet: the hollow interiors on a page (and `tools/asbuilt`)
and `verify.py --assert` on a GPU lane, which the cloud session has none of.

**As built in VC4.** `core/hamlet/ext/27-hamlet-voth-colony.js` is the opt-in row `KHAMLET.CULTURES.voth_colony`: farming
(a plantation of labour lines, the planter's house and a blockhouse, 80 jobs, about 180 people) and fishing (stilt houses
with boat sheds); its services are the four civic buildings and a trader's house. Every key is a declared box (the VCMOD lot)
so any page lays its footprints; with VCMOD on the page `KHAMLET.vothColony.house(rec, o)` draws the record's house from
(world, record id) and the village's zone, ground, blend, state, crop and labour. `node core/hamlet/ext/test-hamlet-voth-colony.js`:
a plantation lays on five worlds and a fishing hamlet too, every house keeps every rule in all four zones, draws the same
house build after build and fits its box; 4 negatives.

**Interiors on a page (2026-12-10).** `colony-interiors.html` (static, served from the repo root; `colony-interiors.js`) draws
every catalog row's houses with `VC_HOLLOW` set: the drawer leaves out its solid wall boxes, runs its bands only on a cell's
free wall runs and breaks them at planned doors, draws a planned doorway as jambs and a lintel, and `kits/interiors`
(`IX.sets.furnish`, `IX.view.building`) draws the walls cut at the planned doors, the floors, stairs and furniture, with a
ceiling over each body. The annex kitchen, servants' quarters and boiling house are planned rooms (`VCMOD.annexDoor`,
`ANNEX_ROOM`), their doors on the S face. The labour lines' bays open onto a gallery (`v_front`) with the ladder at its end.
Outdoor spaces are records for the as-built pass (verandas, the yard less the house and its annexes, the space under a body
on posts, the loft over each ceiling). Fixed on the way: a wrap veranda's decks no longer lie on one another (the front and
back run round the corner, the sides stop at it); a roof end buried under a taller neighbour's roof starts at that
neighbour's wall head, not in its upper rooms; the hip roof sits on the wall head; dress keeps off doorways.
`tools/asbuilt/asbuilt.py ... --adapter voth-colony`: 29 houses, 675 room records, every one reached, 3 findings, each the
fallen roof inside an abandoned house (`asbuilt/REVIEW.md`); in `ASBUILT_NIGHTLY` with every gated kind at 0. `verify.py
--assert` on a GPU lane is still owed: the cloud session has no GPU.

| Step | What | Done when |
|---|---|---|
| VC0 (done 2026-12-10) | `mod/voth-colony-mod-record.js`; `tests/test-voth-colony.js` (`T.neg`: a 5 m span, a flat roof on a bahay, a horned roof on a poor house, slave lines with no stockade, a guard rate off its band) | every rule holds over 10,000 seeds a wealth and zone |
| VC1 | the new `materials.json` families packed; `mod/voth-colony-roof.js`; the drawer for `clearing`, `stilt`, `bahay`; a `voth-colony-modular` row on the catalog page; a headless draw test | 24 seeds a wealth draw under the caps; one shot a frame for the owner |
| VC2 | the interior item, the two-floor shell, `tests/test-voth-colony-interiors.js`, the as-built pass | every door leads into a room, every room is reached |
| VC3 | `planter`, `lines`, `blockhouse`, the crop works, the `state` dress (with `core/ruins`), the four civic records; `verify.py --assert` on a GPU lane | rows verify; the owner looks at one shot a row |
| VC4 | a `core/hamlet` extension takes `vc_*` keys with occupant, zone, ground, blend, state, crop and labour, so the frontier station or Zey'danin can lay out a plantation | a lot draws the same house build after build |

The catalog page is the only page VC0 to VC3 change, through the opt-in row; Voth's city pages and the hash baseline
stay as they are (`tools/reach.py` checks this before each push).
