# Catalog, LFS-readiness check, and scene router for the Godot-native Krator Worlds Gallery (`res://gallery.tscn`).
# Discovers every build in the repository that has been ported/exported into `godot/data/` or built as a native Godot
# scene, grouped into the Gallery's registers (SECTIONS: `openworld`, `world`, `biome`, `modular`, `kit`, `faction`, `vehicle`, `lab`).
class_name KratorGalleryNav
extends RefCounted
const SceneLoader := preload("res://krator/scene_loader.gd")

static var pending_entry: Dictionary = {}
static var opened_from_gallery := false
static var opened_from_demo_hub := false
static var opened_from_home := false      # the home screen (res://home.tscn) opened this scene: it is where F2 goes back to
static var home_hub := ""                 # ... and the quadrant it was opened from, shown again on the way back
static var home_redirect_done := false    # a plain launch of the Gallery is shown the home screen first, once a run


static func has_arg(flag: String) -> bool:
	if OS.get_cmdline_user_args().has(flag):
		return true
	var pend: Variant = pending_entry.get("args", [])
	return pend is Array and (pend as Array).has(flag)

## the scenes with a party to command (krator/game_mode.gd attached): where the menus' Party choice means something
const PARTY_SCENES := ["res://girder.tscn", "res://mavs_refuge.tscn", "res://party_yard.tscn", "res://xanadu_sphere.tscn", "res://xanadu_open.tscn"]

## scenes that are the menus themselves, or a tool with no place to look at: every other scene at the project's root has a card
const MENU_SCENES := ["home", "gallery", "demo_launcher", "loading", "main"]
## what an uncurated scene's card says: [name, section, blurb]; one not named here is a lab under its file's name
const SCENE_CARDS := {
	"battered_port": ["The Battered Port — Bè-tõ-pò", "world", "The Exiles' crater-rim town on the Battered Isle over the Kettle, with its drowned crater harbour."],
	"valapo": ["Valapo — Isle Town", "world", "Valapo on its own ground, with its people about their day."],
	"pher": ["Phēr — Seat of Nōrth-Shor", "world", "The north shore's seat, some 6,000 people: its lower main square, three harbour quays, dugout beach and caravanserai."],
	"thalaba": ["Thalaba — Market Town", "world", "The central market square, the Rare Devisers' House, the Temple of the Decree and the spring-fed bathhouse."],
	"qiblai_concession": ["Qiblai Concession — Geomancer Oilfield & Yuni Mission", "faction", "The Black Bench & The Yellow Cloister outside Qiblai's West Gate: LC-06 fireclay cracking stills, ley-line chapterhouse, blowout cellar, and Yuni's sunken trencadis cloister."],
	"two_horns_hq": ["Brotherhood of the Two Horns — Grand Fondaco (Erehwon D7)", "faction", "Five-level lakeside pass-master's stronghouse: 3.5x3.2 m Route A choke-gauge corral, 14.8 m Great Split-Tally Hall, subterranean dark-tube mockup, and Twins relief sanctuary."],
	"rare_devisers_hq": ["House of the Rare Devisers — Bore-to-Stair HQ (Theodiga)", "faction", "Theodiga east-canyon guildhouse guarding the 6.5 m pre-Cataclysm Bore to Stair & Nine-Lamp Stretch, 20% Royal Fifth assay rotunda, and HM-04 co-cataloguing gallery."],
	"thalaba_dalab_hub": ["Dalab Trade Mission & Bio-Hub (Thalaba East Bench)", "faction", "Eight-zone Andean-cyclopean & living bio-architecture compound: healers' token bazaar, reformation clinic, biogel vats, gene garden, giant hall, and sunken seed & specimen vaults."],
	"pher_fairground": ["Phēr Great Fairground, Harbour Quays & Cacao Yards", "world", "Eight-zone North-Shore fairground & ferry harbour: 32 striped fair stalls, 115 electric Oil-Licence globes, ceremonial dragon-boat slipway, twin cacao presses, and subterranean bonded vault."],
	"landing_dockyards": ["The Landing — Cataract Dockyards & Pierhead Lighthouse", "world", "Eight-zone Lake Qiblai transshipment harbour: monumental south breakwater pier, 18.5 m revolving Fresnel lighthouse, badgir customs assay, portage serai, and -1.8 m graving drydock."],
	"gihon_forbidden_mint": ["Gihon — Forbidden City, Royal Qud Mint & Heir's Palace", "world", "Eight-zone sovereign citadel inside Gihon's slate moat: 5-stage Royal Qud Mint, Fifth bullion scale, -4.2 m gold & fire-opal vault, Sultan's Heir's throne hall, and Chahar-Bagh water-court."],
	"maiti_bathhouse": ["Māiti-Phāuntan — Mighty Fountain Bathhouse & Retreat", "world", "Eight-zone Lake Erehwon geothermal spa: opaline sinter cascades, 14.5 m star-oculus public hammam, Order of the White Lily cure pool, aristocratic suites, dulcimer loggia, and -3.6 m hypocaust."],
	"gardans_brait_shrine": ["Gārdans-Brāit — Terrace of the Three Watchers", "world", "Eight-zone bluff sanctuary around three Pre-Cataclysm megaliths: live Broken Station orbital ignition, 64 copper Kora prayer wheels, spring-head bronze water-weir, and -3.6 m inductive root crypt."],
	"sekrid_crimson_monastery": ["Sēkrid — Crimson Monastery & Cliff Sanctuary", "world", "Prismarchy crimson-spoke cliff monastery overlooking Lake Erehwon with tiered prayer halls, Kora gallery, and rock-cut cloisters."],
	"sinyuas_reed_shrine": ["Sinyuas-Rilz — Reed-Delta Water Shrine", "world", "Lakeshore reed-marsh sanctuary and boardwalk shrine on Lake Erehwon's fertile delta."],
	"lightwall_glazier_temple": ["Lāitwāl — Glazier Moonglass Temple", "world", "Opal Valley moonglass sanctuary and refracting prism hall carved into Lāitwāl's glowing scarp."],
	"bay_dome": ["The Pleasure Dome of the Bay — Islet Pavilion", "world", "Erehwon Bay's black-and-white marble islet Pleasure Dome, water-gardens, and mirrored boat landing."],
	"strongbow_inside": ["Strongbow — Grand Arcology Interior (T1–T3, Lobby & Terminus)", "world", "Walkable interior of Strongbow's Spine arcology: Tier-3 Burned Run, Grand Lobby, Scarp Lift landings, and Rift-Line Terminus."],
	"oidong": ["The Oidong Valley — A Station", "world", "A place to stand in the walled valley under the High Rift, on its own baked ground."],
	"grand_chapels": ["Qiblai's Grand Chapels & the History Monks' Houses", "world", "Eight grand chapels and the History Monks' two houses in a row, lit from the sky's clock."],
	"xanadu_sphere": ["The Xanadu Sphere — The Party's Travel Map", "openworld", "The whole sphere, 1,160 by 886 km, at a coarse scale: in party mode the party walks its roads from town to town (M: the map)."],
	"ehighlands_map": ["The Eastern Highlands — The Plateau's Map", "openworld", "The whole plateau at a coarse scale with its ley lines."],
	"mycelia": ["Mycelia — The Fungal Rift", "biome", "The Rift as a fungal, glowing forest."],
	"crater_fire": ["The Crater Drylands, Burning", "biome", "A wildfire run on the burn history's fuel, the bloom after it, and a camp in its path."],
	"oidong_kit": ["The Oidong Village Kit's Sheet", "kit", "Every piece of the Oidong village kit in a row on a meadow."],
	"plateau_kit": ["The Plateau Kits' Showcase", "kit", "Every Guari and Hill Talei building on Guari's own ground."],
	"creature_arena": ["The Creature Arena", "lab", "Animals and walkers fighting on open ground, nobody at the keys."],
	"destruct_yard": ["The Destruction Yard", "lab", "Four real buildings of different materials to burn, blast and ram."],
	"proto_lab": ["The Prototype Showcase Lab", "lab", "Side by side comparisons of rendering and building methods."],
}

const SECTIONS := [
	{
		"key": "openworld",
		"title": "Open Worlds & Regions",
		"note": "Continent-scale regions streamed at 1:1 or across multi-province heightfields, with roads, settlements, weather, and live traffic."
	},
	{
		"key": "world",
		"title": "Settlements",
		"note": "Whole towns, arcologies, monasteries, and underground cities: terrain, architecture, interiors, lighting, and timetable simulations."
	},
	{
		"key": "biome",
		"title": "Biomes",
		"note": "Flora, geology, water, and wind-animated ecosystems of Krator's climate zones, independent of any settlement."
	},
	{
		"key": "modular",
		"title": "Modular Showcases",
		"note": "Procedural KMODHOUSE multi-variant building & catacomb showcases laying out 6 distinct seeds per wealth, regional, and ideological archetype side by side."
	},
	{
		"key": "kit",
		"title": "Building Kits",
		"note": "Architectural kit sheets laying out a culture's buildings, materials, and form studies side by side."
	},
	{
		"key": "faction",
		"title": "Factions",
		"note": "Outlaws, pirates, mercenary companies, guilds and geomancers: their havens, camps, tents and halls."
	},
	{
		"key": "vehicle",
		"title": "Krator Objects",
		"note": "Placeable Krator world objects: watercraft moored at true waterline, articulated war-walkers & mechs, motor vehicles & rail, cultural carts, fauna, resource nodes, plants, and master catalog props."
	},
	{
		"key": "model",
		"title": "Models & Props",
		"note": "Every folder of the game's own models that no other card shows: props and trade goods, workshop rigs, statues, furniture, a people's odd pieces. Listed by itself as a folder appears."
	},
	{
		"key": "thirdparty",
		"title": "Third-party Packs",
		"note": "Bought and free asset packs (assets/third-party/pieces.json): each set's pieces laid out as the game draws them, retextured from the library or on the pack's own maps, with the pack and its licence named."
	},
	{
		"key": "lab",
		"title": "Labs & Tools",
		"note": "Interactive 5-Lab Character, Wardrobe, Animation, Arsenal, Kenshi+ Combat & Caravan Trade Studio, Material & Weathering Look Lab, and 3D World Inspectors."
	},
]

const ALIASES := {
	"lab:characters": "lab:wardrobe",
	"lab:cosmetic": "lab:wardrobe",
	"lab:studio": "lab:wardrobe",
	"lab:anim": "lab:animation",
	"lab:arms": "lab:arsenal",
	"lab:jobs": "lab:trade",
	"native:xanadu-sphere-01": "native:greater-xanadu",
	"native:xanadu-sphere": "native:greater-xanadu",
	"native:xanadu-rift": "native:greater-xanadu",   # retired pre-alpha East Rift overworld (xanadu_rift.tscn)
}

# Ported kits that belong to a faction rather than a people (outlaws, pirates, mercenaries, guilds, geomancers): their
# cards go to the "faction" register instead of "kit". The guild and mercenary halls have their own scene (faction:guild-halls).
const FACTION_KITS := ["ringsea-pirates", "noahs-regret", "tents", "locus",
	"salt-thirsters", "tin-skulls", "dust-devils", "highland-reivers", "lake-pirates", "glass-eaters",
	"xanadu-bandits", "fellbands", "ifrilen"]


## The kits manifest's "kits" map plus every exported pack in res://data/kits that the manifest misses: a pack's sidecar
## (<kit>.glb.json) carries its own kit record under "kit" (the frontier packs, the Voth colonies), so no built kit stays
## hidden because kit_pack's manifest was written before it. The manifest dictionary is changed in place and returned.
static func with_unlisted_kits(manifest: Dictionary) -> Dictionary:
	if not (manifest.get("kits") is Dictionary):
		manifest["kits"] = {}
	var kmap: Dictionary = manifest["kits"]
	var d := DirAccess.open("res://data/kits")
	if d == null:
		return manifest
	for f: String in d.get_files():
		if not f.ends_with(".glb"):
			continue
		var kid := f.trim_suffix(".glb")
		if kmap.has(kid) or not FileAccess.file_exists("res://data/kits/%s.glb.json" % kid):
			continue
		var side = KData.read_json("res://data/kits/%s.glb.json" % kid)
		if side is Dictionary and (side as Dictionary).get("kit") is Dictionary:
			var rec: Dictionary = ((side as Dictionary)["kit"] as Dictionary).duplicate(true)
			rec["unlisted"] = true
			kmap[kid] = rec
	return manifest

# Rich metadata for known ported cases; any new directory in `res://data/` is also discovered automatically below!
const CURATED := {
	# Greater Xanadu — the drawn open world (xanadu_open.tscn with --drawn): Lake Erehwon and all 32 mounted settlements,
	# Erehwon City, Caves of Ice, Pher, Thalaba, Theodiga's dam in the Alph's gorge, Lake Qiblai, Opal Valley & Abora.
	"native:greater-xanadu": {
		"name": "Greater Xanadu — Erehwon, Lake Erehwon, Theodiga's Dam, Lake Qiblai & Abora",
		"section": "openworld",
		"source": "openworld/xanadu-sphere",
		"tag": "New",
		"scene": "res://xanadu_open.tscn",
		"args": ["--drawn", "--soils"],
		"data_dir": "res://data/xanadu-drawn",
		"blurb": "Greater Xanadu with Abora's lens: Erehwon City and the Caves of Ice, all 32 Lake Erehwon towns, islands & sanctuaries with horizon LODs, Theodiga's dam, town and six villages with Mist-Gardan's tea estate, the Twins' and the Catch's 21 stations, rock fields between them, Lake Qiblai, Opal Valley, trails, flora & valley meadows. The views list jumps to every city, monastery, town, fort and station.",
	},
	"native:greater-xanadu-k12": {
		"name": "Greater Xanadu (1:12 Scale) — Expanded Lower Lake, Preserved Abora, Theodiga & Strongbow",
		"section": "openworld",
		"source": "openworld/xanadu-sphere",
		"tag": "1:12 Scale",
		"scene": "res://xanadu_open.tscn",
		"args": ["--drawn", "--soils", "--drawn-dir=res://data/xanadu-drawn-k12/"],
		"data_dir": "res://data/xanadu-drawn-k12",
		"blurb": "Side-by-side 1:12 open-world rebake expanding Lake Qiblai and the surrounding provinces (1.67x linear, 2.78x area) while holding Mount Abora (1:4, constant distance from Erehwon), Theodiga's dam, town & six villages (1:20 pocket), and Strongbow & the 500 m Great Cataract (1:20 scarp pocket) intact.",
	},
	"stream:world-oidong-highrift": {
		"name": "Xanadu, Oidong & the High Rift",
		"section": "openworld",
		"source": "openworld/oidong-highrift",
		"tag": "1:1 Streamed",
		"scene": "res://walk.tscn",
		"case_path": "res://data/world-oidong-highrift/index.json",
		"blurb": "Streamed 1:1 open world from Strongbow's canyon arcology and the Oidong Great Cataract up the High Rift road to Longsong Monastery, with valley cart traffic and indoor vaults."
	},
	"native:catch-bowl": {
		"name": "The Catch, the Bowl & Stalker Range",
		"section": "openworld",
		"source": "openworld/catch-bowl",
		"tag": "New",
		"scene": "res://catch_bowl.tscn",
		"data_dir": "res://data/catch-bowl",
		"blurb": "Six provinces across 1,284 x 1,058 km (-2,595 m salt pan to +15,527 m Godthrone shoulder): 7 weather modes, 23 surface & lava-tube routes, 7 moving caravan/Ranger rounds, and live ambient hazards."
	},
	"native:se-basins": {
		"name": "The South-East Basins — Loom Chasms, Siphon Pits & Ricochet Peaks",
		"section": "openworld",
		"source": "openworld/se-basins",
		"tag": "New",
		"scene": "res://se_basins_open.tscn",
		"args": ["--soils"],
		"data_dir": "res://data/se-basins-drawn",
		"blurb": "The Loom Chasms, the Siphon Pits, the Slabfields and the Ricochet crater range in one streamed world: slot canyons strung with cables, fog pooled in the maars at dawn, alien grass on the pit floors, the Yuni towns, and Kyrene's wreck lying across it. The views list jumps to every station.",
	},
	"native:kyrene-fall": {
		"name": "Kyrene Fall — The Wreck and Its Debris Field",
		"section": "world",
		"source": "openworld/kyrene-fall",
		"tag": "New",
		"scene": "res://kyrene_fall/kf_sites.tscn",
		"data_dir": "res://data/kyrene-fall",
		"blurb": "A habitat that fell from the sky on the day of the Cataclysm, at true scale. Walk the debris field, search the wreckage for salvage, climb the fallen sun tube to the hub, and find the way into the dark rooms behind it. Opens where you left off.",
	},
	"native:darling": {
		"name": "Darling — The Scrap Town in Kyrene's Debris",
		"section": "world",
		"source": "openworld/kyrene-fall",
		"tag": "New",
		"scene": "res://kyrene_fall/kf_sites.tscn",
		"args": ["--kf-site=kf-darling"],
		"data_dir": "res://data/kyrene-fall",
		"blurb": "The hub of the basin, 2,000 people in a town built of Kyrene's plates: the great gate and the crooked main street, the market hall under the sun tube, the breakers' yard, the ranger post, and furnished rooms behind the doors.",
	},
	"native:jabal": {
		"name": "Jabal — The Sheikhdom's Seat on the Hmm Delta",
		"section": "world",
		"source": "settlements/jabal",
		"tag": "New",
		"scene": "res://jabal.tscn",
		"data_dir": "res://data/jabal",
		"blurb": "The walled city of 15,000 that keeps the Train of Jabal, the Dasri salt caravans: the souq and its tower houses, the Friday mosque's court, the citadel on its rise, the date gardens down to the levee and the bridge over the Hmm.",
	},
	"native:eidolon": {
		"name": "Eidolon — The Legion's Town round the Citadel",
		"section": "world",
		"source": "settlements/eidolon",
		"tag": "New",
		"scene": "res://eidolon.tscn",
		"data_dir": "res://data/eidolon",
		"blurb": "Iziz's garrison and caravan town on the Bowl's rim, 2,119 m up: a walled town of three peoples' building round the refurbished arcology in its pit, the sunken highway beside it, the Forgemasters' mech paddock and the pitches outside the Godsgate.",
	},
	"native:wadi-winda": {
		"name": "Wadi Winda — The Winda Riba Oasis",
		"section": "world",
		"source": "settlements/wadi-winda",
		"tag": "New",
		"scene": "res://wadi_winda.tscn",
		"data_dir": "res://data/wadi-winda",
		"blurb": "A Dasri farming village of 450 in Iziz land, on a terrace over the river: the green and the elder's house, the date gardens and garden beds, and the leat that waters them.",
	},
	"native:upsprings": {
		"name": "Upsprings — The Muster Ground",
		"section": "world",
		"source": "settlements/upsprings",
		"tag": "New",
		"scene": "res://upsprings.tscn",
		"data_dir": "res://data/upsprings",
		"blurb": "The last water before the Stalker Range, where caravans gather and wait for a Ranger escort: the muster yard and its gate gun, the Yuni village on the fan, the spring and the Order's well-house.",
	},
	"native:ruinsgate": {
		"name": "Ruinsgate — The Severed Arcology",
		"section": "world",
		"source": "settlements/ruinsgate",
		"tag": "New",
		"scene": "res://ruinsgate.tscn",
		"data_dir": "res://data/ruinsgate",
		"blurb": "The Bowl's ruined arcology on the outer wall's flank, its core blown out: the east half lies in wrecks and rubble, the west half still stands, and 450 divers, salvagers and post keepers live round the rain lake in its pit. The highway's end, the divers' camp and the cistern shelves are in the views list.",
	},
	"native:esper": {
		"name": "Esper — Caravan Town on the Reg",
		"section": "world",
		"source": "settlements/esper",
		"tag": "Godot Native",
		"scene": "res://esper.tscn",
		"data_dir": "res://data/esper",
		"blurb": "A Dasri caravan town of the Catch-Bowl built and run in Godot from its baked records: the walls and gates, the market, the townspeople on their day, raids and the town's answer.",
	},
	"native:sanctum": {
		"name": "The Sanctum — Inside Fulcrum's Arcology",
		"section": "world",
		"source": "kits/ancients/targets/sanctum",
		"tag": "Godot Native · Interior",
		"scene": "res://sanctum.tscn",
		"blurb": "The True Heirs' house at the middle of Fulcrum, walked from the gate under the clouds to the roof garden over them: the Hall of Petitions and the back of its screen, the undercroft's black water, the climb nobody may ride, the Forum lit by mirrors, two gold suites, the gallery of the dead.",
	},
	"native:black-ninth": {
		"name": "The Black Ninth — The House of the Ninth Spoke",
		"section": "world",
		"source": "kits/xanadu",
		"tag": "Godot Native · Interior",
		"scene": "res://black_ninth.tscn",
		"blurb": "The bandits' monastery in the Dry Hollow, as one walk: up a gorge between eight leaning giants, through a gate whose wheel should be turned the wrong way, past eight masks and into the mouth of the ninth, then up nine storeys from crimson to black, to the Shadow Abbot's table; and down, for whoever kneels on the cushion, to what the house stands on.",
	},
	"native:loj-twenny": {
		"name": "Loj Twenny — The Hold on the Line",
		"section": "world",
		"source": "settlements/loj-twenny",
		"tag": "Godot Native",
		"scene": "res://loj_twenny.tscn",
		"data_dir": "res://data/loj_twenny",
		"blurb": "A Tungang station-hold in the rock under the Line, drawn from its page's plan: the decks and sidings, the dark beds and the vein worked in three turns to the bell, the train from the gap station, the island market, the loj's meetings and its unrest.",
	},
	"native:solta": {
		"name": "Solta — The Train of Jabal's Salt Works",
		"section": "world",
		"source": "settlements/solta",
		"tag": "Godot Native",
		"scene": "res://solta.tscn",
		"data_dir": "res://data/solta",
		"blurb": "The Bowl's salt: brine wells and saqiyas, the concentrating ponds and crystallising pans on the sabkha, the ricks, the works yard, the factor's qasr and the quarry.",
	},
	"native:ys": {
		"name": "Ys — The Grown Reef Capital in a Krabi Karst Lagoon",
		"section": "world",
		"source": "settlements/ys",
		"tag": "Godot Native · Ring Sea",
		"scene": "res://ys.tscn",
		"data_dir": "res://data/ys",
		"blurb": "Half-drowned Ring Sea metropolis (-1,500.2 m, Scale Model 5.1 px 788,741): open Krabi lagoon with 38 ruined barnacled Ancient skyscrapers, 12 half-sunk civic ruins, 11 Hykkousoi landmarks, SDF coral pods, 2 enclosed Hongs, Semuc-Champey travertine pools, tri-biome flora, and 6-layer foot/boat/gill-sump sim.",
	},
	"native:mantis": {
		"name": "Mantis — Oasis Town on the Lake",
		"section": "world",
		"source": "settlements/mantis",
		"tag": "Godot Native",
		"scene": "res://mantis.tscn",
		"data_dir": "res://data/mantis",
		"blurb": "The Bowl's second city, 15,000 people on a fresh lake: the Dasri old town, Yuni's quarter inside the Caravan Gate, the Izani merchant quarter, the walled gardens and the frankincense country beyond.",
	},
	"native:mantis-estates": {
		"name": "Resinmonger Estates — Incense Plantation",
		"section": "world",
		"source": "settlements/mantis",
		"tag": "Godot Native",
		"scene": "res://mantis.tscn",
		"data_dir": "res://data/mantis",
		"blurb": "The Resinmongers' holding 7.8 km south-east of Mantis: 620 people under the house's factor, the frankincense and myrrh groves, the resin stores and the weigh yard. Opens Mantis; the estate is down the Izani Gate's lane.",
	},
	"native:erewhon": {
		"name": "Erehwon — Jewel of Lake Erehwon",
		"section": "world",
		"source": "settlements/xanadu",
		"tag": "Godot Native",
		"scene": "res://erewhon.tscn",
		"data_dir": "res://data/erewhon",
		"blurb": "South-shore caldera capital on Lake Erehwon (-520 m, Edit-7 px 841.0,1507.9): Harbour Quays, walled Citadel Peacock Throne Hall, Pleasure Dome Bay Islet, Caves of Ice, pack-glyptodont caravans, and lake vessels.",
	},
	"native:citadel": {
		"name": "The Citadel of Erehwon — The Sultan's House",
		"section": "world",
		"source": "settlements/xanadu",
		"tag": "Godot Native · Interior",
		"scene": "res://citadel.tscn",
		"blurb": "The house above Erehwon, walked from its gate: the Court of the Thousand and its queue, the Hall of the Decree under one painted day, the black and white Pleasure Dome, the baths, the Grand Vizier's palace, the ministries, the gardens and the ways under them, and the 227 people who live their week in it.",
	},
	"native:xanadu-lake-town": {
		"name": "Xanadu Lake Towns & Grēt-Āil",
		"section": "world",
		"source": "settlements/xanadu-lake",
		"tag": "Godot Native · 21 Towns",
		"scene": "res://xanadu_lake_town.tscn",
		"data_dir": "res://data/xanadu-lake",
		"blurb": "All 20 Erehwon Lake Towns plus Grēt-Āil (Order of the Azure Dream Hall of Dreaming & fishermonk wharf), live-switchable on fitted Lake Erehwon shores.",
	},
	"native:strongbow": {
		"name": "Strongbow — Cliff Arcology & Scarp Lift",
		"section": "world",
		"source": "settlements/strongbow",
		"tag": "Godot Native",
		"scene": "res://strongbow.tscn",
		"data_dir": "res://data/strongbow",
		"blurb": "Ancients' ruined Spine arcology on the Oidong-Xanadu scarp (+760 to +1,400 m) with live multi-stop cliff-lifts (`KratorCliffLift`), derelict Rift-Line terminus, foot town, and Lip Customs Fort.",
	},
	"native:qiblai": {
		"name": "Qiblai — Holy City of the Decree",
		"section": "world",
		"source": "settlements/qiblai",
		"tag": "Godot Native",
		"scene": "res://qiblai.tscn",
		"data_dir": "res://data/qiblai",
		"blurb": "Mandala of nested walled squares round the Rainbow Temple (-1,900 m Vale), 8 colored monastery spokes, clockwise Prismarchy Kora prayer wheels, Hall of Decree sanctum, and the Qiblai Oilfield.",
	},
	"native:lightwall": {
		"name": "Lāitwāl — The Light Wall",
		"section": "world",
		"source": "settlements/lightwall",
		"tag": "Godot Native",
		"scene": "res://lightwall.tscn",
		"data_dir": "res://data/lightwall",
		"blurb": "Opal Valley's two-halves town (1,290..1,650 m): glowing Glazier moonglass scarp facades over a Xanadui lakeshore bench, Great Potch opal adit, Assay Hall, and sinter-lake ferries.",
	},
	"native:koldlod": {
		"name": "Kōlḍ-Lōḍ — The Cold Lode Gold Mines",
		"section": "world",
		"source": "settlements/xanadu/WORKS-PLAN.md",
		"tag": "Godot Native · Work Camp",
		"scene": "res://koldlod.tscn",
		"data_dir": "res://data/koldlod",
		"blurb": "The Sultanate's gold mines on the high tundra (~4,800 m): the adit camp on the lode's outcrop (mine heads, ore shed, tally and searching houses, bunkhouses) and the mill camp at the melt stream (stamp mill, ore yard, placer sluice, Golden Tears' watch), with the concentrate's mule train leaving for Strongwall.",
	},
	"native:gihon": {
		"name": "Gihon — Sultan's Mint & Forbidden City",
		"section": "world",
		"source": "settlements/gihon",
		"tag": "Godot Native",
		"scene": "res://gihon.tscn",
		"data_dir": "res://data/xanadu-marches",
		"blurb": "Lower Xanadu Lake (-1,685 m) garrison fortress & irregular-square city with the walled inner Forbidden City, Golden Tears Head House, Bullion Scale & Qud Coin Press Mint Hall, and lake harbour.",
	},
	"native:dalab-camp": {
		"name": "Grōv-Kāmp — The Dalab Genepriests' Hearth-Grove Camp",
		"section": "world",
		"source": "settlements/dalab-camp",
		"tag": "Godot Native · Seasonal Camp",
		"scene": "res://dalab_camp.tscn",
		"data_dir": "res://data/dalab_camp",
		"blurb": "The Dalab genepriests' summer botanical camp (+3,688 m, px 835,1390) on the cool south edge of Godshearth's Hearths grove: permanent rammed-earth seed store, shaded drying & pressing frames, carved God's post, cooled spring seep, 6 tn-dress-dalab priest pavilions & hired-hand tent ring (40 summer / 0 winter [M]).",
	},
	"native:devisers-camp": {
		"name": "Kāmp — The Rare Devisers' Expedition Camp on Godshearth",
		"section": "world",
		"source": "settlements/devisers-camp",
		"tag": "Godot Native · Expedition Camp",
		"scene": "res://devisers_camp.tscn",
		"data_dir": "res://data/devisers_camp",
		"blurb": "The Rare Devisers' chartered base (+3,625 m, px 839,1398) at Godshearth's hot caldera lake outlet (Āirã Siṭrīm) and pyroduct mouth tube_god_ssw_14: beveled Xanadu Counting House & strongroom, sulfur/wax sheds, mule corrals & caravan, warm-outlet Bāṭh, watch tower, Imperial Decree stele, and seasonal silk/canvas tent field (150 summer / 7 winter keepers [M]).",
	},
	"native:star-arcology": {
		"name": "Star Arcology — 12-Point Star Fort & Grand Star",
		"section": "world",
		"source": "kits/star-arcology",
		"tag": "Godot Native · Arcology",
		"scene": "res://star_arcology.tscn",
		"data_dir": "res://data/arcologies/star_arcology",
		"blurb": "12-point star fort arcology encircled by a Star Moat and walkable South Star Gate causeway: 3 processional reflecting pools, 38 folded-facet star halls, 200 m Grand Star spire, and beveled Grand Star Central Atrium Rotunda.",
	},
	"native:forbidden-city": {
		"name": "Forbidden City — Imperial Hexagram & Sanctum",
		"section": "world",
		"source": "kits/forbidden-city",
		"tag": "Godot Native · Arcology",
		"scene": "res://forbidden_city.tscn",
		"data_dir": "res://data/arcologies/forbidden_city",
		"blurb": "Imperial hexagram arcology round the 501 m Sanctum: hexagonal Mirror Moat & 6 ritual islands, 6 Great Hexagonal Courts, Outer Moat, 18 walkable tiered gatehouses, 51 star halls, and clock-coupled palace Spirit-Way lanterns.",
	},
	"native:arcoforte": {
		"name": "Arcoforte — 300 m Sea-Cliff Soleri Arcology",
		"section": "world",
		"source": "kits/arcoforte",
		"tag": "Godot Native · Arcology",
		"scene": "res://arcoforte.tscn",
		"data_dir": "res://data/arcologies/arcoforte",
		"blurb": "300 m coastal Soleri arcology seated into a basalt sea cliff over a live ocean & boat-lift harbour with moored vessels, Central Park sluice waterfall, Sky-Crown heliport, and all 12 furnished interior zones via [X] cutaway.",
	},
	"native:cascade-arcology": {
		"name": "Cascade — Hydropowered Gorge Arcology",
		"section": "world",
		"source": "kits/cascade",
		"tag": "Godot Native · Arcology",
		"scene": "res://cascade_arcology.tscn",
		"data_dir": "res://data/arcologies/cascade",
		"blurb": "Iron Republic hydropowered gorge arcology: upper headrace reservoir & elevated aqueduct, roaring 32.6 m multi-drop waterfall cataracts, live spinning overshot waterwheels driving reciprocating foundry trip-hammers & line-shafts, moored barges, and [V] 3-state switcher.",
	},
	"native:metropolis": {
		"name": "Metropolis — 24-Tower Ancient District",
		"section": "world",
		"source": "kits/metropolis",
		"tag": "Godot Native · Arcology",
		"scene": "res://metropolis.tscn",
		"data_dir": "res://data/arcologies/metropolis",
		"blurb": "Walkable 24-tower Ancient metropolis district uniting all 16 tower archetypes, wild ruins, KSHELL skyline tiers, audited open furnished Spindle & Ledger storeys, 4 elevated skybridges, canyon street plazas, and night-lit tower bands.",
	},
	"native:arcology-menagerie": {
		"name": "Ancient Arcologies Menagerie — 53 Walkable Megastructures",
		"section": "world",
		"source": "kits/ancients",
		"tag": "53 Arcologies · Walkable",
		"scene": "res://arcology_menagerie.tscn",
		"data_dir": "res://data/arcologies",
		"blurb": "All 46 Ancient kit arcology targets and 7 inhabited arcology settlements seated in biome-matched canyons, escarpments, pelagic seas, craters, and forested basins with 9.5 cm UV2 beveling, packFormat 2 oct8 PBR textures, volumetric colliders, and dusk/night interior window bands.",
	},
	"native:ehighlands": {
		"name": "Eastern Highlands — Plateau Open World",
		"section": "openworld",
		"source": "openworld/ehighlands",
		"tag": "Godot Native · Polygon",
		"scene": "res://ehighlands.tscn",
		"data_dir": "res://data/ehighlands-world",
		"blurb": "The Guari plateau streamed at the settlements' own ground quality everywhere (megabreccia blocks, streams, lagunas, bofedales, a 4 m near ring out to the horizon), with the real towns (Guari, Qoripata, Kallpamarca, Umapampa, Chakipunku, Tiguantin Viejo), 660 km of trails and highways, 131 apachetas, MR-0 megaliths, and the puna's sward, plants and fauna.",
	},
	"native:guari": {
		"name": "Guari — Silver-Assay Plateau Capital",
		"section": "world",
		"source": "settlements/guari",
		"tag": "Godot Native · Eastern Highlands",
		"scene": "res://guari.tscn",
		"data_dir": "res://data/guari",
		"blurb": "Guari Confederation capital above a bofedal basin (+2,800 m) with monumental Huaca pyramid, Silver Assay Mint, dry-stone terrace quarters, and regional llama-train depot.",
	},
	"native:tiguantin-viejo": {
		"name": "Tiguantin Viejo — Archive Monastery & Cloud Saddle",
		"section": "world",
		"source": "settlements/tiguantin-viejo",
		"tag": "Godot Native · Eastern Highlands",
		"scene": "res://tiguantin_viejo.tscn",
		"data_dir": "res://data/tiguantin-viejo",
		"blurb": "Mountain-saddle Archive Monastery & cloud-forest terrace town on the eastern escarpment above Station 7 skylights and buried wafer-caged megaliths.",
	},
	"native:qoripata": {
		"name": "Qoripata — Toll Bridge & Silver Gorge",
		"section": "world",
		"source": "settlements/qoripata",
		"tag": "Godot Native · Eastern Highlands",
		"scene": "res://qoripata.tscn",
		"data_dir": "res://data/qoripata",
		"blurb": "Canyon-lip smelter terrace and toll bridge commanding LEY-1 between Guari and Tiguantin Viejo.",
	},
	"native:umapampa": {
		"name": "Umapampa — Seven-Monolith Lunar Circle",
		"section": "world",
		"source": "settlements/umapampa",
		"tag": "Godot Native · Eastern Highlands",
		"scene": "res://umapampa.tscn",
		"data_dir": "res://data/umapampa",
		"blurb": "Pilgrimage textile town and high sanctuary built around the double-moon-synced seven-monolith crown-halo ring.",
	},
	"native:kallpamarca": {
		"name": "Kallpamarca — Quarry & Wool Depot",
		"section": "world",
		"source": "settlements/kallpamarca",
		"tag": "Godot Native · Eastern Highlands",
		"scene": "res://kallpamarca.tscn",
		"data_dir": "res://data/kallpamarca",
		"blurb": "High basalt quarry terrace and alpaca-wool staging depot southwest of Umapampa.",
	},
	"native:chakipunku": {
		"name": "Chakipunku — Eastern Rim Pass Gate",
		"section": "world",
		"source": "settlements/chakipunku",
		"tag": "Godot Native · Eastern Highlands",
		"scene": "res://chakipunku.tscn",
		"data_dir": "res://data/chakipunku",
		"blurb": "Fortified eastern rim gate guarding the white-clay escarpment road down toward the eastern basins.",
	},
	"native:airuna": {
		"name": "Airuna — Hill Talei Forge Capital",
		"section": "world",
		"source": "settlements/airuna",
		"tag": "Godot Native · Hill Talei",
		"scene": "res://airuna.tscn",
		"data_dir": "res://data/airuna",
		"blurb": "Southern Hill Talei confederation seat at the confluence of LEY-2 and LEY-3 with iron forges, terraced pastures, and revered megalith gates.",
	},
	"native:furtxa": {
		"name": "Furtxa — Bloomery & Tumak Plateau",
		"section": "world",
		"source": "settlements/furtxa",
		"tag": "Godot Native · Hill Talei",
		"scene": "res://furtxa.tscn",
		"data_dir": "res://data/furtxa",
		"blurb": "Peat-fired iron bloomery village beneath the Tumak rim spur and star-spindle megalith.",
	},
	"native:samarfera": {
		"name": "Samarfera — Bofedal Drove Village",
		"section": "world",
		"source": "settlements/samarfera",
		"tag": "Godot Native · Hill Talei",
		"scene": "res://samarfera.tscn",
		"data_dir": "res://data/samarfera",
		"blurb": "Mid-plateau alpaca pasture village flanking the Samarfera Eye-Stone and LEY-1 drove spur.",
	},
	"native:nurzkeita": {
		"name": "Nurzkeita — High-Pass Checkpoint",
		"section": "world",
		"source": "settlements/nurzkeita",
		"tag": "Godot Native · Hill Talei",
		"scene": "res://nurzkeita.tscn",
		"data_dir": "res://data/nurzkeita",
		"blurb": "Windy saddle toll-post and wayside Eye-Stone guarding the border pass between Guari and Hill Talei lands.",
	},
	"native:uintarfera": {
		"name": "Uintarfera — Southern Salt-Pan Village",
		"section": "world",
		"source": "settlements/uintarfera",
		"tag": "Godot Native · Hill Talei",
		"scene": "res://uintarfera.tscn",
		"data_dir": "res://data/uintarfera",
		"blurb": "Dry leeward salt-pan hamlet and southern frontier pasture in the Hill Talei uplands.",
	},
	"native:xanadu-march-post": {
		"name": "Xanadu Marches — Frontier Watch Forts",
		"section": "world",
		"source": "settlements/strongwall",
		"tag": "Godot Native · 4 Posts",
		"scene": "res://xanadu_march_post.tscn",
		"data_dir": "res://data/xanadu-marches",
		"blurb": "Parameterized frontier garrison host live-switchable across West Watch Fort, South Watch Fort, Beacon Fort over the Rift, and Strongwall gorge-slot assay fort.",
	},
	"native:high-eave": {
		"name": "High-Eave & Draco-Wall Bench — Western Warden Capital",
		"section": "world",
		"source": "docs/west-rift-godot/03-WARDEN-CLIFF-TOWNS-GODOT.md",
		"tag": "Godot Native · West Rift R3",
		"scene": "res://high_eave.tscn",
		"data_dir": "",
		"blurb": "Three-bench South-Rim cliff city (+950 -> +1,460 -> +1,750 m, 2,200 pop): twin meltwater cascades, 3 willow-basket counterweight hoists, Chaitya Hall of Civic Names, shared Round Kiva, de-Sinicized octagons, and [R] Draco raid alarm.",
	},
	"native:warden-cliff-town": {
		"name": "Warden South-Rim Cliff Cities — Sun-Shelf, Cleft-Town, Spire-Ledge & Vent-Gallery",
		"section": "world",
		"source": "kits/warden-cliff",
		"tag": "Godot Native · 5 Cliff Cities",
		"scene": "res://warden_cliff_town.tscn",
		"data_dir": "",
		"blurb": "Live-switchable South-Rim Warden cliff cities: Sun-Shelf mist-tea & saffron galleries, Cleft-Town waterfall suspension bridges, Spire-Ledge Loj Nahn cable-market, and Vent-Gallery LEY-5 watchpost.",
	},
	"native:lizardman-town": {
		"name": "Lizardman West & Central Rift Towns — Gila, Skink, Iguana, Caiman & Draco",
		"section": "world",
		"source": "kits/lizardmen/settle",
		"tag": "Godot Native · 5 Spiral Towns",
		"scene": "res://lizardman_town.tscn",
		"data_dir": "res://data/lizardmen",
		"blurb": "Autarkic 75°/105° rhombic-spiral Lizardman towns: Gila soda-lake salt pans & West Reliquary, Skink halite works, Iguana 27-hall Great Granary & tin sluices, Caiman [L] Chimes LEY-5 surge bastion, Draco muster, and Narrows reed barges.",
	},
	"native:the-tubes": {
		"name": "The Tubes — 6,500-Pop Subterranean Lava-Tube City",
		"section": "world",
		"source": "settlements/tubes",
		"tag": "Godot Native · KCavern 6.5k",
		"scene": "res://the_tubes.tscn",
		"data_dir": "res://data/lizardmen",
		"blurb": "Major 6,500-population subterranean city inside tube_rift_08: 3 Surface-Nets flood-basalt vaults under a 38 m open collapse skylight, East caste galleries, 12 lz-fungus crop tubes, ruined Station #8 subway, and Narrows SW barge slip.",
	},
	"native:the-pile": {
		"name": "The Pile & Loj Nahn — Ruined Arcology Seam",
		"section": "world",
		"source": "kits/ancients/targets/arcpile",
		"tag": "Godot Native · Arcpile Seam",
		"scene": "res://the_pile.tscn",
		"data_dir": "",
		"blurb": "Ruined 940x940x435 m arcpile megastructure (82 crosswise 10-storey slabs, terraced ziggurat capstone & collapsed SE corner): Iguana Lizardman night-gleaners & mg_pile_crag below cut-off Loj Nahn Crown Island (1,000 Tungangs, 832 roof farm plots, 6 rope bridges, guarded hoist & Spire-Ledge cable).",
	},
	"native:skywatch": {
		"name": "Skywatch — Grand Observatory Priory & Caravan Town",
		"section": "world",
		"source": "godot/skywatch",
		"tag": "Open-World Terrain + 720-Citizen Sim",
		"scene": "res://skywatch.tscn",
		"blurb": "Jimjam astrological priory spire (+3,817 m ASL) & outer-gate caravan town on the Northern Pass terrain & 720-citizen sim: live moon telescopes, 7 helical minarets, 8 Almanac dates & Longsong-grade PBR interiors."
	},
	"native:deep-ward": {
		"name": "Deep-Ward (!Dīp-!Wād) — Pelagic Ark-Ward Anchorage",
		"section": "world",
		"source": "godot/deep_ward",
		"tag": "Godot Native · Pelagic + -85 m Trench",
		"scene": "res://deep_ward.tscn",
		"blurb": "Home storm roadstead of the Fleet-Born (!Flīt-!Bōn, px 148,492; 1.60 atm, 0.75 g): 6 coupled 89g Ark-Wards on 1.881 m KTIDE diurnal heave, zero land cottages, paktong Smelt-Reach, -85 m Lost-City brucite dive grotto, 260 Hz tsunami haul-out drill & 5 sea-nomad fleets."
	},
	"native:mavs-refuge": {
		"name": "Mav's Refuge (Maabin Erepyuj) — Hyperjungle Canopy Capital",
		"section": "world",
		"source": "godot/mavs_refuge",
		"tag": "Godot Native · 4,400-Citizen Sim",
		"scene": "res://mavs_refuge.tscn",
		"blurb": "Seat of the Beast Rider Confederacy & Quetzal High Council (-1,463 m ASL, 1.92 atm): 175 hypertrees, 79 canopy platforms, 82 rope bridges, 4 working trunk/moot lifts, leaf-thatch Crown Market (109 stalls), Mav's Coterie Quetzal-Izani quay village, 4,400-citizen vertical logistics & F9 Game Mode."
	},
	"native:skyroost": {
		"name": "Skyroost — Beast Rider Flyer Village in One Great Tree",
		"section": "world",
		"source": "godot/skyroost",
		"tag": "Godot Native · Playable Flying Mount",
		"scene": "res://skyroost.tscn",
		"blurb": "Beast Rider Confederacy rookery village beside Mav's Refuge (1.75 atm): one Great Tree in a 2 x 2 km mountain-ringed valley, its decks, spiral ramp, rope bridges and lift; the river and its falls; play a rider on the rookery and take wing (E mount, Space climb, Q descend)."
	},
	"native:thunderdome-arena": {
		"name": "The Thunderdome — a Working Post-Apocalyptic Fight Arena",
		"section": "world",
		"source": "godot/arena",
		"tag": "Godot Native · Timetabled Bouts & Crowd",
		"scene": "res://thunderdome_arena.tscn",
		"args": ["--ready-bout"],
		"blurb": "The post-apoc kit's arena with its show running: Voth's eight weighted fight cards on a timetable (fill, enter, fight, change, empty), stands re-raked so every seat sees the 6 m circle, a VIP box, stage crews hauling sets through the gates, the fallen dragged off, and a see-through chain-link cage. Its toolbar has the camera and five views, chooses who fights next, sends fighters out at once (B), and hands you one of the fighters (J)."
	},
	"native:girder": {
		"name": "Girder (Gördar) — Cyclopean Steel-Ruin Refuge, Market & Rural Hub",
		"section": "world",
		"source": "godot/girder",
		"tag": "Godot Native · 2,600-Citizen Sim",
		"scene": "res://girder.tscn",
		"data_dir": "res://data/girder",
		"blurb": "Central fortified refuge & scrap-iron market town (600 residents inside R = 210 m palisade, 4 cyclopean 30-storey rusted steel-frame towers, +180 m Sky-Roost flyer decks, 4 working capstan lifts & Round Tajug Hall) serving 4 rural hamlets & 6 beast-ranches (2,000 pop) plus the Migratory Band Moot [N]."
	},
	"native:pinnacle-rock": {
		"name": "Pinnacle Rock (Tsé-Íí'áh) — 3-Tier Sandstone Mesa, Flyer Roosts & 18-Band Seat",
		"section": "world",
		"source": "godot/pinnacle_rock",
		"tag": "Godot Native · 3,916-Citizen Sim",
		"scene": "res://pinnacle_rock.tscn",
		"data_dir": "res://data/pinnacle_rock",
		"blurb": "Northern Beast Rider Confederacy seat (-1,287 m ASL, 1.88 atm): 3-tier red sandstone mesa (+250/+305/+415 m) & 26 fins/spires, Deep Root cavern, 4 roofed counterweight lifts, Great South Stair, 6-terrace farms, 4 clearing hamlets (916 pop), 18 seasonal nomad/flyer bands [N/U], & playable flying mounts."
	},
	"native:kautoa": {
		"name": "Kautoan Kingdom — Kautoa, the Ring Sea Port Capital",
		"section": "world",
		"source": "settlements/isle-demo",
		"tag": "Godot Native · 5,900-Citizen Sim",
		"scene": "res://kautoa.tscn",
		"data_dir": "res://data/kautoa",
		"blurb": "The Islanders' port capital built and run in Godot from the isle demo's own plan: Sumba spire roofs over thatch skirts on coral-rag footings, furnished rooms and sleeping mats, the quays and the moored fleet, and a town of fishers, weavers and smiths trading with Valapo by lakatoi and oruwa.",
	},
	"place:sq80bzd7ep-monastery": {
		"name": "Longsong — Head Monastery & Valley Town",
		"section": "world",
		"source": "openworld/oidong-highrift · sq80bzd7ep",
		"tag": "Deployed · Oidong & High Rift",
		"scene": "res://walk.tscn",
		"case_path": "res://data/world-oidong-highrift/index.json",
		"at": "sq80bzd7ep",
		"data_dir": "res://data/world-oidong-highrift/places/sq80bzd7ep-monastery",
		"blurb": "Jump directly to Longsong's deployed site bookmark in Xanadu, Oidong & the High Rift: valley town, Mirror Gate, Great Assembly Hall, butter-lamp interiors, and subterranean relic vault."
	},
	"place:sfgtxw10kr-arcology": {
		"name": "Strongbow — Canyon Arcology",
		"section": "world",
		"source": "openworld/oidong-highrift · sfgtxw10kr",
		"tag": "Deployed · Oidong & High Rift",
		"scene": "res://walk.tscn",
		"case_path": "res://data/world-oidong-highrift/index.json",
		"at": "strongbow",
		"data_dir": "res://data/world-oidong-highrift/places/sfgtxw10kr-arcology",
		"blurb": "Jump directly to Strongbow's deployed canyon megastructure & plateau gateway bookmark overlooking the Oidong Great Cataract in Xanadu, Oidong & the High Rift."
	},
	"place:ssinggjar01": {
		"name": "The Singing Gjar — High-Rift Outpost",
		"section": "world",
		"source": "openworld/oidong-highrift · ssinggjar01",
		"tag": "Deployed · Oidong & High Rift",
		"scene": "res://walk.tscn",
		"case_path": "res://data/world-oidong-highrift/index.json",
		"at": "ssinggjar01",
		"data_dir": "res://data/world-oidong-highrift/places/ssinggjar01",
		"blurb": "Jump directly to The Singing Gjar's deployed priory outpost & terraced beck-fields bookmark in Xanadu, Oidong & the High Rift."
	},
	"place:smirrorgrange01": {
		"name": "The Mirror Grange — Xanadu Outpost",
		"section": "world",
		"source": "openworld/oidong-highrift · smirrorgrange01",
		"tag": "Deployed · Oidong & High Rift",
		"scene": "res://walk.tscn",
		"case_path": "res://data/world-oidong-highrift/index.json",
		"at": "smirrorgrange01",
		"data_dir": "res://data/world-oidong-highrift/places/smirrorgrange01",
		"blurb": "Jump directly to The Mirror Grange's deployed grange & herders' hamlets bookmark in Xanadu, Oidong & the High Rift."
	},
	"place:scaldronhouse01": {
		"name": "The Caldron House — Rift Outpost",
		"section": "world",
		"source": "openworld/oidong-highrift · scaldronhouse01",
		"tag": "Deployed · Oidong & High Rift",
		"scene": "res://walk.tscn",
		"case_path": "res://data/world-oidong-highrift/index.json",
		"at": "scaldronhouse01",
		"data_dir": "res://data/world-oidong-highrift/places/scaldronhouse01",
		"blurb": "Jump directly to The Caldron House's deployed rift shelf outpost bookmark in Xanadu, Oidong & the High Rift."
	},
	"biome:testbed": {
		"name": "Biome Testbed — All 16 Ported Biomes & Stations",
		"section": "biome",
		"source": "godot/tools/export_biome_testbed.py",
		"tag": "16 Biomes · Walk + Look",
		"scene": "res://biome_testbed.tscn",
		"data_dir": "res://data/biome-testbed",
		"blurb": "Walkable 3D look-dev testbed across all 16 open-world candidate biomes (Bowl / SE Desert through Xanadu) organized A→Z with every biome's stations underneath: 3D wind grass, 5-stage tree cohorts, dense understory, and geological landforms."
	},
	"kit:inspector": {
		"name": "Kits Inspector — All 51 Cultural Building Kits",
		"section": "kit",
		"source": "tools/kit_pack.py",
		"tag": "51 Kits · Walk + Lights",
		"scene": "res://kits_inspector.tscn",
		"data_dir": "",
		"blurb": "Walkable 3D street plaza & interior lighting host for all 51 ported cultural & architectural building kits: live kit browser, 1st/3rd-person collision walk, Day/Dusk/Night sky clock, Electrified vs Flame/Lantern lighting modes, Pin, Inspector, Polygon measure & Minimap."
	},
	"faction:guild-halls": {
		"name": "Guild & Mercenary Halls — Xanadu, Iziz & the Iron Republic",
		"section": "faction",
		"source": "core/hall/tools/godot_halls.py",
		"tag": "3 Kits · Cut Storeys · Lit",
		"scene": "res://guild_halls.tscn",
		"data_dir": "",
		"blurb": "A street a kit of guild halls and mercenary company halls (Xanadu; the Iziz Watch and Reliquary in their Ancient shells; the Iron Republic): each hall whole, then cut open at its ground and upper storeys, gates on the street, lamps lit by the clock."
	},
	"vehicle:inspector": {
		"name": "Krator Objects Inspector — All 624 Placeable Vessels, Mechs, Vehicles, Fauna, Resources & Props",
		"section": "vehicle",
		"source": "tools/vehicles_pack.py",
		"tag": "10 Collections · 624 Objects",
		"scene": "res://vehicles_inspector.tscn",
		"data_dir": "",
		"collection_id": "ringsea",
		"blurb": "Walkable & flyable 3D Harbor Basin, Proving Ground & Menagerie for all 10 Krator Object collections (624 classes, 753 prototypes): Ring Sea & Port ships at y=0 waterline, Mechs & Extraplanar walkers, Motor Vehicles & Rail, Carts & Vardos, 209 Fauna species, 29 Resource Nodes, 48 Master Plants, and 204 Master Catalog Props."
	},
	"vehicle:settlement-builder": {
		"name": "Settlement Builder — the Player's Pieces on the Building and Placement Kit",
		"section": "vehicle",
		"source": "godot/krator/outposts/kpk_outpost.gd",
		"tag": "Piece Builder · Ops · Bill in kg",
		"scene": "res://modhouse_builder.tscn",
		"data_dir": "",
		"pieces_demo": true,
		"blurb": "A player's camp laid out with the piece builder (KPkOutpost on the Building and Placement Kit): fences, crates and a wagon in a yard, a pier on the pond, a market corner. B toggles pieces mode: pick a piece, a green or red ghost, R to turn, click to build, Ctrl+Z to undo; every piece an op in the camp's log, paid in kg of timber, clay or stone from its store. Docks only on water, nothing on a house's lot or past the claim. Runs on the CC0 packs alone; the licensed Egypt harbour, Rome and tavern pieces join when the private submodule is present."
	},
	"lab:character_creator": {
		"name": "Character Presets & World Avatar Creator",
		"subtitle": "Recruitable PC Roster · Thumbnail Cards · Custom Adventurer",
		"section": "lab",
		"source": "godot/character_creator.gd",
		"tag": "AVATARS & PCs",
		"badge": "AVATARS & PCs",
		"accent": Color(1.0, 0.86, 0.42),
		"scene": "res://character_creator.tscn",
		"blurb": "Select any Recruitable PC or custom Adventurer from visual portrait cards to spawn in 3rd-person across Krator worlds and the Kenshi+ Sparring Arena."
	},
	"lab:party": {
		"name": "Party Yard",
		"subtitle": "Twin Spear-Queens · Inventory, Equipment, Hauling & Carts",
		"section": "lab",
		"source": "godot/party_yard.gd",
		"tag": "PARTY & ITEMS",
		"badge": "PARTY & ITEMS",
		"accent": Color(0.96, 0.78, 0.40),
		"scene": "res://party_yard.tscn",
		"blurb": "Kira and Kiri under your hand: click to select, right click to send, pick things up, slide them onto the body, open chests, haul loads alone or together, pull a cart, or walk one of them by hand in first person."
	},
	"lab:props": {
		"name": "Prop Viewer",
		"subtitle": "Every item, one at a time · Inventory pictures",
		"section": "lab",
		"source": "godot/prop_viewer.gd",
		"tag": "ITEMS",
		"badge": "ITEMS",
		"accent": Color(0.86, 0.74, 0.46),
		"scene": "res://prop_viewer.tscn",
		"blurb": "Every item of the world on a studio turntable: weapons, tools, garments, packs, food and the hosts' trade goods, searched by name or kind, with its weight, material, model and inventory picture."
	},
	"lab:wardrobe": {
		"name": "Character & Wardrobe Studio",
		"subtitle": "59 Peoples · 6,600+ 1K PBR Garments · Named NPC Baker",
		"section": "lab",
		"source": "godot/character_lab.gd",
		"tag": "STUDIO",
		"badge": "STUDIO",
		"accent": Color(0.96, 0.78, 0.34),
		"scene": "res://character_lab.tscn",
		"tab": "wardrobe",
		"blurb": "MPFB2 male, female, Giant, therian & 4-arm studio: per-slot 1K PBR garment mixer, morphs, RGB layer audit, comments, and peoples.json preset baking."
	},
	"lab:animation": {
		"name": "Animation & 6-Body Posture Lab",
		"subtitle": "230+ Clips · 6 Body Rigs · Live Posture & Gait",
		"section": "lab",
		"source": "godot/character_lab.gd · tab_anim_posture.gd",
		"tag": "230+ CLIPS",
		"badge": "230+ CLIPS",
		"accent": Color(0.46, 0.84, 0.96),
		"scene": "res://character_lab.tscn",
		"tab": "anim",
		"blurb": "Simultaneous 6-body lineup (Male, Female, Stocky, Tall, Giant, 4-Arm), frame stepper, spine/limb posture offsets, and posture.json round-trip tuning."
	},
	"lab:arsenal": {
		"name": "Arsenal, Grip & Livery Lab",
		"subtitle": "638 Props · Two-Hand & Shield Grips · Heraldry",
		"section": "lab",
		"source": "godot/character_lab.gd · tab_arsenal.gd",
		"tag": "638 PROPS",
		"badge": "638 PROPS",
		"accent": Color(0.94, 0.64, 0.32),
		"scene": "res://character_lab.tscn",
		"tab": "arms",
		"blurb": "Cultural blades, polearms, shields, bows, firearms, hip sheaths, live Verlet tassel physics, R/L grip XYZ gizmo tuner, and military livery matcher."
	},
	"lab:combat": {
		"name": "Kenshi+ Combat & Extraplanar Arena",
		"subtitle": "Cultural Duels · 4-Arm · 24 Extraplanar Entities",
		"section": "lab",
		"source": "godot/character_lab.gd · tab_combat.gd",
		"tag": "ARENA",
		"badge": "ARENA",
		"accent": Color(0.94, 0.44, 0.34),
		"scene": "res://character_lab.tscn",
		"tab": "combat",
		"blurb": "Paired Kenshi+ 1v1 combat arena with 7-limb health, Poise, timed Parry & Riposte, RTWP pause, Monk vs Monk duels, 4-arm guards & Extraplanar entities."
	},
	"lab:trade": {
		"name": "Jobs, Hero Stations & Caravan Trade Lab",
		"subtitle": "Work Loops · Animated Stations · Trade Cargo",
		"section": "lab",
		"source": "godot/character_lab.gd · tab_trade.gd",
		"tag": "WORLD JOBS",
		"badge": "WORLD JOBS",
		"accent": Color(0.54, 0.88, 0.54),
		"scene": "res://character_lab.tscn",
		"tab": "trade",
		"blurb": "Citizen job loops, Sip/Bite edible hand props, 44 animated KratorHeroStationRig workshops, and caravan trade cargo across 12+ packaging cultures."
	},
	"lab:look": {
		"name": "Material, Bevel & Weathering Look Lab",
		"subtitle": "1K PBR Library · UV2 Edge Bevels · Dust & Wear",
		"section": "lab",
		"source": "godot/look_lab.gd",
		"tag": "SHADERS",
		"badge": "SHADERS",
		"accent": Color(0.78, 0.66, 0.96),
		"scene": "res://look_lab.tscn",
		"data_dir": "",
		"blurb": "Swatches of Krator's heaviest library surfaces (wall, ledge, 35° pitched slab, sphere) under low/high/photo lighting tiers, raking sun, and weathering."
	},
	"lab:kits": {
		"name": "Building Kits & Vehicles Inspector",
		"subtitle": "51 Cultural Kits · Day/Night Sky · Interior Lamps",
		"section": "lab",
		"source": "godot/kits_inspector.gd",
		"tag": "51 KITS",
		"badge": "51 KITS",
		"accent": Color(0.92, 0.74, 0.36),
		"scene": "res://kits_inspector.tscn",
		"blurb": "Walkable 3D street plaza & interior lighting host for all 51 cultural building kits with Day/Dusk/Night sky clock, Electrified vs Flame lamps & Minimap."
	},
	"lab:objects": {
		"name": "Props, Furniture & Trade Cargo Inspector",
		"subtitle": "10 Collections · 624 Vessels, Mechs, Fauna & Props",
		"section": "lab",
		"source": "godot/vehicles_inspector.gd",
		"tag": "624 OBJECTS",
		"badge": "624 OBJECTS",
		"accent": Color(0.42, 0.86, 0.88),
		"scene": "res://vehicles_inspector.tscn",
		"collection_id": "ringsea",
		"blurb": "Walkable & flyable 3D Harbor Basin, Proving Ground & Menagerie: ships at waterline, war-walkers, carts, 209 fauna, resource nodes, plants & catalog props."
	},
	"lab:biomes": {
		"name": "16-Biome Flora, Wind & Landform Testbed",
		"subtitle": "16 Biomes A→Z · 3D Wind Grass · Tree Cohorts",
		"section": "lab",
		"source": "godot/biome_testbed.gd",
		"tag": "16 BIOMES",
		"badge": "16 BIOMES",
		"accent": Color(0.68, 0.90, 0.44),
		"scene": "res://biome_testbed.tscn",
		"blurb": "Walkable 3D look-dev testbed across all 16 open-world biomes organized A→Z with stations, 3D wind grass, 5-stage tree cohorts, understory & landforms."
	},
	"lab:skywatch": {
		"name": "Skywatch & Planetary Observatory",
		"subtitle": "Live 6-Moon Optical Telescopes · 8 Almanac Dates",
		"section": "lab",
		"source": "godot/skywatch",
		"tag": "OBSERVATORY",
		"badge": "OBSERVATORY",
		"accent": Color(0.96, 0.82, 0.46),
		"scene": "res://skywatch.tscn",
		"blurb": "Interactive astrological observatory spire (+3,817 m ASL): walk-up optical moon telescopes [E], Ringed Sovereign sky shader, and 8 Almanac dates."
	},
}

const SKIP_DIRS := {
	"arcologies": true,
	"biome-testbed": true,
	"characters": true,
	"dalab_camp": true,
	"devisers_camp": true,
	"ehighlands-ground": true,  # the Highlands' git-ignored ground bake (biomes/ehighlands/tools): read by ehighlands.tscn, not walk.tscn's
	"ground_layers": true,
	"isle": true,
	"kits": true,
	"lizardmen": true,
	"m1_slice": true,
	"modhouse": true,  # the modular kits' drawlists (tools/modhouse/export_drawlists.js): read by the kits' own scenes, not a region
	"se-basins-drawn": true,   # the south-east basins' git-ignored bake: read by se_basins_open.tscn (native:se-basins), not walk.tscn
	"sky": true,
	"south-sites": true,
	"strongbow": true,
	"vehicles": true,
	"west-rift-sphere": true,
	"xanadu-corridor": true,   # the Xanadu sphere's git-ignored bakes (openworld/xanadu-sphere/tools): data for xanadu_open.tscn,
	"xanadu-drawn": true,      # not streamed regions (their index.json is the bake's, not walk.tscn's); Greater Xanadu's row is curated
	"xanadu-drawn-k12": true,  # 1:12 side-by-side bake (native:greater-xanadu-k12)
	"xanadu-drawn-west": true,  # the expansions' own bakes, merged into xanadu-drawn
	"xanadu-drawn-se": true,
	"xanadu-drawn-high-rift": true,
	"xanadu-drawn-natural": true,  # the land as the bakes left it, and the natural bake's own records
	"xanadu-ground": true,
	"xanadu-lods": true,
	"xanadu-sphere": true,     # retired alpha sphere data dir (table & masks read by Greater Xanadu, not a separate Gallery card)
	"xanadu-strip": true,
	"world-lod": true,
	"ys": true,
	"ys-region": true,
}


static func res_exists(res_path: String) -> bool:
	if res_path == "":
		return false
	return ResourceLoader.exists(res_path) or FileAccess.file_exists(res_path)


static func dir_exists(res_dir: String) -> bool:
	if res_dir == "":
		return false
	var d := DirAccess.open(res_dir)
	if d != null:
		return true
	return DirAccess.dir_exists_absolute(res_dir)


static func is_lfs_pointer(res_path: String) -> bool:
	if not FileAccess.file_exists(res_path):
		return false
	var f := FileAccess.open(res_path, FileAccess.READ)
	if f == null:
		return false
	var head := f.get_buffer(min(48, f.get_length())).get_string_from_ascii()
	f.close()
	return head.begins_with("version https://git-lfs")


static func inspect_data_dir(dir_path: String) -> Dictionary:
	var dir := dir_path.trim_suffix("/")
	var total_bytes := 0
	var ptr_files := PackedStringArray()
	var d := DirAccess.open(dir)
	if d == null:
		for sent in ["/world.json", "/index.json", "/biome.json", "/region.glb", "/meta.json"]:
			if res_exists(dir + sent) and not is_lfs_pointer(dir + sent):
				return {"exists": true, "ready": true, "mb": 0.1, "pointers": ptr_files}
		return {"exists": false, "ready": false, "mb": 0.0, "pointers": ptr_files}
	d.list_dir_begin()
	var nm := d.get_next()
	while nm != "":
		if not nm.begins_with(".") and not nm.ends_with(".import") and not nm.ends_with(".uid") and not nm.ends_with(".remap"):
			var full := dir + "/" + nm
			if d.current_is_dir():
				var sub := DirAccess.open(full)
				if sub != null:
					sub.list_dir_begin()
					var snm := sub.get_next()
					var checked := 0
					while snm != "":
						if not snm.begins_with(".") and not snm.ends_with(".import") and not snm.ends_with(".uid") and not snm.ends_with(".remap"):
							var sfull := full + "/" + snm
							if not sub.current_is_dir() and FileAccess.file_exists(sfull):
								var sf := FileAccess.open(sfull, FileAccess.READ)
								if sf != null:
									total_bytes += int(sf.get_length())
									sf.close()
								if checked < 6 and is_lfs_pointer(sfull):
									ptr_files.append(sfull)
								checked += 1
						snm = sub.get_next()
					sub.list_dir_end()
			else:
				var f := FileAccess.open(full, FileAccess.READ)
				if f != null:
					total_bytes += int(f.get_length())
					f.close()
				if is_lfs_pointer(full):
					ptr_files.append(full)
		nm = d.get_next()
	d.list_dir_end()
	return {
		"exists": true,
		"ready": ptr_files.is_empty(),
		"mb": float(total_bytes) / (1024.0 * 1024.0),
		"pointers": ptr_files,
	}


static func _has_character_base_mesh() -> bool:
	return ResourceLoader.exists("res://data/characters/pieces/mpfb_male/base.glb") or FileAccess.file_exists("res://data/characters/pieces/mpfb_male/base.glb")


static func _is_entry_ready(e: Dictionary) -> bool:
	var id := str(e.get("id", ""))
	var scene_p := str(e.get("scene", ""))
	if scene_p != "" and not res_exists(scene_p):
		return false
	if scene_p == "res://character_lab.tscn" or scene_p == "res://character_creator.tscn" or id in ["lab:character_creator", "lab:wardrobe", "lab:animation", "lab:arsenal", "lab:combat", "lab:trade", "lab:characters"]:
		return _has_character_base_mesh() and not is_lfs_pointer("res://data/characters/pieces/mpfb_male/base.glb")
	if id == "lab:look" or scene_p == "res://look_lab.tscn":
		var lk_case := "res://data/world-oidong-highrift/places/sq80bzd7ep/world.json"
		return res_exists(lk_case) and not is_lfs_pointer(lk_case)
	if id == "kit:inspector" or id == "lab:kits":
		return res_exists("res://data/kits/kits-manifest.json") and res_exists("res://data/kits/islanders.glb") and res_exists("res://data/kits/xanadu.glb") and not is_lfs_pointer("res://data/kits/islanders.glb")
	if id.begins_with("kit:") or id.begins_with("modular:"):
		var kid := str(e.get("kit_id", id.trim_prefix("kit:").trim_prefix("modular:")))
		var kglb := "res://data/kits/%s.glb" % kid
		return res_exists(kglb) and not is_lfs_pointer(kglb)
	if id == "faction:guild-halls":
		var hglb := "res://data/halls/kits/xanadu-halls.glb"
		return res_exists(scene_p) and res_exists(hglb) and not is_lfs_pointer(hglb)
	if id == "vehicle:inspector" or id == "lab:objects":
		return res_exists("res://data/vehicles/vehicles-manifest.json") and res_exists("res://data/vehicles/ringsea.glb") and res_exists("res://data/vehicles/mechs.glb") and res_exists("res://data/vehicles/motor-vehicles.glb") and not is_lfs_pointer("res://data/vehicles/ringsea.glb")
	if id.begins_with("vehicle:"):
		var vcid := str(e.get("collection_id", id.trim_prefix("vehicle:")))
		var vglb := "res://data/vehicles/%s.glb" % vcid
		return res_exists(vglb) and not is_lfs_pointer(vglb)
	if id == "biome:testbed" or id == "lab:biomes":
		var bmf_p := "res://data/biome-testbed/manifest.json"
		if not res_exists(bmf_p) or is_lfs_pointer(bmf_p):
			return false
		var binfo := inspect_data_dir("res://data/biome-testbed")
		return bool(binfo["ready"]) if bool(binfo["exists"]) else true
	if id.begins_with("biome:"):
		var bid_chk := str(e.get("biome_id", id.trim_prefix("biome:")))
		var bdir_chk := "res://data/biome-testbed/" + bid_chk
		var binfo2 := inspect_data_dir(bdir_chk)
		return bool(binfo2["ready"]) if bool(binfo2["exists"]) else res_exists("res://data/biome-testbed/manifest.json")
	if id == "native:skywatch" or id == "lab:skywatch":
		return res_exists("res://skywatch.tscn")
	if id == "native:deep-ward":
		return res_exists("res://deep_ward.tscn")
	if id == "native:lizardman-town":
		return res_exists("res://lizardman_town.tscn") and res_exists("res://data/lizardmen/wr_g1_towns.json") and res_exists("res://data/kits/lizardmen.glb") and not is_lfs_pointer("res://data/kits/lizardmen.glb")
	if id == "native:the-tubes":
		return res_exists("res://the_tubes.tscn") and res_exists("res://data/lizardmen/tubes_cavern.json") and res_exists("res://data/lizardmen/tubes_cavern.bin") and not is_lfs_pointer("res://data/lizardmen/tubes_cavern.bin")
	if id in ["native:high-eave", "native:warden-cliff-town"]:
		return res_exists(scene_p) and res_exists("res://data/kits/warden-cliff.glb") and not is_lfs_pointer("res://data/kits/warden-cliff.glb")
	if id == "native:the-pile":
		return res_exists("res://the_pile.tscn") and res_exists("res://data/west-rift-arcologies/arcpile.glb") and not is_lfs_pointer("res://data/west-rift-arcologies/arcpile.glb") and res_exists("res://data/kits/tungang.glb") and not is_lfs_pointer("res://data/kits/tungang.glb")
	if id == "native:mavs-refuge":
		return res_exists("res://mavs_refuge.tscn")
	if id == "native:pinnacle-rock":
		return res_exists("res://pinnacle_rock.tscn")
	if id == "native:skyroost":
		return res_exists("res://skyroost.tscn")
	if id == "native:thunderdome-arena":
		return res_exists("res://thunderdome_arena.tscn") and res_exists("res://data/kits/post-apoc.glb") and not is_lfs_pointer("res://data/kits/post-apoc.glb")
	var data_dir := str(e.get("data_dir", ""))
	if data_dir == "":
		return true
	var info := inspect_data_dir(data_dir)
	return bool(info["exists"]) and bool(info["ready"])


static func find_entry(id: String, entries_in: Array = []) -> Dictionary:
	var canon_id := str(ALIASES.get(id, id))
	var pool: Array = entries_in if not entries_in.is_empty() else discover_entries()
	for ev in pool:
		if ev is Dictionary and str((ev as Dictionary).get("id", "")) == canon_id:
			return ev as Dictionary
	return {}


static func _pretty_slug(raw: String) -> String:
	var s := raw.trim_prefix("world-").replace("-", " ").replace("_", " ")
	var parts := s.split(" ", false)
	var out := PackedStringArray()
	for p in parts:
		out.append(p.substr(0, 1).to_upper() + p.substr(1))
	return " ".join(out) if not out.is_empty() else raw


static func _finalize_entry(id: String, base: Dictionary) -> Dictionary:
	var e := base.duplicate(true)
	e["id"] = id
	var data_dir := str(e.get("data_dir", ""))
	if data_dir == "":
		if e.has("case_path"):
			data_dir = str(e["case_path"]).get_base_dir()
		elif e.has("case_id"):
			data_dir = "res://data/" + str(e["case_id"])
	e["data_dir"] = data_dir

	# Pull extra stats/source from meta.json if present
	var mpath := data_dir + "/meta.json"
	if data_dir != "" and FileAccess.file_exists(mpath) and not is_lfs_pointer(mpath):
		var m = KData.read_json(mpath)
		if m is Dictionary:
			if str(e.get("source", "")) == "" and m.has("page"):
				var pg := str(m["page"]).split("/")
				if pg.size() >= 2:
					e["source"] = pg[0] + "/" + pg[1]
			if m.get("stats") is Dictionary:
				var st: Dictionary = m["stats"]
				e["tris"] = int(st.get("triangles", 0))
				e["records"] = int(st.get("records", 0))

	var info := inspect_data_dir(data_dir) if (data_dir != "" and not id in ["kit:inspector", "vehicle:inspector", "lab:kits", "lab:objects", "lab:biomes"]) else {"exists": true, "ready": true, "mb": 0.1, "pointers": PackedStringArray()}
	if id == "biome:testbed" or id == "lab:biomes":
		var bm_exists := res_exists("res://data/biome-testbed/manifest.json")
		info["exists"] = bm_exists
		if bm_exists and FileAccess.file_exists("res://data/biome-testbed/manifest.json"):
			var bm = KData.read_json("res://data/biome-testbed/manifest.json")
			if bm is Dictionary:
				e["records"] = int((bm as Dictionary).get("station_count", 0))
		info["ready"] = _is_entry_ready(e)
		if not bool(info["ready"]):
			e["lfs_hint"] = "python3 godot/tools/export_biome_testbed.py"
	if id == "kit:inspector" or id == "lab:kits":
		var km = KData.read_json("res://data/kits/kits-manifest.json") if FileAccess.file_exists("res://data/kits/kits-manifest.json") else null
		if km is Dictionary:
			e["records"] = int((km as Dictionary).get("totalPieces", 0))
		var has_glbs := _is_entry_ready(e)
		info["exists"] = res_exists("res://data/kits/kits-manifest.json")
		info["ready"] = has_glbs
		if not has_glbs:
			e["lfs_hint"] = "python3 tools/kit_pack.py --export-glb --out godot/data/kits"
	if id == "vehicle:inspector" or id == "lab:objects":
		var vm = KData.read_json("res://data/vehicles/vehicles-manifest.json") if FileAccess.file_exists("res://data/vehicles/vehicles-manifest.json") else null
		var v_bytes := 0.0
		if vm is Dictionary:
			e["records"] = int((vm as Dictionary).get("totalPieces", 0))
			e["tris"] = int((vm as Dictionary).get("totalTris", 0))
			var vcols: Dictionary = (vm as Dictionary).get("collections", {})
			for vcid in vcols:
				v_bytes += float((vcols[vcid] as Dictionary).get("bytes", 0))
		var has_v_glbs := _is_entry_ready(e)
		info["exists"] = res_exists("res://data/vehicles/vehicles-manifest.json")
		info["ready"] = has_v_glbs
		info["mb"] = v_bytes / (1024.0 * 1024.0) if v_bytes > 0.0 else 0.1
		if not has_v_glbs:
			e["lfs_hint"] = "python3 tools/vehicles_pack.py --export-glb --out godot/data/vehicles"
	# Character Studio & Character Creator need the MPFB2 base mesh (`res://data/characters/pieces/mpfb_male/base.glb`)
	if str(e.get("scene", "")) in ["res://character_lab.tscn", "res://character_creator.tscn"] or id in ["lab:character_creator", "lab:wardrobe", "lab:animation", "lab:arsenal", "lab:combat", "lab:trade", "lab:characters"]:
		var has_pieces := _is_entry_ready(e)
		info["exists"] = res_exists(str(e.get("scene", "res://character_lab.tscn")))
		info["ready"] = has_pieces
		if not has_pieces:
			e["lfs_hint"] = "python3 core/charactermodels/tools/make_mpfb.py && python3 godot/tools/sync_core.py"
	if id == "lab:look":
		info["exists"] = res_exists("res://look_lab.tscn")
		info["ready"] = _is_entry_ready(e)
	if id in ["native:lizardman-town", "native:the-tubes", "native:high-eave", "native:warden-cliff-town", "native:the-pile"]:
		info["exists"] = res_exists(str(e.get("scene", "")))
		info["ready"] = _is_entry_ready(e)
		info["pointers"] = PackedStringArray()
	if id == "native:greater-xanadu-k12":
		info["exists"] = res_exists("res://xanadu_open.tscn")
		info["ready"] = _is_entry_ready(e)
		if not bool(info["ready"]):
			e["lfs_hint"] = "python3 openworld/xanadu-sphere/tools/bake_corridor.py --k=12 && python3 openworld/xanadu-sphere/tools/bake_drawn_ground.py --k=12 --out=xanadu-drawn-k12"
	e["exists"] = bool(info["exists"])
	e["ready"] = bool(info["ready"])
	e["mb"] = float(info["mb"])
	e["pointers"] = info["pointers"]
	if not e["ready"] and not e.has("lfs_hint"):
		var rel_dir := data_dir.replace("res://", "godot/") if data_dir != "" else "godot/data"
		e["lfs_hint"] = "git lfs pull --include=\"%s/**\"" % rel_dir
	return e


static func discover_entries() -> Array:
	var entries: Array = []
	var covered_dirs := {}

	# 1. Add all curated entries whose files/scenes exist in the checkout or .pck
	for id in CURATED:
		var raw: Dictionary = CURATED[id]
		var scene_p := str(raw.get("scene", ""))
		if scene_p != "" and not res_exists(scene_p):
			continue
		var fin := _finalize_entry(id, raw)
		if not bool(fin["exists"]):
			continue
		entries.append(fin)
		if str(fin.get("data_dir", "")) != "":
			covered_dirs[str(fin["data_dir"])] = true

	# 2. Auto-discover any additional deployed streamed open-world regions (`index.json`) in `res://data/*`
	#    (Strictly excluding legacy Godot spike/test slices and partial demos on `res://main.tscn`!)
	var d := DirAccess.open("res://data")
	if d != null:
		d.list_dir_begin()
		var nm := d.get_next()
		var extra_names := PackedStringArray()
		while nm != "":
			if d.current_is_dir() and not nm.begins_with(".") and not SKIP_DIRS.has(nm):
				var full := "res://data/" + nm
				if not covered_dirs.has(full) and FileAccess.file_exists(full + "/index.json"):
					extra_names.append(nm)
			nm = d.get_next()
		d.list_dir_end()
		extra_names.sort()
		for nm2 in extra_names:
			var full2 := "res://data/" + nm2
			entries.append(_finalize_entry("stream:" + nm2, {
				"name": _pretty_slug(nm2) + " (Streamed Region)",
				"section": "openworld",
				"source": "openworld/" + nm2.trim_prefix("world-"),
				"tag": "1:1 Streamed",
				"scene": "res://walk.tscn",
				"case_path": full2 + "/index.json",
				"blurb": "Streamed 1:1 open-world region discovered in godot/data/%s." % nm2,
			}))

	# 3. Auto-discover deployed settlement bookmarks inside `The Catch, the Bowl & Stalker Range` (`res://data/catch-bowl/meta.json`)
	if res_exists("res://catch_bowl.tscn") and FileAccess.file_exists("res://data/catch-bowl/meta.json") and not is_lfs_pointer("res://data/catch-bowl/meta.json"):
		var cb_meta = KData.read_json("res://data/catch-bowl/meta.json")
		if cb_meta is Dictionary and (cb_meta as Dictionary).get("sites") is Array:
			var cb_sites: Array = ((cb_meta as Dictionary)["sites"] as Array).duplicate()
			cb_sites.sort_custom(func(a, b): return String((a as Dictionary).get("name", "")) < String((b as Dictionary).get("name", "")))
			for s_v in cb_sites:
				if not (s_v is Dictionary) or bool((s_v as Dictionary).get("ancient_ruin", false)):
					continue
				var s: Dictionary = s_v
				var sid := String(s.get("id", ""))
				var sname := String(s.get("name", sid))
				var stype := String(s.get("type", "settlement")).capitalize()
				if sid == "":
					continue
				entries.append(_finalize_entry("bookmark:catch-bowl:" + sid, {
					"name": "%s — %s" % [sname, stype],
					"section": "world",
					"source": "openworld/catch-bowl · " + sid,
					"tag": "Deployed · Catch & Bowl",
					"scene": "res://catch_bowl.tscn",
					"site_id": sid,
					"site_name": sname,
					"data_dir": "res://data/catch-bowl",
					"blurb": "Jump directly to %s's deployed %s location bookmark in The Catch, the Bowl & Stalker Range open world." % [sname, stype.to_lower()],
				}))

	# 3b. Auto-discover every individual walkable Biome in `res://data/biome-testbed/manifest.json` (`biome:<id>`)
	if res_exists("res://biome_testbed.tscn") and FileAccess.file_exists("res://data/biome-testbed/manifest.json") and not is_lfs_pointer("res://data/biome-testbed/manifest.json"):
		var bm_doc = KData.read_json("res://data/biome-testbed/manifest.json")
		if bm_doc is Dictionary and (bm_doc as Dictionary).get("biomes") is Array:
			for b_v in (bm_doc as Dictionary)["biomes"]:
				if not (b_v is Dictionary):
					continue
				var b_rec: Dictionary = b_v
				var bid := str(b_rec.get("id", ""))
				if bid == "" or CURATED.has("biome:" + bid):
					continue
				var bname := str(b_rec.get("name", bid))
				var b_sts: Array = b_rec.get("stations", []) if b_rec.get("stations") is Array else []
				var def_st := str(b_rec.get("default_station", ""))
				if def_st == "" and not b_sts.is_empty() and b_sts[0] is Dictionary:
					def_st = str((b_sts[0] as Dictionary).get("id", ""))
				entries.append(_finalize_entry("biome:" + bid, {
					"name": "%s — %d Stations" % [bname, b_sts.size()],
					"section": "biome",
					"source": str(b_rec.get("source", "biomes/" + bid)),
					"tag": "%d Stations · Walkable Biome" % b_sts.size(),
					"scene": "res://biome_testbed.tscn",
					"biome_id": bid,
					"station_id": def_st,
					"data_dir": "res://data/biome-testbed/" + bid,
					"records": b_sts.size(),
					"blurb": str(b_rec.get("region_note", "Walkable Krator biome ecosystem with 5-stage tree cohorts, 3D grass, understory, landforms, and micro-fauna.")),
				}))

	# 3c. Auto-discover every individual walkable Arcology in `res://data/arcologies/menagerie_manifest.json` (`arcology:<id>`)
	if res_exists("res://arcology_menagerie.tscn") and FileAccess.file_exists("res://data/arcologies/menagerie_manifest.json") and not is_lfs_pointer("res://data/arcologies/menagerie_manifest.json"):
		var am_doc = KData.read_json("res://data/arcologies/menagerie_manifest.json")
		if am_doc is Dictionary and (am_doc as Dictionary).get("arcologies") is Array:
			for a_v in (am_doc as Dictionary)["arcologies"]:
				if not (a_v is Dictionary):
					continue
				var a_rec: Dictionary = a_v
				var aid := str(a_rec.get("id", ""))
				if aid == "":
					continue
				var aglb := "res://data/arcologies/" + str(a_rec.get("glb", "targets/%s.glb" % aid))
				var aglb_ok := res_exists(aglb) and not is_lfs_pointer(aglb)
				var amb := float(a_rec.get("bytes", 0)) / (1024.0 * 1024.0)
				var aseat := str(a_rec.get("seating_mode", "mesa_plain")).replace("_", " ")
				var aspan := float(a_rec.get("span_m", 0.0))
				var ahgt := float(a_rec.get("height_m", 0.0))
				var akind := str(a_rec.get("kind", "targets"))
				entries.append({
					"id": "arcology:" + aid,
					"arcology_id": aid,
					"name": str(a_rec.get("title", aid)),
					"section": "world",
					"source": str(a_rec.get("source", "kits/ancients/targets/" + aid)),
					"tag": "%s · %.0f×%.0f m" % [("Settlement Arcology" if akind == "settlements" else "Ancient Arcology"), aspan, ahgt],
					"scene": "res://arcology_menagerie.tscn",
					"data_dir": "",
					"records": int(a_rec.get("collider_count", 0)),
					"tris": int(a_rec.get("triangles", 0)),
					"exists": true,
					"ready": aglb_ok,
					"mb": amb,
					"pointers": PackedStringArray(),
					"lfs_hint": "python3 godot/tools/export_all_arcologies_godot.py",
					"blurb": "Walkable %s megastructure (%s seating, %.0f m span × %.0f m height, %.1fK tris) with 9.5 cm UV2 ferrocrete beveling, oct8 specular AA, and volumetric colliders." % [
						("inhabited settlement arcology" if akind == "settlements" else "Ancient arcology"),
						aseat, aspan, ahgt, float(a_rec.get("triangles", 0)) / 1000.0
					],
				})

	# 4. Auto-discover all ported cultural & architectural building kits in `res://data/kits/kits-manifest.json`
	if res_exists("res://kits_inspector.tscn") and FileAccess.file_exists("res://data/kits/kits-manifest.json"):
		var km_raw = KData.read_json("res://data/kits/kits-manifest.json")
		if km_raw is Dictionary:
			km_raw = with_unlisted_kits(km_raw as Dictionary)
		if km_raw is Dictionary and (km_raw as Dictionary).get("kits") is Dictionary:
			var kits_map: Dictionary = (km_raw as Dictionary)["kits"]
			var kit_lighting_script = load("res://krator/kit_lighting.gd")
			var kid_list: Array = kits_map.keys()
			kid_list.sort()
			for kid0 in kid_list:
				var kid := str(kid0)
				# a guild-halls kit (data/halls/kits: its protos keyed by the hall's record) is drawn by the halls' own scene,
				# not the inspector's plaza, so it is no kit card of its own (PR 52's manifest listed the three, 2026-12-14)
				if res_exists("res://data/halls/kits/%s.glb.json" % kid):
					continue
				var kinfo: Dictionary = kits_map[kid]
				var glb_p := "res://data/kits/%s.glb" % kid
				var glb_ok := res_exists(glb_p) and not is_lfs_pointer(glb_p)
				var mb_sz := 0.0
				if glb_ok and FileAccess.file_exists(glb_p):
					var gf := FileAccess.open(glb_p, FileAccess.READ)
					if gf != null:
						mb_sz = float(gf.get_length()) / (1024.0 * 1024.0)
						gf.close()
				var pcnt := int(kinfo.get("pieceCount", 0))
				var tcnt := int(kinfo.get("tradeCount", 0))
				var lin := str(kinfo.get("lineage", "kit"))
				var cult := str(kinfo.get("culture", kid))
				var lmode_lbl := "Lantern/Hearth"
				if kit_lighting_script != null:
					var lprof: Dictionary = kit_lighting_script.kit_profile(kid, cult)
					lmode_lbl = "Electrified" if str(lprof.get("default_mode", "")) == "electrified" else "Flame/Lantern"
				var kp_dict: Dictionary = kinfo.get("pieces", {}) if kinfo.get("pieces") is Dictionary else {}
				var mod_keys := PackedStringArray()
				for pk0 in kp_dict:
					var pks := str(pk0)
					var pmeta0: Dictionary = kp_dict[pk0] if kp_dict[pk0] is Dictionary else {}
					if pks.contains("_mod_") or pks.contains("-mod-") or pks.ends_with("_mod") or pks.ends_with("-mod") or pks.begins_with("zj_catacomb") or str(pmeta0.get("family", "")).to_lower() == "modular":
						mod_keys.append(pks)
				var mod_cnt := mod_keys.size()
				var kit_tag := ("%d pcs · ★ %d mod · %s" % [pcnt, mod_cnt, lmode_lbl]) if mod_cnt > 0 else ("%d pcs · %s" % [pcnt, lmode_lbl])
				entries.append({
					"id": "kit:" + kid,
					"kit_id": kid,
					"name": "%s" % str(kinfo.get("name", kid)),
					"section": "faction" if FACTION_KITS.has(kid) else "kit",
					"source": "kits/" + kid,
					"tag": kit_tag,
					"scene": "res://kits_inspector.tscn",
					"data_dir": "",
					"records": pcnt,
					"exists": true,
					"ready": glb_ok,
					"mb": mb_sz,
					"pointers": PackedStringArray(),
					"lfs_hint": "python3 tools/kit_pack.py --export-glb %s --out godot/data/kits" % kid,
					"blurb": "Ported %s building kit (%s culture, %s pack): %d walkable prototypes%s, %d census trade mappings, %s interior lighting." % [
						lin, cult, str(kinfo.get("pack", "-")), pcnt,
						(" (including %d procedural modular archetypes)" % mod_cnt) if mod_cnt > 0 else "",
						tcnt, lmode_lbl.to_lower()
					],
				})
				if mod_cnt > 0:
					entries.append({
						"id": "modular:" + kid,
						"kit_id": kid,
						"modular_only": true,
						"name": "%s — Modular Showcase" % str(kinfo.get("name", kid)),
						"section": "modular",
						"source": "kits/" + kid,
						"tag": "★ %d archetypes · %d variants" % [mod_cnt, mod_cnt * 6],
						"scene": "res://kits_inspector.tscn",
						"data_dir": "",
						"records": mod_cnt * 6,
						"exists": true,
						"ready": glb_ok,
						"mb": mb_sz,
						"pointers": PackedStringArray(),
						"lfs_hint": "python3 tools/kit_pack.py --export-glb %s --variants 2 --out godot/data/kits" % kid,
						"blurb": "Walkable 3D Modular Showcase for %s (%s): %d procedural archetypes × 6 distinct seed variants (%d buildings side by side)." % [
							str(kinfo.get("name", kid)), cult, mod_cnt, mod_cnt * 6
						],
					})

	# 5. Auto-discover all ported vessel, mech & vehicle collections in `res://data/vehicles/vehicles-manifest.json`
	if res_exists("res://vehicles_inspector.tscn") and FileAccess.file_exists("res://data/vehicles/vehicles-manifest.json"):
		var vm_raw = KData.read_json("res://data/vehicles/vehicles-manifest.json")
		if vm_raw is Dictionary and (vm_raw as Dictionary).get("collections") is Dictionary:
			var vcols_map: Dictionary = (vm_raw as Dictionary)["collections"]
			var vorder: Array = (vm_raw as Dictionary).get("order", vcols_map.keys())
			for vcid0 in vorder:
				var vcid := str(vcid0)
				if not vcols_map.has(vcid):
					continue
				var vcinfo: Dictionary = vcols_map[vcid]
				var vglb_p := "res://data/vehicles/%s.glb" % vcid
				var vglb_ok := res_exists(vglb_p) and not is_lfs_pointer(vglb_p)
				var vmb := float(vcinfo.get("bytes", 0)) / (1024.0 * 1024.0)
				if vglb_ok and vmb <= 0.01 and FileAccess.file_exists(vglb_p):
					var vgf := FileAccess.open(vglb_p, FileAccess.READ)
					if vgf != null:
						vmb = float(vgf.get_length()) / (1024.0 * 1024.0)
						vgf.close()
				var vpcnt := int(vcinfo.get("pieceCount", 0))
				var vprcnt := int(vcinfo.get("protoCount", vpcnt))
				var vwater := bool(vcinfo.get("waterline", false))
				var vtag := "%d classes · %s" % [vpcnt, ("Harbor Waterline" if vwater else ("%d protos" % vprcnt))]
				entries.append({
					"id": "vehicle:" + vcid,
					"collection_id": vcid,
					"name": str(vcinfo.get("name", vcid)),
					"section": "vehicle",
					"source": str(vcinfo.get("source", "kits/" + vcid)),
					"tag": vtag,
					"scene": "res://vehicles_inspector.tscn",
					"data_dir": "",
					"records": vpcnt,
					"tris": int(vcinfo.get("totalTris", 0)),
					"exists": true,
					"ready": vglb_ok,
					"mb": vmb,
					"pointers": PackedStringArray(),
					"lfs_hint": "python3 tools/vehicles_pack.py --export-glb %s --out godot/data/vehicles" % vcid,
					"blurb": str(vcinfo.get("blurb", "Ported vehicle/vessel collection.")),
				})

	# 6. Every third-party set and rock set in `res://assets/third-party/pieces.json`, opened in the packs' viewer
	if res_exists("res://third_party_viewer.tscn") and FileAccess.file_exists("res://assets/third-party/pieces.json"):
		var TPV = load("res://third_party_viewer.gd")
		for tk: String in TPV.all_keys():
			var P: Array = TPV.pack_of(tk)
			var n_ids: int = (TPV.ids_of(tk) as Array).size()
			var is_rock := tk.begins_with("rocks:")
			var licensed := not str(P[2]).begins_with("CC")
			entries.append({
				"id": "thirdparty:" + tk,
				"tp_key": tk,
				"name": str(P[0]),
				"section": "thirdparty",
				"source": ("%s · " % P[1] if str(P[1]) != "" else "") + "assets/third-party",
				"tag": "%d %s · %s" % [n_ids, "rocks" if is_rock else "pieces", "licensed" if licensed else str(P[2])],
				"scene": "res://third_party_viewer.tscn",
				"data_dir": "",
				"records": n_ids,
				"exists": true,
				"ready": bool(TPV.present(tk)),
				"mb": 0.0,
				"pointers": PackedStringArray(),
				"lfs_hint": "git submodule update --init godot/assets/third-party/licensed",
				"blurb": "%s%s: %s." % [str(P[0]), (" by " + str(P[1])) if str(P[1]) != "" else "", str(P[2])],
			})

	# 7. Every folder of the game's own models no other card shows (krator/model_shelves.gd), in the same viewer
	if res_exists("res://third_party_viewer.tscn"):
		for sh: Dictionary in (load("res://krator/model_shelves.gd") as GDScript).call("all"):
			entries.append({
				"id": "model:" + str(sh["id"]),
				"tp_key": "dir:" + str((sh["dirs"] as Array)[0]),
				"name": str(sh["name"]),
				"section": "model",
				"source": "godot/data/" + str(sh["id"]),
				"tag": "%d models · %d folder%s" % [int(sh["count"]), (sh["dirs"] as Array).size(), "" if (sh["dirs"] as Array).size() == 1 else "s"],
				"scene": "res://third_party_viewer.tscn",
				"data_dir": "",
				"records": int(sh["count"]),
				"exists": true,
				"ready": not is_lfs_pointer(str(sh["first"])),
				"mb": 0.0,
				"pointers": PackedStringArray(),
				"lfs_hint": "git lfs pull --include=\"godot/data/%s/**\"" % str(sh["id"]),
				"blurb": "%s: %d models laid out in rows, each to be picked from the list and looked at." % [str(sh["name"]), int(sh["count"])],
			})

	# 8. Every scene at the project's root that has no card yet
	var carded := {}
	for e_c: Dictionary in entries:
		carded[str(e_c.get("scene", ""))] = true
	var scene_names := {}
	for f0: String in DirAccess.get_files_at("res://"):
		var f1 := f0.trim_suffix(".remap")
		if f1.ends_with(".tscn") and not MENU_SCENES.has(f1.get_basename()) and not carded.has("res://" + f1):
			scene_names[f1.get_basename()] = true
	var scene_list := scene_names.keys()
	scene_list.sort()
	for sn: String in scene_list:
		var sc: Array = SCENE_CARDS.get(sn, [_pretty_slug(sn), "lab", "The scene %s.tscn." % sn])
		entries.append(_finalize_entry("scene:" + sn, {
			"name": sc[0],
			"section": sc[1],
			"source": "godot/%s.gd" % sn,
			"tag": "Scene",
			"scene": "res://%s.tscn" % sn,
			"blurb": sc[2],
		}))

	return entries


static func open_entry(tree: SceneTree, entry: Dictionary) -> int:
	if tree == null or entry.is_empty():
		return ERR_INVALID_PARAMETER
	var resolved := entry.duplicate(true)
	var raw_id := str(resolved.get("id", ""))
	if raw_id != "":
		var canon_id := str(ALIASES.get(raw_id, raw_id))
		if CURATED.has(canon_id):
			var merged: Dictionary = (CURATED[canon_id] as Dictionary).duplicate(true)
			merged["id"] = canon_id
			for k in resolved:
				merged[k] = resolved[k]
			resolved = merged
	pending_entry = resolved
	opened_from_gallery = true
	# the worlds screen's Dev / Party switch; a saved game's place starts as that place does
	KGameMode.from_menu = "" if raw_id.begins_with("game:") else KGameMode.menu_choice()
	var scene_path := str(resolved.get("scene", "res://main.tscn"))
	# through the loader: the page's files read with the bar moving, then it is built behind the loading screen
	return SceneLoader.go(tree, scene_path, str(resolved.get("title", resolved.get("name", ""))))


static func return_to_gallery(tree: SceneTree) -> int:
	if tree == null:
		return ERR_INVALID_PARAMETER
	pending_entry = {}
	if opened_from_home and res_exists("res://home.tscn"):
		opened_from_gallery = false
		return tree.change_scene_to_file("res://home.tscn")
	if opened_from_demo_hub and res_exists("res://demo_launcher.tscn"):
		opened_from_gallery = false
		return tree.change_scene_to_file("res://demo_launcher.tscn")
	opened_from_gallery = false
	if res_exists("res://demo_launcher.tscn") and str(ProjectSettings.get_setting("application/run/main_scene", "")) == "res://demo_launcher.tscn":
		return tree.change_scene_to_file("res://demo_launcher.tscn")
	if res_exists("res://gallery.tscn"):
		return tree.change_scene_to_file("res://gallery.tscn")
	return ERR_FILE_NOT_FOUND
