extends RefCounted
## Plain data for the 10 Lower Lake (Lake Qiblai) shoreline settlements (`godot/xanadu/xa_lower_lake_works.gd`),
## strictly gated on `res://krator/sim/registry.json` (`POLITY := "xanadu"`) via `KTownLines`:
##   - **Shel-Hīru** (`shel-hirw`, `ll.shel-hirw`, pop. 700, Kimr-descended glyptodont-herding pueblo):
##     meadow `fodder_field`, `leather` tanning & `tack` glyptodont harness/saddlery, shore `grain_field`,
##     `flour` & `bread`, Lake Qiblai `fish` & `salted_fish`, `pack-glyptodont` trains & market barges;
##   - **Shāh-Isṭabal** (`shahi-istabal`, `ll.shahi-istabal`, pop. 2,000, mixed Xanadu / Bowl & Free Dasri
##     royal horse & herds town): `fodder_field`, `milk`, `cheese` & `butter` dairy, royal farrier `tools` &
##     `tack`, Bowl Dasri `bread` souq bakeries, Lake Qiblai `fish` & `salted_fish`, royal `horse` strings & barges;
##   - **Krimsan-Grōbh** (`timbar`, `ll.timbar`, pop. 2,200, Lower Lake lacquer center & Public Lacquer-Panel Park):
##     `timber` & `boards` (`ship-timber`), `lacquersap` tapping, damp-room `lacquer` refining & gilded
##     `lacquerware` (`lacquerware_vale` cultural tech), gouge `tools`, `pottery`, shore bakeries & fishery;
##   - Plus sibling Lake Qiblai villages (`sekrid`, `phishari`, `kako-bagh` cacao, `rid` reed mats,
##     `rais-teras` rice/grain terraces, `kattal` cattle dairy, `jal` shore hamlet).

const POLITY := "xanadu"
const NAMES := {}

const GOODS := [
	"water", "grain", "flour", "bread", "fish", "salted-fish", "fruit", "cheese", "butter", "cacaocake",
	"salt", "tea",
	"fodder", "milk", "cacao-pods", "cacao",
	"timber", "ship-timber", "lacquersap", "lacquer", "lacquerware",
	"hides", "tanbark", "leather", "cordage", "tack",
	"iron", "charcoal", "fuelwood", "tools",
	"clay", "pottery", "coir", "mats",
]

const FOOD := ["bread", "fish", "salted-fish", "fruit", "cheese", "grain"]
const MEAL := 0.35

const PRICE := {
	"water": 0.0, "grain": 0.44, "flour": 0.54, "bread": 0.66,
	"fish": 0.58, "salted-fish": 1.65, "fruit": 0.60, "cheese": 2.40, "butter": 3.10, "cacaocake": 4.20,
	"salt": 0.52, "tea": 3.00,
	"fodder": 0.22, "milk": 0.32, "cacao-pods": 0.48, "cacao": 3.40,
	"timber": 0.52, "ship-timber": 1.10, "lacquersap": 14.0, "lacquer": 22.0, "lacquerware": 38.0,
	"hides": 1.50, "tanbark": 0.35, "leather": 2.80, "cordage": 1.60, "tack": 6.80,
	"iron": 1.45, "charcoal": 0.60, "fuelwood": 0.22, "tools": 4.80,
	"clay": 0.25, "pottery": 1.35, "coir": 0.48, "mats": 2.10,
}

const KG_M3 := {
	"water": 1000.0, "grain": 750.0, "flour": 620.0, "bread": 420.0,
	"fish": 650.0, "salted-fish": 700.0, "fruit": 550.0, "cheese": 920.0, "butter": 910.0, "cacaocake": 680.0,
	"salt": 1200.0, "tea": 350.0,
	"fodder": 190.0, "milk": 1030.0, "cacao-pods": 520.0, "cacao": 580.0,
	"timber": 560.0, "ship-timber": 580.0, "lacquersap": 1020.0, "lacquer": 1040.0, "lacquerware": 380.0,
	"hides": 420.0, "tanbark": 320.0, "leather": 480.0, "cordage": 380.0, "tack": 360.0,
	"iron": 3500.0, "charcoal": 220.0, "fuelwood": 400.0, "tools": 900.0,
	"clay": 1500.0, "pottery": 600.0, "coir": 180.0, "mats": 150.0,
}

const SPOIL := {
	"bread": 0.06, "fish": 0.22, "salted-fish": 0.004, "fruit": 0.05,
	"cheese": 0.008, "butter": 0.015, "milk": 0.30, "grain": 0.002, "flour": 0.005,
}

const GOVERN := {
	"cover": 3.0,
	"least": {
		"bread": 540.0, "flour": 360.0, "grain": 580.0, "fish": 320.0, "salted-fish": 180.0,
		"cheese": 48.0, "butter": 24.0, "fodder": 160.0, "milk": 90.0,
		"timber": 140.0, "ship-timber": 75.0, "lacquer": 10.0, "lacquerware": 14.0,
		"leather": 24.0, "tack": 18.0, "tools": 22.0, "pottery": 36.0, "mats": 24.0,
		"cacao-pods": 45.0, "cacao": 18.0, "cacaocake": 16.0,
	},
}

const GOVERN_POLICY := {
	"bread": {"max": 1800.0},
	"flour": {"max": 1200.0},
	"grain": {"max": 2000.0},
	"fish": {"max": 1400.0},
	"salted-fish": {"max": 850.0},
	"fruit": {"max": 700.0},
	"cheese": {"max": 320.0},
	"butter": {"max": 180.0},
	"cacaocake": {"max": 180.0},
	"fodder": {"max": 780.0},
	"milk": {"max": 420.0},
	"cacao-pods": {"max": 260.0},
	"cacao": {"max": 140.0},
	"timber": {"max": 640.0},
	"ship-timber": {"max": 360.0},
	"lacquersap": {"max": 55.0},
	"lacquer": {"max": 65.0},
	"lacquerware": {"max": 95.0},
	"leather": {"max": 140.0},
	"tack": {"max": 110.0},
	"tools": {"max": 130.0},
	"pottery": {"max": 180.0},
	"mats": {"max": 140.0},
}

const LINES := {
	"lake_fishery": [
		["fish", 3, "fishing_stage", "hand"],
		["salted_fish", 2, "smokehouse", "hand"],
	],
	"shore_farm": [
		["grain_field", 3, "field", "hand"],
		["fodder_field", 2, "field", "hand"],
	],
	"shore_bakehouse": [
		["grain_field", 2, "field", "hand"],
		["flour", 2, "quern", "hand"],
		["bread", 4, "bread_oven", "hand"],
	],
	"glyptodont_stud": [
		["fodder_field", 2, "field", "hand"],
		["leather", 1, "tannery", "hand"],
		["tack", 2, "cobbler_bench", "hand"],
	],
	"royal_horse_stud": [
		["fodder_field", 2, "field", "hand"],
		["milk", 2, "byre", "hand"],
		["cheese", 1, "dairy", "hand"],
		["butter", 1, "dairy", "hand"],
	],
	"royal_farrier": [
		["tools", 2, "forge", "hand"],
		["tack", 2, "cobbler_bench", "hand"],
	],
	"lacquer_yard": [
		["lacquer", 2, "lacquer_room", "hand"],
		["lacquerware", 3, "lacquer_room", "hand"],
	],
	"saw_and_turnery": [
		["timber", 2, "field", "hand"],
		["boards", 2, "saw_pit", "hand"],
		["pottery", 2, "potters_wheel", "hand"],
	],
	"cacao_garden": [
		["cacao_field", 2, "field", "hand"],
		["cacao", 2, "cacao_press", "hand"],
		["cacaocake", 2, "cacao_press", "hand"],
	],
	"reed_mat_shed": [
		["mats", 3, "loom", "hand"],
	],
}
