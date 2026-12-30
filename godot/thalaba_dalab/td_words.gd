extends RefCounted
## DALAB TRADE MISSION & BIO-HUB TEXT & LORE (2026-12-30).
## Voice: A Thalaba Road-Warden's Surgeon-Assessor sent by Thalaba's elder council to
## weigh the summer hearthseed tithe and quietly look into two missing valley muleteers.
## Canon: Fixed-width English appears ONLY on the pre-Cataclysm God-Terminal stele.

const NOTES := {
	# Zone I: bench_court
	"trilithon_gate": {
		"title": "The Tiwanaku Toll Trilithon",
		"body": "Two raw andesite monoliths bridged by a stepped lintel four point eight metres above the cobbles. Dalab's masons never bother dressing a wall smooth when a Giant can lift the whole boulder intact — the doorway is cut for a three-point-eight-metre guard first, and a man second.",
	},
	"weigh_beam": {
		"title": "Roadside Sulfur & Barley Weigh-Beam",
		"body": "Iron pans dusted yellow with Salphar calcaroni sulfur on the left, Thalaba barley chaff on the right. Two point eight parts grain, a quarter part salt, twelve hundredths sulfur — every mule-load that crosses East Bench Avenue feeds the green stoneware tuns north of the causeway.",
	},
	"lizard_rail": {
		"title": "Dalab Pack-Lizard Hitching Rail",
		"body": "Broad horned pack-lizards brought over the Northern Rift Rim, huddling close to the sun-warmed basalt curb in Thalaba's twelve-degree air. Their saddle-trees are laced with oiled cultured hide and smell faintly of alpine sage and damp clay.",
	},
	"sun_benches": {
		"title": "South-Facing Sun-Basking Benches",
		"body": "Slatted red-cedar benches tilted squarely into the highland noon. Green-skinned Dalabites sit here with bare forearms whenever the clouds break over Thalaba — what looks like idle leisure to a Xanadui townsman is half a meal to photosynthetic skin.",
	},
	"token_post": {
		"title": "Dagod's Token Exchange Post",
		"body": "An oiled-hide pavilion where Thalaba qud silver is weighed against turquoise stoneware Eye-Tokens. A townsman with a bad lung or a shattered knee buys tokens here before stepping south through the basalt dromos.",
	},

	# Zone II: healers_trade
	"healers_hearth": {
		"title": "The Healers' Hall Hearth",
		"body": "Warm cedar firelight — never the cold teal lamp the priests keep for their own rooms. No one in Thalaba denies the Mission's skill: set bones, clean mountain fever, salves that knit frostbite overnight. Goodwill is the cheapest wall a foreign enclave can build.",
	},
	"discharge_ledger": {
		"title": "Public Patient Discharge Ledger",
		"body": "Fourteen travelers logged since last autumn in neat Dalab creole beside Thalaba ink countersigns. Entries #11 and #12 — both valley muleteers down from the north trail with lung-rot — are closed in fresh turquoise ink: 'Discharged Recovered — Departed North'. Neither man ever paid toll at Pher's gate.",
	},
	"tithe_scales": {
		"title": "Sultan's 10% / 20% Haul Tithe Scales",
		"body": "Equal-arm brass balance certified by Thalaba's elders. This summer's Grōv-Kāmp gorge haul reads forty kilograms of dried hearthseed and eight tonnes of hearth-wax — twenty percent on rarities, ten on wax. Your cedar Tally-Stick fits the brass stamp cleanly.",
	},
	"herb_racks": {
		"title": "Highland Herb & Root Store",
		"body": "Bundles of alpine gentian, mountain juniper, and wax-sealed stoneware flasks arranged in tidy cedar racks. Everything grown or distilled here is exquisite; every stone holding up the roof was laid as rough as a sheepfold.",
	},

	# Zone III: reformation_clinic
	"clinic_dromos_note": {
		"title": "Compressed Basalt Dromos",
		"body": "Three steps up from the sunlit bench and the ceiling drops to two point six metres of dark, cold andesite. No 3.8-metre Giant could duck through this passage; the compression is half reverence and half lock.",
	},
	"vat_couch_rig": {
		"title": "Flesh-Shaper's Vat-Couch Rig (KMods)",
		"body": "Beneath the thirteen-and-a-half-metre celadon dome, cold teal-white God's light falls straight down an emerald biogel column onto a stoneware surgical cradle. Here the Arch-Biologist installs genuine cellular grafts — cat-eye retinas, myostatin fibre, bone-lace marrow — for those who bring Dagod's Tokens.",
	},
	"reagent_sightglass": {
		"title": "Glassed Reagent Drum Sight-Glass",
		"body": "A tall glazed stoneware tank fed by overhead copper lines from the Vat Hall across the avenue. The emerald inferior-biogel shimmers behind four framed glass panes — and behind the tank's eastern curve, a narrow iron maintenance door sits flush in the rough basalt wall.",
	},
	"recovery_vent": {
		"title": "Recovery Ward Stone Floor Vent",
		"body": "A warm amber ward of clean linen cots and herbal braziers. Yet kneeling by the narrow floor grate in the stone skirting brings up a thin draught of cold bleach, wet lime, and scrubbed rock from somewhere directly beneath the floorboards.",
	},
	"obs_gallery_screen": {
		"title": "Ceremonial Observation Gallery",
		"body": "Seven metres above the operating cradle, darkened teal-glass tracery lets the Arch-Biologist and High Priest watch every graft without being seen from the floor below.",
	},

	# Zone IV: biogel_vat
	"biogel_tuns": {
		"title": "Eight Ribbed Stoneware Biogel Tuns",
		"body": "Towering celadon-glazed fermentation vessels glowing cold green-amber from within. Barley starch from Thalaba's west threshing floors meets Salphar sulfur and highland salt inside these walls — the one unearthly light common labourers are permitted to work beside.",
	},
	"sulfur_valve": {
		"title": "Sulfur-Dosing & Thermal Flue Valve",
		"body": "A heavy cast-bronze wheel governing both the yellow sulfur-slurry feed into the tuns and the warm charcoal-flue damper running south beneath East Bench Avenue to the Gene-Garden and Clinic.",
	},
	"coldchain_press": {
		"title": "Cold-Chain Carboy Packing Press",
		"body": "Crushed highland ice packed around glazed biogel carboys and insulated copper-bound chests bound for the Annual Great Caravan. Inside the open shipping crate sit six teal glass phials stamped 'Batch #09' — the same batch mark kept behind the iron bars of the Giant Guardhouse.",
	},
	"vat_catwalk_note": {
		"title": "Overhead Vat Stirring Catwalk",
		"body": "Long copper-shod stirring paddles hang along the timber bridge four metres above the fermentation floor. From up here the four-point-eight-metre Giant portal to the south looks like a gate built for siege engines.",
	},

	# Zone V: gene_garden
	"root_bridge": {
		"title": "Living Pleached Root-Arch Footbridge",
		"body": "Twisted mossy rootwood trained into a dry arch over the steaming thirty-eight-degree mineral rill. Dalab grows no buildings — yet where wood is coaxed over decades beside crude stone, the craft shames half the carpenters in Erewhon.",
	},
	"flue_damper": {
		"title": "Heated Bed Thermal Flue Damper",
		"body": "Iron flue doors set into the masonry planting beds. Drawn warm from the Vat Hall furnace beneath the avenue, the heated soil tricks volcanic Godshearth caldera saplings into holding their ember-veined leaves at fifteen hundred metres.",
	},
	"hearthseed_rack": {
		"title": "Hearthseed Drying & Wax Rack",
		"body": "Rows of fibrous Godshearth pods strung above warm brick baffles beside cast cakes of honey-gold hearth-wax. Each pod crackles softly as it dries; a single dry capsule is loose on the lower tray.",
	},
	"botanist_bench": {
		"title": "Grōv-Kāmp Expedition Sketch Bench",
		"body": "Charcoal rubbings of caldera_hearth crowns, boil_cup pitchers, and brimstone_lily bulbs brought back from the 3,688-metre gorge camp north of Thalaba.",
	},

	# Zone VI: giant_hall
	"telamon_piers": {
		"title": "Sveshtari Four-Arm Telamon Piers",
		"body": "Monolithic andesite piers carved into four-armed Giant guardians bracing the eleven-and-a-half-metre timber roof. Beside the sleeping benches lean three-metre bronze spears and copper-bossed Tiwanaku Eye shields.",
	},
	"hormone_hatch": {
		"title": "Priests' Hormone-Ration Serving Hatch",
		"body": "Thick iron bars and a low wooden slide-tray separating the Priests' Dispensary from the Giant Longhouse. Inside, a single cold teal lamp lights six wooden cubbies holding numbered 'Batch #09' teal phials. No Giant's shoulder could ever pass the dispensary's two-point-four-metre human wicket outside.",
	},
	"loose_telamon_stone": {
		"title": "Loose Paving Stone Behind the North Telamon Pier",
		"body": "Pried up a finger's width beside the cyclopean plinth: a cracked, empty 'Batch #09' hormone phial wrapped carefully inside a torn strip of red-and-ochre Vrivolci checked wool — Free-Giant tartan from beyond the passes. Somebody among the six guards has been listening to kin who take no priest's ration.",
	},
	"giant_armory_note": {
		"title": "Four-Arm Giant Armory & Sled Bay",
		"body": "Heavy timber sled-harnesses built to haul pre-Cataclysm cryo-dewars across mountain passes, racked beside paired bronze falxes forged for four-armed temple guards.",
	},

	# Zone VII: seed_vault
	"turf_dromos": {
		"title": "Thracian Turf-Mound Dromos",
		"body": "Twenty-four cyclopean basalt risers descending three point six metres beneath the grass-roofed Cahokian earth mound. Outside, crisp highland wind; down here, cold cellar silence.",
	},
	"sprouting_jar_217": {
		"title": "Seed Amphora #217 (Unstoppered)",
		"body": "Three hundred and forty wax-sealed highland and Godshearth seed jars stand in flawless clay rows — except Jar #217. Its wax seal is cracked, the stoneware is faintly warm against your palm, and a live ember-tipped caldera sprout is forcing its way out of wet peat.",
	},
	"cryo_dewars": {
		"title": "Sealed Ancient-Biogel Cryo-Dewars",
		"body": "Behind frost-rimmed bronze bars rest three irreplaceable pre-Cataclysm white-alloy cylinders hauled across the Northern Rift Rim on Giant sleds decades ago. The vat-biogel upstairs is a crude highland echo of what sleeps inside these canisters.",
	},
	"god_terminal": {
		"title": "Pre-Cataclysm God-Terminal Relay Shrine",
		"body": "The only smooth white pre-Cataclysm enamel in the entire Mission, bathed in blindingly pure cold teal-white optical light. Above the spinning magnetic tape-reels, a pristine fixed-width High-Tongue stele reads:\n\n    PLEASE ANSWER CAREFULLY\n    MAKE NO MISTAKES\n\nFeeding a punched query card sets the relays clicking — and a heavy pneumatic bolt thuds open in the stone wall to the south.",
	},

	# Zone VIII: specimen_wing
	"flue_tunnel_note": {
		"title": "Under-Bed Charcoal Flue & Service Tunnel",
		"body": "Low brick-arched maintenance passage seventy centimetres beneath the Gene-Garden's heated soil beds. Iron flue ducts run hot overhead while damp stone leads west directly under the Grafting Rotunda.",
	},
	"boot_rack": {
		"title": "Confiscated Travelers' Boot Rack",
		"body": "A tidy scrubbed-timber shelf holding seven pairs of unmistakably non-Dalabite footwear tagged with stamped brass numbers: Xanadu felt boots, a Catch camel-sandal, and — on slot #11 — a valley muleteer's hobnailed left leather boot missing its brass buckle. The public ledger upstairs listed its owner 'Discharged Recovered — Departed North'.",
	},
	"skinchanger_mirror": {
		"title": "Skinchanger's Disguise Mirror & Wax-Cast Shelf",
		"body": "A tilted brass clinical lamp illuminates three uncannily lifelike neutral-skin facial casts beside a dark sica cloak and vials of chromatophore pigment. The Mission trades openly by day and wears other faces by night.",
	},
	"tea_closet_note": {
		"title": "Servants' Herb-Tea Closet",
		"body": "One thin wall away from the barred conditioning alcoves: a copper kettle, two stoneware mugs stained with alpine mint, a folded wool shawl, and a single turquoise Dagod's Eye-Token left carelessly beside a tea tin.",
	},
}

const TALK := {
	"arch_biologist": "You come from Thalaba's elders? Good. Weigh the hearth-wax and count every jar of hearthseed — our books are spotless. And if your knees ache from the passes, step under the celadon dome; a modest graft outlasts any tonic.",
	"high_priest": "The Radiating Eye sees cleanly what grows and what decays. Speak plainly when you descend below the mound; the Cabinet keeps no patience for imprecise questions.",
	"genepriest": "Twelve degrees is cruel to a Godshearth sapling, yet with Salphar sulfur feeding the flue our caldera beds hold thirty-eight degrees through frost.",
	"trade_factor": "Bring silver qud or valley barley to the Token Post. One Eye-Token buys clean healing; three buy the Flesh-Shaper's time.",
	"skinchanger": "Just checking the apothecary stock for the Factor, Assessor. Nothing unusual below the clinic — only drainage and flue pipes.",
	"servant": "Careful on the wet basalt by the rill. The sulfur slurry ran warm this morning after the Valve was opened.",
	"giant_patrol": "A deep, unhurried bass rumbles from nearly four metres up: 'Three hundred kilograms of Salphar sulfur unloaded before noon. The lintel holds; our shoulders hold. We wait for the Vensde bell.'",
	"giant_temple": "Four bronze-gauntleted hands rest lightly on paired falx hafts: 'Human doors are not cut for us, Assessor. We guard the bench, we haul the sleds, and we remember the cold passes north.'",
	"supplier": "Straight off the west threshing floor with six sacks of barley! Say what you want about green-skinned priests, they pay honest silver on Mande morning.",
	"patient": "My shoulder froze solid on the Solt Sitrim trail last month. Three days of their green salve and I can lift a grain-sack again.",
	"expedition": "Six genepriests and thirty of us hired up the north gorge to Grov-Kamp every summer. Steep rock, hot ground, and the lizards carry twice what a mule can.",
	"deviser_scout": "Just admiring their cold-chain chests, Assessor. Tell me how a highland clay vat holds pressure like that without a single brass regulator — the Devisers would pay handsomely to know.",
	"horns_factor": "Brotherhood of the Two Horns clears the Annual Great Caravan manifest before the Rift passes close. Heavy sleds, strange glass crates, punctual silver.",
	"warden": "Keep your eyes open in the Healers' Hall, Assessor. Two drovers checked in last autumn and never signed the Pher road-tally.",
}


const WHO := "A Thalaba Road-Warden's Surgeon-Assessor"


static func of(_zid: String) -> Array:
	return []


static func hint(_zid: String, _prompt: String, _p: Vector3) -> Dictionary:
	return {}


static func note(id: String) -> Dictionary:
	return NOTES.get(id, {"title": id.capitalize(), "body": ""})


static func talk(role: String) -> String:
	return str(TALK.get(role, "A quiet nod beneath the highland sun."))
