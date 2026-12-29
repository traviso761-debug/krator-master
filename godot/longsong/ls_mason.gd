extends RefCounted
## THE MASON OF LONGSONG: walls, straight and round, whose openings are parabolas and not steps (the kit's own `wall` cuts its heads in rows), the bands that frame them, the
## ribs and vaults that go with them. A chapterhouse of the History Monks has no arch but this one: it is the line the sand's own heap makes when it is turned over.
##   Flat.new(a, b, toward)                 a straight run of wall from a to b (the zone's x and z), seen from `toward`
##   Bow.new(c, r, a0, a1, hollow)          a round one, azimuths in degrees (from north, eastward); hollow: seen from inside
##   wall(k, key, run, t, y0, y1, ops, o)   the wall. An opening: {s: its middle along the run (Bow: or az), w, h, y: its sill, rise: how much of its height is the
##                                          parabola (h: it springs from the floor), fill + fill_d: what stands in it, net + net_d: a lattice before that, trim, frame, deep, shut}
##   rib(k, ...), vault(k, ...)             a free arch; a barrel of the same line

const Kit := preload("res://sanctum/sn_kit.gd")


class Run:
	var L := 0.0
	var ds := 1e9                      # no flat piece is longer than this
	func p(_s: float, _y: float, _d: float) -> Vector3: return Vector3.ZERO
	func n(_s: float) -> Vector3: return Vector3.BACK
	func t(_s: float) -> Vector3: return Vector3.RIGHT


class Flat extends Run:
	var a: Vector3
	var e: Vector3
	var m: Vector3
	func _init(p0: Vector2, p1: Vector2, toward: Vector2) -> void:
		var d := p1 - p0
		L = d.length()
		d /= L
		a = Vector3(p0.x, 0, p0.y)
		e = Vector3(d.x, 0, d.y)
		var q := Vector2(-d.y, d.x)
		if q.dot(toward - (p0 + p1) * 0.5) < 0.0:
			q = -q
		m = Vector3(q.x, 0, q.y)
	func p(s: float, y: float, d: float) -> Vector3: return a + e * s - m * d + Vector3(0, y, 0)
	func n(_s: float) -> Vector3: return m
	func t(_s: float) -> Vector3: return e


class Bow extends Run:
	var c: Vector2
	var r: float
	var a0: float
	var sg: float                      # which way the wall's own depth goes: out (hollow) or in
	func _init(p_c: Vector2, p_r: float, from: float, to: float, hollow: bool, step := 5.0) -> void:
		c = p_c
		r = p_r
		a0 = deg_to_rad(from)
		L = r * deg_to_rad(to - from)
		sg = 1.0 if hollow else -1.0
		ds = r * deg_to_rad(step)
	func at(az_deg: float) -> float: return r * (deg_to_rad(az_deg) - a0)
	func p(s: float, y: float, d: float) -> Vector3:
		var az := a0 + s / r
		var q := r + d * sg
		return Vector3(c.x + sin(az) * q, y, c.y - cos(az) * q)
	func n(s: float) -> Vector3:
		var az := a0 + s / r
		return Vector3(sin(az), 0, -cos(az)) * -sg
	func t(s: float) -> Vector3:
		var az := a0 + s / r
		return Vector3(cos(az), 0, sin(az))


## a quad with a normal to each corner (a, b along the foot; c, d back along the head) and its own UV
static func q4(k: Kit, key: String, p: Array, n: Array, u: Array) -> void:
	var b: Variant = k.buf(key)
	var base: int = b.v.size()
	var T := (k.xf.basis * ((p[1] as Vector3) - (p[0] as Vector3)))
	if T.length_squared() < 1e-12:
		T = (k.xf.basis * ((p[2] as Vector3) - (p[3] as Vector3)))
	T = T.normalized() * (1.0 if float((u[1] as Vector2).x) >= float((u[0] as Vector2).x) else -1.0)
	var m := Vector3.ZERO
	for j in 4:
		var nn := (k.xf.basis * (n[j] as Vector3)).normalized()
		m += nn
		b.v.append(k.xf * (p[j] as Vector3))
		b.n.append(nn)
		b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
		b.u.append(u[j])
	var v: PackedVector3Array = b.v
	var w := (v[base + 1] - v[base]).cross(v[base + 2] - v[base])
	if w.length_squared() < 1e-14:
		w = (v[base + 2] - v[base]).cross(v[base + 3] - v[base])
	if w.dot(m) < 0.0:
		b.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3]))
	else:
		b.i.append_array(PackedInt32Array([base, base + 2, base + 1, base, base + 3, base + 2]))


# ------------------------------------------------------------------ an opening's outline
static func _s(run: Run, op: Dictionary) -> float:
	return (run as Bow).at(float(op["az"])) if op.has("az") else float(op["s"])


static func rise(op: Dictionary) -> float:
	return minf(float(op.get("rise", float(op["h"]) * 0.62)), float(op["h"])) if str(op.get("head", "para")) != "flat" else 0.0


## how high it is at s
static func top(op: Dictionary, c: float, s: float) -> float:
	var q := clampf((s - c) / (float(op["w"]) * 0.5), -1.0, 1.0)
	var y := float(op.get("y", 0.0)) + float(op["h"])
	if str(op.get("head", "para")) == "round":
		return y - rise(op) * (1.0 - sqrt(maxf(0.0, 1.0 - q * q)))
	return y - rise(op) * q * q


## its line, from one foot over the crown to the other, grown outward by g: [[s, y], the way out (s, y)]
static func line(op: Dictionary, c: float, g := 0.0, y_foot := -INF) -> Array:
	var hw := float(op["w"]) * 0.5
	var y0: float = maxf(float(op.get("y", 0.0)), y_foot)
	var spring := float(op.get("y", 0.0)) + float(op["h"]) - rise(op)
	var n: int = op.get("n", clampi(ceili(float(op["w"]) / 0.22), 10, 40))
	var out: Array = []
	var pts: Array = []
	if spring > y0 + 0.01:
		pts.append([Vector2(c - hw, y0), Vector2(-1, 0)])
	if rise(op) < 0.001:
		pts = [[Vector2(c - hw, y0), Vector2(-1, 0)], [Vector2(c - hw, spring), Vector2(-1, 1)], [Vector2(c + hw, spring), Vector2(1, 1)], [Vector2(c + hw, y0), Vector2(1, 0)]]
	else:
		for j in n + 1:
			var q := -1.0 + 2.0 * j / n
			var d := Vector2(2.0 * rise(op) * q / hw, 1.0).normalized()
			if (j == 0 or j == n) and spring > y0 + 0.01:
				d = (d + Vector2(signf(q), 0.0)).normalized()
			pts.append([Vector2(c + q * hw, top(op, c, c + q * hw)), d])
		if spring > y0 + 0.01:
			pts.append([Vector2(c + hw, y0), Vector2(1, 0)])
	for q: Array in pts:
		out.append([(q[0] as Vector2) + (q[1] as Vector2) * g, q[1]])
	return out


## a moulding that follows the opening's line: from g0 to g1 out of it, standing between the depths d0 (toward the room; negative: proud of the wall) and d1.
## round: closed along the sill as well
static func band(k: Kit, key: String, run: Run, op: Dictionary, g0: float, g1: float, d0: float, d1: float, round := false, y_foot := -INF) -> void:
	var c := _s(run, op)
	var a := line(op, c, g0, y_foot)
	var b := line(op, c, g1, y_foot)
	if round:
		for l: Array in [[a, g0], [b, g1]]:
			var hw := float(op["w"]) * 0.5 + float(l[1])
			var y: float = float(op.get("y", 0.0)) - float(l[1])
			var t: Array = l[0]
			t[0] = [Vector2(c - hw, y), Vector2(-1, -1)]
			t[t.size() - 1] = [Vector2(c + hw, y), Vector2(1, -1)]
			t.append(t[0])
	var acc := 0.0
	var w := g1 - g0
	for j in a.size() - 1:
		var p0: Vector2 = a[j][0]
		var p1: Vector2 = a[j + 1][0]
		var q0: Vector2 = b[j][0]
		var q1: Vector2 = b[j + 1][0]
		var l := q0.distance_to(q1)
		var n0 := run.n(p0.x)
		var n1 := run.n(p1.x)
		var e0 := (run.t(p0.x) * float((a[j][1] as Vector2).x) + Vector3(0, float((a[j][1] as Vector2).y), 0)).normalized()
		var e1 := (run.t(p1.x) * float((a[j + 1][1] as Vector2).x) + Vector3(0, float((a[j + 1][1] as Vector2).y), 0)).normalized()
		var hard := round and (j == a.size() - 2 or j == 0) or rise(op) < 0.001      # (a jamb and a sill are flat: no corner is rounded in light)
		if hard:
			var d := (q1 - q0).normalized()
			var o := Vector2(-d.y, d.x)
			if o.dot((a[j][1] as Vector2) + (a[j + 1][1] as Vector2)) < 0.0:
				o = -o
			e0 = (run.t(p0.x) * o.x + Vector3(0, o.y, 0)).normalized()
			e1 = e0
		q4(k, key, [run.p(p0.x, p0.y, d0), run.p(p1.x, p1.y, d0), run.p(q1.x, q1.y, d0), run.p(q0.x, q0.y, d0)], [n0, n1, n1, n0], [Vector2(acc, 0), Vector2(acc + l, 0), Vector2(acc + l, -w), Vector2(acc, -w)])
		q4(k, key, [run.p(p0.x, p0.y, d0), run.p(p1.x, p1.y, d0), run.p(p1.x, p1.y, d1), run.p(p0.x, p0.y, d1)], [-e0, -e1, -e1, -e0], [Vector2(acc, 0), Vector2(acc + l, 0), Vector2(acc + l, d1 - d0), Vector2(acc, d1 - d0)])
		q4(k, key, [run.p(q0.x, q0.y, d0), run.p(q1.x, q1.y, d0), run.p(q1.x, q1.y, d1), run.p(q0.x, q0.y, d1)], [e0, e1, e1, e0], [Vector2(acc, 0), Vector2(acc + l, 0), Vector2(acc + l, d1 - d0), Vector2(acc, d1 - d0)])
		acc += l


## what stands in an opening: a sheet of `key` as deep in it as d; UV in metres from the opening's own middle, its foot 0 (a lattice is laid out from there)
static func pane(k: Kit, key: String, run: Run, op: Dictionary, d: float, back := false, cy := 0.0) -> void:
	var c := _s(run, op)
	var hw := float(op["w"]) * 0.5
	var y0 := float(op.get("y", 0.0))
	var xs := _cuts(run, [op], c - hw, c + hw)
	for j in xs.size() - 1:
		var s0: float = xs[j]
		var s1: float = xs[j + 1]
		var t0 := top(op, c, s0)
		var t1 := top(op, c, s1)
		var n0 := run.n(s0) * (-1.0 if back else 1.0)
		var n1 := run.n(s1) * (-1.0 if back else 1.0)
		q4(k, key, [run.p(s0, y0, d), run.p(s1, y0, d), run.p(s1, t1, d), run.p(s0, t0, d)], [n0, n1, n1, n0],
			[Vector2(s0 - c, -y0 + cy), Vector2(s1 - c, -y0 + cy), Vector2(s1 - c, -t1 + cy), Vector2(s0 - c, -t0 + cy)])


static func _cuts(run: Run, ops: Array, from: float, to: float) -> Array:
	var xs: Array = [from, to]
	for op: Dictionary in ops:
		var c := _s(run, op)
		var hw := float(op["w"]) * 0.5
		var n: int = op.get("n", clampi(ceili(float(op["w"]) / 0.22), 10, 40)) if rise(op) > 0.001 else 1
		for j in n + 1:
			xs.append(c - hw + 2.0 * hw * j / n)
	if run.ds < 1e8:
		var m := maxi(1, ceili(run.L / run.ds))
		for j in m + 1:
			xs.append(run.L * j / m)
	xs.sort()
	var out: Array = []
	for x: float in xs:
		if x > from - 1e-5 and x < to + 1e-5 and (out.is_empty() or x - float(out[out.size() - 1]) > 2e-3):
			out.append(x)
	return out


# ------------------------------------------------------------------ the wall
## t: how thick; o: back (its far face is seen too), backkey, revkey (the reveals), sillkey, cap (a key for its top), foot (one for its underside: it stands on nothing),
## solid (true). Every opening may have: deep (how far its reveal goes), trim: [key, wide, proud], frame: [key, wide, deep, at which depth]
static func wall(k: Kit, key: String, run: Run, t: float, y0: float, y1: float, ops := [], o := {}) -> void:
	var rev: String = o.get("revkey", key)
	var bkey: String = o.get("backkey", key)
	for op: Dictionary in ops:      # (an azimuth of 373 in a wall that goes from 0 to 360 would be left out without a word)
		if _s(run, op) < -0.5 * float(op["w"]) or _s(run, op) > run.L + 0.5 * float(op["w"]):
			push_warning("mason: an opening lies outside its wall: %s" % str(op).left(120))
	var xs := _cuts(run, ops, 0.0, run.L)
	var flat := run is Flat
	var ua := Vector3.UP.cross((k.xf.basis * run.n(0.0)).normalized())
	var way := 1.0 if flat and ua.dot((k.xf.basis * run.t(0.0)).normalized()) > 0.0 else (1.0 if not flat and Vector3.UP.cross(run.n(0.0)).dot(run.t(0.0)) > 0.0 else -1.0)
	var u_at := func(s: float) -> float: return (k.xf * run.p(s, 0.0, 0.0)).dot(ua) if flat else s * way
	var lift := (k.xf * Vector3.ZERO).y
	var strip := func(s0: float, s1: float, a0: float, a1: float, b0: float, b1: float) -> void:
		if b0 - a0 < 1e-4 and b1 - a1 < 1e-4:
			return
		var u0: float = u_at.call(s0)
		var u1: float = u_at.call(s1)
		var n0 := run.n(s0)
		var n1 := run.n(s1)
		var uv: Array = [Vector2(u0, -a0 - lift), Vector2(u1, -a1 - lift), Vector2(u1, -b1 - lift), Vector2(u0, -b0 - lift)]
		q4(k, key, [run.p(s0, a0, 0.0), run.p(s1, a1, 0.0), run.p(s1, b1, 0.0), run.p(s0, b0, 0.0)], [n0, n1, n1, n0], uv)
		if o.get("back", false):
			for j in 4:
				uv[j] = Vector2(-(uv[j] as Vector2).x, (uv[j] as Vector2).y)
			q4(k, bkey, [run.p(s0, a0, t), run.p(s1, a1, t), run.p(s1, b1, t), run.p(s0, b0, t)], [-n0, -n1, -n1, -n0], uv)
	for j in xs.size() - 1:
		var s0: float = xs[j]
		var s1: float = xs[j + 1]
		var sm := (s0 + s1) * 0.5
		var holes: Array = []
		for op: Dictionary in ops:
			var c := _s(run, op)
			if absf(sm - c) < float(op["w"]) * 0.5:
				holes.append([float(op.get("y", 0.0)), op, c])
		holes.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
		var f0 := y0
		var f1 := y0
		for h: Array in holes:
			var y: float = clampf(h[0], y0, y1)
			strip.call(s0, s1, f0, f1, y, y)
			f0 = minf(top(h[1], h[2], s0), y1)
			f1 = minf(top(h[1], h[2], s1), y1)
		strip.call(s0, s1, f0, f1, y1, y1)
		if o.has("cap"):
			q4(k, o["cap"], [run.p(s0, y1, 0.0), run.p(s1, y1, 0.0), run.p(s1, y1, t), run.p(s0, y1, t)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [Vector2(s0, 0), Vector2(s1, 0), Vector2(s1, t), Vector2(s0, t)])
		if o.has("foot") and (holes.is_empty() or float(holes[0][0]) > y0 + 0.01):
			q4(k, o["foot"], [run.p(s0, y0, 0.0), run.p(s1, y0, 0.0), run.p(s1, y0, t), run.p(s0, y0, t)], [Vector3.DOWN, Vector3.DOWN, Vector3.DOWN, Vector3.DOWN], [Vector2(s0, 0), Vector2(s1, 0), Vector2(s1, t), Vector2(s0, t)])
	if flat:      # (two walls that meet in a corner share its line but not the points along it: a strip across the line behind either end. sn_kit.gd)
		for e: float in [0.0, run.L]:
			if not ops.any(func(op: Dictionary) -> bool: return absf(e - _s(run, op)) < float(op["w"]) * 0.5 + 0.02):
				var out := 0.0015 if e > 0.0 else -0.0015
				var b := 0.0045 if e > 0.0 else 0.003
				k.quad(key, run.p(e + out, y0, b), run.p(e - out * 7.0, y0, b), run.p(e - out * 7.0, y1, b), run.p(e + out, y1, b), run.n(0.0))
	for op: Dictionary in ops:
		_fit(k, run, op, t, y0, rev, o)
	if o.get("solid", true):
		_solid(k, run, t, y0, y1, ops)


static func _fit(k: Kit, run: Run, op: Dictionary, t: float, y0: float, rev: String, o: Dictionary) -> void:
	var c := _s(run, op)
	var sill := float(op.get("y", 0.0))
	var d1 := minf(t, float(op.get("deep", t)))
	var l := line(op, c, 0.0, y0)
	var hard := rise(op) < 0.001
	var acc := 0.0
	for j in l.size() - 1:      # the reveal
		var p0: Vector2 = l[j][0]
		var p1: Vector2 = l[j + 1][0]
		var e0: Vector2 = l[j][1]
		var e1: Vector2 = l[j + 1][1]
		if hard or j == 0 and is_equal_approx(p0.x, p1.x) or j == l.size() - 2 and is_equal_approx(p0.x, p1.x):
			var d := (p1 - p0).normalized()
			e0 = Vector2(-d.y, d.x)
			if e0.dot((p0 + p1) * 0.5 - Vector2(c, sill + float(op["h"]) * 0.4)) < 0.0:
				e0 = -e0
			e1 = e0
		var n0 := -(run.t(p0.x) * e0.x + Vector3(0, e0.y, 0))
		var n1 := -(run.t(p1.x) * e1.x + Vector3(0, e1.y, 0))
		var ln := p0.distance_to(p1)
		q4(k, str(op.get("rev", rev)), [run.p(p0.x, p0.y, 0.0), run.p(p1.x, p1.y, 0.0), run.p(p1.x, p1.y, d1), run.p(p0.x, p0.y, d1)], [n0, n1, n1, n0], [Vector2(0, -acc), Vector2(0, -acc - ln), Vector2(d1, -acc - ln), Vector2(d1, -acc)])
		acc += ln
	var hw := float(op["w"]) * 0.5
	var sk: String = o.get("sillkey", rev)
	var door := sill <= y0 + 1e-3
	if not door or not op.has("nosill"):
		var xs := _cuts(run, [], c - hw, c + hw)
		var y := sill + (0.004 if door else 0.0)
		for j in xs.size() - 1:
			var s0: float = xs[j]
			var s1: float = xs[j + 1]
			k.quad(sk, run.p(s0, y, 0.0), run.p(s1, y, 0.0), run.p(s1, y, d1), run.p(s0, y, d1), Vector3.UP)
			if door:
				for e in 2:      # (its two edges, or the sky shines through four millimetres under every door in the house)
					k.quad(sk, run.p(s0, y - 0.034, d1 * e), run.p(s1, y - 0.034, d1 * e), run.p(s1, y, d1 * e), run.p(s0, y, d1 * e), run.n(s0) * (1.0 - 2.0 * e))
	if op.has("fill"):
		pane(k, op["fill"], run, op, float(op.get("fill_d", t * 0.6)))
	if op.has("net"):
		pane(k, op["net"], run, op, float(op.get("net_d", float(op.get("fill_d", t * 0.6)) - 0.06)), false, float(op.get("net_y", 0.0)))
	if op.has("trim"):
		var q: Array = op["trim"]
		band(k, q[0], run, op, 0.0, q[1], -float(q[2]), 0.0, not door and q.size() > 3 and bool(q[3]), y0)
	if op.has("frame"):
		var q: Array = op["frame"]
		band(k, q[0], run, op, -float(q[1]), 0.0, float(q[3]) - float(q[2]) * 0.5, float(q[3]) + float(q[2]) * 0.5, not door, y0)


static func _solid(k: Kit, run: Run, t: float, y0: float, y1: float, ops: Array) -> void:
	var step := 1e9 if run is Flat else maxf(run.ds, 0.8)
	var xs: Array = [0.0, run.L]
	for op: Dictionary in ops:
		if not op.get("shut", false):
			xs.append(clampf(_s(run, op) - float(op["w"]) * 0.5, 0.0, run.L))
			xs.append(clampf(_s(run, op) + float(op["w"]) * 0.5, 0.0, run.L))
	xs.sort()
	for j in xs.size() - 1:
		var a: float = xs[j]
		var b: float = xs[j + 1]
		if b - a < 1e-3:
			continue
		var sm := (a + b) * 0.5
		var gaps: Array = []
		for op: Dictionary in ops:
			if not op.get("shut", false) and absf(sm - _s(run, op)) < float(op["w"]) * 0.5:
				gaps.append(Vector2(float(op.get("y", 0.0)), float(op.get("y", 0.0)) + float(op["h"]) - rise(op) * 0.45))
		gaps.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x < q.x)
		var f := y0
		var parts: Array = []
		for g: Vector2 in gaps:
			if g.x - f > 0.02:
				parts.append(Vector2(f, g.x))
			f = g.y
		if y1 - f > 0.02:
			parts.append(Vector2(f, y1))
		var n := maxi(1, ceili((b - a) / step))
		for q in n:
			var s0 := lerpf(a, b, float(q) / n)
			var s1 := lerpf(a, b, float(q + 1) / n)
			var s := (s0 + s1) * 0.5
			for v: Vector2 in parts:
				var A := run.p(s0, 0.0, 0.0)
				var B := run.p(s1, 0.0, 0.0)
				var A1 := run.p(s0, 0.0, t)
				var B1 := run.p(s1, 0.0, t)
				if run is Flat:
					var x := run.t(s)
					var z := run.n(s)
					var bs := Basis(x, Vector3.UP, x.cross(Vector3.UP))
					k.cols.append({"k": "box", "xf": k.xf * Transform3D(bs, run.p(s, (v.x + v.y) * 0.5, t * 0.5)), "size": Vector3(s1 - s0, v.y - v.x, t)})
				else:
					var pts := PackedVector3Array()
					for P: Vector3 in [A, B, A1, B1]:
						pts.append(P + Vector3(0, v.x, 0))
						pts.append(P + Vector3(0, v.y, 0))
					k.sol_hull(pts)


# ------------------------------------------------------------------ free arches and vaults
## an arch that stands across a room: its middle at p (its foot), across: the way it spans; w between its feet (inside), h high (inside), b broad along the room, d deep (the
## ring's own thickness). o: feet (how far down it goes under its springing), top (its back is seen), line (a key for a fillet on both edges), solid
static func rib(k: Kit, key: String, p: Vector3, across: Vector3, w: float, h: float, b: float, d: float, o := {}) -> void:
	var x := across.normalized()
	var z := x.cross(Vector3.UP).normalized()
	var n: int = o.get("n", clampi(ceili((w + h) / 0.55), 14, 48))
	var hw := w * 0.5
	var feet: float = o.get("feet", 0.0)
	var In: Array = []
	for j in n + 1:
		var q := -1.0 + 2.0 * j / n
		# (points closer together where it is steep)
		q = signf(q) * (1.0 - pow(1.0 - absf(q), 1.35)) if o.get("even", true) else q
		var dir := Vector2(2.0 * h * q / hw, 1.0).normalized()
		In.append([Vector2(q * hw, h * (1.0 - q * q)), dir])
	if feet > 0.0:
		In.push_front([Vector2(-hw, -feet), Vector2(-1, 0)])
		In.append([Vector2(hw, -feet), Vector2(1, 0)])
	var P := func(v: Vector2, s: float) -> Vector3: return p + x * v.x + Vector3(0, v.y, 0) + z * s
	var acc := 0.0
	for j in In.size() - 1:
		var a: Vector2 = In[j][0]
		var c: Vector2 = In[j + 1][0]
		var ea: Vector2 = In[j][1]
		var ec: Vector2 = In[j + 1][1]
		var A := a + ea * d
		var C := c + ec * d
		var l := a.distance_to(c)
		var na := x * ea.x + Vector3(0, ea.y, 0)
		var nc := x * ec.x + Vector3(0, ec.y, 0)
		for s: float in [-1.0, 1.0]:
			q4(k, key, [P.call(a, s * b * 0.5), P.call(c, s * b * 0.5), P.call(C, s * b * 0.5), P.call(A, s * b * 0.5)], [z * s, z * s, z * s, z * s], [Vector2(acc, 0), Vector2(acc + l, 0), Vector2(acc + l, -d), Vector2(acc, -d)])
			if o.has("line"):
				q4(k, o["line"], [P.call(a - ea * 0.012, s * (b * 0.5 + 0.012)), P.call(c - ec * 0.012, s * (b * 0.5 + 0.012)), P.call(c + ec * 0.05, s * (b * 0.5 + 0.012)), P.call(a + ea * 0.05, s * (b * 0.5 + 0.012))], [z * s, z * s, z * s, z * s], [Vector2(acc, 0), Vector2(acc + l, 0), Vector2(acc + l, -0.06), Vector2(acc, -0.06)])
				q4(k, o["line"], [P.call(a - ea * 0.012, s * (b * 0.5 + 0.012)), P.call(c - ec * 0.012, s * (b * 0.5 + 0.012)), P.call(c - ec * 0.012, s * (b * 0.5 - 0.05)), P.call(a - ea * 0.012, s * (b * 0.5 - 0.05))], [-na, -nc, -nc, -na], [Vector2(acc, 0), Vector2(acc + l, 0), Vector2(acc + l, 0.06), Vector2(acc, 0.06)])
		q4(k, key, [P.call(a, -b * 0.5), P.call(c, -b * 0.5), P.call(c, b * 0.5), P.call(a, b * 0.5)], [-na, -nc, -nc, -na], [Vector2(acc, 0), Vector2(acc + l, 0), Vector2(acc + l, b), Vector2(acc, b)])
		if o.get("top", false):
			q4(k, key, [P.call(A, -b * 0.5), P.call(C, -b * 0.5), P.call(C, b * 0.5), P.call(A, b * 0.5)], [na, nc, nc, na], [Vector2(acc, 0), Vector2(acc + l, 0), Vector2(acc + l, b), Vector2(acc, b)])
		if o.get("solid", true) and maxf(a.y, c.y) < 3.2:
			var pts := PackedVector3Array()
			for v: Vector2 in [a, c, A, C]:
				for s: float in [-0.5, 0.5]:
					pts.append(P.call(v, s * b))
			k.sol_hull(pts)
		acc += l


## a barrel of the same line over the axis from a to b (level): w wide, springing at y0, h high. Seen from below. o: from, to (0..1: how much of its line is drawn, from one
## springing to the other), n
static func vault(k: Kit, key: String, a: Vector2, b: Vector2, w: float, y0: float, h: float, o := {}) -> void:
	var d := (b - a).normalized()
	var x := Vector3(-d.y, 0, d.x)
	var L := a.distance_to(b)
	var n: int = o.get("n", clampi(ceili((w + h) / 0.5), 14, 44))
	var m: int = o.get("m", maxi(1, ceili(L / 6.0)))
	var f0: float = o.get("from", 0.0)
	var f1: float = o.get("to", 1.0)
	var acc := 0.0
	var was := Vector2.ZERO
	var e0 := Vector2.ZERO
	for j in n + 1:
		var q := -1.0 + 2.0 * lerpf(f0, f1, float(j) / n)
		var v := Vector2(q * w * 0.5, y0 + h * (1.0 - q * q))
		var e := Vector2(2.0 * h * q / (w * 0.5), 1.0).normalized()
		if j > 0:
			var l := v.distance_to(was)
			var n0 := -(x * e0.x + Vector3(0, e0.y, 0))
			var n1 := -(x * e.x + Vector3(0, e.y, 0))
			for i in m:
				var s0 := L * i / m
				var s1 := L * (i + 1) / m
				var A := Vector3(a.x + d.x * s0, 0, a.y + d.y * s0)
				var B := Vector3(a.x + d.x * s1, 0, a.y + d.y * s1)
				q4(k, key, [A + x * was.x + Vector3(0, was.y, 0), B + x * was.x + Vector3(0, was.y, 0), B + x * v.x + Vector3(0, v.y, 0), A + x * v.x + Vector3(0, v.y, 0)], [n0, n0, n1, n1],
					[Vector2(s0, -acc), Vector2(s1, -acc), Vector2(s1, -acc - l), Vector2(s0, -acc - l)])
			acc += l
		was = v
		e0 = e


## the flat end of such a barrel: the wall's face between its line and `y1` is `wall`'s business; this is what is under the line, from y down
static func tympanum(k: Kit, key: String, c: Vector2, across: Vector2, toward: Vector2, w: float, y0: float, h: float, y: float, ops := [], o := {}) -> void:
	var x := across.normalized()
	var run := Flat.new(c - x * w * 0.5, c + x * w * 0.5, toward)
	var t: float = o.get("t", 0.5)
	var ua := Vector3.UP.cross((k.xf.basis * run.n(0.0)).normalized())
	var n := run.n(0.0)
	var xs := _cuts(run, ops + [{"s": w * 0.5, "w": w, "h": h, "y": y0, "rise": h}], 0.0, w)
	for j in xs.size() - 1:
		var s0: float = xs[j]
		var s1: float = xs[j + 1]
		var sm := (s0 + s1) * 0.5
		var hd := func(s: float) -> float: return y0 + h * (1.0 - pow((s - w * 0.5) / (w * 0.5), 2.0))
		var lo: Array = [[y, y]]
		var hi: Array = []
		for op: Dictionary in ops:
			var cs := float(op["s"])
			if absf(sm - cs) < float(op["w"]) * 0.5:
				var sl := float(op.get("y", 0.0))
				hi.append([sl, sl])
				lo.append([top(op, cs, s0), top(op, cs, s1)])
		hi.append([hd.call(s0), hd.call(s1)])
		for q in lo.size():
			var A := run.p(s0, lo[q][0], 0.0)
			var B := run.p(s1, lo[q][1], 0.0)
			var C := run.p(s1, hi[q][1], 0.0)
			var D := run.p(s0, hi[q][0], 0.0)
			if absf(C.y - B.y) + absf(D.y - A.y) < 1e-4:
				continue
			q4(k, key, [A, B, C, D], [n, n, n, n], [Vector2((k.xf * A).dot(ua), -(k.xf * A).y), Vector2((k.xf * B).dot(ua), -(k.xf * B).y), Vector2((k.xf * C).dot(ua), -(k.xf * C).y), Vector2((k.xf * D).dot(ua), -(k.xf * D).y)])
	for op: Dictionary in ops:
		_fit(k, run, op, t, y, o.get("revkey", key), o)
	if o.get("solid", true):
		_solid(k, run, t, y, y0 + h * 0.6, ops)
