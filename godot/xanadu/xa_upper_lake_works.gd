extends RefCounted
## Plain data for all Upper Lake (Lake Erehwon) towns, islands, and ring settlements (`godot/xanadu/xa_upper_lake_works.gd`),
## strictly gated on `res://krator/sim/registry.json` (`POLITY := "xanadu"`) via `KTownLines`:
##   - **Phēr** (`spher0north1`, pop. 6,000, Province P7 North-Shore seat): North-Shore Bonded Customs Harbour,
##     Fair Ground, Lake-Smuggler Boathouse (`sake` & `arrack`), bakeries, fisheries, looms, smithies, barges & caravans;
##   - **All 20 Upper Lake Shore Towns** (`godot/data/xanadu-lake/towns.json`, `xs_lake_towns_mount.gd`):
##     `alph-head` (`Sēkrid-Rībhar`), `hot-bath` (`Māiti-Phāuntan`), `tea-terraces` (`Sani-Grīnari`),
##     `pottery` (`Plēzhar-Dōm`), `saffron` (`Insens-Bēring`), `weaver` (`Thrāis-Wībh`), `boatyard` (`Sanles-Sī`),
##     `garden` (`Gārdans-Brāit`), `quarry` (`Dānsing-Rāk`), `orchard` (`Sīdarn-Kabhar`), `lotus` (`Sinyuas-Rilz`),
##     `fish-market` (`Mingal-Mējar`), `stack` (`Chāph-Phlēl`), `hive` (`Hani-Dyū`), `mulberry` (`Phlōting-Hēr`),
##     `net` (`Wēning-Mūn`), `cocoa` (`Milk-Pāradāis`), `mouth` (`Romāntik-Kāzam`), `old-thalaba` (`Ansestral-Bhōis`),
##     `dyer` (`Dalsimar`);
##   - **All 7 Lake Erehwon Island Settlements**: `Grēt-Āil` (`sgretail0001`, Order of the Azure Dream Head Monastery),
##     `West-Ēn`, `Nōr-Shōr`, `Īst-Ēn`, `Bē-Āil` (`xl.bay-isle`), `Wesṭ-Āil` (`xl.west-isle`), `Lāiṭ-Hāus` (`xl.east-isle`),
##     plus `Caves of Ice` Sanctuary (`er.caves`) and Phēr's 6 farming ring hamlets (`pher_farm_1..6`).

const POLITY := "xanadu"
const NAMES := {}

const GOODS := [
	"water", "grain", "rice", "flour", "bread", "fish", "salted-fish",
	"fruit", "dried-fruit", "honey", "cacaocake", "cheese", "butter",
	"tea", "sake", "arrack", "salt",
	"fodder", "milk", "tea-leaf", "cacao-pods", "cacao", "saffron", "incense",
	"herbs", "beeswax", "mulberry-leaf", "cocoons", "hemp", "coir", "dye-tropical",
	"hides", "tanbark",
	"silk", "silk-cloth", "brocade", "cloth", "dyed-cloth", "cordage", "mats",
	"leather", "tack", "candles", "medicine",
	"timber", "ship-timber", "clay", "pottery", "marble",
	"iron", "charcoal", "fuelwood", "tools", "gold", "goldwork",
]

const FOOD := ["bread", "fish", "salted-fish", "fruit", "dried-fruit", "honey", "grain"]
const MEAL := 0.35

const PRICE := {
	"water": 0.0, "grain": 0.44, "rice": 0.48, "flour": 0.54, "bread": 0.66,
	"fish": 0.56, "salted-fish": 1.65, "fruit": 0.58, "dried-fruit": 1.85,
	"honey": 2.60, "cacaocake": 4.20, "cheese": 2.40, "butter": 3.10,
	"tea": 3.00, "sake": 2.40, "arrack": 3.20, "salt": 0.52,
	"fodder": 0.22, "milk": 0.32, "tea-leaf": 0.62, "cacao-pods": 0.48, "cacao": 3.40,
	"saffron": 42.0, "incense": 9.50, "herbs": 1.40, "beeswax": 3.40,
	"mulberry-leaf": 0.24, "cocoons": 2.10, "hemp": 0.68, "coir": 0.48, "dye-tropical": 6.00,
	"hides": 1.50, "tanbark": 0.35,
	"silk": 18.0, "silk-cloth": 24.0, "brocade": 36.0, "cloth": 2.20, "dyed-cloth": 3.40,
	"cordage": 1.60, "mats": 2.10, "leather": 2.80, "tack": 6.80,
	"candles": 4.20, "medicine": 6.50,
	"timber": 0.52, "ship-timber": 1.10, "clay": 0.25, "pottery": 1.35, "marble": 1.25,
	"iron": 1.45, "charcoal": 0.60, "fuelwood": 0.22, "tools": 4.80,
	"gold": 600.0, "goldwork": 780.0,
}

const KG_M3 := {
	"water": 1000.0, "grain": 750.0, "rice": 770.0, "flour": 620.0, "bread": 420.0,
	"fish": 650.0, "salted-fish": 700.0, "fruit": 550.0, "dried-fruit": 580.0,
	"honey": 1400.0, "cacaocake": 680.0, "cheese": 920.0, "butter": 910.0,
	"tea": 350.0, "sake": 1010.0, "arrack": 950.0, "salt": 1200.0,
	"fodder": 190.0, "milk": 1030.0, "tea-leaf": 240.0, "cacao-pods": 520.0, "cacao": 580.0,
	"saffron": 280.0, "incense": 720.0, "herbs": 260.0, "beeswax": 900.0,
	"mulberry-leaf": 210.0, "cocoons": 180.0, "hemp": 260.0, "coir": 180.0, "dye-tropical": 500.0,
	"hides": 420.0, "tanbark": 320.0,
	"silk": 280.0, "silk-cloth": 290.0, "brocade": 340.0, "cloth": 300.0, "dyed-cloth": 300.0,
	"cordage": 380.0, "mats": 150.0, "leather": 480.0, "tack": 360.0,
	"candles": 860.0, "medicine": 820.0,
	"timber": 560.0, "ship-timber": 580.0, "clay": 1500.0, "pottery": 600.0, "marble": 2600.0,
	"iron": 3500.0, "charcoal": 220.0, "fuelwood": 400.0, "tools": 900.0,
	"gold": 15000.0, "goldwork": 8000.0,
}

const SPOIL := {
	"bread": 0.06, "fish": 0.22, "salted-fish": 0.004, "fruit": 0.05,
	"dried-fruit": 0.004, "cheese": 0.008, "butter": 0.015, "milk": 0.30,
	"grain": 0.002, "rice": 0.002, "flour": 0.005,
}

const GOVERN := {
	"cover": 3.0,
	"least": {
		"bread": 420.0, "flour": 260.0, "grain": 420.0, "fish": 280.0, "salted-fish": 160.0,
		"fruit": 140.0, "dried-fruit": 36.0, "honey": 28.0, "cacaocake": 18.0,
		"tea": 24.0, "sake": 24.0, "arrack": 16.0, "fodder": 120.0,
		"saffron": 1.5, "incense": 8.0, "herbs": 16.0, "medicine": 12.0,
		"cocoons": 16.0, "silk": 10.0, "silk-cloth": 8.0, "brocade": 4.0, "dyed-cloth": 24.0,
		"cordage": 24.0, "mats": 22.0, "candles": 24.0,
		"timber": 120.0, "ship-timber": 65.0, "pottery": 36.0, "marble": 80.0,
		"tools": 20.0, "tack": 14.0,
	},
}

const GOVERN_POLICY := {}

const LINES := {
	"lake_fishery": [
		["fish", 3, "fishing_stage", "hand"],
		["salted_fish", 2, "smokehouse", "hand"],
	],
	"shore_bakehouse": [
		["grain_field", 2, "field", "hand"],
		["flour", 2, "quern", "hand"],
		["bread", 4, "bread_oven", "hand"],
	],
	"pher_ring_farm": [
		["grain_field", 3, "field", "hand"],
		["fodder_field", 2, "field", "hand"],
		["orchard", 2, "field", "hand"],
	],
	"smuggler_fermentary": [
		["sake", 2, "ferment_vat", "hand"],
		["arrack", 2, "pot_still", "hand"],
	],
	"tea_estate": [
		["tea_field", 3, "field", "hand"],
		["tea", 3, "tea_works", "hand"],
	],
	"cacao_house": [
		["cacao_field", 3, "field", "hand"],
		["cacao", 2, "cacao_press", "hand"],
		["cacaocake", 2, "cacao_press", "hand"],
	],
	"saffron_incense": [
		["saffron_field", 2, "field", "hand"],
		["incense_tap", 2, "field", "hand"],
	],
	"kiln_pottery": [
		["clay", 2, "quarry", "hand"],
		["pottery", 3, "potters_wheel", "hand"],
	],
	"silk_reeling": [
		["cocoons", 2, "silk_trays", "hand"],
		["silk", 3, "reel", "hand"],
	],
	"brocade_weaver": [
		["silk_cloth", 2, "loom", "hand"],
		["brocade", 2, "drawloom", "hand"],
	],
	"dye_house": [
		["dye_field", 2, "field", "hand"],
		["dyed_cloth", 3, "dye_vat", "hand"],
	],
	"boatyard_sawpit": [
		["timber", 2, "field", "hand"],
		["boards", 3, "saw_pit", "hand"],
	],
	"stone_quarry": [
		["marble", 3, "quarry", "hand"],
		["tools", 2, "forge", "hand"],
	],
	"orchard_garden": [
		["orchard", 3, "field", "hand"],
		["dried_fruit", 2, "drying_rack", "hand"],
	],
	"lotus_reed_mats": [
		["coir", 2, "field", "hand"],
		["mats", 3, "loom", "hand"],
	],
	"apiary_chandlery": [
		["hives", 3, "apiary", "hand"],
		["candles", 2, "wax_works", "hand"],
	],
	"net_ropewalk": [
		["hemp_field", 2, "field", "hand"],
		["cordage", 3, "ropewalk", "hand"],
	],
	"bath_apothecary": [
		["herbs", 2, "field", "hand"],
		["poultice", 2, "herb_bench", "hand"],
	],
	"harbour_smithy": [
		["tools", 2, "forge", "hand"],
		["tack", 2, "cobbler_bench", "hand"],
	],
}
