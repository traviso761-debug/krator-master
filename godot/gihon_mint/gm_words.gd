extends RefCounted
## GIHON FORBIDDEN CITY, IMPERIAL MINT & HEIR'S PALACE NOTES & ROLE-GATED DIALOGUE (2026-12-30).
## Adheres strictly to spec_core_quest_role_flags.md & core/quest/roles/gihon-forbidden-mint.json:
##   - Every role-gated NPC (heir_chamberlain, master_assayer, garrison_captain) has BOTH an
##     ordinary generic-stranger fallback line (default when flags = {}) AND a role-active line
##     unlocked ONLY when KQuestFlags.can_trigger(gate_id) is true!
##   - Zero internal code identifiers in diegetic prompts or captions!

const WHO := "A traveler inside Gihon's moated Forbidden City, carrying a calibrated 4.00 g brass weight and an opal loupe."

const NOTES := {
	"north_barbican_winch": {
		"title": "North Slate-Moat Drawbridge & Portcullis Winch",
		"body": "Heavy iron chains wind over two dark-slate drums above the ten-metre moat. Armored bullion ox-wagons from Strongwall and Lightwall must halt under the Crimson Pishtaq while the askari count every stamped seal before the portcullis rises.",
	},
	"musketeer_standard": {
		"title": "Sixty Hired Northern Musketeers' Drill Standard",
		"body": "Beside the six hundred askari of the Gihon garrison stand sixty hired northern riflemen paid straight from the Heir's privy purse. Their matchlocks and flintlocks guard every wagon between Lake Qiblai and the southern valleys.",
	},
	"coin_exchange_counter": {
		"title": "Public Coin-Exchange Cloister",
		"body": "Beneath the cool travertine arcade, traveling factors weigh foreign silver and merchant dust against Gihon's standard 4.00-gram sovereign gold quds — twenty quds to one Izani Talent, two hundred fifty to the kilogram.",
	},
	"fifth_bullion_scale": {
		"title": "Sultan's Fifth (20%) Bullion & Opal Assay Balance",
		"body": "Under a piercing shaft of tropical daylight, agate knife-edges sever the Sultan's exact twenty-percent Fifth from every tray of Strongwall alluvial gold and Lightwall fire-opals. A clean balance strikes the Trial-of-the-Pyx bell heard across both Mint and Palace.",
	},
	"magistrate_tribunal": {
		"title": "Mint Magistrate's Penal Sentencing Bench",
		"body": "Carved dark cedar rises over a stark iron dock. Clipping even a fifth of a gram from a sovereign qud blank carries one fixed sentence in Gihon: iron collars and lifelong labor in Strongwall's deep penal mines.",
	},
	"rolling_mill": {
		"title": "Stage One — Gold Strip Rolling Mill",
		"body": "Belt-driven from the oil-licence dynamo behind the south wall, twin burnished brass rollers press cast Strongwall gold ingots into uniform coin-gauge ribbons without losing a grain of metal.",
	},
	"blank_cutter": {
		"title": "Stage Two — Coin Blank Cutter & Waste Tray",
		"body": "A weighted fly-punch shears gleaming 4.00-gram round planchets from rolled gold strip. Tucked secretly beneath the brass shavings in the scrap tray lie a shaved 3.70-gram counterfeit blank and one loose serrated tooth broken off a bronze gorget — proof that the Goldclaws have eyes inside the Mint.",
	},
	"annealing_furnace": {
		"title": "Stage Three — Clean-Smelt Crucible & Annealing Furnace",
		"body": "Hard charcoal roars under leather bellows to soften gold planchets before striking. An embossed copper purity plaque bolted beside the hearth certifies clean alluvial washing and pure crucible smelting — zero quicksilver amalgamation anywhere in Gihon.",
	},
	"blanching_vats": {
		"title": "Stage Four — Citric & Salt Blanching Vats",
		"body": "Perforated copper baskets dip warm annealed gold blanks into steaming salt-and-citric pickle baths, lifting away dark hearth scale until every disc gleams pure sovereign yellow.",
	},
	"qud_screw_press": {
		"title": "Stage Five — Sovereign Gold Qud Screw-Press",
		"body": "Lead-weighted bronze fly-bars whip down a triple-start screw with a floor-shaking THUNK-CLINK, stamping the Solar Fifth seal onto each 4.00-gram qud. Freshly counted coin bags slide directly down the armored iron chute through a metre of solid slate into the subterranean Bullion Vault below.",
	},
	"oil_dynamo": {
		"title": "Eight-Percent Oil-Licence Dynamo & Arc Switchboard",
		"body": "A chugging riveted dynamo licensed under the Sultan's eight-percent oil charter turns the Mint's overhead belt shafts and feeds bright electric arc-lamps for late-night striking shifts.",
	},
	"bullion_cages": {
		"title": "Subterranean Strongwall Gold Ingot Cages",
		"body": "Four metres beneath the Mint floor — yet still forty-seven metres above Lake Qiblai in bone-dry carved slate — iron cages hold stacked bars of Strongwall gold and freshly dropped coin sacks from the press chute overhead.",
	},
	"countermark_anvil": {
		"title": "Master Assayer's Countermark Stamping Anvil",
		"body": "A hardened steel countermark punch rests beside the subterranean bullion tally desk. Every verified Trial-of-the-Pyx planchet receives Gihon's countermark before the Heir's Chamberlain will recognize an outside audit.",
	},
	"vault_alarm_bell": {
		"title": "Subterranean Vault Bronze Alarm Bell",
		"body": "A heavy braided cord runs from this cast-bronze bell up through a slate chase to the Muster Parade Court. One pull brings askari spears and northern musketeers running double-time to seal the stairwell.",
	},
	"pyx_opal_chest": {
		"title": "Lightwall Fire-Opals & Triple-Key Imperial Pyx",
		"body": "Backlit trays of black velvet display four hundred eighty kilograms a year of shimmering Lightwall opals beside the triple-locked Imperial Pyx Chest holding sample quds from every quarterly striking.",
	},
	"heir_inner_screen": {
		"title": "Ceremonial Carved-Cedar Inner Screen",
		"body": "Intricate Moorish-Xanadui cedar latticework divides the public terrace from the Sultan's Heir's Sovereign Audience Hall. The Chamberlain admits noble envoys, summoned guests, Orchard laureates, and auditors bearing a verified Mint countermark.",
	},
	"heir_throne_diwan": {
		"title": "Sultan's Heir's Sovereign Audience Diwan",
		"body": "Beneath a soaring turquoise bannai dome and crimson-saffron silks, the newly established seat of the Sultan's Heir commands Gihon directly — anchoring the dynasty over the gold and opal artery of Lake Qiblai.",
	},
	"heir_dual_desk": {
		"title": "The Heir's Dual Desks — Poetry & Debasement Ledgers",
		"body": "Two cedar desks face each other in the quiet Privy Study: one crowded with palace verse, an inlaid music-box, and White Lily porcelain teacups; the other spread with coin-weight charts, musketeer payrolls, and a brass scale balancing a single 4.00-gram qud.",
	},
	"sultanate_relief_map": {
		"title": "Grand Relief Map of Lake Qiblai & the Southern Valleys",
		"body": "Carved marble and gilt wire trace the bullion road from Strongwall and Lightwall down to Gihon's moated citadel, and onward across Lake Qiblai's forty-eight-kilometre barge run to The Landing.",
	},
	"sky_bridge_overlook": {
		"title": "Sovereign Sky-Bridge & Louvered Mint Overlook",
		"body": "Suspended seven and a half metres above the Parade Court, gilded cedar louvers let the Sultan's Heir stand unseen in cool shade while watching the roaring screw-press stamp Strongwall gold directly below.",
	},
	"chahar_bagh_fountain": {
		"title": "Chahar-Bagh Lotus Cooling Fountain & Badgir Sluice",
		"body": "Four marble rills carry chilled cistern water across the sunlit garden beneath date palms and wind-catcher downdrafts, breaking the thirty-one-degree tropical heat of the rift floor.",
	},
	"envoys_tea_pavilion": {
		"title": "White Lily & Violet Storm Envoys' Tea Pavilion",
		"body": "Envoys from Gihon's two daughter monasteries pour pale blossom tea beneath shaded alabaster arches, counseling the Heir on keeping the Sultan's Fifth fair enough to starve bandit sympathy in the hills.",
	},
	"commandant_war_map": {
		"title": "Commandant's Strongwall-Gihon Goldclaw Campaign Map",
		"body": "Red charcoal circles mark three ambushed bullion wagons along the southern road — and beside them, a hurried sketch of a serrated bronze gorget missing one tooth, the token of the Goldclaws' Recurrent Interdictor.",
	},
	"tears_cipher_tray": {
		"title": "Golden Tears Cipher Wheel & Captured Bronze Gorget",
		"body": "Inside this blind-shuttered dark-slate chancellery, obsidian desks and red cords map convoy departure schedules. On black velvet sits a real hammered bronze Goldclaw gorget recovered outside the southern mines — missing one exact tooth.",
	},
	"courier_dovecote": {
		"title": "Golden Tears Upper Courier Dovecote",
		"body": "Wooden nesting tiers murmur with carrier pigeons arriving from Lightwall, Strongwall, and The Landing. Coded numeric slips track every bullion barge and road patrol across the southern shore.",
	},
	"rampart_walk_view": {
		"title": "Guarded Treasury Curtain Rampart Walk",
		"body": "Seven and a half metres above the slate moat, crenelated gun-ports command sweeping views north across Gihon's dark-slate rooftops to sapphire Lake Qiblai and south toward the Strongwall mountain passes.",
	},
}

## Exact dialogue keys referenced in core/quest/roles/gihon-forbidden-mint.json!
const DIALOGUE := {
	# Gate 1: gihon.heir_private_audience (npc:heir_chamberlain)
	"chamberlain_generic_traveler":
		"Peace to your road, traveler. The Sovereign Audience Hall behind this cedar screen is reserved for summoned guests, noble houses, and verified officers of the Mint. You are welcome in the public Assay Court and Coin-Exchange Cloister across the yard.",
	"chamberlain_audience_grant":
		"Your credentials and seal stand in good order — step freely past the carved screen. The Sultan's Heir is holding court beneath the turquoise dome, and the Privy Map Gallery above awaits your inspection.",

	# Gate 2: gihon.mint_bullion_audit (npc:master_assayer)
	"assayer_generic_visitor":
		"Keep behind the brass rail, friend. The bullion scales and subterranean vault ledgers are sealed to the public — ordinary visitors may change coin at the cloister window outside.",
	"assayer_bullion_audit":
		"Your audit warrant is logged in the ledger. The Fifth Assay Balance is unlatched for your 4.00-gram reference weight, the screw-press stands ready for a trial planchet strike, and the subterranean vault grille is open to your tally.",

	# Gate 3: gihon.askari_garrison_dispatch (npc:garrison_captain)
	"captain_generic_gate_check":
		"Keep your pass visible under the Crimson Pishtaq, traveler. Watch your baggage on the southern road — the hills have grown restless since the last bullion convoy.",
	"captain_strongbow_dispatch":
		"Strongbow's wax is unbroken — hand over the border tally. The Commandant needs your road timings immediately; the Goldclaws struck two days nearer the river than our scouts expected.",

	# Fugitive lockout warning (when event.gihon_mint_fugitive is active!)
	"fugitive_warning":
		"Stand back from the seal! Word has come down that you tampered with unsealed Mint bullion — all private halls, audit ledgers, and garrison dispatches are closed to you until the Magistrate clears your name.",

	# Ambient role dialogues for non-gated citizens
	"heir":
		"Gihon is no longer a distant border vault — every 4-gram qud struck across this yard keeps the Sultanate honest. Watch both the scales and the men who read them.",
	"courtier":
		"Since the Heir moved court down from the northern keep, the badgir towers and marble water channels run day and night against the tropical heat.",
	"monk_white":
		"White Lily counsels patience and clean weights. A coin shaved in secret rots trust faster than any bandit raid on the Strongwall road.",
	"monk_violet":
		"Violet Storm keeps watch on the passes. Tell the Heir's Chamberlain if you find who leaks wagon departure hours from inside these walls.",
	"mint_smith":
		"Clean alluvial gold and charcoal fire — not a drop of quicksilver touches our vats. Mind the screw-press fly-bars when the oil dynamo kicks up speed.",
	"engineer":
		"Eight percent oil licence keeps the rollers spinning after sunset. When the furnace roars and the press strikes together, you can feel it in your boots.",
	"askari":
		"Stay clear of the bullion wagon lane and keep clear of the vault alarm cord unless you mean to rouse the whole curtain wall.",
	"musketeer":
		"Sixty northern rifles on the Heir's payroll, dry powder in every horn. Give us clear fire-lanes along the rampart walk and no Goldclaw band takes a single bar.",
	"tears_clerk":
		"You saw nothing behind the cedar shutters, traveler. Only pigeon tallies and ink — unless you brought something bronze that belongs on our velvet tray.",
	"wagoner":
		"Four days down from Strongwall with armed rifles on both flanks, and now the Assessors take the Sultan's clean Fifth before we even unyoke the oxen.",
	"petitioner":
		"I only brought dust to change for honest quds at the public cloister — I want no business near the Magistrate's sentencing bench.",
}


static func note(id: String) -> Dictionary:
	return NOTES.get(id, {"title": "Gihon Forbidden City", "body": "Dark Gihon slate warmed by equatorial sun and cooled by palace marble rills."})


static func talk(key: String) -> String:
	return str(DIALOGUE.get(key, "Peace on your road inside Gihon's Forbidden City."))


static func of(_zid: String) -> Array:
	return []


static func hint(_zid: String, _prompt: String, _at: Vector3) -> Dictionary:
	return {}
