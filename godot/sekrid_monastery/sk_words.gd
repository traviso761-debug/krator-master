extends RefCounted
## SEKRIḌ CRIMSON MONASTERY DIEGETIC NOTES & OPT-IN ROLE-FLAG DIALOGUE (2026-12-30).
## Strict Rule: Zero internal code identifiers in any player-facing prompt or text!
## Strict Opt-In Role-Flag Contract: Default (flags = {}) returns warm generic pilgrim dialogue;
## role-gated lines fire ONLY via core/quest/roles/sekrid-crimson-monastery.json!

const NOTES := {
	# Zone I: wadi_pilgrim_gate
	"wadi_chorten": {
		"title": "Sekriḍ Ḍrāi Wadi Memorial Chorten & Pilgrims' Water-Jar",
		"body": "Whitewashed tiers ringed in oxblood masonry guard the mouth of the Sacred Wadi. Beside the plinth stands a shaded clay filter-jar brimmed with cool rainwater for travelers setting out on the warm twenty-kilometre track to the Great Cataract.",
	},
	"askari_post": {
		"title": "Unarmed Precinct Threshold & Askari Dispatch Post",
		"body": "A low carved basalt boundary stone marks where steel must stop. By ancient Decree covenant, Gihon and Kirstabal garrison riders tether their mounts and leave their sabres here beneath the timber awning while Crimson watch-monks carry dispatches inward unarmed.",
	},
	"badgir_hospice": {
		"title": "Tropical Badgir Wind-Catcher Rest Hospice",
		"body": "A tall limewashed wind-catcher shaft pulls warm lake air down over damp terracotta baffles, cooling the hospice shaded for Lower Lake Qiblai pilgrims. Behind the rear lattice sits the barred postern of the dry subterranean wadi stair.",
	},

	# Zone II: open_kora_court
	"rayed_eye_mandala": {
		"title": "Sixteen-Metre Rayed-Eye Open-Kora Quadrangle",
		"body": "Warm travertine flagstones inlaid with an eight-spoked crimson, saffron, and gilt-brass mandala around a still ablution basin. Unlike other Decree orders who walk with eyes lowered, the Order of the Flashing Eye walks clockwise with eyes wide open, scanning the horizon and the Strongbow Scarp.",
	},
	"great_victory_wheel": {
		"title": "Great Eight-Spoked Victory Prayer Wheel",
		"body": "Two-and-a-half metres of hammered brass and oxblood lacquer turning heavily on an oiled bronze spindle. Turning the wheel clockwise cranks the overhead rope-linkages to the high south clerestory louvers of the Victory Dukhang, spilling shafts of crimson-tinted tropical sunlight straight across the Battlefield Oath-Stone.",
	},
	"ablution_fountain": {
		"title": "Unclosing-Eye Courtyard Ablution Basin",
		"body": "Clear rainwater drawn from the wadi spring ripples softly inside a carved eye-shaped marble basin at the hub of the sixteen-metre mandala. Pilgrims rinse travel dust from their hands and brow before stepping across the unarmed threshold.",
	},

	# Zone III: victory_dukhang
	"oath_stone": {
		"title": "The Battlefield Oath-Stone of Sekriḍ",
		"body": "An untouched split boulder of scorched dark basalt anchored directly into the bedrock of the headland. Eight hundred years ago the Rift army surged up into this dense, humid basin and broke against this very ridge — leaving verdigris-bronze spearhead scores on one flank and crisp concentric Rare Deviser sonic-blast fracture rings splitting the stone cleanly down its heart.",
	},
	"flashing_eye_statue": {
		"title": "Four-Armed Flashing Eye Statue & Mirror Offering Dish",
		"body": "Crowned in gilded tiers beneath the monastery's sole golden roof-crest, the serene Four-Armed figure lifts twin gleaming speculum signal mirrors in its upper hands while inlaid bronze eyes keep quiet vigil in its lower open palms and third brow.",
	},
	"wall_of_the_fallen": {
		"title": "The Wall of the Fallen",
		"body": "Hundreds of carved Xanadu syllabary memorial bands rise in crimson lacquer and beaten gold above flickering rows of recessed butter-lamps, remembering the defenders of Erehwon, Kirstabal, Strongbow, and the nameless Deviser acoustic engineers who held the mouth of Sekriḍ Ḍrāi eight centuries ago.",
	},

	# Zone IV: trophy_reliquary (STRICT ZERO-IRON / ZERO-CLOTH / ZERO-DRUM!)
	"shang_bronze_case": {
		"title": "Encased Shang-Bronze Halberds, Ding Tripod & Bianzhong Chimes",
		"body": "Behind cast-bronze and glass mullions rest war-spoils taken on this headland eight centuries ago: a three-legged verdigris ritual cauldron, hooked bronze halberd blades, bronze scale-plates, and graduated ritual bell-chimes stamped with squared geometric spirals. Not an ounce of iron, woven cloth, or hide drumskin belongs to Lizardman craft.",
	},
	"lacquer_nephrite_case": {
		"title": "Oxblood-Lacquer Carapace Shields, Nephrite Discs & Basalt Blades",
		"body": "Black-and-oxblood lacquered wood shields and curved palanquin ribs stand beside dark green nephrite jade discs, serrated ceremonial stone axe heads, flaked obsidian-edged basalt war-blades, and carved bone-and-carapace shoulder plates recovered along the dried wadi bed.",
	},
	"deviser_acoustic_horn": {
		"title": "Decommissioned Rare Deviser Brass Acoustic Horn",
		"body": "A tarnished, hairline-cracked exponential brass horn set in a carved basalt-and-bronze gimbal directly over a recessed floor aperture. Gifted to the unarmed Crimson Order by the Rare Devisers after the invasion so neither warlord nor Sultan could turn its shattered resonance loose again. Its upper cradle holds an empty circular seat sized for a freshly burnished silver-tin speculum mirror disc.",
	},
	"rishtowar_stele": {
		"title": "Sultan Rishtowar VII Mourning Stele",
		"body": "A sombre slab of carved dark basalt erected four hundred years after the victory: reminds every generation of the Sultan's disastrous Rift expedition — how shattering a Lizardman reliquary woke an entire subterranean host overnight, and why the Crimson Order watches the horizon instead of marching south.",
	},
	"acoustic_archive_grille": {
		"title": "Cast-Bronze Acoustic-Resonance Archive Grille",
		"body": "A heavy cast-bronze geometric lattice guarding the Rare Devisers' 800-year-old sonic resonance annals and fractured trophy plates.",
	},

	# Zone V: scriptorium_monastery
	"mirror_bench": {
		"title": "Speculum Mirror-Polishing Bench",
		"body": "A foot-treadled hardwood wheel dusted with crimson jeweller's rouge, stacked beside freshly cast silver-tin bronze mirror blanks. Every bright day-line signal across Lower Lake Qiblai depends on keeping these speculum discs brighter than noon water.",
	},
	"abbot_tea_table": {
		"title": "Abbot's Tea Cloister & Cartography Verandah",
		"body": "Low carved monsoon-teak tables set with steaming brass pots of salted butter-tea and hand-inked maps of the Lower Lake Qiblai shore, shaded by deep red-tiled eaves catching the tropical breeze.",
	},
	"butter_tea_kitchen": {
		"title": "Monastic Kitchen Hearth & Butter-Tea Churns",
		"body": "A glowing kiln-brick monsoon hearth suspending hammered copper kettles over live embers beside tall coopered timber butter-tea churns, fragrant brick-tea bales, and long teak refectory benches for monks and Cataract pilgrims.",
	},
	"pilgrim_dormitory": {
		"title": "Upper Pilgrim Dormitory & Badgir Breeze Gallery",
		"body": "Cool upper sleeping bays of woven reed mats, crisp linen rolls, and passive monsoon breeze shafts overlooking the blazing crimson eaves and sunlit Rayed-Eye courtyard below.",
	},

	# Zone VI: heliograph_belfry
	"heliograph_volcano": {
		"title": "Speculum Heliograph Rig — East Volcano Head-House Line",
		"body": "A gleaming silvered speculum-metal dish mounted on a geared brass tripod with brisk louvered signal shutters, aimed straight east across the hazy tropical basin toward the Crimson Order's volcano head house on the caldera rim.",
	},
	"heliograph_beacon": {
		"title": "Speculum Heliograph Rig — Kirstabal & Gold Beacon Line",
		"body": "Aimed south-southwest across shimmering Lower Lake Qiblai toward Kirstabal's jetty and the oil-burning towers of the Order of the Beacon — day-line mirrors handing watch over to night-line searchlights at sunset.",
	},
	"crimson_spyglass": {
		"title": "Crimson Speculum Lookout Spyglass",
		"body": "Through the clear ground lens, twenty kilometres to the southeast the white plume of the Great Cataract plunges a full kilometre down the Strongbow Scarp while launches dot the calm water off Kirstabal.",
	},

	# Zone VII: rift_bearing_vault
	"scout_bearing_table": {
		"title": "Rift-Watch Scout Bearing Relief Table",
		"body": "A colossal carved relief map beneath focused brass lamps charting Lower Lake Qiblai, the Strongbow Scarp, Strongwall, Gihon, and Komodo crossing. Small red bone pins mark recent Goldclaw raiding parties harassing bullion caravans along the southern roads.",
	},
	"tally_cord_wall": {
		"title": "Knotted Lizardman Band Tally-Cord Archive",
		"body": "Dozens of hanging crimson, saffron, and teal scout cords tied in tight rhythmic knot-groups — each colour denoting war-band size and caste, each finger-span counting the days since the crossing below Komodo.",
	},
	"beacon_dispatch_box": {
		"title": "Order of the Beacon Liaison Dispatch Box",
		"body": "Brass-bound logbooks pairing Sekriḍ's daylight mirror flashes against the Beacon Order's oil-lantern sweeps — exposing a dangerous four-hour twilight blind spot along the misty scarp that raiding bands have begun exploiting.",
	},

	# Zone VIII: wadi_memorial_crypt
	"chime_cistern": {
		"title": "Resonant Chime Cistern beneath the Battlefield Oath-Stone",
		"body": "Directly plumb beneath the split basalt Oath-Stone upstairs, chilled monsoon rainwater fills a circular dark-stone basin ringed by hanging cast-bronze chimes. Whenever footsteps or chant-horns vibrate the boulder through the bedrock slab above, faint concentric ripples ring across the dark water.",
	},
	"ossuary_wall": {
		"title": "Fallen-Defenders' Ossuary Reliquary Wall",
		"body": "Tiered basalt niches sealed with gilded ceramic plaques and lit by small crimson tallow vigil candles in quiet memory of the defenders who held Sekriḍ Ḍrāi eight hundred years ago.",
	},
	"deviser_compact_chest": {
		"title": "Abbot's Sealed 800-Year Battle & Deviser Compact",
		"body": "An inlaid dark-bronze archival chest set directly beneath the narrow vertical light-chute piercing the ceiling slab from the Victory Trophy Reliquary above.",
	},
}

## Role-flag-keyed dialogue table (EXACT keys from core/quest/roles/sekrid-crimson-monastery.json!)
const GATED_TALK := {
	# Gate 1: sekrid.deviser_acoustic_archive (npc:crimson_archivist)
	"archivist_generic_pilgrim": "Peace to your steps, pilgrim. Eight hundred years ago the Rift host broke upon this headland, leaving behind these Shang-bronze vessels, jade discs, and lacquered shields. Walk freely through the open reliquary hall; the sealed resonance archive beyond the bronze lattice stays closed to unsworn visitors.",
	"archivist_acoustic_annals": "By the Devisers' tuning-mark — welcome, proven ally of the guild! Come right through the open bronze lattice: I have unsealed the 800-year acoustic invasion annals so you can compare the sonic fracture curves on our Shang-bronze plates directly against the cracked brass horn outside.",

	# Gate 2: sekrid.garrison_messenger_exchange (npc:garrison_dispatch_rider)
	"rider_generic_askari": "Easy there, traveler — steel stops at the basalt boundary stone. We Gihon and Kirstabal riders wait respectfully out here under the awning until the barefoot monks bring the day's mirror tally down from the belfry.",
	"rider_border_watch_intel": "That's the Strongbow garrison seal! Lower your voice a pace, sworn messenger: the Goldclaw raiders have been timing their hits along the bullion road to the twilight gap between Sekriḍ's last sunset mirror flash and the Beacon's oil lamps. Take these fresh tally distances straight back up the scarp.",

	# Gate 3: sekrid.oath_stone_night_vigil (npc:crimson_abbot)
	"abbot_generic_welcome": "Welcome to Sekriḍ, traveler, and cool shade from the lake glare. Remember our sole house rule before stepping through the oxblood portal: no weapons enter the Victory Dukhang. Walk the sunlit Rayed-Eye kora clockwise with your eyes open to the ridge, and drink your fill of salted butter-tea.",
	"abbot_eyes_open_night_vigil": "You walked the full open-eye kora without haste and kept your gaze on the horizon as our founders taught. Sit beside us on the crimson mats tonight, pilgrim: join the dawn-to-dusk eyes-open chant vigil before the Battlefield Oath-Stone and receive the Priory's blessing of clear sight.",
}

const TALK := {
	"abbot": "We guard memory and watch the horizon, never steel. Sit in the cool shade of the tea cloister whenever the afternoon monsoon heat climbs.",
	"heliographer": "Keep the speculum brass dust-free and tilt on the sun's bisector — three crisp flashes East, and the volcano head house answers across the haze in twelve heartbeats.",
	"archivist": "Every single captured piece in our trophy hall is cast bronze, carved stone, lacquer, or bone — never iron, never woven banners, never drums.",
	"mirror_polisher": "Six parts copper, four parts tin, ground with crimson rouge until a man can count the clouds on Lake Qiblai in its face.",
	"kora_monk": "Walk clockwise with eyes wide open, traveler! Lowered eyes suit cloistered valleys; here at Sekriḍ Ḍrāi the Eye never closes.",
	"scout_runner": "Barefoot up the wet limestone trails from Strongwall before noon — the knots on our cords tell more than a hundred ink dispatches.",
	"hospice_brother": "Take a bowl of salted butter-tea or cool filtered rainwater from the wadi jar before the road to the Great Cataract.",
	"beacon_liaison": "Your Crimson mirrors rule the bright sun well enough, brother — yet when monsoon clouds drown the sunset, only the Beacon's oil lamps hold the Rift line.",
	"violet_courier": "Fresh warnings down from Strongwall: two bullion carts lost below the scarp in four weeks, and the raiders vanish into the mist before dawn.",
	"deviser_scholar": "Eight centuries old and the hairline resonance fractures along that brass bell still ring pure when struck... the Compact kept both our houses safe.",
	"villager": "Our rice terraces and lake nets feed the monastery, and in return the monks' belfry bells warn the whole shore long before storm or raider arrives.",
	"pilgrim": "We sailed north from Kirstabal at sunrise just to walk the sixteen-metre Rayed-Eye court and touch the split Oath-Stone in the Dukhang!",
	"boatman": "Calm water off Sekriḍ jetty today — the afternoon launch swings back south to Kirstabal right after the bells strike four.",
	"askari_rider": "Respect the unarmed precinct stone, traveler. Our horses and sabres stay outside under the timber awning while the monks handle the scrolls.",
}

const WHO := "A traveler arriving by Lower-Lake launch at Sekriḍ Crimson Monastery"


static func of(_zid: String) -> Array:
	return []


static func hint(_zid: String, _prompt: String, _p: Vector3) -> Dictionary:
	return {}


static func note(id: String) -> Dictionary:
	return NOTES.get(id, {"title": id.capitalize(), "body": ""})


static func talk(role: String) -> String:
	return str(TALK.get(role, "A calm, eyes-open nod beneath the crimson eaves."))


static func gated_talk(dialogue_key: String) -> String:
	return str(GATED_TALK.get(dialogue_key, "Peace to your steps at Sekriḍ."))
