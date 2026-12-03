extends SceneTree
## Strongbow + Cliff-Lift Exit Gate Test (R2).

var passes := 0
var fails := 0
var scene: Node3D = null
var phase := 0
var ticks := 0
var lift_y0 := 0.0
var walker_y0 := 0.0


func ok(label: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _is_untex(m: Material) -> bool:
	if not (m is StandardMaterial3D):
		return false
	var sm := m as StandardMaterial3D
	return sm.albedo_texture == null and not sm.emission_enabled and sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED


func _count_untex(n: Node) -> int:
	var bad := 0
	for ch in n.find_children("*", "MeshInstance3D", true, false):
		var mi := ch as MeshInstance3D
		if mi.mesh == null:
			continue
		if mi.material_override != null:
			if _is_untex(mi.material_override):
				bad += 1
		else:
			for si in range(mi.mesh.get_surface_count()):
				if _is_untex(mi.mesh.surface_get_material(si)):
					bad += 1
	return bad


func _count_trimesh(n: Node) -> int:
	var c := 0
	for ch in n.find_children("*", "CollisionShape3D", true, false):
		if (ch as CollisionShape3D).shape is ConcavePolygonShape3D:
			c += 1
	return c


func _initialize() -> void:
	ok("Strongbow data & scene files exist",
		FileAccess.file_exists("res://strongbow.tscn") and FileAccess.file_exists("res://data/strongbow/lifts.json") and FileAccess.file_exists("res://krator/cliff_lift.gd"))
	scene = (load("res://strongbow.tscn") as PackedScene).instantiate() as Node3D
	scene.set("enable_crowd", false)
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	ticks += 1
	if phase == 0 and ticks == 4:
		var st: Dictionary = scene.get("stats")
		var arco: RefCounted = scene.get("arcology")
		var am: Dictionary = arco.get("metrics")
		var lifts: Array = arco.get("lifts")
		var train: Node3D = arco.get("derelict_train")
		ok("Strongbow scarp height differential (> 600 m)", float(scene.call("height_at", 0.0, -250.0)) - float(scene.call("height_at", 0.0, 50.0)) > 600.0)
		ok("Strongbow kits built cleanly (0 massing)", int(st.get("kit_lots", 0)) >= 14 and int(st.get("massing_lots", 1)) == 0, "kit=%d" % int(st.get("kit_lots", 0)))
		ok("Strongbow multi-stop cliff lifts built from lifts.json", lifts.size() >= 3 and int(am.get("lifts", 0)) >= 3, "lifts=%d" % lifts.size())
		ok("Strongbow derelict Rift-Line train spline present", train != null and str(train.get("state_mode")) == "derelict")
		ok("Strongbow 0 trimesh colliders & 0 English Label3D", _count_trimesh(scene) == 0 and scene.find_children("*", "Label3D", true, false).is_empty())
		var ir: Node = scene.get("interiors_root")
		ok("Strongbow Grand Lobby & Customs Hall interiors 100%% PBR textured", _count_untex(ir) == 0, "untex=%d" % _count_untex(ir))

		# Step sim + place walker in Grand Lobby
		var sim: Node = scene.get("sim")
		sim.call("step_sim", 12.0, lifts)
		var rep: Dictionary = sim.call("get_ledger_report")
		ok("Strongbow sim ledger closes cleanly", bool(rep.get("ok", false)), "err=%.5f" % float(rep.get("max_err", 99.0)))

		scene.set("walk_mode", true)
		scene.call("_place_walker", 0.0, 28.0, 760.8)
		phase = 1
		ticks = 0
	elif phase == 1 and ticks >= 24:
		var wk: CharacterBody3D = scene.get("walker")
		ok("Walker grounded inside Grand Arcology Lobby", wk.global_position.y >= 760.2 and wk.global_position.y <= 761.5, "y=%.2f" % wk.global_position.y)
		# Board L1 cliff lift & wait until it finishes dwell + carries walker vertically!
		var arco: RefCounted = scene.get("arcology")
		var l1: Node3D = arco.get("primary_lift")
		l1.call("snap_walker_to_deck", wk)
		l1.call("call_to_stop", 1)
		lift_y0 = float(l1.call("get_car_top_y"))
		walker_y0 = wk.global_position.y
		phase = 2
		ticks = 0
	elif phase == 2 and ticks >= 50:
		var arco: RefCounted = scene.get("arcology")
		var l1: Node3D = arco.get("primary_lift")
		var wk: CharacterBody3D = scene.get("walker")
		var lift_dy := float(l1.call("get_car_top_y")) - lift_y0
		var wk_dy := wk.global_position.y - walker_y0
		ok("Cliff-Lift L1 rises & vertically carries CharacterBody3D walker", lift_dy > 8.0 and wk_dy > 8.0, "lift_dy=%.2f wk_dy=%.2f" % [lift_dy, wk_dy])
		print("\n=== STRONGBOW TEST SUMMARY: %d passed, %d failed ===" % [passes, fails])
		quit(0 if fails == 0 else 1)
		return true
	return false
