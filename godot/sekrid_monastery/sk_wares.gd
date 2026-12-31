extends RefCounted
## SEKRIḌ CRIMSON MONASTERY WARES, STARTING BAG & CHESTS (2026-12-30).
## Generic traveler starting pack (zero unrequested role assumptions; role items unlock cleanly).

const ITEMS := {
	"sk_ferry_slip": {
		"n": "Lower-Lake Launch Ticket (Kirstabal -> Sekriḍ)", "kg": 0.02, "val": 0, "tag": "document",
		"note": "Salt-flecked reed-paper receipt from Kirstabal's north jetty — twenty-five kilometres across warm Lake Qiblai to the shrine headland at Sekriḍ Ḍrāi.",
	},
	"sk_copper_eye_disc": {
		"n": "Stamped Copper Eye-Offering Disc", "kg": 0.12, "val": 10, "tag": "offering",
		"note": "A thin beaten-copper medallion stamped with an unclosing rayed eye — placed before the Four-Armed Flashing Eye Statue by visiting pilgrims.",
	},
	"sk_speculum_mirror": {
		"n": "Burnished Silver-Tin Speculum Mirror Disc", "kg": 0.48, "val": 65, "tag": "tool",
		"note": "Freshly rouge-polished silver-tin bronze disc from Sekriḍ's mirror workshop. Fits cleanly into both hand-heliograph sights and the Cracked Deviser Acoustic-Horn gimbal.",
	},
	"sk_cataract_water": {
		"n": "Chilled Wadi Rainwater Flask", "kg": 0.55, "val": 8, "tag": "drink",
		"note": "Cool clay-filtered rainwater drawn from the Sekriḍ Ḍrāi chorten jar — treasured by pilgrims setting out along the hot twenty-kilometre track to the Great Cataract.",
	},
	"sk_butter_tea": {
		"n": "Salted Crimson-Monastery Butter-Tea Bowl", "kg": 0.36, "val": 12, "tag": "drink",
		"note": "Hot brick-tea churned briskly with buffalo butter and rock salt in the east refectory kitchen — keeps watch-monks alert through the humid tropical night.",
	},
	"sk_watch_cloak": {
		"n": "Oiled Crimson Monsoon Watch Cloak", "kg": 0.85, "val": 52, "tag": "garment",
		"note": "Lightweight red-dyed waxed rain-cloak worn by barefoot Crimson scout-runners patrolling the humid Strongbow Scarp trails.",
	},
	"sk_cataract_rations": {
		"n": "Great Cataract Trail Rations", "kg": 0.60, "val": 18, "tag": "food",
		"note": "Roasted barley cakes, smoked Lake Qiblai perch, and dried mango slices wrapped in oiled palm leaf.",
	},
	"sk_tally_cord": {
		"n": "Knotted Crimson Watch Tally-Cord", "kg": 0.08, "val": 28, "tag": "clue",
		"note": "Braided red, saffron, and teal cords tied with spaced scout knots tracking recent Lizardman sightings between Komodo crossing and the bullion road.",
	},
	"sk_deviser_compact": {
		"n": "Sealed 800-Year Battle Account & Deviser Compact", "kg": 0.34, "val": 140, "tag": "relic",
		"note": "Twin bronze-bound parchment folios from the Crypt Proof Vault: records how Rare Deviser sonic-horn engineers stood beside the unarmed Crimson scouts at Sekriḍ Ḍrāi, and why both orders swore to lock away the shattered sonic horns forever.",
	},
}

const STARTING_BAG: Array[Dictionary] = [
	{"id": "sk_ferry_slip", "n": 1},
	{"id": "sk_copper_eye_disc", "n": 1},
]

const CHESTS := {
	"abbot_dispatch_chest": {
		"title": "Abbot's Crimson Dispatch & Mirror Trade Chest",
		"items": [
			{"id": "sk_watch_cloak", "n": 1},
			{"id": "sk_cataract_rations", "n": 2},
			{"id": "sk_copper_eye_disc", "n": 2},
		],
	},
	"refectory_larder_chest": {
		"title": "Monastic Butter-Tea Kitchen Larder",
		"items": [
			{"id": "sk_butter_tea", "n": 3},
			{"id": "sk_cataract_rations", "n": 2},
		],
	},
	"deviser_compact_vault": {
		"title": "Abbot's Sealed 800-Year Battle & Deviser Compact Chest",
		"items": [
			{"id": "sk_deviser_compact", "n": 1},
			{"id": "sk_tally_cord", "n": 1},
		],
	},
	"hospice_pilgrim_chest": {
		"title": "Monsoon Hospice Pilgrim Provision Box",
		"items": [
			{"id": "sk_cataract_water", "n": 2},
			{"id": "sk_cataract_rations", "n": 1},
		],
	},
}

const PRE := ""
const BROUGHT: Array[String] = ["sk_ferry_slip", "sk_copper_eye_disc"]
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
