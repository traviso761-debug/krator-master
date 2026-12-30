# Multi-Pack Rigged Fauna, Cultural `Slot_Tack_*` & Articulated Caravan Trailer Spawner (`KratorCaravanSpawner`)
# Indexes all 44 rigged fauna species across:
#   - `res://data/vehicles/fauna_rigged.glb` (17 draft/pack mounts, camelids & livestock)
#   - `res://data/vehicles/frontier_endemic_fauna_rigged.glb` (14 frontier mounts & wild biome species)
#   - `res://data/vehicles/rift_labyrinth_fauna_rigged.glb` (4 Rift & Labyrinth megafauna)
#   - `res://data/vehicles/abyss_outlands_fauna_rigged.glb` (9 East Abyss, Outlands & Coyote species)
# Plus all 8 cultural land trailers/wagons/sledges across:
#   - `res://data/vehicles/frontier_barges_wagons_artillery.glb` (5 wagons, drays, howdah cart & mountain gun)
#   - `res://data/vehicles/fellgang_sledges_and_vardos.glb` (2 Fellgang bowtop vardo & ice sledge)
# Converts runtime `*-convcolonly` meshes on trailers into `StaticBody3D` convex shapes, enforces mutually-exclusive
# `Slot_Tack_*` / `Slot_*` visibility, and articulates `HitchSocket` drawbars + rolling `Pivot_Wheel_*` axles along 3D polylines.
class_name KratorCaravanSpawner
extends Node3D

## how a trailer moves behind its beast: an axle on a drawbar, no sideways slip (krator/wheeled.gd)
const KBeast := preload("res://krator/kbeast.gd")
const KWheeled := preload("res://krator/wheeled.gd")

const FAUNA_PACK_CORE := "res://data/vehicles/fauna_rigged.glb"
const FAUNA_PACK_FRONTIER := "res://data/vehicles/frontier_endemic_fauna_rigged.glb"
const FAUNA_PACK_RIFT := "res://data/vehicles/rift_labyrinth_fauna_rigged.glb"
const FAUNA_PACK_ABYSS_OUTLANDS := "res://data/vehicles/abyss_outlands_fauna_rigged.glb"
const FAUNA_PACK_BEAST_RIDERS := "res://data/vehicles/beast_riders_mounts_rigged.glb"
const FAUNA_PACK_KORONA_PAINTED := "res://data/vehicles/korona_painted_fauna_rigged.glb"
const FAUNA_PACK_ANDARU_DZAGH := "res://data/vehicles/andaru_dzagh_kulanewa_fauna_rigged.glb"
const FAUNA_PACK_VOTH := "res://data/vehicles/voth_bay_fauna_rigged.glb"
const FAUNA_PACK_FARSIDE_BATTERED := "res://data/vehicles/farside_battered_fauna_rigged.glb"
const FAUNA_PACK_ANCIENT_WALKERS := "res://data/vehicles/ancient_keeper_walkers_rigged.glb"
const FAUNA_PACK_FLEETBORN := "res://data/vehicles/fleetborn_pelagic_fauna_rigged.glb"
const FAUNA_PACK_ZEIJANI_THRONE_RINGSEA := "res://data/fauna/zeijani_throne_ringsea_fauna_rigged.glb"
const FAUNA_PACK_SCYVOI := "res://data/vehicles/scyvoi_salamander_fauna_rigged.glb"

const TRAILER_PACK_FRONTIER := "res://data/vehicles/frontier_barges_wagons_artillery.glb"
const TRAILER_PACK_FELLGANG := "res://data/vehicles/fellgang_sledges_and_vardos.glb"
const TRAILER_PACK_CLUSTER1 := "res://data/vehicles/cluster1_wagons.glb"
const TRAILER_PACK_VOTH := "res://data/vehicles/voth_fleet_and_barges.glb"
const TRAILER_PACK_ETERNIA_VALLEY := "res://data/vehicles/eternia_valley_fleet.glb"
## the Rift war's carts (godot/tools/build_rift_war_carts.py): the Sultanate's gun limber, the Lizardmen war sledge
const TRAILER_PACK_RIFT_WAR := "res://data/vehicles/rift_war_carts.glb"

const FAUNA_SPECS: Dictionary = {
	# --- Pack 1: `fauna_rigged.glb` (17 wired species) ---
	"yak": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "yak",
		"tack_slots": ["Slot_Tack_Oidong", "Slot_Tack_XanaduSilkTea", "Slot_Tack_TwoHorns"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.35,
	},
	"mule": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "mule",
		"tack_slots": ["Slot_Tack_TravellerVardo", "Slot_Tack_FellDrover"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.55,
	},
	"donkey": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "donkey",
		"tack_slots": ["Slot_Tack_OreTrain", "Slot_Tack_WaterPanniers", "Slot_Tack_SaltPanniers", "Slot_Tack_QirbaFull", "Slot_Tack_QirbaEmpty"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.35,
	},
	"bactrian-camel": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "bactrian-camel",
		"tack_slots": ["Slot_Tack_YuniGuild", "Slot_Tack_XanaduCaravan"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.65,
	},
	"pack-glyptodont": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "pack-glyptodont",
		"tack_slots": ["Slot_Tack_TwoHorns", "Slot_Tack_Howdah", "Slot_Tack_WildcatSalvage", "Slot_Tack_QiblaiTithe", "Slot_Tack_XanaduHeavyVault"],
		"move_clip": "m2m/walk",
		"idle_clip": "m2m/idle_graze",
		"flying": false,
		"stride_mps": 1.05,
	},
	"water-buffalo": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "water-buffalo",
		"tack_slots": ["Slot_Tack_Dairy", "Slot_Tack_Plough", "Slot_Tack_ReedLakeChakanaPack"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.25,
	},
	"horse": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "horse",
		"tack_slots": ["Slot_Tack_Tempest", "Slot_Tack_TravellerVardo", "Slot_Tack_FellDrover", "Slot_Tack_XanaduRiding", "Slot_Tack_XanaduCataphract"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.80,
	},
	"dromedary": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "dromedary",
		"tack_slots": ["Slot_Tack_ShadadRiding", "Slot_Tack_HawiyaEmpty", "Slot_Tack_HalfLoad", "Slot_Tack_FullLoad"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.65,
	},
	"goat": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "goat",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.15,
	},
	"sheep": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "sheep",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.10,
	},
	"llama": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "llama",
		"tack_slots": ["Slot_Tack_GuariPack", "Slot_Tack_DoubleDarkOffering"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.45,
	},
	"vicuna": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "vicuna",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.75,
	},
	"hill_pony": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "hill_pony",
		"tack_slots": ["Slot_Tack_HerderTent", "Slot_Tack_PonyIronTally"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.55,
	},
	"mule_rigged": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "mule_rigged",
		"tack_slots": ["Slot_Tack_IronTally", "Slot_Tack_MuleHerderTent", "Slot_Tack_CompassBronze"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.55,
	},
	"herding_dog": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "herding_dog",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle",
		"flying": false,
		"stride_mps": 1.85,
	},
	"condor": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "condor",
		"tack_slots": [],
		"move_clip": "soar_glide",
		"idle_clip": "perch_idle",
		"flying": true,
		"stride_mps": 3.20,
	},
	"viscacha": {
		"glb_path": FAUNA_PACK_CORE,
		"node_name": "viscacha",
		"tack_slots": [],
		"move_clip": "hop",
		"idle_clip": "idle",
		"flying": false,
		"stride_mps": 0.95,
	},

	# --- Pack 2: `frontier_endemic_fauna_rigged.glb` (14) ---
	"fc_jarnhold_highland_garron": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "fc_jarnhold_highland_garron",
		"tack_slots": ["Slot_Tack_FreeClans"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.60,
	},
	"dasri_train_salt_dromedary": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "dasri_train_salt_dromedary",
		"tack_slots": ["Slot_Tack_SaltTrain"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.65,
	},
	"strongbow_basalt_mule": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "strongbow_basalt_mule",
		"tack_slots": ["Slot_Tack_LavaTubePack", "Slot_Tack_TwoHornsSupply"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.50,
	},
	"chamber_climber": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "chamber_climber",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.10,
	},
	"lodestar_moth": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "lodestar_moth",
		"tack_slots": [],
		"move_clip": "fly",
		"idle_clip": "fly",
		"flying": true,
		"stride_mps": 2.20,
	},
	"rust_crab": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "rust_crab",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle",
		"flying": false,
		"stride_mps": 0.85,
	},
	"silt_skipper": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "silt_skipper",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle",
		"flying": false,
		"stride_mps": 1.15,
	},
	"scree_runner": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "scree_runner",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.75,
	},
	"slot_glider": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "slot_glider",
		"tack_slots": [],
		"move_clip": "fly",
		"idle_clip": "idle",
		"flying": true,
		"stride_mps": 2.80,
	},
	"vapora_wader": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "vapora_wader",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.05,
	},
	"gills_salt_licker": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "gills_salt_licker",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.25,
	},
	"crater_caribou": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "crater_caribou",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.65,
	},
	"suevite_lynx": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "suevite_lynx",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle",
		"flying": false,
		"stride_mps": 1.60,
	},
	"thermal_macaque": {
		"glb_path": FAUNA_PACK_FRONTIER,
		"node_name": "thermal_macaque",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle",
		"flying": false,
		"stride_mps": 1.20,
	},

	# --- Pack 3: `rift_labyrinth_fauna_rigged.glb` (4) ---
	"dalab-lizard": {
		"glb_path": FAUNA_PACK_RIFT,
		"node_name": "dalab-lizard",
		"tack_slots": ["Slot_Tack_DalabPack", "Slot_Tack_DalabDraft"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.35,
	},
	"rift-pack-hexapod": {
		"glb_path": FAUNA_PACK_RIFT,
		"node_name": "rift-pack-hexapod",
		"tack_slots": ["Slot_Tack_LizBronzeCradle", "Slot_Tack_LizWarSledgeDraught"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.25,
	},
	"great-aurochs": {
		"glb_path": FAUNA_PACK_RIFT,
		"node_name": "great-aurochs",
		"tack_slots": ["Slot_Paint_RiteHunt"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.45,
	},
	"two-snout-mammoth": {
		"glb_path": FAUNA_PACK_RIFT,
		"node_name": "two-snout-mammoth",
		"tack_slots": ["Slot_Ochre_FuneralPaint"],
		"move_clip": "walk",
		"idle_clip": "idle_trunk_weave",
		"flying": false,
		"stride_mps": 1.15,
	},

	# --- Pack 4: `abyss_outlands_fauna_rigged.glb` (9 East Abyss, Outlands & Coyote species) ---
	"abyss_riding_lizard": {
		"glb_path": FAUNA_PACK_ABYSS_OUTLANDS,
		"node_name": "abyss_riding_lizard",
		"tack_slots": ["Slot_Tack_GeomancerSurvey", "Slot_Tack_TabistiLancer", "Slot_Tack_AbyssNomad"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.85,
	},
	"abyss_pack_lizard": {
		"glb_path": FAUNA_PACK_ABYSS_OUTLANDS,
		"node_name": "abyss_pack_lizard",
		"tack_slots": ["Slot_Tack_SaltRiceBales", "Slot_Tack_NaphthaDrums"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.30,
	},
	"abyss_marsh_emu": {
		"glb_path": FAUNA_PACK_ABYSS_OUTLANDS,
		"node_name": "abyss_marsh_emu",
		"tack_slots": ["Slot_Tack_TabistiScout"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 2.10,
	},
	"outlands_pack_ostrich": {
		"glb_path": FAUNA_PACK_ABYSS_OUTLANDS,
		"node_name": "outlands_pack_ostrich",
		"tack_slots": ["Slot_Tack_SunriseSaffronPack", "Slot_Tack_SunsetPurplePack", "Slot_Tack_HowlRelaySaddle"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 2.45,
	},
	"outlands_runnerbird": {
		"glb_path": FAUNA_PACK_ABYSS_OUTLANDS,
		"node_name": "outlands_runnerbird",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle",
		"flying": false,
		"stride_mps": 2.35,
	},
	"outlands_goldbird_phoenix": {
		"glb_path": FAUNA_PACK_ABYSS_OUTLANDS,
		"node_name": "outlands_goldbird_phoenix",
		"tack_slots": [],
		"move_clip": "soar_glide",
		"idle_clip": "perch_idle",
		"flying": true,
		"stride_mps": 3.40,
	},
	"wild_desert_coyote": {
		"glb_path": FAUNA_PACK_ABYSS_OUTLANDS,
		"node_name": "wild_desert_coyote",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle",
		"flying": false,
		"stride_mps": 1.75,
	},
	"abyss_flamingo": {
		"glb_path": FAUNA_PACK_ABYSS_OUTLANDS,
		"node_name": "abyss_flamingo",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_wade",
		"flying": false,
		"stride_mps": 1.15,
	},
	"abyss_frilled_lizard": {
		"glb_path": FAUNA_PACK_ABYSS_OUTLANDS,
		"node_name": "abyss_frilled_lizard",
		"tack_slots": [],
		"move_clip": "scurry",
		"idle_clip": "idle_alert",
		"flying": false,
		"stride_mps": 1.40,
	},

	# --- Pack 5: `beast_riders_mounts_rigged.glb` (All 13 canon Beast Rider war-mounts & pack beasts) ---
	"br_quetzalcoatlus": {
		"glb_path": FAUNA_PACK_BEAST_RIDERS,
		"node_name": "br_quetzalcoatlus",
		"tack_slots": ["Slot_Tack_MavParamount", "Slot_Tack_SkyScout"],
		"move_clip": "fly_soar",
		"idle_clip": "idle_perch",
		"flying": true,
		"stride_mps": 5.20,
	},
	"br_wingclaw_archaeopteryx": {
		"glb_path": FAUNA_PACK_BEAST_RIDERS,
		"node_name": "br_wingclaw_archaeopteryx",
		"tack_slots": ["Slot_Tack_PinnacleLance"],
		"move_clip": "fly_soar",
		"idle_clip": "idle_perch",
		"flying": true,
		"stride_mps": 4.60,
	},
	"br_nightwing_bat": {
		"glb_path": FAUNA_PACK_BEAST_RIDERS,
		"node_name": "br_nightwing_bat",
		"tack_slots": ["Slot_Tack_CaveHarness"],
		"move_clip": "fly_soar",
		"idle_clip": "idle_perch",
		"flying": true,
		"stride_mps": 4.20,
	},
	"br_giant_dragonfly": {
		"glb_path": FAUNA_PACK_BEAST_RIDERS,
		"node_name": "br_giant_dragonfly",
		"tack_slots": ["Slot_Tack_ReedSkimmer"],
		"move_clip": "fly_soar",
		"idle_clip": "idle_perch",
		"flying": true,
		"stride_mps": 6.40,
	},
	"br_giant_spider": {
		"glb_path": FAUNA_PACK_BEAST_RIDERS,
		"node_name": "br_giant_spider",
		"tack_slots": ["Slot_Tack_SilkWeaver", "Slot_Tack_VenomPack"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 2.85,
	},
	"br_ridge_raptor": {
		"glb_path": FAUNA_PACK_BEAST_RIDERS,
		"node_name": "br_ridge_raptor",
		"tack_slots": ["Slot_Tack_ThreeClawWar", "Slot_Cage_CauldronWild"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 2.60,
	},
	"br_arena_tiger": {
		"glb_path": FAUNA_PACK_BEAST_RIDERS,
		"node_name": "br_arena_tiger",
		"tack_slots": ["Slot_Tack_SabreProwler", "Slot_Cage_CauldronWild"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 2.45,
	},
	"br_threehorn_tricorn": {
		"glb_path": FAUNA_PACK_BEAST_RIDERS,
		"node_name": "br_threehorn_tricorn",
		"tack_slots": ["Slot_Tack_BatteringProw"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.55,
	},
	"br_hardshell_glyptodont": {
		"glb_path": FAUNA_PACK_BEAST_RIDERS,
		"node_name": "br_hardshell_glyptodont",
		"tack_slots": ["Slot_Tack_BreakerBarding"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.10,
	},
	"br_jungle_mammoth": {
		"glb_path": FAUNA_PACK_BEAST_RIDERS,
		"node_name": "br_jungle_mammoth",
		"tack_slots": ["Slot_Tack_WarHowdah", "Slot_Tack_TimberHaul"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.45,
	},
	"br_staghorn_beetle": {
		"glb_path": FAUNA_PACK_BEAST_RIDERS,
		"node_name": "br_staghorn_beetle",
		"tack_slots": ["Slot_Tack_ChitinSaddle"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.50,
	},
	"br_draught_millipede": {
		"glb_path": FAUNA_PACK_BEAST_RIDERS,
		"node_name": "br_draught_millipede",
		"tack_slots": ["Slot_Tack_LongcrawlerPanniers", "Slot_Tack_CapstanYoke"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.15,
	},
	"br_loyalist_land_crab": {
		"glb_path": FAUNA_PACK_BEAST_RIDERS,
		"node_name": "br_loyalist_land_crab",
		"tack_slots": ["Slot_Tack_LoyalistShellSaddle"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.30,
	},

	# --- Pack 6: `korona_painted_fauna_rigged.glb` (3 Korona & Painted Highlands fauna) ---
	"kor_silk_colony_spider": {
		"glb_path": FAUNA_PACK_KORONA_PAINTED,
		"node_name": "kor_silk_colony_spider",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_weave",
		"flying": false,
		"stride_mps": 1.15,
	},
	"kor_tepui_toad_steed": {
		"glb_path": FAUNA_PACK_KORONA_PAINTED,
		"node_name": "kor_tepui_toad_steed",
		"tack_slots": ["Slot_Tack_ReedGuideSaddle"],
		"move_clip": "walk_hop",
		"idle_clip": "idle_throat_pulse",
		"flying": false,
		"stride_mps": 1.40,
	},
	"pm_cliff_pronghorn": {
		"glb_path": FAUNA_PACK_KORONA_PAINTED,
		"node_name": "pm_cliff_pronghorn",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.95,
	},

	# --- Pack 7: `andaru_dzagh_kulanewa_fauna_rigged.glb` (5 Ash Nomads / Andarū & Dzagh-Vardzi species) ---
	"ash_runner": {
		"glb_path": FAUNA_PACK_ANDARU_DZAGH,
		"node_name": "ash_runner",
		"tack_slots": [],
		"move_clip": "walk_cycle",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 2.45,
	},
	"ash_staghorn_beetle_mount": {
		"glb_path": FAUNA_PACK_ANDARU_DZAGH,
		"node_name": "ash_staghorn_beetle_mount",
		"tack_slots": ["Slot_Tack_AshNomad"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.55,
	},
	"ash_draught_millipede_herd": {
		"glb_path": FAUNA_PACK_ANDARU_DZAGH,
		"node_name": "ash_draught_millipede_herd",
		"tack_slots": ["Slot_Tack_AshNomad"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.20,
	},
	"dv_chivalric_destrier": {
		"glb_path": FAUNA_PACK_ANDARU_DZAGH,
		"node_name": "dv_chivalric_destrier",
		"tack_slots": ["Slot_Tack_DzaghVardzi"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.85,
	},
	"dv_crookwash_tur": {
		"glb_path": FAUNA_PACK_ANDARU_DZAGH,
		"node_name": "dv_crookwash_tur",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.75,
	},

	# --- Pack 8: `voth_bay_fauna_rigged.glb` (5 Voth Bay, Drum Cauldron & Scyvoi Auxiliary species -> 70 total) ---
	"voth_elephant_bug": {
		"glb_path": FAUNA_PACK_VOTH,
		"node_name": "voth_elephant_bug",
		"tack_slots": ["Slot_Tack_VothPassengerHowdah", "Slot_Tack_CargoHollows"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 2.45,
	},
	"voth_giant_beetle": {
		"glb_path": FAUNA_PACK_VOTH,
		"node_name": "voth_giant_beetle",
		"tack_slots": ["Slot_Tack_VothCartYoke", "Slot_Tack_DrumArenaPaint"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.15,
	},
	"voth_pit_lizard": {
		"glb_path": FAUNA_PACK_VOTH,
		"node_name": "voth_pit_lizard",
		"tack_slots": ["Slot_Tack_VothHarness"],
		"move_clip": "walk",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 1.25,
	},
	"voth_cliff_racer": {
		"glb_path": FAUNA_PACK_VOTH,
		"node_name": "voth_cliff_racer",
		"tack_slots": [],
		"move_clip": "fly_flap",
		"idle_clip": "perch_idle",
		"flying": true,
		"stride_mps": 3.40,
	},
	"scyvoi_aux_fire_salamander": {
		"glb_path": FAUNA_PACK_VOTH,
		"node_name": "scyvoi_aux_fire_salamander",
		"tack_slots": ["Slot_Tack_VothAuxKhilat"],
		"move_clip": "walk",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 1.45,
	},

	# --- Pack 9: `farside_battered_fauna_rigged.glb` (7 Endemic Farside & Battered Isle species) ---
	"farside_lung_octopus": {
		"glb_path": FAUNA_PACK_FARSIDE_BATTERED,
		"node_name": "farside_lung_octopus",
		"tack_slots": [],
		"move_clip": "crawl",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 0.95,
	},
	"farside_kelp_goat": {
		"glb_path": FAUNA_PACK_FARSIDE_BATTERED,
		"node_name": "farside_kelp_goat",
		"tack_slots": ["Slot_Tack_KelpPannier", "Slot_Tack_EternianStateConvoy", "Slot_Tack_HayrantPassPack"],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 1.22,
	},
	"farside_mudfish": {
		"glb_path": FAUNA_PACK_FARSIDE_BATTERED,
		"node_name": "farside_mudfish",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 1.05,
	},
	"farside_strand_whelk": {
		"glb_path": FAUNA_PACK_FARSIDE_BATTERED,
		"node_name": "farside_strand_whelk",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_graze",
		"flying": false,
		"stride_mps": 0.55,
	},
	"farside_sea_hare": {
		"glb_path": FAUNA_PACK_FARSIDE_BATTERED,
		"node_name": "farside_sea_hare",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 0.72,
	},
	"battered_sound_seal": {
		"glb_path": FAUNA_PACK_FARSIDE_BATTERED,
		"node_name": "battered_sound_seal",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 1.18,
	},
	"battered_stack_petrel": {
		"glb_path": FAUNA_PACK_FARSIDE_BATTERED,
		"node_name": "battered_stack_petrel",
		"tack_slots": [],
		"move_clip": "fly_flap",
		"idle_clip": "perch_idle",
		"flying": true,
		"stride_mps": 3.60,
	},

	# --- Pack 10: `ancient_keeper_walkers_rigged.glb` (5 Rigged Skinned Ancient Keeper Walkers -> 82 total) ---
	"anc_watcher": {
		"glb_path": FAUNA_PACK_ANCIENT_WALKERS,
		"node_name": "anc_watcher",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "patrol_scan",
		"flying": false,
		"stride_mps": 2.30,
	},
	"anc_trooper": {
		"glb_path": FAUNA_PACK_ANCIENT_WALKERS,
		"node_name": "anc_trooper",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "patrol_scan",
		"flying": false,
		"stride_mps": 1.75,
	},
	"anc_tripod": {
		"glb_path": FAUNA_PACK_ANCIENT_WALKERS,
		"node_name": "anc_tripod",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "patrol_scan",
		"flying": false,
		"stride_mps": 2.85,
	},
	"anc_lifter": {
		"glb_path": FAUNA_PACK_ANCIENT_WALKERS,
		"node_name": "anc_lifter",
		"tack_slots": ["Slot_Tack_YusarSalvageRig"],
		"move_clip": "walk",
		"idle_clip": "patrol_scan",
		"flying": false,
		"stride_mps": 1.55,
	},
	"anc_mender": {
		"glb_path": FAUNA_PACK_ANCIENT_WALKERS,
		"node_name": "anc_mender",
		"tack_slots": [],
		"move_clip": "walk",
		"idle_clip": "patrol_scan",
		"flying": false,
		"stride_mps": 1.35,
	},

	# --- Pack 11: `fleetborn_pelagic_fauna_rigged.glb` (2 Rigged Fleet-Born & Drownlands Pelagic Species -> 84 total) ---
	"fb_click_porpoise": {
		"glb_path": FAUNA_PACK_FLEETBORN,
		"node_name": "fb_click_porpoise",
		"tack_slots": [],
		"move_clip": "swim_cycle",
		"idle_clip": "idle_stand",
		"flying": false,
		"stride_mps": 2.85,
	},
	"fb_drownlands_trench_ray": {
		"glb_path": FAUNA_PACK_FLEETBORN,
		"node_name": "fb_drownlands_trench_ray",
		"tack_slots": [],
		"move_clip": "swim_cycle",
		"idle_clip": "idle_stand",
		"flying": false,
		"stride_mps": 2.40,
	},

	# --- Pack 12: `zeijani_throne_ringsea_fauna_rigged.glb` (5 Ring Sea, Zeijani Dhelv & Throne Geothermal Species -> 89 total) ---
	"rs_giant_sea_lion": {
		"glb_path": FAUNA_PACK_ZEIJANI_THRONE_RINGSEA,
		"node_name": "rs_giant_sea_lion",
		"tack_slots": [],
		"move_clip": "galumph_walk",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 1.25,
	},
	"zeijani_cave_olm_salamander": {
		"glb_path": FAUNA_PACK_ZEIJANI_THRONE_RINGSEA,
		"node_name": "zeijani_cave_olm_salamander",
		"tack_slots": ["Slot_Tack_ZeijaniCopperPannier"],
		"move_clip": "walk_cycle",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 1.05,
	},
	"throne_maleo_geothermal_bird": {
		"glb_path": FAUNA_PACK_ZEIJANI_THRONE_RINGSEA,
		"node_name": "throne_maleo_geothermal_bird",
		"tack_slots": [],
		"move_clip": "strut_walk",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 1.15,
	},
	"rs_wild_coconut_crab": {
		"glb_path": FAUNA_PACK_ZEIJANI_THRONE_RINGSEA,
		"node_name": "rs_wild_coconut_crab",
		"tack_slots": [],
		"move_clip": "walk_cycle",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 0.90,
	},
	"islander_village_taro_pig": {
		"glb_path": FAUNA_PACK_ZEIJANI_THRONE_RINGSEA,
		"node_name": "islander_village_taro_pig",
		"tack_slots": [],
		"move_clip": "walk_cycle",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 1.15,
	},
	# --- Pack: `scyvoi_salamander_fauna_rigged.glb` (3 Scyvoi fire-salamander mounts) ---
	"scyvoi_fire_salamander_riding": {
		"glb_path": FAUNA_PACK_SCYVOI,
		"node_name": "scyvoi_fire_salamander_riding",
		"tack_slots": ["Slot_Tack_ScyvoiRiding"],
		"move_clip": "walk",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 1.70,
	},
	"scyvoi_fire_salamander_war_barded": {
		"glb_path": FAUNA_PACK_SCYVOI,
		"node_name": "scyvoi_fire_salamander_war_barded",
		"tack_slots": ["Slot_Tack_ScyvoiWarBarded"],
		"move_clip": "walk",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 1.45,
	},
	"scyvoi_fire_salamander_draught_yoke": {
		"glb_path": FAUNA_PACK_SCYVOI,
		"node_name": "scyvoi_fire_salamander_draught_yoke",
		"tack_slots": ["Slot_Tack_ScyvoiDraughtYoke"],
		"move_clip": "walk",
		"idle_clip": "idle_breathe",
		"flying": false,
		"stride_mps": 1.10,
	},
}

## `steer_lock_deg` (four-wheelers): how far the front axle is drawn turned. The vardo's is its own `steer_turn_cycle`
## clip's range (its front axle is a node, `Pivot_Axle_F`, shafts and all). The Yuni wagon and the sledge dray have no
## steering axle and no room for one (a turned front wheel goes into the bed: looked at, 2026-12-01), so theirs is 0:
## they move as wagons do, their front wheels drawn square to the body.
const TRAILER_SPECS: Dictionary = {
	# --- `frontier_barges_wagons_artillery.glb` (5 land vehicles) ---
	"jj_royal_state_howdah_cart": {
		"glb_path": TRAILER_PACK_FRONTIER,
		"node_name": "jj_royal_state_howdah_cart",
		"hitch_node": "DraftYokeHitch",
		"wheelbase_m": 3.35,
		"wheel_radius": 0.78,
		"yaw_offset": 0.0,
		"slots": [],
	},
	"ard_wheeled_bronze_mountain_gun": {
		"glb_path": TRAILER_PACK_FRONTIER,
		"node_name": "ard_wheeled_bronze_mountain_gun",
		"hitch_node": "Pivot_LimberPin",
		"wheelbase_m": 1.75,
		"wheel_radius": 0.53,
		"yaw_offset": PI,
		"slots": [],
	},
	"fc_narrow_wynd_cask_dray": {
		"glb_path": TRAILER_PACK_FRONTIER,
		"node_name": "fc_narrow_wynd_cask_dray",
		"hitch_node": "",
		"wheelbase_m": 2.25,
		"wheel_radius": 0.46,
		"yaw_offset": 0.0,
		"slots": [],
	},
	"yuni_high_wheel_caravan_wagon": {
		"glb_path": TRAILER_PACK_FRONTIER,
		"node_name": "yuni_high_wheel_caravan_wagon",
		"hitch_node": "DraftHitch",
		"wheelbase_m": 3.85,
		"wheel_radius": 0.75,
		"yaw_offset": 0.0,
		"slots": [],
	},
	"cut_marble_coal_sledge_dray": {
		"glb_path": TRAILER_PACK_FRONTIER,
		"node_name": "cut_marble_coal_sledge_dray",
		"hitch_node": "",
		"wheelbase_m": 2.65,
		"wheel_radius": 0.28,
		"yaw_offset": 0.0,
		"slots": ["Slot_Load_Marble", "Slot_Load_Coal"],
	},

	# --- `fellgang_sledges_and_vardos.glb` (2 Fellgang vehicles) ---
	"fg_traveller_bowtop_vardo": {
		"glb_path": TRAILER_PACK_FELLGANG,
		"node_name": "fg_traveller_bowtop_vardo",
		"hitch_node": "HitchSocket",
		"wheelbase_m": 2.75,
		"wheel_radius": 0.62,
		"yaw_offset": 0.0,
		"steer_lock_deg": 18.0,
		"slots": ["Slot_WinterTyreRunners", "Slot_Variant_Kradz"],
	},
	"fg_tyre_runner_ice_sledge": {
		"glb_path": TRAILER_PACK_FELLGANG,
		"node_name": "fg_tyre_runner_ice_sledge",
		"hitch_node": "HitchSocket",
		"wheelbase_m": 2.40,
		"wheel_radius": 0.35,
		"yaw_offset": 0.0,
		"slots": ["Slot_Cargo_IceBlocks", "Slot_Cargo_SaltSacks"],
	},

	# --- `cluster1_wagons.glb` (Locus / Geomancers Naphtha Tank-Wagon) ---
	"locus_naphtha_tank_wagon": {
		"glb_path": TRAILER_PACK_CLUSTER1,
		"node_name": "locus_naphtha_tank_wagon",
		"hitch_node": "DraftHitch",
		"wheelbase_m": 2.35,
		"wheel_radius": 0.54,
		"yaw_offset": 0.0,
		"slots": [],
	},

	# --- `voth_fleet_and_barges.glb` (Voth Court Gilded Litter / Palanquin) ---
	"voth_court_palanquin": {
		"glb_path": TRAILER_PACK_VOTH,
		"node_name": "voth_court_palanquin",
		"hitch_node": "BearerGrip_FL",
		"wheelbase_m": 3.76,
		"wheel_radius": 0.0,
		"yaw_offset": 0.0,
		"slots": [],
	},

	# --- `eternia_valley_fleet.glb` (Yusar Carcosa 6-Wheeled Faraday-Caged Ruin Salvage Crawler) ---
	"yusar_sixwheel_salvage_crawler": {
		"glb_path": TRAILER_PACK_ETERNIA_VALLEY,
		"node_name": "yusar_sixwheel_salvage_crawler",
		"hitch_node": "HitchSocket",
		"wheelbase_m": 4.20,
		"wheel_radius": 0.56,
		"yaw_offset": 0.0,
		"slots": ["Slot_Cargo_AncientCores"],
	},

	# --- `rift_war_carts.glb` (godot/tools/build_rift_war_carts.py) ---
	# the Sultanate's field-gun limber: spawned alone, one wheel horse in the shafts (the preset xanadu_gun_limber hitches
	# a pair on the pole instead, its `pair` key); Socket_GunPintle takes the field gun's trail eye. `wheelbase_m` is the
	# limber's origin (its axle) behind the horse's: the shafts' hitch forward of the axle less the horse's HitchSocket
	# forward of its own (the rig's test checks the two hitches meet)
	"xw_gun_limber": {
		"glb_path": TRAILER_PACK_RIFT_WAR,
		"node_name": "xw_gun_limber",
		"hitch_node": "HitchSocket_Shafts",
		"wheelbase_m": 2.02,
		"wheel_radius": 0.62,
		"yaw_offset": 0.0,
		"slots": ["Slot_Draught_Pole", "Slot_Draught_Shafts"],
	},
	# the Lizardmen war sledge on bone runners, its drawbar's tip on the draught hexapod's spreader ring
	"lzw_war_sledge": {
		"glb_path": TRAILER_PACK_RIFT_WAR,
		"node_name": "lzw_war_sledge",
		"hitch_node": "HitchSocket",
		"wheelbase_m": 4.75,
		"wheel_radius": 0.30,
		"yaw_offset": 0.0,
		"slots": [],
	},
}

const CORRIDOR_PRESETS: Dictionary = {
	"oidong_yak": {
		"fauna": "yak",
		"tack": ["Slot_Tack_Oidong"],
		"trailer": "",
		"trailer_slots": [],
	},
	"jimjam_royal_howdah": {
		"fauna": "pack-glyptodont",
		"tack": ["Slot_Tack_Howdah"],
		"trailer": "jj_royal_state_howdah_cart",
		"trailer_slots": [],
	},
	"ardent_cask_dray": {
		"fauna": "fc_jarnhold_highland_garron",
		"tack": ["Slot_Tack_FreeClans"],
		"trailer": "fc_narrow_wynd_cask_dray",
		"trailer_slots": [],
	},
	"ardent_mountain_gun": {
		"fauna": "fc_jarnhold_highland_garron",
		"tack": ["Slot_Tack_FreeClans"],
		"trailer": "ard_wheeled_bronze_mountain_gun",
		"trailer_slots": [],
	},
	"dasri_salt_train": {
		"fauna": "dasri_train_salt_dromedary",
		"tack": ["Slot_Tack_SaltTrain"],
		"trailer": "",
		"trailer_slots": [],
	},
	"yuni_high_wagon": {
		"fauna": "bactrian-camel",
		"tack": ["Slot_Tack_YuniGuild"],
		"trailer": "yuni_high_wheel_caravan_wagon",
		"trailer_slots": [],
	},
	"geomancer_oil_tanker": {
		"fauna": "bactrian-camel",
		"tack": ["Slot_Tack_YuniGuild"],
		"trailer": "locus_naphtha_tank_wagon",
		"trailer_slots": [],
	},
	"compass_bronze_mule": {
		"fauna": "mule_rigged",
		"tack": ["Slot_Tack_CompassBronze"],
		"trailer": "",
		"trailer_slots": [],
	},
	"qiblai_tithe_glyptodont": {
		"fauna": "pack-glyptodont",
		"tack": ["Slot_Tack_QiblaiTithe"],
		"trailer": "",
		"trailer_slots": [],
	},
	"cut_ore_sledge": {
		"fauna": "donkey",
		"tack": ["Slot_Tack_OreTrain"],
		"trailer": "cut_marble_coal_sledge_dray",
		"trailer_slots": ["Slot_Load_Marble"],
	},
	"fellgang_vardo": {
		"fauna": "horse",
		"tack": ["Slot_Tack_TravellerVardo"],
		"trailer": "fg_traveller_bowtop_vardo",
		"trailer_slots": [],
	},
	"fellgang_ice_sledge": {
		"fauna": "mule",
		"tack": ["Slot_Tack_FellDrover"],
		"trailer": "fg_tyre_runner_ice_sledge",
		"trailer_slots": ["Slot_Cargo_IceBlocks"],
	},
	"fellgang_drover": {
		"fauna": "mule",
		"tack": ["Slot_Tack_FellDrover"],
		"trailer": "",
		"trailer_slots": [],
	},
	"wildcat_glyptodont": {
		"fauna": "pack-glyptodont",
		"tack": ["Slot_Tack_WildcatSalvage"],
		"trailer": "",
		"trailer_slots": [],
	},
	"dalab_lizard_pack": {
		"fauna": "dalab-lizard",
		"tack": ["Slot_Tack_DalabPack"],
		"trailer": "",
		"trailer_slots": [],
	},
	"lizardmen_hexapod_pack": {
		"fauna": "rift-pack-hexapod",
		"tack": ["Slot_Tack_LizBronzeCradle"],
		"trailer": "",
		"trailer_slots": [],
	},
	# the Rift war (settlements/marches/RIFT-WAR-PROPS-SCOPE.md 3.5): the draught hexapod in its bronze-and-rawhide
	# harness drawing the war sledge from the spreader behind it (`beast_hitch`: the harness's own socket)
	"lizardmen_war_sledge": {
		"fauna": "rift-pack-hexapod",
		"tack": ["Slot_Tack_LizWarSledgeDraught"],
		"beast_hitch": "HitchSocket_SledgeTrace",
		"trailer": "lzw_war_sledge",
		"trailer_slots": [],
	},
	# the gun limber drawn by a pair on its pole (`pair`: the limber's two beast-root sockets, one horse on each; the
	# pole's tip, `trailer_hitch`, follows the point between them)
	"xanadu_gun_limber": {
		"fauna": "horse",
		"tack": ["Slot_Tack_XanaduRiding"],
		"trailer": "xw_gun_limber",
		"trailer_slots": ["Slot_Draught_Pole"],
		"pair": ["Socket_DraughtPair_L", "Socket_DraughtPair_R"],
		"trailer_hitch": "HitchSocket_PoleTip",
	},
	"xanadu_cataphract_horse": {
		"fauna": "horse",
		"tack": ["Slot_Tack_XanaduCataphract"],
		"trailer": "",
		"trailer_slots": [],
	},
	"kimr_mammoth": {
		"fauna": "two-snout-mammoth",
		"tack": ["Slot_Ochre_FuneralPaint"],
		"trailer": "",
		"trailer_slots": [],
	},
	"kimr_aurochs": {
		"fauna": "great-aurochs",
		"tack": ["Slot_Paint_RiteHunt"],
		"trailer": "",
		"trailer_slots": [],
	},
	"xanadu_silk_tea_train": {
		"fauna": "yak",
		"tack": ["Slot_Tack_XanaduSilkTea"],
		"trailer": "",
		"trailer_slots": [],
	},
	"xanadu_camel_caravan": {
		"fauna": "bactrian-camel",
		"tack": ["Slot_Tack_XanaduCaravan"],
		"trailer": "",
		"trailer_slots": [],
	},
	"xanadu_heavy_vault": {
		"fauna": "pack-glyptodont",
		"tack": ["Slot_Tack_XanaduHeavyVault"],
		"trailer": "",
		"trailer_slots": [],
	},
	"two_horns_tube_pack": {
		"fauna": "strongbow_basalt_mule",
		"tack": ["Slot_Tack_LavaTubePack"],
		"trailer": "",
		"trailer_slots": [],
	},
	"two_horns_sinter_convoy": {
		"fauna": "yak",
		"tack": ["Slot_Tack_TwoHorns"],
		"trailer": "",
		"trailer_slots": [],
	},
	"locus_lizard_patrol": {
		"fauna": "abyss_riding_lizard",
		"tack": ["Slot_Tack_GeomancerSurvey"],
		"trailer": "",
		"trailer_slots": [],
	},
	"tabisti_saltrice_train": {
		"fauna": "abyss_pack_lizard",
		"tack": ["Slot_Tack_SaltRiceBales"],
		"trailer": "",
		"trailer_slots": [],
	},
	"reedlake_buffalo_train": {
		"fauna": "water-buffalo",
		"tack": ["Slot_Tack_ReedLakeChakanaPack"],
		"trailer": "",
		"trailer_slots": [],
	},
	"coyote_ostrich_caravan": {
		"fauna": "outlands_pack_ostrich",
		"tack": ["Slot_Tack_SunriseSaffronPack"],
		"trailer": "",
		"trailer_slots": [],
	},
	"dasri_nomad_dromedary": {
		"fauna": "dromedary",
		"tack": ["Slot_Tack_FullLoad"],
		"trailer": "",
		"trailer_slots": [],
	},
	"br_longcrawler_train": {
		"fauna": "br_draught_millipede",
		"tack": ["Slot_Tack_LongcrawlerPanniers"],
		"trailer": "",
		"trailer_slots": [],
	},
	"br_mammoth_timber_convoy": {
		"fauna": "br_jungle_mammoth",
		"tack": ["Slot_Tack_TimberHaul"],
		"trailer": "",
		"trailer_slots": [],
	},
	"br_quetzal_sky_patrol": {
		"fauna": "br_quetzalcoatlus",
		"tack": ["Slot_Tack_SkyScout"],
		"trailer": "",
		"trailer_slots": [],
	},
	"br_raptor_warband": {
		"fauna": "br_ridge_raptor",
		"tack": ["Slot_Tack_ThreeClawWar"],
		"trailer": "",
		"trailer_slots": [],
	},
	"korona_toad_guide_pack": {
		"fauna": "kor_tepui_toad_steed",
		"tack": ["Slot_Tack_ReedGuideSaddle"],
		"trailer": "",
		"trailer_slots": [],
	},
	"ashnomad_beetle_patrol": {
		"fauna": "ash_staghorn_beetle_mount",
		"tack": ["Slot_Tack_AshNomad"],
		"trailer": "",
		"trailer_slots": [],
	},
	"ashnomad_millipede_train": {
		"fauna": "ash_draught_millipede_herd",
		"tack": ["Slot_Tack_AshNomad"],
		"trailer": "",
		"trailer_slots": [],
	},
	"dzagh_vardzi_destrier_retinue": {
		"fauna": "dv_chivalric_destrier",
		"tack": ["Slot_Tack_DzaghVardzi"],
		"trailer": "",
		"trailer_slots": [],
	},
	"voth_silt_strider_passenger": {
		"fauna": "voth_elephant_bug",
		"tack": ["Slot_Tack_VothPassengerHowdah"],
		"trailer": "",
		"trailer_slots": [],
	},
	"voth_silt_strider_freight": {
		"fauna": "voth_elephant_bug",
		"tack": ["Slot_Tack_CargoHollows"],
		"trailer": "",
		"trailer_slots": [],
	},
	"voth_beetle_dray_train": {
		"fauna": "voth_giant_beetle",
		"tack": ["Slot_Tack_VothCartYoke"],
		"trailer": "fc_narrow_wynd_cask_dray",
		"trailer_slots": [],
	},
	"drum_cauldron_arena_beetle": {
		"fauna": "voth_giant_beetle",
		"tack": ["Slot_Tack_DrumArenaPaint"],
		"trailer": "",
		"trailer_slots": [],
	},
	"voth_pit_lizard_wagon": {
		"fauna": "voth_pit_lizard",
		"tack": ["Slot_Tack_VothHarness"],
		"trailer": "yuni_high_wheel_caravan_wagon",
		"trailer_slots": [],
	},
	"torus_agropolitan_lizard_dray": {
		"fauna": "voth_pit_lizard",
		"tack": ["Slot_Tack_VothHarness"],
		"trailer": "fc_narrow_wynd_cask_dray",
		"trailer_slots": [],
	},
	"scyvoi_aux_salamander_patrol": {
		"fauna": "scyvoi_aux_fire_salamander",
		"tack": ["Slot_Tack_VothAuxKhilat"],
		"trailer": "",
		"trailer_slots": [],
	},
	"voth_caldera_cliff_racer_flock": {
		"fauna": "voth_cliff_racer",
		"tack": [],
		"trailer": "",
		"trailer_slots": [],
	},
	"eternia_state_convoy": {
		"fauna": "farside_kelp_goat",
		"tack": ["Slot_Tack_EternianStateConvoy"],
		"trailer": "",
		"trailer_slots": [],
	},
	"hayrant_pass_pack_train": {
		"fauna": "farside_kelp_goat",
		"tack": ["Slot_Tack_HayrantPassPack"],
		"trailer": "",
		"trailer_slots": [],
	},
	"farside_kelp_pannier_train": {
		"fauna": "farside_kelp_goat",
		"tack": ["Slot_Tack_KelpPannier"],
		"trailer": "",
		"trailer_slots": [],
	},
	"yusar_carcosa_salvage_rig": {
		"fauna": "anc_lifter",
		"tack": ["Slot_Tack_YusarSalvageRig"],
		"trailer": "yusar_sixwheel_salvage_crawler",
		"trailer_slots": ["Slot_Cargo_AncientCores"],
	},
	"yusar_lifter_patrol": {
		"fauna": "anc_lifter",
		"tack": ["Slot_Tack_YusarSalvageRig"],
		"trailer": "",
		"trailer_slots": [],
	},
	"valley_keeper_watcher_patrol": {
		"fauna": "anc_watcher",
		"tack": [],
		"trailer": "",
		"trailer_slots": [],
	},
	"valley_keeper_trooper_patrol": {
		"fauna": "anc_trooper",
		"tack": [],
		"trailer": "",
		"trailer_slots": [],
	},
	"valley_keeper_tripod_strider": {
		"fauna": "anc_tripod",
		"tack": [],
		"trailer": "",
		"trailer_slots": [],
	},
	"valley_keeper_mender_crew": {
		"fauna": "anc_mender",
		"tack": [],
		"trailer": "",
		"trailer_slots": [],
	},
	"farside_strand_octopus_hunt": {
		"fauna": "farside_lung_octopus",
		"tack": [],
		"trailer": "",
		"trailer_slots": [],
	},
	"battered_stack_petrel_flock": {
		"fauna": "battered_stack_petrel",
		"tack": [],
		"trailer": "",
		"trailer_slots": [],
	},
	"fleetborn_click_porpoise_pod": {
		"fauna": "fb_click_porpoise",
		"tack": [],
		"trailer": "",
		"trailer_slots": [],
	},
	"drownlands_trench_ray_glide": {
		"fauna": "fb_drownlands_trench_ray",
		"tack": [],
		"trailer": "",
		"trailer_slots": [],
	},
	"zeijani_tube_copper_olm_train": {
		"fauna": "zeijani_cave_olm_salamander",
		"tack": ["Slot_Tack_ZeijaniCopperPannier"],
		"trailer": "",
		"trailer_slots": [],
	},
	"ringsea_geyser_sealion_rookery": {
		"fauna": "rs_giant_sea_lion",
		"tack": [],
		"trailer": "",
		"trailer_slots": [],
	},
	"throne_maleo_sands_nesting_colony": {
		"fauna": "throne_maleo_geothermal_bird",
		"tack": [],
		"trailer": "",
		"trailer_slots": [],
	},
	"ring_isles_palm_coconut_crab_forage": {
		"fauna": "rs_wild_coconut_crab",
		"tack": [],
		"trailer": "",
		"trailer_slots": [],
	},
	"islander_village_taro_pig_drove": {
		"fauna": "islander_village_taro_pig",
		"tack": [],
		"trailer": "",
		"trailer_slots": [],
	},
}

static var _pack_cache: Dictionary = {}    # glb_path -> raw full Node3D scene
static var _proto_cache: Dictionary = {}   # "<glb_path>::<node_name>" -> pruned Node3D prototype

var active_rigs: Array = []

## THE TRACKS' FRAME. pose_along_polyline takes its track in the world's frame. A station's builder lays its tracks in the
## station's own frame, which is the world's on the station's own page and somewhere else in the open world: with `own_frame`
## the tracks (and a pole pair's `ground`) are read in this node's frame, wherever its parents stand. (2026-12-29: the Twins',
## the Catch's and the Bowl's caravans and the Devisers' pack mules stood round the open world's origin, tens of kilometres
## from their stations.)
var own_frame := false


static func make() -> Node3D:
	var spawner := new()
	spawner.name = "CaravanSpawner"
	return spawner


static func clear_cache() -> void:
	for k_v: Variant in _proto_cache.keys():
		var n: Variant = _proto_cache[k_v]
		if n is Node and is_instance_valid(n):
			(n as Node).free()
	_proto_cache.clear()
	for p_v: Variant in _pack_cache.keys():
		var pn: Variant = _pack_cache[p_v]
		if pn is Node and is_instance_valid(pn):
			(pn as Node).free()
	_pack_cache.clear()


static func _get_pack_scene(glb_path: String) -> Node3D:
	if glb_path == "" or not FileAccess.file_exists(glb_path) or KratorGalleryNav.is_lfs_pointer(glb_path):
		return null
	if not _pack_cache.has(glb_path) or not is_instance_valid(_pack_cache[glb_path]):
		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		var abs_p := ProjectSettings.globalize_path(glb_path)
		preload("res://krator/glb_mips.gd").want(state)
		if doc.append_from_file(abs_p, state) != OK:
			return null
		preload("res://krator/glb_tex_share.gd").share_file(state, abs_p)
		var sc := doc.generate_scene(state) as Node3D
		if sc == null:
			return null
		_pack_cache[glb_path] = sc
	return _pack_cache[glb_path] as Node3D


static func _accum_local_transform(ancestor: Node3D, leaf: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = leaf
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


static func _is_collider_name(nm: String) -> bool:
	var low := nm.to_lower()
	return low.ends_with("-convcolonly") or low.contains("collider")


static func _convert_colliders_to_static_bodies(root: Node3D, piece_rec: Dictionary) -> int:
	var to_convert: Array[MeshInstance3D] = []
	for n: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi != null and _is_collider_name(mi.name):
			to_convert.append(mi)
	var cnt := 0
	for mi: MeshInstance3D in to_convert:
		if mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var shape := mi.mesh.create_convex_shape()
			if shape != null:
				var sb := StaticBody3D.new()
				sb.name = "TrailerCollider_%d" % cnt
				sb.transform = _accum_local_transform(root, mi)
				sb.set_meta("krator_piece_record", piece_rec)
				var cs := CollisionShape3D.new()
				cs.shape = shape
				sb.add_child(cs)
				root.add_child(sb)
				cnt += 1
		if mi.get_parent() != null:
			mi.get_parent().remove_child(mi)
		mi.free()
	return cnt


static func _instantiate_named_entry(glb_path: String, node_name: String, convert_colliders: bool, piece_rec: Dictionary) -> Node3D:
	var cache_key := "%s::%s" % [glb_path, node_name]
	if not _proto_cache.has(cache_key) or not is_instance_valid(_proto_cache[cache_key]):
		var pack := _get_pack_scene(glb_path)
		if pack == null:
			return null
		var dup_scene := pack.duplicate() as Node3D
		if dup_scene == null:
			return null
		# a top node, as written or as the glTF reader renamed it on a clash with its wrapper ("horse2": KratorGltfNames)
		var target := KratorGltfNames.find_named(dup_scene, node_name, false) as Node3D
		if target == null:
			target = KratorGltfNames.find_named(dup_scene, node_name, true) as Node3D
		if target == null:
			dup_scene.free()
			return null
		var keep_root_name := target.name

		# Remove all sibling roots except `target` and `AnimationPlayer`
		var to_prune: Array[Node] = []
		for ch: Node in dup_scene.get_children():
			if ch != target and not (ch is AnimationPlayer):
				to_prune.append(ch)
		for pr: Node in to_prune:
			dup_scene.remove_child(pr)
			pr.free()

		# Restore canonical `Slot_*`, `HitchSocket` & `Socket_*` names where GLTFDocument appended cross-species numeric suffixes (`Slot_Tack_TwoHorns2` -> `Slot_Tack_TwoHorns`)
		for ch_n: Node in target.find_children("*", "Node3D", true, false):
			var raw_nm := String(ch_n.name)
			if raw_nm.begins_with("Slot_") or raw_nm.begins_with("HitchSocket") or raw_nm.begins_with("Socket_"):
				var end_i := raw_nm.length()
				while end_i > 0 and raw_nm.unicode_at(end_i - 1) >= 48 and raw_nm.unicode_at(end_i - 1) <= 57:
					end_i -= 1
				if end_i < raw_nm.length() and end_i > 0:
					var base_nm := raw_nm.substr(0, end_i)
					var par := ch_n.get_parent()
					if par != null and par.get_node_or_null(NodePath(base_nm)) == null:
						ch_n.name = base_nm

		# Slice `AnimationPlayer` tracks so ONLY tracks belonging to `keep_root_name` remain (0 dangling warnings!)
		var aps := dup_scene.find_children("*", "AnimationPlayer", true, false)
		if not aps.is_empty():
			var ap := aps[0] as AnimationPlayer
			var prefix_slash := keep_root_name + "/"
			var prefix_colon := keep_root_name + ":"
			for lib_nm: StringName in ap.get_animation_library_list():
				var src_lib := ap.get_animation_library(lib_nm)
				var dst_lib := AnimationLibrary.new()
				for anim_nm: StringName in src_lib.get_animation_list():
					var src_anim := src_lib.get_animation(anim_nm)
					if src_anim == null:
						continue
					var new_anim := Animation.new()
					new_anim.length = src_anim.length
					new_anim.step = src_anim.step
					var an_low := str(anim_nm).to_lower()
					var is_loop := an_low in [
						"walk", "idle_graze", "idle", "trot", "run", "graze", "couched_idle",
						"fly", "soar_glide", "flap", "perch_idle", "idle_wade", "idle_alert",
						"scurry", "howl_sit", "stalk_crouch", "frill_display", "hop", "forage",
						"alert", "bark_herd", "idle_trunk_weave", "roll_road_loop",
						"idle_perch", "fly_soar", "fly_flap", "glide", "idle_weave", "calm_sway",
						"idle_throat_pulse", "walk_hop", "swim_stroke", "bound_leap",
						"walk_cycle", "idle_breathe", "crawl", "patrol_scan",
						"idle_stand", "idle_swim", "swim_cycle", "moonpool_surface", "echolocate_click",
						"galumph_walk", "strut_walk", "peck_cycle", "sand_dig",
					] or an_low.ends_with("_loop")
					new_anim.loop_mode = Animation.LOOP_LINEAR if is_loop else Animation.LOOP_NONE
					var kept_tracks := 0
					for ti: int in range(src_anim.get_track_count()):
						var p_str := str(src_anim.track_get_path(ti))
						if p_str == keep_root_name or p_str.begins_with(prefix_slash) or p_str.begins_with(prefix_colon):
							src_anim.copy_track(ti, new_anim)
							kept_tracks += 1
					if kept_tracks > 0:
						dst_lib.add_animation(anim_nm, new_anim)
				ap.remove_animation_library(lib_nm)
				if dst_lib.get_animation_list().size() > 0:
					ap.add_animation_library(lib_nm, dst_lib)

		if convert_colliders:
			_convert_colliders_to_static_bodies(dup_scene, piece_rec)
		dup_scene.name = ("Proto_" + node_name).validate_node_name()
		_proto_cache[cache_key] = dup_scene

	var inst := (_proto_cache[cache_key] as Node3D).duplicate() as Node3D
	if inst != null:
		inst.set_meta("krator_piece_record", piece_rec)
		for n: Node in inst.find_children("*", "Node3D", true, false):
			n.set_meta("krator_piece_record", piece_rec)
	return inst


static func apply_slot_visibility(root: Node3D, active_slots: Array) -> void:
	if root == null:
		return
	var wanted := {}
	for s_v: Variant in active_slots:
		var s := str(s_v).strip_edges()
		if s != "":
			wanted[s] = true
	for n: Node in root.find_children("*", "Node3D", true, false):
		var n3 := n as Node3D
		if n3 != null and n3.name.begins_with("Slot_"):
			n3.visible = wanted.has(n3.name)
	# a slot written as a skin joint is a bone, not a node (andaru_dzagh_kulanewa's Slot_Tack_AshNomad, beast riders'
	# Slot_Cage_CauldronWild): the tack weighted to it is shown or folded away by the bone's scale
	for sk_n: Node in root.find_children("*", "Skeleton3D", true, false):
		var sk := sk_n as Skeleton3D
		for bi in sk.get_bone_count():
			var bn := sk.get_bone_name(bi)
			if bn.begins_with("Slot_"):
				var on := wanted.has(bn)
				sk.set_bone_pose_scale(bi, Vector3.ONE if on else Vector3.ONE * 0.0001)


static var _fauna_clip_libs := {}


## the animal's clips more (godot/tools/fauna_clips.py: data/vehicles/fauna_clips/<node>.glb, retargeted from Mesh2Motion's
## CC0 horse) as the library "m2m": m2m/eat, m2m/sleep, m2m/idle_stand, m2m/couch, m2m/couched, m2m/rise. Absent: nothing
## The pack-glyptodont also has m2m/walk, m2m/trot, m2m/idle, m2m/idle_graze and m2m/halt_kneel (its own heavy gait)
func _add_fauna_clips(ap: AnimationPlayer, node_name: String) -> void:
	var path := "res://data/vehicles/fauna_clips/%s.glb" % node_name
	if ap.has_animation_library("m2m") or not FileAccess.file_exists(path):
		return
	# where the animal's own tracks point ("<skeleton path>:<bone>"): the new ones point there too
	var prefix := ""
	for nm in ap.get_animation_list():
		var a0 := ap.get_animation(nm)
		if a0.get_track_count() > 0 and String(a0.track_get_path(0)).contains(":"):
			prefix = String(a0.track_get_path(0)).get_slice(":", 0)
			break
	if prefix == "":
		return
	var key := path + "|" + prefix
	if not _fauna_clip_libs.has(key):
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(path, st) != OK:
			return
		var scene := doc.generate_scene(st)
		var lib := AnimationLibrary.new()
		var src: AnimationPlayer = scene.find_child("AnimationPlayer", true, false)
		if src != null:
			for lib_name in src.get_animation_library_list():
				var from := src.get_animation_library(lib_name)
				for nm in from.get_animation_list():
					var b := from.get_animation(nm).duplicate(true) as Animation
					for ti in range(b.get_track_count()):
						var tp := String(b.track_get_path(ti))
						var bone := tp.get_slice(":", 1) if tp.contains(":") else tp.get_file()
						b.track_set_path(ti, NodePath(prefix + ":" + bone))
					b.loop_mode = Animation.LOOP_LINEAR if String(nm) in ["eat", "sleep", "idle_stand", "couched", "walk", "trot", "idle", "idle_graze"] else Animation.LOOP_NONE
					lib.add_animation(nm, b)
		scene.free()
		_fauna_clip_libs[key] = lib
	ap.add_animation_library("m2m", _fauna_clip_libs[key] as AnimationLibrary)


func spawn_fauna(species_key: String, active_slots: Array = []) -> Dictionary:
	if not FAUNA_SPECS.has(species_key):
		push_warning("KratorCaravanSpawner: unknown fauna species '%s'" % species_key)
		return {}
	var fspec := FAUNA_SPECS[species_key] as Dictionary
	var piece_rec := {
		"id": species_key,
		"name": species_key,
		"key": species_key,
		"family": "Rigged Fauna",
	}
	var root := _instantiate_named_entry(str(fspec["glb_path"]), str(fspec["node_name"]), true, piece_rec)
	if root == null:
		return {}
	root.name = ("Fauna_" + species_key).validate_node_name()
	apply_slot_visibility(root, active_slots)

	var ap: AnimationPlayer = null
	var aps := root.find_children("*", "AnimationPlayer", true, false)
	if not aps.is_empty():
		ap = aps[0] as AnimationPlayer
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		_add_fauna_clips(ap, str(fspec["node_name"]))

	# HitchSocket is a skin joint in some rigs (beast_riders_mounts_rigged, voth_bay...): Godot makes it a bone, so a
	# node lookup finds nothing and the hitch fell back to a guess; socket() gives a node on the bone
	var hitch := KratorGltfNames.socket(root, "HitchSocket")
	var idle_clip := str(fspec.get("idle_clip", "idle_graze"))
	var move_clip := str(fspec.get("move_clip", "walk"))
	if ap != null:
		if not ap.has_animation(idle_clip):
			if ap.has_animation("idle_graze"):
				idle_clip = "idle_graze"
			elif ap.has_animation("idle"):
				idle_clip = "idle"
			elif ap.get_animation_list().size() > 0:
				idle_clip = ap.get_animation_list()[0]
		if not ap.has_animation(move_clip) and ap.get_animation_list().size() > 0:
			move_clip = ap.get_animation_list()[0]
		if idle_clip != "" and ap.has_animation(idle_clip):
			ap.play(idle_clip)
			ap.advance(0.0)

	return {
		"species": species_key,
		"root": root,
		"anim_player": ap,
		"hitch_socket": hitch,
		"flying": bool(fspec.get("flying", false)),
		"move_clip": move_clip,
		"idle_clip": idle_clip,
		"stride_mps": maxf(0.25, float(fspec.get("stride_mps", 1.4))),
		"current_clip": idle_clip,
	}


func spawn_trailer(trailer_key: String, active_slots: Array = []) -> Dictionary:
	if trailer_key == "" or not TRAILER_SPECS.has(trailer_key):
		if trailer_key != "":
			push_warning("KratorCaravanSpawner: unknown trailer '%s'" % trailer_key)
		return {}
	var tspec := TRAILER_SPECS[trailer_key] as Dictionary
	var piece_rec := {
		"id": trailer_key,
		"name": trailer_key,
		"key": trailer_key,
		"family": "Caravan Trailer",
	}
	var root := _instantiate_named_entry(str(tspec["glb_path"]), str(tspec["node_name"]), true, piece_rec)
	if root == null:
		return {}
	root.name = ("Trailer_" + trailer_key).validate_node_name()
	apply_slot_visibility(root, active_slots)

	var ap: AnimationPlayer = null
	var aps := root.find_children("*", "AnimationPlayer", true, false)
	if not aps.is_empty():
		ap = aps[0] as AnimationPlayer
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL

	var h_nm := str(tspec.get("hitch_node", ""))
	var hitch_node: Node3D = root.find_child(h_nm, true, false) as Node3D if h_nm != "" else null

	var wheels: Array[Node3D] = []
	for n: Node in root.find_children("*", "Node3D", true, false):
		var n3 := n as Node3D
		if n3 == null:
			continue
		if n3.name.begins_with("Pivot_Wheel_"):
			wheels.append(n3)
	if wheels.is_empty():
		var axle := root.find_child("Pivot_Wheels", true, false) as Node3D
		if axle != null:
			wheels.append(axle)

	var collider_bodies := root.find_children("*", "StaticBody3D", true, false)
	var w_radius := maxf(0.12, float(tspec.get("wheel_radius", 0.55)))
	var yaw_offset := float(tspec.get("yaw_offset", 0.0))
	# the wheels as KWheeled reads them off the nodes (each wheel's side, axle and own radius; the axle that steers)
	var wheel_rig := KWheeled.rig_of(root, yaw_offset, w_radius, hitch_node)
	wheel_rig["steer_max"] = deg_to_rad(float(tspec.get("steer_lock_deg", 0.0)))
	return {
		"trailer": trailer_key,
		"root": root,
		"anim_player": ap,
		"hitch_node": hitch_node,
		"wheels": wheels,
		"wheelbase_m": float(tspec.get("wheelbase_m", 2.6)),
		"wheel_radius": w_radius,
		"yaw_offset": yaw_offset,
		"collider_count": collider_bodies.size(),
		# pose_along_polyline keeps the trailer's kinematic state beside this, under "kin"
		"wheel_rig": wheel_rig,
	}


func spawn_hitched_rig(preset_or_spec: Variant) -> Dictionary:
	var cfg: Dictionary = {}
	var preset_name := ""
	if preset_or_spec is String:
		preset_name = str(preset_or_spec).strip_edges()
		if CORRIDOR_PRESETS.has(preset_name):
			cfg = (CORRIDOR_PRESETS[preset_name] as Dictionary).duplicate(true)
		elif FAUNA_SPECS.has(preset_name):
			cfg = {"fauna": preset_name, "tack": [], "trailer": "", "trailer_slots": []}
		else:
			push_warning("KratorCaravanSpawner: unknown preset '%s'" % preset_name)
			return {}
	elif preset_or_spec is Dictionary:
		cfg = (preset_or_spec as Dictionary).duplicate(true)
		preset_name = str(cfg.get("preset", cfg.get("fauna", "custom")))
	else:
		return {}

	var fauna_key := str(cfg.get("fauna", ""))
	var tack: Array = cfg.get("tack", []) as Array if cfg.get("tack") is Array else []
	var trailer_key := str(cfg.get("trailer", ""))
	var trailer_slots: Array = cfg.get("trailer_slots", []) as Array if cfg.get("trailer_slots") is Array else []

	var beast := spawn_fauna(fauna_key, tack)
	if beast.is_empty():
		return {}
	# a harness may carry its own hitch (the war sledge's spreader ring), named by the preset
	var bh_nm := str(cfg.get("beast_hitch", ""))
	if bh_nm != "":
		var bh := KratorGltfNames.socket(beast["root"] as Node3D, bh_nm)   # a node, or the bone it was written as
		if bh != null:
			beast["hitch_socket"] = bh

	var rig_node := Node3D.new()
	rig_node.name = ("Rig_" + preset_name).validate_node_name()
	add_child(rig_node)
	rig_node.add_to_group(&"k_trampler")

	var beast_root := beast["root"] as Node3D
	rig_node.add_child(beast_root)

	var trl := spawn_trailer(trailer_key, trailer_slots) if trailer_key != "" else {}
	var trl_root: Node3D = null
	if not trl.is_empty():
		trl_root = trl["root"] as Node3D
		rig_node.add_child(trl_root)

	var rig := {
		"preset": preset_name,
		"container": rig_node,
		"beast": beast,
		"beast_root": beast_root,
		"trailer": trl,
		"trailer_root": trl_root,
		"loop": bool(cfg.get("loop", false)),
	}
	var pair_nm: Array = cfg.get("pair", []) as Array if cfg.get("pair") is Array else []
	if pair_nm.size() == 2 and trl_root != null:
		_hitch_pair(rig, cfg, fauna_key, tack, pair_nm)
	active_rigs.append(rig)
	return rig


## A pole pair (the preset's `pair`: the trailer's two beast-root sockets): a second beast of the same kind and tack, both
## posed abreast about the track (`pair_offsets`, from the sockets' spacing), the trailer's hitch moved to the pole's tip
## (`trailer_hitch`) and drawn from the point it has in the pair's frame (`pair_hitch`), the drawbar's length the sockets'
## distance forward of the trailer's origin. rig["beast"] stays the near (left) beast, rig["beast2"] the off one.
func _hitch_pair(rig: Dictionary, cfg: Dictionary, fauna_key: String, tack: Array, pair_nm: Array) -> void:
	var trl: Dictionary = rig["trailer"]
	var trl_root := rig["trailer_root"] as Node3D
	var sl := trl_root.find_child(str(pair_nm[0]), true, false) as Node3D
	var sr := trl_root.find_child(str(pair_nm[1]), true, false) as Node3D
	var th_nm := str(cfg.get("trailer_hitch", ""))
	var th: Node3D = trl_root.find_child(th_nm, true, false) as Node3D if th_nm != "" else trl.get("hitch_node") as Node3D
	if sl == null or sr == null or th == null:
		push_warning("KratorCaravanSpawner: %s has no pair sockets %s" % [str(trl.get("trailer", "")), str(pair_nm)])
		return
	var beast2 := spawn_fauna(fauna_key, tack)
	if beast2.is_empty():
		return
	var b2_root := beast2["root"] as Node3D
	b2_root.name = (str(b2_root.name) + "_Off").validate_node_name()
	(rig["container"] as Node3D).add_child(b2_root)
	var pl := _local_in(trl_root, sl).origin
	var pr := _local_in(trl_root, sr).origin
	var ph := _local_in(trl_root, th).origin
	var mid := (pl + pr) * 0.5
	trl["hitch_node"] = th
	trl["wheelbase_m"] = mid.z
	rig["beast2"] = beast2
	rig["beast2_root"] = b2_root
	rig["pair_offsets"] = [Vector3(pl.x - mid.x, 0.0, 0.0), Vector3(pr.x - mid.x, 0.0, 0.0)]
	rig["pair_hitch"] = Vector3(ph.x - mid.x, ph.y, ph.z - mid.z)


## n's transform in top's frame, composed by hand (works before the rig is in the tree)
static func _local_in(top: Node3D, n: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = n
	while cur != null and cur != top:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


static func _sample_polyline(pts: PackedVector3Array, dist_s: float, loop_path: bool = false) -> Dictionary:
	var n := pts.size()
	if n == 0:
		return {"pos": Vector3.ZERO, "tan": Vector3(0.0, 0.0, 1.0)}
	if n == 1:
		return {"pos": pts[0], "tan": Vector3(0.0, 0.0, 1.0)}

	var total := 0.0
	var seg_lens := PackedFloat32Array()
	seg_lens.resize(n - 1)
	for i: int in range(n - 1):
		var d := pts[i].distance_to(pts[i + 1])
		seg_lens[i] = d
		total += d
	if total <= 1e-5:
		return {"pos": pts[0], "tan": Vector3(0.0, 0.0, 1.0)}

	var s := fposmod(dist_s, total) if loop_path else clampf(dist_s, 0.0, total)
	var acc := 0.0
	for i: int in range(n - 1):
		var sl := seg_lens[i]
		if sl <= 1e-6:
			continue
		if s <= acc + sl or i == n - 2:
			var u := clampf((s - acc) / sl, 0.0, 1.0)
			var p := pts[i].lerp(pts[i + 1], u)
			var dir := (pts[i + 1] - pts[i]) / sl
			return {"pos": p, "tan": dir}
		acc += sl
	var last_dir := (pts[n - 1] - pts[n - 2]).normalized()
	if last_dir.length_squared() < 0.25:
		last_dir = Vector3(0.0, 0.0, 1.0)
	return {"pos": pts[n - 1], "tan": last_dir}


static func _set_node_world_or_local(n: Node3D, xf: Transform3D) -> void:
	if n == null:
		return
	if n.is_inside_tree():
		n.global_transform = xf
	else:
		var p := n.get_parent()
		if p is Node3D:
			n.transform = (p as Node3D).transform.affine_inverse() * xf
		else:
			n.transform = xf


static func _get_node_world_or_local_pos(n: Node3D, stop_at: Node3D = null) -> Vector3:
	if n == null:
		return Vector3.ZERO
	if n.is_inside_tree():
		return n.global_position
	var xf := Transform3D.IDENTITY
	var cur: Node = n
	while cur != null and cur != stop_at:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf.origin


## a transform of the track's frame, given to a node of a rig
func _put(n: Node3D, xf: Transform3D) -> void:
	_set_node_world_or_local(n, global_transform * xf if own_frame and is_inside_tree() and n != null and n.is_inside_tree() else xf)


## where a node of a rig stands, in the track's frame
func _where(n: Node3D, stop_at: Node3D) -> Vector3:
	var p := _get_node_world_or_local_pos(n, stop_at)
	return to_local(p) if own_frame and is_inside_tree() and n != null and n.is_inside_tree() else p


## Advances a spawned beast's AnimationPlayer by hand: its move clip at a rate set by the speed, its idle when still
func _advance_beast_anim(beast: Dictionary, speed_mps: float, dt: float) -> void:
	var ap := beast.get("anim_player") as AnimationPlayer
	if ap == null or not is_instance_valid(ap):
		return
	var moving := absf(speed_mps) >= 0.05
	var flying := bool(beast.get("flying", false))
	var target_clip := "fly" if (flying and ap.has_animation("fly")) else (str(beast.get("move_clip", "walk")) if moving else str(beast.get("idle_clip", "idle_graze")))
	if str(beast.get("current_clip", "")) != target_clip and target_clip != "" and ap.has_animation(target_clip):
		ap.play(target_clip, 0.20)
		beast["current_clip"] = target_clip
	elif not ap.is_playing() and target_clip != "" and ap.has_animation(target_clip):
		ap.play(target_clip)
		beast["current_clip"] = target_clip
	# (the ground its own clip covers, measured: KBeast.CLIP_MS)
	var stride := maxf(0.25, KBeast.walk_clip_ms(str(beast.get("species", "")), float(beast.get("stride_mps", 1.4))))
	var anim_rate := clampf(absf(speed_mps) / stride, 0.55, 2.25) if moving else 1.0
	if dt > 0.0:
		ap.advance(dt * anim_rate)


func pose_along_polyline(rig: Dictionary, pts_3d: PackedVector3Array, dist_s: float, speed_mps: float, dt: float) -> void:
	if rig.is_empty() or pts_3d.is_empty():
		return
	var beast: Dictionary = rig.get("beast", {}) as Dictionary
	var beast_root := rig.get("beast_root") as Node3D
	if beast_root == null or not is_instance_valid(beast_root):
		return

	var loop_path := bool(rig.get("loop", false))
	var b_sample := _sample_polyline(pts_3d, dist_s, loop_path)
	var b_pos := b_sample["pos"] as Vector3
	var b_tan := b_sample["tan"] as Vector3
	var horiz_len := Vector2(b_tan.x, b_tan.z).length()
	var b_yaw := atan2(b_tan.x, b_tan.z) if horiz_len > 1e-5 else 0.0
	var b_pitch := atan2(b_tan.y, maxf(horiz_len, 1e-4))
	var b_basis := Basis(Vector3.UP, b_yaw) * Basis(Vector3.RIGHT, -b_pitch)
	# a pole pair (_hitch_pair): the track is the point between the two, each beast abreast of it on its own ground
	# (rig["ground"], a Callable(x, z) -> y in the track's frame, when the caller gives one)
	var pair: Array = rig.get("pair_offsets", []) as Array
	var beast2: Dictionary = rig.get("beast2", {}) as Dictionary
	var b2_root := rig.get("beast2_root") as Node3D
	if pair.size() == 2 and b2_root != null and is_instance_valid(b2_root):
		var ground: Callable = rig.get("ground", Callable()) as Callable
		var roots := [beast_root, b2_root]
		for i in 2:
			var bp := b_pos + Basis(Vector3.UP, b_yaw) * (pair[i] as Vector3)
			if ground.is_valid():
				bp.y = float(ground.call(bp.x, bp.z))
			_put(roots[i] as Node3D, Transform3D(b_basis, bp))
		_advance_beast_anim(beast2, speed_mps, dt)
	else:
		_put(beast_root, Transform3D(b_basis, b_pos))

	# Advance rigged fauna AnimationPlayer manually (`walk` / `fly` / `idle_graze`)
	_advance_beast_anim(beast, speed_mps, dt)

	# The hitched trailer is wheeled (krator/wheeled.gd): its fixed axle follows the beast's hitch point at the drawbar's
	# length and rolls only along its own heading, so it comes round a turn inside the beast's line and never slides
	# sideways; each `Pivot_Wheel_*` turns by what it rolled, and a wagon's front axle steers toward the hitch.
	var trl_root := rig.get("trailer_root") as Node3D
	var trl: Dictionary = rig.get("trailer", {}) as Dictionary
	if trl_root == null or not is_instance_valid(trl_root) or trl.is_empty():
		return

	var wb := maxf(0.8, float(trl.get("wheelbase_m", 2.6)))
	# (the track `wheelbase_m` behind the beast still gives the trailer its ground height and the road's pitch)
	var t_sample := _sample_polyline(pts_3d, dist_s - wb, loop_path)
	var t_pos := t_sample["pos"] as Vector3

	var hitch_sock := beast.get("hitch_socket") as Node3D
	var container := rig.get("container") as Node3D
	var hitch_world := _where(hitch_sock, container) if hitch_sock != null else (b_pos + b_basis.z * 0.45 + Vector3(0.0, 1.15, 0.0))
	if rig.has("pair_hitch") and b2_root != null:
		# the pole's tip: the point it has between the pair, in the pair's frame
		hitch_world = b_pos + b_basis * (rig["pair_hitch"] as Vector3)

	var wrig: Dictionary = trl.get("wheel_rig", {}) as Dictionary
	var axle_fwd := float(wrig.get("axle_fwd", 0.0))
	var kin: Dictionary = trl.get("kin", {}) as Dictionary
	if kin.is_empty():
		# the drawbar's length: on a straight the trailer's origin rides `wheelbase_m` behind the beast's, as it always has
		var origin_to_hitch := wb + Vector2(hitch_world.x - b_pos.x, hitch_world.z - b_pos.z).dot(Vector2(sin(b_yaw), cos(b_yaw)))
		var w_rad := maxf(0.12, float(trl.get("wheel_radius", 0.55)))
		if bool(wrig.get("four", false)):
			var front_fwd := float(wrig["front_fwd"])
			kin = KWheeled.new_wagon(origin_to_hitch - front_fwd, front_fwd - axle_fwd, float(wrig.get("front_radius", w_rad)), float(wrig.get("track", 1.4)), float(wrig.get("radius", w_rad)))
		else:
			kin = KWheeled.new_trailer(origin_to_hitch - axle_fwd, float(wrig.get("radius", w_rad)), float(wrig.get("track", 1.4)))
		trl["kin"] = kin
	if KWheeled.needs_seat(kin, hitch_world):
		# first placement, or a jump along the track: straight behind the hitch, in line with its place on the track
		var seat_dir := hitch_world - t_pos
		KWheeled.seat(kin, hitch_world, atan2(seat_dir.x, seat_dir.z) if Vector2(seat_dir.x, seat_dir.z).length() > 1e-4 else b_yaw)
	else:
		KWheeled.step(kin, hitch_world, dt, b_yaw)
	var t_yaw := float(kin["yaw"])
	var axle_pos := kin["pos"] as Vector3
	t_pos = Vector3(axle_pos.x - sin(t_yaw) * axle_fwd, t_pos.y, axle_pos.z - cos(t_yaw) * axle_fwd)

	# Ground height from the track, pitching the drawbar mildly toward the terrain/yoke slope
	var to_hitch := hitch_world - t_pos
	var h_xz := Vector2(to_hitch.x, to_hitch.z).length()
	var t_tan := t_sample["tan"] as Vector3
	var t_horiz := Vector2(t_tan.x, t_tan.z).length()
	var road_pitch := atan2(t_tan.y, maxf(t_horiz, 1e-4))
	# Couple drawbar pitch subtly toward the beast hitch elevation delta relative to nominal yoke height
	var hitch_local_y := 0.85
	var trl_hitch := trl.get("hitch_node") as Node3D
	if trl_hitch != null:
		hitch_local_y = trl_hitch.position.y
	var dy_drawbar := (hitch_world.y - (t_pos.y + hitch_local_y))
	var drawbar_pitch := clampf(atan2(dy_drawbar, maxf(h_xz, 0.8)), -0.35, 0.35)
	var final_pitch := lerpf(road_pitch, road_pitch + drawbar_pitch * 0.45, 1.0)
	var yaw_off := float(trl.get("yaw_offset", 0.0))
	var pitch_sign := -1.0 if absf(yaw_off) < 1.5 else 1.0
	var t_basis := Basis(Vector3.UP, t_yaw + yaw_off) * Basis(Vector3.RIGHT, pitch_sign * final_pitch)
	_put(trl_root, Transform3D(t_basis, t_pos))

	# Each wheel turns by the distance it rolled over its own radius (backwards when backing, the outer wheel more in a turn)
	KWheeled.spin_wheels(kin, wrig)

	# (a pack's `roll_road_loop` turns wheels and axle by the clock, against the distance rolled: it plays only on a rig
	# with no wheel nodes, where it works the sledge's brake claw)
	var t_ap := trl.get("anim_player") as AnimationPlayer
	if t_ap != null and is_instance_valid(t_ap) and (wrig.get("wheels", []) as Array).is_empty() and dt > 0.0 and absf(speed_mps) >= 0.05:
		if t_ap.has_animation("roll_road_loop") and not t_ap.is_playing():
			t_ap.play("roll_road_loop")
		if t_ap.is_playing():
			t_ap.advance(dt)
