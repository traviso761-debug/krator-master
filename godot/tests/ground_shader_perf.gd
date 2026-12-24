extends SceneTree
## THE GROUND SHADER'S GPU COST (2026-12-15; godot/krator/GROUND-SHADER-PERF.md). The drawn Xanadu open world round Theodiga's
## dam, at the Terrain3D spike's two cameras (godot/krator/TERRAIN3D-SPIKE.md: dam, town), the ground alone (towns, dam, water,
## plants and sward hidden) and the whole scene. Each state swaps the ground material's shader or one of its uniforms and
## records the median GPU time over the measured frames, so a feature's cost is its state's difference from `base`.
##   python tools/harness.py lock --lane rtx -- <godot> --path <abs godot> --resolution 1600x900 --script res://tests/ground_shader_perf.gd '--' --drawn --out=<dir>
## --ablate: the features one by one (uniforms: climate_on, strata_k, rock_triplanar, perf_off bits, meadow_var, forest_far,
##   wet_mix; code: no texture() taps, a trivial value noise)
## --variant=<name>=<abs .gdshader>[;...]: other shader files to time (and shoot) against `base`, the shader as loaded
## --full: the whole scene too (for the look's before/after shots)
## --frames=<n> (240), --warm=<n> (60), --rounds=<n> (1: each state measured that many times, interleaved, for the noise)
## Figures in <out>/ground_shader_perf.json; shots <out>/<cam>_<state>.png.

var scene: Node3D = null
var region: RefCounted = null
var out_dir := ""
var frame := 0
var phase := "load"
var report := {}
var cams: Array = [
	["dam", Vector3(9273.387, -608.049, 2786.563), Vector3(8994.692, -700.900, 1818.715)],
	["town", Vector3(9584.581, -318.711, 2407.829), Vector3(8071.0, -530.0, 629.0)],
]
var centre := Vector2(8975.23, 1772.658)
var states: Array = []        # [cam index, bare, state name, kind, arg]
var qi := -1
var wait := 0
var gpu: Array = []
var ft: Array = []
var settle_t0 := 0
var hidden: Array = []
var base_shader: Shader = null
var base_vals := {}
var mg: ShaderMaterial = null
var frames := 240
var warm := 60
var _last_us := 0
var _settled_cam := -1

const HOUR := 10.0


func arg(k: String, d: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--" + k + "="):
			return a.substr(k.length() + 3)
	return d


func has(k: String) -> bool:
	return OS.get_cmdline_user_args().has("--" + k)


func _initialize() -> void:
	out_dir = arg("out", ProjectSettings.globalize_path("res://../shots/ground-shader-perf"))
	DirAccess.make_dir_recursive_absolute(out_dir)
	frames = int(arg("frames", "240"))
	warm = int(arg("warm", "60"))
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	report["adapter"] = RenderingServer.get_video_adapter_name()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if scene == null:
		return false
	if region == null:
		region = scene.get("region")
		return false
	if phase == "load":
		if frame < 5:
			return false
		scene.set("clock_rate", 0.0)
		scene.set("walk_mode", false)
		var host: Object = scene.get("host")
		if host != null:
			host.call("set_chrome", false)
		scene.call("jump_to", centre.x, centre.y, 150.0, false)
		mg = region.get("mat_ground")
		base_shader = mg.shader
		for u: Dictionary in base_shader.get_shader_uniform_list():
			var nm := str(u["name"])
			var v: Variant = mg.get_shader_parameter(nm)
			if v is float or v is int:
				base_vals[nm] = v
		report["uniforms"] = base_vals
		_plan()
		phase = "measure"
		_next()
		return false
	if phase == "measure":
		return _measure()
	return false


func _variant_code(kind: String) -> String:
	var c := base_shader.code
	match kind:
		"notex":
			c = c.replace("texture(tex_", "ntex(tex_").replace("void fragment() {", "vec4 ntex(sampler2D s, vec2 uv) { return vec4(0.5); }\nvoid fragment() {")
		"novn":
			c = c.replace("float vn(vec2 p) {", "float vn(vec2 p) {\n\treturn fract(p.x * 0.013 + p.y * 0.007);")
	return c


func _plan() -> void:
	var rounds := int(arg("rounds", "1"))
	var list: Array = [["base", "base", null]]
	if has("ablate"):
		for u: Array in [["climate_on", 0.0], ["strata_k", 0.0], ["rock_triplanar", 0.0], ["meadow_var", 0.0], ["forest_far", 0.0], ["wet_mix", 0.0]]:
			if base_vals.has(u[0]) and float(base_vals[u[0]]) != float(u[1]):
				list.append(["u_" + str(u[0]), "uniform", u])
		var po := int(base_vals.get("perf_off", 0))
		for b: int in [1, 2, 4, 8, 16, 31]:
			list.append(["perf_off_%d" % b, "uniform", ["perf_off", po | b]])
		for k: String in ["notex", "novn"]:
			list.append([k, "code", k])
	var vs := arg("variant", "")
	if vs != "":
		for part: String in vs.split(";", false):
			var nm := part.get_slice("=", 0)
			var path := part.substr(nm.length() + 1)
			list.append([nm, "file", path])
	for ci in cams.size():
		# the whole scene first: the world settles there with its plants shown (hidden ones never report settled)
		if has("full"):
			for e2: Array in list:
				if e2[1] != "uniform" and e2[1] != "code":
					states.append([ci, false, e2[0], e2[1], e2[2]])
		for r in rounds:
			for e: Array in list:
				states.append([ci, true, e[0], e[1], e[2]])


var _shaders := {}


func _shader_for(kind: String, a: Variant) -> Shader:
	var key := kind + ":" + str(a)
	if _shaders.has(key):
		return _shaders[key]
	var sh := Shader.new()
	if kind == "code":
		sh.code = _variant_code(str(a))
	else:
		sh.code = FileAccess.get_file_as_string(str(a))
	_shaders[key] = sh
	return sh


func _apply(st: Array) -> void:
	for nd: Node3D in hidden:
		nd.visible = true
	hidden.clear()
	mg.shader = base_shader
	for nm: String in base_vals:
		mg.set_shader_parameter(nm, base_vals[nm])
	match str(st[3]):
		"uniform":
			mg.set_shader_parameter(str(st[4][0]), st[4][1])
		"code", "file":
			var sh := _shader_for(str(st[3]), st[4])
			mg.shader = sh
			for nm2: String in base_vals:
				mg.set_shader_parameter(nm2, base_vals[nm2])
	if bool(st[1]):
		var anchor: Node3D = scene.get("anchor")
		for ch: Node in anchor.get_children():
			if ch is Node3D and ch.name != "TerrainRoot" and (ch as Node3D).visible:
				hidden.append(ch)
		var wr: Node3D = scene.get("world_root")
		for ch2: Node in wr.get_children():
			if ch2 is Node3D and ch2 != anchor and (ch2 as Node3D).visible:
				hidden.append(ch2)
		for nd2: Node3D in hidden:
			nd2.visible = false


func _next() -> void:
	qi += 1
	wait = 0
	gpu = []
	ft = []
	if qi >= states.size():
		_summary()
		var f := FileAccess.open(out_dir.path_join("ground_shader_perf.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify(report, "\t"))
		f.close()
		print("wrote ", out_dir.path_join("ground_shader_perf.json"))
		quit(0)
		return
	var st: Array = states[qi]
	var eye: Vector3 = cams[st[0]][1]
	var at: Vector3 = cams[st[0]][2]
	var o: Vector2 = region.get("origin")
	scene.call("_look_from", Vector3(eye.x - o.x, eye.y, eye.z - o.y), Vector3(at.x - o.x, at.y, at.z - o.y))
	var sky: Object = scene.get("sky")
	sky.set("hour", HOUR)
	sky.call("_update")
	_apply(st)
	_last_us = 0
	settle_t0 = Time.get_ticks_msec()


func _key(st: Array) -> String:
	return "%s_%s_%s" % [cams[st[0]][0], "bare" if bool(st[1]) else "full", st[2]]


func _measure() -> bool:
	wait += 1
	if wait < 6:
		return false
	# the world settles once per camera (a later state at the same camera only swaps the material or hides nodes; hidden
	# plants never report settled, so waiting on them again ran each state into the 120 s timeout)
	var cam_i: int = states[qi][0]
	if wait < 100000 and cam_i != _settled_cam and not ((bool(region.call("is_settled")) and _life_settled()) or Time.get_ticks_msec() - settle_t0 > 120000):
		return false
	if wait < 100000:
		if cam_i != _settled_cam:
			report["settle_ms_" + str(cams[cam_i][0])] = Time.get_ticks_msec() - settle_t0
		_settled_cam = cam_i
		wait = 100000
		return false
	var k := wait - 100000
	var dt := _dt_ms()
	if k < warm:
		return false
	gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
	ft.append(dt)
	if gpu.size() < frames:
		return false
	var g := gpu.duplicate()
	g.sort()
	var s := ft.duplicate()
	s.sort()
	var key := _key(states[qi])
	var rec := {"gpu_p50": snappedf(float(g[g.size() / 2]), 0.001), "gpu_p10": snappedf(float(g[g.size() / 10]), 0.001),
		"gpu_p90": snappedf(float(g[g.size() * 9 / 10]), 0.001), "fps_p50": snappedf(1000.0 / float(s[s.size() / 2]), 0.1),
		"prims": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		"draws": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)}
	if not report.has("runs"):
		report["runs"] = {}
	if not (report["runs"] as Dictionary).has(key):
		report["runs"][key] = []
	(report["runs"][key] as Array).append(rec)
	print(key, " ", rec)
	var png := out_dir.path_join(key + ".png")
	if not FileAccess.file_exists(png):
		var img: Image = root.get_viewport().get_texture().get_image()
		if img != null:
			img.save_png(png)
	_next()
	return false


## each state's GPU median over its rounds, and its difference from the same camera's base
func _summary() -> void:
	var runs: Dictionary = report.get("runs", {})
	var med := {}
	for key: String in runs:
		var v: Array = []
		for r: Dictionary in runs[key]:
			v.append(float(r["gpu_p50"]))
		v.sort()
		med[key] = snappedf(float(v[v.size() / 2]), 0.001)
	var diff := {}
	for key2: String in med:
		var parts := key2.split("_", true, 2)
		var bk := parts[0] + "_" + parts[1] + "_base"
		if med.has(bk):
			diff[key2] = snappedf(float(med[key2]) - float(med[bk]), 0.001)
	report["gpu_median"] = med
	report["gpu_vs_base"] = diff
	print("gpu_vs_base ", diff)


func _life_settled() -> bool:
	var fl: Object = scene.get("flora")
	if fl != null and bool(fl.call("stale")):
		return false
	var gr: Object = scene.get("grass")
	if gr != null and (int(gr.get("_task_id")) >= 0 or not (gr.get("_staged_res") as Dictionary).is_empty()):
		return false
	return true


func _dt_ms() -> float:
	var now := Time.get_ticks_usec()
	var d := float(now - _last_us) / 1000.0 if _last_us > 0 else 16.0
	_last_us = now
	return d
