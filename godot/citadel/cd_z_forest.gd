extends RefCounted
## THE OLD FOREST (2026-12-24). *And here were forests ancient as the hills, enfolding sunny spots of greenery.*
## One image: a red dark, with seven green suns lying in it. The trees were here before the palace, and the wall was led round them. One goes in through one of
## them, whose inside is a small round room of polished swirling wood. After the garden's riot there are two colours, rust and green (and what silk hangs between the trees), and nothing to look at but
## bark; and then, between the trunks, a round lawn with the sun on it. By old rule somebody must lie in each of the seven on a fine day, or the forest is not
## enfolding anything; so in each there is another way to lie down. The way through is laid with slices of every tree that has fallen here since the wall was
## built. One light: seven holes in the leaves. Zone axes: x east, z south, y 0 the ways and lawns; between them the ground swells as a forest's does.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Life := preload("res://citadel/cd_life.gd")
const WARM := Color(1.0, 0.78, 0.50)
const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const X0 := -47.0
const X1 := 44.0
const Z0 := -31.0
const Z1 := 34.0
const TEMPLE := Vector2(-4.0, 4.0)          # its middle; fourteen metres and a half to its walls
const UP := 0.70                            # and its floor above the forest's

## the seven: middle, how wide, what grows on it, and how much of it
const LAWNS := [[18.0, -19.0, 6.0, ["clover", "clover", "bent"], 0.19], [-2.0, -22.0, 4.0, ["clover"], 0.18], [-19.0, -19.0, 5.0, ["tea", "clover"], 0.21], [-35.0, -21.0, 4.5, ["clover", "clover", "bent"], 0.20],
	[32.0, -8.0, 5.5, ["bent", "dande", "bent"], 0.20], [24.0, 7.0, 5.0, ["clover", "bent"], 0.19], [34.0, 23.0, 6.0, ["bent", "clover", "fern"], 0.22]]
const MAIN := [Vector2(28, -31.2), Vector2(28, -26.4), Vector2(27.4, -21.5), Vector2(25.6, -14.5), Vector2(20, -11.2), Vector2(12, -11.4), Vector2(4, -12.6), Vector2(0.9, -12.7)]
const WAYS := [[Vector2(-8.9, -13.0), Vector2(-12, -13.0), Vector2(-17, -11.6), Vector2(-26, -8.6), Vector2(-36, -5), Vector2(-43, -2.8), Vector2(-47.2, -2)],
	[Vector2(25.6, -14.5), Vector2(24.6, -9), Vector2(24.9, -2.8), Vector2(20.4, 0.0), Vector2(17.4, 5), Vector2(17.8, 11), Vector2(22, 14.2), Vector2(26.0, 16.0), Vector2(26.4, 22), Vector2(22, 27.4), Vector2(16, 28.4), Vector2(12.4, 28)],
	[Vector2(-21.4, 22), Vector2(-20.4, 18), Vector2(-20.4, 9), Vector2(-20.4, 0), Vector2(-20, -6), Vector2(-19.6, -10.6)],
	[Vector2(-4, -13.6), Vector2(-3.4, -16.8), Vector2(-2.8, -18.4)], [Vector2(-18.4, -11.3), Vector2(-18.8, -14.4)], [Vector2(-30, -7.2), Vector2(-33, -11.5), Vector2(-34.4, -16.9)],
	[Vector2(25.0, -5.6), Vector2(27.2, -6.4)], [Vector2(26.4, 19.6), Vector2(28.6, 20.8)]]
const LEAT := [Vector2(-4, 22.3), Vector2(-3.4, 20.6), Vector2(-1, 19.8), Vector2(6, 19.8), Vector2(10.4, 18.4), Vector2(12.6, 14.6), Vector2(12.9, 8), Vector2(12.2, 1), Vector2(13.1, -5), Vector2(12.2, -9.2)]
const LEAT2 := [Vector2(11.4, -13.7), Vector2(9.4, -17.4), Vector2(8.2, -21.2), Vector2(7.8, -25), Vector2(4.4, -28.2), Vector2(0.4, -29.6), Vector2(0, -31.0)]
## the ancients: place, how thick at the foot. The first is the gate, the second has a room in it
const GIANTS := [[28.0, -26.4, 2.9], [5.2, -17.2, 2.0], [-11.5, -17.2, 1.6], [-27.5, -14.6, 1.8], [-42.4, -14.0, 1.9], [-38.6, 3.8, 1.8], [39.2, -18.4, 1.8], [39.4, 1.6, 1.6], [16.2, 20.6, 1.7], [38.0, 13.0, 1.6],
	[20.4, -4.9, 1.5], [-18.6, -9.0, 1.4], [11.4, -9.4, 1.4], [-31.0, 1.2, 1.4], [-43.6, -27.6, 1.7], [-24.6, -27.4, 1.6], [11.4, -28.0, 1.5]]

static var _near: Garden.Near = null
static var _ns: FastNoiseLite = null


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## how far a place is from everything that lies level: ways, lawns, houses, the leat
static func _off(x: float, z: float) -> float:
	if _near == null:
		_near = Garden.Near.new(Rect2(X0 - 1, Z0 - 1, X1 - X0 + 2, Z1 - Z0 + 2), 0.5)
		for l: Array in [MAIN] + WAYS:
			_near.add(Garden.snake(l, 0.5), 7.0)
	var d := _near.at(x, z) - 1.15
	for q: Array in LAWNS:
		d = minf(d, v2(x, z).distance_to(v2(q[0], q[1])) - float(q[2]) - 0.55)
	return minf(d, _house(x, z))


static func _house(x: float, z: float) -> float:
	var p := v2(x, z) - TEMPLE
	var d := maxf(maxf(absf(p.x), absf(p.y)), (absf(p.x) + absf(p.y)) * 0.7071) - 14.6
	for r: Array in [[-19.0, 21.4, 13.4, 35.0], [-41.0, 11.0, -21.4, 33.0], [-9.6, -15.0, 1.6, -8.0], [-48.0, -6.8, -36.4, 2.8]]:      # (the last: a clearing before the guard's gate, or nobody would see who is looking at them)
		d = minf(d, maxf(maxf(float(r[0]) - x, x - float(r[2])), maxf(float(r[1]) - z, z - float(r[3]))))
	return d


## the temple's forecourt lies on a mound: the way climbs to its door and goes down again on the other side, with no step in it
static func _mound(x: float, z: float) -> float:
	var dx := maxf(maxf(-9.2 - x, x - 1.2), 0.0) / 6.6
	var dz := maxf(maxf((-14.7 - z) / 3.6, (z + 9.6) / 5.0), 0.0)
	return (UP - 0.05) * (1.0 - smoothstep(0.0, 1.0, sqrt(dx * dx + dz * dz)))


static func ground(x: float, z: float) -> float:
	if _ns == null:
		_ns = FastNoiseLite.new()
		_ns.seed = 11
		_ns.frequency = 0.085
		_ns.fractal_octaves = 3
	var e := minf(minf(x - X0, X1 - x), minf(z - Z0, Z1 - z))
	return (0.30 + 0.75 * _ns.get_noise_2d(x, z)) * smoothstep(0.2, 3.6, _off(x, z)) * smoothstep(0.0, 2.5, e) + _mound(x, z)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	z.set_meta("start", [Vector3(27.6, 0.0, -20.5), 198.0])
	_near = null
	_ground(z, k)
	_giants(z, k)
	_gate(z, k)
	_hollow(z, k)
	_lawns(z, k)
	_carpet(z, k)
	_hammock(z, k)
	_tent(z, k)
	_nest(z, k)
	_swing(z, k)
	_stone(z, k)
	_log(z, k)
	_leat(z, k)
	_wood(z, k)
	_walls(z, k)
	Life.flutter(z, 130, {"kinds": [Life.HELICON, Life.MORPHO, Life.BIRDWING, Life.FRITILLARY], "wide": Vector3(3.2, 2.0, 3.2)})


static func _ground(z: Node3D, k: Cd) -> void:
	var rows: Array = []
	for j in 66:
		var row := PackedVector3Array()
		for i in 92:
			var x := X0 + i * (X1 - X0) / 91.0
			var w := Z0 + j * (Z1 - Z0) / 65.0
			row.append(Vector3(x, ground(x, w), w))
		rows.append(row)
	k.sheet("needl", rows, false, -1.0)
	Garden.floor_(z, X0 - 1.0, Z0 - 1.0, X1 + 2.0, Z1 + 2.0, 1.0, func(x: float, w: float) -> float: return ground(clampf(x, X0, X1), clampf(w, Z0, Z1)))
	Garden.slices(z, Garden.snake(MAIN.slice(2), 0.5), 2.1, ground)
	for j in WAYS.size():
		Garden.slices(z, Garden.snake(WAYS[j], 0.5), 1.15, ground)
	# the forecourt, on its mound: pale stone, a dark wheel in it, a kerb a hand high that lets the way through on either side
	var yard := PackedVector2Array([v2(-9.2, -9.8), v2(1.2, -9.8), v2(1.2, -13.0), v2(-0.8, -14.7), v2(-7.2, -14.7), v2(-9.2, -13.0)])
	k.flat("cu.cm", yard, UP - 0.012)
	k.sol_floor(yard, UP - 0.012, 0.3)
	for r: Array in [[1.55, 1.40], [0.98, 0.90], [0.30, 0.0]]:
		if float(r[1]) > 0.0:
			k.band("cu.sl", Cd.ring(48, r[0], v2(-4.0, -12.3)), Cd.ring(48, r[1], v2(-4.0, -12.3)), UP - 0.007)
		else:
			k.flat("cu.sl", Cd.ring(48, r[0], v2(-4.0, -12.3)), UP - 0.007)
	for j in 8:
		var a := TAU * j / 8.0
		k.push(Transform3D(Basis(Vector3.UP, a), Vector3(-4.0, 0, -12.3)))
		k.quad("cu.sl", Vector3(-0.05, UP - 0.006, 0.30), Vector3(0.05, UP - 0.006, 0.30), Vector3(0.05, UP - 0.006, 1.42), Vector3(-0.05, UP - 0.006, 1.42), Vector3.UP)
		k.pop()
	for q: Array in [[v2(1.2, -13.9), v2(-0.8, -14.7)], [v2(-0.8, -14.7), v2(-7.2, -14.7)], [v2(-7.2, -14.7), v2(-9.2, -13.9)]]:
		var mid: Vector2 = (q[0] + q[1]) * 0.5
		k.push(Cd.wall_frame(q[0], q[1], mid + (mid - v2(-4.0, -12.0)), 0.0))
		k.sb("cal.o", -0.10, 0.1, -0.24, (q[0] as Vector2).distance_to(q[1]) + 0.10, UP + 0.20, 0.0, 0.03, "b")
		k.pop()
	for x: float in [-8.4, 0.4]:
		z.prop("xanadu_court_incense_burner", Vector3(x, UP - 0.012, -13.4), 0.0)
	# the two other doors of the house stand a step or four above the needles as well
	Sets.flight(z, Vector3(11.0, UP, 28.0), v2(1, 0), 2.4, UP, 1.16, {"key": "poly", "nose": "cu.cm"})
	Sets.flight(z, Vector3(-22.9, UP, 22.0), v2(1, 0), 1.6, UP, 1.16, {"key": "poly", "nose": "cu.cm"})


## how a giant's skin runs: buttresses at the foot that wind a little as they rise
static func _skin(r0: float, seed_: int) -> Callable:
	var n := 5 + seed_ % 3
	var ph := seed_ * 1.7
	var tw := (0.05 + 0.02 * (seed_ % 4)) * (1.0 if seed_ % 2 == 0 else -1.0)
	return func(a: float, y: float) -> float:
		var up := maxf(y, 0.0)
		var r := r0 * (0.46 + 0.27 * exp(-up / 9.0) + 0.27 * exp(-up / 1.7))
		var b := 0.17 * exp(-up / 2.4) + 0.035
		return r * (1.0 + b * cos(n * a + tw * up * n + ph) + 0.030 * cos(13.0 * a - 0.5 * up + ph) + 0.016 * cos(29.0 * a + 0.9 * up))


static func _roots(k: Cd, c: Vector2, r0: float, seed_: int, skip := []) -> void:
	var n := 5 + seed_ % 3
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_ + 100
	for j in n:
		var a := (TAU * j - seed_ * 1.7) / n
		var no := false
		for q: float in skip:
			no = no or absf(angle_difference(a, q)) < 0.75
		if no:
			continue
		var L := r0 * rng.randf_range(0.9, 1.6)
		var pts := PackedVector3Array()
		var rad: Array = []
		var turn := rng.randf_range(-0.5, 0.5)
		for i in 8:
			var t := i / 7.0
			var b := a + turn * t * t
			var r := r0 * 0.86 + L * t
			var p := c + v2(cos(b), sin(b)) * r
			pts.append(Vector3(p.x, ground(p.x, p.y) + lerpf(0.30, -0.10, pow(t, 0.7)) * minf(1.0, r0 / 1.5) + 0.05 * sin(t * 9.0 + j), p.y))
			rad.append(lerpf(0.30, 0.055, pow(t, 0.8)) * r0 / 1.7)
		k.tube("bark.r", pts, rad, 9, true)


static func _giants(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	for j in GIANTS.size():
		var c := v2(GIANTS[j][0], GIANTS[j][1])
		var r0: float = GIANTS[j][2]
		var y := ground(c.x, c.y)
		if j > 1:
			k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, y - 0.3, c.y)))
			Garden.trunk(k, "bark.r", _skin(r0, j), Garden.rows_to(0.0, 27.0, 4.0), {"seg": 60})
			k.pop()
			k.sol_cyl(Vector3(c.x, y - 0.3, c.y), r0 * 0.88, 6.0)
			_roots(k, c, r0, j)
			var b := j * 2.1      # what grows on them, and a lamp on every other one, on the side of the way
			var r: float = _skin(r0, j).call(b, 1.8)
			k.put(Garden.bracket(k), Transform3D(Basis(Vector3.UP, PI * 0.5 - b).scaled(Vector3.ONE * (1.0 + 0.3 * (j % 3))), Vector3(c.x + cos(b) * r, y + 1.2, c.y + sin(b) * r)))
		g.put("redwood", Vector3(c.x, y + (-2.6 if j > 1 else [8.0, 4.2][j]), c.y), INF, 1.25 if j > 1 else 1.0)      # (its crown: a tree of its own, whose trunk stays inside)
	for q: Array in [[2, 1.25], [3, 0.95], [5, -0.85], [6, 2.6], [10, 0.0], [11, -1.2], [12, -1.9], [8, 1.0]]:
		var c := v2(GIANTS[q[0]][0], GIANTS[q[0]][1])
		var a: float = q[1]
		var d := Vector3(cos(a), 0, sin(a))
		var r: float = _skin(GIANTS[q[0]][2], q[0]).call(a, 3.3)
		var p := Vector3(c.x, ground(c.x, c.y) + 3.0, c.y) + d * r
		k.tube("bron", PackedVector3Array([p - d * 0.1, p + d * 0.35 + Vector3(0, 0.12, 0), p + d * 0.62 + Vector3(0, 0.04, 0)]), [0.028, 0.022, 0.016], 6, true)
		k.put(Parts.glass_lamp(k, 0.40, 0.75, "g.amber"), Transform3D(Basis.IDENTITY, p + d * 0.62 + Vector3(0, 0.05, 0)))
		z.omni(p + d * 0.7 - Vector3(0, 0.6, 0), WARM, 1.2, 9.0, EVE)


# ------------------------------------------------------------------ the tree one goes in by
static func _gate(z: Node3D, k: Cd) -> void:
	var c := Vector3(GIANTS[0][0], 0, GIANTS[0][1])
	var S := PI * 0.5
	var out := func(a: float, y: float) -> float:
		var up := maxf(y, 0.0)
		var r := 3.0 * (0.40 + 0.40 * exp(-up / 12.0) + 0.20 * exp(-up / 1.6))
		return r * (1.0 + (0.12 * exp(-up / 2.6) + 0.03) * cos(8.0 * a + 0.3 * up + PI) + 0.030 * cos(17.0 * a - 0.6 * up) + 0.016 * cos(31.0 * a + 0.9 * up))
	var inn := func(a: float, y: float) -> float:      # a round room, waisted, closing over one's head like the inside of a pear
		var t := clampf(y / 7.6, 0.0, 1.0)
		return 2.12 * pow(maxf(0.0, 1.0 - pow(t, 3.2)), 0.55) * (1.0 + 0.012 * cos(9.0 * a + y * 2.0)) + 0.02
	var door := [1.42, -3.9, 3.75]
	var hole := func(y: float, r: float) -> Array: return [r, y - r * 1.5, y + r * 1.5]
	var gaps: Array = [[-S, [door]], [-0.75, [hole.call(4.9, 0.13)]], [0.05, [hole.call(5.4, 0.16), hole.call(3.9, 0.08)]], [0.8, [hole.call(4.6, 0.12)]], [S, [door]], [S + 0.8, [hole.call(5.2, 0.15)]], [PI + 0.1, [hole.call(4.4, 0.10), hole.call(5.6, 0.14)]], [PI + 0.85, [hole.call(4.9, 0.13)]]]
	k.push(Transform3D(Basis.IDENTITY, c))
	Garden.trunk(k, "bark.r", out, Garden.rows_to(-0.3, 7.5, 7.5, 0.13), {"gaps": gaps, "inn": inn, "seg": 88})
	Garden.trunk(k, "bark.r", out, Garden.rows_to(7.5, 28.0, 8.0, 0.8), {"seg": 60})
	# its floor: one slice, wide as the room
	var ring := Cd.ring(40, 2.3)
	k.flat("endg", ring, 0.05, true, v2(0.5, 0.5))
	k.lathe("bron", PackedVector2Array([v2(1.02, 0.045), v2(1.02, 0.056), v2(0.98, 0.056), v2(0.98, 0.045)]), 48)
	# a line of the Song round either wall
	for s: float in [-1.0, 1.0]:
		var a0 := 0.0 if s > 0.0 else PI
		k.lathe("ink.k", PackedVector2Array([v2(2.10, 2.30), v2(2.07, 2.33), v2(2.07, 2.73), v2(2.10, 2.76)]), 26, a0 - 0.84, a0 + 0.84, true)
		var id := "forests" if s > 0.0 else "sunny"
		var h := 0.29
		var one: float = Cd.song_long(id, h)
		var r := 2.055
		k.song_along("ink.k", [id], h, func(t: float) -> Array:
			var a := a0 + (t - one * 0.5) / r
			return [Vector3(cos(a) * r, 2.385, sin(a) * r), Vector3.UP], func(t: float) -> Vector3:
			var a := a0 + (t - one * 0.5) / r
			return Vector3(-cos(a), 0, -sin(a)), 0.0, 0.0, 0.12)
	for j in 20:
		var a := TAU * (j + 0.5) / 20.0
		if absf(cos(a)) * 2.6 < 1.5:
			continue
		k.cols.append({"k": "box", "xf": k.xf * Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 2.62, 2.0, sin(a) * 2.62)), "size": Vector3(0.85, 4.6, 0.86)})
	k.pop()
	_roots(k, v2(c.x, c.z), 3.0, 1, [S, -S])
	k.put(Parts.glass_lamp(k, 2.6, 0.9, "g.amber"), Transform3D(Basis.IDENTITY, c + Vector3(0, 6.2, 0)))
	z.omni(c + Vector3(0, 3.2, 0), Color(1.0, 0.76, 0.46), 1.0, 6.0, {"nogi": true})
	z.thing({"id": "forest.gate", "p": c + Vector3(1.9, 1.7, 0), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the tree somebody lives in, when it rains
static func _hollow(z: Node3D, k: Cd) -> void:
	var c := Vector3(GIANTS[1][0], 0, GIANTS[1][1])
	c.y = ground(c.x, c.z) * 0.5
	var way := PI * 0.5 - 0.25
	var out := _skin(2.05, 1)
	var skin := func(a: float, y: float) -> float: return maxf(float(out.call(a, y)), 1.34) if y < 3.4 else float(out.call(a, y))
	var inn := func(_a: float, y: float) -> float: return 1.08 * pow(maxf(0.0, 1.0 - pow(clampf(y / 3.6, 0.0, 1.0), 2.6)), 0.6) + 0.02
	k.push(Transform3D(Basis.IDENTITY, c))
	Garden.trunk(k, "bark.r", skin, Garden.rows_to(-0.3, 3.5, 3.5, 0.13), {"gaps": [[way, [[0.56, -2.6, 2.75]]]], "inn": inn, "seg": 66, "key2": "gnarl.d"})
	Garden.trunk(k, "bark.r", out, Garden.rows_to(3.5, 26.0, 5.0, 0.5), {"seg": 60})
	k.flat("needl", Cd.ring(24, 1.3), 0.03)
	for j in 14:
		var a := way + TAU * (j + 0.5) / 14.0
		if absf(angle_difference(a, way)) < 0.42:
			continue
		k.cols.append({"k": "box", "xf": k.xf * Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 1.42, 1.3, sin(a) * 1.42)), "size": Vector3(0.62, 3.2, 0.68)})
	# a seat grown out of the wall, a shelf with small lights, a blanket, a bowl, a string of beads on a nail
	k.push(Transform3D(Basis(Vector3.UP, -way - PI), Vector3.ZERO))      # (x now runs from the door to the back)
	k.prism("gnarl", PackedVector2Array([v2(0.30, -0.80), v2(0.62, -0.95), v2(1.05, -0.45), v2(1.05, 0.45), v2(0.62, 0.95), v2(0.30, 0.80), v2(0.42, 0.40), v2(0.46, 0.0), v2(0.42, -0.40)]), 0.0, 0.42, {"bot": false})
	k.put(Parts.cushion(k, "ab.red", 0.52, 0.52, 0.12), Transform3D(Basis.IDENTITY, Vector3(0.74, 0.43, 0.0)))
	k.bx("gnarl", 0.86, 1.18, -0.42, 1.05, 1.22, 0.42, 0.01)
	k.put(Parts.butter_lamps(k, 0.62, 5, 1), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(0.95, 1.22, 0)))
	k.put(Parts.ewer(k, 0.30, "copr"), Transform3D(Basis.IDENTITY, Vector3(0.52, 0.43, 0.66)))
	k.put(Parts.cup(k, "cu.#54402f", 0.08), Transform3D(Basis.IDENTITY, Vector3(0.44, 0.43, 0.50)))
	k.pop()
	k.pop()
	_roots(k, v2(c.x, c.z), 2.05, 1, [way])
	z.omni(c + Vector3(-cos(way) * 0.3, 1.75, -sin(way) * 0.3), Color(1.0, 0.70, 0.38), 0.75, 3.6, {"nogi": true})
	z.thing({"id": "forest.hollow", "p": c + Vector3(-cos(way) * 0.6, 0.9, -sin(way) * 0.6), "kind": "sit", "reach": 2.4})


# ------------------------------------------------------------------ the seven
static func _lawns(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	for j in LAWNS.size():
		var c := v2(LAWNS[j][0], LAWNS[j][1])
		var r: float = LAWNS[j][2]
		k.lathe_at("velm", c, PackedVector2Array([v2(r + 0.55, -0.12), v2(r + 0.50, 0.04), v2(r + 0.30, 0.14), v2(r + 0.06, 0.13), v2(r - 0.35, 0.055), v2(0.0, 0.045)]), 60)
		var L: Array = LAWNS[j][3]
		Garden.field(z, Rect2(c - v2(r, r) * 1.1, v2(r, r) * 2.2), LAWNS[j][4], func(x: float, w: float) -> String:
			var d := v2(x, w).distance_to(c)
			if d > r + 0.35 or _bare(j, x - c.x, w - c.y):
				return ""
			return L[int(rng.randf() * rng.randf() * L.size())], func(x: float, w: float) -> float: return 0.045 + 0.08 * smoothstep(r - 0.5, r + 0.1, v2(x, w).distance_to(c)))
		Garden.sunspot(z, Vector3(c.x, 0.0, c.y), r + 0.9, 2.6, 0.6)
		Garden.ray(z, Vector3(c.x, 0.0, c.y), r + 0.2, 21.0, 0.012)
		# its post: a little roof, a bronze sun, and a cord with a knot for everybody who has lain there
		var a: float = [2.2, 1.3, 1.45, 0.9, 2.75, 2.6, 3.6][j]
		var p := Vector3(c.x + cos(a) * (r + 0.25), 0.1, c.y + sin(a) * (r + 0.25))
		k.put(_post(k), Transform3D(Basis(Vector3.UP, PI * 0.5 - a), p))
		k.sol_cyl(p, 0.09, 1.7)
		z.thing({"id": "forest.post.%d" % (j + 1), "p": p + Vector3(0, 1.3, 0), "kind": "read", "reach": 2.2, "act": "forest.post"})
		z.thing({"id": "forest.lie.%d" % (j + 1), "p": Vector3(c.x, 0.7, c.y), "kind": "sit", "reach": 2.6})


## where something lies on a lawn and no grass stands through it
static func _bare(j: int, x: float, w: float) -> bool:
	match j:
		0: return absf(x) < 2.35 and absf(w) < 1.6
		2: return absf(x) < 0.6 and absf(w) < 1.1
		3: return v2(x, w).length() < 2.4
		5: return pow(x / 2.6, 2.0) + pow(w / 1.8, 2.0) < 1.0
		6: return absf((x - 1.4) * 0.7071 - (w - 1.6) * 0.7071) < 1.9
	return false


static func _post(k: Cd) -> String:
	if k.has_part("fpost"):
		return "fpost"
	var p := k.piece("fpost")
	p.taper("wal.o", Cd.ring(8, 0.075), -0.3, Cd.ring(8, 0.055), 1.62)
	for s: float in [-1.0, 1.0]:
		p.quad("wal.o", Vector3(-0.22, 1.60, s * 0.20), Vector3(0.22, 1.60, s * 0.20), Vector3(0.18, 1.80, 0), Vector3(-0.18, 1.80, 0), Vector3(0, 0.7, 0.7 * s))
	p.quad("wal.o", Vector3(-0.22, 1.60, -0.20), Vector3(0.22, 1.60, -0.20), Vector3(0.22, 1.60, 0.20), Vector3(-0.22, 1.60, 0.20), Vector3.DOWN)
	p.ball("bron", Vector3(0, 1.84, 0), 0.045, 10)
	p.lathe_z("bron", Vector3(0, 1.32, 0.055), 0.13, 0.02, 20)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.12, 0.085)))
	for j in 9:
		p.tube(["wo.#5b2a20", "wo.#8a7a5c", "wo.#3c4a35", "wo.#b9ad8f"][j % 4], PackedVector3Array([Vector3(-0.08 + 0.02 * j, 0, 0), Vector3(-0.085 + 0.021 * j, -0.28 - 0.05 * ((j * 7) % 5), 0.01)]), 0.005, 4)
		for i in 3 + (j * 5) % 4:
			p.ball(["wo.#5b2a20", "wo.#8a7a5c", "wo.#3c4a35", "wo.#b9ad8f"][j % 4], Vector3(-0.082 + 0.0205 * j, -0.05 - 0.052 * i, 0.006), 0.011, 6)
	p.tube("wal.o", PackedVector3Array([Vector3(-0.10, 0, 0), Vector3(0.10, 0, 0)]), 0.012, 6, true)
	p.pop()
	return "fpost"


## the frame of a lawn: its middle, turned so that +z looks to where one comes from
static func _at(j: int, turn := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, turn), Vector3(LAWNS[j][0], 0.05, LAWNS[j][1]))


# 1: a carpet, as for a guest
static func _carpet(z: Node3D, k: Cd) -> void:
	var T := _at(0, 0.35)
	k.put(Parts.rug(k, "rg.suna", 4.5, 3.0), T * Transform3D(Basis.IDENTITY, Vector3(0, 0.01, 0)))
	for q: Array in [[-1.55, -0.95, 0.1, "ab.red", 1.0], [0.1, -1.05, -0.04, "ab.blue", 1.1]]:
		k.put(Parts.bolster(k, q[3], 0.15, q[4]), T * Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0.17, q[1])))
	for q: Array in [[-1.1, -0.35, 0.3, "ab.gold"], [-0.4, -0.75, 0.9, "rd.plum"], [0.75, -0.55, 0.2, "ab.green"], [1.35, 0.1, -0.5, "ab.red"]]:
		k.put(Parts.cushion(k, q[3], 0.56, 0.56, 0.17), T * Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0.03, q[1])))
	var tr := T * Transform3D(Basis.IDENTITY, Vector3(0.25, 0.02, 0.35))
	k.put(Parts.tray_table(k, 0.44, 0.26, "brass"), tr)
	k.put(Parts.dish(k, "fruit", 0.20), tr * Transform3D(Basis.IDENTITY, Vector3(-0.14, 0.27, 0.02)))
	k.put(Parts.dish(k, "nuts", 0.13, "cu.#54402f"), tr * Transform3D(Basis.IDENTITY, Vector3(0.17, 0.27, -0.12)))
	k.put(Parts.ewer(k, 0.30, "bron"), tr * Transform3D(Basis(Vector3.UP, 0.6), Vector3(0.18, 0.27, 0.17)))
	k.put(Parts.cup(k, "bron", 0.07), tr * Transform3D(Basis.IDENTITY, Vector3(0.02, 0.27, 0.27)))
	var u := Transform3D(Basis(Vector3(0, 0, 1), -0.11), T * Vector3(-1.9, -0.2, -1.15))      # (the umbrella hangs from its finial: 2.3 m to its rim)
	k.put(Regalia.umbrella(k, 1.55, "rd.sea", "rd.sea"), u * Transform3D(Basis.IDENTITY, Vector3(0, 4.75, 0)))
	k.tube("wal", PackedVector3Array([u * Vector3(0, 0, 0), u * Vector3(0, 2.0, 0), u * Vector3(0, 3.95, 0)]), [0.045, 0.040, 0.030], 10, true)
	for y: float in [0.24, 1.5, 2.6]:
		k.ball("bron", u * Vector3(0, y, 0), 0.062, 10)
	k.sol_cyl(u.origin, 0.10, 2.0)


# 2: a hammock
static func _hammock(z: Node3D, k: Cd) -> void:
	var T := _at(1, 0.5)
	k.push(T)
	for s: float in [-1.0, 1.0]:
		k.tube("bark.r", PackedVector3Array([Vector3(s * 2.75, -0.3, 0), Vector3(s * 2.86, 1.2, 0.02), Vector3(s * 2.98, 2.5, -0.02)]), [0.13, 0.115, 0.10], 10, true)
		k.lathe_at("bron", v2(s * 2.93, 0.0), PackedVector2Array([v2(0.115, 1.78), v2(0.125, 1.80), v2(0.125, 1.86), v2(0.115, 1.88)]), 12)
		k.ball("bron", Vector3(s * 2.985, 2.58, -0.02), 0.09, 12)
		k.sol_cyl(Vector3(s * 2.86, 0, 0), 0.13, 2.4)
		for j in 7:      # the cords that gather it
			var u := (j / 6.0 - 0.5)
			k.tube("mu.cm", PackedVector3Array([Vector3(s * 2.82, 1.83, 0), Vector3(s * 2.12, 1.30, u * 0.62)]), 0.006, 4)
	var hang := func(u: float, v: float) -> Vector3:
		var b := sin(PI * v)
		var w := 0.32 + 0.36 * pow(b, 0.7)
		var c := u * 2.0 - 1.0
		return Vector3(lerpf(-2.13, 2.13, v), 1.30 - 0.78 * pow(b, 0.8) + 0.30 * c * c * pow(b, 0.5) + 0.012 * sin(v * 60.0), c * w)
	Parts.cloth(k, "rd.plum", 1.4, 4.4, 12, 28, hang, true, true)
	for j in 21:
		var v := (j + 1.0) / 22.0
		for e: float in [0.0, 1.0]:
			Parts.tassel(k, "wo.#b9ad8f", hang.call(e, v), 0.8)
	k.put(Parts.cushion(k, "ab.blue", 0.50, 0.34, 0.14), Transform3D(Basis(Vector3(0, 0, 1), -0.5), Vector3(-1.35, 0.78, 0)))
	k.pop()


# 3: a bed of rope under a net
static func _tent(z: Node3D, k: Cd) -> void:
	var T := _at(2, -0.4)
	k.push(T)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis.IDENTITY, Vector3(sx * 0.50, 0, sz * 1.0)))
			k.lathe("wal", PackedVector2Array([v2(0.032, 0.0), v2(0.045, 0.06), v2(0.026, 0.11), v2(0.052, 0.21), v2(0.030, 0.29), v2(0.046, 0.34), v2(0.046, 0.46), v2(0.0, 0.47)]), 12)
			k.ball("bron", Vector3(0, 0.49, 0), 0.03, 8)
			k.pop()
		k.tube("wal", PackedVector3Array([Vector3(sx * 0.50, 0.40, -1.0), Vector3(sx * 0.50, 0.40, 1.0)]), 0.030, 8)
	for sz: float in [-1.0, 1.0]:
		k.tube("wal", PackedVector3Array([Vector3(-0.50, 0.40, sz), Vector3(0.50, 0.40, sz)]), 0.030, 8)
	for j in 17:      # the net, which is knotted aslant
		for s: float in [-1.0, 1.0]:
			var a := v2(-0.5, -1.0 + j * 0.1875 - 1.0)
			var b := a + v2(1.0, 1.0)
			var f0 := clampf((-1.0 - a.y) / 1.0, 0.0, 1.0)
			var f1 := clampf((1.0 - a.y) / 1.0, 0.0, 1.0)
			if f1 <= f0:
				continue
			var p0 := a.lerp(b, f0)
			var p1 := a.lerp(b, f1)
			k.tube("mu.cm", PackedVector3Array([Vector3(p0.x * s, 0.415, p0.y), Vector3((p0.x + p1.x) * 0.5 * s, 0.385, (p0.y + p1.y) * 0.5), Vector3(p1.x * s, 0.415, p1.y)]), 0.009, 4)
	Parts.cloth(k, "ab.gold", 0.9, 1.15, 8, 8, func(u: float, v: float) -> Vector3: return Vector3((u - 0.5) * 1.16, 0.432 - 0.20 * pow(absf(u - 0.5) * 2.0, 8.0), lerpf(-0.08, 1.02, v)), true, true)
	k.put(Parts.bolster(k, "mu.cm", 0.11, 0.66), Transform3D(Basis.IDENTITY, Vector3(0, 0.53, -0.80)))
	k.sol_box(-0.5, 0.0, -1.0, 0.5, 0.43, 1.0)
	# four thin posts and a frame; the net lies over that and falls to the grass on three sides. On the fourth it is put back, half to each post
	const TOP := 2.12
	var at := [v2(-0.56, -1.06), v2(0.56, -1.06), v2(0.56, 1.06), v2(-0.56, 1.06)]
	for j in 4:
		var a: Vector2 = at[j]
		var b: Vector2 = at[(j + 1) % 4]
		k.tube("wal.o", PackedVector3Array([Vector3(a.x, -0.2, a.y), Vector3(a.x, 1.0, a.y), Vector3(a.x, TOP + 0.03, a.y)]), [0.020, 0.018, 0.015], 8, true)
		k.tube("wal.o", PackedVector3Array([Vector3(a.x, TOP, a.y), Vector3(b.x, TOP, b.y)]), 0.013, 6)
		var d := (b - a).normalized()
		var n := v2(d.y, -d.x)      # (outward)
		var L := a.distance_to(b)
		if j != 1:
			Parts.cloth(k, "gauz", L, TOP + 0.06, int(L * 26.0), 9, func(u: float, v: float) -> Vector3:
				var out := 0.020 + (0.012 + 0.030 * v) * sin(u * L * 15.0 + 2.0 * v) + 0.02 * v * sin(u * 5.0 + j)
				return Vector3(a.x + d.x * L * u + n.x * out, TOP + 0.02 - (TOP + 0.04) * v, a.y + d.y * L * u + n.y * out), true, false)
			continue
		for s: float in [0.0, 1.0]:
			var c := a if s == 0.0 else b
			var e := d if s == 0.0 else -d
			Parts.cloth(k, "gauz", L * 0.5, TOP + 0.06, 30, 16, func(u: float, v: float) -> Vector3:
				var g := lerpf(1.0, 0.11, smoothstep(0.0, 0.52, v)) if v < 0.52 else lerpf(0.11, 0.24, smoothstep(0.52, 1.0, v))
				var out := 0.018 + (0.010 + 0.034 * (1.0 - g)) * sin(u * 34.0)
				var p := c + e * (L * 0.5 * u * g + 0.01) + n * out
				return Vector3(p.x, TOP + 0.02 - (TOP + 0.04) * v - 0.10 * u * sin(PI * clampf(v / 0.52, 0.0, 1.0)), p.y), true, false)
			var w := c + e * 0.05 + n * 0.02
			k.tube("mu.cm", PackedVector3Array([Vector3(c.x, 1.06, c.y) - Vector3(n.x, 0, n.y) * 0.02, Vector3(w.x + e.x * 0.05, 1.00, w.y + e.y * 0.05) + Vector3(n.x, 0, n.y) * 0.05, Vector3(c.x, 1.04, c.y) + Vector3(n.x, 0, n.y) * 0.03]), 0.008, 5)
	Parts.cloth(k, "gauz", 1.12, 2.12, 8, 14, func(u: float, v: float) -> Vector3: return Vector3((u - 0.5) * 1.14, TOP + 0.022 - 0.05 * sin(PI * u) * sin(PI * v), (v - 0.5) * 2.14), true, false)
	k.pop()


# 4: a nest, on what is left of the largest of them all
static func _nest(z: Node3D, k: Cd) -> void:
	var T := _at(3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	k.push(T)
	var f := func(a: float, y: float) -> float: return 2.05 * (1.0 + 0.10 * exp(-maxf(y, 0.0) / 0.5)) * (1.0 + 0.045 * cos(7.0 * a + 1.0) + 0.02 * cos(15.0 * a))
	Garden.trunk(k, "bark.r", f, [-0.2, 0.0, 0.2, 0.5, 0.8, 1.08, 1.15], {"seg": 72})
	var top := PackedVector2Array()
	for j in 72:
		top.append(v2(cos(TAU * j / 72.0), sin(TAU * j / 72.0)) * float(f.call(TAU * j / 72.0, 1.15)))
	k.push(Transform3D(Basis.from_scale(Vector3(4.3, 1, 4.3)), Vector3.ZERO))      # (its rings once across)
	var small := PackedVector2Array()
	for q in top:
		small.append(q / 4.3)
	k.flat("endg", small, 1.15, true, v2(0.5, 0.5))
	k.pop()
	k.sol_cyl(Vector3.ZERO, 2.05, 1.15)
	for j in 5:      # five steps cut out of its own wood, up the side one comes from
		var a := 0.85 + 0.27 * j
		k.push(Transform3D(Basis(Vector3.UP, -a), Vector3.ZERO))
		k.bx("gnarl", 1.86, -0.1, -0.30, 2.62, 0.22 + 0.205 * j, 0.30, 0.02, "b")
		k.pop()
	for j in 5:
		var a0 := 0.72 + 0.27 * j
		var pts := PackedVector3Array()
		for a: float in [a0, a0 + 0.27]:
			for r: float in [1.9, 2.62]:
				pts.append(Vector3(cos(a) * r, 0.14 + 0.205 * (a - 0.72) / 0.27 * 0.98, sin(a) * r))
				pts.append(Vector3(cos(a) * r, -0.2, sin(a) * r))
		k.sol_hull(pts)
	# the nest: whoever weaves it anew each spring uses what the storms brought down, and a thread of every colour
	for j in 150:
		var a := rng.randf() * TAU
		var L := rng.randf_range(0.8, 1.9)
		var h := rng.randf()
		var r := lerpf(1.42, 1.72, h) + rng.randf_range(-0.14, 0.14)
		var tilt := rng.randf_range(-0.16, 0.16)
		var pts := PackedVector3Array()
		for i in 7:
			var b := a + L * (i / 6.0 - 0.5)
			var rr := r + 0.05 * sin(i * 2.1 + j)
			var gate := smoothstep(0.55, 0.15, absf(angle_difference(b, 2.05)))
			pts.append(Vector3(cos(b) * rr, 1.20 + (0.66 * h + tilt * (i / 6.0 - 0.5)) * (1.0 - 0.85 * gate) + 0.03 * sin(i * 1.3 + j), sin(b) * rr))
		k.tube(["bark.r", "gnarl", "bark.r", "gnarl.d", "bark.o"][j % 5] if j % 11 != 0 else ["wo.#9c3a22", "wo.#c09a36", "wo.#2c6a74", "wo.#5c3c76"][j % 4], pts, rng.randf_range(0.012, 0.030) if j % 11 != 0 else 0.012, 5, true)
	k.lathe("rp.cm", PackedVector2Array([v2(1.52, 1.17), v2(1.40, 1.36), v2(1.10, 1.30), v2(0.0, 1.24)]), 36)
	for j in 16:
		var a := TAU * j / 16.0
		if absf(angle_difference(a, 2.05)) > 0.5:
			k.cols.append({"k": "box", "xf": k.xf * Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 1.6, 1.48, sin(a) * 1.6)), "size": Vector3(0.40, 0.66, 0.66)})
	for q: Array in [[-0.55, -0.35, 0.2], [-0.15, -0.72, 1.4], [0.35, -0.55, 2.2]]:
		k.push(Transform3D(Basis(Vector3(0, 0, 1), 1.2) * Basis(Vector3.UP, q[2]), Vector3(q[0], 1.42, q[1])))
		k.ball("alab", Vector3.ZERO, 0.17, 18, 1.35)
		k.pop()
	k.put(Parts.cushion(k, "ab.green", 0.62, 0.62, 0.20), Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.55, 1.28, 0.35)))
	k.put(Parts.cushion(k, "ab.gold", 0.50, 0.50, 0.17), Transform3D(Basis(Vector3.UP, 1.1), Vector3(-0.30, 1.27, 0.65)))
	k.pop()


# 5: a bed that swings
static func _swing(z: Node3D, k: Cd) -> void:
	var T := _at(4, 0.65)
	const H := 3.9
	k.push(T)
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			k.tube("bark.r", PackedVector3Array([Vector3(s * 2.15, -0.4, t * 1.55), Vector3(s * 1.95, H + 0.35, t * -0.12)]), [0.13, 0.09], 10, true)
		k.lathe_z("bron", Vector3(s * 1.97, H + 0.02, 0.14), 0.16, 0.03, 16)
		k.sol_hull(PackedVector3Array([Vector3(s * 2.0, 0, -1.7), Vector3(s * 2.3, 0, -1.7), Vector3(s * 2.0, 0, 1.7), Vector3(s * 2.3, 0, 1.7), Vector3(s * 1.9, H, -0.1), Vector3(s * 2.1, H, 0.1)]))
	k.tube("bark.r", PackedVector3Array([Vector3(-2.5, H + 0.12, 0), Vector3(2.5, H + 0.12, 0)]), 0.12, 12, true)
	k.pop()
	var q := Cd.new()      # the bed, drawn from the beam it hangs from
	q.bx("wal", -1.18, -H + 0.44, -0.64, 1.18, -H + 0.56, 0.64, 0.02)
	q.bx("wo.#7a2c22", -1.13, -H + 0.56, -0.59, 1.13, -H + 0.70, 0.59, 0.05, "b")
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			q.tube("mu.cm", PackedVector3Array([Vector3(s * 1.10, -H + 0.50, t * 0.56), Vector3(s * 1.45, -0.02, t * 0.05)]), 0.018, 6)
			q.ball("bron", Vector3(s * 1.10, -H + 0.62, t * 0.56), 0.05, 10)
		q.put(Parts.bolster(q, "ab.blue", 0.13, 0.95), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 1.0, -H + 0.83, 0)))
		q.quad("wal", Vector3(-1.18, -H + 0.56, s * 0.64), Vector3(1.18, -H + 0.56, s * 0.64), Vector3(1.18, -H + 0.60, s * 0.64), Vector3(-1.18, -H + 0.60, s * 0.64), Vector3(0, 0, s))
	for w: Array in [[-0.55, -0.30, 0.3, "ab.gold"], [0.05, -0.34, -0.2, "rd.sea"], [0.6, -0.28, 0.5, "ab.red"]]:
		q.put(Parts.cushion(q, w[3], 0.5, 0.5, 0.16), Transform3D(Basis(Vector3.UP, w[2]) * Basis(Vector3(1, 0, 0), 0.5), Vector3(w[0], -H + 0.82, w[1])))
	var n: Node3D = z.mover("SwingBed", q, T * Transform3D(Basis.IDENTITY, Vector3(0, H, 0)))
	var rest := n.transform
	var t := [0.0]
	z.tick(func(dt: float) -> void:
		t[0] = float(t[0]) + dt
		n.transform = rest * Transform3D(Basis(Vector3.RIGHT, 0.035 * sin(float(t[0]) * 1.58)), Vector3.ZERO))
	k.push(T)
	k.sol_box(-1.18, 0.35, -0.64, 1.18, 0.62, 0.64)
	k.pop()


# 6: a stone that three people have lain in for so long that it has taken their shape
static func _stone(z: Node3D, k: Cd) -> void:
	var T := _at(5, 0.25)
	const A := 2.7
	const B := 1.75
	var beds := [[-1.15, 0.05, 1.05, 0.52, 0.34], [0.42, 0.12, 0.80, 0.27, 0.22], [1.45, 0.30, 0.42, 0.18, 0.15]]      # middle, half its length, half its breadth, how deep
	var f := func(x: float, w: float) -> float:
		var e := 1.0 - pow(absf(x) / A, 2.6) - pow(absf(w) / B, 2.6)
		var y := 0.86 * pow(maxf(e, 0.0), 0.42) - 0.18
		for q: Array in beds:
			var p := v2(x - float(q[0]), w - float(q[1]))
			var d := v2(p.x, maxf(0.0, absf(p.y) - float(q[2]) + float(q[3]))).length() / float(q[3])
			var head := v2(p.x, p.y + float(q[2]) + float(q[3]) * 0.35).length() / (float(q[3]) * 0.62)
			y -= float(q[4]) * (1.0 - smoothstep(0.35, 1.25, d)) + float(q[4]) * 0.42 * (1.0 - smoothstep(0.3, 1.2, head))
		return y
	k.push(T)
	var rows: Array = []
	for j in 41:
		var row := PackedVector3Array()
		for i in 57:
			var u := i / 28.0 - 1.0
			var v := j / 20.0 - 1.0
			var x := u * sqrt(1.0 - 0.46 * v * v) * A * 1.06      # (the square of the sheet drawn in to a round)
			var w := v * sqrt(1.0 - 0.46 * u * u) * B * 1.06
			row.append(Vector3(x, f.call(x, w), w))
		rows.append(row)
	k.sheet("boul", rows, false, -1.0)
	var pts := PackedVector3Array()
	for j in 14:
		var a := TAU * j / 14.0
		pts.append(Vector3(cos(a) * A * 0.92, 0.0, sin(a) * B * 0.92))
		pts.append(Vector3(cos(a) * A * 0.78, 0.48, sin(a) * B * 0.78))
	k.sol_hull(pts)
	k.put(Parts.cushion(k, "ab.red", 0.42, 0.30, 0.11), Transform3D(Basis(Vector3.UP, 0.1), Vector3(-1.15, 0.50, -0.95)))
	k.pop()


# 7: one that fell; one can lie in it, as in a ship
static func _log(z: Node3D, k: Cd) -> void:
	var T := Transform3D(Basis(Vector3.UP, -PI * 0.25), Vector3(LAWNS[6][0] + 1.4, 0.0, LAWNS[6][1] + 1.6))
	const L := 10.4
	const UP := 1.36
	var out := func(a: float, y: float) -> float:
		var u := y / L
		return (1.78 - 0.28 * u) * (1.0 + 0.045 * cos(6.0 * a + 1.2 * u) + 0.022 * cos(14.0 * a - 2.0 * u) + 0.012 * cos(27.0 * a) + 0.03 * exp(-y / 0.7))
	var inn := func(a: float, y: float) -> float: return (1.42 - 0.12 * y / L) * (1.0 + 0.012 * cos(5.0 * a + y))
	# (the trunk's own axis lies along x; its angle 0 looks down, a quarter turn to one side, half a turn up)
	var eye := func(y: float, r: float) -> Array: return [r, y - r * 1.25, y + r * 1.25]
	var gaps: Array = [[PI * 0.5 + 0.25, [eye.call(2.3, 0.26), eye.call(5.2, 0.34), eye.call(8.1, 0.24)]], [PI - 0.15, [[0.42, 1.0, 3.9], [0.30, 6.0, 8.8]]], [PI * 1.5 - 0.30, [eye.call(3.7, 0.30), eye.call(6.8, 0.26)]]]
	k.push(T)
	k.push(Transform3D(Basis(Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)), Vector3(-L * 0.5, UP, 0)))
	var ys: Array = []
	for j in 61:
		ys.append(L * j / 60.0)
	Garden.trunk(k, "bark.o", out, ys, {"gaps": gaps, "inn": inn, "seg": 72})
	for e in 2:      # its two ends: the ring of its own wood
		var y := L * e
		var wide := PackedVector3Array()
		var thin := PackedVector3Array()
		for c in 49:
			var a := TAU * c / 48.0
			wide.append(Vector3(cos(a), 0, sin(a)) * float(out.call(a, y)) + Vector3(0, y, 0))
			thin.append(Vector3(cos(a), 0, sin(a)) * float(inn.call(a, y)) + Vector3(0, y, 0))
		k.sheet("gnarl", [wide, thin], true, -1.0 if e == 1 else 1.0)
	k.pop()
	# a floor of needles in it, and a bed at the far end
	k.flat("needl", Cd.rect2(-L * 0.5, -0.98, L * 0.5, 0.98), 0.36)
	k.sol_box(-L * 0.5, -0.2, -1.0, L * 0.5, 0.36, 1.0)
	for s: float in [-1.0, 1.0]:
		for q in 10:      # a way up to it of round poles laid side by side
			var t := (q + 0.5) / 10.0
			var x := s * lerpf(L * 0.5 + 1.75, L * 0.5 + 0.02, t)
			var hw := 0.72 + 0.05 * sin(q * 2.7)
			k.tube("bark.r", PackedVector3Array([Vector3(x, lerpf(-0.02, 0.28, t), -hw), Vector3(x, lerpf(-0.02, 0.28, t) + 0.006, 0.0), Vector3(x, lerpf(-0.02, 0.28, t), hw)]), 0.088, 9, true)
		k.sol_hull(PackedVector3Array([Vector3(s * L * 0.5, 0.36, -1.0), Vector3(s * L * 0.5, 0.36, 1.0), Vector3(s * L * 0.5, -0.2, -1.0), Vector3(s * L * 0.5, -0.2, 1.0), Vector3(s * (L * 0.5 + 1.8), 0.04, -0.8), Vector3(s * (L * 0.5 + 1.8), 0.04, 0.8), Vector3(s * (L * 0.5 + 1.8), -0.2, -0.8), Vector3(s * (L * 0.5 + 1.8), -0.2, 0.8)]))
		k.sol_hull(PackedVector3Array([Vector3(-L * 0.5, 0, s * 1.05), Vector3(L * 0.5, 0, s * 1.05), Vector3(-L * 0.5, 0, s * 1.6), Vector3(L * 0.5, 0, s * 1.6), Vector3(-L * 0.5, 2.0, s * 1.35), Vector3(L * 0.5, 2.0, s * 1.35), Vector3(-L * 0.5, 2.0, s * 1.55), Vector3(L * 0.5, 2.0, s * 1.55)]))
	k.bx("wo.#4a4650", 1.6, 0.37, -0.58, 3.9, 0.55, 0.58, 0.06, "b")
	Parts.cloth(k, "ab.blue", 1.3, 1.5, 8, 10, func(u: float, v: float) -> Vector3: return Vector3(lerpf(1.55, 3.0, v), 0.565 - 0.17 * pow(absf(u - 0.5) * 2.0, 9.0), (u - 0.5) * 1.24), true, true)
	k.put(Parts.bolster(k, "ab.red", 0.12, 0.86), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(3.62, 0.68, 0)))
	k.put(Parts.stand_lamp(k, 0.34, "g.amber", "bron"), Transform3D(Basis.IDENTITY, Vector3(4.25, 0.36, 0.55)))
	k.put(Parts.cup(k, "cu.#54402f", 0.07), Transform3D(Basis.IDENTITY, Vector3(4.15, 0.36, -0.45)))
	z.omni((k.xf as Transform3D) * Vector3(4.2, 1.2, 0.3), WARM, 0.55, 4.5, {"nogi": true})
	for q: Array in [[-3.2, 1.0, 0.5], [-0.4, 1.0, 0.9], [2.6, 1.0, 0.7], [-1.9, -1.0, 0.6], [4.2, -1.0, 0.9]]:
		k.put(Garden.bracket(k), Transform3D(Basis(Vector3.UP, 0.0 if q[1] > 0.0 else PI).scaled(Vector3.ONE * 1.5), Vector3(q[0], q[2], float(q[1]) * 1.60)))
	k.pop()
	z.thing({"id": "forest.log", "p": T * Vector3(-L * 0.5, 1.5, 0), "kind": "look", "reach": 2.6})


# ------------------------------------------------------------------ the brook, which goes to the wall of lamps on a wall of its own
static func _leat(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	const W := 0.70      # the water's height
	var f := Flow.new()
	for l: Array in [LEAT, LEAT2]:
		var line := Garden.snake(l, 0.5)
		k.sweep("poly", line, PackedVector2Array([v2(0.62, -0.5), v2(0.56, W - 0.02), v2(0.52, W + 0.10)]), 0.0, {"caps": false})
		k.sweep("poly", line, PackedVector2Array([v2(-0.52, W + 0.10), v2(-0.56, W - 0.02), v2(-0.62, -0.5)]), 0.0, {"caps": false})
		for s: float in [-1.0, 1.0]:
			k.sweep("velm", line, PackedVector2Array([v2(0.55, W + 0.02), v2(0.50, W + 0.13), v2(0.33, W + 0.13), v2(0.25, W + 0.05)] if s > 0.0 else [v2(-0.25, W + 0.05), v2(-0.33, W + 0.13), v2(-0.50, W + 0.13), v2(-0.55, W + 0.02)]), 0.0, {"caps": false})
		k.sweep("wetr", line, PackedVector2Array([v2(0.26, W + 0.08), v2(0.25, W - 0.24), v2(-0.25, W - 0.24), v2(-0.26, W + 0.08)]), 0.0, {"caps": false})
		Flow.ribbon(k, "wa.brook", line, 0.52, W)
		var L := Garden.long(line)
		for j in int(L / 0.17):
			var q := Garden.along(line, (j + 0.5) * 0.17)
			var d: Vector2 = q[1]
			var s := 1.0 if rng.randf() < 0.5 else -1.0
			var p: Vector2 = (q[0] as Vector2) + v2(-d.y, d.x) * s * rng.randf_range(0.36, 0.56)
			if rng.randf() < 0.55:
				g.put(["fern", "clover", "tea", "fern"][rng.randi() % 4], Vector3(p.x, W + 0.10 - 0.3 * maxf(0.0, p.distance_to(q[0]) - 0.48), p.y), INF, rng.randf_range(0.45, 0.8))
			if rng.randf() < 0.22:
				g.put("rac.wh" if rng.randf() < 0.12 else "curtain2", Vector3(p.x, W + 0.04, p.y) + Vector3(-d.y, 0, d.x) * s * 0.10, INF, rng.randf_range(0.25, 0.42))
		for j in ceili(L / 1.5):      # (a wall, to whoever walks into it)
			var a: Vector2 = Garden.along(line, minf(L, j * 1.5))[0]
			var b: Vector2 = Garden.along(line, minf(L, (j + 1) * 1.5))[0]
			if a.distance_to(b) < 0.05:
				continue
			k.push(Transform3D(Basis(Vector3((b - a).normalized().x, 0, (b - a).normalized().y), Vector3.UP, Vector3(-(b - a).normalized().y, 0, (b - a).normalized().x)), Vector3(a.x, 0, a.y)))
			k.sol_box(-0.08, -0.3, -0.56, a.distance_to(b) + 0.08, W + 0.12, 0.56)
			k.pop()
	# where the way crosses, it goes down one stone box and comes up in the other: nobody has to lift their feet
	for q: Array in [[LEAT[-1], "wa.swirl", 0.0], [LEAT2[0], "wa.still", 1.0]]:
		var c: Vector2 = q[0]
		var way: float = -0.35 if q[2] == 0.0 else 0.35
		k.push(Transform3D(Basis(Vector3.UP, 0.12), Vector3(c.x, 0, c.y + way)))
		k.prism("poly", Cd.rect2(-0.78, -0.78, 0.78, 0.78), -0.4, W + 0.10, {"top": false, "bot": false})
		for pc: PackedVector2Array in Rooms.cut(Cd.rect2(-0.84, -0.84, 0.84, 0.84), [Cd.ring(24, 0.50)]):
			k.prism("cal", pc, W + 0.08, W + 0.20)
		k.lathe("wetr", PackedVector2Array([v2(0.50, W - 0.5), v2(0.50, W + 0.20)]), 24, 0.0, TAU, true)
		if q[2] == 0.0:
			k.lathe("wa.swirl", PackedVector2Array([v2(0.50, W + 0.0), v2(0.30, W - 0.06), v2(0.13, W - 0.22), v2(0.06, W - 0.45)]), 28)
		else:
			k.lathe("wa.still", PackedVector2Array([v2(0.50, W + 0.02), v2(0.22, W + 0.035), v2(0.0, W + 0.07)]), 28)
			f.jet(Vector3(0, W + 0.02, 0), 0.10, W - 0.02, {"r": 0.13, "n": 10, "wide": 0.5})
		k.sol_box(-0.8, -0.3, -0.8, 0.8, W + 0.20, 0.8)
		k.pop()
	z.thing({"id": "forest.siphon", "p": Vector3(LEAT2[0].x, 1.0, LEAT2[0].y), "kind": "look", "reach": 2.4})
	z.thing({"id": "forest.leat", "p": Vector3(12.3, 1.0, 3.0), "kind": "look", "reach": 2.0})


# ------------------------------------------------------------------ the trees, and what lies under them
static func _wood(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	var leat := Garden.Near.new(Rect2(X0, Z0, X1 - X0, Z1 - Z0), 0.5)
	leat.add(Garden.snake(LEAT, 0.8), 5.0)
	leat.add(Garden.snake(LEAT2, 0.8), 5.0)
	var stand: Array = []
	for q: Array in GIANTS:
		stand.append([v2(q[0], q[1]), float(q[2]) + 2.2])
	stand.append([v2(LAWNS[6][0] + 1.4, LAWNS[6][1] + 1.6) + v2(4.0, 4.0), 2.6])
	stand.append([v2(LAWNS[6][0] + 1.4, LAWNS[6][1] + 1.6) - v2(4.0, 4.0), 2.6])
	var n := 0
	for j in 2600:
		if n >= 62:
			break
		var p := v2(rng.randf_range(X0 + 1.5, X1 - 1.0), rng.randf_range(Z0 + 1.6, Z1 - 0.5))
		if _off(p.x, p.y) < 0.75 or leat.at(p.x, p.y) < 1.5 or _house(p.x, p.y) < 4.2:
			continue
		var ok := true
		for q: Array in stand:
			ok = ok and p.distance_to(q[0]) > float(q[1]) + 1.5
		if not ok:
			continue
		stand.append([p, 1.9])
		n += 1
		var y := ground(p.x, p.y)
		var kind: String = "redwood" if rng.randf() < 0.86 else ["cedar.s", "arbutus", "larch"][rng.randi() % 3]
		var s := rng.randf_range(0.75, 1.25)
		g.put(kind, Vector3(p.x, y - 0.15, p.y), INF, s if kind == "redwood" else s * 0.95)
		if kind == "redwood" and rng.randf() < 0.5:
			_roots(k, p, 0.62 * s, 200 + j % 50)
	# ferns, in drifts; elsewhere the needles lie bare. In the dark, small white things
	var ns := FastNoiseLite.new()
	ns.seed = 5
	ns.frequency = 0.075
	Garden.field(z, Rect2(X0 + 0.5, Z0 + 0.4, X1 - X0 - 1.0, Z1 - Z0 - 0.8), 0.62, func(x: float, w: float) -> Variant:
		var d := _off(x, w)
		if d < 0.05 or leat.at(x, w) < 0.75 or _house(x, w) < 0.4:
			return ""
		var u := ns.get_noise_2d(x, w) + rng.randf_range(-0.10, 0.10)
		if rng.randf() < (0.030 if u > 0.27 else 0.0012):      # (in rings of their own, where the ferns are thickest)
			return ["ghost", rng.randf_range(0.45, 0.95)]
		if u > 0.02:
			return ["fern" if rng.randf() < 0.86 else "ferng", rng.randf_range(0.75, 1.45)]
		if u > -0.10 and rng.randf() < 0.55:
			return ["fern", rng.randf_range(0.4, 0.7)]
		if u < -0.30 and rng.randf() < 0.35:
			return ["clover", 1.3]
		if rng.randf() < 0.05:
			return ["cup.wh", 0.6]
		return "", ground)
	# what has come down
	for q: Array in [[-24.0, -5.0, 0.5, 5.2, 0.36], [-40.0, -8.6, 2.2, 4.4, 0.30], [13.8, -15.4, 1.1, 3.2, 0.24], [21.8, 17.8, 2.6, 4.8, 0.40], [-8.8, -26.8, 0.15, 5.0, 0.33], [40.6, -3.4, 1.3, 3.6, 0.28], [-44.0, 8.4, 1.0, 4.6, 0.38], [19.0, 32.0, 0.1, 5.4, 0.42]]:
		var y := ground(q[0], q[1])
		k.push(Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], y + float(q[4]) * 0.62, q[1])))
		var r: float = q[4]
		var h: float = float(q[3]) * 0.5
		k.tube("bark.o", PackedVector3Array([Vector3(-h, 0, 0), Vector3(-h * 0.3, 0.03, 0.05), Vector3(h * 0.4, 0.0, -0.04), Vector3(h, -0.03, 0)]), [r, r * 0.95, r * 0.86, r * 0.78], 14)
		for s: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis(Vector3(0, 0, -s), Vector3.UP, Vector3(s, 0, 0)), Vector3(s * h, 0.0 if s < 0.0 else -0.03, 0)))
			k.lathe_z("gnarl", Vector3.ZERO, r if s < 0.0 else r * 0.78, 0.004, 14)
			k.pop()
		k.put(Garden.bracket(k), Transform3D(Basis.IDENTITY, Vector3(h * 0.2, -0.1, r * 0.86)))
		k.sol_box(-h, -r, -r * 0.8, h, r * 0.8, r * 0.8)
		k.pop()
		for i in 7:
			var a := rng.randf_range(-1.0, 1.0)
			g.put("fern", Vector3(float(q[0]) + cos(float(q[2])) * a * h, y + rng.randf_range(0.0, 0.1), float(q[1]) - sin(float(q[2])) * a * h + 0.5 * (1.0 if i % 2 == 0 else -1.0)), INF, 0.8)
	for j in 70:
		var p := v2(rng.randf_range(X0 + 1.0, X1 - 1.0), rng.randf_range(Z0 + 0.8, Z1 - 0.5))
		if _off(p.x, p.y) < 0.5 or leat.at(p.x, p.y) < 1.2:
			continue
		var s := rng.randf_range(0.5, 1.7) if j % 5 != 0 else rng.randf_range(1.8, 2.6)
		k.put(Garden.boulder(k, j), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.7, 1.0), s)), Vector3(p.x, ground(p.x, p.y) + 0.02, p.y)))
		if s > 1.0:
			k.sol_cyl(Vector3(p.x, ground(p.x, p.y) - 0.1, p.y), 0.42 * s, 0.36 * s)
			for i in 5:
				g.put("fern" if i % 2 == 0 else "clover", Vector3(p.x + rng.randf_range(-0.3, 0.3) * s, ground(p.x, p.y) + 0.33 * s, p.y + rng.randf_range(-0.25, 0.25) * s), INF, 0.55)


# ------------------------------------------------------------------ the walls behind it: midnight blue, so that they are not there
static func _walls(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	var a := v2(X0 - 5.4, Z0)
	var b := v2(X1 + 2.0, Z0)
	var ops: Array = [{"s": 28.0 - a.x, "w": 3.0, "h": 3.4, "head": "persian", "n": 14, "orders": [[0.10, -0.05, "cu.#55514a"], [0.30, 0.10, "zel.t"], [0.05, 0.04, "bron"]], "rev": "pt.#23261f", "deep": 0.10, "sill": ""},
		{"s": 0.0 - a.x, "y": 0.96, "w": 0.84, "h": 0.60, "head": "round", "n": 8, "orders": [[0.16, 0.06, "cu.#55514a"]], "rev": "cu.bk", "deep": 0.6, "fill": "cu.bk", "fill_d": 0.6, "pic": false, "sill": ""}]
	k.wall2(a, b, v2(0, 0), -0.4, 3.7, ops, [[-0.4, 0.75, "poly", 0.07], [0.75, 3.45, "pt.#3a4036"], [3.45, 3.7, "cu.#55514a", 0.04]], {"t": 0.6})
	var c := v2(X0, Z1 + 2.0)
	var d := v2(X0, Z0)
	k.wall2(c, d, v2(0, 0), -0.4, 3.7, [{"s": (Z1 + 2.0) + 2.0, "w": 3.0, "h": 3.3, "head": "persian", "n": 14, "orders": [[0.10, -0.05, "cu.#55514a"], [0.30, 0.10, "zel.t"], [0.05, 0.04, "bron"]], "rev": "pt.#23261f", "deep": 5.4, "sill": ""}], [[-0.4, 0.75, "poly", 0.07], [0.75, 3.45, "pt.#3a4036"], [3.45, 3.7, "cu.#55514a", 0.04]], {"t": 0.6})
	k.flat("cu.cm", Cd.rect2(X0 - 5.5, -3.5, X0 + 0.1, -0.5), 0.02)
	k.flat("clay", Cd.rect2(X0 - 5.4, Z0, X0 + 0.1, Z1 + 2.0), 3.72)
	k.sol_box(X0 - 5.4, -0.4, Z0, X0 - 0.5, 3.7, -3.55)
	k.sol_box(X0 - 5.4, -0.4, -0.45, X0 - 0.5, 3.7, Z1 + 2.0)
	k.sol_box(X0 - 5.4, 3.3, -3.6, X0 - 0.5, 3.7, -0.4)
	for q: Array in [[Cd.wall_frame(a, b, v2(0, 0), 0.0), a.distance_to(b), 28.0 - a.x], [Cd.wall_frame(c, d, v2(0, 0), 0.0), c.distance_to(d), Z1 + 4.0]]:
		var fr: Transform3D = q[0]
		var L: float = q[1]
		for j in int(L / 0.30):
			var x := (j + rng.randf()) * 0.30
			if absf(x - float(q[2])) < 2.2:
				continue
			if rng.randf() < 0.8:
				g.put("curtain" if rng.randf() < 0.6 else "curtain2", fr * Vector3(x, 3.66 - 0.5 * rng.randf(), 0.10), INF, rng.randf_range(0.7, 1.3))
		var x0 := 3.0
		while x0 < L - 2.0:
			if absf(x0 - float(q[2])) > 3.4:
				var h := rng.randf_range(1.6, 3.2)
				g.climb(fr, PackedVector2Array([v2(x0, 0.0), v2(x0 + rng.randf_range(-0.4, 0.4), h * 0.5), v2(x0 + rng.randf_range(-0.6, 0.6), h)]), rng.randf_range(0.6, 1.1), "fern", {"share": 0.25, "s": 0.9})
			x0 += rng.randf_range(3.2, 5.5)
	z.omni(Vector3(X0 - 2.7, 2.4, -2.0), WARM, 0.7, 5.0, EVE)
	# the flags: from the ancients over the forecourt to the house of the wheel
	for q: Array in [[Vector3(-11.5, 9.0, -17.2), Vector3(-6.5, 7.0, -9.9)], [Vector3(5.2, 9.4, -17.2), Vector3(-1.5, 7.0, -9.9)], [Vector3(-15.8, 8.0, -7.0), Vector3(-9.6, 7.0, -9.95)], [Vector3(8.0, 8.0, -7.0), Vector3(1.6, 7.0, -9.95)], [Vector3(-11.5, 6.4, -17.2), Vector3(5.2, 6.8, -17.2)]]:
		Garden.flags(k, q[0], q[1], 0.75)
