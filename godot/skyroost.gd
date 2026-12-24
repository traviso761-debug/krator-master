extends Node3D
## Skyroost: a Beast Rider flyer village in a 2 x 2 km valley ringed by mountains (ASSET-PACK-PLANS.md section 5,
## the Krator version first). Step 1: the valley, the river and its falls, the sky.
##
##   godot --path godot res://skyroost.tscn -- [--hour=16.5] [--view=overview] [--shots=<dir>] [--quit]
##
## Plays as a Beast Rider on the rookery: WASD, mouse (right button), E mount/dismount, Space take wing/climb, Q descend,
## Shift fast, V first person. Tab: a free camera (WASD, Q/E down/up, Shift faster; 1-9 jump to the views).

const SkyScript := preload("res://krator/sky.gd")
const SkLayout := preload("res://skyroost/sk_layout.gd")
const SkGround := preload("res://skyroost/sk_ground.gd")
const SkWater := preload("res://skyroost/sk_water.gd")
const SkTree := preload("res://skyroost/sk_tree.gd")
const SkRider := preload("res://skyroost/sk_rider.gd")
const SkSites := preload("res://skyroost/sk_sites.gd")
const SkTown := preload("res://skyroost/sk_town.gd")
const SkFauna := preload("res://skyroost/sk_fauna.gd")
const SITE_PX := Vector2(1049.0, 841.0)     # beside Mav's Refuge on the scale model (the hyperjungle's rim)
const SITE_PRESSURE_ATM := 1.75

var hour := 16.5
var layout: SkLayout
var ground: SkGround
var water: SkWater
var tree: SkTree
var rider: SkRider
var sites: SkSites
var town: SkTown
var fauna: SkFauna
## The clock's speed when playing: 1 = KGamePace's day (DAY_REAL_MIN, 72 real minutes), 0 stops it (shots always stop
## it). The town plans its people's walks at this speed.
var clock_rate := 1.0
var _sky_acc := 0.0
var _no_tree := false
var _clouds := "volumes"
var _cloud_base := 560.0
var _cover := 0.3   # --cover=<0..1>: the cloud cover (the screen clouds' shots take a heavier sky)
var sky: Node
var cam: Camera3D
var views := {}
var _shots_dir := ""
var _view := "overview"
var _quit := false
var _view_given := false
var _only: PackedStringArray = []
var _ground_debug := 0
var _perf_s := 0.0
var _perf_t := 0.0
var _perf_frames := 0
var _perf_worst := 0.0
var _frame := 0
var _shot_queue: Array = []
var _look := false
var _yaw := 0.0
var _pitch := 0.0


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--hour="):
			hour = float(a.get_slice("=", 1))
		elif a.begins_with("--view="):
			_view = a.get_slice("=", 1)
			_view_given = true
		elif a.begins_with("--shots="):
			_shots_dir = a.get_slice("=", 1)
		elif a.begins_with("--only="):
			_only = a.get_slice("=", 1).split(",")
		elif a.begins_with("--ground-debug="):
			_ground_debug = int(a.get_slice("=", 1))
		elif a.begins_with("--perf="):
			_perf_s = float(a.get_slice("=", 1))
		elif a.begins_with("--clock="):
			clock_rate = float(a.get_slice("=", 1))
		elif a.begins_with("--clouds="):
			_clouds = a.get_slice("=", 1)
		elif a.begins_with("--cloud-base="):
			_cloud_base = float(a.get_slice("=", 1))
		elif a.begins_with("--cover="):
			_cover = float(a.get_slice("=", 1))
		elif a == "--no-tree":
			_no_tree = true
		elif a == "--quit":
			_quit = true
	var t0 := Time.get_ticks_msec()
	layout = SkLayout.new()
	ground = SkGround.new(layout)
	ground.build(self)
	var t_ground := Time.get_ticks_msec() - t0
	if _ground_debug > 0:
		ground.material.set_shader_parameter("debug_view", _ground_debug)
	water = SkWater.new(layout)
	water.build(self)
	sites = SkSites.new(layout, ground)
	sites.build(self)
	print("skyroost: sites %d triangles, %d trees, %d bamboo clumps, %d crop tufts, %d huts, %d rocks" % [
			sites.tris, sites.trees, sites.bamboo, sites.rice, sites.huts.size(), sites.rocks.size()])
	if not _no_tree:
		tree = SkTree.new(layout.site("tree"))
		tree.build(self)
		print("skyroost: great tree %d triangles, %d leaf clumps, %d decks, %d platforms, %d bridges" % [
				tree.tris, tree.clumps, tree.decks.size(), tree.platforms.size(), tree.bridges.size()])
	_setup_sky()
	_build_views()
	cam = Camera3D.new()
	cam.fov = 60.0
	cam.near = 0.2
	cam.far = 6000.0
	add_child(cam)
	_go(_view)
	if tree != null:
		rider = SkRider.new()
		rider.name = "Rider"
		rider.setup(layout, ground, tree, cam)
		add_child(rider)
		# shots and --view keep the fixed cameras; otherwise play as the rider (Tab: free camera)
		rider.active = _shots_dir == "" and not _view_given
		town = SkTown.new()
		town.name = "Town"
		town.setup(layout, ground, tree, sites)
		if clock_rate > 0.0:
			town.clock_x = 1440.0 / KGamePace.DAY_REAL_MIN * clock_rate
		add_child(town)
		town.warp(hour)
	fauna = SkFauna.new()
	fauna.name = "Fauna"
	fauna.setup(layout, ground, sites)
	add_child(fauna)
	if _shots_dir != "":
		# shots stop the clock: let the wild things play a minute first (the bats leave the roost at dusk)
		for i in 900:
			fauna.step(0.1, sun_alt_rad(), Vector3.ZERO)
	print("skyroost: built in %d ms (ground %d ms: %d chunks, %d triangles; river %d triangles); hour %.1f" % [
			Time.get_ticks_msec() - t0, t_ground, ground.chunks, ground.tris, water.ribbon_tris, hour])
	if _shots_dir != "":
		DirAccess.make_dir_recursive_absolute(_shots_dir)
		_shot_queue = views.keys() if _only.is_empty() else Array(_only)


## A warm bounce from the valley floor into the shadows (the sky alone lit them navy: the Great Tree's long evening
## shadow over the farm read as a blue hole), by day only. Again after every sky update (it resets the ambient).
func _apply_ambient() -> void:
	var env: Environment = sky.env
	if env == null:
		return
	var day_k := clampf(1.0 - absf(hour - 13.0) / 7.5, 0.0, 1.0)
	if day_k > 0.0:
		env.ambient_light_color = env.ambient_light_color.lerp(Color(0.66, 0.6, 0.46), day_k)
		env.ambient_light_sky_contribution = lerpf(env.ambient_light_sky_contribution, 0.35, day_k)
		env.ambient_light_energy = lerpf(env.ambient_light_energy, 1.8, day_k)


func sun_alt_rad() -> float:
	if sky != null and sky.get("state") is Dictionary and (sky.get("state") as Dictionary).has("sunAlt"):
		return deg_to_rad(float(sky.state["sunAlt"]))
	return 0.45


func _setup_sky() -> void:
	sky = SkyScript.new()
	sky.name = "KratorSky"
	sky.site_px = SITE_PX
	sky.pressure = SITE_PRESSURE_ATM
	sky.cover = _cover
	# the volumes, low enough to fly in (2026-12-17; the screen clouds, krator/sky_screen_clouds.gd): their base just over
	# the ring's crests, so the far ranges' tops rise into them and a rider at the ceiling (SkLayout.FLY_CEIL) is inside
	# their foot. --clouds=layers is the flat cumulus as before; --cloud-base=<m> another base
	sky.cloud_quality = _clouds
	sky.cloud_base = _cloud_base
	sky.front_clouds = true   # riders fly into the clouds' foot and the crests rise into them
	sky.hour = hour
	sky.day = 2.0
	sky.running = false
	add_child(sky)
	sky.set_process(false)
	if sky.preset is Dictionary:
		var pr: Dictionary = sky.preset
		if pr.get("air") is Dictionary:
			# clear across the valley, the far ranges softened
			(pr["air"] as Dictionary)["fogDensity"] = 0.00009
			(pr["air"] as Dictionary)["haze"] = 0.2
		if pr.get("clouds") is Dictionary:
			(pr["clouds"] as Dictionary)["cumulus"] = 0.85
			(pr["clouds"] as Dictionary)["cirrus"] = 0.5
	sky._constants()
	sky._update()
	var env: Environment = sky.env
	if env != null:
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		env.tonemap_white = 6.5
		env.ssao_enabled = true
		env.ssao_radius = 2.0
		env.ssao_intensity = 1.2
		env.glow_enabled = true
		env.glow_intensity = 0.25
		env.glow_bloom = 0.03
		_apply_ambient()
	var sun: DirectionalLight3D = sky.sun
	if sun != null:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		sun.directional_shadow_max_distance = 1000.0
		sun.directional_shadow_split_1 = 0.04
		sun.directional_shadow_split_2 = 0.14
		sun.directional_shadow_split_3 = 0.4
		sun.directional_shadow_blend_splits = true
		# the flat pads under a low sun went dark with shadow acne (the ground shadowing itself): more bias
		sun.shadow_bias = 0.06
		sun.shadow_normal_bias = 2.6


# ------------------------------------------------------------------------------------------------------------------
# Views and the free camera

func _eye(x: float, z: float, up: float) -> Vector3:
	return Vector3(x, ground.height_at(x, z) + up, z)


func _build_views() -> void:
	var lip := layout.lip()
	var pool := layout.plunge()
	var tp := layout.site("tree")
	views["overview"] = [Vector3(120.0, 520.0, 1180.0), Vector3(0.0, 40.0, -200.0)]
	views["falls"] = [_eye(-20.0, -560.0, 14.0), Vector3(lip.x, (lip.y + pool.y) * 0.5, lip.z)]
	views["hanging"] = [Vector3(-40.0, 240.0, -480.0), Vector3(-110.0, 100.0, -880.0)]
	views["river"] = [_eye(70.0, -230.0, 9.0), Vector3(-10.0, 3.0, 60.0)]
	views["valley"] = [tp + Vector3(-16.5, 192.2, 0.0), Vector3(-150.0, 40.0, -640.0)]
	views["ring"] = [Vector3(-500.0, 160.0, 420.0), Vector3(600.0, 250.0, -650.0)]
	views["gorge"] = [_eye(130.0, 420.0, 22.0), Vector3(190.0, 0.0, 950.0)]
	views["tree"] = [_eye(tp.x - 260.0, tp.z + 170.0, 30.0), tp + Vector3(0, 95.0, 0)]
	views["tree_roots"] = [_eye(tp.x - 44.0, tp.z + 40.0, 1.7), tp + Vector3(0, 30.0, 0)]
	views["tree_deck"] = [tp + Vector3(-6.0, 111.8, 14.0), tp + Vector3(40.0, 112.0, -30.0)]
	_site_views()
	_town_views()
	views["rookery"] = [tp + Vector3(-40.0, 212.0, 46.0), tp + Vector3(0, 191.0, 0)]
	# the screen clouds (2026-12-17): a rider at the ceiling in the clouds' foot, and the ring's far ranges rising into them
	views["cloud_flight"] = [Vector3(-260.0, SkLayout.FLY_CEIL, 380.0), Vector3(520.0, 470.0, -560.0)]
	views["cloud_peaks"] = [Vector3(-120.0, 330.0, 600.0), Vector3(300.0, 560.0, -1400.0)]


func _site_views() -> void:
	var lb: Dictionary = sites.log_bridge
	var mid: Vector3 = (lb["a"] as Vector3).lerp(lb["b"], 0.5)
	views["log_bridge"] = [_eye(mid.x - 22.0, mid.z + 26.0, 4.0), mid]
	var fm := layout.site("farm")
	views["farm"] = [fm + Vector3(-170.0, 60.0, 120.0), fm + Vector3(0, 0, -20.0)]
	var bm := layout.site("bamboo")
	views["bamboo"] = [_eye(bm.x - 70.0, bm.z - 40.0, 3.0), bm + Vector3(0, 8.0, 0)]
	var tb := layout.site("tribal")
	views["tribal"] = [tb + Vector3(140.0, 55.0, 70.0), tb]
	var sp := layout.site("spider")
	views["spider"] = [_eye(sp.x + 40.0, sp.z + 45.0, 6.0), sp + Vector3(0, 6.0, 0)]
	var bt: Vector3 = sites.bat_mouth
	var bin := -Vector3(bt.x, 0, bt.z).normalized()
	views["bats"] = [_eye(bt.x + bin.x * 70.0 - bin.z * 25.0, bt.z + bin.z * 70.0 + bin.x * 25.0, 6.0), bt + Vector3(0, 10.0, 0)]
	var ac: Vector3 = sites.arch["centre"]
	var ax: Vector3 = sites.arch["axis"]
	var perp := Vector3(-ax.z, 0, ax.x)
	views["arch"] = [_eye(ac.x + perp.x * 130.0, ac.z + perp.z * 130.0, 48.0), ac + Vector3(0, 28.0, 0)]
	var rk := layout.site("rocks")
	views["rocks"] = [rk + Vector3(120.0, 90.0, 260.0), rk + Vector3(-40.0, 10.0, 0)]


func _town_views() -> void:
	if tree == null:
		return
	var b: Vector3 = tree.base
	var d0: Dictionary = tree.decks[0]
	var d1: Dictionary = tree.decks[1]
	var a0 := deg_to_rad(20.0)
	var r0 := float(d0["r_out"]) - 1.0
	views["people_deck"] = [Vector3(b.x + cos(a0) * r0, float(d0["y"]) + 1.7, b.z + sin(a0) * r0), Vector3(b.x + cos(a0 + 1.4) * r0, float(d0["y"]) + 0.5, b.z + sin(a0 + 1.4) * r0)]
	var a1 := deg_to_rad(95.0)
	var r1 := float(d1["r_out"]) - 0.8
	views["hearth"] = [Vector3(b.x + cos(a1) * r1, float(d1["y"]) + 2.2, b.z + sin(a1) * r1), Vector3(b.x + cos(deg_to_rad(135.0)) * r1, float(d1["y"]) + 0.3, b.z + sin(deg_to_rad(135.0)) * r1)]
	var fm := layout.site("farm")
	views["farmers"] = [_eye(fm.x + 26.0, fm.z - 10.0, 2.0), Vector3(fm.x + 60.0, fm.y + 0.5, fm.z + 50.0)]
	# the farmers' threshing floor, where they eat morning and evening and keep company
	var fl: Vector3 = sites.farm_floor
	views["farm_floor"] = [_eye(fl.x - 15.0, fl.z + 17.0, 4.0), fl + Vector3(0, 0.8, 0)]


func _go(name_v: String) -> void:
	if not views.has(name_v):
		name_v = "overview"
	var v: Array = views[name_v]
	var p: Vector3 = v[0]
	var t: Vector3 = v[1]
	cam.transform = Transform3D(Basis.looking_at(t - p, Vector3.UP), p)
	cam.current = true
	_yaw = cam.rotation.y
	_pitch = cam.rotation.x


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
		_look = (e as InputEventMouseButton).pressed
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if _look else Input.MOUSE_MODE_VISIBLE
	elif e is InputEventMouseMotion and _look:
		var mm := e as InputEventMouseMotion
		_yaw -= mm.relative.x * 0.003
		_pitch = clampf(_pitch - mm.relative.y * 0.003, -1.5, 1.5)
		cam.rotation = Vector3(_pitch, _yaw, 0.0)
	elif e is InputEventKey and (e as InputEventKey).pressed:
		var k := (e as InputEventKey).keycode
		if k == KEY_TAB and rider != null:
			rider.active = not rider.active
			return
		if rider != null and rider.active:
			return
		var names := views.keys()
		if k >= KEY_1 and k <= KEY_9 and k - KEY_1 < names.size():
			_go(String(names[k - KEY_1]))


func _process(dt: float) -> void:
	_frame += 1
	if tree != null:
		tree.step(dt)
	if _shots_dir == "" and clock_rate > 0.0:
		hour = fposmod(hour + dt * clock_rate * 24.0 / (KGamePace.DAY_REAL_MIN * 60.0), 24.0)
		_sky_acc += dt
		if _sky_acc > 0.5:
			_sky_acc = 0.0
			sky.hour = hour
			sky._update()
			_apply_ambient()
	var cam_pos := get_viewport().get_camera_3d().global_position if get_viewport().get_camera_3d() != null else Vector3.ZERO
	if town != null:
		town.step(dt, hour, cam_pos)
		town.sync_lights(sun_alt_rad())
	if fauna != null:
		fauna.step(dt, sun_alt_rad(), cam_pos)
	if _perf_s > 0.0 and _frame > 60:
		_perf_t += dt
		_perf_frames += 1
		_perf_worst = maxf(_perf_worst, dt)
		if _perf_t >= _perf_s:
			print("skyroost: perf %s: %.1f fps average, worst frame %.1f ms, %d frames, %d draw calls, %d primitives" % [_view,
					float(_perf_frames) / _perf_t, _perf_worst * 1000.0, _perf_frames,
					RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
					RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
			get_tree().quit(0)
	if _shot_queue.is_empty():
		if _shots_dir == "" and (rider == null or not rider.active):
			_fly(dt)
		if _quit and _frame > 30:
			get_tree().quit(0)
		return
	if _frame == 1:
		_go(String(_shot_queue[0]))
	elif _frame == 24:
		var name_v: String = _shot_queue.pop_front()
		var img := get_viewport().get_texture().get_image()
		var path := _shots_dir.path_join("skyroost_%s_h%02d%s.png" % [name_v, int(hour), ("_dbg%d" % _ground_debug) if _ground_debug > 0 else ""])
		img.save_png(path)
		print("skyroost: shot ", path)
		_frame = 0
		if _shot_queue.is_empty():
			get_tree().quit(0)


func _fly(dt: float) -> void:
	var v := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): v.z -= 1.0
	if Input.is_key_pressed(KEY_S): v.z += 1.0
	if Input.is_key_pressed(KEY_A): v.x -= 1.0
	if Input.is_key_pressed(KEY_D): v.x += 1.0
	if Input.is_key_pressed(KEY_E): v.y += 1.0
	if Input.is_key_pressed(KEY_Q): v.y -= 1.0
	if v == Vector3.ZERO:
		return
	var sp := 120.0 if Input.is_key_pressed(KEY_SHIFT) else 25.0
	cam.global_position += cam.global_transform.basis * v.normalized() * sp * dt
