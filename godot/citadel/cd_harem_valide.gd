extends RefCounted
## THE VALIDE'S ROOMS (2026-12-24). A harem is commonly thought of as a place one would like to look into. This one looks out *(p)*.
## The salon: a peacock's tail as wide as the wall and on over the whole ceiling, its eyes of glass, so that by day the floor is strewn with them; but there is no peacock.
## Whoever comes in has to stand in a brass ring before the Valide, and from where she sits the tail spreads out behind *them*. She herself sits in a brown tent, for the
## peahen needs no tail, she has the use of his; and on the round table before her lies the citadel, alive, thrown there by a mirror and a lens from the head of the hen on
## the roof (cd_obscura.gd). *In a vision once I saw.*
## Her night room: she was a salt farmer's child, and when her son took his seat she had her mother's house fetched, stone by stone. It stands in the room, under a painted
## evening. The most powerful man in the Vale comes on Vensḍē evenings and shells beans on its bench.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Fuel := preload("res://citadel/cd_yard_fuel.gd")
const Obscura := preload("res://citadel/cd_obscura.gd")
const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(0.90, 0.955, 1.0)
const EVE := {"role": "eve", "by": 0.0}
# the tail: shaders/cd_tail.gdshader has the same numbers
const FROM := Vector3(-1.0, 2.4, 13.6)
const TOP := 10.0
const R0 := 4.7
const DR := 1.95
const ARC := 1.85
const WIDE := 1.66
const HEN := Vector3(-1.0, 0.0, 26.0)                # the tent's middle
const SEE := Vector3(-1.0, 14.35, 26.0)              # the eye of the hen on the roof (cd_shell_harem.gd sets her head there)
const RING := Vector2(-1.0, 17.7)                    # where one stands to be looked at


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_salon(z)
	_tent(z)
	_night(z)


## where the tail's eyes are: [on the ceiling?, the place on that surface (x and height, or x and z), its turn]
static func eyes() -> Array:
	var out: Array = []
	for j in 11:
		var re := R0 + DR * j
		var da := ARC / re
		for i in range(-40, 41):
			var a := (i + (0.5 if j % 2 == 1 else 0.0)) * da
			if absf(a) > WIDE:
				continue
			var p := v2(FROM.x, FROM.y) + v2(sin(a), cos(a)) * re
			if absf(p.x + 1.0) > 9.32:
				continue
			if p.y < TOP - 0.64 and p.y > 1.7:
				out.append([false, p, a])
			elif p.y > TOP + 0.64 and FROM.z + p.y - TOP < 30.3:
				out.append([true, v2(p.x, FROM.z + p.y - TOP), a])
	return out


## a wall of a room, drawn by hand: its doors cut, `paint(holes, L)` draws what is on it in its own frame (x from its left end as one faces it)
static func _by_hand(z: Node3D, r: Dictionary, j: int, st: Dictionary, h: float, paint: Callable) -> Array:
	var k: Cd = z.k
	var a: Vector2 = r["poly"][j]
	var b: Vector2 = r["poly"][(j + 1) % 4]
	var L := a.distance_to(b)
	var fr := Cd.wall_frame(a, b, r["c"], r["y"])
	var ops: Array = Rooms.doors(r, a, b, st)
	var holes: Array = []
	for op: Dictionary in ops:
		holes.append(Cd.hole(op))
	k.push(fr)
	paint.call(holes, L)
	for op: Dictionary in ops:
		k.opening(op)
	k.walls_solid(L, 0.0, h, ops, 0.5)
	k.pop()
	Rooms._shade(z, L, h, fr, ops)
	return ops


# ------------------------------------------------------------------ the salon
static func _salon(z: Node3D) -> void:
	var k: Cd = z.k
	var st := {
		"bands": [[0.0, 0.34, "cu.bk"], [0.34, 0.40, "gilt", 0.02], [0.40, 1.02, "ta.#06303a"], [1.02, 1.05, "gilt", 0.012], [1.05, 99.0, "ta.#0c4650"]],
		"door": {"h": {"head": "persian", "orders": [[0.08, -0.05, "gilt"], [0.14, 0.03, "gz.#0f6f7a"], [0.05, 0.05, "gilt"]], "rev": "ta.#06303a"}},
		"at": {"harem.court": {"head": "persian", "orders": [[0.12, -0.10, "gilt"], [0.20, 0.0, "gz.#12327e"], [0.05, 0.06, "gilt"], [0.14, 0.05, "gz.#0f7f86"], [0.05, 0.05, "gilt"]], "rev": "ta.#06303a"}}}
	var r := Rooms.dress(z, "harem.valide", st, {"only": [1, 2, 3]})
	var P: PackedVector2Array = r["poly"]
	k.sol_floor(P, 0.0)
	# the north wall and the ceiling are one feathered thing
	var up := Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0)), Vector3(0, TOP, 0))
	var wall_holes: Array = []
	var top_holes: Array = []
	var stars: Array = []
	var nm := _eye(k)
	var nf := Cd.wall_frame(P[0], P[1], r["c"], 0.0)
	for q: Array in eyes():
		var p: Vector2 = q[1]
		var fr: Transform3D
		if q[0]:
			top_holes.append(Cd.moved(Cd.ring(24, 0.50), p))
			fr = up * Transform3D(Basis(Vector3.BACK, -float(q[2])), Vector3(p.x, p.y, 0.0))
		else:
			wall_holes.append(Cd.moved(Cd.ring(24, 0.50), v2(p.x + 11.0, p.y)))
			fr = nf * Transform3D(Basis(Vector3.BACK, -float(q[2])), Vector3(p.x + 11.0, p.y, 0.0))
		k.put(nm, fr)
		stars.append([fr * Vector3(0, 0, -0.30), fr.basis.z, 0.37, Color(1, 1, 1)])
	_by_hand(z, r, 0, st, TOP, func(holes: Array, L: float) -> void:
		k.skin("cu.bk", 0.0, L, 0.0, 0.34, holes)
		k.skin("gilt", 0.0, L, 0.34, 0.40, holes, 0.02)
		k.skin("ta.#06303a", 0.0, L, 0.40, 1.02, holes)
		k.skin("gilt", 0.0, L, 1.02, 1.05, holes, 0.012)
		k.skin("tail", 0.0, L, 1.05, TOP, holes + wall_holes))
	k.push(up)
	k.skin("tail", -11.0, 9.0, 13.6, 31.0, top_holes)
	k.pop()
	Rooms.shade_top(z, P, TOP + 0.9)
	k.sweep("gilt", PackedVector2Array([v2(9.0, 13.6), v2(9.0, 31.0), v2(-11.0, 31.0), v2(-11.0, 13.6)]), PackedVector2Array([v2(0.0, -0.34), v2(0.04, -0.33), v2(0.06, -0.22), v2(0.14, -0.10), v2(0.16, 0.0), v2(0.0, 0.0)]), TOP, {"flip": true})
	z.stars("Tail", stars, {"mid": v2(-1.0, 22.3), "half": v2(9.97, 8.67), "ap": 10.0, "n": 4, "floor": 0.012, "top": TOP}, {"air": 0.030, "spot": 0.55, "breath": 0.020, "kind": 1, "tent": Vector3(HEN.x, HEN.z, 3.3)})
	z.area(Vector3(-1.0, 6.0, 14.2), Vector3.BACK, 15.0, 6.5, Color(0.80, 0.96, 0.98), 0.42, 19.0, {"role": "day", "gi": 1.4, "fog": 0.4})
	z.area(Vector3(-1.0, 9.5, 21.6), Vector3.DOWN, 15.0, 12.0, Color(0.80, 0.96, 0.98), 0.30, 15.0, {"role": "day", "gi": 1.4, "fog": 0.4})
	z.area(Vector3(-1.0, 9.5, 21.6), Vector3.DOWN, 15.0, 12.0, Color(1.0, 0.80, 0.52), 0.085, 15.0, {"role": "eve", "by": 0.05, "gi": 1.2, "fog": 0.3})
	# the floor: pale, or one would not see them; and the quills of the tail, let into it in brass, for the feathers have to be held by something
	k.flat("cal", P, 0.0, true)
	k.band("cu.bk", P, Cd.inset(P, 0.46), 0.004, true)
	k.band("brass", Cd.inset(P, 0.46), Cd.inset(P, 0.50), 0.005, true)
	for i in 19:
		var a := (i - 9) * 0.155
		var d := v2(sin(a), cos(a))
		var far := 30.0
		if absf(d.x) > 1e-3:
			far = minf(far, 9.46 / absf(d.x))
		far = minf(far, 16.9 / maxf(0.05, d.y))
		var to := v2(HEN.x, HEN.z) - v2(FROM.x, FROM.z)      # (the tent stands in the way of the middle ones)
		var along := to.dot(d)
		var off := absf(to.x * d.y - to.y * d.x)
		if off < 3.5:
			far = minf(far, along - sqrt(3.5 * 3.5 - off * off))
		var s := v2(d.y, -d.x)
		var A := v2(FROM.x, FROM.z) + d * 2.3
		var B := v2(FROM.x, FROM.z) + d * far
		k.flat("brass", PackedVector2Array([A - s * 0.006, A + s * 0.006, B + s * 0.016, B - s * 0.016]), 0.006, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(RING.x, 0.0, RING.y)))
	k.band("brass", Cd.ring(48, 0.68), Cd.ring(48, 0.60), 0.007, true)
	k.flat("cu.gy", Cd.ring(48, 0.60), 0.0065, true)
	for s: float in [-1.0, 1.0]:      # (many have stood here for a while)
		var l := PackedVector2Array()
		for i in 20:
			var a := TAU * i / 20.0
			l.append(v2(s * 0.13 + cos(a) * 0.052 * (1.0 + 0.16 * sin(a)), sin(a) * 0.145))
		k.flat("cal", l, 0.0078, true)
	k.pop()
	# along the sides, where one waits
	for q: Array in [[1, -1.7, 5.4], [3, -2.5, 4.6]]:
		Sets.seat(z, r, q[0], q[1], q[2], {"d": 0.86, "h": 0.40, "base": "lq.#06262e", "bed": "vt.#0f5f66", "cushions": ["vt.#12327e", "da.go", "vt.#0f7f86", "sk.gr"], "roll": "gilt"})
	for q: Array in [[-10.0, 14.6], [8.0, 14.6], [-10.0, 29.6], [8.0, 29.6]]:
		Sets.stand(z, r, float(q[0]) + 1.0, float(q[1]) - 22.3, 1.9, 1.5, 7.5, {"glow": "g.amber", "role": {"role": "eve", "by": 0.12}})
	for q: Array in [[-3.6, 14.35, 0], [1.6, 14.35, 1]]:      # what he has dropped
		k.put(_quills(k, q[2]), Transform3D(Basis(Vector3.UP, float(q[2]) * 2.0), Vector3(q[0], 0.0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.24, 1.0)
	# behind the tent: everybody. By their mothers' names
	var list: Array = []
	for i in 12:
		list.append(["xanadu_court_card_cabinet", -8.25 + 1.5 * i, 8.38, 180.0])
	Rooms.furnish(z, r, list, {"cr": "#0d3f49", "wood_": "lq.#06262e"})
	z.thing({"id": "harem.valide.tail", "p": Vector3(-1.0, 5.6, 14.0), "kind": "look", "reach": 12.0})
	z.thing({"id": "harem.valide.ring", "p": Vector3(RING.x, 0.05, RING.y), "kind": "look", "reach": 3.0})
	z.thing({"id": "harem.valide.quills", "p": Vector3(-3.6, 1.2, 14.4), "kind": "take", "reach": 2.4})
	z.thing({"id": "harem.valide.drawers", "p": Vector3(-1.0, 1.1, 30.6), "kind": "read", "reach": 3.0})


## one eye: a rim, a cone of beaten gold a forearm deep, and at the bottom of it the glass. It faces +z
static func _eye(k: Cd) -> String:
	if k.has_part("tail_eye"):
		return "tail_eye"
	var p := k.piece("tail_eye", 0.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("gilt", PackedVector2Array([v2(0.615, 0.0), v2(0.620, 0.022), v2(0.575, 0.050), v2(0.520, 0.034), v2(0.498, 0.0)]), 32)
	p.lathe("gbeat", PackedVector2Array([v2(0.500, 0.002), v2(0.375, -0.50), v2(0.352, -0.52)]), 32)
	p.lathe("gilt", PackedVector2Array([v2(0.356, -0.515), v2(0.352, -0.495), v2(0.336, -0.500), v2(0.333, -0.53)]), 32)
	p.pop()
	p.plate("gl.peye", Cd.ring(28, 0.345), -0.525, {"pic": true})
	return "tail_eye"


## a jar of his feathers
static func _quills(k: Cd, j: int) -> String:
	var nm := "his_quills_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe("gz.#12327e", PackedVector2Array([v2(0.13, 0.0), v2(0.17, 0.06), v2(0.235, 0.34), v2(0.20, 0.58), v2(0.105, 0.74), v2(0.10, 0.82), v2(0.135, 0.87), v2(0.105, 0.86), v2(0.085, 0.70)]), 28)
	p.lathe("gilt", PackedVector2Array([v2(0.236, 0.32), v2(0.243, 0.345), v2(0.234, 0.37)]), 28)
	for i in 11:
		var a := TAU * i * 0.382 + j
		var lean := 0.10 + 0.34 * fposmod(i * 0.618, 1.0)
		var d := Vector3(cos(a), 0, sin(a))
		var tip := Vector3(0, 0.82, 0) + d * lean * 1.25 + Vector3(0, 1.05 + 0.25 * sin(i * 1.9), 0)
		p.tube("wo.#d9c79a", PackedVector3Array([Vector3(0, 0.70, 0), Vector3(0, 0.82, 0) + d * lean * 0.36 + Vector3(0, 0.55, 0), tip]), [0.006, 0.005, 0.002], 5)
		var n := (d * 0.55 + Vector3(sin(i * 3.1), 0.25, cos(i * 2.3))).normalized()
		p.push(Transform3D(Basis.looking_at(-n, (tip - Vector3(0, 1.3, 0)).normalized()), tip))
		for q: Array in [[0.105, 0.150, "gz.#3f7f2a", 0.0], [0.074, 0.098, "gz.#b5761f", 0.004], [0.056, 0.072, "gz.#0f8f98", 0.008], [0.032, 0.044, "gz.#1a2f9e", 0.012]]:
			var l := PackedVector2Array()
			for u in 18:
				var b := TAU * u / 18.0
				l.append(v2(cos(b) * float(q[0]), sin(b) * float(q[1])))
			p.plate(q[2], l, q[3])
			p.plate(q[2], l, -float(q[3]), {"back": true})
		p.pop()
	return nm


# ------------------------------------------------------------------ the hen
static func _tent(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis.IDENTITY, HEN))
	var R := 3.30
	var eave := 2.62
	var gap := 0.86                                    # half the angle that stands open, to the north
	k.flat("rp.#4a3426", Cd.ring(56, R - 0.06), 0.012, true)
	k.band("rp.#c9ad7c", Cd.ring(56, R - 0.10), Cd.ring(56, R - 0.22), 0.0135, true)
	k.band("rp.#c9ad7c", Cd.ring(56, 1.62), Cd.ring(56, 1.56), 0.0135, true)
	# her back: feather over feather up to the neck
	var rows: Array = []
	for j in 15:
		var t := j / 14.0
		var row := PackedVector3Array()
		for i in 81:
			var a := TAU * i / 80.0
			var rr := lerpf(R + 0.16, 0.36, pow(t, 0.72)) + 0.05 * (1.0 - t) * absf(sin(a * 10.0))
			row.append(Vector3(cos(a) * rr, eave + 4.45 * pow(t, 1.55) - 0.10 * (1.0 - t) * absf(sin(a * 10.0)), sin(a) * rr))
		rows.append(row)
	k.sheet("pi.hen", rows, false, -1.0, true)
	# round her, down to the ground, and open in front
	rows = []
	for j in 8:
		var t := j / 7.0
		var row := PackedVector3Array()
		for i in 161:
			var a := -PI * 0.5 + gap + (TAU - 2.0 * gap) * i / 160.0
			var rr := R + 0.04 + 0.055 * sin(a * 34.0) * (1.0 - 0.5 * t)
			row.append(Vector3(cos(a) * rr, 0.03 + (eave - 0.02) * t, sin(a) * rr))
		rows.append(row)
	k.sheet("pi.hen", rows, false, -1.0, true)
	var hem := PackedVector3Array()
	for i in 121:
		var a := TAU * i / 120.0
		hem.append(Vector3(cos(a) * (R + 0.20), eave - 0.04 - 0.10 * absf(sin(a * 10.0)), sin(a) * (R + 0.20)))
	k.tube("wo.#c9ad7c", hem, 0.026, 6)
	for i in 20:
		var a := TAU * (i + 0.5) / 20.0
		Parts.tassel(k, "wo.#c9ad7c", Vector3(cos(a) * (R + 0.20), eave - 0.15, sin(a) * (R + 0.20)), 0.62)
	for i in 8:
		var a := -PI * 0.5 + gap + (TAU - 2.0 * gap) * i / 7.0
		k.tube("maho", PackedVector3Array([Vector3(cos(a) * (R - 0.10), 0.0, sin(a) * (R - 0.10)), Vector3(cos(a) * (R - 0.10), eave + 0.12, sin(a) * (R - 0.10))]), 0.032, 8)
	# two wings, spread
	for s: float in [-1.0, 1.0]:
		var a := -PI * 0.5 + s * gap
		k.push(Transform3D(Basis(Vector3.UP, PI - s * 0.55), Vector3(cos(a) * (R + 0.05), 0.0, sin(a) * (R + 0.05))))
		for i in 9:
			var t := i / 8.0
			var turn := lerpf(0.06, 1.42, t)
			var l := lerpf(2.30, 1.35, t)
			var f := PackedVector2Array()
			for u in 9:
				f.append(v2(0.155 * pow(sin(PI * lerpf(0.10, 1.0, u / 8.0)), 0.6), -l * u / 8.0))
			for u in range(7, 0, -1):
				f.append(v2(-0.155 * pow(sin(PI * lerpf(0.10, 1.0, u / 8.0)), 0.6), -l * u / 8.0))
			k.push(Transform3D(Basis(Vector3.BACK, -s * turn), Vector3(-s * 0.05, 2.52, 0.03 + 0.016 * i)))
			var key: String = ["wo.#6d4b33", "wo.#80593c", "wo.#5c3f2c"][i % 3]
			k.plate(key, f, 0.0)
			k.plate(key, f, -0.006, {"back": true})
			k.tube("wo.#e2cda8", PackedVector3Array([Vector3(0, 0, 0.003), Vector3(0, -l * 0.97, 0.003)]), [0.010, 0.004], 5)
			k.pop()
		for i in 7:      # (the coverts)
			k.push(Transform3D(Basis(Vector3.BACK, -s * lerpf(0.0, 1.5, i / 6.0)), Vector3(-s * 0.05, 2.54, 0.19 + 0.012 * i)))
			var f := PackedVector2Array()
			for u in 13:
				f.append(v2(sin(TAU * u / 13.0) * 0.17, -0.36 - cos(TAU * u / 13.0) * 0.38))
			k.plate("pi.hen", f, 0.0)
			k.plate("pi.hen", f, -0.006, {"back": true})
			k.pop()
		k.pop()
	# the tube through her neck, and the handle that turns her head
	k.lathe("copp", PackedVector2Array([v2(0.30, 6.95), v2(0.42, 7.00), v2(0.42, 7.10), v2(0.24, 7.16), v2(0.20, 7.20), v2(0.20, TOP - 0.10), v2(0.34, TOP - 0.02)]), 32)
	k.lathe("copp", PackedVector2Array([v2(0.46, 3.05), v2(0.47, 3.08), v2(0.34, 3.28), v2(0.20, 3.50), v2(0.20, 7.0)]), 32)
	k.lathe("obs", PackedVector2Array([v2(0.0, 3.40), v2(0.20, 3.40), v2(0.44, 3.06)]), 32)
	k.lathe("brass", PackedVector2Array([v2(0.445, 3.045), v2(0.475, 3.035), v2(0.485, 3.06), v2(0.465, 3.085)]), 32)
	k.tube("brass", PackedVector3Array([Vector3(0.30, 3.33, -0.05), Vector3(0.95, 3.02, -0.20), Vector3(1.02, 2.85, -0.22), Vector3(1.02, 1.62, -0.22)]), 0.017, 8)
	k.push(Transform3D(Basis.IDENTITY, Vector3(1.02, 1.62, -0.22)))
	k.lathe("maho", PackedVector2Array([v2(0.0, -0.20), v2(0.030, -0.18), v2(0.036, -0.10), v2(0.026, -0.02), v2(0.018, 0.0)]), 14)
	k.pop()
	# the table, white and round, and the couch about it
	k.lathe("cal", PackedVector2Array([v2(0.62, 0.0), v2(0.60, 0.05), v2(0.30, 0.10), v2(0.19, 0.24), v2(0.17, 0.40), v2(0.26, 0.56), v2(1.02, 0.635), v2(1.16, 0.65), v2(1.175, 0.675), v2(1.16, 0.70), v2(1.10, 0.706)]), 64)
	k.band("gilt", Cd.ring(72, 1.155), Cd.ring(72, 1.10), 0.7065, true)
	k.sol_cyl(Vector3.ZERO, 1.17, 0.71)
	var a0 := -PI * 0.5 + gap + 0.10
	var a1 := PI * 1.5 - gap - 0.10
	k.lathe("maho", PackedVector2Array([v2(1.80, 0.0), v2(1.80, 0.05), v2(1.76, 0.07), v2(1.76, 0.26), v2(1.80, 0.28)]), 56, a0, a1, true)
	k.lathe("vt.#5c3f2c", PackedVector2Array([v2(3.06, 0.44), v2(2.70, 0.47), v2(1.90, 0.45), v2(1.78, 0.40), v2(1.77, 0.28)]), 56, a0, a1)
	for a: float in [a0, a1]:
		k.push(Transform3D(Basis(Vector3.UP, -a), Vector3.ZERO))
		k.sb("maho", 1.76, 0.0, -0.04, 3.08, 0.46, 0.04, 0.02)
		k.pop()
	for i in 9:
		var a := lerpf(a0 + 0.16, a1 - 0.16, i / 8.0)
		var key: String = ["wo.#8a6242", "da.go", "wo.#d9c19a", "vt.#6d4b33"][i % 4]
		k.put(Parts.cushion(k, key, 0.62, 0.50, 0.20, "wo.#c9ad7c"), Transform3D(Basis(Vector3.UP, -a - PI * 0.5) * Basis(Vector3.RIGHT, -1.15), Vector3(cos(a) * 2.96, 0.72, sin(a) * 2.96)))
		k.sol_cyl(Vector3(cos(a) * 2.45, 0.0, sin(a) * 2.45), 0.50, 0.46)
	# where she sits: opposite the opening. A shawl, some knitting, pistachios
	k.put(Parts.cushion(k, "wo.#6d4b33", 0.96, 0.86, 0.17, "wo.#c9ad7c"), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.47, 2.32)))
	var g: Array = []
	for j in 6:
		var row := PackedVector3Array()
		for i in 11:
			row.append(Vector3(-0.62 + 0.105 * i, 0.66 + 0.05 * sin(i * 1.9 + j) - 0.012 * j * j + (0.16 if j == 0 else 0.0), 2.98 - 0.19 * j))
		g.append(row)
	k.sheet("wo.#a8452f", g, false, -1.0, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.86, 0.48, 2.12)))
	k.lathe("reedm", PackedVector2Array([v2(0.13, 0.0), v2(0.19, 0.05), v2(0.20, 0.15), v2(0.185, 0.16), v2(0.17, 0.06), v2(0.0, 0.05)]), 20)
	for q: Array in [[-0.05, 0.13, 0.03, "wo.#a8452f"], [0.07, 0.12, -0.02, "wo.#d9c19a"], [0.0, 0.12, -0.08, "wo.#3f6f5c"]]:
		k.ball(q[3], Vector3(q[0], q[1], q[2]), 0.062, 12)
	k.tube("iron", PackedVector3Array([Vector3(-0.10, 0.12, -0.10), Vector3(0.16, 0.26, 0.10)]), 0.004, 5, true)
	k.tube("iron", PackedVector3Array([Vector3(0.12, 0.12, -0.10), Vector3(-0.12, 0.27, 0.10)]), 0.004, 5, true)
	k.pop()
	k.put(Parts.dish(k, "nuts", 0.13, "gz.wh"), Transform3D(Basis.IDENTITY, Vector3(-0.62, 0.71, 0.86)))
	k.put(Parts.cup(k, "gz.#8a6242", 0.09), Transform3D(Basis.IDENTITY, Vector3(-0.30, 0.71, 0.98)))
	k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, -0.10), Vector3(0.34, 0.725, 0.94)))      # her glasses
	for s: float in [-1.0, 1.0]:
		var l := PackedVector3Array()
		for i in 17:
			l.append(Vector3(s * 0.034 + cos(TAU * i / 16.0) * 0.026, 0.024 + sin(TAU * i / 16.0) * 0.024, 0.0))
		k.tube("brass", l, 0.0025, 5)
		k.tube("brass", PackedVector3Array([Vector3(s * 0.060, 0.030, 0.0), Vector3(s * 0.062, 0.028, -0.10)]), 0.002, 5)
	k.tube("brass", PackedVector3Array([Vector3(-0.009, 0.028, 0.0), Vector3(0.0, 0.034, 0.002), Vector3(0.009, 0.028, 0.0)]), 0.0025, 5)
	k.pop()
	k.pop()
	# the picture, and the light it gives those who bend over it
	var t: Node3D = Obscura.table(z, "Obscura", HEN + Vector3(0, 0.7085, 0), 1.10, SEE, 1.15, (1 << 4) | (1 << 20))
	z.omni(HEN + Vector3(0, 1.35, 0), Color(0.78, 0.92, 1.0), 0.50, 4.2, {"role": "day", "gi": 0.6, "fog": 0.0, "spec": 0.0})
	z.omni(HEN + Vector3(0, 2.4, 1.0), Color(1.0, 0.70, 0.42), 0.42, 4.6, {"gi": 0.8, "fog": 0.0})
	z.use(HEN + Vector3(1.02, 1.6, -0.22), "Turn her head", func() -> bool:
		t.call("push", 1.0)
		if z.host != null:
			z.host.sound("brass_turn", HEN + Vector3(0, 3.0, 0), 0.6)
		return true, {"reach": 2.6, "sub": "the hen on the roof"})
	z.thing({"id": "harem.valide.table", "p": HEN + Vector3(0, 0.8, 0), "kind": "look", "reach": 3.4})
	z.thing({"id": "harem.valide.hen", "p": HEN + Vector3(0, 3.6, -3.0), "kind": "look", "reach": 9.0})
	z.thing({"id": "harem.valide.seat", "p": HEN + Vector3(0, 0.6, 2.3), "kind": "sit", "reach": 2.2})
	z.thing({"id": "harem.valide.knitting", "p": HEN + Vector3(0.86, 0.6, 2.12), "kind": "look", "reach": 2.0})
	z.thing({"id": "harem.valide.nuts", "p": HEN + Vector3(-0.62, 0.8, 0.86), "kind": "take", "reach": 2.0})


# ------------------------------------------------------------------ her night room
const HOUSE := Vector3(15.1, 0.0, 26.9)              # the middle of her mother's house: 4.6 by 5.2, its door to the north
const MUD := "adobe"


static func _night(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "harem.night")
	var P: PackedVector2Array = r["poly"]
	var H: float = r["h"]
	k.sol_floor(P, 0.0)
	var plain := {"head": "trap", "orders": [[0.12, -0.03, "wood"], [0.05, 0.03, "beam"]], "rev": "pt.#2a2432"}
	var st := {"door": {"h": plain, "o": plain, "g": plain}}
	var gone: Array = [0.0]
	for j in 4:
		_by_hand(z, r, j, st, H, func(holes: Array, L: float) -> void:
			k.skin("pi.home", 0.0, L, 0.0, H, holes, 0.0, {"pic": true, "box": Rect2(-float(gone[0]), 0.0, 53.2, 6.0)})
			gone[0] = float(gone[0]) + L)
	k.flat("nstar", P, H, false)
	Rooms.shade_top(z, P, H + 0.4)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 46:      # a few of the painted stars are not painted
		var p := Vector3(rng.randf_range(10.7, 19.3), H - 0.012, rng.randf_range(13.9, 30.7))
		k.lathe_at("g.star", v2(p.x, p.z), PackedVector2Array([v2(0.0, p.y - 0.010), v2(0.012 + 0.012 * rng.randf(), p.y), v2(0.0, p.y + 0.004)]), 6)
	# the moon on the west wall is a lamp
	k.push(Cd.wall_frame(P[3], P[0], r["c"], 0.0))
	var moon := PackedVector2Array()
	var c := v2(6.76, 4.68)
	for i in 33:
		var a := lerpf(0.62, TAU - 1.40, i / 32.0) + 0.39
		moon.append(c + v2(cos(a), sin(a)) * 0.475)
	for i in range(31, 0, -1):
		var a := lerpf(1.02, TAU - 1.80, i / 32.0) + 0.39
		moon.append(c + v2(0.20, 0.083) + v2(cos(a), sin(a)) * 0.44)
	k.plate("g.moon", moon, 0.012)
	k.pop()
	z.area(Vector3(10.9, 4.7, 24.2), Vector3(1.0, -0.42, -0.25), 1.0, 1.0, Color(0.60, 0.72, 1.0), 2.1, 13.0, {"gi": 1.2, "fog": 0.6})
	z.area(Vector3(15.0, 5.6, 21.0), Vector3.DOWN, 7.6, 14.0, Color(0.42, 0.48, 0.95), 0.075, 9.0, {"gi": 1.0, "fog": 0.3})
	# the ground is from her father's field too: eleven carts
	k.flat("terr", P, 0.0, true)
	k.flat("dune", _way(), 0.006, true)
	var g: RefCounted = z.grow()
	for i in 90:
		var e := rng.randi() % 4
		var t := rng.randf()
		var q := rng.randf_range(0.16, 0.85)
		var p := v2(lerpf(10.6, 19.4, t), 13.6 + q) if e == 0 else (v2(19.6 - q, lerpf(13.8, 30.8, t)) if e == 1 else (v2(lerpf(10.6, 19.4, t), 31.0 - q) if e == 2 else v2(10.4 + q, lerpf(13.8, 30.8, t))))
		if absf(p.y - 18.0) < 1.35 and p.x < 12.0 or absf(p.y - 20.0) < 1.15 and p.x > 18.0:
			continue
		g.put(["stipa.go", "tussock", "grain", "stipa.go", "daisy"][i % 5], Vector3(p.x, 0.0, p.y), INF, rng.randf_range(0.45, 0.85))
	for i in 15:
		var a := TAU * i * 0.618
		var p := v2(15.0 + cos(a) * 4.15, 22.3 + sin(a) * 8.2)
		if absf(p.y - 18.0) < 1.6 and p.x < 12.4 or absf(p.y - 20.0) < 1.5 and p.x > 17.6:
			continue
		k.put(Garden.boulder(k, i % 4), Transform3D(Basis(Vector3.UP, i * 1.7).scaled(Vector3(0.42, 0.30, 0.36) * (0.8 + 0.5 * fposmod(i * 0.37, 1.0))), Vector3(clampf(p.x, 10.8, 19.2), 0.02, clampf(p.y, 14.0, 30.6))))
	g.put("arbutus", Vector3(12.0, 0.0, 22.6), 0.4, 0.40)
	k.sol_cyl(Vector3(12.0, 0, 22.6), 0.22, 3.0)
	_house(z, k)
	_yard(z, k)
	z.thing({"id": "harem.night.house", "p": HOUSE + Vector3(0, 2.0, -2.8), "kind": "look", "reach": 9.0})
	z.thing({"id": "harem.night.moon", "p": Vector3(10.6, 4.6, 24.2), "kind": "look", "reach": 9.0})


## the path: from the salon's door to the garden's, and off it to the house
static func _way() -> PackedVector2Array:
	var a := Garden.snake([v2(10.4, 18.0), v2(12.4, 18.2), v2(15.2, 19.3), v2(17.4, 20.0), v2(19.6, 20.0)], 0.4)
	var out := PackedVector2Array()
	for i in a.size():
		out.append(a[i] + v2(0, -0.52 - 0.06 * sin(i * 1.3)))
	for i in range(a.size() - 1, -1, -1):
		var p := a[i] + v2(0, 0.52 + 0.06 * sin(i * 1.7))
		if i > 0 and a[i].x > 15.0 and a[i - 1].x <= 15.0:      # (down to its door)
			out.append(v2(15.62, 20.0))
			out.append(v2(15.45, 22.0))
			out.append(v2(15.40, 24.3))
			out.append(v2(14.40, 24.3))
			out.append(v2(14.42, 22.0))
			out.append(v2(14.20, 19.9))
			continue
		if a[i].x > 14.0 and a[i].x < 15.8:
			continue
		out.append(p)
	return out


static func _house(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, HOUSE))
	var X := 2.30
	var Z := 2.60
	var T := 0.36
	var E := 2.30                                      # the walls' heads
	var top := 4.05                                    # the ridge, running north and south
	k.flat("terr", Cd.rect2(-X, -Z, X, Z), 0.02, true)
	# four walls of mud: the north one has the door and the window in it
	for q: Array in [[-X, -Z, -0.65, 0.0, E], [0.25, -Z, 0.95, 0.0, E], [1.55, -Z, X, 0.0, E], [-0.65, -Z, 0.25, 1.95, E], [0.95, -Z, 1.55, 0.0, 1.0], [0.95, -Z, 1.55, 1.60, E]]:
		k.sb(MUD, q[0], q[3], -Z, q[2], q[4], -Z + T, 0.03)
	k.sb(MUD, -X, 0.0, -Z + T, -X + T, E, Z - T, 0.03, "ns")
	k.sb(MUD, X - T, 0.0, -Z + T, X, E, 0.30, 0.03, "ns")
	k.sb(MUD, X - T, 0.0, 0.30, X, 1.05, 0.86, 0.0, "ns")
	k.sb(MUD, X - T, 1.55, 0.30, X, E, 0.86, 0.0, "ns")
	k.sb(MUD, X - T, 0.0, 0.86, X, E, Z - T, 0.03, "ns")
	k.sb(MUD, -X, 0.0, Z - T, X, E, Z, 0.03)
	for q: Array in [[-0.80, 1.86, -Z - 0.03, 0.40, 1.98, -Z + T + 0.02], [0.82, 1.55, -Z - 0.02, 1.68, 1.64, -Z + T + 0.02], [0.86, 0.96, -Z - 0.05, 1.64, 1.01, -Z + T + 0.03]]:
		k.bx("beam", q[0], q[1], q[2], q[3], q[4], q[5], 0.012)
	for s: float in [-1.0, 1.0]:      # its gables
		for f: Array in [[s * Z, s], [s * (Z - T), -s]]:
			var a := Vector3(-X, E, f[0])
			var b := Vector3(X, E, f[0])
			var c := Vector3(0.0, top, f[0])
			k.face(MUD, PackedVector3Array([a, b, c]), Vector3(0, 0, f[1]))
	# thatch, a forearm thick, on five pairs of poles; it has been laid again twice since it came
	for i in 5:
		var w := lerpf(-Z + 0.45, Z - 0.45, i / 4.0)
		for s: float in [-1.0, 1.0]:
			k.tube("wood", PackedVector3Array([Vector3(s * (X + 0.10), E + 0.02, w), Vector3(-s * 0.10, top + 0.05, w)]), 0.042, 7)
		k.tube("wood", PackedVector3Array([Vector3(-X + 0.1, E - 0.04, w), Vector3(X - 0.1, E - 0.04, w)]), 0.05, 8)
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		for j in 9:
			var t := j / 8.0
			var row := PackedVector3Array()
			for i in 25:
				var w := lerpf(-Z - 0.34, Z + 0.34, i / 24.0)
				var y := lerpf(E - 0.30, top + 0.14, t) + 0.20 + 0.030 * sin(i * 2.1 + j * 1.7) + 0.04 * sin(j * PI)
				row.append(Vector3(s * lerpf(X + 0.46, 0.0, t), y - (0.05 if j == 0 else 0.0), w))
			rows.append(row)
		k.sheet("hay", rows, false, s)
		var A := Vector3(s * (X + 0.46), E - 0.28, -Z - 0.34)
		var B := Vector3(s * (X + 0.46), E - 0.28, Z + 0.34)
		var C := Vector3(0.0, top + 0.10, Z + 0.34)
		var D := Vector3(0.0, top + 0.10, -Z - 0.34)
		k.quad("reedm", A, B, C, D, Vector3(-s * 0.6, -0.8, 0))
		k.quad("hay", A, B, B + Vector3(0, 0.18, 0), A + Vector3(0, 0.18, 0), Vector3(s, 0, 0))
		for f: float in [-1.0, 1.0]:
			var w := f * (Z + 0.34)
			k.quad("hay", Vector3(A.x, A.y, w), Vector3(0, C.y, w), Vector3(0, C.y + 0.24, w), Vector3(A.x, A.y + 0.18, w), Vector3(0, 0, f))
		for i in 44:      # its edge
			var w := lerpf(-Z - 0.32, Z + 0.32, i / 43.0)
			k.tube("hay", PackedVector3Array([Vector3(s * (X + 0.40), E - 0.14, w), Vector3(s * (X + 0.52), E - 0.36 - 0.07 * absf(sin(i * 2.7)), w + 0.04 * sin(i * 1.3))]), [0.030, 0.006], 5)
	k.tube("hay", PackedVector3Array([Vector3(0, top + 0.36, -Z - 0.36), Vector3(0, top + 0.33, 0), Vector3(0, top + 0.36, Z + 0.36)]), 0.12, 10, true)
	for i in 7:
		var w := lerpf(-Z, Z, i / 6.0)
		k.tube("rope", PackedVector3Array([Vector3(-0.42, top + 0.10, w), Vector3(-0.10, top + 0.45, w), Vector3(0.10, top + 0.45, w), Vector3(0.42, top + 0.10, w)]), 0.012, 5)
	# its door, open, as always
	k.push(Transform3D(Basis(Vector3.UP, -1.95), Vector3(-0.62, 0.0, -Z + 0.10)))
	for i in 5:
		k.bx("wood", 0.02 + 0.17 * i, 0.03, -0.02, 0.18 + 0.17 * i, 1.84 + 0.02 * sin(i * 2.0), 0.02, 0.005)
	for y: float in [0.35, 1.45]:
		k.bx("wood", 0.03, y, 0.02, 0.86, y + 0.11, 0.05, 0.005)
	k.pop()
	# within: a hearth, a bed built on to the wall, a shelf, a cradle
	k.push(Transform3D(Basis.IDENTITY, Vector3(1.28, 0.02, 1.52)))
	for i in 3:
		k.put(Garden.boulder(k, i), Transform3D(Basis(Vector3.UP, i * 2.1).scaled(Vector3(0.20, 0.22, 0.18)), Vector3(cos(TAU * i / 3.0) * 0.27, 0.05, sin(TAU * i / 3.0) * 0.27)))
	for i in 7:
		k.ball("g.ember" if i % 2 == 0 else "obs", Vector3(cos(i * 2.4) * 0.03 * i, 0.03, sin(i * 2.4) * 0.03 * i), 0.045, 7)
	k.lathe("gnarl.d", PackedVector2Array([v2(0.0, 0.24), v2(0.13, 0.26), v2(0.21, 0.36), v2(0.20, 0.47), v2(0.15, 0.53), v2(0.175, 0.56), v2(0.14, 0.555), v2(0.13, 0.50), v2(0.0, 0.48)]), 22)
	k.sol_cyl(Vector3.ZERO, 0.34, 0.55)
	k.pop()
	k.sb(MUD, -X + T, 0.02, 0.45, -X + T + 0.95, 0.42, Z - T, 0.04)
	k.put(Parts.cushion(k, "wo.#e6d8bb", 0.86, 1.72, 0.15, "wo.#a8452f"), Transform3D(Basis.IDENTITY, Vector3(-X + T + 0.47, 0.42, 1.34)))
	var patch := ["wo.#a8452f", "wo.#cf9a3a", "wo.#3f6f5c", "wo.#e6d8bb", "wo.#2c3f78", "wo.#c9786a", "wo.#6d4b33"]
	for j in 7:      # a quilt out of everybody's shirts
		for i in 5:
			var x := -X + T + 0.045 + 0.176 * i
			var w := 0.80 + 0.176 * j
			var y := 0.588 + 0.012 * sin(i * 1.7 + j) - (0.012 if i == 0 or i == 4 else 0.0)
			k.quad(patch[(i * 3 + j * 5 + i * j) % 7], Vector3(x, y, w), Vector3(x + 0.172, y, w), Vector3(x + 0.172, y, w + 0.172), Vector3(x, y, w + 0.172), Vector3.UP)
	k.put(Parts.cushion(k, "wo.#e6d8bb", 0.56, 0.34, 0.14, "wo.#2c3f78"), Transform3D(Basis(Vector3.UP, 0.06), Vector3(-X + T + 0.47, 0.58, 2.02)))
	k.bx("wood", 0.1, 1.42, Z - T - 0.26, 1.75, 1.46, Z - T, 0.006)
	for i in 5:
		k.put(Parts.jar(k, 0.20 + 0.05 * (i % 3), ["pt.#8f5a3a", "gnarl.d", "pt.#b98a5e"][i % 3], "wood"), Transform3D(Basis.IDENTITY, Vector3(0.30 + 0.31 * i, 1.46, Z - T - 0.13)))
	for i in 9:      # maize under the roof
		var x := -1.4 + 0.32 * i
		k.tube("rope", PackedVector3Array([Vector3(x, E - 0.05, -0.9), Vector3(x, E - 0.18, -0.9)]), 0.004, 4)
		k.ball(["food.saff", "food.ruby", "food.white"][i % 3], Vector3(x, E - 0.27, -0.9), 0.040, 10, 2.4)
	_cradle(k, Vector3(0.75, 0.0, 0.35))
	k.put(_stool(k), Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.45, 0.02, 1.62)))
	for i in 4:
		k.put(_cuy(k, i), Transform3D(Basis(Vector3.UP, i * 1.9 + 0.4), Vector3(-0.75 + 0.30 * i, 0.02, -0.20 + 0.34 * sin(i * 2.6))))
	k.pop()
	# its fire is the room's lamp
	z.omni(HOUSE + Vector3(1.05, 0.85, 1.30), Color(1.0, 0.52, 0.20), 1.7, 4.6, {"shadow": true, "gi": 1.6, "fog": 0.6, "flick": 1.0, "size": 0.05})
	z.omni(HOUSE + Vector3(-0.4, 1.75, -0.2), Color(1.0, 0.66, 0.34), 0.65, 3.4, {"gi": 1.0, "fog": 0.2})
	z.spot(HOUSE + Vector3(-0.2, 1.5, 0.6), HOUSE + Vector3(-0.2, 0.0, -5.2), Color(1.0, 0.60, 0.28), 5.5, 9.0, 30.0, {"shadow": true, "att": 1.0, "gi": 1.4, "fog": 0.5, "edge": 1.2})
	z.thing({"id": "harem.night.bed", "p": HOUSE + Vector3(-1.4, 0.7, 1.4), "kind": "sit", "reach": 2.0})
	z.thing({"id": "harem.night.cradle", "p": HOUSE + Vector3(0.75, 0.8, 0.35), "kind": "look", "reach": 2.2})
	z.thing({"id": "harem.night.hearth", "p": HOUSE + Vector3(1.28, 0.5, 1.52), "kind": "look", "reach": 2.2})
	z.thing({"id": "harem.night.quilt", "p": HOUSE + Vector3(-1.5, 0.6, 1.0), "kind": "look", "reach": 2.0})
	z.thing({"id": "harem.night.cuy", "p": HOUSE + Vector3(-0.3, 0.1, -0.1), "kind": "look", "reach": 2.2})


static func _stool(k: Cd) -> String:
	if k.has_part("farm_stool"):
		return "farm_stool"
	var p := k.piece("farm_stool", 30.0)
	p.lathe("wood", PackedVector2Array([v2(0.16, 0.27), v2(0.17, 0.28), v2(0.17, 0.31), v2(0.155, 0.32), v2(0.0, 0.315)]), 20)
	for i in 3:
		var a := TAU * i / 3.0
		p.tube("wood", PackedVector3Array([Vector3(cos(a) * 0.10, 0.28, sin(a) * 0.10), Vector3(cos(a) * 0.17, 0.0, sin(a) * 0.17)]), [0.020, 0.015], 7, true)
	return "farm_stool"


## it was his. It has held
static func _cradle(k: Cd, c: Vector3) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.25), c))
	for s: float in [-1.0, 1.0]:
		var l := PackedVector3Array()
		for i in 13:
			var a := lerpf(-0.85, 0.85, i / 12.0)
			l.append(Vector3(sin(a) * 0.42, 0.44 - cos(a) * 0.42, s * 0.34))
		k.tube("wood", l, 0.022, 7, true)
		k.plate("wood", PackedVector2Array([v2(-0.20, 0.10), v2(0.20, 0.10), v2(0.30, 0.46), v2(0.20, 0.60 if s > 0.0 else 0.50), v2(-0.20, 0.60 if s > 0.0 else 0.50), v2(-0.30, 0.46)]), s * 0.36 + 0.010)
		k.plate("wood", PackedVector2Array([v2(-0.20, 0.10), v2(0.20, 0.10), v2(0.30, 0.46), v2(0.20, 0.60 if s > 0.0 else 0.50), v2(-0.20, 0.60 if s > 0.0 else 0.50), v2(-0.30, 0.46)]), s * 0.36 - 0.010, {"back": true})
		for f: float in [-1.0, 1.0]:
			k.quad("wood", Vector3(s * 0.20, 0.10, -0.35), Vector3(s * 0.20, 0.10, 0.35), Vector3(s * 0.29, 0.44, 0.35), Vector3(s * 0.29, 0.44, -0.35), Vector3(f * s, -0.2 * f, 0))
	k.put(Parts.cushion(k, "wo.#a8452f", 0.44, 0.62, 0.16, "wo.#e6d8bb"), Transform3D(Basis.IDENTITY, Vector3(0, 0.14, 0)))
	k.put(Parts.cushion(k, "wo.#e6d8bb", 0.26, 0.18, 0.09, "wo.#e6d8bb"), Transform3D(Basis.IDENTITY, Vector3(0, 0.27, 0.20)))
	k.pop()


## what lives under beds in the high valleys
static func _cuy(k: Cd, j: int) -> String:
	var nm := "cuy_%d" % (j % 4)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 14.0)
	var a: String = ["wo.#a8622c", "wo.#efe6d2", "wo.#3a2a22", "wo.#c9a06a"][j % 4]
	var b: String = ["wo.#efe6d2", "wo.#a8622c", "wo.#efe6d2", "wo.#3a2a22"][j % 4]
	p.push(Transform3D(Basis.from_scale(Vector3(0.78, 0.80, 1.35)), Vector3(0, 0.062, -0.02)))
	p.ball(a, Vector3.ZERO, 0.075, 14)
	p.pop()
	p.push(Transform3D(Basis.from_scale(Vector3(0.80, 0.82, 1.1)), Vector3(0, 0.072, 0.085)))
	p.ball(b, Vector3.ZERO, 0.052, 12)
	p.pop()
	for s: float in [-1.0, 1.0]:
		p.ball("obs", Vector3(s * 0.034, 0.088, 0.108), 0.0075, 7)
		p.ball("pt.#d99a8a", Vector3(s * 0.037, 0.108, 0.072), 0.015, 8, 0.8)
	p.ball("pt.#c98a7a", Vector3(0, 0.074, 0.142), 0.008, 6)
	return nm


## before the door: a bench, beans, a line with washing, hens gone to roost
static func _yard(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(13.45, 0.0, 23.96)))
	k.sb("wood", -0.75, 0.40, -0.17, 0.72, 0.46, 0.17, 0.01)
	for x: float in [-0.55, 0.52]:
		k.bx("wood", x - 0.05, 0.0, -0.13, x + 0.05, 0.40, 0.13, 0.006)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-0.32, 0.46, 0.0)))
	k.lathe("gnarl.d", PackedVector2Array([v2(0.08, 0.0), v2(0.16, 0.05), v2(0.19, 0.10), v2(0.18, 0.105), v2(0.0, 0.07)]), 22)
	for i in 26:
		k.ball("food.white" if i % 4 else "food.ruby", Vector3(cos(i * 2.4) * 0.025 * sqrt(i), 0.085 + 0.006 * sin(i * 1.7), sin(i * 2.4) * 0.025 * sqrt(i)), 0.013, 6, 0.75)
	k.pop()
	for i in 38:      # the pods, on the bench and under it; two heaps, one of them very large
		var big := i % 5 != 0
		var p := Vector3(0.20 + 0.05 * sin(i * 3.1) + 0.20 * sin(i * 1.9), 0.475 + 0.0025 * i, 0.06 * cos(i * 2.3)) if big else Vector3(-0.60 + 0.04 * sin(i), 0.47, 0.05 * cos(i))
		var a := i * 1.3
		k.tube("pt.#7f9a4a" if i % 3 else "pt.#a8b06a", PackedVector3Array([p + Vector3(cos(a), 0, sin(a)) * 0.055, p + Vector3(0, 0.012, 0), p - Vector3(cos(a), 0, sin(a)) * 0.055]), [0.003, 0.009, 0.003], 5, true)
	k.pop()
	# a line from the house to the tree
	var A := HOUSE + Vector3(-2.55, 2.15, -2.4)
	var B := Vector3(12.0, 2.3, 22.6)
	k.tube("rope", PackedVector3Array([A, (A + B) * 0.5 - Vector3(0, 0.12, 0), B]), 0.006, 5)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - atan2(B.z - A.z, B.x - A.x) + PI * 0.5), (A + B) * 0.5 - Vector3(0, 0.13, 0)))
	k.put(Craft.robe(k, "wo.#e6d8bb", "wo.#a8452f", 0.95), Transform3D(Basis.IDENTITY, Vector3(0, 0.02, 0)))
	k.pop()
	# the hens have a ladder
	k.push(Transform3D(Basis(Vector3.UP, 0.3), Vector3(18.35, 0.0, 23.0)))
	for s: float in [-1.0, 1.0]:
		k.tube("wood", PackedVector3Array([Vector3(s * 0.62, 0.0, 0.20), Vector3(s * 0.62, 1.55, 0.62)]), 0.028, 7, true)
	for i in 3:
		k.tube("wood", PackedVector3Array([Vector3(-0.72, 0.42 + 0.46 * i, 0.31 + 0.125 * i), Vector3(0.72, 0.42 + 0.46 * i, 0.31 + 0.125 * i)]), 0.022, 7, true)
	for q: Array in [[-0.35, 0, 0], [0.10, 0, 2], [0.42, 1, 0], [-0.20, 1, 1], [0.05, 2, 0]]:
		k.put(Fuel.hen(k, 0 if int(q[2]) == 1 else int(q[2])), Transform3D(Basis(Vector3.UP, PI + 0.3 * float(q[0])).scaled(Vector3(1.05, 0.86, 1.05)), Vector3(q[0], 0.43 + 0.46 * int(q[1]), 0.31 + 0.125 * int(q[1]))))
	k.pop()
	k.sol_box(17.6, 0.0, 22.8, 19.1, 1.5, 23.7)
	# somebody has to be within call: the maid's bed, behind the house, with a curtain of its own
	k.push(Transform3D(Basis.IDENTITY, Vector3(11.35, 0.0, 28.6)))
	k.sb("wood", -0.62, 0.26, -1.0, 0.52, 0.36, 1.0, 0.02)
	for x: float in [-0.55, 0.45]:
		for w: float in [-0.92, 0.92]:
			k.tube("wood", PackedVector3Array([Vector3(x, 0.0, w), Vector3(x, 0.34, w)]), 0.03, 7)
	k.put(Parts.cushion(k, "wo.#d9c19a", 1.02, 1.86, 0.16, "wo.#3f6f5c"), Transform3D(Basis.IDENTITY, Vector3(-0.05, 0.36, 0.0)))
	k.put(Parts.cushion(k, "wo.#3f6f5c", 0.52, 0.32, 0.13, "wo.#d9c19a"), Transform3D(Basis.IDENTITY, Vector3(-0.05, 0.51, 0.70)))
	k.pop()
	z.thing({"id": "harem.night.bench", "p": Vector3(13.5, 0.5, 23.9), "kind": "sit", "reach": 2.0})
	z.thing({"id": "harem.night.beans", "p": Vector3(13.13, 0.6, 23.96), "kind": "take", "reach": 1.9})
	z.thing({"id": "harem.night.hens", "p": Vector3(18.35, 1.0, 23.3), "kind": "look", "reach": 3.0})
	z.thing({"id": "harem.night.maid", "p": Vector3(11.3, 0.5, 28.6), "kind": "sit", "reach": 1.9})
