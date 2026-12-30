extends RefCounted
## Plain data for Gihon's production lines, goods, prices, densities, spoilage, governor, and inter-city trade
## (`godot/gihon/gh_works.gd`, on `res://krator/sim/registry.json` via `KTownLines`).
## No recipe states its own production rate, time, input, or output: every rate comes from `registry.json`.

const POLITY := "xanadu"
const NAMES := {}

const GOODS := [
	"water", "grain", "flour", "bread", "fish", "salted-fish", "fruit", "salt", "tea",
	"gold", "coin", "goldwork", "opal", "moonglass", "books", "kerosene",
	"silk", "brocade", "cloth", "dyed-cloth", "tools",
	"iron", "timber", "charcoal", "fuelwood", "dye-tropical",
]

const FOOD := ["bread", "fish", "salted-fish", "fruit", "grain"]
const MEAL := 0.35

const PRICE := {
	"water": 0.0, "grain": 0.45, "flour": 0.55, "bread": 0.68, "fish": 0.65, "salted-fish": 1.70,
	"fruit": 0.55, "salt": 0.50, "tea": 3.20,
	"gold": 600.0, "coin": 620.0, "goldwork": 780.0, "opal": 95.0, "moonglass": 140.0,
	"books": 18.0, "kerosene": 1.40,
	"silk": 8.50, "brocade": 42.0, "cloth": 2.20, "dyed-cloth": 3.40, "tools": 4.80,
	"iron": 1.50, "timber": 0.50, "charcoal": 0.60, "fuelwood": 0.20, "dye-tropical": 6.00,
}

const KG_M3 := {
	"water": 1000.0, "grain": 750.0, "flour": 620.0, "bread": 420.0, "fish": 650.0, "salted-fish": 700.0,
	"fruit": 550.0, "salt": 1200.0, "tea": 350.0,
	"gold": 15000.0, "coin": 14500.0, "goldwork": 8000.0, "opal": 1800.0, "moonglass": 2200.0,
	"books": 550.0, "kerosene": 810.0,
	"silk": 250.0, "brocade": 300.0, "cloth": 300.0, "dyed-cloth": 300.0, "tools": 900.0,
	"iron": 3500.0, "timber": 550.0, "charcoal": 220.0, "fuelwood": 400.0, "dye-tropical": 500.0,
}

const SPOIL := {
	"bread": 0.06, "fish": 0.22, "salted-fish": 0.004, "fruit": 0.05, "grain": 0.002, "flour": 0.005,
}

const GOVERN := {
	"cover": 3.0,
	"least": {
		"bread": 90.0, "flour": 70.0, "fish": 80.0, "salted-fish": 35.0,
		"coin": 6.0, "goldwork": 0.8, "tools": 18.0, "dyed-cloth": 28.0, "brocade": 2.5,
	},
}
const GOVERN_POLICY := {
	"fish": {"max": 480.0}, "bread": {"max": 420.0}, "coin": {"max": 120.0},
	"tools": {"max": 160.0}, "dyed-cloth": {"max": 220.0}, "brocade": {"max": 90.0}, "goldwork": {"max": 60.0},
}

## Gihon's placed works lines (`[recipe_id, posts, station_kind, power]`):
const LINES := {
	"sultans_mint": [["coin", 3, "mint", "water"], ["goldwork", 2, "goldsmith_bench", "hand"]],
	"lake_fishery": [["fish", 8, "fishing_stage", "hand"]],
	"harbour_curing": [["salted_fish", 4, "smokehouse", "hand"]],
	"bazaar_bakery": [["flour", 4, "grain_mill", "beast"], ["bread", 8, "bread_oven", "hand"]],
	"armory_forge": [["tools", 4, "forge", "hand"], ["goldwork", 1, "goldsmith_bench", "hand"]],
	"golden_tears_loom": [["dyed_cloth", 3, "dye_vat", "hand"], ["brocade", 2, "drawloom", "hand"]],
}

## Lively comparative-advantage trade linking Gihon with Lower Lake hamlets, Erehwon, Lightwall, Qiblai, and Theodiga:
## Rural lake hamlets supply food and fuelwood/charcoal and buy Gihon's tools, cloth, bread, salted fish, and struck coin;
## Lightwall sends Fifth tribute gold, rough opals, and moonglass; Qiblai & Theodiga send books, kerosene, iron, and timber.
const PARTNERS := [
	{
		"id": "lake_hamlets_barge",
		"name": "Lower Lake Hamlets Provision Barge",
		"kind": "barge",
		"beasts": 0,
		"cap_kg": 1600.0,
		"purse": 750.0,
		"hour": 6.5,
		"stay_h": 4.5,
		"cargo": {
			"grain": 540.0, "fruit": 160.0, "fuelwood": 260.0, "charcoal": 110.0, "salt": 60.0,
		},
		"buys": ["tools", "dyed-cloth", "bread", "salted-fish", "coin"],
	},
	{
		"id": "erehwon_royal_barge",
		"name": "Erehwon Citadel & Heir's Appanage Barge",
		"kind": "barge",
		"beasts": 0,
		"cap_kg": 1800.0,
		"purse": 1400.0,
		"hour": 9.5,
		"stay_h": 5.0,
		"cargo": {
			"grain": 420.0, "fruit": 120.0, "tea": 55.0, "cloth": 70.0,
			"dye-tropical": 8.0, "silk": 16.0, "gold": 1.8,
		},
		"buys": ["coin", "goldwork", "salted-fish", "tools", "dyed-cloth"],
	},
	{
		"id": "lightwall_fifth",
		"name": "Laitwal Opal & Fifth Tribute Glyptodont Train",
		"kind": "caravan",
		"beasts": 5,
		"cap_kg": 2250.0,
		"purse": 1600.0,
		"hour": 12.0,
		"stay_h": 5.5,
		"cargo": {
			"grain": 320.0, "gold": 3.5, "opal": 14.0, "moonglass": 10.0,
			"salt": 85.0, "charcoal": 105.0, "fuelwood": 150.0,
		},
		"buys": ["coin", "tools", "bread", "salted-fish", "dyed-cloth"],
	},
	{
		"id": "qiblai_theodiga",
		"name": "Qiblai & Theodiga Pilgrim & Decree Caravan",
		"kind": "caravan",
		"beasts": 5,
		"cap_kg": 2250.0,
		"purse": 1650.0,
		"hour": 15.0,
		"stay_h": 5.5,
		"cargo": {
			"grain": 360.0, "iron": 48.0, "timber": 36.0, "charcoal": 95.0,
			"books": 16.0, "kerosene": 55.0, "gold": 2.2,
		},
		"buys": ["coin", "goldwork", "brocade", "dyed-cloth", "salted-fish", "tools"],
	},
]
