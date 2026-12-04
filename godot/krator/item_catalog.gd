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
		"label": "Carved Cream-Tuff & Bronze-Pinned Ṣilbaru Silver Ingot Strongbox", "cat_proto": "", "trade_glb": "zeijani_silbaru_silver_tuff_coffer", "culture": "zeijani",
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
}

static var _char_prop_specs_loaded: bool = false
static var _char_prop_specs: Dictionary = {}   # prop_id -> Dictionary from props.json
static var _packaging_loaded: bool = false
static var _packaging_parts: Dictionary = {}   # node_name ("Emblem_jimjam", etc.) -> Array[Dictionary {mesh, xform, mat}]
static var _shared_default: KratorItemCatalog = null

# The trade goods, by their canonical ids (openworld/trade-gemini.json `per_good`, 118; and the sim's own `cookingoil` and
# `petroleum`), each to the cargo prop that carries it (res://data/props/trade/<prop>.glb). `fallback` is the generic
# container drawn while a good's own prop is not built yet (the scope: MASTER-SCOPE-INDEX.md, "Unimplemented Trade Goods").
# The oils are two goods: petroleum (the table's `oil`, "crude oil & petrol", a fuel) is the riveted naphtha drum,
# cooking oil (a food: the sim split `oil` into `cookingoil` and `petroleum`, claude/sim-master-1203 7ac2954e4) the glazed
# jar crate. godot/tools/build_trade_goods_wave.py builds the goods it lists; godot/tests/trade_goods_map_test.gd checks this.
const CANONICAL_TRADE_GOOD_MAP: Dictionary = {
	"cordage": {"prop": "spinner_cord_cable_reel"},
	"paper": {"prop": "palm_paper_ream"},
	"cloth": {"prop": "kalamkari_cloth_bolt"},
	"cotton": {"prop": "cotton_bale"},
	"dried-fruit": {"prop": "date_dragonblood_fardel"},
	"reagent": {"prop": "korona_reagent_herb_bale"},
	"tea": {"prop": "tea_chest"},
	"cacao": {"prop": "throne_clove_cacao_fardel"},
	"incense": {"prop": "frankincense_resin_sack"},
	"spice-tropical": {"prop": "throne_clove_cacao_fardel"},
	"dye-tropical": {"prop": "bay_murex_royal_dye_amphora"},
	"spice-highland": {"prop": "saffron_lichen_dye_bale"},
	"dye-temperate": {"prop": "blitrit_purple_dye_vat_cask"},
	"pearls": {"prop": "pearl_nacre_ambergris_strongbox"},
	"wine": {"prop": "mepe_qvevri_wax_amphora"},
	"silk": {"prop": "spider_silk_hawser_reel"},
	"ria-amber": {"prop": "north_rim_amber_strongbox"},
	"frost-coral": {"prop": "frost_coral_brine_carboy"},
	"ranjrum": {"prop": "port_mira_ranjrum_cask_pallet"},
	"champagne": {"prop": "tone_champagne_urushi_case"},
	"qiviut": {"prop": "qiviut_fleece_bale"},
	"archaeotech": {"prop": "theodiga_deviser_artifact_crate"},
	"iron": {"prop": "iron_bloom_tally_bundle"},
	"bronze": {"prop": "bronze_ingot_stack"},
	"paktong": {"prop": "paktong_ingot_nephrite_cradle"},
	"magnets": {"prop": "lodestone_cushioned_basket"},
	"nickel": {"prop": "pycnandra_nickel_bioash_cask"},
	"rare-earth": {"prop": "rare_earth_carboy_crate"},
	"sulfur": {"prop": "sulfur_block_stack"},
	"salt": {"prop": "salt_block"},
	"saltpeter": {"prop": "mirabilis_hv_insulator_saltpeter_crate"},
	"pitch-tar": {"prop": "bitumen_pitch_keg"},
	"potash": {"prop": "farside_kelp_potash_coral_lime_barrel"},
	"machine-wax": {"prop": "machine_wax_ingot_crate"},
	"silver": {"prop": "zeijani_silbaru_silver_tuff_coffer"},
	"gold": {"prop": "placer_gold_pouch"},
	"gems": {"prop": "emerald_turquoise_ore_box"},
	"scrap": {"prop": "ancient_salvage_crate"},
	"isle-spice": {"prop": "throne_wild_ranj_resin_fardel"},
	"electrics": {"prop": "electrics_dynamo_crate"},
	"fungal": {"prop": "zeijani_alecap_fungal_crock_rack"},
	"porcelain": {"prop": "lux_celadon_porcelain_jar_crate"},
	"superconductors": {"prop": "superconductor_cryo_case"},
	"energy-cells": {"prop": "yusar_cybernetics_energy_cell_rack"},
	"cybernetics": {"prop": "yusar_cybernetics_energy_cell_rack"},
	"books": {"prop": "chapterhouse_sutra_crate"},
	"lenses": {"prop": "crown_flint_lens_case"},
	"lung-salt": {"prop": "goldroot_bundle"},
	"food": {"prop": "rice_sack"},
	"marble": {"prop": "voth_obsidian_marble_slab_cradle"},
	"alabaster": {"prop": "jimjam_alabaster_onyx_tracery_crate"},
	"nephrite-jade": {"prop": "nephrite_weregild_crate"},
	"mounts": {"prop": "ironwood_arena_beast_cage"},
	"oil": {"prop": "petroleum_naphtha_drum"},
	"petroleum": {"prop": "petroleum_naphtha_drum"},
	"cookingoil": {"prop": "cookingoil_jar_crate"},
	"ship-timber": {"prop": "naval_spar_ship_timber_cradle"},
	"coal": {"prop": "coal_hopper_barge_basket"},
	"fireclay": {"prop": "refractory_fireclay_crucible_crate"},
	"alkali": {"prop": "catch_alkali_natron_keg"},
	"timber": {"prop": "joinery_timber_plank_stack"},
	"peat": {"prop": "footfall_malting_peat_bale"},
	"copper": {"prop": "copper_ingot_oxhide_stack"},
	"zinc": {"prop": "zinc_brass_spelter_bar_crate"},
	"gunpowder": {"prop": "corned_gunpowder_hazard_keg"},
	"silica-sand": {"prop": "washed_silica_cullet_sack"},
	"clay": {"prop": "potters_clay_pug_bale"},
	"brick": {"prop": "jimjam_silt_brick_pallet"},
	"tin": {"prop": "stamped_tin_pig_bundle"},
	"sugar": {"prop": "cane_sugarloaf_manna_crate", "fallback": "container_slatted_crate"},
	"whiskey": {"prop": "charred_oak_whiskey_cask", "fallback": "container_banded_barrel"},
	"coffee": {"prop": "roasted_coffee_burlap_sack", "fallback": "container_corded_bale"},
	"rum": {"prop": "naval_molasses_rum_puncheon", "fallback": "container_banded_barrel"},
	"wool": {"prop": "highland_wool_fleece_bale", "fallback": "container_corded_bale"},
	"tobacco": {"prop": "cured_tobacco_leaf_hogshead", "fallback": "container_banded_barrel"},
	"scotch": {"prop": "footfall_peat_scotch_case", "fallback": "container_slatted_crate"},
	"hashish": {"prop": "dalab_pressed_hashish_box", "fallback": "container_treasury_coffer"},
	"beer": {"prop": "hopped_ale_pitched_tun", "fallback": "container_banded_barrel"},
	"tequila": {"prop": "blue_agave_tequila_garrafon", "fallback": "container_slatted_crate"},
	"fruit": {"prop": "orchard_citrus_fruit_crate", "fallback": "container_larder_chest"},
	"sake": {"prop": "abyssal_saltrice_sake_cask", "fallback": "container_banded_barrel"},
	"cigars": {"prop": "lacquered_cigar_humidor_chest", "fallback": "container_treasury_coffer"},
	"rubber": {"prop": "east_abyss_rubber_crepe_bale", "fallback": "container_corded_bale"},
	"mezcal": {"prop": "dasri_desert_mezcal_rack", "fallback": "container_slatted_crate"},
	"eggs": {"prop": "marsh_bird_egg_straw_crate", "fallback": "container_larder_chest"},
	"milk": {"prop": "sealed_dairy_milk_churns", "fallback": "container_banded_barrel"},
	"medicine": {"prop": "apothecary_antiscurvy_chest", "fallback": "container_optic_strongbox"},
	"almanacs": {"prop": "jimjam_long_count_almanac_chest", "fallback": "container_optic_strongbox"},
	"fine-ceramics": {"prop": "jimjam_painted_kilnware_crate", "fallback": "container_slatted_crate"},
	"cheese": {"prop": "waxed_highland_cheese_rack", "fallback": "container_larder_chest"},
	"wormwick": {"prop": "wormwick_fungus_lacquer_caddy", "fallback": "container_optic_strongbox"},
	"goldwork": {"prop": "xanadu_goldwork_prayer_chest", "fallback": "container_treasury_coffer"},
	"furniture": {"prop": "knockdown_lacquered_joinery_crate", "fallback": "container_slatted_crate"},
	"glass": {"prop": "crown_glass_pane_and_bottle_crate", "fallback": "container_slatted_crate"},
	"plaid": {"prop": "talovolci_checked_plaid_bale", "fallback": "container_corded_bale"},
	"weapons": {"prop": "forged_arms_rack_crate", "fallback": "container_slatted_crate"},
	"clothes": {"prop": "tailored_garment_wardrobe_trunk", "fallback": "container_larder_chest"},
	"opium": {"prop": "xanadu_skypoppy_opium_chest", "fallback": "container_treasury_coffer"},
	"armor": {"prop": "cuirass_and_helm_armory_crate", "fallback": "container_slatted_crate"},
	"cushion-wool": {"prop": "tiguantin_cushion_wool_bale", "fallback": "container_corded_bale"},
	"ivory": {"prop": "kimr_mammoth_ivory_horn_cradle", "fallback": "container_slatted_crate"},
	"abyss-lac": {"prop": "east_abyss_lac_amber_crate", "fallback": "container_optic_strongbox"},
	"ship-hulls": {"prop": "shipyard_hull_rib_keel_bundle", "fallback": "container_slatted_crate"},
	"oversea-luxuries": {"prop": "farport_pelagic_monopoly_strongbox", "fallback": "container_treasury_coffer"},
	"firearms": {"prop": "roketstad_rifled_musket_chest", "fallback": "container_slatted_crate"},
	"scrapgoods": {"prop": "arcology_recycled_hardware_bin", "fallback": "container_slatted_crate"},
	"relics": {"prop": "ancient_relic_numbered_crate", "fallback": "container_optic_strongbox"},
	"ancient-alloys": {"prop": "ancient_memory_alloy_bar_case", "fallback": "container_optic_strongbox"},
	"servomotors": {"prop": "rebuilt_high_torque_servo_crate", "fallback": "container_optic_strongbox"},
	"power-relays": {"prop": "hv_power_relay_switch_rack", "fallback": "container_optic_strongbox"},
	"circuits": {"prop": "etched_logic_circuit_board_case", "fallback": "container_optic_strongbox"},
	"ancient-biogel": {"prop": "cryo_vault_ancient_biogel_crate", "fallback": "container_optic_strongbox"},
	"photonic-opals": {"prop": "photonic_bandgap_opal_case", "fallback": "container_treasury_coffer"},
	"mech-parts": {"prop": "forgemaster_mech_joint_pallet", "fallback": "container_slatted_crate"},
	"ancient-sensors": {"prop": "ancient_lidar_sensor_head_case", "fallback": "container_optic_strongbox"},
	"microchips": {"prop": "ancient_ic_wafer_cassette_box", "fallback": "container_optic_strongbox"},
	"rockets": {"prop": "roketstad_spin_rocket_crate", "fallback": "container_slatted_crate"},
	"inferior-biogel": {"prop": "dalab_vat_biogel_carboy_crate", "fallback": "container_banded_barrel"},
	"processor-cores": {"prop": "assembled_processor_core_case", "fallback": "container_optic_strongbox"},
	"genecraft": {"prop": "dalab_genecraft_coldchain_chest", "fallback": "container_optic_strongbox"},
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
	if doc.append_from_file(ProjectSettings.globalize_path(CULTURAL_PACKAGING_GLB), st) != OK:
		return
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
	if FileAccess.file_exists(CHAR_PROPS_JSON):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(CHAR_PROPS_JSON))
		if parsed is Dictionary:
			for p in parsed.get("props", []):
				if p is Dictionary and p.has("id"):
					_char_prop_specs[String(p["id"])] = p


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


## the cargo prop a trade good is drawn as: its own when it is built, else its fallback container ("" for an id that is
## not a trade good). A good's own prop that is not on disk yet falls back, so a caller never draws the grey placeholder
static func good_prop_id(good: String) -> String:
	var e: Dictionary = CANONICAL_TRADE_GOOD_MAP.get(good, {}) as Dictionary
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
	var e: Dictionary = CANONICAL_TRADE_GOOD_MAP.get(good, {}) as Dictionary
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


func instantiate_storage_container(container_kind: String, stored_items: Dictionary, contents_visible: bool = false, bay_count: int = 1, culture: String = "") -> Node3D:
	if not _container_mesh_cache.has(container_kind):
		_ensure_container_parts(container_kind)
	var root := Node3D.new()
	root.name = ("Storage_" + container_kind).validate_node_name()
	var csz: Vector3 = (container_specs.get(container_kind, {}) as Dictionary).get("size", Vector3(0.85, 0.70, 0.70)) as Vector3
	var csockets: Dictionary = _container_socket_cache.get(container_kind, {}) as Dictionary

	var shell := Node3D.new()
	shell.name = "ContainerShell"
	root.add_child(shell)
	var vis_units: int = clampi(bay_count, 1, 3)
	if vis_units >= 2:
		var pal_bm := BoxMesh.new()
		pal_bm.size = Vector3(csz.x * float(vis_units) * 0.94 + 0.16, 0.08, csz.z + 0.16)
		var pal_mi := MeshInstance3D.new()
		pal_mi.mesh = pal_bm
		pal_mi.position = Vector3(0.0, 0.04, 0.0)
		pal_mi.material_override = _mat("timber_dark", Color(0.32, 0.22, 0.14))
		pal_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pal_mi.visibility_range_end = 68.0
		pal_mi.visibility_range_end_margin = 6.0
		shell.add_child(pal_mi)
	var lift_pal: float = 0.08 if vis_units >= 2 else 0.0
	for ui: int in range(vis_units):
		var ux: float = (float(ui) - float(vis_units - 1) * 0.5) * (csz.x * 0.96)
		var u_off := Transform3D(Basis.IDENTITY, Vector3(ux, lift_pal, 0.0))
		var unit_node := Node3D.new()
		unit_node.name = "ContainerUnit_%d" % ui
		unit_node.transform = u_off
		shell.add_child(unit_node)
		for pv: Variant in (_container_mesh_cache.get(container_kind, []) as Array):
			var pd: Dictionary = pv as Dictionary
			var mi := MeshInstance3D.new()
			mi.mesh = pd["mesh"] as Mesh
			mi.transform = pd["xform"] as Transform3D
			if pd.get("mat") != null:
				mi.material_override = pd["mat"] as Material
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 68.0
			mi.visibility_range_end_margin = 6.0
			unit_node.add_child(mi)
		for sk_name: String in csockets.keys():
			var sn := Node3D.new()
			sn.name = sk_name
			sn.transform = csockets[sk_name] as Transform3D
			unit_node.add_child(sn)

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
			prop_n = instantiate_item_prop(gid2, 0.72, cont_cult)
			prop_n.set_meta("item_id", gid2)
			contents.add_child(prop_n)
		var ring_r: float = 0.0 if n_items == 1 else 0.18
		var ang: float = TAU * float(idx) / float(maxi(1, n_items))
		var stack_sc: float = clampf(0.62 + log(qty_f + 1.0) * 0.09, 0.62, 0.96)
		prop_n.position = Vector3(cos(ang) * ring_r, 0.02 * float(idx % 2), sin(ang) * ring_r)
		prop_n.rotation.y = ang * 0.5
		prop_n.scale = Vector3.ONE * stack_sc
		prop_n.set_meta("qty", qty_f)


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
	if doc.append_from_file(ProjectSettings.globalize_path(res_path), st) == OK:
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
