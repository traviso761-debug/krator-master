extends RefCounted
## WHAT THE SCRAP KIT LEAVES UNDRAWN INSIDE A HOUSE. Its pack draws the shells alone: the rooms' records have partitions and stairs, and
## xanadu/xa_rooms.gd makes them solid, but nothing showed them, and each upper floor was drawn whole over the stairs up through it.
## sb_inner.json (tools/strongbow_inner.py, measured on the pack) has them for each kind of house: partitions out to the drawn walls and
## up to the drawn ceilings, the pieces over their doors, flights, and the wells cut in the floors (cut(), before the kit's meshes are made).
## Where a floor's sheet and a ceiling's lie in one plane, and flickered, they are set APART.

const SbHuman := preload("res://strongbow/sb_human.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const PATH := "res://strongbow/sb_inner.json"
const CHUNK_M := 80.0
const FAR := 160.0                             # drawn this near (seen through a window or a door)
const RISER := 0.2
const TREAD_T := 0.22                          # a tread's block, deep enough to meet the next one's
const APART := 0.008
const LINED := 0.1                             # a floor thicker than this shows its edge round a well

static var _doc := {}


static func data() -> Dictionary:
	if _doc.is_empty():
		_doc = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return _doc


static func wells(key: String) -> Array:
	return (data().get(key, {}) as Dictionary).get("wells", [])


## the stairwells out of a loaded kit's floors (its arrays still kept, its meshes not yet made). Returns the faces cut
static func cut(city: KratorMultikitCity, kit: String) -> int:
	var n := 0
	for key: String in data():
		var P: Dictionary = city.protos.get("%s:%s#0" % [kit, key], {})
		if P.is_empty():
			continue
		var sheets: Array = (data()[key] as Dictionary)["sheets"]
		var all := []
		for w: Array in wells(key):
			var q := AABB(Vector3(w[0], w[4], w[1]), Vector3(w[2] - w[0], w[5] - w[4], w[3] - w[1]))
			all.append([q, SbHuman._sides(q)])
		var keep := []
		for S: Dictionary in P["surfaces"]:
			var arr: Array = S["arrays"]
			_part(arr, sheets)
			var c := SbHuman.cut_arrays(arr, all) if not all.is_empty() else 0
			n += c
			if c > 0:
				S["tris"] = (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			if int(S["tris"]) > 0:
				keep.append(S)
		P["surfaces"] = keep
	return n


## the level faces at any of these heights, those that look up a little up and those that look down a little down
static func _part(arr: Array, sheets: Array) -> void:
	if sheets.is_empty():
		return
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var moved := false
	for i in V.size():
		if absf(N[i].y) < 0.95:
			continue
		for h: float in sheets:
			if absf(V[i].y - h) < 0.003:
				V[i].y += APART * signf(N[i].y)
				moved = true
				break
	if moved:
		arr[Mesh.ARRAY_VERTEX] = V


## the partitions and flights of every lot whose rooms stand open, drawn near
static func build(lots: Array) -> Node3D:
	var root := Node3D.new()
	root.name = "Inner"
	var by := {}
	for L: Dictionary in lots:
		if data().has(L["key"]) and XaRooms.walkable(L["key"], 0):
			by.get_or_add([L["key"], Vector2i((Vector2(L["x"], L["z"]) / CHUNK_M).floor())], []).append(XaRooms._xf(L))
	var meshes := {}
	for c: Array in by:
		if not meshes.has(c[0]):
			meshes[c[0]] = mesh(c[0])
		if (meshes[c[0]] as ArrayMesh).get_surface_count() == 0:
			continue
		var T: Array = by[c]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[c[0]]
		mm.instance_count = T.size()
		var mid := Vector3.ZERO
		for t: Transform3D in T:
			mid += t.origin / float(T.size())
		for i in T.size():
			mm.set_instance_transform(i, Transform3D((T[i] as Transform3D).basis, (T[i] as Transform3D).origin - mid))
		var mi := MultiMeshInstance3D.new()
		mi.name = "%s_%d_%d" % [c[0], c[1].x, c[1].y]
		mi.multimesh = mm
		mi.position = mid
		mi.set_meta("key", c[0])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = FAR + CHUNK_M * 0.7
		root.add_child(mi)
	return root


static func mesh(key: String) -> ArrayMesh:
	var K: Dictionary = data()[key]
	var out := ArrayMesh.new()
	var pal := XaPbrMaterials.get_palette()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for w: Array in K["walls"]:
		_slab(st, w.slice(0, 4), w.slice(4, 8), w[8], w[9])
	for w: Array in K["wells"]:
		if float(w[5]) - float(w[4]) > LINED:
			var P := [Vector2(w[0], w[1]), Vector2(w[2], w[1]), Vector2(w[2], w[3]), Vector2(w[0], w[3])]
			var c := Vector2(float(w[0]) + float(w[2]), float(w[1]) + float(w[3])) * 0.5
			for i in 4:
				var a: Vector2 = P[i]
				var b: Vector2 = P[(i + 1) % 4]
				var m := c - (a + b) * 0.5
				_quad(st, [Vector3(a.x, w[4], a.y), Vector3(b.x, w[4], b.y), Vector3(b.x, w[5], b.y), Vector3(a.x, w[5], a.y)], Vector3(m.x, 0.0, m.y))
	if not (K["walls"] as Array).is_empty():
		st.commit(out)
		out.surface_set_material(out.get_surface_count() - 1, pal.get("white_stucco"))
	if (K["flights"] as Array).is_empty():
		return out
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f: Array in K["flights"]:
		var a := Vector3(f[0], f[2], f[1])
		var b := Vector3(f[3], f[5], f[4])
		var n := ceili((b.y - a.y) / RISER)
		var run := Vector2(b.x - a.x, b.z - a.z)
		var side := run.normalized().orthogonal().abs() * float(f[6]) * 0.5
		for i in n:
			# (the walker's slope runs through the middle of each tread)
			var p := Vector2(a.x, a.z) + run * (float(i) / n)
			var q := Vector2(a.x, a.z) + run * (float(i + 1) / n)
			var lo := p.min(q) - side
			var hi := p.max(q) + side
			var y := lerpf(a.y, b.y, (float(i) + 0.5) / n)
			var r := [lo.x, hi.x, lo.y, hi.y]
			_slab(st, r, r, y - TREAD_T, y)
	st.commit(out)
	out.surface_set_material(out.get_surface_count() - 1, pal.get("timber_floor"))
	return out


## a block between two level rectangles [x0, x1, z0, z1], at y0 and y1
static func _slab(st: SurfaceTool, lo: Array, hi: Array, y0: float, y1: float) -> void:
	var P := []
	for e: Array in [[lo, y0], [hi, y1]]:
		var r: Array = e[0]
		for c: Array in [[0, 2], [1, 2], [1, 3], [0, 3]]:
			P.append(Vector3(r[c[0]], e[1], r[c[1]]))
	for f: Array in [[[0, 1, 5, 4], Vector3.FORWARD], [[1, 2, 6, 5], Vector3.RIGHT], [[2, 3, 7, 6], Vector3.BACK], [[3, 0, 4, 7], Vector3.LEFT], [[4, 5, 6, 7], Vector3.UP], [[0, 1, 2, 3], Vector3.DOWN]]:
		_quad(st, (f[0] as Array).map(func(i: int) -> Vector3: return P[i]), f[1])


static func _quad(st: SurfaceTool, q: Array, out: Vector3) -> void:
	var n := (q[2] - q[0] as Vector3).cross(q[1] - q[0]).normalized()
	if n.dot(out) < 0.0:
		q.reverse()
		n = -n
	var u := Vector3.RIGHT if absf(n.x) < 0.7 else Vector3.BACK
	var v := Vector3.DOWN if absf(n.y) < 0.7 else Vector3.BACK
	for i: int in [0, 1, 2, 0, 2, 3]:
		var p: Vector3 = q[i]
		st.set_normal(n)
		st.set_uv(Vector2(p.dot(u), p.dot(v)))
		st.add_vertex(p)
