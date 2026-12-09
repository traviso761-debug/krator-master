# Godot Biome Testbed, 5-Stage Flora, Geology & Zero-Glow Atmosphere Pitfalls

Extracted from the 25-biome Godot Biome Testbed campaign (`godot/biome_testbed.gd`, `godot/<biome>/`, `godot/shaders/biome_testbed_ground.gdshader`, `godot/tools/export_biome_testbed.py`) so `pitfalls.md` stays focused on architecture, kits, and settlement sims.

---

## 1. Sky-Coupled Day/Night Haze & Strict Zero Night-Glow Invariant
- **Symptom**: Daytime vistas look milky/washed-out under `TONE_MAPPER_AGX`, and nighttime (`21:00–04:00`) terrain ridges glow with an unnatural cyan/green haze against the pitch-black starfield.
- **Root Cause**: Unscaled daytime `fog_density` flattens mid-distance contrast, while *any* non-zero `env.volumetric_fog_emission_energy` turns the fog volume into a self-luminous screen in front of dark terrain at night.
- **Rule**:
  - Lock **`env.volumetric_fog_emission = Color.BLACK`** and **`env.volumetric_fog_emission_energy = 0.0`** at **all** hours in every biome.
  - Scale `fog_density` and `fog_aerial_perspective` by `day_w = clampf(sun_alt_factor, 0.15, 1.0)` and `lerp` `fog_light_color` toward near-black (`Color(0.025, 0.03, 0.04)`) by `night_k`.
  - In genuinely bioluminescent biomes (`rift`, South Rim `lantern_lobelia`, `godshearth` nocturnal `hember` crusts), drive glow strictly from localized plant/water surface shaders ramped by `night_k` — never from global fog emission (and enforce `0` emissive materials in non-bioluminescent biomes such as `galvanic` and `tectonic_basin`).
  - Always capture and `read_file`-audit at least one `01:30` night screenshot verifying crisp dark silhouettes against stars and ringed planet.

## 2. 8-Point Perimeter Slope Seating, `HillsideTerracePlinth` & Dry-Shore Audits
- **Symptom**: Calved glacier boulders, outwash rocks, or flora hover off sloped ground; cliffside tollhouses and homestead huts hang half-suspended over air; high-mountain or caldera camps spawn underwater at `(0, 0)`.
- **Root Cause**: Sampling `terrain_h(wx, wz)` at center `(0, 0)` ignores footprint drop across `12°–38°` slopes and ignores `water_h(wx, wz)` when a station's `(0, 0)` origin sits inside a tarn or caldera lake.
- **Rule**:
  - Sample an **8-point perimeter ring** around every building/tent footprint (`r = half_extent`):
    - Reject or relocate camp anchors unless **`min_perimeter_terrain_h > max_perimeter_water_h + 0.60 m`**.
    - Sink boulders, seracs, and rock monoliths below `min_perimeter_y - basal_sink` (or pair with `catch_bowl_rock.gdshader` slope-hugging skirts).
    - Whenever `max_perimeter_y - min_perimeter_y > 0.32 m` under a building, seat the structure at `avg/upper` threshold grade and auto-extrude a 1K-PBR ashlar/dry-stone **`HillsideTerracePlinth`** (`BoxMesh` + trimesh collision) down to `min_perimeter_y - 0.4 m`.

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
