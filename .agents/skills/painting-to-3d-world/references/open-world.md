# An open world at 1:1, and built settlements placed into it

Learned building Krator's `openworld/little-demo` (Oct 2026): a 1,080 x 1,370 km region of a 2 km/px scale model at
1:1, streamed in three.js, with the biome kits' flora, six settlements baked from their own builds and twelve routed
highways. Read with `openworld/little-demo/README.md` and `KNOWN_ISSUES.md`.

## The land

- **One height function, everything reads it.** `WORLD.H(x, z, minWave)`: the scale model's 4 km grid by Catmull-Rom,
  detail by biome style (hills, ridges, terraces, dunes, gullies), the escarpments sharpened, the drainage carved, then
  the towns' ground, then the roads, last. `minWave` leaves out detail finer than a far chunk can show (cheap, no alias).
- **A quadtree of chunks**, 64 x 64 each, split when nearer than ~1x its size, down to 128 m (2 m vertices); skirts
  hide cracks; every chunk has its own origin (a million metres across, no float jitter); a logarithmic depth buffer.
- **Water is the same field**: lakes from the model's water cells, named rivers as channels with a surface. A water
  sheet's dry vertex next to a lake takes the lake's level (the plane runs under the shore), next to a river it SINKS
  (a river's level carried sideways stands over the land downstream as a slab). Fill dry vertices from a copy of the
  wet levels, never in place (a sunk vertex counted as wet chains a plane down a slope).

## Flora at that scale

- **Seed by cell, decide by position alone.** Each kit's pass table is data; a tile's records are a pure function of
  its cells plus a margin, and the spacing (a weaker tree yields to a stronger one within its keep-clear) reads
  neighbours from the margin, so a tile built alone or in any order is identical. The probe proves it (three orders).
- **Trees as variants**: each species grown a few times by the kit itself (`KIT.make`, `KIT.grow`) into a nursery,
  drawn as instance pools by level (hero, mid, far impostor).
- **A kit's registry closes with `BIO.kitEnd` in its LAST fragment.** Kits grow (a fauna fragment appended, the end moved
  into it); a host that lists the old fragments never closes the registry and every later kit's items land in it
  ("no item strap"). Make the host's build fail when a kit's last listed fragment does not call `BIO.kitEnd`.

## Placing a built settlement: bake it, do not port it

Every settlement build was one scene: kit buckets (one InstancedMesh per shape and material family for the whole
town), merged families, its own terrain mesh, flora, life, interiors. There are no per-building groups. So:

1. **Discover first.** Open the built page headless and list every drawable with its tags (`userData.fam`, `kit`,
   `merged`, `biome`, `lifeLabel`, `inspectFn`, `ifam`, `isTerrain`, `isWater`, inspect labels, kit item names). Choose
   the keep rules from what is really there, not from the docs.
2. **Keep** kit buckets, merged families, Ancients site meshes, water; **drop** flora (`leafy`/`bark` families, the biome
   kit, tree/moss/vine items), life and fauna (figures; anything instanced with no kit tag), interiors, furniture, the
   terrain mesh, the build's own highways. Clip to a footprint (instances by position, merged meshes by triangle).
3. **The ground**: photograph the build's terrain mesh from straight above (orthographic, north up, no fog, everything
   else hidden, an sRGB target) with its own shader. The painted "ground canvas" is only the paint its shader mixes in
   (street and water marks): used as albedo it comes out white.
4. **Quantise** (Int16 positions and uvs, Uint8 colours, gzip; normals remade on load), but give each grid a scale:
   a fixed 1 cm step spans +-327 m, and a town with a 934 m drop had its floor clipped 48 m high, burying its lower city.
5. **Read results back in pieces.** One 100 MB string returned through `page.evaluate` took 28 minutes; the same data in
   8 MB slices took one. Keep the result on `window` and slice it.
6. **The land under the town**: inside the footprint the world's height is the town's ground 3 m under the tile's ground
   mesh (covered), easing back over a band; lift the town so its ground meets the land at its centre or a named anchor,
   or set a town that floats on its water on the lake's surface. No flora inside.
7. **Serving**: the Artifact service serves no binary type (publish tiles as base64 text parts under 16 MB), and a
   gallery frame may block fetch altogether: test for the tiles before laying out the land and run without them.

## Setting a page's town down on the real ground (Theodiga, 2026-12-08)

When the page's town was planned on the page's own ground and the world's ground differs, place the page's plan; do not plan again.

1. **Sample the world's ground in the town's frame first** (`godot/tools/theodiga_town_ground.gd`: the region's `height_at`, with
   every cut made, written as an int16 grid). The bake and the Godot drawer both read this one ground, so every seat agrees
   with the drawn ground (Theodiga: within 0.05 m on 405 lots).
2. **Run the page's town maker unchanged, fed that ground through a rigid placement** (`settlements/theodiga/world/lay_town.js`:
   centre, turn). Choose the placement by search, scored by the census the laid town keeps rather than by bare land:
   the land-only score put a gully through the salvagers' quarter and lost about 500 people. Accept a placement when
   every quarter is within 35% of the page's people, and record why the total falls short.
3. **Test the laid records with negatives** (`test-th-town-world.js`): no overlaps, none on a street, buildable ground under
   every box, the census by quarter, a rerun to the same bytes. Test the seat as "between the lowest and highest ground
   under the box", not "the ground at the centre": core/city seats a lot on its low corner, so a centre test fails most
   lots on a slope for no fault.
4. **Mount from the town table on a worker** (`godot/xanadu/xa_theodiga_mount.gd`): built out of the tree, added whole
   within the entry's `mount_r`, dropped past `drop_r`. A shot jumps the build onto the main thread.

**Where else this applies**: every page town the sphere's sessions port (Qiblai, Gihon, the lake towns), and any town
whose site moved from where its page placed it.

## three.js r128: per-instance colour is not in the program cache key

An InstancedMesh WITHOUT `instanceColor` can be given a program compiled for one WITH it (same material settings) and
then throws every frame: "Cannot read properties of null (reading 'isInterleavedBufferAttribute')". Once such a program
exists (one town tile), the flora pools inherit the fault far away. Give every InstancedMesh an `instanceColor`
(white where you have none). Cloning the material does not help: the cache is keyed by parameters, not by material.

## Highways

- **Route in two passes over the land as it will be** (the towns' ground in, the roads out): a 2 km grid over the
  region with a step cost rising with the fourth power of its grade (and far more past twice the ruling grade, so the
  route hunts for ramps), then a 200 m grid in a corridor where the grade's cost rises steeply past 8 % (slopes too steep
  zigzag). Water costs dear but crossable.
- **Give the line a finished height**: the land smoothed along it, held to the grade both ways (iterate forward and
  back), water a floor inside those passes (not after: a step), both ends pinned to the land so roads meeting at a town
  meet at its level. Simplify (Douglas-Peucker in plan and height) or the page bloats.
- **Shape the ground with envelopes, not weights**: above a road the land may rise no faster than its cut bank, below
  it fall no faster than its fill; clamp between the lowest cut and the highest fill of every segment near. The
  carriageway is exact, junctions and switchback legs keep their own levels, and min/max of continuous bounds stay
  continuous. A weighted blend averaged two roads' levels at a junction and put both 90 m off the ground.
- **Probe it**: the road lies on the land within 0.3 m and keeps its grade (junctions counted apart); nothing grows on
  it; each check with a negative control.

## Debugging a streamed world

- SwiftShader (headless) runs a heavy world at ~1 frame a second and loses its context on big scenes: use it for probes
  and settled screenshots, not to replay a live session. Replay in the desktop app's own browser (GPU); when its pane
  is hidden the frame loop stops, so drive frames by hand (pump, draw, render) and yield between views so async loads
  (tiles) arrive.
- When a user reports an error at a place, replay the path, not just the place: the fault above came from a town
  visited earlier.

## An archipelago region, and planning towns on it (the isle demo, Oct 2026)

Learned building Krator's `openworld/isle-demo` (the Ring Sea isles at 1:1, little-demo's fragments read in place),
the `biomes/ringisles` kit that feeds it, and the site planner for its two towns (`settlements/isle-demo`).

### The sea and the coast

- **The sea must read as sea from every height.** The water surface is drawn only in a window round the camera; beyond
  it the eye sees the ground. Colour the ground under the sea by its depth (shallow turquoise to deep blue, close to
  the water's own tone so the window's edge hides), or from high up the archipelago is beige land with no sea.
- **The coast is terrain, through one hook on the height function** (`WORLD.landHook(x, z, h)`, after the fine detail):
  a lagoon floor near the shore, a reef crest a few hundred metres out with passes broken by noise, the fore reef, and
  mangrove flats at the waterline. Every reader of the height (chunks, fields, water beds, flora) then agrees.
- **A hook on the height must not ask the full water function.** `water()` read the rivers, the rivers read `H`, and
  `H` called the hook: infinite recursion. The hook reads only the lake/sea level (`lakeWater`), which needs no height.
- **Seagrass and coral are flora with a depth window** (`inWater` passes, `[-max, -min]` m), not floor. A world whose
  floor admits only land needs nothing else.

### Climate classes from a coarse raster

- **Counting nearest-pixel samples gives a staircase.** Five, then nine, warped samples of the 2 km class raster still
  drew stepped 2 km edges seen from above (the warp was only +-200 m). Blend the four pixels round a warped point by
  where it lies between their centres (a sharpened ramp: a class owns the middle of its pixel), warp broadly and finely
  (+-1 km at 1.3 km): the boundary bends. Cheaper too (4 lookups, not 9).
- **Probe a field across the visible edge before fixing it.** The first fix went into the class weights; a probe along
  a line showed the field there was flat and the steps sat elsewhere.

### Kits, packs and heavy sites in the world

- **A kit that borrows other kits' species presents one entry per registry** (each lender's species grown by the
  lender's own make/grow in the lender's registry), or the nursery harvests from the wrong registry.
- **White plants in the world = the kit's texture pack is missing from the world page.** The kit page carries its pack;
  the world must carry every kit's (sidecar files beside the page keep it under the size caps).
- **A site with millions of triangles is built lazily, per site, when the camera comes near**, at reduced density (the
  geyser fields: the layout laid at start, so the relief and the ground paint are always right; meshes on approach,
  one site a frame).
- **Scale-model features carry kinds; filter by kind.** Two of sixteen "vents" were not geysers (no kind, larger
  radius), and the fields and views counted them.

### A site planner on the world's ground

- **Plan each town in its own frame**: metres round its settlement point, the sea at 0. Save the frame with the drawing
  (`{frame: {x, z, sea}, ...}`), so the city plan and the bake put it back exactly; a later default never moves a
  drawing.
- **A settlement point on a 2 km map can lie inland.** Before laying out a sea-trading town, measure the shore from its
  point; if the planning square holds no sea, move the frame toward the coast (record the shift in code too) and add a
  check that the square holds land, the point and a shore.
- **The planner's ground is the world's height function itself** (its fragments read in place), checked to the cm at
  sampled points, with a negative control (a frame moved 50 m must fail).

### Scale Model `5.1` edits, alpine lakes, canals and ephemeris coordinates (`5z`)

- **Account for `legacy_shift = (+272, +330)` px when calling `ATMOS.siteAt`.** Scale Model `5.1` (`1821 × 1723`) expanded NW by
  `(+272, +330)` px over `4.21` (`1549 × 1393`), while `ATMOS.siteAt`'s default `refPx` is still `4.21`'s `(764, 690)`. Subtract
  `(272, 330)` or pass explicit `{ latitude, subGiantLon }` to `ATMOS.skyBiome` so solar azimuths and solstice axes match the site.
- **Measure `st.jpg` and `t.jpg` elevation ramps empirically on `5.1` (`0 m = 1.6 atm`, sea `-1,500 m`).** `2,500–4,800 m` is
  montane green; snow crests appear only at `5,600–7,400 m` on `t.jpg`, while on `st.jpg` `5,300–6,350 m` ranges are warm
  mahogany/rose-granite (`[128, 73, 54]` -> `[156, 99, 83]`) with rose-firn only above `6,300 m`. Weight synthetic paint by
  `sstep(20, 240, |En - E_orig|) * perim_feather` (and noise-scallop massif boundary tapers) so political polygon edges vanish.
- **Flood alpine lakes by carving dendritic U-valleys first (`En < wlev_m`), never by stamping constant-width polylines.** Add
  tributary alluvial fans to pinch multi-basin fjords, assign `En[lmask] = natural_bed[lmask]` directly (not `minimum`, which
  inherits pre-existing canyon holes), keep passes as warped `4,200–4,700 m` cols, and carve dense `1 px` river chains starting
  strictly below ridge divides so post-carve `priority_fill` never plugs diagonal gaps into dams.
- **Engineered canals (`KCANAL`) are stepped horizontal water pounds** separated by lock sills, with street ways clipped against
  the canal prism unless bridged and every bridge audited for `soffit_y - pound_wlev >= vessel.airDraft + 0.35 m`.

### Continental Godot Slices, Biome Feature Parity & One Grand Simulation (`5ad`, Nov 2026)

- **Point-in-polygon check every station against `51-region-store.js` before building.** `nhighlands/stations/tiguantin` (`5.1 px = 1138, 858`) was planned and built `710.2 km` SE outside `n highlands` inside `e highlands` on *Lesser Throne*. Always verify containment in `tools/scale-model/model/src/51-region-store.js` and subtract `(272, 330)` for legacy `SITE.sky`.
- **100% biome-feature open-world parity & `>= Oidong / High Rift` density:** When biomes port to native Godot 4.7.2 after the final HTML refresh (retiring standalone `.html` viewers for a single packaged Godot `.exe` viewing host), **every signature feature in a biome kit** (travertines, prismatic springs, geysers, fumaroles, mudpots, karst windows, lava tubes/skylights, stacks, seracs, salt polygons, thermal/bioluminescent flora) **must appear at `>= 1` concrete locations on the open-world map** — verified by an automated feature-coverage check alongside denser canopies, thicker 3D foliage (zero stick plants) and all plant growth stages (seedling → sapling → mature → ancient → snag/deadfall).
- **Port settlements with their open-world slices, then anneal into One Grand Sim:** Do not port standalone settlements in isolation unless already Godot-native or on an active cut; port each settlement when placed onto its cut open-world slice with live running sim and economy (`Oidong / High Rift` → `Xanadu` → `Catch / Bowl` → `West Rift`), while parallel mechanics testbeds (e.g. `Jimjam` & environs) anneal cleanly at their borders into one unified planetary simulation.

### Tooling traps (Windows, the app's browser)

- **A synchronous `settle()` longer than the browser tool's timeout** (45 s) blocks it: call it in chunks of ~40 s.
- **The in-app browser pane can stall a page's load when several heavy world pages are open** in other tabs. Close them.
  A page that hangs there may load in under a second headless; pause it over CDP (`Debugger.pause`) to see where it is.
- **Do not write code containing `\n` or `\r\n` through a bash heredoc**, and do not rewrite source in Python text mode
  on Windows: escapes are eaten, and text mode turns `\r\n` into `\r\r\n`. Use the editor tools, or binary mode.
- **Hash another build's files with line ends normalised** (CRLF to LF), or a checkout's line ends read as a change.
