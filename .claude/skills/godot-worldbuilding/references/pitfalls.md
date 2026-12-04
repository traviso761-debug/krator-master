# Godot Worldbuilding & Kit Porting Pitfalls Catalog

Read the relevant section before modifying roof helpers, curved geometry, colliders, UVs, interiors, or sky shaders.

## 1. `vnShedRoof` & `vnGableRoof` 90° Double-Rotation Trap (`69c-vern-helpers.js`)
- **Symptom**: Tiled/corrugated shed or cross-gable roofs stick out 90° sideways into courtyards or slope downward into the tall back wall.
- **Root Cause**: `vnShedRoof(x, y, z, w, d, rise, ry, ...)` ALWAYS places `w` along local eave (`X`) and `d` along local slope (`Z`, high at local `-z`, low at local `+z`), then rotates by `q = vQ(ry, a, 0) = R_y(ry) * R_x(a)`. Passing `(alongZ ? D : L, alongZ ? L : D)` alongside `ry = ±Math.PI/2` rotates `(L, D)` twice!
- **Exact Orientation Table**:
  - `ry = 0`: `w` along world `X`, `d` along world `Z`; **HIGH at `-Z`**, **LOW at `+Z`**.
  - `ry = Math.PI`: `w` along world `X`, `d` along world `Z`; **HIGH at `+Z`**, **LOW at `-Z`**.
  - `ry = +Math.PI/2`: `w` along world `Z`, `d` along world `X`; **HIGH at `-X`** (lean-to on `+X` side of building), **LOW at `+X`**.
  - `ry = -Math.PI/2`: `w` along world `Z`, `d` along world `X`; **HIGH at `+X`** (lean-to on `-X` side of building), **LOW at `-X`**.
- **Rule**: Always pass `(eave_len, slope_span)` for `(w, d)` regardless of `ry`, and raise the back rubble wall / high-side posts to `y0 + rise - 0.05` so there is zero air gap under the high edge.

## 2. Parametric Apse/Dome Winding vs. `KratorKitLighting.split_indoor_surface`
- **Symptom**: Missing triangular wedges or horizontal ring gaps on tent apses (`tnRoundend`), domes, or curved roofs in Godot even though vertices exist in the `.glb`.
- **Root Cause**:
  1. In Godot 4 Vulkan `SurfaceTool`, outward front faces wind **clockwise**: `((v1 - v0).cross(v2 - v0)).dot(outward_N) < 0`.
  2. In `kit_lighting.gd`, `split_indoor_surface` classifies faces with downward normals (`ny < -0.82`) inside enclosed bounds as indoor ceilings and moves them to Layer 2 (`library_interior.gdshader`). If an exterior curved roof or tent apse has inverted `du × dv` normals, its upper rings get stripped from exterior Layer 1!
- **Rule**: Enforce outward normals (`tnOutFlip` / CW winding assertion `inverted == 0`) on all parametric shells, and exclude single-sheet cloth/tent families from indoor ceiling splitting.

## 3. Tangent `BoxMesh` Landings Against Circular Decks (41 cm Chord Gap vs. Z-Fight)
- **Symptom**: Straight rectangular stair landings meeting circular rotunda/tower decks either Z-fight violently when overlapped inward or leave a `30–45 cm` crescent gap at the corners when pulled outward.
- **Rule**: Build circular decks and stair landings on the **exact same `N`-gon angular grid** (`u = k * TAU / 56`) using snapped annular sectors (`_add_annulus_sector_snapped`) with `r_in == R_deck_top` and `y_top == y_deck_top`, plus curved helical stair ribbons sharing bit-identical rim vertices (`0.000 mm` gap, `0.000 mm` overlap). Trim orthogonal `BoxMesh` side walls by `d - 2.0 * wall_thick` so corners never Z-fight.

## 4. Solid `CylinderMesh` Caps Blocking Open Vaults & Domes
- **Symptom**: Walkable rotunda/observatory interiors show a flat stone/brass disc overhead instead of the star-vault or dome ceiling, or upper-deck secondary turrets poke down through lower ceiling vaults.
- **Rule**: Every cornice ring, azimuth roller track, or gallery deck above an open hall must use a hollow annulus (`_add_annulus_ring`), and upper turret inner radii must clear lower vault radii (`R_vault < R_turret_inner`). Verify with upward interior raycasts in tests.

## 5. Single-Sided `ConcavePolygonShape3D` Wall Walkthroughs & Threshold Traps
- **Symptom**: First-person walker walks straight through `20 m` brick drums/pilasters, or gets stuck at doorway steps / caravanserai courtyard gates (`ynRootSkirt`, `jjHospRing4`).
- **Root Cause**: `create_trimesh_shape()` builds `ConcavePolygonShape3D` with `backface_collision = false` (paper-thin one-way triangles), decorative pilasters left `collide = false`, and wide courtyard plinth rings (`50 m` across) have centroids near `(0, 0)` that evade small radius filters round the gate while their outer rim blocks `y = 0.90 m` at the pishtaq threshold.
- **Rule**: Use volumetric `BoxShape3D` ring segments, `CylinderShape3D`, or convex shapes (`collide = true` on pilasters; `backface_collision = true` on any remaining concave shape). Test AABB/triangle intersections against portal boxes (not mesh centroids!) when carving doorway passages, keep threshold steps walkable (`<= 0.35 m`, walker step-up `0.62 m`), and run kinematic `CharacterBody3D` walk tests from street to summit.

## 6. Godot 4 `BoxMesh` `3×2` UV Atlas, World-Metre Masonry & Swinging Door Grain
- **Symptom**: Giant `1 m+` bricks on walls, pinched marble bands on `CylinderMesh` columns, off-center window muntins on `BoxMesh` panes, or wood grain "swimming" across doors as they swing open.
- **Rule**:
  - Static masonry/marble: use a `1:1` world-metre triplanar PBR shader (`1.92 m` tile = `0.24 × 0.08 m` brick courses; `2.40 m` marble eliminates cylinder UV seams).
  - `BoxMesh` UV shaders (e.g. casement windows): normalize Godot's `3×2` face UV layout via `vec2 face_uv = fract(UV * vec2(3.0, 2.0))`.
  - Swinging `KDoor` leaves: bind **object-UV** PBR wood materials (not world triplanar!) and place 3D joinery hardware (hinges, studs, coffered panels, knockers) inside an inverse-scaled container `Vector3(1.0 / lw, 1.0 / lh, 1.0 / lt)`.

## 7. Longsong Interior Standard, AgX Linear Colors & Native Krator Signage
- **Symptom**: Blocky solid-color bookshelves/tables, washed-out sRGB vertex colors, blown-out electric-looking night windows, or immersion-breaking English `Label3D` signs (`"GRAND EPHEMERIS LIBRARY"`).
- **Rule**:
  - Bind Longsong's PBR sets (`books.*` with `4 * gap` spine tiling, `rug.*` `0..1` bordered carpets, `mandala.*`, `gilt.*`, `wood.*`) and build multi-part articulated furniture (mezzanine catwalks, ladders, turned legs, canopy beds, interlocking alternating-90° `TorusMesh` chandelier chains).
  - Linearize sRGB palette colors before writing vertex/shader albedos under `TONE_MAPPER_AGX`, and keep pre-industrial oil-lamp window emission warm and moderate (`night_glow ~ 0.45–0.55`).
  - Generate normal-mapped in-world plaques using canonical syllable/glyph parsers from `lore/tongues-of-krator.html` (`0` English `Label3D`s in-world).

## 8. Upward Sightline Occlusion ("Did We Lose the Dome?")
- **Symptom**: A rooftop dome (`rad = 9.5 m`) recessed `5 m` behind a `R = 14.6 m` parapet looks fine from orbit/aerial angles but completely vanishes behind the parapet when viewed at `~45°` from approach stairs below.
- **Rule**: Check `dy / dr` grazing sightlines from ground approaches; raise crowning domes on a tall cylindrical **tambour drum** (`~4.5–5.0 m`) with smaller setback (`~2.5 m` walkable catwalk), contrasting patinated copper/gilt finishes, and `[0..PI/2]` upper-hemisphere meridian ribs (never full `360°` `TorusMesh` rings plunging below `y = 0`).

## 9. Physical Load Paths, Natural Mesas & Gravity-Fed `core/water`
- **Symptom**: Overhanging "cake-stand" terrace slabs, floating ceremonial orbs, pumped tower waterfalls, or flat static teal discs in fountains.
- **Rule**: Ground lower wings on broad natural bedrock mesas with inward-stepping upper spire tiers; suspend hanging orbs/lamps from physical rood-beams and rods; feed streams from cliff-foot contact springs/stepwells; and wire all fountains through `godot/krator/kit_fountains.gd` (`water_still.gdshader` + `fountain_jet.gdshader`).

## 10. Telescopic Sky Shaders: Barber-Pole Shear Wind-Up & Earth-Like Clouds
- **Symptom**: At `35×` telescope zoom (`FOV ~1.9°`) on `Day 46+`, planetary clouds shred into ~50 diagonal barber-pole stripes, show 8-bit contour bands near the terminator, or look like stretched Jovian belts instead of Earth clouds.
- **Root Cause**: `lon + uDayCount * 0.55 * cos(2.2 * lat)` accumulates `26+ radians` (`4+` full wraps!) of equator-to-pole shear by `Day 48`; finite-differencing an 8-bit `sampler3D` amplifies `1/256` quantization steps; and `P.z * 3.4` stretches clouds horizontally.
- **Rule**:
  - **Zero unbounded differential shear**: use pure rigid rotation `lon + mod(day_t * omega, TAU)` + bounded oscillatory Rossby waves (`A * sin(day_t * w) * cos(lat * k)`) + bounded circular 3D phase orbits `(cos t, sin t)` so `Day 0`, `Day 48`, and `Day 10,000` are 100% stripe-free.
  - **32-bit quintic noise & isotropic `1:1:1` Earth morphology**: use analytic 32-bit quintic gradient noise (`swGradNoise3`) + billow FBM (`swBillowFbm`), hemisphere-accurate Coriolis comma cyclones with dry slots and trailing cold fronts, and cast dark cloud drop-shadows (`surf_alb *= mix(1.0, 0.25, cov_sun_offset)`) onto seas and continents below.

## 11. Kit Bundler Sealer Arity & `NaN` Guard (`tools/kit_pack.py`)
- **Symptom**: `SyntaxError: Identifier '<X>_MATLIB' has already been declared` or `Parse JSON failed ... got 'NaN'` in `<kit>.glb.json`.
- **Rule**: Match exact upstream helper signatures in sealers (e.g. `vnStall(x, z, ry, c)` takes `c` at arg 4, not `w`), emit `var <X>_MATLIB = {};` only when `88y*` is absent from `base_map`, and always pass `allow_nan=False` to `json.dump()`.

## 12. Giant Occultation (`30°` Disc) & Daytime Planet Solvers
- **Symptom**: Almanac/eyepiece presets aim at a moon hidden behind Krator's `30°`-wide Gas Giant (`radius = 15°`) or at an outer planet in bright noon sky during solar conjunction.
- **Rule**: Read `diaDeg * 0.5` from `sky.json` for Giant occultation tests, require `sunAlt < -2°..-10°` in planet clock solvers (stepping to the nearest favorable elongation day), and re-solve unocculted hours when stepping `< Day` / `Day >` in eyepiece mode.

## 13. Vertical `BoxMesh` Windows on Tapered / Battered Conical Drums
- **Symptom**: A triangular brick/stone wedge slices through the bottom-center of casement windows on inward-tapering towers (`R_bot > R_top`) or battered Tibetan/Xanadu walls, or exterior helical stair soffits clip through mid-wall sills/lintels.
- **Root Cause**: A vertical `BoxMesh` placed at `r_cone(y_mid)` ends up *inside* the wider lower cone at `y_bot` (`r_cone(y_bot) > r_cone(y_mid)`), plus cylinder chord sagitta eats into shallow frames at the window centerline.
- **Rule**: Pitch every window and pilaster assembly by the exact wall batter `-atan2(r_bot - r_top, drum_h)` at `r_cone(wy)`, frame it with deep jambs (`>= 0.35 m`) plus projecting sills/lintels so glass stays uniformly `>= 6–11 cm` proud from sill to lintel, and skip bays crossed by exterior staircases.

## 14. Vulkan `pow(0, k)` NaN Bloom Fireflies, `1,000 km` `float32` ULP Ribbons & `KCOAST` Narrow Arms
- **Symptom**: Giant white HDR bloom balls ("fireflies") on rock/foliage silhouettes, `24 cm` rectangular step ribbons or blue-sky reflection bands on flat salt pans at `1 m` AGL (`x > 500 km`), `2 km` terrain quad diagonal creases, pinched-shut `1–2 px` lake arms, or coastal towns excavated `50+ m` below saved camera heights.
- **Rule**:
  - Never compute triplanar weights with `pow(abs(wn), vec3(4.0))` (`log2(0) -> -Inf/NaN` on Vulkan/SPIR-V); use pure multiplication `wn2 = wn * wn; tw = wn2 * wn2`, disable MSAA `ALPHA_ANTIALIASING_EDGE` on constant-UV untextured cutouts (`dot(dtx,dtx)+dot(dty,dty) < 1e-10`), cap `Environment.glow_hdr_luminance_cap = 5.5`, and sanitize `hint_screen_texture` reads (`isnan`/`isinf`).
  - Pass `8192 m`-snapped camera-relative coordinates (`v_cam_rel`), wrap noise cell integers `mod(i, 4096.0)`, sample `FORMAT_RF` heights via `4×4` `texelFetch` C2 cubic B-splines, differentiate C2 Gaussian Voronoi bisectors for salt ridges, and guard grazing perturbed normals (`dot(n, V) >= 0.14`).
  - In `KCOAST` (`catch_bowl_coast.gd`), separate `<= 10 px` tarns and `1–2 px` narrow channels (`arm_mask`) from wide Gaussian arcs, and restrict foreshore beveling on elevated dry land (`h_raw >= lv + 1.5`) to `0..160 m`.

## 15. 5-Lineage Kit Material Stamping, `_KP_WIN` Scope & Indoor Layer-2 Splitting (`kit_pack.py`, `kit_lighting.gd`)
- **Symptom**: Chalk-white untextured kit `.glb`s, `ReferenceError: KNLV / CM / hnRoom is not defined` in sealed bundles, `SyntaxError: Identifier 'TEX' has already been declared`, or black exterior walls when `library_interior.gdshader` (`Layer 2`) is active.
- **Rule**:
  - Stamp `m.userData.fam = fk` across every lineage material registry (`MAT`, `_XAK.MAT`, `_KB.MAT`, `HYKB.MAT`, `MP.MAT`, `AV.MAT`, `JMAT` via `JJ_LIB_FAMILY`, `NOMAD.MAT`, `FAMMAT`) *before* `proto()`/`kbake()`, guarded by `try {} catch {}`.
  - Bind core globals non-destructively (`var X = (typeof X !== "undefined" && X) ? X : _KP_WIN.X;`), omit `24-tex-def.js` whenever `20-textures.js` is loaded, normalize `userData.doors` to an `Array`, and derive stilt `habY0` from vertical wall-area histograms.
  - Set `SHADOW_CASTING_SETTING_DOUBLE_SIDED` on exterior structural meshes, group per-building `OmniLight3D`s atomically (`BuildingLightSet`), and move only strictly interior triangles (`dist_outer > 0.55 m`) onto sun-masked `Layer 2` so single-ply outer walls stay sunlit outside.

## 16. Vehicles, Vessels & Mechs: Sail Canvas, Color Space, Bind-Pose UVs & Waterlines (`vehicles_pack.py`, `vehicles_loader.gd`)
- **Symptom**: Muddy purple/green Ring Sea sails missing heraldry, `2–3×` darkened textured hulls, washed-out catalog/canal props, stretched mech knee textures, or ships hovering `2–15 m` above the sea.
- **Rule**:
  - Overwrite `rsSail` wind-flutter vertex colors to `1.0` and rasterize 2D `<canvas>` sails/banners/carrier decks to `gen_tex/*.png` (`LIB_CUTOUT`, `tint: false`).
  - Convert sRGB-authored kits (`KCANAL`, `catalog`, `plants`) via `srgbToLin()`, multiply linear albedo by `1.0 / max(0.05, pow(mean, 2.2))` for greyscale detail packs, and explicitly apply `roughness_k`/`metal` on `mapOnly` packs lacking `nrcMap`/`roughnessMap`.
  - Compute `SkinnedMesh` box UVs *before* CPU skinning (`sw.array[i*4+k]`), demultiplex `motor-vehicles` `aDetS` & lamp UVs per triangle, rotate `+X`-bow vessels (`ringsea`, `KCANAL`) to `+Z`, and preserve `y = 0` sea-level draft (`waterline: true`).

## 17. Multi-Biome Exports & GDScript 4.7 Value-Type / UI Traps (`export_biome_testbed.py`, `biome_testbed_*.gd`)
- **Symptom**: Playwright multi-tab export hangs forever on `window._ready`, shrubs spawn inside sloped rivers, grass turns white on snow/sinter, `dict[key].append(x)` loses all elements, or Inspector labels print `"<null>"`.
- **Rule**:
  - Launch 1 active tab per separate Chromium browser (`--disable-renderer-backgrounding`) with `init=[harness.STAGE_HOOK]` and station-level `biomes/*/stations/*/tex/pack.json` resolution.
  - Match `KData._grid` diagonal barycentric heights (`fx + fz <= 1.0`), rasterize `KratorWater` river ribbon meshes into the water mask, clamp ground RGB `<= 0.36` before grass root blending, and convert raw `MultiMesh.buffer` colors via `_srgb_to_lin3()`.
  - In GDScript 4.7: `Packed*Array` inside a `Dictionary` is returned **by value** (re-assign `dict[k] = arr` after `.append()`!), guard `null` before `str(v)`, cast `JSON.parse_string` numeric arrays with `int()` before `==`, call `remove_child(ch)` before `queue_free()` on single-frame UI refreshes, use `StandardMaterial3D.metallic_specular` (not `.specular`), and avoid self-capturing `Callable` lambda reference cycles.

## 18. `GODOT-LOOK-PLAN` Shader, Bevel, Cook & Zero-Untextured-Surface Laws (`library_body.gdshaderinc`, `KratorLook`)
- **Zero Untextured Surfaces**: Every world, kit, furniture, prop, trailside, and character surface must bind real PBR textures (`albedo` + `normal` + `roughness`/`ORM`) — never bare `COLOR_0` vertex colors or `keep=0` grey washes.
- **Opaque Depth-Prepass Separation (`C5`)**: Writing `ALPHA` anywhere in a Godot 4 Forward+ `spatial` shader ejects the surface from the opaque depth prepass and early-Z rejection. Keep opaque surfaces on `ALPHA`-free shaders (`library.gdshader`, `kchar_push.gdshader`) and isolate `ALPHA_SCISSOR_THRESHOLD` inside dedicated `*_cutout.gdshader` variants.
- **Edge Beveling (`R1` & `crease_uv2`)**: `setForm({chamfer})` chamfers boxes/beams into 44 triangles on the original 24 vertices (`0` vertex growth on indexed batches), **except** rendered/plaster/limewash walls (which abut in one plane and would show grooves if chamfered). For UV-mapped trims, buckles, and structural quads, encode `[-1..+1]` boundary distance in `UV2` (`crease_uv2` + `edge_bevel` in `library_body.gdshaderinc`) for zero-triangle normal beveling + arris wear.
- **Godot 4.7.2 `BINORMAL` Sign & Specular AA (`M2`, `M10`)**: In Godot 4.7.2 `spatial` shaders, `BINORMAL` runs opposite the screen-derivative `B` (`vec3 n_comb = TANGENT * n_ts.x + BINORMAL * (flip_v ? -n_ts.y : n_ts.y) + N_geom * n_ts.z`), and glossy normal-mapped metals/lacquer/tile require mip-variance roughness widening (`m1_rough_aa`) to prevent distance shimmer.
- **Cook Cache & Deterministic Frame Comparison (`GODOT-LOOK-HANDOFF §6`)**: Windowed runs populate `user://krator-cook` (~250 MB/place; bypass with `KRATOR_COOK=0`, clear via `tools/cook.gd -- --clear`). Pin `--fixed-fps 10` and identical warmup frame counts when comparing wind/water A/B screenshots, and never glob-delete tracked `.gd.uid` files.

## 19. Embodied Settlement Sims, Split-Axle Vehicles, Rigged Beasts, Coupled Flora/Weather & 3rd-Person Avatars (`sw_sim_layer.gd`, `sim_crowd.gd`, `player_avatar.gd`)
- **Zero Placeholder Box NPCs or Box Carts**: Never leave blocky fallback `MultiMeshInstance3D` stickmen or box carts visible (`citizens_mmi.visible = false`, `carts_mmi.visible = false`, `visible_instance_count = 0`). Size rigged `KCharFigure` pools + cultural caravaneer/trader actors from `peoples.json` (`northern_pass_caravaneers`, `sasquatch`, etc.), lazy-spawn seasonal visitors (e.g. Equinox *Silent Moot* traders) only during active calendar windows, gate random `SOCIALIZE` visits to seasonal pavilions off-season, call `sim_crowd.flush_spawns()` on clock/batch jumps, and verify `off_bed_sleepers == 0` + `0.00000` goods/money ledger residual.
- **Split Rotating `WheelAxle`s, Bridge Snapping & Sequential Headway**: Center split wheel meshes on local `WheelAxle` `(0, r, z)` (`min_y = 0.00 m`) rotating by `d_dist / r`, apply `yaw_offset = PI` on `-Z`-authored carts (`fellgang_vardo_wagon`, `hl_rep_hand_cart`), pitch chassis to road grade, and snap Y onto bridge decks (`SpringStreamBridge`) as well as terrain. Stagger departing convoy `lead_d = lerpf(min_lead, vtot, vu)` so trailing wagons never stack at `u = 0`, assign disjoint depot lanes per convoy, and place vehicles **sequentially (`0..N-1`)** via `_is_vehicle_slot_clear` (`>= 4.6 m` from buildings, `>= sep_req` from `0..b-1`) + deterministic road-aligned fallback scan — never multi-pass pairwise relaxation, which ping-pongs on the final pass or clamps vehicles back together against cliff walls.
- **Runtime `GLTFDocument` Sharing Rule (`fauna_rigged.glb` OOM Trap)**: Never call `PackedScene.pack()` + `instantiate()` on a runtime `GLTFDocument.generate_scene()` tree whose `ImageTexture`s have empty `resource_path` — Godot duplicates uncompressed textures per instance and crashes with `mem_new is null` OOM. Keep one hidden template `Node3D` in-tree (`_FaunaDraftTemplates`) and call `tmpl.duplicate()` so all hitched draft beasts (`yak`, `mule`, `donkey`, `bactrian-camel`) share 100% of `Mesh`, `Skin`, `Material`, `Texture2D`, and `AnimationLibrary` resources.
- **Eyepiece Ergonomics, Coplanar Marble & 3rd-Person-Only Player Avatar**: Inset marble/masonry soffits `0.02–0.04 m` inside parapet faces to prevent distance Z-fighting; clear NPC held hand props (`{}`) + calibrate ocular height during telescope peering; ban non-humans and giants in playable Character Creator presets (`user://character_presets.json`); and keep the player avatar visible **only in 3rd-person walk mode** (`visible = false` in 1st-person, fly cam, and eyepieces).
- **Coupled 3D Biome Flora, Settlement Grass & Snow/Weather**: Pair 3D `bark.gdshader` multi-limb trunks with `foliage.gdshader` wind crowns across all plant growth stages (no trunkless cones or stick plants), populate unpaved settlement lawns/orchards/courtyards/verges with wind-animated 3D grass (masked off roads, footprints, indoor floors, and water), pair tight `cam + (0, 8, 0)` snowfall emitters (`restart()` on toggle) with surface snow accumulation, and batch static citadel/door joinery (`< 1,600` `MeshInstance3D`s).

## 20. Godot 4.7.2 `global_script_class_cache.cfg` Binary-Search Sort & PowerShell `--` CLI Quoting
- **Symptom**: `Parse Error: Could not resolve external class member` on a valid `class_name` subclass, or `--shot-batch="C:/..."` opening an idle window instead of saving screenshots and exiting.
- **Rule**:
  - Godot 4 binary-searches `.godot/global_script_class_cache.cfg` `list=[...]` by `"class"` name. Any manual insertion out of ASCII alphabetical order breaks binary search for `class_name` base classes (`KratorItemCatalog`); always sort `list` strictly alphabetically by `"class"` (or run `--headless --path godot --import`) and verify edits in `~3 s` with `--headless --path godot --check-only -s res://<script>.gd`.
  - In Windows PowerShell 5.1, unquoted `--` is eaten as PowerShell's own stop-parsing token and `--shot-batch="C:/..."` retains literal quote characters inside `OS.get_cmdline_args()`. Always invoke `'--'` `'--shot-batch=C:/...'` and `.trim_prefix("\"").trim_suffix("\"")` on CLI path flags.
## 21. Indoor Fixture Visual Layers (`layers = 3`) & Multi-Worktree Git Hygiene
- **Indoor Fixture Lighting (`layers = 3`)**: Monastery, citadel, and building interior setpieces/stations placed in Godot scenes must set `visual_instance.layers = 3` (lit by both outdoor sun layer `1` and indoor `KInteriorsLight` layer `2`) so recessed vaults never render pitch-black.
- **Multi-Worktree Cleanup Safety**: Before removing any Git worktree (`git worktree remove`), check merge ancestry (`git branch -a --contains HEAD`) and uncommitted files (`git status --porcelain`). If a worktree shows massive `D `/`??` counts from a wiped `.git/worktrees/<wt>/index` or ` M` on `.glb`s from post-commit `.gitattributes` `filter=lfs` rules, restore the index (`git read-tree HEAD`) and verify `git cat-file blob HEAD:<path> == disk_bytes` before removal, unlink only verified `.uid` sidecars so standard `git worktree remove` enforces cleanliness, and preserve local `refs/heads/*` branch refs.

## 29. Open Worlds at Sphere Scale: Floating Origin, Ring-Bake Reuse & Flood Seeding (`xa_region_ground.gd`, `bake_xanadu_ground.py`, `xanadu_open.gd`)
- **Symptom**: walker and camera jitter or collision misses hundreds of km out; a caldera or crater lake drawn dry or filled to its rim; becks running uphill across a carved river; a reused ring bake's scene throwing on a town's own `ground.json`; a new open world crashing in `es_host` with no town.
- **Rule**:
  - **Two frames.** Keep the walker, camera and whatever is built round them in a LOCAL frame within `4 km` of zero; put the ground's chunks, collision, water and towns under ONE anchor node at `-origin` (scene frame). Snap `origin` to `64 m` so `anchor + chunk corner` is exact in float32 and nothing shifts under the walker at a rebase. Sample the ground with `local_h(x, z) = height_at(x + origin.x, z + origin.y)`; on a rebase move every local root by the returned delta in the same frame. Prove it: at `400 km` the local float32 step is `0.0001 m`, the scene frame's `0.031 m`.
  - **Reuse the EH ring lineage by folder, not by copy.** `eh_region_ground.gd` reads its bake from `idx_dir` and the scene frame from `data_dir` (a town's station): a new region only points both. A station's `lakes` may carry only a `box`: take the box centre for `x`/`z`.
  - **Seed the priority flood at the model's lakes as well as the box edges** (`H < wlev - 0.5`), or a caldera lake is raised to its spill (Erehwon's: `421 m`). Cap a closed hollow's laguna at a few metres over its floor: the flood's fill there can be hundreds of metres (the Rift floor's `640 m`).
  - **Carve rivers on a running minimum** of the raw ground downstream (`np.minimum.accumulate`), eased over a bank; then check the baked ground along every river never stands above its bed, with the uncarved ground as the negative.
  - **A module that reads `argv`/env at import** (the EH bake reads `--box=`) must be loaded with its own argv and env, then both restored, or it throws on the host's box name.
  - **`SceneTree` tests**: the scene's `_ready` runs after `_initialize` returns; read its members lazily in `_process`. Type-infer with `floorf()`, not `floor()` (Variant).
  - **A scene with no town** (ground-only milestones) must not reach `es_host._update_minimap`'s town read: guard it.
  - **One floating origin per scene**: the ground's (`xa_region_ground.gd`: rebase at 4 km, a `rebased(delta)` signal) is the scene's; a party frame or game mode (section 28's) follows that signal rather than rebasing on its own, or the two origins drift apart.
  - **A windowed probe never stalls the main thread for seconds** (a synchronous ring settle after a 50 km jump): Windows ghosts the window and Godot stops drawing, while `_process` keeps ticking at the frame cap. Settle over frames, and fail a measurement whose `Engine.get_frames_drawn()` did not advance.
  - **Perf on the ground alone**: with vsync off on the RTX lane, the nine settled rings (448 chunks, ~1.4 M primitives, ~160 draws) run well over 50 fps; measure p50 and the 1% worst frame per stop and hour, not a mean.