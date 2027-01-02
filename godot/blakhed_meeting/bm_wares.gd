extends RefCounted
## BLAKHED MEETING GROUNDS WARES, STARTING BAG & CHESTS (2027-01-02).
## Strict generic traveler starting pack (flags = {} assumes no clan origin or truce oath yet!).
## Rim herd beasts remain explicitly unnamed per canon ('rim herds' / 'fell-beasts').

const ITEMS := {
	"bm_peace_cord": {
		"n": "Braided Hemp Peace Cord", "kg": 0.06, "val": 4, "tag": "token",
		"note": "Raw braided hemp peace-cord issued at Blakhed's sixteen Truce Monoliths to tie knives and spear-hilts fast before entering the Market Peace.",
	},
	"bm_salt_bread": {
		"n": "Rim Trail Oatcake & Salt Twist", "kg": 0.22, "val": 5, "tag": "food",
		"note": "Dense frostoat bannock packed with a pinch of western-basin salt for the climb up the Blak Riba bench.",
	},
	"bm_hearth_broth": {
		"n": "Tin Mug of Perpetual Hearth Broth", "kg": 0.36, "val": 8, "tag": "food",
		"note": "Steaming broth ladled from the Perpetual Hospitality Kettle beside the Peace Stone — free to every weapon-bound stranger inside the sixteen stones.",
	},
	"bm_lobelarch_coil": {
		"n": "Twisted Lobelarch Cliff-Rope Coil", "kg": 1.40, "val": 36, "tag": "craft",
		"note": "Braided lobelarch-bark hawser spun on Blakhed's Ropewalk Twister-Jack — the same line Fowlers hang on the Double Hall's 72-peg vote wall.",
	},
	"bm_nicked_rope_sample": {
		"n": "Blade-Nicked Peg #19 Hawser End", "kg": 0.45, "val": 12, "tag": "clue",
		"note": "Half an ice-stiffened lobelarch cliff rope inspected beside the Ropewalk jack — its inner strands parted cleanly under a sharp bronze blade, not cliff stone.",
	},
	"bm_pond_ice_block": {
		"n": "Sawdust-Packed Pond Ice Block", "kg": 4.20, "val": 24, "tag": "trade",
		"note": "Crystal-clear glacier-blue pond ice sawn under cold lanternlobelia light in Blakhed's Dugout Ice-House for the Nulab sledge road.",
	},
	"bm_copper_kettle": {
		"n": "Burnished Traveller Copper Kettle", "kg": 1.15, "val": 54, "tag": "trade",
		"note": "Planished red copper kettle hammered by Winterings Traveller tinsmiths, prized from the fells to Nulab.",
	},
	"bm_rock_salt_brick": {
		"n": "Western-Basin Rock Salt Block", "kg": 2.40, "val": 28, "tag": "trade",
		"note": "Pale slab of western fell-basin rock salt weighed under the Market Hall iron weigh-beam.",
	},
	"bm_waxed_cheese": {
		"n": "Waxed Highland Rim-Herd Cheese Wheel", "kg": 1.60, "val": 32, "tag": "food",
		"note": "Rich amber-waxed highland cheese from the Fellgang shielings, stacked on cedar racks for the Autumn Fair.",
	},
	"bm_rail_piton": {
		"n": "Salvaged Mine-Rail Ice Piton", "kg": 0.65, "val": 26, "tag": "gear",
		"note": "Forged over the Salvage-Smithy's mine-rail anvil from corroded Tungang railway iron — tough enough to bite frozen rim slate.",
	},
	"bm_wildcat_feather": {
		"n": "Wildcat's Feather Plume Curio", "kg": 0.04, "val": 44, "tag": "curio",
		"note": "Bright crimson-tipped plume traded by disarmed Wildcat envoys on the Fairfell — the twin of the solitary feather laid beside Dead-Tally #19 in Cairn Hall.",
	},
	"bm_blaktol_tally": {
		"n": "Notched Oak Blaktol Tenth-Tally", "kg": 0.14, "val": 18, "tag": "document",
		"note": "Split-oak reckoning stick notched for the canonical one-tenth Blaktol rendered at the Stairhead — proof against the rumoured 12% toll hike.",
	},
}

## Strict generic visitor starting pack (flags = {} assumes newcomer arriving at North Truce Threshold!)
const STARTING_BAG: Array[Dictionary] = [
	{"id": "bm_peace_cord", "n": 1},
	{"id": "bm_salt_bread", "n": 1},
]

const CHESTS := {
	"smithy_salvage_chest": {
		"title": "Salvage-Smithy Mine-Rail Hardware Chest",
		"items": [
			{"id": "bm_rail_piton", "n": 2},
			{"id": "bm_lobelarch_coil", "n": 1},
		],
	},
	"heads_accord_box": {
		"title": "Town Head's Peace-Accord Tally Box (10% Blaktol)",
		"items": [
			{"id": "bm_blaktol_tally", "n": 2},
			{"id": "bm_peace_cord", "n": 2},
		],
	},
	"winterings_vardo_chest": {
		"title": "Winterings Vardo Wagon Fair Trade Chest",
		"items": [
			{"id": "bm_copper_kettle", "n": 1},
			{"id": "bm_wildcat_feather", "n": 1},
			{"id": "bm_waxed_cheese", "n": 1},
		],
	},
	"market_salt_crate": {
		"title": "Market Hall Salt & Cheese Provision Crate",
		"items": [
			{"id": "bm_rock_salt_brick", "n": 1},
			{"id": "bm_waxed_cheese", "n": 2},
		],
	},
}

const PRE := ""
const BROUGHT: Array[String] = ["bm_peace_cord", "bm_salt_bread"]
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
