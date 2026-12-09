# core/world: the open world's runtime

The scale model's land at 1:1, streamed, with the biome kits' flora on it. This is one copy that every open-world region
(`openworld/<region>`) and every settlement placed on the map reads in place. It became a core module on 2026-11-09, at
the owner's word (`openworld/PLAN-SITES.md`, "The owner's answers"). It was moved unchanged from
`openworld/isle-demo/src/world/`, which had taken it from the retired `openworld/little-demo` in October 2026. Every
page that reads it came out byte-identical after the move.

| Fragment | Tag | What |
|---|---|---|
| `00-head.html` | [web] | the page shell; a region's `build.py` swaps in its title and caption |
| `40-world-smooth.js` | [G data] | `WSMOOTH`: the smoothing that takes the scale model's linear artifacts out of the land ("Smoothing" below): `heights` (along the contours, at the cut), `river` and `line` (the curves a smoothed region carves). A smoothed region's build lists it before `41` |
| `43-world-relief.js` | [G data] | `WRELIEF`: the land below the model's 2 km (`PLAN-RELIEF.md`). So far: terraces only on caprock (`bench`, P1), the erosion filter (`erode`, P2) and the peaks (`peaks`, P5: by the style's `peak` and 41's `PEAK` grid); every overlay's style is `41`'s `BIOME_GROUND`. A region with region.json `relief` lists it before `41` |
| `43b-world-landforms.js` | [G data] | `WLAND`: landform records (`PLAN-RELIEF.md` P4): KSTACKS bodies placed per 2 km cell by the land style (buttes on caprock, kopjes, inselbergs, hoodoos, towers; by overlay, the High Rift's tension fissures, carved) and a region's pins (`WLAND.pin`: Pinnacle's rock), folded into `H` from per-body rasters. A relief region lists `core/terrain/37-core-stacks.js` and it before `41`; its bakes read them through `world_data.py` `LAND_JS`, `PINS` |
| `44-world-streams.js` | [G data] | `WSTREAMS`: the small streams (`PLAN-RELIEF.md` P3): `trace` (the network on a grid, run by `bake_streams.py` after the cut), `decode`, `rebed`, `check`. A region whose region.json has `streams` lists it before `41`, which carves them (`WORLD.streams`, `streamAt`, `streamWater`) |
| `golden-relief.json` | data | the relief modules' golden vectors (`PLAN-RELIEF.md` P9: 40, 43, 44, 43b on fixed inputs, to 1e-6), checked by `test-golden-relief.js` (`--write` after a change meant to move the land): the bar a Godot port meets |
| `43m-world-micro.js`, `wmicro.gd`, `test-micro.js`, `PLAN-MICRO.md` | [G data] | `WMICRO`: the land a DEM shows below ~1 km (the owner, 2026-11-16, with the World Menagerie's DEM builds as the bar): hills by style (`hill`, gradient noise), the drainage (the erosion filter in six octaves 800 m to 25 m, replacing `WRELIEF.erode` in a relief region, flat floors), the grain by the slope. A relief region takes it by listing it after `43-world-relief.js` (`relief.micro: false` turns it off) |
| `wrelief.gd`, `wsmooth.gd`, `wstreams.gd`, `wland.gd`, `wrelief_test.gd` | GDScript | the twins of `43-world-relief.js`, `40-world-smooth.js`, `44-world-streams.js` and `43b-world-landforms.js` (on `core/terrain/kstacks.gd`) (`PLAN-RELIEF.md` P15), every key of `golden-relief.json` checked in Godot 4.7.2: copies in `godot/tests/relief/` (`godot/tools/sync_core.py`), `godot --headless --path godot --script res://tests/relief/wrelief_test.gd` |
| `41-world-fields.js` | [G data] | `WORLD`: the region's rasters decoded into the land. It holds:<ul><li>`WORLD.H(x, z, minWave)`: the model's heights, synthesized relief, scarps, river channels and `landHook`;</li><li>the water (`water`, `lakeWater`, `riverWater`);</li><li>the fields every kit reads (`at`, `fieldsFrom`);</li><li>`townW`, `clearHook`, the climate's colour.</li></ul> |
| (`41-world-fields.js`, its end: 41t until 2026-11-24) | [G data] | `WTOWN`: a town's own water with its ground (WORLD_DATA.towns, `bake_towns.py`): inside its footprint the town's water mask decides the water (`lakeWater`, `waterBodyAt`), its water joins the model's body at its level (one body, the mask taking it in), its river is served by `riverWater`, the model river it joins is cut outside the band and led in by a carved link; `drawn: false` keeps 41 from sinking the ground 3 m. `WTOWN.check()`: the shore against the page's trace, the river, one body. Folded into 41 at Stage 8 B7 (T24): every page that reads 41 has it; it acts only on a town with `water`, and `W.water` reads its wrapped calls (41t's own `W.water` dropped the streams and tarns) |
| `41l-world-landforms.js` | [G data] | `WLAND`: the scale model's landform records under a cell (`DATA.landforms`, carried by `extract_region.py` into region.json) stamped at 1:1 through the land hook: island, islet, stack, shoal; water (edit_513's forms page, narrows and strait as one field: the bed set to the record's profile, the coarse wet cells beside closed to its width; river left to 41's named river) and shelf (the page's bed for the water it names); bench (a level terrace cut into a slope: w_m by l_m at `rotation`, level at level_m, the uphill side cut and the downhill filled within a batter, `batter_deg` or `batter_run_m`, its toe blended over `skirt_m`); or an outlined bench (2026-11-24, Hook's ground): `outline_px` a polygon in place of the rectangle, its edge wandering by up to `wobble_m` (seeded by the record's id) except along `keep_edges` (a quay or wall held as drawn), the batter divided by the wander's gradient bound so no face is steeper than asked (the bound's noise sample may be stated in the record, `wg_n`, written by `node core/world/landform_wg.js <region.json>` so a page does not sample it at load; `WLAND.check` samples it again and fails one that differs); any bench may be `fill_only` (it only raises: a drowned shelf, a coastal strip that leaves the hills behind it) or `cut_only` (it only lowers: a drowned quarter that leaves deeper water as it was); an outlined one may carry `dome_m` over `dome_run_m` (a rounded hill, not a flat top); `WLAND.benchD(B, x, z)` its distance; `WLAND.check()` (a bench's level or dome, batter, toe and its cut and fill, max and mean; each bench judged on the ground as it stood once it was stamped, the benches up to it in the records' order, a face allowed the steepest batter of the benches reaching it; `steepAt` the first face over its batter) |
| `42-world-roads.js` | [G data] | `ROADS`: least-cost routing on the land at a held grade; the carriageway shaped into the ground |
| `44c-world-coast.js` | [G data] | the coasts on core/coast (`KCOAST`, `core/coast/README.md`): at init each water body gets a coast field, `landHook` is chained (the coast's profile, sign-safe, then the region's own hook), each body's mask is redrawn from the field, the fields `coast`, `coastC`, `coast:<class>` join `WORLD.FIELDS`, `WORLD.ground` takes the coast's colour bands; a town's ground and a region's `WORLD.coastKeeps()` keep their coast; the region's sub-cell `landforms` (region.json, from the scale model's `model/data/landforms.json`) are stamped as islands by the body they stand in. `WORLD.coast` {list, at, stats, check}. Listed after the region's `43-*`, with core/mask (25, 27) and core/coast (30) before 41 |
| `45-world-host.js` | [web] | the renderer, scene and frame loop the world draws into. The weather (Stage 8 V9, `STAGE-8/G-weather.md` W2): `HOST.weather()` binds core/atmos's `ATMOS.bindWeather` once (98 calls it after the LATE modules) with the region's climate from its kits (cold or ash if any kit is, dry only if all are; a `WORLD_KITS` entry's or `WORLD_CONFIG`'s `climate` overrides), the terrain as its wet ground and the rain cover round the camera; it starts `clear`, `?weather=<mode>` opens in another. `HOST.shade(mat, {porosity})` gives `ATMOS.cloudShade` to the ground (81) and every flora and floor material (84's `worldMat`), only with the shared sky's clouds on the page. A build that lists no weather fragments (`core/atmos` `89-atmos-4-weather.js`, `89-atmos-9-host.js`, `host/89-atmos-e-weatherhost.js`, `fx/89-atmos-fx-raincover.js`) draws as before. `node core/world/test-weather.js` |
| `80-world-sky.js` | [G native] | the sky and light. W8 (`STAGE-8/G-weather.md` section 6, 2026-11-24): where the build lists core/atmos's sky (`sky/89-atmos-e,f,g`, `host/89-atmos-h-skyhost.js`), `SKY_SHARED` draws `ATMOS.sky` at the camera's place on the scale model (`WORLD.px - 272`, `WORLD.py - 330`, re-sited every 20 km), writes the sun, the hemisphere, the exposure and the fog's colour (the density stays 98's law), and `SKY.render()` draws the sky, the volumetric clouds (where listed) and the world; with the cells (`wx/`) the region opens in the moving weather ('live'). `WORLD_CONFIG.sky` (`preset`, `cover`, `cloudBase`, `nightFill`, or `false`), `WORLD_CONFIG.cells` (options, or `false`). A build without the sky keeps the painted dome (`SKY_PAINTED`) |
| `81-world-terrain.js` | [web] | the terrain tiles (the land drawn, coloured by `WORLD.ground`). The ground reads its strata only where the rock's weight can move the colour (over 0.004, 2026-11-16): 3-5 ms of the Arc 140T's frame over land without rock |
| `83-world-water.js` | [G data] | the water levels |
| `83w-world-seas.js` | [web] | the seas and lakes drawn; with core/water/farbed listed, each body's far bed (no straight edge at the shore window) |
| `83s-world-streams.js` | [web] | a relief region's wet streams drawn: core/water flow ribbons built a kilometre piece at a time near the camera (`STREAMW`; `PLAN-RELIEF.md` P3). A build with streams lists it after `83w` |
| `88l-world-landforms.js` | [web] | a relief region's landform records in core/tags (class `feature`) and on the minimap (`PLAN-RELIEF.md` P10). A build with records lists it after `88s` |
| `84-world-nursery.js` | [web] | each kit's species grown as variants (`KIT.make`, `KIT.grow`) |
| `84i-world-impostors.js` | [web] | opt-in: a kit whose registry entry asks (`impostor: {lv, variants, grid, cell}`) draws its far level as the biome core's octahedral impostors (`core/biome/34`), baked once per species and variant from the tree the nursery grows at `lv`, written with the world's logarithmic depth. A region lists it after `84` (Pinnacle does, for the hyperjungle) |
| `85p-world-pregrow.js` | [web] | opt-in: every prototype the region's kits can ask the nursery for (species, variants, levels, saplings) queued at load behind the streaming's requests, so the loading curtain waits for them and no flight stalls on a kit's first tree. A region lists it after `85` (Pinnacle: 152 prototypes, 0.7 M triangles, under a second) |
| `85-world-flora.js` | [web] | the flora tile by tile, seeded by cell with `KRAND.hash` (the same tile in any order) |
| `86-world-floor.js` | [web] | the kits' floor patches under the zones |
| `87-world-places.js`, `88-world-towns.js` | [web] | the "Go to" list and the scale model's settlement markers |
| `48s-world-sites.js`, `88s-world-sites.js` | [G data], [web] | `KSITES`: a region's sites planned (camps, hamlets, roads, links and their stops, ways to a point); drawn |
| `48w-world-camps.js` | [G data] | `KWCAMPS`: the pitched tent camps of any people (Stage 8 T26), laid by registered formations and baked into the site plan (version 2); 88s draws them. Below, "Pitched camps (KWCAMPS)". `node core/world/test-world-camps-core.js` |
| `42b-world-bridges.js`, `88b-world-bridges.js` | [G data], [draw] | `BRIDGES`: where a laid road crosses a named river, a span of deck the ground is not shaped under, so the river runs on (a BRIDGE record: slab, arch, a row of arches or a viaduct, by its length and height; its piers; its builders' culture); drawn in stone, tagged, checked (`_bridges.checks`) |
| `42k-world-caverns.js`, `88k-world-caverns.js` | [G data], [web] | `WTUBES`: a region's lava tubes (`SITE_SPEC.tubes`) planned as records under the ground and drawn with core/terrain's `KCAVERN` near the camera, the ground opened only at their portals and skylights; the walker (90's G) goes in and along them. Below, "Caverns" |
| `48t-world-travel.js` | [G data] | `KTRAVEL` (S5 of `core/simulation/PROPOSAL-LONGSONG-PINNACLE.md`, 2026-11-11): travel on the baked links of one or more regions: a node for each site and stop, a stretch between stops with its climb, descent and bridges; per-stretch minutes at a column's pace (Tobler's rule normalised to the flat); multi-hop paths; the nights at the inns and rest stops, or camped where the day runs out. Read by the sim's hosts and core/camp, not drawn. `node core/world/test-travel.js` |
| `49r-world-resources.js` | [G data] | `WRES`: the region's resources. The scale model's geology (`kits/resources/data/geology.json`, cropped to the region by `world_data.geology_crop`, read through `KRES`) and farmland from the world's fields: `census`, `markers` (the richest mining, farmland and unique spots), `layers`, `assess(x, z, reach)` |
| `89r-world-resources-map.js` | [web] | the "resources" panel: the census table, a map of any layer with the markers, the markers' list and beacons; the markers join `MAP_MARKS` ("Go to", the minimap) and the layers `MAP_LAYERS` (the minimap's overlays) |
| `90-world-camera.js` | [web] | the camera, the minimap (its overlays: Köppen, biome regions, a page's `MAP_LAYERS`), "Go to", the inspector, the polygon tool, `pick` |
| `91-world-probe.js` | [web] | the camera, the probe and its checks (`_api.hostChecks`: order-free seeding, land continuous, nothing in water, spacing across tiles, roads, towns, no NaN) |
| `93-world-propose.js` | [web] | "propose": place a new site on the ground or the minimap, name and type it, see its ground and resources (`WRES.assess`), keep it, export it or send it to the edit queue; `tools/scale-model/propose_site.py` takes it into `openworld/SITES.json` and the scale model |
| `94-world-export.js` | [web] | the region through core/export (GODOT-PLAN.md M7, opt-in: a build lists it after core/export 07, 09, 10): the parts' registries (88s, 88b) as one page registry (ids `<part>:<id>`), the terrain (WORLD.H and WORLD.water on a grid `WORLD_EXPORT.step` apart), and the scene in the box as items and buckets (the villages' pieces, the bridges by their records, the flora round the camera; not the terrain, water, sky or beacons). A floating origin (2026-11-16): the meshes are written about the case's own origin, the flora's floating origin (85) where it is drawn near the box, else the box's centre (`WORLD_EXPORT.origin`; core/export README, "origin"). The flora's pools (85) are core/tags item sets in a `flora` part, registered when the export reads them, so every plant carries its uid (`KTAGS.uid('flora', key, position)`). `openworld/oidong-highrift/tools/godot_case.py` drives it (`tools/harness.py export --before`) |
| `98-world-start.js`, `99-tail.html` | [web] | start-up and the page's tail |

**Resources and proposals in a region's build:** list `('resgeo', 'geology')` (a generated fragment:
`world_data.geology_fragment(DATA)`), `world_data.RES_FRAGS` (kits/resources' `42r`, `45r`), `49r` and `89r` before
`90`, and `93` after `91`; its verify calls `verify_world.resources(pg, V, out, fails)` (the census and markers, the
proposal tool, each with a negative, and a shot of the panel). `python3 core/world/bake_sites.py <region> --resources`
writes the census and markers to `plan/resources.json` (what Godot reads).

**Who reads it:**
- `openworld/isle-demo/build.py`: all of it (`WORLD_SRC`);
- `settlements/isle-demo/build.py` (the site planner and the city page): `41`, `42`;
- `settlements/pinnacle-rock/build.py` and `settlements/longsong/build.py`: `41`.

A new region's build lists it the same way.

**How a region uses it.** A region supplies:
- its data: `region.json` and the rasters, written by `tools/scale-model/extract_region.py`;
- its fields (the isle demo's `43-world-isles.js`);
- its config (`46`: the settlements, "Go to", views);
- its kits (`47`).

Settlements change the land only through `WORLD.landHook` (ground deltas, eased at their edge) and keep the flora off
through `WORLD.clearHook`. `openworld/PLAN-SITES.md` section 3 has the plan.

**Sites** (`48s` plans, `bake_sites.py` bakes, `88s` draws): a region's `SITE_SPEC` names camps (core/camp, the Beast
Riders' `BR_CAMP`), hamlets (core/hamlet: a row's `kit` picks the drawing, `88s` `VK`: `xanadu` through `XAK`, `iziz`
through the isle demo's `IZV` bundle and its instancer) and roads, joined or not, and `links` between its towns, and `ways` (opt-in, 2026-11-16: a road from a town, or one of its villages, to a point, routed as a kept link and ending at the cut's edge, `short`, while the point lies outside it; Thalaba's expedition road toward Godshearth's Spillway) (`keep`: routed in hops inside the polygon, off rivers' beds; `stops`: an inn every
`every` m of road and a rest stop between, drawn as one-building villages; a stop with no ground is a `gap`). The bake
reads the kits' declared boxes from their source (`ASSET`, `XA.def`, `VERN.def`); a new village kit adds its records
there and an entry in `VK`. The bake plans on the land the page draws: 41l and 44c (the coasts) only when the region's
`build.py` lists them (2026-11-16: oidong-highrift takes no coast, and planning on coasts it never drew made the bake and
the page's plan differ). A region's own shaping of its land that the plan must see (a `WORLD.landHook`) goes in its
`src/48-world-site.js`, which the bake reads (oidong-highrift's OHR_CUT: Strongbow's face).
there and an entry in `VK`. A hamlet's spot may be `px` (the 5.1 canvas) as well as `near` or a bearing. **A village its own
page laid** (opt-in, 2026-11-22: Gihon's Landing on core/city, over core/hamlet's 500) is a hamlet with `laid` (its records and
lanes in its own frame), `px`, `shift` and `turn`: `48s` `laidVillage` puts it on the world as it is, searches nothing, keeps each
record where the world's ground takes it and lists the rest as `dropped`; a record `on: 'water'` (a pier's run, a light, a boat)
stands on the water at the village's `level` (`88s`: its deck over it, a footing to the bed, a run stretched to its `len`). The
bake loads a region's `src/NN-site-*.js` (such records, generated) before its spec, and the Xanadu row by name
(core/hamlet/xanadu/23), which a spec registers as a row of its own.

**A site's streams** (2026-12-01; the owner: "we should be able to have streams on sites if they are integrated into the
design"). The streams' tracer does not dodge a site; the site takes in every carved stream run within its core
(`KSITES.coreOf`: the spec's `core` m, else a city 800, a town 500, anything else 250; runs from 41's `WORLD.streamsNear`) as
a CHANNEL in its plan record (`site.channels`): the course walled in stone (`bank` from the centreline), a culvert or bridge
wherever one of the site's roads meets it, and a footbridge where it passes the site's own point, which stands on it.
`KSITES.channelAt(plan, x, z)` names the channel and crossing at a point; `KSITES.check` fails a road meeting a channel with
no crossing, the point in a channel with no footbridge, a building within the walls; 88s draws the walls and the crossings
and checks that every stream through a site's core is one of its channels (negative `channels`). A site with no stream in
its core is planned as before. `node core/world/test-site-channels.js`.

**Pitched camps (KWCAMPS)** (`48w` lays, `bake_sites.py` bakes, `88s` draws; Stage 8 T26, 2026-11-24; the owner: "there could be
many options here. add as much flexibility as possible"). A camp pitched for a season and struck at its end, of any people: an
army's lines, a caravan's halt, a prospecting camp, a fair, refugees. Everything about one is open and data-driven; the full
record shapes are in `48w`'s header.
- **Formations are a registry**, not a closed list: `KWCAMPS.formation(name, fn, {R, check})`, `fn(spec, ctx)` a plain function on
  records returning tent slots (`{id, key, v, kind, x, z, ry, w, d, h}`, the door +z), with `R`, `gate`, `hedge`, `short` and its own
  fields. Shipped: `ring` and `horseshoe` (core/camp's `KCAMP.pitch`), `halt` (`KCAMP.halt`: `formation: 'laager' | 'line'`),
  `line` (two rows facing a lane from the way in, the chief's at its head) and `cluster` (households round their fires on a
  sunflower spiral). `ctx` hands a formation the camp's seed (`unit(i, salt)`: KRAND, never a draw count), its site and way, its
  program and tents with their boxes (`program()`, `tents()`), a placer filed in core/space (`place(gap)`: `fits`, `put`, `first`;
  KCAMP's oriented boxes and ground test), `enclose` (a hedge round the slots, its gate on the way) and `pens` (downwind). A region
  or a kit registers more (`tests`: a `spokes` formation).
- **Where a camp sits.** In the baked plan: a site's spec `camps` entry with a `kind` is laid beside the Beast Riders' bands in its
  site's `camps` (a band has no `kind`); the region's own list, `SITE_SPEC.camps`, goes to the plan's top-level `camps`, each
  camp naming its site (`site` + `near`), a point (`at`) or a place on the 5.1 canvas (`px`). A camp whose point the cut does not
  hold yet goes to `uncut` (not an error). Such a plan is **version 2**; a region with no tent camp is planned exactly as before and
  written as version 1, so its baked hash stands. A reader takes the camps through `KWCAMPS.of(plan)`: a version 1 plan has none.
  A tent camp gets a road from its gate only when its spec says `road: true`. `KSITES.check` checks every tent camp (whole, no two
  tents within half a metre, on good ground). A page whose bake predates its camps and carries the region's `WORLD_CAMPS` plans them
  at load (`88s`), as xanadu-oidong-highrift's region-local 48t did.
- **People** come from whatever the region gives: a count, a census record (`{pop}`), core/camp's census of a program
  (`{census: {culture, program}}`), or a provider the region registers (`KWCAMPS.people(name, fn)`, spec `{provider: name}`); the
  tents program (`KCAMP.tentProgram`) follows them (a sleeping tent to every `sleepers`, 8). core/world knows no region's tune:
  xanadu-oidong-highrift registers `xan-tears` (XAN_TUNE.tears.camp) in its `src/48c-camps-xanadu.js`.
- **Seasons**: an optional `when` (`season` is its old name): year-day windows (a range across the year's end wraps), a calendar's
  named window (`KWCAMPS.calendar(name, fn)`: xanadu-oidong-highrift's `xan-tune` reads XAN_TUNE.calendar), a registered rule
  (`KWCAMPS.when(name, fn(yearDay, args, camp))`), or a function of the day (registered as the rule `camp:<id>`, so the record stays
  JSON). Absent: always pitched. The host reads `KWCAMPS.inSeason(camp, KWCAMPS.yearDay(clock.day))`.
- **Tents and their boxes**: a slot's def and dress come from core/camp's (role, culture) map (`KCAMP.tentFor`; a people the Tents
  kit has no dress for falls back to `generic`, and the slot's `fallback` says whom). Its box (`KWCAMPS.boxOf`): the Tents kit's
  bundle on the page (`TNK.box`, kits/tents/tents_bundle.py), else the kit's table read in place (`tnDims`, which the bake reads),
  else a region's own (`KWCAMPS.kitDims(name, fn)`), else a **pending box** by the def's size (core/hamlet's pattern: a stand-in by
  design, `pending: true`, never a failed bake). The camp's `boxes` says which.
- **Works and marks**: `works: [{rule, ...}]` through `KWCAMPS.works(name, fn)` (shipped: `bed`, n pieces down the strongest flow's
  bed, the world's own `flow` field; `scatter`, n round the camp on good ground; `beside`, one beside each work of a kind);
  `marks: [{as, role, near}]` flags the role's tent nearest another role's (the Tears' gold room); `after: [hook]` runs a
  registered hook on the laid camp; `struck: {hedge, works}` names what stays when it is struck; `escort` lays a second camp beside
  it, across the way.
- **Drawing** (`88s`, "the pitched tent camps"): every tent, hedge and work registered in core/tags (build `<region>:camps`) before
  it is drawn; the flora and floor kept off a disc round each camp; within FULL of the camera the Tents kit's own tents (`TNK.proto`,
  one per def, dress, role and trade, instanced) when the page carries the bundle, else each tent its form's mass in its dress's
  colours; a pending box a plain box. Pitched and struck by the world clock's year day. `window._worldCamps.checks(neg)` (verify:
  whole, its form, in its season; negatives `plan` and `season`).
- **A region adopts it**: list core/camp `10`, `20`, `30`, `50`, `kits/tents/src/33-tn-table.js` and `48w` (after `48s`), then its own
  registrations; name those in its `build.py`'s `CAMPS_JS` (paths from the repo root), which `bake_sites.py` reads too, so the
  bake and the page plan on one set of files; put the camps in `SITE_SPEC.camps` (or a site's `camps` with a `kind`) and rebake.

**A town's own ground** (`openworld/PLAN-VOTH.md` section 3, Layer 2; Voth the first case, 2026-11-11). A settlement whose
layout is keyed to its page's ground (its shore, its river) hands that ground to the world instead of being rebuilt on it:
- `python3 core/world/bake_towns.py voth` runs the page's terrain code in node, read only (Voth: `src/10-core.js`
  terrainH, the shore trace of `15-shore.js`, the site editor's edits replayed from `site/voth-site.json`), and writes
  `openworld/towns/<town>/`: the ground every 10 m (16-bit PNG), the water mask (the page's water polygon, the river's
  channel, the edited ground joined to them), `town.json` (frame, R, band, river, shore trace, stats). `--check` says
  whether the files are behind the page's sources;
- a **closed** town (`'kind': 'closed'`, 2026-11-16: Phēr, `settlements/pher`) has its ground as a closed-form function of
  its page: the bake runs only the page's own fragment and reads its `ground` (height, the water at 0), `frameFn` (the turn
  `rot`, the page point on the pin `centre`, the lift `y0`), `shoreFn` and `streamFn`; the grid stands round the centre, the
  shore trace is where the ground crosses the level, the stream is the town's river. Its record carries `rot` and `y0`
  (41 buildTowns takes a fixed lift: the page's heights over its water at 0);
- a town's river marked **`over`** (2026-11-16: Phēr's Swīṭ Siṭrīm, down its wall) runs above the town's water at its own
  height: WTOWN sets its water 0.6 m over the world's ground at each point (never climbing downstream), serves it in its
  channel (`riverWater`, its half-widths) and draws it as its own line (`riverLines`, or on down the link when joined).
  A join needs the model river's water at the cut over the stream's head: where it is not, `WTOWN.check` counts the link
  a climb and fails. An over-level river's link holds its water just over the band's eased ground (41 eases the band after the
  link's carve) and falls to the town's stream at its end, a cascade into its gorge. A town's `linkOut` (default 300 m) moves the cut further out than R + band: Phēr's 2,300 m, where
  the model's 2 km cells have not yet begun its stream's fall to the wall's lip;
- a region's build puts `bake_towns.record(town, region_meta)` in `WORLD_DATA.towns` and lists `41l` after
  `41`; 41 takes the ground (`buildTowns`, `townAt`) and, in WTOWN at its end, the water, river and body. A region that names its towns
  in `openworld/SITES.json` (its row's `"towns"`) has them in `core/world/bake_sites.py`'s plan too (`towns_data`), so the
  villages and roads are planned on the town's ground as the page draws it (opt-in, as `41l` is: a build that lists it);
- `node core/world/test-town-water.js` tests WTOWN and 41l on a made-up region (with negatives), and 41's sample (`WORLD.at` a copy, `WORLD.atShared` one shared record for hot loops) and a kit on a list of overlays; `node core/world/test-landforms-41l.js`
  tests 41l's bench and pancake_dome kinds (named apart from the relief's `test-landforms.js`, which tests 43b's WLAND) (level inside, the batter, far ground untouched, the other kinds unmoved);
  the outlined bench: its wander bounded, a kept edge exact, fill_only, cut_only and the dome, each with a negative; a bench
  stamped over by a later one judged on its own ground);
- `python3 core/world/town_view.py voth [--shots] [--reach-km 30] [--model <another checkout's model/data>]` cuts a scratch region round the pin, runs `WTOWN.check()` and
  `WLAND.check()` on the real town in node, builds a viewing page, and with `--shots` takes the same views on the town's
  page and in the world side by side (GPU, under the harness's lock). It writes nothing in the repo.

**The world's ground under a town's page** (the other way round; Lāiṭwāl the first case, 2026-11-23). A town page that draws
its own near ground on the region's: `python3 core/world/bake_ground.py <region> --site <id>` (and `bake_ground.bake`,
`fragment`, `key` for a build) runs the region's own land chain in node, in its `build.py`'s order (core/rand, core/terrain's
relief, the rasters with the baked plan's roads and the model's landforms as the page's `WORLD_DATA` has them, core/mask,
core/coast, its land fragments from 40 (or 41) up to 45 with the core/terrain files listed among them, the region's `SITE_SPEC` for 44c's kept coasts after its laid villages (`src/47*-site-*.js`) on a stub `KHAMLET`, the geology), then samples
`WORLD.H` on nested grids round the site (uint16, 5 cm steps; a coarse level at its own minWave) and checks them, bilinear,
against `WORLD.H` at 400 points each. The page's fragment (`fragment(...)`: `H(x, z)` in world metres at metres from the
site, `water` at the points named) carries a few hundred KB, not the region's rasters. `settlements/lightwall/build.py` is
the worked example: it bakes at build into its `gen/`, skipping the node run (~30 s: the coasts' init) while the key holds.

A town with no tile (`drawn: false`) is kept by `98-world-start.js` when the tiles cannot be fetched, and `88-world-towns.js`
draws only the towns that have one (2026-11-12).

41l is a fragment of its own (opt-in: a build that lists it); 41t was folded into 41 at Stage 8 B7 (2026-11-24, T24).

**A new region in `openworld/SITES.json` makes every region page that lists `SITES.json` stale** (2026-12-03 sweep), though
only their `build-inputs.json` changes: plan the rebuilds with the row.

**The nursery's keep-clear list leaked between prototypes** (2026-12-07 sweep). The nursery (`84`) grows every prototype at the
stage origin, and the world host kept one `BIO.host.obstacles` list for all of them: a floor patch's rocks at the origin made the
next tree's `limbOk` (`BIO.clearOf3`) refuse its boughs and crowns (bare trunks, floating crowns, by what grew first). Fixed in
1e1daed80 on `claude/xs01-terrain-d60096` (`45-world-host.js`: each grow starts on an empty list, and `world()` hands the world's
back; `test-nursery.js`, with a negative), not on `main` yet. Every kit that checks `clearOf3` / `host.obstacles` while growing
is fixed by it once its region pages are rebuilt and its Godot libraries re-exported (libraries exported before it may carry
the fault: oidong-flora, ehighlands, isle-demo). Hosts that grow at a fixed point without the nursery may share it:
`core/biome/34-core-impostor.js` (impostor bakes) and the vendored copies in `settlements/xanadu/src/86-bio-*`,
`settlements/screamers` 75/76, `kits/ancients` 75/76 and `kits/ancients/biomes-available`.

**The mid level's bough rods vanish at distance** (2026-12-07 sweep; open). The biome kits' lv 1 boughs are `rod` beams tapering to
8 cm (`rodsAlong(pts, n, r0, .08)`), drawn from about 110 m, where a pixel is 15 cm or more, so the 2-6 m leaf clumps float. The
xs01 branch wraps the Xanadu kit's grow in `49-world-xanadu.js` so a rod keeps at least 1 % of the tree's height (20 cm at most;
`test-xanadu-rods.js`), uncommitted at the sweep. Every kit drawing mid boughs with `rodsAlong` or a thin `beam('rod')` at lv 1
has it (oidong, hyperjungle, swbay, nwbay, the lowlands, highlands, nsemiarid, sedesert, ebadlands, eastabyss, rift,
crater-drylands, throne, nwouterwall). The general fix is a floor in the nursery or in `BIO.beam` keyed on the level, not one per
kit. A world-side wrapper like this one keeps a kit change's reach small (`49` reaches 3 builds; `biomes/xanadu`'s `55`, 16).

**Bridges** (2026-11-11; `42b` plans, `88b` draws; `tools/tests/test_bridges.py`). A region opts in with
`SITE_SPEC.bridges` (`true` or the planner's options: `{culture, clear, approach, ...}`). Every road and link it lays is
then bridged where it crosses a named river:
- The stretch over the water and an approach each side become a SPAN. 41 keeps its distance (the flora keeps off) but
  neither shapes nor paints the ground under it. The approach is long enough that the bank off the last laid segment
  cannot reach down into the channel.
- The road's height over the span is a deck that clears the water by 4 m. The grade is re-held up its approaches.
- A bridged region's links may cross a river's band. The router's own price on water (40 times its length) makes them
  cross square.
- A via point whose two hops double back on each other is dropped.
- A link can follow a line rather than the straight one: `guide` (5.1 px, the spec's own) or `net` (a route of the
  Ancient network, `openworld/network-proposal/net51.json`, fed in by `world_data.net_fragment`).

The plan gains `bridges` and each bridged road its `spans`. The probe judges a deck's grade, not its height over the
ground. A region that does not ask plans exactly as before.

**Caverns** (2026-11-16; `42k` plans, `88k` draws; `node core/world/test-tubes.js`; step W3 of
`openworld/xanadu-oidong-highrift/PLAN-TWINS-CROSSING.md`, the owner: "Build open world caverns now"). A region opts in by
listing core/terrain's `39-core-cavern.js` and `host/39e-core-cavern-draw.js`, `42k` after `42`, its spec fragment
(`SITE_SPEC.tubes = [...]`, after `48-world-site.js`) and `88k` after `88s`; `tools/fragment_needs.json` holds the order.
- **The spec is the region's, the shape is KCAVERN's.** Each tube is a polyline in scale-model pixels (the region's `fromPx`),
  a width and floor-to-crown height per span, a DEPTH (the floor under the ground, never a height: a sculpt can land under it),
  its openings (`portal`: the floor ramps up to the ground at its mouth; `skylight`: a shaft through the roof), halls, and
  chokes and skylights drawn by cell (`KRAND` on the cell and the index along the tube, never on draw order). Why
  `SITE_SPEC` and not the scale model's `tubes` (region.json): those are the map's records, generated and edited only through the
  scale-model queue, and their lines are not the ways walked (Route A is the Twins plan's itinerary, not `tube_xanadu_nw_09`'s line);
  the spec names the model record it details (`model`), as `SITE_SPEC.bridges` opts a region into bridges. More tubes are rows.
- **The plan** (`WTUBES.plan`, about 0.3 s for 244 km): stations every 24 m (6 m within 350 m of a portal), meandering by a
  position-seeded noise; the floor is the ground smoothed along the tube less the depth, lowered until every wall's ground holds
  the roof and the cover (4 m) over it, its grade held (8 %), and raised up a 25 % ramp to the ground at each portal. Each opening
  carries its holes (circles where the ground opens) and the stations whose cover it waives. `WTUBES.check` reads it all against
  the ground as it is now, so a sculpt that lands under a tube shows up as a failed check, not a hole in a hill.
- **Branches** (`join: {tube, at}`, 2026-11-16: the Strongbow feeder into A3 at the Hall of the Tally-Marks). A tube's end can run
  into another tube underground: the end point moves onto the other tube's nearest station, the floor is held level at that
  station's floor across the other's void (its half-width, or its hall's radius, plus 8 m: the walker treads the lowest floor
  there) and graded away from it. The joined tube is planned first whatever the spec's order; a check holds the two on one floor.
- **The ground as drawn.** The cavern is cut against `WTUBES.drawnGround(WORLD.H)`: 81's finest chunks exactly (H at 3 m detail on
  the 2 m lattice, each cell split on 81's diagonal). The terrain's finest chunks drop their triangles wholly inside a hole as they
  are built (88k watches `TERRAIN.meshes()`); the cavern meshes the ground inside each hole's rim and 88k draws it with the
  terrain's own material and attributes, its rim sunk a hand under the terrain's straddling triangles. Nowhere else does the ground
  open, and the checks say so.
- **Streaming.** 128 m square columns, each a KCAVERN of its own in the square's own frame (no float jitter a million metres
  out; every square samples one world lattice, so the seams meet: the node test welds two), built a few chunks a frame (5 ms) round
  the camera when it is in a tube or within 700 m of an opening, and round every opening within 1.6 km; dropped when not wanted.
  About 170 ms of meshing a square (1 m cells, 16 m chunks), 5-20 k triangles.
- **The walker.** `WTUBES.walk` (a pure function: the ground, or the tube floor, or a wall) under 90's `CAM.update`, wrapped by
  88k; flying, the camera stays in a tube it is in, and the rock stops it. The pick reaches the rock (`TERRAIN.meshes` wrapped)
  and the inspector names the tube. Inside: the walker's lamp, the haze turned to the tube's dark, the sky hidden. 81 and 90 are
  not edited.

**Known debt, moved with it** (from `tools/core_use_baseline.json` and `check_source_baseline.json`, where these were
the isle demo's):
- `98-world-start.js` reads canvas pixels once (`getImageData`), to decode the rasters, not for placement;
- `91-world-probe.js` writes its own PRNG for the probe's samples;
- `80-world-sky.js` keeps its own painted dome (`SKY_PAINTED`) for a build that does not list core/atmos's sky; every
  `openworld/*` region lists it since W8 (2026-11-24) and draws Krator's shared sky (`SKY_SHARED`: `ATMOS.sky`);
- numeric defaults written with `||` in `41`, `84`, `85` and `88`.

## Smoothing

The owner, 2026-11-11, on a census map's hillshade of `openworld/xanadu-oidong-highrift`: "we might need a world module to
smooth over linear artifacts". Seen at the height grid's own resolution (`python3 core/world/hillshade.py <region>`), the
land had three kinds, each traced to its source:

| Artifact | Where it came from | The fix |
|---|---|---|
| **Staircases** along scarps and ridges | The model's 2 km pixels: a diagonal scarp is a run of pixel steps, and the cut's cubic upsample keeps them | The cut smooths the upsampled heights **along their contours** (`WSMOOTH.heights`) before its synthesis, so the synthesis's ledges follow clean contours. The scarps' levels (`scarpl`, `scarpu`) are upsampled by the B-spline, not bilinearly, so their 4 km seams go too |
| **Streaks** along the rows and columns | The cut clamped its cubic to the bilinear interpolation of 3x3 min and max boxes, whose squares and seams show; the model's own rows show through a cubic | The cut upsamples by the cubic B-spline, which cannot overshoot, so it needs no clamp; streaks across a slope's contours are smoothed with the stairs |
| **Ruler-straight river cuts** | The cut carved each river's trench along its polyline's straight 2 km runs, rounded to cells (dashed trenches at 500 m). The page carved along every fourth vertex (8 km) after two Chaikin passes. The model's traced rivers (`px` with `q_m3s`) are themselves D8 paths in axis and diagonal moves | Both carve along `WSMOOTH.river`: a centripetal Catmull-Rom through every vertex, with a traced river's zigzag relaxed first (one 1-2-1 pass, at most 400 m) and a little seeded meander (about its width, zero at every vertex). The page carves a smoothed region's rivers unwarped, so they lie on their curve through the model's vertices, not up to 250 m off (the offset seen at Longsong). The D8 drainage lines are relaxed into curves (`WSMOOTH.line`) |

**How the heights are smoothed.** A pass takes the structure tensor (Gaussians, the only kernel both separable and
round): at every cell the contour's direction and how sure it is. The new height is the weighted mean of the heights down
the streamline through the cell, followed both ways for 4 model pixels and bending with the contour, and blended in by
coherence. Across a contour nothing moves, so a cliff keeps its profile, and nothing is aligned to the grid, so there is
no axis or 45-degree bias. Two passes, at 3 model pixels' integration scale; about 1 s for 50,000 cells, about 15 s for a
million. A plain blur strong enough to fill the stairs widens a scarp by 70 %; this widens it by under 2 %.
`node core/world/test-smooth.js` proves it on synthetic land. Each check has a negative:
- a staircase is filled at every angle, and the staircase itself fails that check;
- the profile is kept, and the blur fails that check;
- a smooth scarp moves equally little at 24 angles;
- streaks across a slope go;
- a peak stays;
- the curves pass through their vertices with no corners, and the meander is seeded and the same in any cut.

**What it does not do.** A streak running *along* the contours reads as a terrace, so it stays. Lakes keep the model's
2 km masks: where the land round a lake lies under its level (pinnacle's), only the mask draws the shore. A follow-up
would draw shores from a finer source.

**Turning it on.** A region opts in with `"smooth": true` in `openworld/SITES.json`. Then:
1. `tools/scale-model/cut_site.py` passes `--smooth` to `extract_region.py`, which runs the JS in node
   (`core/world/smooth.py`), keeps every river vertex in region.json (two past the box at each end), and writes
   region.json's `smooth` record. A cut of 1.5 cells a model pixel or coarser is left alone (isle-demo, north-basin).
2. `41` reads the `smooth` record, and throws if `40` is not on the page. `WORLD.riverCourse()` gives each named
   river's carved line. The probe's river check (`91`) puts a smoothed river's stations on that line, since a curve
   can pass more than the 500 m it searches from a long chord's middle (593 m on the Rīfar al-Jadwal).
3. The region's `build.py` lists `40` before `41`. `core/world/bake_sites.py` always loads it.
4. Re-bake (`bake_sites.py <region>`, `--resources`), rebuild, GPU-verify.

Without the flag the cut is byte-identical to before (checked on pinnacle) and `41` takes the old path.

**Where it is on:**
- `openworld/pinnacle` (2026-11-12): re-cut, re-baked (its nine camps and tracks all stand), verified on the GPU.
- `openworld/oidong-highrift` (2026-11-12, after Longsong's move onto the Bīruk al-Ghaym): re-cut and re-baked. Its 23
  hamlets and 937 records are unchanged. It has 15 bridges where it had 18: the curved rivers cross three fewer roads.
  Longsong's pin stays on the south bank, 401 m from the river as the page draws it.

**Rollout to the other regions**, one region at a time, after the owner's word:

| Region | Cells | What it reaches | Notes |
|---|---|---|---|
| `xanadu-oidong-highrift` | 1789 x 589 at 1 km (2 a pixel) | its own page (Erehwon's and Qiblai's sites are in it) | On, with relief (2026-11-16, `PLAN-RELIEF.md` P8): re-cut, streams traced at 400 m, Erehwon's farm-1 moved off the smoothed lake shore |
| `iziz-cluster` | 329 x 609 at 500 m | its own page | Girder, Mav's Refuge and Talia's ground. Re-bake its sites and check the corridors' roads |
| `isle-demo`, `north-basin` | 4 km cells (half a pixel) | `isle-demo`: its page and `settlements/isle-demo` | **Nothing to do.** Coarser than the model, so no stairs (the flag is ignored). `isle-demo`'s rivers could take `WSMOOTH.river` alone, but it is cut by hand, not by `cut_site.py` |

Each turn:
1. Re-cut the region without the flag first, to confirm it reproduces its committed data. A re-cut takes whatever the
   model holds now, such as pins moved since.
2. Cut it with the flag.
3. Run `hillshade.py` on the old and new `elev.png` with `--diff`.
4. Re-bake, rebuild what `tools/reach.py openworld/<region>/data/elev.png` lists, GPU-verify, and `port_baseline.py --update`
   the pages.

**Next** (`openworld/PLAN-SITES.md` section 6):
- `WORLD.H`'s land rule becomes core/terrain `KLAND` (Hook's lift on `claude/silly-hawking-929a87`, redone from this
  copy);
- the planners' generic steps (sample the land into a settlement's grid, hand the ground back) move here or into
  core/city.

**Godot:** `41`, `42` and `83` are the data the port takes. The rest is the preview's drawing, which Godot does
natively (`GODOT-PLAN.md` Phase 7, M7).
