extends RefCounted
## QIBLAI CONCESSION LORE & DIALOGUE (2026-12-30).
## Visitor Voice: A Saffron-Robed Tithe Auditor from Qiblai's History Monk Monastery (`HM-03`, Spoke 1)
## verifying the monastery's 1/8th share of the Prismarchy's 10% LC-06 oil tithe — and checking Borehole #47.

const WHO := "A Saffron Tithe Auditor from Qiblai's History Monk Monastery (HM-03)"

const NOTES := {
	"dipstick_meter": {
		"title": "Tithe Gate-Temple Dip-Stick Flowmeter & Borehole #47 Slip",
		"body": "You plunge your Saffron Dip-Gauge Rod into the glass-walled surge drum. Out of four hundred tonnes a year: twenty percent to the Sultan's licence carts, ten percent to the Eightfold Prismarchy — exactly one-eighth of which (five tonnes) lights the Saffron Monastery on Spoke 1 — and seventy percent left for Locus.\n\nPinned under a brass weight beside the ledger is a rejected assay slip: 'One egg-sized stone from Locus Rig #47; refused customs stamp — balance scale read 311 g at dawn and 312 g at dusk.'",
	},
	"lease_obelisk": {
		"title": "LC-06 Lease Boundary Obelisk & Two Rival Arc-Lamps",
		"body": "A weathered basalt obelisk crowned with a spent five-cone Starfish carbide bit marks the exact charter line. Look above the red-clay road: on the south post, the Geomancers' lamp hisses on pulsed kerosene with a halo of warm soot; five paces north, the Yuni Mission's lamp burns silent and crystal-clear off an insulated copper battery bus-bar. An entire continental cold war told in two streetlamps.",
	},
	"expansion_valve": {
		"title": "Overhead Pipeline Expansion-Loop & Manometer",
		"body": "Hot black crude gurgles overhead at nine pulses a minute in Qiblai's thick 2.02-atmosphere lowland air. Opening the relief bleed vents a sharp whiff of sub-salt naphtha and warm brine.",
	},
	"billy_kettle": {
		"title": "Drillers' Tin-Cup Canteen & Rig-Shift Boots",
		"body": "Under the leeward refinery stair, a Yuni billy-stove boils sweet black Catch tea beside six pairs of muddy rig-boots lined up neatly by shift. Every Geomancer learns to read clay strata from a stranger's soles before he ever speaks a word.",
	},
	"strata_table": {
		"title": "Illuminated Sub-Salt Strata Relief-Map Table",
		"body": "Under the single cool beam of the sixteen-metre basalt oculus, layered alabaster and obsidian plates map the Lower-Lake dome: the shallow petroleum cap at eighty metres, an unworked rare-earth pocket marked RE-190, and at one hundred and fifty metres — ringed in red wax — 'BORE #47: SELF-SEALING LIVING GROUT STRATUM — DO NOT RE-REAM'.",
	},
	"ley_gnomon": {
		"title": "Brass Ley-Line Gnomon",
		"body": "Geomancers are never mere oil roughnecks. Suspended on a phosphor-bronze hairspring over a carved basalt azimuth ring, the plumb-needle stubbornly ignores magnetic north and tilts seven degrees downward toward the Blowout Cellar.",
	},
	"starfish_vault": {
		"title": "Locked Starfish Five-Cone Carbide Drill-Bit Vault (Ruling #70)",
		"body": "Behind thick moonglass sits a pre-Cataclysm five-cone diamond-carbide rotary bit gleaming like surgical silver. Under Convocation Ruling #70, losing or selling a single Starfish bit to a non-Technate smith is treason — this palm-sized crown of ancient alloy is the Geomancers' true monopoly.",
	},
	"seismograph_desk": {
		"title": "Smoked-Paper Seismograph Drum",
		"body": "A brass stylus scratches a steady nine-stroke pumpjack heartbeat across smoked paper — interrupted every forty-three minutes by a tiny double-thump rising from one hundred and fifty metres below.",
	},
	"burst_box_315": {
		"title": "The Burst Brass Specimen Box (Stamped 315 g)",
		"body": "On Chief Diviner Jaiki's side table sits a heavy soldered brass specimen box split outward from the inside like a hatched shell. The balance pan beside it rests pinned at 315 grams — four grams heavier than Monday's core log — and the velvet cradle inside is completely empty.",
	},
	"core_rack_47": {
		"title": "Drill Core Racks #1..#47 (-3.8 m Blowout Cellar)",
		"body": "Forty-six numbered basalt and salt-anhydrite cylinders lie cold and oily in iron cradles. Slot #47 is circled in white chalk reading '311 g', with '312 g' scratched hurriedly beside it in pencil; tiny veins of translucent emerald-white crystal grout have grown across the iron tray itself.",
	},
	"third_chair": {
		"title": "The Five Reception Chairs & The Elevated Third Chair",
		"body": "In the cool shade of Yuni's parabolic trencadis loggia stand five carved wooden chairs for A'yan syndic parleys. Count from the left: the third chair sits shimmed four centimetres higher on a fitted hardwood dais block — Yuni's Emmo's quiet signature habit faithfully reproduced a thousand kilometres from home.",
	},
	"stencil_primer": {
		"title": "Convocation 27-Letter UNIV. Gate-Capital Slate",
		"body": "Chalked in crisp stencil capitals including the twenty-seventh letter '&': 'SURVEY & OIL — GDAI, MAI'. While Qiblai's monasteries guard eight liturgical registers, Yuni's teachers hand out free slates and copper wire to any lowland apprentice willing to learn.",
	},
	"telemetry_chart": {
		"title": "Legate Sallo's Private Vault-Dimming Telemetry Chart (+8.0 m)",
		"body": "Halfway up the Sankore-Gaudi spiral stair, behind a latched cedar screen, lies a heliograph log from Yuni's homeland: 'Grand Vault Luminance Decay — Decade I: -1.0%; Decade II: -2.1%; Current Projection: -3.2%.' Suddenly Yuni's desperate push for Qiblai dynamos and oil-free copper power makes chilling sense.",
	},
	"heliograph_view": {
		"title": "22 m Belfry Heliograph Sighting Glass (+18.0 m)",
		"body": "From eighteen metres above the West Bench, the brass sighting tube frames both worlds at once: south lie the smoking Fireclay Refinery and twelve nodding yellow-ochre pumpjacks; east across the electrified poles rises Qiblai's tiered Rainbow Temple above the humid Lower Lake.",
	},
}

const TALK := {
	"chief_geomancer": "Jaiki of the Regi wipes black crude from a brass vernier: 'Your Saffron Monastery's five-tonne lamp-oil share is metered to the decilitre, Auditor. Tell Abbot Bede to stop asking about Core #47 — some strata under this lake are better left capped.'",
	"geomancer_surveyor": "The ley-gnomon dipped twice before dawn, and the fireclay retort is running forty-five percent kerosene cut. Let our cousins across the road play with their copper dynamos; try running a Catch tank-convoy on battery wire.",
	"rig_worker": "Two atmospheres of wet lowland air makes every wrench feel twice as heavy, friend. Thank the Decree the A'yan healers across the road let us soak steam on Tyusde — fellow Yuni are still countrymen after shift.",
	"yuni_legate": "Sallo of the Regi gestures toward the five chairs — sitting squarely in the slightly taller third chair: 'The Geomancers sell Qiblai soot and monopoly clauses; the A'yan Guild brings clean copper dynamos, Catch salt, and open schools. Judge for yourself which neighbour ages better.'",
	"yuni_factor": "Fresh Catch salt-bricks, Yuni bar-iron, and clear arc-filament globes! All cleared under our own A'yan bourse books — completely independent of the Technate lodge across the lane.",
	"yuni_teacher": "Twenty-seven stencil capitals, one clean copper winding, and three lit globes without burning a drop of kerosene! Even the Prismarchy's Beacon monks came to watch last Vensde.",
	"bath_healer": "Rig roughneck or A'yan clerk, steam scalds look the same under tadelakt lime. The waste-heat coil under our cistern taps the refinery trench — our one quiet joint venture.",
	"hm03_auditor": "Brother Bede instructed us strictly: no Historian chapterhouse on the West Bench — Spoke 1 is our home — only an honest dip-rod every Tarsde to guard our one-eighth Prismarchy dividend.",
	"tithe_clerk": "Twenty percent to the Sultan's licence carters, ten percent to the Eightfold Prismarchy, and twenty percent off at the Boundary Kiosk for every Qiblai citizen. The flowmeter never lies.",
	"two_horns_factor": "Whether it's Geomancer naphtha drums or A'yan salt wagons crossing the Catch, every axle pays the Brotherhood's three-percent split-tally escort.",
}


static func of(_zid: String) -> Array:
	return []

static func hint(_zid: String, _prompt: String, _p: Vector3) -> Dictionary:
	return {}

static func note(id: String) -> Dictionary:
	return NOTES.get(id, {"title": id.capitalize(), "body": ""})

static func talk(role: String) -> String:
	return str(TALK.get(role, "A polite nod in the humid Lower-Lake air."))
