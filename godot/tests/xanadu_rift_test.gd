extends SceneTree
## Parameterized Marches Watch Forts + East Rift Overworld + Gallery Registration Exit Gate Test (R2).

var passes := 0
var fails := 0
var mp_scene: Node3D = null
var xr_scene: Node3D = null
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
	ok("Marches & East Rift scenes exist", FileAccess.file_exists("res://xanadu_march_post.tscn") and FileAccess.file_exists("res://xanadu_rift.tscn") and FileAccess.file_exists("res://catch_bowl.tscn"))
	mp_scene = (load("res://xanadu_march_post.tscn") as PackedScene).instantiate() as Node3D
	mp_scene.set("enable_crowd", false)
	root.add_child(mp_scene)


func _physics_process(_dt: float) -> bool:
	ticks += 1
	if phase == 0 and ticks == 4:
		for pk: String in ["march-west", "march-south", "beacon-fort", "strongwall"]:
			var loaded := bool(mp_scene.call("load_post", pk))
			var st: Dictionary = mp_scene.get("stats")
			var trim := _count_trimesh(mp_scene)
			var lbls := mp_scene.find_children("*", "Label3D", true, false).size()
			var untex := _count_untex(mp_scene.get("interiors_root"))
			mp_scene.call("step_post_sim", 8.0)
			var rep: Dictionary = mp_scene.call("get_ledger_report")
			ok("March Post '%s' builds cleanly (kit=%d, untex=%d)" % [pk, int(st.get("kit_lots", 0)), untex],
				loaded and int(st.get("kit_lots", 0)) >= 12 and int(st.get("massing_lots", 1)) == 0 and untex == 0 and trim == 0 and lbls == 0 and bool(rep.get("ok", false)))
		root.remove_child(mp_scene)
		mp_scene.free()
		mp_scene = null
		xr_scene = (load("res://xanadu_rift.tscn") as PackedScene).instantiate() as Node3D
		root.add_child(xr_scene)
		phase = 1
		ticks = 0
	elif phase == 1 and ticks == 4:
		var cv: Array = xr_scene.get("caravans")
		var lead0 := (cv[0] as Dictionary)["root"] as Node3D
		var p0 := lead0.position
		xr_scene.call("step_overworld", 4.0)
		var p1 := lead0.position
		var rep: Dictionary = xr_scene.call("get_ledger_report")
		ok("East Rift Overworld terrain & lakes built (0 trimesh, 0 Label3D)", _count_trimesh(xr_scene) == 0 and xr_scene.find_children("*", "Label3D", true, false).is_empty())
		ok("East Rift settlements & road tokens 100%% PBR textured", _count_untex(xr_scene.get("town_root")) == 0, "untex=%d" % _count_untex(xr_scene.get("town_root")))
		ok("East Rift Great Caravans move across terrain spline", cv.size() >= 3 and p0.distance_to(p1) > 1.0, "moved=%.1f m" % p0.distance_to(p1))
		ok("East Rift Regional Fifth/Toll ledger closes cleanly", bool(rep.get("ok", false)) and float(xr_scene.get("fifth_collected")) > 0.0)
		var jump_cb: Dictionary = xr_scene.call("jump_to_settlement", "catch-bowl-gateway")
		ok("Catch-Bowl Gateway links directly to res://catch_bowl.tscn", str(jump_cb.get("scene", "")) == "res://catch_bowl.tscn" and FileAccess.file_exists("res://catch_bowl.tscn"))

		var cur: Dictionary = KratorGalleryNav.CURATED
		var keys := ["native:strongbow", "native:qiblai", "native:lightwall", "native:gihon", "native:xanadu-march-post", "native:koldlod"]
		var all_ok := not cur.has("native:xanadu-rift")   # the pre-alpha overworld card is retired (aliased to Greater Xanadu)
		for k: String in keys:
			if not cur.has(k) or not FileAccess.file_exists(str((cur[k] as Dictionary).get("scene", ""))):
				all_ok = false
		ok("Gallery registers all 6 R2 scenes with valid scenes", all_ok)
		print("\n=== XANADU RIFT & MARCHES TEST SUMMARY: %d passed, %d failed ===" % [passes, fails])
		quit(0 if fails == 0 else 1)
		return true
	return false
