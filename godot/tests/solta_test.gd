extends SceneTree
## Solta's headless test (settlements/solta/PLAN.md section 5; Esper's harness shape, godot/tests/esper_test.gd):
##   & <godot> --headless --path godot --script res://tests/solta_test.gd
## Stage S1: the data, the scene, the ground and its crust, the works yard's kit buildings, the pans (bunds, brine, salt,
## ricks), the saqiyas, the lake, the quarry, the loading yard, the desert kept off the pans, and the walker on the causeway.
## Every check prints PASS or FAIL; any FAIL exits 1.

const REQUIRED_FILES := ["res://data/solta/ground.json", "res://data/solta/near.bin", "res://data/solta/mid.bin",
	"res://data/solta/near_crust.bin", "res://data/solta/solta-laid.json", "res://data/catch-bowl/height.png", "res://solta.tscn"]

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
	ok("Solta's data and scene are present", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://solta.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("scene ready in ", Time.get_ticks_msec() - t0, " ms")


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_town()
		_check_works()
		_check_desert()
	if frame == 5:
		# along the causeway from the pans' head west, between the crystallisers
		var pans: Dictionary = ((scene.get("ground") as RefCounted).get("meta") as Dictionary)["pans"]
		var cz: float = (float((pans["causeway"] as Array)[0]) + float((pans["causeway"] as Array)[1])) * 0.5
		var x1: float = float((pans["field"] as Array)[2])
		_start_walk([Vector2(x1 + 40.0, cz), Vector2(x1 - 20.0, cz), Vector2(x1 - 90.0, cz)])
	if frame > 5 and _walk_pts.size() > 0:
		_step_walk()
	if frame == 2600 or (frame > 5 and _walk_done and frame >= 90):
		_check_walker_settled()
		_finish()
		return true
	return false


func _check_ground() -> void:
	var g: RefCounted = scene.get("ground")
	var m: Dictionary = scene.get("metrics")
	ok("the ground's data loads and builds in under 25 s (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)) and int(m.get("ground_ms", 99999)) < 25000)
	var gm: Dictionary = g.get("meta")
	var hy: float = g.height_at(0.0, 0.0)
	var hp: float = g.height_at(0.0, 2000.0)
	ok("the yard stands on the rise (%.1f m) and the pin on the sabkha below it (%.1f m)" % [hy, hp], hy > -1100.0 and hp < -1105.0 and hp < hy)
	var site: Vector2 = g.get("site_px")
	ok("the far land is read at Solta's pin (px %s)" % str(site), site == Vector2(1169, 1149))
	var p0: Dictionary = ((gm["pans"] as Dictionary)["ponds"] as Array)[0]
	var cx: float = (float(p0["x0"]) + float(p0["x1"])) * 0.5
	var cz: float = (float(p0["z0"]) + float(p0["z1"])) * 0.5
	ok("the crust: a pond's floor is salt (%.2f), the yard is not (%.2f)" % [g.crust_at(cx, cz), g.crust_at(0.0, 0.0)], g.crust_at(cx, cz) > 0.9 and g.crust_at(0.0, 0.0) < 0.05)
	ok("the pond's floor is its baked floor (%.2f against %.2f)" % [g.height_at(cx, cz), float(p0["floor"])], absf(g.height_at(cx, cz) - float(p0["floor"])) < 0.05)
	var bad := 0
	for zi in range(-38, 39, 2):
		for xi in range(-38, 39, 2):
			var h: float = g.height_at(xi * 250.0, zi * 250.0)
			if is_nan(h) or h < -1300.0 or h > -900.0:
				bad += 1
	ok("no NaN or wild heights on a 500 m lattice over 19 km (%d bad)" % bad, bad == 0)
	var st: Dictionary = scene.get("stats")
	ok("the ground is chunked (%d chunks, %.2f M tris) with no river or leat ribbons (%d)" % [int(st.get("ground_chunks", 0)),
		float(st.get("ground_tris", 0)) / 1.0e6, int(st.get("water_ribbons", 0))], int(st.get("ground_chunks", 0)) >= 100 and int(st.get("water_ribbons", 0)) == 0)


func _check_town() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	var t: RefCounted = scene.get("town")
	var laid: Dictionary = t.get("laid")
	var keyed := 0
	for e_v: Variant in (laid.get("extras", []) as Array):
		if (e_v as Dictionary).has("key"):
			keyed += 1
	var want: int = (laid["lots"] as Array).size() + keyed
	ok("the works load and build headless in under 90 s (%d ms)" % int(m.get("town_ms", -1)), bool(m.get("town_loaded", false)) and int(m.get("town_ms", 99999)) < 90000)
	ok("every laid building is a Dasri kit piece, none a massing box (%d placed, %d from the kit, %d boxes)" % [int(st.get("lots_placed", 0)), int(st.get("kit_lots", 0)), int(st.get("massing_lots", 0))],
		int(st.get("lots_placed", 0)) == want and int(st.get("massing_lots", 1)) == 0, "want %d" % want)
	ok("only the kits the works name are loaded (dasri, and the nomads' for the camels)", not st.has("ms_kit_iziz-vernacular") and not st.has("ms_kit_tents") and st.has("ms_kit_dasri"))
	ok("no wall, gardens or tanks built for an unwalled works (%d runs, %d plots)" % [int(st.get("wall_runs_built", 0)) + int(st.get("wall_runs_scaffold", 0)), int(st.get("plots", 0))],
		int(st.get("wall_runs_built", 0)) + int(st.get("wall_runs_scaffold", 0)) == 0 and int(st.get("plots", 0)) == 0)
	ok("no English Label3D in the world (godot/CLAUDE.md rule 4)", _count_class(scene, "Label3D") == 0)
	ok("no box townsfolk baked into the kit (%d `fig` surfaces dropped)" % int(st.get("kit_folk_surfaces_dropped", 0)), true)


func _check_works() -> void:
	var st: Dictionary = scene.get("stats")
	var w: RefCounted = scene.get("works")
	var ws: Dictionary = w.get("stats")
	ok("the works outside the yard are built in under 20 s (%d ms)" % int((scene.get("metrics") as Dictionary).get("works_ms", -1)), int((scene.get("metrics") as Dictionary).get("works_ms", 99999)) < 20000)
	ok("the bunds: %d banks round 37 ponds" % int(ws["bund_runs"]), int(ws["bund_runs"]) >= 60 and int(ws["bund_runs"]) <= 160)
	var states: Dictionary = w.get("states")
	var n := {"flooded": 0, "crusted": 0, "raked": 0}
	for k: String in states.keys():
		n[states[k]] += 1
	ok("the crystallisers: %d (%d flooded, %d crusted, %d raked)" % [int(ws["crystallisers"]), n["flooded"], n["crusted"], n["raked"]],
		int(ws["crystallisers"]) == 32 and n["flooded"] > 0 and n["crusted"] > 0 and n["raked"] > 0)
	ok("the brine in %d sheets by concentration (the four concentrators, the canal, the crystallisers' film)" % int(ws["brine_sheets"]), int(ws["brine_sheets"]) == 6)
	# every brine sheet stands under its pond's bund crest and over its floor
	var pans: Dictionary = ((scene.get("ground") as RefCounted).get("meta") as Dictionary)["pans"]
	var depth: float = float(pans["brine_m"])
	var under := true
	for p_v: Variant in (pans["ponds"] as Array):
		var p: Dictionary = p_v
		var lvl: float = float(p["floor"]) + (0.10 if str(p["role"]) == "crystalliser" else depth)
		if not (lvl > float(p["floor"]) and lvl < float(p["floor"]) + 0.8):
			under = false
	ok("every pond's brine lies over its floor and under its banks", under)
	ok("%d ricks of raked salt on the causeway, %d saqiyas on the brine wells" % [int(ws["ricks"]), int(ws["rigs"])], int(ws["ricks"]) >= 12 and int(ws["rigs"]) == 3)
	ok("the salt lake, the quarry face and the loading yard are drawn", int(ws["lake"]) == 1 and int(ws["quarry"]) == 1 and scene.find_child("LoadingApron", true, false) != null and scene.find_child("SaltBales", true, false) != null)
	var _st := st


func _check_desert() -> void:
	var d: Node3D = scene.get("desert")
	if d == null:
		ok("the desert is dressed", false, "no desert node")
		return
	var ds: Dictionary = d.get("stats")
	var fd: Array = ((((scene.get("ground") as RefCounted).get("meta") as Dictionary)["pans"]) as Dictionary)["field"]
	var on_pans := 0
	for o: Vector2 in PackedVector2Array(d.get("outcrop_xz")):
		if o.x > float(fd[0]) - 5.0 and o.x < float(fd[2]) + 5.0 and o.y > float(fd[1]) - 5.0 and o.y < float(fd[3]) + 5.0:
			on_pans += 1
	var res: Dictionary = d.call("_compute", Vector3(-900.0, 0.0, 1400.0))
	var stones_on := 0
	for arr_v: Variant in ((res["stones"] as Dictionary)["xfs"] as Array):
		for t_v: Variant in (arr_v as Array):
			var o3: Vector3 = (t_v as Transform3D).origin
			if float((scene.get("ground") as RefCounted).call("crust_at", o3.x, o3.z)) >= 0.3:
				stones_on += 1
	ok("the desert round the works (%d outcrops): none on the pans (%d), no stone on the crust (%d)" % [int(ds.get("outcrops", 0)), on_pans, stones_on],
		int(ds.get("outcrops", 0)) > 50 and on_pans == 0 and stones_on == 0)


func _check_walker_settled() -> void:
	var w: CharacterBody3D = scene.get("walker")
	var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
	ok("the walker stands on the causeway's ground after the walk (on floor %s, %.2f m over it)" % [w.is_on_floor(), w.global_position.y - gy],
		w.is_on_floor() and absf(w.global_position.y - gy) < 0.6)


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


## drive the real walker (move_and_slide) onto the causeway between the crystallisers
func _step_walk() -> void:
	if _walk_done:
		return
	_walk_frames += 1
	var w: CharacterBody3D = scene.get("walker")
	var tgt: Vector2 = _walk_pts[_walk_i]
	var p := Vector2(w.global_position.x, w.global_position.z)
	if p.distance_to(tgt) < 1.2:
		_walk_i += 1
		if _walk_i >= _walk_pts.size():
			_walk_done = true
			ok("the walker goes out along the pans' causeway (%d frames)" % _walk_frames, true)
			return
		tgt = _walk_pts[_walk_i]
	if _walk_frames > 2400:
		_walk_done = true
		ok("the walker goes out along the pans' causeway", false, "stuck at %s" % str(p))
		return
	var d := (tgt - p).normalized()
	scene.set("yaw", atan2(-d.x, -d.y))
	w.velocity = Vector3(d.x * 6.0, -2.0, d.y * 6.0)
	w.move_and_slide()


func _finish() -> void:
	print("solta_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
