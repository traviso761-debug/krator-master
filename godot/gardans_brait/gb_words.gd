extends RefCounted
## GĀRDANS-BRĀIT TRIO-MEGALITH SHRINE TEXT, DIEGETIC NOTES & ROLE-FLAG DIALOGUE (2026-12-30).
## Strict Rule: Zero internal code identifiers in any player-facing text.
## Strict Opt-In Role-Flag Contract: Default (flags = {}) returns warm generic traveler dialogue;
## role-gated lines fire ONLY via core/quest/roles/gardans-brait-megalith.json!

const NOTES := {
	# Zone I: orchard_gate_rills
	"orchard_gate": {
		"title": "The Apricot-Bluff Gate of Gārdans-Brāit",
		"body": "Forty-eight metres above Lake Erehwon, terraced apricot and citrus boughs lean over golden travertine walls. Behind the glazed turquoise portal ahead, three dark pre-Cataclysm monoliths pierce the sky like blackened tuning prongs.",
	},
	"apricot_basket": {
		"title": "Apricot & Citrus Orchard Harvest Basket",
		"body": "Woven reed baskets brimming with sun-warmed Gārdans apricots — three hundred tonnes of gilded fruit go east across the lake to Erehwon every summer, watered by the mountain spring-head above the shrine.",
	},
	"water_weir": {
		"title": "Spring-Head Bronze Rill Water-Weir Gate",
		"body": "A heavy cast-bronze sluice paddle dividing the cold mountain spring between three stone channels: east toward the merchant summer villas' garden rills, center up into the Sanctum Water-Mirror Dish, and west down to the poor grain terraces. Fresh chisel notches on the bronze quadrant have wedged the flow sharply east toward the villas.",
	},
	"spring_cistern": {
		"title": "East Rill Aqueduct & Villa Stair",
		"body": "Bright turquoise water tumbles along carved travertine troughs from the weir gatehouse straight into the walled summer villas of Erehwon's great merchants.",
	},

	# Zone II: kora_cloister
	"prayer_wheels": {
		"title": "Sixty-Four Copper Kora Prayer-Wheel Banks",
		"body": "Hammered copper cylinders embossed in Tocharian Decree script line all four wings of the shaded cloister. Pilgrims walk thrice clockwise spinning each bank — and whenever the Broken Station climbs overhead, the drums turn faster as if eager to match its arc.",
	},
	"honey_milk_pitcher": {
		"title": "Honey-Milk Sacramental Pitcher & Cup",
		"body": "Burnished brass ewers set in a cool travertine niche beside the South Pishtaq, filled fresh each morning from the shrine dairy behind the north wall. You draw a warm cup of mountain milk sweetened with apricot-blossom honey.",
	},
	"great_wheel": {
		"title": "The Gilded Great Kora Wheel",
		"body": "Two metres tall in beaten brass and cobalt lacquer, turning silently on an oiled bronze spindle. The Decree forbids speaking above a whisper along the cloister walk — though muffled chanting drifts steadily from the western acoustic shell.",
	},

	# Zone III: triplet_sanctum
	"megalith_north": {
		"title": "The North Apex Watcher (Standing Megalith I)",
		"body": "Nearly eight metres of fluted dark metal-stone set untouched in an octagonal apron of honed basalt. No Xanadui mason ever laid mortar against its base; the entire sanctuary was raised around the three stones in silent deference.",
	},
	"megalith_sw": {
		"title": "The South-West Watcher (Standing Megalith II)",
		"body": "Identical to its twin brothers down to every oxidized bronze inlay groove. Between passes it feels as cold as winter basalt; when the Broken Station climbs past fifty degrees, a crisp third-interval hum vibrates right through your palm.",
	},
	"megalith_se": {
		"title": "The South-East Watcher (Standing Megalith III)",
		"body": "Its split central cleft faces inward across the black-basalt Water-Mirror Dish toward the other two stones. Faint arcs of cyan light — or urgent saffron-amber during a dark shadow pass — shimmer along the ancient metal traces.",
	},
	"water_mirror": {
		"title": "Central Black-Basalt Water-Mirror Dish",
		"body": "A four-metre sunken dish of polished black stone ringed with inlaid brass azimuth ticks from zero to three hundred sixty degrees. When the weir sends clear spring water up the central conduit, the still pool mirrors both the three glowing monoliths and the Broken Station crossing the open sky above.",
	},
	"choir_braziers": {
		"title": "Twelve Shadow-Pass Saffron Choir Braziers",
		"body": "Wide bronze bowls heaped with orange-gold saffron resin around the octagonal Sanctum perimeter. By Decree law, whenever the Broken Station enters Krator's dark umbra shadow overhead, these bowls flare high and the priesthood sings louder, not quieter.",
	},

	# Zone IV: ephemeris_gallery
	"astrolabe": {
		"title": "Live Station-Tracking Brass Meridian Astrolabe",
		"body": "An intricate geared brass ring mounted on the open-sky Meridian Deck, its sighting arm tracking the Broken Station across its 2.4689-hour orbit in real time. From here you may quietly wait out the minutes until the next blazing sunlit pass or the next dark umbra shadow transit.",
	},
	"meridian_alidade": {
		"title": "Celestial Meridian Sight-Alidade",
		"body": "Dual-ring brass sighting vanes calibrated to the open northern sky cone above the Three Megaliths. The north cloister roof was kept deliberately low so every pass above fifteen degrees sails clear above the stone crowns.",
	},
	"erehwon_spyglass": {
		"title": "Erehwon Skyline Brass Spyglass",
		"body": "Mounted in the eastern Lake Erehwon Overlook Loggia. Looking ten kilometres east across dazzling turquoise water, the gilded Pleasure Dome and terraced citadel spires of Erehwon gleam unmistakably against the opposite shore.",
	},
	"transit_charts": {
		"title": "Grammarians' Nodal Precession Transit Table",
		"body": "Inlaid brass degree plates and indigo-bound vellum charts mapping how the Broken Station's track slips one-and-a-half degrees westward each day across Krator's sky.",
	},

	# Zone V: singers_amphitheater
	"acoustic_baffle": {
		"title": "Brass Parabolic Acoustic Focus Baffle",
		"body": "A sweeping hammered-bronze concave dish set inside the western acoustic alcove, aimed straight east through the triple cloister arches toward the Three Megaliths. Rotating its geared brass screw locks the echo into a ringing third-chord that carries straight down through the basalt floor.",
	},
	"singers_locker": {
		"title": "Hidden Singers' Heretic Song-Scroll Locker",
		"body": "Tucked behind a cedar bench in the Singers' vestry: contraband pitch-charts wrapped in Begging-Bowl cloth. The orthodox Grammarians insist on silent eyes-lowered kora — yet the Singers believe matching the three stones' harmonic thirds can mend the Broken Wheel overhead.",
	},

	# Zone VI: grammarians_house
	"ephemeris_ledger": {
		"title": "Four-Hundred-Year Sound-Grid Ephemeris Ledger",
		"body": "Thick indigo-bound registers recording every sunlit ignition and umbra shadow-pass since Gārdans-Brāit's first apricot orchards were terraced. Marginal glosses note that the three stones sing slightly louder after every eclipse season.",
	},
	"honey_dairy": {
		"title": "Shrine Kitchen & Honey-Milk Dairy",
		"body": "Tinned copper cauldrons simmering over a clean brick hearth beside dripping frames of golden apricot-blossom honeycomb and cool earthenware milk crocks.",
	},
	"guest_cells": {
		"title": "Visiting Saffron-Order Archivist's Desk",
		"body": "Neatly arranged brass calipers, copper wire spools, and sketches of hexagonal subterranean shafts. A visiting History Monk from Oidong has been descending the north stair every Vensde afternoon with an insulated galvanometer.",
	},

	# Zone VII: villa_pavilion_annex
	"villa_samovar": {
		"title": "Summer-Villa Gilded Tea Samovar",
		"body": "A gleaming brass samovar steaming beside turquoise marble rills diverted from the mountain spring. Beneath the chased silver tea tray rests a folded sheet of heavy court parchment sealed in pale jade wax.",
	},
	"launch_postern": {
		"title": "Private Lake-Launch Iron Postern",
		"body": "A narrow iron-studded wicket opening onto the steep switchback down to the villa's private lake dock. Fresh wet boot-prints and drops of refined Erehwon lantern oil mark last evening's dusk arrivals.",
	},

	# Zone VIII: resonator_crypt
	"coil_meter": {
		"title": "Oidong History Monk's Inductive Coil Meter",
		"body": "A delicate Saffron-Order brass galvanometer clamped with braided copper leads straight onto the buried hexagonal shaft of Megalith II. Whenever the Broken Station rises overhead, the needle sweeps hard right across its ivory dial.",
	},
	"historian_chest": {
		"title": "Oidong Historian's Resonance-Locked Field Chest",
		"body": "An iron-bound archival chest fitted with an acoustic bronze reed-latch tuned to the harmonic third-chord of the Three Megaliths.",
	},
	"ceramic_conduit": {
		"title": "Sub-Megalith Pre-Cataclysm Ceramic Coil Conduit",
		"body": "Three monumental hexagonal metal-stone shafts plunge straight down through the bedrock from the exact pedestals of the standing monoliths above, bound together in a buried equilateral triangle by warm white-ceramic and copper-coil conduits that pulse in lockstep with the Station overhead.",
	},
	"crypt_stair_note": {
		"title": "Sub-Megalith Excavation Stair",
		"body": "Gingerly cut six metres down through dark volcanic bluff rock so the shrine's foundations never disturb the alien roots below.",
	},
}

## Role-flag-keyed dialogue table (referenced by core/quest/roles/gardans-brait-megalith.json!)
const GATED_TALK := {
	# Gate 1: gardans.station_ephemeris_gloss (npc:senior_keeper)
	"keeper_generic_traveler": "Peace to your walk, traveler. Step gently around the three standing stones — they stood on this bluff long before Erehwon raised its first dome. Walk clockwise along the copper wheels, and look up when the Broken Wheel crosses the northern sky.",
	"keeper_ephemeris_watcher": "Ah — an eye trained to the heavens! Welcome, Watcher. Come up to the Meridian Deck with me: the nodal drift has shifted another one-and-a-half degrees west since last week, and the brass alidade is calibrated for the sixty-six-degree transit. You have full leave to inspect our four-century transit log in the study.",

	# Gate 2: gardans.villa_coded_letter (npc:villa_steward)
	"steward_generic_traveler": "Good day from the summer terrace! Fine spring for apricots, isn't it? Mind the wet marble by the garden rills — the bees are thick in the citrus blossoms today, and the dry season makes every drop precious.",
	"steward_noble_correspondence": "Your pardon — I did not recognize your house seal at first glance. The tea samovar in the inner loggia is kept warm for our dusk visitors from the Heir's court; the jade-wax dispatch beneath the tray awaits your eyes before tonight's dark pass.",

	# Gate 3: gardans.water_weir_reaction (npc:orchard_villager)
	"villager_generic_orchard": "Every spring the mountain cistern runs bright, and yet our lower grain ditches dry out by midday while the villas' marble pools brim over. Still — when those three great stones light up the ridge, a body forgets his thirst for half an hour.",
	"villager_weir_shifted_reaction": "You shifted the bronze weir gate yourself! Hear the water singing down the west terrace troughs again — and look how clear the Sanctum's Mirror Dish filled! The villa steward will be spitting apricot pits by sundown, and every orchardist on this bluff owes you a basket of fruit.",
}

const TALK := {
	"head_grammarian": "Walk the kora in silence, eyes lowered until the stones speak. Those Singers crowding our west alcove forget that the Broken Wheel answers discipline, not noise.",
	"grammarian": "Sixty-four copper drums, oiled every Tarsde morning. When the Station climbs past fifty degrees, even an unpushed wheel trembles on its spindle.",
	"watcher": "We track every rise from fifteen degrees to zenith — six passes a day, each two hours and twenty-eight minutes apart.",
	"dairy_steward": "Warm mountain milk and apricot honey from the north terrace. Take a cup from the cloister niche before you climb to the balcony.",
	"historian_monk": "Fascinating ceramic insulation beneath this bluff... merely checking drainage damp for the Oidong annals, traveler, nothing more.",
	"singer": "Keep your voice low until the cyan glow starts! Listen closely when all three stones wake — they hold a clean third-chord across the basalt dish.",
	"villa_owner": "Ten kilometres from Erehwon's dust and noise, with mountain spring rills running straight under our tea cushions. That bronze weir gate is best left untouched, thank you.",
	"villa_gardener": "Prune the apricot suckers before noon and skim fallen blossoms from the marble rills before dusk.",
	"heir_emissary": "We are merely lake merchants escaping Erehwon's heat for the evening vigil. Enjoy the orchard vista, traveler.",
	"villa_guard": "Public pilgrimage ends at the terrace stair, traveler. Keep to the open rill court unless the steward admits you.",
	"orchardist": "Three hundred tonnes of apricots leave this bluff every year — if the spring rill reaches our trees before the summer villas drink it dry!",
	"pilgrim": "We took the morning launch straight out of Erehwon just to see the three standing stones blaze blue at high pass!",
	"boatman": "Calm water off the west landing today — thirty minutes back to Erehwon's gilded quay once the midday transit fades.",
}

const WHO := "A traveler from Erehwon visiting Gārdans-Brāit's orchard shrine"


static func of(_zid: String) -> Array:
	return []


static func hint(_zid: String, _prompt: String, _p: Vector3) -> Dictionary:
	return {}


static func note(id: String) -> Dictionary:
	return NOTES.get(id, {"title": id.capitalize(), "body": ""})


static func talk(role: String) -> String:
	return str(TALK.get(role, "A quiet nod beneath the blossoming apricot boughs."))


static func gated_talk(dialogue_key: String) -> String:
	return str(GATED_TALK.get(dialogue_key, "A quiet greeting beside the orchard rills."))
