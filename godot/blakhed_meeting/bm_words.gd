extends RefCounted
## BLAKHED MEETING GROUNDS DIALOGUE, [E] INSPECTIONS & KQUESTFLAGS GATED SPEECH (2027-01-02).
## Northern-English West Rift rim flavor lives strictly in UI modals & dialogue — ZERO English in 3D!
## Fauna canon strictly honored: Travellers race cobs & ponies, Dalab runs 2.4 m pack-lizards,
## Fowlers trade cliff-flyer eggs, and Fellgang herd beasts are ALWAYS unnamed ("rim herds" / "fell-beasts").

const WHO := "Traveler at Blakhed's Autumn Fair"
const NOTES := {
	"truce_weapon_rail": {
		"title": "Cardinal Truce Monolith — Weapon-Binding Rail",
		"body": "Sixteen cable-bound rim-slate monoliths ring Blakhed's Market Peace. Across this salvaged rail-iron hang a Dalab bronze spear, a Golden Tears matchlock, a Wildcat hooked knife, and a Fowler cliff-pick — every blade tied fast in raw hemp peace-cord. You loop your own hemp cord tight over your hilt: inside the sixteen stones, no blood feud holds.",
	},
	"truce_salt_basin": {
		"title": "Truce Monolith — Water-and-Salt Hospitality Basin",
		"body": "A hollowed rim-slate basin rimmed with white lime and western-basin salt. You dip the battered tin ladle and drink cold snowmelt salted to the lip — claiming full Market Peace guest-right before the Town Head and every clan on the square.",
	},
	"peace_stone": {
		"title": "The Uncarved Cable-Bound Peace Stone",
		"body": "A shoulder-high slab of raw dark rim slate bound in thick braided steel hawser salvaged from the subterranean Tungang Line. No clan name is cut into it: men and women of every rim band lay a bare palm on the cold cable to swear truce before trading or speaking on the floor.",
	},
	"perpetual_hearth": {
		"title": "Perpetual Hospitality Hearth & Tripod Kettle",
		"body": "Cut moorsponge peat burns night and day beneath a blackened copper cauldron hung from forged rail-iron legs. You ladle a steaming tin mug of rich highland broth thickened with frostoat groats — free to every weapon-bound stranger on the Meeting Grounds.",
	},
	"truce_bell": {
		"title": "Timber-Framed Bronze Truce Bell",
		"body": "A heavy salvage-cast bronze bell slung between peat-smoked bellfir timbers. Its deep rim-carrying note rolls across the Truce Sanctuary, out past the Double Hall gables, and south onto the Fairfell — summoning disarmed Wildcat, Dalab, and Golden Tears envoys to salute the Peace Stone and calling the Truce Moot to order.",
	},
	"fowlers_rope_wall": {
		"title": "Fowlers' 72-Peg Rope Wall & Empty Peg #19",
		"body": "Seventy-two stout oak pegs line the west wall under the carved coiled-hawser mark — one cliff-rope coil for each voting Fowler family. Seventy-one hang heavy with braided lobelarch line; Peg #19 hangs conspicuously bare, ringed in fresh white chalk beside a black-notched dead-slate mark for a crew lost on the north cliff face.",
	},
	"ice_tally_board": {
		"title": "Ice-Cutters' 48-Slat Tally Wall & Red-Chalk 12% Mark",
		"body": "Forty-eight notched timber slats track winter pond-ice and lake-ice quotas owed down the gorge stair to Nulab under the ice-saw mark. Across the lower rail, an angry hand has slashed twelve crimson chalk strokes — rumour that Dalab's Stairhead post aims to raise the one-tenth Blaktol to twelve parts in a hundred.",
	},
	"biguns_seat_rulebook": {
		"title": "Bigun's Horned Seat, Chained Rulebook & Count Board",
		"body": "Bolted from salvaged railway plate and crowned with twin horn finials, the Town Head's seat overlooks all four sunken peat hearths. Beside it, the town's iron-bound Rulebook hangs by a forged chain over the live Count Board weighing Fowler coils against Ice-Cutter slats and keeping Blakhed's Market Peace steady.",
	},
	"double_hall_drum": {
		"title": "Double Hall War-Drum & Four-Hearth Peat Bellows",
		"body": "You pump the hide-and-timber hearth bellows until orange peat sparks roar up the four steel smoke-hoods, then strike the double truce cadence on the stretched-hide war-drum. Across the square, the Town Head's Accord Archive tallies the shift in floor sentiment.",
	},
	"market_weigh_beam": {
		"title": "Market Hall Hung Iron Weigh-Beam",
		"body": "Suspended on stout iron chains from the ridge truss, the great forged weigh-beam balances pale western-basin rock-salt slabs, waxed highland rim-herd cheese wheels, and Nulab frostoat grain sacks in plain view of buyers from every quarter — zero hidden weights under Blakhed law.",
	},
	"ropewalk_twister_jack": {
		"title": "Blakhed Ropewalk Twister-Jack & Blade-Nicked Peg #19 Sample",
		"body": "Geared iron wheels click and whirr as you crank the laying jack, twisting three raw lobelarch strands into a cliff hawser. On the inspection trestle beside the track lies half an ice-stiffened rope tagged with Peg #19's notch: under close light, its core fibres were cleanly severed by a sharp bronze blade, never frayed by rim slate.",
	},
	"smithy_rail_anvil": {
		"title": "Salvage-Smithy Mine-Rail Anvil",
		"body": "A thick length of ancient Tungang railway rail bolted inverted onto a massive bellfir block. Around the charcoal forge hang salvaged plate hinges, forged ice-pitons, and Fellgang utility knives waiting for hemp peace-cords before entering the square.",
	},
	"heads_accord_box": {
		"title": "Town Head's Peace-Accord Tally Box (10% Blaktol)",
		"body": "Notched split-oak reckoning sticks record every tenth-part Blaktol paid in ice, cliff-flyer eggs, and rope at the Stairhead toll house. Beside the official ten-notch sticks sits a grim warning tally: unrest over Rising-8 tolls is climbing unless the Autumn Fair closes in peace.",
	},
	"icehouse_saw_block": {
		"title": "Dugout Ice-House Saw-Block & Lanternlobelia Chill-Lamp",
		"body": "Three metres below ground under a thick earth-and-turf berm, translucent glacier-blue pond-ice blocks sleep in golden pine sawdust. Strictly zero flame enters this vault: only hanging bioluminescent lanternlobelia baskets bathe the frost walls in cold cyan light as you test the long steel ice-saw.",
	},
	"traveller_copper_anvil": {
		"title": "Traveller Coppersmith Hammering Block & Cant Tally",
		"body": "Gleaming red copper kettles and planished tinware pots line the timber rack beside the stake anvil. On the oak tally board, Winterings clan scores are notched in traditional five-mark bundles — yan, tyan, tethera, methera, pip — counting kettles traded for winter oats and cob shoes.",
	},
	"kradz_vent_tripod": {
		"title": "Kradz Cavers' Vent-Tripod & Rim-Adit Maps",
		"body": "A bolted iron descending tripod rigged with pulley hawser and pale cyan-green fungus lamps. Riveted enamel plates map the deep western hearth-vent caves toward ancient subterranean Tungang adits far beneath the rim bench.",
	},
	"cairn_dead_tallies": {
		"title": "Cairn Hall Dead-Tally Rack, Tablet #19 & Wildcat's Feather",
		"body": "Beneath the corbeled slate dome's cold zenith oculus stand tiers of black-slate memorial tablets notched for rim folk who never came off the crags. Freshly cut Tablet #19 bears the coiled-rope mark of the lost Fowler crew — and laid quietly beside it on the stone ledge rests a single crimson-tipped Wildcat's Feather, left in silent remorse or stark challenge.",
	},
	"fairfell_judges_drum": {
		"title": "Fairfell Judges' Stand War-Drum & Tally Slate",
		"body": "High above the hurdle-ringed Cob-Trotting Oval, the raised-palms banner snaps in the rim wind. You strike the Judges' War-Drum: down on the turf track, Traveller cobs break into a crisp trotting heat as Fair crowds surge south from the Truce Square to cheer the Winterings clans!",
	},
	"winterings_vardo_board": {
		"title": "Winterings Vardo Wagon Trade Board & Cob Rail",
		"body": "Beside painted spoked bow-top vardos and arched canvas bender tents, Traveller elders display horse-tack, heavy rim-herd wool fleeces, hammered copperware, and crimson Wildcat's Feather curios brought to the Autumn Fair.",
	},
	"peg19_severed_rope_sample": {
		"title": "Blade-Nicked Peg #19 Cliff-Rope Sample",
		"body": "Spread across pale linen beside a steel marlinespike and a curved Wildcat-pattern hooked blade, the recovered hawser end from Peg #19 shows a razor-straight diagonal shear through dry lobelarch fibres — marked in red chalk by the ropemaster. No rim slate cuts that clean.",
	},
	"blaktol_deeds_wall": {
		"title": "Ten-Notch Blaktol Compact Wall & Rising-8 Warning",
		"body": "Eight pale split-oak reckoning bars mark the ancient one-tenth Blaktol toll compact held between Blakhed and the Dalab Stairhead post; two fresh crimson-chalked bars at the right edge tally the Rising-8 dispute threatening this Autumn Fair's peace.",
	},
	"fairfell_caravan_pens": {
		"title": "Fairfell Caravan Pens — Dalab Pack-Lizards & Rim Herds",
		"body": "Striped two-and-a-half-metre Dalab pack-lizards rest beside their grain panniers in the north oak enclosure while shaggy highland rim herds lick western-basin rock salt in the middle fold under a pitched mossy-turf shelter byre.",
	},
	"icehouse_monorail_sled": {
		"title": "Monorail Ice-Tongs & Lashed Glacier-Ice Sledge",
		"body": "Iron-shod larch runners carry fresh translucent pond-ice slabs packed tightly in pine sawdust and raw hemp lashings for the gorge-stair haul to Nulab. Above the portico beam, forged ice-tongs swing from a bolted steel rail so heavy blocks never touch warm hands or flame.",
	},
	"cairn_reading_stone": {
		"title": "Old-Compact Reading Stone & Peace-Ring Carving",
		"body": "Set just north of the oculus circle, this weathered slab of pale-banded rim slate bears five deeply cut compact strokes above a carved peace-ring — the elders' oath binding every cliff crew and ice-cutter clan to remember their dead in silence before settling any feud.",
	},
}

## Role-flag-gated dialogue lines mapped 1:1 to core/quest/roles/blakhed-meeting-grounds.json!
const GATED_TALK := {
	# Gate 1: blakhed_meeting.double_hall_floor_voice (npc:blakhed_town_head)
	"town_head_floor_voice_summons":
		"Your blade is tied and your palm has warmed the Peace Stone — step down onto the four-hearth floor! Fowlers and Ice-Cutters are deadlocked over the 12% toll rumour and Empty Peg #19; cast your tie-breaking voice and look closely at that severed rope.",
	"town_head_generic_gallery_guest":
		"Welcome to Blakhed's Market Peace, stranger! Share hot broth at the Perpetual Hearth, trade fair at the booths, and take a good vantage up on the timber gallery rail when the Double Meeting opens.",

	# Gate 2: blakhed_meeting.glazier_tungang_kinship (npc:kradz_deep_lamp_warden)
	"kradz_tungang_loj_kinship":
		"Wait — that kiln-hand mark and quiet gaze belong to eastern Mārā loj kin! Step past the tripod: our western vent-shafts still touch the drowned Tungang railway adits, and I have enamel depth-plates I show no surface drover.",
	"kradz_generic_caver_chat":
		"Mind the fungus-lamp oil and watch for wet boots, traveler. Slick slate down the western vents swallows careless folk faster than the gorge wind — that's all a surface stranger needs to know.",

	# Gate 3: blakhed_meeting.fairfell_caravan_arbitration (npc:fairfell_head_judge)
	"judge_high_stakes_arbitration":
		"By the Nine Clans, your name precedes you from the great fairgrounds! Come straight up onto the Judges' Stand — we have a dead-heat cob trial between the Connors and Ward stables and Great Caravan terms to arbitrate before dusk.",
	"judge_generic_fair_banter":
		"Ho there, keep behind the oak hurdle rail when the cobs fly past! Place a friendly copper on the piebald cob from the Winterings, enjoy the Autumn Fair, and watch our Traveller riders show the rim how to trot!",
}

const ROLE_TALK := {
	"blakhed_town_head": "Keep your peace-cord fast inside the sixteen stones, and Blakhed's hearth is yours.",
	"blakhed_elder":     "Seventy-two Fowler ropes on the west wall, forty-eight Ice-Cutter slats on the east — neither side outweighs the town.",
	"fowler":            "Look at Peg #19 on the west wall — a lobelarch hawser does not snap clean like a bronze knife cut. Good cliff-flyer eggs won't mend a missing crew.",
	"ice_cutter":        "Never carry a spark down the sawdust ramp! Only cold lanternlobelia lamps touch our blue pond ice before the Nulab sledges roll.",
	"drover_mason":      "Heavy boulders on the turf eaves and braided Ancient cable anchored to deadmen — that's what keeps a roof on at three and a half thousand metres.",
	"ropewalk_smith":    "Three strands of lobelarch twisted tight on the jack hold the gorge stair; salvaged mine-rail steel holds our lintels.",
	"fairfell_head_judge": "Clear the hurdle track and watch the cobs fly — the Autumn Fair settles every boast without a drawn blade!",
	"traveller_elder":   "Yan, tyan, tethera, methera, pip — nine Winterings clans camped south of the square, trading fine copper kettles and fast cobs.",
	"traveller_handler": "Mind the cob rails and admire our painted vardos — there's no finer trotting pony on either rim of the Rift.",
	"kradz_deep_lamp_warden": "Mind your footing near the vent-tripod; pale fungus lamps burn cold and steady where tallow dies.",
	"kradz_caver":       "We winter where the western vents breathe warm, and come up to Blakhed for salt, cordage, and quiet trade.",
	"wildcat_envoy":     "Aye, our hooked knives are knotted tight to the Truce Monolith rail! Inside the sixteen stones even Wildcat's Pack drinks water-and-salt — save the boasts for the Fairfell.",
	"dalab_factor":      "Blakhed keeps the Market Peace well, and our striped pack-lizards carry good Nulab grain up the gorge stair. The one-tenth Blaktol is old compact; pay no heed to tavern chalk.",
	"tears_merchant":    "From Xanadu to the West Rift rim, the Golden Tears escort rides under treaty. Fair weight on that iron beam keeps both rims rich.",
	"tungang_fixer":     "Your surface roofs lean on old Line rail and braided steel hawser — solid work, though the glare up here still stings the eyes.",
	"kimr_drover":       "Brought western-basin rock salt and rim-herd cheeses across the high bench for the Autumn Fair — finest barter between the two rims.",
}


static func note(id: String) -> Dictionary:
	return NOTES.get(id, {"title": "Blakhed Meeting Grounds", "body": "Weathered charcoal-blue rim slate and braided steel hawser of the West Rift's market town."})


static func gated_talk(dialogue_key: String) -> String:
	return str(GATED_TALK.get(dialogue_key, ""))


static func talk(role: String) -> String:
	return str(ROLE_TALK.get(role, "Water, salt, and peat smoke — welcome to Blakhed's Market Peace."))
