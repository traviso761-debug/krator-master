extends RefCounted
## Plain data for Lightwall / Laitwal's production lines, goods, prices, densities, spoilage, governor, and trade
## (`godot/lightwall/lw_works.gd`, on `res://krator/sim/registry.json` via `KTownLines`).
## Lightwall (`slaitwal0001`, 4-Band Tungang Glazier Cliff-Wall & Sinter-Lake Bench Town) mines rough opal from its
## cliff adits (`opal_mine`), melts silica-sand & alkali into glass and crown panes, fires culturally exclusive
## `moonglass` (`ceramics_2` + `culture_tech: ["moonglass"]`), grinds optical `lenses` & cut `gems` on water-driven
## lapidary benches, farms bench grain, bakes bread, forges tools, and fishes Sinter Lake.

const POLITY := "laitwal"
const NAMES := {}

const GOODS := [
	"water", "grain", "flour", "bread", "fish", "salted-fish", "fruit", "salt", "tea",
	"opal", "silica-sand", "alkali", "glass", "window-glass", "moonglass",
	"rough-gems", "gems", "lenses",
	"gold", "coin", "iron", "timber", "charcoal", "fuelwood", "tools",
	"cloth", "dye-tropical", "dyed-cloth",
]

const FOOD := ["bread", "fish", "grain", "salted-fish", "fruit"]
const MEAL := 0.35

const PRICE := {
	"water": 0.0, "grain": 0.45, "flour": 0.55, "bread": 0.68, "fish": 0.65,
	"salted-fish": 1.75, "fruit": 0.58, "salt": 0.50, "tea": 3.10,
	"opal": 95.0, "silica-sand": 0.35, "alkali": 0.85, "glass": 2.80,
	"window-glass": 4.40, "moonglass": 140.0,
	"rough-gems": 48.0, "gems": 185.0, "lenses": 76.0,
	"gold": 600.0, "coin": 620.0, "iron": 1.50, "timber": 0.50,
	"charcoal": 0.60, "fuelwood": 0.20, "tools": 4.80,
	"cloth": 2.20, "dye-tropical": 6.00, "dyed-cloth": 3.40,
}

const KG_M3 := {
	"water": 1000.0, "grain": 750.0, "flour": 620.0, "bread": 420.0, "fish": 650.0,
	"salted-fish": 700.0, "fruit": 550.0, "salt": 1200.0, "tea": 350.0,
	"opal": 2100.0, "silica-sand": 1600.0, "alkali": 1250.0, "glass": 2400.0,
	"window-glass": 2450.0, "moonglass": 2200.0,
	"rough-gems": 2600.0, "gems": 2800.0, "lenses": 2500.0,
	"gold": 15000.0, "coin": 14500.0, "iron": 3500.0, "timber": 550.0,
	"charcoal": 220.0, "fuelwood": 400.0, "tools": 900.0,
	"cloth": 300.0, "dye-tropical": 500.0, "dyed-cloth": 300.0,
}

const SPOIL := {
	"bread": 0.06, "fish": 0.22, "salted-fish": 0.004, "fruit": 0.05, "grain": 0.002, "flour": 0.005,
}

const GOVERN := {
	"cover": 3.0,
	"least": {
		"bread": 900.0, "flour": 650.0, "grain": 950.0, "fish": 600.0,
		"opal": 16.0, "glass": 48.0, "window-glass": 32.0, "moonglass": 10.0,
		"lenses": 6.0, "gems": 1.5, "tools": 30.0, "dyed-cloth": 36.0,
	},
}

const GOVERN_POLICY := {
	"bread": {"max": 3200.0},
	"fish": {"max": 2600.0},
	"grain": {"max": 3800.0},
	"opal": {"max": 80.0},
	"glass": {"max": 240.0},
	"window-glass": {"max": 180.0},
	"moonglass": {"max": 60.0},
	"lenses": {"max": 40.0},
	"gems": {"max": 18.0},
	"tools": {"max": 160.0},
	"dyed-cloth": {"max": 180.0},
}

## Lightwall's placed works lines (`[recipe_id, posts, station_kind, power]`):
const LINES := {
	"opal_adit": [["opal_mine", 3, "mine_face", "hand"]],
	"glazier_moonglass": [
		["glass", 2, "glass_furnace", "hand"],
		["moonglass", 3, "moonglass_kiln", "hand"],
		["panes", 2, "window_glass", "hand"],
	],
	"vein_lapidary": [
		["lenses", 2, "lens_bench", "water"],
		["gems", 2, "lapidary_wheel", "water"],
	],
	"bench_farm": [["grain_field", 4, "field", "beast"]],
	"bench_bakery": [["flour", 3, "grain_mill", "beast"], ["bread", 6, "bread_oven", "hand"]],
	"bench_forge": [["tools", 3, "forge", "hand"], ["dyed_cloth", 2, "dye_vat", "hand"]],
	"sinter_fishery": [["fish", 5, "fishing_stage", "hand"]],
}
