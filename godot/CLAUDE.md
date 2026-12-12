# Godot 4.7.2 Rules (`godot/`)

Read `.agents/skills/godot-worldbuilding/SKILL.md` (and its `references/pitfalls.md`) before porting building kits, authoring Godot-native settlements, writing procedural `SurfaceTool` / CSG architecture, or editing `.gdshader` files.

## Hard Invariants for Every `godot/` Change

1. **Executable & Renderer Verification**:
   - Godot version is **4.7.2-stable**. Run automated logic/physics tests with `--headless --path godot -s res://tests/...`.
   - **Never claim visual completion from `--headless` runs alone.** Always capture screenshots **without** `--headless` on Vulkan Forward+ (e.g. `kits_inspector.tscn -- --shot-batch=<json>` or scene shot flags) and inspect every rendered `.png` with `read_file` before reporting done.

2. **Architecture, Load Paths & Tectonics**:
   - **Hybrid Settlement Architecture**: Use Godot-native procedural builders for terrain integration, hero multi-tier landmarks, walkable domes, custom shaders, and live mechanical/optical rigs; instantiate packed cultural `.glb` kits (`res://data/kits/<kit>.glb`) and Longsong PBR textures for vernacular buildings and fine interior props.
   - **Physical Support & Access**: Every elevated canopy, pavilion, rooftop terrace, or gate tower must have visible structural supports (columns, brackets, corbels) and a physical stair or ladder with walkable headroom (`>= 2.2 m`). Hanging banners/pennants must verify valid geometry at both tether points or suppress themselves.
   - **Gravity-Fed Hydrology & Real-Time Water**: Never place pumped waterfalls on high towers/terraces without an upslope catchment; place contact-spring grottos/stepwells at realistic cliff bases. All settlement and kit fountains must use the real-time `core/water` shader rig (`water_still.gdshader` + `fountain_jet.gdshader` via `krator/kit_fountains.gd`), never static colored discs.
   - **Upward Sightlines**: Size rooftop dome tambours (`~4.5–5.0 m` vertical drum) and high-contrast materials against steep (`~45°`) ground-level approach sightlines so parapets never eclipse crowning domes from below.

3. **Procedural Mesh Winding, Seams & Colliders**:
   - **Vulkan CW Winding**: In Godot 4 `SurfaceTool`, outward front faces wind **clockwise** (`((v1 - v0).cross(v2 - v0)).dot(N) < 0`). Never let exterior curved roofs/apses carry downward normals (`ny < -0.82`), or `KratorKitLighting.split_indoor_surface` will move them onto interior Layer 2.
   - **Zero Z-Fighting, Zero Chord Gaps & Battered Wall Openings**: Trim orthogonal side walls by `d - 2.0 * wall_thick` at corners. On tapered/battered conical drums (`R_bot > R_top`) or battered walls, tilt window/pilaster assemblies by `-atan2(r_bot - r_top, drum_h)` at `r_cone(y)` with deep jambs absorbing cylinder sagitta (and skip bays crossed by exterior stairs) so masonry never slices through window sills. Never butt straight rectangular `BoxMesh` stair landings against circular decks; snap curved annular-sector landings (`_add_annulus_sector_snapped`) onto the exact same `N`-gon vertex grid and radius as the circular deck. Use hollow `_add_annulus_ring` collars above vaulted ceilings — never solid `CylinderMesh` caps.
   - **Impenetrable Volumetric Colliders**: Never rely on single-sided `create_trimesh_shape()` (`backface_collision = false`) for walls, drums, or columns. Use volumetric `BoxShape3D` ring segments, `CylinderShape3D`, or convex shapes, enable `collide = true` on projecting pilasters/jambs, cut doorway thresholds/plinths down to walkable step heights, and verify with headless `CharacterBody3D.move_and_slide()` walkthrough tests.

4. **Materials, UVs, AgX Color & In-World Language**:
   - **Longsong Interior Bar**: Lock static masonry/marble to `1:1` world-metre triplanar PBR scales (`~1.92 m` brick = `0.24 × 0.08 m` courses; `~2.40 m` marble with zero cylinder pinch seams). Normalize Godot `BoxMesh` face shaders with `fract(UV * vec2(3.0, 2.0))`. Use object-UV PBR + inverse scale (`1/lw, 1/lh, 1/lt`) on swinging `KDoor` leaves so wood grain rotates rigidly with the door.
   - **AgX Linear Colors & Warm Lighting**: Convert sRGB hex colors to linear space before writing vertex/shader albedos so kits never look washed out under `TONE_MAPPER_AGX`, and calibrate night window/lamp emission (`~0.45–0.60` for oil lamps) to avoid AgX highlight blowout.
   - **Zero English In-World Signage**: Never place English/Latin `Label3D` nodes or English text on 3D architecture. Render canonical cultural scripts and lexicons from `lore/tongues-of-krator.html` (e.g. normal-mapped syllable/glyph block-seal plaques) and keep English strictly in HUD overlays/tooltips.

5. **Telescopic & Sky Shaders**:
   - Never multiply unbounded time/day counters by latitude functions (`lon + day_t * f(lat)` winds clouds into barber-pole stripes at `Day 40+`). Use rigid rotation + bounded oscillatory Rossby/3D phase orbits, 32-bit float quintic gradient noise (not 8-bit `sampler3D` finite differences) under telescopic zoom, isotropic `1:1:1` coordinates for Earth-like synoptic clouds, and cast surface drop-shadows.

6. **Godot-Native 1K PBR Characters, Modular Cargo & Zero-Orphan World Wiring**:
   - Activate `character-modeling` for `krator/character/` or `tools/godot_native_garments/`: keep HTML-parity `core/charactermodels/` untouched on native overlay builds (`KCharNativeKits`), supply Lengyel `TANGENT`s + `orm_tex` (`R=AO, G=Rough, B=Metal`) to `kchar_push.gdshader`, encode 1K Albedo/Normal as JPEG Q95 + `512×512` ORM, and evict `KCharFigure._cache` in bulk sweeps.
   - Activate `krator-props-and-furniture` for `data/props/trade/`, `hero_station_rig.gd`, `caravan_spawner.gd`, and interiors: rest cargo/station `.glb`s at `min_y = 0.000 m`, attach cultural emblems dynamically via `Socket_*` from `cultural_packaging_kit.glb`, and wire every new prop/furniture/station through Waves A–D (`walk.gd`, `catalog-props.glb`, `pick_pool_test.gd`).
   - Reuse existing `kits/fauna/models/*.json` meshes first (`0` paid Meshy calls without owner sign-off) and project 3D glossy eyes (`add_gaze_eye`, `rough = 0.04`) orthographically onto outer skull surfaces; keep `Pivot_PlatenBlock` decoupled from bounded front-arc press levers (`press_bar_y`) in `hero_station_rig.gd`, and set `layers = 3` on indoor settlement fixtures.

7. **Embodied Simulation, Vehicles, Flora/Weather & Avatar Invariants**:
   - Activate `sim-integration` to audit or extend a town's sim against Skywatch's rules (containers, carriers, money, governor, spoilage, trade).
   - Activate `painting-to-3d-world` (`5ad`) and `godot-worldbuilding` (`§19–§20`) for settlement sims, vehicles, flora/weather, and player avatars: **zero placeholder box `MultiMesh` NPCs/carts**, `0` off-bed sleepers, `0.00000` goods/money ledger residual, `Node.duplicate()` template sharing for runtime `GLTFDocument` rigs (`fauna_rigged.glb`), sequential invariant vehicle headway (`>= 4.8 m`, `0` building clips), empty-handed instrument peering, **3rd-person-walk-only** player avatar visibility, coupled 3D bark+foliage + settlement lawn/verge 3D grass + surface snow accumulation, strictly alphabetical `.godot/global_script_class_cache.cfg`, and quoted `'--'` CLI args in PowerShell.

8. **A Biome in the Open World Runs Its Stations' Own Builders** (the owner, 2026-12-08):
   - When a biome is deployed into an open-world region (`xanadu_open.gd` and its kin), its features come from the **station's own builder**, called in place on the region's ground (Opal Valley: `xanadu/xa_opal_sites.gd` builds the glacier cave with the station's own cave builder and the cliffs with the station's strata), never a re-drawn stand-in. Write a lighter copy only where the station's builder cannot run there (a fixed-site frame, a cost the open world cannot pay), and say why in the code and the hand-off.
   - Feed the builder the open world's ground (seat on `height_at`, dig basins with `add_basin`), and audit every station element in the open world: it is placed, it stands on the drawn ground, it reads as the station's in an inspected GPU shot.
