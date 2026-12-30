extends RefCounted
## Plain data for Lizardman Allotment & Coil-Gift production lines, goods, densities, spoilage, governor, and inter-clan
## Coil exchange (`godot/lizardmen/lz_works.gd`, on `res://krator/sim/registry.json` via `KTownLines`).
## Strictly adheres to `POLITY := "lizardmen"` (`metal: 1` non-ferrous bronze metallurgy — zero iron/steel):
##   - Solar evaporite salt pans (`solar_salt`), soda-lake reed-skiff fishing & smokehouses (`fish`, `salted_fish`),
##   - Sabkha allotment grain beds, hand-querns, and bakehouse lakecake/bread ovens (`grain_field`, `flour`, `bread`),
##   - Non-ferrous copper-tin crucible smelting & bronze tool smithing (`copper_ore`, `copper`, `bronze`, `bronze_tools`),
##   - Reed-mat weaving, hemp cordage, clay pottery, and tar-poultice venom/pitch medicine (`pottery`, `mats`, `cordage`, `tar_poultice`),
##   - Kula-like Coil-Gift reed-barge & `rift-pack-hexapod` (`Slot_Tack_LizBronzeCradle`) exchange with Iguana, Skink, Caiman, and Draco.

const POLITY := "lizardmen"
const NAMES := {}

const GOODS := [
	"water", "grain", "flour", "bread", "fish", "salted-fish", "fruit", "salt",
	"copper-ore", "copper", "tin", "bronze", "tools",
	"clay", "pottery", "coir", "mats", "hemp", "cordage",
	"herbs", "pitch-tar", "medicine",
	"charcoal", "fuelwood",
]

const FOOD := ["bread", "fish", "salted-fish", "grain", "fruit"]
const MEAL := 0.35

## Allotment tally weights (`coil_tally` accounting units on `KMoney`, zero coined metal):
const PRICE := {
	"water": 0.0, "grain": 0.45, "flour": 0.55, "bread": 0.68,
	"fish": 0.62, "salted-fish": 1.70, "fruit": 0.58, "salt": 0.55,
	"copper-ore": 0.38, "copper": 3.40, "tin": 5.20, "bronze": 4.20, "tools": 5.40,
	"clay": 0.25, "pottery": 1.35, "coir": 0.50, "mats": 2.10,
	"hemp": 0.65, "cordage": 1.65,
	"herbs": 1.20, "pitch-tar": 1.40, "medicine": 4.80,
	"charcoal": 0.60, "fuelwood": 0.20,
}

const KG_M3 := {
	"water": 1000.0, "grain": 750.0, "flour": 620.0, "bread": 420.0,
	"fish": 650.0, "salted-fish": 700.0, "fruit": 550.0, "salt": 1200.0,
	"copper-ore": 2600.0, "copper": 4500.0, "tin": 4200.0, "bronze": 4600.0, "tools": 900.0,
	"clay": 1500.0, "pottery": 600.0, "coir": 180.0, "mats": 150.0,
	"hemp": 260.0, "cordage": 380.0,
	"herbs": 240.0, "pitch-tar": 980.0, "medicine": 650.0,
	"charcoal": 220.0, "fuelwood": 400.0,
}

const SPOIL := {
	"bread": 0.06, "fish": 0.22, "salted-fish": 0.004, "fruit": 0.05, "grain": 0.002, "flour": 0.005,
}

const GOVERN := {
	"cover": 3.0,
	"least": {
		"bread": 750.0, "flour": 520.0, "grain": 800.0, "fruit": 180.0,
		"fish": 480.0, "salted-fish": 240.0, "salt": 160.0,
		"copper-ore": 80.0, "copper": 28.0, "tin": 24.0, "bronze": 36.0, "tools": 26.0,
		"pottery": 48.0, "mats": 28.0, "cordage": 32.0, "medicine": 18.0,
	},
}

const GOVERN_POLICY := {
	"bread": {"max": 2400.0},
	"flour": {"max": 1600.0},
	"grain": {"max": 2800.0},
	"fruit": {"max": 1100.0},
	"fish": {"max": 2000.0},
	"salted-fish": {"max": 1100.0},
	"salt": {"max": 520.0},
	"copper-ore": {"max": 340.0},
	"copper": {"max": 160.0},
	"tin": {"max": 130.0},
	"bronze": {"max": 170.0},
	"tools": {"max": 140.0},
	"pottery": {"max": 220.0},
	"mats": {"max": 160.0},
	"cordage": {"max": 160.0},
	"medicine": {"max": 120.0},
}

## Lizardman Coil-Town placed works lines (`[recipe_id, posts, station_kind, power]`, strictly `metal: 1` non-ferrous)
## across Tuatara (savanna copper diggings & grain/orchard terraces), Komodo (cassiterite tin placers & Eastern Terminal
## Sea fish weirs), and Gila (West Rift evaporite salt pans & soda-lake skimmers):
const LINES := {
	"salt_pans": [["solar_salt", 3, "salt_pan", "hand"]],
	"soda_fishery": [
		["fish", 4, "fishing_stage", "hand"],
		["salted_fish", 2, "smokehouse", "hand"],
	],
	"shore_weirs": [
		["fish", 4, "fishing_stage", "hand"],
		["salted_fish", 2, "smokehouse", "hand"],
	],
	"savanna_farm": [["grain_field", 4, "field", "hand"]],
	"pod_orchard": [["orchard", 3, "field", "hand"]],
	"allotment_mill": [
		["flour", 3, "quern", "hand"],
		["bread", 5, "bread_oven", "hand"],
	],
	"allotment_bakehouse": [
		["grain_field", 3, "field", "hand"],
		["flour", 3, "quern", "hand"],
		["bread", 5, "bread_oven", "hand"],
	],
	"copper_diggings": [
		["copper_ore", 3, "mine_face", "hand"],
		["copper", 2, "crucible_furnace", "hand"],
	],
	"tin_placers": [
		["copper_ore", 3, "mine_face", "hand"],
		["copper", 2, "crucible_furnace", "hand", {"copper": "tin"}],
	],
	"bronze_foundry": [
		["copper_ore", 2, "mine_face", "hand"],
		["copper", 2, "crucible_furnace", "hand"],
		["bronze", 2, "crucible_furnace", "hand"],
		["bronze_tools", 3, "forge", "hand"],
	],
	"reed_and_clay": [
		["pottery", 2, "potters_wheel", "hand"],
		["mats", 2, "loom", "hand"],
		["cordage", 2, "ropewalk", "hand"],
	],
	"venom_apothecary": [["tar_poultice", 2, "herb_bench", "hand"]],
}
