# KratorTrailsideSetpieces: Open-World Wayside Setpiece, Shrine, Cairn & Hazard Fixture Spawner (`res://krator/trailside_setpieces.gd`).
# Indexes all 287 multi-root regional setpieces (231 regional + 56 outlaw: 14 band kits of 4 in
# `res://data/props/outlaws/bdt_<prefix>_trailside_kit.glb`) across:
#   - `res://data/xanadu/xanadu_oidong_trailside_kit.glb` (10 roots)
#   - `res://data/frontier/frontier_trailside_setpieces.glb` (20 roots)
#   - `res://data/rift/rift_dalab_trailside_kit.glb` (6 roots)
#   - `res://data/labyrinth/fellgang_kimr_trailside_kit.glb` (6 roots)
# Converts runtime `*-convcolonly` / `*Collider*` meshes into `StaticBody3D` convex colliders (`create_convex_shape()`),
# enforces plumb (`Basis.y = Vector3.UP`, `-0.18 m` skirt sink) vs slope-blended (`35%` normal, `<= 14 deg`) terrain alignment,
# resolves `WFIX` (`wfix.gd`) fixture records to authentic 3D roots, and drives `[E]` `InteractPrompt` wayside lore/telemetry!
class_name KratorTrailsideSetpieces
extends Node3D

const KIT_GLBS := [
	"res://data/xanadu/xanadu_oidong_trailside_kit.glb",
	"res://data/frontier/frontier_trailside_setpieces.glb",
	"res://data/rift/rift_dalab_trailside_kit.glb",
	"res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
	"res://data/yuni/yuni_qiblai_geomancer_trailside_kit.glb",
	"res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
	"res://data/catch_bowl/twins_passes_compounds.glb",
	"res://data/tabisti/east_abyss_trailside_kit.glb",
	"res://data/coyote/coyote_outlands_trailside_kit.glb",
	"res://data/korona/cluster3_trailside_kit.glb",
	"res://data/korona/korona_carnivore_traps.glb",
	"res://data/props/andaru_dzagh_kulanewa_trailside_kit.glb",
	"res://data/props/voth_sw_trailside_kit.glb",
	"res://data/props/eternia_nw_valley_trailside_kit.glb",
	"res://data/props/fleetborn_drownlands_trailside_kit.glb",
	"res://data/props/world/ringsea_throne_trailside_kit.glb",
	"res://data/props/world/seers_amber_trailside_kit.glb",
	"res://data/props/world/iron_republic_trailside_kit.glb",
	"res://data/props/world/ruins_delve_setpieces_kit.glb",
	"res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb",
	"res://data/props/world/war_camps_fortification_kit.glb",
	"res://data/props/world/iziz_vassals_trailside_kit.glb",
	"res://data/props/world/hykkousoi_scyvoi_trailside_kit.glb",
	"res://data/props/world/giants_glaziers_trailside_kit.glb",
	"res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
	# Outlaw bands (PLAN-BANDIT-OUTFITS-AND-PROPS 3.3 item 2; built by tools/build_outlaw_trailside_kits.py)
	"res://data/props/outlaws/bdt_rv_trailside_kit.glb",
	"res://data/props/outlaws/bdt_sth_trailside_kit.glb",
	"res://data/props/outlaws/bdt_ge_trailside_kit.glb",
	"res://data/props/outlaws/bdt_ts_trailside_kit.glb",
	"res://data/props/outlaws/bdt_fg_trailside_kit.glb",
	"res://data/props/outlaws/bdt_xb_trailside_kit.glb",
	"res://data/props/outlaws/bdt_ddv_trailside_kit.glb",
	"res://data/props/outlaws/bdt_lf_trailside_kit.glb",
	"res://data/props/outlaws/bdt_ifr_trailside_kit.glb",
	"res://data/props/outlaws/bdt_fdy_trailside_kit.glb",
	"res://data/props/outlaws/bdt_khv_trailside_kit.glb",
	"res://data/props/outlaws/bdt_kr_trailside_kit.glb",
	"res://data/props/outlaws/bdt_lr_trailside_kit.glb",
	"res://data/props/outlaws/bdt_bw_trailside_kit.glb",
]

# Complete 42-root specification table (30 Xanadu/Oidong/Frontier + 12 Rift/Dalab/Fellgangs/Kimr)
const SETPIECE_SPECS: Dictionary = {
	# --- Xanadu & Oidong (10) ---
	"SingingGjar_WindHarpPipes": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Listen to Singing Gjar Pipes",
		"title": "Singing Gjar Aeolian Wind-Harp",
		"lore": "Braided bronze-and-bamboo organ pipes tuned to pass gales; pitch rises when high-rift katabatic gusts funnel down the gorge.",
	},
	"SingingGjar_FellgangVugShrine": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "slope", "prompt": "Inspect Crystal-Vug Shrine",
		"title": "Fellgang Amethyst-Vug Wayside Shrine",
		"lore": "Split geode niche hung with stamped tin stair-tokens left by gorge climbers.",
	},
	"VeinCamp_CoppersaltTrough": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Coppersalt Trough",
		"title": "Vein-Camp Coppersalt Watering Trough",
		"lore": "Chiseled blue-green chalcanthite rim; yak and basalt-mule trains water from the upper clear weir.",
	},
	"Oidong_ZenGraniteTriadAndManiWall": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Carved Mani Stones",
		"title": "Oidong Granite Triad & Mani Wall",
		"lore": "Keep the carved slate mantra slabs on your right hand when ascending toward Longsong Monastery.",
	},
	"Oidong_CourierRelayStele": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Courier Relay Stele",
		"title": "Order of Historians Relay Milestone",
		"lore": "Incised stage distances and runner horn-cadence marks linking Mirror Grange, Darling, and Longsong.",
	},
	"Darling_PaperDryingBoards": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Bark-Paper Boards",
		"title": "Darling Daphne-Bark Paper Drying Rack",
		"lore": "Freshly couched sutra sheets curing taut in crisp high-valley sun before woodblock printing.",
	},
	"Longsong_QuietVaultStele": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Decipher Prohibition Stele",
		"title": "Quiet-Vault Acoustic Prohibition Stele",
		"lore": "No iron shod hooves, bells, or raised voices beyond this marker — chronometer pendulums in session.",
	},
	"Laitwal_VeinRegisterAndMoonglassLamp": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "light": Color(0.45, 0.92, 0.96), "prompt": "Read Vein Register",
		"title": "Lightwall Moonglass Adit Lamp & Vein Register",
		"lore": "Potch-and-opal seam tally board lit day and night by a refracting moonglass lantern.",
	},
	"Laitwal_WetDrillAndPotchTable": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Glazier Potch Bench",
		"title": "Glazier Wet-Wire Saw & Potch Sorting Table",
		"lore": "Drip-fed emery wire frame for slicing precious play-of-color seam opal without thermal crazing.",
	},
	"TwinsGodshearth_SplitHornAndSulfurSet": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "slope", "prompt": "Lay Salt Offering",
		"title": "Split-Horn & Sulfur Wayfarer Shrine",
		"lore": "Twenty-ring helical Capra ibex horns packed with native brimstone and pink halite crumbs for safe crater-floor passage.",
	},
	# --- Frontier, Ardent, Jimjam, Cut, Catch-Bowl & Stalker Range (20) ---
	"Jimjam_HanduBoundaryAndVeilGnomon": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Read Jamtokku Boundary Gnomon",
		"title": "Handu Crown Boundary & Veil Gnomon",
		"lore": "Three-Wheels brass shadow-pin marking solar noon and royal toll jurisdiction from the lowlands to Skywatch.",
	},
	"Cut_HyperbambooCampSet": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Inspect Hyperbamboo Clearing",
		"title": "Cut Hyperbamboo Cutter's Bivouac",
		"lore": "Seasoned culm racks and billhook whetstones where bamboo gangs clear six-centimetre daily regrowth.",
	},
	"PortVisas_BreachedCraneAndListeningHorn": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Listen through Acoustic Horn",
		"title": "Port Visas Breached Derrick & Fog Listening Horn",
		"lore": "Riveted brass acoustic cone aimed seaward to catch distant bell-buoys across slackwater mist.",
	},
	"Ardent_TolboothDuelingRing": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Inspect Clan Holmgang Ring",
		"title": "Ardent Tolbooth Hazel-Rod Holmgang Ring",
		"lore": "Corded oath-stones where Free-Company disputes are settled to first blood under the Lawspeaker's gavel.",
	},
	"Ardent_PeatCruachAndTinBuddle": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Inspect Peat Stack & Tin Buddle",
		"title": "Highland Peat Cruach & Cassiterite Buddle",
		"lore": "Stacked moorland turf drying beside a inclined timber sluice for washing heavy black tin-stone.",
	},
	"Vaktberg_ScreamerAbatisAndHorn": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Sound Vaktberg Warning Horn",
		"title": "Vaktberg Sharpened Spruce Abatis & Watch-Horn",
		"lore": "Fire-hardened spruce stakes and a cast-bronze pass horn guarding the northern Screamer marches.",
	},
	"FreeClans_NineClanBoundaryPillar": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Read Nine-Clans Oath Runes",
		"title": "Nine-Clans Bronze-Banded Oath Pillar",
		"lore": "Each bronze collar bears the stamp of a Clanthing charter house guaranteeing peaceful caravan transit.",
	},
	"Catch_BittaAshBoilingHearth": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "light": Color(1.0, 0.58, 0.22), "prompt": "Warm Hands at Ash Hearth",
		"title": "Catch Alkali-Ash Boiling Hearth",
		"lore": "Sunken mud-brick evaporating pan rendering bitter pan-crust into clean potash cakes.",
	},
	"Godsgate_FourTongueRimeShrine": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Read Four-Tongue Pass Inscription",
		"title": "Godsgate Four-Tongue Rime Stele",
		"lore": "Parallel prayers in Tocharian, Jamtokku, Ardentic, and Izani carved into frost-split basalt at +3,550 m.",
	},
	"WhiteGills_CoreArchiveAndBloomery": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Inspect Brucite Core Rack",
		"title": "White Gills Drill-Core Rack & Field Bloomery",
		"lore": "Numbered brucite/serpentinite core cylinders catalogued beside a clay-lined assay furnace.",
	},
	"Twins_HallOfTallyMarksCistern": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Refill Canteen & Count Tallies",
		"title": "Hall of Tally Marks Lava-Tube Cistern",
		"lore": "Cool drip-fed basalt cistern lined with generations of caravaneer crossing strokes.",
	},
	"Twins_MudKettleAndLookoutBasins": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Test Sinter Crust Rim",
		"title": "Boiling Mud-Kettle & Fragile Sinter Apron",
		"lore": "Hollow travertine shelf — test every step with a ferruleshod staff lest the scald-crust give way.",
	},
	"Dasri_BowlBeastBreakingCorral": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Inspect Salt-Train Corral",
		"title": "Dasri Salt-Dromedary Breaking Corral",
		"lore": "Gypsum-mortared snubbing post and salt-lick blocks for conditioning young Bowl dromedaries.",
	},
	"SEWall_GateBellFoghornCache": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Open Emergency Pass Cache",
		"title": "SE Crater Wall Fog-Bell & Whiteout Cache",
		"lore": "Wind-driven clapper bell over a sealed tin locker stocked with tallow bricks and guide-cord.",
	},
	"SEWall_MirrorSlumpAndSeismoVault": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Inspect Seismograph Vault",
		"title": "Geomancer Mirror-Slump & Pendulum Vault",
		"lore": "Smoked-drum seismic recorder bolted directly to exposed crater-wall bedrock.",
	},
	"SEWall_CopperVeinFrozenStalker": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Examine Frozen Stalker Hulk",
		"title": "Rime-Locked Ancient Stalker Chassis",
		"lore": "Seized hydraulic actuators crusted in malachite and hard névé above the automaton thermal ceiling.",
	},
	"Outlaws_BrokenCountAndSaltThirsters": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Inspect Outlaw Toll-Stake",
		"title": "Broken-Count & Salt-Thirster Ambush Marker",
		"lore": "Shattered tally-sticks and dry gourds nailed up as a warning to unescorted potash trains.",
	},
	"Outlaws_GlassEatersAndTinSkulls": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Inspect Tin-Skull Totem",
		"title": "Tin-Skulls Salvage-Plate Boundary Totem",
		"lore": "Hammered Stalker carapace trophies smeared with luminous wax along the Kept Wayhouse perimeter.",
	},
	"StalkerGate_KeptWayhouseAndTank": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Check Wayhouse Cistern Gauge",
		"title": "Stalker-Gate Kept Wayhouse & Riveted Tank",
		"lore": "Acoustic-baffled masonry refuge outside active Stalker patrol envelopes; cistern valve sealed tight.",
	},
	"Frontier_RangersLastCairnAndSillStones": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Read Rangers' Last Cairn",
		"title": "Rangers' Last Cairn & Sill-Stones",
		"lore": "Beyond these basalt sill-stones lie the unkept sinter flats — watch for dorsal fins in the drift sand.",
	},
	# --- Rift, Lizardmen & Dalab (6) ---
	"Liz_TurnedRetroactiveStelae": {
		"glb": "res://data/rift/rift_dalab_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Retroactive Stelae",
		"title": "Turned Retroactive Basalt Stelae",
		"lore": "Upright five-glyph basalt stele with fractured leiwen beside its toppled reed-mat-bound predecessor.",
	},
	"Liz_CoilWayhaltAndHaulSledge": {
		"glb": "res://data/rift/rift_dalab_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Seven-Rib Wayhalt",
		"title": "Twisted-Course Basalt Wayhalt & Salt Sledge",
		"lore": "Seven-rib oxblood shade screen sheltering a wooden-runner halite and verdigris-bronze sledge.",
	},
	"Liz_LeySlotShrineMonolith": {
		"glb": "res://data/rift/rift_dalab_trailside_kit.glb",
		"align": "plumb", "prompt": "Sight through Ley Slot",
		"title": "Nested-Aperture Ley-Slot Monolith & Silent Bell",
		"lore": "Razor-straight basalt sightline monolith pierced with nested 1.25x caste apertures and a clapperless bell.",
	},
	"Dalab_FieldPromptSteleAndGodPost": {
		"glb": "res://data/rift/rift_dalab_trailside_kit.glb",
		"align": "plumb", "light": Color(0.24, 0.90, 0.88), "prompt": "Read Holy Prompt Stele",
		"title": "Dalab Field-Prompt Stele & God-Light Post",
		"lore": "Andesite stele incised with PLEASE ANSWER CAREFULLY / MAKE NO MISTAKES beneath the One-Eyed Avatar.",
	},
	"Dalab_RoadsideTollTrilithon": {
		"glb": "res://data/rift/rift_dalab_trailside_kit.glb",
		"align": "plumb", "prompt": "Read 10% Canyon Tariff",
		"title": "Dalab Stepped-Fret Toll Trilithon & Weigh-Beam",
		"lore": "Turquoise stepped-fret lintel suspending a bronze steelyard and stamped terracotta tithe jars.",
	},
	"Dalab_ReformationMilestoneCairn": {
		"glb": "res://data/rift/rift_dalab_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Rayed-Eye Milestone",
		"title": "Turfed Reformation Mound-Cairn & Offering Niche",
		"lore": "Stepped mini-mound waymarker crowned with the Rayed Eye frieze and rattlepod offering gourds.",
	},
	# --- Labyrinth, Fellgangs & Kimr (6) ---
	"Fell_LanternLobeliaAndPeaceCairn": {
		"glb": "res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
		"align": "slope", "light": Color(0.35, 0.68, 1.0), "prompt": "Read Fingerboard & Peace Cairn",
		"title": "Lantern-Lobelia Pole & Gorge Peace Cairn",
		"lore": "Bell-fir post sheltering luminous blue lantern-lobelia blossoms beside a sheared highway fingerboard.",
	},
	"Fell_HighwayChokePicketBarricade": {
		"glb": "res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Salvage-Sign Barricade",
		"title": "Fellgang Highway-Sign & Rebar Choke Barricade",
		"lore": "Bolted car doors, truck tyres, and NO SKABS / PAY OR GO BACK roadsign plates guarding the pass.",
	},
	"Fell_KradzHiddenShaftWaymark": {
		"glb": "res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
		"align": "slope", "light": Color(0.22, 0.94, 0.86), "prompt": "Read Kradz Chalk Waymark",
		"title": "Disguised Kradz Vent-Collar & Glow-Fungus Sign",
		"lore": "Turf-camouflaged shaft lip chalked with Kradz turn-tallies and lit by cold cyan cave fungus.",
	},
	"Kimr_CausewayHawrogSkullPole": {
		"glb": "res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Awrog Skull Standard",
		"title": "Kimr Larch Causeway Pole & High Awrog Skull",
		"lore": "Zero-metal 4.2 m peeled larch standard bearing a great Aurochs skull above red-ochre handprints.",
	},
	"Kimr_CorridorTapuatRockArtPlinth": {
		"glb": "res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
		"align": "slope", "prompt": "Trace Seven-Ring Tapu'at",
		"title": "Kimr Seven-Ring Tapu'at Labyrinth Boulder",
		"lore": "Chaos-megabreccia boulder painted in kaolin and red ochre with the seven-circuit Canyon labyrinth.",
	},
	"Kimr_TwoSnoutTabooWarningCairn": {
		"glb": "res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
		"align": "slope", "prompt": "Read Two-Snout Taboo Cairn",
		"title": "Kimr Mammoth-Rib Taboo Cairn & Melon Cache",
		"lore": "Bifurcated two-trunk Twsnawd warning daubed on chaos stone above an emergency cache of wild Melyn melons.",
	},
	# --- Yuni, Geomancers (`Locus` / `Loom Chasms` / `Siphon Pits`), Qiblai & Compass Hills (10) ---
	"Yuni_GateStencilMilestoneAndArcPost": {
		"glb": "res://data/yuni/yuni_qiblai_geomancer_trailside_kit.glb",
		"align": "plumb", "light": Color(0.32, 0.82, 1.0), "prompt": "Read Gate-Capital Milestone",
		"title": "Yuni Gate-Capital Milestone & Arc-Lamp Post",
		"lore": "Trencadis-collared banco milestone stenciled in twenty-seven-letter UNIV. & 04 Gate Capitals beneath a porcelain-insulated blue arc-lamp.",
	},
	"Yuni_QanatMotherWellAndWindcatcher": {
		"glb": "res://data/yuni/yuni_qiblai_geomancer_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Qanat Mother-Well",
		"title": "Yuni Malqaf Windcatcher & Qanat Mother-Well",
		"lore": "Toron-studded Sahelian mud-plaster scoop funneling cool desert wind down the subterranean qanat gallery.",
	},
	"Locus_PipelineExpansionLoopAndGauge": {
		"glb": "res://data/yuni/yuni_qiblai_geomancer_trailside_kit.glb",
		"align": "plumb", "prompt": "Check Pipeline Pressure Gauge",
		"title": "Locus Thermal Expansion Loop & Gauge Stand",
		"lore": "Omega-bent riveted crude-oil trunk loop absorbing desert noon expansion; brass bourdon needle holds steady on the Verge climb.",
	},
	"Locus_WildcatLeaseBoundaryObelisk": {
		"glb": "res://data/yuni/yuni_qiblai_geomancer_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Wildcat Lease Obelisk",
		"title": "Geomancer Wildcat Lease Obelisk & Starfish Trophy",
		"lore": "Sandstone claim marker inlaid with circuit-strata brass and crowned with a spent five-cone Starfish rotary drill bit.",
	},
	"LoomChasms_SpinnerCordAnchorBollard": {
		"glb": "res://data/yuni/yuni_qiblai_geomancer_trailside_kit.glb",
		"align": "slope", "prompt": "Test Spinner-Cord Tension",
		"title": "Loom Chasms Spinner-Cord Cliff Bollard",
		"lore": "Twin inclined bronze-capped bollards anchored in chasm basalt, humming with taut iridescent spinner-cord span hawsers.",
	},
	"SiphonPits_FumaroleSulfurCondenser": {
		"glb": "res://data/yuni/yuni_qiblai_geomancer_trailside_kit.glb",
		"align": "slope", "light": Color(1.0, 0.62, 0.18), "prompt": "Inspect Brimstone Condenser",
		"title": "Siphon Pits Fumarole Sublimation Condenser",
		"lore": "Brimstone-crusted beehive hood channeling hot sulfurous vapor down copper pipes into crystalline yellow cake pans.",
	},
	"Qiblai_KoraPrayerWheelChorten": {
		"glb": "res://data/yuni/yuni_qiblai_geomancer_trailside_kit.glb",
		"align": "plumb", "prompt": "Turn Kora Chorten Prayer Wheel",
		"title": "Qiblai Whitewashed Kora Chorten & Sound-Grid Drum",
		"lore": "Keep the thirteen-ring gilt spire on your right hand and spin the Tocharian Sound-Grid drum for the broken Wheel in the sky.",
	},
	"Qiblai_AlphGhatHoneyMilkShrine": {
		"glb": "res://data/yuni/yuni_qiblai_geomancer_trailside_kit.glb",
		"align": "plumb", "prompt": "Offer Honey-Milk at Ghat Shrine",
		"title": "Sacred River Ālph Honey-Milk Ghat Shrine",
		"lore": "Stepped river-stair altar bearing seven gilt offering bowls and twin copper ewers of blessed honey-milk.",
	},
	"Compass_NoIronThirdStoneStele": {
		"glb": "res://data/yuni/yuni_qiblai_geomancer_trailside_kit.glb",
		"align": "plumb", "prompt": "Surrender Ferrous Gear at Third-Stone Stele",
		"title": "Compass Hills Zero-Iron Prohibition Stele",
		"lore": "Nephrite-and-tin-bronze boundary monolith with cork-oak check tray — no wrought iron or steel may cross past the Third Stone.",
	},
	"Compass_BronzePlugFeatherSplitTor": {
		"glb": "res://data/yuni/yuni_qiblai_geomancer_trailside_kit.glb",
		"align": "slope", "prompt": "Inspect Non-Sparking Bronze Plugs",
		"title": "Compass Hills Bronze Plug-and-Feather Split Tor",
		"lore": "Granite tor boulder cleaved cleanly along a line of cast tin-bronze plugs and copper feathers without a single iron tool.",
	},
	# --- Catch-Bowl Reusable Oases & Site-Specific Stop Compounds (21 net-new + upgraded SplitHorn = 22) ---
	"Catch_BittaAlkaliSoapWorks": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "light": Color(1.0, 0.58, 0.22), "prompt": "Inspect Bitta Alkali Soap Works",
		"title": "Bitta Zabur Alkali-Ash & Olive-Soap Works",
		"lore": "Qadad-lined caustic lye vats, copper boiling cauldrons, and stamped Bitta potash soap-cake drying racks.",
	},
	"Catch_DomedSabilAndBirka": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "prompt": "Draw Cool Water from Sabil",
		"title": "Whitewashed Qadad Domed Sabil & Birka Cistern",
		"lore": "Lime-plastered vaulted cistern cooling karez water behind carved cedar mashrabiya dipper grilles.",
	},
	"Catch_FourTongueWaterRationBoard": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "prompt": "Read Four-Tongue Water Ration Board",
		"title": "Four-Tongue Oasis Water-Share & Tariff Board",
		"lore": "Parallel water-ration ordinances incised in Tocharian Sound-Grid, Dasri hand, Yuni Gate Capitals, and Izani Cut script.",
	},
	"Catch_WindBaffleManzilCourt": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "prompt": "Shelter in Wind-Baffle Manzil",
		"title": "Courtyard Wind-Baffle Manzil & Dromedary Tethers",
		"lore": "Battered zabur mud-brick baffle walls and black goat-hair bayt awnings shielding resting strings from alkali gusts.",
	},
	"Catch_KarezAirShaftLine": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "slope", "prompt": "Peer Down Karez Inspection Shaft",
		"title": "Karez Subterranean Gallery Spoil-Ring Line",
		"lore": "Raised mud-and-gypsum spoil collars keeping blown salt sand out of the cool underground water channel.",
	},
	"Catch_SaltCrustTimberPlankway": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "slope", "prompt": "Test Salt-Crust Corduroy Plankway",
		"title": "Sabkha Tamarisk-Log Corduroy Plankway",
		"lore": "Palm-rope-lashed tamarisk sleepers distributing pack-camel axle loads across treacherous hollow salt-blister crust.",
	},
	"Xanadu_ExpatFactorCompoundGate": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "light": Color(1.0, 0.78, 0.42), "prompt": "Inspect Two-Horns Factor Gate",
		"title": "Two-Horns Expatriate Factor Compound Gate",
		"lore": "Celadon-glazed eaves, crimson timber brackets, and Two-Horns brocade banners marking chartered Xanadui caravan factors.",
	},
	"Catch_StairTheodigaBorePortal": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "light": Color(1.0, 0.76, 0.40), "prompt": "Approach Sealed Theodiga Bore Portal",
		"title": "Stair Sealed Theodiga Bore Portal & Shrine Collar",
		"lore": "Monolithic white Ancient-alloy bore collar sealed behind a Four-Tongue warning lintel and monastic butter-lamp niches.",
	},
	"Catch_StairTwoHornsGuildhouse": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "prompt": "Enter Two-Horns Caravan Guildhouse",
		"title": "Stair Two-Horns Factor Guildhouse & Tally Loggia",
		"lore": "Stepped zabur-and-celadon factor hall where upland mule loads transfer onto wide-footed Catch salt strings.",
	},
	"Catch_KolliSharedWellBoundary": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "prompt": "Inspect Kolli Shared-Well Truce Stone",
		"title": "Kolli Tugai Seep Shared-Well & Truce Boundary",
		"lore": "Neutral Four-Tongue truce kerb dividing sweet alluvial-fan seep water between Dasri drovers, Yuni linesmen, and Cut factors.",
	},
	"Catch_ArfwaiRegWellAndSablah": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "prompt": "Rest under Arfwai Palm-Arish Sablah",
		"title": "Arfwai Gravel-Reg Deep Well & Date-Palm Sablah",
		"lore": "Stone-curbed gravel-plain well and breezy palm-rib sablah pavilion serving qishr coffee to parched northbound trains.",
	},
	"Catch_LassoFreightTransferYard": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "prompt": "Inspect Lasso Shear-Legs Crane",
		"title": "Lasso Twins-Foot Freight Transfer & Shear-Legs Yard",
		"lore": "Heavy juniper shear-legs hoist and dressed stone loading stages where pass sledges swap cargo onto Catch dromedaries.",
	},
	"Catch_SaltAlBanEvaporitePans": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "prompt": "Inspect Pink Halite Evaporite Pans",
		"title": "Salt al-Bān Bunded Pink-Halite Evaporite Pans",
		"lore": "Checkerboard clay-bunded brine pans harvesting roseate halite slabs and raked white salt cones.",
	},
	"Catch_BabAlHawaVentSanctuary": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "light": Color(1.0, 0.80, 0.45), "prompt": "Listen to Bab al-Hawa Warm Vent",
		"title": "Bab al-Hawa Artesian Vent Sanctuary & Wind-Gate",
		"lore": "Vaulted masonry wind-collar channeling warm artesian updrafts at the foot of the Godsgate climb.",
	},
	"WhiteGills_MonkSaltcupApron": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "slope", "prompt": "Inspect Brucite Chimney & Monk Salt-Cups",
		"title": "White Gills Hermitage Brucite Chimney & Salt-Cup Apron",
		"lore": "Hollow white brucite seep chimneys surrounded by terraced travertine salt-cups tended by silent Gills hermits.",
	},
	"Catch_ParabolaMusteringApron": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "prompt": "Inspect Parabola Mirror Mustering Apron",
		"title": "Parabola Solar-Bench Caravan Mustering Apron",
		"lore": "Dressed stone shade arcades and brass heliostat markers below the 1,800-metre Ancient parabolic mirror bench.",
	},
	"Catch_YardangStormShelterAndWreck": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "slope", "prompt": "Check Yardang Black-Storm Lee Shelter",
		"title": "Yardang Leeward Black-Storm Shelter & Sanded Dray",
		"lore": "Dry-stone windbreak tucked into a sculpted yardang fin beside the bleached ribs of an overtaken potash dray.",
	},
	"Stair_TheodigaBoreDiversWinchCamp": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "light": Color(1.0, 0.74, 0.36), "prompt": "Inspect Bore-Divers' Air-Hose Winch Camp",
		"title": "Stair Theodiga Bore-Divers' Winch & Lamp Bivouac",
		"lore": "Braided-hose reels, brass safety lamps, and chalked depth-slates where guild divers stage descents into flooded shafts.",
	},
	"Catch_StalkerAmbushWreckAndHarpoonLine": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "slope", "prompt": "Examine Sheared Dray & Harpoon Cable",
		"title": "Shattered Caravan Dray & Taut Spinner-Cord Harpoon",
		"lore": "Cleaved timber wheels and a buried iron-silica harpoon hawser — never linger on open pan sand when wind drops.",
	},
	"Parabola_AncientHighwayWaterBoard": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "plumb", "prompt": "Read Ancient Highway Water-Stage Board",
		"title": "Parabola Vitreous-Verge Water & Stage Board",
		"lore": "Four-Tongue slate stage table mounted on sheared Ancient highway kerbstones above the western Bowl.",
	},
	"Catch_WhiteDragonYardangShelterSlot": {
		"glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
		"align": "slope", "prompt": "Enter White-Dragon Yardang Slot Refuge",
		"title": "White-Dragon Evaporite Yardang Slot & Ration Cache",
		"lore": "Narrow wind-fluted gypsum yardang defile roofed with tarred canvas over sealed emergency water jars.",
	},
	# --- Twins Passes: Vault + Route B Sinter Oases + Route A Dark-Tube / Pass Setpieces (14) ---
	"Twins_HallOfTallyMarksVault": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "plumb", "light": Color(0.55, 0.85, 0.95), "prompt": "Count Lava-Tube Crossing Tallies",
		"title": "Hall of the Tally-Marks Basalt Lava-Tube Vault",
		"lore": "Fourteen-metre titanium-basalt lava-tube vault where drip-fed cisterns reflect ten thousand chalked crossing strokes.",
	},
	"Twins_SinterGateTollCompound": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "plumb", "light": Color(1.0, 0.72, 0.34), "prompt": "Present Caravan Manifest at Sinter-Gate",
		"title": "Sinter-Gate Travertine Arch & Toll Compound",
		"lore": "Steaming ochre travertine gatehouse and iron drop-boom metering every string entering the Steaming-Stone Dash.",
	},
	"Twins_MudKettleLaundryHollow": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "plumb", "prompt": "Test Boiling Mud-Kettle Scald Plankway",
		"title": "Mud-Kettle Hollow Scald Basins & Laundry Stage",
		"lore": "Timber duckboards spanning bubbling grey geyserite mud-pots where drovers boil trail woolens in mineral steam.",
	},
	"Twins_BrazierSplitHornSanctuary": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "plumb", "light": Color(1.0, 0.58, 0.18), "prompt": "Warm Hands at The Brazier Fumarole Hearth",
		"title": "The Brazier Geothermal Sanctuary & Helical Ibex Shrine",
		"lore": "Ringed basalt wind-wall around a live fumarole pocket-hearth crowned with giant twenty-ring helical ibex horns.",
	},
	"Twins_BrimstoneTarnSulfurStage": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "slope", "prompt": "Inspect Crystalline Sulfur Cake Stage",
		"title": "Brimstone-Tarn Sublimation Crust & Sulfur Stage",
		"lore": "Bright yellow native brimstone shelves and timber barrow-ramps along the steaming acid tarn shore.",
	},
	"Twins_CatchLookoutSpringTerraces": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "slope", "prompt": "Drink from Cooled Upper Travertine Basin",
		"title": "Catch-Lookout Cascading White-Travertine Terraces",
		"lore": "Stepped white sinter rimstone pools cooling scalding spring water before the long descent toward Lasso and Bitta.",
	},
	"Twins_ChokeGaugeAndValePortal": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "plumb", "prompt": "Check 3.50 x 3.20 m Pack-Load Clearance Gauge",
		"title": "Route A Dark-Tube Portal & 3.50×3.20 m Choke Gauge",
		"lore": "Suspended bronze tell-tale chains test every pack frame before entering the narrowest choke of the lava tube.",
	},
	"Twins_SkylightBreakdownLadder": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "plumb", "prompt": "Climb Skylight Breakdown Timber Staging",
		"title": "Collapsed Lava-Tube Skylight & Juniper Crib Ladder",
		"lore": "Bolted juniper cribbing and iron-runged ladders scaling a shaft of cold daylight over fallen basalt roof blocks.",
	},
	"Twins_ThreeBreathsWindbreakBothy": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "plumb", "prompt": "Duck Inside Three-Breaths Stone Bothy",
		"title": "Three-Breaths Saddle Low-Corbelled Gale Bothy",
		"lore": "Dry-laid titanium-basalt crawl-door refuge weighted against katabatic gusts that strip unlashed panniers off saddles.",
	},
	"Twins_NorthBasaltArchMouth": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "plumb", "prompt": "Pass Beneath 18 m Columnar Basalt Arch",
		"title": "Eighteen-Metre Columnar Basalt North Tube Mouth",
		"lore": "Hexagonal basalt organ-pipes framing the northern daylight portal above Red Cistern's ambush defile.",
	},
	"Twins_RedCisternAmbushCourt": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "plumb", "prompt": "Inspect Red-Ochre Cistern & Parapet Loops",
		"title": "Red Cistern Iron-Stained Basin & Loophole Court",
		"lore": "Ferric-stained basalt water court ringed with breastwork loopholes watching the choke approach from the north.",
	},
	"Twins_GuidesNeedleRimeSlot": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "slope", "light": Color(0.68, 0.90, 1.0), "prompt": "Thread Guide's Needle Aufeis Slot",
		"title": "Guide's Needle Rime-Crusted Basalt Monolith Slot",
		"lore": "Split basalt pinnacle glazed in blue aufeis rime where braided guide-ropes keep mules from sliding off the icy sill.",
	},
	"Twins_RockfallTimberGallery": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "slope", "prompt": "Cross Sloping Timber Avalache & Scree Shed",
		"title": "Heavy Juniper-Crib Rockfall Protection Gallery",
		"lore": "Pitched log-and-turf shed deflecting frost-shattered basalt talus safely over the cliff-bench mule track.",
	},
	"Twins_CliffCutPassingBay": {
		"glb": "res://data/catch_bowl/twins_passes_compounds.glb",
		"align": "plumb", "prompt": "Sound Passing-Bay Right-of-Way Gong",
		"title": "Cantilevered Cliff-Cut Caravan Passing Bay",
		"lore": "Cribbing-supported turnout parapet with a cast-bronze gong; laden uphill trains hold right-of-way on the outer ledge.",
	},
	# --- Cluster 2A: East Abyss, Verge, Reed Lake & Urban Tabisti (5 — STRICT 0 SALVAGE / 0 TOTEMS) ---
	"Verge_HairpinPorterRestShrine": {
		"glb": "res://data/tabisti/east_abyss_trailside_kit.glb",
		"align": "plumb", "prompt": "Rest Head-Load on Porter T-Crutch Bench",
		"title": "Verge Hairpin Shoulder-High Porter Rest & Tifinagh Niche",
		"lore": "Stepped stone head-load shelf allowing Verge porters to ease hundred-kilo naphtha and salt packs without kneeling.",
	},
	"Verge_RustedFunicularCarWreck": {
		"glb": "res://data/tabisti/east_abyss_trailside_kit.glb",
		"align": "slope", "prompt": "Inspect Deranged Cliff-Incline Counterweight Car",
		"title": "Wrecked Scarp-InclineRiveted Counterweight Car",
		"lore": "Canted iron incline chassis wedged into talus below a snapped haul cable on the old Outer Wall grade.",
	},
	"EastAbyss_EvaporiteTifinaghMilestone": {
		"glb": "res://data/tabisti/east_abyss_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Tifinagh Halite-and-Travertine Milestone",
		"title": "East Abyss Pink-Halite & Tifinagh Stage Stele",
		"lore": "Dressed travertine pillar inlaid with geometric Tifinagh stage glyphs and tin-mirror tizerzai sun-flash bosses.",
	},
	"ReedLake_PumaProwMooringAndMudHearth": {
		"glb": "res://data/tabisti/east_abyss_trailside_kit.glb",
		"align": "plumb", "light": Color(1.0, 0.56, 0.16), "prompt": "Moor Totora Balsa & Tend Clay-Pad Hearth",
		"title": "Reed Lake Puma-Prow Balsa Mooring & Clay-Pad Hearth",
		"lore": "Tightly bound totora-reed prow moored beside a thick compacted lake-mud fire pad keeping embers off floating sedge.",
	},
	"Tabisti_TrencadisWayfountain": {
		"glb": "res://data/tabisti/east_abyss_trailside_kit.glb",
		"align": "plumb", "prompt": "Turn Bronze Yaz Spout at Trencadís Wayfountain",
		"title": "Tabisti Trencadís & Zsolnay Wayside Fountain",
		"lore": "Polychrome broken-tile mosaic arch and iridescent teal Zsolnay hood dispensing chilled qanat water from a bronze Yaz cock.",
	},
	# --- Cluster 2A: Coyote Outlands (6 — STRICT 0 GOLDEN FEATHERS!) ---
	"Coyote_RunnerBirdRoadfootShrine": {
		"glb": "res://data/coyote/coyote_outlands_trailside_kit.glb",
		"align": "plumb", "prompt": "Leave Courier Pebble at Roadfoot Shrine",
		"title": "Runner-Bird Basalt Roadfoot & Ostrich-Plume Shrine",
		"lore": "Carved basalt courier stele dressed with white and charcoal-black ostrich plumes and knotted relay cords.",
	},
	"Coyote_PhoenixCliffAshAltar": {
		"glb": "res://data/coyote/coyote_outlands_trailside_kit.glb",
		"align": "slope", "light": Color(1.0, 0.54, 0.16), "prompt": "Approach Bare-Basalt Cliff Ash Altar",
		"title": "High-Cliff Vitrified Basalt Ash Altar",
		"lore": "Wind-scoured columnar basalt fire-bowl heaped with grey wood-ash and calcined bone — kept strictly bare of every feather.",
	},
	"Coyote_HumContourMilestoneAndSeam": {
		"glb": "res://data/coyote/coyote_outlands_trailside_kit.glb",
		"align": "plumb", "prompt": "Trace Hām Tonal-Contour Groove",
		"title": "Hām Tonal-Contour Basalt Milestone & Turquoise Seam",
		"lore": "Polished dark basalt monolith incised with Hām pitch-contour lines and inlaid with natural blue-green turquoise.",
	},
	"Coyote_TrickstersHouseShunRing": {
		"glb": "res://data/coyote/coyote_outlands_trailside_kit.glb",
		"align": "slope", "prompt": "Keep Outside Trickster's Shun-Ring Stones",
		"title": "Trickster's House Inverted-Cairn Shun Ring",
		"lore": "Canted ring of pipeclay-banded basalt slabs and bleached skulls marking taboo ground no outland runner crosses.",
	},
	"Coyote_OutlandGateSeedBurnPit": {
		"glb": "res://data/coyote/coyote_outlands_trailside_kit.glb",
		"align": "plumb", "light": Color(1.0, 0.56, 0.18), "prompt": "Inspect Quarantine Seed-Incineration Pit",
		"title": "Outland Gate Customs Quarantine Seed-Burn Pit",
		"lore": "Sunken dressed-basalt ember grate and bronze sieve where border wardens burn invasive lowland burrs off pack-blankets.",
	},
	"Coyote_MarkedOstrichEggCache": {
		"glb": "res://data/coyote/coyote_outlands_trailside_kit.glb",
		"align": "slope", "prompt": "Inspect Buried Ostrich-Egg Water Cache",
		"title": "Hām-Marked Ostrich-Eggshell Desert Water Cache",
		"lore": "Wax-plugged ostrich eggshells nestled in cool sand beneath a turquoise-inlaid basalt cap-stone for relay runners.",
	},
	# --- Cluster 3A: Beast Riders, Painted Men, Korona & Carnivore Hazards (20) ---
	"BR_ThreeClawSkullBoundaryPole": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Three-Claw Boundary Pole",
		"title": "Beast Rider Three-Claw Skull Boundary Standard",
		"lore": "Peeled ironbark standard crowned with a horned tricorn skull and the green Three-Talon Claw slash marking sovereign Beast Rider range.",
	},
	"BR_FlyerPerchAndSaltLickTrough": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Flyer Perch & Salt Lick",
		"title": "Wingclaw T-Perch & Pink Halite Salt Trough",
		"lore": "Rawhide-lashed ironwood landing spar where bonded Wingclaw and Quetzal mounts rest talons above chiseled salt-lick blocks.",
	},
	"BR_LongcrawlerHitchingAndLogCrib": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Longcrawler Fodder Crib",
		"title": "Longcrawler Chitin Hitch-Bollard & Log Fodder Crib",
		"lore": "Notched ironbark log crib heaped with damp shelf-fungus fodder beside millipede-chitin caravan hitching rings.",
	},
	"BR_DeepRootGlowFungusShrine": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "slope", "light": Color(0.28, 0.96, 0.78), "prompt": "Offer Tally at Glow-Fungus Root Shrine",
		"title": "Baobab Buttress Glow-Fungus Wayside Shrine",
		"lore": "Zero electric wire crosses the savannah — night riders steer by bioluminescent cyan shelf-fungi tended inside hollow baobab roots.",
	},
	"BR_YuniOilLeaseWarningSign": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Defaced Oil-Lease Warning Post",
		"title": "Claw-Slashed Yuni Oil-Lease Warning Marker",
		"lore": "A twenty-seven-letter Yuni Gate-Capital survey board gouged across by three green Beast Rider talon slashes and a pinned javelin.",
	},
	"PM_WandjinaOverhangRockArtSlab": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "slope", "prompt": "Study Overhang Cloud-Spirit Art",
		"title": "Danxia Overhang Wandjina & Hand-Stencil Slab",
		"lore": "Mouthless pipeclay cloud-eyes, radiating rain-strokes, and blown red-ochre hand stencils sheltered beneath a canted red sandstone overhang.",
	},
	"PM_PukamaniTruceRingPoles": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "plumb", "prompt": "Enter Painted Truce-Ring",
		"title": "Payntja Pukamani Rarrk Truce-Ring Poles",
		"lore": "Three waist-notched ironbark poles painted in fine cross-hatched rarrk and concentric waterhole rings where all four Painted clans lay down spears.",
	},
	"PM_OchreQuarryMortarAndCakes": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "slope", "prompt": "Inspect Five-Earth Pigment Cakes",
		"title": "Bedrock Ochre Mortar & Sun-Drying Cake Board",
		"lore": "Chiseled sandstone grinding cups, granite pestles, and moulded red ochre, pipeclay, and teal celadonite cakes curing on hardwood burl.",
	},
	"PM_SwitchbackAmbushCairnAndDarts": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "slope", "prompt": "Check Switchback Dart Rest",
		"title": "Danxia Switchback Ambush Cairn & Woomera Darts",
		"lore": "Stacked red-sandstone blind concealing five obsidian-tipped juniper woomera darts aimed down the Broken Stair switchback.",
	},
	"PM_PitchTusSeepCistern": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "plumb", "prompt": "Draw Water from Pitch-Tus Seep",
		"title": "Shaded Sandstone Seep & Pinyon-Pitch Tus Jugs",
		"lore": "Bentonite clay shatters in plateau kilns — Painted trail-wardens store sweet seep water in woven willow tus jugs sealed glossy black with pinyon pitch.",
	},
	"Korona_SafePathHumCairn": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "slope", "light": Color(0.20, 0.96, 0.78), "prompt": "Whistle Safe-Path Hām Contour",
		"title": "Tepui Quartzite Hām Safe-Path Whistle Cairn",
		"lore": "Continuous six-tone Hām pitch grooves and mineral vowel-dots tell any whistler which moss ledge is solid stone and which hides a punji sinkhole.",
	},
	"Korona_ManEaterBoneWarningStake": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "slope", "prompt": "Heed Carnivore Bone Stake",
		"title": "Crossed Cointree Man-Eater Pitcher Warning Stake",
		"lore": "Dried crimson monkeycup hoods and bleached skulls lashed in golden wild silk warn travellers of active carnivore traps ahead.",
	},
	"Korona_SilkSpanAnchorBollard": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "slope", "prompt": "Test Golden-Silk Span Bollard",
		"title": "Tepui Gorge Wild-Silk Span Anchor Bollards",
		"lore": "Twin inclined quartzite bollards snubbed with multi-strand Golden-Cable spider silk bridging a sheer tepui cleft.",
	},
	"Korona_BrokenStairImperialMilestone": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "plumb", "prompt": "Decipher Xanadui Sound-Grid Stele",
		"title": "Liana-Bound Broken-Stair Xanadui Milestone",
		"lore": "Weathered pre-rupture Imperial road stele incised in Tocharian-weight Xanadui Sound-Grid syllables beneath the eight-spoked Wheel.",
	},
	"Korona_ToadGuideReedLanding": {
		"glb": "res://data/korona/cluster3_trailside_kit.glb",
		"align": "plumb", "light": Color(0.20, 0.96, 0.78), "prompt": "Hail Toad-Guide Reed Landing",
		"title": "Inner-Lake Toad-Guide Reed Stage & Lacefan Globe",
		"lore": "Plaited sedge-reed pile stage with a carved toad-head mooring post and night-glowing lacefan lantern for crossing the misted plateau lakes.",
	},
	"Korona_ManEaterPitcher": {
		"glb": "res://data/korona/korona_carnivore_traps.glb",
		"align": "slope", "light": Color(0.25, 0.98, 0.72), "prompt": "Keep Clear of Bioluminescent Peristome",
		"title": "Giant Tepui Man-Eater Monkeycup Pitcher",
		"lore": "A 2.6-metre fluted crimson urn whose night-glowing nectar rim lures prey beneath a snap-shutting operculum hood.",
	},
	"Korona_PunjiPitMembrane": {
		"glb": "res://data/korona/korona_carnivore_traps.glb",
		"align": "slope", "prompt": "Probe Spore-Rimmed Bog Crust",
		"title": "False-Turf Punji Sinkhole Membrane",
		"lore": "Deceptive mycelium skin stretched taut over sharpened obsidian and chitin punji spikes; ruptures into four curled flaps underfoot.",
	},
	"Korona_BearTrapJaw": {
		"glb": "res://data/korona/korona_carnivore_traps.glb",
		"align": "slope", "light": Color(0.28, 0.96, 0.70), "prompt": "Avoid Luminous Trigger Hairs",
		"title": "Chitin-Spined Tepui Bear-Trap Jaw Rosette",
		"lore": "Twin hinged chitin-toothed lobes cocked flat in the moss, slamming shut the instant a boot brushes their glowing trigger filaments.",
	},
	"Korona_CoilTendril": {
		"glb": "res://data/korona/korona_carnivore_traps.glb",
		"align": "slope", "light": Color(0.22, 0.94, 0.76), "prompt": "Slash Coiling Lure Whistles",
		"title": "Prehensile Mucilage-Glow Coil Tendrils",
		"lore": "Three banded muscular vines tipped with glowing dew-bulbs that whip inward to snare ankles and pack-straps.",
	},
	"Korona_NumbThornFlower": {
		"glb": "res://data/korona/korona_carnivore_traps.glb",
		"align": "slope", "light": Color(0.68, 0.36, 0.98), "prompt": "Harvest Numbthorn Sap with Tongs",
		"title": "Neurotoxic Numbthorn Stinger Blossom",
		"lore": "Five barbed violet bracts clamp inward as a hollow obsidian-hard style thrusts upward with paralytic numbthorn sap.",
	},
	# --- Ash Nomads / Andarū, Dzagh-Vardzi & Kulanewa (9) ---
	"AshNomad_NazcaBeetleWayCairn": {
		"glb": "res://data/props/andaru_dzagh_kulanewa_trailside_kit.glb",
		"align": "slope", "prompt": "Read Step-Fret Beetle Way-Cairn",
		"title": "Ash Nomad Staghorn Carapace & Triskele Way-Cairn",
		"lore": "Stacked Throne basalt boulders crowned by a lacquered staghorn beetle carapace and painted Nazca step-fret direction board.",
	},
	"AshNomad_ChitinAshScreenCamp": {
		"glb": "res://data/props/andaru_dzagh_kulanewa_trailside_kit.glb",
		"align": "plumb", "light": Color(1.0, 0.48, 0.18), "prompt": "Shelter Behind Chitin Ash-Screen",
		"title": "Ash Nomad Chitin Windbreak & Grub-Wine Hearth",
		"lore": "Three curved chitin scute panels lashed against stinging cinder-drift around a glowing basalt ember bowl and sealed grub-wine carboy.",
	},
	"Andaru_GasGiantFumeShrine": {
		"glb": "res://data/props/andaru_dzagh_kulanewa_trailside_kit.glb",
		"align": "plumb", "light": Color(0.98, 0.84, 0.28), "prompt": "Venerate Lesser-Throne Fume Shrine",
		"title": "Andarū Columnar Basalt & Electrum Ring Shrine",
		"lore": "Hexagonal volcanic basalt altar ringed by obsidian prisms and an electrum planetary hoop honoring the banded Gas-Giant overhead.",
	},
	"Dzagh_SkyBridgeDuelStela": {
		"glb": "res://data/props/andaru_dzagh_kulanewa_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Chivalric Sky-Bridge Stela",
		"title": "Dzagh-Vardzi Ablaq & Verdigris Duel Stela",
		"lore": "Apricot-tuff and charcoal-basalt stele capped by a twelve-pleat verdigris gumbat hood recording cliff-bridge single combats and nephrite weregild oaths.",
	},
	"Dzagh_AblaqNephriteCrossSpring": {
		"glb": "res://data/props/andaru_dzagh_kulanewa_trailside_kit.glb",
		"align": "plumb", "prompt": "Drink from Nephrite Cross-Spring",
		"title": "Dzagh-Vardzi Polychrome Ablaq & Nephrite Spring",
		"lore": "Cold mountain snowmelt spouting from a cast tin-bronze pipe into an emerald-nephrite basin beneath a carved Bolnisi cross-medallion.",
	},
	"Dzagh_KoshkiRopewayPost": {
		"glb": "res://data/props/andaru_dzagh_kulanewa_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Koshki Cable Basket Post",
		"title": "Dzagh-Vardzi Koshki Cliff-Ropeway Anchor Post",
		"lore": "Battered masonry tower-stanchion carrying a bronze pulley sheave and woven wicker supply basket above the Crookwash abyss.",
	},
	"Kulanewa_KarumAmpalaBoundaryStone": {
		"glb": "res://data/props/andaru_dzagh_kulanewa_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Suurgild Ampala-Kiri Charter Stone",
		"title": "Kulanewa Karum Ampala-Kiri Boundary Stone",
		"lore": "Pale Baltic limestone and lapis-glazed brick plinth inscribed in sixty-four-sign ampala-kiri commercial law and topped by a Baltic amber orb.",
	},
	"Kulanewa_IkkiUncrownedBellPost": {
		"glb": "res://data/props/andaru_dzagh_kulanewa_trailside_kit.glb",
		"align": "plumb", "prompt": "Strike Uncrowned Valge-Vask Bell",
		"title": "Kulanewa Ikki Uncrowned Covenant Bell-Post",
		"lore": "Twin bog-oak posts suspending a flat-sheared crownless valge-vask bell — sworn witness that no king wears a crown over the Kulanewa clearing.",
	},
	"Kulanewa_SuudmeGlazedTidePylon": {
		"glb": "res://data/props/andaru_dzagh_kulanewa_trailside_kit.glb",
		"align": "plumb", "light": Color(0.96, 0.74, 0.26), "prompt": "Check Suudme Glazed Tide-Dial",
		"title": "Kulanewa Suudme Lapis-Glazed Tide & Clearing Pylon",
		"lore": "Octagonal Babylonian lapis-and-turquoise glazed brick beacon banded in paktong collars with an ampala-kiri estuary tide-dial.",
	},
	# --- Voth Empire, Shim, Driyan, Azoth, Drum, Torus, Nazar, Almua & Zeydanin (10) ---
	"Voth_DiamondCausewayMilestone": {
		"glb": "res://data/props/voth_sw_trailside_kit.glb",
		"align": "plumb", "light": Color(1.0, 0.76, 0.34), "prompt": "Read Vothic Causeway Milestone",
		"title": "Voth Imperial Diamond Causeway Milestone",
		"lore": "Obsidian and crimson-porphyry obelisk crowned by the gilded Vothic Diamond, marking imperial canton stages in thirty-three-letter script.",
	},
	"Voth_RoadsideAncestorUrnShrine": {
		"glb": "res://data/props/voth_sw_trailside_kit.glb",
		"align": "plumb", "light": Color(1.0, 0.56, 0.22), "prompt": "Tend Ancestor Urn Coals",
		"title": "Voth Wayside Ancestor-Urn Shrine",
		"lore": "Ash-glazed lineage urns sheltered beneath a black-lacquer roof where travellers leave pinch-offerings of salt and incense.",
	},
	"Shim_BlitritChinampaMooringAndVat": {
		"glb": "res://data/props/voth_sw_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Blitrit Chinampa Vat",
		"title": "Shim Chinampa Mooring Bollard & Blitrit Vat",
		"lore": "Copper-rimmed lakeside steeping vat and wringing rail hung with royal Blitrit-purple skeins beside a reed-skiff bollard.",
	},
	"Driyan_SutonQappuBilingualTruceStele": {
		"glb": "res://data/props/voth_sw_trailside_kit.glb",
		"align": "plumb", "prompt": "Decipher Bilingual Truce Stele",
		"title": "Driyan Suton-Qappu Bilingual Truce Stele",
		"lore": "Split porphyry-and-basalt treaty stone incised above in thirty-three-letter Vothic and below in twenty-eight-letter Shumari blade-script.",
	},
	"Azoth_RunawaySlaveManaclePost": {
		"glb": "res://data/props/voth_sw_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Azoth Manacle Post",
		"title": "Azoth March Fugitive-Warden Manacle Post",
		"lore": "Iron-banded basalt post hung with forged shackle chains and Vothic fugitive edicts along the Azoth plantation marches.",
	},
	"Drum_WreckPalisadeAndTyreWatchpost": {
		"glb": "res://data/props/voth_sw_trailside_kit.glb",
		"align": "slope", "prompt": "Inspect Vinvolk Watchpost",
		"title": "Drum Salvage-Plate Palisade & Tyre Watchpost",
		"lore": "Angled hull-plate abatis, stacked haul-truck tyres, and a riveted steel lookout drum guarding the Vinvolk approaches to The Drum.",
	},
	"Torus_RingTerraceTitheGranaryMarker": {
		"glb": "res://data/props/voth_sw_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Rinkvolk Terrace Marker",
		"title": "Torus Forest-Ring Terrace & Tithe Marker",
		"lore": "Sunlit white Ancient-ceramic boundary stone crowned by a ruby-fruitvine torus halo and amber-oak bushel measure.",
	},
	"Nazar_OrdinatorAntiHistorianWarningPylon": {
		"glb": "res://data/props/voth_sw_trailside_kit.glb",
		"align": "plumb", "light": Color(0.96, 0.38, 0.18), "prompt": "Read Ordinator Prohibition Pylon",
		"title": "Nazar Ordinator Anti-Historian Warning Pylon",
		"lore": "Verdigris-capped obsidian pylon suspending seized Historian scroll-cylinders in an iron cage as a warning against unlicensed inquiry.",
	},
	"Almua_DipLagoonSaltPanWindlass": {
		"glb": "res://data/props/voth_sw_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Salt-Pan Brine Windlass",
		"title": "Almua Dip-Lagoon Evaporite Salt-Pan Windlass",
		"lore": "Walnut A-frame windlass drawing dense lagoon brine onto crusted coral-limestone pans beside conical white salt-loaves.",
	},
	"Zeydanin_FourLayerHarbourBoundaryStone": {
		"glb": "res://data/props/voth_sw_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Four-Layer Harbour Stone",
		"title": "Zeydanin Four-Layer Harbour Boundary Stone",
		"lore": "Stratified basalt, coral-limestone, crimson-porphyry, and gilt-ceramic stele marking tariff jurisdiction across Zeydanin's four harbour tiers.",
	},

	# --- Eternal State, Hayrant, Veil, Blast Valley, Yusar & Battered Isle (12) ---
	"Eternia_ClosedEyeCanalLockMilestone": {
		"glb": "res://data/props/eternia_nw_valley_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Canal-Lock Milestone",
		"title": "Eternal State Closed-Eye Canal Milestone",
		"lore": "Dressed ashlar and onyx lock marker crowned with a sealed horizontal-lidded bronze ancestor medallion and incised canal reach distances.",
	},
	"Eternia_PneumaticBridgePipeSupportAndValve": {
		"glb": "res://data/props/eternia_nw_valley_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Pneumatic Line Valve",
		"title": "Ministry Pneumatic Bridge Conduit & Bleed Valve",
		"lore": "Twin brass message tubes and a thermal U-loop cross the canal pier above a vermilion-framed office:letter Censorate seal.",
	},
	"Eternia_HouseholdDoorMaskRoadShrine": {
		"glb": "res://data/props/eternia_nw_valley_trailside_kit.glb",
		"align": "plumb", "light": Color(1.0, 0.72, 0.36), "prompt": "Pay Respects at Door-Mask Shrine",
		"title": "Wayside Household Door-Mask Shrine",
		"lore": "Under a celadon hip-cap, a serene closed-eyed terracotta ancestor face receives oil-lamp flames from passing canal boatmen.",
	},
	"Farside_SprayCoralLimeKilnAndWrackRack": {
		"glb": "res://data/props/eternia_nw_valley_trailside_kit.glb",
		"align": "plumb", "light": Color(1.0, 0.56, 0.24), "prompt": "Inspect Coral-Lime Kiln & Wrack",
		"title": "Farside Coral-Lime Flare Kiln & Kelp Rack",
		"lore": "Calcined reef coral and salt-heavy bull-kelp wrack cure side by side under Farside click-sa-ma coastal tallies.",
	},
	"Farport_MaGeQuarantineBoundaryStele": {
		"glb": "res://data/props/eternia_nw_valley_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Ma-Ge Quarantine Stele",
		"title": "Farport Ma-Ge Quarantine Boundary Stele",
		"lore": "Flanked by iron barrier chains, the vermilion office:market and no:go glyph bars foreign factors from stepping inland of the treaty quay.",
	},
	"Matok_GroundedShipHullTollCistern": {
		"glb": "res://data/props/eternia_nw_valley_trailside_kit.glb",
		"align": "plumb", "prompt": "Draw Water at Ship-Hull Cistern",
		"title": "Matok Grounded Ship-Hull Toll Cistern",
		"lore": "A riveted steel bow section left stranded when the basin drained, chocked on basalt blocks to store rainwater along the toll road.",
	},
	"Hayrant_SutarPiraRoadsideCyberTotem": {
		"glb": "res://data/props/eternia_nw_valley_trailside_kit.glb",
		"align": "plumb", "light": Color(0.44, 0.95, 1.0), "prompt": "Inspect Sutar-Pira Cyber-Totem",
		"title": "Hayrant Sutar-Pira Wayside Cyber-Totem",
		"lore": "Two stacked closed-eye ancestor faces, shaved-willow inau wands, and Mirabilis high-voltage celadon insulators guard the Outer Wall pass.",
	},
	"Hayrant_PuMushroomBaffleStiltCache": {
		"glb": "res://data/props/eternia_nw_valley_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Stilted Pu Cache",
		"title": "Hayrant Mushroom-Baffle Stilted Pu Cache",
		"lore": "Raised on four fur-larch stilts with overhanging basalt rat-baffle caps and marked house:mushroom for snowbound pass couriers.",
	},
	"Veil_DangerGateAntiTaintArchAndTally": {
		"glb": "res://data/props/eternia_nw_valley_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Veil Anti-Taint Warning Arch",
		"title": "Veil Danger-Gate Anti-Taint Arch & Tally",
		"lore": "Lead-banded onyx piers bear the vermilion beware:danger and no:home edict; bronze wind-slats chime if spore-laden gusts blow outward.",
	},
	"Valley_VitrifiedBlastRimWarningPylon": {
		"glb": "res://data/props/eternia_nw_valley_trailside_kit.glb",
		"align": "slope", "light": Color(1.0, 0.50, 0.20), "prompt": "Read Blast-Rim Warning Pylon",
		"title": "Vitrified Blast-Rim Censorate Warning Pylon",
		"lore": "Driven into fused black impact glass beside a sheared Ancient girder, the vermilion beware:danger pylon forbids salvage inside the crater.",
	},
	"Yusar_CarcosaHVConduitLianaShrine": {
		"glb": "res://data/props/eternia_nw_valley_trailside_kit.glb",
		"align": "plumb", "light": Color(0.44, 0.95, 1.0), "prompt": "Inspect Faraday Liana Shrine",
		"title": "Carcosa High-Voltage Conduit & Faraday Shrine",
		"lore": "Liana-wrapped porcelain insulators and a grounded copper-mesh reliquary hum beneath the Yusar avoidance warning ISNESLAY STILSTA.",
	},
	"BatteredIsle_ChiselledLintelAndDrawdownGongWell": {
		"glb": "res://data/props/eternia_nw_valley_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Chiselled Lintel & Tsunami Gong",
		"title": "Battered Isle Chiselled-Lintel Well & Drawdown Gong",
		"lore": "Every State medallion has been gouged flat from the basalt lintel; a wide-open-eyed Nine-Hull figurehead and 90-second tsunami gong watch the surf.",
	},

	# --- Fleet-Born, Shore-Kin & Drownlands / Deep-Ward Shoal & Trench Setpieces (8 — STRICT 0 FERROUS IRON!) ---
	"DW_CyclopeanNephriteMooringRing": {
		"glb": "res://data/props/fleetborn_drownlands_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Cyclopean Nephrite Mooring Ring",
		"title": "Deep-Ward Sawn-Nephrite Bollard & Paktong Mooring Ring",
		"lore": "A cyclopean green-nephrite quay monolith socketed with a heavy non-ferrous paktong hawser ring and knotted catechu clan tallies.",
	},
	"DW_ProuTorreWaveSplitterBeacon": {
		"glb": "res://data/props/fleetborn_drownlands_trailside_kit.glb",
		"align": "plumb", "light": Color(1.0, 0.72, 0.30), "prompt": "Check Prou-Torre Kelp-Oil Wave Beacon",
		"title": "Prou-Torre Cutwater Wave-Splitter & Kelp-Oil Beacon",
		"lore": "Wedge-prowed dark basalt masonry splits incoming swell beneath a frost-coral lens cage burning steady amber kelp oil.",
	},
	"DW_SubmergedHydrophoneBuoy": {
		"glb": "res://data/props/fleetborn_drownlands_trailside_kit.glb",
		"align": "slope", "light": Color(0.28, 0.92, 0.88), "prompt": "Listen at 260 Hz Trench Hydrophone Buoy",
		"title": "Shoal-Anchored Paktong 260 Hz Hydrophone Bell-Buoy",
		"lore": "Banded drift-teak and silvery paktong acoustic float tethered to a sawn-nephrite sinker, humming when deep trench faults shift.",
	},
	"DW_DriftwoodHarvestBoom": {
		"glb": "res://data/props/fleetborn_drownlands_trailside_kit.glb",
		"align": "slope", "prompt": "Inspect Catechu-Lashed Drift-Timber Boom",
		"title": "Drownlands Drift-Teak & Kauri Harvest Shear-Boom",
		"lore": "Paktong-collared kauri spars and catechu net-booms corralling seasoned sea-drifted ship timber along the shoal channel.",
	},
	"DW_TealcoppiceCoppiceBoundaryPost": {
		"glb": "res://data/props/fleetborn_drownlands_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Tealcoppice Nickel-Bark Tally Post",
		"title": "Drownlands Tealcoppice Rotation & Nickel-Bark Marker",
		"lore": "Blue-green hyperaccumulating coppice standard hung with whalebone and stamped paktong discs marking seven-year smelter-ash coupe boundaries.",
	},
	"DW_UnshackledBrokenChainMarker": {
		"glb": "res://data/props/fleetborn_drownlands_trailside_kit.glb",
		"align": "plumb", "prompt": "Touch Sundered Paktong Hull-Link Cairn",
		"title": "Unshackled-Fleet Sundered Link & Whalebone Oath Cairn",
		"lore": "Sawn serpentinite and whale-rib memorial crowned by a sundered non-ferrous paktong chain link honouring arks cut free of mainland tribute.",
	},
	"DW_DoubleDarkTideGaugePillar": {
		"glb": "res://data/props/fleetborn_drownlands_trailside_kit.glb",
		"align": "plumb", "light": Color(0.38, 0.88, 0.96), "prompt": "Read Double-Dark Syzygy Tide Gauge",
		"title": "Nephrite-Inlaid Double-Dark Syzygy Tide-Gauge Pillar",
		"lore": "Stepped paktong datum rungs and frost-coral moon discs mark extreme Double-Dark drawdown and king-tide crests along the shoal.",
	},
	"FB_FarportQuarantineBoomBuoy": {
		"glb": "res://data/props/fleetborn_drownlands_trailside_kit.glb",
		"align": "slope", "light": Color(1.0, 0.64, 0.24), "prompt": "Inspect Signal-Patchwork Quarantine Boom",
		"title": "Fleet-Born Signal-Patchwork Quarantine & Truce Buoy",
		"lore": "Outrigger drift-teak float flying non-verbal dyed catechu quarantine pennants and paktong wind-chimes off treaty roadsteads.",
	},
	# --- Ring Sea, Port Mira, Noah's Regret, Throne Kipuka & Zeijani (14) ---
	"Zeijani_BismuthThundereggKivaShrine": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "plumb", "light": Color(0.76, 0.42, 1.0), "prompt": "Offer Copper Lamp Oil at Lamp-Mother Shrine",
		"title": "Zeijani Bismuth-Thunderegg Kiva Wayside Shrine",
		"lore": "Zero-ferrous stepped cream-and-red rheomorphic tuff niche cradling a split basalt geode of hopper bismuth crystals and purple alecap lamps.",
	},
	"Zeijani_LavaTubePoisonSallyMouth": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "slope", "light": Color(0.58, 0.92, 0.34), "prompt": "Check Bronze Fume-Grille & Obsidian Sally Spikes",
		"title": "Zeijani Concealed Lava-Tube Poison-Fume Sally Mouth",
		"lore": "Verdigris-bronze vent bars and flaked obsidian warning blades guard a hidden Dhelv lava-tube sally port rigged with sulfur-arsenic smoke pots.",
	},
	"Zeijani_GlowFungusWedgeWayPillar": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "plumb", "light": Color(0.32, 0.95, 0.88), "prompt": "Read Wedge-Stamped Tuff Way-Pillar",
		"title": "Zeijani Bioluminescent Glow-Fungus Wedge Way-Pillar",
		"lore": "Carved cream-tuff milestone crowned by a cast-bronze cage of living cyan cavern fungi guiding night caravans without open flame or iron.",
	},
	"Kautoa_SumbaMegalithicDolmenTomb": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "plumb", "prompt": "Pay Respects at Sumba Megalithic Dolmen",
		"title": "Kautoa Sumba Megalithic Table-Dolmen & Penji Stele",
		"lore": "Massive quarried coral-limestone cap-slab raised over four orthostats and crowned by a buffalo-horned ancestor penji stele.",
	},
	"Hikau_WhiteMoonMaraeAncestorPost": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "plumb", "prompt": "Touch Nacre White-Moon Marae Post",
		"title": "Hikau Carved Koa Marae Ancestor Post & Nacre Moon-Disc",
		"lore": "Sennit-bound koa pillar bearing a polished pearl-nacre full-moon disc that catches starlight for returning outrigger navigators.",
	},
	"Kautoa_SolarSaltPanAndGlasswortKiln": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "plumb", "light": Color(1.0, 0.56, 0.22), "prompt": "Inspect Terraced Brine Pans & Soda-Ash Kiln",
		"title": "Kautoa Terraced Solar Salt-Pan & Glasswort Ash Kiln",
		"lore": "Coral-rimmed tide evaporation beds paired with a conical clay kiln burning coastal glasswort into flux-soda and salt bricks.",
	},
	"Islander_NacrePearlLagoonMarker": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "slope", "light": Color(0.42, 0.94, 0.90), "prompt": "Sight Lagoon Pearl-Bed Tripod Marker",
		"title": "Ring-Isles Bamboo Tripod & Nacre Shell Lagoon Marker",
		"lore": "Lashed giant-bamboo tripod hung with gleaming pearl-oyster valves and a reef-glow shell lantern marking hereditary diving shoals.",
	},
	"PortMira_FiftyKmTruceBoundaryBuoy": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "slope", "light": Color(1.0, 0.74, 0.30), "prompt": "Read 50-km Truce Sea-Boundary Buoy",
		"title": "Port Mira Cupronickel 50-km Truce Bell-Buoy",
		"lore": "Blue-banded Ancient cupronickel float and harbour-brass bell cage; firing a broadside inside this datum forfeits hull and cargo at Port Mira.",
	},
	"Hookfleet_CutSubmarineConningWatchpost": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "plumb", "prompt": "Climb Salvaged Submarine Conning Watchpost",
		"title": "Hookfleet Cut-Submarine Fairwater Sail & Periscope Watchpost",
		"lore": "A pre-Cataclysm pressure-hull sail bolted to coral masonry, fitted with brass harbour-glass portholes and a trainable optical periscope.",
	},
	"Hykkousoi_GrownNacreTideShrine": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "plumb", "light": Color(0.48, 0.92, 0.96), "prompt": "Dip Hand in Grown-Nacre Tide Basin",
		"title": "Hykkousoi Ys-Lineage Grown Shell-Nacre Tide Shrine",
		"lore": "Living fluted shell-nacre ribs cultivated from old Ys seed-stock arch over a glowing tidal font tended by gill-lined Hookfleet pilots.",
	},
	"Throne_DeadAirCanaryWarningCairn": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "slope", "light": Color(1.0, 0.68, 0.20), "prompt": "Check High & Knee-Height Dead-Air Lantern Cages",
		"title": "Throne Kipuka Dead-Air CO2 Sump Warning Cairn",
		"lore": "Paired high and knee-low bamboo flame-and-canary cages hung over sulfur-stained basalt; if the lower lamp gutters, invisible volcanic CO2 fills the hollow.",
	},
	"NoahsRegret_HookedSunPrizeCacheCove": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "slope", "prompt": "Inspect Hooked-Sun Prize Cache & Grog Casks",
		"title": "Noah's Regret Hooked-Sun Corsair Prize Cache",
		"lore": "Iron-strapped prize chest and coopered grog puncheon staked beneath a Gold-on-Black Hooked-Sun jack on a sheltered careenage shelf.",
	},
	"BoilingBay_ScreamerDeadDropAltar": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "plumb", "light": Color(0.95, 0.82, 0.24), "prompt": "Inspect Contraband Lockbox & Sulfur Cresset",
		"title": "Boiling Bay Screamer-Skull Contraband Dead-Drop Altar",
		"lore": "Sulfur-rimmed basalt block flanked by bleached skull standards where smugglers swap ciphered prize-manifests outside Port Mira's truce.",
	},
	"Corsair_FalseLanternWreckerCrag": {
		"glb": "res://data/props/world/ringsea_throne_trailside_kit.glb",
		"align": "slope", "light": Color(1.0, 0.62, 0.18), "prompt": "Examine Cantilevered Decoy Storm-Lantern",
		"title": "Corsair Broken-Bowsprit False-Lantern Wrecker Crag",
		"lore": "A tarred bowsprit sparlashed to coastal basalt dangles a hooded sulfur decoy lamp to mimic safe anchorage lights on foul nights.",
	},
	# --- Visionary Order of the Needle / Seers (3 — STRICT 0% FERROUS IRON) & Court of the Amber Seal (1) ---
	"Seer_ExtraplanarAnomalyMonolith": {
		"glb": "res://data/props/world/seers_amber_trailside_kit.glb",
		"align": "plumb", "light": Color(0.38, 0.94, 0.90), "prompt": "Inspect Phase-Ward Anomaly Monolith",
		"title": "Seer Extraplanar Phase-Anomaly Monolith",
		"lore": "A tilted dark-basalt stele collared in nephrite and floating bismuth rings that dampens extraplanar phase shear along the boundary ridge.",
	},
	"Seer_CompassHillsFluxCairn": {
		"glb": "res://data/props/world/seers_amber_trailside_kit.glb",
		"align": "slope", "prompt": "Check Non-Ferrous Flux Declination Cairn",
		"title": "Compass Hills Zero-Iron Flux Declination Cairn",
		"lore": "Dry-stacked slate topped with a bronze-and-nephrite needle prism; caravans check their lodestone drift here before entering the Needle marches.",
	},
	"Seer_WayfinderPlumbBench": {
		"glb": "res://data/props/world/seers_amber_trailside_kit.glb",
		"align": "plumb", "prompt": "Sight Bismuth Wayfinder Plumb Bench",
		"title": "Seer Wayfinder Bismuth Plumb & Declination Bench",
		"lore": "A nephrite-slab wayside rest beneath a bronze plumb arch where traveling Visionaries recalibrate hand plumbs and declination scrolls.",
	},
	"AmberSeal_CustomsLienPlaque": {
		"glb": "res://data/props/world/seers_amber_trailside_kit.glb",
		"align": "plumb", "light": Color(0.92, 0.62, 0.16), "prompt": "Inspect Amber Seal Customs Lien Plaque",
		"title": "Court of the Amber Seal Paktong Customs Lien Plaque",
		"lore": "A fluted paktong-and-nephrite boundary post stamped with the hexagonal honey-amber chancery seal marking bonded escrow jurisdiction.",
	},
	# --- Wave #5: The Iron Republic (4) ---
	"Rep_StolbtsyPitchedShrinePost": {
		"glb": "res://data/props/world/iron_republic_trailside_kit.glb",
		"align": "plumb", "light": Color(1.0, 0.78, 0.42), "prompt": "Inspect Carpathian Rozetka Wayside Post",
		"title": "Iron Republic Stolbtsy Rozetka Wayside Lantern Post",
		"lore": "Carved Carpathian six-petal rozetka compass-rosettes and a Zsolnay teal-glazed shingle hood shelter a burnished Stahlborn brass road lamp.",
	},
	"Rep_CantonTriskelionMilestone": {
		"glb": "res://data/props/world/iron_republic_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Canton Triskelion Milestone",
		"title": "Iron Republic Three-Arm Sword Triskelion Milestone",
		"lore": "Dressed Alpine granite obelisk bearing the cast-bronze three-arm sword triskelion of the Republic Cantons and league graduations toward Roketstad.",
	},
	"Rep_SnouBrukSluiceGaugePost": {
		"glb": "res://data/props/world/iron_republic_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Hydro-Penstock Sluice Gauge",
		"title": "Snou-Bruk Riveted Penstock Pressure & Headwater Gauge",
		"lore": "Riveted steel standpipe and Zsolnay-collared brass vernier dial monitoring Alpine glacial headwater pressure feeding the Snou-Bruk Pelton turbines.",
	},
	"Rep_LippEmbargoWarningStele": {
		"glb": "res://data/props/world/iron_republic_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Lipp Embargo Customs Stele",
		"title": "Lipp Quiet-Copy & Relic Embargo Checkpoint Stele",
		"lore": "Falu-red timber and riveted iron notice post hung with lead-stamped triskelion embargo seals — unlicensed Footfall wafers forfeit at the Ting.",
	},
	# --- Wave #6: Ruins & Dungeon Exploration (6) ---
	"Ruin_AncientDoorSealed": {
		"glb": "res://data/props/world/ruins_delve_setpieces_kit.glb",
		"align": "plumb", "prompt": "Inspect Historian-Sealed Bulkhead (SEC-04)",
		"title": "Quarantined Pre-Cataclysm Blast Bulkhead (SEC-04)",
		"lore": "Seamed white-alloy bulkhead stenciled SEC-04, crossed with saffron Order of Historians quarantine ribbons and stamped sheet-lead containment bulls.",
	},
	"Ruin_AncientDoorJammed": {
		"glb": "res://data/props/world/ruins_delve_setpieces_kit.glb",
		"align": "plumb", "prompt": "Peer Through Jacked Bulkhead Gap",
		"title": "Pried Pre-Cataclysm Blast Bulkhead & Delver Shore",
		"lore": "Parted alloy blast leaves held open by a buckled steel screw-jack and heavy timber shore; cold stale air drafts up from the flooded sub-levels.",
	},
	"Ruin_AncientDoorPoweredCyan": {
		"glb": "res://data/props/world/ruins_delve_setpieces_kit.glb",
		"align": "plumb", "light": Color(0.32, 0.92, 1.0), "prompt": "Inspect Live RC-1 Bulkhead Socket",
		"title": "Powered Ancient Bulkhead & Active RC-1 Cell Socket",
		"lore": "Intact pre-Cataclysm corridor bulkhead humming softly under live cyan luminary strips as a seated RC-1 voltaic cell energizes its locking bus.",
	},
	"Ruin_TrapPressurePlateDartWall": {
		"glb": "res://data/props/world/ruins_delve_setpieces_kit.glb",
		"align": "plumb", "prompt": "Sound Sunken Flagstone & Dart Slits",
		"title": "Ruin Sunken Pressure Flagstone & Ten-Slit Dart Wall",
		"lore": "A bronze-shimmed floor slab sits three millimetres proud before ten Counterweight dart-apertures — ochre delver chalk marks the safe skirting ledge.",
	},
	"Ruin_TrapDormantAutoTurret": {
		"glb": "res://data/props/world/ruins_delve_setpieces_kit.glb",
		"align": "plumb", "prompt": "Inspect Dormant Pre-Cataclysm Sentry Pod",
		"title": "Dormant White-Alloy Rotary Auto-Turret Pod",
		"lore": "Low-profile white-alloy and dark-titanium defense gimbal with a crazed amber sensor lens; its capacitor bus still clicks in damp weather.",
	},
	"Ruin_TiguantinHalfBuriedMegalith": {
		"glb": "res://data/props/world/ruins_delve_setpieces_kit.glb",
		"align": "slope", "prompt": "Examine Saffron-Staked Megalith Lintel",
		"title": "Half-Buried Tiguantin Stepped Andesite Trilithon",
		"lore": "Cyclopean stepped andesite lintel tilted in mossy scree, gridded with saffron Order of Historians survey cords and a brass plumb-bob.",
	},
	# --- Wave #7: Pilgrimages & Diplomacy (6) ---
	"Pilgrim_WaysideCisternRestShelter": {
		"glb": "res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb",
		"align": "plumb", "prompt": "Draw Cool Cistern Water & Rest",
		"title": "Pilgrim Wayside Sabil Cistern & Shaded Porch",
		"lore": "Endowed stone cistern hung withchained bronze drinking ladles where foot-pilgrims refill lacquered gourds along the sacred circuit.",
	},
	"Pilgrim_XanaduCircuitChortenPillar": {
		"glb": "res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb",
		"align": "plumb", "prompt": "Circumambulate Broken-Wheel Chorten",
		"title": "Whitewashed Broken-Wheel Circuit Chorten",
		"lore": "Stepped limewashed stupa crowned with gilt parasols, marigold garlands, and an eight-spoke Broken-Wheel relief.",
	},
	"Pilgrim_SafeConductTollPost": {
		"glb": "res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb",
		"align": "plumb", "prompt": "Verify Safe-Conduct Shrine Icons",
		"title": "Five-Faith Pilgrim Safe-Conduct Checkpoint Post",
		"lore": "Carved cedar and brass boundary post displaying emblem shields of recognized pilgrim cohorts exempt from war-toll seizure.",
	},
	"Pilgrim_FestivalBannerPavilion": {
		"glb": "res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Truce-Festival Offering Pavilion",
		"title": "Polychrome Silk Festival Canopy & Prasad Table",
		"lore": "Four-post silk pavilion draped in marigold swags and prayer scarves where truce-feast flatbreads and butter lamps are laid out.",
	},
	"Diplomacy_TierB_FondacoLimitStele": {
		"glb": "res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Fondaco Treaty-Quarter Boundary",
		"title": "Tier-B Merchant Fondaco Extraterritorial Limit Stele",
		"lore": "Carved stone boundary obelisk marking the curfew perimeter of a bonded foreign merchant quarter under witnessed consular charter.",
	},
	"Diplomacy_EnvoyParleyCampRing": {
		"glb": "res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb",
		"align": "plumb", "prompt": "Enter Neutral Envoy Parley Ring",
		"title": "Protecting-Power Neutral Envoy Parley Ring",
		"lore": "Four dressed stone seats round a cold truce hearth beneath a split saffron-and-white protecting-power lance where envoys meet unarmed.",
	},
	# --- Wave #8: War & War Camps (6) ---
	"WarCamp_CastraPalisadeAndGate": {
		"glb": "res://data/props/world/war_camps_fortification_kit.glb",
		"align": "plumb", "light": Color(1.0, 0.56, 0.20), "prompt": "Inspect Marching-Camp Vallum & Clavicula Gate",
		"title": "Fortified Marching-Camp Palisade & Clavicula Watch-Gate",
		"lore": "Sharpened legionary vallum stakes entrenched atop a ditch-and-earth berm beside an iron-strapped double gate and watch cresset.",
	},
	"WarCamp_GabionArtilleryRedoubt": {
		"glb": "res://data/props/world/war_camps_fortification_kit.glb",
		"align": "slope", "prompt": "Inspect Wicker-Gabion Gun Redoubt",
		"title": "Earth-Packed Wicker Gabion & Fascine Artillery Redoubt",
		"lore": "Sapper-woven wicker cylinders rammed full of earth and braced with choked brushwood fascines to absorb counter-battery roundshot.",
	},
	"WarCamp_ChevauxAndMantletLine": {
		"glb": "res://data/props/world/war_camps_fortification_kit.glb",
		"align": "slope", "prompt": "Inspect Chevaux-de-Frise & Wheeled Mantlet",
		"title": "Anti-Cavalry Chevaux-de-Frise & Sapper Mantlet Line",
		"lore": "Iron-shod timber spikes paired with a sloped oak wheeled mantlet shielding crossbowmen and sappers advancing on the ditch.",
	},
	"WarCamp_WheeledFieldBattery": {
		"glb": "res://data/props/world/war_camps_fortification_kit.glb",
		"align": "slope", "prompt": "Inspect Cast-Bronze Field Culverin",
		"title": "Emplaced Cast-Bronze Field Culverin & Carriage",
		"lore": "Long-chased cast-bronze field piece mounted on iron-tyred oak trails with elevation quoin ready to sweep the approach.",
	},
	"WarCamp_RoofedBatteringRam": {
		"glb": "res://data/props/world/war_camps_fortification_kit.glb",
		"align": "plumb", "prompt": "Inspect Wet-Hide Siege Tortoise & Ram",
		"title": "Wet-Hide Armoured Siege Penthouse & Bronze Ram",
		"lore": "Wheeled oak frame clad in vinegar-soaked hides to shed fire-pots while a chain-slung beam drives its cast-bronze ram-head against gates.",
	},
	"WarCamp_CounterweightTrebuchet": {
		"glb": "res://data/props/world/war_camps_fortification_kit.glb",
		"align": "plumb", "prompt": "Inspect Framed Counterweight Siege Engine",
		"title": "Timber-Framed Counterweight Trebuchet & Ballast Box",
		"lore": "Twin braced oak A-frames carry a stone-ballasted caisson and long tapered throwing spar capable of lobbing masonry shot over curtain walls.",
	},
	# --- Wave #3: Iziz & Vassals (6) ---
	"Iziz_ImperialSunOrbMilestone": {
		"glb": "res://data/props/world/iziz_vassals_trailside_kit.glb",
		"align": "plumb", "light": Color(1.00, 0.70, 0.30), "prompt": "Read Sun-Orb Milestone",
		"title": "Iziz Imperial Sun-Orb Milestone",
		"lore": "An orange-rendered post crowned with the gilt sun-orb counts the stages to Iziz in Imperial notches; couriers touch it for luck.",
	},
	"Marr_CistalEstuaryGaritaBeacon": {
		"glb": "res://data/props/world/iziz_vassals_trailside_kit.glb",
		"align": "plumb", "light": Color(1.00, 0.66, 0.26), "prompt": "Check Garita Beacon",
		"title": "Cistal Estuary Garita Beacon",
		"lore": "A corbelled sentry-box on the estuary wall keeps an oil lamp burning to guide lighters over the Cistal bar at night.",
	},
	"Pylon_MonolithSalvageTitheBoundary": {
		"glb": "res://data/props/world/iziz_vassals_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Salvage Tithe Marker",
		"title": "Monolith Salvage Tithe Boundary",
		"lore": "White render over salvaged Ancient plate marks the line inside which every Monolith panel owes a tenth to Iziz.",
	},
	"Talia_SunAndGiantPassArchShrine": {
		"glb": "res://data/props/world/iziz_vassals_trailside_kit.glb",
		"align": "plumb", "prompt": "Pay Respects at Pass Arch",
		"title": "Sun-and-Giant Pass Arch Shrine",
		"lore": "A small arched shrine where caravans leaving Talia leave a coin for the sun and a loaf for the giants of the pass.",
	},
	"Dilihan_AidolRepublicContrabandPost": {
		"glb": "res://data/props/world/iziz_vassals_trailside_kit.glb",
		"align": "plumb", "light": Color(0.95, 0.80, 0.30), "prompt": "Inspect Contraband Post",
		"title": "Aidol Republic Contraband Post",
		"lore": "A barred customs post where the Aidol Republic's inspectors seize poppy ampoules and unlicensed quiet-copy guns.",
	},
	"Shell_SteampitsSulfurPeonWarningPost": {
		"glb": "res://data/props/world/iziz_vassals_trailside_kit.glb",
		"align": "slope", "light": Color(1.00, 0.62, 0.18), "prompt": "Heed Sulfur Warning Post",
		"title": "Steampits Sulfur Peon Warning Post",
		"lore": "A yellow-banded post with a hanging gong warns convoy peons off the crust where the steampits can break through.",
	},
	# --- Wave #4: Hykkousoi & Scyvoi (7) ---
	"Hykkousoi_RoadsideGillMistFountain": {
		"glb": "res://data/props/world/hykkousoi_scyvoi_trailside_kit.glb",
		"align": "plumb", "light": Color(0.45, 0.90, 0.95), "prompt": "Breathe at Gill-Mist Fountain",
		"title": "Roadside Gill-Mist Fountain",
		"lore": "A bronze fountain throws a fine brine mist so gilled travellers can wet their gills on the dusty road between Ys and Kallipolis.",
	},
	"Trigon_KarstPoljeBoundaryHerm": {
		"glb": "res://data/props/world/hykkousoi_scyvoi_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Polje Boundary Herm",
		"title": "Trigon Karst Polje Boundary Herm",
		"lore": "A pillar herm with a bearded head marks where one family's red-earth polje ends; moving it is a crime before the tide-court.",
	},
	"Pontus_SulfurStraitPharosCairn": {
		"glb": "res://data/props/world/hykkousoi_scyvoi_trailside_kit.glb",
		"align": "plumb", "light": Color(1.00, 0.68, 0.24), "prompt": "Check Pharos Cairn",
		"title": "Pontus Sulfur Strait Pharos Cairn",
		"lore": "A drystone cairn with a lamp cage guides ships through the sulfur-stained Pontus strait away from the fumarole shoals.",
	},
	"Scyvoi_KopjeTamgaBoundaryBoulder": {
		"glb": "res://data/props/world/hykkousoi_scyvoi_trailside_kit.glb",
		"align": "slope", "prompt": "Read Tamga Boulder",
		"title": "Kopje Tamga Boundary Boulder",
		"lore": "A granite boulder cut with clan tamgas marks the grazing a Scyvoi clan claims; the newest tamga is the one that counts.",
	},
	"Scyvoi_KilnFireBreakAndAshPost": {
		"glb": "res://data/props/world/hykkousoi_scyvoi_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Fire-Break Post",
		"title": "Kiln Fire-Break & Ash Post",
		"lore": "A blackened post stands where the herders burn a fire-break round the kilns each dry season; ash marks show the last burn.",
	},
	"Scyvoi_FortEbonScrapTrophyCairn": {
		"glb": "res://data/props/world/hykkousoi_scyvoi_trailside_kit.glb",
		"align": "slope", "prompt": "Inspect Scrap Trophy Cairn",
		"title": "Fort Ebon Scrap Trophy Cairn",
		"lore": "Rusted plate and gears from Fort Ebon's ruin are heaped into a trophy cairn, each piece taken by a rider in a dare.",
	},
	"Scyvoi_KraalSalamanderTetherAndSaltLick": {
		"glb": "res://data/props/world/hykkousoi_scyvoi_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Salamander Tether",
		"title": "Kraal Salamander Tether & Salt Lick",
		"lore": "An iron-shod tether ring and a cracked salt lick where Scyvoi riders leave their fire salamanders to cool at noon.",
	},
	# --- Giants (Talovolci & Vrivolci) & Glaziers (9) ---
	"Talovolci_OghamSpiralStandingStone": {
		"glb": "res://data/props/world/giants_glaziers_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Ogham Standing Stone",
		"title": "Talovolci Ogham Spiral Standing Stone",
		"lore": "A giant's standing stone notched with ogham strokes along its edge and cut with sunwise bronze spirals, a tartan sash tied round it.",
	},
	"Talovolci_ClivobredosCisternAndTollStair": {
		"glb": "res://data/props/world/giants_glaziers_trailside_kit.glb",
		"align": "plumb", "prompt": "Drink at Cistern & Pay Toll",
		"title": "Clivobredos Cistern & Toll Stair",
		"lore": "A corbelled basalt cistern with a bronze boar spout beside giant-riser toll steps; the ogham tally post counts the toll.",
	},
	"Talovolci_GodthroneSacredBoundaryCairn": {
		"glb": "res://data/props/world/giants_glaziers_trailside_kit.glb",
		"align": "slope", "light": Color(1.00, 0.72, 0.36), "prompt": "Make Offering at Godthrone Cairn",
		"title": "Godthrone Sacred Boundary Cairn",
		"lore": "Quartz spires crown the cairn that marks the Godthrone's sacred ground; pilgrims leave amber in the offering bowl.",
	},
	"Vrivolci_FirstRiserBrokenFetterPillar": {
		"glb": "res://data/props/world/giants_glaziers_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Broken-Fetter Pillar",
		"title": "First Riser Broken-Fetter Pillar",
		"lore": "Basalt columns bound with Dalab slave chains struck open, crowned by parted manacles: where the first Free Giants rose.",
	},
	"Vrivolci_HollowWayRilleRefugeShelter": {
		"glb": "res://data/props/world/giants_glaziers_trailside_kit.glb",
		"align": "plumb", "light": Color(0.30, 0.95, 0.80), "prompt": "Rest in Rille Refuge",
		"title": "Hollow Way Rille Refuge Shelter",
		"lore": "A lava-tube shelter with a two-height bench so giants and their freed companions sit eye to eye; glow-mushrooms light it.",
	},
	"Vrivolci_ShumarBorderSaltpeterCache": {
		"glb": "res://data/props/world/giants_glaziers_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Saltpeter Cache",
		"title": "Shumar Border Saltpeter Cache",
		"lore": "Tin-hooped saltpeter casks and a grapnel rack under a tarred canopy, held against walker columns from the Shumar border.",
	},
	"Laitwal_StairFootFifthTreatyStele": {
		"glb": "res://data/props/world/giants_glaziers_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Fifth Treaty Stele",
		"title": "Stair Foot Fifth Treaty Stele",
		"lore": "A gilt cholet stele in a salvaged tunnel-ring arch records the treaty of the Fifth between the Glaziers and the Stair.",
	},
	"Laitwal_NeverComingTrainTimetableShrine": {
		"glb": "res://data/props/world/giants_glaziers_trailside_kit.glb",
		"align": "plumb", "light": Color(0.60, 0.85, 1.00), "prompt": "Light Lamp at Timetable Shrine",
		"title": "Never-Coming Train Timetable Shrine",
		"lore": "A whitewashed altar wall keeps the Ancients' train timetable; moonglass lamp-code roundels are lit for the train that never comes.",
	},
	"OpalValley_SinterTarnMusselAndLotusPier": {
		"glb": "res://data/props/world/giants_glaziers_trailside_kit.glb",
		"align": "plumb", "light": Color(0.55, 0.90, 1.00), "prompt": "Inspect Mussel & Lotus Pier",
		"title": "Opal Valley Sinter Tarn Pier",
		"lore": "A birch pile pier over a sinter tarn hung with opal-mussel creels, opal water-lotus bowls and a moonglass beacon post.",
	},
	# --- South Rim (Warden & Kraghoul) & Extraplanar (12) ---
	"Warden_BenchLipOctagonWayshrine": {
		"glb": "res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
		"align": "plumb", "prompt": "Pay Respects at Octagon Wayshrine",
		"title": "Bench Lip Octagon Wayshrine",
		"lore": "An eight-sided ochre-roofed shrine on the bench lip where cliff porters set down their loads to pray before the climb.",
	},
	"Warden_LizardmanRaidHornLookout": {
		"glb": "res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
		"align": "plumb", "light": Color(1.00, 0.58, 0.20), "prompt": "Watch from Raid-Horn Lookout",
		"title": "Lizardman Raid-Horn Lookout",
		"lore": "A stilted lookout with a signal horn and brazier watches the jungle below the rim for Lizardman raiding parties.",
	},
	"Warden_HallOfHeroesCivicBierCairn": {
		"glb": "res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
		"align": "plumb", "prompt": "Honour Bier Cairn",
		"title": "Hall of Heroes Civic Bier Cairn",
		"lore": "A stone bier under a cairn where the Warden lay out their fallen for a night before the cliff burial.",
	},
	"Warden_SpireLedgeTungangBarterPost": {
		"glb": "res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
		"align": "plumb", "prompt": "Trade at Barter Post",
		"title": "Spire Ledge Tungang Barter Post",
		"lore": "A roofed post on the spire ledge where Warden and Tungang traders swap mist-tea and saffron for tin and moonglass.",
	},
	"Kraghoul_ObsidianAndCarapaceSaddleBarricade": {
		"glb": "res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
		"align": "slope", "prompt": "Inspect Saddle Barricade",
		"title": "Obsidian & Carapace Saddle Barricade",
		"lore": "A barricade of obsidian-studded timber and great carapace plates blocks the saddle path into Kraghoul country.",
	},
	"Sunstep_MelinbruOrchardAndDroverTrough": {
		"glb": "res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
		"align": "plumb", "prompt": "Water Beasts at Drover Trough",
		"title": "Sunstep Melinbru Orchard & Drover Trough",
		"lore": "A stone trough at the edge of the melon orchard where drovers water their beasts and buy a gourd of melinbru.",
	},
	"Anom_StandaloneFieldPortalDoor": {
		"glb": "res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
		"align": "plumb", "light": Color(0.40, 0.90, 1.00), "prompt": "Approach Field Portal Door",
		"title": "Standalone Field Portal Door",
		"lore": "A door frame standing alone in an open field; through it the grass is a different season.",
	},
	"Anom_StilledGroundFrozenCascadeShrine": {
		"glb": "res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
		"align": "slope", "light": Color(0.55, 0.85, 1.00), "prompt": "Inspect Frozen Cascade",
		"title": "Stilled Ground Frozen Cascade Shrine",
		"lore": "A cascade stopped mid-fall at the edge of the Stilled Ground; offerings left inside its spray never decay.",
	},
	"Anom_ThePressPancakedColumnAndPlumb": {
		"glb": "res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Pancaked Column",
		"title": "The Press Pancaked Column & Plumb",
		"lore": "A column crushed flat into its own base beside a plumb line that hangs at an angle: a marker of the Press.",
	},
	"Anom_BrokenCountryEscherStairFragment": {
		"glb": "res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
		"align": "plumb", "prompt": "Climb Escher Stair Fragment",
		"title": "Broken Country Escher Stair Fragment",
		"lore": "A stair fragment that climbs back to where it started; surveyors use it to show where the Broken Country begins.",
	},
	"Extraplanar_OphanimBrassEyedMonolith": {
		"glb": "res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
		"align": "plumb", "light": Color(0.95, 0.80, 0.40), "prompt": "Inspect Brass-Eyed Monolith",
		"title": "Ophanim Brass-Eyed Monolith",
		"lore": "A brass-banded monolith set with enamel eyes that seem to follow passers-by.",
	},
	"Ley_WaystoneCalibrationCairn": {
		"glb": "res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
		"align": "plumb", "light": Color(0.45, 0.95, 0.85), "prompt": "Calibrate at Ley Waystone",
		"title": "Ley Waystone Calibration Cairn",
		"lore": "A cairn round a hollow waystone; a struck tuning fork held to it hums true only on a ley chord.",
	},
	# --- Outlaw bands: one trailside kit a band, 4 roots each (toll, ambush, aftermath, mark) (56) ---
	# Built by `tools/build_outlaw_trailside_kits.py` (PLAN-BANDIT-OUTFITS-AND-PROPS 3.3 item 2).
	# BF-04 Red-Chalk Reivers
	"BdtRv_ArrearsTollBoom": {
		"glb": "res://data/props/outlaws/bdt_rv_trailside_kit.glb", "band": "BF-04",
		"align": "plumb", "prompt": "Inspect Toll Boom", "title": "Reivers' Arrears Toll Boom",
		"lore": "A chain between two dry-stone cairn towers and a bronze steelyard: the arrears toll is a tenth, weighed, not grabbed. Paid bales get a red chalk stripe.",
	},
	"BdtRv_FelledHemlockAmbush": {
		"glb": "res://data/props/outlaws/bdt_rv_trailside_kit.glb", "band": "BF-04",
		"align": "slope", "prompt": "Inspect Felled Hemlock", "title": "Felled Hemlock under a Chalked Cairn",
		"lore": "A hemlock dropped across the gorge road below a chalk-marked lookout cairn; the horn on its stake calls the riders down.",
	},
	"BdtRv_TolledSilkTrainLeavings": {
		"glb": "res://data/props/outlaws/bdt_rv_trailside_kit.glb", "band": "BF-04",
		"align": "slope", "prompt": "Search Silk Bales", "title": "Tolled Silk Train's Leavings",
		"lore": "A dropped pack saddle and silk bales: the striped ones paid, the slashed one did not.",
	},
	"BdtRv_TurnedDiscArrearsStone": {
		"glb": "res://data/props/outlaws/bdt_rv_trailside_kit.glb", "band": "BF-04",
		"align": "plumb", "prompt": "Read Chalk Tally", "title": "Arrears Stone and Turned Disc",
		"lore": "Red raddle tallies in rows of ten, a red hand, and a clan disc laid face down: the Broken-Kin were here and the arrears are counted.",
	},
	# BF-05 Salt-Thirsters
	"BdtSth_WaterRansomDropCairn": {
		"glb": "res://data/props/outlaws/bdt_sth_trailside_kit.glb", "band": "BF-05",
		"align": "plumb", "prompt": "Leave Water Ransom", "title": "Drop Cairn of the Salt-Thirsters",
		"lore": "Off the highway a caravan leaves its water ransom here, jars and barrels by the cairn, and the Dust-Cloaks break off pursuit.",
	},
	"BdtSth_WagonWreckBarricade": {
		"glb": "res://data/props/outlaws/bdt_sth_trailside_kit.glb", "band": "BF-05",
		"align": "slope", "prompt": "Inspect Wagon-Wreck Barricade", "title": "Wagon-Wreck Barricade in the Wash",
		"lore": "Wrecked cart beds, sacks and palm fronds thrown across a dry wash; the raiders wait behind it for the salt carriers.",
	},
	"BdtSth_SlitSaltSackLeavings": {
		"glb": "res://data/props/outlaws/bdt_sth_trailside_kit.glb", "band": "BF-05",
		"align": "slope", "prompt": "Search Slit Sacks", "title": "Salt Carrier's Slit Sacks",
		"lore": "Water and grain were taken first; the salt was left spilled from slit sacks beside a line of empty skins.",
	},
	"BdtSth_CrackedWaterskinPole": {
		"glb": "res://data/props/outlaws/bdt_sth_trailside_kit.glb", "band": "BF-05",
		"align": "plumb", "prompt": "Inspect Cracked Waterskin", "title": "Dry-Tongue's Cracked Waterskin",
		"lore": "A cracked waterskin hung on a pole over a cairn: Dry-Tongue's mark, and his road.",
	},
	# BF-06 Glass-Eaters
	"BdtGe_RetortTributeCairn": {
		"glb": "res://data/props/outlaws/bdt_ge_trailside_kit.glb", "band": "BF-06",
		"align": "plumb", "prompt": "Leave Tribute", "title": "Cracked-Retort Tribute Cairn",
		"lore": "Stacked basalt drums under a pole crowned with a cracked glass retort; cullet glitters where tribute was left.",
	},
	"BdtGe_FirePotBreastwork": {
		"glb": "res://data/props/outlaws/bdt_ge_trailside_kit.glb", "band": "BF-06",
		"align": "slope", "prompt": "Inspect Fire-Pot Rack", "title": "Naphtha Fire-Pot Breastwork",
		"lore": "A basalt breastwork coped with glass shards, a shelf of clay naphtha pots behind it and sulfur for the smoke.",
	},
	"BdtGe_BurntKeroseneTrain": {
		"glb": "res://data/props/outlaws/bdt_ge_trailside_kit.glb", "band": "BF-06",
		"align": "slope", "prompt": "Search Burnt Cart", "title": "Burnt Kerosene Train",
		"lore": "A Geomancer kerosene cart burnt where it stopped; broken jars and spilled sulfur are what the Naphtha-Breathers did not want.",
	},
	"BdtGe_CrackedRetortDaubStele": {
		"glb": "res://data/props/outlaws/bdt_ge_trailside_kit.glb", "band": "BF-06",
		"align": "plumb", "prompt": "Inspect Daubed Mark", "title": "Cracked-Retort Daub",
		"lore": "A black square, a slanted bar and a pale crack: the cracked-retort mark the Glass-Eaters daub by every door.",
	},
	# BF-07 Tin-Skulls
	"BdtTs_DeclarationPost": {
		"glb": "res://data/props/outlaws/bdt_ts_trailside_kit.glb", "band": "BF-07",
		"align": "plumb", "prompt": "Declare Cargo", "title": "Tin-Skull Declaration Post",
		"lore": "A serial board and a weighing beam on the trail: every cargo is declared and weighed before it may pass.",
	},
	"BdtTs_SandBedAmbushPit": {
		"glb": "res://data/props/outlaws/bdt_ts_trailside_kit.glb", "band": "BF-07",
		"align": "slope", "prompt": "Inspect Sand Bed", "title": "Sand-Bed Ambush Pit",
		"lore": "A Stalker-style pit under a hide-and-plate lid and a hand of sand; a trip rope runs to a stake.",
	},
	"BdtTs_StrippedCartLeavings": {
		"glb": "res://data/props/outlaws/bdt_ts_trailside_kit.glb", "band": "BF-07",
		"align": "slope", "prompt": "Search Stripped Cart", "title": "Stripped Caravan Cart",
		"lore": "A cart stripped to its axle, its wheels and plates taken; a wax pot lies tipped in the sand.",
	},
	"BdtTs_TinSkullTotem": {
		"glb": "res://data/props/outlaws/bdt_ts_trailside_kit.glb", "band": "BF-07",
		"align": "plumb", "prompt": "Inspect Scrap Totem", "title": "Tin-Skull Scrap Totem",
		"lore": "Riveted Stalker plates, a plated helm and dead cells on a rail post, with a stencilled serial plate.",
	},
	# BF-08 Fellgang bands
	"BdtFg_FirTokenPost": {
		"glb": "res://data/props/outlaws/bdt_fg_trailside_kit.glb", "band": "BF-08",
		"align": "plumb", "prompt": "Buy a Token", "title": "Fellgang Token Post",
		"lore": "A fir post with a crossbar hung with the bands' tokens, the Feather, the ivory ring and the horn tip; the toll goes in the plate box.",
	},
	"BdtFg_RockfallTripCrib": {
		"glb": "res://data/props/outlaws/bdt_fg_trailside_kit.glb", "band": "BF-08",
		"align": "slope", "prompt": "Inspect Rockfall Crib", "title": "Rockfall Trip Crib",
		"lore": "Boulders held behind a fir-pole crib above the ice road, a trip rope pegged at the roadside.",
	},
	"BdtFg_OverturnedIceSledge": {
		"glb": "res://data/props/outlaws/bdt_fg_trailside_kit.glb", "band": "BF-08",
		"align": "slope", "prompt": "Search Overturned Sledge", "title": "Taken Ice-Sledge",
		"lore": "An ice-sledge turned over and emptied; by the code the last beast was left, and its yoke with it.",
	},
	"BdtFg_FeatherTallyCairn": {
		"glb": "res://data/props/outlaws/bdt_fg_trailside_kit.glb", "band": "BF-08",
		"align": "plumb", "prompt": "Inspect Feather Cairn", "title": "Feather and Tally Cairn",
		"lore": "A red-ochre Feather notched with the year's tally, daubed again on a stone of the cairn: Wildcat's Pack holds this road.",
	},
	# BF-11 Black Ninth
	"BdtXb_SixthTallyPost": {
		"glb": "res://data/props/outlaws/bdt_xb_trailside_kit.glb", "band": "BF-11",
		"align": "plumb", "prompt": "Pay the Sixth", "title": "Tally Post of the Sixth",
		"lore": "A black post on basalt with nine notched juniper sticks and an iron pan: half the Sixth is paid here, and a black yak-hair strip goes on the lead beast.",
	},
	"BdtXb_CaltropRopeDrop": {
		"glb": "res://data/props/outlaws/bdt_xb_trailside_kit.glb", "band": "BF-11",
		"align": "slope", "prompt": "Inspect Rope Drop", "title": "Caltrops under a Rope Drop",
		"lore": "A rope down the rock, caltrops of stolen iron on the trail and a dung-smoke pot: a night raid out of the rime fog.",
	},
	"BdtXb_YakTrainLeavings": {
		"glb": "res://data/props/outlaws/bdt_xb_trailside_kit.glb", "band": "BF-11",
		"align": "slope", "prompt": "Search Pack Frames", "title": "Yak Train's Pack Frames",
		"lore": "Pack frames cut loose and tea bricks split on the ground; the iron and powder are gone.",
	},
	"BdtXb_InvertedBlackWheel": {
		"glb": "res://data/props/outlaws/bdt_xb_trailside_kit.glb", "band": "BF-11",
		"align": "plumb", "prompt": "Inspect Black Wheel", "title": "The Wheel Inverted and Blacked",
		"lore": "An eight-spoked wheel hung upside down from its own foot and blacked, with black flags: the sign of the Ninth.",
	},
	# BF-12 Dust-Devils
	"BdtDdv_HorsePicketRock": {
		"glb": "res://data/props/outlaws/bdt_ddv_trailside_kit.glb", "band": "BF-12",
		"align": "plumb", "prompt": "Leave a Horse", "title": "Horse Picket at the Painted Rock",
		"lore": "Leave a horse tied at the painted rock and the road is yours for a moon.",
	},
	"BdtDdv_TorBreastwork": {
		"glb": "res://data/props/outlaws/bdt_ddv_trailside_kit.glb", "band": "BF-12",
		"align": "slope", "prompt": "Inspect Breastwork", "title": "Breastwork between Two Tors",
		"lore": "A dry-stone breastwork between two granite tors with a brush loophole and a pole gate.",
	},
	"BdtDdv_CutHorseLine": {
		"glb": "res://data/props/outlaws/bdt_ddv_trailside_kit.glb", "band": "BF-12",
		"align": "slope", "prompt": "Search Horse Line", "title": "Cut Horse Line",
		"lore": "The picket line cut and the horses gone; a saddle and torn grain sacks are left. The taking avoids killing.",
	},
	"BdtDdv_HornsAndHandRock": {
		"glb": "res://data/props/outlaws/bdt_ddv_trailside_kit.glb", "band": "BF-12",
		"align": "plumb", "prompt": "Inspect Painted Rock", "title": "The Hand Rock",
		"lore": "Horns in red ochre over an open red hand: the Dust-Devils' sign on the tor.",
	},
	# BF-13 Goldclaws (bronze, bone, stone and hide only)
	"BdtLf_LacquerHideCache": {
		"glb": "res://data/props/outlaws/bdt_lf_trailside_kit.glb", "band": "BF-13",
		"align": "plumb", "prompt": "Inspect Hide Cache", "title": "Lacquered Hide Cache",
		"lore": "A basalt-lined pit under a lacquered hide lid and a bone stake with a bronze spiral. The Goldclaws take no toll: they take the whole load.",
	},
	"BdtLf_BoneRibBlind": {
		"glb": "res://data/props/outlaws/bdt_lf_trailside_kit.glb", "band": "BF-13",
		"align": "slope", "prompt": "Inspect Bone-Rib Blind", "title": "Bone-Rib Blind",
		"lore": "A hide blind over seven bone ribs by the ravine road, its flap tied down. Nothing burns.",
	},
	"BdtLf_WeighedTrainRemains": {
		"glb": "res://data/props/outlaws/bdt_lf_trailside_kit.glb", "band": "BF-13",
		"align": "slope", "prompt": "Search Remains", "title": "Weighed Train's Remains",
		"lore": "Slit panniers and an empty bar tray; seven stones laid in a row. The donkeys went to the larder.",
	},
	"BdtLf_FaceDownOracleBone": {
		"glb": "res://data/props/outlaws/bdt_lf_trailside_kit.glb", "band": "BF-13",
		"align": "plumb", "prompt": "Inspect Oracle Bones", "title": "The Face-Down Oracle Bone",
		"lore": "The train's weight scratched on one bone, a second bone left face down beside it: the only message the Goldclaws send.",
	},
	# BF-14 Ifrilen
	"BdtIfr_FrillTollPost": {
		"glb": "res://data/props/outlaws/bdt_ifr_trailside_kit.glb", "band": "BF-14",
		"align": "plumb", "prompt": "Pay the Frill Toll", "title": "Ifrilen Frill Toll Post",
		"lore": "A gilt-balled post hung with knotted red rags and a board of red scales, one for every caravan that paid.",
	},
	"BdtIfr_SunSailLieUp": {
		"glb": "res://data/props/outlaws/bdt_ifr_trailside_kit.glb", "band": "BF-14",
		"align": "slope", "prompt": "Inspect Sun-Sail", "title": "Day Lie-Up under a Crimson Sail",
		"lore": "The Red Frills ride by night and lie up by day under a crimson sun-sail, a signal mirror on its stake.",
	},
	"BdtIfr_LacTrainLeavings": {
		"glb": "res://data/props/outlaws/bdt_ifr_trailside_kit.glb", "band": "BF-14",
		"align": "slope", "prompt": "Search Pack Frame", "title": "Lac Train's Leavings",
		"lore": "A pack-lizard frame thrown down, kerosene tins and lac pots, and an egg basket emptied but for shell.",
	},
	"BdtIfr_RedScaleStake": {
		"glb": "res://data/props/outlaws/bdt_ifr_trailside_kit.glb", "band": "BF-14",
		"align": "plumb", "prompt": "Inspect Red Scale", "title": "Red Scale on a Frill Stake",
		"lore": "Crimson rags, a raised frill and a lacquered red scale tied to the stake: the Ifrilen's mark.",
	},
	# BF-16 Fourth Dynasty
	"BdtFdy_TitheTollDesk": {
		"glb": "res://data/props/outlaws/bdt_fdy_trailside_kit.glb", "band": "BF-16",
		"align": "plumb", "prompt": "Pay the Tithe of Torque", "title": "Tithe Desk of the Court of Torque",
		"lore": "A tenth in coin, with a stamped receipt; the Register of the Robbed sees that no caravan pays twice a season.",
	},
	"BdtFdy_FalseCheckpointBar": {
		"glb": "res://data/props/outlaws/bdt_fdy_trailside_kit.glb", "band": "BF-16",
		"align": "slope", "prompt": "Inspect Checkpoint Bar", "title": "Checkpoint Bar on the Bed Road",
		"lore": "Two pale-brick pillars and a striped bar across the dam-bed road, where the Gilt Bastards ask for papers.",
	},
	"BdtFdy_AuditedCaravanRemains": {
		"glb": "res://data/props/outlaws/bdt_fdy_trailside_kit.glb", "band": "BF-16",
		"align": "slope", "prompt": "Search Opened Chest", "title": "Audited Caravan's Remains",
		"lore": "A chest opened, its papers strewn and its seals cut; the coin balance is still on the ground.",
	},
	"BdtFdy_VerdigrisReceiptStele": {
		"glb": "res://data/props/outlaws/bdt_fdy_trailside_kit.glb", "band": "BF-16",
		"align": "plumb", "prompt": "Read Stamped Receipt", "title": "Verdigris Receipt Stele",
		"lore": "A green-glazed stele with a stamped receipt pinned to it: Lord Verdigris's paper banditry.",
	},
	# BF-17 the Halved
	"BdtKhv_ShadeCanopySpearPost": {
		"glb": "res://data/props/outlaws/bdt_khv_trailside_kit.glb", "band": "BF-17",
		"align": "plumb", "prompt": "Inspect Shade Canopy", "title": "Halved Shade-Canopy Spear Post",
		"lore": "A rain canopy turned to a shade on a single spear; a myrtle bunch hangs for those the Halved spare.",
	},
	"BdtKhv_PowderMinedNarrows": {
		"glb": "res://data/props/outlaws/bdt_khv_trailside_kit.glb", "band": "BF-17",
		"align": "slope", "prompt": "Inspect Powder Kegs", "title": "Powder-Mined Narrows",
		"lore": "Kegs of their own black powder buried in nitre rubble, a tarred fuse running to a stone.",
	},
	"BdtKhv_SalvageTrainLeavings": {
		"glb": "res://data/props/outlaws/bdt_khv_trailside_kit.glb", "band": "BF-17",
		"align": "slope", "prompt": "Search Salvage Cart", "title": "Salvage Train's Leavings",
		"lore": "A salvage cart down on one wheel, Ancient scrap and salt slabs spilled across the flat.",
	},
	"BdtKhv_HalvedFinialMark": {
		"glb": "res://data/props/outlaws/bdt_khv_trailside_kit.glb", "band": "BF-17",
		"align": "plumb", "prompt": "Inspect Halved Finial", "title": "The Halved Finial",
		"lore": "A twin-spear finial with one spear broken off, the head left at its foot: the mark of the Halved.",
	},
	# PF-02 Tei Lete
	"BdtKr_OfferingRaftMoonPost": {
		"glb": "res://data/props/outlaws/bdt_kr_trailside_kit.glb", "band": "PF-02",
		"align": "plumb", "prompt": "Leave the Share", "title": "Offering Raft and Moon Post",
		"lore": "A bamboo raft with a carved moon post, a basket and a jar waiting: a struck coaster leaves its share here.",
	},
	"BdtKr_HiddenLogBoom": {
		"glb": "res://data/props/outlaws/bdt_kr_trailside_kit.glb", "band": "PF-02",
		"align": "slope", "prompt": "Inspect Log Boom", "title": "Log Boom with a Hidden Gap",
		"lore": "Logs lashed across the creek mouth with one gap only the Red Tails know.",
	},
	"BdtKr_StruckCoasterWreck": {
		"glb": "res://data/props/outlaws/bdt_kr_trailside_kit.glb", "band": "PF-02",
		"align": "slope", "prompt": "Search Holed Hull", "title": "Struck Coaster's Hull",
		"lore": "A holed coaster hull on the shore, spice and cloth spilled; the iron tools were the prize.",
	},
	"BdtKr_WhiteMoonJack": {
		"glb": "res://data/props/outlaws/bdt_kr_trailside_kit.glb", "band": "PF-02",
		"align": "plumb", "prompt": "Inspect White Moon Jack", "title": "The White Moon Jack",
		"lore": "The White Moon with a red tail under it on teal, and a white moon shell on its post.",
	},
	# PF-07 Lake Reavers
	"BdtLr_WardDiscSkerryPost": {
		"glb": "res://data/props/outlaws/bdt_lr_trailside_kit.glb", "band": "PF-07",
		"align": "plumb", "prompt": "Inspect Ward Discs", "title": "Ward-Disc Post on a Skerry",
		"lore": "A barge flying the season's ward-disc passes; any other pays the oar-tenth. A skin of fresh water hangs for any castaway.",
	},
	"BdtLr_SunkLyeSkiff": {
		"glb": "res://data/props/outlaws/bdt_lr_trailside_kit.glb", "band": "PF-07",
		"align": "slope", "prompt": "Inspect Sunk Skiff", "title": "Sunk Skiff in the Soda Mud",
		"lore": "A tarred skiff sunk in the shallows with its oars across it, roped to a stake, ready to be raised.",
	},
	"BdtLr_RobbedBargeBow": {
		"glb": "res://data/props/outlaws/bdt_lr_trailside_kit.glb", "band": "PF-07",
		"align": "slope", "prompt": "Search Broken Bow", "title": "Robbed Barge's Bow",
		"lore": "A barge's broken bow on the soda flat, crates thrown out and its iron fittings eaten by the lye.",
	},
	"BdtLr_FirOverOarBanner": {
		"glb": "res://data/props/outlaws/bdt_lr_trailside_kit.glb", "band": "PF-07",
		"align": "plumb", "prompt": "Inspect Banner", "title": "White Fir over a Bronze Oar",
		"lore": "The Lye-Hands' flag, a white fir over a bronze oar on lye-grey, beside a drowning stone with a bronze ring.",
	},
	# PF-08 Bargewreckers
	"BdtBw_LakesShareCairn": {
		"glb": "res://data/props/outlaws/bdt_bw_trailside_kit.glb", "band": "PF-08",
		"align": "plumb", "prompt": "Inspect Share Cairn", "title": "The Lake's Share Cairn",
		"lore": "No flag, no toll. Buyers leave payment at the jetty cairn, under a basket of salt fish.",
	},
	"BdtBw_FalseChannelTells": {
		"glb": "res://data/props/outlaws/bdt_bw_trailside_kit.glb", "band": "PF-08",
		"align": "slope", "prompt": "Inspect Rag Poles", "title": "False-Channel Tells",
		"lore": "Rag-tied poles in the reeds tell a barge's pilot the wrong channel; a sunk boat's bow shows at dusk.",
	},
	"BdtBw_BargeBreakyard": {
		"glb": "res://data/props/outlaws/bdt_bw_trailside_kit.glb", "band": "PF-08",
		"align": "slope", "prompt": "Inspect Breakyard", "title": "Barge Breakyard",
		"lore": "A taken barge broken up before dawn by the capstan; its alabaster hidden under salt fish.",
	},
	"BdtBw_OarAcrossHungNet": {
		"glb": "res://data/props/outlaws/bdt_bw_trailside_kit.glb", "band": "PF-08",
		"align": "plumb", "prompt": "Inspect Oar and Net", "title": "Oar across a Hung Net",
		"lore": "An oar laid across a hung net: the sign of the Bargewreckers' Thing, and nothing else to say who was here.",
	},
}

static var _glb_root_cache: Dictionary = {}   # root_name -> Node3D prototype (with colliders converted)
static var _loaded_glbs: Dictionary = {}      # glb_path -> bool
static var _root_glb: Dictionary = {}         # root_name -> the kit that holds it (the last one listed, where two do)

var stream: KratorWorldStream = null
var spawned_entries: Array[Dictionary] = []


## every kit, whole (the galleries and tests; 39 kits, 400 MB of files). A place that stands one piece wants _need()
static func ensure_prototypes_loaded() -> void:
	_index_roots()
	for glb_path: String in KIT_GLBS:
		_load_kit(glb_path)


## which kit holds which root, from the files' own headers: nothing is built
static func _index_roots() -> void:
	if not _root_glb.is_empty():
		return
	for glb_path: String in KIT_GLBS:
		if not FileAccess.file_exists(glb_path) or KratorGalleryNav.is_lfs_pointer(glb_path):
			continue
		var f := FileAccess.open(glb_path, FileAccess.READ)
		if f == null or f.get_length() < 20:
			continue
		f.seek(12)
		var n := f.get_32()
		f.seek(20)
		var doc_v: Variant = JSON.parse_string(f.get_buffer(n).get_string_from_utf8())
		if not doc_v is Dictionary:
			continue
		var doc: Dictionary = doc_v
		var nodes: Array = doc.get("nodes", [])
		var scenes: Array = doc.get("scenes", [])
		if scenes.is_empty():
			continue
		for i_v: Variant in ((scenes[int(doc.get("scene", 0))] as Dictionary).get("nodes", []) as Array):
			_root_glb[String((nodes[int(i_v)] as Dictionary).get("name", "")).validate_node_name()] = glb_path


## the one kit a root is in, loaded the first time it is asked for: a camp's one cairn had all 39 loaded, on the main thread,
## and beside a big town on 16 GB the run died in an allocation (2026-12-24)
static func _need(root_name: String) -> bool:
	_index_roots()
	if _root_glb.has(root_name):
		_load_kit(_root_glb[root_name])
	return _glb_root_cache.has(root_name)


static func _load_kit(glb_path: String) -> void:
	if _loaded_glbs.has(glb_path):
		return
	if not FileAccess.file_exists(glb_path) or KratorGalleryNav.is_lfs_pointer(glb_path):
		return
	_loaded_glbs[glb_path] = true
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var abs_p := ProjectSettings.globalize_path(glb_path)
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(abs_p, st) != OK:
		return
	preload("res://krator/glb_tex_share.gd").share_file(st, abs_p)
	var scene_root := doc.generate_scene(st) as Node3D
	if scene_root == null:
		return
	var children_copy: Array[Node] = []
	for ch in scene_root.get_children():
		children_copy.append(ch)
	for ch: Node in children_copy:
		if ch is Node3D:
			scene_root.remove_child(ch)
			var proto := ch as Node3D
			var rname := String(proto.name)
			if str(_root_glb.get(rname, glb_path)) != glb_path:      # another kit's by that name is the one used
				proto.free()
				continue
			_convert_colliders_in_place(proto, rname)
			if _glb_root_cache.has(rname):
				var prev: Node = _glb_root_cache[rname]
				if is_instance_valid(prev):
					prev.free()
			_glb_root_cache[rname] = proto
	scene_root.free()


static func clear_prototype_cache() -> void:
	for k in _glb_root_cache.keys():
		var n: Node = _glb_root_cache[k]
		if is_instance_valid(n):
			n.free()
	_glb_root_cache.clear()
	_loaded_glbs.clear()


static func available_root_names() -> PackedStringArray:
	_index_roots()
	var out := PackedStringArray()
	for k: String in SETPIECE_SPECS.keys():
		if _root_glb.has(k):
			out.append(k)
	return out


static func has_root(root_name: String) -> bool:
	_index_roots()
	return _root_glb.has(root_name)


static func _convert_colliders_in_place(root: Node3D, root_key: String) -> int:
	var spec: Dictionary = SETPIECE_SPECS.get(root_key, {}) as Dictionary
	var rec_meta := {
		"id": root_key,
		"name": String(spec.get("title", root_key.replace("_", " "))),
		"key": root_key,
		"family": "Trailside Setpiece",
	}
	root.set_meta("krator_piece_record", rec_meta)
	var to_convert: Array[MeshInstance3D] = []
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var nm_low := mi.name.to_lower()
		if nm_low.ends_with("-convcolonly") or nm_low.contains("collider"):
			to_convert.append(mi)
		else:
			mi.set_meta("krator_piece_record", rec_meta)
	var converted := 0
	for mi: MeshInstance3D in to_convert:
		var shape := mi.mesh.create_convex_shape()
		var xf := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != root:
			if cur is Node3D:
				xf = (cur as Node3D).transform * xf
			cur = cur.get_parent()
		var sb := StaticBody3D.new()
		sb.name = (String(mi.name).replace("-convcolonly", "") + "_Body").validate_node_name()
		sb.transform = xf
		sb.set_meta("krator_piece_record", rec_meta)
		var cs := CollisionShape3D.new()
		cs.shape = shape
		sb.add_child(cs)
		root.add_child(sb)
		if mi.get_parent() != null:
			mi.get_parent().remove_child(mi)
		mi.free()
		converted += 1
	return converted


static func instantiate_setpiece(root_name: String) -> Node3D:
	if not _need(root_name):
		return null
	var proto: Node3D = _glb_root_cache[root_name]
	var inst := proto.duplicate() as Node3D
	var spec: Dictionary = SETPIECE_SPECS.get(root_name, {}) as Dictionary
	if spec.has("light"):
		var lc: Color = spec["light"] as Color
		var omni := OmniLight3D.new()
		omni.name = "SetpieceGlowLight"
		omni.light_color = lc
		omni.light_energy = 1.35
		omni.omni_range = 6.5
		omni.shadow_enabled = false
		omni.position = Vector3(0.0, 1.35, 0.0)
		inst.add_child(omni)
	return inst


# Resolves a `WFIX` (`wfix.gd`) fixture dictionary (`{id, kind, culture, role, shrineKey, ruin, ...}`) to the exact 3D root name.
static func resolve_wfix_root(fix: Dictionary, region_id: String = "") -> String:
	var explicit_root := String(fix.get("root_name", fix.get("setpiece", "")))
	if explicit_root != "" and SETPIECE_SPECS.has(explicit_root):
		return explicit_root

	var shrine_k := String(fix.get("shrineKey", "")).to_lower()
	if shrine_k == "split_horn_shrine":
		return "TwinsGodshearth_SplitHornAndSulfurSet"
	if shrine_k == "four_tongue_board" or shrine_k == "water_board":
		return "Catch_FourTongueWaterRationBoard"
	if shrine_k == "sabil_birka" or shrine_k == "sabil":
		return "Catch_DomedSabilAndBirka"
	if shrine_k == "two_horns_gate" or shrine_k == "expat_factor":
		return "Xanadu_ExpatFactorCompoundGate"
	if shrine_k == "tally_vault":
		return "Twins_HallOfTallyMarksVault"
	if shrine_k == "runner_bird_shrine":
		return "Coyote_RunnerBirdRoadfootShrine"
	if shrine_k == "phoenix_ash_altar":
		return "Coyote_PhoenixCliffAshAltar"
	if shrine_k == "trickster_shun_ring":
		return "Coyote_TrickstersHouseShunRing"

	var fid := String(fix.get("id", fix.get("stop_id", fix.get("site_id", "")))).to_lower()
	var kind := String(fix.get("kind", "")).to_lower()
	var culture := String(fix.get("culture", "")).to_lower()
	var role := String(fix.get("role", "")).to_lower()
	var reg := region_id.to_lower()

	# 1. Exact Catch, Bowl, Twins (Route A & Route B), East Abyss, and Coyote stop / site IDs
	if fid != "":
		if fid == "s2o8f4p123" or fid == "stair" or fid == "stair.bore":
			return "Catch_StairTheodigaBorePortal"
		if fid == "stair.guild" or fid == "stair.guildhouse":
			return "Catch_StairTwoHornsGuildhouse"
		if fid == "stair.divers" or fid == "stair.winch":
			return "Stair_TheodigaBoreDiversWinchCamp"
		if fid == "scatchkolli01" or fid == "kolli":
			return "Catch_KolliSharedWellBoundary"
		if fid == "scatcharfwai01" or fid == "arfwai":
			return "Catch_ArfwaiRegWellAndSablah"
		if fid == "scatchbitta01" or fid == "bitta":
			return "Catch_BittaAlkaliSoapWorks"
		if fid == "scatchlasso01" or fid == "lasso":
			return "Catch_LassoFreightTransferYard"
		if fid == "svhmyhf33w" or fid.contains("salt_al_ban") or fid.contains("salt-al-ban") or fid == "solta" or fid == "s0zgu7u6yb":
			return "Catch_SaltAlBanEvaporitePans"
		if fid == "sbabalhawa01" or fid == "godsgate.babalhawa" or fid.contains("babalhawa"):
			return "Catch_BabAlHawaVentSanctuary"
		if fid == "sttkxo9ndy" or fid.contains("white_gills") or fid.contains("white-gills") or fid.contains("gills"):
			return "WhiteGills_MonkSaltcupApron"
		if fid == "scyeauyek7" or fid == "parabola":
			return "Catch_ParabolaMusteringApron"
		if fid == "parabola.board" or fid == "parabola.highway":
			return "Parabola_AncientHighwayWaterBoard"
		if fid.contains("whitedragon"):
			return "Catch_WhiteDragonYardangShelterSlot"
		if fid.contains("yardang"):
			return "Catch_YardangStormShelterAndWreck"
		if fid.contains("ambush") or fid.contains("harpoon"):
			return "Catch_StalkerAmbushWreckAndHarpoonLine"
		if fid == "twins.sinter" or fid.contains("sinter-gate") or fid.contains("sinter_gate"):
			return "Twins_SinterGateTollCompound"
		if fid == "twins.kettle" or fid.contains("mud-kettle") or fid.contains("mud_kettle"):
			return "Twins_MudKettleLaundryHollow"
		if fid == "twins.brazier" or fid.contains("brazier"):
			return "Twins_BrazierSplitHornSanctuary"
		if fid == "twins.tarn" or fid.contains("brimstone"):
			return "Twins_BrimstoneTarnSulfurStage"
		if fid == "twins.lookout" or fid.contains("lookout"):
			return "Twins_CatchLookoutSpringTerraces"
		if fid == "twins.hall":
			return "Twins_HallOfTallyMarksVault"
		if fid == "twins.arch" or fid.contains("basalt_arch"):
			return "Twins_NorthBasaltArchMouth"
		if fid == "twins.cistern" or fid.contains("red_cistern") or fid.contains("red-cistern"):
			return "Twins_RedCisternAmbushCourt"
		if fid == "twins.choke" or fid.contains("choke"):
			return "Twins_ChokeGaugeAndValePortal"
		if fid == "twins.skylight" or fid.contains("skylight"):
			return "Twins_SkylightBreakdownLadder"
		if fid == "twins.threebreaths" or fid.contains("three_breaths") or fid.contains("three-breaths"):
			return "Twins_ThreeBreathsWindbreakBothy"
		if fid == "twins.needle" or fid.contains("needle"):
			return "Twins_GuidesNeedleRimeSlot"
		if fid == "twins.gallery" or fid.contains("rockfall"):
			return "Twins_RockfallTimberGallery"
		if fid == "twins.passing" or fid.contains("passing_bay"):
			return "Twins_CliffCutPassingBay"
		if fid == "rangers.last_cairn":
			return "Frontier_RangersLastCairnAndSillStones"
		if fid.begins_with("gate."):
			return "StalkerGate_KeptWayhouseAndTank"
		if fid.begins_with("tarn."):
			return "Godsgate_FourTongueRimeShrine"

	# 2. Canonical WFIX kinds & roles
	if kind == "tube-hall":
		return "Twins_HallOfTallyMarksCistern"
	if role == "choke-gauge":
		return "Twins_ChokeGaugeAndValePortal"
	if role == "passing-bay":
		return "Twins_CliffCutPassingBay"
	if role == "rockfall-gallery":
		return "Twins_RockfallTimberGallery"
	if role == "karez" or role == "qanat-shafts":
		return "Catch_KarezAirShaftLine"
	if role == "plankway" or role == "corduroy":
		return "Catch_SaltCrustTimberPlankway"
	if role == "manzil":
		return "Catch_WindBaffleManzilCourt"
	if role == "sabil":
		return "Catch_DomedSabilAndBirka"
	if role == "porter-rest":
		return "Verge_HairpinPorterRestShrine"
	if role == "funicular-wreck":
		return "Verge_RustedFunicularCarWreck"
	if role == "balsa-mooring" or role == "mud-hearth":
		return "ReedLake_PumaProwMooringAndMudHearth"
	if role == "wayfountain" or role == "shadirvan":
		return "Tabisti_TrencadisWayfountain"
	if role == "seed-burn-pit":
		return "Coyote_OutlandGateSeedBurnPit"
	if role == "egg-cache":
		return "Coyote_MarkedOstrichEggCache"
	if role == "wind-harp":
		return "SingingGjar_WindHarpPipes"
	if role == "mani-wall":
		return "Oidong_ZenGraniteTriadAndManiWall"
	if role == "warning-stele":
		return "Longsong_QuietVaultStele"
	if role == "gnomon":
		return "Jimjam_HanduBoundaryAndVeilGnomon"
	if role == "arena":
		return "Ardent_TolboothDuelingRing"
	if role == "corral":
		return "Dasri_BowlBeastBreakingCorral"
	if role == "waystation" or (kind == "waystation-oasis" and reg.contains("stalker")):
		return "StalkerGate_KeptWayhouseAndTank"
	if bool(fix.get("ruin", false)) and (reg.contains("stalker") or reg.contains("catch")):
		return "SEWall_CopperVeinFrozenStalker"

	# 3. Cultural & regional routing (strictly zero cross-cultural fallback leaks!)
	if culture.contains("beast") or reg.contains("beast") or reg.contains("mav") or reg.contains("girder"):
		if kind == "toll-gate":
			return "BR_ThreeClawSkullBoundaryPole"
		if kind == "waystation-oasis":
			return "BR_FlyerPerchAndSaltLickTrough"
		if kind == "cairn":
			return "BR_YuniOilLeaseWarningSign"
		return "BR_DeepRootGlowFungusShrine" if role == "shrine" else "BR_LongcrawlerHitchingAndLogCrib"
	if culture.contains("painted") or culture.contains("payntja") or reg.contains("painted") or reg.contains("danxia"):
		if kind == "toll-gate":
			return "PM_PukamaniTruceRingPoles"
		if kind == "waystation-oasis":
			return "PM_PitchTusSeepCistern"
		if kind == "cairn":
			return "PM_SwitchbackAmbushCairnAndDarts"
		return "PM_WandjinaOverhangRockArtSlab" if role == "shrine" else "PM_OchreQuarryMortarAndCakes"
	if culture.contains("korona") or culture.contains("silkhead") or reg.contains("korona") or reg.contains("silkhead") or reg.contains("hoar"):
		if role == "hazard" or kind == "hazard":
			return "Korona_ManEaterPitcher"
		if kind == "toll-gate":
			return "Korona_SilkSpanAnchorBollard"
		if kind == "waystation-oasis":
			return "Korona_ToadGuideReedLanding"
		if kind == "cairn":
			return "Korona_ManEaterBoneWarningStake"
		return "Korona_SafePathHumCairn" if role == "shrine" else "Korona_BrokenStairImperialMilestone"
	if culture.contains("coyote") or culture.contains("ham") or reg.contains("coyote") or reg.contains("outland"):
		if kind == "toll-gate":
			return "Coyote_OutlandGateSeedBurnPit"
		if kind == "waystation-oasis":
			return "Coyote_MarkedOstrichEggCache"
		if kind == "cairn":
			return "Coyote_TrickstersHouseShunRing"
		if role == "altar" or kind == "altar":
			return "Coyote_PhoenixCliffAshAltar"
		return "Coyote_RunnerBirdRoadfootShrine" if role == "shrine" else "Coyote_HumContourMilestoneAndSeam"
	if culture.contains("tabist") or culture.contains("ibis") or reg.contains("tabist") or reg.contains("east_abyss") or reg.contains("east-abyss") or reg.contains("ibisen"):
		if role == "mooring" or reg.contains("reed_lake") or reg.contains("reed-lake"):
			return "ReedLake_PumaProwMooringAndMudHearth"
		return "Tabisti_TrencadisWayfountain" if kind == "waystation-oasis" else "EastAbyss_EvaporiteTifinaghMilestone"
	if (reg.contains("reed_lake") or reg.contains("reed-lake")) and not culture.contains("lizard"):
		return "ReedLake_PumaProwMooringAndMudHearth"
	if reg.contains("verge") and (role.contains("porter") or kind == "cairn"):
		return "Verge_HairpinPorterRestShrine"
	if culture.contains("lizard") or reg.contains("reed") or reg.contains("rift"):
		return "Liz_LeySlotShrineMonolith" if kind == "cairn" else "Liz_CoilWayhaltAndHaulSledge"
	if culture.contains("dalab"):
		return "Dalab_RoadsideTollTrilithon" if kind == "toll-gate" else "Dalab_FieldPromptSteleAndGodPost"
	if culture.contains("fell") or reg.contains("blakhed") or reg.contains("kradz"):
		return "Fell_HighwayChokePicketBarricade" if kind == "toll-gate" else "Fell_KradzHiddenShaftWaymark"
	if culture.contains("kimr"):
		return "Kimr_CausewayHawrogSkullPole" if kind == "toll-gate" else "Kimr_TwoSnoutTabooWarningCairn"
	if culture.contains("ardent") or culture.contains("clan") or reg.contains("ardent") or reg.contains("nhighlands"):
		return "Vaktberg_ScreamerAbatisAndHorn" if kind == "toll-gate" else "FreeClans_NineClanBoundaryPillar"
	if culture.contains("jimjam") or reg.contains("jimjam") or reg.contains("skywatch"):
		return "Jimjam_HanduBoundaryAndVeilGnomon"
	if culture.contains("dilihan") or reg.contains("dilihan") or reg.contains("cut") or reg.contains("iziz"):
		return "Cut_HyperbambooCampSet" if kind == "waystation-oasis" else "PortVisas_BreachedCraneAndListeningHorn"
	if reg.contains("twins"):
		if kind == "toll-gate":
			return "Twins_SinterGateTollCompound"
		if kind == "waystation-oasis":
			return "Twins_BrazierSplitHornSanctuary"
		if kind == "cairn":
			return "Twins_GuidesNeedleRimeSlot"
		return "Twins_ThreeBreathsWindbreakBothy"
	if culture.contains("dasri") or reg.contains("catch") or reg.contains("bowl") or reg.contains("sedesert"):
		if kind == "toll-gate":
			return "Catch_FourTongueWaterRationBoard"
		if kind == "waystation-oasis":
			return "Catch_DomedSabilAndBirka"
		if kind == "cairn":
			return "TwinsGodshearth_SplitHornAndSulfurSet"
		return "Catch_WindBaffleManzilCourt"
	if culture.contains("compass") or reg.contains("compass"):
		return "Compass_NoIronThirdStoneStele" if kind == "toll-gate" else "Compass_BronzePlugFeatherSplitTor"
	if culture.contains("qiblai") or reg.contains("qiblai"):
		return "Qiblai_AlphGhatHoneyMilkShrine" if kind == "waystation-oasis" else "Qiblai_KoraPrayerWheelChorten"
	if culture.contains("geomancer") or culture.contains("locus") or reg.contains("locus") or reg.contains("siphon") or reg.contains("loom"):
		return "Locus_PipelineExpansionLoopAndGauge" if kind == "waystation-oasis" else "Locus_WildcatLeaseBoundaryObelisk"
	if culture.contains("yuni") or reg.contains("yuni") or reg.contains("verge"):
		return "Yuni_QanatMotherWellAndWindcatcher" if kind == "waystation-oasis" else "Yuni_GateStencilMilestoneAndArcPost"
	if culture.contains("andaru") or reg.contains("andaru") or reg.contains("throne"):
		return "Andaru_GasGiantFumeShrine"
	if culture.contains("ashnomad") or culture.contains("ash_nomad") or culture.contains("ash-nomad") or reg.contains("ash-nomad") or reg.contains("ash_nomad"):
		return "AshNomad_ChitinAshScreenCamp" if kind == "waystation-oasis" else "AshNomad_NazcaBeetleWayCairn"
	if culture.contains("dzagh") or culture.contains("vardzi") or reg.contains("dzagh") or reg.contains("vardzi"):
		if kind == "waystation-oasis" or role == "spring":
			return "Dzagh_AblaqNephriteCrossSpring"
		if role == "ropeway" or kind == "toll-gate":
			return "Dzagh_KoshkiRopewayPost"
		return "Dzagh_SkyBridgeDuelStela"
	if culture.contains("kulanewa") or culture.contains("kuruneva") or reg.contains("kulanewa") or reg.contains("kuruneva"):
		if role == "tide" or kind == "beacon":
			return "Kulanewa_SuudmeGlazedTidePylon"
		if kind == "shrine" or role == "bell":
			return "Kulanewa_IkkiUncrownedBellPost"
		return "Kulanewa_KarumAmpalaBoundaryStone"
	if culture.contains("rinkvolk") or culture.contains("torus") or reg.contains("torus") or reg.contains("rinkvolk"):
		return "Torus_RingTerraceTitheGranaryMarker"
	if culture.contains("vinvolk") or culture.contains("drum") or reg.contains("drum") or reg.contains("vinvolk"):
		return "Drum_WreckPalisadeAndTyreWatchpost"
	if culture.contains("shim") or reg.contains("shim"):
		return "Shim_BlitritChinampaMooringAndVat"
	if culture.contains("driyan") or culture.contains("shumar") or reg.contains("driyan") or reg.contains("shumar") or reg.contains("suton"):
		return "Driyan_SutonQappuBilingualTruceStele"
	if culture.contains("azoth") or reg.contains("azoth"):
		return "Azoth_RunawaySlaveManaclePost"
	if culture.contains("nazar") or reg.contains("nazar"):
		return "Nazar_OrdinatorAntiHistorianWarningPylon"
	if culture.contains("zeydanin") or reg.contains("zeydanin"):
		return "Zeydanin_FourLayerHarbourBoundaryStone"
	if culture.contains("almua") or reg.contains("almua"):
		return "Almua_DipLagoonSaltPanWindlass"
	if culture.contains("voth") or reg.contains("voth"):
		if kind == "shrine" or role == "shrine":
			return "Voth_RoadsideAncestorUrnShrine"
		if kind == "toll-gate" or role == "warning":
			return "Nazar_OrdinatorAntiHistorianWarningPylon"
		return "Voth_DiamondCausewayMilestone"
	if culture.contains("battered") or reg.contains("battered"):
		return "BatteredIsle_ChiselledLintelAndDrawdownGongWell"
	if culture.contains("yusar") or reg.contains("yusar") or reg.contains("carcosa") or reg.contains("wheel"):
		return "Yusar_CarcosaHVConduitLianaShrine"
	if reg.contains("veil"):
		return "Veil_DangerGateAntiTaintArchAndTally"
	if reg.contains("valley") or reg.contains("blast"):
		return "Valley_VitrifiedBlastRimWarningPylon"
	if culture.contains("hayrant") or culture.contains("utari") or reg.contains("hayrant") or reg.contains("mirabilis") or reg.contains("sheritu"):
		if kind == "waystation-oasis" or role == "cache" or role == "store":
			return "Hayrant_PuMushroomBaffleStiltCache"
		return "Hayrant_SutarPiraRoadsideCyberTotem"
	if reg.contains("farport"):
		return "Farport_MaGeQuarantineBoundaryStele"
	if reg.contains("farside"):
		return "Farside_SprayCoralLimeKilnAndWrackRack"
	if reg.contains("matok"):
		return "Matok_GroundedShipHullTollCistern"
	if culture.contains("eternian") or reg.contains("eternia") or reg.contains("anker") or reg.contains("lux") or reg.contains("tone"):
		if kind == "shrine" or role == "shrine":
			return "Eternia_HouseholdDoorMaskRoadShrine"
		if kind == "toll-gate" or role == "pipe":
			return "Eternia_PneumaticBridgePipeSupportAndValve"
		return "Eternia_ClosedEyeCanalLockMilestone"
	if culture.contains("fleet") or culture.contains("cflit") or culture.contains("shore") or reg.contains("deep-ward") or reg.contains("deep_ward") or reg.contains("drownland") or reg.contains("fleetborn") or reg.contains("arcoforte") or reg.contains("copper-tarn"):
		if role == "quarantine" or fid.contains("quarantine"):
			return "FB_FarportQuarantineBoomBuoy"
		if role == "beacon" or kind == "beacon":
			return "DW_ProuTorreWaveSplitterBeacon"
		if role == "hydrophone" or fid.contains("hydrophone"):
			return "DW_SubmergedHydrophoneBuoy"
		if role == "boom" or fid.contains("driftwood"):
			return "DW_DriftwoodHarvestBoom"
		if role == "coppice" or fid.contains("tealcoppice"):
			return "DW_TealcoppiceCoppiceBoundaryPost"
		if kind == "shrine" or role == "shrine" or fid.contains("unshackled"):
			return "DW_UnshackledBrokenChainMarker"
		if role == "tide" or kind == "cairn":
			return "DW_DoubleDarkTideGaugePillar"
		return "DW_CyclopeanNephriteMooringRing"
	if culture.contains("zeijan") or reg.contains("zeijan") or reg.contains("dhelv") or reg.contains("rheolith"):
		if role == "sally" or fid.contains("sally") or fid.contains("poison"):
			return "Zeijani_LavaTubePoisonSallyMouth"
		if kind == "shrine" or role == "shrine":
			return "Zeijani_BismuthThundereggKivaShrine"
		return "Zeijani_GlowFungusWedgeWayPillar"
	if culture.contains("island") or culture.contains("kautoa") or culture.contains("sikau") or culture.contains("hikau") or reg.contains("island") or reg.contains("kautoa") or reg.contains("hikau") or reg.contains("ringisles"):
		if role == "salt" or fid.contains("salt") or fid.contains("kiln"):
			return "Kautoa_SolarSaltPanAndGlasswortKiln"
		if role == "lagoon" or role == "buoy" or fid.contains("pearl"):
			return "Islander_NacrePearlLagoonMarker"
		if kind == "tomb" or role == "tomb" or fid.contains("dolmen"):
			return "Kautoa_SumbaMegalithicDolmenTomb"
		return "Hikau_WhiteMoonMaraeAncestorPost"
	if culture.contains("marr") or culture.contains("cistal") or culture.contains("xedaz") or reg.contains("marr") or reg.contains("cistal") or reg.contains("xedaz"):
		return "Marr_CistalEstuaryGaritaBeacon"
	if culture.contains("pylon") or culture.contains("monolith") or reg.contains("pylon") or reg.contains("monolith"):
		return "Pylon_MonolithSalvageTitheBoundary"
	if culture.contains("talia") or reg.contains("talia"):
		return "Talia_SunAndGiantPassArchShrine"
	if culture.contains("shell") or culture.contains("goto") or culture.contains("steampit") or reg.contains("shell") or reg.contains("goto") or reg.contains("steampit"):
		return "Shell_SteampitsSulfurPeonWarningPost"
	if culture.contains("izani") or culture == "iziz" or reg.contains("iziz"):
		return "Iziz_ImperialSunOrbMilestone"
	if culture.contains("scyvoi") or culture.contains("borunsa") or culture.contains("baelu") or culture.contains("kuren") or reg.contains("scyvoi") or reg.contains("borunsa") or reg.contains("baelu") or reg.contains("kuren"):
		if kind == "cairn" or role == "trophy":
			return "Scyvoi_FortEbonScrapTrophyCairn"
		if role == "tether" or role == "kraal" or fid.contains("salamander"):
			return "Scyvoi_KraalSalamanderTetherAndSaltLick"
		if role == "firebreak" or fid.contains("kiln"):
			return "Scyvoi_KilnFireBreakAndAshPost"
		return "Scyvoi_KopjeTamgaBoundaryBoulder"
	if culture.contains("trigon") or culture.contains("kallipolis") or reg.contains("trigon") or reg.contains("kallipolis"):
		return "Trigon_KarstPoljeBoundaryHerm"
	if culture.contains("pontus") or culture.contains("nephtos") or culture.contains("tethis") or reg.contains("pontus") or reg.contains("nephtos") or reg.contains("tethis"):
		return "Pontus_SulfurStraitPharosCairn"
	if culture.contains("talovolci") or culture.contains("godthrone") or culture.contains("clivobredos") or culture.contains("spirladunon") or reg.contains("talovolci") or reg.contains("godthrone") or reg.contains("clivobredos") or reg.contains("spirladunon"):
		if kind == "shrine" or role == "shrine" or kind == "cairn":
			return "Talovolci_GodthroneSacredBoundaryCairn"
		if kind == "toll-gate" or role == "cistern" or kind == "waystation-oasis":
			return "Talovolci_ClivobredosCisternAndTollStair"
		return "Talovolci_OghamSpiralStandingStone"
	if culture.contains("vrivolci") or culture.contains("free_giant") or culture.contains("free-giant") or culture.contains("rilleforge") or culture.contains("tallwalls") or reg.contains("vrivolci") or reg.contains("free_giant") or reg.contains("free-giant") or reg.contains("rilleforge") or reg.contains("tallwalls"):
		if role == "cache" or role == "store" or fid.contains("saltpeter"):
			return "Vrivolci_ShumarBorderSaltpeterCache"
		if role == "shelter" or kind == "waystation-oasis" or fid.contains("refuge"):
			return "Vrivolci_HollowWayRilleRefugeShelter"
		return "Vrivolci_FirstRiserBrokenFetterPillar"
	if culture.contains("laitwal") or culture.contains("lightwall") or culture.contains("glazier") or culture.contains("opal") or reg.contains("laitwal") or reg.contains("lightwall") or reg.contains("glazier") or reg.contains("opal"):
		if role == "pier" or kind == "dock" or fid.contains("tarn"):
			return "OpalValley_SinterTarnMusselAndLotusPier"
		if kind == "shrine" or role == "shrine":
			return "Laitwal_NeverComingTrainTimetableShrine"
		return "Laitwal_StairFootFifthTreatyStele"
	if culture.contains("warden") or culture.contains("south-rim") or culture.contains("south_rim") or culture.contains("draco") or reg.contains("warden") or reg.contains("south-rim") or reg.contains("south_rim") or reg.contains("draco"):
		if role == "watch" or kind == "tower" or role == "beacon":
			return "Warden_LizardmanRaidHornLookout"
		if kind == "tomb" or role == "tomb" or kind == "cairn":
			return "Warden_HallOfHeroesCivicBierCairn"
		if role == "market" or role == "barter" or kind == "toll-gate":
			return "Warden_SpireLedgeTungangBarterPost"
		return "Warden_BenchLipOctagonWayshrine"
	if culture.contains("kraghoul") or culture.contains("sunstep") or culture.contains("melinbru") or reg.contains("kraghoul") or reg.contains("sunstep") or reg.contains("melinbru"):
		if kind == "waystation-oasis" or role == "trough" or role == "well":
			return "Sunstep_MelinbruOrchardAndDroverTrough"
		return "Kraghoul_ObsidianAndCarapaceSaddleBarricade"
	if culture.contains("anomal") or culture.contains("extraplanar") or culture.contains("dorado") or culture.contains("babel") or culture.contains("stilled") or culture.contains("ley-line") or culture.contains("ley_line") or reg.contains("anomal") or reg.contains("extraplanar") or reg.contains("dorado") or reg.contains("babel") or reg.contains("stilled") or reg.contains("ley-line") or reg.contains("ley_line"):
		if role == "portal" or fid.contains("portal") or fid.contains("door"):
			return "Anom_StandaloneFieldPortalDoor"
		if fid.contains("stilled") or fid.contains("cascade"):
			return "Anom_StilledGroundFrozenCascadeShrine"
		if fid.contains("press"):
			return "Anom_ThePressPancakedColumnAndPlumb"
		if fid.contains("stair") or fid.contains("broken"):
			return "Anom_BrokenCountryEscherStairFragment"
		if fid.contains("ley") or kind == "cairn":
			return "Ley_WaystoneCalibrationCairn"
		return "Extraplanar_OphanimBrassEyedMonolith"
	if culture.contains("hookfleet") or culture.contains("hykkousoi") or reg.contains("hookfleet") or reg.contains("port-mira") or reg.contains("port_mira"):
		if kind == "shrine" or role == "shrine" or culture.contains("hykkousoi"):
			return "Hykkousoi_GrownNacreTideShrine"
		if role == "watch" or kind == "tower" or fid.contains("conning"):
			return "Hookfleet_CutSubmarineConningWatchpost"
		return "PortMira_FiftyKmTruceBoundaryBuoy"
	if culture.contains("throne") or reg.contains("throne") or reg.contains("kipuka"):
		return "Throne_DeadAirCanaryWarningCairn"
	if culture.contains("pirate") or culture.contains("corsair") or culture.contains("noah") or reg.contains("noahs-regret") or reg.contains("noahs_regret") or reg.contains("pirate") or reg.contains("boiling"):
		if role == "beacon" or kind == "beacon" or fid.contains("wrecker"):
			return "Corsair_FalseLanternWreckerCrag"
		if kind == "shrine" or role == "altar" or fid.contains("screamer"):
			return "BoilingBay_ScreamerDeadDropAltar"
		return "NoahsRegret_HookedSunPrizeCacheCove"
	if culture.contains("amber") or reg.contains("amber-seal") or reg.contains("amber_seal") or fid.contains("lien"):
		return "AmberSeal_CustomsLienPlaque"
	if culture.contains("seer") or culture.contains("needle") or reg.contains("seer") or reg.contains("needle") or reg.contains("compass"):
		if kind == "shrine" or role == "monolith" or fid.contains("anomaly"):
			return "Seer_ExtraplanarAnomalyMonolith"
		if role == "bench" or kind == "bench" or fid.contains("plumb"):
			return "Seer_WayfinderPlumbBench"
		return "Seer_CompassHillsFluxCairn"
	return "Oidong_ZenGraniteTriadAndManiWall" if kind == "cairn" else "Oidong_CourierRelayStele"


static func compute_aligned_transform(root_name: String, pos: Vector3, yaw_rad: float, terrain_normal: Vector3 = Vector3.UP, min_corner_dh: float = 0.0) -> Transform3D:
	var spec: Dictionary = SETPIECE_SPECS.get(root_name, {}) as Dictionary
	var align_mode := String(spec.get("align", "plumb"))
	var up := Vector3.UP
	var final_pos := pos
	if align_mode == "plumb":
		# Architectural/masonry/fluid-basin setpieces stay strictly vertical and sink skirt -0.18 m below min corner
		final_pos.y += minf(0.0, min_corner_dh) - 0.18
	else:
		# Surface rubble/cairn/slump setpieces blend 35% toward terrain normal, clamped to <= 14 degrees
		var n := terrain_normal.normalized() if terrain_normal.length_squared() > 1e-6 else Vector3.UP
		var blended := Vector3.UP.lerp(n, 0.35).normalized()
		var max_tilt := deg_to_rad(14.0)
		var ang := acos(clampf(Vector3.UP.dot(blended), -1.0, 1.0))
		if ang > max_tilt and ang > 1e-5:
			var axis := Vector3.UP.cross(blended).normalized()
			blended = Basis(axis, max_tilt) * Vector3.UP
		up = blended
		final_pos.y -= 0.04

	var fwd := Vector3(sin(yaw_rad), 0.0, cos(yaw_rad))
	var right := up.cross(fwd).normalized()
	if right.length_squared() < 1e-6:
		right = Vector3.RIGHT
	fwd = right.cross(up).normalized()
	return Transform3D(Basis(right, up, fwd), final_pos)


func place_setpiece(root_name: String, reg_or_world_pos: Vector3, yaw_rad: float = 0.0, terrain_normal: Vector3 = Vector3.UP, min_corner_dh: float = 0.0) -> Dictionary:
	var node := instantiate_setpiece(root_name)
	if node == null:
		return {}
	add_child(node)
	var xf_reg := compute_aligned_transform(root_name, reg_or_world_pos, yaw_rad, terrain_normal, min_corner_dh)
	if stream != null:
		node.transform = Transform3D(xf_reg.basis, stream.local(xf_reg.origin.x, xf_reg.origin.y, xf_reg.origin.z))
	else:
		node.transform = xf_reg
	var spec: Dictionary = SETPIECE_SPECS.get(root_name, {}) as Dictionary
	var entry := {
		"root_name": root_name,
		"node": node,
		"reg_pos": xf_reg.origin,
		"basis": xf_reg.basis,
		"title": String(spec.get("title", root_name)),
		"prompt": String(spec.get("prompt", "Inspect Wayside Landmark")),
		"lore": String(spec.get("lore", "")),
	}
	spawned_entries.append(entry)
	return entry


func on_rebased(_delta: Vector3 = Vector3.ZERO) -> void:
	if stream == null:
		return
	for e: Dictionary in spawned_entries:
		var n := e.get("node") as Node3D
		if n != null and is_instance_valid(n):
			var rp: Vector3 = e["reg_pos"]
			n.transform = Transform3D(e["basis"] as Basis, stream.local(rp.x, rp.y, rp.z))


func populate_from_stream(p_stream: KratorWorldStream) -> int:
	stream = p_stream
	if stream != null and not stream.rebased.is_connected(on_rebased):
		stream.rebased.connect(on_rebased)
	if stream == null:
		return 0
	var idx: Dictionary = stream.index
	var reg_id := String(idx.get("region", ""))
	var placed := 0

	# 1. Explicit v3 `fixtures` array if present in index/plan
	for fx_v in idx.get("fixtures", []):
		if not (fx_v is Dictionary):
			continue
		var fx: Dictionary = fx_v
		var anc = fx.get("anchor", {})
		if not (anc is Dictionary) or not anc.has("x"):
			continue
		var rx := float(anc["x"])
		var rz := float(anc["z"])
		var ry := float(anc.get("y", stream.height_at(rx, rz)))
		if not is_finite(ry):
			continue
		var rname := resolve_wfix_root(fx, reg_id)
		if not place_setpiece(rname, Vector3(rx, ry, rz), float(fx.get("ry", 0.0))).is_empty():
			placed += 1

	# 2. Cultural road milestone & pass crest setpieces along primary trunk roads when no explicit v3 fixtures exist
	if placed == 0:
		var roads: Array = idx.get("roads", [])
		var pool: Array[String] = []
		var rlow := reg_id.to_lower()
		if rlow.contains("oidong") or rlow.contains("xanadu") or rlow.contains("pinnacle"):
			pool = [
				"Oidong_ZenGraniteTriadAndManiWall",
				"Oidong_CourierRelayStele",
				"SingingGjar_WindHarpPipes",
				"VeinCamp_CoppersaltTrough",
				"Longsong_QuietVaultStele",
				"Laitwal_VeinRegisterAndMoonglassLamp",
			]
		elif rlow.contains("marr") or rlow.contains("cistal") or rlow.contains("xedaz"):
			pool = ["Marr_CistalEstuaryGaritaBeacon", "Iziz_ImperialSunOrbMilestone"]
		elif rlow.contains("pylon") or rlow.contains("monolith"):
			pool = ["Pylon_MonolithSalvageTitheBoundary", "Iziz_ImperialSunOrbMilestone"]
		elif rlow.contains("talia"):
			pool = ["Talia_SunAndGiantPassArchShrine", "Iziz_ImperialSunOrbMilestone"]
		elif rlow.contains("shell") or rlow.contains("goto") or rlow.contains("steampit"):
			pool = ["Shell_SteampitsSulfurPeonWarningPost", "Iziz_ImperialSunOrbMilestone"]
		elif rlow.contains("scyvoi") or rlow.contains("borunsa") or rlow.contains("baelu") or rlow.contains("kuren") or rlow.contains("ebon"):
			pool = ["Scyvoi_KopjeTamgaBoundaryBoulder", "Scyvoi_KilnFireBreakAndAshPost", "Scyvoi_FortEbonScrapTrophyCairn", "Scyvoi_KraalSalamanderTetherAndSaltLick"]
		elif rlow.contains("trigon") or rlow.contains("pontus") or rlow.contains("kallipolis") or rlow.contains("tethis") or rlow.contains("nephtos"):
			pool = ["Trigon_KarstPoljeBoundaryHerm", "Pontus_SulfurStraitPharosCairn", "Hykkousoi_RoadsideGillMistFountain"]
		elif rlow.contains("talovolci") or rlow.contains("godthrone") or rlow.contains("clivobredos") or rlow.contains("spirladunon") or rlow.contains("godstep"):
			pool = ["Talovolci_OghamSpiralStandingStone", "Talovolci_ClivobredosCisternAndTollStair", "Talovolci_GodthroneSacredBoundaryCairn"]
		elif rlow.contains("vrivolci") or rlow.contains("free_giant") or rlow.contains("free-giant") or rlow.contains("rilleforge") or rlow.contains("tallwalls") or rlow.contains("gatestep") or rlow.contains("cloudstep"):
			pool = ["Vrivolci_FirstRiserBrokenFetterPillar", "Vrivolci_HollowWayRilleRefugeShelter", "Vrivolci_ShumarBorderSaltpeterCache"]
		elif rlow.contains("laitwal") or rlow.contains("lightwall") or rlow.contains("glazier") or rlow.contains("opal"):
			pool = ["Laitwal_StairFootFifthTreatyStele", "Laitwal_NeverComingTrainTimetableShrine", "OpalValley_SinterTarnMusselAndLotusPier"]
		elif rlow.contains("warden") or rlow.contains("south-rim") or rlow.contains("south_rim") or rlow.contains("southrim") or rlow.contains("draco"):
			pool = ["Warden_BenchLipOctagonWayshrine", "Warden_LizardmanRaidHornLookout", "Warden_HallOfHeroesCivicBierCairn", "Warden_SpireLedgeTungangBarterPost"]
		elif rlow.contains("kraghoul") or rlow.contains("sunstep") or rlow.contains("melinbru"):
			pool = ["Kraghoul_ObsidianAndCarapaceSaddleBarricade", "Sunstep_MelinbruOrchardAndDroverTrough"]
		elif rlow.contains("anomal") or rlow.contains("extraplanar") or rlow.contains("dorado") or rlow.contains("babel") or rlow.contains("stilled") or rlow.contains("ley-line") or rlow.contains("ley_line"):
			pool = ["Anom_StandaloneFieldPortalDoor", "Anom_StilledGroundFrozenCascadeShrine", "Anom_ThePressPancakedColumnAndPlumb", "Anom_BrokenCountryEscherStairFragment", "Extraplanar_OphanimBrassEyedMonolith", "Ley_WaystoneCalibrationCairn"]
		elif rlow.contains("rift") or rlow.contains("dalab"):
			pool = ["Dalab_FieldPromptSteleAndGodPost", "Dalab_RoadsideTollTrilithon", "Liz_CoilWayhaltAndHaulSledge"]
		elif rlow.contains("fell") or rlow.contains("kimr") or rlow.contains("blakhed"):
			pool = ["Fell_HighwayChokePicketBarricade", "Fell_KradzHiddenShaftWaymark", "Kimr_CausewayHawrogSkullPole"]
		elif rlow.contains("compass"):
			pool = [
				"Compass_NoIronThirdStoneStele",
				"Compass_BronzePlugFeatherSplitTor",
				"Seer_CompassHillsFluxCairn",
				"Seer_WayfinderPlumbBench",
				"Seer_ExtraplanarAnomalyMonolith",
			]
		elif rlow.contains("seer") or rlow.contains("needle"):
			pool = [
				"Seer_ExtraplanarAnomalyMonolith",
				"Seer_CompassHillsFluxCairn",
				"Seer_WayfinderPlumbBench",
			]
		elif rlow.contains("amber"):
			pool = [
				"AmberSeal_CustomsLienPlaque",
				"Seer_WayfinderPlumbBench",
			]
		elif rlow.contains("qiblai"):
			pool = ["Qiblai_KoraPrayerWheelChorten", "Qiblai_AlphGhatHoneyMilkShrine"]
		elif rlow.contains("locus") or rlow.contains("geomancer") or rlow.contains("siphon") or rlow.contains("loom"):
			pool = ["Locus_PipelineExpansionLoopAndGauge", "Locus_WildcatLeaseBoundaryObelisk", "LoomChasms_SpinnerCordAnchorBollard", "SiphonPits_FumaroleSulfurCondenser"]
		elif rlow.contains("verge"):
			pool = ["Verge_HairpinPorterRestShrine", "Verge_RustedFunicularCarWreck", "Yuni_GateStencilMilestoneAndArcPost"]
		elif rlow.contains("yuni"):
			pool = ["Yuni_GateStencilMilestoneAndArcPost", "Yuni_QanatMotherWellAndWindcatcher", "SiphonPits_FumaroleSulfurCondenser"]
		elif rlow.contains("tabist") or rlow.contains("east_abyss") or rlow.contains("east-abyss") or rlow.contains("ibisen"):
			pool = ["EastAbyss_EvaporiteTifinaghMilestone", "Tabisti_TrencadisWayfountain", "ReedLake_PumaProwMooringAndMudHearth", "Verge_HairpinPorterRestShrine"]
		elif rlow.contains("reed_lake") or rlow.contains("reed-lake"):
			pool = ["ReedLake_PumaProwMooringAndMudHearth", "EastAbyss_EvaporiteTifinaghMilestone"]
		elif rlow.contains("coyote") or rlow.contains("outland"):
			pool = ["Coyote_HumContourMilestoneAndSeam", "Coyote_RunnerBirdRoadfootShrine", "Coyote_MarkedOstrichEggCache", "Coyote_TrickstersHouseShunRing", "Coyote_OutlandGateSeedBurnPit"]
		elif rlow.contains("twins"):
			pool = ["Twins_SinterGateTollCompound", "Twins_BrazierSplitHornSanctuary", "Twins_ThreeBreathsWindbreakBothy", "Twins_GuidesNeedleRimeSlot", "Twins_CliffCutPassingBay"]
		elif rlow.contains("catch") or rlow.contains("bowl") or rlow.contains("dasri") or rlow.contains("sedesert"):
			pool = ["Catch_DomedSabilAndBirka", "Catch_FourTongueWaterRationBoard", "Catch_WindBaffleManzilCourt", "Catch_KarezAirShaftLine", "Catch_SaltCrustTimberPlankway", "TwinsGodshearth_SplitHornAndSulfurSet"]
		elif rlow.contains("stalker"):
			pool = ["StalkerGate_KeptWayhouseAndTank", "Frontier_RangersLastCairnAndSillStones", "Godsgate_FourTongueRimeShrine"]
		elif rlow.contains("jimjam") or rlow.contains("skywatch"):
			pool = ["Jimjam_HanduBoundaryAndVeilGnomon"]
		elif rlow.contains("ardent") or rlow.contains("clan") or rlow.contains("nhighlands"):
			pool = ["FreeClans_NineClanBoundaryPillar", "Ardent_TolboothDuelingRing", "Vaktberg_ScreamerAbatisAndHorn"]
		elif rlow.contains("dilihan") or rlow.contains("cut") or rlow.contains("iziz"):
			pool = ["Cut_HyperbambooCampSet", "PortVisas_BreachedCraneAndListeningHorn", "Iziz_ImperialSunOrbMilestone", "Dilihan_AidolRepublicContrabandPost"]
		elif rlow.contains("andaru") or rlow.contains("ash"):
			pool = ["AshNomad_NazcaBeetleWayCairn", "AshNomad_ChitinAshScreenCamp", "Andaru_GasGiantFumeShrine"]
		elif rlow.contains("dzagh") or rlow.contains("vardzi"):
			pool = ["Dzagh_SkyBridgeDuelStela", "Dzagh_AblaqNephriteCrossSpring", "Dzagh_KoshkiRopewayPost"]
		elif rlow.contains("kulanewa") or rlow.contains("kuruneva"):
			pool = ["Kulanewa_KarumAmpalaBoundaryStone", "Kulanewa_IkkiUncrownedBellPost", "Kulanewa_SuudmeGlazedTidePylon"]
		elif rlow.contains("torus") or rlow.contains("rinkvolk"):
			pool = ["Torus_RingTerraceTitheGranaryMarker"]
		elif rlow.contains("drum") or rlow.contains("vinvolk"):
			pool = ["Drum_WreckPalisadeAndTyreWatchpost", "Voth_DiamondCausewayMilestone"]
		elif rlow.contains("shim"):
			pool = ["Shim_BlitritChinampaMooringAndVat", "Voth_DiamondCausewayMilestone", "Voth_RoadsideAncestorUrnShrine"]
		elif rlow.contains("driyan") or rlow.contains("shumar"):
			pool = ["Driyan_SutonQappuBilingualTruceStele"]
		elif rlow.contains("almua") or rlow.contains("zeydanin"):
			pool = ["Almua_DipLagoonSaltPanWindlass", "Zeydanin_FourLayerHarbourBoundaryStone", "Voth_DiamondCausewayMilestone"]
		elif rlow.contains("voth") or rlow.contains("nazar") or rlow.contains("azoth"):
			pool = [
				"Voth_DiamondCausewayMilestone",
				"Voth_RoadsideAncestorUrnShrine",
				"Nazar_OrdinatorAntiHistorianWarningPylon",
				"Azoth_RunawaySlaveManaclePost",
				"Shim_BlitritChinampaMooringAndVat",
			]
		elif rlow.contains("battered"):
			pool = ["BatteredIsle_ChiselledLintelAndDrawdownGongWell"]
		elif rlow.contains("yusar") or rlow.contains("carcosa") or rlow.contains("wheel"):
			pool = ["Yusar_CarcosaHVConduitLianaShrine", "Valley_VitrifiedBlastRimWarningPylon"]
		elif rlow.contains("veil"):
			pool = ["Veil_DangerGateAntiTaintArchAndTally", "Hayrant_SutarPiraRoadsideCyberTotem"]
		elif rlow.contains("valley") or rlow.contains("blast"):
			pool = ["Valley_VitrifiedBlastRimWarningPylon", "Veil_DangerGateAntiTaintArchAndTally", "Anom_StandaloneFieldPortalDoor", "Anom_ThePressPancakedColumnAndPlumb", "Ley_WaystoneCalibrationCairn"]
		elif rlow.contains("hayrant") or rlow.contains("mirabilis") or rlow.contains("sheritu"):
			pool = ["Hayrant_SutarPiraRoadsideCyberTotem", "Hayrant_PuMushroomBaffleStiltCache"]
		elif rlow.contains("farport") or rlow.contains("farside"):
			pool = ["Farport_MaGeQuarantineBoundaryStele", "Farside_SprayCoralLimeKilnAndWrackRack", "Eternia_ClosedEyeCanalLockMilestone"]
		elif rlow.contains("matok"):
			pool = ["Matok_GroundedShipHullTollCistern", "Eternia_ClosedEyeCanalLockMilestone"]
		elif rlow.contains("eternia") or rlow.contains("eternian") or rlow.contains("anker") or rlow.contains("lux") or rlow.contains("tone"):
			pool = [
				"Eternia_ClosedEyeCanalLockMilestone",
				"Eternia_PneumaticBridgePipeSupportAndValve",
				"Eternia_HouseholdDoorMaskRoadShrine",
			]
		elif rlow.contains("deep-ward") or rlow.contains("deep_ward") or rlow.contains("drownland") or rlow.contains("fleet") or rlow.contains("shore") or rlow.contains("arcoforte") or rlow.contains("copper-tarn"):
			pool = [
				"DW_CyclopeanNephriteMooringRing",
				"DW_ProuTorreWaveSplitterBeacon",
				"DW_SubmergedHydrophoneBuoy",
				"DW_DriftwoodHarvestBoom",
				"DW_TealcoppiceCoppiceBoundaryPost",
				"DW_UnshackledBrokenChainMarker",
				"DW_DoubleDarkTideGaugePillar",
				"FB_FarportQuarantineBoomBuoy",
			]
		elif rlow.contains("zeijan") or rlow.contains("dhelv") or rlow.contains("rheolith"):
			pool = [
				"Zeijani_BismuthThundereggKivaShrine",
				"Zeijani_LavaTubePoisonSallyMouth",
				"Zeijani_GlowFungusWedgeWayPillar",
			]
		elif rlow.contains("island") or rlow.contains("kautoa") or rlow.contains("sikau") or rlow.contains("hikau") or rlow.contains("ringisles"):
			pool = [
				"Kautoa_SumbaMegalithicDolmenTomb",
				"Hikau_WhiteMoonMaraeAncestorPost",
				"Kautoa_SolarSaltPanAndGlasswortKiln",
				"Islander_NacrePearlLagoonMarker",
			]
		elif rlow.contains("hookfleet") or rlow.contains("port-mira") or rlow.contains("port_mira") or rlow.contains("hykkousoi"):
			pool = [
				"PortMira_FiftyKmTruceBoundaryBuoy",
				"Hookfleet_CutSubmarineConningWatchpost",
				"Hykkousoi_GrownNacreTideShrine",
				"Hykkousoi_RoadsideGillMistFountain",
				"Trigon_KarstPoljeBoundaryHerm",
				"Pontus_SulfurStraitPharosCairn",
			]
		elif rlow.contains("throne") or rlow.contains("kipuka"):
			pool = [
				"Throne_DeadAirCanaryWarningCairn",
				"Andaru_GasGiantFumeShrine",
				"Zeijani_GlowFungusWedgeWayPillar",
			]
		elif rlow.contains("noahs-regret") or rlow.contains("noahs_regret") or rlow.contains("pirate") or rlow.contains("corsair") or rlow.contains("boiling"):
			pool = [
				"NoahsRegret_HookedSunPrizeCacheCove",
				"BoilingBay_ScreamerDeadDropAltar",
				"Corsair_FalseLanternWreckerCrag",
			]
		elif rlow.contains("republic") or rlow.contains("roketstad") or rlow.contains("urverkstad") or rlow.contains("footfall") or rlow.contains("highland"):
			pool = [
				"Rep_StolbtsyPitchedShrinePost",
				"Rep_CantonTriskelionMilestone",
				"Rep_SnouBrukSluiceGaugePost",
				"Rep_LippEmbargoWarningStele",
			]
		elif rlow.contains("ruin") or rlow.contains("delve") or rlow.contains("ancients"):
			pool = [
				"Ruin_AncientDoorSealed",
				"Ruin_AncientDoorJammed",
				"Ruin_TrapDormantAutoTurret",
				"Ruin_TiguantinHalfBuriedMegalith",
			]
		elif rlow.contains("xanadu") or rlow.contains("erewhon") or rlow.contains("pilgrim"):
			pool = [
				"Pilgrim_WaysideCisternRestShelter",
				"Pilgrim_XanaduCircuitChortenPillar",
				"Pilgrim_SafeConductTollPost",
				"Pilgrim_FestivalBannerPavilion",
				"Diplomacy_TierB_FondacoLimitStele",
			]
		elif rlow.contains("warcamp") or rlow.contains("war-camp") or rlow.contains("siege"):
			pool = [
				"WarCamp_CastraPalisadeAndGate",
				"WarCamp_GabionArtilleryRedoubt",
				"WarCamp_ChevauxAndMantletLine",
				"WarCamp_WheeledFieldBattery",
			]
		else:
			pool = ["Godsgate_FourTongueRimeShrine", "Frontier_RangersLastCairnAndSillStones", "Pilgrim_WaysideCisternRestShelter", "Diplomacy_EnvoyParleyCampRing"]

		var r_idx := 0
		for rd_v in roads:
			if placed >= 12:
				break
			var pts: Array = (rd_v as Dictionary).get("pts", []) if rd_v is Dictionary else []
			if pts.size() < 6:
				continue
			var mid_i := pts.size() / 2
			var p_cur: Array = pts[mid_i]
			var p_nxt: Array = pts[mini(pts.size() - 1, mid_i + 1)]
			var dir2 := Vector2(float(p_nxt[0]) - float(p_cur[0]), float(p_nxt[1]) - float(p_cur[1]))
			if dir2.length_squared() < 1e-3:
				continue
			var fwd2 := dir2.normalized()
			var side2 := Vector2(-fwd2.y, fwd2.x) * 4.8
			var wx := float(p_cur[0]) + side2.x
			var wz := float(p_cur[1]) + side2.y
			var wy := stream.height_at(wx, wz)
			if not is_finite(wy):
				continue
			var pick_key: String = pool[r_idx % pool.size()]
			r_idx += 1
			if not place_setpiece(pick_key, Vector3(wx, wy, wz), atan2(-side2.x, -side2.y)).is_empty():
				placed += 1
	return placed


func find_nearest_interactable(local_or_world_pos: Vector3, max_dist: float = 4.2) -> Dictionary:
	var best := {}
	var best_d := max_dist
	for e: Dictionary in spawned_entries:
		var n := e.get("node") as Node3D
		if n == null or not is_instance_valid(n) or not n.visible:
			continue
		var np := n.global_position if n.is_inside_tree() else n.position
		var d := np.distance_to(local_or_world_pos)
		if d < best_d:
			best_d = d
			best = e
	return best


func trigger_interaction(entry: Dictionary, interact_hud: Node = null) -> Dictionary:
	if entry.is_empty():
		return {}
	var title := String(entry.get("title", "Wayside Landmark"))
	var lore := String(entry.get("lore", ""))
	if String(entry.get("root_name", "")) == "Oidong_CourierRelayStele" and entry.has("reg_pos"):
		var rp: Vector3 = entry["reg_pos"]
		var d_ls := rp.distance_to(Vector3(-154240.0, 2072.0, -25540.0)) / 1000.0
		lore = "Longsong Monastery: %.1f km along trunk road · %s" % [d_ls, lore]
	if interact_hud != null and interact_hud.has_method("show_toast"):
		interact_hud.call("show_toast", title, lore, 5.2)
	return {"title": title, "lore": lore}
