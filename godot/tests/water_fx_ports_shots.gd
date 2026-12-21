extends SceneTree
## The 2026-12-20 add-on ports on a real renderer (RTX lane; never headless):
##   python tools\harness.py lock --priority --lane rtx --stall 60 -- <godot> --path godot --resolution 1600x900
##       --script res://tests/water_fx_ports_shots.gd -- --out=<dir> [--only=muzzle,sea,falls] [--reps=2]
## Per case a shot with the port on and the same scene with it off, and the GPU time of each (p50/p90 over SAMPLES frames
## after WARM, the off scene flanking the on one, REPS times: the laptop drifts 3-4 ms between runs, so only deltas
## inside this run mean anything). Prints "SHADER ERROR" lines if a shader fails (search the log). Also the FFT sea's
## rebase: the same world view drawn about two origins 600 m apart, its time frozen, the two shots differenced
## (rebase_diff in the json: mean absolute difference per channel, 0..1). Writes <out>/ports.json.
## The licensed cases (sea, falls) SKIP without the submodule.
var OUT := "user://ports"
var WARM := 120
var SAMPLES := 240
var REPS := 2
var only: Array = []
var stage: Node3D
var cam: Camera3D
var fx: KCombatFx
var t_case := 0.0
var ticker := Callable()
var results := {}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			OUT = a.substr(6)
		elif a.begins_with("--only="):
			only = Array(a.substr(7).split(",", false))
		elif a.begins_with("--reps="):
			REPS = int(a.substr(7))
	DirAccess.make_dir_recursive_absolute(OUT)
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_run.call_deferred()


func _process(delta: float) -> bool:
	t_case += delta
	if ticker.is_valid():
		ticker.call(delta)
	if fx != null and is_instance_valid(fx):
		fx.step(delta)
	return false


func _world(frame: String) -> void:
	stage = Node3D.new()
	root.add_child(stage)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	we.environment = env
	stage.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -32, 0)
	sun.shadow_enabled = true
	stage.add_child(sun)
	cam = Camera3D.new()
	cam.fov = 66.0
	cam.far = 20000.0
	stage.add_child(cam)
	cam.current = true
	match frame:
		"fx":
			var gnd := MeshInstance3D.new()
			var pm := PlaneMesh.new()
			pm.size = Vector2(40, 40)
			gnd.mesh = pm
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(0.35, 0.33, 0.3)
			gnd.material_override = gm
			stage.add_child(gnd)
			cam.look_at_from_position(Vector3(0, 1.8, 6.5), Vector3(0, 1.3, 0), Vector3.UP)
		"sea":
			cam.look_at_from_position(Vector3(0, 6.0, 2.0), Vector3(0, -1.5, -40), Vector3.UP)


func _clear() -> void:
	ticker = Callable()
	fx = null
	if stage:
		stage.queue_free()
		stage = null
	await process_frame
	await process_frame


func _measure(name: String, shot: bool) -> Dictionary:
	var vp := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	t_case = 0.0
	for i in WARM:
		await process_frame
	var g := []
	for i in SAMPLES:
		await process_frame
		g.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
	g.sort()
	var r := {"gpu_p50": g[g.size() / 2], "gpu_p90": g[int(g.size() * 0.9)]}
	if shot:
		root.get_viewport().get_texture().get_image().save_png(OUT.path_join(name + ".png"))
	print("PORTS %s gpu_p50=%.3f gpu_p90=%.3f" % [name, r.gpu_p50, r.gpu_p90])
	return r


# ---- the cases: each a builder taking on (true: the port; false: what Krator draws without it)
func _muzzle(on: bool) -> void:
	_world("fx")
	fx = KCombatFx.new()
	stage.add_child(fx)
	KFxSwitch.set_on("muzzle", on)
	var guns := [["pistol", Vector3(-2.4, 1.3, 0)], ["rifle", Vector3(-0.8, 1.3, 0)], ["cannon", Vector3(0.8, 1.0, 0)], ["launcher", Vector3(2.4, 1.3, 0)]]
	var every := 0.25
	var acc := [every]
	ticker = func(dt: float) -> void:
		acc[0] += dt
		if acc[0] < every:
			return
		acc[0] = 0.0
		for gun in guns:
			var a: Vector3 = gun[1]
			var d := Vector3(0.25, 0.05, -1.0).normalized()
			fx.muzzle(a, d, String(gun[0]))
			fx.tracer(a, a + d * 30.0, Color(1.0, 0.85, 0.45))


func _sea(on: bool) -> void:
	_world("sea")
	if on:
		KFxSwitch.set_on("sea_fft", true)
		KSeaFFT.make(stage, 0.0, {"follow": cam, "beaufort": 4})
	else:
		_trochoid_sea()


func _trochoid_sea() -> void:
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/water/golden.json"))
	var sec: Dictionary = (g["section"] as Dictionary).duplicate(true)
	var pond: Dictionary = {}
	for r_v: Variant in sec["surfaces"]:
		if str((r_v as Dictionary)["name"]) == "pond":
			pond = r_v
	pond["level"] = 0.0
	pond["base"] = 0.0
	pond["bounds"] = [-120, -160, 120, 80]
	pond["extent"] = [-120, -160, 120, 80]
	sec["surfaces"] = [pond]
	sec["probes"] = []
	var atm: Object = load("res://krator/atmos.gd").new()
	atm.call("load_presets", {"presets": {"waves": g["waves"]}})
	stage.add_child(KratorWater.build(sec, null, atm, 0.45))


func _falls(on: bool) -> void:
	_world("none")
	KFxSwitch.set_on("fall_dress", on)
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/water/core_pass_golden.json"))
	var ids: Dictionary = g["ids"]
	var opts := {"fall": {ids["fall"]: {"footK": 0.8, "plungeR": 9.0, "lipK": 0.85}}, "fall_dress": {"min_drop": 0.0}}
	var w: Node3D = KratorWater.build(g["section"], null, null, 2.0, opts)
	stage.add_child(w)
	var k: KWater = null
	for id in w.get_meta("surfaces"):
		if (w.get_meta("surfaces")[id] as KWater).kind == "fall":
			k = w.get_meta("surfaces")[id]
	var f := KFallDress.fit(k)
	var lip: Vector3 = f["lip"]
	var b: Basis = f["basis"]
	var h := float(f["height"])
	var mid := Vector3(lip.x, float(f["pool_y"]) + h * 0.45, lip.z) + b.z * float(f["reach"]) * 0.5
	var eye := mid + b.z * maxf(18.0, h * 1.6) + b.x * h * 0.35 + Vector3.UP * h * 0.15
	cam.look_at_from_position(eye, mid, Vector3.UP)
	# a cliff behind the curtain, so the dressing reads against rock (both sides)
	var cliff := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(float(f["width"]) * 4.0 + 10.0, h + 4.0, 8.0)
	cliff.mesh = bm
	var cm := StandardMaterial3D.new()
	cm.albedo_color = Color(0.36, 0.34, 0.32)
	cliff.material_override = cm
	stage.add_child(cliff)
	cliff.global_transform = Transform3D(b, Vector3(lip.x, float(f["pool_y"]) + (h + 4.0) * 0.5 - 2.0, lip.z) - b.z * 4.3)
	results["falls_fit"] = {"height": h, "width": f["width"], "reach": f["reach"], "dressed": int(w.get_meta("report").get("fall_dress", 0))}


# the FFT sea's rebase: the same world view about two origins 600 m apart, time frozen, the shots differenced; and, the
# negative, the second origin with the camera left at the first one's scene position (other water: a larger difference)
func _rebase() -> void:
	var shots := []
	var o0 := Vector3(-123456.0, 0.0, 98765.0)
	var eye_w := o0 + Vector3(40.0, 6.0, -20.0)
	for cfg in [[Vector3.ZERO, true], [Vector3(600.0, 0.0, -400.0), true], [Vector3(600.0, 0.0, -400.0), false]]:
		_world("sea")
		var o: Vector3 = o0 + (cfg[0] as Vector3)
		var sea := KSeaFFT.make(stage, 0.0, {"follow": cam, "beaufort": 5, "origin": o})
		sea.set("time_scale", 0.0)
		sea.set("simulation_time", 30.0)
		var at := eye_w - (o if bool(cfg[1]) else o0)
		cam.look_at_from_position(at, at + Vector3(0, -7.5, -42), Vector3.UP)
		for i in 90:
			await process_frame
		var img := root.get_viewport().get_texture().get_image()
		img.save_png(OUT.path_join("sea_rebase_%d.png" % shots.size()))
		shots.append(img)
		await _clear()
	results["rebase_diff"] = _diff(shots[0], shots[1])
	results["rebase_diff_neg"] = _diff(shots[0], shots[2])
	print("PORTS rebase_diff=%.5f (NEG, the view not moved with the origin: %.5f)" % [results["rebase_diff"], results["rebase_diff_neg"]])


func _diff(a: Image, c: Image) -> float:
	var tot := 0.0
	var n := 0
	for y in range(0, a.get_height(), 4):
		for x in range(0, a.get_width(), 4):
			var p := a.get_pixel(x, y)
			var q := c.get_pixel(x, y)
			tot += (absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b)) / 3.0
			n += 1
	return tot / maxf(1.0, float(n))


func _run() -> void:
	var licensed := ResourceLoader.exists(KSeaFFT.SCRIPT)
	var cases := [["muzzle", _muzzle, true], ["sea", _sea, licensed], ["falls", _falls, ResourceLoader.exists(KFallDress.SCRIPT)]]
	for cs in cases:
		var name: String = cs[0]
		if not only.is_empty() and not (name in only):
			continue
		if not bool(cs[2]):
			print("SKIP %s: the licensed submodule is not here" % name)
			continue
		var reps := []
		for rep in REPS:
			var row := {}
			for which in ["off", "on", "off2"]:
				(cs[1] as Callable).call(which == "on")
				row[which] = await _measure("%s_%s" % [name, which], rep == 0 and which != "off2")
				await _clear()
			row["delta_p50"] = float(row["on"]["gpu_p50"]) - 0.5 * (float(row["off"]["gpu_p50"]) + float(row["off2"]["gpu_p50"]))
			row["delta_p90"] = float(row["on"]["gpu_p90"]) - 0.5 * (float(row["off"]["gpu_p90"]) + float(row["off2"]["gpu_p90"]))
			print("PORTS %s rep %d delta_p50=%.3f delta_p90=%.3f" % [name, rep, row["delta_p50"], row["delta_p90"]])
			reps.append(row)
		results[name] = reps
	if licensed and (only.is_empty() or "rebase" in only or "sea" in only):
		await _rebase()
	var f := FileAccess.open(OUT.path_join("ports.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(results, "  "))
	f.close()
	quit(0)
