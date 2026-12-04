extends SceneTree
## A hazard's footprint lies on the ground it is laid on (KHazardSet.ground_fn -> KHazardLook.ground_mesh's drape):
## on a slope a flat disc is cut by the ground into hard straight edges (the Xanadu sphere's wax-pot scorch, 2026-12-03).
##   <godot> --headless --path godot -s res://tests/hazard/look_drape_test.gd

var passes := 0
var fails := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run.call_deferred()


## a slope of 1 in 8 rising to the east, 30 m up
func _ground(p: Vector3) -> float:
	return 30.0 + p.x * 0.125


func _worst(g: MeshInstance3D, area: Node3D) -> float:
	var worst := 0.0
	var arr := (g.mesh as ArrayMesh).surface_get_arrays(0)
	for v: Vector3 in arr[Mesh.ARRAY_VERTEX] as PackedVector3Array:
		var w := area.global_transform * v
		worst = maxf(worst, absf(w.y - _ground(w)))
	return worst


func _laid(drape: bool) -> Dictionary:
	var hz := KHazardSet.new()
	hz.looks = true
	if drape:
		hz.ground_fn = Callable(self, "_ground")
	root.add_child(hz)
	var at := Vector3(6.0, _ground(Vector3(6.0, 0.0, -3.0)), -3.0)
	var rec := KHazard.record("burn", at, {"kind": "heat", "danger": 0.7, "dose": 3.0, "shape": {"type": "cyl", "r": 4.0, "h": 2.0}}, 0.7)
	hz.add(rec)
	hz.step(0.1)
	var area := hz.get_node_or_null("burn") as Area3D
	var g: MeshInstance3D = null
	if area == null:
		for c: Node in hz.get_children():
			if c is Area3D:
				area = c
	if area != null:
		g = area.find_child("Ground", true, false) as MeshInstance3D
	return {"hz": hz, "area": area, "g": g}


func _run() -> void:
	var a := _laid(true)
	ok("the burn's look has a ground", a["g"] != null)
	if a["g"] != null:
		var w := _worst(a["g"], a["area"])
		ok("draped: every vertex of the footprint on the slope", w < 0.1, "worst %.3f m" % w)
	var b := _laid(false)
	if b["g"] != null:
		var w2 := _worst(b["g"], b["area"])
		ok("negative: without ground_fn the disc is flat and the slope cuts it", w2 > 0.3, "worst %.3f m" % w2)
	var flat := KHazardLook.ground_mesh({"type": "cyl", "r": 2.0}, 0.03)
	var ys := {}
	for v: Vector3 in flat.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array:
		ys[snappedf(v.y, 0.001)] = true
	ok("no drape: ground_mesh as before (flat at y)", ys.size() == 1 and ys.has(0.03))
	print("look_drape_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
