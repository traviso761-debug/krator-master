extends SceneTree
## KitLighting.update_rig on a lazy rig (krator/kit_lighting.gd _lazy_near, 2026-12-14), headless: the grid of buildings
## builds, shows, hides and frees the same buildings' lights as the walk over every building (rig["walk_all"]), and returns
## the same counts, step for step along a walk through 600 buildings; negative: a building moved behind the grid's back is
## caught by the comparison.
##   godot --headless --path godot --script res://tests/kit_lighting_lazy_test.gd

const KitLighting := preload("res://krator/kit_lighting.gd")

var passes := 0
var fails := 0


func ok(label: String, cond: bool, detail := "") -> void:
	if cond:
		passes += 1
		print("  PASS  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])
	else:
		fails += 1
		print("  FAIL  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])


func _rig(parent: Node3D, n: int, walk_all: bool) -> Dictionary:
	var rig := KitLighting.create_rig(parent, "Rig")
	rig["lazy"] = true
	rig["walk_all"] = walk_all
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261214
	for i in n:
		var p := Vector3(rng.randf_range(-1200.0, 1200.0), 0.0, rng.randf_range(-1200.0, 1200.0))
		var hw := rng.randf_range(2.0, 14.0)
		KitLighting.add_building_lights(rig, {"id": "b%d" % i, "kit_id": "xanadu", "piece_key": "test",
			"transform": Transform3D(Basis(Vector3.UP, rng.randf_range(-PI, PI)), p),
			"lighting": {"bounds": [-hw, 0.0, -hw, hw, 8.0, hw], "enclosed": rng.randf() < 0.5, "fixtures": []}})
	return rig


func _state(rig: Dictionary) -> Array:
	var out: Array = []
	for b_v: Variant in rig["buildings"]:
		var b: Dictionary = b_v
		var h: Variant = b.get("holder", null)
		if h != null and is_instance_valid(h) and not (h as Node).is_queued_for_deletion():
			out.append("%s:%s" % [b["id"], "v" if (h as Node3D).visible else "h"])
	return out


## the tick's counts (its timings differ run to run)
func _counts(r: Dictionary) -> Array:
	return [r.get("active_buildings"), r.get("active_artificial_lights"), r.get("active_portal_lights"), r.get("active_probes")]


func _initialize() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var A := _rig(world, 600, false)
	var B := _rig(world, 600, true)
	var same := true
	var worst := ""
	var built_max := 0
	for k in 60:
		var t := float(k) / 59.0
		var eye := Vector3(lerpf(-1300.0, 1300.0, t), 1.7, 500.0 * sin(t * 5.0))
		var ra := KitLighting.update_rig(A, eye, -0.2, KitLighting.MODE_AUTO, 1.0)
		var rb := KitLighting.update_rig(B, eye, -0.2, KitLighting.MODE_AUTO, 1.0)
		var sa := _state(A)
		var sb := _state(B)
		built_max = maxi(built_max, sa.size())
		if sa != sb or _counts(ra) != _counts(rb):
			same = false
			worst = "step %d: grid %d built %s, walk %d built %s" % [k, sa.size(), str(ra), sb.size(), str(rb)]
			break
	ok("the grid lights the buildings the walk does, at every step of a walk through 600", same and built_max > 0, worst if not same else "up to %d built at once" % built_max)
	# negative: a building moved without the grid knowing is missed where it now stands
	var C := _rig(world, 40, false)
	var D := _rig(world, 40, true)
	KitLighting.update_rig(C, Vector3.ZERO, -0.2)
	for R: Dictionary in [C, D]:
		((R["buildings"] as Array)[0] as Dictionary)["center_world"] = Vector3(3000.0, 0.0, 3000.0)
	var differs := false
	for k2 in 6:
		var e2 := Vector3(3000.0 - 15.0 * k2, 1.7, 3000.0)
		KitLighting.update_rig(C, e2, -0.2)
		KitLighting.update_rig(D, e2, -0.2)
		if _state(C) != _state(D):
			differs = true
	ok("  negative: a building moved behind the grid's back is caught by the comparison", differs)
	# the budget: a call that has spent it leaves the rest dark for the next, and the same buildings are lit in the end
	var E := _rig(world, 600, false)
	var F := _rig(world, 600, false)
	var re := KitLighting.update_rig(E, Vector3.ZERO, -0.2, KitLighting.MODE_AUTO, 1.0)
	var rf := KitLighting.update_rig(F, Vector3.ZERO, -0.2, KitLighting.MODE_AUTO, 1.0, 0.0)
	var first := _state(F).size()
	var left := int(F["_waiting"])
	var calls := 1
	while int(F["_waiting"]) > 0 and calls < 1000:
		rf = KitLighting.update_rig(F, Vector3.ZERO, -0.2, KitLighting.MODE_AUTO, 1.0, 0.0)
		calls += 1
	ok("on a budget the same buildings are lit, over many calls", _state(F) == _state(E) and _counts(rf) == _counts(re) and calls > 5, "%d buildings in %d calls" % [_state(E).size(), calls])
	ok("  negative: after the first call the lights differ, and the rest are counted as waiting", first < _state(E).size() and first + left == _state(E).size(), "%d lit, %d waiting" % [first, left])
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
