extends RefCounted
## SUMMIT OF MT. ABORA PILGRIMAGE SHRINE WARES, STARTING BAG & CHESTS.
## Generic climber starting pack (zero unrequested role assumptions; role items unlock cleanly).

const ITEMS := {
	"ab_trail_tally": {
		"n": "Grēṭ-Āil Switchback Trail Tally", "kg": 0.03, "val": 0, "tag": "document",
		"note": "Notched cedar trail slip issued at the south shore of Mount Abora — six switchbacks up from sweltering Lake Erehwon to crisp 1.174 atm summit air.",
	},
	"ab_pilgrim_stave": {
		"n": "Notched Lakeside Cedar Walking Stave", "kg": 0.85, "val": 14, "tag": "tool",
		"note": "Weathered cedar staff rubbed dark by climbers' palms on the three-thousand-metre ascent above Lake Erehwon.",
	},
	"ab_butter_tea_cup": {
		"n": "Steaming Butter-Tea & Spiced Milk Flask", "kg": 0.45, "val": 12, "tag": "drink",
		"note": "Rich yak-butter tea and honeyed highland milk warmed over the Refuge hearth against biting +7.4 °C summit gusts.",
	},
	"ab_honey_cake": {
		"n": "Highland Wild-Honey Pilgrim Cake", "kg": 0.30, "val": 10, "tag": "food",
		"note": "Dense barley-and-honey travel cake hauled up by the SE supply hoist from Grēṭ-Āil's landing.",
	},
	"ab_prayer_ribbon": {
		"n": "Eight-Spoke Prismarchy Prayer Ribbon", "kg": 0.04, "val": 6, "tag": "offering",
		"note": "Woven cobalt-and-gold silk strip meant to flutter horizontally in the caldera crest wind.",
	},
	"ab_blue_lotus_petals": {
		"n": "Pressed Grēṭ-Āil Blue Lotus Petals", "kg": 0.10, "val": 24, "tag": "incense",
		"note": "Fragrant dried blue lotus blossoms gathered by Azure-Dream stewards for dusk Mirror Terrace vigils.",
	},
	"ab_brass_string_coil": {
		"n": "Wound Brass Dulcimer String Coil", "kg": 0.18, "val": 36, "tag": "tool",
		"note": "Fine drawn brass wire wound at the Damsel Cantors' stringing bench — tuned for the seven bridges of the Grand Summit Dulcimer.",
	},
	"ab_git_verse_scroll": {
		"n": "Gīt Antiphonal Notation Scroll", "kg": 0.08, "val": 42, "tag": "document",
		"note": "Tocharian syllabary stanzas paired with harmonic bridge ratios (3:2, 4:3, 5:4, 9:8) — leaving the eighth measure unmarked for the living voice.",
	},
	"ab_eighth_vane_plate": {
		"n": "Gārdans-Brāit Cross-Lake Transit Calibration Plate", "kg": 0.32, "val": 140, "tag": "relic",
		"note": "Removable eighth brass sighting-vane and Glazier moonglass chart linking Mt. Abora's caldera meridian directly to Gārdans-Brāit's Three Watchers across Lake Erehwon.",
	},
	"ab_ceremonial_libation_jar": {
		"n": "Azure-Dream Ceremonial Honey-Milk Ewer", "kg": 0.65, "val": 55, "tag": "offering",
		"note": "Cobalt-glazed stoneware libation vessel reserved for sacred Mirror Terrace offerings overlooking the 640-metre crater lake.",
	},
}

const STARTING_BAG: Array[Dictionary] = [
	{"id": "ab_trail_tally", "n": 1},
	{"id": "ab_prayer_ribbon", "n": 1},
]

const CHESTS := {
	"provisions_store": {
		"title": "Refuge Pilgrim Provisions & Prayer-Ribbon Chest",
		"items": [
			{"id": "ab_honey_cake", "n": 3},
			{"id": "ab_prayer_ribbon", "n": 2},
			{"id": "ab_butter_tea_cup", "n": 1},
		],
	},
	"ephemeris_desk_case": {
		"title": "History Monk's Locked 8th-Vane Ephemeris Case",
		"items": [
			{"id": "ab_eighth_vane_plate", "n": 1},
			{"id": "ab_git_verse_scroll", "n": 1},
		],
	},
	"luthier_bench_chest": {
		"title": "Damsel Cantors' Dulcimer Stringing Chest",
		"items": [
			{"id": "ab_brass_string_coil", "n": 2},
			{"id": "ab_git_verse_scroll", "n": 1},
		],
	},
	"lotus_herbarium_chest": {
		"title": "Azure-Dream Blue-Lotus Herbarium & Tea Chest",
		"items": [
			{"id": "ab_blue_lotus_petals", "n": 3},
			{"id": "ab_ceremonial_libation_jar", "n": 1},
		],
	},
}

const PRE := ""
const BROUGHT: Array[String] = ["ab_trail_tally", "ab_prayer_ribbon"]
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
