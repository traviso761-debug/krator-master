extends SceneTree
## The wired effects' cost where they land (krator/fx/README.md, "Wired in"): loads a scene as it runs for a player (its
## own arguments pass through), settles, measures, saves a frame, and counts what the switches put there. Run it twice per
## scene, as is and with --fx-off=all (krator/fx/fx_switch.gd), WINDOWED on the RTX lane:
##   python <harness> lock --priority --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/fx_wired_perf.gd
##     '--' --scene=res://solta.tscn [--settle=15] [--measure=8] [--fx-shot=/abs/a.png] [--fx-off=all] [the scene's own args]
## Prints one line: "fx-wired <scene> <on|off>: frames, frame ms p50/p90, gpu ms p50/p90, and the counts".

var scene := ""
var settle_s := 15.0
var measure_s := 8.0
var shot := ""
var _t0 := 0
var _phase := 0
var _ft: Array = []
var _gpu: Array = []
var peak := false         # --peak: the counts are the most seen, sampled every 15 frames while measuring (a swing lasts under a second)
var _peak := {}
var _n := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scene="):
			scene = a.trim_prefix("--scene=")
		elif a.begins_with("--settle="):
			settle_s = float(a.trim_prefix("--settle="))
		elif a.begins_with("--measure="):
			measure_s = float(a.trim_prefix("--measure="))
		elif a == "--peak":
			peak = true
		elif a.begins_with("--live-demo="):
			# the party yard's demo staged live (no picture, no quitting): its static, set before the yard loads
			var py: Variant = load("res://party_yard.gd")
			py.set("_live_next", a.trim_prefix("--live-demo="))
		elif a.begins_with("--fx-shot="):
			shot = a.trim_prefix("--fx-shot=")
	if scene == "":
		push_error("fx_wired_perf: --scene= is needed")
		quit(2)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	change_scene_to_file(scene)
	_t0 = Time.get_ticks_msec()


func _process(dt: float) -> bool:
	var now := Time.get_ticks_msec()
	if _phase == 0:
		if now - _t0 > settle_s * 1000.0:
			_phase = 1
			_t0 = now
		return false
	if _phase == 1:
		_ft.append(dt * 1000.0)
		_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
		_n += 1
		if peak and _n % 15 == 0:
			var c := _counts()
			for k in c:
				if c[k] is int:
					_peak[k] = maxi(int(_peak.get(k, 0)), int(c[k]))
		if now - _t0 > measure_s * 1000.0:
			_phase = 2
			_report()
			if shot != "":
				root.get_texture().get_image().save_png(shot)
			quit(0)
	return false


func _p(a: Array, q: float) -> float:
	a.sort()
	return 0.0 if a.is_empty() else float(a[clampi(int(a.size() * q), 0, a.size() - 1)])


## what the switches put in the scene: counted by class, group and name
func _counts() -> Dictionary:
	var c := {"town_fire": get_nodes_in_group("k_town_fire").size(), "fire_picks": 0, "haze": 0, "cover": 0, "lightning": 0,
		"status": 0, "crack": 0, "slash": 0, "aurora": false, "crust_overlay": 0}
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		var nm := String(n.name)
		if nm.begins_with("Fire_"):
			c["fire_picks"] += 1
		if n is KHeatHaze:
			c["haze"] += 1
		elif n is KWeatherCover:
			c["cover"] += 1
		elif n is KLightning:
			c["lightning"] += 1
		elif n is KGroundCrack:
			c["crack"] += 1
		if nm.begins_with("Status_"):
			c["status"] += 1
		if nm.to_lower().contains("slash"):
			c["slash"] += 1
		if "aurora" in n and n.get("aurora") is bool and bool(n.get("aurora")):
			c["aurora"] = true
		if n is MeshInstance3D:
			var m := (n as MeshInstance3D).material_override
			while m != null:
				if m is ShaderMaterial and (m as ShaderMaterial).shader == KGroundCrack.OVERLAY:
					c["crust_overlay"] += 1
				m = m.next_pass
		for ch in n.get_children():
			stack.append(ch)
	return c


func _report() -> void:
	var off := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fx-off="):
			off = true
	print("fx-wired %s %s: frames=%d frame ms p50=%.2f p90=%.2f gpu ms p50=%.2f p90=%.2f  %s" % [scene.get_file(), "off" if off else "on",
		_ft.size(), _p(_ft, 0.5), _p(_ft, 0.9), _p(_gpu, 0.5), _p(_gpu, 0.9), JSON.stringify(_counts()) + ("  peak " + JSON.stringify(_peak) if peak else "")])
