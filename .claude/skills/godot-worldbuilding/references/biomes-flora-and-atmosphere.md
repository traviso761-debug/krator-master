# Godot Biome Testbed, 5-Stage Flora, Geology & Zero-Glow Atmosphere Pitfalls

Extracted from the 42-biome / 235-station Godot Biome Testbed campaign (`godot/biome_testbed.gd`, `godot/<biome>/`, `godot/shaders/biome_testbed_ground.gdshader`, `godot/shaders/krator_lava.gdshader`, `godot/shaders/hearth_fan_fold.gdshader`, `godot/tools/export_biome_testbed.py`) so `pitfalls.md` stays focused on architecture, kits, and settlement sims.

---

## 1. Sky-Coupled Day/Night Haze & Strict Zero Night-Glow Invariant
- **Symptom**: Daytime vistas look milky/washed-out under `TONE_MAPPER_AGX`, and nighttime (`21:00–04:00`) terrain ridges glow with an unnatural cyan/green haze against the pitch-black starfield.
- **Root Cause**: Unscaled daytime `fog_density` flattens mid-distance contrast, while *any* non-zero `env.volumetric_fog_emission_energy` turns the fog volume into a self-luminous screen in front of dark terrain at night.
- **Rule**:
  - Lock **`env.volumetric_fog_emission = Color.BLACK`** and **`env.volumetric_fog_emission_energy = 0.0`** at **all** hours in every biome.
  - Scale `fog_density` and `fog_aerial_perspective` by `day_w = clampf(sun_alt_factor, 0.15, 1.0)` and `lerp` `fog_light_color` toward near-black (`Color(0.025, 0.03, 0.04)`) by `night_k`.
  - In genuinely bioluminescent biomes (`rift`, South Rim `lantern_lobelia`, `godshearth` nocturnal `hember` crusts), drive glow strictly from localized plant/water surface shaders ramped by `night_k` — never from global fog emission (and enforce `0` emissive materials in non-bioluminescent biomes such as `galvanic` and `tectonic_basin`).
  - Always capture and `read_file`-audit at least one `01:30` night screenshot verifying crisp dark silhouettes against stars and ringed planet.
- **Dark patches on lit ground** (Skyroost, 2026-12-17): check unlit albedo, normals and grey albedo in turn. Low sun over flat
  ground needs more shadow bias (0.06, normal 2.6 at 1,000 m); long shadows lit only by sky read navy, so add a warm bounce by day only.

## 2. 8-Point Perimeter Slope Seating, `HillsideTerracePlinth` & Dry-Shore Audits
- **Symptom**: Calved glacier boulders, outwash rocks, or flora hover off sloped ground; cliffside tollhouses and homestead huts hang half-suspended over air; high-mountain or caldera camps spawn underwater at `(0, 0)`.
- **Root Cause**: Sampling `terrain_h(wx, wz)` at center `(0, 0)` ignores footprint drop across `12°–38°` slopes and ignores `water_h(wx, wz)` when a station's `(0, 0)` origin sits inside a tarn or caldera lake.
- **Rule**:
  - Sample an **8-point perimeter ring** around every building/tent footprint (`r = half_extent`):
    - Reject or relocate camp anchors unless **`min_perimeter_terrain_h > max_perimeter_water_h + 0.60 m`**.
    - Sink boulders, seracs, and rock monoliths below `min_perimeter_y - basal_sink` (or pair with `catch_bowl_rock.gdshader` slope-hugging skirts).
    - Whenever `max_perimeter_y - min_perimeter_y > 0.32 m` under a building, seat the structure at `avg/upper` threshold grade and auto-extrude a 1K-PBR ashlar/dry-stone **`HillsideTerracePlinth`** (`BoxMesh` + trimesh collision) down to `min_perimeter_y - 0.4 m`.
- **Paddies** (Skyroost): the water above the highest ground under the plot, the bank below the lowest, and no plot that
  reaches the slope.

## 3. 5-Stage Ecological Succession, Non-Linear Botanical Sprays & Extreme-Climate Guilds
- **Symptom**: Foliage reads as flat linear planks at grazing angles or plastic green spheres (`_add_dome`); monotone single-age tree stands; generic conifers spawning across `+5,050 m` `ET` alpine passes, boiling sinter aprons, or salt pans.
- **Rule**:
  - Every architectural and crop/understory species must emit **all 5 growth stages** (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`) with ecological stage ratios (`young_ratio < 0.12` under closed climax canopy vs. `young_ratio > 0.35` in open disturbanced savannas/fans).
  - Build broadleaf, conifer, and orchard crowns (`yuni_homestead_tree`, orientalist/montane trees) from **multi-tiered, cambered, roll-varied alpha-scissored botanical leaf-spray cards** — never coplanar ribbon strips and never solid green `SphereMesh`/dome primitives.
  - Strictly suppress generic trees and 3D grass (`trees == 0, grass_near == 0`) inside extreme treeless endmembers: `ET` alpine passes (`> 4,800–6,500 m`), glacier snouts, boiling `>= 62 °C` geyserite aprons, and hyper-saline Danakil/maar sumps — populating dedicated 5-stage extremophiles (`snow_lotus`, `woolly_siphon`, `brine_stromatolite`, `frost_wax_wirebush`) and geological landforms instead.

## 4. Branch-Tip Streamer Anchoring & Aerial `KSPAN` Living-Cable Preservation
- **Symptom**: Hanging canopy `veil_thread` or epiphyte streamers float detached in mid-air beside upper tree crowns; imported slot-canyon catenary cables vanish onto the chasm floor.
- **Root Cause**: Spawning streamers on a fixed cylinder radius exceeds the tapered radius of upper crown tiers; `_sanitize_imported_flora()` clamps MultiMesh instance `Y` to `terrain_h(x, z)`, collapsing aerial bridges.
- **Rule**:
  - Emit hanging streamers/beards directly from the exact `(x, y, z)` tip vertices of generated branches/fronds during mesh construction.
  - Exempt aerial catenary spans (`id.contains("cable")`, `KSPAN` 60-step bisection catenaries gated by basalt anchor hardness `h >= 0.45`) and vertical cliff-wall epiphytes from ground-clamping in `_sanitize_imported_flora()`.

## 5. Glacier-Embedded Portals, Stratigraphy Shaders & 3-Tier Near / Mid / Far LOD
- **Rule**:
  - Never place an ice cave as an isolated blue shell on bare soil; embed a scalloped, fluted 1K blue-ice ablation portal directly inside an active `KGLACIER` glacier snout/cirque tongue with grounded calved ice blocks and a meltwater braid threshold.
  - Back every biome's terrain with domain-faithful `biome_testbed_ground.gdshader` stratigraphy (Liesegang boulder-opal/ironstone, Pele's-Amber `tibasalt`, specular hematitic/pseudotachylite fault-mirrors, malachite/azurite skarn, phreatomagmatic red-bole/basalt/sinter maar benches, 7–9° dip-projected flood-basalt slabs) AND **3-tier Near (`0–260 m`) / Mid (`260–1,100 m`) / Far (`1.1–2.4+ km`)** 3D rock/yardang/serac MultiMeshes + float32 `far_nc_tex` normals and cavity AO so distant skylines never look bald or flat.

## 6. Synthesizing Planned & Transition Stations, Ray-Checked Cameras & GDScript 4 Traps
- **Transition & Unbuilt Planned Stations (`export_biome_testbed.py`)**: Synthesize missing planned stations and inter-biome transition hinges (partition-of-unity flexural hinges, en-echelon `KRELIEF.relay` ramps, desert oasis/guide-path microstations) natively at `2.0 m` core grid resolution (`world.json`, `far_terrain.json`, `station_meta.json`, `0` LFS pointers) with `manifest.json` sorted strictly `A -> Z`.
- **Ray-Checked Hero Cameras**: Before batch-rendering (`--always-on-top`, quoted `'--'`, `--shot-batch=<abs_path>.json`, **never two Godot processes concurrently**), verify terrain ray clearance (`ray_y - terrain_h > +4 m`) over crater tuff-collars and pull cameras clear of foreground tree canopies.
- **GDScript 4 Lambda Capture-by-Value Trap**: GDScript 4 lambdas (`var fn := func(...)`) capture local `int`/`float` variables **by value** (mutating a local copy while the outer counter stays `0`!). Always accumulate counts inside a captured `Dictionary` (`var totals := {"alien": 0, "yuni": 0}`), add explicit `: float` types on array-indexed literals, use `floorf()`, and verify `git diff --cached --name-only | Select-String '\.(uid|import)$'` is empty before `python tools/commit.py -F`.

---

## 7. Busted Tree & Flora Geometry Runbook (Pods, Umbrella Crowns, Combs, Reeds, Mangroves & Chalices)
- **Cross-Biome HTML Export Leakage & Atomic Multi-Part Suppression (`biome_testbed.gd`)**:
  - *Symptom*: Brown football pods (`eastabyss/pod`, `rift/pod`) float in mid-air or bare black/white sticks (`abyssal-savannah/barkU`, `eastabyss/trunk2`) poke out of trees in neighboring ecotone biomes (`crater-drylands/salt`, `savannah-rim/erim`, `savannah-rim/rim-slope`, `northern-hyperjungle/savanna-edge`, `galvanic/gossan`).
  - *Root Cause*: Ecotone stations import neighboring kits' instanced buckets, and suppressing only `pod` or `leaflet` inside `if biome_id == "eastabyss":` leaves orphaned trunks/pods in adjacent biomes.
  - *Rule*: Suppress superseded legacy multi-part HTML flora **centrally** in `BiomeTestbed._suppress_broken_cross_biome_export_flora(world_root)` on every station load, and always hide `trunk` + `bough`/`barkU`/`rod` + `plate`/`leaflet` + `pod` as an **atomic set**. Register every regional pass node in `_apply_exported_flora_visibility()`.
- **Cauliflorous Pods & *Apis dorsata* Bee-Combs Must Weld Inside Limb Cylinders**:
  - *Symptom*: Conical honeycombs (`combtree_beehives` on `savannah-rim/erim`) or stem pods hover as detached brown cones below angled limbs.
  - *Root Cause*: Offsetting a hanging cone `-0.15 m` along `-Y` beneath a `45°–50°` tapered cylinder places its flat top outside the limb radius.
  - *Rule*: Hang combs and cauliflorous pods under **near-horizontal** limbs (`elevation <= 16°`) or directly on the main bole (`r_bole * 0.86` embed), and weld D-shaped wax comb curtains `+0.06..0.10 m` *inside* the limb centerline `lerp(b_start, b_end, u)` so the limb cylinder penetrates the upper comb spine.
- **Umbrella / Acacia Bough Overreach**:
  - *Rule*: Never let straight cylinder boughs extend past thin horizontal leaf plates. Terminate every structural bough *inside* a multi-card arched frond + angled sprig rosette (`_add_leaf_umbrella_tier` / `_append_bough_rosette`) centered at `btip` and reaching `1.35–1.60×` past the bough tip, plus an apical crown pad.
- **Full-Bleed `card.reed` Rectangular Hedge-Wall Trap & `3×3` Sprite-Sheet Cells**:
  - *Symptom*: Oasis reeds (`catch/lasso`) render as flat-topped rectangular vertical walls; tropical shrubs show 9 miniature plants on a single quad.
  - *Root Cause*: `core/materials/library/card.reed/albedo.png` has opaque culms extending all the way to `v = 0.0` (top UV edge), so `CELL_FULL` on a rectangular quad shears into a flat hedge top; `plants == 9` packs lacking explicit `cell` metadata default to `Rect2(0,0,1,1)`.
  - *Rule*: Build reeds from 18–26 arching 4-segment triangle strips whose width pinches `w * (1.0 - pow(t, 1.45)) -> 0.0` at staggered heights (`1.15–2.38 m`) topped with nodding `CELL_TOP_MID` seed panicles, and auto-derive `Rect2((idx % 3)/3.0, (idx / 3)/3.0, 1/3.0, 1/3.0)` whenever `pack.json` reports `plants == 9`.
- **Mangrove & Flooded Várzea Seabed Grounding**:
  - *Rule*: Exported HTML mangroves (`ringisles/windward-spice-bay`) frequently terminate trunks above water (`water_h + 1.5 m`). Cluster lower bole vertices in `3.4 m` cells and extrude central tap-hearts, 4 arched prop-roots, and hovering stilt-tip extensions down to `terrain_h(x, z) - 0.95 m`.
- **Nested Chalice / Hearth Cup Rim Z-Fighting**:
  - *Rule*: Offset nested inner/outer chalice rings (`godshearth/prismbasin`) by `>= 3–5 cm` radially, `>= 2 cm` vertically, and `>= 6°` in flare pitch.

---
- **Carry a stalk into its cap** (Mycelia, 2026-12-17): the gills stand 0.68 of the dome above the cap's point
  (`MyMesh.stem_into_cap`, `gill_rise`); log the caps and measure each stalk against its cap in the test.

## 8. 4-Layer Exported Water Hierarchy & Cliff-Brink River / Waterfall Conforming
- **The 4 Exported Water Locations**:
  - An exported station can hold water meshes in **four** separate scene paths:
    1. `World/Water`
    2. `World/PageFrame/Water`
    3. `World/PageFrame/Ground/Water` (created by `KData.water_sheet`)
    4. `far_terrain_root/FarWater`
  - Whenever a biome pass replaces a water body with a custom elevation/shader surface (e.g. `godthrone/blood` crimson ferric-brine plunge pool), hide or cull **all four** paths across the pool's AABB.
- **Gorge Pools vs Baked `CoreTerrain` Bullseye Rings (`godshearth/xanaduspill`)**:
  - Never replace irregular bank-fitted `KWater` gorge polygons with circular UV-disc pools (`alpha -> 0` at rim exposes baked yellow/turquoise vertex-color bullseyes on `CoreTerrain`). Dress the bank-fitted `KWater` polygon with an opaque deep-water shader (`alpha >= 0.99`, `+0.10..0.14 m` lift) and cover shore vertex-color rings with grounded 3D `ScallopedSinterApron` ledges.
- **Cantilevered Cliff-Brink Rivers & Floating Waterfalls (`biome_testbed.gd :: _conform_water_flows_to_terrain`)**:
  - Clip `flow` ribbon vertices flush to the cliff brow whenever underlying terrain drops `> 6.0 m` below the ribbon (`bowl/abyss-cataract`), and ray-seat `fall` top lips onto the upper rock headwall (`seouterwall/coppertarn`) so rivers never cantilever over empty space and waterfalls never hang in thin air.

---

## 9. C2-Quintic Shader Noise, `world_pos > 4 km` Precision & Active Volcanic Lava (`krator_lava.gdshader`)
- **C1 Cubic Noise Waffle-Grid Trap (`3f^2 - 2f^3`)**:
  - Finite-differencing cubic Hermite value noise (`f * f * (3.0 - 2.0 * f)`) for water, brine, or glacier `NORMAL`s creates discontinuous second derivatives (`+6` vs `-6`) across every integer cell boundary — rendering crisp `1 m × 1 m` square sky-reflection grids at grazing angles (`godthrone/blood` at `(8046, 7324)`). Likewise, uninterpolated `hash(floor(p * 0.006))` stamps `166 m` square tiles across caldera lava lakes, and unbounded `TIME * flow_speed * v_parab` stretches river/lava UVs into infinite pinstripes.
  - **Rule**: Wrap world coordinates with `mod(p, 4096.0)` before hashing, use **C2-continuous Perlin quintic** interpolation `f * f * f * (f * (f * 6.0 - 15.0) + 10.0)` with rotated multi-octave FBM for normals, and keep parabolic stream phase offsets bounded.
- **Active Volcanic Lava (`krator_lava.gdshader` + `vl_lava_pass.gd`) vs Strict Zero-Bioluminescence Lore**:
  - **Biological Zero-Glow Law**: Hearths, Hot-Country Stills, Gills (except `glamp` faint blue **only** on in-breath `1.0 - breath_k`), Siphon Pits flora, Rheolith mineral-siloxane guilds, and Galvanic electro-flora have **`0` bioluminescence**.
  - **Volcanic Blackbody Law**: Active lava lakes (`mode 0`), parabolic `KLava` Bingham pahoehoe channels & toes (`mode 1`), and `280 m` Pali lavafalls (`mode 2`) use `lowbias32` dual-Voronoi convective crust plates + Planckian blackbody emission (`580–1180 °C`), localized underglow lights (`volumetric_fog_emission_energy == 0.0` preserved), littoral `laze` steam plumes at sea entry, `heat`/`lava` `KHazard` volumes, and explicit exclusion of rock-stack landforms inside active caldera lake discs.

---

## 10. `GPUParticles3D` `billboard_keep_scale` Shaded Steam, Night Giant Floor & Underground Vaults
- **Unshaded `1 m` Pearl-Necklace Steam Trap (`krator/atmos_import.gd :: _smoke`)**:
  - In Godot 4 `StandardMaterial3D`, `BILLBOARD_PARTICLES` **ignores** `ParticleProcessMaterial.scale_min`/`scale_max`/`scale_curve` unless **`billboard_keep_scale = true`**! Leaving it `false` with `SHADING_MODE_UNSHADED` draws `1.0 m` glowing white dots at night (`riftrim/hearths`, `godthrone/gills`).
  - **Rule**: Always set `mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES`, `mat.billboard_keep_scale = true`, `mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX`, `mat.vertex_color_use_as_albedo = true`, `mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED`, and a 4-stop fade-in/fade-out `GradientTexture1D` `color_ramp`.
- **Navigable Night Floor ("Giant Full-Moon Rule") & Localized Rift Flora Illumination**:
  - Krator's `30°` ringed Gas Giant provides permanent full-moon-equivalent skylight on surface nights: maintain navigable nocturnal ambient fill while keeping `volumetric_fog_emission_energy = 0.0`, keep Rift water non-self-luminous outside explicit `rf_algal_brine` blooms, and pair genuinely glowing Rift flora canopies with soft short-range localized `OmniLight3D` pools (`shadow_enabled = false`, `distance_fade_enabled = true`) so glowing organs actually illuminate surrounding fronds/ground.
- **Underground Cavern Stations (`hearths/crystals`, `hearths/hold`, `y < -20 m`)**:
  - Detect subterranean chambers (`is_underground` metadata or camera/floor `y < -20 m`), suppress surface 3D grass, surface 5-stage trees, and sky landforms (`not is_ug`), and enclose overhead voids with a `CULL_DISABLED` dark rock vault dome so exterior horizon sky/fog never leaks behind ceiling selenite crystals or stalactites.

---

## 11. Right-Hand-Rule Vertex Hinges (`hearth_fan_fold.gdshader`) & Sky / Eclipse / Geyser State Audits
- **Vertex Hinge Sign Law**:
  - For an outward radial vector `radial = normalize(vec3(pos.x, 0.0, pos.z))` and horizontal hinge axis `lat = normalize(cross(vec3(0.0, 1.0, 0.0), radial))`, the right-hand rule gives `cross(lat, radial) == +UP`.
  - Therefore, a **positive** rotation angle pitches fans **UP** toward the zenith (`silvered daytime spindle`), and a **negative** angle pitches fans **DOWN** open to the night/eclipse sky: `float d_tilt = rest_tilt - target_tilt;` (writing `target_tilt - rest_tilt` inverts day and night!).
- **Mandatory Multi-State A/B Batch Verification**:
  - Whenever flora or landforms react to `sky.sun`, Giant midday eclipse (`force_eclipse`), geyser warning/eruption flinch (`WATER.geyser` `pre`/`dur`, `force_flinch`), or sidereal ground breath (`GILLS.breath(t)` at `1.0027379` cycles/day), render and `read_file`-verify **paired A/B state shots** from the identical camera (`day spindle` vs `midday eclipse open` vs `01:30 night open`; `normal wind-sail` vs `eruption flinch`; `out-breath mist wall` vs `in-breath`).

---

## 12. `KratorCook.decode()` Git LFS Pointer Guard & Kit `.glb` Hydration Safety
- **54 MB WebP Backtrace Stall (`krator/cook.gd`)**:
  - Passing an unpulled ~130-byte ASCII Git LFS pointer (`"version https://git-lfs.github.com/spec/v1..."`) to `Image.load_webp_from_buffer(bytes)` triggers hundreds of thousands of C++ `_webp_mem_loader_func` error backtraces (`54+ MB` log spam, stalling station loads for `2.5+ min`).
  - **Rule**: At the top of `KratorCook.decode(bytes)`, if `bytes.size() < 256` (or the first 4 bytes equal `"vers"`), return `Image.new()` immediately before calling WebP/PNG/JPG decoders.
- **Never Raw-Spawn `res://data/kits/<culture>.glb` `get_child(0)`**:
  - Packed `kits/<culture>.glb` files hold multi-building 40 m palace/fortress chunks requiring `MultiKitCity` `pack.json` material hydration; instantiating `get_child(0)` via `GLTFDocument` drops giant untextured white blocks into rural stations. Use `MultiKitCity`, standalone `res://data/stations/*_rig.glb` (verifying `ResourceLoader.exists(path)` and `not is_lfs_pointer(path)` *before* building any terrace plinth, with `plinth_top <= rig_lo + 0.08 m`), or 1K-PBR vernacular camp builders (`0` OBB overlaps between highway/sanctuary/compound footprints).

---

## 13. Matte Botanical / Hide Roughness, `OrganicLoft` Continuous Splines & Bevelled Clasts
- **Symptom**: Ground, carnivorous pitchers/bladders, tree crowns, and procedural fauna look plasticky/wet-shiny; rocks look boxy/low-poly; fauna limbs, trap cilia, or branches float slightly detached; spore/mist particles render as blocky purple/white squares.
- **Rule**:
  - **Anti-Shininess Law**: Lock `clearcoat_enabled = false`, `metallic = 0.0`, `metallic_specular <= 0.14`, and **`roughness >= 0.78–0.90`** across all ground shaders, botanical stems/leaves/traps, and animal fur/chitin/hide — reserving `roughness <= 0.04` + clearcoat strictly for 3D corneal animal eyes, mucilage dew-beads, or polished mirror-cut stone.
  - **`OrganicLoft` Watertight Spline & Bevel Law (`godot/krator/organic_loft.gd`)**:
    - Loft 24–28-segment Catmull-Rom organic torsos/pitchers (`OrganicLoft.loft_organic_body`) and root child limbs, jaws, lobes, and cilia `>= 0.35 * parent_radius` deep inside parent cross-sections (`OrganicLoft.build_continuous_limb`) so zero parts ever gap.
    - Replace raw `BoxMesh` / low-seg `SphereMesh` rocks and erratics with chamfer-bevelled `OrganicLoft.build_bevelled_rock_mesh(...)` (`>= 12–16` rings) and multi-spray 3D leaf clusters (`0` polygonal pancake discs).
    - Bind a radial `RGBA8` soft-puff texture (`alpha = clamp(pow(1.0 - r2, 2.35) * fbm, 0.0, 1.0)`) with `TRANSPARENCY_ALPHA` onto every spore, pollen, or steam `CPUParticles3D`/`GPUParticles3D` quad (`0` unmasked solid-color square particles).

---

## 14. Grazing-Angle Frond Edge-Fade, `3×3` Sheet De-Gridding, Sub-Twig Grafting & `excl_bins` Keep-Out
- **Symptom**: Palm/tree-fern fronds vanish at mid-distance and pop in only when walking underneath; looking up into pines/oaks shows floating stippled `3×3` dot-grid islands past bare branch ends; shrubs or neighboring trees poke leaves out through solid `flamecypress`/topiary cones.
- **Root Cause**: `foliage.gdshader` multiplied grazing-angle `edge_fade` by `crown_b.w` (`1.0` on dressed crowns), culling near-horizontal fronds within `±26°` of the sightline while mipmaps diluted thin leaflet alpha below `alpha_test`; single quads mapped `0..1` UVs across `3×3` 9-sprig sheets; ground clusters and dispersal saplings lacked tree-skirt exclusion.
- **Rule**:
  - Keep grazing-angle `edge_fade_k = 0.0` (off by default in `foliage.gdshader`), boost `fol_far_alpha` mipmap coverage across `20–650 m` (`foliage.gdshaderinc`), and build palm/tree-fern crowns (`cloudfern`, `emberpalm`) as 3-whorl 3D arched, V-folded, parabolically drooping pinnate fronds (`STRAIGHT_FROND_RECT`) rooted inside a trunk crownhead collar (`0.00 m` gap).
  - Split all `3×3` 9-cell foliage sheets into single-cell 3D domed sub-cards (`max_tri_uv_span < 0.40`), sample dense triangle + edge wood points to seat floating clumps and graft tapered 5-sided forked sub-twigs directly into hero wood meshes (`0` extra draw calls), and weight wind sway by `UV2.x` (`0.0` at branch contact -> `1.0` at outer leaf tip).
  - Strip protruding internal `TX.needle`/`rod` parts from solid-skinned cypress/topiary cones and run an `8.0 m`-binned `excl_bins` spatial keep-out hash across `Pass 2a` (primary trees) -> `Pass 2b` (dispersal-halo saplings) -> `Pass 3` (`ug|*` ground clusters).

---

## 15. Analytic Hull / Shell Envelope Clamping, 5-State Wreck Decay & World-Space Splotchy Weathering
- **Symptom**: Rectangular cabins, cargo-hold floors, or bow plinths poke dark triangles out through flared hull sides; two-tone grey-vs-rust cabins break weathered silhouette cohesion; monotone solid-red rust lacks organic oxidation texture; fleets of identical intact wrecks look repetitive; deep-sunk rib skeletons hide their curved bilge cradle underground.
- **Rule**:
  - Invert the outer hull/shell surface equation into an exact analytic helper `hull_half_x_at(u, py, beam, depth)`, loft superstructures and narrowed inner cargo wells (flanked by flush side-deck stringers) strictly within `<= 0.68 * hull_half_x_at(u, py)`, and enforce `hull_clip_verts == 0` across all vertices below `hull_sheer_y(u)` in headless tests.
  - Author wreck/ruin ensembles across **5 structural intactness states**: `0` mostly intact (hollow open-framed windows, never solid black window boxes), `1` gutted roofless cabin + sheared stack + collapsed boom + corroded hull-plate breaches exposing internal curved U-ribs, `2` broken-backed split-in-two halves (`BrokenSternHalf` / `BrokenBowHalf`) with jagged torn girders, `3` shallow-seated (`sink_m ~ 0.24 m`) curved-bilge rib-cage skeleton tied by continuous longitudinal bilge & gunwale stringers, and `4` heavy-list (`47°–56°`) rolled breached hulk.
  - Dress all structural parts of each hulk uniformly with a C2-quintic world-space multi-scale **splotchy red-to-brown** PBR shader (`rusted_hulk_pbr.gdshader`: `~4.5 m` dark-chocolate/umber plates, `~1.1 m` flaking ferric red-rust scabs, and `~2.2 m` vertical rain-wash ochre streaks over triplanar 1K `rock.laterite` maps, coupled roughness `0.73..0.93`, `EMISSION = vec3(0.0)`).

---

## 16. `KitPbrHydrator`, Cross-Biome Overlays, 3-State Crepuscular Clocks & Dry-Basin Contracts
- **Universal Cultural Kit Hydration (`godot/krator/kit_pbr_hydrator.gd`)**: Packed `godot/data/kits/<culture>.glb` assets store `(fam, lib)` metadata without embedded textures; always hydrate via `KitPbrHydrator.load_hydrated_kit(...)` + 8-point `spawn_seated_kit_proto(...)` (`0` untextured white surfaces), and build hero observatories/monuments natively in 1K-PBR GDScript rather than loading `> 250 MB` monolithic GLBs (`highlands-republican.glb`).
- **Cross-Biome Overlay Passes (`ArOverlayPass`, `DbOverlayPass`, `ScOverlayPass`)**: Attach regional geological/ecological overlays (`arachnoids` webs/dikes on `tiers/lip`; `dambasins` strandline hulks/`rust_crab`s on `nsemiarid/strandlines`; `scablands` rebar erratics/`colonnade_pika` on `nsemiarid/steppe`) as toggleable `Node3D` passes keyed by `HOST_STATIONS` + `--*-overlay` CLI flags.
- **3-State Crepuscular & Dry-Basin Negative-Paired Audits**: Test dusk/dawn-only phenomena (`cut/floor` ice-blue `hecho` eigen-echoes active only for `sunAlt_deg in [-8°, +6°]`) at **all three** clock poles (`midday 14.4h == 0`, `dusk 18.1h > 0`, `full night 01.5h == 0`), and assert `water_meshes_visible == 0` on catastrophically drained or hyper-arid basins (`dambasins/port`, `dambasins/graveyard`, natural `greatchasm` floors).

## 17. River Water: the Bed Lit Twice & Foam From a Per-Row Slope (water rollout, sweep 2026-12-16)
- **The riverbed was lit twice**: the water shaders put the refracted bed in `ALBEDO`, so the scene lit it a second time and the water read as a milky film. The clear look puts the bed in `EMISSION`, dimmed by Beer-Lambert along the view ray, with caustics from QZVFX water3d (CC0) (ce59e0a32; the drawn world only). **It could also hide** in every shader that samples the screen into `ALBEDO`: station pools (`xa_oh_sites`, `xa_scene_base`, `water_import`) and the own-shader waters (Catch Bowl, Ys lagoon, the HL biomes via `hl_region_look`) still have the old look; roll it out per scene with its A/B flag (`--no-clear-water`). (sweep 2026-12-16, water-rollout)
- **Rivers went white all over**: slope foam rose 0 to 0.75 over a 1.2–7% fall read from row to row, so steep rivers (the Sitar) went white and blotchy with bed showing through. Read slope over 40 m (`water_slope_run`), cap slope foam at 0.22 (`water_foam`), and put the white at rocks and steps with `water_pillow` (01fc6ae80, d8ff8b085). **It could also hide** in any `water_flow` user that sets foam from a per-row slope (station ribbons through `water_import`). (sweep 2026-12-16, water-rollout)

## 18. Air Passes After Sunset: Unshaded Mist and Dust (the dusk valley mist, sweep 2026-12-17)
- **A full-screen or unshaded air pass takes no light** (KratorAir F2 valley mist, `atmos_fx.gd`'s dust slab). Coloured from `env.fog_light_color` (the sky's sunset colour) it stays bright over ground that has gone dark: the owner's "strangely hazy" valleys at 19:45 were a glowing red-orange wall in the Alph gorge. Below the horizon, colour it from the ambient: its hue, half desaturated, at about 0.45 of the fog's luminance, with a dusk weight `1 - smoothstep(-6 deg, +3 deg, sun_alt)` (`KratorAir.mist_colour`, 9f89f3c2c).
- **`sun.light_color` stays orange after sunset**: `sky.gd` sets `light_energy` to 0 below -1 degree but leaves the colour, so a glow mixed toward the sun's direction (`mist_sun`) keeps glowing at a sun that has set. Gate it by the sun's height (scale by `1 - dusk`).
- **Check**: at 19:45 in a deep valley the mist must not be brighter than the ground it covers. Measure a patch colour with the layer on, after the fix and with `--no-mist` (gorge: 110,55,48 before, 60,40,43 after, 42,39,44 none), and mean frame diffs at other hours under 0.2 to show nothing else moved.
- **The dusk colour is cool** (383fafd6f): the ambient's hue at dusk is warm (`sky.gd` lerps `hemiS`), so `mist_colour` pulls it 65% toward `KratorAir.DUSK_HUE` (0.84, 0.92, 1.1), with the dusk weight full from -4 degrees. The Catch's dust slab takes the same `mist_colour` once the sun is down, and its forward glow stops. `DUSK_HUE` and the 65% await the owner's look.
- **A floor taken from ground samples uses a low percentile, not the minimum**: a ring of samples hits a narrow side gorge as easily as the valley floor, and one sample in a slot sank the dawn mist over Lake Theodiga out of sight (-721 m under a lake at -530). A valley through the eye crosses a ring twice, a slot once: take the second-lowest (`floor_round`, 5d684103e). `KratorAir.floor_near` (hosts with a stream) still takes the minimum (open).

## 19. The Sky's Radiance Map, Cloud Types & Moss (sweep 2026-12-17)
- **The radiance cubemap sees the volumetric clouds** (reflections and the sky's ambient light): `sky.gdshader` marches `atmVolSkyQ(dir, eye, 0.5, true)` (20 coarse steps, no refinement or detail erosion, two light steps) in its quarter-res cubemap faces and composites `QUARTER_RES_COLOR` in both passes (53a1f023f). Before, it composited only when `!AT_CUBEMAP_PASS`, after marching the full clouds in the cubemap faces and throwing them away. Any sky shader with `use_quarter_res_pass` must do the same; Skywatch's `sw_sky.gdshader` still keeps the old guard (open).
- **Cloud type rides in `atmVSM(...).b`** (1 cumulus, 0 stratus; the channel was unread), set from the cover, the cells' rain and a storm's darkness; `atmVDens` blends three height profiles. A stratus deck must be thick and dense: a thin one (4-30% of the column) let the sun's multi-scatter through, drew as a white veil and lifted the ground's ambient 11-13%. Look for unused channels before adding uniforms.
- **Measure a sky or light change as fixed-region brightness** (sky, ground, water) before and after in each weather, with fair weather as the control at 0%: overcast dimmed hill 3-6% and lake 6-11%, rain 6-8% and 10-19%. `--cover=<0..1>` (`xa_look.gd`) gives an overcast sky with no rain.
- **Moss after the normal map**: `KratorMoss` (`kw_moss` in `weather.gdshaderinc`, opt-in, off by default) reads the world normal after the surface's normal map, so moss settles on the tops of joint ledges. Bind its sampler-array globals once: rebinding marks every material dirty. Cost 2-6 texture reads where it grows.

## 20. Procedural Tree Fruit & Hanging Pods (`KFruit`, `godot/krator/fruit/`, 2026-12-20)
- **Dual-Importer + KLPLANT Coverage (`KRATOR_LPLANT_FRUIT` & `KRATOR_KIT_FRUIT`, both default on; `=0` off)**:
  - `godot/krator/fruit/kfruit.gd` + `kfruit.gdshader` builds all 7 botanical forms (`pod`, `lantern`, `bunch`, `drupe`, `catkin`, `hand`, `cone`; `150..376` Hero tris at `0..25 m`, `56..76` C2-quintic normal-mapped Mid tris at `25..95 m`, `0` mesh tris `> 95 m` with crown tint / `> 320 m` impostor bake, `CAST_SHADOWS_OFF`) across the 50 `CATALOG_FRUITS` entries (`biomes/FRUIT.md`). `lantern` husks bind `core/materials/library/fruit.husk.papery/` (`1024×1024` seamless albedo + vascular venation detail normal map).
  - Exported biome kits enter Godot through **two** importers — `godot/krator/biome_import.gd` (`KratorBiome`, `krator-biome` JSON) **and** `godot/krator/world_import.gd` (`KratorWorld`, `krator-world` JSON+GLB used by `biome_testbed.gd` and `world-*` scenes). Wire kit-item mesh/material upgrades in **both** importers and stamp `set_meta("krator_fruit", catalog)` on upgraded `MultiMeshInstance3D` nodes.
- **Branch-Hung vs Cauliflorous Attachment (`lplant.gd :: attach_points`)**:
  - Reserve `where = "bole"` strictly for true cauliflorous species (`eastabyss` `scalefruit`), welding the peduncle tip `0.06..0.10 m` *inside* the trunk cylinder (`d_axis <= r_bole - 0.06`). Hang limb-borne pods like `cacao` from `where = "branches"` (underside of spreading primary/secondary limbs `ord` 1..3), papery husks from `"under_crown"` (`lanterntree`), and terminal clusters/samara strings from `"twig_tips"` (`whorlolive`, `wingnut`, `arbutus`).
- **3D Solid vs 2D Cutout Discrimination (`resolve_kit_item`) & `has_tex` Audit Parity**:
  - Never skip an imported kit item just because `mat_rec.get("map") != null`: 3D bioluminescent hanging organs (`nhighlands:lantern`, `nhighlands:bulb` with `kind == "hang"` and `organic.flesh.cells` / `organic.cap.porous`) carry opaque surface maps (`alphaTest == 0`, `not alphaToCoverage`). Filter strictly on 2D alpha-cutout flags (`alphaTest > 0.001` or `alphaToCoverage == true`), which leaves 2D ribbon/foliage sheets (`sedesert:pods`, `alphaTest == 0.02`) untouched while upgrading textured 3D bulbs/pods (preserving `night_k`-gated `emissive` on `kind == "hang"`). Declare `uniform bool has_tex = false;` (set `true` whenever `albedo_tex != null`) so `world_test.gd`'s texture-binding audit passes.
- **Single-Node `ArrayMesh` `lods` & Shared Cache for `world_import.gd :: _lod_rows` Merging**:
  - `world_test.gd` asserts `items.size() == d["items"].size() - merged` (`_lod_rows` merges multi-range distance chunks only when records share identical `Mesh` and `Material` object references). Never spawn extra child nodes for Mid LOD on imported kit items and never allocate per-row duplicate meshes/materials: pack Mid index arrays into Godot 4's hardware `ArrayMesh` surface `lods` dictionary (`add_surface_from_arrays(..., lods, flags)`), cache upgraded `(ArrayMesh, ShaderMaterial)` pairs by `(src_mesh, src_mat, spec_id)`, `#include` `lod.gdshaderinc` (`klod_drop`) + `fire.gdshaderinc`, and register `src == KFruit.SHADER` in `world_import.gd :: _lod_shader(gi)`.
- **Non-Uniform `MultiMesh` Scale Shear in Pendulum Wind & `INSTANCE_COLOR.a` vs `CUSTOM0.w`**:
  - Imported kit `MultiMesh` instances carry non-uniform per-axis scales `(sx, sy, sz)`. Rotating `VERTEX - pivot` directly in local space shears pods whenever `sy != sx`; convert the lever arm to isotropic metric metres (`arm * ax_sc`), apply 3D Rodrigues pendulum rotation (`kfruit_rodrigues`), and divide back by `ax_sc`.
  - On any `MultiMesh` with `use_colors = true`, `INSTANCE_COLOR` overwrites vertex `COLOR` (`COLOR.a` becomes `1.0`). Pack baked crevice AO as an integer in `floor(CUSTOM0.w)` (`1..250 -> / 250.0`) and fractional per-fruit phase/ripeness jitter in `fract(CUSTOM0.w)` so `INSTANCE_COLOR` tinting and crevice AO coexist cleanly.
