extends SceneTree
## The frame cost of the dressed street (xa_furnish.gd plan_streets: STREET_ROWS, the square's stalls and posts;
## XaStreetTimes' groups and the stalls' goods), asset-pack study job C. Run WINDOWED on the RTX lane (never --headless):
##   python tools/harness.py lock --priority --lane rtx --stall 15 -- <godot> --path godot --resolution 1600x900 --script res://tests/erewhon_street_perf.gd
## Views at eye level on the avenue (from the bazaar rows north to the square, at 10:30 and 21:00), each measured with the
## street's nodes shown and hidden in turn (ON, OFF, ON, OFF; 120 warm-up frames, then 300 measured with vsync off). The
## square's older ring (its well, shrine, benches) is in XaStreetProps and is hidden with the rest, so the cost is an upper
## bound. Prints p50 / p95 frame time and draw calls; writes user://erewhon_street_perf.json. Informational (no gate).

const WARM := 120
const MEASURE := 300
const VIEWS := [[Vector3(-6, 1.7, -14), Vector3(0, 1.2, 40), 10.5], [Vector3(-6, 1.7, -14), Vector3(0, 1.2, 40), 21.0]]
const ORDER := [true, false, true, false]

var scene: Node3D = null
var street: Array = []
var times_node: Node = null
var step := -1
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
	for n: Node in scene.find_children("*", "Node3D", true, false):
		var nm := str(n.name)
		if nm == "XaStreetProps" or nm.begins_with("XaStreet_") or nm.begins_with("XaStallGoods_"):
			street.append(n)
	times_node = _find(scene, "XaStreetTimes")
	var crowd: Node = scene.get("crowd")
	if crowd != null and crowd.has_method("flush_spawns"):
		crowd.call("flush_spawns")
	var host: Node = scene.get("host")
	if host != null:
		host.call("set_chrome", false)
	print("renderer %s; street nodes %d" % [RenderingServer.get_video_adapter_name(), street.size()])
	_next_view()


func _next_view() -> void:
	step += 1
	view_i = step
	view_frame = 0
	times = []
	draws = []
	if step >= ORDER.size() * VIEWS.size():
		_finish()
		return
	var V: Array = VIEWS[step / ORDER.size()]
	var on: bool = ORDER[step % ORDER.size()]
	var sky: Node = scene.get("sky")
	sky.set("hour", float(V[2]))
	sky.call("_update")
	if times_node != null:
		times_node.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
		if on:
			times_node.call("refresh")
	if not on:
		for n: Node3D in street:
			n.visible = false
	elif times_node == null:
		for n: Node3D in street:
			n.visible = true
	else:
		(scene.find_child("XaStreetProps", true, false) as Node3D).visible = true
	# the views' heights are over the drawn ground (Erewhon's lies far below 0)
	var e: Vector3 = V[0]
	var t: Vector3 = V[1]
	e.y += float(scene.call("height_at", e.x, e.z))
	t.y += float(scene.call("height_at", t.x, t.z))
	scene.set("walk_mode", false)
	scene.call("_look_from", e, t)


func _process(_dt: float) -> bool:
	if scene == null:
		return false
	if view_i < 0:
		frame += 1
		if frame == 3:
			_start()
		return false
	if step >= ORDER.size() * VIEWS.size():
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
	var on: bool = ORDER[step % ORDER.size()]
	var r := {"view": step / ORDER.size(), "street": on, "p50_ms": _pct(times, 0.5), "p95_ms": _pct(times, 0.95), "draws": _pct(draws, 0.5)}
	results.append(r)
	print("  view %d street %s: p50 %.2f ms, p95 %.2f ms, draw calls %d" % [r["view"], "ON " if on else "OFF", r["p50_ms"], r["p95_ms"], int(r["draws"])])


func _finish() -> void:
	var out := []
	for vi in range(VIEWS.size()):
		var on50 := 0.0
		var off50 := 0.0
		var on95 := 0.0
		var off95 := 0.0
		var dd := 0.0
		for r: Dictionary in results:
			if int(r["view"]) != vi:
				continue
			var sg := 0.5 if bool(r["street"]) else -0.5
			if bool(r["street"]):
				on50 += float(r["p50_ms"]) * 0.5
				on95 += float(r["p95_ms"]) * 0.5
			else:
				off50 += float(r["p50_ms"]) * 0.5
				off95 += float(r["p95_ms"]) * 0.5
			dd += float(r["draws"]) * sg
		print("view %d (%.1f h): the street costs p50 %+.2f ms (%.2f on, %.2f off), p95 %+.2f ms, draw calls %+d" % [vi,
			float(VIEWS[vi][2]), on50 - off50, on50, off50, on95 - off95, int(dd)])
		out.append({"view": vi, "p50_cost_ms": on50 - off50, "p95_cost_ms": on95 - off95, "draws": dd})
	var f := FileAccess.open("user://erewhon_street_perf.json", FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"runs": results, "cost": out}, "\t"))
	quit(0)
