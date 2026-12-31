extends RefCounted
## THE FAIRGROUND AT PHĒR — IN-WORLD VOICE, GADGET OBSERVATIONS & ROLE-GATED DIALOGUE (2026-12-30).
## Strict Opt-In Role-Flag Contract (core/quest/roles/pher-fairground.json):
##   - Every NPC defaults to natural generic fairgoer/traveler dialogue when flags = {}!
##   - Role-specific branches (patron_steward, livestock_factor, fair_ringmaster) trigger ONLY
##     when KQuestFlags.can_trigger(...) returns true!

const NOTES := {
	"wharf_crane": {
		"title": "Lake Erehwon Timber Wharf Jib Crane",
		"body": "Stout smoked-cedar boom rigged with greased hemp tackle over the north-shore quay. You lean on the wooden ratchet winch; the salt-crate swings clear of the Erehwon cargo ferry's deck and settles with a dull thud onto the basalt flags.",
	},
	"dragon_boat": {
		"title": "Ceremonial Xanadui Dragon-Boat & Charred Storm Oar",
		"body": "A twenty-metre crimson-and-gilt racing hull cradled on oak skids inside the lakeside boathouse. Striking the lacquered prow drum sends a low boom rolling across the cove. Beside twelve polished championship blades hangs one salt-crusted, half-charred oar salvaged after a sudden gale off Grēṭ-Āil.",
	},
	"fishing_basket": {
		"title": "North-Shore Fishing Catch Tally Basket",
		"body": "Woven reed baskets brimming with glistening Lake Erehwon perch packed in coarse salt — Phēr's fishing boats haul nine hundred tonnes a year along this humid north shore. You tuck a cedar-smoked perch into your pack.",
	},
	"customs_bench": {
		"title": "Phēr Customs Excise Stamp Bench",
		"body": "Heavy iron ledger weights, scarlet sealing-wax kettles, and the bronze Queue-3 Bonded Spirits die chained to the desk. Setting the cracked wax seal from your bag against the official die shows an unmistakable mismatch: someone south of the customs grill has cut a slightly broader second ring.",
	},
	"warehouse_plank": {
		"title": "Fair Warehouse Loose Cedar Plank — Unmanifested Brandy!",
		"body": "You lever up a scarred floor-plank behind the stacked silk bales. Tucked in the dry hollow beneath lie two heavy green-glass flagons of Phēr plum-brandy — their scarlet excise seals half-scraped away with a warm blade! The ledger upstairs claims every drop stays locked in the basement vault.",
	},
	"fair_bell": {
		"title": "Twice-Weekly Great Fair Bronze Bell",
		"body": "You swing the bronze clapper; a bright ringing tone sails across all thirty-two striped bazaar stalls, signaling the opening and closing of the Vensḍē and Sa'arḍē Great Fair.",
	},
	"fair_price_board": {
		"title": "Fairground Tariff & Schedule Board",
		"body": "Inked Xanadui seal-script tariff strips hung beneath the bell gable: pressed cacao cakes (110 t/yr), saffron silk, Dalab hearth-wax, highland sulfur, and Erehwon lake salt clear at peak fair rates every Vensḍē and Sa'arḍē — all thirty-two stalls fold into lashed bundles on quiet wharf days.",
	},
	"wayside_shrine": {
		"title": "Lower Fair Square Wayside Shrine",
		"body": "Older than the Sultanate's electric streetlamps and cacao halls alike — weathered basalt and turquoise kashi tile marking the ancient fishermen's strand. You touch a fresh stick of highland juniper to the brazier coal; fragrant smoke curls up beneath the fair pennants.",
	},
	"vice_regal_spyglass": {
		"title": "Vice-Regal Pavilion Brass Review Spyglass",
		"body": "Through the clear lens, the whole sunlit Fair Oval spreads out below: striped stalls, spectators packing the timber bleachers, steaming cacao chimneys east, the brick oil-dynamo west, and far inland up the terraced cliff, the Former Heir's Keep standing quiet since the court moved to Gihon.",
	},
	"roast_pit": {
		"title": "Fairground Roast-Pit Hearth & Cacao-Tea Kettle",
		"body": "Charcoal embers glow beneath turning iron spits and a battered copper samovar steeped with crushed cacao husks, cardamom, and highland honey. Drovers and ferrymen trade loud wagers over wooden trenchers while steam curls into the striped awning rafters.",
	},
	"cacao_roaster": {
		"title": "Bronze Cacao Roasting Drum Hopper",
		"body": "You tip a measure of fermented cacao beans into the turning perforated bronze drum. Heat roars up from the brick firebox below, filling the timber-trussed hall with a rich, dark-chocolate perfume as husks spin away down the winnowing chute.",
	},
	"cacao_moulds": {
		"title": "Stamped Cacao-Cake Cooling Moulds",
		"body": "Rows of oiled copper trays cooling dark, glossy cakes of hydraulically pressed cacao beside golden cacao-butter troughs. You lift a warm, batch-stamped Phēr Pressed Cacao Cake into your pack.",
	},
	"oil_flowmeter": {
		"title": "15% Sultan Oil-Licence Fuel Flowmeter",
		"body": "A brass sight-glass and geared drum metering the twelve tonnes of Qiblai fuel oil allotted each year to Phēr's municipal dynamo. The brass tally pin sits nearly a tonne and a half ahead of the official fair-day burn — someone has been running an extra night shift or siphoning fuel down toward the west cove.",
	},
	"caravan_weighbridge": {
		"title": "North Valley Caravan Weigh-Bridge",
		"body": "Heavy iron-shod timber beams balanced on calibrated stone counterweights at the mouth of the 105-kilometre Qol Siṭrīm mountain road. Fresh yellow sulfur cakes and Dalab hearth-wax bricks wait beside harnessed pack-mules and armored glyptodonts.",
	},
	"azure_bell": {
		"title": "Azure Dream Pilgrims' Bell & Grēṭ-Āil Register",
		"body": "Up here above the market din, the humid lake breeze carries only water-chimes and fluttering cerulean prayer cloths. Looking dead south across bright Lake Erehwon toward Grēṭ-Āil, you sound the soft bronze ferry bell and sign the open pilgrim tea register.",
	},
	"bonded_ledger": {
		"title": "Fair-Master's Subterranean Tally Desk",
		"body": "Behind the vaulted basalt seawall at minus one-point-four metres, rows of numbered crates hold green-glass plum-brandy flagons under crisp scarlet Sultanate wax seals — yet twenty casks on the west rack stand subtly lighter than the inked customs receipt claims.",
	},
	"smuggler_stamp": {
		"title": "Swīṭ Siṭrīm Counter-Stamp Press & Unlit Longtail Skiff",
		"body": "Hidden beneath the reed-curtained basalt arches sits an unlit longtail skiff rocking gently on emerald lake water. Beside twelve freshly re-corked green-glass plum-brandy flagons rests the smoking gun: a hand-cut brass counter-stamp matching the scraped seals in the Fair Warehouse!",
	},
	"artisan_workbench": {
		"title": "Lamp-Tenders' & Acrobats' Backstage Workbench",
		"body": "Blown-glass electric globe spares, copper filament coils, striped awning bolts, and painted wooden balance-hoops crowd this backstage timber yard — proof that every festive Fair Day takes a small army of riggers and lamp-tenders behind the scenes.",
	},
}

## Strict Opt-In Role-Flag Dialogue Pairs (keys match core/quest/roles/pher-fairground.json 1:1!)
const GATED_TALK := {
	# Gate 1: pher.patron_pavilion_wagers (npc:patron_steward)
	"steward_generic_fairgoer":
		"Enjoy the bright overlook, traveler — any fairgoer is welcome to admire the exhibition ring and lake breeze from the outer rail, though the cushioned judges' tea-box and high-stakes wager ledger stay reserved for noble patrons and caravan champions.",
	"steward_patron_wager_box":
		"Your seat in the shaded Judges' Tea-Box awaits, Honored Patron! The saffron-silk curtain is drawn open for you, fresh cacao-spice tea is poured, and our high-stakes fairground wager ledger is open to your mark.",

	# Gate 2: pher.two_horns_backstage_tally (npc:livestock_factor)
	"factor_generic_drover":
		"Fine pack-mules and sturdy glyptodonts on the yard today, friend — browse the public stalls all you like, and if you want cacao cakes or Dalab wax, our public counter inside the Factor House trades fair with every traveler.",
	"factor_backstage_assay_tally":
		"Ah, vouched by the Two Horns! Step through the assay postern — I have the private north-shore livestock assay ledger ready, plus our Guild caravan-broker discount on every cacao cake, wax brick, and highland sulfur fardel in horns.pher.",

	# Gate 3: pher.ringmaster_exhibition_entry (npc:fair_ringmaster)
	"ringmaster_generic_spectator":
		"Welcome to Phēr's Great Fair, spectator! Take a seat along the timber bleachers and enjoy the music and beast parades — or try the open Caravan Harness & Assay Trial up by the North Gate if you fancy earning a Contender's Rosette!",
	"ringmaster_contender_summons":
		"Sound the brass horn — our Pher Contender steps onto the sand! With your Rosette verified, the Grand Exhibition Show-Ring is yours; the bleachers are roaring for your arena showcase!",
}

## Natural generic in-world small talk for all 16 citizen roles (zero unrequested role assumptions!)
const ROLE_TALK := {
	"patron_steward":    "Enjoy the view over the Lower Fair Square, traveler — best breeze on the north shore.",
	"livestock_factor":  "Good beasts down from the Qol Siṭrīm road today — glyptodonts steady as boulders, mules fresh-shod.",
	"fair_ringmaster":   "Step right up to the bleachers, friend! Vensḍē and Sa'arḍē bring half the north shore into this oval.",
	"twohorns_factor":   "horns.pher settles every honest north-shore bill in silver qud — cacao cakes east, mountain wax north, lake salt south.",
	"customs_clerk":     "Every crate off the Erehwon ferry gets weighed and tallied under the arches before it climbs to the Fair Square.",
	"warehouseman":      "Mind the silk bales and salt pallets — busy wharf week with both fair days running back to back.",
	"fair_watchman":     "Keep the beast lanes clear and watch your purse around the dusk crowds when the electric globes switch on.",
	"cacao_worker":      "Smell those roasting drums? A hundred and ten tonnes of cacao pressed right here every year — warm butter still dripping in the flumes.",
	"dynamo_engineer":   "Twelve tonnes of Qiblai fuel oil a year under the Sultan's fifteen-percent licence — throw that copper knife-switch and all hundred-and-fifteen lamps blaze at once.",
	"lamp_tender":       "Nothing beats dusk on a Great Fair evening when the electric globes light up over the striped canvas.",
	"stallkeeper":       "Saffron silk, spiced cacao cakes, smoked lake-perch, highland honey — best bargains before the evening bells!",
	"ferryman":          "Calm water across Lake Erehwon today, though sudden squalls near Grēṭ-Āil can still snap a dragon-boat oar.",
	"caravaner":         "Hundred and five kilometres down from Thalaba and Dalab with sulfur and hearth-wax — glad to smell lake air and hot roast.",
	"smuggler":          "Just mending reed-nets in the shade of the seawall, friend — nothing down this wet arch worth wetting your boots over.",
	"azure_pilgrim":     "Climb up to the timber cloister when the market noise grows loud — across the water, Grēṭ-Āil sleeps in pale cerulean mist.",
	"fairgoer":          "Came in early for the Great Fair — first a cup of spiced cacao-tea at the roast-pit court, then the dragon-boat drums down on the quay!",
}


const WHO := "A traveler arriving at Phēr's north-shore Great Fair across Lake Erehwon"


static func of(_zid: String) -> Array:
	return []


static func hint(_zid: String, _prompt: String, _p: Vector3) -> Dictionary:
	return {}


static func note(id: String) -> Dictionary:
	return NOTES.get(id, {"title": "Fairground Note", "body": "Weathered north-shore limestone warmed by the Lake Erehwon breeze."})


static func gated_talk(dialogue_key: String) -> String:
	return str(GATED_TALK.get(dialogue_key, ""))


static func talk(role: String) -> String:
	return str(ROLE_TALK.get(role, "Bright morning on Phēr's Lower Fair Square — you can smell roasting cacao all the way down to the ferry pier."))
