# KratorItemCatalog: Shared Physical Prop, Modular Pan-Cultural Cargo & Storage Container Registry (`res://krator/item_catalog.gd`).
# Generalizes SkywatchItemCatalog across all Godot-native settlements and streamed open-world regions:
#   - Auto-indexes all 520+ character props in `res://data/characters/props.json` so any `fig.detach_prop_slot()`
#     return string (`mapped_prop_id`) can be spawned directly onto benches, altars, market stalls, or shelves!
#   - Loads pan-cultural generic trade parcels (`res://data/props/trade/<id>.glb`) and bulk containers
#     (`res://data/props/trade/container_<kind>.glb`) at exact 1:1 metre scale with `(0, 0, 0)` resting plane (`min_y = 0.000 m`),
#     preserving standardized `Socket_Emblem_Front`, `Socket_Seal_Top`, and `Socket_Flourish_Tie` attachment sockets!
#   - Dynamically brands any generic cargo parcel or bulk container for ANY settlement/corridor culture using swappable
#     modular emblems, wax/lead/ivory seals, and cordage flourishes from `res://data/props/trade/cultural_packaging_kit.glb`!
class_name KratorItemCatalog
extends RefCounted

const TRADE_PROPS_DIR := "res://data/props/trade"
const CULTURAL_PACKAGING_GLB := "res://data/props/trade/cultural_packaging_kit.glb"
const CHAR_PROPS_DIR := "res://data/characters/pieces/props"
const CHAR_PROPS_JSON := "res://data/characters/props.json"

const PACKAGING_CULTURE_ALIASES: Dictionary = {
	"jimjam": "jimjam",
	"skywatch": "jimjam",
	"xanadu": "xanadu",
	"xanadu_expats": "xanadu",
	"theodiga": "xanadu",
	"oidong": "oidong",
	"historians": "oidong",
	"history_monks": "oidong",
	"longsong": "oidong",
	"izani": "izani",
	"iziz": "izani",
	"dilihan": "izani",
	"ardent": "ardent",
	"freeclans": "ardent",
	"free_clans": "ardent",
	"rustic_clansmen": "ardent",
	"iron_republic": "iron_republic",
	"roketstad": "iron_republic",
	"dasri": "dasri",
	"esper": "dasri",
	"solta": "dasri",
	"catch": "dasri",
	"twins": "dasri",
	"catch_twins_caravaneers": "dasri",
	"lizardmen": "lizardmen",
	"dalab": "dalab",
	"dalabites": "dalab",
	"fellgangs": "fellgangs",
	"boatmurder": "fellgangs",
	"bandits": "fellgangs",
	"kimr": "kimr",
	"sasquatch": "sasquatch",
	"khaayken": "sasquatch",
	"leng": "sasquatch",
	"guari": "guari",
	"tiguantin": "guari",
	"qori": "guari",
	"puna": "guari",
	"hill_talei": "hill_talei",
	"hill-talei": "hill_talei",
	"ausari": "hill_talei",
	"talei": "hill_talei",
	"tartessian": "hill_talei",
	"resinmongers": "resinmongers",
	"resinmonger": "resinmongers",
	"rrezinmongarz": "resinmongers",
	"mantis": "resinmongers",
	"resinmonger_estates": "resinmongers",
	"yuni": "yuni",
	"verge": "yuni",
	"aggis": "yuni",
	"emmo": "yuni",
	"geomancers": "geomancers",
	"geomancer": "geomancers",
	"locus": "geomancers",
	"mungo": "geomancers",
	"siphon": "geomancers",
	"loom_chasms": "geomancers",
	"qiblai": "qiblai",
	"compass_hills": "compass_hills",
	"compasshills": "compass_hills",
	"compass": "compass_hills",
	"coyote": "coyote",
	"coyote_men": "coyote",
	"coyotes": "coyote",
	"eastabyss": "eastabyss",
	"east_abyss": "eastabyss",
	"eastern_abyssal": "eastabyss",
	"ibisen": "eastabyss",
	"tabisti": "tabisti",
	"liikofi": "tabisti",
	"reedlake": "reedlake",
	"reed_lake": "reedlake",
	"two_horns": "two_horns",
	"twohorns": "two_horns",
	"beast_riders": "beast_riders",
	"beast_rider": "beast_riders",
	"beastriders": "beast_riders",
	"mav": "beast_riders",
	"painted_men": "painted_men",
	"painted": "painted_men",
	"payntja": "painted_men",
	"korona": "korona",
	"korona_tribes": "korona",
	"hoar_table": "korona",
	"toad_men": "korona",
	"silkhead": "silkhead",
	"ashnomad": "ashnomad",
	"ash_nomads": "ashnomad",
	"ash-nomads": "ashnomad",
	"ash": "ashnomad",
	"andaru": "andaru",
	"lesser_throne": "andaru",
	"dzagh_vardzi": "dzagh_vardzi",
	"dzagh-vardzi": "dzagh_vardzi",
	"vardzieti": "dzagh_vardzi",
	"dzagh": "dzagh_vardzi",
	"kulanewa": "kulanewa",
	"kuruneva": "kulanewa",
	"suurgild": "kulanewa",
	"suudme": "kulanewa",
	"voth": "voth",
	"chichani": "voth",
	"tzintzun": "voth",
	"almua": "voth",
	"blitrit": "voth",
	"azoth": "voth",
	"dhelv": "zeijani",
	"zeijani": "zeijani",
	"zeydanin": "zeijani",
	"islanders": "islanders",
	"kautoa": "islanders",
	"sikau": "islanders",
	"hikau": "islanders",
	"valapo": "islanders",
	"hetanini": "islanders",
	"hookfleet": "hookfleet",
	"port_mira": "hookfleet",
	"hykkousoi": "hykkousoi",
	"ys": "hykkousoi",
	"ring_sea_pirates": "ring_sea_pirates",
	"ring_sea_mariners": "ring_sea_pirates",
	"noahs_regret": "ring_sea_pirates",
	"drum_vinvolk": "drum_vinvolk",
	"drum": "drum_vinvolk",
	"vinvolk": "drum_vinvolk",
	"voth_arcologies": "drum_vinvolk",
	"torus_rinkvolk": "torus_rinkvolk",
	"torus": "torus_rinkvolk",
	"rinkvolk": "torus_rinkvolk",
	"forest_ring": "torus_rinkvolk",
	"sw_arcology": "sw_arcology",
	"eternian": "eternian",
	"eternal_state": "eternian",
	"sanctum": "eternian",
	"lux": "eternian",
	"tone": "eternian",
	"farport": "eternian",
	"hayrant": "hayrant",
	"utari": "hayrant",
	"mirabilis": "hayrant",
	"kep_kotan": "hayrant",
	"farside": "farside",
	"ma_we": "farside",
	"battered_isle": "battered_isle",
	"battered": "battered_isle",
	"yusar_wheel": "yusar_wheel",
	"yusar": "yusar_wheel",
	"shumar": "yusar_wheel",
	"carcosa": "yusar_wheel",
	"wheel": "yusar_wheel",
	"cflit_qbon": "cflit_qbon",
	"fleet_born": "cflit_qbon",
	"fleetborn": "cflit_qbon",
	"qdip_cwad": "cflit_qbon",
	"deep_ward": "cflit_qbon",
	"arcoforte": "cflit_qbon",
	"shore_kin": "shore_kin",
	"shorekin": "shore_kin",
	"half_divers": "shore_kin",
	"mercenaries": "iron_republic",
	"free_company": "iron_republic",
	"republican": "iron_republic",
	"screamers": "fellgangs",
	"marr": "izani",
	"pylon": "izani",
	"talia": "izani",
	"shell": "izani",
	"eidolon": "izani",
	"scyvoi": "beast_riders",
	"borunsa": "beast_riders",
	"talovolci": "ardent",
	"vrivolci": "ardent",
	"free_giants": "ardent",
	"glazier": "oidong",
	"glaziers": "oidong",
	"laitwal": "oidong",
	"warden": "kimr",
	"kraghoul": "kimr",
	"extraplanar": "compass_hills",
}

const BASE_CONTAINER_SPECS: Dictionary = {
	"grain_bin": {
		"label": "Banded Granary Bin", "cat_proto": "generic_trade_bin", "trade_glb": "container_grain_bin",
		"size": Vector3(1.05, 0.86, 1.05), "cap_m3": 0.64, "cap_kg": 480.0, "tare_kg": 38.0,
	},
	"banded_barrel": {
		"label": "Iron-Hooped Provision Cask", "cat_proto": "generic_trade_barrel", "trade_glb": "container_banded_barrel",
		"size": Vector3(0.68, 0.88, 0.68), "cap_m3": 0.22, "cap_kg": 240.0, "tare_kg": 24.0,
	},
	"slatted_crate": {
		"label": "Stamped Cargo Crate", "cat_proto": "", "trade_glb": "container_slatted_crate",
		"size": Vector3(0.92, 0.72, 0.76), "cap_m3": 0.36, "cap_kg": 380.0, "tare_kg": 26.0,
	},
	"optic_strongbox": {
		"label": "Brass-Bound Optical & Almanac Chest", "cat_proto": "", "trade_glb": "container_optic_strongbox",
		"size": Vector3(0.86, 0.56, 0.58), "cap_m3": 0.16, "cap_kg": 260.0, "tare_kg": 32.0,
	},
	"corded_bale": {
		"label": "Corded Caravan Fibre Bale", "cat_proto": "job_bales", "trade_glb": "container_corded_bale",
		"size": Vector3(0.96, 0.68, 0.74), "cap_m3": 0.44, "cap_kg": 220.0, "tare_kg": 10.0,
	},
	"larder_chest": {
		"label": "Carved Household Pantry Larder", "cat_proto": "generic_trade_larder", "trade_glb": "container_larder_chest",
		"size": Vector3(0.88, 0.84, 0.62), "cap_m3": 0.30, "cap_kg": 220.0, "tare_kg": 28.0,
	},
	"fuel_rick": {
		"label": "Stacked Charcoal & Cedar Fuel Rick", "cat_proto": "hl_rus_woodpile", "trade_glb": "container_fuel_rick",
		"size": Vector3(1.15, 0.78, 0.82), "cap_m3": 0.68, "cap_kg": 320.0, "tare_kg": 18.0,
	},
	"treasury_coffer": {
		"label": "Seal Subsidy Strongbox", "cat_proto": "", "trade_glb": "container_treasury_coffer",
		"size": Vector3(0.76, 0.52, 0.52), "cap_m3": 0.11, "cap_kg": 420.0, "tare_kg": 44.0,
	},
	"matted_salt_bale": {
		"label": "Palm-Matted Solta Salt Bale", "cat_proto": "solta_salt_bale_matted", "trade_glb": "matted_salt_bale",
		"size": Vector3(0.56, 0.34, 0.34), "cap_m3": 0.065, "cap_kg": 75.0, "tare_kg": 3.5,
	},
	"stone_honey_jar_crate": {
		"label": "Sealed Stone Tower-Honey Jar Crate", "cat_proto": "guari_trade_honey_jar_rack", "trade_glb": "stone_honey_jar_crate",
		"size": Vector3(0.50, 0.38, 0.44), "cap_m3": 0.068, "cap_kg": 64.0, "tare_kg": 12.0,
	},
	"sulfur_block_stack": {
		"label": "Lesser-Throne Volcanic Sulfur Block Stack", "cat_proto": "", "trade_glb": "sulfur_block_stack",
		"size": Vector3(0.48, 0.34, 0.44), "cap_m3": 0.062, "cap_kg": 92.0, "tare_kg": 6.5,
	},
	"iron_bloom_tally_bundle": {
		"label": "Strapped Hill Talei Iron-Bloom & Tally Bundle", "cat_proto": "htalei_trade_iron_bloom_tally", "trade_glb": "iron_bloom_tally_bundle",
		"size": Vector3(0.52, 0.26, 0.38), "cap_m3": 0.052, "cap_kg": 140.0, "tare_kg": 6.5,
	},
	"frankincense_resin_sack": {
		"label": "Sewn Camel Sack of Hojari Frankincense Tears", "cat_proto": "mantis_work_resin_sorting_mat", "trade_glb": "frankincense_resin_sack",
		"size": Vector3(0.46, 0.36, 0.40), "cap_m3": 0.060, "cap_kg": 28.0, "tare_kg": 1.8,
	},
	"petroleum_naphtha_drum": {
		"label": "Riveted Locus Petroleum Naphtha Drum", "cat_proto": "", "trade_glb": "petroleum_naphtha_drum", "culture": "geomancers",
		"size": Vector3(0.42, 0.48, 0.42), "cap_m3": 0.055, "cap_kg": 44.0, "tare_kg": 8.5,
	},
	"bitumen_pitch_keg": {
		"label": "Coopered Abyssal Bitumen & Caulking Pitch Keg", "cat_proto": "", "trade_glb": "bitumen_pitch_keg", "culture": "geomancers",
		"size": Vector3(0.40, 0.44, 0.40), "cap_m3": 0.048, "cap_kg": 52.0, "tare_kg": 6.0,
	},
	"rare_earth_carboy_crate": {
		"label": "Straw-Cushioned Rare-Earth Acid Leach Carboy", "cat_proto": "", "trade_glb": "rare_earth_carboy_crate", "culture": "geomancers",
		"size": Vector3(0.48, 0.46, 0.44), "cap_m3": 0.062, "cap_kg": 38.0, "tare_kg": 9.5,
	},
	"machine_wax_ingot_crate": {
		"label": "Pit-Head 04 Stamped Machine-Wax Ingot Crate", "cat_proto": "", "trade_glb": "machine_wax_ingot_crate", "culture": "yuni",
		"size": Vector3(0.50, 0.30, 0.38), "cap_m3": 0.045, "cap_kg": 42.0, "tare_kg": 5.5,
	},
	"lodestone_cushioned_basket": {
		"label": "Zero-Iron Fluxgrass & Cork Lodestone Basket", "cat_proto": "", "trade_glb": "lodestone_cushioned_basket", "culture": "compass_hills",
		"size": Vector3(0.46, 0.36, 0.44), "cap_m3": 0.042, "cap_kg": 68.0, "tare_kg": 5.0,
	},
	"superconductor_cryo_case": {
		"label": "Ancient-Alloy Insulated Superconductor Cryo Case", "cat_proto": "", "trade_glb": "superconductor_cryo_case", "culture": "yuni",
		"size": Vector3(0.52, 0.32, 0.38), "cap_m3": 0.036, "cap_kg": 56.0, "tare_kg": 14.0,
	},
	"spinner_cord_cable_reel": {
		"label": "Flanged Loom-Chasm Spinner-Cord Cable Reel", "cat_proto": "", "trade_glb": "spinner_cord_cable_reel", "culture": "geomancers",
		"size": Vector3(0.46, 0.44, 0.42), "cap_m3": 0.050, "cap_kg": 48.0, "tare_kg": 7.5,
	},
	"electrics_dynamo_crate": {
		"label": "Yuni Guild Copper-Wound Dynamo Armature Crate", "cat_proto": "", "trade_glb": "electrics_dynamo_crate", "culture": "yuni",
		"size": Vector3(0.54, 0.38, 0.42), "cap_m3": 0.058, "cap_kg": 72.0, "tare_kg": 11.0,
	},
	"mini_procrastinator": {
		"label": "Order Portable Mini-Procrastinator Chrono-Engine", "cat_proto": "", "trade_glb": "mini_procrastinator", "culture": "oidong",
		"size": Vector3(0.56, 0.62, 0.48), "cap_m3": 0.082, "cap_kg": 68.0, "tare_kg": 34.0,
	},
	"theodiga_deviser_artifact_crate": {
		"label": "Paktong-Bound Theodiga Deviser Artifact Salvage Crate", "cat_proto": "", "trade_glb": "theodiga_deviser_artifact_crate", "culture": "xanadu",
		"size": Vector3(0.585, 0.464, 0.44), "cap_m3": 0.068, "cap_kg": 86.0, "tare_kg": 16.0,
	},
	"theodiga_reagent_case": {
		"label": "Brass-Bound Theodiga Alchemical & Chrono Reagent Case", "cat_proto": "", "trade_glb": "theodiga_reagent_case", "culture": "xanadu",
		"size": Vector3(0.52, 0.42, 0.38), "cap_m3": 0.048, "cap_kg": 42.0, "tare_kg": 10.5,
	},
	"chapterhouse_sutra_crate": {
		"label": "Wax-Sealed Longsong Chapterhouse Sutra Dispatch Crate", "cat_proto": "", "trade_glb": "chapterhouse_sutra_crate", "culture": "oidong",
		"size": Vector3(0.54, 0.38, 0.40), "cap_m3": 0.056, "cap_kg": 54.0, "tare_kg": 8.0,
	},
	"salt_block": {
		"label": "Crystalline Solta Hopper-Halite & Palm-Bast Bale", "cat_proto": "solta_salt_bale_matted", "trade_glb": "salt_block", "culture": "dasri",
		"size": Vector3(0.38, 0.28, 0.30), "cap_m3": 0.032, "cap_kg": 48.0, "tare_kg": 1.6,
	},
	"tea_chest": {
		"label": "Pewter-Seamed & Rattan-Bound Xanadui Brick-Tea Chest", "cat_proto": "", "trade_glb": "tea_chest", "culture": "xanadu",
		"size": Vector3(0.44, 0.36, 0.36), "cap_m3": 0.046, "cap_kg": 34.0, "tare_kg": 4.2,
	},
	"saltrice_reed_sack": {
		"label": "Plaited Totora-Reed & Awayo Abyssal Saltrice Sack", "cat_proto": "", "trade_glb": "saltrice_reed_sack", "culture": "reedlake",
		"size": Vector3(0.44, 0.46, 0.38), "cap_m3": 0.056, "cap_kg": 45.0, "tare_kg": 2.2,
	},
	"ostrich_plume_case_bale": {
		"label": "Slatted Coyote Outlands Ostrich-Plume Transit Case", "cat_proto": "", "trade_glb": "ostrich_plume_case_bale", "culture": "coyote",
		"size": Vector3(0.54, 0.34, 0.36), "cap_m3": 0.048, "cap_kg": 18.0, "tare_kg": 5.0,
	},
	"emerald_turquoise_ore_box": {
		"label": "Bronze-Strapped Kām-Hau Emerald & Turquoise Schist Ore Box", "cat_proto": "", "trade_glb": "emerald_turquoise_ore_box", "culture": "coyote",
		"size": Vector3(0.46, 0.28, 0.36), "cap_m3": 0.038, "cap_kg": 76.0, "tare_kg": 7.5,
	},
	"saffron_lichen_dye_bale": {
		"label": "Divided Wicker Saffron-Stigma & Orchil-Lichen Dye Bale", "cat_proto": "", "trade_glb": "saffron_lichen_dye_bale", "culture": "tabisti",
		"size": Vector3(0.48, 0.34, 0.38), "cap_m3": 0.048, "cap_kg": 26.0, "tare_kg": 3.4,
	},
	"date_dragonblood_fardel": {
		"label": "Palm-Matted Pressed Date & Dragon's-Blood Resin Fardel", "cat_proto": "", "trade_glb": "date_dragonblood_fardel", "culture": "two_horns",
		"size": Vector3(0.48, 0.36, 0.38), "cap_m3": 0.050, "cap_kg": 42.0, "tare_kg": 2.8,
	},
	"spider_silk_hawser_reel": {
		"label": "Bone-Bushed Golden-Cable & Gossamer Spider-Silk Hawser Reel", "cat_proto": "", "trade_glb": "spider_silk_hawser_reel", "culture": "silkhead",
		"size": Vector3(0.48, 0.44, 0.42), "cap_m3": 0.052, "cap_kg": 32.0, "tare_kg": 6.0,
	},
	"mineral_pigment_tus_pack": {
		"label": "Five-Earth Ochre & Celadonite Cakes w/ Pinyon-Pitch Tus Pack", "cat_proto": "", "trade_glb": "mineral_pigment_tus_pack", "culture": "painted_men",
		"size": Vector3(0.46, 0.36, 0.38), "cap_m3": 0.044, "cap_kg": 38.0, "tare_kg": 3.8,
	},
	"korona_reagent_herb_bale": {
		"label": "Rattan-Pressed Rainbowfan, Orchil & Numbthorn Reagent Bale", "cat_proto": "", "trade_glb": "korona_reagent_herb_bale", "culture": "korona",
		"size": Vector3(0.50, 0.36, 0.38), "cap_m3": 0.050, "cap_kg": 24.0, "tare_kg": 3.0,
	},
	"canyon_poison_and_plum_gourds": {
		"label": "Cradled Ember-Plum & Rock-Bottle Poison Gourd Carrier", "cat_proto": "", "trade_glb": "canyon_poison_and_plum_gourds", "culture": "beast_riders",
		"size": Vector3(0.46, 0.38, 0.40), "cap_m3": 0.052, "cap_kg": 36.0, "tare_kg": 5.5,
	},
	"combtree_honey_wax_firkin": {
		"label": "Rattan-Hooped Combtree Honey & Hex-Beeswax Firkin", "cat_proto": "", "trade_glb": "combtree_honey_wax_firkin", "culture": "beast_riders",
		"size": Vector3(0.40, 0.44, 0.40), "cap_m3": 0.046, "cap_kg": 54.0, "tare_kg": 5.8,
	},
	"ironwood_arena_beast_cage": {
		"label": "Bronze-Barred Ironwood Drum Cauldron Arena Beast Cage", "cat_proto": "", "trade_glb": "ironwood_arena_beast_cage", "culture": "beast_riders",
		"size": Vector3(0.58, 0.46, 0.46), "cap_m3": 0.095, "cap_kg": 68.0, "tare_kg": 18.0,
	},
	"chitin_scute_bale": {
		"label": "Rawhide-Corded Staghorn Chitin Scute Bale", "cat_proto": "ashnomad_trade_chitin_bundle", "trade_glb": "chitin_scute_bale", "culture": "ashnomad",
		"size": Vector3(0.52, 0.36, 0.40), "cap_m3": 0.058, "cap_kg": 46.0, "tare_kg": 4.2,
	},
	"grub_wine_carboy_crate": {
		"label": "Straw-Cushioned Ash-Grub Wine & Rheolith Carboy Crate", "cat_proto": "ashnomad_trade_grub_wine_crate", "trade_glb": "grub_wine_carboy_crate", "culture": "andaru",
		"size": Vector3(0.48, 0.44, 0.40), "cap_m3": 0.052, "cap_kg": 48.0, "tare_kg": 8.0,
	},
	"mepe_qvevri_wax_amphora": {
		"label": "Beeswax-Sealed Mep'e-Qvevri Amber Wine Amphora", "cat_proto": "dzagh_vardzi_trade_qvevri_rack", "trade_glb": "mepe_qvevri_wax_amphora", "culture": "dzagh_vardzi",
		"size": Vector3(0.42, 0.48, 0.42), "cap_m3": 0.048, "cap_kg": 54.0, "tare_kg": 11.0,
	},
	"nephrite_weregild_crate": {
		"label": "Madder-Padded Emerald Nephrite Weregild Slab Crate", "cat_proto": "dzagh_vardzi_trade_nephrite_crate", "trade_glb": "nephrite_weregild_crate", "culture": "dzagh_vardzi",
		"size": Vector3(0.54, 0.36, 0.40), "cap_m3": 0.050, "cap_kg": 115.0, "tare_kg": 9.5,
	},
	"valgevask_bell_ingot_chest": {
		"label": "Bog-Oak Uncrowned Valge-Vask Bell Ingot Strongbox", "cat_proto": "kulanewa_trade_valgevask_chest", "trade_glb": "valgevask_bell_ingot_chest", "culture": "kulanewa",
		"size": Vector3(0.50, 0.34, 0.38), "cap_m3": 0.044, "cap_kg": 135.0, "tare_kg": 12.0,
	},
	"ampala_tablet_coffer": {
		"label": "Suurgild Ampala-Kiri Clay-Envelope & Amber Seal Coffer", "cat_proto": "kulanewa_trade_ampala_coffer", "trade_glb": "ampala_tablet_coffer", "culture": "kulanewa",
		"size": Vector3(0.48, 0.32, 0.36), "cap_m3": 0.040, "cap_kg": 58.0, "tare_kg": 8.5,
	},
	"blitrit_purple_dye_vat_cask": {
		"label": "Bronze-Hooped Vothic Blïtrit Imperial Purple Dye Vat Cask", "cat_proto": "", "trade_glb": "blitrit_purple_dye_vat_cask", "culture": "voth",
		"size": Vector3(0.44, 0.48, 0.44), "cap_m3": 0.056, "cap_kg": 62.0, "tare_kg": 9.5,
	},
	"bay_murex_royal_dye_amphora": {
		"label": "Reed-Cradled Almua Bay Murex Royal Dye Amphora", "cat_proto": "", "trade_glb": "bay_murex_royal_dye_amphora", "culture": "voth",
		"size": Vector3(0.42, 0.50, 0.42), "cap_m3": 0.050, "cap_kg": 54.0, "tare_kg": 10.5,
	},
	"throne_clove_cacao_fardel": {
		"label": "Palm-Matted Lesser-Throne Clove & Vothic Cacao Fardel", "cat_proto": "", "trade_glb": "throne_clove_cacao_fardel", "culture": "voth",
		"size": Vector3(0.50, 0.36, 0.40), "cap_m3": 0.054, "cap_kg": 38.0, "tare_kg": 3.2,
	},
	"drum_mushroom_vault_crate": {
		"label": "Rail-Gusseted Drum Subterranean Alecap Mushroom Vault Crate", "cat_proto": "", "trade_glb": "drum_mushroom_vault_crate", "culture": "drum_vinvolk",
		"size": Vector3(0.52, 0.38, 0.42), "cap_m3": 0.060, "cap_kg": 44.0, "tare_kg": 7.5,
	},
	"voth_obsidian_marble_slab_cradle": {
		"label": "Bronze-Strapped Vothic Obsidian & Sanctuary Green-Marble Slab Cradle", "cat_proto": "", "trade_glb": "voth_obsidian_marble_slab_cradle", "culture": "voth",
		"size": Vector3(0.56, 0.40, 0.42), "cap_m3": 0.062, "cap_kg": 148.0, "tare_kg": 14.0,
	},
	"lux_celadon_porcelain_jar_crate": {
		"label": "Straw-Cushioned Lux Crackle-Glazed Celadon Porcelain Jar Crate", "cat_proto": "", "trade_glb": "lux_celadon_porcelain_jar_crate", "culture": "eternian",
		"size": Vector3(0.50, 0.40, 0.42), "cap_m3": 0.058, "cap_kg": 64.0, "tare_kg": 11.0,
	},
	"tone_champagne_urushi_case": {
		"label": "Gilt-Cornered State-Black Urushi Tone Sparkling Champagne Case", "cat_proto": "", "trade_glb": "tone_champagne_urushi_case", "culture": "eternian",
		"size": Vector3(0.52, 0.36, 0.38), "cap_m3": 0.048, "cap_kg": 46.0, "tare_kg": 9.5,
	},
	"eternian_mulberry_paper_ream_bale": {
		"label": "Bronze-Strapped Sanctum Mulberry Census-Paper Ream Bale", "cat_proto": "", "trade_glb": "eternian_mulberry_paper_ream_bale", "culture": "eternian",
		"size": Vector3(0.50, 0.36, 0.40), "cap_m3": 0.056, "cap_kg": 52.0, "tare_kg": 4.5,
	},
	"jimjam_alabaster_onyx_tracery_crate": {
		"label": "A-Frame Padded Alabaster & Banded State-Black Onyx Tracery Crate", "cat_proto": "", "trade_glb": "jimjam_alabaster_onyx_tracery_crate", "culture": "eternian",
		"size": Vector3(0.56, 0.42, 0.42), "cap_m3": 0.064, "cap_kg": 142.0, "tare_kg": 14.5,
	},
	"farside_kelp_potash_coral_lime_barrel": {
		"label": "Rattan-Hooped Farside Wineweed Kelp-Potash & Calcined Coral-Lime Barrel", "cat_proto": "", "trade_glb": "farside_kelp_potash_coral_lime_barrel", "culture": "farside",
		"size": Vector3(0.42, 0.48, 0.42), "cap_m3": 0.050, "cap_kg": 58.0, "tare_kg": 7.0,
	},
	"mirabilis_hv_insulator_saltpeter_crate": {
		"label": "Birch-Lined Mirabilis HV Porcelain Insulator & Kep Saltpeter Crate", "cat_proto": "", "trade_glb": "mirabilis_hv_insulator_saltpeter_crate", "culture": "hayrant",
		"size": Vector3(0.54, 0.40, 0.42), "cap_m3": 0.060, "cap_kg": 74.0, "tare_kg": 10.5,
	},
	"yusar_cybernetics_energy_cell_rack": {
		"label": "Shock-Mounted Yusar Cybernetic Actuator & Voltaic Ley-Cell Rack", "cat_proto": "", "trade_glb": "yusar_cybernetics_energy_cell_rack", "culture": "yusar_wheel",
		"size": Vector3(0.52, 0.38, 0.40), "cap_m3": 0.052, "cap_kg": 68.0, "tare_kg": 12.0,
	},
	"paktong_ingot_nephrite_cradle": {
		"label": "Nephrite-Cradled Fleet-Born Paktong (Cu-Ni-Zn) Ingot Stack", "cat_proto": "", "trade_glb": "paktong_ingot_nephrite_cradle", "culture": "cflit_qbon",
		"size": Vector3(0.54, 0.34, 0.40), "cap_m3": 0.052, "cap_kg": 165.0, "tare_kg": 14.0,
	},
	"frost_coral_brine_carboy": {
		"label": "Paktong-Caged Emissive Frost-Coral Sea-Brine Carboy", "cat_proto": "", "trade_glb": "frost_coral_brine_carboy", "culture": "cflit_qbon",
		"size": Vector3(0.46, 0.48, 0.46), "cap_m3": 0.056, "cap_kg": 52.0, "tare_kg": 9.5,
	},
	"golden_sea_byssus_skein_bale": {
		"label": "Pandan-Pressed Golden Sea-Byssus Skein & Sève-Bleue Batik Bale", "cat_proto": "", "trade_glb": "golden_sea_byssus_skein_bale", "culture": "shore_kin",
		"size": Vector3(0.52, 0.38, 0.40), "cap_m3": 0.058, "cap_kg": 34.0, "tare_kg": 3.8,
	},
	"pearl_nacre_ambergris_strongbox": {
		"label": "Paktong-Bound Drift-Teak Pearl, Ambergris & Brucite Marine-Soap Chest", "cat_proto": "", "trade_glb": "pearl_nacre_ambergris_strongbox", "culture": "cflit_qbon",
		"size": Vector3(0.50, 0.36, 0.38), "cap_m3": 0.048, "cap_kg": 62.0, "tare_kg": 11.5,
	},
	"pycnandra_nickel_bioash_cask": {
		"label": "Fireclay-Lined Pycnandra & Tealcoppice Nickel Bio-Ash Cask", "cat_proto": "", "trade_glb": "pycnandra_nickel_bioash_cask", "culture": "shore_kin",
		"size": Vector3(0.44, 0.48, 0.44), "cap_m3": 0.054, "cap_kg": 76.0, "tare_kg": 9.0,
	},
	"zeijani_alecap_fungal_crock_rack": {
		"label": "Zero-Iron Woven Tuff-Reed & Copper-Banded Glazed Alecap Crock Rack", "cat_proto": "", "trade_glb": "zeijani_alecap_fungal_crock_rack", "culture": "zeijani",
		"size": Vector3(0.50, 0.40, 0.42), "cap_m3": 0.056, "cap_kg": 58.0, "tare_kg": 9.5,
	},
	"zeijani_silbaru_silver_tuff_coffer": {
		"label": "Carved Cream-Tuff & Bronze-Pinned Silbaru Silver Ingot Strongbox", "cat_proto": "", "trade_glb": "zeijani_silbaru_silver_tuff_coffer", "culture": "zeijani",
		"size": Vector3(0.50, 0.34, 0.38), "cap_m3": 0.046, "cap_kg": 168.0, "tare_kg": 18.0,
	},
	"kautoa_shell_money_pearl_chest": {
		"label": "Carved Sumba Hardwood Chest w/ Nacre Inlay, Pearls & Shell-Money Coils", "cat_proto": "", "trade_glb": "kautoa_shell_money_pearl_chest", "culture": "islanders",
		"size": Vector3(0.50, 0.36, 0.38), "cap_m3": 0.048, "cap_kg": 64.0, "tare_kg": 11.0,
	},
	"islander_hinggi_tapa_cloth_bale": {
		"label": "Sennit-Lashed Bale of Indigo Hinggi Ikat & Bark Tapa Cloth Rolls", "cat_proto": "", "trade_glb": "islander_hinggi_tapa_cloth_bale", "culture": "islanders",
		"size": Vector3(0.54, 0.38, 0.40), "cap_m3": 0.060, "cap_kg": 38.0, "tare_kg": 3.6,
	},
	"valapo_charcoal_iron_bloom_cradle": {
		"label": "Bamboo & Hardwood Carrying Cradle of Valapo Forged Charcoal-Iron Blooms", "cat_proto": "", "trade_glb": "valapo_charcoal_iron_bloom_cradle", "culture": "islanders",
		"size": Vector3(0.54, 0.32, 0.40), "cap_m3": 0.050, "cap_kg": 152.0, "tare_kg": 8.5,
	},
	"port_mira_ranjrum_cask_pallet": {
		"label": "Brass-Stenciled Coopered Ranjrum Hogshead Casks on Dunnage Chocks", "cat_proto": "", "trade_glb": "port_mira_ranjrum_cask_pallet", "culture": "hookfleet",
		"size": Vector3(0.56, 0.42, 0.44), "cap_m3": 0.068, "cap_kg": 88.0, "tare_kg": 14.0,
	},
	"hookfleet_salvage_alloy_bundle": {
		"label": "Chain-Lashed Torch-Cut Ancient Ship-Plate & Cupronickel Pipe Bundle", "cat_proto": "", "trade_glb": "hookfleet_salvage_alloy_bundle", "culture": "hookfleet",
		"size": Vector3(0.56, 0.34, 0.40), "cap_m3": 0.054, "cap_kg": 162.0, "tare_kg": 11.0,
	},
	"throne_wild_ranj_resin_fardel": {
		"label": "Fumarole-Cured Wild Ranj Bark Quills & Amber Resin Fardel", "cat_proto": "", "trade_glb": "throne_wild_ranj_resin_fardel", "culture": "andaru",
		"size": Vector3(0.50, 0.36, 0.38), "cap_m3": 0.050, "cap_kg": 36.0, "tare_kg": 3.2,
	},
	"pirate_prize_plunder_sea_chest": {
		"label": "Iron-Strapped Corsair Sea Chest Overflowing w/ Captured Bullion & Prize Ledgers", "cat_proto": "", "trade_glb": "pirate_prize_plunder_sea_chest", "culture": "ring_sea_pirates",
		"size": Vector3(0.52, 0.38, 0.40), "cap_m3": 0.052, "cap_kg": 124.0, "tare_kg": 16.0,
	},
	"smuggler_false_bottom_amphora_crate": {
		"label": "Slatted Olive-Amphora Crate w/ Pried False Lower Compartment & BT-10 Phials", "cat_proto": "", "trade_glb": "smuggler_false_bottom_amphora_crate", "culture": "ring_sea_pirates",
		"size": Vector3(0.50, 0.44, 0.42), "cap_m3": 0.058, "cap_kg": 66.0, "tare_kg": 12.5,
	},
	"scr_deaddrop_bloodwood_ghostpipe_bundle": {
		"label": "Liana-Lashed Screamer Dead-Drop Bloodwood & Ghostpipe Gourd Bundle", "cat_proto": "", "trade_glb": "scr_deaddrop_bloodwood_ghostpipe_bundle", "culture": "screamers",
		"size": Vector3(0.50, 0.365, 0.38), "cap_m3": 0.048, "cap_kg": 42.0, "tare_kg": 4.5,
	},
	"bdt_ol_cache_plunder_sack_and_ransom_crate": {
		"label": "Iron-Strapped Outlaw Ransom Crate & Corded Plunder Sack", "cat_proto": "", "trade_glb": "bdt_ol_cache_plunder_sack_and_ransom_crate", "culture": "bandits",
		"size": Vector3(0.52, 0.42, 0.41), "cap_m3": 0.064, "cap_kg": 68.0, "tare_kg": 11.5,
	},
	"marr_rrom_puncheon_cask": {
		"label": "Charred-Oak Marr Rrom Puncheon Cask", "cat_proto": "", "trade_glb": "marr_rrom_puncheon_cask", "culture": "marr",
		"size": Vector3(0.48, 0.46, 0.41), "cap_m3": 0.032, "cap_kg": 34.0, "tare_kg": 6.5,
	},
	"dilihan_potash_salt_cask": {
		"label": "Tin-Hooped Salpan Potash & Salt Cask", "cat_proto": "", "trade_glb": "dilihan_potash_salt_cask", "culture": "dilihan",
		"size": Vector3(0.44, 0.48, 0.44), "cap_m3": 0.028, "cap_kg": 38.0, "tare_kg": 6.0,
	},
	"eidolon_sky_poppy_ampoule_crate": {
		"label": "Straw-Packed Eidolon Sky-Poppy Ampoule Crate", "cat_proto": "", "trade_glb": "eidolon_sky_poppy_ampoule_crate", "culture": "dilihan",
		"size": Vector3(0.51, 0.36, 0.41), "cap_m3": 0.018, "cap_kg": 16.0, "tare_kg": 4.5,
	},
	"hykkousoi_murex_nacre_amphora_crate": {
		"label": "Rope-Slung Murex Dye & Nacre Amphora Crate", "cat_proto": "", "trade_glb": "hykkousoi_murex_nacre_amphora_crate", "culture": "hykkousoi",
		"size": Vector3(0.49, 0.43, 0.37), "cap_m3": 0.040, "cap_kg": 30.0, "tare_kg": 7.0,
	},
	"scyvoi_myrrh_and_felt_bale": {
		"label": "Felt-Wrapped Scyvoi Myrrh & Kuren Felt Bale", "cat_proto": "", "trade_glb": "scyvoi_myrrh_and_felt_bale", "culture": "scyvoi",
		"size": Vector3(0.50, 0.39, 0.37), "cap_m3": 0.040, "cap_kg": 30.0, "tare_kg": 3.0,
	},
	"talovolci_scinropos_hawser_coil": {
		"label": "Tarred Scinropos Lung-Skin Hawser Coil", "cat_proto": "", "trade_glb": "talovolci_scinropos_hawser_coil", "culture": "talovolci",
		"size": Vector3(0.50, 0.33, 0.46), "cap_m3": 0.042, "cap_kg": 34.0, "tare_kg": 2.0,
	},
	"vrivolci_nitre_saltpeter_cask": {
		"label": "Cork-Oak West-Crater Nitre & Saltpeter Cask", "cat_proto": "", "trade_glb": "vrivolci_nitre_saltpeter_cask", "culture": "vrivolci",
		"size": Vector3(0.44, 0.48, 0.44), "cap_m3": 0.048, "cap_kg": 58.0, "tare_kg": 8.0,
	},
	"glazier_leaded_moonglass_crate": {
		"label": "Straw-Bedded Leaded Moonglass Pane Crate", "cat_proto": "", "trade_glb": "glazier_leaded_moonglass_crate", "culture": "glaziers",
		"size": Vector3(0.54, 0.44, 0.40), "cap_m3": 0.052, "cap_kg": 68.0, "tare_kg": 9.5,
	},
	"warden_mist_tea_and_saffron_pannier": {
		"label": "Wallhemp Cliff Pannier of Mist-Tea & Saffron", "cat_proto": "", "trade_glb": "warden_mist_tea_and_saffron_pannier", "culture": "warden",
		"size": Vector3(0.50, 0.43, 0.38), "cap_m3": 0.038, "cap_kg": 24.0, "tare_kg": 3.5,
	},
	"kraghoul_melinbru_and_obsidian_cask": {
		"label": "Salvage-Hooped Melinbru Cask & Obsidian Pack", "cat_proto": "", "trade_glb": "kraghoul_melinbru_and_obsidian_cask", "culture": "kraghoul",
		"size": Vector3(0.50, 0.39, 0.40), "cap_m3": 0.036, "cap_kg": 32.0, "tare_kg": 6.0,
	},
	"shipyard_hull_rib_keel_bundle": {
		"label": "Shipyard Bent-Oak & Cedar Hull-Rib & Keel Timber Bundle", "cat_proto": "", "trade_glb": "shipyard_hull_rib_keel_bundle", "culture": "islanders",
		"size": Vector3(1.18, 0.42, 0.56), "cap_m3": 0.160, "cap_kg": 115.0, "tare_kg": 9.5,
	},
}

static var _char_prop_specs_loaded: bool = false
static var _char_prop_specs: Dictionary = {}   # prop_id -> Dictionary from props.json
static var _packaging_loaded: bool = false
static var _packaging_parts: Dictionary = {}   # node_name ("Emblem_jimjam", etc.) -> Array[Dictionary {mesh, xform, mat}]
static var _shared_default: KratorItemCatalog = null
## how each cargo prop shows an amount (godot/krator/CARGO.md); written by the prop builders
const CARGO_AMOUNTS_JSON := "res://data/props/trade/cargo_amounts.json"
const CARGO_GAP := 0.02
## the size a storage container's sample of each good is drawn at, whatever the amount
const STORE_SAMPLE_SCALE := 0.72
static var _cargo_rules: Dictionary = {}
static var _cargo_rules_read: bool = false

# The trade goods, by their canonical ids (openworld/trade-gemini.json `per_good`, 118; and the sim's own `cookingoil` and
# `petroleum`), each to the cargo prop that carries it (res://data/props/trade/<prop>.glb). `fallback` is the generic
# container drawn while a good's own prop is not built yet (the scope: MASTER-SCOPE-INDEX.md, "Unimplemented Trade Goods").
# The oils are two goods: petroleum (the table's `oil`, "crude oil & petrol", a fuel) is the riveted naphtha drum,
# cooking oil (a food: the sim split `oil` into `cookingoil` and `petroleum`, claude/sim-master-1203 7ac2954e4) the glazed
# jar crate. godot/tools/build_trade_goods_wave.py builds the goods it lists; godot/tests/trade_goods_map_test.gd checks this.
const CANONICAL_TRADE_GOOD_MAP: Dictionary = {
	"cordage": {"prop": "spinner_cord_cable_reel", "kg_m3": 500},
	"paper": {"prop": "palm_paper_ream", "kg_m3": 700},
	"cloth": {"prop": "kalamkari_cloth_bolt", "kg_m3": 450},
	"cotton": {"prop": "cotton_bale", "kg_m3": 400},
	"dried-fruit": {"prop": "date_dragonblood_fardel", "kg_m3": 700},
	"reagent": {"prop": "korona_reagent_herb_bale", "kg_m3": 700},
	"tea": {"prop": "ord_viridian_tea_brick_stack", "fallback": "tea_chest", "kg_m3": 350},
	"cacao": {"prop": "throne_clove_cacao_fardel", "kg_m3": 550},
	"incense": {"prop": "frankincense_resin_sack", "kg_m3": 500},
	"spice-tropical": {"prop": "throne_clove_cacao_fardel", "kg_m3": 450},
	"dye-tropical": {"prop": "bay_murex_royal_dye_amphora", "kg_m3": 600},
	"spice-highland": {"prop": "saffron_lichen_dye_bale", "kg_m3": 200},
	"dye-temperate": {"prop": "blitrit_purple_dye_vat_cask", "kg_m3": 600},
	"pearls": {"prop": "pearl_nacre_ambergris_strongbox", "kg_m3": 1500},
	"wine": {"prop": "mepe_qvevri_wax_amphora", "kg_m3": 990},
	"silk": {"prop": "silk_bolt_stack", "fallback": "container_corded_bale", "kg_m3": 350},
	"ria-amber": {"prop": "north_rim_amber_strongbox", "kg_m3": 700, "unit_kg": 1.0},
	"frost-coral": {"prop": "frost_coral_brine_carboy", "kg_m3": 600, "unit_kg": 5.0},
	"ranjrum": {"prop": "port_mira_ranjrum_cask_pallet", "kg_m3": 950},
	"champagne": {"prop": "tone_champagne_urushi_case", "kg_m3": 990},
	"qiviut": {"prop": "qiviut_fleece_bale", "kg_m3": 250},
	"archaeotech": {"prop": "theodiga_deviser_artifact_crate", "kg_m3": 800, "unit_kg": 10.0},
	"iron": {"prop": "iron_bloom_tally_bundle", "kg_m3": 4000},
	"bronze": {"prop": "bronze_ingot_stack", "kg_m3": 4800},
	"paktong": {"prop": "paktong_ingot_nephrite_cradle", "kg_m3": 5000},
	"magnets": {"prop": "lodestone_cushioned_basket", "kg_m3": 3000},
	"nickel": {"prop": "pycnandra_nickel_bioash_cask", "kg_m3": 4500},
	"rare-earth": {"prop": "rare_earth_carboy_crate", "kg_m3": 2500},
	"sulfur": {"prop": "sulfur_block_stack", "kg_m3": 1100},
	"salt": {"prop": "salt_block", "kg_m3": 1200},
	"saltpeter": {"prop": "mirabilis_hv_insulator_saltpeter_crate", "kg_m3": 1100},
	"pitch-tar": {"prop": "bitumen_pitch_keg", "kg_m3": 1100},
	"potash": {"prop": "farside_kelp_potash_coral_lime_barrel", "kg_m3": 1000},
	"machine-wax": {"prop": "machine_wax_ingot_crate", "kg_m3": 900},
	"silver": {"prop": "zeijani_silbaru_silver_tuff_coffer", "kg_m3": 5000},
	# gold is bullion (T7, godot/tools/trade_goods_t7.py; settlements/xanadu/GOLD-PROPS-SCOPE.md 8): the assay court's 1 kg bars
	# on a tray (a stack: each bar its own 1 kg of fine gold), and the bullion road's sealed chest (a twin, 40 bars). kg_m3 is
	# bars packed in a chest's felt well, about 70 % of solid gold's 19,300. placer_gold_pouch stays the placer dust's prop
	# (Skywatch's placer_gold item draws it; its rule names gold, so it is drawn by its own id too)
	"gold": {"prop": "xau_bullion_bar_stack", "fallback": "placer_gold_pouch", "kg_m3": 13500},
	"gems": {"prop": "emerald_turquoise_ore_box", "kg_m3": 1800},
	"scrap": {"prop": "ancient_salvage_crate", "kg_m3": 900},
	"isle-spice": {"prop": "throne_wild_ranj_resin_fardel", "kg_m3": 450, "unit_kg": 20.0},
	"electrics": {"prop": "electrics_dynamo_crate", "kg_m3": 800, "unit_kg": 30.0},
	"fungal": {"prop": "zeijani_alecap_fungal_crock_rack", "kg_m3": 500, "unit_kg": 2.0},
	"porcelain": {"prop": "lux_celadon_porcelain_jar_crate", "kg_m3": 250, "unit_kg": 1.2},
	"superconductors": {"prop": "superconductor_cryo_case", "kg_m3": 1500, "unit_kg": 10.0},
	"energy-cells": {"prop": "yusar_cybernetics_energy_cell_rack", "kg_m3": 1800, "unit_kg": 8.0},
	"cybernetics": {"prop": "yusar_cybernetics_energy_cell_rack", "kg_m3": 500, "unit_kg": 2.0},
	"books": {"prop": "chapterhouse_sutra_crate", "kg_m3": 550, "unit_kg": 1.5},
	"lenses": {"prop": "crown_flint_lens_case", "kg_m3": 350, "unit_kg": 3.0},
	"lung-salt": {"prop": "goldroot_bundle", "kg_m3": 1100},
	"food": {"prop": "rice_sack", "kg_m3": 750},
	"marble": {"prop": "voth_obsidian_marble_slab_cradle", "kg_m3": 2000},
	"alabaster": {"prop": "jimjam_alabaster_onyx_tracery_crate", "kg_m3": 1600},
	"nephrite-jade": {"prop": "nephrite_weregild_crate", "kg_m3": 2000},
	"mounts": {"prop": "ironwood_arena_beast_cage", "kg_m3": 100, "unit_kg": 450.0, "moves": "walks"},
	"oil": {"prop": "petroleum_naphtha_drum", "kg_m3": 850},
	"petroleum": {"prop": "petroleum_naphtha_drum", "kg_m3": 850},
	"cookingoil": {"prop": "cookingoil_jar_crate", "kg_m3": 920},
	"ship-timber": {"prop": "naval_spar_ship_timber_cradle", "kg_m3": 600},
	"coal": {"prop": "coal_hopper_barge_basket", "kg_m3": 830},
	"fireclay": {"prop": "refractory_fireclay_crucible_crate", "kg_m3": 1200},
	"alkali": {"prop": "catch_alkali_natron_keg", "kg_m3": 1100},
	"timber": {"prop": "joinery_timber_plank_stack", "kg_m3": 550},
	"peat": {"prop": "footfall_malting_peat_bale", "kg_m3": 400},
	"copper": {"prop": "copper_ingot_oxhide_stack", "kg_m3": 5000},
	"zinc": {"prop": "zinc_brass_spelter_bar_crate", "kg_m3": 4000},
	"gunpowder": {"prop": "corned_gunpowder_hazard_keg", "kg_m3": 950},
	"silica-sand": {"prop": "washed_silica_cullet_sack", "kg_m3": 1550},
	"clay": {"prop": "potters_clay_pug_bale", "kg_m3": 1800},
	"brick": {"prop": "jimjam_silt_brick_pallet", "kg_m3": 1600, "unit_kg": 3.2},
	"tin": {"prop": "stamped_tin_pig_bundle", "kg_m3": 4500},
	"lacquersap": {"prop": "lacquer_sap_tapping_cask", "kg_m3": 1020},
	"lacquer": {"prop": "refined_lacquer_jar_crate", "kg_m3": 1080},
	"lacquerware": {"prop": "lacquerware_padded_chest", "kg_m3": 380},
	"sugar": {"prop": "cane_sugarloaf_manna_crate", "fallback": "container_slatted_crate", "kg_m3": 800},
	"whiskey": {"prop": "charred_oak_whiskey_cask", "fallback": "container_banded_barrel", "kg_m3": 950},
	"coffee": {"prop": "roasted_coffee_burlap_sack", "fallback": "container_corded_bale", "kg_m3": 550},
	"rum": {"prop": "naval_molasses_rum_puncheon", "fallback": "container_banded_barrel", "kg_m3": 950},
	"wool": {"prop": "highland_wool_fleece_bale", "fallback": "container_corded_bale", "kg_m3": 300},
	"tobacco": {"prop": "cured_tobacco_leaf_hogshead", "fallback": "container_banded_barrel", "kg_m3": 300},
	"scotch": {"prop": "footfall_peat_scotch_case", "fallback": "container_slatted_crate", "kg_m3": 950},
	"hashish": {"prop": "dalab_pressed_hashish_box", "fallback": "container_treasury_coffer", "kg_m3": 900},
	"beer": {"prop": "hopped_ale_pitched_tun", "fallback": "container_banded_barrel", "kg_m3": 1010},
	"tequila": {"prop": "blue_agave_tequila_garrafon", "fallback": "container_slatted_crate", "kg_m3": 950},
	"fruit": {"prop": "orchard_citrus_fruit_crate", "fallback": "container_larder_chest", "kg_m3": 450},
	"sake": {"prop": "abyssal_saltrice_sake_cask", "fallback": "container_banded_barrel", "kg_m3": 1000},
	"cigars": {"prop": "lacquered_cigar_humidor_chest", "fallback": "container_treasury_coffer", "kg_m3": 300},
	"rubber": {"prop": "east_abyss_rubber_crepe_bale", "fallback": "container_corded_bale", "kg_m3": 950},
	"mezcal": {"prop": "dasri_desert_mezcal_rack", "fallback": "container_slatted_crate", "kg_m3": 950},
	"eggs": {"prop": "marsh_bird_egg_straw_crate", "fallback": "container_larder_chest", "kg_m3": 350},
	"milk": {"prop": "sealed_dairy_milk_churns", "fallback": "container_banded_barrel", "kg_m3": 1030},
	"medicine": {"prop": "apothecary_antiscurvy_chest", "fallback": "container_optic_strongbox", "kg_m3": 600},
	"almanacs": {"prop": "jimjam_long_count_almanac_chest", "fallback": "container_optic_strongbox", "kg_m3": 550, "unit_kg": 1.0},
	"fine-ceramics": {"prop": "jimjam_painted_kilnware_crate", "fallback": "container_slatted_crate", "kg_m3": 300, "unit_kg": 1.5},
	"cheese": {"prop": "waxed_highland_cheese_rack", "fallback": "container_larder_chest", "kg_m3": 800},
	"wormwick": {"prop": "wormwick_fungus_lacquer_caddy", "fallback": "container_optic_strongbox", "kg_m3": 300},
	"goldwork": {"prop": "xanadu_goldwork_prayer_chest", "fallback": "container_treasury_coffer", "kg_m3": 900, "unit_kg": 5.0},
	"furniture": {"prop": "knockdown_lacquered_joinery_crate", "fallback": "container_slatted_crate", "kg_m3": 120, "unit_kg": 40.0},
	"glass": {"prop": "crown_glass_pane_and_bottle_crate", "fallback": "container_slatted_crate", "kg_m3": 600},
	"plaid": {"prop": "talovolci_checked_plaid_bale", "fallback": "container_corded_bale", "kg_m3": 450, "unit_kg": 3.0},
	"weapons": {"prop": "forged_arms_rack_crate", "fallback": "container_slatted_crate", "kg_m3": 450, "unit_kg": 2.5},
	"clothes": {"prop": "tailored_garment_wardrobe_trunk", "fallback": "container_larder_chest", "kg_m3": 300},
	"opium": {"prop": "xanadu_skypoppy_opium_chest", "fallback": "container_treasury_coffer", "kg_m3": 1100},
	"armor": {"prop": "cuirass_and_helm_armory_crate", "fallback": "container_slatted_crate", "kg_m3": 600, "unit_kg": 25.0},
	"cushion-wool": {"prop": "tiguantin_cushion_wool_bale", "fallback": "container_corded_bale", "kg_m3": 250},
	"ivory": {"prop": "kimr_mammoth_ivory_horn_cradle", "fallback": "container_slatted_crate", "kg_m3": 900},
	"abyss-lac": {"prop": "east_abyss_lac_amber_crate", "fallback": "container_optic_strongbox", "kg_m3": 700},
	"ship-hulls": {"prop": "shipyard_hull_rib_keel_bundle", "fallback": "container_slatted_crate", "kg_m3": 150, "unit_kg": 25000.0, "moves": "afloat"},
	"oversea-luxuries": {"prop": "farport_pelagic_monopoly_strongbox", "fallback": "container_treasury_coffer", "kg_m3": 500, "unit_kg": 3.0},
	"firearms": {"prop": "roketstad_rifled_musket_chest", "fallback": "container_slatted_crate", "kg_m3": 400, "unit_kg": 4.5},
	"scrapgoods": {"prop": "arcology_recycled_hardware_bin", "fallback": "container_slatted_crate", "kg_m3": 400, "unit_kg": 5.0},
	"relics": {"prop": "ancient_relic_numbered_crate", "fallback": "container_optic_strongbox", "kg_m3": 600, "unit_kg": 8.0},
	"ancient-alloys": {"prop": "ancient_memory_alloy_bar_case", "fallback": "container_optic_strongbox", "kg_m3": 3000},
	"servomotors": {"prop": "rebuilt_high_torque_servo_crate", "fallback": "container_optic_strongbox", "kg_m3": 1500, "unit_kg": 12.0},
	"power-relays": {"prop": "hv_power_relay_switch_rack", "fallback": "container_optic_strongbox", "kg_m3": 900, "unit_kg": 10.0},
	"circuits": {"prop": "etched_logic_circuit_board_case", "fallback": "container_optic_strongbox", "kg_m3": 400, "unit_kg": 0.5},
	"ancient-biogel": {"prop": "cryo_vault_ancient_biogel_crate", "fallback": "container_optic_strongbox", "kg_m3": 1000, "unit_kg": 2.0},
	"photonic-opals": {"prop": "photonic_bandgap_opal_case", "fallback": "container_treasury_coffer", "kg_m3": 600},
	"mech-parts": {"prop": "forgemaster_mech_joint_pallet", "fallback": "container_slatted_crate", "kg_m3": 900, "unit_kg": 25.0},
	"ancient-sensors": {"prop": "ancient_lidar_sensor_head_case", "fallback": "container_optic_strongbox", "kg_m3": 500, "unit_kg": 4.0},
	"microchips": {"prop": "ancient_ic_wafer_cassette_box", "fallback": "container_optic_strongbox", "kg_m3": 300, "unit_kg": 0.05},
	"rockets": {"prop": "roketstad_spin_rocket_crate", "fallback": "container_slatted_crate", "kg_m3": 900, "unit_kg": 15.0},
	"inferior-biogel": {"prop": "dalab_vat_biogel_carboy_crate", "fallback": "container_banded_barrel", "kg_m3": 1000},
	"processor-cores": {"prop": "assembled_processor_core_case", "fallback": "container_optic_strongbox", "kg_m3": 400, "unit_kg": 0.5},
	"genecraft": {"prop": "dalab_genecraft_coldchain_chest", "fallback": "container_optic_strongbox", "kg_m3": 400, "unit_kg": 1.0},
	# T5 (godot/tools/trade_goods_t5.py): the Xanadu sphere's region-sim goods (core/region/data/xan-tune.js T.goods).
	# coin is the qud, 4 g a coin (the owner, 2026-12-07): the Mint strikes 250 from a kilo of gold (T.chain.mint), in bags in a chest
	"brocade": {"prop": "brocade_bolt_stack", "fallback": "container_corded_bale", "kg_m3": 450},
	"coin": {"prop": "coin_bag_strongchest", "fallback": "container_treasury_coffer", "kg_m3": 8000, "unit_kg": 0.004},
	"saffron": {"prop": "saffron_thread_casket", "fallback": "container_treasury_coffer", "kg_m3": 200},
	"opal": {"prop": "rough_opal_padded_crate", "fallback": "container_optic_strongbox", "kg_m3": 700},
	"moonglass": {"prop": "moonglass_pane_crate", "fallback": "container_slatted_crate", "kg_m3": 500},
	"cacaocake": {"prop": "cacao_cake_stack", "fallback": "container_larder_chest", "kg_m3": 700},
	"wheels": {"prop": "prayer_wheel_crate", "fallback": "container_slatted_crate", "kg_m3": 430, "unit_kg": 6.0},
	# goldore keeps its id but is the stamp mill's sorted concentrate (the owner, 2026-12-07: GOLD-PROPS-SCOPE.md answer 1),
	# the small guarded load down mine.gold to Strongwall's assay, in a sealed hide-lined sack (T7): heavy sulphide and
	# black-sand concentrate packs at about 2,800 kg/m3. gold_ore_sack (raw quartz ore) is its twin, the ore at the adit
	"goldore": {"prop": "xau_concentrate_sack_sealed", "fallback": "gold_ore_sack", "kg_m3": 2800},
	"honey": {"prop": "honey_jar_crate", "fallback": "stone_honey_jar_crate", "kg_m3": 1400},
	"wax": {"prop": "beeswax_cake_stack", "fallback": "container_slatted_crate", "kg_m3": 700},
	"latex": {"prop": "poppy_latex_pot_crate", "fallback": "container_larder_chest", "kg_m3": 1250},
	# T6 (godot/tools/trade_goods_t6.py): the Rift war's cargo (settlements/marches/RIFT-WAR-PROPS-SCOPE.md 2.5, 3.6). tools and
	# powder are xan-tune's goods: iron tools rolled in rawhide (a raid's plunder, any parcel of tools), and the forts' field
	# powder keg (the big corned_gunpowder_hazard_keg stays the trade's gunpowder). Round shot (xw_round_shot_stack, iron) and
	# arrow sheaves (xw_arrow_sheaf, weapons) are twins: drawn by their own id with instantiate_cargo
	"tools": {"prop": "plunder_iron_tools_bundle", "fallback": "guild_tool_chest", "kg_m3": 2500},
	"powder": {"prop": "xw_powder_keg", "fallback": "corned_gunpowder_hazard_keg", "kg_m3": 950},
}

# Regional biological (animal, botanical & fungal) specialty goods & workshop intermediates (`FAUNA-CENSUS.md` / `botany_census.json`).
# Kept distinct from `CANONICAL_TRADE_GOOD_MAP` (which mirrors the 118+5 `openworld/trade-gemini.json` macro table checked by
# `trade_goods_map_test.gd`), and consulted as tier-2 fallback by `good_prop_id`, `good_has_own_prop`, `good_density`, `good_unit_kg`,
# and `good_moves` so every regional animal & plant product spawns real measured physical cargo via `instantiate_good`/`instantiate_cargo`.
const REGIONAL_BIOLOGICAL_GOOD_MAP: Dictionary = {
	# --- Animal-derived regional raw & craft goods ---
	"chitin": {"prop": "chitin_scute_bale", "kg_m3": 620},
	"plumes": {"prop": "ostrich_plume_case_bale", "kg_m3": 180},
	"feathers": {"prop": "ostrich_plume_case_bale", "kg_m3": 180},
	"honey": {"prop": "combtree_honey_wax_firkin", "kg_m3": 1320},
	"stone-honey": {"prop": "stone_honey_jar_crate", "kg_m3": 1380},
	"tower-honey": {"prop": "stone_honey_jar_crate", "kg_m3": 1380},
	"combtree-honey": {"prop": "combtree_honey_wax_firkin", "kg_m3": 1320},
	"beeswax": {"prop": "combtree_honey_wax_firkin", "kg_m3": 960},
	"wax": {"prop": "machine_wax_ingot_crate", "kg_m3": 920},
	"hearth-wax": {"prop": "machine_wax_ingot_crate", "kg_m3": 920},
	"tallow": {"prop": "combtree_honey_wax_firkin", "kg_m3": 910},
	"sea-byssus": {"prop": "golden_sea_byssus_skein_bale", "kg_m3": 360},
	"grub-wine": {"prop": "grub_wine_carboy_crate", "kg_m3": 990},
	"shell-money": {"prop": "kautoa_shell_money_pearl_chest", "kg_m3": 1400},
	"nacre": {"prop": "pearl_nacre_ambergris_strongbox", "kg_m3": 1500},
	"ambergris": {"prop": "pearl_nacre_ambergris_strongbox", "kg_m3": 920},
	"opal-pearl": {"prop": "pearl_nacre_ambergris_strongbox", "kg_m3": 1550},
	"opal-wool": {"prop": "tiguantin_cushion_wool_bale", "kg_m3": 260},
	"hides": {"prop": "container_corded_bale", "kg_m3": 480},
	"leather": {"prop": "tailored_garment_wardrobe_trunk", "kg_m3": 520},
	"vellum": {"prop": "palm_paper_ream", "kg_m3": 680},
	"pelts": {"prop": "highland_wool_fleece_bale", "kg_m3": 320},
	"furs": {"prop": "qiviut_fleece_bale", "kg_m3": 280},
	"hair": {"prop": "highland_wool_fleece_bale", "kg_m3": 290},
	"bone": {"prop": "kimr_mammoth_ivory_horn_cradle", "kg_m3": 880},
	"horn": {"prop": "kimr_mammoth_ivory_horn_cradle", "kg_m3": 920},
	"meat": {"prop": "container_larder_chest", "kg_m3": 720},
	"fish": {"prop": "container_banded_barrel", "kg_m3": 820},
	"salted-fish": {"prop": "container_banded_barrel", "kg_m3": 880},
	"roe": {"prop": "container_larder_chest", "kg_m3": 950},
	"whale-oil": {"prop": "cookingoil_jar_crate", "kg_m3": 920},
	"guano": {"prop": "mirabilis_hv_insulator_saltpeter_crate", "kg_m3": 980},
	"cochineal": {"prop": "bay_murex_royal_dye_amphora", "kg_m3": 620},
	"crimson": {"prop": "bay_murex_royal_dye_amphora", "kg_m3": 620},
	"murex-purple": {"prop": "blitrit_purple_dye_vat_cask", "kg_m3": 640},
	# --- Plant- & fungal-derived regional raw, crop & craft goods ---
	"saltrice": {"prop": "saltrice_reed_sack", "kg_m3": 780},
	"mulberry-paper": {"prop": "eternian_mulberry_paper_ream_bale", "kg_m3": 720},
	"bark-paper": {"prop": "palm_paper_ream", "kg_m3": 680},
	"tapa-cloth": {"prop": "islander_hinggi_tapa_cloth_bale", "kg_m3": 440},
	"canyon-poison": {"prop": "canyon_poison_and_plum_gourds", "kg_m3": 740},
	"rock-bottle": {"prop": "canyon_poison_and_plum_gourds", "kg_m3": 740},
	"ember-plum": {"prop": "canyon_poison_and_plum_gourds", "kg_m3": 680},
	"alecap": {"prop": "zeijani_alecap_fungal_crock_rack", "kg_m3": 500, "unit_kg": 2.0},
	"alecap-mushroom": {"prop": "drum_mushroom_vault_crate", "kg_m3": 480},
	"birch-tar": {"prop": "birch_tar_cask", "kg_m3": 960},
	"charcoal": {"prop": "charcoal_bundle", "kg_m3": 240},
	"fuelwood": {"prop": "container_fuel_rick", "kg_m3": 420},
	"flour": {"prop": "flour_sack", "kg_m3": 590},
	"grain": {"prop": "rice_sack", "kg_m3": 760},
	"frostoat": {"prop": "frostoat_sheaf", "kg_m3": 550},
	"ivanchai": {"prop": "ivanchai_brick_bundle", "kg_m3": 520},
	"snowpotato": {"prop": "snowpotato_basket", "kg_m3": 680},
	"sweetroot": {"prop": "snowpotato_basket", "kg_m3": 660},
	"goldroot": {"prop": "goldroot_bundle", "kg_m3": 640},
	"arrack": {"prop": "spiced_arrack_keg", "kg_m3": 940},
	"spirits": {"prop": "spiced_arrack_keg", "kg_m3": 940},
	"pigment": {"prop": "mineral_pigment_tus_pack", "kg_m3": 880},
	"titanium-white": {"prop": "mineral_pigment_tus_pack", "kg_m3": 940},
	"anatase-white": {"prop": "mineral_pigment_tus_pack", "kg_m3": 940},
	"anatase-disinfectant": {"prop": "mineral_pigment_tus_pack", "kg_m3": 860},
	"smudge-myrtle": {"prop": "korona_reagent_herb_bale", "kg_m3": 480},
	"scinropos": {"prop": "spinner_cord_cable_reel", "kg_m3": 520},
	"lung-rope": {"prop": "spinner_cord_cable_reel", "kg_m3": 520},
	"lung-salt": {"prop": "goldroot_bundle", "kg_m3": 780},
	"comb-cake": {"prop": "zeijani_alecap_fungal_crock_rack", "kg_m3": 540},
	"numbthorn-venom": {"prop": "canyon_poison_and_plum_gourds", "kg_m3": 760},
	"sundew-mucilage": {"prop": "theodiga_reagent_case", "kg_m3": 820},
	"pitcher-chitin": {"prop": "chitin_scute_bale", "kg_m3": 580},
	"gallows-cord": {"prop": "spinner_cord_cable_reel", "kg_m3": 520},
	"opal-veneer": {"prop": "knockdown_lacquered_joinery_crate", "kg_m3": 580},
	"kelp-potash": {"prop": "farside_kelp_potash_coral_lime_barrel", "kg_m3": 1000},
	"coral-lime": {"prop": "farside_kelp_potash_coral_lime_barrel", "kg_m3": 1080},
	"nickel-bio-ash": {"prop": "pycnandra_nickel_bioash_cask", "kg_m3": 4500},
	"pycnandra-sap": {"prop": "pycnandra_nickel_bioash_cask", "kg_m3": 4500},
	"spicule-cullet": {"prop": "washed_silica_cullet_sack", "kg_m3": 1520},
	"silica-sand": {"prop": "washed_silica_cullet_sack", "kg_m3": 1520},
	"bitumen-pitch": {"prop": "bitumen_pitch_keg", "kg_m3": 1100},
	"pitch-tar": {"prop": "bitumen_pitch_keg", "kg_m3": 1100},
	"frost-coral": {"prop": "frost_coral_brine_carboy", "kg_m3": 1120},
	"ria-amber": {"prop": "north_rim_amber_strongbox", "kg_m3": 1080},
	"machine-wax": {"prop": "machine_wax_ingot_crate", "kg_m3": 920},
	"bloodwood": {"prop": "bay_murex_royal_dye_amphora", "kg_m3": 680},
	"dragons-blood": {"prop": "date_dragonblood_fardel", "kg_m3": 700},
	"saffron": {"prop": "saffron_lichen_dye_bale", "kg_m3": 220},
	"orchil": {"prop": "saffron_lichen_dye_bale", "kg_m3": 320},
	"madder": {"prop": "saffron_lichen_dye_bale", "kg_m3": 380},
	"woad": {"prop": "blitrit_purple_dye_vat_cask", "kg_m3": 600},
	"indigo": {"prop": "blitrit_purple_dye_vat_cask", "kg_m3": 600},
	"tanbark": {"prop": "korona_reagent_herb_bale", "kg_m3": 460},
	"frankincense": {"prop": "frankincense_resin_sack", "kg_m3": 500},
	"myrrh": {"prop": "frankincense_resin_sack", "kg_m3": 520},
	"camphor": {"prop": "theodiga_reagent_case", "kg_m3": 780},
	"ranj": {"prop": "throne_wild_ranj_resin_fardel", "kg_m3": 450},
	"maar-yam": {"prop": "snowpotato_basket", "kg_m3": 700},
	"fumewort": {"prop": "korona_reagent_herb_bale", "kg_m3": 380},
	"lotus-silk": {"prop": "spider_silk_hawser_reel", "kg_m3": 340},
	"sky-poppy": {"prop": "xanadu_skypoppy_opium_chest", "kg_m3": 980},
	"tamarisk-manna": {"prop": "cane_sugarloaf_manna_crate", "kg_m3": 800},
	"dates": {"prop": "date_dragonblood_fardel", "kg_m3": 720},
	"agave": {"prop": "dasri_desert_mezcal_rack", "kg_m3": 920},
	"fodder": {"prop": "frostoat_sheaf", "kg_m3": 320},
	"thatch": {"prop": "frostoat_sheaf", "kg_m3": 280},
	# --- Cultural specialty casks/coffers already built on disk ---
	"ampala-tablets": {"prop": "ampala_tablet_coffer", "kg_m3": 1400},
	"bell-bronze": {"prop": "valgevask_bell_ingot_chest", "kg_m3": 4800},
	"charcoal-iron": {"prop": "valapo_charcoal_iron_bloom_cradle", "kg_m3": 4200},
	"salvage-alloy": {"prop": "hookfleet_salvage_alloy_bundle", "kg_m3": 3800},
	"smuggled-biogel": {"prop": "smuggler_false_bottom_amphora_crate", "kg_m3": 1000},
	# --- Global Deeps underwater biological & chemolithotrophic specialty goods ---
	"smoker-sulphide-ore": {"prop": "sulfur_block_stack", "kg_m3": 3200},
	"hullgarden-chelate": {"prop": "hookfleet_salvage_alloy_bundle", "kg_m3": 3800},
	"airbell-silk": {"prop": "spider_silk_hawser_reel", "kg_m3": 360},
	"baikal-genestock": {"prop": "dalab_genecraft_coldchain_chest", "kg_m3": 420},
	"cathode-copper": {"prop": "copper_ingot_oxhide_stack", "kg_m3": 5000},
	"brucite-soap": {"prop": "pearl_nacre_ambergris_strongbox", "kg_m3": 1180},
	"cryo-antifreeze": {"prop": "frost_coral_brine_carboy", "kg_m3": 1080},
	# --- Refined fuels, workshop intermediates (the Glass-Eaters' retort works, kits/yuni/PLAN-GLASS-EATERS.md; core/camp 52
	# TUNE.density): lighter cuts than the table's petroleum (850), drawn in its drum until a jar prop is built (densities guesses) ---
	"naphtha": {"prop": "petroleum_naphtha_drum", "kg_m3": 700},
	"kerosene": {"prop": "petroleum_naphtha_drum", "kg_m3": 800},
}

var vehicles_loader: RefCounted = null
var mat_lib: RefCounted = null
var default_culture: String = ""

var item_specs: Dictionary = {}
var tool_specs: Dictionary = {}
var container_specs: Dictionary = BASE_CONTAINER_SPECS.duplicate(true)

var _item_mesh_cache: Dictionary = {}          # item_id -> Array[Dictionary {mesh: Mesh, xform: Transform3D, mat: Material}]
var _item_socket_cache: Dictionary = {}        # item_id -> Dictionary {socket_name: Transform3D}
var _item_source_kind: Dictionary = {}         # item_id -> "trade_glb" | "char_prop_glb" | "vehicles_proto" | "compound_mesh"
var _container_mesh_cache: Dictionary = {}     # container_kind -> Array[Dictionary {mesh: Mesh, xform: Transform3D, mat: Material}]
var _container_socket_cache: Dictionary = {}   # container_kind -> Dictionary {socket_name: Transform3D}
var _tinted_mat_cache: Dictionary = {}         # key -> StandardMaterial3D


static func shared() -> KratorItemCatalog:
	if _shared_default == null:
		_shared_default = KratorItemCatalog.new()
		_ensure_char_prop_specs()
	return _shared_default


static func clear_static_caches() -> void:
	_packaging_loaded = false
	_packaging_parts.clear()
	_shared_default = null
	_cargo_rules.clear()
	_cargo_rules_read = false


static func resolve_packaging_culture(raw_culture: String) -> String:
	var key := raw_culture.strip_edges().to_lower().replace("-", "_")
	if key == "":
		return ""
	return String(PACKAGING_CULTURE_ALIASES.get(key, key))


static func _ensure_packaging_kit() -> void:
	if _packaging_loaded:
		return
	if not FileAccess.file_exists(CULTURAL_PACKAGING_GLB) or KratorGalleryNav.is_lfs_pointer(CULTURAL_PACKAGING_GLB):
		return
	_packaging_loaded = true
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var abs_p := ProjectSettings.globalize_path(CULTURAL_PACKAGING_GLB)
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(abs_p, st) != OK:
		return
	preload("res://krator/glb_tex_share.gd").share_file(st, abs_p)
	var scene_root := doc.generate_scene(st) as Node3D
	if scene_root == null:
		return
	for ch: Node in scene_root.get_children():
		if not (ch is Node3D):
			continue
		var part_root := ch as Node3D
		var key := String(part_root.name)
		var arr: Array = []
		if part_root is MeshInstance3D and (part_root as MeshInstance3D).mesh != null:
			arr.append({"mesh": (part_root as MeshInstance3D).mesh, "xform": Transform3D.IDENTITY, "mat": (part_root as MeshInstance3D).material_override})
		for mn: Node in part_root.find_children("*", "MeshInstance3D", true, false):
			var mi := mn as MeshInstance3D
			if mi != null and mi.mesh != null:
				arr.append({"mesh": mi.mesh, "xform": _accum_local_xform(part_root, mi), "mat": mi.material_override})
		if not arr.is_empty():
			_packaging_parts[key] = arr
	scene_root.free()


static func has_packaging_piece(piece_name: String) -> bool:
	_ensure_packaging_kit()
	return _packaging_parts.has(piece_name)


static func available_packaging_cultures() -> PackedStringArray:
	_ensure_packaging_kit()
	var out := PackedStringArray()
	for k: String in _packaging_parts.keys():
		if k.begins_with("Emblem_"):
			var c := k.trim_prefix("Emblem_")
			if not out.has(c):
				out.append(c)
		elif k.begins_with("Tag_"):
			var c2 := k.trim_prefix("Tag_")
			if not out.has(c2):
				out.append(c2)
	return out


static func _ensure_char_prop_specs() -> void:
	if _char_prop_specs_loaded:
		return
	_char_prop_specs_loaded = true
	for jp: String in [CHAR_PROPS_JSON, "res://data/characters/godot_native_props.json"]:
		if FileAccess.file_exists(jp):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(jp))
			if parsed is Dictionary:
				for p: Variant in (parsed as Dictionary).get("props", []):
					if p is Dictionary and (p as Dictionary).has("id"):
						_char_prop_specs[String((p as Dictionary)["id"])] = p


static func get_char_prop_spec(prop_id: String) -> Dictionary:
	_ensure_char_prop_specs()
	return _char_prop_specs.get(prop_id, {}) as Dictionary


static func has_char_prop(prop_id: String) -> bool:
	_ensure_char_prop_specs()
	return _char_prop_specs.has(prop_id) or FileAccess.file_exists("%s/%s.glb" % [CHAR_PROPS_DIR, prop_id])


func register_specs(p_items: Dictionary, p_tools: Dictionary = {}, p_containers: Dictionary = {}) -> void:
	for k in p_items.keys():
		item_specs[k] = p_items[k]
	for k in p_tools.keys():
		tool_specs[k] = p_tools[k]
	for k in p_containers.keys():
		var merged: Dictionary = (BASE_CONTAINER_SPECS.get(k, {}) as Dictionary).duplicate(true)
		var incoming: Dictionary = p_containers[k] as Dictionary
		for ik in incoming.keys():
			merged[ik] = incoming[ik]
		container_specs[k] = merged


func setup(p_vehicles_loader: RefCounted = null, p_mat_lib: RefCounted = null) -> void:
	_ensure_char_prop_specs()
	_ensure_packaging_kit()
	vehicles_loader = p_vehicles_loader
	mat_lib = p_mat_lib
	_warm_all_prototypes()


func _warm_all_prototypes() -> void:
	for item_id: String in item_specs.keys():
		_ensure_item_parts(item_id)
	for tool_id: String in tool_specs.keys():
		_ensure_tool_parts(tool_id)
	for c_kind: String in container_specs.keys():
		_ensure_container_parts(c_kind)


func has_physical_representation(id: String) -> bool:
	if _item_mesh_cache.has(id):
		return not (_item_mesh_cache[id] as Array).is_empty()
	_ensure_any_parts(id)
	return _item_mesh_cache.has(id) and not (_item_mesh_cache[id] as Array).is_empty()


func get_item_source_kind(id: String) -> String:
	if not _item_source_kind.has(id):
		_ensure_any_parts(id)
	return str(_item_source_kind.get(id, ""))


func _ensure_any_parts(id: String) -> void:
	if _item_mesh_cache.has(id):
		return
	if item_specs.has(id):
		_ensure_item_parts(id)
	elif tool_specs.has(id):
		_ensure_tool_parts(id)
	else:
		_ensure_char_prop_parts(id)


func _infer_item_culture(id: String, explicit_culture: String) -> String:
	if explicit_culture != "":
		return resolve_packaging_culture(explicit_culture)
	if item_specs.has(id):
		var spec: Dictionary = item_specs[id] as Dictionary
		var sc := String(spec.get("culture", ""))
		if sc != "":
			return resolve_packaging_culture(sc)
		var orig := String(spec.get("origin", "")).to_lower()
		if orig.contains("sasquatch") or orig.contains("khaayken") or orig.contains("silent"):
			return "sasquatch"
		if orig.contains("roketstad") or orig.contains("republic"):
			return "iron_republic"
		if orig.contains("ardent") or orig.contains("free clan"):
			return "ardent"
		if orig.contains("boatmurder") or orig.contains("fell"):
			return "fellgangs"
		if orig.contains("jimjam") or orig.contains("skywatch") or orig.contains("subsidy"):
			return "jimjam"
		if orig.contains("resinmonger") or orig.contains("mantis"):
			return "resinmongers"
		if orig.contains("guari") or orig.contains("tiguantin") or orig.contains("qori"):
			return "guari"
		if orig.contains("talei") or orig.contains("ausari") or orig.contains("airuna"):
			return "hill_talei"
		if orig.contains("compass"):
			return "compass_hills"
		if orig.contains("qiblai"):
			return "qiblai"
		if orig.contains("geomanc") or orig.contains("locus") or orig.contains("siphon") or orig.contains("loom"):
			return "geomancers"
		if orig.contains("yuni") or orig.contains("verge"):
			return "yuni"
		if orig.contains("andaru") or orig.contains("throne"):
			return "andaru"
		if orig.contains("ash nomad") or orig.contains("ashnomad"):
			return "ashnomad"
		if orig.contains("dzagh") or orig.contains("vardzi"):
			return "dzagh_vardzi"
		if orig.contains("kulanewa") or orig.contains("kuruneva") or orig.contains("suurgild") or orig.contains("suudme"):
			return "kulanewa"
		if orig.contains("torus") or orig.contains("rinkvolk") or orig.contains("forest ring"):
			return "torus_rinkvolk"
		if orig.contains("drum") or orig.contains("vinvolk"):
			return "drum_vinvolk"
		if orig.contains("voth") or orig.contains("chichani") or orig.contains("tzintzun") or orig.contains("almua") or orig.contains("blitrit"):
			return "voth"
		if orig.contains("battered"):
			return "battered_isle"
		if orig.contains("farside"):
			return "farside"
		if orig.contains("hayrant") or orig.contains("utari") or orig.contains("mirabilis") or orig.contains("kep"):
			return "hayrant"
		if orig.contains("yusar") or orig.contains("shumar") or orig.contains("carcosa") or orig.contains("wheel"):
			return "yusar_wheel"
		if orig.contains("shore_kin") or orig.contains("shore-kin") or orig.contains("shorekin") or orig.contains("pycnandra") or orig.contains("kauri"):
			return "shore_kin"
		if orig.contains("cflit") or orig.contains("fleet-born") or orig.contains("fleetborn") or orig.contains("deep-ward") or orig.contains("deep_ward") or orig.contains("drownlands") or orig.contains("arcoforte"):
			return "cflit_qbon"
		if orig.contains("eternian") or orig.contains("eternal state") or orig.contains("sanctum") or orig.contains("lux") or orig.contains("tone") or orig.contains("farport"):
			return "eternian"
		if orig.contains("zeijani") or orig.contains("dhelv") or orig.contains("zey'danin") or orig.contains("zeydanin"):
			return "zeijani"
		if orig.contains("islander") or orig.contains("kautoa") or orig.contains("sikau") or orig.contains("hikau") or orig.contains("valapo"):
			return "islanders"
		if orig.contains("hookfleet") or orig.contains("port mira") or orig.contains("port_mira"):
			return "hookfleet"
		if orig.contains("hykkousoi") or orig.contains("amphitriton") or orig == "ys":
			return "hykkousoi"
		if orig.contains("pirate") or orig.contains("noah") or orig.contains("smuggler") or orig.contains("ring sea mariner"):
			return "ring_sea_pirates"
	if container_specs.has(id):
		var cspec: Dictionary = container_specs[id] as Dictionary
		var cc := String(cspec.get("culture", ""))
		if cc != "":
			return resolve_packaging_culture(cc)
	return resolve_packaging_culture(default_culture)


func instantiate_item_prop(id: String, scale_f: float = 1.0, culture: String = "") -> Node3D:
	_ensure_any_parts(id)
	var parts: Array = _item_mesh_cache.get(id, []) as Array
	var sockets: Dictionary = _item_socket_cache.get(id, {}) as Dictionary
	var root := Node3D.new()
	root.name = ("ItemProp_" + id).validate_node_name()
	root.scale = Vector3.ONE * scale_f
	var p_spec := get_char_prop_spec(id)
	var eff_cult := _infer_item_culture(id, culture)
	root.set_meta("krator_piece_record", {
		"id": id,
		"name": String(p_spec.get("name", (item_specs.get(id, {}) as Dictionary).get("label", id.replace("_", " ").capitalize()))),
		"key": id,
		"family": "prop",
		"culture": eff_cult,
	})
	for pv: Variant in parts:
		var pd: Dictionary = pv as Dictionary
		var mi := MeshInstance3D.new()
		mi.mesh = pd["mesh"] as Mesh
		mi.transform = pd["xform"] as Transform3D
		if pd.get("mat") != null:
			mi.material_override = pd["mat"] as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 48.0
		mi.visibility_range_end_margin = 4.0
		root.add_child(mi)
	for sk_name: String in sockets.keys():
		var sn := Node3D.new()
		sn.name = sk_name
		sn.transform = sockets[sk_name] as Transform3D
		root.add_child(sn)
	if eff_cult != "" and eff_cult != "none":
		apply_cultural_packaging(root, eff_cult)
	return root


static func _good_entry(good: String) -> Dictionary:
	if CANONICAL_TRADE_GOOD_MAP.has(good):
		return CANONICAL_TRADE_GOOD_MAP[good] as Dictionary
	if REGIONAL_BIOLOGICAL_GOOD_MAP.has(good):
		return REGIONAL_BIOLOGICAL_GOOD_MAP[good] as Dictionary
	return {}


## the cargo prop a trade good is drawn as: its own when it is built, else its fallback container ("" for an id that is
## not a trade good). A good's own prop that is not on disk yet falls back, so a caller never draws the grey placeholder
static func good_prop_id(good: String) -> String:
	var e := _good_entry(good)
	if e.is_empty():
		return ""
	var own := str(e["prop"])
	if has_trade_glb(own):
		return own
	return str(e.get("fallback", own))


## a trade prop's .glb is on disk and not a Git LFS pointer (the catalog reads it with GLTFDocument, not the importer)
static func has_trade_glb(prop: String) -> bool:
	var p := "%s/%s.glb" % [TRADE_PROPS_DIR, prop]
	return FileAccess.file_exists(p) and not KratorGalleryNav.is_lfs_pointer(p)


## true when the good's own prop is built (not drawn by its fallback container)
static func good_has_own_prop(good: String) -> bool:
	var e := _good_entry(good)
	return not e.is_empty() and good_prop_id(good) == str(e["prop"])


## a trade good's cargo prop, by its canonical id ("coal", "cookingoil", "petroleum", "ship-timber"), branded for
## `culture` as instantiate_item_prop brands any parcel; null for an id that is not a trade good
func instantiate_good(good: String, culture: String = "", scale_f: float = 1.0) -> Node3D:
	var pid := good_prop_id(good)
	if pid == "":
		return null
	var n := instantiate_item_prop(pid, scale_f, culture)
	n.set_meta("krator_good", good)
	return n


# ---------------------------------------------------------------- an amount of a good (godot/krator/CARGO.md)
# Goods are real: a good is a mass with a packed density, and what holds it has a real capacity. An amount (kg) is drawn
# as units laid on a bed (a cart's floor, a pallet spot, a stall), each unit full size and holding what it really holds;
# how a unit shows part of itself is its prop's mode in cargo_amounts.json:
#   parcels  (a prop not listed, or listed so) one whole prop: holds min(holds_kg, holds_m3 x the good's density)
#   stack    a base and pieces at slots (ingots, planks, bricks): each piece is the good itself, piece_kg each
#   storage  a bin and the heap in it (coal): holds its level-full room of the good; the last bin's heap stands lower
# Nothing holds more than that: an amount the bed cannot take is drawn to the bed's limit and reported as an overflow,
# which a sim must never make (cargo_bed_kg says what a bed takes). opts: "bed" Vector2 (W, D m; default room for 2 x 2
# units), "layers" int (parcels stacked, default 1), "count" int (that many full units: a fixed deal; kg ignored).

static func cargo_rule(prop: String) -> Dictionary:
	if not _cargo_rules_read:
		_cargo_rules_read = true
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(CARGO_AMOUNTS_JSON)) if FileAccess.file_exists(CARGO_AMOUNTS_JSON) else null
		if raw is Dictionary:
			_cargo_rules = ((raw as Dictionary).get("props", {}) as Dictionary).duplicate(true)
	var r: Dictionary = _cargo_rules.get(prop, {}) as Dictionary
	var mode := str(r.get("mode", "parcels"))
	if mode in ["stack", "storage"] and _cargo_parts_built(r):
		return r
	# a parcel (or a stack or store whose parts are not built yet, drawn whole): keep what it holds, if it says
	var out := {"mode": "parcels"}
	for k: String in ["holds_m3", "holds_kg"]:
		if r.has(k):
			out[k] = r[k]
	return out


## the stack's or store's part props are all on disk (else the good is drawn as whole parcels)
static func _cargo_parts_built(r: Dictionary) -> bool:
	var names: Array = []
	if str(r["mode"]) == "stack":
		names = (r.get("pieces", []) as Array).duplicate()
		if r.has("base"):
			names.append(r["base"])
	else:
		names = [r.get("bin", ""), r.get("heap", "")]
	for nm: Variant in names:
		if not has_trade_glb(str(nm)):
			return false
	return not names.is_empty()


## the prop that draws `id`, and the name its amount rule is kept under: an item this catalog's specs list draws as
## itself (its spec's trade_glb), a trade good as good_prop_id, anything else as the id
func cargo_prop_ids(id: String) -> Array:
	if item_specs.has(id):
		return [id, str((item_specs[id] as Dictionary).get("trade_glb", id))]
	var pid := good_prop_id(id)
	if pid != "":
		return [pid, pid]
	return [id, id]


func cargo_mode(id: String) -> String:
	return str(cargo_rule(str(cargo_prop_ids(id)[1]))["mode"])


## the good a cargo prop carries when it is drawn by its own id: its cargo_amounts.json rule's `good`, else the first good
## the map draws with it ("" for neither)
static func prop_good(prop: String) -> String:
	cargo_rule(prop)
	var g := str((_cargo_rules.get(prop, {}) as Dictionary).get("good", ""))
	if CANONICAL_TRADE_GOOD_MAP.has(g):
		return g
	for k: String in CANONICAL_TRADE_GOOD_MAP:
		if str((CANONICAL_TRADE_GOOD_MAP[k] as Dictionary)["prop"]) == prop:
			return k
	return ""


## the good's packed density (kg/m3): the goods map's, else its item spec's, else (a cargo prop drawn by its own id) its
## good's; 0 when nothing says (an error to fix)
func good_density(id: String) -> float:
	var e := _good_entry(id)
	if e.has("kg_m3"):
		return float(e["kg_m3"])
	var s: Dictionary = item_specs.get(id, {}) as Dictionary
	if s.has("density_kg_m3"):
		return float(s["density_kg_m3"])
	var g := prop_good(id)
	return float((CANONICAL_TRADE_GOOD_MAP[g] as Dictionary).get("kg_m3", 0.0)) if g != "" else 0.0


## the mass of one of the good's units, for a good counted in units (a book, a bale of spice); 0 for a good sold by weight
func good_unit_kg(id: String) -> float:
	var e := _good_entry(id)
	if e.has("unit_kg"):
		return float(e["unit_kg"])
	if e.is_empty() and not item_specs.has(id):
		var g := prop_good(id)
		return float((CANONICAL_TRADE_GOOD_MAP[g] as Dictionary).get("unit_kg", 0.0)) if g != "" else 0.0
	return float((item_specs.get(id, {}) as Dictionary).get("unit_kg", 0.0)) if not e.is_empty() else 0.0


## a good that is not cargo: it walks (mounts) or floats (hulls); it is led or launched, never packed
static func good_moves(id: String) -> String:
	return str(_good_entry(id).get("moves", ""))


## what one unit of the good's prop holds, kg: {unit_kg (a whole unit), piece_kg (Array, a stack's slots in fill order)};
## unit_kg 0 when nothing says what the prop holds (an error to fix: give the prop its holds)
func cargo_holds(id: String) -> Dictionary:
	var ids := cargo_prop_ids(id)
	var rule := cargo_rule(str(ids[1]))
	var mode := str(rule["mode"])
	if mode == "stack":
		var pk: Array = rule.get("piece_kg", []) as Array
		var per: Array = []
		var tot := 0.0
		for sl: Variant in (rule["slots"] as Array):
			var v := int((sl as Array)[4])
			var kg := float(pk[v]) if v < pk.size() else 0.0
			per.append(kg)
			tot += kg
		return {"unit_kg": tot, "piece_kg": per}
	var dens := good_density(id)
	var m3 := float(rule.get("holds_m3", 0.0))
	var bear := float(rule.get("holds_kg", 0.0))
	if m3 <= 0.0:
		# a parcel the rules do not list: its container spec's room and strength (BASE_CONTAINER_SPECS), else the item
		# spec's own unit (Skywatch: a stock unit is one parcel of the good)
		for ck: String in container_specs:
			var cs: Dictionary = container_specs[ck] as Dictionary
			if str(cs.get("trade_glb", "")) == str(ids[1]) or ck == str(ids[1]):
				m3 = float(cs.get("cap_m3", 0.0))
				bear = float(cs.get("cap_kg", 0.0))
				break
	var held := 0.0
	if m3 > 0.0 and dens > 0.0:
		held = minf(bear if bear > 0.0 else INF, m3 * dens)
	elif item_specs.has(id):
		held = float((item_specs[id] as Dictionary).get("unit_kg", 0.0))
	var uk := good_unit_kg(id)
	if uk > 0.0 and held > 0.0:
		held = floorf(held / uk + 1e-6) * uk
	return {"unit_kg": held, "piece_kg": []}


## how large one unit of the good is as instantiate_cargo draws it (W, H, D), metres
func cargo_unit_size(id: String) -> Vector3:
	var ids := cargo_prop_ids(id)
	return _cargo_unit_size(str(ids[0] if str(cargo_rule(str(ids[1]))["mode"]) == "parcels" else ids[1]))


## the most of the good a bed takes (kg): its units laid as instantiate_cargo lays them, each holding what it holds
## (`height`, the bed's load depth in metres, sets the layers of parcels when given)
func cargo_bed_kg(id: String, bed: Vector2, layers: int = 1, height: float = 0.0) -> float:
	var ids := cargo_prop_ids(id)
	var mode := cargo_mode(id)
	var o := {"bed": bed, "layers": layers}
	if height > 0.0:
		o["height"] = height
	var lay := _cargo_layout(ids[0] if mode == "parcels" else str(ids[1]), mode, o)
	return float(lay["cols"] * lay["rows"] * lay["layers"]) * float(cargo_holds(id)["unit_kg"])


func instantiate_cargo(id: String, kg: float, culture: String = "", opts: Dictionary = {}) -> Node3D:
	var root := Node3D.new()
	root.name = ("Cargo_" + id).validate_node_name()
	root.set_meta("krator_good", id)
	root.set_meta("cargo_culture", culture)
	root.set_meta("cargo_opts", opts.duplicate())
	if good_moves(id) != "":
		push_error("instantiate_cargo: %s %s, it is not cargo" % [id, good_moves(id)])
		root.set_meta("cargo_error", "moves")
		return root
	sync_cargo(root, kg)
	return root


## redraw `node` (from instantiate_cargo) for a new amount (kg): units are rebuilt only when their count changes; a
## store's heap follows every change
func sync_cargo(node: Node3D, kg: float) -> void:
	if node == null or str(node.get_meta("cargo_error", "")) == "moves":
		return
	var id := str(node.get_meta("krator_good", ""))
	var opts: Dictionary = node.get_meta("cargo_opts", {}) as Dictionary
	var ids := cargo_prop_ids(id)
	var draw_id: String = ids[0]
	var rule := cargo_rule(str(ids[1]))
	var mode := str(rule["mode"])
	var unit_id: String = draw_id if mode == "parcels" else str(rule.get("base", rule.get("bin", draw_id)))
	var lay := _cargo_layout(draw_id if mode == "parcels" else str(ids[1]), mode, opts)
	var cap_units: int = lay["cols"] * lay["rows"] * lay["layers"]
	var holds := cargo_holds(id)
	var unit_kg := float(holds["unit_kg"])
	var piece_kg: Array = holds["piece_kg"] as Array
	var per_unit: int = piece_kg.size() if mode == "stack" else 1
	node.set_meta("cargo_kg", kg)
	node.set_meta("cargo_unit_kg", unit_kg)
	if node.has_meta("cargo_error"):
		node.remove_meta("cargo_error")
	if unit_kg <= 0.0 and not opts.has("count"):
		push_error("instantiate_cargo: nothing says what %s's prop %s holds (cargo_amounts.json or its container spec)" % [id, ids[1]])
		node.set_meta("cargo_error", "no holds")
		return
	# how much is drawn: whole units, and the last one's share (pieces of a stack, the heap of a store), never more than
	# the bed takes: the rest is an overflow, reported
	var units := 0
	var last := 1.0
	var last_pieces := per_unit
	var drawn_kg := kg
	if opts.has("count"):
		units = maxi(0, int(opts["count"]))
		drawn_kg = float(units) * unit_kg
	elif kg > 1e-6:
		drawn_kg = minf(kg, float(cap_units) * unit_kg)
		if mode == "stack":
			# pieces laid until their mass reaches the amount (a part piece is a whole piece: goods are not cut)
			var left := drawn_kg
			units = 0
			while left > 1e-6 and units < cap_units:
				units += 1
				last_pieces = 0
				for k in per_unit:
					if left <= 1e-6:
						break
					left -= float(piece_kg[k])
					last_pieces += 1
		else:
			units = clampi(ceili(drawn_kg / unit_kg - 1e-6), 1, cap_units)
			last = clampf(drawn_kg / unit_kg - float(units - 1), 0.0, 1.0)
	var over := maxf(0.0, kg - float(cap_units) * unit_kg) if not opts.has("count") else 0.0
	node.set_meta("cargo_mode", mode)
	node.set_meta("cargo_units", units)
	node.set_meta("cargo_overflow_kg", over)
	if over > 1e-3 and not bool(opts.get("packed", false)) and not bool(node.get_meta("cargo_overflow_said", false)):
		node.set_meta("cargo_overflow_said", true)
		push_warning("instantiate_cargo: %.1f kg of %s on a bed that takes %.1f kg: %.1f kg has nowhere to go" % [kg, id, float(cap_units) * unit_kg, over])
	var sig := "%s|%s|%d|%d" % [draw_id, mode, units, last_pieces]
	if str(node.get_meta("cargo_sig", "")) != sig:
		for ch: Node in node.get_children():
			ch.free()
		var culture := str(node.get_meta("cargo_culture", ""))
		for u in units:
			var at: Vector3 = _cargo_unit_pos(lay, u)
			var unit: Node3D
			if mode == "parcels":
				unit = instantiate_item_prop(draw_id, 1.0, culture)
			else:
				unit = Node3D.new()
				var shell := instantiate_item_prop(unit_id, 1.0, culture) if (mode == "storage" or rule.has("base")) else null
				if shell != null:
					unit.add_child(shell)
				if mode == "stack":
					var n_p: int = per_unit if u < units - 1 else last_pieces
					var slots: Array = rule["slots"] as Array
					var pieces: Array = rule["pieces"] as Array
					for k in n_p:
						var sl: Array = slots[k] as Array
						var pc := instantiate_item_prop(str(pieces[int(sl[4])]), 1.0, "none")
						pc.position = Vector3(float(sl[0]), float(sl[1]), float(sl[2]))
						pc.rotation.y = float(sl[3])
						unit.add_child(pc)
				else:
					var heap := instantiate_item_prop(str(rule["heap"]), 1.0, "none")
					heap.name = "Heap"
					unit.add_child(heap)
			unit.name = "Unit_%d" % u
			unit.position = at
			node.add_child(unit)
		node.set_meta("cargo_sig", sig)
	if mode == "storage":
		# the heap stands at its share of the bin, scaled in height from the bin's floor (the bin itself never changes)
		var floor_y := float(rule.get("floor", 0.0))
		for u in units:
			var heap_n := node.get_node_or_null("Unit_%d/Heap" % u) as Node3D
			if heap_n != null:
				var h := 1.0 if u < units - 1 else clampf(last, 0.12, 1.0)
				heap_n.scale = Vector3(1.0, h, 1.0)
				heap_n.position.y = floor_y * (1.0 - h)


## a unit's footprint and the grid on the bed: {size: Vector3, cols, rows, layers}
func _cargo_layout(prop: String, mode: String, opts: Dictionary) -> Dictionary:
	var size := _cargo_unit_size(prop)
	var bed: Vector2 = opts.get("bed", Vector2(2.0 * size.x + CARGO_GAP, 2.0 * size.z + CARGO_GAP)) as Vector2
	var cols := maxi(1, floori((bed.x + CARGO_GAP) / (size.x + CARGO_GAP)))
	var rows := maxi(1, floori((bed.y + CARGO_GAP) / (size.z + CARGO_GAP)))
	# parcels and stacks (a pallet on a pallet) go in layers: as many as the bed's load depth (`height`, metres) takes,
	# else `layers`; a store's open bins do not
	var layers := 1
	if mode == "parcels" or mode == "stack":
		layers = maxi(1, floori((float(opts["height"]) + 1e-4) / maxf(0.01, size.y))) if opts.has("height") else maxi(1, int(opts.get("layers", 1)))
	if opts.has("count"):
		var c := int(opts["count"])
		if c > cols * rows * layers:
			cols = ceili(float(c) / float(rows * layers))
	return {"size": size, "cols": cols, "rows": rows, "layers": layers}


## where unit `u` stands: the bottom layer first, row by row from the back, centred on the bed
static func _cargo_unit_pos(lay: Dictionary, u: int) -> Vector3:
	var size: Vector3 = lay["size"]
	var cols: int = lay["cols"]
	var rows: int = lay["rows"]
	var per_layer := cols * rows
	var layer := u / per_layer
	var r := (u % per_layer) / cols
	var c := u % cols
	return Vector3((float(c) - float(cols - 1) * 0.5) * (size.x + CARGO_GAP), float(layer) * size.y,
		(float(r) - float(rows - 1) * 0.5) * (size.z + CARGO_GAP))


## the full prop's size (W, H, D): the bounds of its parts (the whole stack or store, not the base)
func _cargo_unit_size(prop: String) -> Vector3:
	_ensure_any_parts(prop)
	var box := AABB()
	var first := true
	for pv: Variant in (_item_mesh_cache.get(prop, []) as Array):
		var pd: Dictionary = pv as Dictionary
		var b: AABB = (pd["xform"] as Transform3D) * (pd["mesh"] as Mesh).get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box.size if not first else Vector3(0.5, 0.4, 0.4)


# Dynamically attaches or swaps modular cultural emblems, seals, and cordage flourishes onto any socketed parcel or container!
static func apply_cultural_packaging(target_node: Node3D, raw_culture: String) -> int:
	if target_node == null:
		return 0
	var cult := resolve_packaging_culture(raw_culture)
	var socket_pairs := [
		["Socket_Emblem_Front", "Socket_Emblem", "Socket_ShippingTag", "Emblem_" + cult, "Tag_" + cult],
		["Socket_Seal_Top", "Socket_Seal", "Socket_CultureSeal", "Seal_" + cult, "Seal_" + cult],
		["Socket_Flourish_Tie", "Socket_Flourish", "Socket_TrimCloth", "Flourish_" + cult, "Cloth_" + cult],
	]
	var attached := 0
	_ensure_packaging_kit()
	for pair_v: Array in socket_pairs:
		var primary_nm := String(pair_v[0])
		var fallback_nm := String(pair_v[1])
		var alt_sock_nm := String(pair_v[2])
		var piece_key := String(pair_v[3])
		var alt_piece_key := String(pair_v[4])
		var found := target_node.find_children(primary_nm, "Node3D", true, false)
		if found.is_empty():
			found = target_node.find_children(fallback_nm, "Node3D", true, false)
		if found.is_empty():
			found = target_node.find_children(alt_sock_nm, "Node3D", true, false)
		for sn_v: Node in found:
			var sock := sn_v as Node3D
			if sock == null:
				continue
			for old_ch: Node in sock.get_children():
				old_ch.free()
			if cult == "" or cult == "none":
				continue
			var eff_piece := piece_key if _packaging_parts.has(piece_key) else (alt_piece_key if _packaging_parts.has(alt_piece_key) else "")
			if eff_piece == "":
				continue
			var badge := Node3D.new()
			badge.name = eff_piece
			for pv: Variant in (_packaging_parts[eff_piece] as Array):
				var pd: Dictionary = pv as Dictionary
				var mi := MeshInstance3D.new()
				mi.mesh = pd["mesh"] as Mesh
				mi.transform = pd["xform"] as Transform3D
				if pd.get("mat") != null:
					mi.material_override = pd["mat"] as Material
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_end = 26.0
				mi.visibility_range_end_margin = 3.0
				badge.add_child(mi)
			sock.add_child(badge)
			attached += 1
	return attached


func instantiate_storage_container(container_kind: String, stored_items: Dictionary, contents_visible: bool = false, bay_count: int = 1, culture: String = "", stack: int = 0) -> Node3D:
	if not _container_mesh_cache.has(container_kind):
		_ensure_container_parts(container_kind)
	var root := Node3D.new()
	root.name = ("Storage_" + container_kind).validate_node_name()
	var cspec: Dictionary = container_specs.get(container_kind, {}) as Dictionary
	var csz: Vector3 = cspec.get("size", Vector3(0.85, 0.70, 0.70)) as Vector3
	var csockets: Dictionary = _container_socket_cache.get(container_kind, {}) as Dictionary

	var shell := Node3D.new()
	shell.name = "ContainerShell"
	root.add_child(shell)
	# every container the bay has is drawn (CARGO.md: a store holds only what its drawn containers hold): a grid along the
	# bay's line, closed ones piled `stack` high, rows going back; each part of the container is one MultiMesh for the bay
	var n_units: int = maxi(1, bay_count)
	var st: int = stack if stack > 0 else int(cspec.get("stack", 1))
	var grid: Array = storage_grid(csz, n_units, st)
	root.set_meta("storage_grid", grid)
	root.set_meta("storage_size", csz)
	for pv: Variant in (_container_mesh_cache.get(container_kind, []) as Array):
		var pd: Dictionary = pv as Dictionary
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = pd["mesh"] as Mesh
		mm.instance_count = n_units
		for ui: int in range(n_units):
			mm.set_instance_transform(ui, Transform3D(Basis.IDENTITY, grid[ui] as Vector3) * (pd["xform"] as Transform3D))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		if pd.get("mat") != null:
			mmi.material_override = pd["mat"] as Material
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = 68.0
		mmi.visibility_range_end_margin = 6.0
		shell.add_child(mmi)
	for ui: int in range(n_units):
		var unit_node := Node3D.new()
		unit_node.name = "ContainerUnit_%d" % ui
		unit_node.position = grid[ui] as Vector3
		shell.add_child(unit_node)
		for sk_name: String in csockets.keys():
			var sn := Node3D.new()
			sn.name = sk_name
			sn.transform = csockets[sk_name] as Transform3D
			unit_node.add_child(sn)
	var lift_pal := 0.0

	var eff_cult := resolve_packaging_culture(culture if culture != "" else default_culture)
	if eff_cult == "" and not stored_items.is_empty():
		for gk_v in stored_items.keys():
			if float(stored_items[gk_v]) >= 0.25:
				eff_cult = _infer_item_culture(str(gk_v), "")
				if eff_cult != "":
					break
	if eff_cult != "" and eff_cult != "none":
		apply_cultural_packaging(shell, eff_cult)

	var contents := Node3D.new()
	contents.name = "StoredContents"
	contents.visible = contents_visible
	contents.position = Vector3(0.0, lift_pal + csz.y * 0.62, 0.0)
	root.add_child(contents)
	root.set_meta("container_culture", eff_cult)
	root.set_meta("container_kind", container_kind)
	sync_container_contents(root, stored_items, contents_visible)
	return root


func sync_container_contents(container_node: Node3D, stored_items: Dictionary, contents_visible: bool) -> void:
	if container_node == null:
		return
	var contents := container_node.get_node_or_null("StoredContents") as Node3D
	if contents == null:
		return
	contents.visible = contents_visible
	var cont_cult := str(container_node.get_meta("container_culture", ""))
	var want_ids: Array[String] = []
	for gk_v: Variant in stored_items.keys():
		var gk: String = str(gk_v)
		if float(stored_items[gk]) >= 0.25 and (item_specs.has(gk) or tool_specs.has(gk) or has_char_prop(gk)):
			want_ids.append(gk)
	want_ids.sort()

	var existing: Dictionary = {}
	for ch: Node in contents.get_children():
		var gid: String = str(ch.get_meta("item_id", ""))
		if gid == "" or not want_ids.has(gid):
			ch.free()
		else:
			existing[gid] = ch

	var n_items: int = want_ids.size()
	for idx: int in range(n_items):
		var gid2: String = want_ids[idx]
		var qty_f: float = float(stored_items.get(gid2, 0.0))
		var prop_n: Node3D = existing.get(gid2, null) as Node3D
		if prop_n == null:
			prop_n = instantiate_item_prop(gid2, STORE_SAMPLE_SCALE, cont_cult)
			prop_n.set_meta("item_id", gid2)
			contents.add_child(prop_n)
		# a store's contents are a sample of each good it holds, all one size: how much is the store's to say (its panel),
		# not the sample's (CARGO.md: a prop is never scaled to mean "less")
		var ring_r: float = 0.0 if n_items == 1 else 0.18
		var ang: float = TAU * float(idx) / float(maxi(1, n_items))
		prop_n.position = Vector3(cos(ang) * ring_r, 0.02 * float(idx % 2), sin(ang) * ring_r)
		prop_n.rotation.y = ang * 0.5
		prop_n.scale = Vector3.ONE * STORE_SAMPLE_SCALE
		prop_n.set_meta("qty", qty_f)



## where a bay's `n` containers stand (each one's foot, bay-local): in columns `stack` high, at most `cols` columns along
## the bay's line (x) centred on its origin, further rows behind (+z). An open container is never stacked
static func storage_grid(size: Vector3, n: int, stack: int = 1, cols: int = 4) -> Array:
	var per_col := maxi(1, stack)
	var ncols := clampi(ceili(float(n) / float(per_col)), 1, maxi(1, cols))
	var out: Array = []
	for i in n:
		var col_i := (i / per_col) % ncols
		var row := (i / per_col) / ncols
		out.append(Vector3((float(col_i) - float(ncols - 1) * 0.5) * (size.x + 0.06), float(i % per_col) * size.y,
			float(row) * (size.z + 0.10)))
	return out


## a container's sections: the strips of its floor that keep goods apart, each {x, bed (W, D), height, share}
func storage_sections(container_kind: String) -> Array:
	var cspec: Dictionary = container_specs.get(container_kind, {}) as Dictionary
	var csz: Vector3 = cspec.get("size", Vector3(0.85, 0.70, 0.70)) as Vector3
	var n := maxi(1, int(cspec.get("sections", 1)))
	var inner := Vector2(csz.x * 0.86, csz.z * 0.84)
	var out: Array = []
	for k in n:
		out.append({"x": (float(k) - float(n - 1) * 0.5) * inner.x / float(n), "bed": Vector2(inner.x / float(n) - 0.02, inner.y),
			"height": csz.y * 0.8, "share": 1.0 / float(n)})
	return out


## draw what each container of a bay holds (`loads[unit]` = Array of [good, kg] by section, "" for an empty one) as the
## goods themselves (instantiate_cargo) on each section's floor; a unit redrawn only when its goods change. The load is
## bounded by the container (its room at the good's density, its strength: the sim's own sections); inside it the
## parcels are drawn `packed`: as many as the floor and depth lay, the container's packing past that not drawn
## piece by piece and not an overflow
func sync_container_loads(container_node: Node3D, loads: Array, contents_visible: bool) -> void:
	if container_node == null:
		return
	var contents := container_node.get_node_or_null("StoredContents") as Node3D
	if contents == null:
		return
	contents.position = Vector3.ZERO
	contents.visible = contents_visible
	if not contents_visible:
		return
	var kind := str(container_node.get_meta("container_kind", ""))
	var secs := storage_sections(kind)
	var grid: Array = container_node.get_meta("storage_grid", []) as Array
	var cult := str(container_node.get_meta("container_culture", ""))
	var bulk := bool((container_specs.get(kind, {}) as Dictionary).get("bulk", false))
	var keep: Dictionary = {}
	for ui in mini(loads.size(), grid.size()):
		var row: Array = loads[ui] as Array
		for si in mini(row.size(), secs.size()):
			var gk: Array = row[si] as Array
			var good := str(gk[0])
			if good == "" or float(gk[1]) <= 1e-6:
				continue
			var nm := "Load_%d_%d" % [ui, si]
			keep[nm] = true
			var sec: Dictionary = secs[si] as Dictionary
			var ld := contents.get_node_or_null(nm) as Node3D
			if ld != null and str(ld.get_meta("krator_good", "")) != good:
				ld.free()
				ld = null
			if bulk:
				# loose in a bin: a heap of the good at its share of what the section takes, from the floor
				var frac := clampf(float(gk[1]) / maxf(1e-3, float(gk[2]) if gk.size() > 2 else float(gk[1])), 0.04, 1.0)
				if ld == null:
					ld = _bulk_heap(good, sec["bed"] as Vector2)
					ld.name = nm
					ld.set_meta("krator_good", good)
					contents.add_child(ld)
				ld.position = (grid[ui] as Vector3) + Vector3(float(sec["x"]), 0.06, 0.0)
				ld.scale = Vector3(1.0, float(sec["height"]) * frac, 1.0)
				ld.set_meta("cargo_kg", float(gk[1]))
				continue
			if ld == null:
				ld = instantiate_cargo(good, float(gk[1]), cult, {"bed": sec["bed"], "height": sec["height"], "packed": true})
				ld.name = nm
				ld.position = (grid[ui] as Vector3) + Vector3(float(sec["x"]), 0.06, 0.0)
				contents.add_child(ld)
			else:
				sync_cargo(ld, float(gk[1]))
	for ch: Node in contents.get_children():
		if not keep.has(str(ch.name)):
			ch.free()


## a heap of a loose good filling a section's floor, one metre high at scale 1 (scaled to its fill): its tint, linear
func _bulk_heap(good: String, bed: Vector2) -> Node3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(bed.x, 1.0, bed.y)
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	var tint: Color = (item_specs.get(good, {}) as Dictionary).get("tint", Color(0.6, 0.55, 0.45)) as Color
	m.albedo_color = tint.srgb_to_linear()
	m.roughness = 0.95
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var root := Node3D.new()
	mi.position = Vector3(0.0, 0.5, 0.0)
	root.add_child(mi)
	return root


func _ensure_char_prop_parts(prop_id: String) -> void:
	if _item_mesh_cache.has(prop_id):
		return
	_ensure_char_prop_specs()
	var trade_cand := "%s/%s.glb" % [TRADE_PROPS_DIR, prop_id]
	var t_res := _extract_glb_meshes_and_sockets(trade_cand, 0.0, true)
	if not (t_res["parts"] as Array).is_empty():
		_item_mesh_cache[prop_id] = t_res["parts"]
		_item_socket_cache[prop_id] = t_res["sockets"]
		_item_source_kind[prop_id] = "trade_glb"
		return
	var char_cand := "%s/%s.glb" % [CHAR_PROPS_DIR, prop_id]
	var c_res := _extract_glb_meshes_and_sockets(char_cand, 0.42, false)
	if not (c_res["parts"] as Array).is_empty():
		_item_mesh_cache[prop_id] = c_res["parts"]
		_item_socket_cache[prop_id] = c_res["sockets"]
		_item_source_kind[prop_id] = "char_prop_glb"
		return
	_item_mesh_cache[prop_id] = _build_tailored_good_parts(prop_id, {"tint": Color(0.76, 0.68, 0.52)})
	_item_socket_cache[prop_id] = {"Socket_Emblem_Front": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.15, 0.152))}
	_item_source_kind[prop_id] = "compound_mesh"


func _ensure_item_parts(item_id: String) -> void:
	if _item_mesh_cache.has(item_id):
		return
	var spec: Dictionary = item_specs.get(item_id, {}) as Dictionary
	var t_glb: String = str(spec.get("trade_glb", item_id))

	# Priority 1A: Exact-scale modular pan-cultural trade `.glb` in `res://data/props/trade/` (preserves authored `size_m` & `min_y = 0.0`!)
	for trade_cand: String in [
		"%s/%s.glb" % [TRADE_PROPS_DIR, item_id],
		"%s/%s.glb" % [TRADE_PROPS_DIR, t_glb],
	]:
		var tr := _extract_glb_meshes_and_sockets(trade_cand, 0.0, true)
		if not (tr["parts"] as Array).is_empty():
			_item_mesh_cache[item_id] = tr["parts"]
			_item_socket_cache[item_id] = tr["sockets"]
			_item_source_kind[item_id] = "trade_glb"
			return

	# Priority 1B: Bespoke character prop `.glb` in `res://data/characters/pieces/props/<t_glb>.glb` (recentered from palm grip to resting base)
	if t_glb != "":
		var cr := _extract_glb_meshes_and_sockets("%s/%s.glb" % [CHAR_PROPS_DIR, t_glb], 0.55, false)
		if not (cr["parts"] as Array).is_empty():
			_item_mesh_cache[item_id] = cr["parts"]
			_item_socket_cache[item_id] = cr["sockets"]
			_item_source_kind[item_id] = "trade_glb"
			return

	# Priority 2: Prototype in `resources.glb` or `catalog-props.glb`
	if vehicles_loader != null:
		var r_proto: String = str(spec.get("res_proto", ""))
		if r_proto != "":
			var vp := _extract_vehicle_proto_parts("resources", r_proto, 0.42)
			if not vp.is_empty():
				_item_mesh_cache[item_id] = vp
				_item_socket_cache[item_id] = {}
				_item_source_kind[item_id] = "vehicles_proto"
				return
		var c_proto: String = str(spec.get("cat_proto", ""))
		if c_proto != "" and item_id in ["charcoal_fuel", "ancient_salvage", "poultice"]:
			var cp := _extract_vehicle_proto_parts("catalog-props", c_proto, 0.48)
			if not cp.is_empty():
				_item_mesh_cache[item_id] = cp
				_item_socket_cache[item_id] = {}
				_item_source_kind[item_id] = "vehicles_proto"
				return

	# Priority 3: Character hand-prop `.glb`
	var h_prop: String = str(spec.get("hand_prop", ""))
	if h_prop != "":
		var hr := _extract_glb_meshes_and_sockets("%s/%s.glb" % [CHAR_PROPS_DIR, h_prop], 0.48, false)
		if not (hr["parts"] as Array).is_empty():
			_item_mesh_cache[item_id] = hr["parts"]
			_item_socket_cache[item_id] = hr["sockets"]
			_item_source_kind[item_id] = "char_prop_glb"
			return

	# Priority 4: Tailored compound mesh
	_item_mesh_cache[item_id] = _build_tailored_good_parts(item_id, spec)
	_item_socket_cache[item_id] = {"Socket_Emblem_Front": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.14, 0.152))}
	_item_source_kind[item_id] = "compound_mesh"


func _ensure_tool_parts(tool_id: String) -> void:
	if _item_mesh_cache.has(tool_id):
		return
	var spec: Dictionary = tool_specs.get(tool_id, {}) as Dictionary
	var t_glb: String = str(spec.get("trade_glb", ""))
	if t_glb != "":
		var r0 := _extract_glb_meshes_and_sockets("%s/%s.glb" % [CHAR_PROPS_DIR, t_glb], 0.50, false)
		if not (r0["parts"] as Array).is_empty():
			_item_mesh_cache[tool_id] = r0["parts"]
			_item_socket_cache[tool_id] = r0["sockets"]
			_item_source_kind[tool_id] = "trade_glb"
			return
	var g_id: String = str(spec.get("glb", tool_id))
	var r1 := _extract_glb_meshes_and_sockets("%s/%s.glb" % [CHAR_PROPS_DIR, g_id], 0.50, false)
	if (r1["parts"] as Array).is_empty():
		_item_mesh_cache[tool_id] = _build_tailored_good_parts(tool_id, {"cat": "upkeep_good", "tint": Color(0.75, 0.65, 0.40)})
		_item_socket_cache[tool_id] = {}
		_item_source_kind[tool_id] = "compound_mesh"
	else:
		_item_mesh_cache[tool_id] = r1["parts"]
		_item_socket_cache[tool_id] = r1["sockets"]
		_item_source_kind[tool_id] = "char_prop_glb"


func _ensure_container_parts(c_kind: String) -> void:
	if _container_mesh_cache.has(c_kind):
		return
	var spec: Dictionary = container_specs.get(c_kind, {"size": Vector3(0.85, 0.70, 0.70)}) as Dictionary
	var c_tglb := str(spec.get("trade_glb", "container_" + c_kind))
	if c_tglb != "":
		var tc := _extract_glb_meshes_and_sockets("%s/%s.glb" % [TRADE_PROPS_DIR, c_tglb], 0.0, true)
		if not (tc["parts"] as Array).is_empty():
			_container_mesh_cache[c_kind] = tc["parts"]
			_container_socket_cache[c_kind] = tc["sockets"]
			return

	var sz: Vector3 = spec.get("size", Vector3(0.86, 0.68, 0.68)) as Vector3
	_container_socket_cache[c_kind] = {
		"Socket_Emblem_Front": Transform3D(Basis.IDENTITY, Vector3(0.0, sz.y * 0.52, sz.z * 0.5 + 0.006)),
		"Socket_Seal_Top": Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, sz.y + 0.006, 0.0)),
	}
	var c_proto: String = str(spec.get("cat_proto", ""))
	if vehicles_loader != null and c_proto != "":
		var vparts: Array = _extract_vehicle_proto_parts("catalog-props", c_proto, 1.15)
		if not vparts.is_empty():
			_container_mesh_cache[c_kind] = vparts
			return

	var parts: Array = []
	var body_bm := BoxMesh.new()
	body_bm.size = Vector3(sz.x, sz.y * 0.86, sz.z)
	var lid_bm := BoxMesh.new()
	lid_bm.size = Vector3(sz.x + 0.04, sz.y * 0.16, sz.z + 0.04)
	var is_metal_box: bool = c_kind in ["optic_strongbox", "treasury_coffer"]
	var main_mat: Material = _mat("timber_dark" if is_metal_box else "timber_warm", Color(0.30, 0.21, 0.13) if is_metal_box else Color(0.52, 0.36, 0.20))
	var trim_mat: Material = _mat("gilt_bronze" if c_kind == "treasury_coffer" else "brass", Color(0.88, 0.70, 0.28))
	parts.append({"mesh": body_bm, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, sz.y * 0.43, 0.0)), "mat": main_mat})
	parts.append({"mesh": lid_bm, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, sz.y * 0.92, 0.0)), "mat": trim_mat if is_metal_box else main_mat})
	var strap_bm := BoxMesh.new()
	strap_bm.size = Vector3(0.06, sz.y + 0.02, sz.z + 0.05)
	for sx: float in [-0.28, 0.28]:
		parts.append({"mesh": strap_bm, "xform": Transform3D(Basis.IDENTITY, Vector3(sx * sz.x, sz.y * 0.50, 0.0)), "mat": trim_mat})
	_container_mesh_cache[c_kind] = parts


func _build_tailored_good_parts(item_id: String, spec: Dictionary) -> Array:
	var tint: Color = spec.get("tint", Color(0.80, 0.72, 0.55)) as Color
	var parts: Array = []
	if item_id == "lens_blanks":
		var ring := CylinderMesh.new()
		ring.top_radius = 0.20; ring.bottom_radius = 0.21; ring.height = 0.08; ring.radial_segments = 16
		var glass := CylinderMesh.new()
		glass.top_radius = 0.17; glass.bottom_radius = 0.17; glass.height = 0.09; glass.radial_segments = 16
		parts.append({"mesh": ring, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.04, 0.0)), "mat": _mat("brass", Color(0.86, 0.68, 0.26))})
		parts.append({"mesh": glass, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.045, 0.0)), "mat": _mat("lens_glass", tint)})
	elif item_id in ["precision_parts", "brass_optics"]:
		var box := BoxMesh.new()
		box.size = Vector3(0.38, 0.20, 0.28)
		var tube := CylinderMesh.new()
		tube.top_radius = 0.055; tube.bottom_radius = 0.070; tube.height = 0.36; tube.radial_segments = 12
		parts.append({"mesh": box, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.10, 0.0)), "mat": _mat("timber_dark", Color(0.28, 0.18, 0.11))})
		parts.append({"mesh": tube, "xform": Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(0.0, 0.23, 0.0)), "mat": _mat("brass", tint)})
	elif item_id in ["cloth", "cotton_bale"]:
		var roll := CylinderMesh.new()
		roll.top_radius = 0.13; roll.bottom_radius = 0.13; roll.height = 0.48; roll.radial_segments = 14
		var m_cloth := _tinted_std(tint, 0.85, 0.0)
		parts.append({"mesh": roll, "xform": Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(0.0, 0.13, -0.07)), "mat": m_cloth})
		parts.append({"mesh": roll, "xform": Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(0.0, 0.13, 0.09)), "mat": m_cloth})
	elif item_id == "bronze_ingots":
		var bar := BoxMesh.new()
		bar.size = Vector3(0.34, 0.08, 0.12)
		var m_brz := _mat("gilt_bronze", tint)
		for bi: int in range(3):
			parts.append({"mesh": bar, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.04 + float(bi / 2) * 0.08, (-0.07 if bi == 0 else (0.07 if bi == 1 else 0.0)))), "mat": m_brz})
	else:
		var parcel := BoxMesh.new()
		parcel.size = Vector3(0.38, 0.28, 0.30)
		parts.append({"mesh": parcel, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.14, 0.0)), "mat": _tinted_std(tint, 0.82, 0.05)})
	return parts


# When `preserve_exact_origin == true` (`res://data/props/trade/*.glb`), preserves exact 1:1 metre scale and `(0,0,0)` bottom-center origin + sockets!
func _extract_glb_meshes_and_sockets(res_path: String, max_extent_target: float, preserve_exact_origin: bool = false) -> Dictionary:
	if not FileAccess.file_exists(res_path) or KratorGalleryNav.is_lfs_pointer(res_path):
		return {"parts": [], "sockets": {}}
	var root: Node = null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var abs_p := ProjectSettings.globalize_path(res_path)
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(abs_p, st) == OK:
		preload("res://krator/glb_tex_share.gd").share_file(st, abs_p)
		root = doc.generate_scene(st)
	elif ResourceLoader.exists(res_path):
		var sc_res := load(res_path)
		if sc_res is PackedScene:
			root = (sc_res as PackedScene).instantiate()
	if root == null:
		return {"parts": [], "sockets": {}}

	var raw: Array = []
	var sockets: Dictionary = {}
	var bmin := Vector3(1e9, 1e9, 1e9)
	var bmax := Vector3(-1e9, -1e9, -1e9)
	for n_v: Node in root.find_children("*", "Node3D", true, false):
		var nd := n_v as Node3D
		if nd == null:
			continue
		if String(nd.name).begins_with("Socket_"):
			sockets[String(nd.name)] = _accum_local_xform(root, nd)
		if nd is MeshInstance3D:
			var mi := nd as MeshInstance3D
			if mi.mesh == null:
				continue
			var nm_low := mi.name.to_lower()
			if nm_low.ends_with("-convcolonly") or nm_low.contains("collider"):
				continue
			var xf: Transform3D = _accum_local_xform(root, mi)
			var ab: AABB = xf * mi.mesh.get_aabb()
			bmin = bmin.min(ab.position)
			bmax = bmax.max(ab.end)
			raw.append({"mesh": mi.mesh, "xform": xf, "mat": mi.material_override})
	if root is MeshInstance3D and (root as MeshInstance3D).mesh != null:
		var mroot := root as MeshInstance3D
		var ab0: AABB = mroot.mesh.get_aabb()
		bmin = bmin.min(ab0.position)
		bmax = bmax.max(ab0.end)
		raw.append({"mesh": mroot.mesh, "xform": Transform3D.IDENTITY, "mat": mroot.material_override})
	root.free()
	if raw.is_empty():
		return {"parts": [], "sockets": {}}

	if preserve_exact_origin:
		return {"parts": raw, "sockets": sockets}

	var span: Vector3 = bmax - bmin
	var max_dim: float = maxf(0.05, maxf(span.x, maxf(span.y, span.z)))
	var sc: float = clampf(max_extent_target / max_dim, 0.35, 1.85) if max_extent_target > 0.0 else 1.0
	var center_xz := Vector3((bmin.x + bmax.x) * 0.5, bmin.y, (bmin.z + bmax.z) * 0.5)
	for rd_v: Variant in raw:
		var rd: Dictionary = rd_v as Dictionary
		var xf0: Transform3D = rd["xform"] as Transform3D
		xf0.origin = (xf0.origin - center_xz) * sc
		xf0.basis = xf0.basis.scaled(Vector3.ONE * sc)
		rd["xform"] = xf0
	for sk_k: String in sockets.keys():
		var sxf: Transform3D = sockets[sk_k] as Transform3D
		sxf.origin = (sxf.origin - center_xz) * sc
		sockets[sk_k] = sxf
	return {"parts": raw, "sockets": sockets}


func _extract_glb_meshes(res_path: String, max_extent_target: float) -> Array:
	return _extract_glb_meshes_and_sockets(res_path, max_extent_target, false)["parts"] as Array


func _extract_vehicle_proto_parts(col_id: String, key: String, max_extent_target: float) -> Array:
	if vehicles_loader == null or not vehicles_loader.has_method("get_proto"):
		return []
	var proto: Dictionary = vehicles_loader.call("get_proto", col_id, key, 0) as Dictionary
	if proto.is_empty():
		return []
	var surfs: Array = proto.get("surfaces", []) as Array
	if surfs.is_empty():
		return []
	var bmin := Vector3(1e9, 1e9, 1e9)
	var bmax := Vector3(-1e9, -1e9, -1e9)
	var meshes: Array[ArrayMesh] = []
	for si: int in range(surfs.size()):
		var sd: Dictionary = surfs[si] as Dictionary
		var am: ArrayMesh = sd.get("array_mesh", null) as ArrayMesh
		if am == null or am.get_surface_count() == 0:
			continue
		var ab: AABB = am.get_aabb()
		bmin = bmin.min(ab.position)
		bmax = bmax.max(ab.end)
		meshes.append(am)
	if meshes.is_empty():
		return []
	var span: Vector3 = bmax - bmin
	var max_d: float = maxf(0.1, maxf(span.x, maxf(span.y, span.z)))
	var sc: float = clampf(max_extent_target / max_d, 0.18, 1.25)
	var off := Vector3(-(bmin.x + bmax.x) * 0.5 * sc, -bmin.y * sc, -(bmin.z + bmax.z) * 0.5 * sc)
	var xform := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * sc), off)
	var out: Array = []
	for am_use: ArrayMesh in meshes:
		out.append({"mesh": am_use, "xform": xform, "mat": null})
	return out


static func _accum_local_xform(anc: Node, leaf: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = leaf
	while cur != null and cur != anc:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


func _mat(mat_key: String, fallback_col: Color) -> Material:
	if mat_lib != null and mat_lib.has_method("get_mat"):
		var m: Material = mat_lib.call("get_mat", mat_key) as Material
		if m != null:
			return m
	return _tinted_std(fallback_col, 0.55, 0.25)


func _tinted_std(col: Color, rough: float, met: float) -> StandardMaterial3D:
	var ck := "%s|%.2f|%.2f" % [col.to_html(false), rough, met]
	if _tinted_mat_cache.has(ck):
		return _tinted_mat_cache[ck] as StandardMaterial3D
	var sm := StandardMaterial3D.new()
	sm.albedo_color = col
	sm.roughness = rough
	sm.metallic = met
	_tinted_mat_cache[ck] = sm
	return sm
