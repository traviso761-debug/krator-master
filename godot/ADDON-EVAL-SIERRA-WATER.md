# Sierra Water against Krator's open world (2026-12-21)

**Source.** "Sierra Water" by Rehan, a Three.js r180 / WebGL 2 river-and-lake scene, shown at
https://patch.gg/rehan/sierra-water. Its repository is Patch's own git host, not GitHub:
`https://git.patch.gg/rehan/sierra-water.git`. This report read commit `263fa89` (2026-12-16, package version 1.2.1).

**How it was read.** The repository was cloned into an empty scratch folder outside every Krator checkout. It was read
only: none of its scripts, tests or tools ran, and npm, node and python were never invoked on it. It is about 36,600 lines
of JavaScript and GLSL in 140 modules.

**Krator side.** `claude/merge-1205` at 80833bcd1. The open world is `xanadu_open.gd`, the `eh_region_ground` /
`xa_region_ground` rings, `esper/es_ground.gdshader`, `xanadu/xa_flora.gd`, `water_still` / `water_flow`,
`krator/sky.gd`, `kair.gd` and `xa_look.gd`.

**Not repeated here.** The FFT sea, the waterfall dressing and the other packs are covered in
`ADDON-EVAL-SHADERS-2026-12-20.md` (branch `claude/addon-shaders-eval-1220`). This report is about lakes, rivers and the
land around them.

**Nothing is ported.** No candidate was both tiny and a clear win; see "Why nothing was ported".

**Costs below are estimates, not measurements.** Nothing of Sierra ran here. Each estimate is reasoned from its pass
budget and Krator's own numbers. Two Krator measurements anchor them:
- the shore lake costs +0.46 ms on the 12-20 bench;
- the open world runs 37-40 fps at city_block, water_ground and forest_edge against a 50 fps gate
  (`HANDOFF-OPEN-WORLD-PERF-2026-12-14.md`).

## Licence: we may copy the code, with notices

| Part | Licence | What we may do |
|---|---|---|
| Code (`src/`, `tools/`, `demo.js`, shaders in JS strings) | **MIT**, "Copyright (c) 2026 Rehan and Sierra Water contributors" (`LICENSE`) | Copy, change and ship it, in the open main repo too. Keep the copyright and permission notice with any substantial copy. |
| Original art and data textures: foliage atlas `forest.webp`, foam field `froth.webp`, `contact.webp`, boat designs, sounds, shots | **CC BY 4.0** (`licenses/cc-by-4.0.txt`, `CREDITS.md`) | Copy and ship them, in the main repo too, with credit: "Sierra Water by Rehan", a link to the block and to CC BY 4.0, and a note of changes. |
| Terrain photo maps in `public/terrain/` | CC0 (Poly Haven; five sets, authors in `CREDITS.md`) | Anything. They are Poly Haven's 1K maps transcoded to WebP; take the originals from Poly Haven instead. |
| Field recordings | CC0, with each author's credit retained (`WATER-AUDIO.md`) | Anything, with credit. |
| `patch-block.js` | Patch's helper, excluded from both grants | Do not take. |
| Three.js | MIT (`licenses/three.txt`) | Not needed: we are in Godot. |

Unlike the 12-20 packs, nothing here forces the private submodule.

Any Godot shader translated from Sierra's GLSL is a derived work of MIT code. In practice a port is a rewrite into Godot
shading language, but the formulas and constants come across. So:
- put a one-line MIT credit in the shader's header;
- add a row to a LICENSES file (`krator/fx/LICENSES.md` or a new `shaders/LICENSES.md`) carrying the full MIT notice;
- for any CC BY texture we take, add the CC BY credit there too.

Ideas alone, such as "the planar mirror is drawn at 0.55× resolution", need nothing.

## What Sierra is, and why that matters

Sierra is **one fixed valley**, not an open world: a 460 m river reach that opens into a lake about 200 m across.

- **Built once.** Everything is built at startup and nothing streams. The river's centre line, width and level are
  analytic functions of z (`src/world.js`).
- **Valley-specific coordinates.** The water mesh, solver grid, foam simulation and terrain grid all live in that
  channel's coordinates. Its shaders hard-code the z values where the river becomes the lake (149, 158, 160, 174, 187…).
- **Valley-specific bakes.** The shoaling map, rock wake masks, contact AO square and hydraulic response are all baked
  for this one valley.
- **One level.** It has one water level at a time, so one planar mirror is enough.

Its *optics* and *shading* transfer well. Its *geometry contracts* (channel-space meshes and grids, one mirror plane,
one 152 m shadow box) do not. Krator has hundreds of lakes at different levels, rivers on carved ribbons, a floating
origin and nine terrain rings out to 262 km. Every recommendation below is chosen to fit that.

Seen side by side, Sierra's look comes mostly from five things:
1. the shore and trees mirrored in the water;
2. a clear, green-tinted bed seen through it;
3. sun glitter that breaks into points;
4. shafts and mist between rows of trees;
5. dense, back-lit conifers.

Krator's lake shot (`shore-drift/shots/after_4_mid_p96.png` in the notes folder) is a uniform blue-grey sheet that
mirrors only the sky.

## Technique by technique

Each row gives: what Sierra does, what Krator does today, the expected visual gain, the GPU cost and risk, and the port
effort. Sierra's paths are under `src/`. Krator's are under `godot/` unless they say otherwise.

### Water

#### W1. Reflections of the land (the largest gap)

**Sierra.** A planar mirror camera.
- The camera is reflected about the local water level. It uses Lengyel's oblique near-plane clip with a 0.12 m margin,
  and the projection is widened (`e[0]*=.805; e[5]*=.72`) so wave-tilted rays still find the shore (`stage.js:16-48`).
- The target is half-float, mipmapped, with depth, at 0.55× the canvas (0.38× on low or under load) (`stage.js:94,
  168`).
- It is drawn every frame, every second frame while moving, and skipped when no reflective water is in view
  (`stage.js:203, 282-285`).
- **The lookup is depth-corrected** (`optics.js:411-504`):
  1. reconstruct the mirrored hit from the mirror's depth;
  2. step the true reflected ray that far (clamped to 220 m);
  3. re-project.

  Wave-tilted normals therefore reflect the right tree rather than a smeared copy. The mip level comes from the UV
  footprint, and the border falls back to an analytic sky gradient.
- On the high tier, a separate 0.33× pass draws the moving boat's reflection.

**Krator.** The sky only.
- `water_still` and `water_flow` are `blend_mix` transparent surfaces (`shaders/water_still.gdshader:10`).
- Their only reflection is the sky's radiance cubemap: 128 px, incremental (`krator/sky.gd:81-87`).
- `env.ssr_enabled` is on only when `wet > 0.05` (`krator/kair.gd:163`). Godot's SSR does not reach transparent
  materials anyway.
- No reflection probe is used in the open world.
- So no lake or river mirrors its own shore, trees or town in any weather.

**Gain.** The largest available. It is what makes Sierra's lake read as water rather than paint.

**Options for Krator:**

| | (a) Screen-space reflection in the water shader (recommended first) | (b) Planar mirror, one level at a time (hero tier) |
|---|---|---|
| How | March the reflected ray against `depth_tex`, 16-24 steps plus a 4-step binary refinement, and read `screen_tex` (the opaque scene behind the water, which is exactly what it should reflect). Fade by Fresnel, by screen edge and by a hit-confidence term. Elsewhere fall back to today's sky radiance (scale `SPECULAR` down where the march hit and add the hit colour as emission). Sierra's tricks carry over: a footprint-based mip from `screen_tex`'s mipmaps, and a clamped horizon ray (`optics.js:416-420`). | A `SubViewport` camera mirrored about the nearest large water level in view. Half resolution, with a cull mask that drops grass, small flora, FX and the far rings. Refreshed every second frame. Sierra's depth-corrected lookup applies directly. |
| Cost | About 0.3-0.8 ms at 1600×900 when water fills half the screen, by count of samples. | A second render of most of the world. At city_block, already 21-26 ms of GPU and bound by render CPU, that is likely +3-6 ms. |
| Risk | The usual SSR gaps: anything off-screen (tree tops above the frame, the far shore behind the camera) falls back to sky, and edges can streak. Sierra avoids these with its mirror, at the price in (b). Check how `screen_tex` resolves under Krator's MSAA 2×. | Godot 4.7's `Camera3D` may not take an oblique projection; this needs checking. Without it, the mirror needs a clip by discard in every world shader, which is invasive. Only one level at a time. |
| Effort | 1-2 days. One shared `.gdshaderinc` used by `water_still` and `water_flow`, behind a zero default (`ssr_k = 0`). | 3-5 days. High tier only, lakes only. |

#### W2. Sun glitter and specular

**Sierra.** A physically-shaped specular on the water:
- exact unpolarised dielectric Fresnel, n = 1.333 (`optics.js:201-221`), damped in very shallow water;
- a finite sun disc of 0.00465 rad;
- anisotropic GGX: α = .009 + .014·rough + .028·smoothstep(8, 50 m), stretched 1.21× along the wind;
- a Toksvig-style widening from `dFdx`/`dFdy` of the normal (`optics.js:225-246`);
- a "glitter" population of facets drawn from the wave gradient (`optics.js:336-383`).

Distant water therefore turns into a soft sun path, and near water into sparks.

**Krator.**
- Schlick Fresnel (`water_still.gdshader:78`).
- Roughness 0.06, widened only by the ripple's variance.
- `METALLIC = 0.15`, which is not physical for water and tints the reflection.
- `SPECULAR = mix(.5, .92, fresnel)`.

**Gain.** Medium to high at low sun: the gold path in Sierra's `evening.jpg` and `cove.jpg`.

**Cost and risk.** Low: a few ALU ops in `light()` or in the fragment.

**Effort.** Small (about half a day).
- Widen roughness with distance and normal variance.
- Stretch the lobe along `atm_wind`.
- Drop the metal (keep it as a uniform, default unchanged, and A/B it).

#### W3. Lake waves and their normals

**Sierra.** A two-band wind spectrum.
- Bands: 26.4 m tile with a 4.6 m peak, and 5.8 m tile with a 0.96 m peak. Each is normalised to a target RMS slope,
  with a capillary term in the dispersion.
- An FFT at 128² (64² on low) on the GPU writes a **mipmapped half-float gradient texture**. Its footprint mip filters
  distant waves instead of aliasing them (`spectrum.js`, `optics.js:79-199`).
- The CPU sums the 896 strongest modes for buoyancy, with no read-back.
- Everything is MIT.

**Krator.**
- Lakes are flat sheets with up to four cosine ripples (`lib/water_kinds.gdshaderinc:129-150`).
- Plus a `vary_k` warp and an Atmos-driven "breakup" (`xanadu_open.gd:1623-1660`).
- The ripples are summed per pixel with no footprint filtering. Their lattice is what `vary_k` was added to hide.

**Gain.** Medium: a natural, non-repeating lake surface that stays filtered at a distance. It also enables W5's caustics.

**Cost.** Very low if done the cheap way.
- **Bake the spectrum offline:** render Sierra's two bands (re-implemented from the formulas in `spectrum.js:9-98`, not
  by running its code) into a looping 64-frame normal/gradient texture array, 256², mipmapped.
- Sample two layers per pixel, scaled by `atm_wind`.
- A live compute FFT would cost more and gain little on lakes.

**Effort.** Medium (2 days). It keeps the JS twin question small: the twin can keep its cosines, since lake normals are
look-only.

#### W4. Absorption and the look of clear water

**Sierra.** Per-channel Beer-Lambert from measured spectra:
- lake absorption (.298, .058, .044) /m plus 0.22 beam loss and 0.03 diffuse loss (`lake-optics.js:1-5`);
- the optical depth counts the view path **plus the downwelling path** (depth × 1.27, or the drop × 1.193, or the
  refracted sun's secant);
- emerging bed light is scaled by 1/n² = 0.563 (`optics.js:25-43`);
- the lakebed's own shader lights it with the refracted sun direction (`lake-optics.js:10-14`), with a multiple-bounce
  "bed return" (`lake-optics.js:18-27`).

**Krator.**
- `shore`: sigma (0.9, 0.36, 0.30) along the view path.
- `clear_look` (2026-12-15): the bed as emission through `clear_sigma` (1.6, 0.8, 0.7) at clarity 2-3, with tiled
  caustics.
- Neither counts the light's path down to the bed.

**Gain.** Low to medium: deeper water would darken and green more believably. Krator's clear look already gets most of
the way.

**Cost.** Nil (constants and one term).

**Effort.** Small, but it is look-tuning per station (`look.shallow` / `look.deep`), so it belongs to an owner pass with
shots, not a blind port.

#### W5. Caustics

**Sierra.** Computed, not textured (`caustics.js:42-162`):
1. back-trace the sun through the long-band slope;
2. difference the short-band gradient;
3. take the Jacobian's regularised determinant as the light's focus.

They are drawn on the refracted bed sample inside the water shader. On the high tier, reflected light also dances on the
granite (`return-light.js`).

**Krator.** `shaders/tex/water_caustics.png` (QZVFX, CC0): two scrolling taps, min-combined, faded from 60 to 160 m.

**Gain.** Low to medium: Sierra's caustics follow the waves; Krator's are a slide.

**Cost.** Low, but it depends on W3's gradient texture.

**Effort.** Small, after W3.

#### W6. Foam on rivers

**Sierra.** Three layers:
- `froth.webp`, a tileable turbulent "lace" made offline by advecting noise through multi-scale stream functions
  (`tools/foam_field.py`). It is advected by the two-phase flow map.
- A 60 Hz semi-Lagrangian foam-history simulation in channel space, ±96 m round the camera (`foam.js`). It is
  channel-space and valley-bound.
- Wake masks baked from the boulder list.

**Krator.**
- Advected procedural noise, plus baked pillows and wakes round the rapids' rocks, through the per-river flow texture
  (`water_flow.gdshader`, `krator/water_bake.gd`).
- The 12-15 hand-over notes the Sitar Drai's foam read "white and blotchy".

**Gain.** Low to medium: lace rather than blotches.

**Cost.** One more texture tap.

**Effort.** Small to medium. Write our own small generator from the method (an MIT idea, our code), and sample it
through Krator's existing two-phase flow. The simulation does not port: Krator's rivers are many and streamed.

#### W7. Boat wakes and splashes

**Sierra.** A 384² (192² on low) wave-equation patch, 22.5-38.4 m, that travels with the boat. It ticks at 60 Hz with
finite-depth conductance and an absorbing rim, so the Kelvin arms come out of the dispersion (`wake.js`). A refined mesh
round the hull (`wake-detail.js`) carries the displacement.

**Krator.** None on lakes and rivers. The FFT sea (licensed submodule) has its own wakes.

**Gain.** Medium where the player boats.

**Cost.** About 0.2-0.4 ms while active (one 384² pass at 60 Hz plus a gradient).

**Effort.** Large. This is the same machine as the "KTrails" field proposed in the 12-20 report (§3): a camera- or
hull-following render-target simulation, rebased with the floating origin. Do them as one piece of work.

#### W8. Underwater

**Sierra.** A full-screen dive pass (`dive.js:127-380`):
- per-channel extinction;
- Henyey-Greenstein g = 0.575;
- 8-step light shafts through a caustic focus map;
- Snell's window with total internal reflection, and a 128-bin skyline of crowns and cliffs outside the frame;
- a meniscus on the lens at the waterline (`waterline.js`).

**Krator.**
- `krator/underwater_fx.gd` exists, but only `biome_testbed.gd` wires it.
- In the open world, only the river's back face draws a Snell tint.

**Gain.** Medium when the player swims.

**Effort.** Small for Krator's own pass (wire `underwater_fx` into `xanadu_open` with `world_stream.water_height_at`);
that is Krator work, not a Sierra port. Sierra's shafts and skyline are a later medium-sized polish.

### Terrain

#### T1. Layer blending

**Sierra.**
- The bed is planar from above, domain-warped by a 256² "weather" noise texture (`landscape.js:20-50, 146-150`).
- **Two scales of pebbles, one rotated, are blended by a mask built from noise plus the difference of their luminance**
  (`landscape.js:151-155`). This is a cheap height-blend with no height maps.
- Boulders and peaks are triplanar.

**Krator.**
- Four sets (base, sand, rock, scree), mixed linearly by slope thresholds and a macro noise (`es_ground.gdshader:333-336`).
- No height or luminance-driven blend.
- Anti-tiling is a self-blend at 6.3× scale.

**Gain.** Medium at the near ring: grass-to-shingle and grass-to-rock edges would break along the texture's light and
dark rather than as soft gradients.

**Cost.** Almost nil (the albedo taps are already taken).

**Effort.** Small. A `lum_blend_k` uniform (default 0) that sharpens each transition weight by the luminance difference
of the two albedos.

#### T2. Contact AO

**Sierra.**
- Rock-on-rock AO is baked per vertex from neighbouring ellipsoids (`landscape.js:1216-1254`).
- `tools/rock-shade.mjs` bakes a horizon AO for the lakebed. It rasterises the tops of rocks into a heightfield, casts
  24 azimuth rays of 11 steps up to 1.84 m, and keeps the maximum h²/(h²+d²) per ray. It stores three bed offsets and
  interpolates them as the bed erodes.

**Krator.**
- The ground writes no AO and relies on SSAO (half-res, radius 2).
- The 18,205 river rocks and the boulders are MultiMesh icoboulders with nothing under them.

**Gain.** Medium up close. Rocks and boulders would sit in the ground rather than on it. SSAO at radius 2 m does part of
this, and none of it past a few tens of metres.

**Cost.** None at run time beyond one texture tap per L0/L1 chunk.

**Effort.** Medium. A per-chunk horizon-AO bake on the existing chunk workers, at 0.5-1 m texels over L0/L1 only, from
the chunk heights plus the rocks and boulders stamped in. It would be read by `es_ground` behind a zero default.

#### T3. Other terrain ideas

- **Wetness raises the specular lobe** (shininess from 24 to 272) as well as darkening. Krator's `wet_gloss` already
  does the equivalent. Nothing to take.
- **Distant mountains as real meshes** rather than a skybox. Krator's rings already reach 262 km. Nothing to take.
- **World-space "micro" normals with no tangents.** Krator already does this. Nothing to take.

### Sky, atmosphere, fog

#### S1. Sky model

**Sierra.** A CPU-integrated scattering lookup table: Rayleigh (8 km), aerosol (1.35 km) and ozone, 192×24 half-float,
rebuilt only when the sun's height or the weather changes (`sky.js:8-42`). Clouds are a 7-step slab march.

**Krator.**
- A colour-script sky (`atmos_sky.gdshaderinc`, the twin of core/atmos's JS).
- Raymarched volumetric cumulus at quarter resolution with temporal history.
- A giant planet, its ring and six moons.

**Gain.** Low. Krator's sky is art-directed for an alien world and has a JS twin to keep in step, and its clouds are
already better than Sierra's slab.

**Verdict.** Skip.

#### S2. Cloud shadows

**Sierra.** A 12×24 CPU grid, recomputed every 3 s and read per vertex (`cloud-light.js`).

**Krator.** Analytic per fragment (`atmos_cloudshade`), plus a horizon march for the ranges past the shadow map. Krator
is ahead.

**Verdict.** Skip.

#### S3. Mist and sun shafts

**Sierra.** A quarter-resolution pass (`aerial.js:29-75`):
- 14 slices to the depth (cap 146 m), jittered by interleaved gradient noise;
- each slice reads the sun's shadow map;
- the density follows a two-scale exponential height profile (`exp2(-.089h)` and `exp2(-.55h)`) with a slow undulation;
- the phase is a sum of three sharp forward lobes, pow 5, 27 and 98;
- a bilateral full-resolution resolve.

This is what draws the shafts between Sierra's pines.

**Krator.**
- Godot's volumetric fog: density 0.0005, 300 m, a single Henyey-Greenstein anisotropy of 0.55.
- Plus `air_mist` (an exponential layer along the view ray) and the FogVolume pool over water.
- Height fog is unused.

**Gain.** Medium in forest and valley views at low sun.

**Cost.** Zero to try: it is mostly tuning.
1. Raise the anisotropy toward 0.8 at low sun.
2. Give `air_mist` a second, sharper forward lobe toward the sun. The lobe should be multiplied by the volumetric fog's
   shadowing, not added unshadowed.
3. Shape the density with a near-ground exponent like Sierra's two-scale profile.

A custom march is not worth it, since Godot's froxels already shadow the fog.

**Effort.** Small (tuning, plus shots at dawn, noon and dusk).

### Lighting and shadows

#### L1. Sun shadows

**Sierra.** One static 2048² map (±76 m), re-rendered only after a 40 m camera step.

**Krator.** 4 PSSM cascades to 320 m, plus horizon and cloud shade. Krator is ahead.

**Idea.** Godot does not expose per-cascade caching, so nothing to take. Sierra's per-particle shadow tap in the vertex
stage (`effects.js:73-84`) is a cheap trick for spray, if Krator's spray ever needs shadowing.

#### L2. Ambient

**Sierra.** A hemisphere light (sky `c2d6ed` / ground `b8a689`, 1.19), a cheap sky bounce onto terraces, and no IBL.

**Krator.** Sky ambient plus SSAO and SSIL. Krator is ahead. Skip.

### Foliage

#### F1. Leaf shading at distance

**Sierra** (`forest.js:498-540`):
- **Radiance restore:** `rgb *= inversesqrt(max(.34, a))`. Mip averaging pulls in the black between leaves, so silhouette
  pixels go dark; this undoes it.
- **Distance mip bias:** -0.26 up close to +0.19 between 33 and 120 m.
- **Crown interior:** distant crowns lose 9-37 % of direct diffuse, standing in for the shaded interior.
- **Back-glint:** `pow(back, 5)`, multiplied by the *shadowed* sun colour.
- **Highlights:** a slight desaturation of bright leaf highlights.

**Krator** (`shaders/foliage.gdshader`). Already has:
- crown-mass normals and crown AO;
- BACKLIGHT translucency;
- edge-on fade;
- an alpha-scissor threshold that eases from 0.24 to 0.42.

It lacks the radiance restore, the distance mip bias and the interior dimming.

**Gain.** Low to medium on mid-distance forest: Sierra's distant pines keep their colour and read as masses.

**Cost.** Nil.

**Effort.** Small. Three uniforms, each defaulting to off.
- **Caveat:** whether the restore helps depends on how Krator's foliage textures were imported. With the alpha border
  fixed, the mips carry leaf colour and not black, and it does nothing. Look before porting.

#### F2. Geometry and LOD

**Sierra.**
- Merged meshes in 100×71 m patches.
- Full pines near the river; single trunk-axis cards for far trees, chosen at build time.
- Span culling by 240-triangle AABBs.

**Krator.** MultiMesh lattices, hero, mid and octahedral impostors, the shader's far canopy, and three grass rings.
Krator is ahead for an open world.

**Ideas only:**
- the atlas generator `tools/forest-atlas.cjs` (MIT): procedural conifer sprays that keep a central "lance" so the
  silhouette survives small mips;
- front-to-back `renderOrder` for cut-outs. Godot's opaque pass already sorts front to back, so there is nothing to do.

### LOD, streaming and performance

#### P1. Adaptive resolution

**Sierra** (`stage.js:133-173`):
- an exponential moving average of frame time (α 0.065);
- a pressure counter: +1 above 17.23 ms, -2 below;
- step the scale down by 0.105, to a floor of 0.58, when pressure reaches 20 (and at least 36 frames have passed since
  the last change);
- step it up by 0.0525 only after 420 calm frames;
- the mirror shrinks and MSAA drops below set scales.

**Krator.**
- Fixed scale per tier: 1.0 bilinear high, 0.77 FSR1 low (`look.gd:60, 72`).
- `--scale` and `--aa=fsr2` flags.
- No governor.
- The open world sits at 37-40 fps against its 50 fps gate.

**Gain.** Not visual: it holds frame rate in the heavy stops at the price of sharpness there.

**Cost.** Negative.

**Effort.** Small. A governor node setting `scaling_3d_scale` with the same hysteresis, FSR1 below 1.0, off by default
and opt-in per tier.

**Risk.** Visible resolution steps. Sierra's long cooldowns exist to stop pumping.

#### P2. Other tricks

| Trick | Verdict |
|---|---|
| Static-frame reuse: terrain cached in a target and re-blitted, water drawn on top | Wrong for a game with moving NPCs and foliage. Skip. |
| Progressive shader compile | Godot 4.4+ ubershaders already cover first-use stalls. Skip. |
| Footprint-mipped gradient textures instead of per-pixel octaves | Comes with W3. |
| CPU mode sums for buoyancy instead of GPU read-back | Worth remembering for the FFT sea's read-back. The 12-20 report notes 200 bodies cost 7 ms of CPU there. |

### Post-processing

#### X1. The grade

**Sierra** (`lens.js:65-119`):
- a bloom shoulder at 1/4 and 1/12 resolution;
- luminance-keyed split tone: highlights (1.032, .994, .975), shadows (.833, .965, 1.015);
- a dusk warm-up of lit areas;
- 10-16 % desaturation, stronger in shadow;
- a vignette, `1 - .478·r²`;
- ACES, then a print "toe" that lifts blacks by (.019, .025, .026).

**Krator.** AgX; glow; saturation 0.94, contrast 0.97; a per-channel 1D curve from lift (0.030, 0.036, 0.062) to gain
(1.0, 0.975, 0.925) (`xa_look.gd:43-44, 67-79`). That curve already does the split tone and the black lift. There is no
vignette.

**Gain.** Low; this is taste.
- A vignette needs a compositor effect or a full-screen quad, at about 0.05 ms.
- The cool-shadow, warm-highlight balance is already in Krator's curve.

**Verdict.** Ideas only. The owner decides whether a vignette is wanted.

#### X2. Anti-aliasing and motion blur

**Sierra.** TAA with jitter only while the camera moves, log-depth rejection and neighbourhood clamping, plus 5-tap
camera motion blur (`aerial.js:77-245`).

**Krator.** MSAA 2× and in-shader fades, by choice.

**Verdict.** Skip. Godot's own TAA/FSR2 exists if this is ever reopened.

## Ranked shortlist: what to port first

The rank weighs visual gain against cost and effort. All are written as our own Godot code with an MIT credit line where
formulas or constants are taken, and each sits behind a zero default until shots approve it.

| # | What | Krator files | Gain | Est. GPU | Effort |
|---|---|---|---|---|---|
| 1 | **Screen-space reflection inside the water shader** (W1a): ray march against `depth_tex`, colour from `screen_tex`, Fresnel, edge and confidence fades, sky fallback | new `shaders/lib/water_ssr.gdshaderinc`; `water_still`, `water_flow`; `KWaterBake.clear_material` | High | +0.3-0.8 ms | 1-2 d |
| 2 | **Water sun specular** (W2): roughness widened by distance and normal variance, wind-stretched lobe, metal off | `water_still`, `water_flow` | Medium-high at low sun | ≈0 | 0.5 d |
| 3 | **Baked lake wave normals** (W3): Sierra's two-band spectrum baked offline to a looping mipmapped normal array; then **wave caustics** (W5) from it | new `tools/`-side generator (ours), `lib/water_kinds`, `water_still` | Medium | ≈+0.05 ms | 2 d + 0.5 d |
| 4 | **Sun shafts and mist tuning** (S3): anisotropy by sun height, a sharp shadowed forward lobe in `air_mist`, near-ground density profile | `xa_look.gd`, `kair.gd`, `shaders/air_mist.gdshader` | Medium in forest and valley | ≈0 | 0.5-1 d |
| 5 | **Luminance-keyed layer blend** (T1) | `esper/es_ground.gdshader` | Medium near | ≈0 | 0.5 d |
| 6 | **Adaptive resolution governor** (P1) | new `krator/res_governor.gd`, `look.gd` | Frame rate, not look | negative | 0.5-1 d |
| 7 | **Foliage distance terms** (F1): radiance restore, distance mip bias, crown interior dimming (after checking the texture mips) | `shaders/foliage.gdshader` | Low-medium | ≈0 | 0.5 d |
| 8 | **Chunk horizon AO** under rocks and boulders (T2) | `eh_region_ground` workers, `es_ground` | Medium near | one tap | 2-3 d |
| 9 | **River foam lace texture** (W6), our own generator | `water_flow`, `water_bake` | Low-medium | one tap | 1 d |

Later, as larger pieces of their own:
- **Planar mirror for the nearest lake** (W1b), high tier only, if SSR's off-screen gaps prove ugly at the lakes the
  player sees most.
- **Wave-equation wake and trail field** (W7), together with the 12-20 report's KTrails proposal.
- **Open-world underwater**, by wiring Krator's own `underwater_fx` first (W8).

Skip:
- the sky LUT (S1);
- the cloud-shadow grid (S2);
- the single static shadow map (L1);
- static-frame reuse and span culling (P2, F2);
- the channel-space hydraulic and foam solvers;
- TAA and motion blur (X2).

**Suggested order:** 1 and 2 together, since both are in the same two shaders and one pair of shots judges both. Then 4,
which is tuning only. Then 3. Measure each in a streamed scene (`xanadu_open`, water_ground and a lake-shore stop) on the
RTX lane against the same frames with the switch off.

## Why nothing was ported

The brief allowed a tiny port behind a zero default if it clearly won. None qualified:

- **#1 (SSR)** is the clear winner, but it is not tiny. It needs a careful march, fades and a fallback, and shots at
  several lakes.
- **#2 (specular)** is small, but how big its gain is depends on the sun's angle and the lake. "Clearly wins" can only be
  judged from shots alongside #1.
- **#7 (foliage restore)** may do nothing, depending on how the textures were imported.
- **The absorption constants (W4)** are look-tuning per station.

Each would need its own RTX-lane before-and-after run to show a win. That belongs with the port, not the evaluation.

## Where to find the source again

- Clone URL: `https://git.patch.gg/rehan/sierra-water.git`, commit `263fa89ec0531773bd45fc50d42858929b2a5e01`.
- Patch's API also serves single files: `https://patch.gg/api/v1/projects/rehan/sierra-water/repo/raw?ref=<sha>&path=<path>`.
- A read-only copy sits in this session's scratch folder, which a reboot may clear. Re-clone into an empty folder outside
  the repo, and do not run its scripts (house rule).

Key files for each item:
- #1 W1: `src/stage.js` (mirror camera), `src/optics.js:411-504` (lookup).
- #2 W2: `src/optics.js:201-406`.
- #3 W3 and W5: `src/spectrum.js`, `src/optics.js:79-199`, `src/caustics.js`.
- #4 S3: `src/aerial.js`.
- #5 T1: `src/landscape.js:146-231`.
- #6 P1: `src/stage.js:133-173`.
- #7 F1: `src/forest.js:498-540`.
- #8 T2: `tools/rock-shade.mjs`.
- #9 W6: `tools/foam_field.py`.
