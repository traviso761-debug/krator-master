extends SceneTree
## WHAT A FRAME COSTS, view by view, on the card this runs on: goes through the standard set (views.json) with the whole building up and its
## people walking, lets each view come to rest, then times it. The building was made on a machine without a GPU, so this is the one question about it
## that has never been answered (NOTES.md 2). Some five minutes, in a window:
##
##   python3 tools/harness.py lock --priority --lane rtx --desc "the Sanctum: frame times" -- godot --path godot --resolution 1920x1080
##       --script res://sanctum/tools/frame_time.gd -- --out=<file.md>
##
## `--views=05,12`: only these; `--settle=90`: frames before the clock starts; `--measure=1.5`: seconds of it; `--zones=...`: only these built.
## `--scene=res://black_ninth.gd` and `--views-file=res://black_ninth/views.json`: time another house on the same host (defaults: the Sanctum).
## With `--fx-off=sn_full` (or `sn_soft`, `sn_depth32`, `sn_shafts`: krator/fx/fx_switch.gd) it is the same building without that: run it twice, and
## the difference is what the thing costs. Writes one table, the dearest view first: median and 95th percentile on the card, the whole frame,
## draw calls for the picture and for shadows.

const Host := preload("res://sanctum.gd")
var host: Node3D = null
var views: Array = []
var rows: Array = []
var settle := 90
var measure := 1.5
var out := ""
var i := -1
var n := -30
var t0 := 0
var last := 0
var told := 0
# one list a clock. (Not in a dictionary: `(d["gpu"] as PackedFloat64Array).append(x)` appends to a copy, and the view never ends)
var gpu := PackedFloat64Array()
var cpu := PackedFloat64Array()
var frame := PackedFloat64Array()
var see := 0
var shade := 0


func _arg(k: String, d := "") -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--" + k + "="):
			return a.substr(k.length() + 3)
	return d


func _initialize() -> void:
	var vf := _arg("views-file", "res://sanctum/views.json")
	views = JSON.parse_string(FileAccess.get_file_as_string(vf))
	var want := _arg("views").split(",", false)
	if not want.is_empty():
		views = views.filter(func(v: Dictionary) -> bool: return want.has(str(v["name"]).get_slice("_", 0)))
	settle = int(_arg("settle", "90"))
	measure = float(_arg("measure", "1.5"))
	out = _arg("out")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var sc := _arg("scene", "")
	host = (load(sc) as Script).new() if sc != "" else Host.new()
	root.add_child(host)


func _next() -> void:
	i += 1
	if i >= views.size():
		_report()
		return
	var v: Dictionary = views[i]
	n = 0
	t0 = 0
	gpu.clear()
	cpu.clear()
	frame.clear()
	see = 0
	shade = 0
	host.set("walk_mode", false)
	if _arg("scene", "") != "" or v.has("zone") or v.has("hour") or v.has("do"):
		host.call("_on_batch_hook", v.merged({"rest": 0}, true))
	(host.get("cam") as Camera3D).fov = float(v.get("fov", 72.0))
	host.call("_look_from", Vector3(v["eye"][0], v["eye"][1], v["eye"][2]), Vector3(v["at"][0], v["at"][1], v["at"][2]))


func _process(_d: float) -> bool:
	n += 1
	if i < views.size() and Time.get_ticks_msec() - told > 20000:      # a slow machine says that it is alive (the harness ends a silent job)
		told = Time.get_ticks_msec()
		print("  %d s: view %d of %d, frame %d" % [told / 1000, maxi(i, 0) + 1, views.size(), n])
	if i < 0:
		if n >= 0:
			_next()
		return false
	if i >= views.size():
		return true
	if n < settle:
		return false
	var now := Time.get_ticks_usec()
	if t0 == 0:
		t0 = now
		last = now
		return false
	var vp := root.get_viewport_rid()
	gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
	cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp))
	frame.append((now - last) / 1000.0)
	see = maxi(see, RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME))
	shade = maxi(shade, RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME))
	last = now
	if now - t0 >= int(measure * 1e6) and gpu.size() >= 5:
		var r := {"name": views[i]["name"], "see": see, "shade": shade, "mem": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0}
		for q: Array in [["gpu", gpu], ["cpu", cpu], ["frame", frame]]:
			var a: PackedFloat64Array = q[1]
			a.sort()
			r[q[0]] = a[a.size() / 2]
			r[q[0] + "95"] = a[int((a.size() - 1) * 0.95)]
		rows.append(r)
		print("FRAME %-36s gpu %6.2f ms (95%%: %6.2f)  cpu %5.2f  frame %6.2f  draws %5d + %5d  vram %5.0f MB" % [r["name"], r["gpu"], r["gpu95"], r["cpu"], r["frame"], r["see"], r["shade"], r["mem"]])
		_next()
	return false


func _report() -> void:
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["gpu"]) > float(b["gpu"]))
	var off := _arg("fx-off", "nothing")
	var t := "%s, %s, %d x %d; left out: %s; %d of %d views over 16.7 ms on the card; %.0f MB in use\n\n" % [RenderingServer.get_video_adapter_name(), Engine.get_version_info()["string"], root.size.x, root.size.y,
		off, rows.filter(func(r: Dictionary) -> bool: return float(r["gpu"]) > 16.7).size(), rows.size(), 0.0 if rows.is_empty() else float(rows[0]["mem"])]
	t += "| View | Card, ms | 95% | Engine, ms | Frame, ms | Drawn | For shadows |\n|---|---:|---:|---:|---:|---:|---:|\n"
	for r: Dictionary in rows:
		t += "| %s | %.2f | %.2f | %.2f | %.2f | %d | %d |\n" % [r["name"], r["gpu"], r["gpu95"], r["cpu"], r["frame"], r["see"], r["shade"]]
	print(t)
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		if f == null:
			push_error("frame_time: cannot write " + out)
		else:
			f.store_string(t)
