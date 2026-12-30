extends RefCounted
## DALAB TRADE MISSION & BIO-HUB WARES, STARTING BAG & CHESTS (2026-12-30).
## Visitor voice: A Thalaba Road-Warden's Surgeon-Assessor sent to weigh the summer
## hearthseed tithe and quietly trace two valley muleteers who checked into the Healers'
## Hall last autumn and never reached Pher.

const ITEMS := {
	"td_tally_stick": {
		"n": "Thalaba Sultan's Tally-Stick", "kg": 0.22, "val": 0, "tag": "quest",
		"note": "Notched cedar revenue stick stamped for Thalaba's East Bench: 10% on hearth-wax, 20% on Godshearth rarities.",
	},
	"td_dagod_token": {
		"n": "Dagod's Eye-Token", "kg": 0.06, "val": 40, "tag": "currency",
		"note": "Heavy turquoise-glazed stoneware coin bearing the Radiating Eye. Accepted at the Token Post and Flesh-Shaper's Rotunda.",
	},
	"td_boot_buckle": {
		"n": "Missing Muleteer's Brass Boot-Buckle", "kg": 0.05, "val": 0, "tag": "clue",
		"note": "Stamped with a valley drover's double-crescent mark. Found near Thalaba's north gate after muleteer #11 checked into the Dalab clinic.",
	},
	"td_hearthseed_pod": {
		"n": "Dried Godshearth Hearthseed Pod", "kg": 0.18, "val": 35, "tag": "botany",
		"note": "Warm fibrous capsule harvested at 3,688 m in Grōv-Kāmp; crackles faintly like dry charcoal embers.",
	},
	"td_vat_biogel_flask": {
		"n": "Inferior Vat-Biogel Flask", "kg": 0.65, "val": 28, "tag": "reagent",
		"note": "Stoppered green stoneware bottle fermented from Thalaba barley, salt, and Salphar sulfur. Glows pale green-amber in shade.",
	},
	"td_hearth_wax_cake": {
		"n": "Godshearth Hearth-Wax Cake", "kg": 0.85, "val": 22, "tag": "trade",
		"note": "Dense honey-gold thermosynthetic wax brick prized by Xanadu lantern-makers and apothecaries.",
	},
	"td_hashish_box": {
		"n": "Dalab Pressed Hashish Box", "kg": 0.35, "val": 30, "tag": "trade",
		"note": "Copper-bound cedar box stamped with the Rayed Eye; traded across the Northern Rift Rim.",
	},
	"td_alpine_salve": {
		"n": "Highland Gentian & Biogel Salve", "kg": 0.30, "val": 18, "tag": "medicine",
		"note": "Clean Dalab wound-balm that closes mountain frostbite in a single night.",
	},
	"td_query_slip": {
		"n": "Punched High-Tongue Query Card", "kg": 0.02, "val": 15, "tag": "relic",
		"note": "Stiff ivory card perforated in rigid rectangular columns for the pre-Cataclysm God-Terminal below the turf mound.",
	},
	"td_phial_09": {
		"n": "Cracked Teal Phial (Batch #09) & Tartan Scrap", "kg": 0.12, "val": 0, "tag": "clue",
		"note": "An empty numbered Giant-hormone phial wrapped in a torn strip of red-and-ochre Free-Giant (Vrivolci) checked wool.",
	},
}

const STARTING_BAG: Array[Dictionary] = [
	{"id": "td_tally_stick", "n": 1},
	{"id": "td_dagod_token", "n": 3},
	{"id": "td_boot_buckle", "n": 1},
]

const CHESTS := {
	"healers_chest": {
		"title": "Apothecary Supply Chest",
		"items": [
			{"id": "td_alpine_salve", "n": 2},
			{"id": "td_hearth_wax_cake", "n": 1},
		],
	},
	"counting_chest": {
		"title": "Great Caravan Tally Strongbox",
		"items": [
			{"id": "td_dagod_token", "n": 2},
			{"id": "td_hashish_box", "n": 1},
		],
	},
	"coldchain_chest": {
		"title": "Cold-Chain Shipping Crate (Batch #09)",
		"items": [
			{"id": "td_vat_biogel_flask", "n": 2},
			{"id": "td_query_slip", "n": 1},
		],
	},
	"tea_closet_shelf": {
		"title": "Servants' Herb-Tea Tin",
		"items": [
			{"id": "td_dagod_token", "n": 1},
			{"id": "td_alpine_salve", "n": 1},
		],
	},
}

const TOKEN_SHOP: Array[Dictionary] = [
	{"id": "td_alpine_salve", "name": "Highland Gentian & Biogel Salve", "price": 18, "stock": 6},
	{"id": "td_vat_biogel_flask", "name": "Inferior Vat-Biogel Flask", "price": 28, "stock": 5},
	{"id": "td_hearth_wax_cake", "name": "Godshearth Hearth-Wax Cake", "price": 22, "stock": 6},
	{"id": "td_hashish_box", "name": "Dalab Pressed Hashish Box", "price": 30, "stock": 4},
	{"id": "td_dagod_token", "name": "Dagod's Eye-Token (Clinic Scrip)", "price": 40, "stock": 8},
	{"id": "td_query_slip", "name": "Punched High-Tongue Query Card", "price": 15, "stock": 3},
]


const PRE := ""
const BROUGHT: Array[String] = ["td_tally_stick", "td_dagod_token", "td_boot_buckle"]
const STORES := {}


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
