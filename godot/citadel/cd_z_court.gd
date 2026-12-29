extends RefCounted
## THE COURT OF THE THOUSAND (2026-12-24): "five miles meandering with a mazy motion". The queue for the Sultan's ear is a river. Round the fountain in the
## middle lies an eight-spoked wheel of slate; between its spokes the water winds in two arms, out and back and out again, and beside it stand a thousand
## place-stones, numbered in lines of brass nails. One queues against the stream. The two arms end at the Swallow, by the gate, where the water goes down to the
## Sunless Sea. The fountain breathes: a minute's silence, then half a minute of five jets as high as a house, which come down on the bronze "like rebounding hail, or
## chaffy grain beneath the thresher's flail". On either side an arcade of brick and blue tile with something white in flower on it, and from it to the wheel an avenue of cypresses.
## Axes: the world's, the zone's middle at (0, -1.5, 60): the gate is to the north (-z), the palace to the south.
const Cd := preload("res://citadel/cd_kit.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Water := preload("res://citadel/cd_water.gd")
const Life := preload("res://citadel/cd_life.gd")
const Inside = preload("res://citadel/cd_z_court_rooms.gd")
const Traces := preload("res://citadel/cd_traces.gd")
const Joiner := preload("res://citadel/cd_joiner.gd")

const T22 := 0.41421356
const C22 := 0.92387953
const HUB := 4.55              # the basin: from its middle to its side
const KERB := 5.10
const IN := 7.6                # the walk round it ends, the wheel begins
const A0 := 8.6                # the first channel
const PITCH := 1.8
const LINES := 7
const OUT := 20.6              # the wheel's rim
const RIM := 22.0
const CH := 0.40               # a channel
const DEEP := 0.36
const HALVES := [2.4, 1.5, 1.5, 1.5, 1.7]      # the spokes, from the south round to the north: half their breadth
const SWALLOW := Vector2(0, -31)
const WET := -0.06             # the water in the basin
const N0 := -45.6              # the yard
const S0 := 35.4
const E0 := 50.0
const TALL := 8.2              # the arcades' parapet
const LID := 6.5               # ... their ceiling
const BAY := 8.4               # the portal
const ISLES := [[-28.5, -28.5, "iron.l", 1.2, ["penst", "sprig", "firelily"], "cr"], [28.5, -28.5, "maple", 1.5, ["fireweed", "sprig", "boon.wh"], "vi"],
	[-28.5, 27.0, "lattice", 1.05, ["lobelia", "sprig", "daisy"], "bl"], [28.5, 27.0, "haze", 1.15, ["iris", "sprig", "snow"], "gr"]]      # [x, z, its tree, how large, its rings of flowers, its name]
const WARM := Color(1.0, 0.78, 0.50)
const EVE := {"role": "eve"}
const YARD := "fi.yard"         # the court is laid in red sandstone, a net of stars drawn over it in pale lines; the wheel lies in it like something cut out of ivory
const RAY := "cu.#6e6963"
const CLOTHS := ["da.#c98f24", "da.#a8241c", "da.#2f9a98", "da.#1f6d48", "da.#62358a", "da.#22609a", "mu.wh", "da.#d2701f"]      # the eight Orders'


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var arms := [arm(-1.0), arm(1.0)]
	_wheel(z, k, arms)
	_stones(z, k)
	_yard(z, k)
	_fountain(z, k)
	_swallow(z, k)
	_isles(z, k)
	for e: float in [-1.0, 1.0]:
		_arcade(z, k, e)
	_north(z, k)
	_things(z, k)
	Inside.build(z)
	Life.swallows(z, Vector3(0.0, 11.5, 0.0), Vector3(42.0, 6.5, 28.0), 18)
	Life.flutter(z, 56, {"kinds": [Life.SWALLOWTAIL, Life.PALE, Life.FRITILLARY]})
	z.set_meta("start", [Vector3(0.0, 0.05, -38.0), 180.0])


# ------------------------------------------------------------------ the wheel
## towards the spoke at th (0 the south, a half turn the north) on the west (e -1) or the east side; and the way th grows
static func way(e: float, th: float) -> Vector2:
	return v2(e * sin(th), cos(th))


static func along(e: float, th: float) -> Vector2:
	return v2(e * cos(th), -sin(th))


## one arm of the river, the middle of its channel: from the basin, out through one eighth of the wheel, back through the next, to the Swallow
static func arm(e: float) -> PackedVector2Array:
	var out := PackedVector2Array([v2(e * (HALVES[0] + CH * 0.5), KERB - 0.1)])
	for i in 4:
		var m := way(e, PI / 8 + PI / 4 * i)
		var t := along(e, PI / 8 + PI / 4 * i)
		for q in LINES:
			var a := A0 + PITCH * (q if i % 2 == 0 else LINES - 1 - q)
			var lo := -(a * T22 - (float(HALVES[i]) + CH * 0.5) / C22)
			var hi := a * T22 - (float(HALVES[i + 1]) + CH * 0.5) / C22
			out.append(m * a + t * (lo if q % 2 == 0 else hi))
			out.append(m * a + t * (hi if q % 2 == 0 else lo))
	out.append(v2(e * 1.05, out[-1].y))
	out.append(v2(e * 1.05, SWALLOW.y + 2.95))
	return out


static func _oct(apothem: float) -> PackedVector2Array:
	return Cd.ring(8, apothem / C22, Vector2.ZERO, 0.0)


static func _minus(p: PackedVector2Array, holes: Array) -> Array:
	var out: Array = [p]
	for h: PackedVector2Array in holes:
		var nx: Array = []
		for q: PackedVector2Array in out:
			nx.append_array(Geometry2D.clip_polygons(q, h))
		out = nx
	return out.filter(func(q: PackedVector2Array) -> bool: return absf(Cd.area2(q)) > 0.01)


static func _wheel(z: Node3D, k: Cd, arms: Array) -> void:
	var cuts: Array = []
	for a: PackedVector2Array in arms:
		cuts.append_array(Geometry2D.offset_polyline(a, CH * 0.5, Geometry2D.JOIN_MITER, Geometry2D.END_BUTT))
	cuts.append(Cd.rect2(-0.4, KERB - 0.2, 0.4, 21.0))      # what comes down from the palace, in the middle of the southern spoke
	# the strips one stands on, two shades of the one stone by turns, and the turns change about from one eighth to the next
	for e: float in [-1.0, 1.0]:
		for i in 4:
			var m := way(e, PI / 8 + PI / 4 * i)
			var t := along(e, PI / 8 + PI / 4 * i)
			var f := func(a: float, s: float) -> Vector2: return m * a + t * (-(a * T22 - float(HALVES[i]) / C22) if s < 0.0 else a * T22 - float(HALVES[i + 1]) / C22)
			var wedge := PackedVector2Array([f.call(IN, -1.0), f.call(IN, 1.0), f.call(OUT, 1.0), f.call(OUT, -1.0)])
			for p: PackedVector2Array in _minus(wedge, cuts):
				var c := Vector2.ZERO
				for q in p:
					c += q / p.size()
				var j := floori((c.dot(m) - A0) / PITCH)
				k.flat("cu.#3f595b" if posmod(j + i + (0 if e < 0.0 else 1), 2) == 0 else "cu.#667c77", p, 0.0)      # (blue-green slate: pale, it was a street crossing)
	# the wheel itself: hub, spokes, rim
	var spokes: Array = []
	for i in 5:
		for e: float in ([-1.0] if i == 0 or i == 4 else [-1.0, 1.0]):
			var d := way(e, PI / 4 * i)
			var s := v2(-d.y, d.x) * float(HALVES[i])
			var bar := PackedVector2Array([d * 4.0 - s, d * 4.0 + s, d * 26.0 + s, d * 26.0 - s])
			for p: PackedVector2Array in Geometry2D.intersect_polygons(bar, _oct(OUT)):
				for q: PackedVector2Array in Geometry2D.clip_polygons(p, _oct(IN)):
					spokes.append(q)
	for p: PackedVector2Array in spokes:
		for q: PackedVector2Array in _minus(p, cuts):
			k.flat(RAY, q, 0.0)
	var pool := Cd.rect2(-4.05, 20.55, 4.05, 26.0)
	for i in 8:
		var u := _slice(i, KERB, IN)
		for q: PackedVector2Array in _minus(u, cuts):
			k.flat(RAY, q, 0.0)
		for q: PackedVector2Array in _minus(_slice(i, OUT, RIM), [pool] + cuts):
			k.flat(RAY, q, 0.0)
	# the walls of the channels, tiled, and the water in them, which sinks as it goes
	for c: PackedVector2Array in cuts:
		var sg := 1.0 if Cd.area2(c) > 0.0 else -1.0
		for j in c.size():
			var a := c[j]
			var b := c[(j + 1) % c.size()]
			var n := v2(-(b - a).y, (b - a).x) * sg
			if a.distance_to(b) > 0.02:
				k.quad("gz.tq", Vector3(a.x, -DEEP, a.y), Vector3(b.x, -DEEP, b.y), Vector3(b.x, 0, b.y), Vector3(a.x, 0, a.y), Vector3(n.x, 0, n.y))
	for a: PackedVector2Array in arms:
		var L := 0.0
		for j in a.size() - 1:
			L += a[j].distance_to(a[j + 1])
		var ys := PackedFloat32Array([WET])
		var run := 0.0
		for j in a.size() - 1:
			run += a[j].distance_to(a[j + 1])
			ys.append(lerpf(WET, -0.26, run / L))
		Flow.ribbon(k, "wa.maze", a, CH, ys)
	Flow.ribbon(k, "wa.maze", PackedVector2Array([v2(0, 21.2), v2(0, KERB - 0.15)]), 0.8, [-0.04, WET])
	for x: float in [6.05, 6.85]:      # flat stones over the wide one, where the walk crosses it
		k.bx("cu.cm", -0.62, -0.05, x - 0.32, 0.62, 0.022, x + 0.32, 0.015, "b")
	for i in 8:      # a wheel of brass at every joint of the rim
		var p := way(1.0, PI / 4 * i) * (OUT + RIM) * 0.5 / C22
		if i != 0:
			var nm: String = k.wheel_part("brass", 8, 0.010)
			k.put(nm, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5).scaled(Vector3.ONE * 0.52), Vector3(p.x, 0.004, p.y)))


## the i-th eighth of the ring between two octagons
static func _slice(i: int, a: float, b: float) -> PackedVector2Array:
	var o0 := _oct(a)
	var o1 := _oct(b)
	return PackedVector2Array([o0[i], o0[(i + 1) % 8], o1[(i + 1) % 8], o1[i]])


## a thousand places, half to an arm, the lowest number nearest the stairs: three lines of nails to a stone (hundreds, tens, ones), so the thousandth has none
static func _stones(z: Node3D, k: Cd) -> void:
	var n := 0
	for e: float in [-1.0, 1.0]:
		for i in 4:
			var m := way(e, PI / 8 + PI / 4 * i)
			var t := along(e, PI / 8 + PI / 4 * i)
			var rows: Array = []
			var L := 0.0
			for q in LINES:
				var j := q if i % 2 == 0 else LINES - 1 - q
				var a := A0 + PITCH * (j + 0.5) if j < LINES - 1 else (A0 + PITCH * (LINES - 1) + CH * 0.5 + OUT) * 0.5
				var lo := -(a * T22 - float(HALVES[i]) / C22) + 0.72
				var hi := a * T22 - float(HALVES[i + 1]) / C22 - 0.72
				rows.append([a, lo if q % 2 == 1 else hi, hi if q % 2 == 1 else lo])
				L += hi - lo
			var gap := L / 125.0
			var at := gap * 0.5
			for q in rows.size():
				var a: float = rows[q][0]
				var u0: float = rows[q][1]
				var u1: float = rows[q][2]
				var one := absf(u1 - u0)
				var sg := signf(u1 - u0)
				while at < one and n < (500 if e < 0.0 else 1000):
					n += 1
					if n > (125 * (i + 1) if e < 0.0 else 500 + 125 * (i + 1)):
						n -= 1
						break
					_stone(k, m * a + t * (u0 + sg * at), -t * sg, n % 1000)
					if Traces.KEPT.has(n):      # (somebody is coming back to it)
						Traces.keeps(k, Traces.KEPT[n], m * a + t * (u0 + sg * at), -t * sg)
						var on_ := m * a + t * (u0 + sg * at)
						z.thing({"id": "court.kept", "p": Vector3(on_.x, 0.14, on_.y), "kind": "look", "reach": 2.0})
					at += gap
				at -= one
				at = maxf(at, 0.0)
			while n < (125 * (i + 1) if e < 0.0 else 500 + 125 * (i + 1)):      # (rounding never loses a place)
				n += 1
				_stone(k, m * float(rows[-1][0]) + t * (float(rows[-1][2])), -t * signf(float(rows[-1][2]) - float(rows[-1][1])), n % 1000)
	z.set_meta("stones", n)
	z.thing({"id": "court.stone", "p": Vector3(-3.3, 0.1, 9.4), "kind": "look", "reach": 2.2})
	z.thing({"id": "court.blank", "p": Vector3(4.91, 0.1, -8.25), "kind": "look", "reach": 2.0})
	Traces.hop(z, k, "court.hop", v2(-26.4, 5.4), v2(0, 1))


## one stone at p, read by who walks along f
static func _stone(k: Cd, p: Vector2, f: Vector2, n: int) -> void:
	var r := v2(-f.y, f.x)
	var digits := [n / 100, (n / 10) % 10, n % 10]
	const H := 0.36
	var P := func(x: float, y: float) -> Vector3: return Vector3(p.x + r.x * x + f.x * y, 0.006, p.y + r.y * x + f.y * y)
	for j in 3:
		var x0 := -H * 0.5 + H / 3.0 * j
		k.piece_of("pi.pips", P.call(x0, -H * 0.5), P.call(x0 + H / 3.0, -H * 0.5), P.call(x0 + H / 3.0, H * 0.5), P.call(x0, H * 0.5), Rect2(float(digits[j]) / 10.0, 0.0, 0.1, 1.0))


# ------------------------------------------------------------------ the yard round it
## what the paving leaves open
static func _holes() -> Array:
	var out: Array = [Cd.rect2(-14.8, 23.4, 14.8, S0 + 1.0), Cd.ring(24, 3.36, SWALLOW, 0.0), Cd.rect2(-4.05, 20.55, 4.05, 26.0)]
	for q: Array in ISLES:
		out.append(Cd.ring(8, 5.5, v2(q[0], q[1]), PI / 8))
	for s: float in [-1.0, 1.0]:
		out.append(Cd.rect2(minf(s * 8.0, s * 48.6), N0 - 0.2, maxf(s * 8.0, s * 48.6), N0 + 2.2))
		out.append(PackedVector2Array([v2(s * 1.05 - 0.2, -28.6), v2(s * 1.05 + 0.2, -28.6), v2(s * 1.05 + 0.2, -OUT), v2(s * 1.05 - 0.2, -OUT)]))
	return out


## the wheel's spokes go on across the yard, each to where one would go by it: [from, to, half its breadth]
static func _rays() -> Array:
	var out: Array = []
	for s: float in [-1.0, 1.0]:
		out.append([v2(s * RIM / C22 - s * 0.05, 0.0), v2(s * (E0 - 0.4), 0.0), 1.7])
		for q: Array in ISLES:
			if signf(q[0]) == s:
				var c := v2(q[0], q[1])
				var d := c.normalized()
				out.append([d * (RIM / C22 - 0.3), c - d * 5.4, 1.4])
		out.append([v2(s * 4.6, -21.2), v2(s * 4.6, N0 + 0.05), 1.4])      # past the Swallow on either hand, to the gate
	return out


static func _ray(q: Array) -> PackedVector2Array:
	var d: Vector2 = ((q[1] as Vector2) - (q[0] as Vector2)).normalized()
	var s := v2(-d.y, d.x) * float(q[2])
	return PackedVector2Array([(q[0] as Vector2) - s, (q[0] as Vector2) + s, (q[1] as Vector2) + s, (q[1] as Vector2) - s])


## one of the ways over the yard: grey flags between two pale edges and two threads of green stone, and down the middle, a stride and a half apart, the stepped square
static func _way(k: Cd, q: Array, rim: PackedVector2Array, holes: Array) -> void:
	var o: Vector2 = q[0]
	var d: Vector2 = ((q[1] as Vector2) - o).normalized()
	var n := v2(-d.y, d.x)
	var L := o.distance_to(q[1])
	var h: float = q[2]
	var laid := func(key: String, s0: float, s1: float, less: Array) -> void:
		var bar := PackedVector2Array([o + n * s0, o + n * s1, o + n * s1 + d * L, o + n * s0 + d * L])
		for a: PackedVector2Array in Geometry2D.clip_polygons(bar, rim):
			for b: PackedVector2Array in _minus(a, holes):
				for c: PackedVector2Array in (Rooms.cut(b, less) if not less.is_empty() else [b]):
					k.flat(key, c, 0.0)
	var signs: Array = []
	var u := 1.5
	while u < L - 0.8:
		var c := o + d * u
		var s := PackedVector2Array()
		for t: Vector2 in [v2(.14, .42), v2(.14, .28), v2(.28, .28), v2(.28, .14), v2(.42, .14)]:
			s.append(t)
		for i in 3:      # (a quarter, turned three times)
			for j in 5:
				var t := s[i * 5 + j]
				s.append(v2(t.y, -t.x))
		var at := PackedVector2Array()
		var inside := PackedVector2Array()
		for t: Vector2 in s:
			at.append(c + d * t.y + n * t.x)
			inside.append(c + d * t.y * 0.72 + n * t.x * 0.72)
		var clear := Geometry2D.intersect_polygons(at, rim).is_empty()
		for f: PackedVector2Array in holes:
			clear = clear and Geometry2D.intersect_polygons(at, f).is_empty()
		if clear:
			signs.append(at)
			k.band("cu.cm", at, inside, 0.0)
			var m := PackedVector2Array([c + d * 0.13, c + n * 0.13, c - d * 0.13, c - n * 0.13])
			for t: PackedVector2Array in Rooms.cut(inside, [m]):
				k.flat("cu.sl", t, 0.0)
			k.flat("amaz", m, 0.0)
		u += 2.3
	for s: float in [-1.0, 1.0]:
		laid.call("cu.cm", minf(s * h, s * (h - 0.12)), maxf(s * h, s * (h - 0.12)), [])
		laid.call(RAY, minf(s * (h - 0.12), s * (h - 0.25)), maxf(s * (h - 0.12), s * (h - 0.25)), [])
		laid.call("amaz", minf(s * (h - 0.25), s * (h - 0.30)), maxf(s * (h - 0.25), s * (h - 0.30)), [])
	laid.call(RAY, -h + 0.30, h - 0.30, signs)


static func _yard(z: Node3D, k: Cd) -> void:
	var yard := Cd.rect2(-E0, N0, E0, S0)
	var holes := _holes()
	var rim := _oct(RIM)
	for q: Array in _rays():
		_way(k, q, rim, holes.slice(3, 7))
		holes.append(_ray(q))
	_borders(z, k)
	# the rings go on beyond the wheel, wider and wider apart, until they meet the walls
	var a := RIM
	var gap := 2.9
	while a < 72.0:
		for part: Array in [[gap, YARD], [0.07, "cu.sl"], [0.30 + gap * 0.03, "cu.cm"], [0.07, "cu.sl"]]:
			var b := a + float(part[0])
			for i in 8:
				for p: PackedVector2Array in Geometry2D.intersect_polygons(_slice(i, a, b), yard):
					var c := Rect2(p[0], Vector2.ZERO)
					for q in p:
						c = c.expand(q)
					var near := holes.filter(func(h: PackedVector2Array) -> bool:
						var hb := Rect2(h[0], Vector2.ZERO)
						for q in h:
							hb = hb.expand(q)
						return hb.intersects(c))
					for q: PackedVector2Array in Rooms.cut(p, near):
						k.flat(part[1], q, 0.0)
			a = b
		gap *= 1.25
	k.sol_box(-E0, -0.6, N0 - 1.0, E0, 0.0, S0)
	for s: float in [-1.0, 1.0]:      # the last of the channels, across the yard to the Swallow
		for e: float in [-0.2, 0.2]:
			k.quad("gz.tq", Vector3(s * 1.05 + e, -DEEP, -28.6), Vector3(s * 1.05 + e, -DEEP, -OUT), Vector3(s * 1.05 + e, 0, -OUT), Vector3(s * 1.05 + e, 0, -28.6), Vector3(-signf(e), 0, 0))


## along the two great rays: beds, blue to the west and fire to the east, and an avenue of cypresses in them; and before every pier of the arcades a tree in a jar
static func _borders(z: Node3D, k: Cd) -> void:
	for e: float in [-1.0, 1.0]:
		for s: float in [-1.0, 1.0]:
			var x0 := minf(e * 25.6, e * 46.4)
			var x1 := maxf(e * 25.6, e * 46.4)
			var z0 := minf(s * 2.1, s * 4.3)
			var z1 := maxf(s * 2.1, s * 4.3)
			var r := Cd.rect2(x0, z0, x1, z1)
			k.prism("kash", r, 0.0, 0.28, {"top": false, "bot": false})
			k.prism("cal", Cd.rect2(x0 - 0.04, z0 - 0.04, x1 + 0.04, z1 + 0.04), 0.28, 0.34, {"top": false, "bot": true})
			k.band("cal", Cd.rect2(x0 - 0.04, z0 - 0.04, x1 + 0.04, z1 + 0.04), Cd.inset(r, 0.14), 0.34)
			k.flat("soil", Cd.inset(r, 0.12), 0.27)
			k.sol_box(x0, 0.0, z0, x1, 0.34, z1)
			z.grow().bed(["iris", "salvia", "lupin", "flaxb", "iris", "indigo"] if e < 0.0 else ["firelily", "poppy", "osmanthus", "saffron", "quin.cr", "themeda"], Cd.inset(r, 0.2), 0.27, 0.31, {"drift": 1.6})
			for j in 5:
				z.grow().put("cypress", Vector3(x0 + (x1 - x0) * (j + 0.5) / 5.0, 0.24, (z0 + z1) * 0.5), INF, 1.05)
		var edge: Array = []
		for q: Array in bays():
			edge.append(float(q[0]) + (-0.5 if q[0] < 0.0 else 0.5) * float(q[1]))
		for j in edge.size():
			if j == 7 or j == 13:
				continue
			var p := Vector3(e * (E0 - 1.35), 0.0, edge[j])
			k.put(Parts.jar(k, 1.05, "gz.tq", "bron"), Transform3D(Basis.IDENTITY, p))
			k.sol_cyl(p, 0.5, 1.0)
			z.grow().put("arbutus", p + Vector3(0, 0.98, 0), INF, 0.42)


# ------------------------------------------------------------------ the fountain that breathes
static func _fountain(z: Node3D, k: Cd) -> void:
	var o0 := _oct(HUB)
	var o1 := _oct(KERB)
	k.band("cal", o1, o0, 0.44)
	k.prism("kash", o1, 0.0, 0.36, {"top": false, "bot": false})
	k.prism("cal", o1, 0.36, 0.44, {"top": false, "bot": false})
	var c0 := o0.duplicate()
	c0.reverse()
	for j in 8:
		var a := o0[j]
		var b := o0[(j + 1) % 8]
		k.quad("gz.tq", Vector3(a.x, -0.7, a.y), Vector3(b.x, -0.7, b.y), Vector3(b.x, 0.44, b.y), Vector3(a.x, 0.44, a.y), Vector3(-(a + b).x, 0, -(a + b).y))
	k.flat("wa.pool", o0, WET)
	var hull := PackedVector3Array()
	for p in o1:
		hull.append(Vector3(p.x, 0.0, p.y))
		hull.append(Vector3(p.x, 0.5, p.y))
	k.sol_hull(hull)
	# the threshing floor: a flower of bronze, its lip in twenty-four leaves
	var rows: Array = []
	for q: Array in [[1.55, -0.7, 0.02], [1.30, 0.05, 0.03], [1.12, 0.40, 0.04], [1.24, 0.72, 0.07], [1.70, 1.02, 0.12], [2.14, 1.20, 0.17], [2.22, 1.30, 0.18]]:
		rows.append([Cd.fluted(q[0], 24, q[2], 0.0, 4, true), q[1]])
	k.loft("bron", rows, true, {"top": false})
	k.lathe("gbeat", PackedVector2Array([v2(0.0, 1.06), v2(1.0, 1.06), v2(1.6, 1.12), v2(2.05, 1.26)]), 48, 0.0, TAU, true)
	k.lathe("gilt", PackedVector2Array([v2(0.62, 1.05), v2(0.58, 1.38), v2(0.40, 1.56), v2(0.14, 1.66), v2(0.10, 1.86), v2(0.0, 1.86)]), 32)
	for j in 4:
		var d := Vector3(cos(PI / 4 + j * PI / 2), 0, sin(PI / 4 + j * PI / 2))
		k.push(Transform3D(Basis(Vector3.UP.cross(d).normalized(), 0.12), d * 1.15 + Vector3(0, 1.05, 0)))
		k.lathe("gilt", PackedVector2Array([v2(0.20, 0.0), v2(0.12, 0.18), v2(0.07, 0.42), v2(0.0, 0.42)]), 16)
		k.pop()
	# what always runs: a thread from every leaf, and two spouts into the two arms
	var f := Flow.new()
	for j in 24:
		var th := TAU * (j + 0.5) / 24.0
		f.arc(Vector3(cos(th) * 2.24, 1.30, sin(th) * 2.24), Vector3(cos(th), 0.25, sin(th)) * 1.5, WET, 0.02, 0.05)
	for s: float in [-1.0, 1.0]:
		f.sheet(PackedVector3Array([Vector3(s * 2.6 - 0.19, WET + 0.10, KERB - 0.02), Vector3(s * 2.6 + 0.19, WET + 0.10, KERB - 0.02)]), Vector3(0, 0, 0.5), WET - 0.02)
	f.build(z, "Threads", {"rate": 1.3})
	Flow.foam(z, Vector3(0, WET + 0.012, 0), 4.2)
	# the breath: five jets on their own nodes, tall as it is deep
	var jets: Array = []
	for j in 5:
		var n := Node3D.new()
		n.name = "Jet%d" % j
		z.add_child(n)
		var h := 12.0 if j == 0 else 9.6
		if j == 0:
			n.position = Vector3(0, 1.86, 0)
		else:
			var d := Vector3(cos(PI / 4 + (j - 1) * PI / 2), 0, sin(PI / 4 + (j - 1) * PI / 2))
			n.transform = Transform3D(Basis(Vector3.UP.cross(d).normalized(), 0.075), d * 1.20 + Vector3(0, 1.46, 0))
		var g := Flow.new()
		g.jet(Vector3.ZERO, h, -1.4, {"r": 0.24 if j == 0 else 0.17, "n": 44 if j == 0 else 28, "wide": 1.5 if j == 0 else 1.2})
		g.build(z, "Plume%d" % j, {"rate": 2.6, "on": n, "flutter": 0.05, "far": 400.0})
		jets.append(n)
	var spray: GPUParticles3D = Flow.spray(z, Vector3(0, 2.0, 0), 9.0, {"amount": 760, "wide": 1.3, "spread": 13.0, "size": 0.12, "far": 200.0})
	_breath(z, jets, spray)
	z.thing({"id": "court.fountain", "p": Vector3(0, 0.9, 4.8), "kind": "look", "reach": 3.4})
	for j in 4:      # lit from under the water at night
		var d := Vector3(cos(j * PI / 2), 0, sin(j * PI / 2)) * 3.4
		z.omni(d + Vector3(0, 0.05, 0), Color(1.0, 0.72, 0.40), 2.6, 9.0, EVE)


## a minute's silence, half a minute's breath
static func _breath(z: Node3D, jets: Array, spray: GPUParticles3D) -> void:
	var st := {"t": Water.FILL + 9.0}
	z.set_meta("breath", st)      # (the Lung breathes with it)
	z.tick(func(dt: float) -> void:
		st["t"] = float(st["t"]) + minf(dt, 0.05)
		var b := Water.breath(st["t"])
		for j in jets.size():
			var n: Node3D = jets[j]
			n.visible = b > 0.01
			n.scale = Vector3(lerpf(0.5, 1.0, b), maxf(0.02, b * (1.0 + 0.035 * sin(st["t"] * 5.0 + j * 1.7))), lerpf(0.5, 1.0, b))
		spray.emitting = b > 0.3)


# ------------------------------------------------------------------ where it goes down
static func _swallow(z: Node3D, k: Cd) -> void:
	const N := 24
	const R := [3.0, 2.72, 2.42, 2.12, 1.84, 1.56, 1.30, 1.06, 0.86]
	const Y := [-0.30, -0.36, -0.50, -0.72, -1.02, -1.42, -1.92, -2.52, -3.30]
	var P := func(j: int, i: float) -> Vector3:
		var th: float = TAU * i / N + 0.17 * j + 0.012 * j * j
		return Vector3(SWALLOW.x + cos(th) * float(R[j]), Y[j], SWALLOW.y + sin(th) * float(R[j]))
	for i in N:
		var key := "blk" if i % 2 == 0 else "cal"
		for j in R.size() - 1:
			var a: Vector3 = P.call(j, i)
			var b: Vector3 = P.call(j, i + 1)
			var c: Vector3 = P.call(j + 1, i + 1)
			var d: Vector3 = P.call(j + 1, i)
			var n: Vector3 = (b - a).cross(d - a).normalized()
			k.quad(key, a, b, c, d, n if n.y > 0.0 else -n)
	k.lathe_at("pt.bk", SWALLOW, PackedVector2Array([v2(0.0, -3.4), v2(0.9, -3.4)]), 24)
	# two streams go round and round it, one from either arm, and leave the stone bare between them
	for s in 2:
		var b = k.buf("wa.swirl")
		var L := 0.0
		for j in R.size() - 1:
			for i in 5:
				var i0 := s * N * 0.5 + 2.6 + i * 1.3 - 6.0
				var q: Array = []
				for t: Array in [[j, i0], [j, i0 + 1.3], [j + 1, i0 + 1.3], [j + 1, i0]]:
					q.append((P.call(t[0], t[1]) as Vector3) + Vector3(0, 0.035, 0))
				var one: float = (q[0] as Vector3).distance_to(q[3])
				var n: Vector3 = ((q[1] as Vector3) - q[0]).cross((q[3] as Vector3) - q[0]).normalized()
				if n.y < 0.0:
					n = -n
				var base: int = b.v.size()
				for t in 4:
					b.v.append(k.xf * (q[t] as Vector3))
					b.n.append((k.xf.basis * n).normalized())
					var tt: Vector3 = (k.xf.basis * ((q[1] as Vector3) - q[0])).normalized()
					b.t.append_array(PackedFloat32Array([tt.x, tt.y, tt.z, 1.0]))
					b.u.append(v2((i + (1 if t == 1 or t == 2 else 0)) * 0.34, L + (one if t > 1 else 0.0)))
				var cw: bool = (b.v[base + 1] - b.v[base]).cross(b.v[base + 2] - b.v[base]).dot(b.n[base]) < 0.0
				b.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3] if cw else [base, base + 2, base + 1, base, base + 3, base + 2]))
			L += (P.call(j, 0) as Vector3).distance_to(P.call(j + 1, 0))
	# its lip, and the rail that keeps a petitioner out of it
	k.lathe_at("cu.bk", SWALLOW, PackedVector2Array([v2(3.40, 0.0), v2(3.40, 0.10), v2(3.36, 0.14), v2(3.05, 0.14), v2(3.0, 0.10), v2(3.0, -0.5)]), 48)
	for i in 16:
		var th := TAU * (i + 0.5) / 16.0
		var p := Vector3(SWALLOW.x + cos(th) * 3.22, 0.13, SWALLOW.y + sin(th) * 3.22)
		k.push(Transform3D(Basis.IDENTITY, p))
		k.lathe("brass", PackedVector2Array([v2(0.07, 0.0), v2(0.045, 0.06), v2(0.028, 0.16), v2(0.028, 0.74), v2(0.05, 0.80), v2(0.028, 0.86), v2(0.05, 0.95), v2(0.0, 1.03)]), 10)
		k.pop()
	for h: Array in [[0.90, 0.026], [0.52, 0.016]]:
		var ring := PackedVector3Array()
		for i in 49:
			ring.append(Vector3(SWALLOW.x + cos(TAU * i / 48.0) * 3.22, 0.13 + float(h[0]), SWALLOW.y + sin(TAU * i / 48.0) * 3.22))
		k.tube("brass", ring, h[1], 8)
	k.sol_cyl(Vector3(SWALLOW.x, 0, SWALLOW.y), 3.4, 1.15)
	z.thing({"id": "court.swallow", "p": Vector3(0, 0.8, SWALLOW.y + 3.4), "kind": "look", "reach": 2.6})
	z.omni(Vector3(SWALLOW.x, -1.6, SWALLOW.y), Color(0.45, 0.75, 1.0), 2.4, 6.0, EVE)


# ------------------------------------------------------------------ the four trees
static func _isles(z: Node3D, k: Cd) -> void:
	for q: Array in ISLES:
		var c := v2(q[0], q[1])
		var hue: String = q[5]
		var R := [5.5, 5.05, 4.2, 3.1, 1.9]
		k.prism("kash", Cd.ring(8, R[0] - 0.04, c, PI / 8), 0.0, 0.40, {"top": false, "bot": false})
		k.prism("cal", Cd.ring(8, R[0], c, PI / 8), 0.40, 0.47, {"top": false, "bot": false})
		k.band("cal", Cd.ring(8, R[0], c, PI / 8), Cd.ring(8, R[1], c, PI / 8), 0.47)
		k.flat("soil", Cd.ring(8, R[1] + 0.02, c, PI / 8), 0.40)
		k.sol_cyl(Vector3(c.x, 0, c.y), 5.3, 0.47)
		# a ring of flowers, a ring of green, and flowers again
		var keys: Array = q[4]
		for j in 3:
			var outer := Cd.ring(8, float(R[j + 1]) - 0.08, c, PI / 8)
			var inner := Cd.ring(8, float(R[j + 2]) + 0.06, c, PI / 8)
			var hole := inner
			z.grow().bed([keys[j]], outer, 0.40, 0.30 if j % 2 == 0 else 0.26, {"keep": func(x: float, y: float) -> bool: return not hole.is_empty() and Geometry2D.is_point_in_polygon(v2(x, y), hole)})
		z.grow().put(str(q[2]), Vector3(c.x, 0.40, c.y), INF, q[3])
		z.thing({"id": "court.tree." + hue, "p": Vector3(c.x, 1.3, c.y) + Vector3(-signf(c.x), 0, -signf(c.y)) * 3.6, "kind": "look", "reach": 2.6})
		z.omni(Vector3(c.x, 1.1, c.y) + Vector3(-signf(c.x), 0, -signf(c.y)) * 1.8, Color(1.0, 0.86, 0.66), 3.2, 11.0, EVE)
	# eight long silks on eight poles, round the wheel: an Order, a colour
	var poles := [[-15.9, 22.4], [15.9, 22.4], [-23.4, 9.7], [23.4, 9.7], [-23.4, -9.7], [23.4, -9.7], [-9.7, -23.4], [9.7, -23.4]]
	for j in 8:
		k.put(_pole(k, CLOTHS[j]), Transform3D(Basis(Vector3.UP, 0.0 if j % 2 == 0 else PI), Vector3(poles[j][0], 0, poles[j][1])))
	z.thing({"id": "court.silks", "p": Vector3(poles[0][0], 1.5, poles[0][1]), "kind": "look", "reach": 3.2})


## a pole ten metres high, and a cloth that hangs from top to bottom of it
static func _pole(k: Cd, silk: String) -> String:
	var nm := "pole_" + silk
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 220.0)
	p.lathe("cu.sl", PackedVector2Array([v2(0.52, 0.0), v2(0.52, 0.28), v2(0.42, 0.34), v2(0.30, 0.46), v2(0.16, 0.50), v2(0.0, 0.50)]), 8)
	p.tube("beam", PackedVector3Array([Vector3(0, 0.4, 0), Vector3(0, 9.6, 0)]), [0.085, 0.05], 12)
	for y: float in [1.2, 3.6, 6.0, 8.4]:
		p.tube("gilt", PackedVector3Array([Vector3(0, y - 0.05, 0), Vector3(0, y + 0.05, 0)]), 0.10, 12, true)
	p.lathe("gilt", PackedVector2Array([v2(0.05, 9.5), v2(0.13, 9.62), v2(0.05, 9.74), v2(0.11, 9.92), v2(0.03, 10.12), v2(0.0, 10.5)]), 14)
	Parts.cloth(p, silk, 0.92, 6.9, 6, 40, func(u: float, v: float) -> Vector3:
		var a := u * (0.4 + 0.6 * v)
		return Vector3(0.07 + 0.92 * u * (1.0 - 0.10 * sin(v * 9.0 + 1.0)), 9.3 - 6.9 * v - 0.16 * u * u, 0.16 * a * sin(v * 11.0 + u * 2.4) + 0.05 * sin(v * 27.0)), true, true)
	p.sol_cyl(Vector3.ZERO, 0.5, 2.6)
	return nm


# ------------------------------------------------------------------ the arcades
## the arches of one side: [middle's z, bay's breadth]
static func bays() -> Array:
	var out: Array = []
	for j in 8:
		out.append([-BAY * 0.5 - (-N0 - BAY * 0.5) / 8.0 * (j + 0.5), (-N0 - BAY * 0.5) / 8.0])
	for j in 6:
		out.append([BAY * 0.5 + (S0 - BAY * 0.5) / 6.0 * (j + 0.5), (S0 - BAY * 0.5) / 6.0])
	return out


## a wall one passes through: its front (with orders and bands), its back, its ends and its top
static func _slab(k: Cd, a: Vector2, b: Vector2, at: Vector2, y1: float, t: float, ops: Array, bands: Array, back: String, o := {}) -> Transform3D:
	k.wall2(a, b, at, 0.0, y1, ops, bands, {"t": t, "solid": true})
	var fr := Cd.wall_frame(a, b, at, 0.0)
	var L := a.distance_to(b)
	k.push(fr * Transform3D(Basis(Vector3.UP, PI), Vector3(L, 0, -t)))
	var holes: Array = []
	for op: Dictionary in ops:
		if not op.get("shut", false):
			var l := Cd.moved(Cd.outline(str(op["head"]), op["w"], op["h"], op.get("n", 8)), v2(L - float(op["s"]), 0.0))
			holes.append(l)
			k.mould("gilt", l, Cd.prof_rope(0.06, 0.035), false)
	k.skin(back, 0.0, L, 0.0, o.get("by", y1), holes, 0.0)
	if float(o.get("by", y1)) < y1 - 0.05:      # (over the roof behind it: from the palace one looks down on that side)
		k.skin("bk.plain", 0.0, L, o["by"], y1, [], 0.0)
	k.pop()
	k.push(fr)
	var key: String = o.get("side", "bk.net")
	for s: float in [0.0, L]:
		k.quad(key, Vector3(s, 0, 0), Vector3(s, 0, -t), Vector3(s, y1, -t), Vector3(s, y1, 0), Vector3(-1.0 if s == 0.0 else 1.0, 0, 0))
	k.bx(str(o.get("cap", "cu.cm")), -0.02, y1 - 0.02, -t - 0.06, L + 0.02, y1 + 0.16, 0.10, 0.03)
	k.pop()
	return fr


static func _arcade(z: Node3D, k: Cd, e: float) -> void:
	var at := v2(0.0, -5.0)
	var list := bays()
	var h2 := BAY * 0.5
	for part: Array in [[N0, -h2], [h2, S0]]:
		var a := v2(e * E0, part[0])
		var b := v2(e * E0, part[1])
		var L := a.distance_to(b)
		var ops: Array = []
		for q: Array in list:
			if q[0] > part[0] and q[0] < part[1]:
				ops.append({"s": float(q[0]) - float(part[0]) if e > 0.0 else float(part[1]) - float(q[0]), "w": 3.62, "h": 5.2, "head": "persian", "n": 10, "orders": [[0.16, -0.045, "cal"], [0.34, 0.06, "gz.tq"], [0.07, 0.05, "cal"]], "rev": "cu.cm", "deep": 1.0})
		var fr := _slab(k, a, b, at, TALL, 1.0, ops, [[0.0, 0.46, "cu.sl", 0.05], [0.46, 6.55, "bk.net"], [6.55, 6.72, "cal", 0.05], [6.72, 7.62, "bk.l"], [7.62, 7.78, "cal", 0.05], [7.78, TALL, "bk.plain"]], "pt.cm", {"by": LID + 0.02})
		k.push(fr)
		for op: Dictionary in ops:      # tile in the corners over every arch
			var s: float = op["s"]
			k.skin("haft", s - 2.44, s + 2.44, 3.46, 6.44, [Cd.hole(op)], 0.012)
			for e2: float in [-1.0, 1.0]:
				k.bx("cal", s + e2 * 2.44 - 0.04, 0.5, -0.01, s + e2 * 2.44 + 0.04, 6.52, 0.035, 0.008, "nb")
		k.frieze("ink.n", ["miles", "momently", "fragments"] if part[0] < 0.0 else ["mazy", "tumult"], 0.0, L, 7.17, 0.66, 0.012, {"gold": "bk.w"})
		k.crest("bk.plain", PackedVector2Array([v2(0, -0.30), v2(L, -0.30)]), TALL + 0.16, 0.52, 0.56, {"kind": "step", "t": 0.22})
		k.pop()
		# what climbs on them
		for op: Dictionary in ops:
			var s: float = op["s"]
			var l := Cd.outline("persian", 4.9, 6.2, 7)
			var line := PackedVector2Array()
			for p in l:
				line.append(p + v2(s, 0.0))
			z.grow().climb(fr, line, 0.42, "boon.wh", {"gap": 0.20, "share": 0.42})
	_portal(z, k, e)
	# within: an arch across it at every pier, a painted sky to every bay
	var x0 := e * 51.0
	var x1 := e * 58.0
	var xm := (x0 + x1) * 0.5
	k.sol_box(minf(e * 49.95, x1), -0.6, N0, maxf(e * 49.95, x1), 0.0, S0)      # (the sills under the arches as well)
	for j in list.size():
		var q: Array = list[j]
		var zz: float = q[0]
		var w: float = q[1]
		var s := -1.0 if zz < 0.0 else 1.0
		k.put(_rib(k), Transform3D(Basis.IDENTITY, Vector3(xm, 0, zz - s * w * 0.5)))
		var r := Cd.rect2(minf(x0, x1), zz - w * 0.5, maxf(x0, x1), zz + w * 0.5)
		k.flat("nstar" if j % 2 == 0 else "gceil", r, LID, false)
		k.flat(RAY, r, 0.0)
		k.flat("zell" if j % 2 == 0 else "mbro", Cd.rect2(xm - 1.7, zz - 1.7, xm + 1.7, zz + 1.7), 0.005)
		k.put(Parts.star_lamp(k, 0.30, 1.5, "g.oil", "bron"), Transform3D(Basis.IDENTITY, Vector3(xm, LID, zz)))
		z.omni(Vector3(xm, LID - 1.8, zz), WARM, 2.6, 8.0, EVE)
	for zz: float in [-h2, h2]:      # (the two that stand by the portal)
		k.put(_rib(k), Transform3D(Basis.IDENTITY, Vector3(xm, 0, zz)))
	# the wall behind
	var r := Rooms.rec(z, "court.arc_w" if e < 0.0 else "court.arc_e")
	var more: Array = []
	for j in list.size():
		var q: Array = list[j]
		var x := (float(q[0]) - (N0 + S0) * 0.5) * e
		if absf(float(q[0]) + 28.0) < 3.0 or e < 0.0 and absf(float(q[0]) - 18.0) < 2.6:
			continue
		more.append({"x": x, "y": 1.35, "w": 2.7, "h": 3.7, "head": "persian", "shut": true, "deep": 0.12, "rev": "gilt", "fill": ["haft", "mtur"][j % 2], "fill_d": 0.11, "pic": false, "orders": [[0.22, -0.03, "gz.tq"], [0.05, 0.05, "gilt"]]})
	var st := {"bands": [[0.0, 0.12, "cu.sl", 0.03], [0.12, 1.12, "kash"], [1.12, 1.24, "cal", 0.03], [1.24, LID, "pt.cm"]], "at": {"court.iwan_w": {"h": 5.75}, "court.iwan_e": {"h": 5.75}}}
	Rooms.walls(z, r, st, {"only": [0, 3 if e < 0.0 else 1], "more": {(3 if e < 0.0 else 1): more}, "h": LID})
	for q: Array in list:      # stone seats along it
		if absf(float(q[0]) + 28.0) < 3.0 or e < 0.0 and absf(float(q[0]) - 18.0) < 2.6:
			continue
		k.put(_seat(k, 3.4), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x1 - e * 0.30, 0.0, float(q[0]))))
	# its roof
	for part: Array in [[N0, -h2], [h2, S0]]:
		k.flat("adobe", Cd.rect2(minf(x0, x1) - 0.1, part[0], maxf(x0, x1) + 0.6, part[1]), LID + 0.5)
	k.flat("adobe", Cd.rect2(minf(x0, x1) - 0.1, S0, maxf(x0, x1) + 0.6, S0 + 0.52), LID + 0.5)      # (and on to the palace's foot, half a metre off)
	k.flat("pt.cm", Cd.rect2(minf(x0, x1) - 0.1, S0, maxf(x0, x1) + 0.6, S0 + 0.52), LID, false)
	k.quad("adobe", Vector3(minf(x0, x1) - 0.1, LID, S0 + 0.52), Vector3(maxf(x0, x1) + 0.6, LID, S0 + 0.52), Vector3(maxf(x0, x1) + 0.6, LID + 0.5, S0 + 0.52), Vector3(minf(x0, x1) - 0.1, LID + 0.5, S0 + 0.52), Vector3.BACK)


## a seat of the court, w long: a slab of pale marble, hollow where they have sat on it, on a rail of red stone with a line of turquoise let in, and feet cut like buds
static func _seat(k: Cd, w: float) -> String:
	var nm := "courtseat%d" % int(w * 100.0)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 90.0)
	var h := w * 0.5
	var pale := "mb.#b3a58c"
	p.bx(pale, -h, 0.405, -0.24, h, 0.48, 0.24, 0.022, "t")
	var places := maxi(2, roundi(w / 0.85))
	var rows: Array = []
	for i in 9:
		var z := lerpf(-0.218, 0.218, i / 8.0)
		var row := PackedVector3Array()
		for j in places * 8 + 1:
			var x := lerpf(-h + 0.022, h - 0.022, float(j) / (places * 8))
			var u := (x + h) / w * places
			var sat := pow(maxf(0.0, sin(PI * fposmod(u, 1.0))), 2.0) * (0.55 + 0.45 * sin(floorf(u) * 2.3 + w))
			row.append(Vector3(x, 0.48 - 0.013 * sat * (1.0 - pow(absf(z) / 0.218, 3.0)), z))
		rows.append(row)
	p.sheet(pale, rows, false, -1.0)
	p.bx("reda", -h + 0.05, 0.325, -0.195, h - 0.05, 0.405, 0.195, 0.008, "t")
	var feet: int = 2 if w < 2.6 else 3
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3.ZERO))
		p.bx("cal", -h + 0.09, 0.372, 0.193, h - 0.09, 0.379, 0.1975, 0.0, "b")
		p.bx("cal", -h + 0.09, 0.343, 0.193, h - 0.09, 0.350, 0.1975, 0.0, "b")
		var n := roundi((w - 0.2) / 0.105)
		for j in n:
			var x := lerpf(-h + 0.13, h - 0.13, float(j) / (n - 1))
			p.plate("gz.tq", PackedVector2Array([v2(x - 0.030, 0.361), v2(x, 0.3525), v2(x + 0.030, 0.361), v2(x, 0.3695)]), 0.1975)
		var bay := (w - 0.36) / (feet - 1)
		for f in feet - 1:
			p.push(Transform3D(Basis.IDENTITY, Vector3(-h + 0.18 + bay * (f + 0.5), 0.0, 0.0)))
			Joiner.cut(p, "reda", Joiner.apron(bay - 0.11, 0.33, 0.028, 0.085, maxi(3, roundi(bay / 0.30))), 0.105, 0.165)
			p.pop()
		for f in feet:
			Parts.turn(p, "reda", [[0.056, 0.0], [0.074, 0.012], [0.074, 0.034], [0.050, 0.048], [0.058, 0.070], [0.083, 0.116], [0.090, 0.160], [0.080, 0.212], [0.054, 0.256], [0.050, 0.276], [0.070, 0.292], [0.070, 0.327]], 14,
				Vector3(-h + 0.18 + bay * f, 0.0, 0.125))
		p.pop()
	p.sol_box(-h, 0.0, -0.24, h, 0.48, 0.24)
	return nm


## an arch across the arcade
static func _rib(k: Cd) -> String:
	var nm := "arcrib"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 160.0)
	Sets.arcade(p, [-3.5, 3.5], 3.1, LID, {"t": 0.62, "key": "kash", "head": "persian", "gap": 1.1, "edge": "cal", "rev": "gz.tq"})
	for s: float in [-1.0, 1.0]:
		p.sb("cu.cm", s * 3.225 - 0.275, 0.0, -0.31, s * 3.225 + 0.275, 3.1, 0.31, 0.03, "tb")
		p.bx("cal", s * 3.22 - 0.31, 3.02, -0.36, s * 3.22 + 0.31, 3.16, 0.36, 0.03)
		p.bx("cu.sl", s * 3.22 - 0.31, 0.0, -0.36, s * 3.22 + 0.31, 0.34, 0.36, 0.03, "b")
	return nm


## the great arch in the middle of either side, and the lantern of honeycomb behind it
static func _portal(z: Node3D, k: Cd, e: float) -> void:
	var h2 := BAY * 0.5
	var a := v2(e * (E0 - 0.4), -h2)
	var b := v2(e * (E0 - 0.4), h2)
	var op := {"s": h2, "w": 5.0, "h": 7.0, "head": "persian", "n": 14, "orders": [[0.20, -0.06, "cal"], [0.62, 0.03, "haft"], [0.09, 0.07, "cal"], [0.30, 0.02, "gz.tq"], [0.06, 0.05, "gilt"]], "rev": "mbro", "deep": 1.4}
	var fr := _slab(k, a, b, v2(0, 0), 11.6, 1.4, [op], [[0.0, 0.46, "cu.sl", 0.05], [0.46, 9.3, "kash"], [9.3, 9.46, "gilt", 0.06], [9.46, 10.9, "pt.nv"], [10.9, 11.06, "gilt", 0.06], [11.06, 11.6, "mtur"]], "pt.cm", {"by": 9.0, "side": "bk.net", "cap": "cal"})
	k.push(fr)
	k.frieze("ink.b", ["thresher"] if e < 0.0 else ["momently"], 0.0, BAY, 10.18, 1.05, 0.012, {"gold": "gilt"})
	k.crest("bk.plain", PackedVector2Array([v2(0, -0.4), v2(BAY, -0.4)]), 11.76, 0.60, 0.72, {"kind": "step", "t": 0.3})
	for s: float in [0.32, BAY - 0.32]:      # a slender round tower to either side
		k.push(Transform3D(Basis.IDENTITY, Vector3(s, 0, 0.10)))
		k.lathe("maml", PackedVector2Array([v2(0.36, 0.0), v2(0.36, 0.5), v2(0.28, 0.6), v2(0.27, 11.4)]), 20)
		k.lathe("gilt", PackedVector2Array([v2(0.29, 11.3), v2(0.40, 11.5), v2(0.40, 11.7), v2(0.30, 11.8)]), 20)
		k.dome(["gz.tq"], Vector3(0, 11.8, 0), Cd.dome_prof("onion", 0.42, 1.0, 12), 16, {"per": 2})
		k.put(Parts.finial(k, 0.8, "gilt", true), Transform3D(Basis.IDENTITY, Vector3(0, 12.75, 0)))
		k.pop()
	k.pop()
	# the taller bay
	var x0 := e * 51.0
	var x1 := e * 58.0
	var bay := Cd.rect2(minf(x0, x1), -h2, maxf(x0, x1), h2)
	k.flat(RAY, bay, 0.0)
	k.flat("fi.star" if e < 0.0 else "fi.starb", Cd.ring(8, 2.6, v2((x0 + x1) * 0.5, 0), PI / 8), 0.006)
	for s: float in [-1.0, 1.0]:      # over the arches on either hand, up to the vault
		var pa := v2(minf(x0, x1), s * (h2 - 0.31))
		var pb := v2(maxf(x0, x1), s * (h2 - 0.31))
		k.wall2(pa, pb, v2((x0 + x1) * 0.5, 0), LID, 9.0, [], [[LID, 9.0, "pt.cm"]], {"solid": false})
	var back := v2(x1, -h2)
	k.wall2(back, v2(x1, h2), v2(x0, 0), LID, 9.0, [{"s": h2, "y": 0.0, "w": 5.0, "h": 0.5, "head": "flat", "orders": []}], [[LID, 9.0, "pt.cm"]], {"solid": false})
	# and from without: a square block over the roofs, its dome ribbed and turquoise
	var ox0 := e * 50.8
	var ox1 := e * 58.9
	for q: Array in [[v2(ox0, -h2), v2(ox1, -h2), v2(0, -50)], [v2(ox0, h2), v2(ox1, h2), v2(0, 50)], [v2(ox1, -h2), v2(ox1, h2), v2(e * 90.0, 0)]]:
		var m: Vector2 = ((q[0] as Vector2) + (q[1] as Vector2)) * 0.5
		var out: Vector2 = m + (v2(0, signf(m.y) * 5.0) if absf(m.y) > 0.1 else v2(e * 5.0, 0))
		k.wall2(q[0], q[1], out, LID + 0.4, 11.0, [], [[LID + 0.4, 9.9, "bk.net"], [9.9, 10.06, "cal", 0.05], [10.06, 10.8, "bk.chain"], [10.8, 11.0, "cal", 0.06]], {"solid": false})
	k.flat("adobe", Cd.rect2(minf(ox0, ox1), -h2, maxf(ox0, ox1), h2), 11.0)
	k.lathe_at("haft", v2((x0 + x1) * 0.5, 0), PackedVector2Array([v2(3.2, 10.9), v2(3.2, 12.4)]), 32)
	k.lathe_at("gilt", v2((x0 + x1) * 0.5, 0), PackedVector2Array([v2(3.2, 12.3), v2(3.36, 12.42), v2(3.36, 12.56), v2(3.15, 12.66)]), 32)
	k.dome(["gz.tq"], Vector3((x0 + x1) * 0.5, 12.6, 0), Cd.dome_prof("onion", 3.1, 4.4, 16), 32, {"per": 4, "lobe": 0.10})
	k.put(Parts.finial(k, 2.2, "gilt", true), Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, 16.8, 0)))
	Rooms.dome_over(z, bay, 9.0, {"r": 2.5, "soffit": "pt.cm", "ring": ["st.wh", "gz.tq"], "tiers": 4, "hi": 0.9, "out": 0.2, "drum": 0.35, "dkey": "pt.wh", "h": 1.7, "cells_dome": ["st.wh", "gz.tq"], "dtiers": 7, "dcells": 16})
	k.put(Parts.hoop_lamp(k, 1.0, 16, 2.2, "bron"), Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, 10.6, 0)))
	z.omni(Vector3((x0 + x1) * 0.5, 7.9, 0), WARM, 4.2, 12.0, EVE)
	z.thing({"id": "court.portal." + ("w" if e < 0.0 else "e"), "p": Vector3(e * (E0 - 1.0), 1.4, 3.4), "kind": "look", "reach": 2.4})


# ------------------------------------------------------------------ the blue wall by the gate
static func _north(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		var a := v2(minf(s * 5.6, s * E0), N0)
		var b := v2(maxf(s * 5.6, s * E0), N0)
		var L := a.distance_to(b)
		var ops: Array = []
		for j in 9:      # niches as the Andes cut them, narrower above; in each a jar as yellow as egg
			ops.append({"s": 3.9 + 4.55 * j if s > 0.0 else L - 3.9 - 4.55 * j, "y": 2.0, "w": 1.5, "h": 2.5, "head": "trap", "shut": true, "deep": 0.55, "rev": "pt.wh", "fill": "pt.nv", "fill_d": 0.54, "pic": false, "orders": [[0.16, -0.04, "pt.wh"]]})
		var bands := [[0.0, 0.40, "cu.sl", 0.05], [0.40, 6.5, "pt.bl"], [6.5, 6.62, "gilt", 0.05], [6.62, 7.6, "bk.l"], [7.6, 7.72, "gilt", 0.05], [7.72, TALL, "pt.wh"]]
		k.wall2(a, b, v2(0, 0), 0.0, TALL, ops, bands, {"t": 1.2, "solid": true})
		var fr := Cd.wall_frame(a, b, v2(0, 0), 0.0)
		k.push(fr)
		k.frieze("ink.n", ["thresher", "tumult"] if s < 0.0 else ["mazy", "miles"], 0.0, L, 7.11, 0.72, 0.012, {"gold": "gilt"})
		k.bx("cu.cm", 0.0, TALL - 0.02, -1.3, L, TALL + 0.16, 0.10, 0.03)
		k.crest("pt.wh", PackedVector2Array([v2(0, -0.30), v2(L, -0.30)]), TALL + 0.16, 0.52, 0.56, {"kind": "step", "t": 0.22})
		k.pop()
		for j in ops.size():
			var op: Dictionary = ops[j]
			var p := fr * Vector3(op["s"], 2.0, -0.27)
			k.put(Parts.jar(k, 0.72, "gz.go", "gz.go"), Transform3D(Basis.IDENTITY, p))
			z.grow().put(["aloe", "fern"][j % 2], p + Vector3(0, 0.66, 0), INF, 0.62)
		# the bed under it: what grows nowhere else, against the blue
		var x0 := minf(s * 8.0, s * 48.6)
		var x1 := maxf(s * 8.0, s * 48.6)
		k.prism("kash", Cd.rect2(x0, N0 + 0.02, x1, N0 + 2.16), 0.0, 0.34, {"top": false, "bot": false})
		k.bx("cal", x0 - 0.04, 0.34, N0 + 1.92, x1 + 0.04, 0.42, N0 + 2.20, 0.02)
		for x: float in [x0, x1]:
			k.bx("cal", x - 0.14 if x == x1 else x - 0.04, 0.34, N0, x + 0.04 if x == x1 else x + 0.14, 0.42, N0 + 2.0, 0.02)
		k.flat("soil", Cd.rect2(x0 + 0.05, N0, x1 - 0.05, N0 + 1.95), 0.30)
		k.sol_box(x0, 0.0, N0, x1, 0.40, N0 + 2.18)
		for j in 9:
			var xx := s * (10.2 + 4.4 * j)
			var what: String = ["cypress", "arbutus", "palmfan"][j % 3]
			z.grow().put(what, Vector3(xx, 0.28, N0 + 0.95), INF, [0.92, 0.55, 2.3][j % 3])
			if j % 3 == 2:
				for q in 4:
					z.grow().put("palmfan", Vector3(xx + 0.35 * cos(q * 1.7), 0.28, N0 + 0.95 + 0.30 * sin(q * 1.7)), INF, 1.7 + 0.25 * q)
			z.grow().put(["aloe", "puya", "sunthorn"][j % 3], Vector3(xx + 2.2, 0.28, N0 + 1.1), INF, 1.25)
		z.grow().bed(["themeda", "fireweed", "silver", "poppy", "spider", "thule.pk", "aloe", "saffron"], Cd.rect2(x0 + 0.2, N0 + 0.35, x1 - 0.2, N0 + 1.85), 0.30, 0.36, {"drift": 2.2})
		z.thing({"id": "court.bluewall." + ("w" if s < 0.0 else "e"), "p": Vector3(s * 14.6, 1.2, N0 + 2.0), "kind": "look", "reach": 2.4})


# ------------------------------------------------------------------ what stands about
static func _things(z: Node3D, k: Cd) -> void:
	# where the numbers are given out: two kiosks inside the gate, a bowl of tokens in each
	for s: float in [-1.0, 1.0]:
		var at := Vector3(s * 9.4, 0, -38.6)
		k.put(Parts.kiosk(k, 1.5, 2.6, 8, {"name": "court", "col": "cu.cm", "plinth": "poly", "face": "kash", "gold": "cal", "soffit": "cedar", "dkey": "bk.l"}), Transform3D(Basis.IDENTITY, at))
		k.put(Parts.tray_table(k, 0.42, 0.72, "gbeat"), Transform3D(Basis.IDENTITY, at))
		for j in 26:      # the tokens, of clay, heaped: pips on them for a number
			var th := j * 2.4
			var r := 0.055 * sqrt(float(j))
			k.push(Transform3D(Basis(Vector3(cos(th), 0.3, sin(th)).normalized(), 0.35), at + Vector3(cos(th) * r, 0.75 + 0.055 * (1.0 - r / 0.3), sin(th) * r)))
			k.lathe(["ad.#7d5a41", "ad.#6f4e38", "ad.#86634a"][j % 3], PackedVector2Array([v2(0.030, 0.0), v2(0.032, 0.004), v2(0.029, 0.009), v2(0.0, 0.0085)]), 14)
			for i in 1 + (j * 5) % 7:
				k.lathe_at("void", v2(cos(i * 2.4) * 0.0062 * sqrt(i * 2.2), sin(i * 2.4) * 0.0062 * sqrt(i * 2.2)), PackedVector2Array([v2(0.0024, 0.0092), v2(0.0, 0.0094)]), 6)
			k.pop()
		z.thing({"id": "court.tokens", "p": at + Vector3(0, 0.8, 0), "kind": "take", "reach": 2.4})
		k.put(Parts.stand_lamp(k, 1.7, "g.amber", "gilt"), Transform3D(Basis.IDENTITY, at + Vector3(s * 2.2, 0, 0.8)))
	# benches of stone round the wheel, a jar of water by each
	for q: Array in [[-24.6, 3.4, 90.0], [-24.6, -3.4, 90.0], [24.6, 3.4, -90.0], [24.6, -3.4, -90.0], [-17.8, -17.8, 45.0], [17.8, -17.8, -45.0], [-17.8, 17.8, 135.0], [17.8, 17.8, -135.0]]:
		k.put(_seat(k, 2.2), Transform3D(Basis(Vector3.UP, deg_to_rad(q[2])), Vector3(q[0], 0, q[1])))
