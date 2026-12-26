extends RefCounted
## THE SURVEY (2026-12-24; made new on the 25th), the Chancellery's long room. All of it is one map: floor, walls and ceiling are cut out of the same country, and its level
## lines go round every corner, lamp-black on the lime and brass in the slate; here and there they stop, where nobody has been. Down the middle goes the valley itself,
## twenty-eight metres of it, built up out of boards sawn along the levels, with real water in it. It lies on seventeen stone rollers, on its way to the sea: a hand's
## breadth a reign. On it stands the citadel, in it the house of seals, in that the table: there is a glass to see it by. In the south the line goes down that the
## surveyors took into the caves.
## Axes: the zone's own (117, -0.3, 121): x east, z south. The table's own: x across it (west is +), z down the river, 0 at the snow, 28 at the sea.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Bath := preload("res://citadel/cd_bath_rooms.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")
const TALLOW := Color(1.0, 0.87, 0.68)
const DAY := Color(0.95, 0.975, 1.0)
const LIME := "lime.w"
const STONE := "old.d"
const OAK := "oak"
const DARK := "oak.d"
const BONE := "pt.#b5a98e"
const BONE2 := "pt.#8d8370"
const LAND := "cont.w"
const PALE := {"lacquer": "oak", "gold": "bron", "bron": "bron", "cr": "br", "cloth": "mu.#7d7362", "wood": "oak", "stone": "cu.sl", "tile": "cu.sl", "ceramic": "cu.#54504a", "reed": "plait"}
const X := 9.7
const HEAD := 14.5                        # where the table's snow ends, in the south
const LONG := 28.0
const HALF := 1.2
const BASE := 0.80                        # the boards begin here; under them lies the beam
const SEA := 0.925
const HERE := 19.5                        # how far down the river the citadel stands: over against the door
const REIGNS := 17
static var _n: FastNoiseLite


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func noise() -> FastNoiseLite:
	if _n == null:
		_n = FastNoiseLite.new()
		_n.seed = 1797
		_n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		_n.frequency = 1.0
	return _n


## a place on the table, in the room
static func at(x: float, y: float, z: float) -> Vector3:
	return Vector3(X - x, y, HEAD - z)


# ------------------------------------------------------------------ the valley
static func river(z: float) -> float:
	return (0.26 * sin(z * 0.52 + 0.6) + 0.10 * sin(z * 1.37 + 2.0)) * smoothstep(0.0, 3.0, z)


static func bed(z: float) -> float:
	return lerpf(1.16, 0.93, minf(z / 24.6, 1.0))


static func seat() -> Vector2:
	return v2(river(HERE) + 0.62, HERE)


## how high the wood stands at a place, and how high that is over the river
static func land(x: float, z: float) -> Vector2:
	var b := bed(z)
	var d := absf(x - river(z))
	var t := z / LONG
	var level := lerpf(0.045, 0.50, smoothstep(0.10, 0.80, t))
	var tall := lerpf(0.70, 0.10, pow(clampf(t * 1.12, 0.0, 1.0), 0.75))
	var n := noise()
	var a := maxf(0.0, 1.0 - absf(n.get_noise_2d(x * 1.5 + 3.0, z * 0.9)) * 2.1)
	var c := maxf(0.0, 1.0 - absf(n.get_noise_2d(x * 3.4 + 11.0, z * 2.3 + 5.0)) * 2.1)
	var e := n.get_noise_2d(x * 9.0, z * 7.0)
	var up := smoothstep(level, level + 0.52, d)
	var h := tall * up * (0.22 + 0.50 * a + 0.28 * c + 0.05 * e) + 0.012 * smoothstep(0.05, 0.22, d) + 0.004 * smoothstep(0.034, 0.046, d)
	if d < 0.040:
		h = -0.022 * (1.0 - pow(d / 0.040, 2.0))
	# the hill the citadel stands on
	var q := v2(x, z).distance_to(seat())
	if q < 0.60:
		h = lerpf(h, 0.080, (1.0 - smoothstep(0.30, 0.47, q)) * smoothstep(0.06, 0.20, d))
	var y := b + h
	# the sea
	var s := z - (25.05 + 0.30 * sin(x * 2.3 + 0.5) + 0.20 * sin(x * 5.1) - 0.42 * exp(-pow(x - river(z), 2.0) / 0.035))
	if s > -0.6:
		var floor_ := 0.868
		for i: Array in [[0.42, 26.35, 0.19, 0.17], [-0.58, 26.9, 0.12, 0.11], [-0.22, 27.25, 0.08, 0.09], [0.12, 26.0, 0.07, 0.075]]:
			floor_ = maxf(floor_, 0.868 + float(i[3]) * (1.0 - pow(v2(x - float(i[0]), z - float(i[1])).length() / float(i[2]), 2.0)))
		y = lerpf(y, floor_, smoothstep(0.0, 0.30, s))
		y = lerpf(y, 0.985 + 0.012 * e, smoothstep(1.02, 1.12, absf(x)) * smoothstep(-0.6, 0.1, s))
		if absf(x) > 0.065:
			y = lerpf(y, 0.985, smoothstep(27.70, 27.82, z))
	return v2(y, y - b)


static func _across(z: float) -> PackedFloat32Array:
	var r := river(z)
	var out := PackedFloat32Array()
	for i in 25:
		out.append(lerpf(-HALF, r - 0.056, 1.0 - pow(1.0 - i / 25.0, 1.25)))
	for d: float in [-0.056, -0.041, -0.030, -0.012, 0.012, 0.030, 0.041, 0.056]:
		out.append(r + d)
	for i in 25:
		out.append(lerpf(r + 0.056, HALF, pow((i + 1) / 25.0, 1.25)))
	return out


static func _valley(k: Cd) -> void:
	var p := k.piece("valley", 0.0)
	var b := p.buf("layers")
	var n := 440
	var w := 58
	var left: Array = []
	var right: Array = []
	for j in n + 1:
		var z := LONG * j / n
		var xs := _across(z)
		for i in w:
			var x := xs[i]
			var l := land(x, z)
			var e := 0.012
			var N := Vector3(land(x - e, z).x - land(x + e, z).x, 2.0 * e, land(x, z - e).x - land(x, z + e).x).normalized()
			b.v.append(Vector3(x, l.x, z))
			b.n.append(N)
			b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
			b.u.append(v2(x - river(z), l.y))
			if i < w - 1 and j < n:
				var o := j * w + i
				b.i.append_array(PackedInt32Array([o, o + 1, o + 1 + w, o, o + 1 + w, o + w]))
		for s: float in [-1.0, 1.0]:      # where the land is cut off, the boards
			(left if s < 0.0 else right).append(PackedVector3Array([Vector3(HALF * s, land(HALF * s, z).x, z), Vector3(HALF * s, BASE, z)]))
	p.sheet("layers", left, false, 1.0)
	p.sheet("layers", right, false, -1.0)
	p.flat(DARK, Cd.rect2(-HALF, 0.0, HALF, LONG), BASE, false)
	for e: float in [0.0, LONG]:
		var out := PackedVector2Array([v2(-HALF, BASE)])
		for i in 49:
			var x := -HALF + 2.0 * HALF * i / 48.0
			out.append(v2(x, land(x, e).x))
		out.append(v2(HALF, BASE))
		p.plate("layers", out, e, {"back": e < 1.0})
	k.put("valley", Transform3D(Basis(Vector3.UP, PI), Vector3(X, 0, HEAD)))
	k.sol_box(X - 1.21, 0.0, HEAD - LONG, X + 1.21, 1.06, HEAD)


## what it lies on, and goes on: one squared trunk, seventeen rollers, two rails that have been laid as far as the door
static func _under(z: Node3D, k: Cd) -> void:
	var z0 := HEAD - LONG
	k.bx(OAK, X - 1.06, 0.42, z0 + 0.04, X + 1.06, BASE, HEAD - 0.04, 0.03, "t")
	for i in 5:      # (iron round it, where it wants to split)
		var w := z0 + 0.5 + (LONG - 1.0) * i / 4.0
		k.bx("fe", X - 1.068, 0.412, w - 0.05, X + 1.068, BASE, w + 0.05, 0.004, "t")
	for s: float in [-1.0, 1.0]:
		k.bx(STONE, X + 0.70 * s - 0.17, 0.0, -17.0, X + 0.70 * s + 0.17, 0.052, HEAD + 0.75, 0.008, "b")
	for i in REIGNS + 1:      # (the one behind is carried to the front when it is its turn; it lies there already)
		var w := z0 + 0.45 + 1.68 * i if i < REIGNS else z0 - 1.55
		k.put(_roller(k, i % 3), Transform3D(Basis(Vector3.UP, 0.015 * sin(i * 2.7)) * Basis(Vector3.RIGHT, i * 1.3), Vector3(X, 0.236, w)))
	k.sol_box(X - 1.2, 0.0, z0 - 1.75, X + 1.2, 0.42, z0 - 1.35)
	for s: float in [-1.0, 1.0]:      # two wedges, in front of the first
		k.push(Transform3D(Basis.IDENTITY, Vector3(X + 0.70 * s, 0.052, z0 + 0.16)))
		k.taper(DARK, Cd.rect2(-0.08, -0.16, 0.08, 0.10), 0.0, Cd.rect2(-0.08, 0.06, 0.08, 0.10), 0.11, {"bot": false})
		k.pop()
	z.thing({"id": "maps.rollers", "p": at(1.2, 0.3, 12.0), "kind": "look", "reach": 3.0})


static func _roller(k: Cd, j: int) -> String:
	var nm := "maproller_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))
	var r := 0.184
	p.lathe("mill", PackedVector2Array([v2(0.0, -1.16), v2(r - 0.03, -1.16), v2(r - 0.008, -1.14), v2(r - 0.002, -1.10 + 0.01 * j), v2(r, -0.4), v2(r - 0.001, 0.5), v2(r - 0.003, 1.11), v2(r - 0.012, 1.145), v2(r - 0.035, 1.16), v2(0.0, 1.16)]), 28)
	p.pop()
	return nm


# ------------------------------------------------------------------ what stands on it
static func _small(k: Cd) -> void:
	var a := k.piece("tinyfir", 14.0)
	a.lathe(DARK, PackedVector2Array([v2(0.0085, -0.004), v2(0.0050, 0.022), v2(0.0, 0.050)]), 6)
	var b := k.piece("tinyround", 14.0)
	b.lathe(DARK, PackedVector2Array([v2(0.0072, -0.004), v2(0.0060, 0.012), v2(0.0, 0.026)]), 6)
	for j in 3:
		var h := k.piece("tinyhouse_%d" % j, 14.0)
		var w: float = [0.011, 0.0085, 0.007][j]
		h.taper(BONE, Cd.rect2(-w, -0.0075, w, 0.0075), -0.006, Cd.rect2(-w * 0.94, -0.0070, w * 0.94, 0.0070), [0.013, 0.017, 0.010][j], {"bot": false})
	var g := k.piece("tinypin", 20.0)
	g.tube("fe", PackedVector3Array([Vector3(0, -0.01, 0), Vector3(0, 0.150, 0)]), 0.0013, 5)
	g.ball(BONE, Vector3(0, 0.152, 0), 0.0042, 8)
	var e := k.piece("tinyboat", 16.0)
	e.tube(DARK, PackedVector3Array([Vector3(0, 0.020, -0.060), Vector3(0, 0.007, -0.040), Vector3(0, 0.003, 0), Vector3(0, 0.008, 0.040), Vector3(0, 0.024, 0.062)]), [0.002, 0.011, 0.015, 0.011, 0.002], 8, true)
	e.tube(DARK, PackedVector3Array([Vector3(0, 0.0, 0.006), Vector3(0, 0.085, 0.006)]), 0.0013, 4)
	for s: float in [-1.0, 1.0]:
		var q: Array = [Vector3(0.0, 0.022, -0.030), Vector3(0.010, 0.026, 0.040), Vector3(0.012, 0.060, 0.030), Vector3(0, 0.092, 0.004)]
		e.quad(BONE, q[0], q[1], q[2], q[3], Vector3(s, 0, 0))


static func _stand_on(k: Cd, nm: String, x: float, z: float, turn: float, s := 1.0) -> void:
	k.put(nm, Transform3D(Basis(Vector3.UP, turn).scaled(Vector3(s, s, s)), at(x, land(x, z).x, z)))


static func _peopled(z: Node3D, k: Cd) -> void:
	_small(k)
	var rng := RandomNumberGenerator.new()
	rng.seed = 18
	var here := seat()
	for i in 5200:
		var x := rng.randf_range(-1.16, 1.16)
		var w := rng.randf_range(0.8, 24.8)
		var l := land(x, w)
		var turn := rng.randf() * TAU
		var s := rng.randf_range(0.8, 1.5)
		var high := 0.55 - 0.018 * w
		if l.y < 0.040 or l.y > high or v2(x, w).distance_to(here) < 0.52:
			continue
		if noise().get_noise_2d(x * 2.6 + 30.0, w * 1.6) < 0.10:      # (woods stand together)
			continue
		_stand_on(k, "tinyfir" if l.y > 0.10 or i % 3 == 0 else "tinyround", x, w, turn, s)
	for i in 18:      # the villages, as many as there are columns in the porch
		var w := 3.6 + 1.16 * i + 0.3 * sin(i * 2.1)
		var side := 1.0 if i % 2 else -1.0
		if absf(w - HERE) < 0.9:
			side = -1.0
		var c := v2(river(w) + side * (0.13 + 0.05 * absf(sin(i * 1.3))), w)
		for j in 7 + i % 4:
			var a := j * 2.399 + i
			var o := c + v2(cos(a), sin(a)) * (0.020 + 0.017 * sqrt(float(j)) * 1.5)
			if absf(o.x - river(o.y)) > 0.062:
				_stand_on(k, "tinyhouse_%d" % ((i + j) % 3), o.x, o.y, a * 1.7, 1.05)
		_stand_on(k, "tinypin", c.x + side * 0.03, c.y, 0.0)
	# the steps down to the harbour, cut in bone, and at the bottom a pin
	var hz := HERE + 0.27
	var hx := river(hz)
	var quay := land(hx + 0.10, hz).x + 0.008
	var brink := land(hx + 0.030, hz).x + 0.006
	var h0 := at(hx + 0.085, quay, hz)
	k.bx(BONE2, h0.x - 0.050, brink - 0.03, h0.z - 0.046, h0.x, quay, h0.z + 0.046, 0.0008, "b")
	for i in 7:
		var x := h0.x + 0.0076 * i
		k.bx(BONE, x, brink - 0.03, h0.z - 0.026, x + 0.0076, lerpf(quay, brink, (i + 1) / 7.0), h0.z + 0.026, 0.0, "b")
	var foot := Vector3(h0.x + 0.0076 * 6.5, brink, h0.z + 0.004)
	k.tube("steel", PackedVector3Array([foot - Vector3(0, 0.01, 0), foot + Vector3(0.002, 0.034, 0.001)]), 0.0006, 5)
	k.ball("pt.#7d1f2c", foot + Vector3(0.002, 0.035, 0.001), 0.0021, 9)
	for i in 150:      # the city round the wall
		var a := i * 2.399
		var d := 0.335 + 0.0205 * sqrt(float(i)) * 1.15
		var o := here + v2(cos(a) * d, sin(a) * d * 1.15)
		if absf(o.x - river(o.y)) > 0.070 and absf(o.x) < 1.14 and o.distance_to(v2(hx + 0.10, hz)) > 0.075:
			_stand_on(k, "tinyhouse_%d" % (i % 3), o.x, o.y, a + 0.3 * sin(i * 3.1), 0.9)
	for q: Array in [[0.62, 25.95, 0.5], [-0.35, 26.35, 2.2], [0.05, 26.85, 1.1], [-0.75, 25.95, 0.2], [0.72, 27.1, 2.8]]:
		k.put("tinyboat", Transform3D(Basis(Vector3.UP, q[2]), at(q[0], SEA, q[1])))
	_citadel(z, k)


## the citadel, as large as a tray, cut in bone
static func _citadel(z: Node3D, k: Cd) -> void:
	var here := seat()
	var y := land(here.x, here.y).x
	var s := 0.46 / 416.0
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(s, s, s)), at(here.x, y, here.y) + Vector3(0, 0, -122.0 * s)))      # (in here: the citadel's own metres, X and Z)
	var wall := Cd.rect2(-208, 0, 208, 244)
	k.taper(BONE2, wall, -14.0, Cd.inset(wall, 1.0), 16.0, {"bot": false})
	k.taper(BONE, Cd.inset(wall, -3.0), 0.0, Cd.inset(wall, -2.0), 22.0, {"bot": false, "top": false})
	k.taper(BONE, Cd.inset(wall, 7.0), 15.0, Cd.inset(wall, 7.0), 22.0, {"bot": false, "top": false, "in": true})
	k.band(BONE, Cd.inset(wall, -2.0), Cd.inset(wall, 7.0), 22.0, true)
	for i in 7:      # the towers
		for q: Vector2 in [v2(-208.0 + 69.3 * i, 0.0), v2(-208.0 + 69.3 * i, 244.0), v2(-208.0, 40.7 * i), v2(208.0, 40.7 * i)]:
			k.lathe_at(BONE, q, PackedVector2Array([v2(12, -10), v2(10, 34), v2(12, 35), v2(0, 35)]), 10)
	k.bx(BONE, -26, 0, -16, 26, 40, 12, 0.0)
	# the court, the palace, the Dome in Air
	k.flat(BONE, Cd.rect2(-46, 16, 46, 98), 16.6, true)
	k.lathe_at(DARK, v2(0, 60), PackedVector2Array([v2(24, 17.5), v2(0, 17.5)]), 24)
	k.bx(BONE, -60, 10, 104, 60, 36, 216, 0.0)
	k.lathe_at(BONE, v2(0, 120), PackedVector2Array([v2(16, 36), v2(16, 58), v2(18, 66), v2(14, 80), v2(6, 90), v2(0, 96)]), 16)
	k.lathe_at(BONE, v2(0, 193), PackedVector2Array([v2(24, 36), v2(23, 50), v2(15, 62), v2(0, 68)]), 16)
	k.bx(BONE, -9.6, 0, 230, 13, 54, 245, 0.0)
	# the Pleasure Dome, half of it in ebony
	k.lathe_at(BONE, v2(-126, 70), PackedVector2Array([v2(26, 14), v2(26, 34), v2(23, 48), v2(14, 60), v2(0, 66)]), 20)
	k.lathe_at("pt.#17130f", v2(-101, 45), PackedVector2Array([v2(12, 14), v2(12, 30), v2(9, 38), v2(0, 44)]), 16)
	# the temple, the bath, the yard, the Vizier, the street
	k.lathe_at(BONE, v2(-112, 204), PackedVector2Array([v2(18, 14), v2(16, 34), v2(9, 46), v2(0, 56)]), 14)
	for q: Array in [[142, 112, 202, 128], [73, 33, 117, 58], [100, 160, 137, 230], [101, 103, 133, 141], [-205, 26, -160, 103], [-205, 115, -160, 164], [150, 210, 200, 236]]:
		k.bx(BONE, q[0], 12, q[1], q[2], 29, q[3], 0.0)
	k.flat(DARK, Cd.rect2(66, 100, 98, 232), 16.8, true)
	k.lathe_at(DARK, v2(168, 43), PackedVector2Array([v2(26, 17.0), v2(0, 17.0)]), 20)
	k.pop()
	z.thing({"id": "maps.citadel", "p": at(here.x, y + 0.1, here.y), "kind": "look", "reach": 2.8})
	_glass(z, k, at(here.x, y + 0.40, here.y))


## and a glass to see it by; what one sees in it is the house one is in, without its roof
static func _glass(z: Node3D, k: Cd, c: Vector3) -> void:
	var n := Vector3(-0.42, 0.90, 0.0).normalized()
	var fr := Transform3D(Basis(Vector3(0, 0, 1), n.cross(Vector3(0, 0, 1)), n), c)
	k.push(fr)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))      # (y now looks out of the glass)
	k.lathe("bron", PackedVector2Array([v2(0.0, -0.022), v2(0.196, -0.022), v2(0.212, -0.012), v2(0.214, 0.008), v2(0.202, 0.020), v2(0.190, 0.016), v2(0.186, 0.0)]), 56)
	k.lathe("glass", PackedVector2Array([v2(0.188, 0.012), v2(0.176, 0.040), v2(0.138, 0.066), v2(0.080, 0.082), v2(0.0, 0.088)]), 40)
	k.lathe(BONE2, PackedVector2Array([v2(0.188, 0.0), v2(0.0, 0.0)]), 40)
	k.pop()
	var s := 0.0074
	var m := func(x: float, w: float) -> Vector2: return v2((w - 1.0) * s, x * s)      # (from the zone's axes)
	var room := func(key: String, x0: float, w0: float, x1: float, w1: float, y: float) -> void:
		var a: Vector2 = m.call(x0, w0)
		var b: Vector2 = m.call(x1, w1)
		k.plate(key, Cd.rect2(a.x, a.y, b.x, b.y), y, {})
	room.call(BONE, -15.4, -17.4, 15.4, 19.4, 0.0012)
	var mid: Vector2 = m.call(-6.2, -5.7)      # the hall: a ring in its floor, and the black table
	k.plate("bron.d", Cd.ring(40, 4.40 * s, mid), 0.0016, {})
	k.plate(BONE, Cd.ring(40, 4.18 * s, mid), 0.0020, {})
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(mid.x, mid.y, 0.0)))
	k.lathe("noir", PackedVector2Array([v2(0.62 * s, 0.0), v2(0.62 * s, 0.86 * s), v2(0.74 * s, 0.94 * s), v2(0.0, 0.94 * s)]), 8)
	k.pop()
	room.call(BONE2, -15.0, 7.4, 3.0, 19.0, 0.0022)
	room.call("pt.#3a3d40", 4.4, -17.0, 15.0, 19.0, 0.0022)
	var wax := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		var r := 1.5 + 0.35 * sin(a * 3.0 + 1.0)
		wax.append(m.call(-2.9 + cos(a) * r * 1.35, 11.3 + sin(a) * r))
	wax.reverse()
	k.plate("wax.d", wax, 0.0034, {})
	for q: Array in [[-15.4, -17.4, -15.0, 19.4], [15.0, -17.4, 15.4, 19.4], [-15.0, -17.4, -7.0, -17.0], [-5.0, -17.4, 15.0, -17.0], [-15.0, 19.0, 15.0, 19.4], [3.0, -17.0, 4.4, -6.0], [3.0, -4.0, 4.4, 19.0], [-15.0, 6.0, -6.6, 7.4], [-5.4, 6.0, 3.0, 7.4]]:
		var a: Vector2 = m.call(q[0], q[1])
		var b: Vector2 = m.call(q[2], q[3])
		k.bx(BONE, a.x, a.y, 0.0, b.x, b.y, 0.0235, 0.0)
	var t0: Vector2 = m.call(8.5, -13.5)
	var t1: Vector2 = m.call(10.9, 14.5)
	k.bx(OAK, t0.x, t0.y, 0.0, t1.x, t1.y, 0.0085, 0.0015)
	var line := PackedVector3Array()
	for i in 24:
		var w := LONG * i / 23.0
		var q: Vector2 = m.call(X - river(w), HEAD - w)
		line.append(Vector3(q.x, q.y, 0.0088))
	k.tube("pt.#14181b", line, 0.0007, 4)
	var g: Vector2 = m.call(X - seat().x, HEAD - HERE)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(g.x, g.y, 0.0085)))
	k.lathe(BONE, PackedVector2Array([v2(0.0024, 0.0), v2(0.0022, 0.0012), v2(0.0, 0.0012)]), 8)
	k.lathe("bron", PackedVector2Array([v2(0.0022, 0.0040), v2(0.0028, 0.0044), v2(0.0022, 0.0048), v2(0.0, 0.0050)]), 10)
	k.pop()
	# somebody bends over it with a glass
	var h: Vector2 = m.call(X - 1.9, -5.0)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.RIGHT, -0.30), Vector3(h.x, h.y, 0.002)))
	k.lathe(DARK, PackedVector2Array([v2(0.0042, 0.0), v2(0.0034, 0.006), v2(0.0026, 0.0115), v2(0.0, 0.0125)]), 10)
	k.ball(DARK, Vector3(0, 0.0142, 0), 0.0020, 8)
	k.pop()
	k.pop()
	# the arm it is on
	var q := fr * Vector3(0.0, -0.212, 0.0)
	var foot := Vector3(X - 1.245, 0.86, -5.0)
	k.tube("bron", PackedVector3Array([foot, foot + Vector3(-0.06, 0.10, 0), foot + Vector3(-0.09, 0.26, 0), foot + Vector3(-0.03, 0.44, 0), q + Vector3(-0.10, 0.0, 0), q]), [0.020, 0.018, 0.016, 0.014, 0.012, 0.012], 10, true)
	k.ball("bron", foot + Vector3(-0.09, 0.26, 0), 0.027, 12)
	k.ball("bron", q, 0.020, 12)
	k.bx("bron", foot.x - 0.035, 0.80, -5.05, foot.x + 0.02, 0.92, -4.95, 0.006)
	z.thing({"id": "maps.glass", "p": c + Vector3(0, 0.05, 0), "kind": "look", "reach": 2.6})


# ------------------------------------------------------------------ the room
static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"head": "trap", "orders": [[0.12, -0.04, OAK]], "rev": LAND, "deep": 0.6, "open": true, "sill": OAK}
	var east: Array = []
	for x: float in [-14.175, -8.575, -2.975, 2.625, 8.225, 13.825]:
		east.append(pane.merged({"x": x, "y": 2.6, "w": 1.5, "h": 2.9, "lamp": [DAY, 1.35, 14.0, 0.5]}))
	var south: Array = []
	for x: float in [2.05, -2.35]:
		south.append(pane.merged({"x": x, "y": 5.2, "w": 1.2, "h": 1.7, "lamp": [DAY, 0.8, 12.0, 0.4]}))
	var west: Array = []
	for x: float in [-9.6, -14.6]:
		west.append(pane.merged({"x": x, "y": 6.3, "w": 1.1, "h": 1.2, "lamp": [DAY, 0.8, 12.0, 0.4]}))
	var frame := {"head": "persian", "n": 12, "orders": [[0.24, -0.05, STONE], [0.09, 0.06, STONE]], "rev": STONE, "sill": STONE}
	var r := Rooms.dress(z, "seals.maps", {"floor": {"key": "cont.f"}, "bands": [[0.0, 0.16, "mb.#33393d", 0.02], [0.16, 99.0, LAND]],
		"door": {"o": frame}, "ceil": {"k": "flat", "key": LAND}}, {"win": {1: east, 2: south, 3: west},
		"more": {0: [{"x": 0.0, "w": 2.9, "h": 1.30, "head": "flat", "orders": [[0.15, -0.05, OAK]], "rev": STONE, "deep": 0.24, "fill": OAK, "fill_d": 0.16}]}})
	_valley(k)
	_under(z, k)
	_peopled(z, k)
	_water(z, k)
	_floor(z, k)
	_north(z, k, r)
	_along(z, k, r)
	_line(z, k)
	for i in 7:      # lanterns, low over it, so that the hills have shadows
		var w := 12.6 - 4.2 * i
		k.tube("fe", PackedVector3Array([Vector3(X, 8.0, w), Vector3(X, 2.88, w)]), 0.007, 5)
		k.put(Stores._lantern(k), Transform3D(Basis(Vector3.UP, 0.4 * i), Vector3(X, 2.85, w)))
		z.omni(Vector3(X, 2.60, w), TALLOW, 1.7, 7.5, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.4, "flick": 0.12, "spec": 0.3})
	var c := at(seat().x, 1.0, HERE)
	z.spot(c + Vector3(-1.6, 6.6, 0.8), c, Color(1.0, 0.94, 0.84), 2.0, 9.0, 6.0, {"gi": 0.3, "fog": 0.6, "edge": 0.7})
	z.probe(Vector3(X, 4.0, 9.8), Vector3(10.9, 8.4, 18.6), {"interior": true, "box": true, "off": Vector3(-1.6, -1.0, 0)})
	z.probe(Vector3(X, 4.0, -8.2), Vector3(10.9, 8.4, 18.4), {"interior": true, "box": true, "off": Vector3(-1.6, -1.0, 0)})
	z.thing({"id": "maps.table", "p": at(0.8, 1.1, 8.0), "kind": "look", "reach": 3.4})
	z.thing({"id": "maps.lines", "p": Vector3(5.0, 1.8, -13.5), "kind": "look", "reach": 3.4})
	z.thing({"id": "maps.blank", "p": Vector3(14.6, 2.0, 5.5), "kind": "look", "reach": 3.4})
	z.thing({"id": "maps.snow", "p": at(0.5, 1.6, 1.5), "kind": "look", "reach": 3.0})


static func _water(z: Node3D, k: Cd) -> void:
	var line := PackedVector2Array()
	var ys: Array = []
	for i in 206:
		var w := 0.06 + 0.12 * i
		line.append(v2(X - river(w), HEAD - w))
		ys.append(bed(w) - 0.006)
	Flow.ribbon(k, "wa.strand", line, 0.088, ys, {})
	k.flat("wa.brim", Cd.rect2(X - 1.13, HEAD - 27.86, X + 1.13, HEAD - 24.35), SEA, true)
	k.flat("wa.brim", Cd.rect2(X - 0.064, HEAD - 28.10, X + 0.064, HEAD - 27.86), SEA, true)
	# over its end into a basin, and away
	k.push(Transform3D(Basis.IDENTITY, Vector3(X, 0, HEAD - LONG)))
	k.bx("bron.d", -0.085, SEA - 0.052, -0.13, 0.085, SEA - 0.040, 0.20, 0.0)
	for s: float in [-1.0, 1.0]:
		k.bx("bron.d", 0.066 * s - 0.006, SEA - 0.045, -0.13, 0.066 * s + 0.006, SEA + 0.03, 0.16, 0.0)
	k.lathe_at("bron.d", v2(0.0, -0.36), PackedVector2Array([v2(0.0, 0.0), v2(0.34, 0.0), v2(0.36, 0.05), v2(0.45, 0.30), v2(0.47, 0.31), v2(0.47, 0.335), v2(0.43, 0.335), v2(0.34, 0.06), v2(0.0, 0.05)]), 40)
	k.lathe_at("wa.brim", v2(0.0, -0.36), PackedVector2Array([v2(0.415, 0.26), v2(0.0, 0.26)]), 40)
	k.sol_cyl(Vector3(0, 0, -0.36), 0.46, 0.33)
	k.pop()
	var f := Flow.new()
	for s: float in [-1.0, 1.0]:      # (two strands that run together as they fall. As one flat sheet it was a strip of paper)
		f.arc(Vector3(X + 0.028 * s, SEA, HEAD - LONG - 0.13), Vector3(-0.050 * s, 0, -0.35), 0.262, 0.027, 0.010, 8, 16, 0.30, 0.45)
	f.build(z, "TableFall", {"rate": 1.2, "flutter": 0.003, "far": 30.0})
	# and in at its beginning
	k.tube("bron.d", Cd.bend(PackedVector3Array([Vector3(X, 0.0, HEAD + 0.32), Vector3(X, 1.42, HEAD + 0.32), Vector3(X, 1.42, HEAD - 0.06), Vector3(X, 1.24, HEAD - 0.06)]), 0.10, 5), 0.026, 10, true)
	k.lathe_at("bron.d", v2(X, HEAD + 0.32), PackedVector2Array([v2(0.07, 0.0), v2(0.07, 0.02), v2(0.03, 0.04)]), 16)
	k.lathe_z("bron.d", Vector3(X, 0.96, HEAD + 0.34), 0.07, 0.02, 14)
	var g := Flow.new()
	g.arc(Vector3(X, 1.235, HEAD - 0.06), Vector3(0, -0.4, -0.05), bed(0.1), 0.013, 0.010, 6, 5)
	g.build(z, "TableSpring", {"rate": 1.4, "flutter": 0.001, "far": 20.0})
	z.thing({"id": "maps.sea", "p": Vector3(X, 0.95, HEAD - LONG + 0.8), "kind": "look", "reach": 3.0})


## a line for each day's walk; and a nail for each reign, where its last roller lay
static func _floor(z: Node3D, k: Cd) -> void:
	for i in 29:
		var w := HEAD - i
		var t := 0.012 if i % 7 == 0 else 0.004
		var long := 0.34 if i % 7 == 0 else 0.20
		k.flat("bron", Cd.rect2(X - 1.32 - long, w - t, X - 1.32, w + t), 0.004, true)
		k.flat("bron", Cd.rect2(X + 1.32, w - t, X + 1.32 + long, w + t), 0.004, true)
	for i in REIGNS:
		var w := HEAD + 0.10 + 0.092 * i + 0.010 * sin(i * 2.7) - (0.066 if i == REIGNS - 1 else 0.0)      # (the last of them stands close by the one before)
		k.lathe_at("bron", v2(X - 1.0, w), PackedVector2Array([v2(0.016, 0.0), v2(0.014, 0.005), v2(0.0, 0.008)]), 10)
	k.push(Transform3D(Basis(Vector3.UP, 0.10), Vector3(X - 0.905, 0.0, HEAD + 1.515)))      # and a slip, held by a nail of its own
	k.bx("page.a", -0.055, 0.002, -0.034, 0.055, 0.0032, 0.034, 0.0, "b")
	k.lathe_at("bron", v2(-0.047, 0.0), PackedVector2Array([v2(0.0050, 0.003), v2(0.0042, 0.0055), v2(0.0, 0.0065)]), 8)
	k.pop()
	z.thing({"id": "maps.nails", "p": Vector3(X - 1.0, 0.1, HEAD + 1.2), "kind": "read", "reach": 2.6})


## and the door it will want one day: iron over oak, as wide as the table and no higher
static func _north(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 0, func(_L: float) -> void:
		for s: float in [-1.0, 1.0]:
			for y: float in [0.24, 1.02]:
				k.bx("fe", 0.72 * s - 0.68, y - 0.03, -0.165, 0.72 * s + 0.68, y + 0.03, -0.148, 0.0)
				for i in 6:
					k.lathe_z("fe", Vector3(0.72 * s - 0.58 + 0.23 * i, y, -0.150), 0.016, 0.010, 8)
		k.bx("fe", -0.012, 0.0, -0.165, 0.012, 1.28, -0.152, 0.0)
		k.bx("fe", -0.40, 0.60, -0.165, 0.40, 0.67, -0.120, 0.008)
		k.sol_box(-1.6, 0.0, -0.4, 1.6, 1.6, 0.0))
	z.thing({"id": "maps.gate", "p": Vector3(X, 0.8, -16.8), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ what is kept along them
static func _mapchest(k: Cd, open: int) -> String:
	var nm := "mapchest_%d" % (open + 1)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var W := 1.41
	p.bx(STONE, -W, 0.0, 0.05, W, 0.09, 0.70, 0.0)
	p.bx(OAK, -W, 0.09, 0.0, W, 0.90, 0.76, 0.004)
	p.bx(OAK, -W, 0.90, -0.0, W, 0.945, 0.80, 0.008)
	for c in 2:
		for j in 6:
			var x0 := -W + 0.05 + (W - 0.02) * c
			var x1 := x0 + W - 0.09
			var y0 := 0.115 + 0.129 * j
			var out := 0.0
			if open == c * 6 + j:
				out = 0.46
				p.bx(OAK, x0 + 0.02, y0 + 0.008, 0.70, x1 - 0.02, y0 + 0.022, 0.76 + out, 0.0)
				for s: float in [x0 + 0.02, x1 - 0.034]:
					p.bx(OAK, s, y0 + 0.008, 0.70, s + 0.014, y0 + 0.108, 0.76 + out, 0.0)
				p.bx("pp.cm", x0 + 0.06, y0 + 0.022, 0.70, x1 - 0.08, y0 + 0.074, 0.76 + out - 0.04, 0.0)
				p.quad("cont.p", Vector3(x0 + 0.10, y0 + 0.080, 0.77 + out - 0.05), Vector3(x1 - 0.20, y0 + 0.077, 0.79 + out - 0.05), Vector3(x1 - 0.17, y0 + 0.077, 0.765), Vector3(x0 + 0.12, y0 + 0.080, 0.765), Vector3.UP)
			p.bx(OAK, x0, y0, 0.755 + out, x1, y0 + 0.119, 0.776 + out, 0.005)
			for s: float in [0.24, 0.76]:
				p.lathe_z("bron", Vector3(lerpf(x0, x1, s), y0 + 0.055, 0.776 + out), 0.013, 0.022, 10)
			p.bx("bron", (x0 + x1) * 0.5 - 0.062, y0 + 0.030, 0.776 + out, (x0 + x1) * 0.5 + 0.062, y0 + 0.088, 0.779 + out, 0.0)
			p.quad("pp.cm", Vector3((x0 + x1) * 0.5 - 0.054, y0 + 0.037, 0.7805 + out), Vector3((x0 + x1) * 0.5 + 0.054, y0 + 0.037, 0.7805 + out), Vector3((x0 + x1) * 0.5 + 0.054, y0 + 0.081, 0.7805 + out), Vector3((x0 + x1) * 0.5 - 0.054, y0 + 0.081, 0.7805 + out), Vector3.BACK)
			for e in 1 + (c * 6 + j) % 5:
				p.lathe_z("pt.#1f1914", Vector3((x0 + x1) * 0.5 - 0.036 + 0.018 * e, y0 + 0.059, 0.7808 + out), 0.0055, 0.0004, 8)
	return nm


static func _roll(k: Cd, j: int) -> String:
	var nm := "maproll_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	var l: float = [0.62, 0.86, 0.48][j]
	p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(l * 0.5, 0.036, 0)))
	p.lathe("pp.cm", PackedVector2Array([v2(0.018, 0.0), v2(0.035, 0.0), v2(0.034, l * 0.5), v2(0.035, l), v2(0.018, l)]), 14)
	p.lathe(["wo.#451a15", "wo.#2b3340", "wo.#57493a"][j], PackedVector2Array([v2(0.0352, l * 0.42), v2(0.0375, l * 0.44), v2(0.0375, l * 0.47), v2(0.0352, l * 0.49)]), 14)
	p.pop()
	return nm


static func _along(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 1, func(_L: float) -> void:
		for i in 12:
			k.put(_mapchest(k, [-1, 10, -1, -1, 0, -1, 8, -1, -1, 5, -1, -1][i]), Transform3D(Basis.IDENTITY, Vector3(-15.65 + 2.845 * i, 0.0, 0.17)))
		k.sol_box(-17.1, 0.0, 0.0, 17.1, 0.95, 0.97)
		var rng := RandomNumberGenerator.new()
		rng.seed = 56
		for i in 34:
			var x := -16.6 + 1.0 * i + rng.randf_range(-0.2, 0.2)
			match i % 6:
				0, 3:
					for e in 3:
						k.put(_roll(k, (i + e) % 3), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.2, 0.2)), Vector3(x, 0.945, 0.34 + 0.078 * e)))
					k.put(_roll(k, i % 2), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.2, 0.2)), Vector3(x, 1.007, 0.41)))
				1:
					k.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.12, 0.12)), Vector3(x, 0.947, 0.58)))
					k.quad("cont.p", Vector3(-0.46, 0.0, 0.28), Vector3(0.46, 0.0, 0.28), Vector3(0.46, 0.0, -0.28), Vector3(-0.46, 0.0, -0.28), Vector3.UP)
					for q: Vector2 in [v2(-0.42, 0.24), v2(0.40, -0.22), v2(0.41, 0.23)]:
						k.lathe_at("bron", q, PackedVector2Array([v2(0.026, 0.002), v2(0.026, 0.016), v2(0.010, 0.020), v2(0.010, 0.032), v2(0.0, 0.036)]), 12)
					k.pop()
				4:      # dividers
					k.tube("bron", PackedVector3Array([Vector3(x, 0.956, 0.62), Vector3(x + 0.05, 0.968, 0.44), Vector3(x + 0.12, 0.956, 0.61)]), [0.0025, 0.007, 0.0025], 6)
					k.put(Parts.jar(k, 0.16, "jar", "jar"), Transform3D(Basis.IDENTITY, Vector3(x + 0.34, 0.945, 0.40)))
				_:
					pass
		for q: Array in [[-13.0, 0.42], [-1.6, 0.42], [9.8, 0.42]]:
			k.put(Bath.stem(k, 0.50), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.945, q[1]))))
	for w: float in [-12.0, -0.6, 10.8]:
		z.omni(Vector3(14.35, 1.62, w), TALLOW, 0.9, 5.0, {"role": "eve", "by": 0.12, "gi": 0.8, "fog": 0.3, "flick": 0.4})
	Sets.on(z, r, 3, func(_L: float) -> void:
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.165)))
		for q: Array in [[-17.2, -10.4], [-10.3, -3.5], [-3.4, 3.7], [8.4, 17.2]]:
			Sets.rack(z, k, q[0], q[1], 1.10, ["scrolls", "scrolls", "books", "scrolls"], {"d": 0.40, "n": 2, "bay": 1.15, "wood": OAK})
		k.pop())
	Rooms.furnish(z, r, [["xanadu_court_armillary", 3.7, 15.9, 20.0], ["xanadu_common_stool", 3.3, -9.0, 10.0], ["xanadu_common_stool", 3.2, -3.1, 60.0], ["xanadu_common_stool", 3.3, 2.2, 0.0], ["xanadu_common_stool", 3.1, 8.6, 30.0], ["xanadu_court_astrolabe", -4.0, 16.0, 0.0], ["xanadu_common_ladder", -4.35, -14.2, 90.0]], PALE)
	# rods of horn, to point with
	for i in 3:
		var o := Vector3(X + 1.30 + 0.012 * i, 0.0, -0.4 + 0.16 * i)
		k.tube(DARK, PackedVector3Array([o + Vector3(0.24, 0.0, 0.03 * i), Vector3(X + 1.215, 1.55, o.z)]), 0.008, 6, true)
		k.tube(BONE, PackedVector3Array([Vector3(X + 1.215, 1.55, o.z), Vector3(X + 1.195, 1.66, o.z)]), [0.008, 0.004], 6, true)
	z.thing({"id": "maps.drawers", "p": Vector3(14.2, 0.8, -7.0), "kind": "take", "reach": 2.6})
	z.thing({"id": "maps.caves", "p": Vector3(13.8, 0.5, -4.6), "kind": "read", "reach": 2.6})
	z.thing({"id": "maps.rolls", "p": Vector3(5.0, 0.8, 7.0), "kind": "take", "reach": 2.6})


# ------------------------------------------------------------------ the line
## the thread the surveyors took down with them into the caves. It has been running out since the ninth Sultan; when a reel is empty the next is tied on.
## Three pulls mean: is all well? Three come back
static func _line(z: Node3D, k: Cd) -> void:
	var c := Vector3(X, 0.80, 17.35)      # the reel's axle, along x
	var R := 0.40
	var hole := Vector3(X, 0.0, 16.30)
	for s: float in [-1.0, 1.0]:
		for e: float in [-1.0, 1.0]:
			k.tube(OAK, PackedVector3Array([Vector3(X + 0.62 * s, 0.0, c.z + 0.42 * e), c + Vector3(0.62 * s, 0.06, 0.02 * e)]), 0.045, 7, true)
		k.bx(OAK, X + 0.62 * s - 0.05, 0.18, c.z - 0.36, X + 0.62 * s + 0.05, 0.27, c.z + 0.36, 0.01)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * s), c + Vector3(0.62 * s, 0, 0)))
		k.lathe_z("bron", Vector3(0, 0, 0.03), 0.07, 0.03, 18)
		k.pop()
		# the post the line goes over
		k.tube(OAK, PackedVector3Array([Vector3(X + 0.10 * s, 0.0, hole.z + 0.02), Vector3(X + 0.10 * s, 1.36, hole.z + 0.02)]), 0.030, 7, true)
	k.bx(OAK, X - 0.68, 0.10, c.z - 0.05, X + 0.68, 0.17, c.z + 0.05, 0.008)
	k.sol_box(X - 0.70, 0.0, c.z - 0.62, X + 0.70, 1.42, c.z + 0.62)
	k.sol_box(X - 0.16, 0.0, hole.z - 0.16, X + 0.16, 1.4, hole.z + 0.10)
	k.lathe_at("bron", v2(hole.x, hole.z - 0.05), PackedVector2Array([v2(0.085, 0.0), v2(0.080, 0.022), v2(0.055, 0.030), v2(0.036, 0.022), v2(0.034, -0.02)]), 28)
	k.flat("pt.#050404", Cd.ring(16, 0.040, v2(hole.x, hole.z - 0.05)), 0.0045, true)
	# from the reel to the wheel on the post
	var top := Vector3(X, 1.33, hole.z + 0.02)
	k.tube("wo.#5a1a17", PackedVector3Array([c + Vector3(0.05, R * 0.93, -R * 0.42), top + Vector3(0, 0.062, 0.02)]), 0.011, 6)
	k.lathe_at("wo.#5a1a17", v2(hole.x, hole.z - 0.05), PackedVector2Array([v2(0.011, 0.0), v2(0.011, 1.34)]), 7)
	var reel := Cd.new()
	reel.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO))      # (its axle along y while it is turned)
	for s: float in [-1.0, 1.0]:
		reel.lathe(OAK, PackedVector2Array([v2(0.61, 0.46 * s - 0.028), v2(0.62, 0.46 * s - 0.02), v2(0.62, 0.46 * s + 0.02), v2(0.61, 0.46 * s + 0.028), v2(0.05, 0.46 * s + 0.028)]), 40)
		reel.lathe(OAK, PackedVector2Array([v2(0.05, 0.46 * s - 0.028), v2(0.61, 0.46 * s - 0.028)]), 40)
		reel.lathe("iron", PackedVector2Array([v2(0.622, 0.46 * s - 0.012), v2(0.628, 0.46 * s), v2(0.622, 0.46 * s + 0.012)]), 40)
		for i in 4:
			var a := TAU * i / 4.0
			reel.ball("fe", Vector3(cos(a) * 0.52, 0.46 * s + 0.030 * s, sin(a) * 0.52), 0.032, 8)
	var wound := PackedVector2Array()
	for i in 34:
		var y := -0.43 + 0.0255 * i
		wound.append(v2(R - 0.004, y))
		wound.append(v2(R + 0.009, y + 0.007))
		wound.append(v2(R + 0.009, y + 0.018))
	reel.lathe("wo.#5a1a17", wound, 32)
	reel.lathe("iron", PackedVector2Array([v2(0.026, -0.64), v2(0.026, 0.64)]), 12)
	reel.pop()
	reel.tube("iron", PackedVector3Array([Vector3(0.66, 0, 0), Vector3(0.70, 0, 0), Vector3(0.70, 0.24, 0), Vector3(0.84, 0.24, 0)]), 0.016, 7, true)
	reel.tube(OAK, PackedVector3Array([Vector3(0.74, 0.24, 0), Vector3(0.86, 0.24, 0)]), 0.024, 8, true)
	var m: Node3D = z.mover("Reel", reel, Transform3D(Basis.IDENTITY, c))
	var pulley := Cd.new()
	pulley.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO))
	pulley.lathe("bron", PackedVector2Array([v2(0.0, -0.022), v2(0.066, -0.022), v2(0.070, -0.016), v2(0.052, -0.004), v2(0.052, 0.004), v2(0.070, 0.016), v2(0.066, 0.022), v2(0.0, 0.022)]), 24)
	pulley.lathe("iron", PackedVector2Array([v2(0.010, -0.11), v2(0.010, 0.11)]), 8)
	for i in 5:
		var a := TAU * i / 5.0
		for s: float in [-1.0, 1.0]:
			pulley.ball("iron", Vector3(cos(a) * 0.045, 0.022 * s, sin(a) * 0.045), 0.007, 6)
	pulley.pop()
	var q: Node3D = z.mover("Pulley", pulley, Transform3D(Basis.IDENTITY, top))
	var knots := Cd.new()
	for i in 4:
		knots.ball("wo.#5a1a17", Vector3(0, -0.30 * i, 0), 0.021, 8, 1.2)
		knots.quad("mu.#a59a84", Vector3(0, -0.30 * i - 0.012, 0), Vector3(0.055, -0.30 * i - 0.035, 0.010), Vector3(0.060, -0.30 * i - 0.010, 0.010), Vector3(0, -0.30 * i + 0.012, 0), Vector3.BACK)
	var e2: Node3D = z.mover("Knots", knots, Transform3D(Basis.IDENTITY, Vector3(hole.x, 1.28, hole.z - 0.05)))
	var st := {"run": 0.0, "t": 0.0, "pull": -1.0}
	z.set_meta("line", st)
	z.tick(func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		var v := 0.030 * smoothstep(-0.35, -0.10, sin(t * 0.11) + 0.4 * sin(t * 0.043))      # (they stop now and then, and go on)
		if z.host != null:
			var h: float = z.host.sim_hour
			if h < 5.0 or h > 22.0:
				v = 0.0
		if float(st["pull"]) >= 0.0:
			var p: float = float(st["pull"]) + dt
			st["pull"] = p if p < 14.0 else -1.0
			v = 0.0
			for i in 3:
				if p > 0.4 * i and p < 0.4 * i + 0.18:
					v = -0.30      # ours
				if p > 9.0 + 0.9 * i and p < 9.0 + 0.9 * i + 0.22:
					v = 0.42       # theirs
		st["run"] = float(st["run"]) + v * dt
		var run: float = st["run"]
		m.rotation.x = -run / R
		q.rotation.x = -run / 0.055
		e2.position.y = 1.28 - 0.03 - fposmod(run, 0.30))
	z.use(Vector3(X, 1.15, hole.z - 0.1), "Give the line three pulls", func() -> bool:
		if float(st["pull"]) < 0.0:
			st["pull"] = 0.0
		return true, {"reach": 2.6, "sub": "and wait"})
	z.thing({"id": "maps.line", "p": Vector3(X, 1.1, hole.z), "kind": "use", "reach": 2.8, "act": "Give the line three pulls"})
