# Yuni frontier homesteads: the plan (2026-12-09)

A frontier tier of Yuni modular houses for the tectonic SE basin: the Loom-Chasms rift basin (`biomes/loom-chasms`), the
Slabfields (`biomes/slabfields`) and the Siphon Pits (`biomes/siphon-pits`). Yuni-referenced, but ramshackle and built from
what the basin gives. A second spec on `core/modhouse` (`YFMOD`) beside `YMOD` (`PLAN-MODULAR-HOUSES.md`). Steps F0 to F4 are built (2026-12-09);
section 0 says where the build differs from the plan below. The owner's working copy of this plan is the doc
"Yuni frontier homesteads: modular kit proposal" (https://claude.ai/artifact/6byJxr4YK4iTF8XPSAV6ww).

**The owner's decisions (2026-12-09).** The basin is all three regions. Timber is a few stands of introduced trees and
imports, above all for new settlements. Roofs mix by site: sod and turf on basalt, flat Yuni mud roofs on loess. Gaudi only
on civic buildings. Occupants: farmers, herders, ropers, outlaws and salt workers (a fifth). Built as a frontier tier on the
Yuni modular-house engine. Ancient salvage is scarce (the basin was an afterthought for the Ancients). Loess dugouts are in.
The four new palette families are approved. Glass is a rich-only import; gut panes and shutters everywhere else. The biome
pages do not bundle the Yuni kit: their farms stay stand-ins. Failing houses stand on abandoned sites and, now and then, on
struggling farms.

## 0. As built (2026-12-09)

F0 to F4 are done: `src/59f-yu-frontier-record.js`, `59g-yu-frontier-parts.js`, `59h-yu-frontier-houses.js`, `06-yf-families.js`;
`dist/yuni-frontier.html` (`build.py --frontier`), which `verify.py --assert` passes; `tests/test-frontier.js` (10,000 seeds),
`test-frontier-interiors.js`, `test-frontier-draw.js`; `core/hamlet/ext/23-hamlet-yuni-frontier.js` and its test. Where it differs:

- **The families are on the frontier page only.** `06-yf-families.js` adds basalt, rammed, turf and felt to `FAMMAT` and their colours
  to `PAL` when absent, with procedural fallbacks (rock, adobe, thatch, cloth). Putting them in both forks' palettes and
  `materials.json` changes the Yuni, Locus, Mungo and Verge pages, so it rides with the next all-builds rebuild (TODO.md).
- **Slot keys** are `<cell>.<edge>.<storey>.<n>` for openings, `<cell>.wall`, `<cell>.roof`, `<cell>.top.<n>`, `ann.<n>`,
  `yard.wall`, `yard.gate`, `yard.pen` and `dress.<n>`.
- **59 parts**, not 50: tuff walls, the parabolic door and gate, the oculus, the vault, the bellcote, trencadis and the wavy
  parapet were added for the civic records. `59g` draws its own parts; it does not reuse `59n`.
- **Patched wear** is a `patch` dress piece over the wall, not a mismatched wall part.
- **The pen** stands only with the longhouse, corbel, claim and tower-house frames.
- **The interiors are drawn** (2026-12-10; `asbuilt/REVIEW.md`). The interior is one kits/interiors body a cell (not a block):
  the cells of a block are joined by doorways (`YFMOD.links`: one 0.8 m door at the middle of a shared wall), cut in both cells'
  walls with one leaf, so every room is reached and no planned partition lands where no wall is drawn. On the frontier page the
  houses are hollow and furnished by `src/66-yf-frontier-furnish.js` (core/furnish, the catalog's `yuni`, `yuni-common`,
  `nomad`, `generic` and `jobs` pieces, the interiors core; `?interiors=0` turns it off). 59h draws the plan's upper floors,
  ladders and stairs and a reed-mat ceiling under pitched roofs; every planned door is counted in `KDOORCUT['yuni-frontier']`.
  The page joins `ASBUILT_NIGHTLY` (adapter `tools/asbuilt/adapters/yuni-frontier.js`).
- **F4 is a new opt-in row** (`KHAMLET.CULTURES.yuni_frontier`, ext/23), not a change to ext/21: ext/21 stays the colonists' town
  row and its page (the Cradle station) does not change. The row's `frontier` table names each focus's occupant, the variant that
  draws it and the site; a lot draws the same house build after build because each variant's seed is fixed (`seedFor(base, v)`).

## 1. The idea

**Timber is scarce, so no roof spans more than 3.6 m** (4.2 m on `rich` and civic, with a centre post). Every frontier house is
therefore a chain or ring of small **cells**, each one roof span wide, not a box cut into bays as `YMOD`'s town houses are.
Where beams run out, builders turn to stone (slab lintels, corbelled domes), to earth (loess dug into cave rooms), or to felt
and hide on a pole frame. Each house shows what its owner could get: that is the ramshackle look.

## 2. Where it sits

Its own spec on `KMODHOUSE.create`, as Scrap Xanadu's `XSMOD` sits beside `XMOD`. Not a fourth wealth inside `YMOD`: the
slots are keyed by cell, not `<face>.<storey>.<bay>` (which `YMOD`'s rules parse), and a separate spec leaves every `YMOD`
record unchanged.

| File (new) | What | Tag |
|---|---|---|
| `src/59f-yu-frontier-record.js` | `YFMOD`: parts, menus by wealth, cell frames, style, fill, rules, signature, interior item | `[G data]` |
| `src/59g-yu-frontier-parts.js` | `YFMOD_DRAW`: the new parts; reuses `59n`'s plank door, shuttered window, vents, ladder, jars, reed pergola, mat awning | draw |
| `src/59h-yu-frontier-houses.js` | the drawer, the per-cell shell (`ymodShell` per cell), defs `yu_fr_poor`, `yu_fr_middle`, `yu_fr_rich`, `yu_fr_civic` (family `frontier`, 24 variants) | draw |
| `tests/test-frontier*.js` | record, headless draw and interiors tests on `tools/ktest.js` | test |

- Opt-in through `yunikit.MOD` as `59m`-`59o`, never `yunikit.FILES`.
- Wealth keys stay `poor` / `middle` / `rich` (caps, interiors culture, core/hamlet plumbing unchanged); on the frontier they
  read as claim, homestead and big house.
- `core/hamlet/ext/21-hamlet-yuni.js` takes `yu_fr_*` keys seeded by lot id. Pages with the Yuni engine draw them; the biome
  pages keep their stand-in boxes at the new keys' sizes.

## 3. Snapping grid

A **0.6 m module** in plan and a **0.3 m course** in height (0.6 m is one rubble wall thick; 4 modules make Yuni's 2.4 m poor
bay). A house is a set of cells on the grid; each cell edge is a socket.

| Measure | Value | Why |
|---|---|---|
| Plan module | 0.6 m | one rubble wall; 4 modules = 2.4 m |
| Cell clear span | 2.4 / 3.0 / 3.6 m; 4.2 m rich and civic with a post | the longest imported pole (guess) |
| Cell length | 2.4 to 6.0 m | length needs no beam |
| Storey to wall top | 2.4 m (dugout, claim), 2.7 m (homestead), 3.0 m (big house, civic) | heat at 2,150 m, 0 degC winters |
| Storeys | 1; a loft under sod; 2 on `rich` and the towerhouse | short timber |
| Wall | rubble 0.6, rammed 0.45, banco 0.35, wattle 0.15, plank 0.08, felt 0.03 m | the shell insets rooms by it |
| Door | 0.8-0.9 x 1.8 m | Yuni town doors are 2.0-2.25 m |
| Window | 0.3 x 0.6 slit to 0.6 x 0.9 m, in a 1.2 m slot | cold, wind |
| Roof pitch | sod 15-25 deg; flat mud 2 deg with spouts; thatch 35-45 deg | sod slides above about 30 deg (guess) |

**Sockets.** `<cell>.<edge>.<n>` for openings (`c2.S.0`), `<cell>.roof`, `<cell>.top.<n>`, `yard.<edge>.<n>`, `ann.<n>`
(an annex on a free cell edge), `dress.<n>`. Cells join edge to edge; a shared edge is one wall, drawn once.

## 4. Materials

Every material has a library set already: nothing for `core/materials/PROMPTS-NEEDED.md`. Four new `FAMMAT` families, in both
forks that read the kit (`settlements/yuni/src/05-palette.js`, `settlements/locus/src/05-palette.js`) and both
`materials.json`: `basalt`, `rammed`, `turf`, `felt`.

| Material | Used for | Family | Library set |
|---|---|---|---|
| Basalt rubble, mud-set | walls on basalt, pens, yard walls | `basalt` (new) | `rock.basalt.vesicular`, `rock.basalt.oxidised` |
| Basalt slab | lintels, sills, corbelled domes, door slabs | `basalt` | `stone.corbel.slab`, `stone.flag.basalt` |
| Hewn tuff (Caelum) | quoins and door frames on big houses, civic | `rock` | `stone.tuff.hewn` |
| Rammed loess | walls on loess, compound walls | `rammed` (new) | `earth.rammed` |
| Banco brick, mud plaster | infill, render, flat roofs, parapets | `adobe` | `earth.banco`, `earth.banco.eroded` |
| Sod and turf | pitched roofs on basalt | `turf` (new) | `roof.turf`, cards `card.turf.native` |
| Braidstraw thatch, waxed | grain farmers' roofs, byres | `thatch` | `roof.thatch`, `straw.plaited` |
| Willow withies | wattle, hurdles, roof mats under mud | `plank` or `reedmat` | `reed.mat.woven`, `wood.lash` |
| Imported poles and planks | roof poles, doors, shutters, lofts | `timber`, `plank` | `wood.reclaimed`, `wood.weathered_brown_planks` |
| Felt and hide | door curtains, roof liners, claims | `felt` (new) | `cloth.felt.boiled`, `cloth.hide.canopy`, `hide.panels.sewn` |
| Gut membrane | window panes in place of glass | `cloth` | `hide.gut` |
| Machine-wax | waterproofing thatch, shutters, felt | a tint | `wax.machine` |
| Spinner cord | lashing, hoists, fence ties | `cloth` | `fibre.rope` |
| Dung cakes | the fuel stack by every door | `adobe` | `earth.dung.stack` |
| Ancient salvage | one hinge, sheet or pipe a house at most | `rust`, `metal` | `metal.scrap` |
| Lime wash, trencadis | civic; a door surround on big houses | `plaster`, `mosaic` | Yuni's sets |

**By site:** basalt gives rubble under sod; loess gives rammed or banco under a flat mud roof; where they meet, a house may
take one of each. The lot's site comes from the caller (guess: core/hamlet passes `site` from the biome's strata; check
against `KSTRATA`).

## 5. Kit pieces (7 frames, 50 parts)

| Frame | Cells | Site | Wealth | Reads as |
|---|---|---|---|---|
| `longhouse` | 2-4 in a row, one ridge, byre at one end | basalt | poor, middle | the Cradle's turf-roofed stone longhouses |
| `compound` | 2-5 round a walled yard | loess | all | Yuni's `poor_compound`, rougher and lower |
| `dugout` | 1-3 cut into a loess bank, built front, earth over | loess bluffs | poor | a cave house in a terrace riser |
| `corbel` | 1-3 round basalt cells, turf cap | basalt | poor | herders' huts and shielings |
| `claim` | 1 cell of poles under felt, hide or planks | any | poor | a first shelter, an outlaw's lean-to |
| `towerhouse` | a 2-storey stone cell and 1-3 low cells | basalt, tuff | middle, rich | fortified farmstead, headman, outlaw hold |
| `civic` | a fixed plan per building | any | civic | the only Gaudi |

| Slot | Parts |
|---|---|
| wall body (6) | `rubble`, `rammed`, `banco`, `wattle`, `plank`, `felt`; per cell, so a house can mix two |
| door (7) | `plank` (reuse), `felt` curtain, `hide` flap, `hurdle`, `slab` (basalt lintel over a plank leaf), `barred`, `salvage` |
| window (6) | `slit`, `vents` (reuse), `blank` (reuse), `shuttered` (reuse; plank or waxed hide), `gut`, `glazed` (rich only) |
| roof (6) | `sod`, `mud` (flat, parapet, spouts), `thatch`, `felt` (on a pole frame, stones on the edges), `corbel` (turf cap), `earth` (dugout) |
| roof top (7) | `chimney`, `potChimney`, `ladder` (reuse), `jars` (reuse), `pergola` (reuse), `rack`, `weights` (stones on cords) |
| annex (6) | `leanTo`, `byre`, `granary` (Yuni's `granary` helper), `cistern`, `waxShed`, `hoist` |
| yard (6) | `drystone`, `rammed` wall, `hurdle` fence, `abatis`, `gate`, `pen` |
| dress (6) | `dungStack`, `paint` (Tiebele band), `blueDoor` (blue-wash surround), `torons` (basalt pegs; guess), `pinnacles` (gate cones), `patch` (a mismatched repair) |

**Style axes:** `site` (basalt, loess, tuff); `age` (claim, settled, old: more cells and annexes with age); `wear` (sound,
patched, failing: failing on abandoned sites and now and then on struggling farms); `yuni` (none, door mark, door mark with
granary and pinnacles; leans up with wealth and age).

## 6. Occupants and civic buildings

| Occupant | Where | Frames (weight) | Must have | Rooms |
|---|---|---|---|---|
| farmer (`farming`) | the Cradle's terraces, Ostrukh's loess | compound 4, longhouse 4, dugout 2 | granary, byre or pen, cistern | hearth, sleeping cell, store, byre |
| herder (`ranch`) | steppe, mesa benches | corbel 5, longhouse 3, claim 2 | pen, rack | hearth cell, fodder store |
| roper | Siphon Pits rims, Ostrukh's yards, chasm edges | longhouse 4, compound 3, claim 3 | waxShed, rack; hoist at a chasm edge | hearth, cord and wax store, bunks |
| outlaw | the Slabfields' Halves, the Loom's southern chasms | towerhouse 4, dugout 3, claim 3 | barred door, abatis | hearth, lookout loft, store |
| salt worker | Lake Nim's playa (the White Loom) | claim 5, compound 3 | salt store | bunks, store |

**Civic (the only Gaudi):** four fixed-plan records, built in tuff or rammed loess by Order or Emirate masons, lime wash and
trencadis from broken pots. The Order waypost (parabolic tuff arch, every village and the Weave-Step); the communal granary
(catenary-vaulted rammed loess on a basalt plinth: Spindle Fan, Ostrukh-on-Water); the headman's hall (a wavy parapet on a
plain big house; villages of 100 or more, guess); the waystation yard (a parabolic gate in the caravan wall, the Yuni road).

## 7. Rules, record, interiors

**Rules** (plain functions, `validate`):
- no roofed span over 3.6 m (4.2 m rich and civic, with a post);
- sod only on `rubble` or `rammed`; flat mud only on `rammed` or `banco`; never sod on `felt`;
- every opening has a head (slab or pole lintel), or the cell is a `corbel` and the door is in a passage;
- Gaudi parts only on the `civic` frame;
- salvage: at most 1 a house, about 1 house in 12 (guess);
- glass only on `rich`, one pane a cell;
- every house has a fuel stack and water (a cistern, or a well or channel in reach);
- outlaw houses have no street window below 1.8 m;
- a used flat roof has a ladder; sod roofs are not walked;
- caps: poor 3,000, middle 7,000, rich 14,000, civic 20,000 triangles (guess; measured in F1).

```js
YFMOD.house({id:'yf-2107', world:0, wealth:'poor', seed:2107, occupant:'farmer', site:'basalt'}) ->
{id:'yf-2107', wealth:'poor', seed:2107, lot:{w:14,d:12},
 frame:{kind:'longhouse', module:.6, cells:[
   {id:'c0', x:0,   z:0, len:4.2, span:3.0, h:2.7, wall:'rubble', use:'hearth'},
   {id:'c1', x:4.2, z:0, len:3.0, span:3.0, h:2.7, wall:'rubble', use:'sleep'},
   {id:'c2', x:7.2, z:0, len:3.6, span:3.0, h:2.4, wall:'rubble', use:'byre'}]},
 style:{site:'basalt', age:'settled', wear:'patched', yuni:'door', occupant:'farmer'},
 slots:{'c0.S.0':'slab', 'c0.S.1':'gut', 'c1.S.0':'shuttered', 'c2.E.0':'hurdle', 'c0.roof':'sod', 'c1.roof':'sod',
        'c2.roof':'thatch', 'c0.top.0':'chimney', 'ann.0':'granary', 'ann.1':'leanTo', 'yard.S.0':'gate',
        'dress.0':'dungStack', 'dress.1':'paint', 'dress.2':'patch'},
 need:{front:1.2}, tris:2600}
```

The record's key and hash take `occupant` and `site` (core/modhouse README: every option that changes the house).

**Interiors.** `YFMOD.interior(H)`: a kits/interiors item keyed `yu_fr_<wealth>@<seed>`, one body per cell inset by its wall,
a door at every door slot, culture `yuni-frontier`, `residence: true`. Hollow walls from `ymodShell` once per cell, shared
edges once. The program comes from the occupant. A dugout's back cells take light from the front cell. A byre is a room with
a manger and straw (guess: furniture from kits/catalog's generic and Yuni pieces; a frontier set of 15-20 pieces may be needed).

## 8. Steps

| Step | What | Done when |
|---|---|---|
| F0 | `59f` record; `tests/test-frontier.js` (`T.neg`: sod on felt, a 4.8 m span) | every rule holds over 10,000 seeds a wealth |
| F1 | the four families (both palettes, both `materials.json`, `tools/textures/pack.py`); `59g`, `59h` for `longhouse`, `compound`, `claim`; a `frontier` row on the Yuni sheet; headless draw test | 24 seeds a wealth draw, under the caps |
| F2 | interior item, per-cell shell, `tests/test-frontier-interiors.js` | every door into a room, every room reached |
| F3 | `dugout`, `corbel`, `towerhouse`, the four civic records; `verify.py --assert` on a GPU lane | rows verify; the owner looks at one shot a row |
| F4 | `core/hamlet/ext/21-hamlet-yuni.js` takes `yu_fr_*` keys with occupant and site | a lot draws the same house build after build |

F1's palette change alters the bytes of the Yuni, Locus, Mungo and Verge pages: it rides with the next all-builds rebuild
(`TODO.md`, "Ride along"), then `tools/port_baseline.py`.
