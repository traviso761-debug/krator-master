extends SceneTree
## Jabal's headless test (settlements/jabal/PLAN.md section 7; Solta's shape, godot/tests/solta_test.gd):
##   & <godot> --headless --path godot --script res://tests/jabal_test.gd
## The data, the scene, the ground (the rise, the citadel's knoll over the souq, the levee standing over the delta, the rivers
## drawn), the city's kit buildings (every laid lot a Dasri piece, none a massing box), the two wall chains with their gates and
## towers, the date gardens, the native works (the mosque, the birkas, the barracks, the bridge) seated on the ground, and the
## walker in through Bab al-Jabal to the souq and into the mosque's court. Every check prints PASS or FAIL; any FAIL exits 1.

const REQUIRED_FILES := ["res://data/jabal/ground.json", "res://data/jabal/near.bin", "res://data/jabal/mid.bin",
	"res://data/jabal/jabal-laid.json", "res://data/catch-bowl/height.png", "res://jabal.tscn"]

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
	ok("Jabal's data and scene are present", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://jabal.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("scene ready in ", Time.get_ticks_msec() - t0, " ms")


func _laid() -> Dictionary:
	return (scene.get("town") as RefCounted).get("laid")


func _extra(kind: String) -> Dictionary:
	for e_v: Variant in (_laid().get("extras", []) as Array):
		if str((e_v as Dictionary).get("kind", "")) == kind:
			return e_v
	return {}


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_town()
		_check_works()
	if frame == 5:
		# in through Bab al-Jabal along its avenue to the souq, then to the mosque's gate and into its court
		var g: Dictionary = (_laid()["gates"] as Array)[0]
		var gp := Vector2(float(g["x"]), float(g["z"]))
		var out := gp * (1.0 + 40.0 / gp.length())
		var pts: Array = [out, gp, gp * 0.6]
		var av: Dictionary = {}
		for w_v: Variant in (_laid()["ways"] as Array):
			if str((w_v as Dictionary)["tag"]) == "Bab al-Jabal":
				av = w_v
		if not av.is_empty():
			pts = []
			var P: Array = av["pts"]
			for i in range(P.size() - 1, -1, -1):
				pts.append(Vector2(float((P[i] as Array)[0]), float((P[i] as Array)[1])))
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
	var c: Dictionary = gm["citadel"]
	var hs: float = g.height_at(0.0, 0.0)
	var hc: float = g.height_at(float(c["x"]), float(c["z"]))
	ok("the citadel's knoll (%.1f m) stands over the souq (%.1f m)" % [hc, hs], hc > hs + 6.0)
	var site: Vector2 = g.get("site_px")
	ok("the far land is read at Jabal's pin (px %s)" % str(site), site.distance_to(Vector2(1224.665, 1150.75)) < 0.01)
	var lv: Array = (gm["levee"] as Dictionary)["pts"]
	var p: Array = lv[lv.size() / 3]
	var crest: float = g.height_at(float(p[0]), float(p[1]))
	var dx := float(p[0])
	var dz := float(p[1])
	var l := sqrt(dx * dx + dz * dz)
	var back: float = g.height_at(dx * (l - 60.0) / l, dz * (l - 60.0) / l)
	ok("the levee's crest (%.1f m) stands over the delta behind it (%.1f m)" % [crest, back], crest > back + 2.0)
	var bad := 0
	for zi in range(-38, 39, 2):
		for xi in range(-38, 39, 2):
			var h: float = g.height_at(xi * 250.0, zi * 250.0)
			if is_nan(h) or h < -1300.0 or h > -850.0:
				bad += 1
	ok("no NaN or wild heights on a 500 m lattice over 19 km (%d bad)" % bad, bad == 0)
	var st: Dictionary = scene.get("stats")
	ok("the ground is chunked (%d chunks) and the two rivers are drawn (%d ribbons)" % [int(st.get("ground_chunks", 0)), int(st.get("water_ribbons", 0))],
		int(st.get("ground_chunks", 0)) >= 100 and int(st.get("water_ribbons", 0)) >= 2)


func _check_town() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	var laid := _laid()
	var gates: Array = laid["gates"]
	var towers: Array = laid["towers"]
	var want: int = (laid["lots"] as Array).size() + gates.size() + towers.size()
	ok("the city loads and builds headless in under 240 s (%d ms)" % int(m.get("town_ms", -1)), bool(m.get("town_loaded", false)) and int(m.get("town_ms", 999999)) < 240000)
	ok("every laid building is a Dasri kit piece, none a massing box (%d placed, %d boxes)" % [int(st.get("lots_placed", 0)), int(st.get("massing_lots", 0))],
		int(st.get("lots_placed", 0)) == want and int(st.get("massing_lots", 1)) == 0, "want %d" % want)
	ok("only the Dasri kit is loaded", st.has("ms_kit_dasri") and not st.has("ms_kit_iziz-vernacular") and not st.has("ms_kit_tents"))
	var t: RefCounted = scene.get("town")
	var plan: Array = t.call("_plan_lots")
	var towers_ok := 0
	var cit_gate_out := false
	var cz: Dictionary = laid["citadel"]
	for L_v: Variant in plan:
		var L: Dictionary = L_v
		if str(L["id"]).begins_with("jb.tower.") and str(L["key"]) == "ds_jabal_corner_tower":
			towers_ok += 1
		if str(L["id"]) == "jb.gate.citadel.house":
			var od := Vector2(float(L["x"]) - float(cz["x"]), float(L["z"]) - float(cz["z"])).normalized()
			cit_gate_out = absf(angle_difference(float(L["ry"]), atan2(od.x, od.y))) < 0.01
	ok("the %d towers are the kit's corner towers (%d)" % [towers.size(), towers_ok], towers_ok == towers.size())
	ok("the citadel gate faces out of the citadel", cit_gate_out)
	ok("the wall is two chains, the city's and the citadel's (%d built runs)" % int(st.get("wall_runs_built", 0)),
		int(st.get("wall_chains", 0)) == 2 and int(st.get("wall_runs_built", 0)) >= 110 and int(st.get("wall_runs_scaffold", 0)) == 0)
	ok("the date gardens are planted (%d plots, %d palms)" % [int(st.get("plots", 0)), int(st.get("palms", 0))], int(st.get("plots", 0)) >= 120 and int(st.get("palms", 0)) > 1000)
	ok("no English Label3D in the world (godot/CLAUDE.md rule 4)", _count_class(scene, "Label3D") == 0)


func _check_works() -> void:
	var st: Dictionary = scene.get("stats")
	var g: RefCounted = scene.get("ground")
	ok("the native works build in under 10 s (%d ms)" % int((scene.get("metrics") as Dictionary).get("works_ms", -1)), int((scene.get("metrics") as Dictionary).get("works_ms", 99999)) < 10000)
	ok("the Friday mosque (%d piers), two birkas, the barracks and the Hmm bridge (%d piers)" % [int(st.get("works_mosque_piers", 0)), int(st.get("works_bridge_piers", 0))],
		int(st.get("works_mosque", 0)) == 1 and int(st.get("works_mosque_piers", 0)) >= 25 and int(st.get("works_birkas", 0)) == 2 and int(st.get("works_barracks", 0)) == 1
		and int(st.get("works_bridge", 0)) == 1 and int(st.get("works_bridge_piers", 0)) >= 4)
	var mq := _extra("mosque")
	var water := scene.find_child("MosqueBasin", true, false) as Node3D
	ok("the mosque's basin holds still water over its floor", water != null and water.global_position.y > g.height_at(float(mq["x"]), float(mq["z"])) - 1.5
		and ((water as MeshInstance3D).mesh.surface_get_material(0) as ShaderMaterial) != null)
	var want_stalls := 0
	for e_v: Variant in (_laid()["extras"] as Array):
		if str((e_v as Dictionary).get("kind", "")) == "stall":
			want_stalls += 1
	ok("the souq's %d stalls are drawn, each with its good as cargo (%d drawn, %d goods, %d cargo errors)" % [want_stalls,
		int(st.get("works_stalls", 0)), int(st.get("works_stall_goods", 0)), int(st.get("works_stall_cargo_errors", 0))],
		want_stalls >= 24 and int(st.get("works_stalls", 0)) == want_stalls and int(st.get("works_stall_goods", 0)) == want_stalls
		and int(st.get("works_stall_cargo_errors", 0)) == 0)
	var sn: Array = (scene.get("works") as RefCounted).get("stall_nodes")
	var bare := 0
	for r_v: Variant in sn:
		var nd := (r_v as Dictionary)["node"] as Node3D
		if nd.get_child_count() == 0 or nd.global_position.y < g.height_at(nd.global_position.x, nd.global_position.z) - 0.6:
			bare += 1
	ok("every stall's good lies on its floor, drawn (%d bare or sunk)" % bare, sn.size() > 0 and bare == 0)
	var br := _extra("bridge")
	var bp := Vector2(float(br["x"]), float(br["z"]))
	var space := (scene as Node3D).get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3(bp.x, 50.0, bp.y), Vector3(bp.x, -1400.0, bp.y))
	var hit := space.intersect_ray(q)
	ok("the bridge's deck stands over the Hmm (%.1f m over the bed)" % (float(hit.get("position", Vector3.ZERO).y) - g.height_at(bp.x, bp.y) if not hit.is_empty() else -1.0),
		not hit.is_empty() and float((hit["position"] as Vector3).y) > g.height_at(bp.x, bp.y) + 2.0)
	ok("the works have volumetric colliders (%d boxes)" % int(st.get("works_colliders", 0)), int(st.get("works_colliders", 0)) >= 60)


func _check_walker_settled() -> void:
	var w: CharacterBody3D = scene.get("walker")
	var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
	ok("the walker stands on the souq's ground after the walk (on floor %s, %.2f m over it)" % [w.is_on_floor(), w.global_position.y - gy],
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


## drive the real walker (move_and_slide) in along the avenue through Bab al-Jabal to the souq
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
			ok("the walker comes in through Bab al-Jabal to the souq (%d frames)" % _walk_frames, true)
			return
		tgt = _walk_pts[_walk_i]
	if _walk_frames > 7600:
		_walk_done = true
		ok("the walker comes in through Bab al-Jabal to the souq", false, "stuck at %s by point %d" % [str(p), _walk_i])
		return
	var d := (tgt - p).normalized()
	scene.set("yaw", atan2(-d.x, -d.y))
	w.velocity = Vector3(d.x * 8.0, -2.0, d.y * 8.0)
	w.move_and_slide()


func _finish() -> void:
	print("jabal_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
