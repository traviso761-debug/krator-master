extends SceneTree
## Esper's headless test (settlements/esper/PLAN.md section 8; Skywatch's harness shape, godot/tests/skywatch_test.gd):
##   & <godot> --headless --path godot --script res://tests/esper_test.gd
## Stage E1: the data files, the scene, the ground (heights, seams, collision under the walker), the water. Later stages add
## the town, the sim and the raids to this file. Every check prints PASS or FAIL; any FAIL exits 1.

const REQUIRED_FILES := ["res://data/esper/ground.json", "res://data/esper/near.bin", "res://data/esper/mid.bin", "res://data/esper/near_wet.bin",
	"res://data/esper/esper-laid.json", "res://data/catch-bowl/height.png", "res://esper.tscn"]

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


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
	ok("Esper's data and scene are present", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://esper.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("scene ready in ", Time.get_ticks_msec() - t0, " ms")


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
	if frame == 90:
		_check_walker_settled()
		_finish()
		return true
	return false


func _check_ground() -> void:
	var g: RefCounted = scene.get("ground")
	var m: Dictionary = scene.get("metrics")
	ok("the ground's data loads and builds in under 15 s (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)) and int(m.get("ground_ms", 99999)) < 15000)
	var datum: float = float((g.get("meta") as Dictionary).get("datum_m", 0.0))
	var hp: float = g.height_at(0.0, 0.0)
	ok("the pin stands at its datum (%.1f m against %.1f)" % [hp, datum], absf(hp - datum) < 6.0)
	# no NaN or wild values anywhere on a 25 m lattice over the near and mid rings, and the seams between rings close
	var bad := 0
	var worst_seam := 0.0
	for zi in range(-256, 257, 8):
		for xi in range(-256, 257, 8):
			var x: float = xi * 25.0
			var z: float = zi * 25.0
			var h: float = g.height_at(x, z)
			if is_nan(h) or h < 300.0 or h > 2500.0:
				bad += 1
	for s in [-1.0, 1.0]:
		for t in range(-1150, 1151, 50):
			var e: float = 1200.0 * s - 6.0 * s
			var a: float = g.call("_near_at", e, float(t))
			var b: float = g.call("_mid_at", e, float(t))
			worst_seam = maxf(worst_seam, absf(a - b))
	ok("no NaN or wild heights on a 200 m lattice over 12.8 km (%d bad)" % bad, bad == 0)
	ok("the near and mid rings meet within the skirt's 8 m (worst %.2f m)" % worst_seam, worst_seam < 6.0)
	var st: Dictionary = scene.get("stats")
	ok("the ground is chunked and the water is drawn (%d chunks, %.2f M tris, %d ribbons)" % [int(st.get("ground_chunks", 0)),
		float(st.get("ground_tris", 0)) / 1.0e6, int(st.get("water_ribbons", 0))],
		int(st.get("ground_chunks", 0)) >= 100 and int(st.get("ground_chunks", 0)) <= 400 and int(st.get("water_ribbons", 0)) == 2)
	# the leat falls every metre and stands above the town at the tanks (gravity water, godot/CLAUDE.md rule 2)
	var leat: Array = g.get("leat")
	var rises := 0
	for i in range(leat.size() - 1):
		if float((leat[i + 1] as Array)[2]) > float((leat[i] as Array)[2]) + 1e-6:
			rises += 1
	ok("the leat falls the whole way (%d rises) and reaches the tanks above the pin (%.1f m)" % [rises, float((leat[-1] as Array)[2])],
		rises == 0 and float((leat[-1] as Array)[2]) > hp + 2.0)


func _check_walker_settled() -> void:
	var w: CharacterBody3D = scene.get("walker")
	var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
	ok("the walker stands on the ground after 90 frames (on floor %s, %.2f m over it)" % [w.is_on_floor(), w.global_position.y - gy],
		w.is_on_floor() and absf(w.global_position.y - gy) < 0.6)


func _finish() -> void:
	print("esper_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
