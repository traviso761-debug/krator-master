extends SceneTree
## THE TERRAIN RULES, BEFORE AND AFTER: the drawn Xanadu open world from the same eyes with the ground as it is and with the
## biomes' own soils (krator/biome_soils.gd; openworld/xanadu-sphere/PLAN-TERRAIN-ROLLOUT.md), in one run, so the ground's shader is
## the only thing that differs between two pictures. Never headless; open every picture:
##   python tools/harness.py lock --priority --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/xanadu_terrain_look.gd -- --drawn --out=<dir>
## --views=a,b     only these: names of VIEWS, PLACES or BORDERS, or places, borders, all (VIEWS otherwise)
## --at=<name>:<x>,<z>,<up>,<x>,<z>,<up>[,<fov>]   another view: the eye, then what it looks at (the sphere's frame, metres over the ground)
## --states=off,on,biomes,slots,dished   which grounds: as it is, by the rules, and the rules' own maps (bs_debug)
## --states=dark,laid   the Rift by night without its plants' light (xanadu/xa_rift_glow.gd) and with it, in one run (--hour=23)
## --states=squared,laid   the ground with its marks of a grid (as with --no-woods-turn --no-near-detile) and without them, in one run
## --states=flat,laid   the ground as with --no-land-shape (krator/land_shape.gd: its swells, knolls and gullies) and with them, in one run;
##                 without plants (--no-flora --no-rocks): what stands is not moved between the two
## --states=laid   the scene as it lays itself, nothing swapped: with --soils the biomes' ground, the near ground at the walker's feet
##                 (krator/near_ground.gd) and the plants by the rules; without it the world as it is
## --frames=<n>    frames drawn before a picture is kept (6)     --hour=<h> (8.6)
## --basin         the south-east tectonic basin's own open world (se_basins_open.tscn) instead: its views by --at
## On software Vulkan (no card) with GALLIVM_PERF=no_aos_sampling: its quick filter rounds the control map to 8 bits, and faint panels of
## 64 m show on the snow.
## Prints each view's median GPU time a frame for each ground where the driver measures it (a real card, --frames=200): the gate of
## the plan's T1.

const BiomeSoils := preload("res://krator/biome_soils.gd")

## the views timed when none is asked for. Name, the eye x, z and metres over the ground, what it looks at the same way, the field of view
const VIEWS: Array[Array] = [
	["twins_catch", -217800.0, -74600.0, 500.0, -214500.0, -71300.0, 0.0, 55.0],
	["twins_catch_fan", -212300.0, -72300.0, 350.0, -215200.0, -70600.0, 0.0, 55.0],
	["opal_mouth", -224300.0, -50600.0, 500.0, -220300.0, -50000.0, 0.0, 55.0],
	["throne_vale", -233500.0, -71000.0, 400.0, -230200.0, -73600.0, 0.0, 55.0],
	["high_rift", -155334.0, -59682.0, 408.0, -156704.0, -56736.0, 0.0, 55.0],
]
## the places the owner named on 2026-12-23. Each needs its tiles (openworld/xanadu-sphere/tools: bake_se_expansion.py,
## bake_west_expansion.py, bake_high_rift_expansion.py): without them a place's land is the coarse layer's
const PLACES: Array[Array] = [
	["xanadu", -238929.0, -61045.0, 411.0, -241056.0, -62432.0, 0.0, 55.0],
	["oidong", -203021.0, -57026.0, 408.0, -205152.0, -54944.0, 0.0, 55.0],
	["opal", -213336.0, -48874.0, 384.0, -216736.0, -48800.0, 0.0, 55.0],
	["twins", -221994.0, -71994.0, 231.0, -224416.0, -73312.0, 0.0, 55.0],
	["catch", -212458.0, -81512.0, 298.0, -215008.0, -82400.0, 0.0, 55.0],
	["gods_hearth", -234686.0, -83046.0, 401.0, -235680.0, -79840.0, 0.0, 55.0],
	["high_rift", -155334.0, -59682.0, 408.0, -156704.0, -56736.0, 0.0, 55.0],
	["rift_rim_s", -238460.0, -44758.0, 260.0, -240544.0, -45600.0, 0.0, 55.0],
	["bowl", -205970.0, -103633.0, 393.0, -205206.0, -101495.0, 0.0, 55.0],
	["stalker_range", -170377.0, -112771.0, 247.0, -172162.0, -112304.0, 0.0, 55.0],
	["se_outer_wall", -262486.0, -86965.0, 231.0, -262512.0, -89898.0, 0.0, 55.0],
	["rift", -256281.0, -59310.0, 266.0, -257544.0, -57966.0, 0.0, 55.0],
	["rift_rim_n", -268315.0, -79212.0, 218.0, -265685.0, -77812.0, 0.0, 55.0],
	["rift_rim_w", -281390.0, -85360.0, 290.0, -279490.0, -85136.0, 0.0, 55.0],
	["labyrinth", -301907.0, -55028.0, 171.0, -300869.0, -53386.0, 0.0, 55.0],
	["firebliss", -315610.0, -78521.0, 237.0, -317202.0, -80640.0, 0.0, 55.0],
	["copper_glacier", -304517.0, -109194.0, 349.0, -304255.0, -107211.0, 0.0, 55.0],
]
## five borders from a walker's eye
const BORDERS: Array[Array] = [
	["foot_twins_catch", -215596.0, -71834.0, 3.0, -215730.0, -72008.0, 6.0, 55.0],
	["foot_twins_catch2", -213506.0, -71141.0, 3.0, -213495.0, -70921.0, 6.0, 55.0],
	["foot_hearth_xanadu", -237175.0, -76353.0, 3.0, -237377.0, -76267.0, 6.0, 55.0],
	["foot_wall_catch", -213491.0, -86431.0, 3.0, -213708.0, -86472.0, 6.0, 55.0],
	["foot_oidong_xanadu", -219804.0, -55027.0, 3.0, -219990.0, -54911.0, 6.0, 55.0],
]
const DEBUG := {"biomes": 1, "slots": 2, "dished": 3}

var scene: Node3D
var basin := false
var region: RefCounted
var out_dir := ""
var views: Array[Array] = []
const LAID := ["laid", "dark", "squared", "flat"]
var states: Array[String] = ["off", "on"]
var frames := 6
var hour := 8.6
var shader_off: Shader
var shader_on: Shader


func arg(k: String, d: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--" + k + "="):
			return a.substr(k.length() + 3)
	return d


func _initialize() -> void:
	out_dir = arg("out", ProjectSettings.globalize_path("res://../shots/xanadu-terrain-look"))
	DirAccess.make_dir_recursive_absolute(out_dir)
	frames = int(arg("frames", "6"))
	hour = float(arg("hour", "8.6"))
	if arg("states", "") != "":
		states.assign(Array(arg("states", "").split(",")))
	var want := arg("views", "" if arg("at", "") != "" else "timed").split(",")
	for g: Array in [["timed", VIEWS], ["places", PLACES], ["borders", BORDERS]]:
		for v: Array in g[1]:
			if (want.has("all") or want.has(g[0]) or want.has(v[0])) and not views.has(v):
				views.append(v)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--at="):
			var n := a.substr(5).get_slice(":", 0)
			var q := Array(a.substr(5).get_slice(":", 1).split_floats(","))
			views.append([n] + q + ([] if q.size() > 6 else [55.0]))
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	RenderingServer.render_loop_enabled = false      # nothing is drawn until a view has settled
	basin = OS.get_cmdline_user_args().has("--basin")
	scene = (load("res://se_basins_open.tscn" if basin else "res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	_run()


func _run() -> void:
	for i in 6:
		await process_frame
	region = scene.get("region")
	if region == null or not region.get("drawn"):
		print("FAIL  the drawn world did not load (--drawn, and godot/data/xanadu-drawn)")
		quit(1)
		return
	var mat: ShaderMaterial = region.get("mat_ground")
	scene.set("clock_rate", 0.0)
	scene.set("walk_mode", false)
	if scene.get("host") != null:
		(scene.get("host") as Object).call("set_chrome", false)
	if states.any(func(s: String) -> bool: return not LAID.has(s)):
		shader_off = load("res://esper/es_ground.gdshader")
		mat.shader = shader_off
		print("soils ", BiomeSoils.switch_on(mat, region.get("off"), states.any(func(s: String) -> bool: return DEBUG.has(s))))
		shader_on = mat.shader
	for v in views:
		await _view(v)
	print("done: ", out_dir)
	quit(0)


var _kept_glow: RefCounted = null


func _view(v: Array) -> void:
	_shapes(states[0] != "flat")
	var e: Vector2 = await _stand(v)
	for l: DirectionalLight3D in root.find_children("*", "DirectionalLight3D", true, false):
		print("  light %s: %.2f of %s from %s, shown %s" % [l.name, l.light_energy, l.light_color, l.global_basis.z.snappedf(0.01), l.is_visible_in_tree()])
	for we: WorldEnvironment in root.find_children("*", "WorldEnvironment", true, false):
		var en := we.environment
		print("  air: ambient %.2f of %s, the sky's share %.2f, exposure %.2f, contrast %.2f, saturation %.2f, brightness %.2f" % [en.ambient_light_energy, en.ambient_light_color,
			en.ambient_light_sky_contribution, en.tonemap_exposure, en.adjustment_contrast, en.adjustment_saturation, en.adjustment_brightness])
	await _life(e)
	for s in states:
		if LAID.has(s):
			if _shapes(s != "flat"):
				await _stand(v)
			_rift_light(s != "dark")
			for k: String in ["woods_turn", "near_detile"]:
				(region.get("mat_ground") as ShaderMaterial).set_shader_parameter(k, 0.0 if s == "squared" or OS.get_cmdline_user_args().has("--no-" + k.replace("_", "-")) else 1.0)
		else:
			_ground(s)
		for i in 3:
			await process_frame
		RenderingServer.render_loop_enabled = true
		await _near_and_meadow()
		var gpu: Array[float] = []
		var t1 := Time.get_ticks_msec()
		for i in frames:
			await RenderingServer.frame_post_draw
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
		var img := root.get_viewport().get_texture().get_image()
		RenderingServer.render_loop_enabled = false
		img.save_png(out_dir.path_join("%s_%s.png" % [v[0], s]))
		var g := gpu.slice(mini(3, gpu.size() - 1))
		g.sort()
		print("  %s_%s.png  gpu %.2f ms a frame, %.1f s for %d frames" % [v[0], s, g[g.size() / 2], (Time.get_ticks_msec() - t1) / 1000.0, frames])


## the eye set down in a view, and the ground, the water and the sky about it ready; back comes its place in the scene's frame
func _stand(v: Array) -> Vector2:
	var t0 := Time.get_ticks_msec()
	var off: Vector2 = region.get("off")
	var e := Vector2(v[1], v[2]) - off
	var a := Vector2(v[4], v[5]) - off
	scene.callv("jump_to", [e.x, e.y, float(v[3])] + ([] if basin else [false]))
	var o: Vector2 = region.get("origin")
	var ye: float = region.call("height_at", e.x, e.y)
	var ya: float = region.call("height_at", a.x, a.y)
	scene.call("_look_from", Vector3(e.x - o.x, ye + float(v[3]), e.y - o.y), Vector3(a.x - o.x, ya + float(v[6]), a.y - o.y))
	(scene.get("cam") as Camera3D).fov = float(v[7])
	var sky: Object = scene.get("sky")
	sky.set("hour", hour)
	sky.call("_update")
	for i in 8:
		await process_frame
	# (and its water, a few rows a frame: while any are left the region holds no place its water was last laid from)
	while not (bool(region.call("is_settled")) and (region.get("_last_water") as Vector2).is_finite()) and Time.get_ticks_msec() - t0 < 240000:
		await process_frame
	print("%s: settled %s in %.0f s, the eye %.0f m up at %.0f m" % [v[0], region.call("is_settled"), (Time.get_ticks_msec() - t0) / 1000.0, v[3], ye])
	return e


## the land's middle shapes (krator/land_shape.gd) on it or off it; whether that changed anything
var _kept_shape: RefCounted = null
func _shapes(on: bool) -> bool:
	var now: RefCounted = region.get("land_shape")
	if (now != null) == on or (on and _kept_shape == null):
		return false
	if not on:
		_kept_shape = now
	region.call("set_land_shape", _kept_shape if on else null)
	return true


## what grows and lies about round the eye stands before a picture is taken, as the scene's own shots have it (xanadu_open.gd); at is
## the eye in the scene's frame. Nothing with --no-life, --no-flora, --no-rocks
func _life(at: Vector2) -> void:
	var t0 := Time.get_ticks_msec()
	var flora: Object = scene.get("flora")
	if flora != null:
		# the library read, the lattice laid round the eye, Oidong's and the High Rift's plants merged in: all come in between frames
		while bool(flora.call("stale")) and Time.get_ticks_msec() - t0 < 1200000:
			await process_frame
		print("  plants %s after %.0f s" % ["still missing" if bool(flora.call("stale")) else "stand", (Time.get_ticks_msec() - t0) / 1000.0])
		if not basin:        # (its jump has planted there already)
			flora.call("settle")
	var west: Object = scene.get("west_rocks")
	if west != null:
		west.call("settle_at", at)
	var rocks: Object = scene.get("rocks")
	if rocks != null:
		rocks.call("plan_now", Vector3(at.x, 0.0, at.y))
		print("  rocks ", rocks.get("stats"))
	if flora != null or rocks != null:
		print("  what grows and lies about stands after %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))


## the near ground's maps drawn and the meadow grown, where the scene has them (only the maps are drawn meanwhile)
func _near_and_meadow() -> void:
	var near: Node3D = scene.get("near_ground")
	var sward: Object = scene.get("grass")
	var t0 := Time.get_ticks_msec()
	root.disable_3d = true
	for i in 600:
		await process_frame
		if i > 6 and (near == null or bool(near.call("settled"))) and (sward == null or not bool(sward.call("is_busy"))):
			break
	root.disable_3d = false
	if near != null or sward != null:
		print("  near ground %s, meadow %s, after %.1f s" % [near.get("reach") if near != null else "none", sward.get("stats") if sward != null else "none", (Time.get_ticks_msec() - t0) / 1000.0])


## the Rift's plants' light as the scene has it, or as with --no-rift-glow: none afar, and the plants at the eye as by day
func _rift_light(lit: bool) -> void:
	if not lit and scene.get("rift_glow") != null:
		_kept_glow = scene.get("rift_glow")
		_kept_glow.call("clear")
		for k: String in ["gill", "lantern"]:
			if _kept_glow.get(k) != null:
				(_kept_glow.get(k) as StandardMaterial3D).emission_energy_multiplier = (_kept_glow.get(k.to_upper()) as Vector2).x
		scene.set("rift_glow", null)
	elif lit and _kept_glow != null:
		_kept_glow.set("k", -1.0)
		scene.set("rift_glow", _kept_glow)
		_kept_glow = null


## the ground drawn one way or the other: its shader swapped, and the near and far builds made again from it
func _ground(s: String) -> void:
	var mat: ShaderMaterial = region.get("mat_ground")
	mat.shader = shader_off if s == "off" else shader_on
	mat.set_shader_parameter("debug_mode", 4 if DEBUG.has(s) else 0)
	mat.set_shader_parameter("bs_debug", DEBUG.get(s, 0))
	for k: String in ["near", "far"]:
		var c := Callable(region, "_%s_sync" % k)
		if RenderingServer.frame_pre_draw.is_connected(c):
			RenderingServer.frame_pre_draw.disconnect(c)
		region.set("mat_" + k, null)
		(region.get("_%s_names" % k) as Array).clear()
		(region.get("_%s_seen" % k) as Dictionary).clear()
	region.call("set_far_lite", region.get("far_lite_on"))
	region.set("_near_built", -1)
