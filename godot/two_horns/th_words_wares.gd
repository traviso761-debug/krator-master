extends RefCounted
## BROTHERHOOD OF THE TWO HORNS WARES, BIMETALLIC CLEARINGHOUSE & LORE (2026-12-30).
## Visitor Voice: A Senior Clearing Clerk down from Strongbow Gate House (`horns.strongbow`)
## reconciling eleven winter Twins tallies (#114-A) cashed in Erewhon without counterfoils.

const WHO := "A Senior Clearing Clerk from the Strongbow Gate House (horns.strongbow)"
const PRE := ""
const STORES := {}
const BROUGHT: Array[String] = ["th_half_tally_114a", "th_touchstone", "th_lichen_vial"]

const ITEMS := {
	"th_half_tally_114a": {
		"n": "Strongbow Half-Tally (#114-A)", "kg": 0.14, "val": 0, "tag": "quest",
		"note": "Smoked juniper stock notched for forty pack-loads over Route A last winter. Its matching Erewhon counterfoil never came back up the pass.",
	},
	"th_touchstone": {
		"n": "Bimetallic Qud-to-Talent Touchstone", "kg": 0.18, "val": 0, "tag": "quest",
		"note": "Black basalt assay stone ruled at 1 Izani Talent = 12 Xanadui qud (plus the Brotherhood's 3% trunk clearing margin).",
	},
	"th_lichen_vial": {
		"n": "Chrysothrix Sulfide-Lichen Test Vial", "kg": 0.08, "val": 0, "tag": "clue",
		"note": "Living golden lava-tube lichen that shifts blue-violet in bad choke-damp.",
	},
	"th_fresh_counterfoil": {
		"n": "Freshly Split Erewhon Juniper Counterfoil", "kg": 0.12, "val": 6, "tag": "tally",
		"note": "Cleft cleanly across the grain at the Great Hall Cleaver Block — impossible to forge without the twin half.",
	},
	"th_salt_bar": {
		"n": "Salt al-Ban 10 kg Caravan Salt-Bar", "kg": 4.00, "val": 12, "tag": "trade",
		"note": "Standard Catch rock-salt slab cleared across the Great Brass Weighbridge.",
	},
	"th_snow_goggles": {
		"n": "Twins Slit-Moonglass Pass Goggles", "kg": 0.22, "val": 18, "tag": "gear",
		"note": "Tarred felt eye-shields set with narrow dark moonglass slits against Rime-Horn snow-blindness.",
	},
	"th_alkali_boots": {
		"n": "Crag-Tur Alkali-Proof Drover Boots", "kg": 1.10, "val": 22, "tag": "gear",
		"note": "Double-sewn leather greased with bitumen wax to survive Catch salt-flats and hot sinter crusts.",
	},
	"th_viper_balm": {
		"n": "Cinder-Viper Anti-Coagulant Phial", "kg": 0.15, "val": 24, "tag": "medicine",
		"note": "Distilled in the north cliff Undercroft from Vipera fumarola venom; keeps mountain frost-blood flowing.",
	},
}

const CLEARINGHOUSE_SHOP: Array[Dictionary] = [
	{"id": "th_salt_bar",     "good": "salt",     "kg": 4.0, "name": "Salt al-Ban Caravan Salt-Bar",         "price": 12},
	{"id": "th_snow_goggles", "good": "tools",    "kg": 0.3, "name": "Twins Slit-Moonglass Pass Goggles",    "price": 18},
	{"id": "th_alkali_boots", "good": "tools",    "kg": 1.1, "name": "Crag-Tur Alkali-Proof Drover Boots",   "price": 22},
	{"id": "th_viper_balm",   "good": "opium",    "kg": 0.2, "name": "Cinder-Viper Anti-Coagulant Phial",    "price": 24},
]

const CHESTS := {
	"charter_chest": {
		"title": "Great Caravan Charter Chest",
		"items": [{"id": "th_snow_goggles", "n": 1}, {"id": "th_salt_bar", "n": 1}],
	},
}

const NOTES := {
	"notice_board": {
		"title": "Four-Tongue Mercenary & Great Caravan Dispatch Board",
		"body": "Carved in canonical Xanadui abugida alongside Catch trade ciphers: 'Annual Great Caravan Muster — Caravan Cross -735. Route A Dark-Tube Choke Limit: 3.50 m W x 3.20 m H. Trunk Margin: 3%; Twins Split-Tally Clearing: 4%.'",
	},
	"choke_gauge": {
		"title": "Route A Iron Choke-Gauge Arch (3.50 m x 3.20 m)",
		"body": "You roll the loaded test pack-frame under the riveted iron arch. The top crate clears the hanging brass telltale bar by two fingers' breadth — anything wider or taller wedges fast inside Darb al-Anfaq four kilometres beneath the Elder Horn.",
	},
	"hoof_bench": {
		"title": "Glyptodont Carapace Brush & Alkali Hoof-Boot Bench",
		"body": "Heavy armored pack-glyptodonts rumble quietly in their wet-washed basalt stalls while drovers rub hot pine-tar into scuffed shell scutes before the Catch crossing.",
	},
	"weighbridge": {
		"title": "Great Brass Weighbridge",
		"body": "Ten-kilogram Salt al-Ban bars clink into counterpoise against an outbound Theodiga crate. Every guide's wage is paid half upon weigh-in here and half only when the notched juniper counterfoil returns intact.",
	},
	"unclaimed_wall": {
		"title": "The Wall of 1,200 Unclaimed Winter Tallies (#114 Matched!)",
		"body": "Twelve hundred darkened half-sticks hang silent on iron rods — caravans that went into the Twins or the Catch and never came home.\n\nMid-row, out of sequence at #114, your Strongbow Half-Tally (#114-A) locks grain-for-grain into its twin! Tied around the wax bulla is a black violet-edged silk knot: the mark of a disowned Two Horns cadet riding with the Black Ninth ronin — who still honoured the Brotherhood's tally in secret via the Lakeside Night-Postern.",
	},
	"false_tally_trap": {
		"title": "False-Tally Pahoehoe Blister-Crust Trap (-4.0 m Dark-Tube Mockup)",
		"body": "Beside the basalt counterweight lever lies a counterfeit-notched juniper stick. Pulling the pin drops the hollow lava-crust slab sixty centimetres with a sharp stone crash — teaching novices how the Brotherhood deals with factors who try to cheat a guide in the dark.",
	},
	"lichen_test": {
		"title": "Chrysothrix Sulfide-Lichen Gas Vent",
		"body": "Held near the volcanic floor vent, your golden lichen vial shifts briefly toward cool blue-violet — the exact silent warning that saves a mule-train from choke-damp under Al-Qaranan.",
	},
	"night_postern": {
		"title": "Lakeside Cliff Night-Postern (-4.0 m)",
		"body": "Cut straight into the fifty-one-degree basalt bluff above Lake Erehwon: turquoise lake-glare shimmers through the barred embrasure. Scratch-marks on the bronze sill show where Sunday night couriers slip tally-debt pouches up from the water.",
	},
	"snow_kettle": {
		"title": "Guides' Sinter-Kang Loft & Five Pass-Staves by Measure (+5.6 m)",
		"body": "Behind a slatted smoked-juniper screen, a copper snow-kettle whistles with juniper-and-apricot tea beside six travertine kangs warmed by the boiler two floors below. Five iron-shod pass-staves stand racked by height; the shortest has an iron Guide's Needle piton lashed to its butt.",
	},
	"route_board": {
		"title": "Shifting-Pass Slate Cartography Panels (+5.6 m)",
		"body": "Chalked weekly by returning Pass-Masters: Route A (Darb al-Anfaq Dark Tubes — dry, 3.5x3.2 m clear) versus Route B (Darb al-Manawir, the Five Steaming Stones — third hot spring running high after snowmelt).",
	},
	"twins_model": {
		"title": "Five-Metre Basalt & Quartz Relief Model of Al-Qaranan (+10.2 m)",
		"body": "In the Grand Pass-Master's north sanctuary, silver daylight off Lake Erehwon strikes twin peaks of carved black obsidian and white snow-quartz: the Elder Ember Horn and Younger Rime Horn, pinned with tiny glowing brass lanterns along every safe bivouac.",
	},
}

const TALK := {
	"grand_dalil": "Sar-Aligjāndar Solt rests a hand on the obsidian Twins peak: 'Golden Tears counts interest and the Rare Devisers hoard ancient rust, Clerk. Only the Brotherhood puts warm boots on basalt ice and brings four hundred glyptodonts home alive.'",
	"clearing_factor": "Twelve Xanadui qud to one Izani Talent, three percent on trunk drafts, four percent on split-tally mountain escorts. Show me grain-matched juniper and I pay silver on the nail.",
	"pass_guide": "Feel that travertine kang bench? Warm as a Twins fumarole when the undercroft stoker opens the sinter damper. Never trust a lowlander who packs a crate over three-point-two metres.",
	"drover": "Two-lane ramp for a reason, cousin: keep your glyptodont's claws on the grooved west basalt and leave the cream travertine clean for the Grand Dalil!",
	"visiting_envoy": "Across Caravan Cross sits the Great Halt, across Fondaco Avenue sit the Rare Devisers, and right next door sit Golden Tears — half the continent's freight clears within a stone's throw of this hall.",
}


static func register(_mats: RefCounted) -> void: pass
static func furnish(_z: Node3D) -> void: pass
static func open_up(_zones: Dictionary, _wood: Variant) -> void: pass
static func lay(_z: Node3D, _id: String, _n: int, _at: Vector3, _yaw: float, _sub := "", _up := Vector3.UP) -> void: pass
static func item(id: String) -> Dictionary: return ITEMS.get(id, {})
static func of(_zid: String) -> Array: return []
static func hint(_zid: String, _prompt: String, _p: Vector3) -> Dictionary: return {}
static func note(id: String) -> Dictionary: return NOTES.get(id, {"title": id.capitalize(), "body": ""})
static func talk(role: String) -> String: return str(TALK.get(role, "The Brotherhood's tally holds through frost and dark."))
