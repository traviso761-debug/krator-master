extends RefCounted
## Plain data for Darling's production lines, goods, prices, densities, spoilage, governor, and basin trade
## (`godot/kyrene_fall/kf_darling_works.gd`, on `res://krator/sim/registry.json` via `KTownLines`).
## Darling (`kf-darling`, Kyrene's Fall Sun-Tube & End-Cap Hulk Scrap Town, pop. 2,000, `POLITY := "yuni"`):
##   - Ancient semi-functional atmospheric/rainwater condenser headers & gravity irrigation flumes water the
##     End-Cap Hulk's crop terraces (`steps 4..11`), growing **~60-67% (up to 2/3) of Darling's food** in real
##     `grain_field` and `sweet_potato_field` beds (`grain`, `sweet-potato`, milled & baked into `bread`);
##   - Breakers' Yard (`ysc_breakers_shed`, `ysc_sorting_yard`) strips Kyrene's hull plates (`salvage` -> `scrap`,
##     `iron_scrap` -> `iron`), Main Street & Ranger Post smithies/workshops forge `tools`, throw `pottery`,
##     and dip `candles`;
##   - `bactrian-camel` (`Slot_Tack_YuniGuild`) `KBeast` caravans from Ostrukh-on-Water, Siphon-Breach, and
##     Loom-Chasms Cradle supply the remaining ~1/3 of food (`salted-fish`, `fruit`, `tea`, `salt`, supplemental
##     `grain`) and export Darling's salvaged `scrap`, `iron`, `tools`, `pottery`, and `candles`.

const POLITY := "yuni"
const NAMES := {}

const GOODS := [
	"water", "grain", "flour", "bread", "sweet-potato", "salted-fish", "fruit", "salt", "tea",
	"scrap", "iron", "timber", "charcoal", "fuelwood",
	"tools", "clay", "pottery",
	"beeswax", "cordage", "candles",
]

const FOOD := ["bread", "sweet-potato", "grain", "salted-fish", "fruit"]
const MEAL := 0.35

const PRICE := {
	"water": 0.0, "grain": 0.48, "flour": 0.58, "bread": 0.72, "sweet-potato": 0.44,
	"salted-fish": 1.85, "fruit": 0.65, "salt": 0.52, "tea": 3.20,
	"scrap": 0.78, "iron": 1.38, "timber": 0.62, "charcoal": 0.65, "fuelwood": 0.24,
	"tools": 4.50, "clay": 0.25, "pottery": 1.35,
	"beeswax": 3.40, "cordage": 1.60, "candles": 4.20,
}

const KG_M3 := {
	"water": 1000.0, "grain": 750.0, "flour": 620.0, "bread": 420.0, "sweet-potato": 680.0,
	"salted-fish": 700.0, "fruit": 550.0, "salt": 1200.0, "tea": 350.0,
	"scrap": 2400.0, "iron": 3500.0, "timber": 550.0, "charcoal": 220.0, "fuelwood": 400.0,
	"tools": 900.0, "clay": 1500.0, "pottery": 600.0,
	"beeswax": 900.0, "cordage": 380.0, "candles": 860.0,
}

const SPOIL := {
	"bread": 0.06, "sweet-potato": 0.015, "salted-fish": 0.004, "fruit": 0.05, "grain": 0.002, "flour": 0.005,
}

## Governor keeps irrigated hulk fields & bakeries actively growing ~60-67% (up to 2/3) of Darling's daily food:
const GOVERN := {
	"cover": 3.0,
	"buys": {
		"grain": 240.0, "sweet-potato": 210.0, "flour": 160.0, "bread": 220.0,
		"scrap": 45.0, "iron": 35.0, "tools": 18.0, "pottery": 16.0, "candles": 12.0,
	},
	"least": {
		"bread": 680.0, "flour": 440.0, "grain": 520.0, "sweet-potato": 460.0,
		"scrap": 95.0, "iron": 80.0, "tools": 38.0, "pottery": 42.0, "candles": 28.0,
	},
}

## Leave explicit ceilings empty so XaPlacedCitySim._warm() computes bounded auto_max = open_ts + 1.55 * open_tot above opening stock (G1)
const GOVERN_POLICY := {}

## Darling's placed works lines (`[recipe_id, posts, station_kind, power]` under `"yuni"` polity):
const LINES := {
	"hulk_irrigated_terrace": [
		["grain_field", 3, "field", "hand"],
		["sweet_potato_field", 2, "field", "hand"],
	],
	"hulk_bakehouse": [
		["flour", 2, "quern", "hand"],
		["bread", 5, "bread_oven", "hand"],
	],
	"breakers_salvage": [
		["salvage", 3, "mine_face", "hand"],
		["iron_scrap", 3, "bloomery", "hand"],
	],
	"scrap_smithy": [
		["tools", 3, "forge", "hand"],
	],
	"town_craft": [
		["pottery", 2, "potters_wheel", "hand"],
		["candles", 2, "wax_works", "hand"],
	],
}
