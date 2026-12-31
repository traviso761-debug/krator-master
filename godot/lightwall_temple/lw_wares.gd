extends RefCounted
## LIGHTWALL HALF-UNDERGROUND GLAZIERS' TEMPLE WARES, STARTING BAG & CHESTS (2026-12-30).
## Generic highland traveler starting pack (zero unrequested role assumptions when flags = {}!).
## Craft/apprenticeship items & Order-blue vein records are earned or found in-world.

const ITEMS := {
	"lw_cove_ferry_slip": {
		"n": "Sinter-Cove Ferry Receipt (Lightwall Stair Foot)", "kg": 0.02, "val": 0, "tag": "document",
		"note": "Salt-crinkled ticket from the Sinter Lake ferry landing just south of Stair Foot Bazaar — marking the boundary between the Sultan's Bench and the Glaziers' Wall.",
	},
	"lw_wet_dust_mask": {
		"n": "Clean Wet Linen Dust-Mask", "kg": 0.08, "val": 6, "tag": "gear",
		"note": "Damp folded highland linen handed to every newcomer entering the glassworks or potch adits to keep fine silica grit from causing prism-lung.",
	},
	"lw_opal_goggles": {
		"n": "Brass-Rimmed Opal Goggles", "kg": 0.22, "val": 38, "tag": "gear",
		"note": "Round hinged brass goggles glazed in pale sliced-potch moonglass, worn beneath a Glazier's turban to soften harsh surface sunlight and flying cullet chips.",
	},
	"lw_samovar_tea_cup": {
		"n": "Crackle-Celadon Spiced Tea Cup", "kg": 0.28, "val": 14, "tag": "drink",
		"note": "Warm cardamom-and-birch highland tea poured from the Tea Hall's steaming brass samovar — the shared peace of Wall and Bench alike.",
	},
	"lw_moonglass_blank": {
		"n": "Wet-Sawn Pearlescent Moonglass Blank", "kg": 0.85, "val": 42, "tag": "craft",
		"note": "Freshly gang-sawn translucent potch window pane from Band 1, its beveled edge marked in wet Order-blue ink.",
	},
	"lw_order_vein_tag": {
		"n": "Order-Blue Enamel Vein-Tag", "kg": 0.12, "val": 28, "tag": "document",
		"note": "Gilt-edged kiln-enamel tally stamped in symbolic vein-depth bars by Oidong History Monks logging the Great Potch Line.",
	},
	"lw_crystal_opal_lens": {
		"n": "Ground Crystal-Opal Optical Lens", "kg": 0.18, "val": 95, "tag": "craft",
		"note": "Hand-ground fire-opal sighting lens polished with open-fingertip gloves and wet pumice for the Order's long-glasses and heliograph shutters.",
	},
	"lw_orange_shine_ribbon": {
		"n": "Faded-Orange Apprentice Ribbon (2 Shine Beads)", "kg": 0.06, "val": 22, "tag": "token",
		"note": "Woven faded-orange assembly ribbon strung with two hand-blown glass 'shine' beads commemorating past service on the Count-Wall floor.",
	},
	"lw_fire_opal_parcel": {
		"n": "Assayed Crystal Fire-Opal Parcel (Fifth Paid)", "kg": 0.34, "val": 160, "tag": "gem",
		"note": "Sealed linen parcel weighed on the Stair Foot Fifth Assay Balance — four-fifths to the Wall cutters, one-fifth rendered to the Sultan's Bench.",
	},
}

## Strict generic visitor starting pack (no assumed Glazier origin when flags = {}!).
const STARTING_BAG: Array[Dictionary] = [
	{"id": "lw_cove_ferry_slip", "n": 1},
	{"id": "lw_wet_dust_mask", "n": 1},
]

const CHESTS := {
	"bazaar_moonglass_crate": {
		"title": "Stair Foot Bazaar Moonglass & Tea Chest",
		"items": [
			{"id": "lw_moonglass_blank", "n": 2},
			{"id": "lw_samovar_tea_cup", "n": 1},
		],
	},
	"glassworks_goggle_locker": {
		"title": "Glassworks Prism-Lung Safety Locker",
		"items": [
			{"id": "lw_opal_goggles", "n": 1},
			{"id": "lw_wet_dust_mask", "n": 2},
			{"id": "lw_crystal_opal_lens", "n": 1},
		],
	},
	"register_enamel_chest": {
		"title": "Oidong Register of the Veins Tally Box",
		"items": [
			{"id": "lw_order_vein_tag", "n": 2},
			{"id": "lw_fire_opal_parcel", "n": 1},
		],
	},
	"dark_adit_survey_box": {
		"title": "Steward's Dark Adit Vigil Box",
		"items": [
			{"id": "lw_orange_shine_ribbon", "n": 1},
			{"id": "lw_fire_opal_parcel", "n": 1},
		],
	},
	"temple_offering_chest": {
		"title": "Count-Wall Prism-Vote Token Chest",
		"items": [
			{"id": "lw_orange_shine_ribbon", "n": 2},
			{"id": "lw_order_vein_tag", "n": 1},
		],
	},
}

const PRE := ""
const BROUGHT: Array[String] = ["lw_cove_ferry_slip", "lw_wet_dust_mask"]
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
