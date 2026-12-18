extends SceneTree
## The frame cost of the street lamps' map (krator/lamp_glow.gd, asset-pack study M3). Run WINDOWED on the RTX lane:
##   python tools/harness.py lock --priority --lane rtx --stall 15 -- <godot> --path godot --resolution 1600x900 --script res://tests/streets/lamp_glow_perf.gd
## Pher at 21:30 from its lower square and its harbour, the map's glow on and off in turn (ON, OFF, ON, OFF; 120 warm-up
## frames, 300 measured, vsync off). Off is lamp_on 0, so every surface still runs the include's first test. Prints
## p50 / p95 frame time and the difference. Informational (no gate).

const WARM := 120
const MEASURE := 300
const VIEWS := [[Vector3(-8, 1.7, -120), Vector3(42, 1.0, -150)], [Vector3(12, 1.7, -24), Vector3(-30, 1.0, -40)]]
const ORDER := [true, false, true, false]

var scene: Node3D = null
var glows: Array = []
var frame := 0
var step := -1
var view_frame := 0
var times: Array = []
var last_us := 0
var results: Array = []
var lamp_on := 0.0


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		print("FAIL  lamp_glow_perf.gd must run windowed on the GPU (no --headless)")
		quit(1)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	scene = (load("res://pher.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _start() -> void:
	glows = scene.find_children("*", "KLampGlow", true, false)
	var sky: Node = scene.get("sky")
	sky.set("hour", 21.5)
	sky.call("_update")
	var host: Node = scene.get("host")
	if host != null:
		host.call("set_chrome", false)
	lamp_on = KLampGlow.STRENGTH
	print("renderer %s; lamp maps %d" % [RenderingServer.get_video_adapter_name(), glows.size()])
	_next()


func _next() -> void:
	step += 1
	view_frame = 0
	times = []
	if step >= ORDER.size() * VIEWS.size():
		_finish()
		return
	var V: Array = VIEWS[step / ORDER.size()]
	var on: bool = ORDER[step % ORDER.size()]
	for g: Node in glows:
		g.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
		g.set("_night", -1.0)
	RenderingServer.global_shader_parameter_set("lamp_on", lamp_on if on else 0.0)
	var e: Vector3 = V[0]
	var t: Vector3 = V[1]
	e.y += float(scene.call("height_at", e.x, e.z))
	t.y += float(scene.call("height_at", t.x, t.z))
	scene.set("walk_mode", false)
	scene.call("_look_from", e, t)


func _process(_dt: float) -> bool:
	if scene == null:
		return false
	if step < 0:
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
	last_us = now
	if view_frame >= WARM + MEASURE:
		var s := times.duplicate()
		s.sort()
		var r := {"view": step / ORDER.size(), "on": ORDER[step % ORDER.size()], "p50": s[s.size() / 2], "p95": s[int(s.size() * 0.95)]}
		results.append(r)
		print("  view %d glow %s: p50 %.2f ms, p95 %.2f ms" % [r["view"], "ON " if r["on"] else "OFF", r["p50"], r["p95"]])
		_next()
	return false


func _finish() -> void:
	for vi in range(VIEWS.size()):
		var on := 0.0
		var off := 0.0
		for r: Dictionary in results:
			if int(r["view"]) == vi:
				if bool(r["on"]):
					on += float(r["p50"]) * 0.5
				else:
					off += float(r["p50"]) * 0.5
		print("view %d: the lamp map costs p50 %+.2f ms (%.2f on, %.2f off)" % [vi, on - off, on, off])
	quit(0)
