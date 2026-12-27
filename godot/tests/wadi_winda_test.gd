extends SceneTree
## W5's headless test (settlements/wadi-winda/PLAN.md section 4; Jabal's shape):
##   & <godot> --headless --path godot --script res://tests/wadi_winda_test.gd
## The data and the scene; the ground (the terrace on its datum over the river's flood, the leat falling, the river and the leat
## drawn); every lot a Dasri piece, none a massing box; census 400-500; the gardens planted; no Label3D; a walker from the
## caravan track's end into the village. Every check prints PASS or FAIL; any FAIL exits 1.

const REQUIRED_FILES := ["res://data/wadi-winda/ground.json", "res://data/wadi-winda/near.bin", "res://data/wadi-winda/mid.bin",
	"res://data/wadi-winda/wadi-winda-laid.json", "res://data/catch-bowl/height.png", "res://wadi_winda.tscn"]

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
	ok("W5's data and scene are present", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://wadi_winda.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("scene ready in ", Time.get_ticks_msec() - t0, " ms")


func _laid() -> Dictionary:
	return (scene.get("town") as RefCounted).get("laid")


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_town()
	if frame == 5:
		var tr: Array = ((scene.get("ground") as RefCounted).get("meta") as Dictionary)["tracks"]["pin"]
		var pts: Array = []
		for i in range(mini(4, tr.size() - 1), -1, -1):
			pts.append(Vector2(float((tr[i] as Array)[0]), float((tr[i] as Array)[1])))
		pts.append(Vector2(0.0, 0.0))
		_start_walk(pts)
	if frame > 5 and _walk_pts.size() > 0:
		_step_walk()
	if frame == 8000 or (frame > 5 and _walk_done and frame >= 90):
		_check_walker_settled()
		_finish()
		return true
	return false


func _check_ground() -> void:
	var g: RefCounted = scene.get("ground")
	var m: Dictionary = scene.get("metrics")
	ok("the ground's data loads and builds in under 25 s (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)) and int(m.get("ground_ms", 99999)) < 25000)
	var gm: Dictionary = g.get("meta")
	var D: float = float(gm["datum_m"])
	var riv: Array = (gm["streams_lines"] as Array)[0]["pts"]
	var lowest := INF
	for p_v: Variant in riv:
		var p: Array = p_v
		if absf(float(p[0])) < 1500.0 and absf(float(p[1])) < 1500.0:
			lowest = minf(lowest, float(p[2]))
	ok("the well-head's terrace (%.1f m) stands on its datum (%.1f) and over the river near it (%.1f m)" % [g.height_at(0.0, 0.0), D, lowest],
		absf(g.height_at(0.0, 0.0) - D) < 0.8 and D > lowest + float(gm["flood_m"]))
	var lp: Array = (gm["leat_line"] as Dictionary)["pts"]
	var falls := true
	for i in range(1, lp.size()):
		falls = falls and float((lp[i] as Array)[2]) < float((lp[i - 1] as Array)[2])
	ok("the leat falls every point (%d points)" % lp.size(), falls)
	var site: Vector2 = g.get("site_px")
	ok("the far land is read at the well-head's px (%s)" % str(site), site.distance_to(Vector2(1176.06, 1039.69)) < 0.01)


func _check_town() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	var laid := _laid()
	var want: int = (laid["lots"] as Array).size()
	ok("the village loads and builds in under 120 s (%d ms)" % int(m.get("town_ms", -1)), bool(m.get("town_loaded", false)) and int(m.get("town_ms", 999999)) < 120000)
	ok("every laid building is a Dasri piece, none a massing box (%d placed, %d boxes)" % [int(st.get("lots_placed", 0)), int(st.get("massing_lots", 0))],
		int(st.get("lots_placed", 0)) == want and int(st.get("massing_lots", 1)) == 0, "want %d" % want)
	ok("only the Dasri kit, from W5's own pack (%s)" % str(st.get("kit_dir", "")), st.has("ms_kit_dasri") and str(st.get("kit_dir", "")).contains("wadi-winda"))
	var c: Dictionary = laid["census"]
	ok("the census is 400-500 (%d)" % int(c["people"]), int(c["people"]) >= 400 and int(c["people"]) <= 500)
	ok("the gardens are planted (%d plots, %d palms)" % [int(st.get("plots", 0)), int(st.get("palms", 0))], int(st.get("plots", 0)) >= 20 and int(st.get("palms", 0)) > 200)
	ok("no English Label3D in the world (godot/CLAUDE.md rule 4)", _count_class(scene, "Label3D") == 0)


func _check_walker_settled() -> void:
	var w: CharacterBody3D = scene.get("walker")
	var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
	ok("the walker stands on the green after the walk (on floor %s, %.2f m over it)" % [w.is_on_floor(), w.global_position.y - gy],
		w.is_on_floor() and absf(w.global_position.y - gy) < 0.8)


func _count_class(n: Node, cls: String) -> int:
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
			ok("the walker comes in from the caravan track to the green (%d frames)" % _walk_frames, true)
			return
		tgt = _walk_pts[_walk_i]
	if _walk_frames > 7600:
		_walk_done = true
		ok("the walker comes in from the caravan track to the green", false, "stuck at %s by point %d" % [str(p), _walk_i])
		return
	var d := (tgt - p).normalized()
	scene.set("yaw", atan2(-d.x, -d.y))
	w.velocity = Vector3(d.x * 8.0, -2.0, d.y * 8.0)
	w.move_and_slide()


func _finish() -> void:
	print("wadi_winda_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
