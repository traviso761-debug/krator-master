extends RefCounted
## THE LANDING DOCKYARDS & QUAY WARES, STARTING PACK, CHESTS & LIVE HARBOUR BOARD SHOP (2026-12-30).
## Generic dockside traveler pack by default (zero unrequested role assumptions; role items unlock cleanly).

const ITEMS := {
	"ld_ferry_ticket": {
		"n": "Lake Qiblai Public Ferry Slip", "kg": 0.02, "val": 0, "tag": "document",
		"note": "Stamped linen passenger tally for the Lower Xanadu Lake crossings between The Landing, Alph hamlets, and Gihon.",
	},
	"ld_sounding_lead": {
		"n": "Brass Harbor Sounding-Lead & Line", "kg": 0.65, "val": 38, "tag": "tool",
		"note": "Tallow-cupped brass plumb weight marked in fathoms for checking silted shoals off the cataract outflow.",
	},
	"ld_oakum_plug": {
		"n": "Caulking-Iron & Tarred Oakum Plug", "kg": 0.45, "val": 18, "tag": "tool",
		"note": "Forged flat-edge iron and pine-tarred hemp yarn used to drive watertight seams between Timbar hull strakes.",
	},
	"ld_timbar_timber": {
		"n": "Seasoned Timbar Rainforest Hardwood", "kg": 4.20, "val": 64, "tag": "cargo",
		"note": "Dense rot-proof rainforest heartwood floated north across Lake Qiblai from Timbar's logging coves (600 t/yr).",
	},
	"ld_pine_pitch": {
		"n": "Refined Pine-Pitch Caulking Keg", "kg": 2.40, "val": 42, "tag": "cargo",
		"note": "Black waterproof shipyard resin boiled in iron kettles along the west slipway.",
	},
	"ld_hemp_hawser": {
		"n": "Three-Strand Braided Hemp Hawser", "kg": 2.10, "val": 36, "tag": "cargo",
		"note": "Freshly twisted barge mooring line spun down the forty-four-metre upper rope-walk.",
	},
	"ld_qiblai_lamp_oil": {
		"n": "Qiblai Licence Refined Lamp-Oil Flask", "kg": 1.60, "val": 48, "tag": "cargo",
		"note": "Clear Sultan's-licence mineral oil fueling both Pierhead Lighthouses and lower-lake cargo launches.",
	},
	"ld_rift_salt": {
		"n": "Portage Rift-Salt Sack", "kg": 2.50, "val": 28, "tag": "cargo",
		"note": "Crystalline pan-salt staged at the East Serai for the twenty-two-kilometre wagon climb toward Qiblai.",
	},
	"ld_saffron_tin": {
		"n": "Sealed Xanadui Saffron & Spice Tin", "kg": 0.60, "val": 95, "tag": "cargo",
		"note": "Wax-luted crimson spice container bound along the trunk barge-and-portage corridor.",
	},
	"ld_wibhar_silk": {
		"n": "Waxed Oilcloth Silk Bolt", "kg": 1.10, "val": 135, "tag": "cargo",
		"note": "Moisture-proofed silk cloth packed against equatorial Rift humidity before loading onto lake barges.",
	},
	"ld_claw_talisman": {
		"n": "Chalked Claw-Mark Shipping Tally", "kg": 0.08, "val": 0, "tag": "clue",
		"note": "Recovered beside the pried-open Fifth Coffer behind the drydock pump-cellar planks: a notched timber tag bearing three parallel talon scrapes watching the portage schedule.",
	},
	"ld_sealed_waybill": {
		"n": "Harbormaster's Sealed Bullion Waybill", "kg": 0.04, "val": 0, "tag": "document",
		"note": "Countersigned Gihon-to-Qiblai assay register listing newly struck four-gram gold qud coffers and the Sultan's Fifth opal chests.",
	},
}

const STARTING_BAG: Array[Dictionary] = [
	{"id": "ld_ferry_ticket", "n": 1},
	{"id": "ld_sounding_lead", "n": 1},
	{"id": "ld_oakum_plug", "n": 1},
]

const CHESTS := {
	"customs_escrow_locker": {
		"title": "Customs Assay & Waybill Strongbox",
		"items": [
			{"id": "ld_sealed_waybill", "n": 1},
			{"id": "ld_saffron_tin", "n": 1},
		],
	},
	"drydock_sump_coffer": {
		"title": "Pried-Open Gihon Fifth Coffer (Drydock Pump-Cellar)",
		"items": [
			{"id": "ld_claw_talisman", "n": 1},
			{"id": "ld_pine_pitch", "n": 1},
		],
	},
	"shipwright_tool_chest": {
		"title": "Master Shipwright's Keel-Framing Chest",
		"items": [
			{"id": "ld_oakum_plug", "n": 2},
			{"id": "ld_pine_pitch", "n": 1},
			{"id": "ld_hemp_hawser", "n": 1},
		],
	},
	"sail_loft_locker": {
		"title": "Sailmaker's Chart & Rigging Locker",
		"items": [
			{"id": "ld_hemp_hawser", "n": 2},
			{"id": "ld_qiblai_lamp_oil", "n": 1},
		],
	},
}

const PRE := ""
const BROUGHT: Array[String] = ["ld_ferry_ticket", "ld_sounding_lead", "ld_oakum_plug"]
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
