extends RefCounted
## A model roughed out in flat planes, finished as a sculptor would finish it. Every triangle becomes a curved patch (a PN triangle:
## Vlachos et al. 2001) that follows the normals of the form it belongs to; an edge sharper than `crease` stays a straight, sharp edge on
## both sides, so no patch comes away from its neighbour. The State's statues came as 1,900 flat triangles: from three metres that is a
## paper lantern, not a bronze. Cached by mesh; the light changes, the silhouette rounds, the pose and the size stay.

const CREASE := 52.0          # degrees between two faces: what folds more than this is an edge, not a form

static var _done := {}


## lv: how many pieces each edge becomes (3 -> nine triangles for one). A plinth, its trim and any plain block keep their arrises
static func mesh(src: Mesh, lv := 3, crease := CREASE) -> Mesh:
	var id := "%d|%d|%d" % [src.get_instance_id(), lv, int(crease)]
	if _done.has(id):
		return _done[id][1]
	var out := ArrayMesh.new()
	for s in src.get_surface_count():
		var a := src.surface_get_arrays(s)
		var mt := src.surface_get_material(s)
		var nm := str(mt.resource_name) if mt != null else ""
		var cut := nm.ends_with("_plinth") or nm.ends_with("_trim") or (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() < 150
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a if cut else surface(a, lv, crease))
		out.surface_set_material(s, src.surface_get_material(s))
		if src is ArrayMesh:
			out.surface_set_name(s, (src as ArrayMesh).surface_get_name(s))
	_done[id] = [src, out]      # (the source is held: a freed mesh's id is given to another)
	return out


static func surface(a: Array, lv: int, crease: float) -> Array:
	var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N0: PackedVector3Array = a[Mesh.ARRAY_NORMAL] if a[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
	var U: PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(P.size()))
	if U.is_empty():
		U.resize(P.size())
	# one point where the file has several (it splits them for its flat normals)
	var at := {}
	var pid := PackedInt32Array()
	pid.resize(P.size())
	for i in P.size():
		pid[i] = at.get_or_add(Vector3i((P[i] * 10000.0).round()), at.size())
	var T := PackedInt32Array()       # corners, by the file's vertex
	var fn := PackedVector3Array()    # each face's normal, out
	for t in range(0, I.size(), 3):
		var i0 := I[t]
		var i1 := I[t + 1]
		var i2 := I[t + 2]
		if pid[i0] == pid[i1] or pid[i1] == pid[i2] or pid[i0] == pid[i2]:
			continue
		var n := (P[i2] - P[i0]).cross(P[i1] - P[i0])      # (Godot winds clockwise)
		if n.length_squared() < 1e-16:
			continue
		n = n.normalized()
		if not N0.is_empty() and n.dot(N0[i0] + N0[i1] + N0[i2]) < 0.0:
			n = -n
		T.append_array(PackedInt32Array([i0, i1, i2]))
		fn.append(n)
	var nt := fn.size()
	# which edge two faces share, and whether it is a fold or a form
	var edges := {}
	for t in nt:
		for e in 3:
			var x := pid[T[t * 3 + e]]
			var y := pid[T[t * 3 + (e + 1) % 3]]
			(edges.get_or_add(mini(x, y) * 1048576 + maxi(x, y), PackedInt32Array()) as PackedInt32Array)
			var l: PackedInt32Array = edges[mini(x, y) * 1048576 + maxi(x, y)]
			l.append(t * 3 + e)
			edges[mini(x, y) * 1048576 + maxi(x, y)] = l
	var soft := PackedByteArray()
	soft.resize(nt * 3)
	var up := PackedInt32Array(range(nt * 3))      # corners that share one normal, as a forest
	var root := func(c: int) -> int:
		while up[c] != c:
			up[c] = up[up[c]]
			c = up[c]
		return c
	var lim := cos(deg_to_rad(crease))
	for key: int in edges:
		var l: PackedInt32Array = edges[key]
		if l.size() != 2:
			continue
		var t0 := l[0] / 3
		var t1 := l[1] / 3
		if fn[t0].dot(fn[t1]) < lim:
			continue
		soft[l[0]] = 1
		soft[l[1]] = 1
		var e0 := l[0] % 3
		for q: int in [t0 * 3 + e0, t0 * 3 + (e0 + 1) % 3]:
			for r in 3:
				if pid[T[t1 * 3 + r]] == pid[T[q]]:
					up[root.call(q)] = root.call(t1 * 3 + r)
	var nsum := {}
	for t in nt:
		for e in 3:
			var p := P[T[t * 3 + e]]
			var w := (P[T[t * 3 + (e + 1) % 3]] - p).angle_to(P[T[t * 3 + (e + 2) % 3]] - p)
			var g: int = root.call(t * 3 + e)
			nsum[g] = (nsum.get(g, Vector3.ZERO) as Vector3) + fn[t] * w
	# the points of one patch: weights of its ten controls, and the triangles between them
	var B: Array[PackedFloat32Array] = []
	var L := PackedVector3Array()
	for i in lv + 1:
		for j in lv + 1 - i:
			var v := float(i) / lv
			var w := float(j) / lv
			var u := 1.0 - v - w
			L.append(Vector3(u, v, w))
			B.append(PackedFloat32Array([u * u * u, v * v * v, w * w * w, 3 * u * u * v, 3 * u * v * v, 3 * v * v * w, 3 * v * w * w, 3 * w * w * u, 3 * w * u * u, 6 * u * v * w]))
	var idx := func(i: int, j: int) -> int: return i * (lv + 1) - i * (i - 1) / 2 + j
	var tri := PackedInt32Array()      # (0: u's corner; i steps to v's, j to w's)
	for i in lv:
		for j in lv - i:
			tri.append_array(PackedInt32Array([idx.call(i, j), idx.call(i + 1, j), idx.call(i, j + 1)]))
			if j < lv - i - 1:
				tri.append_array(PackedInt32Array([idx.call(i + 1, j), idx.call(i + 1, j + 1), idx.call(i, j + 1)]))
	var oP := PackedVector3Array()
	var oN := PackedVector3Array()
	var oU := PackedVector2Array()
	var oT := PackedFloat32Array()
	var oI := PackedInt32Array()
	var m := L.size()
	for t in nt:
		var p: Array[Vector3] = [P[T[t * 3]], P[T[t * 3 + 1]], P[T[t * 3 + 2]]]
		var n: Array[Vector3] = []
		for e in 3:
			n.append((nsum[root.call(t * 3 + e)] as Vector3).normalized())
		var c: Array[Vector3] = [p[0], p[1], p[2]]
		var mid := Vector3.ZERO
		for e in 3:
			var x := p[e]
			var y := p[(e + 1) % 3]
			var bx := (x * 2.0 + y) / 3.0
			var by := (y * 2.0 + x) / 3.0
			if soft[t * 3 + e] == 1:
				bx -= n[e] * (y - x).dot(n[e]) / 3.0
				by -= n[(e + 1) % 3] * (x - y).dot(n[(e + 1) % 3]) / 3.0
			c.append(bx)
			c.append(by)
			mid += (bx + by) / 6.0
		c.append(mid + (mid - (p[0] + p[1] + p[2]) / 3.0) * 0.5)
		var u0 := U[T[t * 3]]
		var u1 := U[T[t * 3 + 1]]
		var u2 := U[T[t * 3 + 2]]
		var d1 := u1 - u0
		var d2 := u2 - u0
		var det := d1.x * d2.y - d2.x * d1.y
		var tg := ((p[1] - p[0]) * d2.y - (p[2] - p[0]) * d1.y) / det if absf(det) > 1e-9 else p[1] - p[0]
		var bt := ((p[2] - p[0]) * d1.x - (p[1] - p[0]) * d2.x) / det if absf(det) > 1e-9 else p[2] - p[0]
		var base := oP.size()
		for q in m:
			var bw := B[q]
			var v := Vector3.ZERO
			for h in 10:
				v += c[h] * bw[h]
			var l := L[q]
			var nn := (n[0] * l.x + n[1] * l.y + n[2] * l.z).normalized()
			oP.append(v)
			oN.append(nn)
			oU.append(u0 * l.x + u1 * l.y + u2 * l.z)
			var tt := (tg - nn * tg.dot(nn)).normalized()
			oT.append_array(PackedFloat32Array([tt.x, tt.y, tt.z, 1.0 if nn.cross(tt).dot(bt) > 0.0 else -1.0]))
		var turn := (p[2] - p[0]).cross(p[1] - p[0]).dot(fn[t]) < 0.0
		for q in range(0, tri.size(), 3):
			oI.append(base + tri[q])
			oI.append(base + tri[q + (2 if turn else 1)])
			oI.append(base + tri[q + (1 if turn else 2)])
	var o: Array = []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = oP
	o[Mesh.ARRAY_NORMAL] = oN
	o[Mesh.ARRAY_TANGENT] = oT
	o[Mesh.ARRAY_TEX_UV] = oU
	o[Mesh.ARRAY_INDEX] = oI
	return o


## the same mesh with its UVs in metres, for the house's materials: each surface keeps its own unwrapping and is given its own size
## (the square root of what it covers in the world over what it covers in the picture). s: the scale it stands at. but: the surfaces that keep
## a picture of their own, a plaque for one, and its UVs with it (for two drafts every station's plaque showed one corner of itself)
static var _metres := {}
static func metres(src: Mesh, s := 1.0, but := []) -> Mesh:
	var id := "%d|%.4f|%s" % [src.get_instance_id(), s, but]
	if _metres.has(id):
		return _metres[id][1]
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var a := src.surface_get_arrays(si)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(v.size()))
		if u.size() == v.size() and not si in but:
			var aw := 0.0
			var au := 0.0
			for t in range(0, ix.size() - 2, 3):
				aw += (v[ix[t + 1]] - v[ix[t]]).cross(v[ix[t + 2]] - v[ix[t]]).length()
				au += absf((u[ix[t + 1]] - u[ix[t]]).cross(u[ix[t + 2]] - u[ix[t]]))
			var k := sqrt(aw / maxf(au, 1e-9)) * s
			for i in u.size():
				u[i] = u[i] * k
			a[Mesh.ARRAY_TEX_UV] = u
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		out.surface_set_material(si, src.surface_get_material(si))
	_metres[id] = [src, out]      # (the source kept with it: an id may be given out again)
	return out
