# M8 "walk the road" + Krator Host UI (GODOT-PLAN.md): any krator-world-stream case playable and inspectable.
# Streams default godot/data/world-oidong-highrift (or --case=world-pinnacle) round a dual-mode walker / free-fly
# host camera (krator/world_walk.gd) under the light rig of krator/look.gd (--look=low|high|photo|legacy and its
# switches, --gi for SDFGI among them; the adapter picks the tier when none is named), with a
# live clock-driven sun & sky, indoor ambient dimming, and the Krator Host UI (krator/host_ui.gd):
#   - Case switcher & Points-of-Interest camera views dropdown (overview, places, Strongbow, all 9 Pinnacle camps, active pin)
#   - Toggleable Walk (1st/3rd person) <-> WASD+QE Free-Fly camera (F, V) + wheel-to-cursor zoom
#   - 3D Cursor Pin placement (Double-Click any surface, or C tool mode; Shift+Double-Click walks straight there)
#   - Live camera, look, ground & pin coordinates with clipboard export
#   - Hover/Click 3D Object & Record Inspector (I) and 3D Polygon / Distance / Area measurement tool (P)
extends Node3D

const DEFAULT_CASE := "res://data/world-oidong-highrift/index.json"
const KratorSky := preload("res://krator/sky.gd")
const KInteriorsLight := preload("res://krator/kinteriors_light.gd")
const KratorUnderwaterFx := preload("res://krator/underwater_fx.gd")
const KratorInteractPrompt := preload("res://krator/interact_prompt.gd")
const KI := preload("res://krator/interact/kinteract.gd")
const KInput := preload("res://krator/interact/kinput.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KratorNpcTalk := preload("res://krator/npc_talk.gd")
const KratorTrailsideSetpiecesScript := preload("res://krator/trailside_setpieces.gd")
const KratorHeroStationRigScript := preload("res://krator/hero_station_rig.gd")
const WHAZ := preload("res://tests/world_plan/whaz.gd")
const LoadScreen := preload("res://krator/load_screen.gd")
const KWarmup := preload("res://krator/kwarmup.gd")

const LOAD_STEPS := [
	["sky", "The sky, mountain haze and host controls", 0.6],
	["case", "Streaming the 1:1 world tiles, valley traffic and stations", 3.5],
	["warm", "Warming the shaders", 0.8],
]
var case_index := DEFAULT_CASE
var W: KratorWorldWalk
var ui: KratorHostUI
var sky_node: Node3D
var env_res: Environment
var sun: DirectionalLight3D
var _origin_px := Vector2(1306.0, 1634.0)
var _m_per_px := 2000.0
var _gi_on := false
var look: Dictionary = {}    # the light rig's spec (krator/look.gd): the tier and the switches from the command line
var _start_fly := false
var _no_ui := false
var _collide := true
var traffic: KratorValleyTraffic
var carts: MultiMeshInstance3D
var minute := 10.5 * 60.0    # sim minutes into the week (10:30 sunlit daytime: crisp morning light on Longsong & giant)
var season_day := 75.0       # summer season offset so sun stands above the ring plane and high over 62°S Longsong
var rate := 1.0              # clock speed multiplier (1.0 = 1x calm real-time breeze; 60.0 = 60x; 0.0 = Hold)
var _saved_rate := 1.0
var _shown := 0
var _tt := 0.0
var _indoors := false
var _in_vault := false
var _indoor_room_id := ""
var _mask_indoor_sun := true
var _use_corner_ao := true
var _ls_lights: Array = []
var _ls_light_regs: Array = []
var _ls_light_timer := 0.0

@export var enable_placeholder_crowd := true

# Mouse drag & click tracking
var _rmb_down := false
var _lmb_down := false
var _mmb_down := false
var _lmb_press_pos := Vector2.ZERO
var _lmb_dragged := false
var _mouse_captured_for_drag := false
var _drag_saved_mouse_pos := Vector2.ZERO
var _cached_door_rigs: Array = []
var _door_rigs_dirty := true

# Layer & tool state
var _flora_vis := true
var _builds_vis := true
var _last_event_n := -1
var _last_places_n := -1

# 3D overlays (Pin beacon + Polygon/Measure immediate mesh)
var _overlays: Node3D
var air: KratorAir
var decals: KratorDecals
var _pin_node: Node3D
var _has_pin := false
var _pin_reg := Vector3.ZERO
var _poly_mi: MeshInstance3D
var _poly_imm: ImmediateMesh
var _poly_pts: Array = []    # Array of Vector3 in region metres
var _inspect_locked := false
var _hover_timer := 0.0
var _map_events_n := -1      # stream events seen when the minimap's relief was last redrawn
var _map_relief_t := 0.0
var _map_tt := 0.0
var _cli_cam := ""
var _cli_walk_at := ""
var _has_cli_at := false
var _shot_path := ""
var _shot_frames := 0
var _shot_batch: Array = []
var _shot_batch_idx := -1
var _underwater_fx: Node
var _uw_time := 0.0
var _interact_hud: CanvasLayer
var _picker: RefCounted = null
var _sim_crowd: Node3D
var _npc_talk: CanvasLayer
var _trailside_setpieces: Node3D
var _world_stations_root: Node3D
var _world_stations: Array = []
var _broken_crusts: Dictionary = {}
var _last_hazard_toast_id := ""
var _hazard_tick_accum := 0.0
var hazard_world: KHazardWorld = null     # the plan's hazards live for the walker (krator/hazard/khazard_world.gd)
var _hazard_frame: Node3D = null          # (the plan's region space, under the stream's floating origin)
var _user_speed := 1.0
var loading := false
signal loaded()
var _load_shot := ""
var _quit_after_load := false


func _parse_args() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--case="):
			var v := a.trim_prefix("--case=")
			if v.ends_with(".json"):
				case_index = v if v.begins_with("res://") else "res://" + v.trim_prefix("/")
			else:
				case_index = "res://data/%s/index.json" % v.trim_suffix("/")
		elif a.begins_with("--cam="):
			_cli_cam = a.trim_prefix("--cam=").strip_edges()
		elif a.begins_with("--walk-at="):
			_cli_walk_at = a.trim_prefix("--walk-at=").strip_edges()
		elif a.begins_with("--at="):
			_has_cli_at = true
		elif a.begins_with("--shot="):
			_shot_path = a.trim_prefix("--shot=").strip_edges()
		elif a.begins_with("--shot-batch="):
			var bp := a.trim_prefix("--shot-batch=").strip_edges()
			var bdata = KData.read_json(bp)
			if bdata is Array:
				_shot_batch = bdata
				_shot_batch_idx = 0
		elif a.begins_with("--hour="):
			minute = fposmod(float(a.trim_prefix("--hour=")), 24.0) * 60.0
			rate = 0.0
		elif a == "--gi":
			_gi_on = true
		elif a == "--fly":
			_start_fly = true
		elif a == "--no-ui":
			_no_ui = true
		elif a == "--no-collide":
			_collide = false
		elif a == "--no-flora":
			_flora_vis = false
		elif a == "--no-crowd":
			enable_placeholder_crowd = false
		elif a.begins_with("--load-shot="):
			_load_shot = a.substr(12)
		elif a == "--quit-after-load":
			_quit_after_load = true


func _ready() -> void:
	_parse_args()
	var pend := KratorGalleryNav.pending_entry
	if not pend.is_empty() and str(pend.get("case_path", "")) != "":
		case_index = str(pend["case_path"])
	if _wants_load_screen():
		_load_staged()
		return
	for st: Array in LOAD_STEPS:
		_load_step(str(st[0]))


func _wants_load_screen() -> bool:
	if DisplayServer.get_name() == "headless" or _shot_path != "" or not _shot_batch.is_empty():
		return false
	if OS.get_cmdline_user_args().has("--no-load-screen"):
		return false
	if OS.get_cmdline_args().has("--script") or OS.get_cmdline_args().has("-s"):
		return false
	return get_tree().current_scene == self or bool(get_meta("krator_staged_load", false))


func _load_step(id: String) -> void:
	match id:
		"sky":
			_setup_sky_and_ui()
		"case":
			_load_case(case_index, true)
			_update_sun_and_ambience(0.0, true)


func _load_staged() -> void:
	loading = true
	var t_all := Time.get_ticks_msec()
	set_process(false)
	set_physics_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)
	var ls := LoadScreen.new()
	ls.title = "Xanadu, Oidong & the High Rift" if case_index.contains("oidong") else case_index.get_base_dir().get_file().trim_prefix("world-").capitalize()
	add_child(ls)
	ls.setup(LOAD_STEPS)
	await get_tree().process_frame
	var warm_on := not OS.get_cmdline_user_args().has("--no-warmup")
	for i in LOAD_STEPS.size():
		var sid := str((LOAD_STEPS[i] as Array)[0])
		if sid == "warm" and not warm_on:
			ls.begin(i)
			ls.done(i, 0)
			continue
		ls.begin(i)
		await get_tree().process_frame
		await get_tree().process_frame
		var t0 := Time.get_ticks_msec()
		if sid == "warm":
			var wu: Node = KWarmup.warm(self, self, {"screen": ls, "step": i})
			await wu.finished
		else:
			_load_step(sid)
		ls.done(i, Time.get_ticks_msec() - t0)
	print("[walk load] %d ms" % (Time.get_ticks_msec() - t_all))
	await get_tree().process_frame
	ls.finish()
	loading = false
	set_process(true)
	set_physics_process(true)
	set_process_input(true)
	set_process_unhandled_input(true)
	loaded.emit()
	if _load_shot != "" or _quit_after_load:
		if _load_shot != "":
			for q in 16:
				await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(_load_shot + ".first.png")
		get_tree().quit(0)


func _setup_sky_and_ui() -> void:
	sky_node = KratorSky.new()
	sky_node.name = "KratorSky"
	sky_node.site_px = _origin_px
	add_child(sky_node)
	if not OS.get_cmdline_user_args().has("--no-season"):
		preload("res://krator/kseason_driver.gd").attach(self, sky_node)
	sky_node.set_process(false)   # driven deterministically in _update_sun_and_ambience
	env_res = sky_node.env
	sun = sky_node.sun
	sun.light_cull_mask = 1
	if sky_node.shine != null:
		sky_node.shine.light_cull_mask = 1
	sky_node.preset["fogDensity"] = 0.000022
	look = KratorLook.from_args(OS.get_cmdline_user_args())
	_gi_on = bool(look["sdfgi"])
	KratorLook.apply(look, env_res, sun, get_viewport())
	KratorLook.apply_sky(look, sky_node)
	print(KratorLook.describe(look))
	air = KratorAir.make(look)
	add_child(air)
	decals = KratorDecals.make(look)
	add_child(decals)
	if float(look.get("shimmer", 0.0)) > 0.0:
		var shim := KratorShimmerFx.new()
		shim.master_scale = float(look["shimmer"])
		shim.sun = sun
		add_child(shim)

	ui = KratorHostUI.new()
	ui.name = "HostUI"
	add_child(ui)
	_wire_ui()
	if _no_ui:
		ui.set_chrome_visible(false)

	KInput.ensure()
	_interact_hud = KratorInteractPrompt.new()
	_interact_hud.suppressed = _no_ui
	add_child(_interact_hud)

	if enable_placeholder_crowd:
		_npc_talk = KratorNpcTalk.new()
		_npc_talk.suppressed = _no_ui
		add_child(_npc_talk)


func _wire_ui() -> void:
	ui.gallery_requested.connect(func(): KratorGalleryNav.return_to_gallery(get_tree()))
	ui.minimap_picked.connect(_on_minimap_picked)
	ui.case_selected.connect(func(p: String): _load_case(p, false))
	ui.poi_selected.connect(_go_to_poi)
	ui.walk_toggled.connect(func(on: bool): W.set_walk_mode(on))
	ui.first_person_toggled.connect(func(on: bool):
		W.first_person = on
		if W.walk_mode:
			W._follow(true)
	)
	ui.ground_requested.connect(func(): W.to_ground())
	ui.ride_toggled.connect(_toggle_ride_road)
	ui.speed_selected.connect(func(mult: float): _user_speed = mult; W.speed_mul = mult)
	ui.tool_changed.connect(_on_tool_changed)
	ui.pin_action.connect(_on_pin_action)
	ui.layer_toggled.connect(func(ln: String, on: bool):
		if ln == "flora":
			_flora_vis = on
		elif ln == "buildings":
			_builds_vis = on
		elif ln == "cutaway":
			KratorMultikitCity.cutaway_active = on
		_apply_layers()
	)
	ui.gi_toggled.connect(func(on: bool):
		_gi_on = on
		look["sdfgi"] = on
		KratorLook.apply(look, env_res, sun, get_viewport())
	)
	ui.hour_changed.connect(func(hr: float):
		var day_idx := int(minute / 1440.0)
		minute = float(day_idx) * 1440.0 + clampf(hr, 0.0, 23.999) * 60.0
		_update_sun_and_ambience(0.0, true)
	)
	ui.clock_rate_selected.connect(func(rv: float):
		rate = rv
		if rv > 0.0:
			_saved_rate = rv
	)
	ui.poly_action.connect(_on_poly_action)
	ui.btn_copy_cam.pressed.connect(_copy_camera_view)
	ui.btn_copy_xz.pressed.connect(_copy_xz)
	ui.register_shortcut("wk_interact", "Settlement & Simulation", "Interact / Talk / Spin Shrine / Station", "E", KEY_E, func() -> void:
		if W != null and W.walk_mode:
			_interact_at_player()
	)
	ui.register_shortcut("wk_door", "World, Layers & UI", "Toggle Nearest World Door", "O", KEY_O, func() -> void:
		_toggle_nearest_world_door()
	)


# the audio host's place, region and music biome (krator/audio/kaudio_host.gd) from the case's folder
# (res://data/world-<key>/index.json). A case with no soundscape under its key is the open country (wind and rain); a
# case whose key names none of these plays no ambient piece. [a word in the key, the biome music.json's pieces carry]
const AUDIO_MUSIC_BIOMES := [["jungle", "hyperjungle"], ["savann", "savannah"], ["highland", "highlands"], ["highrift", "highlands"]]


func _audio_place() -> void:
	if W == null or W.audio == null:
		return
	var key := case_index.get_base_dir().get_file().trim_prefix("world-")
	W.audio.call("set_place", key)
	W.audio.set("region", key)
	for row: Array in AUDIO_MUSIC_BIOMES:
		if key.contains(str(row[0])):
			W.audio.set("music_biomes", str(row[1]))
			break


func _load_case(index_path: String, use_cmdline_at: bool) -> void:
	case_index = index_path
	if W != null:
		remove_child(W)
		W.queue_free()
		W = null
	if hazard_world != null:
		hazard_world.queue_free()
		_hazard_frame.queue_free()
		hazard_world = null
	traffic = null
	carts = null
	_shown = 0
	_has_pin = false
	_poly_pts.clear()
	_inspect_locked = false
	_last_event_n = -1
	_last_places_n = -1
	_cached_door_rigs.clear()
	_door_rigs_dirty = true

	W = KratorWorldWalk.make(case_index, _collide)
	KratorLook.apply_stream(look, W.stream)
	KratorLook.apply_camera(look, W.cam)
	if ui != null:
		ui.bind_graphics(look, env_res, W.cam)  # the Graphics (F10) panel changes this scene live
	W.stream.flora_enabled = _flora_vis
	W.interactive = true
	add_child(W)
	_audio_place()
	# the plan's hazards (region space, in season) as a live KHazardSet the walker stands among
	_hazard_frame = Node3D.new()
	_hazard_frame.name = "HazardFrame"
	add_child(_hazard_frame)
	hazard_world = KHazardWorld.attach(self, null, {"frame": _hazard_frame})   # (the plan, not a tile's export)
	var plan_hz: Variant = W.stream.index.get("hazards") if W.stream != null else null
	if plan_hz is Array:
		hazard_world.use_records(plan_hz, func(rec: Dictionary) -> bool: return WHAZ.in_season(rec, WHAZ.year_day(season_day + minute / 1440.0)))
	W.cam.current = true
	_underwater_fx = KratorUnderwaterFx.new()
	W.cam.add_child(_underwater_fx)
	W.stream.rebased.connect(_on_stream_rebased)
	var rframe = W.stream.index.get("frame")
	if rframe is Dictionary and rframe.get("origin_px") is Array and (rframe["origin_px"] as Array).size() >= 2:
		var opx: Array = rframe["origin_px"]
		_origin_px = Vector2(float(opx[0]), float(opx[1]))
		_m_per_px = float(rframe.get("m_per_px", 2000.0))
	else:
		var rname := str(W.stream.index.get("region", ""))
		_origin_px = Vector2(1007.0, 686.0) if rname == "pinnacle" else Vector2(1306.0, 1634.0)
		_m_per_px = 2000.0
	_build_overlays()

	var at := _start(use_cmdline_at)
	var pend_at_s := str(KratorGalleryNav.pending_entry.get("at", "")).strip_edges() if use_cmdline_at else ""
	if use_cmdline_at and _cli_cam != "":
		var cp := _cli_cam.split(",", false)
		if cp.size() >= 3:
			at = Vector2(float(cp[0]), float(cp[2]))
	elif use_cmdline_at and _cli_walk_at != "":
		var wp0 := _cli_walk_at.split(",", false)
		if wp0.size() >= 2:
			at = Vector2(float(wp0[0]), float(wp0[1]))
	W.start_at(at.x, at.y)
	if not (use_cmdline_at and (_has_cli_at or _cli_cam != "" or _cli_walk_at != "" or (pend_at_s != "" and pend_at_s != "sq80bzd7ep"))) and str(W.stream.index.get("region", "")) == "oidong-highrift":
		W._yaw = deg_to_rad(173.3)
		W._pitch = deg_to_rad(5.8)
		W._follow(true)
		_pin_reg = Vector3(-154000.2, 2075.0, -26337.9)
		_has_pin = false
		if _pin_node != null:
			_pin_node.visible = false
	if _start_fly and use_cmdline_at:
		W.set_walk_mode(false)
	if use_cmdline_at and _cli_walk_at != "":
		var wp := _cli_walk_at.split(",", false)
		if wp.size() >= 4:
			W._yaw = deg_to_rad(float(wp[2]))
			W._pitch = deg_to_rad(float(wp[3]))
		if wp.size() >= 5 and int(wp[4]) == 1:
			W.first_person = true
		W.walk_at(at.x, at.y, W._yaw)
		W._follow(true)
	if use_cmdline_at and _cli_cam != "":
		var cp2 := _cli_cam.split(",", false)
		if cp2.size() >= 5:
			var eye_r := Vector3(float(cp2[0]), float(cp2[1]), float(cp2[2]))
			var yr := deg_to_rad(float(cp2[3]))
			var pr := deg_to_rad(float(cp2[4]))
			var fwd_r := Vector3(-cos(pr) * sin(yr), sin(pr), -cos(pr) * cos(yr)).normalized()
			W.set_view_region(eye_r, eye_r + fwd_r * 100.0, false, true)

	var sim_path := case_index.get_base_dir() + "/sim.json"
	if FileAccess.file_exists(sim_path):
		var sim = KData.read_json(sim_path)
		if sim is Dictionary:
			traffic = KratorValleyTraffic.make(W.stream.index, sim)
			carts = MultiMeshInstance3D.new()
			carts.name = "Carts"
			W.stream.add_child(carts)

	_sim_crowd = null
	if _npc_talk != null:
		_npc_talk.close_talk()
	if enable_placeholder_crowd and str(W.stream.index.get("region", "")) == "oidong-highrift":
		_sim_crowd = KratorSimCrowdScript.make_oidong(W.stream)
		W.stream.add_child(_sim_crowd)
	if _npc_talk != null:
		var wmesh_n: Node3D = W.get("body_mesh") as Node3D if "body_mesh" in W else null
		_npc_talk.setup(_sim_crowd, W.cam, wmesh_n)

	_trailside_setpieces = KratorTrailsideSetpiecesScript.new()
	_trailside_setpieces.name = "TrailsideSetpieces"
	W.stream.add_child(_trailside_setpieces)
	_trailside_setpieces.populate_from_stream(W.stream)
	_world_stations.clear()
	_world_stations_root = Node3D.new()
	_world_stations_root.name = "WorldHeroStations"
	W.stream.add_child(_world_stations_root)
	var station_world_id := str(W.stream.index.get("region", ""))
	if station_world_id == "":
		station_world_id = case_index
	_world_stations = KratorHeroStationRigScript.place_world_stations(
		_world_stations_root,
		station_world_id,
		func(gx: float, gz: float) -> float: return W.stream.height_at(gx, gz)
	)
	for st_v: Variant in _world_stations:
		var st_n := st_v as Node3D
		if st_n != null:
			st_n.set_process(false)
	_broken_crusts.clear()
	_last_hazard_toast_id = ""
	_hazard_tick_accum = 0.0

	ui.populate_cases(case_index)
	ui.refresh_pois(W.stream, null)
	ui.minimap.populate_from_stream(W.stream)
	ui.minimap_title.text = "MAP — %s" % str(W.stream.index.get("region", "")).to_upper()
	_map_events_n = -1
	_map_relief_t = 0.0
	_apply_layers()
	_update_sun_and_ambience(0.0, true)


func _build_overlays() -> void:
	_overlays = Node3D.new()
	_overlays.name = "HostOverlays"
	W.add_child(_overlays)

	# 3D Gold Cursor Pin Beacon (survey rod + diamond crown + ground ring)
	_pin_node = Node3D.new()
	_pin_node.name = "CursorPin"
	_pin_node.visible = false
	_overlays.add_child(_pin_node)

	var pin_mat := StandardMaterial3D.new()
	pin_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pin_mat.albedo_color = Color(1.0, 0.82, 0.24)
	pin_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var pole := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.08
	cyl.bottom_radius = 0.05
	cyl.height = 6.0
	pole.mesh = cyl
	pole.position = Vector3(0.0, 3.0, 0.0)
	pole.material_override = pin_mat
	pole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pin_node.add_child(pole)

	var head_mi := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.45
	sph.height = 0.90
	sph.radial_segments = 8
	sph.rings = 4
	head_mi.mesh = sph
	head_mi.position = Vector3(0.0, 6.2, 0.0)
	head_mi.material_override = pin_mat
	head_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pin_node.add_child(head_mi)

	var ring_mi := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 1.35
	tor.outer_radius = 1.65
	tor.rings = 24
	tor.ring_segments = 8
	ring_mi.mesh = tor
	ring_mi.position = Vector3(0.0, 0.12, 0.0)
	ring_mi.material_override = pin_mat
	ring_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pin_node.add_child(ring_mi)

	# 3D Polygon / Distance ImmediateMesh
	_poly_mi = MeshInstance3D.new()
	_poly_mi.name = "PolyOverlay"
	_poly_imm = ImmediateMesh.new()
	_poly_mi.mesh = _poly_imm
	var poly_mat := StandardMaterial3D.new()
	poly_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	poly_mat.vertex_color_use_as_albedo = true
	poly_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_poly_mi.material_override = poly_mat
	_poly_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_overlays.add_child(_poly_mi)

	# Pooled OmniLight3D rig for Longsong indoor rooms (butter lamps + window daylight portals) and the subterranean Vault
	_ls_lights.clear()
	_ls_light_regs.clear()
	var is_compat_l := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	var pool_n := 16 if is_compat_l else 128
	for li in pool_n:
		var ol := OmniLight3D.new()
		ol.name = "LongsongLamp_%d" % li
		ol.visible = false
		ol.shadow_enabled = false
		ol.omni_shadow_mode = OmniLight3D.SHADOW_CUBE if is_compat_l else OmniLight3D.SHADOW_DUAL_PARABOLOID
		ol.shadow_bias = 0.04
		ol.shadow_normal_bias = 1.15
		ol.shadow_blur = 1.25
		ol.light_cull_mask = KInteriorsLight.INDOOR_LAYER
		ol.light_specular = 0.08
		ol.light_size = 0.32
		ol.omni_attenuation = 1.55
		_overlays.add_child(ol)
		_ls_lights.append(ol)
		_ls_light_regs.append(Vector3.ZERO)


func _on_stream_rebased(_delta: Vector3) -> void:
	if _has_pin and _pin_node != null:
		_pin_node.position = W.stream.local(_pin_reg.x, _pin_reg.y, _pin_reg.z)
	if not _poly_pts.is_empty():
		_redraw_poly()
	for li in _ls_lights.size():
		var ol := _ls_lights[li] as OmniLight3D
		if ol != null and ol.visible and li < _ls_light_regs.size():
			var rp: Vector3 = _ls_light_regs[li]
			ol.position = W.stream.local(rp.x, rp.y, rp.z)
	if not _world_stations.is_empty() and W != null and W.stream != null:
		KratorHeroStationRigScript.sync_world_stations_to_stream(
			_world_stations,
			W.stream,
			func(gx: float, gz: float) -> float: return W.stream.height_at(gx, gz)
		)


func _resolve_at_token(v: String) -> Variant:
	var I: Dictionary = W.stream.index
	if v == "strongbow":
		var p := W.stream.place("sfgtxw10kr")
		if p.get("arcology") is Dictionary:
			var at: Array = p["arcology"]["at"]
			return Vector2(float(at[0]) + 120.0, float(at[2]))
		if p.has("pin"):
			return Vector2(float(p["pin"][0]), float(p["pin"][1]))
	var by_place := W.stream.place(v)
	if not by_place.is_empty() and by_place.has("pin"):
		if v == "sq80bzd7ep" and str(I.get("region", "")) == "oidong-highrift":
			return Vector2(-154000.2, -26337.9)
		return Vector2(float(by_place["pin"][0]), float(by_place["pin"][1]))
	for pl in I.get("places", []):
		if str(pl.get("name", "")).to_lower().find(v.to_lower()) >= 0 and pl.has("pin"):
			return Vector2(float(pl["pin"][0]), float(pl["pin"][1]))
	if W.stream.stream_villages != null:
		var fv: Dictionary = W.stream.stream_villages.find_village(v)
		if not fv.is_empty():
			return Vector2(float(fv["x"]), float(fv["z"]))
	var xz := v.split(",")
	if xz.size() == 2:
		return Vector2(float(xz[0]), float(xz[1]))
	return null


func _start(use_cmdline_at := true) -> Vector2:
	var I: Dictionary = W.stream.index
	if use_cmdline_at:
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--at="):
				var resolved_cli: Variant = _resolve_at_token(a.trim_prefix("--at=").strip_edges())
				if resolved_cli is Vector2:
					return resolved_cli as Vector2
		var pend_at := str(KratorGalleryNav.pending_entry.get("at", "")).strip_edges()
		if pend_at != "":
			var resolved_pend: Variant = _resolve_at_token(pend_at)
			if resolved_pend is Vector2:
				return resolved_pend as Vector2
	if str(I.get("region", "")) == "oidong-highrift":
		return Vector2(-154000.2, -26337.9)
	var r := _road(Vector2.ZERO)
	if r.size() > 0:
		return Vector2(r[0][0], r[0][1])
	var pls: Array = I.get("places", [])
	if pls.size() > 0 and pls[0].has("pin"):
		return Vector2(float(pls[0]["pin"][0]), float(pls[0]["pin"][1]))
	return Vector2.ZERO


func _road(near: Vector2) -> Array:
	var I: Dictionary = W.stream.index
	if I.get("route") is Dictionary and I["route"].has("link"):
		var R := W.stream.road(str(I["route"]["link"]))
		var pts := []
		for p in R.get("pts", []):
			pts.append([float(p[0]), float(p[1])])
		if R.get("from") != I["route"].get("from"):
			pts.reverse()
		return pts
	var best_pts := []
	var best_d := INF
	for R in I.get("roads", []):
		for p in R.get("pts", []):
			var d := Vector2(float(p[0]), float(p[1])).distance_to(near)
			if d < best_d:
				best_d = d
				best_pts = R.get("pts", [])
	var out := []
	for p in best_pts:
		out.append([float(p[0]), float(p[1])])
	return out


func _toggle_ride_road() -> void:
	if W.driving:
		W.driving = false
		return
	var here := W.focus_region_xz()
	var pts := _road(here)
	if pts.is_empty():
		return
	var best := 0
	var bd := INF
	for i in pts.size():
		var d := Vector2(pts[i][0], pts[i][1]).distance_to(here)
		if d < bd:
			bd = d
			best = i
	W.drive(pts.slice(best), 40.0)


func _go_to_poi(poi: Dictionary) -> void:
	if poi.is_empty():
		return
	var rpoi := KratorHostUI.resolve_poi(W.stream, poi, KratorWorldWalk.LOAD_R, KratorWorldWalk.KEEP_R)
	var eye: Vector3 = rpoi["eye"]
	var target: Vector3 = rpoi["target"]
	var as_walk := bool(rpoi.get("walk", false))
	var exact_eye := bool(rpoi.get("exact", false)) or str(rpoi.get("kind", "")) in ["interior", "vault"]
	W.set_view_region(eye, target, as_walk, exact_eye)
	_last_event_n = W.stream.events.size()
	_last_places_n = W.stream.places_open.size()
	_apply_layers()
	_update_sun_and_ambience(0.0, true)


func _place_pin(reg_pt: Vector3) -> void:
	_has_pin = true
	_pin_reg = reg_pt
	_pin_node.position = W.stream.local(reg_pt.x, reg_pt.y, reg_pt.z)
	_pin_node.visible = true
	ui.refresh_pois(W.stream, _pin_reg)


func _clear_pin() -> void:
	_has_pin = false
	if _pin_node != null:
		_pin_node.visible = false
	ui.refresh_pois(W.stream, null)


func _on_pin_action(act: String) -> void:
	if not _has_pin:
		return
	if act == "fly":
		W.fly_to_point(_pin_reg, 75.0)
	elif act == "walk":
		W.walk_at(_pin_reg.x, _pin_reg.z)
	elif act == "clear":
		_clear_pin()


func _on_minimap_picked(xz: Vector2, shift: bool, _rec: Dictionary) -> void:
	if W == null:
		return
	if shift or W.walk_mode:
		W.walk_at(xz.x, xz.y)
	else:
		var gh := W.stream.height_at(xz.x, xz.y)
		W.fly_to_point(Vector3(xz.x, gh if is_finite(gh) else W.cam_region().y - 100.0, xz.y), 140.0)
	_last_event_n = -1


func _on_tool_changed(t: String) -> void:
	_inspect_locked = false
	if t == "poly":
		_update_poly_readout()
	elif t == "inspect":
		ui.set_detail_text("OBJECT & RECORD INSPECTOR", "Hover any terrain, building, camp piece, or tree to inspect its core/tags record and shader; click to lock.", false)


func _on_poly_action(act: String) -> void:
	if act == "undo" and not _poly_pts.is_empty():
		_poly_pts.pop_back()
		_redraw_poly()
		_update_poly_readout()
	elif act == "clear":
		_poly_pts.clear()
		_redraw_poly()
		_update_poly_readout()
	elif act == "copy" and not _poly_pts.is_empty():
		var arr := []
		for p in _poly_pts:
			var pv: Vector3 = p
			arr.append([snappedf(pv.x, 0.1), snappedf(pv.z, 0.1)])
		DisplayServer.clipboard_set(JSON.stringify(arr))
		ui.flash_copied("Copied Poly!")


func _redraw_poly() -> void:
	if _poly_imm == null:
		return
	_poly_imm.clear_surfaces()
	if _poly_pts.is_empty():
		return
	_poly_imm.surface_begin(Mesh.PRIMITIVE_LINES)
	var c_post := Color(1.0, 0.84, 0.28)
	var c_seg := Color(0.38, 0.92, 1.0)
	var c_close := Color(1.0, 0.65, 0.24)
	for i in _poly_pts.size():
		var p: Vector3 = _poly_pts[i]
		var lp := W.stream.local(p.x, p.y + 0.18, p.z)
		_poly_imm.surface_set_color(c_post)
		_poly_imm.surface_add_vertex(lp)
		_poly_imm.surface_add_vertex(lp + Vector3(0.0, 2.2, 0.0))
		if i > 0:
			var prev: Vector3 = _poly_pts[i - 1]
			var lprev := W.stream.local(prev.x, prev.y + 0.24, prev.z)
			_poly_imm.surface_set_color(c_seg)
			_poly_imm.surface_add_vertex(lprev)
			_poly_imm.surface_add_vertex(lp + Vector3(0.0, 0.06, 0.0))
	if _poly_pts.size() >= 3:
		var p_last: Vector3 = _poly_pts[-1]
		var p_first: Vector3 = _poly_pts[0]
		_poly_imm.surface_set_color(c_close)
		_poly_imm.surface_add_vertex(W.stream.local(p_last.x, p_last.y + 0.24, p_last.z))
		_poly_imm.surface_add_vertex(W.stream.local(p_first.x, p_first.y + 0.24, p_first.z))
	_poly_imm.surface_end()


func _update_poly_readout() -> void:
	if _poly_pts.is_empty():
		ui.set_detail_text("POLYGON & DISTANCE MEASURE (P)", "Click points in 3D to measure path distance, elevation delta, and closed polygon area.", true)
		return
	var total := 0.0
	var last_seg := 0.0
	for i in range(1, _poly_pts.size()):
		last_seg = (_poly_pts[i] as Vector3).distance_to(_poly_pts[i - 1] as Vector3)
		total += last_seg
	var dy := (_poly_pts[-1] as Vector3).y - (_poly_pts[0] as Vector3).y
	var area := 0.0
	if _poly_pts.size() >= 3:
		for i in _poly_pts.size():
			var a: Vector3 = _poly_pts[i]
			var b: Vector3 = _poly_pts[(i + 1) % _poly_pts.size()]
			area += a.x * b.z - b.x * a.z
		area = absf(area) * 0.5
	var p_last: Vector3 = _poly_pts[-1]
	var txt := "Vertices: %d   Last: [%.1f, %.1f, %.1f]\nPath length: %.1f m   Last seg: %.1f m   Δy: %+.1f m" % [
		_poly_pts.size(), p_last.x, p_last.y, p_last.z, total, last_seg, dy]
	if _poly_pts.size() >= 3:
		var close_d := (_poly_pts[-1] as Vector3).distance_to(_poly_pts[0] as Vector3)
		txt += "\nClosed perimeter: %.1f m   2D Area: %.1f m² (%.2f ha)" % [total + close_d, area, area / 10000.0]
	ui.set_detail_text("POLYGON & DISTANCE MEASURE (P)", txt, true)


func _copy_camera_view() -> void:
	var cr := W.cam_region()
	var lk := W.look_region(50.0)
	var payload := {
		"region": str(W.stream.index.get("region", "")),
		"mode": "walk" if W.walk_mode else "fly",
		"cam": [snappedf(cr.x, 0.1), snappedf(cr.y, 0.1), snappedf(cr.z, 0.1)],
		"look": [snappedf(lk.x, 0.1), snappedf(lk.y, 0.1), snappedf(lk.z, 0.1)],
		"yaw_deg": snappedf(fposmod(rad_to_deg(W._yaw), 360.0), 0.1),
		"pitch_deg": snappedf(rad_to_deg(W._pitch), 0.1)
	}
	if _has_pin:
		payload["pin"] = [snappedf(_pin_reg.x, 0.1), snappedf(_pin_reg.y, 0.1), snappedf(_pin_reg.z, 0.1)]
	DisplayServer.clipboard_set(JSON.stringify(payload))
	ui.flash_copied("Copied View!")


func _copy_xz() -> void:
	var xz := Vector2(_pin_reg.x, _pin_reg.z) if _has_pin else W.focus_region_xz()
	DisplayServer.clipboard_set("%.1f, %.1f" % [xz.x, xz.y])
	ui.flash_copied("Copied XZ!")


func _apply_layers() -> void:
	if W == null:
		return
	_door_rigs_dirty = true
	W.stream.set_flora_visible(_flora_vis)
	for cid in W.stream.chunks:
		var cw: Node3D = W.stream.chunks[cid]
		var vnode := cw.get_node_or_null("Villages") as Node3D
		if vnode != null:
			vnode.visible = _builds_vis
	for pid in W.stream.places_open:
		var pw: Node3D = W.stream.places_open[pid]
		if not pw.has_meta("door_rig"):
			var prig := KratorKitDoors.create_rig(pw, "PlaceDoors")
			KratorKitDoors.add_world_doors(prig, pw, true)
			pw.set_meta("door_rig", prig)
		elif pw.has_node("PlaceDoors"):
			(pw.get_node("PlaceDoors") as Node3D).visible = _builds_vis
		var items := pw.get_node_or_null("Items")
		if items != null:
			for it in items.get_children():
				if it is Node3D:
					var is_flora := str((it.get_meta("krator", {}) as Dictionary).get("kit", "")) == "flora"
					(it as Node3D).visible = _flora_vis if is_flora else _builds_vis
		var bk := pw.get_node_or_null("Buckets")
		if bk != null:
			for b in bk.get_children():
				if b is MeshInstance3D:
					var is_fl := KratorWorldStream._is_foliage_bucket(b as MeshInstance3D)
					(b as MeshInstance3D).visible = _flora_vis if is_fl else _builds_vis
		var arc := pw.get_node_or_null("Arcology") as Node3D
		if arc != null:
			arc.visible = _builds_vis
		var mon := pw.get_node_or_null("Monastery") as Node3D
		if mon != null:
			mon.visible = _builds_vis or _flora_vis
			var m_it := mon.get_node_or_null("Items")
			if m_it != null:
				for it in m_it.get_children():
					if it is Node3D:
						var is_mfl := str((it.get_meta("krator", {}) as Dictionary).get("kit", "")) == "flora"
						(it as Node3D).visible = _flora_vis if is_mfl else _builds_vis
			var m_bk := mon.get_node_or_null("Buckets")
			if m_bk != null:
				for b in m_bk.get_children():
					if b is MeshInstance3D:
						if (b as Node).get_meta("krator_indoor_consumed", false):
							(b as MeshInstance3D).visible = false
						else:
							var is_bfl := KratorWorldStream._is_foliage_bucket(b as MeshInstance3D)
							(b as MeshInstance3D).visible = _flora_vis if is_bfl else _builds_vis
			var m_sh := mon.get_node_or_null("IndoorShells") as Node3D
			if m_sh != null:
				m_sh.visible = _builds_vis
			var m_gnd := mon.get_node_or_null("Terrain") as Node3D
			if m_gnd != null:
				m_gnd.visible = true
	_refresh_longsong_lights(true, 0.0)


# Raycasts physics (Terrain, Buckets, Arcology) and falls back to heightfield ray-marching for distant chunks
func _raycast_world(screen_pos: Vector2) -> Dictionary:
	if W == null or not W.cam.is_inside_tree():
		return {}
	var ro := W.cam.project_ray_origin(screen_pos)
	var rd := W.cam.project_ray_normal(screen_pos)
	if get_world_3d() != null:
		var sp := get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(ro, ro + rd * 14000.0)
		q.exclude = [W.walker.get_rid()]
		var hit := sp.intersect_ray(q)
		if not hit.is_empty():
			var hp_local := W.to_local(hit["position"] as Vector3)
			var reg_arr: Array = W.stream.region(hp_local)
			return {
				"local": hp_local,
				"region": Vector3(float(reg_arr[0]), float(reg_arr[1]), float(reg_arr[2])),
				"normal": hit.get("normal", Vector3.UP),
				"collider": hit.get("collider"),
				"dist": ro.distance_to(hit["position"] as Vector3)
			}
	# Fallback heightfield march for distant uncollided terrain
	var cr := W.cam_region()
	var prev_t := 2.0
	var prev_above := INF
	for step_i in range(1, 65):
		var t := 2.0 + pow(float(step_i) / 64.0, 2.1) * 28000.0
		var pt := cr + rd * t
		var gh := W.stream.height_at(pt.x, pt.z)
		if is_finite(gh):
			var above := pt.y - gh
			if above <= 0.0 and prev_above > 0.0 and is_finite(prev_above):
				var lo := prev_t
				var hi := t
				for _b in 8:
					var mid := 0.5 * (lo + hi)
					var mp := cr + rd * mid
					var mh := W.stream.height_at(mp.x, mp.z)
					if is_finite(mh) and mp.y <= mh:
						hi = mid
					else:
						lo = mid
				var hit_reg := cr + rd * hi
				var fh := W.stream.height_at(hit_reg.x, hit_reg.z)
				if is_finite(fh):
					hit_reg.y = fh
				return {
					"local": W.stream.local(hit_reg.x, hit_reg.y, hit_reg.z),
					"normal": Vector3.UP,
					"region": hit_reg,
					"collider": null,
					"dist": hi
				}
			prev_above = above
		prev_t = t
	return {}


# Picks interactive doors, MultiMesh instances (trees, bridges, camp items, Monastery furniture) & solid Buckets / Terrain for the Inspector
func _inspect_at(screen_pos: Vector2) -> String:
	var hit := _raycast_world(screen_pos)
	var hit_col: Object = hit.get("collider", null)
	if hit_col is Node and (hit_col as Node).has_meta("krator_door_entry"):
		var dent: Dictionary = (hit_col as Node).get_meta("krator_door_entry")
		var d_res := KratorObjectInspector._build_door_result(dent, hit["region"] as Vector3, float(hit.get("dist", 0.0)))
		return str(d_res.get("body", ""))
	var ro := W.cam.project_ray_origin(screen_pos)
	var rd := W.cam.project_ray_normal(screen_pos)
	var best_t: float = float(hit.get("dist", 4000.0))

	# Check nearby MultiMesh instances in open places & nested Monastery (flora, bridges, site items, indoor furniture)
	var best_inst := {}
	for pid in W.stream.places_open:
		var pw: Node3D = W.stream.places_open[pid]
		var roots := [pw]
		var mon_n := pw.get_node_or_null("Monastery") as Node3D
		if mon_n != null and mon_n.visible:
			roots.append(mon_n)
		for rnode in roots:
			var items := (rnode as Node3D).get_node_or_null("Items")
			if items == null or not items.visible:
				continue
			var tags: Dictionary = (rnode as Node3D).get_meta("tags", pw.get_meta("tags", {}))
			for child in items.get_children():
				var mmi := child as MultiMeshInstance3D
				if mmi == null or not mmi.visible or mmi.multimesh == null or mmi.multimesh.mesh == null:
					continue
				var mm := mmi.multimesh
				var aabb := mm.mesh.get_aabb()
				var buf := mm.buffer
				var stride := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
				for i in mm.instance_count:
					var o := i * stride
					var sx := Vector3(buf[o], buf[o + 4], buf[o + 8]).length()
					var sy := Vector3(buf[o + 1], buf[o + 5], buf[o + 9]).length()
					var base_w := mmi.to_global(Vector3(buf[o + 3], buf[o + 7], buf[o + 11]))
					var c_w := base_w + Vector3(0.0, (aabb.position.y + aabb.size.y * 0.5) * sy, 0.0)
					var rad := maxf(maxf(aabb.size.x, aabb.size.z) * 0.45 * sx, 0.35)
					var half_h := maxf(aabb.size.y * 0.5 * sy, 0.35)
					var to_c := c_w - ro
					var proj := to_c.dot(rd)
					if proj < 0.3 or proj > best_t + rad:
						continue
					var closest := ro + rd * proj
					var dxz := Vector2(closest.x - c_w.x, closest.z - c_w.z).length()
					var dy := absf(closest.y - c_w.y)
					if dxz <= rad and dy <= half_h and proj - rad * 0.35 < best_t:
						best_t = maxf(0.3, proj - rad * 0.35)
						var r_arr: Array = W.stream.region(W.to_local(base_w))
						var reg_pos := Vector3(float(r_arr[0]), float(r_arr[1]), float(r_arr[2]))
						best_inst = {"mmi": mmi, "idx": i, "place": pid, "tags": tags, "pos": reg_pos, "dist": proj, "height": aabb.size.y * sy}

	if not best_inst.is_empty():
		var mmi: MultiMeshInstance3D = best_inst["mmi"]
		var idx: int = best_inst["idx"]
		var kmeta: Dictionary = mmi.get_meta("krator", {})
		var tags: Dictionary = best_inst["tags"]
		var p: Vector3 = best_inst["pos"]
		var uids: PackedStringArray = mmi.get_meta("krator_records", PackedStringArray())
		var uid := uids[idx] if idx < uids.size() else ""
		var set_id := str(mmi.get_meta("krator_record", ""))
		var owners: Array = mmi.get_meta("krator_owners", [])
		var own_id := str(owners[idx]) if idx < owners.size() and owners[idx] != null else ""
		var rec: Dictionary = tags.get(own_id, tags.get(set_id, {}))
		var sh_name := _shader_label(mmi.material_override)
		var lines := PackedStringArray()
		lines.append("Item:     %s  (instance #%d of %d, %.1f m away)" % [str(kmeta.get("label", kmeta.get("name", "?"))), idx, int(kmeta.get("count", 0)), float(best_inst["dist"])])
		lines.append("Coords:   x %.1f   y %.1f   z %.1f   (H ~%.1f m, place %s)" % [p.x, p.y, p.z, float(best_inst["height"]), str(best_inst["place"])])
		if not rec.is_empty():
			lines.append("Record:   id=%s  class=%s  kind=%s  name=%s%s" % [
				str(rec.get("id", set_id)), str(rec.get("class", "?")), str(rec.get("kind", "?")),
				str(rec.get("name", "?")), ("  uid=" + uid if uid != "" else "")])
		lines.append("Shader:   %s   mat=%s" % [sh_name, str(kmeta.get("material", "?"))])
		return "\n".join(lines)

	if hit.is_empty():
		return "Sky / Horizon (no surface under cursor)"

	var reg: Vector3 = hit["region"]
	var dist := float(hit["dist"])
	var col = hit.get("collider")
	if col is Node and (col as Node).has_meta("krator_station_rig"):
		var st_hit := (col as Node).get_meta("krator_station_rig") as Node3D
		if st_hit != null and is_instance_valid(st_hit):
			var lines_st := PackedStringArray()
			lines_st.append("Station:  %s  (%.1f m away)" % [str(st_hit.get("title")), dist])
			var lmk := str(st_hit.get_meta("landmark", ""))
			if lmk != "":
				lines_st.append("Landmark: %s  (id=%s)" % [lmk, str(st_hit.get("station_id"))])
			lines_st.append("Action:   [E] %s" % str(st_hit.get("prompt")))
			lines_st.append("Coords:   x %.1f   y %.1f   z %.1f" % [reg.x, reg.y, reg.z])
			return "\n".join(lines_st)
	if col is Node and (col as Node).has_meta("krator_village_shapes"):
		var shapes_arr: Array = (col as Node).get_meta("krator_village_shapes")
		var best_vi := {}
		var best_vd := INF
		for vi_raw in shapes_arr:
			if vi_raw is Dictionary and (vi_raw as Dictionary).get("pos") is Vector3:
				var vp: Vector3 = (vi_raw as Dictionary)["pos"]
				var d2 := Vector2(vp.x - reg.x, vp.z - reg.z).length()
				if d2 < best_vd:
					best_vd = d2
					best_vi = vi_raw
		if not best_vi.is_empty():
			var lines_v := PackedStringArray()
			lines_v.append("Building: %s  (%s, %.1f m away)" % [str(best_vi.get("key", "?")), str(best_vi.get("role", "house")), dist])
			lines_v.append("Village:  %s  (%s, pop %d)" % [str(best_vi.get("village", "?")), str(best_vi.get("culture", "xanadu")), int(best_vi.get("pop", 0))])
			lines_v.append("Coords:   x %.1f   y %.1f   z %.1f   id=%s" % [reg.x, reg.y, reg.z, str(best_vi.get("id", "?"))])
			lines_v.append("Shader:   library.gdshader (kits/xanadu)")
			return "\n".join(lines_v)
	var parent_mi := (col as Node).get_parent() as MeshInstance3D if col is Node else null
	if parent_mi != null and parent_mi.name.begins_with("bucket_"):
		var pw := parent_mi.get_parent().get_parent()
		var tags: Dictionary = pw.get_meta("tags", {}) if pw != null and pw.has_meta("tags") else {}
		var kmeta: Dictionary = parent_mi.get_meta("krator", {})
		var rids: PackedStringArray = parent_mi.get_meta("krator_record_ids", PackedStringArray())
		var best_rec := _nearest_record_at(tags, rids, reg)
		var lines := PackedStringArray()
		lines.append("Bucket:   %s  (%s, %.1f m away)" % [str(kmeta.get("label", "?")), parent_mi.name, dist])
		lines.append("Coords:   x %.1f   y %.1f   z %.1f" % [reg.x, reg.y, reg.z])
		if not best_rec.is_empty():
			lines.append("Record:   id=%s  uid=%s  class=%s  kind=%s  name=%s" % [
				str(best_rec.get("id", "?")), str(best_rec.get("uid", "?")),
				str(best_rec.get("class", "?")), str(best_rec.get("kind", "?")), str(best_rec.get("name", best_rec.get("kind", "?")))])
		lines.append("Shader:   %s   mat=%s" % [_shader_label(parent_mi.material_override), str(kmeta.get("material", "?"))])
		return "\n".join(lines)

	var nrm: Vector3 = hit.get("normal", Vector3.UP)
	var slope_deg := rad_to_deg(acos(clampf(absf(nrm.y), 0.0, 1.0)))
	var plc := W.stream.place_covering(reg.x, reg.z)
	var chk := W.stream.covering(reg.x, reg.z)
	return "Terrain:  %s  (%.1f m away)\nCoords:   x %.1f   y %.1f   z %.1f   slope %.1f°\nShader:   terrain.gdshader (S3/S4 PBR detail + cavity AO)" % [
		("Place " + plc + " (8 m grid)" if plc != "" else "Chunk " + chk + " (64 m grid)"),
		dist, reg.x, reg.y, reg.z, slope_deg]


static func _nearest_record_at(tags: Dictionary, rids: PackedStringArray, reg: Vector3) -> Dictionary:
	var best := {}
	var best_d := INF
	for id in rids:
		if tags.has(id):
			var r: Dictionary = tags[id]
			if r.get("at") is Array:
				var at: Array = r["at"]
				var d := Vector2(float(at[0]) - reg.x, float(at[2]) - reg.z).length()
				if d < best_d:
					best_d = d
					best = r
	if best.is_empty() and rids.size() > 0 and tags.has(rids[0]):
		return tags[rids[0]]
	return best


static func _shader_label(mat: Material) -> String:
	if mat is ShaderMaterial and (mat as ShaderMaterial).shader != null:
		return (mat as ShaderMaterial).shader.resource_path.get_file()
	if mat is StandardMaterial3D:
		return "StandardMaterial3D"
	return "none"


func _check_indoors() -> bool:
	_in_vault = false
	_indoor_room_id = ""
	var probe_reg: Vector3
	if not W.walk_mode:
		probe_reg = W.cam_region()
	else:
		var wxz := W.region_xz()
		probe_reg = Vector3(wxz.x, W.feet_y() + 1.15, wxz.y)
	var mrm := W.stream.monastery_room_at(probe_reg, 0.55)
	if not mrm.is_empty():
		_in_vault = bool(mrm.get("vault", false))
		_indoor_room_id = str(mrm.get("id", ""))
		return true
	var probe_g := W.cam.global_position if not W.walk_mode else (W.walker.global_position + Vector3(0.0, 0.5, 0.0))
	for pid in W.stream.places_open:
		var pw: Node3D = W.stream.places_open[pid]
		var frame := pw.get_node_or_null("PageFrame") as Node3D
		var host: Node = frame if (frame != null and frame.has_meta("rooms")) else pw
		if host.has_meta("rooms") and host is Node3D and (host as Node3D).is_inside_tree():
			var p_in_host := (host as Node3D).to_local(probe_g)
			var rid_other := KratorLampPool.room_at(host.get_meta("rooms"), p_in_host)
			if rid_other != "":
				_indoor_room_id = rid_other
				return true
	return false


func _refresh_longsong_lights(force: bool, dt := 0.0) -> void:
	if W == null or _ls_lights.is_empty():
		return
	_ls_light_timer += dt
	if not force and _ls_light_timer < 0.18:
		return
	_ls_light_timer = 0.0
	var mon: Node3D = null
	for pid in W.stream.places_open:
		var pw: Node3D = W.stream.places_open[pid]
		var mn := pw.get_node_or_null("Monastery") as Node3D
		if mn != null and mn.has_meta("interiors_meta") and mn.has_meta("monastery"):
			mon = mn
			break
	var sun_up := KInteriorsLight.sun_up(sun)
	var night_k := 1.0 - sun_up
	var cr := W.cam_region()
	var is_compat := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	var max_l := mini(16 if is_compat else 128, _ls_lights.size())
	var in_mon_reach := false
	var M: Dictionary = {}
	var imeta: Dictionary = {}
	var m_orig := Vector3.ZERO
	var ry := 0.0
	var m_rot := Basis.IDENTITY
	var lp := Vector3.ZERO
	if mon != null:
		KInteriorsLight.update_uniforms(mon, sun_up, 0.72 + 1.05 * night_k, _mask_indoor_sun, _use_corner_ao)
		M = mon.get_meta("monastery")
		imeta = mon.get_meta("interiors_meta")
		var mat_at: Array = M.get("at", [0.0, 0.0, 0.0])
		m_orig = Vector3(float(mat_at[0]), float(mat_at[1]), float(mat_at[2]))
		ry = float(M.get("ry", 0.0))
		m_rot = Basis(Vector3.UP, ry)
		lp = Basis(Vector3.UP, -ry) * (cr - m_orig)
		in_mon_reach = absf(lp.x) <= 420.0 and absf(lp.z) <= 380.0
	if not in_mon_reach:
		var v_chosen := _pick_stream_village_lights(cr, sun_up, mini(32, max_l))
		for i in _ls_lights.size():
			var ol_v := _ls_lights[i] as OmniLight3D
			if i < v_chosen.size():
				var vc: Dictionary = v_chosen[i]
				var vrp: Vector3 = vc["reg_pos"]
				_ls_light_regs[i] = vrp
				ol_v.position = W.stream.local(vrp.x, vrp.y, vrp.z)
				ol_v.light_cull_mask = 1
				ol_v.light_color = vc["color"]
				ol_v.light_energy = float(vc["energy"]) * (1.25 if is_compat else 1.0)
				ol_v.omni_range = float(vc["range"])
				ol_v.omni_attenuation = 1.45
				ol_v.light_specular = 0.08
				ol_v.shadow_enabled = false
				ol_v.visible = true
			else:
				ol_v.visible = false
				ol_v.shadow_enabled = false
		return
	var chosen := []   # Array of Dictionaries {reg_pos, color, energy, range, shadow}
	if _in_vault or lp.y < -1.5:
		var Ldict: Dictionary = imeta.get("lights", {})
		var pulse := 0.88 + 0.18 * sin(Time.get_ticks_msec() * 0.0012)
		var lk_reg := W.look_region(14.0)
		var lk_lp := Basis(Vector3.UP, -ry) * (lk_reg - m_orig)
		var v_cand := []
		for vl in Ldict.get("vault", []):
			var vp := Vector3(float(vl[0]), float(vl[1]), float(vl[2]))
			var d_eye := vp.distance_to(lp)
			var d_lk := vp.distance_to(lk_lp)
			var d_eff := minf(d_eye, d_lk * 0.85)
			if d_eff <= 185.0:
				var col := KData.colour(str(vl[3]), true)
				var raw_k := float(vl[4])
				var raw_r := float(vl[5])
				var vfade := 1.0 - smoothstep(140.0, 185.0, d_eff)
				var en := raw_k * 2.55 * (pulse if vp.y < -30.0 else 1.0) * vfade
				var rng := maxf(11.0, raw_r * 1.4)
				var sort_key := (d_eff + 3.5) / maxf(0.35, raw_k * (raw_r / 11.0))
				v_cand.append({"score": sort_key, "reg_pos": m_orig + m_rot * vp, "color": col, "energy": en, "range": rng, "shadow": false})
		v_cand.sort_custom(func(a, b): return float(a["score"]) < float(b["score"]))
		for vi in mini(max_l, v_cand.size()):
			var vd: Dictionary = v_cand[vi]
			if vi < 2:
				vd["shadow"] = true
			chosen.append(vd)
	elif _indoors and _indoor_room_id != "":
		chosen = KInteriorsLight.pick_pool(imeta, M, lp, _indoor_room_id, sun_up, max_l, 2)
	else:
		# Standing outdoors on courtyards/avenues: keep interior lamps within 115 m visible through open doorways/windows
		var Ldict_o: Dictionary = imeta.get("lights", {})
		var o_cand := []
		for rl in Ldict_o.get("lamps", []):
			if not (rl is Array) or (rl as Array).size() < 6:
				continue
			var rp := Vector3(float(rl[0]), float(rl[1]), float(rl[2]))
			var ld2 := rp.distance_squared_to(lp)
			if ld2 > 115.0 * 115.0:
				continue
			var ld := sqrt(ld2)
			var ofade := 1.0 - smoothstep(85.0, 115.0, ld)
			var amp := float(rl[3])
			o_cand.append({
				"score": ld2 / maxf(0.35, amp),
				"reg_pos": m_orig + m_rot * rp,
				"color": Color(1.0, 0.76, 0.44),
				"energy": amp * (0.65 + 1.05 * night_k) * ofade,
				"range": maxf(7.5, float(rl[4]) * 1.15),
				"shadow": false,
			})
		o_cand.sort_custom(func(a, b): return float(a["score"]) < float(b["score"]))
		for oi in mini(max_l / 2, o_cand.size()):
			chosen.append(o_cand[oi])
	var m_items := mon.get_node_or_null("Items")
	if m_items != null and _builds_vis:
		var furn_cache: Array
		if mon.has_meta("_furn_cell_cache"):
			furn_cache = mon.get_meta("_furn_cell_cache") as Array
		else:
			furn_cache = []
			for ch in m_items.get_children():
				var fmmi := ch as MultiMeshInstance3D
				if fmmi == null or not fmmi.has_meta("furn_pts"):
					continue
				fmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var pts_c: PackedVector3Array = fmmi.get_meta("furn_pts")
				if pts_c.is_empty():
					continue
				var lo_p := pts_c[0]
				var hi_p := pts_c[0]
				for fp_i in pts_c:
					lo_p = lo_p.min(fp_i)
					hi_p = hi_p.max(fp_i)
				var ctr := (lo_p + hi_p) * 0.5
				var ext := (hi_p - lo_p) * 0.5
				furn_cache.append([fmmi, ctr.x, ctr.y, ctr.z, Vector2(ext.x, ext.z).length(), ext.y])
			mon.set_meta("_furn_cell_cache", furn_cache)
		var near_xz := 95.0 if _indoors else 85.0
		var near_y := 28.0 if _indoors else 26.0
		for fc_raw in furn_cache:
			var fc: Array = fc_raw
			var fmmi_c := fc[0] as MultiMeshInstance3D
			var dy_f := absf(float(fc[2]) - lp.y) - float(fc[5])
			if dy_f > near_y:
				fmmi_c.visible = false
				continue
			var dx_f := float(fc[1]) - lp.x
			var dz_f := float(fc[3]) - lp.z
			var r_lim := near_xz + float(fc[4])
			fmmi_c.visible = (dx_f * dx_f + dz_f * dz_f) <= r_lim * r_lim
	for i in _ls_lights.size():
		var ol := _ls_lights[i] as OmniLight3D
		if i < mini(max_l, chosen.size()):
			var c_entry: Dictionary = chosen[i]
			var rpos: Vector3 = c_entry["reg_pos"]
			_ls_light_regs[i] = rpos
			ol.position = W.stream.local(rpos.x, rpos.y, rpos.z)
			ol.light_cull_mask = KInteriorsLight.INDOOR_LAYER
			ol.light_color = c_entry["color"]
			ol.light_energy = float(c_entry["energy"]) * (1.25 if is_compat else 1.0)
			ol.omni_range = float(c_entry["range"])
			ol.omni_attenuation = 0.92 if _in_vault else 1.55
			var def_spec := 0.14 if _in_vault else 0.025
			ol.light_specular = float(c_entry.get("specular", def_spec))
			ol.shadow_enabled = bool(c_entry.get("shadow", false))
			ol.visible = true
		else:
			ol.visible = false
			ol.shadow_enabled = false
			ol.light_energy = 0.0


func _pick_stream_village_lights(cr: Vector3, sun_up: float, max_l: int) -> Array:
	if W == null or not _builds_vis or sun_up > 0.78:
		return []
	var night_w := 1.0 - smoothstep(0.18, 0.76, sun_up)
	if night_w <= 0.01:
		return []
	var reach := 220.0
	var reach2 := reach * reach
	var cands := []
	for cid in W.stream.chunks:
		var cw: Node3D = W.stream.chunks[cid]
		if not cw.has_meta("village_lamps"):
			continue
		var cbox := W.stream.chunk_box(str(cid))
		if cbox.size() >= 4 and KratorWorldStream.box_dist(cbox, cr.x, cr.z) > reach + 60.0:
			continue
		var ldata: PackedFloat32Array = cw.get_meta("village_lamps")
		var nl := ldata.size() / 5
		for k in nl:
			var o5 := k * 5
			var lx := ldata[o5]; var ly := ldata[o5 + 1]; var lz := ldata[o5 + 2]
			var dx := lx - cr.x; var dy := ly - cr.y; var dz := lz - cr.z
			var d2 := dx * dx + dy * dy + dz * dz
			if d2 > reach2:
				continue
			var d := sqrt(d2)
			var fade := 1.0 - smoothstep(155.0, reach, d)
			var amp := ldata[o5 + 3]
			cands.append({
				"score": d2 / maxf(0.35, amp),
				"reg_pos": Vector3(lx, ly, lz),
				"color": Color(1.0, 0.73, 0.39),
				"energy": amp * 1.45 * night_w * fade,
				"range": ldata[o5 + 4],
			})
	if cands.is_empty():
		return []
	cands.sort_custom(func(a, b): return float(a["score"]) < float(b["score"]))
	return cands.slice(0, mini(max_l, cands.size()))


func _update_sun_and_ambience(dt: float, snap: bool) -> void:
	var hr := fmod(minute, 1440.0) / 60.0
	var day_idx := floorf(minute / 1440.0)
	if W != null:
		_indoors = _check_indoors()
	if sky_node != null:
		var wind_mult := 0.0
		if rate > 0.0:
			wind_mult = rate if rate <= 2.0 else minf(6.5, 1.0 + 0.92 * log(rate))
		sky_node._t += dt * wind_mult
		var atm_sync = get_node_or_null("/root/Atmos")
		if atm_sync != null:
			atm_sync.paused = true
			atm_sync.t = sky_node._t
		sky_node.hour = hr
		sky_node.day = season_day + day_idx
		var base_y := 0.0
		var cr := Vector3(0.0, 1.7, 0.0)
		if W != null:
			cr = W.cam_region()
			sky_node.site_px = _origin_px + Vector2(cr.x, cr.z) / maxf(1.0, _m_per_px)
			var gh := W.stream.height_at(cr.x, cr.z)
			base_y = maxf(0.0, gh if is_finite(gh) else cr.y)
		sky_node.preset["clouds"]["height"] = maxf(1800.0, base_y + 1650.0)
		sky_node.preset["clouds"]["cirrusHeight"] = maxf(9000.0, base_y + 7200.0)
		sky_node._update()
		if air != null:
			var atm_w = get_node_or_null("/root/Atmos")
			var wx: Dictionary = atm_w.W if atm_w != null and "weather_on" in atm_w and atm_w.weather_on else sky_node.weather
			air.indoors = _indoors or _in_vault
			air.update(env_res, sun, sky_node.state, hr, wx, W.stream if W != null else null, cr, dt)
			if decals != null and W != null:
				decals.wet = air.wet
				decals.update(W.stream, cr, dt)
		if W != null and sky_node.mat != null:
			sky_node.mat.set_shader_parameter("uCamPos", Vector3(fmod(cr.x, 260000.0), cr.y, fmod(cr.z, 260000.0)))
		# Stage 7 I1: Indoor faces mask directional sun in library_interior.gdshader, so outdoor sun stays full-bright for views out windows!
		sun.light_energy = 0.0 if _in_vault else clampf(sun.light_energy * 0.68, 0.0, 1.45)
		if sky_node.shine != null:
			sky_node.shine.light_energy = 0.0 if _in_vault else sky_node.shine.light_energy
	var atm = get_node_or_null("/root/Atmos")
	if atm != null and "hour" in atm:
		atm.hour = hr
	env_res.ambient_light_color = Color(0.24, 0.22, 0.27) if _in_vault else Color(0.18, 0.16, 0.15)
	env_res.ambient_light_energy = 1.0
	var want_sky := 0.0 if _in_vault else 0.95
	env_res.ambient_light_sky_contribution = want_sky if snap else lerpf(env_res.ambient_light_sky_contribution, want_sky, clampf(dt * 5.0, 0.0, 1.0))
	_refresh_longsong_lights(snap, dt)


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
		_rmb_down = false
		_mmb_down = false
		_lmb_down = false
		_lmb_dragged = false
		_set_drag_mouse_capture(false)


func _input(ev: InputEvent) -> void:
	if W == null:
		return
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if not mb.pressed:
			if mb.button_index == MOUSE_BUTTON_RIGHT and _rmb_down:
				_rmb_down = false
				if not _mmb_down and not (_lmb_down and _lmb_dragged):
					_set_drag_mouse_capture(false)
			elif mb.button_index == MOUSE_BUTTON_MIDDLE and _mmb_down:
				_mmb_down = false
				if not _rmb_down and not (_lmb_down and _lmb_dragged):
					_set_drag_mouse_capture(false)
			elif mb.button_index == MOUSE_BUTTON_LEFT and _lmb_down:
				var was_dragged := _lmb_dragged
				_lmb_down = false
				_lmb_dragged = false
				if not _rmb_down and not _mmb_down:
					_set_drag_mouse_capture(false)
				if not was_dragged:
					_handle_viewport_click(mb.position)
	elif ev is InputEventMouseMotion:
		var mm := ev as InputEventMouseMotion
		if _lmb_down and not _lmb_dragged and mm.position.distance_to(_lmb_press_pos) > 5.0:
			_lmb_dragged = true
			_release_ui_focus_for_3d()
			_set_drag_mouse_capture(true)
		if _mmb_down or (_rmb_down and mm.shift_pressed and not W.walk_mode):
			W.pan_drag(mm.relative.x, mm.relative.y)
			get_viewport().set_input_as_handled()
		elif _rmb_down or (_lmb_down and _lmb_dragged):
			W.look_drag(mm.relative.x * 0.0042, mm.relative.y * 0.0042)
			get_viewport().set_input_as_handled()


func _unhandled_input(ev: InputEvent) -> void:
	if W == null:
		return
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			var h_in := _raycast_world(mb.position)
			W.dolly_wheel(h_in.get("local"), true, mb.shift_pressed)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			var h_out := _raycast_world(mb.position)
			W.dolly_wheel(h_out.get("local"), false, mb.shift_pressed)
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			_rmb_down = true
			_release_ui_focus_for_3d()
			_set_drag_mouse_capture(true)
		elif mb.button_index == MOUSE_BUTTON_MIDDLE and mb.pressed:
			_mmb_down = true
			_release_ui_focus_for_3d()
			_set_drag_mouse_capture(true)
		elif mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_release_ui_focus_for_3d()
			if mb.double_click:
				var dhit := _raycast_world(mb.position)
				if not dhit.is_empty():
					var dcol: Object = dhit.get("collider", null)
					var rpt: Vector3 = dhit["region"]
					if dcol is Node and (dcol as Node).has_meta("krator_talk_npc") and _npc_talk != null:
						var vw_p := W.walker.global_position if W.walk_mode else W.cam.global_position
						_npc_talk.talk_to_id(str((dcol as Node).get_meta("krator_talk_npc")), vw_p)
					elif dcol is Node and (dcol as Node).has_meta("krator_wayside_shrine"):
						var ws_d := W.stream.find_wayside_shrine_near(rpt, 8.0)
						if not ws_d.is_empty():
							W.stream.spin_wayside_shrine(ws_d)
							if _interact_hud != null:
								_interact_hud.show_toast(str(ws_d.get("title", "Wayside Shrine")), str(ws_d.get("inscription", "")), 5.2)
					else:
						_place_pin(rpt)
						if mb.shift_pressed:
							W.walk_at(rpt.x, rpt.z)
				_lmb_down = false
				_lmb_dragged = false
			else:
				_lmb_down = true
				_lmb_press_pos = mb.position
				_lmb_dragged = false
	elif ev is InputEventJoypadButton and ev.is_action_pressed("k_interact") and W.walk_mode:
		_interact_at_player()   # (the pad; the key is the shortcut below)
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		var kc := (ev as InputEventKey).keycode
		if kc == KEY_H or kc == KEY_F1:
			ui.set_chrome_visible(not ui.chrome_visible)
		elif kc == KEY_M:
			ui.toggle_minimap()
		elif kc == KEY_F2:
			KratorGalleryNav.return_to_gallery(get_tree())
		elif kc == KEY_F:
			if ev.shift_pressed and _has_pin:
				W.walk_at(_pin_reg.x, _pin_reg.z)
			else:
				W.set_walk_mode(not W.walk_mode)
		elif kc == KEY_V:
			if W.walk_mode:
				W.first_person = not W.first_person
				W._follow(true)
		elif kc == KEY_G:
			if ev.shift_pressed or not _has_pin:
				W.to_ground()
			else:
				W.fly_to_point(_pin_reg, 75.0)
		elif kc == KEY_C:
			ui.set_active_tool("" if ui.active_tool == "pin" else "pin")
			_on_tool_changed(ui.active_tool)
		elif kc == KEY_I:
			ui.set_active_tool("" if ui.active_tool == "inspect" else "inspect")
			_on_tool_changed(ui.active_tool)
		elif kc == KEY_P:
			ui.set_active_tool("" if ui.active_tool == "poly" else "poly")
			_on_tool_changed(ui.active_tool)
		elif (kc == KEY_Z or kc == KEY_BACKSPACE) and ui.active_tool == "poly":
			_on_poly_action("undo")
		elif kc == KEY_R:
			_toggle_ride_road()
		elif kc == KEY_O:
			_toggle_nearest_world_door()
		elif kc == KEY_E and W != null and W.walk_mode:
			_interact_at_player()
		elif kc == KEY_ESCAPE:
			if W.driving:
				W.driving = false
			elif _inspect_locked:
				_inspect_locked = false
			elif ui.active_tool != "":
				ui.set_active_tool("")
				_on_tool_changed("")
			elif _has_pin:
				_clear_pin()
		elif kc == KEY_0:
			if rate > 0.0:
				_saved_rate = rate
				rate = 0.0
			else:
				rate = maxf(1.0, _saved_rate)
		elif kc == KEY_COMMA or kc == KEY_BRACKETLEFT:
			rate = 0.0 if rate <= 1.0 else maxf(1.0, rate / 2.0)
		elif kc == KEY_PERIOD or kc == KEY_BRACKETRIGHT:
			rate = 1.0 if rate <= 0.0 else minf(3840.0, rate * 2.0)


func _collect_door_rigs() -> Array:
	if W == null:
		return []
	if not _door_rigs_dirty:
		return _cached_door_rigs
	_door_rigs_dirty = false
	_cached_door_rigs.clear()
	for cid in W.stream.chunks:
		var cw: Node3D = W.stream.chunks[cid]
		var vn := cw.get_node_or_null("Villages")
		if vn != null and vn.has_meta("door_rig"):
			_cached_door_rigs.append(vn.get_meta("door_rig"))
	for pid in W.stream.places_open:
		var pw: Node3D = W.stream.places_open[pid]
		if pw != null and pw.has_meta("door_rig"):
			_cached_door_rigs.append(pw.get_meta("door_rig"))
	return _cached_door_rigs


func _find_nearest_world_door(max_dist := 4.6) -> Dictionary:
	if W == null:
		return {}
	var vpos := W.walker.global_position + Vector3(0.0, 0.9, 0.0) if W.walk_mode else W.cam.global_position
	var ro := W.cam.global_position
	var rd := -W.cam.global_transform.basis.z
	var best: Dictionary = {}
	var best_d := INF
	for rig_v: Variant in _collect_door_rigs():
		var rig := rig_v as Dictionary
		var cand := KratorKitDoors.find_nearest(rig, vpos, max_dist, ro, rd)
		if not cand.is_empty():
			var d := vpos.distance_to(KratorKitDoors.door_world_pos(cand))
			if d < best_d:
				best_d = d
				best = cand
	return best


func _toggle_nearest_world_door() -> bool:
	if W == null:
		return false
	var vpos := W.walker.global_position + Vector3(0.0, 0.9, 0.0) if W.walk_mode else W.cam.global_position
	var best := _find_nearest_world_door(5.2)
	if not best.is_empty():
		KratorKitDoors.toggle_entry(best, vpos)
		return true
	return false


## THE [E] PICKER on the interaction contract (krator/interact/kinteract.gd, 2026-12-17): each kind a provider with its own
## score, as before (a door, a wayside shrine, a trailside setpiece, a hero station, a talkable NPC), and any KInteractable
## node beside them; the lowest score wins
func _e_picker() -> RefCounted:
	if _picker != null:
		return _picker
	_picker = KI.Picker.new()
	_picker.add("door", _cand_door)
	_picker.add("shrine", _cand_shrine)
	_picker.add("trailside", _cand_trailside)
	_picker.add("station", _cand_station)
	_picker.add("npc", _cand_npc)
	_picker.add("nodes", KI.nodes_provider(get_tree()))
	return _picker


func _e_ctx() -> Dictionary:
	if W == null or W.cam == null:
		return {}
	var viewer_w := W.walker.global_position if W.walk_mode else W.cam.global_position
	var rd := -W.cam.global_transform.basis.z
	var vp_sz := get_viewport().get_visible_rect().size
	var center_hit := _raycast_world(vp_sz * 0.5) if vp_sz.x > 8.0 else {}
	return KI.ctx(viewer_w, rd, center_hit, {"hud": _interact_hud})


func _pick_best_e_interaction() -> Dictionary:
	var c := _e_ctx()
	return {} if c.is_empty() else _e_picker().pick(c)


func _cand_door(c: Dictionary) -> Dictionary:
	var viewer_w: Vector3 = c["viewer"]
	var hit := KI.ray_meta(c, "krator_door_entry", 4.2)
	var dent: Dictionary = {}
	var sc := INF
	if hit != null:
		dent = hit.get_meta("krator_door_entry")
		sc = float(c["center_dist"]) - 1.55
	else:
		dent = _find_nearest_world_door(3.9)
		if dent.is_empty():
			return {}
		var dp := KratorKitDoors.door_world_pos(dent)
		if absf(dp.y - (viewer_w.y + 0.9)) > 2.7:
			return {}
		var fd := KI.facing(c, dp)
		if fd.x > 3.9 or not (fd.y > 0.12 or fd.x < 1.35):
			return {}
		sc = KI.score(fd.x, fd.y, 1.35)
	if dent.is_empty():
		return {}
	var is_open := float(dent.get("target", 0.0)) > 0.5
	return KI.cand("door", sc, "Close Door" if is_open else "Open Door", str(dent.get("building_name", "")).replace("_", " "),
		func(c2: Dictionary) -> bool:
			KratorKitDoors.toggle_entry(dent, (c2["viewer"] as Vector3) + Vector3(0.0, 0.9, 0.0))
			return true, {"door": dent})


func _cand_shrine(c: Dictionary) -> Dictionary:
	if not W.walk_mode:
		return {}
	var wa: Array = W.stream.region(W.walker.position)
	var w_reg := Vector3(float(wa[0]), float(wa[1]), float(wa[2]))
	var ws := W.stream.find_wayside_shrine_near(w_reg, 4.4)
	if ws.is_empty():
		return {}
	var s_pos := ws.get("pos", w_reg) as Vector3
	var to_s := Vector2(s_pos.x - w_reg.x, s_pos.z - w_reg.z)
	var d_shr := to_s.length()
	var f: Vector2 = c["fwd_xz"]
	var dot_s := (to_s / d_shr).dot(f) if (d_shr > 0.25 and f != Vector2.ZERO) else 1.0
	var hit_bonus := -1.55 if KI.ray_meta(c, "krator_wayside_shrine", 4.6) != null else 0.0
	if not (dot_s > 0.05 or d_shr < 1.85 or hit_bonus < 0.0):
		return {}
	return KI.cand("shrine", KI.score(d_shr, dot_s, 1.15, hit_bonus), "Spin Prayer Wheels & Read Stele", str(ws.get("title", "")),
		func(_c2: Dictionary) -> bool:
			W.stream.spin_wayside_shrine(ws)
			if _interact_hud != null:
				_interact_hud.show_toast(str(ws.get("title", "Wayside Shrine")), str(ws.get("inscription", "")), 5.2)
			return true, {"shrine": ws})


func _cand_trailside(c: Dictionary) -> Dictionary:
	if not W.walk_mode or _trailside_setpieces == null:
		return {}
	var viewer_w: Vector3 = c["viewer"]
	var ts_near: Dictionary = _trailside_setpieces.find_nearest_interactable(viewer_w, 4.3)
	if ts_near.is_empty():
		return {}
	var ts_node := ts_near.get("node") as Node3D
	var ts_pos := ts_node.global_position if (ts_node != null and ts_node.is_inside_tree()) else viewer_w
	var fd := KI.facing(c, ts_pos)
	if not (fd.y > 0.05 or fd.x < 1.9):
		return {}
	return KI.cand("trailside", KI.score(fd.x, fd.y, 1.15), str(ts_near.get("prompt", "Inspect Wayside Landmark")), str(ts_near.get("title", "")),
		func(_c2: Dictionary) -> bool:
			_trailside_setpieces.trigger_interaction(ts_near, _interact_hud)
			return true, {"entry": ts_near})


func _cand_station(c: Dictionary) -> Dictionary:
	if not W.walk_mode or _world_stations.is_empty():
		return {}
	var st: Node3D = null
	var sc := INF
	var hit := KI.ray_meta(c, "krator_station_rig", 4.6)
	if hit != null:
		st = hit.get_meta("krator_station_rig") as Node3D
		sc = float(c["center_dist"]) - 1.50
	else:
		st = KratorHeroStationRigScript.find_nearest_interactable(_world_stations, c["viewer"], 4.2, c["fwd_xz"])
		if st == null:
			return {}
		var fd := KI.facing(c, st.global_position)
		sc = KI.score(fd.x, fd.y, 1.15)
	if st == null or not is_instance_valid(st):
		return {}
	return KI.cand("station", sc, str(st.get("prompt")), str(st.get("title")),
		func(_c2: Dictionary) -> bool:
			if is_instance_valid(st) and st.has_method("trigger_interaction"):
				st.call("trigger_interaction", _interact_hud)
				return true
			return false, {"station": st})


func _cand_npc(c: Dictionary) -> Dictionary:
	if _npc_talk == null:
		return {}
	var ne: Dictionary = {}
	var sc := INF
	var hit := KI.ray_meta(c, "krator_talk_npc", 4.0)
	if hit != null:
		ne = _npc_talk.get_npc_by_id(str(hit.get_meta("krator_talk_npc")))
		sc = float(c["center_dist"]) - 1.45
	else:
		ne = _npc_talk.find_nearest_talkable(c["viewer"], 3.4, c["ray_dir"], 0.40)
		if ne.is_empty():
			return {}
		var n_actor := ne.get("actor") as Node3D
		if n_actor == null or not is_instance_valid(n_actor):
			return {}
		var fd := KI.facing(c, n_actor.global_position)
		sc = KI.score(fd.x, fd.y, 0.75, 0.38)
	if ne.is_empty():
		return {}
	return KI.cand("npc", sc, "Talk to %s" % str(ne.get("talk_name", ne.get("label", "Traveler"))), str(ne.get("label", "")),
		func(c2: Dictionary) -> bool: return _npc_talk.talk_to_id(str(ne.get("id", "")), c2["viewer"]), {"npc": ne})


func _interact_at_player() -> bool:
	var c := _e_ctx()
	return false if c.is_empty() else _e_picker().interact(c)


func _update_interact_prompt() -> void:
	if _interact_hud == null or W == null:
		return
	var hide_chr := _no_ui or (ui != null and not ui.chrome_visible)
	_interact_hud.suppressed = hide_chr
	if _npc_talk != null:
		_npc_talk.suppressed = hide_chr
		if _npc_talk.is_open():
			_interact_hud.set_prompt("")
			return
	if hide_chr or not W.walk_mode:
		_interact_hud.set_prompt("")
		return
	var pick := _pick_best_e_interaction()
	_interact_hud.set_prompt(str(pick.get("prompt", "")), str(pick.get("sub", "")), KInput.glyph("k_interact"))


func _compact_tooltip_from_body(txt: String) -> String:
	if txt == "" or txt.begins_with("Sky /"):
		return ""
	var lines := txt.split("\n", false)
	var keep := PackedStringArray()
	for i: int in mini(3, lines.size()):
		keep.append(lines[i].strip_edges())
	return "\n".join(keep)


func _handle_viewport_click(screen_pos: Vector2) -> void:
	var click_hit := _raycast_world(screen_pos)
	var click_col: Object = click_hit.get("collider", null)
	if ui.active_tool != "pin" and ui.active_tool != "poly" and click_col is Node and (click_col as Node).has_meta("krator_door_entry"):
		var dent: Dictionary = (click_col as Node).get_meta("krator_door_entry")
		var vfrom := W.walker.global_position if W.walk_mode else W.cam.global_position
		KratorKitDoors.toggle_entry(dent, vfrom)
		if ui.active_tool == "inspect":
			var btxt := _inspect_at(screen_pos)
			ui.set_detail_text("INTERACTIVE DOOR", btxt, false)
			ui.set_tooltip(_compact_tooltip_from_body(btxt), screen_pos)
		return
	if ui.active_tool == "pin":
		var hit := _raycast_world(screen_pos)
		if not hit.is_empty():
			_place_pin(hit["region"] as Vector3)
	elif ui.active_tool == "poly":
		var phit := _raycast_world(screen_pos)
		if not phit.is_empty():
			_poly_pts.append(phit["region"] as Vector3)
			_redraw_poly()
			_update_poly_readout()
	elif ui.active_tool == "inspect":
		var txt := _inspect_at(screen_pos)
		if txt.begins_with("Sky /"):
			_inspect_locked = false
			ui.set_detail_text("OBJECT & RECORD INSPECTOR (hover or click)", txt, false)
			if ui.status_window != null:
				ui.status_window.clear_selection()
		else:
			_inspect_locked = not _inspect_locked
			var ttl := "OBJECT & RECORD INSPECTOR [LOCKED — click sky or Esc to unlock]" if _inspect_locked else "OBJECT & RECORD INSPECTOR (hover or click)"
			ui.set_detail_text(ttl, txt, false)
			if ui.status_window != null:
				var card_i := KratorWorldInspector.inspect_click(self, W.cam, screen_pos, true)
				ui.status_window.show_status(card_i, ui.chrome_visible and not _no_ui)
	elif ui.active_tool == "" and ui.status_window != null:
		var card := KratorWorldInspector.inspect_click(self, W.cam, screen_pos, true)
		if card.is_empty():
			ui.status_window.clear_selection()
		else:
			ui.status_window.show_status(card, ui.chrome_visible and not _no_ui)


func _process(dt: float) -> void:
	if W == null:
		return
	if _mouse_captured_for_drag and not (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE)):
		_rmb_down = false
		_mmb_down = false
		_lmb_down = false
		_lmb_dragged = false
		_set_drag_mouse_capture(false)
	var focus_owner := get_viewport().gui_get_focus_owner()
	W.keyboard_enabled = not (focus_owner is LineEdit or focus_owner is TextEdit)
	if W.walk_mode and W.keyboard_enabled:
		if Input.is_key_pressed(KEY_Q):
			W.turn(1.5 * dt)
	_update_interact_prompt()
	if not W.driving:
		W.speed = 6.0

	if W.stream.events.size() != _last_event_n or W.stream.places_open.size() != _last_places_n:
		_last_event_n = W.stream.events.size()
		_last_places_n = W.stream.places_open.size()
		_apply_layers()

	minute = fmod(minute + rate * dt, 10080.0)
	_uw_time += dt
	_update_sun_and_ambience(dt, false)
	if _underwater_fx != null:
		var cr_uw := W.cam_region()
		var wy_reg := NAN if _in_vault else W.stream.water_height_at(cr_uw.x, cr_uw.z, cr_uw.y)
		var wy_loc := W.stream.local(cr_uw.x, wy_reg, cr_uw.z).y if is_finite(wy_reg) else NAN
		var sday := KInteriorsLight.sun_up(sun)
		var org_arr: Array = W.stream.origin
		_underwater_fx.update_state(W.cam.global_position.y, wy_loc, _uw_time, sday, Vector2(fposmod(float(org_arr[0]), 512.0), fposmod(float(org_arr[2]), 512.0)))

	_tt += dt
	if traffic and _tt >= 0.1:
		_tt = 0.0
		_shown = traffic.draw(W.stream, carts, minute, W.focus_region_xz(), 20000.0)

	for rig_v: Variant in _collect_door_rigs():
		KratorKitDoors.tick(rig_v as Dictionary, dt)
	for st_v2: Variant in _world_stations:
		var st_tick := st_v2 as Node3D
		if st_tick != null and is_instance_valid(st_tick) and st_tick.has_method("step_station"):
			st_tick.call("step_station", dt)

	_tick_world_hazards(dt)

	if (ui.active_tool == "inspect" and not _inspect_locked or Input.is_key_pressed(KEY_ALT)) and ui.chrome_visible:
		_hover_timer += dt
		if _hover_timer >= 0.08:
			_hover_timer = 0.0
			var mpos := get_viewport().get_mouse_position()
			var itxt := _inspect_at(mpos)
			if ui.active_tool == "inspect":
				ui.set_detail_text("OBJECT & RECORD INSPECTOR (hover or click)", itxt, false)
			ui.set_tooltip(_compact_tooltip_from_body(itxt), mpos)
	else:
		ui.hide_tooltip()

	var reg := str(W.stream.index.get("region", "?"))
	ui.sync_state(W, reg, minute, rate, _gi_on, _has_pin)
	ui.coords_lbl.text = KratorHostUI.format_coords(W, _indoors, _pin_reg if _has_pin else null, _shown)
	_update_minimap(dt)
	if _shot_batch_idx >= 0 and _shot_batch_idx < _shot_batch.size():
		if _shot_frames == 0:
			var item: Dictionary = _shot_batch[_shot_batch_idx]
			if item.has("show_ui"):
				var su := bool(item["show_ui"])
				_no_ui = not su
				if ui != null:
					ui.set_chrome_visible(su)
			if item.has("hour"):
				minute = fposmod(float(item["hour"]), 24.0) * 60.0
				rate = 0.0
			if item.has("dress"):
				KratorWorldGrass.dress = bool(item["dress"])
			else:
				KratorWorldGrass.dress = false
			if bool(item.get("default", false)):
				W.first_person = false
				W.walk_at(-154000.2, -26337.9, deg_to_rad(173.3))
				W._pitch = deg_to_rad(5.8)
				W._follow(true)
				_pin_reg = Vector3(-154000.2, 2075.0, -26337.9)
				_has_pin = false
				if _pin_node != null:
					_pin_node.visible = false
			elif item.has("walk_at"):
				var wp := str(item["walk_at"]).split(",", false)
				if wp.size() >= 4:
					W.first_person = wp.size() >= 5 and int(wp[4]) == 1
					W._pitch = deg_to_rad(float(wp[3]))
					W.walk_at(float(wp[0]), float(wp[1]), deg_to_rad(float(wp[2])))
					W._follow(true)
			elif item.has("cam"):
				var cp := str(item["cam"]).split(",", false)
				if cp.size() >= 5:
					var eye_r := Vector3(float(cp[0]), float(cp[1]), float(cp[2]))
					var yr := deg_to_rad(float(cp[3]))
					var pr := deg_to_rad(float(cp[4]))
					var fwd_r := Vector3(-cos(pr) * sin(yr), sin(pr), -cos(pr) * cos(yr)).normalized()
					W.set_view_region(eye_r, eye_r + fwd_r * 100.0, false, true)
			_update_sun_and_ambience(0.0, true)
			if W.stream._grass != null:
				W.stream._grass.update_at(W.stream, W.cam_region(), true)
			if _underwater_fx != null:
				var cr_b := W.cam_region()
				var wy_b := NAN if _in_vault else W.stream.water_height_at(cr_b.x, cr_b.z, cr_b.y)
				var wy_lb := W.stream.local(cr_b.x, wy_b, cr_b.z).y if is_finite(wy_b) else NAN
				var sday_b := KInteriorsLight.sun_up(sun)
				var oa_b: Array = W.stream.origin
				_underwater_fx.update_state(W.cam.global_position.y, wy_lb, _uw_time, sday_b, Vector2(fposmod(float(oa_b[0]), 512.0), fposmod(float(oa_b[2]), 512.0)))
		_shot_frames += 1
		if _shot_frames == 4:
			var item_fx: Dictionary = _shot_batch[_shot_batch_idx]
			if _npc_talk != null:
				_npc_talk.close_talk()
				if item_fx.has("talk_to") and str(item_fx["talk_to"]) != "":
					if _sim_crowd != null and _sim_crowd.has_method("flush_spawns"):
						_sim_crowd.call("flush_spawns")
					var vw_b := W.walker.global_position if W.walk_mode else W.cam.global_position
					_npc_talk.talk_to_id(str(item_fx["talk_to"]), vw_b, true)
					var t_steps := int(item_fx.get("talk_step", 0))
					for _tsi in t_steps:
						_npc_talk.advance_or_close()
			if bool(item_fx.get("spin_shrine", false)):
				var ws_b := W.stream.find_wayside_shrine_near(W.cam_region(), 24.0)
				if not ws_b.is_empty():
					W.stream.spin_wayside_shrine(ws_b)
					if _interact_hud != null:
						_interact_hud.show_toast(str(ws_b.get("title", "Wayside Shrine")), str(ws_b.get("inscription", "")), 5.2)
		if _shot_frames == 5 and W.stream._grass != null:
			W.stream._grass.update_at(W.stream, W.cam_region(), true)
		var item_w: Dictionary = _shot_batch[_shot_batch_idx]
		var wait_f := int(item_w.get("wait", 18 if (_shot_batch_idx == 0 or _shot_batch_idx == 18) else 10))
		if _shot_frames >= wait_f:
			var item_s: Dictionary = _shot_batch[_shot_batch_idx]
			var out_p := str(item_s.get("out", ""))
			var bimg := get_viewport().get_texture().get_image()
			if bimg != null and out_p != "":
				DirAccess.make_dir_recursive_absolute(out_p.get_base_dir())
				bimg.save_png(out_p)
				print("WROTE_BATCH_SHOT [%d/%d] %s" % [_shot_batch_idx + 1, _shot_batch.size(), out_p])
			_shot_batch_idx += 1
			_shot_frames = 0
			if _shot_batch_idx >= _shot_batch.size():
				get_tree().quit(0)
	elif _shot_path != "":
		_shot_frames += 1
		if _shot_frames >= 18:
			var img := get_viewport().get_texture().get_image()
			if img != null:
				var abs_p := ProjectSettings.globalize_path(_shot_path) if _shot_path.begins_with("res://") else _shot_path
				DirAccess.make_dir_recursive_absolute(abs_p.get_base_dir())
				img.save_png(abs_p)
				print("WROTE_SHOT " + abs_p)
			_shot_path = ""
			get_tree().quit(0)


func _update_minimap(dt: float) -> void:
	if not (ui.minimap_open and ui.chrome_visible):
		return
	var fwd := -W.cam.global_transform.basis.z
	ui.minimap.set_viewer(W.focus_region_xz(), Vector2(fwd.x, fwd.z))
	ui.minimap.set_pin(_has_pin, Vector2(_pin_reg.x, _pin_reg.z))
	_map_tt += dt
	if _map_tt >= 0.1:
		_map_tt = 0.0
		var dots: Array = []
		if traffic != null:
			for p in traffic.carriers_at(minute):
				if bool(p.get("on_map", false)):
					dots.append({"x": float(p["x"]), "z": float(p["z"]), "col": Color(1.0, 0.78, 0.30), "r": 2.5})
		ui.minimap.dynamic_dots = dots
	_map_relief_t += dt
	if W.stream.events.size() != _map_events_n and _map_relief_t >= 2.0:
		_map_relief_t = 0.0
		_map_events_n = W.stream.events.size()
		ui.minimap.refresh_stream_relief(W.stream)


func _tick_world_hazards(dt: float) -> void:
	if W == null or W.stream == null:
		return
	# the live set: its frame follows the floating origin; the walker's exposure, drag and spotting while on foot
	if hazard_world != null:
		_hazard_frame.position = W.stream.local(0.0, 0.0, 0.0)
		if W.walk_mode:
			var wr: Array = W.stream.region(W.walker.position)
			var hzd := hazard_world.step(dt, Vector3(float(wr[0]), float(wr[1]), float(wr[2])))
			W.speed_mul = _user_speed * float(hzd["speed"])
			W.walker.position += (hzd["pull"] as Vector3) * dt
		else:
			hazard_world.hazards.step(dt)
	if not W.walk_mode:
		return
	_hazard_tick_accum += dt
	if _hazard_tick_accum < 0.25:
		return
	_hazard_tick_accum = 0.0
	var plan: Dictionary = W.stream.index
	if not plan.has("hazards") or not (plan["hazards"] is Array) or (plan["hazards"] as Array).is_empty():
		return
	var wa: Array = W.stream.region(W.walker.position)
	var wx := float(wa[0])
	var wy := float(wa[1])
	var wz := float(wa[2])
	var yd := WHAZ.year_day(season_day + minute / 1440.0)
	var hits := WHAZ.at(plan, wx, wz, {
		"y": wy,
		"yearDay": yd,
		"excludeHunter": true,
		"brokenCrusts": _broken_crusts,
	})
	if hits.is_empty():
		_last_hazard_toast_id = ""
		return
	for h_v in hits:
		var hd: Dictionary = h_v
		var rec_d: Dictionary = hd.get("rec", {})
		var haz_d: Dictionary = rec_d.get("hazard", {})
		if str(haz_d.get("stateFn", "")) == "KHAZ.crust" and str(hd.get("state", "")) == "intact" and float(hd.get("f", 0.0)) > 0.25:
			var cid := str(hd.get("id", ""))
			if cid != "":
				_broken_crusts[cid] = true
				if _interact_hud != null:
					_interact_hud.show_toast("Sinter Crust Collapsed!", "Hollow travertine apron gave way underfoot — scald plume venting!", 4.5)
	var top_h: Dictionary = hits[0]
	var top_id := str(top_h.get("id", ""))
	if float(top_h.get("effDanger", 0.0)) >= 0.15 and top_id != "" and top_id != _last_hazard_toast_id:
		_last_hazard_toast_id = top_id
		if _interact_hud != null:
			var k_lbl := str(top_h.get("kind", "hazard")).capitalize()
			_interact_hud.show_toast("%s Hazard Zone" % k_lbl, "Active %s exposure (danger %.2f)" % [k_lbl.to_lower(), float(top_h["effDanger"])], 4.2)
