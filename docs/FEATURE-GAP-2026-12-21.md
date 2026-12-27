# Feature gap analysis: what the game has, and what can be added (2026-12-21)

A capability audit of the Godot game against the owner's checklist of 347 feature names. No game code was changed and
Godot was not run: every verdict comes from reading `godot/` (scripts, shaders, `project.godot`) and the plans, on
`main` at `f81b284ef`. "Present" means the code exists and is wired into play; it was not judged on screen.

## The setup the verdicts are judged against

- **Engine and renderer:** Godot 4.7.2, **Forward+** on Vulkan (`godot/project.godot`, `config/features`). Forward+
  is clustered forward: it has SDFGI, VoxelGI, SSIL, SSAO, SSR, volumetric fog, decals, MSAA, TAA, FSR 1 and 2. It has
  no hardware ray tracing, no deferred path, no virtual geometry and no virtual texturing.
- **Project settings:** `[rendering]` sets only 4x MSAA and the global shader buffer size. Everything else is set at
  run time by `godot/krator/look.gd` (`KratorLook`), in four tiers: `low`, `high`, `photo`, `legacy`; `auto` picks
  `high` on a discrete GPU and `low` otherwise. About ten scenes hand-set their environment and bypass the tiers.
- **Hardware:** RTX 5060 and Intel Arc 140T. Frame caps: 16.7 ms on `high`, 33.3 ms on `low`.
- **Standing constraint:** worlds are built by script at load and streamed, under a moving sun and a second light
  (the giant). Anything that needs an editor bake on fixed geometry does not fit.
- **Engine claims:** what Godot 4.7.2 offers is stated from the code's own use of it (for example `AreaLight3D`,
  `TwoBoneIK3D`) and from general knowledge of Godot 4. Three are worth checking against the 4.7 class reference
  before work is planned on them: MultiMesh indirect draw, bent-normal support in shaders, and any low-level
  ray-tracing calls on `RenderingDevice`.

## Counts

Each checklist name is counted once. Names that are the same feature, or alternative routes to one result, share a
bullet and say so. Two names the checklist lists twice are counted once: `cloud shadows` (under Shadows) and
`tree impostors` (under Geometry). The Culling line's four items are written `frustum culling`, `occlusion culling`,
`Hi-Z occlusion culling`, `distance culling`.

| Category | Can add: missing | Can add: partial | Can add: practice | Present | Cannot add | Names |
|---|---|---|---|---|---|---|
| Lighting | 5 | 8 | 4 | 16 | 12 | 45 |
| Shadows and occlusion | 3 | 3 | 0 | 7 | 10 | 23 |
| Reflections | 1 | 3 | 0 | 5 | 4 | 13 |
| Ray tracing and path tracing | 1 | 0 | 0 | 0 | 14 | 15 |
| Materials and surfaces | 1 | 10 | 1 | 30 | 2 | 44 |
| Geometry and detail | 1 | 2 | 2 | 16 | 7 | 28 |
| Atmosphere and sky | 0 | 3 | 0 | 16 | 0 | 19 |
| Water | 1 | 2 | 0 | 9 | 0 | 12 |
| Foliage and nature | 0 | 4 | 0 | 11 | 0 | 15 |
| Post-processing and camera | 14 | 6 | 0 | 6 | 1 | 27 |
| Anti-aliasing and upscaling | 1 | 4 | 0 | 4 | 4 | 13 |
| Animation and characters | 3 | 8 | 0 | 12 | 1 | 24 |
| VFX and physics | 2 | 8 | 0 | 5 | 0 | 15 |
| Game feel | 2 | 7 | 1 | 4 | 0 | 14 |
| Audio | 6 | 3 | 0 | 0 | 3 | 12 |
| World building | 0 | 4 | 3 | 10 | 0 | 17 |
| Performance | 1 | 5 | 0 | 3 | 2 | 11 |
| **Total** | **42** | **80** | **11** | **154** | **60** | **347** |

"Practice" marks items that are art or design technique, not engine features; each gives an example of use in Krator.

## The pattern in the findings

The game is strongest where the project wrote its own systems (sky, weather, water shaders, materials, weathering,
streaming, cloth, destruction) and weakest in three places:

1. **Built but not wired.** Several finished pieces have no caller outside tests or labs: the soundscape and music
   directors, the `thunder` signal, the grass trample field, textured moss, rain rings on water, global leaf seasons,
   the fauna slope foot-IK tier, the `PhysicalBone` ragdoll, `KQuestRun`, and the look keys `voxel_gi`,
   `interior_probes` and `area_portals`. These are the cheapest additions on the list.
2. **Sound.** Outside combat cues and a few chimes the world is silent, and there is no audio bus layout.
3. **The player's side of the screen.** No graphics settings menu (tiers are CLI flags), no full gamepad map, and
   most game-feel extras live only in the character lab.

## The ten additions most worth doing first

1. **The audio host** (buses, soundscapes, adaptive music, thunder, footsteps, room reverb). The largest gap in the
   whole checklist, and the data, the logic twins and their tests already exist; `core/audio/PLAN.md` step A7 names it
   as owed.
2. **Wire what is already built**: grass trample, cloud shadows in every scene, textured moss, rain rings, leaf
   seasons, fauna foot IK, the three dead look keys. Days of work for visible gains, with no new technique.
3. **Buildings as occluders.** Occlusion culling only knows terrain. Dense towns are where the frame gate fails
   (city block about 38 fps in the 12-14 run), and the city plan already holds each footprint and eave height.
4. **Dynamic resolution, a tested TAA/FSR2 path, and a graphics settings menu.** Holds the frame cap in heavy views,
   cures shader aliasing MSAA cannot touch, and puts the tiers in the player's hands.
5. **Shader warm-up and threaded loading.** First-use pipeline hitches and blocking scene loads are what a player
   feels as stutter; neither has project work behind it yet.
6. **Outdoor reflections**: SSR on near water by default, a reflection probe per square, courtyard and harbour, and
   one planar reflection for the nearest still pool. Water and wet paving reflect only sky today.
7. **Input and game feel**: a full input map with pad look, jump and attack, analogue walk speed, coyote time and a
   jump buffer on the walker, camera shake and look-ahead on the play cameras, rumble. Cheap, and felt every second.
8. **Locomotion quality**: blend spaces, ground speed driven by each clip's stored `root_speed`, and two-bone foot IK
   for near humans on stairs and slopes. Ends foot sliding, which the realistic walk speed ruling makes visible.
9. **Indirect light on the `high` tier**: SDFGI on the RTX lane, VoxelGI for fixed hero interiors, and a baked
   sky-visibility term for the rest. Colour bleed and sky occlusion are the main thing separating `high` from `photo`.
10. **Colour and exposure**: a 3D LUT per region and hour band (the per-region table is empty and waiting),
    auto-exposure on by default, depth of field for close-ups and a photo mode. Finishes the colour script that
    `VISUAL-BAR.md` asks for.

Next in line: project-owned impact effects (melee hit marks currently depend on a licensed pack that is not in the
checkout), HLOD parenting, and lamp projector textures.

---

# 1. Missing or partial, and can be added

### Lighting

- **GI; real-time GI; multi-bounce indirect light; color bleeding** (partial). One feature under four names. SDFGI is wired in `godot/krator/look.gd:431-438` but only the `photo` tier (or `--gi`, or the host UI's SDFGI button) turns it on; `high` runs on SSIL alone, so sunlit walls do not tint what stands next to them. Add: an SDFGI setting for the `high` tier on the RTX lane (half resolution, 4 cascades), measured against the 16.7 ms cap. Limit: SDFGI lags behind streamed and moving geometry and is costly on the Arc 140T, so it stays off in `low`.
- **voxel GI (VXGI)** (partial). `KratorKitLighting` has a VoxelGI helper (`godot/krator/kit_lighting.gd:371-386`) that only `tests/phases3_6_test.gd` and the proto lab call; the look key `voxel_gi` is set in `look.gd` but nothing reads it, so `--voxel-gi` does nothing. Add: bake a VoxelGI at load for fixed, enclosed hero spaces (Longsong's vault, the Deep Ward, a guild hall), where SDFGI's cells are too coarse. Not for streamed towns: the bake is per volume and static.
- **skylight occlusion** (partial). Sky ambient is cut only by SSAO, the analytic room-corner AO (`kit_lighting.gd:389`) and the indoor layer split. Deep streets, arcades and under-eave spaces get full sky. Add: SDFGI's sky occlusion where SDFGI is on, and a baked per-building sky-visibility term in the kit pack (vertex colour) for the tiers without it.
- **bent normals** (missing). No bent-normal data anywhere. Add: bake a bent normal per vertex in `tools/kit_pack.py` beside the existing crease field and use it for ambient and specular occlusion in `klight`. Low priority; the gain shows mostly on deep facades and character faces.
- **HDRI environment lighting** (partial). `shaders/panorama.gdshader` plus `krator/stage.gd:39` draw a baked panorama for the old page stages; no `.hdr`/`.exr` sky and no `PanoramaSkyMaterial`. Can be added in minutes, but the game's sky is a live shader with a clock, so an HDRI fits only the labs (character creator, prop viewer, asset-pack beauty shots).
- **physical sun and sky** (partial). The sky is a custom shader with artist colours keyed to sun altitude and airmass extinction (`krator/sky_model.gd:429-465`, `shaders/atmos_sky.gdshaderinc`); `PhysicalSkyMaterial` was rejected on purpose (`core/atmos/SKY-PLAN.md:66`). Flesh out: a precomputed transmittance and scattering table for the sky shader (see Atmosphere), keeping the gas giant, ring and moons.
- **IES light profiles; light functions / gobos / cookies** (missing). Same mechanism: a texture that shapes a light. `light_projector` is never set. Godot has no IES importer, but an IES profile can be baked to a projector texture once. Deploy: lattice-screen shadows from Xanadu's jali lamps, a stained-glass cookie on the Sanctum's spots, slatted light through shutters on door-spill spots (`kit_lighting.gd` ~1100). Projectors work on omni and spot lights in Forward+.
- **motivated lighting** (practice). Practice. The kit fixtures already give every lamp a visible source; the gap is fill light with no source (hand-set ambient in scenes that bypass `KratorLook`). Deploy: in interiors, every light in the rig traces to a window portal, a hearth or a fixture record, and `kit_lighting` refuses an unsourced omni; at night, street light comes only from `lamp_map` lamps and the giant.
- **three-point lighting; rim light; bounce card / fill light** (practice). Practice, one rig. The character lab has four lighting presets (`krator/character_lab/debug_views.gd:26-98`) but no key/fill/rim rig used in play. Deploy: a three-light rig on its own light layer for the character creator, dialogue close-ups and item portraits; in the world, the giant's `shine` light already acts as a cool fill and can be aimed as a rim on the party at night; a pale ground-bounce omni under awnings stands in for a bounce card where SDFGI is off.
- **physically based light units (lux, lumens, candela)** (missing). `use_physical_light_units` is off; every light uses arbitrary energy. The engine supports it (project setting plus `CameraAttributesPhysical`). Cost is the blocker, not the engine: every light, emission value, sky energy and exposure in about 60 scenes would be retuned. Worth doing only together with auto-exposure and the physical camera.
- **Kelvin color temperature** (missing). No `light_temperature` and no Kelvin helper. `light_temperature` needs physical units on, but a blackbody-to-colour function is ten lines (the lava shader already has a Planckian ramp, `krator_lava.gdshader`). Add: a `kelvin` field on lamp fixture records (oil 1900 K, electrified 2700 K, Ancient 5500 K) so lamp colour is data, not a per-kit colour constant.

### Shadows and occlusion

- **PCSS** (partial). `light_angular_distance` is 0 except in `photo` or `--pcss` (0.5) and the kits inspector (`look.gd:411`). Add: a small angular size (0.2-0.3) in `high` so shadows soften with distance from the caster; costs shadow filter samples.
- **capsule shadows** (missing). No blob or capsule shadows. Past the last cascade and on the `low` tier's short shadow distance, figures and carts float. Add: a pooled dark `Decal` (the pool exists, `krator/kdecals.gd`) or a ground-shader disc under each far figure, faded in where the cascade fades out.
- **cloud shadows** (partial). Listed under Shadows and again under Atmosphere; counted here. `klight_cloud` projects the cloud field along the sun onto ground, bark, foliage and library surfaces (`shaders/lib/klight.gdshaderinc:25-33`), but only `xanadu/xa_look.gd:115` sets `k_cloud_shade_on`. Add: turn it on from `KratorLook` for every scene that runs the weather.
- **shadow bias / slope bias** (partial). Set by hand in a few scenes (esper 0.03, girder 0.032, catch_bowl, skyroost); `KratorLook.apply` sets neither `shadow_bias` nor `shadow_normal_bias`. Add: one tuned pair per tier in `look.gd`, with a shot test for acne on the 1:1 brick and peter-panning at wall feet.
- **specular occlusion; micro-shadowing** (missing). Two cheap shader terms that share inputs. `klight_std()` (`shaders/lib/klight.gdshaderinc`) has AO and cavity but uses them for diffuse only. Add: specular occlusion from AO, roughness and view angle, and a micro-shadow that darkens direct light in cavities at grazing sun. Stops mortar joints and carved reliefs from glinting.

### Reflections

- **screen-space reflections (SSR)** (partial). Tier-allowed in `high` and `photo`, but `krator/kair.gd:163` only enables it when world wetness passes 0.05; girder and mavs_refuge force it on. No tier tunes its steps or fade. Add: SSR on by default near still water and polished floors, with per-tier step counts.
- **reflection probes; reflection captures** (partial). The same thing under Godot's and Unreal's names. Interiors only: box-projected, update-once, nearest 12 active (`kit_lighting.gd:1045-1071`). Add: one probe per town square, courtyard and harbour, refreshed when the hour moves a set amount, so wet paving and water reflect the buildings and not just the sky.
- **planar reflections** (missing). No mirrored camera in Godot (the three.js water had one). Add: a half-resolution `SubViewport` with a mirrored camera for the one still water body nearest the player (Erehwon's lake, a palace pool, a stepwell). Cost is a second scene render, so one at a time and `high` tier only.

### Ray tracing and path tracing

- **blue noise sampling** (missing). Dither and ray-march offsets use interleaved gradient noise (`sky.gdshader:49`, `shaders/lib/lod.gdshaderinc:45`). Add: a 64 px tiling blue-noise texture as a shader global, for the cloud march, the LOD cross-fade dither and volumetric shafts; less visible pattern at the same sample count.

### Materials and surfaces

- **multi-scatter energy compensation** (missing). `klight_std()` is single-scatter GGX (its own comment says so), so rough metals darken. Add: the usual compensation term from a small lookup. Visible on bronze, gilt crowns and armour; low priority.
- **sheen** (partial). No sheen lobe; cloth is faked with `RIM` weighted by a cloth mask (`krator/character/kchar_push_body.gdshaderinc:251-328`). Add: a real sheen term in `kchar_push` for velvet, silk and wool: Xanadu's court silks and the Sultanate's banners are where it shows.
- **subsurface scattering (SSS); screen-space SSS** (partial). Same feature: Godot's SSS is a screen-space blur. On for one cave-ice material only (`catch_twins_bowl/tw_station_look.gd:127`); skin fakes it with `BACKLIGHT` (`kchar_skin.gdshader:179`), and `hyk_shell.gdshader`'s header claims SSS that no line writes. Add: `SSS_STRENGTH` on skin in `high` and `photo` for near figures, and on wax, jade, tallow candles and fruit.
- **height maps** (partial). POM reads height from the packed map's cavity channel or, failing that, roughness (`library_body.gdshaderinc:97-102`). Add: true height in that channel for the sets that carry relief (cobble, rubble masonry, roof tile), generated in `tools/textures/pack.py`.
- **curvature maps** (partial). No maps; edges come from a baked UV2 crease field (`krator/kmat.gd:110`) and screen-space derivatives on characters. Add: a per-vertex curvature bake in the kit pack to drive dirt in concave corners as well as wear on convex ones.
- **height-based blending** (partial). One place: `shaders/terrain.gdshader:347-348` compares two layers' detail alpha. `shaders/lib/kground_kinds.gdshaderinc:5` says the web ground's height blend was not ported. Add: port it, so sand fills between cobbles and snow settles in joints first.
- **trim sheets** (practice). Art practice, deliberately not used: third-party trim-sheet looks are replaced by library tiles (`krator/kthirdparty.gd:3-8`) and bevels are done in the shader. Deploy where it would pay: one trim sheet per culture for mouldings, cornices, door frames and jali borders, mapped by the procedural builders, to get carved detail without geometry.
- **procedural materials** (partial). Effect shaders are pure noise (parallax ice, lava, the QZVFX pack); surface shaders mix noise with scanned textures; `hill_talei/ht_patterns.gd` generates textures in script. Flesh out: generated plaster, limewash and painted-pattern materials per culture, so a kit's palette is data (the Atitlan palettes ruling asks for exactly this).
- **mesh decals** (partial). Box-projected shader patches exist (`krator/fx/ground_crack.gdshader`, `weather_cover.gdshader`); there is no general offset-quad decal for walls. Add: a kit-pack mesh-decal layer for posters, painted shop signs in the canonical scripts, soot above lamp brackets, water stains under spouts. `kdecals.gd` already supports soot and leaks but no export carries their positions.
- **snow accumulation** (partial). Shading only: `atm_snow` on plants, `k_snow_line` on roofs, bark and foliage, altitude and slope on terrain (`shaders/lib/ksnow.gdshaderinc`, `terrain.gdshader:403-413`). Add: snow depth as vertex push on ground and roofs, drift against windward walls, and tracks cut by the trample field.
- **moss / age layers** (partial). A procedural moss tint rides with the weathering, but the textured moss and lichen layer (`k_moss`, `krator/kmoss.gd`, `weather.gdshaderinc:146`) is called only by `look_lab.gd:276,420`. Add: switch it on from the look tiers for the wet biomes and for ruins by age.

### Geometry and detail

- **HLOD** (partial). Visibility ranges are everywhere and 32 Xanadu towns bake to one far mesh each (`xanadu/xa_town_lods.gd`), but there is no `visibility_parent` tree, so levels swap by distance independently. `GODOT-LOOK-PLAN.md:210` plans it. Add: block, district and town levels parented so a far proxy hides its children in one test.
- **indirect draw** (missing). Not used. Recent Godot lets a MultiMesh draw through an indirect command buffer that a compute shader can write, which would allow GPU culling of grass and flora rings. Check the 4.7 API before planning on it; worth it only if perf runs show MultiMesh instance counts are the bottleneck.
- **occlusion culling** (partial). On in `low` and `high` with terrain occluders only (`krator/occluders.gd:136-138`, whose header says buildings are not done). Add: a box occluder per building from its footprint and eave height (the city plan has both). In dense towns this is likely the largest single draw-count cut available; the 12-14 perf run had city_block at about 38 fps.
- **silhouette detail** (practice). Practice, with a rule on paper (`VISUAL-BAR.md` pillar A and its Silhouette gate, written for the web shots) and no Godot check. Deploy: roofline breakers on every kit (finials, chimneys, parapet crenels, drying poles), and a Godot shot test that renders a town black against sky and measures edge length.
- **kitbashing** (practice). Practice, half there: `krator/multikit_city.gd` mixes kits in one city and `krator/ruin_props.gd` dresses ruins. Deploy: scrap dresses (Scrap Voth, Scrap Xanadu) assembled from other kits' parts by socket; Ancient hull plates bashed into Fellgang walls; a Pylon tower with Vernacular lean-tos.

### Atmosphere and sky

- **physical sky atmosphere; Rayleigh scattering; Mie scattering** (partial). One model, three names (and `physical sun and sky` under Lighting is its lighting side). Today: artist colours by sun altitude, wavelength-weighted extinction for Rayleigh (`sky_model.gd:463`), a three-lobe fake for the sun's aureole, true Henyey-Greenstein only for dust and clouds. Add: precomputed transmittance and multi-scatter tables sampled in `shaders/sky.gdshader`, parameterised by Krator's air pressure, so sunsets differ by altitude and biome without hand-keyed colours.

### Water

- **FFT ocean** (missing). Planned only (`core/atmos/WATER.md:115`, `core/water/README.md:433`). Can be added as a compute-shader spectrum feeding displacement and normal textures; the project already runs one compute shader (the boids). Worth it for the Ring Sea in the isles and Battered Port; lakes and rivers are served by what exists.
- **water reflections** (partial). Sky radiance with Fresnel always; SSR only when the world is wet; no planar and no outdoor probes. Fixed by the three Reflections items, in that order of cost: SSR on near water, harbour and lake probes, one planar reflection for the hero pool.
- **ripples** (partial). Rain rings on wet ground and fountain rings exist; `KWater.rain_ripple` (`krator/water.gd:1015-1040`) is called only by tests; nothing rings where a body enters water, and wakes are static foam or modelled on the hull. Add: wire the rain rings, then a small ring-buffer of impact points in the water shaders for wading citizens, oars and boats.

### Foliage and nature

- **Pivot Painter** (partial). Bark carries per-vertex stiffness and branch phase in UV2 for displacement-only sway (`shaders/bark.gdshader:55-58,129-136`); there are no encoded pivots, so branches shear instead of rotating. Now that Godot-only methods are allowed, the plant generators (`krator/lplant/`) can write branch pivot and axis into `CUSTOM0`/`CUSTOM1` and the shader can rotate each branch about its own base.
- **grass interaction** (partial). A 64 by 64 trample field is implemented (`shaders/grass_sward.gdshader:68-81`, `krator/kflora.gd:77-118`, `krator/world_grass.gd:95-107`) and the tiers carry `trample: true`, but only tests call `update_trample`. Add: feed it the player, party, carts and herds each frame. Almost free.
- **dithered LOD transition** (partial). Foliage and bark dither (`shaders/lib/lod.gdshaderinc`), rocks and biome imports fade; cells, L-plant fields, landforms and library surfaces still pop (`cells.gd:331`, `lplant_field.gd:134`, `krator/khooks.gd:44`). Add: the dither hook in the library shader and fade ranges on the remaining MultiMeshes.
- **terrain blending** (partial). Ground materials blend well; meshes do not blend into ground. Stand-ins: grass roots take terrain colour, rocks are buried, a wall-foot band. `shaders/lib/ground-ao.gdshaderinc` is an empty hook. Add: a top-down terrain colour and height map for the near field (the `khz_*` horizon maps show the pattern), sampled by rocks, walls and roots within 0.3 m of the ground. This is what runtime virtual texturing is used for elsewhere.

### Post-processing and camera

- **color grading; LUTs; white balance** (partial). Brightness, contrast, saturation and a 1D per-channel ramp, per weather (`krator/atmos_fx.gd:354-375`) and for Xanadu (`xa_look.gd:88-101`). No 3D LUT. `adjustment_color_correction` takes a 3D texture, so a LUT per region and hour band is a data change; white balance is one axis of that LUT. The per-region table `xa_look.gd` REGIONS has a single empty entry waiting for it.
- **auto-exposure / eye adaptation** (partial). Implemented (`look.gd:286-297`, plus or minus one stop) but off in every tier and called only by `walk.gd:277`. Exposure is otherwise keyed by hour, so walking from noon sun into a lamplit hall does not adapt. Add: on by default in `high`, with limits per indoor/outdoor state.
- **EV100 exposure; physical camera (aperture, shutter, ISO); cine camera** (missing). One feature: `CameraAttributesPhysical`, which sets exposure from aperture, shutter and ISO and depth of field from focal length. Cine camera is Unreal's name for the same. Needs physical light units to mean anything, so it carries that item's retuning cost. A photo mode is the sensible first user.
- **depth of field; bokeh** (missing). No `dof_blur` anywhere. One property block on `CameraAttributesPractical`; bokeh shape is a project setting. Deploy: dialogue and trade close-ups, the character creator, photo mode, the telescope at Skywatch. Not in free play.
- **lens flare; anamorphic flare** (missing). None. Godot has no built-in flare. Add: a screen-space quad that samples the sun's (and the giant's) visibility from depth and draws ghosts and a streak; anamorphic is the same with a stretched streak. Subtle use only: the AgX look is naturalistic.
- **motion blur; per-object motion blur** (missing). None, and none built into 4.7. Possible through a compositor effect reading the engine's motion vectors, which `GODOT-LOOK-PLAN.md:251,524` chose not to adopt. If wanted: camera blur for rides and fast travel only.
- **chromatic aberration; vignette; film grain; lens distortion; sharpening** (missing). Lens-stack effects, all absent (the only vignette is the drawn telescope eyepiece). Each is a few lines in one full-screen quad of the kind `underwater_fx.gd` and `shimmer_fx.gd` already use. Recommended: sharpening for the FSR1 `low` tier (set `fsr_sharpness`), a faint vignette and grain as an option; aberration and distortion only for the telescope, drugs, or damage states.
- **focal length / sensor size** (partial). FOV is a constant per scene (walk 58 degrees, portraits 21-39). Add: FOV as focal length on a named sensor in one camera helper, a sprint or ride widening, and long lenses for the composed showcase views.
- **camera shake** (partial). A decaying punch exists in the character lab only (`character_lab.gd:266,2918-2938`). Listed again under Game feel as screen shake; one system serves both. Add: a trauma-based shake on the shared walk and party cameras, fed by blasts, destruction, heavy footfalls of giants and mechs, thunder.

### Anti-aliasing and upscaling

- **TAA; temporal reprojection; jitter; motion vectors** (partial). One system. TAA and FSR2 are reachable only by flag (`look.gd:470-471`); the default is MSAA. The engine jitters and derives motion vectors itself, but nobody has checked the vertex-animated shaders (wind, capes, crowds, water) under it, so ghosting is a risk. The one home-made reprojection is the cloud history. Add: a tested TAA or FSR2 option, because MSAA does nothing for shader aliasing (specular, POM, alpha-hashed fades).
- **dynamic resolution** (missing). `scaling_3d_scale` is set once per tier. Add: a controller that reads the measured GPU frame time (already sampled in the perf harness) and moves the scale between 0.6 and 1.0 to hold the tier's cap. The cheapest route to a steady frame rate in the heavy city views.

### Animation and characters

- **full-body IK** (missing). Arms, look and posture are separate passes (`kchar_figure.gd:1736-1767`). Godot 4.7 has native IK modifiers (the fauna rig already uses `TwoBoneIK3D`). Add only where reach matters: climbing ladders, carrying two-handed loads up stairs, mounting.
- **foot IK / foot placement** (partial). Fauna have slope planting (`krator/fauna_autorig.gd:2101,2178`) but its herd tier is called only from tests; humans get flat toes and a root on the ground; Godot mechs are static meshes with a baked pose (the planted-foot IK lives in the retired three.js kit). Add: wire the fauna tier, then two `TwoBoneIK3D` legs and a pelvis drop for near humans on stairs and slopes.
- **retargeting** (partial). Done offline (`core/charactermodels` `make_pieces.write_anims` retargets the Meshy and Quaternius libraries); at run time only track paths are remapped. Godot's `SkeletonProfile`/`BoneMap` retarget is unused. Enough for humans; add the engine's path if non-human bodies are to share clips.
- **motion matching** (missing). Not in Godot; it would be custom code or a third-party extension, and it needs a dense locomotion capture set the project does not have (about 200 authored and library clips a body). Low value against blend spaces.
- **blend spaces** (missing). No `AnimationTree`; locomotion swaps clips and scales speed (`krator/player_avatar.gd:1999-2019`). Add: a walk/jog/run by speed and turn blend for the player avatar and party first. The figure steps its `AnimationPlayer` by hand and runs bone passes after each clip, so an `AnimationTree` must feed that same hook.
- **root motion** (partial). Clips are made in place offline with their drift stored as `root_speed`, which Godot reads only as cloth wind (`kchar_figure.gd:4305`). Add: drive ground speed from `root_speed` so feet do not slide, which also serves the realistic walk speed rule.
- **motion warping** (partial). Alignment tricks exist: the attacker glides to strike distance in wind-up (`krator/combat/kcombat_director.gd:547-564`), seats align from measured offsets (`krator/kseats.gd`), hands IK to loads. No general clip warp. Add: a warp helper for doors, ladders, mounting and work stations so the activities table needs no per-prop offsets.
- **additive animation** (partial). Posture deltas, trunk turn and upper-body-over-seated-legs are added after the clip in code. No additive clips. Add: breathing, fatigue, cold and wounded layers as additive clips over any base.
- **physical animation** (partial). Hit reactions are clips; the Verlet ragdoll (`krator/combat/kragdoll.gd`) takes over on hard knocks and hands back to a get-up. A `PhysicalBoneSimulator3D` ragdoll exists with no caller (`krator/character/kchar_ragdoll.gd`). Add: partial ragdoll blended over the clip for staggers, using that unused rig.
- **eye shading** (partial). Gaze, iris tint, lids and saccades are there (`kchar_eye.gdshader`), at roughness 0.35 with no cornea layer; fauna eyes are glossier than human ones. Add: a clear-coat cornea with a refracted iris and a wet lid line for near figures.
- **skin shading** (partial). Pore detail normal and warm backlight (`kchar_skin.gdshader`); no SSS. Add with the SSS item, plus a specular map for oil on brow and nose.

### VFX and physics

- **Niagara-style VFX** (partial). No node-graph effects tool of the project's own; the QZVFX pack (CC0, `godot/addons/QZVFX`) supplies ready scenes, used for fires and statuses (`krator/fx/fire_picks.gd`, `krator/combat/kcombat_fx.gd:174`). Godot's own answer is particle process shaders and visual shaders: add project-owned ones for effects that must read the weather and wind globals.
- **flipbook textures** (partial). Only inside QZVFX (an 8x8 smoke atlas). Add: flipbook smoke, dust and splash sheets for the project's own puffs, which are procedural discs today.
- **soft particles** (partial). `proximity_fade` on mist and steam, a depth fade in the fire shader; combat puffs clip hard into the ground (`krator/combat/fx/puff_*.gdshader`). Add the depth fade there.
- **fluid simulation** (missing). No simulation; water is shaders. A full 3D fluid is out of budget, but a 2D height-field ripple simulation in a small viewport texture around the player is cheap and would give the interactive rings and wakes the Water section lacks.
- **smoke / fire simulation** (partial). Fire spreads for real on a 20 m grid by fuel and wind (`krator/fire/kfire_fx.gd`), buildings burn (`kburnable.gd`); flame and smoke are drawn, not simulated. Add: smoke as FogVolumes advected by the wind global so a burning quarter trails a plume.
- **rigid body physics** (partial). `RigidBody3D` is used only by carry and throw (`krator/interact/kcarry.gd`); debris and ragdolls are hand-integrated. That is a deliberate, deterministic choice. Add rigid bodies where the player touches things: thrown and dropped cargo, toppled crates, market stalls.
- **vehicle physics** (partial). Carts use a kinematic no-slip trailer model (`krator/wheeled.gd`), ships and trains follow splines; no suspension, no buoyancy. Right for simulated traffic. Add for anything the player drives: `VehicleBody3D` or ray-cast wheels for the motor-vehicles kit, and hull sampling of `Atmos.wave_height` for boats.
- **soft body** (missing). No `SoftBody3D`. The engine has it; little here needs it (tent cloth and awnings in wind could, at a cost per piece).
- **impact effects** (partial). Blasts are complete (flash, shock, sparks, dust, scorch decal). Melee slash and hit marks call into a licensed pack (`addons/slash_vfx`) that is not in the checkout, so they draw nothing (`krator/fx/slash_fx.gd:16-19`); there is no blood, and no footfall dust. Add: project-owned hit sparks by material pair, blood decals, dust at feet and hooves.
- **screen-space effects** (partial). Underwater and heat haze are full-screen passes. No damage flash, low-health vignette or hit direction marker in play (a per-figure flash exists in the lab). Add them on the same quad as the lens stack.

### Game feel

- **screen shake** (partial). Same item as camera shake (Post-processing): lab only. One trauma-based shake on the play cameras.
- **camera look-ahead** (missing). None. Add: lead the chase camera's target by velocity, and toward the destination when riding a cart or boat.
- **coyote time** (partial). 0.24 s in the kits inspector only; the main walker jumps only on `is_on_floor()` (`krator/world_walk.gd:432-438`). Add to the walker, with a jump buffer.
- **input buffering; animation canceling** (partial). A 150 ms combat buffer and a parry that can cut wind-up or recovery (`krator/combat/kcombat_brain.gd:268-313,565`). No jump or interact buffer and no cancel windows as clip data. Add: cancel windows on the clip records so dodge and block can interrupt by rule.
- **juice** (partial). Tweens on shield, dissolve and burn; callouts and burst rings in the lab only; no UI tweens in `krator/host_ui.gd`. Add: pick-up pops, coin and cargo counters that tick, a door thunk with dust, button feedback.
- **haptics / rumble** (missing). No `Input.start_joy_vibration`. One call per event once the pad is a real input: hits, blocks, cart ruts, thunder.
- **responsive controls** (partial). Five actions map to pad buttons with rebinding (`krator/interact/kinput.gd:17-21`), movement reads the default `ui_*` actions, and `project.godot` has no `[input]` section. No right-stick look, no pad jump, sprint or attack, no analogue walk speed (direction is normalised), no acceleration. Add: a full input map, analogue speed, short acceleration and turn smoothing.
- **easing curves** (partial). Smoothstep and exponential easing in code; `Tween.set_ease`/`set_trans` only in an addon. Add a shared easing helper and use it for camera moves, UI and doors.
- **squash and stretch** (practice). Animation principle; absent, and mostly unwanted on realistic bodies. Deploy lightly: UI icons on pick-up, the training ball, soft creatures (Gills, Stills) on impact, cargo sacks when dropped.

### Audio

- **spatial audio** (partial). `AudioStreamPlayer3D` for combat cues (an 8-voice pool, `krator/combat/kcombat_audio.gd:59-62`), station chimes and the monastery. Nothing else in the world makes sound: no water, crowd, creature, vehicle or weather. There is no bus layout; the combat pool asks for a bus `sfx` that does not exist. Add: the audio host that `core/audio/PLAN.md` step A7 names as owed.
- **occlusion / obstruction; reverb zones** (missing). Neither exists. Both are standard Godot: a ray from listener to source driving a low-pass, and `Area3D` reverb buses. The interiors already know their rooms (`kit_lighting` indoor split), so a reverb per room kind (hall, vault, cave, street) is data.
- **procedural audio** (partial). Tones are synthesised once into `AudioStreamWAV` (gong, bells, chimes, combat confirmations); no `AudioStreamGenerator`. Add: wind by the wind global, rain by intensity, fire crackle by cell count.
- **adaptive music; dynamic mixing** (missing). The logic is written and tested: `kmusic.gd` (stems, stingers, silences, combat escalation, duck commands) runs only under `godot/tests/audio/kaudio_test.gd`. Add: a host on `AudioStreamInteractive`/`Synchronized` and buses that obey the duck commands. `core/audio/data/music.json` has 5 pieces.
- **footstep surface detection** (missing). No footstep sound at all. The ground shaders already know the surface class; clips are owed (`core/audio/PROCUREMENT.md` P-FOLEY-1). Add: a foot-plant event from the clips, a surface lookup from the ground layer or the floor material key.
- **Doppler effect** (missing). Not set. One property (`doppler_tracking`) on the 3D players and camera; meaningful once trains, arrows and flyers have sound.
- **ambient soundscapes** (partial). Three soundscape records for Erehwon with hour and weather curves and a GDScript twin (`ksoundscape.gd`), played by nothing. Weather is silent: `krator/weather_volumes.gd:23` emits a `thunder` signal with the right delay and no listener. Add: the host, then a soundscape per biome and town.

### World building

- **data layers** (partial). No general layer system; each is ad hoc: construction stage by index-buffer slice (`krator/multikit_city.gd:1204`), ruin states, road overlays. Global seasons are built but unwired (`tests/clock/kseason.gd:60` has no caller), and there is no quest-state layer. Add: one layer registry (season, construction, ruin, quest, festival) that builders and props subscribe to.
- **landscape sculpting** (partial). Terrain ops in code at world set-up (`add_basin`, `add_step`, `add_scarp`, `set_carve` in `krator/xa_region_ground.gd`), and the scale model's edits in Python. No in-editor tool and no player terraforming. The outposts plan (the player's settlements) will want a runtime level-and-cut op.
- **spline tools** (partial). `Curve3D` in code for trains, boats and Hykkousoi forms; roads and rivers are polylines; no `Path3D` authoring. Add: curves for roads and rivers so bends are smooth and banked, and a small in-editor path tool for hero routes.
- **composition; leading lines** (practice). Practice. Rules exist for showcase views and dome sightlines (`VISUAL-BAR.md` pillar E, `godot/CLAUDE.md` rule 2), and some code keeps hero-camera corridors clear (`arid_east/ae_region_look.gd:318`). No leading-lines rule. Deploy: have `core/city` aim each avenue's axis at a landmark (palace dome, the Monolith at Pylon), plant tree rows and lamp lines along approach roads, and let rivers and walls run toward the gate, so the plan itself points the player.
- **color scripting** (partial). An hour-keyed colour script (`krator/sky_model.gd:338`) and per-weather grades are in place; the per-region table is empty (`xanadu/xa_look.gd:50-51`, "tuned later"). Deploy: a palette per region and story beat (Erehwon's lake cool and clear, Firebliss sulphur, the Rift ash) as the LUT item's data.
- **silhouette readability** (practice). Rules for landmarks, rock and trees (`VISUAL-BAR.md:38,80`); none for characters or enemies, and no Godot gate. Deploy: every culture's guard, merchant and hostile reads by outline at 50 m (headgear, weapon, cloak), checked by a black-on-grey shot.

### Performance

- **async compute** (partial). CPU work is threaded widely (`WorkerThreadPool` through `krator/kworkers.gd`). The one GPU compute job, the boids flock, runs on a local device with a blocking submit and read-back (`krator/kfauna_lod.gd:583-650`) and only the proto lab uses it. Add: run it on the main rendering device and keep results on the GPU; the same pattern then serves an FFT ocean and grass culling.
- **shader caching; PSO precaching** (partial). Same problem: first-use hitches. The game relies on Godot's own shader cache and pipeline precompilation; the project has no warm-up pass (`--town-prewarm` parses geometry, not shaders), though the perf tests do count pipeline compiles. Add: at load, draw one instance of every material and particle effect a region uses behind the loading screen.
- **variable rate shading** (missing). `vrs_mode` unused. The engine supports it on both GPUs here. It conflicts in spirit with MSAA and helps most on the expensive ground and water shaders at screen edges; try it on the `low` tier only.
- **overdraw reduction** (partial). Alpha scissor instead of blend on foliage, an opaque depth-prepass variant of the library shader, terrain occluders, an overdraw view in the look lab. Open: building occluders (see Geometry), grass and particle overdraw near the camera.
- **memory streaming** (partial). Chunks and towns build and unload on workers, with disk caches (`krator/kbuild_cache.gd`, `krator/cook.gd`). Scene switches block on a plain load (`krator/scene_loader.gd:48`), `ResourceLoader.load_threaded_request` is unused, and nothing evicts by a memory budget. Add: threaded scene and kit loads, and a VRAM budget that drops far kits' textures.


# 2. Already present

### Lighting

- **lighting in general**. `krator/look.gd` (tiers low / high / photo / legacy), `krator/sky.gd`, `krator/kit_lighting.gd`. Caveat: about ten scenes hand-set their environment and bypass the tiers (esper, skywatch, girder, mavs_refuge, skyroost, kits_inspector, catch_bowl, biome_testbed, xa_scene_base).
- **screen-space GI (SSGI)**. Godot's SSIL, on in `high` and `photo` (`look.gd:430,460`).
- **light leaking prevention**. Indoor layer 2 with sun cull mask 1 (`kit_lighting.gd:30,223,855`), box-projected interior probes, and `KratorKitLighting.split_indoor_surface`.
- **sky light; image-based lighting (IBL)**. `AMBIENT_SOURCE_SKY` with an incremental 128 px radiance map of the live sky (`sky.gd:77-92`), energy and colour by hour (`sky.gd:319-321`).
- **time-of-day lighting**. `sky.gd:207-216,307-325` drives sun, giantshine, fog and exposure from the clock; `sky_model.gd` is the colour script.
- **directional; point; spot**. Sun and giantshine (`sky.gd:93-97`); omnis throughout `kit_lighting.gd`, `lamp_pool.gd`; spots for door spill, temple lights, headlamps.
- **rect and area lights; LTC area lights**. `AreaLight3D` (Godot 4.7) as daytime door and window portals, at most two a building, unshadowed (`kit_lighting.gd:1016-1033`), and in `khykkousoi.gd:560`. LTC is the usual way an engine evaluates such a light: the same feature, not a second one.
- **light portals**. The same area lights standing in the openings. (In a path tracer a portal guides sky sampling; here it is the light itself.) The look keys `area_portals` and `interior_probes` are not read by the rig (hardcoded true at `kit_lighting.gd:352-354`), so their CLI switches do nothing: a wiring fix, not a missing feature.
- **emissive lighting**. Bulbs, halos and interior-mapped lit windows (`shaders/window_interior_map.gdshader`), plus `lamp_map`: every lamp of a town painted into one map and added as emission in the surface shaders (`krator/lamp_glow.gd`). Emissive surfaces cast real light only where SDFGI or VoxelGI is on.
- **practical lights**. Fixture rigs for 51 kits in electrified and traditional styles (`kit_lighting.gd:337,692,1204`), temple lights, hero stations.
- **clustered forward / deferred; tiled lighting**. Forward+ is clustered forward (`project.godot`, `config/features`), which is the modern form of tiled lighting. Godot has no deferred renderer; nothing here needs one. On top of it the project pools lights (48 nearest omnis, `lamp_pool.gd`; 128 in `walk.gd:462-480`) and fades whole buildings' rigs at 130-175 m.

### Shadows and occlusion

- **shadow maps; cascaded shadow maps (CSM); cascade blending; PCF soft shadows**. Four-split directional shadows with blend on in `high` and `photo`; distance 250 / 400 / 500 m, atlas 4096 / 8192, soft filter low / medium / high (`look.gd:401-421`). Lamps are almost all unshadowed (`kit_lighting.gd:862`); only pool heroes and temple lights cast. Past the cascades, a 22-step heightfield march shadows distant terrain (`klight_horizon`, open world only).
- **ambient occlusion (AO); SSAO**. SSAO on in every tier (`look.gd:426-429`), `AO_LIGHT_AFFECT` in the surface shaders.
- **baked AO**. Cavity in the packed normal map's alpha (`library_body.gdshaderinc:249`), character ORM, analytic room-corner AO, foliage crown AO.

### Reflections

- **box-projected / parallax-corrected cubemaps**. `box_projection = true` on the interior probes.
- **glossy reflections; specular highlights**. Roughness-filtered sky radiance and probes; GGX highlights in `klight_std()`.
- **Fresnel**. Schlick in `klight`, water (`water_still.gdshader:78,191`), glass rim, interior-mapped windows. `krator/world_import.gd:612` notes glass Fresnel is not yet in `library.gdshader`.
- **specular anti-aliasing**. Roughness raised from normal-map mip variance (`library_body.gdshaderinc:85-95`), plus the engine's screen-space roughness limiter at its default.

### Materials and surfaces

- **PBR; metallic / roughness workflow; GGX / microfacet BRDF**. The library shader (`shaders/library_body.gdshaderinc`, bound by `krator/kmat.gd`) with Burley diffuse and GGX in `klight_std()`. Metal is a per-material scalar, not a map.
- **clear coat**. Garments and armour (`kchar_figure.gd:4712`), shells, eyes, ice. Not in the main library shader: lacquer and glazed tile could take it.
- **anisotropy**. Characters only: `ANISOTROPY` with a flow map in `kchar_push_body.gdshaderinc:337-340`. Hair has no anisotropic shader yet.
- **thin-film iridescence**. An artistic view-angle palette, not physical interference: irid bark, petals, nacre (`shaders/bark.gdshader:252`, `foliage.gdshader:229`, `krator/hyk_shell.gdshader:336`).
- **translucency; two-sided foliage shading; transmission**. `BACKLIGHT` with a chlorophyll transmittance on foliage, grass and vines; back-face normal flips; screen-texture refraction in water, crystal and ice shaders.
- **albedo / base color; normal maps; roughness maps**. `library_body.gdshaderinc:17-23`, with a packed map (normal RG, roughness B, cavity A).
- **detail normal maps; detail textures**. A shared per-class array `k_detail_arr`, faded out by 6 m (`shaders/lib/detail.gdshaderinc`, `krator/kdetail.gd`).
- **parallax occlusion mapping (POM)**. Custom loop, 10 steps with refinement and 4-step self-shadow, faded 14-24 m, on in `high` and `photo` (`library_body.gdshaderinc:170-233`).
- **displacement**. Vertex displacement for water, lava, wind, terrain geomorph and capes.
- **triplanar mapping**. `shaders/lib/triplanar.gdshaderinc`; the Longsong interior bar locks it to world metres.
- **layered materials; material blending; vertex color blending**. Terrain blends two of six array layers by slope, wetness and altitude (`terrain.gdshader:300-352`); `es_ground` blends by vertex colour (wet, sand, salt crust). No painted splat maps.
- **texture atlases; tileable textures**. Texture arrays for ground, moss and detail; atlases for impostors and interior rooms; 1,164 tileable sets in `core/materials/library/`.
- **texture bombing / anti-tiling; stochastic texturing**. Same goal. Hex tiling with random rotation (`shaders/lib/hextile.gdshaderinc`, terrain) and a second offset sample on library surfaces (`shaders/lib/breakup.gdshaderinc`).
- **decals; deferred decals**. Godot's clustered `Decal` nodes do the job deferred decals do elsewhere: pooled ruts, puddles and worn patches (`krator/kdecals.gd`), scorch and frost marks in combat, stains in Girder and Mav's Refuge.
- **wear and tear / edge wear; weathering; grime / dirt masks**. Shader bevel with worn arrises; `kw_weather` adds run-off streaks, sun bleach, arid varnish, sand drift and a wall-foot splash band (`shaders/lib/weather.gdshaderinc`). All procedural; no painted masks.
- **wetness / rain puddles**. `atm_wet` darkens and glosses terrain and walls, with puddles on terrain and as decals (`terrain.gdshader:421-436`, `krator/fx/weather_cover.gdshader`).

### Geometry and detail

- **LOD; mesh simplification**. `ImporterMesh.generate_lods` in the cook (`krator/cook.gd:503`), `mesh_lod_threshold` by tier, mid and far character meshes, gltfpack and Blender decimation in `tools/`.
- **impostors; octahedral impostors; tree impostors**. Hemi-octahedral 8x8 baker (`krator/kimpostor.gd`, `shaders/octahedral_impostor.gdshader`) for streamed trees (`krator/world_stream.gd:1871`) and L-plants past 320 m. `tree impostors` is listed under Foliage and counted here. The Xanadu open world does not use them; its far woods are painted on the ground.
- **billboards**. Particles, labels, a few fixed-Y cards.
- **instancing; hierarchical instanced meshes**. 261 MultiMesh sites; spatial cells (`krator/cells.gd`), distance bands, grass rings, 96 m building chunks.
- **frustum culling; distance culling**. Engine frustum culling with `custom_aabb` where shaders move vertices; pixel-size and distance ranges in `cells.gd` and `shaders/lib/lod.gdshaderinc`.
- **bevel / chamfer edges; weighted normals; smoothing groups**. A shader bevel from a baked crease field (no extra triangles), real chamfers in the generators, area-weighted normals with a 24.5 degree crease weld in `tools/kit_pack.py:3748-3820`.
- **modular assets**. Kit packs, `core/modhouse`, `krator/modhouse/`, the building_kit addon.
- **streaming**. Chunked world streaming with floating origin (`krator/world_stream.gd`, `krator/xa_region_ground.gd`). Counted once here; see World building for the systems.
- **mipmapping**. Mipmaps generated in the cook; anisotropic filtering 8x / 16x by tier (`look.gd:331-338`).

### Atmosphere and sky

- **aerial perspective**. Engine fog aerial perspective 0.5 in every modern tier (`look.gd:456`) plus sun scatter. A fog blend toward sky colour, not integrated in-scattering.
- **height fog; exponential height fog**. Exponential depth fog (`sky.gd:89,324`) plus the project's own analytic exponential mist integrated along the view ray (`shaders/air_mist.gdshader:24-55`, `krator/kair.gd`) and a dust slab. The engine's `fog_height` is unused.
- **volumetric fog; froxel fog**. Same feature: Godot's volumetric fog is froxel-based. On in `high` and `photo` (`look.gd:445-455`) with FogVolumes for mist, spray, vents, smoke, the weather veil and fog banks.
- **god rays / light shafts; crepuscular rays**. From volumetric fog and the shadowed sun, with sun fog energy raised at low sun (`krator/kair.gd:97,191`); a few mesh shafts in caves. No screen-space radial blur, so none on `low`.
- **volumetric clouds**. Ray-marched, up to 128 steps, quarter resolution with temporal history (`shaders/atmos_volclouds.gdshaderinc`, `sky_clouds_ta.gdshader`). On in guari, oidong, skyroost and the Xanadu look; elsewhere the default is flat noise layers.
- **sky dome; star field / night sky**. A Godot `Sky` shader: gas giant with ring and eclipse, six moons, 64 catalogue stars, procedural field, nebula, galaxy band, meteors, optional aurora.
- **moonlight**. A second directional light, the giant's `shine` (`sky.gd:66,97-98,310-316`). It casts no shadows, so nights are shadowless outdoors: a possible addition if night scenes need grounding.
- **weather system**. `krator/atmos.gd` states and moving cells (`atmos_cells.gd`), climate-gated snow, dust and ash (`weather_control.gd`), lightning. `xanadu_open` defaults to clear.
- **rain / snow particles**. GPU particle box round the camera with heightfield collision and splashes (`krator/weather_volumes.gd`); distant rain shafts.
- **wind system**. A veering global wind with travelling gust fronts as shader globals (`atmos.gd:193,447-449`, `shaders/atmos.gdshaderinc`).
- **dust / haze**. Dust slab, saltation and dust devils (`krator/grit_fx.gd`), sky browning; used mainly by the Catch bowl.
- **heat shimmer**. Screen-texture distortion with an inferior mirage (`shaders/shimmer.gdshader`), off by default in the tiers; local fire haze (`krator/fx/heat_haze.gdshader`).

### Water

- **Gerstner waves**. Up to eight trochoidal waves with horizontal displacement plus a sum-of-sines field, with a CPU twin (`shaders/lib/water.gdshaderinc:21-82`, `krator/water.gd`). Boats do not sample it: they heave on a sine at fixed height (`krator/watercraft_spline.gd:214-226`), though `Atmos.wave_height` exists for it.
- **water caustics**. Procedural, in the clear-look still and flowing shaders and the underwater pass.
- **underwater fog**. A full-screen pass with per-wavelength absorption, scattering, distortion and a Snell window (`krator/underwater_fx.gd`).
- **refraction**. Still and flowing water and the lagoon; the open-sea shader has none.
- **foam; shoreline waves**. Jacobian whitecaps, surf, shoaling breakers and running swash where a shore grid is supplied; rapids and obstacle foam on rivers.
- **flow maps**. Baked velocity, foam and obstacle texture with two-phase advected normals (`shaders/water_flow.gdshader`, `krator/water_bake.gd`).
- **depth-based water color**. Beer-Lambert from the depth buffer on still and flowing water; a baked bed depth at sea.
- **wet surfaces**. Rain wetness on ground and walls; baked shoreline wetness in the biome ground shader.

### Foliage and nature

- **foliage wind animation; vertex wind**. Foliage, bark, realistic trees, sward and wildflowers sway on the global wind and gusts. `xa_bushes` and `xa_maquis` have no sway (`krator/SHADER-PARITY.md:66`).
- **grass instancing**. MultiMesh blade clumps in near, mid and far rings (56 / 124 / 196 m), built on workers (`krator/world_grass.gd`, `biome_testbed_grass.gd`).
- **foliage translucency; leaf backlighting**. `BACKLIGHT` with transmittance (`foliage.gdshader:309-311`).
- **alpha-to-coverage**. `ALPHA_ANTIALIASING_EDGE` under MSAA on foliage and library cut-outs.
- **procedural scattering; rocks and debris scattering**. Seeded per-cell scatter with slope, water, road and footprint masks for plants, flowers, understory and five rock types with LOD and collision (`krator/rocks/`, `krator/lplant/lplant_field.gd`).
- **biome rules**. `clim_at` (rain, temperature, lithology) drives rock and species choice; biome tables; Koppen classes for weather. The leaf-season globals exist but nothing sets them (`KSeason.set_globals` has no caller).
- **ground cover**. Sward, stones, twigs, litter and flowers underfoot (`world_grass.gd:19-23`, `shaders/underfoot.gdshader`).
- **landscape layers**. Six PBR layers in a texture array with hex tiling, strata, snow line (`krator/kground_layers.gd`, `terrain.gdshader`).

### Post-processing and camera

- **HDR rendering**. Forward+ renders in HDR; debanding on.
- **tone mapping; AgX**. AgX in every tier, contrast 1.25, white 16.29 (`look.gd:423-425`).
- **ACES; filmic tone curve**. Available and used in places: ACES is `sky.gd:88`'s default until a look applies; Filmic in the character lab. Alternatives to AgX, not additions.
- **bloom**. Godot glow, on in `high` and `photo` (`look.gd:439-444`); Xanadu uses soft-light with a luminance cap.

### Anti-aliasing and upscaling

- **MSAA**. 2x in `low`, 4x in `high` and `photo`; Xanadu capped at 2x.
- **FXAA; SMAA**. SMAA in `photo`; FXAA by flag (`look.gd:469`).
- **FSR**. FSR1 upscaling at 0.77 in `low`; FSR2 by flag. `fsr_sharpness` is never set.

### Animation and characters

- **skeletal animation; animation blending; state machines**. `Skeleton3D` built in code, about 200 clips a body, cross-fades (0.12-0.25 s), an 11-state combat machine in code (`krator/combat/kcombat_brain.gd:7-19`).
- **control rig; IK; procedural animation**. An ordered stack of bone passes after each clip: posture, look-at with limits, grip, two-hand IK, blade clearance, tail (`kchar_figure.gd:1736-1767,2269`); generated creature strikes and baked fauna gaits.
- **ragdoll**. The custom 15-point Verlet ragdoll, used in party combat (`krator/party/kparty_combat.gd:2521-2545`).
- **cloth simulation; secondary motion**. Verlet bone chains with body capsules, wind and gravity for capes, skirts and kilts; tassels, hanging props, tails, bow strings.
- **hair / groom**. Swappable mesh hair and beards that follow the morphs, tinted per record; shell fur for trim and coats (`kchar_fur.gdshader`).
- **facial animation; blend shapes / morph targets**. Text-to-viseme speech, speech-aware blinks, brow and grin shapes; one blend shape per morph (`krator/character/kchar.gd:744-855`). No audio-driven lip sync; few expressions.

### VFX and physics

- **particle systems; GPU particles**. `GPUParticles3D` for weather, grit, air; `CPUParticles3D` in combat; heightfield collision for rain.
- **destruction; fracture; debris**. Kit buildings cut at run time into chunks by plan cell and storey band, damaged by blast, ram, fire and lost support, falling as debris into rubble heaps at the angle of repose (`krator/destruct/`). Grid cuts, not Voronoi.

### Game feel

- **hit stop**. Per fighter, 0.045-0.07 s, without touching `Engine.time_scale` (`krator/combat/kcombat_links.gd:14-16`).
- **camera lag / smoothing**. Lerped chase camera with ray-cast collision (`krator/world_walk.gd:598-618`).
- **anticipation; follow-through**. Wind-up and recovery states timed from the clips, wind-up sounds, creature strikes that pull back and ease home; cloth and tassels trail.

### World building

- **world partition / streaming; open world streaming**. Ringed ground chunks with a 4 km floating-origin rebase, towns mounted and dropped by radius, baked horizon shells, station distance gates (`xanadu_open.gd`, `krator/xa_region_ground.gd`, `krator/world_stream.gd`).
- **procedural content generation (PCG)**. Layouts mostly laid offline, assembled at run time by `multikit_city.gd` `build_plan` (about 20 towns); streamed hamlets, camps, rocks, flora, modular houses and outposts built at run time.
- **level instances**. Kits as GLB packs instanced through MultiMesh; whole biome stations placed in the open world by their own builders. No nested `.tscn` authoring: scenes are thin script hosts.
- **road generation**. Draped road meshes, street strips and junction patches, a way graph with lane following, terrain levelled under roads (`krator/kroad_grade.gd`, `krator/kways.gd`).
- **set dressing; clutter / props**. Furnished storeys and street furniture (`xanadu/xa_furnish.gd`), 287 trailside set pieces, hero stations, the item catalogue, decals.
- **environmental storytelling**. As content: Ancient ship hulks, drowned wrecks, Esper's burnt plots and unfinished wall, cargo that is really there. Not yet tied to quests: `KQuestHooks` covers one site and `KQuestRun` has no game caller.
- **value hierarchy**. The rule (dark foreground, lit midground, luminous background, `VISUAL-BAR.md` pillar E) and the means (hour script, aerial perspective, mist).
- **scale reference**. 1:1 world-metre materials; 1.75 m figures and posts in inspectors and shot scripts.

### Performance

- **frame budget**. Caps in code (`look.gd:102-107`: 33.3 ms and 10 M primitives low, 16.7 ms and 20 M high) and a gate (`tests/xanadu_open_perf.gd`, 50 fps at 5 stops and 3 hours). Having the budget is not meeting it: the last full run on record passed 6 of 15 (`HANDOFF-OPEN-WORLD-PERF-2026-12-14.md`), before later optimisations. `godot/PERF.md` holds only headless numbers.
- **GPU profiling**. Measured GPU frame time and pipeline-compile counters in the perf harnesses, an ablation switch, a live HUD (`tests/perf/route_harness.gd`, `look_lab.gd:407-413`).
- **draw call batching**. MultiMesh cells, 96 m building chunks, 32 town shells in 32 draws, herds in one draw.


# 3. Cannot be added to the current setup

Each with the reason: an engine limit, the renderer, or the way the worlds are built.

### Lighting

- **baked GI; lightmaps; light probes; spherical harmonics lighting**. One family (LightmapGI, its probes, and the SH they store). The engine has it, but baking is an editor step on fixed geometry with UV2, and Krator's worlds are built by script at load, streamed, and lit by a moving sun and a second moving light. A bake per town per hour is not workable. Substitutes in place: interior reflection probes for ambient, room-corner AO, SDFGI.
- **irradiance volumes; DDGI; radiance cache; surfel GI; Lumen-style hybrid GI**. Alternative real-time GI methods. Godot 4.7 ships SDFGI (itself a cascade of irradiance probes), VoxelGI and SSIL, and none of these others. Writing one would be a renderer project in engine C++. SDFGI plus SSIL is the nearest hybrid available.
- **many-light sampling; ReSTIR; MegaLights-style stochastic lighting**. Stochastic many-light methods need ray tracing and a denoiser in the renderer (see Ray tracing). The project's answer to thousands of lamps is `lamp_map`, pooling and distance fade, which is the right one for this engine.

### Shadows and occlusion

- **virtual shadow maps**. Not in Godot. Needs a GPU-driven renderer with sparse shadow pages.
- **contact shadows; screen-space shadows**. Same technique. Godot 4.7 has no per-light contact shadows. `look.gd:369-397` already probes by name for a 4.8 property and will switch it on when the engine has it; nothing to do until then.
- **distance field shadows; distance field AO**. Godot exposes no per-mesh distance fields for shadowing. SDFGI's field is internal and feeds only GI (which does include some occlusion when SDFGI is on).
- **ray-traced shadows; ray-traced AO (RTAO)**. No hardware ray tracing in the renderer; see Ray tracing.
- **HBAO+; GTAO; horizon-based occlusion**. Other AO algorithms for the same result as SSAO. HBAO+ is NVIDIA's closed library; GTAO is not in 4.7. Godot's SSAO (an adaptive screen-space method) is the one on offer, and writing another as a compositor effect buys little.

### Reflections

- **Hi-Z SSR; stochastic SSR**. Variants of how SSR marches and samples. The engine picks its own; a project cannot choose between them short of replacing the pass.
- **ray-traced reflections; hybrid reflections (SSR with ray-traced fallback)**. No ray tracing in the renderer. What Godot does give is the non-RT hybrid: SSR, falling back to probes, falling back to sky.

### Ray tracing and path tracing

- **hardware ray tracing; ray queries / inline ray tracing; BVH; TLAS / BLAS; RTGI; RT reflections; RT shadows; RT translucency; RT caustics; path tracing**. The hardware is able (RTX 5060; the Arc 140T also supports it) but Godot 4.7's renderer has no ray-traced lights, reflections, GI or path tracer, and builds no acceleration structures for the scene. Whatever low-level ray-tracing calls `RenderingDevice` may expose, using them means writing and maintaining your own passes beside the engine's. That is a renderer project, not a game feature. The project does ray-march in shaders where it pays: clouds, fire, POM self-shadow, interior-mapped windows, the horizon shadow.
- **denoising; SVGF / temporal denoiser; NRD-style denoising**. Denoisers exist to clean ray-traced output, so they fall with it. The engine's only denoiser belongs to the lightmapper. The one home-made temporal filter is the cloud history pass (`shaders/sky_clouds_ta.gdshader`).
- **importance sampling**. A sampling method inside path tracers and environment filtering; the engine uses it internally to filter the sky radiance map. Nothing for the game to add.

### Materials and surfaces

- **tessellation; micro-displacement**. Godot has no tessellation or geometry shader stage and no micro-polygon displacement. POM plus real geometry from the procedural builders is the substitute.

### Geometry and detail

- **virtual geometry (Nanite-style); meshlets / cluster culling; GPU-driven rendering**. One family. Godot's renderer submits draws from the CPU and has no meshlet pipeline. LODs, impostors, far proxies and cells are the substitute, and they are in place.
- **Hi-Z occlusion culling**. Godot culls against a CPU-rasterised occluder buffer, not a GPU depth pyramid. Same result by another route (see occlusion culling).
- **virtual texturing; runtime virtual texturing; texture streaming**. None in 4.7: textures load whole. `GODOT-LOOK-PLAN.md` expects mip streaming with Godot 4.8. The project holds memory down with BC7, texture arrays, de-duplication (`krator/glb_tex_share.gd`) and the cook cache. The Terrain3D addon, which has its own clipmap, was only a spike.

### Post-processing and camera

- **local exposure**. Not in Godot. It would need a multi-pass compositor effect over the HDR buffer, which the look plan rules out. AgX's highlight roll-off and auto-exposure cover most of the need.

### Anti-aliasing and upscaling

- **TSR**. Unreal's upscaler. FSR2 is the equivalent on offer.
- **DLSS; XeSS**. Vendor upscalers, not in stock Godot 4.7. They would need a custom engine build or a third-party extension; FSR2 runs on both of this machine's GPUs.
- **frame generation**. Not in Godot 4.7.

### Animation and characters

- **strand hair**. Godot has no strand hair system (no groom asset, no strand simulation or strand shading). Mesh hair with an anisotropic shader, plus the existing shell fur, is the route.

### Audio

- **HRTF; convolution reverb; ambisonics**. Not in Godot's audio engine (panning and an algorithmic reverb only). They come with Steam Audio or a middleware (FMOD, Wwise) as an extension: a dependency and licence decision for the owner, not a build task.

### Performance

- **bindless rendering**. A renderer-internal design choice Godot does not expose. Texture arrays (`k_detail_arr`, `kgd_albedo_arr`) give the project the practical benefit.
- **render graph**. Godot has no user-facing render graph. Its hook is the Compositor and compositor effects, which `GODOT-LOOK-PLAN.md:251,524` decided against; a compositor cloud pass is noted there as later.


---

## How this was made

Five read-only sweeps of `godot/` by category, then spot checks of the look tiers and the engine classes in use.
"No caller" findings come from text search, so a call made through a method name held in a string could be missed.
Regional scenes with their own walker and camera code were covered by search and spot reads, not line by line.
