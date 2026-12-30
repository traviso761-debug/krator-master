extends RefCounted
## Plain data for Guari's production lines, goods, prices, densities, spoilage, governor, and highland trade
## (`godot/guari/gu_works.gd`, on `res://krator/sim/registry.json` via `KTownLines`).
## Guari (`guari`, Capital of the Principality of Tiguantin on the Eastern Highlands Puna, +3,503 m, pop. 8,516,
## `POLITY := "guari"` with `masters: "crafting (silver) .15"`):
##   - Puna terrace & cancha plots harvest `snowpotato` (chuño / bitter highland potato) and `grain` (quinoa),
##     ground on stone querns into `flour` and baked into `bread`;
##   - Cancha backstrap weavers spin camelid `wool` into `yarn`, weave `cloth`, dye `dyed-cloth` with yungas
##     `dye-tropical`, and tailor warm `clothes`;
##   - Royal bench silversmiths part `silver-ore` into fine `silver` and hammer `silverwork` (`jewellery: 3`),
##     while blowpipe furnace compounds smelt `copper-ore` -> `copper` -> `bronze` and forge `tools`;
##   - Kaolin potters throw & fire `pottery` and apothecaries compound highland `medicine` (`poultice`);
##   - `llama` (`Slot_Tack_GuariPack`, `Slot_Tack_DoubleDarkOffering`) `KBeast` caravans exchange Guari
##     `silverwork`, `dyed-cloth`, `clothes`, `bronze`, `tools`, `pottery`, and `snowpotato` with Qoripata,
##     Kallpamarca, Umapampa, Chakipunku, Tiguantin Viejo (yungas fruit, tea, dye, timber), and Hill Talei / Iziz.

const POLITY := "guari"
const NAMES := {}

const GOODS := [
	"water", "snowpotato", "grain", "flour", "bread", "salted-fish", "fruit", "salt", "tea",
	"wool", "yarn", "cloth", "dye-tropical", "dyed-cloth", "clothes",
	"silver-ore", "silver", "silverwork",
	"copper-ore", "copper", "tin", "bronze", "iron", "tools",
	"timber", "charcoal", "fuelwood",
	"clay", "pottery", "herbs", "beeswax", "medicine",
]

const FOOD := ["bread", "snowpotato", "grain", "fruit", "salted-fish"]
const MEAL := 0.35

const PRICE := {
	"water": 0.0, "snowpotato": 0.42, "grain": 0.46, "flour": 0.56, "bread": 0.68,
	"salted-fish": 1.85, "fruit": 0.64, "salt": 0.55, "tea": 3.20,
	"wool": 1.40, "yarn": 2.10, "cloth": 2.50, "dye-tropical": 5.80, "dyed-cloth": 3.80, "clothes": 4.90,
	"silver-ore": 1.25, "silver": 58.0, "silverwork": 96.0,
	"copper-ore": 0.38, "copper": 3.40, "tin": 5.20, "bronze": 4.20, "iron": 2.40, "tools": 5.10,
	"timber": 0.62, "charcoal": 0.64, "fuelwood": 0.24,
	"clay": 0.25, "pottery": 1.40, "herbs": 1.20, "beeswax": 3.40, "medicine": 4.60,
}

const KG_M3 := {
	"water": 1000.0, "snowpotato": 680.0, "grain": 750.0, "flour": 620.0, "bread": 420.0,
	"salted-fish": 700.0, "fruit": 550.0, "salt": 1200.0, "tea": 350.0,
	"wool": 180.0, "yarn": 220.0, "cloth": 300.0, "dye-tropical": 500.0, "dyed-cloth": 300.0, "clothes": 260.0,
	"silver-ore": 2900.0, "silver": 10500.0, "silverwork": 3800.0,
	"copper-ore": 2600.0, "copper": 4500.0, "tin": 4200.0, "bronze": 4600.0, "iron": 3500.0, "tools": 900.0,
	"timber": 550.0, "charcoal": 220.0, "fuelwood": 400.0,
	"clay": 1500.0, "pottery": 600.0, "herbs": 240.0, "beeswax": 900.0, "medicine": 650.0,
}

const SPOIL := {
	"bread": 0.06, "snowpotato": 0.008, "fruit": 0.05, "salted-fish": 0.004, "grain": 0.002, "flour": 0.005,
}

const GOVERN := {
	"cover": 3.0,
	"buys": {
		"snowpotato": 220.0, "grain": 180.0, "flour": 170.0, "bread": 240.0,
		"yarn": 14.0, "cloth": 16.0, "dyed-cloth": 16.0, "clothes": 14.0,
		"silver": 3.5, "silverwork": 2.5,
		"copper-ore": 28.0, "copper": 12.0, "bronze": 14.0, "tools": 16.0,
		"pottery": 20.0, "medicine": 10.0,
	},
	"least": {
		"bread": 1200.0, "flour": 780.0, "snowpotato": 980.0, "grain": 1050.0,
		"yarn": 36.0, "cloth": 44.0, "dyed-cloth": 38.0, "clothes": 32.0,
		"silver": 12.0, "silverwork": 6.0,
		"copper-ore": 80.0, "copper": 32.0, "bronze": 38.0, "tools": 34.0,
		"pottery": 52.0, "medicine": 20.0,
	},
}

## Leave explicit ceilings empty so XaPlacedCitySim._warm() computes bounded auto_max = open_ts + 1.55 * open_tot above opening stock (G1)
const GOVERN_POLICY := {}

## Guari's placed works lines (`[recipe_id, posts, station_kind, power]` under `POLITY := "guari"`):
const LINES := {
	"puna_terraces": [
		["potato_field", 3, "field", "hand"],
		["grain_field", 2, "field", "hand"],
	],
	"cancha_bakehouse": [
		["flour", 3, "quern", "hand"],
		["bread", 6, "bread_oven", "hand"],
	],
	"backstrap_weavers": [
		["yarn", 2, "spindle", "hand"],
		["cloth", 2, "loom", "hand"],
		["dyed_cloth", 2, "dye_vat", "hand"],
		["clothes", 2, "tailor_bench", "hand"],
	],
	"silver_assay": [
		["silver_refine", 2, "parting_still", "hand"],
		["silverwork", 3, "goldsmith_bench", "hand"],
	],
	"blowpipe_foundry": [
		["copper_ore", 2, "mine_face", "hand"],
		["copper", 2, "crucible_furnace", "hand"],
		["bronze", 2, "crucible_furnace", "hand"],
		["tools", 3, "forge", "hand"],
	],
	"kaolin_potters": [
		["pottery", 2, "potters_wheel", "hand"],
		["poultice", 2, "herb_bench", "hand"],
	],
}
