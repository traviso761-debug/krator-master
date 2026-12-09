extends "res://krator/kbuild.gd"
## The megalith's convex solids. Every box, frustum and cone drawn into this builder is also recorded, so krator/kmegalith.gd
## can break it, wear it and seat it before it reaches the world's builder; the same overlap test serves
## krator/kmegalith_check.gd.
##
## A solid: {"key": String, "collide": bool, "f": [face]}. A face: {"p": [Vector3] in order, "n": [Vector3] per vertex or [],
## "fr": a fresh break (raw stone), "seam": a cut face (its corners are left sharp)}.

const KRandM := preload("res://tests/rand/krand.gd")
const KBuildM := preload("res://krator/kbuild.gd")
const TOL := 0.05

var solids: Array = []


# ------------------------------------------------------------------------------------------------- recording

func box(key: String, c: Vector3, s: Vector3, yaw := 0.0, collide := true, skip: Array = []) -> void:
	super.box(key, c, s, yaw, false, skip)
	var b := Basis(Vector3.UP, yaw)
	var h := s * 0.5
	var q: Array = []
	for y: float in [-1.0, 1.0]:
		for xz: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			q.append(xf() * (c + b * Vector3(xz.x * h.x, y * h.y, xz.y * h.z)))
	solids.append(hexa(key, q, collide))


func frustum(key: String, cx: float, cz: float, y0: float, y1: float, w0: float, d0: float, w1: float, d1: float, collide := true,
		top := true, bottom := false, top_key := "") -> void:
	super.frustum(key, cx, cz, y0, y1, w0, d0, w1, d1, false, top, bottom, top_key)
	var q: Array = []
	for lv: Array in [[y0, w0, d0], [y1, w1, d1]]:
		for xz: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			q.append(xf() * Vector3(cx + xz.x * float(lv[1]) * 0.5, float(lv[0]), cz + xz.y * float(lv[2]) * 0.5))
	solids.append(hexa(key, q, collide))


func cone(key: String, cx: float, cz: float, y0: float, y1: float, r0: float, r1: float, n: int, top := true, bottom := false, collide := true) -> void:
	super.cone(key, cx, cz, y0, y1, r0, r1, n, top, bottom, false)
	var t := xf()
	var slope_n := (r0 - r1) / maxf(y1 - y0, 0.001)
	var lo: Array = []
	var hi: Array = []
	var nrm: Array = []
	for i in range(n):
		var a := TAU * float(i) / float(n)
		var dir := Vector3(cos(a), 0, sin(a))
		lo.append(t * (Vector3(cx, y0, cz) + dir * r0))
		hi.append(t * (Vector3(cx, y1, cz) + dir * maxf(r1, 0.02)))
		nrm.append((t.basis * Vector3(dir.x, slope_n, dir.z)).normalized())
	var faces: Array = [face(lo), face(hi)]
	for i in range(n):
		var j := (i + 1) % n
		faces.append(face([lo[i], lo[j], hi[j], hi[i]], [nrm[i], nrm[j], nrm[j], nrm[i]]))
	solids.append({"key": key, "collide": collide, "f": faces})


static func face(p: Array, n: Array = [], fr := false, seam := false) -> Dictionary:
	return {"p": p, "n": n, "fr": fr, "seam": seam}


## eight corners (bottom four round, top four round in the same order) to a solid
static func hexa(key: String, q: Array, collide: bool) -> Dictionary:
	var faces: Array = [face([q[0], q[1], q[2], q[3]]), face([q[4], q[5], q[6], q[7]])]
	for i in range(4):
		var j := (i + 1) % 4
		faces.append(face([q[i], q[j], q[j + 4], q[i + 4]]))
	return {"key": key, "collide": collide, "f": faces}


# ------------------------------------------------------------------------------------------------- measuring

static func _vid(p: Vector3) -> Vector3i:
	return Vector3i((p * 500.0).round())


static func points(sol: Dictionary) -> Array:
	var out := {}
	for f: Dictionary in sol["f"]:
		for p: Vector3 in f["p"]:
			out[_vid(p)] = p
	return out.values()


static func centre(pts: Array) -> Vector3:
	var c := Vector3.ZERO
	for p: Vector3 in pts:
		c += p
	return c / maxf(1.0, float(pts.size()))


static func bounds(pts: Array) -> AABB:
	var b := AABB(pts[0], Vector3.ZERO)
	for p: Vector3 in pts:
		b = b.expand(p)
	return b


## a face's outward normal (Newell), turned away from the solid's middle
static func face_normal(p: Array, mid: Vector3) -> Vector3:
	var n := Vector3.ZERO
	for i in range(p.size()):
		var a: Vector3 = p[i]
		var b: Vector3 = p[(i + 1) % p.size()]
		n += Vector3((a.y - b.y) * (a.z + b.z), (a.z - b.z) * (a.x + b.x), (a.x - b.x) * (a.y + b.y))
	n = n.normalized()
	if n.dot(centre(p) - mid) < 0.0:
		n = -n
	return n


## the least thickness across any face
static func thickness(sol: Dictionary) -> float:
	var pts := points(sol)
	var mid := centre(pts)
	var out := INF
	for f: Dictionary in sol["f"]:
		var n := face_normal(f["p"], mid)
		if n.length_squared() < 0.5:
			continue
		var at: Vector3 = (f["p"] as Array)[0]
		var deep := 0.0
		for p: Vector3 in pts:
			deep = maxf(deep, (at - p).dot(n))
		if deep > 1e-4:
			out = minf(out, deep)
	return 0.0 if out == INF else out


# ------------------------------------------------------------------------------------------------- cutting and moving

## the part of a solid with n . p <= d, closed with a new face; {} if nothing is left
static func clip(sol: Dictionary, n: Vector3, d: float, fresh := true, seam := true) -> Dictionary:
	var faces: Array = []
	var cut := {}
	var changed := false
	for f: Dictionary in sol["f"]:
		var p: Array = f["p"]
		var fn: Array = f["n"]
		var op: Array = []
		var on: Array = []
		for i in range(p.size()):
			var j := (i + 1) % p.size()
			var a: Vector3 = p[i]
			var b: Vector3 = p[j]
			var da := n.dot(a) - d
			var db := n.dot(b) - d
			if da <= 1e-4:
				op.append(a)
				if not fn.is_empty():
					on.append(fn[i])
				if da >= -1e-4:
					cut[_vid(a)] = a
			else:
				changed = true
			if (da < -1e-4 and db > 1e-4) or (da > 1e-4 and db < -1e-4):
				var t := da / (da - db)
				var x := a.lerp(b, t)
				op.append(x)
				if not fn.is_empty():
					on.append((fn[i] as Vector3).lerp(fn[j], t).normalized())
				cut[_vid(x)] = x
		if op.size() >= 3:
			faces.append(face(op, on, bool(f["fr"]), bool(f["seam"])))
	if not changed:
		return sol
	var ring: Array = cut.values()
	if ring.size() >= 3:
		var mid := centre(ring)
		var u := n.cross(Vector3.RIGHT if absf(n.x) < 0.9 else Vector3.UP).normalized()
		var v := n.cross(u)
		ring.sort_custom(func(a: Vector3, b: Vector3) -> bool:
			return atan2((a - mid).dot(v), (a - mid).dot(u)) < atan2((b - mid).dot(v), (b - mid).dot(u)))
		faces.append(face(ring, [], fresh, seam))
	if faces.size() < 4:
		return {}
	var out := {"key": sol["key"], "collide": sol["collide"], "f": faces}
	return out if thickness(out) > 0.05 else {}


static func moved(sol: Dictionary, t: Transform3D) -> Dictionary:
	var faces: Array = []
	for f: Dictionary in sol["f"]:
		var p: Array = []
		var n: Array = []
		for q: Vector3 in f["p"]:
			p.append(t * q)
		for q: Vector3 in f["n"]:
			n.append((t.basis * q).normalized())
		faces.append(face(p, n, bool(f["fr"]), bool(f["seam"])))
	var out := {"key": sol["key"], "collide": sol["collide"], "f": faces}
	if sol.has("held"):
		# a turned solid names its corners afresh
		var was := centre(points(sol))
		var now := centre(points(out))
		var held := {}
		for p: Vector3 in points(sol):
			if (sol["held"] as Dictionary).has(_rel(p, was)):
				held[_rel(t * p, now)] = true
		out["held"] = held
	return out


# ------------------------------------------------------------------------------------------------- how a corner wears

## a corner's name within its own solid: unchanged when the solid is moved
static func _rel(p: Vector3, mid: Vector3) -> Vector3i:
	return Vector3i(((p - mid) * 20.0).round())


## marks the corners that sit on or in another solid: a joint is no exposed edge, so they are left sharp (sol["held"])
static func keep_joints(list: Array) -> void:
	var info: Array = []
	for s: Dictionary in list:
		var pts := points(s)
		var mid := centre(pts)
		var planes: Array = []
		for f: Dictionary in s["f"]:
			var n := face_normal(f["p"], mid)
			if n.length_squared() > 0.5:
				planes.append(Plane(n, (f["p"] as Array)[0]))
		info.append({"pts": pts, "mid": mid, "planes": planes, "box": bounds(pts).grow(TOL)})
	for i in range(list.size()):
		var held := {}
		for j in range(list.size()):
			if i == j or not (info[i]["box"] as AABB).intersects(info[j]["box"] as AABB):
				continue
			for p: Vector3 in info[i]["pts"]:
				if not (info[j]["box"] as AABB).has_point(p):
					continue
				var inside := true
				for pl: Plane in info[j]["planes"]:
					if pl.distance_to(p) > TOL:
						inside = false
						break
				if inside:
					held[_rel(p, info[i]["mid"])] = true
		list[i]["held"] = held


## where each face's corners end up once worn: [[Vector3 per corner] per face]. Keyed on the corner's place within its own
## solid, so a solid keeps its wear however it is moved afterwards
static func worn(sol: Dictionary, wear: float, sc: float) -> Array:
	var amp := wear * minf(0.36 * sc, thickness(sol) * 0.28)
	if str(sol["key"]).begins_with("mega_slit") or bool(sol.get("crisp", false)):
		amp = 0.0   # glow slits, and footings: rubble has to rest on them as drawn
	var mid := centre(points(sol))
	var held: Dictionary = sol.get("held", {})
	var sharp := {}
	for f: Dictionary in sol["f"]:
		if bool(f["seam"]) or bool(f["fr"]):
			for p: Vector3 in f["p"]:
				sharp[_vid(p)] = true
	var out: Array = []
	for f: Dictionary in sol["f"]:
		var p: Array = f["p"]
		var m := p.size()
		var q: Array = []
		for i in range(m):
			var at: Vector3 = p[i]
			var prev: Vector3 = p[(i + m - 1) % m]
			var next: Vector3 = p[(i + 1) % m]
			var c := 0.0
			var id := _rel(at, mid)
			if amp > 0.0 and not sharp.has(_vid(at)) and not held.has(id):
				var h := KRandM.hash_ints(611, [id.x, id.y, id.z])
				c = amp * (0.45 + 1.1 * KRandM.unit(h))
				if KRandM.unit(KRandM.mix32(h + 5)) < 0.22 * wear:
					c *= 3.2   # a corner knocked off
				c = minf(c, 0.4 * minf(at.distance_to(prev), at.distance_to(next)))
			q.append(at + ((prev - at).normalized() + (next - at).normalized()) * c)
		out.append(q)
	return out


## the separating-axis record of a solid as worn: its worn corners, against the sharp solid's axes
static func worn_sat(sol: Dictionary, corners: Array) -> Dictionary:
	var core := sat(sol)
	var pts := {}
	for q: Array in corners:
		for p: Vector3 in q:
			pts[_vid(p)] = p
	core["pts"] = pts.values()
	core["box"] = bounds(pts.values())
	return core


# ------------------------------------------------------------------------------------------------- what touches what

static func _add_dir(into: Dictionary, d: Vector3) -> void:
	if d.length_squared() < 1e-10:
		return
	var u := d.normalized()
	var k := Vector3i((u * 1000.0).round())
	if not into.has(k) and not into.has(-k):
		into[k] = u


## the separating-axis record of a convex solid: {"pts", "n", "e", "box"}
static func sat(sol: Dictionary) -> Dictionary:
	var pts := points(sol)
	var mid := centre(pts)
	var normals := {}
	var edges := {}
	for f: Dictionary in sol["f"]:
		var p: Array = f["p"]
		_add_dir(normals, face_normal(p, mid))
		for i in range(p.size()):
			_add_dir(edges, (p[(i + 1) % p.size()] as Vector3) - (p[i] as Vector3))
	return {"pts": pts, "n": normals.values(), "e": edges.values(), "box": bounds(pts)}


static func _apart(a: Array, b: Array, axis: Vector3) -> bool:
	var a0 := INF
	var a1 := -INF
	for p: Vector3 in a:
		var d := p.dot(axis)
		a0 = minf(a0, d)
		a1 = maxf(a1, d)
	var b0 := INF
	var b1 := -INF
	for p: Vector3 in b:
		var d := p.dot(axis)
		b0 = minf(b0, d)
		b1 = maxf(b1, d)
	return b0 - a1 > TOL or a0 - b1 > TOL


static func touch(A: Dictionary, Bs: Dictionary) -> bool:
	if not (A["box"] as AABB).grow(TOL).intersects(Bs["box"] as AABB):
		return false
	for n: Vector3 in A["n"]:
		if _apart(A["pts"], Bs["pts"], n):
			return false
	for n: Vector3 in Bs["n"]:
		if _apart(A["pts"], Bs["pts"], n):
			return false
	for ea: Vector3 in A["e"]:
		for eb: Vector3 in Bs["e"]:
			var x := ea.cross(eb)
			if x.length_squared() > 1e-8 and _apart(A["pts"], Bs["pts"], x.normalized()):
				return false
	return true


static func _root(parent: Array, i: int) -> int:
	while parent[i] != i:
		parent[i] = parent[parent[i]]
		i = parent[i]
	return i


## groups of indices into records of sat(): each group is held together by touching
static func clusters(recs: Array) -> Array:
	var parent: Array = range(recs.size())
	for i in range(recs.size()):
		for j in range(i + 1, recs.size()):
			if _root(parent, i) != _root(parent, j) and touch(recs[i], recs[j]):
				parent[_root(parent, i)] = _root(parent, j)
	var out := {}
	for i in range(recs.size()):
		var r := _root(parent, i)
		if not out.has(r):
			out[r] = []
		(out[r] as Array).append(i)
	return out.values()


## drops every touching group onto what lies under it (under: Callable (point) -> support height at that point). seat false:
## only groups that hang in the air move; seat true: every group is set sink metres into its support. wear and sc: as the
## solids will be drawn, so that what touches only along a worn-off edge counts as apart
static func settle(list: Array, under: Callable, wear: float, sc: float, sink := 0.0, seat := false) -> void:
	var recs: Array = []
	for s: Dictionary in list:
		recs.append(worn_sat(s, worn(s, wear, sc)))
	for group: Array in clusters(recs):
		var gap := INF
		for i: int in group:
			for p: Vector3 in recs[i]["pts"]:
				gap = minf(gap, p.y - float(under.call(p)))
		if seat or gap > 0.02:
			var t := Transform3D(Basis.IDENTITY, Vector3(0.0, -(gap + sink), 0.0))
			for i: int in group:
				list[i] = moved(list[i], t)


## after settle() over a surface that is not all solid (a heap's thin rim past a step): any group that touches the support
## (a sat record) nowhere and still hangs over `under` is dropped on to it
static func land(list: Array, support: Dictionary, under: Callable, wear: float, sc: float) -> void:
	var recs: Array = [support]
	for s: Dictionary in list:
		recs.append(worn_sat(s, worn(s, wear, sc)))
	for group: Array in clusters(recs):
		if group.has(0):
			continue
		var gap := INF
		for i: int in group:
			for p: Vector3 in recs[i]["pts"]:
				gap = minf(gap, p.y - float(under.call(p)))
		if gap > 0.02:
			var t := Transform3D(Basis.IDENTITY, Vector3(0.0, -gap, 0.0))
			for i: int in group:
				list[i - 1] = moved(list[i - 1], t)


# ------------------------------------------------------------------------------------------------- wearing and drawing

## draws a solid into B with its corners and edges worn round by `wear` (0 sharp to 1). UV carries what the shader weathers
## by: x the height over the ground (height: Callable (point) -> m), y the wear, plus 2 on a fresh break, plus 4 x code (the
## inlay, kmega_inlay.code_of)
static func emit(B: KBuildM, sol: Dictionary, wear: float, sc: float, height: Callable, code := 0) -> void:
	var key := str(sol["key"])
	var pts := points(sol)
	var mid := centre(pts)
	var at := worn(sol, wear, sc)
	var tris: Array = []
	var edges := {}
	var corners := {}
	var put := func(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3, fr: float) -> void:
		var y := wear + 2.0 * fr + 4.0 * float(code)
		tris.append([a, b, c, na, nb, nc, Vector2(height.call(a), y), Vector2(height.call(b), y), Vector2(height.call(c), y)])
	var faces: Array = sol["f"]
	for k in range(faces.size()):
		var f: Dictionary = faces[k]
		var p: Array = f["p"]
		var fn: Array = f["n"]
		var flat := face_normal(p, mid)
		var q: Array = at[k]
		var nn: Array = []
		var m := p.size()
		for i in range(m):
			nn.append(flat if fn.is_empty() else (fn[i] as Vector3))
			var id := _vid(p[i])
			if not corners.has(id):
				corners[id] = []
			(corners[id] as Array).append([q[i], nn[i]])
		var fr := 1.0 if bool(f["fr"]) else 0.0
		for i in range(1, m - 1):
			put.call(q[0], q[i], q[i + 1], nn[0], nn[i], nn[i + 1], fr)
		for i in range(m):
			var j := (i + 1) % m
			var a := _vid(p[i])
			var b := _vid(p[j])
			if a == b:
				continue
			var swap := a > b
			var ek := [b, a] if swap else [a, b]
			if not edges.has(ek):
				edges[ek] = []
			(edges[ek] as Array).append([q[j], q[i], nn[j], nn[i]] if swap else [q[i], q[j], nn[i], nn[j]])
	if wear > 0.0:
		for ek: Array in edges.keys():
			var two: Array = edges[ek]
			if two.size() != 2:
				continue
			var u: Array = two[0]
			var v: Array = two[1]
			put.call(u[0], u[1], v[1], u[2], u[3], v[3], 0.0)
			put.call(u[0], v[1], v[0], u[2], v[3], v[2], 0.0)
		for id: Vector3i in corners.keys():
			var ring: Array = corners[id]
			if ring.size() < 3:
				continue
			var c := Vector3.ZERO
			var axis := Vector3.ZERO
			for e: Array in ring:
				c += e[0]
				axis += e[1]
			c /= float(ring.size())
			axis = axis.normalized()
			var u := axis.cross(Vector3.RIGHT if absf(axis.x) < 0.9 else Vector3.UP).normalized()
			var v := axis.cross(u)
			ring.sort_custom(func(a: Array, b: Array) -> bool:
				return atan2(((a[0] as Vector3) - c).dot(v), ((a[0] as Vector3) - c).dot(u)) < atan2(((b[0] as Vector3) - c).dot(v), ((b[0] as Vector3) - c).dot(u)))
			for i in range(1, ring.size() - 1):
				put.call(ring[0][0], ring[i][0], ring[i + 1][0], ring[0][1], ring[i][1], ring[i + 1][1], 0.0)
	B.hull(key, tris, PackedVector3Array(pts), bool(sol["collide"]), worn_sat(sol, at))
