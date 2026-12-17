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
  - **Catch and Twins on the drawn Xanadu sphere (`claude/catchbowl-openworld`, 2026-12-15, still to be run)**: `xanadu/xa_twins.gd` lays the Catch-Bowl Twins relief (`catch_bowl_relief.gd`) on `xa_region_ground` through the baked inverse map `twins.inv.f32` (`offset / sqrt(K)`, the first carve). `xanadu/xa_twins_sites.gd` builds all 21 stations with `TwStationLook` / `CtStationLook.apply_station` on a region sampler, laying the page ground with `add_shape` under the four stations that use `exact_y`. Test: `tests/xanadu_twins_test.gd`. Pitfalls: `godot-worldbuilding` pitfalls section 38.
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

---

## 9. Highlands & Lowlands 5-Biome Suite (`swhighlands`, `swlowlands`, `nwlowlands`, `nhighlands`, `shighlands`)

- **Source Modules**: `godot/highlands_lowlands/hl_flora_and_landforms.gd`, `hl_fauna_and_sites.gd`, `hl_region_pass.gd`.
- **Distinct SDF Masks & Stratigraphy/Relief Differentiation**:
  - Keep all five provinces on separate `L8` SDF masks (`sw_highlands.png`, `sw_lowlands.png`, `nw_lowlands.png`, `n_highlands.png`, `s_highlands.png`) with `BAND = 340 m, JITTER = 150 m`:
    1. **`swhighlands`**: Sub-humid dissected red-sandstone & basalt tablelands, 5-stage `candelabra_euphorbia`, `flat_crown_acacia`, and `highland_dragon_tree`, terraced dry-stone pastoral compounds, and upland ungulate/raptor rings.
    2. **`swlowlands`**: Warm monsoon alluvial floodplains, oxbow backwaters, 5-stage `buttress_fig`, `rain_samanea`, and `floodplain_bamboo_clump`, raised-pile timber/thatch granaries, and wetland wading/megafauna guilds.
    3. **`nwlowlands`**: Coastal-maritime mist plains & wind-sheared heath-woodland mosaics, 5-stage `wind_cypress`, `peat_birch`, and `coastal_wax_myrtle`, flagstone causeways, and lowland cervids/waterfowl.
    4. **`nhighlands`**: High cold continental granite/slate massifs & alpine meadows (`>= Skywatch` bar), 5-stage `montane_cedar`, `subalpine_larch`, and `alpine_cushion_heath`, snow-line scree fans, and yak/takin/ibex herds.
    5. **`shighlands`**: Cool windswept tussock-moor & glaciated tors, 5-stage `southern_beech`, `moor_tree_fern`, and `tussock_speargrass`, dry-stone windbreaks, and flightless ratite / wool-grazer guilds.

---

## 10. Crater Drylands & Savannah Rim (`crater-drylands`, `savannah-rim`)

- **Source Modules**: `godot/crater_drylands/cd_flora_and_landforms.gd`, `cd_region_pass.gd`, `godot/savannah_rim/sr_flora_and_landforms.gd`, `sr_region_pass.gd`.
- **Crater Drylands (`crater_drylands.png`)**:
  - Impact-breccia ejecta blankets, concentric inner/outer crater ramparts, desiccation-cracked `salt` pan sumps, and rotational fire-burn mosaics (`burn` charcoal-ash sward gradient -> pioneer `pyrophyte_grass_tree` & `copper_mallee` -> climax `bottle_kurrajong`).
- **Savannah Rim (`savannah_rim.png`)**:
  - Rim-scarp Miombo/Acacia-grade woodland grading from `serim` (`incense_boswellia` frankincense outcrops + resin-tapping camps) and `erim` (tall pale-barked `combtree_beehives` with horizontal tualang limbs and welded golden *Apis dorsata* wax comb curtains + red-laterite cathedral termite spires) down `rim-slope` ecotone into neighboring lowlands (`0` leaked `eastabyss/pod` or bare `barkU` sticks).

---

## 11. Unified Geothermal Life: Thermosynthetic Hearths, Hot-Country Stills, Sidereal-Breath Gills & Siphon Lineage

- **Source Modules**: `godot/hearths_gills/hg_thermosynth_and_gills.gd`, `godot/shaders/hearth_fan_fold.gdshader`, `godot/tectonic_basin/tb_flora.gd`.
- **Two-Country Thermosynthetic Hearths (`rift_rim_n` `3.4–3.7 km` Rim Dress vs `oidong` `4.3 km` Cold-Rosette Dress)**:
  - Driven continuously by `KTHERM` ground temperature `T_soil`, solar elevation, and Giant equinox eclipse state (`hearth_fan_fold.gdshader` right-hand-rule hinge `d_tilt = rest_tilt - target_tilt`):
    - `T_soil >= 60 °C`: Bare fumarole mouths + `ember` radiator mats (`0` glow); `40–80 °C` pool rims carry convective `kettle` (`boil_cup`) chalices.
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

## 12. Rheolith Mineral-Siloxane Biosphere (`rheolith` & 21 Volcanic Host Stations)

- **Source Modules**: `godot/rheolith/rh_volcanic_pass.gd` (pure GDScript twin of `RHEO_PHYS`), `godot/data/stations/rheolith/*_rig.glb`.
- **Continuous Geochemical & Thermal Envelope**:
  - Active across `throne`, `godthrone`, `firebliss`, `copperglacier`, `highrift`, `siphon-pits`, and dedicated `rheolith` stations (`blister-bench`, `solfatara-glen`, `vitriol-bath`, `slag-delta`) wherever volcanic `HF`/`H2SO4`/`SO2` fumarolic flux meets basaltic/obsidian/skarn silica (`110–340 °C` pore space, **`0` bioluminescence**, matte `0.85–0.92` vesicular basalt/sinter roughness with `clearcoat_enabled = false` on `bell_blister` domes).
  - Streams all **4 live subsurface mineral-siloxane guilds**, **8 surface mineral byproducts** (including exfoliating white silica `collars` and radial cristobalite `star-eggs` graded cleanly across Near/Mid/Far distances), **4 harvestable alchemical reagents** + Ranj's **Hot Vitriol Bath** retort rig (guarded by `ResourceLoader.exists` + flush plinth seating), Ranj's physiological heat/acid viability envelope, and `heat`/`acid` `KHazardWorld` zones.

---

## 13. Active Volcanic Lava & `KLava` Bingham Flows (`throne`, `godthrone`, `firebliss`, `highrift`, `slabfields`)

- **Source Modules**: `godot/shaders/krator_lava.gdshader`, `godot/volcanic_lava/vl_lava_pass.gd`.
- **Open-World Deployment Contract (`xa_volcanic_lava_sites.gd`)**:
  - Carve caldera lava-lake craters (`throne/caldera-rim`), pyroduct skylight trenches, and Bingham flow channels via `Sites.place(region)` *before* `carve_rivers()`, suppressing rock-stack landforms and flora inside active lava polygons.
  - Bind `krator_lava.gdshader` across three physical modes:
    - **`mode 0` (Convective Caldera Lava Lakes)**: `lowbias32` dual-Voronoi drifting basalt crust plates, viscoelastic triple-junction shear tearing, and Planckian blackbody incandescence (`580–1180 °C`, zero `166 m` hash grid seams).
    - **`mode 1` (`KLava` Bingham Pahoehoe Channels & Breakout Toes)**: Cellular-automaton yield-stress flow sheets, parabolic velocity levees, and ropy pahoehoe cord folds.
    - **`mode 2` (Pali Lavafalls & Littoral Ocean Entry)**: `280 m` incandescent cataracts, basal plunge crust piling, shaded littoral `laze` steam plumes (`billboard_keep_scale = true`), localized warm rock underglow (`volumetric_fog_emission_energy == 0.0`), and `lava`/`heat` `KHazardWorld` polygons.

---

## 14. Korona Tepuis & Clivobredos Cliff Lungs (`korona`, `clivobredos`)

- **Korona (`godot/korona/kr_region_look.gd`, `kr_carnivore_fauna.gd`, `kr_flora.gd`)**:
  - 9-station vertical pressure & bog transect (`summit` `+1,960 m` black-quartzite labyrinth -> `sima` collapse shaft -> `hollow` `-668 m` sucking bladder-pools -> `planthell` `-1,490 m` apex carnivore death-garden & milking pen -> `hoar` `+3,760 m` cryo-carnivore tarns & `silkhead` spider-silk spans).
  - Streams a **4-tier stationary-fauna carnivorous plant spectrum** (Tier 1 nuisance sticky dew-curtains -> Tier 4 animated lunging/snapping `OrganicLoft` jaw/pitcher/bladder predators wired into `KHazardWorld` `trap`/`acid`/`sink` zones), matte `roughness >= 0.80` botanical/ground PBR, chamfer-bevelled quartzite clasts, and radial-alpha spore puffs (`0` blocky particle quads).
- **Clivobredos (`godot/clivobredos/cb_region_look.gd`, `cb_lung_flora.gd`, `cb_landforms_and_culture.gd`)**:
  - `3 km` pressure-banded colonial cliff lungs spanning `+3,001 m` paramo exhale `mouths` down through `+2,023 m` cloud-belt `stair` (walkable `Bredoladra` lung-stair & fallen `8 m` `Huscos` bridge) and `+2,380 m` `husks` sturzstrom chute (with taboo left-handed `Levtobredos` mirror lung) to `+529 m` dense-air hyperjungle `bells` intake bells and `+740 m` `tin-flume` cassiterite sluice.
  - Driven continuously by `"LUNG.breath"` diurnal/seasonal reversible thermal chimney physics (including midwinter night `-0.20` cold-breath reversal), 25 breath-coupled 5-stage alien flora (`0` bioluminescence), endemic hexapods, and hydrated `talovolci.glb` crest-well architecture (`mariobredos`).

---

## 15. NE Rim / Canyons, Painted Highlands, Arachnoids + `ArOverlayPass`, Tiers, Great Chasm, Ricochet Peaks & Greenstep

- **NE Outer Wall & NE Canyons (`godot/neouterwall/nw_region_look.gd`, `godot/necanyons/nc_region_look.gd`)**:
  - `neouterwall`: Banded marble-epidote & red grossular garnet skarn, silica sinter terraces, pseudotachylite fault-mirrors, subterranean Marble Hall giant-selenite `cave` vault, 20 5-stage flora, and hydrated `coyote.glb` + `korona.glb` sites.
  - `necanyons`: Navajo cross-bedded red sandstone & orthoquartzite tepui unconformity, `30–38 m` sculpted sandstone arches, `285 m` headwall-seated waterfall, `1.9 atm` `KTRAPS` carnivores (nocturnal cold blue-green `monkeycup` lures + localized `OmniLight3D` pools, ontogenetic `turncoat`, clonal `ringgrass`), and 5-culture architecture (`fort-kreia`).
- **Painted Highlands (`godot/paintedhighlands/ph_region_look.gd`)**:
  - Folded 10-bed Danxia marls, 5-stage `PAINTED_BLOOM` seasonal clock (`snow` -> `melt` -> `bloom` -> `seed` -> `straw`), cyclic canyon flash-flood stream, Yanta-Rringka hand-stencils, teal pigment quarry, and hydrated `painted-men.glb` compounds.
- **Arachnoid Canyons + Cross-Biome `ArOverlayPass` (`godot/arachnoids/ar_region_look.gd`, `ar_overlay_pass.gd`)**:
  - Radial arch-rift basalt colonnades, specular vitrophyre dike hogbacks, `0.75 g` catenary `Tsēk-Mā` bridge-webs, 9 turquoise weir step-pools, 3-zone vertical-inversion 5-stage flora, and automatic `ArOverlayPass` attachment onto `tiers/lip` (`HOST_STATIONS` + `--arachnoid-overlay`).
- **The Tiers, Great Chasm, Ricochet Peaks & Greenstep (`tr_`, `gc_`, `rp_`, `gs_region_look.gd`)**:
  - `tiers`: 5-step `KSTRATA` staircase + grazed `0.5 m` terracettes, cream `stepmoss` travertine rimstone, `911 m` Great Lip cataract, `TIERS_FLOOD` surge stage, 25 horizontally-tiered terrestrial flora (`0` glow, `0` hexapods, sacred taboo `goldbird`), and `coyote.glb` kingdom builds.
  - `greatchasm`: `12.8 km`-deep bone-dry graben (**strictly `0` natural surface water**; only the qanat-fed stone cistern on `sill`), dual-culture Yuni/Coyote *Deppo* divided by `cy_boundary_stone#0`, `-1,180 m` komatiite floor + 3 dry `CO2` hollows + `5.7 m` `halite_sifter`s (`deep`), and `+6,850 m` split amethyst geodes (`eastrim`).
  - `ricochetpeaks`: 12-crater secondary-impact archipelago, inverted bowl treeline, radial shatter-cone suevite tors, glazed `tagamite` impact-melt glass + Fe-Ni-Au veins, Erebus rime-ice fumarole chimneys, `62°` Boreal-Yuni snow-shingle over-roofs, and *Skippers* spruce-abatis tollgate.
  - `greenstep`: 5 ponded Ti-basalt terraces, `430 m` Great Veil & `600 m` Gate Curtain waterfalls, roofed `rilleforge` lava-tube vault with `90 m` collapse skylight (`0` cave glow), 3 columnar-basalt bridges (`cloudstep`), 24 right-handed chiral 5-stage flora, and 4-arm free-giant `vrivolci.glb` sanctuary architecture.

---

## 16. N Semiarid Walking Steppe, Dam Basins + `DbOverlayPass` & Channeled Scablands + `ScOverlayPass`

- **N Semiarid (`godot/nsemiarid/ns_region_look.gd`)**:
  - 29 5-stage steppe flora, spinning 8-vane `trumpet` wind-rotors, negative-paired nocturnal-only amber `lantern` drift bulbs (`steppe` night only; strictly `0` on `high` & `strandlines`), `0` snowbed flora violations on `high`, aragonite/selenite `strandlines`, and mixed hexapod + steppe-mammal herds.
- **Dam Basins + `DbOverlayPass` (`godot/dambasins/db_region_look.gd`, `db_wrecks_and_flora.gd`, `db_overlay_pass.gd`)**:
  - Catastrophically drained reservoir beds (`strictly 0` visible water on `port` & `graveyard`!), `+640 m` white calcite bathtub ring, high-and-dry concrete quays on `11 m` exposed pilings + lattice gantry cranes, twin `26 m` sheared rebar-bristling dam monoliths, **13-ship breach jam** spanning **5 structural decay states** with analytic hull-conforming poop cabins (`0` clipping) & C2-quintic world-space **splotchy red-to-brown** rust (`rusted_hulk_pbr.gdshader`), `hulkvine` rust gardens (`east`), and automatic `DbOverlayPass` strandline hulks/`rust_crab`s on `nsemiarid/strandlines`.
- **Channeled Scablands & Floodlands + `ScOverlayPass` (`godot/scablands/sc_region_look.gd`, `sc_overlay_pass.gd`)**:
  - `107 m` Dry Falls fossil cataract + walkable `9×8×7 m` amethyst-druse geode cavern (`coulee`, `0` night glow), 5 stranded `+834 m` craft & GCR gravel bars (`highline`), strictly even-aged pioneer cohort below `+834 m` (`0` stage-4 snags below `+834 m`) + nocturnal violet `glowwillow` calyxes (`highline-nw`), and automatic `ScOverlayPass` rebar-concrete erratics & `colonnade_pika` on `nsemiarid/steppe`.

---

## 17. NW Outer Wall (*Khaay Qantïr*) & The Cut Eigenweapon Bowl (`nwouterwall`, `cut`)

- **NW Outer Wall (`godot/nwouterwall/no_region_look.gd`, `no_flora_and_permafrost.gd`)**:
  - 4-season `set_season("autumn"|"winter"|"spring"|"summer")` hook (default `"autumn"`), 18 fur-themed & Thule-package 5-stage flora (`0` glow), aspect-split Leng forest-steppe & `aufeis`, `38 m` split-ice-core `pingo` & thermokarst `alases` (`taiga`), permanent wood-fiber blue-white pycrete capital *Qoold Lheek* (`yeti.glb` hydrated via `KitPbrHydrator`), and `100%` terrestrial arctic megafauna (`0` hexapods).
- **The Cut (`godot/cut/ct_region_look.gd`, `ct_eigen_flora_and_bowl.gd`)**:
  - Mirror-smooth eigenweapon cut geometry (`0` terrain noise on the cut surface), `CUT.field(x, z)` orthogonal radial/tangential combing (`25° * s`), strict `{0.7, 1.0, 1.4}` eigenvalue size quantisation across `floor` flora & fauna, mathematical spherical void bites out of `hyperbamboo` culms & boulders, **crepuscular-only** ice-blue `hecho` ghost echo culms (`floor` only, `sunAlt_deg in [-8°, +6°]` — `0.0` at midday AND `0.0` in full night!), `11°` `contact-marble` skarn & 3-size `measuremelon` terraces (`14%` `stuck`) + `dilihan.glb` villa (`wall`), and `28°` polished cut `face` with nested non-touching `circlelichen` rings (`0` glow/`0` echoes) + Godot-native 1K-PBR Republican Astro-Watch Observatory.

---

## 18. Cross-Region Contracts: Base-Mesher Hooks & Sited Water Hand-Over (water rollout, sweep 2026-12-16)

- **Pure per-vertex hooks live in the base mesher; site knowledge lives in the region subclass** (`eh_region_ground._wall_normal`, `_collision_extras_step`). Each runs on the chunk workers keyed only by position, so it is seam-safe across chunks. (sweep 2026-12-16, water-rollout)
- **A site's own river must meet the region's**: the region's streams stop inside a site's cut (`_stream_cut`), and Theodiga's page drew its own river, which ended 95 m short of the Ālph and 60 m to one side, in another colour, with a 90 m hard-edged plunge disc. `xa_dam.join_river` hands the page river's course to the Ālph as a lead eased over 260 m, removes the page's river and pool, and fades the plunge at half the head's width (c32562b11). **It could also hide** at every site whose own bake stops the region's rivers (`_site_at` / `_stream_cut`, station towns with their own streams): check each run end in a site's cut against the site's own water (a test that each is within about 30 m of it, or of the cut's edge, is owed). (sweep 2026-12-16, water-rollout)
