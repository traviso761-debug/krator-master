extends RefCounted
## Plain data for Thalaba & the Dalab Trade Mission Bio-Hub (`godot/thalaba_dalab/td_works.gd`),
## strictly gated on `res://krator/sim/registry.json` via `KTownLines` under dual polities:
##   - `POLITY := "xanadu"` (Thalaba spring-line market town, Salphar *calcaroni* sulfur kilns,
##     Circular Stone Threshing Floors, spring orchards, bakeries, smithies, and the Rare Devisers'
##     Expedition Head `tb_devisers` crafting `instruments` & `candles`);
##   - `POLITY_DALAB := "dalab"` (East Bench Dalab Trade Mission & Bio-Hub `thalaba_dalab`:
##     Sulfur-Fed Biogel Vat Hall running `biogel` -> `inferior-biogel` from Thalaba `grain` + `salt` +
##     Salphar `sulfur` and `genecraft`, Healers' Hall running `poultice` -> `medicine`, Heated Gene-Garden
##     running `herbs` & `hashish`, plus `hearthseed` & `hearth-wax` from `Grōv-Kāmp` and `KMods` bio-grafts).

const POLITY := "xanadu"
const POLITY_DALAB := "dalab"
const NAMES := {}

const GOODS := [
	"water", "grain", "flour", "bread", "fruit", "salted-fish", "salt", "tea",
	"sulfur", "herbs", "beeswax", "tallow", "medicine",
	"inferior-biogel", "ancient-biogel", "reagent", "genecraft",
	"hearthseed", "hearth-wax", "hemp-flower", "hashish",
	"brass", "lenses", "steel", "instruments",
	"cordage", "candles", "iron", "timber", "charcoal", "fuelwood", "tools",
	"clay", "pottery",
]

const FOOD := ["bread", "fruit", "salted-fish", "grain"]
const MEAL := 0.35

const PRICE := {
	"water": 0.0, "grain": 0.45, "flour": 0.55, "bread": 0.68, "fruit": 0.56,
	"salted-fish": 1.75, "salt": 0.52, "tea": 3.10,
	"sulfur": 0.95, "herbs": 1.25, "beeswax": 3.40, "tallow": 1.20, "medicine": 4.80,
	"inferior-biogel": 28.0, "ancient-biogel": 240.0, "reagent": 18.0, "genecraft": 96.0,
	"hearthseed": 190.0, "hearth-wax": 26.0, "hemp-flower": 2.10, "hashish": 32.0,
	"brass": 4.20, "lenses": 28.0, "steel": 3.80, "instruments": 46.0,
	"cordage": 1.60, "candles": 4.20, "iron": 1.50, "timber": 0.52,
	"charcoal": 0.60, "fuelwood": 0.22, "tools": 4.80,
	"clay": 0.25, "pottery": 1.35,
}

const KG_M3 := {
	"water": 1000.0, "grain": 750.0, "flour": 620.0, "bread": 420.0, "fruit": 550.0,
	"salted-fish": 700.0, "salt": 1200.0, "tea": 350.0,
	"sulfur": 1950.0, "herbs": 240.0, "beeswax": 900.0, "tallow": 910.0, "medicine": 650.0,
	"inferior-biogel": 1040.0, "ancient-biogel": 1080.0, "reagent": 980.0, "genecraft": 820.0,
	"hearthseed": 480.0, "hearth-wax": 920.0, "hemp-flower": 190.0, "hashish": 640.0,
	"brass": 8400.0, "lenses": 2500.0, "steel": 7800.0, "instruments": 1200.0,
	"cordage": 380.0, "candles": 860.0, "iron": 3500.0, "timber": 550.0,
	"charcoal": 220.0, "fuelwood": 400.0, "tools": 900.0,
	"clay": 1500.0, "pottery": 600.0,
}

const SPOIL := {
	"bread": 0.06, "fruit": 0.05, "salted-fish": 0.004, "grain": 0.002, "flour": 0.005,
	"inferior-biogel": 0.008, "herbs": 0.012,
}

const GOVERN := {
	"cover": 3.0,
	"least": {
		"bread": 780.0, "flour": 520.0, "grain": 880.0, "fruit": 260.0,
		"sulfur": 160.0, "herbs": 48.0, "medicine": 32.0,
		"inferior-biogel": 64.0, "genecraft": 14.0,
		"instruments": 18.0, "candles": 36.0, "tools": 38.0, "pottery": 44.0,
	},
}

const GOVERN_POLICY := {
	"bread": {"max": 2600.0},
	"flour": {"max": 1700.0},
	"grain": {"max": 2900.0},
	"fruit": {"max": 1100.0},
	"sulfur": {"max": 640.0},
	"herbs": {"max": 220.0},
	"medicine": {"max": 160.0},
	"inferior-biogel": {"max": 260.0},
	"genecraft": {"max": 85.0},
	"hashish": {"max": 90.0},
	"instruments": {"max": 110.0},
	"candles": {"max": 190.0},
	"tools": {"max": 180.0},
	"pottery": {"max": 220.0},
}

const LINES := {
	# Dalab Trade Mission & Bio-Hub lines (`POLITY_DALAB := "dalab"`):
	"dalab_biogel_vat": [
		["biogel", 4, "biomod_vat", "hand"],
		["genecraft", 1, "biomod_vat", "hand"],
	],
	"dalab_healers": [
		["poultice", 3, "herb_bench", "hand"],
	],
	"dalab_gene_garden": [
		["herbs", 4, "field", "hand"],
	],
	# Thalaba town, Salphar kilns & Rare Devisers' Expedition Head lines (`POLITY := "xanadu"`):
	"salphar_kilns": [
		["sulfur", 3, "quarry", "hand"],
	],
	"threshing_farm": [
		["grain_field", 4, "field", "hand"],
	],
	"spring_orchard": [
		["orchard", 3, "field", "hand"],
	],
	"town_bakehouse": [
		["flour", 3, "quern", "hand"],
		["bread", 6, "bread_oven", "hand"],
	],
	"rare_devisers_hall": [
		["instruments", 3, "clock_bench", "hand"],
		["candles", 2, "wax_works", "hand"],
	],
	"town_smithy": [
		["tools", 3, "forge", "hand"],
	],
	"town_workshop": [
		["pottery", 2, "potters_wheel", "hand"],
		["candles", 2, "wax_works", "hand"],
	],
}
