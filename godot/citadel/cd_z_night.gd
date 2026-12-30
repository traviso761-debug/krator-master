extends RefCounted
## THE NIGHT GARDEN (second version, 2026-12-25): a garden for people who cannot sleep. *The shadow of the dome of pleasure floated midway on the waves; where was heard the
## mingled measure from the fountain and the caves.* No colour grows here: black stone, white flowers, grey leaves, and a sheet of black water with the Dome in it, the right
## way up and the other. The water has no rim and is a hand deep: one may walk out into it, until one stands on the Dome.
## The giant never moves in this sky; it only waxes and wanes, once a day, so it is a clock. Along the bank stand four and twenty black stones, and through each of them a hole
## is cut in the shape of so much of the giant as is lit at that hour. One lamp hangs behind the stone of the hour, so one of them is lit, and it is lit twice, since the water
## has it too. Nobody admits to carrying it. By old rule nobody is greeted here after dark: whoever is met here has not been met.
## Zone axes: x east, z south, y 0 the garden's ground (-1.2 in the world). The Dome stands on its corner here, so half of the garden is laid out on its axes: `own(a, b)`
## is a place in them.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Twin := preload("res://citadel/cd_twin.gd")
const Q := 0.70710678
const DOME := Vector2(-14, 10)
const OWN := Transform3D(Vector3(Q, 0, Q), Vector3(0, 1, 0), Vector3(-Q, 0, Q), Vector3(-14, 0, 10))
const TALLOW := Color(1.0, 0.80, 0.52)
const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const BLACK := "old.k"
const LIME := "lime.w"
const PALE := "cu.#8f8a7f"
# (in the Dome's axes) the pool, how deep it is, and the swelling of the chequer
const P0 := Vector2(-9.0, -62.4)
const P1 := Vector2(9.0, -26.9)
const LEVEL := -0.04
const DEEP := 0.13
const BELLY := Vector2(23.4, -36.4)
const ROUND := 10.6
const HIGH := 1.05
# the stones of the hours: in a row beside the water, so far from its edge, so far apart
const ROW := -10.62
const FIRST := -28.6
const STEP := 1.44
const HOLE := 0.29
const EYE := 1.42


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
## (under the Dome's house two stairs go down through the garden's level, one from the rotunda to the ice, one from the servery to the way below: in the Dome's own axes)
const SPIRAL := Vector2(37.5, 0.0)
const TRAYS := Vector2(0.0, 26.9)


## where the wall to the next garden gives way to the Dome's tower (cd_z_rills.gd _west)
const BAY: Array[Vector2] = [Vector2(-21.6, 44.8), Vector2(-12.6, 44.8), Vector2(-12.6, 47.2), Vector2(-19.2, 47.2)]


static func ground(x: float, z: float) -> float:
	var q := to_own(v2(x, z))
	if q.x > P0.x and q.x < P1.x and q.y > P0.y and q.y < P1.y:
		return LEVEL - DEEP
	var d := q.distance_to(BELLY) / ROUND
	return 0.0 if d >= 1.0 else HIGH * 0.5 * (1.0 + cos(PI * d))


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	z.set_meta("start", [Vector3(41.0, 0.0, 0.0), 90.0])
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-44.1, -54.2, 42.8, 44.8), [from_own(Cd.rect2(P0.x - 0.3, P0.y - 1.0, P1.x + 0.3, P1.y + 0.3)), from_own(Cd.ring(24, 7.3, SPIRAL)),
			from_own(Cd.rect2(TRAYS.x - 2.5, TRAYS.y - 2.5, TRAYS.x + 2.5, TRAYS.y + 2.5))]):      # (none under the pool, nor where stairs go down through it)
		k.flat("moss.k", q, -0.03)
	k.flat("moss.k", PackedVector2Array(BAY), -0.03)
	Garden.floor_(z, -44.0, -54.0, 43.0, 47.0, 1.0, func(x: float, w: float) -> float:
		var q := to_own(v2(x, w))
		return -100.0 if w > 46.5 and (x < -20.5 or x > -12.5) or q.distance_to(SPIRAL) < 7.6 or maxf(absf(q.x - TRAYS.x), absf(q.y - TRAYS.y)) < 3.8 else ground(x, w))
	_pool(z, k)
	_hours(z, k)
	_chequer(z, k)
	_walks(z, k)
	_measure(z, k)
	_sand(z, k)
	_tower(z, k)
	_groves(z, k)
	_consorts(z, k)


# ------------------------------------------------------------------ the water
static func _pool(z: Node3D, k: Cd) -> void:
	var r := Cd.rect2(P0.x, P0.y, P1.x, P1.y)
	k.push(OWN)
	k.prism(BLACK, r, -0.45, 0.012, {"in": true, "top": false, "bot": false})
	# round it a border of black stone, level with the ground and with the water: nobody can say by night where the one ends
	var t := 0.86
	for q: Array in [[P0.x - t, P0.y, P0.x, P1.y, 0], [P1.x, P0.y, P1.x + t, P1.y, 0], [P0.x - t, P1.y, P1.x + t, P1.y + t, 1]]:
		var L := float(q[3]) - float(q[1]) if q[4] == 0 else float(q[2]) - float(q[0])
		var n := roundi(L / 2.05)
		for j in n:
			if q[4] == 0:
				k.bx(BLACK, q[0], -0.12, float(q[1]) + L * j / n + 0.002, q[2], 0.012, float(q[1]) + L * (j + 1) / n - 0.002, 0.004, "b")
			else:
				k.bx(BLACK, float(q[0]) + L * j / n + 0.002, -0.12, q[1], float(q[0]) + L * (j + 1) / n - 0.002, 0.012, q[3], 0.004, "b")
	# at the far end it goes over a sill all along, thin as a cloth, and down a slot; before the sill stand posts, so that nobody goes with it
	k.bx(BLACK, P0.x - t, -0.7, P0.y - 0.42, P1.x + t, -0.062, P0.y, 0.012, "b")
	for s: float in [-1.0, 1.0]:
		k.bx(BLACK, s * (P1.x + t * 0.5) - t * 0.5, -0.12, P0.y - 1.15, s * (P1.x + t * 0.5) + t * 0.5, 0.012, P0.y, 0.004, "b")
	k.bx(BLACK, P0.x - t, -0.75, P0.y - 1.15, P1.x + t, 0.012, P0.y - 0.86, 0.01, "b")
	k.flat(BLACK, Cd.rect2(P0.x, P0.y - 0.86, P1.x, P0.y - 0.42), -0.62)
	for j in 27:
		var x := lerpf(P0.x + 0.33, P1.x - 0.33, j / 26.0)
		k.put(_post(k), Transform3D(Basis(Vector3.UP, 0.09 * sin(j * 2.7)), Vector3(x, LEVEL - 0.10, P0.y + 0.30)))
		k.sol_cyl(Vector3(x, -0.3, P0.y + 0.30), 0.10, 0.95)
	k.sol_box(P0.x, -0.9, P0.y - 0.42, P1.x, -0.17, P0.y + 1.2)
	k.pop()
	var f := Flow.new()
	var edge := PackedVector3Array()
	for j in 37:
		var p := own(lerpf(P0.x, P1.x, j / 36.0), P0.y - 0.40)
		edge.append(Vector3(p.x, LEVEL - 0.010, p.y))
	var w := own(0, -1) - own(0, 0)
	f.sheet(edge, Vector3(w.x, 0.0, w.y) * 0.35, -0.58, {"seg": 5, "dense": 0.8, "air": 0.25, "grain": 1.4})
	f.build(z, "Sill", {"rate": 1.1, "far": 60.0})
	Flow.ribbon(k, "wa.run", PackedVector2Array([own(0, P0.y + 0.02), own(0, P0.y - 0.42)]), 18.0, LEVEL - 0.004)
	var falls: Array = []
	for a: float in [-4.2, 0.0, 4.2]:
		var p := own(a, -27.0)
		falls.append(Vector3(p.x, p.y, 0.55))
	falls.append(Vector3.ZERO)      # (whoever wades: see below)
	var twin: Node3D = Twin.pool(z, "DomePool", from_own(r), LEVEL, falls, ["shells", "land", "walls", "night", "dome"])
	var st := {"p": Vector2.ZERO, "k": 0.0}
	z.tick(func(dt: float) -> void:
		if z.host == null:
			return
		var e: Vector3 = z.transform.affine_inverse() * (z.host.eye_feet() as Vector3)
		var q := to_own(v2(e.x, e.z))
		var in_ := q.x > P0.x and q.x < P1.x and q.y > P0.y and q.y < P1.y and e.y < 0.3 and e.y > -0.6
		var at := v2(e.x, e.z)
		var v := at.distance_to(st["p"]) / maxf(dt, 1e-3)
		st["p"] = at
		st["k"] = lerpf(float(st["k"]), clampf(v * 0.35, 0.0, 0.6) if in_ else 0.0, minf(1.0, dt * (5.0 if in_ else 1.5)))
		var m: ShaderMaterial = twin.get("mat")
		if m != null and (float(st["k"]) > 0.002 or bool(st.get("on", false))):
			st["on"] = float(st["k"]) > 0.002
			var fl: Array = m.get_shader_parameter("fall")
			fl[3] = Vector4(at.x, at.y, float(st["k"]), 0.0)
			m.set_shader_parameter("fall", fl))
	z.thing({"id": "night.walk", "p": Vector3(own(12.9, -52).x, 0.05, own(12.9, -52).y), "kind": "look", "reach": 2.6})
	z.thing({"id": "night.pool", "p": Vector3(own(9.4, -44).x, 0.1, own(9.4, -44).y), "kind": "look", "reach": 3.0})


static func _post(k: Cd) -> String:
	if k.has_part("night_post"):
		return "night_post"
	var p := k.piece("night_post", 120.0)
	p.taper(BLACK, Cd.rect2(-0.085, -0.085, 0.085, 0.085), 0.0, Cd.rect2(-0.068, -0.068, 0.068, 0.068), 0.66, {"bot": false, "top": true})
	return "night_post"


# ------------------------------------------------------------------ the four and twenty hours
## how the giant is lit at an hour (0..24), as one sees it: how much of it, and which way the bright side looks (x right, y up)
static func phase(h: float) -> Array:
	var a := (h - 12.0) * TAU / 24.0
	var sun := Vector3(-sin(a), 0.508 * cos(a), -0.861 * cos(a))      # (east, up, south; the site's latitude is 59.5 south)
	var g := Vector3(0.6196, 0.3987, -0.6760).normalized()            # (it stands over the north-east, always)
	var up := (Vector3.UP - g * g.y).normalized()
	var right := g.cross(up)
	var t := sun - g * sun.dot(g)
	return [0.5 * (1.0 - sun.normalized().dot(g)), v2(t.dot(right), t.dot(up)).normalized()]



static func at_hour(h: int) -> Transform3D:
	var p := own(ROW, FIRST - STEP * h)
	return Transform3D(OWN.basis * Basis(Vector3.UP, PI * 0.5), Vector3(p.x, 0, p.y))      # (its z looks over the water)


## a black stone as high as a man, and through it what is to be seen of the giant at that hour. At half past nine in the morning that is nothing: the stone is whole
static func _stone(k: Cd, h: int) -> String:
	var nm := "hour_%d" % h
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 220.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 900 + h
	var w := 0.45
	var t := 0.095
	var top := 1.98 + rng.randf_range(-0.05, 0.05)
	var out := PackedVector2Array([v2(-w, 0.0), v2(w, 0.0), v2(w * 0.985, 1.0), v2(w * rng.randf_range(0.95, 0.99), top - rng.randf_range(0.02, 0.09)), v2(w * 0.55, top - rng.randf_range(0.0, 0.03)), v2(w * -0.2, top), v2(w * -0.7, top - rng.randf_range(0.01, 0.05)), v2(-w * rng.randf_range(0.95, 0.99), top - rng.randf_range(0.04, 0.11)), v2(-w * 0.985, 1.0)])
	var q := phase(float(h))
	var f: float = q[0]
	var d: Vector2 = q[1]
	var e := v2(-d.y, d.x)
	var hole := PackedVector2Array()
	if f > 0.02:
		for j in 29:
			var a := -PI * 0.5 + PI * j / 28.0
			hole.append((d * cos(a) + e * sin(a)) * HOLE + v2(0, EYE))
		for j in range(27, 0, -1):
			var a := -PI * 0.5 + PI * j / 28.0
			hole.append((-d * (2.0 * f - 1.0) * cos(a) + e * sin(a)) * HOLE + v2(0, EYE))
		if Cd.area2(hole) < 0.0:
			hole.reverse()
	var flip := func(l: PackedVector2Array) -> PackedVector2Array:      # (into the plane one looks down on: y runs away from the head)
		var o := PackedVector2Array()
		for u in l:
			o.append(v2(u.x, -u.y))
		return o
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	for s: PackedVector2Array in (Rooms.cut(flip.call(out), [flip.call(hole)]) if not hole.is_empty() else [flip.call(out)]):
		p.flat(BLACK, s, t, true, v2(h * 0.37, 0.0))
		p.flat(BLACK, s, -t, false, v2(h * 0.53, 0.4))
	p.pop()
	p.rule(BLACK, Cd.up3(out, t), Cd.up3(out, -t), -1.0, true, 0.3)
	if not hole.is_empty():
		p.rule("noir", Cd.up3(hole, t), Cd.up3(hole, -t), 1.0, true, 0.6)
	p.sol_box(-w, 0.0, -t, w, top, t)
	return nm


static func _hours(z: Node3D, k: Cd) -> void:
	for h in 24:
		k.put(_stone(k, h), at_hour(h) * Transform3D(Basis(Vector3.RIGHT, 0.012 * sin(h * 2.1)) * Basis(Vector3.UP, 0.02 * sin(h * 3.7)), Vector3.ZERO))
	# the lamp: a round pan of copper, beaten hollow, with linen drawn over it like the skin of a drum. It has a hat for the smoke, and hangs by two hooks on the stone of the hour
	var b := Cd.new()
	const R := 0.335
	b.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, EYE, -0.112)))
	b.lathe("copp.k", PackedVector2Array([v2(R, 0.0), v2(R, 0.070), v2(R - 0.012, 0.084), v2(0.268, 0.112), v2(0.190, 0.136), v2(0.095, 0.149), v2(0.0, 0.152)]), 44)
	for q: Array in [[0.0, 0.0105], [0.070, 0.0080]]:
		var ring: Array = []
		for i in 9:
			var g := TAU * i / 8.0
			ring.append(v2(R + 0.003 - cos(g) * float(q[1]) * -1.0, float(q[0]) + sin(g) * float(q[1])))
		b.lathe("brass", PackedVector2Array(ring), 44)
	b.lathe("brass", PackedVector2Array([v2(0.036, 0.150), v2(0.036, 0.157), v2(0.016, 0.163), v2(0.013, 0.176), v2(0.019, 0.186), v2(0.012, 0.197), v2(0.0, 0.199)]), 18)
	for j in 12:      # nails round the rim
		var g := TAU * (j + 0.5) / 12.0
		b.ball("brass", Vector3(cos(g) * (R + 0.002), 0.036, sin(g) * (R + 0.002)), 0.0075, 7, 1.0)
	for j in 6:      # and six straps, that keep the back in shape
		var g := TAU * (j + 0.5) / 6.0
		var d := Vector3(cos(g), 0, sin(g))
		b.tube("brass", PackedVector3Array([d * 0.036 + Vector3.UP * 0.152, d * 0.095 + Vector3.UP * 0.150, d * 0.190 + Vector3.UP * 0.138, d * 0.268 + Vector3.UP * 0.114, d * (R - 0.010) + Vector3.UP * 0.085]), 0.0050, 6)
	b.pop()
	const SLICES := 16
	for i in SLICES:      # the linen, in upright slices, so that it is round
		var u0 := -cos(PI * i / SLICES)
		var u1 := -cos(PI * (i + 1) / SLICES)
		var y0 := sqrt(maxf(0.0, 1.0 - u0 * u0)) * 0.328
		var y1 := sqrt(maxf(0.0, 1.0 - u1 * u1)) * 0.328
		b.piece_of("linen.p", Vector3(u0 * 0.328, EYE - y0, -0.108), Vector3(u1 * 0.328, EYE - y1, -0.108), Vector3(u1 * 0.328, EYE + y1, -0.108), Vector3(u0 * 0.328, EYE + y0, -0.108), Rect2(0.5 + u0 * 0.5, 0.0, (u1 - u0) * 0.5, 1.0))
	b.lathe_at("copp.k", v2(0.0, -0.165), PackedVector2Array([v2(0.046, EYE + 0.300), v2(0.046, EYE + 0.385), v2(0.052, EYE + 0.390)]), 16)
	b.lathe_at("copp.k", v2(0.0, -0.165), PackedVector2Array([v2(0.066, EYE + 0.402), v2(0.092, EYE + 0.398), v2(0.095, EYE + 0.404), v2(0.050, EYE + 0.440), v2(0.012, EYE + 0.462), v2(0.014, EYE + 0.474), v2(0.0, EYE + 0.482)]), 18)
	for j in 3:
		var g := TAU * j / 3.0
		b.tube("brass", PackedVector3Array([Vector3(cos(g) * 0.046, EYE + 0.370, -0.165 + sin(g) * 0.046), Vector3(cos(g) * 0.062, EYE + 0.406, -0.165 + sin(g) * 0.062)]), 0.003, 5)
	for s: float in [-1.0, 1.0]:
		b.tube("brass", PackedVector3Array([Vector3(s * 0.225, EYE + 0.236, -0.150), Vector3(s * 0.225, 1.835, -0.155), Vector3(s * 0.225, 1.880, -0.135), Vector3(s * 0.225, 1.888, -0.095)]), 0.0085, 7, true)
	var st := {"h": 0}
	var node: Node3D = z.mover("Hour", b, at_hour(0))
	var l: Light3D = z.area(Vector3.ZERO, Vector3(0, -0.12, 1), 0.46, 0.46, TALLOW, 2.6, 9.0, EVE)
	l.get_parent().remove_child(l)
	node.add_child(l)
	l.position = Vector3(0, EYE, 0.13)
	z.tick(func(_dt: float) -> void:
		if z.host == null:
			return
		var h := posmod(int(z.host.sim_hour), 24)
		if h == int(st["h"]):
			return
		var cam: Camera3D = z.host.cam
		if bool(st.get("set", false)) and cam != null:      # (never while anybody looks)
			for u: int in [int(st["h"]), h]:
				var p: Vector3 = z.global_transform * (at_hour(u) * Vector3(0, EYE, 0))
				if cam.global_position.distance_to(p) < 60.0 and cam.is_position_in_frustum(p):
					return
		st["h"] = h
		st["set"] = true
		node.transform = at_hour(h))
	var m := own(ROW - 1.4, -45.0)
	z.thing({"id": "night.hours", "p": Vector3(m.x, 1.4, m.y), "kind": "look", "reach": 3.6})
	z.thing({"id": "night.lamp", "p": Vector3(0, EYE, -0.2), "kind": "look", "reach": 2.4, "rides": node})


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
					k.quad(BLACK if black else "soil.k", c0, c1, c2, c3, n if n.y > 0.0 else -n)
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
						k.quad(BLACK, c0 - Vector3(0, 0.12, 0), c1 - Vector3(0, 0.12, 0), c1, c0, n if n.dot(c0 - (at.call(i + 0.5, j + 0.5, 0.0) as Vector3)) > 0.0 else -n)
			else:
				var wide := (at.call(i + 1.0, j + 0.5, 0.0) as Vector3).distance_to(at.call(i + 0.0, j + 0.5, 0.0))
				var cnt := roundi(wide / 0.175)
				for a in cnt:
					for b in cnt:
						var u := clampf((a + 0.5 + g.rng.randf_range(-0.4, 0.4)) / cnt, 0.06, 0.94)
						var w := clampf((b + 0.5 + g.rng.randf_range(-0.4, 0.4)) / cnt, 0.06, 0.94)
						var p: Vector3 = at.call(i + u, j + w, -0.03)
						var what: float = g.rng.randf()      # (white cups a hand wide among silver leaves and edelweiss, with black grass between them)
						if what < 0.52:
							g.put("cup.wh", p + Vector3(0, 0.05 * g.rng.randf(), 0), INF, 0.54)
						elif what < 0.74:
							g.put("silver", p, INF, 0.55)
						elif what < 0.92:
							g.put("edel", p, INF, 0.62)
						else:
							g.put("mondo", p, INF, 0.5)
	var m0 := own(BELLY.x, BELLY.y)
	z.thing({"id": "night.belly", "p": Vector3(m0.x, HIGH + 0.4, m0.y), "kind": "look", "reach": 5.0})


# ------------------------------------------------------------------ the ways
static func ways() -> Array:
	return [Garden.snake([v2(43.4, 0.0), v2(39.4, 0.2), v2(35.0, 4.6), v2(31.0, 12.4), v2(27.0, 21.9)], 0.7),      # from the night iwan to the stair of the black rotunda: the way a litter goes
		Garden.snake([v2(29.4, 19.6), v2(33.6, 26.0), v2(38.2, 34.0), v2(40.0, 45.0)], 0.7),                      # from the stair to the arch into the other garden
		Garden.snake([v2(39.6, -1.2), v2(39.8, -12.0), v2(39.2, -24.0), v2(36.4, -32.0), v2(33.4, -35.0)], 0.8)]   # from the iwan along the court's wall to the water's far end


static func _walks(z: Node3D, k: Cd) -> void:
	var w := ways()
	Garden.walk(k, w[0], 3.2, 0.0, "pb.moon", {"edge": PALE, "eb": 0.10})      # the giant through a day, in pebbles, over and over
	Garden.walk(k, w[1], 2.6, -0.004, PALE, {})
	Garden.walk(k, w[2], 2.4, -0.008, PALE, {})
	# on both sides of the water, and round its end
	Garden.walk(k, from_own(PackedVector2Array([v2(17.4, -23.6), v2(12.9, -28.0), v2(12.9, -65.6)])), 2.4, 0.004, "pb.moon", {"edge": PALE, "eb": 0.20})
	Garden.walk(k, from_own(PackedVector2Array([v2(-17.4, -23.6), v2(-13.0, -28.0), v2(-13.0, -65.6)])), 2.4, 0.004, "pb.moon", {"edge": PALE, "eb": 0.20})
	Garden.walk(k, from_own(PackedVector2Array([v2(-11.6, -65.8), v2(11.5, -65.8)])), 3.2, 0.008, "pb.moon", {"edge": PALE, "eb": 0.05})
	for q: Array in [[15.2, -30.5], [15.2, -44.0], [15.2, -57.4]]:      # benches that look over the water
		var p := own(q[0], q[1])
		k.put(_bench(k), Transform3D(OWN.basis * Basis(Vector3.UP, -PI * 0.5), Vector3(p.x, 0, p.y)))
		z.thing({"id": "night.bench", "p": Vector3(p.x, 0.5, p.y), "kind": "sit", "reach": 1.8})


## a black block to sit on, with a hollow in it
static func _bench(k: Cd) -> String:
	if k.has_part("night_bench"):
		return "night_bench"
	var p := k.piece("night_bench", 160.0)
	p.bx(BLACK, -0.95, 0.10, -0.24, 0.95, 0.43, 0.24, 0.012, "")
	for s: float in [-0.62, 0.62]:
		p.bx(BLACK, s - 0.14, 0.0, -0.17, s + 0.14, 0.10, 0.17, 0.0, "tb")
	p.sol_box(-0.95, 0.0, -0.24, 0.95, 0.43, 0.24)
	return "night_bench"


# ------------------------------------------------------------------ the Mingled Measure
## a white cube at the water's end with one arch to the water, and black within. One sits on its bench, in the middle, where two pipes of bronze come out of the wall and
## bend to where one's ears are: with one one hears the fountain in the court draw its breath, with the other how the ice in the caves lets it go. It takes them a while
static func _measure(z: Node3D, k: Cd) -> void:
	var y := 1.0
	var out := 2.80
	var inn := 2.18
	var top := 5.05
	k.push(OWN * Transform3D(Basis.IDENTITY, Vector3(0, 0, -73.0)))
	for j in 3:
		k.prism(BLACK, Cd.ring(8, 4.86 - 0.16 * j, Vector2.ZERO, PI / 8), y / 3.0 * j, y / 3.0 * (j + 1), {"ch": 0.012, "bot": false})
	k.sol_floor(Cd.ring(8, 4.54, Vector2.ZERO, PI / 8), y, 1.0)
	var arch := Cd.outline("persian", 2.5, 3.15, 14)
	var o := Cd.rect2(-out, -out, out, out)
	var i := Cd.rect2(-inn, -inn, inn, inn)
	for e in 4:      # its four sides, from without and from within: the third looks to the water
		var front := absf((o[e] + o[(e + 1) % 4]).y * 0.5 - out) < 0.1
		var L := k.on_wall(o[e], o[(e + 1) % 4], ((o[e] + o[(e + 1) % 4]) * 0.5) * 3.0, y)
		var hole := Cd.moved(arch, v2(L * 0.5, 0.0))
		k.skin(LIME, 0.0, L, 0.0, top - y, [hole] if front else [], 0.0)
		if front:
			k.rule("ta.#2c2a27", Cd.up3(hole, 0.0), Cd.up3(hole, -(out - inn) - 0.01), -1.0, false, 0.5)
			k.sol_hull(PackedVector3Array([Vector3(0, 0, 0), Vector3(L * 0.5 - 1.25, 0, 0), Vector3(L * 0.5 - 1.25, 4.0, 0), Vector3(0, 4.0, 0), Vector3(0, 0, -0.62), Vector3(L * 0.5 - 1.25, 0, -0.62), Vector3(L * 0.5 - 1.25, 4.0, -0.62), Vector3(0, 4.0, -0.62)]))
			k.sol_hull(PackedVector3Array([Vector3(L * 0.5 + 1.25, 0, 0), Vector3(L, 0, 0), Vector3(L, 4.0, 0), Vector3(L * 0.5 + 1.25, 4.0, 0), Vector3(L * 0.5 + 1.25, 0, -0.62), Vector3(L, 0, -0.62), Vector3(L, 4.0, -0.62), Vector3(L * 0.5 + 1.25, 4.0, -0.62)]))
		else:
			k.sol_box(0.0, 0.0, -0.62, L, top - y, 0.0)
		k.pop()
		var M := k.on_wall(i[e], i[(e + 1) % 4], Vector2.ZERO, y)
		k.skin("ta.#2c2a27.m", 0.0, M, 0.0, 3.62, [Cd.moved(arch, v2(M * 0.5, 0.0))] if front else [], 0.0)
		k.pop()
	k.prism(BLACK, Cd.rect2(-out - 0.05, -out - 0.05, out + 0.05, out + 0.05), top, top + 0.09, {"ch": 0.012, "bot": true})
	k.flat("ta.#2c2a27.m", i, y + 3.62, false)
	k.flat(BLACK, Cd.rect2(-inn - 0.4, -inn - 0.4, inn + 0.4, inn + 0.7), y + 0.004, true)
	# the bench, worn in its middle, and the two pipes
	k.bx(BLACK, -inn, y, -inn, inn, y + 0.43, -inn + 0.62, 0.012, "bnew")
	k.sol_box(-inn, y, -inn, inn, y + 0.43, -inn + 0.62)
	for s: float in [-1.0, 1.0]:
		var ear := y + 0.43 + 0.76
		var pts := Cd.bend(PackedVector3Array([Vector3(s * 0.62, ear + 0.05, -inn - 0.02), Vector3(s * 0.62, ear + 0.05, -inn + 0.36), Vector3(s * 0.29, ear, -inn + 0.36)]), 0.13, 8)
		k.tube("bron", pts, 0.017, 12)
		k.push(Transform3D(Basis(Vector3.BACK, s * PI * 0.5), Vector3(s * 0.30, ear, -inn + 0.36)))
		k.lathe("bron", PackedVector2Array([v2(0.018, 0.0), v2(0.022, 0.030), v2(0.034, 0.066), v2(0.060, 0.098), v2(0.082, 0.112), v2(0.086, 0.114), v2(0.080, 0.118), v2(0.056, 0.104), v2(0.030, 0.072), v2(0.016, 0.036), v2(0.0, 0.026)]), 32)
		k.pop()
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(s * 0.62, ear + 0.05, -inn)))
		k.lathe("bron", PackedVector2Array([v2(0.060, 0.0), v2(0.058, 0.007), v2(0.018, 0.012)]), 20)
		k.pop()
	k.pop()
	var mid := own(0, -73.0)
	z.probe(Vector3(mid.x, y + 1.8, mid.y), Vector3(2.0 * inn, 3.6, 2.0 * inn), {"interior": true, "box": true, "ambc": Color(0.62, 0.60, 0.57), "ambe": 0.20, "off": Vector3(0, 0.1, 0)}).rotation.y = -PI * 0.25
	var st := own(0, -69.0)
	Sets.flight(z, Vector3(st.x, y, st.y), v2(-Q, Q), 2.5, y, 1.75, {"key": BLACK, "nose": BLACK, "land": 0.0})
	var e2 := own(0, -73.0 - inn + 0.55)
	z.thing({"id": "night.measure", "p": Vector3(e2.x, y + 0.6, e2.y), "kind": "sit", "reach": 2.4})
	z.use(Vector3(e2.x, y + 1.2, e2.y), "Lean in between", func() -> bool:
		if z.host != null:
			z.host.sound("breath", z.to_global(Vector3(e2.x, y + 1.2, e2.y)), -4.0)
		return true, {"reach": 2.4})


# ------------------------------------------------------------------ black sand, raked
const WILLOWS := [[-27.0, -36.0, 0.95, 0.92], [2.6, -43.6, 0.85, 0.74], [-36.6, -22.6, 0.80, 0.68]]
const STONES := [[-1.6, -36.6, 0.75], [0.3, -37.8, 0.4], [-22.6, -29.4, 0.62], [-35.8, -40.4, 0.86], [-34.6, -42.0, 0.45], [-9.6, -31.6, 0.55], [12.4, -42.8, 0.6]]
static func _sand(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var poly := PackedVector2Array([own(-14.9, -28.4), own(-14.9, -63.4), v2(19.4, -50.6), v2(-41.8, -50.6), v2(-41.8, -6.6), own(-31.2, -14.0), own(-22.4, -14.0), own(-24.6, -18.8), own(-24.6, -24.6), own(-18.6, -24.8)])
	k.flat("rake", poly, 0.02)
	k.sweep(BLACK, poly, PackedVector2Array([v2(0.0, 0.07), v2(-0.18, 0.07), v2(-0.18, -0.05)]), 0.0, {"closed": true})
	k.sweep(BLACK, poly, PackedVector2Array([v2(0.0, -0.05), v2(0.0, 0.07)]), 0.0, {"closed": true, "flip": true})
	var c: Array = []
	for q: Array in WILLOWS:
		g.put("willow", Vector3(q[0], 0.0, q[1]), INF, q[3])
		c.append(Vector3(q[0], q[1], q[2]))
		k.lathe_at("moss.k", v2(q[0], q[1]), PackedVector2Array([v2(float(q[2]) + 0.05, 0.0), v2(float(q[2]) - 0.1, 0.10), v2(float(q[2]) * 0.5, 0.17), v2(0.0, 0.19)]), 20)
	for j in STONES.size():
		var q: Array = STONES[j]
		_rock(k, Vector3(q[0], 0.0, q[1]), q[2], 40 + j)
		c.append(Vector3(q[0], q[1], float(q[2]) * 1.05))
	c.append(Vector3(TOWER.x, TOWER.y, 4.6))
	var m: ShaderMaterial = z.mats.mat("rake")
	m.set_shader_parameter("n", c.size())
	while c.size() < 24:
		c.append(Vector3.ZERO)
	m.set_shader_parameter("at", PackedVector3Array(c))
	# flat stones to step on, over to the tower
	var rng := RandomNumberGenerator.new()
	rng.seed = 24
	var way := Garden.snake([own(-14.6, -46.0), v2(4.0, -36.4), v2(-4.0, -41.0), v2(TOWER.x + 3.4, TOWER.y + 4.6), v2(TOWER.x + 0.4, TOWER.y + 5.4)], 0.92)
	for j in way.size():
		var p := way[j]
		var d := (way[mini(j + 1, way.size() - 1)] - way[maxi(0, j - 1)]).normalized()
		k.push(Transform3D(Basis(Vector3.UP, atan2(d.x, d.y) + rng.randf_range(-0.12, 0.12)), Vector3(p.x, 0, p.y)))
		var s := PackedVector2Array()
		for i in 9:
			var a := TAU * i / 9.0
			s.append(v2(signf(cos(a)) * pow(absf(cos(a)), 0.6) * 0.44, signf(sin(a)) * pow(absf(sin(a)), 0.6) * 0.31) * rng.randf_range(0.90, 1.06))
		k.prism(PALE, s, -0.02, 0.070, {"ch": 0.018, "bot": false})
		k.pop()
	z.thing({"id": "night.sand", "p": Vector3(own(-14.4, -40).x, 0.4, own(-14.4, -40).y), "kind": "look", "reach": 3.0})
	# behind it all, a dark hedge, so that the wall is not seen, and in it ten places to sit where one is not seen either
	Garden.high_hedge(z, v2(-43.0, -52.6), v2(24.2, -52.6), 7.0, 1.9, {"leaf": "leaf.n", "key": "sprig.n", "bay": 6.4, "in": func(p: Vector3, yaw: float) -> void:
		k.push(Transform3D(Basis(Vector3.UP, yaw), p))
		k.bx(BLACK, -0.62, 0.0, -0.30, 0.62, 0.44, 0.20, 0.012, "b")
		k.sol_box(-0.62, 0.0, -0.30, 0.62, 0.44, 0.20)
		k.pop()
		z.thing({"id": "night.nook", "p": p + Vector3(0, 0.5, 0), "kind": "sit", "reach": 1.8})})


## a stone that lies as it was found: angular, half in the ground
static func _rock(k: Cd, p: Vector3, r: float, seed_: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var n := 7
	var rows: Array = []
	var turn := rng.randf() * TAU
	var lean := v2(rng.randf_range(-0.25, 0.25), rng.randf_range(-0.2, 0.2)) * r
	var hs := [0.0, 0.42, 0.80, 0.97]
	var ws := [1.0, 0.94, 0.66, 0.30]
	var wob := PackedFloat32Array()
	for i in n:
		wob.append(rng.randf_range(0.74, 1.14))
	k.push(Transform3D(Basis(Vector3.UP, turn), p))
	for j in 4:
		var s := PackedVector2Array()
		for i in n:
			var a := TAU * i / n
			s.append(v2(cos(a) * 1.0, sin(a) * 0.68) * r * float(ws[j]) * wob[i] + lean * float(hs[j]))
		rows.append([s, r * 0.95 * float(hs[j])])
	k.loft(BLACK, rows, false, {"top": true})
	k.pop()
	k.sol_cyl(p, r * 0.75, r * 0.95)


# ------------------------------------------------------------------ the Tower of Ears
## it draws the wind down to the ice: six slots a side, and in every slot a pipe, which sounds before a storm. *And 'mid this tumult Kubla heard from far ancestral voices
## prophesying war*: it has prophesied eleven, of which there were two *(p)*. The poles are the builders'; they were left in for the next time
const TOWER := Vector2(-14, -43.6)
static func _tower(z: Node3D, k: Cd) -> void:
	var h := 3.4
	var mid := 20.4
	var top := 28.2
	var st := {"lean": 0.032, "foot": [[BLACK, 1.1, 0.10]], "body": LIME, "bands": [], "frieze": {}, "cap": BLACK, "crest": ""}
	var ops := {}
	for e in 4:
		ops[e] = [{"x": 0.0, "y": 12.6, "w": 0.34, "h": 1.5, "head": "flat", "orders": [], "rev": "void", "deep": 0.5, "fill": "void", "fill_d": 0.46, "pic": false}]
	ops[2] = (ops[2] as Array) + [{"x": 0.0, "w": 1.05, "h": 2.2, "head": "flat", "door": true, "orders": [[0.16, -0.03, BLACK]], "rev": BLACK, "deep": 0.55, "fill": "tarr", "fill_d": 0.40, "pic": false, "shut": true}]
	Shell.block(z, Cd.rect2(TOWER.x - h, TOWER.y - h, TOWER.x + h, TOWER.y + h), 0.0, mid, st, ops, {"bare": true, "behind": false, "gold": "", "roof": BLACK})
	var c := Vector3(TOWER.x, 0, TOWER.y)
	var i := h - 0.032 * mid - 0.05
	var n := 6
	var pier := 0.34
	var gap := (2.0 * i - pier * (n + 1)) / n
	for e in 4:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * e), c))
		var holes: Array = []
		for j in n:
			var x := -i + pier + gap * 0.5 + (gap + pier) * j
			holes.append(Cd.moved(Cd.outline("persian", gap, 5.6, 5), v2(x, mid + 0.7)))
		k.skin(LIME, -i, i, mid - 0.05, top, holes, i)
		k.quad("void", Vector3(-i + 0.1, mid, i - 0.62), Vector3(i - 0.1, mid, i - 0.62), Vector3(i - 0.1, top - 0.3, i - 0.62), Vector3(-i + 0.1, top - 0.3, i - 0.62), Vector3(0, 0, 1))
		for j in n:
			var x := -i + pier + gap * 0.5 + (gap + pier) * j
			k.rule(LIME, Cd.up3(holes[j], i), Cd.up3(holes[j], i - 0.60), -1.0, true, 0.5)
			var L := 3.9 + 0.22 * ((j * 5 + e * 7) % 6)
			k.tube("bron.d", PackedVector3Array([Vector3(x, mid + 0.70, i - 0.38), Vector3(x, mid + 0.70 + L, i - 0.38)]), gap * 0.34, 10)
			k.bx("void", x - gap * 0.20, mid + 1.45, i - 0.38 + gap * 0.27, x + gap * 0.20, mid + 1.56, i - 0.38 + gap * 0.36, 0.0, "ntbew")
		for y: float in [mid + 0.30, top - 0.62]:
			for j in 5:
				var x := -i * 0.8 + i * 0.4 * j
				k.tube("beam.k", PackedVector3Array([Vector3(x, y, i - 0.2), Vector3(x, y + 0.02 * sin(j * 3.0 + e), i + 0.95 + 0.12 * sin(j * 2.0 + e * 1.7))]), 0.058, 7, true)
		k.pop()
	k.prism(BLACK, Cd.rect2(c.x - i - 0.10, c.z - i - 0.10, c.x + i + 0.10, c.z + i + 0.10), top, top + 0.16, {"ch": 0.02, "bot": true})
	z.thing({"id": "night.tower", "p": Vector3(c.x, 1.4, c.z + h + 0.5), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the white wood
static func _groves(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var near := Garden.Near.new(Rect2(16, -52, 27, 98), 0.25)
	for w: PackedVector2Array in ways():
		near.add(w, 6.0)
	# (what is left between the ways, the water, the chequer and the Dome's stairs)
	var free := func(x: float, w: float, d: float) -> bool:
		var q := to_own(v2(x, w))
		if near.at(x, w) < d or x > 42.2 or w > 44.0 or w < -51.0:
			return false
		if q.x < 15.2 or q.x < 33.6 and q.y > -58.0 and q.y < -24.8 and q.x - q.y < 73.4 or q.distance_to(v2(0, -73)) < 5.6 or q.y < -63.6 and q.x < 14.6 and q.y > -67.8:
			return false
		if q.distance_to(v2(37.5, 0)) < 9.6 or absf(q.x - 37.5) < 2.4 and q.y > -20.8 and q.y < 0.0 or q.x < 38.0 and q.y > -8.4:
			return false
		return true
	# white trees at even distances, their crowns grown into one: it is lighter under them by night than beside them
	for i in 8:
		for j in 20:
			var p := v2(18.0 + 4.6 * i + (2.3 if j % 2 else 0.0), -49.0 + 4.6 * j)
			if free.call(p.x, p.y, 2.5) and to_own(p).y > -62.0:
				g.put("haze", Vector3(p.x, 0, p.y), INF, 0.62 + 0.06 * sin(i * 2.0 + j * 3.0))
	# and at the water's end black ones, close, behind the white cube
	for q: Array in [[-7.6, -78.6], [-5.0, -80.6], [-2.4, -81.8], [0.4, -82.2], [3.2, -81.6], [5.8, -80.2], [8.2, -78.0], [-9.8, -76.2], [10.2, -75.4]]:
		var p := own(q[0], q[1])
		if p.x < 42.0 and p.y > -51.6:
			g.put("cypress.t", Vector3(p.x, 0, p.y), INF, 0.86 + 0.05 * sin(float(q[0]) * 2.0))
	for q: Array in [[41.6, -4.9], [41.6, 4.9], [24.6, 25.0], [31.0, 18.6]]:      # by the iwan, and at the foot of the Dome's stair
		g.put("cypress", Vector3(q[0], 0, q[1]), INF, 0.95)
	Garden.field(z, Rect2(14, -52, 29, 96), 0.36, func(x: float, w: float) -> String:
		if not free.call(x, w, 1.75):
			return ""
		var company := 0      # (none stands by itself in a corner that the ways have left)
		for q: Vector2 in [v2(0.8, 0.0), v2(-0.8, 0.0), v2(0.0, 0.8), v2(0.0, -0.8)]:
			company += int(free.call(x + q.x, w + q.y, 1.75))
		if company < 2:
			return ""
		var n := sin(x * 0.45 + 1.3 * sin(w * 0.31)) + sin(w * 0.52 + 0.7)
		if n > 0.8:
			return "silver" if g.rng.randf() < 0.80 else ""
		if n < -0.75:
			return "eve" if g.rng.randf() < 0.45 else "silver"
		return "cup.wh" if g.rng.randf() < 0.80 else "edel", 0.0, 1.0)
	# the narrow place between the Dome and the black sand
	Garden.field(z, Rect2(-34, -20, 34, 18), 0.40, func(x: float, w: float) -> String:
		var q := to_own(v2(x, w))
		if q.y < -24.2 or q.y > -13.6 or q.x < -29.8 or q.x > -22.6 or q.x > -25.0 and q.y < -18.4:
			return ""
		return "silver" if g.rng.randf() < 0.7 else "edel", 0.0)


# ------------------------------------------------------------------ the consorts' corner
## behind the Dome, where one comes out of the household by a small door: a tree one can sit in like a tent, a swing, white flowers up the wall; and a way under the Dome's
## front door into the garden, so that nobody need be met
static func _consorts(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var c := v2(-35.6, 36.6)
	var way := Garden.snake([v2(-43.2, 32.0), v2(-40.0, 33.6), v2(-37.2, 41.2), v2(-30.0, 43.0), v2(-21.6, 43.7), v2(-14.0, 45.0), v2(-7.6, 43.6), v2(-3.2, 39.6), own(26.4, 7.4)], 0.8)      # (round the Dome's tower)
	Garden.walk(k, way, 1.7, 0.012, PALE, {})
	Garden.walk(k, PackedVector2Array([own(26.4, 7.6), own(26.4, -8.0), own(33.2, -21.2)]), 1.7, 0.016, PALE, {})
	g.put("willow", Vector3(c.x, 0, c.y), INF, 1.05)
	k.lathe_at(BLACK, c, PackedVector2Array([v2(1.18, 0.0), v2(1.18, 0.42), v2(1.16, 0.44), v2(0.62, 0.44), v2(0.62, 0.0)]), 40)      # (round its trunk)
	k.sol_cyl(Vector3(c.x, 0, c.y), 1.18, 0.44)
	var at := Vector3(c.x + 0.93, 0.4406, c.y + 0.21)      # where one sits there was a word, and it has been scratched out again; and a flower lies in it
	for i in 26:
		var a := 0.5 + 0.9 * sin(i * 5.3)
		var m := at + Vector3(0.0, 0.0, 0.060 * sin(i * 2.1))
		var d := Vector3(cos(a), 0.0, sin(a)) * (0.010 + 0.007 * absf(sin(i * 3.7)))
		k.tube("cu.#8f8a80", PackedVector3Array([m - d, m + d]), 0.0007, 3)
	for i in 5:
		var a := TAU * i / 5.0
		var d := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-d.z, 0, d.x)
		var o := at + Vector3(0.004, 0.004, 0.012)
		k.quad("mu.#d8cbe4", o + d * 0.003, o + d * 0.012 + side * 0.0085 + Vector3(0, 0.003, 0), o + d * 0.021 + Vector3(0, 0.0015, 0), o + d * 0.012 - side * 0.0085 + Vector3(0, 0.003, 0), Vector3.UP)
	k.ball("mu.#d8b13c", at + Vector3(0.004, 0.0065, 0.012), 0.0036, 7, 0.7)
	k.tube("leaffern", PackedVector3Array([at + Vector3(0.0, 0.003, 0.010), at + Vector3(-0.016, 0.0015, 0.035), at + Vector3(-0.020, 0.0012, 0.062)]), 0.0011, 4)
	z.thing({"id": "night.tent", "p": Vector3(c.x + 1.1, 0.5, c.y), "kind": "sit", "reach": 2.0})
	# the swing: two posts, a beam, a plank on ropes, hollowed by nine reigns
	var s := Vector3(-21.0, 0, 39.7)      # (on the grass: the walk is no wider than the chair he comes in, where it goes between the Dome and the wall)
	for e: float in [-1.0, 1.0]:
		k.bx("oak.d", s.x + e * 1.40 - 0.07, 0.0, s.z - 0.07, s.x + e * 1.40 + 0.07, 2.86, s.z + 0.07, 0.008, "b")
		k.tube("oak.d", PackedVector3Array([s + Vector3(e * 1.40, 2.30, 0.0), s + Vector3(e * 0.95, 2.86, 0.0)]), 0.04, 7, true)
		k.sol_box(s.x + e * 1.40 - 0.08, 0, s.z - 0.08, s.x + e * 1.40 + 0.08, 2.8, s.z + 0.08)
	k.bx("oak.d", s.x - 1.75, 2.86, s.z - 0.075, s.x + 1.75, 3.02, s.z + 0.075, 0.010)
	var sw := Cd.new()
	for e: float in [-1.0, 1.0]:
		sw.tube("rope", PackedVector3Array([Vector3(e * 0.46, 0, 0), Vector3(e * 0.46, -2.42, 0)]), 0.012, 6)
	sw.bx("oak", -0.52, -2.42, -0.14, 0.52, -2.385, 0.14, 0.010)
	var node: Node3D = z.mover("Swing", sw, Transform3D(Basis.IDENTITY, s + Vector3(0, 2.86, 0)), false)
	var t := [0.0]
	z.tick(func(dt: float) -> void:
		t[0] = float(t[0]) + dt
		if node != null:
			node.rotation.x = 0.030 * sin(float(t[0]) * 1.9))
	z.thing({"id": "night.swing", "p": s + Vector3(0, 0.6, 0), "kind": "sit", "reach": 2.0})
	var near := Garden.Near.new(Rect2(-44, 24, 50, 22), 0.25)
	near.add(way, 3.0)
	Garden.field(z, Rect2(-43, 25, 48, 19.4), 0.34, func(x: float, w: float) -> String:
		var q := to_own(v2(x, w))
		if near.at(x, w) < 1.25 or v2(x, w).distance_to(c) < 2.2 or absf(x - s.x) < 1.9 and absf(w - s.z) < 1.3:
			return ""
		if q.y < 22.2 or q.x < 13.4 and q.y < 31.7 or q.distance_to(v2(37.5, 0)) < 9.5 or q.x > 21.0 and q.y < 6.0:
			return ""
		return ["cup.wh", "cup.wh", "eve", "silver", "cup.wh", "edel"][int(g.rng.randf() * 5.999)], 0.0, 1.05)
	# white flowers up the Dome's back, which is plain
	var a0 := own(-12.6, 31.55)
	var b0 := own(12.6, 31.55)
	var fr := Cd.wall_frame(a0, b0, own(0, 40), 0.0)
	for q: Array in [[3.0, 3.4], [8.6, 5.2], [14.0, 2.8], [19.4, 4.6]]:
		g.climb(fr, PackedVector2Array([v2(q[0], 0.1), v2(float(q[0]) + 0.3, float(q[1]) * 0.55), v2(float(q[0]) + 1.6, q[1]), v2(float(q[0]) + 3.4, float(q[1]) + 0.4)]), 0.8, "cup.wh", {"green": "sprig.n", "share": 0.5})
	for q: Array in [[-40.6, 27.8], [-28.4, 39.4], [-0.9, 43.2], [2.4, 43.2]]:
		g.put("haze", Vector3(q[0], 0, q[1]), INF, 0.5)
