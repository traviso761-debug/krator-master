extends SceneTree
## The Xanadu sphere open: frame rate and shots at the `xanadu` route's four stops (tools/route_tracks/xanadu.json;
## settlements/xanadu/STACK-PLAN.md section 8) at its three hours (12:00, 16:20, 22:00). GPU only, on the RTX lane:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --script res://tests/xanadu_open_perf.gd -- --out=<dir>
## Never headless: frame times and looks from a headless run mean nothing (godot/CLAUDE.md). Vsync is off while it measures.
## X1 (the ground) has no towns mounted yet (02 mounts them from godot/data/xanadu-sphere/towns.json), so each stop's pose is
## taken from its site in the town table, not from a built block or view: city_block and door_transition at Erehwon's seat,
## water_ground on Phish-Mārkiṭ's shore looking east across the lake, forest_edge inland of Gārḍan. The gate is >= 50 fps
## (frame time p50) at every stop and hour; the 1% worst frame is reported beside it.

const GATE_FPS := 50.0
const WARM := 120
const MEASURE := 360

var scene: Node3D = null
var region: RefCounted = null
var out_dir := ""
var stops: Array = []
var hours := [12.0, 16.33, 22.0]
var job := -1
var wait := 0
var times: Array = []
var t_prev := 0
var results: Array = []
var fails := 0
var drawn0 := 0
var settling := false
var settle_frames := 0
var settle_t0 := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.get_slice("=", 1)
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://../shots/xanadu-open")
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _h(x: float, z: float) -> float:
	return float(region.call("height_at", x, z))


## the route's stops in the scene frame: [id, eye (scene), target (scene)]
func _make_stops() -> void:
	var tw := {}
	for r_v: Variant in (scene.get("towns_table") as Array):
		var r: Dictionary = r_v
		tw[str(r["id"])] = Vector2(float(r["sx"]), float(r["sz"]))
	# city_block: over Erehwon's seat, from the lake side up into the town
	var er: Vector2 = tw.get("s57bkv9741", Vector2.ZERO)
	stops.append(["city_block", Vector3(er.x, _h(er.x, er.y + 320.0) + 38.0, er.y + 320.0), Vector3(er.x, _h(er.x, er.y - 200.0) + 15.0, er.y - 200.0)])
	# water_ground: Phish-Mārkiṭ's shore (the first land walking west from its seat), east across the lake 1.5 km
	var fm: Vector2 = tw.get("xl.fish-market", Vector2(-49400.0, -20040.0))
	var shore := fm
	for k in range(0, 400):
		var p := fm + Vector2(-10.0 * k, 0.0)
		if _h(p.x, p.y) > -519.4 and _h(p.x + 30.0, p.y) < -520.5:
			shore = p
			break
	stops.append(["water_ground", Vector3(shore.x, maxf(_h(shore.x, shore.y), -520.0) + 3.2, shore.y), Vector3(shore.x + 1500.0, -519.5, shore.y)])
	# forest_edge: Gārḍan from inland (dz +45, at 4.5 m; target 20 m north at 8 m)
	var gd: Vector2 = tw.get("xl.garden", Vector2(-10000.0, -1980.0))
	stops.append(["forest_edge", Vector3(gd.x, maxf(_h(gd.x, gd.y + 45.0), -520.0) + 4.5, gd.y + 45.0), Vector3(gd.x, maxf(_h(gd.x, gd.y - 20.0), -520.0) + 8.0, gd.y - 20.0)])
	# door_transition: at Erehwon's citadel (the Vizier's block, citadel -424,-135), eye 1.7 m, 14 m short of the loggia
	var dv := er + Vector2(-424.0, -135.0)
	stops.append(["door_transition", Vector3(dv.x, _h(dv.x, dv.y + 16.5) + 1.7, dv.y + 16.5), Vector3(dv.x, _h(dv.x, dv.y + 2.5) + 2.4, dv.y + 2.5)])


func _process(_dt: float) -> bool:
	if scene == null:
		return false
	if region == null:
		region = scene.get("region")
		if region == null:
			return false
		_make_stops()
		scene.set("clock_rate", 0.0)
		job = -1
		_next()
		return false
	# the rings round the stop build over frames (never one long stall: the OS ghosts a window that stops answering)
	if settling:
		settle_frames += 1
		if (settle_frames > 5 and bool(region.call("is_settled"))) or Time.get_ticks_msec() - settle_t0 > 90000:
			settling = false
			print("  settled in %d ms" % (Time.get_ticks_msec() - settle_t0))
		return false
	wait += 1
	if wait <= WARM:
		t_prev = Time.get_ticks_usec()
		drawn0 = Engine.get_frames_drawn()
		return false
	var now := Time.get_ticks_usec()
	times.append(float(now - t_prev) / 1000.0)
	t_prev = now
	if times.size() < MEASURE:
		return false
	_finish_job()
	_next()
	if job >= stops.size() * hours.size():
		_report()
		quit(1 if fails > 0 else 0)
		return true
	return false


func _next() -> void:
	job += 1
	wait = 0
	times = []
	if job >= stops.size() * hours.size():
		return
	var st: Array = stops[job / hours.size()]
	var hr: float = hours[job % hours.size()]
	var eye: Vector3 = st[1]
	var at: Vector3 = st[2]
	scene.call("jump_to", eye.x, eye.z, eye.y - _h(eye.x, eye.z), false)
	settling = true
	settle_frames = 0
	settle_t0 = Time.get_ticks_msec()
	var o: Vector2 = region.get("origin")
	scene.set("walk_mode", false)
	scene.call("_look_from", Vector3(eye.x - o.x, eye.y, eye.z - o.y), Vector3(at.x - o.x, at.y, at.z - o.y))
	var sky: Object = scene.get("sky")
	sky.set("hour", hr)
	sky.call("_update")
	var host: Object = scene.get("host")
	if host != null:
		host.call("set_chrome", false)


func _finish_job() -> void:
	var st: Array = stops[job / hours.size()]
	var hr: float = hours[job % hours.size()]
	var s := times.duplicate()
	s.sort()
	var p50: float = s[s.size() / 2]
	var p99: float = s[int(s.size() * 0.99)]
	var fps := 1000.0 / p50
	var dc := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var name := "%s-%02d%02d" % [str(st[0]), int(hr), int(round(fmod(hr, 1.0) * 60.0))]
	var img: Image = root.get_viewport().get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	# a window that stops drawing (occluded, minimised) still ticks: its frame times and shots mean nothing
	var drawn := Engine.get_frames_drawn() - drawn0
	var good := fps >= GATE_FPS and drawn >= int(MEASURE * 0.95)
	if not good:
		fails += 1
	var rs: Dictionary = region.get("stats")
	results.append({"stop": st[0], "hour": hr, "fps_p50": snappedf(fps, 0.1), "ms_p50": snappedf(p50, 0.01), "ms_p99": snappedf(p99, 0.01),
		"draw_calls": dc, "primitives": prims, "chunks": int(rs.get("ground_chunks", 0)), "shot": name + ".png", "frames_drawn": drawn, "pass": good})
	print("%s  %-16s %5.2f h  %6.1f fps (p50 %.2f ms, 1%% worst %.2f ms)  %d draws, %d prims, %d of %d frames drawn" % ["PASS" if good else "FAIL", str(st[0]), hr, fps, p50, p99, dc, prims, drawn, MEASURE])


func _report() -> void:
	var doc := {"probe": "godot/tests/xanadu_open_perf.gd", "gate_fps": GATE_FPS, "adapter": RenderingServer.get_video_adapter_name(),
		"size": [root.get_viewport().get_visible_rect().size.x, root.get_viewport().get_visible_rect().size.y], "results": results}
	var f := FileAccess.open(out_dir.path_join("perf.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(doc, " "))
	f.close()
	print("xanadu_open_perf: %d of %d stops-and-hours at >= %.0f fps; %s" % [results.size() - fails, results.size(), GATE_FPS, out_dir.path_join("perf.json")])
