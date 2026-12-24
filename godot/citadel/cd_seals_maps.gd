extends RefCounted
## THE PROVINCE TABLES (2026-12-24), the Chancellery's long room. The room is the valley: its walls are the mountains on either side, cut out of board and
## standing before each other; at the south end the snow, at the north end the sea with the noon sun over it, where the noon sun is. Down the middle of it goes
## the valley once more, carved in one length of cedar with real water in it, on fifty-six legs, on its way to the sea. On that stands the citadel, in it the
## house of seals, in that the table: there is a glass to see it by. Behind the mountains the line goes down that the surveyors took into the caves.
## Axes: the zone's own (117, -0.3, 121): x east, z south. The table's own: x across it (west is +), z down the river, 0 at the snow, 28 at the sea.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const WARM := Color(1.0, 0.76, 0.48)
const DAY := Color(1.0, 0.97, 0.90)
const X := 9.7
const HEAD := 14.5                        # where the table's snow ends, in the south
const LONG := 28.0
const HALF := 1.2
const BELLY := 0.64
const SEA := 0.925
const HERE := 19.5                        # how far down the river the citadel stands: over against the door
const TALL := [1.15, 2.0, 3.0, 4.1, 5.2]  # the ranges on the walls, the nearest first
const SWING := [0.7, 0.9, 1.1, 1.3, 1.6]
const OFF := [0.150, 0.120, 0.090, 0.060, 0.030]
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
	var b := p.buf("relief")
	var n := 400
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
		# the bark
		for s: float in [-1.0, 1.0]:
			var y := land(HALF * s, z).x
			var f := 0.020 * noise().get_noise_2d(z * 2.3, s * 5.0)
			var row := PackedVector3Array([Vector3(HALF * s, y, z), Vector3((1.232 + f) * s, y - 0.018, z), Vector3((1.262 + f) * s, y - 0.09, z), Vector3((1.250 + f) * s, minf(0.86, y - 0.12), z), Vector3((1.18 + f) * s, 0.74, z), Vector3(1.03 * s, 0.665, z), Vector3(0.88 * s, BELLY, z)])
			(left if s < 0.0 else right).append(row)
	p.sheet("bark.r", left, false, 1.0)
	p.sheet("bark.r", right, false, -1.0)
	p.flat("plank", Cd.rect2(-0.90, 0.0, 0.90, LONG), BELLY, false)
	# its two ends, where one may count
	for e: float in [0.0, LONG]:
		var out := PackedVector2Array([v2(-0.88, BELLY), v2(-1.03, 0.665), v2(-1.18, 0.74), v2(-1.25, 0.86), v2(-1.262, land(-HALF, e).x - 0.09)])
		for i in 49:
			var x := -HALF + 2.0 * HALF * i / 48.0
			out.append(v2(x, land(x, e).x))
		out.append_array(PackedVector2Array([v2(1.262, land(HALF, e).x - 0.09), v2(1.25, 0.86), v2(1.18, 0.74), v2(1.03, 0.665), v2(0.88, BELLY)]))
		p.plate("endg", out, e, {"back": e < 1.0, "pic": true, "box": Rect2(-2.55, -3.90, 5.1, 5.1)})
	k.put("valley", Transform3D(Basis(Vector3.UP, PI), Vector3(X, 0, HEAD)))
	k.sol_box(X - 1.27, 0.0, HEAD - LONG, X + 1.27, 1.12, HEAD)


# ------------------------------------------------------------------ what it goes on
## seven moments of one stride: carved, painted, and in a hurry
static func _leg(k: Cd, j: int) -> String:
	var nm := "tableleg_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var t := j / 7.0
	var foot := Vector3.ZERO
	var tip := 0.0
	if t < 0.6:
		var u := t / 0.6
		foot = Vector3(0, 0, 0.21 - 0.42 * u)
		tip = lerpf(-0.32, 0.0, minf(u * 3.0, 1.0)) + 0.62 * smoothstep(0.55, 1.0, u)
	else:
		var u := (t - 0.6) / 0.4
		foot = Vector3(0, 0.14 * sin(PI * u), -0.21 + 0.42 * u)
		tip = lerpf(0.80, -0.32, u)
	var ankle := foot + Vector3(0, 0.094 + 0.12 * maxf(0.0, sin(tip)) * (1.0 if t < 0.6 else 0.4) + 0.02 * maxf(0.0, -sin(tip)), -0.03)
	var hip := Vector3(0, BELLY + 0.03, 0)
	var d := ankle - hip
	var l := d.length()
	var knee := hip + d * 0.5 + Vector3(0, d.z, -d.y) / l * sqrt(maxf(0.0, 0.337 * 0.337 - l * l * 0.25))
	p.tube("lq.sf", PackedVector3Array([hip, hip.lerp(knee, 0.40), hip.lerp(knee, 0.85), knee.lerp(ankle, 0.22), knee.lerp(ankle, 0.55), knee.lerp(ankle, 0.76)]), [0.100, 0.128, 0.120, 0.116, 0.100, 0.052], 16, true)
	for e in 5:      # the folds
		var a := TAU * (e + 0.3) / 5.0
		var o := Vector3(cos(a), 0, sin(a))
		p.tube("lq.#a8650e", PackedVector3Array([hip.lerp(knee, 0.30) + o * 0.119, hip.lerp(knee, 0.85) + o * 0.119, knee.lerp(ankle, 0.55) + o * 0.099, knee.lerp(ankle, 0.74) + o * 0.056]), 0.0045, 4)
	var c := knee.lerp(ankle, 0.76)
	var way := (ankle - knee).normalized()
	p.tube("gilt", PackedVector3Array([c - way * 0.014, c + way * 0.022]), 0.056, 14, true)
	p.tube("lq.#a5683c", PackedVector3Array([c, ankle + Vector3(0, -0.02, 0)]), [0.036, 0.040], 10, true)
	p.push(Transform3D(Basis(Vector3.RIGHT, tip), ankle))
	p.tube("lq.cr", PackedVector3Array([Vector3(0, -0.048, -0.066), Vector3(0, -0.050, -0.035), Vector3(0, -0.052, 0.03), Vector3(0, -0.056, 0.095), Vector3(0, -0.058, 0.140), Vector3(0, -0.030, 0.186), Vector3(0, 0.014, 0.188), Vector3(0, 0.026, 0.164)]), [0.018, 0.038, 0.044, 0.041, 0.030, 0.014, 0.007, 0.004], 12, true)
	p.ball("gilt", Vector3(0, 0.026, 0.158), 0.013, 8)
	p.pop()
	return nm


# ------------------------------------------------------------------ what stands on it
static func _small(k: Cd) -> void:
	var a := k.piece("tinyfir", 14.0)
	a.lathe("lq.#1d5a34", PackedVector2Array([v2(0.0125, 0.006), v2(0.0070, 0.022), v2(0.0098, 0.021), v2(0.0048, 0.036), v2(0.0068, 0.035), v2(0.0, 0.052)]), 6)
	a.lathe("maho", PackedVector2Array([v2(0.0022, -0.004), v2(0.0022, 0.008)]), 4)
	var b := k.piece("tinyround", 14.0)
	b.ball("lq.#7f9a2c", Vector3(0, 0.020, 0), 0.0105, 6, 0.85)
	b.lathe("maho", PackedVector2Array([v2(0.0018, -0.004), v2(0.0018, 0.014)]), 4)
	var c := k.piece("tinyflame", 14.0)
	c.ball("lq.#c4521c", Vector3(0, 0.024, 0), 0.0095, 6, 1.4)
	c.lathe("maho", PackedVector2Array([v2(0.0018, -0.004), v2(0.0018, 0.014)]), 4)
	for j in 3:
		var h := k.piece("tinyhouse_%d" % j, 14.0)
		var w: float = [0.012, 0.009, 0.007][j]
		var y: float = [0.014, 0.020, 0.010][j]
		h.taper("pt.wh", Cd.rect2(-w, -0.008, w, 0.008), -0.006, Cd.rect2(-w * 0.92, -0.0073, w * 0.92, 0.0073), y, {"bot": false})
		h.taper("pt.ma", Cd.rect2(-w * 0.97, -0.0077, w * 0.97, 0.0077), y, Cd.rect2(-w * 0.97, -0.0077, w * 0.97, 0.0077), y + 0.003, {"bot": false})
		for s: float in [-1.0, 1.0]:
			h.quad("pt.bk", Vector3(-w * 0.4 - 0.0018, 0.004, 0.0084 * s), Vector3(-w * 0.4 + 0.0018, 0.004, 0.0084 * s), Vector3(-w * 0.4 + 0.0015, 0.009, 0.0082 * s), Vector3(-w * 0.4 - 0.0015, 0.009, 0.0082 * s), Vector3(0, 0, s))
			h.quad("pt.bk", Vector3(w * 0.4 - 0.0018, 0.004, 0.0084 * s), Vector3(w * 0.4 + 0.0018, 0.004, 0.0084 * s), Vector3(w * 0.4 + 0.0015, 0.009, 0.0082 * s), Vector3(w * 0.4 - 0.0015, 0.009, 0.0082 * s), Vector3(0, 0, s))
	var g := k.piece("tinypin", 20.0)
	g.tube("gilt", PackedVector3Array([Vector3(0, -0.01, 0), Vector3(0, 0.135, 0)]), 0.0014, 5)
	g.ball("lq.cr", Vector3(0, 0.140, 0), 0.0075, 10)
	var e := k.piece("tinyboat", 16.0)
	e.tube("maho", PackedVector3Array([Vector3(0, 0.020, -0.060), Vector3(0, 0.007, -0.040), Vector3(0, 0.003, 0), Vector3(0, 0.008, 0.040), Vector3(0, 0.024, 0.062)]), [0.002, 0.011, 0.015, 0.011, 0.002], 8, true)
	e.tube("maho", PackedVector3Array([Vector3(0, 0.0, 0.006), Vector3(0, 0.085, 0.006)]), 0.0013, 4)
	for s: float in [-1.0, 1.0]:
		var q: Array = [Vector3(0.0, 0.022, -0.030), Vector3(0.010, 0.026, 0.040), Vector3(0.012, 0.060, 0.030), Vector3(0, 0.092, 0.004)]
		e.quad("lq.wh", q[0], q[1], q[2], q[3], Vector3(s, 0, 0))


static func _stand_on(k: Cd, nm: String, x: float, z: float, turn: float, s := 1.0) -> void:
	k.put(nm, Transform3D(Basis(Vector3.UP, turn).scaled(Vector3(s, s, s)), at(x, land(x, z).x, z)))


static func _peopled(z: Node3D, k: Cd) -> void:
	_small(k)
	var rng := RandomNumberGenerator.new()
	rng.seed = 18
	var here := seat()
	for i in 1500:
		var x := rng.randf_range(-1.16, 1.16)
		var w := rng.randf_range(0.8, 24.8)
		var l := land(x, w)
		var turn := rng.randf() * TAU
		var s := rng.randf_range(0.8, 1.5)
		var high := 0.55 - 0.018 * w
		if l.y < 0.040 or l.y > high or v2(x, w).distance_to(here) < 0.52:
			continue
		if noise().get_noise_2d(x * 2.6 + 30.0, w * 1.6) < -0.05:
			continue
		var kind := "tinyfir" if l.y > 0.13 or i % 5 < 2 else ("tinyflame" if i % 7 == 0 else "tinyround")
		_stand_on(k, kind, x, w, turn, s)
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
	for i in 150:      # the city round the wall
		var a := i * 2.399
		var d := 0.335 + 0.0205 * sqrt(float(i)) * 1.15
		var o := here + v2(cos(a) * d, sin(a) * d * 1.15)
		if absf(o.x - river(o.y)) > 0.070 and absf(o.x) < 1.14:
			_stand_on(k, "tinyhouse_%d" % (i % 3), o.x, o.y, a + 0.3 * sin(i * 3.1), 0.9)
	for q: Array in [[0.62, 25.95, 0.5], [-0.35, 26.35, 2.2], [0.05, 26.85, 1.1], [-0.75, 25.95, 0.2], [0.72, 27.1, 2.8]]:
		k.put("tinyboat", Transform3D(Basis(Vector3.UP, q[2]), at(q[0], SEA, q[1])))
	# whatever lives further out
	for i in 5:
		var c := at(-0.62 + 0.085 * i, SEA - 0.012, 27.45 + 0.02 * sin(i * 2.0))
		k.tube("lq.gr", PackedVector3Array([c + Vector3(0.030, -0.01, 0), c + Vector3(0.022, 0.026, 0), c + Vector3(0, 0.040 - 0.004 * i, 0), c + Vector3(-0.022, 0.026, 0), c + Vector3(-0.030, -0.01, 0)]), 0.0105 - 0.0014 * i, 7)
	_citadel(z, k)


## the citadel, as large as a tray
static func _citadel(z: Node3D, k: Cd) -> void:
	var here := seat()
	var y := land(here.x, here.y).x
	var s := 0.46 / 416.0
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(s, s, s)), at(here.x, y, here.y) + Vector3(0, 0, -122.0 * s)))      # (in here: the citadel's own metres, X and Z)
	var wall := Cd.rect2(-208, 0, 208, 244)
	k.taper("lq.#9c2a1c", wall, -14.0, Cd.inset(wall, 1.0), 16.0, {"bot": false, "topkey": "lq.#2f7a3c"})
	k.taper("lq.cr", Cd.inset(wall, -3.0), 0.0, Cd.inset(wall, -2.0), 22.0, {"bot": false, "top": false})
	k.taper("lq.cr", Cd.inset(wall, 7.0), 15.0, Cd.inset(wall, 7.0), 22.0, {"bot": false, "top": false, "in": true})
	k.band("lq.wh", Cd.inset(wall, -2.0), Cd.inset(wall, 7.0), 22.0, true)
	for i in 7:      # the towers
		for q: Vector2 in [v2(-208.0 + 69.3 * i, 0.0), v2(-208.0 + 69.3 * i, 244.0), v2(-208.0, 40.7 * i), v2(208.0, 40.7 * i)]:
			k.lathe_at("lq.go" if (i % 2) else "lq.cr", q, PackedVector2Array([v2(12, -10), v2(10, 34), v2(12, 35), v2(0, 48)]), 8)
	k.bx("lq.cr", -26, 0, -16, 26, 40, 12, 0.0)
	k.lathe_at("gilt", v2(0, -2), PackedVector2Array([v2(18, 40), v2(17, 50), v2(10, 60), v2(0, 72)]), 12)
	# the court, the palace, the Dome in Air
	k.flat("lq.wh", Cd.rect2(-46, 16, 46, 98), 16.6, true)
	k.lathe_at("lq.tq", v2(0, 60), PackedVector2Array([v2(24, 17.5), v2(0, 17.5)]), 24)
	k.bx("lq.wh", -60, 10, 104, 60, 36, 216, 0.0)
	k.bx("lq.cr", -58, 36, 106, 58, 41, 214, 0.0)
	k.lathe_at("gilt", v2(0, 120), PackedVector2Array([v2(16, 36), v2(16, 58), v2(20, 66), v2(17, 78), v2(8, 90), v2(0, 104)]), 14)
	k.lathe_at("lq.wh", v2(0, 193), PackedVector2Array([v2(24, 36), v2(23, 52), v2(16, 66), v2(0, 76)]), 14)
	# the Pleasure Dome, black and white
	k.lathe_at("lq.wh", v2(-126, 70), PackedVector2Array([v2(26, 14), v2(26, 34), v2(23, 48), v2(14, 60), v2(0, 68)]), 18)
	k.lathe_at("lq.bk", v2(-101, 45), PackedVector2Array([v2(12, 14), v2(12, 30), v2(9, 38), v2(0, 44)]), 14)
	# the temple, the bath, the yard, the Vizier, the street
	k.lathe_at("gilt", v2(-112, 204), PackedVector2Array([v2(18, 14), v2(16, 34), v2(9, 46), v2(0, 62)]), 12)
	for q: Array in [[142, 112, 202, 128, "lq.wh"], [73, 33, 117, 58, "lq.go"], [100, 160, 137, 230, "lq.gy"], [101, 103, 133, 141, "lq.wh"], [-205, 26, -160, 103, "lq.ma"], [-205, 115, -160, 164, "lq.wh"]]:
		k.bx(str(q[4]), q[0], 12, q[1], q[2], 29, q[3], 0.0)
	for q: Array in [[-150, 108, -66, 163, "lq.vi"], [140, 12, 196, 70, "lq.tq"], [150, 140, 200, 236, "lq.#b98a4a"], [66, 100, 98, 232, "lq.cr"]]:
		k.flat(str(q[4]), Cd.rect2(q[0], q[1], q[2], q[3]), 16.8, true)
	k.pop()
	z.thing({"id": "maps.citadel", "p": at(here.x, y + 0.1, here.y), "kind": "look", "reach": 2.8})
	_glass(z, k, at(here.x, y + 0.40, here.y))


## and a glass to see it by; what one sees in it is the house one is in, without its roof
static func _glass(z: Node3D, k: Cd, c: Vector3) -> void:
	var n := Vector3(-0.42, 0.90, 0.0).normalized()
	var fr := Transform3D(Basis(Vector3(0, 0, 1), n.cross(Vector3(0, 0, 1)), n), c)
	k.push(fr)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))      # (y now looks out of the glass)
	k.lathe("brass", PackedVector2Array([v2(0.0, -0.022), v2(0.196, -0.022), v2(0.212, -0.012), v2(0.214, 0.008), v2(0.202, 0.020), v2(0.190, 0.016), v2(0.186, 0.0)]), 56)
	k.lathe("glass", PackedVector2Array([v2(0.188, 0.012), v2(0.176, 0.040), v2(0.138, 0.066), v2(0.080, 0.082), v2(0.0, 0.088)]), 40)
	k.lathe("lq.#7fa04a", PackedVector2Array([v2(0.188, 0.0), v2(0.0, 0.0)]), 40)
	k.pop()
	var s := 0.0074
	var m := func(x: float, w: float) -> Vector2: return v2((w - 1.0) * s, x * s)      # (from the zone's axes)
	var room := func(key: String, x0: float, w0: float, x1: float, w1: float, y: float) -> void:
		var a: Vector2 = m.call(x0, w0)
		var b: Vector2 = m.call(x1, w1)
		k.plate(key, Cd.rect2(a.x, a.y, b.x, b.y), y, {})
	room.call("pt.wh", -15.4, -17.4, 15.4, 19.4, 0.0012)
	room.call("lq.cr", -8.0, -16.8, -4.4, 5.8, 0.0022)
	room.call("lq.cr", -14.8, -6.6, 3.0, -3.4, 0.0022)
	room.call("lq.gy", -15.0, 7.4, 3.0, 19.0, 0.0022)
	room.call("cu.sl", 4.4, -17.0, 15.0, 19.0, 0.0022)
	var wax := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		var r := 3.0 + 0.9 * sin(a * 3.0 + 1.0)
		wax.append(m.call(-4.5 + cos(a) * r * 1.5, 13.0 + sin(a) * r))
	wax.reverse()
	k.plate("lq.cr", wax, 0.0034, {})
	for q: Array in [[-15.4, -17.4, -15.0, 19.4], [15.0, -17.4, 15.4, 19.4], [-15.0, -17.4, -7.0, -17.0], [-5.0, -17.4, 15.0, -17.0], [-15.0, 19.0, 15.0, 19.4], [3.0, -17.0, 4.4, -6.0], [3.0, -4.0, 4.4, 19.0], [-15.0, 6.0, -6.6, 7.4], [-5.4, 6.0, 3.0, 7.4]]:
		var a: Vector2 = m.call(q[0], q[1])
		var b: Vector2 = m.call(q[2], q[3])
		k.bx("lq.wh", a.x, a.y, 0.0, b.x, b.y, 0.0235, 0.0)
	var t0: Vector2 = m.call(8.5, -13.5)
	var t1: Vector2 = m.call(10.9, 14.5)
	k.bx("lq.#8a4a26", t0.x, t0.y, 0.0, t1.x, t1.y, 0.0085, 0.0015)
	var line := PackedVector3Array()
	for i in 24:
		var w := LONG * i / 23.0
		var q: Vector2 = m.call(X - river(w), HEAD - w)
		line.append(Vector3(q.x, q.y, 0.0088))
	k.tube("lq.tq", line, 0.0007, 4)
	var g: Vector2 = m.call(X - seat().x, HEAD - HERE)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(g.x, g.y, 0.0085)))
	k.lathe("lq.cr", PackedVector2Array([v2(0.0024, 0.0), v2(0.0022, 0.0012), v2(0.0, 0.0012)]), 8)
	k.lathe("brass", PackedVector2Array([v2(0.0022, 0.0040), v2(0.0028, 0.0044), v2(0.0022, 0.0048), v2(0.0, 0.0050)]), 10)
	k.pop()
	# somebody bends over it with a glass
	var h: Vector2 = m.call(X - 1.9, -5.0)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.RIGHT, -0.30), Vector3(h.x, h.y, 0.002)))
	k.lathe("lq.bl", PackedVector2Array([v2(0.0042, 0.0), v2(0.0034, 0.006), v2(0.0026, 0.0115), v2(0.0, 0.0125)]), 10)
	k.ball("lq.#a5683c", Vector3(0, 0.0142, 0), 0.0020, 8)
	k.ball("lq.wh", Vector3(0, 0.0156, 0), 0.0021, 8, 0.6)
	k.pop()
	k.pop()
	# the arm it is on
	var q := fr * Vector3(0.0, -0.212, 0.0)
	var foot := Vector3(X - 1.245, 0.86, -5.0)
	k.tube("brass", PackedVector3Array([foot, foot + Vector3(-0.06, 0.10, 0), foot + Vector3(-0.09, 0.26, 0), foot + Vector3(-0.03, 0.44, 0), q + Vector3(-0.10, 0.0, 0), q]), [0.020, 0.018, 0.016, 0.014, 0.012, 0.012], 10, true)
	k.ball("brass", foot + Vector3(-0.09, 0.26, 0), 0.027, 12)
	k.ball("brass", q, 0.020, 12)
	k.bx("brass", foot.x - 0.035, 0.80, -5.05, foot.x + 0.02, 0.92, -4.95, 0.006)
	z.thing({"id": "maps.glass", "p": c + Vector3(0, 0.05, 0), "kind": "look", "reach": 2.6})


# ------------------------------------------------------------------ the room
static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"head": "trap", "orders": [[0.10, -0.19, "maho"], [0.03, 0.02, "gilt"]], "rev": "pt.wh", "deep": 0.6, "open": true, "sill": "maho"}
	var east: Array = []
	var holes_e: Array = []
	for x: float in [-14.175, -8.575, -2.975, 2.625, 8.225, 13.825]:
		east.append(pane.merged({"x": x, "y": 2.6, "w": 1.5, "h": 2.9, "lamp": [DAY, 1.55, 14.0, 0.5]}))
		holes_e.append(Cd.moved(Cd.outline("trap", 1.66, 3.0, 2), v2(x, 2.54)))
	var south: Array = []
	var holes_s: Array = []
	for x: float in [2.05, -2.35]:
		south.append(pane.merged({"x": x, "y": 5.2, "w": 1.2, "h": 1.7, "lamp": [DAY, 1.2, 12.0, 0.4]}))
		holes_s.append(Cd.moved(Cd.outline("trap", 1.36, 1.8, 2), v2(x, 5.14)))
	var west: Array = []
	var holes_w: Array = [Cd.moved(Cd.outline("persian", 2.56, 3.28, 12), v2(6.0, 0.0))]
	for x: float in [-9.6, -14.6]:
		west.append(pane.merged({"x": x, "y": 6.3, "w": 1.1, "h": 1.2, "lamp": [DAY, 1.2, 12.0, 0.4]}))
		holes_w.append(Cd.moved(Cd.outline("trap", 1.26, 1.3, 2), v2(x, 6.24)))
	var frame := {"head": "persian", "n": 12, "orders": [[0.09, -0.20, "gilt"], [0.26, 0.05, "lq.cr"], [0.06, 0.06, "gilt"]], "rev": "pt.wh", "sill": "cu.sl"}
	var r := Rooms.dress(z, "seals.maps", {"floor": {"key": "cu.sl", "border": [[0.40, "cu.bk"], [0.03, "brass"]]}, "bands": [[0.0, 99.0, "pi.sky"]],
		"door": {"o": frame}, "ceil": {"k": "flat", "key": "pi.sky"}}, {"win": {1: east, 2: south, 3: west},
		"more": {0: [{"x": 0.0, "w": 2.9, "h": 1.30, "head": "flat", "orders": [[0.15, -0.05, "maho"], [0.03, 0.02, "gilt"]], "rev": "cu.sl", "deep": 0.24, "fill": "plank", "fill_d": 0.16}]}})
	_valley(k)
	for i in 28:
		for s: float in [-1.0, 1.0]:
			k.put(_leg(k, (i * 2 + (0 if s > 0.0 else 3)) % 7), Transform3D(Basis(Vector3.UP, PI), at(0.66 * s, 0.0, 0.5 + i)))
	_peopled(z, k)
	_water(z, k)
	_floor(z, k)
	_ranges(z, k, r, 1, holes_e, func(s: float) -> float: return s + 18.0, 0.86, 11.0)
	_ranges(z, k, r, 3, holes_w, func(s: float) -> float: return 18.0 - s, 1.02, 47.0)
	_ranges(z, k, r, 2, holes_s, func(s: float) -> float: return 35.0 + 0.2 * absf(s), 0.0, 83.0)
	_north(z, k, r)
	_along(z, k, r)
	_line(z, k)
	for i in 6:
		var w := 11.6 - 4.6 * i
		k.put(Parts.glass_lamp(k, 4.35, 1.55, "g.amber", "brass"), Transform3D(Basis.IDENTITY, Vector3(X + (0.25 if i % 2 else -0.25), 7.98, w)))
		z.omni(Vector3(X + (0.25 if i % 2 else -0.25), 3.25, w), WARM, 1.5, 8.0, {"role": "eve", "by": 0.45, "gi": 1.0, "fog": 0.4, "flick": 0.3})
	var c := at(seat().x, 1.0, HERE)
	z.spot(c + Vector3(-1.6, 6.6, 0.8), c, Color(1.0, 0.90, 0.74), 2.2, 9.0, 7.0, {"gi": 0.3, "fog": 0.4, "edge": 0.7})
	z.probe(Vector3(X, 4.0, 9.8), Vector3(10.9, 8.4, 18.6), {"interior": true, "box": true, "off": Vector3(-1.6, -1.0, 0)})
	z.probe(Vector3(X, 4.0, -8.2), Vector3(10.9, 8.4, 18.4), {"interior": true, "box": true, "off": Vector3(-1.6, -1.0, 0)})
	z.thing({"id": "maps.table", "p": at(0.8, 1.1, 8.0), "kind": "look", "reach": 3.4})
	z.thing({"id": "maps.legs", "p": at(0.7, 0.35, 12.0), "kind": "look", "reach": 3.0})
	z.thing({"id": "maps.snow", "p": at(0.5, 1.6, 1.5), "kind": "look", "reach": 3.0})


static func _water(z: Node3D, k: Cd) -> void:
	var line := PackedVector2Array()
	var ys: Array = []
	for i in 206:
		var w := 0.06 + 0.12 * i
		line.append(v2(X - river(w), HEAD - w))
		ys.append(bed(w) - 0.006)
	Flow.ribbon(k, "wa.alph", line, 0.088, ys, {})
	k.flat("wa.bay", Cd.rect2(X - 1.13, HEAD - 27.86, X + 1.13, HEAD - 24.35), SEA, true)
	k.flat("wa.bay", Cd.rect2(X - 0.064, HEAD - 28.10, X + 0.064, HEAD - 27.86), SEA, true)
	# over its end into a basin, and away
	k.push(Transform3D(Basis.IDENTITY, Vector3(X, 0, HEAD - LONG)))
	k.bx("copp", -0.085, SEA - 0.052, -0.13, 0.085, SEA - 0.040, 0.20, 0.0)
	for s: float in [-1.0, 1.0]:
		k.bx("copp", 0.066 * s - 0.006, SEA - 0.045, -0.13, 0.066 * s + 0.006, SEA + 0.03, 0.16, 0.0)
	k.lathe_at("copp", v2(0.0, -0.36), PackedVector2Array([v2(0.0, 0.0), v2(0.34, 0.0), v2(0.36, 0.05), v2(0.45, 0.30), v2(0.47, 0.31), v2(0.47, 0.335), v2(0.43, 0.335), v2(0.34, 0.06), v2(0.0, 0.05)]), 40)
	k.lathe_at("wa.bay", v2(0.0, -0.36), PackedVector2Array([v2(0.415, 0.26), v2(0.0, 0.26)]), 40)
	k.sol_cyl(Vector3(0, 0, -0.36), 0.46, 0.33)
	k.pop()
	var f := Flow.new()
	f.sheet(PackedVector3Array([Vector3(X + 0.058, SEA, HEAD - LONG - 0.13), Vector3(X - 0.058, SEA, HEAD - LONG - 0.13)]), Vector3(0, 0, -0.35), 0.265, {"seg": 10, "dense": 1.0, "air": 0.25})
	f.build(z, "TableFall", {"rate": 1.2, "flutter": 0.004, "far": 30.0})
	# and in at its beginning
	k.tube("copp", Cd.bend(PackedVector3Array([Vector3(X, 0.0, HEAD + 0.32), Vector3(X, 1.42, HEAD + 0.32), Vector3(X, 1.42, HEAD - 0.06), Vector3(X, 1.24, HEAD - 0.06)]), 0.10, 5), 0.026, 10, true)
	k.lathe_at("copp", v2(X, HEAD + 0.32), PackedVector2Array([v2(0.07, 0.0), v2(0.07, 0.02), v2(0.03, 0.04)]), 16)
	k.lathe_z("copp", Vector3(X, 0.96, HEAD + 0.34), 0.07, 0.02, 14)
	var g := Flow.new()
	g.arc(Vector3(X, 1.235, HEAD - 0.06), Vector3(0, -0.4, -0.05), bed(0.1), 0.013, 0.010, 6, 5)
	g.build(z, "TableSpring", {"rate": 1.4, "flutter": 0.001, "far": 20.0})
	z.thing({"id": "maps.sea", "p": Vector3(X, 0.95, HEAD - LONG + 0.8), "kind": "look", "reach": 3.0})


## a line for each day's walk; a nail for each reign, where its last foot stood
static func _floor(z: Node3D, k: Cd) -> void:
	for i in 29:
		var w := HEAD - i
		var t := 0.016 if i % 7 == 0 else 0.005
		k.flat("brass", Cd.rect2(5.05, w - t, X - 1.32, w + t), 0.004, true)
		k.flat("brass", Cd.rect2(X + 1.32, w - t, 13.95, w + t), 0.004, true)
	for i in 17:
		var w := HEAD + 0.10 + 0.088 * i + 0.012 * sin(i * 2.7)
		k.lathe_at("brass", v2(X - 1.0, w), PackedVector2Array([v2(0.020, 0.0), v2(0.018, 0.006), v2(0.0, 0.010)]), 10)
	z.thing({"id": "maps.nails", "p": Vector3(X - 1.0, 0.1, HEAD + 0.7), "kind": "read", "reach": 2.6})


# ------------------------------------------------------------------ the walls
static func ridge(n: int, t: float, sd: float) -> float:
	var f := noise()
	var a := maxf(-0.3, 1.0 - absf(f.get_noise_1d(t * (0.15 + 0.045 * n) + sd + 5.0 * n)) * 2.2)
	var b := maxf(-0.3, 1.0 - absf(f.get_noise_1d(t * (0.52 + 0.10 * n) + sd * 3.0 + 9.0 * n)) * 2.2)
	return lerpf(0.40, 1.0, smoothstep(0.0, 34.0, t)) * (float(TALL[n]) + float(SWING[n]) * (0.62 * a + 0.38 * b))


static func _ranges(z: Node3D, k: Cd, r: Dictionary, j: int, holes: Array, along: Callable, foot: float, sd: float) -> void:
	Sets.on(z, r, j, func(L: float) -> void:
		var step := 0.14
		var m := int(ceil(L / step))
		for n in 5:
			var key := "rd.%d" % n
			var b := k.buf(key)
			var off: float = OFF[n]
			for i in m:
				var x0 := -L * 0.5 + L * i / m
				var x1 := -L * 0.5 + L * (i + 1) / m
				var t0: float = along.call(x0)
				var t1: float = along.call(x1)
				var y0 := ridge(n, t0, sd)
				var y1 := ridge(n, t1, sd)
				var low := foot
				if n > 0:
					low = maxf(low, minf(ridge(n - 1, t0, sd), ridge(n - 1, t1, sd)) - 0.22)
				if minf(y0, y1) < low + 0.02:
					continue
				var polys: Array = [PackedVector2Array([v2(x0, low), v2(x1, low), v2(x1, y1), v2(x0, y0)])]
				var top := true
				for h: PackedVector2Array in holes:
					var lo := h[0]
					var hi := h[0]
					for q in h:
						lo = lo.min(q)
						hi = hi.max(q)
					if hi.x < x0 or lo.x > x1 or lo.y > maxf(y0, y1) or hi.y < low:
						continue
					if Geometry2D.is_point_in_polygon(v2((x0 + x1) * 0.5, (y0 + y1) * 0.5 - 0.01), h):
						top = false
					var next: Array = []
					for poly: PackedVector2Array in polys:
						for c: PackedVector2Array in Geometry2D.clip_polygons(poly, h):
							next.append(c)
					polys = next
				for poly: PackedVector2Array in polys:
					var tri := Geometry2D.triangulate_polygon(poly)
					var base := b.v.size()
					for q in poly:
						b.v.append(k.xf * Vector3(q.x, q.y, off))
						b.n.append((k.xf.basis * Vector3.BACK).normalized())
						var T := (k.xf.basis * Vector3.RIGHT).normalized()
						b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
						b.u.append(v2(q.x, lerpf(y0, y1, (q.x - x0) / (x1 - x0)) - q.y))
					for e in tri.size() / 3:
						var a := poly[tri[e * 3]]
						var c := poly[tri[e * 3 + 1]]
						var d := poly[tri[e * 3 + 2]]
						var cw := (c - a).cross(d - a) < 0.0
						b.i.append_array(PackedInt32Array([base + tri[e * 3], base + tri[e * 3 + 1], base + tri[e * 3 + 2]] if cw else [base + tri[e * 3], base + tri[e * 3 + 2], base + tri[e * 3 + 1]]))
				if top:
					k.quad("gilt.2", Vector3(x0, y0, off), Vector3(x1, y1, off), Vector3(x1, y1, off - 0.016), Vector3(x0, y0, off - 0.016), Vector3(y0 - y1, x1 - x0, 0).normalized()))
	z.thing({"id": "maps.ranges.%d" % j, "p": Rooms.p3(r, [0.0, 5.0, 0.0, -5.0][j], 2.2, [0.0, 3.0, 17.0, 3.0][j]), "kind": "look", "reach": 3.0})


## the sea, and the noon sun over it, where the noon sun is; and the door the table will want one day
static func _north(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 0, func(L: float) -> void:
		var hz := 2.30
		var gate := Cd.moved(Cd.outline("flat", 3.16, 1.40, 2), Vector2.ZERO)
		for poly: PackedVector2Array in Geometry2D.clip_polygons(Cd.rect2(-L * 0.5, 0.0, L * 0.5, hz), gate):
			k.plate("pi.sea", poly, 0.012, {})
		k.bx("gilt", -L * 0.5, hz - 0.012, 0.0, L * 0.5, hz + 0.012, 0.024, 0.0)
		# its light on the water
		for i in 11:
			var y := hz - 0.055 - 0.060 * i
			var w := 0.14 + 0.085 * i + 0.10 * absf(sin(i * 2.3))
			var o := 0.09 * sin(i * 1.9)
			k.plate("gilt", PackedVector2Array([v2(o - w, y), v2(o, y - 0.017), v2(o + w, y), v2(o, y + 0.017)]), 0.017, {})
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 4.75, 0)))
		k.lathe_z("gbeat", Vector3(0, 0, 0.02), 0.92, 0.05, 64)
		k.lathe_z("gilt", Vector3(0, 0, 0.0), 1.02, 0.045, 64)
		for i in 48:
			var a := TAU * i / 48.0
			var l: float = [1.92, 1.36, 1.62, 1.36][i % 4]
			var w := 0.030 if i % 2 else 0.046
			var d := v2(cos(a), sin(a))
			var u := v2(-d.y, d.x)
			k.plate("gilt" if i % 2 else "gilt.2", PackedVector2Array([d * 1.00 - u * w, d * l, d * 1.00 + u * w]), 0.018, {})
		k.pop()
		# the leaves of the door: iron over plank
		for s: float in [-1.0, 1.0]:
			for y: float in [0.24, 1.02]:
				k.bx("iron", 0.72 * s - 0.68, y - 0.03, -0.165, 0.72 * s + 0.68, y + 0.03, -0.148, 0.0)
				for i in 6:
					k.lathe_z("iron", Vector3(0.72 * s - 0.58 + 0.23 * i, y, -0.150), 0.016, 0.010, 8)
		k.bx("iron", -0.012, 0.0, -0.165, 0.012, 1.28, -0.152, 0.0)
		k.bx("iron", -0.40, 0.60, -0.165, 0.40, 0.67, -0.120, 0.008)
		k.sol_box(-1.6, 0.0, -0.4, 1.6, 1.6, 0.0))
	z.thing({"id": "maps.gate", "p": Vector3(X, 0.8, -16.8), "kind": "look", "reach": 3.0})
	z.thing({"id": "maps.sun", "p": Vector3(X, 4.5, -16.8), "kind": "look", "reach": 6.0})


# ------------------------------------------------------------------ what is kept along them
static func _mapchest(k: Cd, open: int) -> String:
	var nm := "mapchest_%d" % (open + 1)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var W := 1.41
	p.bx("cu.bk", -W, 0.0, 0.05, W, 0.09, 0.70, 0.0)
	p.bx("maho", -W, 0.09, 0.0, W, 0.90, 0.76, 0.004)
	p.bx("maho", -W, 0.90, -0.0, W, 0.945, 0.80, 0.008)
	for c in 2:
		for j in 6:
			var x0 := -W + 0.05 + (W - 0.02) * c
			var x1 := x0 + W - 0.09
			var y0 := 0.115 + 0.129 * j
			var out := 0.0
			if open == c * 6 + j:
				out = 0.46
				p.bx("plank", x0 + 0.02, y0 + 0.008, 0.70, x1 - 0.02, y0 + 0.022, 0.76 + out, 0.0)
				for s: float in [x0 + 0.02, x1 - 0.034]:
					p.bx("plank", s, y0 + 0.008, 0.70, s + 0.014, y0 + 0.108, 0.76 + out, 0.0)
				p.bx("pp.cm", x0 + 0.06, y0 + 0.022, 0.70, x1 - 0.08, y0 + 0.074, 0.76 + out - 0.04, 0.0)
				p.quad("pp.wh", Vector3(x0 + 0.10, y0 + 0.080, 0.77 + out - 0.05), Vector3(x1 - 0.20, y0 + 0.077, 0.79 + out - 0.05), Vector3(x1 - 0.17, y0 + 0.077, 0.765), Vector3(x0 + 0.12, y0 + 0.080, 0.765), Vector3.UP)
			p.bx("lq.#5a1a12", x0, y0, 0.755 + out, x1, y0 + 0.119, 0.776 + out, 0.005)
			for s: float in [0.24, 0.76]:
				p.lathe_z("brass", Vector3(lerpf(x0, x1, s), y0 + 0.055, 0.776 + out), 0.013, 0.022, 10)
			p.bx("brass", (x0 + x1) * 0.5 - 0.062, y0 + 0.030, 0.776 + out, (x0 + x1) * 0.5 + 0.062, y0 + 0.088, 0.779 + out, 0.0)
			p.quad("pp.cm", Vector3((x0 + x1) * 0.5 - 0.054, y0 + 0.037, 0.7805 + out), Vector3((x0 + x1) * 0.5 + 0.054, y0 + 0.037, 0.7805 + out), Vector3((x0 + x1) * 0.5 + 0.054, y0 + 0.081, 0.7805 + out), Vector3((x0 + x1) * 0.5 - 0.054, y0 + 0.081, 0.7805 + out), Vector3.BACK)
			for e in 1 + (c * 6 + j) % 5:
				p.lathe_z("ink.r", Vector3((x0 + x1) * 0.5 - 0.036 + 0.018 * e, y0 + 0.059, 0.7808 + out), 0.0055, 0.0004, 8)
	return nm


static func _roll(k: Cd, j: int) -> String:
	var nm := "maproll_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	var l: float = [0.62, 0.86, 0.48][j]
	p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(l * 0.5, 0.036, 0)))
	p.lathe("pp.cm", PackedVector2Array([v2(0.018, 0.0), v2(0.035, 0.0), v2(0.034, l * 0.5), v2(0.035, l), v2(0.018, l)]), 14)
	p.lathe(["sk.cr", "sk.bl", "sk.go"][j], PackedVector2Array([v2(0.0352, l * 0.42), v2(0.0375, l * 0.44), v2(0.0375, l * 0.47), v2(0.0352, l * 0.49)]), 14)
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
					k.quad("pp.cm", Vector3(-0.46, 0.0, 0.28), Vector3(0.46, 0.0, 0.28), Vector3(0.46, 0.0, -0.28), Vector3(-0.46, 0.0, -0.28), Vector3.UP)
					_sheet(k, i)
					for q: Vector2 in [v2(-0.42, 0.24), v2(0.40, -0.22), v2(0.41, 0.23)]:
						k.lathe_at("brass", q, PackedVector2Array([v2(0.026, 0.002), v2(0.026, 0.016), v2(0.010, 0.020), v2(0.010, 0.032), v2(0.0, 0.036)]), 12)
					k.pop()
				4:      # dividers
					k.tube("brass", PackedVector3Array([Vector3(x, 0.956, 0.62), Vector3(x + 0.05, 0.968, 0.44), Vector3(x + 0.12, 0.956, 0.61)]), [0.0025, 0.007, 0.0025], 6)
					k.put(Parts.jar(k, 0.16, "gz.wh", "gz.bl"), Transform3D(Basis.IDENTITY, Vector3(x + 0.34, 0.945, 0.40)))
				_:
					pass
		for q: Array in [[-13.0, 0.42], [-1.6, 0.42], [9.8, 0.42]]:
			k.put(Parts.stand_lamp(k, 0.55, "g.oil", "brass"), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.945, q[1]))))
	for w: float in [-12.0, -0.6, 10.8]:
		z.omni(Vector3(14.5, 1.75, w), WARM, 0.8, 4.6, {"role": "eve", "by": 0.12, "gi": 0.8, "fog": 0.3, "flick": 0.4})
	Sets.on(z, r, 3, func(_L: float) -> void:
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.165)))
		for q: Array in [[-17.2, -10.4], [-10.3, -3.5], [-3.4, 3.7], [8.4, 17.2]]:
			Sets.rack(z, k, q[0], q[1], 1.10, ["scrolls", "scrolls", "books", "scrolls"], {"d": 0.40, "n": 2, "bay": 1.15})
		k.pop())
	Rooms.furnish(z, r, [["xanadu_court_armillary", 3.7, 15.9, 20.0], ["xanadu_common_stool", 3.3, -9.0, 10.0], ["xanadu_common_stool", 3.2, -3.1, 60.0], ["xanadu_common_stool", 3.3, 2.2, 0.0], ["xanadu_common_stool", 3.1, 8.6, 30.0], ["xanadu_court_astrolabe", -4.0, 16.0, 0.0], ["xanadu_common_ladder", -4.35, -14.2, 90.0]])
	# sticks with a hand at the end, to point with
	for i in 3:
		var o := Vector3(X + 1.30 + 0.012 * i, 0.0, -0.4 + 0.16 * i)
		var e := o + Vector3(0.24, 0.0, 0.03 * i)
		var h := Vector3(X + 1.268, 1.62, o.z)
		k.tube("maho", PackedVector3Array([e, h]), 0.010, 6, true)
		k.put(Craft.sign_of(k, 0, "gilt", 0.050, 0.012, "gilt.2"), Transform3D(Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0)), h + Vector3(0, 0.04, 0)))
	z.thing({"id": "maps.drawers", "p": Vector3(14.2, 0.8, -7.0), "kind": "take", "reach": 2.6})
	z.thing({"id": "maps.caves", "p": Vector3(13.8, 0.5, -4.6), "kind": "read", "reach": 2.6})
	z.thing({"id": "maps.rolls", "p": Vector3(5.0, 0.8, 7.0), "kind": "take", "reach": 2.6})


## a sheet with a piece of the valley on it, drawn in three inks
static func _sheet(k: Cd, j: int) -> void:
	var y := 0.0016
	var line := PackedVector2Array()
	for i in 24:
		var t := i / 23.0
		line.append(v2(lerpf(-0.42, 0.42, t), 0.07 * sin(t * 7.0 + j) + 0.03 * sin(t * 17.0 + j * 2.0)))
	Flow.ribbon(k, "ink.b", line, 0.012, y, {})
	for i in 7:
		var x := -0.36 + 0.12 * i
		for s: float in [-1.0, 1.0]:
			var c := v2(x + 0.03 * sin(i * 2.0 + j), s * (0.17 + 0.03 * sin(i * 3.1 + j)))
			for e in 3:
				var h := 0.045 - 0.012 * e
				var v := PackedVector2Array([c + v2(-0.040 + 0.010 * e, 0.030), c + v2(0, 0.030 - h * 1.5), c + v2(0.040 - 0.010 * e, 0.030)])
				Flow.ribbon(k, "ink.k", v, 0.0030, y, {})
	for i in 4:
		k.flat("ink.r", Cd.ring(8, 0.008, line[3 + 5 * i] + v2(0.0, 0.028)), y, true)


# ------------------------------------------------------------------ the line
## the thread the surveyors took down with them into the caves. It has been running out since the ninth Sultan; when a reel is empty the next is tied on.
## Three pulls mean: is all well? Three come back
static func _line(z: Node3D, k: Cd) -> void:
	var c := Vector3(X, 0.80, 17.35)      # the reel's axle, along x
	var R := 0.40
	var hole := Vector3(X, 0.0, 16.30)
	for s: float in [-1.0, 1.0]:
		for e: float in [-1.0, 1.0]:
			k.tube("maho", PackedVector3Array([Vector3(X + 0.62 * s, 0.0, c.z + 0.42 * e), c + Vector3(0.62 * s, 0.06, 0.02 * e)]), 0.045, 7, true)
		k.bx("maho", X + 0.62 * s - 0.05, 0.18, c.z - 0.36, X + 0.62 * s + 0.05, 0.27, c.z + 0.36, 0.01)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * s), c + Vector3(0.62 * s, 0, 0)))
		k.lathe_z("brass", Vector3(0, 0, 0.03), 0.07, 0.03, 18)
		k.pop()
		# the post the line goes over
		k.tube("maho", PackedVector3Array([Vector3(X + 0.10 * s, 0.0, hole.z + 0.02), Vector3(X + 0.10 * s, 1.36, hole.z + 0.02)]), 0.030, 7, true)
	k.bx("maho", X - 0.68, 0.10, c.z - 0.05, X + 0.68, 0.17, c.z + 0.05, 0.008)
	k.sol_box(X - 0.70, 0.0, c.z - 0.62, X + 0.70, 1.42, c.z + 0.62)
	k.sol_box(X - 0.16, 0.0, hole.z - 0.16, X + 0.16, 1.4, hole.z + 0.10)
	k.lathe_at("brass", v2(hole.x, hole.z - 0.05), PackedVector2Array([v2(0.085, 0.0), v2(0.080, 0.022), v2(0.055, 0.030), v2(0.036, 0.022), v2(0.034, -0.02)]), 28)
	k.flat("pt.#050404", Cd.ring(16, 0.040, v2(hole.x, hole.z - 0.05)), 0.0045, true)
	# from the reel to the wheel on the post
	var top := Vector3(X, 1.33, hole.z + 0.02)
	k.tube("wo.cr", PackedVector3Array([c + Vector3(0.05, R * 0.93, -R * 0.42), top + Vector3(0, 0.062, 0.02)]), 0.011, 6)
	k.lathe_at("wo.cr", v2(hole.x, hole.z - 0.05), PackedVector2Array([v2(0.011, 0.0), v2(0.011, 1.34)]), 7)
	var reel := Cd.new()
	reel.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO))      # (its axle along y while it is turned)
	for s: float in [-1.0, 1.0]:
		reel.lathe("plank", PackedVector2Array([v2(0.61, 0.46 * s - 0.028), v2(0.62, 0.46 * s - 0.02), v2(0.62, 0.46 * s + 0.02), v2(0.61, 0.46 * s + 0.028), v2(0.05, 0.46 * s + 0.028)]), 40)
		reel.lathe("plank", PackedVector2Array([v2(0.05, 0.46 * s - 0.028), v2(0.61, 0.46 * s - 0.028)]), 40)
		reel.lathe("iron", PackedVector2Array([v2(0.622, 0.46 * s - 0.012), v2(0.628, 0.46 * s), v2(0.622, 0.46 * s + 0.012)]), 40)
		for i in 4:
			var a := TAU * i / 4.0
			reel.ball("lq.go", Vector3(cos(a) * 0.52, 0.46 * s + 0.030 * s, sin(a) * 0.52), 0.032, 8)
	var wound := PackedVector2Array()
	for i in 34:
		var y := -0.43 + 0.0255 * i
		wound.append(v2(R - 0.004, y))
		wound.append(v2(R + 0.009, y + 0.007))
		wound.append(v2(R + 0.009, y + 0.018))
	reel.lathe("wo.cr", wound, 32)
	reel.lathe("iron", PackedVector2Array([v2(0.026, -0.64), v2(0.026, 0.64)]), 12)
	reel.pop()
	reel.tube("iron", PackedVector3Array([Vector3(0.66, 0, 0), Vector3(0.70, 0, 0), Vector3(0.70, 0.24, 0), Vector3(0.84, 0.24, 0)]), 0.016, 7, true)
	reel.tube("maho", PackedVector3Array([Vector3(0.74, 0.24, 0), Vector3(0.86, 0.24, 0)]), 0.024, 8, true)
	var m: Node3D = z.mover("Reel", reel, Transform3D(Basis.IDENTITY, c))
	var pulley := Cd.new()
	pulley.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO))
	pulley.lathe("brass", PackedVector2Array([v2(0.0, -0.022), v2(0.066, -0.022), v2(0.070, -0.016), v2(0.052, -0.004), v2(0.052, 0.004), v2(0.070, 0.016), v2(0.066, 0.022), v2(0.0, 0.022)]), 24)
	pulley.lathe("iron", PackedVector2Array([v2(0.010, -0.11), v2(0.010, 0.11)]), 8)
	for i in 5:
		var a := TAU * i / 5.0
		for s: float in [-1.0, 1.0]:
			pulley.ball("iron", Vector3(cos(a) * 0.045, 0.022 * s, sin(a) * 0.045), 0.007, 6)
	pulley.pop()
	var q: Node3D = z.mover("Pulley", pulley, Transform3D(Basis.IDENTITY, top))
	var knots := Cd.new()
	for i in 4:
		knots.ball("wo.cr", Vector3(0, -0.30 * i, 0), 0.021, 8, 1.2)
		knots.quad("sk.wh", Vector3(0, -0.30 * i - 0.012, 0), Vector3(0.055, -0.30 * i - 0.035, 0.010), Vector3(0.060, -0.30 * i - 0.010, 0.010), Vector3(0, -0.30 * i + 0.012, 0), Vector3.BACK)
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
