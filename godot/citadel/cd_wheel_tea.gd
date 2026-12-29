extends RefCounted
## THE TEA ROOM (second draft, 2026-12-27). It had tufts of ivy hanging on nothing. Now it is what a tea house is from here to the desert, a platform under a vine, only that it stands
## indoors and under a gold sky: one trunk out of one tub in the corner by the window, trained over the canes, thick where the light comes in and thin by the door, dark grapes in it.
## Three greens: malachite, moss, and bronze that has been wet for a hundred years. Axes: the Wheel House's own.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Joiner := preload("res://citadel/cd_joiner.gd")
const X0 := 9.5
const X1 := 22.0
const TUB := Vector3(21.36, 0.0, -6.34)
const FIRE := Vector3(15.75, 0.0, -2.0)
const CANES := 10      # over the room, and
const RAILS := 13      # along it


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the canes' barrel: x along the room, t from the north wall (0) over to the south wall (PI); `in_` metres below them
static func vault(x: float, t: float, in_ := 0.0) -> Vector3:
	return Vector3(x, 3.9 + (2.15 - in_) * sin(t), -(6.55 - in_) * cos(t))


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var ords := [[0.08, -0.05, "gilt"], [0.24, 0.05, "gn.gr"], [0.06, 0.06, "gilt"]]
	var bay := {"y": 0.9, "w": 2.2, "h": 3.9, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.18, 0.05, "gn.gr"], [0.05, 0.05, "gilt"]], "rev": "mala", "fill_d": 0.4, "pic": true}
	var r := Rooms.dress(z, "wheel.green", {
		"floor": {"key": "serp", "border": [[0.35, "basp"], [0.03, "brass"]]},
		"bands": [[0.0, 0.16, "basp"], [0.16, 1.30, "mala"], [1.30, 1.37, "bron", 0.02], [1.37, 4.9, "ta.#30462c"], [4.9, 4.94, "bron"], [4.94, 99.0, "ta.#253820"]],
		"door": {"h": {"orders": ords, "rev": "mala.d"}, "g": {"orders": ords, "rev": "mala.d"}},
		"wall": [], "ceil": {"k": "flat", "key": "leafg.t"}},      # (old leaf, brown with a century of steam)
		{"win": {1: [bay.merged({"x": -4.5, "fill": "gl.tree", "lamp": [Color(1.0, 0.72, 0.26), 4.6, 9.0, 0.9]}), bay.merged({"x": 4.5, "fill": "gl.river", "lamp": [Color(0.30, 0.66, 1.0), 4.6, 9.0, 0.9]})]}})      # (each lays its own colours before it on the floor)
	_canes(k)
	_vine(z)
	for q: Array in [[12.4, 0.0], [18.9, 0.0]]:      # lamps along the canes' crown throw their light up on the painted sky (there is another floor over it)
		z.area(Vector3(q[0], 5.55, q[1]), Vector3(0, 1, 0), 5.6, 7.0, Color(1.0, 0.90, 0.66), 0.26, 5.0, {"gi": 1.1, "fog": 0.0, "spec": 0.0})
		z.area(Vector3(q[0], 6.15, q[1]), Vector3(0, -1, 0), 5.6, 7.0, Color(0.97, 1.0, 0.84), 0.46, 8.0, {"gi": 1.0, "fog": 0.7, "spec": 0.3})
	# four platforms, matting, a carpet, a rail to lean on; between them the fire and the long table
	var rugs := ["rg.andes", "kl.awayo", "kl.cold", "rg.andes"]
	var j := 0
	for q: Array in [[11.9, -4.3], [19.2, -4.3], [11.9, 4.3], [19.2, 4.3]]:
		k.sb("wal", q[0] - 1.9, 0.0, q[1] - 1.7, q[0] + 1.9, 0.28, q[1] + 1.7, 0.02)
		k.bx("bron", q[0] - 1.91, 0.215, q[1] - 1.71, q[0] + 1.91, 0.232, q[1] + 1.71, 0.0, "tb")
		k.bx("plait", q[0] - 1.80, 0.28, q[1] - 1.60, q[0] + 1.80, 0.297, q[1] + 1.60, 0.0, "b")
		var sx := -1.0 if q[0] < 15.0 else 1.0
		var sz := signf(q[1])
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(q[0], 0.297, q[1])))
		k.put(Parts.rug(k, rugs[j], 2.0, 3.0), Transform3D.IDENTITY)
		k.pop()
		_rail(k, Vector3(q[0] - 1.86, 0.28, q[1] + sz * 1.65), Vector3(q[0] + 1.86, 0.28, q[1] + sz * 1.65))
		_rail(k, Vector3(q[0] + sx * 1.86, 0.28, q[1] - 1.65), Vector3(q[0] + sx * 1.86, 0.28, q[1] + 1.65))
		var r2 := {"c": v2(q[0], q[1]), "y": 0.31}
		Sets.tray(z, r2, 0.0, 0.0, [], {"r": 0.5, "h": 0.30, "key": "copr", "ewer": false, "cups": 0})
		var on := Vector3(q[0], 0.622, q[1])
		for i in 2:      # something sweet and something salt, each tray on a set of its own
			k.put(Parts.dish(k, str([["sweets", "nuts"], ["nuts", "bread"], ["fruit", "nuts"], ["sweets", "bread"]][j][i]), 0.155, "ware.%d" % [3, 6, 0, 2][j]), Transform3D(Basis(Vector3.UP, 1.1 * j), on + Vector3(cos(0.7 + PI * i), 0, sin(0.7 + PI * i)) * 0.30))
		k.put(_teapot(k), Transform3D(Basis(Vector3.UP, 0.75 + 1.9 * j), on))
		for a: float in [1.86, 2.68, 5.02, 5.80]:
			k.put(_teabowl(k, int(a * 10.0) % 2), Transform3D(Basis(Vector3.UP, a), on + Vector3(cos(a), 0, sin(a)) * 0.395))
		Sets.round_seats(z, r2, 0.0, 0.0, 1.05, 4, ["ab.red", "da.#5a2130", "ab.gold", "da.#3a2b52"], 0.8)
		j += 1
	_fire(z)
	_table(k)
	for x: float in [-0.9, 0.9]:
		k.put(stool(k), Transform3D(Basis(Vector3.UP, x), Rooms.p3(r, x, 0.0, 2.3)))
	Rooms.furnish(z, r, [["xanadu_court_card_cabinet", -3.7, -6.55, 0.0], ["xanadu_court_card_cabinet", 2.6, -6.55, 0.0]], {"lacquer": "wal", "stone": "serp"})
	_spring(z, r)
	Sets.shelves(z, r, 2, -4.6, -0.9, 2.2, ["tea", "jars", "tea"], {"n": 4, "wood": "maho"})
	Sets.shelves(z, r, 2, 0.9, 5.6, 2.2, ["tea", "tea", "jars"], {"n": 4, "wood": "maho"})
	_gardeners(z, r)
	for q: Array in [[-3.0, 1.1], [3.2, 1.1]]:
		Sets.hung(z, r, "gourd", q[0], q[1], 6.0, 2.9, 1.1, 8.0, {"s": 1.7, "col": Color(1.0, 0.82, 0.52), "shadow": q[0] < 0.0})
	z.probe(Rooms.p3(r, 0, 3.2, 0), Vector3(12.7, 6.8, 14.2), {"box": true, "interior": true, "off": Vector3(0, -1.0, 0)})
	z.thing({"id": "wheel.tea", "p": Rooms.p3(r, 0.0, 1.0, 1.3), "kind": "use"})
	z.thing({"id": "wheel.vines", "p": Vector3(21.1, 1.55, -6.05), "kind": "look", "reach": 2.8})
	z.thing({"id": "wheel.knife", "p": Vector3(20.50, 1.42, -6.62), "kind": "look", "reach": 2.4})


## cane as thick as a wrist from wall to wall, and thinner along the room, lashed where they cross
static func _canes(k: Cd) -> void:
	var lash := k.piece("tea_lash")
	for q in 4:
		var l := PackedVector3Array()
		for i in 13:
			var a := TAU * i / 12.0
			l.append(Vector3(cos(a) * 0.050 + 0.012 * (q - 1.5), sin(a) * 0.056, (0.020 if q % 2 else -0.020) * cos(a) + 0.008 * (q - 1.5)))
		lash.tube("rope", l, 0.0050, 4)
	for j in CANES:
		var x := X0 + 0.25 + 12.0 * j / (CANES - 1.0)
		var arc := PackedVector3Array([Vector3(x, 0.17, -6.86), Vector3(x, 1.38, -6.80), Vector3(x, 2.70, -6.70)])
		for q in 17:
			arc.append(vault(x, PI * q / 16.0))
		arc.append_array(PackedVector3Array([Vector3(x, 2.70, 6.70), Vector3(x, 1.38, 6.80), Vector3(x, 0.17, 6.86)]))
		k.tube("bamb", arc, 0.034, 8)
		for q in RAILS:
			var t := PI * (q + 0.5) / RAILS
			k.put("tea_lash", Transform3D(Basis(Vector3.RIGHT, t - PI * 0.5), vault(x, t, 0.028)))
	for j in RAILS:
		var t := PI * (j + 0.5) / RAILS
		k.tube("bamb", PackedVector3Array([vault(X0 + 0.05, t, 0.054), vault(X1 - 0.05, t, 0.054)]), 0.021, 6)


## points along a curve through these, about `step` apart
static func along(P: Array, step: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in P.size() - 1:
		var a: Vector3 = P[i]
		var b: Vector3 = P[i + 1]
		var n := maxi(1, ceili(a.distance_to(b) / step))
		for q in n:
			out.append(a.cubic_interpolate(b, P[maxi(i - 1, 0)], P[mini(i + 2, P.size() - 1)], float(q) / n))
	out.append(P[P.size() - 1])
	return out


## a stem of three strands grown round one another
static func _rope(k: Cd, line: PackedVector3Array, r0: float, r1: float, turn: float) -> void:
	var m := line.size()
	for s in 3:
		var l := PackedVector3Array()
		var fat := []
		var gone := 0.0
		for i in m:
			var d := (line[mini(i + 1, m - 1)] - line[maxi(i - 1, 0)]).normalized()
			var u := d.cross(Vector3(0.31, 0.12, 0.94)).normalized()
			var w := d.cross(u)
			if i > 0:
				gone += line[i].distance_to(line[i - 1])
			var a := TAU * s / 3.0 + gone * turn
			var R := lerpf(r0, r1, pow(i / (m - 1.0), 0.8))
			l.append(line[i] + (u * cos(a) + w * sin(a)) * R * 0.52)
			fat.append(R * (0.66 + 0.10 * sin(gone * 9.0 + s * 2.0)))
		k.tube("bark.v", l, fat, 8, true)


static func _vine(z: Node3D) -> void:
	var k: Cd = z.k
	var g: RefCounted = z.grow()
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	# its tub: bronze that somebody has watered for a long time
	k.push(Transform3D(Basis.IDENTITY, TUB))
	k.lathe("bron.d", PackedVector2Array([v2(0.0, 0.07), v2(0.26, 0.07), v2(0.33, 0.12), v2(0.415, 0.30), v2(0.425, 0.46), v2(0.385, 0.60), v2(0.40, 0.635), v2(0.43, 0.65), v2(0.43, 0.68), v2(0.385, 0.685), v2(0.37, 0.60)]), 40)
	for q in 3:
		k.push(Transform3D(Basis(Vector3.UP, TAU * q / 3.0 + 0.5), Vector3.ZERO))
		k.tube("bron.d", PackedVector3Array([Vector3(0, 0.16, 0.30), Vector3(0, 0.08, 0.36), Vector3(0, 0.03, 0.34), Vector3(0, 0.012, 0.38)]), [0.05, 0.042, 0.032, 0.042], 10, true)
		k.pop()
	k.lathe("soil.k", PackedVector2Array([v2(0.382, 0.605), v2(0.26, 0.625), v2(0.10, 0.655), v2(0.0, 0.66)]), 24)
	k.sol_cyl(Vector3.ZERO, 0.43, 0.68)
	k.pop()
	# the stem: up the corner, and over with the first cane
	var stem := along([TUB + Vector3(0, 0.60, 0), TUB + Vector3(0.05, 0.95, 0.03), TUB + Vector3(-0.07, 1.45, -0.10), TUB + Vector3(0.04, 2.05, -0.21), TUB + Vector3(-0.02, 2.75, -0.20), TUB + Vector3(0.09, 3.45, -0.16),
		vault(21.42, 0.10, 0.09), vault(21.34, 0.42, 0.10), vault(21.46, 0.80, 0.09), vault(21.36, 1.22, 0.10), vault(21.45, 1.66, 0.09), vault(21.33, 2.10, 0.10), vault(21.44, 2.55, 0.09), vault(21.40, 2.86, 0.09)], 0.11)
	_rope(k, stem, 0.088, 0.017, 4.6)
	for q in 5:      # its foot in the earth
		var a := TAU * q / 5.0 + 0.7
		k.tube("bark.v", PackedVector3Array([TUB + Vector3(cos(a) * 0.05, 0.74, sin(a) * 0.05), TUB + Vector3(cos(a) * 0.12, 0.665, sin(a) * 0.12), TUB + Vector3(cos(a) * 0.23, 0.62, sin(a) * 0.23)]), [0.045, 0.032, 0.010], 7, true)
	# from it one arm down every cane that runs along the room, shorter the farther from the root
	var far := [6.8, 9.2, 10.4, 11.3, 9.6, 11.5, 8.4, 10.7, 7.4, 9.3, 6.1, 4.4]
	for j in 12:
		var t := PI * (j + 0.5) / RAILS
		var P: Array = []
		var n := ceili(float(far[j]) / 0.55)
		for q in n + 1:
			var x := lerpf(21.38, 21.38 - float(far[j]), float(q) / n)
			var a := q * 1.9 + j
			P.append(vault(x, t + 0.012 * cos(a), 0.095 + 0.035 * sin(a)))
		var arm := along(P, 0.14)
		var fat := []
		for q in arm.size():
			fat.append(lerpf(0.022, 0.0048, float(q) / (arm.size() - 1)) * (1.0 + 0.18 * sin(q * 1.7)))
		k.tube("bark.v", arm, fat, 6, true)
		_shoots(k, g, rng, arm, t)
	# (and up the stem itself, where it has light)
	for q in range(20, stem.size(), 2):
		_shoot(k, g, rng, stem[q], Vector3(-0.5, -0.1 + 0.4 * rng.randf(), rng.randf_range(-0.3, 1.0)).normalized(), rng.randf_range(0.25, 0.55), 0.5)


static func _shoots(k: Cd, g: RefCounted, rng: RandomNumberGenerator, arm: PackedVector3Array, t: float) -> void:
	var side := 1.0
	var q := 2.0
	var across := (vault(0.0, t + 0.05) - vault(0.0, t - 0.05)).normalized()
	while q < arm.size() - 1:
		var p := arm[int(q)]
		var light := clampf((p.x - 10.0) / 11.4, 0.0, 1.0)      # 1 at the window
		var d := (across * side * rng.randf_range(0.6, 1.0) + Vector3(rng.randf_range(-0.9, 0.35), rng.randf_range(-0.40, 0.05), 0)).normalized()
		if absf(p.x - FIRE.x) > 0.55 or absf(p.z - FIRE.z) > 0.75:
			_shoot(k, g, rng, p, d, rng.randf_range(0.32, 0.62) * (0.75 + 0.5 * light), rng.randf_range(0.10, 0.45))
			if rng.randf() < 0.05 + 0.13 * light:      # one that has let go and hangs
				_shoot(k, g, rng, p, Vector3(rng.randf_range(-0.3, 0.3), -0.25, rng.randf_range(-0.3, 0.3)).normalized(), rng.randf_range(0.45, 0.95), 1.6)
			if rng.randf() < 0.10 + 0.22 * light:
				k.put(bunch(k, rng.randi() % 3), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.85, 1.25)), p + Vector3(0, -0.02, 0)))
		side = -side
		q += lerpf(2.6, 0.72, pow(light, 0.8)) * rng.randf_range(0.75, 1.25)


## one summer's growth from p toward d, `long` metres, that hangs the more (`fall`) the farther it goes; its leaves by turns to the left and to the right, small at the tip
static func _shoot(k: Cd, g: RefCounted, rng: RandomNumberGenerator, p: Vector3, d: Vector3, long: float, fall: float) -> void:
	var l := PackedVector3Array()
	var n := maxi(5, ceili(long / 0.068))
	var at := p
	var v := d
	for i in n + 1:
		l.append(at)
		v = (v + Vector3(rng.randf_range(-0.16, 0.16), -0.17 * fall, rng.randf_range(-0.16, 0.16))).normalized()
		at += v * long / n
	var fat := []
	for i in n + 1:
		fat.append(lerpf(0.0042, 0.0012, float(i) / n))
	k.tube("wd.#6d6a34", l, fat, 3)
	for i in range(1, n + 1):
		var u := float(i) / n
		var way := (l[i] - l[i - 1]).normalized()
		var out := way.cross(Vector3.UP).normalized() * (1.0 if i % 2 else -1.0)
		# a leaf holds its face to the window and to the gold, and lets its tip hang
		var face := (Vector3(0.75, 0.80, 0.0) + Vector3(rng.randfn(0.0, 0.38), rng.randfn(0.0, 0.25), rng.randfn(0.0, 0.45))).normalized()
		var tip := (out * 0.8 + way * 0.4 + Vector3(0, -0.75, 0) + Vector3(rng.randf_range(-0.3, 0.3), 0, rng.randf_range(-0.3, 0.3)))
		tip = (tip - face * tip.dot(face)).normalized()
		var s := rng.randf_range(0.95, 1.45) * lerpf(1.0, 0.50, u * u)
		var key := "vine" if rng.randf() > 0.022 else "vine.y"
		if not g.at.has(key):
			g.at[key] = []
		var zz := -tip
		(g.at[key] as Array).append(Transform3D(Basis(face.cross(zz), face, zz).orthonormalized().scaled(Vector3.ONE * s), l[i] + tip * 0.085 * s))


## grapes, nearly black, with the bloom still on them
static func bunch(k: Cd, kind: int) -> String:
	var nm := "tea_grapes_%d" % kind
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 90 + kind
	var L: float = [0.15, 0.19, 0.125][kind]
	p.tube("wd.#6d6a34", PackedVector3Array([Vector3(0, 0, 0), Vector3(0.006, -0.03, 0.002), Vector3(0, -0.06, 0), Vector3(0.002, -L * 0.8, 0)]), 0.0022, 4)
	for i in 34:
		var t := pow((i + 0.5) / 34.0, 0.85)
		var R := lerpf(0.040, 0.006, t * t) * (0.55 + 0.45 * smoothstep(0.0, 0.25, t))
		var a := i * 2.399963
		p.ball("grape", Vector3(cos(a) * R, -0.045 - L * t, sin(a) * R) + Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * 0.004, rng.randf_range(0.0096, 0.0122), 7, 1.08)
	return nm


## a low rail of turned mulberry from a to b
static func _rail(k: Cd, a: Vector3, b: Vector3) -> void:
	if not k.has_part("tea_spindle"):
		var p := k.piece("tea_spindle", 30.0)
		p.lathe("wal.p", PackedVector2Array([v2(0.013, 0.02), v2(0.017, 0.05), v2(0.010, 0.07), v2(0.019, 0.13), v2(0.021, 0.16), v2(0.010, 0.215), v2(0.017, 0.235), v2(0.012, 0.27)]), 10)
		var q := k.piece("tea_post", 30.0)
		q.lathe("wal.p", PackedVector2Array([v2(0.032, 0.0), v2(0.032, 0.10), v2(0.022, 0.12), v2(0.033, 0.20), v2(0.022, 0.27), v2(0.032, 0.29), v2(0.032, 0.35), v2(0.018, 0.365), v2(0.034, 0.40), v2(0.026, 0.43), v2(0.0, 0.442)]), 14)
	var d := b - a
	var L := d.length()
	var yaw := atan2(-d.z, d.x)
	k.push(Transform3D(Basis(Vector3.UP, yaw), a))
	k.bx("wal.p", 0.0, 0.27, -0.022, L, 0.306, 0.022, 0.010, "")
	k.bx("wal.p", 0.0, 0.0, -0.018, L, 0.024, 0.018, 0.004, "b")
	k.sol_box(0.0, 0.0, -0.03, L, 0.40, 0.03)
	k.put("tea_post", Transform3D.IDENTITY)
	k.put("tea_post", Transform3D(Basis.IDENTITY, Vector3(L, 0, 0)))
	var n := roundi(L / 0.118)
	for j in range(1, n):
		k.put("tea_spindle", Transform3D(Basis(Vector3.UP, j * 1.3), Vector3(L * j / n, 0, 0)))
	k.pop()


## The fire: a drum of glazed brick with charcoal in it, a copper as wide as one's arms can go round, and over it a hood of old bronze on three chains, with its pipe up through the vine
static func _fire(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis.IDENTITY, FIRE))
	const R := 0.66
	const H := 0.56
	const N := 8
	var a_ := R * cos(PI / N)
	var w := 2.0 * R * sin(PI / N)
	for j in N:
		k.push(Transform3D(Basis(Vector3.UP, TAU * j / N), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(0, 0, a_)))
		if j % 4 == 0:      # a mouth to the north, and one to the south, for the draught
			var hole := Cd.moved(Cd.outline("persian", 0.30, 0.30, 10), v2(0.0, 0.10))
			k.skin("kash", -w * 0.5, w * 0.5, 0.05, H, [hole], 0.0)
			var back: Array = []
			for zz: float in [0.0, -0.16]:
				back.append(Cd.up3(hole + PackedVector2Array([hole[0]]), zz))
			k.sheet("brk.s", back, true, 1.0, true)
			k.rule("brass", Cd.up3(Cd.grow(hole, 0.022, true), 0.004), Cd.up3(hole, 0.004), 1.0, true)
		else:
			k.skin("kash", -w * 0.5, w * 0.5, 0.05, H, [], 0.0)
		k.bx("basp", -w * 0.5 - 0.012, 0.0, -0.05, w * 0.5 + 0.012, 0.055, 0.022, 0.004, "bn")
		k.bx("copr", -w * 0.5 - 0.014, H - 0.02, -0.06, w * 0.5 + 0.014, H + 0.014, 0.024, 0.006, "n")
		k.pop()
	k.lathe("brk.s", PackedVector2Array([v2(0.0, 0.02), v2(0.50, 0.02), v2(0.52, 0.12), v2(0.50, H)]), 28, 0.0, TAU, true)
	k.band("copr", Cd.ring(N, R, Vector2.ZERO, PI / N), Cd.ring(N, 0.44, Vector2.ZERO, PI / N), H + 0.012)
	k.flat("soil.k", Cd.ring(24, 0.51), 0.125)      # ash and coals
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 64:
		var d := 0.44 * sqrt((i + 0.5) / 64.0)
		var a := i * 2.4
		var hot := rng.randf() < 1.15 - d * 1.9
		k.push(Transform3D(Basis(Vector3(rng.randf(), rng.randf(), rng.randf()).normalized(), rng.randf() * TAU), Vector3(cos(a) * d, 0.155 + 0.06 * (1.0 - d * 2.0) + 0.02 * rng.randf(), sin(a) * d)))
		var s := rng.randf_range(0.022, 0.040)
		k.bx("g.coal" if hot else "burnt", -s, -s * 0.7, -s * 0.8, s, s * 0.7, s * 0.8, 0.005, "")
		k.pop()
	z.omni(FIRE + Vector3(0, 0.26, 0), Color(1.0, 0.36, 0.10), 0.55, 1.5, {"gi": 0.6, "spec": 0.4, "raw": true})
	for s: float in [-1.0, 1.0]:      # what of it falls out on the floor
		z.omni(FIRE + Vector3(0, 0.20, s * 0.78), Color(1.0, 0.40, 0.13), 0.10, 1.1, {"gi": 0.0, "spec": 0.0, "raw": true})
	# the copper, let into the drum's top as far as its belly
	k.lathe("copr", PackedVector2Array([v2(0.0, 0.29), v2(0.20, 0.31), v2(0.36, 0.40), v2(0.435, 0.54), v2(0.45, 0.66), v2(0.425, 0.80), v2(0.375, 0.89), v2(0.36, 0.93), v2(0.40, 0.955), v2(0.405, 0.97), v2(0.355, 0.965), v2(0.345, 0.90)]), 48)
	for q in 26:      # its seam, riveted
		var a := TAU * q / 26.0
		k.ball("copr", Vector3(cos(a) * 0.452, 0.665, sin(a) * 0.452), 0.0085, 6, 0.8)
	k.flat("gz.#8b8a52", Cd.ring(32, 0.352), 0.905)      # tea, with butter in it
	for q in 9:
		k.push(Transform3D(Basis.IDENTITY, Vector3(0.24 * sqrt(q / 9.0) * cos(q * 2.4) + 0.06, 0.9062, 0.24 * sqrt(q / 9.0) * sin(q * 2.4) - 0.05)))
		k.flat("gz.#cdbb6a", Cd.ring(12, 0.016 + 0.012 * (q % 3)), 0.0)
		k.pop()
	# half its lid is on
	var lid: Array = []
	for i in 5:
		var row := PackedVector3Array()
		var t := i / 4.0
		for q in 25:
			var a := lerpf(PI * 0.02, PI * 0.98, q / 24.0) + PI
			row.append(Vector3(cos(a) * 0.40 * t, 0.975 + 0.055 * (1.0 - t * t), sin(a) * 0.40 * t))
		lid.append(row)
	k.sheet("copr", lid, false, 1.0, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.018, -0.17)))
	k.lathe("copr", PackedVector2Array([v2(0.03, 0.0), v2(0.012, 0.018), v2(0.026, 0.045), v2(0.0, 0.062)]), 14)
	k.pop()
	for s: float in [-1.0, 1.0]:      # rings to lift it by
		var l := PackedVector3Array()
		for q in 13:
			var a := TAU * q / 12.0
			l.append(Vector3(s * (0.455 + 0.018 * absf(sin(a))), 0.70 + cos(a) * 0.058, sin(a) * 0.058))
		k.tube("bron.d", l, 0.0085, 6)
	k.tube("copr", PackedVector3Array([Vector3(0.10, 0.88, 0.10), Vector3(0.20, 1.00, 0.24), Vector3(0.33, 1.17, 0.42)]), [0.007, 0.007, 0.010], 7, true)      # the ladle, left in
	k.sol_cyl(Vector3.ZERO, R + 0.03, 1.0)
	Garden.steam(z, FIRE + Vector3(0.0, 1.02, 0.12), 0.16, {"n": 14, "size": 0.62, "up": 0.30, "a": 0.10, "life": 4.0, "far": 24.0})
	# the hood
	k.lathe("copp.k", PackedVector2Array([v2(0.70, 2.30), v2(0.735, 2.31), v2(0.735, 2.36), v2(0.70, 2.38), v2(0.58, 2.50), v2(0.40, 2.72), v2(0.22, 2.98), v2(0.12, 3.14), v2(0.125, 3.17), v2(0.105, 3.19), v2(0.095, 3.21)]), 40)
	for q in 8:      # eight sheets of copper, lapped and riveted
		var a := TAU * q / 8.0 + 0.2
		var seam := PackedVector3Array()
		for u: Vector2 in [v2(0.703, 2.378), v2(0.583, 2.500), v2(0.403, 2.722), v2(0.223, 2.982), v2(0.123, 3.140)]:
			seam.append(Vector3(cos(a) * u.x, u.y, sin(a) * u.x))
		k.tube("copp.k", seam, 0.0052, 5)
		for i in 10:
			var t := (i + 0.5) / 10.0 * 4.0
			var e := seam[mini(int(t), 3)].lerp(seam[mini(int(t), 3) + 1], t - int(t))
			k.ball("copp", e + Vector3(-sin(a), 0.0, cos(a)) * 0.016, 0.0062, 6, 1.0)
	k.lathe("old.k", PackedVector2Array([v2(0.09, 3.10), v2(0.21, 2.95), v2(0.39, 2.69), v2(0.57, 2.47), v2(0.70, 2.31)]), 32, 0.0, TAU, true)
	k.lathe("copp.k", PackedVector2Array([v2(0.092, 3.20), v2(0.092, 6.41)]), 18)
	for y: float in [3.9, 4.7, 5.5]:
		k.lathe("bron", PackedVector2Array([v2(0.094, y), v2(0.106, y + 0.008), v2(0.106, y + 0.034), v2(0.094, y + 0.042)]), 18)
	for q in 3:
		var a := TAU * q / 3.0 + 0.52
		var top := vault(FIRE.x + cos(a) * 0.72, acos(clampf(-(FIRE.z + sin(a) * 0.72) / 6.50, -1.0, 1.0)), 0.05) - FIRE
		k.tube("bron", PackedVector3Array([Vector3(cos(a) * 0.715, 2.37, sin(a) * 0.715), top]), 0.0055, 5)
	k.pop()
	# what it is fed with
	var coal := FIRE + Vector3(-0.98, 0, -0.62)
	k.put(Shed.basket(k, "cu.#141312", 0.24), Transform3D(Basis.IDENTITY, coal))
	for i in 34:
		var d := 0.205 * sqrt((i + 0.5) / 34.0)
		var a := i * 2.4
		var s := rng.randf_range(0.020, 0.036)
		k.push(Transform3D(Basis(Vector3(rng.randf(), rng.randf(), rng.randf()).normalized(), rng.randf() * TAU), coal + Vector3(cos(a) * d, 0.318 - 0.10 * pow(d / 0.205, 2.0), sin(a) * d)))
		k.bx("burnt", -s, -s * 0.6, -s * 0.7, s * 1.4, s * 0.6, s * 0.7, 0.005, "")
		k.pop()
	k.tube("fe", PackedVector3Array([FIRE + Vector3(-0.70, 0.012, -0.98), FIRE + Vector3(-0.20, 0.014, -1.04)]), 0.007, 5, true)
	k.tube("fe", PackedVector3Array([FIRE + Vector3(-0.70, 0.012, -0.95), FIRE + Vector3(-0.20, 0.014, -1.00)]), 0.007, 5, true)


## Whoever buys for the house tastes here: thirteen white cups in a row, thirteen teas, from the first grey light to midnight, and before each of them the leaves it was
static func _table(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(15.75, 0, 1.3)))
	const L := 1.30
	const W := 0.31
	const T := 0.76
	k.bx("maho", -L, T - 0.045, -W, L, T, W, 0.008, "")
	k.bx("maho", -L + 0.10, T - 0.13, -W + 0.05, L - 0.10, T - 0.045, W - 0.05, 0.0, "t")
	for x: float in [-L + 0.12, L - 0.12]:
		for q: float in [-W + 0.06, W - 0.06]:
			k.bx("maho", x - 0.032, 0.0, q - 0.032, x + 0.032, T - 0.045, q + 0.032, 0.005, "tb")
		k.bx("maho", x - 0.018, 0.16, -W + 0.06, x + 0.018, 0.20, W - 0.06, 0.003, "ns")
	k.bx("maho", -L + 0.12, 0.165, -0.02, L - 0.12, 0.195, 0.02, 0.003, "ew")
	k.sol_box(-L, 0.0, -W, L, T, W)
	var tea := ["#cdc48b", "#cbb866", "#c8a94a", "#c39834", "#bb8426", "#ad6d1b", "#9b5715", "#864310", "#6f320d", "#58240b", "#431909", "#301108", "#1f0b06"]
	var cup := k.piece("tea_white", 25.0)
	cup.lathe("gz.#dcd8c8", PackedVector2Array([v2(0.0, 0.004), v2(0.022, 0.0), v2(0.024, 0.006), v2(0.040, 0.022), v2(0.047, 0.050), v2(0.048, 0.056), v2(0.045, 0.056), v2(0.037, 0.022), v2(0.0, 0.012)]), 20)
	var dish := k.piece("tea_dish", 25.0)
	dish.lathe("gz.#dcd8c8", PackedVector2Array([v2(0.0, 0.003), v2(0.030, 0.0), v2(0.052, 0.012), v2(0.054, 0.015), v2(0.030, 0.006), v2(0.0, 0.006)]), 18)
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	for j in 13:
		var x := lerpf(-1.10, 1.10, j / 12.0)
		k.put("tea_white", Transform3D(Basis.IDENTITY, Vector3(x, T, 0.0)))
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, T + 0.040, 0.0)))
		k.flat("gz." + str(tea[j]), Cd.ring(18, 0.0435), 0.0)
		k.pop()
		var at := Vector3(x + rng.randf_range(-0.006, 0.006), T, 0.135)
		k.put("tea_dish", Transform3D(Basis.IDENTITY, at))
		k.push(Transform3D(Basis.IDENTITY, at))
		k.lathe("moss.k" if j < 5 else ("litt" if j < 9 else "soil.k"), PackedVector2Array([v2(0.040, 0.009), v2(0.024, 0.020), v2(0.0, 0.026)]), 9)
		k.pop()
	# a pot, a glass that runs for as long as one lets it draw, and one spoon for all of them
	k.put(Parts.ewer(k, 0.24, "gz.#6c2f22"), Transform3D(Basis(Vector3.UP, 0.7), Vector3(-1.17, T, -0.18)))
	k.put(Parts.ewer(k, 0.21, "gz.#6c2f22"), Transform3D(Basis(Vector3.UP, -0.4), Vector3(-0.93, T, -0.20)))
	k.tube("silv", PackedVector3Array([Vector3(0.62, T + 0.008, -0.12), Vector3(0.74, T + 0.010, -0.155)]), 0.0028, 5, true)
	k.push(Transform3D(Basis(Vector3.UP, 0.25), Vector3(0.60, T + 0.006, -0.114)))
	k.lathe("silv", PackedVector2Array([v2(0.0, 0.0), v2(0.014, 0.002), v2(0.020, 0.008), v2(0.013, 0.004), v2(0.0, 0.003)]), 14)
	k.pop()
	k.bx("ln.#cfc6ae", 0.86, T, -0.24, 1.16, T + 0.012, -0.08, 0.003, "b")
	k.pop()


## for tea with butter in it: beaten copper, tinned within, brass about its neck and foot, and the spout set so low that it is the thin tea that comes first
static func _teapot(k: Cd) -> String:
	if k.has_part("teapot"):
		return "teapot"
	var p := k.piece("teapot", 45.0)
	Parts.turn(p, "copr", [[0.060, 0.0], [0.062, 0.008], [0.050, 0.016], [0.074, 0.034], [0.094, 0.066], [0.097, 0.096], [0.083, 0.128], [0.055, 0.150], [0.043, 0.168], [0.046, 0.196], [0.052, 0.202]], 28)
	Parts.turn(p, "brass", [[0.0615, 0.0065], [0.0655, 0.009], [0.0615, 0.0125]], 28)
	Parts.turn(p, "brass", [[0.0475, 0.156], [0.0515, 0.161], [0.0455, 0.167]], 28)
	Parts.turn(p, "brass", [[0.0535, 0.200], [0.0545, 0.205], [0.046, 0.214], [0.024, 0.224], [0.010, 0.230], [0.007, 0.240], [0.013, 0.250], [0.010, 0.262], [0.0, 0.268]], 24)
	var sp := Cd.bend(PackedVector3Array([Vector3(0.084, 0.060, 0), Vector3(0.140, 0.074, 0), Vector3(0.150, 0.140, 0), Vector3(0.196, 0.186, 0)]), 0.035, 5)
	var rr: Array = []
	for i in sp.size():
		rr.append(lerpf(0.021, 0.0095, float(i) / (sp.size() - 1)))
	p.tube("copr", sp, rr, 12, false)
	p.tube("brass", PackedVector3Array([Vector3(0.190, 0.181, 0), Vector3(0.198, 0.188, 0)]), 0.0125, 12, false)
	p.tube("brass", Cd.bend(PackedVector3Array([Vector3(-0.050, 0.184, 0), Vector3(-0.118, 0.200, 0), Vector3(-0.138, 0.112, 0), Vector3(-0.088, 0.066, 0)]), 0.040, 5), 0.0062, 8, true)
	p.tube("brass", PackedVector3Array([Vector3(-0.012, 0.236, 0), Vector3(-0.052, 0.226, 0), Vector3(-0.074, 0.200, 0)]), 0.0016, 5)      # (so that the lid stays with the pot)
	return "teapot"


## turned from the knot of a birch and lined with silver, as they are carried in the coat from house to house; one is fresh filled, one half drunk
static func _teabowl(k: Cd, which: int) -> String:
	var nm := "teabowl_%d" % which
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 25.0)
	Parts.turn(p, "wal.o" if which == 0 else "maho", [[0.022, 0.0], [0.024, 0.005], [0.021, 0.009], [0.036, 0.017], [0.050, 0.033], [0.054, 0.047], [0.0545, 0.050]], 20)
	Parts.turn(p, "silv", [[0.0545, 0.050], [0.0525, 0.0515], [0.0490, 0.036], [0.034, 0.020], [0.0, 0.015]], 20)
	Parts.turn(p, "silv", [[0.0235, 0.0025], [0.0262, 0.0045], [0.0235, 0.0065]], 20)
	p.flat("gz.#8b8a52", Cd.ring(18, 0.0495 if which == 0 else 0.0425), 0.041 if which == 0 else 0.027)
	return nm


static func stool(k: Cd) -> String:
	if k.has_part("tea_stool"):
		return "tea_stool"
	var p := k.piece("tea_stool", 40.0)
	p.lathe("maho", PackedVector2Array([v2(0.0, 0.385), v2(0.165, 0.385), v2(0.185, 0.395), v2(0.188, 0.42), v2(0.175, 0.43), v2(0.0, 0.43)]), 26)
	p.lathe("ab.red", PackedVector2Array([v2(0.172, 0.43), v2(0.178, 0.445), v2(0.150, 0.468), v2(0.0, 0.476)]), 22)
	for j in 3:
		var a := TAU * j / 3.0
		p.tube("maho", PackedVector3Array([Vector3(cos(a) * 0.11, 0.39, sin(a) * 0.11), Vector3(cos(a) * 0.185, 0.0, sin(a) * 0.185)]), [0.021, 0.015], 8, true)
	p.sol_cyl(Vector3.ZERO, 0.19, 0.46)
	return "tea_stool"


## Water for it, from the wall: a slab of white stone cut in scales, and the water comes down over it as thin as a cloth, into a trough one can put a can under
static func _spring(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	Sets.on(z, r, 0, func(_L: float) -> void:
		# what it is let into: green stone, with the head the doors have, and a line round it
		var back := Cd.outline("persian", 1.56, 2.62, 12)
		k.plate("serp", back, 0.085)
		k.rule("serp", Cd.up3(back, 0.085), Cd.up3(back, 0.0), 1.0, false, 0.75)
		var line := Cd.up3(Cd.moved(Cd.outline("persian", 1.40, 2.50, 12), v2(0, 0.02)), 0.087)
		k.tube("bron", line, 0.0065, 6)
		# the lip it comes over: a gutter of bronze, as wide as the slab
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, 2.03, 0.155)))
		k.lathe("bron", PackedVector2Array([v2(0.062, -0.46), v2(0.066, -0.44), v2(0.066, 0.44), v2(0.062, 0.46), v2(0.0, 0.46)]), 20)
		k.pop()
		# the slab: thirteen rows of scales
		var slab: Array = []
		var wet: Array = []
		for j in 79:
			var t := j / 78.0
			var row := PackedVector3Array()
			var film := PackedVector3Array()
			for i in 33:
				var x := lerpf(-0.43, 0.43, i / 32.0)
				var at := t * 13.0
				var n := floorf(at)
				var sc := fposmod(x / 0.1075 + 0.5 * fposmod(n, 2.0), 1.0) - 0.5
				var out := 0.026 * (at - n) * (1.0 - 1.7 * sc * sc)
				var q := Vector3(x, 1.99 - 1.50 * t, 0.165 + 0.27 * t + 0.05 * t * t + out)
				row.append(q)
				film.append(Vector3(x * 0.965, q.y + 0.003, q.z + 0.0095))
			slab.append(row)
			wet.append(film)
		k.sheet("cal.o", slab, false, -1.0)
		k.sheet("wa.fall", wet, false, -1.0)
		for s: float in [-1.0, 1.0]:      # its cheeks, which step out as it does
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.485, 0, 0)))
			Joiner.cut(k, "cal.o", PackedVector2Array([v2(-0.62, 0.0), v2(-0.62, 0.66), v2(-0.555, 0.70), v2(-0.555, 0.80), v2(-0.47, 0.90), v2(-0.42, 1.30), v2(-0.36, 1.66), v2(-0.30, 1.90), v2(-0.25, 1.96), v2(-0.25, 2.10), v2(-0.08, 2.10), v2(-0.08, 0.0)]), -0.052, 0.052)
			k.pop()
			k.ball("bron", Vector3(s * 0.485, 2.135, 0.165), 0.048, 14, 1.05)
		k.sol_box(-0.54, 0.0, 0.0, 0.54, 2.1, 0.46)
		# the trough: one stone, hollowed; a groove worn into its rim where the cans are lifted out
		var a := PackedVector2Array([v2(-0.80, 0.42), v2(0.80, 0.42), v2(0.80, 0.98), v2(0.72, 1.06), v2(-0.72, 1.06), v2(-0.80, 0.98)])
		var b := Cd.inset(a, 0.075)
		k.prism("serp", a, 0.0, 0.445, {"top": false})
		k.band("cal.o", a, b, 0.447, true)
		k.prism("serp", b, 0.16, 0.445, {"top": false, "in": true})
		k.flat("wa.basin", b, 0.385)
		k.sol_box(-0.80, 0.0, 0.42, 0.80, 0.445, 1.06)
		# what is too much for it leaves by a pipe at its end, and there the cans wait
		var pipe := Vector3(0.79, 0.372, 0.76)
		k.tube("bron", PackedVector3Array([pipe, pipe + Vector3(0.10, 0.004, 0), pipe + Vector3(0.155, -0.020, 0)]), [0.021, 0.019, 0.021], 12)
		k.flat("serp", Cd.rect2(0.82, 0.52, 1.30, 1.00), 0.004)
		for i in 7:
			k.flat("void", Cd.rect2(0.87, 0.563 + 0.062 * i, 1.25, 0.589 + 0.062 * i), 0.0052)
		var can := _can(k)
		k.put(can, Transform3D(Basis(Vector3.UP, 2.5), Vector3(0.995, 0.006, 0.76)))
		k.put(can, Transform3D(Basis(Vector3.UP, 1.1), Vector3(1.03, 0.0, 1.32)))
		k.put(can, Transform3D(Basis(Vector3.UP, -0.4), Vector3(1.40, 0.0, 1.12)))
		var f := Flow.new()
		f.pour(pipe + Vector3(0.160, -0.030, 0), Vector3(0.16, -0.05, 0), 0.20, 0.0085, 3, 5)
		f.build(z, "TeaSpring", {"opacity": 0.75, "far": 14.0})
		z.hears("sheet", Vector3(0, 0.7, 0.5), 45.0))


## what the gardeners carry it in: copper, a long neck, a rose at the end of it as big as a hand
static func _can(k: Cd) -> String:
	var nm := "tea_can"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 26.0)
	Parts.turn(p, "copp", [[0.0, 0.004], [0.088, 0.0], [0.094, 0.008], [0.102, 0.120], [0.096, 0.215], [0.078, 0.240], [0.082, 0.250], [0.074, 0.250], [0.086, 0.210], [0.090, 0.120], [0.0, 0.110]], 26)
	for y: float in [0.030, 0.185]:
		Parts.turn(p, "copp.k", [[0.096, y - 0.008], [0.1035, y - 0.005], [0.1035, y + 0.005], [0.096, y + 0.008]], 26)
	p.tube("copp", PackedVector3Array([Vector3(0, 0.060, 0.085), Vector3(0, 0.140, 0.190), Vector3(0, 0.260, 0.300), Vector3(0, 0.330, 0.352)]), [0.018, 0.0135, 0.0115, 0.0120], 12)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.62), Vector3(0, 0.328, 0.350)))
	Parts.turn(p, "copp.k", [[0.011, 0.0], [0.020, 0.010], [0.050, 0.034], [0.052, 0.040], [0.0, 0.050]], 22)
	p.pop()
	p.tube("copp.k", PackedVector3Array([Vector3(0, 0.180, 0.098), Vector3(0, 0.232, 0.210)]), 0.0045, 6)
	p.tube("copp", PackedVector3Array([Vector3(0, 0.060, -0.095), Vector3(0, 0.130, -0.175), Vector3(0, 0.270, -0.165), Vector3(0, 0.345, -0.060), Vector3(0, 0.330, 0.045), Vector3(0, 0.244, 0.074)]), [0.0085, 0.0095, 0.0100, 0.0105, 0.0095, 0.0080], 8)
	return nm


## what nine gardeners leave about: the ladder, shears, a basket of what came off; and the feather that belongs to the one for the sky
static func _gardeners(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(21.2, 0.0, 2.05)))      # (against the wall between the window and the door)
	k.put(Craft.ladder(k, 3.6, 0.72), Transform3D.IDENTITY)
	k.sol_box(-0.26, 0.0, -0.72, 0.26, 2.2, 0.05)
	k.pop()
	k.put(Shed.basket(k, "leaf", 0.23), Transform3D(Basis.IDENTITY, Vector3(20.62, 0, 2.32)))
	for q in 3:
		k.put(bunch(k, q), Transform3D(Basis(Vector3.RIGHT, 1.25) * Basis(Vector3.UP, q * 2.0), Vector3(20.55 + 0.08 * q, 0.335, 2.24 + 0.05 * q)))
	k.put(Craft.shears(k), Transform3D(Basis(Vector3.UP, 0.8), Vector3(20.30, 0.006, 2.02)))
	# the knife, on its own nail
	k.push(Transform3D(Basis.IDENTITY, Vector3(20.50, 1.50, -6.955)))
	k.lathe_z("bron.d", Vector3(0, 0, 0), 0.007, 0.045, 8)
	k.tube("rope", PackedVector3Array([Vector3(0, 0.004, 0.03), Vector3(-0.012, -0.045, 0.03), Vector3(0.0, -0.085, 0.03), Vector3(0.012, -0.045, 0.03), Vector3(0, 0.004, 0.03)]), 0.0022, 4)
	k.tube("horn", PackedVector3Array([Vector3(0, -0.075, 0.03), Vector3(0.006, -0.12, 0.03), Vector3(0.0, -0.175, 0.03)]), [0.010, 0.0135, 0.011], 9, true)
	var blade := PackedVector2Array([v2(0.007, -0.172), v2(0.011, -0.215), v2(0.004, -0.250), v2(-0.020, -0.272), v2(-0.030, -0.266), v2(-0.008, -0.246), v2(-0.003, -0.215), v2(-0.007, -0.172)])
	k.plate("steel", blade, 0.031, {"back": 0.028})
	k.pop()
	# the feather
	k.push(Transform3D(Basis(Vector3.BACK, 0.135), Vector3(10.02, 0.0, 2.55)))
	k.tube("bamb", PackedVector3Array([Vector3.ZERO, Vector3(0.012, 1.7, 0), Vector3(0, 3.35, 0)]), [0.014, 0.012, 0.007], 7, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 54:
		var y := lerpf(3.05, 3.46, i / 53.0)
		var a := i * 2.4
		var d := Vector3(cos(a), lerpf(0.15, 1.6, i / 53.0), sin(a)).normalized()
		var L := rng.randf_range(0.10, 0.15)
		var q := Vector3(0, y, 0)
		var w := d.cross(Vector3(-sin(a), 0, cos(a))).normalized()
		var sd := d.cross(w).normalized()
		var e := q + d * L + Vector3(0, -0.055, 0)
		var m := q + d * L * 0.6
		for s: float in [-1.0, 1.0]:
			k.face("wo.#b9ad97", PackedVector3Array([q, m + sd * 0.016, e, m - sd * 0.016]), w * s)
	k.pop()
