extends SceneTree
## The frame cost of the composed teahouse's lamps (xa_furnish.gd COMPOSED, LAMPS; er_interiors' RoomLampPool), asset-pack
## study job B. Run WINDOWED on the RTX lane (never --headless; the numbers are the renderer's):
##   python tools/harness.py lock --priority --lane rtx --stall 15 -- <godot> --path godot --resolution 1600x900 --script res://tests/erewhon_teahouse_perf.gd
## One view, eye level in teahouse er.lot.45 at 21:00 looking from the door to the tea copper, measured with the room-lamp
## pool on and off in turn (ON, OFF, ON, OFF; 120 warm-up frames, then 300 measured with vsync off). Prints p50 / p95 frame
## time, draw calls and the pool's lit lights, and the difference; writes user://erewhon_teahouse_perf.json. Informational
## (no gate): XA_COMPOSED=0 in the environment measures the old room the same way (it has no pool: both rows read OFF).

const WARM := 120
const MEASURE := 300
const LOT := "er.lot.45"
const ORDER := [true, false, true, false]

var scene: Node3D = null
var pool: Node = null
var frame := 0
var view_i := -1
var view_frame := 0
var times: Array = []
var draws: Array = []
var last_us := 0
var results: Array = []
var eye := Vector3.ZERO
var at := Vector3.ZERO


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		print("FAIL  erewhon_teahouse_perf.gd must run windowed on the GPU (no --headless)")
		quit(1)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	scene = (load("res://erewhon.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _find(n: Node, nm: String) -> Node:
	if n.name == nm:
		return n
	for c in n.get_children():
		var f := _find(c, nm)
		if f != null:
			return f
	return null


func _start() -> void:
	pool = _find(scene, "RoomLampPool")
	var town: RefCounted = scene.get("town")
	var L: Dictionary = {}
	for L_v: Variant in (town.call("_plan_lots") as Array):
		if str((L_v as Dictionary).get("id", "")) == LOT:
			L = L_v
	var ry := float(L.get("ry", 0.0))
	var fy := float(L.get("y", 0.0)) + 0.5
	var w := func(u: float, v: float, h: float) -> Vector3:
		return Vector3(float(L["x"]) + u * cos(ry) + v * sin(ry), fy + h, float(L["z"]) - u * sin(ry) + v * cos(ry))
	eye = w.call(0.0, 5.0, 1.7)
	at = w.call(0.0, -5.0, 0.9)
	var crowd: Node = scene.get("crowd")
	if crowd != null and crowd.has_method("flush_spawns"):
		crowd.call("flush_spawns")
	var host: Node = scene.get("host")
	if host != null:
		host.call("set_chrome", false)
	var sky: Node = scene.get("sky")
	sky.set("hour", 21.0)
	sky.call("_update")
	print("renderer %s; pool %s, %d lamps" % [RenderingServer.get_video_adapter_name(), "found" if pool != null else "none",
		(pool.get("lamps") as Array).size() if pool != null else 0])
	_next_view()


func _next_view() -> void:
	view_i += 1
	view_frame = 0
	times = []
	draws = []
	if view_i >= ORDER.size():
		_finish()
		return
	var on: bool = ORDER[view_i]
	if pool != null:
		pool.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
		for c in pool.get_children():
			(c as Node3D).visible = false if not on else (c as Node3D).visible
		if on:
			pool.call("refresh")
	scene.set("walk_mode", false)
	scene.call("_look_from", eye, at)


func _process(_dt: float) -> bool:
	if scene == null:
		return false
	if view_i < 0:
		frame += 1
		if frame == 3:
			_start()
		return false
	if view_i >= ORDER.size():
		return false
	view_frame += 1
	var now := Time.get_ticks_usec()
	if view_frame > WARM:
		times.append(float(now - last_us) / 1000.0)
		draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	last_us = now
	if view_frame >= WARM + MEASURE:
		_report()
		_next_view()
	return false


func _pct(a: Array, p: float) -> float:
	var s := a.duplicate()
	s.sort()
	return float(s[clampi(int(ceil(p * s.size())) - 1, 0, s.size() - 1)])


func _report() -> void:
	var on: bool = ORDER[view_i]
	var lit := 0
	if pool != null and on:
		for c in pool.get_children():
			if (c as Node3D).visible:
				lit += 1
	var r := {"pool": on, "p50_ms": _pct(times, 0.5), "p95_ms": _pct(times, 0.95), "draws": _pct(draws, 0.5), "lit": lit}
	results.append(r)
	print("  pool %s: p50 %.2f ms, p95 %.2f ms, draw calls %d, lights lit %d" % ["ON " if on else "OFF", r["p50_ms"], r["p95_ms"], int(r["draws"]), lit])


func _finish() -> void:
	var on50 := 0.0
	var off50 := 0.0
	var on95 := 0.0
	var off95 := 0.0
	for r: Dictionary in results:
		if bool(r["pool"]):
			on50 += float(r["p50_ms"]) * 0.5
			on95 += float(r["p95_ms"]) * 0.5
		else:
			off50 += float(r["p50_ms"]) * 0.5
			off95 += float(r["p95_ms"]) * 0.5
	print("the room's lamps cost: p50 %+.2f ms (%.2f on, %.2f off), p95 %+.2f ms" % [on50 - off50, on50, off50, on95 - off95])
	var f := FileAccess.open("user://erewhon_teahouse_perf.json", FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"views": results, "p50_cost_ms": on50 - off50, "p95_cost_ms": on95 - off95}, "\t"))
	quit(0)
