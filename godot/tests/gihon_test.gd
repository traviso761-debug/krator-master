extends SceneTree
## Gihon Garrison Fortress & Sultan's Mint Exit Gate Test (R2).

var passes := 0
var fails := 0
var scene: Node3D = null
var phase := 0
var ticks := 0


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
	ok("Gihon scene & Mint hero GLBs exist", FileAccess.file_exists("res://gihon.tscn") and FileAccess.file_exists("res://data/xanadu/gihon_fifth_bullion_scale.glb") and FileAccess.file_exists("res://data/xanadu/gihon_qud_coin_press.glb"))
	scene = (load("res://gihon.tscn") as PackedScene).instantiate() as Node3D
	scene.set("enable_crowd", false)
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	ticks += 1
	if phase == 0 and ticks == 4:
		var st: Dictionary = scene.get("stats")
		var gc: RefCounted = scene.get("gh_city")
		var gm: Dictionary = gc.get("metrics")
		ok("Gihon Lower Lake & Opal River topography valid", float(scene.call("height_at", 0.0, 28.0)) > -1662.0 and float(scene.call("height_at", 0.0, -340.0)) < -1686.0 and float(scene.call("height_at", 420.0, 40.0)) < -1686.0)
		ok("Gihon outer + Forbidden City kits placed (0 massing)", int(st.get("kit_lots", 0)) >= 60 and int(gm.get("forbidden_lots", 0)) >= 16 and int(st.get("massing_lots", 1)) == 0, "kit=%d inner=%d" % [int(st.get("kit_lots", 0)), int(gm.get("forbidden_lots", 0))])
		ok("Gihon Mint bullion scale + coin presses + lake vessels active", int(gm.get("mint_props", 0)) >= 3 and int(gm.get("watercraft_count", 0)) >= 4)
		ok("Gihon 0 trimesh colliders & 0 English Label3D", _count_trimesh(scene) == 0 and scene.find_children("*", "Label3D", true, false).is_empty())
		var ir: Node = scene.get("interiors_root")
		ok("Gihon Sultan's Mint & Golden Tears interiors 100%% PBR textured", _count_untex(ir) == 0, "untex=%d" % _count_untex(ir))
		var sim: Node = scene.get("sim")
		sim.call("step_sim", 12.0, gc.get("vessels"))
		var rep: Dictionary = sim.call("get_ledger_report")
		ok("Gihon Mint / Fifth / Tears ledger closes cleanly", bool(rep.get("ok", false)), "err=%.5f" % float(rep.get("max_err", 99.0)))

		scene.set("walk_mode", true)
		scene.call("_place_walker", 0.0, 28.0, float(scene.call("height_at", 0.0, 28.0)) + 0.8)
		phase = 1
		ticks = 0
	elif phase == 1 and ticks >= 24:
		var wk: CharacterBody3D = scene.get("walker")
		ok("Walker grounded inside Sultan's Mint Hall", wk.is_on_floor(), "y=%.2f" % wk.global_position.y)
		print("\n=== GIHON TEST SUMMARY: %d passed, %d failed ===" % [passes, fails])
		quit(0 if fails == 0 else 1)
		return true
	return false
