extends SceneTree
## Eidolon's headless test (settlements/eidolon/PLAN.md section 8; Jabal's shape, godot/tests/jabal_test.gd):
##   & <godot> --headless --path godot --script res://tests/eidolon_test.gd
## The data, the scene, the ground (the pad on the datum, the pit and the trench cut to their levels), the Citadel seated in
## its pit, every laid lot a kit piece (the town's, the curtain's, the faubourg's tents), none a massing box, only the four kits
## loaded, the garrison parked on the ground, and a walker in at the Godsgate and down the King's Trench beside the Citadel.
## Every check prints PASS or FAIL; any FAIL exits 1.

const REQUIRED_FILES := ["res://data/eidolon/ground.json", "res://data/eidolon/near.bin", "res://data/eidolon/mid.bin",
	"res://data/eidolon/eidolon-laid.json", "res://data/catch-bowl/arcologies/arckibuz.glb", "res://data/catch-bowl/height.png", "res://eidolon.tscn"]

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
	ok("Eidolon's data and scene are present", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://eidolon.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("scene ready in ", Time.get_ticks_msec() - t0, " ms")


func _laid() -> Dictionary:
	return (scene.get("town") as RefCounted).get("laid")


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_town()
		_check_citadel()
	if frame == 5:
		# in at the Godsgate from the road outside, up the trench's south ramp and along it beside the Citadel
		_start_walk([Vector2(154.0, 600.0), Vector2(154.0, 520.0), Vector2(154.0, 330.0), Vector2(154.0, 0.0), Vector2(154.0, -100.0)])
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
	var c: Dictionary = gm["citadel"]
	var tr: Dictionary = gm["trench"]
	var pad: float = g.height_at(-400.0, 300.0)
	var pit: float = g.height_at(0.0, 0.0)
	var tz: float = g.height_at(float(tr["x"]), 0.0)
	ok("the pad on the datum (%.1f m against %.1f), the pit floor at the kit's level (%.1f m against %.1f), the trench sunk (%.1f m)" % [pad, D, pit, float(c["pit_y"]), tz],
		absf(pad - D) < 1.5 and absf(pit - (float(c["pit_y"]) - 0.15)) < 0.3 and absf(tz - float(tr["floor_y"])) < 0.6)
	var site: Vector2 = g.get("site_px")
	ok("the far land is read at Eidolon's pin (px %s)" % str(site), site == Vector2(1016, 1058))
	var bad := 0
	for zi in range(-38, 39, 2):
		for xi in range(-38, 39, 2):
			var h: float = g.height_at(xi * 250.0, zi * 250.0)
			if is_nan(h) or h < 1900.0 or h > 2400.0:
				bad += 1
	ok("no NaN or wild heights on a 500 m lattice over 19 km (%d bad)" % bad, bad == 0)


func _check_town() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	var laid := _laid()
	var want: int = (laid["lots"] as Array).size()
	ok("the town loads and builds headless in under 240 s (%d ms)" % int(m.get("town_ms", -1)), bool(m.get("town_loaded", false)) and int(m.get("town_ms", 999999)) < 240000)
	ok("every laid lot is a kit piece, none a massing box (%d placed, %d boxes)" % [int(st.get("lots_placed", 0)), int(st.get("massing_lots", 0))],
		int(st.get("lots_placed", 0)) == want and int(st.get("massing_lots", 1)) == 0, "want %d" % want)
	ok("the four kits are loaded from Eidolon's own packs, and no Dasri (%s)" % str(st.get("kit_dir", "")),
		st.has("ms_kit_iziz-vernacular") and st.has("ms_kit_talia") and st.has("ms_kit_pylon") and st.has("ms_kit_tents") and not st.has("ms_kit_dasri")
		and str(st.get("kit_dir", "")).contains("eidolon"))
	ok("no Esper wall, gate-houses or gardens (%d runs, %d gate-houses, %d plots)" % [int(st.get("wall_runs_built", 0)), int(st.get("gate_houses", 0)), int(st.get("plots", 0))],
		int(st.get("wall_runs_built", 0)) == 0 and int(st.get("gate_houses", 0)) == 0 and int(st.get("plots", 0)) == 0)
	ok("no English Label3D in the world (godot/CLAUDE.md rule 4)", _count_class(scene, "Label3D") == 0)


func _check_citadel() -> void:
	var st: Dictionary = scene.get("stats")
	var g: RefCounted = scene.get("ground")
	var w: RefCounted = scene.get("works")
	var cit: Node3D = w.get("citadel")
	var c: Dictionary = (g.get("meta") as Dictionary)["citadel"]
	ok("the Citadel is seated with its rim on the datum (origin %.2f m, %d meshes, %d mesa hidden)" % [cit.global_position.y if cit else 0.0, int(st.get("works_citadel_meshes", 0)), int(st.get("works_mesa_hidden", 0))],
		cit != null and absf(cit.global_position.y - float(c["origin_y"])) < 0.01 and int(st.get("works_citadel_meshes", 0)) >= 20 and int(st.get("works_mesa_hidden", 0)) == 1)
	ok("the pit's cliffs collide (%d boxes)" % int(st.get("works_citadel_colliders", 0)), int(st.get("works_citadel_colliders", 0)) == 4)
	var laid := _laid()
	var gar: Node3D = scene.find_child("Garrison", true, false) as Node3D
	var on := 0
	if gar != null:
		for n in gar.get_children():
			var p := (n as Node3D).global_position
			if absf(p.y - g.height_at(p.x, p.z)) < 0.05:
				on += 1
	ok("the garrison parked: %d of %d walkers and vehicles, %d on the ground, %d missing from the packs" % [int(st.get("works_garrison", 0)), (laid["garrison"] as Array).size(), on, int(st.get("works_garrison_missing", 0))],
		int(st.get("works_garrison", 0)) == (laid["garrison"] as Array).size() and on == int(st.get("works_garrison", 0)))


func _check_walker_settled() -> void:
	var w: CharacterBody3D = scene.get("walker")
	var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
	ok("the walker stands on the trench's floor after the walk (on floor %s, %.2f m over it)" % [w.is_on_floor(), w.global_position.y - gy],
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
			ok("the walker comes in at the Godsgate and down the King's Trench (%d frames)" % _walk_frames, true)
			return
		tgt = _walk_pts[_walk_i]
	if _walk_frames > 7600:
		_walk_done = true
		ok("the walker comes in at the Godsgate and down the King's Trench", false, "stuck at %s by point %d" % [str(p), _walk_i])
		return
	var d := (tgt - p).normalized()
	scene.set("yaw", atan2(-d.x, -d.y))
	w.velocity = Vector3(d.x * 8.0, -2.0, d.y * 8.0)
	w.move_and_slide()


func _finish() -> void:
	print("eidolon_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
