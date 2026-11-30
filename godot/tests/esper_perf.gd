extends SceneTree
## Esper's performance gate (settlements/esper/PLAN.md section 8, stage E5). Run WINDOWED on the GPU (never --headless; the
## numbers are the renderer's), on the RTX lane so runs compare:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/esper_perf.gd
## For each view: 120 warm-up frames with the sim and the crowd live, then 300 frames measured with vsync off. Gates:
##   MeshInstance3D in the town and wall roots < 1,200 (static architecture; the door and lamp rigs counted apart)
##   the market at eye level, noon:   draw calls < 2,500, primitives < 6 M, frame time p95 < 16.7 ms
##   the town from above (the whole town and its gardens in frame), late afternoon:   frame time p95 < 16.7 ms
##   the market at night (lamps lit), informational: draw calls and p95 reported
## Prints PASS or FAIL per gate and writes the numbers to user://esper_perf.json; any FAIL exits 1.

const WARM := 120
const MEASURE := 300
## ESPER_PERF_DIAG=1 adds the market at noon three more times, each with one cost taken away (informational, no gate)
const DIAG_VIEWS := [
	{"name": "DIAG market noon, crowd hidden", "hour": 12.0, "walk": Vector2(4.0, 40.0), "yaw_deg": 10.0, "no_crowd": true},
	{"name": "DIAG market noon, sun shadows off", "hour": 12.0, "walk": Vector2(4.0, 40.0), "yaw_deg": 10.0, "no_shadows": true},
	{"name": "DIAG market noon, sim not ticked", "hour": 12.0, "walk": Vector2(4.0, 40.0), "yaw_deg": 10.0, "no_sim": true},
]
## ESPER_PERF_PRIMS=1: only the market at noon, each root hidden in turn (primitives are deterministic; 30 frames each)
const PRIM_PARTS := ["", "EsperWorld/TerrainRoot", "EsperWorld/TownRoot/Buildings", "EsperWorld/TownRoot", "EsperWorld/WallRoot",
	"EsperWorld/FloraRoot", "EsperWorld/WaterRoot", "EsperWorld/PeopleRoot", "EsperWorld/TownRoot/Buildings/Lights", "SHADOWS"]
var VIEWS: Array = [
	{"name": "market, eye level, noon", "hour": 12.0, "walk": Vector2(4.0, 40.0), "yaw_deg": 10.0, "gate_draws": 2500, "gate_prims": 6.0e6, "gate_p95_ms": 16.7},
	{"name": "the town from above, 16:00", "hour": 16.0, "eye": Vector3(380.0, 930.0, -460.0), "at": Vector3(0.0, 766.0, -20.0), "gate_p95_ms": 16.7},
	{"name": "market at night, 21:30", "hour": 21.5, "walk": Vector2(4.0, 40.0), "yaw_deg": 10.0, "gate_draws": 2500, "gate_p95_ms": 16.7},
	{"name": "market, noon, with the host's panels and map", "hour": 12.0, "walk": Vector2(4.0, 40.0), "yaw_deg": 10.0, "chrome": true, "gate_p95_ms": 16.7},
]

var scene: Node3D = null
var frame := 0
var view_i := -1
var view_frame := 0
var times: Array = []
var draws: Array = []
var prims: Array = []
var last_us := 0
var fails := 0
var results: Array = []


func ok(name: String, good: bool, detail: String = "") -> void:
	if not good:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		print("FAIL  esper_perf.gd must run windowed on the GPU (no --headless)")
		quit(1)
		return
	if OS.get_environment("ESPER_PERF_DIAG") == "1":
		VIEWS.append_array(DIAG_VIEWS)
	if OS.get_environment("ESPER_PERF_PRIMS") == "1":
		VIEWS = []
		for part: String in PRIM_PARTS:
			var ph: float = float(OS.get_environment("ESPER_PERF_HOUR")) if OS.get_environment("ESPER_PERF_HOUR") != "" else 12.0
			VIEWS.append({"name": "PRIMS without " + (part if part != "" else "nothing"), "hour": ph, "walk": Vector2(4.0, 40.0), "yaw_deg": 10.0,
				"hide": part, "no_shadows": part == "SHADOWS", "short": true})
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var t0 := Time.get_ticks_msec()
	scene = (load("res://esper.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	_t0 = t0


var _t0 := 0
var _sim_ref: Node = null


## the scene builds in its _ready, after _initialize: start once it has
func _start() -> void:
	_sim_ref = scene.get("sim")
	# the crowd built now, not spread over the measured frames (its first clips and poses are a one-time cost)
	var crowd: Node = scene.get("crowd")
	if crowd != null and crowd.has_method("flush_spawns"):
		crowd.call("flush_spawns")
	var host: Node = scene.get("host")
	if host != null:
		host.call("set_chrome", false)   # the gate measures the world; the host's panels are measured apart
	print("scene ready in %d ms; renderer %s (%s)" % [Time.get_ticks_msec() - _t0, RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor()])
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
	results.append({"gate": "mesh_instances", "value": mi, "rigs": rigs})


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
	if view_i >= VIEWS.size():
		_finish()
		return
	var v: Dictionary = VIEWS[view_i]
	var crowd: Node3D = scene.get("crowd")
	if crowd != null:
		crowd.visible = not bool(v.get("no_crowd", false))
	# the sim is ticked by esper.gd's _process through scene.sim: unset it to measure the frame without it
	scene.set("sim", null if bool(v.get("no_sim", false)) else _sim_ref)
	for part: String in PRIM_PARTS:
		if part != "" and part != "SHADOWS" and scene.get_node_or_null(part) != null:
			(scene.get_node(part) as Node3D).visible = str(v.get("hide", "")) != part
	var host_n: Node = scene.get("host")
	if host_n != null:
		host_n.call("set_chrome", bool(v.get("chrome", false)))
	# esper.gd sets the sun's shadows each frame (off after dark); its own flag turns them off for the diagnostic view
	scene.set("_cli_no_shadows", bool(v.get("no_shadows", false)))
	var sky: Node = scene.get("sky")
	sky.set("hour", float(v["hour"]))
	sky.call("_update")
	if v.has("walk"):
		scene.set("walk_mode", true)
		scene.call("_place_walker", (v["walk"] as Vector2).x, (v["walk"] as Vector2).y)
		scene.set("yaw", deg_to_rad(float(v["yaw_deg"])))
		scene.set("pitch", -0.04)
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
	var warm: int = WARM * 2 if view_i == 0 else WARM   # the first view also settles the crowd's first poses
	if bool(VIEWS[view_i].get("short", false)):
		warm = 60 if view_i == 0 else 10
	if view_frame > warm:
		times.append(float(now - last_us) / 1000.0)
		draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prims.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	last_us = now
	if view_frame >= warm + (30 if bool(VIEWS[view_i].get("short", false)) else MEASURE):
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
	var sim: Node = _sim_ref
	var sm: Dictionary = sim.get("metrics") if sim != null else {}
	var r := {"view": v["name"], "p50_ms": p50, "p95_ms": p95, "draws_median": d_med, "draws_max": d_max, "prims_median": pr_med,
		"rigged": sm.get("rigged", 0), "outdoor": sm.get("outdoor", 0), "fps_p50": 1000.0 / maxf(p50, 0.001)}
	results.append(r)
	print("  %s: p50 %.2f ms, p95 %.2f ms, draw calls %d (max %d), primitives %.2f M, %d people drawn of %d outdoors" % [v["name"], p50, p95, int(d_med), int(d_max),
		pr_med / 1.0e6, int(sm.get("rigged", 0)), int(sm.get("outdoor", 0))])
	var bands := [0, 0, 0, 0]
	var crowd: Node = scene.get("crowd")
	var cam: Camera3D = scene.get("cam")
	if crowd != null and cam != null:
		for e_v in (crowd.get("npcs") as Array):
			var e: Dictionary = e_v
			var a := e.get("actor") as Node3D
			if a == null or not a.visible:
				continue
			var d: float = a.global_position.distance_to(cam.global_position)
			bands[0 if d < 7.5 else (1 if d < 18.0 else (2 if d < 38.0 else 3))] += 1
	print("    drawn figures by distance: <7.5 m %d (full cloth), <18 m %d (near IK), <38 m %d, beyond %d" % bands)
	r["bands"] = bands
	print("    the sim's frame: minutes %.2f ms, embodiment %.2f ms (camels %.2f, the crowd's step %.2f)" % [float(sm.get("us_step", 0)) / 1000.0,
		float(sm.get("us_embody", 0)) / 1000.0, float(sm.get("us_camels", 0)) / 1000.0, float(sm.get("us_pool", 0)) / 1000.0])
	var mm: Dictionary = scene.get("metrics")
	print("    the host's frame: doors %.2f ms, lamps %.2f ms (a quarter-second tick, averaged); the process %.2f ms, physics %.2f ms" % [
		float(mm.get("us_doors", 0)) / 1000.0, float(mm.get("us_lights", 0)) / 1000.0,
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
	r["sim_ms"] = {"step": float(sm.get("us_step", 0)) / 1000.0, "embody": float(sm.get("us_embody", 0)) / 1000.0, "pool": float(sm.get("us_pool", 0)) / 1000.0}
	if v.has("gate_draws"):
		ok("%s: draw calls under %d (%d, max %d)" % [v["name"], int(v["gate_draws"]), int(d_med), int(d_max)], d_max < float(v["gate_draws"]))
	if v.has("gate_prims"):
		ok("%s: primitives under %.0f M (%.2f M)" % [v["name"], float(v["gate_prims"]) / 1.0e6, pr_med / 1.0e6], pr_med < float(v["gate_prims"]))
	if v.has("gate_p95_ms"):
		ok("%s: frame time p95 under %.1f ms (%.2f ms; p50 %.2f)" % [v["name"], float(v["gate_p95_ms"]), p95, p50], p95 < float(v["gate_p95_ms"]))


func _finish() -> void:
	var f := FileAccess.open("user://esper_perf.json", FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"renderer": RenderingServer.get_video_adapter_name(), "results": results}, "  "))
	print("esper_perf: %d gate(s) failed; numbers in %s" % [fails, ProjectSettings.globalize_path("user://esper_perf.json")])
	quit(1 if fails > 0 else 0)
