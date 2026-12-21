# kits/yuni: the Yuni kit

The buildings of Yuni, the walled city in the south-east valley of the Outer Wall (`settlements/yuni`): Sahel earth
architecture crossed with Gaudi (Djenne and Sankore, Musgum shells, Tiebele paint, Hausa relief, parabolic portals and
trencadis). Poor to rich houses, the Emir's palace, the trades and the Order's public buildings, as `ASSET` records drawn
through a local frame `F`. Moved unchanged from `settlements/yuni/src` on 2026-11-03 (MODULARITY-PLAN.md step 4b): it is
the city's building culture, not its layout.

| File | What |
|---|---|
| `src/55-mid-example.js` | the reference asset (the washed pinnacle house): the pattern every asset fragment follows |
| `src/56-mid.js` | middle-class houses and the trades: shops, taverns, workshops, the caravanserai, the market |
| `src/57-poor.js` | the poor quarters: Musgum shell houses, painted egg huts, Mandara cone clusters, banco houses, compounds, granary, shade hangar, pen, well, lean-to |
| `src/58-rich.js` | the wealthy compounds and the Emir's palace |
| `src/59-civic.js`, `59a-civic-park.js`, `59b-civic-library.js`, `59c-civic-furniture.js` | the Order's civic buildings (Djenne and Sankore types, bathhouse, bell tower), the Parc-Guell-like park, the Library of Yuni, and the Order's library and school furniture (`FURN`, culture `order`). The three parts continue `59-civic.js`: one `reseed` stream, one unit for the build rules |

`yunikit.py` names the files (`FILES`) and their paths. `PORT.md` has their port tags (moved with them).

**What it draws through.** The Yuni engine, which stays in `settlements/yuni`: `05-palette.js` (`PAL`), `10-core.js` (its
own `rnd`/`reseed`, the owner's exception to `core/rand`), `45-kit.js`, `47-texture.js`, `51-fixtures.js` (tagged doors,
windows and openings) and `53-assets.js` (`ASSET`, `FURN`, the frame `F`: `F.door`, `F.opening`, `F.mass` for the interiors
planner). The engine is not a kit or a core module: each world that runs it has forked it with its own constants inside
`10-core.js` (MODULARITY-PLAN.md step 4b says why).

**The frontier homesteads (2026-12-09; `PLAN-FRONTIER.md`).** `python3 tools/build.py kits/yuni --frontier` writes
`dist/yuni-frontier.html` (four rows of eight: the claim, the homestead, the big house and the Gaudi civic buildings of the SE basin's
settlers); `python3 kits/yuni/verify.py kits/yuni/dist/yuni-frontier.html --assert` checks it. `YFMOD` (`src/59f`, `[G data]`) is a
second spec on `core/modhouse` beside `YMOD`: cells of at most a 3.6 m span (timber is scarce), six frames, 59 parts, five occupants
and four civic buildings, each house a kits/interiors item (one body a cell, joined by doorways) drawn hollow and furnished on the page
(`src/66-yf-frontier-furnish.js`, `?interiors=0` turns it off; `asbuilt/REVIEW.md`); `59g` draws the parts and `59h` the houses (`yu_fr_poor`, `yu_fr_middle`,
`yu_fr_rich`, `yu_fr_civic`). `src/06-yf-families.js` adds the basalt, rammed, turf and felt families on this page only, procedural
until they move into the Yuni and Locus palettes (TODO.md, ride along with the next all-builds rebuild). Only the frontier page loads
these files (`yunikit.FRONTIER`). Tests: `node kits/yuni/tests/test-frontier.js`, `test-frontier-interiors.js`, `test-frontier-draw.js`;
the hamlet row is `core/hamlet/ext/23-hamlet-yuni-frontier.js`.

**The sites: Ranger HQ and Lasso (2026-12-15; `openworld/PLAN-YUNI-SITES.md` 4.1, 4.2).** `python3 tools/build.py kits/yuni --sites`
writes `dist/yuni-sites.html`; `python3 kits/yuni/verify.py kits/yuni/dist/yuni-sites.html --assert` checks it (the sheet's checks, every
record's piece drawn and registered, each site's rules, the rules' negatives). `extra/59s` (`YSITES`, `[G data]`) holds each site as
records (pieces by stable id, walls, yards; seeds from core/rand) and the rules as plain functions; `extra/59t` draws the pieces the kit
lacked (the fort's wall, towers and gate with its Stalker gate guns, cistern, bounty board, salvage yard, the compounds' wall and gate,
the shared well, trough, drum store, eye-stone, oasis grove); `extra/71` draws
the records and paints each site's ground; `extra/90` names the views; `extra/69` keeps the town's pieces out of the rows. Test:
`node kits/yuni/tests/test-sites.js`. Drawn on flat ground; not yet on the open world's ground.
**Upsprings, Downback and Spindle Fan (2026-12-21, S2 and S3 of the plan; Travis: "do s2 and s3").** `YSITES.upsprings()` (the spring head,
the Order's well-house, the muster yard on the road with its serai ranges, stall rows and gun post, the trades, the houses down the
fan), `YSITES.downback()` (three benches on the wall, the highway's legs joined by two 5% ramps, a toll gate at each end; the Tabisti
quarter on the lower bench, the relay on the middle, the Yuni houses and the seep-fed cistern on the upper) and `YSITES.spindleFan()`
(the waystation, rope store, salt shed and granary on the road; seven homesteads along the leat's downhill side, fields below behind a
windbreak, the claims' dugouts at the edges). Their records carry `S.ways` (roads, lanes, tracks with heights); the rules add nothing
on a way, every lane ending on a way, every way at grade on the ground under it (`YSITES.support`: benches, ramps), each building's
stance, and each site's own (the spring within 200 m of the muster yard; a toll gate at each end; homesteads along the leat, claims at
the edge). Spindle Fan is drawn on site blocks, not YFMOD: the frontier families stay on the frontier page.
**Darling, Ostrukh-on-Water, Sista Riba, Bissa and Pit-Head 04 (2026-12-21, S4 to S6; Travis: "do s4-6").** `YSITES.darling()` (the walled
relay: a dry-stone wall with two basalt gates on the road, the serai yard inside the south gate, the square with the frontier hall,
waypost, granary, factor's house and cistern, eight basalt homesteads under sod inside; the leat, dugouts and pens outside),
`YSITES.ostrukh()` (three terraces at 2, 4 and 6 m stepping down to the lake and its quays, the Order's priory on the top one, qanats
above, the staging yard on the road), `YSITES.sistaRiba()` (fourteen courtyard houses on the river road, the chapter house, the
Tabisti quarter east, the mill on its leat, granary and threshing floor downstream, the bridge to the south bank's orchards and
vines), `YSITES.bissa()` (the Geomancers' oil patch: pumpjacks at least 30 m from any home, tanks on the bank, the still, the coal
drift and its tip, six workers' lines on the street, the walled survey compound, the drum yard on the highway) and `YSITES.pitHead()`
(the floor camp of felt claims round the wax kettles with the ingot and fodder stores, and the rim's gantry head, windlass houses and
bothy, drawn beside it: `S.parts`). Darling's basalt is the kit's `rock` family darkened, not the frontier `basalt` family; Bissa is
drawn on the Yuni engine in the Geomancers' manner (`kits/locus` stays a later step).
**Their rooms (2026-12-15, Travis: "build interiors", then "work on known issues").** Every building people live or work in (the
Rangers' hall with its Gaudi portal and its mess and muster hall, the six watch towers' and the gate's guard rooms, barracks, quartermaster's store, smithy, infirmary, commander's and officers' houses, family rows; the Guild's caravanserai and
counting house, the Geomancers' survey house and workshop, the hired hands' mud huts in the Dasri manner) is a block of cells in `extra/59u` (`YSROOMS`, `[G data]`: one room a cell,
its street doors and the doorways between rooms, windows where no other cell touches, the item for kits/interiors); `extra/59v`
(`ysBlock`) draws the walls hollow round them and cuts every door (`KDOORCUT['yuni-sites']`), a window with plank shutters in it;
`extra/66` (`YSF`, the frontier page's glue) plans and furnishes the rooms on the catalog and the interiors core (bundled as 65z; the
`arms` and `geomancer` cultures added). `?interiors=0` draws them solid with their doors locked; `?roofs=0` is a cut-away (no roofs or
roof dress) for looking into the rooms from above. Verify adds `site-interiors` (every block's rooms planned, none empty); the as-built
review is `asbuilt/sites/REVIEW.md` (in `ASBUILT_NIGHTLY`). Test: `node kits/yuni/tests/test-site-rooms.js`.

**The Order's chapterhouses (2026-12-07; `core/hall/PLAN-CHAPTERHOUSES.md`, C3).** `python3 tools/build.py kits/yuni --chapters` writes
`dist/yuni-chapters.html`; `python3 kits/yuni/verify.py kits/yuni/dist/yuni-chapters.html --assert` checks it (the sheet's checks and the
halls' in their chapters mode, `kits/iziz-vernacular/hall_verify.py`). The chapter at Yuni (HM-08, the original) and the priory at
Ostrukh-on-Water (HM-07) are core/hall's records (`KHALL.chapter`) drawn by core/hall's engine-neutral drawer (`KHALL.drawChapter`,
`core/hall/80-core-hall-chapter-draw.js`) through the engine's frame: `extra/59w-yu-chapter-adapter.js` is the adapter (`ychDraw`,
`ychP`; Yuni's spec `YUHALL`), which Locus's chapters page reads in place too; `extra/59x-yu-chapters.js` is Yuni's dress (battered
banco, flat roofs behind parapets, pinnacle-buttresses with gilt balls, toron rows, trencadis on the gate's pylons, Gaudi iron rails on
the gallery deck, the Sankore spire) and the two assets, each whole and cut (`variantNames`). The cuts' Order pieces (the catalog's
`oidong`) are built by the halls' furnishing pass (`kits/iziz-vernacular/extra/94h`, read in place). Only the chapters are on that page;
the kit's sheet does not take them. Not done: Ostrukh's Xanadu terraces (its site's, C5).

**Openings (core/door, 2026-11-03).** No black plates: a builder draws an opening through the frame, which both forks
(Yuni's and Locus's `53-assets.js`, helpers in `45-kit.js`) carry. `F.door` is a working door (a KDOOR record,
`<key>.<n>.d<i>`); `F.window` a pane of glass (`81-glow.js`, KGLASS) over the room card (`ROOMC`, KGLASS's `room`
colour); `F.card(...)` the room card alone (an open hut mouth, a shop within its front, a vent: F.box's arguments without
the colour); `F.paneBox(...)` a glazing panel (card and glass, `o.kind`, `o.out`); `F.pane(...)` glass alone;
`F.doorway(...)` a doorway drawn as a panel, now a locked leaf (`o.col`, `o.fam`, `o.out`). A void that is not an
opening (a smoke hole, a flue's top, a well, a pot's mouth, a trough, a shadowed floor) stays `VOIDC`.

**Who takes it.**
- Read in place: `settlements/yuni` (the city places the buildings; its `sheet` target, `yuni-assets.html`, still builds: the
  kit with the city's own Ancients assets and interiors, on the city's page).
- Read in place on Locus's frame (2026-11-03): `settlements/locus` (its own frame, `53-assets.js`, has the kit's `F.opening`,
  `F.mass` and `F.doorIds`, but no fixtures registry or interiors planner, so an opening there is a door point and a mass draws
  nothing; its doors are locked unless `?interiors=1` plans a room behind one), and through Locus Mungo and Verge's `YKIT`. Until then Locus kept an older fork of these files.
- The interiors kit's sets `kits/interiors/sets/yuni.js` and `yuni-town.js` furnish these buildings by key.

**Its own sheet** (2026-11-09): `python3 build.py` writes `dist/yuni.html` (the library maps beside it, `dist/yuni.tex.yuni.js`);
`python3 verify.py --assert` checks it (`sheetverify.py`: every asset and variant builds and is registered, the core/tags
vocabulary, the doors as KDOOR records, the library textures, the engine read in place). Every asset of the kit, each variant,
in its family's row with a 1.75 m figure, fronts north; the Order's furniture (`59c`, FURN) in a row of its own; a label over
each piece near the camera, a button per row, a select and Prev / Next (the arrows) through the pieces, Front / Back / Plan.

How it is split (MODULARITY-PLAN.md step 4b: the engine is not a core module and stays in each world that forked it):
- **The engine, read in place from `settlements/yuni/src`, never copied** (`sheetbuild.YUNI_ENGINE`): `05-palette`, `10-core`,
  `45-kit`, `47-texture`, `50-structure`, `51-fixtures`, `53-assets`, `72-lights`, `81-glow`, `86-inspect`. The sheet target
  (`YUNI_TARGET`, `10-core.js` `SHEET`) switches off the world those files carry (the river, the butte, the terrain).
- **The page shell from core**: `core/host` (camera, walk, panel, probe, the inspector, marks), `core/walk` (the ground a floor,
  each building's footprint a block, the doors' leaves), `core/door` (KDOOR, KGLASS, KDOORHOST: the E key and its tip),
  `core/atmos/placeholder` (KratorSky), `core/tags`, `core/rand`, `core/materials/record`. The library pack is Yuni's
  (`settlements/yuni/materials.json`, `tex/`), read in place: the engine's families are Yuni's palette (`05-palette.js` FAMMAT).
- **The sheet's own fragments**, `targets/sheet/` (the Yuni lineage's sheet shell, which `kits/locus` and `kits/eastern-abyssal`
  take too; `sheetbuild.py` is the recipe they share, `sheetverify.py` the checks): the head and tail, the stage (scene, camera,
  renderer, two lights), the sky's binding, the layout, the emit and ground, the labels and controls, the take on core/host.
  The layout follows Yuni's `70-sheet.js` and `89-sheetui.js`; the rows are narrower (420 m, not 2.5 km).

Where the split is not clean, and what was done about it:
- `50-structure.js` reads one name of Yuni's layout at load (`BRIDGES`, `30-layout.js`): `targets/sheet/30-ys-world.js` gives it
  the empty list a sheet has.
- Yuni's doors are bound in its `76-doors.js`, with the interiors planner (`64-interiors.js`) and the walker: the city's code,
  not taken. The shell binds them as `settlements/locus/src/95-locus-doors.js` does: every door into a room is locked as built
  (no room is planned behind it on a sheet), a door into a court or onto the street opens with E, its leaves posed at Yuni's
  swing. So the kit's sheet has no interiors; Yuni's own `yuni-assets.html` plans them, with the city's planner.
- The building records say `build:'yuni'` (`51-fixtures.js` makes `KTAGS.page` with Yuni's name).
- Walking: the footprints are blocks, so the walker goes round a building, not into it.

Yuni's `sheet` target (`settlements/yuni`, `yuni-assets.html`) still builds, byte for byte as before; it stays as long as the
city does (it shows the kit beside the city's Ancients assets, with the city's interiors). Mungo's and Verge's pages are
unchanged: nothing they read moved.
