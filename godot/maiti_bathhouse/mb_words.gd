extends RefCounted
## MĀITI-PHĀUNTAN HERO BATHHOUSE TEXT, DIEGETIC NOTES & ROLE-GATED DIALOGUE (2026-12-30).
## Strictly honors core/quest/roles/maiti-phauntan-bathhouse.json:
##   - Generic stranger mode (flags = {}) yields courteous public bathhouse dialogue.
##   - `maiti.aristocratic_retreat_pass` unlocks `steward_noble_retreat_welcome`.
##   - `maiti.heir_incognito_parley` unlocks `envoy_lattice_suite_parley`.
## ZERO English text appears on any 3D sign, pool plaque, or ledger mesh.

const NOTES := {
	# Zone I: ghat_launch_quay
	"launch_bell": {
		"title": "Noble Launch Mooring Bell",
		"body": "Cast in Erewhon bell-bronze and hung beneath a tiled hood at the pierhead. One sharp strike announces an arriving launch on the south-east circuit — summoning palanquin bearers, lighting the ramp lanterns, and cueing the hammered dulcimer musicians on the upper loggia.",
	},
	"bridge_toll_ledger": {
		"title": "Ālph Bridgehead Toll & Corrosion Ledger",
		"body": "Beside the harbour clerk's inkstand rest three iron bridge cramps pitted green and hollow by lake-shore sulfur mist. The ledger lists eleven seasons of bridge repair tolls collected at the first span over the River Ālph three point eight kilometres northeast — and almost half the coin remitted nowhere on the Sultan's books.",
	},
	"lustral_steps": {
		"title": "Pilgrims' Lustral Bathing Steps",
		"body": "Warm mineral water at thirty-eight degrees wells directly out of the travertine sill into Lake Erehwon's shallow edge. Pilgrims bound east for the Flashing Eye volcano sanctuary wash hands, face, and sandals here before taking the shore road to Sani-Grīnari.",
	},

	# Zone II: fountain_forecourt
	"fountain_gauge": {
		"title": "Mighty Fountain Sinter Basin & Pressure Gauge",
		"body": "Every twelve minutes the volcanic throat beneath the opaline sinter rim builds head until a steaming column forces skyward in the thick valley air. A bronze dial marked in Xanadui numerals reads sixty-eight degrees at the spring-head manifold below.",
	},
	"samovar_tap": {
		"title": "Public Samovar & Spiced-Tea Arbor",
		"body": "A tall hammered-copper samovar hissing beneath striped lake-cloth shade. Four qud buys a glazed porcelain cup of ginger, wild mint, and lake-shore citrus — the drink bathers take while cooling between hot soaks.",
	},

	# Zone III: grand_hammam
	"gobek_tasi": {
		"title": "Grand Hammam Heated Marble Göbek Taşı",
		"body": "An octagonal platform of gold-veined travertine heated from underneath by the geothermal flue. Twenty-four turquoise star-oculi pierce the fourteen-and-a-half-metre dome overhead, throwing slow shafts through fragrant mineral steam onto fishers, pilgrims, and merchants alike.",
	},
	"kurna_taps": {
		"title": "Copper Kurna Hot & Cold Mixing Taps",
		"body": "Twin burnished-copper spigots mounted over a carved marble wall basin: scalding sulfur-spring water on the left, cool mountain-fed Lake Erehwon water on the right. Every bather blends their own bowl before pouring it over their shoulders.",
	},
	"oil_rub_bench": {
		"title": "Perfumed Oil & Pumice Rubbing Bench",
		"body": "Warm veined marble beside shelves of volcanic pumice stones and cedar-saffron flasks. Eighteen qud secures a phial of Māiti-Phāuntan aromatic rubbing oil pressed with valley cedar and saffron stamens.",
	},

	# Zone IV: white_lily_annex
	"cure_pool_petition": {
		"title": "White Lily Sulfurous Cure Pool & Formal Petition",
		"body": "Pale sage-milky mineral water rich in dissolved sulfur salts, hushed beneath cool alabaster lamps. On the cedar lectern lies the Order of the White Lily's sealed petition from Qiblai and Erehwon: requesting a permanent silent healing annex — an austerity the hereditary Bath-Masters resist beside the Pleasure-Dome's music and sorbet.",
	},
	"herbal_alembic": {
		"title": "White Lily Herbal Infusion Alembic",
		"body": "A spotless copper gooseneck still simmering sky-poppy petals, mountain camomile, and crystal opaline sinter salts. Turning the condensation tap yields a fresh glass jar of soothing White Lily cure bath-salts.",
	},

	# Zone V: retreat_lobby
	"jade_tally_desk": {
		"title": "Bath-Master's Jade-Tally & Guest Register",
		"body": "Carved nephrite pass-tallies hang in numbered rows beside the inlaid rosewood register. Scheduled arrivals from Erehwon occupy the upper suites: the Goldsmiths' Guild Syndic on Ṭyūsḍē, an unflagged fast skiff after dusk on Tarsḍē, and the Divan Vizier's Pleasure-Dome retinue through the weekend.",
	},
	"silk_wardrobe": {
		"title": "Aristocratic Perfume & Silk Hammam Wardrobe",
		"body": "Cedar-lined presses folded with gold-trimmed Xanadu lounge robes scented with attar of rose and sandalwood. Guests admitted to the upper Retreat wrap in silk before stepping out onto the lakefront Dulcimer Loggia.",
	},

	# Zone VI: aristocratic_suites
	"salsabil_valve": {
		"title": "Emerald Suite Rosewater Salsabil Valve",
		"body": "A carved marble ripple-chute inlaid with nephrite and brass, cooling sixty-eight-degree spring water over sculpted wave-baffles before it spills steaming into the Vizier's emerald plunge basin with a soft musical patter.",
	},
	"harem_lattice": {
		"title": "Carved Rosewood Harem Lattice Screen",
		"body": "Intricate star-and-octagram rosewood mashrabiya shielding the easternmost suite from corridor sightlines while letting warm scented drafts — and low voices — carry straight across the fretwork.",
	},

	# Zone VII: dulcimer_pavilion
	"dulcimer_dais": {
		"title": "Hammered Dulcimer & Musicians' Dais",
		"body": "Seventy-two brass and silver strings stretched across a carved mahogany soundbox overlooking the turquoise bathhouse domes and Lake Erehwon. Light felt-tipped hammers wake Lake Calm, Pleasure-Dome Reel, or the Pilgrim Kora Hymn.",
	},
	"nard_sorbet_table": {
		"title": "Inlaid Nard Backgammon & Mountain-Snow Sorbet Table",
		"body": "Mother-of-pearl points set into dark walnut beside silver bowls of snow packed down from the northern rim and steeped in pomegranate syrup. Visiting Erehwon guildmasters routinely wager twenty qud a round while watching launches round the cape.",
	},

	# Zone VIII: sulfur_hypocaust
	"diverter_manifold": {
		"title": "Geothermal Spring-Head Diverter Manifold",
		"body": "Three massive cast-bronze wheels straddling riveted copper mains that drink straight from the volcanic caldera flank. Re-routing the sixty-eight-degree pressure shifts eruption height at the Mighty Fountain, therapeutic steam in the White Lily Cure Pool, or rosewater flow in the Aristocratic Suites overhead.",
	},
	"underpool_eye": {
		"title": "Under-Pool Turquoise Glass Floor-Eye",
		"body": "Set directly into the vaulted basalt ceiling three point six metres beneath the Grand Public Hammam: a thick cast turquoise lens glowing with sunlit ripples from the bathers above. Wedged tight against the bronze overflow grille glints a lost Erehwon guild signet ring.",
	},
	"contraband_sluice": {
		"title": "Contraband Sulfur Sluice & Waxed Powder Casks",
		"body": "An unrecorded side-flume bleeding pure lemon-yellow sublimed sulfur blooms off the boiler vents directly into waxed oak casks bound for the hidden sea-cave. No Sultan's tithe stamp marks these barrels — only a notched smuggler's brass tally-bit.",
	},
}

## Explicit dialogue keys referenced by core/quest/roles/maiti-phauntan-bathhouse.json!
const ROLE_DIALOGUES := {
	"steward_generic_bather": "Welcome to the House of the Mighty Fountain, traveler. Public bath tickets are six qud at the vestibule, the lower sinter cascades and Grand Hammam dome are open until midnight, and hot ginger-mint tea is pouring at the arbor. The upper Aristocratic Retreat is reserved for registered households — or guests who purchase a Jade Retreat Pass for eighty-five qud.",
	"steward_noble_retreat_welcome": "Peace and warm waters upon your house! Our Jade-Tally register notes your standing at once — no pass fee is required. Your silk lounge robe is laid ready in the wardrobe, the rosewater salsabil in the Emerald Suite is steaming, and the Vizier's retinue is already gathering on the Dulcimer Loggia with news from Erehwon's Divan.",
	"envoy_generic_dismissal": "The retainer steps calmly across the carved lattice threshold, hand resting on a silk-wrapped baton: 'Pardon, traveler — the eastern Lattice Suite is reserved for a private household tonight. The public hammam and tea terraces below remain entirely at your leisure.'",
	"envoy_lattice_suite_parley": "Behind the rosewood mashrabiya, the veiled figure breaks a vermilion Gihon seal and lowers their voice: 'So the Heir's summons reached you before the Divan's clerks noticed. Listen closely — forty tonnes of Māiti-Phāuntan sulfur are declared on the Sultan's books, yet waxed powder casks leave the sea-cave below every Sa'arḍē night. Bring proof from the hypocaust sluice before dawn.'",
}

const ROLE_TALK := {
	"bath_master":  "Four generations of my line have tended the Mighty Fountain. Keep the mineral pressure steady, keep the nobles in rosewater and dulcimer music, and keep those White Lily monks from turning our domes into a silent cloister.",
	"steward":      ROLE_DIALOGUES["steward_generic_bather"],
	"attendant":    "Fresh linen by the marble curb, traveler. Mind the hot tap on the left kurna — straight off the volcano at sixty-eight degrees!",
	"waiter":       "Chilled pomegranate sorbet for the loggia, warm cedar towels for the suites — every launch bell means twenty more cups before dusk.",
	"musician":     "When the lake wind drops at evening, a single hammered dulcimer carries cleanly from the loggia all the way to the Noble Quay.",
	"plumber":      "Opaline sinter cakes shut a bronze valve in three weeks if you sleep on it. Give the manifold wheels a quarter-turn and listen to the pipes sing.",
	"lily_prior":   "Sulfurous waters heal corroded lungs and stiffened joints, yet our chronic patients from Qiblai must endure silk laughter through the wall. Sign our petition if you care for quiet medicine.",
	"lily_monk":    "Breathe the pale sage steam slowly — never rush out into the lake breeze while the mineral salts are still warm on your skin.",
	"patient":      "Three days in the White Lily pool took half the winter ache out of my chest. Worth every mile down from the high valley.",
	"guild_syndic": "A launch from Erehwon, three days in a hammered copper tub, and twenty qud across the nard board — tell me a finer bargain on Lake Erehwon.",
	"noble_guest":  "Watch the sinter cascades when the fountain erupts at noon; the steam hangs in the valley air like spun gold.",
	"vizier":       "Half the business of Erehwon's Divan is settled faster over sorbet on this loggia than in a month of ink and parchment across the water.",
	"courtier":     "Have you heard the Pleasure-Dome Reel up on the dais? Ask the musician to shift modes before the lamp-trees kindle at sunset.",
	"magnate":      "Sulfur, fish, and peace of mind — Māiti-Phāuntan ships forty tonnes of yellow cake to Erehwon and still keeps the best terrace on the lake.",
	"chamberlain":  "We inspect the suites before every launch docks; rosewater in the salsabil, fresh snow in the sorbet bowls, and silence behind the lattice.",
	"askari":       "Keep your pace measured on the palanquin ramp and leave steel checked at the Gatehouse, traveler.",
	"veiled_envoy": ROLE_DIALOGUES["envoy_generic_dismissal"],
	"envoy_aide":   "Our household arrived strictly for the quiet air and thermal cure; we take no visitors unannounced.",
	"boatman":      "Sixty-odd kilometres from Erehwon on the south-east circuit, and the warm water off the ghat keeps barnacles off our keel.",
	"pilgrim":      "We wash the road dust off at Māiti-Phāuntan's ghat before climbing east toward the Flashing Eye sanctuary.",
	"scraper":      "Yellow sulfur blooms crust fastest below the vents. We scrape the lawful terraces by day; who loads the night boats is no question for poor men.",
	"tollman":      "Look at the corroded iron cramps on the Ālph Bridge — sulfur mist eats iron like salt, yet the repair chest stays thin.",
	"smuggler":     "Just a fishing skiff sheltering under the east rocks, friend — nothing down in the sea-cave worth your lanterns.",
}


const WHO := "A traveler at Lake Erehwon's House of the Mighty Fountain"


static func of(_zid: String) -> Array:
	return []


static func hint(_zid: String, _prompt: String, _p: Vector3) -> Dictionary:
	return {}


static func note(id: String) -> Dictionary:
	return NOTES.get(id, {"title": id, "body": "Carved travertine and turquoise tilework of Māiti-Phāuntan."})


static func dialogue(key: String) -> String:
	return str(ROLE_DIALOGUES.get(key, ROLE_DIALOGUES["steward_generic_bather"]))


static func talk(role: String) -> String:
	return str(ROLE_TALK.get(role, "Warm waters and calm winds at the Mighty Fountain, traveler."))
