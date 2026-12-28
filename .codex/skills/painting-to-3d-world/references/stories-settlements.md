# Build stories: cities, regions and large buildings

A region at 1:1, blueprints, the street method on core/city, two towns and their hinterland.

Moved out of `SKILL.md` on 2026-10-27 (CORE-IMPROVEMENTS item 18) with their original section
letters, so "skill 5p" and the like still resolve. Text unchanged. The lessons they hold are in `SKILL.md`'s
checks catalogue and short rules; read a story when you work on that kind of build.

## 5g. A region at 1:1 with built settlements placed in it (Oct 2026)

Krator's first open world streams a 1,080 x 1,370 km region of the scale model at 1:1 with the biome kits' flora, six
settlements and twelve highways. What transfers: one height function every system reads (terrain, water, flora, towns,
roads, in that order); flora seeded by cell so tiles are order-free; settlements BAKED from their own built pages
(discover the tags first, keep the kit buckets and structures, drop flora, life and interiors, photograph the ground
from above with its own shader) rather than ported; highways routed by least cost in two passes, held to a ruling
grade, the ground clamped between cut and fill envelopes. Traps that cost hours: three.js r128 leaves per-instance
colour out of its program cache key (give every InstancedMesh an `instanceColor`); a fixed-step Int16 height grid
clipped a 934 m drop; one huge `page.evaluate` result took 28 minutes where 8 MB slices took one; a biome kit's
registry must close in its last listed fragment. An archipelago (the isle demo): colour the ground under the sea by depth so
the sea reads from any height; the coast as terrain through one height hook (which must not call the water function
that calls the height); blend coarse climate classes between pixel centres (nearest-pixel counts make 2 km steps);
plan towns in saved frames round their settlement points, and check the square holds a shore. Details:
`references/open-world.md`.

## 5h. Large buildings: blueprint a palace or monastery before its interior; lay out an arcology as data (Oct 2026)

When a landmark gets an interior, write its programme first, from historical plans and the owner's notes, as one
labelled sheet per floor plus a furniture manifest, and get the owner's answers on the forks (household, government,
footprints, what crowns it, containment, what the scale word means) before any planner data. Four done this way in
Krator (the Voth Palace canton, the Iziz palace citadel, Longsong, Erewhon's citadel) share one generator,
`settlements/voth/palace/blueprint.py`. The method, the recurring principles (depth is rank; the ruler works in small
rooms; service runs parallel and hidden; light courts; officers live where they work; a hidden way out) and the
pitfalls (ambiguous scale words, outlined SVG labels, heredoc escapes) are in `references/large-buildings.md` (formerly `blueprints.md`), with Part 2 on a large building as a
layout: sized from the layout, its rules tested, sheeted, and placed on a biome's published site (Span, the ruined arcology).

## 5m. A city plan on a saved site: the street method as a module (Voth, Oct 2026)

Voth was laid out again from scratch on a site the owner drew in an editor: about 8,000 buildings on 5.5 km2 of dry
land, with no footprint overlapping, nothing on a street, nothing in water. The method was first worked out on a toy
(a featureless plain) and then promoted to `core/city`. What held up:

- **Split the site from the method.** The world's steps 0-5 (ground, landmarks, wall, districts, avenues, highways)
  come from the owner's saved polygons and polylines (a site editor that saves JSON), not from code. The method's steps
  6-12 (civic, avenue lots, main streets, lots, side streets, lots and alley entrances, alleys and infill) are one
  shared module. Every record carries `born` and lots `died`, so a step slider shows the city as it stood after any
  step. That is how the owner reviews a rule change.
- **Every owner rule is a TUNE value, a log line and a verify assert.** "Nothing along the highways", "the wall is
  intact", "at least 7 clan compounds", "river quays square to the current" each became a number in `TUNE`, a sentence
  in the step's log ("12 elephant bug stations off their roads, each with a lay-by") and a named failure in
  `verify.py --assert`. The owner then iterates on the rules, not on the code.
- **A toy that proves a method should become a module, not a second build.** Move the shared fragments into
  `core/<name>/`; write the contract into its README (what the world provides, the records, the steps); add a porting
  table of every settlement ("not yet") and the module's debts to the repo's rules (its own PRNG, noise and grid instead
  of `KRAND` and `core/mask`); retire the toy (git history keeps it).
- **Socket fixtures as the street is laid; settle what they are once the city stands.** Lamp posts were recorded on
  each way by a wrapper on `SL.addWay` (one every 26-40 m by class, sides alternating); their kind (electric mast, fancy
  lantern, lantern, torch) depends on wealth and the district, known only at the end. A socket that a later street
  crossed or a building took **slides along its street** (+-4, 8, 12 m) before it is dropped: 2,388 junction drops
  became 1,122, for 4,973 posts in all.
- **Lighting is a class rule on records.** Electric light reaches the industry district, guilds, and clan compounds
  and rich houses within 650 m of a power house; everything else is lantern or torch. Each lot carries `light`, shown in
  the inspector; the night glow reads it. When a new building type joins (power houses), staff it in the census, or the
  workforce/jobs balance the owner asked for drifts (0.4% to 1.4%).
- **A biome kit on a city.** The mask is a grid rasterised once from the plan: zero on streets, lots, fields, the wall,
  works districts, lamps and furniture; inside the wall only parks are open; never a canvas. The zones come from the
  climate fields the city hands the kit (parks get wet lowland, jungle; the environs dry upland, savannah), with no kit
  edits. "Small hypertrees": lower the kit's canopy ceiling knob and scale the canopy species' crowns and boles in the
  host once (the kit scales heights only). The LOD spine must cover where the viewer goes: with spine points only inside
  the city the environs were impostors and no grass, so add a coarse lattice over the open country. Build into one
  group, so the step slider and a layer toggle hide it whole while the kit's own LOD runs under it.
- **The late passes are a dependency chain:** lamps, then furniture, then flora. Each one's footprints are holes in the
  next one's mask.
- **A gate on a slope.** A builder that sets a gate at its footprint's lowest corner buries the uphill pier (8 m at the
  River Gate). Cut and fill a level pad at the road's height, blended to the natural ground at a maximum slope
  (`clamp(now, y - d*s, y + d*s)`), **then refresh every cached copy of the ground**: the edit grid, the 10 m height
  cache, anything a later pass reads.
- **Two "parallel to X" rules can force a clash.** Barges lie parallel to the current; quays stand square to it; a
  barge "alongside" then lies across its pier. Moor it off the pier head instead, place it only where all four corners
  float, register its hull with the boats' navigation, and audit hull against pier.
- **Walkers and bridges.** A creature drawn at `terrainH` on a river bridge wades through the river bed under the deck:
  use the world's deck function (Voth's `lifeBridgeY`). In the nav grid, close the water beside each deck and under
  every span, so a bridge is entered only from its ends. Audit: sample every path every 2 m, none in the closed water,
  every deck point at deck height.
- **One clock for the page.** Take `core/clock`; the sun comes from the world's own sun function (lifted by name) and
  its palette (day, sunset, night, and planetshine, so night is never black). Lamps are `core/atmos` glows with per-lamp
  on/off hours: electric all at once, lanterns lit one by one over an hour of the evening, torches out before dawn.
  Speed buttons set the clock's `scale`; vehicles run on its motion time, so they speed up too.
- **A building picker with pictures.** Build each kit piece once off screen, render it into a small render target on
  the page's own renderer and read the pixels back (the target is bottom-up and linear: flip and gamma-correct it).
  Draw two a frame from when the editor opens, move whatever the search shows to the front of the queue, and use a cool
  mid-grey background, since pale stone vanishes on cream.

## 5q. Two towns, their hinterland and the export, on one region (the isle demo, Oct 2026)

The isle demo is two Islander towns 122 km apart on the scale model's Ring Sea isles, laid out by the owner in a site
planner, on `core/city`, with resource villages round them and an economy that trades between them. What held up:

- **A city is data; a region is the page.** Do not build a demo page per city. A city is its site file and its
  programme, laid out by `core/city` as records. The region's open world runs every city and hamlet in it on the scale
  model's own ground, one clock, one registry, and that page is the export case (the only one with `terrain=field`,
  the hinterland and both towns together). A per-city page stays a working view while a town is laid out.
- **Read the owner's drawing for intent, then ask what you cannot read.** Their site files name districts, markers and
  avenues; the brief in prose says what goes where. Write the programme back as a numbered plan (what is drawn, what is
  still "to draw", each coordinate in the town's frame) and list your guesses as questions (a "park 2" read as the
  drawn "Park 3"). Rename a people's town everywhere it appears but in the source you cannot edit (the scale model),
  and say that one is left.
- **Comparative advantage comes from the ground, measured.** Sample the climate class, rain and height round each town
  (land only, at two or three radii), ask the crop kit what fits each zone, and write the advantage from the differences
  (rain and height here, not warmth). Then survey every patch in the region: it found the "dry" town's cotton growing
  just as well near the "wet" one, so the advice changed. State the grid's resolution with the numbers.
- **A small settlement is a generator, not a build.** `core/hamlet` makes a village from a spec: the census from the
  works' jobs (people follow the work, capped at 500), the required buildings by culture row, a green with the civic and
  religious buildings facing across it, lanes filled in turn a few plots a side, works within reach of the resource,
  `KSPACE` for overlap, `KCITY.prim` read in place for the frontage. Keep its parts apart (census, programme, siting,
  layout), so a nomad camp later swaps the layout and siting. Draw a plan view to a PNG and look at it before trusting
  the tests: the first layout was a 500 m line of houses down one lane.
- **The ground says what can be gathered.** The biome code that makes a zone carries a `gather` tag (pasture, fish,
  salt), as a tree's `harvest.wood` says what its wood is for; the module reads the tag, never a kit's zone names. A
  free-text tag needs one rule table, with brackets read as notes and an unknown word failing the test: it caught "too
  big to fell" and "protected" (trees a lumber village must not touch), and a biome merged the same day naming "paper".
- **Time-dependent state as a pure function of the clock.** Felling and regrowth on `core/clock`'s 72-minute day are
  `state(tree k, day)`: no store, the same in Godot, reproducible at any hour. Every world runs that clock; if a world
  has none, add it to its host, do not invent a counter.
- **A tree's id is where it stands**, to the centimetre: a flora record's placement hash was not unique, and every tree
  in view became a sapling.
- **An export profile before the systems it checks.** The page names the sections it must fill now and reports the
  whole target section by section (`EXPORT_PROFILE` and `EXPORT_TARGET`); adding a stub to the list fails the run,
  which is the proof it bites. A section belongs to the module that owns the data (`core/city` registers `city` for
  every instance on any page), so no page writes its own.
- **Partition a core module by swapping, opt-in.** One economy per settlement: the existing code reads `SIM.ECON`,
  so each turn sets it to that settlement's and the code is unchanged; the routing wrappers are installed only when the
  first keyed economy is made, so an unkeyed page runs the old code exactly. Prove it on the old pages by diffing the
  whole verify output against the upstream page's with the timings stripped.
- **A sealed copy of a shared host file can corrupt the page's globals.** A bundled town's copy of the material host
  reset `window._texPending` to 0 while the page's textures loaded; the count went negative and the export check never
  saw the textures done. Patch the seal (start the count only if unset) rather than the shared file every page loads.
- **Move a city onto the region page by reading the city page's data in place, then prove it by hashes.** The open world
  plans both towns with the city page's own fragments (no copy), on the world's ground, and lays each town's grid into
  the land (`WORLD.landHook`). The proof is cheap: hash every lot and record on both pages (equal), then hash every
  export section at the same sim minute (equal). Export one town at a time in its own frame, so the cases already in
  Godot stay valid; a camera-dependent sky or a texture still loading are the only differences left, and both are
  named. Hidden browser panes run no frames: drive the world's `pump` and ticks by hand, and hide the curtain to shoot.
- **A kit's builder may keep state between pieces.** The Iziz kit's `kbake` bakes every item put so far and never empties
  them, so each piece built on a page carried every piece built before it, and two pages building in another order
  drew different houses. The test is one line: build the same key twice and compare triangle counts.
- **Flattening a kit piece loses three things the kit's own page has**: per-instance colours (`instanceColor`: carry them
  into vertex colours), size-relative tiling (a world-UV hook scales uvs by the instance's scale: bake the scale into the
  uvs), and maps applied by the kit's page after the build (the catalog's triplanar detail maps by texture family: bring
  the table and the code into the bundle). Find them by drawing each piece three ways side by side under one light, the
  raw kit build, the flattened piece and any merged version: across two pages the light alone fools you, and an
  offscreen render with copied lights lied too.
- **Draw a town the way Godot would: visibility ranges, baked proxies, texture arrays.** Over Kautoa the town was 900 of
  1,016 draw calls. Full pieces only round the point the camera looks at; out to 800 m each piece baked into one
  vertex-coloured mesh (vertex clustering, two levels); massing beyond; moored vessels baked by kind; and the near
  pieces merged onto WebGL2 texture arrays (a vertex names its layer), one or two calls a building whatever its
  material count. 1,016 calls to 172. Keep the export reading the full pieces (hide the proxies while it reads), and a
  check that every lot is drawn exactly once.
- **Run a town's sim on the world's clock with a frame budget**: step whole minutes up to the clock within a few
  milliseconds a frame (more while far behind), pose people at the motion time plus the minute's fraction, and set the
  clock to the export's minute when one is asked for. A sea route between towns is A* over water cells pulled taut,
  checked at full detail (a coarse height read hides reefs).

## 5ag. A capital on a hexagonal grid: Fulcrum's first ward (Dec 2026)

Fulcrum is the Eternal State's capital (`settlements/fulcrum`), one `KCITY.hex` plan (`core/city/hex/38`) of combs of 37
lots, of which the page fills and draws one quay ward; the Forbidden City (`kits/forbidden-city`, a fork of
`kits/star-arcology`) is its centre. What the first ward taught:

- **A comb a canal cuts below 19 lots is a strip**, and was left empty. The plan now records each strip's lots as rows
  (`S.rows`: `{id, strip, ward, slot, x, z, ry}`), each turned to the nearest corridor's nearest point, and the infill builds
  them from a row grammar (`row` faces the water, `back` faces none) named by `rowGrammarOf`. A strip with a row past the
  300 m porter's reach of the landing stays open apron: the page's reach check caught a row at 310 m.
- **`faceOf`** gives a comb's middle piece a point to face (the landing): the granary and the market hall now look at the quay
  instead of a seeded sixth. The turn snaps to the allowed set (odd twelfths for a flower, sixths for a big piece).
- **`core/lod` on a furnished page** (`'lod'` in `CORE_DIRS`, `'core/lod'` in `CORE_TAKEN`): 101 meshes in 140 chunks, the
  overview's triangles halved (1.67 M to 0.81 M), a street view only 8-12%. The page's own LOD cells cannot lift as they
  stand, because the engine batches the whole page's furniture at once (`core/engine/91f-furnish.js`).
- **The modular kit was bundled and not placed.** `ETMOD` (sixteen frames, poor to ministry) was in the page, but the
  grammars named `et_hex_house` and `et_shophouse`: 84 and 50 copies of one building each, and the owner saw at once that
  the ward "looks very samey". The grammars now spread each house and shop weight over the fixed piece and five modular
  frames, every one seeded by its lot: 95 of 180 sites modular, the fixed ones kept among them. The page's fill check then
  failed every modular house, because a modular def declares its lot with the yard (14.2 by 15.6 m for a common house);
  it now measures the frame's drawn plan. The walls stay mostly cream limewash, the State's core palette: variety comes
  from plan and roof, and a wider palette is the owner's call.
- **A height rule read against the model**: "a storey under the Sanctum podium's parapet" puts the cap at 31.3 m, 5-7
  storeys, against the 9-16 the same answer asked for. Recorded as a fork with a default (the solid's underside, 75 m) that
  changes nothing on the page, rather than picked silently (`settlements/fulcrum/PLAN.md`).

## 5z. Two arcology vassal settlements, a shared kit, VM recovery, and replacing baked-in placeholder buildings (sw-arcology, Drum, Torus)

Building two Vothic vassal settlements around existing `kits/ancients` megastructures (`8af-drum.js` for Drum, `71c-ring.js` for Torus) on a new shared kit (`kits/sw-arcology`), recovering the work after a cloud microVM dropped mid-build, and replacing `71c-ring.js`'s crude built-in buildings exposed seven recurring build, geometry, and verification traps:

- **Stripping an arcology's built-in placeholder boxes before `kbake`: verify the kit's real bucket names and check the pixels.**
  `kits/ancients/src/71c-ring.js` puts its concrete Wheel Town boxes, 4 bridge watchtowers, and all 6 stepped Crown living-band dwelling rows into `BOXC(d)` (`boxC`/`boxCR`) and `SLABC(d)` (`slabC`/`slabCR`, defined in `54-mat-concrete.js`), not `box`/`boxR`/`slab`/`slabR`. A filter listing only `['box','boxR','slab','slabR']` ran cleanly with zero errors and passed 34/34 automated checks while stripping **zero** boxes — leaving ~250 crude grey Crown blocks and mushroom-capped Wheel Town houses sitting right on top of the replacement kit buildings until close-up Chromium screenshots caught them. Always inspect `kdef(...)` / `BOXC`/`SLABC` bucket names, assert the stripped count is non-zero, and inspect close-ups of every replaced deck.
- **Filter structural landmarks by exact geometry, never wide angular keep-outs.**
  Exempting everything within `5°` of the 4 Wheel bridge squares and `2.2°` of the 12 Wheel pylons spared crude `townBld` boxes and all 4 crude pillar-and-slab watchtowers. Instead, match each structural feature by its exact dimensions and height (`sy >= 36` for 96 m pylons and stays, `sy <= 0.5 && py < 301` for flat bridge-square paving, `sx <= 1 && sy <= 7.5` for square lamp-posts, `sx <= 0.45 && sy <= 1.25` for radial stair balusters, `r in [rB + 1.5, rA - 1.5]` on each Crown tread to spare outer terrace parapets at `rA * 1.004`, forest kerbs, and head arcades at `RHEAD`). That lets you leave `kits/ancients/src/71c-ring.js` untouched (preserving `kits/ancients`'s hash baseline) while replacing 100% of the crude boxes with kit buildings.
- **On stepped arcology crowns, tag deck types (`terrace` vs `soil` vs `rim`) and match the breach's radial widening.**
  Forest Ring's 3 forest toruses (`RING[0..2]`) carry mounded loam (`y + 1.1 + 2 * fbm(...)`), while its 6 stepped living-band treads (`BAND[0..2], NTER = 2`) and outer rim gallery are flat concrete at exact `y`. Tagging each placement's `crownDeck` lets the seating helper put terrace kit buildings flush on the concrete instead of floating them on phantom soil. Likewise, `71c-ring.js`'s fracture wedge (`wedgeHW(r)`) widens inward as `r` shrinks — a flat `24°` keep-out overhangs the breach on the inner upper rings (`r = 80..103 m`). Compute `breachClearDeg` from the same radius-dependent formula and scale stair clearance inversely with radius (`15.5 / r`).
- **Python `sys.modules` silently aliases same-named kit bundlers (`kit_bundle.py`).**
  Both `kits/interiors/kit_bundle.py` and `kits/ancients-interiors/kit_bundle.py` share the module name `kit_bundle.py`. Doing `sys.path.insert(...); import kit_bundle as ix_bundle` followed by `sys.path.insert(...); import kit_bundle as ai_bundle` returns the cached `kits/interiors` module a second time: `build.py` succeeds and `node --check` passes (the page just bloats by ~700 KB), and `KratorAncientsInteriors is not defined` only fires in WebGL. Always load colliding bundler modules via `importlib.util.spec_from_file_location('ai_kit_bundle', path)`.
- **Renaming Ancients-kit globals in `build.py` must cover every loaded Ancients fragment, not just `10-core.js`.**
  Renaming `tick`, `terrainH`, `REG`/`REGISTER`, `ERRS`/`reportErr` in `10-core.js` without rewriting `69-mat-salvage.js` (`tick(`), `36-decor.js` (`terrainH(`), `71c-ring.js` (`REGISTER(`, `terrainH(`, `tick(`), and `8af-drum.js` passes `node --check` and breaks at runtime. Worse, a `ReferenceError: terrainH is not defined` inside `buildForestRing` aborts before the Wheel's solid mesh finishes, surfacing downstream as a misleading `core attach audit` foliage float failure (`2.01% > 1.00%`). Always rewrite uniformly across all loaded `kits/ancients/src` fragments and boot the built page in headless Chromium.
- **Closure boundaries, wrapper kits, `core/atmos` globs, and `BIO.guardNegatives`.**
  - Wrapping `core/city/10..40` in an IIFE must attach `KCITY.lib = { SL, OCC, Raster, V, obb, obbCorners, inPoly, resample, plLen, plFrame, segDist, ryFacing, plan: () => PLAN }` before returning `KCITY` when downstream `[G data]` fragments read `KCITY.lib`.
  - A kit wrapping `kits/post-apoc` (`kits/sw-arcology`) must include every Post-Apoc building fragment whose helper functions its own defs call (`40-dw-small.js` for `dwHatch` and `dwPlanter`); `node --check` does not catch missing runtime helpers.
  - To avoid lateral `settlement -> settlement` edges in `tools/dep_graph.py` when two vassals share a Scrap-culture set (`voth-scrap.js`), bundle it from the shared kit (`kits/sw-arcology/swa_bundle.py`) and assert byte-for-byte parity with the origin registry in the kit's Node test.
  - List the 11 `core/atmos` sky fragments explicitly in `build.py` instead of globbing `89-atmos-*.js` (which drags in street, sewer, weather, heightfog, and cloudmood modules).
  - `KHOST` (`95-host-probe.js`) appends `BIO.guardChecks(G)` and `BIO.guardNegatives(G)` onto `hostChecks()` / `hostNegatives()` whenever `BIO` exists; `BIO.guardNegatives` puts pass/fail in `.failed` rather than `.ok`, so a `verify.py` runner must test `n.get('ok') if 'ok' in n else n.get('failed')`.
- **Cloud VM drops, source recovery from HTML viewer artifacts, and CSP-clean standalone viewers.**
  A dropped remote microVM (`BidiExecuteUvm failed ... RPC::CANCELLED: context canceled`) freezes the UI thread at `"working"` (with `"The service is currently unavailable"` on Stop) and loses any untracked files in the ephemeral VM — commit and push checkpoints early. Keeping `// ==================== <filename>` fragment banners in `build.py` (and `/* ---- <path> ---- */` inside closures) lets a subsequent session recover every `src/` fragment verbatim from persistent HTML viewer artifacts in `~/.gemini`. When packaging self-contained `.html` preview artifacts for sandboxed iframes: inject an in-memory `localStorage`/`sessionStorage` fallback before any script runs, inline `three.min.js` and texture sidecars (deduplicating repeated WebP base64 strings into a shared `__KMAT_DEDUP` array to keep multi-pack settlements under 20 MB), replace `new Function(...)` in `26-matlib-bind.js` with a unique per-id `<script>` tag callback for strict CSP, and run `node --check` on every `<script>` block of the packaged file.
