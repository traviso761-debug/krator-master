extends RefCounted
## EREWHON IZIZ EMBASSY NOTES, INSPECTIONS & OPT-IN ROLE-GATED DIALOGUE.
## Strictly follows core/quest/roles/erewhon-iziz-embassy.json:
##   - Defaults to generic stranger courtesy when flags = {}
##   - Unlocks exact role-gated dialogues ONLY when KQuestFlags.can_trigger(gate_id) is true
##   - Strictly ZERO internal code identifiers in any user-facing prompt or caption!

const WHO := "A traveler inside the copper-domed Iziz Embassy & Trade Mission in Erehwon's waterfront district, carrying a brass vernier caliper, an imperial treaty pass, and a copper exchange tally."

const NOTES := {
	"fondaco_limit_stele": {
		"title": "Extraterritorial Boundary Stele & Protecting-Power Mast",
		"body": "Carved in straight-cut Izani capitals beside Tocharian treaty borders, this sandstone stele marks the exact Sovereign Fondaco threshold granted by the Sultanate of Xanadu. Beside it rises the Protecting-Power Mast flying the Sun-and-Orb pennant beside Dasri's neighboring spice-khan wall — a reminder that diplomatic immunity here lasts only so long as the pouch seal remains clean.",
	},
	"courier_six_wheeler": {
		"title": "Armored Six-Wheeler Courier & Two Horns Split-Tally Board",
		"body": "Painted desert cream with an Iziz-orange stripe, gilt eight-rayed sun flanks, and a scalloped orange-and-cream cargo awning, this rebuilt Ancient six-wheeler carries urgent dispatches and crated mech joints across the Catch road. Hanging beside its rear wheel, a notched cedar split-tally board records the four-percent caravan toll paid to Two Horns just down the block.",
	},
	"catulus_survey_drone": {
		"title": "Catulus Hound-Sized Survey Drone on Hydraulic Cradle",
		"body": "Suspended safely within a compact orange-framed service cradle, this nimble hound-sized Ancient survey drone ticks softly as its amber optical lens sweeps and its four articulated legs cycle through calibration. Respecting the Twins pass 3.5 x 3.2-metre choke-gauge and Xanadu's ban on foreign combat walkers inside Erehwon, only light survey drones and crated actuator spares pass through this yard.",
	},
	"actuator_caliper_bench": {
		"title": "Mech-Actuator Shipping Racks & Forgemaster's Caliper Bench",
		"body": "Row upon row of oiled bronze pistons, iron drive linkages, and numbered crates fill the shed — Iziz's continental monopoly in war-walker replacement parts bound for Xanadu's buyers. Beside the Forgemaster's brass calipers rests a finely wound clockwork curio crafted as an embassy gift.",
	},
	"vinzenda_bust_lararium": {
		"title": "Emperor Vinzenda IX Bust Lararium & Sovereign Dais",
		"body": "Set within a teal-banded marble lararium beneath the ribbed verdigris-copper dome, the sculpted bust of Emperor Vinzenda IX wears a freshly braided green-and-gilt victory laurel celebrating the recapture of Hook — projecting imperial confidence even as the Crater's war-forges strain for rare earths.",
	},
	"sun_ray_lectern": {
		"title": "Art Deco Sun-Ray Bronze Lectern & Trade Protocol",
		"body": "Chased bronze sun-rays fan behind an open parchment treaty scroll setting forth the existential bargain binding Iziz and Erehwon: imperial mech parts, ironwork, and hired Watch musketeers flowing west in exchange for eighty-two percent of the rare-earth ores keeping the Crater's war-walkers marching against Voth.",
	},
	"dome_chandelier_switch": {
		"title": "Audience Dome Electric Chandelier Switch-Panel",
		"body": "Heavy porcelain-backed brass toggles route steady municipal filament current drawn straight from Erehwon's powerhouse across Fondaco Avenue. Throwing the circuit shifts the Audience Dome's great chandelier, the tower radio, and the subterranean vault lamps between crisp electric light and warm emergency battery amber.",
	},
	"factors_exchange_scale": {
		"title": "Twin-House Factors' Balance & Fresh Diplomatic Pouch Seal",
		"body": "Between the rival crimson counters of House Getmastarz and the teal bays of House Goldanda stands an agate-edged assay balance weighing rare-earth samples and exchanging twenty gold quds for one Izani Talent. Resting freshly cast beside the pan lies a bright lead half-tonne Diplomatic Pouch seal — unmarred, unlike the tampered twin hidden upstairs.",
	},
	"musketeer_contract_desk": {
		"title": "Izani Watch Hired-Musketeer Contract Ledger",
		"body": "Stiff wax-sealed rosters track companies of copper-sallet Izani musketeers contracted by Xanadu's Treasury to guard Strongwall and Gihon's bullion roads. Every mercenary posted abroad earns silver and hard currency that flows straight back into the Crater's war chest.",
	},
	"solar_chapel_altar": {
		"title": "Whitewashed Imperial Solar Chapel & Flamen Altar",
		"body": "Beneath a tranquil sunlit cupola washed in warm desert cream, a chased gilt Sun-and-Orb relief glows softly over beeswax tapers. Here the embassy's Solar Flamen keeps daily dawn liturgy away from the clatter of the parts yard and the haggling of the Bourse.",
	},
	"municipal_transformer": {
		"title": "Municipal Powerhouse Conduit & Armored Transformer Closet",
		"body": "Thick armored copper conduits enter under the south wall straight from Erehwon's municipal generator across Fondaco Avenue, humming softly at fifty cycles through oil-cooled porcelain coils. A heavy master knife-switch controls filament illumination across the entire embassy.",
	},
	"crater_map_table": {
		"title": "Inlaid Crater & Catch-Road Strategic War-Map Table",
		"body": "Polished mahogany and veined stone map the Crater Rim, the Ring Sea, newly retaken Hook, Voth's counter-push along the passes, Talia's Order Keepwell, Pylon, and the long lifeline road to Erehwon. A small amber indicator lamp beside the rim flashes whenever the Catulus survey drone cycles its optical telemetry downstairs.",
	},
	"legate_armillary_shelves": {
		"title": "Imperial Legate's Brass Armillary & Diplomatic Library",
		"body": "Interlocking brass celestial rings crown an oiled mahogany study lined with sealed dispatches linking Iziz, Dalab's reciprocal envoys, and the Order of Historians' archive at Talia — tracing how delicately the Empire must court neutral powers while Voth presses the rim.",
	},
	"quiet_copy_fan_latch": {
		"title": "Watch Intelligence Quiet-Copy Optical Bench & Cracked Pouch Seal",
		"body": "Behind a pivoted Art Deco fan-screen concealed along the Legate's east wall lies a hushed espionage attic bathed in green-shaded lamp glow. Spread across dark velvet sit a half-disassembled Iron Republic prism spyglass, a charcoal rubbing of a Rare Devisers sonic resonator, a live cipher ticker linked to the tower radio — and a lead Diplomatic Pouch seal cracked and re-soldered with a hairline crescent nick!",
	},
	"ancient_radio_console": {
		"title": "Salvagers' Repaired Ancient-Radio Relay Console (+11.0 m)",
		"body": "Housed inside the cool wind-catcher shaft, an Ancient white-alloy transceiver grafted onto mahogany drawers and salvaged copper coils crackles with cyan-green waveform static. Locking the Strongbow-to-Talia carrier band sends fresh cipher pulses straight down to the Quiet-Copy ticker in the Chancery attic.",
	},
	"badgir_louver_wheel": {
		"title": "Four-Sided Badgir Wind-Catcher Damper Wheel",
		"body": "Spoked iron gearing adjusts tall cedar louvers opening to all four compass points, catching cool northern breezes off Lake Erehwon and funneling downdraft air directly into the Imperial Legate's Salon and ground-floor cloisters below.",
	},
	"roof_heliograph_sight": {
		"title": "Optical Heliograph Roof Deck (+22.0 m)",
		"body": "Twenty-two metres above the street, a gimbaled brass signaling mirror commands sweeping views north over sapphire Lake Erehwon toward Strongbow Lift's southern rim and south-west straight down onto the smoking chimneys of the Rare Devisers' district barely one hundred fifty metres across Fondaco Avenue.",
	},
	"spectral_assay_bench": {
		"title": "Subterranean Rare-Earth Spectral Assay Bench (-3.6 m)",
		"body": "Three and a half metres beneath the Audience Dome, hooded electric bulbs and a prismatic mineral lamp illuminate trays of sparkling rare-earth ores and heavy alloy ingots — the irreplaceable mineral lifeline keeping Emperor Vinzenda IX's war-walkers running.",
	},
	"pouch_weigh_cage": {
		"title": "Half-Tonne Customs-Immune Diplomatic Pouch Weigh-Cage (-3.6 m)",
		"body": "Suspended from an iron steelyard inside the barred strongroom, the sovereign diplomatic cargo cage reads an alarming 498 of 500 kilograms. Tucked beneath legal crates of rare-earth ore sits a matte black-lacquer crate stamped with the exact hairline crescent-nick lead seal from the Watch Quiet-Copy attic — contraband Deviser and Republican optics smuggled under treaty immunity!",
	},
}

## Exact dialogue keys referenced in core/quest/roles/erewhon-iziz-embassy.json!
const DIALOGUE := {
	# Gate 1: iziz_embassy.legate_salon_audience (npc:imperial_legate)
	"legate_watch_generic_courtesy": "Welcome to the House of the Sun and Orb, traveler. The Watch escorts unaccredited guests to the ground-floor Factors' Bourse and Solar Chapel; private upstairs audiences require Xanadui noble rank, a royal summons, an Orchard laurel, or pouch accreditation.",
	"legate_crater_map_audience": "Ah — your credentials precede you. Come beside the Crater map: Hook flies the Sun again, yet Voth presses hard and our war-forges thirst for Erehwon's rare earths. Let us speak plainly of licences, mercenary quotas, and what crosses the Twins.",

	# Gate 2: iziz_embassy.strongbow_caravan_pouch (npc:getmastarz_chief_factor)
	"factor_generic_bourse_trade": "Twenty gold quds to one Izani Talent, weighed clean on House Getmastarz's agate beam. Ordinary cargo schedules are posted on the arcade board; the subterranean diplomatic pouch cage is sealed to accredited couriers only.",
	"factor_pouch_weigh_access": "A Strongbow dispatch and Two Horns tally — excellent! Step right past the iron strongroom grate below: Goldanda has been packing our half-tonne pouch suspiciously near five hundred kilos, and we need an impartial eye on the Twins four-percent split.",

	# Gate 3: iziz_embassy.deviser_salvage_parley (npc:watch_quiet_copy_agent)
	"watch_generic_workshop_politeness": "Erehwon's artificers across Fondaco Avenue do admirable work, truly. Do keep behind the cord by the Catulus service gantry — imperial survey optics are delicate instruments.",
	"watch_deviser_rivalry_parley": "So the Rare Devisers vouch for you across the street? Spare me the polite bow, then. Tell your friends we already know what their sonic resonators hum at — though if they want clean Iziz actuator brass in trade, my door behind the fan-screen stays unlatched.",

	# General ambient citizen dialogue
	"chancery_scribe": "Every word between the Legate and the Crater goes out twice — once by six-wheeler courier over the Catch, and once in coded bursts when the Ancient radio catches Strongbow's window.",
	"solar_flamen": "May the steady sun temper pride with measure. Even an empire that retakes a city must kneel for light.",
	"herald_attache": "Tonight's electric chandeliers burn straight off Erehwon's powerhouse across the avenue — not a single tallow drip on the dining klinae.",
	"chancery_clerk": "Three ledger books for one rare-earth shipment: one for Getmastarz, one for Goldanda, and one for Xanadu's harbour assessor.",
	"getmastarz_clerk": "House Getmastarz bid fair on every tonne of heavy earth before Goldanda tried buying out the crane porters!",
	"goldanda_chief": "Getmastarz talks loudly of honor, yet our boats moved twice as many actuator crates through the Twins gauge last month.",
	"goldanda_clerk": "Four percent to Two Horns on the road, twenty quds to a Talent at the table, and every gram tallied before Tarsde's pouch sealing.",
	"forgemaster": "Measure every crate twice against the orange 3.5 by 3.2-metre Twins frame! Nothing wider clears the pass, and Xanadu allows zero siege walkers inside Erehwon.",
	"watch_mc02": "Keep clear of the Courier turning lane and show your tally at the check-post, citizen. Copper sallets watch both gates.",
	"praetorian": "Stand back from the Legate's dais unless called forward by the Herald.",
	"hired_musketeer": "Our company ships west for Strongwall at dawn — Xanadu pays in heavy gold quds and keeps our powder dry.",
	"courier_crew": "Six balloon tyres, rebuilt Ancient turbine, fresh lung-salt tins in the locker — she'll clear the Catch dust before moonrise.",
	"xanadu_envoy": "An electric chandelier under a verdigris copper dome — Iziz knows how to stage a victory toast, even while bargaining desperately for ore.",
	"two_horns_clerk": "Notch for notch on the cedar split-tally: four percent clean toll from Fondaco Gate to the Twins, signed by both halves.",
	"dasri_merchant": "Our spice-khan wall has stood beside this plaza for thirty years — good neighbors, provided their orange awning stays on their side of the stele!",
	"deviser_broker": "Funny how Iziz's Watch clerks keep buying broken prism lenses across the avenue while pretending they only care about iron hinges.",
	"dalab_attache": "Dalab sends green-clad greetings to both Lake Erehwon and the Crater. Our peoples remember well who keeps treaties when war presses the rim.",
}


static func note(id: String) -> Dictionary:
	return NOTES.get(id, {"title": "Iziz Embassy Inspection", "body": "Warm sandstone ashlar, vivid Iziz orange trim, and hammered verdigris copper mark Emperor Vinzenda IX's Erehwon mission."})


static func talk(key: String) -> String:
	return str(DIALOGUE.get(key, "Safe passage beneath the Sun and Orb, traveler."))


static func caption(id: String) -> String:
	var n := note(id)
	return str(n.get("title", "Iziz Embassy"))


static func about(id: String) -> String:
	var n := note(id)
	return str(n.get("body", "Crafted in the Imperial Crater vernacular."))
