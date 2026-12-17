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


## a lot's footprint corners (x, z), its w x d box turned by ry
func _lot_poly(L: Dictionary) -> PackedVector2Array:
	var c := cos(float(L["ry"]))
	var s := sin(float(L["ry"]))
	var hw := float(L["w"]) * 0.5
	var hd := float(L["d"]) * 0.5
	var out := PackedVector2Array()
	for o: Vector2 in [Vector2(-hw, -hd), Vector2(hw, -hd), Vector2(hw, hd), Vector2(-hw, hd)]:
		out.append(Vector2(float(L["x"]) + o.x * c + o.y * s, float(L["z"]) - o.x * s + o.y * c))
	return out


## the gap between two convex footprints (separating axis): > 0 apart, < 0 overlapping
func _poly_gap(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var best := -INF
	for poly: PackedVector2Array in [a, b]:
		for i in range(poly.size()):
			var e := poly[(i + 1) % poly.size()] - poly[i]
			var n := Vector2(e.y, -e.x).normalized()
			var amin := INF
			var amax := -INF
			var bmin := INF
			var bmax := -INF
			for p: Vector2 in a:
				amin = minf(amin, p.dot(n))
				amax = maxf(amax, p.dot(n))
			for p: Vector2 in b:
				bmin = minf(bmin, p.dot(n))
				bmax = maxf(bmax, p.dot(n))
			best = maxf(best, maxf(bmin - amax, amin - bmax))
	return best


## the town's systemic venues: each laid on the ground and a sim place of its role; the new buildings clear of every other lot
func _check_venues(c: RefCounted, sim: Node) -> void:
	var lots: Array = c.get("placed_lots")
	var want := {"bonded_warehouse": ["xa_harbour_warehouse", "warehouse"], "magistrate_court": ["qb_court_house", "civic"]}
	for vid: String in want:
		var L: Dictionary = {}
		for L_v: Variant in lots:
			if str((L_v as Dictionary).get("venue", "")) == vid:
				L = L_v
		var P: Dictionary = sim.call("place", vid)
		var gy := float(scene.call("height_at", float(L.get("x", 0.0)), float(L.get("z", 0.0)))) - 0.1
		ok("Gihon venue %s laid (%s) and a sim place (%s)" % [vid, want[vid][0], want[vid][1]],
			not L.is_empty() and str(L["key"]) == want[vid][0] and absf(float(L["y"]) - gy) < 0.05
			and not P.is_empty() and str(P["lot_id"]) == str(L["id"]) and str(P["role"]) == want[vid][1],
			"at (%.0f, %.0f)" % [float(L.get("x", 0.0)), float(L.get("z", 0.0))] if not L.is_empty() else "missing")
		if str(L.get("id", "")).begins_with("gh.venue."):
			var worst := INF
			var who := ""
			for o_v: Variant in lots:
				var o: Dictionary = o_v
				if str(o["id"]) == str(L["id"]):
					continue
				var g := _poly_gap(_lot_poly(L), _lot_poly(o))
				if g < worst:
					worst = g
					who = str(o["key"])
			ok("Gihon venue %s clear of every other lot" % vid, worst > 2.0, "nearest %s %.1f m" % [who, worst])
	# negatives: a plain house lot is no place, nor is an unknown venue id
	var plain := ""
	for L_v: Variant in lots:
		if str((L_v as Dictionary)["key"]) == "xa_poor_a":
			plain = str((L_v as Dictionary)["id"])
			break
	ok("Gihon plain lots and unknown venues are not sim places", plain != "" and (sim.call("place_for_lot", plain) as Dictionary).is_empty()
		and (sim.call("place", "fondaco") as Dictionary).is_empty() and (sim.get("places") as Array).size() == want.size())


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
		_check_venues(gc, sim)
		var vault: Dictionary = sim.call("place", "bonded_warehouse")
		ok("Gihon bonded vaults store the struck bullion",
			float((vault.get("store", {}) as Dictionary).get("gold_bullion_kg", -1.0)) == float(sim.get("gold_bullion_kg")) and float(sim.get("gold_bullion_kg")) > 0.0)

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
