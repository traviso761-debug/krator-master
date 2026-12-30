# `godot/krator/fx/`: effects from godotshaders.com, adapted

Five effects the owner picked (2026-12-15), each as a shader and a small GDScript helper that makes it usable in one call.
Licences and sources: `LICENSES.md` (crack: MIT; ice, fire, lightning: CC0; the aurora is Krator's own, written because
the page's aurora is derived from a non-commercial Shadertoy shader).
Most are now wired into the worlds, each behind a switch (KFxSwitch, x_switch.gd): see **Wired in** below.

| Effect | Shader | Helper | Use |
|---|---|---|---|
| Ground crack | `ground_crack.gdshader` (+ `crack.gdshaderinc`) | `KGroundCrack.spawn` | an ability's impact: cracks run out from the hit, glowing or plain |
| Cracked ground | `ground_crack_overlay.gdshader` | `KGroundCrack.overlay` | a `next_pass` on a terrain material: dry lakebeds, playa, baked mud |
| Parallax ice | `parallax_ice.gdshader` | `KParallaxIce.material`, `.sheet` | frozen water and ice sheets with bubbles and cracks seen inside |
| Raymarched fire | `spatial_fire.gdshader` | `KRayFire.make`, `.preset` | camp fires, braziers, torches, bonfires, a burning cart |
| Lightning | `lightning.gdshader` | `KLightning.strike`, `.beam` | a storm's strike, an ability's bolt, a held beam |
| Aurora | `aurora.gdshaderinc` | `KAurora.apply` | an option on the shared sky (`krator/sky.gd`), night only |
| Weather cover | `weather_cover.gdshader` (+ `weather_shelter.gdshaderinc`) | `KWeatherCover.spawn`, `.build`, `.follow` | what weather leaves on the ground: wet, rain puddles with drop rings, snow, sand, ash, frost |
| Heat haze | `heat_haze.gdshader` | `KHeatHaze.make`, `.over(fire)` | the hot air over a fire bending what is behind it (the desert's whole-screen boil is `shimmer_fx.gd`) |
| Sword slashes | `addons/slash_vfx` (licensed: not in this repo) | `KSlashFx.swing`, `.hit`, `.enchant`, `.trail` | a melee swing's arc by move and element, the mark where it lands, a blade's aura |
| Rain splashes | `rain_splash.gdshader` | `KRainSplash.apply(emitter)` | a crown and droplets where each drop lands, in place of weather_volumes.gd's disc splashes |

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

### Heat haze (`KHeatHaze.make(parent, at, width, height)`, `KHeatHaze.over(fire)`)
A `GPUParticles3D` of 4 soft camera-facing quads (6 over a fire wider than 1.5 m) rising from the top of the flames over
1.4 s; each reads the screen copy behind it through a drifting noise (`KWeatherCover.noise_tex()`), at render priority -1 so
the flames draw over it. `over(fire)` sizes it from a `KRayFire` (its `fx_size` meta) and parents it to the fire.
`strength` (0.012; 0..0.05: how far it bends), `rise` (0.6: the noise's drift). It bends only opaque things behind it
(the screen copy is taken after the opaque pass). The shader is QZVFX Fire Volumetric's (CC0).

### Sword slashes (`KSlashFx.swing(parent, who, move, of)`, `.hit(parent, at, of)`, `.enchant(blade, of, length)`, `.trail(blade, of)`)
The owner's "Sword Slashes & Elemental Weapons VFX" pack. **Its licence allows the game but no redistribution, so it is not
in this repo** (godot/assets/third-party/README.md, "Licensed packs"): it must sit at `godot/addons/slash_vfx`, the path its
own scenes load each other by, as a private repo mounted there or a local copy (git-ignored). Without it `KSlashFx` gives
null and draws nothing (`KSlashFx.present()` is false), and a fight goes on as before. Seventy
effects: ten elements (steel, fire, ice, lightning, water, wind, poison, holy, shadow, arcane), each with a slash, cross,
spin, thrust, flying wave, hit and blade aura, plus a trail for a blade's own animation. `KSlashFx` maps Krator onto it:
`MOVES` takes kcombat_links.gd's moves to an attack and a roll (`slash_left` a cut from the other side, `slash_charged` a
cross, `axe_spin` a spin, the jabs thrusts), and `ELEMENT` takes weapons_data.gd's damage types and kcombat_fx.gd's
statuses to an element (`burning` fire, `shocked` lightning, `toxic` poison; slash, pierce and blunt are steel). `who`
is the attacker (its -Z its front; the cut plays at 1.15 m) or a `Transform3D`. Each call returns the effect node:
`scale`, `color`, `intensity` (fewer particles) and `shake` are its own. `SlashVFX.warm_up([...])` loads the elements in a
loading screen. Krator drew no swing before: a melee hit showed only the struck one's reaction.

### Rain splashes (`KRainSplash.apply(splash_emitter, opts)`)
Turns a splash emitter into crowns: one still particle per landed drop, 8-17 cm, 0.3 s; the shader raises a ragged
crown, spreads it and throws three droplets. `weather_volumes.gd` already lands its rain on a collision heightfield and
throws one splash a drop (a sub-emitter): `KRainSplash.apply(weather_volumes.splash)` is the whole swap. opts and
uniforms: `opacity` (0.4), `glow` (0.15), `core` and `lit` colours; `shown` 0..1 thins the splashes with the rain
(`KRainSplash.set_shown`). The shader takes the cover's shelter uniforms too, but nothing fills them for splashes: the
rain's heightfield already stops drops on roofs, so none land under them. The shader is QZVFX Weather's (CC0).

## Wired in (2026-12-17)

Every hook reads `KFxSwitch.on(name)`: all on by default; `--fx-off=a,b` (or `--fx-off=all`) on the command line, or
`KFxSwitch.set_on(name, false)` from code, turns them back to what was there before. Cost: `tests/fx_wired_perf.gd`
(`--scene=`, `--settle=`, `--measure=`, `--peak`, `--live-demo=` for the party yard; vsync off, GPU time measured),
RTX 5060 Laptop, 1600 x 900, GPU ms p50 with the switch on against `--fx-off=all` (or the one switch).

| Effect | Where it is wired | Switch | Cost |
|---|---|---|---|
| Fire picks (brazier) | `kit_lighting.gd`: a kit's floor hearths and braziers, at most `TOWN_FIRES_MAX` (8) a town, no smoke or light of their own (the kit's lamp lights them); candles, lanterns and temple flames keep their halos | `town_fire` | Skywatch 8.75 vs 8.70 ms (13 fire picks, 8 town fires) |
| Fire picks (bonfire) + heat haze | `skywatch/sw_citadel_builder.gd` `_spawn_bonfire_particles_and_light`: energy >= 5 a bonfire pick and `KHeatHaze`, smaller a brazier pick; the old particles the fallback | `bonfire` | in the Skywatch figure (1 haze) |
| Rain splashes | `weather_volumes.gd`: `KRainSplash.apply` on the splash emitter, its share following the rain | `rain_splash` | SW Bay storm 9.18 vs 9.30 ms (inside noise) |
| Weather cover | `weather_volumes.gd` `_cover_step`: snow, ash, sand, rain or wet by the volume's amounts, 60 x 60 m round the camera; off on tier "low" | `weather_cover` | glacier night snow: +0.35 ms (5.15 on vs 4.80 with cover off) |
| Lightning | `weather_volumes.gd` `strike_at`: `KLightning.strike` replaces the old bolt mesh | `lightning` | per strike only (0.2 s); not seen in a timed window |
| Aurora | `sky.gd` `aurora` (survives the half-res cloud swap), set by `weather_control.gd` `_aurora_sync` for cold or frozen climates | `aurora` | glacier night: +0.34 ms (5.15 vs 4.81 with aurora off) |
| Cracked ground (playa) | `esper/es_ground.gd` `_crust_cracks`: an overlay pass where the bake's crust is (vertex colour 1 - alpha, `mask_vertex_crust`), in the crust's height band, on the flat | `playa_cracks` | Solta: +0.21 ms (7.93 vs 7.72) |
| Ground crack (impact) | `combat/kcombat_fx.gd` `blast`: a blast with a ground mark; orange for fire, pale blue for frost, black otherwise | `impact_crack` | yard blast: +0.03 ms (1.44 vs 1.41, 1 crack) |
| Status effects | `combat/kcombat_fx.gd` `step`: `KStatusFx.sync(figure, stats)` for every tracked figure | `status_fx` | not measured: the yard's live fight demos reached no contact in the timed runs (open) |
| Ability effects | `party/kparty_combat.gd` `use_tool`: `KStatusFx.ability` on the member a use lands on | `ability_fx` | not measured (as above) |
| Sword slashes | `combat/kcombat_director.gd` `_slash_fx`: weapon links only (not ranged, spell or unarmed), the swing from attacker to defender and a hit on a landed blow | `slash` | not measured (as above); nothing at all without the licensed pack |
| Burning to ash | `fire/kburnable.gd` `_to_ash` (a crater camp tent or shelter once it has slumped to rubble) and `destruct/kdestructible.gd` `_to_ash` (a chunk burnt out, or broken by fire; at most 24 starting at once): the char overlay gives way to `KBurnFx` from 0.72 to 1.0 over 6-7 s, glowing cracks dying to grey ash | `burn` | lab (a slumped hut, with the rest below): see the lab row |
| Dissolve | `party/kparty_combat.gd` the teleporter arm (`"blink"`): its user forms out of the air where it lands, `KDissolve.into(fig, 0.45)` in the arm's colour; nothing else in Krator summons, banishes or teleports yet | `dissolve` | 0.45 s on one figure (lab row) |
| Energy shield | `combat/kcombat_fx.gd` `shield`: the shield arm's bubble is a `KShield`, raised when it is made, lowered when spent and raised as it comes back; it ripples where a blow comes from (the stats' meta `k_threat_from`, set by `kparty_combat._use` for arms and the director's contact for melee) | `shield` | lab row |
| Steam | `hero_station_rig.gd` `_add_steam`: a `KSteamPlume` over the kazan field kitchen, the sulfur-wax cauldron, the fumarole steam kiln and the steam-bending jig, from the top of the mesh named for its vessel | `steam` | lab row |
| (the four above, together) | `tests/fx_wire4_shots.gd`: the four stations, a shield struck twice a second, a figure forming every 2.4 s, a slumped hut going to ash | | 0.98 vs 0.88 ms: +0.10 |
| Muzzle flashes | `combat/kcombat_fx.gd` `muzzle(at, dir, family)`, Binbun's CC0 pack (`godot/addons/binbun_vfx`, `LICENSES.md`): `party/kparty_combat.gd` `_use` before each gun's tracer (the family by the weapon id: pistol, rifle, flintlock, cannon, launcher), `destruct/kdestruct_launcher_arm.gd` and `destruct_yard.gd` at the launcher's mouth; a supporter flare on the flintlock and the cannon; at most `MUZZLE_LIGHTS` (4) flashes lit at once | `muzzle` | 4 guns each firing 4 times a second (16 flashes/s), RTX 1600 x 900: +0.37 ms p50, +0.56 p90 against tracers alone (`tests/water_fx_ports_shots.gd`, 2026-12-21) |
| FFT open sea | `water_import.gd` opts `sea_fft` (`world_import.gd` passes it when `KSeaFFT.present()`): the open surfaces with no extent or 2 km or more across give way to `water_fx/ksea_fft.gd`'s FFT sea at their level, following the camera, its sea state from Atmos's wind, its waves kept on the world at a rebase (`world_stream.gd`); the open KWater's `height()` reads it; the waves damped over the beds' shallows (`KSeaFFT.bake_damp`, Krator's `fft-water/krator/*_shore.gdshader`), whose colour lightens to turquoise with the bed's depth (the hybrid) and whose sea state is the station's own waves; its wake field kept on the world at a rebase too; the shore texture baked when the sea first enters the tree; one FFT sea per level (a second place at a level already held keeps its own water); boats on `watercraft_spline.gd` and Battered Port's ships (`bp_ships.gd`) ride it (`KSeaFFT.float_pose`) and the underwater view reads its waves. **Licensed** (the private submodule's `fft-water/`); rendered runs only (headless keeps the trochoid sea) | `sea_fft` | the opaque FFT sea, Beaufort 4: +0.56 / +0.64 ms p50 against water.gdshader's sea (the golden pond, 0.45 m grid, 240 m across), same run; it fills to the horizon where the pond stops at 120 m. In a station world (batteredisle/cove, at its shore): +0.47 / +0.77 ms against the trochoid sea it replaces |
| Waterfall dressing | `water_import.gd` opts `fall_dress` (`world_import.gd`: falls of 8 m or more): `water_fx/kfall_dress.gd` puts Stylized Waterfall's veil, plumes, boil, mist, rainbow and spray round Krator's curtain (the pack's core curtain hidden), fitted to the fall's lip, drop, reach and plunge disc, hidden beyond 160 m. **Licensed** (the submodule's `stylized-waterfall/`); rendered runs only | `fall_dress` | the core-pass golden fall (25 m drop), dressed against bare: +0.55 / +0.58 ms p50 (p90 +0.70 / +0.56), same run (`tests/water_fx_ports_shots.gd`, 2026-12-21) |
| Parallax ice | **not wired**: frozen water is the exported `water_ice.gdshader`, whose `ice_map` (snow, salt rim, cracks) comes from the data; the parallax ice would replace that look. It wants a merged shader, the owner's call | - | - |

Notes:
- There is no `KCombatStats.sync`; statuses hook into `KCombatFx.step`, which already walks every tracked figure.
- Godstep, Dambasins and the water_import pans draw their own cracks; the playa overlay is Solta's sabkha only.
- door_transition with every switch on: 97.2 fps (GPU 9.2 ms), off 97.6: inside the >= 50 fps gate.
- Skywatch batches its static meshes into MultiMeshes after building: the fire picks join `KFirePicks.GROUP` and the
  batcher skips them (it had freed the flames the fire still drove).
- The slash pack (`addons/slash_vfx`) is licensed and not in this repo (`.gitignore`); `KSlashFx` returns null without it.
## Burning, dissolving, shields and steam (2026-12-17; wired in the same day, rows in "Wired in")

Four MIT shaders from godotshaders.com (`LICENSES.md`), each with a helper, wired where the "Wired in" table says.

| Effect | Shader | Helper | What it does |
|---|---|---|---|
| Burning | `burn.gdshader` (gennai) | `KBurnFx.burn(node, s, {to})`, `KBurnFx.restore(node)` | a char front creeps up every mesh under `node`, browning ahead of it, glowing cracks and embers in the char, grey ash behind; the char falls in (`crumble`) |
| Dissolve | `dissolve.gdshader` (gennai) | `KDissolve.out(node, s)`, `KDissolve.into(node, s)` | every mesh under `node` is eaten away along a direction behind a glowing edge, or forms back |
| Energy shield | `shield.gdshader` (Pixel Dreamer Studio) | `KShield.make(figure, r)`, `.hit(point)`, `.raise()`, `.lower()` | a hex-grid bubble, bright at the rim, rippling where it is struck (four ripples at once) |
| Steam plume | `steam_plume.gdshader` (DIVELUX, ported to 3D) | `KSteamPlume.make(parent, at, w, h)` | steam rising, swaying and puffing off a source; a camera-facing quad, lit by the scene, soft at the ground and at its edges |

Krator's changes: burn and dissolve take the mesh's own albedo colour and texture (`KBurnFx.surface_look`) and its
centre, so a textured, off-centre mesh works; the steam was a full-screen canvas shader and is now a fixed-y billboard,
lit, with a depth fade and a fade at the quad's edges. The shield is unchanged.

Notes:
- Burn and dissolve replace a mesh's `material_override` (its old one kept in meta `k_burn_old`; `KBurnFx.restore`
  puts it back) and use the first surface's look. A figure of several meshes burns each by its own height.
- Burn and dissolve want a mesh with some vertices: the char falls in by moving vertices along the normal.
- The shield is unshaded and additive: it glows at night as by day. Keep it for the Ancients' machines, wards and
  mechs; it is not a natural glow (the no-bioluminescence rule is untouched).

Shots: `fx_lab.tscn` `--fx=burn@<progress>`, `dissolve@<amount>`, `shield`, `steam` (a crate and a stand-in figure, a
heap of stones). Inspected on the RTX at noon and dusk (2026-12-17).

Cost (RTX 5060 Laptop, 1600 x 900, GPU ms p50 with against without, the lab's test ground):

| Effect | With | Without | Cost |
|---|---|---|---|
| Burn (a crate and a figure, mid-burn) | 0.88 | 0.78 | +0.10 |
| Dissolve (a figure, half gone) | 0.84 | 0.78 | +0.06 |
| Shield (1.1 m, rippling) | 0.85 | 0.81 | +0.04 |
| Steam (2.6 m plume) | 0.93 | 0.80 | +0.13 |

Not wired yet, because there is no hook for it in Krator:
- **Burning:** there is no burning of bodies, carts or fences. The wildfire (`KFireFX`) is a grid with no prop nodes,
  and only `KBurnable` (the crater camp) and `KDestructible` (kit buildings) take things down by fire. A thing burning
  while it still stands keeps the char overlay those two already draw; `KBurnFx` comes in when it is done.
- **Dissolve:** nothing summons, banishes or sends a planar visitor home. The teleporter's departure keeps the blink
  flash, because the move is instant and the figure is already gone before a dissolve-out could play.
- **Shield:** the melee guard (`use_guard`, `KCombatBrain.set_stance`) is left alone. Ordinary people guarding should
  not glow, and the AI sets `stance` directly without the signal. Mechs could take the shield arm (`enlist_mech`).
- **Steam:** bathhouses (Esper's hammam, Erewhon's baths) have no source point inside the room, and no kit marks a pot
  on a hearth. The regional steam vents (Godshearth, Korona, the Twins and others) keep their own particles. A smith's
  quench trough (`hill_talei/ht_arch.gd` `smithy`) is batched geometry and steams only when a blade goes in.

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

Later effects, the same way (`--perf=4`):

| Effect | Where shot | GPU cost | Read |
|---|---|---|---|
| Heat haze over a `camp` fire | test ground, a checkered wall behind | +0.31 ms | the wall bends above the flame, not beside it |
| Rain splash crowns | test ground | ~0 ms | small and faint at 0.4 opacity; only on a ground field emitter (below) |
| Sword slash, `fire` `axe_spin` | test ground; Ancient's Valley | +0.35 ms at its peak | a ring of flame tongues and a burst where it lands; steel reads as white arcs and a spark ring |

**Rain splashes, found in the lab:** a sub-emitter at collision (what `weather_volumes.gd` uses) threw no splashes on a
`GPUParticlesCollisionHeightField3D`, with hide-on-contact or rigid collision. A splash emitter laid flat on the ground
as its own box field (QZVFX's way) works. So `weather_volumes.gd`'s splashes probably never show today (not checked in
that file's own scenes); the crowns want the field emitter.

## Fire candidates (2026-12-15)

Every fire here was shot side by side at hour 19.6 on the test ground (`--seq` rows, `fx_lab.gd`), then each finalist
timed alone (GPU p50 with minus without, RTX 5060, 1600 x 900). `qz@<path>@scale@yaw@quality` puts a QZVFX scene in
the lab (quality 1-4, `ns` no smoke, `nsh` no smoke and no light shadows). QZVFX fires are `QZFireVolumetric` nodes:
`play()`, `stop()`, `set_palette()`, `set_intensity()`, a quality level each; jets are `QZFireVolumetricJet`
(`aim_at`, `fire`, `burst`); explosions `QZRealExplosion` (`play_at`, `free_when_done`).

| Situation | Pick | Cost | Also | Why |
|---|---|---|---|---|
| Candle, lamp | QZ `burning/candle_volumetric` with smoke off (`custom_smoke = false`) | +0.19 ms | the halo (`kinteriors_light`) for distant or many candles: +0.10 ms | a small shaped flame; its smoke is a puff the size of the flame, wrong on a candle. KRayFire at 0.35 is too faint to read |
| Torch, sconce | QZ `burning/torch_volumetric` | +0.14 ms (low quality the same) | the halo past 20 m | a ragged flame with embers and a thin smoke trail |
| Campfire, hearth | QZ `burning/campfire_volumetric`, low quality (3) | +0.19 ms (+0.39 at high) | `brazier_volumetric` for a raised fire (+0.39); KRayFire `camp` (+0.21) where no smoke is wanted | logs, flame and a rising smoke column; the puff fire is a smear beside it |
| Bonfire, pyre | QZ `burning/bonfire_volumetric` | +0.87 ms at scale 2 | KRayFire `bonfire` reads as a ring of flame: burning ground, not a pyre | tall flame with embers and smoke; the dearest single fire, so one or two per view |
| Wildfire | QZ `fire_zone/wall_volumetric` x3 for the burning front, `pillar_volumetric` x3 for a burning tree | +0.22 ms (wall, low) / +0.43 (pillar) | the crater's `KFireFX` wildfire stays for the spread; these are its near-camera dressing | a wide wall of flame with smoke tufts; the puff wildfire is a flat disc of sprites |
| Fire spray (flamethrower, burst pipe) | QZ `flame_jet/flamethrower_volumetric` (aim with `aim_at`) | +0.30 ms | `vent_volumetric` for a gas vent standing up (+0.28) | a long jet that widens and smokes at its end |
| Incendiary explosion | QZ `vehicle/fuel_tank_real` (big: a fireball, shock ring, then a fire column) and `incendiary/napalm_real` or `molotov_real` (thrown: a burst, then burning pools) | +0.17 / +0.12 / +0.13 ms | `KCombatFx` incendiary (+0.41) keeps its damage hooks; its look is the dome and debris | the fuel tank's fire column after 3 s sells it; thermobaric reads as a smoke ball, not fire |

Every pick costs well under a millisecond; the fps gate at door_transition (above) had four KRayFires and lightning.
The QZVFX packs are vendored under `godot/addons/QZVFX/` (CC0). `KFirePicks.place(parent, kind, at, opts)`
(`fire_picks.gd`) puts a pick down at its chosen quality, with the pack's own heat haze off and, for a torch, a post
under it (`{"post": 1.7}`).

**Wired in (the owner, 2026-12-16): the crater camp** (`crater_fire.gd` `_build_camp_fires`): a campfire on the upwind
side of the tent line, a brazier by the smithy, torches on posts at the line's two ends; about +0.7 ms GPU by the lab's
numbers. `--camp-fires=0` leaves them out, `--view=camp-near` and `--view=camp-torch` look at them, `--dusk=1` sets
the sun low. Shots 34-36.

**The wildfire's flames (`krator/fire/kfire_fx.gd`, 2026-12-16).** The tall pale column over the smithy tent was the
wildfire's own: by fire-t 20 the front is in the camp, and one of its tongues, a 7 x 13 m soft additive ellipse 9 m from
the camera, washed out to pale pink against the bright sky. The tongues are now `puff.gdshaderinc` kind 4, drawn mixed:
three narrow licks a quad, torn by noise, a hot core with rising streaks, see-through red tips, a ragged root that wanders along the quad (each quad also sunk by its own share of its height, so feet never line up: the owner, "the bottom of the flame still looks unnaturally linear"). Where they
stand (the owner: "a spreading wall of flame ... and for residual flames, a little more variability"): **the wall**,
seven wide tongues across each cell the fire has just reached, a line across the way it spreads (from its neighbours'
arrival times) that crosses the cell as the fire does, their licks merged into one sheet (`INSTANCE_CUSTOM.w` = 1);
**the residue** behind it, 0 to 4 tongues a cell, clustered round a spot or loose, from small to large, each out at
its own time (by 1.6 x `BURN_S`). Shots 37-39 (`fx-shots-2026-12-16`). Known: up close (9 m), faint pale steps low in the wall where several quads overlap (one MultiMesh, not sorted back to front); from 30 m on they do not show.

## Statuses, hazards and abilities (2026-12-16; wired in 2026-12-17, below)

`KStatusFx` (`status_fx.gd`) maps Krator's own names to QZVFX scenes (CC0, vendored under `godot/addons/QZVFX/`):

    var n := KStatusFx.status_on(figure, "burning", level)      on a body, kept until KStatusFx.off(n)
    KStatusFx.sync(figure, stats)                               every status of a KCombatStats on, off and at its level
    var h := KStatusFx.hazard_at(parent, "gravity", at, radius) a hazard's look, kept
    KStatusFx.ability(parent, "use:tend", who, at)              an ability's moment: plays once and frees itself
    KStatusFx.enchant(weapon, "fire")                           an aura on a held weapon, kept

Only smooth effects: QZVFX's `*_particles` packs (lightning, poison, the ice particles) draw square art pixels and
dither, so they were tried and dropped (shots 40-41); a name not in a table keeps what the game draws now
(KCombatFx's particles, KHazardLook's looks).

| Kind | Krator names | QZVFX scene (palette) | GPU ms |
|---|---|---|---|
| Status, on the body | burning, freezing (and chilled), poisoned (corroding gold, radiation life), shocked (paralysed white, emp blue), phased, stasis (white), tainted, aging | `character_fx` statuses `burning`, `frozen`, `poisoned`, `electrified`, `cursed`, `petrified`; forms `ghost`, `shield_bubble` | 0.01-0.24 |
| Hazard | gravity, phase, time, blizzard | `portal_smooth` `vortex_portal`, `rift_portal`, `wormhole`; `ice_magic` `ice_cyclone` | 0.27-0.34 |
| Ability | use:tend, use:gene_regen, use:purge (white), use:gene_adrenal (red), use:overclock (cyan), use:rally, use:sneak, guard, use:revive, blink_out, blink_in, cast, frost_nova, ice_wall | `character_fx` `heal`, `golden`, `electrified`, `cloak`, `shield_bubble`; `portal_smooth` `materialize_in`, `blink_out`, `blink_in`; `ice_magic` `ice_cast`, `frost_nova`, `ice_wall` (at 0.25: drawn hero-sized) | 0.18-0.54 |

Costs are GPU p50 with minus without, each alone, RTX 5060, 1600 x 900 (frost nova the dearest). Gas, poison pools,
acid, cold and shock fields have no smooth pick yet. The lab: `st@<status>@<level>` (before: KCombatFx's puffs, after:
KStatusFx), `hz@<kind>@<radius>`, `ab@<id>` (`:` written `~`), on a 1.8 m mannequin (the MakeHuman pieces are not in
every checkout). Shots 42-48 (`fx-shots-2026-12-16`). `enchant` is written and not yet shot (no blade in the lab row).
Fixed on the way: `crater_fire.gd` `_build_camp` read a `mesh` that kit protos no longer keep (they keep the arrays); it
takes `KratorMultikitCity._surface_mesh` now and the camp builds (shots 15, 18, 19). Known: the door_transition gate needs `godot/data/xanadu-drawn/` (git-ignored; its bake
must have run, or be linked from a checkout where it has).
