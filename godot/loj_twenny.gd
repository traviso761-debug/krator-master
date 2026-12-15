extends Node3D
## Loj Twenny (20), the first Tungang hold, Godot-native (godot/loj_twenny/PLAN.md): station 3 of the Line under the great
## shaft, its homes, works and loj hall carved round the station (the page's plan: settlements/loj-twenny), drawn by
## loj_twenny/lt_hold.gd from the page's export, and the hold's life on loj_twenny/lt_sim_layer.gd.
##   & <godot> --path godot res://loj_twenny.tscn '--' [--hour=12] [--day=0] [--eye=x,y,z --at=x,y,z] [--no-crowd]
##       [--shot=<png>] [--shot-batch=<json>] [--clock=<x>]
## No sky: the clock is the hold's (KGamePace's 1x: a game day in an hour; the turns' bell at 6, 14 and 22). Keys: WASD and
## the mouse fly; Shift faster; [ and ] the clock; T trades at the island market (the trade screen); H the HUD.

const LtHold := preload("res://loj_twenny/lt_hold.gd")
const LtSim := preload("res://loj_twenny/lt_sim_layer.gd")
const TradeWindow := preload("res://krator/items/trade_window.gd")

var hold: RefCounted = null
var sim: Node3D = null
var crowd: Node3D = null
var cam: Camera3D = null
var env: WorldEnvironment = null
var hud: Label = null
var day := 0.0
var hour := 12.0
var clock_mult := 1.0            # KGamePace's levels: 0 pause, 1x, 2x, 5x (and the shots' own)
var yaw := 0.0
var pitch := -0.15
var stats := {}
var enable_crowd := true
var _cli_eye := Vector3.ZERO
var _cli_at := Vector3.ZERO
var _cli_has_eye := false
var _shot_path := ""
var _shot_frames := 0
var _batch_jobs: Array = []
var _batch_i := -1
var _batch_wait := 0
var _trade_win: Control = null
var _trade_layer: CanvasLayer = null
var _trolleys: Array = []        # the carts' drawn bodies, one a sim cart
var _rmb := false


func _ready() -> void:
	_parse_cli()
	var t0 := Time.get_ticks_msec()
	_setup_env()
	hold = LtHold.new()
	hold.call("build", self)
	stats["hold"] = hold.get("stats")
	_setup_sim()
	_setup_camera()
	_setup_hud()
	stats["ready_ms"] = Time.get_ticks_msec() - t0
	if not _batch_jobs.is_empty():
		_next_batch_job()


func _parse_cli() -> void:
	var args := PackedStringArray()
	args.append_array(OS.get_cmdline_args())
	for ua: String in OS.get_cmdline_user_args():
		if not args.has(ua):
			args.append(ua)
	for a: String in args:
		var v: String = a.substr(a.find("=") + 1).strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'") if a.contains("=") else ""
		if a.begins_with("--hour="):
			hour = float(v)
		elif a.begins_with("--day="):
			day = float(v)
		elif a.begins_with("--clock="):
			clock_mult = float(v)
		elif a.begins_with("--eye="):
			var ep := v.split(",")
			_cli_eye = Vector3(float(ep[0]), float(ep[1]), float(ep[2]))
			_cli_has_eye = true
		elif a.begins_with("--at="):
			var ap := v.split(",")
			_cli_at = Vector3(float(ap[0]), float(ap[1]), float(ap[2]))
		elif a == "--no-crowd":
			enable_crowd = false
		elif a.begins_with("--shot="):
			_shot_path = v
		elif a.begins_with("--shot-batch="):
			var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(v))
			if doc is Array:
				_batch_jobs = doc as Array


func _setup_env() -> void:
	env = WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.03, 0.035, 0.035)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	# the page's hemisphere light (#7a766c over #2a2824 at 0.5, ACES at 1.25): AgX reads darker than ACES at the same
	# exposure, and the station's vertex colours (its true dark lining and steel, on since 2026-12-13) want the page's fill
	e.ambient_light_color = Color("7a766c")
	e.ambient_light_energy = 0.42
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.55
	e.fog_enabled = true
	e.fog_light_color = Color(0.05, 0.055, 0.05)
	e.fog_density = 0.006
	e.glow_enabled = true
	e.glow_intensity = 0.5
	e.glow_bloom = 0.05
	e.ssao_enabled = true
	env.environment = e
	add_child(env)


func _setup_sim() -> void:
	if enable_crowd and KratorSimCrowd.has_character_pieces():
		crowd = KratorSimCrowd.new()
		crowd.name = "LojTwennyCrowd"
		crowd.mode = "loj_twenny"
		crowd.set("cloth_hero_dist", 0.0)
	sim = LtSim.new()
	sim.name = "LojTwennySim"
	add_child(sim)
	sim.call("setup_simulation", hold, day, hour, crowd)
	if crowd != null:
		add_child(crowd)
	for i in range((sim.get("carts") as Array).size()):
		var tr: Node3D = hold.call("make_trolley")
		add_child(tr)
		_trolleys.append(tr)


func _setup_camera() -> void:
	cam = Camera3D.new()
	cam.fov = 62.0
	cam.near = 0.08
	cam.far = 900.0
	add_child(cam)
	cam.current = true
	if _cli_has_eye:
		_look_from(_cli_eye, _cli_at)
	else:
		# the east mezzanine's stair head, looking down the station to the island market
		_look_from(Vector3(19.0, 9.6, 470.0), Vector3(0.0, 2.6, 380.0))


func _look_from(eye: Vector3, at: Vector3) -> void:
	cam.global_position = eye
	var d := (at - eye).normalized()
	yaw = atan2(-d.x, -d.z)
	pitch = asin(clampf(d.y, -1.0, 1.0))
	_apply_cam()


func _apply_cam() -> void:
	cam.rotation = Vector3(pitch, yaw, 0.0)


func _setup_hud() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 10
	add_child(cl)
	hud = Label.new()
	hud.position = Vector2(14, 10)
	hud.add_theme_font_size_override("font_size", 15)
	hud.add_theme_color_override("font_color", Color(0.92, 0.88, 0.78))
	hud.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	hud.add_theme_constant_override("outline_size", 4)
	cl.add_child(hud)


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
		_rmb = (ev as InputEventMouseButton).pressed
	elif ev is InputEventMouseMotion and _rmb:
		var mm := ev as InputEventMouseMotion
		yaw -= mm.relative.x * 0.004
		pitch = clampf(pitch - mm.relative.y * 0.004, -1.45, 1.45)
		_apply_cam()
	elif ev is InputEventKey and (ev as InputEventKey).pressed:
		var k := (ev as InputEventKey).keycode
		if k == KEY_BRACKETRIGHT:
			clock_mult = minf(clock_mult * 2.0 if clock_mult > 0.0 else 1.0, 64.0)
		elif k == KEY_BRACKETLEFT:
			clock_mult = 0.0 if clock_mult <= 1.0 else clock_mult * 0.5
		elif k == KEY_H:
			hud.visible = not hud.visible
		elif k == KEY_T:
			open_trade()


func _physics_process(dt: float) -> void:
	if cam == null or _batch_i >= 0:
		return
	var wish := Vector3.ZERO
	if Input.is_key_pressed(KEY_W):
		wish.z -= 1.0
	if Input.is_key_pressed(KEY_S):
		wish.z += 1.0
	if Input.is_key_pressed(KEY_A):
		wish.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		wish.x += 1.0
	if Input.is_key_pressed(KEY_E):
		wish.y += 1.0
	if Input.is_key_pressed(KEY_Q):
		wish.y -= 1.0
	if wish != Vector3.ZERO:
		var sp := 6.0 * (4.0 if Input.is_key_pressed(KEY_SHIFT) else 1.0)
		cam.global_position += cam.global_transform.basis * wish.normalized() * sp * dt


## the game minutes a real second at the clock's level (KGamePace: a game day in DAY_REAL_MIN real minutes at 1x)
func game_min_per_s() -> float:
	return 1440.0 / (KGamePace.DAY_REAL_MIN * 60.0) * clock_mult


func _process(dt: float) -> void:
	hour += dt * game_min_per_s() / 60.0
	if hour >= 24.0:
		hour -= 24.0
		day += 1.0
	if sim != null:
		sim.tick_frame(dt, day, hour, cam.global_position)
		_place_vehicles()
	if hud != null and hud.visible:
		hud.text = _hud_text()
	if _batch_i >= 0 and _batch_i < _batch_jobs.size():
		_batch_wait -= 1
		if _batch_wait <= 0:
			_capture(str((_batch_jobs[_batch_i] as Dictionary).get("out", "user://loj_twenny_shot.png")))
			_next_batch_job()
	elif _shot_path != "":
		_shot_frames += 1
		if _shot_frames == 30:
			_capture(_shot_path)
			get_tree().quit()


## the shuttle at its stop when the sim's train is in, gone south down the Line when not; the trolleys with their carts
func _place_vehicles() -> void:
	var sh: Node3D = hold.get("shuttle")
	if sh != null:
		var tr: Dictionary = sim.call("train_pose")
		var home: Vector3 = hold.get("shuttle_home")
		sh.visible = bool(tr.get("visible", true))
		sh.position = home + Vector3(0.0, 0.0, float(tr.get("dz", 0.0)))
	var carts: Array = sim.get("carts")
	for i in range(mini(carts.size(), _trolleys.size())):
		var c: Dictionary = carts[i]
		var tn: Node3D = _trolleys[i]
		var p: Vector3 = sim.call("cart_world", c)
		tn.position = p
		tn.rotation.y = float(c.get("yaw", 0.0))


func _hud_text() -> String:
	var s := "Loj Twenny  day %d  %02d:%02d  clock %sx" % [int(day), int(hour), int(fmod(hour, 1.0) * 60.0), str(clock_mult)]
	if sim != null:
		s += "\n" + str(sim.call("hud_line"))
	return s


func open_trade() -> void:
	if sim == null:
		return
	var shop: Dictionary = sim.call("shop_record")
	if shop.is_empty():
		return
	if _trade_win == null:
		_trade_layer = CanvasLayer.new()
		_trade_layer.layer = 20
		add_child(_trade_layer)
		_trade_win = TradeWindow.new()
		_trade_layer.add_child(_trade_win)
		_trade_win.connect("traded", func(kind: String, good: String, n: int, _r: Dictionary) -> void:
			sim.call("book_player_trade", kind, good, n))
	_trade_win.call("bind", sim.get("kmoney"), shop, sim.call("get_player_inv"), "player")
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_trade_win.position = Vector2(maxf(12.0, (vp.x - 660.0) * 0.5), maxf(12.0, (vp.y - 460.0) * 0.5))


func _next_batch_job() -> void:
	_batch_i += 1
	if _batch_i >= _batch_jobs.size():
		get_tree().quit()
		return
	var j: Dictionary = _batch_jobs[_batch_i]
	if j.has("hour"):
		hour = float(j["hour"])
	if j.has("day"):
		day = float(j["day"])
	if j.has("clock"):
		clock_mult = float(j["clock"])
	if j.has("eye"):
		var e: Array = j["eye"]
		var t: Array = j.get("at", [0, 2, 400])
		_look_from(Vector3(float(e[0]), float(e[1]), float(e[2])), Vector3(float(t[0]), float(t[1]), float(t[2])))
	if hud != null:
		hud.visible = not bool(j.get("hide_ui", true))
	if bool(j.get("trade", false)):
		open_trade()
	_batch_wait = int(j.get("wait", 30))


func _capture(out: String) -> void:
	var img: Image = get_viewport().get_texture().get_image()
	var path := out
	if path.begins_with("res://") or path.begins_with("user://"):
		path = ProjectSettings.globalize_path(path)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	img.save_png(path)
	print("Saved Loj Twenny shot: ", path, "  draw calls ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
