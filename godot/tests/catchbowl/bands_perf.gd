extends SceneTree
## The region's performance gate with a band near the camera (openworld/catch-bowl/PLAN-BANDS.md, stage B4). Run WINDOWED on
## the GPU, on the RTX lane so runs compare (never --headless: the numbers are the renderer's):
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/catchbowl/bands_perf.gd
## The region host (catch_bowl.tscn) as it starts, the camera stood by the first band at four moments of its year, each
## followed by the same view with the bands taken away (the region's own cost at that place: the region host has no frame
## budget of its own yet, and on this machine its bare ground is over 16.7 ms). For each view: 240 warm-up frames (the
## region streams round the camera, the kits and the people load), 300 measured with vsync off. Gates, each band view:
##   the band's own cost (p50 over the same view without it) < 6 ms;  draw calls < 2,500
## and the frame time against 16.7 ms is reported for the band and for the bare ground, not gated.
## Prints PASS or FAIL per gate and writes user://bands_perf.json (and BANDS_PERF_OUT when given); any FAIL exits 1.
## BANDS_PERF_SHOT: a path stem; each view saved as <stem>-<n>.png.

const WARM := 240
const MEASURE := 300

var scene: Node3D = null
var B: Node3D = null
var views: Array = []
var vi := -1
var vf := 0
var frame := 0
var last_us := 0
var times: Array = []
var draws: Array = []
var prims: Array = []
var results: Array = []
var fails := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if not good:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		print("FAIL  bands_perf.gd must run windowed on the GPU (no --headless)")
		quit(1)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	scene = (load("res://catch_bowl.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _start() -> void:
	B = scene.get("bands")
	if B == null:
		print("FAIL  the region host made no bands")
		quit(1)
		return
	print("region ready; renderer %s (%s)" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor()])
	var b: Dictionary = (B.get("bands") as Array)[0]
	var strike: Dictionary = {}
	var march: Dictionary = {}
	for o_v: Variant in (b["ops"] as Array):
		var o: Dictionary = o_v
		if str(o["op"]) == "strike" and strike.is_empty():
			strike = o
		if str(o["op"]) == "march" and march.is_empty():
			march = o
	var noon := 30.0 * 1440.0 + 12.5 * 60.0
	var eve := 30.0 * 1440.0 + 17.0 * 60.0
	var smid := (float(strike["t0"]) + float(strike["t1"])) * 0.5
	var mmid := (float(march["t0"]) + float(march["t1"])) * 0.5
	for v: Dictionary in [
		{"name": "the summer camp at 12:30, eye level", "t": noon, "off": Vector2(52.0, 38.0), "agl": 1.7},
		{"name": "the camp at 17:00, the water party and the fuel gatherers out", "t": eve, "off": Vector2(52.0, 38.0), "agl": 1.7},
		{"name": "the strike half done, from 20 m up", "t": smid, "off": Vector2(60.0, 60.0), "agl": 20.0},
		{"name": "the caravan on the march, beside the files", "t": mmid, "off": Vector2(34.0, -30.0), "agl": 2.2}]:
		var with: Dictionary = v.duplicate()
		with["band"] = true
		views.append(with)
		var bare: Dictionary = v.duplicate()
		bare["band"] = false
		bare["name"] = str(v["name"]) + " (the ground without the bands)"
		views.append(bare)
	_next()


func _next() -> void:
	vi += 1
	vf = 0
	times = []
	draws = []
	prims = []
	if vi >= views.size():
		_finish()
		return
	var v: Dictionary = views[vi]
	var b: Dictionary = (B.get("bands") as Array)[0]
	var t: float = float(v["t"])
	B.set("forced_minute", t)
	B.visible = bool(v["band"])
	B.process_mode = Node.PROCESS_MODE_INHERIT if bool(v["band"]) else Node.PROCESS_MODE_DISABLED
	scene.set("minute", fposmod(t, 1440.0))
	var at: Vector2 = B.call("band_pos", b, t)
	var eye := at + (v["off"] as Vector2)
	var d := at - eye
	var agl: float = float(v["agl"])
	scene.call("_apply_batch_item", {"x": eye.x, "y": 0.0, "z": eye.y, "agl": agl, "yaw": rad_to_deg(atan2(d.x, -d.y)),
		"pitch": -rad_to_deg(atan2(agl - 1.4, d.length())), "out": ""})
	if bool(v["band"]):
		B.call("refresh")
		var crowd: Node = (B.get("people") as Node).get("crowd")
		if crowd != null:
			crowd.call("flush_spawns")
			if float(crowd.get("far_mesh_dist")) > 0.0:
				crowd.call("build_far_meshes")


func _process(_dt: float) -> bool:
	if scene == null:
		return false
	if vi < 0:
		frame += 1
		if frame == 6:
			_start()
		return false
	if vi >= views.size():
		return true
	vf += 1
	var now := Time.get_ticks_usec()
	if vf > WARM:
		times.append(float(now - last_us) / 1000.0)
		draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prims.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	last_us = now
	if vf >= WARM + MEASURE:
		_report()
		_next()
	return false


func _pct(a: Array, p: float) -> float:
	var s := a.duplicate()
	s.sort()
	return float(s[clampi(int(ceil(p * s.size())) - 1, 0, s.size() - 1)])


func _report() -> void:
	var v: Dictionary = views[vi]
	var ps: Dictionary = (B.get("people") as Node).get("stats")
	var r := {"view": v["name"], "band": v["band"], "p50_ms": _pct(times, 0.5), "p95_ms": _pct(times, 0.95), "draws": _pct(draws, 0.5),
		"prims": _pct(prims, 0.5), "actors": int(ps["actors"]) if bool(v["band"]) else 0, "rigged": int(ps["rigged"]) if bool(v["band"]) else 0}
	results.append(r)
	print("  %s: p50 %.2f ms, p95 %.2f ms, draw calls %d, primitives %.2f M, %d of the band's %d people at work drawn" % [v["name"], r["p50_ms"], r["p95_ms"],
		int(r["draws"]), float(r["prims"]) / 1.0e6, int(r["rigged"]), int(r["actors"])])
	if OS.get_environment("BANDS_PERF_SHOT") != "":
		root.get_texture().get_image().save_png("%s-%d.png" % [OS.get_environment("BANDS_PERF_SHOT"), vi])


func _finish() -> void:
	var worst := 0.0
	for i in range(0, results.size(), 2):
		var r: Dictionary = results[i]
		var base: Dictionary = results[i + 1]
		var own: float = float(r["p50_ms"]) - float(base["p50_ms"])
		worst = maxf(worst, own)
		r["band_cost_ms"] = own
		ok("%s: the band costs %.2f ms over the ground without it, under 6 ms" % [r["view"], own], own < 6.0)
		ok("%s: %d draw calls under 2,500 (%d without the band)" % [r["view"], int(r["draws"]), int(base["draws"])], int(r["draws"]) < 2500)
		print("INFO  %s: p95 %.2f ms with the band, %.2f ms without (16.7 ms is 60 fps)" % [r["view"], float(r["p95_ms"]), float(base["p95_ms"])])
	var doc := JSON.stringify({"views": results, "band_cost_ms": worst}, "  ")
	var fa := FileAccess.open("user://bands_perf.json", FileAccess.WRITE)
	if fa != null:
		fa.store_string(doc)
	var out := OS.get_environment("BANDS_PERF_OUT")
	if out != "":
		var fb := FileAccess.open(out, FileAccess.WRITE)
		if fb != null:
			fb.store_string(doc)
	print("bands_perf: %d failed" % fails)
	vi = views.size()
	quit(1 if fails > 0 else 0)
