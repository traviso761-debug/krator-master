# Lessons from a sister project (Oct 2026)

A review of a separate procedural-worlds project (about thirty scenes on one shared runtime: real cities from map
data, fan-work fantasy and sci-fi places, a habitat, an endless interior, a vertical pit) turned up techniques worth
keeping in any world this skill builds. They are grouped by how they carry to a game engine, because the worlds are
meant to be ported (to Godot in Krator's case):

- **[data]**: an algorithm or record that exports as it is. The most valuable kind: do these as data first, drawing
  second.
- **[shader]**: a shader trick that rewrites directly in the engine's shading language.
- **[native]**: the engine has it built in. Do it in three.js only for the preview.
- **[web]**: browser or three.js only.

Where Krator already has an implementation, it is named: `core/walk` (`KWALK`), `core/sched` (`KSCHED`),
`core/terrain/38-core-relief.js` (`KRELIEF`), `core/minimap` (`KMAP`). The full backlog, with file references, is
`TODO.md` at the repo root.

## Robustness [web]: every page needs these

- **Handle `webglcontextlost`.** `preventDefault()` on it, or the browser never restores the context; show a panel,
  offer Reload after a few seconds, and on `webglcontextrestored` set `shadowMap.needsUpdate` and re-run anything that
  drew into a render target once. Without it a GPU reset leaves a black canvas forever.
- **Isolate each subsystem in the frame loop.** Schedule `requestAnimationFrame` first, then give each update (life,
  sky, HUD) its own try, reported once. One throw in an unguarded update stops the world drawing for good.
- **Input guards.** Clear held keys and pointers on `blur` and on `visibilitychange`; end a pointer whose `pointermove`
  arrives with `buttons===0` (a lost `pointerup` otherwise turns every later drag into a pinch); listen for
  `lostpointercapture`; ignore keys while an input, textarea, select or contentEditable has focus (but not a range
  slider or checkbox); let Ctrl, Alt and Meta combinations through to the browser.
- **Compile before you hide the loader.** `renderer.compile(scene, camera)` and one render behind the loading text,
  after any LOD pass, so the first seconds of flight do not hitch. It skips invisible objects, so pre-create toggled
  materials (clay, wireframe) too.
- **Redraw the shadow map only when something moved**: `shadowMap.autoUpdate=false`, and set `needsUpdate` when the
  orbit target moves more than a couple of metres, the sun turns, or every 30 frames. Exclude animated casters or
  force an update for them.
- **Adaptive resolution that gives up detail before pixels**: measure fps over 1 s windows (ignore long frames and
  hidden tabs); after 2 bad seconds shed detail (raise the LOD's pixel error) first and drop the pixel ratio only when
  nothing is left to shed; a ratio that fails within 12 s of being raised becomes the new ceiling; raise only after 8
  good seconds. Turn it off under the headless harness.

## Rendering

- **[shader] Cloud shade and wet surfaces from one shared chunk.** Sample a scrolling cloud texture at world xz and
  multiply only the DIRECT light (replace `* getShadowMask();` with `* getShadowMask() * cloudShade;`). Wetness darkens
  and cools upward faces. One texture fetch per fragment, and the whole map feels alive.
- **[shader] Windows as an emissive texture for massed facades**: one small canvas with a day map and a black-plus-glow
  emissive map, under 40% of windows lit at random brightness (so the mipmapped far wall stays a scatter, not an
  orange slab), UVs in metres per bay and floor. At dusk only `material.emissive` moves. Keep per-pane instances for
  hero buildings near the camera.
- **[shader] Lamp schedules on the GPU.** Each instance carries (onHour, offHour, seed) as an attribute; the vertex
  shader works out lit or unlit with a short fade and a hashed start-up flicker. The CPU sets one hour uniform and never
  re-uploads instance colours.
- **[native] A dithered fade before an LOD drop**: per-instance distance through a smoothstep, a screen-door discard on
  a `gl_FragCoord` hash, and `transformed*=0.` past the far end. Discard defeats early-Z, so keep it to small sets.
- **[shader] A cut solid that looks solid**: double-sided material, and `if(!gl_FrontFacing)` paint a flat hatched
  fill. Back faces only show where a clip plane has opened a closed mesh.
- **[web] Park a clip plane rather than removing it.** Changing the number of clipping planes recompiles every material;
  keep the plane installed and move it to `constant=1e7` to switch it off. The same goes for lights: never add or
  remove one at run time; keep it at intensity 0.
- **[shader] Distant ranges at their true angular size**: a band that travels with the camera, its skyline at the
  angle the real peaks would stand at, drawn just after the sky with `depthTest:false`, so a 50 km range costs one mesh
  and no extra far plane.
- **[shader] A fire glow behind the horizon** (a volcano, a burning city): one plane on the bearing, additive
  (`One, One`), no depth test, drawn after the sky; an elliptical Gaussian, `exp(-r²·9)` stretched in y, in deep
  orange, its strength breathing with two slow incommensurate sines. Redden the underside of any cloud toward it.
- **[data] Grime from world-space noise, not in the texture.** Textures are one clean repeat at real size; stains,
  damp creeping up walls and puddles go into vertex colours from fbm over world position, so no stain repeats. Tint
  stains brown, not grey.
- **[data] Light baked into vertex colours for many-lamp interiors.** Cut surfaces into a ~0.6 m grid; each vertex
  sums the lamps within reach it can see (a 2D walk along the floor grid passes doorways and stops at walls). No real
  lights, no per-frame cost. Store each vertex's share of light from a flickering lamp and that lamp's phase, and the
  shader dims the wall in step with it. A game engine's lightmapper cannot bake rooms generated at run time; export
  the colours with the mesh.
- **[web] One polygon-offset ladder**, documented once (ground layers 0.5/1/2, water -3/-6, road lines -7/-14,
  crossings -8/-16), instead of ad hoc factors per build.

## Underground and interiors

- **[data] The builder registers where you can walk as it builds** (`KWALK`). A room or passage function writes its
  floor (a level rect, or a strip whose floor rises along it) and its blockers in the same call that makes the geometry.
  The walker, the minimap, click-to-go and the engine's collision and navigation all read that one list, so they
  cannot disagree with the geometry.
- **[data] Build walls round their openings**, not cut afterwards: each wall is the pieces left of, below, above and
  right of each opening. No CSG, no hidden faces. Every hall a closed box, so from inside the sky is simply not there.
- **[native] Draw the underground only when you are under ground.** Gather everything below the terrain into one group,
  drawn only when the camera is below the ground or near an entrance, and hide the terrain while inside. Drawing both
  at once crashed a laptop browser.
- **[data] Fade to dark as you go under**: ease one 0-to-1 value; scale the sun, sky and ambient down from what the
  day/night code just set (from saved base values, never by scaling each frame, which drives them to zero), close the fog
  in to black, and bring up a lantern on the camera that existed from the start at intensity 0.
- **[native] A few moving lights for a whole city**: three point lights moved a few times a second to the nearest of a
  list of light spots; the visible lamp heads are one unlit instanced set.
- **[shader] Shafts of daylight without lights**: an additive open cone from the window to the floor, an additive pool
  where it lands, and a bright card behind the opening.
- **[native] Back faces only for enclosed spaces**: from inside you see the far wall, from outside the near wall
  vanishes. A free cutaway (`cull_front` in Godot).
- **[shader] Fluid that fills a volume to a level**: a copy of the cavity mesh whose vertex shader clamps
  `y = min(y, level)`. Animate the level and the space floods.
- **[shader] A strata shader for cut faces**: depth below the local ground warped by fbm into bands (soil, laminated
  rock with cracks, folded beds with creases, a wet sheen on each fold crest, lens bodies the beds bow round). Every
  input is world position, so any cliff or cut face gets geology.
- **[data] A shaft as two functions**, radius at depth and wall at depth, with the layers in data; everything else places
  itself from them. Side tunnels from a short spec (length, bends, wander, state); a black cap at the far end makes the
  light die away rather than the tunnel visibly stop.
- **[data] Room variety as numbers**: chances of merged rooms (columns where the wall would be), walls that stop short,
  single doors against full-width openings, lower ceilings in narrow halls, and a lighting mode per room. Several
  "levels" are then one generator with several presets.

## Landscape

- **[data] One land-cover map drives both the ground shader and placement.** Paint one class per cell (forest, meadow,
  scrub, wetland, rock, crust, burn, water) from elevation and slope, then mapped polygons, then noise-edged fills; the
  terrain shader blends a procedural surface per class (fading each layer by `fwidth` before it is finer than a pixel),
  and the same grid sets what grows where.
- **[data] Fields and hedgerows from a warped lattice** (`KRELIEF.fields`): two families of boundaries rotated a little
  and bent by noise at irregular spacing; drop about a quarter of the hedges so neighbouring fields merge.
- **[data] Mountain shapes from profiles** (`KRELIEF.range`, `join`, `volcano`): a range as `f^0.26` across its width
  (steep sides, broad top) with an eased toe and a serrated crest; where ranges meet, the tallest counts in full and
  the rest add a quarter; a volcano as an exponential concave cone with gullies and a sunken crater.
- **[data] Rivers whose surface never climbs downstream** (`KRELIEF.river`): each vertex takes the lowest bed under the
  channel plus a depth, clamped to the vertex before; store the drop per metre per vertex and let the water shader
  foam where it is steep.
- **[shader] Geysers entirely on the GPU**: each drop a point with a seed; its height a parabola solved in the vertex
  shader from the clock; one strength uniform sets how many are airborne and how high, so the same points serve the
  splashing, the column and the dying away. **[data]** The eruption is a pure function of time (`KSCHED.eruption`).
- **[shader] Hot springs painted, not modelled**: a radial palette from centre (too hot for life: blue) out through the
  bacterial rings, a pale crust apron, lobed mats and runoff rays, a scalloped lip, and a faint glossy skin that
  reflects the sky.

## Motion and life [data]

- **Make motion a function of time, not integrated state** (`KSCHED`). A timetable of eased segments (14 s up, 6 s
  docked, 13 s down, offset per craft), formations as offsets in the leader's frame, a queued approach that closes as
  `from·(1-u)^1.6` and aligns at the end. Resolve conflicts when you lay out the slots, offline, instead of avoiding at
  run time. Runtime random picks and avoidance nudges cannot be replayed by a port; a pure function of the clock can,
  and once pose is a function of t the GPU can pose every instance from per-instance phase data with no uploads.

## Tools

- **[data] A minimap drawn from data** (`KMAP`), not from the render: paint the base layer once (relief, roads,
  footprints coloured by tag, names), redraw only the viewer's dot and view wedge a few times a second while it is open,
  hover to name, click to go. It costs the GPU nothing and is always exactly what was built, and its records export.
- **Semantic goldens beside output hashes.** A hash of the HTML proves the source did not change; it cannot prove a
  refactor left the world alone. Hash the placed layout (one row per placed thing, rounded) and compare it with a saved
  golden. Refuse an empty fingerprint: two of the other project's goldens were the hash of `[]` and tested nothing.
- **Fail the harness on shader errors**: a shader that fails to compile only logs `THREE.WebGLProgram: shader error` to
  the console and the mesh silently does not draw. Listen to the console, not only `pageerror`.
- **Wait for a ready signal, then N frames**, never a fixed sleep: a fixed wait measures a half-built world on a loaded
  machine.
- **An input probe**: record the view's own drift, then send a drag and a held key and report which way it turned and
  how far it moved, so one control convention holds on every page.

## From World of ClaudeCraft (Oct 2026)

A review of a large open-source three.js MMO (github.com/levy-street/world-of-claudecraft, MIT for code; its art is
**not** MIT: most of it is licensed for forks of that project only, so take ideas and code, never its images, skies or
audio; fetch the CC0 sets it credits from ambientCG or Poly Haven directly).

- **[shader] One analytic wave field for open water** (now `core/atmos`, `#include <atmos_waves>`): chop, mid waves and
  swell in three families, a slow group envelope that gathers them into sets, a slow domain warp that bends every crest
  so the sea does not interfere on a lattice, per-family fades by camera distance, a clock wrapped at whole cycles. Only
  the swell displaces a coarse mesh; the rest only shades. Without detail normal maps on top, raise the shading tilt.
- **[native] The sky as the environment map** (`ATMOS.skylight`): capture the world's own sky scene, prefilter, set
  `scene.environment`; by default feed only the specular term, so a hand-tuned hemisphere fill stays the diffuse light.
- **[web] Worth taking next, not yet taken:** sprite impostors baked from 12 yaw views for far trees, a per-instance
  jittered LOD swap so the switch line never sweeps the forest, shadow texel snapping, a roadside placement planner
  (lamps, benches, avenue trees by running distance along the road), shore foam keyed on distance to the waterline, a
  small frame-rate governor (off for screenshots), and night lights packed into the terrain shader.
- **[tools] Hooks that enforce the written rules**: a PreToolUse hook that refuses edits to generated pages, a Stop hook
  that flags `Math.random`/`Date.now` added to data fragments. And the lint must prove it scanned something: Krator's
  port lint passed on Windows while scanning nothing (`\` vs `/` in fragment paths).

## From spiderbench (Oct 2026)

A read of github.com/xikhar/spiderbench, a Claude-written browser web-swinging game over a procedural Manhattan
(non-commercial fan project: take techniques, never its models, textures or ads). Its surfaces are **not** painted at
run time: they are baked offline into PBR texture arrays, and all the variety lives in one facade shader of about
3,500 lines. Do not copy that whole (every shader is a hand rewrite in the engine); take the pieces:

- **[shader] Analytic coursing instead of painted joints.** Ashlar and brick as UV math: a per-course random slide, a
  per-block tone from a hash of (course, block), joints and sills as box-filtered step functions. No repeat to spot and
  no mip smear of the joints at distance, which is what a 256 px canvas loses first. The base photo set stays under it
  as the surface; the shader only draws the joints and the block tone.
- **[shader] Variety as world-space macro noise, in three channels.** One small noise texture sampled at building
  scale varies tone, **roughness** and **grime** per wall, and each building offsets its UVs by a hash of its seed, so
  sixteen wall layers read as hundreds. Patches of peeling, re-pointing and stains are building-sized, not tile-sized.
  Krator's `breakup` hook does the tone half; a per-instance UV offset (Voth `45-kit.js`) is the CPU half.
- **[data] One grime streak sheet.** A grid of 8 by 16 vertical streak masks; each window, sill or cornice picks one
  cell by hash. One small image gives every opening its own run-off.
- **[native] A detail normal at close range.** A tiling micro-relief normal blended over the base normal, fading with
  distance (its tangent frame comes from `dFdx`/`dFdy`, so no UV tangents are needed). Godot has it built in
  (`detail_normal` on `StandardMaterial3D`): a material field, not a shader.
- **[data] One hash, bit-exact on both sides.** Window occupancy is hashed identically in JavaScript and GLSL so the
  CPU light list agrees with what the shader draws. Any hash shared between placement and shading is written once,
  with engine twins and a comparison test.
- **[web] Three small habits:** colour maps sRGB and every data map explicitly no colour space; an image loader that
  retries with backoff (Chromium drops decodes under load); upload a big tile's vertex buffers a frame before it
  first shows (15 to 20 MB of attributes cost 100 to 150 ms when uploaded on first draw).

## From the Zeijani kit and Dhelv (Oct 2026)

A city carved into rock (its own lessons are in `vertical-settings.md` section 7), furnished by the interiors kit, and
the first world with a Godot case that walks and replays its people.

- **[data] Measure a host's top on what is drawn.** Furniture set "on" a table, barrel or jar at the host's declared
  height floated wherever that height was its tallest part (a map table's 0.95 m over a 0.82 m top). Cast rays down on
  a 5 by 5 grid over the drawn piece and take the commonest height; when under a third meet a flat top (a sack, an open
  vat), the piece hosts nothing.
- **[data] A piece that stretches keeps its declared footprint for the checks.** Widen only what is drawn (a span the
  builder reads, centred where the placer put it); a wider footprint fails the overlap and reach checks the placement
  passed.
- **[web] Merge painted panels per material.** Each canvas-mapped decal as its own mesh is a draw call; a cord of
  bunting was twenty. Bake their transforms into one geometry per shared material when the batch flushes (Roketstad's
  interiors went from 3320 meshes to 68).
- **[native] A pose that is a function of time ports to the millimetre.** Export each actor's baked task (its legs'
  routes, speeds and durations, the spot it idles at, its wander) and a trace of poses at a few times, both from the
  same snapshot; the engine twin of the pose function reproduces the trace (Dhelv: 3906 rows, none differ). Port 32-bit
  hashes through 16-bit halves (GDScript ints are 64-bit). The decision stepper need not port for this: the engine
  replays the baked tasks.
- **[native] The walk registry bakes into a navmesh.** Give Recast the floors in both windings (the walkable side is up
  whatever the order) and only the four sides of each blocker (a top would be walkable), and pick floors in the bake's
  box by each polygon's bounds, not its first point. Test the path against the page's own walk graph (length within
  0.8 to 1.15, through the named door and along a named way) with a negative: the door's floors left out must not reach.
  Godot answers map queries only after the map's second sync (`map_get_iteration_id() >= 2`), and a SceneTree test
  script ends from `_process`, not `_physics_process`.
- **[tools] Merge the base branch before rebuilding a shared change everywhere.** Rebuilt pages from a branch that is
  behind main carry stale versions of every other build. Merge first, then rebuild, then prove the change: build the
  base branch's pages in a temporary worktree and compare fingerprints with those, not with a saved golden that main
  itself no longer matches.
- **[tools] A blank shader error in headless Chromium is not evidence.** A failed link with an empty log under
  SwiftShader (a page of 17 000 draws) came and went between runs of an unchanged page; load the page on a real GPU and
  read the console before chasing it.
- **[tools] Vendoring that matches text must ignore line endings.** A Windows checkout holds files as CRLF; a wrap that
  looks for a line ending in LF only fails, and a writer that opens the copy before the wrap succeeds empties it. Read
  both sides as LF; wrap first, then open the copy.
