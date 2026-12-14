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

## 22. Headless Tests, GUI Input & Git-Ignored Test Data (`godot/tests/*.gd`; sweep 2026-12-03)
- **GUI clicks miss in headless tests**: headless windows are `64x64` and ignore `root.size`. Set `root.content_scale_size = Vector2i(1600, 900)`, `content_scale_mode = CANVAS_ITEMS`, `content_scale_aspect = IGNORE`, then `root.push_input(ev, true)` (`tests/party_spawn_test.gd`, `esper_mouse_test.gd`).
- **A panel looks dead**: a full-rect `MOUSE_FILTER_PASS` catcher on a higher `CanvasLayer` (`party_hud.gd`, layer 20) takes every click before the spawn panel (layer 6). Put clickable panels above the HUD's layer.
- **Mouse look dead over panels**: `_unhandled_input` alone is swallowed by any panel under the cursor. Start the drag on press in `_unhandled_input`, follow motion and release in `_input`, capture the mouse while dragging (`esper.gd`).
- **`_ready` never runs / `position` read on Nil**: a node added to a host not yet in the tree gets no `_ready` (`_marker` made in `_ready`). Adding the host to root inside `_initialize` enters the tree only on the first frame: wait one frame.
- **Tests that pick "first in the list" or "last standing" break** when a party member or a supply item with a new `kind` is added. Pick by side or name.
- **Headless shots of a town**: let the clock run a few minutes so citizens reach their seats; follow a proven test path (the Rigo test's 10:00 setup).
- **Test data is git-ignored**: character pieces and kit packs must be hard-linked in (`godot/tools/link_pieces.py`; the full 79 kit packs are in `krator-stage8\godot\data\kits`, not `krator-integration-2`; the union of `krator-garments` then `krator-stage8` is ~32k files; the Bus Wizard's pieces were only in `bowl-site-plans`). Without the pieces, figure tests **skip**: many "Godot passes" were load/parse only. A test wanting box townsfolk (`esper_test`) failed because rebuilt kit packs no longer hold them: check a pack's contents before blaming the code.
- **Switching to a baseline commit to compare tests leaves the class cache stale**: run `--headless --path godot --import` again.
- **`captives_test.gd` hangs headless when a session's shell starts it** (6.5 h and 29 min on 2026-12-03, stopped by PID): run it under a timeout.

## 23. Frame Budget: Double Posing, Citizen Scans & Crowd Knobs (`skywatch.gd`, `sim_crowd.gd`; sweep 2026-12-03)
- **Figures posed twice per frame** (animation, IK and cloth twice, clips at double speed; party members, heroes, the player avatar; FIXED e24fec4a6): Godot turns `_process` back on at ready, so `set_process(false)` before adding the figure does nothing. Switch it off after the figure is ready.
- **Measure scripts first**: Battered Isle's cost was scripts, not GPU (GPU 3-12 ms, p95 31-54 ms; after the fix 8.8-15.0 ms on the RTX lane). The perf test prints a per-frame breakdown; `skywatch.gd --perf-after-load=<s>` with `_pmark(key)` gives a per-part budget (found the crowd pool using 2/3 of every frame). Compare per-part script ms (`perf_us`), not total fps: frame times drift with other sessions' CPU load.
- **Never scan all citizens (5,000) per frame or per panel refresh**: the host panel read town status 5x a second (now 1x); cache lookups such as hero-to-citizen.
- **Far heroes' feet slid**: far/off-screen heroes update every 4th frame with cloth held, and the clip step was clamped to 0.05 s. Play long steps in 0.05 s slices (FIXED).
- **Crowd knobs, per host**: `cloth_hero_dist = 0` and `near_ik_max = 8` took Skywatch's crowd step from 26-29 ms to ~2 ms (17 to 42-44 fps at noon); crowd dressing 3-4x faster in 90469e997.
- **Benches vanished inside rooms** (FIXED 962a13c76): a town furniture `MultiMesh` drawn as one is culled by its centre. Split it into 40 m cells.
- **Loading screens**: `krator/load_screen.gd` + `scene_loader.gd` (`loading.tscn`) run one step per frame and await 2 frames before each blocking step; a scene declaring `LOAD_STEPS` + `_load_step(id)` is staged; `ResourceLoader.load_threaded_request` drives the files bar. Pages without `LOAD_STEPS` show one "Building" step.

## 24. Sim Layer Clocks, Carts & Vehicle Spacing (`sw_sim_layer.gd`, `es_sim_layer.gd`; sweep 2026-12-03)
- **Walkers walk in place under a held sky clock** (`clock_rate 0`, `moving = true` mid-path): gate the drawn "moving" on the sim clock having advanced this frame (`es_sim_layer.gd` `time_moves`).
- **Skywatch re-snaps the whole sim** (`jump_to_clock`) when the sky moved >12 min since the last frame: a test or shot that sets the clock must also set `sim._last_sky_abs_min`.
- **Idle carts crept**: one field for "trip ends" and "wait until" (`travel_end_min`). Keep the drawn arrival (`arrive_min`) apart from the state-machine timer.
- **Carts teleported on arrival**: the route ended at the depot's road node while the cart is drawn in a bay 10-45 m away. Route into the bay (`_route_cart`, `_bay_way`).
- **100 m vehicle jumps**: a spacing pass moved a vehicle to the nearest free slot. Vehicles in opposite lanes or parked side by side don't conflict: test lateral offset (`_veh_conflict`).
- **Probes**: `tests/skywatch_bays_probe.gd` rays every approach leg at 0.6 m and 1.5 m; `tests/skywatch_vehicles_probe.gd` counts units moving >6 m between 3 s looks (teleports).
- **Cargo seats**: `_cargo_seat()` derives a vehicle's bed from its mesh (level-face area per 3 cm bin) instead of a hand-set `cargo_pos`.
- **Draft beasts wear every pack**: fauna models show every `Slot_Tack_*` mesh at once; hide them on a harnessed beast. Fixed in Skywatch only (`_spawn_draft_beast_instance`); open in other hosts that duplicate the `fauna_rigged` protos.
- **Twin sims roll the same**: `krator/crime.gd` `hash01` matches `core/simulation/77-sim-6-crime.js` value for value.
- **Balance tests must bracket the threshold**: the coffer (288 kg) is above one sister's lift (199 kg) and below the pair's (338 kg).
- **Test pay-outs directly**: the Kamal raid test's town broke the raid, so the pay-into-pack code never ran.

## 25. Combat, Party & Items (`kcombat_*`, KCaptives, party hosts; sweep 2026-12-03)
- **One owner per phase for `fighter_down`**: the knock-out/waking step and KCaptives' fallen both reacted. The fight owns it while it runs, KCaptives' `keeper` after (eba6bda84). Check every host that listens to combat signals (esper, battered port).
- **A fallen fighter stood back up** (FIXED 12-02): a blow already landed resolved later. Close pending blows on fallen fighters. A test that "passes on luck" means check the edit applied (an Edit with mismatched indentation silently didn't).
- **"Previously freed instance"** (FIXED 12-03): a raider freed from memory (one being carried too) stopped end-of-fight handling. Purge freed bodies.
- **Hotkey clashes**: P was the polity key in all eight settlements; check clashes across settlements before binding.

## 26. Battered Port Sites: Yards, Quays & Moved Lots (`settlements/battered-port`; sweep 2026-12-03)
- **Rock-cut yards live in the shared site formula**, so the web page and the Godot ground match; `test-bp-town.js` checks each building sits on its yard.
- **`clearOfWays` slid the docks 100 m along the quay ways** and put berthed ships inside moved quays. Quays are walls cut into the bench: exempt them.
- **Moved lots carry `movedFrom`**, and bakes must pass it through (the lot copy had dropped it). Sim place lookups follow it; the remap in `60-bp-sim.js` applies only to named places (FIXED).
- **Run the page verify on a port too**: it found inside-out roads (FIXED).

## 27. Open as of 2026-12-03
- Skywatch builds in one blocking 88-116 s pass (town 21-27 s, sim 19-21 s, citadel 4-17 s, figures 9-11 s): bake town and citadel to `.scn` at build time, threaded load, distance-sliced pieces. The first seconds spike `sim.vehicles` to 95-124 ms: build caravaneer figures and cargo props in the "sim" load step. Esper is ~20 s to first frame.
- With `sim_crowd.far_mesh_dist = 22`, `skywatch_test`'s summit E check finds no talkable person after a camera hop (`sim_crowd.gd` `_far_swap`, `npc_talk.gd:356`): force the pool reassign on a big viewer jump.
- `skywatch_unrest_test` "eases back over some days" fails (grumble 35/100), already at 9a8597cdf (`_tick_unrest`, `unrest.relieve`/`pushback`).
- Esper's `party_test` fails at line 316 with `godot-unity`'s ground; `seats_test` (4) and `godot_native_kits_test` (2) fail on `godot-unity`'s tip, likely git-ignored data.
- Party Yard looted clothing stays drawn; Esper's fallen leave no lootable bodies; NPC thieves are not wired to KCrime; Esper's carry-the-fallen shot works ~50% of runs (party members often down).
## 28. Game Mode, Floating Origin & Sim-Rolled Fights in a Coarse Open World (`krator/game_mode.gd`, `xsphere/xs_party.gd`)
- **One dev/game switch, not one per scene**: `KGameMode.attach(host, {dev, game, dev_camera, game_camera, on_change})` (F9, `--mode=game`) hides dev panels and the tuner, swaps camera and HUD, and never touches the sim, which the host steps in both modes. Prove a toggle with `KGameMode.digest(state)`: step two copies of a scene side by side on a fixed `dt`, toggle one (twice, mid-fight too), and assert equal digests; the negative is an `on_change` that moves the party or holds the clock.
- **Drawn ground, not the height grid**: on a coarse terrain mesh (4 km triangles) stand feet on the mesh's own triangles (`a,b,c` / `b,d,c` at the mesh step, times the vertical exaggeration), never a bilinear sample of the grid: the two differ by up to 343 m on the Xanadu sphere.
- **Floating origin for a party in a 1000 km world**: keep the party in a frame node at `origin` with `y = 0` and draw the world root at `-origin`, so party globals stay near zero and altitude-based fog and height lookups stay right; rebase only when idle (not in a fight or a haul) past ~3 km, shifting children, things, paths and the camera together. Nodes that write `global_transform` themselves (watercraft, caravan splines) break under the root offset: hide them in game mode or move them onto local transforms.
- **Sim-rolled fights**: roll an encounter from a hash of (source, game hour, 2 km cell), never from a draw count, so an hour replays; fight it with `KPartyCombat` near the player, and hand the outcome back as a ledger row and news (count the dead and the out-cold apart). After a fight on the march, hold the march until the player says go on, or the camera loses the fallen.
- **Band outfits**: dress a band from `godot_native_peoples.json` with `culture "bandits"`, `preset_kind "pc"` and the outfit `tier`, then `sanitize_preset`; the fallen of a fight belong to `KCaptives`' keeper, not to the combat board.
- **Housekeeping**: a new `class_name` needs `--headless --path godot --import` before `-s` tests see it; a bash heredoc turns `"\n"` in GDScript into a real newline (use the Edit tool).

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

## 30. Headless `core/engine` GLB Exports: `KMAT.pack` Stubs, `SV_LIB` Aliases, Double-Scaled UVs & `tint.keep` (`vehicles_pack.py`, `vehicles_loader.gd`)
- **Symptom**: Exporting a `core/engine` collection (such as `resources.glb`) via `tools/vehicles_pack.py` silently collapses 50+ packed mineral textures down to 6 fallback materials (`stone`, `earth`, `plain`), leaves `plain`/`brass`/`bone`/`iron` untextured in Godot, double-tiles UVs, or turns crystal prisms and brine pools opaque.
- **Root Cause**:
  1. `kit_pack._seal_core_engine` omits the base64 `26-matlib-pack.js` sidecar, so `KMAT.packed(KIT.pack, fam)` returns `null` when `27-mat.js` runs in Node, `MAT[k].map` stays `null`, and conditional helpers like `resK(k, fb)` fall back to `'stone'`/`'plain'`.
  2. Engine fallback keys mapped in `SV_LIB` (`plain -> 'stone'`, `brass -> 'goldm'`, `bone -> 'alabaster'`, `iron -> 'ironm'`, `sand -> 'qsand'`) stamp `mud.fam = 'plain'` while `tex/pack.json` keys by `SV_LIB[rawFam]` (`'stone'`), so `vehicles_loader.gd` `_get_pack_families` misses them unless mapped through `SV_LIB`.
  3. Once `KMAT.pack` metadata is registered before `27-mat.js`, `TILE[k] = L.scale[0]` already divides `30-geo.js` `emit()` UVs by `L.scale[0]`, so writing `uvScale: [1 / F.scale[0], 1 / F.scale[1]]` into `cmat.userData` divides UVs a second time in Godot.
- **Rule**:
  - Inject lightweight `KMAT.pack(packId, ...)` metadata (with a `1×1` PNG data URL plus real `lib`, `scale`, `metal`, `tint.keep`, `tint.mean` from `tex/pack.json`) immediately before `core/engine/27-mat.js` in headless Node exporters.
  - Resolve `packFam = SV_LIB[rawFam] || rawFam`, set `uvScale: [1.0, 1.0]` whenever `27-mat.js` already scaled `TILE[k]`, apply `gain = 1 / max(0.05, pow(mean, 2.2))` *only* on tint-normalized sets (`0 < F.tint.keep < 0.85`; keep `gain = 1.0` on untouched `keep === 0` full-colour mineral maps), and set `glass: rawFam === 'glass' || rawFam === 'water'` (`nonStructural: true`) while preserving `pieceCount` invariants expected by `godot/tests/vehicles_test.gd`.

## 31. Modular Kit Roofs, Facade Readability, Zero-Copy `materials.json` & Export-Time Godot Beveling (`kit_pack.py`, `multikit_city.gd`, `kits_inspector.gd`)
- **Curved Roofs, Gables & Eye-Level Soffits (`core/engine` `psurf`)**:
  - Single-sided `psurf` roofs with shallow pitches (`< 0.9 m` rise on tall towers) backface-cull and vanish from street eye level (`y = 1.6..5 m`), straight triangular `poly`/`box` gables leave sky gaps under sagged/exponential (`v^0.76`, `sin(PI*u)^p`, gonjong, inverted-hull) roof curves, and linearly interpolated bargeboards float off curved eaves.
  - Always emit an underside soffit (`flip` inverted, `-0.04 m` offset), plot gables as double-sided `psurf` meshes evaluated from the **exact same curve function** as the roof, lock bargeboard endpoints via `surfPt(u, v)`, and bridge circular oculi inside elliptical barrel vaults with a masonry/bronze spandrel annulus (`r_in = oculusR` out to `(hw, rise)`).
- **Facade Axis & Wall-Fountain Readability (No Blind-Door Niches or `cyl`+`sph` "Mannequins")**:
  - Leading a grand central stair into a door-sized blind arch (`~1.6 x 3.0 m`) against unbroken masonry while shoving the real doorway off-axis — or placing a human-height tapered cylinder topped by a sphere (`cyl` + `sph`, `~2.0 m`) inside a wall arch — reads immediately as a blocked-up doorway with a faceless mannequin.
  - Align the primary portal directly on the approach-stair / roof-oculus axis (splitting interior rooms front/back `czF`/`czB` rather than left/right when a full-width reception hall is needed), split continuous dado bands cleanly around portal jambs, and build wall fountains as low waist-high basins (`r ~ 0.7 m, h ~ 0.55 m`) with a water surface, wall-mounted relief spout plaque, and angled water stream under flanking windows.
- **Zero-Copy `<kit>/materials.json` `srcTex` Binding in Godot**:
  - Kits that share committed `.webp` packs via `<kit>/materials.json` (`"srcTex": "<tex_dir>:<src_fam>"`, e.g. `chichani`, `ringsea-pirates`) have no `tex/pack.json`, and their surface family keys (`tuff`, `cantera`, `hkShell`, `blitrit`) differ from donor pack keys (`int_tuff`, `maCantera`, `shellchime`, `filigree_purple`).
  - `kit_pack.py` `export_kit_glbs` must fall back to `<kit>/materials.json` when `tex/pack.json` is absent, and `multikit_city.gd` `_upgrade_kit_scene_materials` must resolve each `srcTex` (`<tex_dir>/pack.json[src_key]` merged with `materials.json`'s `lib`, `scale`, `tint`, `metal`).
- **Export-Time `TEXCOORD_1` Beveling, Orthogonal `TANGENT`s & Safe JS Edge Keys**:
  - `GLTFExporter.r128.js` maps `uv2 -> TEXCOORD_1` and `tangent.toUpperCase() -> TANGENT` (`VEC4`). Pre-baking coplanar face-edge `[-1..1]^2` bevel coordinates into `uv2`, Gram-Schmidt unit `tangent` frames (`|T| = 1, N.T = 0, tw = +-1`), `1:1` metre box UVs on zero-UV opaque parts (cloning cached `cmat` before setting `uvMetres = true`), and gentle curved-dihedral normal welding (`dot >= 0.91`, keeping `90 deg`/hex/oct/12-gon arrises sharp) in-place *after* `KCITY.constructKeys` activates `M10` `mesh_tangents` and zero-triangle bevels without altering `sorted.index` build quantiles or hitting GDScript's 75k-vertex runtime cap.
  - Never pack 3D quantized vertex/edge keys with JS bitwise `<<` (signed 32-bit overflows on large arcologies); use string keys `'qx|qy|qz'` in a `Map` and float64 safe-integer edge keys `min(a, b) * 16777216 + max(a, b)` (`< 2^53`).
- **Godot 4.7.2 Inspector Shadow Atlas, Placards & Per-Kit `.gitignore`**:
  - Set directional shadow atlas size via `RenderingServer.directional_shadow_atlas_set_size(size, true)` (never `vp.directional_shadow_atlas_size`, which fails on `Window`), and offset lot `Label3D` placards to the front-left corner (`x - max(2.6, pw * 0.38), y = 1.32`) so `[Door]` cameras stay unobstructed.
  - Never leave `dist/*.html` in a kit's local `.gitignore` once added to `PORT-BASELINE.json` or `gallery/build_gallery.py`, and declare `CORE_TAKEN = ('rand', 'tags')` in any `build.py` delegating to `settlements/iziz/build.py --kit` so `check_core_use.py` passes.

## 32. Mechanical Load Paths on Siege Engines, Trailside Shrines & Hero Stations (`godot/tools/_station_joint_audit.py`)
- **Symptom**: Wheeled artillery/wagons with hollow wheel rings (no hubs, spokes, or axle-trees), pent roofs hovering above posts without wall-plates/rafters/ridge-beams, trebuchet ballast boxes floating in front of A-frames without hanger straps, unstrung ballistae or floating windlass drums/lathe carriages/clock escapements, surgical lamp booms floating above masts, or hanging shrine lanterns/censers floating outside eaves corners.
- **Root Cause**: Clearance-only sweep checks (`min_clr >= 2.2 cm`) reward floating pivots with large gaps (`14–35 cm`), while omitting secondary structural joinery leaves sub-assemblies visually disconnected in close-up renders.
- **Rule**:
  - Run `audit_station_16_phases_connected(sid, root)` (`godot/tools/_station_joint_audit.py`), enforcing **both** `max_joint_gap <= 4.5 cm` at rest between every `Pivot_*` and `Base` **and** `>= 1.8 cm` 16-phase uniform triangle-surface sweep clearance outside the bearing/pintle/cable mask (`_non_joint_mask`).
  - Give every wheeled carriage hubs + radial spokes + cross-axles/sills; frame pitched roofs onto posts via wall-plates, rafters, king-posts, and a ridge-beam; suspend rams, cages, sheaves, and trebuchet counterweights with explicit V-chains, bolted clevises, and iron hanger straps; seal shrine/palanquin wall seams with corner colonnettes and eaves outrigger brackets; and put liftable litters/stretchers on separable `Prop_*` child nodes (`set_detachable_prop_lifted`).

## 33. Kit Packs, Rooms, Navmesh, Flora Libraries & Long Test Cycles (sweep 2026-12-07)
- **Kit packs**:
  - `kit_pack.py --export-glb xanadu` without `--only` exports every proto (183 protos, 310 MB); the committed pack is a 70-proto subset. Restore the `.glb` and its `.glb.json` from HEAD, or pass the subset.
  - After a merge of `main`, the commit-time stale-pack test dates every kit (82 of 87 read stale). Re-export only the kits the merge diff names: `tools/kit_pack.py --export-glb <kits> --variants 1`.
  - `tools/kit_rooms.py xanadu qiblai --out godot/data/xanadu/rooms/xanadu-rooms.json --pack ...` rewrites only the rooms whose records moved. Diff the file against its old copy per key (`json.dumps(item, sort_keys=True)`) to prove no earlier item's rooms or `hollow` flag moved.
  - A rooms probe that counts a single-plane jali or glass panel as a wall face calls open rooms solid (seven modular houses read shut). The fix on `claude/xanadu-modular-plan-982fd6` skips materials matching `jali|glass|glaze`; `qb_gate_market`, `qb_hall_decree`, `qb_monastery`, `xa_caravanserai` and `xa_rich_c` still probe partly solid and may share the cause.
  - Kit packs are git-ignored: without `godot/data/kits/xanadu.glb` (and its `.json`) the village rooms test sees 0 rooms and fails with no clear message. Hard-link them in.
- **Door leaves must be named**: a leaf baked into an unnamed `InstancedMesh` or merged mesh can't be told from wall, so a player's open-door raycast and the navmesh treat the doorway as sealed. Name leaves `door leaves <item>` and set `userData.doorLeaves`, as core/door does (Xanadu's `kbake`, fixed in 68e19c295 on `claude/citadel-asbuilt-fixes-f037b1`).
- **Walker against placer agent**: the placer's agent is 0.25 m, the Godot walker's capsule 0.30 m. A baked walk 0.28 m from a 0.3 m plinth let the walker step on it (under the 0.42 m step) and catch on the shaft (Longsong's Hall of Pillars, `oidong_test` 100/101). Rule: **fixture = drawn footprint + (walker radius − placer agent)**.
- **Navmesh tile size**: bake on 80 m tiles. A 160 m tile over Longsong's palaces passes Recast's vertex limit and bakes empty.
- **Flora libraries**:
  - Read a library's prototypes from the glb with no GPU: parse the JSON chunk and each item's `POSITION` accessor min/max, with `world.json`'s material kinds, to get per prototype (`0|sp|var|lv`) its parts and their y and radius extents in seconds (about 25 lines).
  - Re-export after a nursery fix: core/world's nursery kept one `BIO.host.obstacles` list for every prototype grown at the stage origin, so one prototype's rocks made the next tree's `limbOk` refuse its boughs (bare trunks, floating crowns). Fixed in 1e1daed80 (`claude/xs01-terrain-d60096`); every library exported before it may carry the fault (`godot/data/oidong-flora`, ehighlands, isle-demo).
  - Foliage shadows: the cost was shadow-map fill from alpha-tested leaf cards over 4 cascades of an 8192 atlas, not shading (an `IN_SHADOW_PASS` alpha-only branch gained little). What paid: only hero trees within 80 m cast, through their mid prototype as a `SHADOWS_ONLY` proxy with the hero drawn shadow-off; atlas 4096; heroes past 110 m drawn as mid (53.0 / 51.8 / 51.4 fps in xanadu_open). Check every scene with alpha-tested foliage and shadows on (ov_flora, erehwon_vale, ehighlands_open, esper, Battered Isle).
- **A shader A/B needs a noise floor**: shoot new, new and old at the same camera and hour, and compare new-against-old with new-against-new (wind alone gave a mean of 7.9 per channel). Swap the old shader in inside try/finally, so it is always restored.
- **Long cycles**:
  - Write the cycle as one resumable script with steps (build, regions, rverify, export, nav, tests), a `-From` parameter and a C: free-space gate before each step, so a stop at the 20 GB floor resumes where it stopped.
  - Run Godot tests headless one at a time under a timeout (`Start-Process` with `WaitForExit`): `oidong_test` needs about 2400 s and times out at 900.
  - `godot -s` with no import in a fresh worktree (no `godot/.godot`) hangs silently (4 s of CPU in 10 minutes) rather than failing: run `--headless --path godot --import` first, and again after any new `class_name` (`KratorHamletRooms`).
- **`.uid` files**: `main` tracks 401. A branch committing its own script's `.uid` follows the repo's practice; don't strip tracked ones out of a merge (the rule is about stray untracked ones).

## 34. Open as of 2026-12-07
- `ehighlands_world_test`: TeethUpper / TeethLower carry a plain `StandardMaterial3D` with no albedo texture ("Zero untextured opaque non-metal StandardMaterial3D surfaces"); it predates the megalith and hero merges. Any test running that audit over scenes with the character figure, and any GLB from `godot/data/characters/pieces`, may fail the same way.
- Megalith follow-up a85dcbe5d (new SHAPE footprints for `kerf_grid` and `gouged_chevron`): the world tests were not rerun (C: fell under the floor). Unchecked: spacing where those kinds are placed, and the worlds that place them untested (the_pile, lizardman_town, tiguantin/tv_archive, hill_talei, warden/wd_cliff_builder).
- `XaFurnish` (`godot/xanadu/xa_furnish.gd`) fits no bed in some small upper bedrooms beside the stairwell: 5 of the 72 modular entries, 42 of Erewhon's laid lots. Every Godot town furnished by it may show it (lake towns, Qiblai, Gihon). **Fixed for the modular menu in eb83f32e6** (pre-turn plus retry, `_occupy`); Erewhon's 42 lots short of beds is a sim question (households against rooms), and furnishers copied from `XaFurnish` (Erewhon's interiors, `es_interiors`) may still drop beds.
- `godot/tests/erewhon_test.gd` fails "Lake Town 'boatyard'" (massing=2) and "Lake Town 'great-isle'", on the old and the new pack (six fails on 2026-12-08, pre-existing: the same with the old files).
- Longsong's navmesh misses `base.k-2.*` and the keepers' cells (bake on 80 m tiles; see section 33).

## 35. Water Parity, Cut Walls, Kit Pack Files & Headless Tests (sweep 2026-12-08)
- **Water parity between an imported page and the region's lakes**: don't restyle the page's lake. Remove it and run the region's laguna on to where the page's ended, clipped by the page lake's own outline (an arch dam's edge is a curve: read it from the export's water polygon, `xa_dam.lake_edge`). Reparent matched pools under `region.water_node` so the wind pass chops them too (xs01, 1431b0cca on `claude/xs01-terrain-d60096`, not on `main` yet).
- **Clip a heightfield-free water sheet at a curve** cell by cell with Sutherland-Hodgman on a signed distance (`xa_region_ground._clip_f`, `_lake_clipped`): whole cells past a line draw a band of water out of a dam's face.
- **A straight dark or light line across a lake is usually a cliff's shadow** (`water_still` is lit and takes shadows), not a seam: list every water mesh whose AABB covers the spot before hunting a join.
- **Remove an export's rock buckets by material map** (`strip_rock`, `ROCK_MAP`) rather than recolouring them to the ground.
- **Sheer cut walls corrugate as geometry**: an oblique 309 m step inside one 8 m cell zigzags along the grid (pale corrugated planes). Lay the walls back wherever they need not be sheer (`DAM_D0..D1`, `DAM_IN_RUN`), and set `strata_k` on every open site's ground look (the Xanadu sphere lacked it). The fix was in xs01's working tree, uncommitted, with RTX shots pending; the pattern recurs wherever a fill or cut jumps to a level at a hard |u|.
- **Kit room probes on single-faced walls**: call a room open if at most one ray has an odd hit count OR at most one ray's first hit is a back face; odd-count alone read single-faced plaster rooms as solid (`tools/kit_rooms.py`, 62a32460d).
- **The kit pack's data file is `<kit>.glb.json`** (`xanadu.glb.json`, not `xanadu.json`): with only the `.glb` hard-linked the village rooms test sees 0 rooms and fails. Link both.
- **A typed read of a region Variant hangs a headless test**: `var lc: Color = region.get("lake_colour")` when it is a Vector3 prints SCRIPT ERROR and the process never exits. Read Variants untyped, convert, and stop a hung test by PID.
- **Validate every shape an optional Array parameter accepts**: `add_laguna` stored a clip only for size 3, so a 4-element clip was ignored (all wet).
- **Godot shot runs exit 255 for leaked RIDs at exit** even when every shot saved: read the "Saved" lines, not the exit code.
- **Scope a test to what still needs it** and say why in the test: the plateau "nothing floats" check, written before the sheets were removed, blocked a valid change.
- **The Godot walk graph follows the bake**: `export-godot-sim.js` reads `interiors-bake.json`, so Godot tests run before the re-export test the old graph (Longsong).
- **`--check-only --script` reports false compile errors on scripts that use autoloads** ("Identifier not found: Atmos"). A scratch `extends SceneTree` script loads scenes in `_initialize()` after `await process_frame`, not in `_init()`; a scratch probe that opened xanadu_open never exited after `quit()` and held the lane lock 29 minutes: run scratch probes under a timeout (the integration round, 2026-12-08).
- **Copy a peer's generated bake instead of re-baking**: sphere 01's gitignored terrain (`godot/data/xanadu-ground`, 2.2 GB, of which 1 GB of `.npy`/`.npz` intermediates the runtime never reads; `xanadu-drawn`, `-strip`, `-corridor`) came over with `robocopy /E /XF *.npy *.npz` in minutes against about 40 minutes of CPU. Prove the bake is current first (Abora's `lake_level` in `xanadu-drawn/index.json` equals floor + 0.45 x (rim_low - floor), the new fill formula).
- **Krator.exe**: smoke-test it under the rtx lock with the flag of the world you changed (`Krator.exe --xanadu-01`, wait 90 s, check KratorHost responds, read godot.log). Sharing the GPU with other sessions' verifies lost the device (Vulkan breadcrumb errors, BLIT_PASS/UI_PASS); it ran clean under the lock. `app_userdata/Krator/logs/godot.log` is shared with every session's Godot tests: attribute errors by the rotated copies' timestamps.
- **A merge alone does not change what the exe opens**: the owner's "Xanadu Sphere" row opens `xanadu_sphere.tscn`, while sphere 01's work was `xanadu_open.tscn` with `--drawn`, which no row or flag opened. A gallery row passes options through `"args"` (`gallery_nav.gd`, the `native:xanadu-sphere-01` row; `xanadu_open.gd` reads them), since a scene reading only `OS.get_cmdline_user_args()` can't get them from a row; bake folders with an `index.json` are auto-listed as streamed regions unless in `SKIP_DIRS` (2b7dcd808 on `claude/merge-1205`, not on `main` yet). When a peer says "in Godot", ask which scene and flag the owner launches.

## 36. Porting a Page's Town and Arcology onto the Open World's Ground (Theodiga, `claude/theodiga-port-ee8ddd`, 2026-12-08)
- **A kit pack is two files**: hard-linking only `godot/data/kits/*.glb` into a fresh worktree leaves out the `.glb.json` sidecar. `KratorMultikitCity.ensure_kit` then finds no prototypes and draws every lot as a massing box, with no error (Theodiga's 405 of 405). Link both files: `Get-ChildItem <src>\godot\data\kits -File` covers them. **It could also hide** in any worktree that hard-linked packs by `*.glb` (the "Godot kit packs" memory note), and in every town test that checks only `lots_placed`: check `massing_lots == 0` too.
- **A variant missing from the pack draws as massing in `es_town` subclasses**: `es_town.build_buildings` loads only the `key#v` the lots name (`city.only_protos`). `multikit_city` falls back to `key#0` for a missing variant, but `#0` was never loaded unless some lot asked for it. Fix in the town's `load_data`: set `v = 0` where the pack's `.glb.json` `prototypes` lack `key#v` (`xanadu/xa_theodiga_town.gd`). **It could also hide** in Esper, Solta, Mantis, Erehwon and every `es_town` subclass. `erewhon_test`'s "Lake Town 'boatyard'" massing=2 (section 34) fits this cause.
- **`es_town.repo_root` is empty unless the scene sets it**: a subclass built outside `esper.gd` or `xanadu_open.gd` reads library textures from `/core/materials/...` and logs a load error for each. Set it in `_init`: `ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")`.
- **Never hold the main thread while a `WorkerThreadPool` build loads resources**: a test that waits on `is_task_completed` in an `OS.delay_msec` loop deadlocked for its 600 s timeout. Let the frames run, polling from the test's `_process` (`tests/xanadu_dam_test.gd` `_town_poll`), and give a mount an `auto` switch so the scene's camera does not re-mount what the test dropped. **It could also hide** in any test of `ehighlands_open`'s `_update_towns` or any other worker mount.
- **No trimesh colliders in the open world**: `xanadu_open_test` fails "no trimesh colliders" on any `ConcavePolygonShape3D`, and a building's own test won't catch that unless it looks. Collide a floor polygon as convex prisms instead: `Geometry2D.decompose_polygon_in_convex`, each piece a `ConvexPolygonShape3D` of its top and bottom points (`xa_theodiga.gd` `slab`: 1,799 prisms for 208 storeys, with the stairs still climbed). Check for `concave == 0` in the building's own test. **It could also hide** in any interior builder that collides its floors as faces (`create_trimesh_shape`, `set_faces`).
- **A worker-built town can hang the exit**: `xa_theodiga_mount.gd`'s `WorkerThreadPool` build makes RenderingServer calls (kit GLB loads, textures) that wait on the main thread. When the scene quits mid-build, the exit never ends (`godot/tools/theodiga_town_ground.gd` wrote its files and hung; with `--no-dam-town` it exits in 101 s). For now the mount does not auto-start under a headless `DisplayServer`. The real fix: do no RenderingServer work in the worker's half. **It could also hide** in `ehighlands_open.gd` `_update_towns` and any tool or test that opens `xanadu_open` or `ehighlands_open` and quits early.
- **A town laid on the drawn ground needs a ground under it in an isolated test**: no sphere means no collider, so walkers fell 79 m. Build a `HeightMapShape3D` from the bake's own grid (`town-ground.bin`; `CollisionShape3D.scale = (step, 1, step)`, centred on the grid).
- **A texture's id in an export can move between exports** (`png13` became `png12` once the page drew one more texture): match a texture the code names by its content (`sha1_text()` of the data URL; `xa_dam.gd` `rock_map`).
- **The plan's storey `h` is its clear height** (pitch minus the slab). Subtracting the slab again failed every storey's 3.3 m headroom check.
- **Stairs on curved outlines**: a scissor flight laid square to a core can poke out of a curved storey's outline (3 gallery storeys, up to 0.14 m). Inset the strips until the flight lies inside both storeys' outlines, then cut the floor opening from the same strips (Sutherland-Hodgman), so the flight and its hole agree (`settlements/theodiga/world/bake_arc.js`, "THE STAIRS").

## 37. A Town's Sim on Skywatch's Rules: see the `sim-integration` skill
Bringing a town's sim to Skywatch's rules (the audit, containers, carriers, KMoney, governor, spoilage, trade screen) and
every trap met on Longsong and Esper are in `.claude/skills/sim-integration/` (2026-12-12).

## 38. Kit Houses One Walks Into, and a Town's Own Ground and Plants (Kautoa, 2026-12-13)
- **One solid box per lot blocks every porch and door**: `es_town.gd build_colliders` gives each lot a footprint box,
  so a kit town's doors (KDoor) can never be reached. Near the walker, swap it for the piece's own mesh made volumetric
  boxes (`krator/kit_walk_boxes.gd`: voxelized, greedy-merged, cached in `user://`; `isles/is_walk_in.gd` keeps them on
  the lots within 55 m). Never a trimesh (rule 3).
- **Cells: 0.25 m across, 0.1 m up.** At 0.25 m up a porch's lip stood 0.56 m over the stair's head, past the step-up.
  Count triangle samples per axis (a floor needs few). Cut each door portal (the kit's `lighting.portals`) through the
  cells above its sill, half a cell wider than the opening, or a 0.96 m door narrows past the 0.72 m capsule.
- **Leave the roof's thatch out** (`fam` thatch*, med*): an eave hung 1.5 m over a stair's top treads; nobody stands on a roof.
- **A proto's `mesh` holds every surface**: iterate the surface records' `arrays`, not `mesh.get_surface_count()` per
  record (each mesh was voxelized once per surface: 3,110 boxes for a 456-box house).
- **`only_protos` loads only what the lots name**: a town that draws other kit pieces (the plants) names them
  (`es_town.gd _extra_protos`), or `city.protos` lacks them and nothing is drawn.
- **A headless MultiMesh keeps no buffer**: `get_instance_transform` reads zeros under `--headless`; a test checks the
  placer's own record of where it put things.
- **A town on Esper's ground inherits the Sahara**: `es_ground.gd` falls back to the catch-bowl's sand set unless
  ground.json names `layers` ({dir, slots}); the isle towns take `data/ground_layers/` (grass_lush on the gentle ground's slot).
- **Check a test walk against the kit's design**: the chief's house has a carved veranda post on the door's line at the
  stair's head (the posts are spaced with no gap at the door); a straight test walk stops on it, a player steps round.
