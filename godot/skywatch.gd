extends Node3D
## Godot-Native Skywatch — Grand Observatory & Astrological Priory (`res://skywatch.tscn`).
## Sited on Skywatch's Scale Model 5.1 Summit High Point (`px = 772.4, py = 468.0`, `+3,817.3 m` ASL):
## - Unified Cosmo-Canyon-silhouetted Jimjam Spire Megastructure ("mostly one building, like Longsong")
## - Lush artesian summit-spring waterfalls, plunge pools, natural rock arch, cedar & cherry-blossom groves
## - Walkable interior Grand Planetarium & Live Synchronized Mechanical Orrery Hall
## - 4 Great Telescopes (crowned by the 22 m Raja's Eye Refractor) + 7 Aligned Helical Observation-Minarets
## - Interactive Telescope/Minaret Eyepiece Optical Mode (`T`), Celestial Alignment Beams (`B`), Doors (`O`/`E`),
##   Lighting (`L`), Grounded Stair-Stepping Walker (`F`/`V`/`G`), Inspector (`I`), Measure (`P`) & Minimap (`M`).

const SkyScript := preload("res://krator/sky.gd")
const SWSkyShader := preload("res://skywatch/sw_sky.gdshader")
const SkywatchCelestial := preload("res://skywatch/sw_celestial.gd")
const SkywatchMaterials := preload("res://skywatch/sw_materials.gd")
const SkywatchTerrainFlora := preload("res://skywatch/sw_terrain_flora.gd")
const SkywatchCitadelBuilder := preload("res://skywatch/sw_citadel_builder.gd")
const SkywatchTownBuilder := preload("res://skywatch/sw_town_builder.gd")
const SkywatchEyepieceCanvas := preload("res://skywatch/sw_eyepiece_canvas.gd")

const LIGHTING_CYCLE: Array[String] = ["auto", "electrified", "traditional", "off"]

var repo_root: String = ""
var sky: Node3D = null
var host_ui: KratorHostUI = null

var celestial: RefCounted = null
var mat_lib: RefCounted = null
var terrain_builder: RefCounted = null
var citadel_builder: RefCounted = null
var town_builder: RefCounted = null

var world_root: Node3D = null
var terrain_root: Node3D = null
var water_root: Node3D = null
var flora_root: Node3D = null
var citadel_root: Node3D = null
var town_root: Node3D = null
var minarets_root: Node3D = null
var people_root: Node3D = null
var placards_root: Node3D = null

var door_rig: Dictionary = {}
var placed_lots: Array = []
var poi_list: Array = []

var lighting_mode: String = "auto"
var doors_all_open: bool = false
var flora_visible: bool = true
var buildings_visible: bool = true
var minarets_visible: bool = true
var placards_visible: bool = false
var sdfgi_on: bool = false
var clock_rate: float = 0.0
var _atm_clock: float = 0.0
var _active_lights_count: int = 0

# Walker & Camera
var walker: CharacterBody3D = null
var walker_mesh: MeshInstance3D = null
var cam: Camera3D = null
var walk_mode: bool = false
var first_person: bool = true
var speed_mult: float = 1.0
var yaw: float = 0.0
var pitch: float = -0.12
var tp_dist: float = 5.5
var _vel_y: float = 0.0
var _dragging_look: bool = false
var _dragging_pan: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _walk_target_active: bool = false
var _walk_target_xz: Vector2 = Vector2.ZERO

# Telescope / Minaret Optical Eyepiece Mode (`T` / Walk-Up `E` / Click)
var eyepiece_stations: Array = [] # [{id, name, kind_tag, node, walk_pos, source, fov_deg}]
var eyepiece_idx: int = -1        # -1 = off (normal camera)
var _return_to_walk_mode: bool = false
var _ep_target_override: String = "" # "", "visible_moons", "giant", "day", "two-day", "four-day", "week", "thirteen", "companion", "eclipse"
var _ep_zoom_fov: float = 16.0
var _ep_pan_az: float = 0.0
var _ep_pan_alt: float = 0.0
var _near_telescope_idx: int = -1
var reticle_ctrl: Control = null
var eyepiece_canvas: Control = null
var reticle_lbl: Label = null
var walkup_prompt_panel: PanelContainer = null
var walkup_prompt_btn: Button = null
var almanac_opt: OptionButton = null
var almanac_readout_lbl: Label = null

# Cursor Pin, Inspector & Polygon Measure
var has_pin: bool = false
var pin_pos: Vector3 = Vector3.ZERO
var pin_node: Node3D = null
var poly_pts: Array[Vector3] = []
var poly_node: Node3D = null
var _inspect_locked: bool = false
var _last_inspect: Dictionary = {}

# UI Buttons
var btn_eyepiece: Button = null
var btn_sightlines: Button = null
var btn_doors_all: Button = null
var btn_door_near: Button = null
var btn_light_mode: Button = null
var btn_minarets: Button = null
var btn_placards: Button = null
var status_line_lbl: Label = null

# CLI / Batch Screenshot State
var _cli_poi: String = ""
var _cli_cam_str: String = ""
var _cli_has_eye: bool = false
var _cli_eye: Vector3 = Vector3.ZERO
var _cli_at: Vector3 = Vector3.ZERO
var _cli_hour: float = -1.0
var _cli_day: float = -9999.0
var _cli_hide_ui: bool = false
var _cli_lighting: String = ""
var _cli_doors: String = ""
var _cli_sightlines: int = -1
var _cli_eyepiece: String = ""
var _cli_astro_date: String = ""
var _cli_moon_target: String = ""
var _shot_path: String = ""
var _batch_jobs: Array = []
var _batch_idx: int = -1
var _shot_frames: int = 0

var stats: Dictionary = {
	"summit_datum_asl": SkywatchCelestial.SUMMIT_DATUM_ASL,
	"terrain_chunks": 0,
	"water_bodies": 0,
	"waterfalls": 0,
	"tree_instances": 0,
	"shrub_instances": 0,
	"grass_clumps": 0,
	"wings_and_halls": 0,
	"walkable_chambers": 0,
	"town_buildings": 0,
	"bazaar_stalls": 0,
	"townsfolk": 0,
	"telescopes": 0,
	"minarets": 0,
	"skybridges": 0,
	"doors": 0,
	"lanterns": 0,
	"priests_and_scholars": 0,
}


func _ready() -> void:
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	_parse_cli_args()
	_setup_sky()

	celestial = SkywatchCelestial.new()
	celestial.setup(sky.get("model") as RefCounted)

	mat_lib = SkywatchMaterials.new()
	mat_lib.build_all(repo_root)

	_setup_world()
	_setup_walker_and_camera()
	_register_pois_and_eyepieces()
	_setup_ui()
	_setup_reticle_overlay()
	_apply_initial_view_and_cli()


func height_at(x: float, z: float) -> float:
	if terrain_builder != null:
		return terrain_builder.height_at(x, z)
	return 0.0


func scale_model_rel_y(x: float, z: float) -> float:
	return SkywatchTerrainFlora.scale_model_rel_y(x, z)


func _parse_cli_args() -> void:
	var all_args := PackedStringArray()
	all_args.append_array(OS.get_cmdline_args())
	for ua: String in OS.get_cmdline_user_args():
		if not all_args.has(ua):
			all_args.append(ua)

	for a: String in all_args:
		if a.begins_with("--poi="):
			_cli_poi = a.substr(6).strip_edges()
		elif a.begins_with("--cam="):
			_cli_cam_str = a.substr(6).strip_edges()
		elif a.begins_with("--eye="):
			var ep: PackedStringArray = a.substr(6).split(",")
			if ep.size() >= 3:
				_cli_eye = Vector3(float(ep[0]), float(ep[1]), float(ep[2]))
				_cli_has_eye = true
		elif a.begins_with("--at="):
			var ap: PackedStringArray = a.substr(5).split(",")
			if ap.size() >= 3:
				_cli_at = Vector3(float(ap[0]), float(ap[1]), float(ap[2]))
		elif a.begins_with("--hour="):
			_cli_hour = float(a.substr(7))
		elif a.begins_with("--day="):
			_cli_day = float(a.substr(6))
		elif a == "--hide-ui":
			_cli_hide_ui = true
		elif a.begins_with("--lighting="):
			_cli_lighting = a.substr(11).strip_edges().to_lower()
		elif a.begins_with("--doors="):
			_cli_doors = a.substr(8).strip_edges().to_lower()
		elif a.begins_with("--sightlines="):
			_cli_sightlines = 1 if a.substr(13).to_lower() in ["1", "true", "on"] else 0
		elif a.begins_with("--eyepiece="):
			_cli_eyepiece = a.substr(11).strip_edges()
		elif a.begins_with("--astro-date="):
			_cli_astro_date = a.substr(13).strip_edges()
		elif a.begins_with("--moon-target="):
			_cli_moon_target = a.substr(14).strip_edges()
		elif a.begins_with("--shot="):
			_shot_path = a.substr(7).strip_edges()
		elif a.begins_with("--shot-batch="):
			var bp: String = a.substr(13).strip_edges()
			var bdoc: Variant = KData.read_json(bp)
			if bdoc is Array:
				_batch_jobs = bdoc as Array


func _setup_sky() -> void:
	sky = SkyScript.new()
	sky.name = "KratorSky"
	sky.site_px = SkywatchCelestial.SITE_PX
	sky.pressure = 0.994
	sky.cover = 0.16
	sky.hour = 15.2
	sky.day = 45.0
	sky.running = false
	add_child(sky)

	if sky.preset is Dictionary:
		if (sky.preset as Dictionary).has("air") and (sky.preset["air"] is Dictionary):
			(sky.preset["air"] as Dictionary)["fogDensity"] = 0.000034
		if (sky.preset as Dictionary).has("night") and (sky.preset["night"] is Dictionary):
			(sky.preset["night"] as Dictionary)["stars"] = 1.42
			(sky.preset["night"] as Dictionary)["galaxy"] = 1.30
	sky._constants()
	if sky.mat != null:
		sky.mat.shader = SWSkyShader
	sky._update()

	if sky.env != null:
		var env: Environment = sky.env
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		env.tonemap_white = 6.2
		env.ssao_enabled = true
		env.ssao_radius = 1.6
		env.ssao_intensity = 1.35
		env.glow_enabled = true
		env.glow_intensity = 0.42
		env.glow_bloom = 0.08
	if sky.sun != null:
		sky.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		sky.sun.directional_shadow_max_distance = 1200.0
		sky.sun.shadow_bias = 0.03


func _setup_world() -> void:
	world_root = Node3D.new()
	world_root.name = "SkywatchWorld"
	add_child(world_root)

	terrain_root = Node3D.new()
	terrain_root.name = "TerrainRoot"
	world_root.add_child(terrain_root)

	water_root = Node3D.new()
	water_root.name = "WaterRoot"
	world_root.add_child(water_root)

	flora_root = Node3D.new()
	flora_root.name = "FloraRoot"
	world_root.add_child(flora_root)

	citadel_root = Node3D.new()
	citadel_root.name = "CitadelRoot"
	world_root.add_child(citadel_root)

	town_root = Node3D.new()
	town_root.name = "TownRoot"
	world_root.add_child(town_root)

	minarets_root = Node3D.new()
	minarets_root.name = "MinaretsRoot"
	world_root.add_child(minarets_root)

	people_root = Node3D.new()
	people_root.name = "PeopleRoot"
	world_root.add_child(people_root)

	placards_root = Node3D.new()
	placards_root.name = "PlacardsRoot"
	placards_root.visible = placards_visible
	world_root.add_child(placards_root)

	door_rig = KratorKitDoors.create_rig(world_root, "SkywatchDoors")
	celestial.build_sightlines_node(world_root)

	terrain_builder = SkywatchTerrainFlora.new()
	terrain_builder.configure_spurs(celestial.get_minaret_blueprint_specs())
	terrain_builder.build_all(terrain_root, water_root, flora_root, mat_lib, repo_root)

	citadel_builder = SkywatchCitadelBuilder.new()
	citadel_builder.build_all(citadel_root, minarets_root, people_root, placards_root, mat_lib, celestial, terrain_builder, door_rig)

	town_builder = SkywatchTownBuilder.new()
	town_builder.build_town(town_root, people_root, placards_root, citadel_builder, mat_lib)
	citadel_builder.upgrade_all_doors_to_jimjam_pbr()
	placed_lots = citadel_builder.placed_records

	for k_t: String in terrain_builder.stats.keys():
		stats[k_t] = terrain_builder.stats[k_t]
	for k_c: String in citadel_builder.stats.keys():
		stats[k_c] = citadel_builder.stats[k_c]
	for k_tw: String in town_builder.stats.keys():
		stats[k_tw] = town_builder.stats[k_tw]

	# Initial celestial mechanism sync
	var st_init: Dictionary = sky.get("state") as Dictionary if sky.get("state") is Dictionary else {}
	celestial.update_all(st_init, 0.0, 1.0)
	var sa0: float = _current_sun_alt_rad()
	mat_lib.update_time_of_day(sa0, false)
	_active_lights_count = citadel_builder.update_lighting(sa0, 0.0, lighting_mode)


func _setup_walker_and_camera() -> void:
	walker = CharacterBody3D.new()
	walker.name = "Walker"
	walker.floor_max_angle = deg_to_rad(54.0)
	walker.floor_snap_length = 0.55
	walker.floor_constant_speed = true
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.74
	col.shape = cap
	col.position = Vector3(0.0, 0.87, 0.0)
	walker.add_child(col)

	walker_mesh = MeshInstance3D.new()
	var wcap := CapsuleMesh.new()
	wcap.radius = 0.32
	wcap.height = 1.68
	walker_mesh.mesh = wcap
	walker_mesh.position = Vector3(0.0, 0.84, 0.0)
	walker_mesh.material_override = mat_lib.get_mat("robe_crimson")
	walker_mesh.visible = false
	walker.add_child(walker_mesh)
	add_child(walker)
	walker.global_position = Vector3(0.0, 4.75, 86.0)

	cam = Camera3D.new()
	cam.name = "MainCamera"
	cam.fov = 66.0
	cam.near = 0.15
	cam.far = 36000.0
	cam.current = true
	add_child(cam)

	pin_node = Node3D.new()
	pin_node.name = "CursorPin"
	pin_node.visible = false
	var p_cyl := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.06
	cm.bottom_radius = 0.06
	cm.height = 4.2
	p_cyl.mesh = cm
	p_cyl.position = Vector3(0.0, 2.1, 0.0)
	p_cyl.material_override = mat_lib.get_mat("orrery_sun")
	pin_node.add_child(p_cyl)
	add_child(pin_node)

	poly_node = Node3D.new()
	poly_node.name = "PolyTool3D"
	add_child(poly_node)


func _register_pois_and_eyepieces() -> void:
	poi_list.clear()
	eyepiece_stations.clear()

	# Canonical Architectural & Astronomical Views
	var ws_al: Dictionary = celestial.alignments["winter_solstice"] as Dictionary
	var ec_al: Dictionary = celestial.alignments["eclipse"] as Dictionary
	var mn_al: Dictionary = celestial.alignments["moons"] as Dictionary

	var canonical_views: Array = [
		{
			"label": "[View] Cosmo-Mesa & Jimjam Caravan Town Hero Vista",
			"raw_name": "Overview",
			"eye": Vector3(-38.0, 29.0, 326.0),
			"target": Vector3(2.0, 42.0, 20.0),
			"day": 45.0,
			"hour": 15.4,
		},
		{
			"label": "[View] Karavan-Peṭ Jimjam Kit Bazaar & Tavern Avenue",
			"raw_name": "Caravan Town",
			"eye": Vector3(4.5, 13.5, 274.0),
			"target": Vector3(-8.0, 11.0, 185.0),
			"day": 45.0,
			"hour": 15.6,
		},
		{
			"label": "[View] Royal Pass Jimjam Courtyard Caravanserai",
			"raw_name": "Caravanserai",
			"eye": Vector3(-6.0, 16.5, 234.0),
			"target": Vector3(44.0, 11.5, 234.0),
			"day": 45.0,
			"hour": 15.6,
		},
		{
			"label": "[View] Natural Mesa Crown — Residence Halls & Central Tower",
			"raw_name": "Residence Halls",
			"eye": Vector3(-24.0, 35.5, 44.0),
			"target": Vector3(-8.0, 44.0, 2.0),
			"day": 45.0,
			"hour": 15.2,
		},
		{
			"label": "[View] Kaunṭavan Hōḷ — Scholars' Residence (Interior)",
			"raw_name": "Scholars Interior",
			"eye": Vector3(-35.6, 30.45, 8.8),
			"target": Vector3(-45.0, 30.1, 7.4),
			"day": 45.0,
			"hour": 15.2,
		},
		{
			"label": "[View] Grand Ephemeris Library (Jamṭōkku Frieze)",
			"raw_name": "Library Exterior",
			"eye": Vector3(-19.2, 31.8, -15.2),
			"target": Vector3(-27.8, 32.8, -25.4),
			"day": 45.0,
			"hour": 14.8,
		},
		{
			"label": "[View] Grand Ephemeris Library (Longsong-Grade Interior)",
			"raw_name": "Grand Library",
			"eye": Vector3(-25.8, 30.55, -23.4),
			"target": Vector3(-32.8, 30.65, -30.2),
			"day": 45.0,
			"hour": 14.8,
		},
		{
			"label": "[View] Sanctuary of the Six Moons (Suspended Lunar Rood)",
			"raw_name": "Ceremonial Sanctuary",
			"eye": Vector3(26.2, 30.55, -22.6),
			"target": Vector3(33.4, 30.35, -29.2),
			"day": 45.0,
			"hour": 16.2,
		},
		{
			"label": "[View] East Mesa Rim — Walk-Up Lunar Synod Refractor",
			"raw_name": "Lunar Telescope",
			"eye": Vector3(38.5, 30.2, -16.8),
			"target": Vector3(52.0, 33.0, -9.5),
			"day": 45.0,
			"hour": 22.8,
		},
		{
			"label": "[View] Grand Orrery Rotunda (Interior)",
			"raw_name": "Grand Orrery Hall",
			"eye": Vector3(0.0, 35.0, 16.0),
			"target": Vector3(0.0, 40.2, -4.0),
			"day": 45.0,
			"hour": 14.4,
		},
		{
			"label": "[View] Raja's Eye Summit Great Refractor",
			"raw_name": "Summit Observatory",
			"eye": Vector3(-32.0, 86.0, 34.0),
			"target": Vector3(2.0, 80.0, -2.0),
			"day": 45.0,
			"hour": 15.8,
		},
		{
			"label": "[View] Mesa-Foot Contact Spring & Stepwell Kund",
			"raw_name": "Contact Spring Kund",
			"eye": Vector3(26.0, 9.2, 118.0),
			"target": Vector3(38.0, 4.2, 98.5),
			"day": 45.0,
			"hour": 15.0,
		},
		{
			"label": "[View] Pilgrim Forecourt & Mesa Cliff Stairway",
			"raw_name": "Pilgrim Forecourt",
			"eye": Vector3(18.0, 10.5, 110.0),
			"target": Vector3(-1.0, 38.0, 18.0),
			"day": 45.0,
			"hour": 17.8,
		},
		{
			"label": "[View] Moonrise & Giant Silhouette",
			"raw_name": "Moonrise silhouette",
			"eye": Vector3(-88.0, 18.0, 122.0),
			"target": Vector3(8.0, 68.0, -8.0),
			"day": float(mn_al["day"]),
			"hour": float(mn_al["hour"]),
		},
		{
			"label": "[View] Total Solar-Giant Eclipse (Syzygy)",
			"raw_name": "Total Eclipse",
			"eye": Vector3(-48.0, 52.0, -42.0),
			"target": Vector3(30.0, 96.0, -20.0),
			"day": float(ec_al["day"]),
			"hour": float(ec_al["hour"]),
		},
		{
			"label": "[View] Solstice Sunset Alignment",
			"raw_name": "Solstice Sunset",
			"eye": Vector3(-56.0, 44.0, 24.0),
			"target": Vector3(-92.0, 48.0, 46.0),
			"day": float(ws_al["day"]),
			"hour": float(ws_al["hour"]),
		},
	]
	for cv_v: Variant in canonical_views:
		poi_list.append(cv_v as Dictionary)

	# Register all 6 Telescopes (4 Summit Great Telescopes + 2 Walk-Up Terrace Moon Refractors!) as Eyepiece Stations
	for tel_v: Variant in celestial.telescopes:
		var tel: Dictionary = tel_v as Dictionary
		eyepiece_stations.append({
			"id": str(tel["id"]),
			"name": str(tel["name"]),
			"kind_tag": "TELESCOPE",
			"node": tel["eyepiece_node"] as Node3D,
			"walk_pos": tel.get("walk_station_pos", Vector3.ZERO) as Vector3,
			"source": tel,
			"fov_deg": float(tel.get("fov_deg", 15.0)),
		})

	# Register all 7 Aligned Helical Observation-Minarets as both POIs & Eyepiece Stations!
	for min_v: Variant in celestial.minarets:
		var mrec: Dictionary = min_v as Dictionary
		var bpos: Vector3 = mrec["base_pos"] as Vector3
		var tpos: Vector3 = mrec["top_pos"] as Vector3
		var outward: Vector3 = Vector3(bpos.x, 0.0, bpos.z).normalized()
		var side_v: Vector3 = Vector3(-outward.z, 0.0, outward.x)
		poi_list.append({
			"label": "[Minaret] %s" % str(mrec["name"]),
			"raw_name": str(mrec["id"]),
			"eye": bpos + outward * 24.0 + side_v * 18.0 + Vector3(0.0, 16.0, 0.0),
			"target": (bpos + tpos) * 0.5 + Vector3(0.0, 3.0, 0.0),
			"day": float(mrec["preset_day"]),
			"hour": float(mrec["preset_hour"]),
		})
		eyepiece_stations.append({
			"id": str(mrec["id"]),
			"name": str(mrec["name"]),
			"kind_tag": "MINARET ALIDADE",
			"node": mrec["eyepiece_node"] as Node3D,
			"walk_pos": mrec.get("walk_station_pos", tpos) as Vector3,
			"source": mrec,
			"fov_deg": float(mrec.get("fov_deg", 18.0)),
		})


func _setup_ui() -> void:
	host_ui = KratorHostUI.new()
	host_ui.name = "HostUI"
	add_child(host_ui)
	host_ui.btn_ride.visible = false

	host_ui.set_custom_cases([
		{"label": "All Tiers — Skywatch Priory & Caravan Town", "path": "Overview"},
		{"label": "Kāravān-Pēt — Outer-Gate Caravan & Service Town", "path": "Caravan Town"},
		{"label": "Tier I — Scholars' & Visitors' Residence Halls", "path": "Residence Halls"},
		{"label": "Tier II — Grand Library & Ceremonial Sanctuary", "path": "Grand Library"},
		{"label": "Tier III — Walkable Grand Orrery Rotunda", "path": "Grand Orrery Hall"},
		{"label": "Tier IV — Summit Great Telescopes (+3,949 m)", "path": "Summit Observatory"},
		{"label": "7 Aligned Helical Observation-Minarets", "path": "minaret_giant"},
	], "Overview")
	host_ui.set_custom_pois(poi_list)

	host_ui.case_selected.connect(_on_tier_selected)
	host_ui.poi_selected.connect(_on_poi_selected)
	host_ui.walk_toggled.connect(func(on: bool) -> void: _set_walk_mode(on))
	host_ui.first_person_toggled.connect(func(on: bool) -> void: _set_first_person(on))
	host_ui.ground_requested.connect(_drop_to_ground)
	host_ui.speed_selected.connect(func(m: float) -> void: speed_mult = m)
	host_ui.tool_changed.connect(func(_t: String) -> void:
		_inspect_locked = false
		_refresh_detail_panel()
	)
	host_ui.pin_action.connect(_on_pin_action)
	host_ui.layer_toggled.connect(_on_layer_toggled)
	host_ui.gi_toggled.connect(_on_gi_toggled)
	host_ui.hour_changed.connect(func(h: float) -> void:
		sky.hour = fposmod(h, 24.0)
		sky._update()
	)
	host_ui.clock_rate_selected.connect(func(rv: float) -> void: clock_rate = rv)
	host_ui.poly_action.connect(_on_poly_action)
	host_ui.gallery_requested.connect(func() -> void: KratorGalleryNav.return_to_gallery(get_tree()))
	host_ui.minimap_picked.connect(_on_minimap_picked)
	host_ui.btn_copy_cam.pressed.connect(_copy_view_json)
	host_ui.btn_copy_xz.pressed.connect(_copy_xz_json)

	# Row 1: Observatory Native Controls (Eyepiece `T`, Sightlines `B`, Doors `O`/`E`, Lighting `L`, Minarets, Labels)
	var r_obs := HBoxContainer.new()
	r_obs.add_theme_constant_override("separation", 4)
	host_ui.left_body.add_child(r_obs)
	r_obs.add_child(KratorHostUI._tag_lbl("Observatory:"))

	btn_eyepiece = KratorHostUI._make_btn("Eyepiece: Off (T)", "Look directly through the 4 Great Telescopes & 7 Aligned Minaret Alidades (T)")
	btn_eyepiece.pressed.connect(func() -> void: cycle_eyepiece(1))
	r_obs.add_child(btn_eyepiece)

	btn_sightlines = KratorHostUI._make_btn("Alignments (B)", "Show / hide live celestial alignment rays from all 7 Minarets & 4 Telescopes (B)", true)
	btn_sightlines.toggled.connect(func(on: bool) -> void: set_sightlines_visible(on))
	r_obs.add_child(btn_sightlines)

	btn_doors_all = KratorHostUI._make_btn("Doors: Shut (O)", "Open or shut all Grand Orrery Rotunda brass portals (O)", true)
	btn_doors_all.toggled.connect(func(on: bool) -> void: set_all_doors_open(on))
	r_obs.add_child(btn_doors_all)

	btn_door_near = KratorHostUI._make_btn("Door (E)", "Toggle nearest door (E)")
	btn_door_near.pressed.connect(func() -> void: toggle_nearest_door())
	r_obs.add_child(btn_door_near)

	btn_light_mode = KratorHostUI._make_btn("Light: Auto (L)", "Cycle lighting mode: Auto -> Electrified -> Flame/Lantern -> Off (L)")
	btn_light_mode.pressed.connect(func() -> void: cycle_lighting_mode())
	r_obs.add_child(btn_light_mode)

	btn_minarets = KratorHostUI._make_btn("Minarets", "Show / hide the 7 Aligned Observation-Minarets & Skybridges", true)
	btn_minarets.button_pressed = true
	btn_minarets.toggled.connect(func(on: bool) -> void:
		minarets_visible = on
		minarets_root.visible = on
	)
	r_obs.add_child(btn_minarets)

	btn_placards = KratorHostUI._make_btn("Labels", "Show / hide floating 3D landmark & alignment placards", true)
	btn_placards.button_pressed = false
	btn_placards.toggled.connect(func(on: bool) -> void:
		placards_visible = on
		placards_root.visible = on
	)
	r_obs.add_child(btn_placards)

	# Row 2: Jimjam Astrological Almanac & Sacred Celestial Date Setter!
	var r_alm := HBoxContainer.new()
	r_alm.add_theme_constant_override("separation", 4)
	host_ui.left_body.add_child(r_alm)
	r_alm.add_child(KratorHostUI._tag_lbl("Almanac:"))

	almanac_opt = OptionButton.new()
	almanac_opt.custom_minimum_size = Vector2(248.0, 22.0)
	almanac_opt.add_theme_font_size_override("font_size", 11)
	almanac_opt.tooltip_text = "Jump to astrologically significant Jimjam dates (LORE.md §6.14) to observe the 6 Moons & Giant through the telescopes!"
	almanac_opt.add_item("— Select Sacred Astrological Date —", 0)
	for ai: int in celestial.astrological_dates.size():
		var ad: Dictionary = celestial.astrological_dates[ai] as Dictionary
		almanac_opt.add_item(str(ad["label"]), ai + 1)
	almanac_opt.item_selected.connect(func(sel_idx: int) -> void:
		if sel_idx >= 1:
			apply_astrological_date_by_index(sel_idx - 1)
	)
	r_alm.add_child(almanac_opt)

	var b_prev_d := KratorHostUI._make_btn("< Day", "Step 1 day earlier in the 91-day Count")
	b_prev_d.pressed.connect(func() -> void: step_calendar_days(-1.0))
	r_alm.add_child(b_prev_d)

	var b_next_d := KratorHostUI._make_btn("Day >", "Step 1 day forward in the 91-day Count (watch Vīkku & Tarṭīn orbit!)")
	b_next_d.pressed.connect(func() -> void: step_calendar_days(1.0))
	r_alm.add_child(b_next_d)

	var b_day := KratorHostUI._make_btn("Golden Day", "Clear sunlit mountain-crown light (Day 45, 15:24)")
	b_day.pressed.connect(func() -> void: apply_clock_preset(45.0, 15.4))
	r_alm.add_child(b_day)

	# Row 3: One-Click Astrological Event Quick-Jump Buttons + Live Jamṭōkku Count Readout
	var r_ep := HBoxContainer.new()
	r_ep.add_theme_constant_override("separation", 4)
	host_ui.left_body.add_child(r_ep)
	r_ep.add_child(KratorHostUI._tag_lbl("Sacred Sky:"))

	var quick_ids: Array = [
		["double_dark", "🌑 Double Dark"],
		["full_concordance", "🌕 Full 6-Moons"],
		["day_transit", "🔥 Day Transit"],
		["hidden_child", "🌒 Hidden Child"],
		["total_eclipse", "🌘 Total Eclipse"],
		["new_fire_solstice", "☀️ New-Fire Solstice"],
	]
	for q_pair: Array in quick_ids:
		var qid: String = str(q_pair[0])
		var qlbl: String = str(q_pair[1])
		var qb := KratorHostUI._make_btn(qlbl, "Set sky clock to " + qlbl)
		qb.pressed.connect(func() -> void: apply_astrological_date_by_id(qid))
		r_ep.add_child(qb)

	almanac_readout_lbl = Label.new()
	almanac_readout_lbl.add_theme_font_size_override("font_size", 11)
	almanac_readout_lbl.add_theme_color_override("font_color", Color(0.96, 0.84, 0.50))
	host_ui.left_body.add_child(almanac_readout_lbl)

	status_line_lbl = Label.new()
	status_line_lbl.add_theme_font_size_override("font_size", 10)
	status_line_lbl.add_theme_color_override("font_color", Color(0.76, 0.70, 0.58))
	host_ui.left_body.add_child(status_line_lbl)
	_refresh_status_line()
	_populate_minimap()


func _setup_reticle_overlay() -> void:
	# 1. Walk-Up Proximity Prompt (`[Press E or Click] Peer through Telescope — Moons in View`)
	walkup_prompt_panel = PanelContainer.new()
	walkup_prompt_panel.name = "WalkupTelescopePrompt"
	walkup_prompt_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	walkup_prompt_panel.offset_left = -380.0
	walkup_prompt_panel.offset_right = 380.0
	walkup_prompt_panel.offset_top = -76.0
	walkup_prompt_panel.offset_bottom = -24.0
	walkup_prompt_panel.visible = false
	var wsb := StyleBoxFlat.new()
	wsb.bg_color = Color(0.10, 0.06, 0.05, 0.90)
	wsb.border_color = Color(0.94, 0.76, 0.32, 0.95)
	wsb.set_border_width_all(2)
	wsb.set_corner_radius_all(6)
	wsb.content_margin_left = 12
	wsb.content_margin_right = 12
	wsb.content_margin_top = 6
	wsb.content_margin_bottom = 6
	walkup_prompt_panel.add_theme_stylebox_override("panel", wsb)
	host_ui.add_child(walkup_prompt_panel)

	walkup_prompt_btn = Button.new()
	walkup_prompt_btn.flat = true
	walkup_prompt_btn.add_theme_font_size_override("font_size", 13)
	walkup_prompt_btn.add_theme_color_override("font_color", Color(1.0, 0.90, 0.56))
	walkup_prompt_btn.pressed.connect(func() -> void:
		if _near_telescope_idx >= 0:
			enter_telescope_station(_near_telescope_idx, true)
	)
	walkup_prompt_panel.add_child(walkup_prompt_btn)

	# 2. Full-Screen Optical Eyepiece Overlay (Brass Reticle Canvas + Moon Target Selector Bar + Telemetry!)
	reticle_ctrl = Control.new()
	reticle_ctrl.name = "EyepieceReticle"
	reticle_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	reticle_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reticle_ctrl.visible = false
	host_ui.add_child(reticle_ctrl)

	eyepiece_canvas = SkywatchEyepieceCanvas.new()
	eyepiece_canvas.name = "BrassReticleCanvas"
	eyepiece_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	eyepiece_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eyepiece_canvas.set("cam", cam)
	reticle_ctrl.add_child(eyepiece_canvas)

	var tbar_panel := PanelContainer.new()
	tbar_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	tbar_panel.offset_left = -490.0
	tbar_panel.offset_right = 490.0
	tbar_panel.offset_top = -156.0
	tbar_panel.offset_bottom = -92.0
	var tsb := StyleBoxFlat.new()
	tsb.bg_color = Color(0.08, 0.06, 0.05, 0.88)
	tsb.border_color = Color(0.76, 0.58, 0.24, 0.85)
	tsb.set_border_width_all(1)
	tsb.set_corner_radius_all(5)
	tsb.content_margin_left = 8
	tsb.content_margin_right = 8
	tsb.content_margin_top = 3
	tsb.content_margin_bottom = 3
	tbar_panel.add_theme_stylebox_override("panel", tsb)
	reticle_ctrl.add_child(tbar_panel)

	var tvbox := VBoxContainer.new()
	tvbox.add_theme_constant_override("separation", 3)
	tbar_panel.add_child(tvbox)

	var tbar := HBoxContainer.new()
	tbar.alignment = BoxContainer.ALIGNMENT_CENTER
	tbar.add_theme_constant_override("separation", 4)
	tvbox.add_child(tbar)
	tbar.add_child(KratorHostUI._tag_lbl("Moons:"))

	var target_specs: Array = [
		["visible_moons", "Moons in View"],
		["giant", "Giant"],
		["day", "Ḍē (Day)"],
		["two-day", "Ṭū-Ḍē"],
		["four-day", "Fōr-Ḍē"],
		["week", "Vīkku (7d)"],
		["thirteen", "Tarṭīn (13d)"],
		["companion", "Companion"],
		["eclipse", "Sun/Eclipse"],
	]
	for ts_pair: Array in target_specs:
		var tk: String = str(ts_pair[0])
		var tlbl: String = str(ts_pair[1])
		var tb := KratorHostUI._make_btn(tlbl, "Aim telescope at " + tlbl)
		tb.pressed.connect(func() -> void: set_eyepiece_target(tk))
		tbar.add_child(tb)

	var b_exit_ep := KratorHostUI._make_btn("Step Back (Esc)", "Step away from the eyepiece back to Walker / Camera")
	b_exit_ep.pressed.connect(func() -> void: exit_eyepiece())
	tbar.add_child(b_exit_ep)

	var pbar := HBoxContainer.new()
	pbar.alignment = BoxContainer.ALIGNMENT_CENTER
	pbar.add_theme_constant_override("separation", 4)
	tvbox.add_child(pbar)
	pbar.add_child(KratorHostUI._tag_lbl("Planets:"))

	var planet_specs_ui: Array = [
		["veil", "Vēlu · Veil"],
		["rust", "Rastu & Sinḍar (Double)"],
		["crown", "Kraun · Crown"],
		["frost", "Furostu · Frost (Ringed)"],
		["ash", "Āshu · Ash"],
		["wanderer", "Vanḍiraru · Wanderer"],
	]
	for ps_pair: Array in planet_specs_ui:
		var pk: String = str(ps_pair[0])
		var plbl: String = str(ps_pair[1])
		var pb := KratorHostUI._make_btn(plbl, "Aim telescope at sister planet " + plbl)
		pb.pressed.connect(func() -> void: set_eyepiece_target(pk))
		pbar.add_child(pb)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -460.0
	panel.offset_right = 460.0
	panel.offset_top = -88.0
	panel.offset_bottom = -16.0
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.05, 0.04, 0.90)
	sb.border_color = Color(0.88, 0.68, 0.28, 0.92)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", sb)
	reticle_ctrl.add_child(panel)

	reticle_lbl = Label.new()
	reticle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle_lbl.add_theme_font_size_override("font_size", 12)
	reticle_lbl.add_theme_color_override("font_color", Color(0.98, 0.90, 0.66))
	panel.add_child(reticle_lbl)


func _populate_minimap() -> void:
	var mm: KratorMinimap = host_ui.minimap
	if mm == null:
		return
	mm.clear()
	if host_ui.minimap_title != null:
		host_ui.minimap_title.text = "SKYWATCH SUMMIT (+3,817.3 m)"
	mm.set_frame(-220.0, 220.0, -180.0, 315.0)

	# Summit elevation backdrop
	var gsz: int = 96
	var simg := Image.create(gsz, gsz, false, Image.FORMAT_RGBA8)
	for iy: int in range(gsz):
		var wz: float = lerpf(-180.0, 315.0, (float(iy) + 0.5) / float(gsz))
		for ix: int in range(gsz):
			var wx: float = lerpf(-220.0, 220.0, (float(ix) + 0.5) / float(gsz))
			var h: float = height_at(wx, wz)
			var t: float = clampf((h + 24.0) / 115.0, 0.0, 1.0)
			var c := Color(0.14, 0.26, 0.14).lerp(Color(0.56, 0.36, 0.24), pow(t, 0.75))
			if int(floorf(h / 12.0)) % 2 == 0:
				c = c.lightened(0.05)
			simg.set_pixel(ix, iy, c)
	mm.relief_img = simg
	mm.relief_tex = ImageTexture.create_from_image(simg)
	mm.relief_frame = [-220.0, 220.0, -180.0, 315.0]

	# Main Processional & Caravan Highway
	mm.add_strip(Vector2(0.0, 62.0), Vector2(0.0, 300.0), 10.0, {"tag": "road", "name": "Royal Processional & Caravan Highway", "y": 2.0})
	mm.add_strip(Vector2(-48.0, 204.0), Vector2(48.0, 204.0), 6.0, {"tag": "road", "name": "North Bazaar Cross-Lane", "y": 2.0})
	mm.add_strip(Vector2(-48.0, 246.0), Vector2(48.0, 246.0), 6.0, {"tag": "road", "name": "South Bazaar Cross-Lane", "y": 2.0})

	# Summit-Spring Stream & Plunge Pools
	for i: int in range(24):
		var x0: float = lerpf(-180.0, 180.0, float(i) / 24.0)
		var x1: float = lerpf(-180.0, 180.0, float(i + 1) / 24.0)
		mm.add_strip(Vector2(x0, SkywatchTerrainFlora.river_center_z(x0)), Vector2(x1, SkywatchTerrainFlora.river_center_z(x1)), 18.0, {"tag": "water", "name": "Summit-Spring Stream", "y": 1.0})

	mm.add_disc(64.5, -6.0, 14.5, {"tag": "water", "name": "East Cascade Plunge Pool", "y": 2.0})
	mm.add_disc(-64.5, -2.0, 13.5, {"tag": "water", "name": "West Cascade Plunge Pool", "y": 2.0})

	# Central Spire Megastructure Tiers & Distinct Program Wings (widened generous paths!)
	mm.add_disc(0.0, 0.0, 52.0, {"tag": "building", "name": "Tier I Residence Cloisters", "y": 4.0})
	mm.add_disc(-33.0, 8.0, 9.5, {"tag": "arcology", "name": "Kaunṭavan Hōḷ — Scholars' Residence", "y": 4.5})
	mm.add_disc(33.0, 10.0, 9.5, {"tag": "arcology", "name": "Gesṭu-Van Hōḷ — Visitors' Residence", "y": 4.5})
	mm.add_disc(0.0, 0.0, 40.0, {"tag": "building", "name": "Tier II Library & Sanctuary Terrace", "y": 5.0})
	mm.add_disc(-15.5, -20.0, 8.5, {"tag": "arcology", "name": "Grand Ephemeris Library", "y": 5.5})
	mm.add_disc(0.0, 25.5, 8.5, {"tag": "arcology", "name": "Sanctuary of the Six Moons", "y": 5.5})
	mm.add_disc(32.5, 13.5, 3.2, {"tag": "arcology", "name": "Lunar Synod Walk-Up Refractor", "y": 5.8})
	mm.add_disc(0.0, 0.0, 27.6, {"tag": "arcology", "name": "Grand Orrery Rotunda", "y": 6.0})
	mm.add_disc(0.0, 0.0, 18.0, {"tag": "arcology", "name": "Raja's Eye Summit Observatory", "y": 8.0})
	mm.add_disc(0.0, 81.5, 22.0, {"tag": "floor", "name": "Pilgrim Forecourt & Sacred Hearth", "y": 3.0})

	# Outer-Gate Caravan & Service Town (`Kāravān-Pēt`)
	mm.add_disc(34.0, 228.0, 15.0, {"tag": "arcology", "name": "Royal Pass Caravanserai", "y": 3.5})
	for tw_b: Array in [[-24.0, 218.0, "Chai & Caravan Inn"], [23.0, 184.0, "Brass & Optics Guild"], [-22.0, 184.0, "Goldroot Apothecary"], [31.0, 268.0, "Bonded Granary"], [-26.0, 258.0, "Artesian Hammam"]]:
		mm.add_disc(float(tw_b[0]), float(tw_b[1]), 7.5, {"tag": "building", "name": str(tw_b[2]), "y": 3.2})

	# 7 Skybridges & 7 Aligned Observation-Minarets!
	for min_v: Variant in celestial.minarets:
		var mrec: Dictionary = min_v as Dictionary
		var bp: Vector3 = mrec["base_pos"] as Vector3
		mm.add_strip(Vector2.ZERO, Vector2(bp.x, bp.z), 4.2, {"tag": "road", "name": str(mrec["name"]) + " Skybridge", "y": 5.0})
		mm.add_disc(bp.x, bp.z, 8.5, {"tag": "arcology", "name": str(mrec["name"]), "id": str(mrec["id"]), "y": 9.0})

	mm.add_label(0.0, -4.0, "Raja's Eye Spire", {"col": Color(1.0, 0.92, 0.65), "size": 10})
	mm.add_label(-14.0, -24.0, "Library", {"col": Color(0.75, 0.95, 0.95), "size": 8})
	mm.add_label(0.0, 26.0, "Sanctuary", {"col": Color(1.0, 0.88, 0.55), "size": 8})
	mm.add_label(0.0, 82.0, "Hearth Court", {"col": Color(0.95, 0.85, 0.72), "size": 9})
	mm.add_label(0.0, 154.0, "Natural Arch", {"col": Color(0.78, 0.92, 0.78), "size": 9})
	mm.add_label(0.0, 226.0, "Karavan-Pet Town", {"col": Color(1.0, 0.86, 0.62), "size": 9})
	mm.reset_view()


func _apply_initial_view_and_cli() -> void:
	if not poi_list.is_empty():
		jump_to_poi_dict(poi_list[0] as Dictionary)

	if _cli_poi != "":
		jump_to_poi_by_name(_cli_poi)
	if _cli_has_eye:
		_pose_camera_look(_cli_eye, _cli_at)
	if _cli_cam_str != "":
		_apply_cam_csv(_cli_cam_str)
	if _cli_day > -9000.0:
		sky.day = _cli_day
	if _cli_hour >= 0.0:
		sky.hour = fposmod(_cli_hour, 24.0)
	sky._update()

	if _cli_astro_date != "":
		apply_astrological_date_by_id(_cli_astro_date)
	if _cli_lighting != "":
		set_lighting_mode(_cli_lighting)
	if _cli_doors != "":
		set_all_doors_open(_cli_doors == "open" or _cli_doors == "1" or _cli_doors == "true", true)
	if _cli_sightlines >= 0:
		set_sightlines_visible(_cli_sightlines == 1)
	if _cli_eyepiece != "":
		activate_eyepiece_by_name(_cli_eyepiece)
	if _cli_moon_target != "":
		set_eyepiece_target(_cli_moon_target)
	if _cli_hide_ui and host_ui != null:
		host_ui.set_chrome_visible(false)
		_sync_eyepiece_ui()

	if not _batch_jobs.is_empty():
		_batch_idx = 0
		_apply_batch_job(_batch_jobs[0] as Dictionary)


func jump_to_poi_by_name(query: String) -> bool:
	var q: String = query.strip_edges().to_lower()
	for i: int in poi_list.size():
		var pd: Dictionary = poi_list[i] as Dictionary
		var lbl: String = str(pd.get("label", "")).to_lower()
		var rn: String = str(pd.get("raw_name", "")).to_lower()
		if rn == q or lbl == q or lbl.contains(q) or rn.contains(q):
			jump_to_poi_dict(pd)
			if host_ui != null and host_ui.poi_opt != null:
				host_ui._syncing = true
				host_ui.poi_opt.select(i + 1)
				host_ui._syncing = false
			return true
	return false


func jump_to_poi_dict(pd: Dictionary) -> void:
	exit_eyepiece()
	var eye: Vector3 = pd.get("eye", Vector3(-26.0, 14.5, 208.0)) as Vector3
	var target: Vector3 = pd.get("target", Vector3(0.0, 62.0, 0.0)) as Vector3
	_pose_camera_look(eye, target)
	if pd.has("day") and _cli_day < -9000.0:
		sky.day = float(pd["day"])
	if pd.has("hour") and _cli_hour < 0.0:
		sky.hour = float(pd["hour"])
	sky._update()


func apply_clock_preset(day_val: float, hour_val: float) -> void:
	clock_rate = 0.0
	sky.day = day_val
	sky.hour = fposmod(hour_val, 24.0)
	sky._update()
	var st_now: Dictionary = sky.get("state") as Dictionary if sky.get("state") is Dictionary else {}
	celestial.update_all(st_now, _atm_clock, 1.0)
	_refresh_status_line()


func step_calendar_days(delta_days: float) -> void:
	var new_day: float = sky.day + delta_days
	var use_h: float = sky.hour
	# When observing a specific moon (such as Four-Day!) day-to-day in the eyepiece, track its unocculted night transit!
	if eyepiece_idx >= 0 and SkywatchCelestial.MOON_LORE.has(_ep_target_override):
		use_h = celestial.solve_best_moon_hour(_ep_target_override, new_day, sky.hour)
	apply_clock_preset(new_day, use_h)


func apply_astrological_date_by_index(idx: int) -> Dictionary:
	if idx < 0 or idx >= celestial.astrological_dates.size():
		return {}
	var ad: Dictionary = celestial.astrological_dates[idx] as Dictionary
	apply_clock_preset(float(ad["day"]), float(ad["hour"]))
	if almanac_opt != null:
		almanac_opt.select(idx + 1)
	if eyepiece_idx >= 0:
		set_eyepiece_target(str(ad.get("focus", "visible_moons")))
	return ad


func apply_astrological_date_by_id(date_id: String) -> Dictionary:
	var q: String = date_id.strip_edges().to_lower()
	for i: int in celestial.astrological_dates.size():
		var ad: Dictionary = celestial.astrological_dates[i] as Dictionary
		if str(ad["id"]).to_lower() == q or str(ad["short"]).to_lower().contains(q) or str(ad["label"]).to_lower().contains(q):
			return apply_astrological_date_by_index(i)
	return {}


func find_nearest_telescope_station(world_p: Vector3, max_horiz: float = 5.2, max_vert: float = 3.5) -> int:
	var best_i: int = -1
	var best_d: float = max_horiz
	for i: int in eyepiece_stations.size():
		var est: Dictionary = eyepiece_stations[i] as Dictionary
		var wp: Vector3 = est.get("walk_pos", Vector3.ZERO) as Vector3
		if wp == Vector3.ZERO:
			continue
		if absf(world_p.y - wp.y) > max_vert:
			continue
		var hd: float = Vector2(world_p.x - wp.x, world_p.z - wp.z).length()
		if hd < best_d:
			best_d = hd
			best_i = i
	return best_i


func enter_telescope_station(station_idx: int, preserve_walk: bool = true) -> bool:
	if station_idx < 0 or station_idx >= eyepiece_stations.size():
		return false
	if eyepiece_idx < 0:
		_return_to_walk_mode = walk_mode and preserve_walk
	eyepiece_idx = station_idx
	_ep_pan_az = 0.0
	_ep_pan_alt = 0.0
	var est: Dictionary = eyepiece_stations[station_idx] as Dictionary
	var src: Dictionary = est["source"] as Dictionary
	var def_k: String = str(src.get("target_kind", "visible_moons"))
	# When a walker walks up to look through a telescope, default to framing whatever moons are in view!
	if preserve_walk and def_k in ["giant", "moons", "visible_moons"]:
		_ep_target_override = "visible_moons"
	else:
		_ep_target_override = def_k
	var st_cur: Dictionary = sky.get("state") as Dictionary if (sky != null and sky.get("state") is Dictionary) else {}
	var res_t: Dictionary = celestial.resolve_live_target_dir(_ep_target_override, st_cur)
	_ep_zoom_fov = float(res_t.get("fov_deg", est.get("fov_deg", 16.0)))
	if walker_mesh != null:
		walker_mesh.visible = false
	_sync_eyepiece_ui()
	return true


func enter_nearest_walkup_telescope(max_dist: float = 5.4) -> bool:
	var ref_p: Vector3 = walker.global_position if walk_mode else cam.global_position
	var idx: int = find_nearest_telescope_station(ref_p, max_dist, 3.8)
	if idx >= 0:
		return enter_telescope_station(idx, walk_mode)
	return false


func set_eyepiece_target(target_key: String, auto_advance_hour: bool = true) -> void:
	_ep_target_override = target_key
	_ep_pan_az = 0.0
	_ep_pan_alt = 0.0
	if auto_advance_hour and sky != null:
		if SkywatchCelestial.PLANET_BY_KEY.has(target_key):
			var pl_now: Array = celestial.compute_planets_state(sky.day, sky.hour)
			var pidx: int = int(SkywatchCelestial.PLANET_BY_KEY[target_key])
			var pr_now: Dictionary = pl_now[pidx] as Dictionary
			var st_chk: Dictionary = sky.get("state") as Dictionary if sky.get("state") is Dictionary else {}
			var sun_alt_chk: float = float(st_chk.get("sunAlt", 15.0))
			var req_s: float = -1.5 if pidx == 0 else (-4.0 if pidx <= 3 else -9.0)
			if float(pr_now.get("alt_deg", -10.0)) < 7.5 or sun_alt_chk > req_s:
				var best_clk: Vector2 = celestial.solve_best_planet_clock(target_key, sky.day)
				sky.day = best_clk.x
				sky.hour = fposmod(best_clk.y, 24.0)
				sky._update()
				celestial.compute_planets_state(sky.day, sky.hour)
		elif SkywatchCelestial.MOON_LORE.has(target_key):
			var st_mchk: Dictionary = sky.get("state") as Dictionary if sky.get("state") is Dictionary else {}
			var rep_m: Dictionary = celestial.get_visible_moons_report(st_mchk)
			var m_vis_good: bool = false
			for ve_v: Variant in (rep_m.get("visible", []) as Array):
				var ve: Dictionary = ve_v as Dictionary
				if str(ve.get("key", "")) == target_key and float(ve.get("alt_deg", 0.0)) > 8.0 and float(st_mchk.get("sunAlt", 10.0)) < -2.0:
					m_vis_good = true
					break
			if not m_vis_good:
				var best_mh: float = celestial.solve_best_moon_hour(target_key, sky.day, sky.hour)
				sky.hour = fposmod(best_mh, 24.0)
				sky._update()
	var st_cur: Dictionary = sky.get("state") as Dictionary if (sky != null and sky.get("state") is Dictionary) else {}
	var res_t: Dictionary = celestial.resolve_live_target_dir(target_key, st_cur)
	if res_t.has("fov_deg"):
		_ep_zoom_fov = float(res_t["fov_deg"])
	elif target_key == "giant":
		_ep_zoom_fov = 28.0
	elif target_key == "eclipse":
		_ep_zoom_fov = 35.0
	_sync_sky_planets_and_fourday()


func _sync_sky_planets_and_fourday() -> Array:
	if sky == null or sky.mat == null or celestial == null:
		return []
	var smat: ShaderMaterial = sky.mat
	var day_cont: float = sky.day + sky.hour / 24.0
	smat.set_shader_parameter("uDayCount", day_cont)

	var pl_arr: Array = celestial.compute_planets_state(sky.day, sky.hour)
	var tel_mag_on: bool = (eyepiece_idx >= 0 and _ep_zoom_fov < 12.0)
	smat.set_shader_parameter("uPlanetMag", 80.0 if tel_mag_on else 1.0)

	var dirs := PackedVector3Array()
	var lights := PackedVector3Array()
	var rads := PackedFloat32Array()
	var mags := PackedFloat32Array()
	for pv: Variant in pl_arr:
		var pd: Dictionary = pv as Dictionary
		dirs.append(pd["dir"] as Vector3)
		lights.append(pd["light"] as Vector3)
		rads.append(float(pd["tel_rad"]) if tel_mag_on else float(pd["phys_rad"]))
		mags.append(float(pd["mag_w"]))
	smat.set_shader_parameter("uPlanetDir", dirs)
	smat.set_shader_parameter("uPlanetL", lights)
	smat.set_shader_parameter("uPlanetR", rads)
	smat.set_shader_parameter("uPlanetMagV", mags)
	return pl_arr


func set_sightlines_visible(on: bool) -> void:
	celestial.sightlines_visible = on
	if celestial.sightlines_root != null:
		celestial.sightlines_root.visible = on
	if btn_sightlines != null:
		btn_sightlines.set_pressed_no_signal(on)
	if on:
		var st: Dictionary = sky.get("state") as Dictionary if sky.get("state") is Dictionary else {}
		celestial.update_all(st, _atm_clock, 1.0)


func cycle_eyepiece(step_dir: int = 1) -> void:
	if eyepiece_stations.is_empty():
		return
	var next_i: int = eyepiece_idx + step_dir
	if next_i >= eyepiece_stations.size() or next_i < 0:
		exit_eyepiece()
		return
	enter_telescope_station(next_i, walk_mode)


func activate_eyepiece_by_name(q_raw: String) -> bool:
	var q: String = q_raw.strip_edges().to_lower()
	if q == "off" or q == "none":
		exit_eyepiece()
		return true
	for i: int in eyepiece_stations.size():
		var st: Dictionary = eyepiece_stations[i] as Dictionary
		if str(st["id"]).to_lower().contains(q) or str(st["name"]).to_lower().contains(q):
			return enter_telescope_station(i, walk_mode)
	return false


func exit_eyepiece() -> void:
	var was_active: bool = eyepiece_idx >= 0
	eyepiece_idx = -1
	_ep_target_override = ""
	_ep_pan_az = 0.0
	_ep_pan_alt = 0.0
	if cam != null:
		cam.fov = 66.0
	if was_active and _return_to_walk_mode and walker != null:
		walk_mode = true
		if walker_mesh != null:
			walker_mesh.visible = not first_person
		if host_ui != null and host_ui.btn_walk != null:
			host_ui.btn_walk.set_pressed_no_signal(true)
	_return_to_walk_mode = false
	_sync_eyepiece_ui()


func _sync_eyepiece_ui() -> void:
	var active: bool = eyepiece_idx >= 0 and eyepiece_idx < eyepiece_stations.size()
	if reticle_ctrl != null:
		# Keep brass reticle & moon labels visible in eyepiece mode unless `--hide-ui` explicitly suppressed all HUD!
		reticle_ctrl.visible = active and (not _cli_hide_ui) and (host_ui == null or host_ui.chrome_visible)
	if walkup_prompt_panel != null and active:
		walkup_prompt_panel.visible = false
	if btn_eyepiece != null:
		if active:
			btn_eyepiece.text = "Eyepiece %d/%d (T)" % [eyepiece_idx + 1, eyepiece_stations.size()]
		else:
			btn_eyepiece.text = "Eyepiece: Off (T)"


func set_all_doors_open(open_on: bool, instant: bool = false) -> void:
	doors_all_open = open_on
	KratorKitDoors.set_all_open(door_rig, 1.0 if open_on else 0.0, instant)
	if btn_doors_all != null:
		btn_doors_all.set_pressed_no_signal(open_on)
		btn_doors_all.text = "Doors: Open (O)" if open_on else "Doors: Shut (O)"
	_refresh_status_line()


func toggle_nearest_door(max_dist: float = 12.0) -> Dictionary:
	var ref_pos: Vector3 = walker.global_position + Vector3(0.0, 1.1, 0.0) if walk_mode else cam.global_position
	var toggled: Dictionary = KratorKitDoors.toggle_nearest(door_rig, ref_pos, max_dist)
	_refresh_status_line()
	return toggled


func set_lighting_mode(mode_name: String) -> void:
	var m: String = mode_name.strip_edges().to_lower()
	if m == "flame" or m == "lantern":
		m = "traditional"
	if not LIGHTING_CYCLE.has(m):
		m = "auto"
	lighting_mode = m
	if btn_light_mode != null:
		var pretty: String = "Auto"
		if m == "electrified":
			pretty = "Electrified"
		elif m == "traditional":
			pretty = "Flame/Lantern"
		elif m == "off":
			pretty = "Off"
		btn_light_mode.text = "Light: %s (L)" % pretty
	var sa: float = _current_sun_alt_rad()
	mat_lib.update_time_of_day(sa, lighting_mode == "off")
	var cpos_l: Vector3 = cam.global_position if cam != null else Vector3(0.0, 12.0, 220.0)
	_active_lights_count = citadel_builder.update_lighting(sa, _atm_clock, lighting_mode) + town_builder.update_lighting(cpos_l, sa, lighting_mode, _atm_clock)
	_refresh_status_line()


func cycle_lighting_mode() -> void:
	var idx: int = LIGHTING_CYCLE.find(lighting_mode)
	set_lighting_mode(LIGHTING_CYCLE[(idx + 1) % LIGHTING_CYCLE.size()])


func _refresh_status_line() -> void:
	if status_line_lbl == null:
		return
	status_line_lbl.text = "Summit: +%.1f m ASL | %d Walkable Halls | %d Town Bldgs | %d Telescopes | %d Minarets | %d Priests & Folk" % [
		SkywatchCelestial.SUMMIT_DATUM_ASL,
		int(stats["walkable_chambers"]),
		int(stats["town_buildings"]),
		int(stats["telescopes"]),
		int(stats["minarets"]),
		int(stats["priests_and_scholars"]) + int(stats["townsfolk"]),
	]


func _pose_camera_look(eye: Vector3, target: Vector3) -> void:
	if walk_mode:
		_set_walk_mode(false)
	cam.global_position = eye
	var diff: Vector3 = target - eye
	if diff.length_squared() < 1e-4:
		diff = Vector3(0.0, 0.0, -1.0)
	var dn: Vector3 = diff.normalized()
	pitch = clampf(asin(clampf(dn.y, -0.99, 0.99)), -1.48, 1.48)
	yaw = atan2(-dn.x, -dn.z)
	cam.rotation = Vector3(pitch, yaw, 0.0)


func _apply_cam_csv(csv: String) -> void:
	var p: PackedStringArray = csv.split(",")
	if p.size() >= 3:
		if walk_mode:
			_set_walk_mode(false)
		cam.global_position = Vector3(float(p[0]), float(p[1]), float(p[2]))
		if p.size() >= 4:
			yaw = -deg_to_rad(float(p[3]))
		if p.size() >= 5:
			pitch = deg_to_rad(float(p[4]))
		cam.rotation = Vector3(pitch, yaw, 0.0)


func _on_tier_selected(poi_key: String) -> void:
	jump_to_poi_by_name(poi_key)


func _on_poi_selected(pd: Dictionary) -> void:
	jump_to_poi_dict(pd)


func _set_walk_mode(on: bool) -> void:
	exit_eyepiece()
	walk_mode = on
	if host_ui != null and host_ui.btn_walk != null:
		host_ui.btn_walk.set_pressed_no_signal(on)
	if on:
		var drop_xz := Vector2(cam.global_position.x, cam.global_position.z)
		var surface_y: float = _raycast_floor_y(drop_xz.x, drop_xz.y, cam.global_position.y + 8.0)
		walker.global_position = Vector3(drop_xz.x, surface_y + 0.15, drop_xz.y)
		walker.velocity = Vector3.ZERO
		_vel_y = 0.0
		walker_mesh.visible = not first_person
	else:
		walker_mesh.visible = false
		_walk_target_active = false


func _set_first_person(fp: bool) -> void:
	first_person = fp
	if host_ui != null and host_ui.btn_fp != null:
		host_ui._syncing = true
		host_ui.btn_fp.button_pressed = fp
		host_ui.btn_fp.text = "1st Person (V)" if fp else "3rd Person (V)"
		host_ui._syncing = false
	if walker_mesh != null:
		walker_mesh.visible = walk_mode and (not fp)


func _drop_to_ground() -> void:
	exit_eyepiece()
	if has_pin:
		if walk_mode:
			walker.global_position = pin_pos + Vector3(0.0, 0.2, 0.0)
			walker.velocity = Vector3.ZERO
		else:
			_pose_camera_look(pin_pos + Vector3(0.0, 6.0, 12.0), pin_pos + Vector3(0.0, 1.5, 0.0))
		return
	var cx: float = walker.global_position.x if walk_mode else cam.global_position.x
	var cz: float = walker.global_position.z if walk_mode else cam.global_position.z
	var sy: float = _raycast_floor_y(cx, cz, (walker.global_position.y if walk_mode else cam.global_position.y) + 25.0)
	if walk_mode:
		walker.global_position = Vector3(cx, sy + 0.15, cz)
		walker.velocity = Vector3.ZERO
	else:
		cam.global_position = Vector3(cx, sy + 1.72, cz)


func _raycast_floor_y(x: float, z: float, from_y: float) -> float:
	var w3d: World3D = get_world_3d()
	if w3d != null:
		var q := PhysicsRayQueryParameters3D.create(Vector3(x, maxf(from_y, 145.0), z), Vector3(x, -60.0, z))
		q.exclude = [walker.get_rid()]
		var hit: Dictionary = w3d.direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			return (hit["position"] as Vector3).y
	return height_at(x, z)


func _on_layer_toggled(layer_name: String, on: bool) -> void:
	if layer_name == "flora":
		flora_visible = on
		flora_root.visible = on
	elif layer_name == "buildings":
		buildings_visible = on
		citadel_root.visible = on
		if town_root != null:
			town_root.visible = on
		people_root.visible = on


func _on_gi_toggled(on: bool) -> void:
	sdfgi_on = on
	if sky != null and sky.env != null:
		sky.env.sdfgi_enabled = on
		sky.env.sdfgi_use_occlusion = true


func _on_pin_action(act: String) -> void:
	if act == "clear":
		has_pin = false
		pin_node.visible = false
		_walk_target_active = false
	elif act == "fly" and has_pin:
		_pose_camera_look(pin_pos + Vector3(0.0, 8.0, 15.0), pin_pos + Vector3(0.0, 1.5, 0.0))
	elif act == "walk" and has_pin:
		if not walk_mode:
			_set_walk_mode(true)
		_walk_target_xz = Vector2(pin_pos.x, pin_pos.z)
		_walk_target_active = true


func _place_pin(p: Vector3) -> void:
	has_pin = true
	pin_pos = p
	pin_node.global_position = p
	pin_node.visible = true
	_refresh_detail_panel()


func _on_poly_action(act: String) -> void:
	if act == "undo" and not poly_pts.is_empty():
		poly_pts.pop_back()
		_rebuild_poly_visuals()
	elif act == "clear":
		poly_pts.clear()
		_rebuild_poly_visuals()
	elif act == "copy":
		var rows: Array = []
		for pt: Vector3 in poly_pts:
			rows.append([snappedf(pt.x, 0.01), snappedf(pt.y, 0.01), snappedf(pt.z, 0.01)])
		DisplayServer.clipboard_set(JSON.stringify(rows))
	_refresh_detail_panel()


func _rebuild_poly_visuals() -> void:
	for ch: Node in poly_node.get_children():
		ch.queue_free()
	for pt: Vector3 in poly_pts:
		var sp := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.42
		sm.height = 0.84
		sp.mesh = sm
		sp.position = pt + Vector3(0.0, 0.42, 0.0)
		sp.material_override = mat_lib.get_mat("orrery_sun")
		poly_node.add_child(sp)


func _on_minimap_picked(world_xz: Vector2, shift_held: bool, _rec: Dictionary = {}) -> void:
	var sy: float = _raycast_floor_y(world_xz.x, world_xz.y, 150.0)
	var p := Vector3(world_xz.x, sy, world_xz.y)
	_place_pin(p)
	if shift_held:
		if not walk_mode:
			_set_walk_mode(true)
		_walk_target_xz = world_xz
		_walk_target_active = true
	else:
		if walk_mode:
			walker.global_position = p + Vector3(0.0, 0.2, 0.0)
			walker.velocity = Vector3.ZERO
		else:
			_pose_camera_look(p + Vector3(0.0, 16.0, 26.0), p + Vector3(0.0, 4.0, 0.0))


func _copy_view_json() -> void:
	var d: Vector3 = -cam.global_transform.basis.z
	var at_p: Vector3 = cam.global_position + d * 40.0
	DisplayServer.clipboard_set(JSON.stringify({
		"eye": [snappedf(cam.global_position.x, 0.1), snappedf(cam.global_position.y, 0.1), snappedf(cam.global_position.z, 0.1)],
		"at": [snappedf(at_p.x, 0.1), snappedf(at_p.y, 0.1), snappedf(at_p.z, 0.1)],
		"day": snappedf(sky.day, 0.1),
		"hour": snappedf(sky.hour, 0.01),
	}))
	if host_ui != null:
		host_ui.flash_copied()


func _copy_xz_json() -> void:
	var p: Vector3 = pin_pos if has_pin else cam.global_position
	DisplayServer.clipboard_set("[%.1f, %.1f]" % [p.x, p.z])


func _refresh_detail_panel() -> void:
	if host_ui == null:
		return
	if host_ui.active_tool == "inspect" and not _last_inspect.is_empty():
		host_ui.set_detail_text(str(_last_inspect.get("title", "INSPECTOR")), str(_last_inspect.get("body", "")), false)
	elif host_ui.active_tool == "poly" and not poly_pts.is_empty():
		var dist_m: float = 0.0
		for i: int in range(poly_pts.size() - 1):
			dist_m += poly_pts[i].distance_to(poly_pts[i + 1])
		host_ui.set_detail_text("3D MEASURE (%d pts)" % poly_pts.size(), "Path Length: %.2f m" % dist_m, true)
	elif has_pin:
		host_ui.set_detail_text("CURSOR PIN", "World: x=%.1f  y=%.2f  z=%.1f\nASL:   +%.1f m" % [
			pin_pos.x, pin_pos.y, pin_pos.z, SkywatchCelestial.SUMMIT_DATUM_ASL + pin_pos.y
		], false)
	else:
		host_ui.detail_panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			match ke.keycode:
				KEY_F2:
					KratorGalleryNav.return_to_gallery(get_tree())
				KEY_H:
					if host_ui != null:
						host_ui.set_chrome_visible(not host_ui.chrome_visible)
						_sync_eyepiece_ui()
				KEY_F:
					_set_walk_mode(not walk_mode)
				KEY_V:
					_set_first_person(not first_person)
				KEY_G:
					_drop_to_ground()
				KEY_T:
					cycle_eyepiece(-1 if ke.shift_pressed else 1)
				KEY_ESCAPE:
					if eyepiece_idx >= 0:
						exit_eyepiece()
				KEY_B:
					set_sightlines_visible(not celestial.sightlines_visible)
				KEY_O:
					set_all_doors_open(not doors_all_open)
				KEY_E:
					if eyepiece_idx >= 0:
						exit_eyepiece()
					elif walk_mode and enter_nearest_walkup_telescope():
						pass
					elif not Input.is_key_pressed(KEY_W) and not Input.is_key_pressed(KEY_S):
						toggle_nearest_door()
				KEY_BRACKETLEFT:
					step_calendar_days(-1.0)
				KEY_BRACKETRIGHT:
					step_calendar_days(1.0)
				KEY_L:
					cycle_lighting_mode()
				KEY_I:
					if host_ui != null:
						host_ui.set_active_tool("" if host_ui.active_tool == "inspect" else "inspect")
						_inspect_locked = false
						_refresh_detail_panel()
				KEY_C:
					if host_ui != null:
						host_ui.set_active_tool("" if host_ui.active_tool == "pin" else "pin")
				KEY_P:
					if host_ui != null:
						host_ui.set_active_tool("" if host_ui.active_tool == "poly" else "poly")
						_refresh_detail_panel()
				KEY_M:
					if host_ui != null:
						host_ui.toggle_minimap()

	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_dragging_look = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			_dragging_pan = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_press_pos = mb.position
				if mb.double_click:
					var hit_d: Dictionary = _raycast_screen(mb.position)
					if not hit_d.is_empty():
						var hp: Vector3 = hit_d["position"] as Vector3
						_place_pin(hp)
						if mb.shift_pressed:
							if not walk_mode:
								_set_walk_mode(true)
							_walk_target_xz = Vector2(hp.x, hp.z)
							_walk_target_active = true
				else:
					_dragging_look = true
			else:
				_dragging_look = false
				if mb.position.distance_to(_press_pos) < 5.0:
					_handle_short_left_click(mb.position)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			if eyepiece_idx >= 0:
				_ep_zoom_fov = clampf(_ep_zoom_fov * 0.84, 1.0, 52.0)
			elif walk_mode and not first_person:
				tp_dist = clampf(tp_dist - 0.7, 2.0, 18.0)
			elif not walk_mode and eyepiece_idx < 0:
				cam.global_position += (-cam.global_transform.basis.z) * (8.0 * speed_mult)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			if eyepiece_idx >= 0:
				_ep_zoom_fov = clampf(_ep_zoom_fov * 1.19, 1.0, 52.0)
			elif walk_mode and not first_person:
				tp_dist = clampf(tp_dist + 0.7, 2.0, 18.0)
			elif not walk_mode and eyepiece_idx < 0:
				cam.global_position -= (-cam.global_transform.basis.z) * (8.0 * speed_mult)

	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _dragging_look and eyepiece_idx >= 0:
			var slew_scale: float = (_ep_zoom_fov / 66.0) * 0.16
			_ep_pan_az = wrapf(_ep_pan_az + mm.relative.x * slew_scale, -180.0, 180.0)
			_ep_pan_alt = clampf(_ep_pan_alt - mm.relative.y * slew_scale, -45.0, 45.0)
		elif _dragging_look and eyepiece_idx < 0:
			yaw -= mm.relative.x * 0.0032
			pitch = clampf(pitch - mm.relative.y * 0.0032, -1.50, 1.50)
		elif _dragging_pan and not walk_mode and eyepiece_idx < 0:
			var r_v: Vector3 = cam.global_transform.basis.x
			var u_v: Vector3 = cam.global_transform.basis.y
			cam.global_position += (-r_v * mm.relative.x + u_v * mm.relative.y) * (0.16 * speed_mult)


func _handle_short_left_click(screen_pos: Vector2) -> void:
	if cam != null and eyepiece_idx < 0:
		# Allow clicking a walk-up telescope directly to peer through it!
		var click_hit: Dictionary = _raycast_screen(screen_pos)
		if not click_hit.is_empty():
			var hp_tel: Vector3 = click_hit["position"] as Vector3
			var near_hit_tel: int = find_nearest_telescope_station(hp_tel, 3.2, 4.2)
			if near_hit_tel >= 0:
				var ref_viewer: Vector3 = walker.global_position if walk_mode else cam.global_position
				if ref_viewer.distance_to(hp_tel) < 11.0:
					enter_telescope_station(near_hit_tel, walk_mode)
					return
		var ro: Vector3 = cam.project_ray_origin(screen_pos)
		var rd: Vector3 = cam.project_ray_normal(screen_pos)
		var hit_door: Dictionary = KratorKitDoors.toggle_nearest(door_rig, cam.global_position, 0.0, ro, rd)
		if not hit_door.is_empty():
			_refresh_status_line()
			return
	if host_ui == null:
		return
	if host_ui.active_tool == "pin":
		var h: Dictionary = _raycast_screen(screen_pos)
		if not h.is_empty():
			_place_pin(h["position"] as Vector3)
	elif host_ui.active_tool == "poly":
		var h2: Dictionary = _raycast_screen(screen_pos)
		if not h2.is_empty():
			poly_pts.append(h2["position"] as Vector3)
			_rebuild_poly_visuals()
			_refresh_detail_panel()
	elif host_ui.active_tool == "inspect":
		var pick_res: Dictionary = _run_inspector_pick(screen_pos)
		if bool(pick_res.get("hit", false)):
			_last_inspect = pick_res
			_inspect_locked = true
			_refresh_detail_panel()


func _raycast_screen(screen_pos: Vector2) -> Dictionary:
	var w3d: World3D = get_world_3d()
	if w3d == null or cam == null:
		return {}
	var orig: Vector3 = cam.project_ray_origin(screen_pos)
	var dir: Vector3 = cam.project_ray_normal(screen_pos)
	var q := PhysicsRayQueryParameters3D.create(orig, orig + dir * 3000.0)
	q.exclude = [walker.get_rid()]
	return w3d.direct_space_state.intersect_ray(q)


func _run_inspector_pick(screen_pos: Vector2) -> Dictionary:
	return KratorObjectInspector.pick(
		get_viewport(),
		cam,
		screen_pos,
		[citadel_root, town_root, minarets_root, terrain_root, flora_root, water_root],
		{
			"exclude_rids": [walker.get_rid()],
			"placed_lots": placed_lots,
			"height_fn": Callable(self, "height_at"),
			"ground_label": "Skywatch Summit Crown (+3,817.3 m ASL, Scale Model 5.1 High Point)",
			"ground_tags": "role:summit · polity:Jimjam · pin:772.4,468.0 · 360deg-negative-horizon",
		}
	)


func _current_sun_alt_rad() -> float:
	if sky != null and sky.state is Dictionary and (sky.state as Dictionary).get("sunDir") is Vector3:
		var sd: Vector3 = (sky.state as Dictionary)["sunDir"] as Vector3
		return asin(clampf(sd.y, -1.0, 1.0))
	return 0.45


func _physics_process(dt: float) -> void:
	if not walk_mode or walker == null or eyepiece_idx >= 0:
		return

	var in_vec := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		in_vec.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		in_vec.y -= 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		in_vec.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		in_vec.x += 1.0

	if in_vec.length_squared() > 0.01:
		_walk_target_active = false
		in_vec = in_vec.normalized()

	var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var rgt := Vector3(cos(yaw), 0.0, -sin(yaw))
	var wish: Vector3 = fwd * in_vec.y + rgt * in_vec.x

	if _walk_target_active:
		var to_t := Vector2(_walk_target_xz.x - walker.global_position.x, _walk_target_xz.y - walker.global_position.z)
		if to_t.length() < 1.1:
			_walk_target_active = false
		else:
			var tn: Vector2 = to_t.normalized()
			wish = Vector3(tn.x, 0.0, tn.y)
			yaw = atan2(-tn.x, -tn.y)

	var run_boost: float = 1.85 if Input.is_key_pressed(KEY_SHIFT) else 1.0
	var spd: float = 6.4 * speed_mult * run_boost

	if walker.is_on_floor():
		_vel_y = -0.5
		if Input.is_key_pressed(KEY_SPACE):
			_vel_y = 6.6
	else:
		_vel_y = maxf(_vel_y - 20.0 * dt, -42.0)

	# Smooth kinematic stair-stepping ONLY on steep vertical curbs/steps (>54 deg), never bunny-hopping on ramps!
	var step_h: float = 0.65
	var horiz_move: Vector3 = wish * spd * dt
	if walker.is_on_floor() and horiz_move.length_squared() > 1e-6:
		var kcol: KinematicCollision3D = walker.move_and_collide(horiz_move, true)
		if kcol != null and kcol.get_normal().y < 0.58:
			var up_xf: Transform3D = walker.global_transform.translated(Vector3(0.0, step_h, 0.0))
			if not walker.test_move(up_xf, horiz_move):
				walker.global_position.y += step_h * 0.65

	walker.velocity = Vector3(wish.x * spd, _vel_y, wish.z * spd)
	walker.move_and_slide()
	walker_mesh.rotation.y = yaw


func _process(dt: float) -> void:
	_atm_clock += dt

	if clock_rate > 0.0 and sky != null:
		sky.hour = fposmod(sky.hour + (clock_rate * dt) / 3600.0, 24.0)
		sky._update()

	# Step live celestial tracking, Sister Planets, Four-Day dynamic clouds, Mechanical Orrery, Doors & Lighting!
	var st: Dictionary = sky.get("state") as Dictionary if (sky != null and sky.get("state") is Dictionary) else {}
	var live_planets: Array = _sync_sky_planets_and_fourday()
	celestial.update_all(st, _atm_clock, 1.0)
	KratorKitDoors.tick(door_rig, dt)

	var moon_rep: Dictionary = celestial.get_visible_moons_report(st)
	var vis_moons: Array = moon_rep["visible"] as Array
	if almanac_readout_lbl != null and sky != null:
		almanac_readout_lbl.text = "Jamṭōkku Almanac: %s  |  %s" % [
			celestial.format_jamtokku_date(sky.day, sky.hour),
			str(moon_rep["summary"]),
		]

	var sun_alt: float = _current_sun_alt_rad()
	mat_lib.update_time_of_day(sun_alt, lighting_mode == "off")
	var cpos_tick: Vector3 = cam.global_position if cam != null else Vector3(0.0, 12.0, 220.0)
	_active_lights_count = citadel_builder.update_lighting(sun_alt, _atm_clock, lighting_mode) + town_builder.update_lighting(cpos_tick, sun_alt, lighting_mode, _atm_clock)

	# Walk-up telescope proximity check!
	if walk_mode and eyepiece_idx < 0 and walker != null:
		_near_telescope_idx = find_nearest_telescope_station(walker.global_position, 5.2, 3.6)
		if walkup_prompt_panel != null:
			var show_p: bool = (_near_telescope_idx >= 0) and (not _cli_hide_ui) and (host_ui == null or host_ui.chrome_visible)
			walkup_prompt_panel.visible = show_p
			if show_p and walkup_prompt_btn != null:
				var stn_d: Dictionary = eyepiece_stations[_near_telescope_idx] as Dictionary
				walkup_prompt_btn.text = "🔭 [Press E or Click] Look through %s\n%s" % [
					str(stn_d["name"]),
					str(moon_rep["summary"]),
				]
	else:
		_near_telescope_idx = -1
		if walkup_prompt_panel != null:
			walkup_prompt_panel.visible = false

	# Camera update: Optical Eyepiece Mode vs Walk Mode vs Free-Fly Mode
	if eyepiece_idx >= 0 and eyepiece_idx < eyepiece_stations.size():
		var est: Dictionary = eyepiece_stations[eyepiece_idx] as Dictionary
		var ep_node: Node3D = est["node"] as Node3D
		var src: Dictionary = est["source"] as Dictionary
		var use_tkind: String = _ep_target_override if _ep_target_override != "" else str(src.get("target_kind", "visible_moons"))
		var res_aim: Dictionary = celestial.resolve_live_target_dir(use_tkind, st)
		var base_dir: Vector3 = (res_aim.get("dir", src.get("current_dir", Vector3(0.8, 0.4, -0.4))) as Vector3).normalized()
		var base_aa: Vector2 = SkywatchCelestial.dir_to_az_alt(base_dir)
		var final_az: float = fposmod(base_aa.x + _ep_pan_az, 360.0)
		var final_alt: float = clampf(base_aa.y + _ep_pan_alt, 1.5, 85.0)
		var aim_d: Vector3 = SkywatchCelestial.az_alt_to_dir(final_az, final_alt)

		# Slew physical telescope dome/barrel to match the observer's live eyepiece aim!
		var dpiv_n: Node3D = src.get("dome_pivot", src.get("alidade_pivot", null)) as Node3D
		var bpiv_n: Node3D = src.get("barrel_pivot", src.get("alidade_tube", null)) as Node3D
		if dpiv_n != null:
			dpiv_n.rotation.y = -deg_to_rad(final_az)
		if bpiv_n != null:
			bpiv_n.rotation.x = deg_to_rad(final_alt)

		if ep_node != null:
			cam.global_position = ep_node.global_position + aim_d * 0.65
			cam.look_at(cam.global_position + aim_d * 100.0, Vector3.UP)
			cam.fov = _ep_zoom_fov

		if eyepiece_canvas != null:
			eyepiece_canvas.set("cam", cam)
			eyepiece_canvas.set("visible_moons", vis_moons)
			eyepiece_canvas.set("visible_planets", live_planets)
			eyepiece_canvas.set("giant_dir", (st.get("giantDir", Vector3.ZERO) as Vector3).normalized() if st.has("giantDir") else Vector3.ZERO)
			eyepiece_canvas.set("giant_lit_pct", int(round(float(st.get("giantLit", 0.5)) * 100.0)))
			eyepiece_canvas.queue_redraw()

		if reticle_lbl != null:
			var mag_x: float = 66.0 / maxf(_ep_zoom_fov, 1.0)
			reticle_lbl.text = "⊕ %s — %s  |  %s\n%s\nAz %.1f°  Alt %+.1f°  |  %.1f× Magnification (FOV %.1f° · Drag: Slew · Wheel: Zoom · [ / ]: Step Day · Esc/E: Step Back)" % [
				str(est["kind_tag"]),
				str(est["name"]),
				celestial.format_jamtokku_date(sky.day, sky.hour),
				str(res_aim.get("desc", moon_rep["summary"])),
				final_az,
				final_alt,
				mag_x,
				cam.fov,
			]
	elif walk_mode and walker != null:
		var head_pos: Vector3 = walker.global_position + Vector3(0.0, 1.62, 0.0)
		if first_person:
			cam.global_position = head_pos
			cam.rotation = Vector3(pitch, yaw, 0.0)
		else:
			var back_dir := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)).normalized()
			cam.global_position = head_pos + back_dir * tp_dist
			cam.rotation = Vector3(pitch, yaw, 0.0)
	else:
		var fly := Vector3.ZERO
		var cb: Basis = cam.global_transform.basis
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			fly += -cb.z
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			fly += cb.z
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			fly += -cb.x
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			fly += cb.x
		if Input.is_key_pressed(KEY_E):
			fly += Vector3.UP
		if Input.is_key_pressed(KEY_Q):
			fly += Vector3.DOWN
		if fly.length_squared() > 0.001:
			var boost: float = 2.6 if Input.is_key_pressed(KEY_SHIFT) else 1.0
			cam.global_position += fly.normalized() * (40.0 * speed_mult * boost * dt)
		cam.rotation = Vector3(pitch, yaw, 0.0)

	# Host UI Telemetry & Minimap sync
	if host_ui != null:
		host_ui.sync_standalone_state("SKYWATCH PRIORY (+3,817 m)", sky.hour, clock_rate, sdfgi_on, has_pin)
		var gy: float = height_at(cam.global_position.x, cam.global_position.z)
		var cam_asl: float = SkywatchCelestial.SUMMIT_DATUM_ASL + cam.global_position.y
		var extra_s: String = "ASL:    +%.1f m (gnd %+.1f m) | Active Lamps & Braziers: %d" % [cam_asl, gy, _active_lights_count]
		host_ui.coords_lbl.text = KratorHostUI.format_standalone_coords(cam, gy, pin_pos if has_pin else null, extra_s)

		if host_ui.minimap != null:
			var ref_p: Vector3 = walker.global_position if walk_mode else cam.global_position
			var f_dir: Vector3 = -cam.global_transform.basis.z
			host_ui.minimap.has_viewer = true
			host_ui.minimap.viewer_xz = Vector2(ref_p.x, ref_p.z)
			host_ui.minimap.viewer_dir = Vector2(f_dir.x, f_dir.z).normalized() if Vector2(f_dir.x, f_dir.z).length() > 1e-4 else Vector2(0.0, -1.0)
			host_ui.minimap.has_pin = has_pin
			host_ui.minimap.pin_xz = Vector2(pin_pos.x, pin_pos.z)
			host_ui.minimap.queue_redraw()

		if host_ui.active_tool == "inspect" and host_ui.chrome_visible:
			var mpos: Vector2 = get_viewport().get_mouse_position()
			var hov: Dictionary = _run_inspector_pick(mpos)
			if bool(hov.get("hit", false)):
				host_ui.set_tooltip(str(hov.get("tooltip", "")), mpos)
				if not _inspect_locked:
					_last_inspect = hov
					_refresh_detail_panel()
			else:
				host_ui.hide_tooltip()

	if _shot_path != "" or _batch_idx >= 0:
		_shot_frames += 1
		if _shot_frames >= 8:
			_capture_current_shot()


func _apply_batch_job(job: Dictionary) -> void:
	_shot_frames = 0
	exit_eyepiece()
	if job.has("hide_ui"):
		host_ui.set_chrome_visible(not bool(job["hide_ui"]))
	if job.has("poi"):
		jump_to_poi_by_name(str(job["poi"]))
	if job.has("eye") and job.has("at") and job["eye"] is Array and job["at"] is Array:
		var ea: Array = job["eye"] as Array
		var aa: Array = job["at"] as Array
		if ea.size() >= 3 and aa.size() >= 3:
			_pose_camera_look(Vector3(float(ea[0]), float(ea[1]), float(ea[2])), Vector3(float(aa[0]), float(aa[1]), float(aa[2])))
	if job.has("cam"):
		_apply_cam_csv(str(job["cam"]))
	if job.has("day"):
		sky.day = float(job["day"])
	if job.has("hour"):
		sky.hour = fposmod(float(job["hour"]), 24.0)
	if job.has("astro_date"):
		apply_astrological_date_by_id(str(job["astro_date"]))
	sky._update()
	var st_j: Dictionary = sky.get("state") as Dictionary if sky.get("state") is Dictionary else {}
	celestial.update_all(st_j, _atm_clock, 1.0)
	if job.has("lighting"):
		set_lighting_mode(str(job["lighting"]))
	else:
		var sa_j: float = _current_sun_alt_rad()
		mat_lib.update_time_of_day(sa_j, lighting_mode == "off")
		_active_lights_count = citadel_builder.update_lighting(sa_j, _atm_clock, lighting_mode)
	if job.has("doors"):
		set_all_doors_open(str(job["doors"]) == "open", true)
	if job.has("sightlines"):
		set_sightlines_visible(bool(job["sightlines"]))
	else:
		set_sightlines_visible(false)
	if job.has("eyepiece"):
		activate_eyepiece_by_name(str(job["eyepiece"]))
	if job.has("moon_target"):
		set_eyepiece_target(str(job["moon_target"]), not job.has("hour"))
	if job.has("fov"):
		_ep_zoom_fov = float(job["fov"])
	if job.has("show_reticle") and reticle_ctrl != null:
		reticle_ctrl.visible = bool(job["show_reticle"])
	if job.has("placards"):
		placards_visible = bool(job["placards"])
		placards_root.visible = placards_visible


func _capture_current_shot() -> void:
	var target_path: String = _shot_path
	if _batch_idx >= 0 and _batch_idx < _batch_jobs.size():
		var jb: Dictionary = _batch_jobs[_batch_idx] as Dictionary
		target_path = str(jb.get("out", ""))

	if target_path != "":
		var abs_out: String = target_path
		if target_path.begins_with("res://") or target_path.begins_with("user://"):
			abs_out = ProjectSettings.globalize_path(target_path)
		DirAccess.make_dir_recursive_absolute(abs_out.get_base_dir())
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png(abs_out)
			print("Saved Skywatch GPU screenshot: ", abs_out)

	if _batch_idx >= 0:
		_batch_idx += 1
		if _batch_idx < _batch_jobs.size():
			_apply_batch_job(_batch_jobs[_batch_idx] as Dictionary)
			return
	get_tree().quit(0)
