extends RefCounted
## GIHON FORBIDDEN CITY, IMPERIAL MINT & HEIR'S PALACE WARES, STARTING BAG & CHESTS (2026-12-30).
## Strict Opt-In Role-Flag Contract: ordinary travelers arrive with only a standard assay reference
## weight, jeweler's opal loupe, and outer-gate traveler's pass — NEVER presuming Heir's summons
## or private Mint auditor authority unless the matching KQuestFlags role flag is active!

const ITEMS := {
	"gm_master_qud_weight": {
		"n": "Standard 4.00 g Brass Qud Reference Weight", "kg": 0.01, "val": 0, "tag": "tool",
		"note": "Calibrated 4.00 g brass standard used by merchants and moneychangers across Lake Qiblai to test gold quds (250 quds/kg, 20 quds = 1 Izani Talent).",
	},
	"gm_opal_loupe": {
		"n": "Jeweler's Lightwall Opal Loupe", "kg": 0.06, "val": 25, "tag": "tool",
		"note": "Horn-rimmed brass lens for inspecting Lightwall fire-opal veins and testing gold qud edge milling.",
	},
	"gm_gate_pass": {
		"n": "North Gate Public Assay Pass", "kg": 0.02, "val": 0, "tag": "pass",
		"note": "Waxed clay visitor tally issued at the North Slate-Moat Barbican admitting travelers to the Parade Court and public Coin-Exchange Cloister.",
	},
	"gm_struck_qud": {
		"n": "Freshly Struck 4 g Sovereign Gold Qud", "kg": 0.004, "val": 100, "tag": "currency",
		"note": "Gleaming 4.00 g sovereign gold qud stamped at Gihon's screw-press with the Solar Fifth seal and crisp milled rim.",
	},
	"gm_clipped_blank": {
		"n": "Under-Weight 3.7 g Clipped Gold Blank", "kg": 0.004, "val": 0, "tag": "clue",
		"note": "Recovered from the Blank-Cutter waste tray: shaved 0.30 g short of the 4.00 g sovereign standard — punishable by Strongwall PL-07 penal mines.",
	},
	"gm_gorget_tooth": {
		"n": "Loose Hammered Bronze Gorget Tooth", "kg": 0.03, "val": 0, "tag": "clue",
		"note": "Found wedged beside the clipped blank inside the Mint's Blank-Cutter scrap tray. Matches the serrated collar emblem of The Goldclaws (Ghol-Kalos).",
	},
	"gm_lightwall_opal": {
		"n": "Assessed Lightwall Fire-Opal Cabochon", "kg": 0.04, "val": 140, "tag": "gem",
		"note": "Iridescent blue-amber opal from Lightwall's southern mines, weighed for the Sultan's Fifth (20%) assessment.",
	},
	"gm_clean_ingot_bar": {
		"n": "Strongwall Clean-Smelt Gold Bar (250 g)", "kg": 0.25, "val": 620, "tag": "bullion",
		"note": "Alluvial-washed, clean-crucible smelted Strongwall gold certified under Gihon's Zero-Mercury Purity Seal.",
	},
	"gm_white_lily_tea": {
		"n": "White Lily Monastery Blossom Tea Tin", "kg": 0.20, "val": 32, "tag": "trade",
		"note": "Fragrant highland tea brewed inside the Heir's Chahar-Bagh pavilion by envoys of Gihon's daughter monastery.",
	},
	"gm_cipher_slip": {
		"n": "Golden Tears Red-Cord Dispatch Slip", "kg": 0.01, "val": 0, "tag": "clue",
		"note": "Numeric pigeon tally from the upper dovecote tracking Goldclaw ambush timings along the Strongwall-Gihon bullion road.",
	},
}

const STARTING_BAG: Array[Dictionary] = [
	{"id": "gm_master_qud_weight", "n": 1},
	{"id": "gm_opal_loupe", "n": 1},
	{"id": "gm_gate_pass", "n": 1},
]

const CHESTS := {
	"assay_exchange_box": {
		"title": "Public Assay & Exchange Counter Box",
		"items": [
			{"id": "gm_struck_qud", "n": 2},
			{"id": "gm_white_lily_tea", "n": 1},
		],
	},
	"mint_die_chest": {
		"title": "Foundry Planchet & Die Strongbox",
		"items": [
			{"id": "gm_struck_qud", "n": 3},
			{"id": "gm_clean_ingot_bar", "n": 1},
		],
	},
	"pyx_treasury_chest": {
		"title": "Triple-Key Imperial Pyx & Opal Chest",
		"items": [
			{"id": "gm_struck_qud", "n": 4},
			{"id": "gm_lightwall_opal", "n": 2},
		],
	},
	"tears_courier_chest": {
		"title": "Golden Tears Cipher & Pigeon Ledger Box",
		"items": [
			{"id": "gm_cipher_slip", "n": 1},
			{"id": "gm_white_lily_tea", "n": 1},
		],
	},
}

const EXCHANGE_SHOP: Array[Dictionary] = [
	{"id": "gm_struck_qud", "name": "Freshly Struck 4 g Gold Qud (Mint Issue)", "price": 20, "stock": 12},
	{"id": "gm_white_lily_tea", "name": "White Lily Monastery Blossom Tea Tin", "price": 12, "stock": 6},
	{"id": "gm_lightwall_opal", "name": "Certified Lightwall Fire-Opal Cabochon", "price": 65, "stock": 4},
	{"id": "gm_opal_loupe", "name": "Spare Jeweler's Brass Opal Loupe", "price": 15, "stock": 4},
]

const PRE := ""
const BROUGHT: Array[String] = ["gm_master_qud_weight", "gm_opal_loupe", "gm_gate_pass"]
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
