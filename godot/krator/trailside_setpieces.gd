# KratorTrailsideSetpieces: Open-World Wayside Setpiece, Shrine, Cairn & Hazard Fixture Spawner (`res://krator/trailside_setpieces.gd`).
# Indexes all 42 multi-root regional setpieces across:
#   - `res://data/xanadu/xanadu_oidong_trailside_kit.glb` (10 roots)
#   - `res://data/frontier/frontier_trailside_setpieces.glb` (20 roots)
#   - `res://data/rift/rift_dalab_trailside_kit.glb` (6 roots)
#   - `res://data/labyrinth/fellgang_kimr_trailside_kit.glb` (6 roots)
# Converts runtime `*-convcolonly` / `*Collider*` meshes into `StaticBody3D` convex colliders (`create_convex_shape()`),
# enforces plumb (`Basis.y = Vector3.UP`, `-0.18 m` skirt sink) vs slope-blended (`35%` normal, `<= 14 deg`) terrain alignment,
# resolves `WFIX` (`wfix.gd`) fixture records to authentic 3D roots, and drives `[E]` `InteractPrompt` wayside lore/telemetry!
class_name KratorTrailsideSetpieces
extends Node3D

const KIT_GLBS := [
	"res://data/xanadu/xanadu_oidong_trailside_kit.glb",
	"res://data/frontier/frontier_trailside_setpieces.glb",
	"res://data/rift/rift_dalab_trailside_kit.glb",
	"res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
]

# Complete 42-root specification table (30 Xanadu/Oidong/Frontier + 12 Rift/Dalab/Fellgangs/Kimr)
const SETPIECE_SPECS: Dictionary = {
	# --- Xanadu & Oidong (10) ---
	"SingingGjar_WindHarpPipes": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Listen to Singing Gjar Pipes",
		"title": "Singing Gjar Aeolian Wind-Harp",
		"lore": "Braided bronze-and-bamboo organ pipes tuned to pass gales; pitch rises when high-rift katabatic gusts funnel down the gorge.",
	},
	"SingingGjar_FellgangVugShrine": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "slope", "prompt": "Inspect Crystal-Vug Shrine",
		"title": "Fellgang Amethyst-Vug Wayside Shrine",
		"lore": "Split geode niche hung with stamped tin stair-tokens left by gorge climbers.",
	},
	"VeinCamp_CoppersaltTrough": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Coppersalt Trough",
		"title": "Vein-Camp Coppersalt Watering Trough",
		"lore": "Chiseled blue-green chalcanthite rim; yak and basalt-mule trains water from the upper clear weir.",
	},
	"Oidong_ZenGraniteTriadAndManiWall": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Carved Mani Stones",
		"title": "Oidong Granite Triad & Mani Wall",
		"lore": "Keep the carved slate mantra slabs on your right hand when ascending toward Longsong Monastery.",
	},
	"Oidong_CourierRelayStele": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Courier Relay Stele",
		"title": "Order of Historians Relay Milestone",
		"lore": "Incised stage distances and runner horn-cadence marks linking Mirror Grange, Darling, and Longsong.",
	},
	"Darling_PaperDryingBoards": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Bark-Paper Boards",
		"title": "Darling Daphne-Bark Paper Drying Rack",
		"lore": "Freshly couched sutra sheets curing taut in crisp high-valley sun before woodblock printing.",
	},
	"Longsong_QuietVaultStele": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Decipher Prohibition Stele",
		"title": "Quiet-Vault Acoustic Prohibition Stele",
		"lore": "No iron shod hooves, bells, or raised voices beyond this marker — chronometer pendulums in session.",
	},
	"Laitwal_VeinRegisterAndMoonglassLamp": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "light": Color(0.45, 0.92, 0.96), "prompt": "Read Vein Register",
		"title": "Lightwall Moonglass Adit Lamp & Vein Register",
		"lore": "Potch-and-opal seam tally board lit day and night by a refracting moonglass lantern.",
	},
	"Laitwal_WetDrillAndPotchTable": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Glazier Potch Bench",
		"title": "Glazier Wet-Wire Saw & Potch Sorting Table",
		"lore": "Drip-fed emery wire frame for slicing precious play-of-color seam opal without thermal crazing.",
	},
	"TwinsGodshearth_SplitHornAndSulfurSet": {
		"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"align": "slope", "prompt": "Lay Salt Offering",
		"title": "Split-Horn & Sulfur Wayfarer Shrine",
		"lore": "Sun-bleached twin horns packed with native brimstone and halite crumbs for safe crater-floor passage.",
	},
	# --- Frontier, Ardent, Jimjam, Cut, Catch-Bowl & Stalker Range (20) ---
	"Jimjam_HanduBoundaryAndVeilGnomon": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Read Jamtokku Boundary Gnomon",
		"title": "Handu Crown Boundary & Veil Gnomon",
		"lore": "Three-Wheels brass shadow-pin marking solar noon and royal toll jurisdiction from the lowlands to Skywatch.",
	},
	"Cut_HyperbambooCampSet": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Inspect Hyperbamboo Clearing",
		"title": "Cut Hyperbamboo Cutter's Bivouac",
		"lore": "Seasoned culm racks and billhook whetstones where bamboo gangs clear six-centimetre daily regrowth.",
	},
	"PortVisas_BreachedCraneAndListeningHorn": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Listen through Acoustic Horn",
		"title": "Port Visas Breached Derrick & Fog Listening Horn",
		"lore": "Riveted brass acoustic cone aimed seaward to catch distant bell-buoys across slackwater mist.",
	},
	"Ardent_TolboothDuelingRing": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Inspect Clan Holmgang Ring",
		"title": "Ardent Tolbooth Hazel-Rod Holmgang Ring",
		"lore": "Corded oath-stones where Free-Company disputes are settled to first blood under the Lawspeaker's gavel.",
	},
	"Ardent_PeatCruachAndTinBuddle": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Inspect Peat Stack & Tin Buddle",
		"title": "Highland Peat Cruach & Cassiterite Buddle",
		"lore": "Stacked moorland turf drying beside a inclined timber sluice for washing heavy black tin-stone.",
	},
	"Vaktberg_ScreamerAbatisAndHorn": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Sound Vaktberg Warning Horn",
		"title": "Vaktberg Sharpened Spruce Abatis & Watch-Horn",
		"lore": "Fire-hardened spruce stakes and a cast-bronze pass horn guarding the northern Screamer marches.",
	},
	"FreeClans_NineClanBoundaryPillar": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Read Nine-Clans Oath Runes",
		"title": "Nine-Clans Bronze-Banded Oath Pillar",
		"lore": "Each bronze collar bears the stamp of a Clanthing charter house guaranteeing peaceful caravan transit.",
	},
	"Catch_BittaAshBoilingHearth": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "light": Color(1.0, 0.58, 0.22), "prompt": "Warm Hands at Ash Hearth",
		"title": "Catch Alkali-Ash Boiling Hearth",
		"lore": "Sunken mud-brick evaporating pan rendering bitter pan-crust into clean potash cakes.",
	},
	"Godsgate_FourTongueRimeShrine": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Read Four-Tongue Pass Inscription",
		"title": "Godsgate Four-Tongue Rime Stele",
		"lore": "Parallel prayers in Tocharian, Jamtokku, Ardentic, and Izani carved into frost-split basalt at +3,550 m.",
	},
	"WhiteGills_CoreArchiveAndBloomery": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Inspect Brucite Core Rack",
		"title": "White Gills Drill-Core Rack & Field Bloomery",
		"lore": "Numbered brucite/serpentinite core cylinders catalogued beside a clay-lined assay furnace.",
	},
	"Twins_HallOfTallyMarksCistern": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Refill Canteen & Count Tallies",
		"title": "Hall of Tally Marks Lava-Tube Cistern",
		"lore": "Cool drip-fed basalt cistern lined with generations of caravaneer crossing strokes.",
	},
	"Twins_MudKettleAndLookoutBasins": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Test Sinter Crust Rim",
		"title": "Boiling Mud-Kettle & Fragile Sinter Apron",
		"lore": "Hollow travertine shelf — test every step with a ferruleshod staff lest the scald-crust give way.",
	},
	"Dasri_BowlBeastBreakingCorral": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Inspect Salt-Train Corral",
		"title": "Dasri Salt-Dromedary Breaking Corral",
		"lore": "Gypsum-mortared snubbing post and salt-lick blocks for conditioning young Bowl dromedaries.",
	},
	"SEWall_GateBellFoghornCache": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Open Emergency Pass Cache",
		"title": "SE Crater Wall Fog-Bell & Whiteout Cache",
		"lore": "Wind-driven clapper bell over a sealed tin locker stocked with tallow bricks and guide-cord.",
	},
	"SEWall_MirrorSlumpAndSeismoVault": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Inspect Seismograph Vault",
		"title": "Geomancer Mirror-Slump & Pendulum Vault",
		"lore": "Smoked-drum seismic recorder bolted directly to exposed crater-wall bedrock.",
	},
	"SEWall_CopperVeinFrozenStalker": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Examine Frozen Stalker Hulk",
		"title": "Rime-Locked Ancient Stalker Chassis",
		"lore": "Seized hydraulic actuators crusted in malachite and hard névé above the automaton thermal ceiling.",
	},
	"Outlaws_BrokenCountAndSaltThirsters": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Inspect Outlaw Toll-Stake",
		"title": "Broken-Count & Salt-Thirster Ambush Marker",
		"lore": "Shattered tally-sticks and dry gourds nailed up as a warning to unescorted potash trains.",
	},
	"Outlaws_GlassEatersAndTinSkulls": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Inspect Tin-Skull Totem",
		"title": "Tin-Skulls Salvage-Plate Boundary Totem",
		"lore": "Hammered Stalker carapace trophies smeared with luminous wax along the Kept Wayhouse perimeter.",
	},
	"StalkerGate_KeptWayhouseAndTank": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "plumb", "prompt": "Check Wayhouse Cistern Gauge",
		"title": "Stalker-Gate Kept Wayhouse & Riveted Tank",
		"lore": "Acoustic-baffled masonry refuge outside active Stalker patrol envelopes; cistern valve sealed tight.",
	},
	"Frontier_RangersLastCairnAndSillStones": {
		"glb": "res://data/frontier/frontier_trailside_setpieces.glb",
		"align": "slope", "prompt": "Read Rangers' Last Cairn",
		"title": "Rangers' Last Cairn & Sill-Stones",
		"lore": "Beyond these basalt sill-stones lie the unkept sinter flats — watch for dorsal fins in the drift sand.",
	},
	# --- Rift, Lizardmen & Dalab (6) ---
	"Liz_TurnedRetroactiveStelae": {
		"glb": "res://data/rift/rift_dalab_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Retroactive Stelae",
		"title": "Turned Retroactive Basalt Stelae",
		"lore": "Upright five-glyph basalt stele with fractured leiwen beside its toppled reed-mat-bound predecessor.",
	},
	"Liz_CoilWayhaltAndHaulSledge": {
		"glb": "res://data/rift/rift_dalab_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Seven-Rib Wayhalt",
		"title": "Twisted-Course Basalt Wayhalt & Salt Sledge",
		"lore": "Seven-rib oxblood shade screen sheltering a wooden-runner halite and verdigris-bronze sledge.",
	},
	"Liz_LeySlotShrineMonolith": {
		"glb": "res://data/rift/rift_dalab_trailside_kit.glb",
		"align": "plumb", "prompt": "Sight through Ley Slot",
		"title": "Nested-Aperture Ley-Slot Monolith & Silent Bell",
		"lore": "Razor-straight basalt sightline monolith pierced with nested 1.25x caste apertures and a clapperless bell.",
	},
	"Dalab_FieldPromptSteleAndGodPost": {
		"glb": "res://data/rift/rift_dalab_trailside_kit.glb",
		"align": "plumb", "light": Color(0.24, 0.90, 0.88), "prompt": "Read Holy Prompt Stele",
		"title": "Dalab Field-Prompt Stele & God-Light Post",
		"lore": "Andesite stele incised with PLEASE ANSWER CAREFULLY / MAKE NO MISTAKES beneath the One-Eyed Avatar.",
	},
	"Dalab_RoadsideTollTrilithon": {
		"glb": "res://data/rift/rift_dalab_trailside_kit.glb",
		"align": "plumb", "prompt": "Read 10% Canyon Tariff",
		"title": "Dalab Stepped-Fret Toll Trilithon & Weigh-Beam",
		"lore": "Turquoise stepped-fret lintel suspending a bronze steelyard and stamped terracotta tithe jars.",
	},
	"Dalab_ReformationMilestoneCairn": {
		"glb": "res://data/rift/rift_dalab_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Rayed-Eye Milestone",
		"title": "Turfed Reformation Mound-Cairn & Offering Niche",
		"lore": "Stepped mini-mound waymarker crowned with the Rayed Eye frieze and rattlepod offering gourds.",
	},
	# --- Labyrinth, Fellgangs & Kimr (6) ---
	"Fell_LanternLobeliaAndPeaceCairn": {
		"glb": "res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
		"align": "slope", "light": Color(0.35, 0.68, 1.0), "prompt": "Read Fingerboard & Peace Cairn",
		"title": "Lantern-Lobelia Pole & Gorge Peace Cairn",
		"lore": "Bell-fir post sheltering luminous blue lantern-lobelia blossoms beside a sheared highway fingerboard.",
	},
	"Fell_HighwayChokePicketBarricade": {
		"glb": "res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
		"align": "plumb", "prompt": "Read Salvage-Sign Barricade",
		"title": "Fellgang Highway-Sign & Rebar Choke Barricade",
		"lore": "Bolted car doors, truck tyres, and NO SKABS / PAY OR GO BACK roadsign plates guarding the pass.",
	},
	"Fell_KradzHiddenShaftWaymark": {
		"glb": "res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
		"align": "slope", "light": Color(0.22, 0.94, 0.86), "prompt": "Read Kradz Chalk Waymark",
		"title": "Disguised Kradz Vent-Collar & Glow-Fungus Sign",
		"lore": "Turf-camouflaged shaft lip chalked with Kradz turn-tallies and lit by cold cyan cave fungus.",
	},
	"Kimr_CausewayHawrogSkullPole": {
		"glb": "res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
		"align": "plumb", "prompt": "Inspect Awrog Skull Standard",
		"title": "Kimr Larch Causeway Pole & High Awrog Skull",
		"lore": "Zero-metal 4.2 m peeled larch standard bearing a great Aurochs skull above red-ochre handprints.",
	},
	"Kimr_CorridorTapuatRockArtPlinth": {
		"glb": "res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
		"align": "slope", "prompt": "Trace Seven-Ring Tapu'at",
		"title": "Kimr Seven-Ring Tapu'at Labyrinth Boulder",
		"lore": "Chaos-megabreccia boulder painted in kaolin and red ochre with the seven-circuit Canyon labyrinth.",
	},
	"Kimr_TwoSnoutTabooWarningCairn": {
		"glb": "res://data/labyrinth/fellgang_kimr_trailside_kit.glb",
		"align": "slope", "prompt": "Read Two-Snout Taboo Cairn",
		"title": "Kimr Mammoth-Rib Taboo Cairn & Melon Cache",
		"lore": "Bifurcated two-trunk Twsnawd warning daubed on chaos stone above an emergency cache of wild Melyn melons.",
	},
}

static var _glb_root_cache: Dictionary = {}   # root_name -> Node3D prototype (with colliders converted)
static var _loaded_glbs: Dictionary = {}      # glb_path -> bool

var stream: KratorWorldStream = null
var spawned_entries: Array[Dictionary] = []


static func ensure_prototypes_loaded() -> void:
	for glb_path: String in KIT_GLBS:
		if _loaded_glbs.has(glb_path):
			continue
		if not FileAccess.file_exists(glb_path) or KratorGalleryNav.is_lfs_pointer(glb_path):
			continue
		_loaded_glbs[glb_path] = true
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(ProjectSettings.globalize_path(glb_path), st) != OK:
			continue
		var scene_root := doc.generate_scene(st) as Node3D
		if scene_root == null:
			continue
		var children_copy: Array[Node] = []
		for ch in scene_root.get_children():
			children_copy.append(ch)
		for ch: Node in children_copy:
			if ch is Node3D:
				scene_root.remove_child(ch)
				var proto := ch as Node3D
				_convert_colliders_in_place(proto, String(proto.name))
				_glb_root_cache[String(proto.name)] = proto
		scene_root.free()


static func clear_prototype_cache() -> void:
	for k in _glb_root_cache.keys():
		var n: Node = _glb_root_cache[k]
		if is_instance_valid(n):
			n.free()
	_glb_root_cache.clear()
	_loaded_glbs.clear()


static func available_root_names() -> PackedStringArray:
	ensure_prototypes_loaded()
	var out := PackedStringArray()
	for k: String in SETPIECE_SPECS.keys():
		if _glb_root_cache.has(k):
			out.append(k)
	return out


static func has_root(root_name: String) -> bool:
	ensure_prototypes_loaded()
	return _glb_root_cache.has(root_name)


static func _convert_colliders_in_place(root: Node3D, root_key: String) -> int:
	var spec: Dictionary = SETPIECE_SPECS.get(root_key, {}) as Dictionary
	var rec_meta := {
		"id": root_key,
		"name": String(spec.get("title", root_key.replace("_", " "))),
		"key": root_key,
		"family": "Trailside Setpiece",
	}
	root.set_meta("krator_piece_record", rec_meta)
	var to_convert: Array[MeshInstance3D] = []
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var nm_low := mi.name.to_lower()
		if nm_low.ends_with("-convcolonly") or nm_low.contains("collider"):
			to_convert.append(mi)
		else:
			mi.set_meta("krator_piece_record", rec_meta)
	var converted := 0
	for mi: MeshInstance3D in to_convert:
		var shape := mi.mesh.create_convex_shape()
		var xf := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != root:
			if cur is Node3D:
				xf = (cur as Node3D).transform * xf
			cur = cur.get_parent()
		var sb := StaticBody3D.new()
		sb.name = (String(mi.name).replace("-convcolonly", "") + "_Body").validate_node_name()
		sb.transform = xf
		sb.set_meta("krator_piece_record", rec_meta)
		var cs := CollisionShape3D.new()
		cs.shape = shape
		sb.add_child(cs)
		root.add_child(sb)
		if mi.get_parent() != null:
			mi.get_parent().remove_child(mi)
		mi.free()
		converted += 1
	return converted


static func instantiate_setpiece(root_name: String) -> Node3D:
	ensure_prototypes_loaded()
	if not _glb_root_cache.has(root_name):
		return null
	var proto: Node3D = _glb_root_cache[root_name]
	var inst := proto.duplicate() as Node3D
	var spec: Dictionary = SETPIECE_SPECS.get(root_name, {}) as Dictionary
	if spec.has("light"):
		var lc: Color = spec["light"] as Color
		var omni := OmniLight3D.new()
		omni.name = "SetpieceGlowLight"
		omni.light_color = lc
		omni.light_energy = 1.35
		omni.omni_range = 6.5
		omni.shadow_enabled = false
		omni.position = Vector3(0.0, 1.35, 0.0)
		inst.add_child(omni)
	return inst


# Resolves a `WFIX` (`wfix.gd`) fixture dictionary (`{kind, culture, role, shrineKey, ruin, ...}`) to the best 3D root name.
static func resolve_wfix_root(fix: Dictionary, region_id: String = "") -> String:
	var shrine_k := String(fix.get("shrineKey", ""))
	if shrine_k == "split_horn_shrine":
		return "TwinsGodshearth_SplitHornAndSulfurSet"
	var kind := String(fix.get("kind", ""))
	var culture := String(fix.get("culture", "")).to_lower()
	var role := String(fix.get("role", "")).to_lower()
	var reg := region_id.to_lower()

	if kind == "tube-hall":
		return "Twins_HallOfTallyMarksCistern"
	if role == "wind-harp":
		return "SingingGjar_WindHarpPipes"
	if role == "mani-wall":
		return "Oidong_ZenGraniteTriadAndManiWall"
	if role == "warning-stele":
		return "Longsong_QuietVaultStele"
	if role == "gnomon":
		return "Jimjam_HanduBoundaryAndVeilGnomon"
	if role == "arena":
		return "Ardent_TolboothDuelingRing"
	if role == "corral":
		return "Dasri_BowlBeastBreakingCorral"
	if role == "waystation" or (kind == "waystation-oasis" and reg.contains("stalker")):
		return "StalkerGate_KeptWayhouseAndTank"
	if bool(fix.get("ruin", false)) and (reg.contains("stalker") or reg.contains("catch")):
		return "SEWall_CopperVeinFrozenStalker"

	if culture.contains("lizard") or reg.contains("reed") or reg.contains("rift"):
		return "Liz_LeySlotShrineMonolith" if kind == "cairn" else "Liz_CoilWayhaltAndHaulSledge"
	if culture.contains("dalab"):
		return "Dalab_RoadsideTollTrilithon" if kind == "toll-gate" else "Dalab_FieldPromptSteleAndGodPost"
	if culture.contains("fell") or reg.contains("blakhed") or reg.contains("kradz"):
		return "Fell_HighwayChokePicketBarricade" if kind == "toll-gate" else "Fell_KradzHiddenShaftWaymark"
	if culture.contains("kimr"):
		return "Kimr_CausewayHawrogSkullPole" if kind == "toll-gate" else "Kimr_TwoSnoutTabooWarningCairn"
	if culture.contains("ardent") or culture.contains("clan"):
		return "Vaktberg_ScreamerAbatisAndHorn" if kind == "toll-gate" else "FreeClans_NineClanBoundaryPillar"
	if culture.contains("jimjam"):
		return "Jimjam_HanduBoundaryAndVeilGnomon"
	if culture.contains("dasri") or reg.contains("catch") or reg.contains("twins"):
		return "Catch_BittaAshBoilingHearth" if kind == "waystation-oasis" else "TwinsGodshearth_SplitHornAndSulfurSet"
	return "Oidong_ZenGraniteTriadAndManiWall" if kind == "cairn" else "Oidong_CourierRelayStele"


static func compute_aligned_transform(root_name: String, pos: Vector3, yaw_rad: float, terrain_normal: Vector3 = Vector3.UP, min_corner_dh: float = 0.0) -> Transform3D:
	var spec: Dictionary = SETPIECE_SPECS.get(root_name, {}) as Dictionary
	var align_mode := String(spec.get("align", "plumb"))
	var up := Vector3.UP
	var final_pos := pos
	if align_mode == "plumb":
		# Architectural/masonry/fluid-basin setpieces stay strictly vertical and sink skirt -0.18 m below min corner
		final_pos.y += minf(0.0, min_corner_dh) - 0.18
	else:
		# Surface rubble/cairn/slump setpieces blend 35% toward terrain normal, clamped to <= 14 degrees
		var n := terrain_normal.normalized() if terrain_normal.length_squared() > 1e-6 else Vector3.UP
		var blended := Vector3.UP.lerp(n, 0.35).normalized()
		var max_tilt := deg_to_rad(14.0)
		var ang := acos(clampf(Vector3.UP.dot(blended), -1.0, 1.0))
		if ang > max_tilt and ang > 1e-5:
			var axis := Vector3.UP.cross(blended).normalized()
			blended = Basis(axis, max_tilt) * Vector3.UP
		up = blended
		final_pos.y -= 0.04

	var fwd := Vector3(sin(yaw_rad), 0.0, cos(yaw_rad))
	var right := up.cross(fwd).normalized()
	if right.length_squared() < 1e-6:
		right = Vector3.RIGHT
	fwd = right.cross(up).normalized()
	return Transform3D(Basis(right, up, fwd), final_pos)


func place_setpiece(root_name: String, reg_or_world_pos: Vector3, yaw_rad: float = 0.0, terrain_normal: Vector3 = Vector3.UP, min_corner_dh: float = 0.0) -> Dictionary:
	var node := instantiate_setpiece(root_name)
	if node == null:
		return {}
	add_child(node)
	var xf_reg := compute_aligned_transform(root_name, reg_or_world_pos, yaw_rad, terrain_normal, min_corner_dh)
	if stream != null:
		node.transform = Transform3D(xf_reg.basis, stream.local(xf_reg.origin.x, xf_reg.origin.y, xf_reg.origin.z))
	else:
		node.transform = xf_reg
	var spec: Dictionary = SETPIECE_SPECS.get(root_name, {}) as Dictionary
	var entry := {
		"root_name": root_name,
		"node": node,
		"reg_pos": xf_reg.origin,
		"basis": xf_reg.basis,
		"title": String(spec.get("title", root_name)),
		"prompt": String(spec.get("prompt", "Inspect Wayside Landmark")),
		"lore": String(spec.get("lore", "")),
	}
	spawned_entries.append(entry)
	return entry


func on_rebased(_delta: Vector3 = Vector3.ZERO) -> void:
	if stream == null:
		return
	for e: Dictionary in spawned_entries:
		var n := e.get("node") as Node3D
		if n != null and is_instance_valid(n):
			var rp: Vector3 = e["reg_pos"]
			n.transform = Transform3D(e["basis"] as Basis, stream.local(rp.x, rp.y, rp.z))


func populate_from_stream(p_stream: KratorWorldStream) -> int:
	stream = p_stream
	if stream != null and not stream.rebased.is_connected(on_rebased):
		stream.rebased.connect(on_rebased)
	if stream == null:
		return 0
	var idx: Dictionary = stream.index
	var reg_id := String(idx.get("region", ""))
	var placed := 0

	# 1. Explicit v3 `fixtures` array if present in index/plan
	for fx_v in idx.get("fixtures", []):
		if not (fx_v is Dictionary):
			continue
		var fx: Dictionary = fx_v
		var anc = fx.get("anchor", {})
		if not (anc is Dictionary) or not anc.has("x"):
			continue
		var rx := float(anc["x"])
		var rz := float(anc["z"])
		var ry := float(anc.get("y", stream.height_at(rx, rz)))
		if not is_finite(ry):
			continue
		var rname := resolve_wfix_root(fx, reg_id)
		if not place_setpiece(rname, Vector3(rx, ry, rz), float(fx.get("ry", 0.0))).is_empty():
			placed += 1

	# 2. Cultural road milestone & pass crest setpieces along primary trunk roads when no explicit v3 fixtures exist
	if placed == 0:
		var roads: Array = idx.get("roads", [])
		var pool: Array[String] = []
		var rlow := reg_id.to_lower()
		if rlow.contains("oidong") or rlow.contains("xanadu") or rlow.contains("pinnacle"):
			pool = [
				"Oidong_ZenGraniteTriadAndManiWall",
				"Oidong_CourierRelayStele",
				"SingingGjar_WindHarpPipes",
				"VeinCamp_CoppersaltTrough",
				"Longsong_QuietVaultStele",
				"Laitwal_VeinRegisterAndMoonglassLamp",
			]
		elif rlow.contains("rift") or rlow.contains("dalab"):
			pool = ["Dalab_FieldPromptSteleAndGodPost", "Dalab_RoadsideTollTrilithon", "Liz_CoilWayhaltAndHaulSledge"]
		elif rlow.contains("fell") or rlow.contains("kimr") or rlow.contains("blakhed"):
			pool = ["Fell_HighwayChokePicketBarricade", "Fell_KradzHiddenShaftWaymark", "Kimr_CausewayHawrogSkullPole"]
		else:
			pool = ["Jimjam_HanduBoundaryAndVeilGnomon", "FreeClans_NineClanBoundaryPillar", "Godsgate_FourTongueRimeShrine"]

		var r_idx := 0
		for rd_v in roads:
			if placed >= 12:
				break
			var pts: Array = (rd_v as Dictionary).get("pts", []) if rd_v is Dictionary else []
			if pts.size() < 6:
				continue
			var mid_i := pts.size() / 2
			var p_cur: Array = pts[mid_i]
			var p_nxt: Array = pts[mini(pts.size() - 1, mid_i + 1)]
			var dir2 := Vector2(float(p_nxt[0]) - float(p_cur[0]), float(p_nxt[1]) - float(p_cur[1]))
			if dir2.length_squared() < 1e-3:
				continue
			var fwd2 := dir2.normalized()
			var side2 := Vector2(-fwd2.y, fwd2.x) * 4.8
			var wx := float(p_cur[0]) + side2.x
			var wz := float(p_cur[1]) + side2.y
			var wy := stream.height_at(wx, wz)
			if not is_finite(wy):
				continue
			var pick_key: String = pool[r_idx % pool.size()]
			r_idx += 1
			if not place_setpiece(pick_key, Vector3(wx, wy, wz), atan2(-side2.x, -side2.y)).is_empty():
				placed += 1
	return placed


func find_nearest_interactable(local_or_world_pos: Vector3, max_dist: float = 4.2) -> Dictionary:
	var best := {}
	var best_d := max_dist
	for e: Dictionary in spawned_entries:
		var n := e.get("node") as Node3D
		if n == null or not is_instance_valid(n) or not n.visible:
			continue
		var np := n.global_position if n.is_inside_tree() else n.position
		var d := np.distance_to(local_or_world_pos)
		if d < best_d:
			best_d = d
			best = e
	return best


func trigger_interaction(entry: Dictionary, interact_hud: Node = null) -> Dictionary:
	if entry.is_empty():
		return {}
	var title := String(entry.get("title", "Wayside Landmark"))
	var lore := String(entry.get("lore", ""))
	if String(entry.get("root_name", "")) == "Oidong_CourierRelayStele" and entry.has("reg_pos"):
		var rp: Vector3 = entry["reg_pos"]
		var d_ls := rp.distance_to(Vector3(-154240.0, 2072.0, -25540.0)) / 1000.0
		lore = "Longsong Monastery: %.1f km along trunk road · %s" % [d_ls, lore]
	if interact_hud != null and interact_hud.has_method("show_toast"):
		interact_hud.call("show_toast", title, lore, 5.2)
	return {"title": title, "lore": lore}
