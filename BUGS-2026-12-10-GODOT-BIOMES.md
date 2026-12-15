# Godot 42-Biome / 235-Station Overhaul — Upstream HTML Backport & Open Follow-Up Ledger (2026-12-10)

Cataloged during the full **42-biome / 235-station** Godot Biome Testbed overhaul (`bc07dbc14`, `81a15f6ef`), covering:
1. **Upstream HTML / Exporter Defects Caught & Sanitized in Godot (`U1–U16`)** — fixed visually and mechanically in the Godot host (`godot/`), recorded here so the next HTML / `export_biome_testbed.py` ride-along fixes them upstream at the source as well.
2. **Open Godot & Open-World Sphere (`xs01`) Follow-Ups (`O1–O7`)** — next integration steps onto `godot/xanadu_open.gd` and sibling sphere hosts.

---

## Part 1 — Upstream HTML & Exporter Defects Caught & Sanitized in Godot (`U1–U16`)

### Flora & Multi-Part Vegetation Exports

- **U1. Detached cauliflorous `pod` buckets float `0.5–2.5 m` in mid-air across East Abyss and 5 cross-biome ecotone stations**, `eastabyss/pod`, `rift/pod`, `hanging pods`.
  - *Seen in:* `eastabyss/{chasm,lakes,bench}`, plus cross-biome ecotone exports `crater-drylands/salt`, `savannah-rim/{erim,rim-slope}`, `northern-hyperjungle/savanna-edge`, and `galvanic/gossan`.
  - *Root cause:* Upstream JS tree builders scatter pod instances on a fixed cylinder radius around tapered boles/forks without clamping to `r_bole(y)`, and ecotone stations bundle neighboring kits' raw instanced buckets.
  - *Godot fix (`81a15f6ef`):* Centrally hidden across all 42 biomes via `BiomeTestbed._suppress_broken_cross_biome_export_flora()` (`godot/biome_testbed.gd`) and replaced by native 5-stage scale-trees (`godot/arid_east/ae_flora.gd`) and welded comb-trees (`godot/savannah_rim/sr_flora_and_landforms.gd`).
  - *Upstream HTML ride-along:* Embed cauliflorous pod bases `>= 6–10 cm` inside `r_bole(y)` during trunk generation and group multi-part tree buckets under a single species prefix.

- **U2. Umbrella-tree straight `barkU` cylinder sticks poke `0.6–1.4 m` out past flat horizontal leaf plates**, `abyssal-savannah/{barkU,rod,plate,twig,leaflet}`, `umbrella-tree bark`, `eastabyss/{trunk2,leaflet,rod}`.
  - *Seen in:* `eastabyss/savanna-belt` and ecotone stations (`crater-drylands/salt`, `savannah-rim/rim-slope`, `northern-hyperjungle/savanna-edge`).
  - *Root cause:* Upstream acacia/umbrella builder extends straight tapered limb cylinders beyond thin single-plane leaf discs.
  - *Godot fix (`bc07dbc14`, `81a15f6ef`):* Atomically hidden in `BiomeTestbed._suppress_broken_cross_biome_export_flora()` and replaced by native 5-stage umbrella acacias with multi-card arched frond rosettes extending `1.35–1.60×` past every branch tip (`godot/arid_east/ae_flora.gd`).
  - *Upstream HTML ride-along:* Terminate `barkU` limb tips inside multi-card leaf rosettes and add apical crown pads.

- **U3. Exported mangrove boles terminate `~1.5 m` above water without seabed-grounded prop-root hearts**, `biomes/ringisles` (`windward-spice-bay`).
  - *Root cause:* Upstream mangrove instancing places upper stilt crowns at `water_h + offset` without extending central tap-hearts or outer stilt tips down to `terrainH(x, z)` beneath the lagoon floor.
  - *Godot fix (`bc07dbc14`):* `RsRegionLook._ground_mangrove_roots()` (`godot/ring_sea_hyperjungle/rs_region_look.gd`) clusters lower bole vertices in `3.4 m` cells and extrudes central tap-hearts + 4 arched 1K-PBR prop-roots + hovering stilt extensions down to `terrain_h(x, z) - 0.95 m`.
  - *Upstream HTML ride-along:* Extend JS mangrove stilt roots to `Math.min(waterH - 1.2, terrainH(x, z) - 0.5)`.

- **U4. Full-bleed `card.reed` (`v = 0.0`) mapped onto rectangular quads forms flat-topped hedge walls**, `core/materials/library/card.reed/albedo.png` (`catch/lasso` and oasis margins).
  - *Root cause:* `card.reed/albedo.png` has opaque culm pixels running all the way to the top UV edge (`v = 0`), so any rectangular card mapped with `CELL_FULL` shears horizontally across the top.
  - *Godot fix (`bc07dbc14`):* Built 18–26 arching 4-segment triangle-strip *Phragmites* blades pinching width `w * (1 - t^1.45) -> 0` at staggered heights (`1.15–2.38 m`) with nodding `CELL_TOP_MID` seed panicles (`godot/catch_twins_bowl/ctb_flora.gd`).
  - *Upstream HTML ride-along:* Trim top `8%` alpha margin in `card.reed` or use tapered reed blade geometry in `core/biome`.

- **U5. `3×3` (`plants == 9`) foliage atlas sheets missing `cell` UV rect metadata in `pack.json`**, `k-guilin`, `ringisles`, `savage-hyperjungle`.
  - *Root cause:* Several 9-plant botanical card packs record `"plants": 9` in `pack.json` without a default per-species `"cell"` sub-rect, causing naive quad mappers to draw 9 miniature bushes on one card.
  - *Godot fix:* `RsFlora` (`godot/ring_sea_hyperjungle/rs_flora.gd`) auto-derives `Rect2((idx % 3)/3.0, (idx / 3)/3.0, 1/3.0, 1/3.0)` whenever `plants == 9` and `cell` is omitted.
  - *Upstream HTML ride-along:* Emit explicit `cell` arrays for all `plants > 1` entries in `tools/textures/pack.py`.

- **U6. Unanchored cliff-overhang scrub floats off resampled defile canyon walls**, `stalker-gate/defiles`.
  - *Root cause:* Plants placed on narrow analytic JS cliff ledges hover `1–4 m` in mid-air once `Terrain` resamples steep defile walls at `2–4 m` grid spacing (same class as `docs/archive/BUGS-2026-12-02.md` `G4`).
  - *Godot fix:* Ray-clamped / culled overhanging instances lacking solid underlying drawn-mesh triangles in `biome_testbed.gd` / `bc_region_look.gd`.
  - *Upstream HTML ride-along:* Seat cliff hangers against `KDRAWN.h` rather than analytic `terrainH`.

### Landforms, Hydrology & Debug Primitives

- **U7. Far-ring yardang LOD caprocks export without vertical riser skirts ("floating pancakes")**, `catch/white-dragon`.
  - *Root cause:* Far-ring horizontal strata slices in the HTML station omit vertical skirt walls below the caprock slab, appearing as levitating brown discs at `900–1,800 m`.
  - *Godot fix (`bc07dbc14`):* Culled unskirted far caprock slabs and populated grounded 3-tier Near/Mid/Far 1K-PBR Kalut yardang monoliths with basal skirts (`godot/catch_twins_bowl/bc_region_look.gd`).
  - *Upstream HTML ride-along:* Extrude far-LOD mesa/yardang perimeter skirts down to `terrainH - 2.0 m`.

- **U8. Placeholder blue torus + glossy black ball exported in `twins/erebus`**, `biomes/twins` (`erebus`).
  - *Root cause:* Upstream fumarolic ice-cave test marker (`TorusGeometry` + `SphereGeometry` with bare Phong/Standard materials) was left visible in the station export.
  - *Godot fix (`bc07dbc14`):* Stripped the placeholder primitives and replaced with grounded scalloped 1K blue-ice ablation portal + Mount Erebus fumarolic ice chimneys (`godot/catch_twins_bowl/bc_region_look.gd`).
  - *Upstream HTML ride-along:* Delete the debug torus/sphere marker in `biomes/twins` station 5 (`erebus`).

- **U9. Cantilevered `WATER.flow` river ribbon projects horizontally out over empty air past `730 m` cataract brink**, `bowl/abyss-cataract`.
  - *Root cause:* Coarse stream polyline step overshoots the vertical promontory lip before switching to `WATER.fall`.
  - *Godot fix (`bc07dbc14`):* `BiomeTestbed._conform_water_flows_to_terrain()` (`godot/biome_testbed.gd`) clips/drops `flow` ribbon vertices flush to the cliff brow whenever `ribbon_y - terrain_y > 6.0 m`.
  - *Upstream HTML ride-along:* Clip `WATER.flow` polylines at cataract lip coordinates where `terrainH` drops `> 5 m` over one step.

- **U10. Waterfall top lip hangs detached in thin air off resampled cirque headwall**, `seouterwall/coppertarn`.
  - *Root cause:* `WATER.fall` top lip coordinates sit `3–6 m` forward of the drawn headwall mesh face without an upper feeder channel.
  - *Godot fix (`bc07dbc14`):* Ray-anchored `fall` top vertices back onto the upper rock headwall face + added feeder sill (`godot/biome_testbed.gd`, `bc_region_look.gd`).
  - *Upstream HTML ride-along:* Snap `WATER.fall` head vertices `-2..4 m` into the `KDRAWN` cliff brow.

- **U11. Placeholder pink cylinder waterfall tubes + 4-layer blue water sheet obscure crimson ferric-brine Blood Falls**, `godthrone/blood`.
  - *Root cause:* Upstream `blood` station exports solid pink cylindrical waterfall placeholders alongside default blue water meshes across `World/Water`, `PageFrame/Water`, `PageFrame/Ground/Water` (`KData.water_sheet`), and `FarWater`.
  - *Godot fix (`bc07dbc14`):* Hid all 4 default water layers + pink cylinders on `godthrone/blood` and built real animated C2-quintic ferric-brine cascade + stained subglacial snout + turbid crimson plunge pool (`godot/mountain_volcano_glacier/mvg_region_look.gd`, `godot/shaders/mvg_glaciovolcanic.gdshader`).
  - *Upstream HTML ride-along:* Replace cylinder tubes in `biomes/godthrone` `--station blood` with `WATER.fall` ferric-tinted sheets.

- **U12. Baked `CoreTerrain` vertex-color bullseye rings under irregular gorge pools**, `godshearth/xanaduspill`.
  - *Root cause:* Thermal pool ramp colors baked directly into `CoreTerrain` vertex colors form concentric yellow/cyan bullseyes around gorge basins whenever water edges fade transparent.
  - *Godot fix (`bc07dbc14`):* Kept bank-fitted `KWater` gorge polygons opaque (`alpha >= 0.99`, `+0.12 m` lift) and rimmed shores with grounded 3D `ScallopedSinterApron` ledges (`godot/godshearth/gh_station_look.gd`).

### Station Architecture, Subterranean Enclosures & Asset Packaging

- **U13. Overlapping highway, vent-shaft sanctuary, and compound footprints**, `seouterwall/babalhawa`.
  - *Root cause:* Multiple station structure passes placed onto `[0, 0]` without shared `KSPACE` footprint reservation, causing stone walls and roofs to intersect at acute angles.
  - *Godot fix (`bc07dbc14`):* Deconflicted and rebuilt the Godsgate highway causeway, Bab al-Hawa vent-shaft sanctuary collar, and plinthed wayhouse compound on disjoint reserved pads (`godot/catch_twins_bowl/bc_region_look.gd`).
  - *Upstream HTML ride-along:* Reserve the vent-shaft sanctuary and road corridor in `KSPACE` before placing auxiliary structures.

- **U14. Subterranean chamber stations export without an enclosed overhead rock vault in `PageFrame`**, `hearths/crystals`, `hearths/hold`.
  - *Root cause:* Underground stations (`y < -20 m`) export floor and crystal/pillar geometry without an enclosing dark ceiling shell, allowing exterior sky and horizon fog to show behind ceiling selenite prisms.
  - *Godot fix (`bc07dbc14`):* `HgThermosynthAndGills` (`godot/hearths_gills/hg_thermosynth_and_gills.gd`) and `BiomeTestbed` detect subterranean stations (`is_ug`), suppress surface grass/trees/sky-landforms, and enclose the chamber in a `CULL_DISABLED` dark rock cavern vault dome.

- **U15. Planned stations lacking built upstream `.html` bundles synthesized directly in `export_biome_testbed.py`**, `rheolith/*` (`blister-bench`, `solfatara-glen`, `vitriol-bath`, `slag-delta`) and secondary `throne`/`gills`/`hearths` stations.
  - *Status:* All 235 stations across 42 biomes are exported and verified in `godot/data/biomes/` (`manifest.json` A–Z); if standalone `.html` archival builds are ever re-run before `.html` retirement, run their corresponding `tools/build.py` station targets.

- **U16. Unpulled Git LFS pointer `.webp` / `.glb` files trigger `54 MB` C++ `_webp_mem_loader_func` log stalls if unguarded**, fresh worktrees.
  - *Godot fix (`bc07dbc14`):* Guarded `KratorCook.decode()` (`godot/krator/cook.gd`) against `< 256`-byte `"vers"` ASCII Git LFS pointers before calling `Image.load_webp_from_buffer()`, returning `Image.new()` cleanly in `< 0.1 ms`.

---

## Part 2 — Open Godot & Open-World Sphere (`xs01`) Follow-Ups (`O1–O7`)

- **O1. Stream new regional, geothermal, Rheolith & active-lava modules onto `xanadu_open.gd` and sibling `xs01` sphere hosts**:
  - Wire thin `xa_<biome>.gd` + `xa_<biome>_sites.gd` adapters calling the new station builders in place (`godot/highlands_lowlands/`, `godot/crater_drylands/`, `godot/savannah_rim/`, `godot/hearths_gills/`, `godot/rheolith/`, `godot/volcanic_lava/`) per `godot/BIOME_OPENWORLD_HANDOFF.md` Sections **F–J** and `open-world-deployment` Blueprints **§9–§13**, each paired with a negative-controlled `godot/tests/xanadu_<biome>_test.gd`.
- **O2. Port `KHazard` named `stateFns` (`docs/archive/BUGS-2026-12-02.md` `C5`/`C6`) with golden parity tests**:
  - Extend `godot/krator/khazard.gd` + `godot/tests/hazard/make_golden.js` so exported JS `stateFn` records (`KTRAPS.state`, `KFIRE.run`, `KORONA.pitState`) share exact cycle parity alongside the native Godot `GILLS.breath(t)`, `lava`, and `rheolith` hazard volumes.
- **O3. Upstream JS ride-along backports (`U1–U14`)**:
  - Fold `U1–U14` back into the upstream JS biome/station sources if another Stage-8 HTML rebuild is run (`TODO.md` "Ride along").
- **O4. Optional split of `godot-worldbuilding/references/pitfalls.md` (`59.3 KB -> two < 32 KB` files)**:
  - All new biome/flora/shader/lava/geothermal lessons now live in `references/biomes-flora-and-atmosphere.md` (`18.3 KB`, well under the `46,080`-byte single-read limit); splitting `pitfalls.md` into `pitfalls-architecture-and-kits.md` and `pitfalls-sims-and-perf.md` will bring 100% of `godot-worldbuilding` reference files under `32 KB`.
- **O5. Hard-link or package `godot/data/kits/*.glb` & `godot/data/vehicles/*.glb` check (`docs/archive/BUGS-2026-12-02.md` `G9`)**:
  - Have headless settlement tests (`esper_test.gd`, `desert_graphics_test.gd`) emit an explicit `SKIP (git-ignored kit/vehicle packs absent in fresh worktree)` message instead of false regression failures when run in an unlinked worktree.
- **O6. High-altitude (`> 25 km`) cheaper far-cloud tier (`docs/archive/BUGS-2026-12-02.md` `G22`)**:
  - Add an analytical high-altitude cloud-deck fallback beyond the volumetric raymarch horizon for orbital/30 km overview cameras.
- **O7. Pre-baked `.scn` / threaded chunked loading for heavy full-sim capitals (`docs/archive/BUGS-2026-12-02.md` `G17`/`G18`)**:
  - Pre-bake static settlement masonry shells and pre-warm caravaneer figures during the `sim` loader step before streaming Skywatch-scale towns into continuous open-world regions.
