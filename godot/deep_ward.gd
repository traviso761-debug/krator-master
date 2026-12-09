extends Node3D
## Godot-Native Deep-Ward (`qDīp-cWād` / `Deep-Ward Anchorage`, `res://deep_ward.tscn`, `px [148, 492]`):
## Home roadstead of the `cFlīt-qBōn` (*The Fleet-Born*, `8,000` pelagic dive-lineage nomads) & all `5` mobile
## Ark-Fleets (`ward_ring`, `smelt_fleet`, `trench_fleet`, `outer_whalers`, `island_traders`).
## - Geodesy & Atmosphere: `px [148.0, 492.0]` (`296.0 km E, 984.0 km S`), `1.60 atm`, `0.75 g = 7.4 m/s²`,
##   `Am` tropical monsoon sky & warm humid haze (`TONE_MAPPER_AGX`, `glow_hdr_luminance_cap = 5.5`).
## - `KTIDE` (`res://tests/water/ktide.gd`): `D1` diurnal `1.881 m` mean range (`Week` & `Thirteen` syzygies;
##   `can_careen_deep = false` -> `0` deep careenings; `0` habitable land cottages!).
## - Interactive `[E]` Open-Bottom `Paktong` & Rock-Crystal Diving Bell (`deck .. -52.0 m` brucite grotto)
##   and `[E]` / `[U]` / HUD `260 Hz` Ghost-Tsunami Trench Haul-Out Drill (`< 240 s` warp over `-85 m` trench)!
## - CLI: `--shot=<png>`, `--shot-batch=<json>`, `--cam=<x>,<y>,<z>,<yaw>,<pitch>`,
##        `--preset=overview|ward_ring|smelt_reach|trench_grotto|prou_torre|diving_bell`,
##        `--hour=`, `--day=`, `--hide-ui`, `--no-crowd`.

const SkyScript := preload("res://krator/sky.gd")
const UnderwaterFxScript := preload("res://krator/underwater_fx.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const DwMaterials := preload("res://deep_ward/dw_materials.gd")
const DwTerrain := preload("res://deep_ward/dw_terrain.gd")
const DwZones := preload("res://deep_ward/dw_zones.gd")
const DwSim := preload("res://deep_ward/dw_sim.gd")
const DwLife := preload("res://deep_ward/dw_life.gd")

const SITE_PX: Vector2 = Vector2(148.0, 492.0)
const SITE_PRESSURE_ATM: float = 1.60
const GRAVITY_MPS2: float = 7.4 # 0.75 g!
const DRILL_SIM_TARGET_SEC: float = 195.0 # < 240 s (< 4 min) canonical Ghost-Tsunami trench escape!
const DRILL_VISUAL_SPEEDUP: float = 16.25 # ~12.0 s visual time-compressed drill!

var repo_root: String = ""
var sky: Node3D = null
var look: Dictionary = {}
var mat_lib: RefCounted = null
var terrain: RefCounted = null
var zones: RefCounted = null
var sim: RefCounted = null
var life: RefCounted = null

var world_root: Node3D = null
var terrain_root: Node3D = null
var water_root: Node3D = null
var flora_root: Node3D = null
var zones_root: Node3D = null
var people_root: Node3D = null

var walker: CharacterBody3D = null
var avatar_rig: PlayerAvatar.WalkerAvatarRig = null
var cam: Camera3D = null
var underwater_fx: Node3D = null
var host_ui: KratorHostUI = null

# Deep-Ward Interactive Telemetry & Drill HUD
var dw_hud_layer: CanvasLayer = null
var dw_telemetry_lbl: Label = null
var dw_prompt_lbl: Label = null
var btn_bell_toggle: Button = null
var btn_tsunami_drill: Button = null
var gong_player: AudioStreamPlayer = null

var walk_mode: bool = true
var first_person: bool = true
var riding_diving_bell: bool = false
var yaw: float = -PI * 0.5
var pitch: float = -0.06
var _vel_y: float = 0.0
var speed_mult: float = 1.0
var clock_rate: float = 1.0
var anim_clock: float = 0.0
var current_tide_y: float = 0.0
var _last_synced_day: int = -999

# 260 Hz Ghost-Tsunami Trench Haul-Out Drill state
var tsunami_drill_active: bool = false
var tsunami_drill_sim_sec: float = 0.0
var tsunami_haul_u: float = 0.0
var tsunami_porpoise_dive_u: float = 0.0

# Mouse drag state
var _drag_btn: int = 0
var _drag_moved: float = 0.0
var _lmb_down: Vector2 = Vector2.ZERO

# CLI state
var enable_crowd: bool = true
var _cli_hide_ui: bool = false
var _cli_hour: float = 10.2
var _cli_day: float = 8.0
var _cli_cam: String = ""
var _cli_preset: String = ""
var _cli_has_eye: bool = false
var _cli_eye: Vector3 = Vector3.ZERO
var _cli_at: Vector3 = Vector3.ZERO
var _shot_path: String = ""
var _shot_batch: Array = []
var _shot_batch_idx: int = -1
var _shot_wait_frames: int = 0

var stats: Dictionary = {}
var metrics: Dictionary = {}


func site_title() -> String:
	return "Deep-Ward (qDīp-cWād) — Pelagic Ark-Ward Anchorage & -85 m Brucite Trench"


func site_subtitle() -> String:
	return "px [148, 492] · 1.60 atm · 0.75 g · KTIDE 1.881 m D1 · Zero Land Cottages · 5 Sea-Nomad Fleets"


func _ready() -> void:
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	_parse_cli_args()

	var t0: int = Time.get_ticks_msec()
	_setup_sky()
	_setup_sim()
	_setup_world()
	_setup_walker_and_camera()
	_setup_audio()
	_setup_hud()
	_sync_tide_and_fleets(0.0)
	_apply_initial_view()
	metrics["ready_ms"] = Time.get_ticks_msec() - t0


func _parse_cli_args() -> void:
	var all_args: PackedStringArray = PackedStringArray()
	all_args.append_array(OS.get_cmdline_args())
	for ua: String in OS.get_cmdline_user_args():
		if not all_args.has(ua):
			all_args.append(ua)

	for a: String in all_args:
		var v: String = ""
		if a.contains("="):
			v = a.substr(a.find("=") + 1).strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")
		if a.begins_with("--hour="):
			_cli_hour = fposmod(float(v), 24.0)
		elif a.begins_with("--day="):
			_cli_day = float(v)
		elif a.begins_with("--cam="):
			_cli_cam = v
		elif a.begins_with("--preset="):
			_cli_preset = v.to_lower()
		elif a.begins_with("--eye="):
			var ep: PackedStringArray = v.split(",", false)
			if ep.size() >= 3:
				_cli_eye = Vector3(float(ep[0]), float(ep[1]), float(ep[2]))
				_cli_has_eye = true
		elif a.begins_with("--at="):
			var ap: PackedStringArray = v.split(",", false)
			if ap.size() >= 3:
				_cli_at = Vector3(float(ap[0]), float(ap[1]), float(ap[2]))
		elif a == "--hide-ui":
			_cli_hide_ui = true
		elif a == "--no-crowd":
			enable_crowd = false
		elif a.begins_with("--shot="):
			_shot_path = v
		elif a.begins_with("--shot-batch="):
			var abs_bp: String = ProjectSettings.globalize_path(v) if v.begins_with("res://") else v
			if FileAccess.file_exists(abs_bp):
				var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_bp))
				if parsed is Array:
					_shot_batch = parsed as Array
					if not _shot_batch.is_empty():
						_shot_batch_idx = 0


func _setup_sky() -> void:
	sky = SkyScript.new()
	sky.name = "KratorSky"
	sky.site_px = SITE_PX
	sky.pressure = SITE_PRESSURE_ATM
	sky.cover = 0.24 # Warm Am tropical monsoon cumulus & humid marine haze
	sky.hour = _cli_hour
	sky.day = _cli_day
	sky.running = false
	add_child(sky)

	if sky.preset is Dictionary and (sky.preset as Dictionary).get("air") is Dictionary:
		(sky.preset["air"] as Dictionary)["fogDensity"] = 0.000038
	sky._constants()
	sky._update()

	look = KratorLook.from_args(OS.get_cmdline_user_args())
	if sky.env != null and sky.sun != null:
		KratorLook.apply(look, sky.env, sky.sun, get_viewport())
		KratorLook.apply_sky(look, sky)
	if sky.env != null:
		var env: Environment = sky.env
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		env.tonemap_white = 6.0
		env.glow_enabled = true
		env.glow_intensity = 0.34
		env.glow_bloom = 0.05
		env.glow_hdr_luminance_cap = 5.5
		env.fog_aerial_perspective = 0.55


func _setup_sim() -> void:
	sim = DwSim.new()
	var sum_d: Dictionary = sim.call("setup_and_run_91_days") as Dictionary
	for k_v: Variant in sum_d.keys():
		var k: String = str(k_v)
		stats["sim_" + k] = sum_d[k]


func _setup_world() -> void:
	world_root = Node3D.new()
	world_root.name = "DeepWardWorld"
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

	zones_root = Node3D.new()
	zones_root.name = "ZonesRoot"
	world_root.add_child(zones_root)

	people_root = Node3D.new()
	people_root.name = "PeopleRoot"
	world_root.add_child(people_root)

	mat_lib = DwMaterials.new()
	mat_lib.call("build_all", repo_root)

	terrain = DwTerrain.new()
	terrain.call("build", terrain_root, water_root, flora_root, mat_lib)

	zones = DwZones.new()
	zones.call("build_all", zones_root, mat_lib)

	life = DwLife.new()
	life.call("build_all", people_root, mat_lib, zones, enable_crowd)

	var t_st: Dictionary = terrain.get("stats") as Dictionary
	for k1_v: Variant in t_st.keys():
		var k1: String = str(k1_v)
		stats[k1] = t_st[k1]
	var z_st: Dictionary = zones.get("stats") as Dictionary
	for k2_v: Variant in z_st.keys():
		var k2: String = str(k2_v)
		stats[k2] = z_st[k2]
	var l_st: Dictionary = life.get("stats") as Dictionary
	for k3_v: Variant in l_st.keys():
		var k3: String = str(k3_v)
		stats[k3] = l_st[k3]


func _setup_walker_and_camera() -> void:
	walker = CharacterBody3D.new()
	walker.name = "Walker"
	walker.floor_max_angle = deg_to_rad(54.0)
	walker.floor_snap_length = 0.62
	walker.floor_constant_speed = true
	var col: CollisionShape3D = CollisionShape3D.new()
	var cap: CapsuleShape3D = CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.74
	col.shape = cap
	col.position = Vector3(0.0, 0.87, 0.0)
	walker.add_child(col)
	add_child(walker)

	if DwLife._has_character_pieces():
		avatar_rig = PlayerAvatar.WalkerAvatarRig.new()
		walker.add_child(avatar_rig)
		avatar_rig.visible = false # Strictly 3rd-person-only per pitfalls.md §19!

	cam = Camera3D.new()
	cam.name = "MainCamera"
	cam.fov = 66.0
	cam.near = 0.15
	cam.far = 65000.0
	cam.current = true
	add_child(cam)

	underwater_fx = UnderwaterFxScript.new()
	cam.add_child(underwater_fx)


func _setup_audio() -> void:
	gong_player = AudioStreamPlayer.new()
	gong_player.name = "Hydrophone260HzGong"
	gong_player.volume_db = -8.0
	add_child(gong_player)


## Synthesizes the canonical `260 Hz` submerged ceramic/nephrite hydrophone-jar resonance + `paktong` gong strike
## (`AudioStreamWAV` PCM16 — zero external audio file dependency and 100% safe in headless mode!).
func _play_260hz_tsunami_gong() -> void:
	if DisplayServer.get_name() == "headless" or gong_player == null:
		return
	var rate: int = 22050
	var dur: float = 1.6
	var n_samp: int = int(float(rate) * dur)
	var pcm: PackedByteArray = PackedByteArray()
	pcm.resize(n_samp * 2)
	for i: int in range(n_samp):
		var t: float = float(i) / float(rate)
		var env_a: float = exp(-t * 2.2)
		var hydro_260: float = sin(TAU * 260.0 * t) * 0.55
		var gong_overtone: float = sin(TAU * 520.0 * t) * 0.25 + sin(TAU * 391.0 * t) * 0.20
		var s: float = clampf((hydro_260 + gong_overtone) * env_a, -0.95, 0.95)
		var iv: int = int(roundf(s * 32767.0))
		pcm[i * 2] = iv & 0xFF
		pcm[i * 2 + 1] = (iv >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = pcm
	gong_player.stream = wav
	gong_player.play()


func _setup_hud() -> void:
	host_ui = KratorHostUI.new()
	host_ui.name = "HostUI"
	add_child(host_ui)
	host_ui.btn_ride.visible = false
	host_ui.set_custom_cases([{"label": site_title(), "path": "Overview"}], "Overview")
	host_ui.set_custom_pois(site_pois())
	host_ui.poi_selected.connect(_on_poi_selected)
	host_ui.walk_toggled.connect(func(on: bool) -> void:
		walk_mode = on
		if on:
			place_walker_on_surface(cam.global_position.x, cam.global_position.z)
	)
	host_ui.first_person_toggled.connect(func(on: bool) -> void: first_person = on)
	host_ui.ground_requested.connect(func() -> void:
		walk_mode = true
		place_walker_on_surface(cam.global_position.x, cam.global_position.z)
	)
	host_ui.hour_changed.connect(func(h: float) -> void:
		sky.hour = fposmod(h, 24.0)
		sky._update()
	)
	host_ui.clock_rate_selected.connect(func(rv: float) -> void: clock_rate = rv)
	host_ui.speed_selected.connect(func(m: float) -> void: speed_mult = m)
	host_ui.layer_toggled.connect(func(lname: String, on: bool) -> void:
		if lname == "flora" and flora_root != null:
			flora_root.visible = on
		elif lname == "buildings" and zones_root != null:
			zones_root.visible = on
	)
	host_ui.gi_toggled.connect(func(on: bool) -> void:
		if sky != null and sky.env != null:
			sky.env.sdfgi_enabled = on
	)
	host_ui.minimap_picked.connect(func(xz: Vector2, shift_p: bool, _rec: Dictionary) -> void:
		var gy_w := height_at(xz.x, xz.y)
		if shift_p:
			walk_mode = true
			place_walker_on_surface(xz.x, xz.y)
		else:
			walk_mode = false
			_look_from(Vector3(xz.x - 36.0, maxf(gy_w, current_tide_y) + 28.0, xz.y + 42.0), Vector3(xz.x, maxf(gy_w, current_tide_y) + 2.0, xz.y))
	)
	if host_ui.minimap != null:
		host_ui.minimap.set_frame(-260.0, 260.0, -260.0, 260.0)
		host_ui.minimap.build_relief_from_callable(func(x: float, z: float) -> float: return height_at(x, z), 0.0, 84, true)
		if host_ui.minimap_title != null:
			host_ui.minimap_title.text = "MAP — DEEP-WARD (qDīp-cWād)"
	host_ui.register_shortcut("dw_interact", "Settlement & Simulation", "Interact (Diving Bell / 260 Hz Gong)", "E", KEY_E, _interact_nearest)
	host_ui.register_shortcut("dw_bell", "Settlement & Simulation", "Lower / Raise -52 m Diving Bell", "B", KEY_B, toggle_diving_bell)
	host_ui.register_shortcut("dw_drill", "Settlement & Simulation", "260 Hz Tsunami Trench Haul-Out Drill", "U", KEY_U, toggle_tsunami_drill)

	# Deep-Ward Pelagic Telemetry & Interactive Drill Panel (bottom-right, hidden on `--hide-ui`)
	dw_hud_layer = CanvasLayer.new()
	dw_hud_layer.name = "DeepWardHud"
	dw_hud_layer.layer = 12
	add_child(dw_hud_layer)

	var panel: PanelContainer = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	panel.position = Vector2(14.0, -206.0)
	panel.custom_minimum_size = Vector2(424.0, 192.0)
	var sb_style: StyleBoxFlat = StyleBoxFlat.new()
	sb_style.bg_color = Color(0.04, 0.09, 0.11, 0.86)
	sb_style.border_color = Color(0.24, 0.68, 0.64, 0.85)
	sb_style.set_border_width_all(1)
	sb_style.set_corner_radius_all(6)
	sb_style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", sb_style)
	dw_hud_layer.add_child(panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	dw_telemetry_lbl = Label.new()
	dw_telemetry_lbl.add_theme_font_size_override("font_size", 12)
	dw_telemetry_lbl.add_theme_color_override("font_color", Color(0.86, 0.96, 0.94))
	vbox.add_child(dw_telemetry_lbl)

	dw_prompt_lbl = Label.new()
	dw_prompt_lbl.add_theme_font_size_override("font_size", 12)
	dw_prompt_lbl.add_theme_color_override("font_color", Color(0.98, 0.84, 0.42))
	dw_prompt_lbl.text = "[E] Interact (Diving Bell / 260 Hz Gong) · [B] Diving Bell · [U] 260 Hz Tsunami Haul-Out"
	vbox.add_child(dw_prompt_lbl)

	var btn_row: HBoxContainer = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	vbox.add_child(btn_row)

	btn_bell_toggle = Button.new()
	btn_bell_toggle.text = "Lower -52m Diving Bell [B]"
	btn_bell_toggle.pressed.connect(toggle_diving_bell)
	btn_row.add_child(btn_bell_toggle)

	btn_tsunami_drill = Button.new()
	btn_tsunami_drill.text = "260 Hz Tsunami Haul-Out [U]"
	btn_tsunami_drill.pressed.connect(toggle_tsunami_drill)
	btn_row.add_child(btn_tsunami_drill)

	_set_ui_visible(not _cli_hide_ui)


func _set_ui_visible(vis: bool) -> void:
	if host_ui != null:
		host_ui.set_chrome_visible(vis)
	if dw_hud_layer != null:
		dw_hud_layer.visible = vis


func height_at(x: float, z: float) -> float:
	return DwTerrain.height_at(x, z)


func habitable_shore_cottages() -> int:
	return int(zones.get("habitable_shore_cottages")) if zones != null else 0


func place_walker_on_surface(x: float, z: float, y_hint: float = NAN) -> void:
	riding_diving_bell = false
	var start_y: float = y_hint
	if is_nan(start_y):
		var th: float = height_at(x, z)
		start_y = maxf(th, current_tide_y + DwZones.WARD_DECK_Y) + 0.85
		if is_inside_tree() and get_world_3d() != null:
			var sp: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
			var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(Vector3(x, start_y + 12.0, z), Vector3(x, th - 4.0, z))
			q.exclude = [walker.get_rid()]
			var hit: Dictionary = sp.intersect_ray(q)
			if not hit.is_empty():
				start_y = (hit["position"] as Vector3).y + 0.08
	walker.global_position = Vector3(x, start_y, z)
	walker.velocity = Vector3.ZERO
	_vel_y = 0.0


# ---------------------------------------------------------------------------
# Interactive `[E]` Diving Bell (`-52 m`) & `260 Hz` Tsunami Haul-Out Drill!
# ---------------------------------------------------------------------------

func toggle_diving_bell() -> void:
	if zones == null:
		return
	var cur_desc: bool = bool(zones.get("bell_descending"))
	var next_desc: bool = not cur_desc
	zones.set("bell_descending", next_desc)
	riding_diving_bell = true
	walk_mode = true
	var bell_p: Vector3 = zones.call("get_diving_bell_world_pos") as Vector3
	walker.global_position = bell_p + Vector3(0.0, 0.12, 0.0)
	walker.velocity = Vector3.ZERO
	if btn_bell_toggle != null:
		btn_bell_toggle.text = "Raise Diving Bell to Deck [B]" if next_desc else "Lower -52m Diving Bell [B]"


func descend_diving_bell_to(target_y: float = -52.0) -> Vector3:
	if zones == null:
		return Vector3.ZERO
	zones.set("bell_descending", target_y < 0.0)
	zones.call("set_diving_bell_world_y", target_y)
	riding_diving_bell = true
	var bell_p: Vector3 = zones.call("get_diving_bell_world_pos") as Vector3
	walker.global_position = bell_p + Vector3(0.0, 0.08, 0.0)
	walker.velocity = Vector3.ZERO
	cam.global_position = walker.global_position + Vector3(0.0, 1.52, 0.0)
	return bell_p


func trigger_tsunami_drill() -> void:
	tsunami_drill_active = true
	tsunami_drill_sim_sec = 0.0
	tsunami_haul_u = 0.0
	tsunami_porpoise_dive_u = 0.0
	_play_260hz_tsunami_gong()
	if btn_tsunami_drill != null:
		btn_tsunami_drill.text = "Return Fleet to Lee Berth [U]"


func reset_tsunami_drill() -> void:
	tsunami_drill_active = false
	tsunami_drill_sim_sec = 0.0
	tsunami_haul_u = 0.0
	tsunami_porpoise_dive_u = 0.0
	_sync_tide_and_fleets(0.0)
	if btn_tsunami_drill != null:
		btn_tsunami_drill.text = "260 Hz Tsunami Haul-Out [U]"


func toggle_tsunami_drill() -> void:
	if tsunami_drill_active:
		reset_tsunami_drill()
	else:
		trigger_tsunami_drill()


## Deterministically advances the `260 Hz` Ghost-Tsunami Trench Haul-Out Drill by `sim_dt_sec` simulated seconds:
## - `0..35 s`: `260 Hz` hydrophone alarm sounds -> sacred `clickporpoise` pods dive into the `-85 m` trench first!
## - `10..195 s` (`< 240 s` gate!): Ward-Ring capstans warp the coupled `89g` fleet over `-85 m` deep water!
func advance_tsunami_drill(sim_dt_sec: float) -> Dictionary:
	if not tsunami_drill_active:
		trigger_tsunami_drill()
	tsunami_drill_sim_sec = clampf(tsunami_drill_sim_sec + sim_dt_sec, 0.0, 300.0)
	tsunami_porpoise_dive_u = clampf(tsunami_drill_sim_sec / 32.0, 0.0, 1.0)
	var warp_t: float = clampf((tsunami_drill_sim_sec - 8.0) / (DRILL_SIM_TARGET_SEC - 8.0), 0.0, 1.0)
	tsunami_haul_u = warp_t * warp_t * (3.0 - 2.0 * warp_t)

	zones.call("update_tide_and_haul", current_tide_y, tsunami_haul_u, 0.0)
	life.call("update_life", 0.0, current_tide_y, cam.global_position, tsunami_drill_active, tsunami_porpoise_dive_u, anim_clock)
	terrain.call("update_tide_level", current_tide_y, sin(warp_t * PI) * 0.65)

	var f_center: Vector3 = zones.call("d1_fleet_center_world") as Vector3
	var bed_depth: float = height_at(f_center.x, f_center.z)
	return {
		"sim_seconds": tsunami_drill_sim_sec,
		"haul_u": tsunami_haul_u,
		"fleet_center": f_center,
		"seafloor_depth_m": bed_depth,
		"min_porpoise_y": float(life.call("min_porpoise_world_y")),
	}


func _interact_nearest() -> void:
	var ref_p: Vector3 = walker.global_position if walk_mode else cam.global_position
	var bell_p: Vector3 = zones.call("get_diving_bell_world_pos") as Vector3
	var gong_p: Vector3 = zones.get("hydrophone_gong_world_pos") as Vector3
	gong_p.y += current_tide_y

	if ref_p.distance_to(bell_p) < 12.0 or riding_diving_bell:
		toggle_diving_bell()
	elif ref_p.distance_to(gong_p) < 14.0:
		toggle_tsunami_drill()
	else:
		# Convenient fallback when further away: trigger nearest of bell vs gong!
		if ref_p.distance_to(bell_p) < ref_p.distance_to(gong_p):
			toggle_diving_bell()
		else:
			toggle_tsunami_drill()


# ---------------------------------------------------------------------------
# Camera Presets & CLI Batch Screenshot Driver
# ---------------------------------------------------------------------------

func site_pois() -> Array:
	return [
		{"id": "overview", "label": "Deep-Ward Pelagic Anchorage & +125.4 m Skerry Overview", "eye": Vector3(-78.0, 82.0, 212.0), "target": Vector3(-28.0, 14.0, -12.0)},
		{"id": "ward_ring", "label": "D1 Great Ward-Ring, Moon-Pools & Syzygy Lithophone", "eye": Vector3(-66.0, 14.5, 22.0), "target": Vector3(-8.0, 2.2, -6.0)},
		{"id": "smelt_reach", "label": "D2 Smelt-Reach Paktong Foundry Barges", "eye": Vector3(24.0, 12.5, 76.0), "target": Vector3(48.0, 2.5, 108.0)},
		{"id": "trench_grotto", "label": "D3 -85 m Lost-City Brucite Chimneys & Frost-Coral Grotto", "eye": Vector3(145.0, -45.0, -6.0), "target": Vector3(167.0, -55.0, 14.0)},
		{"id": "prou_torre", "label": "S3 Knife-Prowed Basalt Prou-Torre (+22 m Hatches)", "eye": Vector3(32.0, 19.5, -138.0), "target": Vector3(58.0, 14.5, -168.0)},
		{"id": "diving_bell", "label": "D3 Open-Bottom Paktong Diving Bell at -52 m Brucite Vents", "eye": Vector3(147.5, -49.2, 3.5), "target": Vector3(161.5, -51.2, 13.0)},
		{"id": "quay_walk", "label": "S1 Cyclopean Nephrite Mooring Quay (Walk)", "walk": true, "walk_pos": Vector3(-80.0, 3.3, 0.0), "yaw_deg": -90.0},
	]


func apply_preset(preset_id: String) -> void:
	var pid: String = preset_id.strip_edges().to_lower()
	if pid == "diving_bell":
		descend_diving_bell_to(-52.0)
	else:
		if riding_diving_bell:
			riding_diving_bell = false
		if zones != null and float(zones.get("bell_depth_offset")) < -1.0 and pid != "trench_grotto":
			zones.set("bell_descending", false)
			zones.call("set_diving_bell_world_y", current_tide_y + 1.85)

	for pv: Variant in site_pois():
		var pd: Dictionary = pv as Dictionary
		if str(pd.get("id", "")) == pid:
			_on_poi_selected(pd)
			return
	# Fallback to overview
	var p0: Dictionary = site_pois()[0] as Dictionary
	_on_poi_selected(p0)


func _on_poi_selected(pd: Dictionary) -> void:
	if bool(pd.get("walk", false)):
		var wp: Vector3 = pd["walk_pos"] as Vector3
		walk_mode = true
		place_walker_on_surface(wp.x, wp.z, wp.y + 0.08)
		yaw = deg_to_rad(float(pd.get("yaw_deg", -90.0)))
		pitch = -0.05
		_apply_cam_rotation()
	else:
		walk_mode = false
		riding_diving_bell = false
		var eye_p: Vector3 = pd["eye"] as Vector3
		var tgt_p: Vector3 = pd["target"] as Vector3
		_look_from(eye_p, tgt_p)


func _look_from(eye: Vector3, at: Vector3) -> void:
	cam.global_position = eye
	var d: Vector3 = at - eye
	if d.length() < 1e-3:
		d = Vector3(0.0, 0.0, -1.0)
	yaw = atan2(-d.x, -d.z)
	pitch = atan2(d.y, Vector2(d.x, d.z).length())
	_apply_cam_rotation()


func _apply_cam_rotation() -> void:
	cam.rotation = Vector3(pitch, yaw, 0.0)


func _apply_initial_view() -> void:
	if _shot_batch_idx >= 0 and _shot_batch_idx < _shot_batch.size():
		_apply_batch_entry(_shot_batch[_shot_batch_idx] as Dictionary)
		return
	if _cli_cam != "":
		_apply_cam_string(_cli_cam)
	elif _cli_preset != "":
		apply_preset(_cli_preset)
	elif _cli_has_eye:
		walk_mode = false
		_look_from(_cli_eye, _cli_at)
	else:
		# Default player start on S1 Cyclopean Nephrite Quay facing East down the gangway to D1 Ward-Ring!
		walk_mode = true
		place_walker_on_surface(-80.0, 0.0, 3.28)
		yaw = -PI * 0.5
		pitch = -0.05
		cam.global_position = walker.global_position + Vector3(0.0, 1.62, 0.0)
		_apply_cam_rotation()
	_update_underwater_optics()


func _apply_cam_string(cam_str: String) -> void:
	var cp: PackedStringArray = cam_str.split(",", false)
	if cp.size() >= 5:
		walk_mode = false
		riding_diving_bell = false
		cam.global_position = Vector3(float(cp[0]), float(cp[1]), float(cp[2]))
		yaw = -deg_to_rad(float(cp[3]))
		pitch = deg_to_rad(float(cp[4]))
		_apply_cam_rotation()


func _apply_batch_entry(entry: Dictionary) -> void:
	_shot_wait_frames = 0
	if entry.has("hour"):
		sky.hour = fposmod(float(entry["hour"]), 24.0)
		sky._update()
	if entry.has("day"):
		sky.day = float(entry["day"])
		sky._update()
		_sync_tide_and_fleets(0.0)
	if entry.has("hide_ui"):
		_set_ui_visible(not bool(entry["hide_ui"]))
	if bool(entry.get("tsunami_drill", false)):
		trigger_tsunami_drill()
		advance_tsunami_drill(float(entry.get("drill_sec", 195.0)))
	elif tsunami_drill_active:
		reset_tsunami_drill()

	if entry.has("preset"):
		apply_preset(str(entry["preset"]))
	elif entry.has("cam"):
		_apply_cam_string(str(entry["cam"]))
	elif entry.has("eye") and entry.has("at"):
		var ea: Array = entry["eye"] as Array
		var aa: Array = entry["at"] as Array
		walk_mode = false
		_look_from(Vector3(float(ea[0]), float(ea[1]), float(ea[2])), Vector3(float(aa[0]), float(aa[1]), float(aa[2])))
	_update_underwater_optics()


# ---------------------------------------------------------------------------
# Input & `0.75 g` (`7.4 m/s²`) Physics / Frame Loop
# ---------------------------------------------------------------------------

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.pressed and mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE] and _drag_btn == 0:
			_drag_btn = mb.button_index
			_drag_moved = 0.0
			_lmb_down = mb.position
		elif mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and not walk_mode:
			var look_v: Vector3 = Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))
			cam.global_position += look_v * (4.5 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else -4.5) * (3.0 if mb.shift_pressed else 1.0)
		return

	if ev is InputEventKey:
		var kev: InputEventKey = ev as InputEventKey
		if kev.pressed and not kev.echo:
			match kev.keycode:
				KEY_F:
					walk_mode = not walk_mode
					riding_diving_bell = false
					if walk_mode:
						place_walker_on_surface(cam.global_position.x, cam.global_position.z)
				KEY_V:
					first_person = not first_person
				KEY_H:
					if dw_hud_layer != null:
						_set_ui_visible(not dw_hud_layer.visible)
				KEY_E:
					_interact_nearest()
				KEY_B:
					toggle_diving_bell()
				KEY_U:
					toggle_tsunami_drill()
				KEY_BRACKETRIGHT:
					clock_rate = 60.0 if clock_rate <= 1.0 else minf(clock_rate * 4.0, 3840.0)
				KEY_BRACKETLEFT:
					clock_rate = 0.0 if clock_rate <= 1.0 else clock_rate * 0.25


func _input(ev: InputEvent) -> void:
	if _drag_btn == 0:
		return
	if ev is InputEventMouseMotion:
		var mm: InputEventMouseMotion = ev as InputEventMouseMotion
		_drag_moved += mm.relative.length()
		if _drag_moved > 5.0 and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		yaw -= mm.relative.x * 0.004
		pitch = clampf(pitch - mm.relative.y * 0.004, -1.45, 1.45)
		get_viewport().set_input_as_handled()
	elif ev is InputEventMouseButton:
		var mb2: InputEventMouseButton = ev as InputEventMouseButton
		if not mb2.pressed and mb2.button_index == _drag_btn:
			_drag_btn = 0
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				Input.warp_mouse(_lmb_down)
			get_viewport().set_input_as_handled()


func _physics_process(dt: float) -> void:
	var in_vec: Vector2 = Vector2.ZERO
	if Input.is_key_pressed(KEY_W):
		in_vec.y += 1.0
	if Input.is_key_pressed(KEY_S):
		in_vec.y -= 1.0
	if Input.is_key_pressed(KEY_A):
		in_vec.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		in_vec.x += 1.0
	if in_vec.length_squared() > 0.01:
		in_vec = in_vec.normalized()

	var fwd: Vector3 = Vector3(-sin(yaw), 0.0, -cos(yaw))
	var rgt: Vector3 = Vector3(cos(yaw), 0.0, -sin(yaw))
	var wish: Vector3 = fwd * in_vec.y + rgt * in_vec.x
	var run_k: float = 1.85 if Input.is_key_pressed(KEY_SHIFT) else 1.0

	if not walk_mode:
		var fly_spd: float = 36.0 * run_k * speed_mult
		var up_v: float = 0.0
		if Input.is_key_pressed(KEY_Q):
			up_v -= 1.0
		if Input.is_key_pressed(KEY_SPACE):
			up_v += 1.0
		var look_dir: Vector3 = Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))
		cam.global_position += (look_dir * in_vec.y + rgt * in_vec.x + Vector3.UP * up_v) * fly_spd * dt
		var min_bed: float = height_at(cam.global_position.x, cam.global_position.z) + 0.65
		cam.global_position.y = maxf(cam.global_position.y, min_bed)
		if avatar_rig != null:
			avatar_rig.visible = false
		return

	if riding_diving_bell and zones != null:
		var bell_pos: Vector3 = zones.call("get_diving_bell_world_pos") as Vector3
		# Stepping off when bell is back on scow deck
		if float(zones.get("bell_depth_offset")) > -0.35 and in_vec.length_squared() > 0.2:
			riding_diving_bell = false
		else:
			walker.global_position = bell_pos + Vector3(0.0, 0.08, 0.0)
			walker.velocity = Vector3.ZERO
			cam.global_position = walker.global_position + Vector3(0.0, 1.52, 0.0)
			if avatar_rig != null:
				avatar_rig.visible = not first_person
			return

	var spd: float = 5.8 * run_k * speed_mult
	if walker.is_on_floor():
		_vel_y = -0.45
		if Input.is_key_pressed(KEY_SPACE):
			# Low `0.75 g = 7.4 m/s²` buoyant jump!
			_vel_y = 5.2
	else:
		_vel_y = maxf(_vel_y - GRAVITY_MPS2 * dt, -28.0)

	var horiz: Vector3 = wish * spd * dt
	if walker.is_on_floor() and horiz.length_squared() > 1e-6:
		var kc: KinematicCollision3D = walker.move_and_collide(horiz, true)
		if kc != null and kc.get_normal().y < 0.58:
			var up_xf: Transform3D = walker.global_transform.translated(Vector3(0.0, 0.62, 0.0))
			if not walker.test_move(up_xf, horiz):
				walker.global_position.y += 0.42

	walker.velocity = Vector3(wish.x * spd, _vel_y, wish.z * spd)
	walker.move_and_slide()

	if first_person:
		cam.global_position = walker.global_position + Vector3(0.0, 1.62, 0.0)
		if avatar_rig != null:
			avatar_rig.visible = false
	else:
		var back_dir: Vector3 = Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch))
		cam.global_position = walker.global_position + Vector3(0.0, 1.55, 0.0) + back_dir * 4.6
		if avatar_rig != null:
			avatar_rig.sync_walker(dt, true, false, walker.velocity, yaw, walker.is_on_floor())


func _sync_tide_and_fleets(dt: float) -> void:
	var t_world_sec: float = (float(sky.day) * 24.0 + float(sky.hour)) * 3600.0
	current_tide_y = float(sim.call("tide_level_at_seconds", t_world_sec))

	var day_int: int = int(floorf(float(sky.day)))
	if day_int != _last_synced_day:
		_last_synced_day = day_int
		var active_fleets: Array[String] = sim.call("fleets_at_deep_ward_on_day", float(day_int))
		zones.call("sync_moored_fleets", active_fleets)

	if tsunami_drill_active and dt > 0.0 and tsunami_drill_sim_sec < DRILL_SIM_TARGET_SEC:
		advance_tsunami_drill(dt * DRILL_VISUAL_SPEEDUP)
	else:
		var surge: float = sin(tsunami_haul_u * PI) * 0.65 if tsunami_drill_active else 0.0
		terrain.call("update_tide_level", current_tide_y, surge)
		zones.call("update_tide_and_haul", current_tide_y, tsunami_haul_u, dt)
		var cp: Vector3 = cam.global_position if cam != null else Vector3.ZERO
		life.call("update_life", dt, current_tide_y, cp, tsunami_drill_active, tsunami_porpoise_dive_u, anim_clock)


func _update_underwater_optics() -> void:
	if underwater_fx == null or cam == null:
		return
	var sun_alt: float = 0.6
	if sky != null and sky.state is Dictionary and (sky.state as Dictionary).get("sunDir") is Vector3:
		sun_alt = asin(clampf(((sky.state as Dictionary)["sunDir"] as Vector3).y, -1.0, 1.0))
	var day_k: float = clampf((sun_alt + 0.12) / 0.45, 0.08, 1.05)

	# Inside the open-bottom air-pocket diving bell, keep subtle exterior marine scattering without drowning the interior!
	var eff_water_y: float = current_tide_y
	if zones != null:
		var bp: Vector3 = zones.call("get_diving_bell_world_pos") as Vector3
		if cam.global_position.distance_to(bp + Vector3(0.0, 1.4, 0.0)) < 1.35 and cam.global_position.y < current_tide_y - 0.5:
			eff_water_y = cam.global_position.y + 0.35
	underwater_fx.call("update_state", cam.global_position.y, eff_water_y, anim_clock, day_k)


func _update_hud_readout() -> void:
	if host_ui != null and sky != null and cam != null and host_ui.chrome_visible:
		var gi_on_dw: bool = sky.env.sdfgi_enabled if sky.env != null else false
		host_ui.sync_standalone_state("DEEP-WARD · qDīp-cWād (1.60 atm · 0.75 g)", float(sky.hour), clock_rate, gi_on_dw, false)
		host_ui._syncing = true
		if host_ui.btn_walk != null:
			host_ui.btn_walk.button_pressed = walk_mode
			host_ui.btn_walk.text = "Walk (F)" if walk_mode else "Free Fly (F)"
		if host_ui.btn_fp != null:
			host_ui.btn_fp.disabled = not walk_mode
			host_ui.btn_fp.button_pressed = first_person
			host_ui.btn_fp.text = "1st Person (V)" if first_person else "3rd Person (V)"
		host_ui._syncing = false
		var p_dw := cam.global_position
		host_ui.coords_lbl.text = KratorHostUI.format_standalone_coords(cam, height_at(p_dw.x, p_dw.z), null, "Tide: %+.2f m" % current_tide_y)
		if host_ui.minimap_open and host_ui.minimap != null:
			var cf_dw := -cam.global_transform.basis.z
			host_ui.minimap.set_viewer(Vector2(p_dw.x, p_dw.z), Vector2(cf_dw.x, cf_dw.z))
	if dw_telemetry_lbl == null or not dw_hud_layer.visible:
		return
	var t_sec: float = (float(sky.day) * 24.0 + float(sky.hour)) * 3600.0
	var t_state: String = str(sim.call("tide_state_at_seconds", t_sec))
	var sp_fac: float = float(sim.call("tide_spring_factor", t_sec))
	var moored: Array[String] = sim.call("fleets_at_deep_ward_on_day", float(sky.day))
	var f_cen: Vector3 = zones.call("d1_fleet_center_world") as Vector3
	var bed_d: float = height_at(f_cen.x, f_cen.z)
	var bell_y: float = (zones.call("get_diving_bell_world_pos") as Vector3).y
	var drill_txt: String = ("HAUL-OUT %.0fs / 195s (depth %.1fm)" % [tsunami_drill_sim_sec, bed_d]) if tsunami_drill_active else "Calm Lee Berth"

	dw_telemetry_lbl.text = (
		"qDīp-cWād [148, 492] · Day %d %02d:%02d · 1.60 atm · 0.75 g\n" % [int(sky.day), int(sky.hour), int(fmod(sky.hour * 60.0, 60.0))]
		+ "KTIDE D1: %+.2f m (%s, range %.3f m, spring %.2fx, deepCareen=0)\n" % [current_tide_y, t_state, float(sim.call("mean_diurnal_range_m")), sp_fac]
		+ "Moored Fleets (%d/5): %s\n" % [moored.size(), (", ".join(moored) if not moored.is_empty() else "At Arcoforte Moot")]
		+ "Bell: %.1f m · Status: %s · Ledger Res: %.5f" % [bell_y, drill_txt, float(sim.get("ledger_residual"))]
	)


func _process(dt: float) -> void:
	anim_clock += dt
	if clock_rate > 0.0 and _shot_path == "" and _shot_batch.is_empty():
		var d_hours: float = (dt * clock_rate) / 3600.0
		var nh: float = float(sky.hour) + d_hours
		if nh >= 24.0:
			sky.day = float(sky.day) + floorf(nh / 24.0)
			nh = fposmod(nh, 24.0)
		sky.hour = nh
		sky._update()

	_apply_cam_rotation()
	_sync_tide_and_fleets(dt)
	_update_underwater_optics()
	_update_hud_readout()
	_step_screenshots()


func _step_screenshots() -> void:
	if _shot_batch_idx >= 0 and _shot_batch_idx < _shot_batch.size():
		_shot_wait_frames += 1
		var entry: Dictionary = _shot_batch[_shot_batch_idx] as Dictionary
		var need_wait: int = maxi(18, int(entry.get("wait", 24)))
		if _shot_wait_frames >= need_wait:
			var out_p: String = str(entry.get("out", ""))
			if out_p != "":
				_save_viewport_png(out_p)
			_shot_batch_idx += 1
			if _shot_batch_idx < _shot_batch.size():
				_apply_batch_entry(_shot_batch[_shot_batch_idx] as Dictionary)
			else:
				get_tree().quit(0)
		return

	if _shot_path != "":
		_shot_wait_frames += 1
		if _shot_wait_frames >= 24:
			_save_viewport_png(_shot_path)
			_shot_path = ""
			get_tree().quit(0)


func _save_viewport_png(out_path: String) -> void:
	var abs_out: String = ProjectSettings.globalize_path(out_path) if out_path.begins_with("res://") else out_path
	DirAccess.make_dir_recursive_absolute(abs_out.get_base_dir())
	var img: Image = get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(abs_out)
		print("SAVED_SHOT ", abs_out)
