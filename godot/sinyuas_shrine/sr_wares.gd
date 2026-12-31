extends RefCounted
## SINYUAS-RILZ MOVING REED SHRINE WARES, STARTING BAG & CHESTS (2026-12-30).
## Generic traveler starting pack (zero unrequested role assumptions; craft/harvest items unlock in-world).

const ITEMS := {
	"sr_lake_ferry_slip": {
		"n": "Western Round-Boat Slip (Erehwon -> Sinyuas-Rilz)", "kg": 0.02, "val": 0, "tag": "document",
		"note": "Stamped linen landing slip for Call Four of the western lake round — forty-three kilometres across Lake Erehwon to Sinyuas-Rilz.",
	},
	"sr_wax_taper": {
		"n": "Oiled Beeswax Marsh Taper", "kg": 0.12, "val": 8, "tag": "tool",
		"note": "Hand-dipped beeswax lantern taper waterproofed against Lake Erehwon's evening mist.",
	},
	"sr_prayer_mat": {
		"n": "Woven Sinuous-Rill Prayer Mat", "kg": 0.85, "val": 22, "tag": "craft",
		"note": "Crisp ochre-and-indigo checkerboard totora reed mat woven on Sinyuas-Rilz's vertical stilt looms (tradable for 22 qud).",
	},
	"sr_blue_lotus": {
		"n": "Fresh Sacred Blue Lotus Blossom", "kg": 0.16, "val": 36, "tag": "herb",
		"note": "Fragrant cobalt-indigo blossom harvested at dawn from Sinyuas-Rilz's walled koi basins — fiercely sought by both the Pleasure-Dome and Grēṭ-Āil's Azure Dream.",
	},
	"sr_dream_cup": {
		"n": "Steeped Blue-Lotus Dream Cup", "kg": 0.38, "val": 28, "tag": "drink",
		"note": "Warm honey-sweetened milk steeped with crushed blue-lotus stamens in an Azure Dream celadon cup.",
	},
	"sr_honey_milk_vial": {
		"n": "Sacramental Honey-Milk Offering Vial", "kg": 0.30, "val": 14, "tag": "drink",
		"note": "Golden marsh-blossom honey and warm milk poured drop by drop into the shrine's central Lake-Water Reflection Well.",
	},
	"sr_heritage_rhizome": {
		"n": "Sealed Heritage Blue-Lotus Rhizome", "kg": 0.48, "val": 64, "tag": "relic",
		"note": "Wax-sealed clay jar of heirloom blue-lotus rootstock safeguarded in the shrine's under-deck Seed Ark.",
	},
	"sr_dyed_reeds": {
		"n": "Indigo-Dyed Buoy-Knot Reed Bundle", "kg": 0.65, "val": 12, "tag": "craft",
		"note": "Fresh totora stalks steeped in deep indigo vat dye for marking channel buoys and lashing Mudhif ribs.",
	},
}

const STARTING_BAG: Array[Dictionary] = [
	{"id": "sr_lake_ferry_slip", "n": 1},
	{"id": "sr_wax_taper", "n": 2},
]

const CHESTS := {
	"seed_ark_store": {
		"title": "Under-Deck Hidden Blue-Lotus Seed Ark",
		"items": [
			{"id": "sr_heritage_rhizome", "n": 2},
			{"id": "sr_blue_lotus", "n": 2},
		],
	},
	"mat_bale_chest": {
		"title": "Weavers' Guild Export Mat-Bale Chest",
		"items": [
			{"id": "sr_prayer_mat", "n": 2},
			{"id": "sr_dyed_reeds", "n": 2},
		],
	},
	"skiff_locker_store": {
		"title": "Night-Fishermonks' Skiff Shed Locker",
		"items": [
			{"id": "sr_wax_taper", "n": 3},
			{"id": "sr_dream_cup", "n": 1},
		],
	},
}

const PRE := ""
const BROUGHT: Array[String] = ["sr_lake_ferry_slip", "sr_wax_taper"]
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
