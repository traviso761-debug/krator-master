extends RefCounted
## THE PRINCES' ROOM (2026-12-25, its second version; the first had a painted horizon and a boat for a bed, and is gone).
## A long blue room with nothing in it but three of everything, so that nobody can say that one of them had been preferred. And over the beds hangs the sky, as it is:
## a ball as broad as a table, which is the giant, printed on paper and pasted on in twelve pieces; before it, at the end of an iron, one no larger than an orange,
## which is the world; and round the two, on a long arm, goes a lamp. It is always where the sun is. By day one hardly sees that it is lit. By night it is the only light
## there is, and the shadow of the giant goes round over the walls and over the beds, and one can watch it go.
## Whoever made it has drawn in white on the blue where that shadow's edge lies at each of the twenty-four hours. That is all the ornament: twenty-four curves, and each has as many
## dots on it as the clock would strike. They are not drawn by eye: a line lies where the light puts it (`edge`), and `cd_harem_princes` lit at any full hour proves it.
## The palace is a pin's head on the small ball's underside. One has to lie on one's back to see it *(p)*.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Ledgers := preload("res://citadel/cd_vizier_ledgers.gd")
const Winter := preload("res://citadel/cd_harem_winter.gd")
const WARM := Color(1.0, 0.80, 0.54)
const DAY := Color(0.90, 0.955, 1.0)
const EVE := {"role": "eve", "by": 0.0}
const X0 := -21.0
const X1 := -12.4
const Z0 := -12.0
const Z1 := 12.0
const HIGH := 5.0
const C := Vector3(-16.7, 3.10, 0.0)      # the world, in the middle of the room
const LAMP := 3.30                 # how far from it the sun goes round,
const FAR := 2.20                  # and how far off the giant hangs: with this
const BALL := 0.59                 # it looks from there as large as it does from here
const WORLD := 0.085
const NEW := 9.45                  # the hour at which the sun stands behind it
const HUB := 4.44
const HOME := 59.47                # degrees south
const INK := "pt.#e8e0cc"
const SLATE := "cu.#45443f"
const FLOOR := "cu.#a0978a"          # below it is the other way round: over the stone lies felt, white as the sheep was, and the lines are sewn on to it in blue
const FELT := "wo.#b3a88f"
const LET := "wo.#1d2f55"
const WOOL := "wo.#cfc5b2"
const HEMS := ["wo.#7a2b22", "wo.#a8752a", "wo.#2f5b48"]      # (so that nobody sleeps in the wrong bed)
const SKY := "lw.#263650"            # overhead, as the sky is before it is dark
const WALL := "lw.#3c5272"          # a deep blue lime, and what is drawn on it is white
const BEDS := [-8.0, 0.0, 8.0]
const TURN := 44.0                 # seconds for a day, when somebody turns the key


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ the sky
## which way the sun is from the world at this hour: at noon in the north, and it goes over there from the east
static func sun(h: float) -> Vector3:
	var a := (h - 12.0) / 24.0 * TAU
	return Vector3(-sin(a), 0.0, -cos(a))


## the edge of the giant's shadow at hour h, all round by q: [which side of the room it lies on (0 north, 1 east, 2 south, 3 west, 4 the ceiling, 5 the floor), where]
static func edge(h: float, q: float) -> Array:
	var L := C + sun(h) * LAMP
	var n := C + sun(NEW) * FAR - L
	var d := n.length()
	n /= d
	var al := asin(BALL / d)
	var w := n * cos(al) + (n.cross(Vector3.UP).normalized() * cos(q) + Vector3.UP * sin(q)) * sin(al)
	var best := 1e9
	var which := 5
	for e: Array in [[0, Z0 - L.z, w.z, -1.0], [1, X1 - L.x, w.x, 1.0], [2, Z1 - L.z, w.z, 1.0], [3, X0 - L.x, w.x, -1.0], [4, HIGH - L.y, w.y, 1.0], [5, -L.y, w.y, -1.0]]:
		if float(e[2]) * float(e[3]) > 1e-6 and float(e[1]) / float(e[2]) < best:
			best = float(e[1]) / float(e[2])
			which = int(e[0])
	return [which, L + w * best]


const FACES := [Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, -1, 0), Vector3(0, 1, 0)]


## the twenty-four lines. `gone[j]`: what of wall j is door or window, seen from the front; `fr[j]`: that wall's frame
static func _lines(k: Cd, gone: Array, fr: Array) -> void:
	const M := 320
	const FOOT := 0.16
	var stroke := func(j: int, a: Vector3, b: Vector3, wide: float) -> bool:
		var N: Vector3 = FACES[j]
		if j < 4:
			var m := (fr[j] as Transform3D).affine_inverse() * ((a + b) * 0.5)
			for q: PackedVector2Array in gone[j]:
				if Geometry2D.is_point_in_polygon(v2(m.x, m.y), q):
					return false
		var way := (b - a)
		if way.length_squared() < 1e-9:
			return false
		var s := way.normalized().cross(N) * wide * (1.15 if j == 5 else 0.5)      # (what lies on the floor is seen aslant: broader, or it is a hair)
		var up := N * (0.0022 if j == 4 or j == 5 or (a.y + b.y) * 0.5 > FOOT else 0.0182)      # (and over the slate at its foot)
		k.quad(INK if j < 5 else LET, a - s + up, b - s + up, b + s + up, a + s + up, N)
		return true
	for h in 24:
		var wide := 0.0270 if h % 6 == 0 else 0.0175
		var line: Array = []
		var was := edge(h, 0.0)
		for i in range(1, M + 1):
			var now := edge(h, TAU * i / M)
			if now[0] == was[0]:
				if stroke.call(was[0], was[1], now[1], wide) and int(was[0]) < 4:
					line.append([was[0], was[1], now[1]])
			else:      # round a corner of the room
				var a := TAU * (i - 1) / M
				var b := TAU * i / M
				for s in 16:
					var m := (a + b) * 0.5
					if edge(h, m)[0] == was[0]:
						a = m
					else:
						b = m
				stroke.call(was[0], was[1], edge(h, a)[1], wide)
				stroke.call(now[0], edge(h, b)[1], now[1], wide)
			was = now
		# its dots: on the line, where somebody who stands before it can count them
		var at := -1
		var least := 1e9
		for i in line.size():
			var y: float = absf((line[i][1] as Vector3).y - 1.62)
			if y < least:
				least = y
				at = i
		if at < 0:
			continue
		var n := (h + 11) % 12 + 1
		for g in n:
			var go := (g - (n - 1) * 0.5) * 0.042
			var i := at
			var p: Vector3 = line[at][1]
			while absf(go) > 1e-4 and i >= 0 and i < line.size() and int(line[i][0]) == int(line[at][0]):
				var e: Vector3 = line[i][2] if go > 0.0 else (line[i - 1][1] if i > 0 else line[i][1])
				var L := p.distance_to(e)
				if L > absf(go) or L < 1e-6:
					p = p.move_toward(e, absf(go))
					break
				p = e
				go -= signf(go) * L
				i += 1 if go > 0.0 else -1
			var N: Vector3 = FACES[line[at][0]]
			var u := N.cross(Vector3.UP).normalized()
			var ring := PackedVector3Array()
			for c in 12:
				var a := TAU * c / 12.0
				ring.append(p + N * 0.0030 + (u * cos(a) + Vector3.UP * sin(a)) * 0.0155)
			k.face(INK, ring, N)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "harem.princes")
	var P: PackedVector2Array = r["poly"]
	k.sol_floor(P, 0.0)
	k.flat(Rooms.sawn(z, FLOOR), P, 0.0, true)
	_felts(k)
	k.flat(SKY, P, HIGH, false)
	Rooms.shade_top(z, P, HIGH + 0.25)
	var st := {"door": {"h": {"head": "flat", "orders": [[0.085, -0.022, "wal"]], "rev": WALL, "sill": SLATE}}}
	var sky := {"y": 1.25, "w": 1.5, "h": 1.7, "head": "round", "orders": [[0.030, -0.012, INK]], "rev": "pt.#d8d0bd", "deep": 0.62, "open": true, "sill": SLATE, "window": true}
	var gone: Array = [[], [], [], []]
	var fr: Array = []
	for j in 4:
		var a: Vector2 = P[j]
		var b: Vector2 = P[(j + 1) % 4]
		var L := a.distance_to(b)
		var f := Cd.wall_frame(a, b, r["c"], 0.0)
		fr.append(f)
		var ops: Array = Rooms.doors(r, a, b, st)
		if j == 1:      # the two windows on to the court
			for s: float in [5.2, 18.8]:
				ops.append(sky.merged({"s": s}))
		var holes: Array = []
		for op: Dictionary in ops:
			var hole := Cd.hole(op)
			holes.append(hole)
			var more := Geometry2D.offset_polygon(hole, 0.10 if not op.get("window", false) else 0.045)
			(gone[j] as Array).append(more[0])
		k.push(f)
		k.skin(WALL, 0.0, L, 0.0, HIGH, holes)
		for op: Dictionary in ops:
			k.opening(op)
		var x := 0.0      # a foot of slate, but for the doors
		var doors: Array = []
		for op: Dictionary in ops:
			if not op.get("window", false):
				doors.append([float(op["s"]) - float(op["w"]) * 0.5 - 0.085, float(op["s"]) + float(op["w"]) * 0.5 + 0.085])
		doors.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
		doors.append([L, L])
		for d: Array in doors:
			if float(d[0]) > x:
				k.bx(SLATE, x, 0.0, 0.0, d[0], 0.16, 0.016, 0.0, "nb")
			x = d[1]
		k.walls_solid(L, 0.0, HIGH, ops, 0.5)
		k.pop()
		Rooms._shade(z, L, HIGH, f, ops)
		for op: Dictionary in ops:
			if op.get("window", false):
				z.area(f * Vector3(op["s"], 2.1, -0.4), f.basis.z, 1.3, 1.5, DAY, 2.1, 15.0, {"role": "day", "gi": 1.5, "fog": 0.4, "spec": 0.3})
	_lines(k, gone, fr)
	z.area(Vector3(C.x, 4.92, 0.0), Vector3.DOWN, 6.0, 20.0, DAY, 0.12, 9.0, {"role": "day", "gi": 1.0, "fog": 0.2, "spec": 0.05})
	z.area(Vector3(C.x, 4.92, 0.0), Vector3.DOWN, 6.0, 20.0, Color(1.0, 0.86, 0.68), 0.030, 9.0, EVE.merged({"gi": 1.6, "fog": 0.2, "spec": 0.05}))
	z.probe(Vector3(C.x, 2.5, 0.0), Vector3(8.9, 5.3, 24.3), {"interior": true, "box": true, "off": Vector3(0.6, -0.9, 2.6)})
	_plan(k)
	_model(z, k)
	for i in 3:
		_place(z, k, i)
	_desks(z, k)
	_north(z, k)
	_south(z, k, r)


## on the floor, sewn on in yellow: the way of the lamp, and under each ball a circle of its own size
static func _plan(k: Cd) -> void:
	var c := v2(C.x, C.z)
	k.band("wo.#94701f", Cd.ring(144, LAMP + 0.012, c), Cd.ring(144, LAMP - 0.012, c), 0.0045, true)
	var g := sun(NEW) * FAR
	k.band("wo.#94701f", Cd.ring(72, BALL + 0.006, c + v2(g.x, g.z)), Cd.ring(72, BALL - 0.006, c + v2(g.x, g.z)), 0.0045, true)
	k.flat("wo.#94701f", Cd.ring(32, WORLD, c), 0.0045)
	for h in 24:
		var d := sun(h)
		var u := v2(d.x, d.z)
		var s := v2(-d.z, d.x)
		var l := 0.26 if h % 6 == 0 else 0.11
		var w := 0.007 if h % 6 == 0 else 0.004
		k.flat("wo.#94701f", PackedVector2Array([c + u * (LAMP - 0.012) - s * w, c + u * (LAMP - 0.012) + s * w, c + u * (LAMP - l) + s * w, c + u * (LAMP - l) - s * w]), 0.0045)


## the model: a box under the ceiling with a clockwork in it, an iron that comes down and does not turn, and one that does
static func _model(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(C.x, 0.0, C.z)))
	k.bx("wal", -0.32, 4.80, -0.32, 0.32, HIGH, 0.32, 0.012, "t")
	k.bx("brass", -0.326, 4.815, -0.326, 0.326, 4.825, 0.326, 0.0, "tb")
	k.tube("bron", PackedVector3Array([Vector3(0, 4.82, 0), Vector3(0, C.y + WORLD * 0.9, 0)]), [0.018, 0.007], 10)
	var g := sun(NEW)
	var y := C.y + BALL + 0.36
	var arm := Cd.bend(PackedVector3Array([Vector3(0, y, 0), g * FAR + Vector3(0, y, 0), g * FAR + Vector3(0, C.y + BALL - 0.03, 0)]), 0.20, 8)
	k.tube("bron", arm, 0.013, 10)
	k.tube("bron", PackedVector3Array([Vector3(0, 4.33, 0), g * FAR * 0.72 + Vector3(0, y, 0)]), 0.004, 6)
	k.lathe("brass", PackedVector2Array([v2(0.026, y - 0.045), v2(0.032, y - 0.035), v2(0.032, y + 0.035), v2(0.026, y + 0.045)]), 16)
	k.pop()
	# the giant, on twelve gores of paper
	var B := C + g * FAR
	const N := 96
	const R := 48
	var rows: Array = []
	for i in R + 1:
		var a := lerpf(-PI * 0.5, PI * 0.5, float(i) / R)
		var row := PackedVector3Array()
		for j in N + 1:
			var b := TAU * j / N
			row.append(B + Vector3(cos(a) * cos(b), sin(a), cos(a) * sin(b)) * BALL)
		rows.append(row)
	var buf = k.buf("pi.giant")
	var at: int = buf.v.size()
	k.sheet("pi.giant", rows, false, -1.0)
	for i in R + 1:
		for j in N + 1:
			buf.u[at] = v2(1.0 - float(j) / N, 1.0 - float(i) / R)
			at += 1
	k.push(Transform3D(Basis.IDENTITY, B))
	k.lathe("brass", PackedVector2Array([v2(0.060, BALL - 0.012), v2(0.052, BALL + 0.006), v2(0.022, BALL + 0.014), v2(0.018, BALL + 0.05), v2(0.0, BALL + 0.05)]), 24)
	k.lathe("brass", PackedVector2Array([v2(0.0, -BALL - 0.022), v2(0.020, -BALL - 0.016), v2(0.046, -BALL + 0.002), v2(0.050, -BALL + 0.012)]), 24)
	for up: bool in [true, false]:      # what goes round it: parchment, between wires
		k.band("pp.#c9b78f", Cd.ring(96, 0.955), Cd.ring(96, 0.765), 0.0012 if up else -0.0012, up)
	for w: float in [0.765, 0.835, 0.955]:
		var hoop := PackedVector3Array()
		for j in 97:
			hoop.append(Vector3(cos(TAU * j / 96.0) * w, 0.0, sin(TAU * j / 96.0) * w))
		k.tube("brass", hoop, 0.0036, 6)
	for j in 6:
		var d := Vector3(cos(TAU * j / 6.0), 0.0, sin(TAU * j / 6.0))
		k.tube("brass", PackedVector3Array([d * (BALL - 0.01), d * 0.955]), 0.0026, 5)
	k.pop()
	# the world, and on it, underneath, the pin
	k.push(Transform3D(Basis.IDENTITY, C))
	k.ball("serp", Vector3.ZERO, WORLD, 28)
	var round_ := PackedVector3Array()
	for j in 65:
		round_.append(Vector3(0.0, cos(TAU * j / 64.0), sin(TAU * j / 64.0)) * (WORLD + 0.026))
	k.tube("brass", round_, 0.0022, 6)
	var home := Vector3(0.0, -sin(deg_to_rad(HOME)), -cos(deg_to_rad(HOME)))
	k.tube("gilt", PackedVector3Array([home * WORLD, home * (WORLD + 0.018)]), 0.0012, 5)
	k.ball("gilt", home * (WORLD + 0.019), 0.0050, 10)
	k.pop()
	# what turns: the long arm with the lamp at one end and a weight at the other
	var a := Cd.new()
	a.lathe("brass", PackedVector2Array([v2(0.030, -0.10), v2(0.044, -0.08), v2(0.044, 0.05), v2(0.030, 0.08), v2(0.028, 0.355)]), 18)
	a.tube("bron", PackedVector3Array([Vector3(-1.30, 0, 0), Vector3(0, 0, 0), Vector3(LAMP, 0, 0)]), [0.012, 0.017, 0.0075], 8, true)
	for q: Vector3 in [Vector3(LAMP * 0.74, 0.008, 0), Vector3(-1.12, 0.010, 0)]:
		a.tube("bron", PackedVector3Array([Vector3(0, 0.33, 0), q]), 0.0030, 5)
	a.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(-1.24, 0, 0)))
	a.lathe("fe", PackedVector2Array([v2(0.0, -0.075), v2(0.055, -0.070), v2(0.068, -0.050), v2(0.068, 0.050), v2(0.055, 0.070), v2(0.0, 0.075)]), 20)
	a.pop()
	var low := C.y - HUB
	a.tube("bron", PackedVector3Array([Vector3(LAMP, 0.0, 0), Vector3(LAMP, low + 0.115, 0)]), 0.0050, 6)
	a.push(Transform3D(Basis.IDENTITY, Vector3(LAMP, low, 0)))
	a.lathe("brass", PackedVector2Array([v2(0.036, 0.058), v2(0.040, 0.070), v2(0.030, 0.090), v2(0.010, 0.105), v2(0.0, 0.118)]), 18)
	a.ball("g.moon", Vector3.ZERO, 0.066, 18)
	a.pop()
	var turn: Node3D = z.mover("SunArm", a, Transform3D(Basis.IDENTITY, Vector3(C.x, HUB, C.z)), false)
	# and what goes round in two hours and a half, and is broken in one place
	var w := Cd.new()
	w.push(Transform3D(Basis(Vector3.BACK, 0.9), Vector3.ZERO))
	var thin := PackedVector3Array()
	for j in 65:
		thin.append(Vector3(cos(TAU * j / 64.0), 0.0, sin(TAU * j / 64.0)) * (WORLD + 0.052))
	w.tube("brass", thin, 0.0009, 4)
	var rim := PackedVector3Array()
	for j in 23:
		var b := 0.35 + (TAU - 0.95) * j / 22.0
		rim.append(Vector3(WORLD + 0.052 + cos(b) * 0.013, sin(b) * 0.013, 0.0))
	w.tube("gilt", rim, 0.0022, 6)
	w.pop()
	var broken: Node3D = z.mover("Broken", w, Transform3D(Basis.IDENTITY, C), false)
	var lamp: Light3D = z.omni(C + sun(14.5) * LAMP, WARM, 1.0, 17.0, {"live": true, "nogi": true, "shadow": true, "cube": true, "size": 0.010, "fog": 0.5, "spec": 0.5, "bias": 0.02, "name": "Sun"})
	# what drives it: a stone on a rope, and it takes a week to come down
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(X1, 0.0, 2.05)))      # (+z out of the wall, x to the south)
	k.bx("wal", -0.13, 0.42, 0.0, 0.13, 4.62, 0.022, 0.006, "n")
	for i in 8:
		k.lathe_z("brass", Vector3(0, _down(i / 7.0), 0.022), 0.020 if i in [0, 7] else 0.012, 0.006, 14)
	k.lathe_z("fe", Vector3(0, 4.80, 0.135), 0.060, 0.020, 20)
	k.tube("fe", PackedVector3Array([Vector3(0, 4.80, 0.0), Vector3(0, 4.80, 0.17)]), 0.008, 8, true)
	k.bx("wal", 0.24, 1.02, 0.0, 0.50, 1.42, 0.035, 0.008, "n")
	k.lathe_z("brass", Vector3(0.37, 1.22, 0.035), 0.075, 0.012, 24)
	k.pop()
	k.tube("rope", PackedVector3Array([Vector3(X1 - 0.145, 4.862, 2.05), Vector3(C.x + 0.325, 4.90, 0.12)]), 0.0055, 6)
	k.bx("beam.k", X1 - 0.24, 4.60, 1.60, X1, HIGH, 1.66, 0.008, "e")      # (it hangs from a bracket)
	k.bx("beam.k", X1 - 0.24, 4.60, 2.44, X1, HIGH, 2.50, 0.008, "e")
	k.bx("beam.k", X1 - 0.24, 4.88, 1.66, X1 - 0.18, 4.95, 2.44, 0.0, "")
	var s := Cd.new()
	s.taper("cu.#6e685d", Cd.rect2(-0.055, -0.075, 0.055, 0.075), -0.30, Cd.rect2(-0.045, -0.062, 0.045, 0.062), -0.05)
	s.tube("fe", PackedVector3Array([Vector3(0, -0.06, -0.022), Vector3(0, -0.02, -0.020), Vector3(0, 0.0, 0.0), Vector3(0, -0.02, 0.020), Vector3(0, -0.06, 0.022)]), 0.006, 6, true)
	var stone: Node3D = z.mover("Stone", s, Transform3D(Basis.IDENTITY, Vector3(X1 - 0.085, 2.0, 2.05)), false)
	var q := Cd.new()
	q.tube("rope", PackedVector3Array([Vector3.ZERO, Vector3(0, 1.0, 0)]), 0.0055, 6)
	var rope: Node3D = z.mover("StoneRope", q, Transform3D(Basis.IDENTITY, Vector3(X1 - 0.085, 2.0, 2.05)), false)
	var c := Cd.new()
	c.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO))
	c.tube("brass", PackedVector3Array([Vector3(0, 0, -0.01), Vector3(0, 0, 0.05), Vector3(0.0, 0.0, 0.06), Vector3(0.11, 0.0, 0.06)]), 0.0075, 8, true)
	c.tube("wal", PackedVector3Array([Vector3(0.105, 0, 0.055), Vector3(0.105, 0, 0.095), Vector3(0.105, 0, 0.140)]), [0.011, 0.016, 0.012], 10, true)
	c.pop()
	var key: Node3D = z.mover("Key", c, Transform3D(Basis.IDENTITY, Vector3(X1 - 0.047, 1.22, 2.42)), false)
	var st := {"t": -1.0}
	var set_ := func(dt: float) -> void:
		var h := 14.5
		var day := 0.0
		var lit := 0.42
		if z.host != null:
			h = float(z.host.sim_hour)
			day = float(z.host.sim_day)
			lit = lerpf(1.0, 0.42, clampf(float((z.host.daylight as Dictionary)["day"]), 0.0, 1.0))
		var hang := _down(fposmod(floorf(day) + h / 24.0, 7.0) / 7.0)
		if float(st["t"]) >= 0.0:      # a day in the time it takes to tell somebody about it
			st["t"] = float(st["t"]) + dt
			var u: float = clampf(float(st["t"]) / TURN, 0.0, 1.0)
			key.rotation.x = -TAU * 3.0 * smoothstep(0.0, 0.07, u)
			h += 24.0 * u * u * u * (u * (u * 6.0 - 15.0) + 10.0)
			lit = lerpf(lit, 1.0, smoothstep(0.0, 0.06, u) * (1.0 - smoothstep(0.95, 1.0, u)))
			if u >= 1.0:
				st["t"] = -1.0
		var d := sun(h)
		turn.rotation.y = (h - 12.0) / 24.0 * TAU + PI * 0.5
		broken.rotation.y = -h / 2.47 * TAU
		lamp.position = C + d * LAMP
		lamp.light_energy = 3.1 * lit
		stone.position.y = hang
		rope.position.y = hang
		rope.scale = Vector3(1.0, 4.86 - hang, 1.0)
	set_.call(0.0)
	z.tick(set_)
	z.use(Vector3(X1 - 0.3, 1.22, 2.42), "Turn the key", func() -> bool:
		if float(st["t"]) >= 0.0:
			return false
		st["t"] = 0.0
		if z.host != null:
			z.host.sound("brass_turn", z.to_global(Vector3(X1, 1.22, 2.42)), 0.8)
		return true, {"reach": 2.2, "sub": "it runs once round, and is right again"})
	z.thing({"id": "harem.princes.sky", "p": C, "kind": "look", "reach": 5.0})
	z.thing({"id": "harem.princes.giant", "p": B, "kind": "look", "reach": 3.0})
	z.thing({"id": "harem.princes.lines", "p": Vector3(X1, 1.7, -2.0), "kind": "look", "reach": 3.0})
	k.bx("slab.g", X1 - 0.66, 0.0, 1.74, X1 - 0.02, 0.004, 2.36, 0.0, "b")      # (one slab under it is new, from the week when everybody thought that somebody else had wound it up)
	z.thing({"id": "harem.princes.stone", "p": Vector3(X1, 1.6, 2.05), "kind": "look", "reach": 2.4})
	z.thing({"id": "harem.princes.key", "p": Vector3(X1, 1.22, 2.42), "kind": "use", "reach": 2.2})


## how high the stone hangs when so much of the week is over
static func _down(t: float) -> float:
	return lerpf(4.30, 0.78, t)


# ------------------------------------------------------------------ three of everything
static func _place(z: Node3D, k: Cd, i: int) -> void:
	var c: float = BEDS[i]
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(X0, 0.0, c)))      # (+z into the room, x to the north)
	k.put(_bed(k), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.03)))
	z.bed(Vector3(0, 0.47, 1.12), Vector3.BACK)
	_quilt(k, i)
	k.put(_chest(k), Transform3D(Basis.IDENTITY, Vector3(0, 0, 2.42)))
	k.put(Parts.rug(k, "rp.#6e2a20", 0.78, 1.75, "rp.#a58a5c", ""), Transform3D(Basis.IDENTITY, Vector3(-0.98, 0.0, 1.12)))
	# a board over the head, two pegs, and what hangs on them
	k.bx("wal", -0.66, 1.50, 0.0, 0.66, 1.526, 0.21, 0.004, "n")
	for s: float in [-0.50, 0.50]:
		k.tube("fe", Cd.bend(PackedVector3Array([Vector3(s, 1.32, 0.006), Vector3(s, 1.494, 0.006), Vector3(s, 1.494, 0.19)]), 0.02, 3), 0.006, 6)
	k.put(Winter._light(k), Transform3D(Basis.IDENTITY, Vector3(0.52, 1.526, 0.11)))
	for s: float in [-1.12, -1.42]:
		k.tube("wal", PackedVector3Array([Vector3(s, 1.92, 0.0), Vector3(s, 1.945, 0.09)]), [0.012, 0.016], 8, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-1.12, 1.90, 0.06)))
	k.put(Craft.robe(k, ["wo.#4a3230", "wo.#4a4230", "wo.#33443c"][i], HEMS[i], 0.98), Transform3D(Basis.IDENTITY, Vector3(0, 0.02, 0.05)))
	k.pop()
	k.put(_tent(k, i), Transform3D.IDENTITY)
	match i:
		0: _of_the_first(k)
		1: _of_the_second(k)
		2: _of_the_third(k)
	k.sol_box(-0.52, 0.0, 0.0, 0.52, 0.55, 2.10)
	k.sol_box(-0.47, 0.0, 2.18, 0.47, 0.46, 2.66)
	k.pop()
	z.omni(Vector3(X0 + 0.24, 1.70, c - 0.52), Color(1.0, 0.76, 0.46), 0.42, 4.0, EVE.merged({"gi": 1.0, "fog": 0.3}))
	z.thing({"id": "harem.princes.bed.%d" % (i + 1), "p": Vector3(X0 + 1.2, 0.6, c), "kind": "sit", "reach": 2.0})
	z.thing({"id": "harem.princes.chest.%d" % (i + 1), "p": Vector3(X0 + 2.42, 0.4, c), "kind": "open", "reach": 1.9})
	z.thing({"id": "harem.princes.shelf.%d" % (i + 1), "p": Vector3(X0 + 0.15, 1.6, c), "kind": "look", "reach": 2.2})


## over the head of each bed a ring of wood on an iron, and out of it two falls of thin cloth in the colour he has: they open like a tent's door, so that whoever lies there sees the sky, and
## are caught back at the wall
static func _tent(k: Cd, i: int) -> String:
	var nm := "pr_tent_%d" % i
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	const TOP := 2.96
	const R := 0.27
	const Z := 0.33
	const KNOT := Vector3(0.80, 1.16, 0.075)
	var key: String = ["mu.#5f3a34", "mu.#8f6a2c", "mu.#33584a"][i]
	var dark: String = ["wo.#4e211c", "wo.#6d4c1e", "wo.#213c32"][i]
	p.tube("fe", PackedVector3Array([Vector3(0, TOP + 0.16, 0.0), Vector3(0, TOP + 0.17, 0.10), Vector3(0, TOP + 0.13, Z)]), [0.011, 0.010, 0.008], 8, true)
	p.tube("fe", PackedVector3Array([Vector3(0, TOP - 0.10, 0.0), Vector3(0, TOP + 0.02, 0.08), Vector3(0, TOP + 0.15, 0.20)]), 0.007, 7, true)
	p.lathe_z("fe", Vector3(0, TOP + 0.03, 0.0), 0.030, 0.010, 14)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, TOP, Z)))      # the ring: turned, painted, with a little crown of points
	p.lathe("wal", PackedVector2Array([v2(R + 0.004, -0.030), v2(R + 0.026, -0.022), v2(R + 0.018, 0.0), v2(R + 0.026, 0.024), v2(R + 0.010, 0.040), v2(R - 0.010, 0.040), v2(R - 0.012, -0.030)]), 40)
	for j in 16:
		var a := TAU * j / 16.0
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(cos(a) * R, 0.036, sin(a) * R)))
		p.prism("gilt", PackedVector2Array([v2(-0.030, -0.004), v2(0.030, -0.004), v2(0.030, 0.004), v2(-0.030, 0.004)]), 0.0, 0.016)
		p.lathe_at("gilt", v2(0.0, 0.0), PackedVector2Array([v2(0.010, 0.014), v2(0.017, 0.030), v2(0.006, 0.050), v2(0.0, 0.060)]), 8)
		p.pop()
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		p.tube("fe", PackedVector3Array([Vector3(cos(a) * R, 0.036, sin(a) * R), Vector3(0, 0.135, 0)]), 0.004, 6)
	p.pop()
	for e: float in [-1.0, 1.0]:
		var ph := i * 1.7 + e
		var fall := func(u: float, v: float) -> Vector3:
			var a := PI * (0.03 + 0.97 * u)      # (round the ring, from the wall to the front)
			var from := Vector3(e * sin(a) * (R - 0.006), TOP - 0.018, Z - cos(a) * (R - 0.006))
			var pleat := sin(u * TAU * 8.0 + ph)
			var knot := Vector3(e * KNOT.x, KNOT.y, KNOT.z) + Vector3((u - 0.5) * 0.060 * e, 0.0, 0.020 * pleat + 0.020 * u)
			if v < 0.66:
				var t := v / 0.66
				var q := from.lerp(knot, t)
				var bow := sin(PI * t)
				q.x += e * 0.12 * bow * (0.35 + 0.65 * u) - e * 0.10 * t * (1.0 - t) * (1.0 - u)
				q.y -= (0.10 + 0.10 * u) * bow
				q += Vector3(e * 0.55, 0.0, 0.85) * 0.022 * pleat * (0.35 + 0.65 * bow)
				return q
			var t := (v - 0.66) / 0.34
			var wide := smoothstep(0.0, 0.7, t)
			return knot + Vector3(e * (u - 0.45) * 0.20 * wide, -0.70 * t + 0.02 * wide * sin(u * 9.0 + ph), 0.030 * pleat * wide + 0.02 * t)
		Parts.cloth(p, key, 0.95, 2.75, 48, 34, fall, true, true)
		var l := PackedVector3Array()      # its front edge is bound
		for j in 35:
			l.append(fall.call(1.0, j / 34.0))
		p.tube(dark, l, 0.0058, 6)
		var tie := PackedVector3Array()
		for j in 17:
			var a := TAU * j / 16.0
			tie.append(Vector3(e * KNOT.x + cos(a) * 0.046, KNOT.y + 0.018 * cos(a + 0.6), KNOT.z + 0.012 + sin(a) * 0.044))
		p.tube(dark, tie, 0.0085, 7)
		p.tube(dark, PackedVector3Array([Vector3(e * (KNOT.x + 0.03), KNOT.y, KNOT.z - 0.03), Vector3(e * (KNOT.x + 0.05), KNOT.y + 0.03, 0.0)]), 0.006, 6)
		p.lathe_z("brass", Vector3(e * (KNOT.x + 0.05), KNOT.y + 0.03, 0.0), 0.016, 0.018, 12)
	return nm


## the floor: ten widths of white felt sewn edge to edge, round them a border as they weave it in the hills, and round that a foot and a half of bare stone, which is where the books lie
static func _felts(k: Cd) -> void:
	const E := 0.42
	const B := 0.62
	var out := Cd.rect2(X0 + E, Z0 + E, X1 - E, Z1 - E)
	var inn := Cd.rect2(X0 + E + B, Z0 + E + B, X1 - E - B, Z1 - E - B)
	k.flat(FELT, inn, 0.0010, true)
	k.band("kl.cold", out, inn, 0.0010, true)
	for q: Array in [[out, 0.030, "wo.#26303c"], [inn, 0.022, "wo.#26303c"]]:
		k.band(q[2], Cd.grow(q[0], float(q[1]) * 0.5, true), Cd.grow(q[0], -float(q[1]) * 0.5, true), 0.0016, true)
	var a := Z0 + E + B
	var b := Z1 - E - B
	for j in range(1, 10):      # the seams: two edges, and the thread that goes over and over
		var zz := lerpf(a, b, j / 10.0)
		k.flat("wo.#877c66", Cd.rect2(X0 + E + B, zz - 0.004, X1 - E - B, zz + 0.004), 0.0014, true)
		var n := int((X1 - X0 - 2.0 * (E + B)) / 0.060)
		for i in n:
			var x := X0 + E + B + 0.03 + 0.060 * i
			k.flat("wo.#8f8470", PackedVector2Array([v2(x - 0.010, zz - 0.016), v2(x - 0.006, zz - 0.017), v2(x + 0.010, zz + 0.016), v2(x + 0.006, zz + 0.017)]), 0.0017, true)


## how high a quilt lies: s across the bed (a length along the wool, so that beyond its edge it hangs), t from the wall
static func _wool(i: int, s: float, t: float) -> Vector3:
	var a := absf(s)
	var x := minf(a, 0.485)
	var y := 0.500 + 0.007 * sin(t * 6.1 + i * 2.0) * cos(s * 5.0 + i) + 0.004 * sin(s * 17.0 + t * 9.0) - 0.030 * smoothstep(0.40, 0.485, a)
	if a > 0.485:
		var l := a - 0.485
		x += 0.052 * smoothstep(0.0, 0.05, l) + 0.012 * sin(t * 15.0 + i * 3.0 + signf(s)) * smoothstep(0.03, 0.20, l)
		y -= l * 0.97
	return Vector3(x * signf(s), y, t)


## each of the three has the same white wool on his bed and a hem of his own; and the lines go on over it, sewn in blue
static func _quilt(k: Cd, i: int) -> void:
	const WIDE := 0.70
	const A := 0.545
	const B := 2.005
	for q: Array in [[-WIDE + 0.055, WIDE - 0.055, A, B - 0.055, WOOL, 40, 34], [-WIDE, -WIDE + 0.055, A, B, HEMS[i], 2, 34], [WIDE - 0.055, WIDE, A, B, HEMS[i], 2, 34], [-WIDE + 0.055, WIDE - 0.055, B - 0.055, B, HEMS[i], 40, 2]]:
		var rows: Array = []
		for j in int(q[6]) + 1:
			var row := PackedVector3Array()
			for g in int(q[5]) + 1:
				row.append(_wool(i, lerpf(q[0], q[1], g / float(q[5])), lerpf(q[2], q[3], j / float(q[6]))))
			rows.append(row)
		k.sheet(q[4], rows, false, -1.0, true)
	var n := sun(NEW) * FAR
	for h in 24:
		var L := C + sun(h) * LAMP
		var to := C + n - L
		var al := asin(BALL / to.length())
		to = to.normalized()
		var e := to.cross(Vector3.UP).normalized()
		var wide := 0.0230 if h % 6 == 0 else 0.0150
		var was := Vector3.INF
		for g in 961:
			var a := TAU * g / 960.0
			var w := to * cos(al) + (e * cos(a) + Vector3.UP * sin(a)) * sin(al)
			var now := Vector3.INF
			if w.y < -1e-4:
				var p := L + w * ((0.500 - L.y) / w.y)
				var s := float(BEDS[i]) - p.z      # (the bed lies with its head to the west: across it is north)
				var t := p.x - X0 - 0.03
				if absf(s) < 0.47 and t > 0.80 and t < B - 0.06:
					now = _wool(i, s, t) + Vector3.UP * 0.0032
			if now.is_finite() and was.is_finite() and now.distance_to(was) < 0.25:
				var m := maxi(1, int(now.distance_to(was) / 0.04))
				for c in m:
					var u := was.lerp(now, c / float(m))
					var v := was.lerp(now, (c + 1.0) / m)
					u.y = _wool(i, u.x, u.z).y + 0.0032
					v.y = _wool(i, v.x, v.z).y + 0.0032
					var o := (v - u).normalized().cross(Vector3.UP) * wide * 0.5
					k.quad(LET, u - o, v - o, v + o, u + o, Vector3.UP)
			was = now


static func _bed(k: Cd) -> String:
	var nm := "pr_bed"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for s: float in [-1.0, 1.0]:
		p.bx("wal", s * 0.50 - 0.026, 0.0, 0.0, s * 0.50 + 0.026, 0.96, 0.052, 0.006, "b")
		p.bx("wal", s * 0.50 - 0.026, 0.0, 2.02, s * 0.50 + 0.026, 0.60, 2.072, 0.006, "b")
		p.lathe_at("wal", v2(s * 0.50, 0.026), PackedVector2Array([v2(0.018, 0.955), v2(0.027, 0.985), v2(0.018, 1.012), v2(0.0, 1.018)]), 12)
		p.lathe_at("wal", v2(s * 0.50, 2.046), PackedVector2Array([v2(0.018, 0.595), v2(0.027, 0.625), v2(0.018, 0.652), v2(0.0, 0.658)]), 12)
		p.bx("wal", s * 0.50 - 0.016, 0.25, 0.05, s * 0.50 + 0.016, 0.37, 2.02, 0.004, "")
	for q: Array in [[0.010, 0.040, 0.40, 0.88], [2.032, 2.060, 0.24, 0.53]]:
		p.bx("wal", -0.476, q[2], float(q[0]) + 0.006, 0.476, q[3], float(q[1]) - 0.006, 0.0, "ew")
		p.bx("wal", -0.476, float(q[3]) - 0.045, q[0], 0.476, q[3], q[1], 0.004, "ew")
	p.bx("bu.cm", -0.48, 0.30, 0.05, 0.48, 0.335, 2.02, 0.0, "")
	p.put(Parts.cushion(p, "mu.cm", 0.95, 1.94, 0.13, "mu.cm"), Transform3D(Basis.IDENTITY, Vector3(0, 0.335, 1.035)))
	p.put(Parts.cushion(p, "mu.wh", 0.990, 0.24, 0.058, "mu.wh"), Transform3D(Basis.IDENTITY, Vector3(0, 0.453, 0.640)))
	p.put(Parts.pillow(p, "mu.wh", 0.64, 0.38, 0.12), Transform3D(Basis(Vector3.RIGHT, -0.07), Vector3(0, 0.450, 0.29)))
	p.settle()
	return nm


static func _chest(k: Cd) -> String:
	var nm := "pr_chest"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.bx("wal", -0.46, 0.05, -0.23, 0.46, 0.36, 0.23, 0.008, "")
	p.bx("wal", -0.47, 0.366, -0.24, 0.47, 0.425, 0.24, 0.014, "")
	for s: float in [-1.0, 1.0]:
		p.bx("wal", s * 0.40 - 0.05, 0.0, -0.22, s * 0.40 + 0.05, 0.05, 0.22, 0.0, "tb")
		p.bx("fe", s * 0.30 - 0.018, 0.05, 0.228, s * 0.30 + 0.018, 0.428, 0.244, 0.002, "n")
		p.bx("fe", s * 0.30 - 0.018, 0.423, -0.242, s * 0.30 + 0.018, 0.430, 0.243, 0.0, "b")
		p.tube("rope", PackedVector3Array([Vector3(s * 0.462, 0.28, -0.08), Vector3(s * 0.490, 0.20, -0.05), Vector3(s * 0.492, 0.19, 0.05), Vector3(s * 0.462, 0.28, 0.08)]), 0.010, 6)
	p.bx("fe", -0.045, 0.25, 0.228, 0.045, 0.37, 0.238, 0.003, "n")
	p.lathe_z("cu.bk", Vector3(0, 0.30, 0.2385), 0.009, 0.0006, 10)
	return nm


static func _book(k: Cd, key: String, x: float, w: float, h: float, y := 1.526) -> void:
	k.bx(key, x, y, 0.035, x + w, y + h, 0.035 + h * 0.70, 0.003, "b")


## he will be a soldier: his books are three, and the point of a sword that broke
static func _of_the_first(k: Cd) -> void:
	for j in 3:
		_book(k, ["le.#4a2018", "le.#241f1b", "le.#4a2018"][j], -0.60 + 0.052 * j, 0.047, 0.225)
	k.bx("wal", -0.10, 1.526, 0.07, 0.10, 1.552, 0.14, 0.003, "b")
	k.plate("steel", PackedVector2Array([v2(-0.018, 1.550), v2(-0.016, 1.690), v2(0.0, 1.735), v2(0.016, 1.690), v2(0.019, 1.562), v2(0.004, 1.571)]), 0.106)
	k.plate("steel", PackedVector2Array([v2(-0.018, 1.550), v2(-0.016, 1.690), v2(0.0, 1.735), v2(0.016, 1.690), v2(0.019, 1.562), v2(0.004, 1.571)]), 0.102, {"back": true})
	k.bx("cu.#5b5f5d", -0.34, 1.526, 0.08, -0.19, 1.549, 0.13, 0.003, "b")
	k.push(Transform3D(Basis(Vector3.UP, 0.12) * Basis(Vector3.RIGHT, -0.24), Vector3(0.215, 1.526, 0.115)))      # his card: whose it is, and when, and that it was a real one
	k.bx("page.a", -0.050, 0.0, -0.0012, 0.050, 0.070, 0.0012, 0.0)
	for q: Array in [[0.052, 0.036], [0.038, 0.040], [0.024, 0.022]]:
		k.quad("cu.bk", Vector3(-0.040, q[0], 0.0016), Vector3(-0.040 + 2.0 * float(q[1]), q[0], 0.0016), Vector3(-0.040 + 2.0 * float(q[1]), float(q[0]) + 0.0032, 0.0016), Vector3(-0.040, float(q[0]) + 0.0032, 0.0016), Vector3.BACK)
	k.pop()


## he will be an astronomer: a quadrant on its nail, and a tube to look through
static func _of_the_second(k: Cd) -> void:
	for j in 7:
		_book(k, ["mu.cm", "le.#22302b", "mu.cm", "le.#5f4a33", "mu.cm", "mu.cm", "le.#22302b"][j], -0.62 + 0.036 * j, 0.032, [0.20, 0.23, 0.20, 0.245, 0.20, 0.20, 0.215][j])
	k.push(Transform3D(Basis(Vector3.BACK, -0.10), Vector3(-0.22, 1.548, 0.10)))
	for q: Array in [[0.0, 0.16, 0.022], [0.15, 0.30, 0.018], [0.29, 0.40, 0.014]]:
		k.tube("brass", PackedVector3Array([Vector3(q[0], 0, 0), Vector3(q[1], 0, 0)]), q[2], 16, true)
	k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.12, 2.30, 0.012)))
	k.tube("fe", PackedVector3Array([Vector3(0, 0, -0.012), Vector3(0, 0.004, 0.03)]), 0.004, 6, true)
	var fan := PackedVector2Array([v2(0, 0)])
	for j in 21:
		var a := -PI * 0.75 + PI * 0.5 * j / 20.0
		fan.append(v2(cos(a), sin(a)) * 0.30)
	k.plate("brass", fan, 0.006)
	k.rule("brass", Cd.up3(fan, 0.0), Cd.up3(fan, 0.006), 1.0, true)
	for j in 19:
		var a := -PI * 0.75 + PI * 0.5 * j / 18.0
		var d := v2(cos(a), sin(a))
		var s := v2(-d.y, d.x) * 0.0011
		k.plate("cu.bk", PackedVector2Array([d * (0.262 if j % 3 == 0 else 0.276) - s, d * 0.292 - s, d * 0.292 + s, d * (0.262 if j % 3 == 0 else 0.276) + s]), 0.0068)
	k.tube("mu.cm", PackedVector3Array([Vector3(0, 0, 0.012), Vector3(0, -0.36, 0.012)]), 0.0010, 4)
	k.lathe_at("fe", v2(0.0, 0.012), PackedVector2Array([v2(0.0, -0.400), v2(0.009, -0.375), v2(0.0, -0.355)]), 8)
	k.pop()


## the youngest does not say what he will be. He has stones, and they lie in the order of their size
static func _of_the_third(k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 733
	var x := -0.62
	for j in 13:
		var s := 0.011 * pow(1.155, j)
		x += s * 1.08
		k.push(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 1.05, s * 0.72, s * 0.90)), Vector3(x, 1.526 + s * 0.70, 0.10)))
		k.ball(["cu.#6f6a60", "serp", "cu.#8b8475", "porph", "basp", "cu.#59635f"][rng.randi() % 6], Vector3.ZERO, 1.0, 14)
		k.pop()
		x += s * 1.08 + 0.008
	var nm := "pr_shell"      # and one that was something once
	if not k.has_part(nm):
		var p := k.piece(nm)
		var l := PackedVector3Array()
		var w := PackedFloat32Array()
		for j in 90:
			var a := TAU * 3.1 * j / 89.0
			var rr := 0.010 * exp(0.108 * a)
			l.append(Vector3(cos(a) * rr, sin(a) * rr, 0.0))
			w.append(rr * 0.30)
		p.tube("cu.#7d6f58", l, w, 10, true)
	k.put(nm, Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0.0, 1.98, 0.030)))
	k.tube("fe", PackedVector3Array([Vector3(0.0, 1.985, 0.0), Vector3(0.0, 1.99, 0.045)]), 0.003, 5, true)


# ------------------------------------------------------------------ two windows and three desks
static func _desks(z: Node3D, k: Cd) -> void:
	var at: Array = [-6.8, 6.8, -3.25]      # the last has none
	for i in 3:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(X1, 0.0, at[i])))
		k.put(_desk(k), Transform3D.IDENTITY)
		k.sol_box(-0.66, 0.0, 0.04, 0.66, 0.78, 0.68)
		k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, PI + [0.12, -0.05, 0.55][i]), Vector3([0.03, -0.06, 0.20][i], 0.0, [0.92, 0.86, 1.12][i])))
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.777, 0.36)))
		match i:
			0:      # a page he has not got on with
				_sheet(k, -0.06, 0.05, 0.10, 0)
			1:
				for j in 5:
					_sheet(k, -0.20 + 0.09 * j, 0.03 - 0.02 * j, 0.5 * j - 0.7, j)
			2:
				for j in 2:
					_sheet(k, -0.12 - 0.13 * j, 0.03, -0.25 + 0.2 * j, 7 + j)
				k.push(Transform3D(Basis(Vector3.UP, 0.06), Vector3(0.11, 0.0062, 0.05)))      # one with nothing on it but a stone, and a line round the stone
				k.flat("pp.#d8cdb2", Cd.rect2(-0.115, -0.16, 0.115, 0.16), 0.0, true)
				k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, 0.62, 0.82)), Vector3(0.004, 0.0095, 0.006)))
				k.ball("cu.#6b6a66", Vector3.ZERO, 0.0165, 14)
				k.pop()
				var ro := PackedVector2Array()
				var ri := PackedVector2Array()
				for a in 41:
					var u := TAU * a / 40.0
					var q := v2(0.004 + cos(u) * (0.0215 + 0.0006 * sin(u * 3.0)), 0.006 + sin(u) * (0.0180 + 0.0006 * cos(u * 2.0)))
					ro.append(q + v2(cos(u), sin(u)) * 0.0007)
					ri.append(q - v2(cos(u), sin(u)) * 0.0007)
				k.band("cu.bk", ro, ri, 0.0006, true)
				k.pop()
				k.put(Winter._light(k), Transform3D(Basis.IDENTITY, Vector3(-0.46, 0.0, -0.14)))
		k.lathe_at("gz.#143e46", v2(0.46, -0.15), PackedVector2Array([v2(0.030, 0.0), v2(0.032, 0.030), v2(0.012, 0.042), v2(0.013, 0.052), v2(0.009, 0.052), v2(0.0, 0.045)]), 14)
		k.tube("mu.cm", PackedVector3Array([Vector3(0.36, 0.004, -0.10), Vector3(0.33, 0.006, 0.05), Vector3(0.315, 0.005, 0.11)]), [0.0035, 0.0022, 0.0008], 5, true)
		k.pop()
		k.pop()
		z.thing({"id": "harem.princes.desk.%d" % (i + 1), "p": Vector3(X1 + 0.0 - 0.35, 0.8, at[i]), "kind": "read", "reach": 1.9})
	z.omni(Vector3(X1 - 0.24, 1.02, float(at[2]) - 0.46), Color(1.0, 0.76, 0.46), 0.55, 4.5, EVE.merged({"gi": 1.0, "fog": 0.3, "shadow": true}))


## a sheet with a piece of one of the curves on it
static func _sheet(k: Cd, x: float, y: float, turn: float, j: int) -> void:
	k.push(Transform3D(Basis(Vector3.UP, turn), Vector3(x, 0.0010 + 0.0022 * (j % 7), y)))
	k.flat("pp.#d8cdb2", Cd.rect2(-0.115, -0.16, 0.115, 0.16), 0.0, true)
	var was := v2(-0.095, 0.12)
	for i in range(1, 17):
		var t := i / 16.0
		var now := v2(lerpf(-0.095, 0.095, t), 0.12 - (0.10 + 0.02 * (j % 4)) * sin(PI * t) * (1.0 + 0.4 * t))
		var s := (now - was).normalized().orthogonal() * 0.0011
		k.flat("cu.bk", PackedVector2Array([was - s, now - s, now + s, was + s]), 0.0005, true)
		was = now
	for i in 3 + j % 3:
		k.flat("cu.bk", Cd.rect2(-0.09, -0.13 + 0.014 * i, 0.02 + 0.017 * ((i * 3 + j) % 4), -0.1285 + 0.014 * i), 0.0005, true)
	k.pop()


static func _desk(k: Cd) -> String:
	var nm := "pr_desk"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.bx("wal", -0.66, 0.745, 0.03, 0.66, 0.777, 0.68, 0.005, "")
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			p.tube("wal", PackedVector3Array([Vector3(s * 0.52, 0.0, 0.355 + t * 0.27), Vector3(s * 0.52, 0.74, 0.355 + t * 0.10)]), 0.021, 8, true)
		p.bx("wal", s * 0.52 - 0.022, 0.70, 0.18, s * 0.52 + 0.022, 0.746, 0.53, 0.004, "")
		p.tube("wal", PackedVector3Array([Vector3(s * 0.52, 0.22, 0.17), Vector3(s * 0.52, 0.22, 0.54)]), 0.012, 7)
	p.tube("wal", PackedVector3Array([Vector3(-0.52, 0.22, 0.355), Vector3(0.52, 0.22, 0.355)]), 0.013, 7)
	return nm


# ------------------------------------------------------------------ the two ends
## in the north they are taught to hit things: a post, and three swords of ash that are not of the same length any more
static func _north(z: Node3D, k: Cd) -> void:
	var wall := Transform3D(Basis.IDENTITY, Vector3(-14.6, 0.0, Z0))
	var short := Cd.new()
	k.push(wall)
	for j in 3:
		var y := 1.18 + 0.24 * j
		var l: float = [0.98, 0.86, 0.71][j]
		for s: float in [-0.30, 0.30]:
			k.tube("fe", Cd.bend(PackedVector3Array([Vector3(s, y - 0.030, 0.0), Vector3(s, y - 0.030, 0.075), Vector3(s, y + 0.015, 0.075)]), 0.012, 3), 0.005, 6, true)
		var s := k if j < 2 else short      # (the shortest can be taken down)
		s.push(Transform3D(Basis.IDENTITY, Vector3(-0.46, y, 0.045)) if j < 2 else Transform3D.IDENTITY)
		s.bx("willow", 0.17, -0.020, -0.007, l, 0.020, 0.007, 0.005, "")
		s.bx("wal", 0.145, -0.075, -0.013, 0.172, 0.075, 0.013, 0.005, "")
		s.tube("le.#3f2313", PackedVector3Array([Vector3(0.0, 0, 0), Vector3(0.147, 0, 0)]), 0.014, 9, true)
		s.pop()
	k.pop()
	var down: Node3D = z.mover("AshSword", short, wall * Transform3D(Basis.IDENTITY, Vector3(-0.46, 1.66, 0.045)))
	# the post: a trunk in a foot of stone, bound with rope; it has been hit at three heights, and at the lowest most often
	const P := Vector3(-14.4, 0.0, -9.7)
	k.push(Transform3D(Basis(Vector3.UP, 0.4), P))
	k.lathe(SLATE, PackedVector2Array([v2(0.30, 0.0), v2(0.30, 0.13), v2(0.28, 0.15), v2(0.10, 0.15)]), 24)
	var prof := PackedVector2Array()
	for i in 45:
		var y := lerpf(0.14, 1.72, i / 44.0)
		var w := 0.105
		for q: Array in [[0.86, 0.034], [1.14, 0.024], [1.40, 0.015]]:
			w -= float(q[1]) * exp(-pow((y - float(q[0])) / 0.050, 2.0))
		prof.append(v2(w, y))
	prof.append(v2(0.085, 1.745))
	prof.append(v2(0.0, 1.75))
	k.lathe("beam.k", prof, 20)
	for q: Array in [[0.98, 1.05], [1.23, 1.31], [1.49, 1.60]]:
		var l := PackedVector3Array()
		var m := int(roundf((float(q[1]) - float(q[0])) / 0.021)) * 16
		for i in m + 1:
			var a := TAU * i / 16.0
			l.append(Vector3(cos(a) * 0.113, lerpf(q[0], q[1], float(i) / m), sin(a) * 0.113))
		k.tube("rope", l, 0.0105, 6, true)
	k.pop()
	k.sol_cyl(P, 0.16, 1.75)
	k.flat("reedm", Cd.moved(Cd.ring(40, 1.25), v2(P.x, P.z)), 0.008)
	k.band("wo.#5a2a20", Cd.moved(Cd.ring(40, 1.29), v2(P.x, P.z)), Cd.moved(Cd.ring(40, 1.24), v2(P.x, P.z)), 0.010, true)
	z.thing({"id": "harem.princes.post", "p": P + Vector3(0, 1.1, 0), "kind": "look", "reach": 2.2})
	z.thing({"id": "harem.princes.swords", "p": Vector3(-14.6, 1.4, Z0 + 0.1), "kind": "take", "reach": 2.2, "nodes": [down]})


## in the south they are taught everything else. On a small table stands a game that is played by letter with the eldest of the four, who has been sent to Phēr to be the heir
static func _south(z: Node3D, k: Cd, r: Dictionary) -> void:
	for q: Array in [[1.55, 4.15], [-4.15, -1.15]]:
		Sets.shelves(z, r, 2, q[0], q[1], 2.62, ["books", "scrolls", "books", "books"], {"wood": "wal", "d": 0.34, "n": 6})
	z.thing({"id": "harem.princes.books", "p": Vector3(-14.1, 1.5, Z1 - 0.2), "kind": "look", "reach": 2.4})
	const T := Vector3(-14.7, 0.0, 9.35)
	k.push(Transform3D(Basis(Vector3.UP, 0.06), T))
	k.lathe("wal", PackedVector2Array([v2(0.24, 0.0), v2(0.24, 0.020), v2(0.10, 0.055), v2(0.036, 0.11), v2(0.030, 0.34), v2(0.046, 0.46), v2(0.030, 0.58), v2(0.060, 0.70), v2(0.20, 0.715)]), 24)
	k.bx("wal", -0.37, 0.715, -0.33, 0.37, 0.745, 0.33, 0.006, "")
	k.sol_box(-0.37, 0.0, -0.33, 0.37, 0.75, 0.33)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-0.08, 0.745, 0.0)))
	k.bx("wal", -0.225, 0.0, -0.225, 0.225, 0.016, 0.225, 0.004, "b")
	for a in 8:
		for b in 8:
			k.flat("pt.#b09a72" if (a + b) % 2 == 0 else "pt.#2b221b", Cd.rect2(-0.2 + 0.05 * a, -0.2 + 0.05 * b, -0.15 + 0.05 * a, -0.15 + 0.05 * b), 0.0164, true)
	# (white has the move, and has had it since the spring)
	for q: Array in [[0, 6, 0, 0], [1, 5, 0, 0], [2, 6, 0, 0], [5, 6, 0, 0], [6, 5, 0, 0], [7, 6, 0, 0], [6, 7, 5, 0], [5, 7, 1, 0], [3, 7, 4, 0], [2, 4, 2, 0],
			[0, 1, 0, 1], [1, 2, 0, 1], [5, 1, 0, 1], [6, 2, 0, 1], [7, 1, 0, 1], [4, 3, 0, 1], [6, 0, 5, 1], [4, 0, 1, 1], [5, 4, 3, 1], [7, 5, 4, 1]]:
		k.put(_man(k, q[2], q[3]), Transform3D(Basis(Vector3.UP, 0.7 * (int(q[0]) * 3 + int(q[1]))), Vector3(-0.175 + 0.05 * int(q[0]), 0.0166, -0.175 + 0.05 * int(q[1]))))
	k.pop()
	for j in 9:      # what he has written with it
		k.push(Transform3D(Basis(Vector3.UP, 0.09 * sin(j * 2.3)), Vector3(0.265, 0.745 + 0.0028 * j, -0.10)))
		k.bx("pp.#d8cdb2", -0.075, 0.0, -0.05, 0.075, 0.0024, 0.05, 0.0, "b")
		k.pop()
	k.lathe_at("lq.ox", v2(0.27, -0.10), PackedVector2Array([v2(0.0135, 0.770), v2(0.0145, 0.7725), v2(0.0, 0.774)]), 12)
	for s: float in [-1.0, 1.0]:
		k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, 0.0 if s < 0.0 else PI + 0.7), Vector3(-0.08 + (0.0 if s < 0.0 else 0.16), 0.0, s * (0.50 if s < 0.0 else 0.80))))
	k.pop()
	z.thing({"id": "harem.princes.game", "p": T + Vector3(0, 0.8, 0), "kind": "look", "reach": 2.0})
	z.thing({"id": "harem.princes.letters", "p": T + Vector3(0.27, 0.8, -0.1), "kind": "read", "reach": 2.0})


## a man of the game: 0 foot, 1 tower, 2 horse (they play with a plain slanted one), 3 bishop, 4 minister, 5 sultan; of horn or of black wood
static func _man(k: Cd, what: int, side: int) -> String:
	var nm := "pr_man_%d_%d" % [what, side]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var key := "horn" if side == 0 else "lq.#15110e"
	var h: float = [0.030, 0.034, 0.038, 0.046, 0.054, 0.062][what]
	var w: float = [0.0105, 0.013, 0.013, 0.0125, 0.0145, 0.0155][what]
	match what:
		1:
			p.lathe(key, PackedVector2Array([v2(w, 0.0), v2(w, 0.005), v2(w * 0.72, 0.010), v2(w * 0.66, h * 0.70), v2(w * 0.95, h * 0.80), v2(w * 0.95, h), v2(0.0, h)]), 14)
		2:
			p.taper(key, Cd.ring(14, w), 0.0, Cd.ring(14, w * 0.62), h * 0.55)
			p.taper(key, Cd.ring(14, w * 0.62), h * 0.55, Cd.moved(Cd.ring(14, w * 0.50), v2(0.006, 0.0)), h)
		_:
			p.lathe(key, PackedVector2Array([v2(w, 0.0), v2(w, 0.005), v2(w * 0.60, 0.011), v2(w * 0.34, h * 0.58), v2(w * 0.72, h * 0.64), v2(w * 0.40, h * 0.69), v2(w * 0.62, h * 0.82), v2(w * 0.36, h * 0.96), v2(0.0, h)]), 14)
	return nm
