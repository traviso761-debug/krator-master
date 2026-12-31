extends RefCounted
## LIGHTWALL HALF-UNDERGROUND GLAZIERS' TEMPLE TEXT, DIEGETIC NOTES & ROLE-FLAG DIALOGUE (2026-12-30).
## Strict Rule 1: Zero internal code identifiers in any player-facing prompt or note.
## Strict Rule 2: Zero English text in 3D geometry — English prose exists ONLY inside the
##   closed pages of the Book (revealed in [E] modal inspection of the Steward's Lectern!).
## Strict Rule 3: Opt-In Role-Flag Contract (core/quest/roles/lightwall-glazier-temple.json):
##   Default (flags = {}) returns strictly hospitable generic visitor dialogue & balcony watching;
##   syncretic council floor, secret melt calibration & heliograph code unlock ONLY via registered flags!

const NOTES := {
	# Zone I: stair_foot_treaty
	"fifth_assay_balance": {
		"title": "Stair Foot Fifth Assay Balance",
		"body": "A gilded knife-edge balance framed beneath a dressed-salvage arch right where the Sultan's flat Bench meets the Glaziers' cliff stair. Every fifth crystal opal mined from the Great Potch Line is weighed here against brass Bench standards and logged into the Register of the Veins — 'Sulṭānṭu phiph, mārālṭu poch': to the Sultan the Fifth; to the Wall the Potch.",
	},
	"fifth_treaty_stele": {
		"title": "The Stair Foot Fifth Treaty Stele",
		"body": "Set inside a salvaged whitewashed tunnel-ring arch with gilt cholet friezes. Twin columns of non-verbal symbolic tallies and Order-blue vein bars commemorate the ancient pact guaranteeing the Glaziers self-rule inside the cliff above Band 0 in exchange for one-fifth of every fine crystal opal brought down to Stair Foot Bazaar.",
	},
	"bazaar_moonglass_stall": {
		"title": "Stair Foot Moonglass & Tea Stall",
		"body": "Striped bazaar awnings shade stacked blanks of sliced-potch moonglass awaiting barge shipment across Sinter Lake Cove toward Gihon and Erehwon, beside brass kettles and damp linen dust-masks sold to newcomers climbing the cliff.",
	},

	# Zone II: wheel_walk_terrace
	"click_wheel_row": {
		"title": "Eight-Spoked Gilt Spicule Click-Wheels",
		"body": "Three gilt-rimmed eight-spoked wheels mounted along Band 1's battered alecap-purple parapet. Suspended frost-willow silica spicules and chipped opal pendants chime softly in the cool highland draft — every click a passing miner's quiet count for the Train That Never Comes, echoing straight back inside the Tea Hall and Temple.",
	},
	"band2_overlook_bench": {
		"title": "Band 2 Sinter Lake Cove Overlook Bench",
		"body": "Ten metres above Band 1's purple parapets, this weathered cedar bench looks straight south over the terraced bazaar awnings of Stair Foot Plaza and out across the steel-blue ripples of Sinter Lake Cove.",
	},
	"visitor_balcony_rail": {
		"title": "Upper Visitor Balcony Overlooking the Count-Wall",
		"body": "A quiet carved-cedar viewing gallery five metres above the assembly floor. Surface guests and travelers without a Glazier's floor token stand here in respectful hush during Sa'arḍē evenings, watching long black shadows of raised hands sweep across the indigo-ruled white wall below.",
	},
	"heliograph_lookout": {
		"title": "Band 2 Fault-Scarp Speculum Heliograph",
		"body": "Mounted on the high eastern cliff shoulder overlooking the opal-fault approaches. Twin silvered glass plates on brass gimbals catch crisp highland sunbeams to flash weather advisories and ridge watches across the valley.",
	},

	# Zone III: glaziers_tea_hall
	"tea_hall_samovar": {
		"title": "Glaziers' Tea Hall Steaming Brass Samovar",
		"body": "A tall burnished Xanadui samovar bubbling warmly beneath Tungang Red home-lamps and glowing trapezoid moonglass windows. Cutters in open-fingertip gloves, Oidong History Monks in Order-blue robes, and Xanadui traders from the Bench share crackle-celadon cups of spiced birch-and-cardamom tea on woven crimson carpets.",
	},
	"steward_sash_display": {
		"title": "The Elected Steward's Faded-Orange Sash & Glass 'Shine'",
		"body": "Hung respectfully in a cedar-and-celadon niche beside the hearth: the non-hereditary faded-orange linen sash worn by Lightwall's elected Steward, weighted along its hem with hand-blown iridescent glass 'shine' beads earned through years of honest tallying on the Count-Wall floor.",
	},
	"slurry_floor_grate": {
		"title": "Glazed Wet-Slurry Drainage Channel",
		"body": "Through heavy dressed-salvage steel grating flush in the Tea Hall floor, milky pale silica water rushes steadily from the western Moonglass Gangsaw straight out to a carved cliff gargoyle — silently carrying deadly stone dust away before it can settle as prism-lung.",
	},

	# Zone IV: count_wall_temple
	"count_lamps_bank": {
		"title": "The Eight Low Bronze-Hooded Wax Count-Lamps",
		"body": "Eight low floor-mounted bronze hoods spaced cleanly across the assembly floor, each shielding a thick beeswax flame aimed dead west toward the Indigo-Ruled White Count Wall. On Sa'arḍē assembly nights, the high moonglass shutters draw dark and every raised open-fingered hand casts a giant crisp voting shadow across the indigo lines.",
	},
	"the_book_lectern": {
		"title": "The Book (Closed Pages on the Steward's Celadon Lectern)",
		"body": "Bound in oil-darkened hide and brass railway rivets on an inlaid celadon lectern. Unlike every stone, stele, and register in the Wall, its protected inner leaves preserve archaic pre-Cataclysm union print — the ONLY place English words survive here:\n\n\"ARTICLE IV — SHIFT RELIEF & LINE WATCH: No crew shall strike an unshored face past the White Hooded Lamp without a full floor count of open hands. Until the Through-Train clears Junction Nine, the Steward keeps the Lamp Code, the Bench keeps the Fifth, and the Wall keeps the Light.\"\n\nThe pages close reverently over the brass clasp — 'Ṭren qamgonārīḍ': so the Book reads.",
	},
	"timetable_shrine": {
		"title": "Shrine of the Timetable of the Train That Never Comes",
		"body": "A battered whitewashed altar wall crowned by three glowing moonglass signal roundels, an Order-blue gilt symbolic timetable matrix, and a dressed-salvage bronze station-bell hung inside a five-lobed cusped cedar arch. Every Firaiḍē dusk the bell tolls once as the Steward recites the stations of the line that never arrived.",
	},
	"count_wall_screen": {
		"title": "The Indigo-Ruled White Count Wall",
		"body": "Twelve metres of burnished white limewash ruled horizontally in twelve crisp indigo gauge lines and five gilt quorum verticals. On Sa'arḍē nights the eight wax count-lamps throw every delegate's open hand sharply onto this wall so tallies are judged by silhouette, never by rank or robe.",
	},

	# Zone V: register_monks
	"register_veins_wall": {
		"title": "Order-Blue Enamel Register of the Veins",
		"body": "Row upon row of deep Order-blue gilt-edged kiln-enamel plaques recording centuries of potch seams, drift angles, and Fifth assessments across Lightwall's four cliff bands — maintained jointly by Oidong History Monks and the Wall's archivists without a single word of foreign prose.",
	},
	"pigment_mill": {
		"title": "Edge-Runner Opal-Spoil Pigment Mill",
		"body": "A heavy vertical sandstone runner wheel turning inside a circular basalt trough, crushing waste white potch and cobalt-rich mineral spoil with mountain water into the luminous Order-blue and alecap-purple washes that coat Band 1's cliff fronts.",
	},
	"flawed_opal_slab": {
		"title": "Anomalous Fire-Opal Inside a Cracked Moonglass Slab",
		"body": "Laid quietly beside wet Order-blue enamel brushes on the archivist's desk: a freshly gang-sawn Band-1 potch window pane fractured straight across an extraordinary pulsing fire-opal heart. Too priceless to glaze into a window, yet too unsettling to carry down to the Sultan's Fifth assessor before tonight's Count-Wall vote.",
	},

	# Zone VI: moonglass_glassworks
	"gloryhole_furnace": {
		"title": "Cholet-Brick Cullet Glassblowing Gloryhole & Annealing Arch",
		"body": "A beehive whitewashed furnace blazing molten orange behind a hinged brass baffle door. A bellows arm feeds mountain draft through its throat while glassblowers rotate glowing gathers of recycled moonglass cullet over a polished steel marvering bench before easing them into the brick annealing arch.",
	},
	"wet_gangsaw": {
		"title": "Potch Moonglass Wet Gang-Saw",
		"body": "A spoked brass flywheel drives five tensioned copper blades steadily back and forth through a clamped raw Band-1 potch boulder under a continuous celadon milky-water drip. Wet slurry washes safely down the floor channel beneath the Tea Hall so cutters never breathe dry silica dust.",
	},
	"opal_lapidary": {
		"title": "Crystal & Opal Lens Lapidary Bench",
		"body": "Built at ergonomic Glazier height with a spinning copper grinding lap, treadle flywheel, wet pumice bowls, and a rack of six-sided fire-opal prisms. Master cutters wearing open-fingertip gloves shape optical lenses for seeing-mirrors and the Oidong Monks' long-glasses.",
	},
	"silvering_tilt_mirror": {
		"title": "Seeing-Mirror Silvering Tilt Table",
		"body": "A grand freshly silvered speculum disc mounted in whitewashed gilt trunnions beside a brass vernier worm-gear wheel. Tilting the mirror catches Band 1's highland sunlight and drives a shimmering shaft straight down the Green-Lamp Adit into the Great Potch Vein Gallery below!",
	},
	"opal_goggles_pegboard": {
		"title": "Opal Goggles & Wet Dust-Mask Safety Pegboard",
		"body": "Mounted right beside the arched workshop entry under a cautionary Hooded White emblem: neat wooden pegs hung with round brass-rimmed opal goggles, damp linen dust-masks, and clean rinsing sponges — silent everyday care against prism-lung silicosis.",
	},

	# Zone VII: potch_vein_gallery
	"lamp_code_rack": {
		"title": "Five-Color Lamp Code Junction Rack",
		"body": "Dressed-salvage bronze brackets carrying every signal lantern of the Wall's ancient rail-line code: Red for home hearth, Green for the open way, Amber for active craft, pale bioluminescent Glow-Cap for deep galleries, and Hooded White strictly for surface glare or unshored danger.",
	},
	"potch_vein_seam": {
		"title": "Great Potch Line Acoustic Click-Ribs & Opal Seam",
		"body": "Flushed steel railway tie-plates mark smooth footing beneath carved acoustic rock ribs that carry a miner's warning tap forty metres down the tunnel. Along both dark basalt walls, raw milky-turquoise potch veins glimmer in the green-and-glow-cap lantern light.",
	},

	# Zone VIII: dark_adit_face
	"dark_adit_lantern": {
		"title": "Hooded White Danger Lantern & Buried Pre-Cataclysm Signal Rail",
		"body": "At the unshored northern heading deep inside Band 1's heart, one brass-hooded White Caution Lamp hangs beside timber props. Unshuttering its narrow beam unveils a colossal pocket of virgin rainbow fire-opal — and protruding untouched from the living crystal, the rusted-gilt steel mast of a pre-Cataclysm underground rail signal.",
	},
}

## Strict Opt-In Role-Flag Dialogue Map matching core/quest/roles/lightwall-glazier-temple.json!
const GATED_LINES := {
	# Gate 1: lightwall.syncretic_council_floor (npc:count_wall_elder)
	"elder_generic_tea_visitor":
		"Peace to the Bench and welcome to the Wall, traveler. Warm yourself by the samovar in our Tea Hall — if you linger into Sa'arḍē dusk, the upper cedar balcony above the entry arch offers a quiet view of our Shadow-Vote assembly.",
	"elder_council_floor_invitation":
		"Your ribbon and kiln-seal carry weight here, friend of the Wall. Tonight the floor gate stands open to you — step down beside the eight wax count-lamps, address the syncretic council, and cast your prism-vote token on the Indigo Count Wall!",

	# Gate 2: lightwall.prism_lens_apprenticeship (npc:master_glazier)
	"glazier_generic_artisan":
		"Keep your damp mask tied near the wet gangsaw, visitor! Public stained-glass blanks and celadon lamp-cups are on display down in Stair Foot Bazaar; the annealing formulas stay behind the bench.",
	"glazier_secret_melt_calibration":
		"Ah — a trained kiln-hand with steady open fingertips! Come close to the lapidary wheel: I will share the cobalt-celadon melt ratio and let you calibrate the three-axis optical prism blank yourself.",

	# Gate 3: lightwall.fault_rift_watch (npc:scarp_watchman)
	"watchman_generic_weather":
		"Crisp fourteen-degree breeze off Sinter Lake Cove today — makes the spicule click-wheels sing clear down to the bazaar stalls. Mind the parapet gusts up here on Band 2.",
	"watchman_heliograph_briefing":
		"Saw your dispatch seal coming up the switchback! Step beside the silvered mirror: eastern fault-scarp patrols spotted dust past the high pass at dawn, and here is today's three-flash glass-mirror heliograph code.",
}

const ROLE_TALK := {
	"steward":            "Peace to Bench and Wall alike. Every hand raised before the eight wax lamps counts equal on the Indigo Wall — no hereditary titles here, only the Book and the shadow.",
	"count_wall_elder":   "Peace to the Bench and welcome to the Wall, traveler. Warm yourself by the samovar in our Tea Hall — the upper cedar balcony offers a quiet view of our evening assembly.",
	"master_glazier":     "Keep your damp mask tied near the wet gangsaw, visitor! Public stained-glass blanks and celadon lamp-cups are displayed down in Stair Foot Bazaar.",
	"scarp_watchman":     "Crisp fourteen-degree breeze off Sinter Lake Cove today — makes the spicule click-wheels sing clear down to the bazaar stalls.",
	"glassblower":        "Watch the molten gather glow orange through the gloryhole arch — we dress every scrap of cullet and rail-iron cleanly; raw scrap never enters the Temple.",
	"lapidary":           "Open-fingertip gloves let you feel the slightest chatter in a crystal opal blank before the wet wheel can crack it.",
	"vein_miner":         "Mind the Lamp Code below the shrine: Green shows the safe Line, Glow-Cap lights the deep potch seams, and never cross a Hooded White lamp without the Steward's call.",
	"tea_host":           "Fresh cardamom tea from the brass samovar, poured in Oidong crackle-celadon! Bench folk and Wall folk alike sit under the Red home-lamps.",
	"delegate":           "Tonight's Shadow-Vote decides whether we shore and open the Dark Adit fire-opal pocket — or leave the buried ancient signal rail sleeping in peace.",
	"oidong_archivist":   "Three centuries of veins stand recorded in Order-blue enamel on these walls. Notice how no foreign script mars the stone; only the Book keeps the old contract leaves.",
	"oidong_miller":      "Waste white potch becomes our finest wall-wash pigment under the edge-runner stone — nothing dug from the Light Wall goes to waste.",
	"fifth_assessor":     "Four-fifths to the Wall, one-fifth to the Sultan's Bench — weighed openly at the Stair Foot Balance so neither cliff nor city can cry short measure.",
	"bazaar_merchant":    "Sliced moonglass panes glow like highland moonlight in Erehwon's winter parlors — best trade on the Sinter Lake ferry!",
	"barge_agent":        "Our Sinter Lake barges wait right beyond the south parapet once the Fifth Assessor seals the afternoon crates.",
	"surface_visitor":    "I came up from the Bench for samovar tea and stayed to hear the click-wheels chime in the afternoon breeze.",
}


const WHO := "A visitor from Sinter Lake Cove exploring Lightwall's Band 1 Glaziers' Temple"


static func of(_zid: String) -> Array:
	return []


static func hint(_zid: String, _prompt: String, _p: Vector3) -> Dictionary:
	return {}


static func note(id: String) -> Dictionary:
	return NOTES.get(id, {"title": "Lightwall Glaziers' Temple", "body": "Battered whitewashed cliff-work and carved opal-vein basalt."})


static func gated_talk(dialogue_key: String) -> String:
	return str(GATED_LINES.get(dialogue_key, ""))


static func talk(role: String) -> String:
	return str(ROLE_TALK.get(role, "May the Lamp Code guide your footing along the Wall."))
