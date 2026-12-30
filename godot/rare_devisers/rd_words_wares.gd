extends RefCounted
## HOUSE OF THE RARE DEVISERS WARES, OUTFITTING STORE & LORE (2026-12-30).
## Visitor Voice: A Chartered Artificer-Inspector & HM-04 Co-Cataloguer checking the Bore-to-Stair
## Royal Licence Gate, the 20% Royal Fifth assay scales, and summer Godshearth expedition stores.

const WHO := "A Chartered Artificer-Inspector at Theodiga's Bore to Stair"
const PRE := ""
const STORES := {}
const BROUGHT: Array[String] = ["rd_licence_warrant", "rd_moonglass_loupe", "rd_hm04_docket"]

const ITEMS := {
	"rd_licence_warrant": {
		"n": "Sultan's Royal Bore-Licence Warrant", "kg": 0.16, "val": 0, "tag": "quest",
		"note": "Countersigned by the Sultanate Diwan and Arch-Deviser Sar-Aliwiya Do: grants passage past the Corrugated Gate into the Nine-Lamp Stretch.",
	},
	"rd_moonglass_loupe": {
		"n": "Achromatic Moonglass Assay Loupe", "kg": 0.12, "val": 0, "tag": "quest",
		"note": "Triplet lens ground on the Devising Floor for reading micron-etched pre-Cataclysm serial numbers.",
	},
	"rd_hm04_docket": {
		"n": "HM-04 Saffron Provenance Docket", "kg": 0.08, "val": 0, "tag": "clue",
		"note": "Co-cataloguing ledger sheet shared between the Rare Devisers and Theodiga's HM-04 History Monks.",
	},
	"rd_cold_lamp": {
		"n": "Devisers' Cold Moonglass Bad-Air Lamp", "kg": 1.40, "val": 28, "tag": "device",
		"note": "Burns zero oxygen and never dims in stale arcology or lava-tube choke-damp.",
	},
	"rd_precision_lens": {
		"n": "Ground Moonglass Objective Lens", "kg": 0.45, "val": 24, "tag": "craft",
		"note": "Polished on Theodiga's line-shaft lathes for survey theodolites and Rainbow Temple heliographs.",
	},
	"rd_godshearth_wax": {
		"n": "Godshearth Summer-Expedition Wax Block", "kg": 2.00, "val": 14, "tag": "trade",
		"note": "Thermosynthetic caldera wax hauled down by summer Deviser parties and taxed at 10%.",
	},
	"rd_ancient_relay": {
		"n": "Assayed Pre-Cataclysm Ceramic Relay (Fifth Paid)", "kg": 0.80, "val": 42, "tag": "relic",
		"note": "Stamped with both the Sultan's 20% Royal Fifth mark and HM-04's saffron provenance seal.",
	},
}

const OUTFITTING_SHOP: Array[Dictionary] = [
	{"id": "rd_cold_lamp",      "good": "lenses",   "kg": 1.4, "name": "Devisers' Cold Moonglass Bad-Air Lamp",          "price": 28},
	{"id": "rd_precision_lens", "good": "lenses",   "kg": 0.5, "name": "Ground Moonglass Objective Lens",                "price": 24},
	{"id": "rd_godshearth_wax", "good": "wax",      "kg": 2.0, "name": "Godshearth Summer-Expedition Wax Block",         "price": 14},
	{"id": "rd_ancient_relay",  "good": "rarities", "kg": 0.8, "name": "Assayed Pre-Cataclysm Ceramic Relay (Fifth Paid)","price": 42},
]

const CHESTS := {
	"bore_salvage_chest": {
		"title": "Bore-Mouth Assayed Salvage Crate",
		"items": [{"id": "rd_cold_lamp", "n": 1}, {"id": "rd_godshearth_wax", "n": 1}],
	},
}

const NOTES := {
	"portal_line": {
		"title": "The Inlaid Brass Jurisdictional Line & Salvager Weigh-Gantry",
		"body": "Set flush across the canyon-floor cobbles six metres west of the Guildhouse arch runs a gleaming brass bar. Theodiga's independent Salvagers haul scrap carts down from the Great Dam levels right up to this brass edge — and not one finger's breadth across it. Beyond the bar begins the House of the Rare Devisers' Royal Bore Licence.",
	},
	"charter_stele": {
		"title": "Royal Fifth & Bore-to-Stair Charter Stele",
		"body": "Incised in canonical Xanadui abugida beneath the Sultanate seal: 'Twenty percent (the Royal Fifth) on all pre-Cataclysm rarities drawn from the Bore to Stair or the Godshearth ruins; ten percent on bulk sulfur, scrap, and caldera wax; co-cataloguing guaranteed to the Saffron Order (HM-04).'",
	},
	"rail_turntable": {
		"title": "Narrow-Gauge Bore Haulage Turntable",
		"body": "Cast-iron flange rails emerge straight out of the east cliff portal onto a greased bronze turntable, routing heavy scrap bogies south to the Assay Rotunda and north to the Clockwork Devising Floor.",
	},
	"nine_lamp_stretch": {
		"title": "The 6.5 m Pre-Cataclysm Bore to Stair & The Nine-Lamp Stretch",
		"body": "Past the corrugated iron Royal Licence Gate, Theodiga's rough limestone vanishes abruptly into seamless satin-white pre-Cataclysm ring segments thirteen metres across — bored straight through the mountain range toward Stair on the far side.\n\nNine cold teal-white moonglass bulkhead lamps hang at exact five-point-two-metre intervals down the worked gallery. Beyond the ninth lamp lies the sealed inner bulkhead and miles of unlit ancient transit tube.",
	},
	"anemometer": {
		"title": "Brass Bore-Draught Anemometer",
		"body": "Four tiny spun-copper cups whirl steadily in a cool, bone-dry east wind breathing out of the mountain heart — proving the ancient bore still reaches all the way through to the high Stair scarp.",
	},
	"fifth_scales": {
		"title": "Relic Assay & Sultan's 20% Royal Fifth Precision Balance",
		"body": "Under the fourteen-metre copper-and-moonglass dome, a Sultanate Mint Assessor and a Senior Deviser weigh ceramic relays against certified silver qud weights: four parts to the House, one exact fifth to the Imperial Treasury at Erehwon's Citadel.",
	},
	"artificer_bench": {
		"title": "Master Artificer's Clockwork & Moonglass Devising Bench",
		"body": "Driven by overhead leather belts from the line-shaft, brass collets polish dark moonglass blanks beside half-assembled cold bad-air lanterns destined for Strongbow's lower levels.",
	},
	"hm04_press": {
		"title": "HM-04 Saffron History Monk Co-Cataloguing Press (+5.6 m)",
		"body": "From this quiet mezzanine overlooking the Assay Rotunda, two Saffron monks from Theodiga's HM-04 house copy every legible pre-Cataclysm serial plate into duplicate ledgers for Longsong before stamping safe artifacts in saffron wax.",
	},
	"conclave_map": {
		"title": "Arch-Deviser's Conclave Table & Bore-to-Godshearth Relief (+5.6 m)",
		"body": "Seven bronze chairs surround a relief model linking Theodiga's Great Dam, the east-cliff Bore to Stair, and the summer sulfur trails climbing south toward God's Hearth.",
	},
}

const TALK := {
	"arch_deviser": "Sar-Aliwiyā Dõ taps a gleaming white-alloy ring sample: 'The Salvagers strip broken girders off the Dam face; we steward what still remembers how to think. Pay the Sultan his clean Fifth, let BrotherHM-04 copy the serial plate, and keep unlicensed hands out of the Nine-Lamp Stretch.'",
	"deviser_artificer": "Cold moonglass lamps never eat a miner's air — Strongbow's arcology wardens buy every crate we grind before winter.",
	"mint_assessor": "I sit here on behalf of the Xanadu Sultanate Diwan. Twenty percent on rarities, ten on scrap and Godshearth sulfur — every qud reconciled before a crate rides down to Erehwon's D7 Fondaco.",
	"hm04_monk": "Longsong's treaty with the House is simple: the Devisers keep the profit, the Sultan keeps his Fifth, and HM-04 keeps the memory — and seals anything that ought never be switched on twice.",
	"salvager_hauler": "See that brass strip in the cobbles? My crew hauls three hundred kilos of dam-plate right up to it, collects honest silver qud at the gantry, and leaves the spooky white tunnel to the licensed coats!",
	"bore_askari": "Papers and Royal Licence at the corrugated gate, Inspector. Nine lamps lit, cold dry wind from Stair, zero unauthorized entries on my watch.",
}


static func register(_mats: RefCounted) -> void: pass
static func furnish(_z: Node3D) -> void: pass
static func open_up(_zones: Dictionary, _wood: Variant) -> void: pass
static func lay(_z: Node3D, _id: String, _n: int, _at: Vector3, _yaw: float, _sub := "", _up := Vector3.UP) -> void: pass
static func item(id: String) -> Dictionary: return ITEMS.get(id, {})
static func of(_zid: String) -> Array: return []
static func hint(_zid: String, _prompt: String, _p: Vector3) -> Dictionary: return {}
static func note(id: String) -> Dictionary: return NOTES.get(id, {"title": id.capitalize(), "body": ""})
static func talk(role: String) -> String: return str(TALK.get(role, "Precision in brass, caution in white alloy."))
