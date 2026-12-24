extends RefCounted
## THE NIGHT GARDEN (2026-12-24), to be walked before dawn. *The shadow of the dome of pleasure floated midway on the waves; where was heard the mingled
## measure from the fountain and the caves.* No colour grows here: black stone, white flowers, silver leaves, and a sheet of black water with the Dome in it,
## the right way up and the other. One image: four and twenty moons along the bank. One light: theirs.
## The giant never moves in this sky; it only waxes and wanes, once a day, so it is a clock for whoever cannot sleep. Each of the stones shows its face at one
## hour, worked out for the equinox; one looks from the sky to the stones until one has found the one it is. Zone axes: x east, z south, y 0 the garden's
## ground (-1.2 in the world). The Dome stands on its corner here, so half of the garden is laid out on its axes: `own(a, b)` is a place in them.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Twin := preload("res://citadel/cd_twin.gd")
const Q := 0.70710678
const DOME := Vector2(-14, 10)
const OWN := Transform3D(Vector3(Q, 0, Q), Vector3(0, 1, 0), Vector3(-Q, 0, Q), Vector3(-14, 0, 10))
const COOL := Color(0.78, 0.88, 1.0)
const EVE := {"role": "eve", "by": 0.0, "nogi": true}
# (in the Dome's axes) the pool, and the swelling of the chequer
const P0 := Vector2(-9.0, -62.4)
const P1 := Vector2(9.0, -26.9)
const BELLY := Vector2(23.4, -36.4)
const ROUND := 10.6
const HIGH := 1.05


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func own(a: float, b: float) -> Vector2:
	return DOME + v2(a - b, a + b) * Q


static func from_own(l: PackedVector2Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for p in l:
		o.append(own(p.x, p.y))
	return o


static func to_own(p: Vector2) -> Vector2:
	var d := p - DOME
	return v2(d.x + d.y, d.y - d.x) * Q


## the ground's height
static func ground(x: float, z: float) -> float:
	var d := to_own(v2(x, z)).distance_to(BELLY) / ROUND
	return 0.0 if d >= 1.0 else HIGH * 0.5 * (1.0 + cos(PI * d))


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	z.set_meta("start", [Vector3(41.0, 0.0, 0.0), 90.0])
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-43.2, -54.2, 42.8, 44.8), [from_own(Cd.rect2(P0.x - 0.3, P0.y - 1.0, P1.x + 0.3, P1.y + 0.3))]):      # (none under the pool)
		k.flat("moss.n", q, -0.03)
	Garden.floor_(z, -43.0, -54.0, 43.0, 46.0, 1.0, ground)
	_pool(z, k)
	_moons(z, k)
	_chequer(z, k)
	_walks(z, k)
	_kiosk(z, k)
	_sand(z, k)
	_tower(z, k)
	_groves(z, k)
	_consorts(z, k)


# ------------------------------------------------------------------ the water
static func _pool(z: Node3D, k: Cd) -> void:
	var r := Cd.rect2(P0.x, P0.y, P1.x, P1.y)
	k.push(OWN)
	k.prism("blk", r, -0.7, 0.36, {"in": true, "top": false, "bot": false})
	var t := 0.62
	for q: Array in [[P0.x - t, P0.y, P0.x, P1.y, 0], [P1.x, P0.y, P1.x + t, P1.y, 0], [P0.x - t, P1.y, P1.x + t, P1.y + t, 1]]:
		var L := float(q[3]) - float(q[1]) if q[4] == 0 else float(q[2]) - float(q[0])
		var n := roundi(L / 1.18)
		for j in n:
			var key := "blk" if j % 2 == 0 else "cal"
			if q[4] == 0:
				k.bx(key, q[0], -0.05, float(q[1]) + L * j / n, q[2], 0.40, float(q[1]) + L * (j + 1) / n, 0.018, "b")
			else:
				k.bx(key, float(q[0]) + L * j / n, -0.05, q[1], float(q[0]) + L * (j + 1) / n, 0.40, q[3], 0.018, "b")
		k.sol_box(q[0], -0.6, q[1], q[2], 0.42, q[3])
	# the far end is a sill: the water goes over it all along, a hand deep, and down a slot
	k.bx("blk", P0.x - t, -0.7, P0.y - 0.42, P1.x + t, -0.075, P0.y, 0.02, "b")
	for s: float in [-1.0, 1.0]:
		k.bx("cal", s * (P1.x + 0.31) - 0.31, -0.05, P0.y - 1.15, s * (P1.x + 0.31) + 0.31, 0.40, P0.y, 0.018, "b")
	k.bx("blk", P0.x - t, -0.75, P0.y - 1.15, P1.x + t, 0.02, P0.y - 0.86, 0.02, "b")
	k.flat("blk", Cd.rect2(P0.x, P0.y - 0.86, P1.x, P0.y - 0.42), -0.62)
	k.sol_box(P0.x, -0.7, P0.y - 0.5, P1.x, 0.30, P0.y + 0.05)      # (nobody walks out over it)
	k.sol_box(P0.x, -0.9, P0.y, P1.x, -0.05, P1.y)
	k.pop()
	var f := Flow.new()
	var edge := PackedVector3Array()
	for j in 37:
		var p := own(lerpf(P0.x, P1.x, j / 36.0), P0.y - 0.40)
		edge.append(Vector3(p.x, -0.055, p.y))
	var w := own(0, -1) - own(0, 0)
	f.sheet(edge, Vector3(w.x, 0.0, w.y) * 0.35, -0.58, {"seg": 5, "dense": 0.8, "air": 0.25, "grain": 1.4})
	f.build(z, "Sill", {"rate": 1.1, "far": 60.0})
	Flow.ribbon(k, "wa.run", PackedVector2Array([own(0, P0.y + 0.4), own(0, P0.y - 0.42)]), 18.0, -0.052)
	var falls: Array = []
	for a: float in [-4.2, 0.0, 4.2]:
		var p := own(a, -27.0)
		falls.append(Vector3(p.x, p.y, 0.55))
	Twin.pool(z, "DomePool", from_own(r), -0.05, falls, ["shells", "land", "walls", "night", "dome"])
	var g: RefCounted = z.grow()
	for q: Array in [[-6.4, -33.0], [-7.2, -35.5], [-5.8, -36.4], [7.0, -48.0], [6.2, -50.6], [7.6, -52.2], [-7.4, -57.0], [-6.0, -58.6]]:      # a few leaves, for scale
		var p := own(q[0], q[1])
		for j in 5:
			g.put("pad", Vector3(p.x + g.rng.randf_range(-1.1, 1.1), -0.045, p.y + g.rng.randf_range(-1.1, 1.1)))
	z.thing({"id": "night.pool", "p": Vector3(own(9.4, -44).x, 0.5, own(9.4, -44).y), "kind": "look", "reach": 2.4})


# ------------------------------------------------------------------ the four and twenty moons
## how the giant is lit at an hour (0..24), as one sees it: how much of it, and which way the bright side looks (x right, y up)
static func phase(h: float) -> Array:
	var a := (h - 12.0) * TAU / 24.0
	var sun := Vector3(-sin(a), 0.508 * cos(a), -0.861 * cos(a))      # (east, up, south; the site's latitude is 59.5 south)
	var g := Vector3(0.6196, 0.3987, -0.6760).normalized()            # (it stands over the north-east, always)
	var up := (Vector3.UP - g * g.y).normalized()
	var right := g.cross(up)
	var t := sun - g * sun.dot(g)
	return [0.5 * (1.0 - sun.normalized().dot(g)), v2(t.dot(right), t.dot(up)).normalized()]


static func _moon(k: Cd, h: int) -> String:
	var nm := "moon_%d" % h
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	# its post, and on that the hour: eight beads to a row
	p.taper("blk", Cd.ring(8, 0.21, Vector2.ZERO, PI / 8), 0.0, Cd.ring(8, 0.17, Vector2.ZERO, PI / 8), 0.10)
	p.taper("blk", Cd.ring(8, 0.11, Vector2.ZERO, PI / 8), 0.10, Cd.ring(8, 0.085, Vector2.ZERO, PI / 8), 0.94, {"top": false, "bot": false})
	p.lathe("silv", PackedVector2Array([v2(0.09, 0.90), v2(0.15, 0.94), v2(0.12, 0.99), v2(0.05, 1.00)]), 16)
	for j in h:
		p.ball("silv", Vector3(-0.0525 + 0.035 * (j % 4), 0.72 - 0.045 * (j / 4), 0.098), 0.013, 6)
	var c := Vector3(0, 1.55, 0)
	var r := 0.56
	p.push(Transform3D(Basis.IDENTITY, c))
	for s: float in [1.0, -1.0]:      # the same face to those on the water and those on the walk
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3.ZERO))
		var q := phase(float(h))
		var f: float = q[0]
		var d: Vector2 = q[1]
		var e := v2(-d.y, d.x)
		var lit := PackedVector2Array()
		var dark := PackedVector2Array()
		for j in 25:
			var a := -PI * 0.5 + PI * j / 24.0
			lit.append((d * cos(a) + e * sin(a)) * r)
			dark.append((-d * cos(a) - e * sin(a)) * r)
		for j in range(23, 0, -1):
			var a := -PI * 0.5 + PI * j / 24.0
			lit.append((-d * (2.0 * f - 1.0) * cos(a) + e * sin(a)) * r)
			dark.append((-d * (2.0 * f - 1.0) * cos(a) - e * sin(a)) * r)
		if f > 0.012:
			p.plate("g.moon", lit, 0.052)
		if f < 0.988:
			p.plate("blk", dark, 0.052)
		p.pop()
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("silv", PackedVector2Array([v2(r - 0.005, 0.052), v2(r + 0.012, 0.066), v2(r + 0.045, 0.05), v2(r + 0.052, 0.0), v2(r + 0.045, -0.05), v2(r + 0.012, -0.066), v2(r - 0.005, -0.052)].map(func(x: Vector2) -> Vector2: return v2(x.x, -x.y))), 40)
	p.pop()
	p.pop()
	p.sol_cyl(Vector3.ZERO, 0.2, 2.1)
	return nm


static func _moons(z: Node3D, k: Cd) -> void:
	for h in 24:
		var p := own(P0.x - 1.02, -28.4 - 1.46 * h)
		k.put(_moon(k, h), Transform3D(OWN.basis * Basis(Vector3.UP, PI * 0.5), Vector3(p.x, 0, p.y)))
		if h % 3 == 1:
			z.omni(Vector3(own(P0.x + 0.4, 0).x, 1.6, 0) + Vector3(p.x - own(P0.x - 1.02, 0).x + own(P0.x - 1.02, 0).x - own(P0.x + 0.4, 0).x, 0, p.y) + Vector3(Q, 0, Q) * 1.4, COOL, 1.6 * float(phase(float(h))[0]) + 0.2, 6.5, EVE)
	z.thing({"id": "night.moons", "p": Vector3(own(P0.x - 2.2, -45).x, 1.5, own(P0.x - 2.2, -45).y), "kind": "read", "reach": 3.6})


# ------------------------------------------------------------------ the chequer that breathes in
static func _bulge(g: Vector2) -> Vector2:
	var r := g.length()
	if r < 1e-4 or r >= ROUND:
		return BELLY + g
	var u := r / ROUND
	return BELLY + g / r * ROUND * (0.62 * sin(u * PI * 0.5) + 0.38 * u)


## black stone and white flowers by turns, and the squares grow toward the middle, and the ground does too. It is a game: one walks on the black
static func _chequer(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var s := 1.72
	var inside := Cd.inset(PackedVector2Array([v2(14.7, -25.2), v2(33.3, -25.2), v2(33.3, -39.4), v2(14.7, -57.2)]), 0.10)
	var at := func(u: float, w: float, lift: float) -> Vector3:
		var p := own(_bulge(v2(u, w) * s).x, _bulge(v2(u, w) * s).y)
		return Vector3(p.x, ground(p.x, p.y) + lift, p.y)
	for i in range(-7, 8):
		for j in range(-14, 9):
			var all := true
			for q: Array in [[0, 0], [1, 0], [1, 1], [0, 1]]:
				if not Geometry2D.is_point_in_polygon(_bulge(v2(i + int(q[0]), j + int(q[1])) * s), inside):
					all = false
			if not all:
				continue
			var black := (i + j) % 2 == 0
			var lift := 0.035 if black else -0.045
			var m := 4
			for a in m:
				for b in m:
					var c0: Vector3 = at.call(i + float(a) / m, j + float(b) / m, lift)
					var c1: Vector3 = at.call(i + float(a + 1) / m, j + float(b) / m, lift)
					var c2: Vector3 = at.call(i + float(a + 1) / m, j + float(b + 1) / m, lift)
					var c3: Vector3 = at.call(i + float(a) / m, j + float(b + 1) / m, lift)
					var n := (c3 - c0).cross(c1 - c0).normalized()
					k.quad("bas" if black else "soil", c0, c1, c2, c3, n if n.y > 0.0 else -n)
			if black:
				for e: Array in [[0, 0, 1, 0], [1, 0, 1, 1], [1, 1, 0, 1], [0, 1, 0, 0]]:
					for a in m:
						var u0 := lerpf(e[0], e[2], float(a) / m)
						var u1 := lerpf(e[0], e[2], float(a + 1) / m)
						var w0 := lerpf(e[1], e[3], float(a) / m)
						var w1 := lerpf(e[1], e[3], float(a + 1) / m)
						var c0: Vector3 = at.call(i + u0, j + w0, 0.035)
						var c1: Vector3 = at.call(i + u1, j + w1, 0.035)
						var d := c1 - c0
						var n := Vector3(d.z, 0, -d.x).normalized()
						k.quad("bas", c0 - Vector3(0, 0.12, 0), c1 - Vector3(0, 0.12, 0), c1, c0, n if n.dot(c0 - (at.call(i + 0.5, j + 0.5, 0.0) as Vector3)) > 0.0 else -n)
			else:
				var wide := (at.call(i + 1.0, j + 0.5, 0.0) as Vector3).distance_to(at.call(i + 0.0, j + 0.5, 0.0))
				var cnt := roundi(wide / 0.185)
				for a in cnt:
					for b in cnt:
						var u := clampf((a + 0.5 + g.rng.randf_range(-0.4, 0.4)) / cnt, 0.06, 0.94)
						var w := clampf((b + 0.5 + g.rng.randf_range(-0.4, 0.4)) / cnt, 0.06, 0.94)
						var p: Vector3 = at.call(i + u, j + w, -0.03)
						g.put("cup.wh" if g.rng.randf() < 0.86 else ("edel" if g.rng.randf() < 0.7 else "silver"), p, INF, 1.0)
	var m0 := own(BELLY.x, BELLY.y)
	z.thing({"id": "night.belly", "p": Vector3(m0.x, HIGH + 0.4, m0.y), "kind": "look", "reach": 5.0})


# ------------------------------------------------------------------ the ways
static func _walks(z: Node3D, k: Cd) -> void:
	var o := {"edge": "blk", "eb": 0.26}
	# from the night iwan to the stair of the black rotunda: the way a litter goes
	var one := Garden.snake([v2(43.4, 0.0), v2(39.4, 0.2), v2(35.0, 4.6), v2(31.0, 12.4), v2(27.0, 21.9)], 0.7)
	Garden.walk(k, one, 3.4, 0.0, "cu.wh", o)
	# on both sides of the pool, and round its end
	Garden.walk(k, from_own(PackedVector2Array([v2(17.4, -23.6), v2(12.7, -28.0), v2(12.7, -65.6)])), 3.2, 0.004, "cu.wh", o)
	Garden.walk(k, from_own(PackedVector2Array([v2(-17.4, -23.6), v2(-12.9, -28.0), v2(-12.9, -65.6)])), 3.0, 0.004, "bas", {"edge": "cal", "eb": 0.26})
	Garden.walk(k, from_own(PackedVector2Array([v2(-11.4, -65.8), v2(11.2, -65.8)])), 3.3, 0.008, "cu.wh", {})
	# from the iwan along the court's wall to the kiosk; from the stair to the arch into the other garden
	Garden.walk(k, Garden.snake([v2(39.6, -1.2), v2(39.8, -12.0), v2(39.2, -24.0), v2(36.4, -32.0), v2(33.4, -35.0)], 0.8), 2.4, -0.004, "cu.wh", o)
	Garden.walk(k, Garden.snake([v2(29.4, 19.6), v2(33.6, 26.0), v2(38.2, 34.0), v2(40.0, 45.0)], 0.7), 2.6, -0.004, "cu.wh", o)
	for q: Array in [[37.4, 4.6], [33.2, 14.0], [36.9, 27.6], [41.6, -14.0], [37.6, -27.6]]:
		Garden.lamp(z, Vector3(q[0], 0, q[1]), 0.95, "g.white", "silv", 0.9, 6.5, COOL)
	for q: Array in [[15.0, -30.5, -0.785], [15.0, -44.0, -0.785], [15.0, -56.4, -0.785]]:      # benches that look over the water
		var p := own(q[0], q[1])
		k.put(Garden.bench(k, 1.9, "cal"), Transform3D(OWN.basis * Basis(Vector3.UP, -PI * 0.5), Vector3(p.x, 0, p.y)))
		z.thing({"id": "night.bench", "p": Vector3(p.x, 0.5, p.y), "kind": "sit", "reach": 1.8})


# ------------------------------------------------------------------ the Mingled Measure
## eight columns at the pool's end. Two trumpets, each as long as a man, come up out of its floor: put your head between them and hear with one ear how the
## fountain in the court draws breath, and with the other how the ice in the caves lets it go
static func _kiosk(z: Node3D, k: Cd) -> void:
	var c := own(0, -73.0)
	var y := 1.0
	k.push(OWN * Transform3D(Basis.IDENTITY, Vector3(0, 0, -73.0)))
	var out := Cd.ring(8, 4.55, Vector2.ZERO, PI / 8)
	k.taper("cal", Cd.ring(8, 4.85, Vector2.ZERO, PI / 8), 0.0, Cd.ring(8, 4.62, Vector2.ZERO, PI / 8), 0.16, {"bot": false})
	for j in 4:
		k.prism(["blk", "cal"][j % 2], out, 0.16 + 0.18 * j, 0.34 + 0.18 * j, {"top": false, "bot": false})
	k.taper("cal", Cd.ring(8, 4.66, Vector2.ZERO, PI / 8), 0.88, Cd.ring(8, 4.66, Vector2.ZERO, PI / 8), y, {"bot": true, "top": false})
	for j in 24:      # its floor: rays again
		var a0 := TAU * j / 24.0
		var a1 := TAU * (j + 1) / 24.0
		for p: PackedVector2Array in Geometry2D.intersect_polygons(PackedVector2Array([v2(0, 0), v2(cos(a0), sin(a0)) * 9.0, v2(cos(a1), sin(a1)) * 9.0]), Cd.ring(8, 4.66, Vector2.ZERO, PI / 8)):
			k.flat(["blk", "cal"][j % 2], p, y)
	k.sol_floor(out, y, 1.0)
	k.put(Parts.kiosk(k, 3.15, 3.3, 8, {"name": "measure", "col": "cal", "face": "cal", "base": 0.02, "gold": "gilt", "dome": ["blk", "cal"], "eave": "blk", "soffit": "nstar", "drum": 0.5, "tall": 1.25, "gores": 16, "twist": true}), Transform3D(Basis(Vector3.UP, 0.0), Vector3(0, y, 0)))
	var rail := PackedVector3Array()
	for j in 8:
		var a := PI / 8 + TAU * j / 8.0
		rail.append(Vector3(cos(a), 0, sin(a)) * 4.4 + Vector3(0, y, 0))
	for j in 8:
		var a := rail[j]
		var b := rail[(j + 1) % 8]
		var m := (a + b) * 0.5
		if m.z > 3.6:      # (the side to the pool is the way in: a rail either side of it)
			var d := (b - a).normalized()
			for q: Array in [[a, m - d * 1.3], [m + d * 1.3, b]]:
				k.parapet("cal", "ja.w", PackedVector3Array(q), 0.92, {"gold": "gilt", "bay": 1.2})
			continue
		k.parapet("cal", "ja.w", PackedVector3Array([a, b]), 0.92, {"gold": "gilt", "bay": 1.8})
	for s: float in [-1.0, 1.0]:      # the trumpets, face to face
		var p0 := Vector3(s * 1.9, y, 0.0)
		k.lathe_at("blk", v2(p0.x, 0), PackedVector2Array([v2(0.30, y), v2(0.30, y + 0.12), v2(0.20, y + 0.18), v2(0.12, y + 0.20)]), 24)
		var pts := PackedVector3Array([p0 + Vector3(0, 0.1, 0), p0 + Vector3(0, 0.6, 0)])
		var rad: Array = [0.055, 0.062]
		for j in 9:
			var a := PI * 0.5 * j / 8.0
			pts.append(p0 + Vector3(-s * 0.56 * (1.0 - cos(a)), 1.10 + 0.56 * sin(a), 0))
			rad.append(0.075 + 0.075 * j / 8.0)
		pts.append(p0 + Vector3(-s * 0.80, 1.66, 0))
		rad.append(0.20)
		k.tube("copr", pts, rad, 18)
		k.push(Transform3D(Basis(Vector3.BACK, s * PI * 0.5), Vector3(p0.x - s * 0.78, y + 1.66, 0)))
		var bell := PackedVector2Array([v2(0.20, 0.0), v2(0.24, 0.16), v2(0.33, 0.30), v2(0.50, 0.40), v2(0.62, 0.43)])
		k.lathe("copr", bell, 32)
		k.lathe("gbeat", bell, 32, 0.0, TAU, true)
		k.lathe("gilt", PackedVector2Array([v2(0.61, 0.41), v2(0.645, 0.43), v2(0.61, 0.455)]), 32)
		k.pop()
		k.sol_cyl(Vector3(p0.x, y, 0), 0.24, 2.0)
	k.pop()
	k.put(Parts.glass_lamp(k, 0.9, 1.4, "g.white", "silv"), Transform3D(Basis.IDENTITY, Vector3(c.x, y + 4.4, c.y)))
	z.omni(Vector3(c.x, y + 3.0, c.y), COOL, 1.8, 9.0, EVE)
	var st := own(0, -69.0)
	Sets.flight(z, Vector3(st.x, y, st.y), v2(-Q, Q), 2.5, y, 1.75, {"key": "cal", "nose": "blk", "land": 0.0})
	var e := own(0, -73)
	z.thing({"id": "night.measure", "p": Vector3(e.x, y + 1.5, e.y), "kind": "use", "reach": 2.4})


# ------------------------------------------------------------------ black sand, raked
## what stands in it, [x, z, how broad, what, size]: trees from the Opal Valley that are more than half mineral, and a few that only look so
const STAND := [
	[-29.5, -37.5, 0.9, "lattice", 1.25], [4.6, -43.0, 0.7, "haze", 1.0], [-24.5, -28.0, 0.6, "hood", 1.0], [-35.6, -21.4, 0.6, "hood", 0.8], [-36.4, -45.6, 0.7, "haze", 0.9],
	[-4.5, -31.6, 0.7, "willow", 0.62], [-19.6, -35.4, 0.6, "sinter", 1.0], [-38.6, -31.0, 0.5, "cryo", 1.0], [12.4, -45.4, 0.5, "prism", 1.0], [-11.0, -28.4, 0.6, "opalbark", 0.8],
	[-22.6, -46.4, 0.7, "stupa", 0.8], [16.6, -43.6, 0.5, "cryo", 0.8]]
const STONES := [[-1.6, -36.6, 0.75], [0.3, -37.8, 0.4], [-27.2, -31.6, 0.6], [-32.8, -40.4, 0.5], [-16.0, -31.8, 0.55], [8.6, -39.8, 0.6], [-37.6, -26.4, 0.7]]
static func _sand(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var poly := PackedVector2Array([own(-14.8, -28.4), own(-14.8, -63.4), v2(19.4, -50.6), v2(-41.8, -50.6), v2(-41.8, -6.6), own(-31.2, -14.0), own(-22.4, -14.0), own(-24.6, -18.8), own(-24.6, -24.6), own(-18.6, -24.8)])
	k.flat("rake", poly, 0.02)
	k.sweep("cal", poly, PackedVector2Array([v2(0.0, 0.10), v2(-0.16, 0.10), v2(-0.16, -0.05)]), 0.0, {"closed": true})
	k.sweep("cal", poly, PackedVector2Array([v2(0.0, -0.05), v2(0.0, 0.10)]), 0.0, {"closed": true, "flip": true})
	var c: Array = []
	for q: Array in STAND:
		g.put(q[3], Vector3(q[0], 0.0, q[1]), INF, q[4])
		c.append(Vector3(q[0], q[1], q[2]))
		k.lathe_at("moss", v2(q[0], q[1]), PackedVector2Array([v2(float(q[2]) + 0.05, 0.0), v2(float(q[2]) - 0.1, 0.10), v2(float(q[2]) * 0.5, 0.17), v2(0.0, 0.19)]), 20)
	var rng := RandomNumberGenerator.new()
	rng.seed = 24
	for q: Array in STONES:
		var r: float = q[2]
		k.push(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, 0.2).scaled(Vector3(1.0, rng.randf_range(0.7, 1.3), 0.72)), Vector3(q[0], r * 0.28, q[1])))
		k.ball(["cu.wh", "bas"][int(r * 100) % 2], Vector3.ZERO, r, 14)
		k.pop()
		k.sol_cyl(Vector3(q[0], 0, q[1]), r * 0.8, r)
		c.append(Vector3(q[0], q[1], r * 0.86))
	c.append(Vector3(TOWER.x, TOWER.y, 4.6))
	var m: ShaderMaterial = z.mats.mat("rake")
	m.set_shader_parameter("n", c.size())
	while c.size() < 24:
		c.append(Vector3.ZERO)
	m.set_shader_parameter("at", PackedVector3Array(c))
	# white stones to step on, over to the tower
	var way := Garden.snake([own(-14.4, -46.0), v2(4.0, -36.4), v2(-4.0, -41.0), v2(TOWER.x + 3.4, TOWER.y + 4.6), v2(TOWER.x + 0.4, TOWER.y + 5.4)], 0.92)
	for j in way.size():
		var p := way[j]
		var d := (way[mini(j + 1, way.size() - 1)] - way[maxi(0, j - 1)]).normalized()
		k.push(Transform3D(Basis(Vector3.UP, atan2(d.x, d.y) + rng.randf_range(-0.12, 0.12)), Vector3(p.x, 0, p.y)))
		k.bx("cu.wh", -0.46, -0.02, -0.33, 0.46, 0.075, 0.33, 0.03, "b")
		k.pop()
	z.thing({"id": "night.sand", "p": Vector3(own(-14.2, -40).x, 0.4, own(-14.2, -40).y), "kind": "look", "reach": 3.0})
	# behind it all, a dark row, so that the wall is not seen
	Garden.high_hedge(z, v2(-43.0, -52.6), v2(24.2, -52.6), 7.0, 1.9, {"leaf": "leaf.n", "key": "sprig.n", "bay": 6.4, "in": func(p: Vector3, yaw: float) -> void:
		k.put(Parts.jar(k, 1.15, "cal", "silv"), Transform3D(Basis(Vector3.UP, yaw), p + Vector3(0, 0.62, 0)))
		k.bx("blk", p.x - 0.32, 0.0, p.z - 0.32, p.x + 0.32, 0.62, p.z + 0.32, 0.03, "b")
		for j in 3:
			g.put("plume", p + Vector3(0, 1.70, 0), yaw + 2.1 * j, 0.8)})


# ------------------------------------------------------------------ the Tower of Ears
## it draws the wind down to the ice: four copper horns, each three metres across, that look north, east, south and west, and flues below them that sound before a
## storm. *And 'mid this tumult Kubla heard from far ancestral voices prophesying war*: it has prophesied eleven, of which there were two *(p)*
const TOWER := Vector2(-14, -43.6)
static func _tower(z: Node3D, k: Cd) -> void:
	var h := 3.5
	var st := {"lean": 0.035, "foot": [["blk", 1.5, 0.12]], "body": "pt.wh", "bands": [[4.0, 4.7, "pt.bk"], [8.0, 8.7, "pt.bk"], [12.0, 12.7, "pt.bk"], [16.0, 16.7, "pt.bk"]], "frieze": {}, "cap": "cu.bk", "crest": ""}
	var ops := {}
	for e in 4:
		ops[e] = [{"x": 0.0, "y": 13.4, "w": 0.55, "h": 2.2, "head": "persian", "n": 8, "orders": [[0.14, -0.05, "gilt"]], "rev": "pt.bk", "deep": 0.7, "fill": "pt.bk", "fill_d": 0.7, "pic": false}]
	ops[2] = (ops[2] as Array) + [{"x": 0.0, "w": 1.15, "h": 2.35, "head": "persian", "n": 10, "door": true, "orders": [[0.08, -0.04, "gilt"], [0.26, 0.10, "blk"], [0.07, 0.05, "gilt"]], "rev": "blk", "deep": 0.55, "fill": "maho", "fill_d": 0.40, "pic": false, "shut": true}]
	Shell.block(z, Cd.rect2(TOWER.x - h, TOWER.y - h, TOWER.x + h, TOWER.y + h), 0.0, 20.6, st, ops, {"bare": true, "behind": false, "gold": "", "roof": "ramm"})
	var c := Vector3(TOWER.x, 0, TOWER.y)
	var i := h - 0.72 - 0.42
	for e in 4:      # the flues: four piers and between them pipes of copper, longest in the middle
		var a := PI * 0.5 * e
		k.push(Transform3D(Basis(Vector3.UP, a), c))
		k.sb("pt.wh", i - 0.62, 20.0, i - 0.62, i, 27.2, i, 0.04, "b")
		for j in 9:
			var x := (j - 4) * 0.34
			var top := 25.9 - absf(x) * 1.25
			k.tube("copr", PackedVector3Array([Vector3(x, 20.0, i - 0.28), Vector3(x, top, i - 0.28)]), 0.125, 10)
			k.tube("pt.bk", PackedVector3Array([Vector3(x, 21.05, i - 0.155), Vector3(x, 21.25, i - 0.155)]), 0.05, 6, true)
		k.bx("pt.bk", -i + 0.6, 20.0, i - 0.62, i - 0.6, 27.2, i - 0.52, 0.0, "tb")
		k.pop()
	k.taper("pt.wh", Cd.rect2(c.x - i, c.z - i, c.x + i, c.z + i), 27.2, Cd.rect2(c.x - i - 0.3, c.z - i - 0.3, c.x + i + 0.3, c.z + i + 0.3), 27.8, {})
	k.bx("cu.bk", c.x - i - 0.36, 27.8, c.z - i - 0.36, c.x + i + 0.36, 28.0, c.z + i + 0.36, 0.03)
	var horn := k.piece("wind_horn")
	horn.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.30), Vector3.ZERO))
	var bell := PackedVector2Array([v2(0.34, -0.9), v2(0.36, 0.0), v2(0.44, 0.7), v2(0.62, 1.3), v2(0.95, 1.78), v2(1.32, 2.02), v2(1.50, 2.08)])
	horn.lathe("copr", bell, 40)
	horn.lathe("lq.cr", bell, 40, 0.0, TAU, true)
	horn.lathe("gilt", PackedVector2Array([v2(1.48, 2.04), v2(1.58, 2.08), v2(1.50, 2.15), v2(1.46, 2.10)]), 40)
	horn.pop()
	horn.tube("iron", PackedVector3Array([Vector3(0, -1.55, 0.05), Vector3(0, -0.35, 1.0)]), 0.06, 6)
	for e in 4:
		var a := PI * 0.5 * e
		k.put("wind_horn", Transform3D(Basis(Vector3.UP, a), c) * Transform3D(Basis.IDENTITY, Vector3(0, 29.5, 0.55)))
	k.prism("pt.wh", Cd.ring(8, 1.35, v2(c.x, c.z), PI / 8), 28.0, 30.4, {"bot": false})
	Shell.cupola(z, v2(c.x, c.z), 30.4, {"r": 1.15, "drum": 0.7, "n": 8, "dkey": "pt.bk", "eave": "blk", "dome": ["onion", 1.25, 1.8], "rows": 14, "keys": ["blk", "cal"], "gores": 16, "turn": 0.8, "fin": 1.6, "gold": "gilt"})
	z.thing({"id": "night.tower", "p": Vector3(c.x, 1.4, c.z + h + 0.5), "kind": "use", "reach": 2.2})


# ------------------------------------------------------------------ white woods
static func _groves(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	# between the litter's way and the court's wall: white trees over white plumes
	for q: Array in [[37.6, 9.6, "haze", 0.95], [40.4, 16.4, "haze", 0.85], [36.0, 19.0, "lattice", 0.8], [41.0, 24.4, "haze", 0.9], [30.6, 30.6, "haze", 0.9], [33.8, 39.4, "stupa", 0.8], [26.0, 38.2, "lattice", 0.75], [41.6, -8.4, "stupa", 0.7], [42.0, -19.6, "haze", 0.75], [40.4, -30.0, "willow", 0.8]]:
		g.put(q[2], Vector3(q[0], 0, q[1]), INF, q[3])
	var off := func(x: float, w: float) -> String:      # what grows where nobody walks: silver, plumes in drifts, stars among them
		var n := sin(x * 0.45 + 1.3 * sin(w * 0.31)) + sin(w * 0.52 + 0.7)
		if n > 0.95:
			return "ichu" if g.rng.randf() < 0.22 else ""
		if n > 0.25:
			return ["silver", "edel", "cotton"][int(g.rng.randf() * 2.999)] if g.rng.randf() < 0.75 else ""
		if n < -0.85:
			return "fog" if g.rng.randf() < 0.45 else "edel"
		return "edel" if g.rng.randf() < 0.45 else ""
	var ways: Array = [Garden.snake([v2(43.4, 0.0), v2(39.4, 0.2), v2(35.0, 4.6), v2(31.0, 12.4), v2(27.0, 21.9)], 0.7), Garden.snake([v2(29.4, 19.6), v2(33.6, 26.0), v2(38.2, 34.0), v2(40.0, 45.0)], 0.7),
		Garden.snake([v2(39.6, -1.2), v2(39.8, -12.0), v2(39.2, -24.0), v2(36.4, -32.0), v2(33.4, -35.0)], 0.8)]
	var near := Garden.Near.new(Rect2(16, -52, 27, 98), 0.25)
	for w: PackedVector2Array in ways:
		near.add(w, 3.0)
	var keep := func(x: float, w: float) -> String:
		var q := to_own(v2(x, w))
		if near.at(x, w) < 2.15 or x > 42.2 or w > 44.0 or w < -51.0:
			return ""
		if q.x < 15.2 or q.x < 33.6 and q.y > -58.0 and q.y < -24.8 and q.x - q.y < 73.4 or q.distance_to(v2(0, -73)) < 5.6 or q.y < -63.6 and q.x < 14.6 and q.y > -67.8:
			return ""
		if q.distance_to(v2(37.5, 0)) < 9.6 or absf(q.x - 37.5) < 2.4 and q.y > -20.8 and q.y < 0.0 or q.x < 38.0 and q.y > -8.4:
			return ""
		return off.call(x, w)
	Garden.field(z, Rect2(14, -52, 29, 96), 0.42, keep, 0.0, 1.0)
	# behind the kiosk, up to the corner
	for q: Array in [[27.0, -50.4, "haze", 0.8], [33.6, -51.0, "lattice", 0.6], [41.4, -50.6, "haze", 0.7]]:
		g.put(q[2], Vector3(q[0], 0, q[1]), INF, q[3])
	# the narrow place between the Dome and the black sand
	Garden.field(z, Rect2(-34, -20, 34, 18), 0.44, func(x: float, w: float) -> String:
		var q := to_own(v2(x, w))
		if q.y < -24.2 or q.y > -13.6 or q.x < -29.8 or q.x > -22.6 or q.x > -25.0 and q.y < -18.4:
			return ""
		return "fog" if g.rng.randf() < 0.3 else "silver", 0.0)


# ------------------------------------------------------------------ the consorts' corner
## behind the Dome, where one comes out of the household by a small door: a tree one can sit in like a tent, a swing, white roses; and a way under the
## Dome's front door into the garden, so that nobody need be met
static func _consorts(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var c := v2(-35.6, 36.6)
	k.flat("grav", PackedVector2Array([v2(-43.0, 25.6), v2(-27.0, 41.6), v2(-27.0, 44.6), v2(-43.0, 44.6)]), 0.0)
	var way := Garden.snake([v2(-43.2, 32.0), v2(-40.0, 33.6), v2(-37.2, 41.2), v2(-30.0, 43.0), v2(-20.0, 42.8), v2(-9.0, 41.6), own(26.4, 7.4)], 0.8)
	Garden.walk(k, way, 1.7, 0.012, "cu.wh", {"edge": "blk", "eb": 0.16})
	Garden.walk(k, PackedVector2Array([own(26.4, 7.6), own(26.4, -8.0), own(33.2, -21.2)]), 1.7, 0.016, "cu.wh", {})
	g.put("willow", Vector3(c.x, 0, c.y), INF, 1.05)
	k.lathe_at("cal", c, PackedVector2Array([v2(1.15, 0.0), v2(1.15, 0.38), v2(1.21, 0.40), v2(1.21, 0.46), v2(0.62, 0.46), v2(0.62, 0.0)]), 40)
	k.sol_cyl(Vector3(c.x, 0, c.y), 1.2, 0.46)
	for j in 5:
		var a := TAU * j / 5.0 + 0.3
		var p := Vector3(c.x + cos(a) * 1.9, 3.1 - 0.25 * (j % 3), c.y + sin(a) * 1.9)
		k.tube("silv", PackedVector3Array([p + Vector3(0, 1.4, 0), p + Vector3(0, 0.2, 0)]), 0.008, 4)
		k.ball("g.star", p, 0.13, 12)
	z.omni(Vector3(c.x + 1.0, 2.7, c.y + 0.6), COOL, 1.5, 7.5, EVE)
	z.thing({"id": "night.tent", "p": Vector3(c.x + 1.1, 0.5, c.y), "kind": "sit", "reach": 2.0})
	# the swing: a black frame, a white plank, cushions
	var s := Vector3(-12.6, 0, 42.4)
	for e: float in [-1.0, 1.0]:
		k.tube("lq.bk", PackedVector3Array([s + Vector3(e * 1.5, 0, -0.5), s + Vector3(e * 1.36, 2.9, 0), s + Vector3(e * 1.5, 0, 0.5)]), 0.06, 8, true)
	k.tube("lq.bk", PackedVector3Array([s + Vector3(-1.75, 2.9, 0), s + Vector3(1.75, 2.9, 0)]), 0.07, 10, true)
	k.sol_box(s.x - 1.6, 0, s.z - 0.5, s.x - 1.3, 2.6, s.z + 0.5)
	k.sol_box(s.x + 1.3, 0, s.z - 0.5, s.x + 1.6, 2.6, s.z + 0.5)
	var sw := Cd.new()
	for e: float in [-1.0, 1.0]:
		sw.tube("silv", PackedVector3Array([Vector3(e * 0.62, 0, 0), Vector3(e * 0.62, -2.35, 0)]), 0.012, 5)
	sw.bx("cal", -0.75, -2.42, -0.26, 0.75, -2.35, 0.26, 0.02)
	sw.put(Parts.cushion(sw, "vt.wh", 0.62, 0.42, 0.14, "gilt"), Transform3D(Basis.IDENTITY, Vector3(-0.34, -2.35, 0)))
	sw.put(Parts.cushion(sw, "vt.bk", 0.62, 0.42, 0.14, "silv"), Transform3D(Basis.IDENTITY, Vector3(0.34, -2.35, 0)))
	var node: Node3D = z.mover("Swing", sw, Transform3D(Basis.IDENTITY, s + Vector3(0, 2.86, 0)), false)
	var t := [0.0]
	z.tick(func(dt: float) -> void:
		t[0] = float(t[0]) + dt
		if node != null:
			node.rotation.x = 0.045 * sin(float(t[0]) * 1.9))
	z.thing({"id": "night.swing", "p": s + Vector3(0, 0.6, 0), "kind": "sit", "reach": 2.0})
	var near := Garden.Near.new(Rect2(-44, 24, 50, 22), 0.25)
	near.add(way, 3.0)
	Garden.field(z, Rect2(-43, 25, 48, 19.4), 0.34, func(x: float, w: float) -> String:
		var q := to_own(v2(x, w))
		if near.at(x, w) < 1.25 or v2(x, w).distance_to(c) < 3.4 or absf(x - s.x) < 1.9 and absf(w - s.z) < 1.3:
			return ""
		if q.y < 22.2 or q.x < 13.4 and q.y < 31.7 or q.distance_to(v2(37.5, 0)) < 9.5 or q.x > 21.0 and q.y < 6.0:
			return ""
		return ["boon.wh", "boon.wh", "snow", "silver", "boon.wh", "edel"][int(g.rng.randf() * 5.999)], 0.0, 1.05)
	# white roses on the Dome's back, which is plain
	var a0 := own(-12.6, 31.55)
	var b0 := own(12.6, 31.55)
	var fr := Cd.wall_frame(a0, b0, own(0, 40), 0.0)
	for q: Array in [[3.0, 3.4], [8.6, 5.2], [14.0, 2.8], [19.4, 4.6]]:
		g.climb(fr, PackedVector2Array([v2(q[0], 0.1), v2(float(q[0]) + 0.3, float(q[1]) * 0.55), v2(float(q[0]) + 1.6, q[1]), v2(float(q[0]) + 3.4, float(q[1]) + 0.4)]), 0.8, "boon.wh", {"green": "sprig.n", "share": 0.4})
	for q: Array in [[-40.6, 27.8], [-24.4, 43.6], [-3.8, 41.8], [2.4, 43.2]]:
		g.put("cherry", Vector3(q[0], 0, q[1]), INF, 0.55)
