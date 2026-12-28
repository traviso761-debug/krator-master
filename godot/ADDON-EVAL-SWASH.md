# Swash against Krator's water (2026-12-22)

**Source.** "Swash" by Zicore, a WebGPU / three.js beach: an FFT wind sea, a shallow-water swash solver, surf foam, wet
sand, an underwater view, adaptive resolution and a sharpening pass. Repository `https://github.com/Zicore/swash`, read
at commit `339d120f4` (2026-12-18). It runs at https://zicore.github.io/swash/.

**How it was read.** Cloned into an empty scratch folder outside every Krator checkout and read only. None of its
scripts, labs or tools ran (no npm, node or python). `src/` is about 53,400 lines of TypeScript and WGSL in 247 files;
`lab/` adds 22,000. Its 13 design notes (`docs/notes/*.md`) cite sources and give measured numbers, so most constants
below are easy to trace.

**Krator side.** Worktree `krator-sierra-water`, branch `claude/sierra-4-9-1222` at eb2a932d7: the lake, river and
sea water shaders and their includes, `krator/water_bake.gd`, `krator/underwater_fx.gd`, `esper/es_ground.gdshader`
and `krator/look.gd`.

**Not repeated here.** Items 1-3 of `ADDON-EVAL-SIERRA-WATER.md` are built: SSR, sun glitter, and baked lake waves
with their caustics. Items 4-9 are this branch's current work: mist, layer blend, the resolution governor, foliage,
chunk AO and river foam lace. Where Swash only confirms one of those, this report says so in a line.

**The FFT sea is not in this worktree.** The brief points at a licensed submodule, but `assets/third-party/licensed`
here holds only art packs. Krator's sea is `water.gdshader`: trochoids, Green's-law shoaling and an analytic surf band.
Swash's ocean notes are therefore given as tuning notes for Godot FFT Water, which the 12-20 shaders report
recommends, and not as a port.

**Nothing is ported**, as asked.

**Costs are estimates.** Nothing of Swash ran here. Krator anchors: the Sierra SSR costs +0.83 / +0.54 ms GPU p50 on
frames of about 12 ms (RTX run 4, eb2a932d7), and the shore lake costs +0.46 ms on the 12-20 bench. Swash's own timings
come from an RTX 5090, which its notes put at 5-7 times a 3060.

## Licence: we may copy the code, with the MIT notice

| Part | Licence | What we may do |
|---|---|---|
| Code, shaders, sounds, icons (`src/`, `lab/`, `tools/`) | **MIT**, "Copyright (c) 2026 Zicore" (`LICENSE`, `CREDITS.md`) | Copy, change and ship, in the open main repo too; keep the notice with any substantial copy |
| Stones, shells, driftwood | CC0, Poly Haven scans, reshaped and rebaked | Anything; take the originals from Poly Haven. Not water |
| Plants | MIT TreeGen Studio, "Copyright (c) 2026 SamG-Coder and contributors"; the fern is CC0 | Not needed |
| three.js (MIT), Rapier (Apache-2.0) | their own | Not needed in Godot |

Nothing here needs the private submodule. Everything recommended below is a rewrite of formulas into Godot shading
language, which is still a derived work, so:
- give each touched shader a one-line header credit in the Sierra style: `after Swash by Zicore (MIT,
  https://github.com/Zicore/swash, src/shaders/sand.wgsl)`;
- add a `### Swash (Zicore), MIT` section to `godot/THIRD_PARTY_NOTICES.md`, beside Sierra's, with the commit, a
  "What / From (Swash's file) / Where in Krator" table, and the full MIT text.

The physics behind the formulas (Hapke, Cox and Munk, Monahan, Lottes' CAS) is published science and needs no notice
of its own. Ideas alone, such as "three steps of 3/4 of the pixels", need nothing.

## What Swash is, and why that matters

Swash is **one beach**: a 72 x 72 m simulated square, rendered out to 13 km.
- Shallow water runs on 768² to 2048² cells (9.4 to 3.5 cm), and a sand solver runs at 2048².
- A 512 m mild-slope "sea field" is built and checked in the lab only.
- There is one sea level, and the camera square never moves.
- The simulation alone costs about 1.4 ms at 1080p high on the 5090: water 0.30, surf 0.44, sand 0.55 (`lagoon.md`).

Its **simulations** do not transfer. Krator has hundreds of lakes at different levels, rivers on carved ribbons, a
streamed world, and a floating origin that rebases in 64 m snaps. Its **material and optics formulas** transfer well:
they are short and closed-form, they were calibrated against photographs (`docs/notes/look-targets.md`), and most need
no textures. That is where this report looks.

## Technique by technique

Swash paths are under its repository root; Krator paths are under `godot/`.

### W1. Wind on lakes: drifting gusts, slicks, and roughness from the wind

**Swash.**
- *Gusts* (`src/shaders/ocean.wgsl:251-259`). Three value-noise layers, streaked along the wind:
  - frequencies (0.0071, 0.0163), (0.021, 0.047) and (0.071, 0.13) per metre, that is patches of 141 x 61, 48 x 21 and
    14 x 8 m;
  - weights 0.55, 0.40 and 0.22;
  - drift downwind at 0.6 of the wind (`WindWaves.ts:80`);
  - each layer fades as 1/(1 + (footprint/L)²), with L = 90, 32 and 10 m;
  - the wave amplitude is multiplied by max(1 + 0.3·sum, 0.1).

  These are the cat's paws that run across a lake.
- *Slicks* (`src/ocean/spectrum.ts:19-22, 121-123`). A surface film damps waves shorter than about 20 cm by
  1 + film·(k/33)². Wind tears the film between 4.5 and 9 m/s.
- *Cox and Munk* (`spectrum.ts:57-61`). The mean square slope is 0.003 + 0.00512·U clean (0.00316·U along the wind,
  0.003 + 0.00192·U across), or 0.008 + 0.00156·U slick. Swash solves for its capillary level so the total always
  matches. Glitter width and horizon brightness therefore follow the wind.

**Krator.**
- `vary_k` gives still, isotropic 80 m patches (`water_still.gdshader:46-51`). The breakup envelope
  (`lib/water_breakup.gdshaderinc`) is also still.
- `waves_gain` is one number per material.
- `ws_glint_rough` adds a fixed .028 by distance plus a Toksvig term (`lib/water_sierra.gdshaderinc:126-129`).

Nothing ties roughness to the wind speed, and nothing makes calm, glassy lanes.

**Gain.** Medium to high on every lake. Gusts running downwind are the clearest sign of wind on still water, and slicks
give the glassy lanes of a calm morning.

**Cost and risk.** About 3 noise evaluations per water pixel: +0.02-0.05 ms with water on half of a 1080p frame.
- A wind-rotated noise can't be periodic in `v_p`'s 512 m tile. Key it to `local xz + k_world_origin`
  (`lib/weather.gdshaderinc:24`, the origin mod 4096 m) so it pops only when the origin wraps, once per 4 km.
- Godot can't read the sky twice in one spatial shader, so Swash's two-direction sky lookup (`ocean.wgsl:281-338`) is
  not part of this.

**Effort.** One day. Add four uniforms to `water_sierra`, each 0 by default: `gust_k` scales `waves_gain` locally;
`slick_k` damps the 6.4 m band and lowers the glint roughness; `cm_k` sets α² from 2·max(σ²_CoxMunk(U) − σ²_baked, 0);
and `depth_k` (W3).

### W2. Tiled lake waves: random offsets that keep the variance

**Swash** (`ocean.wgsl:34-71`).
- Each FFT tile is read on a triangle grid of cells about 1/1.31 of the tile, each cell offsetting the tile by a pcg2d
  hash.
- The weights are max(barycentric − 0.22, 0) divided by their **length**, not their sum. The sum then has the variance
  of a single read, which is exact for a Gaussian field. On average that is two reads per point.
- The finest tile is skipped. Tiles have odd sizes (61.7, 10.13, 1.637 m) and are turned by 0.37, −0.61 and 1.12 rad
  (`WindWaves.ts:67-72`), so their grids never line up.

**Krator.** `ws_wave_slope` reads a 32 m and a 6.4 m tile (an exact 5:1 ratio), aligned with the axes
(`lib/water_sierra.gdshaderinc:152-177`), chosen to divide the 64 m rebase. Across a big lake the 32 m lattice repeats,
and from a hill the glints line up in rows. That is the complaint `vary_k` was added for on the old cosine ripple.

**Gain.** Medium: big lakes seen from above stop repeating.

**Cost and risk.** On the 32 m band only, +4 to +8 taps of a small array: about +0.05-0.1 ms.
- The lattice must survive rebases. Hash cells of `local + k_world_origin`, and use **square** cells of 4096/168 =
  24.4 m, which tile the 4096 m wrap. Swash's triangle lattice can't, because its skew is irrational.
- Weigh the four corners bilinearly, minus a floor, and normalise by length.
- The Jacobian caustics must read the Hessian with the same offsets, or they slide against the waves.

**Effort.** Half a day to a day, in `water_sierra` beside W1.

### W3. Waves that feel the bottom, band by band

**Swash** (`ocean.wgsl:222-233`, `spectrum.ts:50-54`). Each band's amplitude takes three factors:
- the square root of Kitaigorodskii's limit, with w = sqrt(kd·tanh kd): 0.5w² below 1, and 1 − 0.5(2 − w)² up to 2;
- a glassy sheet below a hand's depth: × (1 − exp(−d/0.08));
- foam smothering ripples: × exp(−foam·sqrt(k/27)).

**Krator.**
- The lake's baked bands ignore depth.
- `wtr_damp` calms every trochoid alike (`lib/water.gdshaderinc:121-126`).

**Gain.** Low to medium. At 0.5 m of water the 32 m band (peak 4.6 m, k = 1.37) keeps 0.45 of its amplitude, while the
6.4 m band keeps 0.99. Shallows show fine chop without the long pattern, which suits the clear look's view of the bed.

**Cost.** A tanh and a sqrt per band, only where `shore` already has `depth_v`: ≈0.

**Effort.** An hour, inside W1. On the sea it is a factor per trochoid from `wtr_a[i].w`. Those have JS twins, so that
half waits for W7.

### W4. Reflections: what Swash adds and what to leave

- **The SSR hit rule** (`src/render/common.wgsl:89-154`). Swash counts a place behind the depth buffer as a hit only in
  two cases:
  - the ray entered a surface within a thin layer: 0.1 + 0.02·w + 2|dw|·step, after 5 halvings;
  - the place is inside solid land, from a height map of the ground and crowns (`FarMap`, `canopy`).

  Its notes say a generous layer stretches crowns down the water, and a thin layer alone lets sky through a wood.
  Krator accepts anything up to max(1.2 m, 2.5 steps) behind (`water_sierra.gdshaderinc:80`).

  **Later**, and only if the A/B shots show smeared crowns. It needs a camera-centred height and canopy texture (say
  512² over 2 km) that Krator does not keep yet. 1-2 days.
- **Skip** the two-direction masked sky lookup (see W1), the guard band beyond the screen (Godot has no hook for it),
  and the exact Fresnel (already ported from Sierra).

### W5. Wet ground that darkens and warms the way wet sand does

**Swash** (`src/shaders/sand.wgsl:557-573`). Water in the pores lengthens the light's path between scatterings, so
more of it is absorbed. With Hapke's reflectance: g = (1 − A)/(1 + A), w = (1 − g²)^path, h = sqrt(1 − w), and
A_wet = (1 − h)/(1 + h). The path is 1 dry, 1.8 damp and 3.5 saturated (`sand.wgsl:868`).
- Moisture comes in steps: damp = smoothstep(0.10, 0.30, m) and soaked = smoothstep(0.72, 1, m), with fronts roughened
  by ±0.10 noise (`sand.wgsl:678-698`).
- Wet sand's GGX α falls to 0.30, about 0.55 in Godot roughness, and a sky mirror term is added by wetness
  (`sand.wgsl:878-886, 950-966`).
- Targets (`look-targets.md` §3.1): damp/dry 0.72 and saturated/dry 0.50. Red/blue rises from 2.1-2.4 (dry) to
  2.5-3.6 (damp) and 3.9-5.5 (saturated), so wet sand is more orange, not only darker.

**Krator.** `alb = mix(alb, alb * wet_tint, wet * 0.85)`, with wet_tint (0.55, 0.60, 0.42)
(`esper/es_ground.gdshader:23, 900`).
- At full wet that multiplies every ground by (0.62, 0.66, 0.51), a green cast chosen for Esper's silt.
- Roughness falls by wet·0.25 (`:1011`).
- The wet field is baked per vertex in `v_c.r` (`krator/eh_region_ground.gd:1882`).

**Gain.** Medium on wet sand, shingle and bare soil: lake margins, river bars and rain. Darkening the dark channels most
shifts the hue by itself, with no tint per biome. Albedo (0.42, 0.30, 0.17) keeps 0.66 of its luminance damp and 0.33
saturated, and its red/blue goes 2.5 to 3.7 to 8.2. That last step overshoots the photographs, and the gloss term brings
some light back. Tune the two path lengths to Swash's 0.72 and 0.50 rather than copying 1.8 and 3.5.

**Cost.** A vec3 pow and two sqrts on wet pixels: ≈0.

**Risk.** Keep `wet_tint` on meadow and moss. Weight the new term by the sand and rock share, behind `wet_hapke_k = 0`.

**Effort.** Half a day plus shots at a lake margin and in rain.

### W6. A lapping rim on lake shores: run-up, a draining film, drying

**Swash.**
- *Timing, measured on video* (`look-targets.md` §4):
  - the run-up is ballistic, v = sqrt(2as), with a = 0.6 m/s² on a 1:16 slope (up to 1.4 among stones);
  - it pauses 0.4-0.7 s;
  - a mirror film lasts 2.4 s, and its edge retreats at 0.2-0.45 m/s, tearing into patches within 1-1.5 s;
  - the damp darkening then fades with **τ = 2.4 s** and is gone 5.8 s after the crest.
- *Tearing* (`sand.wgsl:386-436`). A creeping noise, rank-equalised so coverage equals the film fraction, is compared
  with gloss·1.10 − 0.05 − relief·26, so water lingers in the lows. The rim is 4.8 mm. A soaked margin outside each
  patch (roughness 0.30, `:969-977`) draws a bright outline toward the sun. The film is a mirror: roughness 0.12,
  Schlick from 0.02, the sand under it at 0.80 (`:983-991`).

**Krator.**
- The lake's foam line laps with `sin(atm_wave_t·0.55 + noise·5)` (`water_still.gdshader:186`), on the water side only.
  The bank above the level never gets wet.
- On the sea, `wtr_wet_ground` (sine run-up of 1.1 m, a 40 m band; `lib/water.gdshaderinc:155-162`) is called by no
  Godot ground shader. Only its JS twin draws it.

**Gain.** Medium to high at every lake shore, where the eye goes. A glossy, dark fringe a few centimetres wide,
re-wetted each lap and fading over seconds, makes even a calm lake read as moving.

**Cost.** ≈+0.01-0.02 ms: a few ops and one noise tap on ground pixels within a few cm of a level.

**How, in a streamed world.** The ground needs its height above the nearest lake level.
- `eh_region_ground` already finds that level for its shore band (`_fit_wet`) and writes
  `Color(wet, sand, ring_k, 1.0)`, whose alpha is unused.
- Write r = clamp((y − level)/0.5, 0, 1) there. It is relative to the level, so rebases don't touch it.
- In `es_ground`: the lap height H(t) rises as 1 − (1 − t/T)², holds, then falls. The film covers where r < H, torn by
  the rank noise. Damp is exp(−(t − t_last)/τ), where t_last comes in closed form from the parabola. Feed it into W5's
  path: 3.5 under the film, falling to 1.8.
- Scale for lakes: 3-8 cm, a 3-5 s cycle. Phase it from `atm_wave_t` and the same noise as `water_still`'s line, so the
  rim and the foam line move together.

**Risk.** Check that no sibling ground shader (`xa_region_ground`, the rings) already reads `v_c.a`. Rivers, with
their sloped level, are left out at first.

**Effort.** Two days: the bake channel, the shader, the A/B shots.

### W7. Surf on the sea: two crossing swells, ballistic swash

**Swash** (`docs/notes/ocean-scales.md:102-110`, measured in `look-targets.md` §7.2).
- The swell is 90 % groundswell plus a younger swell at 1.15 times its frequency, crossing at 45°.
- Where crests meet, one stands about a third higher, arrives earlier and breaks first. The pattern repeats about every
  40 m along the shore and moves at about 1 m/s.
- Measured: along 30 m the crest arrivals vary 4 times more than with one swell (0.45 s against 0.11 s), and the heights
  3 times more (CV 0.12-0.16). The look target: breaking starts on one section and runs along the crest at about
  10 m/s.

**Krator.**
- `wtr_surf` is one sine of the shore distance: 26 m, 0.11 Hz, skew 0.32 (`lib/water.gdshaderinc:135-154`). Every
  breaker lands at once along the coast.
- `wtr_wet_ground` exists but is not wired (W6).

**Gain.** Medium at sea coasts: the surf stops looking mechanical, and the beach gets wet.

**How.** Take the along-shore coordinate s from the shore-distance gradient turned 90°; `wtr_surf_slope` already
differences that channel. Then multiply the amplitude by 1 + 0.3·cos(2π·s/40 − Δω·t), with a beat period of about 44 s,
and shift the phase with it so the high sections arrive first. It is rebase-safe because s comes from the bake. Make
the run-up ballistic with W6's timing, and wire `wtr_wet_ground` into the sea station's ground shader.

Also drive the whitecap threshold `wtr_foam_j` so the cover follows Monahan's curve (W10), rather than staying at
0.3-0.5 at every wind. Swash's ripple modulation fits here too (`water.wgsl:24-33`): ripples 1 + 5·clamp(rising, ±0.1)
stronger on a swell's forward face, which is what lets swell lines read from the beach.

**Cost.** ≈0.

**Effort.** 2-3 days, because `lib/water.gdshaderinc` has twins, KWater (`krator/water.gd`) and core/water
`21-core-water-shore.js`, which its tests compare.

### W8. Foam that lets the water through, at the right brightness

**Swash.**
- *Albedo* (`src/shaders/foam.wgsl:987-1027`). Fine foam is (0.66, 0.655, 0.645), calibrated so flat closed foam is
  1.3-1.7 times lit dry sand: "a foam layer on water is no deep snow".
- *Terminator.* Soft and faintly warm: 0.5·(nl + sqrt(nl² + (0.024, 0.018, 0.013))).
- *Translucency* (`foam.wgsl:210-217`). Thin foam follows the two-flux law, τ/(1 + τ) with τ = 3.2·max(T − 0.25, 0),
  capped at 1.2τ/(1 + τ). A single layer of bubbles still lets the water show.
- *Thresholds that mean area* (`src/render/foam/foamBake.wgsl:1-10`). The lace texture is rank-equalised at bake time
  (histogram, then CDF), so a coverage of 0.4 covers 40 % of the area.
- *Thickness* (`foam.wgsl:155-166`). T = mean(D) − spread(D)·G, with mean = 1.25·amount − 0.12 and spread =
  0.28 + 0.32·amount. More foam raises both the mean and the variation, so a rich raft keeps thin windows.

**Krator.**
- Foam is an albedo mix toward (0.74, 0.79, 0.80) on lakes (`water_still.gdshader:196`) and (0.86, 0.90, 0.92) on rivers
  (`water_flow.gdshader:168, 203`): up to 1.4 times Swash's.
- Its thresholds are smoothsteps on value noise, whose coverage is not its threshold.
- The new lace bake (`tools/bake_foam_lace.py`, Sierra #9) now rank-equalises its channels, and water_flow's lace branch
  takes the lace as a cover (a threshold is an area, capped at 0.92 so a pillow keeps holes) with a soft edge and an
  opacity that grows with the amount, and Swash's 0.66 albedo (2026-12-22, branch `claude/sierra-4-9-1222`). Two of
  Swash's laws failed on Krator's foam amount, which is not Swash's: its thickness T = mean − spread·G left a bank's
  foam a few flecks and a rock's pillow a hard white blot, and the two-flux opacity 1.2T/(1 + T) on the cover left the
  rapids' soft streaks and the river's bank all but bare. Lakes' foam (`water_still`) is unchanged.
- The 12-15 hand-over called the Sitar Drai's foam "white and blotchy".

**Gain.** Medium on rivers and rapids: brightness and translucency are most of "white and blotchy".

**Cost.** ≈0.

**Risk.** The calibration assumes Swash's exposure and AgX; compare with Krator's lit sand in the same shot.

**Effort.** A day, **folded into Sierra #9**. Rank-equalise the lace in the bake, then use `fo` as the density D,
T = 1.25D − 0.12 − spread·G, opacity smoothstep(0.25, 0.95, T), whiteness from the two-flux term, and albedo about 0.66.

Swash's full bubble foam (rafts, domes, strain, glitter; about 1,000 lines) is for a camera 1.5 m from the swash.
Skip it.

### W9. Underwater: one medium in closed form, seen from both sides

**Swash** (`src/render/underwater/optics.wgsl:58-139`).
- The sun under water is refracted, and its beam carries (1 − Fresnel)·sun.y/below.y. The sky carries 0.934 of the sky
  light.
- Downwelling light fades with absorb + 0.35·scatter, because forward scatter is not lost: along the refracted sun's
  secant for the sun, and ×1.25 for the sky.
- The phase has three Henyey-Greenstein lobes: 0.66·HG(0.22), which carries the water's colour, plus a grey glow round
  the sun, 0.26·HG(0.74) + 0.14·HG(0.93). The sky's phase is (0.35 + 1.95s²)/4π with s = (1 + up)/2, so water is
  brightest looking up.
- The bed lights the water from below.
- `under_haze` integrates the in-scatter between the eye and a point in closed form, with a rate that depends on the
  ray's dir.y. The water darkens looking down and with depth.
- The same integral shades the water seen from above (`water.wgsl:264-284`).

Coefficients per metre (`underwater/optics.ts:24-31`), fitted to bed colours at 2, 4, 8 and 18 m:

| Preset | Absorption (r, g, b) | Scattering (r, g, b) |
|---|---|---|
| lagoon | 0.204, 0.032, 0.054 | 0.0056, 0.0155, 0.115 |
| atlantic | 0.228, 0.042, 0.075 | 0.010, 0.026, 0.115 |
| emerald | 0.215, 0.030, 0.085 | 0.010, 0.028, 0.085 |

A clarity from 0 to 1 adds grey silt (scattering 0.57-0.63, absorption 0.05-0.12) below 0.7 and removes fine particles
above it. Visibility = ln 50/(a_g + b_g), 82 m for the lagoon at 0.7.

**Krator** (`krator/underwater_fx.gd:163-173`).
- Beer-Lambert transmittance with a tint, plus a scatter colour times 1 − exp(−fog_rate·d), blended by `up_glow`. The
  two halves have unrelated constants.
- The coefficients come from `secchi_m` through a heuristic (`:226-236`).
- No sun glow and no change with depth.
- Not yet wired into the open world (Sierra W8).

**Gain.** Medium while swimming: darker with depth, brighter looking up, a glow toward the sun.

**Cost.** About 60 ALU ops per pixel, only while submerged and replacing what is there: ≈0 net.

**Effort.** Half a day to a day: port `under_medium`, `under_haze` and the three-lobe phase into the existing quad,
fed with `atm_sun_dir` and the sun and sky colours, and map each basin's `sigma_abs` and `secchi_m` through the clarity
rule. Do it with the `xanadu_open` wiring.

**Later.** Shafts (`underwater/medium.wgsl:128-210`). Only the deviation from the closed form is marched: 14
exponential steps at half resolution through a caustic light map sheared along the sun, then a depth-aware upsample.
About 0.2-0.4 ms while submerged; `ws_caustic` could stand in for the light map. Skip the lens drops and film
(`Lens.ts`, 320 drops).

### W10. Spray, caustics, spectrum: smaller notes

- **Drop phase table** (`src/render/spray/optics.ts:12-50`). A 512 x 1 table from geometric optics: RGB refractive
  indices 1.3312 / 1.3340 / 1.3395, rays p = 0..3 with Fresnel, a 1.6° blur, +0.006 of side light. Mist blazes against
  the sun and is faint from the side. White water is a diffuse ball: (2/3)(sin a + (π − a)cos a)/π + 0.30
  (`spray/light.wgsl:21-26`). Krator's `water_fall` and `water_plunge` mix flatly toward white. **Later**, half a day:
  write our own Python bake into a 512 px PNG and multiply the fall curtain by it. Low to medium gain against a low sun.
- **Caustics.** Swash rasterises a refracted grid onto the bed in a 26 m window (`src/render/Caustics.ts`). Krator's
  per-pixel Jacobian (`ws_caustic`) gives the look with no extra pass, so Krator is level or ahead here. Skip.
- **Self-shadowed water** (`water.wgsl:99-112`, a 7-step march toward the sun). Skip: Krator's surf is too low for it
  to show at the distances the sea is seen.
- **For the FFT add-on, if adopted** (`spectrum.ts`, `WindWaves.ts`): Elfouhaily's spectrum with the capillary range
  solved to Cox and Munk; odd, turned tiles with the W2 blend; typical fetch = clamp(2500·(U/4.5)^3.3, 300 m, 200 km);
  Monahan whitecap cover, total 3.84e-6·U^3.41 and active 2.98e-7·U^4.04; foam that lives 3.85 s in salt water; and
  per-band depth and foam damping (W3).

### W11. What does not fit: the solvers

- **The swash and surf solvers** (`src/sim/water.wgsl`, `surf.wgsl`). Stelling and Duinmeijer shallow water on a fixed
  72 m square at 3.5-9.4 cm, plus a roller model: about 0.5-0.7 ms on a 5090 and about 0.5 GB at 2048². A patch that
  follows the player would be the same machine as KTrails (Sierra W7); do them together, if ever.
- **The sea field** (`docs/notes/sea-field.md`). A mild-slope steady state: 256² cells x 12 components, 0.028 ms per
  iteration, 2250-5000 iterations to settle, solved for one island's floor and re-solved per tide. It is lab-only even in
  Swash. Skip.

## Ranked shortlist

Each port is our own Godot code, credited where formulas or constants are taken, and behind a zero default until shots
approve it.

| # | What | Krator files | Gain | Est. GPU | Effort |
|---|---|---|---|---|---|
| 1 | **Wind on lakes** (W1 + W3): gusts drifting downwind, slick lanes, Cox–Munk roughness from the wind, bands that feel the bottom | `shaders/lib/water_sierra.gdshaderinc`, `water_still.gdshader`, `KWaterBake.sierra_material` | Medium-high, every lake | +0.02-0.05 ms | 1-1.5 d |
| 2 | **Wet shores** (W5 + W6): Hapke albedo for wet mineral ground, then a lapping rim with a tearing film and τ = 2.4 s drying, from a baked height above the lake in `v_c.a` | `esper/es_ground.gdshader`, `krator/eh_region_ground.gd` (and channel siblings), `water_still` for the shared phase | High at shores, medium in rain | ≈+0.02 ms | 0.5 d + 2 d |
| 3 | **De-tiled lake waves** (W2): variance-preserving random offsets on the 32 m band, square 24.4 m cells keyed on `k_world_origin`, caustics read the same way | `shaders/lib/water_sierra.gdshaderinc` | Medium on big lakes from above | +0.05-0.1 ms | 0.5-1 d |
| 4 | **Underwater medium** (W9): closed-form haze with the refracted sun, a three-lobe phase, the sky brightest above, clarity presets | `krator/underwater_fx.gd` (+ `xanadu_open.gd` wiring) | Medium while swimming | ≈0 net, submerged only | 0.5-1 d |
| 5 | **Foam brightness and translucency** (W8): albedo about 0.66, two-flux thin foam, a soft warm terminator, a rank-equalised lace; folded into Sierra #9 | `water_flow.gdshader`, `water_still.gdshader`, `tools/bake_foam_lace.py` | Medium on rivers | ≈0 | 1 d |
| 6 | **Sea surf that varies** (W7): crossing-swell beats along the shore, ballistic swash, `wtr_wet_ground` wired, Monahan whitecaps | `shaders/lib/water.gdshaderinc`, `krator/water.gd`, core/water twin, the sea station's ground shader | Medium at sea coasts | ≈0 | 2-3 d (twins) |

**Later:** the SSR solid-land rule (W4), underwater shafts (W9), and the drop phase table for falls (W10).

**Skip:** the solvers and the sea field (W11), Swash's bubble foam, the two-direction sky, rasterised caustics, the
guard band, and the self-shadow.

**Suggested order:** do 1 and 3 together, since they share an include and one set of lake A/B shots. Then 2 (shots at
a lake margin in sun and rain), then 5 with Sierra #9, and 4 when `underwater_fx` is wired into the open world. Measure
each on the RTX lane against the same frames with the switch off, as the Sierra A/B did.

## Adaptive resolution, for the governor being built now

**Where it lives.** `src/app/resolution.ts` (constants :43-70, decision :176-262), `src/app/pacer.ts` (the frame
cap), `App.ts:243, 300-304, 455-479` (feeding it and applying the factor), and `lab/resolution/check.ts` (a test bench
on synthetic frame times).

**Windows and medians, not an average.**
- A window is at least 24 frames **and** at least 500 ms. Frames over 250 ms are hitches and are dropped.
- GPU time comes raw, one sample per frame as its timestamps arrive, never smoothed. An outlier stays one sample in a
  median.
- After every change one window is skipped (`hold = 1`), because it straddles both resolutions.

**The constants.**
- Budget = max(1000/target, display period). Load = median GPU ms / budget.
- Overloaded: load > **0.9**, or frames late (median interval > **1.25** x budget) while load > **0.75**.
- Down: one step after **2** overloaded windows (about 1 s), and the next at once if the window after a step is still
  overloaded.
- Steps keep **3/4 of the pixels** each: **1, 0.866, 0.75**. The floor is 0.75, because "below that the picture softens
  faster than it gains".
- Up: only when the **predicted** load, load x (next/current)², stays below **0.8** for `patience` windows. Treating
  all work as pixel work is pessimistic, so a step up can't tip into a step down.
- Patience starts at **2** windows (6 without timestamps). A step down within **8** windows of a step up doubles it, up
  to **16** (240 blind). A step up that holds halves it.
- Tier caps sit above all this (low 0.6, medium 0.75, high 1.0; `quality.ts:57-63`), times a user setting of 0.4-1.

**GPU-bound against CPU-bound.**
- *With timestamps.* Late frames count only while GPU load exceeds 0.75. Late frames with an idle GPU wait on the main
  thread, and fewer pixels would not help, so no step.
- *Without timestamps* it can only experiment. Each step up is a trial, undone at the first late window, with trials
  growing rarer (patience doubling to 240 windows, 2 min).
- A blind descent must **pay**. If the frames are still late at the floor and come no faster than 0.85 of their
  interval before the descent, it returns to the step it came from. It then blocks descents at that pace for 240
  windows, doubling to 1920 (about 16 min).
- It learns the display rate from even windows (middle half within ±10 %, neither GPU nor CPU busy), snapped to common
  rates within 3 %. A target above the display's rate counts as the display's rate.

**Against Sierra's** ("EMA α .065, pressure +1 above 17.23 ms, −2 below, step down .105 to a floor of .58 at pressure
20, up .0525 after 420 calm frames"):

| | Sierra | Swash |
|---|---|---|
| Signal | EMA of frame time | median GPU time per 0.5 s window, hitches dropped |
| Down | pressure 20 (at least 20 frames) | 2 overloaded windows (about 1 s); the next at once if still overloaded |
| Steps | −0.105 / +0.0525, about 8 levels to 0.58 | 3 levels, each 3/4 of the pixels: 1, 0.866, 0.75 |
| Up | after 420 calm frames (7 s) | predicted load < 0.8 for 2-16 windows, adaptive |
| GPU vs CPU | not distinguished | late with GPU load ≤ 0.75 means CPU-bound: no change |

**What to borrow in Godot 4.7.**
- **The GPU/CPU split, first.** Call `RenderingServer.viewport_set_measure_render_time(rid, true)`, then read
  `viewport_get_measured_render_time_gpu(rid)` and `_cpu(rid)` each frame. They lag a frame or two, like timestamps.
  Krator's open world is often render-CPU-bound (city_block, per the 12-14 perf hand-off). Swash's rule, "late but the
  GPU under 0.75: leave it", stops the governor shrinking the picture for nothing. Sierra's governor would.
- **Few, coarse steps with a hold window.** Each `scaling_3d_scale` change reallocates render buffers, so fewer changes
  mean fewer hitches. Use FSR1 below 1.0; it carries RCAS.
- **Medians with hitches dropped, and the predicted-load gate for climbing.** For the 50 fps gate: budget 20 ms; drop
  above an 18 ms GPU median; climb when load x (1/0.866)² x 20 ms < 16 ms.
- **The display rate.** Skip Swash's learning: `DisplayServer.screen_get_refresh_rate()` and `Engine.max_fps` give it.
- **Swash's test cases**, ported to a headless GDScript test on synthetic times: one 50 ms spike must not step; a
  sustained overload reaches the floor in two steps within 5 s and returns within 5 s; 25 ms of CPU with an idle GPU
  must not step; a borderline load makes at most 6 changes, none in its second minute.

**The sharpening pass, briefly** (`src/render/post/sharpen.wgsl`, `docs/notes/sharpening.md`).
- *Method.* AMD's CAS amplitude, sqrt(min(m, 1 − M)/M), with soft extremes (means of the cross's and the 3x3's
  extremes), drives an unsharp mask on the cross with gain 2.5·s·amp (s defaults to 0.75).
- *Clamp.* The result is clamped to the 3x3 range, except that a lone peak may lead it by s·1.0, which keeps grains
  crisp without halos.
- *Domain.* It works on luminance only, squashed by exposure to sqrt(x/(1 + x)) (close to AgX), so glints don't ring
  and there are no colour fringes.
- *Placement.* After the TAA resolve, bloom and metering, into its own texture, so the history stays unsharpened.
- *Cost.* 0.009 ms at 720p on the 5090; about 0.15 ms at 720p and 0.6 ms at 1440p on a 100 GB/s integrated GPU. At
  75 % the mean |Laplacian| is 1.63 times.
- *For Krator.* It matters little: Krator draws with MSAA, not TAA, and its FSR1 tier already runs RCAS
  (`look.gd:60, 472-474`). Revisit it as a CompositorEffect only with TAA or FSR2, or if the governor's lower steps look
  soft with bilinear upscaling. Then copy the squash, the luma-only rule and the clamp.

## Where to find the source again

Clone `https://github.com/Zicore/swash` at commit `339d120f44c268ef43c3d9b30b94b7cc63fcadc8`; the LFS assets aren't
needed. The read-only scratch copy may be cleared by a reboot. Re-clone into an empty folder outside the repo, and
don't run its scripts. File and line references for each item are in its section above; read
`docs/notes/look-targets.md` first, because it holds the measured targets behind most of them.
