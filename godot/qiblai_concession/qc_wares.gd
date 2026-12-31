extends RefCounted
## QIBLAI CONCESSION WARES & TWO INDEPENDENT ORGANIZATIONAL SHOPS (2026-12-30).
##   1. Geomancer Boundary Fuel Kiosk -> credits `yuni_geomancers` (`geomancer_concession_treasury`, 20% charter discount!)
##   2. Yuni A'yan Syndic Bourse -> credits `yuni_merchants_guild` (`yuni_mission_treasury`)

const ITEMS := {
	"qc_dip_rod": {
		"n": "Saffron Dip-Gauge Rod (HM-03)", "kg": 0.35, "val": 0, "tag": "quest",
		"note": "Brass-tipped cedar oil-sounding rod calibrated in 1/8th Prismarchy shares for the Saffron Monastery of History Monks.",
	},
	"qc_prism_seal": {
		"n": "Eightfold-Prismarchy Wax Seal", "kg": 0.12, "val": 0, "tag": "quest",
		"note": "Eight-faceted rock-crystal signet stamping the LC-06 10% municipal tithe and 20% Sultanate oil licence.",
	},
	"qc_bore47_query": {
		"n": "Longsong's Sealed Query on Borehole #47", "kg": 0.06, "val": 0, "tag": "clue",
		"note": "A dry cipher-note from Abbot Bede asking why an egg-sized core from 150 metres down gained four grams in three nights.",
	},
	"qc_kerosene_flask": {
		"n": "LC-06 Lamp-Kerosene Tin (Charter 20% Off)", "kg": 2.40, "val": 8, "tag": "fuel",
		"note": "First-cut Qiblai lamp oil refined in the Fireclay Still-House and discounted 20% under the LC-06 municipal charter.",
	},
	"qc_naphtha_drum": {
		"n": "Locus Naphtha Caravan Drumlet", "kg": 5.00, "val": 16, "tag": "fuel",
		"note": "Volatile second-cut petroleum fraction prized for desert buggies and Catch motor convoys.",
	},
	"qc_machine_wax": {
		"n": "Geomancer Heavy Machine-Wax Cake", "kg": 1.20, "val": 11, "tag": "reagent",
		"note": "High-pressure paraffin and bitumen compound that keeps rotary kelly bearings from seizing in 2.02 atm lowland heat.",
	},
	"qc_yuni_dynamo_coil": {
		"n": "Yuni Oil-Free Copper Dynamo Winding", "kg": 1.80, "val": 26, "tag": "device",
		"note": "Spool of shellac-insulated Yuni copper wire wound by the Convocation School — electricity without a single drop of Geomancer crude.",
	},
	"qc_arc_bulb": {
		"n": "Convocation Clear Arc-Filament Bulb", "kg": 0.30, "val": 18, "tag": "device",
		"note": "Evacuated glass globe stamped in UNIV. Gate-Capitals: clean blue-white street light with zero soot.",
	},
	"qc_yuni_salt_brick": {
		"n": "Catch Caravan White Salt Brick", "kg": 2.00, "val": 9, "tag": "trade",
		"note": "Dense crystalline salt hauled east by the A'yan convoy under Two Horns split-tally escort.",
	},
	"qc_core47_shell": {
		"n": "Split Brass Specimen Shell (315 g Stamp)", "kg": 0.15, "val": 0, "tag": "clue",
		"note": "Bent outward from within along its soldered seam. Whatever gained four grams in the Blowout Cellar is no longer inside.",
	},
}

const BROUGHT: Array[String] = ["qc_dip_rod", "qc_prism_seal", "qc_bore47_query"]
const PRE := ""
const STORES := {}

const GEOMANCER_FUEL_SHOP: Array[Dictionary] = [
	{"id": "qc_kerosene_flask", "good": "kerosene",  "kg": 2.4, "name": "LC-06 Lamp-Kerosene Tin (20% Charter Discount)", "price": 8},
	{"id": "qc_naphtha_drum",   "good": "petrol",    "kg": 5.0, "name": "Locus Naphtha Caravan Drumlet",                  "price": 16},
	{"id": "qc_machine_wax",    "good": "lubricant", "kg": 1.2, "name": "Geomancer Heavy Machine-Wax Cake",               "price": 11},
]

const YUNI_BOURSE_SHOP: Array[Dictionary] = [
	{"id": "qc_yuni_dynamo_coil", "good": "iron",  "kg": 1.8, "name": "Yuni Oil-Free Copper Dynamo Winding", "price": 26},
	{"id": "qc_arc_bulb",         "good": "tools", "kg": 0.3, "name": "Convocation Clear Arc-Filament Bulb", "price": 18},
	{"id": "qc_yuni_salt_brick",  "good": "salt",  "kg": 2.0, "name": "Catch Caravan White Salt Brick",      "price": 9},
]

const CHESTS := {
	"tithe_chest": {
		"title": "Prismarchy Tithe Voucher Box",
		"items": [{"id": "qc_kerosene_flask", "n": 2}],
	},
	"yuni_treaty_box": {
		"title": "A'yan Syndic Strongbox",
		"items": [{"id": "qc_arc_bulb", "n": 2}, {"id": "qc_yuni_salt_brick", "n": 1}],
	},
}


static func register(_mats: RefCounted) -> void:
	pass

static func furnish(_z: Node3D) -> void:
	pass

static func open_up(_zones: Dictionary, _wood: Variant) -> void:
	pass

static func lay(_z: Node3D, _id: String, _n: int, _at: Vector3, _yaw: float, _sub := "", _up := Vector3.UP) -> void:
	pass

static func item(id: String) -> Dictionary:
	return ITEMS.get(id, {})
