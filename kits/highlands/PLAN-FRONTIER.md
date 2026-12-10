# Highlander frontier homesteads: the plan (2026-12-09)

A frontier tier of Hajlandsk homesteads (Iron Republic colonists, Free Clan veterans, and the Broken-Kin caterans) for the
north basin: `biomes/nsemiarid` (the walking steppe) under the overlays `biomes/dambasins` and `biomes/scablands`. A fourth
spec on `core/modhouse` (`HLFR_MOD`) beside `HLREP_MOD` and `HLRUS_MOD`. This is a plan only: no source, page or baseline
changes until a step is taken (section 9). The owner's working copy is the doc "Highlander frontier homesteads: modular kit
proposal (north basin)" (https://claude.ai/artifact/QArfdF2CvmSXEKG1Gxr6Zp).

**The owner's decisions (2026-12-09).** The kit stands on the west dam basin's south shore, the scablands coulees and the
plateau uplands toward the Republic; the Dilihan/Jimjam frontier kit (`kits/dilihan/PLAN-FRONTIER.md`) stands round Jimjam,
and the two meet at the trough's west shore and the west remnant lake. Settlers are both Republic colonists and Free Clan
veterans, and the kit covers the Broken-Kin caterans too. The look is a little of both registers: the south shore is
relatively lush, so houses there lean to Rustic log and Carpathian forms, and on the drier steppe and the beds to the
settler's sod, reed and whitewash. Logs come from the Cfa uplands and the Republic, poles from the golden poplar; logs are
commoner on the lush south shore. Columnar basalt posts, lintels and gateposts are the signature. Jimjam (fired brick for
stoves, chimneys, bands) and Iziz (orange trim, a roadside veranda, salvaged sheet) stay light. Highlanders take hulk parts
both as small salvage and as hull-plate byres and sheds near the beds, from the shared set. A stockade or a watch tower
stands on about one homestead in four. Diatomite is in. One shared north-basin material table.

## 1. The idea

**Highlanders who build in logs, settling a steppe that has no logs.** Where timber is dear, the warm room (the stove room)
is the one log room and everything round it is columnar basalt, sod, rammed silt, saman or whitewashed wattle under reed
thatch or sod; where the south shore is lush, more of the house is log. The carving that marks a house as Hajlandsk moves
onto the few boards a family owns. The Earth analogue is the Russian, Ukrainian and Volga settler on the steppe (burdei, sod
house, whitewashed khata, the courtyard dvor, the Cossack stockade) under the Rustic set's carving.

## 2. Where it sits

Its own spec on `KMODHOUSE.create`, as Scrap Xanadu's `XSMOD` sits beside `XMOD` and `YFMOD` beside `YMOD`. The slots are
keyed by cell, not by face, storey and bay, so it is not a fourth wealth inside `HLRUS_MOD`, and every Rustic and
Republican record stays unchanged.

| File (new) | What | Tag |
|---|---|---|
| `extra/88p-hl-fr-mod-record.js` | `HLFR_MOD`: parts, menus by wealth, cell frames, style, fill, rules, signature, interior item | `[G data]` |
| `extra/88q-hl-fr-mod-plan.js` | `HLFRPLAN`: the planner, a record to `NBHULK.P` primitives (masses, run roofs, openings on free edges, flues, ridges, annexes, yard and dress by a search over the lot) | `[G data]` |
| `extra/88r-hl-fr-mod-houses.js` | the drawer (kdef/kput per kind and material, real door leaves), defs `hl_fr_poor`, `hl_fr_middle`, `hl_fr_rich` (family `Frontier homesteads`) | draw |
| `targets/frontier/` | the frontier page `dist/highlands-frontier.html` (`build.py --frontier`): rows, the two packs' bind, tags | data, web |
| `tests/test-hl-frontier*.js` | record, headless draw and interiors tests on `tools/ktest.js` | test |

- Opt-in like the other modular extras, never in `highlands.py`'s `FOUNDATION` or `SETS`.
- Wealth keys stay `poor`, `middle`, `rich`; on the frontier they read as claim, homestead and big house.
- Reads in place from the shared kit `kits/north-basin` (owned by the Dilihan/Jimjam plan, sections 4 and 5): its
  `materials.json` families, the diatomite set and the hulk parts `NBHULK` (`src/40-nb-hulk-record.js`,
  `src/41-nb-hulk-draw.js`).

## 3. Snapping grid

A **0.6 m module** in plan (the Yuni frontier's, so lots are shared across kits) and a **0.25 m course** in height (one log
course; sod blocks are cut to it, guess).

| Measure | Value | Why |
|---|---|---|
| Plan module | 0.6 m | shared with `YFMOD` |
| Cell clear span | 3.0, 3.6 or 4.2 m on poplar poles; 4.8 m on a log cell | rationed rafters |
| Cell length | 3.0 to 7.2 m | length needs no rafter |
| Wall to eaves | 2.1 m (burdei, over a 0.9 m pit), 2.4 m, 2.7 m (rich) | hot steppe summers, 0 degC plateau winters |
| Storeys | 1 and a loft under thatch; 2 or 3 only in the tower | short timber |
| Wall | basalt rubble 0.6, sod 0.6, rammed 0.45, saman 0.4, diatomite 0.4, log 0.25, turluk 0.2 m | the shell insets rooms by it |
| Door | 0.8-0.9 x 1.8-1.9 m | |
| Roof pitch | sod 15-25 deg, reed thatch 40-50 deg, shingle 35-45 deg, flat earth 3 deg | sod slides above about 30 deg |

**Sockets.** `<cell>.<edge>.<n>` for openings, `<cell>.roof`, `<cell>.ridge`, `ann.<n>`, `yard.<edge>.<n>`, `dress.<n>`.
Cells join edge to edge; a shared edge is one wall, drawn once.

## 4. Materials

One shared north-basin table in `kits/north-basin/materials.json` (family names agreed with the Dilihan/Jimjam plan). The
Highlands kit's own families (`turf`, `thatch`, `logs`, `brick`, `plaster`, `rubbleK`, `timber`, `wood`) are read beside it.
A page binds the shared table as a second pack keyed `northbasin`: `matlib_pack.fragment(kits/north-basin, 'northbasin',
side=side)` and `KMAT.bindMat('northbasin', MAT, {alias:{...}})`; `kits/dilihan/build.py --frontier` and its
`targets/frontier/88y-dlfr-matlib.js` are the worked example. `diatomite` and `turfWall` are optional until their sets exist.
`NBHULK.part(key, {at, w, h, d})` returns plain primitives the host turns into meshes (`kits/dilihan/extra/88u` `dlfPut`).

| Material | Source in the basin | Used for | Family | Library set |
|---|---|---|---|---|
| Columnar basalt, split | coulee walls, flow fronts | posts, lintels, gateposts, jambs, hearth stones | `basalt` | `rock.columnar`, `stone.flag.basalt` |
| Basalt rubble, mud-set | off the beds | plinths, byres, towers, yard walls | `basalt` | `rock.basalt.vesicular`, `rock.basalt.oxidised` |
| Flood cobbles | gravel bars | footings | `rubbleK` | `rock.rocks013` |
| Red palaeosol clay | the red bed between flows | daub, floors, a red wash (guess) | `plaster` tint | `earth.clay.raw` |
| Rammed lake silt | the beds, slackwater silt | walls on silt, compound walls | `rammed` | `earth.rammed` |
| Mud brick (saman) | silt and straw | infill, stove bodies, poor walls | `adobe` | `brick.mud.coursed`, `earth.adobe` |
| Diatomite blocks | the beds' pale layers | sawn wall blocks on the beds | `diatomite` | `rock.diatomite` (Meshy; PROMPTS-NEEDED section 98) |
| Fired brick, Jimjam style | iron-rich silt, a local kiln | stoves, chimneys, bands; quoins on rich | `brick` | `brick.red`, `brick.buff` |
| Gypsum plaster, whitewash | evaporites | the khata's white walls | `plaster` | `plaster`, `stone.rendered` |
| Sod blocks | drill grass steppe | soddy walls | `turfWall` | `wall.sod.blocks` (Meshy; PROMPTS-NEEDED section 99) |
| Sod roof | the same | roofs on poles | `turf` | `roof.turf`, `card.turf.native` |
| Reed thatch, mats | tugai by the remnant lakes | khata roofs, ceilings, fences | `reed` | `roof.thatch.reed`, `reed.mat.woven`, `reed.bundle` |
| Poplar poles | golden poplar | rafters, wattle, verandas, lofts | `poplar` | `bark.poplar.euphrates`, `wood.beam` |
| Logs | Cfa uplands, the south shore; the Republic by road | the warm room; more on the lush shore; rich houses | `logs` | `wood.log.carved`, `wood.tarred` |
| Boards and shingles | the same, sawn and split | doors, shutters, bargeboards, carving; shingle roofs | `wood`, `shingle` | `wood.siding`, `wood.painted`, `roof.shingle` |
| Wattle | poplar and willow withies | turluk walls, hurdles | `wattle` | `fibre.wicker`, `fibre.reedmat` |
| Felt and hide | the herds | door curtains, liners | `felt` | `cloth.felt`, `hide.panels.sewn` |
| Gut, oiled hide | the herds | panes on poor and middle houses | `cloth` | `hide.gut`, `cloth.oiled` |
| Dung cakes, saxaul | herds, dune groves | the fuel stack | `adobe`, `wood` | `earth.dung.stack`, `bark.saxaul` |
| Hulk plate and parts | the beds' fast-drain band | hatches, plates, boiler stoves, plate byres and sheds | `salvage` | `NBHULK` parts; `metal.rust.plate`, `metal.corrugated.rusty` |
| Salt blocks | the pans | salt sheds | `salt` | `rock.halite.cut` |

**By ground:** basalt gives rubble and column houses under sod; silt gives rammed, saman or diatomite under reed thatch or a
flat earth roof; the uplands and the lush south shore give log under shingle or sod. A house on an edge may take one of
each.

## 5. Kit pieces (7 frames, 56 parts)

| Frame | Cells | Ground | Wealth | Reads as |
|---|---|---|---|---|
| `burdei` | 1 or 2, half sunk, earth and sod over poles | any | poor | the first winter's claim; an outlaw's hole |
| `soddy` | 1 to 3 in a row, sod walls, sod roof | steppe | poor, middle | the plains sod house |
| `khata` | 2 or 3 in a row, turluk or saman, whitewashed, hipped reed thatch, a carved gable board | silt, foothills | all | the whitewashed steppe house |
| `izba` | a log warm room (4.8 m) and 1 to 3 cells, log on the lush shore, sod or rubble elsewhere | uplands, south shore, rich anywhere | middle, rich | the Rustic arestue, stretched |
| `dvor` | 4 to 6 cells round a walled yard, byre and barn under the house roof | foothills, beds | middle, rich | the courtyard farmstead |
| `koshki` | a 2 or 3 storey basalt tower and 1 to 3 low cells | basalt, coulee rims | middle, rich | the Free Clans' tower-house |
| `civic` | a fixed plan per record | any | civic | waystation, shrine grove, post mill, muster house |

| Slot | Parts |
|---|---|
| wall (8) | `rubble`, `column` (basalt posts, rubble or wattle between), `sod`, `rammed`, `saman`, `turluk`, `log`, `diatomite` |
| door (7) | `plank` (Rustic), `carved`, `felt`, `hide`, `basalt` (column jambs, slab lintel), `barred`, `hatch` (NBHULK) |
| window (6) | `slit`, `gut`, `shutter` (painted; orange on Iziz-leaning houses), `nalichnik` (carved casing), `glazed` (rich only), `blank` |
| roof (6) | `sod`, `reed` (hipped thatch), `earth` (flat), `burdei` (earth mound), `shingle` (uplands, lush shore), `sheet` (salvaged patch) |
| ridge and top (7) | `okhlupen`, `rozetka`, `chimney` (Jimjam brick), `stack` (clustered brick, rich), `smokehole`, `funnel` (NBHULK funnel chimney), `stones` (sod weights) |
| annex (9) | `byre`, `barn`, `granary` on posts, `banya`, `cellar` mound, `leanTo`, `boatShed`, `plateShed` (hull-plate byre or shed, NBHULK), `watchtower` (the guard's tower beside a house that is not a koshki) |
| yard (7) | `wattle` fence, `rail` fence, `drystone`, `rammed` wall, `stockade` (palisade; `platePalisade` near the beds), `gate` (column gateposts), `well` with sweep |
| dress (6) | `shrine` (kapliczka), `dungStack`, `woodpile`, `veranda` (Iziz), `dayMark` (Jimjam almanac mark over the door, guess), `patch` |

**Style axes:** `ground` (basalt, silt, upland); `register` (`rustic`, `steppe`; weighted by the lot's wetness, so the lush
south shore leans rustic); `age` (claim, settled, old); `wear` (sound, patched, failing); `lean` (none, Iziz, Jimjam: set by
the caller from where the lot is); `guard` (none, stockade, tower).

## 6. Occupants and civic buildings

| Occupant | Where | Frames (weight) | Must have | Rooms |
|---|---|---|---|---|
| farmer (colonist) | foothills, the beds' silt, the south shore | khata 4, dvor 3, izba 3, soddy 1 | granary, byre, well | warm room, sleeping room, store, byre |
| herder | steppe | soddy 4, burdei 3, khata 2 | pen, dung stack | warm room, fodder store |
| veteran (Free Clan) | road crossings, coulee rims | koshki 4, dvor 4, izba 2 | stockade or tower, barred door | warm room, armoury, bunks, lookout |
| fisher and reed-cutter | the remnant lake, the tugai | khata 4, soddy 3, burdei 3 | boat shed, reed stack | warm room, net store |
| salvager | the beds' fast-drain band | soddy 3, burdei 3, khata 2 | plate shed or hatch door | warm room, workshop |
| outlaw (Broken-Kin) | coulees, the west bed's fringes | burdei 4, koshki 3, soddy 2 | barred door, no road window under 1.8 m | warm room, store, lookout |

**Civic (four fixed plans):** the waystation (a dvor with an Iziz veranda, a stable range and a Jimjam brick stove room, on
the old Izani road); the shrine grove (the Pantheon's carved pillars round a kapliczka, columnar basalt among the wooden
ones); the post mill (a timber post windmill on a basalt plinth; the basin's median wind is 228 W/m2); the muster house (a
koshki tower and a long hall, the company's arms and bell).

## 7. Rules, record, interiors

**Rules** (plain functions, `validate`):
- no roofed span over 4.2 m, or 4.8 m on a log cell;
- sod roofs only on `sod`, `rubble`, `column` or `rammed` walls; no flat earth roof on `upland` ground;
- every house has one warm room with a stove, and every stove a chimney, funnel or smoke hole;
- carving only on board parts; at most one carved board on a `poor` house;
- `register: 'steppe'` takes log only for the warm room; `rustic` may take log on every cell of a `middle` or `rich` house;
- NBHULK parts only within reach of the beds; at most one plate shed a house;
- glass only on `rich`, one pane a cell;
- Jimjam brick only for stoves, chimneys and bands, and quoins on `rich`;
- `guard` is not `none` on about one homestead in four (over 10,000 seeds, 0.22 to 0.28), always on `veteran` and `outlaw`;
- caps: poor 4,000, middle 9,000, rich 18,000, civic 24,000 triangles (guess; measured in HF1).

```js
HLFR_MOD.house({id:'hf-3021', world:0, wealth:'middle', seed:3021, occupant:'farmer', ground:'silt', wet:.35, lean:'jimjam'}) ->
{id:'hf-3021', wealth:'middle', seed:3021, lot:{w:16,d:14},
 frame:{kind:'khata', module:.6, cells:[
   {id:'c0', x:0,   z:0, len:4.8, span:4.2, h:2.4, wall:'log',    use:'warm'},
   {id:'c1', x:4.8, z:0, len:3.6, span:4.2, h:2.4, wall:'turluk', use:'sleep'},
   {id:'c2', x:8.4, z:0, len:3.6, span:3.6, h:2.1, wall:'saman',  use:'store'}]},
 style:{ground:'silt', register:'steppe', age:'settled', wear:'patched', lean:'jimjam', guard:'none', occupant:'farmer'},
 slots:{'c0.S.0':'carved', 'c0.S.1':'nalichnik', 'c1.S.0':'shutter', 'c0.roof':'reed', 'c1.roof':'reed', 'c2.roof':'earth',
        'c0.ridge':'chimney', 'c1.ridge':'okhlupen', 'ann.0':'granary', 'ann.1':'byre', 'yard.S.0':'wattle',
        'dress.0':'shrine', 'dress.1':'dayMark', 'dress.2':'woodpile'},
 need:{front:1.8}, tris:7200}
```

The record's key and hash take `occupant`, `ground`, `wet` and `lean` (core/modhouse README: every option that changes the
house).

**Interiors.** `HLFR_MOD.interior(H)`: a kits/interiors item keyed `hl_fr_<wealth>@<seed>`, one body per cell inset by its
wall, a door at every door slot, culture `highlands-frontier`, `residence: true`, furnished from the Rustic set's catalog
pieces plus a stove with a sleeping shelf, a byre manger and an armoury rack (guess: 10 to 15 new catalog pieces). The kit
has interiors, so it runs `tools/asbuilt`, keeps `asbuilt/REVIEW.md`, joins `ASBUILT_NIGHTLY`, and counts its cut doors in
`globalThis.KDOORCUT`.

## 8. Core adoption

Builds on `core/modhouse` (the spec), `core/rand` (every draw by seed, slot and salt), `core/tags` (every house registered
before it is drawn), `core/door` (real leaves), `core/materials` (the shared table through `tools/textures/pack.py`),
`kits/interiors`, and `core/hamlet` for placement (HF4). No new PRNG, noise, sky or harness; `tools/check_core_use.py` runs
before each step is called done.

**As built in HF0.** The record keys parts by slot type (`w_`, `d_`, `win_`, `r_`, `fl_`, `rg_`, `an_`, `y_`, `dr_`); the plan's
"ridge and top" slot is two, `<cell>.flue` (chimney, stack, smoke hole, funnel) and `<cell>.ridge` (okhlupen, rozetka, sod
stones). Sod roofs also sit on log walls (the Rustic turf arestue). The guard is drawn with the frame, so the annex sites
always hold what the occupant and the guard need. Lots: poor 20 x 16, middle 24 x 22, rich 30 x 28 m. Measured over 10,000
seeds a wealth: guarded 0.25 to 0.27, record triangles at most 3,040 / 4,300 / 5,250 (the drawer adds the shells' detail).

## 9. Steps

| Step | What | Done when |
|---|---|---|
| HF0 (done 2026-12-10) | `88p` record; `tests/test-hl-frontier.js` (`T.neg`: a 5 m pole span, sod on turluk, a guard rate off its band) | every rule holds over 10,000 seeds a wealth |
| HF1 (done 2026-12-10) | the Highlands kit reads `kits/north-basin/materials.json`; `88q`, `88r` for `burdei`, `soddy`, `khata`; a `frontier` row on the Highlands sheet; a headless draw test | 24 seeds a wealth draw, under the caps |
| HF2 (done 2026-12-10) | interior item, per-cell shell, `tests/test-hl-frontier-interiors.js`, the as-built pass | every door into a room, every room reached |
| HF3 (done 2026-12-10, SwiftShader) | `izba`, `dvor`, `koshki`, the NBHULK annexes, the four civic records; `verify.py --assert` on a GPU lane | rows verify; the owner looks at one shot a row |
| HF4 (done 2026-12-10) | a `core/hamlet` extension takes `hl_fr_*` keys with occupant, ground, wet and lean | a lot draws the same house build after build |

**As built in HF1.** Dilihan's frontier pattern, not a row on the Highlands sheet: the frontier has its own page,
`dist/highlands-frontier.html` (`python3 tools/build.py kits/highlands --frontier`, manifest `build-manifest-frontier.json`),
which binds the `highlands` pack and the `northbasin` pack (`88x5-nb-matlib-pack.js`) side by side, so no other Highlands,
Roketstad, Reed Lake, Dalab or Ys page changes and nothing waits for the ride-along. The planner `88q` (`[G data]`) does
what the planned `88q` parts file would have, as plain primitives a Godot importer can read; all six frames draw already
(HF3 keeps the civic records and the asserts on a GPU lane). The cells are solid masses with run roofs (gables, reed hips)
until HF2. Measured over 3,000 seeds a wealth: planned triangles at most 2,756 / 3,588 / 4,344, every primitive on the
ground and inside its lot (`tests/test-hl-frontier-draw.js`). `verify.py dist/highlands-frontier.html --assert` passes
(SwiftShader): 54 houses in nine rows, every frame, 12 north-basin sets bound, no overlaps. Two notes, both fixed in kits/north-basin (3a13957fd, 2026-12-10): the shared `wattle` set was a magenta-keyed cut-out, so the wattle fence was drawn in `reed` (now the solid `fibre.cane` weave, and the fence is wattle again); the basalt set read near black (now tinted lighter).

**As built in HF2.** `HLFR_MOD.interior(H)` (88p) is a kits/interiors set item with explicit rooms: one room a cell storey,
its outline the wall's inner faces (a wall alone on its side is inset by its thickness, a wall two cells share is centred
on the line), street doors at the inner face, a tree of inner doorways (0.8 m) over shared stretches of 1.4 m or more, and
a tower's storeys joined by a ladder fixture in each. Rooms are at least 2.2 m clear and a one-room home 3 m long (a new
rule; the soddy and burdei spans and the izba and koshki lengths grew to meet it). The planner draws the walls hollow, a
box a side with every opening cut out, a plinth, a floor (boards in warm, sleeping and tower rooms, rammed earth else), a
board ceiling under pitched roofs, the hip ends risen from the wall tops, the tower's floors with a hatch and its ladder.
No black voids: felt and hide doors are rolled up over the opening, barred doors keep their bars beside the door, the
hulk hatch is NBHULK's part without its dark backing, the annexes' doors are plank. `targets/frontier/94f-hlfr-furnish.js`
furnishes every room to the residence rule (three tries a house); the leaves are unlocked core/door leaves and every
planned door is cut (`KDOORCUT`: 158 of 158). `tests/test-hl-frontier-interiors.js` (300 seeds a wealth: doors on the
outlines, every room reached by doors and ladders, every planned door cut, the residence rule). The as-built pass
(`tools/asbuilt`, adapter `highlands-frontier`; `asbuilt/frontier/`, in `ASBUILT_NIGHTLY`, budget in
`tools/asbuilt/budgets.json`): 155 rooms from 70 entrances, none cut off; the gated counts all 0 but one small stable
the catalog leaves empty. Not gated and kept: 52 unclaimed volumes (the annexes and sheds drawn solid: reed sheds, turf
banks, woodpiles, log stores), 11 street doors whose way out lies under an eave (a burdei's turf hip, a lean-to) and 3
"architecture in a room" (a shingle eave over a dvor wing; two poplar posts). `asbuilt/frontier/REVIEW.md`.

**As built in HF3.** `88s` (`HLFRCIVIC`, `[G data]`) makes the four civic buildings round a homestead found by the seed
search: the waystation (a rich, Iziz-leaning farmer's dvor with a veranda and a stable range, troughs and a board), the
muster house (a veteran's koshki on basalt, with a bell frame, a flagstaff and a drill ground), the shrine grove (a ring of
carved pillars and basalt columns round a kapliczka, poplars) and the post mill (on a basalt plinth, its sails a cross).
One def `hl_fr_civic` (4 variants) and a Civic row; `verify.py --assert` checks every kind is drawn and no lot outgrows the
def. The GPU-lane verify is still owed (this cloud session has no lane; SwiftShader passes).

**As built in HF4.** `core/hamlet/ext/26-hamlet-highlands-frontier.js` (opt-in): the row `highlands_frontier` (foci
farming, ranch, fishing, salvage; every key a declared box the size of the kit's lots) and
`KHAMLET.highlandsFrontier(village, spec)`, which gives each house record `{wealth, seed, occupant, ground, wet, lean}`
for `HLFR_MOD.house` and each civic record `{kind, seed}` for `HLFRCIVIC.civic`. The seed is `KRAND.hash` of the world
and the record's id, so a lot draws the same building on every build and whatever else the page holds; the occupant
follows the focus (15% of the poor outlaws, 35% of the rich veterans); a spec may pin ground, wet and lean.
`node core/hamlet/ext/test-hamlet-highlands-frontier.js` (14 checks).

## 10. Texture gap: sod-block walls

No library set shows a wall of cut sod blocks. Proposed for `core/materials/PROMPTS-NEEDED.md` (through the shared kit's
table), `wall.sod.blocks`:

```
Seamless tileable texture, square, 2048x2048. Orthographic front view of a
flat wall filling the whole frame edge to edge. Flat, even, shadowless
lighting, as if scanned: no highlights, no vignette. No perspective, no
objects, no text, no border. The left edge must continue into the right edge
and the top into the bottom. Material: a wall laid of cut prairie sod blocks
in staggered courses, each block about 60 cm long and 25 cm high, grass side
down; dark brown loam faces matted with pale dry grass roots, the joints
packed with loose soil, a few dry grass tufts sprouting from the joints, edges
slightly slumped and rounded by weather. Muted natural colours.
```
