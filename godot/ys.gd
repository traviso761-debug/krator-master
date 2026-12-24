extends "res://esper.gd"
## Godot-Native Redesigned Ys — The Half-Drowned Grown Reef Capital in a Krabi Karst Lagoon (`res://ys.tscn`).
##
## Sited at Scale Model 5.1 pin `siauw28o8v` (`px 788, 741`, local sea level `y = 0.0 m` = `-1500.2 m` planetary datum,
## `1.89 atm`, `+33 C`, `1,694 mm/yr` rain):
##   - `EsperGround` (`godot/data/ys/ground.json`, `near/mid/wide.bin`, `ys-region/height.f32`)
##   - `YsKarst`     (`godot/ys/ys_karst.gd`: 47 overhanging sea-notch karst towers, 2 enclosed Hongs,
##                    10 Semuc-Champey travertine sinter pools, bathymetric `hyk_water_lagoon.gdshader` lagoon)
##   - `YsTown`      (`godot/ys/ys_town.gd`: 22 Ancient hosts + multi-plate SDF accreted pods + 142 grown Hykkousoi &
##                    Foreign Quarter lots + 17 trabecular bone-rib bridges & single Amphitriton drawbridge)
##   - `YsLandmarks` (`godot/ys/ys_landmarks.gd`: Amphitriton, Temple of the Tides, Library of Ys, Grown Lily-Pad Plaza,
##                    Temple of the Winds, Sentinel Citadel & Nacre Treasury, Pharos beacon crown, Pearlmonger's Guild,
##                    Wet Cells, 12 Ring Sea vessels & Naval Wet-Pen boom chain)
##   - `HykFlora`    (`godot/krator/hyk_lagoon_flora.gd`: unified 3D multi-stage `nwbay` + `ringisles` + `k-guilin`
##                    flora & subsea coral reef, masked clear of all lots, streets, spans & lanes)
##   - `YsSim`       (`godot/ys/ys_sim_layer.gd`: 6-layer `FOOT / BOAT / GILL-SUMP` nav, 780 citizens, `0.00000` ledger)

const YsKarst := preload("res://ys/ys_karst.gd")
const YsTown := preload("res://ys/ys_town.gd")
const YsLandmarks := preload("res://ys/ys_landmarks.gd")
const YsHost := preload("res://ys/ys_host.gd")
const YsSim := preload("res://ys/ys_sim_layer.gd")
const HykFlora := preload("res://krator/hyk_lagoon_flora.gd")
const LoadScreen := preload("res://krator/load_screen.gd")

const LOAD_STEPS := [
	["sky", "Dense-air hypertropic sky over the Ring Sea", 1.5],
	["terrain", "The Krabi lagoon, tombolos, sea-notch karst & travertine gorge", 18.0],
	["town", "Drowned Ancient towers, grown calcareous pods & bone-rib spans", 28.0],
	["landmarks", "The Amphitriton, temples, Citadel, Pharos & Ring Sea fleet", 20.0],
	["flora", "NW-Bay, Ring Sea & k-Guilin 3D forest, cliff orchids & coral reef", 18.0],
	["sim", "Tri-modal gill-road navigation, citizens & pearl ledgers", 10.0],
	["walker", "You, and the camera", 1.5],
	["ui", "Bathymetric lagoon map & screens", 1.5],
	["view", "The opening look across the drawbridge", 0.5],
]

var loading := false
signal loaded()
var karst: RefCounted = null
var landmarks: RefCounted = null
var flora: Node3D = null
var _cli_no_flora := false
var _cli_no_sim := false
var _wave_t := 0.0


func _settlement_polity_id() -> String:
	return "league_ys"


func _site_px() -> Vector2:
	return Vector2(788.0, 741.0)


func _site_pressure() -> float:
	return 1.89


func _site_data_dir() -> String:
	return "res://data/ys/"


func _site_laid_file() -> String:
	return "ys-laid.json"


func site_title() -> String:
	return "Ys — The Half-Drowned Grown Reef Capital of the Hykkousoi"


func site_subtitle() -> String:
	return "Ys · Scale Model 5.1 (788, 741) · NW-Bay / Ring Sea / k-Guilin Karst Lagoon"


func _parse_cli_args() -> void:
	super._parse_cli_args()
	for a: String in OS.get_cmdline_user_args():
		if a == "--no-flora":
			_cli_no_flora = true
		elif a == "--no-sim":
			_cli_no_sim = true


func _ready() -> void:
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	_parse_cli_args()
	if DisplayServer.get_name() != "headless" and RenderingServer.get_video_adapter_name().to_lower().contains("llvmpipe"):
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
		RenderingServer.directional_shadow_atlas_set_size(2048, true)
	if _wants_load_screen():
		_load_staged()
		return
	for st: Array in LOAD_STEPS:
		_load_step(str(st[0]))


func _wants_load_screen() -> bool:
	if DisplayServer.get_name() == "headless" or _shot_path != "" or not _batch_jobs.is_empty():
		return false
	if OS.get_cmdline_args().has("--script") or OS.get_cmdline_args().has("-s"):
		return false
	return get_tree().current_scene == self or bool(get_meta("krator_staged_load", false))


func _load_staged() -> void:
	loading = true
	set_process(false)
	set_physics_process(false)
	var ls := LoadScreen.new()
	ls.title = "Ys — The Half-Drowned Capital"
	add_child(ls)
	ls.setup(LOAD_STEPS)
	await get_tree().process_frame
	for i in range(LOAD_STEPS.size()):
		ls.begin(i)
		await get_tree().process_frame
		var t0 := Time.get_ticks_msec()
		_load_step(str((LOAD_STEPS[i] as Array)[0]))
		ls.done(i, Time.get_ticks_msec() - t0)
	await get_tree().process_frame
	var _wu: Node = preload("res://krator/kwarmup.gd").warm(self, self)
	await _wu.finished
	ls.finish()
	loading = false
	set_process(true)
	set_physics_process(true)
	loaded.emit()


func _make_roots() -> void:
	if world_root != null:
		return
	world_root = Node3D.new()
	world_root.name = "YsWorld"
	add_child(world_root)
	for nm: String in ["TerrainRoot", "WaterRoot", "FloraRoot", "TownRoot", "WallRoot", "PeopleRoot"]:
		var n := Node3D.new()
		n.name = nm
		world_root.add_child(n)
	terrain_root = world_root.get_node("TerrainRoot")
	water_root = world_root.get_node("WaterRoot")
	flora_root = world_root.get_node("FloraRoot")
	town_root = world_root.get_node("TownRoot")
	wall_root = world_root.get_node("WallRoot")
	people_root = world_root.get_node("PeopleRoot")


func _load_step(id: String) -> void:
	var t0 := Time.get_ticks_msec()
	match id:
		"sky":
			_setup_sky()
		"terrain":
			_setup_ground_and_karst()
		"town":
			_setup_ys_town()
		"landmarks":
			_setup_ys_landmarks()
		"flora":
			_setup_ys_flora()
		"sim":
			_setup_ys_sim()
		"walker":
			_setup_walker_and_camera()
			if not _cli_has_eye and _cli_walk.x == INF:
				# Default spawn on Main Market Quay overlooking the Drawbridge & Amphitriton Lagoon
				walker.global_position = Vector3(16.0, 4.2, -118.0)
				yaw = PI
				pitch = -0.05
		"ui":
			_setup_hud()
		"view":
			_apply_initial_view()
	metrics["ms_" + id] = Time.get_ticks_msec() - t0


## the opening look on Main Market Quay. Esper's own placed the walker at its default (0, 60), out in the lagoon, at the
## ground's height there (the seabed): the scene opened underwater. The quay is a deck above the seabed, so its height is set
## here rather than read from height_at
const SPAWN := Vector3(16.0, 4.2, -118.0)


func _apply_initial_view() -> void:
	var default_spawn := not _cli_has_eye and _cli_walk.x == INF
	super._apply_initial_view()
	if default_spawn:
		walker.global_position = Vector3(SPAWN.x, maxf(SPAWN.y, height_at(SPAWN.x, SPAWN.z) + 0.6), SPAWN.z)
		walker.velocity = Vector3.ZERO
		_vel_y = 0.0
		if _cli_yaw == INF:
			yaw = PI
		pitch = -0.05


func _setup_sky() -> void:
	super._setup_sky()
	sky.cover = 0.24
	if sky.preset is Dictionary and (sky.preset as Dictionary).get("air") is Dictionary:
		(sky.preset["air"] as Dictionary)["fogDensity"] = 0.000042
	sky._constants()
	sky._update()


func _setup_ground_and_karst() -> void:
	_make_roots()
	ground = EsperGround.new()
	ground.data_dir = _site_data_dir()
	ground.skirts = not _cli_no_skirts
	metrics["ground_loaded"] = ground.load_data()
	if metrics["ground_loaded"]:
		ground.build(terrain_root, water_root)
		# Tune es_ground.gdshader from arid Esper defaults to lush hypertropic Krabi limestone & coral-sand lagoon
		var gm: ShaderMaterial = ground.get("mat_ground")
		if gm != null:
			gm.set_shader_parameter("climate_on", 1.0)
			gm.set_shader_parameter("desert_variety", 0.06)
			gm.set_shader_parameter("wet_mix", 0.36)
			gm.set_shader_parameter("wet_color", Vector3(0.08, 0.22, 0.09))
			gm.set_shader_parameter("strata_m", 6.5)
			gm.set_shader_parameter("strata_k", 0.44)
			gm.set_shader_parameter("slope_soft", 1.65)
			gm.set_shader_parameter("site_rain", 1694.0)
			gm.set_shader_parameter("site_temp", 33.0)
			gm.set_shader_parameter("site_h", 4.0)
		for k: String in ground.stats.keys():
			stats[k] = ground.stats[k]

	karst = YsKarst.new()
	karst.build(terrain_root, water_root, ground, repo_root)
	for k2: String in karst.stats.keys():
		stats["karst_" + k2] = karst.stats[k2]


func _setup_ys_town() -> void:
	flora = HykFlora.new()
	flora.name = "HykTriBiomeFlora"
	flora_root.add_child(flora)

	town = YsTown.new()
	town.repo_root = repo_root
	town.data_dir = _site_data_dir()
	town.laid_file = _site_laid_file()
	town.ground = ground
	metrics["town_loaded"] = town.load_data()
	if metrics["town_loaded"]:
		town.build_all(town_root, flora)
		for k: String in town.stats.keys():
			stats["town_" + k] = town.stats[k]


func _setup_ys_landmarks() -> void:
	if not metrics.get("town_loaded", false):
		return
	landmarks = YsLandmarks.new()
	landmarks.build(town_root, town, flora, repo_root)
	for k: String in landmarks.stats.keys():
		stats["lm_" + k] = landmarks.stats[k]


func _setup_ys_flora() -> void:
	if _cli_no_flora or flora == null or not metrics.get("ground_loaded", false):
		return
	flora.populate(ground, karst, repo_root)
	desert = flora
	for k: String in flora.stats.keys():
		stats["flora_" + k] = flora.stats[k]


func _setup_ys_sim() -> void:
	if _cli_no_sim or not metrics.get("town_loaded", false):
		return
	if enable_crowd and KratorSimCrowd.has_character_pieces():
		crowd = KratorSimCrowd.new()
		crowd.name = "YsSimCrowd"
		crowd.mode = "esper"
		crowd.ground_fn = Callable(self, "height_at")
		crowd.cloth_hero_dist = 0.0
		people_root.add_child(crowd)

	var ys_sim := YsSim.new()
	ys_sim.name = "YsSimLayer"
	people_root.add_child(ys_sim)
	var d0 := _cli_day if _cli_day >= 0.0 else (float(sky.day) if sky != null else 1.0)
	var h0 := _cli_hour if _cli_hour >= 0.0 else (float(sky.hour) if sky != null else 10.5)
	ys_sim.setup_simulation(town, ground, d0, h0, crowd)
	sim = ys_sim
	stats["sim_citizens"] = ys_sim.citizens.size()
	stats["sim_households"] = ys_sim.households.size()
	stats["sim_ledger_res"] = ys_sim.ledger_residual()


func _setup_hud() -> void:
	host = YsHost.new()
	host.name = "YsHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)
	if _cli_hide_ui and host.get("ui") is CanvasLayer:
		(host.get("ui") as CanvasLayer).visible = false


func _process(dt: float) -> void:
	if loading:
		return
	super._process(dt)
	_wave_t += dt
	# Rotate the Pharos beacon at night/dusk and gently rock berthed Ring Sea hulls on the lagoon swell
	if landmarks != null:
		var beacon: Node3D = landmarks.get("pharos_beacon")
		if beacon != null:
			beacon.rotation.y = fmod(_wave_t * 0.55, TAU)
		var hulls: Array = landmarks.get("vessel_nodes")
		for i in range(hulls.size()):
			var v: Node3D = hulls[i]
			if is_instance_valid(v):
				var ph := _wave_t * 1.15 + float(i) * 1.37
				v.position.y = 0.06 * sin(ph)
				v.rotation.z = 0.018 * sin(ph * 0.9)
				v.rotation.x = 0.012 * cos(ph * 0.75)
