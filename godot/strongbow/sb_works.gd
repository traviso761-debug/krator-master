extends RefCounted
## Plain data for Strongbow's production lines, goods, prices, densities, spoilage, governor, and inter-city trade
## (`godot/strongbow/sb_works.gd`, on `res://krator/sim/registry.json` via `KTownLines`).
## Strongbow (`sfgtxw10kr`, Arcology Foot Ring-Town & Oidong Scarp Salvage Hub) strips Ancient arcology hull plate in
## its breaker hulls & salvage guild (`salvage` -> `scrap`, `iron_scrap` -> `iron`), forges iron `tools`, coopers `casks`
## and joins `furniture` in its guild halls, farms ring-apron `grain_field` plots, mills `flour`, bakes `bread`, dyes
## `dyed-cloth`, and trades by `strongbow_basalt_mule` `KBeast` pack-trains with Strongbow's valley farm hamlets,
## Gihon (the Sultan's Heir's Mint & Bullion Seat), Kirstabal, Longsong Monastery, and Qiblai.

const POLITY := "xanadu"
const NAMES := {}

const GOODS := [
	"water", "grain", "flour", "bread", "salted-fish", "fruit", "salt", "tea",
	"scrap", "iron", "timber", "ship-timber", "charcoal", "fuelwood",
	"tools", "casks", "furniture",
	"cloth", "dye-tropical", "dyed-cloth",
	"gold", "coin",
]

const FOOD := ["bread", "grain", "salted-fish", "fruit"]
const MEAL := 0.35

const PRICE := {
	"water": 0.0, "grain": 0.45, "flour": 0.55, "bread": 0.68,
	"salted-fish": 1.75, "fruit": 0.58, "salt": 0.50, "tea": 3.10,
	"scrap": 0.85, "iron": 1.45, "timber": 0.50, "ship-timber": 0.95,
	"charcoal": 0.60, "fuelwood": 0.20,
	"tools": 4.60, "casks": 3.20, "furniture": 4.40,
	"cloth": 2.20, "dye-tropical": 6.00, "dyed-cloth": 3.40,
	"gold": 600.0, "coin": 620.0,
}

const KG_M3 := {
	"water": 1000.0, "grain": 750.0, "flour": 620.0, "bread": 420.0,
	"salted-fish": 700.0, "fruit": 550.0, "salt": 1200.0, "tea": 350.0,
	"scrap": 2400.0, "iron": 3500.0, "timber": 550.0, "ship-timber": 620.0,
	"charcoal": 220.0, "fuelwood": 400.0,
	"tools": 900.0, "casks": 340.0, "furniture": 280.0,
	"cloth": 300.0, "dye-tropical": 500.0, "dyed-cloth": 300.0,
	"gold": 15000.0, "coin": 14500.0,
}

const SPOIL := {
	"bread": 0.06, "salted-fish": 0.004, "fruit": 0.05, "grain": 0.002, "flour": 0.005,
}

const GOVERN := {
	"cover": 3.0,
	"least": {
		"bread": 1100.0, "flour": 750.0, "grain": 1050.0,
		"scrap": 90.0, "iron": 75.0,
		"tools": 42.0, "casks": 36.0, "furniture": 32.0, "dyed-cloth": 36.0,
	},
}

const GOVERN_POLICY := {
	"bread": {"max": 3400.0},
	"flour": {"max": 2200.0},
	"grain": {"max": 3800.0},
	"scrap": {"max": 280.0},
	"iron": {"max": 240.0},
	"tools": {"max": 190.0},
	"casks": {"max": 170.0},
	"furniture": {"max": 160.0},
	"dyed-cloth": {"max": 170.0},
}

## Strongbow's placed works lines (`[recipe_id, posts, station_kind, power]`):
const LINES := {
	"salvage_breakers": [
		["salvage", 3, "mine_face", "hand"],
		["iron_scrap", 3, "bloomery", "hand"],
	],
	"guild_foundry": [
		["tools", 3, "forge", "hand"],
		["casks", 2, "cooperage", "hand"],
		["furniture", 2, "joiner_bench", "hand"],
	],
	"ring_farm": [["grain_field", 3, "field", "beast"]],
	"ring_bakery": [["flour", 3, "grain_mill", "beast"], ["bread", 6, "bread_oven", "hand"]],
	"ring_weaver": [["dyed_cloth", 2, "dye_vat", "hand"]],
}
