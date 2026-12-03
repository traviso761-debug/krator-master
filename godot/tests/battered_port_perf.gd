extends SceneTree
## Bè-tõ-pò's performance gate, with Esper's gates (godot/tests/esper_perf.gd). Run WINDOWED on the GPU (never --headless),
## on the RTX lane so runs compare:
##   $env:KRATOR_GL = "gpu"; python tools/harness.py lock --lane rtx '--' <godot> --path godot --resolution 1600x900 --script res://tests/battered_port_perf.gd
## For each view: 120 warm-up frames (240 for the first), then 300 frames measured with vsync off. Gates:
##   MeshInstance3D in the town and wall roots < 1,200 (static architecture; the door and lamp rigs counted apart)
##   the eye-level views (the stair head over the Kettle, the quay, the rim avenue): draw calls < 2,500, primitives < 6 M,
##   frame time p95 < 16.7 ms
##   the port from above: frame time p95 < 16.7 ms (draws and primitives reported)
##   the rim at night: draw calls < 2,500, p95 < 16.7 ms
## Prints PASS or FAIL per gate and writes the numbers to user://battered_port_perf.json; any FAIL exits 1.
## BP_PERF_PRIMS=1: the stair head's view with each root hidden in turn (primitives are deterministic; 30 frames each).
## BP_PERF_PROC=1: the stair head's view with each script's _process switched off in turn (the scripts' share of the frame).

const WARM := 120
const MEASURE := 300
const PRIM_PARTS := ["", "EsperWorld/TerrainRoot", "EsperWorld/TownRoot/Buildings", "EsperWorld/TownRoot", "EsperWorld/FloraRoot",
	"EsperWorld/WaterRoot", "EsperWorld/PeopleRoot", "SHADOWS"]
var VIEWS: Array = []

var scene: Node3D = null
var frame := 0
var view_i := -1
var view_frame := 0
var times: Array = []
var draws: Array = []
var prims: Array = []
var proc_ms: Array = []      # the frame's split: scripts' _process, physics, the renderer's CPU and the GPU (ms)
var phys_ms: Array = []
var rcpu_ms: Array = []
var gpu_ms: Array = []
var part_ms: Dictionary = {}  # the scene script's parts this frame (esper.gd metrics.last_us): part -> ms per frame
var last_us := 0
var fails := 0
var results: Array = []
var _t0 := 0
var _sim_ref: Node = null
var _proc_groups: Dictionary = {}   # BP_PERF_PROC: script path -> the processing nodes that run it


func ok(name: String, good: bool, detail: String = "") -> void:
	if not good:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		print("FAIL  battered_port_perf.gd must run windowed on the GPU (no --headless)")
		quit(1)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	_t0 = Time.get_ticks_msec()
	scene = (load("res://battered_port.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _make_views() -> void:
	var sh: Vector4 = scene.call("stair_head")
	var laid: Dictionary = (scene.get("town") as RefCounted).get("laid")
	var av := Vector2(sh.x, sh.z)
	var av_yaw := 0.0
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		if str(w.get("cls", "")) == "avenue":
			var p: Array = w["pts"]
			var a := Vector2(float(p[0][0]), float(p[0][1]))
			var b := Vector2(float(p[1][0]), float(p[1][1]))
			av = a
			av_yaw = rad_to_deg(atan2(-(b.x - a.x), -(b.y - a.y)))
			break
	var eye_gates := {"gate_draws": 2500, "gate_prims": 6.0e6, "gate_p95_ms": 16.7}
	VIEWS = [
		{"name": "the stair head over the Kettle, eye level, noon", "hour": 12.0, "walk": Vector2(sh.x, sh.z), "yaw_deg": sh.w},
		{"name": "the quay, eye level, noon", "hour": 12.0, "walk": Vector2(-20.0, -112.0), "yaw_deg": 90.0},
		{"name": "a rim avenue, eye level, 16:00", "hour": 16.0, "walk": av, "yaw_deg": av_yaw},
		{"name": "the port from above, 16:00", "hour": 16.0, "eye": Vector3(260.0, 260.0, 380.0), "at": Vector3(-80.0, 80.0, -300.0), "gate_p95_ms": 16.7},
		{"name": "the rim at night, 21:30", "hour": 21.5, "walk": Vector2(sh.x, sh.z), "yaw_deg": sh.w, "gate_draws": 2500, "gate_p95_ms": 16.7},
	]
	for i in range(3):
		(VIEWS[i] as Dictionary).merge(eye_gates)
	if OS.get_environment("BP_PERF_PROC") == "1":
		_proc_groups = {}
		_gather_proc(scene)
		_gather_proc(root.get_child(0) if root.get_child(0) != scene else scene)
		VIEWS = [{"name": "PROC all on", "hour": 12.0, "walk": Vector2(sh.x, sh.z), "yaw_deg": sh.w, "proc_short": true}]
		for k: String in _proc_groups:
			VIEWS.append({"name": "PROC without %s (%d nodes)" % [k, (_proc_groups[k] as Array).size()], "hour": 12.0,
				"walk": Vector2(sh.x, sh.z), "yaw_deg": sh.w, "proc_short": true, "proc_off": k})
	if OS.get_environment("BP_PERF_PRIMS") == "1":
		VIEWS = []
		for part: String in PRIM_PARTS:
			VIEWS.append({"name": "PRIMS without " + (part if part != "" else "nothing"), "hour": 12.0, "walk": Vector2(sh.x, sh.z), "yaw_deg": sh.w,
				"hide": part, "no_shadows": part == "SHADOWS", "short": true})


func _start() -> void:
	_sim_ref = scene.get("sim")
	var crowd: Node = scene.get("crowd")
	if crowd != null and crowd.has_method("flush_spawns"):
		crowd.call("flush_spawns")
	var host: Node = scene.get("host")
	if host != null:
		host.call("set_chrome", false)
	print("scene ready in %d ms; renderer %s (%s)" % [Time.get_ticks_msec() - _t0, RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor()])
	_make_views()
	_static_cap()
	_next_view()


func _static_cap() -> void:
	var rigs := 0
	for rn in ["EsperWorld/TownRoot/Buildings/Lights", "EsperWorld/TownRoot/Buildings/Doors"]:
		var n: Node = scene.get_node_or_null(rn)
		if n != null:
			rigs += _count(n, "MeshInstance3D")
	var mi: int = _count(scene.get_node("EsperWorld/TownRoot"), "MeshInstance3D") + _count(scene.get_node("EsperWorld/WallRoot"), "MeshInstance3D") - rigs
	ok("static MeshInstance3D in the town and wall roots under 1,200 (%d; rigs %d)" % [mi, rigs], mi < 1200)
	results.append({"gate": "mesh_instances", "value": mi, "rigs": rigs, "flora_nodes": _count(scene.get_node("EsperWorld/FloraRoot"), "GeometryInstance3D")})


func _gather_proc(n: Node) -> void:
	if n.is_processing() or n.is_physics_processing():
		var scr: Script = n.get_script()
		var k: String = scr.resource_path if scr != null and scr.resource_path != "" else n.get_class()
		if not _proc_groups.has(k):
			_proc_groups[k] = []
		(_proc_groups[k] as Array).append(n)
	for ch in n.get_children():
		_gather_proc(ch)


func _set_proc(k: String, on: bool) -> void:
	for n_v: Variant in (_proc_groups.get(k, []) as Array):
		var n: Node = n_v
		if is_instance_valid(n):
			n.set_process(on)
			n.set_physics_process(on)


func _count(n: Node, cls: String) -> int:
	var c := 1 if n.is_class(cls) else 0
	for ch in n.get_children():
		c += _count(ch, cls)
	return c


func _next_view() -> void:
	view_i += 1
	view_frame = 0
	times = []
	draws = []
	prims = []
	proc_ms = []
	phys_ms = []
	rcpu_ms = []
	gpu_ms = []
	part_ms = {}
	# (cleared so a view whose scene script is switched off, BP_PERF_PROC, counts no stale part timings)
	(scene.get("metrics") as Dictionary).erase("last_us")
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	if view_i >= VIEWS.size():
		_finish()
		return
	if view_i > 0 and (VIEWS[view_i - 1] as Dictionary).has("proc_off"):
		_set_proc(str(VIEWS[view_i - 1]["proc_off"]), true)
	var v: Dictionary = VIEWS[view_i]
	if v.has("proc_off"):
		_set_proc(str(v["proc_off"]), false)
	for part: String in PRIM_PARTS:
		if part != "" and part != "SHADOWS" and scene.get_node_or_null(part) != null:
			(scene.get_node(part) as Node3D).visible = str(v.get("hide", "")) != part
	scene.set("_cli_no_shadows", bool(v.get("no_shadows", false)))
	var sky: Node = scene.get("sky")
	sky.set("hour", float(v["hour"]))
	sky.call("_update")
	if v.has("walk"):
		scene.set("walk_mode", true)
		scene.call("_place_walker", (v["walk"] as Vector2).x, (v["walk"] as Vector2).y)
		scene.set("yaw", deg_to_rad(float(v["yaw_deg"])))
		scene.set("pitch", -0.06)
	else:
		scene.set("walk_mode", false)
		scene.call("_look_from", v["eye"], v["at"])


func _process(_dt: float) -> bool:
	if scene == null:
		return false
	if view_i < 0:
		frame += 1
		if frame == 3:
			_start()
		return false
	if view_i >= VIEWS.size():
		return false
	frame += 1
	view_frame += 1
	var now := Time.get_ticks_usec()
	var warm: int = WARM * 2 if view_i == 0 else WARM
	if bool(VIEWS[view_i].get("short", false)):
		warm = 60 if view_i == 0 else 10
	if bool(VIEWS[view_i].get("proc_short", false)):
		warm = 240 if view_i == 0 else 30
	if view_frame > warm:
		times.append(float(now - last_us) / 1000.0)
		draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prims.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		proc_ms.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		phys_ms.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
		rcpu_ms.append(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()) + RenderingServer.get_frame_setup_time_cpu())
		gpu_ms.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
		var last: Dictionary = (scene.get("metrics") as Dictionary).get("last_us", {})
		for k: String in last:
			(part_ms.get_or_add(k, []) as Array).append(float(last[k]) / 1000.0)
	last_us = now
	if view_frame >= warm + (30 if bool(VIEWS[view_i].get("short", false)) else (90 if bool(VIEWS[view_i].get("proc_short", false)) else MEASURE)):
		_report()
		_next_view()
	return false


func _pct(a: Array, p: float) -> float:
	var s := a.duplicate()
	s.sort()
	return float(s[clampi(int(ceil(p * s.size())) - 1, 0, s.size() - 1)])


func _report() -> void:
	var v: Dictionary = VIEWS[view_i]
	var p50 := _pct(times, 0.5)
	var p95 := _pct(times, 0.95)
	var d_med := _pct(draws, 0.5)
	var d_max := _pct(draws, 1.0)
	var pr_med := _pct(prims, 0.5)
	var r := {"view": v["name"], "p50_ms": p50, "p95_ms": p95, "draws_median": d_med, "draws_max": d_max, "prims_median": pr_med,
		"fps_p50": 1000.0 / maxf(p50, 0.001), "process_p50_ms": _pct(proc_ms, 0.5), "process_p95_ms": _pct(proc_ms, 0.95),
		"physics_p50_ms": _pct(phys_ms, 0.5), "render_cpu_p50_ms": _pct(rcpu_ms, 0.5), "gpu_p50_ms": _pct(gpu_ms, 0.5), "gpu_p95_ms": _pct(gpu_ms, 0.95)}
	results.append(r)
	print("  %s: p50 %.2f ms, p95 %.2f ms, draw calls %d (max %d), primitives %.2f M" % [v["name"], p50, p95, int(d_med), int(d_max), pr_med / 1.0e6])
	print("    split (p50): process %.2f ms (p95 %.2f), physics %.2f, render CPU %.2f, GPU %.2f (p95 %.2f)" % [r["process_p50_ms"],
		r["process_p95_ms"], r["physics_p50_ms"], r["render_cpu_p50_ms"], r["gpu_p50_ms"], r["gpu_p95_ms"]])
	var parts: Array = []
	for k: String in part_ms:
		var a: Array = part_ms[k]
		parts.append("%s %.2f/%.2f" % [k.trim_prefix("us_"), _pct(a, 0.5), _pct(a, 0.95)])
		r[k.trim_prefix("us_") + "_p50_ms"] = _pct(a, 0.5)
		r[k.trim_prefix("us_") + "_p95_ms"] = _pct(a, 0.95)
	if not parts.is_empty():
		print("    scene script (ms, p50/p95): " + ", ".join(parts))
	if v.has("gate_draws"):
		ok("%s: draw calls under %d (%d, max %d)" % [v["name"], int(v["gate_draws"]), int(d_med), int(d_max)], d_max < float(v["gate_draws"]))
	if v.has("gate_prims"):
		ok("%s: primitives under %.0f M (%.2f M)" % [v["name"], float(v["gate_prims"]) / 1.0e6, pr_med / 1.0e6], pr_med < float(v["gate_prims"]))
	if v.has("gate_p95_ms"):
		ok("%s: frame time p95 under %.1f ms (%.2f ms; p50 %.2f)" % [v["name"], float(v["gate_p95_ms"]), p95, p50], p95 < float(v["gate_p95_ms"]))


func _finish() -> void:
	var f := FileAccess.open("user://battered_port_perf.json", FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"renderer": RenderingServer.get_video_adapter_name(), "results": results}, "  "))
	print("battered_port_perf: %d gate(s) failed; numbers in %s" % [fails, ProjectSettings.globalize_path("user://battered_port_perf.json")])
	quit(1 if fails > 0 else 0)
