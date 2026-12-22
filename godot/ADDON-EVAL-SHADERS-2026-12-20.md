# Eight shader and VFX packs against Krator's own (2026-12-20)

Read against `claude/merge-1205` at 2c3a1f918. Each zip was extracted with Python (`-I`) into its own empty scratch
folder and read there. Nothing of any pack is in this branch: no code, shader, texture or scene.

**What was run.** The brief asked for GPU costs and shots, so this goes past §49's "never run its scripts" rule. First I
checked every pack `.gd`, `.tscn`, `.tres` and `.cfg` for process, network and file-write calls and for native
binaries. The only hits were `ProjectSettings.save()` in IconicClouds' two editor plugins, which never run outside the
editor, and a `.tres` save in ReactiveSurfaces' editor dock. Then the packs were copied into a scratch Godot project
outside the repo (`bench/`, with its own `project.godot`), and run there.

Krator's counterparts ran in the Krator project from a scratch script outside the repo. They were drawn the way the game
draws them: the golden water sections through `KratorWater.build`, `krator/sky.gd`, and `krator/fx` with `KCombatFx`.
Both sides used the same scene: a beach falling to a 10 m bed, three rocks through the waterline, the same four camera
framings, 1600x900, MSAA 2x as in Krator's `project.godot`. Both ran one after the other under one RTX lane lock.

**How costs were taken.** Every case is flanked by the bare scene (the "base", same camera), measured seconds before it,
over two repetitions. The cost given is case minus base, GPU p50 over 300 frames after 150 warm-up frames, from
`RenderingServer.viewport_get_measured_render_time_gpu`. This laptop drifts 3-4 ms between runs, so compare the deltas
in this file only with each other, never with another day's numbers.

The shots, the raw rows (`raw/*.json`) and the bench scripts are kept outside the repo, in
`C:\Users\travi\AppData\Roaming\Claude\side-session-notes\sweep-2026-12-16\addon-shaders-1220-shots\`. No shot of a pack is committed: three of the packs forbid redistribution.

## Summary

| # | Pack | Licence | Where it could live | Our counterpart | GPU cost (ms, p50) | Verdict |
|---|---|---|---|---|---|---|
| 1 | godot-stylized-water | no-redistribution; wave core is CC BY-NC-SA Shadertoy code | **nowhere** | `water_still` + `shore` (lakes) | +3.90 (Krator lake +0.46) | **Skip** |
| 2 | Seahill VFX Complete 1.0.0 | CC0 | main repo | `krator/fx`, QZVFX, `KCombatFx` | +0.12 (4 spells in flight), spawn spikes | **Ideas only** (spells); world-UI markers could be taken whole |
| 3 | ReactiveSurfaces Full 1.2.0 | proprietary EULA | licensed submodule only | none (grass trample only) | water +0.41, snow +0.16 per 20 m field | **Ideas only**: write our own trail field |
| 4 | Muzzle Flash VFX (Binbun) | CC0 (store page) | main repo | none (tracer + sparks) | +0.27 (4 flashes at 6.7 Hz) | **Take whole** |
| 5 | SupporterExtraTextures (Binbun) | CC0 (same page) | main repo | none | textures only | **Take whole** with #4 (optional) |
| 6 | Godot FFT Water 1.2.2 | proprietary | licensed submodule only | `water.gdshader` sea (+1.34) | +1.52 high, +1.13 medium, +0.63 opaque | **Take whole** for open seas |
| 7 | Stylized Waterfall 1.0.0 | proprietary | licensed submodule only | `water_fall` + `water_plunge` (+0.07) | +0.72 per fall | **Take whole** as a dressing layer on hero falls |
| 8 | IconicClouds 1.2.0 | proprietary | licensed submodule only | `sky.gd` volumes (+0.45) | +5.68 High, +3.46 Medium; p90 +12.7 | **Skip; ideas only** |

**The costs.** Each is the case minus the bare scene around it, averaged over the two repetitions (the per-repetition
values are in `raw/deltas.json` and the text below). The bare scene costs about 0.6 ms in every framing.

- The Krator rows were measured in the same lock hold and the same scene, so the columns can be compared.
- Krator's sea is the golden pond on a 0.45 m grid over 240 x 240 m, about 714k triangles.
- The stylised ocean ran on a 0.5 m grid of the same size. It is fragment-bound: every pixel re-sums 5 octaves 3 times
  for its normal.

## The bench rows

| Case | Base | Case | Delta | Delta p90 | Draws | Primitives |
|---|---|---|---|---|---|---|
| k_sea (Krator open sea) | 0.704 | 2.045 | +1.342 | +1.678 | 18 | 714,456 |
| k_lake_shore (Krator lake, shore + clear look) | 0.738 | 1.195 | +0.457 | +0.601 | 18 | 144,154 |
| k_falls (Krator curtain + plunge) | 0.616 | 0.684 | +0.068 | +0.058 | 21 | 144,552 |
| k_sky_volumes (Krator sky, volumes) | 0.539 | 0.988 | +0.449 | +0.659 | 14 | 144,098 |
| k_sky_layers (Krator sky, layers) | 0.527 | 1.076 | +0.549 | +0.604 | 13 | 144,096 |
| k_spells (KCombatFx, KShield, KRayFire, KLightning, QZVFX frost nova) | 0.615 | 0.848 | +0.233 | +0.356 | 48 | 372,126 |
| k_gunfire (KCombatFx tracer + spark, 4 guns) | 0.626 | 0.625 | -0.000 | +0.010 | 41 | 146,544 |
| p_sw_ocean | 0.720 | 4.618 | +3.899 | +4.480 | 18 | 2,448,144 |
| p_fft_high (transparent, 256², 4 cascades) | 0.757 | 2.272 | +1.515 | +1.741 | 18 | 349,968 |
| p_fft_med (transparent, 256², 3 cascades) | 0.767 | 1.898 | +1.131 | +1.412 | 18 | 260,112 |
| p_fft_opaque (opaque, 256², 4 cascades) | 0.891 | 1.520 | +0.629 | +0.951 | 18 | 349,968 |
| p_reactive_water (20 x 20 m, one interactor) | 0.828 | 1.235 | +0.407 | +0.401 | 18 | 205,202 |
| p_reactive_snow (20 x 20 m, one interactor) | 0.613 | 0.772 | +0.159 | +0.199 | 31 | 539,880 |
| p_falls (mountain_torrent preset, defaults) | 0.627 | 1.347 | +0.720 | +0.813 | 32 | 165,086 |
| p_iconic_high | 0.539 | 6.221 | +5.682 | +12.669 | 12 | 144,084 |
| p_iconic_med | 0.533 | 3.989 | +3.456 | +6.469 | 12 | 144,084 |
| p_seahill (a spell every 0.45 s) | see note | 0.727 | about +0.12 | spikes to 3.7 | 118 | 148,884 |
| p_muzzle (4 flashes every 0.15 s, with lights) | 0.581 | 0.855 | +0.274 | +0.270 | 35 | 233,762 |

**Seahill.** In repetition 2 the base before it hitched (1.875 ms GPU, 4.3 ms CPU), so the mean delta in
`deltas.json` reads -0.52. The honest figure is each repetition against its clean base: +0.12 and +0.13. Its p90 of
3.7 ms in repetition 2 is a spawn spike (a first-use shader compile or a burst of nodes): pre-warm it if it is ever used.

**IconicClouds.** Its p90 is twice its p50. Its own header says the radiance cubemap re-renders whenever its material
or the sun changes, and its autoload writes the globals every frame.

## Shots (RTX, 1600x900, in the shots folder)

- `sea_krator_vs_fft.jpg`: Krator's sea is flat-looking, one saturated blue, and the shore is a hard cut. FFT has real
  broken waves, refraction and contact foam at the shore and rocks. It is darker without fog, which its README asks for.
- `lake_krator_vs_stylized.jpg`: Krator's shore lake already reads well (refracted shallows, a broken foam line, a soft
  edge). The stylised ocean is cartoon cyan with a hard white foam band, the wrong style for Krator.
- `falls_krator_vs_pack.jpg`: Krator's core curtain is a streaked flat sheet with no mist, boil or spray. The pack's has
  a crest, strands, eroded edges, boil and mist. Krator's per-site mist (`ov_cataract`, `sk_water`) was not in this
  scene.
- `sky_krator_vs_iconic.jpg`: Krator's volumes at cover 0.55 are crisp fair-weather cumulus. Iconic at 0.55 drew a grey,
  nearly overcast sky with banding near the horizon.
- `gunfire_krator_vs_muzzle.jpg`, `fx_krator_vs_seahill.jpg`: single frames, so they show little. The muzzle flashes
  are small orange stars at 9 m.
- `sea_krator_vs_reactive.jpg`, `snow_base_vs_reactive.jpg`: **not useful**. The 20 m fields sat partly under the
  bench's bumpy beach, so they show little of the effect. Their costs stand.

## The packs

### 1. godot-stylized-water (no version; Godot 4.6 project)

**What it is.** One ocean shader (`Stylized/ocean.gdshader`, 365 lines) on a dense plane, plus an underwater
post shader, a GDScript twin of the wave height for buoyancy (`buoyancy.gd`, `WaterMath`), a demo island generator and
demo props. The look:
- waves summed in the vertex shader, re-summed at 5 octaves in the fragment shader for the normal;
- refraction through the screen texture, with depth fade and Beer-Lambert absorption;
- caustics projected onto the bed from the depth buffer;
- shore and crest foam made of voronoi FBM with an offset "shadow" copy under it;
- an underwater pass with chromatic aberration.

**Licence: cannot ship, not even in the private submodule.**
- The `LICENSE` names no author or copyright holder. It allows use in projects and forbids any redistribution.
- The wave core is TDM's (Alexander Alekseev's) Shadertoy "Seascape" (Ms2SD1), which is CC BY-NC-SA 3.0: a
  non-commercial, share-alike licence. The evidence: `sea_octave`, `map` with `octave_m = mat2(1.6, 1.2, -1.2, 1.6)`,
  `freq *= 1.9`, `amp *= 0.22`, `choppy = mix(choppy, 1.0, 0.2)`, `uv.x *= 0.75`, and the `SEA_HEIGHT`/`SEA_CHOPPY`/
  `SEA_SPEED`/`SEA_FREQ`/`ITER_GEOMETRY`/`ITER_FRAGMENT` names. Nothing in the zip credits it. As with the aurora
  (`krator/fx/LICENSES.md`), a repackage cannot relicense it.
- The demo props are CC-BY 3.0/4.0 (Poly Pizza, Sketchfab "gogiart") and need credit. The pack says credit is not
  required, which is not true of them.

**Our counterpart.**
- The open sea is `shaders/water.gdshader` + `lib/water.gdshaderinc`: trochoid (Gerstner) waves with a JS twin,
  whitecaps, a baked-bed shallow tint and surf, and Snell's window from below.
- Lakes are `water_still.gdshader`, which with `shore` on already does depth-buffer refraction, Beer-Lambert absorption,
  a broken foam line, soft contact, and (with `clear_look`) caustics and scatter tint.
- The underwater pass is `krator/underwater_fx.gd`.

### 2. Seahill VFX Complete 1.0.0 (27 effects, built 2026-12-04)

**What it is.** A tabletop-RPG spell kit.
- 27 spells: fire bolt, magic missile, healing word, shield of faith, lightning bolt, fireball and others. They are
  composed from about 20 small procedural shaders (ribbons, rays, halos, ground marks, a blast shell, heat haze, a
  lightning stroke) and one 4x4 flipbook WebP per effect.
- Floating damage and heal numbers, a health bridge, rain, a selection ring, a movement-path trail, a travel waypoint,
  a tutorial spotlight and a UI focus ring.
- Its style is soft and stylised (the previews show cartoon dragons). It was smoke-tested on GL Compatibility.

**Licence: CC0 1.0 (`LICENSE.txt`, the full deed).** It can go anywhere, including the main repo and Krator's asset packs.
- The spell names are the SRD's. Names are not protected, and the SRD 5.1 is CC-BY 4.0 in any case.
- The zip does not name the author. The README calls it "a prototype".

**Our counterpart.** Effects are already well covered:
- `krator/fx/`: burn, dissolve, the hex shield with hit ripples, steam, raymarched fire, lightning, heat haze, aurora,
  rain splash, weather cover, ground crack, parallax ice.
- The vendored CC0 QZVFX suites: character_fx, explosion, fire, ice, portal, weapon_status.
- `KCombatFx`: tracers, sparks, blasts with fireballs, beams, bolts, cables and shields.
- What Krator lacks is mostly UI-in-the-world: a selection ring (only Skywatch has one), a path trail, a waypoint, a
  tutorial spotlight, and floating numbers.

### 3. ReactiveSurfaces Full 1.2.0 (ArtJosh)

**What it is.** Flat fields that react to what crosses them, each with a GPU simulation, mesh, particles and an editor
painter:
- water: shallow, medium and deep, plus open-sea waves; it rises and sinks around feet, leaves a foamy wake and splashes;
- ground fog: it behaves as a fluid that is dragged and parted;
- snow: footprints from the real sole, craters, mounds and mountains;
- sand: pushed aside into rims, with walls that slump to the angle of repose.

A `ReactiveReceiver` plus `reactive_sample.gdshaderinc` lets your own water, snow or fog shader read the simulation
(`reactive_wave`, `reactive_tilt`, `reactive_wake`, `reactive_snow`, `reactive_fog_clear`).

Limits: each field is a flat plane at one height ("the snow has mounds"). Only `MeshInstance3D`s and collision shapes
disturb it.

**Licence: ArtJosh EULA 1.0, proprietary.**
- It may ship inside an exported game.
- No redistribution in any form. 3c: "An open-source End Product must leave the Assets out of its public source." 3e:
  no use to train or build datasets for AI models.
- So it is private-submodule only. Any Krator shader that `#include`s its sampler, or code derived from it, becomes
  licensed too and would have to leave the main repo with it.

**Our counterpart.** None for any of the four surfaces.
- Grass trampling is the only interaction: `KFlora.TrampleField`, a CPU 64² image over 24 m, read by
  `grass_sward.gdshader`.
- Snow (`lib/ksnow`) and weather cover are static.
- No water ripples or wakes, no footprints, no deformable fog.

### 4. Muzzle Flash VFX (Binbun; zip `MuzzleFlashVFX.zip`, no version in the zip)

**What it is.** 24 muzzle flashes, each a `VFXController` scene that plays an `AnimationPlayer`. They come in four
families (big, muzzle, short, wide), six each. A flash is three `GPUParticles3D` quads (front, side, long), a glow
mesh and an `OmniLight3D`, on two small shaders (`base`, `glow`) with 1024² flash textures.

**Licence: CC0.** The zip has no licence file. Its store page (binbun3d.itch.io/muzzle-flash-vfx, read 2026-12-20)
says: "You're free to use this pack for personal, educational and commercial projects with no attribution required
(CC0)", and the sidebar gives "Creative Commons Zero v1.0 Universal". It is name-your-own-price; the page says "No
generative AI was used". It can go in the main repo.

**Our counterpart.** Krator has guns but no flash:
- `kcombat_arms.gd`: rifle, pistol;
- `weapons_data.gd`: swivel cannon, flintlock sea-pistol, rifle;
- the musketeer avatar;
- the Ancients' launcher, with muzzle and backblast markers but nothing drawn there.

Gunfire is drawn only as a tracer rod and a spark puff (`KCombatFx.tracer`, `spark`).

### 5. SupporterExtraTextures (Binbun)

**What it is.** Four 1024² RGBA lens-flare/star textures (`flare/flare_01..04.png`) and nothing else. The store page
lists the file as "ExtraTexturesForSupporters", unlocked for paying $0.60 or more on the muzzle-flash page.

**Licence: CC0, by the same page.** The listing's licence covers its downloads, and nothing on the page sets a
different term for the supporter file. The zip itself carries no licence text.

**Our counterpart.** None. They would be extra flash or sun-glint sprites.

### 6. Godot FFT Water 1.2.2 (Water Wizard, 2026-12-08)

**What it is.** A full FFT ocean, compute-shader driven.
- Waves: a JONSWAP wind sea plus swell, with TMA shallow-water damping. Four cascades (1031, 263, 67, 17 m) at 64-512²,
  folding crests with whitecap foam calibrated to measured coverage, and Beaufort presets.
- Mesh: a camera-following ring mesh to the horizon, with slope-to-roughness filtering in the distance.
- Shading: opaque and transparent shaders. Subsurface glow on crests is done in a light function. The transparent one
  adds refraction and contact foam.
- CPU queries: height, velocity and normal from GPU read-back. Buoyancy has forces and surface-follow modes.
- Interaction: wakes with Kelvin arms, splashes on an interaction layer, hull cut-outs.
- Extras: spray particles on breaking crests, and an underwater mode (fog, caustics from the real waves, the
  waterline on the lens, Snell's window).
- A fragment-shader FFT fallback for Compatibility and web.
- The README is careful and specific about costs and tiers.

**Licence: Water Wizard Asset Licence 1.0, proprietary.**
- Unlimited games, modification and shipping in builds are allowed, as is "fork it into your own water system".
- Not allowed: redistributing it as a product, "including publishing it, modified or not, to … a public repository".
- So it goes in the private submodule. A Krator shader that includes `fft_water_waves.gdshaderinc` is derived from it
  and goes with it.
- The demo fonts are OFL. They are not in this zip.

**Our counterpart.**
- The open sea is `water.gdshader`: up to 8 trochoids from KWater, mirrored by core/water in JS, which the exporter and
  its tests check against each other. Its whitecaps decay. It has a shore grid with breakers, a bed tint, Snell's
  window, and the far-wave LOD fade. It lacks refraction, depth absorption, SSS, a clipmap mesh, and wakes/interaction.
  It has CPU heights (`KWater.surface_at`, `height_at`), but nothing floats on them.
- Lakes are `water_still` with `shore`.

### 7. Stylized Waterfall 1.0.0 (TinyLanternDev)

**What it is.** A procedural waterfall and plunge pool for one straight drop. The `StylizedWaterfall` node builds:
- a curved crest;
- a curtain on `swf_curtain` (streaks, aeration, strand separation, eroded edges, a backlit tint) with an outer veil;
- falling plumes;
- a boil mound with billows and puffs;
- impact ripples;
- rising mist, a rainbow in the mist, spray and splash arcs.

All five particle systems share one `shader_type particles` shader. `FallsPool` is the pool (caustics, shore foam,
depth). `swf_wet_rock` is a stratified wet-rock and moss cliff shader. There are three presets and web variants. The
pack's own measurement: about 288 fps at 720p on an RTX 3050 for a showcase with 2 falls and 1,290 particles.

**Licence: proprietary ("© 2026 TinyLanternDev. All rights reserved").**
- With a valid purchase it may be used, modified and shipped inside a game.
- The raw files must not be redistributed or shared as an asset, template or part of another listing.
- So it is private-submodule only.
- The demo's Kenney Nature Kit is CC0. Only the demo uses it, and it is not needed.

**Our counterpart.** The fall is thin:
- `water_fall.gdshader` (43 lines): the parabolic curtain from `KWater.curtain`, falling streaks, whiter toward the
  foot, lip and foot alpha.
- `water_plunge.gdshader` (29 lines): a churn disc with rings.
- Mist comes from `KWater.fall_spray`, the kair FogVolumes, and per-site GPU mist (`ov_cataract`, `sk_water`,
  `kit_fountains`).
- There is no wet rock and no rainbow, and no boil, plumes or veil.
- The curtain is data from core/water (its JS twin), and the dam's cascade (`xa_dam.gd`) drives it.

### 8. IconicClouds 1.2.0 (Francisco Reina)

**What it is.** A complete replacement sky (`iconic_sky.gdshader`, 1,192 lines, `use_half_res_pass` +
`use_quarter_res_pass`), with two autoloads (`IconicCore`, `IconicClouds`) and eleven shader globals. It has:
- a physical atmosphere (Rayleigh, Mie, ozone);
- half-resolution raymarched cumulus fixed to the world, and 2D cirrus;
- an overcast regime above about 0.72 cover;
- stars, up to three moons with phases, shooting stars, lightning lighting the clouds from inside, rainbow, horizon
  haze, and clouds in the radiance map;
- modules for day/night, sun occlusion and a cloud shadow map;
- Low, Medium, High and Ultra presets.

Its base is "Sky++ (sorta)" by Ansol (CC0). The moon map is NASA's (public domain).

**Licence: proprietary.** Use and modify in projects and ship compiled. It must not be redistributed, "on their own,
or as part of another asset, template, tool or library". So it is private-submodule only. The Sky++ base itself is CC0
and can be read freely at its own source.

**Our counterpart.** `krator/sky.gd` + `shaders/sky.gdshader` (`atmos_sky`, `atmos_volclouds`). It is the twin of
core/atmos's JS sky and has:
- a sun, a giant planet and its ring, six moons and a star sphere;
- layered or raymarched volumetric clouds, quarter-res, with a cheap march in the radiance map;
- a temporal history and a front pass (`sky_screen_clouds.gd`);
- analytic cloud shade on the ground (`atmos_cloudshade`, in `klight`), weather cells, storm murk, and the aurora.

## Verdicts in short, and what porting would be (the owner chooses before anything is ported)

**1. godot-stylized-water: skip.**
- Its waves are non-commercial Shadertoy code, so it cannot ship anywhere.
- It costs 8x Krator's shore lake for a style Krator does not use.
- Krator's lake already has every feature it has except the voronoi foam's offset shadow, which is not worth a port.

**2. Seahill: ideas only for the spells; maybe take the world-UI markers whole.**
- Krator's own and QZVFX's CC0 effects already cover fire, lightning, shields, heals and blasts, closer to Krator's
  look.
- What it has that Krator lacks: an enemy selection ring, a movement-path trail, a travel waypoint, a tutorial
  spotlight, and floating damage and heal numbers.
- Being CC0, those five could be vendored whole under `godot/addons/seahill_vfx/` (the effects only: no showcase, no
  `.uid`/`.import`), listed in `krator/fx/LICENSES.md`, and reached through a `KFxSwitch` name. Pre-warm their shaders
  first.

**3. ReactiveSurfaces: ideas only.**
- It fills a real gap: nothing in Krator leaves a trace in snow, sand or mud, or rings and wakes on water.
- But the EULA makes any Krator shader that includes its sampler licensed too, and its fields are flat planes, while
  Krator's ground is a streamed heightfield on a floating origin.
- Proposal: write our own trail field, KTrails. It would be a camera-following render-target simulation, about 64 m at
  0.125 m texels, scrolled on the floating-origin rebase like the cloud history (§49). It would be stamped by the
  walker's feet, NPCs, carts and hooves, and read by `es_ground.gdshader` (snow, sand, mud displacement or normal) and
  by `water_still`/`water.gdshader` (rings and wakes), with a JS twin as core/water has.
- Budget: the pack's own 20 m fields cost 0.16-0.41 ms each.

**4 + 5. Muzzle flash (+ flares): take whole.**
- CC0, the cheapest win here, and Krator has rifles, pistols, a flintlock, a swivel cannon and the launcher with nothing
  at the muzzle.
- Port:
  - vendor `BinbunVFX/muzzle_flash` and `shared/` into `godot/addons/binbun_muzzle/`, without the `.uid`/`.import` files;
  - add a `KCombatFx.muzzle(at, dir, family)` that plays one pooled flash (the four families map to pistol, rifle,
    cannon and launcher backblast), called where `tracer()` is fired;
  - add a `muzzle` name in `fx_switch.gd`;
  - add a row in `krator/fx/LICENSES.md` quoting the store page.
- The OmniLight per flash is most of the 0.27 ms. Cap live flash lights (as `ASH_MAX` caps burns).
- The supporter flares are a free extra for sun glints or a cannon's flash.
- Note: the house rule says bought content goes in the submodule. These are CC0, as the bought QZVFX Vault packs
  already vendored in the main repo are, so the main repo is allowed. Say if you want them in the submodule anyway.

**6. FFT Water: take whole, in the licensed submodule, for open seas only.**
- It is the clear look win at the open sea, and its opaque shader is cheaper than our sea on this bench (+0.63 against
  +1.34). The transparent one is about the same (+1.13 medium, +1.52 high).
- It also brings what Krator lacks: buoyancy for the boats (`lz_canoe`, the ferries), wakes, splashes, spray and an
  underwater view tied to the real waves.
- Lakes and rivers stay on Krator's shaders.
- Port:
  1. Put `addons/fft_water/` in `krator-licensed` at a fixed path, and reach it only through a `KTP`-style presence
     check. Without the submodule, the open sea falls back to today's `water.gdshader`, and tests SKIP.
  2. **Floating origin.** It samples waves at world `xz` and follows the camera. Its cascades (1031/263/67/17 m) never
     line up, so a rebase jumps the sea. Add a world-offset uniform and query offset (a licence-allowed modification,
     kept in the submodule).
  3. Drive the sea state from Krator's weather wind (`atm_wind`, the Beaufort presets) and use the `wave_scale` hook
     for shore damping from the region's shore SDF.
  4. Point KWater's height queries at `FFTWater.get_height` where the submodule is present.
  5. Decide what happens to the JS twin: core/water's trochoid sea stays as the twin and the fallback, and parity tests
     run without the submodule.
- Cost to watch: the read-back (200 floating bodies cost 7 ms of CPU, by its README).

**7. Stylized Waterfall: take whole, in the licensed submodule, as a dressing layer on hero falls.**
- Krator's curtain stays: it is data from core/water and the dam's cascade.
- The pack adds the crest foam, veil, falling plumes, boil, mist, spray and rainbow at the lip and foot, and
  `swf_wet_rock` for the cliff behind.
- Port:
  - a `KFallDress.on(curtain_node)` that reads the curtain's lip width, drop and foot from the KWater record, and places
    a `StylizedWaterfall` with its own curtain off (or its veil only) and a `FallsPool` matched to the plunge disc;
  - presence-checked like #6, falling back to today's look;
  - costs 0.72 ms per fall at the defaults, so only hero falls (the dam's cascade, Oidong's cataract, Skyroost) and
    with a distance cull.
- It assumes a straight drop with its origin at the pool. Arcing falls need its `crest_reach` fitted to KWater's
  parabola.
- The alternative is to write our own mist, boil and rainbow from its ideas, so they ship in the open repo and the JS
  twin. That is cheaper to own, but slower to get a look this good.

**8. IconicClouds: skip; ideas only.**
- It costs 12x Krator's volumes (Medium 7.7x), spikes to 13 ms at p90, would replace the whole sky and its JS twin, and
  looked worse here.
- Ideas worth writing again in `atmos_volclouds`:
  - the light march taken every N view steps and interpolated between them;
  - light steps short near the sample and long far away (no banding at cloud edges);
  - an explicit overcast regime above about 0.72 cover;
  - shooting stars.
- Its base, Sky++ (CC0), can be read at its own source if any of that is wanted.

**Not measured.** The FFT underwater view, buoyancy CPU cost, the waterfall's web variants, Seahill's rain, and any pack
in a streamed open-world scene (city_block or xanadu_open). The bench is a small scene, so a real sky or sea costs more
where more of the screen is water or sky.

## Ported (2026-12-21): the four take-whole packs

The owner chose to port the four take-whole packs: the muzzle flashes, the supporter flares, FFT Water and Stylized
Waterfall. The Seahill markers and our own trail field were not part of that choice and are not done.

| Pack | Where it is | Krator's side | Switch | Cost (RTX, 1600x900, GPU p50, one run, against what Krator draws without it) |
|---|---|---|---|---|
| Muzzle flashes + flares (CC0) | main repo, `godot/addons/binbun_vfx/` | `KCombatFx.muzzle(at, dir, family)`, called by party gunfire and the two launchers | `muzzle` | +0.37 ms for 4 guns firing 4 times a second (p90 +0.56) |
| FFT Water | licensed submodule, `fft-water/` | `krator/water_fx/ksea_fft.gd` (KSeaFFT); `KratorWater.build` opts `sea_fft`; `world_import` passes it | `sea_fft` | +0.56 / +0.64 ms against water.gdshader's sea |
| Stylized Waterfall | licensed submodule, `stylized-waterfall/` | `krator/water_fx/kfall_dress.gd` (KFallDress); opts `fall_dress`; `world_import` dresses falls of 8 m or more | `fall_dress` | +0.55 / +0.58 ms per fall (the core-pass golden fall, 25 m drop), the apron fitted to the plunge disc |

How each works:
- **Muzzle flashes.** A family per weapon id (pistol, rifle, flintlock, cannon, launcher) picks one of the pack's four
  flash shapes and a scale. Each shot takes the next of the shape's six variants. The flintlock and the cannon add a
  supporter flare. At most 4 flashes light their surroundings at once, since the light is most of a flash's cost. The
  pack's scripts lost their global `class_name`s, and its controller is told it is one shot (it loops otherwise).
- **FFT sea.** It takes only open water with no extent, or open water 2 km or more across. The FFT sea fills to the
  horizon at its level, so an inland lake given to it would flood everything below it. Its sea state follows Atmos's
  wind. The open KWater's `height()` reads it.
  - Its cost here is +0.6 ms more than Krator's sea, while the evaluation bench above had the opaque FFT 0.7 ms cheaper.
    The two scenes differ: this one has no seabed, and the FFT fills to the horizon where the test pond stops at 120 m.
    Take the cost as about even, to be settled in a streamed scene.
  - Lakes, rivers, falls and pans stay on Krator's shaders. core/water's trochoid sea stays the JS twin and the
    fallback.
- **Floating origin.** This was the one change made to the pack, and it is marked `KRATOR` in its files.
  - The pack has a `world_origin`, and each cascade's uv gets `fract(origin / tile)` added in the shader include and in
    the readback sampler. That stays exact at any distance.
  - `world_stream.rebase` passes the origin on.
  - Proof: the same world view drawn about two origins 600 m apart, with time frozen, differs by 0.00009 (mean absolute
    difference per channel). The negative case, the view left behind, differs by 0.061. The headless readback check
    agrees to 7 µm.
  - The foam texture's lace takes the same phase (made in 64 bits per uv, 2026-12-21). Still not offset: the wake field
    (the pack's interaction texture) shifts at a rebase.
- **Waterfall dressing.** It is fitted from the KWater record: lip, width, drop over the plunge, reach and frame, with
  the boil and the foam apron sized to the plunge disc. The pack's core curtain is hidden, because the water is
  Krator's curtain. The dressing hides beyond 160 m from the camera.
- **Gating.** `KSeaFFT.present()` and `KFallDress.present()` are false without the submodule, under
  `KRATOR_NO_LICENSED=1`, headless (the FFT cannot run there, and the trochoid twin keeps its heights), or with the
  switch off. In each of those cases the scene is what it was.

Tests:
- `tests/water_fx_ports_test.gd` (headless): 42 checks, all pass. They cover each flash family's frame and scale, the
  light cap, the switch, cleanup, the fall fit on the core-pass golden fall, and the FFT origin patch with its
  negatives.
- `tests/water/core_pass_test.gd` still passes.
- `tests/water_fx_ports_shots.gd` (RTX): the shots, the timing and the rebase difference above.
- `core_pass_shaders.gd`: no SHADER ERROR.
- The shots are in the notes folder (`addon-shaders-1220-shots/ports/`).

### Follow-ups (2026-12-21)

- **Shore damping.** The FFT's waves are damped where KWater damps the trochoid sea, over the shallows and the shore
  band of each open surface's bed.
  - `KSeaFFT.bake_damp` makes a texture of `KWater.damp` over the beds' rect, one texel per bed cell and at most 512.
    It took 45 ms for the golden sea. A whole station world, Battered Isle's cove, built in 1.3 s.
  - Krator's two surface shaders (`fft-water/krator/*_shore.gdshader` in the submodule) read that texture through the
    pack's own `fft_wave_scale` hook, and add a narrow surf where the waves are half damped.
  - `KSeaFFT.height` damps the readback the same way.
  - Rendered on a Beaufort 6 sea: the waves over the shallows are 0.02x the open water's, against 0.67x undamped (NEG).
- **Boats.** `KSeaFFT.float_pose` lifts a hull to the sea and pitches and rolls it from four points at bow, stern and
  the sides.
  - `watercraft_spline.gd` uses it wherever an FFT sea lies at the boat's water level. Elsewhere its own heave is
    unchanged.
  - Rendered: a hull on a Beaufort 6 sea heaves 5.7 m over 8 s and follows the sea at its centre (correlation 1.000).
    A hull at a level with no sea is left exactly as it was.
  - Not hooked: `bp_ships.gd` (Battered Port's flat sea at y 0, which has no FFT sea), and boats posed by
    `ride_cars.gd` along a track.
- **Underwater view.** It now reads the FFT's waves at the camera instead of the flat level, in two places:
  `world_stream.water_height_at` (walk.gd) and the biome testbed's call.
  - The view's own waterline ripple is unchanged. Not looked at in a render.
- **A real world.** `data/biome-testbed/batteredisle/cove/world.json` through `KratorWorld.build` with the add-ons on:
  the FFT sea takes the cove's open water and its damping is baked.
  - Its GPU cost at the shore view, against the trochoid sea it replaces (the same world, the sea hidden and the grids
    shown): +0.47 / +0.77 ms p50 opaque.
  - The pack's see-through surface cost +1.20 / +1.08 ms there, and did not show the shallows either, so coasts stay
    opaque.
  - The FFT also fills the horizon, where the trochoid sea stops at the bed's edge.
- **One level.** `replace_open` takes the widest surface's level and only the open surfaces at that level. A sheet at
  another level keeps Krator's shader, where before every one was hidden under the first one's level.
- **The rough-sea rebase**, Beaufort 8: 0.00006 against 0.068 for the negative.
  - The frozen frames had few whitecaps, so the foam lace's phase rests on the headless check: 2.6e-8 of a tile.

### The coast's look: a hybrid (2026-12-21)

The FFT sea was dark ocean right up to the cove's beach, where Krator's water is turquoise. The owner asked for a hybrid
with the rivers' see-through water, or else for the colour to lighten with depth. Both are now in Krator's two shore
shaders. The pack's include took three more `KRATOR` hooks: the body colour, absorption per channel, and a diffuse share
in `light()`.
- **The colour lightens with depth.** It runs from a light turquoise at the waterline (k_shallow 0.06, 0.30, 0.32
  linear) to Krator's deep colour by 9 m, then gives way to the pack's ocean colour between 9 and 25 m. A station's
  `look.shallow` / `look.deep` override it. The depth comes from the bed (`bake_damp`'s second channel, checked within
  1 µm of `KWater.depth_at`).
  - Krator's own shallow colour (0.025, 0.085, 0.075) stays dark on the FFT. It reads turquoise on Krator's sea mostly
    because that flat, slightly metal surface mirrors the sky at a grazing angle, which the FFT's rougher surface does
    not. Hence the lighter colour.
- **The shallows are lit as plain diffuse water**, the light back off the bed, out to 12 m of depth. The pack lights its
  water only by scatter through the wave crests.
- **See-through with the rivers' optics:** absorption per channel (red first, `water_flow.gdshader`'s sigma) over the
  shelf, in the see-through variant only.
- **The station's own sea state.** The FFT now takes its waves from the surface's record: Hs = sqrt(sum H^2), as a
  fractional Beaufort force from the pack's own table, the swell capped at 0.6 Hs, and the largest wave's direction.
  - The cove is a sheltered 0.33 m (force 2.3), where the pack's default force 4 (1 m) had drowned its reeds.
  - Atmos's wind then leaves a station's sea alone. An explicit `beaufort` or `hs` still wins.
- **Results at the cove's shore view, in one run** (shots `world_four_looks.jpg`: Krator's sea, the pack's colour, the
  hybrid, the see-through hybrid):
  - The near-shore band's brightness: 0.30 for the hybrid against 0.17 for the pack's colour (Krator's water 0.39).
  - The deep foreground stays the pack's colour, within 0.011.
  - GPU, against Krator's sea: pack +0.49 / +0.81 ms, hybrid +0.77 / +0.79 ms, see-through hybrid +1.55 / +1.63 ms.
    The hybrid costs what the plain FFT does, within the laptop's noise.
  - The see-through variant shows nothing more at this grazing view, so coasts stay opaque.
- Not matched: Krator's water reads turquoise all the way out at this view, because it mirrors the sky; the hybrid is
  turquoise only over the shelf. The cove's kelp shows on Krator's sea but not on the FFT's (below).

### Open issues, second pass (2026-12-21)

- **The wake field stays on the world across a rebase.** The pack kept its interaction grid (boat wakes, splashes) in
  scene space, so a floating-origin rebase past its 256 m slid the field off and cleared it.
  - `fft_water.gd` (`_interaction_step`, the submodule) now snaps the grid in world texels: the scene eye plus
    `world_origin`. `k_wake_world := false` restores the pack's own behaviour, for the negative.
  - Rendered: a foam patch from 3.5 s of splashes, a 600 m rebase with the camera moved with it. The frames before and
    after differ by 0.021, against 0.166 with the pack's grid (the patch gone). Shots `wake_trio.jpg`: before, after,
    after with the pack's grid.
- **The underwater view, rendered.** The camera sits 0.35 m under the level in a force 4 sea. With its water height
  from `KSeaFFT.wave_y`, the view is under 51 % of 2520 frames and in air the rest, as the swells pass. On the flat
  level (NEG) it is always under. Shots `under_pair.jpg`: the view under, and in air a moment later. The pack's
  underside draws.
- **Battered Port's ships.** `bp_ships.gd` places each hull and the cutter through `_place_hull`. Where an FFT sea lies
  at its level, the hull rides it via `float_pose`, with a half-length and half-beam from its meshes. Elsewhere it sits
  at y 0 as before.
  - Today there is no FFT sea there. `bp_flora` builds the port's world only to take its flora, then frees it.
  - `bp_ships.gd` passes check-only. `battered_port_test` could not run in this sparse worktree, which lacks
    `data/kits/eternian.glb`: run it after the merge.
  - `ride_cars.gd` boats follow a track on lakes, so they are left alone.
- **The shore bake is paid only by a world that is shown, and is about half as costly.** `replace_open` hands the beds
  to the sea, which bakes on first entering the tree. A world built and freed unshown (bp_flora's) bakes nothing, which
  is checked.
  - Each texel now reads the bed's depth once for both channels.
  - The cove's bake went from 445 ms to 253 ms.
- **One FFT sea per level.** A second world at the same sea level, such as a streamed world's second coastal place,
  stands its sea down on entering the tree. It frees that sea, shows its own open grids again, and leaves its KWaters
  reading their own heights. So two places never run two horizon-wide simulations. Rendered and checked: one sea,
  the second world's grid shown, no KWater on the FFT.
- **Costs in a streamed world: not measurable today.** The only streamed indexes, `world-oidong-highrift` (130 places)
  and `world-pinnacle` (9 places), hold no open sea. The FFT appears only in station worlds (the biome testbed,
  crater_fire, look_lab), where the cove's numbers above apply.
- **The cove's kelp, explained, not fixed.** The "reeds" are the canopy kelp `bt_soundkelp`: 486 instances in four item
  multimeshes (`foliage.gdshader`, opaque, alpha scissor), all visible.
  - Each blade hangs down from a top 0.35 m under the level, some 20 m deep.
  - Krator's translucent surface shows the canopy through the water. The opaque FFT hides it.
  - The see-through hybrid did not show it either at this grazing view, which is still open. Its depth fade
    (`k_clarity`) or the pack's refraction may be why. Either is a shader matter for a later pass.
- **Results, all in one run:**
  - Headless 62/62. Check-only passes for the four touched scripts.
  - Rendered: wake, underwater, world (five checks), hybrid bands. The hybrid costs +0.53 / +0.85 ms p50 / p90 against
    Krator's sea at the cove; the plain FFT +0.62 / +0.87.

Not done:
- `battered_port_test` with the ships hook (the kit is missing in this worktree).
- The kelp under the FFT (above).
- Turquoise out to the horizon: Krator's sea gets it from mirroring the sky.
