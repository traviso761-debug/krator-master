extends RefCounted
## Plain data for Qiblai's production lines, goods, prices, densities, spoilage, governor, and inter-city trade
## (`godot/qiblai/qb_works.gd`, on `res://krator/sim/registry.json` via `KTownLines`).
## Qiblai (`skm4jjo2vl`, Sacred Mandala Pilgrimage Metropolis & West Oilfield Enclave) runs its Saffron Spoke printing
## houses, bakeries, chandleries, goldsmiths, looms, and potteries under `"qiblai"` polity, while the licensed Yuni
## Company West Oilfield pumpjacks & fractional refinery run under `"yuni"` polity (`deep_drilling` + `chemistry_3`).

const POLITY := "qiblai"
const POLITY_YUNI := "yuni"
const NAMES := {}

const GOODS := [
	"water", "grain", "flour", "bread", "fruit", "salted-fish", "salt", "tea",
	"hemp", "potash", "cookingoil", "paper", "ink", "books", "almanacs",
	"oil", "kerosene", "petrol", "bitumen", "lubricant",
	"beeswax", "cordage", "candles",
	"gold", "goldwork", "coin", "iron", "timber", "charcoal", "fuelwood", "tools",
	"cloth", "dye-tropical", "dyed-cloth", "clay", "pottery",
]

const FOOD := ["bread", "grain", "salted-fish", "fruit"]
const MEAL := 0.35

const PRICE := {
	"water": 0.0, "grain": 0.45, "flour": 0.55, "bread": 0.68, "fruit": 0.58,
	"salted-fish": 1.75, "salt": 0.50, "tea": 3.10,
	"hemp": 0.70, "potash": 0.90, "cookingoil": 1.50, "paper": 3.20, "ink": 4.80,
	"books": 18.0, "almanacs": 11.0,
	"oil": 0.75, "kerosene": 1.40, "petrol": 1.90, "bitumen": 0.65, "lubricant": 2.20,
	"beeswax": 3.40, "cordage": 1.60, "candles": 4.20,
	"gold": 600.0, "goldwork": 780.0, "coin": 620.0,
	"iron": 1.50, "timber": 0.50, "charcoal": 0.60, "fuelwood": 0.20, "tools": 4.80,
	"cloth": 2.20, "dye-tropical": 6.00, "dyed-cloth": 3.40, "clay": 0.25, "pottery": 1.35,
}

const KG_M3 := {
	"water": 1000.0, "grain": 750.0, "flour": 620.0, "bread": 420.0, "fruit": 550.0,
	"salted-fish": 700.0, "salt": 1200.0, "tea": 350.0,
	"hemp": 260.0, "potash": 1100.0, "cookingoil": 910.0, "paper": 700.0, "ink": 1020.0,
	"books": 550.0, "almanacs": 550.0,
	"oil": 860.0, "kerosene": 810.0, "petrol": 740.0, "bitumen": 1060.0, "lubricant": 890.0,
	"beeswax": 900.0, "cordage": 380.0, "candles": 860.0,
	"gold": 15000.0, "goldwork": 8000.0, "coin": 14500.0,
	"iron": 3500.0, "timber": 550.0, "charcoal": 220.0, "fuelwood": 400.0, "tools": 900.0,
	"cloth": 300.0, "dye-tropical": 500.0, "dyed-cloth": 300.0, "clay": 1500.0, "pottery": 600.0,
}

const SPOIL := {
	"bread": 0.06, "salted-fish": 0.004, "fruit": 0.05, "grain": 0.002, "flour": 0.005,
}

const GOVERN := {
	"cover": 3.0,
	"least": {
		"bread": 2400.0, "flour": 1400.0,
		"paper": 45.0, "ink": 8.0, "books": 28.0, "almanacs": 22.0,
		"oil": 220.0, "kerosene": 120.0, "candles": 135.0,
		"goldwork": 1.8, "tools": 45.0, "dyed-cloth": 55.0, "pottery": 65.0,
	},
}

const GOVERN_POLICY := {
	"bread": {"max": 5200.0},
	"oil": {"max": 520.0},
	"kerosene": {"max": 320.0},
	"petrol": {"max": 220.0},
	"bitumen": {"max": 200.0},
	"lubricant": {"max": 140.0},
	"candles": {"max": 360.0},
}

## Qiblai's placed works lines (`[recipe_id, posts, station_kind, power]`):
const LINES := {
	"saffron_press": [
		["paper", 3, "paper_vat", "hand"],
		["ink", 2, "scribe_desk", "hand"],
		["books_print", 3, "print_press", "hand"],
		["almanacs", 2, "print_press", "hand"],
	],
	"yuni_oil_well": [["oil_deep", 2, "deep_well", "petrol"]],
	"yuni_refinery": [["refine_oil", 2, "refinery", "petrol"]],
	"mandala_bakery": [["flour", 4, "grain_mill", "beast"], ["bread", 8, "bread_oven", "hand"]],
	"temple_chandlery": [["candles", 3, "wax_works", "hand"]],
	"gold_guild": [["goldwork", 2, "goldsmith_bench", "hand"], ["tools", 3, "forge", "hand"]],
	"spoke_weaver": [["dyed_cloth", 3, "dye_vat", "hand"]],
	"spoke_pottery": [["pottery", 3, "potters_wheel", "hand"]],
}
