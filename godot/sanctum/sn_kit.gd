extends RefCounted
## THE MASON (2026-12-23): the geometry of a grand interior, written once and used by every room of the Sanctum. A kit gathers
## triangles by material key in its zone's own axes, with UVs IN METRES (a stone is the same size on every wall, a face at any
## angle unstretched, coplanar faces continuous) and tangents, plus its volumetric colliders and its parts (drawn many times by
## MultiMesh). It knows nothing of rooms: godot/sanctum/sn_z_*.gd compose it, any arcology, palace or monastery can.
##   push(xf) / pop()                     draw in another frame
##   face(key, pts, n)                    a convex polygon facing n; its own UV frame (u level, v down the face)
##   flat(key, poly, y, up, uvrot)        a level polygon (concave allowed), a floor or a ceiling
##   band(key, outer, inner, y, up)       the level ring between two outlines of the same corners
##   bx(key, x0,y0,z0, x1,y1,z1, ch, skip) a box by its two corners, its edges cut by ch; skip "bn": those sides not drawn
##   prism / taper                        an outline raised, or drawn to another outline of the same corners
##   sweep(key, path, prof, y, o)         a moulding: the profile [(out, up)] run along a level path, corners mitred
##   wall(key, a, b, t, y0, y1, ops, o)   a wall with openings: any number, stepped or lancet heads, recessed orders, fills
##   cruci(hw, hd, n, s)                  the stepped plan every Eternian pier has; pier() raises one with base and head
##   lathe / tube / ball / sheet          turned, bent, round and draped things, smooth
##   stair                                treads and a ramp under them for the feet
##   part(name) -> kit; put(name, xf)     a part, and where it stands (its colliders with it)
##   sol_box / sol_hull / sol_cyl / sol_prism     colliders: boxes, convex hulls, cylinders, a level outline's hull; never a one-sided trimesh
## Winding: Godot's front face is clockwise; every face here is wound from its normal, whatever order its corners come in.

const Self := preload("res://sanctum/sn_kit.gd")


class Buf:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var t := PackedFloat32Array()
	var u := PackedVector2Array()
	var i := PackedInt32Array()
	var fitted := false      # (some of it was cut smaller for a lamp: it has to stay so)


var bufs := {}
var xf := Transform3D.IDENTITY
var cols: Array = []          # {k, xf, size | pts | r, h}
var parts := {}               # name -> kit
var puts := {}                # name -> [Transform3D]
var part_far := {}            # name -> metres past which it is not drawn
var part_calm := {}           # name -> true: it throws no shadow (small, many, or flat against what does)
var part_stands := {}         # name -> true: it is in STANDS too
var pid := 0                  # the next panel's number: it stands in the whole part of a panel's u
var apart: Array[AABB] = []   # the rooms of a zone of many rooms, each to be meshes of its own (`_pieces`)
var _st: Array = []


func push(t: Transform3D) -> void:
	_st.append(xf)
	xf = xf * t


func pop() -> void:
	xf = _st.pop_back()


func at(p: Vector3, yaw := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), p)


func buf(key: String) -> Buf:
	var b: Buf = bufs.get(key)
	if b == null:
		b = Buf.new()
		bufs[key] = b
	return b


func tris() -> int:
	var c := 0
	for b: Buf in bufs.values():
		c += b.i.size() / 3
	return c


# ------------------------------------------------------------------ faces
func face(key: String, pts: PackedVector3Array, n: Vector3, uo := Vector2.ZERO) -> void:
	var b := buf(key)
	var base := b.v.size()
	var m := pts.size()
	var N := (xf.basis * n).normalized()
	var ua := Vector3.UP.cross(N).normalized() if absf(N.y) < 0.92 else (Vector3.RIGHT - N * N.x).normalized()
	var ub := N.cross(ua)
	var w := PackedVector3Array()
	w.resize(m)
	for j in m:
		w[j] = xf * pts[j]
	var nw := Vector3.ZERO
	for j in range(1, m - 1):
		nw += (w[j] - w[0]).cross(w[j + 1] - w[0])
	if nw.length_squared() < 1e-12:
		return
	b.v.append_array(w)
	for j in m:
		b.n.append(N)
		b.t.append(ua.x)
		b.t.append(ua.y)
		b.t.append(ua.z)
		b.t.append(1.0)
		b.u.append(Vector2(w[j].dot(ua), -w[j].dot(ub)) + uo)
	var cw := nw.dot(N) < 0.0
	for j in range(1, m - 1):
		b.i.append(base)
		b.i.append(base + j if cw else base + j + 1)
		b.i.append(base + j + 1 if cw else base + j)


func quad(key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, uo := Vector2.ZERO) -> void:
	face(key, PackedVector3Array([a, b, c, d]), n, uo)


## a quad whose UV runs 0..1 (u along a->b, v from the top edge down): pictures, screens, panels with their own drawing
func panel(key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, ur := Vector2(0, 1)) -> void:
	# a, b: the foot, left to right as seen; c, d: the head, right to left; ur: which part of the picture, left to right, is here
	var bf := buf(key)
	var base := bf.v.size()
	var N := (xf.basis * n).normalized()
	var ua := (xf.basis * (b - a)).normalized()
	var w := 1.0 if N.cross(ua).dot(xf.basis * (d - a)) > 0.0 else -1.0
	for p: Vector3 in [a, b, c, d]:
		bf.v.append(xf * p)
		bf.n.append(N)
		bf.t.append_array(PackedFloat32Array([ua.x, ua.y, ua.z, w]))
	var u0 := pid + maxf(ur.x, 0.0005)
	var u1 := pid + minf(ur.y, 0.9995)
	pid += 1
	bf.u.append_array(PackedVector2Array([Vector2(u0, 1), Vector2(u1, 1), Vector2(u1, 0), Vector2(u0, 0)]))
	var cw := (bf.v[base + 1] - bf.v[base]).cross(bf.v[base + 2] - bf.v[base]).dot(N) < 0.0
	bf.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3] if cw else [base, base + 2, base + 1, base, base + 3, base + 2]))


## one picture on a strip that bends (a frond, a strap of leaf): its two edges from the foot to the tip
func strip(key: String, l: PackedVector3Array, r: PackedVector3Array, up := Vector3.UP) -> void:
	var bf := buf(key)
	var m := l.size() - 1
	for j in m:
		var base := bf.v.size()
		var n := (r[j] - l[j]).cross(l[j + 1] - l[j])
		n = (xf.basis * (n if n.dot(up) > 0.0 else -n)).normalized()
		var ua := (xf.basis * (r[j] - l[j])).normalized()
		for p: Vector3 in [l[j], r[j], r[j + 1], l[j + 1]]:
			bf.v.append(xf * p)
			bf.n.append(n)
			bf.t.append_array(PackedFloat32Array([ua.x, ua.y, ua.z, 1.0]))
		var v0 := 1.0 - float(j) / m
		var v1 := 1.0 - float(j + 1) / m
		bf.u.append_array(PackedVector2Array([Vector2(pid + 0.0005, v0), Vector2(pid + 0.9995, v0), Vector2(pid + 0.9995, v1), Vector2(pid + 0.0005, v1)]))
		var cw := (bf.v[base + 1] - bf.v[base]).cross(bf.v[base + 2] - bf.v[base]).dot(n) < 0.0
		bf.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3] if cw else [base, base + 2, base + 1, base, base + 3, base + 2]))
	pid += 1


func flat(key: String, poly: PackedVector2Array, y: float, up := true, uo := Vector2.ZERO) -> void:
	var idx := Geometry2D.triangulate_polygon(poly)
	if idx.is_empty():
		return
	var b := buf(key)
	var base := b.v.size()
	var N := (xf.basis * (Vector3.UP if up else Vector3.DOWN)).normalized()
	var ua := (Vector3.RIGHT - N * N.x).normalized() if absf(N.y) > 0.92 else Vector3.UP.cross(N).normalized()
	var ub := N.cross(ua)
	for p: Vector2 in poly:
		var w := xf * Vector3(p.x, y, p.y)
		b.v.append(w)
		b.n.append(N)
		b.t.append_array(PackedFloat32Array([ua.x, ua.y, ua.z, 1.0]))
		b.u.append(Vector2(w.dot(ua), -w.dot(ub)) + uo)
	for j in range(0, idx.size(), 3):
		var a0 := base + idx[j]
		var a1 := base + idx[j + 1]
		var a2 := base + idx[j + 2]
		if (b.v[a1] - b.v[a0]).cross(b.v[a2] - b.v[a0]).dot(N) > 0.0:
			var tmp := a1
			a1 = a2
			a2 = tmp
		b.i.append(a0)
		b.i.append(a1)
		b.i.append(a2)


func band(key: String, outer: PackedVector2Array, inner: PackedVector2Array, y: float, up := true) -> void:
	var m := outer.size()
	var n := Vector3.UP if up else Vector3.DOWN
	for j in m:
		var k := (j + 1) % m
		quad(key, Vector3(outer[j].x, y, outer[j].y), Vector3(outer[k].x, y, outer[k].y), Vector3(inner[k].x, y, inner[k].y), Vector3(inner[j].x, y, inner[j].y), n)


# ------------------------------------------------------------------ boxes and prisms
func bx(key: String, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, ch := 0.0, skip := "") -> void:
	var e := not skip.contains("e")
	var w := not skip.contains("w")
	var t := not skip.contains("t")
	var b := not skip.contains("b")
	var n := not skip.contains("n")
	var s := not skip.contains("s")
	var ax0 := ch if w else 0.0
	var ax1 := ch if e else 0.0
	var ay0 := ch if b else 0.0
	var ay1 := ch if t else 0.0
	var az0 := ch if n else 0.0
	var az1 := ch if s else 0.0
	var X0 := x0 + ax0
	var X1 := x1 - ax1
	var Y0 := y0 + ay0
	var Y1 := y1 - ay1
	var Z0 := z0 + az0
	var Z1 := z1 - az1
	if e:
		quad(key, Vector3(x1, Y0, Z0), Vector3(x1, Y1, Z0), Vector3(x1, Y1, Z1), Vector3(x1, Y0, Z1), Vector3.RIGHT)
	if w:
		quad(key, Vector3(x0, Y0, Z0), Vector3(x0, Y1, Z0), Vector3(x0, Y1, Z1), Vector3(x0, Y0, Z1), Vector3.LEFT)
	if t:
		quad(key, Vector3(X0, y1, Z0), Vector3(X1, y1, Z0), Vector3(X1, y1, Z1), Vector3(X0, y1, Z1), Vector3.UP)
	if b:
		quad(key, Vector3(X0, y0, Z0), Vector3(X1, y0, Z0), Vector3(X1, y0, Z1), Vector3(X0, y0, Z1), Vector3.DOWN)
	if s:
		quad(key, Vector3(X0, Y0, z1), Vector3(X1, Y0, z1), Vector3(X1, Y1, z1), Vector3(X0, Y1, z1), Vector3.BACK)
	if n:
		quad(key, Vector3(X0, Y0, z0), Vector3(X1, Y0, z0), Vector3(X1, Y1, z0), Vector3(X0, Y1, z0), Vector3.FORWARD)
	if ch <= 0.0:
		return
	for sx: int in [0, 1]:
		if not (e if sx == 1 else w):
			continue
		var x := x1 if sx == 1 else x0
		var xi := X1 if sx == 1 else X0
		var fx := 1.0 if sx == 1 else -1.0
		for sy: int in [0, 1]:
			if not (t if sy == 1 else b):
				continue
			var y := y1 if sy == 1 else y0
			var yi := Y1 if sy == 1 else Y0
			quad(key, Vector3(x, yi, Z0), Vector3(xi, y, Z0), Vector3(xi, y, Z1), Vector3(x, yi, Z1), Vector3(fx, 1.0 if sy == 1 else -1.0, 0))
		for sz: int in [0, 1]:
			if not (s if sz == 1 else n):
				continue
			var z := z1 if sz == 1 else z0
			var zi := Z1 if sz == 1 else Z0
			quad(key, Vector3(x, Y0, zi), Vector3(xi, Y0, z), Vector3(xi, Y1, z), Vector3(x, Y1, zi), Vector3(fx, 0, 1.0 if sz == 1 else -1.0))
	for sy: int in [0, 1]:
		if not (t if sy == 1 else b):
			continue
		var y := y1 if sy == 1 else y0
		var yi := Y1 if sy == 1 else Y0
		for sz: int in [0, 1]:
			if not (s if sz == 1 else n):
				continue
			var z := z1 if sz == 1 else z0
			var zi := Z1 if sz == 1 else Z0
			quad(key, Vector3(X0, yi, z), Vector3(X0, y, zi), Vector3(X1, y, zi), Vector3(X1, yi, z), Vector3(0, 1.0 if sy == 1 else -1.0, 1.0 if sz == 1 else -1.0))
			for sx: int in [0, 1]:
				if not (e if sx == 1 else w):
					continue
				var x := x1 if sx == 1 else x0
				var xi := X1 if sx == 1 else X0
				face(key, PackedVector3Array([Vector3(x, yi, zi), Vector3(xi, y, zi), Vector3(xi, yi, z)]), Vector3(1.0 if sx == 1 else -1.0, 1.0 if sy == 1 else -1.0, 1.0 if sz == 1 else -1.0))


## a box and its collider
func sb(key: String, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, ch := 0.0, skip := "") -> void:
	bx(key, x0, y0, z0, x1, y1, z1, ch, skip)
	sol_box(x0, y0, z0, x1, y1, z1)


static func area2(p: PackedVector2Array) -> float:
	var a := 0.0
	for i in p.size():
		var b := p[(i + 1) % p.size()]
		a += p[i].x * b.y - b.x * p[i].y
	return a * 0.5


## the level outline `poly` raised from y0 to y1; o: top (true), bot (false), topkey, smooth (round things)
func prism(key: String, poly: PackedVector2Array, y0: float, y1: float, o := {}) -> void:
	taper(key, poly, y0, poly, y1, o)


func taper(key: String, p0: PackedVector2Array, y0: float, p1: PackedVector2Array, y1: float, o := {}) -> void:
	var m := p0.size()
	var sg := 1.0 if area2(p0) > 0.0 else -1.0
	if o.get("in", false):      # (the inside of a basin: its sides look at one another)
		sg = -sg
	var smooth: bool = o.get("smooth", false)
	if smooth:
		var r0 := PackedVector3Array()   # (a packed array taken out of an Array by a cast is a copy: build them by name)
		var r1 := PackedVector3Array()
		for j in m + 1:
			var q0 := p0[j % m]
			var q1 := p1[j % m]
			r0.append(Vector3(q0.x, y0, q0.y))
			r1.append(Vector3(q1.x, y1, q1.y))
		sheet(key, [r0, r1], true, -sg)      # (a sheet's own side is the other one: with sg every round thing made here was inside out, the giants' collars and the pilgrims' packs)
	else:
		for j in m:
			var k := (j + 1) % m
			var e := p0[k] - p0[j]
			var e1 := p1[k] - p1[j]
			if e.length_squared() < 1e-9 and e1.length_squared() < 1e-9:
				continue
			var dir := (e if e.length_squared() > 1e-9 else e1).normalized()
			var a := Vector3(p0[j].x, y0, p0[j].y)
			var b := Vector3(p0[k].x, y0, p0[k].y)
			var c := Vector3(p1[k].x, y1, p1[k].y)
			var d := Vector3(p1[j].x, y1, p1[j].y)
			var out := Vector3(dir.y, 0, -dir.x) * sg
			var nn := (c - a).cross(d - b)
			nn = nn.normalized() if nn.length_squared() > 1e-12 else out
			if nn.dot(out) < 0.0:
				nn = -nn
			quad(key, a, b, c, d, nn)
	if o.get("top", true):
		flat(str(o.get("topkey", key)), p1, y1, true)
	if o.get("bot", false):
		flat(str(o.get("botkey", key)), p0, y0, false)


## the stepped plan of an Eternian pier: a rectangle of half sizes hw, hd whose corners go in by n steps of s
static func cruci(hw: float, hd: float, n: int, s: float, c := Vector2.ZERO) -> PackedVector2Array:
	var q := PackedVector2Array()
	for j in n + 1:
		q.append(Vector2(hw - s * j, hd - s * (n - j)))
		if j < n:
			q.append(Vector2(hw - s * (j + 1), hd - s * (n - j)))
	# q runs from the +x side to the +z side of one corner
	var out := PackedVector2Array()
	for k in 4:
		var part: Array = []
		for p: Vector2 in q:
			part.append(p)
		match k:
			1: part = part.map(func(p: Vector2) -> Vector2: return Vector2(-p.x, p.y))
			2: part = part.map(func(p: Vector2) -> Vector2: return Vector2(-p.x, -p.y))
			3: part = part.map(func(p: Vector2) -> Vector2: return Vector2(p.x, -p.y))
		if k % 2 == 1:
			part.reverse()
		for p: Vector2 in part:
			out.append(c + p)
	return out


static func scaled(p: PackedVector2Array, k: float, c := Vector2.ZERO) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in p:
		out.append(c + (q - c) * k)
	return out


## a convex outline moved in (d > 0) or out, corners mitred
static func inset(p: PackedVector2Array, d: float) -> PackedVector2Array:
	var m := p.size()
	var sg := 1.0 if area2(p) > 0.0 else -1.0
	var out := PackedVector2Array()
	for j in m:
		var e0 := (p[j] - p[(j - 1 + m) % m]).normalized()
		var e1 := (p[(j + 1) % m] - p[j]).normalized()
		var n0 := Vector2(-e0.y, e0.x) * sg
		var n1 := Vector2(-e1.y, e1.x) * sg
		out.append(p[j] + (n0 + n1) / maxf(0.2, 1.0 + n0.dot(n1)) * d)
	return out


## a pier: a stepped plan, a base of `base` steps, a head that opens by `head` steps of `hs`; o: chan (a channel key let into each face)
func pier(key: String, c: Vector2, y0: float, y1: float, hw: float, hd: float, n: int, s: float, o := {}) -> void:
	var base: int = o.get("base", 2)
	var bs: float = o.get("bs", 0.16)
	var bh: float = o.get("bh", 0.42)
	var head: int = o.get("head", 0)
	var hs: float = o.get("hs", 0.3)
	var hh: float = o.get("hh", 0.5)
	var bk: String = o.get("basekey", key)
	var y := y0
	for j in base:
		var g := bs * (base - j)
		prism(bk, cruci(hw + g, hd + g, n, s, c), y, y + bh)
		y += bh
	var top := y1 - head * hh
	prism(key, cruci(hw, hd, n, s, c), y, top, {"top": false})
	for j in head:
		var g := hs * (j + 1)
		var pl := cruci(hw + g, hd + g, n, s, c)
		prism(str(o.get("headkey", key)), pl, top + j * hh, top + (j + 1) * hh, {"top": j == head - 1 and bool(o.get("top", false)), "bot": true})
	if o.get("solid", true):
		sol_prism(cruci(hw + bs * base, hd + bs * base, n, s, c), y0, minf(y1, y0 + 6.0))


# ------------------------------------------------------------------ mouldings
## prof: [(out, up)]: `out` runs from the path toward `at` (o.at, a point on that side; the centre of a closed path by default)
func sweep(key: String, path: PackedVector2Array, prof: PackedVector2Array, y: float, o := {}) -> void:
	var closed: bool = o.get("closed", false)
	var m := path.size()
	var c := Vector2.ZERO
	for p: Vector2 in path:
		c += p / m
	var to: Vector2 = o.get("at", c)
	var segs := m if closed else m - 1
	var turn: Variant = o.get("flip", false)      # (true, or -1.0: the skin shows its other side)
	var fs := -1.0 if (turn if turn is bool else float(turn) < 0.0) else 1.0
	var sg := 1.0
	var d0 := (path[1] - path[0]).normalized()
	if Vector2(-d0.y, d0.x).dot(to - (path[0] + path[1]) * 0.5) < 0.0:
		sg = -1.0
	var mit := PackedVector2Array()
	for j in m:
		var has0 := closed or j > 0
		var has1 := closed or j < m - 1
		var e0 := (path[j] - path[(j - 1 + m) % m]).normalized() if has0 else Vector2.ZERO
		var e1 := (path[(j + 1) % m] - path[j]).normalized() if has1 else Vector2.ZERO
		var n0 := Vector2(-e0.y, e0.x) * sg
		var n1 := Vector2(-e1.y, e1.x) * sg
		if not has0:
			mit.append(n1)
		elif not has1:
			mit.append(n0)
		else:
			mit.append((n0 + n1) / maxf(0.15, 1.0 + n0.dot(n1)))
	var acc := 0.0
	for j in segs:
		var k := (j + 1) % m
		var e := path[k] - path[j]
		var L := e.length()
		if L < 1e-5:
			continue
		var nn := Vector2(-e.y, e.x) / L * sg
		for q in prof.size() - 1:
			var a := prof[q]
			var b := prof[q + 1]
			var ds := b - a
			if ds.length_squared() < 1e-10:
				continue
			# the profile runs with the solid behind it: its outward side is to the right of the run in (out, up)
			var fl := Vector2(ds.y, -ds.x).normalized() * fs
			var N := Vector3(nn.x * fl.x, fl.y, nn.y * fl.x)
			var p0 := path[j] + mit[j] * a.x
			var p1 := path[k] + mit[k] * a.x
			var p2 := path[k] + mit[k] * b.x
			var p3 := path[j] + mit[j] * b.x
			quad(key, Vector3(p0.x, y + a.y, p0.y), Vector3(p1.x, y + a.y, p1.y), Vector3(p2.x, y + b.y, p2.y), Vector3(p3.x, y + b.y, p3.y), N)
		acc += L
	if not closed and o.get("caps", false):
		for en: int in [0, 1]:
			var j := 0 if en == 0 else m - 1
			var pts := PackedVector2Array(prof)
			if pts[0].x > 0.001:      # (closed along the wall's face: a skirting's profile begins at its toe, and straight from there to its head the cap left out a corner)
				pts.insert(0, Vector2(0.0, pts[0].y))
			if pts[pts.size() - 1].x > 0.001:
				pts.append(Vector2(0.0, pts[pts.size() - 1].y))
			var idx := Geometry2D.triangulate_polygon(pts)
			var dir := (path[0] - path[1]).normalized() if en == 0 else (path[m - 1] - path[m - 2]).normalized()
			for q in range(0, idx.size(), 3):
				var f3 := PackedVector3Array()
				for r in 3:
					var pr := pts[idx[q + r]]
					var pw := path[j] + mit[j] * pr.x
					f3.append(Vector3(pw.x, y + pr.y, pw.y))
				face(key, f3, Vector3(dir.x, 0, dir.y))


## the stock profiles, as [(out, up)] from the wall's face, foot to head (the solid behind them)
static func prof_skirt(h := 0.45, d := 0.12) -> PackedVector2Array:
	return PackedVector2Array([Vector2(d, 0), Vector2(d, h * 0.62), Vector2(d * 0.62, h * 0.7), Vector2(d * 0.62, h * 0.9), Vector2(0, h)])


static func prof_string(h := 0.5, d := 0.22) -> PackedVector2Array:
	return PackedVector2Array([Vector2(0, 0), Vector2(d * 0.45, h * 0.22), Vector2(d * 0.45, h * 0.42), Vector2(d, h * 0.5), Vector2(d, h * 0.84), Vector2(0, h)])


## a stepped cornice, `n` steps out by dx and up by dy each, then back to the wall
static func prof_steps(n: int, dx: float, dy: float, back := true) -> PackedVector2Array:
	var out := PackedVector2Array([Vector2(0, 0)])
	for j in n:
		out.append(Vector2(dx * (j + 1), dy * j))
		out.append(Vector2(dx * (j + 1), dy * (j + 1)))
	if back:
		out.append(Vector2(0, dy * n))
	return out


## a stepped soffit rising inward (a coffer, a stepped vault): the ceiling side of a room
static func prof_coffer(n: int, dx: float, dy: float) -> PackedVector2Array:
	var out := PackedVector2Array([Vector2(0, 0)])
	for j in n:
		out.append(Vector2(dx * (j + 1), dy * j))
		out.append(Vector2(dx * (j + 1), dy * (j + 1)))
	return out


## a line of gold on the lip of every step of a coffer: the same path, n, dx, dy and y as the prof_coffer it lies on; b wide under the step and up its
## riser, t proud of both. (Four rooms had such lines, each reckoned by hand and each a centimetre short of the riser: in the plaster. Nobody ever saw one)
func lips(key: String, path: PackedVector2Array, n: int, dx: float, dy: float, y: float, b := 0.045, t := 0.012, o := {}) -> void:
	for q in n:
		sweep(key, inset(path, dx * (q + 1)), PackedVector2Array([Vector2(-b, 0.0), Vector2(-b, -t), Vector2(t, -t), Vector2(t, b), Vector2(0.0, b)]), y + dy * q, o)


# ------------------------------------------------------------------ walls
## the stepped outline of an opening grown by g: [[y0, y1, half width]]
static func _op_rows(op: Dictionary, g: float) -> Array:
	var w: float = op["w"]
	var y: float = op.get("y", 0.0)
	var h: float = op["h"]
	var head: String = op.get("head", "flat")
	if head == "flat":
		return [[y, y + h + g, w * 0.5 + g]]
	if head == "round":   # an oculus cut in steps: w its width, its middle at y + w / 2
		var m: int = op.get("n", 12)
		var R := w * 0.5 + g
		var rr: Array = []
		for j in m:
			var a := -R + 2.0 * R * (j + 0.5) / m
			rr.append([y + w * 0.5 - R + 2.0 * R * j / m, y + w * 0.5 - R + 2.0 * R * (j + 1) / m, sqrt(maxf(0.0, R * R - a * a))])
		return rr
	var n: int = op.get("n", 5)
	var rise: float = op.get("rise", w * 0.9)
	if op.get("even", false) and head != "step":
		# steps as WIDE as each other. By height alone (below) the first ones over the springing are a hand wide, and from twenty metres the
		# risers of three such orders are loose white squares and no arch
		var up := func(f: float) -> float: return pow(1.0 - f, 1.0 / 1.7) if head == "lancet" else pow(1.0 - f * f, 1.0 / 1.35)
		var ev: Array = []
		var was := y
		for j in n + 1:
			var f := 1.0 - float(j) / (n + 1.0)
			var top := y + h - rise + g + rise * (float(up.call(f - 0.5 / (n + 1.0))) if j < n else 1.0)
			ev.append([was, top, w * 0.5 * f + g])
			was = top
		return ev
	var out: Array = [[y, y + h - rise + g, w * 0.5 + g]]
	for j in n:
		var t := (j + 1.0) / (n + 1.0)
		var f := 1.0 - t if head == "step" else sqrt(maxf(0.0, 1.0 - pow(t, 1.35)))
		if head == "lancet":
			f = 1.0 - pow(t, 1.7)
		out.append([y + h - rise + g + rise * j / n, y + h - rise + g + rise * (j + 1) / n, w * 0.5 * f + g])
	return out


## one line of metal along the outline of a stepped head, up one jamb and down the other: it draws the curve the steps only hint at. Laid
## on the wall's face (z, the room at +z), x the opening's middle, g how far out from the opening it runs (orders x os), w its width
func fillet(key: String, op: Dictionary, g: float, x: float, z: float, w := 0.10, d := 0.05) -> void:
	var rows := _op_rows(op, g)
	for j in rows.size():
		var hw: float = rows[j][2]
		var y1: float = rows[j][1]
		for s: float in [-1.0, 1.0]:
			bx(key, x + minf(s * hw, s * (hw + w)), rows[j][0], z, x + maxf(s * hw, s * (hw + w)), y1, z + d, 0.0, "n" if j == 0 else "nb")
			if j < rows.size() - 1:
				var nx := float(rows[j + 1][2]) + w
				bx(key, x + minf(s * nx, s * (hw + w)), y1, z, x + maxf(s * nx, s * (hw + w)), y1 + w, z + d, 0.0, "nw" if s > 0.0 else "ne")
		if j == rows.size() - 1:
			bx(key, x - hw - w, y1, z, x + hw + w, y1 + w, z + d, 0.0, "n")


static func _sub(A: Array, B: Array) -> Array:
	var out: Array = []
	for a: Vector2 in A:
		var cur: Array = [a]
		for b: Vector2 in B:
			var nx: Array = []
			for c: Vector2 in cur:
				if b.y <= c.x + 1e-5 or b.x >= c.y - 1e-5:
					nx.append(c)
					continue
				if b.x > c.x + 1e-5:
					nx.append(Vector2(c.x, b.x))
				if b.y < c.y - 1e-5:
					nx.append(Vector2(b.y, c.y))
			cur = nx
		out.append_array(cur)
	return out


## how deep the reveal at s and y goes: the wall's depth, or its own opening's ("deep"). The opening that place is nearest to says it, up and
## down as well as along: a great window over a door took the door's, and stopped a hand short of its glass
static func _to(ops: Array, s: Vector2, y: float, d: float) -> float:
	var best := INF
	var deep := d
	for op: Dictionary in ops:
		var y0: float = op.get("y", 0.0)
		var off := maxf(absf((s.x + s.y) * 0.5 - float(op["s"])) - float(op["w"]) * 0.5, 0.0) + maxf(maxf(y0 - y, y - y0 - float(op["h"])), 0.0)
		if off < best:
			best = off
			deep = minf(d, float(op.get("deep", d)))
	return deep


## ops: {s: its middle along the wall, w, h, y: its sill, head: flat | step | lancet, n, rise, fill: a key behind it, fill_d, shut: nobody
## passes, deep: how far in the reveal goes (a door between two rooms, each with its own face of ONE wall: the faces stand the wall's
## thickness apart, and each side's reveal goes to the middle; else each wall's thickness stands in the other's room, a fin without a back)}. o: at (a point in the room), orders / od / os (recessed orders: how many, how deep, how wide), back, backkey, revkey, solid, sillkey,
## long: how much farther the back runs than the front, at both ends (walls round a many-sided court: outside, the corners lie farther apart)
func wall(key: String, a: Vector2, b: Vector2, t: float, y0: float, y1: float, ops := [], o := {}) -> void:
	var to: Vector2 = o.get("at", Vector2.ZERO)
	var d := b - a
	var L := d.length()
	d /= L
	var nn := Vector2(-d.y, d.x)
	if nn.dot(to - (a + b) * 0.5) < 0.0:
		nn = -nn
	var N3 := Vector3(nn.x, 0, nn.y)
	var D3 := Vector3(d.x, 0, d.y)
	var A3 := Vector3(a.x, 0, a.y)
	var orders: int = o.get("orders", 0)
	var od: float = o.get("od", 0.3)
	var os: float = o.get("os", 0.25)
	var rev: String = o.get("revkey", key)
	var P := func(s: float, y: float, dp: float) -> Vector3:
		return A3 + D3 * s - N3 * dp + Vector3(0, y, 0)
	var near := _too_near(ops, os * orders, L)
	if near != "":
		push_warning("Kit.wall: " + near)
	var prev_rows: Array = []
	for j in orders + 1:
		var g := os * (orders - j)
		var dep := od * j
		var dep1 := od * (j + 1) if j < orders else t
		var rows_by: Array = []
		var ys: Array = [y0, y1]
		for op: Dictionary in ops:
			var rw := _op_rows(op, g)
			rows_by.append(rw)
			for r: Array in rw:
				ys.append(clampf(r[0], y0, y1))
				ys.append(clampf(r[1], y0, y1))
		for rw: Array in prev_rows:
			for r: Array in rw:
				ys.append(clampf(r[0], y0, y1))
				ys.append(clampf(r[1], y0, y1))
		ys.sort()
		var bands: Array = []
		for q in ys.size() - 1:
			if ys[q + 1] - ys[q] > 1e-4:
				bands.append(Vector2(ys[q], ys[q + 1]))
		var opened := func(rb: Array, ym: float) -> Array:
			var iv: Array = []
			for q in rb.size():
				for r: Array in rb[q]:
					if ym > r[0] and ym < r[1]:
						iv.append(Vector2(maxf(0.0, float(ops[q]["s"]) - r[2]), minf(L, float(ops[q]["s"]) + r[2])))
						break
			return iv
		var last: Array = []
		var full: Array = [Vector2(0, L)]
		for q in bands.size():
			var by: Vector2 = bands[q]
			var ym := (by.x + by.y) * 0.5
			var iv: Array = opened.call(rows_by, ym)
			var solid := _sub(full, iv)
			var show := solid if j == 0 else _sub(solid, _sub(full, opened.call(prev_rows, ym)))
			for s: Vector2 in show:
				quad(key, P.call(s.x, by.x, dep), P.call(s.y, by.x, dep), P.call(s.y, by.y, dep), P.call(s.x, by.y, dep), N3)
			if j == orders and o.get("back", false):
				var lg: float = o.get("long", 0.0)
				for s: Vector2 in solid:
					var e0 := s.x - (lg if s.x < 1e-4 else 0.0)
					var e1 := s.y + (lg if s.y > L - 1e-4 else 0.0)
					quad(str(o.get("backkey", key)), P.call(e0, by.x, t), P.call(e1, by.x, t), P.call(e1, by.y, t), P.call(e0, by.y, t), -N3)
			for s: Vector2 in iv:   # the jambs
				var to1 := _to(ops, s, ym, dep1)
				if s.x > 1e-4:
					quad(rev, P.call(s.x, by.x, dep), P.call(s.x, by.y, dep), P.call(s.x, by.y, to1), P.call(s.x, by.x, to1), D3)
				if s.y < L - 1e-4:
					quad(rev, P.call(s.y, by.x, dep), P.call(s.y, by.y, dep), P.call(s.y, by.y, to1), P.call(s.y, by.x, to1), -D3)
			for s: Vector2 in _sub(last, iv):   # what the row below opens and this one shuts: a soffit
				var to1 := _to(ops, s, by.x, dep1)
				quad(rev, P.call(s.x, by.x, dep), P.call(s.y, by.x, dep), P.call(s.y, by.x, to1), P.call(s.x, by.x, to1), Vector3.DOWN)
			if q > 0:
				for s: Vector2 in _sub(iv, last):   # ... and the other way round: a sill
					var to1 := _to(ops, s, by.x, dep1)
					quad(str(o.get("sillkey", rev)), P.call(s.x, by.x, dep), P.call(s.y, by.x, dep), P.call(s.y, by.x, to1), P.call(s.x, by.x, to1), Vector3.UP)
			last = iv
		prev_rows = rows_by
	# two walls that meet in a corner share its line but not the points along it, and a thread of what is behind the house stood in it, a pixel
	# wide, here and there. So behind each end of a wall there is a strip across the line
	for e: float in [0.0, L]:
		if not ops.any(func(op: Dictionary) -> bool: return absf(e - float(op["s"])) < float(op["w"]) * 0.5 + os * orders + 0.02):
			var out := 0.0015 if e > 0.0 else -0.0015
			var back := 0.0045 if e > 0.0 else 0.003      # (not one depth: where two bays meet in line the end of the one lies over the beginning of the next)
			quad(key, P.call(minf(e + out, e - out * 7.0), y0, back), P.call(maxf(e + out, e - out * 7.0), y0, back), P.call(maxf(e + out, e - out * 7.0), y1, back), P.call(minf(e + out, e - out * 7.0), y1, back), N3)
	for op: Dictionary in ops:
		var g2 := os * orders
		if op.has("fill"):
			var fd: float = op.get("fill_d", t * 0.6)
			if fd < od * orders - 1e-3:      # (it stands in one of the wider orders: a gap all round it, and one sees past its edge)
				push_warning("Kit.wall: a fill %.2f m deep behind %d orders of %.2f m" % [fd, orders, od])
			var s0: float = float(op["s"]) - float(op["w"]) * 0.5 - 0.02
			var s1: float = float(op["s"]) + float(op["w"]) * 0.5 + 0.02
			var fy0: float = op.get("y", 0.0)
			var fy1: float = fy0 + float(op["h"])
			if op.get("metres", false):
				quad(str(op["fill"]), P.call(s0, fy0, fd), P.call(s1, fy0, fd), P.call(s1, fy1, fd), P.call(s0, fy1, fd), N3)
			else:   # panel wants its foot left to right as the room sees it
				var lf := N3.cross(D3).y > 0.0
				panel(str(op["fill"]), P.call(s0 if lf else s1, fy0, fd), P.call(s1 if lf else s0, fy0, fd), P.call(s1 if lf else s0, fy1, fd), P.call(s0 if lf else s1, fy1, fd), N3)
		if float(op.get("y", 0.0)) <= y0 + 1e-3 and not op.has("nosill"):   # a door's threshold, the wall's depth
			var h0: float = float(op["s"]) - float(op["w"]) * 0.5 - g2
			var h1: float = float(op["s"]) + float(op["w"]) * 0.5 + g2
			var sk := str(o.get("sillkey", rev))
			var t1 := minf(t, float(op.get("deep", t)))
			quad(sk, P.call(h0, y0 + 0.004, 0.0), P.call(h1, y0 + 0.004, 0.0), P.call(h1, y0 + 0.004, t1), P.call(h0, y0 + 0.004, t1), Vector3.UP)
			for e in 2:      # (its two edges, or the sky shines through four millimetres under every door in the house)
				quad(sk, P.call(h0, y0 - 0.03, t1 * e), P.call(h1, y0 - 0.03, t1 * e), P.call(h1, y0 + 0.004, t1 * e), P.call(h0, y0 + 0.004, t1 * e), N3 * (1.0 - 2.0 * e))
	if o.get("solid", true):
		var ev: Array = [y0, y1]
		for op: Dictionary in ops:
			if not op.get("shut", false):
				ev.append(clampf(op.get("y", 0.0), y0, y1))
				ev.append(clampf(float(op.get("y", 0.0)) + float(op["h"]) - float(op.get("rise", 0.0)) * 0.5, y0, y1))
		ev.sort()
		var yaw := atan2(-d.y, d.x)
		for q in ev.size() - 1:
			if ev[q + 1] - ev[q] < 1e-3:
				continue
			var ym: float = (ev[q] + ev[q + 1]) * 0.5
			var iv: Array = []
			for op: Dictionary in ops:
				if not op.get("shut", false) and ym > float(op.get("y", 0.0)) and ym < float(op.get("y", 0.0)) + float(op["h"]) - float(op.get("rise", 0.0)) * 0.5:
					iv.append(Vector2(float(op["s"]) - float(op["w"]) * 0.5, float(op["s"]) + float(op["w"]) * 0.5))
			for s: Vector2 in _sub([Vector2(0, L)], iv):
				var cut := os * orders      # (where the opening narrows in steps the wall's body goes in with it, along their corners: a square one stopped whoever came in aslant, at nothing)
				if cut > 0.1 and iv.size() > 0:
					var f0 := s.x + (cut if s.x > 1e-4 else 0.0)
					var f1 := s.y - (cut if s.y < L - 1e-4 else 0.0)
					if f1 < f0 + 0.02:
						f0 = (f0 + f1) * 0.5
						f1 = f0
					var pts := PackedVector3Array()
					for y: float in [ev[q], ev[q + 1]]:
						for e: Vector2 in [Vector2(f0, 0.0), Vector2(f1, 0.0), Vector2(s.y, od * orders), Vector2(s.y, t), Vector2(s.x, t), Vector2(s.x, od * orders)]:
							pts.append(P.call(e.x, y, e.y))
					sol_hull(pts)
					continue
				var c: Vector3 = P.call((s.x + s.y) * 0.5, ym, t * 0.5)
				cols.append({"k": "box", "xf": xf * Transform3D(Basis(Vector3.UP, yaw), c), "size": Vector3(s.y - s.x, ev[q + 1] - ev[q], t)})


## an arch that stands free across a hall, the same from both sides: from a to b, t thick, its middle on that line
func rib(key: String, a: Vector2, b: Vector2, t: float, y0: float, y1: float, op: Dictionary, o := {}) -> void:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x)
	for s: float in [1.0, -1.0]:
		var o2 := o.duplicate()
		o2["at"] = a + n * s * 1000.0
		o2["solid"] = false
		wall(key, a + n * s * t * 0.5, b + n * s * t * 0.5, t * 0.5, y0, y1, [op], o2)


## walls round a convex room: poly its corners, ops {edge index: [openings]}
## every opening is widened by its orders, and two that stand close may leave less than nothing between them: a mullion inside out, which
## no picture shows (the Hall's lancets had one of minus two centimetres). So may one and the end of its wall: there the outermost order has
## no return, and one looks out of the house past it (the Last Light's third turn). "" when all is well
static func _too_near(ops: Array, g: float, L: float) -> String:
	var rows: Array = []
	for op: Dictionary in ops:
		rows.append(_op_rows(op, g))
	for i in ops.size():
		for q in i:
			var ds := absf(float(ops[i].get("s", 0.0)) - float(ops[q].get("s", 0.0)))
			for r: Array in rows[i]:
				for p: Array in rows[q]:
					var gap: float = ds - float(r[2]) - float(p[2])
					if gap < 0.02 and gap > -0.25 and minf(r[1], p[1]) - maxf(r[0], p[0]) > 0.02:
						return "%.3f m of stone between the openings at %.2f and %.2f" % [gap, ops[q].get("s", 0.0), ops[i].get("s", 0.0)]
		var s0 := float(ops[i].get("s", 0.0))
		for r: Array in rows[i]:
			var end: float = minf(s0, L - s0) - float(r[2])
			if g > 0.0 and end < 0.01 and end > -0.25:
				return "%.3f m of stone between the opening at %.2f and the end of its wall (%.2f m long)" % [end, s0, L]
	return ""


func walls(key: String, poly: PackedVector2Array, t: float, y0: float, y1: float, ops := {}, o := {}) -> void:
	var c := Vector2.ZERO
	for p: Vector2 in poly:
		c += p / poly.size()
	var o2 := o.duplicate()
	o2["at"] = c
	for j in poly.size():
		wall(key, poly[j], poly[(j + 1) % poly.size()], t, y0, y1, ops.get(j, []), o2)


# ------------------------------------------------------------------ turned, bent and draped things
## rows of points (each the same count), smooth; UV in metres along the first row and down the first column. sg flips its side; both: seen
## from either side, as a cloth is
func sheet(key: String, rows: Array, closed := false, sg := 1.0, both := false, mid := false) -> void:
	var b := buf(key)
	var nr := rows.size()
	var m := (rows[0] as PackedVector3Array).size()
	var base := b.v.size()
	var vacc := 0.0
	for r in nr:
		var row: PackedVector3Array = rows[r]
		var up: PackedVector3Array = rows[mini(r + 1, nr - 1)]
		var dn: PackedVector3Array = rows[maxi(r - 1, 0)]
		if r > 0:
			vacc += (xf.basis * (row[0] - dn[0])).length()
		var uacc := 0.0
		for c in m:
			var c1 := (c + 1) % (m - 1) if closed and c + 1 >= m else mini(c + 1, m - 1)
			var c0 := c - 1 if c > 0 else (m - 2 if closed else 0)
			var du := row[c1 if not (closed and c == m - 1) else 1] - row[c0]
			var dv := up[c] - dn[c]
			if du.length_squared() < 1e-10:      # (a row that has shrunk to a point, a dome's crown, runs nowhere: it goes by the row beside it, or its normal has no length)
				var by := up if r < nr - 1 else dn
				du = by[c1 if not (closed and c == m - 1) else 1] - by[c0]
			var n := (xf.basis * du.cross(dv)).normalized() * sg
			var T := (xf.basis * du).normalized()
			if c > 0:
				uacc += (row[c] - row[c - 1]).length()
			b.v.append(xf * row[c])
			b.n.append(n)
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0 if n.cross(T).dot(xf.basis * dv) > 0.0 else -1.0]))
			b.u.append(Vector2(uacc, -vacc))
		if mid:      # (a cloth whose rows are not of one length: its threads are counted from the middle, or they slant wherever its edge does)
			var u0 := b.u[b.u.size() - 1 - (m >> 1)].x
			for c in m:
				b.u[b.u.size() - 1 - c].x -= u0
	var turned := sg * xf.basis.determinant() < 0.0      # (one way round for the whole sheet: judged quad by quad from the normals, those where a row shrinks to a line came out back to front)
	for r in nr - 1:
		for c in m - 1:
			var i0 := base + r * m + c
			var i1 := i0 + 1
			var i2 := i0 + m
			var i3 := i2 + 1
			if turned:
				b.i.append_array(PackedInt32Array([i0, i1, i2, i1, i3, i2]))
			else:
				b.i.append_array(PackedInt32Array([i0, i2, i1, i1, i2, i3]))
	if both:
		sheet(key, rows, closed, -sg, false, mid)


## prof [(r, y)] turned about the upright axis; a repeated point is a hard edge. a0..a1 radians for a part turn
func lathe(key: String, prof: PackedVector2Array, seg := 24, a0 := 0.0, a1 := TAU, inward := false) -> void:
	var b := buf(key)
	var m := prof.size()
	var rref := 0.0
	for p: Vector2 in prof:
		rref = maxf(rref, p.x)
	var nr := PackedVector2Array()
	nr.resize(m)
	for j in m:
		var p0 := prof[maxi(j - 1, 0)]
		var p1 := prof[mini(j + 1, m - 1)]
		if j > 0 and prof[j].is_equal_approx(prof[j - 1]):
			p0 = prof[j]
		if j < m - 1 and prof[j].is_equal_approx(prof[j + 1]):
			p1 = prof[j]
		var d := (p1 - p0)
		nr[j] = Vector2(d.y, -d.x).normalized() * (-1.0 if inward else 1.0)
	var base := b.v.size()
	var acc := PackedFloat32Array([0.0])
	for j in range(1, m):
		acc.append(acc[j - 1] + prof[j].distance_to(prof[j - 1]))
	for s in seg + 1:
		var a := a0 + (a1 - a0) * s / seg
		var ca := cos(a)
		var sa := sin(a)
		var T := (xf.basis * Vector3(-sa, 0, ca)).normalized()
		for j in m:
			var n := (xf.basis * Vector3(nr[j].x * ca, nr[j].y, nr[j].x * sa)).normalized()
			b.v.append(xf * Vector3(prof[j].x * ca, prof[j].y, prof[j].x * sa))
			b.n.append(n)
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, -1.0 if not inward else 1.0]))
			b.u.append(Vector2(a * rref, -acc[j]))
	for s in seg:
		var am := a0 + (a1 - a0) * (s + 0.5) / seg
		for j in m - 1:
			if prof[j].is_equal_approx(prof[j + 1]):
				continue
			# (which way a ring faces is its own business: asked of its corners' smoothed normals, the flat underside of a pointed cap faced up)
			var dr := (prof[j + 1] - prof[j]) * (-1.0 if inward else 1.0)
			var out := xf.basis * Vector3(dr.y * cos(am), -dr.x, dr.y * sin(am))
			var i0 := base + s * m + j
			var i1 := i0 + 1
			var i2 := i0 + m
			var i3 := i2 + 1
			var fn := (b.v[i1] - b.v[i0]).cross(b.v[i2] - b.v[i0])
			if fn.length_squared() < 1e-14:
				fn = (b.v[i3] - b.v[i1]).cross(b.v[i2] - b.v[i1])
			if fn.dot(out) < 0.0:
				b.i.append_array(PackedInt32Array([i0, i1, i2, i1, i3, i2]))
			else:
				b.i.append_array(PackedInt32Array([i0, i2, i1, i1, i2, i3]))


func lathe_at(key: String, c: Vector2, prof: PackedVector2Array, seg := 24) -> void:
	push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	lathe(key, prof, seg)
	pop()


## a shallow drum on what faces +z, as every frame of `at` does: from c out into the room, r across, d deep; both: its back can be seen too.
## (Until 2026-12-24 it went the other way, alone of all the kit, and six of its ten callers had drawn their knobs into the wall they were to stand on)
func lathe_z(key: String, c: Vector3, r: float, d: float, seg := 18, both := false) -> void:
	push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c))
	var prof := PackedVector2Array([Vector2(r, 0.0), Vector2(r, d * 0.6), Vector2(r, d * 0.6), Vector2(r * 0.7, d), Vector2(0.0, d)])
	lathe(key, (PackedVector2Array([Vector2(0.0, 0.0), Vector2(r, 0.0)]) + prof) if both else prof, seg)
	pop()


func ball(key: String, c: Vector3, r: float, seg := 16, sy := 1.0) -> void:
	var prof := PackedVector2Array()
	var n := maxi(6, seg / 2)
	for j in n + 1:
		var a := -PI * 0.5 + PI * j / n
		prof.append(Vector2(maxf(cos(a) * r, 0.0), sin(a) * r * sy))
	push(Transform3D(Basis.IDENTITY, c))
	lathe(key, prof, seg)
	pop()


## a round bar along pts (smooth where the path bends), radius r or one per point
func tube(key: String, pts: PackedVector3Array, r: Variant, seg := 10, caps := false) -> void:
	var m := pts.size()
	var b := buf(key)
	var base := b.v.size()
	var up := Vector3.UP
	var acc := 45.0 * (pid % 97)      # each pipe its own start, a whole number of glass lengths on: no two pass their papers together
	pid += 1
	var U := Vector3.ZERO
	for j in m:
		var d := (pts[mini(j + 1, m - 1)] - pts[maxi(j - 1, 0)]).normalized()
		if j == 0:
			U = d.cross(up if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
		else:
			acc += pts[j].distance_to(pts[j - 1])
			U = (U - d * d.dot(U)).normalized()
		var W := d.cross(U)
		var rr: float = r if (r is float or r is int) else (r as Array)[j]
		for s in seg + 1:
			var a := TAU * s / seg
			var n := U * cos(a) + W * sin(a)
			var T := U * -sin(a) + W * cos(a)
			var nw := (xf.basis * n).normalized()
			var tw := (xf.basis * T).normalized()
			b.v.append(xf * (pts[j] + n * rr))
			b.n.append(nw)
			b.t.append_array(PackedFloat32Array([tw.x, tw.y, tw.z, 1.0]))
			b.u.append(Vector2(TAU * rr * s / seg, -acc))
	for j in m - 1:
		for s in seg:
			var i0 := base + j * (seg + 1) + s
			var i1 := i0 + 1
			var i2 := i0 + seg + 1
			var i3 := i2 + 1
			if (b.v[i1] - b.v[i0]).cross(b.v[i2] - b.v[i0]).dot(b.n[i0]) < 0.0:
				b.i.append_array(PackedInt32Array([i0, i1, i2, i1, i3, i2]))
			else:
				b.i.append_array(PackedInt32Array([i0, i2, i1, i1, i2, i3]))
	if caps:
		for en: int in [0, m - 1]:
			var d := (pts[0] - pts[1]).normalized() if en == 0 else (pts[m - 1] - pts[m - 2]).normalized()
			var ux := d.cross(up if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
			var wx := d.cross(ux)
			var rr: float = r if (r is float or r is int) else (r as Array)[en]
			var f := PackedVector3Array()
			for s in seg:
				var a := TAU * s / seg
				f.append(pts[en] + (ux * cos(a) + wx * sin(a)) * rr)
			face(key, f, d)


## a path with its corners rounded by rad, n points a corner
static func bend(pts: PackedVector3Array, rad: float, n := 5) -> PackedVector3Array:
	var out := PackedVector3Array([pts[0]])
	for j in range(1, pts.size() - 1):
		var a := (pts[j - 1] - pts[j])
		var b := (pts[j + 1] - pts[j])
		var r := minf(rad, minf(a.length(), b.length()) * 0.48)
		var p0 := pts[j] + a.normalized() * r
		var p1 := pts[j] + b.normalized() * r
		for q in n + 1:
			var t := float(q) / n
			out.append(p0.lerp(pts[j], t).lerp(pts[j].lerp(p1, t), t))
	out.append(pts[pts.size() - 1])
	return out


## n treads from (x0, y0, z0) climbing toward -z, each run deep and rise high, w wide (x centred); a ramp for the feet
func stair(key: String, x0: float, y0: float, z0: float, w: float, rise: float, run: float, n: int, o := {}) -> void:
	var nose: String = o.get("nose", "")
	for j in (n - 1 if o.get("to_edge", false) else n):      # (to_edge: the last riser is the landing's own face, and is not drawn)
		var y := y0 + rise * (j + 1)
		var z := z0 - run * j
		var under := y0 + (rise * j - 0.35 if o.get("open", false) else 0.0)
		bx(key, x0 - w * 0.5, under, z - run - 0.03, x0 + w * 0.5, y, z, 0.025, "b" if not o.get("open", false) else "")
		if nose != "":
			# (an angle over the arris, five millimetres proud of both faces: a strip let into the tread alone broke into dashes thirty metres off)
			bx(nose, x0 - w * 0.5 + 0.06, y - 0.045, z - 0.055, x0 + w * 0.5 - 0.06, y + 0.005, z + 0.005, 0.0, "")
	var H := rise * n
	var D := run * n
	sol_hull(PackedVector3Array([Vector3(x0 - w * 0.5, y0, z0 + run * 0.5), Vector3(x0 + w * 0.5, y0, z0 + run * 0.5), Vector3(x0 - w * 0.5, y0, z0 - D), Vector3(x0 + w * 0.5, y0, z0 - D),
		Vector3(x0 - w * 0.5, y0 + H, z0 - D), Vector3(x0 + w * 0.5, y0 + H, z0 - D), Vector3(x0 - w * 0.5, y0 + H, z0 - D + run), Vector3(x0 + w * 0.5, y0 + H, z0 - D + run)]))


## a winding stair about c (x, z): n wedge steps from the angle th0 (from +x toward +z), dth each, r0..r1 across; one part drawn n
## times, a ramp for the feet every few steps. o: thick, nose, per (the steps to a ramp, 5: a hull bends over them along a diagonal, so a tight
## stair, r0 below about 1 m, wants 1: with r0 0.34 and five steps to a hull there was a ledge of 34 cm in the middle of the way)
func helix(key: String, c: Vector2, r0: float, r1: float, y0: float, th0: float, dth: float, rise: float, n: int, o := {}) -> void:
	var th: float = o.get("thick", 0.4)
	var nm := "wedge_%s_%d_%d_%d_%d" % [key, int(r0 * 100), int(r1 * 100), int(dth * 1e5), int(rise * 1e4)]
	if not has_part(nm):
		var p := part(nm, o.get("far", 0.0))
		var a := absf(dth) * 0.5
		var poly := PackedVector2Array([Vector2(cos(a) * r0, -sin(a) * r0), Vector2(cos(a) * r1, -sin(a) * r1), Vector2(cos(a) * r1, sin(a) * r1), Vector2(cos(a) * r0, sin(a) * r0)])
		p.prism(key, poly, -th, 0.0, {"bot": true})
		if o.has("nose"):
			var e := -signf(dth) * a
			var q0 := Vector2(cos(e), sin(e))
			var t := Vector2(-sin(e), cos(e)) * signf(dth)
			var z0 := q0 * (r0 + 0.12) - t * 0.005
			var z1 := q0 * (r1 - 0.12) - t * 0.005
			p.prism(str(o["nose"]), PackedVector2Array([z0, z1, z1 + t * 0.06, z0 + t * 0.06]), -minf(0.045, th - 0.012), 0.005, {"bot": true})
	for j in n:
		var a2 := th0 + dth * (j + 0.5)
		put(nm, Transform3D(Basis(Vector3.UP, -a2), Vector3(c.x, y0 + rise * (j + 1), c.y)))
	var per: int = o.get("per", 5)
	var j0 := 0
	while j0 < n:
		var j1 := mini(n, j0 + per)
		var pts := PackedVector3Array()
		for e: Array in [[j0, 0.0], [j1, 1.0]]:
			var a3: float = th0 + dth * float(e[0])
			var y := y0 + rise * (float(e[0]) + 0.45)
			for r: float in [r0, r1]:
				pts.append(Vector3(c.x + cos(a3) * r, y, c.y + sin(a3) * r))
				pts.append(Vector3(c.x + cos(a3) * r, y - th, c.y + sin(a3) * r))
		sol_hull(pts)
		j0 = j1


## what keeps one on a winding stair: a collider h high at radius r over its treads j0..j1 (the posts and the handrail are drawn by the caller)
func helix_guard(c: Vector2, r: float, h: float, y0: float, th0: float, dth: float, rise: float, j0: int, j1: int, per := 2) -> void:
	var a := j0
	while a < j1:
		var b := mini(j1, a + per)
		var pts := PackedVector3Array()
		for j: int in [a, b]:
			var th := th0 + dth * j
			var y := y0 + rise * (j + 0.4)
			for q: float in [r - 0.02, r + 0.02]:
				pts.append(Vector3(c.x + cos(th) * q, y, c.y + sin(th) * q))
				pts.append(Vector3(c.x + cos(th) * q, y + h, c.y + sin(th) * q))
		sol_hull(pts)
		a = b


## a wall t thick that follows a winding stair at radius r: y(th) its foot, h its height, from th0 to th1 in m pieces
func helix_wall(key: String, c: Vector2, r: float, t: float, h: float, th0: float, th1: float, m: int, y: Callable, o := {}) -> void:
	for side: float in [-1.0, 1.0]:
		var r0 := PackedVector3Array()
		var r1 := PackedVector3Array()
		for j in m + 1:
			var a := lerpf(th0, th1, float(j) / m)
			var rr := r + side * t * 0.5
			var yy: float = y.call(a)
			r0.append(Vector3(c.x + cos(a) * rr, yy, c.y + sin(a) * rr))
			r1.append(Vector3(c.x + cos(a) * rr, yy + h, c.y + sin(a) * rr))
		sheet(key, [r0, r1], false, -side * signf(th1 - th0))
	for f: Array in [[h, 1.0], [0.0, -1.0]]:
		var r0 := PackedVector3Array()
		var r1 := PackedVector3Array()
		for j in m + 1:
			var a := lerpf(th0, th1, float(j) / m)
			var yy: float = float(y.call(a)) + float(f[0])
			r0.append(Vector3(c.x + cos(a) * (r - t * 0.5), yy, c.y + sin(a) * (r - t * 0.5)))
			r1.append(Vector3(c.x + cos(a) * (r + t * 0.5), yy, c.y + sin(a) * (r + t * 0.5)))
		sheet(key, [r0, r1], false, float(f[1]) * signf(th1 - th0))
	if o.get("solid", true):
		var st := 3
		for j in range(0, m, st):
			var pts := PackedVector3Array()
			for q: int in [j, mini(m, j + st)]:
				var a := lerpf(th0, th1, float(q) / m)
				var yy: float = y.call(a)
				for rr: float in [r - t * 0.5, r + t * 0.5]:
					pts.append(Vector3(c.x + cos(a) * rr, yy, c.y + sin(a) * rr))
					pts.append(Vector3(c.x + cos(a) * rr, yy + maxf(h, 1.05), c.y + sin(a) * rr))
			sol_hull(pts)


## the frame of one standing at the angle th on a circle about the y axis who walks toward falling angles: x outward, y up, z behind
static func radial(th: float, y := 0.0, r := 0.0, c := Vector2.ZERO) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -th), Vector3(c.x + cos(th) * r, y, c.y + sin(th) * r))


## the frame of a wall seen from the middle: at radius r on the angle th, z toward the middle, x along the wall (left to right)
static func facing_in(th: float, y := 0.0, r := 0.0, c := Vector2.ZERO) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, atan2(-cos(th), -sin(th))), Vector3(c.x + cos(th) * r, y, c.y + sin(th) * r))


## a ring's sector as a floor: r0..r1, a0..a1 radians in m pieces, its top at y, th thick. o: under (key), edge (key), solid
func arc(key: String, c: Vector2, r0: float, r1: float, a0: float, a1: float, y: float, th: float, m: int, o := {}) -> void:
	var P := func(r: float, a: float, yy: float) -> Vector3: return Vector3(c.x + cos(a) * r, yy, c.y + sin(a) * r)
	var uk: String = o.get("under", key)
	var ek: String = o.get("edge", uk)
	for j in m:
		var a := lerpf(a0, a1, float(j) / m)
		var b := lerpf(a0, a1, float(j + 1) / m)
		var am := (a + b) * 0.5
		var out := Vector3(cos(am), 0, sin(am))
		quad(key, P.call(r0, a, y), P.call(r1, a, y), P.call(r1, b, y), P.call(r0, b, y), Vector3.UP)
		if uk != "":      # ("under": "" for what stands on the ground)
			quad(uk, P.call(r0, a, y - th), P.call(r1, a, y - th), P.call(r1, b, y - th), P.call(r0, b, y - th), Vector3.DOWN)
		quad(ek, P.call(r0, a, y - th), P.call(r0, b, y - th), P.call(r0, b, y), P.call(r0, a, y), -out)
		if o.get("outer", false):
			quad(ek, P.call(r1, a, y - th), P.call(r1, b, y - th), P.call(r1, b, y), P.call(r1, a, y), out)
		if o.get("solid", true):
			sol_hull(PackedVector3Array([P.call(r0, a, y - th), P.call(r1, a, y - th), P.call(r1, b, y - th), P.call(r0, b, y - th), P.call(r0, a, y), P.call(r1, a, y), P.call(r1, b, y), P.call(r0, b, y)]))
	if absf(absf(a1 - a0) - TAU) > 0.01:
		for q: Array in [[a0, signf(a0 - a1)], [a1, signf(a1 - a0)]]:
			var a: float = q[0]
			quad(ek, P.call(r0, a, y - th), P.call(r1, a, y - th), P.call(r1, a, y), P.call(r0, a, y), Vector3(-sin(a), 0, cos(a)) * float(q[1]))


# ------------------------------------------------------------------ parts and colliders
func part(name: String, far := 0.0) -> Self:
	if not parts.has(name):
		parts[name] = Self.new()
		part_far[name] = far
	return parts[name]


func has_part(name: String) -> bool:
	return parts.has(name)


## A LAYER OF ITS OWN FOR WHAT STANDS ABOUT ON A FLOOR: tables, stools, tubs, trees (people have every layer). A wide lamp from above stands for a sky or
## a lit ceiling, and without a shadow all of these hover; with one it draws the whole room again whenever anybody takes a step. Given
## `"casts": Kit.STANDS` it draws only what is asked for here: k.put(k.stands("table"), ...)
const STANDS := 1 << 17


func stands(name: String) -> String:
	part_stands[name] = true
	return name


## a part that throws no shadow: a thousand letters, a quilt that hangs flat against a wall
func shadeless(name: String) -> void:
	part_calm[name] = true


func put(name: String, t: Transform3D) -> void:
	if not puts.has(name):
		puts[name] = []
	(puts[name] as Array).append(xf * t)


func sol_box(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> void:
	cols.append({"k": "box", "xf": xf * Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5)), "size": Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0))})


func sol_hull(pts: PackedVector3Array) -> void:
	cols.append({"k": "hull", "xf": xf, "pts": pts})


## the hull of a level outline: for a stepped pier, whose corners a box would fill with something nobody sees
func sol_prism(poly: PackedVector2Array, y0: float, y1: float) -> void:
	var p := PackedVector3Array()
	for q: Vector2 in Geometry2D.convex_hull(poly):
		p.append(Vector3(q.x, y0, q.y))
		p.append(Vector3(q.x, y1, q.y))
	sol_hull(p)


func sol_cyl(c: Vector3, r: float, h: float) -> void:
	cols.append({"k": "cyl", "xf": xf * Transform3D(Basis.IDENTITY, c + Vector3(0, h * 0.5, 0)), "r": r, "h": h})


## a floor to stand on under a level outline, `t` thick
func sol_floor(poly: PackedVector2Array, y: float, t := 0.5) -> void:
	for tri: PackedVector2Array in Geometry2D.decompose_polygon_in_convex(poly):
		var p := PackedVector3Array()
		for q: Vector2 in tri:
			p.append(Vector3(q.x, y, q.y))
			p.append(Vector3(q.x, y - t, q.y))
		sol_hull(p)


# ------------------------------------------------------------------ the nodes
## A part of so many triangles or more gets coarser versions of itself, and the engine draws the one whose faults are smaller than a pixel. 0: none does. A house
## with carved giants in it sets this before it builds (black_ninth.gd)
static var coarse_from := 0
static var _bent := {}


## a shader that moves the corners itself needs all of them: a flat sheet that sways would be two triangles to whoever counts only where it lies
static func _bends(m: Material) -> bool:
	var sm := m as ShaderMaterial
	if sm == null or sm.shader == null:
		return false
	if not _bent.has(sm.shader):
		var code := sm.shader.code
		for q: RegExMatch in RegEx.create_from_string("#include\\s+\"([^\"]+)\"").search_all(code):
			var f := q.get_string(1)
			code += FileAccess.get_file_as_string(f if f.begins_with("res://") else sm.shader.resource_path.get_base_dir().path_join(f))
		_bent[sm.shader] = RegEx.create_from_string("\\bVERTEX(\\.[xyz]+)?\\s*[-+*]?=[^=]").search(code) != null
	return _bent[sm.shader]


static func _coarser(arr: Array) -> Array:
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr)
	im.generate_lods(25.0, 60.0, [])
	var out := {}
	for j in im.get_surface_lod_count(0):
		out[im.get_surface_lod_size(0, j)] = im.get_surface_lod_indices(0, j)
	return [im.get_surface_arrays(0), out]


static func _mesh(k: Self, mats: Object, keys: Array, part := false, only: Buf = null) -> ArrayMesh:
	var am := ArrayMesh.new()
	for key: String in keys:
		var b: Buf = only if only != null else k.bufs[key]
		if b.i.is_empty():
			continue
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = b.v
		arr[Mesh.ARRAY_NORMAL] = b.n
		arr[Mesh.ARRAY_TANGENT] = b.t
		arr[Mesh.ARRAY_TEX_UV] = b.u
		arr[Mesh.ARRAY_INDEX] = b.i
		var mat: Material = mats.call("mat", key)
		if part and coarse_from > 0 and b.i.size() >= coarse_from * 3 and not b.fitted and not _bends(mat):
			var q := _coarser(arr)
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q[0], [], q[1])
		else:
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_material(am.get_surface_count() - 1, mat)
	return am


# ------------------------------------------------------------------ before a lamp whose shadow is folded
## An area lamp's shadow, and a round lamp's unless it is a cube, is kept in a round map: the engine folds the CORNERS of a triangle into it and leaves all
## between them straight ("the fastest but least correct way", says its own shader). A ceiling of two triangles thirty metres long is not where it should be in
## that map. The light of the Forum's window went through it, through the storeys over it and through the floor under it, and lay on 1,000 m2 of the well with
## the shadows of other windows in it. So whatever stands before such a lamp is laid in pieces no longer than SHARE of their way from it: at 0.3 a piece is a
## hundredth of that way out of its place. tools/folded.py finds what gets through
const SHARE := 0.3


## lamps: [where it stands, its reach, which way it looks (ZERO: all round)]. How many triangles it came to. A part that stands in more than a dozen
## places is left as it was laid: cut for one lamp it is cut everywhere (one tile of the Throat's, there 240 times, made more triangles than all the rest)
func fit(lamps: Array, mats: Object) -> int:
	var more := 0
	for key: String in bufs:
		if mats.call("casts", key):
			more += _fit(bufs[key], lamps)
	for name: String in puts:
		if part_calm.has(name) or (puts[name] as Array).size() > 12:
			continue
		var pk: Self = parts[name]
		var keys := pk.bufs.keys().filter(func(q: String) -> bool: return bool(mats.call("casts", q)))
		var size := Vector2.ZERO      # (its longest side, and how far it goes from its own origin)
		for key: String in keys:
			size = size.max(_size(pk.bufs[key]))
		if size.x < 1.0:
			continue
		var own := {}      # (the lamps as they stand to it, wherever it stands)
		for x: Transform3D in puts[name]:
			for l: Array in lamps:
				var way := (l[0] as Vector3).distance_to(x.origin) - size.y
				if way < float(l[1]) and size.x > SHARE * way:
					var inv := x.affine_inverse()
					var c: Vector3 = inv * (l[0] as Vector3)
					own[c.snappedf(1.0)] = [c, float(l[1]) * inv.basis.get_scale().x, (inv.basis * (l[2] as Vector3)).normalized()]
		if not own.is_empty() and own.size() <= 48:
			for key: String in keys:
				more += _fit(pk.bufs[key], own.values())
	return more


static func _size(b: Buf) -> Vector2:
	var long := 0.0
	var far := 0.0
	for p: Vector3 in b.v:
		far = maxf(far, p.length_squared())
	for j in range(0, b.i.size(), 3):
		var p := b.v[b.i[j]]
		var q := b.v[b.i[j + 1]]
		var r := b.v[b.i[j + 2]]
		long = maxf(long, maxf(p.distance_squared_to(q), maxf(q.distance_squared_to(r), r.distance_squared_to(p))))
	return Vector2(sqrt(long), sqrt(far))


## is this triangle, its longest side `long`, too long for one of them?
static func _too_long(p: Vector3, q: Vector3, r: Vector3, long: float, lamps: Array) -> bool:
	for l: Array in lamps:
		var c: Vector3 = l[0]
		var way := c.distance_to(p)
		if way - long > float(l[1]) or long * (1.0 + SHARE) <= SHARE * way:
			continue
		if (r - p).cross(q - p).dot(c - p) <= 0.0:      # (its back is to the lamp: it throws no shadow)
			continue
		var d: Vector3 = l[2]
		if d != Vector3.ZERO and maxf(d.dot(p - c), maxf(d.dot(q - c), d.dot(r - c))) < 0.01:
			continue
		way = minf(way, minf(c.distance_to(q), c.distance_to(r)))
		var m := (p + q) * 0.5 if p.distance_squared_to(q) >= long * long * 0.999 else ((q + r) * 0.5 if q.distance_squared_to(r) >= long * long * 0.999 else (r + p) * 0.5)
		if long > maxf(minf(way, c.distance_to(m)) * SHARE, 0.2):
			return true
	return false


static func _fit(b: Buf, lamps: Array) -> int:
	var v := b.v
	var ix := b.i
	var out := PackedInt32Array()
	var cut := PackedInt32Array()      # (those to be halved: three corners each)
	for j in range(0, ix.size(), 3):
		var p := v[ix[j]]
		var q := v[ix[j + 1]]
		var r := v[ix[j + 2]]
		var long := maxf(p.distance_squared_to(q), maxf(q.distance_squared_to(r), r.distance_squared_to(p)))
		if long > 0.04 and _too_long(p, q, r, sqrt(long), lamps):
			cut.append(ix[j])
			cut.append(ix[j + 1])
			cut.append(ix[j + 2])
		else:
			out.append(ix[j])
			out.append(ix[j + 1])
			out.append(ix[j + 2])
	if cut.is_empty():
		return 0
	b.fitted = true
	var n := b.n
	var t := b.t
	var u := b.u
	var was := ix.size() / 3
	while not cut.is_empty():
		var top := cut.size()
		var i2 := cut[top - 1]
		var i1 := cut[top - 2]
		var i0 := cut[top - 3]
		cut.resize(top - 3)
		var p := v[i0]
		var q := v[i1]
		var r := v[i2]
		var a := p.distance_squared_to(q)
		var c := q.distance_squared_to(r)
		var d := r.distance_squared_to(p)
		if not _too_long(p, q, r, sqrt(maxf(a, maxf(c, d))), lamps):
			out.append(i0)
			out.append(i1)
			out.append(i2)
			continue
		if c > a and c >= d:      # (the longest side first, the corner across from it last)
			var k0 := i0
			i0 = i1
			i1 = i2
			i2 = k0
		elif d > a:
			var k0 := i2
			i2 = i1
			i1 = i0
			i0 = k0
		var m := v.size()
		v.append((v[i0] + v[i1]) * 0.5)
		n.append((n[i0] + n[i1]).normalized())
		u.append((u[i0] + u[i1]) * 0.5)
		var ta := (Vector3(t[i0 * 4], t[i0 * 4 + 1], t[i0 * 4 + 2]) + Vector3(t[i1 * 4], t[i1 * 4 + 1], t[i1 * 4 + 2])).normalized()
		t.append(ta.x)
		t.append(ta.y)
		t.append(ta.z)
		t.append(t[i0 * 4 + 3])
		for w: int in [i0, m, i2, m, i1, i2]:
			cut.append(w)
	b.v = v
	b.n = n
	b.t = t
	b.u = u
	b.i = out
	return out.size() / 3 - was


# ------------------------------------------------------------------ a zone of many rooms
## `apart`: boxes in the kit's own axes that do not overlap, one for each room (or each lot of rooms) that is to be meshes of its own. None, and a zone is one mesh to a
## stone. The engine gives a mesh the bounced light of TWO boxes and no more (4.7.2), and asks only whether the mesh's bounds touch them: a stone that runs through three
## galleries round a hall touches the hall's box and its own three, and gets whichever two of them were lit first. One gallery had its light and the next had none.
## And cut like this it costs less: what is behind one is not drawn, nor into the shadow of a lamp three rooms away. What lies in none of them goes to the nearest


static func span(a: Vector3, b: Vector3) -> AABB:
	return AABB(a, b - a)


func _room(p: Vector3) -> int:
	var best := 0
	var least := INF
	for j in apart.size():
		var b := apart[j]
		var d := p.distance_squared_to(p.clamp(b.position, b.end))
		if d < least:
			least = d
			best = j
			if d == 0.0:
				break
	return best


## the buffer cut by rooms: [[which room, Buf], ...], of those that have anything in it
func _pieces(b: Buf) -> Array:
	if apart.size() < 2 or b.v.is_empty():
		return [[0, b]]
	var v := b.v
	var at := PackedInt32Array()      # (which room each corner lies in. They come in runs, a face, a sheet: the room of the last one is asked first)
	var since := PackedInt32Array()   # (and from which corner on they have all lain in that one)
	at.resize(v.size())
	since.resize(v.size())
	var r := _room(v[0])
	var one := true
	var box := apart[r]
	for j in v.size():
		var p := v[j]
		if not box.has_point(p):
			var was := r
			r = _room(p)
			one = one and r == was
			box = apart[r]
		at[j] = r
		since[j] = since[j - 1] if j > 0 and at[j - 1] == r else j
	if one:
		return [[r, b]]
	var out: Array = []
	var new: Array = []               # (for each room: {a corner that was laid far from its fellows: its place in the piece})
	for j in apart.size():
		var o := Buf.new()
		o.fitted = b.fitted
		out.append([j, o])
		new.append({})
	var i := b.i
	var n := i.size()
	var over := PackedInt32Array()    # (what goes across: three corners each)
	var j := 0
	while j < n:
		var w := at[i[j]]
		if at[i[j + 1]] != w or at[i[j + 2]] != w:
			over.append(i[j])
			over.append(i[j + 1])
			over.append(i[j + 2])
			j += 3
			continue
		# a run of faces whose corners were laid one after the other, and all of them in this room: a mesh is as large as all its corners, whether a face has them or not
		var lo := i[j]
		var hi := lo
		var e := j
		while e < n and at[i[e]] == w and at[i[e + 1]] == w and at[i[e + 2]] == w:
			var a := mini(lo, mini(i[e], mini(i[e + 1], i[e + 2])))
			var c := maxi(hi, maxi(i[e], maxi(i[e + 1], i[e + 2])))
			if since[c] > a or (e > j and c - a > e - j + 64):
				break
			lo = a
			hi = c
			e += 3
		var o: Buf = out[w][1]
		if e == j or hi - lo > 2 * (e - j) + 8:      # a carved thing, its corners in no order: one by one, each once. (Taken in runs like the rest, a mouth of 200,000 corners became 40 million)
			e = maxi(e, j + 3)
			var mine: Dictionary = new[w]
			for q in range(j, e):
				var g := i[q]
				var h: int = mine.get(g, -1)
				if h < 0:
					h = o.v.size()
					mine[g] = h
					o.v.append(v[g])
					o.n.append(b.n[g])
					o.u.append(b.u[g])
					o.t.append_array(b.t.slice(g * 4, g * 4 + 4))
				o.i.append(h)
			j = e
			continue
		var to := o.v.size() - lo
		o.v.append_array(v.slice(lo, hi + 1))
		o.n.append_array(b.n.slice(lo, hi + 1))
		o.u.append_array(b.u.slice(lo, hi + 1))
		o.t.append_array(b.t.slice(lo * 4, hi * 4 + 4))
		for q in range(j, e):
			o.i.append(i[q] + to)
		j = e
	for q in range(0, over.size(), 3):
		_across(b, over[q], over[q + 1], over[q + 2], out)
	return out.filter(func(q: Array) -> bool: return not (q[1] as Buf).i.is_empty())


## (what goes across from one room to another is cut where their boxes end, to the hair: a piece that sticks out into the next room counts there too, and of two boxes of bounced
## light a mesh takes no third)
func _across(b: Buf, i0: int, i1: int, i2: int, out: Array) -> void:
	var todo: Array = [[i0, i1, i2].map(func(j: int) -> Array: return [b.v[j], b.n[j], b.u[j], Vector3(b.t[j * 4], b.t[j * 4 + 1], b.t[j * 4 + 2])])]
	var lo := b.v[i0].min(b.v[i1]).min(b.v[i2])
	var hi := b.v[i0].max(b.v[i1]).max(b.v[i2])
	for box: AABB in apart:
		if hi.x < box.position.x or hi.y < box.position.y or hi.z < box.position.z or lo.x > box.end.x or lo.y > box.end.y or lo.z > box.end.z:
			continue
		for a in 3:
			for c: float in [box.position[a], box.end[a]]:
				if c > lo[a] + 1e-4 and c < hi[a] - 1e-4:
					var cut: Array = []
					for q: Array in todo:
						_halves(q, a, c, cut)
					todo = cut
	for q: Array in todo:
		var mid := Vector3.ZERO
		for g: Array in q:
			mid += g[0]
		var o: Buf = out[_room(mid / q.size())][1]
		var n0 := o.v.size()
		for g: Array in q:
			var t: Vector3 = g[3]
			o.v.append(g[0])
			o.n.append(g[1])
			o.u.append(g[2])
			o.t.append_array(PackedFloat32Array([t.x, t.y, t.z, b.t[i0 * 4 + 3]]))
		for j in range(1, q.size() - 1):
			o.i.append_array(PackedInt32Array([n0, n0 + j, n0 + j + 1]))


## the flat many-cornered face `q` in two, where its coordinate `a` is `c`. (The new corner between two old ones is reckoned from the lesser to the greater of them, whichever way round
## the face runs: the face on the other side of that edge gets the same one)
static func _halves(q: Array, a: int, c: float, out: Array) -> void:
	var under: Array = []
	var over: Array = []
	for j in q.size():
		var g: Array = q[j]
		var h: Array = q[(j + 1) % q.size()]
		var x: float = (g[0] as Vector3)[a] - c
		var y: float = (h[0] as Vector3)[a] - c
		if x <= 0.0:
			under.append(g)
		if x >= 0.0:
			over.append(g)
		if x * y < 0.0:
			var l: Array = g if (g[0] as Vector3) < (h[0] as Vector3) else h
			var m: Array = h if l == g else g
			var f: float = (c - (l[0] as Vector3)[a]) / ((m[0] as Vector3)[a] - (l[0] as Vector3)[a])
			var p := (l[0] as Vector3).lerp(m[0], f)
			p[a] = c
			var new := [p, (l[1] as Vector3).lerp(m[1], f).normalized(), (l[2] as Vector2).lerp(m[2], f), (l[3] as Vector3).lerp(m[3], f).normalized()]
			under.append(new)
			over.append(new)
	if under.size() > 2:
		out.append(under)
	if over.size() > 2:
		out.append(over)


## the zone's meshes under `parent`, one a material (so each keeps its own shadow and GI ways), its parts, and its colliders on `body`; `folded`: the
## lamps `fit` asks for
func build(parent: Node3D, mats: Object, body: CollisionObject3D, layers := 1, folded := []) -> Dictionary:
	var st := {"tris": 0, "meshes": 0, "parts": 0, "cols": 0}
	var laid := {}      # (how many corners each had as it was laid: the bounced light is kept under that, and does not change with the cutting)
	for key: String in bufs:
		laid[key] = (bufs[key] as Buf).v.size()
	if not folded.is_empty():
		st["fitted"] = fit(folded, mats)
	for key: String in bufs:
		if (bufs[key] as Buf).i.is_empty():
			continue
		for q: Array in _pieces(bufs[key]):
			var mi := MeshInstance3D.new()
			mi.name = "M_" + key.replace(".", "_") + ("_r%d" % q[0] if apart.size() > 1 else "")
			mi.mesh = _mesh(self, mats, [key], false, q[1])
			mi.set_meta("laid", laid[key] if apart.size() < 2 else hash([laid[key], q[0]]))
			mi.layers = layers
			_dress(mi, mats, key)
			parent.add_child(mi)
			st["tris"] += (q[1] as Buf).i.size() / 3
			st["meshes"] += 1
	var where := {}      # (where every part stands: the reach test looks for the ones that have gone astray)
	for name: String in puts:
		var pk: Self = parts[name]
		var xs: Array = puts[name]
		where[name] = PackedVector3Array(xs.map(func(x: Transform3D) -> Vector3: return x.origin))
		# the glowing and the clear faces apart from the stone: they cast no shadow
		var split := {true: [], false: []}
		for key: String in pk.bufs:
			(split[bool(mats.call("casts", key)) and not part_calm.has(name)] as Array).append(key)
		for casts: bool in split:
			var am := _mesh(pk, mats, split[casts], true)
			if am.get_surface_count() == 0:
				continue
			var far := float(part_far.get(name, 0.0))
			var herds := herd(xs, far)
			if apart.size() > 1:
				var by: Array = []
				for q: Array in herds:
					var rooms := {}
					for x: Transform3D in q:
						(rooms.get_or_add(_room(x.origin), []) as Array).append(x)
					by.append_array(rooms.values())
				herds = by
			for h in herds.size():
				var here: Array = herds[h]
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = am
				mm.instance_count = here.size()
				for j in here.size():
					mm.set_instance_transform(j, here[j])
				var mmi := MultiMeshInstance3D.new()
				mmi.name = "P_" + name + ("" if casts else "_lit") + ("_h%d" % h if h > 0 else "")
				mmi.multimesh = mm
				mmi.layers = layers | (STANDS if part_stands.has(name) else 0)
				mmi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
				mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if far > 0.0:
					mmi.visibility_range_end = _seen_from(here, far)
				mmi.set_meta("key", (split[casts] as Array)[0])
				if DisplayServer.get_name() == "headless":
					mmi.set_meta("xfs", here)      # (with no renderer a MultiMesh forgets them; tools/dump_tris.gd asks here)
				parent.add_child(mmi)
			st["parts"] += xs.size()
		st["tris"] += pk.tris() * xs.size()
		for x: Transform3D in xs:
			for c: Dictionary in pk.cols:
				var c2 := c.duplicate()
				c2["xf"] = x * (c["xf"] as Transform3D)
				_collide(c2, body)
				st["cols"] += 1
	parent.set_meta("where", where)
	for c: Dictionary in cols:
		_collide(c, body)
		st["cols"] += 1
	return st


## the places of one part, in groups of those that stand together. The engine asks how far off a GROUP's middle is, and hides all of it: seventeen
## palms on two walks 150 m above one another were one group, and nobody ever saw a palm. A part without a viewing distance stays one group
static func herd(xs: Array, far: float) -> Array:
	if far <= 0.0:
		return [xs]
	var side := far * 0.5
	var got := {}
	for x: Transform3D in xs:
		var c := Vector3i((x.origin / side).floor())
		if not got.has(c):
			got[c] = []
		(got[c] as Array).append(x)
	return got.values()


## from how far off a group is to be drawn: the part's own distance, more for one set up larger than it was made (a head of four metres on a
## gatepost is no bust on a desk), and as far again as the farthest of the group stands from its middle
static func _seen_from(xs: Array, far: float) -> float:
	var b := AABB((xs[0] as Transform3D).origin, Vector3.ZERO)
	var big := 1.0
	for x: Transform3D in xs:
		b = b.expand(x.origin)
		var s := x.basis.get_scale()
		big = maxf(big, maxf(s.x, maxf(s.y, s.z)))
	return far * big + b.size.length() * 0.5


static func _dress(mi: MeshInstance3D, mats: Object, key: String) -> void:
	mi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bool(mats.call("casts", key)) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("key", key)


static func _collide(c: Dictionary, body: CollisionObject3D) -> void:
	if body == null:
		return
	var cs := CollisionShape3D.new()
	var t: Transform3D = c["xf"]
	match str(c["k"]):
		"box":
			var s := BoxShape3D.new()
			var sc := t.basis.get_scale()
			s.size = (c["size"] as Vector3) * sc
			cs.shape = s
			cs.transform = Transform3D(t.basis.orthonormalized(), t.origin)
		"cyl":
			var s := CylinderShape3D.new()
			var sc := t.basis.get_scale()
			s.radius = float(c["r"]) * sc.x
			s.height = float(c["h"]) * sc.y
			cs.shape = s
			cs.transform = Transform3D(t.basis.orthonormalized(), t.origin)
		"hull":
			var s := ConvexPolygonShape3D.new()
			var p := PackedVector3Array()
			for q: Vector3 in (c["pts"] as PackedVector3Array):
				p.append(t * q)
			s.points = p
			cs.shape = s
	body.add_child(cs)
