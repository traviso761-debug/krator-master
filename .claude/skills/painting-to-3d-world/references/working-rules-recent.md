# Working Rules — Placement, Geometry, Style, Interiors, Budgets, Shaders, Verify, Shared Code & Git (Rounds 1b–5ad)
# Working Rules — Placement, Geometry, Style, Interiors, Budgets, Shaders, Verify, Shared Code & Git (Rounds 1b–5ag & Dec 2026 Sweeps)

Extracted verbatim from `SKILL.md` so both `SKILL.md` and this reference fit cleanly within a single read (`< 46 KB`).

**Placement**
- **Reserve before you build**: every footprint is in the mask and the obstacle list before the pass that could hit it.
- **The first pass owns the keep-out.** Flora runs before buildings and can only refuse them: leave parks' middles and
  scheduled plots unplanted in the flora pass itself (1b, 5b). Late passes are a chain: lamps, furniture, flora (5m).
- **Ask the oriented box, not the centre**, inside the yaw / nudge search, sampled on a ~4 m grid over the whole box,
  not corners plus midpoints (1b; `references/placement.md`).
- **A raster mask has a resolution**: every setback clears a pixel and a half past the stroke; a pixel the stroke
  touched is blocked (1b Dalab). Know when each mask snapshot was baked.
- **A fill that comes up short: histogram the refusals by test before touching a parameter**; loop to the target count
  or an attempt cap, never `if(!spot) continue`; publish achieved-vs-asked on `window` (1b Roketstad, Dalab).
- **Formula placement needs a hunt and a loud failure**; give a fixed landmark exactly one legal freedom and a
  least-bad fallback; tag deliberate exceptions (`free`) instead of loosening the invariant (1b).
- **Audit the kit against what was built**: placed-by-key vs the catalogue, the zero list as an invariant, every filter's
  rejections counted by reason (1b Yuni; `scripts/audit_placement.js`).
- **Fit to the DRAWN mesh, not the analytic outline.** KSTACKS walls stand up to 12 m inside `footR`; a battered wall's
  face is 20-60 m inside the interior's wall. Place doors, stairs, brackets, facades and anything hung on rock by rays
  against the rendered surface (reach limited to ~12 m), and record the distance so a check can measure it (5j, 5p, 5t).
  The same holds for the ground: its 10-16 m cells bridge anything narrower (a river ribbon z-fights, a camera sits under the
  mesh, a tree stands on a basalt step `terrainH` calls gentle): audits take `KDRAWN.h` (checks catalogue); draw a channel's
  cells finer with seams on the coarse neighbour's lines (5w).
- **Things on the ground lie on its slope** (tilt to the normal over the footprint, seat at the lowest point); a gate
  on a slope gets a cut-and-fill pad, then every cached copy of the ground is refreshed (5m, 5u).
- **Bucket every spatial query before making it exhaustive**: `core/space` (`KSPACE`), never a new grid (1b, 5u).
- **Placement draws from `core/rand`** by (world, cell, index, salt); a record's id is where it stands, to the cm (5q, 5u).
  `KRAND.hash` floors its arguments (a string id becomes 0) and folds seed XOR the first value (seed + k correlates): pass
  strings and derived seeds through `KRAND.child` (5x).
- **Two "parallel to X" rules can force a clash**: moor off the pier head, audit hull against pier (5m).
- **A place named relative to a landmark may belong to another pass**: place it from the pass that owns that ground (1b).
- **Every table-driven dispatch asserts completeness before the pass** (every species has a builder, every bucket
  exists); replacing a species is a four-place edit and a grep for zero (1b Rift).
- **Write the compass into the geometry header** (`x east, z south, north is -z`); views derive their targets from the
  builder's own selection, never from an index that matched once (1b).
- **Declare a footprint after the overhangs** (horns, eaves, stairs, guy anchors) (1b), **then measure it**: build each def
  alone, push small geometry's vertices through each instance matrix (a box of a box overstates ~1.5x), and fail on any
  piece past its lot. Crowns spread past trunks: give the planting helper the room to the lot line and fit the crown; ropes
  and pennant lines go to posts inside the lot; a plan laid round one anchor is checked whole, not part by part (5v).
- **Name the run axis of every strip helper** (hedge, rill, wall, fence) in its header, and use the same axis everywhere (5v).
- **A random size in another kit's stream** (a biome tree's crown) cannot be capped afterwards: seed that stream from yours,
  replay its first draws to learn the size, reset, call with a scale, and error if it still exceeds (5v).
- **Pinned lots that do not overlap can still differ in level** (18 m at Erewhon's palace and Dome): probe the level at
  every seam as soon as you pin, before views. Then probe the built faces' real gap, not the lots, before designing a
  connector; to join levels move a door, not a room; cut terrain on its grid's vertices; give the world's generic passes
  (retaining walls, tiles) an exclusion box; stand new walls 0.1 m proud of what they meet (5v).
- **A hold or skip that matches by place** (everything inside a polygon) catches too much: match by key, and prove the held
  thing still yields its rooms, furniture and floors with a counter the audit reads (5v).
- **On floating wards, hollow rings or notched piers, test all 4 rotated OBB corners** against the outer polygon, moon-pool/notch
  cutouts and bridge landings; clip every bridge or ramp to both outer rims by 2-step fixed-point ray exit (`rx = -atan2(dy, len)`
  in `'YXZ'`, truss/roof offsets rotated by `_q4`), never centre-to-centre (5aa).
- **In macrotidal or flood settings, coastal actors follow `eta(t)`** (`submergedNonDivers === 0` across low/high spring extremes,
  paired with a fault-injection negative), static shore flora checks against tidal datum, and dynamic fleets that sail away (`visible = false`)
  must not leave empty `REGISTER` volumes behind (`registered-volumes-non-empty`) (5aa).
- **Clip rivers at the sea, overlap them into inland pools**: fade `WATER.flow` at `WATER.open` shorelines (`water-mouths`),
  but overlap a chute 15-35 m *under* upstream and downstream `WATER.still` pools (1 cm below pool level, `endFade: 9`) with a
  $C^1$-continuous centreline (`sin(TAU*t)`, never an unclosed phase jump at the boundary) so dry bank gaps never show (5z).
- **One `KTAGS` store per biome page**: `BIO.init({ tags: '<name>' })` defers store creation to `BIO.bake()`, so a host fragment
  that calls `KTAGS.create` itself splits flora and landform tags across two stores (`export-profile` misses `flora_00000`);
  call `BIO.tagReg()` once after `50-core-tags.js` loads (5z).
- **Lock canals (`KCANAL`) are stepped horizontal water pounds, never an inclined ribbon**: clip `KCITY` street ways against
  the canal prism unless bridged, audit `soffit_y - pound_wlev >= vessel.airDraft + 0.35 m`, and seat overshot/breastshot
  waterwheels to live headrace (`wheel_top + 0.4 m`) and tailrace (`wheel_bottom - 0.15 m`) contours (5z).
- **Curtain walls meeting towers on sloped ground** gap on the downhill face if butted to the outer radius: socket wall
  endpoints `0.35 * R_tower` inside the tower core and carry footings below the lower endpoint (5z).
- **Grass belongs inside settlements too**: populate unpaved lawns, parks, orchards, courtyards and roadside verges inside
  settlements with wind-animated 3D grass swards, strictly masked off paved streets, building footprints, indoor floors and water
  channels; never ship trunkless foliage cones or sparse "stick plants" — couple 3D bark trunks/limbs with wind-reactive crowns
  across seedling, sapling, mature, emergent and deadfall growth stages (5ad).
- **Inset coplanar masonry soffits & clear peering hands**: inset marble/masonry soffits and spandrels `0.02–0.04 m` inside outer
  parapet faces to prevent distance Z-fighting, and clear held hand props (`{}`) + calibrate ocular height when NPCs peer into
  telescopes or walk-up instruments (5ad).
- **Toggleable 6-mode weather + surface snow accumulation**: expose `Auto | Clear | Rain | Storm | Fog | Snow` in dev HUDs, keep
  snow emitters tight round `cam + (0, 8, 0)` (`restart()` on toggle), and pair snowfall with surface snow accumulation on
  upward-facing terrain, roofs and props (5ad).
- **Eliminating stand-in flora without `buildFar` blob regressions (`settlements/blakhed`)**: when replacing kit stand-in trees/planters (`xaPlant`, `vnPlanter`, `kFloraSocket`) with real `core/biome` species, capture world-space `FLORA_SOCKETS` into biome plantings **and** set `lod.mid > R_world` along the world's `origin` spine (asserting `(fb.far || 0) === 0` in `verify.py`) so `55-biome-*-trees.js` never drops stacked cone/icosahedron `buildFar` blobs into outer views (`Over the ford`).

**Geometry and kits** (one line each; the incidents are in 1b and the stories)
- Replicating a hand-built asset elsewhere: call its own shape generators with its literal numbers, never re-derive (§2).
- Stairs that do not start on the ground take a `flight(y0, y1)`; outside stairs in runs of at most 16 with landings (1b, 5j).
- An instanced dome turned over is a bowl: check anything hung from below at eye level (1b). Single-sided roof domes vanish from
  inside: give walkable domes an inward-wound soffit shell or `DoubleSide` (5z).
- Rotating blades: Euler `'YXZ'` (yaw, then roll about the axle), not a beam basis that flips when vertical (1b).
- A modular wall is a contract: fixed segment length, parts inside `+-L/2`, joins proved by a demo that calls the builders (1b).
- Soft furnishings need a soft primitive (pillow, bolster); a dome exponent that is low is still boxy (1b).
- **Never draw natural igneous outcrops with `BoxGeometry` cubes**: even displaced and textured, boxes read as crates; build
  multi-lobe spheroidal tors from `IcosahedronGeometry(1, 3)` with 3D `KRAND.fbm` exfoliation, sheeting planes, triplanar world
  UVs and ~15% slope burial (5z).
- **Fuse two architectural traditions by structural zone, not by overwriting every part**: e.g. Classical/Near-Eastern stone
  podiums, peristyles, Ishtar portals and rotundas under Southeast Asian tiered roofs (`pyatthat`, `prasat`, `sala-nam`); and
  stand waterside colonnades on a continuous plinth and balustrade, never as bare columns in water (5z).
- One asset on two kit sheets: tag (`kit` as an array, per-sheet row overrides), never copy (1b).
- Parallel building agents: rows and presets from a `row` field, a fragment, prefix and seed block each (1b).
- A long dark line across a big sheet is usually the shadow map's edge: list long instances before fixing geometry (1b).
- Draw parts in their bone's frame and skin rigidly; plant feet in the world; measure pose directions numerically (5k).
- Things placed by a fraction of a curved room clip its wall: offset by the piece's own half-size (5i).
- A hollow body needs a ceiling and storey slabs that are rings; no dark voids, a real opening behind every hole (5r).
- Point a vocabulary test at every kit's source (a regex over `biomes/*/src`), not a list (1b, 5q).
- A correctness check that fires on nearly everything is usually too strict at a boundary (route endpoints at docks) (1b).
- Monopitch / shed roofs need triangular side-gable spandrel prisms (`[wallTop, eaves, ridge]`); flat parapet roofs step the
  slab `-0.08 m` below parapet bases and copings `+0.04 m` proud so rooftop views never z-fight (5z).
- Multi-kit cities seal each kit into `KRATOR_KITS[id]`, pack detail maps into one lazy `DataTexture2DArray` host (constant
  WebGL2 sampler count `<= 16`), and export one shared per-kit GLB library for Godot (5z).
- **Open courtyard arcades (`riwaq`) vs. opaque mud backing (`xa_serai`)**: calling `xnArcade` without `{ open: true }` or standing it `0.2 m` proud of a full-depth mud/earth range fills every arch with opaque brown backing; recess ground/upper ranges `>= 1.8 m` behind an `{ open: true }` stone arcade with a soffit ceiling slab and upper balustrade, placing room doors on the recessed wall.
- **No rectangular spandrel boxes under pitched eaves (`kits/talovolci`)**: never extend rectangular wall spandrels or pediment backing boxes into pitched gable/hip volumes where eaves drop below `wallTop` (spandrel peek-through); terminate backing within the horizontal entablature or clip to the exact roof pitch.

**From reference images to a style** (5v, the Pleasure Domes and the citadel)
- **Read each reference for its rule, not its picture**: one line per image ("every voussoir a check, carried down the
  jambs"), then a table kind-of-room -> wall, floor and ceiling pattern, kept as data; a new reference becomes a row.
- **Split pattern in two**: a repeat that must not slide when a block is resized (courses, checkers, chevrons, paving) is a
  world-aligned shader (stone from world position and the face's dominant axis: one course runs unbroken round wall, pier
  and drum for no triangles); a repeat that follows a curve (voussoirs, receding orders, gores, treads) is instanced
  geometry, the stone chosen by instance colour.
- **Instance colour is a free data channel** on a patterned material (a per-building balance of black and white on one page):
  strip `color_fragment` so it is never shown as colour. Keep every look decision one constant: the owner reverses them.
- **Hollowing an existing solid exposes its hidden slabs** (a lathe dome's floor disc, cornice and band boxes): list every
  primitive crossing the new void and look straight up in the first shot. Indoor trees through a biome species come at the
  species' size: name it, pass a height, look at one first. Tune vein masks on a sunlit face.
- **Budgets bite on the sheet**: a def drawn in three variants costs three times, and builders that ignore `o.v` are still drawn
  `nv` times (`nv: 1` is the fix, not a raised cap); coarser arch curves and fewer gore and baluster segments are the cheap wins.

**Interiors and walkability** (5v; `references/large-buildings.md` for the blueprint method)
- **A large building is room data before geometry**: decide the lore forks first (who sits where, the chamber's shape),
  then rooms as rectangles with floor and height, doors linked to both rooms, a stairs list; ONE drawer builds walls, floors,
  doors and stairs from it, and the furnisher and `core/walk` read the same rooms, so drawing and audit cannot disagree.
- **Run the reach audit in node before a browser** (instantiate, `IX.walk`, stair strips, `KWALK.reach`): seconds, where a
  town page takes 10-30 minutes. `core/walk` takes `[x, z, y]`.
- **Lay out stairs before rooms and doors**: a flight stays inside the room its head reaches; its head needs an opening in
  the landing's wall; check every door against every flight on the same wall line; generate stair fixtures (ry, h, a clear
  front) from the stairs list, never by hand.
- **Doorways need a threshold strip through the wall** (room floors are inset); a tall room's walls cross the upper rooms'
  doors on the same line: walk-only gaps there, and sill floor on both sides of a door through two walls.
- **Overhead boxes become walk floors** (lintels, rails, beams): draw them walk-off. **Hollow only works where the plan's
  footprint matches the builder's blocks**: probe the built blocks' sizes before writing set items; a decorative entrance
  block (iwan, porch) becomes piers and a lintel with the real door in the hollow wall behind.
- **One source per structure**: where a builder draws its own walls, the set item only furnishes (its walk records and hollow
  wrap off), or two sources seal rooms and cover windows.
- **A piece built once at the origin and instanced** registers doors, tags and walk blocks at (0,0): hand them out as templates
  in the piece's frame, re-placed per instance under stable ids; give doors the placed copy, never the holder group.
- **Small round rooms are octagons** (a 16-gon's wall is narrower than a bed); decide early which buildings are residences.
- **Subterranean caverns (`KCAVERN`) with `KSHADOW` off at load receive full sun and hemiLight**: attenuate wall vertex colours
  by distance from `C.opening`, light the deep vault with shadowless `PointLight`s and emissive crystals, and stand the preset
  camera at the foot of the open skylight throat (`C.holeAt(x,z)`) looking into the nave rather than shooting a `cutLayer` hole
  from outside (5z).
- **Closed rooms need a light-cull layer, not a thicker roof**: shadow maps and sky ambient leak (~0.725 luma in a sealed vault).
  Put indoor meshes on an indoor layer bit (`INDOOR_LAYER = 2`, excluded from outdoor sun `light_cull_mask` and sky ambient),
  drive room bounce from a BFS doorway-portal table (`KROOMLIGHT`), chunk indoor `MultiMesh`es (~36 m cells) so shadowed hero
  lamps cull distant rooms, keep `cull_back` on thin partition walls, and drop shadowed ceiling lamps ~0.24 m below mounts (5z).
- **Openings and doors (sweep 2026-12-07)**: a shell merged by material before its doors are known is drawn uncut at them: cut it at every planned door after placement (post-apoc `91g`, Drum, Torus; check every `core/engine` kit and fork); a dressing (a zellige panel, a door surround) frames the plan's opening, never covers it (Erewhon's dars); a floor polygon seen from both sides takes an underside (Strongbow's rings); a cutaway that draws a unit's partitions only when it is opened (Arcoforte's `ensureUnitView`) must let a probe open every unit; a builder counts its planned, cut and uncut doors for the harness (`KDOORCUT`).
- **Plans, variants and dressing (sweep 2026-12-08)**: one generator holds every height for the sheets, the generated programme and the builder's skips (Theodiga's "THE DAM'S ONE PLAN"; `pitch = slab + clear`, never storey `h = pitch`); leave out what a plan unit inhabits and draw a thin shell round it rather than hollowing kit boxes; when removing things keep the `rng()` stream (mark `KIT.items[name].length`, filter after, decrement the cursor); a new state of a site is a branch of the one builder behind a flag, with the old states proved by a page fingerprint and every seed expression left as it was (Hub 01's dome holes moved); burnt and soot tints wash out under linear colour and strong lights (ledges took `0x0e0c0b`) and kit door voids stay pale unless remapped; wall-run decoration (dado, tapestries, torches) is laid on the cut wall pieces and marked `userData.decor`, never on the plan's rect (Voth: 5,083 doors barred); a terrace exit ends at the first face with open air, never tunnelled through planters or bands; a constant a new block reads goes above the block in a packed fragment (TDZ `ReferenceError` at build); a headroom minimum is its own named constant, not a wall thickness reused; preset view names may hold apostrophes (Hub 02's `VIEW-NAME` FAIL); quest hooks are written as a want or tension between two named parties on kg / quds / crews, so `core/city`'s quest tool can fill them from records.

**Budgets and counting**
- **Count every pass before you look at it**: after any pass change print counts per item and triangles per item
  (instances x geometry triangles), fix the worst three. The small many items are the budget, not the hero trees
  (5b, 5c, 5u). Budget the forest per LOD band; every species needs a far form. Estimate cell x area x acceptance x triangles
  before the first build (a 3 m cell: 28.6M triangles); a fauna `density` is groups per cell (5y).
- **Measure a sector, a forest or a fill before rebuilding it**: the numbers usually say placement, not primitives (1b, 5b).
- **Budget furniture on its own line** (measured + 15%), triangles per type, not per sheet (5d, 5r).
- **Draw the way Godot would**: visibility ranges, baked proxies, texture arrays (Kautoa 1,016 draw calls to 172) (5q).
- **Split `.tex` sidecars before raising texture bit depth, and index merged geometry**: check `check_budgets.py` (`>= 85%` of
  the 16 MB cap) before promoting normals to 8-bit; turn `BIO.INDEX_ITEMS` and indexed shell/clump merges on (saved 500 MB VRAM
  on Ancient's Valley alone) (5z).
- **Multi-kit capitals stay under 16 samplers via `KCITY.createSharedAtlas` (`DataTexture2DArray`, ~5 samplers) and `v=0` prototype
  deduplication** (`2,630` lots in `680` calls); filter foreign kit/biome packs by explicit `keep`/`exclude` lists so zero unsampled
  families trigger `unsampled-pack` (5aa).

**Shaders, colour and the engine**
- **Colours are linear under an sRGB output**: hex on materials and vertex colours renders pale; convert once with
  `convertSRGBToLinear()`; check one known-colour piece first (1b twice, 5d).
- **three.js r128 traps**: `instanceColor` is not in the program cache key (give every InstancedMesh one, white where
  none); `onBeforeCompile` closures with different constants share a program (build the hook with `new Function`);
  no `BufferGeometry.applyQuaternion`; SkinnedMesh materials need `skinning: true`; PMREM `cube_uv_reflection_fragment`
  leaks `#define v0 0.339` and `#define v1 0.276` globally (prefix custom GLSL locals); inject sampler-reading helpers after
  `#include <clipping_planes_pars_fragment>`, never `#include <common>`; `MeshLambertMaterial` has no fragment `normal` in
  `emissivemap_fragment` (pass a vertex varying) (5g, 1b, 5u, 5k, 5z; `references/threejs-pitfalls.md`).
- **Black is a missing input, not a dark texture**: an attribute the shader reads that the item never declared (`attrs:['aN']`
  on leaf cards), a material made after `ATMOS.heightFogScene` ran (hook it again), a carve `fn` returning `0` for `[0]`,
  `vertexColors` with no colour attribute, a dark tint on a coloured card, a hook another hook replaced. Read the material (5y).
  And `BIO.kin` creates vertex-coloured `biome:far` chunk meshes with `!material.map` at `BIO.bake()`: bind a packed bark map
  after bake or exempt `biome:far` in strict texture audits (5z).
  no `BufferGeometry.applyQuaternion`; SkinnedMesh materials need `skinning: true` (5g, 1b, 5u, 5k;
  `references/threejs-pitfalls.md`). Pass per-material numbers as uniforms and key `customProgramCacheKey` on structural flags
  after bake or exempt `biome:far` in strict texture audits (5z). Pass per-material numbers as uniforms and key `customProgramCacheKey` on structural flags
  only (97 programs to ~10); tag `KHOOK` composites (`__khst`) so `m.clone()` copies named layers instead of running them twice;
  count linked `ACTIVE_UNIFORMS` samplers (`min(16, GL)`); dilate `alpha < 48` texels on a `{willReadFrequently: true}` canvas (5z).
- **Godot 4.7.2 traps**: never write `ALPHA` or `ALPHA_SCISSOR_THRESHOLD` in an opaque `.gdshader` (kills Early-Z and forces
  fragment-shaded shadow maps across 6 cube faces); `PackedVector3Array` / `PackedInt32Array` inside a `Dictionary` are
  value-copied on read (use reference `Array`s when bucketing); `OmniLight3D` needs `SHADOW_CUBE` on `opengl3` (`gl_compatibility`)
  vs `SHADOW_DUAL_PARABOLOID` on Forward+ (5z; `references/threejs-pitfalls.md`).
- **Split texture packing by engine, and gate POM to flat hero masonry**: inline HTML keeps 3-map `v1` WebP (RGBA lossless WebP
  inflates +89% against the 16 MB cap), while Godot `BC7` pays 1 B/px for RGB and RGBA alike so 2-map `v4`/`v2` cuts VRAM `-33.3%`;
  promote smooth curved surfaces (`roughness < 0.35`, `specular >= 0.45`) to 8-bit normals (`xy8` / `hemi-oct8`) + `mipVariance`;
  apply planar POM only to flat coursed masonry within 25 m; gate leaf backlight by leaf normal; mean-compensate masked erosion
  kernels (`< 5%` RMS bias) so `reliefMask` leaves no shelf at a town's edge (5z).
- **Z-fighting is an audit, not a hunt**: at `1–2 km` a 24-bit depth buffer quantizes to `~0.10–0.15 m`, so scan upward (`ny > 0.75`)
  world-space triangles across static + `InstancedMesh` draws by 2D Sutherland–Hodgman (`|dy| < 0.15 m` without `polygonOffset` fails);
  extrude hollow rings and mitered ribbons instead of overlapping wedges/arms, strip `max(y) <= 0.045 m` `BelowGrade` kit skirts on flat
  decks, use extruded gable prisms (never Z-scaled 4-sided `ConeGeometry` spears), and raise `camera.near` (`>= 1.6`) (5k, 5s, 5aa).
- **Frame order and export shapes**: in `91-host-loop.js`, `ticks` run before `SUBS.view`, so a clock-jump `ATMOS.skylight` recapture
  inside a tick must call `SKY.update(0)` before `SL.capture()`; `EXPORT.glb(w)` returns `{json, glb: Uint8Array, stats}` (pass
  `bytes.byteOffset` to `DataView` and skip `BIO.baked`/`WATER.drawn`/`GROUND`/`FAR` in `EXPORT.sceneReader`) (5aa).
- **Wind once with the normal up** (a face on both windings comes out black); prisms want anticlockwise outlines; check
  every new primitive's winding by cross product (5b, 5i, 5p). In `core/engine`, `psurf(mk, (u,v)=>[cos(u*TAU)*r, y, sin(u*TAU)*r])`
  sweeps *clockwise* round `+Y`, so rising `v` (`dy > 0, dr < 0`) faces **inward/downward** (`(-dy, dr)`) and `fixWind()` matches
  indices to that inverted normal (hiding it from universal `winding` while `FrontSide` culls the near dome wall as "reversed
  transparency"): always pass `{flip: true, pole: [0,1,0]}` on outward domes and add a separate inset (`>= 10–12 cm`) inward liner
  for walkable interiors (5ab).
- **Dither every ground layer** (hex-cell bomb, `kdither`); a library set's mean colour is what 500 m shows (5t, 5u).
- **Anything on a clock is a pure function of the clock** (eruptions, felling, traps): stateless, the same in GLSL and
  Godot (5l, 5q). `core/atmos`'s onFrame wants seconds, not milliseconds (5p); `ATMOS.libration` wants world days (5y). The
  shared sky owns the fog (5u). The giant eclipses the sun daily at many longitudes (`ATMOS.sunHidden`): open a page outside
  it, and trace a night at 08:30 to that before moving a preset (5y).
- **Textures**: fill mortar before bricks; re-tile instanced boxes per face in world UV; unroll cone UVs as a cut cone;
  merged furniture takes triplanar detail maps; measure a generated pattern's period before cropping (1b). Full-colour
  `"pattern": true` families (`keep: 0.92–0.96`) want neutral warm-white vertex colour (`0xf6f0ea`, never dark timber palette hexes
  that multiply polychrome formlines/PCBs to brown), whereas `"tint": true, "mute": 0.25` (`keep: 0.35–0.40`) takes palette tints;
  re-apply `svLibMat('plain'|'brass'|'bone'|'flag')` after `core/engine/27-mat.js` so `kits/resources` ore veins stay textured, and
  keep at least one sampled surface per packed family (`0` `packUnsampled`) when wiring replacement textures (5ab).
- **Flattening a kit piece loses** instance colours, size-relative tiling and post-build maps: compare raw, flattened and
  merged side by side under one light (5q). A kit builder may keep state between pieces: build one key twice (5q).

**Verify and probing**
- **Verify by measurement, not by eye**; query the live scene (`page.evaluate` of vertices, boxes, colours) instead of
  re-angling a camera; filter a probe's target by every property, not count alone (1b).
- **Every check gets a negative control that must fail**, on every station, and is proved against the reported bug
  (revert the fix, see it fail) (1b Ring Sea, 5l, 5t, 5u); in node, `T.neg` (checks catalogue).
- **A suspicious regression: same-methodology baseline first** (disable the change, re-run the same measurement) (1b).
- **A failing verify you did not cause: run the committed / upstream page first** (WebGL context loss under memory
  pressure, shader errors upstream) (1b, 5r). The reverse also bites: **a committed page that passes proves nothing about
  `src/`**; it may predate the checks. Rebuild through `tools/build.py` before verifying (5w).
- **Spend GPU time last**: node tests, build, `audit_port`, `make_index`, `check_source`, `check_assembly` (seconds), then a
  SwiftShader probe per page (no lock), then `--assert` once, then `--all-views`. The lock queue is hours (5w).
- **Wait for the run's exit code**, not a word it prints ("syntax OK" matched "OK"; a crashed run prints no FAIL) (5r, 5s).
- **Iterate looks on the GPU, prove headless**: the app's browser pane (a `launch.json` static server, `?v=` cache-bust)
  builds in seconds; a hidden pane runs no frames (drive `pump` and ticks by hand); headless on the real GPU is
  `--use-angle=d3d11`; the GPU verify lock is shared by every session (1b, 5j, 5l, 5q, 5u). In the pane a shot lags a frame
  after `setView` (take two, or load `?view=`); a hidden pane's drawing buffer is 1x1 (`renderer.setSize(800,600,false)`
  before a pixel probe) and core/lod turns every chunk off (`?lod=0`); close the pane before a GPU verify (5x, 13 sessions).
- **Run an assertion pass alone**: screenshots in the same run starve it (5n). A rebuild during a run invalidates it (5l).
- **What a verify reads must be on `window`**: a `var` inside a page's build closure never is, and the check silently never
  runs (Mav's walk-and-reach looked green for weeks; turned on, 370 floors unreached). Expose a probe handle under its own
  name (`window._fooApi`; `window.FOO` beside `var FOO` is an assembly clash) (5v).
- **Measure the number a fix is meant to move, before and after**, and write it down: a fix that built clean moved nothing
  (Locus 390/510 floors both times), and "done" without a number was wrong twice in one round (5v). A brief's suspect is a
  hypothesis: probe the page first (`verify.py <page> --eval`); a fix whose negative control still passes was not the cause (5x).
- **A guard catches only the case that prompted it, and a fallback hides the rest**: a table lookup with a default
  (`BIOME_STYLE[n]||'desert'` drew 17 of 33 open-world biomes as desert), a tolerance scaled to the item's size (sprigs 1 m off
  their twigs passed), a null returned with no error (two of Voth's embassies). Give a lookup a loud miss the verify asserts
  empty, and a guard a second negative from a sibling case, not only the reported one (5x).
- **Time everything that runs at load**: registering every wall in `core/walk` cost 259 s; register on demand (5v).
- **A new universal assert fails untouched pages**: record those as "new check", not regression (5v).
- **Views are code**: after any placement change look at every preset's shot; a camera inside a neighbour passes every
  assert. Probe geometry claims numerically (inside the wall polygon, distance to it, wall thickness) (5v).
- **Untinted metallic gold renders silver** with no environment map: always pass the tint, check the first shot (5v).
- **Huge `page.evaluate` results**: keep them on `window`, read 8 MB slices (100 MB was 28 minutes) (5g).
- **Preset views are found, then checked**, and name their clock and probe (a geyser set off, the night switched);
  a view at a plant's foot stands inside its crown (1b, 5c, 5t).
- **Hiding panels for a shot never hides the canvas's ancestor** (`!e.contains(renderer.domElement)`) (5j).
- **Test every walk key by script**; a key event on `document` bubbles to `window` and fires twice (5d, 5j).
- **Prove a refactor by hashes**: hash every page and manifest before, rebuild, compare; only the intended may differ;
  removing drawing code shifts the random stream (`rngSkip`) (1b, 5d, 5q, 5r).
- **Rooms from inside**: interiors expose the exterior's shortcuts (one block across several buildings is a wall
  through the hall): look from inside every big room (5s). The placer's optional fill in a crowded room takes minutes:
  skip it where a layout fills the room and time every room once before baking (5s).
- **What `--assert` misses, the eye catches**: an interior needs a luma or wall assert per view (an adit passed black inside);
  aim the export box at the feature's own records; measure a raised landform against the ground in a ring round it, and count
  the pits it dams upslope; run a shared kit's own verify after each thing you add to it (5y).
- **Builders that check themselves (sweep 2026-12-08)**: a builder drawing from a plan checks what it drew against the plan as it draws and publishes `globalThis.KBUILDCHECK[check][builder] = {checked, bad, first}` on a plain load (not only behind `?interiors=1`), so the harness asserts it on every verify (`storey-y`, `slabs-drawn`, `floor-undersides`, `decor-gaps`: `tools/asbuilt/README.md`); answer "what is that" by querying the loaded page with one scratch script (JSON plus named shots), not by reading findings; a verify's own route can be the fault (Voth's Arena walk crossed the stair well); run a round as one background chain with a log per step and check each step's log and output timestamps, not the chain's last exit code; for builds with extra page commands (`kits/xanadu` `--halls`/`--temples`, `kits/ancients` targets) list the pages you expect to change and diff against `git diff --name-only`.
- **Check a kit's real bucket names before filtering `KIT.items`, and verify by close-up pixels**: `kits/ancients/src/71c-ring.js`
  uses `BOXC(d)` (`boxC`/`boxCR`) and `SLABC(d)` (`slabC`/`slabCR`), not `boxR`/`slabR`; filtering the wrong names passed every
  automated check while stripping zero crude boxes until close-ups caught them sitting on top of the replacement kit buildings.
  Assert the filtered-out count > 0. Also note `BIO.guardNegatives` reports `.failed`, not `.ok`: a `verify.py` runner must check
  `n.get('ok') if 'ok' in n else n.get('failed')` (5z).

**Shared code and moves** (5v)
- **Moving a fragment into core: delete every per-build copy in the same commit** (a copy with the same name wins over core);
  a deliberate fork is declared `ADAPTED` with its reason and a KNOWN_ISSUES line, never a baseline entry.
- **Stopping a vendored copy** breaks tools that scan the build's `src/` (`check_trades` `EXTRA_SRC`, `dep_allowlist`'s
  vendored lines): grep `tools/` for them. A kit reading an engine from the world that forked it is a backwards edge: allow-list
  it with MODULARITY-PLAN's reason in the same commit.
- **Moving a registry entry** (a room kind into a shared programs file): grep every consumer that guards on the name first.
- **A guest bundle assumes its home page's globals**: grep it for names read outside its closure; guard optional host calls
  (`typeof KDOORHOST !== 'undefined'`). Take a kit's own core list (or `--list-sources`), never a hand-copied list.
- **New fragments only some builds take** go in those builds' `build.py`, not the kit's shared list (other worlds' bundles
  and their pages stay unchanged). `reach.py` counts any build that lists a folder: check `build-inputs.json` before rebuilding.
  Opt-in is a new file, never an edit, and only where no build reads the folder whole (`core/minimap/`, `core/shader/`,
  `core/simulation/77-sim-*.js`; `core/host/` is a listing input of every build importing `host.py`: one new file there read
  88 builds STALE): use the module's own folder or a subfolder, and `tools/reach.py <new file>` must say 0 (5x, ten sessions).
- **A stray `;` in a shared const list** made globals that clobbered another kit's helpers ("poly is not a function"): node
  tests passed; load a page that draws the path. Fix it in core, never by wrapping it in a build.
- **Reach, views and fragments (sweep 2026-12-07)**: a kit fragment's text is in every page that takes it, so even an option off by default makes them all stale: wrap the kit from the region's adapter to keep the reach small (`tools/reach.py`); give every building, village and trade room a camera view by rule, not by hand (Longsong 46 to 86; `goViews` getters for rooms seated late); list a folder on `main` before numbering a fragment (two branches took `85i`); a level's thin supports must stay a pixel wide at its draw distance (bough rods tapering to 8 cm from 110 m left leaf clumps floating).
- **Names two fragments share (sweep 2026-12-08, integration)**: `check_assembly` flags any second top-level declaration (even `if(typeof X)var X`) and `buildlib`'s shared-scope rule flags column-0 `var`/`function`; `globalThis.X = globalThis.X || function(){...}` passes both (`kFloraSocket` in the `69c-vern-helpers` copies, `5bc9bf038`); a page-scope `const` already reaches `page.evaluate`, so never re-declare it on `window` (Zeijani's `REG`). Before fixing a red, prove whose it is: smudge `main`'s page beside yours (`git show origin/main:<page> | git lfs smudge <page>`, bytes in Python) and run its verify.
- **Standalone `core/engine` multi-kit graduation, kit extraction & CLI traps (`settlements/blakhed`, `kits/dalab`)**: sealed `VERN` bundles (`55v-*`) **must** sort after `38-furniture-bundle.js`, `39i-interiors-bundle.js`, **and** `50-core-furnish.js` (`KFURN`) or `VAF` evaluates `null` and skips all hollow interiors; `core/biome` bundles (`56b-*`) sort before `92-world.js`; replace `core/city`'s `EXPORT` stub via `{ by: 'city' }`. Lifting fragments from `settlements/<x>/src/` into `kits/<x>/src/` changes their ratchet key in `check_source.py` (`ORNUM` — fix `||` to `== null ? d : x`) and `check_core_use.py` (register 2D texture-baking `getImageData` in `OWN_OK`, e.g. `69d-dalab-mat.js`); use `dnSkipRng(n)` instead of no-op `*Folk`/`*Priest`/`*Giant`/`*Animal` definitions (`check_kit_proxies.py` forbids the helper names themselves). Never include `'--vendor-check'` in a vendor-free `build.py`'s arg-skip tuple (`check_vendor.py` auto-discovers builds by grepping `'--vendor-check'`), and always invoke `python3 tools/build.py <build>` **one build per command** (extra build paths on the same line get recorded as flags into the first build's `build-inputs.json` `runs` map).
- **Build-script bundler and global-rewrite traps**: two kits named `kit_bundle.py` (`kits/interiors`, `kits/ancients-interiors`)
  silently collide in Python's `sys.modules` — load the second via `importlib.util.spec_from_file_location`. When renaming
  Ancients-kit globals (`tick`, `terrainH`, `REGISTER`), rewrite every loaded `kits/ancients/src` fragment (`36-decor.js`,
  `69-mat-salvage.js`, `71c-ring.js`), not just `10-core.js`; a thrown arcology builder manifests downstream as a spurious flora
  attach-audit float. List `core/atmos` sky files explicitly (globbing `89-atmos-*.js` pulls in street/sewer/fog modules);
  attach `KCITY.lib` inside a `core/city` closure; include any upstream Post-Apoc building fragment whose helpers a derived kit
  calls (`40-dw-small.js` for `dwHatch`/`dwPlanter`); and house shared vassal sets in a kit to avoid lateral `settlement -> settlement` edges (5z).

**Cloud containers and long runs** (5v)
- **A local worktree too**: `python3 tools/lfs_needs.py <build> --pull` (checks catalogue); `git lfs checkout` restores
  from the shared store offline (5w). Make it the first command, before any build: seventeen sessions still met pointers one
  folder at a time, and some builds pack them silently (kits/ancients' tex sidecar; "dmVyc2lvbi" in `textures-decoded` is
  "version https") (5x). When `/home` is a small 20 GB disk and `/tmp` is larger, point LFS storage at `/tmp` first
  (`git config lfs.storage /tmp/krator-git-lfs`) so multi-kit pulls do not fill `/home` (5z).
- **First**: `git lfs install --local`, then `git lfs pull --exclude="archive/**,godot/data/**,host/**"` (or the build's
  `--list-sources`), including run-time side files (`dist/kchar/*.js`, `interiors-core.js`): a pointer read as JS is
  "Unexpected identifier 'https'". `stash`, `checkout --theirs` and merges can turn pages back into pointers: `head -c 40`.
  `git lfs pull` can stage pointer files with no LFS attribute: add by path. `pip install playwright` if missing; a script
  with its own launcher takes `harness.launch_chromium` (the container's Chromium is `chrome-linux64`).
- **SwiftShader is slow and memory is the limit**: a verify takes 3-25 minutes, Erewhon ~4.4 GB and a 32-minute interiors
  audit. One heavy page at a time (never two concurrent headless Chromium processes in an 8 GiB no-swap VM, and at most 1-2
  stations per 10-minute command), from a queue script that writes one result line per page (resumable after a container
  restart or the 2-hour background limit); every `--eval` in the same load; `--cam=x,y,...` with the equals sign (5v, 5z).
  Because `KRATOR_GL=swiftshader` runs with `lane none`, serialize parallel agents' verifies with `flock /tmp/krator-swiftshader.lock`;
  shader program count (`165` vs `45` via `SharedAtlas`) multiplies universal `readPixels`/sampler check time `40x` on Subzero (5aa).
- **Before triaging a merged branch, run the suite on its merge base** in a worktree (16 of 20 failures were old); many tests
  failing together usually share an environmental cause (an unfetched file). A golden failing with no source change is
  Node 22 vs 24 last-bit drift: run it under the other Node before rewriting it. In a container a killed process stays a
  zombie that `kill(pid, 0)` still sees: read `/proc/<pid>/stat`.
- **Experiment in a worktree**, never by swapping a shared source while a batch builds; to attribute a fingerprint or hash
  difference, rebuild that one build with only your change reverted, at the same HEAD.
- **Survive a cloud microVM drop and package CSP-clean preview HTMLs**: a dropped VM (`RPC::CANCELLED`) leaves the UI stuck at
  "working" and loses untracked files — commit and push checkpoints early, and keep `// ==================== <filename>` fragment
  banners in `build.py` so a lost `src/` tree can be extracted verbatim from persistent HTML viewer artifacts. Standalone preview
  HTMLs for sandboxed iframes need a safe `localStorage` fallback shim, inlined `three.min.js` + WebP-deduped sidecars under
  20 MB (`__KMAT_DEDUP`), no `new Function` in `26-matlib-bind.js` (use a unique per-id `<script>` callback), and `node --check`
  on every `<script>` block (5z).

**Text traps and edits**
- **Assert every scripted edit applied exactly once over its whole block** (`assert s.count(old) == 1`, replace by the
  block's extent, reread the region) (1b twice).
- **Heredocs mangle backslashes and escaped quotes** (`newline='\n'`, `\\'`): use the Edit tool, or write the edit
  script to a scratch file and run it (1b, 5h, 5u). Ten more sessions lost an edit this way in 5x (a raw 0x08 in a regex,
  apostrophes in JS strings); PowerShell here-strings mangle the same text. Python `< 3.12` refuses backslashes inside `{...}`
  f-string expressions (`SyntaxError`) (5z).
- **A rename across builds is three edits**: prose (case-preserving), identifiers and data ids (leave them), the
  owner's quoted words (leave as said); ask the scope when it reaches shared code (1b).
- **Split a fragment over ~60 KB at its section markers into lettered parts**, byte-identical by hash; split interleaved
  code by parsing (espree), not by hand (1b).
- **Commit with `python3 tools/commit.py -F msg.txt`** (checks catalogue); edit text with the Edit tool, never a
  `Set-Content`/`Out-File` pipeline. Never `git commit -F -` or `-m @'...'@` in PowerShell: the message becomes pathspecs
  (eight more sessions in 5x, after the rule). In a PowerShell string `"$_:"` is a parse error: write `"${_}:"`.

**Git, worktrees and processes**
- **Cut from `origin/<branch>` after `git fetch`, never a local `main`**: four sessions reported pages broken "on main" that
  origin/main had fixed days before (stemClump, Verge, Voth, Roketstad, Dhelv). Check `git rev-list --count HEAD..origin/main`
  at the start, and a "broken on main" page on origin/main's tip before reporting it (5x).
- **Commit from your own worktree, based on the remote's main, and rebuild there**; carry edits as a patch
  (`git diff` then `git apply -3`), never as copied files; stage only your paths, never `git add -A`; read
  `git show --stat` before pushing (1b, 5d, 5i).
- **Another session's uncommitted or unpushed work**: never stash or overwrite it; cherry-pick your commits onto the
  remote tip in a temporary worktree; if its fragment is mid-edit, build a throwaway copy with that file from HEAD (1b, 5i, 5r).
- **Merging**: main first, then each branch; generated files (`dist/`, manifests, baseline, `INDEX.md`, `PORT.md`) are
  regenerated, never hand-merged; source conflicts are read; `git add --renormalize` built pages that landed as blobs (1b, 5p, 5t).
  After every merge grep for leftover markers and duplicate keys in Python tables, and run the fast lints (5v). Model data is
  never merged: restore main's folder whole (`--ours` on a folder keeps files the branch added) and run the edit script again
  on it; before a model edit runs, list the built stations whose model window it touches. "Ours then theirs" on an appended
  doc keeps the shared trailing lines once: recount fences. Check each failure against a clean worktree of origin/main (5y).
  Preview conflicts in 0.2 s with `git merge-tree --write-tree --name-only origin/main HEAD` without touching the worktree;
  remember `tools/build.py --all` walks only direct children of `settlements/`, `kits/`, `biomes/`, `openworld/` and skips
  `--preview`, `core/*` demos/charactermodels, `scale-model/model` and `godot/tools/export_spike.py` (5z).
  On `5.1` (`0 m = 1.6 atm`), calibrate `st.jpg` (`5.3–6.35 km` rose-granite, not white snow) and `t.jpg` (`1.5 km` chartreuse,
  `5.6–7.3 km` snow) separately from untouched neighbours and blend by `sstep(20, 240, |En - E_orig|) * perim_feather`; flood
  alpine lakes by carving U-valleys first (`En < wlev_m`, `En[lmask] = natural_bed`, never capsule polylines), carve dense `1 px`
  river chains below divides before `priority_fill`, and unpack `PA.relight` as `(dict, EoF, EnF)` (5z).
- **Never `--write-baseline` a ratchet on a shared branch**: it locks in every other session's findings; add only your own key.
  Never regenerate a shared index whole while other sessions edit it; never commit a diagnostic patch to a shared file (5v).
- **WIP is a claim, not a result**: commit it only behind the fast lints (`dep_graph`, `check_source`, `check_vendor`,
  `check_trades`, `check_assembly`, seconds each), label it, and re-verify it before calling it done (5v). Push it before a
  long verify: a session stopped by its limit loses what it held back (5y, Opal Valley's last two commits).
- **Process tools kill the run you wait on**: `pkill -f` matched its own shell (exit 144); kill by PID or anchored
  pattern, never by session id; stop orphaned headless Chromium by path (`ms-playwright`, `chrome-headless-shell`),
  never by name; one long run per command, absolute paths (1b twice, 5t). `TaskStop` stops the wrapper, not its python,
  node or git children (they verified stale bytes, held `index.lock`): find them by parent PID, `taskkill /T` (four sessions,
  5x). One build per folder at a time; OSError 22 or MemoryError on a loaded machine passes on a retry (seven sessions, 5x).
- **Keep throwaway output out of tracked directories**; keep a fan-out's partial files out of the build's glob (`wip/`),
  and check that `git mv -k` actually moved them (1b, 5o).
- **Publishing the gallery from several sessions**: read the live index right before publishing, replace only your
  card, log the version in `gallery/README.md`; join a part that has room; copy pages byte for byte (1b, 5r, 5t). A version
  holds 256 MiB: null a part's departing paths in the first call, then upload under 60 MB a call; pull every page the gallery
  copies (some sit at a build's root, not `dist/`) and count the parts after the pull (5y).
- **Never write an API key into a file**; a key pasted into chat should be rotated (5n).

