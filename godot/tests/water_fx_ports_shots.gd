extends SceneTree
## The 2026-12-20 add-on ports on a real renderer (RTX lane; never headless):
##   python tools\harness.py lock --priority --lane rtx --stall 60 -- <godot> --path godot --resolution 1600x900
##       --script res://tests/water_fx_ports_shots.gd -- --out=<dir> [--only=muzzle,sea,falls] [--reps=2]
## Per case a shot with the port on and the same scene with it off, and the GPU time of each (p50/p90 over SAMPLES frames
## after WARM, the off scene flanking the on one, REPS times: the laptop drifts 3-4 ms between runs, so only deltas
## inside this run mean anything). Prints "SHADER ERROR" lines if a shader fails (search the log). Also the FFT sea's
## rebase: the same world view drawn about two origins 600 m apart, its time frozen, the two shots differenced
## (rebase_diff in the json: mean absolute difference per channel, 0..1). Writes <out>/ports.json.
## The licensed cases (sea, falls) SKIP without the submodule. Checks of the 2026-12-21 follow-ups (each prints
## "PORTS CHECK <name> PASS|FAIL detail" and lands in ports.json "checks"):
##   boat  : KSeaFFT.float_pose on a Beaufort 6 sea: the hull heaves and pitches with the FFT's own heights; NEG a hull
##           at a level with no sea stays still
##   shore : the shore damping (KSeaFFT.bake_damp of tests/water/golden.json's open sea): the waves over the shallows
##           against the open water, with the damping and (NEG) without it; shots shore_on / shore_off from above
##   world : data/biome-testbed/batteredisle/cove/world.json through KratorWorld.build with the add-ons on: the FFT sea
##           took the open water, its damping was baked (and how long); at the shore view, four looks shot and timed
##           against the trochoid sea it replaced: the pack's colour, the hybrid (Krator's shallow tint), and the hybrid
##           see-through (the river's absorption)
var checks := {}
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
var world_path := "res://data/biome-testbed/batteredisle/cove/world.json"
var rebase_beaufort := 5     # --rebase-beaufort=8: a rough sea, whitecaps on screen (the foam lace's phase)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			OUT = a.substr(6)
		elif a.begins_with("--only="):
			only = Array(a.substr(7).split(",", false))
		elif a.begins_with("--rebase-beaufort="):
			rebase_beaufort = int(a.substr(18))
		elif a.begins_with("--world="):
			world_path = a.substr(8)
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
		var sea := KSeaFFT.make(stage, 0.0, {"follow": cam, "beaufort": rebase_beaufort, "origin": o})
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


func check(name: String, good: bool, detail := "") -> void:
	checks[name] = {"pass": good, "detail": detail}
	print("PORTS CHECK %s %s %s" % [name, "PASS" if good else "FAIL", detail])


func _std(a: Array) -> float:
	var m := 0.0
	for v in a:
		m += float(v)
	m /= maxf(1.0, a.size())
	var s := 0.0
	for v in a:
		s += (float(v) - m) * (float(v) - m)
	return sqrt(s / maxf(1.0, a.size()))


# a hull riding the FFT sea: float_pose each frame, its lift and pitch over 6 s; NEG: a hull at a level no sea lies at
func _boat() -> void:
	_world("sea")
	KFxSwitch.set_on("sea_fft", true)
	var sea := KSeaFFT.make(stage, 0.0, {"follow": cam, "beaufort": 6})
	var hull := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.0, 0.8, 6.0)
	hull.mesh = bm
	var hm := StandardMaterial3D.new()
	hm.albedo_color = Color(0.55, 0.32, 0.18)
	hull.material_override = hm
	stage.add_child(hull)
	var still := Node3D.new()
	stage.add_child(still)
	cam.look_at_from_position(Vector3(9.0, 4.0, -8.0), Vector3(0.0, 0.0, -20.0), Vector3.UP)
	var rest := Transform3D(Basis(Vector3.UP, 0.5), Vector3(0.0, 0.0, -20.0))
	var rest2 := Transform3D(Basis(), Vector3(0.0, 5.0, -20.0))
	# (by the clock, not frames: vsync is off, and 360 frames are well under a second of sea)
	t_case = 0.0
	while t_case < 1.0:
		await process_frame
	var lifts := []
	var centre := []
	var pitches := []
	var still_moves := 0.0
	t_case = 0.0
	while t_case < 8.0:
		await process_frame
		var xf := KSeaFFT.float_pose(self, rest, 0.0, 2.4, 0.8)
		hull.global_transform = xf
		lifts.append(xf.origin.y)
		centre.append(KSeaFFT.height(sea, 0.0, -20.0))
		pitches.append((-xf.basis.z).y)
		var x2 := KSeaFFT.float_pose(self, rest2, 5.0, 2.4, 0.8)
		still_moves = maxf(still_moves, x2.origin.distance_to(rest2.origin) + (x2.basis.get_euler() - rest2.basis.get_euler()).length())
	root.get_viewport().get_texture().get_image().save_png(OUT.path_join("boat_on.png"))
	var lm: float = lifts.max() - lifts.min()
	var cm: float = centre.max() - centre.min()
	check("boat heaves with the FFT sea (lift range > 0.4 m over 8 s at Beaufort 6)", lm > 0.4, "%.3f m (the sea at its centre %.3f m)" % [lm, cm])
	var cov := 0.0
	var ml := 0.0
	var mc := 0.0
	for i in lifts.size():
		ml += lifts[i]
		mc += centre[i]
	ml /= lifts.size()
	mc /= centre.size()
	for i in lifts.size():
		cov += (lifts[i] - ml) * (centre[i] - mc)
	var corr := cov / lifts.size() / maxf(1e-9, _std(lifts) * _std(centre))
	check("boat lift follows the sea's height at its centre (correlation > 0.8)", corr > 0.8, "%.3f" % corr)
	check("boat pitches (bow slope range > 0.02)", pitches.max() - pitches.min() > 0.02, "%.4f" % (pitches.max() - pitches.min()))
	check("NEG a hull at a level with no sea is left as it was", still_moves < 1e-6, "%.9f" % still_moves)
	results["boat"] = {"lift_range": lm, "centre_range": cm, "corr": corr, "samples": lifts.size()}
	await _clear()


# the shore damping on golden.json's open sea: the heights' spread over the shallows against the open water, with the
# damping and without it (NEG); shots from above
func _shore() -> void:
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/water/golden.json"))
	var sec: Dictionary = g["section"]
	var k: KWater = null
	for r in sec["surfaces"]:
		if r.get("kind") == "open" and r.get("bed") is Dictionary:
			k = KWater.from_record(r, sec, null)
			break
	var t0 := Time.get_ticks_usec()
	var dm := KSeaFFT.bake_damp([k])
	results["shore_bake_ms"] = (Time.get_ticks_usec() - t0) / 1000.0
	var holder := Node3D.new()
	holder.set_meta("k_damp", dm)
	var shallow := []
	var deep := []
	var r: Array = dm["rect"]
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	while (shallow.size() < 16 or deep.size() < 16) and rng.seed < 100000:
		var x := rng.randf_range(r[0], r[2])
		var z := rng.randf_range(r[1], r[3])
		var d := KSeaFFT.damp_at(holder, x, z)
		if d < 0.15 and d > 0.0 and shallow.size() < 16:
			shallow.append(Vector2(x, z))
		elif d > 0.97 and deep.size() < 16:
			deep.append(Vector2(x, z))
	holder.free()
	var lvl := float(k.level_at(0.0))
	# the shallows on screen: the camera over the first shallow point, the rect's centre beyond it
	var sp: Vector2 = shallow[0] if not shallow.is_empty() else Vector2.ZERO
	var ratios := {}
	for on in [true, false]:
		_world("sea")
		KFxSwitch.set_on("sea_fft", true)
		var opts := {"follow": cam, "beaufort": 6}
		if on:
			opts["damp"] = dm
		var sea := KSeaFFT.make(stage, lvl, opts)
		var mid := Vector3((float(r[0]) + float(r[2])) * 0.5, lvl, (float(r[1]) + float(r[3])) * 0.5)
		cam.look_at_from_position(Vector3(sp.x, lvl + 60.0, sp.y) + (Vector3(sp.x, lvl, sp.y) - mid).normalized() * 40.0, Vector3(sp.x, lvl, sp.y), Vector3.UP)
		for i in 60:
			await process_frame
		var hs := {}
		for i in 240:
			await process_frame
			for j in shallow.size():
				hs["s%d" % j] = (hs.get("s%d" % j, []) as Array) + [KSeaFFT.height(sea, shallow[j].x, shallow[j].y)]
			for j in deep.size():
				hs["d%d" % j] = (hs.get("d%d" % j, []) as Array) + [KSeaFFT.height(sea, deep[j].x, deep[j].y)]
		root.get_viewport().get_texture().get_image().save_png(OUT.path_join("shore_%s.png" % ("on" if on else "off")))
		var ss := 0.0
		var sd := 0.0
		for j in shallow.size():
			ss += _std(hs["s%d" % j])
		for j in deep.size():
			sd += _std(hs["d%d" % j])
		ss /= maxf(1, shallow.size())
		sd /= maxf(1, deep.size())
		ratios[on] = ss / maxf(1e-6, sd)
		await _clear()
	check("shore: the waves over the shallows (damp < 0.15) are under 0.3x the open water's", float(ratios[true]) < 0.3, "%.3f" % ratios[true])
	check("NEG shore: undamped, the shallows' waves are as the open water's (> 0.5x)", float(ratios[false]) > 0.5, "%.3f" % ratios[false])
	results["shore"] = {"ratio_on": ratios[true], "ratio_off": ratios[false], "shallow": shallow.size(), "deep": deep.size()}


# a station world through KratorWorld.build with the add-ons: the sea took the open water, a shot at a shore, the cost
func _world_case() -> void:
	KFxSwitch.set_on("sea_fft", true)
	KFxSwitch.set_on("fall_dress", true)
	_world("none")
	var t0 := Time.get_ticks_usec()
	var w: Node3D = KratorWorld.build(world_path)
	results["world_build_ms"] = (Time.get_ticks_usec() - t0) / 1000.0
	stage.add_child(w)
	await process_frame
	var wr: Dictionary = (w.get_meta("report", {}) as Dictionary).get("water", {})
	var seas := get_nodes_in_group(KSeaFFT.GROUP)
	check("world: the FFT sea took the open water", not seas.is_empty() and wr.get("sea_fft") == true, "seas %d, report %s" % [seas.size(), str(wr.get("sea_fft"))])
	if seas.is_empty():
		return
	var sea := seas[0] as Node3D
	sea.set("follow_target", cam)
	# the cove's canopy kelp (an item, a MultiMesh): where it stands against the sea level, what draws it
	var kelp := {}
	for mmi in w.find_children("item_*", "MultiMeshInstance3D", true, false):
		var m := mmi as MultiMeshInstance3D
		var rec = m.get_meta("krator_record", "")
		if not String(str(rec)).contains("kelp") and not m.name.contains("kelp"):
			var lab := str(m.get_meta("krator", {}))
			if not lab.contains("kelp"):
				continue
		var mm := m.multimesh
		var ys := []
		for i in mini(mm.instance_count, 400):
			ys.append((m.global_transform * mm.get_instance_transform(i)).origin.y)
		var ab := mm.mesh.get_aabb() if mm.mesh != null else AABB()
		var mat = m.material_override if m.material_override != null else (mm.mesh.surface_get_material(0) if mm.mesh != null and mm.mesh.get_surface_count() > 0 else null)
		kelp[str(m.get_path())] = {"n": mm.instance_count, "y_min": ys.min() if not ys.is_empty() else null, "y_max": ys.max() if not ys.is_empty() else null,
			"mesh_aabb_y": [ab.position.y, ab.end.y], "visible": m.is_visible_in_tree(), "material": str(mat),
			"transparency": int(mat.get("transparency")) if mat is BaseMaterial3D else -1,
			"shader": (mat as ShaderMaterial).shader.resource_path if mat is ShaderMaterial and (mat as ShaderMaterial).shader != null else "",
			"render_priority": int(mat.get("render_priority")) if mat is Material else 0}
	results["world_kelp"] = kelp
	results["world_sea_level"] = sea.global_position.y
	print("PORTS kelp %s" % JSON.stringify(kelp))
	check("world: the sea's shore damping was baked (on entering the tree)", sea.has_meta("k_damp"), "%.1f ms" % float(sea.get_meta("k_damp_ms", -1.0)))
	results["world_damp_ms"] = sea.get_meta("k_damp_ms", -1.0)
	# NEG-ish: a world built and thrown away unshown (bp_flora) bakes nothing
	var w2: Node3D = KratorWorld.build(world_path)
	var s2: Array = w2.find_children("SeaFFT", "", true, false)
	check("world: a build never shown bakes no damping", not s2.is_empty() and not (s2[0] as Node).has_meta("k_damp"), "seas %d" % s2.size())
	# a second world at the same sea level entering the tree (a streamed world's second coastal place): its sea stands
	# down, its open grids are shown again, its KWaters read their own heights; the first sea is untouched
	stage.add_child(w2)
	await process_frame
	await process_frame
	var seas2 := get_nodes_in_group(KSeaFFT.GROUP)
	var w2_water: Node = w2.find_child("Water", true, false)
	var grids_back := 0
	var metas := 0
	if w2_water != null:
		for c in w2_water.get_children():
			var kk: Dictionary = c.get_meta("krator", {})
			if kk.has("rect") and kk.has("waves") and (c as Node3D).visible:
				grids_back += 1
		for id in (w2_water.get_meta("surfaces", {}) as Dictionary):
			if (w2_water.get_meta("surfaces")[id] as Object).has_meta("k_sea_fft"):
				metas += 1
	check("world: a second place at the same level keeps its own water (one FFT sea)", seas2.size() == 1 and seas2[0] == sea and grids_back > 0 and metas == 0,
		"seas %d, its grids shown %d, KWaters on the FFT %d" % [seas2.size(), grids_back, metas])
	w2.queue_free()
	await process_frame
	var hidden := []
	var wroot := sea.get_parent()
	for c in wroot.get_children():
		var kk: Dictionary = c.get_meta("krator", {})
		if kk.has("rect") and kk.has("waves") and not (c as Node3D).visible:
			hidden.append(c)
	# the shore: the texel nearest the box's centre where the damping is about half, looked at from its seaward side
	var org := Vector3.ZERO
	if sea.has_meta("k_origin"):
		org = sea.get_meta("k_origin")
	var lvl := sea.global_position.y
	var aim := Vector3(0.0, lvl, 0.0)
	var sea_dir := Vector3(0, 0, 1)
	if sea.has_meta("k_damp"):
		var dm: Dictionary = sea.get_meta("k_damp")
		var img: Image = dm["image"]
		var r: Array = dm["rect"]
		var best := INF
		var bi := Vector2i(-1, -1)
		var ctr := Vector2((float(r[0]) + float(r[2])) * 0.5, (float(r[1]) + float(r[3])) * 0.5)
		var gw := (float(r[2]) - float(r[0])) / img.get_width()
		var gh := (float(r[3]) - float(r[1])) / img.get_height()
		for j in range(1, img.get_height() - 1):
			for i in range(1, img.get_width() - 1):
				var d := img.get_pixel(i, j).r
				if d > 0.4 and d < 0.6:
					var p := Vector2(float(r[0]) + (i + 0.5) * gw, float(r[1]) + (j + 0.5) * gh)
					var dist := p.distance_to(ctr)
					if dist < best:
						best = dist
						bi = Vector2i(i, j)
		if bi.x >= 0:
			var gx := img.get_pixel(bi.x + 1, bi.y).r - img.get_pixel(bi.x - 1, bi.y).r
			var gz := img.get_pixel(bi.x, bi.y + 1).r - img.get_pixel(bi.x, bi.y - 1).r
			sea_dir = Vector3(gx, 0.0, gz).normalized() if Vector2(gx, gz).length() > 1e-6 else sea_dir
			aim = Vector3(float(r[0]) + (bi.x + 0.5) * gw - org.x, lvl, float(r[1]) + (bi.y + 0.5) * gh - org.z)
	cam.look_at_from_position(aim + sea_dir * 70.0 + Vector3.UP * 22.0, aim, Vector3.UP)
	results["world_quality"] = "see-through" if (sea.get("material") as ShaderMaterial).shader.resource_path.contains("transparent") else "opaque"
	results["world_view"] = {"aim": [aim.x, aim.y, aim.z], "seaward": [sea_dir.x, sea_dir.z]}
	# the looks at the shore view, in one run: Krator's sea (the trochoid grids), the FFT as the pack colours it (k_tint 0),
	# the hybrid (the FFT with Krator's shallow-to-deep tint over the bed), and the hybrid see-through (the river's
	# absorption by channel); each timed against Krator's sea measured before and after it
	var sm := sea.get("material") as ShaderMaterial
	var opaque_sh: Shader = sm.shader
	var clear_sh: Shader = load(KSeaFFT.SHORE_TRANSPARENT)
	var looks := {
		"krator": [false, 0.0, opaque_sh],
		"fft": [true, 0.0, opaque_sh],
		"hybrid": [true, 1.0, opaque_sh],
		"hybrid_clear": [true, 1.0, clear_sh],
	}
	var reps := []
	for rep in REPS:
		var row := {}
		for which in ["krator", "fft", "hybrid", "hybrid_clear", "krator2"]:
			var lk: Array = looks[which.trim_suffix("2")]
			var on: bool = lk[0]
			sea.visible = on
			for c in hidden:
				(c as Node3D).visible = not on
			sm.shader = lk[2]
			sm.set_shader_parameter("k_tint", float(lk[1]))
			sm.set_shader_parameter("k_lit", float(lk[1]))
			row[which] = await _measure("world_%s" % which, rep == 0 and which != "krator2")
		var base_p50 := 0.5 * (float(row["krator"]["gpu_p50"]) + float(row["krator2"]["gpu_p50"]))
		var base_p90 := 0.5 * (float(row["krator"]["gpu_p90"]) + float(row["krator2"]["gpu_p90"]))
		for which in ["fft", "hybrid", "hybrid_clear"]:
			row[which + "_delta_p50"] = float(row[which]["gpu_p50"]) - base_p50
			row[which + "_delta_p90"] = float(row[which]["gpu_p90"]) - base_p90
			print("PORTS world rep %d %s delta_p50=%.3f delta_p90=%.3f" % [rep, which, row[which + "_delta_p50"], row[which + "_delta_p90"]])
		reps.append(row)
	sm.shader = opaque_sh
	sm.set_shader_parameter("k_tint", 1.0)
	sm.set_shader_parameter("k_lit", 1.0)
	results["world_hs"] = sea.get_meta("k_hs", -1.0)
	results["world_beaufort"] = KSeaFFT.beaufort_for_hs(float(sea.get_meta("k_hs", -1.0)))
	# lighter with depth: the band of shallows by the shore (the frame's rows 47-62 %) is lighter in the hybrid than in the
	# pack's colour, and the deep foreground (rows 80-100 %) about the same: mean luma 0..1 of each look over each band
	var bands := {}
	for nm in ["krator", "fft", "hybrid", "hybrid_clear"]:
		var im := Image.load_from_file(OUT.path_join("world_%s.png" % nm))
		var row := []
		for band in [[0.47, 0.62], [0.8, 1.0]]:
			var tot := 0.0
			var n := 0
			for y in range(int(im.get_height() * band[0]), int(im.get_height() * band[1]), 4):
				for x in range(0, im.get_width(), 4):
					tot += im.get_pixel(x, y).get_luminance()
					n += 1
			row.append(tot / maxf(1.0, n))
		bands[nm] = row
	results["world_luma_bands"] = bands
	check("hybrid: the shallows by the shore are lighter than the pack's colour there (> 1.4x)", float(bands["hybrid"][0]) > float(bands["fft"][0]) * 1.4,
		"shore band: krator %.3f fft %.3f hybrid %.3f clear %.3f" % [bands["krator"][0], bands["fft"][0], bands["hybrid"][0], bands["hybrid_clear"][0]])
	check("hybrid: the deep water is the pack's colour still (foreground within 0.02 luma)", absf(float(bands["hybrid"][1]) - float(bands["fft"][1])) < 0.02,
		"foreground: fft %.3f hybrid %.3f" % [bands["fft"][1], bands["hybrid"][1]])
	# the pack's own see-through surface (its include patched for the hook) still compiles and draws
	var plain := KSeaFFT.make(stage, lvl + 400.0, {"quality": "medium", "beaufort": 3})
	for i in 20:
		await process_frame
	check("the pack's plain see-through surface still draws (no SHADER ERROR: see the log)", plain != null)
	plain.queue_free()
	results["world"] = reps
	sea.visible = true
	await _clear()


# the wake field across a rebase: splashes at one point build a foam patch, then the world rebases 600 m (the camera
# moved with it); the frames just before and just after, differenced. With the pack's own scene-space grid (NEG,
# k_wake_world false) a rebase past its 256 m clears the field and the patch goes
func _wake() -> void:
	var diffs := {}
	for world_grid in [true, false]:
		_world("sea")
		KFxSwitch.set_on("sea_fft", true)
		var o := Vector3(-123456.0, 0.0, 98765.0)
		var sea := KSeaFFT.make(stage, 0.0, {"follow": cam, "beaufort": 2, "origin": o})
		sea.set("k_wake_world", world_grid)
		var p := Vector3(0.0, 0.0, -20.0)
		cam.look_at_from_position(p + Vector3(0.0, 26.0, 12.0), p, Vector3.UP)
		t_case = 0.0
		var next := 0.0
		while t_case < 3.5:
			await process_frame
			if t_case >= next:
				next += 0.08
				var a := t_case * 2.3
				sea.call("add_splash", p + Vector3(cos(a), 0.0, sin(a)) * 3.0, 2.2, 0.7, 1.0)
		for i in 3:
			await process_frame
		var img_a := root.get_viewport().get_texture().get_image()
		var d := Vector3(600.0, 0.0, -400.0)
		KSeaFFT.set_origin(sea, o + d)
		cam.global_position -= d
		for i in 4:
			await process_frame
		var img_b := root.get_viewport().get_texture().get_image()
		if world_grid:
			img_a.save_png(OUT.path_join("wake_before.png"))
			img_b.save_png(OUT.path_join("wake_after.png"))
		else:
			img_b.save_png(OUT.path_join("wake_after_neg.png"))
		diffs[world_grid] = _diff(img_a, img_b)
		await _clear()
	results["wake"] = {"diff": diffs[true], "diff_neg": diffs[false]}
	check("wake: the foam patch stays on the world across a 600 m rebase (diff < 0.5x the NEG's)", float(diffs[true]) < 0.5 * float(diffs[false]),
		"%.5f against NEG (the pack's scene grid) %.5f" % [diffs[true], diffs[false]])


# the underwater view on the FFT sea: the camera 0.35 m under the level in a Beaufort 4 sea; the view's water height from
# KSeaFFT.wave_y (as walk.gd and the testbed now take it) against the flat level (NEG, always under)
func _under() -> void:
	_world("sea")
	KFxSwitch.set_on("sea_fft", true)
	var sea := KSeaFFT.make(stage, 0.0, {"follow": cam, "beaufort": 4})
	var fx := KratorUnderwaterFx.new()
	cam.add_child(fx)
	cam.look_at_from_position(Vector3(0.0, -0.35, 0.0), Vector3(0.0, -0.2, -30.0), Vector3.UP)
	t_case = 0.0
	while t_case < 1.0:
		await process_frame
	var subs := []
	var flat := []
	var shot_sub := false
	var shot_air := false
	t_case = 0.0
	while t_case < 8.0:
		await process_frame
		var c := cam.global_position
		fx.update_state(c.y, 0.0, t_case, 1.0)
		flat.append(fx.current_submerge)
		fx.update_state(c.y, KSeaFFT.wave_y(self, c.x, c.z, 0.0), t_case, 1.0)
		subs.append(fx.current_submerge)
		if not shot_sub and fx.current_submerge >= 1.0:
			await process_frame
			root.get_viewport().get_texture().get_image().save_png(OUT.path_join("under_sub.png"))
			shot_sub = true
		elif not shot_air and fx.current_submerge <= 0.0:
			await process_frame
			root.get_viewport().get_texture().get_image().save_png(OUT.path_join("under_air.png"))
			shot_air = true
	var lo: float = subs.min()
	var hi: float = subs.max()
	var under := 0
	for s in subs:
		if float(s) >= 0.999:
			under += 1
	results["under"] = {"submerge_min": lo, "submerge_max": hi, "under_share": float(under) / subs.size(), "frames": subs.size()}
	check("underwater: the view follows the FFT's waves at the camera (now under, now in air)", lo <= 0.01 and hi >= 0.99,
		"submerge %.2f..%.2f, under %.0f%% of %d frames" % [lo, hi, 100.0 * under / subs.size(), subs.size()])
	check("NEG underwater: on the flat level the camera is always under", float(flat.min()) >= 0.999, "%.2f" % float(flat.min()))
	await _clear()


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
	if licensed and (only.is_empty() or "wake" in only):
		await _wake()
	if licensed and (only.is_empty() or "under" in only):
		await _under()
	if licensed and (only.is_empty() or "boat" in only):
		await _boat()
	if licensed and (only.is_empty() or "shore" in only):
		await _shore()
	if licensed and (only.is_empty() or "world" in only):
		await _world_case()
	if licensed and (only.is_empty() or "rebase" in only or "sea" in only):
		results["rebase_beaufort"] = rebase_beaufort
		await _rebase()
	var f := FileAccess.open(OUT.path_join("ports.json"), FileAccess.WRITE)
	results["checks"] = checks
	f.store_string(JSON.stringify(results, "  "))
	f.close()
	quit(0)
