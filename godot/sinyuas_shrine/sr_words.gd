extends RefCounted
## IN-WORLD NOTES, DIALOGUE & ROLE-GATED LINES FOR SINYUAS-RILZ MOVING REED SHRINE (2026-12-30).
## Strict generic-stranger default (flags = {}); role dialogue triggers ONLY via KQuestFlags
## (core/quest/roles/sinyuas-rilz-reed-shrine.json: sinyuas.sect_inner_liturgy & sinyuas.shrine_helm_stewardship).
## Zero code identifiers, zero meta-tutorial language!

const WHO := "A traveler pausing along Sinyuas-Rilz's sinuous reed channels"

const NOTES := {
	"weavers_knoll": {
		"title": "Weavers' Knoll Overlook",
		"body": "From four and a half metres above the water, the entire shallow bay of Sinyuas-Rilz opens like a braided loom: four stilt berths around turquoise water, walled lotus basins on the west shore, Qorī's rushing stream mouth to the east, and the towering golden reed cathedral drifting calmly between them.",
	},
	"berth_bell_a": {
		"title": "Town Ghat Reed-Ring Bell (One Indigo Ring)",
		"body": "One painted indigo knot-ring marks the Town Ghat Pier. When the shrine rests here on Sunday and Monday, mat-weavers haul fresh totora trusses across the cedar gangplank to renew the buoyant deck.",
	},
	"berth_bell_b": {
		"title": "Blue-Lotus Pier Bell (Two Indigo Rings)",
		"body": "Two painted indigo rings call the ferry or signal the pole-wardens at the Blue-Lotus Walled Ponds. On Tuesday and Wednesday the temple moors right beside the blooms while Palace buyers and Azure Dream monks contend over every basket.",
	},
	"berth_bell_c": {
		"title": "Rill-Mouth Current Bell (Three Indigo Rings)",
		"body": "Three indigo rings mark the east piling dock where Qorī's sweet outflow races into Lake Erehwon. Here the shrine's twin submerged Wave-Wheels spin hardest, driving the upper reed wind-organ across the reeds.",
	},
	"berth_bell_d": {
		"title": "Outer Mist-Reed Bell (Four Indigo Rings)",
		"body": "Four indigo rings stand at the quiet northern reed ring. On Saturday dusk the shrine slips out here among dozens of floating candle-lotus rafts, far from the town quay's bustle.",
	},
	"punt_ferry": {
		"title": "Poling Lotus-Punt Ferry",
		"body": "A slender reed-canopied dugout with bamboo poling spears coiled along the thwart. Whenever the Moving Shrine lies across the bay, the ferryman poles pilgrims silently over the shallow water to its gangplank.",
	},
	"bow_mooring_bollard": {
		"title": "Bow Mooring Bollard & Pole-Warden Crossing",
		"body": "Heavy hemp hawsers loop around a tarred cedar bollard at the foot of the braided horseshoe porch. Any calm passenger who stays aboard through all four seasonal berths witnesses the full drifting circuit of the Rills.",
	},
	"reflection_well": {
		"title": "Central Lake-Water Reflection Well",
		"body": "Right through the floating heart of the reed cathedral, a curbed square well opens straight down into Lake Erehwon. Golden koi slip past beneath the floor while turquoise ripples cast dancing light up across the nine bent-reed arches overhead.",
	},
	"honey_milk_altar": {
		"title": "Honey & Milk Sacramental Altars",
		"body": "Twin carved cedar altars flanking the open water-well hold golden lake-blossom honey and sweet warmed milk — poured by the drop into the moving water whenever the temple slips from one channel to the next.",
	},
	"damsel_niche": {
		"title": "Floating Damsel of the Rills",
		"body": "Inside the woven inner sanctum, a gilt-and-celadon image of the Damsel cradles an overflowing turquoise urn beneath an open reed oculus. Woven ochre-and-indigo curtains frame her sanctuary without a single block of dead stone.",
	},
	"keeper_tea_hearth": {
		"title": "Keeper's Floating Tea-Hearth & Guest Sleepers",
		"body": "A deep clay-and-sand hearth box insulates glowing coals safely above the dry reed deck, warming a hammered-copper kettle beside rolled woven sleeping mats where keepers rest through night voyages.",
	},
	"steering_capstan": {
		"title": "Stern Steering Capstan & Carved Helm-Pin",
		"body": "Six cedar spokes radiate from a bronze-collared capstan drum overlooking the twin sweep rudders and overhead Departure Bell. Pulling the gilt-capped helm-pin looses the bow gangplank and guides the entire braided island across the lagoon.",
	},
	"wave_wheel_clutch": {
		"title": "Submerged Twin Wave-Wheel Clutch",
		"body": "A heavy cedar dog-clutch links or frees the twin submerged turquoise-and-copper prayer drums hanging off the stern. Engaged, the rushing water turns the Decree's Continuous Song; freed, the temple drifts in quiet sympathy with the Azure Dream.",
	},
	"wind_organ_bellows": {
		"title": "Reed Wind-Organ Choir Bellows",
		"body": "Fifteen graduated golden reed pipes rise above the choir loft like bundled river stalks. Pumping the twin leather bellows sends a warm, breathy harmonic chord rolling out over the marsh and lake.",
	},
	"weir_sluice_gate": {
		"title": "Qorī Rill-Mouth Timber Weir Sluice",
		"body": "Stout cedar sluice boards dam Qorī's tributary stream where it enters the eastern marsh. Winding the bronze rack lifts the boards, sending a sparkling foaming surge straight past Berth C's Wave-Wheels.",
	},
	"mat_loom": {
		"title": "Great Vertical Mat-Weaving Loom",
		"body": "Taut dyed totora reeds alternate in crisp ochre and indigo checks across tall timber uprights. Sixty tonnes of Sinyuas-Rilz mats leave these stilt sheds every year — and the choicest tithe panels roof the Moving Shrine itself.",
	},
	"dye_wax_vat": {
		"title": "Indigo Dye & Molten Beeswax Lantern Vats",
		"body": "Steaming coopered vats steep fresh green reeds in deep indigo and warm mud-ochre while beeswax pots dip thin paper shades so the shrine's nocturnal vigil lanterns survive Lake Erehwon's damp night mist.",
	},
	"curing_loft": {
		"title": "Reed-Curing & Export Bale Loft",
		"body": "Louvered thatch eaves let warm lakeside breezes dry stacked golden totora sheaves until they float light as cork. Each sealed bale bears woven cord tallies for the western launch trade.",
	},
	"lotus_basket": {
		"title": "Walled Blue-Lotus Harvest Basins",
		"body": "Low wet-stone dikes divide four crystalline turquoise basins where sacred cobalt blue lotus floats among darting golden koi. Growers harvest stems at dawn before the midday sun folds the petals.",
	},
	"triple_scales": {
		"title": "Pleasure-Dome Steward's Triple-Gold Scales",
		"body": "A lacquered crimson counter displays gleaming silver qud stacked three weights to one against blue-lotus blossoms — Erehwon's Pleasure-Dome offering triple coin to buy out the entire western shore's crop.",
	},
	"channel_blind": {
		"title": "Woven-Reed Channel Blind & Indigo Buoy",
		"body": "A hinged screen of tall lashed totora reeds camouflages the narrow north waterway behind the Fishermonks' Tea Hut. Sliding it aside and brightening the hooded indigo lamp opens the quiet skiff shortcut into the Hermit Cove.",
	},
	"reed_truss_lasher": {
		"title": "Under-Deck Buoyancy Reed-Truss Lasher",
		"body": "Down inside the tarred cedar bilge, soaked outer bundles slowly lose lift over a season and must be cinched tight with fresh golden totora sheaves. Keepers check every hemp lashing before each berth shift.",
	},
	"seed_ark": {
		"title": "Hidden Blue-Lotus Seed Ark",
		"body": "Tucked beside perforated basalt anchor-stones beneath the reflection well, wax-sealed clay jars preserve heritage blue-lotus rhizomes — kept safely beyond the Pleasure-Dome's monopoly agents.",
	},
	"moonglass_port": {
		"title": "Underwater Moonglass Viewing Port",
		"body": "Set watertight into the dark cedar keel beneath the shrine, oiled moonglass opens directly onto emerald depths where golden koi glide around mossy, pre-Cataclysm stone pier footings buried in the bay silt.",
	},
	"lotus_mortar_hearth": {
		"title": "Azure Dream Lotus-Mortar & Dream-Cup Hearth",
		"body": "A carved stone mortar crushed with dried blue-lotus stamens rests beside a glowing copper kettle and celadon cups. Visiting fishermonks from Grēṭ-Āil steep warm honey-milk tea here as twilight settles over the reeds.",
	},
	"debate_bench": {
		"title": "Sleeping-Wheel Doctrinal Debate Bench",
		"body": "Worn cedar benches curve around the quiet indigo lantern hearth where an orthodox Temple Grammarian, a visiting Azure Dream fishermonk, and the Drift-Rill Head Keeper trade courteous barbs over whether prayer wheels should ever stop turning.",
	},
	"vigil_candle_rafts": {
		"title": "Floating Night-Vigil Candle-Lotus Rafts",
		"body": "Dozens of palm-sized woven reed discs hold wax tapers nestled inside blue-lotus cups. Launched from Berth D at dusk, they ring the moored shrine in shimmering golden light across dark misty water.",
	},
	"skiff_locker": {
		"title": "Night-Fishermonks' Skiff Shed Locker",
		"body": "Oiled line coils, spare hooded indigo lamps, and dry tea parcels stowed beside the narrow Grēṭ-Āil fishing skiffs that slip unseen through the outer reeds after sundown.",
	},
}

## Strict Opt-In Role-Gated Dialogue Keys matching core/quest/roles/sinyuas-rilz-reed-shrine.json!
const GATED_TALK := {
	"keeper_generic_lakeside": "Peace on the water, traveler. Step gently along the woven reed deck — the outer bundles give a little beneath unfamiliar boots, and mind the hooded lanterns near the reflection well. You are welcome to ride with us when the pole-wardens shift berths.",
	"keeper_drift_sect_cosmology": "You have ridden all four channels with us and felt how the current sings through every lash and rib. Listen closely: a temple nailed to dead stone chokes the Song until it stagnates. Only a sanctuary braided of living reeds that drifts from rill to rill keeps the Broken Wheel's rhythm flowing — step past the woven curtain into our inner sanctum whenever you wish.",
	"helm_warden_generic_refusal": "Easy on the helm-pin, traveler — only sworn pole-wardens who have ridden the full four-berth circuit and earned the Drift-Sect's trust may loose the mooring lines and ring the departure bell. You are welcome to stay aboard for our next scheduled crossing.",
	"helm_warden_berth_command": "The helm-pin is yours, sworn friend of the Drift. Pull the gilded pin, sound the bronze departure bell, and name whichever of the four indigo-ring berths you would sail the shrine to next.",
}

const ROLE_TALK := {
	"head_keeper": "Watch the turquoise light climbing the bent-reed arches from the water-well. Nothing on land moves like that.",
	"pole_warden": "Keep your knees soft when the stern sweeps bite water — twenty-seven metres of braided reed turns like a sleeping swan.",
	"reed_novice": "Every Monday we cinch thirty fresh golden sheaves under the pontoons so the deck rides high and sweet.",
	"lantern_boatman": "One ring for the Ghat, two for the Lotus, three for Qorī's race, four for the Saturday mist. No letters needed on the marsh.",
	"azure_monk": "We came down from Grēṭ-Āil for the blue-lotus harvest. If Erehwon's Pleasure-Dome buys every bud at triple coin, our Dreaming Hall goes dark.",
	"palace_steward": "Three silver qud for every measure of blue lotus — the Pleasure-Dome pays generously and brooks no back-channel hoarding.",
	"palace_clerk": "Every basket tallied twice, wax-sealed, and weighed on the triple beam before the Erehwon launch sails.",
	"palace_guard": "Keep moving along the dike, citizen. The Steward's silver chest is not a roadside bench.",
	"mat_weaver": "Soak the stalks overnight, dye half in indigo, beat the shuttle steady — a good Sinyuas mat outlasts ten winters.",
	"lotus_grower": "Our grandmothers walled these ponds against the lake chop. The koi keep the water clear and the roots fat.",
	"lake_fisher": "Fine fat carp down by the old drowned stones under the bay — you can watch them straight through the shrine's bottom glass.",
	"grammarian_obs": "A floating temple is charming enough in fair weather, though orthodox scripture still expects prayer wheels to turn without ceasing!",
	"west_trader": "Fourth call on the western round-boat: woven mats, dried lotus root, and smoked lake carp bound for Erehwon.",
}


static func of(_zid: String) -> Array:
	return []


static func hint(_zid: String, _prompt: String, _at: Vector3) -> Dictionary:
	return {}


static func note(id: String) -> Dictionary:
	return NOTES.get(id, {"title": "Sinyuas-Rilz Reed Shrine", "body": "Braided golden reeds creak gently above clear turquoise water."})


static func gated_talk(dialogue_key: String) -> String:
	return str(GATED_TALK.get(dialogue_key, ""))


static func talk(role: String) -> String:
	return str(ROLE_TALK.get(role, "Quiet water along the reeds today, traveler."))
