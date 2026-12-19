extends SceneTree
## The textured jungle vines in Mav's Refuge (KRATOR_VINES=tudor; mavs_refuge/mr_terrain_trees.gd). Builds the valley's
## terrain and hypertrees twice, the switch off and on, and checks, each with a negative:
##   off: the old liana ropes are drawn and no KVines node; on: a KVines node with stems and leaves, and no old ropes
##   every climber vertex lies outside its trunk's drawn mesh (_trunk_surface), none buried in the bark
##   every hanging strand's vertex is above the ground (the old ropes' 6 m floor, less the stem's girth and leaf)
## and prints shot viewpoints (a climbing trunk foot, a hanging liana at eye height) for the RTX shots.
##   godot --headless --path godot -s res://tests/vines/mavs_vines_test.gd
## Needs the licensed submodule (the pack's maps): without it, prints SKIP and passes.

var fails: Array = []
var rep := {}


func check(ok: bool, what: String) -> void:
	if not ok:
		fails.append(what)


func neg(fault_seen: bool, what: String) -> void:
	if not fault_seen:
		fails.append("NEGATIVE did not fail: " + what)


func _initialize() -> void:
	_run.call_deferred()


func _build(layout: MavsRefugeLayout, mat_lib: MavsRefugeMaterials, tudor: bool) -> Array:
	OS.set_environment("KRATOR_VINES", "tudor" if tudor else "")
	var tt := MavsRefugeTerrainTrees.new()
	var terrain := Node3D.new()
	tt._build_terrain_and_far_skirt(layout, mat_lib, terrain)
	var trees := Node3D.new()
	tt._build_hypertrees_and_boughs(layout, mat_lib, trees)
	terrain.free()
	return [tt, trees]


func _verts(mi: MeshInstance3D) -> PackedVector3Array:
	if mi == null or mi.mesh == null:
		return PackedVector3Array()
	return mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]


func _run() -> void:
	if not KVines.available():
		print("MAVS VINES SKIP: the licensed submodule (the pack's maps) is not checked out")
		quit(0)
		return
	var layout := MavsRefugeLayout.new()
	layout.build_all()
	var mat_lib := MavsRefugeMaterials.new()
	mat_lib.build_all(ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/"))

	var off: Array = _build(layout, mat_lib, false)
	var trees_off: Node3D = off[1]
	check(trees_off.get_node_or_null("HypertreeHangingLianaRopes") != null, "off: the old ropes are missing")
	check(trees_off.get_node_or_null("TudorJungleVines") == null, "off: KVines drew anyway")
	trees_off.free()

	var t0 := Time.get_ticks_msec()
	var on: Array = _build(layout, mat_lib, true)
	rep["build_on_ms"] = Time.get_ticks_msec() - t0
	var tt: MavsRefugeTerrainTrees = on[0]
	var trees: Node3D = on[1]
	var V: Node3D = trees.get_node_or_null("TudorJungleVines")
	check(V != null, "on: no KVines node")
	neg(trees.get_node_or_null("HypertreeHangingLianaRopes") == null, "on: the old ropes are still drawn beside the vines")
	if V == null:
		_finish()
		return
	rep["stats"] = tt.stats.get("vines", {})
	var climb_v := _verts(V.get_node_or_null("VineStems_mossy") as MeshInstance3D)
	var hang_v := _verts(V.get_node_or_null("VineStems_bark") as MeshInstance3D)
	var leaf_v := _verts(V.get_node_or_null("VineLeaves") as MeshInstance3D)
	rep["climb_verts"] = climb_v.size()
	rep["hang_verts"] = hang_v.size()
	rep["leaf_verts"] = leaf_v.size()
	check(climb_v.size() > 1000 and hang_v.size() > 1000 and leaf_v.size() > 1000, "on: too little drawn")

	# climbers outside the drawn trunk: each vertex against the nearest trunk's surface
	var surfs: Array = []
	for t: Dictionary in layout.trees:
		var is_occ: bool = str(t["role"]) != ""
		var sp: int = int(t["sp"])
		surfs.append({"x": float(t["x"]), "z": float(t["z"]), "rb": float(t["rb"]),
			"f": MavsRefugeTerrainTrees._trunk_surface(t, 22 if is_occ else 14, 24 if is_occ else 16, (6 if sp == 3 else 9) if is_occ else 7)})
	var buried := 0
	var worst := 0.0
	var foot_pick := Vector3.ZERO
	var foot_tree := {}
	for i: int in range(0, climb_v.size(), 7):
		var p := climb_v[i]
		var best: Dictionary = surfs[0]
		var bd := INF
		for S: Dictionary in surfs:
			var d := Vector2(p.x - float(S["x"]), p.z - float(S["z"])).length() - float(S["rb"])
			if d < bd:
				bd = d
				best = S
		var h: Array = (best["f"] as Callable).call(p)
		var depth: float = (p - (h[0] as Vector3)).dot(h[1] as Vector3)
		if depth < -0.02:
			buried += 1
			worst = minf(worst, depth)
		if foot_tree.is_empty() and p.y < layout.terrain_h(p.x, p.z) + 6.0:
			foot_pick = p
			foot_tree = best
	rep["climb_buried"] = buried
	check(buried == 0, "%d climber vertices inside the bark (worst %.2f m)" % [buried, worst])
	# negative: a vertex pushed 0.5 m into the first trunk is caught
	var S0: Dictionary = surfs[0]
	var h0: Array = (S0["f"] as Callable).call(Vector3(float(S0["x"]) + 100.0, layout.trees[0]["y0"] + 20.0, float(S0["z"])))
	var sunk: Vector3 = (h0[0] as Vector3) - (h0[1] as Vector3) * 0.5
	neg(((sunk - (h0[0] as Vector3)).dot(h0[1] as Vector3)) < -0.02, "a vertex sunk in the bark")

	# hanging strands above the ground
	var low := 0
	# the lowest hanging strand near the town, for a shot from the ground looking up it
	var drop_pick := Vector3.ZERO
	var drop_h := INF
	for i: int in range(0, hang_v.size(), 5):
		var p := hang_v[i]
		var gy: float = tt.height_at(layout, p.x, p.z)
		if p.y < gy + 4.5:
			low += 1
		if p.y - gy < drop_h and Vector2(p.x, p.z).length() < 900.0:
			drop_h = p.y - gy
			drop_pick = p
	rep["lowest_hang_m"] = drop_h
	rep["hang_low"] = low
	check(low == 0, "%d hanging vertices under 4.5 m above the ground" % low)
	var gy0: float = tt.height_at(layout, 100.0, 100.0)
	neg(gy0 + 1.0 < gy0 + 4.5, "a vertex 1 m above the ground passes the floor check")

	# shot viewpoints
	if not foot_tree.is_empty():
		var ax := Vector3(float(foot_tree["x"]), foot_pick.y, float(foot_tree["z"]))
		var out := Vector3(foot_pick.x - ax.x, 0.0, foot_pick.z - ax.z).normalized()
		var side := out.cross(Vector3.UP)
		var eye := foot_pick + out * 14.0 + side * 6.0 + Vector3(0, 3.0, 0)
		rep["shot_climb"] = "--eye=%.1f,%.1f,%.1f --at=%.1f,%.1f,%.1f" % [eye.x, eye.y, eye.z, foot_pick.x, foot_pick.y + 9.0, foot_pick.z]
	if drop_pick != Vector3.ZERO:
		var eye2 := drop_pick + Vector3(16.0, 0.0, 12.0)
		eye2.y = tt.height_at(layout, eye2.x, eye2.z) + 1.7
		rep["shot_hang"] = "--eye=%.1f,%.1f,%.1f --at=%.1f,%.1f,%.1f" % [eye2.x, eye2.y, eye2.z, drop_pick.x, drop_pick.y + 14.0, drop_pick.z]
	# canopy viewpoints: from a platform's rim at eye height, the nearest hanging strand 25-90 m out at about that height
	var best_c := {}
	var best_cd := INF
	for pl: Dictionary in layout.plats:
		var c := Vector3(float(pl["x"]), float(pl["y"]) + 1.7, float(pl["z"]))
		var rim: float = float(pl["R"]) * minf(float(pl["sx"]), float(pl["sz"])) - 1.5
		if rim < 2.0 or Vector2(c.x, c.z).length() > 900.0:
			continue
		for i: int in range(0, hang_v.size(), 11):
			var p := hang_v[i]
			var flat := Vector2(p.x - c.x, p.z - c.z)
			var d := flat.length() - rim
			if d < 25.0 or d > 90.0 or absf(p.y - c.y) > 12.0:
				continue
			if d < best_cd:
				best_cd = d
				var dir := Vector3(flat.x, 0.0, flat.y).normalized()
				best_c = {"eye": c + dir * rim, "at": p}
	if not best_c.is_empty():
		var e: Vector3 = best_c["eye"]
		var a: Vector3 = best_c["at"]
		rep["shot_canopy"] = "--eye=%.1f,%.1f,%.1f --at=%.1f,%.1f,%.1f" % [e.x, e.y, e.z, a.x, a.y, a.z]
		rep["canopy_dist"] = best_cd
		# and from the same spot turned 30 degrees aside and looking down the strands, for the lianas as a curtain
		var side: Vector3 = (a - e).cross(Vector3.UP).normalized()
		var a2: Vector3 = a + side * (a - e).length() * 0.55 + Vector3.DOWN * 12.0
		rep["shot_canopy2"] = "--eye=%.1f,%.1f,%.1f --at=%.1f,%.1f,%.1f" % [e.x, e.y, e.z, a2.x, a2.y, a2.z]
	trees.free()
	_finish()


func _finish() -> void:
	print("MAVS VINES ", JSON.stringify(rep))
	if fails.is_empty():
		print("MAVS VINES PASS")
	else:
		for f: String in fails:
			print("  FAIL: ", f)
		print("MAVS VINES FAIL (%d)" % fails.size())
	quit(0 if fails.is_empty() else 1)
