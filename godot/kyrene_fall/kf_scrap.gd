extends "res://kyrene_fall/kf_shell.gd"
## What lies in the debris field: nineteen kinds of wreckage, each modelled as the thing it was part of. Every piece is 100 units across,
## stands on y = 0 and reaches a little under it; the field scales it to its size (kf_sites.gd _put). BIG are for 8 m and up, SMALL under 8 m.
## Each has three meshes: 0 whole, 1 plain, 2 bare (plate without thickness, a bar as two crossed strips) for a dozen pixels. COLOR.r: 1 plate that may rust through, 0.4 plate too small to, 0 frame. COLOR.g: soil. COLOR.b: plaster.
## The seeded draws are KRand's, so a kind is the same on every machine.

const Rand := preload("res://tests/rand/krand.gd")
const BIG := ["hull", "decks", "hoop", "duct", "carcass", "tank", "slab", "girder", "pile"]
const SMALL := ["panel", "beam", "pipes", "bottle", "truss", "crumple", "window", "machine", "cable", "hatch"]
const PLATE := Color(1, 0, 0)
const THIN := Color(0.4, 0, 0)
const FRAME := Color(0, 0, 0)

var fine := true
var bare := false
var _kind := 0
var _k := 0


static func make(kind: String, level: int) -> ArrayMesh:
	var s = new()
	s.fine = level == 0
	s.bare = level == 2
	s._kind = (BIG + SMALL + ["drift", "scar", "stone"]).find(kind)
	s.call("_" + kind)
	return s.mesh()


## the next draw, 0 to 1; both meshes of a kind make the same ones in the same order where it shows
func _u() -> float:
	_k += 1
	return Rand.unit(Rand.hash_ints(4300, [_kind, _k]))


func _at(a: int, b: int, salt: int) -> float:
	return Rand.unit(Rand.hash_ints(4301 + salt, [_kind, a, b]))


# ---- what they are made of ----

func tri(a: Vector3, b: Vector3, d: Vector3, na: Vector3, nb: Vector3, nd: Vector3, col: Color) -> void:
	for p in [[a, na], [b, nb], [d, nd]]:
		v.append(p[0])
		n.append(p[1])
		c.append(col)


## a plate with a thickness: pos(u, v), torn where gone(u, v) > 0.5, its torn edges ragged and curled; only what hangs together is kept
func sheet(pos: Callable, nu: int, nv: int, gone: Callable, th: float, col: Color, curl := 1.0) -> void:
	if bare:
		nu = maxi(2, nu * 2 / 3)
		nv = maxi(2, nv * 2 / 3)
	var w := nv + 1
	var keep := {}
	for i in nu:
		for j in nv:
			if float(gone.call((i + 0.5) / nu, (j + 0.5) / nv)) < 0.5:
				keep[i * w + j] = -1
	var best := -1
	var most := 0
	var part := 0
	for s in keep:
		if keep[s] >= 0:
			continue
		var q := [s]
		keep[s] = part
		var m := 0
		while not q.is_empty():
			var a: int = q.pop_back()
			m += 1
			for b in [a - w, a + w, a - 1, a + 1]:
				if keep.get(b, 0) == -1:
					keep[b] = part
					q.append(b)
		if m > most:
			most = m
			best = part
		part += 1
	var p := PackedVector3Array()
	p.resize((nu + 1) * w)
	for i in nu + 1:
		for j in w:
			p[i * w + j] = pos.call(float(i) / nu, float(j) / nv)
	var m := PackedVector3Array()
	m.resize(p.size())
	for i in nu + 1:
		for j in w:
			var a := (p[mini(i + 1, nu) * w + j] - p[maxi(i - 1, 0) * w + j])
			var b := (p[i * w + mini(j + 1, nv)] - p[i * w + maxi(j - 1, 0)])
			m[i * w + j] = a.cross(b).normalized()
	var on := func(i: int, j: int) -> bool: return i >= 0 and j >= 0 and i < nu and j < nv and keep.get(i * w + j, -2) == best
	for i in nu + 1:                                                            # the torn edge
		for j in w:
			var a := i * w + j
			var full := int(on.call(i, j)) + int(on.call(i - 1, j)) + int(on.call(i, j - 1)) + int(on.call(i - 1, j - 1))
			if full > 0 and full < 4:
				var e := p[mini(i + 1, nu) * w + j] - p[maxi(i - 1, 0) * w + j]
				var f := p[i * w + mini(j + 1, nv)] - p[i * w + maxi(j - 1, 0)]
				p[a] += e * (_at(i, j, 1) - 0.5) * 0.36 + f * (_at(i, j, 2) - 0.5) * 0.36 + m[a] * (_at(i, j, 3) - 0.35) * curl * e.length() * 0.3
	for i in nu:
		for j in nv:
			if not on.call(i, j):
				continue
			var q := [i * w + j, (i + 1) * w + j, (i + 1) * w + j + 1, i * w + j + 1]
			for side: float in ([1.0] if bare else [1.0, -1.0]):
				var t := []
				for a in q:
					t.append(p[a] + m[a] * th * 0.5 * side)
				tri(t[0], t[1], t[2], m[q[0]] * side, m[q[1]] * side, m[q[2]] * side, col)
				tri(t[0], t[2], t[3], m[q[0]] * side, m[q[2]] * side, m[q[3]] * side, col)
			if bare:
				continue
			for e in [[i - 1, j, 3, 0], [i + 1, j, 1, 2], [i, j - 1, 0, 1], [i, j + 1, 2, 3]]:
				if not on.call(e[0], e[1]):
					var a: int = q[e[2]]
					var b: int = q[e[3]]
					quad(p[a] + m[a] * th * 0.5, p[b] + m[b] * th * 0.5, p[b] - m[b] * th * 0.5, p[a] - m[a] * th * 0.5, col)


## a box from a to b, `up` its height's way
func bar(a: Vector3, b: Vector3, up: Vector3, wide: float, high: float, col := FRAME) -> void:
	var f := (b - a).normalized()
	var s := f.cross(up).normalized() * wide * 0.5
	var t := s.cross(f).normalized() * high * 0.5
	if bare:
		quad(a + s, b + s, b - s, a - s, col)
		quad(a + t, b + t, b - t, a - t, col)
		return
	var r := [s + t, t - s, -s - t, s - t]
	for i in 4:
		quad(a + r[i], b + r[i], b + r[(i + 1) % 4], a + r[(i + 1) % 4], col)
	quad(a + r[0], a + r[1], a + r[2], a + r[3], col)
	quad(b + r[3], b + r[2], b + r[1], b + r[0], col)


func beam(a: Vector3, b: Vector3, w: float, col := FRAME, h := 0.0) -> void:
	if bare:
		bar(a, b, Vector3.UP if absf((b - a).normalized().y) < 0.95 else Vector3.RIGHT, w, h if h > 0.0 else w, col)
	else:
		super(a, b, w, col, h)


## an I section along a path
func ibeam(path: PackedVector3Array, up: Vector3, wide: float, high: float, th: float) -> void:
	for i in path.size() - 1:
		var a := path[i]
		var b := path[i + 1]
		var t := (b - a).normalized().cross(up).normalized().cross((b - a).normalized()) * (high - th) * 0.5
		if not fine:
			bar(a, b, up, wide * 0.7, high)
			continue
		bar(a, b, up, th, high - th * 1.6)
		bar(a + t, b + t, up, wide, th)
		bar(a - t, b - t, up, wide, th)


## a pipe along a path: hollow when wall > 0, its ends capped when not
func tube(path: PackedVector3Array, r: float, sides: int, wall := 0.0, col := FRAME) -> void:
	if bare:
		for i in path.size() - 1:
			bar(path[i], path[i + 1], Vector3.UP if absf((path[i + 1] - path[i]).normalized().y) < 0.95 else Vector3.RIGHT, r * 2.0, r * 2.0, col)
		return
	var f := (path[1] - path[0]).normalized()
	var x := (Vector3.UP if absf(f.y) < 0.9 else Vector3.RIGHT).cross(f).normalized()
	var rings: Array[PackedVector3Array] = []
	for i in path.size():
		f = (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		x = (x - f * x.dot(f)).normalized()
		var y := f.cross(x)
		var o := PackedVector3Array()
		for k in sides:
			o.append(x * cos(TAU * k / sides) + y * sin(TAU * k / sides))
		rings.append(o)
	for i in path.size() - 1:
		for k in sides:
			var l := (k + 1) % sides
			for q in ([[r, 1.0], [r - wall, -1.0]] if wall > 0.0 else [[r, 1.0]]):
				var a: Vector3 = path[i] + rings[i][k] * q[0]
				var b: Vector3 = path[i + 1] + rings[i + 1][k] * q[0]
				var d: Vector3 = path[i + 1] + rings[i + 1][l] * q[0]
				var e: Vector3 = path[i] + rings[i][l] * q[0]
				tri(a, b, d, rings[i][k] * q[1], rings[i + 1][k] * q[1], rings[i + 1][l] * q[1], col)
				tri(a, d, e, rings[i][k] * q[1], rings[i + 1][l] * q[1], rings[i][l] * q[1], col)
	for i in [0, path.size() - 1]:
		var out := (path[0] - path[1] if i == 0 else path[i] - path[i - 1]).normalized()
		for k in sides:
			var a: Vector3 = path[i] + rings[i][k] * r
			var b: Vector3 = path[i] + rings[i][(k + 1) % sides] * r
			if wall > 0.0:
				tri(a, b, path[i] + rings[i][(k + 1) % sides] * (r - wall), out, out, out, col)
				tri(a, path[i] + rings[i][(k + 1) % sides] * (r - wall), path[i] + rings[i][k] * (r - wall), out, out, out, col)
			else:
				tri(a, b, path[i], out, out, out, col)


## a lattice girder between two points: four chords and their lacing
func lattice(a: Vector3, b: Vector3, up: Vector3, wide: float, high: float, bays: int, th: float) -> void:
	var f := (b - a).normalized()
	var s := f.cross(up).normalized() * wide * 0.5
	var t := s.cross(f).normalized() * high * 0.5
	var r := [s + t, t - s, -s - t, s - t]
	for q in r:
		bar(a + q, b + q, up, th, th)
	for i in bays:
		var p := a.lerp(b, float(i) / bays)
		var e := a.lerp(b, float(i + 1) / bays)
		for k in 4:
			var l := (k + 1) % 4
			if fine:
				beam(p + r[k], p + r[l], th * 0.6)
			if i % 2 == 0:
				beam(p + r[k], e + r[l], th * 0.55)
			else:
				beam(p + r[l], e + r[k], th * 0.55)


func _noise3(a: float, b: float, s: float) -> float:                            # smooth, 0 to 1
	var i := floori(a)
	var j := floori(b)
	var x := a - i
	var y := b - j
	x = x * x * (3.0 - 2.0 * x)
	y = y * y * (3.0 - 2.0 * y)
	var salt := 40 + int(s)
	return lerpf(lerpf(_at(i, j, salt), _at(i + 1, j, salt), x), lerpf(_at(i, j + 1, salt), _at(i + 1, j + 1, salt), x), y)


## how torn: whole in the middle, ragged at the rims
func _torn(a: float, b: float, s: float, much := 0.0) -> float:
	var e := maxf(absf(a - 0.5), absf(b - 0.5)) * 2.0
	return much + 0.42 * pow(e, 4.0) + 0.75 * (_noise3(a * 5.0, b * 5.0, s) * 0.65 + _noise3(a * 13.0, b * 13.0, s + 1) * 0.35) - 0.08


# ---- big ----

func _hull() -> void:                                                           # two skins with the frames between them, curling over
	var on := func(x: float, th: float, r: float) -> Vector3: return Vector3(x, sin(th) * r, cos(th) * r - 26.0)
	var grid := 20 if fine else 7
	sheet(func(a: float, b: float) -> Vector3: return on.call((a - 0.5) * 92.0, -0.3 + 2.15 * b, 66.0 - 5.0 * _noise3(a * 3.0, b * 4.0, 8)), grid, grid,
		func(a: float, b: float) -> float: return _torn(a, b, 1, 0.02) if b > 0.12 else 0.0, 0.7, PLATE)
	sheet(func(a: float, b: float) -> Vector3: return on.call((a - 0.5) * 92.0, -0.3 + 2.15 * b, 58.0 - 4.0 * _noise3(a * 3.0, b * 4.0, 8)), grid, grid,
		func(a: float, b: float) -> float: return _torn(a, b, 3, 0.10) if b > 0.12 else 0.0, 0.5, PLATE)
	for i in 7:
		var x := -45.0 + 15.0 * i
		var top := 1.35 + 0.75 * _u()
		var m := 14 if fine else 6
		var p := PackedVector3Array()
		for k in m + 1:
			p.append(on.call(x, lerpf(-0.3, top, float(k) / m), 61.5 - 4.0 * _noise3((x / 92.0 + 0.5) * 3.0, lerpf(0.0, (top + 0.3) / 2.15, float(k) / m) * 4.0, 8)))
		for k in m:
			bar(p[k], p[k + 1], Vector3.RIGHT, 6.0, 1.6)
	for k in 8:
		var th := 0.0 + 0.2 * k
		bar(on.call(-45.0 - 12.0 * _u(), th, 61.0), on.call(45.0 + 14.0 * _u() - (40.0 if k > 5 else 0.0), th, 61.0), Vector3.UP, 1.5, 2.2)
	if fine:
		for k in 4:                                                             # pipes run between the skins and hang out of the tear
			var th := 0.25 + 0.33 * k
			var x := 40.0 + 6.0 * _u()
			var o: Vector3 = on.call(x, th, 60.0)
			tube(PackedVector3Array([on.call(-30.0, th, 60.0), o, o + Vector3(7, -2, -1), o + Vector3(12, -8 - 6 * _u(), -3)]), 1.0, 7, 0.25)


func _decks() -> void:                                                          # three floors of a building, fallen on one corner
	var fr := Basis(Vector3(0.75, 0, 0.66).normalized(), 0.27)
	var at := func(x: float, y: float, z: float) -> Vector3: return fr * Vector3(x, y, z) + Vector3(0, 13.0, 0)
	var grid := 14 if fine else 6
	var there := func(k: int, x: float, z: float) -> bool: return _torn(x / 84.0 + 0.5, z / 60.0 + 0.5, 1 + 3 * k, -0.16 + 0.05 * k) < 0.5
	for k in 4:
		var y := -18.0 + 17.0 * k
		var kk := k
		sheet(func(a: float, b: float) -> Vector3: return at.call((a - 0.5) * 84.0, y - 3.0 * _noise3(a * 2.0, b * 2.0, 8 + kk), (b - 0.5) * 60.0), grid, grid,
			func(a: float, b: float) -> float: return _torn(a, b, 1 + 3 * kk, -0.16 + 0.05 * kk), 2.0, Color(0, 0.12, 0.5) if k < 3 else PLATE)
		for i in 6:
			for j in 4:
				var x := -36.0 + 14.4 * i
				var z := -25.0 + 16.6 * j
				if k == 3 or not there.call(k, x, z):
					continue
				var full: bool = there.call(k + 1, x, z)
				bar(at.call(x, y, z), at.call(x + (0.0 if full else 2.0), y + (16.0 if full else 5.0 + 8.0 * _at(i, j, 20 + k)), z), Vector3.RIGHT, 2.0, 2.0)
				if full and fine:                                               # joists and what is left of the partitions
					bar(at.call(x - 7.0, y + 14.4, z), at.call(x + 7.0, y + 14.4, z), Vector3.UP, 1.0, 1.8)
				if i < 5 and _at(i, j, 30 + k) < 0.45 and there.call(k, x + 14.4, z):
					var h := 15.6 if full and there.call(k + 1, x + 14.4, z) else 3.0 + 6.0 * _at(i, j, 31)
					quad(at.call(x, y, z), at.call(x + 14.4, y, z), at.call(x + 14.4, y + h * (0.5 + 0.5 * _at(i, j, 32)), z), at.call(x, y + h, z), Color(0, 0.1, 0.85))


func _hoop() -> void:                                                           # two trussed ring frames, tied, with plate still on them
	var m := 26 if fine else 11
	var on := func(x: float, th: float, r: float) -> Vector3: return Vector3(x + 5.0 * sin(th * 2.0), sin(th) * r * 1.05 - 6.0, cos(th) * r)
	var far := [2.95, 2.25]
	for f in 2:
		var x := -11.0 + 22.0 * f
		for k in m:
			var a := lerpf(-0.12, far[f], float(k) / m)
			var b := lerpf(-0.12, far[f], float(k + 1) / m)
			bar(on.call(x, a, 52.0), on.call(x, b, 52.0), Vector3.RIGHT, 2.0, 4.0)
			bar(on.call(x, a, 44.0), on.call(x, b, 44.0), Vector3.RIGHT, 2.0, 3.0)
			beam(on.call(x, a, 44.0 if k % 2 else 52.0), on.call(x, b, 52.0 if k % 2 else 44.0), 1.3)
	for k in 9:
		var th := 0.05 + 0.27 * k
		if k in [4, 7]:
			continue
		bar(on.call(-13.0 - 7.0 * _u(), th, 51.0), on.call(13.0 + 9.0 * _u(), th, 51.0), Vector3.UP, 1.6, 2.2)
	for k in 2:
		var o: float = [0.0, 1.15][k]
		var kk := k
		sheet(func(a: float, b: float) -> Vector3: return on.call((a - 0.5) * 30.0, o + 0.75 * b, 54.0), 7 if fine else 3, 10 if fine else 4,
			func(a: float, b: float) -> float: return _torn(a, b, 5 + 3 * kk, 0.0), 0.7, PLATE)


func _duct() -> void:                                                           # a length of corridor, broken open along the top, its floor inside
	var on := func(x: float, th: float, r: float) -> Vector3: return Vector3(x, 14.0 + sin(th) * r + 3.0 * sin(x * 0.045), cos(th) * r + 4.0 * sin(x * 0.03))
	sheet(func(a: float, b: float) -> Vector3: return on.call((a - 0.5) * 104.0, PI * 0.5 + TAU * b, 20.0 - 2.5 * _noise3(a * 6.0, absf(b - 0.5) * 8.0, 8)), 24 if fine else 9, 22 if fine else 9,
		func(a: float, b: float) -> float: return _torn(a, 0.5, 1, 0.02) + 0.35 * smoothstep(0.30, 0.5, absf(b - 0.5)) * _noise3(a * 7.0, 1.0, 5) * 1.6, 0.7, PLATE)
	for i in 9:
		var x := -48.0 + 12.0 * i
		var m := 16 if fine else 8
		var o := 0.9 * _u() - 0.3
		for k in m:
			if i in [2, 5, 6] and k < m / 5:
				continue
			bar(on.call(x, PI * 0.5 + o + TAU * k / m, 21.2), on.call(x, PI * 0.5 + o + TAU * (k + 1) / m, 21.2), Vector3.RIGHT, 1.6, 2.2)
	sheet(func(a: float, b: float) -> Vector3: return on.call((a - 0.5) * 96.0, 0.0, 0.0) + Vector3(0, -7.0, (b - 0.5) * 34.0), 14 if fine else 5, 5 if fine else 2,
		func(a: float, b: float) -> float: return _torn(a, b, 10, 0.03), 1.0, Color(0.4, 0.5, 0))
	for k in 3:
		var r := 1.2 + 0.7 * k
		var p := PackedVector3Array()
		for i in 7:
			p.append(on.call(-58.0 + 17.0 * i - 9.0 * k, 2.4 + 0.3 * k, 16.5))
		tube(p, r, 8 if fine else 4, 0.3)


func _carcass() -> void:                                                        # a keel rearing out of the sand with its ribs on it
	var m := 14 if fine else 7
	var key := func(t: float) -> Vector3: return Vector3(-46.0 + 88.0 * t, -10.0 + 92.0 * pow(t, 1.6), 0.0)
	var p := PackedVector3Array()
	for k in m + 1:
		p.append(key.call(float(k) / m))
	ibeam(p, Vector3(-0.6, 1, 0).normalized(), 5.0, 8.0, 1.5)
	for i in 10:
		var t := 0.06 + 0.1 * i
		var o: Vector3 = key.call(t)
		var f: Vector3 = (key.call(t + 0.02) - key.call(t - 0.02)).normalized()
		var up := Vector3(0, 0, 1).cross(f).normalized() * -1.0
		if up.y < 0.0:
			up = -up
		for side: float in [-1.0, 1.0]:
			var reach := (0.75 + 0.5 * _u()) * (1.0 if i != 6 else 0.45)
			var n0 := 8 if fine else 4
			var last := o
			for k in range(1, n0 + 1):
				var a := reach * 1.9 * k / n0
				var q := o - up * (34.0 * (1.0 - cos(a))) + Vector3(0, 0, side * 32.0 * sin(a))
				bar(last, q, f, 2.6 - 1.2 * k / n0, 2.0)
				last = q
	for side: float in [-1.0, 1.0]:                                             # stringers along the ribs and plate where it held
		for k in 3:
			var a := 0.45 + 0.4 * k
			var from := 0.06 + 0.1 * k
			var q := PackedVector3Array()
			for i in 6:
				var t := from + 0.1 * i
				var f: Vector3 = (key.call(t + 0.02) - key.call(t - 0.02)).normalized()
				var up := Vector3(-f.y, f.x, 0)
				q.append(key.call(t) - up * (34.0 * (1.0 - cos(a))) + Vector3(0, 0, side * 32.0 * sin(a)))
			for i in 5:
				bar(q[i], q[i + 1], Vector3.UP, 1.2, 1.4)
		var s := side
		sheet(func(u: float, w: float) -> Vector3:
				var t := 0.05 + 0.62 * u
				var f: Vector3 = (key.call(t + 0.02) - key.call(t - 0.02)).normalized()
				return key.call(t) - Vector3(-f.y, f.x, 0) * (35.5 * (1.0 - cos(1.7 * w))) + Vector3(0, 0, s * 33.5 * sin(1.7 * w)),
			14 if fine else 6, 9 if fine else 4, func(u: float, w: float) -> float: return _torn(u, w * 0.5 + 0.5 if w > 0.5 else 0.5, 6 + s, 0.10 + 0.16 * u), 0.7, PLATE)


func _tank() -> void:                                                           # a pressure vessel, split, on what is left of its cradle
	var nu := 22 if fine else 9
	sheet(func(a: float, b: float) -> Vector3:
			var th := TAU * a
			var ph := PI * (b - 0.5) * 0.97
			var r := 37.0 - 7.0 * pow(_noise3(cos(th) * 1.6 + 3.0, sin(th) * 1.6 + b * 3.0, 8), 2.0) - 9.0 * exp(-pow((a - 0.62) / 0.09, 2.0) - pow((b - 0.62) / 0.14, 2.0))
			return Vector3(cos(th) * cos(ph) * r, 22.0 + sin(ph) * r * 0.94, sin(th) * cos(ph) * r), nu, nu,
		func(a: float, b: float) -> float: return 0.05 + 0.85 * exp(-pow((a - 0.2) / 0.075, 2.0) - pow((b - 0.62) / 0.22, 2.0)) + 0.32 * _noise3(a * 9.0, b * 9.0, 1), 1.1, PLATE)
	for k in 8:
		var a := TAU * k / 8.0 + 0.2
		var r := Vector3(cos(a), 0, sin(a))
		if k != 5:
			beam(r * 46.0 + Vector3(0, -8, 0), r * 34.0 + Vector3(0, 28.0 if k != 2 else 12.0, 0), 2.6)
		beam(r * 41.0 + Vector3(0, 9, 0), Vector3(cos(a + TAU / 8.0), 0, sin(a + TAU / 8.0)) * 41.0 + Vector3(0, 9, 0), 1.8)
	tube(PackedVector3Array([Vector3(20, 48, 10), Vector3(34, 52, 20), Vector3(44, 44, 26), Vector3(50, 10, 30), Vector3(56, -6, 32)]), 3.0, 10 if fine else 5, 0.6)
	tube(PackedVector3Array([Vector3(0, 50, 0), Vector3(0, 60, 0)]), 6.0, 12 if fine else 6, 1.0)


func _slab() -> void:                                                           # a slab of the valley floor: soil on top, ducts out of its broken edge
	var fr := Basis(Vector3(0.3, 0, 1).normalized(), 0.36)
	var at := func(x: float, y: float, z: float) -> Vector3: return fr * Vector3(x, y, z) + Vector3(0, 11.0, 0)
	var grid := 18 if fine else 7
	var top := func(a: float, b: float) -> float: return _torn(a, b, 1, 0.0)
	sheet(func(a: float, b: float) -> Vector3: return at.call((a - 0.5) * 96.0, 2.0 * _noise3(a * 5.0, b * 5.0, 8), (b - 0.5) * 78.0), grid, grid, top, 2.4, Color(0, 0.85, 0.3))
	sheet(func(a: float, b: float) -> Vector3: return at.call((a - 0.5) * 98.0, -10.0, (b - 0.5) * 80.0), grid, grid,
		func(a: float, b: float) -> float: return _torn(a, b, 1, 0.03) + 0.2 * _noise3(a * 7.0, b * 7.0, 6), 0.8, PLATE)
	for i in 8:
		for j in 7:
			var a := (i + 0.5) / 8.0
			var b := (j + 0.5) / 7.0
			if top.call(a, b) < 0.46:
				bar(at.call((a - 0.5) * 96.0, 0.0, (b - 0.5) * 78.0), at.call((a - 0.5) * 98.0, -10.0, (b - 0.5) * 80.0), Vector3.RIGHT, 1.6, 1.6)
				if i < 7 and top.call(a + 0.125, b) < 0.46:
					bar(at.call((a - 0.5) * 96.0, -5.0, (b - 0.5) * 78.0), at.call((a - 0.375) * 96.0, -5.0, (b - 0.5) * 78.0), Vector3.UP, 0.9, 8.0)
				if fine and _at(i, j, 12) < 0.4:                                  # stubs of walls
					var h := 3.0 + 9.0 * _at(i, j, 13)
					var o := Vector3((a - 0.5) * 96.0, 1.5, (b - 0.5) * 78.0)
					bar(at.call(o.x - 5, o.y + h * 0.5, o.z), at.call(o.x + 5, o.y + h * 0.5, o.z), fr.y, 1.0, h, Color(0, 0.1, 0.85))
					bar(at.call(o.x - 5, o.y + h * 0.3, o.z), at.call(o.x - 5, o.y + h * 0.3, o.z + 8), fr.y, 1.0, h * 0.6, Color(0, 0.1, 0.85))
	for k in 5:
		var z := -30.0 + 15.0 * k
		var x := 38.0 + 6.0 * _u()
		tube(PackedVector3Array([at.call(-20, -5.5, z), at.call(x, -5.5, z), at.call(x + 9, -7, z + 1), at.call(x + 14 + 5 * _u(), -13, z + 2)]), 1.0 + 0.9 * _u(), 8 if fine else 4, 0.3)


func _girder() -> void:                                                         # a lattice girder, one end driven in and its back broken
	var a := Vector3(-44, -14, -6)
	var b := Vector3(6, 47, 3)
	var d := Vector3(52, 3, 14)
	lattice(a, b, Vector3(-0.6, 0.7, 0), 13.0, 13.0, 8 if fine else 5, 2.0)
	lattice(b + Vector3(1, -3, 1), d, Vector3(0.6, 0.7, 0), 13.0, 13.0, 7 if fine else 4, 2.0)
	for k in 5:
		var o := b + Vector3(_u() - 0.5, _u() - 0.5, _u() - 0.5) * 12.0
		beam(o, o + Vector3(4.0 + 8.0 * _u(), 9.0 - 11.0 * _u(), 14.0 * (_u() - 0.5)), 1.2)
	sheet(func(u: float, w: float) -> Vector3: return a.lerp(b, 0.25 + 0.6 * u) + Vector3(-5.6, 5.0, (w - 0.5) * 17.0), 8 if fine else 4, 5 if fine else 2,
		func(u: float, w: float) -> float: return _torn(u, w, 3, 0.04), 0.7, PLATE)


func _pile() -> void:                                                           # what came down together and stayed that way
	var up := func(x: float, z: float) -> float: return 25.0 * exp(-(x * x + z * z) / 1000.0) * (0.7 + 0.6 * _noise3(x * 0.07 + 9.0, z * 0.07 + 9.0, 8)) - 3.0
	sheet(func(a: float, b: float) -> Vector3:
			var x := (a - 0.5) * 88.0
			var z := (b - 0.5) * 88.0
			return Vector3(x, up.call(x, z) - 3.0 + 5.0 * _noise3(a * 9.0, b * 9.0, 7), z), 14 if fine else 6, 14 if fine else 6, func(_a: float, _b: float) -> float: return 0.0, 1.0, Color(0, 0.35, 0), 0.0)
	for k in 46:
		var a := TAU * _u()
		var r := 38.0 * sqrt(_u())
		var x := cos(a) * r
		var z := sin(a) * r
		var o := Vector3(x, up.call(x, z) + 1.5, z)
		var yaw := TAU * _u()
		var pitch := (_u() - 0.4) * 1.1
		var long := 9.0 + 24.0 * pow(_u(), 1.6)
		var f := Vector3(cos(yaw) * cos(pitch), sin(pitch), sin(yaw) * cos(pitch))
		var kind := _u()
		if kind < 0.42:
			ibeam(PackedVector3Array([o - f * long, o, o + f.rotated(Vector3.UP, 0.25 * _u()) * long]), Vector3.UP, 2.4, 3.2, 0.6)
		elif kind < 0.62:
			if fine:
				tube(PackedVector3Array([o - f * long, o + f * long]), 0.9 + 1.4 * _u(), 8, 0.35)
			else:
				beam(o - f * long, o + f * long, 2.4)
		else:
			var s := f.cross(Vector3.UP).normalized()
			var lean := s.rotated(f, (_u() - 0.5) * 1.3)
			var salt := k
			sheet(func(u: float, w: float) -> Vector3: return o + f * (u - 0.5) * long * 1.3 + lean * (w - 0.5) * 17.0 + Vector3(0, 2.2 * sin(u * 5.0 + salt), 0), 6 if fine else 2, 5 if fine else 2,
				func(u: float, w: float) -> float: return _torn(u, w, 10 + salt, -0.03), 0.6, THIN)


# ---- small ----

func _panel() -> void:                                                          # a hull panel, bent, its stringers under it
	var on := func(a: float, b: float) -> Vector3: return Vector3((a - 0.5) * 96.0, 4.0 + 20.0 * pow(absf(a - 0.35) * 1.5, 2.0) + 5.0 * sin(b * 4.0 + a * 2.0), (b - 0.5) * 66.0)
	sheet(on, 14 if fine else 4, 12 if fine else 4, func(a: float, b: float) -> float: return _torn(a, b, 1, -0.06), 1.3, THIN)
	for k in 4:
		var b := 0.14 + 0.24 * k
		var p := PackedVector3Array()
		for i in 6 if fine else 3:
			p.append(on.call(lerpf(0.06, 0.9 + 0.09 * _u(), i / (5.0 if fine else 2.0)), b) - Vector3(0, 3.0, 0))
		for i in p.size() - 1:
			bar(p[i], p[i + 1], Vector3.UP, 1.6, 5.0)


func _beam() -> void:
	var p := PackedVector3Array()
	var m := 7 if fine else 3
	for i in m + 1:
		var t := float(i) / m
		p.append(Vector3((t - 0.5) * 100.0, 5.0 + 16.0 * pow(maxf(0.0, t - 0.45), 1.5) * 2.0, 9.0 * sin(t * 3.0)))
	ibeam(p, Vector3(0, 1, 0.12).normalized(), 9.0, 13.0, 1.8)
	if fine:
		for k in 3:
			bar(p[2 * k] + Vector3(3, -6, 0), p[2 * k] + Vector3(3, 6, 0), Vector3.RIGHT, 8.4, 1.3)


func _pipes() -> void:
	for k in 3:
		var r: float = [7.0, 4.6, 3.0][k]
		var z: float = [-10.0, 6.0, 16.0][k]
		var p := PackedVector3Array([Vector3(-48 + 9 * k, r - 1.5, z), Vector3(-10, r - 1.5, z + 2), Vector3(22, r + 1.0, z - 1), Vector3(38 + 7 * _u(), r + 7.0 * _u(), z + 3)])
		tube(p, r, 12 if fine else 5, 0.9)
		for i in [0, 1]:
			var o := p[i].lerp(p[i + 1], 0.12 + 0.3 * i)
			tube(PackedVector3Array([o, o.lerp(p[i + 1], 0.05)]), r * 1.45, 12 if fine else 5)
	for x: float in [-30.0, 8.0]:
		bar(Vector3(x, 0.5, -22), Vector3(x, 0.5, 24), Vector3.UP, 4.0, 3.0)


func _bottle() -> void:                                                         # a gas bottle with a tear in it
	sheet(func(a: float, b: float) -> Vector3:
			var x := (a - 0.5) * 92.0
			var r := 18.0 * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, absf(x) - 28.0) / 18.0, 2.0))) * (1.0 - 0.22 * _noise3(a * 4.0, absf(b - 0.5) * 6.0, 8))
			return Vector3(x, 12.0 + sin(TAU * b) * r, cos(TAU * b) * r), 18 if fine else 7, 18 if fine else 7,
		func(a: float, b: float) -> float: return 0.9 * exp(-pow((a - 0.6) / 0.10, 2.0) - pow((b - 0.2) / 0.07, 2.0)) + 0.2 * _noise3(a * 12.0, b * 12.0, 2), 1.4, THIN)
	for x: float in [-20.0, 16.0]:
		var m := 14 if fine else 7
		for k in m:
			bar(Vector3(x, 12.0 + sin(TAU * k / m) * 18.6, cos(TAU * k / m) * 18.6), Vector3(x, 12.0 + sin(TAU * (k + 1) / m) * 18.6, cos(TAU * (k + 1) / m) * 18.6), Vector3.RIGHT, 4.0, 1.2)
	tube(PackedVector3Array([Vector3(44, 12, 0), Vector3(54, 13, 0)]), 4.0, 8 if fine else 4, 1.0)


func _truss() -> void:
	lattice(Vector3(-50, 7, -4), Vector3(12, 9, 3), Vector3.UP, 15.0, 17.0, 6 if fine else 4, 2.6)
	lattice(Vector3(11, 10, 3), Vector3(48, 18, 16), Vector3.UP, 15.0, 17.0, 4 if fine else 2, 2.6)


func _crumple() -> void:                                                        # sheet folded up on itself
	sheet(func(a: float, b: float) -> Vector3:
			var x := (a - 0.5) * 84.0
			var z := (b - 0.5) * 74.0
			var fold := absf(fposmod(a * 3.1 + 0.7 * _noise3(a * 3.0, b * 3.0, 7), 1.0) - 0.5) * 2.0
			var cross := absf(fposmod(b * 2.3 + a * 1.1, 1.0) - 0.5) * 2.0
			return Vector3(x * (1.0 - 0.2 * fold), 30.0 * fold * (0.35 + 0.65 * _noise3(a * 4.0, b * 4.0, 8)) + 13.0 * cross - 4.0, z + 12.0 * fold), 20 if fine else 7, 16 if fine else 6,
		func(a: float, b: float) -> float: return _torn(a, b, 1, -0.08), 1.0, THIN)


func _window() -> void:                                                         # a bay of the great windows: mullions, and no glass
	var fr := Basis(Vector3(1, 0, 0.2).normalized(), -0.30)
	var at := func(x: float, z: float) -> Vector3: return fr * Vector3(x, 0, z) + Vector3(0, 9.0 + 5.0 * sin(x * 0.05), 0)
	for k in 5:
		var z := -32.0 + 16.0 * k
		var from := -48.0 + (0.0 if k % 2 == 0 else 20.0 * _u())
		var m := 5 if fine else 2
		for i in m:
			var a := lerpf(from, 46.0 - (26.0 if k == 4 else 0.0), float(i) / m)
			var b := lerpf(from, 46.0 - (26.0 if k == 4 else 0.0), float(i + 1) / m)
			bar(at.call(a, z), at.call(b, z), fr.y, 2.4 if k in [0, 4] else 1.5, 4.5)
	for i in 7:
		var x := -44.0 + 14.6 * i
		bar(at.call(x, -32.0), at.call(x, 32.0 if i < 4 else 15.0), fr.y, 1.6 if i % 3 else 3.0, 4.0)


func _machine() -> void:                                                        # a pump or a motor: casing, flanges, a wheel, stub pipes
	var fr := Basis(Vector3(0.4, 0, 1).normalized(), 0.22)
	var at := func(x: float, y: float, z: float) -> Vector3: return fr * Vector3(x, y, z) + Vector3(0, 6, 0)
	tube(PackedVector3Array([at.call(-30, 14, 0), at.call(16, 14, 0)]), 19.0, 16 if fine else 8, 0.0, THIN)
	for x: float in [-31.0, -8.0, 15.0]:
		tube(PackedVector3Array([at.call(x, 14, 0), at.call(x + 4, 14, 0)]), 23.0, 16 if fine else 8)
	bar(at.call(-38, -9, 0), at.call(34, -9, 0), fr.y, 40.0, 7.0)
	if fine:
		for k in 10:                                                            # cooling fins
			var a := TAU * k / 10.0
			bar(at.call(-26, 14 + 20 * sin(a), 20 * cos(a)), at.call(-9, 14 + 20 * sin(a), 20 * cos(a)), fr * Vector3(0, sin(a), cos(a)), 1.2, 4.0)
	tube(PackedVector3Array([at.call(18, 14, 0), at.call(40, 14, 0)]), 4.0, 8)
	tube(PackedVector3Array([at.call(33, 14, 0), at.call(38, 14, 0)]), 15.0, 16 if fine else 8, 4.0)
	tube(PackedVector3Array([at.call(-20, 30, 0), at.call(-20, 44, 2), at.call(-14, 50, 10), at.call(-10, 49, 22)]), 5.0, 10 if fine else 5, 1.2)


func _cable() -> void:                                                          # cable as it fell, half under the sand
	for k in 4 if fine else 2:
		var p := PackedVector3Array()
		var m := 34 if fine else (7 if bare else 12)
		var turns := 1.6 + 1.5 * _u()
		var o := Vector2(_u() - 0.5, _u() - 0.5) * 24.0
		var ph := TAU * _u()
		for i in m + 1:
			var t := float(i) / m
			var r := 12.0 + 32.0 * t + 5.0 * sin(t * 17.0 + k)
			p.append(Vector3(o.x + cos(ph + t * turns * TAU) * r, 1.0 + 1.6 * k * (1.0 - t) + 3.0 * sin(t * 23.0 + k * 2.0) - 1.5 * t, o.y + sin(ph + t * turns * TAU) * r * 0.8))
		tube(p, 1.9 - 0.3 * k, 6 if fine else 3)


func _hatch() -> void:                                                          # a door in its frame, off its hull
	var fr := Basis(Vector3(1, 0, 0.35).normalized(), 0.24)
	var at := func(x: float, y: float, z: float) -> Vector3: return fr * Vector3(x, y, z) + Vector3(0, 7, 0)
	sheet(func(a: float, b: float) -> Vector3: return at.call((a - 0.5) * 92.0, 3.0 * _noise3(a * 3.0, b * 3.0, 8), (b - 0.5) * 60.0), 9 if fine else 3, 7 if fine else 3,
		func(a: float, b: float) -> float: return _torn(a, b, 1, -0.10), 2.6, THIN, 0.4)
	for z: float in [-24.0, 24.0]:
		bar(at.call(-37, 3.5, z), at.call(37, 3.5, z), fr.y, 5.0, 5.0)
	for x: float in [-37.0, 0.0, 37.0]:
		bar(at.call(x, 3.0, -24), at.call(x, 3.0, 24), fr.y, 5.0, 4.0)
	var m := 12 if fine else 6
	for k in m:                                                                 # its wheel
		bar(at.call(18 + 11 * cos(TAU * k / m), 8, 11 * sin(TAU * k / m)), at.call(18 + 11 * cos(TAU * (k + 1) / m), 8, 11 * sin(TAU * (k + 1) / m)), fr.y, 2.0, 2.0)
	for k in 3:
		bar(at.call(18, 8, 0), at.call(18 + 11 * cos(TAU * k / 3), 8, 11 * sin(TAU * k / 3)), fr.y, 1.6, 1.6)
	bar(at.call(18, 1, 0), at.call(18, 9, 0), Vector3.RIGHT, 3.0, 3.0)


# ---- the ground's own (kf_ground.gdshader: COLOR.r under 1 is rust in the sand, COLOR.g under 1 is bare stone) ----

func _cloth(nu: int, nv: int, pos: Callable, stain: Callable) -> void:
	var p := PackedVector3Array()
	for i in nu + 1:
		for j in nv + 1:
			p.append(pos.call(float(i) / nu, float(j) / nv))
	var m := PackedVector3Array()
	var w := nv + 1
	for i in nu + 1:
		for j in w:
			var a := (p[i * w + mini(j + 1, nv)] - p[i * w + maxi(j - 1, 0)]).cross(p[mini(i + 1, nu) * w + j] - p[maxi(i - 1, 0) * w + j]).normalized()
			m.append(a if a.y > 0.0 else -a)
	for i in nu:
		for j in nv:
			var q := [i * w + j, i * w + j + 1, (i + 1) * w + j + 1, (i + 1) * w + j]
			for t in [[0, 1, 2], [0, 2, 3]]:
				var a: int = q[t[0]]
				var b: int = q[t[1]]
				var d: int = q[t[2]]
				if (p[d] - p[a]).cross(p[b] - p[a]).y < 0.0:                      # clockwise from above, whichever way the grid runs
					var e := b
					b = d
					d = e
				for k in [a, b, d]:
					v.append(p[k])
					n.append(m[k])
					c.append(Color(1.0 - float(stain.call(float(k / w) / nu, float(k % w) / nv)), 1, 1))


func _drift() -> void:                                                          # sand banked on the weather side (-x), a tongue of it downwind; 100 across
	_cloth(20 if fine else 8, 20 if fine else 8, func(a: float, b: float) -> Vector3:
			var x := (a - 0.40) * 220.0
			var z := (b - 0.5) * 150.0
			var e := minf(minf(a, 1.0 - a), minf(b, 1.0 - b)) * 2.0
			var body := exp(-pow((x + 18.0) / 30.0, 2.0) - pow(z / 40.0, 2.0)) * 13.0 + exp(-pow((x - 45.0) / 45.0, 2.0) - pow(z / (26.0 - 0.10 * x), 2.0)) * 8.0
			return Vector3(x, body * (0.75 + 0.5 * _noise3(a * 5.0, b * 5.0, 1)) - 3.0 + 1.4 * smoothstep(0.0, 0.3, e), z),
		func(a: float, b: float) -> float:
			var x := (a - 0.40) * 2.2
			var z := (b - 0.5) * 1.5
			return 0.85 * exp(-(x * x + z * z) / 0.16) * (0.5 + 0.8 * _noise3(a * 11.0, b * 11.0, 2)))


func _scar() -> void:                                                           # the way it came (from -x): two worn banks and the heap it stopped against
	_cloth(36 if fine else 16, 18 if fine else 9, func(a: float, b: float) -> Vector3:
			var x := -330.0 + 400.0 * a
			var z := (b - 0.5) * 150.0
			var bank := exp(-pow((absf(z) - 40.0 - 5.0 * sin(x * 0.03)) / 12.0, 2.0)) * smoothstep(-320.0, -120.0, x) * (1.0 - smoothstep(20.0, 60.0, x)) * 9.0
			var heap := exp(-pow((x - 38.0) / 16.0, 2.0) - pow(z / 42.0, 2.0)) * 13.0
			var e := minf(minf(a, 1.0 - a), minf(b, 1.0 - b)) * 2.0
			return Vector3(x, (bank + heap) * (0.6 + 0.8 * _noise3(a * 14.0, b * 6.0, 1)) - 3.0 + 1.2 * smoothstep(0.0, 0.2, e), z),
		func(a: float, b: float) -> float:
			var z := (b - 0.5) * 2.0
			return 0.7 * smoothstep(0.1, 0.9, a) * exp(-z * z / 0.12) * (0.4 + _noise3(a * 22.0, b * 9.0, 2)))


func _stone() -> void:                                                          # rounded and flat, shaded smooth
	var p := func(i: int, j: int) -> Vector3:
		var th := TAU * (i % 9) / 9.0
		var ph := PI * (j / 6.0 - 0.5)
		var r := 50.0 * (0.80 + 0.35 * _at(i % 9 if j % 6 != 0 else 0, j / 2, 1))
		return Vector3(cos(th) * cos(ph) * r, 9.0 + sin(ph) * r * 0.45, sin(th) * cos(ph) * r * 0.75)
	for i in 9:
		for j in 6:
			var q := [p.call(i, j), p.call(i + 1, j), p.call(i + 1, j + 1), p.call(i, j + 1)]
			var m := q.map(func(a: Vector3) -> Vector3: return Vector3(a.x, (a.y - 9.0) * 3.5, a.z * 1.6).normalized())
			tri(q[0], q[1], q[2], m[0], m[1], m[2], Color(1, 0, 1))
			tri(q[0], q[2], q[3], m[0], m[2], m[3], Color(1, 0, 1))
