extends RefCounted
## THE ENVOYS' HOUSE (2026-12-24): the world, as they surely like it. Every people Xanadu has to do with has a room here, fitted out by somebody who has never been there,
## from what is said of them, with the greatest care and not a grain of malice. The hall between the rooms is where one is received: how, is inlaid in its floor, step for
## step, in each country's colour. Behind it all lies a pantry with a stove, four good beds and one table: that is where the ambassadors live.
## Axes: the zone's own (origin (-181, 0.4, 145)); the porch is in the east, towards the Garden of the Rills.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Abroad := preload("res://citadel/cd_envoys_rooms.gd")

const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(1.0, 0.97, 0.92)
const EVE := {"role": "eve", "by": 0.0}
const PINK := "pt.#f0bdb6"             # the one colour that is in nobody's flag: it took the office of protocol two winters
const HUE := ["cr", "go", "sf", "gr", "vi", "tq"]          # the Republic, Yuni, the Historians, Dalab, Voth, the Lizardmen
const ROOM := ["iron", "school", "monk", "god", "voth", "wet"]
const DOOR := [[-13.0, -7.0], [2.0, -7.0], [13.0, -7.0], [2.0, 7.0], [13.0, 7.0], [-13.0, 7.0]]
const PEND := Vector2(-17.0, 0.0)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	_hall(z, k)
	_porch(z, k)
	Abroad.iron(z)
	Abroad.school(z)
	Abroad.monk(z)
	Abroad.wet(z)
	Abroad.god(z)
	Abroad.voth(z)
	_passage(z, k)
	_pantry(z, k)
	z.bounce(Vector3(1.4, 4.0, 0.0), Vector3(45.6, 8.6, 18.4), {"interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-1.5, 2.5, -14.7), Vector3(39.6, 5.6, 13.4), {"interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-1.5, 2.5, 14.7), Vector3(39.6, 5.6, 13.4), {"interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(7.1, 2.5, -28.1), Vector3(22.4, 5.6, 12.4), {"interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("airs", [
		{"box": AABB(Vector3(-21.4, -0.5, 8.0), Vector3(16.8, 6.0, 13.4)), "exp": 1.0, "fog": 6.0},
		{"box": AABB(Vector3(-21.4, -0.5, -21.4), Vector3(16.8, 6.0, 13.4)), "exp": 1.0, "fog": 1.0}])
	z.set_meta("start", [Vector3(17.2, 0.05, 0.0), 90.0])


# ------------------------------------------------------------------ the signs and the feet
## what stands for each country, a hand high (0.3 m across), lying in the xy plane and facing +z
static func sign_of(k: Cd, j: int, key := "", s := 1.0) -> String:
	var c: String = key if key != "" else "lq." + HUE[j]
	var nm := "land_%d_%s_%d" % [j, c, int(s * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.push(Transform3D(Basis.IDENTITY.scaled(Vector3(s, s, s)), Vector3.ZERO))
	match j:
		0:      # three swords, their pommels together
			for i in 3:
				p.push(Transform3D(Basis(Vector3.BACK, TAU * i / 3.0), Vector3.ZERO))
				p.plate(c, PackedVector2Array([v2(-0.0085, 0.045), v2(-0.0095, 0.130), v2(0.0, 0.155), v2(0.0095, 0.130), v2(0.0085, 0.045)]), 0.006)
				p.plate(c, PackedVector2Array([v2(-0.030, 0.038), v2(-0.030, 0.047), v2(0.030, 0.047), v2(0.030, 0.038)]), 0.007)
				p.plate(c, PackedVector2Array([v2(-0.0055, 0.010), v2(-0.0055, 0.040), v2(0.0055, 0.040), v2(0.0055, 0.010)]), 0.006)
				p.pop()
			p.plate(c, Cd.ring(14, 0.015), 0.008)
		1:      # the figure of straight lines
			for i in 7:
				var a := lerpf(-0.11, 0.11, i / 6.0)
				for f: float in [1.0, -1.0]:
					var d := v2(-a * 1.5 * f - a * f * 0.0, 0.26).normalized()
					var e := v2(d.y, -d.x) * 0.006
					var p0 := v2(a * f, -0.13)
					var p1 := v2(-a * f * 0.72, 0.13)
					p.plate(c, PackedVector2Array([p0 - e, p1 - e, p1 + e, p0 + e]), 0.005 if f > 0.0 else 0.006)
			for y: float in [-0.13, 0.13]:
				var w := 0.125 if y < 0.0 else 0.095
				p.plate(c, PackedVector2Array([v2(-w, y - 0.012), v2(-w, y + 0.012), v2(w, y + 0.012), v2(w, y - 0.012)]), 0.007)
		2:      # a glass with the sand half way
			for f: float in [1.0, -1.0]:
				p.plate(c, PackedVector2Array([v2(-0.105, f * 0.145), v2(-0.105, f * 0.120), v2(0.105, f * 0.120), v2(0.105, f * 0.145)]), 0.007)
				p.plate(c, PackedVector2Array([v2(0.0, 0.0), v2(-0.055, f * 0.062), v2(-0.070, f * 0.112), v2(0.070, f * 0.112), v2(0.055, f * 0.062)]), 0.005)
		3:      # one eye, and it shines
			p.plate(c, Cd.outline("almond", 0.13, 0.26, 12).duplicate(), 0.0)
			for i in 12:
				var a := TAU * (i + 0.5) / 12.0
				var d := v2(cos(a), sin(a))
				var e := v2(-d.y, d.x) * 0.011
				p.plate(c, PackedVector2Array([d * 0.092 - e, d * 0.148, d * 0.092 + e]), 0.005)
			p.plate(c, Cd.ring(18, 0.078), 0.006)
			p.plate("pt.wh", Cd.ring(16, 0.052), 0.008)
			p.plate("pt.bk", Cd.ring(12, 0.026), 0.010)
		4:      # a lozenge in a lozenge
			for q: Array in [[0.15, c, 0.005], [0.105, "pt.wh", 0.007], [0.062, c, 0.009]]:
				p.plate(q[1], PackedVector2Array([v2(0, -q[0]), v2(-float(q[0]) * 0.72, 0), v2(0, q[0]), v2(float(q[0]) * 0.72, 0)]), q[2])
		5:
			_claw(p, c, 0.9, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.02, 0.005)))
	p.pop()
	return nm


## three toes and their claws; lies on the ground pointing to -z
static func _claw(p: Cd, c: String, s: float, xf: Transform3D) -> void:
	p.push(xf)
	p.push(Transform3D(Basis.IDENTITY.scaled(Vector3(s, s, s)), Vector3.ZERO))
	p.flat(c, PackedVector2Array([v2(-0.045, 0.135), v2(0.0, 0.155), v2(0.045, 0.135), v2(0.062, 0.05), v2(0.045, 0.0), v2(-0.045, 0.0), v2(-0.062, 0.05)]), 0.0, true)
	for i in 3:
		var a := (i - 1) * 0.55
		var d := v2(sin(a), -cos(a))
		var n := v2(-d.y, d.x)
		var o := v2((i - 1) * 0.040, 0.012)
		var L := 0.135 if i == 1 else 0.115
		p.flat(c, PackedVector2Array([o - n * 0.024, o + d * L - n * 0.015, o + d * L + n * 0.015, o + n * 0.024]), 0.0008, true)
		p.flat("pt.bk" if c != "pt.bk" else "cal", PackedVector2Array([o + d * (L + 0.006) - n * 0.013, o + d * (L + 0.062), o + d * (L + 0.006) + n * 0.013]), 0.0008, true)
	p.pop()
	p.pop()


## one foot of country j, the left one or the right; lies in the floor, its toes to -z
static func _foot(k: Cd, j: int, left: bool) -> String:
	var nm := "foot_%d%s" % [j, "l" if left else "r"]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var c: String = "cu." + HUE[j]
	var m := -1.0 if left else 1.0
	var lay := func(key: String, l: Array, y := 0.0) -> void:
		var q := PackedVector2Array()
		for e: Array in l:
			q.append(v2(float(e[0]) * m, e[1]))
		p.flat(key, q, y, true)
	var oval := func(key: String, x: float, zz: float, a: float, b: float, y := 0.0) -> void:
		var q := PackedVector2Array()
		for i in 12:
			q.append(v2((x + cos(TAU * i / 12.0) * a) * m, zz + sin(TAU * i / 12.0) * b))
		p.flat(key, q, y, true)
	match j:
		0:      # a boot, square as they come, with its nails
			lay.call(c, [[-0.055, 0.155], [0.055, 0.155], [0.058, 0.075], [-0.055, 0.075]])
			lay.call(c, [[-0.050, 0.055], [0.055, 0.055], [0.066, -0.06], [0.058, -0.150], [-0.050, -0.150], [-0.056, -0.06]])
			for q: Array in [[-0.03, 0.12], [0.03, 0.12], [-0.03, -0.12], [0.035, -0.12], [0.0, -0.08], [0.0, 0.10]]:
				oval.call("iron", q[0], q[1], 0.008, 0.008, 0.0008)
		1:      # a sandal with one strap
			lay.call(c, [[-0.036, 0.145], [0.0, 0.158], [0.036, 0.145], [0.042, 0.08], [0.034, 0.01], [0.052, -0.07], [0.045, -0.135], [0.005, -0.160], [-0.040, -0.140], [-0.050, -0.08], [-0.038, 0.01], [-0.043, 0.08]])
			lay.call("cal", [[-0.050, -0.052], [0.0, -0.085], [0.050, -0.052], [0.050, -0.068], [0.0, -0.103], [-0.050, -0.068]], 0.0008)
		2:      # a bare foot that takes its time
			lay.call(c, [[-0.030, 0.130], [0.0, 0.142], [0.030, 0.130], [0.036, 0.08], [0.030, 0.02], [0.045, -0.05], [0.036, -0.088], [-0.030, -0.096], [-0.044, -0.06], [-0.018, 0.01], [-0.032, 0.08]])
			for i in 5:
				oval.call(c, -0.032 + 0.019 * i, -0.121 + 0.0052 * i * i * 0.6, 0.0125 - 0.0014 * i, 0.017 - 0.002 * i)
		3:      # four toes, and something growing at the heel
			lay.call(c, [[-0.040, 0.120], [0.0, 0.138], [0.040, 0.120], [0.050, 0.06], [0.050, -0.02], [0.064, -0.08], [-0.060, -0.09], [-0.052, -0.02], [-0.046, 0.06]])
			for i in 4:
				oval.call(c, -0.046 + 0.031 * i, -0.119 + 0.006 * i, 0.0145, 0.022)
			lay.call(c, [[0.0, 0.142], [0.022, 0.168], [0.016, 0.205], [-0.006, 0.175]])
			lay.call(c, [[0.0, 0.142], [-0.026, 0.162], [-0.028, 0.196], [-0.004, 0.172]])
		4:      # a pointed shoe, its point turned to the wall
			lay.call(c, [[-0.030, 0.140], [0.0, 0.152], [0.030, 0.140], [0.036, 0.07], [0.030, 0.0], [0.044, -0.06], [0.030, -0.130], [-0.010, -0.190], [-0.052, -0.215], [-0.030, -0.150], [-0.040, -0.06], [-0.030, 0.0], [-0.036, 0.07]])
			lay.call("gilt", [[0.0, 0.10], [-0.018, 0.075], [0.0, 0.05], [0.018, 0.075]], 0.0008)
		5:
			_claw(p, c, 1.25, Transform3D.IDENTITY)
	return nm


# ------------------------------------------------------------------ the hall
static func _hall(z: Node3D, k: Cd) -> void:
	var win := {}
	for e: int in [0, 2]:
		var l: Array = []
		for i in 9:
			l.append({"x": -16.0 + 4.0 * i, "y": 6.02, "w": 1.5, "h": 1.30, "head": "trap", "orders": [[0.12, -0.04, "pt.wh"], [0.03, 0.02, "gilt"]], "rev": "pt.wh", "deep": 0.62, "open": true, "sill": "cal", "lamp": [DAY, 0.92 if e == 0 else 0.64, 13.0, 0.4]})
		win[e] = l
	var bare := {"head": "flat", "orders": [], "rev": "pt.wh"}
	var r := Rooms.dress(z, "envoys.hall", {"floor": {"key": "cal", "border": [[0.42, "cu.sl"], [0.05, "gilt"]]},
		"bands": [[0.0, 0.16, "cu.sl"], [0.16, 5.42, PINK], [5.42, 5.50, "gilt", 0.02], [5.50, 99.0, "pt.#f4d9cc"]], "door": {"g": bare, "s": {"orders": [[0.14, -0.025, "pt.wh"]]}},
		"at": {"envoys.porch": {"head": "persian", "orders": [[0.10, -0.10, "lq.cr"], [0.10, -0.07, "lq.go"], [0.10, -0.04, "lq.sf"], [0.10, -0.01, "lq.gr"], [0.10, 0.02, "lq.vi"], [0.10, 0.05, "lq.tq"], [0.05, 0.08, "gilt"]], "rev": "pt.wh"}},
		"ceil": {"k": "beams", "beam": "pt.wh", "bracket": "lq.cr", "gold": "gilt", "gap": 3.0, "board": "pt.#bcdde6", "h": 0.34, "w": 0.26}}, {"win": win})
	k.sol_floor(r["poly"], 0.0)
	_steps(z, k)
	Sets.on(z, r, 0, func(_L: float) -> void:
		k.push(Transform3D(Basis.IDENTITY, Vector3(-11.5, 0, 0)))
		_front_iron(k)
		k.pop()
		k.push(Transform3D(Basis.IDENTITY, Vector3(3.5, 0, 0)))
		_front_mud(k)
		k.pop()
		k.push(Transform3D(Basis.IDENTITY, Vector3(14.5, 0, 0)))
		_front_wind(k)
		k.pop()
		# shoes to practise in, a pair of every kind, and what they stand on
		_bench(k, -6.9, -1.3)
		for i in 6:
			k.put(_clog(k, i), Transform3D(Basis(Vector3.UP, 0.10 * sin(i * 2.1)), Vector3(-6.3 + 0.90 * i, 0.46, 0.27)))
		k.sol_box(-6.9, 0, 0, -1.3, 0.46, 0.5))
	Sets.on(z, r, 2, func(_L: float) -> void:
		k.push(Transform3D(Basis.IDENTITY, Vector3(-3.5, 0, 0)))
		_front_hill(k)
		k.pop()
		k.push(Transform3D(Basis.IDENTITY, Vector3(-14.5, 0, 0)))
		_front_steps(k)
		k.pop()
		k.push(Transform3D(Basis.IDENTITY, Vector3(11.5, 0, 0)))
		_front_jaws(k)
		k.pop()
		_bench(k, 1.4, 6.8)
		k.sol_box(1.4, 0, 0, 6.8, 0.46, 0.5)
		for i in 5:
			k.put(Parts.cushion(k, "vt.go" if i % 2 else "vt.cr", 0.62, 0.42, 0.10), Transform3D(Basis.IDENTITY, Vector3(1.95 + 1.08 * i, 0.46, 0.27))))
	_time(z, k)
	_caller(z, k)
	_partners(k)
	_flags(z, k)
	for i in 3:
		Sets.hung(z, r, "wheel", -11.0 + 11.0 * i, 0.0, 7.62, 2.0, 1.5, 13.0, {"r": 1.35, "n": 12, "role": EVE, "gi": 1.4, "fog": 0.4})
	z.probe(Vector3(-1.5, 3.6, 0.0), Vector3(39.4, 8.2, 14.4), {"interior": true, "box": true, "off": Vector3(6.0, -1.4, 0.6)})
	z.thing({"id": "envoys.steps", "p": Vector3(9.0, 0.2, 0.6), "kind": "read", "reach": 5.0})
	z.thing({"id": "envoys.star", "p": Vector3(-1.1, 0.1, 1.45), "kind": "read", "reach": 2.6})
	for j in 6:
		var d: Array = DOOR[j]
		z.thing({"id": "envoys.front." + str(ROOM[j]), "p": Vector3(d[0], 3.2, float(d[1]) * 0.90), "kind": "look", "reach": 5.5})
	z.thing({"id": "envoys.clogs", "p": Vector3(-5.6, 0.6, -6.7), "kind": "take", "reach": 2.4})
	z.thing({"id": "envoys.bench", "p": Vector3(-5.6, 0.6, 6.7), "kind": "sit", "reach": 2.2})


static func _bench(k: Cd, x0: float, x1: float) -> void:
	k.bx("maho", x0, 0.38, 0.06, x1, 0.46, 0.48, 0.012)
	for x: float in [x0 + 0.25, (x0 + x1) * 0.5, x1 - 0.25]:
		k.bx("maho", x - 0.05, 0.0, 0.10, x + 0.05, 0.38, 0.44, 0.008)
	k.bx("maho", x0 + 0.2, 0.12, 0.24, x1 - 0.2, 0.20, 0.30, 0.006)


## a pair of wooden shoes cut to the feet of country i, heels to the wall
static func _clog(k: Cd, i: int, key := "") -> String:
	var c: String = key if key != "" else "lq." + str(HUE[i])
	var nm := "clog_%d%s" % [i, key]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var L: float = [0.31, 0.29, 0.25, 0.30, 0.36, 0.42][i]
	var W: float = [0.062, 0.052, 0.046, 0.064, 0.048, 0.075][i]
	for s: float in [-1.0, 1.0]:
		var x := s * (W + 0.03)
		var foot := func(g: float, up: float) -> PackedVector2Array:
			var l := PackedVector2Array()
			for j in 20:
				var a := TAU * j / 20.0
				var zz := sin(a)
				var w := W * g * (1.0 + 0.16 * zz) * cos(a)
				if i == 0:
					w = signf(cos(a)) * W * g * pow(absf(cos(a)), 0.45)
				if i == 4 and zz > 0.4:
					w *= 1.0 - 0.75 * (zz - 0.4) / 0.6
				l.append(v2(x + w, zz * L * 0.5 * g + up * 0.0))
			return l
		p.loft(c, [[foot.call(0.90, 0.0), 0.0], [foot.call(1.0, 0.0), 0.02], [foot.call(1.02, 0.0), 0.055], [foot.call(0.90, 0.0), 0.085]], true, {"top": false})
		p.band(c, foot.call(0.90, 0.0), foot.call(0.74, 0.0), 0.085, true)
		p.flat("vt.bk", foot.call(0.75, 0.0), 0.05, true)
		p.ball(c, Vector3(x, 0.070, L * 0.27), W * 0.96, 12, 0.62)
		if i == 5:
			for t in 3:
				p.lathe_at("lq.tq", v2(x + (t - 1) * 0.05, L * 0.52), PackedVector2Array([v2(0.026, 0.0), v2(0.026, 0.035), v2(0.0, 0.055)]), 8)
	return nm


# ------------------------------------------------------------------ how one is received, step by step
static func _way(j: int) -> PackedVector2Array:
	var l := PackedVector2Array()
	var braid := func(x: float) -> float:
		var u := 15.0 - x
		return 2.75 * sin(TAU * j / 6.0 + u * TAU / 13.0)
	l.append(v2(17.6, (j - 2.5) * 0.47))
	var x := 17.0
	while x > -11.0:
		var t := smoothstep(17.0, 13.4, x)
		l.append(v2(x, lerpf((j - 2.5) * 0.47, braid.call(x), t)))
		x -= 0.35
	var side := signf(float(DOOR[j][1]))
	var goal := v2(DOOR[j][0], side * 6.6)
	if j == 0 or j == 5:      # (their doors are at this end)
		l.append_array(PackedVector2Array([v2(-12.6, side * 4.2), goal]))
	else:      # round the clock, and back along the wall
		var turn := -side
		var r := 2.7 + 0.42 * (j % 3)
		var a0 := (l[l.size() - 1] - PEND).angle()
		var a1 := side * 1.15
		if side * (a1 - a0) > 0.0:
			a1 -= side * TAU
		if turn < 0.0:
			a1 = side * 1.15 - side * TAU if a1 > a0 else a1
		var n := 26
		for i in range(1, n + 1):
			var a := lerpf(a0, a1, float(i) / n)
			l.append(PEND + v2(cos(a), sin(a)) * lerpf((l[l.size() - 1] - PEND).length(), r, 0.25))
		var lane := side * (4.55 + 0.55 * (1.0 if j == 1 or j == 3 else 0.0))
		l.append(v2(-13.6, lane))
		var xx := -12.6
		while xx < float(DOOR[j][0]) - 1.3:
			l.append(v2(xx, lane))
			xx += 0.6
		l.append_array(PackedVector2Array([v2(goal.x - 0.5, side * 5.4), goal]))
	return l


## six peoples come in together and part at six doors. A line of brass for each; where each foot goes, a foot
static func _steps(z: Node3D, k: Cd) -> void:
	var been := {}
	var free := func(p: Vector2, d: float) -> bool:
		var c := Vector2i(floori(p.x / 0.5), floori(p.y / 0.5))
		for i in range(-1, 2):
			for h in range(-1, 2):
				for q: Vector2 in been.get(c + Vector2i(i, h), []):
					if q.distance_to(p) < d:
						return false
		return true
	var step := [0.74, 0.62, 0.36, 0.60, 0.66, 0.98]
	var wide := [0.13, 0.10, 0.075, 0.12, 0.085, 0.24]
	for j in 6:
		var raw := _way(j)
		var pts: PackedVector2Array = raw
		for t in 2:      # (rounded off)
			var q := PackedVector2Array([pts[0]])
			for i in pts.size() - 1:
				q.append(pts[i].lerp(pts[i + 1], 0.25))
				q.append(pts[i].lerp(pts[i + 1], 0.75))
			q.append(pts[pts.size() - 1])
			pts = q
		var gone := 0.0
		var next := 0.4
		var n := 0
		for i in pts.size() - 1:
			var a := pts[i]
			var b := pts[i + 1]
			var L := a.distance_to(b)
			if L < 1e-4:
				continue
			var d := (b - a) / L
			var s := v2(-d.y, d.x)
			var y := 0.0040 + 0.0003 * j
			k.quad("gilt" if j != 5 else "cu.tq", Vector3(a.x - s.x * 0.007, y, a.y - s.y * 0.007), Vector3(a.x + s.x * 0.007, y, a.y + s.y * 0.007), Vector3(b.x + s.x * 0.007, y, b.y + s.y * 0.007), Vector3(b.x - s.x * 0.007, y, b.y - s.y * 0.007), Vector3.UP)
			while next < gone + L:
				var p := a + d * (next - gone)
				var m := 1.0 if n % 2 == 0 else -1.0
				var f := p + s * float(wide[j]) * m
				if free.call(f, 0.34 if j != 2 else 0.24):
					var c := Vector2i(floori(f.x / 0.5), floori(f.y / 0.5))
					if not been.has(c):
						been[c] = []
					(been[c] as Array).append(f)
					k.put(_foot(k, j, n % 2 == 1), Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y) + 0.10 * m * (0.0 if j == 0 else -1.0)), Vector3(f.x, 0.0062, f.y)))
				n += 1
				next += float(step[j])
			gone += L
	# where they stand at first: a plate for each, and the way one looks
	for j in 6:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(16.75, 0.006, (j - 2.5) * 0.47)))
		k.plate("cu.sl", Cd.ring(20, 0.20), 0.0)
		k.put(sign_of(k, j, "", 1.0), Transform3D(Basis.IDENTITY.scaled(Vector3(1.05, 1.05, 0.5)), Vector3(0, 0, 0.0008)))
		k.pop()
	# here, in the reign of the eleventh Sultan, two of them met
	var star := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		star.append(v2(-1.1, 1.45) + v2(cos(a), sin(a)) * (0.44 if i % 2 == 0 else 0.20))
	k.flat("gilt", star, 0.0085, true)
	k.flat("cu.cr", Cd.ring(14, 0.13, v2(-1.1, 1.45)), 0.0092, true)
	# round the clock: how far it has swung
	k.band("gilt", Cd.ring(64, 2.02, PEND), Cd.ring(64, 1.98, PEND), 0.006, true)


# ------------------------------------------------------------------ the six fronts: painted wood on battens, all of it. Frame: x from the door's middle, +z into the hall
## an outline that leaves the way through: `l` runs from its right foot over the top to its left foot
static func _round(l: PackedVector2Array, w: float, h: float) -> PackedVector2Array:
	var o := l.duplicate()
	o.append_array(PackedVector2Array([v2(-w * 0.5, 0), v2(-w * 0.5, h), v2(w * 0.5, h), v2(w * 0.5, 0)]))
	return o


static func _box(w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([v2(w * 0.5, 0), v2(w * 0.5, h), v2(-w * 0.5, h), v2(-w * 0.5, 0)])


static func _shut(k: Cd, w: float, h: float, W: float, H: float, d: float) -> void:      # (what of a front stops one)
	k.sol_box(-W * 0.5, 0, -0.05, -w * 0.5, H, d)
	k.sol_box(w * 0.5, 0, -0.05, W * 0.5, H, d)
	k.sol_box(-w * 0.5, h, -0.05, w * 0.5, H, d)


## the Republic: iron and right angles
static func _front_iron(k: Cd) -> void:
	for q: Array in [[4.8, 5.1, 2.0, 2.75, 0.22], [3.6, 4.0, 1.62, 2.62, 0.44], [2.5, 3.2, 1.24, 2.44, 0.66]]:
		Parts.raised(k, "fe", _round(_box(q[0], q[1]), q[2], q[3]), 0.0, q[4])
		var w: float = q[0]
		var h: float = q[1]
		var n := roundi(w / 0.24)
		for i in n:
			k.put(rivet(k), Transform3D(Basis.IDENTITY, Vector3(-w * 0.5 + w * (i + 0.5) / n, h - 0.12, q[4])))
		n = roundi((h - 0.2) / 0.24)
		for i in n:
			for s: float in [-1.0, 1.0]:
				k.put(rivet(k), Transform3D(Basis.IDENTITY, Vector3(s * (w * 0.5 - 0.12), (h - 0.24) * (i + 0.5) / n, q[4])))
	Parts.raised(k, "lq.cr", PackedVector2Array([v2(-0.62, 3.42), v2(-0.62, 4.66), v2(0.62, 4.66), v2(0.62, 3.42)]), 0.22, 0.30, "fe")
	k.put(sign_of(k, 0, "fe.b", 3.6), Transform3D(Basis.IDENTITY, Vector3(0, 4.00, 0.295)))
	for s: float in [-1.0, 1.0]:      # two chimneys, square
		k.bx("fe", s * 1.95 - 0.24, 5.1, 0.02, s * 1.95 + 0.24, 5.38, 0.22, 0.006)
	_shut(k, 1.24, 2.44, 4.8, 5.0, 0.6)


static func rivet(k: Cd) -> String:
	if k.has_part("rivet"):
		return "rivet"
	var p := k.piece("rivet", 30.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("fe", PackedVector2Array([v2(0.030, -0.004), v2(0.029, 0.007), v2(0.021, 0.015), v2(0.0, 0.019)]), 9)
	p.pop()
	return "rivet"


## Yuni: they live in an ant-hill, one hears, and count
static func _front_mud(k: Cd) -> void:
	var l := PackedVector2Array([v2(1.35, 0)])
	for i in 25:
		var u := lerpf(1.35, -1.35, i / 24.0)
		l.append(v2(u, 4.75 - 1.05 * pow(absf(u) / 1.35, 2.0) * 1.35 - 0.10 * absf(sin(i * PI / 4.0))))
	l.append(v2(-1.35, 0))
	Parts.raised(k, "ad.#b98f60", _round(l, 1.22, 2.42), 0.0, 0.24)
	var at := PackedVector2Array()
	for i in 21:
		var y := 5.15 * i / 20.0
		at.append(v2(0.42 * sqrt(1.0 + pow((y - 3.0) / 1.75, 2.0)), y))
	at.append(v2(0.0, 5.15))
	for s: float in [-1.0, 1.0]:
		k.lathe_at("ad.#b98f60", v2(s * 1.68, 0.12), at, 30)
		for i in 6:      # the sticks they climb about on
			var y := 0.95 + 0.72 * i
			var r := 0.42 * sqrt(1.0 + pow((y - 3.0) / 1.75, 2.0))
			for q in 4:
				var a := 0.45 + 0.75 * q + (0.36 if i % 2 else 0.0)
				var d := Vector3(cos(a), 0, sin(a))
				k.tube("maho", PackedVector3Array([Vector3(s * 1.68, y, 0.12) + d * (r - 0.05), Vector3(s * 1.68, y + 0.02, 0.12) + d * (r + 0.20)]), 0.026, 7, true)
		k.ball("cal", Vector3(s * 1.68, 5.30, 0.12), 0.17, 14, 1.25)
	k.ball("cal", Vector3(0, 4.92, 0.12), 0.17, 14, 1.25)
	for i in 3:
		k.ball("cal", Vector3((i - 1) * 0.62, 3.72 - 0.20 * absf(i - 1), 0.24), 0.12, 12, 1.25)
	k.put(sign_of(k, 1, "cu.bk", 2.0), Transform3D(Basis.IDENTITY, Vector3(0, 3.08, 0.245)))
	_shut(k, 1.22, 2.42, 4.3, 4.6, 0.5)


## the Historians: with them it is always the same moment. A wind came out of that door once
static func _front_wind(k: Cd) -> void:
	k.mould("pt.wh", Cd.outline("flat", 1.26, 2.46, 1), Cd.prof_flat(0.0, 0.22, 0.05, 0.012), false)
	k.tube("brass", PackedVector3Array([Vector3(-1.25, 3.62, 0.14), Vector3(1.25, 3.62, 0.14)]), 0.022, 9, true)
	for s: float in [-1.0, 1.0]:
		k.ball("brass", Vector3(s * 1.28, 3.62, 0.14), 0.045, 10)
		k.tube("brass", PackedVector3Array([Vector3(s * 1.1, 3.62, 0.0), Vector3(s * 1.1, 3.62, 0.14)]), 0.014, 7)
	Parts.cloth(k, "sk.sf", 2.3, 3.6, 34, 40, func(u: float, v: float) -> Vector3:      # starched stiff in a gale
		var out := 3.05 * pow(v, 1.35)
		var y := 3.60 - 1.18 * sin(v * 1.9) + 0.72 * v * v
		var wave := 0.17 * v * sin(v * 9.0 - u * 2.4) + 0.05 * sin(u * TAU * 3.5 + v * 4.0) * (0.35 + v)
		return Vector3((u - 0.5) * lerpf(2.3, 1.75, v) + 0.35 * v * v, y + wave, 0.14 + out + 0.05 * sin(u * TAU * 3.5) * (1.0 - v)), true, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 11:      # and what it carried with it
		var t := (i + 0.6) / 11.0
		var p := Vector3(lerpf(0.2, 1.4, t) + rng.randf_range(-0.6, 0.5), 2.75 + 1.1 * sin(t * 2.2) + rng.randf_range(-0.25, 0.35), 0.7 + 3.0 * t)
		k.put(leaf_of_paper(k, i % 3), Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.9, 0.9), rng.randf() * TAU, rng.randf_range(-0.8, 0.8))), p))
	for s: float in [-1.0, 1.0]:
		k.sol_box(s * 0.74 - 0.11, 0, 0, s * 0.74 + 0.11, 2.6, 0.05)


## a sheet of a written page, curled as it was flying
static func leaf_of_paper(k: Cd, j: int) -> String:
	var nm := "leaf_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	Parts.cloth(p, ["page.a", "page.c", "page.f"][j], 0.22, 0.31, 8, 8, func(u: float, v: float) -> Vector3:
		return Vector3((u - 0.5) * 0.22, 0.155 - v * 0.31, 0.045 * sin(u * 2.6 + j) * (1.0 - 0.6 * v) + 0.05 * sin(v * 3.0 + j * 1.7)), false, true)
	return nm


## Dalab: green people under a hill, and an eye on it
static func _front_hill(k: Cd) -> void:
	for q: Array in [[4.7, 3.65, "pt.#1f5b38", 0.18, 0.0], [3.9, 3.28, "pt.#3b8a4a", 0.36, 1.1], [2.9, 2.96, "pt.#86bf52", 0.54, 2.3]]:
		var l := PackedVector2Array([v2(float(q[0]) * 0.5, 0)])
		for i in range(1, 32):
			var a := PI * i / 32.0
			l.append(v2(cos(a) * float(q[0]) * 0.5, sin(a) * float(q[1]) + 0.05 * sin(i * 2.9 + float(q[4]))))
		l.append(v2(-float(q[0]) * 0.5, 0))
		Parts.raised(k, q[2], _round(l, 1.22, 2.42), 0.0, q[3])
	var c := v2(0, 4.35)
	for i in 24:      # it shines
		var a := TAU * i / 24.0
		var d := v2(cos(a), sin(a))
		var e := v2(-d.y, d.x) * 0.075
		var r1: float = 1.55 if i % 2 == 0 else 1.18
		var tip := c + v2(d.x * r1 * 1.25, d.y * r1 * 0.72)
		if tip.y > 3.4:
			Parts.raised(k, "gilt", PackedVector2Array([c + d * 0.4 - e, tip, c + d * 0.4 + e]), 0.03, 0.10)
	var eye := PackedVector2Array()
	for i in 41:
		var t := i / 40.0
		eye.append(c + v2(lerpf(-1.05, 1.05, t), 0.52 * sin(PI * t)))
	for i in range(1, 40):
		var t := 1.0 - i / 40.0
		eye.append(c + v2(lerpf(-1.05, 1.05, t), -0.46 * sin(PI * t)))
	Parts.raised(k, "cal", eye, 0.05, 0.20, "gilt")
	for q: Array in [[0.40, "lq.gr", 0.225], [0.31, "gz.gr", 0.240], [0.17, "pt.bk", 0.255]]:
		Parts.raised(k, q[1], Cd.moved(Cd.ring(28, q[0]), c), 0.18, q[2])
	k.plate("pt.wh", Cd.moved(Cd.ring(12, 0.05), c + v2(0.09, 0.12)), 0.262)
	_shut(k, 1.22, 2.42, 4.4, 3.4, 0.5)


## Voth: a stair to the sun, and two of the beasts they keep
static func _front_steps(k: Cd) -> void:
	for i in 4:
		var w := 3.9 - 0.62 * i
		var top := 4.70 - 0.50 * i
		var l := PackedVector2Array()
		var n := 5
		for j in n:
			var x := w * 0.5 - (w * 0.5 - 0.74) * j / n
			var y := top * (0.36 + 0.64 * (j + 1) / n)
			if j == 0:
				l.append(v2(x, 0))
			l.append(v2(x, y))
			l.append(v2(x - (w * 0.5 - 0.74) / n, y))
		var m := l.size()
		for j in m:
			var q := l[m - 1 - j]
			l.append(v2(-q.x, q.y))
		Parts.raised(k, "gilt" if i % 2 == 0 else "ta.#4b2170", _round(l, 1.22, 2.42), 0.0, 0.16 + 0.14 * i)
	k.put(sign_of(k, 4, "lq.vi", 2.3), Transform3D(Basis.IDENTITY, Vector3(0, 2.86, 0.585)))
	k.lathe_z("gilt", Vector3(0, 5.05, 0.05), 0.33, 0.10, 28)
	for i in 16:
		var a := TAU * i / 16.0
		var d := v2(cos(a), sin(a))
		var e := v2(-d.y, d.x) * 0.045
		Parts.raised(k, "gilt", PackedVector2Array([v2(0, 5.05) + d * 0.30 - e, v2(0, 5.05) + d * (0.72 if i % 2 == 0 else 0.55), v2(0, 5.05) + d * 0.30 + e]), 0.04, 0.09)
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.BACK, -s * 0.10), Vector3(s * 2.32, 0.15, 0.10)))
		wing_case(k, 0.60, 2.9, s)
		k.pop()
	_shut(k, 1.22, 2.42, 4.9, 4.4, 0.55)


## one of a beetle's two wing cases, standing on its tip: w wide, h long, its seam at x 0, bulging to +z; s: which
static func wing_case(k: Cd, w: float, h: float, s: float) -> void:
	var rows: Array = []
	for j in 25:
		var v := j / 24.0
		var half := w * (sin(PI * pow(v, 0.62)) * 0.55 + 0.45 * sqrt(maxf(0.0, 1.0 - pow(2.0 * v - 1.0, 4.0))))
		var row := PackedVector3Array()
		for i in 15:
			var u := i / 14.0
			row.append(Vector3(s * half * u, h * v, 0.30 * w * sqrt(maxf(0.0, 1.0 - u * u)) * sin(PI * clampf(v * 0.96 + 0.02, 0.0, 1.0)) * 1.6))
		rows.append(row)
	k.sheet("elyt", rows, false, s, true)
	k.tube("gilt", PackedVector3Array([Vector3(0, 0.02, 0.02), Vector3(0, h * 0.5, 0.50 * w), Vector3(0, h * 0.98, 0.02)]), 0.012, 6)


## the Lizardmen: so that the guest may feel at home, one goes in by the mouth
static func _front_jaws(k: Cd) -> void:
	var l := PackedVector2Array([v2(2.15, 0)])
	for q: Array in [[2.25, 1.1], [2.05, 2.3], [1.75, 3.3], [1.62, 4.05], [1.30, 4.45], [0.92, 4.30], [0.55, 4.05], [0.0, 3.98]]:
		l.append(v2(q[0], q[1]))
	for i in range(l.size() - 2, -1, -1):
		l.append(v2(-l[i].x, l[i].y))
	Parts.raised(k, "scal", _round(l, 1.62, 2.62), 0.0, 0.32)
	var sn := PackedVector2Array([v2(1.55, 2.62)])      # the upper jaw stands out farther
	for i in 17:
		var a := PI * i / 16.0
		sn.append(v2(cos(a) * 1.55, 2.62 + 0.10 + sin(a) * 0.98))
	sn.append(v2(-1.55, 2.62))
	Parts.raised(k, "scal", sn, 0.2, 0.78)
	k.quad("lq.cr", Vector3(-1.55, 2.62, 0.2), Vector3(1.55, 2.62, 0.2), Vector3(1.55, 2.62, 0.78), Vector3(-1.55, 2.62, 0.78), Vector3.DOWN)
	for s: float in [-1.0, 1.0]:
		k.ball("scal", Vector3(s * 0.42, 3.26, 0.80), 0.16, 14, 0.8)
		k.ball("pt.bk", Vector3(s * 0.40, 3.24, 0.92), 0.062, 10, 0.7)
		k.ball("scal", Vector3(s * 1.28, 4.10, 0.30), 0.46, 20)
		k.ball("g.amber", Vector3(s * 1.30, 4.10, 0.46), 0.36, 20)
		k.push(Transform3D(Basis(Vector3.UP, s * 0.18), Vector3(s * 1.33, 4.10, 0.80)))
		k.plate("pt.bk", Cd.moved(Cd.outline("almond", 0.09, 0.52, 8), v2(0, -0.26)), 0.03)
		k.pop()
		for i in 6:      # the lower teeth go up the sides
			var y := 0.35 + 0.36 * i
			k.push(Transform3D(Basis(Vector3.BACK, s * PI * 0.5), Vector3(s * 0.83, y, 0.22)))
			k.lathe("cal", PackedVector2Array([v2(0.060, -0.02), v2(0.050, 0.05), v2(0.0, 0.15)]), 9)
			k.pop()
	for i in 9:
		var x := -1.32 + 0.33 * i
		var big := 0.30 if i % 4 == 0 else 0.20
		k.push(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(x, 2.64, 0.66)))
		k.lathe("cal", PackedVector2Array([v2(0.075, 0.0), v2(0.060, big * 0.45), v2(0.0, big)]), 9)
		k.pop()
	# its tongue
	var t := PackedVector2Array([v2(-0.62, 0.0), v2(0.62, 0.0), v2(0.55, 1.6), v2(0.50, 2.2), v2(0.62, 3.1), v2(0.10, 2.45), v2(-0.10, 2.45), v2(-0.62, 3.1), v2(-0.50, 2.2), v2(-0.55, 1.6)])
	k.flat("rp.cr", t, 0.016, true)
	_shut(k, 1.62, 2.62, 4.2, 4.0, 0.5)


# ------------------------------------------------------------------ what gives the time for the steps
static func _time(z: Node3D, k: Cd) -> void:
	k.lathe_at("cu.sl", PEND, PackedVector2Array([v2(1.50, 0.0), v2(1.50, 0.13), v2(1.45, 0.16), v2(0.0, 0.16)]), 48)
	k.lathe_at("gilt", PEND, PackedVector2Array([v2(1.40, 0.160), v2(1.40, 0.168), v2(1.34, 0.168), v2(1.34, 0.160)]), 48)
	k.sol_cyl(Vector3(PEND.x, 0, PEND.y), 1.5, 2.2)
	for i in 9:      # a brass tooth for each finger it swings
		var a := (i - 4) * 0.27
		k.bx("gilt", PEND.x - 0.02, 0.16, a - 0.01, PEND.x + 0.02, 0.16 + (0.10 if i % 4 == 0 else 0.06), a + 0.01, 0.0)
	k.bx("iron", PEND.x - 0.16, 7.42, -0.16, PEND.x + 0.16, 7.66, 0.16, 0.01)
	var p := Cd.new()
	p.tube("brass", PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0, -5.30, 0)]), 0.017, 8)
	p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, -5.62, 0)))
	p.lathe_z("gilt", Vector3(0, 0, -0.05), 0.42, 0.10, 40)
	p.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
	p.lathe_z("gilt", Vector3(0, 0, -0.05), 0.42, 0.10, 40)
	p.pop()
	for s: float in [0.0, PI]:      # (a face on each side: it is awake going and coming)
		p.push(Transform3D(Basis(Vector3.UP, s), Vector3.ZERO))
		p.ball("gbeat", Vector3(0, 0, 0.02), 0.30, 22, 1.0)
		for e: float in [-1.0, 1.0]:
			p.ball("cal", Vector3(e * 0.10, 0.05, 0.285), 0.045, 10, 0.7)
			p.ball("pt.bk", Vector3(e * 0.10, 0.05, 0.318), 0.020, 8, 0.8)
		p.ball("gbeat", Vector3(0, -0.02, 0.31), 0.035, 8)
		p.tube("lq.cr", PackedVector3Array([Vector3(-0.07, -0.115, 0.280), Vector3(0, -0.14, 0.288), Vector3(0.07, -0.115, 0.280)]), 0.014, 7, true)
		p.pop()
	p.pop()
	p.lathe("brass", PackedVector2Array([v2(0.0, -6.32), v2(0.028, -6.22), v2(0.04, -6.10), v2(0.0, -6.02)]), 10)
	var n: Node3D = z.mover("Pendulum", p, Transform3D(Basis.IDENTITY, Vector3(PEND.x, 7.50, PEND.y)))
	var t := [0.0]
	z.tick(func(dt: float) -> void:
		t[0] = fmod(float(t[0]) + dt, 4.86 * 64.0)
		n.basis = Basis(Vector3.RIGHT, 0.245 * sin(float(t[0]) * TAU / 4.86)))
	z.thing({"id": "envoys.pendulum", "p": Vector3(PEND.x + 1.2, 1.7, 0.0), "kind": "look", "reach": 4.0})


## who calls the steps sits high up behind it, and under the score
static func _caller(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-20.0, 0, 0.0)))      # (looks east: +z is the hall)
	for s: float in [-1.0, 1.0]:
		k.tube("lq.cr", PackedVector3Array([Vector3(s * 0.62, 0, -0.55), Vector3(s * 0.34, 2.55, -0.30)]), 0.045, 9, true)
		k.tube("lq.cr", PackedVector3Array([Vector3(s * 0.62, 0, 0.95), Vector3(s * 0.34, 2.55, 0.28)]), 0.045, 9, true)
		k.tube("gilt", PackedVector3Array([Vector3(s * 0.40, 2.62, -0.30), Vector3(s * 0.40, 2.92, 0.30)]), 0.02, 7, true)
		k.tube("lq.cr", PackedVector3Array([Vector3(s * 0.34, 2.55, -0.32), Vector3(s * 0.32, 3.45, -0.42)]), 0.032, 8, true)
	for i in 8:
		var y := 0.28 + 0.29 * i
		var t := y / 2.55
		k.tube("lq.cr", PackedVector3Array([Vector3(-lerpf(0.62, 0.34, t), y, lerpf(0.95, 0.28, t)), Vector3(lerpf(0.62, 0.34, t), y, lerpf(0.95, 0.28, t))]), 0.026, 8, true)
	k.bx("lq.cr", -0.40, 2.53, -0.34, 0.40, 2.59, 0.34, 0.01)
	k.put(Parts.cushion(k, "vt.go", 0.74, 0.62, 0.12), Transform3D(Basis.IDENTITY, Vector3(0, 2.59, 0)))
	k.bx("lq.cr", -0.34, 3.05, -0.42, 0.34, 3.50, -0.38, 0.01)
	k.put(sign_of(k, 2, "gilt", 1.2), Transform3D(Basis.IDENTITY, Vector3(0, 3.28, -0.375)))
	k.tube("gilt", PackedVector3Array([Vector3(0.36, 2.55, -0.36), Vector3(0.40, 4.9, -0.42), Vector3(0.20, 5.4, -0.2)]), 0.018, 7)
	# a horn to call through, on a hook; a stick to beat with
	k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 0.5), Vector3(-0.46, 2.75, 0.30)))
	k.lathe("brass", PackedVector2Array([v2(0.018, 0.0), v2(0.022, 0.20), v2(0.045, 0.42), v2(0.13, 0.56), v2(0.0, 0.50)]), 18)
	k.pop()
	k.tube("maho", PackedVector3Array([Vector3(0.52, 0.02, 0.98), Vector3(0.56, 1.62, 0.62)]), 0.016, 7, true)
	k.ball("gilt", Vector3(0.562, 1.66, 0.61), 0.04, 10)
	k.sol_box(-0.66, 0, -0.6, 0.66, 2.6, 1.0)
	k.pop()
	k.put(Regalia.umbrella(k, 0.92, "sk.cr", "sk.go"), Transform3D(Basis.IDENTITY, Vector3(-20.0, 7.0, 0.0)))
	# the score: five lines, and on them where the feet go
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-20.985, 0, 0)))
	Parts.raised(k, "cal", PackedVector2Array([v2(-5.2, 1.5), v2(-5.2, 5.2), v2(5.2, 5.2), v2(5.2, 1.5)]), 0.0, 0.05)
	k.mould("gilt", PackedVector2Array([v2(5.2, 1.5), v2(5.2, 5.2), v2(-5.2, 5.2), v2(-5.2, 1.5)]), Cd.prof_flat(0.0, 0.14, 0.09, 0.02), true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for s in 4:
		var y := 4.80 - 0.90 * s
		for i in 5:
			k.bx("pt.bk", -4.9, y - 0.125 * i - 0.004, 0.05, 4.9, y - 0.125 * i + 0.004, 0.054, 0.0)
		var x := -4.62
		var at := 2.0
		while x < 4.7:
			at = clampf(at + rng.randf_range(-1.7, 1.7), -0.4, 4.4)
			var j := rng.randi_range(0, 5)
			k.push(Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.35, 0.35)) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, y - 0.125 * at, 0.0565 + 0.0006 * (j % 3))))
			k.put(_foot(k, j, rng.randf() < 0.5), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.62), Vector3.ZERO))
			k.pop()
			x += rng.randf_range(0.20, 0.46)
		for q: float in [-1.6, 1.7]:
			k.bx("pt.bk", q - 0.006, y - 0.50, 0.05, q + 0.006, y, 0.054, 0.0)
	k.pop()
	z.thing({"id": "envoys.caller", "p": Vector3(-19.4, 2.6, 0.0), "kind": "look", "reach": 5.0})
	z.thing({"id": "envoys.score", "p": Vector3(-20.8, 2.6, 3.2), "kind": "read", "reach": 4.5})


## two to practise with, on wheels: one is the Sultan, the other everybody else
static func _partners(k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 2.3), Vector3(-8.3, 0, 4.9)))
	for i in 3:
		var a := TAU * i / 3.0
		k.ball("maho", Vector3(cos(a) * 0.34, 0.05, sin(a) * 0.34), 0.05, 10)
		k.tube("maho", PackedVector3Array([Vector3(cos(a) * 0.34, 0.10, sin(a) * 0.34), Vector3(0, 0.26, 0)]), 0.024, 7, true)
	k.lathe("maho", PackedVector2Array([v2(0.05, 0.22), v2(0.05, 0.55)]), 10)
	k.lathe("da.cr", PackedVector2Array([v2(0.0, 0.52), v2(0.40, 0.54), v2(0.66, 0.78), v2(0.70, 1.02), v2(0.56, 1.30), v2(0.34, 1.50), v2(0.20, 1.60), v2(0.0, 1.62)]), 30)
	k.lathe("gilt", PackedVector2Array([v2(0.703, 0.93), v2(0.722, 0.96), v2(0.722, 1.06), v2(0.700, 1.09)]), 30)
	k.ball("plank", Vector3(0, 1.76, 0), 0.155, 18, 1.1)
	k.put(Craft.turban(k, "sk.wh", "gz.cr"), Transform3D(Basis.IDENTITY, Vector3(0, 1.84, 0)))
	for s: float in [-1.0, 1.0]:
		k.tube("maho", PackedVector3Array([Vector3(s * 0.34, 1.40, 0.05), Vector3(s * 0.62, 1.22, 0.30), Vector3(s * 0.42, 1.24, 0.74)]), 0.028, 8, true)
		k.ball("maho", Vector3(s * 0.42, 1.24, 0.76), 0.050, 10)
	k.sol_cyl(Vector3.ZERO, 0.66, 1.9)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, 2.3 + PI), Vector3(-7.15, 0, 3.85)))
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		k.ball("maho", Vector3(cos(a) * 0.28, 0.05, sin(a) * 0.28), 0.05, 10)
		k.tube("maho", PackedVector3Array([Vector3(cos(a) * 0.28, 0.10, sin(a) * 0.28), Vector3(0, 0.26, 0)]), 0.024, 7, true)
	k.lathe("maho", PackedVector2Array([v2(0.045, 0.22), v2(0.045, 0.80)]), 10)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 0.80, 0)))      # (it is bowing)
	k.lathe("mu.cm", PackedVector2Array([v2(0.0, -0.06), v2(0.15, -0.05), v2(0.17, 0.10), v2(0.14, 0.28), v2(0.19, 0.52), v2(0.10, 0.64), v2(0.0, 0.66)]), 20)
	k.ball("plank", Vector3(0, 0.80, 0.02), 0.115, 16, 1.15)
	for i in 6:      # all their hats at once
		k.lathe("vt." + HUE[i], PackedVector2Array([v2(0.17 - 0.012 * i, 0.865 + 0.075 * i), v2(0.165 - 0.012 * i, 0.880 + 0.075 * i), v2(0.10 - 0.008 * i, 0.885 + 0.075 * i), v2(0.095 - 0.008 * i, 0.95 + 0.075 * i), v2(0.0, 0.955 + 0.075 * i)]), 18)
	for s: float in [-1.0, 1.0]:
		k.tube("maho", PackedVector3Array([Vector3(s * 0.18, 0.50, 0.02), Vector3(s * 0.34, 0.28, 0.18), Vector3(s * 0.30, 0.34, 0.52)]), 0.022, 8, true)
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.42, 1.8)
	k.pop()


# ------------------------------------------------------------------ the porch: a roof of everybody's umbrellas
static func _porch(z: Node3D, k: Cd) -> void:
	var r := Rooms.rec(z, "envoys.porch")
	var face := {"bands": [[0.0, 0.16, "cu.sl"], [0.16, 6.2, PINK], [6.2, 6.28, "gilt", 0.02], [6.28, 99.0, "pt.#f4d9cc"]],
		"at": {"envoys.hall": {"head": "persian", "orders": [[0.10, -0.10, "lq.cr"], [0.10, -0.07, "lq.go"], [0.10, -0.04, "lq.sf"], [0.10, -0.01, "lq.gr"], [0.10, 0.02, "lq.vi"], [0.10, 0.05, "lq.tq"], [0.05, 0.08, "gilt"]], "rev": "pt.wh"}}}
	r["walls"] = Rooms.walls(z, r, face, {"only": [3]})
	k.flat("cal", Cd.rect2(19.2, -9.0, 24.6, 9.0), 0.0, true)
	k.band("cu.sl", Cd.rect2(19.2, -9.0, 24.6, 9.0), Cd.rect2(19.5, -8.7, 24.3, 8.7), 0.005, true)
	k.sol_floor(Cd.rect2(19.2, -9.0, 25.6, 9.0), 0.0)
	open_side(k)
	k.flat("pt.#bcdde6", Cd.rect2(19.2, -9.0, 24.6, 9.0), 7.0, false)
	for i in 7:
		k.bx("pt.wh", 19.2, 6.72, -7.8 + 2.6 * i - 0.11, 24.2, 7.0, -7.8 + 2.6 * i + 0.11, 0.01, "b")
	var n := 0
	for q: Array in [[20.6, -7.6, 6.9], [22.9, -6.2, 6.6], [20.5, -4.9, 6.95], [23.0, -3.4, 6.95], [20.7, -2.0, 7.0], [22.8, -0.6, 6.75], [20.5, 0.9, 6.95], [23.0, 2.2, 7.0], [20.7, 3.7, 6.85], [22.9, 5.0, 6.95], [20.5, 6.4, 7.0], [22.9, 7.8, 6.7]]:
		var a: String = HUE[n % 6]
		k.put(Regalia.umbrella(k, 1.12, "sk." + a, "sk." + ("wh" if n % 2 == 0 else "go" if a != "go" else "cr")), Transform3D(Basis(Vector3.UP, n * 0.7) * Basis(Vector3.RIGHT, 0.10 * sin(n * 2.4)), Vector3(q[0], q[2], q[1])))
		n += 1
	# each brings the dust of his own country: a brush, a mat, and a row of slippers
	Sets.on(z, r, 3, func(_L: float) -> void:
		for s: float in [-1.0, 1.0]:
			_bench(k, s * 5.6 - 2.6, s * 5.6 + 2.6)
			k.sol_box(s * 5.6 - 2.6, 0, 0, s * 5.6 + 2.6, 0.46, 0.5)
			for i in 3:
				var j := i if s < 0.0 else i + 3
				var x := s * 5.6 - 1.8 + 1.8 * i
				k.put(sign_of(k, j, "", 2.6), Transform3D(Basis.IDENTITY, Vector3(x, 2.35, 0.006)))
				k.mould("gilt", PackedVector2Array([v2(x + 0.55, 1.8), v2(x + 0.55, 2.9), v2(x - 0.55, 2.9), v2(x - 0.55, 1.8)]), Cd.prof_flat(0.0, 0.05, 0.03, 0.008), true)
				k.put(Sets.boots(k, HUE[j]), Transform3D(Basis.IDENTITY, Vector3(x, 0.0, 0.66)))
				k.put(Parts.cushion(k, "vt." + HUE[j], 0.60, 0.42, 0.10), Transform3D(Basis.IDENTITY, Vector3(x, 0.46, 0.27)))
				k.sol_box(x - 0.2, 0, 0.5, x + 0.2, 0.3, 0.85))
	for q: Array in [[21.4, -4.2], [21.4, 4.2]]:
		z.omni(Vector3(q[0], 4.3, q[1]), WARM, 1.6, 11.0, {"role": "eve", "by": 0.0, "gi": 1.3, "fog": 0.6})
	z.area(Vector3(24.4, 3.4, 0.0), Vector3(-1, -0.1, 0), 16.0, 5.0, Color(0.92, 0.96, 1.0), 0.13, 12.0, {"role": "day", "gi": 0.8, "fog": 0.3})
	z.probe(Vector3(21.8, 3.4, 0.0), Vector3(5.6, 7.2, 18.4), {"box": true, "off": Vector3(0.2, -1.4, 0.0)})
	z.thing({"id": "envoys.umbrellas", "p": Vector3(21.8, 4.6, 0.0), "kind": "look", "reach": 6.0})
	z.thing({"id": "envoys.slippers", "p": Vector3(19.9, 0.4, -5.6), "kind": "take", "reach": 2.6})


## the porch's open side: six columns, no two alike, and what lies on them
static func open_side(k: Cd) -> void:
	var zs := [-8.3, -6.0, -3.6, 3.6, 6.0, 8.3]
	for j in 6:
		var kind: String = ["andes", "flute", "drum", "twist", "twist", "flute"][j]
		k.put(k.column(kind, 6.2, 0.27, {"key": "lq." + HUE[j], "gold": "gilt", "base": "cu.sl", "cap": 0.52, "name": "_env%d" % j}), Transform3D(Basis.IDENTITY, Vector3(24.05, 0.0, zs[j])))
		k.sol_cyl(Vector3(24.05, 0, zs[j]), 0.30, 6.2)
	k.bx("lq.cr", 23.80, 6.20, -9.3, 24.30, 6.50, 9.3, 0.02)
	k.bx("gilt", 23.76, 6.50, -9.3, 24.34, 6.56, 9.3, 0.01)
	k.bx("pt.wh", 23.84, 6.56, -9.3, 24.26, 7.02, 9.3, 0.0)


# ------------------------------------------------------------------ behind it
static func _passage(z: Node3D, k: Cd) -> void:
	var r := Rooms.dress(z, "envoys.pass", {"floor": {"key": "brk"}, "bands": [[0.0, 1.35, "pt.#7fb2ad"], [1.35, 1.41, "maho", 0.015], [1.41, 99.0, "pt.wh"]], "ceil": {"k": "flat", "key": "pt.wh"}})
	k.sol_floor(r["poly"], 0.0)
	Sets.on(z, r, 3, func(_L: float) -> void:      # a bell for each room, and over it what sort of bell
		k.bx("maho", -2.6, 1.95, 0.0, 2.6, 2.07, 0.03, 0.004)
		for j in 6:
			var x := -2.2 + 0.88 * j
			k.tube("iron", PackedVector3Array([Vector3(x, 2.01, 0.03), Vector3(x, 2.05, 0.10), Vector3(x + 0.06, 1.99, 0.13), Vector3(x + 0.10, 1.90, 0.12)]), 0.007, 6)
			k.lathe_at("brass", v2(x + 0.10, 0.12), PackedVector2Array([v2(0.0, 1.83), v2(0.058, 1.80), v2(0.062, 1.80), v2(0.045, 1.85), v2(0.03, 1.90), v2(0.0, 1.91)]), 14)
			k.put(sign_of(k, j, "", 0.8), Transform3D(Basis.IDENTITY, Vector3(x + 0.05, 2.32, 0.004)))
		for i in 5:      # and what one takes along
			k.tube("brass", PackedVector3Array([Vector3(3.3 + 0.42 * i, 1.72, 0.0), Vector3(3.3 + 0.42 * i, 1.70, 0.07), Vector3(3.3 + 0.42 * i, 1.75, 0.09)]), 0.008, 6, true))
	z.omni(Vector3(7.7, 2.5, -14.7), Color(1.0, 0.86, 0.66), 0.8, 7.0, {"gi": 1.0, "fog": 0.2})
	k.put(Parts.glass_lamp(k, 0.35, 0.7, "g.oil", "iron"), Transform3D(Basis.IDENTITY, Vector3(7.7, 3.0, -14.7)))
	z.thing({"id": "envoys.bells", "p": Vector3(6.8, 1.9, -14.7), "kind": "read", "reach": 2.6})


## the pantry: here everything is kept that the six rooms need to be so very foreign; and here, since there is a stove, the six ambassadors live
## six flags from the beams, each before its own door, all of one length to a hair: it was measured. The seventh, over the caller's chair, is the house's, and was measured too
static func _flags(z: Node3D, k: Cd) -> void:
	for j in 7:
		var x: float = [-12.0, 3.0, 12.0, 3.0, 12.0, -12.0, -18.0][j]
		var zz: float = [-3.7, -3.7, -3.7, 3.7, 3.7, 3.7, 0.0][j]
		var hue: String = (HUE[j] if j < 6 else "ma")
		var h := 2.30 if j < 6 else 2.40
		var w := 1.45
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 7.40, zz)))
		k.tube("gilt", PackedVector3Array([Vector3(-w * 0.5 - 0.10, -0.12, 0), Vector3(w * 0.5 + 0.10, -0.12, 0)]), 0.022, 8, true)
		for s: float in [-1.0, 1.0]:
			k.ball("gilt", Vector3(s * (w * 0.5 + 0.12), -0.12, 0), 0.045, 10)
			k.tube("sk.go", PackedVector3Array([Vector3(s * w * 0.42, -0.12, 0), Vector3(s * w * 0.30, 0.10, 0)]), 0.008, 5)
		k.bx("da." + hue, -w * 0.5, -0.12 - h, -0.008, w * 0.5, -0.10, 0.008, 0.0)
		k.bx("sk.go", -w * 0.5, -0.12 - h, -0.010, w * 0.5, -0.02 - h, 0.010, 0.0)
		for s: float in [0.0, PI]:
			k.push(Transform3D(Basis(Vector3.UP, s), Vector3(0, -0.16 - h * 0.46, 0)))
			for x0: float in [-w * 0.5 + 0.05, w * 0.5 - 0.075]:
				k.bx("sk.go", x0, -h * 0.5 + 0.08, 0.004, x0 + 0.025, h * 0.46, 0.011, 0.0)
			if j < 6:
				k.put(sign_of(k, j, "sk.wh" if j != 2 else "sk.cr", 3.4), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.009)))
			else:
				k.put(_house_sign(k), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.009)))
			k.pop()
		for i in 9:
			Parts.tassel(k, "sk.go", Vector3(-w * 0.5 + w * i / 8.0, -0.12 - h, 0), 0.8)
		k.pop()
	z.thing({"id": "envoys.flags", "p": Vector3(3.0, 5.6, -3.7), "kind": "look", "reach": 6.0})


static func _house_sign(k: Cd) -> String:      # the wheel, as everywhere
	if k.has_part("flag_wheel"):
		return "flag_wheel"
	var p := k.piece("flag_wheel")
	p.mould("gilt", Cd.ring(40, 0.42), Cd.prof_flat(-0.04, 0.08, 0.012, 0.003), true)
	for i in 8:
		var a := TAU * i / 8.0
		var d := v2(cos(a), sin(a))
		var e := v2(-d.y, d.x) * 0.026
		p.plate("gilt", PackedVector2Array([d * 0.05 - e, d * 0.40 - e, d * 0.40 + e, d * 0.05 + e]), 0.006)
	p.plate("gilt", Cd.ring(20, 0.10), 0.010)
	return "flag_wheel"


static func _pantry(z: Node3D, k: Cd) -> void:
	var win: Array = []
	for x: float in [-7.4, -2.6, 2.6, 7.4]:
		win.append({"x": x, "y": 1.55, "w": 1.1, "h": 1.6, "head": "trap", "orders": [[0.13, -0.03, "pt.#7fb2ad"]], "rev": "pt.wh", "deep": 0.6, "open": true, "sill": "plank", "lamp": [DAY, 1.2, 9.0, 0.6]})
	var r := Rooms.dress(z, "envoys.back", {"floor": {"key": "brk"}, "bands": [[0.0, 1.35, "pt.#5f9c98"], [1.35, 1.42, "maho", 0.018], [1.42, 99.0, "pt.#e8c07a"]],
		"ceil": {"k": "beams", "beam": "beam", "bracket": "beam", "gold": "iron", "gap": 1.9, "board": "plank", "h": 0.26, "w": 0.20}}, {"win": {0: win}})
	k.sol_floor(r["poly"], 0.0)
	Abroad.stores(z, k, r)
	Abroad.at_home(z, k, r)
