extends SceneTree
## The ways' graph, junction patches, lane routes and the road grade (krator/kways.gd, esper/es_town.gd build_streets,
## krator/kroad_grade.gd; 2026-12-17), headless, each check with a negative beside it:
##   python tools/harness.py lock --lane auto --stall 60 -- godot --headless --path godot --script res://tests/kways_test.gd
##  - a crossing and a T: the graph's nodes and edges; every junction's mouths clear the arms beside them (the negative: mouths
##    at half a width do not); the drawn streets cover each point of a junction once (the negative: the old overlapping strips,
##    twice)
##  - every laid plan under res://data: the graph builds; lane routes between points of one network stay on its carriageways
##    and keep right (the negative: a route with keep_right off does not keep right)
##  - the road grade levels a way across a slope, leaves the ground past its shoulder, a skipped bed and a street alone

const EsTown := preload("res://esper/es_town.gd")
var fails := 0


func _ok(c: bool, msg: String) -> void:
	print(("PASS " if c else "FAIL ") + msg)
	if not c:
		fails += 1


class Flat extends RefCounted:
	var meta := {}
	var slope := Vector2.ZERO
	func height_at(x: float, z: float) -> float:
		return slope.x * x + slope.y * z


func _initialize() -> void:
	_synthetic()
	_plans()
	_grade()
	print("kways: %d failed" % fails)
	quit(1 if fails else 0)


func _ways() -> Array:
	return [
		{"pts": [[-50.0, 0.0], [50.0, 0.0]], "w": 8.0, "cls": "avenue"},
		{"pts": [[0.0, -50.0], [0.0, 50.0]], "w": 6.0, "cls": "street"},
		{"pts": [[30.0, 0.0], [30.0, -40.0]], "w": 5.0, "cls": "side"},
	]


func _synthetic() -> void:
	var G := KWays.graph(_ways())
	var nodes: Array = G["nodes"]
	var deg := {}
	for N: Dictionary in nodes:
		var d := (N["arms"] as Array).size()
		deg[d] = int(deg.get(d, 0)) + 1
	_ok((G["edges"] as Array).size() == 6 and nodes.size() == 7 and int(deg.get(4, 0)) == 1 and int(deg.get(3, 0)) == 1 and int(deg.get(1, 0)) == 5,
		"a crossing and a T: 6 edges, 7 nodes (one of 4 arms, one of 3, five free ends): %d edges, degrees %s" % [(G["edges"] as Array).size(), str(deg)])
	var J := KWays.mouths(G)
	_ok(J.size() == 2, "two junctions (%d)" % J.size())
	_ok(_mouths_clear(J, G, false), "every mouth's corners stand clear of the arms beside it")
	_ok(not _mouths_clear(J, G, true), "(negative) mouths at half a width do not clear them")
	# drawn: how many times the streets' top cover each point of the crossing and the T
	for patches: bool in [true, false]:
		var es: RefCounted = EsTown.new()
		es.set("repo_root", ProjectSettings.globalize_path("res://").path_join("..").simplify_path())
		es.set("ground", Flat.new())
		es.set("laid", {"ways": _ways()})
		es.set("junction_patches", patches)
		var root := Node3D.new()
		es.call("build_streets", root)
		var mi: MeshInstance3D = root.get_node_or_null("Streets")
		var cover := _cover(mi.mesh as ArrayMesh, [Vector2(0, 0), Vector2(30, 0)], 7.0, _ways()) if mi != null else Vector2i(0, 0)
		var jp := int((es.get("stats") as Dictionary).get("junction_patches", 0))
		if patches:
			_ok(jp == 2 and cover.x == 1 and cover.y >= 1, "with patches: 2 patches, the junctions covered once at most (most %d, least %d)" % [cover.x, cover.y])
		else:
			_ok(cover.x >= 2, "(negative) the old strips cover the junctions twice (most %d)" % cover.x)
		root.free()


## each arm's mouth corners outside every other arm's carriageway (but near-straight pairs, which share it)
func _mouths_clear(J: Array, G: Dictionary, halve: bool) -> bool:
	for j_v: Variant in J:
		var p: Vector2 = (j_v as Dictionary)["p"]
		var arms: Array = (j_v as Dictionary)["arms"]
		for A: Dictionary in arms:
			var r := float(A["hw"]) * 0.5 if halve else float(A["r"])
			var dir: Vector2 = A["dir"]
			var left := Vector2(-dir.y, dir.x)
			for c: Vector2 in [p + dir * r + left * float(A["hw"]), p + dir * r - left * float(A["hw"])]:
				for B: Dictionary in arms:
					if B == A or (B["dir"] as Vector2).dot(dir) < KWays.STRAIGHT_COS:
						continue
					var q := Geometry2D.get_closest_point_to_segment(c, p, p + (B["dir"] as Vector2) * 40.0)
					if c.distance_to(q) < float(B["hw"]) - 0.05:
						return false
	return true


## the most and fewest top faces over sample points round each centre (a grid of 0.5 m within `rad`), skirts left out
func _cover(m: ArrayMesh, centres: Array, rad: float, ways: Array) -> Vector2i:
	var a := m.surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var most := 0
	var least := 1 << 20
	for c: Vector2 in centres:
		var x := -rad
		while x <= rad:
			var z := -rad
			while z <= rad:
				var p := c + Vector2(x, z) + Vector2(0.13, 0.07)   # off the mesh's edges (a point on a shared edge is in neither triangle)
				var n := 0
				for t in range(0, I.size(), 3):
					var A := V[I[t]]
					var B := V[I[t + 1]]
					var C := V[I[t + 2]]
					if A.y < 0.02 or B.y < 0.02 or C.y < 0.02:
						continue   # a skirt
					if Geometry2D.point_is_inside_triangle(p, Vector2(A.x, A.z), Vector2(B.x, B.z), Vector2(C.x, C.z)):
						n += 1
				# only points well inside a carriageway count for the least (a hole there is a gap in the street)
				if _off(ways, p, 0.4) <= 0.0:
					least = mini(least, n)
				most = maxi(most, n)
				z += 0.5
			x += 0.5
	return Vector2i(most, least)


func _walk(dir: String, out: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with("-laid.json") or f in ["town-laid.json", "laid.json", "plan.json"]:
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_walk(dir.path_join(d), out)


func _plans() -> void:
	var files: Array = []
	_walk("res://data", files)
	files.sort()
	var plans := 0
	var junctions := 0
	var routes := 0
	var off_road := 0
	var right := 0
	var right_n := 0
	var left_neg := 0
	var empty := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 1217
	for f: String in files:
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(f))
		if not d is Dictionary:
			continue
		var o: Dictionary = d
		if not (o.get("ways") is Array):
			o = o.get("town", {}) if o.get("town") is Dictionary else {}
		var ways: Array = o.get("ways", [])
		if ways.size() < 2:
			continue
		plans += 1
		var G := KWays.graph(ways)
		junctions += KWays.mouths(G).size()
		var edges: Array = G["edges"]
		var comp := _components(G)
		for k in 6:
			var ea: Dictionary = edges[rng.randi() % edges.size()]
			var eb: Dictionary = edges[rng.randi() % edges.size()]
			var pa := KWays._at(ea["pts"], float(ea["len"]) * 0.5)
			var pb := KWays._at(eb["pts"], float(eb["len"]) * 0.5)
			var path := KWays.route(G, pa, pb)
			if int(comp[int(ea["a"])]) != int(comp[int(eb["a"])]) or pa.distance_to(pb) < 1.0:
				continue   # (another network, or the same point: nothing to travel)
			routes += 1
			if path.size() < 2:
				empty += 1
				continue
			for q in path:
				if _off(ways, q) > 0.6:
					off_road += 1
			var rr := _right_share(ways, path)
			right += rr.x
			right_n += rr.y
			var neg := _right_share(ways, KWays.route(G, pa, pb, false))
			left_neg += neg.x
	_ok(plans > 5 and junctions > 50, "the graph builds on every laid plan (%d plans, %d junctions)" % [plans, junctions])
	_ok(routes > 20 and empty == 0, "every route within one network is found (%d routes, %d empty)" % [routes, empty])
	_ok(off_road == 0, "every lane point stands on a carriageway (%d off)" % off_road)
	_ok(right_n > 0 and float(right) / right_n > 0.95, "the lanes keep right (%d of %d samples on wide ways)" % [right, right_n])
	_ok(left_neg < right / 4, "(negative) with keep_right off they do not (%d on the right)" % left_neg)
	var f2 := KWays.Follower.new(PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(10, 10)]))
	var r1 := f2.advance(15.0)
	var r2 := f2.advance(100.0)
	_ok((r1["p"] as Vector2).distance_to(Vector2(10, 5)) < 1e-3 and bool(r2["done"]) and (r2["p"] as Vector2).distance_to(Vector2(10, 10)) < 1e-3,
		"a follower 15 m along stands at (10, 5) and ends at the path's end")


func _components(G: Dictionary) -> Dictionary:
	var comp := {}
	var nodes: Array = G["nodes"]
	var edges: Array = G["edges"]
	var c := 0
	for n in nodes.size():
		if comp.has(n):
			continue
		var stack := [n]
		comp[n] = c
		while not stack.is_empty():
			var u: int = stack.pop_back()
			for a_v: Variant in ((nodes[u] as Dictionary)["arms"] as Array):
				var ed: Dictionary = edges[int((a_v as Array)[0])]
				for v: int in [int(ed["a"]), int(ed["b"])]:
					if not comp.has(v):
						comp[v] = c
						stack.append(v)
		c += 1
	return comp


## how far a point stands outside every way's carriageway (0 on one)
func _off(ways: Array, q: Vector2, inset := 0.0) -> float:
	var best := INF
	for w_v: Variant in ways:
		var w: Dictionary = w_v
		var pts: Array = w["pts"]
		for k in range(1, pts.size()):
			var a := Vector2(float(pts[k - 1][0]), float(pts[k - 1][1]))
			var b := Vector2(float(pts[k][0]), float(pts[k][1]))
			var d := q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b)) - float(w.get("w", 5.0)) * 0.5 + inset
			best = minf(best, d)
	return maxf(best, 0.0)


## of the path's points on ways 4 m or wider, away from their ends, how many stand right of the nearest way's line as the path
## travels: (right, counted)
func _right_share(ways: Array, path: PackedVector2Array) -> Vector2i:
	var r := 0
	var n := 0
	for i in range(1, path.size() - 1):
		var q := path[i]
		var t := (path[i + 1] - path[i - 1]).normalized()
		var best := INF
		var side := 0.0
		var wide := false
		for w_v: Variant in ways:
			var w: Dictionary = w_v
			var pts: Array = w["pts"]
			for k in range(1, pts.size()):
				var a := Vector2(float(pts[k - 1][0]), float(pts[k - 1][1]))
				var b := Vector2(float(pts[k][0]), float(pts[k][1]))
				var c := Geometry2D.get_closest_point_to_segment(q, a, b)
				var d := q.distance_to(c)
				if d < best:
					best = d
					side = (q - c).dot(Vector2(t.y, -t.x))
					wide = float(w.get("w", 5.0)) >= 4.0 and c.distance_to(a) > 8.0 and c.distance_to(b) > 8.0 and absf((b - a).normalized().dot(t)) > 0.9
		if wide and best > 0.2:
			n += 1
			if side > 0.0:
				r += 1
	return Vector2i(r, n)


func _grade() -> void:
	var ways := [{"pts": [[-40.0, 0.0], [40.0, 0.0]], "w": 8.0, "cls": "avenue"}, {"pts": [[-40.0, 60.0], [40.0, 60.0]], "w": 8.0, "cls": "street"}]
	var g := func(x: float, z: float) -> float: return 0.2 * z + 0.02 * x
	var skip := func(x: float, _z: float) -> bool: return x > 10.0 and x < 14.0
	var R := KRoadGrade.build(ways, g, {"skip": skip})
	var across := 0.0
	for z: float in [-3.5, -2.0, 0.0, 2.0, 3.5]:
		across = maxf(across, absf(KRoadGrade.apply(R, -20.0, z, g.call(-20.0, z)) - KRoadGrade.apply(R, -20.0, 0.0, g.call(-20.0, 0.0))))
	_ok(across < 0.01, "the grade levels the avenue across a 20%% slope (%.3f m)" % across)
	var before := absf(float(g.call(-20.0, 3.5)) - float(g.call(-20.0, -3.5)))
	_ok(before > 1.0, "(negative) the slope itself falls %.2f m across it" % before)
	_ok(absf(KRoadGrade.apply(R, -20.0, 7.5, g.call(-20.0, 7.5)) - float(g.call(-20.0, 7.5))) < 1e-5, "past the shoulder the ground is its own")
	_ok(absf(KRoadGrade.apply(R, 12.0, 3.0, g.call(12.0, 3.0)) - float(g.call(12.0, 3.0))) < 1e-5, "a skipped bed (a bridge's river) is left alone")
	_ok(absf(KRoadGrade.apply(R, 0.0, 63.0, g.call(0.0, 63.0)) - float(g.call(0.0, 63.0))) < 1e-5, "a street is left alone (avenues and mains only)")
	_ok(KRoadGrade.hits(R, -10, -10, 10, 10) and not KRoadGrade.hits(R, 200, 200, 210, 210), "the box test finds the grade and misses far ground")
	# two avenues meeting end to end on a 30 % climb (Erehwon's east bluff switchback into the next avenue): one level at the
	# joint, and the line's own ground kept up to its ends
	var climb := [{"pts": [[-40.0, 100.0], [0.0, 100.0]], "w": 6.0, "cls": "avenue"}, {"pts": [[0.0, 100.0], [40.0, 100.0]], "w": 6.0, "cls": "avenue"}]
	var g2 := func(x: float, _z: float) -> float: return 0.3 * x
	var R2 := KRoadGrade.build(climb, g2)
	var step := absf(KRoadGrade.apply(R2, 0.3, 100.0, g2.call(0.3, 100.0)) - KRoadGrade.apply(R2, -0.3, 100.0, g2.call(-0.3, 100.0)))
	_ok(step < 0.25, "two avenues meeting on a 30%% climb take one level at the joint (step %.3f m)" % step)
	var one_sided := (0.3 * (0.0 + 4.0 + 8.0 + 12.0) - 0.3 * (0.0 - 4.0 - 8.0 - 12.0)) / 4.0
	_ok(one_sided > 1.0, "(negative) a one-sided window at each end would leave a %.2f m step there" % one_sided)
	var end_off := absf(KRoadGrade.apply(R2, -38.0, 100.0, g2.call(-38.0, 100.0)) - float(g2.call(-38.0, 100.0)))
	_ok(end_off < 0.01, "near a way's end the level is the line's own ground (%.3f m off)" % end_off)
