# Regional Open-World Biome Deployment Blueprints (`xs01` Architecture)

Concrete sphere-deployment blueprints for Krator's Godot biome modules (`godot/<biome>/` -> `godot/xanadu/xa_<biome>.gd` + `xa_<biome>_sites.gd` + `es_ground.gdshader`).

---

## 1. Xanadu & Opal Valley (`xanadu`, `opalvalley`)

- **Source Modules**: `godot/xanadu/xa_station_look.gd`, `godot/opalvalley/ov_flora.gd`, `godot/opalvalley/ov_station_look.gd`, `godot/oidong_highrift/oh_serene_fauna.gd`.
- **Xanadu (`xanadu` — Orientalist Dream-Vale & Extreme Gill/Range Ends)**:
  - Continuous elevation & canyon-confinement gradient from lush climax valley forest (`floor` — low `young_ratio ~ 0.02`, multi-tiered curved botanical leaf-spray crowns) through `steppe` out to subnival `ranges` and mist-drenched `gills` pipe canyons (all 5 stages `seedling`..`veteran` represented across extreme-climate endmembers).
- **Opal Valley (`opalvalley` — Glaciated Photonic & Boulder-Opal Trough)**:
  - **Glacier-Embedded Ice Cave (`glacier` / `snout`)**: `xa_opal_sites.gd :: place(region)` seats the scalloped 1K blue-ice ablation portal directly inside the `KGLACIER` valley glacier snout (never isolated on bare mud), grounds calved outwash ice boulders below `min_perimeter_y`, and routes meltwater into `carve_rivers()`.
  - **Opalescent Valley Strata (`es_ground.gdshader`)**: Liesegang-banded ochre/umber ironstone host beds seamed with thin specular cyan-violet-fire boulder-opal fracture lenses along canyon walls (`middlebed` -> `riftmouth`), paired with 5-stage photonic flora.

---

## 2. God's Hearth (`godshearth` — Climax "Alien Yellowstone" Super-Caldera)

- **Source Modules**: `godot/godshearth/gh_climax_flora.gd`, `godot/godshearth/gh_fauna.gd`, `godot/godshearth/gh_station_look.gd`, `godot/shaders/gh_thermal_pool.gdshader`.
- **SDF Mask & Ecotone**: `gods_hearth.png` (`BAND = 340 m, JITTER = 150 m`), interfingering cleanly down the `xanaduspill` breach gorge into Xanadu.
- **Continuous `KTHERM` Geothermal Zoning (`XaHearth.heat_at(sx, sz)`)**:
  1. **`T_soil >= 62 °C`**: Bare geyserite/sulfur/iron aprons (melts snow in `es_ground.gdshader`, suppresses trees & grass), `gh_thermal_pool.gdshader` concentric sapphire-emerald-orange bacterial mats, `gh_boil_cup`, `gh_brimstone_lily`, nocturnal `gh_ember_mat`.
  2. **`26 °C <= T_soil < 62 °C`**: 5-stage `cathedral_organ_hearth` (`14–22 m`), `climax_caldera_hearth`, and `candelabra_vent_hearth` with live thermal/solar fan folding (`open = clamp(0.65 * heat_norm - 0.45 * insolation_noon, 0.0, 1.0)`).
  3. **`10 °C <= T_soil < 26 °C`**: Silica-wicked `bobbysock_ghost_hearth` fringe & `gh_sinter_sedge`, grading into `< 10 °C` `obsidian_pine`.
- **Pre-River Landforms & Strata**: Carve Grand Prismatic Spring (`prismbasin`), 18-step Mammoth rimstone terraces (`terraces`), `obsidian-pancake` coulees (`ventgrove`/`amberheadwall`), and spillway mud-cauldrons (`xanaduspill`) before `carve_rivers()`. Port `strata_palette == 4` (**Pele's-Amber** orange glass-bead lenses in black `tibasalt`). Stream all 7 `GhFauna` species with `KHazardWorld` boiling-pool avoidance.

---

## 3. Rift & Rift Rim N / S / W (`rift`, `rift_rim_n`, `rift_rim_s`, `w_rift_highland`)

- **Rift (`godot/rift/rf_alien_flora.gd`, `rf_fauna.gd`, `rf_algal_brine.gdshader`)**:
  - **Automatic Barometric & Horst-Scarp Split** via $P(y) = 1.60 \cdot e^{-y / 8000}$:
    - *Abyssal Floor* (`y < -250 m, P >= 1.65–1.90 atm`): Wet hyperjungle (`algal_spire_palm`, `buttress_lacecap_giant`, `cauliflorous_strangler`, `rf_lantern_pod_fern`, `rf_biolum_gill_cluster`), `rf_algal_brine.gdshader` terminal seas + 3D stromatolite bioherms + vent chimneys, dry lee `savannah_kopje_parasol` pockets (`rain_shadow >= 0.55`), and 7 heavy-air floor fauna.
    - *Cloud-Forest Horst Sky-Islands* (`y >= +320 m, P <= 1.54 atm`): Strictly `"cloud"` guild (`silver_cloud_crown`, `spiral_epiphyte_cedar`, `horst_table_pine`, `rf_mist_bromeliad_cluster`), horst-lip waterfalls, and 3 light-air horst fauna (`0` floor/cloud guild leakage).
- **Rift Rim (`godot/riftrim/rr_rim_flora.gd`, `rr_fauna.gd`, `rr_rim_water.gdshader`)**:
  - **Three Separate SDF Masks** (`BAND = 320 m, JITTER = 140 m`) sharing elevation dwarfing (`2.5–4.5 km` climax -> `4.5–6.5 km` krummholz -> `>= 6.5 km` treeless Outer Wall barrens):
    1. **North Glass Rim (`rift_rim_n`)**: Translucent `frost_frill`, `bell_fir`, `rr_glass_cane` + algal stromatolites in `Mode 0` paternoster lakes, `KTHERM` winter `Old Hearth` `115 m` snow-melt oases (`Mode 1` pools), and `prism-skimmer`, `bell-horn-stag`, `wall-fowler-cragwing`.
    2. **South Black Rim (`rift_rim_s`)**: Live sun-azimuth heliotropic `rr_sun_rosette`, katabatic wind-aligned `rr_sailwort`, nocturnal blue `lantern_lobelia`, `58°` specular pseudotachylite fault-mirror glaze + `snowblood` algae, **Ancient South Tunnel Portal** + 7 blue Tungang lamps (`pass`), and `black-sun-basker`, `frost-wool-strider`, `lobelia-night-hunter`.
    3. **West Veiled Rim (`w_rift_highland`)**: Standing `1,150–2,450 m` orographic cloud belt, `mist_frill` with **branch-tip anchored** `veil_thread` streamers, `lobe_larch`, `Mode 3` copper-peat pools, **Chimes Gorge** cascades, Dalab's `dalab_cork_cedar` & `spiral_aloe` patchwork (`< 3.5 km` of Ledge/Chimes), and `veil-drake-glider`, `dalab-pack-saurian`, `mist-cup-drinker`.

---

## 4. Galvanic & Mountain / Volcano / Glacier Suite (`galvanic`, `godthrone`, `copperglacier`, `firebliss`)

- **Galvanic (`godot/galvanic/gv_electro_flora.gd`, `gv_fauna.gd`, `gv_galvanic_water.gdshader`)**:
  - Deploys as an electrochemical ore-strand band inside host regions (`Sauropolis` Terminal Sea strand, `East Abyss`, `Throne`) wherever `KRES` `zinc >= 120` meets a fluctuating shoreline (`±1.2 m/yr` flood + sidereal `GALV_PHYS.tide(t)`).
  - Zoned by `pH 1.6..4.5` (`pH < 2.8` `crust`/`runner`/`sulfurchimney`; `pH 2.8–4.0` `ochreweir`/`mast`/magnetic `compassvane`/`reef`; `60 °C` brine `cathodetower`/`brineshunt`; `pH > 4.5` abrupt Rift savanna tree resumption) + six-limbed electroreceptive **Ochre Waders**. **Strict `0` emissive / `0` glow invariant** (thin-film bornite/chalcopyrite tarnish only).
- **Godthrone + Copper Glacier + Firebliss (`godot/mountain_volcano_glacier/mvg_region_look.gd`)**:
  - Float32 `far_nc_tex` normals + multi-ring cirque/barranco cavity AO and 3-tier Near (`0–260 m`), Mid (`260–1,100 m`), and Far (`1.1–2.4+ km`) rock & serac MultiMeshes:
    - `godthrone`: `tibasalt` + lunar orange/black glass-bead fountain halos (`> 8.5 km`), `megabreccia` rim flaps, and **Bloodfalls** crimson iron-brine ice staining (`blood`).
    - `copperglacier`: `secondary-ejecta` + green malachite / blue azurite `contact-marble` skarn, `ice.glacier.verdigris` snout caves & calving tarns, and `KRES`-gated metallophyte `frostcoral`/`copperflower`.
    - `firebliss`: Bimodal `tibasalt` / flow-banded `obsidian-pancake` Glass domes, Taupō-style `KTHERM` geothermal snow-melt vales, and seasonal Kimr/Fellgang obsidian-knapping camps.

---

## 5. Labyrinth & Catch / Twins / Bowl Caravan Corridors (`labyrinth`, `catch`, `twins`, `bowl`, `ebadlands`, `eastabyss`)

- **Labyrinth (`godot/labyrinth/`)**:
  - Joint-controlled cross-bedded sandstone/karst slot mesas, `KCAVERN` rock-shelter overhangs, Hall of Heroes monument, **Kimr Pueblo** (`0.00` metalness bone/mammoth-ivory/*Doedicurus*-carapace/obsidian material law), 5-stage canyon flora, and Pleistocene megafauna.
- **Catch, Twins / Two Horns, Bowl / SE Desert, E Badlands & East Abyss (`godot/catch_twins_bowl/` & `godot/arid_east/`)**:
  - **Source Modules**: `godot/catch_twins_bowl/bc_region_look.gd`, `godot/arid_east/ae_landforms_and_fx.gd`, `ae_flora.gd`, `ae_fauna_and_sites.gd`, `ae_region_look.gd`, `godot/shaders/sand_devil_funnel.gdshader`, `godot/krator/shimmer_fx.gd`.
  - **Sited Oasis, Cataract, Colonnade & Guide-Path Microstations**: Every Catch artesian spring oasis, qanat stop (`slot-escarpment` Yuni *Sabil* & qanat mother-wells), rock-cut cliff arcade (`canyons` 8-bay Yuni pointed-arch colonnade + hanging gardens), `730 m` promontory drop (`abyss-cataract`), valley glacier ice-cave snout (`ebadlands/tundra`), and Two Horns guide-path waystation deploys via `Sites.place(region)` (`add_basin` water-table bowls + caravan spline waypoints + 8-point plinthed vernacular masonry/tent compounds) with hitched `KratorCaravanSpawner` camel/yak/lizard trains (`0` Stalker creature/mech node leakage).
  - **Anti-Monotony Desert / Badlands Relief, Strata (`21..23`, Section `4C`) & Atmospheric FX**: Combine multi-scale Erg/Reg floor breakup, `0.56 m` asymmetric sawtooth wind-ripples & polygonal salt-thrust cracks (`biome_testbed_ground.gdshader` Section `4C`), strata modes `21` (7-color Chinle/Danxia marls + fall-line rills), `22` (Navajo cross-beds + vertical manganese desert-varnish seep ribbons), and `23` (white aragonite / rose-halite `evaporite-strand` benches + tilted redbed scarp), 1K-PBR 3-tier Near/Mid/Far Kalut yardangs, crescentic barchan & 4-arm star dunes, waisted toadstool hoodoos, clay-ant spire mounds (`savanna-belt`), Danakil sulfur chimneys (`waste`/`delta-sabkha`), insolation-coupled `KratorShimmerFx` (`render_priority = -12` + 2D `KTherm` raster), and double-walled S-curved helical 3D **sand/salt devils** (`sand_devil_funnel.gdshader`, strictly gated to `0.0` at night).
  - **Fauna Split**: Mostly terrestrial (~85–90%) desert/badland guild across `bowl-sedesert` and `ebadlands`, shifting to an explicit **50/50 terrestrial + dense-air (`2.0 atm`) alien/Palaeozoic guild** across `eastabyss` (`chasm`, `delta-sabkha`, `lakes`, `savanna-belt`, `bench`).

---

## 6. Oidong, High Rift, SE Outer Wall & Stalker Range / Gate (`oidong`, `highrift`, `seouterwall`, `stalker-gate`)

- **Source Modules**: `godot/oidong_highrift/oh_region_look.gd`, `godot/oidong_highrift/oh_serene_fauna.gd`, `godot/catch_twins_bowl/bc_region_look.gd`.
- **Cohesive Highland-to-Rift Continuum**:
  - `oidong`: Fluted Tibetan granite & white-marble cirques, `300 m` Eastern Headwall cataract, treeless `ET` `+5,050 m` pilgrim passes (`5-stage` Glass-Bract Snow Lotus, Chorten catenary prayer flags), and `+4,330 m` `KTHERM` Cold Hearths (`96 °C` sapphire spring + Thermal Spindles + Great Prayer Wheel).
  - `highrift`: Tilted redbed-and-opal caldera walls, 4-tier Opaline Cataract, specular steel-black **Hematitic Fault-Mirror** (`Golden Rift Larch` & `Opal Cane` parkland), bimodal fire-and-ice coulee, and `310 m` hexagonal columnar-basalt **Singing Gjár** crystal chasm (amethyst druzes, quartz combs, wind-harp pipes).
  - `seouterwall` & `stalker-gate`: Bowed `145–150 m` titanium-basalt/palagonite & malachite-azurite copper-skarn glacial cirques (`gatetarn`, `ambertarn`, `coppertarn`, `jadecrest` karst polje resurgence), Bab al-Hawa Godsgate pylons, Snaky Defiles breccia canyon, four-way Gatehouse bastions, and dry-shore high-altitude wayhouses (`north_col`, `vapora` sinter terrace — strictly `terrain_h > water_h + 0.6 m`).
  - **Shared Peaceful Terrestrial Fauna (`oh_serene_fauna.gd`)**: Articulated `crane`, `musk_deer`, `red_panda`, `pheasant`, `takin`, and `yak` shared seamlessly across Oidong, High Rift, and Xanadu ecotone rings.

---

## 7. SE Tectonic Basin (`loom-chasms`, `siphon-pits`, `slabfields`)

- **Source Modules**: `godot/tectonic_basin/tb_terrain.gd`, `tb_flora.gd`, `tb_fauna_and_homesteads.gd`, `tb_region_look.gd`.
- **Three Linked SDF Masks & Flexural Hinge Ecotones**:
  - Bake `loom_chasms.png`, `siphon_pits.png`, and `slabfields.png`, linked across smooth partition-of-unity flexural stress-hinges (`gjar-siphon-hinge` Singing Gjár -> maar pit-chain, `relay-corridor` en-echelon `KRELIEF.relay` transfer ramps, `siphon-breach` `+2,050.5 m` travertine-dammed horseshoe maar, `warp-head` Quilez `scHead` slot pinch + hydrothermal silicified loess needles, and `spindle-fan` piedmont-to-slot fan).
- **Stratigraphy Modes (`es_ground.gdshader`)**:
  - Port modes `18` (`chasm-trap` colonnade/entablature flood-basalt + red bole + `+240 m` polygonal halite crust), `19` (`rift-volcanic` phreatomagmatic black-basalt / crimson-bole / white-sinter maar rings), and `20` (`slab-floodbasalt` 7–9° south-tilted trap sheets sliding on red `bole` detachment horizons with Heim sturzstrom aprons $H/L \approx 0.12\text{--}0.18$).
- **Analytical `KSPAN` Living Cables & Sited Setpieces**:
  - Run `TbTerrain.solve_catenary(...)` (60-step bisection 3D catenary gated by basalt anchor hardness `h >= 0.45`) across `18–55 m` slot rims, parenting cable spans, walk-in royal-violet amethyst geodes, sturzstrom megablock caves, `11.5°` `BradyseismicTiltedWatchRuin`, `RanjosOutlawSeat`, and 8-point ashlar-plinthed Yuni Qanat homesteads under `SceneAnchor`.
- **5-Stage Alien + Introduced Yuni Ecology & Hexapods**:
  - Stream all 9 alien 5-stage species (`woolly_siphon`, `cable_anchor_rosette`, `cable_epiphyte_cluster`, `slot_shade_drape`, `brine_stromatolite`, `fumarole_broodcone`, `wax_cistern_bellows`, `frost_wax_wirebush`, `slab_sturzstrom_xeno`) by `(P_atm, KTHERM, brine_dist, hardness)` and weight the 5 introduced Yuni species (`yuni_crop_grain`, `yuni_crop_flax_woad`, `yuni_crop_saffron_yam`, `yuni_crop_helix_bean`, lacy `yuni_homestead_tree`) within `2.5 km` of Yuni qanat/terrace anchors.
  - Stream all 6 native hexapods (`cable-stryder` active catenary walkers, `halite-sifter` salt-pan grazers, wild & yoked `ghaunt-ox` plough/sledge teams, `flenser-hound` rim ambushers, `pipe-borer` warrens, `slabhorn` talus browsers) + rigged `slot_glider`/`scree_runner`/`chamber_climber` and hitched Yuni Bactrian camel wagons.
- **Physical Thermal Inversion Fog & Cloud-Sea Deck (`TbTerrain.build_siphon_inversion_fog_deck`)**:
  - Pool 6-strata 3D FBM-billowing `SiphonInversionCloudSea` (`DEPTH_TEXTURE` soft rock-gully shorelines + analytical FBM gradient lighting so zero `320 m` shadow-cascade line crosses `4+ km` maar bowls!) paired with bounded `SiphonInversionFogVolume` strictly beneath each maar's inversion lid (`+2,580 m` warm `#d4a359` sulfur-amber lid on `pitfloor`, `+4,055 m` twin-maar cloud-sea on `arete`, `+3,538 m` pioneer maar lid on `gjar-siphon-hinge`, `+2,725 m` fault-sink deck on `scarp`, and `+1,861.5 m` winter-dawn frost smoke on `polynya`), coupled to `u_daylight` with `EMISSION = vec3(0.0)` (`0` night glow).

---

## 8. Ring Sea, Hyperjungle, Karst Bays, Throne & Geyser (`savage-hyperjungle`, `northern-hyperjungle`, `nwbay`, `k-guilin`, `swbay`, `ringisles`, `throne`, `geyser`)

- **Source Modules**: `godot/ring_sea_hyperjungle/rs_materials_and_landforms.gd`, `rs_flora.gd`, `rs_fauna_and_sites.gd`, `rs_region_look.gd`, `godot/krator/micro_fauna.gd`.
- **Mav's Refuge Quality Standard & Multi-Cell Card Atlas Rule**:
  - All 30 regional flora species (`150` prototypes across all 5 growth stages `seedling`..`veteran`) use 1K PBR bark (`ghostwood` vertical exfoliating strips, `prism_gum` rainbow-eucalyptus patches) and cell-mapped `foliage_shader` (`uv_rect` auto-derived from `pack.json` `cell` / `3×3` `plants == 9` sprite sheets so zero multi-cell leaf grids ever render on a single quad), paired with `72` 3D Far-Forest Hypertree Giants (`1.3–2.2 km` horizon silhouette), Beer-Lambert + 3-angle concentric raindrop-ripple water (`water_turquoise`, `water_atoll`, `water_blackwater`, `water_acid` while preserving `KWater` `flow`/`fall`/coastal-surf shaders), `MicroFauna` GPU butterflies/dragonflies/fireflies/sky-rays, and shadow-bounded daytime crepuscular canopy God-Rays (`volumetric_fog_length = 240.0`, `0` night glow).
- **Stratigraphy Modes (`24..27` in `biome_testbed_ground.gdshader` -> `es_ground.gdshader`) & 3-Tier Landforms**:
  - `24` (`nwbay`, `k-guilin`): Pale fluted marine/Guilin tower-karst limestone (`fenglin`/`fengcong` cones, razor-fluted `tsingy-tiankeng` blades, intertidal visors, stepped travertine cascades).
  - `25` (`swbay`, `ringisles`): Cream coquina coral-rag & epidote-garnet-magnetite skarn-marble (`fungoid-shore` bioluminescent cap-tree marsh, `parasol-savanna` magnetic termite spires, `atoll-pass-motu` coral bommies & moored `ringsea.glb` outriggers/dhows/catamarans).
  - `26` (`savage-hyperjungle`, `northern-hyperjungle`): Tharnish red-laterite bluffs (`talon-bluff`), flooded `varzea` buttress-root channels, `great-bai` mineral-lick clearings, and Resonant Howl-Bamboo / Screamer-Tree groves (`1.35–1.95 atm` dense-air lowland pocket).
  - `27` (`throne`) & `4`/`8`/`14` (`geyser`): Hot-spot titanium-basalt, acid-plume ochre ash, yellow/crimson brimstone-bismuth fumarole chimneys (`rift-vents`, `caldera-rim`), real-time GPU geyser eruption jets + Grand-Prismatic & chemical-quilt hot springs + bubbling mud-pots (`steampits`, `corona`, `cove`, `basin`, `stills`, `puna`), and grounded snowfield apron + scalloped blue-ice cave portal + **Mount Erebus fumarolic ice chimneys** on `geyser/ice`.
- **75% Terrestrial (+ Giant Arthropods & Dense-Air Flyers) / 25% Alien-Xeno Fauna Contract**:
  - Across all habitable stations (`0` on `throne/caldera-rim` & `geyser/ice`), stream **6 terrestrial/arthropod/dense-air species (75%)** — articulated 1K-PBR chitin `arthro_goliath_beetle`, `arthro_orchid_mantis`, `arthro_whip_amblypygid`, `arthro_emerald_millipede`, patagial `dense_colugo_glider`, plus rigged Pack 5/6/8/9/11/12 forest/island megafauna (`tapir`, `cassowary`, `komodo_monitor`, `flying_fox`, `forest_elephant`, `crocodilian`, `flamingo`, `guanaco`, `sea_turtle`) — alongside **2 alien species (25%)** (`aero_sky_ray`, `veil-glider`, `fungoid_mycelial_stalker`, `prism-skimmer`, `ochre-wader`), all enforcing glossy 3D eyes (`roughness <= 0.03`).
- **Continuous Spline-Conformed Rivers & Cliff Waterfalls (`es_ground.gd`, `eh_region_ground.gd`, `biome_testbed.gd`)**:
  - Resample coarse `256 m` open-world stream polylines (`_ribbon`) with `<= 8 m` Catmull-Rom steps, `3..10` transverse strips with bank-feathered `CUSTOM0.w`, full-width `height_at` bed clearance, and `420 m` downstream lake/sea mouth extension; in station scenes (`_conform_water_flows_to_terrain`), subdivide `flow` ribbons to `<= 4 m` steps above `Terrain`/`FarTerrain` triangles and per-vertex conform steep cataracts (`slope >= 0.20`) with `1.25 m` proud clearance over convex top cliff brows.
