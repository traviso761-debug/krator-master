# Three.js pitfalls (learned the hard way; written for r128 from cdnjs, most still apply later)

## Materials & instancing
- **One material object per InstancedMesh.** r128 compiles one shader per material. If mesh A (with `setColorAt`) and mesh B (without) share a material, B renders with A's shader and crashes on a null `instanceColor` attribute: `Cannot read properties of null (reading 'isInterleavedBufferAttribute')`. Always `mat.clone()` per instanced mesh.
- `instanceColor` is created lazily by the first `setColorAt`. Guard `if(im.instanceColor) im.instanceColor.needsUpdate=true`, and **don't add an InstancedMesh with `count===0`** to the scene.
- Which building families end up with zero instances depends on canvas rasterisation (anti-aliasing of painted roads differs by browser) — so a mesh can be empty on the user's machine and not yours. Guard, don't assume.
- `Material.clone()` copies `userData` (good for tagging textures) but not `onBeforeCompile` — apply shader hooks after cloning.
- `Group.add()` returns the group, not the child: `g.add(mesh(...)).rotation.x=…` rotates the group. Create, set, then add.

## Geometry
- Hand-built `BufferGeometry` needs **UVs** or `map` samples one texel (looks untextured). Build per-face planar UVs.
- Hand-built faces need **consistent winding** (counter-clockwise seen from outside) or the mesh renders inside-out with `FrontSide` culling. Check one face's cross product.
- `CylinderGeometry(rt, rb, h, 4)` + `rotateY(π/4)` is an axis-aligned square frustum with half-width `r·cos45°`. Use radius `0.7071` for a unit footprint.
- Coplanar faces z-fight (cornice top flush with roof; detail box flush with wall). Offset ≥0.05 units, or embed the detail box so it protrudes.
- Sloped faces: anything placed "on" a tapered face must be computed at that height: `half(y)=W/2·(1−(1−taper)·(y−y0)/h)`. Eyeballed windows end up buried or floating.
- Stairs/ramps on hills: the group origin is at one terrain height; the far end is at another. Sample `terrainH` at the foot and build from there.

- `Group.add()` returns the group, not the child — `g.add(mesh(...)).rotation.x=…` rotates the whole group (this laid a tower on its side once). Create, set, then add.
- `ConeGeometry` puts the apex at **+h/2**, base at −h/2. For a light cone with the apex at the lamp, `translate(0,-h/2,0)` and orient the local −y axis.
- Every distinct material = a compiled shader. 40 one-off materials (one per reed) made software renderers time out on first frame; share materials.

## Rendering & performance
- Budget: ~500k tris and ~1200 draw calls is comfortable on desktop; phones want a third. Spheres are the expensive primitive (7×5 segments = 70 tris each × thousands). Cones with 4–6 segments are cheap.
- InstancedMesh = one draw call regardless of count; hundreds of individual meshes (an arena, a statue crowd) add up fast — instance them if mobile matters.
- Fog: set `fog:false` on sky/sprite materials or they wash out.
- Sprites for sun/moon: reposition each frame relative to the camera (`cam + dir·R`) so they never parallax.

- Point/spot lights are per-fragment in Lambert: ~17 dynamic lights + 4096² shadows is fine on a desktop GPU but makes headless software rendering take ~30 s per frame. In the harness, disable shadows and drop pixel ratio for screenshots.
- Z-fighting recurs every time a new band, slab or cornice is flush with a face: offset by ~0.05 every time, not just the first time.

## Camera
- Don't use `lookAt` for a moving vehicle: it rolls when the path goes vertical. Build yaw from horizontal tangent, cap pitch, derive bank from turn rate, set Euler with order `'YXZ'`.
- Presets: target and height must be terrain-relative (`terrainH(x,z)+k`); a landmark on a hill is 30+ units above "y=8". Clamp the camera above terrain every frame.
- A preset camera inside geometry looks like a wall of one colour. Check screenshots.

## Loading & sharing
- `crossorigin="anonymous"` on the CDN script is what turns "Script error." into real messages — but it **breaks `file://`**. Emit the tag with `document.write` and add the attribute only when `location.protocol!=='file:'`.
- Add an on-screen error panel (`window.onerror`, `unhandledrejection`, try/catch around `render` reporting once) and wrap independent sections in `try/catch` so one failure doesn't blank the world. Expose counters on `window` for the harness.
- Textures must be procedural canvases (self-contained file); `CanvasTexture` + `RepeatWrapping` + anisotropy 8.

## Copyright
- Don't reproduce named characters/logos/branded designs from references; original forms in the described style are fine.

## Added from Voth and Mav's Refuge
- `Quaternion.setFromUnitVectors(up, dir)` has arbitrary roll: fine for round rods, wrong for slabs and walls. Build a basis (X = up×dir, Z = X×dir) and `setFromRotationMatrix`.
- SwiftShader forgives undefined GLSL; real drivers return NaN (black/missing objects): clamp every input to `pow`, `sqrt`, `acos`, `asin`, `normalize`, and every divisor.
- A zero `dt` on the first frame turns any `x/dt` rate (yaw rate, speed) into NaN and the object vanishes; guard it.
- Stock primitives are indexed: when hand-merging, walk `geometry.index`.
- A geometry queue drained once (instancing/merge step) silently ignores later pushes — flag the drain and report late pushes on the error panel.
- Heavy scenes under software GL: raise Playwright's default timeout, wait on a ready flag, run batches in the background.
- A 2-D baked light map cannot light stacked storeys; use a slab-atlas light volume (see `vertical-settings.md`).

## Added from the Hexahedron foliage pass
- **Check a new primitive's winding with the cross product, on paper.** A fan in the xz plane walked by increasing angle has `u x v = -y`: with the order `[0,1,2]` its front face points at the floor while the normal attribute you declared points at the sky. Eighteen thousand moss mats rendered nothing at all, on floors and ceilings alike, and every symptom read as "not enough moss".
- **When geometry is missing rather than wrong, colour-tag it.** Swap the suspect kit item's material for a flat magenta `MeshBasicMaterial`, render one frame, look. It answers the only question that matters — is this on screen at all — which no instance counter can, and it takes two minutes against an hour of reasoning about normals.
- **A double-sided material hides a winding bug and then lights it from behind.** Convenient, not correct: fix the winding, don't reach for `DoubleSide`.
- `Material.clone()` carries neither `onBeforeCompile` nor `customProgramCacheKey`. Re-attach BOTH in any bake step that clones per InstancedMesh. Three's default cache key is `onBeforeCompile.toString()`, so every hook built by one factory function has the same key and they all share whichever program compiled first — re-attaching only the hook silently undoes the explicit key that was there to prevent exactly that.
- **Never index a shared geometry array arithmetically** (`SHELLS[BASE + 2*k]`) to work out which surface is which. Someone adds a conditional third push inside the loop and every consumer is silently off by one from that band on. Capture into named lists as the geometry is made, and publish the counts for a probe to assert.
- An alpha-mapped card whose texture fills the whole UV square reads as a SQUARE. Paint one centred rosette with transparent corners; the ragged outline is the entire reason to use a card instead of a solid.
- Fill the RGB of low-alpha texels with the mid colour before upload, or mipmapping bleeds a dark fringe round every leaf at distance.

## Added from Yuni
- **`LineBasicMaterial.linewidth` is ignored by every desktop WebGL driver.** A debug overlay drawn as `LineSegments` is one pixel wide and cannot be read against a dense city from any sane viewing height, however bright its colour. Draw each corridor as a RIBBON — a flat quad laid on the ground a couple of metres wide, vertex-coloured, `depthTest:false`, `renderOrder` high, so it reads as a map painted over the town — and overrun each end by the half-width so the corners of a dogleg close up. One mesh for the whole tool, rebuilt on a timer while it is open, zero draw calls while it is off.
- **A registry consumed by a later fragment fixes the load order of everything that registers into it.** A path-visualiser that reads `PATHVIZ` at fragment 87 will never show a population that registers at 90: no error, the layer just is not in the dropdown. This is the same silent-failure family as a drained geometry queue — anything that publishes into a shared list must run before the list is read, and the numbering of the fragments is the only thing enforcing it.
- **In a one-way pipeline, the EARLIER pass owns the keep-out.** Flora is emitted eight fragments before buildings are placed, so a tree dropped in the middle of a park can never be removed later — it can only refuse the building that wanted to stand there. Every reservation has to be authored in the pass that runs FIRST: leave the middle of a park unplanted, and refuse to plant inside a scheduled plot. "Reserve before you build" is not only about the mask; it is about which pass gets to change its mind.

## Added from the Highlands kit and Roketstad
- **Levelled plots make a new coplanar surface.** Plots were flattened to `y+.06` under the building origin, and every thin ground layer (a parade ground's dirt at 5 cm, a parterre and paving bed of the same) z-fought with the new terrain. Every ground layer on a levelled plot must be thicker than the levelling offset plus a margin (14-22 cm fixed it). Search for every "flatten to Y" routine and treat Y as a surface.
- **Re-skin by material, not by editing builders.** A `kput` filter that swaps any item whose MATERIAL is a roof material (slate, shingle) for a twin kdef on the same geometry re-roofs a whole building without touching its builder. It does salvage roofs, tile roofs and mockups alike, keyed on the current def: `D.roofTile`, `D.tags.salvage`. Create twins lazily (`name+'_T'+key`), one per material, so the instancing stays one mesh per material. Use a world-unit UV hook for the twin, so a 30 m roof and a 1 m pinnacle carry the same tile size. Check gable ends and cones in a close shot, because a normal-based world-UV projection can smear on non-box geometry.
- **Instance colour multiplies a patterned texture.** A glazed-tile material given the old slate instance colour renders as muddy tile. Pass `null` colour for self-coloured textures.
- **Orientation helpers, written down once.** With `ry = atan2(dx,dz)` turning local +z toward a point, local +x goes toward it with `ry - PI/2` and local -x with `ry + PI/2`. Give the placer a `faceAt`+`faceOff` option rather than rotating builders. "Engines toward the spaceport" was then one argument, not a rewrite.

## Added from the Krator repo restructure (Sep 2026)
- **An async CDN loader races the page's own script.** Injecting three.js with `createElement('script')` and calling `BUILD()` from its `onload` works until three.js arrives (from cache, instantly) before the parser has reached a 1-2 MB BUILD script: `BUILD is not defined`, and the loading screen never clears. Only the biggest pages hit it, which made it look like "those worlds are broken". In `onload`, wait for `DOMContentLoaded` when `document.readyState==='loading'`. To reproduce, serve the page in slow chunks so the library always wins.
- **A headless-only fast path hides what real browsers run.** `FAST = navigator.webdriver` (low-res canvases, no shadows) made every headless test pass while viewers ran the full path. When a page misbehaves for users, test with `navigator.webdriver` overridden to false.
- **Prove a refactor by scene fingerprint, not by eye.** Hash each object's vertex/instance counts and a sample of its transforms. Sample twice a second apart and drop objects that changed (the life layer moves). Sort before hashing when a change may reorder instanced meshes. Identical fingerprints proved a module move, a fragment split and a dead-code prune changed nothing.
- **Publishing a page as a claude.ai artifact:** a single publish carries at most 64 MB (later publishes to the same URL keep files they omit, so publish in batches); a U+FFFD character anywhere is rejected (mojibake from an encoding round trip); a page that loads local `<script src>` files must be bundled into one file first.

## Added from Dalab
- **A vendored UI fragment that drifted is a bug you cannot see in your own code.** A flat cream bar the width of a label under one landmark in two overview shots, with nothing on the ground in close-ups, was Iziz's label atlas addressing cells by a fractional column count (4096/409); upstream had fixed it (whole cells) and `--vendor-check` had been saying DRIFT. When a shot shows a label-shaped artefact, check the label fragment's drift before chasing geometry.
- **Instance tint on a dark kit item is black.** A pool painted as `vDarkB` tinted teal read as a black slab at the bath-house gate; tint a white item (`vPanelB`) for a colour that must read.
- **`verify.py --views` splits on commas.** A preset named 'Town types — row, stacked house, well, tower' can never be shot by name; keep commas out of preset names or shoot by `--cam`.
- **The headless renderer's triangle count differs from the probe's.** `renderer.info.render.triangles` read from a probe page was 0.1–1 M above what `verify.py --assert` reported for the same build (different camera, different frustum). Budget against the assertion, not the probe.

## Added from the SW and NW lowland kits
- **r128 `Texture` has no `userData`.** Hang your own property on it (`t.biomeMean`), or the shader uniform reads `undefined` and the bark goes black.
- **`DoubleSide` and a ground-mesh height for thin ribbons.** A road on a coarse ground mesh needs the mesh's own interpolated height plus a few cm, and DoubleSide for the case where it is seen from below on a bank. (This is the one place DoubleSide is the right answer: the ribbon is not a closed solid.)
- **Pin the browser.** pip's Playwright can be newer than the sandbox's installed Chromium. Give `verify.py` an executable-path override (`KRATOR_CHROME=<path>`) rather than downloading one.
- **Long software-GL surveys.** A ten-view survey at 10M triangles runs 40-90 minutes. Give the wrapper a timeout variable (`TMO`). Output piped through `grep` is buffered until the end, so watch the shots directory for progress. Shoot only the views a change touched and review them on one contact sheet (PIL, 4 across).
- **Scripted edits fail closed.** A Python edit that asserts its pattern occurs exactly once writes nothing for that file when it fails. Rerun with the corrected pattern; do not assume the other edits in the same file landed.

## Added from the Northern Highlands biome (Oct 2026)
- **A big map makes every tree a hero.** On 43 km² with 22 LOD spine points and a 1 km mid radius, 62k trees were placed and 12k built in full; the tab crashed. Fewer spine points, tight hero/mid radii (~280/560 m), acceptance that falls off with distance from the spine, and far impostors drawn LARGER where the stands thin (so the canopy still closes). Count heroes before building them.
- **Plain JS arrays are the memory ceiling, not the GPU.** Merged-geometry buffers and instance matrices kept as arrays of doubles (8 bytes a float, plus a key string a triangle) crashed Chrome at ~16M triangles. Growable `Float32Array` stores with the same `push()` API halved it without touching one builder.
- **Measure triangles per ITEM before cutting trees.** Group the baked meshes by name: a moss cushion at 154 tris, a boulder at 320, a capped twig rod at 24, a lantern pod at 160 were most of the budget (4.3M of cushions alone). Small things are many.
- **A flaring lathe is black from below.** A funnel's outer normal points at the ground, so from under a canopy it lights only from the hemisphere's ground colour. Give leaf-like surfaces the foliage material (normal bent skyward, back face lit through) in their own bucket.
- **A channel narrower than the ground mesh gets bridged.** A 4–13 m stream on a 9 m ground grid was cut into floating slabs by ground triangles spanning the banks. Hold the terrain under the water surface across the whole ribbon, and make the ribbon wider than the channel.
- **Plunge pools must not flood the banks**: build the banks from the bed WITHOUT the pools; the pool only deepens the channel.
- **A mountain stream's mean gradient is already 'foam'.** Foam keyed to slope from 0 turned a 1:6 stream white end to end. Start the foam above the mean gradient.
- **A ShaderMaterial is unlit.** Custom water glowed at night until a light uniform followed the scene's light mode. Give every custom shader a hook into day/dawn/night.
- **Horizontal mist sheets on an open crest read as snow from above.** Keep sheets in hollows; use soft sprites elsewhere. And aspect-driven snow must be patchy (noise-dominated), or every steep north face goes white.
- **r128 names the fog varying `fogDepth`; later versions `vFogDepth`.** A `ShaderChunk.fog_fragment.replace` keyed on the wrong name does nothing, silently. Match either name, and check the patch took.
- **Tint textured solids by their texture's mean.** Boulders on a grey rock texture went black, then (over-corrected) white; `tint(colour, textureMean)` lands them where the designer's colour says.
- **Build the ground paint after the trees** and splat each crown's shadow (offset down-sun) into it: the canopy's shade is most of what makes an old-growth floor read as under something.
- **Delegating the sky to a subagent works** when its brief names the exact globals the camera loop reads (`sky`, `giant`, `giantRing`, `giantDir`, `GIANT_DIST`) and a hook list (`LIGHT_HOOKS`) for everything else that follows the light; it found two latent bugs (the fog name, a ring shader comparing metres to radii) while it was there.
- **When a prior attempt "got this far", diff it against its nearest sibling first.** An external agent's biome was ~90% a copy of another kit with its sky byte-identical; a line count of changed lines per fragment showed it in a minute.

## Added from Iziz rounds 4-5 (Oct 2026)
- **r128 raycasts an InstancedMesh against `geometry.boundingSphere` once per instance, in that instance's frame.**
  If culling sets the sphere to cover the whole set, every raycast pre-check goes wrong and the inspector misses.
  Keep the base sphere on the geometry's userData and swap it back for the duration of `raycast`.
- **Sector-splitting instanced sets for culling costs draw calls when everything is in view** (the Iziz overview
  went from 684 to 825). It pays at street level. Check the budget at the widest view after adding it.
- **A destroyed shell that reads as see-through** is usually a cut that keeps or drops whole triangles on a lathe
  of long, thin triangles: each dropped one leaves a vertical slit. Split triangles to a maximum edge (2-2.5 m)
  before cutting, and the holes come out as blobs.
- **Growing a city without moving it:** keep the old boundary as its own function (`coreR`) and key everything
  already laid out on it (clusters, parks, the street lattice, deliberate towers). Only the new ring gets new
  passes. The coordinates the user has been reviewing stay put.
- **A builder change that draws the PRNG differently shifts everything placed after it.** When a one-off variant
  (a broken fall) must not move the rest of the city, measure the stream the standard build leaves in a
  throwaway build and restore it after the variant.
- **`const` declared in a LATER fragment is in its temporal dead zone for an earlier one** (`ui` in the camera
  fragment, read from the city fragment): a ReferenceError at load. Read the DOM by id, or append from the later
  fragment.
- **A list an overlay reads can be silently empty because nobody defines it.** Builders guarded on
  `window.DOORS` and the overlay drew it, but nothing created it, so no door was ever recorded.
- **Headless harness on a slow software-GL page:** `page.goto` waits for `load`, which includes the whole synchronous
  build (>30 s). Use `wait_until='commit'`, then wait for the page's ready flag. Give screenshots `timeout=0`. And
  never `pkill -f` a pattern that appears in your own command line: it kills the shell running it. Put long runs
  in a script file.
- **Inside a claude.ai artifact only a bare `#token` reaches `location.hash`.** `#hour=21&weather=storm` works when the page is served
  from disk or the LAN host, not in the artifact. Give every URL control a visible UI equivalent.

## Added from the interiors furniture pass (Oct 2026)

- **A kit of primitives whose cylinders are vertical-only cannot turn a disc to face a wall.** `F.cyl(..., ry)`
  rotates about y, so a "plate" built as a thin cylinder with `ry = PI/2` stays a vertical-axis disc and pokes
  through the wall on both sides. A disc that faces +z is a short `F.rod` from (x, y, z0) to (x, y, z1) with the
  disc's radius. The anchor audit (nothing behind a wall piece's back plane) caught every one.
- **Hundreds of pieces are one builder per role plus a style sheet per culture**, not hundreds of hand-built
  pieces. `kits/catalog/krator-furniture-kit.js`: every builder takes `(F, S, {w, d, h, variant})`, draws inside
  the declared box from the sheet's palette keys and material families, and `FK.set()` registers a whole tier.
  A new culture is then a palette, two sheets and a few bespoke pieces (about 150 lines), and the same verifier
  audits all of it. Keep motif units (the thing a culture repeats on every band) a function of the unit size `s`
  and no more than ~0.04 m proud of the face, or court pieces with big bands overrun their declared depth.
- **Smooth a walker's route on the points you will store.** Smoothing on exact grid centres and auditing the
  mm-rounded route with the same sampler disagreed once in a thousand layouts: a sample a fraction of a mm inside
  a free cell landed in the blocked cell beside it after rounding.

## Added from the sister-project review (Oct 2026)

- **Changing the number of clipping planes, or of lights, recompiles every material they touch.** Install a clip plane
  once and park it at `constant=1e7` to switch it off; keep a light in the scene at intensity 0 rather than removing it.
  Swapping `material.clippingPlanes` between `[plane]` and `null` on a cutaway toggle is a hitch on every toggle.
- **`webglcontextlost` must be `preventDefault()`ed** or the context is never restored; nothing else in three.js does it
  for you.
- **`renderer.compile(scene, camera)` skips objects whose `visible` is false**, so a toggled layer still compiles on
  first show; pre-create those materials or make them visible for the compile.
- **A shader that fails to compile logs to the console and draws nothing; it raises no page error.** A harness that
  only listens for `pageerror` misses it.
- **Scaling a light's intensity each frame drifts it to zero.** Set intensities from saved base values every frame
  (`sun.intensity = base * (1-under)`), never `sun.intensity *= k`.
- **`fract(sin(dot(p, k)) * 43758.5)` noise loses precision at world-scale coordinates** (kilometres): sample a tiled
  noise texture, or hash integers, for anything in world space.

## Added from the World of ClaudeCraft port (Oct 2026)

- **`PMREMGenerator.fromCubemap` in r128 mirrors a rendered cube left to right.** Its cube shader samples with x negated,
  the convention of a cube map loaded from six images; a `CubeCamera`'s cube is not mirrored, so every reflection shows
  the sky swapped (the giant on the wrong side). Unflip the generator's own `_cubemapShader` (r130 added `flipEnvMap`),
  then test it: a chrome sphere lit only by the map must reflect a big sky feature at its true bearing.
  `core/atmos/89-atmos-b-skylight.js` does both.
- **`scene.environment` reaches `MeshStandardMaterial` only in r128.** A Lambert world sees nothing from an environment
  map; count the material types before promising "reflections everywhere".
- **A material that `#include`s a custom `ShaderChunk` resolves it when it first compiles, at the first render.** Register
  the chunk before the first frame: start the frame loop in a late fragment (`98-start.js`), never at the end of the
  camera fragment, or everything after it (shared modules included) runs after the first draw.
- **Wrap every animation clock at a period, and give every speed a whole number of cycles per period.** fp32 `sin(t*w)`
  goes steppy over a long session and a mediump stage fails within minutes; the wrap is seamless only when each speed is
  whole cycles per period (`6.283185307*fract(t*c/period)`). `core/atmos` wraps the water clock at 600 s.
- **Capture the sky into a cube target with the renderer's output encoding**, so custom sky shaders that write display
  values land in the map as the screen shows them; and restore `renderer.info.render` after an offscreen capture, or a
  draw-call budget counts it.

## Added from Mungo (Oct 2026)
- **`InstancedMesh.setColorAt` in r128 sizes `instanceColor` from `mesh.count`.** Set `count = 0` before the first
  `setColorAt` and the buffer is zero-length: every instance renders black. Allocate
  `new THREE.InstancedBufferAttribute(new Float32Array(capacity*3), 3)` first, then lower `count`.
- **A picker that reads `scene.children` misses meshes inside groups.** A kit that bakes into its own groups is invisible
  to the inspector; `scene.attach(mesh)` lifts each mesh to the scene with its world transform kept.
- **A hidden browser pane throttles `requestAnimationFrame` to about 1 Hz.** A time-lapse there crawls and screenshots go
  stale; time-lapse headless or with the pane showing.
- **On Windows, Python's `open()` without `encoding=` writes the local code page.** A build that reads UTF-8 sources and
  writes with the default encoding turns an em dash into byte 0x97; the page still loads but the text is wrong, and the
  next tool that reads it as UTF-8 fails. Every `open()` in a `build.py` names `encoding='utf-8'` (and `newline='\n'` for
  stable hashes); a console print of non-ASCII text needs `sys.stdout.reconfigure(errors='replace')`.
- **Git Bash heredocs mangle backslash escapes** (`'\n'` in a Python snippet becomes a real line break). Write the script to
  a file and run it, or edit with the editor tool.


## Added from the Throne stations and the geyser kit (Oct 2026)
- **`smoothstep(a,b,x)` with `a > b` is undefined in GLSL.** JS helpers handle reversed edges and most desktop GPUs
  return the mirror image, so it looks fine until it doesn't. Write `1.0 - smoothstep(b,a,x)`, or one helper
  `float sm(float a,float b,float x){float t=clamp((x-a)/(b-a),0.,1.);return t*t*(3.-2.*t);}`. A one-pass script
  found five reversed calls in the geyser kit's shaders.
- **A screen-space effect cannot copy an antialiased default framebuffer** (`copyFramebufferToTexture` gives black in
  WebGL). Render the scene into an offscreen target with a `DepthTexture`, draw that to the screen, then the effect
  on top reading it. r128 tone-maps and sRGB-encodes into a target whose texture says sRGB, so the screen quad and the
  effect pass the values through with `toneMapped:false`, or the frame is tone-mapped twice (washed out) or grey.
- **Fresnel sky reflection washes shallow water white under a hazy sky.** With a pale sky colour in linear light,
  `0.04 + 0.5*(1-N.V)^4` at a low camera turned turquoise pools into ice. Use Schlick-like `0.02 + 0.5*(1-N.V)^5` and
  scale the sky term down; check the pool from 15 degrees, not only from above.
- **A grid of particle puffs reads as separate ghosts.** Soft points need many puffs, low alpha (~0.25) and strong
  growth with age so they merge into a plume; a few bright puffs read as cotton balls.
- **Patch a terrain with finer meshes: holes, skirts and shared normals.** A coarse map mesh with the patches' cells
  dropped, each patch skirted 1.5 m down, and every normal taken from height differences (sampling `terrainH` past a
  patch's edge) so a patch border shows no seam in the lighting.
- **A library card's cell is not its anchor.** Some cards are centre-anchored (a plant floating in its cell) and some
  base-anchored; a tuft geometry standing on the card's bottom edge needs the latter. And an unflipped card has `v=0`
  at the image's top: a frond strip with its base at `v=0` shows the frond tip-first unless its UVs are flipped.


## Added from the isle demo's towns in the open world (Oct 2026)
- **An `InstancedMesh` is culled by its geometry's bounds at the origin**, so kits switch culling off and draw everything.
  Give each instanced mesh a geometry of its own that shares the piece's attributes and index (no copy) and carries a
  bounding sphere round its instances; never dispose that wrapper (disposing deletes the shared buffers).
- **r128's `MeshLambertMaterial` has no `flatShading`**: a merged mesh without normals draws black. Use
  `MeshStandardMaterial({flatShading:true})`, which takes its normals from the derivatives.
- **Texture arrays work in r128 on WebGL2** (`DataTexture2DArray`): declare `precision highp sampler2DArray;` in the
  fragment shader, copy each map through a canvas at one size (flip its rows when the source texture has `flipY`), and
  decode sRGB yourself (`sRGBToLinear`). Growing an array means a new texture: keep the uniform object shared and swap
  its value. Set `map` and `normalMap` to a 1x1 dummy so three.js defines the uv varyings and `perturbNormal2Arb`.
- **A world-UV hook replaces `uv_vertex`**, so the map's `repeat` and `offset` are ignored on those materials; a merge
  that bakes the map's matrix into the uvs gets them wrong. Read the hook's scale (`userData.uvK`) instead.
- **A library binding can hide in a wrapper**: `KMAT.bindMat` wraps `onBeforeCompile` and keys its entry in
  `KMAT.bound[id]`, not in `userData.hooks`. Its specular scale is part of the look: a merged material that drops it
  reads paler.
- **`three.min.js` mangles class names** (a material's constructor prints as `No`): test `.type` or `.isMesh...`, never
  `constructor.name`.

## Two from Farside (Oct 2026)

- **r128's BufferGeometry has no `applyQuaternion`** (it came later): `g.applyMatrix4(new THREE.Matrix4().makeRotationFromQuaternion(q))`.
- **A raw `texture2D` in an `onBeforeCompile` hook skips the map's sRGB decode.** Library sets are sRGB: a custom ground
  shader that mixes its own layers must `pow(c, vec3(2.2))` each read, or the ground renders a stop pale (dark wrack as sand).

## Added from the vertical-stack, Ria, Springhollows, Dome & Battered Isle builds (Nov 2026)

- **r128's PMREM `cube_uv_reflection_fragment` leaks global `#define v0 0.339`, `#define v1 0.276`, `#define r0`, `#define m0`,
  `#define r1`, `#define m1`, `#define r4..m6` without `#undef`.** Whenever `scene.environment` is set, Three.js expands
  `envmap_physical_pars_fragment` -> `cube_uv_reflection_fragment` before `void main()`. Any custom GLSL helper injected
  after it that declares `float v0 = ...;` or `float v1 = ...;` (as `KMAT_M1` `km1RoughAA` initially did) expands to
  `float 0.339 = ...;` (`'0.339' : syntax error`), breaking every PBR program on the page while passing node tests and
  scenes without PMREM. Prefix every custom GLSL local (`kmV0`, `kmV1`, `kmI0`, `kmI1`).
- **Never inject sampler-reading GLSL helpers after `#include <common>` in `onBeforeCompile`.** Three.js emits `#include <common>`
  at the very top of the fragment shader, *before* `#include <map_pars_fragment>`, `#include <roughnessmap_pars_fragment>`,
  `#include <normalmap_pars_fragment>`, and `vViewPosition` / `vNormal`. Helpers that read `map`, `roughnessMap`, `vUv` or
  `vViewPosition` fail to compile (`'map' : undeclared identifier`) unless injected after `#include <clipping_planes_pars_fragment>`,
  the last `*_pars_fragment` chunk before `void main()`.
- **`MeshLambertMaterial` has no `normal` in its fragment shader.** Lambert computes lighting in the vertex shader, so hooking
  `#include <emissivemap_fragment>` on `BIO.leafMat` (which is `MeshLambertMaterial`) and reading `normal.z` fails fragment
  compilation (`'normal' : undeclared identifier`). Emit a vertex varying (`varying float vNz;`, set in `#include <beginnormal_vertex>`
  from `normalize(normalMatrix * objectNormal).z`) and read `vNz` in the fragment hook.
- **Single-sided (`FrontSide`) procedural domes vanish when viewed from inside.** Exterior roof lathes and domes look solid
  from orbit but turn completely transparent to a walkable camera looking up from the room below (Yonni palace). Either emit
  an inward-wound inner soffit shell (which can carry its own coffered ceiling material) or set `side: THREE.DoubleSide`.
- **`BIO.init({ tags: '<biome>' })` defers `KTAGS` creation to `BIO.bake()`.** If a host fragment (`84`/`86`) runs before `89z`
  and calls `KTAGS.page = KTAGS.create('<biome>')` directly, `BIO.bake()` still sees `typeof BIO.host.tags === 'string'` and
  calls `KTAGS.create` a second time, splitting landform records and `flora_00000` across two registries. Call `BIO.tagReg()`
  once after `50-core-tags.js` loads so `BIO.host.tags` and `KTAGS.page` share the single store.
- **`KCAVERN.create` requires `chunk` to be an exact integer multiple of `cell`, and `KCAVERN.drawRock` returns `meshes` as a count, not an array.** `cell: 0.65, chunk: 16` throws `KCAVERN: chunk must be a whole number of cells` at runtime (use `cell: 0.5, chunk: 16`), and `cavDraw.meshes` is `grp.children.length` — iterate `cavDraw.group.children`, never `cavDraw.meshes.forEach`.
- **`BIO.kitEnd` closes a biome kit's item scope, and `BIO.init` replaces `BIO.host` with fixed keys.** Calling `BIO.put("<item>", ...)` from a later host fragment fails with `BIO.put: no item <item>` unless `BIO.kit("<name>")` is re-entered (or draw host geological clusters directly via `THREE.InstancedMesh` with `instanceColor` populated). Likewise `BIO.init` expects `center: [0, 0]` (an array, never a closure), `err: reportErr` (not `reportErr:`), custom `BIO.host.<biome>` assigned *after* `BIO.init`, and `KSPACE.create` uses `.insert(obj, x, z, r)` (not `.add`).
- **`KHAZ.make` requires `50-core-tags.js` and `52-core-tags-vocab.js` to have executed first.** Because `20-core-hazard.js` sorts at `20` while `core/tags` sorts at `50..53`, calling `KHAZ.make` or `KTAGS.create` inside a `40..45` stage fragment passes Node unit tests (which load `core/tags` up front) and crashes the browser page at load; keep `hazSpec` plain data in `45-host-stage.js` and call `KHAZ.make` in `86-host-works.js`.
- **`KCARVE.mesh` throws `RangeError: Invalid typed array length` when a patch's `base(x, z)` lies below `floorY`.** Hardcoded sea-arch coordinates that fall out in a drowned cove (`ymax < floorY`) make `ny < 0`; always locate cliff alcoves with `KCARVE.site({ base, from, to, face: 18, floorAt })` so the back wall stands `face` metres over `floorY`.

## Added from the vertical-stack graphics & Godot 4.7.2 twin pass (Nov 2026)

- **Copying a composed `KHOOK` `onBeforeCompile` onto a cloned material runs every shader layer twice.** About 40 sites did
  `c = m.clone(); c.onBeforeCompile = m.onBeforeCompile`, storing `m`'s composite wrapper as `c`'s page hook (`"Vertex shader is
  not compiled"`). Tag the composite (`st.hook.__khst = st`) and copy its named layers cleanly, never the wrapper itself.
- **Splicing per-material float literals into `onBeforeCompile` compiles 50–90 duplicate WebGL programs.** Under ANGLE/D3D11
  each `MeshStandardMaterial` variant costs ~58 ms to link (97 programs on Erewhon). Pass per-material numbers (`swayA`,
  `colA`/`colB`, `specular`, `breakup`, world-UV scale) as uniforms and key `customProgramCacheKey` strictly on structural flags.
- **Counting declared `sampler2D` strings lies about the 16-unit GPU limit.** Dead samplers are stripped by the linker,
  `scene.environment` on `MeshStandardMaterial` adds a hidden sampler, and SwiftShader allows 32 while ANGLE/Arc fails at 16.
  Count `gl.getProgramParameter(prog, gl.ACTIVE_UNIFORMS)` on the linked program, cap at `min(16, GL)`, and pack multi-layer
  ground sets into `DataTexture2DArray` (`3` samplers total instead of `15`).
- **Raw `flipY: false` cut-out cards bleed black fringes in mipmaps, and 2D readback without `{willReadFrequently: true}` stalls.**
  When a library card decodes, draw it once to a `{willReadFrequently: true}` canvas (`~1 s` per card saved) and fill texels with
  `alpha < 48` using the sheet's mean opaque RGB before uploading.
- **6-bit lossy WebP normals (`xy6`) staircase smooth curved speculars; alpha-packed height blows single-HTML WebP sizes.**
  Keep inline Web pages on 3-map `v1` WebP (lossless RGBA WebP adds ~89% bytes and trips the 16 MB page cap), promote smooth
  surfaces (`roughness < 0.35`, `specular >= 0.45`) to 8-bit normals (`xy8` on Web; `hemi-oct8` in Godot `BC7` RG, where RGBA
  and RGB both cost 1 B/px so 2-map `v4`/`v2` cuts VRAM by `-33.3%`), bake pre-quantisation normal `mipVariance` (`r' = sqrt(r^2 + var)`),
  and never pack height into alpha when `alphaTest > 0`.
- **Writing `ALPHA` or `ALPHA_SCISSOR_THRESHOLD` in an opaque Godot `.gdshader` disables Early-Z and vertex-only shadow maps.**
  Even `ALPHA = 1.0; ALPHA_SCISSOR_THRESHOLD = 0.0;` forces Godot off the opaque depth prepass and runs the full fragment shader
  across all 6 cube faces of every shadowed `OmniLight3D` (>60 s a frame on software GL). Keep opaque shaders completely free of
  `ALPHA` writes (`library_cutout.gdshader` for cut-outs), and chunk indoor `MultiMeshInstance3D`s (`~36 m` cells) so local lamp
  shadow passes cull distant rooms.
- **Godot 4 `PackedVector3Array` / `PackedInt32Array` are value-copied on `Dictionary` / `Array` indexing.** Writing
  `var a = dict[cell]; a.push_back(idx)` mutates a temporary copy and leaves `dict[cell]` empty (silently emptying spatial BVH
  cells). Build spatial buckets with reference-typed `Array`s first, or reassign `dict[cell] = a` after every mutation.
- **Godot 4 `OmniLight3D` shadow modes differ across drivers (`opengl3` vs Forward+).** `SHADOW_DUAL_PARABOLOID` breaks under
  `gl_compatibility` (`opengl3`), where `SHADOW_CUBE` is required; branch on `RenderingServer.get_current_rendering_driver_name()`,
  keep `cull_back` on thin partition walls (avoiding coplanar z-fighting), and drop shadowed ceiling lamps ~0.24 m below ceiling
  mounts so fixtures do not self-shadow the room.
## Added from the 5.1 scale model, Dilihan and multi-kit cities (Nov 2026)

- **A subsampled `waterMesh` (`MSTRIDE >= 2`) tents water triangles up cliffs if dry shore vertices use `terrain_y - eps`.**
  When a narrow fjord (`3–5 px`) meets a sheer wall (`terrain_y > wlev + 400 m`), setting the dry `waterMesh` neighbour to
  `terrain_y - 0.4` places that vertex far *above* `wlev`, pulling semi-transparent water triangles up the cliff while leaving
  odd-pixel lake texels dry. For any dry vertex with a wet `3×3` neighbour at `wNearLev` and `terrain_y > wNearLev + 25 m`,
  hold `water_y = wNearLev + 15 m` (extending the horizontal lake plane *under* the rising bank) and copy the lake colour so the
  depth buffer clips the shoreline along the exact `elev == wlev` contour (`tools/scale-model/model/src/27-water.js`, `30-vents.js`).
- **Monopitch / shed roofs leave triangular side-gable holes, and flat parapet roofs z-fight at `y = H`.** A sloped slab over
  rectangular walls looks closed in elevation and gapes on both flanks: emit right-triangle gable spandrel prisms (`[wallTop,
  eaves, ridge]`). On flat passive-cooling roofs with parapets and lightwells, step the roof slab `-0.08 m` below the parapet
  base and lift copings `+0.04 m` proud.
- **Multi-kit settlements stay under WebGL2's 16-sampler wall via a lazy `DataTexture2DArray` host.** Loading 3–6 cultural kits
  with separate `MeshStandardMaterial` textures per kit hits ANGLE's hard 16-sampler limit on Intel Arc once sky/fog/shadow
  uniforms join in. Sealing each kit into `KRATOR_KITS[id]` and routing their detail sets into shared `albedo / normal / ORM`
  `DataTexture2DArray` layers keeps sampler count constant regardless of how many cultures share the city.

## Added from the Resources kit 3D geology & 63-set PBR pass (Dec 2026)

- **`KRAND.fbm(x, y, z, octaves, seed)` takes 5 arguments while `KRAND.gfbm(x, z, octaves, seed)` takes 4 — dropping `y` hangs JS silently.**
  Calling `KRAND.fbm(u, v, 3, sd)` with 4 arguments binds `z = 3` and `octaves = sd` (`~10^9` octaves in `for (var i = 0; i < o; i++)`),
  freezing both headless Chromium (`verify.py`) and Node (`vehicles_pack.py`) at 100% CPU with zero syntax or console errors. Always pass
  `(x, y, z, octaves, seed)` to `KRAND.fbm` (or `KRAND.gfbm` for 2D fields); to pinpoint any kit runtime hang in `< 2 s`, loop
  `api.proto(k, v)` under `timeout 4 node` printing `k#v` before each call.
- **`pack.json` `tint.keep` has three distinct brightness regimes (`keep === 0`, `0 < keep < 0.85`, `keep >= 0.85`).**
  Omitting `"tint"` in `materials.json` leaves a raw mineral texture in untouched full colour and writes `"keep": 0.0` in `pack.json`,
  whereas `"tint": { "keep": 0.3, "mean": 0.78 }` (`stone`, `earth`, `qsand`) desaturates and lifts albedo brightness to `0.78` specifically
  to be multiplied by vertex colour. Treating `keep < 0.5` as untinted bleaches `earth` (`keep = 0.3`) into snow-white plaster coasters
  around outcrops, while passing dark vertex colours onto `keep === 0` mineral sets (`malachite`, `azurite`, `opalmat`) double-darkens them.
  Pass full vertex colour `c` whenever `0 < keep < 0.85`, and blend `c` ~78% toward `0xffffff` when `keep === 0` or `keep >= 0.85`.
- **Stacked boulder strata leave air gaps, smooth icosahedra look like clay potatoes, and circular aprons trace saucer rings.**
  Build stepped sedimentary/karst benches as a single monolithic mesh rooted at `yFoot = -0.02` (`resStrataLedge`), using `{ seam: true }`
  (`yFoot = y - 0.28 * h`) *only* for thin interbedded seams (coal bands, lignite caps, living sphagnum moss blankets) sitting inside a
  ground-rooted bluff. Compute crease-angle normals (`cosCrease ≈ 0.84`, or `0.995` for cleaved crystal/slate facets) after `KRAND.fbm` +
  planar cleavage cuts so rock planes catch sharp light, and feather regolith aprons (`resApron`) with multi-harmonic radial lobes tinted
  to weathered soil (`0x98886e`).
- **Shared kit fragments carry hidden cross-kit audits and showcase ground limits.**
  Check `python3 tools/reach.py <file>` before adding metadata (`42r`/`45r` reach 51 builds; a dedicated `[G data]` `42t-res-sources.js`
  reaches 1, and loading `42s` only *after* `RES_LEDGER.build()` in `test-res.js` keeps `data/ledger.json` stable). Consumer kits reading
  `44r` in place enforce their own audits: `kits/dzagh-vardzi` fails if any `quartz` triangle inside a `res-node` reaches `y >= 3.5 m`, and
  `kits/spider-lake` fails if any `resK(k, fb)` fallback `fb` is untextured or coplanar within `1.5–5 mm`. On long kit sheets (>24 rows)
  that run past `core/engine`'s `GROUND_SIZE = 1600` (`z = -800 m`), scale `groundM` *and* multiply `groundM.material` texture `repeat` by
  the same factor so far rows keep drawn ground and directional shadows; pass `prune=True` to `matlib_pack.write_sidecar`; call
  `python3 tools/lfs_needs.py <build> --pull` one build per invocation; and cap software SwiftShader `--views` batches at `<= 8` views per run.
- **Seat cliff structures and preset cameras against the *drawn* mesh triangles (`drawnH` & outward `ROCKRAY`), never analytic outlines alone.**
  `KSTACKS.mesh` caps a bed's wall ring at `160` segments, so on a large mesa (`~1.2 km`, e.g. Pinnacle Rock) the rendered rock face stands
  `4–12 m` inside the analytic `topAt`/`footR`/`reach` outline, and weathered soft-bed overhangs clip stairs and galleries. Likewise, `12 m`
  biome ground cells ride above `terrainH` over fine caves, moats, and stream banks, causing cameras at `terrainH + 1.7` to fail `harness.py`
  `EYE_JS` underground checks. Fit cliff attachments to the mesh's own wall rows (`ROCKRAY` casting *outward* from candidate points to read
  the first wall's facing—inward rays inside large mesas hit nothing), and set preset camera heights from `max(drawnTriangleY, terrainH, waterH)`.
- **Authentic ruin debris uses `KRUBBLE` talus mounds (`core/terrain/37c-core-rubble.js`), never scattered `kput('rubble')` boxes.**
  Model ruin debris as lumpy mounds at natural talus angle (one dark-hollowed bed mesh + one broken-chunk cover mesh, seating curved fallen
  wall shards on `KRUBBLE.at`) paired with `KRUINS.watch(root, { name, ground })` so rotated wreck extents rest cleanly on the ground.
- **Zone trees & floor plants off layered cliff faces (`1 - cliff`), respect the 5-layer `KSTRATA` splat limit, and cast real-terrain horizons.**
  In every biome's `zones()`, multiply vegetation densities by `1 - cliff` where `cliff = smooth(0.8, 0.96, slope) * smooth(0.3, 0.6, rock)`
  (world `slope` saturates near `~32°`) and assert `0` trees on steep exposed strata with a negative control. Keep `KSTRATA` / `KGROUND`
  grounds within their `5`-layer splat ceiling (`35c-core-strata-vary.js` for intra-bed variety), plant settlement gardens strictly from their
  host biome kit's species fragments (adding missing species to the biome kit first), and cast `core/atmos` shared-sky far horizons exclusively
  from real regional terrain profiles (`0` painted volcano/mountain backdrop cheats).
- **Silent r128 GLSL compile failures, packed-fragment trailing `//` comments, and V8 `4 GB` typed-array OOM diagnosis.**
  Three.js r128 reports shader compile errors only via `console.error('THREE.WebGLProgram: shader error ...')` (`window.onerror` stays clean
  while the mesh silently disappears): guard every number spliced into `onBeforeCompile` GLSL with `Number.isFinite()` and forward WebGL
  shader `console.error`s to `reportErr`. Never end a scripted edit to a packed multi-statement JS fragment with a trailing `//` comment
  (which swallows everything after it on the line; use `/* ... */` or ensure a trailing newline). Real GPU verification requires `KRATOR_GL=gpu`
  (unset runs software SwiftShader even under a GPU lock, where `>4M`-tri pages lose WebGL context with empty link logs). When
  `chrome-headless-shell` crashes with `0xe0000008` (V8's `4,192 MB` limit), sum `geometry.attributes[*].array.byteLength` by top-level scene
  owner—CDP `HeapProfiler` misses typed arrays—and release finished builder closure arrays.
- **Generic reusable texture IDs, matte scan calibration, complete `#ff00ff` prompts, and LFS pointer checks.**
  Name shared material sets generically (`wood.mahogany`, `fibre.reedmat`, `patterns/common/`) and check existing library/worktrees before
  requesting new art. Calibrate scan-library ground/pavement roughness matte in `core/materials/demo` (keeping painted panels `--keep-aspect`,
  `delight 0`). Write texture prompts as complete paste-ready blocks with explicit tintability sentences and solid `#ff00ff` bright magenta
  backgrounds for cutouts. In `GIT_LFS_SKIP_SMUDGE=1` worktrees, pull `<build>/tex/*` and `core/materials/{library,patterns}/**` first—`130`-byte
  LFS pointer stubs pack silently into `199`-byte data URLs that render every library surface black with zero console errors.

## Added from the Vothic vassals (Nov 2026)

- **`kits/ancients` concrete builders use `boxC`/`boxCR` and `slabC`/`slabCR` (`BOXC`/`SLABC` in `54-mat-concrete.js`), not `boxR`/`slabR`.**
  A pre-`kbake` filter over `KIT.items` that omits `boxC`/`boxCR`/`slabC`/`slabCR` silently strips nothing; check `kdef` names, assert the stripped count, and inspect close-up renders.
- **Two Python bundlers named `kit_bundle.py` (`kits/interiors`, `kits/ancients-interiors`) collide in `sys.modules`.**
  A second `sys.path.insert` + `import kit_bundle` returns the first cached module; load colliding bundlers via `importlib.util.spec_from_file_location`.
- **Renaming Ancients-kit globals (`tick`, `terrainH`, `REGISTER`) in `10-core.js` without rewriting `36-decor.js`, `69-mat-salvage.js`, and the arcology builder** passes `node --check` and throws in WebGL, where an aborted arcology build can masquerade as a downstream foliage attach-audit failure.
- **Standalone CSP-clean HTML preview artifacts cannot use `new Function(...)` in `KMAT.bindMat` (`26-matlib-bind.js`) or rely on `localStorage` / CDN `three.min.js` / external `.tex.*.js` sidecars.**
  Inject an in-memory `localStorage` shim, inline `three.min.js` and WebP-deduped sidecars (`__KMAT_DEDUP`), and register each material's unique `onBeforeCompile` via a per-id `<script>` tag instead of `new Function`.
