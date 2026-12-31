extends RefCounted
## THE LANDING DOCKYARDS & QUAY TEXT, DIEGETIC NOTES & ROLE-FLAG DIALOGUE (2026-12-30).
## Strict Rule: Zero internal code identifiers in any player-facing text or UI prompt.
## Strict Opt-In Role-Flag Contract: Default (flags = {}) returns generic dockside dialogue;
## role-gated lines fire ONLY via core/quest/roles/landing-dockyards.json!

const NOTES := {
	# Zone I: south_pier
	"wharf_crane": {
		"title": "Opal & Bullion Wharf Derrick (Berth Two)",
		"body": "Heavy tarred-timber derrick braced with forged iron plates and a basalt counterweight crib. Its chained sling hangs straight above the moored forty-eight-kilometre Gihon bullion barge, hoisting an iron-strapped Sultan's Fifth coffer toward the Customs hand-truck.",
	},
	"mooring_capstan": {
		"title": "Pierhead Bronze-Capped Mooring Capstan",
		"body": "Hourglass-worn oak and bronze drum grooved deep by decades of hemp hawsers straining against the cataract outflow current from the western gorge.",
	},
	"flag_hoist": {
		"title": "Harbour Entry Signal-Flag Mast",
		"body": "Braided halyards flying colored woven pennants visible across Lake Qiblai: turquoise for clear berth, saffron for armed bullion convoy priority, and crimson for cataract monsoon surge.",
	},
	"gihon_barge": {
		"title": "Moored Gihon Bullion & Opal Barge",
		"body": "Twenty-two metres of double-planked Timbar hardwood riding heavy in the harbor swell — carrying four-fifths of Strongwall's gold bullion and Lightwall's moonglass and opals across Lake Qiblai.",
	},

	# Zone II: lighthouse_tower
	"lighthouse_beacon": {
		"title": "South Pierhead Fresnel Oil-Beacon Lens (+18.5 m)",
		"body": "Nested concentric rings of polished Tungang glass and burnished brass rotating smoothly over a multi-wick Qiblai mineral-oil reservoir. Its sweeping amber beam guides barges past the cataract shoals and signals the twin North Pier lighthouse across the channel.",
	},
	"tide_gauge": {
		"title": "Under-Pier Monsoon High-Water & Cataract Gauge",
		"body": "Embossed bronze depth markers bolted straight into wet river-basalt beneath the pier arches: calm Lake Qiblai level at zero, peak summer flood at one-point-eight metres, and the scarred high-water notch at two-point-six metres when the cataract spilled over the old south mole.",
	},
	"smuggler_lantern": {
		"title": "Lower-Quay Blue-Glass Signal Lantern",
		"body": "A hooded brass harbour lantern fitted with a pane of thick blue-tinted glass on a damp basalt bollard beside the moored covert skiff. Its flame burns low beneath the shadow of the under-pier stone arches.",
	},
	"sluice_vault": {
		"title": "Pierhead Sub-Lighthouse Signal & Cable Vault",
		"body": "Cool salt-and-silt-scented masonry chamber directly under the lighthouse base, housing spare brass oil-feed pumps, heavy mooring chains, and the stone stairwell rising straight into the beacon vestibule.",
	},

	# Zone III: customs_escrow
	"assay_balance": {
		"title": "Customs Bullion & Opal Assay Balance",
		"body": "A tall twin-pan brass beam scale set beneath the northern wind-catcher shaft, flanked by stamped four-gram gold qud test weights and dark touchstones for proving Strongwall ingots and Lightwall opals.",
	},
	"badgir_crank": {
		"title": "Water-Basin Wind-Catcher Louver Crank",
		"body": "Geared bronze rack adjusting the tall timber baffles inside both wind-catcher shafts overhead. Turning the louvers drives cool lake air straight down over the sunken wet limestone basins, cutting the brutal equatorial Rift heat by ten degrees.",
	},
	"manifest_vault": {
		"title": "Locked Manifest Vault & Treasury Escrow Strongroom",
		"body": "Double iron-barred masonry strongroom reinforced with thick ashlar cheeks and watched continuously by hired northern musketeers. Inside stand iron-strapped gold qud coin chests and a second Sultan's Fifth opal coffer awaiting the armed portage escort to Qiblai.",
	},
	"customs_desk": {
		"title": "Harbormaster's Wharfage & Ferry Tally Counter",
		"body": "Oiled teak counter spread with brushed Tocharian cargo tallies, wax seals, and public ferry schedules crossing Lake Qiblai toward the Alph hamlets and Gihon.",
	},

	# Zone IV: harbour_warehouses
	"warehouse_trade": {
		"title": "Harbour Board Bonded Cargo Trade Counter",
		"body": "Wide timber-trussed warehouse aisle where all four Lake Qiblai trunk flows converge: Timbar rainforest hardwood, Rift salt, iron bars, Wibhar silk, crimson saffron, pine pitch, hemp cordage, and Sultan's-licence lamp oil.",
	},
	"oil_manifold": {
		"title": "Qiblai Licence Fuel-Oil Drum Manifold",
		"body": "Riveted iron mineral-oil drums stored behind thick brick fire-sand walls and bronze decanting cocks, feeding the Twin Pierhead Lighthouses and every licensed lake freighter.",
	},
	"timbar_stacks": {
		"title": "Seasoned Timbar Rainforest Hardwood Stacks",
		"body": "Six hundred tonnes a year of dense, rot-proof heartwood floated across from southeast Lake Qiblai — squared and sticker-stacked beneath louvered eaves to season before keel-framing.",
	},

	# Zone V: portage_serai
	"dispatch_bell": {
		"title": "Portage Head Convoy Dispatch Bell",
		"body": "Heavy cast-bronze muster bell hanging in a carved cedar belfry beside the Serai watering trough. Its clear ring summons ox-wagon teamsters and northern musketeer escorts for the steep twenty-two-kilometre climb up to Qiblai.",
	},
	"wagon_forge": {
		"title": "Portage Wagon Axle & Iron-Tire Forge",
		"body": "Stout charcoal forge and anvil beside the wagon corrals where wheelwrights shrink red-hot iron tires onto double-braked oak mountain wheels built to survive the Rift portage grade.",
	},
	"taproom_hearth": {
		"title": "Boatmen's Taproom Tea Samovar & Arrack Casks",
		"body": "Warm oil-lit corner of the Waterfront Serai where barge pilots, rope-walkers, and mountain teamsters trade cataract weather warnings over spiced tea and cold river-melon.",
	},

	# Zone VI: graving_drydock
	"drydock_pump": {
		"title": "Graving Drydock Sluice & Capstan Bilge-Pump",
		"body": "Heavy timber-arm capstan geared to twin leather-valved bilge pistons above the drained stone basin. Hauling the bars round pumps the flooded western sump culvert dry beneath the timber coping.",
	},
	"barge_hull": {
		"title": "Drydocked Lake Cargo Barge Garboard Seam",
		"body": "Eighteen metres of scarred Timbar hull propped high on oak keel-blocks and diagonal bilge-shores inside the drained masonry dock. Starboard garboard strakes stand freshly adzed and ready for hot pine pitch and oakum.",
	},
	"sump_coffer": {
		"title": "Hidden Smashed Fifth Coffer in the Pump-Cellar",
		"body": "Shoved deep behind wet Timbar planks in the drained bilge sump: a third iron-strapped Gihon Fifth coffer — identical to those on the pier crane and in the strongroom, except its iron hasp has been snapped clean off and a chalked three-claw tally lies wedged beneath the lid.",
	},

	# Zone VII: shipwright_yards
	"steam_box": {
		"title": "Hardwood Hull-Plank Steam-Box Valve",
		"body": "Long iron-banded cedar chest fed by a brick boiler underneath. Opening the brass release valve sends billowing white steam across freshly sawn Timbar strakes so shipwrights can bend them around tight hull bows without splitting.",
	},
	"pitch_kettle": {
		"title": "Boiling Pine-Pitch Caulking Kettle",
		"body": "Broad cast-iron cauldron bubbling gently with glistening black pine resin over a glowing amber charcoal grate, scenting the whole west slipway with hot tar and cedar shavings.",
	},
	"launch_slipway": {
		"title": "Greased Timber Launch Slipway & Framed Skiff",
		"body": "Twin tallow-greased keel skids sloping toward the west harbor cove, cradling a newly ribbed Lake Qiblai fishing craft smelling sharp of fresh-planed heartwood.",
	},

	# Zone VIII: sail_cordage_loft
	"rope_walk_jack": {
		"title": "Forty-Four-Metre Hemp Rope-Walk Twisting Jack",
		"body": "Geared wooden multi-hook twisting frame anchored at the west end of the breezy upper loft. Cranking its handle lays three taut raw hemp yarns forty-four metres down the gallery into a single hawser strong enough to hold a bullion barge.",
	},
	"chart_table": {
		"title": "Harbourmaster's Lake Qiblai & Cataract Chart Table",
		"body": "Wide louvered chart desk overlooking the drydock and twin piers, weighted with brass calipers over oiled vellum soundings from the Alph mouth, Timbar timber cove, Gihon forty-eight kilometres away, and the jagged cataract rocks to the west.",
	},
	"lateen_sail": {
		"title": "Chalked Lateen Canvas Sail on the Loft Floor",
		"body": "Broad panels of unbleached cotton sailcloth pinned flat across dark oiled timber planks under zebra stripes of tropical louver light, stitched with waxed twine and brass grommets.",
	},
}

## Strict Opt-In Role-Flag Dialogue keyed to core/quest/roles/landing-dockyards.json!
const GATED_TALK := {
	# Gate 1: landing.harbormaster_sealed_manifest (npc:harbormaster)
	"harbormaster_generic_passenger":
		"Welcome to The Landing, traveler. Public Lake Qiblai ferries depart from the west apron after the morning cataract mist clears — buy your passage tally at the bonded counter, and keep clear of the bullion crane sling.",
	"harbormaster_sealed_manifest_audit":
		"Your sealed customs warrant is in order — step straight through to the Manifest Vault. Strongwall's bullion bars checked four ounces light on last Tarsde's barge, and a night launch charter stands ready under the North Pier once you sign the private slipway audit.",

	# Gate 2: landing.shipwright_keel_council (npc:master_shipwright)
	"shipwright_generic_visitor":
		"Mind your footing around the slipway skids and active keel ropes, friend. You're welcome to watch the framing from the drydock cope rim, just leave the caulking mallets to the yard crew.",
	"shipwright_keel_council_briefing":
		"Good hands on that capstan — a true lake boatman knows a weeping garboard seam before the bilge rises! Climb down to the keel-pit hatch with me; I'll knock a third off your hull-resin and Timbar plank rate, and show you the split Fifth Coffer the pump uncovered.",

	# Gate 3: landing.contraband_quay_whisper (npc:lower_quay_boatman)
	"boatman_generic_fisherman":
		"Warm wind off the reeds today, stranger — perch and lake-catfish are running cheap by the pier root if you're hungry, though the cataract spray gets rough after sunset.",
	"boatman_coded_lantern_handover":
		"Two blinks on the blue glass under the second arch — you know the lower-quay signal. The covert crate is tarped under the skiff's forward thwart; wait till the lighthouse beam sweeps past the North Pier before pushing off.",
}

const ROLE_TALK := {
	"harbormaster":      "Welcome to The Landing, traveler. Public ferries leave from the west apron once the river mist lifts.",
	"customs_clerk":     "Every sack of salt, plank of Timbar timber, and oil drum pays wharfage under the wind-catchers here.",
	"askari":            "Keep the customs aisle clear, citizen. State cargo moves first whenever the south horn sounds.",
	"hired_musketeer":   "Northern contract — we guard the Sultan's Fifth from the barge sling straight up the twenty-two-kilometre portage road.",
	"master_shipwright": "Mind the keel ropes and hot pitch kettles along the west slipway, traveler.",
	"shipwright":        "Timbar heartwood bends sweet once the steam-box has had an hour with it — nothing rots slower in Lake Qiblai.",
	"caulker":           "Drive the oakum tight, ladle hot black pitch over the seam, and that barge won't take a cup of lake water all monsoon.",
	"sailmaker":         "Best breeze in the Rift blows right through these upper louvers — keeps the canvas dry while we twist forty-metre hawsers.",
	"stevedore":         "Watch your toes! Heavy Timbar logs and Qiblai oil drums rolling off the pier all morning.",
	"barge_pilot":       "Forty-eight kilometres from Gihon with a hull full of bullion — you learn to read every ripple off the cataract mouth.",
	"lighthouse_keeper": "Eighteen-and-a-half metres up the spiral steps, and every wick trimmed with clean Qiblai licence oil before dusk.",
	"lower_quay_boatman":"Just mending nets out of the sun beneath the pier arches, stranger — lake fish are running fair today.",
	"teamster":          "Double-braked iron tires and fresh oxen — the portage grade up to Qiblai breaks any soft axle.",
	"twohorns_factor":   "Two Horns counts every saffron tin and silk bolt before the wagons pull past the fifty-two-metre wall buffer.",
	"visiting_trader":   "Brought fresh rainforest hardwood from Timbar and orchard crates from the Alph hamlets — brisk trade at the quay today.",
}


const WHO := "A traveler arriving by Lake Qiblai launch at The Landing Dockyards"


static func of(_zid: String) -> Array:
	return []


static func hint(_zid: String, _prompt: String, _p: Vector3) -> Dictionary:
	return {}


static func note(id: String) -> Dictionary:
	return NOTES.get(id, {"title": "The Landing Dockyards & Quay", "body": "Mist rises off Lake Qiblai beneath the twin lighthouse piers."})


static func talk(role: String) -> String:
	return ROLE_TALK.get(role, "Fair crossing across Lake Qiblai, traveler.")


static func gated_talk(dialogue_key: String) -> String:
	return GATED_TALK.get(dialogue_key, "")
