extends RefCounted
## EREWHON IZIZ EMBASSY WARES, STARTING BAG, LOOTABLE CHESTS & PUBLIC BOURSE EXCHANGE.
## Strict Opt-In Role-Flag Contract: ordinary travelers arrive with only a standard public
## fondaco pass, brass vernier caliper, and exchange tally — NEVER presuming noble/pouch
## authority unless the matching KQuestFlags role flag is active!

const ITEMS := {
	"iz_fondaco_pass": {
		"n": "Fondaco Public Entry Pass", "kg": 0.02, "val": 0, "tag": "pass",
		"note": "Stamped ochre-clay tally issued at South Fondaco Gate admitting visitors to the Embassy Forecourt, Factors' Bourse, and Solar Chapel.",
	},
	"iz_vernier_caliper": {
		"n": "Forgemaster's Brass Vernier Caliper", "kg": 0.14, "val": 30, "tag": "tool",
		"note": "Precision bronze measuring gauge used across Erehwon's workshops to verify Twins choke-gauge clearances and actuator tolerances.",
	},
	"iz_exchange_tally": {
		"n": "Notched Cedar Exchange Tally", "kg": 0.04, "val": 0, "tag": "tool",
		"note": "Split-stick merchant receipt recording the standard conversion of twenty gold quds to one Izani Talent.",
	},
	"iz_clockwork_curio": {
		"n": "Gilded Iziz Clockwork Songbird Curio", "kg": 0.35, "val": 180, "tag": "curio",
		"note": "Wound brass diplomatic curio assembled at the Forgemaster's bench to gift Xanadui courtiers during Sa'arde electric banquets.",
	},
	"iz_actuator_bearing": {
		"n": "Precision Mech-Actuator Bronze Bearing", "kg": 1.20, "val": 240, "tag": "trade",
		"note": "Machined Crater-alloy joint bearing from Iziz's continental mech-parts monopoly.",
	},
	"iz_rare_earth_ingot": {
		"n": "Assayed Erehwon Rare-Earth Sample Ingot", "kg": 0.85, "val": 320, "tag": "bullion",
		"note": "Heavy gleaming mineral ingot refined from Erehwon's mines — vital for Emperor Vinzenda IX's war-walker servos.",
	},
	"iz_crescent_seal_rubbing": {
		"n": "Crescent-Nick Lead Pouch Seal Rubbing", "kg": 0.02, "val": 0, "tag": "clue",
		"note": "Wax impression taken in the Quiet-Copy attic matching the tampered half-tonne diplomatic pouch crate hidden in the subterranean strongroom.",
	},
	"iz_cipher_strip": {
		"n": "Ancient-Radio Strongbow Carrier Cipher Strip", "kg": 0.01, "val": 0, "tag": "clue",
		"note": "Freshly printed numeric pulse strip received when the +11 m tower radio locks onto the Strongbow-Talia relay.",
	},
	"iz_crater_cacao": {
		"n": "Imperial Roasted Cacao & Spice Tin", "kg": 0.25, "val": 28, "tag": "trade",
		"note": "Fragrant hyperjungle cacao served beside silver platters during the Embassy's electric-lit diplomatic banquets.",
	},
	"iz_izani_talent": {
		"n": "Stamped Izani Silver-Gold Talent", "kg": 0.08, "val": 200, "tag": "currency",
		"note": "Official Imperial Crater trade coin valued cleanly at twenty Erehwon gold quds.",
	},
}

const STARTING_BAG: Array[Dictionary] = [
	{"id": "iz_fondaco_pass", "n": 1},
	{"id": "iz_vernier_caliper", "n": 1},
	{"id": "iz_exchange_tally", "n": 1},
]

const CHESTS := {
	"chest_bourse_strongbox": {
		"title": "Twin-House Factors' Public Assay Box",
		"items": [
			{"id": "iz_izani_talent", "n": 2},
			{"id": "iz_crater_cacao", "n": 2},
		],
	},
	"chest_mech_spares": {
		"title": "Mech-Parts Yard Actuator Spares Crate",
		"items": [
			{"id": "iz_actuator_bearing", "n": 2},
			{"id": "iz_vernier_caliper", "n": 1},
		],
	},
	"chest_chancery_cipher": {
		"title": "Chancery Diplomatic Dispatch Chest",
		"items": [
			{"id": "iz_crater_cacao", "n": 1},
			{"id": "iz_izani_talent", "n": 1},
		],
	},
	"chest_vault_samples": {
		"title": "Subterranean Rare-Earth Assay Sample Box",
		"items": [
			{"id": "iz_rare_earth_ingot", "n": 2},
			{"id": "iz_izani_talent", "n": 2},
		],
	},
}

## Public Bourse Exchange goods (open to ALL travelers; 20 quds = 1 Izani Talent!)
const BOURSE_SHOP: Array[Dictionary] = [
	{"id": "iz_izani_talent",    "name": "Stamped Izani Talent (20 Quds = 1 Talent)", "price_qud": 20, "stock": 12},
	{"id": "iz_crater_cacao",    "name": "Imperial Roasted Cacao & Spice Tin",        "price_qud": 8,  "stock": 8},
	{"id": "iz_actuator_bearing","name": "Machined Mech-Actuator Bronze Bearing",     "price_qud": 40, "stock": 4},
	{"id": "iz_clockwork_curio", "name": "Gilded Iziz Clockwork Songbird Curio",      "price_qud": 30, "stock": 3},
]

const PRE := ""
const BROUGHT: Array[String] = ["iz_fondaco_pass", "iz_vernier_caliper", "iz_exchange_tally"]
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
