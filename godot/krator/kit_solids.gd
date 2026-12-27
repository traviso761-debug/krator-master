extends RefCounted
## What is solid of a kit piece, as the shapes a body collides with. A house gets one box over its lot; a piece one walks ON (a
## quay, a landing stage, a ghat) has its decks, steps and low parts at heights of their own, and no one box is their floor. A
## piece is drawn as solids set into each other (a deck, its paving, a step, a crate), so those are its colliders: a BoxShape3D for
## an upright box, a ConvexPolygonShape3D for any other, never a trimesh. Feet then rest on what is drawn, to the millimetre.
##
##   const KKitSolids := preload("res://krator/kit_solids.gd")
##   KKitSolids.collide(body, Transform3D(Basis(Vector3.UP, ry), Vector3(x, y, z)), city.protos["eternian:et_quay#0"])
##
## A piece is taken apart once and what was found is kept in its record, so the lots it stands on share the shapes. Water is not
## solid, nor is a single sheet (a cloth, a gable's face). A deck the kit draws no way up on to is given a flight of steps before
## the town is built (add_flight): of the piece's own stone, so it is drawn, walked on by the town's people and collided with as
## the rest of the piece is. Plain data but for collide() and set_down().

const WELD := 0.001                 # m: corners no further apart than this are one
const FLAT := 0.01                  # m: what is no thicker than this is a sheet
const HOLLOW := 0.05                # m: how far a solid may fall short of its hull and still be taken for it
const SMALL := 1.0                  # m: a hollow thing no bigger than this (a hoop on a barrel, a mooring ring) is taken for its hull
const ROOFS := 2.6                  # m: a landing's decks are lower than this over its lot's own y, its roofs and crane arms higher
const ROUND := 5.0                  # m: how far a landing may reach beyond the rectangle it is laid in


## a shape in `body` for every solid of a piece that stands at `at`; returns how many
static func collide(body: CollisionObject3D, at: Transform3D, proto: Dictionary) -> int:
	if not proto.has("solids"):
		proto["solids"] = shapes(proto)
	for s: Array in proto["solids"]:
		var cs := CollisionShape3D.new()
		cs.shape = s[0]
		cs.transform = at * (s[1] as Transform3D)
		body.add_child(cs)
	return (proto["solids"] as Array).size()


## somebody who comes down at a point of the world on one of `lots` whose piece is in `landings` (out of flight: the ground's height is no
## help there, it lies under the stone or the water): their body is let down on its deck, from under its roofs or from as high as
## `from`. False, and they are where they were: no landing is there
static func set_down(who: CharacterBody3D, lots: Array, landings: Array, x: float, z: float, from := -INF) -> bool:
	for L: Dictionary in lots:
		var q := Vector2(x - float(L["x"]), z - float(L["z"])).rotated(float(L.get("ry", 0.0))).abs()
		if not str(L["key"]) in landings or q.x > float(L["w"]) * 0.5 + ROUND or q.y > float(L["d"]) * 0.5 + ROUND:
			continue
		var was := who.global_position
		who.global_position = Vector3(x, maxf(float(L["y"]) + ROOFS, from), z)
		if who.move_and_collide(Vector3.DOWN * 8.0) != null:
			return true
		who.global_position = was
	return false


## [[Shape3D, its Transform3D in the piece], ...]
static func shapes(proto: Dictionary) -> Array:
	var out: Array = []
	for S: Dictionary in proto.get("surfaces", []):
		if str(S.get("fam", "")).to_lower().ends_with("water") or (S["arrays"] as Array).is_empty():
			continue
		for T: PackedVector3Array in solids(S["arrays"]):
			_shape(T, out)
	return out


## a surface's solids, each its triangles' corners three by three. Solids that touch are drawn one after the other, each closed in
## itself, so a run of triangles is cut off where every edge in it has met its other side. (The triangles come in the order that is
## quickest to draw: their corners still lie solid by solid.) What never closes, a floor without an underside, is left over at the end
static func solids(arrays: Array) -> Array:
	var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var I: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array(range(V.size()))
	var at := {}                                     # a corner's place -> its number
	var id := PackedInt32Array()
	id.resize(V.size())
	for i in V.size():
		id[i] = at.get_or_add(Vector3i((V[i] / WELD).round()), at.size())
	# the parts that hang together by their corners
	var up := PackedInt32Array(range(at.size()))
	var order := PackedInt64Array()
	for t in range(0, I.size() - 2, 3):
		var a := id[I[t]]
		var b := id[I[t + 1]]
		var c := id[I[t + 2]]
		if a == b or b == c or c == a:
			continue
		order.append((mini(I[t], mini(I[t + 1], I[t + 2])) << 32) | t)
		a = _top(up, a)
		up[_top(up, b)] = a
		up[_top(up, c)] = a
	order.sort()
	var runs := {}                                   # a part -> [the run in hand, its edges that have not met their other side]
	var out: Array = []
	for o in order:
		var t := int(o & 0xffffffff)
		var part := _top(up, id[I[t]])
		var run: Array = runs.get_or_add(part, [PackedVector3Array(), {}])
		var edges: Dictionary = run[1]
		for k in 3:
			run[0].append(V[I[t + k]])
			var e := Vector2i(id[I[t + k]], id[I[t + (k + 1) % 3]])
			var back := Vector2i(e.y, e.x)
			if edges.has(back):
				edges[back] -= 1
				if edges[back] == 0:
					edges.erase(back)
			else:
				edges[e] = edges.get(e, 0) + 1
		if edges.is_empty():
			out.append(run[0])
			runs.erase(part)
	for run: Array in runs.values():
		out.append(run[0])
	return out


static func _top(up: PackedInt32Array, i: int) -> int:
	while up[i] != i:
		up[i] = up[up[i]]
		i = up[i]
	return i


static func _shape(T: PackedVector3Array, out: Array) -> void:
	var seen := {}
	var P := PackedVector3Array()                    # its corners
	var box := AABB(T[0], Vector3.ZERO)
	for p in T:
		var k := Vector3i((p / WELD).round())
		if not seen.has(k):
			seen[k] = true
			P.append(p)
			box = box.expand(p)
	if _sheet(T, P):
		return
	if P.size() == 8 and Array(P).all(func(p: Vector3) -> bool: return _corner(p, box)):
		var b := BoxShape3D.new()
		b.size = box.size
		out.append([b, Transform3D(Basis.IDENTITY, box.get_center())])
		return
	if box.get_longest_axis_size() > SMALL and _hollow(T, P):
		var axis := box.get_longest_axis_index()
		var cut := Vector3.ZERO
		cut[axis] = 1.0
		for side: float in [1.0, -1.0]:
			var half := _half(T, Plane(cut * side, box.get_center()[axis] * side))
			if not half.is_empty():
				_shape(half, out)
		return
	var hull := ConvexPolygonShape3D.new()
	hull.points = P
	out.append([hull, Transform3D.IDENTITY])


static func _corner(p: Vector3, box: AABB) -> bool:
	for k in 3:
		if minf(absf(p[k] - box.position[k]), absf(p[k] - box.end[k])) > WELD * 2.0:
			return false
	return true


## does it all lie in one plane, that of its largest triangle
static func _sheet(T: PackedVector3Array, P: PackedVector3Array) -> bool:
	var n := Vector3.ZERO
	var at := T[0]
	for t in range(0, T.size() - 2, 3):
		var m := (T[t + 2] - T[t]).cross(T[t + 1] - T[t])
		if m.length_squared() > n.length_squared():
			n = m
			at = T[t]
	n = n.normalized()
	for p in P:
		if absf(n.dot(p - at)) > FLAT:
			return false
	return true


## does any corner of it stand well before one of its faces (a front face is wound clockwise)
static func _hollow(T: PackedVector3Array, P: PackedVector3Array) -> bool:
	for t in range(0, T.size() - 2, 3):
		var n := (T[t + 2] - T[t]).cross(T[t + 1] - T[t]).normalized()
		var far := n.dot(T[t]) + HOLLOW
		for p in P:
			if n.dot(p) > far:
				return true
	return false


## what of its triangles lies behind a plane
static func _half(T: PackedVector3Array, plane: Plane) -> PackedVector3Array:
	var out := PackedVector3Array()
	for t in range(0, T.size() - 2, 3):
		var tri := T.slice(t, t + 3)
		var over := maxf(plane.distance_to(tri[0]), maxf(plane.distance_to(tri[1]), plane.distance_to(tri[2])))
		if over > 0.0:
			tri = Geometry3D.clip_polygon(tri, plane)
		for k in range(1, tri.size() - 1):
			out.append(tri[0])
			out.append(tri[k])
			out.append(tri[k + 1])
	return out


# ------------------------------------------------------------------------------------------------------------ what is added
## a flight of solid steps down from an edge of a piece's deck. `f`: "of" the stone or timber it is made of (one of the piece's own
## surfaces), "x" from and to, "z" and "y" the edge it goes down from, "steps" how many, each "rise" lower and "run" further along z
## (below 0: to the back), "foot" how deep they are founded. False where the piece has no such surface
static func add_flight(proto: Dictionary, f: Dictionary) -> bool:
	for S: Dictionary in proto["surfaces"]:
		if str(S.get("fam", "")) != str(f["of"]):
			continue
		var head := Vector3((float(f["x"][0]) + float(f["x"][1])) * 0.5, f["y"], f["z"])
		var like := _like(S["arrays"], head)
		var good := true
		for i in int(f["steps"]):
			var top := head.y - float(f["rise"]) * (i + 1)
			var c := Vector3(head.x, (top + float(f["foot"])) * 0.5, head.z + float(f["run"]) * (i + 0.5))
			good = add_box(S, c, Vector3(absf(f["x"][1] - f["x"][0]) * 0.5, top - c.y, absf(f["run"]) * 0.5), like[0], like[1], true) and good
		return good
	return false


## how a surface is painted at its corner nearest to a point: [its tint, how much of its texture goes to a metre]
static func _like(arrays: Array, p: Vector3) -> Array:
	var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var near := 0
	for i in V.size():
		if V[i].distance_squared_to(p) < V[near].distance_squared_to(p):
			near = i
	var grain := 0.5
	if arrays[Mesh.ARRAY_TEX_UV] != null:
		var UV: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		var I: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for t in range(0, I.size() - 2, 3):
			var area := (V[I[t + 1]] - V[I[t]]).cross(V[I[t + 2]] - V[I[t]]).length()
			if area > 0.05:
				grain = sqrt(absf((UV[I[t + 1]] - UV[I[t]]).cross(UV[I[t + 2]] - UV[I[t]])) / area)
				break
	return [(arrays[Mesh.ARRAY_COLOR] as PackedColorArray)[near] if arrays[Mesh.ARRAY_COLOR] != null else Color.WHITE, grain]


## an upright box (its middle, half its size) added to a surface's own arrays, every attribute it carries filled, so it batches with
## that surface. `runs_on`: its texture goes on from box to box (else each has it from its own corner). False for a surface that keeps
## bones
static func add_box(S: Dictionary, c: Vector3, h: Vector3, tint := Color(0.82, 0.80, 0.78), grain := 0.5, runs_on := false) -> bool:
	var arr: Array = S["arrays"]
	for k in [Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3]:
		if arr[k] != null:
			return false
	if not (arr[Mesh.ARRAY_INDEX] is PackedInt32Array):
		return false
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
	var T: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT] if arr[Mesh.ARRAY_TANGENT] != null else PackedFloat32Array()
	var UV: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var UV2: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2] if arr[Mesh.ARRAY_TEX_UV2] != null else PackedVector2Array()
	var C: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
	var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var faces := [[Vector3.RIGHT, Vector3.FORWARD], [Vector3.LEFT, Vector3.BACK], [Vector3.UP, Vector3.RIGHT], [Vector3.DOWN, Vector3.RIGHT],
		[Vector3.BACK, Vector3.RIGHT], [Vector3.FORWARD, Vector3.LEFT]]
	for f_v: Variant in faces:
		var n: Vector3 = (f_v as Array)[0]
		var u: Vector3 = (f_v as Array)[1]
		var v: Vector3 = n.cross(u)
		var hu: float = absf(u.dot(h))
		var hv: float = absf(v.dot(h))
		var hn: float = absf(n.dot(h))
		var from := Vector2(c.dot(u), c.dot(v)) if runs_on else Vector2(hu, hv)
		var base := V.size()
		var corners := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
		for q_v: Variant in corners:
			var q: Vector2 = q_v
			V.append(c + n * hn + u * (q.x * hu) + v * (q.y * hv))
			if arr[Mesh.ARRAY_NORMAL] != null:
				N.append(n)
			if arr[Mesh.ARRAY_TANGENT] != null:
				T.append_array([u.x, u.y, u.z, 1.0])
			if arr[Mesh.ARRAY_TEX_UV] != null:
				UV.append((Vector2(q.x * hu, q.y * hv) + from) * grain)
			if arr[Mesh.ARRAY_TEX_UV2] != null:
				UV2.append(Vector2(q.x, q.y))
			if arr[Mesh.ARRAY_COLOR] != null:
				C.append(tint)
		# Godot's front face is clockwise seen from outside: a, c, b order on a counter-clockwise quad
		var a := base
		var tri := [a, a + 1, a + 2, a, a + 2, a + 3]
		if ((V[a + 1] - V[a]).cross(V[a + 2] - V[a])).dot(n) > 0.0:
			tri = [a, a + 2, a + 1, a, a + 3, a + 2]
		I.append_array(PackedInt32Array(tri))
	arr[Mesh.ARRAY_VERTEX] = V
	if arr[Mesh.ARRAY_NORMAL] != null:
		arr[Mesh.ARRAY_NORMAL] = N
	if arr[Mesh.ARRAY_TANGENT] != null:
		arr[Mesh.ARRAY_TANGENT] = T
	if arr[Mesh.ARRAY_TEX_UV] != null:
		arr[Mesh.ARRAY_TEX_UV] = UV
	if arr[Mesh.ARRAY_TEX_UV2] != null:
		arr[Mesh.ARRAY_TEX_UV2] = UV2
	if arr[Mesh.ARRAY_COLOR] != null:
		arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	S["arrays"] = arr
	S["tris"] = I.size() / 3
	return true
