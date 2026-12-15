# Outlaw trailside kits: one kit a bandit or pirate band, 4 roots each (toll, ambush, aftermath, mark),
# built by `tools/build_outlaw_trailside_kits.py` (PLAN-BANDIT-OUTFITS-AND-PROPS 3.3 item 2).
# Checks the wiring in KratorTrailsideSetpieces and each root's meshes, textures, colliders and grounding.
# Run headless:
#   godot --headless --path godot --script res://tests/outlaw_trailside_kits_test.gd
extends SceneTree

const KIT_DIR := "res://data/props/outlaws/"
const PREFIXES := ["rv", "sth", "ge", "ts", "fg", "xb", "ddv", "lf", "ifr", "fdy", "khv", "kr", "lr", "bw"]
const BANDS := ["BF-04", "BF-05", "BF-06", "BF-07", "BF-08", "BF-11", "BF-12", "BF-13", "BF-14", "BF-16", "BF-17", "PF-02", "PF-07", "PF-08"]
const OUT_OF_SCOPE := ["BF-01", "BF-02", "BF-15"]

var fails := 0


func ok(name: String, pass_: bool, detail: String = "") -> void:
	if not pass_:
		fails += 1
	print(("PASS  " if pass_ else "FAIL  ") + name + (("  (" + detail + ")") if detail != "" else ""))


func _initialize() -> void:
	_check_kits_listed()
	var mine := _my_roots()
	_check_specs(mine)
	_check_roots(mine)
	KratorTrailsideSetpieces.clear_prototype_cache()
	print("%s: %d failed" % ["FAIL" if fails > 0 else "PASS", fails])
	quit(1 if fails > 0 else 0)


func _kit_path(pfx: String) -> String:
	return KIT_DIR + "bdt_%s_trailside_kit.glb" % pfx


func _check_kits_listed() -> void:
	var missing: Array = []
	var absent: Array = []
	for pfx: String in PREFIXES:
		var p := _kit_path(pfx)
		if not KratorTrailsideSetpieces.KIT_GLBS.has(p):
			missing.append(pfx)
		if not FileAccess.file_exists(p) or KratorGalleryNav.is_lfs_pointer(p):
			absent.append(pfx)
	ok("all 14 outlaw kits listed in KIT_GLBS", missing.is_empty(), str(missing))
	ok("all 14 outlaw kit GLBs on disk (not LFS pointers)", absent.is_empty(), str(absent))


func _my_roots() -> Array:
	var out: Array = []
	for key: String in KratorTrailsideSetpieces.SETPIECE_SPECS.keys():
		var spec: Dictionary = KratorTrailsideSetpieces.SETPIECE_SPECS[key]
		if String(spec.get("glb", "")).begins_with(KIT_DIR):
			out.append(key)
	return out


func _check_specs(mine: Array) -> void:
	ok("56 outlaw roots specified", mine.size() == 56, "found %d" % mine.size())
	var per_kit := {}
	var per_band := {}
	var bad: Array = []
	for key: String in mine:
		var spec: Dictionary = KratorTrailsideSetpieces.SETPIECE_SPECS[key]
		var glb := String(spec["glb"])
		per_kit[glb] = int(per_kit.get(glb, 0)) + 1
		var band := String(spec.get("band", ""))
		per_band[band] = int(per_band.get(band, 0)) + 1
		if not key.begins_with("Bdt"):
			bad.append(key + ":name")
		if not ["plumb", "slope"].has(String(spec.get("align", ""))):
			bad.append(key + ":align")
		for k: String in ["prompt", "title", "lore"]:
			if String(spec.get(k, "")) == "":
				bad.append(key + ":no " + k)
		if not BANDS.has(band):
			bad.append(key + ":band " + band)
	ok("every outlaw row has band, align, prompt, title and lore", bad.is_empty(), str(bad))
	var uneven: Array = []
	for i in PREFIXES.size():
		var p := _kit_path(PREFIXES[i])
		if int(per_kit.get(p, 0)) != 4:
			uneven.append("%s:%d" % [PREFIXES[i], int(per_kit.get(p, 0))])
		if int(per_band.get(BANDS[i], 0)) != 4:
			uneven.append("%s:%d" % [BANDS[i], int(per_band.get(BANDS[i], 0))])
	ok("4 roots for every kit and every band", uneven.is_empty(), str(uneven))
	var scoped: Array = []
	for b: String in OUT_OF_SCOPE:
		if per_band.has(b):
			scoped.append(b)
	ok("BF-01, BF-02 and BF-15 have no kit (out of scope)", scoped.is_empty(), str(scoped))


func _xf_to(root: Node3D, n: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = n
	while cur != null and cur != root:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


func _check_roots(mine: Array) -> void:
	KratorTrailsideSetpieces.ensure_prototypes_loaded()
	var unresolved: Array = []
	var no_mesh: Array = []
	var untextured: Array = []
	var no_body: Array = []
	var leaks: Array = []
	var floating: Array = []
	var too_big: Array = []
	var resolved := 0
	var total_bodies := 0
	for key: String in mine:
		if not KratorTrailsideSetpieces.has_root(key):
			unresolved.append(key)
			continue
		var n := KratorTrailsideSetpieces.instantiate_setpiece(key)
		if n == null:
			unresolved.append(key + ":null")
			continue
		resolved += 1
		var meshes := n.find_children("*", "MeshInstance3D", true, false)
		if n is MeshInstance3D:
			meshes.append(n)
		if meshes.is_empty():
			no_mesh.append(key)
		var aabb := AABB()
		var first := true
		var surf_bad := 0
		for node in meshes:
			var mi := node as MeshInstance3D
			if mi.mesh == null:
				continue
			var nm := String(mi.name).to_lower()
			if nm.ends_with("-convcolonly") or nm.contains("collider"):
				leaks.append(key)
			for si in mi.mesh.get_surface_count():
				var mat := mi.get_active_material(si) as BaseMaterial3D
				if mat == null or mat.albedo_texture == null or mat.normal_texture == null or not mat.normal_enabled:
					surf_bad += 1
			var box := _xf_to(n, mi) * mi.mesh.get_aabb()
			aabb = box if first else aabb.merge(box)
			first = false
		if surf_bad > 0:
			untextured.append("%s:%d" % [key, surf_bad])
		var bodies := n.find_children("*", "StaticBody3D", true, false)
		total_bodies += bodies.size()
		if bodies.is_empty():
			no_body.append(key)
		for b in bodies:
			if (b as Node).get_child_count() == 0 or not ((b as Node).get_child(0) is CollisionShape3D) or ((b as Node).get_child(0) as CollisionShape3D).shape == null:
				no_body.append(key + ":empty body")
		if first or absf(aabb.position.y) > 0.005:
			floating.append("%s:min_y=%.4f" % [key, aabb.position.y])
		if not first and (maxf(aabb.size.x, aabb.size.z) > 6.0 or aabb.size.y > 3.6):
			too_big.append("%s:%.1fx%.1fx%.1f" % [key, aabb.size.x, aabb.size.z, aabb.size.y])
		n.free()
	ok("every outlaw root resolves (has_root + instantiate_setpiece)", unresolved.is_empty() and resolved == 56, "resolved %d %s" % [resolved, str(unresolved)])
	ok("every outlaw root has a MeshInstance3D", no_mesh.is_empty(), str(no_mesh))
	ok("every surface carries albedo and normal textures", untextured.is_empty(), str(untextured))
	ok("every outlaw root converts its colliders to StaticBody3D (%d bodies)" % total_bodies, no_body.is_empty(), str(no_body))
	ok("no raw -convcolonly meshes left after conversion", leaks.is_empty(), str(leaks))
	ok("every outlaw root grounded at AABB min y ~ 0", floating.is_empty(), str(floating))
	ok("footprints within 6 m and heights within 3.6 m", too_big.is_empty(), str(too_big))
	# Placement through the live spawner: plumb sinks its skirt, slope tilts at most 14 degrees
	var ts := KratorTrailsideSetpieces.new()
	var placed := 0
	var tilt_bad: Array = []
	for key: String in mine:
		var e := ts.place_setpiece(key, Vector3(0, 10, 0), 0.4, Vector3(0.3, 0.95, 0.0).normalized())
		if e.is_empty():
			continue
		placed += 1
		var up := (e["basis"] as Basis).y.normalized()
		var spec: Dictionary = KratorTrailsideSetpieces.SETPIECE_SPECS[key]
		var plumb := String(spec["align"]) == "plumb"
		if plumb and up.dot(Vector3.UP) < 0.9999:
			tilt_bad.append(key)
		if not plumb and rad_to_deg(acos(clampf(up.dot(Vector3.UP), -1.0, 1.0))) > 14.01:
			tilt_bad.append(key)
	ts.free()
	ok("place_setpiece places all 56 with plumb/slope alignment", placed == 56 and tilt_bad.is_empty(), "placed %d %s" % [placed, str(tilt_bad)])
