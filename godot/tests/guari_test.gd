extends SceneTree
## Guari's headless test (biomes/ehighlands/PLAN-PLATEAU.md section 7, G1; Mantis's harness shape, godot/tests/mantis_test.gd):
##   & <godot> --headless --path godot --script res://tests/guari_test.gd
## Stage G1: the data, the scene, the ground (its grids, the plateau region's far land, the puna's texture set), the streams'
## bofedales, the puna's plants round the camera, no text in the world, and the real walker down the slope from the seat and
## onto a bofedal. Every check prints PASS or FAIL; any FAIL exits 1.

const REQUIRED_FILES := ["res://data/guari/ground.json", "res://data/guari/near.bin", "res://data/guari/mid.bin",
	"res://data/guari/near_wet.bin", "res://data/guari/mid_wet.bin", "res://data/ehighlands/height.png", "res://data/ehighlands/meta.json",
	"res://data/ground_layers/ehighlands/layers.json", "res://guari.tscn"]
const PUNA := ["savanna_grass", "shear_cushion", "bobby_sedge", "alpine_poppy"]

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
var _phase := 0
var _settle := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var missing: Array = []
	for f: String in REQUIRED_FILES:
		if not FileAccess.file_exists(f):
			missing.append(f)
	ok("Guari's data, the plateau region, the puna's texture set and the scene are present (python settlements/guari/tools/bake_ground.py; biomes/ehighlands/tools/export_region.py; godot/tools/pack_ground_layers.py --set ehighlands)",
		missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://guari.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("scene ready in ", Time.get_ticks_msec() - t0, " ms")


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_flora()
		_check_no_text()
		var pts: Array = []
		for k in range(0, 16):
			pts.append(Vector2(-20.0 * k, 6.0 * sin(k * 0.7)))
		_start_walk(pts)
	if frame > 3 and _phase == 0:
		_step_walk()
		if _walk_done:
			_check_walker_settled("300 m down the slope west of the seat")
			scene.call("_place_walker", 0.0, -760.0)
			_phase = 1
			_settle = 0
	elif _phase == 1:
		_settle += 1
		var w: CharacterBody3D = scene.get("walker")
		w.velocity = Vector3(0, -3.0, 0)
		w.move_and_slide()
		if _settle == 40:
			_check_walker_settled("on the bofedal north of the seat")
			_finish()
			return true
	if frame == 6000:
		ok("the test finishes", false, "timed out")
		_finish()
		return true
	return false


func _check_ground() -> void:
	var g: RefCounted = scene.get("ground")
	var m: Dictionary = scene.get("metrics")
	ok("the ground's data loads and builds in under 25 s (%d ms, %d chunks)" % [int(m.get("ground_ms", -1)), int((scene.get("stats") as Dictionary).get("ground_chunks", 0))],
		bool(m.get("ground_loaded", false)) and int(m.get("ground_ms", 99999)) < 25000)
	var site: Vector2 = g.get("site_px")
	ok("the frame is Guari's seat (px %s)" % str(site), site.distance_to(Vector2(1095, 911)) < 0.001)
	var seat: float = g.height_at(0.0, 0.0)
	ok("the seat stands on the plateau (%.1f m)" % seat, seat > 3400.0 and seat < 3600.0)
	ok("the far land is the plateau region's, named by ground.json (%s), not the catch-bowl's" % str(g.get("region_dir")),
		str(g.get("region_dir")) == "res://data/ehighlands/" and g.get("far_img") != null)
	var far0: float = g.far_at(0.0, 0.0)
	ok("the far land agrees with the bake at the seat (far %.0f m, near %.0f m)" % [far0, seat], absf(far0 - seat) < 120.0)
	# the rings meet: the mid grid against the near one inside the near ring, and the far land against the mid at its edge
	var worst := 0.0
	for k in range(-5, 6):
		var x := 2200.0
		var z := k * 400.0
		worst = maxf(worst, absf(g.call("_near_at", x, z) - g.call("_mid_at", x, z)))
	ok("the near and the mid grids agree inside the near ring (worst %.2f m)" % worst, worst < 0.8)
	var bad := 0
	for zi in range(-38, 39, 2):
		for xi in range(-38, 39, 2):
			var h: float = g.height_at(xi * 250.0, zi * 250.0)
			if is_nan(h) or h < 2800.0 or h > 3900.0:
				bad += 1
	ok("no NaN or wild heights on a 500 m lattice over 19 km (%d bad)" % bad, bad == 0)
	ok("the bofedal north of the seat is wet (%.2f); the seat is dry (%.2f); no salt crust (%.2f)" % [g.wet_at(0.0, -800.0), g.wet_at(0.0, 0.0), g.crust_at(0.0, -800.0)],
		g.wet_at(0.0, -800.0) > 0.6 and g.wet_at(0.0, 0.0) < 0.1 and g.crust_at(0.0, -800.0) < 0.01)
	var mat: ShaderMaterial = g.get("mat_ground")
	var base: Variant = mat.get_shader_parameter("tex_base_albedo")
	var rock: Variant = mat.get_shader_parameter("tex_rock_albedo")
	ok("the ground wears the puna's set (%s: base %s, rock %s, base tile %.2f m)" % [str(g.get("layers_dir")), str(base != null), str(rock != null), float(mat.get_shader_parameter("tex_base_tile"))],
		str(g.get("layers_dir")) == "res://data/ground_layers/ehighlands/" and base != null and rock != null and absf(float(mat.get_shader_parameter("tex_base_tile")) - 2.2) < 0.01)
	var wt: Variant = mat.get_shader_parameter("wet_tint")
	var wc: Variant = mat.get_shader_parameter("wet_color")
	ok("the wet field greens the bofedales (wet tint %s, drawn %.2f toward %s)" % [str(wt), float(mat.get_shader_parameter("wet_mix")), str(wc)],
		wt is Vector3 and (wt as Vector3).y > (wt as Vector3).x and wc is Vector3 and (wc as Vector3).y > (wc as Vector3).x and float(mat.get_shader_parameter("wet_mix")) > 0.5)


func _check_flora() -> void:
	var d: Node3D = scene.get("desert")
	ok("the puna's module is built", d != null and d.get_script() != null and str(d.get_script().resource_path).ends_with("gu_puna.gd"))
	if d == null:
		return
	var t0 := Time.get_ticks_msec()
	d.call("rebuild", Vector3(0.0, scene.call("height_at", 0.0, -640.0), -640.0))
	var st: Dictionary = d.get("stats")
	ok("the puna's plants round the camera: %d in %d ms (stones %d, outcrops %d)" % [int(st.get("scrub", 0)), Time.get_ticks_msec() - t0, int(st.get("stones", 0)), int(st.get("outcrops", 0))],
		int(st.get("scrub", 0)) > 8000 and int(st.get("outcrops", 0)) > 0)
	# every puna species drawn, and none of the desert's (no tamarisk, aloe, saltbush, broom or thorn on the plateau)
	var fl: Node3D = d.get("flora")
	var buckets: Dictionary = fl.get("_buckets")
	var have := {}
	var desert := 0
	for bid: String in buckets.keys():
		var mmi: MultiMeshInstance3D = buckets[bid]
		if mmi.multimesh.instance_count <= 0:
			continue
		for sp: String in PUNA:
			if bid.begins_with(sp + "_"):
				have[sp] = int(have.get(sp, 0)) + mmi.multimesh.instance_count
		for ds: String in ["tamarisk", "desert_aloe", "saltbush", "broom", "thorn_scrub", "shore_reed"]:
			if bid.begins_with(ds + "_"):
				desert += mmi.multimesh.instance_count
	ok("the puna's species are all drawn (%s) and no desert plant is (%d)" % [str(have), desert], have.size() == PUNA.size() and desert == 0)


func _check_no_text() -> void:
	var labels := _count_class(scene.get("world_root"), "Label3D")
	ok("no text stands in the world (%d Label3D under the world root)" % labels, labels == 0)


func _check_walker_settled(where: String, tol := 0.6) -> void:
	var w: CharacterBody3D = scene.get("walker")
	var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
	ok("the walker stands on the ground %s (on floor %s, %.2f m over it)" % [where, w.is_on_floor(), w.global_position.y - gy],
		w.is_on_floor() and absf(w.global_position.y - gy) < tol)


func _count_class(n: Node, cls: String) -> int:
	if n == null:
		return 0
	var c := 1 if n.is_class(cls) else 0
	for ch in n.get_children():
		c += _count_class(ch, cls)
	return c


var _walk_pts: Array = []
var _walk_i := 0
var _walk_done := false
var _walk_frames := 0


func _start_walk(pts: Array) -> void:
	_walk_pts = pts
	_walk_i = 1
	scene.call("_place_walker", (pts[0] as Vector2).x, (pts[0] as Vector2).y)


## drive the real walker (move_and_slide) west down the slope from the seat
func _step_walk() -> void:
	if _walk_done:
		return
	_walk_frames += 1
	var w: CharacterBody3D = scene.get("walker")
	var tgt: Vector2 = _walk_pts[_walk_i]
	var p := Vector2(w.global_position.x, w.global_position.z)
	if p.distance_to(tgt) < 1.5:
		_walk_i += 1
		if _walk_i >= _walk_pts.size():
			_walk_done = true
			ok("the walker goes %.0f m west down the puna from the seat (%d frames)" % [(_walk_pts[0] as Vector2).distance_to(p), _walk_frames], true)
			return
		tgt = _walk_pts[_walk_i]
	if _walk_frames > 4500:
		_walk_done = true
		ok("the walker goes west down the puna from the seat", false, "stuck at %s" % str(p))
		return
	var d := (tgt - p).normalized()
	scene.set("yaw", atan2(-d.x, -d.y))
	w.velocity = Vector3(d.x * 6.0, -2.0, d.y * 6.0)
	w.move_and_slide()


func _finish() -> void:
	print("guari_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
