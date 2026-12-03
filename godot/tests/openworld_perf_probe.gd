extends SceneTree
## A GPU performance probe of an open world (run windowed, on the GPU):
##   <godot> --path godot --script res://tests/openworld_perf_probe.gd -- --scene=res://ehighlands.tscn [--out=<json>]
##   <godot> --path godot --script res://tests/openworld_perf_probe.gd -- --scene=res://walk.tscn
## Load time to the first frame; then at each of the scene's spots (the start; for the Eastern Highlands also the open puna far
## from any town, a town, and the blocks from the air) after it settles: the mean and worst frame time over 240 frames, the draw
## calls, the triangles drawn, the objects in view, the video and static memory.

var scene: Node = null
var scene_path := "res://ehighlands.tscn"
var out_path := ""
var t0 := 0
var f := 0
var spot := -1
var spots: Array = []
var settle := 0
var samples: Array = []
var results: Array = []
var load_ms := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--scene="):
			scene_path = a.get_slice("=", 1)
		elif a.begins_with("--out="):
			out_path = a.get_slice("=", 1)
	t0 = Time.get_ticks_msec()
	scene = (load(scene_path) as PackedScene).instantiate()
	root.add_child(scene)


func _spots() -> Array:
	var out: Array = [{"name": "start", "eye": null}]
	if scene_path.contains("ehighlands"):
		var fp: Vector2 = scene.call("flat_near", 90000.0, -90000.0, 600.0)
		out.append({"name": "open puna 60 km from any town (walker height)", "eye": Vector3(fp.x, float(scene.call("height_at", fp.x, fp.y)) + 1.7, fp.y), "look": Vector3(fp.x + 400.0, 0.0, fp.y - 300.0)})
		var q: Dictionary = scene.call("_site_record", "qoripata")
		var qx: float = q["x"]
		var qz: float = q["z"]
		out.append({"name": "Qoripata's plaza edge (walker height)", "eye": Vector3(qx + 60.0, float(scene.call("height_at", qx + 60.0, qz + 40.0)) + 1.7, qz + 40.0), "look": Vector3(qx, 0.0, qz)})
		out.append({"name": "over the blocks from 300 m", "eye": Vector3(fp.x, float(scene.call("height_at", fp.x, fp.y)) + 300.0, fp.y), "look": Vector3(fp.x + 8000.0, 0.0, fp.y - 6000.0)})
	return out


func _place(S: Dictionary) -> void:
	var e: Variant = S.get("eye")
	if e == null:
		return
	var cam: Camera3D = scene.get("cam") if scene.get("cam") != null else root.get_viewport().get_camera_3d()
	if scene.get("walk_mode") != null:
		scene.set("walk_mode", false)
	var ev: Vector3 = e
	var lk: Vector3 = S["look"]
	lk.y = ev.y - 20.0
	if scene.has_method("_look_from"):
		scene.call("_look_from", ev, lk)
	else:
		cam.global_position = ev
		cam.look_at(lk)
	if scene.has_method("_settle_ground"):
		scene.call("_settle_ground", ev)


func _process(dt: float) -> bool:
	f += 1
	if f == 2:
		load_ms = Time.get_ticks_msec() - t0
		spots = _spots()
		spot = 0
		settle = 0
		samples = []
		_place(spots[0])
		return false
	if spot < 0:
		return false
	settle += 1
	if settle < 180:
		return false
	samples.append(dt * 1000.0)
	if samples.size() < 240:
		return false
	var mean := 0.0
	var worst := 0.0
	for s: float in samples:
		mean += s
		worst = maxf(worst, s)
	mean /= samples.size()
	var R := {"spot": spots[spot]["name"], "frame_ms_mean": snappedf(mean, 0.01), "frame_ms_worst": snappedf(worst, 0.01), "fps": snappedf(1000.0 / mean, 0.1),
		"draw_calls": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"tris": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		"objects": int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		"video_mb": snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 0.1),
		"static_mb": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1)}
	results.append(R)
	print("PERF %s: %.2f ms mean (%.1f fps), %.2f ms worst, %d draws, %d tris, %d objects, video %.0f MB, static %.0f MB" % [R["spot"], mean, R["fps"], worst,
		R["draw_calls"], R["tris"], R["objects"], R["video_mb"], R["static_mb"]])
	spot += 1
	if spot >= spots.size():
		print("PERF load to first frame: %d ms (%s)" % [load_ms, scene_path])
		if out_path != "":
			var fa := FileAccess.open(out_path, FileAccess.WRITE)
			fa.store_string(JSON.stringify({"scene": scene_path, "load_ms": load_ms, "spots": results}, " "))
			fa.close()
		quit(0)
		return true
	settle = 0
	samples = []
	_place(spots[spot])
	return false
