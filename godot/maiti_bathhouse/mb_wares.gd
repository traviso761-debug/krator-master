extends RefCounted
## MĀITI-PHĀUNTAN HERO BATHHOUSE WARES, STARTING BAG & CHESTS (2026-12-30).
## Generic traveler starting pack (honors default generic stranger contract!) plus craftable
## bath salts, tea, aromatic oils, Jade Retreat Pass, dropped signet ring & contraband tally-bit.

const ITEMS := {
	"mb_public_ticket": {
		"n": "Public Bath Clay Tally", "kg": 0.05, "val": 6, "tag": "pass",
		"note": "Stamped turquoise clay bath token admitting any traveler to the Sinter Cascades, Grand Octagonal Hammam, and Samovar Arbor.",
	},
	"mb_jade_pass": {
		"n": "Bath-Master's Jade Retreat Pass", "kg": 0.08, "val": 85, "tag": "pass",
		"note": "Polished nephrite crescent tally granting full entry to the upper Aristocratic Retreat, private suites, and Dulcimer Loggia.",
	},
	"mb_ginger_tea": {
		"n": "Lake-Shore Ginger-Mint Tea", "kg": 0.25, "val": 4, "tag": "drink",
		"note": "Steaming glazed cup poured from the public samovar; restores warmth after a cold lake plunge.",
	},
	"mb_cedar_oil": {
		"n": "Cedar-Saffron Massage Oil", "kg": 0.30, "val": 18, "tag": "reagent",
		"note": "Pressed valley cedarwood oil steeped with golden saffron stamens from the Grand Hammam rubbing bench.",
	},
	"mb_lily_salts": {
		"n": "White Lily Sky-Poppy Cure Salts", "kg": 0.35, "val": 24, "tag": "medicine",
		"note": "Distilled in the Order of the White Lily's copper alembic from mineral sinter, camomile, and pale sky-poppy.",
	},
	"mb_rosewater_phial": {
		"n": "Aristocratic Rosewater Attar", "kg": 0.20, "val": 32, "tag": "luxury",
		"note": "Cut-glass phial of Erehwon rosewater poured into the Vizier's carved marble salsabil chute.",
	},
	"mb_bridge_cramp": {
		"n": "Sulfur-Corroded Ālph Bridge Cramp", "kg": 0.85, "val": 10, "tag": "clue",
		"note": "Iron masonry tie pitted green and crumbly by volcanic mist — evidence beside the missing Ālph Bridge repair tolls.",
	},
	"mb_signet_ring": {
		"n": "Erehwon Guild Gold Signet Ring", "kg": 0.04, "val": 95, "tag": "clue",
		"note": "Recovered from the bronze overflow grille directly beneath the Grand Hammam's turquoise glass floor-eye.",
	},
	"mb_smuggler_tally": {
		"n": "Sulfur-Smuggler's Stamped Tally-Bit", "kg": 0.06, "val": 0, "tag": "clue",
		"note": "Notched brass weight taken beside the waxed black-powder sulfur casks in the -3.6 m Contraband Sluice — off-ledger proof.",
	},
	"mb_sulfur_bloom": {
		"n": "Sublimed Yellow Sulfur Cake", "kg": 1.10, "val": 28, "tag": "trade",
		"note": "Pure lemon-yellow crystalline sulfur scraped from Māiti-Phāuntan's volcanic vents.",
	},
}

const STARTING_BAG: Array[Dictionary] = [
	{"id": "mb_public_ticket", "n": 1},
]

const CHESTS := {
	"chest_harbour": {
		"title": "Ālph Bridgehead Toll Strongbox",
		"items": [
			{"id": "mb_bridge_cramp", "n": 1},
			{"id": "mb_public_ticket", "n": 2},
		],
	},
	"chest_dispensary": {
		"title": "White Lily Apothecary Chest",
		"items": [
			{"id": "mb_lily_salts", "n": 2},
			{"id": "mb_ginger_tea", "n": 2},
		],
	},
	"chest_wardrobe": {
		"title": "Retreat Linen & Attar Coffer",
		"items": [
			{"id": "mb_rosewater_phial", "n": 2},
			{"id": "mb_cedar_oil", "n": 1},
		],
	},
	"chest_smuggler": {
		"title": "Sea-Cave Waxed Sulfur Cask",
		"items": [
			{"id": "mb_sulfur_bloom", "n": 2},
			{"id": "mb_smuggler_tally", "n": 1},
		],
	},
}

const PRE := ""
const BROUGHT: Array[String] = ["mb_public_ticket"]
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
