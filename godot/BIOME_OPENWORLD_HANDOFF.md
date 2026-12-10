# Open-World Biome Deployment Handoff (`claude/xs01-terrain-d60096` Architecture)

> **Purpose**: Engineering handoff for deploying the complete **42-biome / 235-station** Godot Biome Testbed suite — including **God's Hearth**, **Rift**, **Rift Rim** (N/S/W), **Galvanic**, **Godthrone + Copper Glacier + Firebliss**, **Labyrinth**, **Catch / Twins / Bowl / SE Desert / E Badlands / East Abyss**, **Oidong / High Rift / SE Outer Wall / Stalker Gate**, **SE Tectonic Basin** (`loom-chasms`, `siphon-pits`, `slabfields`), **Ring Sea / Hyperjungle / Karst Bays / Throne / Geyser**, **Highlands & Lowlands** (`swhighlands`, `swlowlands`, `nwlowlands`, `nhighlands`, `shighlands`), **Crater Drylands & Savannah Rim**, **Unified Geothermal Life** (Hearths, Hot-Country Stills, Sidereal-Breath Gills, Siphons), **Rheolith Mineral-Siloxane Biosphere**, and **Active Volcanic Lava (`KLava`)** — onto the continuous floating-origin open-world terrain (`godot/xanadu_open.gd`, `godot/krator/xa_region_ground.gd`, `godot/esper/es_ground.gdshader`, and sibling sphere regions), following the pattern proven by Opal Valley on `claude/xs01-terrain-d60096` (`4fddceff4`).

---

## 1. Non-Negotiable Open-World Law (`godot/CLAUDE.md` Rule 8)

1. **A Biome Deployed in the Open World Runs Its Stations' Own Builders**:
   - Never author downgraded or re-drawn stand-in trees, rocks, caves, pools, or fauna for the open world. Call the station punch-up's own static prototype/mesh/material builders in place (`GhClimaxFlora`, `GhFauna`, `RfAlienFlora`, `RfFauna`, `RrRimFlora`, `RrFauna`, and each station's landform/cave/terrace builders) seated on `region.height_at(x, z)` and basins carved via `region.add_basin(...)`.
   - Write a thin open-world adapter (`xa_<biome>.gd` + `xa_<biome>_sites.gd`) **only** to translate fixed `480 × 480 m` station-box iteration into streamed chunk lattices, SDF polygon masks, and drawn-frame site coordinates — and document any lightened LOD budget in both the file header and `report()`.
2. **Every Check Must Pair With a Negative (`xanadu_opal_test.gd` Standard)**:
   - Every open-world biome deployment ships a headless `godot/tests/xanadu_<biome>_test.gd` verifying:
     1. **SDF mask accuracy** at every canonical station anchor (*negative*: points `3–4 km` outside read `weight == 0.0` and `d > 0`).
     2. **Full library & sub-zone species coverage** (*negative*: `1,200` picks `4 km` outside pick `0` species of that biome).
     3. **Actual streamed lattice instantiation** via `flora._compute_staged_lattice(scene_pt)` (*negative*: lattice `4 km` outside spawns `0` instances).
     4. **Seamless ecotone border profile** across `60 m` normal bins (`max_step <= 0.30`, `>= 3` mixed bins in `(0.1, 0.7)`; *negative*: setting `band = 0.0, jitter = 0.0` produces a hard step `> 0.40`).
     5. **Sited geological/hydrological landmarks** (`sites.report()` shows `0` missing in `want` and `outside == 0`) + **inspected 1080p Vulkan Forward+ RTX screenshots** at every station anchor and biome border.

---

## 2. Shared 7-Stage Open-World Pipeline (`claude/xs01-terrain-d60096`)

```mermaid
flowchart TD
    A["1. Scale-Model 5.1 Polygon & Station Anchors<br/>openworld/xanadu-sphere/tools/bake_biome_mask.py"] --> B["godot/data/xanadu-sphere/biomes/&lt;slug&gt;.png + .json<br/>L8 SDF: round(128 + d_m / 16.0), ±2,032 m range"]
    B --> C["2. Pre-Chunk Sited Landforms & Basins<br/>xa_&lt;biome&gt;_sites.gd :: place(region) -> add_basin / cut_terrace"]
    C --> D["3. Monotonic Downhill River & Lake Carving<br/>xa_region_ground.gd :: carve_rivers() & flood_basins()"]
    D --> E["4. Geomorph-Safe Region Ground Shader<br/>es_ground.gdshader :: CUSTOM3 parent morph + noise_off + SDF strata"]
    B --> F["5. Off-Thread Prototype Cook & Main-Thread PBR Dress<br/>WorkerThreadPool -> build_prototypes() -> _adopt_lib() -> dress_materials()"]
    F --> G["6. Streamed MultiMesh Lattices, Far Impostors & Parent-Frame Sward<br/>xa_flora.gd + xa_bushes.gd + biome_testbed_grass.gd (parent_frame=true)"]
    D --> H["7. Ring-Pooled Native Fauna, KHazardWorld & Barometric/Thermal HUD<br/>SceneAnchor 280 m ring + xa_climate_hud.gd P(h), T(h, day, hour)"]
```

### Stage-by-Stage Integration Contract

1. **Bake the Drawn-Frame SDF Mask (`bake_biome_mask.py`)**:
   - Register the biome's canonical `5.1` station pixel coordinates in `STATIONS` inside `openworld/xanadu-sphere/tools/bake_biome_mask.py` and run:
     ```powershell
     python openworld/xanadu-sphere/tools/bake_biome_mask.py --biome="<region name>" --cell=16 --check
     ```
   - Projects the `5.1` polygon (`regions.json`, `2,000 m/px`) through `bake_corridor.world(30)` (`W.forward`) into sphere-frame drawn metres (`east, south` of `px 960, 1540`), supersamples `4×`, and writes `godot/data/xanadu-sphere/biomes/<slug>.png` (`L8`, `128 + sd / 16.0`, negative inside) + `<slug>.json` (bounding box, cell size, neighbour polygons, and exact drawn-frame station coordinates).
   - At runtime, `Xa<Biome>.d_at(sx, sz)` bilinearly samples `sd` in sphere metres and `Xa<Biome>.weight(sx, sz)` applies deterministic FBM edge jitter (`JITTER ~ 120–180 m`) over `BAND ~ 260–420 m` so neither cliff strata nor tree/bush/grass cohorts ever form a ruler-straight polygon seam.

2. **Carve Sited Landforms *Before* `region.carve_rivers()` (`xanadu_open.gd :: _setup_world`)**:
   - In `xanadu_open.gd`, `Sites.place(region)` **must execute before `region.carve_rivers()`** and before any `es_ground.gd` chunk meshes cook:
     - Call `region.add_basin(...)` / `region.set_carve(...)` for crater lakes, rimstone terrace flights, geothermal spring bowls, cataract plunge pools, and glacier trough snouts first.
     - Then `region.carve_rivers()` grades every river bed monotonically downhill into those basins (`river_h`) with zero uphill steps.
     - Attach 3D hero geological meshes (glacier ice caves, Mammoth rimstone lips, stromatolite bioherms, Ancient tunnel portals, pancake-dome obsidian spines) under `anchor` (`SceneAnchor`) so floating-origin rebases move them seamlessly with the terrain chunks.

3. **Respect Parent-Ring Geomorphing & Floating-Origin Coordinates in `es_ground.gdshader`**:
   - Every terrain vertex in `es_ground.gd` carries `CUSTOM3 = vec4(parent_dh, cell_m, ...)` and morphs smoothly to its parent LOD ring over `[0.655 .. 0.725] * 256.0 * cell_m` using `MAIN_CAM_INV_VIEW_MATRIX[3].xyz` (never the shadow-pass camera, so cascade shadows match main-view geometry).
   - **Rule for all biome strata additions in `es_ground.gdshader`**:
     - Evaluate all procedural 3D strata, Liesegang rings, Pele's-Amber beds, fault-mirror glazes, copper-skarn veins, and snow/thermal masks using **world-stable coordinates** `vec3 ps0 = vec3(v_w.x + noise_off.x, v_w.y, v_w.z + noise_off.y)` — **never** raw rebased `VERTEX` or `NODE_POSITION_WORLD` alone, or strata bands will swim whenever `SceneAnchor` rebases!
     - Gate each biome's strata block by its `L8` SDF texture `texture(<slug>_mask, muv).r` (`d = (r * 255.0 - 128.0) * 16.0`) blended across `smoothstep(band, -band, d + jitter)` so `es_ground.gdshader` skips the block completely outside `<slug>_box`.
     - Seat any sited 3D rock/flora/building node on `region.height_at(scene_x, scene_z)` (the exact unmorphed fine field); keep camera-near morph start (`>= 0.655 * ring_extent`) beyond the near hero-detail ring so grounded props never appear to hover.

4. **Cook Flora Prototypes on `WorkerThreadPool`, Dress Materials Once on Main Thread (`xa_flora.gd`)**:
   - `build_prototypes(protos, by_species)` in `gh_climax_flora.gd`, `rf_alien_flora.gd`, and `rr_rim_flora.gd` is already **100% pure `SurfaceTool` / `ArrayMesh` math** with zero `SceneTree` or `RenderingServer` texture mutations — safe to call directly inside `xa_flora.gd`'s background `WorkerThreadPool` task!
   - On completion (`_adopt_lib()`), call `dress_materials(protos, repo, shared_tex_cache, dream_k)` **once** on the main thread (sharing one `tex_cache: Dictionary` across all biomes so shared 1K PBR sheets like `ground.snow.algae`, `stone.geyserite`, `bark.frill.ribbed`, and `ice.glacier` decode only once!).
   - Register every tall architectural species (`H >= 7 m`) with `xa_flora.gd`'s octahedral far-impostor baker (`KratorImpostor`) and tint `xa_bushes.gd`'s far shader + `es_ground.gdshader`'s `forest_far` canopy normal/albedo to match the local biome's dominant crown hue (e.g. dark heat-drinking plum-emerald on God's Hearth, iridescent cyan-violet in the Rift, copper-gold & autumn violet on the Veiled Rim).

5. **Couple Continuous Physical Fields (`xa_climate_hud.gd` + `KTHERM` + Hydrology)**:
   - Replace discrete station `match station_id:` switches with continuous sphere-frame functions evaluated at `(sx, sz, y)`:
     - **Barometric Pressure** (`xa_climate_hud.gd`):
       $$P(y) = 1.60 \cdot \exp\!\left(-\frac{y}{8000.0}\right)\ \text{atm}$$
     - **Live Air Temperature** (`xa_climate_hud.gd`):
       $$T(sx, sz, y, \text{day}, \text{hour}) = T_{\text{mean}}(sx, sz) - 0.0065 \cdot (y - y_{\text{datum}}) + \Delta T_{\text{season+diurnal}}(\text{day}, \text{hour})$$
     - **Soil Geothermal Heat** (`KTHERM`): radial/fissure sum over vent & hot-spring records `heat_at(sx, sz)` (`°C` above ambient).
     - **Slope, Aspect, Wetness & Sun/Wind Vectors**: `region.slope_at(x, z)`, `region.lake_at(x, z)`, `region.river_dist_at(x, z)`, live `sky.sun` azimuth, and regional prevailing wind vector.

6. **Stream Native Fauna in a Floating-Origin Ring Pool (`280 m` Active / `320 m` Recycle)**:
   - Do **not** spawn thousands of `Node3D` animals across a `100 km` map at startup.
   - Instead, wrap each biome's `ensure_prototypes(lib_dir, tex_fn)` and `_spawn_animal(sp, parent, sc, phase)` in a shared `XaFaunaStreamer` node parented to `SceneAnchor`:
     - Partition the `280 m` disk around the player into deterministic `64 × 64 m` sphere-frame cells `(ci, cj) = floor(sphere_xz / 64.0)`.
     - Seed `KRand.cell(BIOME_SALT, ci, cj)` to decide `0..2` fauna home anchors in that cell from the active biome SDF weight + physical guild (`P(y)`, `heat_at`, water proximity, `slope <= max_slope`, and `KHazardWorld` hot/acid exclusion!).
     - Acquire/recycle articulated `Node3D` rigs from a per-species object pool when cells enter/leave `320 m`, step limb/wing animation at `60 Hz` within `90 m`, `20 Hz` at `90–200 m`, and `6 Hz` beyond `200 m`.

---

## 3. Per-Biome Open-World Deployment Blueprints

### A. God's Hearth (`godshearth` — Climax "Alien Yellowstone" Super-Caldera)

- **Source Modules Ready to Call in Place**:
  - Flora (5-stage builders + 1K PBR dresser): `godot/godshearth/gh_climax_flora.gd`
  - Endemic Fauna (7 articulated species): `godot/godshearth/gh_fauna.gd`
  - Spring/Terrace/Sinter Builders & Shader: `godot/godshearth/gh_station_look.gd`, `godot/shaders/gh_thermal_pool.gdshader`
  - Caldera Cliff Stratigraphy: `strata_palette == 4` in `godot/shaders/biome_testbed_ground.gdshader` & `opal_vein_mode == 3.0` in `godot/shaders/catch_bowl_rock.gdshader`
- **SDF Mask & Neighbour Ecotone**:
  - Bake `gods_hearth.png` + `.json` (`--biome="gods hearth" --cell=16 --check`), recording all 5 canonical stations (`prismbasin`, `ventgrove`, `terraces`, `amberheadwall`, `xanaduspill`).
  - Use `BAND = 340.0 m, JITTER = 150.0 m` along the northern/eastern spillover border into the **Vale of Xanadu** (`xanaduspill` breach gorge) so Climax Caldera Hearths interfinger naturally with Xanadu's upper canyon flora.
- **Continuous `KTHERM` Geothermal Zoning (`XaHearth.heat_at(sx, sz)`)**:
  - Bake or evaluate a sparse spatial hash of caldera vents, fissure lines (`ventgrove`), boiling lakes (`prismbasin`), and travertine spring heads (`terraces`), returning ground temperature `T_soil` (`°C`):
    1. **`T_soil >= 62 °C` (Boiling Sapphire Core & Sinter Apron)**: Suppress all trees and grass (`bare_ground = 1.0`, melts snow in `es_ground.gdshader`); place `gh_boil_cup` chalices, `gh_brimstone_lily`, and glowing nocturnal `gh_ember_mat` crusts around `gh_thermal_pool.gdshader` pools.
    2. **`26 °C <= T_soil < 62 °C` (Climax Hearth Forest Belt)**: Primary 5-stage recruitment ring for `cathedral_organ_hearth` (14–22 m multi-pipe basaltic-sinter giants), `climax_caldera_hearth` (iridescent pleated thermal fans), and `candelabra_vent_hearth`, plus `gh_steam_fern_cluster`. Drive thermal-fan openness continuously from `clamp(0.65 * heat_norm - 0.45 * insolation_noon, 0.0, 1.0)` (fans open wide to drink geothermal steam at night/winter and fold silver-shut against fierce noon sun!).
    3. **`10 °C <= T_soil < 26 °C` (Mineralized Ghost-Tree Fringe)**: `bobbysock_ghost_hearth` (white silica-wicked lower trunks), `obsidian_pine`, and `gh_sinter_sedge`.
    4. **`T_soil < 10 °C` (Cool Caldera Rim & Ring-Fault Talus)**: `obsidian_pine` + background montane conifers/sward.
- **Sited Landforms (`xa_godshearth_sites.gd :: place(region)`)**:
  - Carve **Grand Prismatic Spring & Hot Lake** (`prismbasin`) via `region.add_basin`, dressing its concentric sapphire-to-emerald-to-tangerine thermophile bacterial rings with `gh_thermal_pool.gdshader`.
  - Carve **Mammoth Rimstone Terrace Flights** (`terraces`, 18 scalloped multi-lobed travertine/geyserite dams stepping down to the hot lake) using `gh_station_look.gd`'s rimstone builder + `add_basin` flat water steps.
  - Extrude **Obsidian-Pancake Coulee Lobes** (`ventgrove` / `amberheadwall`) and **Spillway Mud-Cauldrons** (`xanaduspill`) *before* `carve_rivers()` routes the caldera's outlet river down through `xanaduspill` into Xanadu!
- **Ground Shader Port (`es_ground.gdshader`)**:
  - Port `strata_palette == 4` inside `gods_hearth_mask` on `steep > 0.14`: black ilmenite-sheen `tibasalt` flows interleaved with blazing orange **Pele's-Amber** volcanic glass-bead lenses, vitreous mahogany-swirled `obsidian-pancake` bands, canary-sulfur vertical fracture veins, and `KTHERM` white geyserite/ochre-iron flat aprons.
- **Hazards & Fauna**:
  - Register boiling pools (`heat` / `acid`) and thin sinter crusts (`sink`) in `KHazardWorld`. Stream all 7 `GhFauna` species (`sinter-strider`, `caldera-goliath`, `steam-skimmer`, `ember-salamander`, `plume-glider`, `brimstone-crowned-elk`, `obsidian-stalker`) zoned by `T_soil` so `sinter-strider` wades shallow `< 48 °C` rimstone terraces while avoiding `> 75 °C` boiling vent throats.

---

### B. Rift (`rift` — Steamy Abyssal Hyperjungle Floor vs. Temperate Cloud-Forest Horst Islands)

- **Source Modules Ready to Call in Place**:
  - Flora (10 architectural/understory builders across 5 stages, строго split `"floor"` vs `"cloud"`): `godot/rift/rf_alien_flora.gd`
  - Native Fauna (10 articulated species: 7 `"floor"` + 3 `"cloud"`): `godot/rift/rf_fauna.gd`
  - Brine/Cascade Shader & Bioherm Builders: `godot/shaders/rf_algal_brine.gdshader`, `godot/rift/rf_station_look.gd`
- **The Key Open-World Mechanism — Barometric & Horst-Scarp Guild Split**:
  - In the open world, the Rift's signature contrast ("two worlds separated by a 500–1,600 m vertical fault wall") emerges **automatically without sub-masks** by reading `xa_climate_hud.gd`'s barometric pressure $P(y) = 1.60 \cdot e^{-y / 8000}$ and terrain slope inside `rift_mask`:
    1. **Abyssal Graben Floor (`y < -250 m`, `P >= 1.65–1.90 atm`, `T_mean ~ 28–34 °C`)**:
       - *Wet Floor & Algal Sea Margins* (`rain_shadow < 0.55` or `lake_dist < 400 m`, matching `jungle` & `floor`): `algal_spire_palm`, `buttress_lacecap_giant`, `cauliflorous_strangler`, `rf_lantern_pod_fern`, `rf_irid_ribbon_reed`, `rf_biolum_gill_cluster`, and dense cyan-emerald 3D sward (`grass_tint = Vector3(0.16, 0.54, 0.44)`).
       - *Dry Lee Graben Floor* (`rain_shadow >= 0.55`, matching `savannah`): `savannah_kopje_parasol`, scattered `algal_spire_palm` at seeps, golden-teal tussock sward, and exhumed basement `kopje` tors.
       - *Terminal Algal Brine Seas*: `flood_basins` below `-650 m` use `rf_algal_brine.gdshader` (iridescent magenta-cyan-gold oil-slick algal blooms + night bioluminescence) ringed by 3D `stromatolite` bioherm domes and steaming hydrothermal `vent_chimney` stacks (`rf_station_look.gd`).
    2. **Fault-Scarp Wall (`steep > 0.32` between `-250 m` and `+350 m`)**:
       - Bare slickensided fault-breccia & `tibasalt` strata in `es_ground.gdshader`, streaked with white waterfall ribbons plunging from the horst rim into spray fog banks at the cliff toe.
    3. **Temperate Cloud-Forest Horst Sky-Islands (`y >= +320 m`, `P <= 1.54 atm`, `T_mean ~ 13–18 °C`, matching `highland` & `plateau`)**:
       - `silver_cloud_crown`, `spiral_epiphyte_cedar`, `horst_table_pine`, `rf_cloud_epiphyte_spire`, `rf_mist_bromeliad_cluster`, `rf_silver_moss_cushion`, and cool celadon-silver turf (`grass_tint = Vector3(0.32, 0.52, 0.46)`).
       - **Zero guild leakage**: `XaRift.guild_at(y)` returns `"floor"` for `y < 0 m`, `"cloud"` for `y > 260 m`, and suppresses lowland giants on horsts (`cloud_trees == 0` on floor, `floor_trees == 0` on horsts — keep this exact invariant in `xanadu_rift_test.gd`!).
- **Altitude-Coupled Atmosphere & Nocturnal Bioluminescence**:
  - Blend `Environment` volumetric fog from dense steamy cyan-jade haze on the graben floor (`density = 0.011`, nocturnal violet-cyan emission) to crisp golden-celadon cloud-bank mist on the horst islands (`density = 0.0055`) as `camera.global_position.y` crosses `[ -150 m .. +350 m ]`.
  - Drive `night_k` (`smoothstep(17.2, 20.2, hour)`) onto all Rift luminescent flora materials and `rf_algal_brine.gdshader` (`night_glow`).
- **Habitat-Segregated Native Fauna (`RfFauna`)**:
  - Gate the 7 heavy-air floor species (`gapemaw-ambusher`, `hookstalker-stilt`, `gloam-hanger`, `spore-drifter`, `slime-grazer`, `thermal-vent-crab`, `kopje-crest-runner`) strictly to `y < -120 m`, and the 3 horst species (`rift-sailwing`, `lichen-cropper`, `rift-stalker`) to `y > +240 m` (allowing `rift-sailwing` thermals out to `180 m` past the horst cliff lips!).

---

### C. Rift Rim (`riftrim` — Three Distinct Rim Worlds Around One Trench)

- **Source Modules Ready to Call in Place**:
  - Flora (9 architectural 5-stage species + 9 understory/shallows species, tagged `"north"`, `"south"`, `"west"`): `godot/riftrim/rr_rim_flora.gd`
  - Native Fauna (9 articulated species: 3 per rim): `godot/riftrim/rr_fauna.gd`
  - 5-Mode Rim Water Shader & Setpiece Builders: `godot/shaders/rr_rim_water.gdshader`, `godot/riftrim/rr_station_look.gd`
- **Three Separate SDF Masks (Never Merge Into One Mask!)**:
  - Bake **three** separate SDF masks from `regions.json` via `bake_biome_mask.py` so each rim owns its exact geographic province and blends smoothly across `BAND = 320 m, JITTER = 140 m` where two rims or a neighbour meet:
    1. `rift_rim_n.png` (`--biome="rift rim n"` · stations `lakes`, `hearths`)
    2. `rift_rim_s.png` (`--biome="rift rim s"` · stations `barrens`, `pass`)
    3. `w_rift_highland.png` (`--biome="w rift highland"` · stations `escarpment`, `gorge`)
- **Continuous Altitudinal Banding Shared Across All 3 Rims (`PLAN.md` §1)**:
  - Inside each rim mask, modulate height, density, and stage cap by `P(y)` / elevation `y`:
    - `y < 2,500 m` (Lower Escarpment / Gorge Foot)
    - `2,500 m <= y < 4,500 m` (Main Montane Belt: full 25–38 m `frost_frill` on N, `mist_frill` & `lobe_larch` cloud belt on W, `barrens` rosette/lobelia plateau on S)
    - `4,500 m <= y < 6,500 m` (Subnival / Krummholz Transition: trees dwarf by `scale *= lerpf(1.0, 0.48, (y - 4500)/2000)`, understory cushions/rosettes/sailwort dominate)
    - `y >= 6,500 m` (Outer Wall Crest / `pass` at `7,500 m, 0.58 atm`: treeless barrens — only stunted `lantern_lobelia` beacons, `rr_sun_rosette`, `rr_sailwort`, `iris_lichen`, `snowblood`, and frozen `Mode 2` tarns!).
- **Sub-Biome Specific Open-World Features**:
  1. **North Rift Rim — "The Glass Rim" (`rift_rim_n`)**:
     - *Hydrology*: Paternoster glacial lake chains (`flood_basins`) use `rr_rim_water.gdshader` `water_mode = 0` (cold teal-violet algal sheen); shallow lake margins (`depth 0..1.6 m`) spawn `rr_glass_cane` (3–5.6 m translucent jointed canes) + 3D `algal_dome` stromatolites; outlets crossing the Rift scarp lip spawn `water_mode = 4` hanging-valley cataract plunges + mist plumes.
     - *Winter Geothermal Oases (`hearths`)*: At `Old Hearth` and scale-model geothermal vent pins inside `rift_rim_n`, evaluate `KTHERM`: melt a `115 m` snow-free disc in `es_ground.gdshader`, place `water_mode = 1` boiling geyserite/sulfur/iron pools (`mineral_kind = 0, 1, 2`), glowing `hember` mats, and `GhClimaxFlora` / Hearth fans inside the warm disc while `frost_frill` and winter-closed `bell_fir` stand in the snow ring outside!
     - *Fauna*: `prism-skimmer` (over lake shallows), `bell-horn-stag` (montane glades, `T_soil < 20 °C`), `wall-fowler-cragwing` (soaring along steep `> 35°` lake & Rift walls).
  2. **South Rift Rim — "The Black Rim" (`rift_rim_s`)**:
     - *Live Heliotropism & Wind-Vaning*: In `xa_flora.gd`'s chunk builder (or a lightweight vertex-yaw uniform on the South-Rim understory MultiMesh shader!), orient every `rr_sun_rosette` instance's `+Z` axis toward the afternoon/live sun azimuth (`sun_yaw + ±0.11 rad` jitter) so whole plateaus of black-violet rosettes tilt in unison toward the sun, and orient every `rr_sailwort` and `black_krummholz_pine` along the local katabatic rim-wind vector!
     - *Ground Shader (`es_ground.gdshader`)*: On steep `52°–64°` fault scarps inside `rift_rim_s`, add the specular **pseudotachylite fault-mirror glaze** (`roughness = 0.14`, dark obsidian-indigo Fresnel reflection, `PLAN.md` §3 `KSTRATA.glaze`), `rock.lichen.iris` violet-rust boulder crusts, and `ground.snow.algae` crimson-violet **Snowblood** drifts in sheltered leeward hollows (`cav < 0.72`).
     - *Sited Lore Setpiece (`pass`)*: Place Dalab's switchback road cairns climbing to the **Ancient South Tunnel Waystation Adit Portal** (`stations/pass`) complete with its 7 glowing ice-blue Tungang signal lamps (`emission_energy` ramping `1.35 -> 4.20` with `night_k`, matching the nocturnal blue beacons of `lantern_lobelia` and `lobelia-night-hunter`!).
     - *Fauna*: `black-sun-basker`, `frost-wool-strider`, `lobelia-night-hunter`.
  3. **West Rift Highland — "The Veiled Rim" (`w_rift_highland`)**:
     - *Cloud Belt & Hydrological Veils*: Anchor a persistent orographic cloud-belt fog layer across `1,150 m .. 2,450 m` along the West Rim escarpment, `water_mode = 3` copper-peat mirror pools on flat moorland benches (`rr_moor_sponge_veil` + water-filled `rr_mist_cup` tanks), and `water_mode = 4` roaring whitewater cascades down **Chimes Gorge** (`Chimes Riba`).
     - *Dalab's Cultural Patchwork*: Weight `dalab_cork_cedar` (harvested cinnamon lower cork bark) and `rr_dalab_aloe_crop` (Fibonacci `spiral_aloe` + golden grain) by proximity (`< 3.5 km`) to **Ledge**, **Chimes**, and Dalab's road corridor, while wild cloud-forest slopes carry leaning `mist_frill` draped in 3 m copper-gold `veil_thread` and mixed summer-green / autumn-violet-gold `lobe_larch`.
     - *Fauna*: `veil-drake-glider`, `dalab-pack-saurian`, `mist-cup-drinker`.

---

### D. Galvanic (`galvanic` — "The Rift Battery" Geochemical Band Biome)

- **Source Modules**: `godot/galvanic/gv_electro_flora.gd`, `godot/galvanic/gv_fauna.gd`, `godot/galvanic/gv_station_look.gd`, `godot/shaders/gv_galvanic_water.gdshader`.
- **Why Galvanic Deploys as a Geochemical Band Inside Host Regions (`biomes/galvanic/PLAN.md` §0)**:
  - Galvanic is not a climate/altitude polygon of its own on `regions.json`; it is an **electrochemical ore-strand band** triggered wherever massive `ZnS` (sphalerite) + `FeS2`/`CuFeS2` (pyrite/chalcopyrite) sulfide ore (`KRES` `zinc >= 120` or hydrothermal brine vent rims) meets a fluctuating terminal-sea shoreline (`-2,600 .. -2,585 m` around the Eastern Terminal Sea near **Sauropolis** `5.1 px 780, 1576`, **East Abyss** brine shores, or **Throne** acid vent fans).
- **Continuous Electrochemical Field (`XaGalvanic.cell_at(sx, sz, day, sidereal_t)`)**:
  - Port `GALV_PHYS` (`biomes/galvanic/src/40-galvanic-cell.js`) into `xa_galvanic.gd`:
    1. **Seasonal Shoreline & Water-Table Swing (`±1.2 m/yr`, `day 70` dry minimum -> `day 250` anoxic flood maximum)** + **Sidereal Tidal-Libration Pump (`GALV_PHYS.tide(t)` -> `1.6×` daily current pulse)**.
    2. **Acid Runoff & Ochre-Drop pH Gradient (`pH 1.6 -> 4.5`)**:
       - `pH < 2.8` (wine-red ferric-sulfate acid rills & mound toes): `crust` (printed-board wire crust), `runner` (yellow elemental-sulfur insulated root cords), `vitriolmat`, `sphaleriteweb`, `sulfurchimney`, `gossanseep`, `tidevalve`.
       - `2.8 <= pH <= 4.0` (the schwertmannite/jarosite ochre-drop zone): stepped orange `ochreweir` rimstone terraces, `mast` (brass pyrite/greigite cathode rods + pale oxygen-reducing frills), `compassvane` (aligned to Krator's magnetic meridian!), `copperplume`, `vitriolhair`, and millennial peacock-tarnished `reef` mounds.
       - Seasonal flood & Atlantis-II-Deep hot metal brine rim (`T_brine ~ 60 °C`): 16+ relict black-smoker `cathodetower` chimneys, `brineshunt` insulated cable-bridges, `jar` (store jars), `ionbladder`, `greigitesponge`.
       - `pH > 4.5` (unpoisoned upland hills above the water table): galvanic life drops to `0`, and Rift `XV` savanna kin trees (`savannah_kopje_parasol` / baobab / dragon-tree) start abruptly at the zinc-toxicity line (`PLAN.md` §7)!
- **Strict Non-Emissive Rule (`PLAN.md` §2 & §16)**:
  - **Zero bioluminescence and zero `EMISSION` anywhere in `galvanic`** (`0.4–0.87 V` at `4–44 mW/m²` cannot glow or arc). All visual brilliance comes from **thin-film bornite/chalcopyrite peacock-ore oxide tarnish** (`mode = 1` iridescence on `KratorBiome.BARK`) and crisp mineral oxidation contrasts (wine-red acid water, orange ochre terraces, canary sulfur cords, blue/white vitriol efflorescence, and dark Atlantis-II-Deep brine).
- **Endemic Electroreceptive Fauna (`GvFauna`)**:
  - Stream the six-limbed **Ochre Wader** (keratin-booted acid-stream wader hunting `mast` frills by electroreception) and **Vitriol Crust-Skitter** / **Gossan Thermals-Kite** strictly along `< 42 °C` shallow acid riffles and dry gossan ridges (`KHazardWorld` `acid` / `poison` / `60 °C` deep-brine tags active for the player walker).

---

### E. Combined Mountainous / Volcanic / Glacier Suite (`godthrone` + `copperglacier` + `firebliss`)

- **3-Tier Near / Mid / Far Terrain & Rock LOD Continuity**:
  - Compute smooth float32 heightfield normals + multi-ring ridge/cirque/barranco cavity AO across **both** near chunks and far horizon rings (`build_far_nc_texture` / `es_ground.gdshader` `CUSTOM3`) plus distance-graded meso/macro triplanar rock & ice grain (`260 m -> 2,400+ m`) so distant volcanic cones, glacier tongues, and caldera walls never drop into flat vertex-colored triangles.
  - Stream 3D rock/ice MultiMesh tiers out to `2,200+ m`: Near (`0–260 m` talus, volcanic bombs, ventifacts, cuprite/malachite erratics, obsidian debitage), Mid (`260–1,100 m` columnar `tibasalt` palisades, `obsidian-pancake` spines, blue-ice seracs, sulfur chimneys), and Far (`1,100–2,200 m` skyline ridge monoliths, dike hogbacks, nunataks, and icefall serac walls).
  - Bind biome-authentic `es_ground.gdshader` strata inside each SDF mask:
    - **`godthrone`**: `tibasalt` + lunar orange/black glass-bead fountain halos above the `8.5 km` dry-cold line, ochre `palagonite` below, `megabreccia` overturned-flap blocks on the Outer Wall crest (`rim`), and **Bloodfalls** crimson iron-brine ice staining + `ground.riverweed.red` down **Qol Ḍrāi** (`blood`).
    - **`copperglacier`**: `secondary-ejecta` crater collar + `contact-marble` seamed with vivid green malachite & azure azurite (`azurite`, `pass`), `ice.glacier.verdigris` banded blue glacier tongues + `KGLACIER` ice-cave portals & calving tarn bergs (`snout`, `icefield`), and metallophyte `frostcoral` / `copperflower` gated by `KRES` copper prospectivity.
    - **`firebliss`**: Bimodal `tibasalt` / vitreous flow-banded `obsidian-pancake` domes (`5` flat-topped Glasses), `KTHERM` geothermal snow-melt valleys (`vale`, `glen`, `east`) with steaming Taupō-style sinter/mud-pot basins, **Firebliss Mons** glaciated fumarole crater (`mons`), and seasonal **Kimr / Fellgang** hunting & obsidian-knapping camps.

---

### F. Highlands & Lowlands 5-Biome Suite (`swhighlands`, `swlowlands`, `nwlowlands`, `nhighlands`, `shighlands`)

- **Source Modules**: `godot/highlands_lowlands/hl_flora_and_landforms.gd`, `hl_fauna_and_sites.gd`, `hl_region_pass.gd`.
- **Five Separate `L8` SDF Masks (`BAND = 340 m, JITTER = 150 m`)**:
  1. **`swhighlands`** (`sw_highlands.png`): Dissected red-sandstone & basalt tablelands, 5-stage `candelabra_euphorbia`, `flat_crown_acacia`, and `highland_dragon_tree`, terraced dry-stone pastoral compounds, and upland ungulate/raptor rings.
  2. **`swlowlands`** (`sw_lowlands.png`): Warm monsoon alluvial floodplains, oxbow backwaters, 5-stage `buttress_fig`, `rain_samanea`, and `floodplain_bamboo_clump`, raised-pile timber/thatch granaries, and wetland wading/megafauna guilds.
  3. **`nwlowlands`** (`nw_lowlands.png`): Coastal-maritime mist plains & wind-sheared heath-woodland mosaics, 5-stage `wind_cypress`, `peat_birch`, and `coastal_wax_myrtle`, flagstone causeways, and lowland cervids/waterfowl.
  4. **`nhighlands`** (`n_highlands.png`): High cold continental granite/slate massifs & alpine meadows (`>= Skywatch` bar), 5-stage `montane_cedar`, `subalpine_larch`, and `alpine_cushion_heath`, snow-line scree fans, and yak/takin/ibex herds.
  5. **`shighlands`** (`s_highlands.png`): Cool windswept tussock-moor & glaciated tors, 5-stage `southern_beech`, `moor_tree_fern`, and `tussock_speargrass`, dry-stone windbreaks, and flightless ratite / wool-grazer guilds.

---

### G. Crater Drylands & Savannah Rim (`crater-drylands`, `savannah-rim`)

- **Source Modules**: `godot/crater_drylands/cd_flora_and_landforms.gd`, `cd_region_pass.gd`, `godot/savannah_rim/sr_flora_and_landforms.gd`, `sr_region_pass.gd`.
- **Crater Drylands (`crater_drylands.png`)**: Impact-breccia ejecta blankets, concentric inner/outer crater ramparts, desiccation-cracked `salt` pan sumps, and rotational fire-burn mosaics (`burn` charcoal-ash sward gradient -> pioneer `pyrophyte_grass_tree` & `copper_mallee` -> climax `bottle_kurrajong`).
- **Savannah Rim (`savannah_rim.png`)**: Rim-scarp Miombo/Acacia-grade woodland grading from `serim` (`incense_boswellia` frankincense outcrops + resin-tapping camps) and `erim` (tall pale-barked `combtree_beehives` with horizontal tualang limbs and welded golden *Apis dorsata* D-shaped wax comb curtains + red-laterite cathedral termite spires) down `rim-slope` ecotone into neighboring lowlands (`0` leaked `eastabyss/pod` or bare `barkU` sticks).

---

### H. Unified Geothermal Life: Thermosynthetic Hearths, Hot-Country Stills, Sidereal-Breath Gills & Siphons

- **Source Modules**: `godot/hearths_gills/hg_thermosynth_and_gills.gd`, `godot/shaders/hearth_fan_fold.gdshader`, `godot/tectonic_basin/tb_flora.gd`.
- **Two-Country Thermosynthetic Hearths (`rift_rim_n` `3.4–3.7 km` Rim Dress vs `oidong` `4.3 km` Cold-Rosette Dress)**:
  - Driven continuously by `KTHERM` ground temperature `T_soil`, solar elevation, and Giant equinox eclipse state (`hearth_fan_fold.gdshader` right-hand-rule hinge `d_tilt = rest_tilt - target_tilt`, **`0` bioluminescence**):
    - `T_soil >= 60 °C`: Bare fumarole mouths + `ember` radiator mats; `40–80 °C` pool rims carry convective `kettle` (`boil_cup`) chalices.
    - `25 °C <= T_soil < 60 °C`: Live 5-stage `hearth` heat-pipe discs (`coal` moss floor, `tallow` wax beads exuded on stalks) — folded into silver-green photosynthetic spindles by day, opening black radiator fans flat to the zenith at night **and** for up to 2 hours at midday during Giant eclipse seasons; ringed by `10–25 °C` creeping `stoker` runners, `shade` caps, and outer concentric rings of white hollow `stalkdead` pipes recording centuries of `< 1 m/yr` vent migration.
    - Subterranean Tungang warm-vent holds (`hearths/crystals`, `hearths/hold`): enclosed rock vaults, giant hydrothermal selenite prisms, dark-crop beds, and `hearth_wax` / `hearth_brine` trade parcels (`KratorItemCatalog`).
- **Hot-Country Cousin — The Stills (`geyser/stills`, `ringisles`, `throne`, `-400..-1,600 m`, `1.9–2.0 atm`)**:
  - Rooted strictly in `119 °C` boiling pools/cones outside the scald spray line: `15–30 m` `still` heat-pipe giants whose unsilvered black fans stand **across the sea wind** and **edge-on to the sun** all day, folding shut on `WATER.geyser` warning/eruption flinch (`pre`/`dur`), paired with white silicified `stillglass` ghosts, warm-runoff `sailcup`s, and scalded-apron `spraymat`s.
- **Sidereal-Breath Gills (`godthrone` Red Gills, `catch`/`twins` White Gills & Candles, `xanadu` Alph's Head)**:
  - Driven by Krator's sidereal tidal-libration phase `GILLS.breath(t)` (`ph = TAU * t * 1.0027379`, drifting ~4 min/day alongside the Giant's `1.6°` daily nod):
    - *Red Gills* (`godthrone/gills`, `gills-ladder` `5.4 -> 8.7+ km`): Radial `KCAVERN.trench` swarms lined with `10–90 m` flared rust-and-black `breath_pipe` chimneys, `rust_collar`s, `GILLS.breath(t)`-driven `bellows` diaphragms, streaming/sucked-in `fringe` filaments, in-breath-only faint blue `throat_lamp`s, downwind ferric `dewmat` / `saltcup` / `rustwood` / rolling `rollbead` breath meadows, stepping upslope into Erebus fumarolic `icepipe`s (`8.5–12 km`) and `frost_jet`s (`12–15 km`).
    - *White Gills, Qadal Candles & Pass* (`catch/gills`, `gills-candles`, `gills-pass`): Serpentinite brucite-carbonate squat branching white reefs, burning H2-CH4 blue `candles` (`heat` `KHazard`), Flashing-Eye Monks' pipe-base cells & Geomancer capped gas-house, and caravan chain-and-cairn pass ladder.
    - *Alph's Head* (`xanadu/gills`, `~6.3 km`): Subglacial white gill chimneys over the Sacred River reservoir forcing the daily `90 m` `Alph-bi Bhlo` chasm fountain eruption on peak out-breath.
  - Wire `KHazardWorld` (`gas`/anoxic H2-CH4-H2S out-breath plumes, `suction` in-breath throat draughts, `heat` candles/boiling pools) and trade goods (`hearth_wax`, `hearth_brine`, `gill_oxide_ore`, `siphon_wax`).

---

### I. Rheolith Mineral-Siloxane Biosphere (`rheolith` & 21 Volcanic Host Stations)

- **Source Modules**: `godot/rheolith/rh_volcanic_pass.gd` (pure GDScript twin of `RHEO_PHYS`), `godot/data/stations/rheolith/*_rig.glb`.
- **Continuous Geochemical & Thermal Envelope**:
  - Active across `throne`, `godthrone`, `firebliss`, `copperglacier`, `highrift`, `siphon-pits`, and dedicated `rheolith` stations (`blister-bench`, `solfatara-glen`, `vitriol-bath`, `slag-delta`) wherever volcanic `HF`/`H2SO4`/`SO2` fumarolic flux meets basaltic/obsidian/skarn silica (`110–340 °C` pore space, **`0` bioluminescence**, matte `0.85–0.92` vesicular basalt/sinter roughness with `clearcoat_enabled = false` on `bell_blister` domes).
  - Streams all **4 live subsurface mineral-siloxane guilds**, **8 surface mineral byproducts** (including exfoliating white silica `collars` and radial cristobalite `star-eggs` graded across Near/Mid/Far distances), **4 harvestable alchemical reagents** + Ranj's **Hot Vitriol Bath** retort rig (guarded by `ResourceLoader.exists` + flush plinth seating), Ranj's physiological heat/acid viability envelope, and `heat`/`acid` `KHazardWorld` zones.

---

### J. Active Volcanic Lava & `KLava` Bingham Flows (`throne`, `godthrone`, `firebliss`, `highrift`, `slabfields`)

- **Source Modules**: `godot/shaders/krator_lava.gdshader`, `godot/volcanic_lava/vl_lava_pass.gd`.
- **Pre-River Siting & Three Physical Shader Modes**:
  - Carve caldera lava-lake craters (`throne/caldera-rim`), pyroduct skylight trenches, and Bingham flow channels via `Sites.place(region)` *before* `carve_rivers()`, suppressing rock-stack landforms and flora inside active lava polygons.
  - Bind `krator_lava.gdshader` across **`mode 0`** (`lowbias32` dual-Voronoi convective crust plates + Planckian blackbody incandescence `580–1180 °C`), **`mode 1`** (`KLava` cellular-automaton Bingham pahoehoe sheets, levees, and ropy cord folds), and **`mode 2`** (`280 m` Pali lavafalls, littoral `laze` steam plumes with `billboard_keep_scale = true`, localized rock underglow preserving `volumetric_fog_emission_energy == 0.0`, and `lava`/`heat` `KHazardWorld` polygons).

---

## 4. Universal Open-World Authoring Checklist for All Future Biome Punch-Ups

Every new biome or regional pass (starting immediately with **Godthrone + Copper Glacier + Firebliss**) must be authored against these 8 rules so open-world deployment is a plug-in operation rather than a rewrite:

| # | Contract Area | Station Testbed Requirement (`godot/<biome>/`) | Open-World Hook (`godot/xanadu/` or `godot/<sphere>/`) |
|---|---|---|---|
| **1** | **Thread-Safe Flora Cooking** | Expose `static func build_prototypes(protos: Dictionary, by_species: Dictionary) -> Dictionary` using pure `SurfaceTool`/`ArrayMesh` math (`0` `SceneTree` or texture calls). | Invoked directly inside `xa_flora.gd`'s `WorkerThreadPool` task. |
| **2** | **Shared 1K PBR Texture Cache** | Expose `static func dress_materials(protos, repo, tex_cache, dream_k) -> Dictionary` reading `core/materials/library/*` through a caller-supplied `tex_cache`. | Invoked once in `xa_flora.gd :: _adopt_lib()` sharing one global `tex_cache`. |
| **3** | **Continuous Physical Selectors** | Drive species/rock/ice/lava choice via continuous helpers `(P_atm, T_c, heat_c, slope, moisture, ore_grade)` rather than hardcoded `if station_id == ...` only. | Driven directly by `XaClimateHud` (`P(h)`, `T(h)`), `KTHERM`, `KRES` (`geology.json`), and `region.slope_at`. |
| **4** | **Geomorph & Rebase-Safe Shaders** | All terrain/cliff/glacier/volcanic strata functions take world-stable `vec3 p_world` + camera `dist` and degrade gracefully across Near (`0–260 m`), Mid (`260–1,400 m`), and Far (`1.4–9+ km`) without high-frequency Nyquist aliasing. | Plugs straight into `es_ground.gdshader` using `ps0 = v_w + vec3(noise_off.x, 0.0, noise_off.y)` inside `<slug>_mask`. |
| **5** | **3-Tier Near / Mid / Far Rock & Ice LOD** | Outcrops, columnar palisades, lava ribs, pancake-dome spines, and glacial seracs populate Near (`< 260 m`), Mid (`260–1,100 m`), and Far ridge/horizon silhouettes (`1,100–2,400+ m`) with terrain-matched basal skirts (`catch_bowl_rock.gdshader`). | Streamed per ground chunk ring (`LOD 0..2` near/mid MultiMesh, `LOD 3+` major ridge monoliths/seracs + matched far strata). |
| **6** | **Pre-River Basin & Landform Siting** | Encapsulate hero geological carvings (craters, ice caves, rimstone dams, Bloodfalls, lava-tube skylights, patera/dome scarps) in deterministic site builders returning structured placement records. | Called in `xa_<biome>_sites.gd :: place(region)` *before* `region.carve_rivers()`, reporting `{want, placed, outside, notes}`. |
| **7** | **Pooled Ring-Streamed Fauna & Hazards** | Separate `ensure_prototypes(lib_dir, tex_fn)` from `_spawn_animal(...)`, tag `InspectPick` (`StaticBody3D` layer 1) with `krator` metadata, and respect `KHazardWorld` exclusions. | Pooled in `64 m` deterministic sphere cells within `280 m` of `SceneAnchor` (`320 m` recycle). |
| **8** | **Negative-Paired Audit Suite** | Assert 5-stage cohorts, landform/LOD tier counts, treeless-zone invariants, and sub-biome segregation in `godot/tests/biome_testbed_test.gd`. | Paired with `godot/tests/xanadu_<biome>_test.gd` (mask, library, lattice, ecotone `band=0` negative, sites `outside == 0`) + 1080p RTX audit. |
