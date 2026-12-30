extends RefCounted
## THE TWELVE DOORS (2026-12-29): at the outer end of either of the two great gardens by the lake (cd_quarters.gd) stands a house without a wall: a floor as high as a man's belt, twelve
## painted columns, three roofs of glazed tile one over the other and a spire on the last, a bench along either side. The town calls the gaps doors. The water of the garden begins in it: it wells up in the
## middle of the floor, runs along it in a channel, and falls out at the front into the canal, over a wall in which there is a hole for a lamp under every hand's breadth of it. In the
## garden behind such a wall one has put flowers in the holes by day and lamps by night for as long as anybody remembers.
## Both are the same house, turned round; only their colours have been exchanged with those of the garden walls before them.
##
## In its own axes: x from the garden's wall outwards, z across, y as the world's. Off switch: KFxSwitch "cd_baradari".
const Cd := preload("res://citadel/cd_kit.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Parts := preload("res://citadel/cd_parts.gd")

const BACK := 9.0          # where its floor ends, towards the street
const HALF := 4.2          # half its breadth
const STAGE := 1.5         # half of what juts out over the water
const RUN := 0.31
const TALL := 3.10         # a column
const PALE := "cu.#a89f8e"
## [the roofs, the columns, the beams, the ceiling's fields, silk, the front's lime]
const DRESS := [
	["bara.teal", "lq.#642722", "lq.#23505a", "lac.gold", "6e2430", "pt.#12767c"],
	["bara.amber", "lq.#1d4a52", "lq.#6e2c25", "lac.gold", "a8772f", "pt.#a8604f"]]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## where a point of it lies in the world
static func out(at: Vector2, s: float, x: float, zz: float) -> Vector2:
	return at + v2(x, zz) * s


static func g(at: Vector2, s: float, x: float, zz: float) -> float:
	var w := out(at, s, x, zz)
	return Ground.town(w.x, w.y)


static func floor_y(at: Vector2, s: float) -> float:
	var y := -INF
	for x: float in [0.0, BACK]:
		for zz: float in [-HALF, HALF]:
			y = maxf(y, g(at, s, x, zz))
	return y + 0.70


## how many risers on either hand, and where the floor begins behind them
static func risers(at: Vector2, s: float, t: float) -> int:
	return maxi(2, ceili((floor_y(at, s) - g(at, s, 0.2, t * 2.42)) / 0.172))


static func front(at: Vector2, s: float) -> float:
	return 0.35 + (maxi(risers(at, s, 1.0), risers(at, s, -1.0)) - 1) * RUN


## at: where the garden's wall crosses its axis; s: which way is outwards (1: east); yc: how high the canal lies before it
static func build(z: Node3D, k: Cd, f: Flow, gr: Object, at: Vector2, s: float, yc: float, which: int) -> void:
	if not KFxSwitch.on("cd_baradari"):
		return
	var Y := floor_y(at, s)
	var D: Array = DRESS[which]
	k.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(at.x, 0, at.y)))
	_base(k, at, s, Y, yc, D)
	_hall(k, at, s, Y, D, which)
	_roof(k, at, s, Y, D)
	k.pop()
	_water(z, k, f, gr, at, s, Y, yc)
	if z != null:
		var F := front(at, s)
		var P := func(x: float, y: float, zz: float) -> Vector3:
			var w := out(at, s, x, zz)
			return Vector3(w.x, y, w.y)
		z.prop("xanadu_court_nard_table", P.call((F + BACK) * 0.5 + 0.2, Y + 0.012, 2.10), PI * 0.5)
		z.thing({"id": "land.doors", "p": P.call(F + 0.3, Y + 1.5, -1.35), "kind": "look", "reach": 4.5})
		z.thing({"id": "land.holes", "p": P.call(0.05, Y - 0.35, 0.0), "kind": "look", "reach": 3.6})
		z.thing({"id": "land.mat", "p": P.call(BACK - 1.6, Y + 0.6, -3.6), "kind": "sit", "reach": 2.0})
		var m := out(at, s, (F + BACK) * 0.5, 0.0)
		z.call("omni", Vector3(m.x, Y + 2.5, m.y), Color(1.0, 0.79, 0.52), 1.7, 9.5, {"role": "soon", "by": 0.0, "nogi": true, "spec": 0.0})


# ------------------------------------------------------------------ what it stands on
static func _base(k: Cd, at: Vector2, s: float, Y: float, yc: float, D: Array) -> void:
	var F := front(at, s)
	var low := INF
	for x: float in [0.0, BACK]:
		for zz: float in [-HALF, HALF]:
			low = minf(low, g(at, s, x, zz))
	low -= 0.5
	var lime: String = D[5]
	for t: float in [-1.0, 1.0]:      # (before either stair a floor of stone that lies as the ground lies, as far as the garden's walk)
		var F4: Array = [v2(-1.05, t * 1.54), v2(0.37, t * 1.54), v2(0.37, t * 3.36), v2(-1.05, t * 3.36)]
		var T := PackedVector3Array()
		for p: Vector2 in F4:
			T.append(Vector3(p.x, g(at, s, p.x, p.y) + 0.035, p.y))
		k.quad(PALE, T[0], T[1], T[2], T[3], Vector3.UP)
		var side := Vector3(0, -0.20, 0)
		k.quad(PALE, T[0] + side, T[3] + side, T[3], T[0], Vector3.LEFT)
		k.quad(PALE, T[3] + side, T[2] + side, T[2], T[3], Vector3(0, 0, t))
	# its walls: field stone, lime, a line of tile, and the edge of the marble
	for e: Array in [[v2(F, -HALF), v2(BACK, -HALF), Vector3.FORWARD], [v2(BACK, -HALF), v2(BACK, HALF), Vector3.RIGHT], [v2(BACK, HALF), v2(F, HALF), Vector3.BACK],
			[v2(F, HALF), v2(F, 3.30), Vector3.LEFT], [v2(F, -3.30), v2(F, -HALF), Vector3.LEFT], [v2(F, STAGE), v2(0.10, STAGE), Vector3.BACK], [v2(0.10, -STAGE), v2(F, -STAGE), Vector3.FORWARD]]:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		for q: Array in [[low, Y - 0.62, PALE], [Y - 0.62, Y - 0.27, lime], [Y - 0.27, Y - 0.09, "kash"]]:
			k.quad(q[2], Vector3(a.x, q[0], a.y), Vector3(b.x, q[0], b.y), Vector3(b.x, q[1], b.y), Vector3(a.x, q[1], a.y), e[2])
	for q: Array in [[F - 0.06, -HALF - 0.06, BACK + 0.06, HALF + 0.06], [0.02, -STAGE - 0.06, F, STAGE + 0.06]]:
		for r: Array in [[q[0], q[1], q[2], float(q[1]) + 0.10], [q[0], float(q[3]) - 0.10, q[2], q[3]]]:
			k.bx("cal", r[0], Y - 0.09, r[1], r[2], Y + 0.002, r[3], 0.018, "")
	k.bx("cal", BACK - 0.04, Y - 0.09, -HALF - 0.06, BACK + 0.06, Y + 0.002, HALF + 0.06, 0.018, "")
	for t: float in [-1.0, 1.0]:      # (and at the front, on either hand of the lip)
		k.bx("cal", 0.02, Y - 0.09, minf(t * 0.98, t * (STAGE - 0.03)), 0.14, Y + 0.002, maxf(t * 0.98, t * (STAGE - 0.03)), 0.018, "")
	for t: float in [-1.0, 1.0]:
		k.bx("cal", F - 0.06, Y - 0.09, minf(t * 3.30, t * (HALF + 0.06)), F + 0.04, Y + 0.002, maxf(t * 3.30, t * (HALF + 0.06)), 0.018, "")
	k.sol_box(F, low, -HALF, BACK, Y, HALF)
	k.sol_box(0.10, low, -STAGE, F, Y, STAGE)
	# steps on either hand of the water, each between two cheeks
	for t: float in [-1.0, 1.0]:
		var n := risers(at, s, t)
		var y0 := g(at, s, 0.2, t * 2.42)
		var x0 := F - (n - 1) * RUN
		var za := minf(t * STAGE, t * 3.30)
		var zb := maxf(t * STAGE, t * 3.30)
		for i in n - 1:
			var y := y0 + (i + 1) * (Y - y0) / n
			k.bx("step.w", x0 + i * RUN - 0.025, y - 0.06, za, x0 + (i + 1) * RUN + 0.01, y, zb, 0.012, "")
			k.bx("kash", x0 + i * RUN, y - 0.30, za, x0 + (i + 1) * RUN, y - 0.055, zb, 0.0, "tb")
			k.sol_box(x0 + i * RUN - 0.025, y0 - 0.5, za, F + 0.01, y, zb)
		var last := (Y - y0) / n      # (the last riser is the floor's own)
		k.bx("kash", F, Y - last - 0.02, za, F + 0.03, Y - 0.055, zb, 0.0, "tb")
		k.bx("cal", F - 0.025, Y - 0.06, za, F + 0.05, Y + 0.002, zb, 0.012, "")
		var c := t * 3.42
		var P := [v2(x0 - 0.16, y0 - 0.45), v2(x0 - 0.16, y0 + 0.20), v2(x0 + 0.14, y0 + 0.26), v2(F + 0.02, Y + 0.10), v2(F + 0.02, y0 - 0.45)]
		var hull := PackedVector3Array()
		for w: float in [-0.12, 0.12]:
			var side := PackedVector3Array()
			for p: Vector2 in P:
				side.append(Vector3(p.x, p.y, c + w))
				hull.append(side[-1])
			k.face(lime, side, Vector3(0, 0, signf(w)))
		for i in 3:
			var a: Vector2 = P[i]
			var b: Vector2 = P[i + 1]
			var up := v2(-(b.y - a.y), b.x - a.x).normalized()
			k.quad("cal", Vector3(a.x, a.y, c - 0.15), Vector3(a.x, a.y, c + 0.15), Vector3(b.x, b.y, c + 0.15), Vector3(b.x, b.y, c - 0.15), Vector3(up.x, up.y, 0))
		k.sol_hull(hull)
	# the front: under the lip the holes for the lamps, seven in a row
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(0.10, 0, 0)))
	var rows := clampi(floori((Y - 0.27 - yc - 0.03) / 0.41), 1, 3)
	var holes: Array = []
	var nm := _hole(k, lime)
	for r in rows:
		for i in 5:
			var p := v2((i - 2) * 0.36, Y - 0.27 - 0.41 * (r + 1) + 0.02)
			holes.append(Cd.moved(Cd.outline("persian", 0.25, 0.33, 6), p))
			k.put(nm, Transform3D(Basis.IDENTITY, Vector3(p.x, p.y, 0)))
	k.skin("cal", -STAGE, STAGE, low, Y - 0.27, holes)
	k.skin("kash", -STAGE, STAGE, Y - 0.27, Y - 0.09)
	k.pop()


## one hole: round behind and in the house's colour, a cup of oil in it
static func _hole(k: Cd, lime: String) -> String:
	var nm := "bara_hole_" + lime
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	p.niche({"s": 0.0, "w": 0.25, "h": 0.33, "head": "persian", "n": 6, "orders": [], "rev": "cal"}, {"back": lime, "deep": 0.05, "tiers": 2, "cells": 4, "edge": "gilt", "floor": "cal"})
	Parts.oil_cup(p, Vector3(0, 0.070, -0.080), 0.85, "g.oil", "brass")
	return nm


# ------------------------------------------------------------------ the floor, the columns, the benches
static func posts(at: Vector2, s: float) -> Array:
	var xs := []
	var F := front(at, s)
	for i in 4:
		xs.append(lerpf(F + 0.42, BACK - 0.45, i / 3.0))
	return xs


static func _pool(at: Vector2, s: float) -> PackedVector2Array:
	var F := front(at, s)
	var c := v2((F + BACK) * 0.5, 0.0)
	var ring := Cd.moved(Cd.fluted(0.92, 8, 0.10, 0.0, 5, true), c)
	var run := PackedVector2Array([v2(c.x, -0.22), v2(c.x, 0.22), v2(1.05, 0.22), v2(0.42, 0.92), v2(-0.42, 0.92), v2(-0.42, -0.92), v2(0.42, -0.92), v2(1.05, -0.22)])
	return Geometry2D.merge_polygons(ring, run)[0]


static func _hall(k: Cd, at: Vector2, s: float, Y: float, D: Array, which: int) -> void:
	var F := front(at, s)
	var W := _pool(at, s)
	var P := PackedVector2Array([v2(0.10, -STAGE), v2(F, -STAGE), v2(F, -HALF), v2(BACK, -HALF), v2(BACK, HALF), v2(F, HALF), v2(F, STAGE), v2(0.10, STAGE)])
	for part: PackedVector2Array in Geometry2D.clip_polygons(P, W):
		k.flat("laid.cal", part, Y)
	for part: PackedVector2Array in Geometry2D.clip_polygons(Cd.grow(W, 0.13, true), W):      # (a line of dark green along the water)
		for q: PackedVector2Array in Geometry2D.intersect_polygons(part, P):
			k.flat("serp", q, Y + 0.0025)
	var turn := signf(Cd.area2(W))
	for i in W.size():
		var a := W[i]
		var b := W[(i + 1) % W.size()]
		if a.x < 0.0 and b.x < 0.0:
			continue
		var n := (b - a).orthogonal().normalized() * turn
		if Geometry2D.is_point_in_polygon((a + b) * 0.5 + n * 0.01, W) == false:
			n = -n
		k.quad("cal", Vector3(a.x, Y - 0.17, a.y), Vector3(b.x, Y - 0.17, b.y), Vector3(b.x, Y, b.y), Vector3(a.x, Y, a.y), Vector3(n.x, 0, n.y))
	k.flat("cal", W, Y - 0.155)
	k.bx("cal", -0.42, Y - 0.26, -1.02, 0.12, Y - 0.155, 1.02, 0.03, "e")      # the lip
	for t: float in [-1.0, 1.0]:
		k.bx("cal", -0.42, Y - 0.20, minf(t * 0.92, t * 1.02), 0.12, Y - 0.02, maxf(t * 0.92, t * 1.02), 0.02, "e")
	# columns
	var xs := posts(at, s)
	var col := k.column("talar", TALL, 0.105, {"key": D[1], "gold": "gilt", "base": "cal", "cap": 0.25, "cells": [D[2], "lac.gold", D[1]], "abacus": D[1], "tiers": 3, "name": "bara%d" % which})
	var arm := _bracket(k, D[2])
	for i in 4:
		for zz: float in [-3.86, -1.35, 1.35, 3.86]:
			if i in [1, 2] and absf(zz) < 2.0:
				continue
			k.put(col, Transform3D(Basis.IDENTITY, Vector3(xs[i], Y, zz)))
			for q in 2:
				k.put(arm, Transform3D(Basis(Vector3.UP, PI * 0.5 * q), Vector3(xs[i], Y + TALL, zz)))
	# the beams, and between them the ceiling in fields
	var top := Y + TALL + 0.10
	for zz: float in [-3.86, 3.86]:
		k.bx(D[2], float(xs[0]) - 0.34, top, zz - 0.13, float(xs[3]) + 0.34, top + 0.27, zz + 0.13, 0.015, "")
	for i in 4:
		k.bx(D[2], float(xs[i]) - 0.13, top + 0.002, -4.18, float(xs[i]) + 0.13, top + 0.272, 4.18, 0.015, "")
	for zz: float in [-1.35, 1.35]:
		k.bx(D[1], float(xs[0]), top + 0.06, zz - 0.10, float(xs[3]), top + 0.274, zz + 0.10, 0.012, "")
	var field := _field(k, D)
	var nx := 9
	var nz := 12
	var w := (float(xs[3]) - float(xs[0])) / nx
	var d := 7.72 / nz
	for i in nx:
		for j in nz:
			k.put(field, Transform3D(Basis.from_scale(Vector3(w / 0.6, 1.0, d / 0.6)), Vector3(float(xs[0]) + (i + 0.5) * w, top + 0.20, -3.86 + (j + 0.5) * d)))
	# benches along both sides, with what one sits on
	for t: float in [-1.0, 1.0]:
		var x0: float = float(xs[0]) + 0.30
		var x1: float = float(xs[3]) - 0.02
		var za := minf(t * 3.42, t * 3.98)
		var zb := maxf(t * 3.42, t * 3.98)
		k.bx("cal", x0, Y + 0.36, za - 0.03, x1, Y + 0.43, zb + 0.03, 0.014, "")
		k.bx(D[5], x0 + 0.05, Y, za + 0.03, x1 - 0.05, Y + 0.20, zb - 0.03, 0.0, "tb")
		k.bx("kash", x0 + 0.05, Y + 0.20, za + 0.028, x1 - 0.05, Y + 0.36, zb - 0.028, 0.0, "tb")
		k.sol_box(x0, Y, za - 0.03, x1, Y + 0.45, zb + 0.03)
		var silk: String = ["ab.red", "ab.gold"][which] if t > 0.0 else ["ab.green", "ab.blue"][which]
		k.bx(silk, x0 + 0.04, Y + 0.43, za + 0.02, x1 - 0.04, Y + 0.525, zb - 0.02, 0.035, "b")
		var n := 4
		for i in n:
			var c := lerpf(x0 + 0.72, x1 - 0.72, float(i) / (n - 1))
			k.put(Parts.bolster(k, ["ab.blue", "ab.red", "ab.green", "ab.gold"][(i + which + (2 if t > 0.0 else 0)) % 4], 0.115, 0.98, "wo.#5b4a36"), Transform3D(Basis(Vector3.UP, 0.05 * sin(i * 3.1 + which)), Vector3(c, Y + 0.525, zb - 0.15 if t > 0.0 else za + 0.15)))
	for t: float in [-1.0, 1.0]:
		k.put(Parts.rug(k, ["rg.andes", "rg.river"][which], 1.7, 2.9), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3((F + BACK) * 0.5 + 0.2, Y + 0.004, t * 2.10)))
	# silk blinds under the beams: let down where the afternoon comes in, rolled up everywhere else
	var sun := -s
	for i in 3:
		for t: float in [-1.0, 1.0]:
			_blind(k, Vector3((float(xs[i]) + float(xs[i + 1])) * 0.5, top - 0.02, t * 3.90), 0.0, float(xs[i + 1]) - float(xs[i]) - 0.36, D[4], ([1.35, 1.75, 0.0][i] as float) if t == sun else 0.0, i)
	for zz: float in [-2.6, 2.6]:
		_blind(k, Vector3(float(xs[3]) + 0.02, top - 0.02, zz), PI * 0.5, 2.1, D[4], 0.0, 5)
	k.put(Parts.hoop_lamp(k, 0.62, 9, 0.95, "copp.k", "g.oil"), Transform3D(Basis.IDENTITY, Vector3((F + BACK) * 0.5, top + 0.05, 0)))


## a scrolled arm on either side of a column's head, under the beam; along x
static func _bracket(k: Cd, key: String) -> String:
	var nm := "bara_arm_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 90.0)
	var half := [[0.0, -0.20], [0.20, -0.19], [0.30, -0.15], [0.36, -0.09], [0.45, -0.10], [0.53, -0.06], [0.58, 0.0], [0.60, 0.05], [0.60, 0.10]]
	var l := PackedVector2Array()
	for q: Array in half:
		l.append(v2(q[0], -float(q[1])))
	for i in range(half.size() - 1, 0, -1):
		l.append(v2(-float(half[i][0]), -float(half[i][1])))
	if Cd.area2(l) * Cd.area2(Cd.ring(8, 1.0)) < 0.0:
		l.reverse()
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.prism(key, l, -0.055, 0.055, {"bot": true})
	p.pop()
	for t: float in [-1.0, 1.0]:      # (its scroll, gilt)
		p.lathe_z("gilt", Vector3(t * 0.47, -0.012, 0.055), 0.034, 0.008, 10, false)
		p.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		p.lathe_z("gilt", Vector3(t * 0.47, -0.012, 0.055), 0.034, 0.008, 10, false)
		p.pop()
	return nm


## a field of the ceiling, .6 square, seen from below: three frames one in the other, and a lotus
static func _field(k: Cd, D: Array) -> String:
	var nm := "bara_field_" + str(D[1])
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var r := [0.30, 0.255, 0.255, 0.205, 0.205]
	var y := [0.0, 0.0, 0.055, 0.055, 0.105]
	for i in 4:
		var a := Cd.rect2(-float(r[i]), -float(r[i]), float(r[i]), float(r[i]))
		var b := Cd.rect2(-float(r[i + 1]), -float(r[i + 1]), float(r[i + 1]), float(r[i + 1]))
		var key: String = [D[2], "gilt", D[1], "gilt"][i]
		if i % 2 == 0:
			p.band(key, a, b, y[i], false)
		else:
			for e in 4:
				var u := a[e]
				var v := a[(e + 1) % 4]
				var n := -(u + v).normalized()
				p.quad(key, Vector3(u.x, y[i], u.y), Vector3(v.x, y[i], v.y), Vector3(v.x, y[i + 1], v.y), Vector3(u.x, y[i + 1], u.y), Vector3(n.x, 0, n.y))
	p.flat(D[3], Cd.rect2(-0.205, -0.205, 0.205, 0.205), 0.105, false)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, 0.104, 0)))
	p.loft(D[1], [[Cd.fluted(0.150, 8, 0.26, 0.0, 4, true), 0.0], [Cd.fluted(0.105, 8, 0.24, 0.0, 4, true), 0.018], [Cd.fluted(0.040, 8, 0.0, 0.0, 4, true), 0.030]])
	p.lathe("gilt", PackedVector2Array([v2(0.038, 0.026), v2(0.030, 0.045), v2(0.0, 0.052)]), 10)
	p.pop()
	return nm


## a blind of thin silk w wide on its pole, `down` metres of it let out, the rest on the roll. Along x (turned by yaw)
static func _blind(k: Cd, at: Vector3, yaw: float, w: float, dye: String, down: float, j: int) -> void:
	k.push(Transform3D(Basis(Vector3.UP, yaw), at))
	var r := 0.052 if down > 0.0 else 0.078
	k.tube("da.#" + dye, PackedVector3Array([Vector3(-w * 0.5, -r - 0.03, 0), Vector3(0, -r - 0.045, 0), Vector3(w * 0.5, -r - 0.03, 0)]), [r * 0.94, r, r * 0.94], 12, true)
	for x: float in [-0.36, 0.36]:
		k.tube("wo.#54201a", PackedVector3Array([Vector3(x * w, 0.03, 0.0), Vector3(x * w, -r - 0.03, r + 0.012), Vector3(x * w, -2.0 * r - 0.05, 0.0), Vector3(x * w, -r - 0.03, -r - 0.012), Vector3(x * w, 0.03, 0.0)]), 0.010, 5)
	if down > 0.0:
		Parts.cloth(k, "dr.#" + dye, w, down, 14, 14, func(u: float, t: float) -> Vector3:
			return Vector3((u - 0.5) * w, -r - 0.04 - t * down, -r + 0.026 * sin(u * 9.0 + j) * t + 0.012 * sin(u * 23.0 + j * 2.0) * t))
		k.tube("lq.#3a1c14", PackedVector3Array([Vector3(-w * 0.5 - 0.03, -r - 0.05 - down, -r), Vector3(w * 0.5 + 0.03, -r - 0.05 - down, -r)]), 0.014, 7, true)
	k.pop()


# ------------------------------------------------------------------ two roofs
static func _roof(k: Cd, at: Vector2, s: float, Y: float, D: Array) -> void:
	var xs := posts(at, s)
	var cx := (float(xs[0]) + float(xs[3])) * 0.5
	var hx := (float(xs[3]) - float(xs[0])) * 0.5
	var y := Y + TALL + 0.37
	var key: String = D[0]
	k.push(Transform3D(Basis.IDENTITY, Vector3(cx, 0, 0)))
	var E := v2(hx + 1.30, 3.86 + 1.30)
	var rect := func(h: Vector2) -> PackedVector2Array: return Cd.rect2(-h.x, -h.y, h.x, h.y)
	# rafters and boards under the wide eaves
	k.band("wd.#6b5038", rect.call(E - v2(0.05, 0.05)), rect.call(v2(hx - 0.1, 3.76)), y + 0.075, false)
	var raft := _rafter(k, D[1])
	for side: float in [-1.0, 1.0]:
		var n := roundi(E.y * 2.0 / 0.46)
		for i in n:
			k.put(raft, Transform3D(Basis(Vector3.UP, 0.0 if side > 0.0 else PI), Vector3(side * hx, y, lerpf(-E.y + 0.16, E.y - 0.16, float(i) / (n - 1)))))
		n = roundi(E.x * 2.0 / 0.46)
		for i in n:
			k.put(raft, Transform3D(Basis(Vector3.UP, -PI * 0.5 * side), Vector3(lerpf(-E.x + 0.16, E.x - 0.16, float(i) / (n - 1)), y, side * 3.86)))
	k.taper("kash", rect.call(E), y + 0.03, rect.call(E), y + 0.19, {"top": false, "bot": false})
	k.taper("gilt", rect.call(E + v2(0.03, 0.03)), y + 0.19, rect.call(E + v2(0.03, 0.03)), y + 0.225, {"top": false, "bot": true})
	var L := v2(1.55, 1.95)
	_hat(k, key, E + v2(0.06, 0.06), y + 0.225, L + v2(0.10, 0.10), y + 1.66)
	# the lantern: small arches of wood before alabaster, lit from within after dark
	var y1 := y + 1.56
	k.taper(D[2], rect.call(L + v2(0.06, 0.06)), y1, rect.call(L + v2(0.06, 0.06)), y1 + 0.20, {"top": true, "bot": false})
	_arches(k, D, L, y1 + 0.20, 0.66)
	var U := L + v2(0.80, 0.80)
	_eaves(k, D, raft, U, L, y1 + 0.92)
	var M := v2(0.62, 0.80)
	_hat(k, key, U + v2(0.05, 0.05), y1 + 1.07, M + v2(0.07, 0.07), y1 + 2.16)
	# and once more, no wider than a pigeon house: that is what it is
	var y2 := y1 + 2.10
	k.taper(D[2], rect.call(M + v2(0.04, 0.04)), y2, rect.call(M + v2(0.04, 0.04)), y2 + 0.12, {"top": true, "bot": false})
	_arches(k, D, M, y2 + 0.12, 0.42)
	var V := M + v2(0.44, 0.44)
	_eaves(k, D, "", V, M, y2 + 0.58)
	_hat(k, key, V + v2(0.04, 0.04), y2 + 0.70, v2(0.09, 0.09), y2 + 1.62)
	k.lathe_at("gilt", v2(0, 0), PackedVector2Array([v2(0.17, y2 + 1.52), v2(0.18, y2 + 1.56), v2(0.12, y2 + 1.64), v2(0.075, y2 + 1.70), v2(0.05, y2 + 1.80), v2(0.105, y2 + 1.88), v2(0.125, y2 + 1.95), v2(0.105, y2 + 2.02), v2(0.04, y2 + 2.09), v2(0.032, y2 + 2.17),
		v2(0.075, y2 + 2.23), v2(0.088, y2 + 2.28), v2(0.075, y2 + 2.33), v2(0.026, y2 + 2.39), v2(0.021, y2 + 2.47), v2(0.050, y2 + 2.51), v2(0.058, y2 + 2.55), v2(0.048, y2 + 2.59), v2(0.014, y2 + 2.66), v2(0.0, y2 + 3.02)]), 14)
	var bell := _bell(k)      # a bell under each corner: there is always some wind off the lake
	for q: Array in [[E, y + 0.03], [U, y1 + 0.92]]:
		for a: float in [-1.0, 1.0]:
			for b: float in [-1.0, 1.0]:
				k.put(bell, Transform3D(Basis.IDENTITY, Vector3(a * ((q[0] as Vector2).x - 0.05), q[1], b * ((q[0] as Vector2).y - 0.05))))
	k.pop()


## boards and rafters under an upper roof's eaves, and its edge in tile: from the wall W to the edge E, the boards at y + .05
static func _eaves(k: Cd, D: Array, raft: String, E: Vector2, W: Vector2, y: float) -> void:
	k.band("wd.#6b5038", Cd.rect2(-E.x + 0.04, -E.y + 0.04, E.x - 0.04, E.y - 0.04), Cd.rect2(-W.x + 0.1, -W.y + 0.1, W.x - 0.1, W.y - 0.1), y + 0.05, false)
	k.taper(D[2], Cd.rect2(-W.x - 0.05, -W.y - 0.05, W.x + 0.05, W.y + 0.05), y - 0.06, Cd.rect2(-W.x - 0.05, -W.y - 0.05, W.x + 0.05, W.y + 0.05), y + 0.05, {"top": false, "bot": true})
	k.taper("kash", Cd.rect2(-E.x, -E.y, E.x, E.y), y, Cd.rect2(-E.x, -E.y, E.x, E.y), y + 0.12, {"top": false, "bot": false})
	k.taper("gilt", Cd.rect2(-E.x - 0.025, -E.y - 0.025, E.x + 0.025, E.y + 0.025), y + 0.12, Cd.rect2(-E.x - 0.025, -E.y - 0.025, E.x + 0.025, E.y + 0.025), y + 0.15, {"top": false, "bot": true})
	if raft == "":
		return
	var by := (E.x - W.x) / 1.16
	for side: float in [-1.0, 1.0]:
		for a: Array in [[W.x, E.y, 0.0], [W.y, E.x, 1.0]]:
			var n := roundi(float(a[1]) * 2.0 / 0.42)
			for i in n:
				var u := lerpf(-float(a[1]) + 0.12, float(a[1]) - 0.12, float(i) / (n - 1))
				var yaw := (0.0 if side > 0.0 else PI) if float(a[2]) == 0.0 else -PI * 0.5 * side
				var at := Vector3(side * float(a[0]), y - 0.02, u) if float(a[2]) == 0.0 else Vector3(u, y - 0.02, side * float(a[0]))
				k.put(raft, Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(by, 0.9, 0.9)), at))


## a wall of small arches cut out of board, h high round the rectangle W (half), before a skin of alabaster
static func _arches(k: Cd, D: Array, W: Vector2, y: float, h: float) -> void:
	k.taper("gl.alab", Cd.rect2(-W.x + 0.05, -W.y + 0.05, W.x - 0.05, W.y - 0.05), y, Cd.rect2(-W.x + 0.05, -W.y + 0.05, W.x - 0.05, W.y - 0.05), y + h, {"top": false, "bot": false})
	for j in 4:
		var w: float = W.x if j % 2 == 0 else W.y
		var d: float = W.y if j % 2 == 0 else W.x
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * j), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(0, y, d)))
		var n := maxi(3, roundi(w * 2.0 / 0.40))
		var s := w * 2.0 / n
		var holes: Array = []
		for i in n:
			var l := Cd.moved(Cd.outline("persian", s * 0.74, h * 0.84, 6), v2(-w + s * (i + 0.5), h * 0.055))
			holes.append(l)
			for e in l.size():
				var a := l[e]
				var b := l[(e + 1) % l.size()]
				var m := v2(-w + s * (i + 0.5), h * 0.4) - (a + b) * 0.5
				k.quad("gilt", Vector3(a.x, a.y, -0.028), Vector3(b.x, b.y, -0.028), Vector3(b.x, b.y, 0.0), Vector3(a.x, a.y, 0.0), Vector3(m.x, m.y, 0).normalized())
		k.skin(D[1], -w, w, 0.0, h, holes)
		k.pop()


## a roof of four straight slopes, from the rectangle E (half) at y0 to L at y1; a rib of round tiles down each corner, with a ball at its end
static func _hat(k: Cd, key: String, E: Vector2, y0: float, L: Vector2, y1: float) -> void:
	k.taper(key, Cd.rect2(-E.x, -E.y, E.x, E.y), y0, Cd.rect2(-L.x, -L.y, L.x, L.y), y1, {"top": false, "bot": false})
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var a := Vector3(sx * (E.x + 0.02), y0 + 0.03, sz * (E.y + 0.02))
			k.tube(key, PackedVector3Array([a, Vector3(sx * L.x, y1 + 0.02, sz * L.y)]), 0.058, 8, true)
			k.ball("gilt", a + Vector3(0, 0.02, 0), 0.075, 10)


static func _rafter(k: Cd, key: String) -> String:
	var nm := "bara_rafter_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	p.bx(key, 0.10, -0.035, -0.035, 1.12, 0.074, 0.035, 0.008, "tw")
	p.bx("gilt", 1.12, -0.040, -0.040, 1.16, 0.074, 0.040, 0.008, "")
	return nm


static func _bell(k: Cd) -> String:
	var nm := "bara_bell"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.tube("iron", PackedVector3Array([Vector3.ZERO, Vector3(0, -0.10, 0)]), 0.004, 4)
	p.lathe("bron", PackedVector2Array([v2(0.052, -0.225), v2(0.056, -0.220), v2(0.043, -0.185), v2(0.036, -0.135), v2(0.022, -0.110), v2(0.0, -0.100)]), 12)
	p.tube("iron", PackedVector3Array([Vector3(0, -0.12, 0), Vector3(0, -0.26, 0)]), 0.003, 4)
	p.bx("brass", -0.028, -0.33, -0.002, 0.028, -0.26, 0.002, 0.0, "")
	return nm


# ------------------------------------------------------------------ the water
static func _water(z: Node3D, k: Cd, f: Flow, gr: Object, at: Vector2, s: float, Y: float, yc: float) -> void:
	var F := front(at, s)
	var W3 := func(x: float, y: float, zz: float) -> Vector3:
		var w := out(at, s, x, zz)
		return Vector3(w.x, y, w.y)
	var c := (F + BACK) * 0.5
	var ring := PackedVector2Array()
	for p: Vector2 in Cd.fluted(0.92, 8, 0.10, 0.0, 5, true):
		ring.append(out(at, s, c + p.x, p.y))
	k.flat("wa.lotus", ring, Y - 0.052)
	Flow.ribbon(k, "wa.canal", PackedVector2Array([out(at, s, c - 0.78, 0.0), out(at, s, 1.05, 0.0)]), 0.44, Y - 0.056)
	var fan := PackedVector2Array()
	for p: Vector2 in [v2(1.06, 0.22), v2(0.42, 0.92), v2(-0.41, 0.92), v2(-0.41, -0.92), v2(0.42, -0.92), v2(1.06, -0.22)]:
		fan.append(out(at, s, p.x, p.y))
	k.flat("wa.canal", fan, Y - 0.060)
	if f == null:
		return
	f.tulip(W3.call(c, Y - 0.03, 0.0), 0.62, Y - 0.05, 8, 0.5)
	f.sheet(PackedVector3Array([W3.call(-0.41, Y - 0.055, -0.90), W3.call(-0.41, Y - 0.055, -0.45), W3.call(-0.41, Y - 0.055, 0.0), W3.call(-0.41, Y - 0.055, 0.45), W3.call(-0.41, Y - 0.055, 0.90)]),
		Vector3(-0.42 * s, 0, 0), yc, {"dense": 0.72, "air": 0.16, "seg": 10, "grain": 2.2})
	for zz: float in [-0.68, -0.34, 0.0, 0.34, 0.68]:
		Flow.foam(z, W3.call(-0.41 - 0.42 * sqrt(2.0 * (Y - 0.055 - yc) / 9.81), yc + 0.014, zz), 0.40)
	z.hears("sheet", W3.call(-0.5, (Y + yc) * 0.5, 0.0), 54.0)


## where one walks: lines for cd_lanes.gd's net, each hanging with its first point on the last of those outside
static func walks(at: Vector2, s: float) -> Array:
	var Y := floor_y(at, s)
	var F := front(at, s)
	var lines: Array = []
	for t: float in [-1.0, 1.0]:
		var n := risers(at, s, t)
		var l := PackedVector3Array()
		for q: Array in [[-1.2, 2.42, 0.0], [F - (n - 1) * RUN - 0.05, 2.42, 0.0], [F + 0.30, 2.42, 1.0], [F + 1.1, 1.55, 1.0], [BACK - 1.2, 1.55, 1.0]]:
			var w := out(at, s, q[0], t * float(q[1]))
			l.append(Vector3(w.x, (Y if float(q[2]) > 0.0 else Ground.town(w.x, w.y)) + 0.02, w.y))
		lines.append(l)
	return lines


## who sits in it: in the one there is a game of nard, with somebody looking on, and two who have come to talk; in the other somebody tells a story
static func people(at: Vector2, s: float, which: int) -> Array:
	var Y := floor_y(at, s)
	var F := front(at, s)
	var c := (F + BACK) * 0.5
	var P := func(x: float, y: float, zz: float) -> Vector3:
		var w := out(at, s, x, zz)
		return Vector3(w.x, y, w.y)
	var turned := func(yaw: float) -> float: return yaw if s > 0.0 else yaw + PI      # (which way one looks, in the house's own axes)
	var out_: Array = []
	var bench := func(line: String, look: String, sex: String, from: float, to: float, x: float, t: float, act: String, long: float) -> void:
		out_.append({"line": line, "look": look, "sex": sex, "from": from, "to": to, "gait": "stroll", "stays": [[P.call(x, Y + 0.525, t * 3.60), turned.call(PI if t > 0.0 else 0.0), act, "seat", 0.525, long, "stroll", P.call(x, Y + 0.02, t * 2.95)]]})
	if which == 0:
		for n in 2:
			var e := 1.0 if n == 0 else -1.0
			out_.append({"line": "town.bower", "look": ["petitioner", "caller"][n], "sex": "m", "from": 9.2 + 0.2 * n, "to": 19.2, "gait": "stroll", "stays": [[P.call(c + 0.2 + e * 0.74, Y + 0.10, 2.10), turned.call(-PI * 0.5 * e), ["cross|gab|clapon|cross", "gab|cross|nod|cross"][n], "at", 0.0, 520.0, "stroll", P.call(c + 0.2 + e * 1.75, Y + 0.02, 1.75)]]})
		bench.call("town.bower", "towns", "f", 10.1, 18.8, c - 0.5, 1.0, "sit|hark|folded|sit", 104.0)
		bench.call("town.bower", "towns", "m", 13.3, 19.4, c - 0.9, -1.0, "sittalk|sitdrink|sit", 96.0)
		bench.call("town.bower", "countrywoman", "f", 13.1, 19.0, c + 0.3, -1.0, "sittalk|folded|sit|sittalk", 118.0)
	else:
		out_.append({"line": "town.story", "look": "caller", "sex": "m", "from": 9.8, "to": 19.0, "gait": "stroll", "stays": [[P.call(c + 1.9, Y + 0.02, -2.10), turned.call(-PI * 0.5), "tell|orate|tell|stand|tell", "at", 0.0, 470.0, "stroll"]]})
		var j := 0
		for q: Array in [[0.1, -2.55, "child", "f"], [0.0, -1.75, "child", "m"], [0.75, -1.55, "petitioner", "m"], [-0.85, -2.35, "countrywoman", "f"]]:
			out_.append({"line": "town.hark", "look": q[2], "sex": q[3], "from": 10.0 + 0.2 * j, "to": 18.6, "gait": "walk" if j < 2 else "stroll", "stays": [[P.call(c + float(q[0]), Y + 0.014, q[1]), turned.call(PI * 0.5 + 0.25 * (float(q[1]) + 2.1)), ["cross", "cross|nod", "nod|cross|cross", "cross|clapon|nod"][j], "at", 0.0, [330.0, 330.0, 420.0, 400.0][j], "stroll", P.call(c + float(q[0]) - 0.9, Y + 0.02, -1.0)]]})
			j += 1
		bench.call("town.hark", "towns", "f", 13.2, 18.9, c + 0.9, 1.0, "hark|sit|folded", 110.0)
	return out_
