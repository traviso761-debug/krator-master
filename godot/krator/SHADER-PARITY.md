# Shader parity: the HTML builds' shaders in the Xanadu open world

The owner, 2026-12-14: "port all html build shaders etc into the open world". This file is the audit: every shader or
`onBeforeCompile`/KHOOK patch on the HTML side that could reach what `xanadu_open.gd` draws (flora, ground, water, sky,
towns), whether the open world has a Godot twin, and what drawing without it does wrong. Branch `claude/shader-parity`.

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
| 1 | **Cloud shadows** (and the rain's darkening by porosity) on ground and plants | `ATMOS.cloudShade`, KHOOK `atmos-cloudshade-<por>` (`core/atmos/host/89-atmos-h-skyhost.js:164`); on core/world's terrain (`core/world/81-world-terrain.js:63`, `45-world-host.js:112`) and every biome-core material (`core/biome/30-core-foliage.js:69`, porosity .4 leaf, .6 ground) | **None.** `es_ground`, `foliage`, `bark` and the library surface take no cloud shade (only `terrain.gdshader` and `grass_sward` do, neither of which is the open world's ground). `atmos_cloudshade.gdshaderinc` exists | The sky has clouds and the land under them is in full sun everywhere: no moving shadow patches over the valleys, the most visible difference at any hour with cloud | Include `atmos_cloudshade` in `es_ground` (and its far `perf_off` copy), `foliage`, `bark`, `library_body`; scale the sun's `LIGHT_COLOR` (Godot's `light()` or `DIFFUSE_LIGHT` gate); check it lines up with the volumetric clouds, not only the layers |
| 2 | **Far crowns stay full**: leaf alpha boosted with distance | `diffuseColor.a *= 1+clamp(vFlD/650,0,1.1)` (`30-core-foliage.js:359`) | **Opposite.** `foliage.gdshader:190/294` raises the scissor cut from 0.24 to `alpha_test` between 12 and 75 m, so far cards lose more of their edge; `biome_import.gd:493` reports `leaf.dist` as not ported | Woods at 100 m to 1.5 km read thin and see-through, twiggy, where the page's crowns read as solid masses | Port the boost (alpha times 1 + d/650, capped at 2.1) ahead of the scissor; keep the near 0.24 cut |
| 3 | **Horizon shade**: ranges shading valleys past the shadow map | `KHORIZON.shade` (`core/terrain/host/45-core-horizon-shade.js:44`), on core/world's terrain (`81-world-terrain.js:80`): a baked horizon-angle map cuts the sun and sky-view the ambient | **None** on `es_ground`, flora or towns (`lib/khorizon` exists; `terrain.gdshader` and `grass_sward` take it). The sun's shadow map ends at 400 m (`look.gd`) | At low sun a mountain's shadow stops 400 m out; far slopes behind ridges stay lit at dawn and dusk, and deep gorges get full sky light | Bake a horizon map for the region from `height_at` (the twin of `KHORIZON`'s bake), sample it in `es_ground`, then flora and towns |
| 4 | **Snow lying on plants and roofs** above the snow line | `ATMOS.snowOn` (`core/atmos/fx/89-atmos-fx-snowcover.js:72`) | **Partial.** `es_ground` whitens the ground above `snow_line`; trees, bushes and roofs do not | Green crowns and bare roofs on white slopes in the cold regions (Caves of Ice, the high passes) | Pass the ground's `snow_line`/`snow_soft` as globals; whiten up-facing surfaces in `foliage`, `bark`, `library_body` |
| 5 | **Ground AO** at the foot of trunks and rocks | `BIO._groundHook` (`30-core-foliage.js:557`), `aGrY` (`20-core-kit.js:636`); darkens the lowest 0.35 m to .72 | **None** (`lib/ground-ao` is a documented no-op: `aGrY` is not exported) | Trunks and boulders sit on the ground without a contact shadow, which reads as floating at mid distance where the shadow map is coarse | Godot-side: the instance origin is the foot, so `bark` can take `NODE`/instance origin y as the ground and darken by height above it; no export change |
| 6 | **Wind gusts** travelling over the crowns and grass | `atmGust` in the leaf sway when `BIO.GUST` is bound (`30-core-foliage.js:322-345`), `ATMOS.gustOn` sheen on crops | **Partial.** One steady wind (`atm_wind`) sways leaves, bark twigs and grass; `atm_gust_amp` is set but no flora shader reads it | Every tree moves in lockstep and at one strength; no gust front crossing a meadow | Read `atm_gust_amp`/a travelling gust term in `lib/foliage` `fol_sway`, `bark`'s twin and `grass_sward` |
| 7 | **Cloth flutter** on awnings, banners and tents in towns | core/engine `flut` (`core/engine/27-mat.js:50`), `atmos-flag` (`core/atmos/89-atmos-1-street.js:25`), Girder's `applyClothSway` | **None.** `lib/cloth-sway` and `lib/flag` exist, nothing selects them (no export record names them) | Town cloth hangs rigid in any wind | Select by the multikit piece's part name or material family, then the include in a `library_body` variant |
| 8 | **Glass fresnel rim** on glazing | `MAT.glass` (`core/materials/22-materials.js:37`) | **None.** `lib/glass` exists, not wired (`world_import.gd:581`) | Windows read as flat panes with no grazing sheen; small, because `window_interior_map` already fakes depth | Wire `lib/glass` into `window_interior_map` / the glass kind |

## Ported (a Godot twin is drawn in the open world)

| HTML effect | HTML source | Godot |
|---|---|---|
| Leaf sway (wind, lean), sway axis and weight | `BIO.foliageHook` (`30-core-foliage.js:295`) | `foliage.gdshader` + `lib/foliage` `fol_sway`, record `sway`/`swayA`/`axis`; anchored crowns by UV2 (`_upgrade_crowns`) |
| Two-sided leaf light | `30-core-foliage.js:359-361` | `foliage.gdshader` `BACKLIGHT` with the back gate (`fol_back_gate`) |
| Clump normals `aN`, leaf irid `aC2` | `30-core-foliage.js:351, 362` | `use_an`, `irid` from `INSTANCE_CUSTOM`/`COLOR.a` (`biome_import.gd:364-401`) |
| Irid bark thin-film | `BIO.iridBarkMat` (`30-core-foliage.js:450`) | `bark.gdshader` mode 1, `lib/bark` `bark_irid` |
| Gloss bark, far rules (c2, gloss), hang sway | `glossBarkMat`, `farMat`, `hangMat` (`:468, 491, 516`) | `bark.gdshader` modes 2-5 (the bucket `aC2` of gloss bark is not exported: none in Xanadu) |
| Alpha-to-coverage | `BIO.setA2C` | `ALPHA_ANTIALIASING_EDGE` on `foliage` (`leaf_cut`); bush cards `ALPHA_TO_COVERAGE` |
| LOD cross-fade dither | `BIO.lodFade` (`20-core-kit.js:477`) | `lib/lod` `klod` on foliage and bark, `visibility_range` `FADE_SELF` |
| Sward grass | `BIO.sward` (`30-core-foliage.js:604-750`) | `grass_sward.gdshader` via `biome_testbed_grass.gd` (with cloud and horizon shade) |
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
| Octahedral impostors | The open world's far woods are the mid prototype to 1.5 km, then `es_ground` paints `forest_far`; `octahedral_impostor.gdshader` serves `world_stream` only |
| Bush and maquis sway | `xa_bushes.gd`, `xa_maquis.gd` are Godot-native StandardMaterial3D with no HTML twin; a look task, not a port |
| specAA (roughness by normal variance) | Godot has its own (`screen_space_roughness_limiter`); revisit only if the library surface sparkles far off |
| KWARP (the Bend), KFADE | Ancient's Valley, the Cut and the underground pages only |
| Atmos fx: acid, slag, sludge, radiation, shimmer, rain wall, sparks | Station effects (the Valley, Hearths, the Yards); a Xanadu station that needs one runs the station's own builder (`godot/CLAUDE.md` rule 8) |
| Ancients hooks (soffit, hillUpLit, launch bounce, salvage flicker), KCLIFF | No Ancients kit piece is drawn by `xanadu_open` today |
| Water extensions: pan, ice rim, blood fall, weed, confluence, mirror, flood, tides | No Xanadu water of those kinds; the dam's falls are `water_fall` |
| `wetHook` (quays and hulls by the water level) | Opt-in on the page; revisit with the harbours |

## How each port is checked

One gap a commit, each on its own branch off `claude/shader-parity`. For each: a before and after RTX shot at a real
open-world spot (`xanadu_open.tscn -- --drawn --shot-batch=<json>`), and `tests/xanadu_open_perf.gd -- --drawn
--only=door_transition` on the RTX lane (`tools/harness.py lock --lane rtx`), whose gate is a p50 of at least 50 fps.
Nothing is pushed: the owner approves every push to `main`.
