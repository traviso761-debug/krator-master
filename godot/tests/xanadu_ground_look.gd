extends SceneTree
## THE NEAR GROUND'S LOOK (X1's owed look pass: the dark 1.5-2 m grid, the moire beyond it, sand-yellow where grass belongs).
## Shots of xanadu_open at a few near-ground stops, each under switches that isolate a cause: the scene as it is, shadows
## off, SSAO off, the ground shader's debug views (8: flat albedo on the mesh normal; 5: the detail normal; 4: the base
## layer's albedo alone). GPU only, on the RTX lane (never headless: godot/CLAUDE.md):
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --script res://tests/xanadu_ground_look.gd -- --out=<dir> [--modes=a,b] [--hour=12]
## XGL_DUMP=1 also writes the base layer's albedo and nr maps as bound to the material (dump-*.png in --out), to check what
## the GPU was given. The grid it found (2026-12-04): nr maps packed without WebP's exact mode (godot/tools/pack_ground_layers.py)

const SETTLE_MAX := 90000
const VIEW_FRAMES := 30

var scene: Node3D = null
var region: RefCounted = null
var out_dir := ""
var hours: Array = [12.0]
var modes: Array = ["as_is", "no_shadows", "no_ssao", "dbg8", "dbg5", "dbg4"]
var stops: Array = []
var job := -1
var wait := 0
var settling := false
var settle_t0 := 0
var settle_frames := 0
var drawn0 := 0
var fails := 0
var shots: Array = []


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.get_slice("=", 1)
		elif a.begins_with("--modes="):
			modes = Array(a.get_slice("=", 1).split(","))
		elif a.begins_with("--hour="):
			hours = []
			for h: String in a.get_slice("=", 1).split(","):
				hours.append(float(h))
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://../shots/xanadu-ground-look")
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _h(x: float, z: float) -> float:
	return float(region.call("height_at", x, z))


func _make_stops() -> void:
	var tw := {}
	for r_v: Variant in (scene.get("towns_table") as Array):
		var r: Dictionary = r_v
		tw[str(r["id"])] = Vector2(float(r["sx"]), float(r["sz"]))
	# the perf probe's forest_edge (GÄrá¸an from inland, eye 4.5 m) where the grid was seen; and a walker's eye (1.7 m)
	# on gentle ground south of Erehwon, looking along the slope
	var gd: Vector2 = tw.get("xl.garden", Vector2(-10000.0, -1980.0))
	stops.append(["garden", Vector3(gd.x, maxf(_h(gd.x, gd.y + 45.0), -520.0) + 4.5, gd.y + 45.0), Vector3(gd.x, maxf(_h(gd.x, gd.y - 20.0), -520.0) + 8.0, gd.y - 20.0)])
	var er: Vector2 = tw.get("s57bkv9741", Vector2.ZERO)
	var w := er + Vector2(600.0, 2600.0)
	stops.append(["walker", Vector3(w.x, _h(w.x, w.y) + 1.7, w.y), Vector3(w.x + 60.0, _h(w.x + 60.0, w.y - 40.0) + 1.0, w.y - 40.0)])
	# a high look over the valley floor (the colour at 200-2,000 m)
	var v := er + Vector2(-2500.0, 6000.0)
	stops.append(["valley", Vector3(v.x, _h(v.x, v.y) + 60.0, v.y), Vector3(v.x + 1500.0, _h(v.x + 1500.0, v.y - 1500.0), v.y - 1500.0)])


func _n_jobs() -> int:
	return stops.size() * hours.size() * modes.size()


func _process(_dt: float) -> bool:
	if scene == null:
		return false
	if region == null:
		region = scene.get("region")
		if region == null:
			return false
		_make_stops()
		if OS.get_environment("XGL_DUMP") != "":
			var mt: ShaderMaterial = region.get("mat_ground")
			for k: String in ["tex_base_albedo", "tex_base_nr", "tex_sand_nr"]:
				var tx: Variant = mt.get_shader_parameter(k)
				if tx is Texture2D:
					var im := (tx as Texture2D).get_image()
					print("dump %s %s fmt %d mips %s" % [k, im.get_size(), im.get_format(), im.has_mipmaps()])
					if im.is_compressed():
						im.decompress()
					im.clear_mipmaps()
					im.save_png(out_dir.path_join("dump-" + k + ".png"))
		scene.set("clock_rate", 0.0)
		_next()
		return false
	if settling:
		settle_frames += 1
		if (settle_frames > 5 and bool(region.call("is_settled"))) or Time.get_ticks_msec() - settle_t0 > SETTLE_MAX:
			settling = false
			wait = 0
			drawn0 = Engine.get_frames_drawn()
		return false
	wait += 1
	if wait < VIEW_FRAMES:
		return false
	_shoot()
	_next()
	if job >= _n_jobs():
		var f := FileAccess.open(out_dir.path_join("look.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify({"probe": "godot/tests/xanadu_ground_look.gd", "adapter": RenderingServer.get_video_adapter_name(), "shots": shots}, " "))
		f.close()
		print("xanadu_ground_look: %d shots, %d failed; %s" % [shots.size(), fails, out_dir])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _apply_mode(m: String) -> void:
	scene.set("_cli_no_shadows", m == "no_shadows")
	var sky: Object = scene.get("sky")
	var sun: Variant = sky.get("sun")
	if sun is DirectionalLight3D:
		(sun as DirectionalLight3D).shadow_enabled = m != "no_shadows"
	var env: Variant = sky.get("env")
	if env is Environment:
		(env as Environment).ssao_enabled = m != "no_ssao"
	var mat: ShaderMaterial = region.get("mat_ground")
	mat.set_shader_parameter("debug_mode", int(m.substr(3)) if m.begins_with("dbg") else 0)


func _next() -> void:
	job += 1
	if job >= _n_jobs():
		return
	var per_stop := hours.size() * modes.size()
	var st: Array = stops[job / per_stop]
	var hr: float = hours[(job % per_stop) / modes.size()]
	var m: String = modes[job % modes.size()]
	var eye: Vector3 = st[1]
	var at: Vector3 = st[2]
	if job % per_stop == 0:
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
	_apply_mode(m)
	wait = 0
	drawn0 = Engine.get_frames_drawn()


func _shoot() -> void:
	var per_stop := hours.size() * modes.size()
	var st: Array = stops[job / per_stop]
	var hr: float = hours[(job % per_stop) / modes.size()]
	var m: String = modes[job % modes.size()]
	var name := "%s-%02d%02d-%s" % [str(st[0]), int(hr), int(round(fmod(hr, 1.0) * 60.0)), m]
	var drawn := Engine.get_frames_drawn() - drawn0
	root.get_viewport().get_texture().get_image().save_png(out_dir.path_join(name + ".png"))
	var good := drawn >= VIEW_FRAMES - 3
	if not good:
		fails += 1
	shots.append({"shot": name + ".png", "frames_drawn": drawn, "pass": good})
	print("%s  %s  (%d of %d frames drawn)" % ["PASS" if good else "FAIL", name, drawn, VIEW_FRAMES])
