extends SceneTree
## The crowd's stress test: how many rigged people (krator/sim_crowd.gd's external pool, the figures every settlement draws)
## can be on screen at once. Run WINDOWED on the GPU, on the RTX lane so runs compare:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/perf/crowd_stress.gd
## A bare ground, a sun with shadows, the camera at eye height; N Dasri stand and walk in the camera's view between 4 m and
## the far edge of the field (area-uniform, so most are far, as in a real crowd), every one bound and stepped each frame.
## For each N of CROWD_N (default 25,50,100,150,200,300,400,600): 60 warm-up frames, then 200 measured with vsync off:
##   full        everything as a settlement runs it
##   no step     the pool not stepped (poses frozen): what the script and the animation cost
##   no shadow   the sun's shadows off: what the shadow passes cost
## Reports p50 / p95 frame time, draw calls, primitives and the pool's own step time, and the ceilings: the largest N whose
## p95 is under 16.7 ms (60 fps) and under 33.3 ms (30 fps). Writes user://crowd_stress.json (and CROWD_OUT when given).
## CROWD_SHOT: a path stem; the view at each level saved as <stem>-<N>.png.
## CROWD_FAR (default 90): the field's far edge in metres. CROWD_ARGS: `key=value,...` set on the crowd before it spawns
## (the far-figure switches under test). Stops climbing once a level's p50 passes 100 ms.

const WARM := 60
const MEASURE := 200
const PASSES := ["full", "no step", "no shadow"]

var crowd: Node3D = null
var cam: Camera3D = null
var sun: DirectionalLight3D = null
var levels: Array = []
var far_m := 90.0
var li := -1
var pass_i := 0
var n_now := 0
var f := 0
var last_us := 0
var times: Array = []
var draws: Array = []
var prims: Array = []
var step_us: Array = []
var results: Array = []
var _slots := {}
var _bases: Array = []
var _t := 0.0
var _spawn_ms := 0


func _h(a: int, b: int) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ 0x2F6E2B1
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		print("FAIL  crowd_stress.gd must run windowed on the GPU (no --headless)")
		quit(1)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var want := OS.get_environment("CROWD_N")
	for s: String in (want if want != "" else "25,50,100,150,200,300,400,600").split(","):
		levels.append(int(s))
	if OS.get_environment("CROWD_FAR") != "":
		far_m = float(OS.get_environment("CROWD_FAR"))
	var world := Node3D.new()
	world.name = "StressWorld"
	root.add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	e.sky = sky
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.environment = e
	world.add_child(env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, 35.0, 0.0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120.0
	world.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(900.0, 900.0)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.42, 0.36, 0.27)
	gm.roughness = 0.95
	ground.material_override = gm
	world.add_child(ground)
	cam = Camera3D.new()
	cam.fov = 70.0
	cam.far = 2000.0
	world.add_child(cam)
	cam.position = Vector3(0.0, 1.7, 0.0)
	cam.rotation = Vector3(-0.03, 0.0, 0.0)   # looking down -Z
	cam.make_current()
	if not KratorSimCrowd.has_character_pieces():
		print("FAIL  no character pieces under res://data/characters")
		quit(1)
		return
	crowd = KratorSimCrowd.new()
	crowd.name = "StressCrowd"
	crowd.set("cloth_hero_dist", 0.0)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 4)
	var empty: Array[Dictionary] = []
	crowd.set("spawn_specs", empty)
	var args := OS.get_environment("CROWD_ARGS")
	if args != "":
		for kv: String in args.split(","):
			var k := kv.get_slice("=", 0)
			var v := kv.get_slice("=", 1)
			if k in crowd:
				crowd.set(k, str_to_var(v))
				print("crowd.%s = %s" % [k, v])
			else:
				print("WARN  the crowd has no `%s`" % k)
	world.add_child(crowd)
	print("crowd stress: levels %s, the field 4-%d m; renderer %s (%s)" % [str(levels), int(far_m), RenderingServer.get_video_adapter_name(),
		RenderingServer.get_video_adapter_vendor()])


## where figure i stands: in the camera's 70 degree view (a 60 degree wedge, so the edges are in frame), area-uniform
## between 4 m and the far edge; two in five walk a 3 m beat. Worked out once a figure (the test's own per-frame work is
## then a lerp for each walker and nothing for the rest, so the pool's cost is what is measured)
func _base(i: int) -> Array:
	var r := sqrt(lerpf(16.0, far_m * far_m, _h(i, 1)))
	var a := (_h(i, 2) - 0.5) * deg_to_rad(60.0)
	var yaw := TAU * _h(i, 3)
	return [Vector3(sin(a) * r, 0.0, -cos(a) * r), yaw, i % 5 < 2, Vector3(sin(yaw), 0.0, cos(yaw)), _h(i, 4)]


func _grow(n: int) -> void:
	var t0 := Time.get_ticks_msec()
	var specs: Array[Dictionary] = crowd.get("spawn_specs")
	for i in range(specs.size(), n):
		var tier: String = ["peasant", "town", "peasant", "aquifer_warden"][i % 4]
		specs.append({"id": "S_%03d" % i, "people": "dasri", "tier": tier, "body": "mpfb_female" if i % 3 == 1 else "mpfb_male",
			"seed": 4100 + 37 * i, "group": "stress", "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}})
	crowd.set("spawn_specs", specs)
	crowd.call("flush_spawns")
	_spawn_ms = Time.get_ticks_msec() - t0
	if float(crowd.get("far_mesh_dist")) > 0.0:
		var t1 := Time.get_ticks_msec()
		var made: int = crowd.call("build_far_meshes")
		print("  far meshes: %d built in %d ms" % [made, Time.get_ticks_msec() - t1])
	n_now = n
	_slots = {}
	var npcs: Array = crowd.get("npcs")
	for i in range(n):
		_slots[i] = "s%d" % i
		if i >= _bases.size():
			_bases.append(_base(i))
		var e: Dictionary = npcs[i]
		var q: Array = _bases[i]
		e["world_pos"] = q[0]
		e["yaw"] = q[1]
		e["moving"] = q[2]
		e["idle_clip"] = "idle"
		e["exact_y"] = true


func _step(dt: float, live: bool) -> void:
	var npcs: Array = crowd.get("npcs")
	for i in range(mini(n_now, npcs.size())):
		var q: Array = _bases[i]
		if not q[2]:
			continue
		var e: Dictionary = npcs[i]
		var ph := fposmod(_t / 6.0 + float(q[4]), 1.0)
		e["world_pos"] = (q[0] as Vector3) + (q[3] as Vector3) * ((1.0 - absf(ph * 2.0 - 1.0)) * 3.0 - 1.5)
		e["yaw"] = float(q[1]) + (PI if ph >= 0.5 else 0.0)
	if live:
		crowd.call("step_external_pool", dt, cam.global_position, _slots)


func _process(dt: float) -> bool:
	if crowd == null:
		return false
	var now := Time.get_ticks_usec()
	if li < 0 or f >= WARM + MEASURE:
		if li >= 0:
			_report()
			pass_i += 1
		if li < 0 or pass_i >= PASSES.size():
			pass_i = 0
			li += 1
			if li >= levels.size() or (not results.is_empty() and float(results[-1]["full"]["p50_ms"]) > 100.0):
				_finish()
				return true
			_grow(int(levels[li]))
		f = 0
		times = []
		draws = []
		prims = []
		step_us = []
		sun.shadow_enabled = PASSES[pass_i] != "no shadow"
		last_us = Time.get_ticks_usec()
		return false
	f += 1
	_t += dt
	var s0 := Time.get_ticks_usec()
	# the frozen pass still steps its first frames, so every figure is posed and visible before it stops
	_step(dt, PASSES[pass_i] != "no step" or f < 20)
	var s1 := Time.get_ticks_usec()
	if f > WARM:
		times.append(float(now - last_us) / 1000.0)
		step_us.append(float(s1 - s0) / 1000.0)
		draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prims.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	last_us = now
	return false


func _pct(a: Array, p: float) -> float:
	var s := a.duplicate()
	s.sort()
	return float(s[clampi(int(ceil(p * s.size())) - 1, 0, s.size() - 1)])


func _report() -> void:
	var r := {"p50_ms": _pct(times, 0.5), "p95_ms": _pct(times, 0.95), "draws": _pct(draws, 0.5), "prims": _pct(prims, 0.5), "step_ms": _pct(step_us, 0.5)}
	if pass_i == 0:
		var vis := 0
		for e_v: Variant in (crowd.get("npcs") as Array):
			var a := (e_v as Dictionary).get("actor") as Node3D
			if a != null and a.visible:
				vis += 1
		results.append({"n": n_now, "visible": vis, "spawn_ms": _spawn_ms, "mem_mb": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
			"vram_mb": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0})
	(results[-1] as Dictionary)[PASSES[pass_i]] = r
	if pass_i == 0 and OS.get_environment("CROWD_SHOT") != "":
		root.get_texture().get_image().save_png("%s-%d.png" % [OS.get_environment("CROWD_SHOT"), n_now])
	print("  N %4d  %-9s  p50 %6.2f ms  p95 %6.2f ms  (%5.1f fps)  draws %5d  prims %5.2f M  step %5.2f ms" % [n_now, PASSES[pass_i], r["p50_ms"], r["p95_ms"],
		1000.0 / maxf(float(r["p50_ms"]), 0.001), int(r["draws"]), float(r["prims"]) / 1.0e6, r["step_ms"]])


func _finish() -> void:
	var c60 := 0
	var c30 := 0
	for r_v: Variant in results:
		var r: Dictionary = r_v
		if float(r["full"]["p95_ms"]) < 16.7:
			c60 = maxi(c60, int(r["n"]))
		if float(r["full"]["p95_ms"]) < 33.3:
			c30 = maxi(c30, int(r["n"]))
	print("CEILING  60 fps (p95 < 16.7 ms): %d people on screen;  30 fps (p95 < 33.3 ms): %d" % [c60, c30])
	for r_v: Variant in results:
		var r: Dictionary = r_v
		print("  N %4d: %d drawn, spawned in %d ms, memory %.0f MB, video %.0f MB" % [int(r["n"]), int(r["visible"]), int(r["spawn_ms"]), float(r["mem_mb"]), float(r["vram_mb"])])
	var doc := JSON.stringify({"far_m": far_m, "args": OS.get_environment("CROWD_ARGS"), "ceiling_60": c60, "ceiling_30": c30, "levels": results}, "  ")
	var fa := FileAccess.open("user://crowd_stress.json", FileAccess.WRITE)
	if fa != null:
		fa.store_string(doc)
	var out := OS.get_environment("CROWD_OUT")
	if out != "":
		var fb := FileAccess.open(out, FileAccess.WRITE)
		if fb != null:
			fb.store_string(doc)
	quit(0)
