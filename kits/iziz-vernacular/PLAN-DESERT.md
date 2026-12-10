# Iziz desert vernacular: the plan (2026-12-09)

A desert tier of Iziz Vernacular houses, and four fixed buildings, for the Izani holdings in **the Bowl** (`biomes/sedesert`,
station `bowl`: the salt lake and Mantis's pocket) and **the eastern high desert** (`biomes/sedesert` main: the red desert,
its mesas and Socotran trees). It is a second spec on `core/modhouse` (`IZDMOD`) beside the kit's town houses (`IZMOD`,
`extra/88p`-`88r`), as the Yuni frontier tier (`YFMOD`, `kits/yuni/PLAN-FRONTIER.md`) sits beside `YMOD`. This is a plan
only: no source, page or baseline changes until a step is taken (section 9). The owner's working copy is the doc "Iziz
desert vernacular: modular kit proposal" (https://claude.ai/artifact/BbKmEV6CbsamxubqhK9aFa). *(guess)* marks what waits
on a measurement or on the owner.

**The owner's decisions (2026-12-09).** Scope: the sites of section 2; Eidolon's uplands (Cfa, 2,119 m) stay on the jungle
Vernacular. Look: Persian desert forms in the Bowl (its Earth model is the Dasht-e Lut), red-sandstone rubble and ledge rooms
in the eastern desert, with Iziz's orange, stepped parapet and Sun-and-Orb on top. Dasri overlap: a mix (section 4). Salt-mud
blocks (*kershef*): in, on the Bowl's flats only. Copper imported and rich-only; the "orange ashlar" is local red sandstone.
Occupants: the six proposed plus a few salt workers, beast hunters and mercenaries. This tier delivers Mantis's merchant tower
and domed shrine and swaps them in. Salvage about one house in eight. Failing houses on abandoned sites. Form: a modular spec
plus four fixed pieces, on the kit's own sheet.

## 1. The idea

The Iziz Vernacular is a hyperjungle fabric: timber for everyone, palm thatch and steep rain roofs for the poor, stilts,
deep timber eaves, rain verandas. The desert gives none of that. **Little timber, so roofs are vaults and domes of mudbrick,
or short flat roofs on palm and poplar poles; shade, not rain, shapes the house.** What stays Izani is the dress: the orange,
the stepped parapet, the medallion and banner, louvred shutters and copper for those who can pay. A house shows how far its
owner has brought Iziz with them.

## 2. Where the Izani build here

| Site | Where | What it needs | Source |
|---|---|---|---|
| Mantis, the merchant quarter | the ESE rise over the fresh lake (monsoon pocket, 1,553 mm) | merchant towers with wind-catchers, counting houses, resin stores, the domed shrine, clerks' houses | `openworld/catch-bowl/PLAN-BLUEPRINTS.md`; `PROPS-NEEDED.md` #38, #39 |
| Resinmonger Estates | Mantis's hinterland | the factor's house and weigh yard, tappers' huts | `settlements/mantis/PLAN.md` section 6 |
| Esper | the Izani-Dasri village, 895 m | the Izani reeve's house among Dasri mudbrick | `openworld/catch-bowl/PLAN-SITES.md` |
| Kolli, the Stair bore post | the Iziz houses' well in the Catch; the post on the bench | a walled well house, a post, cisterns | `openworld/catch-bowl/PLAN.md`, `PLAN-BLUEPRINTS.md` |
| The Izani highways | Iziz to Mantis, Parabola and Eidolon | rest stops every ~25 km, toll and watch houses | `openworld/catch-bowl/PLAN.md` (the stops) |
| The eastern desert's trade roads | `LORE.md` 6.2: "stretches of desert leading to eastern and southern trade routes" | road posts, caravan yards, small garrisons | `LORE.md` 6.2 |

## 3. Materials

Every material but one has a library set. The gap, **cardon (cactus) ribs** for latillas and screens, goes into
`core/materials/PROMPTS-NEEDED.md` at D2; until it is delivered the ribs draw on `fibre.cane`, said so on the sheet.

| Material | From | Used for | Library set |
|---|---|---|---|
| Mudbrick and mud plaster | the deltas, the oasis, the wadis | walls, vaults, domes, parapets | `brick.mud.coursed`, `earth.adobe`, `earth.adobe.pale`, `earth.banco` |
| Salt-mud blocks (*kershef*, as at Siwa) | the Bowl's flats and rim | walls on the `salt` site only; never at Mantis, where the monsoon would melt them | `rock.halite.cut`, `ground.salt.ochre` |
| Red sandstone, rubble and ashlar | the eastern mesas, the Bowl's rim | plinths, quoins, the rich's ashlar | `rock.sandstone.red`, `stone.sandstone.ashlar`, `rock.sandstone.varnish` |
| Gypsum plaster (*gach*) | gypsum crusts on the flats | render; carved plaster on rich houses | `rock.gypsum.bedded`, `plaster.ganch.carved`, `plaster.white_stucco_02` |
| Fired brick | kilns on saxaul charcoal | rich vaults and domes, wind-catcher shafts | `brick.buff`, `brick.ochre` |
| Date-palm trunks and ribs | the gardens, the deltas | beams to about 3 m, rib ceilings, fences | `bark.palm`, `wood.beam` |
| Palm fronds and matting | the same | shade roofs, the poor's huts | `leaf.palm.thatch`, `weave.matting.palm` |
| Salt reed | the deltas' channels | mats under mud roofs, screens | `reed.bundle`, `reed.mat.woven`, `roof.thatch.reed` |
| Tamarisk and Euphrates poplar poles | the deltas; poplar planted at wells | lintels, roof poles, wind-catcher frames | `bark.poplar.euphrates`, `wood.timber` |
| Mesquite and saxaul | the halo woods, the eastern wadis | crooked short beams, fuel, charcoal | `bark.mesquite`, `bark.saxaul` |
| Cardon ribs | the eastern desert | latillas, screens | none (the gap) |
| Imported hardwood | Iziz, by road | doors and shutters, middle and rich | the kit's `wood`, `woodV` |
| Copper | Iziz, by road | rich dome caps and finials | `metal.bronze.verdigris`, `metal.copper.weathered.streaked` |
| Goat hair, canvas | Dasri and nomad trade | awnings, door curtains | `cloth.goathair.saha`, `cloth.canvas.striped` |
| Ancient salvage | Parabola | one sheet, pipe or panel a house, about one house in eight | `metal.corrugated.rusty`, `metal.scrap` |
| Red ochre, dragon's-blood resin | the eastern dragon trees | the Iziz orange: door surrounds, bands, banners | `render.orange.worn`, `plaster.ochre` |

**Families.** The tier binds through the kit's `materials.json`; new rows *(guess)*: `mudbrick`, `kershef`, `sandstone`,
`gypsum`, `palm`, `reed`. The Ancients-core families the kit already draws through are unchanged.

## 4. What carries over from the Iziz Vernacular, and the Dasri mix

| Iziz part | In the desert |
|---|---|
| Iziz orange, banners, Sun-and-Orb medallion | kept; the orange from ochre and dragon's-blood |
| Mayan stepped cornice | kept, as a stepped mudbrick parapet |
| Orange ashlar (rich, civic) | kept, in local red sandstone |
| Verdigris copper roofs | rich only, a cap on a brick dome |
| Louvre shutters, lit windows, glass | middle and rich, smaller openings; glass rich only |
| Stilts, low stilts | replaced by a raised plinth with a salt course |
| Thatch roofs, corrugate sheds | replaced by flat mud roofs, barrel vaults and domes; palm shade roofs for the poor |
| Deep eaves, rain verandas | replaced by shade: palm-rib loggias, awnings, *iwan* porches |
| Gallery bay | rich only, as a screened balcony *(guess)* |
| Guild halls, Governor's House, palisade | not in this tier (halls stay on `IZHALL`); a walled post replaces the palisade |

**The Dasri mix** (owner: "a mix"). The Dasri village register (`kits/dasri`, `ds_vil_*`) already builds battered mudbrick in
the same places. A `dasri` wall body (battered, with mud-course ridges, on a rubble plinth) is drawn on the `vn*` helpers, not
by reading `kits/dasri` (its engine is its own), and taken by poor houses at 50 %, middle at 25 %, rich never *(guess)*;
Esper's houses lean to it. The Izani mark (rule in section 8) keeps every such house readable as Izani.

## 5. Where it sits

| File (new) | What | Tag |
|---|---|---|
| `extra/88s-iz-desert-record.js` | `IZDMOD`: parts, menus by wealth and site, cell frames, style, fill, rules, signature, interior item | `[G data]` |
| `extra/88t-iz-desert-parts.js` | the new parts; reuses the `vn*` helpers (doors, windows, lamps) and `IZMOD`'s drawer where a part is shared | draw |
| `extra/88u-iz-desert-houses.js` | the drawer, per-cell shells, defs `vern_dz_poor`, `vern_dz_middle`, `vern_dz_rich`, and the fixed pieces (section 7) | draw |
| `tests/test-iz-desert*.js` | record, headless draw and interiors tests on `tools/ktest.js` | test |

- `88*` names put the files in the kit's Godot pack (`tools/kit_pack.py` takes `extra/88*.js`); Mantis is built in Godot.
- The sheet: a `--desert` page beside `--halls` (`dist/iziz-vernacular-desert.html`) *(guess)*, so no page that takes the
  kit today changes until it opts in. `vernacular.py`'s lists do not take the files.
- Wealth keys stay `poor` / `middle` / `rich`, so caps, the interiors culture and `core/hamlet` plumbing are unchanged.

## 6. Grid, frames and parts

**Grid.** A 0.5 m module in plan (two mudbricks), a 0.25 m course *(guess)*. A house is a set of cells; each cell edge is a
socket. Sockets: `<cell>.<edge>.<n>` (openings), `<cell>.roof`, `<cell>.top.<n>`, `yard.<edge>.<n>`, `ann.<n>`, `dress.<n>`;
a shared edge is one wall, drawn once.

| Measure | Value |
|---|---|
| Flat roof span (palm, poplar) | 3.0 m |
| Barrel vault span | 3.0 to 4.5 m |
| Dome span | 3.0 to 6.0 m; over 4.5 m rich and civic only |
| Walls | kershef 0.6, mudbrick 0.5, sandstone rubble 0.6, ashlar 0.5, palm frond 0.1 m |
| Storey | 3.0 m (heat; vault springing at 2.1 m) *(guess)* |
| Door | 0.9 x 2.0 m |
| Window | 0.4 x 0.6 m vent to 0.9 x 1.4 m, high in the wall |

| Frame | Cells | Site | Wealth | Reads as |
|---|---|---|---|---|
| `arish` | 1-2 of palm poles and fronds | oasis, delta, groves | poor | tappers', gardeners', fishers' huts |
| `vaultrow` | 2-4 barrel-vaulted cells in a row, a shade porch | any | poor, middle | the ordinary Izani desert house |
| `domecell` | 1-3 domed cells round a scrap of yard | salt, rim | poor | kershef huts on the flat, well-keepers |
| `court` | 4-9 cells round a court: an entrance passage and rooms out to the corners in front, the *iwan* and its rooms behind, side ranges; the rich add a domed hall behind the iwan | Mantis, Esper | middle, rich | the clerk's and factor's house |
| `ledge` | 1-3 cells against a sandstone ledge, back rooms cut in | eastern mesas | poor, middle | the eastern desert's own |
| `tower` | a 3-5 storey shaft on an ashlar base, wind-catcher on top, 1-3 low cells at its foot | Mantis | rich | the merchant houses' towers |

| Slot | Parts |
|---|---|
| wall body (6) | `kershef`, `mudbrick`, `dasri` (battered, mud courses), `rubble`, `ashlar` (rich), `frond` |
| door (7) | `curtain`, `palmboard`, `barred` (wardens, mercenaries), `framed` (imported, orange surround), `iwan`, `perron` (rich), `gate` (the weigh yard's, the caravan yard's) |
| window (6) | `vent`, `grille` (fired-brick lattice), `shutter` (middle up), `glass` (rich, one a cell), `lit` (rich), `blank` |
| roof (6) | `flat`, `vault`, `dome`, `copperdome` (rich), `frond`, `terrace` (walked, parapet) |
| roof top (6) | `badgir` (one-sided), `badgir4` (four-sided, rich), `ladder`, `jars`, `sleepframe`, `dovecote` *(guess)* |
| cornice (3) | `mudstep`, `ashlarstep` (rich), `plain` |
| shade (4) | `frondporch`, `awning` (from `IZMOD`), `loggia`, `arcade` (rich) |
| annex (7) | `cistern` (domed), `oven`, `pen`, `resinstore`, `datestore`, `saltstore`, `hideframe` |
| yard (4) | `mudwall`, `palmfence`, `court` (pool, planters), `weighyard` |
| dress (6) | `sunorb`, `banner`, `ochreband`, `trophy` (a mantis head), `saltcrust`, `patch` (salvage) |

**Style axes:** `site` (`salt`, `oasis`, `redrock`); `wear` (sound, patched, failing: failing on abandoned sites); `mix`
(how much of Iziz shows: an orange door, then banner and stepped parapet, then the medallion and copper; leans up with wealth).

## 7. Occupants and fixed pieces

| Occupant | Where | Frames (weight) | Must have |
|---|---|---|---|
| merchant house (factor, clerk) | Mantis, Esper, the Estates | court 5, tower 3 (rich) | cistern, counting room, guard post |
| resin tapper | the Estates' groves | arish 5, vaultrow 3 | resinstore |
| date gardener | Mantis's gardens, oases | vaultrow 4, arish 3 | datestore, a well in reach |
| road warden | the highways, Kolli, the bore post | vaultrow 3, domecell 3 in a post | barred door, roof terrace |
| well-keeper | posts, rest stops | domecell 5 | cistern |
| caravan hand | rest stops | arish 3, vaultrow 3 | pen |
| salt worker (few) | the Bowl's flats: the houses' own small pans, a challenge to the Train of Jabal *(guess)* | domecell 5, arish 2 | saltstore, kershef walls |
| beast hunter | Mantis's edge, posts near the mantis grounds | vaultrow 4, court 2 | trophy, hideframe, a hound pen |
| mercenary | Mantis (the houses' guards), posts, escorts | vaultrow 3, court 3 (barrack court) | arms room, roof terrace, barred door |

Mercenary and beast-hunter halls stay on `IZHALL` (`core/hall`); this tier gives their houses and lodgings.

**Fixed pieces** (`VERN.def`, one plan each):
1. `vern_merchant_tower`: 22-28 m on a 12 x 12 m base, a four-sided wind-catcher over the counting room (`PROPS-NEEDED.md` #38).
2. `vern_shrine_dome`: a 4.5-5 m drum and dome with an incense court (#39); a smaller variant is the village shrine
   `core/hamlet`'s Iziz row lacks (`vern_shrine`).
3. `vern_desert_post`: a walled square with corner towers, a domed cistern, a gate with a toll room, caravan stalls.
4. `vern_well_house`: a domed cistern over a qanat outlet, with a keeper's cell (Kolli).

## 8. Rules, record, interiors

**Rules** (plain functions, `validate`):
- no flat roof over 3.0 m; vaults to 4.5 m; domes to 6.0 m, over 4.5 m rich and civic only;
- `kershef` only on the `salt` site, never on a Mantis lot;
- copper only on `rich` and civic; glass only on `rich`, one pane a cell;
- every house has water (cistern, or a well or channel in reach) and shade on its sun face;
- a wind-catcher stands over a room, never a yard; a walked roof has a ladder or stair and a parapet;
- salvage at most one part a house, about one house in eight;
- the Izani mark: every house shows at least one of `framed` (orange surround), `ochreband`, `mudstep`, `sunorb`, `banner`;
  middle and rich show two;
- caps: poor 4,000, middle 9,000, rich 18,000, fixed pieces 30,000 triangles *(guess; measured in D1)*.

```js
IZDMOD.house({id:'dz-311', world:0, wealth:'poor', seed:311, occupant:'tapper', site:'oasis'}) ->
{id, wealth, seed, lot, frame:{kind:'arish', cells:[...]}, style:{site, wear, mix, ...}, slots:{'c0.S.0':'curtain', ...}, need, tris, interior}
```

Edits are deltas by slot id (`IZDMOD.edit`), as every `core/modhouse` spec. Interiors come from the record as kits/interiors
items (`IZMOD`'s `makeInterior` pattern); the tier runs `tools/asbuilt` and keeps `asbuilt/REVIEW.md` before it is called done,
and every planned door is cut and counted (`KDOORCUT`).

## 9. Steps

| Step | What | Check |
|---|---|---|
| D0 | this plan | the owner's answers (done 2026-12-09) |
| D1 | `IZDMOD` record (`extra/88s-iz-desert-record.js`) and node tests (`tests/test-iz-desert.js`): frames, menus, rules, signature, edits. **Done 2026-12-10**: 18,000 houses keep every rule; 14 negatives | `node kits/iziz-vernacular/tests/test-iz-desert.js` |
| D2 | parts and drawer; the `--desert` sheet; `materials.json` rows; the cardon gap in `PROMPTS-NEEDED.md`. **Done 2026-12-10**: `extra/88t` (parts), `88u` (drawer, defs `vern_dz_poor/middle/rich`), `targets/desert/` (rows by frame, site and occupant, an Abandoned row); the eleven dz families are their own pack, `desert/materials.json` and `desert/tex/` (pack key `iziz-desert`, bound by `targets/desert/88y2`), so the pages that carry the kit's pack (its other sheets, Verge, Dilihan, Jimjam, Blakhed) do not grow by its 4.6 MB; cardon is `PROMPTS-NEEDED.md` section 100. Failing wear draws cracks and patches, and since 2026-12-10 one vault or dome fallen in (`IZDMOD.collapsed`: never the entrance, an iwan, a hall or a cell another opens through; its room out of the plan and full of the roof's mudbrick, `88u` `izdFallen`), watched by `core/ruins` (`targets/desert/91u`) | `verify.py --assert`, one shot a frame |
| D3 | the four fixed pieces; interiors; as-built review. **Done 2026-12-10, but for the fixed pieces' rooms**: the merchant tower and the domed shrines (1, 2) were built on main on 2026-12-07 as the Vernacular's own (`src/72`: `vern_merchant_tower`, `vern_shrine`, `vern_shrine_small`) and stand on the desert sheet; `extra/88v` adds the road post and the well house (hollow bodies; their rooms, the shrines' cellas and all four of the tower's floors are planned since 2026-12-10 in `kits/interiors/sets/iziz-desert.js`; the tower's storeys now step in at the front and east only, so the planner's ladders run up the back and west walls). The as-built review (`asbuilt/REVIEW.md`, adapter `iziz-desert`, in `ASBUILT_NIGHTLY`) found curtains, Dasri courses and wall patches across doors and back-room doors cut into the iwan's wall; all fixed (the court is wider, `cellEdges` keeps openings inside a cell's walls): no gated finding, every room reached | `verify.py --assert`, `tools/asbuilt` |
| D4 | `core/hamlet`'s Iziz row takes `vern_dz_*` by site; Mantis's two stand-ins swapped; the Godot pack. **Done 2026-12-10 but for Mantis**: the houses by site are defs of their own (`88u`: `vern_dz_<site>_<wealth>`, for a host whose records carry a key only); `core/hamlet/ext/25-hamlet-iziz-desert.js` adds three opt-in rows (`iziz_desert_oasis`: farming, incense; `_salt`: salt; `_redrock`: ranch, farming) on them, the village shrine and the well house (`ext/test-hamlet-iziz-desert.js`); the kit's Godot pack takes `88s`-`88v` (86 pieces, every desert piece builds in the sealed bundle) and `kits/kits-manifest.json` has them (only the iziz-vernacular entry rewritten: eternian and xanadu were already behind main). **Mantis's swap done 2026-12-10** (data side): `settlements/mantis/src/40-mn-town.js` lays `vern_merchant_tower` and `vern_shrine` where Yuni's stood in, `mantis-laid.json` rebaked (the old town's vacant share 0.15 to hold the census), `test-mn-town.js` 62/0; not yet looked at in Godot, which this session lacks | Mantis's tests, `kit_pack.py`, `port_baseline.py` |

**Core adoption** (`check_core_use`): `core/modhouse`, `core/rand`, `core/tags`, `core/door`, `core/walk`, `core/materials`,
`kits/interiors`; nothing copied in.
