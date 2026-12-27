extends SceneTree
## WHAT THE HERO SLICE COSTS ON A GRAPHICS CARD: hero_walk.tscn whole, then without one part after another, in one run. It is step 0
## of krator/hero/PLAN.md. He walks (then runs) the same stretch of the path in every state, a sixtieth of a second a frame whatever
## the frame took, so a part's cost is its state's difference from the whole.
##   python tools/harness.py lock --desc "hero slice timing" --priority --lane rtx -- <godot> --path godot --resolution 1920x1080 --script res://tests/hero/hero_perf.gd
## Needs data/hero (git lfs pull --include="godot/data/hero/**"). The first start compresses the land's pictures: a minute or more.
## After "--": --frames=240 measured and --warm=60 left out in each state, --rounds=1 times over, --out=<dir> for hero_perf.json
## (../shots/hero-perf), --shots for a picture of each state, --view=walking|running|heaviest for one of the three; and hero_rim.gd's
## own switches (--tier=high, --hour=17.25, --aa=smaa).
## `card` is the engine's own measure of the picture; working out the cloth comes before it, and shows in `frame` alone.

const DT := 1.0 / 60.0
const STATES := [
	["whole", []], ["no shadows", ["shadow"]], ["no grass", ["grass"]], ["no rocks", ["rocks"]], ["no bushes", ["plants"]],
	["no wall", ["wall"]], ["no far land", ["far"]], ["no man", ["man"]], ["no grade", ["grade"]], ["half the pixels", ["half"]],
	["sky alone", ["land", "man", "shadow"]],
]
const VIEWS := [["walking", 178, 1.4], ["running", 150, 3.9], ["heaviest", 178, 0.0]]

var scene: Node3D
var out_dir := ""
var frames := 240
var warm := 60


func _arg(k: String, d: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--" + k + "="):
			return a.substr(k.length() + 3)
	return d


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		print("hero_perf: nothing is drawn without a window: run it without --headless")
		quit(1)
		return
	out_dir = _arg("out", ProjectSettings.globalize_path("res://../shots/hero-perf"))
	frames = maxi(1, int(_arg("frames", "240")))
	warm = maxi(3, int(_arg("warm", "60")))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	_run.call_deferred()


func _set_state(off: Array, on: bool) -> void:
	for k: String in off:
		match k:
			"shadow":
				(scene.light["sun"] as DirectionalLight3D).shadow_enabled = on
			"man":
				scene.walker.visible = on
				if scene.walker.dust != null:
					scene.walker.dust.visible = on
			"land":
				scene.ground.visible = on
			"grade":
				if scene.light.has("grade"):
					scene.light["grade"].enabled = on
			"half":
				root.scaling_3d_scale = 1.0 if on else sqrt(0.5)
			_:
				scene.ground.show_part(k, on)


func _step(v: Array, man: bool) -> void:
	if v[2] > 0.0:
		if man:
			scene.walker.stroll(DT, v[2])
		scene.walker.follow(DT)
	else:                                  # beside the path, looking along the lip: the most to draw of the views tried
		if man:
			scene.walker.stroll(DT, 0.0)
		scene.cam.fov = 50.0
		scene._view(scene._point([-13.6, "+2.0", 3.6]), scene._point([-15.2, "+1.45", -10.0]))


func _middle(a: Array[float], at := 0.5) -> float:
	var b := a.duplicate()
	b.sort()
	return b[clampi(int(b.size() * at), 0, b.size() - 1)]


func _measure(v: Array, st: Array) -> Dictionary:
	var vp := root.get_viewport_rid()
	var man := not (st[1] as Array).has("man")
	scene.walker.place(v[1], v[2])
	_set_state(st[1], false)
	var ft: Array[float] = []
	var gpu: Array[float] = []
	var cpu: Array[float] = []
	var script: Array[float] = []
	var was := 0
	for i in warm + frames:
		var t := Time.get_ticks_usec()
		_step(v, man)
		var mine := Time.get_ticks_usec() - t
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		if i >= warm:
			ft.append((now - was) * 0.001)
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
			cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu())
			script.append(mine * 0.001)
		was = now
	var o := {"view": v[0], "state": st[0], "frame": _middle(ft), "frame_95": _middle(ft, 0.95), "card": _middle(gpu), "engine": _middle(cpu), "script": _middle(script),
		"draws": RenderingServer.viewport_get_render_info(vp, 0, 2), "shadow_draws": RenderingServer.viewport_get_render_info(vp, 1, 2),
		"triangles": RenderingServer.viewport_get_render_info(vp, 0, 1), "shadow_triangles": RenderingServer.viewport_get_render_info(vp, 1, 1)}
	if OS.get_cmdline_user_args().has("--shots"):
		root.get_texture().get_image().save_png("%s/%s_%s.png" % [out_dir, str(v[0]).replace(" ", "-"), str(st[0]).replace(" ", "-")])
	_set_state(st[1], true)
	return o


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(out_dir)
	var t0 := Time.get_ticks_msec()
	scene = (load("res://hero_walk.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	if scene.walker == null or scene.ground == null:
		print("hero_perf: the slice did not build (git lfs pull --include=\"godot/data/hero/**\")")
		quit(1)
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	scene._batch = [{}]                    # the scene leaves him and the camera to this script
	var rep := {"card": RenderingServer.get_video_adapter_name(), "processor": OS.get_processor_name(), "engine": Engine.get_version_info()["string"],
		"size": [root.size.x, root.size.y], "tier": _arg("tier", "high"), "frames": frames, "ready_ms": Time.get_ticks_msec() - t0, "rows": []}
	print("%s, %s, Godot %s, %d x %d, ready in %d ms" % [rep["card"], rep["processor"], rep["engine"], root.size.x, root.size.y, rep["ready_ms"]])
	for i in int(_arg("settle", "100")):    # the sky's light is read again on its 90th frame
		_step(VIEWS[0], true)
		await process_frame
	for round_ in maxi(1, int(_arg("rounds", "1"))):
		for v: Array in VIEWS.filter(func(x: Array) -> bool: return _arg("view", x[0]) == x[0]):
			var whole := 0.0
			print("\n%s: milliseconds, the middle of %d frames\n%-16s %7s %7s %7s %7s %7s %7s  %s" % [v[0], frames, "", "frame", "95%", "card", "engine", "script", "saves", "draws + shadows', triangles + shadows'"])
			for st: Array in STATES:
				var r := await _measure(v, st)
				r["round"] = round_
				rep["rows"].append(r)
				if st[0] == "whole":
					whole = r["frame"]
				print("%-16s %7.2f %7.2f %7.2f %7.2f %7.2f %7s  %d + %d, %.2f M + %.2f M" % [st[0], r["frame"], r["frame_95"], r["card"], r["engine"], r["script"],
					"" if st[0] == "whole" else "%.2f" % (whole - float(r["frame"])), r["draws"], r["shadow_draws"], r["triangles"] * 1e-6, r["shadow_triangles"] * 1e-6])
	rep["video_mb"] = int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0)
	rep["nodes"] = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var f := FileAccess.open(out_dir + "/hero_perf.json", FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(rep, "\t"))
		f.close()
	print("\nvideo memory %d MB, %d nodes. Written to %s/hero_perf.json" % [rep["video_mb"], rep["nodes"], out_dir])
	quit()
