extends SceneTree
## KratorKitDoors.stream (krator/kit_doors.gd), headless: the lazy doors' grid (2026-12-14) makes and frees the same doors
## as the old walk over every door (stream_all), step for step along a walk through 400 doors; a door added after the grid
## was built is found; negative: a door moved without the grid knowing is caught by the comparison.
##   godot --headless --path godot --script res://tests/kit_doors_stream_test.gd

var passes := 0
var fails := 0


func ok(label: String, cond: bool, detail := "") -> void:
	if cond:
		passes += 1
		print("  PASS  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])
	else:
		fails += 1
		print("  FAIL  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])


func _recs(n: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261214
	var out: Array = []
	for i in n:
		var at := [rng.randf_range(-600.0, 600.0), 0.0, rng.randf_range(-600.0, 600.0)]
		out.append({"id": "d%d" % i, "at": at, "p0": at.duplicate(), "hinge": at.duplicate(), "yaw": rng.randf_range(-PI, PI), "w": 1.1, "h": 2.1})
	return out


func _rig(parent: Node3D, recs: Array) -> Dictionary:
	var r := Node3D.new()
	parent.add_child(r)
	var rig := {"root": r, "doors": [], "active": [], "lazy": true}
	for rec: Variant in recs:
		KratorKitDoors._lazy_door_entry(rig, (rec as Dictionary).duplicate(true), {"kit_id": "test"}, false)
	return rig


func _live(rig: Dictionary) -> Array:
	var ids: Array = []
	for e_v: Variant in rig["doors"]:
		var dn: Variant = (e_v as Dictionary).get("node")
		if dn != null and is_instance_valid(dn) and not (dn as Node).is_queued_for_deletion():
			ids.append(str((e_v as Dictionary)["id"]))
	ids.sort()
	return ids


func _initialize() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var recs := _recs(400)
	var A := _rig(world, recs)   # the grid
	var B := _rig(world, recs)   # the old walk
	var same := true
	var worst := ""
	var made_max := 0
	for k in 60:
		var t := float(k) / 59.0
		var eye := Vector3(lerpf(-650.0, 650.0, t), 1.7, 300.0 * sin(t * 6.0))
		var na := KratorKitDoors.stream(A, eye, 60.0)
		var nb := KratorKitDoors.stream_all(B, eye, 60.0)
		var la := _live(A)
		var lb := _live(B)
		made_max = maxi(made_max, la.size())
		if la != lb or na != nb:
			same = false
			worst = "step %d: grid %d %s, walk %d %s" % [k, na, str(la.slice(0, 5)), nb, str(lb.slice(0, 5))]
			break
	ok("the grid makes and frees the doors the walk does, at every step of a walk through 400", same and made_max > 0, worst if not same else "up to %d standing at once" % made_max)
	# a door added after the grid was built
	var eye2 := Vector3(10.0, 1.7, 10.0)
	KratorKitDoors._lazy_door_entry(A, {"id": "late", "at": [12.0, 0.0, 12.0], "p0": [12.0, 0.0, 12.0], "hinge": [12.0, 0.0, 12.0], "yaw": 0.0, "w": 1.1, "h": 2.1}, {"kit_id": "test"}, false)
	KratorKitDoors.stream(A, eye2, 60.0)
	ok("a door added after the grid was built is made", _live(A).has("late"))
	# negative: a door moved (its record changed) without the grid being rebuilt stands where the grid put it, so the
	# comparison with the walk catches it
	var C := _rig(world, recs.slice(0, 50))
	var D := _rig(world, recs.slice(0, 50))
	KratorKitDoors.stream(C, Vector3(0, 1.7, 0), 60.0)
	var moved: Dictionary = (C["doors"] as Array)[0]
	for rr: Dictionary in [moved["rec"], ((D["doors"] as Array)[0] as Dictionary)["rec"]]:
		for key: String in ["at", "p0", "hinge"]:
			rr[key] = [900.0, 0.0, 900.0]
	var differs := false
	for k2 in 10:
		var e3 := Vector3(900.0 - 20.0 * k2, 1.7, 900.0)
		KratorKitDoors.stream(C, e3, 60.0)
		KratorKitDoors.stream_all(D, e3, 60.0)
		if _live(C) != _live(D):
			differs = true
	ok("  negative: a door moved behind the grid's back is caught by the comparison", differs)
	# the budget: a call that has spent it leaves the rest for the next, and the same doors stand in the end
	var E := _rig(world, recs)
	var F := _rig(world, recs)
	var eb := Vector3(0.0, 1.7, 0.0)
	KratorKitDoors.stream(E, eb, 300.0)
	var n_first := KratorKitDoors.stream(F, eb, 300.0, 0.0)
	var left := int(F["_waiting"])
	var partial := _live(F) != _live(E)
	var calls := 1
	while int(F["_waiting"]) > 0 and calls < 1000:
		KratorKitDoors.stream(F, eb, 300.0, 0.0)
		calls += 1
	ok("on a budget the same doors stand, over many calls", _live(F) == _live(E) and calls > 10, "%d doors in %d calls" % [_live(E).size(), calls])
	ok("  negative: after the first call the doors differ, and the rest are counted as waiting", partial and n_first + left == _live(E).size(), "%d made, %d waiting" % [n_first, left])
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
