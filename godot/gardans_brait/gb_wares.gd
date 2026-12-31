extends RefCounted
## GĀRDANS-BRĀIT TRIO-MEGALITH SHRINE WARES, STARTING BAG & CHESTS (2026-12-30).
## Generic traveler starting pack (zero unrequested role assumptions; role items unlock cleanly).

const ITEMS := {
	"gb_traveler_pass": {
		"n": "Lake-Launch Ferry Slip (Erehwon -> Gārdans-Brāit)", "kg": 0.02, "val": 0, "tag": "document",
		"note": "Stamped linen ferry receipt from Erehwon's west pier — ten kilometres across bright water to the Apricot Bluff.",
	},
	"gb_gardans_apricots": {
		"n": "Sun-Warmed Gārdans Apricots", "kg": 0.35, "val": 12, "tag": "food",
		"note": "Golden-cheeked orchard fruit from Gārdans-Brāit's terraced slopes — three hundred tonnes shipped east to Erehwon every summer.",
	},
	"gb_honey_milk_cup": {
		"n": "Sacramental Honey-Milk Cup", "kg": 0.42, "val": 16, "tag": "drink",
		"note": "Warm mountain milk sweetened with apricot-blossom honey — the Decree's quiet offering at every high Station pass.",
	},
	"gb_singers_scroll": {
		"n": "Contraband Singers' Pitch-Scroll", "kg": 0.14, "val": 45, "tag": "clue",
		"note": "Charcoal musical intervals folded inside a Begging-Bowl wrapper: 'North stone C-sharp, West stone A, East stone E — sing into the gap when the Broken Wheel climbs past fifty degrees.'",
	},
	"gb_orbital_diagram": {
		"n": "Annotated Pre-Cataclysm Orbital Plate", "kg": 0.28, "val": 120, "tag": "relic",
		"note": "Etched brass-and-vellum plate from the Oidong Historian's locked crypt chest: maps the three subterranean copper-ceramic roots directly to the 2.4689-hour nodal drift of the Broken Station overhead.",
	},
	"gb_saffron_resin": {
		"n": "Shadow-Pass Saffron Choir Resin", "kg": 0.22, "val": 24, "tag": "incense",
		"note": "Fragrant orange-gold resin burned in the twelve perimeter braziers whenever the Station crosses dark inside Krator's umbra.",
	},
	"gb_ephemeris_leaf": {
		"n": "Grammarians' Nodal Precession Leaf", "kg": 0.06, "val": 32, "tag": "document",
		"note": "Four centuries of brushed Tocharian Decree numerals charting the Station's steady -1.57 degrees per day westward nodal slip.",
	},
	"gb_villa_sealed_note": {
		"n": "Sealed Summer-Villa Tea Dispatch", "kg": 0.04, "val": 0, "tag": "clue",
		"note": "Heavy cream parchment stamped in pale jade wax beneath the tea samovar — mentions winter guests arriving by private lake launch during the dark Station pass.",
	},
	"gb_brass_caliper": {
		"n": "Oidong Archivist's Inductive Caliper", "kg": 0.45, "val": 60, "tag": "tool",
		"note": "Fine copper-wire bridge instrument used by visiting Saffron-Order historians to gauge residual current across pre-Cataclysm stone.",
	},
}

const STARTING_BAG: Array[Dictionary] = [
	{"id": "gb_traveler_pass", "n": 1},
	{"id": "gb_saffron_resin", "n": 1},
]

const CHESTS := {
	"orchard_basket_store": {
		"title": "Orchard Harvest Pannier",
		"items": [
			{"id": "gb_gardans_apricots", "n": 3},
			{"id": "gb_saffron_resin", "n": 1},
		],
	},
	"dairy_alms_chest": {
		"title": "Honey-Milk Dairy Larder",
		"items": [
			{"id": "gb_honey_milk_cup", "n": 2},
			{"id": "gb_gardans_apricots", "n": 2},
		],
	},
	"singers_locker_store": {
		"title": "Hidden Singers' Song-Scroll Locker",
		"items": [
			{"id": "gb_singers_scroll", "n": 1},
			{"id": "gb_saffron_resin", "n": 2},
		],
	},
	"historian_field_chest": {
		"title": "Oidong Historian's Resonance-Locked Field Chest",
		"items": [
			{"id": "gb_orbital_diagram", "n": 1},
			{"id": "gb_brass_caliper", "n": 1},
			{"id": "gb_ephemeris_leaf", "n": 1},
		],
	},
}

const PRE := ""
const BROUGHT: Array[String] = ["gb_traveler_pass", "gb_saffron_resin"]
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
