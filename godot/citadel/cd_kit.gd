extends "res://sanctum/sn_kit.gd"
## THE CITADEL'S MASON (2026-12-24): what the Sanctum's kit (godot/sanctum/sn_kit.gd, used in place) has no need of: curved heads, tiled fronts,
## honeycomb vaults, nets, gored domes, turned and stepped columns, stained glass, the Song in a frieze. UVs in metres as there.
## A wall is built IN ITS OWN FRAME (`on_wall`): x along it left to right as one faces it, y up, z out of it toward one. In that frame:
##   opening(op)                    an arch or a window with its stepped orders and its reveal; `hole(op)` is what the wall's skin leaves out
##   skin(key, x0, x1, y0, y1, holes, z)   the wall's face, or a band of it, with those holes
##   mould(key, line, prof)         a moulding run along an opening's line          plate(key, line, z)  what fills one
##   wall2(a, b, at, y0, y1, ops, bands, o)   all of that at once, with the wall's colliders
## Heads: flat, trap (an Andean lintel door), step (the stepped cross), round, persian (four-centred), ogee, horse, cusp; closed: circle, oct, foil, almond.

const Cd := preload("res://citadel/cd_kit.gd")


func piece(nm: String, far := 0.0) -> Cd:
	if not parts.has(nm):
		parts[nm] = Cd.new()
		part_far[nm] = far
	return parts[nm]


# ------------------------------------------------------------------ for the ear (cd_audio.gd)
var streams: Array = []            # water that runs in a channel: [its line, how wide]
var treads: Array = []             # whatever lies flat and is no stone: [what one treads on there, its outline, its height]. Both in the zone's own metres
const TREAD := {"oak": "wood", "wal": "wood", "mapl": "wood", "spru": "wood", "maho": "wood", "cedar": "wood", "plank": "wood", "floorw": "wood", "scrub": "wood", "woodw": "wood", "wood": "wood",
	"beam": "wood", "wd": "wood", "bamb": "wood", "smok": "wood", "tarr": "wood", "rg": "soft", "kl": "soft", "ft": "soft", "felt": "soft", "hay": "soft", "straw": "soft", "reedm": "soft",
	"tabi": "soft", "plait": "soft", "hide": "soft", "rp": "soft", "wo": "soft", "grav": "gravel", "surk": "gravel", "pb": "gravel", "track": "gravel", "trod": "gravel", "soil": "gravel", "clay": "gravel",
	"lawn": "grass", "turf": "grass", "moss": "grass", "velm": "grass", "litt": "grass", "leaf": "grass", "needl": "grass", "clover": "grass", "wa": "water"}


func flat(key: String, poly: PackedVector2Array, y: float, up := true, uo := Vector2.ZERO) -> void:
	super(key, poly, y, up, uo)
	if up and TREAD.has(key.get_slice(".", 0)):
		tread(TREAD[key.get_slice(".", 0)], poly, y)


func tread(what: String, poly: PackedVector2Array, y: float) -> void:
	var p := PackedVector2Array()
	var r := Rect2()
	for i in poly.size():
		var w := xf * Vector3(poly[i].x, y, poly[i].y)
		r = Rect2(w.x, w.z, 0, 0) if i == 0 else r.expand(Vector2(w.x, w.z))
		p.append(Vector2(w.x, w.z))
	if r.size.x > 0.35 and r.size.y > 0.35:
		treads.append([what, p, (xf * Vector3(poly[0].x, y, poly[0].y)).y])


# ------------------------------------------------------------------ lines
const CLOSED := ["circle", "oct", "foil", "almond", "star", "chak"]
const RISE := {"round": 1.0, "persian": 0.95, "ogee": 1.3, "horse": 1.32, "step": 0.9, "cusp": 1.02, "flat": 0.0, "trap": 0.0}


## the right half of a head whose half width is a, from its springing (a, 0) to its crown (0, rise)
static func head(kind: String, a: float, n := 8) -> PackedVector2Array:
	var p := PackedVector2Array()
	match kind:
		"round":
			for j in n + 1:
				var t := PI * 0.5 * j / n
				p.append(Vector2(cos(t), sin(t)) * a)
		"persian":      # a tight arc at the haunch, then nearly straight to the point: the brick arch of Herat
			var k := maxi(3, n / 2)
			for j in k + 1:
				var t := deg_to_rad(52.0) * j / k
				p.append(Vector2(0.55 + 0.45 * cos(t), 0.45 * sin(t)) * a)
			var p1 := p[p.size() - 1]
			var c := p1 + Vector2(-0.788, 0.6157) * 0.55 * a
			for j in range(1, k + 2):
				var t := float(j) / (k + 1)
				p.append(p1.lerp(c, t).lerp(c.lerp(Vector2(0, 0.95 * a), t), t))
		"ogee":
			for j in n + 1:
				var t := float(j) / n
				p.append(Vector2(a, 0).bezier_interpolate(Vector2(1.02, 0.78) * a, Vector2(0.10, 0.66) * a, Vector2(0, 1.3) * a, t))
		"horse":
			for j in n + 1:
				var t := lerpf(-0.42, PI * 0.5, float(j) / n)
				p.append(Vector2(cos(t) / cos(0.42), (sin(t) + sin(0.42)) / cos(0.42) * 0.94) * a)
		"step":
			for j in 4:
				p.append(Vector2(1.0 - 0.25 * j, 0.225 * j) * a)
				p.append(Vector2(1.0 - 0.25 * j, 0.225 * (j + 1)) * a)
			p.append(Vector2(0, 0.9) * a)
		"cusp":         # nine leaves on the line of the Persian arch
			var base := head("persian", a * 0.90, 12)
			var len := PackedFloat32Array([0.0])
			for j in range(1, base.size()):
				len.append(len[j - 1] + base[j].distance_to(base[j - 1]))
			var at := func(s: float) -> Vector2:
				for j in range(1, base.size()):
					if s <= len[j] + 1e-6:
						return base[j - 1].lerp(base[j], (s - len[j - 1]) / maxf(1e-6, len[j] - len[j - 1]))
				return base[base.size() - 1]
			var L := len[len.size() - 1]
			var leaves := 4.5
			p.append(Vector2(a, 0))
			for q in 5:
				var s0 := L * q / leaves
				var s1 := minf(L, L * (q + 1) / leaves)
				var m := 5 if q < 4 else 3
				var a0: Vector2 = at.call(s0)
				var a1: Vector2 = at.call(minf(L, s0 + L / leaves)) if q < 4 else Vector2(-at.call(L * 4.0 / leaves).x, at.call(L * 4.0 / leaves).y)
				var mid := (a0 + a1) * 0.5
				var out := Vector2((a1 - a0).y, -(a1 - a0).x).normalized()
				if q == 0:
					p.append(a0)
				for j in range(1, m + 1):
					var t := float(j) / (m if q < 4 else m * 2)
					var w := PI * (1.0 - t)
					p.append(mid + (a1 - a0) * 0.5 * cos(w) + out * sin(w) * a0.distance_to(a1) * 0.42)
			p[p.size() - 1].x = 0.0
		_:
			p.append(Vector2(a, 0))
			p.append(Vector2(0, 0))
	return p


static func rise_of(kind: String, w: float) -> float:
	return float(RISE.get(kind, 0.0)) * w * 0.5 if kind != "cusp" else head("cusp", w * 0.5)[-1].y


## an opening's line, clockwise as one faces it: from its left foot over the crown to its right foot, x from its middle, y from its sill.
## The closed kinds begin at their lowest point
static func outline(kind: String, w: float, h: float, n := 8) -> PackedVector2Array:
	var a := w * 0.5
	var p := PackedVector2Array()
	match kind:
		"flat":
			return PackedVector2Array([Vector2(-a, 0), Vector2(-a, h), Vector2(a, h), Vector2(a, 0)])
		"trap":
			return PackedVector2Array([Vector2(-a, 0), Vector2(-a * 0.8, h), Vector2(a * 0.8, h), Vector2(a, 0)])
		"hay":          # a cart with as much on it as it will hold, seen from behind
			for s: float in [-1.0, 1.0]:
				var q: Array = [[0.60, 0.0], [0.60, 0.20], [0.80, 0.215], [0.93, 0.32], [1.0, 0.46], [0.98, 0.60], [0.90, 0.74], [0.74, 0.86], [0.50, 0.95], [0.22, 0.99]]
				if s > 0.0:
					q.reverse()
				for e: Array in q:
					p.append(Vector2(s * float(e[0]) * a, float(e[1]) * h))
			return p
		"key":          # a keyhole, w wide at its foot
			var r := a * 0.86
			p.append(Vector2(-a, 0))
			for j in n * 3 + 1:
				var t := lerpf(deg_to_rad(228.8), deg_to_rad(-48.8), float(j) / (n * 3))
				p.append(Vector2(cos(t) * r, h - r + sin(t) * r))
			p.append(Vector2(a, 0))
			return p
		"circle":
			for j in n * 4:
				var t := TAU * j / (n * 4)
				p.append(Vector2(-sin(t) * a, h * 0.5 - cos(t) * h * 0.5))
			return p
		"oct":
			for j in 8:
				var t := TAU * (j + 0.5) / 8
				p.append(Vector2(-sin(t) * a, h * 0.5 - cos(t) * h * 0.5) / Vector2(cos(PI / 8), 1.0))
			return p
		"chak":         # the stepped cross of the south
			for q: Array in [[-0.36, 0.0], [-0.36, 0.16], [-0.68, 0.16], [-0.68, 0.32], [-1.0, 0.32], [-1.0, 0.68], [-0.68, 0.68], [-0.68, 0.84], [-0.36, 0.84], [-0.36, 1.0],
					[0.36, 1.0], [0.36, 0.84], [0.68, 0.84], [0.68, 0.68], [1.0, 0.68], [1.0, 0.32], [0.68, 0.32], [0.68, 0.16], [0.36, 0.16], [0.36, 0.0]]:
				p.append(Vector2(float(q[0]) * a, float(q[1]) * h))
			return p
		"foil":         # eight leaves round a circle
			for q in 8:
				for j in 5:
					var t := TAU * (q + (j + 0.0) / 5.0) / 8
					var r := 0.86 + 0.14 * sin(PI * j / 5.0)
					p.append(Vector2(-sin(t) * a * r, h * 0.5 - cos(t) * h * 0.5 * r))
			return p
		"star":
			for j in 16:
				var t := TAU * j / 16
				var r := 1.0 if j % 2 == 0 else 0.76
				p.append(Vector2(-sin(t) * a * r, h * 0.5 - cos(t) * h * 0.5 * r))
			return p
		"almond":
			for s: float in [-1.0, 1.0]:
				for j in n * 2:
					var t := float(j) / (n * 2)
					var y := t if s < 0.0 else 1.0 - t
					p.append(Vector2(s * a * pow(sin(PI * y), 0.75), y * h))
			return p
	var hd := head(kind, a, n)
	var sp := h - hd[-1].y
	p.append(Vector2(-a, 0))
	if sp > 1e-3 and hd[0].y > -1e-4:
		pass
	for q in hd:
		p.append(Vector2(-q.x, sp + q.y))
	for j in range(hd.size() - 2, -1, -1):
		p.append(Vector2(hd[j].x, sp + hd[j].y))
	p.append(Vector2(a, 0))
	return p


## the same line, g farther out all round, corner for corner. An open one (a door's) keeps its feet on the floor
static func grow(p: PackedVector2Array, g: float, closed: bool) -> PackedVector2Array:
	if absf(g) < 1e-6:
		return p
	var m := p.size()
	var out := PackedVector2Array()
	for j in m:
		var has0 := closed or j > 0
		var has1 := closed or j < m - 1
		var e0 := (p[j] - p[(j - 1 + m) % m]).normalized() if has0 else Vector2.ZERO
		var e1 := (p[(j + 1) % m] - p[j]).normalized() if has1 else Vector2.ZERO
		var n0 := Vector2(-e0.y, e0.x)
		var n1 := Vector2(-e1.y, e1.x)
		if not has0:
			out.append(p[j] + n1 * g - e1 * (n1.y * g / maxf(0.2, e1.y)))
		elif not has1:
			out.append(p[j] + n0 * g - e0 * (n0.y * g / minf(-0.2, e0.y)))
		else:
			out.append(p[j] + (n0 + n1) / maxf(0.35, 1.0 + n0.dot(n1)) * g)
	return out


static func moved(p: PackedVector2Array, d: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in p:
		out.append(q + d)
	return out


## the regular outline of n corners, r to its corners; turn 0: a corner on +x
static func ring(n: int, r: float, c := Vector2.ZERO, turn := 0.0) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in n:
		var a := turn + TAU * j / n
		p.append(c + Vector2(cos(a), sin(a)) * r)
	return p


static func rect2(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func lay3(p: PackedVector2Array, y: float) -> PackedVector3Array:      # (a plan's line, level, y high)
	var o := PackedVector3Array()
	for q in p:
		o.append(Vector3(q.x, y, q.y))
	return o


static func up3(p: PackedVector2Array, z: float) -> PackedVector3Array:      # (a front's line, upright)
	var o := PackedVector3Array()
	for q in p:
		o.append(Vector3(q.x, q.y, z))
	return o


## a closed sheet's rows end where they began. One that does not is closed here: left open it lacks a strip all the way up, and whoever looks at a pipe looks through it
func sheet(key: String, rows: Array, closed := false, sg := 1.0, both := false, mid := false) -> void:
	if closed and not ((rows[0] as PackedVector3Array)[0]).is_equal_approx((rows[0] as PackedVector3Array)[-1]) or closed and not ((rows[-1] as PackedVector3Array)[0]).is_equal_approx((rows[-1] as PackedVector3Array)[-1]):
		push_warning("a closed sheet that was not (%s)" % key)
		var whole: Array = []
		for r: PackedVector3Array in rows:
			var q := r.duplicate()
			q.append(r[0])
			whole.append(q)
		rows = whole
	super.sheet(key, rows, closed, sg, both, mid)


## a woven band laid along two lines (l its left edge, r its right one, up: the side it shows): across it u 0..1, along it v in lengths of `per` metres, so
## that its figures run on round every bend. For the cloths of tents, girths, the hems of hangings (cd_mats.gd: bd.*)
func ribbon(key: String, l: PackedVector3Array, r: PackedVector3Array, up: Variant = Vector3.UP, per := 1.76, v0 := 0.0) -> void:
	var bf := buf(key)
	var v := v0
	for j in l.size() - 1:
		var base := bf.v.size()
		var u_: Vector3 = up if up is Vector3 else (up as PackedVector3Array)[j]
		var n := (r[j] - l[j]).cross(l[j + 1] - l[j])
		n = (xf.basis * (n if n.dot(u_) > 0.0 else -n)).normalized()
		var ua := (xf.basis * (r[j] - l[j])).normalized()
		var v1 := v + ((l[j + 1] + r[j + 1]) * 0.5).distance_to((l[j] + r[j]) * 0.5) / per
		for p: Vector3 in [l[j], r[j], r[j + 1], l[j + 1]]:
			bf.v.append(xf * p)
			bf.n.append(n)
			bf.t.append_array(PackedFloat32Array([ua.x, ua.y, ua.z, 1.0]))
		bf.u.append_array(PackedVector2Array([Vector2(0.002, v), Vector2(0.998, v), Vector2(0.998, v1), Vector2(0.002, v1)]))
		var cw := (bf.v[base + 1] - bf.v[base]).cross(bf.v[base + 2] - bf.v[base]).dot(n) < 0.0
		bf.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3] if cw else [base, base + 2, base + 1, base, base + 3, base + 2]))
		v = v1


# ------------------------------------------------------------------ ruled faces
## the skin between two lines of the same count, smooth where it bends less than `crease` says (a cosine), sharp where it bends more. UV in
## metres: along the first line, and across. sg turns it over
func rule(key: String, A: PackedVector3Array, B: PackedVector3Array, sg := 1.0, closed := false, crease := 0.72, uo := Vector2.ZERO) -> void:
	var b := buf(key)
	var m := A.size()
	var segs := m if closed else m - 1
	var N := PackedVector3Array()
	N.resize(segs)
	for j in segs:
		var k := (j + 1) % m
		var du := A[k] - A[j]
		if du.length_squared() < 1e-10:
			du = B[k] - B[j]
		var dv := B[j] + B[k] - A[j] - A[k]
		N[j] = (xf.basis * du.cross(dv)).normalized() * sg
	var acc := uo.x
	for j in segs:
		var k := (j + 1) % m
		var L := (A[k] - A[j]).length()
		var L2 := (B[k] - B[j]).length()
		if maxf(L, L2) < 1e-5 or N[j].length_squared() < 0.5:
			acc += L
			continue
		var p := N[(j - 1 + segs) % segs] if closed or j > 0 else N[j]
		var q := N[(j + 1) % segs] if closed or j < segs - 1 else N[j]
		var n0 := (N[j] + p).normalized() if N[j].dot(p) > crease else N[j]
		var n1 := (N[j] + q).normalized() if N[j].dot(q) > crease else N[j]
		var w := [xf * A[j], xf * A[k], xf * B[k], xf * B[j]]
		var T := ((w[1] - w[0]) if L >= L2 else (w[2] - w[3])).normalized() as Vector3
		var base := b.v.size()
		var v0: float = (w[3] - w[0]).length()
		var v1: float = (w[2] - w[1]).length()
		var sgn := 1.0 if N[j].cross(T).dot(w[3] - w[0] + w[2] - w[1]) > 0.0 else -1.0
		for i in 4:
			b.v.append(w[i])
			var n := n0 if i == 0 or i == 3 else n1
			b.n.append(n)
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, sgn]))
		b.u.append_array(PackedVector2Array([Vector2(acc, uo.y), Vector2(acc + L, uo.y), Vector2(acc + L, uo.y - v1), Vector2(acc, uo.y - v0)]))
		for tri: Array in [[0, 1, 2], [0, 2, 3]]:
			var c := (w[tri[1]] - w[tri[0]] as Vector3).cross(w[tri[2]] - w[tri[0]])
			if c.length_squared() < 1e-14:
				continue
			if c.dot(N[j]) < 0.0:
				b.i.append_array(PackedInt32Array([base + tri[0], base + tri[1], base + tri[2]]))
			else:
				b.i.append_array(PackedInt32Array([base + tri[0], base + tri[2], base + tri[1]]))
		acc += L


## the triangles of an outline. The engine's own filler gives up where points lie closer together than a tenth of a millimetre or so (every scalloped apron of the joiner's
## had no front: 2026-12-29); drawn a hundred times as large the same outline can be filled
static func fill_of(poly: PackedVector2Array) -> PackedInt32Array:
	var t := Geometry2D.triangulate_polygon(poly)
	if t.is_empty() and poly.size() > 2:
		var big := PackedVector2Array()
		for p in poly:
			big.append(p * 100.0)
		t = Geometry2D.triangulate_polygon(big)
	return t


## an upright polygon in the wall's frame, facing out of it. pic: its UV runs 0..1 over `box` (its own bounds): a window's picture, a mural's. uo: from which other part
## of its stone it was sawn
func plate(key: String, poly: PackedVector2Array, z := 0.0, o := {}) -> void:
	var idx := fill_of(poly)
	if idx.is_empty():
		push_warning("cd_kit.plate: %s: an outline that cannot be filled" % key)
		return
	var b := buf(key)
	var base := b.v.size()
	var back: bool = o.get("back", false)
	var N := (xf.basis * (Vector3.FORWARD if back else Vector3.BACK)).normalized()
	var T := (xf.basis * Vector3.RIGHT).normalized()
	var pic: bool = o.get("pic", false)
	var uo: Vector2 = o.get("uo", Vector2.ZERO)
	var bx2: Rect2 = o.get("box", Rect2())
	if pic and bx2.size == Vector2.ZERO:
		bx2 = Rect2(poly[0], Vector2.ZERO)
		for p in poly:
			bx2 = bx2.expand(p)
	for p in poly:
		var w := xf * Vector3(p.x, p.y, z)
		b.v.append(w)
		b.n.append(N)
		b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0 if not back else -1.0]))
		if pic:
			var u := (p - bx2.position) / bx2.size
			b.u.append(Vector2(pid + clampf(u.x, 0.0005, 0.9995), 1.0 - u.y))
		else:
			b.u.append(Vector2(w.dot(T), -w.y) + uo)
	if pic:
		pid += 1
	for j in range(0, idx.size(), 3):
		var a0 := base + idx[j]
		var a1 := base + idx[j + 1]
		var a2 := base + idx[j + 2]
		if (b.v[a1] - b.v[a0]).cross(b.v[a2] - b.v[a0]).dot(N) > 0.0:
			var t := a1
			a1 = a2
			a2 = t
		b.i.append_array(PackedInt32Array([a0, a1, a2]))


## the wall's face from x0 to x1 and y0 to y1 with holes in it (outlines that go round), z in front of the wall. It is cut through every
## hole's middle, so no piece has a hole, and the pieces share their corners
func skin(key: String, x0: float, x1: float, y0: float, y1: float, holes: Array = [], z := 0.0, o := {}) -> void:
	if x1 - x0 < 1e-3 or y1 - y0 < 1e-3:
		return
	var cuts: Array = [x0, x1]
	var bb: Array = []
	for h: PackedVector2Array in holes:
		var r := Rect2(h[0], Vector2.ZERO)
		for p in h:
			r = r.expand(p)
		bb.append(r)
		var c := r.position.x + r.size.x * 0.5
		if c > x0 + 2e-3 and c < x1 - 2e-3 and r.end.y > y0 and r.position.y < y1:
			cuts.append(c)
	cuts.sort()
	for i in cuts.size() - 1:
		if float(cuts[i + 1]) - float(cuts[i]) < 2e-3:
			continue
		var box := Rect2(cuts[i], y0, float(cuts[i + 1]) - float(cuts[i]), y1 - y0)
		var polys: Array = [PackedVector2Array([Vector2(cuts[i], y0), Vector2(cuts[i], y1), Vector2(cuts[i + 1], y1), Vector2(cuts[i + 1], y0)])]
		for h in holes.size():
			if not box.grow(1e-4).intersects(bb[h]):
				continue
			var nx: Array = []
			for p: PackedVector2Array in polys:
				nx.append_array(Geometry2D.clip_polygons(p, holes[h]))
			polys = nx
		for p: PackedVector2Array in polys:
			if p.size() >= 3 and absf(area2(p)) > 1e-5:
				plate(key, p, z, o)


## the same face in sawn slabs of about size.x by size.y, in half bond, each from another part of the stone: no line is drawn between them, one sees that their veins do not meet
func slabbed(key: String, x0: float, x1: float, y0: float, y1: float, holes: Array, z: float, size: Vector2, seed_ := 1) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(seed_)
	var rows := maxi(1, roundi((y1 - y0) / size.y))
	var n := maxi(1, roundi((x1 - x0) / size.x))
	var w := (x1 - x0) / n
	for i in rows:
		var ya := lerpf(y0, y1, float(i) / rows)
		var yb := lerpf(y0, y1, float(i + 1) / rows)
		for j in n + (i % 2):
			var xa := maxf(x0, x0 + w * (j - 0.5 * (i % 2)))
			var xb := minf(x1, x0 + w * (j + 1 - 0.5 * (i % 2)))
			skin(key, xa, xb, ya, yb, holes, z, {"uo": Vector2(rng.randf(), rng.randf()) * 9.0})


# ------------------------------------------------------------------ a wall in its own frame
## go into the frame of the wall between a and b as seen from `at` (points of the plan), its foot at y. pop() when done. Returns its length
func on_wall(a: Vector2, b: Vector2, at: Vector2, y := 0.0) -> float:
	push(wall_frame(a, b, at, y))
	return a.distance_to(b)


static func wall_frame(a: Vector2, b: Vector2, at: Vector2, y := 0.0) -> Transform3D:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x)
	if n.dot(at - (a + b) * 0.5) < 0.0:
		n = -n
	var N := Vector3(n.x, 0, n.y)
	var X := Vector3.UP.cross(N)
	var o := a if Vector2(X.x, X.z).dot(d) > 0.0 else b
	return Transform3D(Basis(X, Vector3.UP, N), Vector3(o.x, y, o.y))


## op: {s: its middle along the wall, y: its sill (none: a door), w, h, head, n, orders: [[how wide, how deep, face, reveal]...] from the
## outside in, rev: the reveal's stone, deep: how far in it goes, fill: what closes it, fill_d, pic: that is a picture, shut: nobody passes,
## sill: the key of a door's threshold}
static func line_of(op: Dictionary) -> PackedVector2Array:
	var kind: String = op.get("head", "persian")
	return moved(outline("persian" if kind == "cusp" else kind, op["w"], op["h"], op.get("n", 8)), Vector2(op["s"], op.get("y", 0.0)))


static func is_shut_line(op: Dictionary) -> bool:
	return op.has("y") or str(op.get("head", "")) in CLOSED


## what lines an opening's edge where nobody has said it: a niche's own back; else the broadest of the rings round it; else plain lime
static func rev_of(op: Dictionary) -> String:
	if op.has("rev"):
		return op["rev"]
	if op.get("niche") is Dictionary and (op["niche"] as Dictionary).has("back"):
		return op["niche"]["back"]
	var best := 0.0
	var out := "lime.w"
	for q: Array in op.get("orders", []):
		if float(q[0]) > best:
			best = float(q[0])
			out = str(q[2])
	return out


static func hole(op: Dictionary) -> PackedVector2Array:
	var g := 0.0
	for q: Array in op.get("orders", []):
		g += float(q[0])
	return grow(line_of(op), g, is_shut_line(op))


func opening(op: Dictionary) -> void:
	var c := is_shut_line(op)
	var base := line_of(op)
	var rev := rev_of(op)
	var g := 0.0
	for q: Array in op.get("orders", []):
		g += float(q[0])
	var d := 0.0
	for q: Array in op.get("orders", []):
		var l0 := grow(base, g, c)
		var d1 := d + float(q[1])
		if absf(d1 - d) > 1e-4:
			rule(str(q[3]) if q.size() > 3 else str(q[2]), up3(l0, -d), up3(l0, -d1), -1.0, c)
		g -= float(q[0])
		if absf(g) < 1e-5:
			g = 0.0
		_ring(str(q[2]), l0, grow(base, g, c), -d1, c)
		d = d1
	var deep: float = op.get("deep", 0.4)
	if op.has("fill"):      # (the reveal goes as far in as what closes it stands)
		deep = maxf(deep, float(op.get("fill_d", 0.0)))
	if deep > d + 1e-4:
		rule(rev, up3(base, -d), up3(base, -deep), -1.0, c)
	if str(op.get("head", "")) == "cusp":
		_fringe(op, d + 0.03)
	if op.has("fill"):
		plate(str(op["fill"]), base, -float(op.get("fill_d", deep * 0.7)), {"pic": op.get("pic", true)})
	elif deep > d + 1e-4 and rev != "" and (not c or op.get("door", false)) and KFxSwitch.on("cd_under"):
		_collar(op, base, -deep + 0.004, rev, c)      # (a finger's breadth behind the wall of the room beyond: in one plane with it the two would flicker)
	if not c and op.get("sill", "x") != "":
		var sk: String = op.get("sill", rev) if op.has("sill") else rev
		var x0: float = op["s"] - op["w"] * 0.5
		var x1: float = op["s"] + op["w"] * 0.5
		var za := 0.003      # (its two edges stand a hair before the walls' faces, which run on under it)
		var zb := -deep - 0.003
		quad(sk, Vector3(x0, 0.004, za), Vector3(x1, 0.004, za), Vector3(x1, 0.004, zb), Vector3(x0, 0.004, zb), Vector3.UP)
		quad(sk, Vector3(x0, -0.03, za), Vector3(x1, -0.03, za), Vector3(x1, 0.004, za), Vector3(x0, 0.004, za), Vector3.BACK)
		quad(sk, Vector3(x0, -0.03, zb), Vector3(x1, -0.03, zb), Vector3(x1, 0.004, zb), Vector3(x0, 0.004, zb), Vector3.FORWARD)


## Where a way through a wall ends the next room's own begins, and the two are seldom cut alike: a flat head here, a pointed one there. Round this one's end, toward the other,
## as much masonry as the other could leave open; else one looks past its corners at the back of this room's wall
func _collar(op: Dictionary, base: PackedVector2Array, z: float, key: String, closed: bool) -> void:
	var more: Vector2 = Vector2(0.22, 0.22) + (op.get("slack", Vector2.ZERO) as Vector2)
	var x0: float = op["s"] - op["w"] * 0.5
	var x1: float = op["s"] + op["w"] * 0.5
	var lo: float = op.get("y", 0.0)
	var top: float = lo + op["h"]
	var hi: float = top + more.y
	for q: Vector2 in [Vector2(x0 - more.x, x0), Vector2(x1, x1 + more.x)]:
		quad(key, Vector3(q.x, lo, z), Vector3(q.y, lo, z), Vector3(q.y, hi, z), Vector3(q.x, hi, z), Vector3.FORWARD)
	if closed:
		quad(key, Vector3(x0, top, z), Vector3(x1, top, z), Vector3(x1, hi, z), Vector3(x0, hi, z), Vector3.FORWARD)
		return
	var way := signf(base[-1].x - base[0].x)
	for j in base.size() - 1:
		var a := base[j]
		var b := base[j + 1]
		if (b.x - a.x) * way > 1e-4 and maxf(a.y, b.y) > lo + 0.3:      # (what runs back under itself is the waist of a horseshoe)
			quad(key, Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), Vector3(b.x, hi, z), Vector3(a.x, hi, z), Vector3.FORWARD)


## the picture on a sheet just laid (its points from `from` on, m to a row) runs straight up it: where its rows are of different lengths it is sheared, and stone looks combed
func upright(key: String, from: int, m: int) -> void:
	var b := buf(key)
	var u := b.u
	b.u = PackedVector2Array()
	for i in range(from + m, u.size()):
		u[i].x = u[from + (i - from) % m].x
	b.u = u


## what has been drawn in this stuff since the vertex `from` lies as a floor does: its picture runs on from piece to piece, in the zone's metres, whichever way each was built
func lie_flat(key: String, from := 0) -> void:
	var b: Buf = buf(key)
	var u := b.u
	var t := b.t
	b.u = PackedVector2Array()
	b.t = PackedFloat32Array()
	for i in range(from, b.v.size()):
		u[i] = Vector2(b.v[i].x, b.v[i].z)
		var T := Vector3.RIGHT - b.n[i] * b.n[i].x
		T = T.normalized() if T.length_squared() > 1e-6 else Vector3.BACK
		t[i * 4] = T.x
		t[i * 4 + 1] = T.y
		t[i * 4 + 2] = T.z
		t[i * 4 + 3] = 1.0
	b.u = u
	b.t = t


## what does not stand on the floor is seen from below: it has an underside, unless it is said that it needs none ("bot": false)
func taper(key: String, p0: PackedVector2Array, y0: float, p1: PackedVector2Array, y1: float, o := {}) -> void:
	super(key, p0, y0, p1, y1, o)
	if o.has("bot") or o.get("in", false) or not KFxSwitch.on("cd_under"):
		return
	if y1 < y0 - 1e-4:
		flat(key, p1, y1, false)
	elif y0 > 0.02:
		flat(key, p0, y0, false)


## the leaves of a cusped arch: a plate cut to them, hung in the arch
func _fringe(op: Dictionary, d: float) -> void:
	var a: float = op["w"] * 0.5
	var key: String = op.get("fringe", rev_of(op))
	var hp := head("persian", a, 14)
	var o := Vector2(op["s"], float(op.get("y", 0.0)) + float(op["h"]) - hp[-1].y)
	var len := PackedFloat32Array([0.0])
	for j in range(1, hp.size()):
		len.append(len[j - 1] + hp[j].distance_to(hp[j - 1]))
	var N := 36      # (four leaves and a half a side)
	for sx: float in [-1.0, 1.0]:
		var ou := PackedVector2Array()
		var inn := PackedVector2Array()
		for j in N + 1:
			var s := len[-1] * j / N
			var q := 1
			while q < hp.size() - 1 and len[q] < s:
				q += 1
			var t := (s - len[q - 1]) / maxf(1e-6, len[q] - len[q - 1])
			var p := hp[q - 1].lerp(hp[q], t)
			var e := (hp[q] - hp[q - 1]).normalized()
			var dep := a * (0.06 + 0.15 * (1.0 - absf(sin(PI * 4.5 * j / N))))
			var r := p + Vector2(-e.y, e.x) * dep
			if j == N:
				r = Vector2(0.0, p.y - dep * 1.3)
			ou.append(o + Vector2(p.x * sx, p.y))
			inn.append(o + Vector2(maxf(0.0, r.x) * sx, r.y))
		_ring(key, ou, inn, -d, false)
		for j in N:
			quad(key, Vector3(ou[j].x, ou[j].y, -d - 0.07), Vector3(ou[j + 1].x, ou[j + 1].y, -d - 0.07), Vector3(inn[j + 1].x, inn[j + 1].y, -d - 0.07), Vector3(inn[j].x, inn[j].y, -d - 0.07), Vector3.FORWARD)
		rule(str(op.get("fringe_edge", key)), up3(inn, -d), up3(inn, -d - 0.07), sx, false, 0.9)


## the flat ring between two lines
func _ring(key: String, a: PackedVector2Array, b: PackedVector2Array, z: float, closed: bool) -> void:
	var m := a.size()
	for j in (m if closed else m - 1):
		var k := (j + 1) % m
		quad(key, Vector3(a[j].x, a[j].y, z), Vector3(a[k].x, a[k].y, z), Vector3(b[k].x, b[k].y, z), Vector3(b[j].x, b[j].y, z), Vector3.BACK)


## a moulding along a line, prof [(how far outside the line, how far out of the wall)], from its inner edge over its top to its outer one
func mould(key: String, l: PackedVector2Array, prof: PackedVector2Array, closed: bool, crease := 0.8) -> void:
	for j in prof.size() - 1:
		rule(key, up3(grow(l, prof[j].x, closed), prof[j].y), up3(grow(l, prof[j + 1].x, closed), prof[j + 1].y), 1.0, closed, crease)


static func prof_rope(w: float, d: float, n := 6) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in n + 1:
		var a := PI * j / n
		p.append(Vector2(w * 0.5 - cos(a) * w * 0.5, sin(a) * d))
	return p


static func prof_flat(g: float, w: float, d: float, c := 0.012) -> PackedVector2Array:
	return PackedVector2Array([Vector2(g, 0), Vector2(g, d - c), Vector2(g + c, d), Vector2(g + w - c, d), Vector2(g + w, d - c), Vector2(g + w, 0)])


## a whole wall: bands [[y0, y1, key(, how far it stands out)]] with the openings cut through all of them. o: t (its colliders' depth), solid,
## caps (true: the bands that stand out get an upper edge), keep_foot
## (a band's fifth: Vector2, the size of the slabs it is faced with)
func wall2(a: Vector2, b: Vector2, at: Vector2, y0: float, y1: float, ops: Array, bands: Array, o := {}) -> void:
	var L := on_wall(a, b, at, y0 + float(o.get("foot", 0.0)))
	var holes: Array = []
	for op: Dictionary in ops:
		holes.append(hole(op))
		if op.has("niche"):
			niche(op, op["niche"])
		else:
			opening(op)
	for q: Array in bands:
		var z: float = q[3] if q.size() > 3 else 0.0
		if q.size() > 4:
			slabbed(str(q[2]), o.get("x0", 0.0), L - float(o.get("x1", 0.0)), float(q[0]) - y0, float(q[1]) - y0, holes, z, q[4], int(L * 977.0 + a.x * 131.0 + a.y * 17.0))
		else:
			skin(str(q[2]), o.get("x0", 0.0), L - float(o.get("x1", 0.0)), float(q[0]) - y0, float(q[1]) - y0, holes, z)
		if z > 0.0:      # (a band that stands out: its upper and lower edge, and the edges round what is cut through it)
			for e in 2:
				var yy: float = float(q[e]) - y0
				if e == 0 and yy < 0.01:
					continue
				var iv: Array = [Vector2(0, L)]
				for h: PackedVector2Array in holes:
					var x := _across_y(h, yy)
					if x.y > x.x:
						iv = _sub(iv, [x])
				for s: Vector2 in iv:
					quad(str(q[2]), Vector3(s.x, yy, 0), Vector3(s.y, yy, 0), Vector3(s.y, yy, z), Vector3(s.x, yy, z), Vector3.UP if e == 1 else Vector3.DOWN)
			for i in ops.size():
				var h: PackedVector2Array = holes[i]
				var part_ := Geometry2D.intersect_polyline_with_polygon(h if not is_shut_line(ops[i]) else h + PackedVector2Array([h[0]]), PackedVector2Array([Vector2(-1, float(q[0]) - y0), Vector2(-1, float(q[1]) - y0), Vector2(L + 1, float(q[1]) - y0), Vector2(L + 1, float(q[0]) - y0)]))
				for pl: PackedVector2Array in part_:
					rule(str(q[2]), up3(pl, z), up3(pl, 0.0), -1.0)
	if KFxSwitch.on("cd_under"):
		_behind(o.get("x0", 0.0), L - float(o.get("x1", 0.0)), y1 - y0, y0, bands, holes)
	if o.get("solid", true):
		walls_solid(L, 0.0, y1 - y0, ops, o.get("t", 0.4))
	pop()


## Where one band of a wall meets the next, the floor or the ceiling, long edges lie against edges cut into many pieces, and between such there are cracks finer than a hair:
## the sky shone through them, a row of white dots along every dark cornice. A strip of the same stuff, a nail's breadth behind, and it is shut
func _behind(x0: float, x1: float, h: float, y0: float, bands: Array, holes: Array) -> void:
	var at := {}
	for q: Array in bands:
		for e in 2:
			var y := snappedf(clampf(float(q[e]) - y0, 0.0, h), 0.001)
			if e == 0 or not at.has(y):
				at[y] = str(q[2])
	for y: float in at:
		var iv: Array = [Vector2(x0, x1)]
		for hole_: PackedVector2Array in holes:
			var lo := INF
			var hi := -INF
			for e: float in [-0.05, 0.0, 0.05]:
				var x := _across_y(hole_, y + e)
				if x.y > x.x:
					lo = minf(lo, x.x)
					hi = maxf(hi, x.y)
			if hi > lo:
				iv = _sub(iv, [Vector2(lo - 0.01, hi + 0.01)])
		for s: Vector2 in iv:
			if s.y - s.x > 0.02:
				quad(at[y], Vector3(s.x, y - 0.05, -0.008), Vector3(s.y, y - 0.05, -0.008), Vector3(s.y, y + 0.05, -0.008), Vector3(s.x, y + 0.05, -0.008), Vector3(0, 0, 1))


## from where to where a line is open at height y
static func _across_y(l: PackedVector2Array, y: float) -> Vector2:
	var lo := INF
	var hi := -INF
	for j in l.size():
		var p := l[j]
		var q := l[(j + 1) % l.size()]
		if (p.y - y) * (q.y - y) <= 0.0 and absf(p.y - q.y) > 1e-9:
			var x := lerpf(p.x, q.x, (y - p.y) / (q.y - p.y))
			lo = minf(lo, x)
			hi = maxf(hi, x)
	return Vector2(lo, hi) if hi > lo else Vector2.ZERO


## boxes behind the wall's face, with a way through every opening one can walk through (in the wall's frame)
func walls_solid(L: float, y0: float, y1: float, ops: Array, t: float) -> void:
	var iv: Array = []
	for op: Dictionary in ops:
		if op.get("shut", false) or (float(op.get("y", 0.0)) > 0.6 and not op.get("door", false)) or op.has("fill"):      # (a window; but a door may lie at the head of a stair)
			continue
		var w := float(op["w"])
		if str(op.get("head", "")) == "trap":      # (its jambs lean in. But whoever is seventy-two centimetres through must get through it, and with a hand's breadth to spare)
			w = maxf(w * 0.8, minf(w, 0.86))
		var s := float(op["s"])
		iv.append(Vector2(s - w * 0.5, s + w * 0.5))
		var top := float(op.get("y", 0.0)) + float(op["h"]) - (rise_of(str(op.get("head", "persian")), op["w"]) * 0.45)
		if top < y1 - 0.05:
			sol_box(s - w * 0.5, top, -t, s + w * 0.5, y1, 0.0)
		if op.has("y") and float(op["y"]) > 0.02:
			sol_box(s - w * 0.5, y0, -t, s + w * 0.5, float(op["y"]), 0.0)
	for s: Vector2 in _sub([Vector2(0, L)], iv):
		sol_box(s.x, y0, -t, s.y, y1, 0.0)


## A winding stair one can walk up. The parent lays one solid piece under five treads: round a thin newel such a piece stands up like a wall at its lower edge, and a
## body does not get past it. Here no piece is wider than nine degrees, and from one to the next it is a finger's breadth
func helix(key: String, c: Vector2, r0: float, r1: float, y0: float, th0: float, dth: float, rise: float, n: int, o := {}) -> void:
	var was := cols.size()
	super(key, c, r0, r1, y0, th0, dth, rise, n, o)
	cols.resize(was)
	var th: float = o.get("thick", 0.4)
	var m := ceili(n * absf(dth) / deg_to_rad(9.0))
	for i in m:
		var pts := PackedVector3Array()
		for e: float in [float(i) / m, float(i + 1) / m]:
			var a := th0 + dth * n * e
			var y := y0 + rise * minf(n * e + 0.45, n)
			for r: float in [r0, r1]:
				pts.append(Vector3(c.x + cos(a) * r, y, c.y + sin(a) * r))
				pts.append(Vector3(c.x + cos(a) * r, y - th, c.y + sin(a) * r))
		sol_hull(pts)


## THE LANDING AT A WINDING STAIR'S HEAD: the sector from angle a on by `turn` (the way the stair goes round), r0 to r1, its top at y. Without one the last tread ends at the
## open well, and whoever comes up it steps off into the air or finds no floor within a hand of it
func helix_head(key: String, c: Vector2, r0: float, r1: float, y: float, a: float, turn: float, o := {}) -> void:
	var th: float = o.get("thick", 0.12)
	var m := maxi(2, ceili(absf(turn) / deg_to_rad(9.0)))
	var poly := PackedVector2Array()
	for i in m + 1:
		poly.append(c + Vector2.from_angle(a + turn * i / m) * r1)
	for i in m + 1:
		poly.append(c + Vector2.from_angle(a + turn * (m - i) / m) * r0)
	prism(key, poly, y - th, y, {"bot": true})
	for i in m:
		var pts := PackedVector3Array()
		for e: float in [float(i) / m, float(i + 1) / m]:
			for r: float in [r0, r1]:
				var p := c + Vector2.from_angle(a + turn * e) * r
				pts.append(Vector3(p.x, y, p.y))
				pts.append(Vector3(p.x, y - th, p.y))
		sol_hull(pts)



## a rail on posts along the edge of a floor (pts lie on the floor), and what stops one there: across the end of a landing, beside the head of a stair
func handrail(key: String, pts: PackedVector3Array, bay := 0.9, r := 0.022, h := 0.95) -> void:
	var line := PackedVector3Array()
	for p in pts:
		line.append(p + Vector3(0, h, 0))
	tube(key, line, r, 8, true)
	for i in pts.size() - 1:
		var a := pts[i]
		var b := pts[i + 1]
		var n := maxi(1, ceili(a.distance_to(b) / bay))
		for j in n + (1 if i == pts.size() - 2 else 0):
			var p := a.lerp(b, float(j) / n)
			tube(key, PackedVector3Array([p, p + Vector3(0, h, 0)]), r * 0.6, 6)
		var d := b - a
		var s := Vector3(d.z, 0, -d.x).normalized() * 0.03
		var up := Vector3(0, h + 0.06, 0)
		sol_hull(PackedVector3Array([a + s, a - s, b + s, b - s, a + s + up, a - s + up, b + s + up, b - s + up]))


func helix_guard(c: Vector2, r: float, h: float, y0: float, th0: float, dth: float, rise: float, j0: int, j1: int, per := 2) -> void:
	super(c, r, h, y0, th0, dth, rise, j0, j1, clampi(int(deg_to_rad(24.0) / absf(dth)), 1, per))


## what one holds on to there: a rail that goes round with the stair, on a thin post at every `every`th tread (the guard above is only what stops one)
func helix_rail(key: String, c: Vector2, r: float, y0: float, th0: float, dth: float, rise: float, j0: int, j1: int, h := 0.92, every := 1, thick := 0.017) -> void:
	var line := PackedVector3Array()
	for i in (j1 - j0) * 2 + 1:
		var e := j0 + i * 0.5
		var a := th0 + dth * (e + 0.5)
		var top := Vector3(c.x + cos(a) * r, y0 + rise * (e + 1.0) + h, c.y + sin(a) * r)
		line.append(top)
		if i % (2 * every) == 0:
			tube(key, PackedVector3Array([top - Vector3(0, h, 0), top]), thick * 0.5, 6)
	tube(key, line, thick, 8, true)


# ------------------------------------------------------------------ straps, nets, vaults
## a bar w wide and d proud along pts, `nrm` the way the surface it lies on faces at each point
func strap(key: String, pts: PackedVector3Array, nrm: PackedVector3Array, w: float, d: float, sink := 0.01, crease := 0.7) -> void:
	var m := pts.size()
	var L := [PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for j in m:
		var t := (pts[mini(j + 1, m - 1)] - pts[maxi(j - 1, 0)]).normalized()
		var s := t.cross(nrm[j]).normalized()
		var n := s.cross(t).normalized()
		if n.dot(nrm[j]) < 0.0:
			n = -n
		L[0].append(pts[j] - s * w * 0.5 - n * sink)
		L[1].append(pts[j] - s * w * 0.42 + n * d)
		L[2].append(pts[j] + s * w * 0.42 + n * d)
		L[3].append(pts[j] + s * w * 0.5 - n * sink)
	for q in 3:
		rule(key, L[q], L[q + 1], -1.0, false, crease)


## the sides and the head of a way through a wall, from z0 to z1 (z1 > z0) of the frame: `l` is its outline, from its left foot over to its right one
func throat(key: String, l: PackedVector2Array, z0: float, z1: float) -> void:
	rule(key, up3(l, z0), up3(l, z1), 1.0, false, 0.8)


## a vault over x from -a to a whose section is a head, run along z: seen from below. rows: where along z it is cut
func barrel(key: String, kind: String, a: float, y: float, z0: float, z1: float, o := {}) -> void:
	var l := _vault_line(kind, a, y, o.get("n", 8), o.get("press", 1.0))
	var A := PackedVector3Array()
	var B := PackedVector3Array()
	for p in l:
		A.append(Vector3(p.x, p.y, z0))
		B.append(Vector3(p.x, p.y, z1))
	rule(key, A, B, float(o.get("sg", 1.0)) * signf(z1 - z0), false, 0.6)


## (press: a vault lower than its arch would have it, where there is a floor over it)
static func _vault_line(kind: String, a: float, y: float, n: int, press := 1.0) -> PackedVector2Array:
	var hd := head(kind, a, n)
	var l := PackedVector2Array()
	for q in hd:
		l.append(Vector2(-q.x, y + q.y * press))
	for j in range(hd.size() - 2, -1, -1):
		l.append(Vector2(hd[j].x, y + hd[j].y * press))
	return l


## the point of such a vault over x, and the way it faces (down into the room)
static func on_vault(l: PackedVector2Array, x: float) -> Array:
	for j in l.size() - 1:
		if x <= l[j + 1].x + 1e-6:
			var t := clampf((x - l[j].x) / maxf(1e-6, l[j + 1].x - l[j].x), 0.0, 1.0)
			var d := (l[j + 1] - l[j]).normalized()
			return [l[j].y + (l[j + 1].y - l[j].y) * t, Vector3(d.y, -d.x, 0)]
	return [l[-1].y, Vector3.LEFT]


## a line of the plan carried up onto the vault: its points and the way the vault faces at each
static func on_vault_line(l: PackedVector2Array, a: Vector2, b: Vector2, n: int) -> Array:
	var pts := PackedVector3Array()
	var nr := PackedVector3Array()
	for j in n + 1:
		var p := a.lerp(b, float(j) / n)
		var q := on_vault(l, p.x)
		pts.append(Vector3(p.x, q[0], p.y))
		nr.append(q[1])
	return [pts, nr]


# ------------------------------------------------------------------ the honeycomb (muqarnas)
## ONE CELL, a unit wide, a unit high, a unit out: a little pointed arch. Its hollow starts flush with the tier below and curves out to the
## arch's line; the piece over the arch stands flush with the foot of the tier above. A gilt line runs along the arch
static func _arch(u: float) -> float:
	return 0.24 + 0.66 * pow(maxf(0.0, 1.0 - absf(u)), 0.62)


func _cell(key: String, edge: String, span := "") -> String:
	var nm := "muq_%s_%s_%s" % [key, edge, span]
	if has_part(nm):
		return nm
	var p := piece(nm)
	if span == "":
		span = key
	const V := 5
	const US := [-1.0, -0.86, -0.6, -0.3, 0.0, 0.3, 0.6, 0.86, 1.0]
	var rows: Array = []
	for j in V + 1:
		var t := float(j) / V
		var r := PackedVector3Array()
		for u: float in US:
			r.append(Vector3(u * 0.5, t * _arch(u), pow(t, 2.3)))
		rows.append(r)
	p.sheet(key, rows, false, 1.0)
	var a := PackedVector3Array()
	var m := PackedVector3Array()
	var c := PackedVector3Array()
	for u: float in US:
		a.append(Vector3(u * 0.5, _arch(u), 1.0))
		m.append(Vector3(u * 0.5, minf(1.0, _arch(u) + 0.10), 1.0))
		c.append(Vector3(u * 0.5, 1.0, 1.0))
	p.rule(span, a, c)
	var a1 := PackedVector3Array()
	var m1 := PackedVector3Array()
	for j in a.size():
		a1.append(a[j] + Vector3(0, -0.02, 0.05))
		m1.append(m[j] + Vector3(0, 0, 0.05))
	p.rule(edge, a1, m1)
	p.rule(edge, a, a1)
	return nm


## a cornice of cells along a level line that has the room (`at`) on one side: tiers, each `out` farther in and `hi` higher. Returns the line
## at its head. key may be a list, a tier each. (out near half of `wide`: then the tiers close in a square corner of themselves.)
## o: closed, at, span (the piece over each arch: a key or a list)
func honey(key: Variant, edge: String, path: PackedVector2Array, y: float, tiers: int, wide: float, hi: float, out: float, o := {}) -> PackedVector2Array:
	var closed: bool = o.get("closed", true)
	var l := path
	var n0: Array = []
	for t in tiers:
		var kk: String = (key as Array)[t % (key as Array).size()] if key is Array else str(key)
		var sp: Variant = o.get("span", "")
		var nm := _cell(kk, edge, (sp as Array)[t % (sp as Array).size()] if sp is Array else str(sp))
		var m := l.size()
		var go: float = (o["outs"] as PackedFloat32Array)[t] if o.has("outs") else out      # (under nought on a closed line: it grows, as round a tower's head)
		var next := _inward(l, go, closed, o.get("at", Vector2.INF))
		for j in (m if closed else m - 1):
			var a := l[j]
			var b := l[(j + 1) % m]
			var a2 := next[j]
			var b2 := next[(j + 1) % m]
			var L := a.distance_to(b)
			if t == 0:
				n0.append(maxi(1, roundi(L / wide)))
			if L < wide * 0.3:
				continue
			var fr := wall_frame(a, b, (a2 + b2) * 0.5, y + hi * t)
			var n := maxi(1, roundi(L / wide))
			if (n + int(n0[j]) + t) % 2 == 1:      # (a rib stands over the middle of an arch: the count changes by one from tier to tier)
				n += 1 if L / wide > n or n == 1 else -1
			var w := L / n
			for q in n:
				put(nm, fr * Transform3D(Basis.from_scale(Vector3(w, hi, absf(go))), Vector3((q + 0.5) * w, 0, 0)))
		l = next
	return l


static func _inward(p: PackedVector2Array, d: float, closed: bool, at: Vector2) -> PackedVector2Array:
	if closed:
		return inset(p, d)
	var m := p.size()
	var out := PackedVector2Array()
	var e := (p[1] - p[0]).normalized()
	var sg := 1.0 if Vector2(-e.y, e.x).dot(at - (p[0] + p[1]) * 0.5) > 0.0 else -1.0
	for j in m:
		var e0 := (p[j] - p[j - 1]).normalized() if j > 0 else (p[1] - p[0]).normalized()
		var e1 := (p[j + 1] - p[j]).normalized() if j < m - 1 else (p[m - 1] - p[m - 2]).normalized()
		var n0 := Vector2(-e0.y, e0.x) * sg
		var n1 := Vector2(-e1.y, e1.x) * sg
		out.append(p[j] + (n0 + n1) / maxf(0.3, 1.0 + n0.dot(n1)) * d)
	return out


## tiers of cells round c between the angles a0 and a1, each between two radii and two heights: rs [r at each tier's foot, and the last one's
## head], y0 its foot, hi a tier's height, m cells in the lowest
func honey_ring(key: Variant, edge: String, c: Vector2, rs: PackedFloat32Array, y0: float, hi: float, m: int, a0 := 0.0, a1 := TAU, o := {}) -> void:
	var full := absf(absf(a1 - a0) - TAU) < 1e-3
	var n := m
	for t in rs.size() - 1:
		var kk: String = (key as Array)[t % (key as Array).size()] if key is Array else str(key)
		var sp: Variant = o.get("span", "")
		var nm := _cell(kk, edge, (sp as Array)[t % (sp as Array).size()] if sp is Array else str(sp))
		var hue: Callable = o.get("hue", Callable())      # (a key for every single cell: hue(tier, angle))
		while n > 5 and absf(a1 - a0) * rs[t] / n < float(o.get("least", 0.45)) * hi:
			n = ceili(n / 2.0)
		var da := (a1 - a0) / n
		for q in n + (1 if t % 2 == 1 and not full else 0):
			var a := a0 + da * (q + 0.5 - 0.5 * (t % 2))
			put(_cell(str(hue.call(t, a)), edge) if hue.is_valid() else nm, facing_in(a, y0 + hi * t, rs[t], c) * Transform3D(Basis.from_scale(Vector3(2.0 * rs[t] * tan(minf(1.2, absf(da) * 0.5)), hi, maxf(0.015, rs[t] - rs[t + 1]))), Vector3.ZERO))


## the inside of a dome in cells, from radius r at y closing to r_end at y + h: it stands up first and leans in at the end
func honey_dome(key: Variant, edge: String, c: Vector2, r: float, r_end: float, y: float, h: float, tiers: int, m: int, a0 := 0.0, a1 := TAU, o := {}) -> void:
	var rs := PackedFloat32Array()
	for t in tiers + 1:
		rs.append(lerpf(r_end, r, sqrt(maxf(0.0, 1.0 - pow(float(t) / tiers, 1.7)))))
	honey_ring(key, edge, c, rs, y, h / tiers, m, a0, a1, o)


## half the width of a head at the height y over its springing
static func half_at(kind: String, a: float, y: float) -> float:
	if y <= 0.0:
		return a
	var hd := head(kind, a, 12)
	for j in range(1, hd.size()):
		if hd[j].y >= y:
			return lerpf(hd[j - 1].x, hd[j].x, clampf((y - hd[j - 1].y) / maxf(1e-6, hd[j].y - hd[j - 1].y), 0.0, 1.0))
	return 0.0


## A NICHE in the wall's frame: the op as for `opening`, a half round behind it, a hood of cells over that. o: back (the half round), hood (a key or
## a list), edge, span, tiers, cells, floor, deep (its reveal), flat (how far it goes straight in before it is round)
func niche(op: Dictionary, o := {}) -> void:
	if o.is_empty() and op.get("niche") is Dictionary:
		o = op["niche"]
	var od := 0.0
	for q: Array in op.get("orders", []):
		od += float(q[1])
	var d: float = maxf(od + 0.02, o.get("deep", od + 0.12))
	var q2 := op.duplicate()
	q2["deep"] = d
	q2["sill"] = ""
	opening(q2)
	var kind: String = op.get("head", "persian")
	if kind == "cusp":
		kind = "persian"
	var w: float = op["w"]
	var h: float = op["h"]
	var up := rise_of(kind, w)
	var sp := h - up
	var r := w * 0.5 + 0.03
	var back: String = o.get("back", "pt.wh")
	push(Transform3D(Basis.IDENTITY, Vector3(op["s"], op.get("y", 0.0), -d)))
	lathe(back, PackedVector2Array([Vector2(r, 0), Vector2(r, sp + 0.002)]), 18, PI, TAU, true)
	var fl := PackedVector2Array()
	for j in 19:
		fl.append(Vector2(cos(PI + PI * j / 18), sin(PI + PI * j / 18)) * r)
	flat(str(o.get("floor", back)), fl, 0.003, true)
	if up < 0.08:      # (a level head: no room for a hood)
		flat(back, fl, h, false)
		pop()
		return
	var tiers: int = o.get("tiers", maxi(3, roundi(up / 0.24)))
	var hi := up / (tiers - 1) if tiers > 1 else up
	var rs := PackedFloat32Array([r])
	for t in range(1, tiers + 1):
		rs.append(half_at(kind, w * 0.5, up * (t - 1) / float(tiers - 1)) + 0.03 if t < tiers else 0.02)
	honey_ring(o.get("hood", back), str(o.get("edge", "gilt")), Vector2.ZERO, rs, sp, hi, o.get("cells", maxi(5, roundi(PI * r / (hi * 1.1)))), PI, TAU, {"span": o.get("span", "")})
	pop()


# ------------------------------------------------------------------ domes and turned things
## a dome's side as [(r, y)] from its foot: hemi, persian (four-centred), onion (it swells before it closes), saucer
static func dome_prof(kind: String, r: float, h: float, n := 14) -> PackedVector2Array:
	var p := PackedVector2Array()
	match kind:
		"onion":
			for j in n + 1:
				var t := float(j) / n
				var b := Vector2(0.90, 0).bezier_interpolate(Vector2(1.26, 0.30), Vector2(0.92, 0.72), Vector2(0.0, 1.0), t)
				p.append(Vector2(b.x * r, b.y * h))
		"persian":
			for j in n + 1:
				var t := float(j) / n
				var b := Vector2(1.0, 0).bezier_interpolate(Vector2(1.03, 0.52), Vector2(0.62, 0.80), Vector2(0.0, 1.0), t)
				p.append(Vector2(b.x * r, b.y * h))
		_:
			for j in n + 1:
				var a := PI * 0.5 * j / n
				p.append(Vector2(cos(a) * r, sin(a) * h))
	return p


## a dome of gores: keys in turn, `per` strips across each, each swelling by `lobe` of its radius; between them ribs of `rib` (a key), rw thick.
## o: a0, a1, inward (seen from below), rib_n (every how many gores), sit (its foot's height)
func dome(keys: Array, c: Vector3, prof: PackedVector2Array, gores: int, o := {}) -> void:
	var per: int = o.get("per", 4)
	var lobe: float = o.get("lobe", 0.0)
	var a0: float = o.get("a0", 0.0)
	var a1: float = o.get("a1", TAU)
	var sg := 1.0 if o.get("inward", false) else -1.0
	var skip: Array = o.get("skip", [])
	for g in gores:
		if g in skip:
			continue
		var g0 := lerpf(a0, a1, float(g) / gores)
		var g1 := lerpf(a0, a1, float(g + 1) / gores)
		var rows: Array = []
		for p in prof:
			var row := PackedVector3Array()
			for j in per + 1:
				var t := float(j) / per
				var a := lerpf(g0, g1, t)
				var r := p.x * (1.0 + lobe * (sin(PI * t) - 0.5))
				row.append(c + Vector3(cos(a) * r, p.y, sin(a) * r))
			rows.append(row)
		sheet(str(keys[g % keys.size()]), rows, false, sg)
	if o.has("rib"):
		var every: int = o.get("every", 1)
		var rw: float = o.get("rw", 0.08)
		for g in range(0, gores + (0 if absf(absf(a1 - a0) - TAU) < 1e-3 else 1), every):
			if g in o.get("bare", []):
				continue
			var a := lerpf(a0, a1, float(g) / gores)
			var pts := PackedVector3Array()
			var nr := PackedVector3Array()
			for j in prof.size():
				var p := prof[j]
				var d := (prof[mini(j + 1, prof.size() - 1)] - prof[maxi(j - 1, 0)]).normalized()
				var r := p.x * (1.0 - lobe * 0.5)
				pts.append(c + Vector3(cos(a) * r, p.y, sin(a) * r))
				nr.append(Vector3(cos(a) * d.y, -d.x, sin(a) * d.y) * -sg)
			strap(str(o["rib"]), pts, nr, rw, rw * float(o.get("proud", 0.6)))


## stacked outlines, each [(outline), y]: a shaft that twists, a bell, a lotus. smooth: round
func loft(key: String, rows: Array, smooth := true, o := {}) -> void:
	for j in rows.size() - 1:
		if not smooth:
			taper(key, rows[j][0], rows[j][1], rows[j + 1][0], rows[j + 1][1], {"top": false})
	if smooth:
		var R: Array = []
		for q: Array in rows:
			var r := PackedVector3Array()
			for p: Vector2 in q[0]:
				r.append(Vector3(p.x, q[1], p.y))
			r.append(r[0])
			R.append(r)
		sheet(key, R, true, -1.0 if area2(rows[0][0]) > 0.0 else 1.0)
	if o.get("top", false):
		flat(key, rows[-1][0], rows[-1][1], true)


## a round outline with n flutes `deep` (of its radius) cut into it; m points a flute
static func fluted(r: float, n: int, deep: float, turn := 0.0, m := 4, convex := false) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in n * m:
		var a := turn + TAU * j / (n * m)
		var f := absf(sin(PI * float(j % m) / m))
		p.append(Vector2(cos(a), sin(a)) * r * (1.0 - deep * (1.0 - f if convex else f)))
	return p


## COLUMNS, each a part with its foot at the origin; r at the shaft's foot, h to its capital's head, where it is `cap` across.
## kinds: talar (a tall faceted timber with a honeycomb head), twist (a rope of stone), flute, andes (a stepped shaft in bands), drum (a cistern's)
func column(kind: String, h: float, r: float, o := {}) -> String:
	var nm := "col_%s_%d_%d%s" % [kind, int(h * 100), int(r * 1000), o.get("name", "")]
	if has_part(nm):
		return nm
	var p := piece(nm, o.get("far", 0.0))
	var key: String = o.get("key", "cal")
	var gold: String = o.get("gold", "gilt")
	var base: String = o.get("base", key)
	var cap: float = o.get("cap", r * 2.4)      # half of the capital's head
	match kind:
		"talar":
			var bh := r * 2.6
			p.prism(base, rect2(-r * 2.1, -r * 2.1, r * 2.1, r * 2.1), 0.0, r * 0.5)
			p.loft(base, [[ring(32, r * 1.95), r * 0.5], [ring(32, r * 2.0), r * 0.75], [ring(32, r * 1.55), r * 1.2], [ring(32, r * 1.25), r * 1.5]])
			var pet := []      # a lotus the shaft stands in
			for j in 7:
				var t := j / 6.0
				pet.append([fluted(r * lerpf(1.25, 1.75, sin(t * PI * 0.62)) * (1.0 if j < 6 else 0.98), 12, 0.13 * sin(PI * minf(t + 0.1, 1.0)), 0.0, 4, true), r * (1.5 + 1.1 * t)])
			p.loft(gold, pet)
			p.band(gold, fluted(r * 1.62, 12, 0.0, 0.0, 4), ring(48, r * 0.9), bh, true)
			var ch := clampf(h * 0.20, r * 3.0, r * 6.0)
			var s0 := ring(12, r, Vector2.ZERO, PI / 12)
			var s1 := ring(12, r * 0.74, Vector2.ZERO, PI / 12)
			var bands: Array = o.get("bands", [key])
			var nb := bands.size()
			for j in nb:
				var t0 := float(j) / nb
				var t1 := float(j + 1) / nb
				p.taper(str(bands[j]), scaled(s0, lerpf(1.0, 0.74, t0)), lerpf(bh, h - ch, t0), scaled(s0, lerpf(1.0, 0.74, t1)), lerpf(bh, h - ch, t1), {"top": false})
				if j > 0:
					p.loft(gold, [[ring(24, r * lerpf(1.02, 0.76, t0) * 1.02), lerpf(bh, h - ch, t0) - r * 0.16], [ring(24, r * lerpf(1.02, 0.76, t0) * 1.14), lerpf(bh, h - ch, t0)], [ring(24, r * lerpf(1.02, 0.76, t0) * 1.02), lerpf(bh, h - ch, t0) + r * 0.16]])
			p.loft(gold, [[ring(24, r * 0.76), h - ch - r * 0.3], [ring(24, r * 0.98), h - ch - r * 0.12], [ring(24, r * 0.98), h - ch], [ring(24, r * 0.70), h - ch + 0.01]])
			var tiers: int = o.get("tiers", 4)
			var sq := ring(8, r * 0.80 / cos(PI / 8), Vector2.ZERO, PI / 8)
			var last := sq
			for t in tiers:      # it opens: cells that face outward, tier on tier
				var g0 := lerpf(r * 0.80, cap, pow(float(t) / tiers, 1.3))
				var g1 := lerpf(r * 0.80, cap, pow(float(t + 1) / tiers, 1.3))
				var y := h - ch + ch * 0.86 * t / tiers
				var core := str(o.get("core", (o.get("cells", [key]) as Array).back()))      # (what they stand against: without it one looked in between two of them, and through the capital)
				p.prism(core, ring(8, g0 * 0.985 / cos(PI / 8), Vector2.ZERO, PI / 8), y - 0.002, y + ch * 0.86 / tiers, {"top": false})
				p.band(core, ring(8, g1 / cos(PI / 8), Vector2.ZERO, PI / 8), ring(8, g0 * 0.97 / cos(PI / 8), Vector2.ZERO, PI / 8), y + ch * 0.86 / tiers - 0.002, false)
				var cell := _cell_out(str((o.get("cells", [key]) as Array)[t % (o.get("cells", [key]) as Array).size()]), gold)
				for q in 8:
					var a := TAU * q / 8
					var w := 2.0 * g0 * tan(PI / 8)
					var k2 := 2 if t >= 1 else 1
					for z in k2 + t % 2:
						var x := (z + 0.5 - 0.5 * (t % 2)) * w / k2 - w * 0.5
						p.put_flat(cell, Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(cos(a), 0, sin(a)) * g0 + Vector3(0, y, 0)) * Transform3D(Basis.from_scale(Vector3(w / k2, ch * 0.86 / tiers, g1 - g0)), Vector3(clampf(x, -w * 0.5, w * 0.5), 0, 0)), self)
				last = ring(8, g1 / cos(PI / 8), Vector2.ZERO, PI / 8)
			p.prism(gold, last, h - ch * 0.14, h - ch * 0.09, {"bot": true})
			p.prism(str(o.get("abacus", key)), rect2(-cap * 1.04, -cap * 1.04, cap * 1.04, cap * 1.04), h - ch * 0.09, h, {"bot": true})
		"twist":
			p.prism(base, ring(8, r * 1.7, Vector2.ZERO, PI / 8), 0.0, r * 0.45)
			p.loft(base, [[ring(32, r * 1.45), r * 0.45], [ring(32, r * 1.55), r * 0.7], [ring(32, r * 1.45), r * 0.95], [ring(32, r * 1.12), r * 1.1], [ring(32, r * 1.18), r * 1.3], [ring(32, r * 1.0), r * 1.45]])
			var rows: Array = []
			var y0 := r * 1.45
			var y1 := h - cap * 0.95
			var nn := maxi(10, int((y1 - y0) / (r * 0.95)))
			for j in nn + 1:
				var t := float(j) / nn
				rows.append([fluted(r * lerpf(1.0, 0.90, t), o.get("ropes", 8), 0.20, t * (y1 - y0) / r * 0.42 * float(o.get("way", 1.0)), 5, true), lerpf(y0, y1, t)])
			p.loft(key, rows)
			_bell(p, gold, str(o.get("bell", key)), r * 0.92, cap, y1, h)
		"flute":
			p.prism(base, ring(8, r * 1.75, Vector2.ZERO, PI / 8), 0.0, r * 0.45)
			p.loft(base, [[ring(32, r * 1.5), r * 0.45], [ring(32, r * 1.6), r * 0.72], [ring(32, r * 1.4), r * 0.95], [ring(32, r * 1.1), r * 1.12], [ring(32, r * 1.18), r * 1.3], [ring(32, r * 1.03), r * 1.45]])
			p.loft(key, [[fluted(r, 16, 0.09), r * 1.45], [fluted(r * 0.98, 16, 0.09), h * 0.4], [fluted(r * 0.88, 16, 0.09), h - cap * 0.95]])
			_bell(p, gold, str(o.get("bell", key)), r * 0.88, cap, h - cap * 0.95, h)
		"andes":        # a square shaft with its corners stepped in, leaning in as it rises, a painted band where it changes stone
			var bands2: Array = o.get("bands", [key])
			var nb2 := bands2.size()
			p.prism(base, cruci(r * 1.32, r * 1.32, 2, r * 0.22), 0.0, r * 0.9)
			p.prism(gold, cruci(r * 1.16, r * 1.16, 2, r * 0.2), r * 0.9, r * 1.02)
			var y2 := r * 1.02
			var y3 := h - cap * 0.9
			for j in nb2:
				var t0 := float(j) / nb2
				var t1 := float(j + 1) / nb2
				var k0 := lerpf(1.0, 0.82, t0)
				var k1 := lerpf(1.0, 0.82, t1)
				p.taper(str(bands2[j]), scaled(cruci(r, r, 2, r * 0.2), k0), lerpf(y2, y3, t0), scaled(cruci(r, r, 2, r * 0.2), k1), lerpf(y2, y3, t1), {"top": false})
			for j in 4:      # the stepped head
				var g := lerpf(r * 0.9, cap, (j + 1) / 4.0)
				p.prism(gold if j % 2 == 0 else str(o.get("bell", key)), cruci(g, g, 2, g * 0.18), y3 + (h - y3) * j / 4.0, y3 + (h - y3) * (j + 1) / 4.0, {"bot": true})
		"drum":
			p.prism(base, rect2(-r * 1.5, -r * 1.5, r * 1.5, r * 1.5), 0.0, r * 0.7, {"top": true})
			p.loft(key, [[ring(20, r * 1.28), r * 0.7], [ring(20, r * 1.28), r * 0.95], [ring(20, r), r * 1.15], [ring(20, r * 0.94), h - cap * 1.1]])
			p.loft(str(o.get("bell", key)), [[ring(20, r * 0.94), h - cap * 1.1], [ring(20, r * 1.12), h - cap * 1.02], [ring(20, r * 1.12), h - cap * 0.92], [ring(20, r * 0.98), h - cap * 0.85]])
			p.taper(str(o.get("bell", key)), ring(8, r * 1.02, Vector2.ZERO, PI / 8), h - cap * 0.85, ring(8, cap * 1.08, Vector2.ZERO, PI / 8), h - cap * 0.22, {"top": false})
			p.prism(str(o.get("bell", key)), rect2(-cap, -cap, cap, cap), h - cap * 0.22, h, {"bot": true})
	p.sol_cyl(Vector3.ZERO, r * 1.25, minf(h, 5.0))
	return nm


## a stone round the origin: rows of points as `sheet` takes them, each closed upon itself. The picture is laid on every facet for itself, so that it is stretched nowhere, and the light still
## goes round the whole of it
func rock(key: String, rows: Array) -> void:
	var m: int = (rows[0] as PackedVector3Array).size() - 1
	var out: Array = []
	for r in rows.size():
		var up: PackedVector3Array = rows[mini(r + 1, rows.size() - 1)]
		var dn: PackedVector3Array = rows[maxi(r - 1, 0)]
		var row: PackedVector3Array = rows[r]
		var l := PackedVector3Array()
		for c in m + 1:
			var n := (row[(c + 1) % m] - row[(c - 1 + m) % m]).cross(up[c % m] - dn[c % m])
			if n.dot(row[c % m]) < 0.0:
				n = -n
			l.append(n.normalized() if n.length_squared() > 1e-10 else row[c % m].normalized())
		out.append(l)
	var b := buf(key)
	for r in rows.size() - 1:
		for c in m:
			var pts := PackedVector3Array()
			var ns := PackedVector3Array()
			var mid := Vector3.ZERO
			for e: Vector2i in [Vector2i(r, c), Vector2i(r, c + 1), Vector2i(r + 1, c + 1), Vector2i(r + 1, c)]:
				var p: Vector3 = (rows[e.x] as PackedVector3Array)[e.y]
				if pts.is_empty() or p.distance_to(pts[-1]) > 1e-4 and p.distance_to(pts[0]) > 1e-4:
					pts.append(p)
					ns.append((out[e.x] as PackedVector3Array)[e.y])
					mid += ns[-1]
			if pts.size() < 3:
				continue
			var base := b.v.size()
			face(key, pts, mid.normalized())
			for j in b.v.size() - base:
				b.n[base + j] = (xf.basis * ns[j]).normalized()


## a bell of leaves from a round shaft (r at y0) to a square head (half `cap` at y1)
static func _bell(p: Cd, gold: String, key: String, r: float, cap: float, y0: float, y1: float) -> void:
	var H := y1 - y0
	p.loft(gold, [[ring(32, r * 1.02), y0 - r * 0.22], [ring(32, r * 1.2), y0 - r * 0.1], [ring(32, r * 1.02), y0 + r * 0.02]])
	var rows: Array = []
	for j in 9:
		var t := j / 8.0
		rows.append([fluted(lerpf(r, cap * 0.98, pow(t, 2.2)), 8, 0.16 * sin(PI * minf(1.0, t * 1.1)), 0.0, 5, true), y0 + H * 0.78 * t])
	p.loft(key, rows)
	p.prism(gold, rect2(-cap * 0.96, -cap * 0.96, cap * 0.96, cap * 0.96), y0 + H * 0.76, y0 + H * 0.82, {"bot": true})
	p.prism(key, rect2(-cap, -cap, cap, cap), y0 + H * 0.82, y1, {"bot": true})


## a cell that faces outward: a capital's
func _cell_out(key: String, edge: String) -> String:
	return _cell(key, edge)


## a part of `from`'s drawn INTO this kit (a part cannot hold parts: what a capital is made of is drawn out in it)
func put_flat(nm: String, t: Transform3D, from: Cd) -> void:
	var src: Cd = from.parts[nm]
	var nb := t.basis.inverse().transposed()
	var mir := t.basis.determinant() < 0.0
	for key: String in src.bufs:
		var s: Buf = src.bufs[key]
		var d := buf(key)
		var base := d.v.size()
		for j in s.v.size():
			d.v.append(xf * (t * s.v[j]))
			d.n.append((xf.basis * (nb * s.n[j])).normalized())
			var tt := (xf.basis * (t.basis * Vector3(s.t[j * 4], s.t[j * 4 + 1], s.t[j * 4 + 2]))).normalized()
			d.t.append_array(PackedFloat32Array([tt.x, tt.y, tt.z, s.t[j * 4 + 3]]))
			d.u.append(s.u[j] * absf(t.basis.determinant()) ** 0.3333)
		for j in range(0, s.i.size(), 3):
			d.i.append(base + s.i[j])
			d.i.append(base + s.i[j + 2 if mir else j + 1])
			d.i.append(base + s.i[j + 1 if mir else j + 2])


## the same for all that was laid in this part with put, crest, honey …: to be called at its end, with nothing pushed
func settle() -> void:
	for nm: String in puts:
		for t: Transform3D in puts[nm]:
			put_flat(nm, t, self)
	puts.clear()
	parts.clear()


# ------------------------------------------------------------------ edges of roofs, rails
## a crest of merlons along a level path: step (the stepped one of the Andes and of Persia alike), leaf, wave
func crest(key: String, path: PackedVector2Array, y: float, w: float, h: float, o := {}) -> void:
	var kind: String = o.get("kind", "step")
	var t: float = o.get("t", 0.3)
	var nm := "crest_%s_%s_%d_%d_%d" % [kind, key, int(w * 100), int(h * 100), int(t * 100)]
	if not has_part(nm):
		var p := piece(nm, o.get("far", 0.0))
		var l := PackedVector2Array()
		match kind:
			"step":
				for j in 4:
					l.append(Vector2(-0.46 + 0.115 * j, 0.25 * j))
					l.append(Vector2(-0.46 + 0.115 * j, 0.25 * (j + 1)))
				for j in range(3, -1, -1):
					l.append(Vector2(0.46 - 0.115 * j, 0.25 * (j + 1)))
					l.append(Vector2(0.46 - 0.115 * j, 0.25 * j))
			"leaf":
				l = outline("ogee", 0.86, 1.0, 7)
			_:
				l = outline("round", 0.9, 1.0, 6)
		for j in l.size():
			l[j] = Vector2(l[j].x * w, l[j].y * h)
		p.plate(key, l, t * 0.5)
		p.plate(key, l, -t * 0.5, {"back": true})
		p.rule(key, up3(l, t * 0.5), up3(l, -t * 0.5), 1.0, false, 0.75)
	var closed: bool = o.get("closed", false)
	for j in (path.size() if closed else path.size() - 1):
		var a := path[j]
		var b := path[(j + 1) % path.size()]
		var L := a.distance_to(b)
		var n := maxi(1, roundi(L / w))
		var d := (b - a) / L
		for q in n:
			var c := a + d * L * (q + 0.5) / n
			put(nm, Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), Vector3(c.x, y, c.y)) * Transform3D(Basis.from_scale(Vector3(L / n / w, 1, 1)), Vector3.ZERO))


## a parapet of pierced panels between posts, along a path in three dimensions. It is solid to whoever leans on it
func parapet(key: String, jali: String, pts: PackedVector3Array, h := 1.05, o := {}) -> void:
	var post := "post_%s_%d" % [key, int(h * 100)]
	if not has_part(post):
		var p := piece(post)
		# (a flat stone cap and a low pyramid of metal on it. It was a bulb, and a gilt bulb on a post is an egg in an eggcup)
		p.bx(key, -0.09, 0, -0.09, 0.09, h + 0.04, 0.09, 0.012, "b")
		p.bx(key, -0.112, h + 0.036, -0.112, 0.112, h + 0.066, 0.112, 0.008)
		p.taper(str(o.get("gold", key)), rect2(-0.082, -0.082, 0.082, 0.082), h + 0.066, rect2(-0.010, -0.010, 0.010, 0.010), h + 0.118, {})
	for j in pts.size() - 1:
		var a := pts[j]
		var b := pts[j + 1]
		var L := Vector2(b.x - a.x, b.z - a.z).length()
		var n := maxi(1, roundi(L / float(o.get("bay", 2.0))))
		var yaw := atan2(-(b.z - a.z), b.x - a.x)
		for q in n + (1 if j == pts.size() - 2 and not o.get("ring", false) else 0):
			put(post, Transform3D(Basis(Vector3.UP, yaw), a.lerp(b, float(q) / n)))
		for q in n:
			var p0 := a.lerp(b, float(q) / n)
			var p1 := a.lerp(b, float(q + 1) / n)
			var d := (p1 - p0).normalized()
			var side := Vector3(d.z, 0, -d.x).normalized()
			p0 += d * 0.09
			p1 -= d * 0.09
			var U := Vector3.UP
			quad(jali, p0 + U * 0.10, p1 + U * 0.10, p1 + U * (h - 0.12), p0 + U * (h - 0.12), side)
			for r: Array in [[0.0, 0.10, 0.07], [h - 0.12, h, 0.085]]:
				var hw: float = r[2]
				var c := [p0 + side * hw, p0 - side * hw, p1 - side * hw, p1 + side * hw]
				quad(key, c[0] + U * r[1], c[1] + U * r[1], c[2] + U * r[1], c[3] + U * r[1], Vector3.UP)
				quad(key, c[0] + U * r[0], c[1] + U * r[0], c[2] + U * r[0], c[3] + U * r[0], Vector3.DOWN)
				quad(key, c[0] + U * r[0], c[3] + U * r[0], c[3] + U * r[1], c[0] + U * r[1], side)
				quad(key, c[1] + U * r[0], c[2] + U * r[0], c[2] + U * r[1], c[1] + U * r[1], -side)
			if o.get("solid", true):
				var hh := maxf(h, 1.1)
				sol_hull(PackedVector3Array([p0 + side * 0.09, p0 - side * 0.09, p1 + side * 0.09, p1 - side * 0.09, p0 + side * 0.09 + U * hh, p0 - side * 0.09 + U * hh, p1 + side * 0.09 + U * hh, p1 - side * 0.09 + U * hh]))


# ------------------------------------------------------------------ the Song
const Song := preload("res://citadel/cd_song.gd")


const SHEET := Vector2(3960.0, 2664.0)      # (tools/make_song.py)
const ROW := 133.2
const VINE := 4.05      # the scroll behind the letters comes round once in so many heights of the band (shaders/cd_ink.gdshaderinc)
static var _sheets := {}


## where on the sheet a stretch of a band begins, so that the scroll behind it runs on from the stretch before it. x: its place there, run: how far along the band it begins (in the band's
## heights). A line may stand any whole number of sheets to the left; a stretch without letters stands anywhere far to the right
static func sheet_from(x: float, letters: bool, run: float) -> float:
	var K := SHEET.x / ROW
	var want := fposmod(run, VINE)
	if not letters:
		return 64.0 + fposmod(want - 64.0 * K, VINE) / K
	var key := Vector2i(roundi(x * 2.0), roundi(want * 120.0))
	if not _sheets.has(key):
		var best := 8
		var least := VINE
		for n in range(8, 210):
			var d := absf(fposmod((x - n) * K - want + VINE * 0.5, VINE) - VINE * 0.5)
			if d < least:
				least = d
				best = n
			if d < 0.012:
				break
		_sheets[key] = best
	return x - float(_sheets[key])


## how long a line of the Song is, written h high
static func song_long(id: String, h: float) -> float:
	return float(Song.cut(id)["long"]) * h


## a line of the Song in the wall's frame from x, its foot at y, h high (key: a cd_ink material: its picture is the letters' sheet)
## (id "": the band's bare ground, `len` long. It lies beyond the sheet's edge, where the sheet is black: the same stuff in the same light)
func song(key: String, id: String, x: float, y: float, h: float, z := 0.0, len := -1.0) -> float:
	var c: Dictionary = Song.cut(id) if id != "" else {"x": 1.02, "w": len / h * ROW / SHEET.x, "y": 0.0, "h": ROW / SHEET.y, "long": 1.0}
	var L := float(c["long"]) * h if len < 0.0 else len
	var from := sheet_from(c["x"], id != "", x / h)
	var bf := buf(key)
	var base := bf.v.size()
	var N := (xf.basis * Vector3.BACK).normalized()
	var T := (xf.basis * Vector3.RIGHT).normalized()
	for q: Array in [[x, y, 0, 1], [x + L, y, 1, 1], [x + L, y + h, 1, 0], [x, y + h, 0, 0]]:
		bf.v.append(xf * Vector3(q[0], q[1], z))
		bf.n.append(N)
		bf.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
		bf.u.append(Vector2(from + float(c["w"]) * float(q[2]), float(c["y"]) + float(c["h"]) * float(q[3])))
	var cw := (bf.v[base + 1] - bf.v[base]).cross(bf.v[base + 2] - bf.v[base]).dot(N) < 0.0
	bf.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3] if cw else [base, base + 2, base + 1, base, base + 3, base + 2]))
	return L


## a turned piece whose stuff has a figure `per` metres wide: it is stretched by the little it takes for the figure to close on itself
func lathe_fit(key: String, prof: PackedVector2Array, seg: int, per: float) -> void:
	var bf := buf(key)
	var from := bf.v.size()
	lathe(key, prof, seg)
	var r := 0.0
	for p in prof:
		r = maxf(r, p.x)
	var f := roundf(TAU * r / per) * per / (TAU * r)
	for j in range(from, bf.u.size()):
		bf.u[j] = Vector2(bf.u[j].x * f, bf.u[j].y)


## a part of a picture on a face of four corners: a, b its foot from left to right as one sees it, c, d its head from right to left; uv: which part
func piece_of(key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, uv: Rect2) -> void:
	var bf := buf(key)
	var base := bf.v.size()
	var N := (xf.basis * (b - a).cross(d - a)).normalized()
	var T := (xf.basis * (b - a)).normalized()
	var P := [a, b, c, d]
	var U := [Vector2(uv.position.x, uv.end.y), uv.end, Vector2(uv.end.x, uv.position.y), uv.position]
	for j in 4:
		bf.v.append(xf * (P[j] as Vector3))
		bf.n.append(N)
		bf.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
		bf.u.append(U[j])
	var cw := (bf.v[base + 1] - bf.v[base]).cross(bf.v[base + 2] - bf.v[base]).dot(N) < 0.0
	bf.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3] if cw else [base, base + 2, base + 1, base, base + 3, base + 2]))


## a frieze of lines, one after the other and again, a gilt wheel between them, over L metres from x
func frieze(key: String, ids: Array, x: float, L: float, y: float, h: float, z := 0.0, o := {}) -> void:
	var wheel := wheel_part(str(o.get("gold", "gilt")), 8) if str(o.get("mark", "wheel")) == "wheel" else _star_part(str(o.get("gold", "gilt")))      # (the wheel is the house's own sign: at its gates and thrones)
	var w := h * 0.92
	var one := 0.0
	for id: String in ids:
		one += song_long(id, h) + w
	var times := maxi(1, floori((L - w) / one))
	var n := times * ids.size()
	if one * times + w > L:      # (too long for the wall: the first line alone, or as much as goes)
		n = 0
		var got := w
		for id: String in ids:
			if got + song_long(id, h) + w > L:
				break
			got += song_long(id, h) + w
			n += 1
	var used := w
	for j in n:
		used += song_long(ids[j % ids.size()], h) + w
	var slack := (L - used) / maxi(1, n + 1)
	var gold := str(o.get("gold", "gilt"))
	for yy: float in [y - 0.025, y + h]:
		bx(gold, x, yy, z - 0.01, x + L, yy + 0.025, z + 0.022, 0.0, "n")
	var s := x
	for j in n + 1:
		song(key, "", s, y, h, z, w + slack)
		put(wheel, Transform3D(Basis.from_scale(Vector3(h * 0.36, h * 0.36, h * 0.36)), Vector3(s + (w + slack) * 0.5, y + h * 0.5, z)))
		s += w + slack
		if j < n:
			s += song(key, ids[j % ids.size()], s, y, h, z)


## a star of eight points, two squares laid over one another, a unit in radius, facing +z
func _star_part(key: String) -> String:
	var nm := "mark_star_" + key
	if has_part(nm):
		return nm
	var p := piece(nm)
	for q: Array in [[0.62, 0.0, 0.10], [0.34, 0.10, 0.16]]:
		var l := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0
			l.append(Vector2(cos(a), sin(a)) * float(q[0]) * (1.0 if i % 2 == 0 else 0.7654))
		p.plate(key, l, float(q[2]))
		for i in 16:
			var u := l[i]
			var v := l[(i + 1) % 16]
			var m := (u + v).normalized()
			p.quad(key, Vector3(u.x, u.y, q[1]), Vector3(v.x, v.y, q[1]), Vector3(v.x, v.y, q[2]), Vector3(u.x, u.y, q[2]), Vector3(m.x, m.y, 0))
	return nm


## an eight-spoked wheel, a unit in radius, facing +z
func wheel_part(key: String, spokes := 8, thick := 0.16) -> String:
	var nm := "wheel_%s_%d" % [key, spokes]
	if has_part(nm):
		return nm
	var p := piece(nm)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe(key, PackedVector2Array([Vector2(0.84, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, thick), Vector2(1.0, thick), Vector2(0.84, thick), Vector2(0.84, thick), Vector2(0.84, 0.0)]), 32)
	p.lathe(key, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.26, 0.0), Vector2(0.26, 0.0), Vector2(0.24, thick * 1.1), Vector2(0.0, thick * 1.7)]), 20)
	p.pop()
	for j in spokes:
		p.push(Transform3D(Basis(Vector3.BACK, TAU * j / spokes), Vector3.ZERO))
		p.taper(key, rect2(-0.045, 0.0, 0.045, thick * 0.8), 0.2, rect2(-0.03, 0.0, 0.03, thick * 0.8), 0.86, {"top": false})
		p.ball(key, Vector3(0, 0.56, thick * 0.45), 0.075, 10)
		p.pop()
	return nm


# ------------------------------------------------------------------ cloth
## a silk ceiling drawn up to a point or a ring: an outline at y, its middle at y + h, sagging between by `sag`; keys in turn, a gore a side
## and `split` gores to it
func tent(keys: Array, poly: PackedVector2Array, y: float, c: Vector2, h: float, sag: float, split := 2, r_in := 0.0) -> void:
	var g := 0
	for j in poly.size():
		var a := poly[j]
		var b := poly[(j + 1) % poly.size()]
		for q in split:
			var p0 := a.lerp(b, float(q) / split)
			var p1 := a.lerp(b, float(q + 1) / split)
			var rows: Array = []
			for i in 9:
				var t := i / 8.0
				var row := PackedVector3Array()
				for u in 5:
					var w := u / 4.0
					var e := p0.lerp(p1, w)
					var top := c + (e - c).normalized() * r_in
					var p := e.lerp(top, t)
					var yy := y + h * t - sag * sin(PI * t) - sag * 0.35 * sin(PI * w) * (1.0 - t)
					row.append(Vector3(p.x, yy, p.y))
				rows.append(row)
			var sg := 1.0
			var r0: PackedVector3Array = rows[0]
			var r1: PackedVector3Array = rows[1]
			if (r0[4] - r0[0]).cross(r1[0] - r0[0]).y > 0.0:
				sg = -1.0
			sheet(str(keys[g % keys.size()]), rows, false, sg, true)
			g += 1


## the Song along a line of any kind: at(s) -> [the point on the letters' foot, the way up from it], s metres along; n the side it is read from. From s0, line
## after line, `gap` of bare ground between; returns where it ended
func song_along(key: String, ids: Array, h: float, at: Callable, n: Callable, s0 := 0.0, gap := 0.6, step := 0.12, open := 0.0) -> float:      # (open: so many metres in the middle of every gap are left out: a doorway)
	var s := s0
	var bf := buf(key)
	for j in ids.size() * 2:
		var c: Dictionary = Song.cut(ids[j / 2]) if j % 2 == 0 else {"x": 1.02, "w": gap / h * ROW / SHEET.x, "y": 0.0, "h": ROW / SHEET.y, "long": gap / h}
		var L := float(c["long"]) * h
		var from := sheet_from(c["x"], j % 2 == 0, s / h)
		var m := maxi(1, ceili(L / step))
		for i in m + 1:
			var q: Array = at.call(s + L * i / m)
			var N: Vector3 = (xf.basis * (n.call(s + L * i / m) as Vector3)).normalized()
			var up: Vector3 = q[1]
			var T := (xf.basis * up).normalized().cross(N)
			var b := bf.v.size()
			for e in 2:
				bf.v.append(xf * ((q[0] as Vector3) + up.normalized() * h * e))
				bf.n.append(N)
				bf.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
				bf.u.append(Vector2(from + float(c["w"]) * i / m, float(c["y"]) + float(c["h"]) * (1.0 - e)))
			if i > 0 and (open <= 0.0 or j % 2 == 0 or absf(L * (i - 0.5) / m - L * 0.5) > open * 0.5):
				var cw := (bf.v[b] - bf.v[b - 2]).cross(bf.v[b + 1] - bf.v[b - 2]).dot(N) < 0.0
				bf.i.append_array(PackedInt32Array([b - 2, b, b + 1, b - 2, b + 1, b - 1] if cw else [b - 2, b + 1, b, b - 2, b - 1, b + 1]))
		s += L
	return s


## a dome seen from under it whose gores turn as they rise: keys by turns, n gores, `turn` how far they go round (radians); r, its rise h, from height y; a rib of
## `rib` between them
func whirl(keys: Array, c: Vector2, r: float, h: float, y: float, n: int, turn: float, rib := "gilt", o := {}) -> void:
	var rows: int = o.get("rows", 18)
	var sub: int = o.get("sub", 3)
	var r_end: float = o.get("eye", 0.0)
	var at := func(t: float, a: float) -> Vector3:
		var q := lerpf(0.0, PI * 0.5, t)
		var R := maxf(r_end, r * cos(q))
		var b := a + turn * pow(t, 0.8)
		return Vector3(c.x + cos(b) * R, y + h * sin(q), c.y + sin(b) * R)
	for g in n:
		var a0 := TAU * g / n
		var sheet_rows: Array = []
		for j in rows + 1:
			var row := PackedVector3Array()
			for i in sub + 1:
				row.append(at.call(float(j) / rows * 0.985, a0 + TAU / n * i / sub))
			sheet_rows.append(row)
		var probe_ := sheet_rows[1] as PackedVector3Array
		var nn := ((sheet_rows[0] as PackedVector3Array)[1] - (sheet_rows[0] as PackedVector3Array)[0]).cross(probe_[0] - (sheet_rows[0] as PackedVector3Array)[0])
		var inward := Vector3(c.x, y, c.y) - (sheet_rows[0] as PackedVector3Array)[0]
		sheet(str(keys[g % keys.size()]), sheet_rows, false, 1.0 if nn.dot(inward) > 0.0 else -1.0)
		if rib != "":
			var line := PackedVector3Array()
			for j in rows + 1:
				line.append((at.call(float(j) / rows * 0.985, a0) as Vector3).move_toward(Vector3(c.x, y, c.y), 0.012))
			tube(rib, line, float(o.get("rw", 0.03)), 6)


## the part of a band between two rings (corner for corner alike) that lies on `floor_`, in m sectors: [polygon...]
static func clip_band(a: PackedVector2Array, b: PackedVector2Array, floor_: PackedVector2Array, m := 16) -> Array:
	var out: Array = []
	var n := a.size()
	var e := n / m
	for q in m:
		var p := PackedVector2Array()
		for j in e + 1:
			p.append(a[(q * e + j) % n])
		for j in range(e, -1, -1):
			p.append(b[(q * e + j) % n])
		for part: PackedVector2Array in Geometry2D.intersect_polygons(p, floor_):
			if part.size() > 2 and absf(area2(part)) > 1e-4:
				out.append(part)
	return out


## an arch's stones, in the wall's frame: along `line` (an outline, from its left foot over the crown), from the height y0 up, `wide` broad, proud of the wall by z;
## each `step` long, the keys turn about. through: how deep the arch goes: its underside, and its stones on the other face, are laid with them
func voussoirs(keys: Array, line: PackedVector2Array, wide: float, y0: float, z: float, step: float, through := 0.0, gold := "gilt") -> void:
	var out := grow(line, wide, false)
	var run := 0.0
	var total := 0.0
	for j in line.size() - 1:
		if minf(line[j].y, line[j + 1].y) >= y0 - 1e-4:
			total += line[j].distance_to(line[j + 1])
	var n := maxi(3, roundi(total / step))
	n += 1 - n % 2
	var each := total / n
	for j in line.size() - 1:
		if minf(line[j].y, line[j + 1].y) < y0 - 1e-4:
			if maxf(line[j].y, line[j + 1].y) <= y0 + 1e-4:
				continue
		var L := line[j].distance_to(line[j + 1])
		if L < 1e-6:
			continue
		var at := 0.0
		while at < L - 1e-6:
			var i := int((run + at) / each + 1e-6)
			var end := minf(L, each * (i + 1) - run)
			if end <= at + 1e-6:
				end = L
			var a0 := line[j].lerp(line[j + 1], at / L)
			var a1 := line[j].lerp(line[j + 1], end / L)
			var b0 := out[j].lerp(out[j + 1], at / L)
			var b1 := out[j].lerp(out[j + 1], end / L)
			var key := str(keys[i % keys.size()])
			quad(key, Vector3(a0.x, a0.y, z), Vector3(a1.x, a1.y, z), Vector3(b1.x, b1.y, z), Vector3(b0.x, b0.y, z), Vector3(0, 0, 1))
			var t := (a1 - a0).normalized()
			var inn := Vector3(t.y, -t.x, 0.0)
			quad(key, Vector3(b0.x, b0.y, 0.0), Vector3(b1.x, b1.y, 0.0), Vector3(b1.x, b1.y, z), Vector3(b0.x, b0.y, z), -inn)
			var back := -through - z if through > 0.0 else 0.0
			quad(key, Vector3(a0.x, a0.y, z), Vector3(a1.x, a1.y, z), Vector3(a1.x, a1.y, back), Vector3(a0.x, a0.y, back), inn)
			if through > 0.0:
				quad(key, Vector3(a0.x, a0.y, back), Vector3(a1.x, a1.y, back), Vector3(b1.x, b1.y, back), Vector3(b0.x, b0.y, back), Vector3(0, 0, -1))
				quad(key, Vector3(b0.x, b0.y, -through), Vector3(b1.x, b1.y, -through), Vector3(b1.x, b1.y, back), Vector3(b0.x, b0.y, back), -inn)
			at = end
		run += L
	if gold != "":
		push(Transform3D(Basis.IDENTITY, Vector3(0, 0, z)))
		var from := PackedVector2Array()
		var far_ := PackedVector2Array()
		for j in line.size():
			if line[j].y >= y0 - 1e-3:
				from.append(line[j])
				far_.append(out[j])
		mould(gold, grow(from, 0.05, false), prof_rope(0.09, 0.05), false)
		mould(gold, far_, prof_rope(0.09, 0.05), false)
		pop()


# ------------------------------------------------------------------ one light box a mesh
## A MESH TAKES ITS BOUNCED LIGHT FROM TWO BOXES AND NO MORE (the engine, 4.7.2), and all that a zone has of one stuff is one mesh. So where a zone has three
## boxes a third of its walls had none, with an edge ruled across the floor. Such a zone is therefore cut where its boxes meet, and each piece is a mesh of its
## own (it is also culled on its own). The cut is the zone's `cut`, from `parting`: [axis, where, what lies below, what lies above], or a box's number.
var weather := false      # (what is in it stands in the open, whatever its zone is: cd_zone.gd `outside`)


func build(parent: Node3D, mats: Object, body: CollisionObject3D, layers := 1, folded := []) -> Dictionary:
	var sp: Variant = parent.get("spec")
	mats.set("outside", weather or sp is Dictionary and ((sp as Dictionary).is_empty() or bool((sp as Dictionary).get("out", false))))      # (where it rains: cd_mats.gd `weathered`)
	var from := parent.get_child_count()
	var lean := KFxSwitch.on("cd_lod")
	var herds := _in_herds() if lean else []
	var prev_coarse := coarse_from
	coarse_from = FINE if lean else 0
	var t0 := Time.get_ticks_msec()
	var st := _build_cut(parent, mats, body, layers, folded)
	coarse_from = prev_coarse
	if lean:
		spent[1] += Time.get_ticks_msec() - t0
	mats.set("outside", false)
	for nm: String in herds:
		part_far.erase(nm)
	if lean:
		_simpler(parent, from, herds)
	return st


## SEEN FROM AFAR A THING IS DRAWN MORE SIMPLY. The kit makes everything as fine as a hand's breadth from the eye wants it, and the engine can only simplify a mesh that brings its
## simpler versions along, and only by how far off the GROUP stands: of the gilt wheels on the houses' fronts (1,416 triangles each) 686 were one group as wide as the citadel, a
## million triangles in every view and in every ring of the sun's shadow. So a part of FINE triangles or more brings simpler versions of itself, and one that comes to MANY in a
## zone stands in groups of a few houses each. The engine takes a simpler one only where nobody can tell (a pixel). `--fx-off=cd_lod`
const FINE := 240
const MANY := 20000
const WIDE := 36.0
static var spent := [0, 0]      # (meshes made simpler, milliseconds it took: citadel.gd says so)
static var _simple := {}


func _in_herds() -> Array:
	var out := []
	for nm: String in puts:
		if float(part_far.get(nm, 0.0)) <= 0.0 and (puts[nm] as Array).size() > 3:
			var t: int = parts[nm].tris()      # (a part may be the Sanctum's, of its kit and not of this)
			if t >= FINE and t * (puts[nm] as Array).size() >= MANY:
				part_far[nm] = WIDE * 2.0      # (sn_kit.gd `herd`: groups half as wide as that)
				out.append(nm)
	return out


static func _simpler(parent: Node3D, from: int, herds: Array) -> void:
	# Part LODs are now generated on CPU arrays inside sn_kit.gd:_mesh() via coarse_from = FINE
	# before any ArrayMesh is uploaded to Vulkan — avoiding synchronous ImporterMesh.from_mesh()
	# GPU readbacks across the separate render thread (which caused VK_ERROR_DEVICE_LOST on load).
	var own := herds.map(func(nm: String) -> String: return ("P_" + nm).validate_node_name())
	var seen := {}
	for i in range(from, parent.get_child_count()):
		var c := parent.get_child(i)
		var mm: MultiMesh = (c as MultiMeshInstance3D).multimesh if c is MultiMeshInstance3D else null
		if mm == null or not (mm.mesh is ArrayMesh):
			continue
		if own.any(func(q: String) -> bool: return str(c.name) == q or str(c.name).begins_with(q + "_h") or str(c.name).begins_with(q + "_lit") or str(c.name).begins_with(q + "_r")):
			(c as GeometryInstance3D).visibility_range_end = 0.0      # (in groups, but seen from as far as ever)
		var am := mm.mesh as ArrayMesh
		if not seen.has(am):
			seen[am] = true
			var t := 0
			for s in am.get_surface_count():
				t += am.surface_get_array_index_len(s) / 3
			if t >= FINE:
				spent[0] += 1


func _build_cut(parent: Node3D, mats: Object, body: CollisionObject3D, layers: int, folded: Array) -> Dictionary:
	var tree: Variant = parent.get("cut")
	if not tree is Array:
		return super.build(parent, mats, body, layers, folded)
	var was := [bufs, puts, cols]
	var by := {}
	for key: String in bufs:
		_part(tree, bufs[key], key, by)
	for nm: String in puts:
		for x: Transform3D in puts[nm]:
			var room: Array = by.get_or_add(side_of(tree, x.origin), [{}, {}])
			((room[1] as Dictionary).get_or_add(nm, []) as Array).append(x)
	var st := {}
	var where := {}
	var ids: Array = by.keys()
	ids.sort()
	for j: int in ids:
		bufs = by[j][0]
		puts = by[j][1]
		var from := parent.get_child_count()
		var s: Dictionary = super.build(parent, mats, body, layers, folded)
		cols = []
		for q: String in s:
			st[q] = int(st.get(q, 0)) + int(s[q])
		var w: Dictionary = parent.get_meta("where")
		for nm: String in w:
			where[nm] = (where.get(nm, PackedVector3Array()) as PackedVector3Array) + (w[nm] as PackedVector3Array)
		for i in range(from, parent.get_child_count()):
			var c := parent.get_child(i)
			c.name = str(c.name).trim_prefix("@").get_slice("@", 0) + "_r%d" % j
	parent.set_meta("where", where)
	bufs = was[0]
	puts = was[1]
	cols = was[2]
	return st


## how to cut a place so that each piece has one of the boxes to itself: always along the plane where they overlap least
static func parting(boxes: Array, ids := []) -> Variant:
	if ids.is_empty():
		ids = range(boxes.size())
	if ids.size() == 1:
		return ids[0]
	var best := []
	var least := INF
	for ax in 3:
		var o := ids.duplicate()
		o.sort_custom(func(a: int, b: int) -> bool: return (boxes[a] as AABB).get_center()[ax] < (boxes[b] as AABB).get_center()[ax])
		for j in range(1, o.size()):
			var lo := -INF
			var hi := INF
			for i in o.size():
				if i < j:
					lo = maxf(lo, (boxes[o[i]] as AABB).end[ax])
				else:
					hi = minf(hi, (boxes[o[i]] as AABB).position[ax])
			if lo - hi < least:
				least = lo - hi
				best = [ax, (lo + hi) * 0.5, o.slice(0, j), o.slice(j)]
	return [best[0], best[1], parting(boxes, best[2]), parting(boxes, best[3])]


static func side_of(tree: Variant, p: Vector3) -> int:
	while tree is Array:
		tree = tree[2] if p[int(tree[0])] < float(tree[1]) else tree[3]
	return int(tree) if tree != null else 0


static func _part(tree: Variant, b: Buf, key: String, by: Dictionary) -> void:
	if b.i.is_empty():
		return
	if not tree is Array:
		var room: Array = by.get_or_add(int(tree), [{}, {}])
		(room[0] as Dictionary)[key] = b
		return
	var two := cut_at(b, tree[0], tree[1])
	_part(tree[2], two[0], key, by)
	_part(tree[3], two[1], key, by)


## the triangles of b below and above a level on one axis; those that cross it are cut in two there
static func cut_at(b: Buf, ax: int, at: float) -> Array:
	const E := 0.002
	var lo := INF
	var hi := -INF
	for p in b.v:
		lo = minf(lo, p[ax])
		hi = maxf(hi, p[ax])
	if hi <= at + E:
		return [b, Buf.new()]
	if lo >= at - E:
		return [Buf.new(), b]
	var two := [Buf.new(), Buf.new()]
	var v := b.v
	var ix := b.i
	for s in 2:
		var to: Buf = two[s]
		var m := PackedInt32Array()
		m.resize(v.size())
		m.fill(-1)
		var sg := 1.0 if s == 0 else -1.0
		for q in range(0, ix.size(), 3):
			var a0 := ix[q]
			var a1 := ix[q + 1]
			var a2 := ix[q + 2]
			var d0 := (v[a0][ax] - at) * sg
			var d1 := (v[a1][ax] - at) * sg
			var d2 := (v[a2][ax] - at) * sg
			var least := minf(d0, minf(d1, d2))
			if maxf(d0, maxf(d1, d2)) <= E:
				if s == 1 and least >= -E:      # (one that lies in the plane itself went below)
					continue
				if m[a0] < 0:
					m[a0] = _same(to, b, a0)
				if m[a1] < 0:
					m[a1] = _same(to, b, a1)
				if m[a2] < 0:
					m[a2] = _same(to, b, a2)
				to.i.append(m[a0])
				to.i.append(m[a1])
				to.i.append(m[a2])
				continue
			if least >= -E:
				continue
			var idx := [a0, a1, a2]
			var ds := [d0, d1, d2]
			var poly := PackedInt32Array()
			for e in 3:
				var a: int = idx[e]
				var c: int = idx[(e + 1) % 3]
				var da: float = ds[e]
				var dc: float = ds[(e + 1) % 3]
				if da <= 0.0:
					if m[a] < 0:
						m[a] = _same(to, b, a)
					poly.append(m[a])
				if (da < 0.0 and dc > 0.0) or (da > 0.0 and dc < 0.0):
					poly.append(_between(to, b, a, c, ax, at))
			for j in range(1, poly.size() - 1):
				to.i.append(poly[0])
				to.i.append(poly[j])
				to.i.append(poly[j + 1])
	return two


static func _same(to: Buf, b: Buf, a: int) -> int:
	to.v.append(b.v[a])
	to.n.append(b.n[a])
	to.u.append(b.u[a])
	for j in 4:
		to.t.append(b.t[a * 4 + j])
	return to.v.size() - 1


static func _between(to: Buf, b: Buf, a: int, c: int, ax: int, at: float) -> int:
	if b.v[c] < b.v[a]:      # (the same way round for both triangles on an edge, so that they meet to the last bit)
		var h := a
		a = c
		c = h
	var f := clampf((at - b.v[a][ax]) / (b.v[c][ax] - b.v[a][ax]), 0.0, 1.0)
	var p := b.v[a].lerp(b.v[c], f)
	p[ax] = at
	to.v.append(p)
	to.n.append(b.n[a].lerp(b.n[c], f).normalized())
	to.u.append(b.u[a].lerp(b.u[c], f))
	for j in 3:
		to.t.append(lerpf(b.t[a * 4 + j], b.t[c * 4 + j], f))
	to.t.append(b.t[a * 4 + 3])
	return to.v.size() - 1
