extends SceneTree
## Ruinsgate's headless test (settlements/ruinsgate/PLAN.md section 5; Eidolon's shape, godot/tests/eidolon_test.gd):
##   & <godot> --headless --path godot --script res://tests/ruinsgate_test.gd
## The data and the scene; the bench level and its cut and fill balanced; the ruin seated on the bench, its pit floor at the
## pit's level; the sever (the east half down, the west half standing); no wreck floating (every wreck's lowest points within
## 0.3 m of the ground or a heap); the rubble heaps; the lake, the cisterns, the overlook; the census 450 and every laid piece a
## kit piece; a walker from the highway onto the bench. Every check prints PASS or FAIL; any FAIL exits 1.

const REQUIRED_FILES := ["res://data/ruinsgate/ground.json", "res://data/ruinsgate/near.bin", "res://data/ruinsgate/mid.bin",
	"res://data/ruinsgate/ruinsgate-laid.json", "res://data/catch-bowl/arcologies/arckibuz.glb", "res://data/catch-bowl/height.png", "res://ruinsgate.tscn"]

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
	ok("Ruinsgate's data and scene are present", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://ruinsgate.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("scene ready in ", Time.get_ticks_msec() - t0, " ms")


func _laid() -> Dictionary:
	return (scene.get("town") as RefCounted).get("laid")


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_pieces()
		_check_ruin()
		_check_works()
	if frame == 5:
		# up the highway's last stretch onto the bench's east end, then west across it to the post
		var tr: Array = ((scene.get("ground") as RefCounted).get("meta") as Dictionary)["tracks"]["highway"]
		var pts: Array = []
		for i in range(mini(8, tr.size() - 1), -1, -1):
			pts.append(Vector2(float((tr[i] as Array)[0]), float((tr[i] as Array)[1])))
		pts.append(Vector2(360.0, -100.0))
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
	var b: Dictionary = gm["bench"]
	var worst := 0.0
	for p: Vector2 in [Vector2(-240, -220), Vector2(380, -220), Vector2(-240, 220), Vector2(380, 220), Vector2(340, 0), Vector2(-200, 0)]:
		worst = maxf(worst, absf(g.height_at(p.x, p.y) - D))
	ok("the bench is level on its datum (%.1f m; worst %.2f m off) and its cut (%d m3) and fill (%d m3) balance within 10 %%" % [D, worst, int(b["cut_m3"]), int(b["fill_m3"])],
		worst < 0.8 and absf(float(b["cut_m3"]) - float(b["fill_m3"])) <= 0.1 * maxf(float(b["cut_m3"]), float(b["fill_m3"])))
	ok("the cut face stands south of the bench and the fill falls north (%.0f m, %.0f m)" % [g.height_at(0.0, 300.0) - D, g.height_at(0.0, -300.0) - D],
		g.height_at(0.0, 300.0) > D + 20.0 and g.height_at(0.0, -300.0) < D - 10.0)
	var a: Dictionary = gm["arcology"]
	ok("the pit floor at the pit's level (%.2f m against %.2f)" % [g.height_at(0.0, 0.0), float(a["pit_y"])], absf(g.height_at(0.0, 0.0) - float(a["pit_y"])) < 0.3)
	var site: Vector2 = g.get("site_px")
	ok("the far land is read at Ruinsgate's pin (px %s)" % str(site), site == Vector2(970, 1186))


func _check_pieces() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	var laid := _laid()
	var want: int = (laid["lots"] as Array).size()
	ok("the kit pieces and tents load in under 120 s (%d ms)" % int(m.get("town_ms", -1)), bool(m.get("town_loaded", false)) and int(m.get("town_ms", 999999)) < 120000)
	ok("every laid piece is a kit piece, none a massing box (%d placed, %d boxes)" % [int(st.get("lots_placed", 0)), int(st.get("massing_lots", 0))],
		int(st.get("lots_placed", 0)) == want and int(st.get("massing_lots", 1)) == 0, "want %d" % want)
	ok("the three kits are loaded from Ruinsgate's own packs (%s)" % str(st.get("kit_dir", "")),
		st.has("ms_kit_iziz-vernacular") and st.has("ms_kit_talia") and st.has("ms_kit_tents") and str(st.get("kit_dir", "")).contains("ruinsgate"))
	var c: Dictionary = laid["census"]
	ok("the census is the tune's 450 (%s)" % JSON.stringify(c), int(c["total"]) == 450)
	ok("no English Label3D in the world (godot/CLAUDE.md rule 4)", _count_class(scene, "Label3D") == 0)


func _check_ruin() -> void:
	var st: Dictionary = scene.get("stats")
	var sv: RefCounted = scene.get("sever")
	var g: RefCounted = scene.get("ground")
	var a: Dictionary = (g.get("meta") as Dictionary)["arcology"]
	var ruin: Node3D = sv.get("ruin")
	ok("the ruin is seated with its rim on the bench (origin %.2f m against %.2f; %d meshes, the mesa hidden: %d)" % [ruin.global_position.y if ruin else 0.0, float(a["origin_y"]), int(st.get("sever_meshes", 0)), int(st.get("sever_mesa_hidden", 0))],
		ruin != null and absf(ruin.global_position.y - float(a["origin_y"])) < 0.01 and int(st.get("sever_mesa_hidden", 0)) == 1)
	var kept := int(st.get("sever_tris_kept", 0))
	var fell := int(st.get("sever_tris_fallen", 0))
	ok("the sever: %d triangles down, %d standing (the east half down, the west standing)" % [fell, kept], fell > 2000 and kept > fell)
	ok("the fallen: %d wrecks (%d triangles), %d rubble heaps (%.0f m3)" % [int(st.get("sever_wrecks", 0)), int(st.get("sever_wreck_tris", 0)), int(st.get("sever_heaps", 0)), float(st.get("sever_heap_m3", 0.0))],
		int(st.get("sever_wrecks", 0)) >= 4 and int(st.get("sever_heaps", 0)) >= 3)
	var fm: float = sv.call("float_max")
	ok("the wreckage is broken, not whole slabs: %d fragments, %d glass triangles shattered" % [int(st.get("sever_wrecks", 0)), int(st.get("sever_glass_shattered", 0))],
		int(st.get("sever_wrecks", 0)) >= 60)
	ok("the instanced parts are severed too: %d down, %d kept (%d glass shattered); %d long triangles broken to rubble" % [int(st.get("sever_instances_down", 0)),
		int(st.get("sever_instances_kept", 0)), int(st.get("sever_glass_shattered", 0)), int(st.get("sever_long_tris_shattered", 0))],
		DisplayServer.get_name() == "headless" or (int(st.get("sever_instances_down", 0)) > 0 and int(st.get("sever_instances_kept", 0)) > int(st.get("sever_instances_down", 0))),
		"headless: the dummy renderer keeps no MultiMesh data, so the instances are checked in the GPU shots' log")
	ok("no wreck floats: the worst lowest point is %.2f m over the ground or a heap" % fm, fm <= 0.3)
	ok("the pit's cliffs and the wrecks collide (%d boxes)" % int(st.get("sever_colliders", 0)), int(st.get("sever_colliders", 0)) >= 4 + int(st.get("sever_wrecks", 0)))


func _check_works() -> void:
	var st: Dictionary = scene.get("stats")
	var w: RefCounted = scene.get("works")
	var lake: MeshInstance3D = w.get("lake")
	var g: RefCounted = scene.get("ground")
	var L: Dictionary = (g.get("meta") as Dictionary)["lake"]
	ok("the rain lake fills the pit over its floor (%.2f m, the floor %.2f m)" % [lake.global_position.y if lake else 0.0, g.height_at(0.0, 0.0)],
		lake != null and absf(lake.global_position.y - float(L["y"])) < 0.01 and lake.global_position.y > g.height_at(0.0, 0.0) + 2.0
		and (lake.material_override == null and (lake.mesh.surface_get_material(0) as ShaderMaterial).shader.resource_path.ends_with("water_still.gdshader")))
	ok("the cisterns: %d covered tanks, %.0f m3" % [int(st.get("works_cisterns", 0)), float(st.get("works_cistern_m3", 0.0))],
		int(st.get("works_cisterns", 0)) == (_laid()["cisterns"] as Array).size() and float(st.get("works_cistern_m3", 0.0)) >= 4200.0)
	ok("the overlook megalith stands", int(st.get("works_megalith", 0)) == 1)


func _check_walker_settled() -> void:
	var w: CharacterBody3D = scene.get("walker")
	var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
	ok("the walker stands on the bench after the walk (on floor %s, %.2f m over it)" % [w.is_on_floor(), w.global_position.y - gy],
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
			ok("the walker comes up the highway onto the bench (%d frames)" % _walk_frames, true)
			return
		tgt = _walk_pts[_walk_i]
	if _walk_frames > 7600:
		_walk_done = true
		ok("the walker comes up the highway onto the bench", false, "stuck at %s by point %d" % [str(p), _walk_i])
		return
	var d := (tgt - p).normalized()
	scene.set("yaw", atan2(-d.x, -d.y))
	w.velocity = Vector3(d.x * 8.0, -2.0, d.y * 8.0)
	w.move_and_slide()


func _finish() -> void:
	print("ruinsgate_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
