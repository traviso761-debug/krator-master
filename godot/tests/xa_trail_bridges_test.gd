extends SceneTree
## The long trails' plank bridges (xanadu/xa_trail_bridges.gd) on a made-up river, in a second:
##   godot --headless --path godot --script res://tests/xa_trail_bridges_test.gd
## Each check has a negative: a fault put in on purpose that it must catch. The five bridges themselves, and the game's walker on them:
## tests/xanadu_trail_test.gd

const TrailBridges := preload("res://xanadu/xa_trail_bridges.gd")
const HALF := 1.4

var bridges := TrailBridges.new()
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


## a river 40 m wide and 4 m deep, 7 km from the scene's middle
static func land(x: float, _z: float) -> float:
	return 12.0 - 4.0 * smoothstep(22.0, 16.0, absf(x - 7020.0))


## eight stretches of 5 m in one low arch, and between the fourth and the fifth a short one: it turns by 17 degrees at either end of that, as Qiblai's does
func _lay(shift := 0.0, around := TrailBridges.TURN) -> StaticBody3D:
	var top := PackedVector3Array()
	var at := Vector3(6997.0 + shift, 0.0, -700.0)
	for k in 10:
		top.append(at + Vector3(0.0, 12.03 + 0.6 * sin(PI * k / 9.0), 0.0))
		at += Vector3(0.7 if k == 4 else 5.0, 0.0, 0.0).rotated(Vector3.UP, deg_to_rad(17.0 * clampi(k - 3, 0, 2)))
	return bridges.lay(root, "TrailBridge", top, TrailBridges.hands(top, HALF, around), top[0] - top[1], top[9] - top[8], land)


## the vertices to a timber (xa_trail_bridges.gd Timber.piece): four to a face, and a board's two long sides are in two parts. Its eight corners come
## first, four round its top and the four under them
static func per(what: String) -> int:
	return 32 if what.begins_with("Boards") else 24


## the timbers of the meshes under BODY whose names begin with WHAT, in its frame: the eight corners of each
static func timbers(body: Node, what: String) -> Array[PackedVector3Array]:
	var out: Array[PackedVector3Array] = []
	for mi: MeshInstance3D in body.find_children(what + "*", "MeshInstance3D", false, false):
		var V: PackedVector3Array = (mi.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for i in range(0, V.size(), per(what)):
			out.append(V.slice(i, i + 8))
	return out


## how wide the gaps are from each of these boards to the next, at either hand: the least and the most of them
static func gaps(boards: Array) -> Vector2:
	var out := Vector2(INF, -INF)
	for i in boards.size() - 1:
		var a: PackedVector3Array = boards[i]
		var b: PackedVector3Array = boards[i + 1]
		for side: Array in [[3, 0], [2, 1]]:
			# (square to the edge it is sawn along, for one board's end stands out beyond the other's)
			var d := (b[side[1]] - a[side[0]]).dot((a[2] - a[3]).cross(Vector3.DOWN).normalized())
			out = Vector2(minf(out.x, d), maxf(out.y, d))
	return out


## how wide they are, at either end: the least and the most of them
static func widths(boards: Array) -> Vector2:
	var out := Vector2(INF, -INF)
	for b: PackedVector3Array in boards:
		for d: float in [b[0].distance_to(b[3]), b[1].distance_to(b[2])]:
			out = Vector2(minf(out.x, d), maxf(out.y, d))
	return out


## the solid pieces of BODY, or its two ramps, which are not drawn
static func pieces(body: Node, ramps := false) -> Array[PackedVector3Array]:
	var out: Array[PackedVector3Array] = []
	for cs: CollisionShape3D in body.find_children("*", "CollisionShape3D", false, false):
		if cs.name.begins_with("Ramp") == ramps:
			out.append((cs.shape as ConvexPolygonShape3D).points)
	return out


## the faces of a solid piece of eight corners (four round its top, four under them), looking out of it. Where the way turns on a slope a side of it is
## not quite flat: there it is the two halves that hold all eight
static func hull(c: PackedVector3Array) -> Array[Plane]:
	var out: Array[Plane] = []
	for f: Array in [[0, 1, 2, 3], [4, 5, 6, 7], [0, 1, 5, 4], [3, 2, 6, 7], [0, 3, 7, 4], [1, 2, 6, 5]]:
		for t: Array in [[0, 1, 2], [0, 2, 3], [0, 1, 3], [1, 2, 3]]:
			var face := Plane(c[f[t[0]]], c[f[t[1]]], c[f[t[2]]])
			var d := Array(c).map(func(q: Vector3) -> float: return face.distance_to(q))
			if d.max() < 1e-3:
				out.append(face)
			elif d.min() > -1e-3:
				out.append(-face)
	return out


## how far outside it a point lies: under nought within it
static func outside(faces: Array[Plane], p: Vector3) -> float:
	var far := -INF
	for f in faces:
		far = maxf(far, f.distance_to(p))
	return far


## is BODY solid as it is drawn? x: how far the worst corner of its timber lies out of all of its pieces; y: how far were it half a metre higher;
## z: how far the worst corner of a piece lies from any of its timber
static func as_drawn(body: Node) -> Vector3:
	var wood := timbers(body, "Boards") + timbers(body, "Painted") + timbers(body, "Frame")
	var solid := pieces(body)
	var out := Vector3(-INF, -INF, bare(solid, wood))
	var hulls := solid.map(hull)
	for t in wood:
		for p in t:
			var by := Vector2(INF, INF)
			for k in solid.size():
				if p.distance_squared_to(solid[k][0]) < 150.0:      # (a stretch is 7 m long at the most, a post 5)
					by = Vector2(minf(by.x, outside(hulls[k], p)), minf(by.y, outside(hulls[k], p + Vector3.UP * 0.5)))
			out = Vector3(maxf(out.x, by.x), maxf(out.y, by.y), out.z)
	return out


static func bare(solid: Array[PackedVector3Array], wood: Array[PackedVector3Array]) -> float:
	var most := 0.0
	for c in solid:
		for q in c:
			var by := INF
			for t in wood:
				for p in t:
					by = minf(by, p.distance_squared_to(q))
			most = maxf(most, sqrt(by))
	return most


## the light on what one sees of the gaps in the first stretch (it runs along x), FAR metres on, by that on the boards' tops: one looks over the near
## board and down the side of the next, the less deep the further off it is
func _gap_light(mi: MeshInstance3D, far: float) -> float:
	var A: Array = (mi.mesh as ArrayMesh).surface_get_arrays(0)
	var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]
	var C: PackedColorArray = A[Mesh.ARRAY_COLOR]
	var sun := Vector3(cos(deg_to_rad(35.0)), sin(deg_to_rad(35.0)), 0.0)
	var sum := 0.0
	for q in range(0, N.size(), per("Boards")):
		for i in 20:
			var t := (i + 0.5) / 20.0 * TrailBridges.GAP * 1.62 / far / TrailBridges.EDGE      # (from the edge down, by how far its light goes)
			var k := q + (8 if t < 1.0 else 12)
			sum += lerpf(C[k].r, C[k + 3].r, minf(t, 1.0)) * maxf(N[k].lerp(N[k + 3], minf(t, 1.0)).normalized().dot(sun), 0.0) / (C[q].r * N[q].dot(sun))
	return sum / 20.0 / (N.size() / per("Boards"))


func _initialize() -> void:
	var t0 := Time.get_ticks_usec()
	var body := _lay()
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	var near: Array = body.find_children("Boards*", "MeshInstance3D", false, false)
	var far: Array = body.find_children("Painted*", "MeshInstance3D", false, false)
	var boards := timbers(body, "Boards")
	ok("a bridge of 41 m has a board every %.0f cm: %d, laid in %.0f ms" % [4070.0 / boards.size(), boards.size(), ms],
		boards.size() == int(body.get_meta("boards")) and absf(40.7 / boards.size() - TrailBridges.BOARD) < 0.01)
	var g := gaps(boards)
	ok("the boards lie side by side: %.1f to %.1f cm between two, over the joints and the turn too" % [g.x * 100.0, g.y * 100.0], g.x > 0.015 and g.y < 0.025)
	var fewer := boards.duplicate()
	fewer.remove_at(60)
	ok("  negative: with one of them gone there is a hole of %.0f cm" % (gaps(fewer).y * 100.0), gaps(fewer).y > 0.15)
	var wide := widths(boards)
	ok("  and their widths vary: %.0f to %.0f cm at their ends, also where it bends twice in 0.7 m" % [wide.x * 100.0, wide.y * 100.0],
		wide.x > 0.15 and wide.y < 0.34 and wide.y - wide.x > 0.05)
	var wedge := widths(timbers(_lay(0.0, 0.1), "Boards"))
	ok("  negative: turned between those two bends alone they are %.0f to %.0f cm" % [wedge.x * 100.0, wedge.y * 100.0], wedge.x < 0.14 and wedge.y > 0.36)

	# solid as it is drawn
	var solid := pieces(body)
	var is_ := as_drawn(body)
	ok("the body holds all of its timber: no corner lies more than %.1f cm out of it" % (maxf(is_.x, 0.0) * 100.0), is_.x < 0.01)
	ok("  negative: half a metre higher one lies %.2f m out" % is_.y, is_.y > 0.4)
	ok("  and holds one up nowhere else: each of its corners has timber within %.0f cm" % (is_.z * 100.0), is_.z < 0.12 and solid.size() == 9 + 3 * int(body.get_meta("posts")) / 2)
	var ramps := pieces(body, true)
	var away := bare(ramps, timbers(body, "Boards") + timbers(body, "Frame"))
	ok("  negative: the ramps, which are not drawn, go %.1f m from it" % away, ramps.size() == 2 and away > 2.0)
	# (the faces over the boards: those of the stretches that look up)
	var decks := solid.filter(func(c: PackedVector3Array) -> bool: return absf(c[0].y - c[4].y - TrailBridges.THICK - TrailBridges.BEAM_H) < 1e-3).map(hull)
	var under := [Vector2(INF, -INF), Vector2(INF, -INF)]      # how far under them the boards lie: their tops, and their undersides
	for b in boards:
		for j in 8:
			var y := -INF
			for faces: Array[Plane] in decks:
				if outside(faces, b[j]) < 0.01:
					for f in faces:
						if f.normal.y > 0.9:
							y = maxf(y, -f.distance_to(b[j]))
			under[j / 4] = Vector2(minf(under[j / 4].x, y), maxf(under[j / 4].y, y))
	ok("  one stands on the boards: none lies higher than the solid deck, or more than %.0f mm under it" % (under[0].y * 1000.0),
		decks.size() == 9 and under[0].x > -0.001 and under[0].y < 0.02)
	ok("  negative: he does not stand on their undersides, %.0f mm under it or more" % (under[1].x * 1000.0), under[1].x > 0.05)
	# its posts: the tall ones of the frame's timbers, from under a cap down into the bed
	var stand := Vector2(-INF, INF)      # how far their feet lie over the bed at the most, and how high the boards do over it there at the least
	var posts := timbers(body, "Frame").filter(func(t: PackedVector3Array) -> bool: return absf(t[0].y - t[1].y) > 0.6)
	for t: PackedVector3Array in posts:
		var bed := land(body.position.x + t[1].x, 0.0) - body.position.y
		stand = Vector2(maxf(stand.x, minf(t[0].y, t[1].y) - bed), minf(stand.y, maxf(t[0].y, t[1].y) - bed))
	ok("%d posts stand in the bed, %.2f m deep at least" % [posts.size(), -stand.x], posts.size() == int(body.get_meta("posts")) and posts.size() >= 6 and stand.x < -0.3)
	ok("  negative: the boards lie %.1f m over it there, or more" % stand.y, stand.y > 0.5)

	# drawn once at any distance
	var both := 0
	for i in near.size():
		both += int(absf((near[i] as MeshInstance3D).visibility_range_end - (far[i] as MeshInstance3D).visibility_range_begin) < 0.2 and
			(near[i] as MeshInstance3D).visibility_range_end_margin == 0.0 and (far[i] as MeshInstance3D).visibility_range_begin_margin == 0.0)
	ok("each of its %d stretches is drawn as boards near by and as one slab from %.0f m on" % [near.size(), TrailBridges.NEAR], near.size() == 9 and far.size() == 9 and both == 9)

	# along the bridge, against a sun 35 degrees up: the light on what one sees of a gap, beside that on the boards' tops
	var g10 := _gap_light(near[0], 10.0)
	ok("ten metres off a gap has faded: it has %.0f %% of the light on the boards" % (g10 * 100.0), g10 > 0.7)
	ok("  negative: two metres off it is dark, %.0f %%" % (_gap_light(near[0], 2.0) * 100.0), _gap_light(near[0], 2.0) < 0.35)

	# faces that look outward, and the picture on them
	var turned := [0, 0]
	var faces := 0
	var over := [0, 0]      # boards with a painted joint across them, and were each given a whole board's height of the picture from anywhere
	for mi: MeshInstance3D in near + far + body.find_children("Frame", "MeshInstance3D", false, false):
		var A: Array = (mi.mesh as ArrayMesh).surface_get_arrays(0)
		var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
		var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]
		var I: PackedInt32Array = A[Mesh.ARRAY_INDEX]
		var UV: PackedVector2Array = A[Mesh.ARRAY_TEX_UV]
		var some := per(mi.name)
		for q in range(0, I.size(), 3):
			var mid := Vector3.ZERO
			for j in 8:
				mid += V[I[q] / some * some + j] / 8.0
			var n := (V[I[q + 1]] - V[I[q]]).cross(V[I[q + 2]] - V[I[q]])
			faces += 1
			turned[0] += int(n.dot(V[I[q]] - mid) >= 0.0 or N[I[q]].dot(V[I[q]] - mid) <= 0.0)
			turned[1] += int(-n.dot(V[I[q]] - mid) >= 0.0)
		if mi in near:
			for q in range(0, V.size(), some):
				for w in 2:
					var v0 := (UV[q].y + 0.5 * w / 13.0 - TrailBridges.JOINT) * TrailBridges.PAINTED
					var v1 := (UV[q + 3].y + 0.5 * w / 13.0 - TrailBridges.JOINT) * TrailBridges.PAINTED
					over[w] += int(floorf(v0) != floorf(v1))
	ok("all %d of its faces look outward" % faces, turned[0] == 0)
	ok("  negative: wound the other way %d do not" % turned[1], turned[1] == faces)
	ok("each board is one of the picture's: a painted joint runs across %d of them" % over[0], over[0] == 0)
	ok("  negative: half a board further up the picture it does on %d" % over[1], over[1] == boards.size())

	# the same bridge has the same boards, another has its own
	var like := func(b: StaticBody3D) -> bool:
		return (b.get_node("Boards").mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_COLOR] == (near[0].mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	ok("laid again it has the same boards", like.call(_lay()))
	ok("  negative: three metres on it has others", not like.call(_lay(3.0)))
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
