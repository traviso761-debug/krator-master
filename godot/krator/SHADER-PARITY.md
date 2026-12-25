# Shader parity: the HTML builds' shaders in the Xanadu open world

The owner, 2026-12-14: "port all html build shaders etc into the open world". This file is the audit: every shader or
`onBeforeCompile`/KHOOK patch on the HTML side that could reach what `xanadu_open.gd` draws (flora, ground, water, sky,
towns), whether the open world has a Godot twin, and what drawing without it does wrong. Branch `claude/shader-parity`.

**2026-12-15:** the HTML pages are retired (the owner); Godot is the only target. A port here aims to look at least as
good as the page, by Godot-native means where they are better, not to copy the page line for line.

**What the open world draws from.** Flora: `xanadu/xa_flora.gd` (extends `ev_flora` < `ov_flora`) reads
`data/xanadu-flora` through `KratorWorld.build`; every material is rebuilt from the export's record by
`KratorBiome._material` (`krator/biome_import.gd:462`): `leaf` on `shaders/foliage.gdshader`, every other biome kind on
`shaders/bark.gdshader` (modes: 1 irid, 2 gloss, 3/4 far, 5 hang), then `_dress_lib` adds PBR bark and the crown extras.
Ground: `krator/xa_region_ground.gd` < `eh_region_ground` < `esper/es_ground.gd` on `esper/es_ground.gdshader` (not
`xanadu_sphere_ground.gdshader`, which only `xanadu_sphere.gd` uses). Water: `water_still`, `water_flow`, `water_fall`.
Sky: `krator/sky.gd` (`atmos_sky`, `atmos_volclouds`). Towns: `KratorMultikitCity` on the library surface
(`library_body.gdshaderinc`) and `window_interior_map`.

**What the Xanadu flora export carries** (`data/xanadu-flora/world.json`, 93 materials, read 2026-12-14): 64 `leaf`
(options `swayA` 59, `axis` 10, nothing else), 14 `bark`, 5 `irid` (`a`, `b`), 10 `standard`; no `hook` (exported
without `vocab`), no alpha-to-coverage. So leaf options that exist on other biome pages (`backlit`, `ground`, `season`,
`spin`, `aN`, the leaf `irid`) are not used by this library: they are listed below as not needed here, not as gaps.

## The gaps, most visible first

| # | HTML effect | HTML source | Open world now | Drawn without it | Plan |
|---|---|---|---|---|---|

None open (2026-12-15): gaps 1 and 3-6 and 8 are in "Ported" below, each on its own branch (`claude/shader-parity-<n>-<name>`); gap 7, cloth flutter, is knowingly deferred (the last table), and gap 2 was dropped by the audit itself.

## Ported (a Godot twin is drawn in the open world)

| HTML effect | HTML source | Godot |
|---|---|---|
| Leaf sway (wind, lean), sway axis and weight | `BIO.foliageHook` (`30-core-foliage.js:295`) | `foliage.gdshader` + `lib/foliage` `fol_sway`, record `sway`/`swayA`/`axis`; anchored crowns by UV2 (`_upgrade_crowns`) |
| Two-sided leaf light | `30-core-foliage.js:359-361` | `foliage.gdshader` `BACKLIGHT` with the back gate (`fol_back_gate`) |
| Far crowns stay full (leaf alpha boosted with distance) | `diffuseColor.a *= 1+clamp(vFlD/650,0,1.1)` (`30-core-foliage.js:359`) | `lib/foliage` `fol_far_alpha` (up to 2.2 times by 650 m), scissor at `alpha_test`. The 0.24-to-`alpha_test` scissor ramp is only on thin turf cards, on purpose. (The first draft of this audit listed this as gap 2; it was wrong. `biome_import.gd`'s `leaf.dist` gap is a different option, `dist`, which no Xanadu leaf carries) |
| Clump normals `aN`, leaf irid `aC2` | `30-core-foliage.js:351, 362` | `use_an`, `irid` from `INSTANCE_CUSTOM`/`COLOR.a` (`biome_import.gd:364-401`) |
| Irid bark thin-film | `BIO.iridBarkMat` (`30-core-foliage.js:450`) | `bark.gdshader` mode 1, `lib/bark` `bark_irid` |
| Gloss bark, far rules (c2, gloss), hang sway | `glossBarkMat`, `farMat`, `hangMat` (`:468, 491, 516`) | `bark.gdshader` modes 2-5 (the bucket `aC2` of gloss bark is not exported: none in Xanadu) |
| Alpha-to-coverage | `BIO.setA2C` | `ALPHA_ANTIALIASING_EDGE` on `foliage` (`leaf_cut`); bush cards `ALPHA_TO_COVERAGE` |
| LOD cross-fade dither | `BIO.lodFade` (`20-core-kit.js:477`) | `lib/lod` `klod` on foliage and bark, `visibility_range` `FADE_SELF` |
| Sward grass | `BIO.sward` (`30-core-foliage.js:604-750`) | `grass_sward.gdshader` via `biome_testbed_grass.gd` (with cloud and horizon shade) |
| Cloud shadows on ground, plants and towns (was gap 1) | `ATMOS.cloudShade`, KHOOK `atmos-cloudshade-<por>` (`89-atmos-h-skyhost.js:164`) | `lib/klight` `klight_cloud` (the generated `atmos_cloudshade`, marched from the local-frame position the volume clouds use) times the sun in a written-out `light()` (`klight_std`: the engine's Burley + GGX, checked against the built-in by `tests/shaders/klight_match_check.gd`) on `es_ground` (and its far copy), `foliage`, `bark`, `library_body`; global `k_cloud_shade_on` (on in `xa_look.gd`, off with `--no-cloud-shade`, 0 in every other scene). No porosity term: the rain's darkening stays with the weather. door_transition 75-99 fps on and off (2026-12-15) |
| Horizon shade: the ranges' shadow past the sun's shadow map (was gap 3) | `KHORIZON.shade` (`core/terrain/host/45-core-horizon-shade.js:44`) | Godot-native, nothing baked: `krator/khorizon_march.gd` puts the region's 128 m height layer up as `k_hz_h` (its box kept in the local frame across a rebase), and `lib/klight` `klight_horizon` marches it toward the sun's azimuth (22 steps, 256 m to 46 km) and cuts the sun under the steepest rise, so it follows the sun at any hour. `klight_sun` = cloud times horizon, in the same four shaders. On with the open world, `--no-horizon` off. At a 5-degree sun about 30% of the land is shaded, 4-7% at 25 degrees (a CPU march of the same layer). The sky-view cut of the ambient is not ported. door_transition 72-98 fps (2026-12-15) |
| Snow lying on plants, stones and roofs above the snow line (was gap 4) | `ATMOS.snowOn` (`core/atmos/fx/89-atmos-fx-snowcover.js:72`) | `lib/ksnow.gdshaderinc` `ksnow(wp, up, cover)`: the ground's line (`ground.json` climate `snowline_m`) and softness as globals `k_snow_line`/`k_snow_soft` set by `xanadu_open.gd` beside the ground's own `snow_line`, the same wobble band, times how much the surface faces up; `foliage` (cover 0.6, and its backlight dimmed under snow), `bark` (0.85; 0.6 on leaf-cup skin), `library_body` (0.92: stones, roofs, kit props) mix toward `KSNOW_COLOR`. `--no-snow` off; `--snow-line=<m>` moves ground and plants together for a test. The large boulders draw on another shader and stay bare (not ported). door_transition 72.6-95.1 fps (2026-12-15) |
| Ground AO at the foot of trunks (was gap 5) | `BIO._groundHook` (`30-core-foliage.js:557`), `aGrY` (`20-core-kit.js:636`) | Godot-native, no export change: `bark.gdshader` keeps `v_foot` (metres above the instance origin, which is the foot, and metres from it across) and darkens the lowest 0.35 m to 0.72; only within 3 m of the origin, so a merged bucket (whose origin is not a foot) is left alone. Global `k_gao_on` (1; `--no-ground-ao` 0). Rocks are not covered: the boulders draw on another shader. In the Oidong valley the band mostly sits inside the tall grass, so it shows where the grass thins. door_transition 72.3-96.4 fps (2026-12-15) |
| Wind gusts travelling over the crowns (was gap 6) | `atmGust` in the leaf sway (`30-core-foliage.js:322-345`) | `foliage.gdshader` and `bark.gdshader` take the wind at each plant from `atmos` `atm_wind_at(origin.xz)` (`atm_gust_amp` times a front crossing the land at 12 m/s) in place of the one steady `atm_wind`, once per instance, the same in both so a coupled crown stays on its limbs; `grass_sward` already read it. The gust phase follows the local frame, so it steps once at a floating-origin rebase. `ATMOS.gustOn` sheen on crops is not ported. door_transition 72.9-98.1 fps (2026-12-15) |
| Glass Fresnel rim on the near panes (was gap 8) | `MAT.glass` (`core/materials/22-materials.js:37`) | `shaders/glass_rim.gdshader` (`lib/glass`: `glass_fresnel`, `glass_rim`, `glass_alpha`) drawn as one shared `next_pass` (`KDoor.glass_rim()`) over the transparent pack glass of the town kits (`multikit_city.gd`, the near panes) and `KDoor`'s transparent glass kinds: a pale cool sheen whose opacity rises with the cubed Fresnel term, nothing face-on. The far panes draw on `window_interior_map`, which has its own Fresnel and sky reflection, so they take no rim. `--no-glass-rim` off. Subtle at town range (Theodiga: grazing panes read paler). door_transition 79.2-98.7 fps (2026-12-15) |
| Fauna anim, phase anim | `35-core-anim.js` | `anim.gdshader`, `anim_phase.gdshader` |
| Sky dome, clouds | `ATMOS` sky (`89-atmos-h-skyhost.js:45`) | `sky.gdshader` (`atmos_sky`, `atmos_volclouds`), `sky_half` |
| Height fog, valley mist | `ATMOS.heightFog` | Environment fog + `KAir` `air_mist.gdshader` (the page's settings are not carried by number: GODOT-PLAN.md) |
| Open, still, flowing and falling water, wet shore | `core/water` 50, 51 | `water_still`, `water_flow`, `water_fall`, `es_ground` `COLOR.r` wet |
| Ground layers, strata, snow line, far woods | `KGROUND.hook`, strata shade, core/world S4 | `es_ground.gdshader` (its own: four slots, strata, snow, `forest_far`) |
| Library surface: world UV, break-up, triplanar, cavity, parallax, detail, weathering | `25-matlib-host.js`, `69a-world-uv.js` | `library_body.gdshaderinc` (`lib/world-uv`, `breakup`, `triplanar`, `detail`, `weather`, POM, cavity) |
| Windows and room light | `core/interiors/20-core-roomlight-host.js` | `window_interior_map.gdshader`, `kinteriors_light.gd` |
| Glacier ice | `44h-core-glacier-draw.js` | `ov_glacier_ice.gdshader` (Opal) |

## Not needed here, or knowingly deferred

| HTML effect | Why not now |
|---|---|
| Dawn redwood boughs (`BIO.beam`) | **theodiga-province owns this** (`_round_rods` in `_upgrade_crowns`, uncommitted on its branch). For the record: `BIO.beam` has no shader. It is `BIO.geo.rod` (a 7-sided `CylinderGeometry`, smooth normals) instanced at scale `[2 r0, L, 2 r1]`: an elliptical section, not a taper, which reads round on the page only through its smooth normals. Left alone here |
| Leaf `backlit`, `ground` tint, `season`, `spin` | Not in the Xanadu flora export (above). `foliage.gdshader` takes `season`, but nothing sets `season_dry`; wire it when a Xanadu species carries `season`. `ground` would need `BIO.GROUND`'s texture, which no export carries |
| Octahedral impostors | The open world's grown trees past 320 m are `tree_card.gdshader` (`krator/lplant/README.md`, "The far tier"), then `es_ground` paints `forest_far`; `octahedral_impostor.gdshader` serves `world_stream` only |
| Bush and maquis sway | `xa_bushes.gd`, `xa_maquis.gd` are Godot-native StandardMaterial3D with no HTML twin; a look task, not a port |
| specAA (roughness by normal variance) | Godot has its own (`screen_space_roughness_limiter`); revisit only if the library surface sparkles far off |
| KWARP (the Bend), KFADE | Ancient's Valley, the Cut and the underground pages only |
| Atmos fx: acid, slag, sludge, radiation, shimmer, rain wall, sparks | Station effects (the Valley, Hearths, the Yards); a Xanadu station that needs one runs the station's own builder (`godot/CLAUDE.md` rule 8) |
| Ancients hooks (soffit, hillUpLit, launch bounce, salvage flicker), KCLIFF | No Ancients kit piece is drawn by `xanadu_open` today |
| Water extensions: pan, ice rim, blood fall, weed, confluence, mirror, flood, tides | No Xanadu water of those kinds; the dam's falls are `water_fall` |
| `wetHook` (quays and hulls by the water level) | Opt-in on the page; revisit with the harbours |
| Cloth flutter on awnings, banners and tents (was gap 7: core/engine `flut`, `atmos-flag`, Girder's `applyClothSway`) | **Deferred (2026-12-15).** `lib/cloth-sway` swings an instanced unit cloth box from its local y = 1 edge; the open world's town cloth comes baked into the kits' merged meshes (`multikit_city.gd`), with no hang edge or per-piece frame, so a sway would pull awnings off their poles. It needs the kit export to mark cloth pieces with their hang edge (a vertex attribute or a part split), then a `library_body` variant that reads it |

## How each port is checked

One gap a commit, each on its own branch off `claude/shader-parity`. For each: a before and after RTX shot at a real
open-world spot (`xanadu_open.tscn -- --drawn --shot-batch=<json>`), and `tests/xanadu_open_perf.gd -- --drawn
--only=door_transition` on the RTX lane (`tools/harness.py lock --lane rtx`), whose gate is a p50 of at least 50 fps.
Nothing is pushed: the owner approves every push to `main`.
