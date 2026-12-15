# `godot/krator/fx/`: effects from godotshaders.com, adapted

Five effects the owner picked (2026-12-15), each as a shader and a small GDScript helper that makes it usable in one call.
Licences and sources: `LICENSES.md` (crack: MIT; ice, fire, lightning: CC0; the aurora is Krator's own, written because
the page's aurora is derived from a non-commercial Shadertoy shader).
**None is wired into a world yet.** That waits for the owner's word on where each goes (proposals at the end).

| Effect | Shader | Helper | Use |
|---|---|---|---|
| Ground crack | `ground_crack.gdshader` (+ `crack.gdshaderinc`) | `KGroundCrack.spawn` | an ability's impact: cracks run out from the hit, glowing or plain |
| Cracked ground | `ground_crack_overlay.gdshader` | `KGroundCrack.overlay` | a `next_pass` on a terrain material: dry lakebeds, playa, baked mud |
| Parallax ice | `parallax_ice.gdshader` | `KParallaxIce.material`, `.sheet` | frozen water and ice sheets with bubbles and cracks seen inside |
| Raymarched fire | `spatial_fire.gdshader` | `KRayFire.make`, `.preset` | camp fires, braziers, torches, bonfires, a burning cart |
| Lightning | `lightning.gdshader` | `KLightning.strike`, `.beam` | a storm's strike, an ability's bolt, a held beam |
| Aurora | `aurora.gdshaderinc` | `KAurora.apply` | an option on the shared sky (`krator/sky.gd`), night only |
| Weather cover | `weather_cover.gdshader` (+ `weather_shelter.gdshaderinc`) | `KWeatherCover.spawn`, `.build`, `.follow` | what weather leaves on the ground: wet, rain puddles with drop rings, snow, sand, ash, frost |

## Parameters

### Ground crack (`KGroundCrack.spawn(parent, at, radius, opts)`)
Shader uniforms (gennai's): `spread` 0..1 (animated by the helper), `scale` slab size (3.5), `width` (0.12), `wobble` (0.4),
`taper` (0.7), `seed`, `crack_color`, `glow_color` (black = plain stone), `glow_energy` (0.9), `shadow` (0.55), `lift`;
Krator's `fade` 0..1. Helper opts: `grow_s` 0.35, `hold_s` 2.5, `fade_s` 1.5, `persist` (a scar: full spread, never freed),
`height` (a `Callable(x, z) -> y`: the plane is draped over the ground as a 24 x 24 grid), and any of the uniforms above
(`glow` and `crack` for the colours). The pattern needs no texture.

### Cracked ground (`KGroundCrack.overlay(terrain_mat, opts)`)
`cell_m` slab size in metres (1.4), `width` (0.07), `wobble`, `fine` second set of cracks (0.5), `seed`; the mask:
`height_min`/`height_max`/`height_fade` (m), `flat_min` (the ground normal's y; 0.93), `patch_m` and `patch_amount`
(patchy cover), `strength`; the look: `crack_color`, `crust_color` + `crust_amount` (a pale salt or mud crust on the slabs),
`shadow`, `lift`. It works in world metres, so it tiles across chunks with no seams, and fades with distance past
60-140 slabs so far ground does not shimmer.

### Parallax ice (`KParallaxIce.material(opts)`)
`over_texture` (surface), `under_texture` (what is inside), `surface_normalmap`: by default the library's `ice.glacier`
albedo, `ice.clear` albedo and `ice.clear` normal (`over_set`, `under_set`, `normal_set` to pick others; procedural noise if
a set is missing). `top_color`, `deep_color`, `depth` (0.1: how deep the under layer seems), `deep_layer` (0.5) and
`deep_ratio` (2.6: a second, deeper layer), `normal_depth`, `roughness`, `metallic`, `specular`, `refractive_index` (0.1),
`uv_m` (metres per tile, 4; 0 = the mesh's UV). Flat meshes only (the parallax assumes the plane's own up).

### Raymarched fire (`KRayFire.make(parent, at, width, height)`)
Presets: `camp` (0.9 x 1.3 m), `brazier`, `torch` (4 steps), `bonfire` (2.4 x 3.6 m), `wildfire` (4.5 x 8 m, no light),
`blue` (a Qadal throat flame). `size(w, h)` rescales the noise with the fire. `intensity` 0..1 (catching, dying; the light
follows). Dari0us's uniforms are all there: `raymarch_steps` (6; 2..24), `sample_jitter`, `potato_mode`, `noise_scale`,
`noise_threshold`, `taper_factor`, `wobble_*`, `sharpness_cutoff`, `emission_strength`, `core_glow_multiplier`,
`color_core`/`mid`/`outer`/`smoke`, `proximity_fade_distance`, `billboard`, `billboard_z_offset`. One `NoiseTexture3D`
(64^3, seamless) is shared by every fire.

### Lightning (`KLightning.strike(parent, from, to, opts)`, `KLightning.beam(...)`)
opts: `width` (m; length / 12), `color`, `restrikes` (3), `life_s` (0.55), `light` (flash energy; 8 for a storm bolt over
60 m), `branches` 0..1, `seed`; a beam: `speed` (1.5: the path crawls), `flicker`. Shader uniforms: `Main_Color`,
`Effect_Color`, `Octave_Count`, `Amp_Start`, `Amp_Coeff`, `Freq_Coeff`, `Speed`, `Y_Size`, `X_Size`, `Emission_Power`,
and Krator's `core`, `flicker`, `seed`, `strike`, `branches`, `axis_billboard`.

### Aurora (`KAurora.apply(sky.mat, opts)`)
`aurora_strength` (1), `aurora_low` (green), `aurora_high` (violet), `aurora_speed`, `aurora_bearing` (radians, 0 = north),
`aurora_offset` (how far off overhead the curtain hangs), `aurora_fold` (folds' size), `aurora_night_only` (1).
It splices `aurora.gdshaderinc` into a copy of the sky material's current shader at run time (`sky.gdshader` or
`sky_half.gdshader`), so the sky stays one source; apply again if `half_res_clouds` changes. Not in the radiance cubemap.
`aurora_layers` (20; 4..32): how many layers each sky pixel adds up. 8 costs a little over half as much (+0.37 against
+0.64 ms on the test ground) and reads softer; QZVFX Skies' aurora (CC0) is a one-sample band, cheaper still and flat.

### Weather cover (`KWeatherCover.spawn(parent, at, size, preset, opts)`)
A box (x, z metres; `reach` (below, above) the node, default (6, 14)) drawn from inside: it reads the depth buffer back
to whatever opaque surface is behind each pixel and lays the cover on it, so terrain, kit buildings and rocks need no
change to their materials (water and glass are skipped: they write no depth). Presets: `wet` (soaked, no standing water),
`rain` (puddles on the flats, drop rings), `snow` (patches, glints, blown drifts), `sand`, `ash`, `frost` (crystals, on
walls too). `build(from, seconds)` and `unbuild(seconds)` grow it and take it away; `follow` carries it with a camera;
`wind` moves blown powder; `set_shelters([AABB...])` keeps it out of up to 8 boxes (rooms, cave mouths, a cart's bed).
Uniforms: `mode`, `coverage`, `min_up` (how level a surface must be), `puddles`, `ripples`, `streaks`, `sparkle`,
`patch_scale`, `col_core`, `col_lit`, `col_deep`. The shader is QZVFX Weather's (CC0); its three textures (noise, rain
cells, frost) are made in `weather_cover.gd`, 256 px each, once. Krator's weathering stack (`shaders/lib/weather.gdshaderinc`,
`k_weather.y`) darkens a wet wall; this adds what lies on the ground.

## Test scene and shots: `fx_lab.tscn`

    python <harness> lock --priority --lane rtx --stall 60 -- <godot> --path godot res://krator/fx/fx_lab.tscn '--' --fx=fire --variant=both --shot=<png>
    ... '--' --scene=res://crater_fire.tscn --fx=fire --variant=both --wait=600 --shot=<png>
    ... '--' --fx=fire --perf=10

See the head of `fx_lab.gd` for every flag. `--seq=fire:both,ice:after,...` with `--shots=<dir>` does several effects in
one lane slot; `--perf=<s>` times each step with the effect, then with it hidden.

## Shots and cost (2026-12-15, RTX 5060 Laptop, 1600 x 900, Forward+, AgX)

The shots are in the session notes folder `fx-shots-2026-12-15/` (git-ignored here: shots are not committed). Costs
are `fx_lab --perf=6`: GPU time p50 with the effect minus without, the same view.

| Effect | Where shot | GPU cost | Read |
|---|---|---|---|
| Ground crack (decal, r 5 m) | test ground; crater drylands sand | +0.09 ms (test), +0.19 ms (crater) | glowing cracks run out cleanly; one edge cell can smear into an orange blob at full spread (taper) |
| Cracked ground (overlay on 6 crater chunks) | crater drylands | ~0 ms (within noise) | reads as dried mud; tiles across chunks; mask by height, slope and patches |
| Parallax ice (sheet, 10 m) | test ground; Ancient's Valley overlook | +0.10 ms (test), ~0 (valley) | clean pale ice; the depth reads only at a low angle; flat meshes only, so a sheet on a slope buries a corner |
| Raymarched fire, `camp` | test ground; crater camp (size 2) | +0.22 ms for the old and new fire together (test) | a single believable flame where the old puff fire is a smear of sprites; small fires are faint by day |
| Fire + lightning at door_transition | Xanadu sphere, `tests/fx_door_perf.gd`, hour 22 | 94.1 fps with 4 fires and a strike every 1.5 s, 112.0 fps without (p50 10.62 vs 8.93 ms; GPU 9.7 vs 8.7 ms) | **passes the >= 50 fps gate** |
| Lightning (strike, 260 m) | test ground; crater | +0.11 ms (test, both bolts), +0.25 ms (crater, both) | a thin branching filament with glow, against the old 15-point ribbon's fat zigzag: the clearest win of the five |
| Aurora | Ancient's Valley overlook, 23:00 | +0.34 ms (valley), +0.9 ms (test ground: a full-screen sky) | rayed green curtains over the skyline; 20 layers per sky pixel, so cost scales with how much sky is on screen |

| Weather cover, 24-32 m box | test ground (all six); crater camp (rain, sand, ash); Ancient's Valley (snow, frost) | +0.39 to +0.55 ms with the box over most of the screen (test); +0.44 (rain), +0.30 (sand) at the crater; within noise in the valley | rain: dark puddles with drop rings on the flats; snow in patches with bare ground between; sand blown in streaks down the wind, on the tent roofs too; frost a milky crystal film; shots 13-20 |
| Aurora, 8 layers | test ground | +0.37 ms (20 layers: +0.64 in the same run) | softer rays; shot 21 |

Tuning done in the lab (each is a default the owner can still move):
- weather cover: the powders' `coverage` (snow 0.6, sand 0.42, ash 0.5; at 0.7 and up the box fills solid), and the fine
  noise read at two scales (one scale printed a repeating pattern every 1.4 m);
- fire: `emission_strength` 12.5 -> 2.6 and `core_glow_multiplier` 16 -> 4 (the page's values blow out to a white blob under AgX);
- ice: `top_color` paler and a new `saturation` (0.5): the overlay blend on the library's ice read as pool-cyan;
- aurora: thin sheets with a hard lower hem and fine rays (the first cut was soft green blobs).

Fixed on the way: `crater_fire.gd` `_build_camp` read a `mesh` that kit protos no longer keep (they keep the arrays); it
takes `KratorMultikitCity._surface_mesh` now and the camp builds (shots 15, 18, 19). Known: the door_transition gate needs `godot/data/xanadu-drawn/` (git-ignored; its bake
must have run, or be linked from a checkout where it has).
