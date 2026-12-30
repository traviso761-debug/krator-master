extends RefCounted
## THE ROOM OF OPALS (second draft, 2026-12-27). It had been a tall bright room with a stone here and there on a shelf, a jeweller's. Now it is low and dark, and the walls are
## nothing but niches: black lacquer, eight rows from the knee to over one's head, a stone in every one on velvet with a pin-prick of light over it (shaders/cd_opals.gdshader
## follows the eye into each of them). The lid is black silk in knife pleats, drawn together to a gilt ring; through the ring one beam comes down on the great one. Axes: the
## Wheel House's own.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const CELL := Vector2(0.34, 0.345)      # (the shader's own)
const ROWS := 8
const FOOT := 0.36
const EAVE := 3.32      # where the silk hangs from
const RING := 1.10
const CROWN := 3.88
const PLEATS := 108
static var stones := 0      # how many niches there are (the words test holds the note to it)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "wheel.opal", {
		"floor": {"key": "blk", "border": [[0.34, "porph"], [0.025, "brass"]]},
		"bands": [[0.0, 0.26, "blk"], [0.26, 0.29, "gilt", 0.012], [0.29, 99.0, "lq.#15100f"]], "wall_h": EAVE + 0.12,
		"at": {"wheel.hub": {"h": 2.92}},
		"door": {"g": {"orders": [[0.06, -0.05, "gilt"], [0.20, 0.05, "opal"], [0.05, 0.05, "gilt"]], "rev": "ta.tq"}},
		"wall": []})
	Rooms.shade_top(z, r["poly"], float(r["y"]) + float(r["h"]) + 0.45)
	var c: Vector2 = r["c"]
	_walls(z, r)
	_silk(z, r, c)
	_floor(k, c)
	_great(z, c)
	# the scales it is all weighed on, the book, and a candle to read it by
	Sets.put(z, r, scales(k), -4.2, 5.2, 150.0)
	k.push(Transform3D(Basis(Vector3.UP, deg_to_rad(150.0)), Rooms.p3(r, -4.2, 0.0, 5.2)))
	k.sol_box(-0.80, 0.0, -0.38, 0.80, 0.80, 0.38)
	k.pop()
	Rooms.furnish(z, r, [["xanadu_common_stool", -3.0, 4.2, 20.0], ["xanadu_common_bench", -1.8, 5.9, 180.0], ["xanadu_common_bench", 1.6, 5.9, 180.0]], {"cr": "bk", "ma": "bk", "or": "br", "lacquer": "blkw", "wood": "blkw"})
	Sets.stand(z, r, -5.55, 5.35, 1.18, 0.85, 4.6, {"key": "bron"})
	# whoever looks after the lights has a ladder that runs along a brass rod, and has left the oil and the wicks at its foot
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(22.0, 0.0, 12.45)))      # (at the east wall, looking into the room; its -z to the wall)
	k.tube("brass", PackedVector3Array([Vector3(-3.1, 3.16, 0.075), Vector3(3.1, 3.16, 0.075)]), 0.012, 10, true)
	for x: float in [-3.0, -1.0, 1.0, 3.0]:
		k.tube("brass", PackedVector3Array([Vector3(x, 3.16, 0.0), Vector3(x, 3.16, 0.075)]), 0.009, 8, true)
	k.put(Craft.ladder(k, 3.10, 0.60), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.70)))
	k.sol_box(-0.26, 0.0, 0.02, 0.26, 2.2, 0.80)
	k.pop()
	Sets.put(z, r, Parts.ewer(k, 0.30, "copr"), 6.12, -1.55, 24.0)
	Sets.put(z, r, Parts.jar(k, 0.24, "terr", "terr"), 6.38, -1.30, 0.0)
	# what light there is: what comes back off eleven hundred cushions, and the beam
	for j in [1, 2, 3, 4]:
		var a: Vector2 = r["poly"][j]
		var b: Vector2 = r["poly"][(j + 1) % 5]
		var m := (a + b) * 0.5
		var n := (c - m).normalized()
		var d := (b - a).normalized()
		n = Vector2(-d.y, d.x) * signf(Vector2(-d.y, d.x).dot(n))
		z.area(Vector3(m.x + n.x * 0.10, 1.75, m.y + n.y * 0.10), Vector3(n.x, 0, n.y), a.distance_to(b) - 0.8, 2.4, Color(0.94, 0.92, 0.84), 0.19, 6.0, {"gi": 1.0, "fog": 0.25, "spec": 0.06})
	z.probe(Rooms.p3(r, 0, 1.75, 0), Vector3(13.7, 3.6, 13.7), {"box": true, "interior": true, "off": Vector3(1.6, 0.1, 1.6)})
	z.thing({"id": "wheel.opal", "p": Rooms.p3(r, 0, 1.5, 0), "kind": "look", "reach": 2.6})
	z.thing({"id": "wheel.fifth", "p": Rooms.p3(r, -4.2, 0.9, 5.2), "kind": "read"})


## eight rows of niches along the four long walls; every other row has one fewer, and stands between the ones below
static func _walls(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	stones = 0
	for j in [1, 2, 3, 4]:
		Sets.on(z, r, j, func(L: float) -> void:
			var n := floori((L - 0.30) / CELL.x)
			var w := n * CELL.x * 0.5
			var y0 := FOOT
			const OUT := 0.035
			for i in ROWS:
				var m := n - (i % 2)
				var h := m * CELL.x * 0.5
				var y := y0 + CELL.y * i
				k.piece_of("opals", Vector3(-h, y, OUT), Vector3(h, y, OUT), Vector3(h, y + CELL.y, OUT), Vector3(-h, y + CELL.y, OUT), Rect2(64.0 * j, -float(i + 1), m, 1.0))
				stones += m
				if i % 2 == 1:
					for s: float in [-1.0, 1.0]:
						k.quad("lq.#15100f", Vector3(minf(s * h, s * w), y, OUT), Vector3(maxf(s * h, s * w), y, OUT), Vector3(maxf(s * h, s * w), y + CELL.y, OUT), Vector3(minf(s * h, s * w), y + CELL.y, OUT), Vector3.BACK)
			# the frame it is all set in: ebony, a thread of gold on its inner edge
			var f := Cd.rect2(-w, y0, w, y0 + CELL.y * ROWS)
			k.mould("lq.#15100f", f, PackedVector2Array([v2(0.0, OUT - 0.002), v2(0.0, 0.060), v2(0.020, 0.072), v2(0.055, 0.072), v2(0.075, 0.055), v2(0.075, 0.0)]), true)
			k.mould("gilt", f, PackedVector2Array([v2(-0.001, OUT), v2(-0.001, 0.0605), v2(0.006, 0.066)]), true))


## the lid: black silk in knife pleats from the eave to the ring, a gold cord in the edge of every sixth; over the ring a shaft, dark, with one star in it
static func _silk(z: Node3D, r: Dictionary, c: Vector2) -> void:
	var k: Cd = z.k
	var poly: PackedVector2Array = Cd.inset(r["poly"], 0.03)
	var round_ := 0.0
	var at := [0.0]
	for j in poly.size():
		round_ += poly[j].distance_to(poly[(j + 1) % poly.size()])
		at.append(round_)
	var on := func(s: float) -> Vector2:
		s = fposmod(s, round_)
		for j in poly.size():
			if s <= float(at[j + 1]):
				return poly[j].lerp(poly[(j + 1) % poly.size()], (s - float(at[j])) / (float(at[j + 1]) - float(at[j])))
		return poly[0]
	# (the pleats come together evenly about the ring, and stand evenly along the walls)
	var line := func(i: int) -> PackedVector3Array:      # one crease: even ones hang, odd ones stand
		var e: Vector2 = on.call(round_ * i / (PLEATS * 2.0))
		var a := (e - c).angle()
		var q := c + Vector2(cos(a), sin(a)) * RING
		var out := PackedVector3Array()
		for g in 9:
			var t := g / 8.0
			var p := e.lerp(q, t)
			var fold := lerpf(0.105, 0.024, t) * (-0.5 if i % 2 == 0 else 0.5)
			out.append(Vector3(p.x, lerpf(EAVE, CROWN, t) - 0.13 * sin(PI * t) * (1.0 - 0.35 * t) + fold, p.y))
		return out
	for i in PLEATS * 2:
		var a: PackedVector3Array = line.call(i)
		var b: PackedVector3Array = line.call(i + 1)
		k.sheet("sk.#1a1318", [a, b], false, 1.0 if (b[0] - a[0]).cross(a[1] - a[0]).y > 0.0 else -1.0)
		if i % 12 == 0:      # a braid of yellow silk, two fingers wide, sewn along the crease
			var l := PackedVector3Array()
			var m := PackedVector3Array()
			for g in a.size():
				var w := (b[g] - a[g]).normalized() * 0.011
				w.y = 0.0
				l.append(a[g] - w + Vector3(0, -0.005, 0))
				m.append(a[g] + w + Vector3(0, -0.005, 0))
			k.sheet("sk.#a8843a", [l, m], false, 1.0 if (m[0] - l[0]).cross(l[1] - l[0]).y > 0.0 else -1.0)
	k.sweep("gilt", poly, PackedVector2Array([v2(0.0, -0.115), v2(0.026, -0.105), v2(0.034, -0.085), v2(0.026, -0.065), v2(0.0, -0.055)]), EAVE, {"closed": true})
	k.lathe_at("gilt", c, PackedVector2Array([v2(RING + 0.05, CROWN + 0.03), v2(RING + 0.05, CROWN - 0.03), v2(RING - 0.01, CROWN - 0.055), v2(RING - 0.05, CROWN - 0.02), v2(RING - 0.05, CROWN + 0.05)]), 64)
	# (inside the shaft one looks up past a black drum at the night)
	var n := 48
	var low := PackedVector3Array()
	var high := PackedVector3Array()
	for i in n + 1:
		var a := TAU * i / n
		low.append(Vector3(c.x + cos(a) * (RING + 0.03), CROWN - 0.02, c.y + sin(a) * (RING + 0.03)))
		high.append(Vector3(low[i].x, 6.30, low[i].z))
	k.sheet("vt.#0c0a0e", [low, high], false, 1.0, true)
	k.flat("nstar", Cd.ring(n, RING + 0.05, c), 6.30, false)
	k.lathe_at("bron", c, PackedVector2Array([v2(0.0, 5.86), v2(0.05, 5.87), v2(0.075, 5.92), v2(0.06, 6.06), v2(0.02, 6.10), v2(0.014, 6.30)]), 20)
	k.lathe_at("g.star", c, PackedVector2Array([v2(0.0, 5.848), v2(0.034, 5.852), v2(0.038, 5.866)]), 16)


## black stone, and in it rings of brass as they run out from where something has fallen into water, each farther from the last
static func _floor(k: Cd, c: Vector2) -> void:
	var q := 1.62
	while q < 6.2:
		k.band("brass", Cd.ring(72, q + 0.006, c), Cd.ring(72, q - 0.006, c), 0.0022)
		q *= 1.30


# ------------------------------------------------------------------ the great one
## where the skin of a stone r across is: a round it, t down from its crown. Uncut on one side, polished on the other
static func skin(r: float, seed_: float, a: float, t: float) -> Vector3:
	var q := r * (1.0 + 0.10 * sin(a * 2.0 + seed_) * sin(t) + 0.07 * cos(a * 3.0 - t * 2.0 + seed_ * 1.7) * sin(t))
	return Vector3(cos(a) * sin(t) * q, cos(t) * q * 0.80, sin(a) * sin(t) * q)


static func gem(k: Cd, r: float, seed_: float, key := "opal.b") -> void:
	var rows: Array = []
	for i in 21:
		var row := PackedVector3Array()
		for j in 41:
			row.append(skin(r, seed_, TAU * (j % 40) / 40.0, PI * i / 20.0))
		rows.append(row)
	k.sheet(key, rows, false, 1.0)


## on two steps of black stone, eight claws of bronze out of one stem, and each of them has hold of it
static func _great(z: Node3D, c: Vector2) -> void:
	var k: Cd = z.k
	const HIGH := 1.50
	const R := 0.44
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	k.prism("blk", Cd.ring(8, 1.0, Vector2.ZERO, PI / 8), 0.0, 0.17)
	k.band("brass", Cd.ring(8, 0.96, Vector2.ZERO, PI / 8), Cd.ring(8, 0.945, Vector2.ZERO, PI / 8), 0.172)
	k.prism("porph", Cd.ring(8, 0.62, Vector2.ZERO, PI / 8), 0.17, 0.33)
	k.lathe("bron", PackedVector2Array([v2(0.40, 0.33), v2(0.38, 0.37), v2(0.25, 0.42), v2(0.13, 0.52), v2(0.095, 0.66), v2(0.12, 0.70), v2(0.12, 0.73), v2(0.090, 0.76), v2(0.085, 0.92), v2(0.15, 1.00), v2(0.18, 1.03), v2(0.0, 1.06)]), 40)
	for j in 8:
		var a := TAU * j / 8.0 + 0.2
		var d := Vector3(cos(a), 0, sin(a))
		# up out of the stem, away from it, and in again over the widest place: the last joint lies on the stone
		var hold := [skin(R, 7.0, a, 2.02), skin(R, 7.0, a, 1.80), skin(R, 7.0, a, 1.60), skin(R, 7.0, a, 1.44)]
		var pts := PackedVector3Array([d * 0.12 + Vector3(0, 0.96, 0), d * 0.23 + Vector3(0, 1.00, 0), d * 0.345 + Vector3(0, 1.10, 0)])
		var wide := [0.034, 0.030, 0.027]
		for i in 4:
			var p: Vector3 = hold[i]
			pts.append(Vector3(p.x, HIGH + p.y, p.z) + d * [0.052, 0.026, 0.013, 0.004][i])
			wide.append([0.025, 0.021, 0.015, 0.004][i])
		var line := PackedVector3Array()      # (drawn through those places in one curve)
		var thick := []
		for i in pts.size() - 1:
			for q in 4:
				line.append(pts[i].cubic_interpolate(pts[i + 1], pts[maxi(i - 1, 0)], pts[mini(i + 2, pts.size() - 1)], q / 4.0))
				thick.append(lerpf(wide[i], wide[i + 1], q / 4.0))
		line.append(pts[-1])
		thick.append(wide[-1])
		k.tube("bron", line, thick, 10, true)
		k.ball("bron", pts[2], 0.034, 12, 1.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, HIGH, 0)))
	gem(k, R, 7.0, "opal.g")
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.95, 2.0)
	k.pop()
	z.spot(Vector3(c.x, 5.80, c.y), Vector3(c.x, 1.4, c.y), Color(1.0, 0.95, 0.86), 13.0, 7.5, 8.5, {"shadow": true, "size": 0.03, "fog": 1.6, "spec": 2.0, "gi": 1.0})


## the table the Fifth is weighed at: ebony, a brass balance on it, its pans on threads, a roll of black velvet, eight weights in a row, and the book
static func scales(k: Cd) -> String:
	if k.has_part("opal_scales"):
		return "opal_scales"
	var p := k.piece("opal_scales")
	p.bx("blkw", -0.80, 0.735, -0.38, 0.80, 0.785, 0.38, 0.010, "")
	p.bx("blkw", -0.74, 0.62, -0.33, 0.74, 0.735, 0.33, 0.0, "t")
	p.bx("brass", -0.745, 0.640, -0.335, 0.745, 0.648, 0.335, 0.0, "tb")
	for x: float in [-0.70, 0.70]:
		for y: float in [-0.29, 0.29]:
			p.push(Transform3D(Basis.IDENTITY, Vector3(x, 0, y)))
			p.lathe("blkw", PackedVector2Array([v2(0.024, 0.0), v2(0.030, 0.03), v2(0.018, 0.07), v2(0.026, 0.34), v2(0.036, 0.56), v2(0.036, 0.63)]), 14)
			p.pop()
	# the balance
	const T := 0.785
	p.push(Transform3D(Basis.IDENTITY, Vector3(0.12, T, -0.12)))
	p.lathe("brass", PackedVector2Array([v2(0.085, 0.0), v2(0.085, 0.012), v2(0.030, 0.030), v2(0.011, 0.060), v2(0.009, 0.42), v2(0.018, 0.435), v2(0.006, 0.455), v2(0.0, 0.47)]), 20)
	var lean := 0.035
	var ends := [Vector3(-0.27, 0.425 + lean, 0.0), Vector3(0.27, 0.425 - lean, 0.0)]
	p.tube("brass", PackedVector3Array([ends[0], Vector3(-0.10, 0.452, 0), Vector3(0.10, 0.446, 0), ends[1]]), [0.004, 0.007, 0.007, 0.004], 8, true)
	for e: Vector3 in ends:
		for q in 3:
			var a := TAU * q / 3.0 + 0.4
			p.tube("rope", PackedVector3Array([e, e + Vector3(cos(a) * 0.088, -0.30, sin(a) * 0.088)]), 0.0011, 4)
		p.lathe_at("brass", v2(e.x, e.z), PackedVector2Array([v2(0.0, e.y - 0.328), v2(0.055, e.y - 0.322), v2(0.092, e.y - 0.300), v2(0.094, e.y - 0.296), v2(0.054, e.y - 0.317), v2(0.0, e.y - 0.323)]), 24)
	p.push(Transform3D(Basis.IDENTITY, ends[1] + Vector3(0, -0.300, 0)))
	gem(p, 0.030, 3.0)
	p.pop()
	p.pop()
	p.bx("vt.#0c0a10", -0.62, T, -0.30, -0.24, T + 0.006, -0.02, 0.0, "b")
	for q in 5:      # what is still to be weighed
		p.push(Transform3D(Basis(Vector3.UP, q * 1.7), Vector3(-0.56 + 0.065 * q, T + 0.020, -0.18 + 0.05 * sin(q * 2.0))))
		gem(p, 0.015 + 0.004 * (q % 3), 11.0 + q)
		p.pop()
	for q in 8:
		var h := 0.010 + 0.0055 * q
		p.push(Transform3D(Basis.IDENTITY, Vector3(-0.10 + 0.062 * q, T, 0.13)))
		p.lathe("brass", PackedVector2Array([v2(0.006 + h * 0.42, 0.0), v2(0.006 + h * 0.42, h), v2(0.003, h + 0.002), v2(0.004, h + 0.008), v2(0.0, h + 0.010)]), 12)
		p.pop()
	# the book lies open toward whoever sits here
	p.push(Transform3D(Basis(Vector3.UP, 0.10), Vector3(-0.42, T, 0.16)))
	p.bx("le.#2b1a15", -0.20, 0.0, -0.14, 0.20, 0.008, 0.14, 0.0, "b")
	for s: float in [-1.0, 1.0]:
		var far := PackedVector3Array()
		var near := PackedVector3Array()
		for i in 9:
			var t := i / 8.0
			far.append(Vector3(s * 0.19 * t, 0.010 + 0.020 * sin(PI * pow(t, 0.55)) * (1.0 - 0.4 * t), -0.13))
			near.append(far[i] + Vector3(0, 0, 0.26))
		p.sheet("page.b", [far, near], false, -s)
	p.pop()
	return "opal_scales"
