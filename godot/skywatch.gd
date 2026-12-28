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
const KratorUnderwaterFx := preload("res://krator/underwater_fx.gd")
const KratorInteractPrompt := preload("res://krator/interact_prompt.gd")
const KI := preload("res://krator/interact/kinteract.gd")
const KInput := preload("res://krator/interact/kinput.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KratorNpcTalk := preload("res://krator/npc_talk.gd")
const SkywatchSimLayerScript := preload("res://skywatch/sw_sim_layer.gd")
const LoadScreen := preload("res://krator/load_screen.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KratorPlayerAvatarScript := PlayerAvatar
const KPortraitCam := preload("res://krator/portrait_cam.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const InventoryWindow := preload("res://krator/items/inventory_window.gd")
const TradeWindow := preload("res://krator/items/trade_window.gd")
const EquipmentWindow := preload("res://krator/items/equipment_window.gd")
const BiomeTestbedGrassScript := preload("res://krator/biome_testbed_grass.gd")
const KratorWeatherFxScript := preload("res://krator/weather_fx.gd")
const KratorHeroStationRigScript := preload("res://krator/hero_station_rig.gd")

const LIGHTING_CYCLE: Array[String] = ["auto", "electrified", "traditional", "off"]
const WEATHER_MODES: Array[String] = ["auto", "clear", "rain", "storm", "fog", "snow"]

var repo_root: String = ""
var sky: Node3D = null
var host_ui: KratorHostUI = null
var _portrait_cam: Node = null
var _item_thumbs: Node = null
var _inv_win: PanelContainer = null
var _trade_win: PanelContainer = null   # the player at a shop (krator/items/trade_window.gd), opened by a shopkeeper's Trade
var _eq_win: PanelContainer = null
var _blank_tex: Texture2D = null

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
var clock_rate: float = KGamePace.one_x()   # game seconds a real second: the one clock's 1x (a game day in 72 real minutes)
@export var enable_placeholder_crowd: bool = true

var _atm_clock: float = 0.0
var _active_lights_count: int = 0
var _underwater_fx: Node = null
var _interact_hud: CanvasLayer = null
var _picker: RefCounted = null
var sim_crowd: Node3D = null
var sim_layer: Node3D = null
var polities: KSimWorldPolities = null
var governance: KSimGovernance = null
var polity_hud: KSimPolityHud = null
var _npc_talk: CanvasLayer = null
var _last_sky_update_h: float = -999.0
var _last_sky_update_d: float = -99999.0
var _cached_planets: Array = []
var _cached_moon_rep: Dictionary = {}

# Walker & Camera
var walker: CharacterBody3D = null
var hazard_world: KHazardWorld = null
var walker_mesh: MeshInstance3D = null
var avatar_rig: PlayerAvatar.WalkerAvatarRig = null
var grass_sward_node: Node3D = null
var weather_fx_node: Node3D = null
var snow_particles: GPUParticles3D = null
var weather_mode: String = "auto"
var _weather_btns: Dictionary = {}
var cam: Camera3D = null
var walk_mode: bool = true
var first_person: bool = true
var speed_mult: float = 1.0
var yaw: float = 0.0
var pitch: float = -0.12
var tp_dist: float = 5.5
var _vel_y: float = 0.0
var _dragging_look: bool = false
var _dragging_pan: bool = false
var _lmb_down_look: bool = false
var _mouse_captured_for_drag: bool = false
var _drag_saved_mouse_pos: Vector2 = Vector2.ZERO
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

# Cursor Pin, Selection Status Window, Inspector & Polygon Measure
var has_pin: bool = false
var pin_pos: Vector3 = Vector3.ZERO
var pin_node: Node3D = null
var poly_pts: Array[Vector3] = []
var poly_node: Node3D = null
var _inspect_locked: bool = false
var _last_inspect: Dictionary = {}
var _selected_target: Dictionary = {}
var _selection_ring: MeshInstance3D = null
var _status_refresh_acc: float = 99.0

# UI Buttons
var btn_eyepiece: Button = null
var btn_sightlines: Button = null
var btn_doors_all: Button = null
var btn_door_near: Button = null
var btn_light_mode: Button = null
var btn_minarets: Button = null
var btn_placards: Button = null
var btn_sim_hud: Button = null
var sim_hud_panel: PanelContainer = null
var sim_hud_lbl: Label = null
var sim_hud_open: bool = false
var _sim_ui_acc: float = 99.0
var _hud_light_acc: float = 99.0
var _last_lit_sun_alt: float = -99.0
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
var _cli_weather: String = ""
var _cli_third_person: bool = false
var moot_barter_panel: PanelContainer = null
var moot_barter_lbl: Label = null
var moot_barter_btn: Button = null
var _open_moot_slab_idx: int = -1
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


## The steps the place is built in: [id, what the loading screen calls it, its share of the whole (the seconds it took on
## the owner's machine, windowed on the RTX lane, 2026-12-01: 116 s in all)]. Started as the game's scene (from the home screen, or as the main scene)
## they are done one a frame behind the loading screen; a test or a shot that instances the scene itself gets them all
## at once in _ready, as before.
const LOAD_STEPS := [
	["sky", "The sky and its clock", 2.1],
	["materials", "Materials and textures", 0.7],
	["terrain", "The mesa, the lake and the pass: land, water, trees", 7.0],
	["citadel", "The Priory: the citadel, its minarets and instruments", 17.2],
	["town", "Karavan-Pet: houses, stalls, walls and gates", 26.7],
	["batch", "Doors hung, and the masonry gathered into batches", 2.7],
	["crowd", "The figures the townsfolk are drawn with", 11.0],
	["sim", "The town's people, stores, carts and caravans", 21.1],
	["walker", "You, and the camera", 4.3],
	["weather", "Weather", 0.2],
	["ui", "Places of note, eyepieces and the screens", 0.5],
	["view", "The first look", 0.1],
]
var loading: bool = false                  # the place is still being built behind the loading screen
signal loaded()
var _cli_load_shot: String = ""            # --load-shot=<png>: the loading screen pictured part way (step 5)
var _cli_perf_s: float = 0.0               # --perf-after-load=<s>: once loaded, the frame rate each second for this long, then quit


func _ready() -> void:
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	_parse_cli_args()
	_setup_polity_governance()
	if _wants_load_screen():
		_load_staged()
		return
	for st: Array in LOAD_STEPS:
		_load_step(str(st[0]))


func _setup_polity_governance() -> void:
	polities = KSimWorldPolities.build_canonical_world()
	governance = polities.governances.get("skywatch") as KSimGovernance
	polities.step_world_day(1)
	polity_hud = KSimPolityHud.new()
	polity_hud.name = "PolityHud"
	add_child(polity_hud)
	polity_hud.setup(polities, "skywatch", not _cli_hide_ui)


## a loading screen when the player came here (this is the tree's own scene, on a real screen), not for a test or a
## picture run that puts the scene in the tree itself and reads it the next frame
## what the town's law says to the player (seen, the alarm, arrested, let go) comes up as a toast
func _connect_law_toasts() -> void:
	if sim_layer != null and sim_layer.has_signal("law_said") and _interact_hud != null:
		sim_layer.connect("law_said", func(title: String, body: String) -> void: _interact_hud.show_toast(title, body, 6.0))
	if sim_layer != null and sim_layer.has_signal("trade_requested"):
		sim_layer.connect("trade_requested", open_trade)


## the trade screen at a shop: its wares and prices in rupees (with their Talents), what it buys, the player's purse
func open_trade(pid: String, _keeper_idx: int = -1) -> void:
	if host_ui == null or sim_layer == null:
		return
	if _trade_win == null:
		_trade_win = TradeWindow.new()
		_trade_win.visible = false
		host_ui.add_child(_trade_win)
		_trade_win.connect("traded", func(kind: String, good: String, n: int, _r: Dictionary) -> void:
			sim_layer.call("book_player_trade", kind, good, n))
	if _npc_talk != null and _npc_talk.is_open():
		_npc_talk.close_talk()
	_trade_win.call("bind", sim_layer.get("kmoney"), sim_layer.call("shop_record", pid), sim_layer.call("get_player_inv"), "player")
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_trade_win.position = Vector2(maxf(12.0, (vp.x - 660.0) * 0.5), maxf(12.0, (vp.y - 460.0) * 0.5))


func _wants_load_screen() -> bool:
	if DisplayServer.get_name() == "headless" or _shot_path != "" or not _batch_jobs.is_empty():
		return false
	if OS.get_cmdline_args().has("--script") or OS.get_cmdline_args().has("-s"):
		return false
	# (the game's own scene; or put in the tree by the gallery's loader, krator/scene_loader.gd, which marks it)
	return get_tree().current_scene == self or bool(get_meta("krator_staged_load", false))


func _load_staged() -> void:
	loading = true
	set_process(false)
	set_physics_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)
	var ls := LoadScreen.new()
	ls.title = "Skywatch Priory"
	add_child(ls)
	ls.setup(LOAD_STEPS)
	await get_tree().process_frame
	for i: int in range(LOAD_STEPS.size()):
		ls.begin(i)
		# (two frames: the screen is drawn with this step's name before the step's work holds the frame)
		await get_tree().process_frame
		await get_tree().process_frame
		if i == 4 and _cli_load_shot != "":
			get_viewport().get_texture().get_image().save_png(_cli_load_shot)
			print("[skywatch load] pictured: ", _cli_load_shot)
		var t0: int = Time.get_ticks_msec()
		_load_step(str((LOAD_STEPS[i] as Array)[0]))
		ls.done(i, Time.get_ticks_msec() - t0)
	await get_tree().process_frame
	var _wu: Node = preload("res://krator/kwarmup.gd").warm(self, self)
	await _wu.finished
	ls.finish()
	loading = false
	set_process(true)
	set_physics_process(true)
	set_process_input(true)
	set_process_unhandled_input(true)
	loaded.emit()
	if _cli_perf_s > 0.0:
		_perf_after_load()


## the frame rate once the place is up, a line a second, and what the frames are spent on; then quit
func _perf_after_load() -> void:
	var t_end: float = float(Time.get_ticks_msec()) / 1000.0 + _cli_perf_s
	while float(Time.get_ticks_msec()) / 1000.0 < t_end:
		await get_tree().create_timer(1.0).timeout
		var parts: Array = []
		for k_p: String in perf_us:
			parts.append("%s %.1f" % [k_p, float(perf_us[k_p]) / 1000.0])
		var sm: Dictionary = sim_layer.get("metrics") if sim_layer != null else {}
		for k_s: String in ["us_step", "us_embody", "us_pool", "us_vehicles", "us_law", "us_storage"]:
			if sm.has(k_s):
				parts.append("sim.%s %.1f" % [k_s.trim_prefix("us_"), float(sm[k_s]) / 1000.0])
		print("[skywatch perf] ms: ", ", ".join(parts))
		print("[skywatch perf] %3d fps  process %.1f ms  physics %.1f ms  draws %d  objects %d  prims %.2fM  nodes %d" % [int(Engine.get_frames_per_second()),
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
			Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1.0e6, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
	get_tree().quit(0)


func _load_step(id: String) -> void:
	match id:
		"sky":
			_setup_sky()
			sky.set_process(false)
			celestial = SkywatchCelestial.new()
			celestial.setup(sky.get("model") as RefCounted)
		"materials":
			mat_lib = SkywatchMaterials.new()
			mat_lib.build_all(repo_root)
		"terrain":
			_setup_world_roots()
			_build_terrain()
		"citadel":
			_build_citadel()
		"town":
			_build_town()
		"batch":
			_finish_architecture()
		"crowd":
			_build_crowd()
		"sim":
			_build_sim()
		"walker":
			_setup_walker_and_camera()
			if grass_sward_node != null and terrain_builder != null and terrain_builder.has_method("make_grass_sampler"):
				grass_sward_node.call("bind", terrain_builder.make_grass_sampler(), cam)
		"weather":
			_setup_weather_systems()
		"ui":
			_register_pois_and_eyepieces()
			_setup_ui()
			_setup_reticle_overlay()
			KInput.ensure()   # the action map (k_interact: E, or X on a pad)
			_interact_hud = KratorInteractPrompt.new()
			_interact_hud.suppressed = _cli_hide_ui
			add_child(_interact_hud)
			_connect_law_toasts()
			if enable_placeholder_crowd and sim_crowd != null:
				_npc_talk = KratorNpcTalk.new()
				_npc_talk.suppressed = _cli_hide_ui
				_npc_talk.sim_layer = sim_layer
				add_child(_npc_talk)
				_npc_talk.setup(sim_crowd, cam, walker_mesh)
		"view":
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
		elif a.begins_with("--load-shot="):
			_cli_load_shot = a.substr(12).strip_edges().trim_prefix("\"").trim_suffix("\"")
		elif a.begins_with("--perf-after-load="):
			_cli_perf_s = float(a.substr(18))
		elif a == "--no-crowd":
			enable_placeholder_crowd = false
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
		elif a.begins_with("--weather="):
			_cli_weather = a.substr(10).strip_edges().to_lower()
		elif a == "--third-person":
			_cli_third_person = true
		elif a.begins_with("--shot="):
			_shot_path = a.substr(7).strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")
		elif a.begins_with("--shot-batch="):
			var bp: String = a.substr(13).strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")
			var bdoc: Variant = KData.read_json(bp)
			if bdoc is Array:
				_batch_jobs = bdoc as Array


func _setup_sky() -> void:
	sky = SkyScript.new()
	sky.name = "KratorSky"
	sky.site_px = SkywatchCelestial.SITE_PX
	sky.pressure = 0.994
	sky.cover = 0.12
	sky.hour = 23.5
	sky.day = 44.0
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
		sky.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sky.sun.directional_shadow_split_1 = 0.24
		sky.sun.directional_shadow_max_distance = 96.0
		sky.sun.shadow_bias = 0.03
		var sa_init: float = _current_sun_alt_rad()
		sky.sun.shadow_enabled = sa_init > -0.02 and sky.sun.light_energy > 0.005
		sky.sun.visible = sky.sun.light_energy > 0.001


func _setup_world() -> void:
	_setup_world_roots()
	_build_terrain()
	_build_citadel()
	_build_town()
	_finish_architecture()
	_build_crowd()
	_build_sim()


func _setup_world_roots() -> void:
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


func _build_terrain() -> void:
	terrain_builder = SkywatchTerrainFlora.new()
	terrain_builder.configure_spurs(celestial.get_minaret_blueprint_specs())
	terrain_builder.build_all(terrain_root, water_root, flora_root, mat_lib, repo_root)
	grass_sward_node = BiomeTestbedGrassScript.new()
	grass_sward_node.name = "SkywatchWindGrassSward"
	flora_root.add_child(grass_sward_node)


func _build_citadel() -> void:
	citadel_builder = SkywatchCitadelBuilder.new()
	citadel_builder.build_all(citadel_root, minarets_root, people_root, placards_root, mat_lib, celestial, terrain_builder, door_rig)


func _build_town() -> void:
	town_builder = SkywatchTownBuilder.new()
	town_builder.build_town(town_root, people_root, placards_root, citadel_builder, mat_lib)
	for tlt_n: Node in town_root.find_children("*", "OmniLight3D", true, false):
		var tolt := tlt_n as OmniLight3D
		tolt.shadow_enabled = false
		tolt.distance_fade_enabled = true
		tolt.distance_fade_begin = 220.0
		tolt.distance_fade_length = 80.0


func _finish_architecture() -> void:
	citadel_builder.upgrade_all_doors_to_jimjam_pbr()
	citadel_builder.batch_static_architecture(citadel_root, minarets_root)


func _build_crowd() -> void:
	if enable_placeholder_crowd:
		sim_crowd = KratorSimCrowdScript.make_skywatch(Callable(self, "height_at"))
		# full cloth only on one being talked to (Esper's), and the hands on props and the garments' caps for the eight
		# nearest a frame: the crowd's step was a third of each frame, and is now a couple of milliseconds. (The far
		# meshes past 22 m, Esper's other saving, are left off here: with them on, one hop of the camera from the town
		# to the summit found nobody to talk to in the next frame, skywatch_test's summit check)
		sim_crowd.set("cloth_hero_dist", 0.0)
		sim_crowd.set("near_ik_max", 8)
		people_root.add_child(sim_crowd)


func _build_sim() -> void:
	var st_init: Dictionary = sky.get("state") as Dictionary if sky.get("state") is Dictionary else {}
	sim_layer = SkywatchSimLayerScript.new()
	sim_layer.door_rig = door_rig
	people_root.add_child(sim_layer)
	sim_layer.call("setup_simulation", terrain_builder, citadel_builder, town_builder, celestial, sim_crowd, sky.day, sky.hour, st_init)
	# Keep `Chai Karavan Hausu` & `Mesa Basement Freight Portal` doorways open during active hours so Chotu, Phil, carts & porters pass freely!
	for d_v: Variant in (door_rig.get("doors", []) as Array):
		var d_ent: Dictionary = d_v as Dictionary
		var d_id_s: String = str(d_ent.get("id", ""))
		if str(d_ent.get("building_name", "")).contains("Chai Karavan") or d_id_s.contains("jj_tavern") or d_id_s.contains("mesa_basement_cart_door"):
			d_ent["target"] = 1.0
			d_ent["open"] = 1.0
			KratorKitDoors.tick(door_rig, 0.05)
	placed_lots = citadel_builder.placed_records

	for k_t: String in terrain_builder.stats.keys():
		stats[k_t] = terrain_builder.stats[k_t]
	for k_c: String in citadel_builder.stats.keys():
		stats[k_c] = citadel_builder.stats[k_c]
	for k_tw: String in town_builder.stats.keys():
		stats[k_tw] = town_builder.stats[k_tw]
	stats["sim_population"] = int((sim_layer.get("metrics") as Dictionary).get("population", 0))

	# Initial celestial mechanism sync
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
	avatar_rig = KratorPlayerAvatarScript.attach_to_walker(walker, 0.0, walker_mesh)
	add_child(walker)
	hazard_world = KHazardWorld.attach(self, self)     # (its own records, or none yet: KHazard.record + hazard_world.hazards.add)
	avatar_rig = PlayerAvatar.attach_to_walker(walker, 0.0, walker_mesh)
	walker.global_position = Vector3(0.0, 4.75, 86.0)

	cam = Camera3D.new()
	cam.name = "MainCamera"
	cam.fov = 66.0
	cam.near = 0.15
	cam.far = 36000.0
	cam.current = true
	add_child(cam)
	_underwater_fx = KratorUnderwaterFx.new()
	cam.add_child(_underwater_fx)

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

	_selection_ring = MeshInstance3D.new()
	_selection_ring.name = "SelectionRing3D"
	_selection_ring.visible = false
	var torus := TorusMesh.new()
	torus.inner_radius = 0.56
	torus.outer_radius = 0.68
	torus.rings = 28
	torus.ring_segments = 8
	_selection_ring.mesh = torus
	var ring_mat := StandardMaterial3D.new()
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_mat.albedo_color = Color(0.98, 0.80, 0.32, 0.92)
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_selection_ring.material_override = ring_mat
	add_child(_selection_ring)


func _register_pois_and_eyepieces() -> void:
	poi_list.clear()
	eyepiece_stations.clear()

	# Canonical Architectural & Astronomical Views
	var ws_al: Dictionary = celestial.alignments["winter_solstice"] as Dictionary
	var ec_al: Dictionary = celestial.alignments["eclipse"] as Dictionary
	var mn_al: Dictionary = celestial.alignments["moons"] as Dictionary

	var canonical_views: Array = [
		{
			"label": "[Walk] Six-Moon Night at the Sacred Hearth & Grand Stairs",
			"raw_name": "Sacred Hearth Spawn",
			"walk": true,
			"walk_pos": Vector3(-2.6, 4.66, 102.5),
			"yaw_deg": -4.5,
			"pitch_deg": 26.5,
			"eye": Vector3(-2.6, 6.28, 102.5),
			"target": Vector3(6.0, 56.0, 0.0),
			"day": 44.0,
			"hour": 23.5,
		},
		{
			"label": "[View] Cosmo-Mesa & Jimjam Caravan Town Hero Vista",
			"raw_name": "Overview",
			"eye": Vector3(-38.0, 29.0, 326.0),
			"target": Vector3(2.0, 42.0, 20.0),
			"day": 45.0,
			"hour": 15.4,
		},
		{
			"label": "[View] Karavan-Pet Jimjam Kit Bazaar & Tavern Avenue",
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
			"label": "[View] Walled Karavan-Pet, Four Gates & Outlying Farms",
			"raw_name": "Walled Town Overview",
			"eye": Vector3(-168.0, 112.0, 418.0),
			"target": Vector3(8.0, 6.0, 258.0),
			"day": 45.0,
			"hour": 15.6,
		},
		{
			"label": "[View] Mesa-Entrance Defensive Perimeter & Stream Water-Gates",
			"raw_name": "Mesa Perimeter",
			"eye": Vector3(-108.0, 58.0, 188.0),
			"target": Vector3(-8.0, 12.0, 96.0),
			"day": 45.0,
			"hour": 15.4,
		},
		{
			"label": "[View] Royal Jimjam Pass Highway & Terraced Crop Fields",
			"raw_name": "Pass Highway",
			"eye": Vector3(-24.0, 32.0, 448.0),
			"target": Vector3(8.0, 6.0, 324.0),
			"day": 45.0,
			"hour": 16.0,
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
			"label": "[View] Kauntavan Hōlh — Scholars' Residence (Interior)",
			"raw_name": "Scholars Interior",
			"eye": Vector3(-35.6, 30.45, 8.8),
			"target": Vector3(-45.0, 30.1, 7.4),
			"day": 45.0,
			"hour": 15.2,
		},
		{
			"label": "[View] Grand Ephemeris Library (Jamtōkku Frieze)",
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
		{
			"label": "[View] NW Silent Cairn Meadow — Equinox Sasquatch Moot",
			"raw_name": "Silent Cairn Meadow",
			"eye": Vector3(-116.0, 9.2, 169.5),
			"target": Vector3(-145.0, 4.2, 154.0),
			"day": 22.0,
			"hour": 14.8,
		},
		{
			"label": "[View] South Highway Pēttai Caravan Kraal",
			"raw_name": "South Highway Kraal",
			"eye": Vector3(24.0, 12.5, 378.0),
			"target": Vector3(-8.0, 4.0, 355.0),
			"day": 45.0,
			"hour": 15.6,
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
	host_ui.clock_rate_selected.connect(func(rv: float) -> void: clock_rate = rv * KGamePace.one_x())   # the buttons are multiples of the one clock
	host_ui.poly_action.connect(_on_poly_action)
	host_ui.gallery_requested.connect(func() -> void: KratorGalleryNav.return_to_gallery(get_tree()))
	host_ui.minimap_picked.connect(_on_minimap_picked)
	host_ui.btn_copy_cam.pressed.connect(_copy_view_json)
	host_ui.btn_copy_xz.pressed.connect(_copy_xz_json)
	if host_ui.status_window != null and host_ui.status_window.has_signal("closed"):
		host_ui.status_window.connect("closed", func() -> void: clear_selected_target())
	if host_ui.status_window != null and host_ui.status_window.has_signal("citizen_selected"):
		host_ui.status_window.connect("citizen_selected", func(cit_idx: int) -> void: select_citizen(cit_idx))

	host_ui.register_shortcut("sw_interact", "Settlement & Simulation", "Interact / Telescope / Moot Slab / Door", "E", KEY_E, func() -> void:
		if eyepiece_idx >= 0:
			exit_eyepiece()
		elif walk_mode or (not Input.is_key_pressed(KEY_W) and not Input.is_key_pressed(KEY_S)):
			_execute_best_e_interaction()
	)
	host_ui.register_shortcut("sw_telescope", "Settlement & Simulation", "Cycle Telescope / Minaret Eyepiece", "T", KEY_T, func() -> void: cycle_eyepiece(1))
	host_ui.register_shortcut("sw_telescope_prev", "Settlement & Simulation", "Previous Telescope Eyepiece", "Shift+T", KEY_T, func() -> void: cycle_eyepiece(-1), true)
	host_ui.register_shortcut("sw_sim_hud", "Settlement & Simulation", "Skywatch Sim 720 & Ledger HUD", "N", KEY_N, func() -> void: set_sim_hud_open(not sim_hud_open))
	host_ui.register_shortcut("sw_polities", "Settlement & Simulation", "Governance, Trade & Factions", "P", KEY_P, func() -> void:
		if polity_hud != null:
			polity_hud.toggle_panel()
	)
	host_ui.register_shortcut("sw_sightlines", "World, Layers & UI", "Toggle Celestial Alignment Sightlines", "B", KEY_B, func() -> void:
		set_sightlines_visible(not celestial.sightlines_visible)
	)
	host_ui.register_shortcut("sw_doors", "World, Layers & UI", "Open / Close All Priory Doors", "O", KEY_O, func() -> void:
		set_all_doors_open(not doors_all_open)
	)
	host_ui.register_shortcut("sw_lighting", "World, Layers & UI", "Cycle Priory Lighting Mode", "L", KEY_L, func() -> void: cycle_lighting_mode())
	host_ui.register_shortcut("sw_day_prev", "World, Layers & UI", "Step Almanac -1 Day", "[", KEY_BRACKETLEFT, func() -> void: step_calendar_days(-1.0))
	host_ui.register_shortcut("sw_day_next", "World, Layers & UI", "Step Almanac +1 Day", "]", KEY_BRACKETRIGHT, func() -> void: step_calendar_days(1.0))
	# who or what is selected, pictured live in the status window's corner; a citizen's inventory and equipment
	_portrait_cam = KPortraitCam.new()
	add_child(_portrait_cam)
	if host_ui.status_window != null and host_ui.status_window.has_signal("inventory_requested"):
		host_ui.status_window.connect("inventory_requested", func() -> void: toggle_citizen_screens(true, false))
		host_ui.status_window.connect("equipment_requested", func() -> void: toggle_citizen_screens(true, true))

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

	btn_sim_hud = KratorHostUI._make_btn("Sim: 720 (N)", "Show / hide live 720-Citizen Village Sim, Social Ties, Carts & Warehouse Stocks (N)", true)
	btn_sim_hud.button_pressed = false
	btn_sim_hud.toggled.connect(func(on: bool) -> void: set_sim_hud_open(on))
	r_obs.add_child(btn_sim_hud)

	# Row 1B: Toggleable Mountain Weather Dev Bar (`Auto | Clear | Rain | Storm | Fog | Snow`)
	var r_wth := HBoxContainer.new()
	r_wth.add_theme_constant_override("separation", 4)
	host_ui.left_body.add_child(r_wth)
	r_wth.add_child(KratorHostUI._tag_lbl("Weather:"))
	_weather_btns.clear()
	for w_pair: Array in [
		["auto", "Auto"],
		["clear", "☀️ Clear"],
		["rain", "🌧️ Rain"],
		["storm", "⛈️ Storm"],
		["fog", "🌫️ Fog"],
		["snow", "❄️ Snow"],
	]:
		var wk: String = str(w_pair[0])
		var wb := KratorHostUI._make_btn(str(w_pair[1]), "Set Skywatch mountain weather to " + str(w_pair[1]), true)
		wb.button_pressed = (wk == weather_mode)
		wb.pressed.connect(func() -> void: set_weather_mode(wk))
		r_wth.add_child(wb)
		_weather_btns[wk] = wb

	sim_hud_panel = PanelContainer.new()
	sim_hud_panel.name = "VillageSimHudPanel"
	sim_hud_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	sim_hud_panel.offset_left = -660.0
	sim_hud_panel.offset_right = -14.0
	sim_hud_panel.offset_top = 150.0
	sim_hud_panel.offset_bottom = 336.0
	sim_hud_panel.visible = false
	var sim_sb := StyleBoxFlat.new()
	sim_sb.bg_color = Color(0.07, 0.06, 0.05, 0.92)
	sim_sb.border_color = Color(0.88, 0.70, 0.30, 0.90)
	sim_sb.set_border_width_all(1)
	sim_sb.set_corner_radius_all(6)
	sim_sb.content_margin_left = 12
	sim_sb.content_margin_right = 12
	sim_sb.content_margin_top = 8
	sim_sb.content_margin_bottom = 8
	sim_hud_panel.add_theme_stylebox_override("panel", sim_sb)
	host_ui.add_child(sim_hud_panel)

	sim_hud_lbl = Label.new()
	sim_hud_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sim_hud_lbl.add_theme_font_size_override("font_size", 11)
	sim_hud_lbl.add_theme_color_override("font_color", Color(0.95, 0.89, 0.74))
	sim_hud_panel.add_child(sim_hud_lbl)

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

	var b_next_d := KratorHostUI._make_btn("Day >", "Step 1 day forward in the 91-day Count (watch Vīkku & Thartīn orbit!)")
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
		["vernal_sasquatch_moot", "🪨 Equinox Moot"],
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
		["day", "Dē (Day)"],
		["two-day", "Tū-Dē"],
		["four-day", "Fōr-Dē"],
		["week", "Vīkku (7d)"],
		["thirteen", "Thartīn (13d)"],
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
		["rust", "Rastu & Sindar (Double)"],
		["crown", "Kraun · Crown"],
		["frost", "Furostu · Frost (Ringed)"],
		["ash", "Āshu · Ash"],
		["wanderer", "Vandiraru · Wanderer"],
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

	# 3. Zero-Speech Equinox Silent Cairn Slab Barter Panel (`Mೌna-Santhai`)
	moot_barter_panel = PanelContainer.new()
	moot_barter_panel.name = "SilentMootBarterPanel"
	moot_barter_panel.set_anchors_preset(Control.PRESET_CENTER)
	moot_barter_panel.offset_left = -255.0
	moot_barter_panel.offset_right = 255.0
	moot_barter_panel.offset_top = -112.0
	moot_barter_panel.offset_bottom = 112.0
	moot_barter_panel.visible = false
	var msb := StyleBoxFlat.new()
	msb.bg_color = Color(0.08, 0.07, 0.06, 0.95)
	msb.border_color = Color(0.90, 0.74, 0.34, 0.95)
	msb.set_border_width_all(2)
	msb.set_corner_radius_all(8)
	msb.content_margin_left = 16
	msb.content_margin_right = 16
	msb.content_margin_top = 12
	msb.content_margin_bottom = 12
	moot_barter_panel.add_theme_stylebox_override("panel", msb)
	host_ui.add_child(moot_barter_panel)

	var mvbox := VBoxContainer.new()
	mvbox.add_theme_constant_override("separation", 8)
	moot_barter_panel.add_child(mvbox)

	moot_barter_lbl = Label.new()
	moot_barter_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	moot_barter_lbl.add_theme_font_size_override("font_size", 12)
	moot_barter_lbl.add_theme_color_override("font_color", Color(0.96, 0.91, 0.78))
	mvbox.add_child(moot_barter_lbl)

	var m_btns := HBoxContainer.new()
	m_btns.alignment = BoxContainer.ALIGNMENT_END
	m_btns.add_theme_constant_override("separation", 8)
	mvbox.add_child(m_btns)

	moot_barter_btn = KratorHostUI._make_btn("🔔 Strike Gong & Barter", "Lay the town counter-gift on the white-quartz slab and claim the Sasquatch offer")
	moot_barter_btn.pressed.connect(func() -> void:
		if sim_layer != null and _open_moot_slab_idx >= 0:
			var res_b: Dictionary = sim_layer.call("execute_moot_slab_barter", _open_moot_slab_idx) as Dictionary
			open_moot_barter_panel(_open_moot_slab_idx, str(res_b.get("message", "")))
			_refresh_selection_status_window(true)
	)
	m_btns.add_child(moot_barter_btn)

	var m_close := KratorHostUI._make_btn("Step Back (Esc)", "Close silent cairn slab view")
	m_close.pressed.connect(func() -> void: close_moot_barter_panel())
	m_btns.add_child(m_close)


func _setup_weather_systems() -> void:
	weather_fx_node = KratorWeatherFxScript.new()
	weather_fx_node.name = "SkywatchWeatherFx"
	weather_fx_node.cam = cam
	add_child(weather_fx_node)

	# Alpine Snow Particle Emitter (`GPUParticles3D` riding camera for `Snow` mode!)
	snow_particles = GPUParticles3D.new()
	snow_particles.name = "SkywatchSnowParticles"
	snow_particles.amount = 5200
	snow_particles.lifetime = 4.6
	snow_particles.preprocess = 2.5
	snow_particles.local_coords = false
	snow_particles.visibility_aabb = AABB(Vector3(-95.0, -70.0, -95.0), Vector3(190.0, 140.0, 190.0))
	var spm := ParticleProcessMaterial.new()
	spm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	spm.emission_box_extents = Vector3(48.0, 22.0, 48.0)
	spm.direction = Vector3(0.28, -1.0, 0.14).normalized()
	spm.spread = 18.0
	spm.initial_velocity_min = 4.2
	spm.initial_velocity_max = 7.6
	spm.gravity = Vector3(0.0, -1.2, 0.0)
	spm.turbulence_enabled = true
	spm.turbulence_noise_strength = 1.6
	spm.turbulence_noise_scale = 3.2
	snow_particles.process_material = spm
	var sq := QuadMesh.new()
	sq.size = Vector2(0.11, 0.11)
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.95, 0.98, 1.0, 0.86)
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	sq.material = smat
	snow_particles.draw_pass_1 = sq
	snow_particles.emitting = false
	add_child(snow_particles)


func set_weather_mode(mode_raw: String) -> void:
	var m: String = mode_raw.strip_edges().to_lower()
	if not WEATHER_MODES.has(m):
		m = "auto"
	weather_mode = m
	for wk_v: Variant in _weather_btns.keys():
		var wk: String = str(wk_v)
		var b := _weather_btns[wk] as Button
		if b != null:
			b.set_pressed_no_signal(wk == m)

	var atm_autoload := get_node_or_null("/root/Atmos")
	var wet_val: float = 0.0
	var cover_val: float = 0.12
	var fog_dens: float = 0.00016
	var snow_on: bool = false

	match m:
		"clear":
			if atm_autoload != null:
				atm_autoload.call("set_weather", "clear")
				(atm_autoload.get("W") as Dictionary)["rain"] = 0.0
				(atm_autoload.get("W") as Dictionary)["fog"] = 0.0
				(atm_autoload.get("W") as Dictionary)["wet"] = 0.0
				(atm_autoload.get("W") as Dictionary)["wind"] = 0.78
				atm_autoload.set("rain", 0.0)
				atm_autoload.set("fog", 0.0)
				atm_autoload.set("wind_scale", 0.78)
			wet_val = 0.0; cover_val = 0.08; fog_dens = 0.00010
		"rain":
			if atm_autoload != null:
				atm_autoload.call("set_weather", "rain")
				(atm_autoload.get("W") as Dictionary)["rain"] = 0.72
				(atm_autoload.get("W") as Dictionary)["fog"] = 0.30
				(atm_autoload.get("W") as Dictionary)["wet"] = 0.86
				(atm_autoload.get("W") as Dictionary)["wind"] = 1.35
				atm_autoload.set("rain", 0.72)
				atm_autoload.set("fog", 0.30)
				atm_autoload.set("wind_scale", 1.35)
			wet_val = 0.86; cover_val = 0.78; fog_dens = 0.0014
		"storm":
			if atm_autoload != null:
				atm_autoload.call("set_weather", "storm")
				(atm_autoload.get("W") as Dictionary)["rain"] = 1.0
				(atm_autoload.get("W") as Dictionary)["fog"] = 0.48
				(atm_autoload.get("W") as Dictionary)["wet"] = 1.0
				(atm_autoload.get("W") as Dictionary)["wind"] = 2.15
				atm_autoload.set("rain", 1.0)
				atm_autoload.set("fog", 0.48)
				atm_autoload.set("wind_scale", 2.15)
			wet_val = 1.0; cover_val = 0.94; fog_dens = 0.0024
		"fog":
			if atm_autoload != null:
				atm_autoload.call("set_weather", "fog")
				(atm_autoload.get("W") as Dictionary)["rain"] = 0.0
				(atm_autoload.get("W") as Dictionary)["fog"] = 0.95
				(atm_autoload.get("W") as Dictionary)["wet"] = 0.35
				(atm_autoload.get("W") as Dictionary)["wind"] = 0.55
				atm_autoload.set("rain", 0.0)
				atm_autoload.set("fog", 0.95)
				atm_autoload.set("wind_scale", 0.55)
			wet_val = 0.35; cover_val = 0.68; fog_dens = 0.0068
		"snow":
			if atm_autoload != null:
				atm_autoload.call("set_weather", "clear")
				(atm_autoload.get("W") as Dictionary)["rain"] = 0.0
				(atm_autoload.get("W") as Dictionary)["fog"] = 0.40
				(atm_autoload.get("W") as Dictionary)["wet"] = 0.25
				(atm_autoload.get("W") as Dictionary)["wind"] = 1.25
				atm_autoload.set("rain", 0.0)
				atm_autoload.set("fog", 0.40)
				atm_autoload.set("wind_scale", 1.25)
			wet_val = 0.25; cover_val = 0.82; fog_dens = 0.0022; snow_on = true
		_:
			if atm_autoload != null:
				atm_autoload.call("set_weather", "auto")
			wet_val = 0.0; cover_val = 0.14; fog_dens = 0.00016

	if snow_particles != null:
		if snow_on and cam != null:
			snow_particles.global_position = cam.global_position + Vector3(0.0, 8.0, 0.0)
		var was_emitting: bool = snow_particles.emitting
		snow_particles.emitting = snow_on
		if snow_on and not was_emitting:
			snow_particles.restart()
	KratorWeather.apply({"wet": wet_val})
	if sky != null:
		sky.cover = cover_val
		if sky.env != null:
			sky.env.fog_enabled = true
			sky.env.fog_density = fog_dens
		sky._update()


func open_moot_barter_panel(slab_idx: int, extra_msg: String = "") -> void:
	if sim_layer == null or moot_barter_panel == null:
		return
	var st: Dictionary = sim_layer.call("get_moot_slab_state", slab_idx) as Dictionary
	if st.is_empty():
		return
	_open_moot_slab_idx = slab_idx
	var lines := PackedStringArray()
	lines.append("🪨 %s  ·  %s" % [str(st["title"]), str(st["season_label"])])
	lines.append("A forest-rim Sasquatch trader stands two paces back across the white-quartz cairn in wordless Equinox truce.")
	lines.append("• Laid on Slab:   %.0f × %s" % [float(st["offer_qty"]), str(st["offer_label"])])
	lines.append("• Counter-Gift:   %.0f × %s  (Town Warehouses hold %.0f)" % [float(st["ask_qty"]), str(st["ask_label"]), float(st["town_available"])])
	if extra_msg != "":
		lines.append("\n" + extra_msg)
	elif bool(st["traded"]):
		lines.append("\n✓ Silent exchange already completed for this Equinox Moot.")
	elif not bool(st["moot_active"]):
		lines.append("\nOff-season: only bare larch lodge frames stand until Vernal Day 18 or Autumn Day 198.")
	moot_barter_lbl.text = "\n".join(lines)
	if moot_barter_btn != null:
		moot_barter_btn.disabled = not bool(st["can_barter"])
	moot_barter_panel.visible = not _cli_hide_ui


func close_moot_barter_panel() -> void:
	_open_moot_slab_idx = -1
	if moot_barter_panel != null:
		moot_barter_panel.visible = false


func _populate_minimap() -> void:
	var mm: KratorMinimap = host_ui.minimap
	if mm == null:
		return
	mm.clear()
	if host_ui.minimap_title != null:
		host_ui.minimap_title.text = "SKYWATCH SUMMIT (+3,817.3 m)"
	mm.set_frame(-250.0, 250.0, -180.0, 515.0)

	# Summit elevation backdrop
	var gsz: int = 104
	var simg := Image.create(gsz, gsz, false, Image.FORMAT_RGBA8)
	for iy: int in range(gsz):
		var wz: float = lerpf(-180.0, 515.0, (float(iy) + 0.5) / float(gsz))
		for ix: int in range(gsz):
			var wx: float = lerpf(-250.0, 250.0, (float(ix) + 0.5) / float(gsz))
			var h: float = height_at(wx, wz)
			var t: float = clampf((h + 24.0) / 115.0, 0.0, 1.0)
			var c := Color(0.14, 0.26, 0.14).lerp(Color(0.56, 0.36, 0.24), pow(t, 0.75))
			if terrain_builder != null and terrain_builder.field_mask_at(wx, wz) > 0.25:
				c = c.lerp(Color(0.46, 0.40, 0.18), 0.55)
			if int(floorf(h / 12.0)) % 2 == 0:
				c = c.lightened(0.05)
			simg.set_pixel(ix, iy, c)
	mm.relief_img = simg
	mm.relief_tex = ImageTexture.create_from_image(simg)
	mm.relief_frame = [-250.0, 250.0, -180.0, 515.0]

	# Main Processional, Bazaar & Sweeping Royal Jimjam Pass Highway (`z = 62..510 m`)
	mm.add_strip(Vector2(0.0, 62.0), Vector2(0.0, 344.0), 10.0, {"tag": "road", "name": "Royal Processional & Bazaar Highway", "y": 2.0})
	for hi: int in range(16):
		var hz0: float = lerpf(344.0, 510.0, float(hi) / 16.0)
		var hz1: float = lerpf(344.0, 510.0, float(hi + 1) / 16.0)
		mm.add_strip(
			Vector2(SkywatchTerrainFlora.highway_center_x(hz0), hz0),
			Vector2(SkywatchTerrainFlora.highway_center_x(hz1), hz1),
			9.0, {"tag": "road", "name": "Royal Jimjam Pass Highway", "y": 1.5}
		)
	mm.add_strip(Vector2(-220.0, 276.0), Vector2(220.0, 276.0), 7.5, {"tag": "road", "name": "West-East Gate & Farmstead Avenue", "y": 2.0})
	mm.add_strip(Vector2(-86.0, 204.0), Vector2(86.0, 204.0), 5.5, {"tag": "road", "name": "North Bazaar Cross-Lane", "y": 2.0})
	mm.add_strip(Vector2(-86.0, 314.0), Vector2(86.0, 314.0), 5.5, {"tag": "road", "name": "South Ward Cross-Lane", "y": 2.0})

	# Unified Defensive Perimeter enclosing `Karavan-Peṭ` (`x = -96..+96, z = 168..336`) AND the Mesa Entrance (`x = ±48, z = 48..168`)!
	mm.add_strip(Vector2(-96.0, 168.0), Vector2(-48.0, 168.0), 5.5, {"tag": "building", "name": "NW Shoulder Wall & Priory Forest Gate", "y": 4.2})
	mm.add_strip(Vector2(48.0, 168.0), Vector2(96.0, 168.0), 5.5, {"tag": "building", "name": "NE Shoulder Curtain Wall", "y": 4.2})
	mm.add_strip(Vector2(-48.0, 168.0), Vector2(-48.0, 48.0), 5.5, {"tag": "building", "name": "West Mesa-Entrance Curtain & Water-Gate", "y": 4.5})
	mm.add_strip(Vector2(48.0, 168.0), Vector2(48.0, 48.0), 5.5, {"tag": "building", "name": "East Mesa-Entrance Curtain & Water-Gate", "y": 4.5})
	mm.add_strip(Vector2(-96.0, 336.0), Vector2(96.0, 336.0), 5.5, {"tag": "building", "name": "South Town Wall & Royal Highway Gate", "y": 4.2})
	mm.add_strip(Vector2(-96.0, 168.0), Vector2(-96.0, 336.0), 5.5, {"tag": "building", "name": "West Town Wall & Goldroot Gate", "y": 4.2})
	mm.add_strip(Vector2(96.0, 168.0), Vector2(96.0, 336.0), 5.5, {"tag": "building", "name": "East Town Wall & Orchard Gate", "y": 4.2})

	# Summit-Spring Stream & Plunge Pools
	for i: int in range(24):
		var x0: float = lerpf(-180.0, 180.0, float(i) / 24.0)
		var x1: float = lerpf(-180.0, 180.0, float(i + 1) / 24.0)
		mm.add_strip(Vector2(x0, SkywatchTerrainFlora.river_center_z(x0)), Vector2(x1, SkywatchTerrainFlora.river_center_z(x1)), 18.0, {"tag": "water", "name": "Summit-Spring Stream", "y": 1.0})

	mm.add_disc(64.5, -6.0, 14.5, {"tag": "water", "name": "East Cascade Plunge Pool", "y": 2.0})
	mm.add_disc(-64.5, -2.0, 13.5, {"tag": "water", "name": "West Cascade Plunge Pool", "y": 2.0})

	# Central Spire Megastructure Tiers & Distinct Program Wings (widened generous paths!)
	mm.add_disc(0.0, 0.0, 52.0, {"tag": "building", "name": "Tier I Residence Cloisters", "y": 4.0})
	mm.add_disc(-33.0, 8.0, 9.5, {"tag": "arcology", "name": "Kauntavan Hōlh — Scholars' Residence", "y": 4.5})
	mm.add_disc(33.0, 10.0, 9.5, {"tag": "arcology", "name": "Gestu-Van Hōlh — Visitors' Residence", "y": 4.5})
	mm.add_disc(0.0, 0.0, 40.0, {"tag": "building", "name": "Tier II Library & Sanctuary Terrace", "y": 5.0})
	mm.add_disc(-15.5, -20.0, 8.5, {"tag": "arcology", "name": "Grand Ephemeris Library", "y": 5.5})
	mm.add_disc(0.0, 25.5, 8.5, {"tag": "arcology", "name": "Sanctuary of the Six Moons", "y": 5.5})
	mm.add_disc(32.5, 13.5, 3.2, {"tag": "arcology", "name": "Lunar Synod Walk-Up Refractor", "y": 5.8})
	mm.add_disc(0.0, 0.0, 27.6, {"tag": "arcology", "name": "Grand Orrery Rotunda", "y": 6.0})
	mm.add_disc(0.0, 0.0, 18.0, {"tag": "arcology", "name": "Raja's Eye Summit Observatory", "y": 8.0})
	mm.add_disc(0.0, 81.5, 22.0, {"tag": "floor", "name": "Pilgrim Forecourt & Sacred Hearth", "y": 3.0})

	# Walled Caravan Town (`Karavan-Peṭ`) & Outlying Farmsteads
	mm.add_disc(53.0, 234.0, 18.0, {"tag": "arcology", "name": "Royal Pass Caravanserai", "y": 3.5})
	for tw_b: Array in [
		[-26.5, 214.0, "Chai & Caravan Inn"], [23.0, 183.0, "Brass & Optics Guild"],
		[-18.5, 176.5, "Goldroot Apothecary"], [-34.0, 308.0, "Pilgrim Coaching Inn"],
		[31.0, 304.0, "Magistrate's Kacheri"], [68.0, 299.0, "Bonded Customs Warehouse"],
		[-132.0, 254.0, "West Goldroot Farmstead"], [132.0, 254.0, "East Orchard Farmstead"],
		[-2.0, 376.0, "South Pass Homestead"],
	]:
		mm.add_disc(float(tw_b[0]), float(tw_b[1]), 8.0, {"tag": "building", "name": str(tw_b[2]), "y": 3.2})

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
	mm.add_label(0.0, 246.0, "Walled Karavan-Pet", {"col": Color(1.0, 0.86, 0.62), "size": 9})
	mm.add_label(-162.0, 232.0, "West Farms", {"col": Color(0.86, 0.94, 0.66), "size": 8})
	mm.add_label(162.0, 232.0, "East Farms", {"col": Color(0.86, 0.94, 0.66), "size": 8})
	mm.add_label(22.0, 415.0, "Royal Pass Hwy", {"col": Color(0.95, 0.84, 0.68), "size": 8})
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
	if _cli_weather != "":
		set_weather_mode(_cli_weather)
	if _cli_third_person:
		if not walk_mode:
			_set_walk_mode(true)
		_set_first_person(false)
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
	if bool(pd.get("walk", false)):
		var wp: Vector3 = pd.get("walk_pos", Vector3(4.8, 4.66, 102.5)) as Vector3
		walk_mode = true
		if host_ui != null and host_ui.btn_walk != null:
			host_ui.btn_walk.set_pressed_no_signal(true)
		var sy: float = _raycast_floor_y(wp.x, wp.z, wp.y + 8.0)
		walker.global_position = Vector3(wp.x, (sy if is_finite(sy) else wp.y) + 0.12, wp.z)
		walker.velocity = Vector3.ZERO
		_vel_y = 0.0
		yaw = deg_to_rad(float(pd.get("yaw_deg", 2.8)))
		pitch = deg_to_rad(float(pd.get("pitch_deg", 25.5)))
		if avatar_rig != null:
			avatar_rig.snap_yaw(yaw)
			avatar_rig.sync_walker(0.0, true, first_person, Vector3.ZERO, yaw, false)
		else:
			walker_mesh.visible = not first_person
		cam.global_position = walker.global_position + Vector3(0.0, 1.62, 0.0)
		cam.rotation = Vector3(pitch, yaw, 0.0)
	else:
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
	if sim_layer != null:
		sim_layer.call("sync_sky_context", day_val, sky.hour, st_now)
		sim_layer.call("jump_to_clock", day_val, sky.hour)
		var vw_now: Vector3 = walker.global_position if (walk_mode and walker != null) else (cam.global_position if cam != null else Vector3.ZERO)
		sim_layer.call("_update_embodiment", vw_now, 0.02, true)
	_refresh_selection_status_window(true)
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
			walker_mesh.visible = (not first_person) and (avatar_rig == null or avatar_rig.fig == null)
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
	if sim_layer != null:
		sim_layer.door_people.let_go()       # (what its people had opened is all one now)
	KratorKitDoors.set_all_open(door_rig, 1.0 if open_on else 0.0, instant)
	if btn_doors_all != null:
		btn_doors_all.set_pressed_no_signal(open_on)
		btn_doors_all.text = "Doors: Open (O)" if open_on else "Doors: Shut (O)"
	_refresh_status_line()


func toggle_nearest_door(max_dist: float = 5.2) -> Dictionary:
	var ref_pos: Vector3 = walker.global_position + Vector3(0.0, 1.0, 0.0) if walk_mode else cam.global_position
	var ro: Vector3 = cam.global_position
	var rd: Vector3 = -cam.global_transform.basis.z
	var toggled: Dictionary = KratorKitDoors.toggle_nearest(door_rig, ref_pos, max_dist, ro, rd)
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
	var cur_h_l: float = float(sky.hour) if sky != null else 23.5
	_active_lights_count = citadel_builder.update_lighting(sa, _atm_clock, lighting_mode) + town_builder.update_lighting(cpos_l, sa, lighting_mode, _atm_clock, cur_h_l)
	_refresh_status_line()


func cycle_lighting_mode() -> void:
	var idx: int = LIGHTING_CYCLE.find(lighting_mode)
	set_lighting_mode(LIGHTING_CYCLE[(idx + 1) % LIGHTING_CYCLE.size()])


func set_sim_hud_open(on: bool) -> void:
	sim_hud_open = on
	if btn_sim_hud != null:
		btn_sim_hud.set_pressed_no_signal(on)
	if sim_hud_panel != null:
		sim_hud_panel.visible = on and (not _cli_hide_ui) and (host_ui == null or host_ui.chrome_visible)
	if on and sim_hud_lbl != null and sim_layer != null:
		sim_hud_lbl.text = str(sim_layer.call("format_sim_hud_text", sky.day, sky.hour))


func _refresh_status_line() -> void:
	if status_line_lbl == null:
		return
	var pop_n: int = int(stats.get("sim_population", int(stats["priests_and_scholars"]) + int(stats["townsfolk"])))
	status_line_lbl.text = "Summit: +%.1f m ASL | %d Walkable Halls | %d Town Bldgs | %d Telescopes | %d Minarets | %d Embodied Sim Citizens (N)" % [
		SkywatchCelestial.SUMMIT_DATUM_ASL,
		int(stats["walkable_chambers"]),
		int(stats["town_buildings"]),
		int(stats["telescopes"]),
		int(stats["minarets"]),
		pop_n,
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
		if avatar_rig != null:
			avatar_rig.snap_yaw(yaw)
			avatar_rig.sync_walker(0.0, true, first_person, Vector3.ZERO, yaw, false)
		else:
			walker_mesh.visible = not first_person
	else:
		if avatar_rig != null:
			avatar_rig.sync_walker(0.0, false, first_person, Vector3.ZERO, yaw, false)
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
	if avatar_rig != null:
		avatar_rig.sync_walker(0.0, walk_mode, fp, Vector3.ZERO, yaw, false)
	elif walker_mesh != null:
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
		var q := PhysicsRayQueryParameters3D.create(Vector3(x, from_y, z), Vector3(x, -60.0, z))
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


func _set_drag_mouse_capture(active: bool) -> void:
	if active:
		if not _mouse_captured_for_drag and DisplayServer.get_name() != "headless":
			_drag_saved_mouse_pos = get_viewport().get_mouse_position()
			_mouse_captured_for_drag = true
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		if _mouse_captured_for_drag:
			_mouse_captured_for_drag = false
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			if DisplayServer.get_name() != "headless":
				get_viewport().warp_mouse(_drag_saved_mouse_pos)


func _release_ui_focus_for_3d() -> void:
	var fo: Control = get_viewport().gui_get_focus_owner()
	if fo != null and not (fo is LineEdit or fo is TextEdit):
		fo.release_focus()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_dragging_look = false
		_dragging_pan = false
		_lmb_down_look = false
		_set_drag_mouse_capture(false)


## THE [E] PICKER on the interaction contract (krator/interact/kinteract.gd, 2026-12-17): a provider for each kind, with the
## scores it had (a door, a telescope, a talkable NPC, the moot's barter slabs, a store, a hero station), and any
## KInteractable node beside them; the lowest score wins. A candidate keeps its old fields (door, station_idx, npc, ...)
func _e_picker() -> RefCounted:
	if _picker != null:
		return _picker
	_picker = KI.Picker.new()
	_picker.add("door", _cand_door)
	_picker.add("telescope", _cand_telescope)
	_picker.add("npc", _cand_npc)
	_picker.add("moot_slab", _cand_moot)
	_picker.add("store", _cand_store)
	_picker.add("hero_station", _cand_hero_station)
	_picker.add("nodes", KI.nodes_provider(get_tree()))
	return _picker


func _e_ctx() -> Dictionary:
	if cam == null:
		return {}
	var viewer_p: Vector3 = walker.global_position if (walk_mode and walker != null) else cam.global_position
	var vp_sz: Vector2 = get_viewport().get_visible_rect().size
	var center_hit: Dictionary = _raycast_screen(vp_sz * 0.5) if vp_sz.x > 8.0 else {}
	if not center_hit.is_empty():
		center_hit["dist"] = cam.global_position.distance_to(center_hit["position"] as Vector3)
	return KI.ctx(viewer_p, -cam.global_transform.basis.z, center_hit, {"hud": _interact_hud, "ro": cam.global_position})


func _pick_best_e_interaction() -> Dictionary:
	var c := _e_ctx()
	return {} if c.is_empty() else _e_picker().pick(c)


func _sw_cand(kind: String, sc: float, prompt: String, sub: String, extra: Dictionary) -> Dictionary:
	var rec := KI.cand(kind, sc, prompt, sub, Callable(), extra)
	rec["act"] = func(_c: Dictionary) -> bool: return _execute_pick(rec)
	return rec


func _cand_door(c: Dictionary) -> Dictionary:
	var viewer_p: Vector3 = c["viewer"]
	var hit := KI.ray_meta(c, "krator_door_entry", 3.9)
	var dent: Dictionary = {}
	var sc := INF
	if hit != null:
		dent = hit.get_meta("krator_door_entry")
		sc = float(c["center_dist"]) - 1.55
	else:
		var near_d: Dictionary = KratorKitDoors.find_nearest(door_rig, viewer_p + Vector3(0.0, 1.0, 0.0), 3.8, c["ro"], c["ray_dir"])
		if near_d.is_empty():
			return {}
		var dp: Vector3 = KratorKitDoors.door_world_pos(near_d)
		if absf(dp.y - (viewer_p.y + 1.0)) > 2.7:
			return {}
		var fd := KI.facing(c, dp)
		if fd.x > 3.8 or not (fd.y > 0.12 or fd.x < 1.35):
			return {}
		dent = near_d
		sc = KI.score(fd.x, fd.y, 1.35, 1.25 if fd.y < -0.15 else 0.0)
	var is_open_d: bool = float(dent.get("target", 0.0)) > 0.5
	return _sw_cand("door", sc, "Close Door" if is_open_d else "Open Door", str(dent.get("building_name", "")).replace("_", " "), {"door": dent})


func _cand_telescope(c: Dictionary) -> Dictionary:
	if not walk_mode:
		return {}
	var t_idx: int = find_nearest_telescope_station(c["viewer"], 3.8, 3.2)
	if t_idx < 0:
		return {}
	var stn: Dictionary = eyepiece_stations[t_idx] as Dictionary
	var viewer_p: Vector3 = c["viewer"]
	var twp: Vector3 = stn.get("walk_pos", Vector3.ZERO) as Vector3
	var to_t := Vector2(twp.x - viewer_p.x, twp.z - viewer_p.z)
	var d_tel := to_t.length()
	var f: Vector2 = c["fwd_xz"]
	var dot_t := (to_t / d_tel).dot(f) if (d_tel > 0.35 and f != Vector2.ZERO) else 1.0
	if not (dot_t > 0.08 or d_tel < 1.45):
		return {}
	return _sw_cand("telescope", KI.score(d_tel, dot_t, 1.15), "Look through %s" % str(stn["name"]), str(_cached_moon_rep.get("summary", "")), {"station_idx": t_idx})


func _cand_npc(c: Dictionary) -> Dictionary:
	if _npc_talk == null:
		return {}
	var ne: Dictionary = {}
	var sc := INF
	if c.get("center_col") is Node and (c["center_col"] as Node).has_meta("krator_talk_npc") and float(c["center_dist"]) <= 3.7:
		ne = _npc_talk.get_npc_by_id(str((c["center_col"] as Node).get_meta("krator_talk_npc")))
		sc = float(c["center_dist"]) - 1.45
	else:
		ne = _npc_talk.find_nearest_talkable(c["viewer"], 3.2, c["ray_dir"], 0.42)
		if ne.is_empty():
			return {}
		var n_actor := ne.get("actor") as Node3D
		if n_actor == null or not is_instance_valid(n_actor):
			return {}
		var fd := KI.facing(c, n_actor.global_position)
		sc = KI.score(fd.x, fd.y, 0.75, 0.40)
	if ne.is_empty():
		return {}
	return _sw_cand("npc", sc, "Talk to %s" % str(ne.get("talk_name", ne.get("label", "Astrologer"))), str(ne.get("label", "")), {"npc": ne})


func _moot_cand(slab_idx: int, sc: float) -> Dictionary:
	var m_st: Dictionary = sim_layer.call("get_moot_slab_state", slab_idx) as Dictionary
	return _sw_cand("moot_slab", sc, "Silent Barter — %s" % str(m_st.get("title", "Quartz Cairn")), "%.0f %s for %.0f %s" % [
		float(m_st.get("offer_qty", 1.0)), str(m_st.get("offer_label", "")), float(m_st.get("ask_qty", 1.0)), str(m_st.get("ask_label", ""))],
		{"slab_idx": slab_idx})


## the Equinox Silent Moot's white-quartz barter cairns, while the moot runs
func _cand_moot(c: Dictionary) -> Array:
	var out: Array = []
	if sim_layer == null or not sim_layer.has_method("is_moot_active") or not bool(sim_layer.call("is_moot_active")):
		return out
	var hit := KI.ray_meta(c, "krator_piece_record", 4.4)
	if hit != null:
		var crec: Dictionary = hit.get_meta("krator_piece_record") as Dictionary
		if crec.has("sim_moot_slab_idx"):
			out.append(_moot_cand(int(crec["sim_moot_slab_idx"]), float(c["center_dist"]) - 1.50))
	var slabs_arr: Array = sim_layer.get("moot_slabs") as Array
	var viewer_p: Vector3 = c["viewer"]
	for si_m: int in range(slabs_arr.size()):
		var d_m: float = viewer_p.distance_to((slabs_arr[si_m] as Dictionary)["pos"] as Vector3)
		if d_m <= 3.6:
			out.append(_moot_cand(si_m, d_m))
	return out


## a store within reach (a bin, a sack, a jar of someone's): taking from it is theft, and may be seen. After a door, a
## telescope or a person at the same distance: those are what one most often means by E
func _cand_store(c: Dictionary) -> Dictionary:
	if not walk_mode or sim_layer == null or not sim_layer.has_method("nearest_storage"):
		return {}
	var rd: Vector3 = c["ray_dir"]
	var viewer_p: Vector3 = c["viewer"]
	var st_i: int = int(sim_layer.call("nearest_storage", viewer_p, Vector3(rd.x, 0.0, rd.z)))
	if st_i < 0:
		return {}
	var sp_s: Vector3 = ((sim_layer.get("storage_containers") as Array)[st_i] as Dictionary)["pos"] as Vector3
	var tp: Dictionary = sim_layer.call("get_take_prompt", st_i) as Dictionary
	return _sw_cand("store", Vector2(sp_s.x - viewer_p.x, sp_s.z - viewer_p.z).length() + 0.6, str(tp.get("action", "")), str(tp.get("sub", "")), {"store_idx": st_i})


## the animated hero stations (`jj_companion_bell_escapement_rig`, `jj_kauntavan_block_press_rig`)
func _cand_hero_station(c: Dictionary) -> Dictionary:
	if citadel_builder == null or citadel_builder.hero_stations.is_empty():
		return {}
	var near_hs: Node3D = KratorHeroStationRigScript.find_nearest_interactable(citadel_builder.hero_stations, c["viewer"], 3.8, c["fwd_xz"])
	if near_hs == null:
		return {}
	var hs_pos: Vector3 = near_hs.global_position if near_hs.is_inside_tree() else near_hs.position
	return _sw_cand("hero_station", (c["viewer"] as Vector3).distance_to(hs_pos) - 0.5, str(near_hs.get("prompt")), str(near_hs.get("title")), {"rig": near_hs})


func _execute_best_e_interaction() -> bool:
	var c := _e_ctx()
	return false if c.is_empty() else _e_picker().interact(c)


func _execute_pick(pick: Dictionary) -> bool:
	var kind: String = str(pick.get("kind", ""))
	var viewer_p: Vector3 = walker.global_position if (walk_mode and walker != null) else cam.global_position
	if kind == "door":
		var dent: Dictionary = pick["door"] as Dictionary
		KratorKitDoors.toggle_entry(dent, viewer_p + Vector3(0.0, 1.0, 0.0))
		_refresh_status_line()
		return true
	elif kind == "telescope":
		return enter_telescope_station(int(pick["station_idx"]), walk_mode)
	elif kind == "moot_slab":
		var sl_i: int = int(pick["slab_idx"])
		open_moot_barter_panel(sl_i)
		return true
	elif kind == "store" and sim_layer != null:
		var res: Dictionary = sim_layer.call("player_take", int(pick["store_idx"]), viewer_p) as Dictionary
		if _interact_hud != null and str(res.get("line", "")) != "" and not bool(res.get("seen", false)):
			_interact_hud.show_toast("Taken" if bool(res.get("ok", false)) else "Nothing taken", str(res["line"]))
		return bool(res.get("ok", false))
	elif kind == "npc" and _npc_talk != null:
		var ne: Dictionary = pick["npc"] as Dictionary
		var nid_s: String = str(ne.get("id", ""))
		_select_npc_by_id(nid_s)
		return _npc_talk.talk_to_id(nid_s, viewer_p)
	elif kind == "hero_station":
		var hs_rig: Node3D = pick["rig"] as Node3D
		if hs_rig != null and is_instance_valid(hs_rig):
			var tr_hs: Dictionary = hs_rig.call("trigger_interaction") as Dictionary
			if _interact_hud != null and str(tr_hs.get("title", "")) != "":
				_interact_hud.show_toast(str(tr_hs["title"]), str(tr_hs.get("lore", "")))
			return true
	return false


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if not mb.pressed:
			if mb.button_index == MOUSE_BUTTON_RIGHT and _dragging_look and not _lmb_down_look:
				_dragging_look = false
				if not _dragging_pan:
					_set_drag_mouse_capture(false)
			elif mb.button_index == MOUSE_BUTTON_MIDDLE and _dragging_pan:
				_dragging_pan = false
				if not _dragging_look:
					_set_drag_mouse_capture(false)
			elif mb.button_index == MOUSE_BUTTON_LEFT and _lmb_down_look:
				var was_captured: bool = _mouse_captured_for_drag
				_lmb_down_look = false
				if not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
					_dragging_look = false
					if not _dragging_pan:
						_set_drag_mouse_capture(false)
				if not was_captured and mb.position.distance_to(_press_pos) < 5.0:
					_handle_short_left_click(mb.position)
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _lmb_down_look and not _mouse_captured_for_drag and mm.position.distance_to(_press_pos) > 5.0:
			_dragging_look = true
			_release_ui_focus_for_3d()
			_set_drag_mouse_capture(true)
		if _dragging_look and eyepiece_idx >= 0:
			var slew_scale: float = (_ep_zoom_fov / 66.0) * 0.16
			_ep_pan_az = wrapf(_ep_pan_az + mm.relative.x * slew_scale, -180.0, 180.0)
			_ep_pan_alt = clampf(_ep_pan_alt - mm.relative.y * slew_scale, -45.0, 45.0)
			get_viewport().set_input_as_handled()
		elif _dragging_look and eyepiece_idx < 0:
			yaw -= mm.relative.x * 0.0032
			pitch = clampf(pitch - mm.relative.y * 0.0032, -1.50, 1.50)
			get_viewport().set_input_as_handled()
		elif _dragging_pan and not walk_mode and eyepiece_idx < 0:
			var r_v: Vector3 = cam.global_transform.basis.x
			var u_v: Vector3 = cam.global_transform.basis.y
			cam.global_position += (-r_v * mm.relative.x + u_v * mm.relative.y) * (0.16 * speed_mult)
			get_viewport().set_input_as_handled()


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
				KEY_P:
					if ke.shift_pressed:
						if host_ui != null:
							host_ui.set_active_tool("" if host_ui.active_tool == "poly" else "poly")
							_refresh_detail_panel()
					elif polity_hud != null:
						polity_hud.toggle_panel()
				KEY_T:
					cycle_eyepiece(-1 if ke.shift_pressed else 1)
				KEY_ESCAPE:
					if moot_barter_panel != null and moot_barter_panel.visible:
						close_moot_barter_panel()
					elif eyepiece_idx >= 0:
						exit_eyepiece()
					elif not _selected_target.is_empty():
						clear_selected_target()
				KEY_B:
					set_sightlines_visible(not celestial.sightlines_visible)
				KEY_O:
					set_all_doors_open(not doors_all_open)
				KEY_E:
					if eyepiece_idx >= 0:
						exit_eyepiece()
					elif walk_mode or (not Input.is_key_pressed(KEY_W) and not Input.is_key_pressed(KEY_S)):
						_execute_best_e_interaction()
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
				KEY_M:
					if host_ui != null:
						host_ui.toggle_minimap()
				KEY_N:
					set_sim_hud_open(not sim_hud_open)

	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			_dragging_look = true
			_release_ui_focus_for_3d()
			_set_drag_mouse_capture(true)
		elif mb.button_index == MOUSE_BUTTON_MIDDLE and mb.pressed:
			_dragging_pan = true
			_release_ui_focus_for_3d()
			_set_drag_mouse_capture(true)
		elif mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_press_pos = mb.position
			_release_ui_focus_for_3d()
			if mb.double_click:
				_lmb_down_look = false
				var hit_d: Dictionary = _raycast_screen(mb.position)
				if not hit_d.is_empty():
					var dcol: Object = hit_d.get("collider", null)
					var hp: Vector3 = hit_d["position"] as Vector3
					if dcol is Node and (dcol as Node).has_meta("krator_talk_npc") and _npc_talk != null:
						var vw_p: Vector3 = walker.global_position if walk_mode else cam.global_position
						var talk_id_d: String = str((dcol as Node).get_meta("krator_talk_npc"))
						_select_npc_by_id(talk_id_d)
						_npc_talk.talk_to_id(talk_id_d, vw_p)
					else:
						_place_pin(hp)
						if mb.shift_pressed:
							if not walk_mode:
								_set_walk_mode(true)
							_walk_target_xz = Vector2(hp.x, hp.z)
							_walk_target_active = true
			else:
				_lmb_down_look = true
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


func _handle_short_left_click(screen_pos: Vector2) -> void:
	if host_ui != null and host_ui.active_tool == "pin":
		var h: Dictionary = _raycast_screen(screen_pos)
		if not h.is_empty():
			_place_pin(h["position"] as Vector3)
		return
	elif host_ui != null and host_ui.active_tool == "poly":
		var h2: Dictionary = _raycast_screen(screen_pos)
		if not h2.is_empty():
			poly_pts.append(h2["position"] as Vector3)
			_rebuild_poly_visuals()
			_refresh_detail_panel()
		return

	if cam != null and eyepiece_idx < 0:
		var ref_viewer: Vector3 = walker.global_position if walk_mode else cam.global_position
		var click_hit: Dictionary = _raycast_screen(screen_pos)
		if not click_hit.is_empty():
			var hit_col: Object = click_hit.get("collider", null)
			# Direct hit on an NPC TalkHitbox -> select that NPC in the Lower-Left Status Window!
			if hit_col is Node and (hit_col as Node).has_meta("krator_piece_record"):
				var hrec: Dictionary = (hit_col as Node).get_meta("krator_piece_record") as Dictionary
				if hrec.has("sim_citizen_idx"):
					select_citizen(int(hrec["sim_citizen_idx"]))
					return
			if hit_col is Node and (hit_col as Node).has_meta("krator_talk_npc"):
				if _select_npc_by_id(str((hit_col as Node).get_meta("krator_talk_npc"))):
					return
			var hp_tel: Vector3 = click_hit["position"] as Vector3
			var near_hit_tel: int = find_nearest_telescope_station(hp_tel, 2.8, 3.8)
			if near_hit_tel >= 0 and ref_viewer.distance_to(hp_tel) < 7.5:
				enter_telescope_station(near_hit_tel, walk_mode)
				return
		var ro: Vector3 = cam.project_ray_origin(screen_pos)
		var rd: Vector3 = cam.project_ray_normal(screen_pos)
		var hit_door: Dictionary = KratorKitDoors.toggle_nearest(door_rig, ref_viewer + Vector3(0.0, 1.0, 0.0), 6.5, ro, rd)
		if not hit_door.is_empty():
			_refresh_status_line()
			return

	select_at_screen_pos(screen_pos)


func _raycast_screen(screen_pos: Vector2) -> Dictionary:
	var w3d: World3D = get_world_3d()
	if w3d == null or cam == null:
		return {}
	var orig: Vector3 = cam.project_ray_origin(screen_pos)
	var dir: Vector3 = cam.project_ray_normal(screen_pos)
	var q := PhysicsRayQueryParameters3D.create(orig, orig + dir * 3000.0)
	q.exclude = [walker.get_rid()]
	return w3d.direct_space_state.intersect_ray(q)


func _run_base_inspector_pick(screen_pos: Vector2) -> Dictionary:
	return KratorObjectInspector.pick(
		get_viewport(),
		cam,
		screen_pos,
		[citadel_root, town_root, minarets_root, people_root, terrain_root, flora_root, water_root],
		{
			"exclude_rids": [walker.get_rid()],
			"placed_lots": placed_lots,
			"height_fn": Callable(self, "height_at"),
			"ground_label": "Skywatch Summit Crown (+3,817.3 m ASL, Scale Model 5.1 High Point)",
			"ground_tags": "role:summit · polity:Jimjam · pin:772.4,468.0 · 360deg-negative-horizon",
		}
	)


func _run_inspector_pick(screen_pos: Vector2) -> Dictionary:
	var base_pick: Dictionary = _run_base_inspector_pick(screen_pos)
	if sim_layer != null and sim_layer.has_method("enrich_inspect_pick"):
		return sim_layer.call("enrich_inspect_pick", base_pick) as Dictionary
	return base_pick


func clear_selected_target() -> void:
	_selected_target = {}
	if sim_layer != null and sim_layer.has_method("set_selected_storage"):
		sim_layer.call("set_selected_storage", -1)
	if _selection_ring != null:
		_selection_ring.visible = false
	if host_ui != null and host_ui.status_window != null:
		host_ui.status_window.call("clear_selection")
	# nobody selected: their inventory and equipment screens close with the status window, and the picture stops
	if _inv_win != null:
		_inv_win.visible = false
		_eq_win.visible = false
	if _portrait_cam != null:
		_portrait_cam.call("unwatch")


func _select_npc_by_id(npc_id: String) -> bool:
	if sim_layer != null:
		var cits: Array = sim_layer.get("citizens") as Array
		for i: int in range(cits.size()):
			if str((cits[i] as Dictionary).get("id", "")) == npc_id:
				return select_citizen(i)
		if sim_crowd != null and "npcs" in sim_crowd:
			var npcs_a: Array = sim_crowd.get("npcs") as Array
			var s2c: Dictionary = sim_layer.get("_slot_to_citizen") as Dictionary
			for si: int in range(npcs_a.size()):
				if str((npcs_a[si] as Dictionary).get("id", "")) == npc_id and s2c.has(si):
					return select_citizen(int(s2c[si]))
	return false


func select_citizen(cit_idx: int) -> bool:
	if sim_layer == null:
		return false
	var d: Dictionary = sim_layer.call("get_citizen_status_data", cit_idx) as Dictionary
	if d.is_empty():
		return false
	_selected_target = {"type": "citizen", "idx": cit_idx}
	_refresh_selection_status_window(true)
	return true


func select_cart(cart_idx: int) -> bool:
	if sim_layer == null:
		return false
	var d: Dictionary = sim_layer.call("_format_cart_status_data", cart_idx) as Dictionary
	if d.is_empty():
		return false
	_selected_target = {"type": "cart", "idx": cart_idx}
	_refresh_selection_status_window(true)
	return true


func select_caravan(cv_idx: int) -> bool:
	if sim_layer == null:
		return false
	var d: Dictionary = sim_layer.call("_format_caravan_status_data", cv_idx) as Dictionary
	if d.is_empty():
		return false
	_selected_target = {"type": "caravan", "idx": cv_idx}
	_refresh_selection_status_window(true)
	return true


func select_place(place_id: String) -> bool:
	if sim_layer == null:
		return false
	var pls: Dictionary = sim_layer.get("places") as Dictionary
	if not pls.has(place_id):
		return false
	if sim_layer.has_method("set_selected_storage"):
		sim_layer.call("set_selected_storage", -1)
	_selected_target = {"type": "place", "id": place_id}
	_refresh_selection_status_window(true)
	return true


func select_storage_container(st_idx: int) -> bool:
	if sim_layer == null or not sim_layer.has_method("_format_storage_status_data"):
		return false
	var d: Dictionary = sim_layer.call("_format_storage_status_data", st_idx) as Dictionary
	if d.is_empty():
		return false
	if sim_layer.has_method("set_selected_storage"):
		sim_layer.call("set_selected_storage", st_idx)
	_selected_target = {"type": "storage", "idx": st_idx}
	_refresh_selection_status_window(true)
	return true


func select_at_screen_pos(screen_pos: Vector2) -> Dictionary:
	var base_pick: Dictionary = _run_base_inspector_pick(screen_pos)
	if not bool(base_pick.get("hit", false)):
		return {}
	if host_ui != null and host_ui.active_tool == "inspect":
		_last_inspect = sim_layer.call("enrich_inspect_pick", base_pick) as Dictionary if sim_layer != null else base_pick
		_inspect_locked = true
	var sdata: Dictionary = sim_layer.call("get_object_status_data", base_pick) as Dictionary if sim_layer != null else {}
	if sdata.is_empty():
		return {}
	if sim_layer != null and sim_layer.has_method("set_selected_storage"):
		sim_layer.call("set_selected_storage", int(sdata["sim_storage_idx"]) if sdata.has("sim_storage_idx") else -1)
	if sdata.has("citizen_idx"):
		_selected_target = {"type": "citizen", "idx": int(sdata["citizen_idx"])}
	elif sdata.has("sim_storage_idx"):
		_selected_target = {"type": "storage", "idx": int(sdata["sim_storage_idx"])}
	elif sdata.has("sim_cart_idx"):
		_selected_target = {"type": "cart", "idx": int(sdata["sim_cart_idx"])}
	elif sdata.has("sim_caravan_idx"):
		_selected_target = {"type": "caravan", "idx": int(sdata["sim_caravan_idx"])}
	elif sdata.has("sim_moot_slab_idx"):
		var m_idx: int = int(sdata["sim_moot_slab_idx"])
		_selected_target = {"type": "object", "data": sdata, "pos": base_pick.get("pos", null)}
		if sim_layer != null and bool(sim_layer.call("is_moot_active")):
			open_moot_barter_panel(m_idx)
	elif sdata.has("place_id"):
		_selected_target = {"type": "place", "id": str(sdata["place_id"])}
	else:
		_selected_target = {"type": "object", "data": sdata, "pos": base_pick.get("pos", null)}
	_refresh_selection_status_window(true)
	return sdata


## a selected citizen's inventory screen (and, with it, the equipment screen): looked at, not handled
func toggle_citizen_screens(inv_on: bool, eq_on: bool) -> void:
	if host_ui == null or sim_layer == null or str(_selected_target.get("type", "")) != "citizen":
		return
	if _item_thumbs == null:
		_item_thumbs = KItemThumbs.new()
		host_ui.add_child(_item_thumbs)
		_inv_win = InventoryWindow.new()
		_inv_win.set("thumbs", _item_thumbs)
		_inv_win.set("read_only", true)
		_inv_win.visible = false
		host_ui.add_child(_inv_win)
		_eq_win = EquipmentWindow.new()
		_eq_win.set("thumbs", _item_thumbs)
		_eq_win.set("read_only", true)
		_eq_win.visible = false
		host_ui.add_child(_eq_win)
	var was_inv: bool = _inv_win.visible
	var was_eq: bool = _eq_win.visible
	_eq_win.visible = (not was_eq) if eq_on else false
	_inv_win.visible = true if _eq_win.visible else ((not was_inv) if not eq_on else false)
	_bind_citizen_screens()


func _bind_citizen_screens() -> void:
	if _inv_win == null or not (_inv_win.visible or _eq_win.visible):
		return
	if str(_selected_target.get("type", "")) != "citizen":
		_inv_win.visible = false
		_eq_win.visible = false
		return
	var ci: int = int(_selected_target["idx"])
	var inv: RefCounted = sim_layer.call("get_citizen_inventory", ci)
	if inv == null:
		return
	var cits: Array = sim_layer.get("citizens") as Array
	var who: String = str((cits[ci] as Dictionary).get("name", "Citizen"))
	if _inv_win.get("inv") != inv:
		_inv_win.call("bind", inv, who)
		_eq_win.call("bind", inv, who)
	var vs: Vector2 = get_viewport().get_visible_rect().size
	_inv_win.reset_size()
	_eq_win.reset_size()
	var x: float = 376.0
	if _eq_win.visible:
		_eq_win.position = Vector2(x, maxf(60.0, vs.y - _eq_win.size.y - 12.0))
		x += _eq_win.size.x + 10.0
	_inv_win.position = Vector2(x, maxf(60.0, vs.y - _inv_win.size.y - 12.0))


func _refresh_selection_status_window(force_now: bool = false) -> void:
	if host_ui == null or host_ui.status_window == null:
		return
	if _selected_target.is_empty() or sim_layer == null:
		if _portrait_cam != null:
			_portrait_cam.call("unwatch")
		if _inv_win != null:
			_inv_win.visible = false
			_eq_win.visible = false
		host_ui.status_window.visible = false
		if _selection_ring != null:
			_selection_ring.visible = false
		return
	var stype: String = str(_selected_target.get("type", ""))
	var sdata: Dictionary = {}
	var ring_pos: Variant = null
	if stype == "citizen":
		var ci: int = int(_selected_target["idx"])
		sdata = sim_layer.call("get_citizen_status_data", ci) as Dictionary
		var cits: Array = sim_layer.get("citizens") as Array
		if ci >= 0 and ci < cits.size():
			ring_pos = (cits[ci] as Dictionary).get("pos", null)
		# the citizen's picture (live, while it is drawn), what it carries against what its strength carries, and the
		# buttons that open its inventory and equipment
		if not sdata.is_empty():
			sdata.merge(sim_layer.call("get_citizen_carry_data", ci) as Dictionary, true)
			_watch_selected(sim_layer.call("get_citizen_figure", ci) as Node3D, "cit-%d" % ci)
			var pic: Texture2D = _portrait_cam.call("texture") if _portrait_cam != null else null
			sdata["portrait"] = pic if pic != null else _blank_portrait()
			_bind_citizen_screens()
	elif stype == "storage":
		var sti: int = int(_selected_target["idx"])
		sdata = sim_layer.call("_format_storage_status_data", sti) as Dictionary
		var st_arr: Array = sim_layer.get("storage_containers") as Array
		if sti >= 0 and sti < st_arr.size():
			ring_pos = (st_arr[sti] as Dictionary).get("pos", null)
	elif stype == "cart":
		var ki: int = int(_selected_target["idx"])
		sdata = sim_layer.call("_format_cart_status_data", ki) as Dictionary
		var cts: Array = sim_layer.get("carts") as Array
		if ki >= 0 and ki < cts.size():
			ring_pos = (cts[ki] as Dictionary).get("pos", null)
		_watch_selected(sim_layer.call("get_cart_node", ki) as Node3D, "cart-%d" % ki)
		var cart_pic: Texture2D = _portrait_cam.call("texture") if _portrait_cam != null else null
		if cart_pic != null and not sdata.is_empty():
			sdata["portrait"] = cart_pic
			sdata["equipment"] = false
	elif stype == "caravan":
		var vi: int = int(_selected_target["idx"])
		sdata = sim_layer.call("_format_caravan_status_data", vi) as Dictionary
		var cvs: Array = sim_layer.get("caravans") as Array
		if vi >= 0 and vi < cvs.size() and bool((cvs[vi] as Dictionary).get("visible", false)):
			ring_pos = (cvs[vi] as Dictionary).get("pos", null)
	elif stype == "place":
		sdata = sim_layer.call("_format_place_status_data", str(_selected_target["id"])) as Dictionary
	elif stype == "object":
		if not force_now and bool(host_ui.status_window.get("has_selection")):
			sdata = host_ui.status_window.get("current_data") as Dictionary
		else:
			sdata = _selected_target.get("data", {}) as Dictionary
		ring_pos = _selected_target.get("pos", null)

	if _selection_ring != null:
		if ring_pos is Vector3 and eyepiece_idx < 0:
			_selection_ring.global_position = (ring_pos as Vector3) + Vector3(0.0, 0.06, 0.0)
			_selection_ring.visible = not _cli_hide_ui
		else:
			_selection_ring.visible = false

	var show_vis: bool = (not _cli_hide_ui) and host_ui.chrome_visible and host_ui.active_tool != "poly" and eyepiece_idx < 0
	var vp_w: float = get_viewport().get_visible_rect().size.x if get_viewport() != null else 1920.0
	var talk_open: bool = _npc_talk != null and _npc_talk.is_open()
	host_ui.status_window.set("bottom_margin", 182.0 if (talk_open and vp_w < 1520.0) else 12.0)
	host_ui.status_window.call("show_status", sdata, show_vis)


func _watch_selected(node: Node3D, key: String) -> void:
	if _portrait_cam == null:
		return
	if node == null:
		_portrait_cam.call("unwatch")
	else:
		_portrait_cam.call("watch", node, key)


## the corner's picture when the one selected is not in sight to be pictured: a plain dark tile
func _blank_portrait() -> Texture2D:
	if _blank_tex == null:
		var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.10, 0.09, 0.08, 1.0))
		_blank_tex = ImageTexture.create_from_image(img)
	return _blank_tex


func _current_sun_alt_rad() -> float:
	if sky != null and sky.state is Dictionary and (sky.state as Dictionary).get("sunDir") is Vector3:
		var sd: Vector3 = (sky.state as Dictionary)["sunDir"] as Vector3
		return asin(clampf(sd.y, -1.0, 1.0))
	return 0.45


var _held_rate_was: float = -1.0           # the clock's rate before the player was held (restored when let go)


## held by the watch: the walker stands in the cell, and the hours go by fast until the time is served
func _law_hold_tick() -> bool:
	var held: bool = sim_layer != null and sim_layer.has_method("is_player_held") and bool(sim_layer.call("is_player_held"))
	if held:
		if _held_rate_was < 0.0:
			_held_rate_was = clock_rate
			clock_rate = 15.0 * KGamePace.one_x()   # a game hour in 12 s
		if walker != null:
			walker.global_position = sim_layer.get("player_cell") as Vector3
			walker.velocity = Vector3.ZERO
	elif _held_rate_was >= 0.0:
		clock_rate = _held_rate_was
		_held_rate_was = -1.0
	return held


func _physics_process(dt: float) -> void:
	if _law_hold_tick():
		if avatar_rig != null:
			avatar_rig.sync_walker(dt, walk_mode and eyepiece_idx < 0, first_person, Vector3.ZERO, yaw, false)      # (it stands in the cell)
		return
	if not walk_mode or walker == null or eyepiece_idx >= 0:
		if avatar_rig != null:
			avatar_rig.sync_walker(dt, false, first_person, Vector3.ZERO, yaw, false)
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

	# the place's hazards, live for the walker (krator/hazard/khazard_world.gd): its statuses slow it, a moving one drags it
	var hz_pull := Vector3.ZERO
	if hazard_world != null:
		var hzd := hazard_world.step(dt, walker.global_position)
		spd *= float(hzd["speed"])
		hz_pull = hzd["pull"]
	walker.velocity = Vector3(wish.x * spd + hz_pull.x, _vel_y, wish.z * spd + hz_pull.z)
	walker.move_and_slide()
	walker_mesh.rotation.y = yaw
	if avatar_rig != null:
		avatar_rig.sync_walker(dt, true, first_person, Vector3(walker.velocity.x, 0.0, walker.velocity.z), yaw, run_boost > 1.4)


var perf_us: Dictionary = {}               # what each part of a frame costs, microseconds, smoothed (--perf-after-load prints it)
var _pt0: int = 0


func _pmark(key: String) -> void:
	var now: int = Time.get_ticks_usec()
	perf_us[key] = lerpf(float(perf_us.get(key, 0.0)), float(now - _pt0), 0.1)
	_pt0 = now


var _frame_t0: int = 0


func _process(dt: float) -> void:
	_pt0 = Time.get_ticks_usec()
	if _frame_t0 > 0:
		# the whole frame, start to start (this frame's script, everything else the engine does, and the GPU's wait)
		perf_us["frame"] = lerpf(float(perf_us.get("frame", 0.0)), float(_pt0 - _frame_t0), 0.1)
	_frame_t0 = _pt0
	# Sync wind, live weather & 3D grass motion cleanly to clock speed!
	var wind_mult := 0.65
	if clock_rate > 0.0:
		var rate_x: float = clock_rate / KGamePace.one_x()   # the wind moves by the clock's multiple of 1x, not its game seconds
		wind_mult = rate_x if rate_x <= 2.0 else minf(6.5, 1.0 + 0.92 * log(rate_x))
	_atm_clock += dt * wind_mult
	var atm_autoload := get_node_or_null("/root/Atmos")
	if atm_autoload != null:
		atm_autoload.paused = false
		atm_autoload.hour_rate = 0.0
		atm_autoload.scale = wind_mult
		atm_autoload.t = _atm_clock
		if sky != null:
			atm_autoload.hour = sky.hour
			if sky.state is Dictionary and (sky.state as Dictionary).get("sunDir") is Vector3:
				atm_autoload.sun_dir = (sky.state as Dictionary)["sunDir"] as Vector3
		if weather_mode == "auto":
			var live_w: Dictionary = atm_autoload.get("W") as Dictionary
			KratorWeather.apply({"wet": float(live_w.get("wet", 0.0))})
	if snow_particles != null and cam != null:
		snow_particles.global_position = cam.global_position + Vector3(0.0, 8.0, 0.0)
	if avatar_rig != null and walker != null:
		# (only to put it away: on foot it is stepped with the body, in _physics_process, and a second step here played its
		# clips at double speed)
		var av_active: bool = walk_mode and eyepiece_idx < 0 and (_npc_talk == null or not _npc_talk.is_open())
		if not av_active:
			avatar_rig.sync_walker(dt, false, first_person, Vector3.ZERO, yaw, false)

	_pmark("weather+avatar")
	if _mouse_captured_for_drag and not (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE)):
		_dragging_look = false
		_dragging_pan = false
		_lmb_down_look = false
		_set_drag_mouse_capture(false)

	if sky != null:
		sky._t = _atm_clock
		if clock_rate > 0.0:
			sky.hour = fposmod(sky.hour + (clock_rate * dt) / 3600.0, 24.0)
		var need_sky_sync: bool = _cached_moon_rep.is_empty() or eyepiece_idx >= 0 or absf(sky.hour - _last_sky_update_h) > 0.0004 or absf(sky.day - _last_sky_update_d) > 0.0001
		if need_sky_sync:
			_last_sky_update_h = sky.hour
			_last_sky_update_d = sky.day
			sky._update()
			var st_s: Dictionary = sky.get("state") as Dictionary if sky.get("state") is Dictionary else {}
			_cached_planets = _sync_sky_planets_and_fourday()
			celestial.update_all(st_s, _atm_clock, 1.0)
			_cached_moon_rep = celestial.get_visible_moons_report(st_s)
		var st_live: Dictionary = sky.get("state") as Dictionary if sky.get("state") is Dictionary else {}
		celestial.tick_wind_and_orrery(st_live, _atm_clock, 1.0)

	_pmark("sky")
	var st: Dictionary = sky.get("state") as Dictionary if (sky != null and sky.get("state") is Dictionary) else {}
	var live_planets: Array = _cached_planets
	KratorKitDoors.tick(door_rig, dt)
	if citadel_builder != null and not citadel_builder.hero_stations.is_empty():
		var hr_hs: float = float(sky.hour) if sky != null else 12.0
		var work_hs: bool = hr_hs >= 7.5 and hr_hs < 20.2
		for hs_v: Variant in citadel_builder.hero_stations:
			var hs_n := hs_v as Node3D
			if hs_n != null and is_instance_valid(hs_n):
				hs_n.set("occupied", work_hs)
				hs_n.call("step_station", dt)
	_pmark("doors")

	if sim_layer != null:
		var vw_sim: Vector3 = walker.global_position if (walk_mode and walker != null) else (cam.global_position if cam != null else Vector3.ZERO)
		sim_layer.call("tick_frame", dt, sky.day, sky.hour, clock_rate, vw_sim, st)
		if not _selected_target.is_empty():
			_status_refresh_acc += dt
			if _status_refresh_acc >= 0.15:
				_status_refresh_acc = 0.0
				_refresh_selection_status_window(false)
		if sim_hud_panel != null:
			sim_hud_panel.visible = sim_hud_open and (not _cli_hide_ui) and (host_ui == null or host_ui.chrome_visible)
			if sim_hud_panel.visible and sim_hud_lbl != null:
				_sim_ui_acc += dt
				if _sim_ui_acc >= 0.25:
					_sim_ui_acc = 0.0
					sim_hud_lbl.text = str(sim_layer.call("format_sim_hud_text", sky.day, sky.hour))

	var moon_rep: Dictionary = _cached_moon_rep if not _cached_moon_rep.is_empty() else celestial.get_visible_moons_report(st)
	var vis_moons: Array = moon_rep["visible"] as Array

	_pmark("sim")
	var sun_alt: float = _current_sun_alt_rad()
	_hud_light_acc += dt
	var run_slow_tick: bool = _hud_light_acc >= 0.08 or absf(sun_alt - _last_lit_sun_alt) > 0.002
	if run_slow_tick:
		_hud_light_acc = 0.0
		_last_lit_sun_alt = sun_alt
		if sky != null:
			if sky.mat != null:
				sky.mat.set_shader_parameter("uTime", _atm_clock)
			if sky.sun != null:
				sky.sun.shadow_enabled = sun_alt > -0.02 and sky.sun.light_energy > 0.005
				sky.sun.visible = sky.sun.light_energy > 0.001
		if almanac_readout_lbl != null and sky != null:
			almanac_readout_lbl.text = "Jamtōkku Almanac: %s  |  %s" % [
				celestial.format_jamtokku_date(sky.day, sky.hour),
				str(moon_rep["summary"]),
			]
		mat_lib.update_time_of_day(sun_alt, lighting_mode == "off")
		var cpos_tick: Vector3 = cam.global_position if cam != null else Vector3(0.0, 12.0, 220.0)
		var cur_h_tick: float = float(sky.hour) if sky != null else 23.5
		_active_lights_count = citadel_builder.update_lighting(sun_alt, _atm_clock, lighting_mode) + town_builder.update_lighting(cpos_tick, sun_alt, lighting_mode, _atm_clock, cur_h_tick)

	_pmark("lighting")
	# Walk-up NPC talk, telescope & nearest door [E] interaction prompt (unified directional + distance discretion)!
	var suppress_hud: bool = _cli_hide_ui or (host_ui != null and not host_ui.chrome_visible) or eyepiece_idx >= 0
	if walkup_prompt_panel != null:
		walkup_prompt_panel.visible = false
	if _interact_hud != null:
		_interact_hud.suppressed = suppress_hud
	if _npc_talk != null:
		_npc_talk.suppressed = suppress_hud
	if _npc_talk != null and _npc_talk.is_open():
		if _interact_hud != null:
			_interact_hud.set_prompt("")
	elif walk_mode and eyepiece_idx < 0 and walker != null:
		if run_slow_tick:
			_near_telescope_idx = find_nearest_telescope_station(walker.global_position, 3.8, 3.2)
			if _interact_hud != null and not suppress_hud:
				var best_e: Dictionary = _pick_best_e_interaction()
				_interact_hud.set_prompt(str(best_e.get("prompt", "")), str(best_e.get("sub", "")), KInput.glyph("k_interact"))
	else:
		_near_telescope_idx = -1
		if _interact_hud != null:
			_interact_hud.set_prompt("")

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

	# Standing underwater FX check (Stepwell Kund, Spring Pool, Gorge Plunge Pool & Canyon Stream)
	if _underwater_fx != null and cam != null:
		var wy_sw: float = _water_surface_y_at(cam.global_position.x, cam.global_position.z)
		var sday_sw: float = clampf((sin(sun_alt) + 0.06) / 0.28, 0.18, 1.0)
		_underwater_fx.update_state(cam.global_position.y, wy_sw, _atm_clock, sday_sw, Vector2.ZERO)

	_pmark("prompts")
	# Host UI Telemetry & Minimap sync
	if host_ui != null:
		if run_slow_tick:
			host_ui.sync_standalone_state("SKYWATCH PRIORY (+3,817 m)", sky.hour, clock_rate / KGamePace.one_x(), sdfgi_on, has_pin)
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

	_pmark("hud")
	perf_us["own"] = lerpf(float(perf_us.get("own", 0.0)), float(Time.get_ticks_usec() - _frame_t0), 0.1)
	if _shot_path != "" or _batch_idx >= 0:
		_shot_frames += 1
		var wait_sw: int = int((_batch_jobs[_batch_idx] as Dictionary).get("wait", 14)) if (_batch_idx >= 0 and _batch_idx < _batch_jobs.size()) else 14
		if _shot_frames >= wait_sw:
			_capture_current_shot()


func _water_surface_y_at(x: float, z: float) -> float:
	if Vector2(x - 38.0, z - 98.5).length() <= 4.25:
		return 3.32
	if Vector2(x - 38.0, z - 107.8).length() <= 6.45:
		return 0.78
	var rz_east: float = SkywatchTerrainFlora.river_center_z(176.0)
	if Vector2(x - 186.0, z - rz_east).length() <= 12.05:
		return -14.15
	if x >= -188.0 and x <= 176.5:
		var u_r: float = clampf((x + 188.0) / 364.5, 0.04, 0.90)
		var hw_r: float = 13.5 * sin(u_r * PI * 0.65)
		if absf(z - SkywatchTerrainFlora.river_center_z(x)) <= hw_r:
			return 0.75
	return NAN


func _apply_batch_job(job: Dictionary) -> void:
	_shot_frames = 0
	exit_eyepiece()
	if job.has("hide_ui"):
		_cli_hide_ui = bool(job["hide_ui"])
		host_ui.set_chrome_visible(not _cli_hide_ui)
	if bool(job.get("default", false)):
		jump_to_poi_dict(poi_list[0] as Dictionary)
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
		var cpos_j: Vector3 = cam.global_position if cam != null else Vector3(0.0, 12.0, 220.0)
		_active_lights_count = citadel_builder.update_lighting(sa_j, _atm_clock, lighting_mode) + town_builder.update_lighting(cpos_j, sa_j, lighting_mode, _atm_clock, float(sky.hour))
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
	if job.has("walk_pos") and job["walk_pos"] is Array:
		var wpa: Array = job["walk_pos"] as Array
		if wpa.size() >= 3:
			jump_to_poi_dict({
				"walk": true,
				"walk_pos": Vector3(float(wpa[0]), float(wpa[1]), float(wpa[2])),
				"yaw_deg": float(job.get("yaw_deg", 0.0)),
				"pitch_deg": float(job.get("pitch_deg", 0.0)),
			})
	if job.has("third_person"):
		var tp_on: bool = bool(job["third_person"])
		if tp_on and not walk_mode:
			_set_walk_mode(true)
		_set_first_person(not tp_on)
		if tp_on and walker != null and avatar_rig != null:
			var head_p: Vector3 = walker.global_position + Vector3(0.0, 1.62, 0.0)
			var back_d := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)).normalized()
			cam.global_position = head_p + back_d * tp_dist
			cam.rotation = Vector3(pitch, yaw, 0.0)
			avatar_rig.sync_walker(0.02, true, false, Vector3.ZERO, yaw, false)
	if job.has("weather"):
		set_weather_mode(str(job["weather"]))
	else:
		set_weather_mode("clear")
	if grass_sward_node != null and cam != null and grass_sward_node.has_method("rebuild_now"):
		grass_sward_node.call("rebuild_now", cam.global_position)
	if sim_crowd != null and sim_crowd.has_method("flush_spawns"):
		sim_crowd.call("flush_spawns")
	if sim_layer != null:
		var vw_batch: Vector3 = walker.global_position if walk_mode else cam.global_position
		sim_layer.call("sync_sky_context", sky.day, sky.hour, st_j)
		sim_layer.call("jump_to_clock", sky.day, sky.hour)
		if job.has("sim_minutes"):
			sim_layer.call("step_minutes", float(job["sim_minutes"]))
		sim_layer.call("_update_embodiment", vw_batch, 0.02, true)
	if job.has("focus_role") and sim_layer != null:
		# the camera on the first citizen of a trade at work with its tools in hand (`focus_nth` for the next ones)
		var nth_f: int = int(job.get("focus_nth", 0))
		for c_f: Dictionary in sim_layer.get("citizens") as Array:
			if str(c_f["role"]).contains(str(job["focus_role"])) and bool(c_f.get("tools_in_hand", false)):
				if nth_f > 0:
					nth_f -= 1
					continue
				var cp_f: Vector3 = c_f["pos"] as Vector3
				var cy_f: float = float(c_f.get("yaw", 0.0)) + deg_to_rad(float(job.get("focus_turn", 35.0)))
				var dist_f: float = float(job.get("focus_dist", 2.2))
				_pose_camera_look(cp_f + Vector3(sin(cy_f), 0.0, cos(cy_f)) * dist_f + Vector3(0.0, 1.7, 0.0), cp_f + Vector3(0.0, 1.1, 0.0))
				sim_layer.call("_update_embodiment", cam.global_position, 0.02, true)
				print("focus_role %s: %s (%s) at %s holding %s" % [str(job["focus_role"]), str(c_f["name"]), str(c_f["role"]), str(cp_f), str(c_f.get("kit", {}))])
				break
	clear_selected_target()
	if _npc_talk != null:
		_npc_talk.close_talk()
		if job.has("talk_to") and str(job["talk_to"]) != "":
			if sim_crowd != null and sim_crowd.has_method("flush_spawns"):
				sim_crowd.call("flush_spawns")
				if sim_layer != null:
					sim_layer.call("_update_embodiment", walker.global_position if walk_mode else cam.global_position, 0.02, true)
			var vw_j: Vector3 = walker.global_position if walk_mode else cam.global_position
			var tid_j: String = str(job["talk_to"])
			_select_npc_by_id(tid_j)
			_npc_talk.talk_to_id(tid_j, vw_j, true)
			var t_steps_j: int = int(job.get("talk_step", 0))
			for _tsj in t_steps_j:
				_npc_talk.advance_or_close()
	if _trade_win != null:
		_trade_win.visible = false
	if bool(job.get("trade_shop", false)) and sim_layer != null:
		# the trade screen at the first shop whose keeper is at work, the camera on the keeper (`trade_nth` for later ones)
		var nth_t: int = int(job.get("trade_nth", 0))
		for c_t: Dictionary in sim_layer.get("citizens") as Array:
			var pid_t: String = str(sim_layer.call("keeper_shop_here", int(c_t["idx"])))
			if pid_t == "":
				continue
			if nth_t > 0:
				nth_t -= 1
				continue
			var cp_t: Vector3 = c_t["pos"] as Vector3
			var cy_t: float = float(c_t.get("yaw", 0.0))
			_pose_camera_look(cp_t + Vector3(sin(cy_t), 0.0, cos(cy_t)) * 2.6 + Vector3(0.0, 1.7, 0.0), cp_t + Vector3(0.0, 1.2, 0.0))
			sim_layer.call("_update_embodiment", cam.global_position, 0.02, true)
			open_trade(pid_t, int(c_t["idx"]))
			print("trade_shop: %s keeps %s" % [str(c_t["name"]), pid_t])
			break
	if job.has("sim_hud"):
		set_sim_hud_open(bool(job["sim_hud"]))
	if job.has("select_citizen"):
		select_citizen(int(job["select_citizen"]))
	elif job.has("select_cart"):
		var cti_b: int = int(job["select_cart"])
		select_cart(cti_b)
		if bool(job.get("focus_cart", false)) and sim_layer != null:
			var cts_b: Array = sim_layer.get("carts") as Array
			if bool(job.get("pick_loaded_cart", false)):
				for ki_f: int in range(cts_b.size()):
					var cd_f: Dictionary = cts_b[ki_f] as Dictionary
					if float(cd_f.get("qty", 0.0)) > 1.0 and str(cd_f.get("proto_key", "")) != "hl_rep_hand_cart":
						cti_b = ki_f
						select_cart(cti_b)
						break
			if cti_b >= 0 and cti_b < cts_b.size():
				var ct_b: Dictionary = cts_b[cti_b] as Dictionary
				var ct_p: Vector3 = ct_b.get("pos", Vector3(0.0, 2.8, 234.0)) as Vector3
				var ct_y: float = float(ct_b.get("yaw", 0.0))
				var fwd_c := Vector3(sin(ct_y), 0.0, cos(ct_y))
				var side_c := Vector3(cos(ct_y), 0.0, -sin(ct_y))
				_pose_camera_look(ct_p + fwd_c * 5.2 + side_c * 3.8 + Vector3(0.0, 2.4, 0.0), ct_p + fwd_c * 0.6 + Vector3(0.0, 1.0, 0.0))
				if sim_layer != null:
					sim_layer.call("_update_embodiment", cam.global_position, 0.02, true)
	elif job.has("select_caravan"):
		var cvi_b: int = int(job["select_caravan"])
		select_caravan(cvi_b)
		if bool(job.get("focus_caravan", false)) and sim_layer != null:
			var cvs_b: Array = sim_layer.get("caravans") as Array
			if cvi_b >= 0 and cvi_b < cvs_b.size():
				var cv_b: Dictionary = cvs_b[cvi_b] as Dictionary
				var cv_p: Vector3 = cv_b.get("pos", Vector3(6.0, 2.6, 336.0)) as Vector3
				var cv_y: float = float(cv_b.get("yaw", 0.0))
				var fwd_b := Vector3(sin(cv_y), 0.0, cos(cv_y))
				var side_b := Vector3(cos(cv_y), 0.0, -sin(cv_y))
				_pose_camera_look(cv_p + fwd_b * 10.5 + side_b * 7.5 + Vector3(0.0, 4.6, 0.0), cv_p - fwd_b * 4.5 + Vector3(0.0, 1.5, 0.0))
	elif job.has("select_place"):
		select_place(str(job["select_place"]))
	elif job.has("select_storage"):
		select_storage_container(int(job["select_storage"]))
	elif job.has("inspect_citizen"):
		select_citizen(int(job["inspect_citizen"]))
	elif job.has("select_role"):
		# the first citizen in sight whose role has these words (a picture of the status window on a porter, say);
		# "screens": its inventory and equipment open as well
		for cr_v: Variant in (sim_layer.get("citizens") as Array):
			var cr: Dictionary = cr_v
			if str(cr["role"]).contains(str(job["select_role"])) and not bool(cr.get("hidden", false)):
				select_citizen(int(cr["idx"]))
				if bool(job.get("screens", false)):
					toggle_citizen_screens(true, true)
				break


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
