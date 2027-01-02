extends RefCounted
## LITERARY OBSERVATIONS, INTERACTIVE NOTES & ROLE-GATED DIALOGUE FOR MT. ABORA SUMMIT SHRINE.
## Strict Zero-Code-Identifier Law in all player-facing text.
## Strict Opt-In Role-Flag Contract matching core/quest/roles/mt-abora-summit-shrine.json!

const WHO := "Summit Climber"

const NOTES := {
	"stave_barometer": {
		"title": "Climbers' Walking-Stave Rack & Barometer Stone",
		"body": "Dozens of cedar staves notched by lake pilgrims bristle in the wind-sheltered rack beside the South Meridian Gate. An inlaid brass mercury-barometer stone marks the summit air at 1.174 atmospheres and +7.4 °C — crisp, dense mountain air that pops the ears after the three-thousand-metre climb from sweltering Lake Erehwon, yet requires no breath-skins or masks. You claim a seasoned walking stave for the caldera circuit.",
	},
	"supply_hoist": {
		"title": "SE Pack-Mule & Supply Hoist Davit",
		"body": "You throw your weight onto the oak capstan bar. Hemp cables sing taut over the greased bronze sheave as a wicker mule-hamper packed with stoneware milk-curd jars, wild Grēṭ-Āil honeycomb, and pressed brick tea rises cleanly off the eastern switchback ledge.",
	},
	"butter_tea_kettle": {
		"title": "Sunken Hearth Butter-Tea & Spiced-Milk Samovar",
		"body": "You ladle steaming salted yak-butter tea and warm honeyed milk from the hammered copper cauldron suspended over glowing volcanic ash. The rich warmth drives the biting caldera wind straight out of your fingers.",
	},
	"geothermal_vent": {
		"title": "Volcanic Geothermal Warm-Vent Grate",
		"body": "Through cast-iron bars set deep in the lower volcanic floor rises a steady, dry mineral breath from dormant rock fissures far below Mt. Abora's rim. Without burning scarce highland timber, this quiet volcanic warmth keeps the Refuge's winter milk-cisterns thawed even on -7 °C pre-dawn rime nights.",
	},
	"provisions_table": {
		"title": "Pilgrim Provisions & Prayer-Ribbon Table",
		"body": "You set small bronze quds into the wooden alms dish and gather dense highland honey cakes alongside a cobalt-and-gold prayer ribbon stitched with the eight spokes of the Prismarchy.",
	},
	"meridian_sundial": {
		"title": "Central Broken-Wheel Meridian Sundial",
		"body": "Carved from dark charcoal andesite and ringed in hammered brass, the sundial's gnomon points dead south down Sultan's Boulevard's meridian toward Erehwon's Pleasure Dome and dead north toward the crater lake. An open gap marks the unmended eighth spoke — aligned directly with the orbital arc of the Broken Station overhead.",
	},
	"great_prayer_wheel": {
		"title": "Rock-Cut Great Gīt Prayer Wheel",
		"body": "You set both palms against the heavy hammered-bronze drum bored beneath the caldera crest. Bearing centuries of burnished Tocharian stanzas from the Song of the Decree, the great cylinder turns with a low resonant hum that wakes the acoustic draft down the length of the basalt tunnel.",
	},
	"tunnel_wheel_row": {
		"title": "Sixteen Spinning Brass Prayer Drums",
		"body": "Sweeping your palm down the recessed basalt arcade sets all sixteen brass cylinders spinning in rapid succession. Their soft wooden-ratchet chime travels ahead through the north whisper alcoves toward the Crater Lake.",
	},
	"grand_dulcimer": {
		"title": "Grand Seven-Bridge Summit Dulcimer",
		"body": "Laminated Himalayan cedar ribs curve overhead like the hull of a great harp cantilevered straight over the 640-metre volcanic crater. Seven tuned brass bridges sing in crystalline sustain across the still reed-ringed lake below — while the eighth string-peg sits deliberately bare, waiting for living breath or turning wheels to complete the unmended Song of Mount Abora.",
	},
	"soundboard_hatch": {
		"title": "Cantors' Acoustic Soundboard Hatch",
		"body": "Lifting the inlaid cedar inspection panel reveals hollow radial soundboard ribs wedged cleanly onto battered basalt cliff buttresses. Plucked notes resonate inside this cantilevered cedar belly before rolling unhindered across the volcanic bowl.",
	},
	"rotunda_gong": {
		"title": "Cantors' Hammered-Bronze Resonance Gong",
		"body": "A slow stroke of the felt-headed mallet sends a deep bronze overtone rolling under the cedar vault ribs and out across the crater water, waking a sympathetic hum along the seven brass dulcimer bridges.",
	},
	"cantors_lectern": {
		"title": "Damsel Cantors' Songbook Lectern",
		"body": "Open upon the carved cedar desk lies a heavy vellum choir-book inscribed in flowing Tocharian Xanadui syllabary — seven harmonic verses marked in gold and indigo, with the eighth margin left blank for a pilgrim's living breath.",
	},
	"station_armillary": {
		"title": "Station-Watch Brass Armillary & Glazier Moonglass Vanes",
		"body": "Concentric hammered-brass meridian and ecliptic rings pivot smoothly on the summit spire, fitted with beveled Glazier moonglass sighting vanes that catch the orbital Station every two hours and twenty-eight minutes — channeling sunlit cyan or shadow-pass amber light down into the Dulcimer Rotunda.",
	},
	"ephemeris_desk": {
		"title": "History Monk's Ephemeris Desk & Eighth Calibration Vane",
		"body": "Bound vellum transit ledgers sit weighed down with dark scoria pebbles against the summit breeze. Beside an inkwell rests a locked brass calibration case holding a miniature eighth sighting-vane etched with dual meridian marks.",
	},
	"horizon_alidade": {
		"title": "360° Horizon Sighting Alidade",
		"body": "Sweeping the graduated brass alidade around the unobstructed volcanic rim frames four distant beacons of Xanadu: south along the meridian to Erehwon's Golden Pleasure Dome across the broad lake, north past the crater bowl toward Phēr, east toward Lāiṭ-Hāus and the distant smoke of the Flashing Eye, and southeast down to the sheltered cove of Grēṭ-Āil's Azure Dream Monastery.",
	},
	"stringing_bench": {
		"title": "Damsel Cantors' Dulcimer Stringing Bench",
		"body": "Spools of fine drawn brass wire, carved cedar bridges, bone tuning keys, and rolled syllabary notation sheets crowd the workbench beside a freshly seasoned soundboard.",
	},
	"lotus_herbarium": {
		"title": "Azure-Dream Blue-Lotus Herbarium & Tea Chest",
		"body": "Cedar-lined trays hold pressed indigo-blue lotus petals gathered from Grēṭ-Āil's shore gardens, paired with glazed stoneware jars of mountain honey and sweet cream.",
	},
	"guest_register": {
		"title": "Pan-Prismarchy Guest Register & Seal Box",
		"body": "Wax and clay impressions from all eight spokes rest side by side in the velvet-lined tray — Azure Dream, Saffron Historians, Gold Beacon, Crimson Flashing Eye, Violet Storm, Turquoise Glazier-Sky, White Lily, and Verdant Grove — testifying that the summit belongs to no single order alone.",
	},
	"libation_basin": {
		"title": "Crater-Edge Honey-and-Milk Libation Basin",
		"body": "You tip warm milk and golden wild honey into the carved basalt runnel. The pale stream curls down the grooved volcanic lip overlooking the reed-ringed crater water, carrying sweet highland fragrance onto the stillness below.",
	},
	"lotus_lantern_cradle": {
		"title": "Floating Blue-Lotus Vigil Lantern Cradle",
		"body": "You light a beeswax taper nested inside a cobalt-petalled lotus cup and ease it onto the calm Mirror Basin. Its warm golden flame doubles instantly on the dark sapphire surface beneath the reflection of the open sky.",
	},
	"geothermal_bath_cistern": {
		"title": "Warm Volcanic Mineral Soaking Cistern",
		"body": "Steaming mineral-tinted spring water trickles from the bronze lion-spout beneath the carved basalt grotto arch, warming coopered milk-curd casks and soothing wind-chilled pilgrims' hands and feet without burning a single billet of highland timber.",
	},
	"council_tea_table": {
		"title": "Pan-Prismarchy Council Tea Table",
		"body": "Low cedar trays hold steaming turquoise porcelain bowls of salted highland tea and wild Grēṭ-Āil honey beside bronze seal-weights — where delegates from all eight spokes confer as equals above the clouds.",
	},
}

## STRICT ROLE-GATED DIALOGUE KEYS MATCHING core/quest/roles/mt-abora-summit-shrine.json!
const GATED_TALK := {
	# Gate 1: abora_shrine.station_ephemeris_sync (npc:ephemeris_keeper)
	"keeper_generic_pilgrim":
		"Welcome to the high spire, traveler. Every two hours and twenty-eight minutes the Broken Station arcs across the northern zenith and mirrors itself whole in the crater lake below — watch the brass rings turn, and catch your breath in this clean rim air.",
	"keeper_ephemeris_calibration":
		"Ah — a trained Station Watcher! Come see the eighth brass calibration vane unlocked beside the ledger. When we sight the transit simultaneously from here and from Gārdans-Brāit's Three Watchers across Lake Erehwon, the parallax pins the shattered torus's westward nodal drift to the fraction of an arc-minute.",

	# Gate 2: abora_shrine.cantor_verse_circle (npc:lead_damsel_cantor)
	"cantor_generic_welcome":
		"Peace to your climb, pilgrim. Rest upon the cedar steps above the crater drop and listen as the seven bridges carry the Song of the Decree across the water — the air up here holds every note like glass.",
	"cantor_antiphonal_circle":
		"Your footsteps have answered all eight spokes of the caldera rim! Step forward to the Grand Dulcimer: the eighth peg waits bare for a witness of the Song. Strike the open string with us and let your voice complete the antiphonal stanza across Mount Abora's mirror.",

	# Gate 3: abora_shrine.patron_libation_rite (npc:azure_dream_steward)
	"steward_generic_hospitality":
		"May the Azure Dream cool your brow after the switchback climb. Help yourself freely to hot butter-tea and honeyed milk from the sunken Refuge hearth — every road up Mount Abora meets as equals here.",
	"steward_patron_or_boatman_rite":
		"Hail to a true friend of Lake Erehwon's crossings and courts! I have set aside a cobalt-glazed ceremonial honey-milk ewer in the herbarium for your descent to the Crater Mirror, along with the old boatmen's weather-lore of south-shore squalls.",
}

const ROLE_TALK := {
	"azure_dream_steward": "May the Azure Dream cool your brow after the switchback climb. Warm butter-tea waits inside the sunken Refuge.",
	"blue_caretaker": "Keep the felt airlock curtain drawn behind you — the summit wind bites sharp, even though the air is rich and dense.",
	"lead_damsel_cantor": "Rest upon the chanting steps and listen as the cedar dome carries the seven strings out across the crater lake.",
	"damsel_cantor": "We never string the eighth peg. A pilgrim's voice or a turning prayer wheel supplies the note the broken sky forgot.",
	"luthier": "Dry alpine air seasons Himalayan cedar better than any kiln on the lakeshore — tap a rib and hear it ring.",
	"ephemeris_keeper": "Every two hours and twenty-eight minutes the Station sweeps overhead and doubles itself across the Mirror Terrace.",
	"history_monk": "Eight hundred years of transit logs lie stacked beside this desk; not once has the crater lake spilled over its lowest rim notch.",
	"glazier_keeper": "Mind the moonglass vanes — we ground them from potch glass to split sunlit cyan cleanly from umbra amber.",
	"beacon_monk": "From the northern alidade you can trace the smoke line all the way east toward Lāiṭ-Hāus and the Flashing Eye.",
	"crimson_monk": "Even the Crimson Order walks Mt. Abora's kora with eyes lowered; here the eight spokes rest in peace.",
	"white_healer": "Your ears pop on the climb from the lake, yet the summit air is richer than lowland plains — it is wind-chill, not thin air, that tires climbers.",
	"violet_scholar": "Notice the lotus flagstones underfoot: walk clockwise with eyes lowered and the carved rhythm guides every turn.",
	"pilgrim": "Six switchbacks up from the lake! One mug of hot salted butter-tea in the Refuge makes a new soul of you.",
	"noble_patron": "Down in Erehwon the summer heat clings like wet silk; up here on the rim the sky tastes like cold spring water.",
	"pack_porter": "Honey jars, milk curd, and brick tea up the hoist every Manḍē — never drop a stoneware crock over the south cliff!",
	"orchard_poet": "A damsel with a dulcimer above a mirror of sapphire water — no wonder every poet in Xanadu climbs here once before they die.",
}


static func note(id: String) -> Dictionary:
	return NOTES.get(id, {"title": "Summit Stone", "body": "Weathered volcanic andesite worn smooth by mountain wind and pilgrims' palms."})


static func talk(role: String) -> String:
	return str(ROLE_TALK.get(role, "Peace to your climb along Mount Abora's rim."))


static func gated_talk(dialogue_key: String) -> String:
	return str(GATED_TALK.get(dialogue_key, ""))


static func say(id: String) -> String:
	return str(note(id).get("body", ""))
