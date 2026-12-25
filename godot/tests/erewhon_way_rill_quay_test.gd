extends SceneTree
## Erehwon (2026-12-25): the golden way can be climbed from the avenue to the palace, the rill keeps off every lot and goes
## under the streets, and the boats moored at the quays float.
##   python3 tools/harness.py lock --desc "erewhon way, rill, quays" --lane auto --stall 60 -- \
##     godot --headless --path godot --script res://tests/erewhon_way_rill_quay_test.gd
## Each is measured on what the town draws and collides: the rill's own water triangles against the lots' footprints, the
## boats' own vertices in the kit piece against the lake, and a body with the player's own capsule walked up the way, over the
## bridges and on to the quays, its feet held against what is drawn under them. Every measure is also run on the plan as it
## stood before (OLD_*), where it has to find the fault.

const PLAYER_STEP := 0.1            # metres a step: the walker's 6 m/s at 60 ticks
const LAKE := -520.0
const WALK := 3.9                   # how far the rill's walks reach from its middle
## the way as it is drawn, measured on the pack's mesh (kits/xanadu-citadel.glb xa_cit_golden_way__v0), in the piece's frame:
## [x0, x1, z0, z1, floor y at x0, floor y at x1], its foot's floors and its lanes from the gate court up to the balcony
const WAY_FLOORS := [
	[-4.5, 4.5, -5.6, 0.0, 0.45, 0.45], [-7.4, 7.4, 0.1, 1.8, 0.45, 0.45], [7.5, 12.0, -2.9, 1.8, 0.45, 0.45],
	[13.0, 14.84, -2.9, 0.3, 0.45, 0.45], [14.84, 19.96, -2.9, 0.3, 0.45, 3.223], [19.96, 23.82, -2.9, 0.3, 3.223, 3.223],
	[23.82, 29.26, -2.9, 0.3, 3.223, 6.169], [29.26, 33.12, -2.9, 0.3, 6.169, 6.169], [33.12, 38.56, -2.9, 0.3, 6.169, 9.115],
	[38.56, 42.42, -2.9, 0.3, 9.115, 9.115], [42.42, 47.86, -2.9, 0.3, 9.115, 12.061], [48.1, 50.3, -2.9, 4.3, 12.061, 12.061],
	[42.4, 48.16, 1.1, 4.3, 15.181, 12.061], [38.92, 42.4, 1.1, 4.3, 15.181, 15.181], [33.16, 38.92, 1.1, 4.3, 18.3, 15.181],
	[12.1, 33.1, 1.1, 4.3, 18.3, 18.3], [-7.3, 12.0, 2.3, 4.3, 18.3, 18.3], [-46.8, -9.8, -2.9, 0.2, 0.45, 0.45],
]
## the climb through it, foot to terrace, and the floor's height at each point
const WAY_CLIMB := [
	[0.0, -3.0, 0.45], [0.0, 1.0, 0.45], [9.4, 1.0, 0.45], [11.0, -1.3, 0.45], [21.9, -1.3, 3.223], [31.2, -1.3, 6.169],
	[40.5, -1.3, 9.115], [49.1, -1.3, 12.061], [48.9, 1.9, 12.061], [47.0, 2.5, NAN], [40.6, 2.6, 15.181], [31.0, 2.7, 18.3],
	[12.0, 2.9, 18.3], [5.0, 4.3, 18.3], [0.0, 6.4, 18.3],
]
## the two workshops beside the rill have the ground for a floor and stand open in front: their walls in the piece's frame, [x0, x1, z0, z1]
const WORKSHOPS := {"er.lot.52": [-4.5, 4.5, -3.5, 3.5], "er.lot.55": [-8.0, 8.0, -5.3, 1.7]}
## the plan before 2026-12-25: the way end on to its slope, the rill's line, the quays' seat
const OLD_WAY := {"x": 0.0, "z": 255.0, "ry": PI / 2.0, "y": -495.75}
const OLD_RILL := [[285.0, 310.0], [255.0, 210.0], [220.0, 100.0], [200.0, 0.0], [192.0, -125.0]]
const OLD_QUAY_Y := -517.8

var fails := 0
var passes := 0
var frame := 0
var scene: Node3D = null
var town: RefCounted = null
var ground: RefCounted = null
var lots := {}                       # id -> the lot as the town seats it
var jobs: Array = []                 # walks still to do: {label, pts: [Vector2], y: [float or NAN], over: a water}
var body: CharacterBody3D = null
var vel_y := 0.0
var drawn: Plan = null               # what is drawn to walk on: streets, bridges, the terrace, the pieces walked through


## triangles seen from above, kept in 2 m cells
class Plan:
	var T := PackedVector3Array()
	var cells := {}

	func add(more: PackedVector3Array) -> void:
		var i := T.size()
		T.append_array(more)
		while i < T.size():
			var r := Rect2(T[i].x, T[i].z, 0.0, 0.0).expand(Vector2(T[i + 1].x, T[i + 1].z)).expand(Vector2(T[i + 2].x, T[i + 2].z))
			for a in range(floori(r.position.x * 0.5), floori(r.end.x * 0.5) + 1):
				for b in range(floori(r.position.y * 0.5), floori(r.end.y * 0.5) + 1):
					var k := Vector2i(a, b)
					if not cells.has(k):
						cells[k] = PackedInt32Array()
					cells[k].append(i)
			i += 3

	## the heights of its surfaces at a point
	func at(x: float, z: float) -> PackedFloat32Array:
		var out := PackedFloat32Array()
		var p := Vector2(x, z)
		for i: int in cells.get(Vector2i(floori(x * 0.5), floori(z * 0.5)), PackedInt32Array()):
			var a := Vector2(T[i].x, T[i].z)
			var b := Vector2(T[i + 1].x, T[i + 1].z)
			var c := Vector2(T[i + 2].x, T[i + 2].z)
			var den := (b - a).cross(c - a)
			if absf(den) < 1e-9:
				continue
			var u := (p - a).cross(c - a) / den
			var v := (b - a).cross(p - a) / den
			if u >= -1e-5 and v >= -1e-5 and u + v <= 1.00001:
				out.append(T[i].y + u * (T[i + 1].y - T[i].y) + v * (T[i + 2].y - T[i].y))
		return out

	## the highest there, no higher than `under` (NAN where there is none)
	func top(x: float, z: float, under := INF) -> float:
		var best := NAN
		for y: float in at(x, z):
			if y <= under and (is_nan(best) or y > best):
				best = y
		return best


func ok(label: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("PASS  " if good else "FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://erewhon.tscn") as PackedScene).instantiate() as Node3D
	scene.set("enable_crowd", false)
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame < 4:
		return false
	if frame == 4:
		print("built in %.1f s" % (Time.get_ticks_msec() / 1000.0))
		town = scene.get("town")
		ground = scene.get("ground")
		for L_v: Variant in (town.call("_plan_lots") as Array):
			lots[str((L_v as Dictionary)["id"])] = L_v
		drawn = Plan.new()
		for nm: String in ["Streets", "GoldenWayTerrace", "PalaceGateStair", "RillBridges", "RillWalks"]:
			drawn.add(_tris(nm, scene.get("town_root")))
		for id: String in ["er.lot.3", "er.lot.10", "er.lot.23", "er.lot.24"]:
			drawn.add(_piece(lots[id]))
		_check_way()
		_check_gate()
		_check_rill()
		_check_quays()
		_check_routes()
		body = (scene.get("walker") as CharacterBody3D).duplicate()
		body.name = "TestWalker"
		root.add_child(body)
		return false
	if not jobs.is_empty():
		_walk(jobs.pop_front())
		return false
	print("\n=== EREHWON WAY, RILL AND QUAYS: %d passed, %d failed ===  (%.1f s)" % [passes, fails, Time.get_ticks_msec() / 1000.0])
	quit(0 if fails == 0 else 1)
	return true


# ------------------------------------------------------------------------------------------------------------ frames
func _world(L: Dictionary, u: float, v: float) -> Vector2:
	var c := cos(float(L["ry"]))
	var s := sin(float(L["ry"]))
	return Vector2(float(L["x"]) + u * c + v * s, float(L["z"]) - u * s + v * c)


func _rect(L: Dictionary) -> PackedVector2Array:
	var hw := float(L["w"]) * 0.5
	var hd := float(L["d"]) * 0.5
	return PackedVector2Array([_world(L, -hw, -hd), _world(L, hw, -hd), _world(L, hw, hd), _world(L, -hw, hd)])


func _ground_at(q: Vector2) -> float:
	return float(ground.call("height_at", q.x, q.y))


## the triangles of a node's meshes in the world
func _tris(node_name: String, at: Node) -> PackedVector3Array:
	var out := PackedVector3Array()
	var node := at.find_child(node_name, true, false)
	if node == null:
		return out
	for mi_v: Node in ([node] if node is MeshInstance3D else []) + node.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		if mi.mesh != null:
			out.append_array((mi.global_transform if mi.is_inside_tree() else mi.transform) * mi.mesh.get_faces())
	return out


## a lot's kit piece as the town draws it
func _piece(L: Dictionary) -> PackedVector3Array:
	var out := PackedVector3Array()
	var xf := Transform3D(Basis(Vector3.UP, float(L["ry"])), Vector3(float(L["x"]), float(L["y"]), float(L["z"])))
	for s_v: Variant in ((town.get("city").get("protos") as Dictionary)["%s:%s#0" % [str(L.get("kit", "xanadu")), str(L["key"])]]["surfaces"] as Array):
		var A: Array = (s_v as Dictionary)["arrays"]
		var V: PackedVector3Array = xf * (A[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		if A[Mesh.ARRAY_INDEX] is PackedInt32Array and not (A[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
			for i: int in (A[Mesh.ARRAY_INDEX] as PackedInt32Array):
				out.append(V[i])
		else:
			out.append_array(V)
	return out


# ------------------------------------------------------------------------------------------------------------ the golden way
## how deep the ground stands over the way's own floors (m, the worst; 0 where every floor is clear of it)
func _buried(L: Dictionary) -> float:
	var worst := 0.0
	for F: Array in WAY_FLOORS:
		for i in range(5):
			for j in range(4):
				var t := (float(i) + 0.5) / 5.0
				var q := _world(L, lerpf(float(F[0]), float(F[1]), t), lerpf(float(F[2]), float(F[3]), (float(j) + 0.5) / 4.0))
				worst = maxf(worst, _ground_at(q) - (float(L["y"]) + lerpf(float(F[4]), float(F[5]), t)))
	return worst


## the way's foot and its balcony against the ground they open on: [the step up from the ground before its foot, the step from
## its balcony to the ground of the side it opens on]
func _ends(L: Dictionary) -> Array:
	return [float(L["y"]) + 0.45 - _ground_at(_world(L, 0.0, -9.0)), _ground_at(_world(L, 0.0, 9.5)) - (float(L["y"]) + 18.3)]


func _check_way() -> void:
	var L: Dictionary = lots["er.lot.3"]
	var palace: Dictionary = lots["er.lot.0"]
	var foot := _world(L, 0.0, 0.0)
	var top := _world(L, 0.0, 9.5)
	var to_palace := Vector2(float(palace["x"]), float(palace["z"])) - foot
	ok("the golden way opens at its top towards the palace", (top - foot).normalized().dot(to_palace.normalized()) > 0.9,
		"its high side faces %s" % str((top - foot).normalized().snapped(Vector2(0.01, 0.01))))
	var bur := _buried(L)
	ok("no ground stands over the golden way's floors", bur < 0.02, "the worst %.2f m" % bur)
	var E := _ends(L)
	ok("the golden way stands between its two grounds", float(E[0]) > -0.05 and float(E[0]) < 0.42 and absf(float(E[1])) < 0.42,
		"a step of %.2f m at its foot, %.2f m at its balcony" % [float(E[0]), float(E[1])])
	var OE := _ends(OLD_WAY)
	ok("  (and as it stood before, both are found wrong)", _buried(OLD_WAY) > 1.0 and (absf(float(OE[0])) > 1.0 or absf(float(OE[1])) > 1.0),
		"buried %.2f m, steps %.2f and %.2f m" % [_buried(OLD_WAY), float(OE[0]), float(OE[1])])
	# the climb: up the avenue, through the palace gate, up the way, over the terrace to the palace plaza; and down again
	var pts: Array = [Vector2(0.0, 172.0), Vector2(0.0, 196.0), Vector2(0.0, 214.0), Vector2(0.0, 226.0)]
	var ys: Array = [NAN, NAN, NAN, NAN]
	for P: Array in WAY_CLIMB:
		pts.append(_world(L, float(P[0]), float(P[1])))
		ys.append(float(L["y"]) + float(P[2]))
	pts.append_array([Vector2(0.0, 252.0), Vector2(0.0, 285.0), Vector2(0.0, 312.0)])
	ys.append_array([NAN, NAN, _ground_at(Vector2(0.0, 312.0))])
	jobs.append({"label": "the player climbs from the avenue up the golden way to the palace", "pts": pts, "y": ys})
	var back := pts.duplicate()
	back.reverse()
	var yb := ys.duplicate()
	yb.reverse()
	jobs.append({"label": "and comes down it again to the avenue", "pts": back, "y": yb})


## the palace gate before it: its passage is clear from side to side, and its wall-walk's own stair can still be climbed
func _check_gate() -> void:
	var L: Dictionary = lots["er.lot.10"]
	for o: float in [-2.6, 2.6]:
		jobs.append({"label": "the player walks through the palace gate %.1f m off its middle" % o, "pts": [Vector2(o, 190.0), Vector2(o, 205.0), Vector2(o, 220.0)],
			"y": [NAN, NAN, NAN]})
	# (its frame: the piece's front is to the lake, so the palace side is -v)
	var y := float(L["y"])
	var pts: Array = [_world(L, -2.4, -9.6)]
	var ys: Array = [NAN]
	for P: Array in [[-3.6, -7.8, NAN], [-13.8, -7.7, y + 5.98], [-13.8, -5.9, y + 5.98], [-4.6, -5.9, y + 11.6], [-4.6, -2.0, y + 11.6]]:
		pts.append(_world(L, float(P[0]), float(P[1])))
		ys.append(float(P[2]))
	# (its door on to the walk stands shut like every door of the town: opened here as the player's key does)
	var opened := 0
	for e_v: Variant in ((town.get("city_root") as Node).get_meta("door_rig") as Dictionary)["doors"]:
		var e: Dictionary = e_v
		if str(e["id"]).begins_with("er.lot.10_d"):
			e["open"] = 1.0
			e["target"] = 1.0
			KratorKitDoors._pose_entry(e)
			opened += 1
	ok("the gate has its doors", opened > 0, "%d" % opened)
	jobs.append({"label": "and climbs its own stair to the wall-walk", "pts": pts, "y": ys})


# ------------------------------------------------------------------------------------------------------------ the rill
func _box2(tri: PackedVector2Array) -> Rect2:
	return Rect2(tri[0], Vector2.ZERO).expand(tri[1]).expand(tri[2])


## the lots that triangles lie over in plan, each with the area over it (m2)
func _over_lots(T: PackedVector3Array) -> Dictionary:
	var out := {}
	for id: String in lots.keys():
		var R := _rect(lots[id])
		var bb := Rect2(R[0], Vector2.ZERO).expand(R[1]).expand(R[2]).expand(R[3])
		var area := 0.0
		for i in range(0, T.size(), 3):
			var t := PackedVector2Array([Vector2(T[i].x, T[i].z), Vector2(T[i + 1].x, T[i + 1].z), Vector2(T[i + 2].x, T[i + 2].z)])
			if not bb.intersects(_box2(t)):
				continue
			for P: PackedVector2Array in Geometry2D.intersect_polygons(t, R):
				area += absf(_area(P))
		if area > 0.001:
			out[id] = area
	return out


func _area(P: PackedVector2Array) -> float:
	var a := 0.0
	for i in range(P.size()):
		a += P[i].cross(P[(i + 1) % P.size()])
	return a * 0.5


## the streets a water crosses: for each where, the way's own axis and how far along it
func _crossings(W: Plan) -> Array:
	var out: Array = []
	var ways: Array = (town.get("laid") as Dictionary).get("ways", [])
	for wi in range(ways.size()):
		var pts: Array = ways[wi]["pts"]
		var run: Array = []                      # consecutive wet points along the axis
		var s0 := 0.0
		for i in range(pts.size() - 1):
			var a := Vector2(float(pts[i][0]), float(pts[i][1]))
			var b := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
			var n := int(ceil(a.distance_to(b) / 0.5))
			for k in range(n):
				var q := a.lerp(b, float(k) / n)
				var wet := not is_nan(W.top(q.x, q.y))
				if wet:
					run.append([q, s0 + a.distance_to(q)])
				if not run.is_empty() and (not wet or (i == pts.size() - 2 and k == n - 1)):
					out.append({"way": wi, "p": ((run[0][0] as Vector2) + (run[-1][0] as Vector2)) * 0.5, "s": (float(run[0][1]) + float(run[-1][1])) * 0.5,
						"dir": (b - a).normalized(), "w": float(ways[wi]["w"])})
					run = []
			s0 += a.distance_to(b)
	return out


## the point `s` metres along a way, `o` metres to the side of it
func _along(wi: int, s: float, o: float) -> Vector2:
	var pts: Array = (town.get("laid") as Dictionary)["ways"][wi]["pts"]
	var q := Vector2.ZERO
	for i in range(pts.size() - 1):
		var a := Vector2(float(pts[i][0]), float(pts[i][1]))
		var b := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
		var d := (b - a).normalized()
		q = a + d * clampf(s, 0.0, a.distance_to(b)) + Vector2(-d.y, d.x) * o
		if s <= a.distance_to(b):
			break
		s -= a.distance_to(b)
	return q


func _check_rill() -> void:
	var T := _tris("AlphRill", scene.get("water_root"))
	ok("the rill's water is drawn", T.size() > 300, "%d triangles" % (T.size() / 3))
	var wet := _over_lots(T)
	var say: Array = []
	for id: String in wet.keys():
		say.append("%s %s %.1f m2" % [id, str(lots[id]["key"]), float(wet[id])])
	ok("no lot has the rill's water over its floor", wet.is_empty(), "%d lots: %s" % [wet.size(), ", ".join(say)] if not wet.is_empty() else "%d lots" % lots.size())
	var tmp := Node3D.new()
	ground.call("_ribbon", tmp, "OldRill", OLD_RILL.map(func(p: Array) -> Array: return [p[0], p[1], _ground_at(Vector2(p[0], p[1]))]),
		4.2, 0.14, Color.BLACK, Color.BLACK)
	var old := _over_lots(_tris("OldRill", tmp))
	tmp.free()
	ok("  (and its line before is found over the smithy and the reeling house)", old.has("er.lot.52") and old.has("er.lot.55"), ", ".join(old.keys()))
	var walks := _tris("RillWalks", scene.get("town_root"))
	var on := _over_lots(walks)
	ok("nor do its walks lie over one", walks.size() > 0 and on.is_empty(), "%d triangles, over %s" % [walks.size() / 3, str(on.keys())])
	for id: String in WORKSHOPS.keys():
		var L: Dictionary = lots[id]
		var R: Array = WORKSHOPS[id]
		var lo := INF
		var hi := -INF
		for i in range(9):
			for j in range(9):
				var g := _ground_at(_world(L, lerpf(float(R[0]), float(R[1]), i / 8.0), lerpf(float(R[2]), float(R[3]), j / 8.0))) - float(L["y"])
				lo = minf(lo, g)
				hi = maxf(hi, g)
		ok("%s %s stands clear on its yard" % [id, str(L["key"])], lo > -0.1 and hi < 0.13, "the ground %.2f to %.2f m over its floor" % [lo, hi])
	# from the street over the rill to the smithy's gate (the 3 m gap in the middle of its yard's fence; the town collides the
	# building itself as one box, 0.92 of its footprint, as every ordinary lot), which is no step up or down from the path
	var sm: Dictionary = lots["er.lot.52"]
	var to_gate: Array = [_world(sm, 0.0, 26.5), _world(sm, 0.0, 15.0), _world(sm, 0.0, 8.2)]
	jobs.append({"label": "the player walks over the rill to the smithy's gate", "pts": to_gate, "y": [NAN, NAN, float(sm["y"])]})
	var from_gate := to_gate.duplicate()
	from_gate.reverse()
	jobs.append({"label": "and back from it to the street", "pts": from_gate, "y": [NAN, NAN, NAN]})
	# what stands in it: the works' stations and hero props
	var W := Plan.new()
	W.add(T)
	var in_it: Array = []
	for n: Node in (scene.get("works_root") as Node).get_children() if scene.get("works_root") is Node else []:
		if n is Node3D:
			var p := (n as Node3D).global_position
			for o: Vector2 in [Vector2.ZERO, Vector2(1.8, 0.0), Vector2(-1.8, 0.0), Vector2(0.0, 1.8), Vector2(0.0, -1.8)]:
				if not is_nan(W.top(p.x + o.x, p.z + o.y)):
					in_it.append(String(n.name))
					break
	ok("nothing of the works stands in it", in_it.is_empty(), ", ".join(in_it))
	# under the streets: where it crosses a way, the street is whole over it and the water runs below, and people cross dry
	var S := Plan.new()
	S.add(_tris("Streets", scene.get("town_root")))
	var X := _crossings(W)
	var wide := X.filter(func(c: Dictionary) -> bool: return float(c["w"]) > 8.0)
	ok("the rill crosses three avenues", wide.size() == 3, "%d crossings: %s" % [X.size(), ", ".join(X.map(func(c: Dictionary) -> String: return "way %d at %s" % [int(c["way"]), str((c["p"] as Vector2).snapped(Vector2(0.1, 0.1)))]))])
	for c: Dictionary in X:
		var p: Vector2 = c["p"]
		var d: Vector2 = c["dir"]
		var side := Vector2(-d.y, d.x)
		var clear := INF
		var bare := 0
		for i in range(-6, 7):
			for j in range(-8, 9):
				var q := p + side * (float(i) / 6.0 * (float(c["w"]) * 0.5 - 0.1)) + d * (float(j) * 0.4)
				var wy := W.top(q.x, q.y)
				if is_nan(wy):
					continue
				var sy := S.top(q.x, q.y)
				if is_nan(sy):
					bare += 1
				else:
					clear = minf(clear, sy - wy)
		var wi := int(c["way"])
		ok("the rill runs under way %d" % wi, bare == 0 and clear > 0.5, "the street %.2f m over its water, %d points with no street" % [clear, bare])
		var pts: Array = (town.get("laid") as Dictionary)["ways"][wi]["pts"]
		var whole := 0.0
		for i in range(pts.size() - 1):
			whole += Vector2(float(pts[i][0]), float(pts[i][1])).distance_to(Vector2(float(pts[i + 1][0]), float(pts[i + 1][1])))
		for k: float in [-0.3, 0.3]:
			var line: Array = []
			for s: float in [-14.0, -7.0, 0.0, 7.0, 14.0]:
				line.append(_along(wi, clampf(float(c["s"]) + s, 0.4, whole - 0.4), float(c["w"]) * k))
			jobs.append({"label": "the player crosses it on way %d, %s" % [wi, "on the left" if k < 0.0 else "on the right"], "pts": line, "y": [NAN, NAN, NAN, NAN, NAN], "over": W})


# ------------------------------------------------------------------------------------------------------------ the quays
## the boats of a kit piece: what it has beyond the quay's own face (its posts at 3.9 m): [the hulls' lowest, their decks' height]
func _boats(pid: String) -> Array:
	var lo := INF
	var deck := -INF
	for s_v: Variant in ((town.get("city").get("protos") as Dictionary)[pid]["surfaces"] as Array):
		for v: Vector3 in ((s_v as Dictionary)["arrays"] as Array)[Mesh.ARRAY_VERTEX]:
			if v.z > 4.4:
				lo = minf(lo, v.y)
				if v.y < 1.0:            # the masts stand higher
					deck = maxf(deck, v.y)
	return [lo, deck]


func _afloat(b: Array, y: float) -> bool:
	return y + float(b[0]) < LAKE - 0.1 and y + float(b[1]) > LAKE + 0.2 and y + float(b[1]) < LAKE + 1.0


func _check_quays() -> void:
	var b := _boats("xanadu:xa_quay#0")
	for id: String in ["er.lot.23", "er.lot.24"]:
		var L: Dictionary = lots[id]
		var bed := -INF
		for u: float in [-9.0, -7.0, 0.0, 7.0, 9.0]:
			for v: float in [5.0, 7.0, 9.0]:
				bed = maxf(bed, _ground_at(_world(L, u, v)))
		ok("the boats at quay %s float" % id, _afloat(b, float(L["y"])) and bed < LAKE + float(b[0]),
			"their hulls %.2f m under the lake, their gunwales %.2f m over it, its bed %.2f m down" % [LAKE - float(L["y"]) - float(b[0]), float(L["y"]) + float(b[1]) - LAKE, LAKE - bed])
		var over := 0.0
		for u: float in [-11.5, -6.0, 0.0, 6.0, 11.5]:
			for v: float in [-3.4, 0.0, 3.4]:
				over = maxf(over, _ground_at(_world(L, u, v)) - (float(L["y"]) + 1.1))
		ok("no ground stands over quay %s's deck" % id, over <= 0.0, "%.2f m" % over)
		# from the promenade down onto its deck between the barrels and the sacks, and along its edge
		var y := float(L["y"]) + 1.18
		jobs.append({"label": "the player walks from the promenade onto quay %s" % id,
			"pts": [Vector2(float(L["x"]) - 0.35, float(L["z"]) + 23.0), _world(L, 0.35, -7.0), _world(L, 0.35, -2.0), _world(L, 0.35, 1.0), _world(L, 8.0, 1.6), _world(L, -9.0, 1.6)],
			"y": [NAN, NAN, y, y, y, y]})
	ok("  (and seated as before they are found in the air)", not _afloat(b, OLD_QUAY_Y), "hulls %.2f m over the lake" % (OLD_QUAY_Y + float(b[0]) - LAKE))


# ------------------------------------------------------------------------------------------------------------ the townspeople's routes
## the sim's walkers follow its nav graph on the scene's own heights: no step in a route a stair could not take, and no water.
## [the worst step in half a metre, where, how many half metres are in the water]
func _route(R: Array, i0: int, i1: int, W: Plan) -> Array:
	var worst := 0.0
	var at := Vector2.ZERO
	var wet := 0
	for i in range(i0, i1):
		var a: Vector2 = R[i]
		var b: Vector2 = R[i + 1]
		var n := maxi(1, int(ceil(a.distance_to(b) / 0.5)))
		var h0 := float(scene.call("height_at", a.x, a.y))
		for k in range(1, n + 1):
			var q := a.lerp(b, float(k) / n)
			var h := float(scene.call("height_at", q.x, q.y))
			if absf(h - h0) > worst:
				worst = absf(h - h0)
				at = q
			h0 = h
			var wy := W.top(q.x, q.y)
			if not is_nan(wy) and h < wy + 0.3:
				wet += 1
	return [worst, at, wet]


func _check_routes() -> void:
	var sim: Node = scene.get("sim")
	var W := Plan.new()
	W.add(_tris("AlphRill", scene.get("water_root")))
	var worst := 0.0
	var at := Vector2.ZERO
	var wet := 0
	var hubs := [Vector2(0.0, 150.0), Vector2(0.0, 300.0), Vector2(-160.0, -30.0), Vector2(196.0, -50.0), Vector2(240.0, 60.0), Vector2(170.0, 130.0), Vector2(280.0, 280.0)]
	for a: Vector2 in hubs:
		for b: Vector2 in hubs:
			if a != b:
				var R: Array = sim.call("find_route", a, b)
				var M := _route(R, 1, R.size() - 2, W)      # from the graph's first node to its last (the ends lie where a lot's door is)
				if float(M[0]) > worst:
					worst = M[0]
					at = M[1]
				wet += int(M[2])
	ok("the townspeople's routes have no cliff in them", worst < 0.65, "the worst step %.2f m in half a metre, at %s" % [worst, str(at.snapped(Vector2(0.1, 0.1)))])
	ok("and cross the rill only on its bridges", wet == 0, "%d half-metres in the water" % wet)
	# from every door on the rill's side of the town to the market, and from the citadel's down the way to it
	var places: Dictionary = sim.get("places")
	var bad: Array = []
	var n := 0
	for id: String in lots.keys():
		var up := float(lots[id]["z"]) > 230.0 and absf(float(lots[id]["x"])) < 100.0
		if not places.has(id) or not (up or float(lots[id]["x"]) > 150.0) or float(lots[id]["z"]) < -300.0:
			continue
		n += 1
		var R: Array = sim.call("find_route", places[id]["door"], Vector2(0.0, 45.0))
		var M := _route(R, 0, R.size() - 1, W)
		if int(M[2]) > 0 or (up and float(M[0]) > 0.65):
			bad.append("%s %s: %d in the water, a step of %.2f at %s" % [id, str(lots[id]["key"]), int(M[2]), float(M[0]), str((M[1] as Vector2).snapped(Vector2(0.1, 0.1)))])
	ok("every door by the rill and in the citadel has a dry way to the market", n > 20 and bad.is_empty(), "%d doors; %s" % [n, "; ".join(bad.slice(0, 6))])
	# a house close to the rill may have its door on the rill's own walk (where somebody can stand there, if not on the bank)
	var rill: RefCounted = (scene.get("town") as RefCounted).get("rill")
	var stones: Vector2 = rill.get("walk")
	var off: Array = []
	n = 0
	for id: String in lots.keys():
		var d: Vector2 = places[id]["door"] if places.has(id) else Vector2.ZERO
		var N: Array = rill.call("_near", d.x, d.y)
		if N.is_empty():
			continue
		n += 1
		var row: Dictionary = rill.call("_row", N[0])
		var q: Vector2 = (row["p"] as Vector2) + (row["d"] as Vector2) * (stones.x + stones.y) * 0.5 * signf(float(N[1]))
		var R: Array = sim.call("find_route", q, Vector2(0.0, 45.0))
		var M := _route(R, 0, R.size() - 1, W)
		if int(M[2]) > 0:
			off.append("%s %s: %d in the water" % [id, str(lots[id]["key"]), int(M[2])])
	ok("and so has a door on the rill's own walk", n > 2 and off.is_empty(), "%d doors put there; %s" % [n, "; ".join(off.slice(0, 6))])
	ok("and no route failed", int((sim.get("metrics") as Dictionary)["route_failures"]) == 0, "%d" % int((sim.get("metrics") as Dictionary)["route_failures"]))


# ------------------------------------------------------------------------------------------------------------ the walk
## the player's own step (esper.gd _physics_process), towards each point in turn: arrived within 0.35 m, at the height asked
## for, its feet all the way within a hand of what is drawn there (the streets lie 0.15 to 0.2 m over the ground they collide as)
func _walk(J: Dictionary) -> void:
	var pts: Array = J["pts"]
	var ys: Array = J["y"]
	var p0: Vector2 = pts[0]
	body.global_position = Vector3(p0.x, float(scene.call("height_at", p0.x, p0.y)) + 0.6, p0.y)
	body.velocity = Vector3.ZERO
	vel_y = 0.0
	for k in range(90):                # set down on its first point (its floor state is the last walk's until it has moved)
		_step(Vector2.ZERO)
		if k > 2 and body.is_on_floor():
			break
	var over: Plan = J.get("over")
	var dry := INF
	var under := 0.0                   # the furthest its feet were under a drawn floor, and over the drawn floor beneath
	var above := 0.0
	var where := Vector3.ZERO
	var why := ""
	for i in range(pts.size()):
		var goal: Vector2 = pts[i]
		var budget := 60 + int(3.0 * (Vector2(body.global_position.x, body.global_position.z).distance_to(goal)) / PLAYER_STEP)
		while budget > 0:
			budget -= 1
			var to := goal - Vector2(body.global_position.x, body.global_position.z)
			if to.length() < 0.35 and body.is_on_floor():
				break
			_step(to.normalized())
			if budget % 5 != 0 or not body.is_on_floor():
				continue
			var p := body.global_position
			if over != null:
				var wy := over.top(p.x, p.z)
				if not is_nan(wy):
					dry = minf(dry, p.y - wy)
			var fy := drawn.top(p.x, p.z, p.y + 0.36)
			if is_nan(fy) or p.y - fy > 0.5:
				fy = maxf(_ground_at(Vector2(p.x, p.z)), fy if not is_nan(fy) else -INF)
			under = maxf(under, fy - p.y)
			if p.y - fy > above:
				above = p.y - fy
				where = p
		var at := body.global_position
		if budget <= 0:
			why = "stopped at (%.1f, %.1f, %.1f) on the way to %s, point %d of %d" % [at.x, at.y, at.z, str(goal.snapped(Vector2(0.1, 0.1))), i, pts.size() - 1]
			break
		if not is_nan(float(ys[i])) and absf(at.y - float(ys[i])) > 0.3:
			why = "at %s its feet are at %.2f, the floor is at %.2f" % [str(goal.snapped(Vector2(0.1, 0.1))), at.y, float(ys[i])]
			break
	if why == "" and dry < 0.4:
		why = "its feet come to %.2f m over the water" % dry
	if why == "" and (above > 0.3 or under > 0.3):
		why = "its feet come %.2f m over what is drawn under them, at %s" % [above, str(where.snapped(Vector3(0.1, 0.1, 0.1)))]
	ok(str(J["label"]), why == "", why if why != "" else "to %.2f m; its feet no more than %.2f m under and %.2f m over what is drawn" % [body.global_position.y, under, above])


func _step(wish: Vector2) -> void:
	var dt := 1.0 / 60.0
	vel_y = -0.5 if body.is_on_floor() else maxf(vel_y - 20.0 * dt, -42.0)
	var horiz := Vector3(wish.x, 0.0, wish.y) * PLAYER_STEP
	if body.is_on_floor() and horiz.length_squared() > 1e-6:
		var kc := body.move_and_collide(horiz, true)
		if kc != null and kc.get_normal().y < 0.58:
			if not body.test_move(body.global_transform.translated(Vector3(0.0, 0.65, 0.0)), horiz):
				body.global_position.y += 0.42
	body.velocity = Vector3(wish.x * 6.0, vel_y, wish.y * 6.0)
	body.move_and_slide()
