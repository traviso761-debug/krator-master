class_name MavsRefugeNomadCamp
extends Node3D
## Reconciled Full-Embodied Nomad & Aerial Flyer-Band Simulation (`Maab-Nda Khaan-Kamp` + `4` Clan Grounds + `10` Canopy Accessory Platforms):
##   - `20` Physical Band Berths (`>= 18` Pinnacle Rock War-Muster Benchmark!):
##       1. `6` Ground Clan-Moot Pads (`moot_ground`) along the South Cataract Trail (`3` Rooted + `3` Inter-Hub Caravans)
##       2. `4` Reconciled Forest-Floor Clan Grounds (`clan_ground`: Longcrawler, Threehorn, Raptor/Tiger, Mammoth — Rooted heavy-mount clans)
##       3. `10` Canopy Accessory-Platform Flyer-Band Camps (`canopy_flyer` on `layout.sat_plats`) paired with Main-Platform Cantilevered
##          Hangar/Roost Bays (`layout.roosts`), where `Quetzalcoatlus`, `Archaeopteryx`, `Nightwing Bat`, and `Giant Dragonfly` wings
##          glide in from the valley sky, perch on Hangar Bay lips, and pitch silk/hide camps on smaller accessory platforms (`6` Rooted + `4` Inter-Hub).
##   - Full Embodied Band Households (`20 × 4 = 80` nomads in `mr_sim_layer.gd`): conserved `0.00000` rations, 2-food camp meals,
##     `KratorSimCrowd` 3D character embodiment, market-stall barter walks, and `0` off-bed sleepers at night.
##   - `[U]` / `Shift+W` / HUD button toggles Confederacy War-Muster (`20/20` berths pitched simultaneously, exceeding Pinnacle Rock's `18`!).

const KBeast := preload("res://krator/kbeast.gd")

const MOOT_BAND_ROSTER: Array[Dictionary] = [
	{
		"id": "moot_sky_outriders",
		"name": "K'etsaal Valley Outriders",
		"archetype": "rooted",
		"home_hub": "mavs_refuge",
		"range_target": "Béesh Baatar Lowland Pastures",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-yurt-l",
		"tent_side": "tents:tn-cone-m",
		"beast": "br_draught_millipede",
		"tack": ["Slot_Tack_LongcrawlerPanniers"],
		"offer_good": "cured_hides",
		"want_good": "bone_spears",
		"envoy_title": "Outrider-Chieftain K'etsaal-Vaan",
	},
	{
		"id": "moot_girder_caravan",
		"name": "Girder Scrap-Iron Caravan",
		"archetype": "inter_hub",
		"home_hub": "girder_freeport",
		"range_target": "Gördar <-> Maabin Erepyuj Road",
		"faction_id": "girder_freeport",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-ridge-l",
		"tent_side": "tents:tn-ridge-s",
		"beast": "br_jungle_mammoth",
		"tack": ["Slot_Tack_TimberHaul"],
		"offer_good": "iron_scrap",
		"want_good": "raw_silk",
		"envoy_title": "Iron-Factor Brask of Gördar",
	},
	{
		"id": "moot_staghorn_foragers",
		"name": "Cataract Staghorn Forager Band",
		"archetype": "rooted",
		"home_hub": "mavs_refuge",
		"range_target": "East Cataract Spore Groves",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-cone-l",
		"tent_side": "tents:tn-cone-s",
		"beast": "br_staghorn_beetle",
		"tack": ["Slot_Tack_ChitinSaddle"],
		"offer_good": "glow_fungus",
		"want_good": "cordage",
		"envoy_title": "Forage-Speaker Istag-Tarr",
	},
	{
		"id": "moot_pinnacle_caravan",
		"name": "Pinnacle Rock Dry-Season Caravan",
		"archetype": "inter_hub",
		"home_hub": "pinnacle_rock",
		"range_target": "Tsé-Íí'áh <-> Maabin Erepyuj Circuit",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-yurt-l",
		"tent_side": "tents:tn-bell-s",
		"beast": "br_threehorn_tricorn",
		"tack": ["Slot_Tack_BatteringProw"],
		"offer_good": "roasted_meat",
		"want_good": "silk_cloth",
		"envoy_title": "Caravan-Master Tsé-Khaan",
	},
	{
		"id": "moot_gila_reed",
		"name": "Gila Marsh Salt & Fish Band",
		"archetype": "rooted",
		"home_hub": "mavs_refuge",
		"range_target": "Lower Béesh Reed Backwaters",
		"faction_id": "lizardmen_depths",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-marquee-m",
		"tent_side": "tents:tn-bell-s",
		"beast": "br_draught_millipede",
		"tack": ["Slot_Tack_LongcrawlerPanniers"],
		"offer_good": "dried_fish",
		"want_good": "prism_resin",
		"envoy_title": "Scale-Speaker Sszir of Gila",
	},
	{
		"id": "moot_iziz_factors",
		"name": "Iziz Canal-Republic Silk Factors",
		"archetype": "inter_hub",
		"home_hub": "iziz_republic",
		"range_target": "Talia-Ford <-> Mav's Coterie Route",
		"faction_id": "iziz_republic",
		"culture_pack": "izani",
		"tent_main": "tents:tn-bell-l",
		"tent_side": "tents:tn-bell-s",
		"beast": "br_jungle_mammoth",
		"tack": ["Slot_Tack_TimberHaul"],
		"offer_good": "grain",
		"want_good": "dyed_silk",
		"envoy_title": "Syndic-Envoy Tarek Valen",
	},
	{
		"id": "moot_yuni_survey",
		"name": "Shingkha Geomancer Field Train",
		"archetype": "inter_hub",
		"home_hub": "yuni_geomancers",
		"range_target": "Shingkha <-> Lease IV Conduit",
		"faction_id": "yuni_geomancers",
		"culture_pack": "geomancers",
		"tent_main": "tents:tn-black-l",
		"tent_side": "tents:tn-black-m",
		"beast": "br_draught_millipede",
		"tack": ["Slot_Tack_LongcrawlerPanniers"],
		"offer_good": "lamp_oil",
		"want_good": "silk_cloth",
		"envoy_title": "Survey-Adept Zuniga Korr",
	},
	{
		"id": "moot_shell_truce",
		"name": "Shell & Goto Truce-Parley Band",
		"archetype": "inter_hub",
		"home_hub": "shell_goto_tribes",
		"range_target": "Nusidi Borderland <-> Moot Parley",
		"faction_id": "shell_goto_tribes",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-cone-l",
		"tent_side": "tents:tn-cone-s",
		"beast": "br_hardshell_glyptodont",
		"tack": ["Slot_Tack_BreakerBarding"],
		"offer_good": "roasted_meat",
		"want_good": "cordage",
		"envoy_title": "Truce-Speaker Gorrakh-Shell",
	},
]

const CLAN_GROUND_BANDS: Array[Dictionary] = [
	{
		"id": "clan_longcrawler_freight",
		"name": "Lǫtł'oolar Longcrawler Freight Clan",
		"archetype": "rooted",
		"home_hub": "mavs_refuge",
		"range_target": "North Ironbark Bark-Forage Corridor",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"beast": "br_draught_millipede",
		"tack": ["Slot_Tack_LongcrawlerPanniers"],
		"offer_good": "prism_resin",
		"want_good": "leather_tack",
		"envoy_title": "Clan-Chief Lǫtł'oo-Vaan",
	},
	{
		"id": "clan_threehorn_kraal",
		"name": "Łiikhon Threehorn Siege-Herd Clan",
		"archetype": "rooted",
		"home_hub": "mavs_refuge",
		"range_target": "South Fern-Savanna Grazing Bench",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"beast": "br_threehorn_tricorn",
		"tack": ["Slot_Tack_BatteringProw"],
		"offer_good": "cured_hides",
		"want_good": "grain",
		"envoy_title": "Herd-Chieftain Łiikhon-Korr",
	},
	{
		"id": "clan_raptor_pack",
		"name": "Araptar & Taagar Hunting Pack Clan",
		"archetype": "rooted",
		"home_hub": "mavs_refuge",
		"range_target": "West Cataract Game Trails",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"beast": "br_ridge_raptor",
		"tack": ["Slot_Tack_ThreeClawWar"],
		"offer_good": "roasted_meat",
		"want_good": "bone_spears",
		"envoy_title": "Pack-Matron Arapt-Sii",
	},
	{
		"id": "clan_mammoth_haulers",
		"name": "Mamuł Timber-Hauler Clan",
		"archetype": "rooted",
		"home_hub": "mavs_refuge",
		"range_target": "East Floodplain Giant-Log Drift",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"beast": "br_jungle_mammoth",
		"tack": ["Slot_Tack_TimberHaul"],
		"offer_good": "grain",
		"want_good": "cordage",
		"envoy_title": "Tusk-Elder Mamuł-Daragh",
	},
]

const CANOPY_FLYER_ROSTER: Array[Dictionary] = [
	{
		"id": "flyer_quetzal_high_bough",
		"name": "K'etsaal High-Bough Quetzal Wing",
		"archetype": "rooted",
		"home_hub": "mavs_refuge",
		"range_target": "Upper Thermals & Emergent Crown Patrol",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-cone-m",
		"tent_side": "tents:tn-bell-s",
		"beast": "br_quetzalcoatlus",
		"tack": ["Slot_Tack_SkyScout"],
		"offer_good": "raw_silk",
		"want_good": "dried_fish",
		"envoy_title": "Wing-Captain K'etsaal-Naat",
	},
	{
		"id": "flyer_pinnacle_quetzal_envoy",
		"name": "Pinnacle Rock Upper-Mesa Quetzal Wing",
		"archetype": "inter_hub",
		"home_hub": "pinnacle_rock",
		"range_target": "Tsé-Íí'áh Mesa <-> Mav's Hangar Skyway",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-yurt-s",
		"tent_side": "tents:tn-cone-s",
		"beast": "br_quetzalcoatlus",
		"tack": ["Slot_Tack_MavParamount"],
		"offer_good": "bone_spears",
		"want_good": "dyed_silk",
		"envoy_title": "Mesa-Wing Envoy Tsé-Maab",
	},
	{
		"id": "flyer_wingclaw_talon",
		"name": "Bįtł'aa Cloud-Talon Wingclaw Band",
		"archetype": "rooted",
		"home_hub": "mavs_refuge",
		"range_target": "Canopy Ridge & Rookery Hunt Circuit",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-cone-m",
		"tent_side": "tents:tn-cone-s",
		"beast": "br_wingclaw_archaeopteryx",
		"tack": ["Slot_Tack_PinnacleLance"],
		"offer_good": "roasted_meat",
		"want_good": "leather_tack",
		"envoy_title": "Talon-Leader Bįtł'aa-Vesh",
	},
	{
		"id": "flyer_girder_roost_wing",
		"name": "Gördar Sky-Roost Salvage Wing",
		"archetype": "inter_hub",
		"home_hub": "girder_freeport",
		"range_target": "Gördar F30 Roosts <-> Mav's Refuge",
		"faction_id": "girder_freeport",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-ridge-s",
		"tent_side": "tents:tn-cone-s",
		"beast": "br_wingclaw_archaeopteryx",
		"tack": ["Slot_Tack_PinnacleLance"],
		"offer_good": "iron_scrap",
		"want_good": "silk_cloth",
		"envoy_title": "Sky-Rigger Tolme of Gördar",
	},
	{
		"id": "flyer_nightwing_eclipse",
		"name": "Naatbį Eclipse Nightwing Squadron",
		"archetype": "rooted",
		"home_hub": "mavs_refuge",
		"range_target": "Sub-Canopy Hollow & Dusk Moth Sweep",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-black-m",
		"tent_side": "tents:tn-cone-s",
		"beast": "br_nightwing_bat",
		"tack": ["Slot_Tack_CaveHarness"],
		"offer_good": "glow_fungus",
		"want_good": "lamp_oil",
		"envoy_title": "Night-Wing Speaker Naatbį-Khaa",
	},
	{
		"id": "flyer_dragonfly_skimmers",
		"name": "Béesh-Cataract Dragonfly Skimmer Wing",
		"archetype": "rooted",
		"home_hub": "mavs_refuge",
		"range_target": "Béesh Baatar Mist-Chute Patrol",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-bell-m",
		"tent_side": "tents:tn-bell-s",
		"beast": "br_giant_dragonfly",
		"tack": ["Slot_Tack_ReedSkimmer"],
		"offer_good": "dried_fish",
		"want_good": "cordage",
		"envoy_title": "Skimmer-Captain Daragh-Béesh",
	},
	{
		"id": "flyer_coterie_izani_wing",
		"name": "Coterie Quetzal-Izani Courier Flight",
		"archetype": "rooted",
		"home_hub": "mavs_refuge",
		"range_target": "Coterie Orchards <-> High Canopy Courier",
		"faction_id": "iziz_republic",
		"culture_pack": "izani",
		"tent_main": "tents:tn-bell-m",
		"tent_side": "tents:tn-bell-s",
		"beast": "br_quetzalcoatlus",
		"tack": ["Slot_Tack_SkyScout"],
		"offer_good": "dyed_silk",
		"want_good": "grain",
		"envoy_title": "Sky-Courier Tz'unun-K'in",
	},
	{
		"id": "flyer_pinnacle_nightwing",
		"name": "Pinnacle Crag Nightwing Dispatch Wing",
		"archetype": "inter_hub",
		"home_hub": "pinnacle_rock",
		"range_target": "Pinnacle Crag Caves <-> Mav's Rookery",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-black-m",
		"tent_side": "tents:tn-cone-s",
		"beast": "br_nightwing_bat",
		"tack": ["Slot_Tack_CaveHarness"],
		"offer_good": "cured_hides",
		"want_good": "fungus_ale",
		"envoy_title": "Crag-Courier Naat-Tsé",
	},
	{
		"id": "flyer_silk_bough_darts",
		"name": "Ispaadar-Bough Canopy Dart Wing",
		"archetype": "rooted",
		"home_hub": "mavs_refuge",
		"range_target": "Silk Loft Outer Bough Escort",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-cone-m",
		"tent_side": "tents:tn-cone-s",
		"beast": "br_wingclaw_archaeopteryx",
		"tack": ["Slot_Tack_PinnacleLance"],
		"offer_good": "silk_cloth",
		"want_good": "roasted_meat",
		"envoy_title": "Dart-Leader Ispaadar-Tł'aa",
	},
	{
		"id": "flyer_talia_dragonfly",
		"name": "Talia-Ford Border Dragonfly Outriders",
		"archetype": "inter_hub",
		"home_hub": "girder_freeport",
		"range_target": "Talia-Ford <-> Gördar <-> Mav's Refuge",
		"faction_id": "girder_freeport",
		"culture_pack": "izani",
		"tent_main": "tents:tn-bell-m",
		"tent_side": "tents:tn-cone-s",
		"beast": "br_giant_dragonfly",
		"tack": ["Slot_Tack_ReedSkimmer"],
		"offer_good": "prism_resin",
		"want_good": "lamp_oil",
		"envoy_title": "Ford-Scout Ah-Balam",
	},
]

var layout: MavsRefugeLayout = null
var arch: MavsRefugeArchBuilder = null
var mat_lib: MavsRefugeMaterials = null
var interiors: MavsRefugeInteriors = null
var fauna_stations: MavsRefugeFaunaStations = null
var sim_layer: MavsRefugeSimLayer = null
var party_mode: MavsRefugePartyMode = null

var camp_center := Vector3.ZERO
var envoy_pavilion_pos := Vector3.ZERO
var slots: Array[Dictionary] = []
var war_muster_active: bool = false
var _next_moot_roster_idx: int = 6

var stats: Dictionary = {
	"total_berths": 0,
	"bands_pitched": 0,
	"rooted_pitched": 0,
	"inter_hub_pitched": 0,
	"flyer_bands_pitched": 0,
	"ground_bands_pitched": 0,
	"trades_completed": 0,
	"treaties_signed": 0,
	"feasts_hosted": 0,
	"tolls_collected_t": 0.0,
}

var ui_layer: CanvasLayer = null
var ui_panel: PanelContainer = null
var _btn_war_muster: Button = null
var _ui_rows_box: VBoxContainer = null
var _ui_header_lbl: Label = null
var _ui_status_lbl: Label = null
var _ui_refresh_acc: float = 0.0


func _exit_tree() -> void:
	slots.clear()


func setup_all(
	p_layout: MavsRefugeLayout,
	p_mats: MavsRefugeMaterials,
	p_interiors: MavsRefugeInteriors,
	p_fauna: MavsRefugeFaunaStations,
	p_sim: MavsRefugeSimLayer,
	p_party: MavsRefugePartyMode,
	suppressed_ui: bool = false,
	p_arch: MavsRefugeArchBuilder = null
) -> void:
	layout = p_layout
	arch = p_arch
	mat_lib = p_mats
	interiors = p_interiors
	fauna_stations = p_fauna
	sim_layer = p_sim
	party_mode = p_party

	var nc: Dictionary = layout.nomad_campground
	if nc.is_empty():
		return
	camp_center = nc["pos"] as Vector3
	envoy_pavilion_pos = nc["envoy_pos"] as Vector3

	_build_permanent_moot_precinct(nc)
	_build_all_twenty_band_berths(nc)
	if not suppressed_ui:
		_build_diplomacy_ui()
	_sync_stats()


func _market_dest_for(pos: Vector3, is_canopy: bool) -> Vector3:
	if interiors != null and not interiors.market_stalls.is_empty():
		var idx: int = absi(int(roundf(pos.x * 3.0 + pos.z * 7.0))) % interiors.market_stalls.size()
		return (interiors.market_stalls[idx]["pos"] as Vector3) + Vector3(1.2, 0.0, 1.2)
	if is_canopy and layout != null and not layout.crown_plat.is_empty():
		return Vector3(float(layout.crown_plat["x"]) + 24.0, float(layout.crown_plat["y"]), float(layout.crown_plat["z"]))
	return envoy_pavilion_pos + Vector3(2.5, 0.0, 2.5)


func _build_permanent_moot_precinct(nc: Dictionary) -> void:
	var perm_grp := Node3D.new()
	perm_grp.name = "MootCouncilGrounds"
	add_child(perm_grp)

	var br_city := KratorMultikitCity.new("res://data/kits", "beast-riders")
	var ep: Vector3 = envoy_pavilion_pos
	var br_lots: Array = [
		{"id": "moot_envoy_hall", "key": "beast-riders:br_tent_council", "v": 0, "x": ep.x, "y": ep.y, "z": ep.z, "ry": atan2(camp_center.x - ep.x, camp_center.z - ep.z)},
		{"id": "moot_broker_tent", "key": "beast-riders:br_tent_trader", "v": 0, "x": ep.x + 12.5, "y": layout.terrain_h(ep.x + 12.5, ep.z - 2.0), "z": ep.z - 2.0, "ry": atan2(camp_center.x - (ep.x + 12.5), camp_center.z - (ep.z - 2.0))},
	]
	var envoy_node: Node3D = br_city.build_plan({"lots": br_lots})
	envoy_node.name = "ConfederacyEnvoyPavilion"
	perm_grp.add_child(envoy_node)
	if envoy_node.has_meta("door_rig"):
		var edr: Dictionary = envoy_node.get_meta("door_rig") as Dictionary
		if edr.get("root") != null:
			(edr["root"] as Node3D).visible = false
		KratorKitDoors.clear_rig(edr)
	MavsRefugeArchBuilder._build_kit_lot_colliders(br_city, br_lots, envoy_node)

	var stone_st := SurfaceTool.new(); stone_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood_st := SurfaceTool.new();  wood_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rope_st := SurfaceTool.new();  rope_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for si: int in range(14):
		var sa: float = float(si) / 14.0 * TAU
		var sp := camp_center + Vector3(cos(sa) * 2.35, 0.22, sin(sa) * 2.35)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(stone_st, sp, Vector3(-sin(sa), 0.0, cos(sa)), Vector3(cos(sa), 0.0, sin(sa)), 0.95, 0.44, 0.58)

	for bi: int in range(9):
		var ba: float = float(bi) / 9.0 * TAU + 0.18
		var bp := camp_center + Vector3(cos(ba) * 5.6, 0.28, sin(ba) * 5.6)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(wood_st, bp, Vector3(-sin(ba), 0.0, cos(ba)), Vector3(cos(ba), 0.0, sin(ba)), 2.4, 0.42, 0.54)

	var hitch_c := camp_center + Vector3(13.5, 0.0, -10.5)
	hitch_c.y = layout.terrain_h(hitch_c.x, hitch_c.z)
	for hx_o: float in [-3.4, 0.0, 3.4]:
		MavsRefugeTerrainTrees._add_oriented_box_mesh(wood_st, hitch_c + Vector3(hx_o, 0.65, 0.0), Vector3.UP, Vector3.RIGHT, 1.3, 0.18, 0.18)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(wood_st, hitch_c + Vector3(0.0, 1.15, 0.0), Vector3.RIGHT, Vector3.BACK, 7.2, 0.14, 0.14)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(stone_st, hitch_c + Vector3(0.0, 0.28, 1.8), Vector3.RIGHT, Vector3.BACK, 3.8, 0.52, 0.95)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, hitch_c + Vector3(-1.8, 1.15, 0.2), Vector3.UP, Vector3.RIGHT, 0.85, 0.06, 0.06)

	MavsRefugeArchBuilder._commit_st(perm_grp, "MootHearthStones", stone_st, mat_lib.get_mat("sandstone_hearth"), 1)
	MavsRefugeArchBuilder._commit_st(perm_grp, "MootCouncilLogs", wood_st, mat_lib.get_mat("timber_dark"), 1)
	MavsRefugeArchBuilder._commit_st(perm_grp, "MootHitchRopes", rope_st, mat_lib.get_mat("rope"), 1, false)

	var emb_m := CylinderMesh.new(); emb_m.top_radius = 0.75; emb_m.bottom_radius = 1.65; emb_m.height = 0.48
	var emb_mi := MeshInstance3D.new(); emb_mi.mesh = emb_m; emb_mi.position = camp_center + Vector3(0.0, 0.20, 0.0)
	var emb_mat := StandardMaterial3D.new()
	emb_mat.albedo_color = Color(0.95, 0.36, 0.08)
	emb_mat.emission_enabled = true
	emb_mat.emission = Color(1.0, 0.46, 0.12)
	emb_mat.emission_energy_multiplier = 2.2
	emb_mi.material_override = emb_mat
	perm_grp.add_child(emb_mi)

	var fire_l := OmniLight3D.new()
	fire_l.position = camp_center + Vector3(0.0, 1.85, 0.0)
	fire_l.light_color = Color(1.0, 0.66, 0.26)
	fire_l.light_energy = 1.85
	fire_l.omni_range = 28.0
	fire_l.shadow_enabled = false
	perm_grp.add_child(fire_l)

	MavsRefugeArchBuilder._spawn_tlaai_totem_post(
		perm_grp, mat_lib,
		Vector3(camp_center.x, camp_center.y, camp_center.z - 7.8),
		str(nc.get("tlaai", "Maab-Nda Khaan-Kamp")),
		"quetzal"
	)


func _make_camp_brazier(parent: Node3D, pos: Vector3) -> Node3D:
	var br_n := Node3D.new()
	br_n.name = "CampBrazier"
	br_n.position = pos
	parent.add_child(br_n)

	var bowl := CylinderMesh.new()
	bowl.top_radius = 0.68
	bowl.bottom_radius = 0.52
	bowl.height = 0.34
	var bowl_mi := MeshInstance3D.new()
	bowl_mi.mesh = bowl
	bowl_mi.position = Vector3(0.0, 0.17, 0.0)
	bowl_mi.material_override = mat_lib.get_mat("sandstone_hearth")
	br_n.add_child(bowl_mi)

	var coal := CylinderMesh.new()
	coal.top_radius = 0.46
	coal.bottom_radius = 0.56
	coal.height = 0.18
	var coal_mi := MeshInstance3D.new()
	coal_mi.mesh = coal
	coal_mi.position = Vector3(0.0, 0.32, 0.0)
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.96, 0.38, 0.08)
	cmat.emission_enabled = true
	cmat.emission = Color(1.0, 0.48, 0.14)
	cmat.emission_energy_multiplier = 2.1
	coal_mi.material_override = cmat
	br_n.add_child(coal_mi)
	return br_n


static func _attach_flyer_rider_fig(broot: Node3D, beast_sp: String, cult_pack: String, seed_i: int) -> Node3D:
	if broot == null:
		return null
	if DisplayServer.get_name() == "headless" or not KratorSimCrowd.has_character_pieces():
		var stub := Node3D.new()
		stub.name = "FlyerMountedRider"
		broot.add_child(stub)
		return stub
	var cult_id: String = cult_pack if cult_pack in ["beast_riders", "izani", "geomancers", "yuni"] else "beast_riders"
	var fig: KCharFigure = KratorPlayerAvatar.spawn_figure_from_preset({
		"culture": cult_id,
		"gender": "female" if seed_i % 2 == 1 else "male",
		"seed": 4100 + seed_i * 37,
		"idle_clip": "sit",
	}, false, false)
	if fig == null:
		return null
	fig.name = "FlyerMountedRider"
	fig.cloth = false
	var sy: float = 1.68
	var sz: float = -0.18
	if beast_sp == "br_wingclaw_archaeopteryx":
		sy = 1.72
		sz = -0.10
	elif beast_sp == "br_nightwing_bat":
		sy = 1.15
		sz = 0.05
	elif beast_sp == "br_giant_dragonfly":
		sy = 1.12
		sz = 0.15
	fig.position = Vector3(0.0, sy - 0.48, sz)
	fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
	broot.add_child(fig)
	if fig.player != null and fig.player.has_animation("sit"):
		fig.play("sit")
	fig.seat_legs("sit")
	fig._process(0.1)
	return fig


func _build_all_twenty_band_berths(nc: Dictionary) -> void:
	slots.clear()
	var tent_city := KratorMultikitCity.new("res://data/kits", "tents")

	# -----------------------------------------------------------------------
	# Tier 1: `6` Ground Moot Pads (`0..5` — mix of Rooted & Inter-Hub bands)
	# -----------------------------------------------------------------------
	var pads: Array = nc.get("pads", [])
	for i: int in range(pads.size()):
		var pd: Dictionary = pads[i]
		var p_pos: Vector3 = pd["pos"]
		var p_yaw: float = float(pd["yaw"])
		var mount_p: Vector3 = pd["tether"]
		var app_poly: PackedVector2Array = pd["approach"]
		var app_cum := PackedFloat32Array([0.0])
		var app_len: float = 0.0
		for k: int in range(1, app_poly.size()):
			app_len += app_poly[k].distance_to(app_poly[k - 1])
			app_cum.append(app_len)

		var bspec: Dictionary = MOOT_BAND_ROSTER[i % MOOT_BAND_ROSTER.size()].duplicate(true)
		bspec["berth_kind"] = "moot_ground"
		var sroot := Node3D.new()
		sroot.name = "NomadMootPad_%d" % i
		add_child(sroot)

		var th := Node3D.new(); th.name = "PitchedTents"; sroot.add_child(th)
		var brazier_g: Node3D = _make_camp_brazier(th, p_pos + Vector3(sin(p_yaw) * 3.4, 0.02, cos(p_yaw) * 3.4))
		var ch := Node3D.new(); ch.name = "PadCargoStack"
		ch.position = p_pos + Vector3(cos(p_yaw) * 4.4 + sin(p_yaw) * 2.0, 0.02, -sin(p_yaw) * 4.4 + cos(p_yaw) * 2.0)
		ch.rotation.y = p_yaw
		sroot.add_child(ch)

		var frec: Dictionary = fauna_stations.spawn_convoy_beast(str(bspec["beast"]), bspec["tack"] as Array) if fauna_stations != null else {}
		var broot: Node3D = frec.get("root", null) as Node3D
		if broot != null:
			sroot.add_child(broot)

		# Peacetime start: 4 pitched, 1 arriving along trail, 1 away on inter-hub circuit
		var init_st: String = "pitched" if i < 4 else ("arriving" if i == 4 else "away")
		var init_pr: float = 1.0 if i < 4 else (0.55 if i == 4 else 0.0)
		var mkt_p: Vector3 = _market_dest_for(p_pos, false)

		var sd := {
			"pad_idx": slots.size(),
			"berth_kind": "moot_ground",
			"berth_label": "Moot Pad #%d" % (i + 1),
			"pad_pos": p_pos,
			"pad_yaw": p_yaw,
			"mount_tether_pos": mount_p,
			"approach_poly": app_poly,
			"approach_cum": app_cum,
			"approach_len": maxf(1.0, app_len),
			"approach_pad": app_cum[-2],
			"band": bspec,
			"state": init_st,
			"progress": init_pr,
			"stay_min_left": 240.0 + float(i) * 40.0,
			"away_min_left": 95.0,
			"trade_cd_min": 32.0 + float(i) * 10.0,
			"offer_stock_kg": 38.0,
			"slot_root": sroot,
			"tent_holder": th,
			"brazier_node": brazier_g,
			"main_tent_node": null,
			"side_tent_node": null,
			"cargo_holder": ch,
			"external_tent_node": null,
			"tent_city": tent_city,
			"beast_recs": [frec] if not frec.is_empty() else [],
			"beast_roots": [broot] if broot != null else [],
			"rider_nodes": [],
			"envoy_npc_idx": -1,
		}
		slots.append(sd)
		_rebuild_slot_tents_and_cargo(sd)
		if sim_layer != null:
			sim_layer.register_nomad_band_unit(int(sd["pad_idx"]), bspec, p_pos, p_yaw, mount_p, mkt_p, init_st == "pitched")

	# -----------------------------------------------------------------------
	# Tier 2: `4` Reconciled Forest-Floor Clan Grounds (`6..9` — Rooted heavy-mount clans)
	# -----------------------------------------------------------------------
	for ci: int in range(mini(4, layout.clan_camps.size())):
		var cmp: Dictionary = layout.clan_camps[ci]
		var cp_pos: Vector3 = cmp["pos"]
		var cp_yaw: float = atan2(-cp_pos.x, -cp_pos.z)
		var out_dir: Vector2 = Vector2(cp_pos.x, cp_pos.z).normalized()
		var app_c := PackedVector2Array([
			Vector2(cp_pos.x, cp_pos.z) + out_dir * 260.0,
			Vector2(cp_pos.x, cp_pos.z) + out_dir * 125.0,
			Vector2(cp_pos.x, cp_pos.z) + out_dir * 16.0,
		])
		var cum_c := PackedFloat32Array([0.0, app_c[0].distance_to(app_c[1]), app_c[0].distance_to(app_c[1]) + app_c[1].distance_to(app_c[2])])
		var bspec_c: Dictionary = CLAN_GROUND_BANDS[ci % CLAN_GROUND_BANDS.size()].duplicate(true)
		bspec_c["berth_kind"] = "clan_ground"

		var sroot_c := Node3D.new()
		sroot_c.name = "ClanGroundBand_%d" % ci
		add_child(sroot_c)
		var ch_c := Node3D.new(); ch_c.name = "ClanCargoStack"
		ch_c.position = Vector3(cp_pos.x - 3.6, layout.terrain_h(cp_pos.x - 3.6, cp_pos.z + 3.2) + 0.02, cp_pos.z + 3.2)
		sroot_c.add_child(ch_c)

		var b_recs_c: Array = []
		var b_roots_c: Array = []
		for bi_c: int in range(2):
			var fr_c: Dictionary = fauna_stations.spawn_convoy_beast(str(bspec_c["beast"]), bspec_c["tack"] as Array) if fauna_stations != null else {}
			var br_c: Node3D = fr_c.get("root", null) as Node3D
			if br_c != null:
				sroot_c.add_child(br_c)
				b_recs_c.append(fr_c)
				b_roots_c.append(br_c)

		var ext_tent: Node3D = arch.clan_camp_tent_nodes[ci] if (arch != null and ci < arch.clan_camp_tent_nodes.size()) else null
		var init_st_c: String = "pitched" if ci < 3 else "arriving"
		var init_pr_c: float = 1.0 if ci < 3 else 0.62
		var mount_p_c := Vector3(cp_pos.x + 12.0, layout.terrain_h(cp_pos.x + 12.0, cp_pos.z - 8.0), cp_pos.z - 8.0)
		var mkt_p_c: Vector3 = _market_dest_for(cp_pos, false)

		var sd_c := {
			"pad_idx": slots.size(),
			"berth_kind": "clan_ground",
			"berth_label": str(cmp["name"]),
			"pad_pos": cp_pos,
			"pad_yaw": cp_yaw,
			"mount_tether_pos": mount_p_c,
			"approach_poly": app_c,
			"approach_cum": cum_c,
			"approach_len": maxf(1.0, cum_c[cum_c.size() - 1]),
			"band": bspec_c,
			"state": init_st_c,
			"progress": init_pr_c,
			"stay_min_left": 310.0 + float(ci) * 45.0,
			"away_min_left": 85.0,
			"trade_cd_min": 42.0 + float(ci) * 11.0,
			"offer_stock_kg": 44.0,
			"slot_root": sroot_c,
			"tent_holder": null,
			"brazier_node": null,
			"main_tent_node": null,
			"side_tent_node": null,
			"cargo_holder": ch_c,
			"external_tent_node": ext_tent,
			"tent_city": tent_city,
			"beast_recs": b_recs_c,
			"beast_roots": b_roots_c,
			"rider_nodes": [],
			"envoy_npc_idx": -1,
		}
		slots.append(sd_c)
		_rebuild_slot_tents_and_cargo(sd_c)
		if sim_layer != null:
			interiors.places.block(mount_p_c + Vector3(0.0, 0.0, -6.4).rotated(Vector3.UP, cp_yaw), cp_yaw, interiors.places.MOUNT)          # (its second beast)
			sim_layer.register_nomad_band_unit(int(sd_c["pad_idx"]), bspec_c, cp_pos + Vector3(8.0, 0.0, 6.0), cp_yaw, mount_p_c, mkt_p_c, init_st_c == "pitched")

	# -----------------------------------------------------------------------
	# Tier 3: `10` Canopy Accessory-Platform Flyer-Band Camps (`10..19` — Hangar Landing + Sat-Platform Camp!)
	# -----------------------------------------------------------------------
	for fi: int in range(layout.flyer_camp_berths.size()):
		var fb: Dictionary = layout.flyer_camp_berths[fi]
		var f_pos: Vector3 = fb["pos"]
		var f_yaw: float = float(fb["yaw"])
		var bay_pos: Vector3 = fb["hangar_bay_pos"]
		var lip_pos: Vector3 = fb["hangar_lip_pos"]
		var out_v: Vector3 = fb["hangar_out_v"]

		var bspec_f: Dictionary = CANOPY_FLYER_ROSTER[fi % CANOPY_FLYER_ROSTER.size()].duplicate(true)
		bspec_f["berth_kind"] = "canopy_flyer"

		var sroot_f := Node3D.new()
		sroot_f.name = "CanopyFlyerCamp_%d" % fi
		add_child(sroot_f)

		var th_f := Node3D.new(); th_f.name = "FlyerCampTents"; sroot_f.add_child(th_f)
		var brazier_f: Node3D = _make_camp_brazier(th_f, f_pos + Vector3(sin(f_yaw) * 3.1, 0.02, cos(f_yaw) * 3.1))

		var ch_f := Node3D.new(); ch_f.name = "FlyerCargoStack"
		ch_f.position = f_pos + Vector3(cos(f_yaw) * 2.9 + sin(f_yaw) * 1.4, 0.04, -sin(f_yaw) * 2.9 + cos(f_yaw) * 1.4)
		ch_f.rotation.y = f_yaw
		sroot_f.add_child(ch_f)

		var f_recs: Array = []
		var f_roots: Array = []
		var f_riders: Array = []
		for mi_f: int in range(2):
			var fr_f: Dictionary = fauna_stations.spawn_convoy_beast(str(bspec_f["beast"]), bspec_f["tack"] as Array) if fauna_stations != null else {}
			var br_f: Node3D = fr_f.get("root", null) as Node3D
			if br_f != null:
				sroot_f.add_child(br_f)
				f_recs.append(fr_f)
				f_roots.append(br_f)
				var r_fig: Node3D = _attach_flyer_rider_fig(br_f, str(bspec_f["beast"]), str(bspec_f.get("culture_pack", "beast_riders")), fi * 2 + mi_f)
				if r_fig != null:
					f_riders.append(r_fig)

		# Peacetime start: 4 pitched, 1 actively claiming & pitching camp, 2 gliding into Hangar Bays (one on final approach!), 3 away on skyway!
		var init_st_f: String = "pitched" if fi < 4 else ("claiming_setup" if fi == 4 else ("arriving" if fi < 7 else "away"))
		var init_pr_f: float = 1.0 if fi < 4 else (0.35 if fi == 4 else (0.86 if fi == 5 else (0.52 if fi == 6 else 0.0)))
		var sky_entry: Vector3 = lip_pos + out_v * 520.0 + Vector3((float(fi % 3) - 1.0) * 65.0, 56.0 + float(fi % 4) * 14.0, 0.0)
		var mkt_p_f: Vector3 = _market_dest_for(f_pos, true)

		var sd_f := {
			"pad_idx": slots.size(),
			"berth_kind": "canopy_flyer",
			"berth_label": "%s (Accessory Deck + Hangar #%d)" % [str(fb["sat_plat_name"]), int(fb["hangar_roost_id"])],
			"sat_plat_id": int(fb["sat_plat_id"]),
			"pad_pos": f_pos,
			"pad_yaw": f_yaw,
			"mount_tether_pos": bay_pos,
			"hangar_bay_pos": bay_pos,
			"hangar_lip_pos": lip_pos,
			"hangar_out_v": out_v,
			"perch_pos": fb["perch_pos"],
			"sky_entry_pos": sky_entry,
			"approach_len": sky_entry.distance_to(lip_pos),
			"band": bspec_f,
			"state": init_st_f,
			"progress": init_pr_f,
			"stay_min_left": 220.0 + float(fi) * 32.0,
			"away_min_left": 90.0 + float(fi) * 18.0,
			"trade_cd_min": 36.0 + float(fi) * 9.0,
			"offer_stock_kg": 30.0,
			"slot_root": sroot_f,
			"tent_holder": th_f,
			"brazier_node": brazier_f,
			"main_tent_node": null,
			"side_tent_node": null,
			"cargo_holder": ch_f,
			"external_tent_node": null,
			"tent_city": tent_city,
			"beast_recs": f_recs,
			"beast_roots": f_roots,
			"rider_nodes": f_riders,
			"envoy_npc_idx": -1,
		}
		slots.append(sd_f)
		_rebuild_slot_tents_and_cargo(sd_f)
		if sim_layer != null:
			var on_ground_init: bool = init_st_f in ["pitched", "claiming_setup"]
			sim_layer.register_nomad_band_unit(int(sd_f["pad_idx"]), bspec_f, f_pos, f_yaw, bay_pos, mkt_p_f, on_ground_init)
			if init_st_f == "claiming_setup":
				sim_layer.set_nomad_band_stage_override(int(sd_f["pad_idx"]), bay_pos, f_pos, f_yaw, "CLAIM")

	# Bind the 5 Moot Envoy named NPCs in `sim_layer.named_npcs`
	if sim_layer != null:
		for ni: int in range(sim_layer.named_npcs.size()):
			var nd: Dictionary = sim_layer.named_npcs[ni]
			if str(nd.get("id", "")).begins_with("named_nomad_envoy_"):
				var pidx: int = int(str(nd["id"]).trim_prefix("named_nomad_envoy_"))
				if pidx >= 0 and pidx < slots.size():
					slots[pidx]["envoy_npc_idx"] = ni
		_update_band_positions_and_poses(0.0)


func _sync_slot_visibility(slot_d: Dictionary) -> void:
	var st_s: String = str(slot_d["state"])
	var u: float = clampf(float(slot_d.get("progress", 0.0)), 0.0, 1.0)
	var camp_active: bool = st_s in ["claiming_setup", "pitched", "striking_boarding"]
	var is_away: bool = (st_s == "away")

	var show_brazier: bool = (st_s == "pitched") or (st_s == "claiming_setup" and u >= 0.20) or (st_s == "striking_boarding" and u < 0.85)
	var show_main_t: bool = (st_s == "pitched") or (st_s == "claiming_setup" and u >= 0.50) or (st_s == "striking_boarding" and u < 0.72)
	var show_side_t: bool = (st_s == "pitched") or (st_s == "claiming_setup" and u >= 0.78) or (st_s == "striking_boarding" and u < 0.48)
	var show_cargo: bool = (st_s == "pitched") or (st_s == "claiming_setup" and u >= 0.92) or (st_s == "striking_boarding" and u < 0.22)

	var th: Node3D = slot_d.get("tent_holder") as Node3D
	if th != null:
		th.visible = camp_active
		th.process_mode = Node.PROCESS_MODE_INHERIT if camp_active else Node.PROCESS_MODE_DISABLED
	var br_n: Node3D = slot_d.get("brazier_node") as Node3D
	if br_n != null and is_instance_valid(br_n):
		br_n.visible = show_brazier
	var mt_n: Node3D = slot_d.get("main_tent_node") as Node3D
	if mt_n != null and is_instance_valid(mt_n):
		mt_n.visible = show_main_t
		mt_n.process_mode = Node.PROCESS_MODE_INHERIT if show_main_t else Node.PROCESS_MODE_DISABLED
	var st_n: Node3D = slot_d.get("side_tent_node") as Node3D
	if st_n != null and is_instance_valid(st_n):
		st_n.visible = show_side_t
		st_n.process_mode = Node.PROCESS_MODE_INHERIT if show_side_t else Node.PROCESS_MODE_DISABLED

	var ext_t: Node3D = slot_d.get("external_tent_node") as Node3D
	if ext_t != null and is_instance_valid(ext_t):
		ext_t.visible = show_main_t
		ext_t.process_mode = Node.PROCESS_MODE_INHERIT if show_main_t else Node.PROCESS_MODE_DISABLED
	var ch: Node3D = slot_d.get("cargo_holder") as Node3D
	if ch != null:
		ch.visible = show_cargo

	var rider_mounted: bool = (st_s in ["arriving", "departing"]) or (st_s == "striking_boarding" and u >= 0.90)
	for rn_v: Variant in (slot_d.get("rider_nodes", []) as Array):
		var rn: Node3D = rn_v as Node3D
		if rn != null and is_instance_valid(rn):
			rn.visible = rider_mounted and (not is_away)

	for br_v: Variant in (slot_d.get("beast_roots", []) as Array):
		var br: Node3D = br_v as Node3D
		if br != null and is_instance_valid(br):
			br.visible = not is_away


func _rebuild_slot_tents_and_cargo(slot_d: Dictionary) -> void:
	var b: Dictionary = slot_d["band"]
	var p_pos: Vector3 = slot_d["pad_pos"]
	var p_yaw: float = float(slot_d["pad_yaw"])
	var bkind: String = str(slot_d["berth_kind"])
	var t_city: KratorMultikitCity = slot_d["tent_city"]

	var th: Node3D = slot_d.get("tent_holder") as Node3D
	if th != null:
		for ch_n: Node in th.get_children():
			if ch_n.name != "CampBrazier":
				ch_n.free()
		var right_v := Vector3(cos(p_yaw), 0.0, -sin(p_yaw))
		var back_v := Vector3(-sin(p_yaw), 0.0, -cos(p_yaw))
		var side_dist: float = 3.6 if bkind == "canopy_flyer" else 5.8
		var side_p: Vector3 = p_pos - right_v * side_dist + back_v * (0.9 if bkind == "canopy_flyer" else 1.5)
		side_p.y = p_pos.y if bkind == "canopy_flyer" else layout.terrain_h(side_p.x, side_p.z)

		var main_lots: Array = [
			{"id": "pad_main", "key": str(b.get("tent_main", "tents:tn-cone-m")), "v": 0, "x": p_pos.x, "y": p_pos.y, "z": p_pos.z, "ry": p_yaw},
		]
		var built_main: Node3D = t_city.build_plan({"lots": main_lots})
		built_main.name = "MainTent"
		th.add_child(built_main)
		MavsRefugeArchBuilder._build_kit_lot_colliders(t_city, main_lots, built_main)
		slot_d["main_tent_node"] = built_main

		var side_lots: Array = [
			{"id": "pad_side", "key": str(b.get("tent_side", "tents:tn-cone-s")), "v": 0, "x": side_p.x, "y": side_p.y, "z": side_p.z, "ry": p_yaw + 0.35},
		]
		var built_side: Node3D = t_city.build_plan({"lots": side_lots})
		built_side.name = "SideTent"
		th.add_child(built_side)
		MavsRefugeArchBuilder._build_kit_lot_colliders(t_city, side_lots, built_side)
		slot_d["side_tent_node"] = built_side

	var ch_c: Node3D = slot_d["cargo_holder"]
	for cc: Node in ch_c.get_children():
		cc.free()
	var offer_kg: float = float(slot_d.get("offer_stock_kg", 0.0))
	if sim_layer != null and sim_layer.item_catalog != null and offer_kg >= 2.0:
		var vis_g: String = sim_layer._vis_good(str(b["offer_good"]))
		var c_node: Node3D = sim_layer.item_catalog.instantiate_cargo(vis_g, minf(offer_kg, 36.0), str(b["culture_pack"]), {
			"bed": Vector2(1.4, 1.1) if bkind == "canopy_flyer" else Vector2(1.8, 1.4),
			"height": 0.85 if bkind == "canopy_flyer" else 1.1,
			"packed": true,
		})
		if c_node != null:
			ch_c.add_child(c_node)

	_sync_slot_visibility(slot_d)


func _is_on_ground_state(st: String) -> bool:
	return st in ["claiming_setup", "pitched", "striking_boarding"]


func _set_slot_state(slot_d: Dictionary, new_state: String) -> void:
	var prev_st: String = str(slot_d["state"])
	slot_d["state"] = new_state
	_sync_slot_visibility(slot_d)
	var prev_on: bool = _is_on_ground_state(prev_st)
	var new_on: bool = _is_on_ground_state(new_state)
	if sim_layer != null:
		if prev_on != new_on:
			sim_layer.set_nomad_band_pitched(
				int(slot_d["pad_idx"]),
				new_on,
				slot_d["band"] as Dictionary
			)
		var landing_p: Vector3 = slot_d.get("hangar_bay_pos", slot_d["mount_tether_pos"]) as Vector3
		var pad_p: Vector3 = slot_d["pad_pos"] as Vector3
		var p_yaw: float = float(slot_d["pad_yaw"])
		if new_state == "claiming_setup":
			sim_layer.set_nomad_band_stage_override(int(slot_d["pad_idx"]), landing_p if prev_st == "arriving" else null, pad_p, p_yaw, "CLAIM")
		elif new_state == "striking_boarding":
			sim_layer.set_nomad_band_stage_override(int(slot_d["pad_idx"]), null, pad_p, p_yaw, "STRIKE")
		else:
			sim_layer.set_nomad_band_stage_override(int(slot_d["pad_idx"]), null, null, p_yaw, "")


func toggle_war_muster(force: Variant = null) -> bool:
	var want: bool = bool(force) if force is bool else (not war_muster_active)
	return set_war_muster(want, true)


func set_war_muster(active: bool, snap_pitched: bool = true) -> bool:
	war_muster_active = active
	if active:
		for sd: Dictionary in slots:
			sd["stay_min_left"] = maxf(float(sd["stay_min_left"]), 480.0)
			if float(sd["offer_stock_kg"]) < 16.0:
				sd["offer_stock_kg"] = 32.0
			if snap_pitched:
				sd["progress"] = 1.0
				_set_slot_state(sd, "pitched")
				_rebuild_slot_tents_and_cargo(sd)
			elif str(sd["state"]) != "pitched":
				sd["progress"] = maxf(0.75, float(sd["progress"]))
				_set_slot_state(sd, "arriving")
		_post_camp_news({"name": "The Quetzal War-Horn", "faction_id": "mavs_refuge"}, "sounded the Confederacy War-Muster — all 20 rooted & sky-wing bands converged on Mav's Refuge")
	else:
		# Stand down muster cleanly: resume staggered peacetime foraging & inter-hub circuits
		for i: int in range(slots.size()):
			var sd2: Dictionary = slots[i]
			var arch_s: String = str((sd2["band"] as Dictionary).get("archetype", "rooted"))
			if arch_s == "inter_hub" and i % 3 == 2:
				sd2["stay_min_left"] = 25.0 + float(i) * 6.0
	_update_band_positions_and_poses(0.0)
	_sync_stats()
	if ui_panel != null and ui_panel.visible:
		_refresh_diplomacy_ui()
	return war_muster_active


func step_camp_sim(dt_min: float) -> void:
	if dt_min <= 0.0:
		return
	for slot_d: Dictionary in slots:
		var st_s: String = str(slot_d["state"])
		var b: Dictionary = slot_d["band"]
		var is_rooted: bool = str(b.get("archetype", "rooted")) == "rooted"
		var is_flyer: bool = str(slot_d["berth_kind"]) == "canopy_flyer"
		var travel_mps_min: float = (18.0 if is_flyer else 3.2) * (3.5 if war_muster_active else 1.0)

		if st_s == "arriving":
			var prog: float = float(slot_d["progress"]) + (dt_min * travel_mps_min) / maxf(25.0, float(slot_d["approach_len"]))
			if prog >= 1.0:
				slot_d["progress"] = 0.0
				_set_slot_state(slot_d, "claiming_setup")
				var land_s: String = "landed at Hangar Bay & disembarked to claim %s" % str(slot_d["berth_label"]) if is_flyer else "arrived & began pitching camp at %s" % str(slot_d["berth_label"])
				_post_camp_news(b, land_s)
			else:
				slot_d["progress"] = prog
		elif st_s == "claiming_setup":
			var setup_dur_m: float = 4.5 if war_muster_active else 14.0
			var prog_s: float = float(slot_d["progress"]) + dt_min / setup_dur_m
			if prog_s >= 1.0:
				slot_d["progress"] = 1.0
				slot_d["stay_min_left"] = (320.0 if is_rooted else 200.0) if not war_muster_active else 600.0
				slot_d["trade_cd_min"] = 30.0
				_set_slot_state(slot_d, "pitched")
			else:
				slot_d["progress"] = prog_s
				_sync_slot_visibility(slot_d)
				if sim_layer != null and prog_s >= 0.35:
					sim_layer.set_nomad_band_stage_override(int(slot_d["pad_idx"]), null, slot_d["pad_pos"] as Vector3, float(slot_d["pad_yaw"]), "SETUP")
		elif st_s == "pitched":
			var cd: float = float(slot_d["trade_cd_min"]) - dt_min
			if cd <= 0.0:
				cd = 55.0
				_execute_band_trade(slot_d, 6.0, false)
			slot_d["trade_cd_min"] = cd
			if not war_muster_active:
				var left_m: float = float(slot_d["stay_min_left"]) - dt_min
				slot_d["stay_min_left"] = left_m
				if left_m <= 0.0:
					slot_d["progress"] = 0.0
					_set_slot_state(slot_d, "striking_boarding")
		elif st_s == "striking_boarding":
			if war_muster_active:
				slot_d["progress"] = 1.0
				_set_slot_state(slot_d, "pitched")
				continue
			var strike_dur_m: float = 12.0
			var prog_k: float = float(slot_d["progress"]) + dt_min / strike_dur_m
			if prog_k >= 1.0:
				slot_d["progress"] = 1.0
				_set_slot_state(slot_d, "departing")
				if is_flyer:
					_post_camp_news(b, "struck camp on %s, embarked onto flyer mounts & took wing" % str(slot_d["berth_label"]))
			else:
				slot_d["progress"] = prog_k
				_sync_slot_visibility(slot_d)
				if sim_layer != null:
					var land_dest: Vector3 = slot_d.get("hangar_bay_pos", slot_d["mount_tether_pos"]) as Vector3
					var tgt_k: Vector3 = land_dest if prog_k >= 0.68 else (slot_d["pad_pos"] as Vector3)
					sim_layer.set_nomad_band_stage_override(int(slot_d["pad_idx"]), null, tgt_k, float(slot_d["pad_yaw"]), "CLAIM" if prog_k >= 0.68 else "STRIKE")
		elif st_s == "departing":
			if war_muster_active:
				_set_slot_state(slot_d, "arriving")
				continue
			var prog2: float = float(slot_d["progress"]) - (dt_min * travel_mps_min) / maxf(25.0, float(slot_d["approach_len"]))
			if prog2 <= 0.0:
				slot_d["progress"] = 0.0
				# Rooted bands take short local grazing/foraging sorties (`75 min`); Inter-Hub bands migrate between hubs (`170 min`)!
				slot_d["away_min_left"] = 75.0 if is_rooted else 170.0
				_set_slot_state(slot_d, "away")
			else:
				slot_d["progress"] = prog2
		elif st_s == "away":
			var away_l: float = float(slot_d["away_min_left"]) - dt_min
			slot_d["away_min_left"] = away_l
			if war_muster_active or away_l <= 0.0:
				# Rooted bands always return to their customary home berth; Inter-Hub Moot pads rotate visiting regional caravans!
				if not is_rooted and str(slot_d["berth_kind"]) == "moot_ground":
					var cand_b: Dictionary = MOOT_BAND_ROSTER[_next_moot_roster_idx % MOOT_BAND_ROSTER.size()].duplicate(true)
					_next_moot_roster_idx += 1
					cand_b["berth_kind"] = "moot_ground"
					slot_d["band"] = cand_b
				slot_d["offer_stock_kg"] = 36.0
				slot_d["progress"] = 0.04
				_set_slot_state(slot_d, "arriving")
				_rebuild_slot_tents_and_cargo(slot_d)

	_sync_stats()


func step_camp_visual(dt: float, _viewer_pos: Vector3) -> void:
	_update_band_positions_and_poses(dt)
	if ui_panel != null and ui_panel.visible:
		_ui_refresh_acc += dt
		if _ui_refresh_acc >= 0.35:
			_ui_refresh_acc = 0.0
			_refresh_diplomacy_ui()


func _update_band_positions_and_poses(dt: float) -> void:
	var hr: float = fposmod(sim_layer.clock_min / 60.0, 24.0) if sim_layer != null else 14.0
	var asleep_hr: bool = (hr >= 23.0 or hr < 5.2)

	for slot_d: Dictionary in slots:
		var st_s: String = str(slot_d["state"])
		if st_s == "away":
			continue
		var bkind: String = str(slot_d["berth_kind"])
		var p_pos: Vector3 = slot_d["pad_pos"]
		var p_yaw: float = float(slot_d["pad_yaw"])
		var b_roots: Array = slot_d["beast_roots"]
		var b_recs: Array = slot_d["beast_recs"]

		if bkind == "canopy_flyer":
			var bay_p: Vector3 = slot_d["hangar_bay_pos"]
			var lip_p: Vector3 = slot_d["hangar_lip_pos"]
			var out_v: Vector3 = slot_d["hangar_out_v"]
			var sky_p: Vector3 = slot_d["sky_entry_pos"]
			var side_h := Vector3(-out_v.z, 0.0, out_v.x)
			var flying: bool = st_s in ["arriving", "departing"]
			var u_f: float = clampf(float(slot_d["progress"]), 0.0, 1.0)

			for mi: int in range(b_roots.size()):
				var froot: Node3D = b_roots[mi] as Node3D
				var frec_m: Dictionary = b_recs[mi] if mi < b_recs.size() else {}
				if froot == null or not is_instance_valid(froot):
					continue
				if flying:
					var lat_off: Vector3 = side_h * (float(mi) * 6.5 - 3.2) + Vector3(0.0, float(mi) * 2.2, 0.0)
					var p0: Vector3 = sky_p + lat_off
					var p1: Vector3 = lip_p + out_v * 38.0 + Vector3(0.0, 12.0, 0.0) + lat_off * 0.4
					var p2: Vector3 = lip_p + side_h * (float(mi) * 2.4 - 1.2)
					var arc_pos: Vector3 = p0.lerp(p1, minf(1.0, u_f * 1.35)).lerp(p2, u_f * u_f)
					var fwd_air: Vector3 = (p2 - p0).normalized() * (1.0 if st_s == "arriving" else -1.0)
					froot.position = arc_pos
					froot.rotation.y = atan2(fwd_air.x, fwd_air.z)
					froot.rotation.z = sin(u_f * PI) * (0.18 if mi == 0 else -0.18)
				else:
					# Mount 0 perched solidly on the Main-Platform Hangar Bay deck; Mount 1 perched beside the camp on the Accessory Platform!
					var is_bat_m: bool = str((slot_d["band"] as Dictionary).get("beast", "")) == "br_nightwing_bat"
					var perch_lift := Vector3(0.0, 1.45 if is_bat_m else 0.0, 0.0)
					froot.position = (bay_p + side_h * -1.4 if mi == 0 else slot_d["perch_pos"] as Vector3) + perch_lift
					froot.rotation = Vector3(0.0, atan2(out_v.x, out_v.z) if mi == 0 else p_yaw, 0.0)
				if fauna_stations != null and not frec_m.is_empty():
					fauna_stations.animate_external_beast(frec_m, dt, 12.0 if flying else 0.0)
		else:
			var cur_xz := Vector2(p_pos.x, p_pos.z)
			var cur_yaw: float = p_yaw
			var moving: bool = st_s in ["arriving", "departing"]
			var led: bool = moving            # the envoy walks ahead of the beast, but for its last steps: from the pad to the tether it goes without
			if moving:
				var s_d: float = clampf(float(slot_d["progress"]), 0.0, 1.0) * float(slot_d["approach_len"])
				led = s_d <= float(slot_d.get("approach_pad", INF))
				var smp: Dictionary = MavsRefugeSimLayer._sample_poly(slot_d["approach_poly"] as PackedVector2Array, slot_d["approach_cum"] as PackedFloat32Array, s_d)
				cur_xz = smp["pos"] as Vector2
				var d2: Vector2 = (smp["dir"] as Vector2) * (1.0 if st_s == "arriving" else -1.0)
				if d2.length_squared() > 1e-4:
					cur_yaw = atan2(d2.x, d2.y)
			else:
				var t_p: Vector3 = slot_d["mount_tether_pos"]
				cur_xz = Vector2(t_p.x, t_p.z)

			var cmin: float = sim_layer.clock_min if sim_layer != null else 0.0
			var dt_w: float = KBeast.world_s(cmin - float(slot_d.get("beast_at", cmin))) if sim_layer != null else dt
			if dt_w <= 0.0 and dt > 0.0:
				dt_w = dt
			slot_d["beast_at"] = cmin
			if not slot_d.has("beast_kb"):
				var kb_init: Array = []
				for _kb_i: int in range(b_roots.size()):
					kb_init.append({})
				slot_d["beast_kb"] = kb_init
			var kb_arr: Array = slot_d["beast_kb"]
			while kb_arr.size() < b_roots.size():
				kb_arr.append({})
			var slot_i: int = int(slot_d.get("pad_idx", 0))
			for bi_g: int in range(b_roots.size()):
				var broot: Node3D = b_roots[bi_g] as Node3D
				var frec_g: Dictionary = b_recs[bi_g] if bi_g < b_recs.size() else {}
				if broot == null or not is_instance_valid(broot):
					continue
				var trail_back := Vector2(-sin(cur_yaw), -cos(cur_yaw)) * (float(bi_g) * 6.4)
				var goal_xz: Vector2 = cur_xz + trail_back
				var kb_d: Dictionary = kb_arr[bi_g]
				var sp_nm: String = str(frec_g.get("species", ""))
				var blen: float = KBeast.length_of(sp_nm)
				var o_b := {"len": blen, "seed": slot_i * 5 + bi_g, "yaw": cur_yaw}
				var r_b: Dictionary
				if moving:
					var dir_b := Vector2(sin(cur_yaw), cos(cur_yaw))
					var pace_b: float = 3.2 * (3.5 if war_muster_active else 1.0) * KGamePace.game_min(1.0)
					r_b = KBeast.on_road(kb_d, goal_xz, goal_xz + dir_b * KBeast.AHEAD_M, dir_b, true, dt_w, maxf(0.8, pace_b), o_b)
				else:
					if not (kb_d.get("bm_p") is Vector2) or (kb_d["bm_p"] as Vector2).distance_to(goal_xz) > KBeast.LOST_M:
						KBeast.place(kb_d, goal_xz, cur_yaw)
					r_b = KBeast.go(kb_d, goal_xz, dt_w, KGamePace.TOWN_CARAVAN_MPS, o_b)
				var bp: Vector2 = r_b["pos"]
				broot.position = Vector3(bp.x, layout.terrain_h(bp.x, bp.y), bp.y)
				broot.rotation = KBeast.lie(layout, bp, float(r_b["yaw"]), blen)
				if not frec_g.is_empty():
					KBeast.legs(frec_g, float(r_b["v"]), dt_w)

			var nidx: int = int(slot_d.get("envoy_npc_idx", -1))
			if sim_layer != null and nidx >= 0 and nidx < sim_layer.named_npcs.size():
				var nd: Dictionary = sim_layer.named_npcs[nidx]
				var b_info: Dictionary = slot_d["band"]
				var p_nm_e: String = str(nd.get("person_name", ""))
				nd["name"] = ("%s · %s" % [p_nm_e, str(b_info["envoy_title"])]) if p_nm_e != "" else str(b_info["envoy_title"])
				var duty_xz: Vector2 = cur_xz + Vector2(sin(cur_yaw) * 3.2, cos(cur_yaw) * 3.2) if led else Vector2(p_pos.x, p_pos.z) + Vector2(-2.5, 6.6).rotated(-p_yaw)   # (in front of the tent, the largest is 12 m deep, and beside the road over the second pad)
				var duty_p := Vector3(duty_xz.x, sim_layer.ground_at.call(duty_xz.x, duty_xz.y), duty_xz.y)
				nd["duty_pos"] = duty_p
				nd["duty_yaw"] = cur_yaw if led else p_yaw
				if not asleep_hr:
					nd["pos"] = duty_p
					nd["yaw"] = nd["duty_yaw"]
					nd["act"] = "WORK"


func _sync_stats() -> void:
	var n_p: int = 0
	var n_rooted: int = 0
	var n_inter: int = 0
	var n_flyer: int = 0
	var n_ground: int = 0
	for s: Dictionary in slots:
		if _is_on_ground_state(str(s["state"])):
			n_p += 1
			var b: Dictionary = s["band"]
			if str(b.get("archetype", "rooted")) == "rooted":
				n_rooted += 1
			else:
				n_inter += 1
			if str(s["berth_kind"]) == "canopy_flyer":
				n_flyer += 1
			else:
				n_ground += 1
	stats["total_berths"] = slots.size()
	stats["bands_pitched"] = n_p
	stats["rooted_pitched"] = n_rooted
	stats["inter_hub_pitched"] = n_inter
	stats["flyer_bands_pitched"] = n_flyer
	stats["ground_bands_pitched"] = n_ground


func get_band_relation(faction_id: String) -> float:
	if party_mode == null or party_mode.polities == null:
		return 0.0
	var pol: KSimWorldPolities = party_mode.polities
	if not pol.factions.has("mavs_refuge") or not pol.factions.has(faction_id):
		return 0.0
	var mavs_f: KSimFaction = pol.factions["mavs_refuge"]
	return float(mavs_f.relations.get(faction_id, 0.0))


func trade_with_slot(pad_idx: int) -> Dictionary:
	if pad_idx < 0 or pad_idx >= slots.size():
		return {"ok": false, "msg": "Invalid camp berth."}
	var slot_d: Dictionary = slots[pad_idx]
	if str(slot_d["state"]) != "pitched":
		return {"ok": false, "msg": "Band is currently on patrol or in transit."}
	return _execute_band_trade(slot_d, 8.0, true)


func _execute_band_trade(slot_d: Dictionary, lot_kg: float, player_triggered: bool) -> Dictionary:
	if sim_layer == null:
		return {"ok": false, "msg": "Sim layer unavailable."}
	var b: Dictionary = slot_d["band"]
	var g_in: String = str(b["offer_good"])
	var g_out: String = str(b["want_good"])
	var avail_offer: float = float(slot_d.get("offer_stock_kg", 0.0))
	if avail_offer < 2.0:
		return {"ok": false, "msg": "%s has sold out its current pack." % str(b["name"])}

	var buy_kg: float = minf(lot_kg, avail_offer)
	var deposited: bool = false
	for hid_k: Variant in sim_layer.holds.keys():
		var hd: Dictionary = sim_layer.holds[hid_k]
		if sim_layer._can_deposit_into_hold(hd, g_in, buy_kg):
			var st: Dictionary = hd["stocks"]
			st[g_in] = float(st.get(g_in, 0.0)) + buy_kg
			(sim_layer.ledger[g_in] as Dictionary)["imported"] = float((sim_layer.ledger[g_in] as Dictionary)["imported"]) + buy_kg
			hd["dirty"] = true
			deposited = true
			break
	if not deposited:
		return {"ok": false, "msg": "Confederacy storehouses have no free bin capacity for %s." % g_in}

	slot_d["offer_stock_kg"] = maxf(0.0, avail_offer - buy_kg)

	var exported_kg: float = 0.0
	var p_in: float = maxf(0.25, sim_layer.get_unit_price(g_in))
	var p_out: float = maxf(0.25, sim_layer.get_unit_price(g_out))
	var want_target: float = clampf(buy_kg * (p_in / p_out) * 0.85, 1.5, buy_kg * 1.25)
	for hid_k2: Variant in sim_layer.holds.keys():
		var hd2: Dictionary = sim_layer.holds[hid_k2]
		var st2: Dictionary = hd2["stocks"]
		var have_out: float = float(st2.get(g_out, 0.0))
		if have_out >= 1.0:
			var take_kg: float = minf(have_out, want_target)
			st2[g_out] = have_out - take_kg
			(sim_layer.ledger[g_out] as Dictionary)["exported"] = float((sim_layer.ledger[g_out] as Dictionary)["exported"]) + take_kg
			hd2["dirty"] = true
			exported_kg = take_kg
			break

	var toll_t: float = 3.5
	toll_t = sim_layer.money_in(toll_t, "nomad moot toll")
	_transfer_polity_talents(str(b["faction_id"]), "mavs_refuge", toll_t, "nomad_moot_camp_toll")

	stats["trades_completed"] = int(stats["trades_completed"]) + 1
	stats["tolls_collected_t"] = float(stats["tolls_collected_t"]) + toll_t
	if player_triggered:
		_shift_band_relation(str(b["faction_id"]), 3.0)
		_rebuild_slot_tents_and_cargo(slot_d)
	return {
		"ok": true,
		"msg": "Traded with %s: imported %.1f kg %s, exported %.1f kg %s (+%.1f T toll)." % [
			str(b["name"]), buy_kg, g_in.replace("_", " "), exported_kg, g_out.replace("_", " "), toll_t
		],
	}


func sign_diplomatic_compact(pad_idx: int) -> Dictionary:
	if pad_idx < 0 or pad_idx >= slots.size():
		return {"ok": false, "msg": "Invalid camp berth."}
	var slot_d: Dictionary = slots[pad_idx]
	if str(slot_d["state"]) != "pitched":
		return {"ok": false, "msg": "Band must be pitched at Mav's Refuge to seal a compact."}
	if sim_layer == null or float(sim_layer.money["treasury"]) < 20.0:
		return {"ok": false, "msg": "Requires 20.0 Talents in Confederacy treasury for treaty gift."}

	var b: Dictionary = slot_d["band"]
	var fid: String = str(b["faction_id"])
	var gift_t: float = 20.0
	gift_t = sim_layer.money_out(gift_t, "safe-conduct gift")
	_transfer_polity_talents("mavs_refuge", fid, gift_t, "nomad_safe_conduct_compact")

	if party_mode != null and party_mode.polities != null:
		var pol: KSimWorldPolities = party_mode.polities
		if pol.factions.has("mavs_refuge") and pol.factions.has(fid):
			var mf: KSimFaction = pol.factions["mavs_refuge"]
			var bf: KSimFaction = pol.factions[fid]
			KSimFaction.establish_treaty(mf, bf, "safe_conduct", 16.0)
			mf.shift_relation(fid, 15.0)
			bf.shift_relation("mavs_refuge", 15.0)

	slot_d["stay_min_left"] = float(slot_d["stay_min_left"]) + 120.0
	stats["treaties_signed"] = int(stats["treaties_signed"]) + 1
	_post_camp_news(b, "sealed a Safe-Conduct & Roost Compact (+15 standing)")
	return {"ok": true, "msg": "Sealed Safe-Conduct Compact with %s (+15 relation, -20.0 T gift)." % str(b["name"])}


func sponsor_clan_moot_feast() -> Dictionary:
	if sim_layer == null:
		return {"ok": false, "msg": "Sim layer unavailable."}
	var meat_ok: bool = _consume_from_holds(["roasted_meat", "dried_fish"], 4.0)
	var ale_ok: bool = _consume_from_holds(["fungus_ale", "glow_fungus"], 4.0)
	if not meat_ok and not ale_ok:
		return {"ok": false, "msg": "Insufficient feast provisions in Confederacy holds."}

	for slot_d: Dictionary in slots:
		if str(slot_d["state"]) == "pitched":
			var b: Dictionary = slot_d["band"]
			_shift_band_relation(str(b["faction_id"]), 10.0)
			slot_d["stay_min_left"] = float(slot_d["stay_min_left"]) + 90.0
	if party_mode != null:
		if party_mode.get("unrest_bowl") != null:
			(party_mode.get("unrest_bowl") as RefCounted).call("relieve", "relief", sim_layer.clock_min)
		party_mode.unrest = maxf(0.01, party_mode.unrest - 0.04)
		if party_mode.governance != null and party_mode.governance.faction != null:
			party_mode.governance.faction.legitimacy = clampf(party_mode.governance.faction.legitimacy + 0.05, 0.0, 1.0)
	stats["feasts_hosted"] = int(stats["feasts_hosted"]) + 1
	_post_camp_news({"name": "The Quetzal High Council", "faction_id": "mavs_refuge"}, "kindled the Great Moot-Fire Feast for all ground & canopy nomad bands (+10 standing)")
	return {"ok": true, "msg": "Moot-Fire Feast hosted! +10 standing with all pitched ground & flyer bands."}


func levy_toll_and_expel(pad_idx: int) -> Dictionary:
	if pad_idx < 0 or pad_idx >= slots.size():
		return {"ok": false, "msg": "Invalid camp berth."}
	var slot_d: Dictionary = slots[pad_idx]
	if str(slot_d["state"]) != "pitched":
		return {"ok": false, "msg": "Band is not currently pitched."}
	var b: Dictionary = slot_d["band"]
	var fid: String = str(b["faction_id"])
	var fine_t: float = 25.0
	if sim_layer != null:
		fine_t = sim_layer.money_in(fine_t, "camp levy")
	_transfer_polity_talents(fid, "mavs_refuge", fine_t, "extraordinary_camp_levy")
	_shift_band_relation(fid, -18.0)

	_set_slot_state(slot_d, "departing")
	stats["tolls_collected_t"] = float(stats["tolls_collected_t"]) + fine_t
	_post_camp_news(b, "struck tents after Wingclaw wardens levied a punitive 25-Talent toll (-18 standing)")
	return {"ok": true, "msg": "Levied +25.0 Talents & ordered %s to strike camp (-18 relation)." % str(b["name"])}


func _consume_from_holds(candidates: Array[String], need_kg: float) -> bool:
	for g: String in candidates:
		for hid_k: Variant in sim_layer.holds.keys():
			var hd: Dictionary = sim_layer.holds[hid_k]
			var st: Dictionary = hd["stocks"]
			var cur: float = float(st.get(g, 0.0))
			if cur >= need_kg:
				st[g] = cur - need_kg
				(sim_layer.ledger[g] as Dictionary)["consumed"] = float((sim_layer.ledger[g] as Dictionary)["consumed"]) + need_kg
				hd["dirty"] = true
				return true
	return false


func _transfer_polity_talents(from_id: String, to_id: String, amount_t: float, reason: String) -> void:
	if party_mode == null or party_mode.polities == null:
		return
	var pol: KSimWorldPolities = party_mode.polities
	if not pol.factions.has(from_id) or not pol.factions.has(to_id):
		return
	var fa: KSimFaction = pol.factions[from_id]
	var fb: KSimFaction = pol.factions[to_id]
	var amt: float = minf(fa.treasury_talents * 0.25, amount_t)
	if amt > 0.01:
		KSimFaction.transfer_talents(fa, fb, amt, reason, 0, 0.1)


func _shift_band_relation(fid: String, delta: float) -> void:
	if party_mode == null or party_mode.polities == null:
		return
	var pol: KSimWorldPolities = party_mode.polities
	if pol.factions.has("mavs_refuge") and pol.factions.has(fid):
		(pol.factions["mavs_refuge"] as KSimFaction).shift_relation(fid, delta)
		(pol.factions[fid] as KSimFaction).shift_relation("mavs_refuge", delta)


func _post_camp_news(b: Dictionary, event_s: String) -> void:
	if party_mode == null or party_mode.news == null or sim_layer == null:
		return
	var nid: String = str(party_mode.news.call("add", {
		"kind": "caravan",
		"about": str(b.get("faction_id", "mavs_refuge")),
		"where": "nomad_moot_campground",
		"born": sim_layer.clock_min,
		"weight": 0.72,
		"tone": 0.35,
		"official": false,
		"topic": "nomad_moot",
		"text": "%s %s." % [str(b.get("name", "Nomad band")), event_s],
	}))
	party_mode.news.call("learn", "named_queen_regent", nid, sim_layer.clock_min)


func is_viewer_in_campground(pos: Vector3, max_r: float = 52.0) -> bool:
	if camp_center != Vector3.ZERO and Vector2(pos.x - camp_center.x, pos.z - camp_center.z).length() <= max_r and absf(pos.y - camp_center.y) < 18.0:
		return true
	for sd: Dictionary in slots:
		if str(sd["state"]) == "pitched":
			var p: Vector3 = sd["pad_pos"]
			var r_lim: float = 15.0 if str(sd["berth_kind"]) == "canopy_flyer" else 24.0
			if pos.distance_to(p) <= r_lim:
				return true
	return false


func toggle_diplomacy_panel(force: Variant = null) -> void:
	if ui_panel == null:
		_build_diplomacy_ui()
	var next_v: bool = bool(force) if force is bool else (not ui_panel.visible)
	ui_panel.visible = next_v
	if next_v:
		_refresh_diplomacy_ui()


func _build_diplomacy_ui() -> void:
	if ui_layer != null:
		return
	ui_layer = CanvasLayer.new()
	ui_layer.name = "NomadCampDiplomacyLayer"
	ui_layer.layer = 18
	add_child(ui_layer)

	ui_panel = PanelContainer.new()
	ui_panel.name = "NomadDiplomacyPanel"
	ui_panel.visible = false
	ui_panel.set_anchors_preset(Control.PRESET_CENTER)
	ui_panel.custom_minimum_size = Vector2(920.0, 540.0)
	ui_panel.offset_left = -460.0
	ui_panel.offset_right = 460.0
	ui_panel.offset_top = -270.0
	ui_panel.offset_bottom = 270.0

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.068, 0.052, 0.96)
	sb.border_color = Color(0.84, 0.66, 0.30, 0.94)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(14)
	ui_panel.add_theme_stylebox_override("panel", sb)
	ui_layer.add_child(ui_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	ui_panel.add_child(vbox)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	vbox.add_child(hdr)

	var ttl := Label.new()
	ttl.text = "MAABIN EREPYUJ  ·  20-BERTH NOMAD MOOT, CANOPY FLYER CAMPS & WAR-MUSTER"
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.add_theme_font_size_override("font_size", 15)
	ttl.add_theme_color_override("font_color", Color(0.96, 0.84, 0.50))
	hdr.add_child(ttl)

	_btn_war_muster = Button.new()
	_btn_war_muster.text = "Sound War-Muster [U] (20 Bands)"
	_btn_war_muster.pressed.connect(func() -> void:
		var wm := toggle_war_muster()
		if _ui_status_lbl != null:
			_ui_status_lbl.text = "Confederacy War-Muster ACTIVE: all 20 ground & canopy flyer berths occupied!" if wm else "War-Muster stood down: bands resuming normal foraging & inter-hub circuits."
		_refresh_diplomacy_ui()
	)
	hdr.add_child(_btn_war_muster)

	var btn_feast := Button.new()
	btn_feast.text = "Kindle Moot Feast (-4 kg Meat & Ale)"
	btn_feast.pressed.connect(func() -> void:
		var r := sponsor_clan_moot_feast()
		if _ui_status_lbl != null:
			_ui_status_lbl.text = str(r.get("msg", ""))
		_refresh_diplomacy_ui()
	)
	hdr.add_child(btn_feast)

	var btn_close := Button.new()
	btn_close.text = "Close [N]"
	btn_close.pressed.connect(func() -> void: toggle_diplomacy_panel(false))
	hdr.add_child(btn_close)

	_ui_header_lbl = Label.new()
	_ui_header_lbl.add_theme_font_size_override("font_size", 12)
	_ui_header_lbl.add_theme_color_override("font_color", Color(0.78, 0.72, 0.58))
	vbox.add_child(_ui_header_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_ui_rows_box = VBoxContainer.new()
	_ui_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ui_rows_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_ui_rows_box)

	_ui_status_lbl = Label.new()
	_ui_status_lbl.text = "Rooted bands range local hyperjungle pastures; Inter-Hub bands & Flyer Wings link Mav's Refuge, Girder & Pinnacle Rock."
	_ui_status_lbl.add_theme_font_size_override("font_size", 12)
	_ui_status_lbl.add_theme_color_override("font_color", Color(0.58, 0.92, 0.66))
	vbox.add_child(_ui_status_lbl)


func _refresh_diplomacy_ui() -> void:
	if _ui_rows_box == null:
		return
	for ch: Node in _ui_rows_box.get_children():
		ch.queue_free()

	if _btn_war_muster != null:
		_btn_war_muster.text = "Stand Down War-Muster [U]" if war_muster_active else "Sound War-Muster [U] (20 Bands)"

	var treas: float = float(sim_layer.money.get("treasury", 0.0)) if sim_layer != null else 0.0
	if _ui_header_lbl != null:
		_ui_header_lbl.text = "Treasury: %.1f T  ·  Pitched: %d / %d (Flyer Wings: %d/10 · Ground: %d/10 · Rooted: %d · Inter-Hub: %d)%s  ·  Trades: %d  ·  Tolls: %.1f T" % [
			treas, int(stats["bands_pitched"]), int(stats["total_berths"]),
			int(stats["flyer_bands_pitched"]), int(stats["ground_bands_pitched"]),
			int(stats["rooted_pitched"]), int(stats["inter_hub_pitched"]),
			("  [WAR-MUSTER]" if war_muster_active else ""),
			int(stats["trades_completed"]), float(stats["tolls_collected_t"]),
		]

	for i: int in range(slots.size()):
		var sd: Dictionary = slots[i]
		var b: Dictionary = sd["band"]
		var st_s: String = str(sd["state"])
		var arch_tag: String = "ROOTED" if str(b.get("archetype", "rooted")) == "rooted" else "INTER-HUB"
		var bkind_tag: String = "CANOPY FLYER" if str(sd["berth_kind"]) == "canopy_flyer" else ("CLAN GROUND" if str(sd["berth_kind"]) == "clan_ground" else "MOOT PAD")
		var rel: float = get_band_relation(str(b["faction_id"]))

		var row_p := PanelContainer.new()
		var rsb := StyleBoxFlat.new()
		rsb.bg_color = Color(0.13, 0.11, 0.085, 0.94)
		rsb.border_color = Color(0.56, 0.44, 0.24, 0.90) if st_s == "pitched" else Color(0.32, 0.27, 0.20, 0.72)
		rsb.set_border_width_all(1)
		rsb.set_corner_radius_all(5)
		rsb.set_content_margin_all(7)
		row_p.add_theme_stylebox_override("panel", rsb)
		_ui_rows_box.add_child(row_p)

		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		row_p.add_child(h)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(info)

		var l1 := Label.new()
		var state_lbl: String = "PITCHED (%.0fm)" % float(sd["stay_min_left"]) if st_s == "pitched" else (
			"AWAY — %s" % str(b.get("range_target", "Range")) if st_s == "away" else "%s (%.0f%%)" % [st_s.to_upper(), float(sd["progress"]) * 100.0]
		)
		l1.text = "#%d [%s · %s] %s  —  %s  (Standing %+.0f)" % [i + 1, bkind_tag, arch_tag, str(b["name"]), state_lbl, rel]
		l1.add_theme_font_size_override("font_size", 13)
		l1.add_theme_color_override("font_color", Color(0.95, 0.90, 0.78))
		info.add_child(l1)

		var l2 := Label.new()
		l2.text = "%s  ·  %s  ·  Offers: %s (%.0f kg)  ·  Seeks: %s" % [
			str(sd["berth_label"]), str(b["envoy_title"]),
			str(b["offer_good"]).replace("_", " "), float(sd["offer_stock_kg"]), str(b["want_good"]).replace("_", " ")
		]
		l2.add_theme_font_size_override("font_size", 11)
		l2.add_theme_color_override("font_color", Color(0.75, 0.72, 0.62))
		info.add_child(l2)

		var pitched_ok: bool = (st_s == "pitched")
		var b_tr := Button.new()
		b_tr.text = "Trade"
		b_tr.disabled = not pitched_ok
		b_tr.pressed.connect(func() -> void:
			var r := trade_with_slot(i)
			_ui_status_lbl.text = str(r.get("msg", ""))
			_refresh_diplomacy_ui()
		)
		h.add_child(b_tr)

		var b_cp := Button.new()
		b_cp.text = "Compact (-20 T)"
		b_cp.disabled = not pitched_ok
		b_cp.pressed.connect(func() -> void:
			var r := sign_diplomatic_compact(i)
			_ui_status_lbl.text = str(r.get("msg", ""))
			_refresh_diplomacy_ui()
		)
		h.add_child(b_cp)

		var b_ex := Button.new()
		b_ex.text = "Levy (+25 T)"
		b_ex.disabled = not pitched_ok
		b_ex.pressed.connect(func() -> void:
			var r := levy_toll_and_expel(i)
			_ui_status_lbl.text = str(r.get("msg", ""))
			_refresh_diplomacy_ui()
		)
		h.add_child(b_ex)
