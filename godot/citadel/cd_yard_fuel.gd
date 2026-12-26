extends RefCounted
## BEHIND THE YARD (2026-12-24). The fuel court, where the bath's fire is fed and what it leaves is made into soap: ash, lye, kitchen fat, and soap set out to dry
## in towers like the wood beside them. And the Meadow of Shells: a beast that has carried for thirty years is not eaten; its shell stands here, in the grass, near
## enough to the gate to hear the bell.
## Axes: the yard's (cd_z_yard.gd).
const Cd := preload("res://citadel/cd_kit.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Street := preload("res://citadel/cd_z_street.gd")

const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const WARM := Color(1.0, 0.78, 0.50)
const RAMP := [16.8, 19.2, -54.4, -60.4, -2.0]      # x0, x1, its head, its foot, how deep


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_court(z, z.k)
	_soap(z, z.k)
	_meadow(z, z.k)


# ------------------------------------------------------------------ the fuel court
static func _court(z: Node3D, k: Cd) -> void:
	Garden.floor_(z, 4.5, -61.5, 31.0, -44.5, 0.5, func(x: float, w: float) -> float: return -100.0 if x > 16.4 and x < 19.6 and w < -54.1 else (0.0 if w > -61.2 else -100.0), "Fuel")
	k.flat("cobb", PackedVector2Array([v2(4.7, -61.0), v2(RAMP[0], -61.0), v2(RAMP[0], RAMP[2]), v2(RAMP[1], RAMP[2]), v2(RAMP[1], -61.0), v2(30.6, -61.0), v2(30.6, -44.7), v2(4.7, -44.7)]), 0.0)
	# the way down to the furnace
	var x0: float = RAMP[0]
	var x1: float = RAMP[1]
	var za: float = RAMP[2]
	var zb: float = RAMP[3]
	var deep: float = RAMP[4]
	k.quad("cu.gy", Vector3(x0, 0, za), Vector3(x1, 0, za), Vector3(x1, deep, zb), Vector3(x0, deep, zb), Vector3(0, 1, -0.3))
	k.quad("cu.gy", Vector3(x0, deep, zb), Vector3(x1, deep, zb), Vector3(x1, deep, -61.5), Vector3(x0, deep, -61.5), Vector3.UP)
	for j in 11:      # ribs across it, for the barrow's wheel and the porter's heel
		var t := (j + 0.5) / 11.0
		k.push(Transform3D(Basis(Vector3.RIGHT, -atan2(-deep, za - zb)), Vector3((x0 + x1) * 0.5, deep * t + 0.01, lerpf(za, zb, t))))
		k.bx("cu.sl", x0 - (x0 + x1) * 0.5, -0.02, -0.05, x1 - (x0 + x1) * 0.5, 0.022, 0.05, 0.006, "b")
		k.pop()
	k.sol_hull(PackedVector3Array([Vector3(x0, 0, za), Vector3(x1, 0, za), Vector3(x0, deep, zb), Vector3(x1, deep, zb), Vector3(x0, deep - 0.5, za), Vector3(x1, deep - 0.5, za), Vector3(x0, deep - 0.5, zb), Vector3(x1, deep - 0.5, zb)]))
	k.sol_box(x0, deep - 0.5, -61.8, x1, deep, zb)
	k.sol_box(16.0, -0.5, za, 20.0, 0.0, za + 0.9)
	for s: float in [-1.0, 1.0]:
		var x := x0 if s < 0.0 else x1
		k.quad("poly", Vector3(x, deep, za), Vector3(x, deep, -61.3), Vector3(x, 0.02, -61.3), Vector3(x, 0.02, za), Vector3(-s, 0, 0))
		k.bx("poly", minf(x, x + s * 0.44), -0.2, -61.2, maxf(x, x + s * 0.44), 0.86, za + 0.5, 0.04, "b")
		k.bx("cal", minf(x - s * 0.05, x + s * 0.5), 0.86, -61.2, maxf(x - s * 0.05, x + s * 0.5), 0.98, za + 0.56, 0.02)
		k.sol_box(minf(x, x + s * 0.44), deep, -61.3, maxf(x, x + s * 0.44), 0.98, za + 0.5)
	# the wall to the east; on it, in the sun, cakes of dung for the slow fire, each with the hand that slapped it there
	Garden.wall(z, v2(30.9, -44.6), v2(30.9, -61.4), 0.0, 3.6, "pt.wh", {"t": 0.6, "cap": "cu.bk"})
	var cake := k.piece("dungcake", 40.0)
	cake.lathe_z("dung", Vector3.ZERO, 0.17, 0.045, 14)
	for i in 5:
		var a := 0.75 + 0.40 * i
		cake.push(Transform3D(Basis(Vector3.BACK, a - PI * 0.5), Vector3(0, -0.02, 0.046)))
		cake.bx("soil", -0.013, 0.035, -0.004, 0.013, 0.115 - 0.02 * absf(i - 2.0), 0.002, 0.0)
		cake.pop()
	k.push(Cd.wall_frame(v2(30.6, -61.0), v2(30.6, -44.8), v2(18, -53), 0.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 771
	for row in 6:
		for i in 36:
			if rng.randf() < 0.10 + 0.05 * row:
				continue
			k.put("dungcake", Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.4, 0.4)), Vector3(0.6 + 0.42 * i + 0.2 * (row % 2) + rng.randf_range(-0.03, 0.03), 0.62 + 0.40 * row, 0.0)))
	k.pop()
	# wood: round stacks like hives, the split faces out, and one long rank under a roof of boards
	var hive := k.piece("wood_hive", 0.0)
	for ring in 17:
		var y := 0.075 + 0.142 * ring
		var r := 1.32 if ring < 11 else 1.32 * sqrt(maxf(0.0, 1.0 - pow((ring - 10.5) / 6.9, 2.0)))
		var n := maxi(4, int(TAU * r / 0.165))
		for i in n:
			var a := TAU * (i + 0.5 * (ring % 2)) / n
			var s := rng.randf_range(0.062, 0.080)
			var out := r + rng.randf_range(-0.03, 0.03)
			hive.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.BACK, rng.randf() * TAU), Vector3(sin(a) * out, y, cos(a) * out)))
			var tri := PackedVector2Array([v2(-s, -s * 0.75), v2(s * 1.05, -s * 0.70), v2(s * 0.5, s * 0.85), v2(-s * 0.45, s * 0.8)])
			var end: String = ["ende", "ende.d", "ende", "ende.g"][rng.randi() % 4]
			hive.face(end, PackedVector3Array([Vector3(tri[0].x, tri[0].y, 0), Vector3(tri[1].x, tri[1].y, 0), Vector3(tri[2].x, tri[2].y, 0), Vector3(tri[3].x, tri[3].y, 0)]), Vector3.BACK)
			for e in 4:
				var p := tri[e]
				var q := tri[(e + 1) % 4]
				var m := (p + q).normalized()
				hive.quad("bark.g" if e == 0 else "ende.d", Vector3(p.x, p.y, 0), Vector3(q.x, q.y, 0), Vector3(q.x, q.y, -0.34), Vector3(p.x, p.y, -0.34), Vector3(m.x, m.y, 0))
			hive.pop()
	for q: Array in [[8.0, -58.0], [11.6, -58.6], [8.4, -54.2], [12.2, -55.0]]:
		k.put("wood_hive", Transform3D(Basis(Vector3.UP, float(q[0]) * 2.0), Vector3(q[0], 0.0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 1.34, 2.4)
	k.put(Craft.ladder(k, 3.0, 0.9), Transform3D(Basis(Vector3.UP, 0.6), Vector3(9.5, 0.0, -52.8)))
	k.lathe_at("bark.g", v2(14.6, -55.9), PackedVector2Array([v2(0.45, 0.0), v2(0.42, 0.14), v2(0.40, 0.58), v2(0.385, 0.62)]), 22)      # a block, an axe in it
	k.flat("ende.d", Cd.ring(22, 0.39, v2(14.6, -55.9)), 0.619)
	k.sol_box(14.2, 0.0, -56.3, 15.0, 0.62, -55.5)
	k.tube("maho", PackedVector3Array([Vector3(14.55, 0.80, -55.9), Vector3(14.1, 1.42, -55.6)]), 0.022, 7, true)
	k.push(Transform3D(Basis(Vector3.UP, 0.6) * Basis(Vector3.BACK, 0.6), Vector3(14.58, 0.74, -55.92)))
	k.prism("iron", PackedVector2Array([v2(-0.16, -0.012), v2(0.07, -0.028), v2(0.07, 0.028), v2(-0.16, 0.012)]), -0.09, 0.09, {})
	k.pop()
	k.put(Shed.cart(k, "wood"), Transform3D(Basis(Vector3.UP, 0.3), Vector3(13.4, 0.0, -48.6)))
	k.sol_box(12.3, 0.0, -50.4, 14.7, 1.6, -46.6)
	Garden.lamp(z, Vector3(15.6, 0.0, -52.6), 2.2, "g.amber", "iron", 1.6, 10.0)
	Garden.lamp(z, Vector3(25.0, 0.0, -47.0), 2.2, "g.amber", "iron", 1.6, 11.0)
	z.omni(Vector3(18.0, 0.9, -60.6), Color(1.0, 0.45, 0.16), 1.6, 5.0, {"nogi": true})      # (the furnace's door glows)
	z.thing({"id": "fuel.cakes", "p": Vector3(30.4, 1.6, -53.0), "kind": "look", "reach": 3.0})
	z.thing({"id": "fuel.wood", "p": Vector3(12.0, 1.4, -56.8), "kind": "look", "reach": 3.4})


static func _soap(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1204
	# towers of soap: every cake touches air on all sides, so they stand open like lace
	for v in 2:
		var t := k.piece("soap_tower_%d" % v, 0.0)
		var y := 0.0
		var ring := 0
		while y < 3.35:
			var r := 1.08 * (1.0 if y < 1.2 else sqrt(maxf(0.0, 1.0 - pow((y - 1.2) / 2.32, 2.0))))
			if r < 0.12:
				break
			var n := maxi(3, int(TAU * r / 0.30))
			for i in n:
				var a := TAU * (i + 0.5 * (ring % 2)) / n
				t.push(Transform3D(Basis(Vector3.UP, a + rng.randf_range(-0.05, 0.05)), Vector3(sin(a) * r, y, cos(a) * r)))
				t.bx("soap" if (v == 0) != (rng.randf() < 0.12) else "soap.g", -0.105, 0.0, -0.085, 0.105, 0.108, 0.075, 0.012)
				t.pop()
			y += 0.112
			ring += 1
	for q: Array in [[22.6, -58.4, 0], [25.6, -58.9, 1], [28.6, -58.2, 0], [27.0, -55.6, 0], [23.6, -55.4, 1]]:
		k.put("soap_tower_%d" % int(q[2]), Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(q[0], 0.0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 1.14, 3.2)
	# the ash, and the hoppers through which water is let to make lye of it
	var heap: Array = []
	for j in 9:
		var u := j / 8.0
		var row := PackedVector3Array()
		for i in 29:
			var a := TAU * i / 28.0
			var q := (1.0 - u) * (1.0 + 0.08 * sin(a * 3.0 + 1.0) + 0.05 * sin(a * 7.0 + u * 9.0))
			row.append(Vector3(28.4 + cos(a) * 1.8 * q, 1.35 * (1.0 - pow(1.0 - u, 1.6)) - 0.02, -47.0 + sin(a) * 1.7 * q))
		heap.append(row)
	k.sheet("ashe", heap, true, -1.0)
	k.sol_cyl(Vector3(28.4, 0, -47.0), 1.3, 0.8)
	for j in 3:
		var c := Vector3(28.9, 0.0, -53.6 + 1.7 * j)
		k.push(Transform3D(Basis.IDENTITY, c))
		for s: float in [-1.0, 1.0]:
			k.quad("plank", Vector3(-0.62, 0.72, s * 0.05), Vector3(0.62, 0.72, s * 0.05), Vector3(0.62, 1.72, s * 0.62), Vector3(-0.62, 1.72, s * 0.62), Vector3(0, -0.5, s))
			k.quad("plank", Vector3(-0.62, 0.74, s * 0.03), Vector3(0.62, 0.74, s * 0.03), Vector3(0.62, 1.72, s * 0.59), Vector3(-0.62, 1.72, s * 0.59), Vector3(0, 0.5, -s))
			k.face("plank", PackedVector3Array([Vector3(s * 0.62, 0.72, 0), Vector3(s * 0.62, 1.72, -0.62), Vector3(s * 0.62, 1.72, 0.62)]), Vector3(s, 0, 0))
			for e: float in [-1.0, 1.0]:
				k.tube("maho", PackedVector3Array([Vector3(s * 0.66, 0.0, e * 0.58), Vector3(s * 0.66, 1.76, e * 0.50)]), 0.045, 6, true)
		k.quad("ashe", Vector3(-0.60, 1.62, 0.55), Vector3(0.60, 1.62, 0.55), Vector3(0.60, 1.62, -0.55), Vector3(-0.60, 1.62, -0.55), Vector3.UP)
		k.pop()
		k.sol_box(c.x - 0.7, 0.0, c.z - 0.6, c.x + 0.7, 1.7, c.z + 0.6)
		if j == 2:      # the one that is being tried: its lid leans beside it, and in it, brown as a nut, floats Annā
			k.push(Transform3D(Basis.IDENTITY, c + Vector3(-1.02, 0, 0)))
			k.lathe("maho", PackedVector2Array([v2(0.252, 0.0), v2(0.288, 0.174), v2(0.30, 0.31), v2(0.288, 0.446), v2(0.252, 0.62), v2(0.234, 0.62), v2(0.262, 0.50), v2(0.266, 0.46)]), 26)
			for y: float in [0.06, 0.26, 0.74, 0.94]:
				var w := 0.30 * (1.0 - 0.16 * pow(absf(y - 0.5) * 2.0, 2.0))
				k.lathe("iron", PackedVector2Array([v2(w - 0.004, 0.62 * y - 0.02), v2(w + 0.008, 0.62 * y - 0.017), v2(w + 0.008, 0.62 * y + 0.017), v2(w - 0.004, 0.62 * y + 0.02)]), 26)
			k.flat("wa.tarn", Cd.ring(26, 0.268), 0.52)
			k.push(Transform3D(Basis(Vector3(0.4, 0.0, 1.0).normalized(), 0.35), Vector3(-0.07, 0.523, 0.05)))
			k.ball("food.nut", Vector3.ZERO, 0.0225, 14, 1.30)
			k.pop()
			k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 1.24), Vector3(-0.10, 0.235, 0.43)))
			k.prism("maho", Cd.ring(22, 0.228), -0.012, 0.012, {})
			k.bx("maho", -0.17, 0.012, -0.022, 0.17, 0.034, 0.022, 0.004, "b")
			k.pop()
			k.pop()
		else:
			k.put(barrel(k, 0.30, 0.62), Transform3D(Basis.IDENTITY, c + Vector3(-1.02, 0, 0)))
		k.tube("lath", PackedVector3Array([c + Vector3(-0.55, 0.74, 0), c + Vector3(-1.0, 0.64, 0)]), 0.03, 6)
		k.sol_cyl(c + Vector3(-1.02, 0, 0), 0.32, 0.6)
	for q: Array in [[21.4, -46.0], [22.2, -46.4], [21.6, -46.9]]:
		k.put(barrel(k, 0.36, 0.86), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.38, 0.86)
	# the kettle, on a hearth of its own, a stair of three stones to it and a paddle as long as an oar
	var c := Vector3(23.0, 0.0, -50.8)
	k.push(Transform3D(Basis.IDENTITY, c))
	k.lathe("brkr", PackedVector2Array([v2(1.26, 0.0), v2(1.26, 0.86), v2(1.18, 0.94), v2(0.98, 0.94)]), 32)
	k.lathe("copp", PackedVector2Array([v2(0.98, 0.90), v2(1.04, 1.18), v2(1.12, 1.26), v2(1.10, 1.31), v2(1.0, 1.26), v2(0.94, 1.0)]), 40)
	k.lathe("soap.g", PackedVector2Array([v2(0.99, 1.12), v2(0.6, 1.135), v2(0.0, 1.12)]), 30)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.12, -1.235)))
	k.plate("g.ember", Cd.outline("round", 0.62, 0.52, 8), 0.006)
	k.mould("iron", Cd.outline("round", 0.62, 0.52, 8), Cd.prof_flat(0.0, 0.08, 0.06, 0.01), false)
	k.pop()
	for j in 2:
		k.bx("cu.gy", -0.7, 0.0, 1.24 + 0.32 * j, 0.7, 0.52 - 0.26 * j, 1.58 + 0.32 * j, 0.02, "b")
	k.tube("maho", PackedVector3Array([Vector3(-0.3, 1.0, 0.1), Vector3(0.5, 2.7, 1.3)]), [0.05, 0.028], 7, true)
	k.pop()
	k.sol_cyl(c, 1.3, 1.3)
	k.sol_box(c.x - 0.7, 0.0, c.z + 1.24, c.x + 0.7, 0.5, c.z + 1.9)
	Garden.steam(z, c + Vector3(0, 1.3, 0), 0.9, {"n": 16, "size": 1.9, "up": 0.55, "a": 0.11, "life": 5.0, "far": 60.0})
	z.omni(c + Vector3(0, 0.5, -1.7), Color(1.0, 0.44, 0.15), 1.3, 3.6, {"nogi": true})
	# moulds in a frame, a knife of wire; who minds it all
	k.bx("plank", 19.9, 0.70, -48.5, 21.7, 0.76, -47.7, 0.01)
	for x: float in [20.0, 21.6]:
		k.bx("maho", x - 0.05, 0.0, -48.45, x + 0.05, 0.70, -47.75, 0.01, "b")
	k.sol_box(19.9, 0.0, -48.5, 21.7, 0.9, -47.7)
	k.bx("soap", 20.1, 0.76, -48.40, 21.5, 0.88, -47.80, 0.01, "b")
	for i in 7:
		k.bx("beam", 20.29 + 0.17 * i, 0.875, -48.41, 20.30 + 0.17 * i, 0.884, -47.79, 0.0)
	k.put(Street._cat(k, 1), Transform3D(Basis(Vector3.UP, 1.0), Vector3(24.6, 0.0, -48.6)))
	k.put(Street._cat(k, 3), Transform3D(Basis(Vector3.UP, 2.4), Vector3(21.0, 0.88, -48.1)))
	z.thing({"id": "fuel.soap", "p": Vector3(24.8, 1.6, -56.6), "kind": "take", "reach": 3.4})
	z.thing({"id": "fuel.kettle", "p": c + Vector3(0, 1.2, 0), "kind": "use", "reach": 2.6})
	z.thing({"id": "fuel.lye", "p": Vector3(28.0, 1.2, -51.8), "kind": "look", "reach": 2.6})


static func barrel(k: Cd, r: float, h: float) -> String:
	var nm := "barrel_%d_%d" % [int(r * 100), int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.lathe("maho", PackedVector2Array([v2(r * 0.84, 0.0), v2(r * 0.96, h * 0.28), v2(r, h * 0.5), v2(r * 0.96, h * 0.72), v2(r * 0.84, h), v2(r * 0.78, h), v2(r * 0.78, h - 0.05), v2(0.0, h - 0.05)]), 26)
	for y: float in [0.06, 0.26, 0.74, 0.94]:
		var w := r * (1.0 - 0.16 * pow(absf(y - 0.5) * 2.0, 2.0))
		p.lathe("iron", PackedVector2Array([v2(w - 0.004, h * y - 0.02), v2(w + 0.008, h * y - 0.017), v2(w + 0.008, h * y + 0.017), v2(w - 0.004, h * y + 0.02)]), 26)
	return nm


# ------------------------------------------------------------------ the Meadow of Shells
## a beast's shell, l long; kind 0 on its rim as it stood, 1 propped up on a stone so that one can go in under it, 2 on its back, holding rain
static func shell(k: Cd, l: float, kind: int) -> String:
	var nm := "shell_%d_%d" % [int(l * 100), kind]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 0.0)
	var R := Vector3(0.36, 0.44, 0.5) * l
	var at := func(a: float, b: float, g: float) -> Vector3:
		var q := pow(maxf(0.0, cos(a)), 0.62)
		return Vector3(cos(b) * (R.x - g) * q, (R.y - g) * pow(maxf(0.0, sin(a)), 0.9), sin(b) * (R.z - g) * q)
	var up := 1.0
	if kind == 2:
		p.push(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, R.y * 0.94, 0)))
	for g: float in [0.0, 0.045 * l]:
		var rows: Array = []
		for j in 13:
			var row := PackedVector3Array()
			for i in 41:
				row.append(at.call(j / 12.0 * PI * 0.5, TAU * i / 40.0, g))
			rows.append(row)
		p.sheet("glyp" if g == 0.0 else "cal.o", rows, true, -1.0 if g == 0.0 else 1.0)
	var rim: Array = []
	for g: float in [0.0, 0.045 * l]:
		var row := PackedVector3Array()
		for i in 41:
			row.append(at.call(0.0, TAU * i / 40.0, g))
		rim.append(row)
	p.sheet("glyp", rim, true, 1.0)
	for i in 30:
		var b := TAU * (i + 0.5) / 30.0
		p.ball("glyp", (at.call(0.0, b, 0.0) as Vector3) * 1.01 + Vector3(0, 0.015 * l, 0), 0.036 * l, 8, 0.9)
	for lv in 8:
		var a := (lv + 0.75) / 8.6 * PI * 0.5
		var n := maxi(5, roundi(24.0 * pow(cos(a), 0.62)))
		for i in n:
			var b := TAU * (i + 0.5 * (lv % 2)) / n
			var c: Vector3 = at.call(a, b, 0.0)
			var N := ((at.call(a + 0.01, b, 0.0) as Vector3) - (at.call(a - 0.01, b, 0.0) as Vector3)).cross((at.call(a, b + 0.01, 0.0) as Vector3) - (at.call(a, b - 0.01, 0.0) as Vector3)).normalized()
			if N.dot(c) < 0.0:
				N = -N
			var side := N.cross(Vector3.UP if absf(N.y) < 0.95 else Vector3.RIGHT).normalized()
			p.push(Transform3D(Basis(side, N, side.cross(N)), c))
			p.lathe("glyp", PackedVector2Array([v2(0.052 * l, -0.008 * l), v2(0.047 * l, 0.006 * l), v2(0.030 * l, 0.009 * l), v2(0.013 * l, 0.017 * l), v2(0.0, 0.018 * l)]), 8)
			p.pop()
	if kind == 2:
		p.pop()
		p.lathe("wa.tarn", PackedVector2Array([v2(R.x * 0.93, R.y * 0.72), v2(0.0, R.y * 0.72)]), 30)
	return nm


static func hen(k: Cd, j: int) -> String:
	var nm := "hen_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var key: String = ["wo.#a85a2c", "wo.#efe6d2", "wo.#3a2a26"][j % 3]
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.16) * Basis.from_scale(Vector3(0.74, 0.80, 1.0)), Vector3(0, 0.20, 0)))
	p.ball(key, Vector3.ZERO, 0.145, 14, 1.0)
	p.pop()
	var peck := j == 1
	var hd := Vector3(0, 0.16, 0.24) if peck else Vector3(0, 0.375, 0.13)
	p.tube(key, PackedVector3Array([Vector3(0, 0.24, 0.07), Vector3(0, 0.27, 0.15) if peck else Vector3(0, 0.31, 0.115), hd]), [0.080, 0.055, 0.036], 9, true)
	p.ball(key, hd, 0.040, 10)
	p.tube("gz.oc", PackedVector3Array([hd + Vector3(0, -0.004, 0.034), hd + (Vector3(0, -0.05, 0.05) if peck else Vector3(0, -0.012, 0.075))]), [0.014, 0.002], 6, true)
	for i in 3:
		p.ball("gz.cr", hd + Vector3(0, 0.040, 0.018 - 0.020 * i), 0.014, 6)
	p.ball("gz.cr", hd + Vector3(0, -0.036, 0.032), 0.013, 6)
	for i in 5:
		p.tube(key, PackedVector3Array([Vector3(0, 0.24, -0.10), Vector3((i - 2) * 0.014, 0.33 - 0.012 * absf(i - 2.0), -0.19), Vector3((i - 2) * 0.030, 0.35 - 0.03 * absf(i - 2.0), -0.25)]), [0.040, 0.030, 0.006], 6, true)
	for s: float in [-1.0, 1.0]:
		p.tube("gz.oc", PackedVector3Array([Vector3(s * 0.045, 0.10, 0.01), Vector3(s * 0.045, 0.012, 0.02), Vector3(s * 0.045, 0.006, 0.065)]), 0.007, 5, true)
	return nm


const LIE := [[-24.6, -50.6, 3.6, 0, 0.5], [-19.4, -56.0, 4.2, 1, -0.5], [-13.8, -50.4, 3.2, 0, 1.9], [-8.6, -56.4, 3.9, 0, -0.2], [-3.6, -51.4, 3.4, 2, 0.9], [0.9, -56.6, 4.4, 1, 0.35], [-26.2, -57.2, 2.8, 0, 2.6], [-14.6, -57.8, 2.6, 0, 0.1], [1.4, -50.0, 2.4, 0, -0.9]]


static func _meadow(z: Node3D, k: Cd) -> void:
	Garden.floor_(z, -30.0, -61.5, 5.0, -47.0, 0.5, func(x: float, w: float) -> float: return rise(x, w), "Meadow")
	var rows: Array = []
	for j in 31:
		var w := -61.2 + 0.456 * j
		var row := PackedVector3Array()
		for i in 67:
			var x := -29.2 + 34.0 * i / 66.0
			row.append(Vector3(x, rise(x, w), w))
		rows.append(row)
	k.sheet("meado", rows, false, -1.0)
	# a path trodden through it, from the gate by the fuel to the bench
	var way := Garden.snake([v2(4.6, -54.0), v2(0.0, -53.4), v2(-6.0, -53.8), v2(-12.0, -53.2), v2(-18.0, -53.0), v2(-23.0, -54.0), v2(-27.4, -53.6)], 0.6)
	var lev: Array = []
	for p in way:
		lev.append(rise(p.x, p.y) + 0.018)
	_path(k, way, lev)
	for q: Array in LIE:
		var y := rise(q[0], q[1])
		var l: float = q[2]
		var fr := Transform3D(Basis(Vector3.UP, q[4]) * Basis(Vector3.RIGHT, 0.05 * sin(float(q[0]))), Vector3(q[0], y - (0.06 * l if int(q[3]) != 1 else -0.62), q[1]))
		if int(q[3]) == 1:      # propped: it leans on two stones, its other side in the grass
			fr = Transform3D(Basis(Vector3.UP, q[4]) * Basis(Vector3.RIGHT, -0.30), Vector3(q[0], y + 0.42, q[1]))
			for s: float in [-1.0, 1.0]:
				k.put(Garden.boulder(k, 1 + int(s > 0.0)), Transform3D(Basis(Vector3.UP, float(q[4]) + s).scaled(Vector3(0.80, 0.63 * l, 0.80)), Vector3(q[0], y - 0.12, q[1]) + Basis(Vector3.UP, q[4]) * Vector3(s * l * 0.20, 0.0, l * 0.395)))
		k.put(shell(k, l, q[3]), fr)
		k.push(fr)
		if int(q[3]) == 1:
			k.sol_box(-l * 0.33, 0.12 * l, -l * 0.46, l * 0.33, l * 0.44, l * 0.20)
		else:
			k.sol_box(-l * 0.31, 0.0, -l * 0.42, l * 0.31, l * 0.36, l * 0.42)
		k.pop()
		# what it was called: a sign painted on its brow, a wreath of wool
		if int(q[3]) != 2:
			var s := Craft.sign_of(k, int(absf(float(q[0])) * 3.0) % 8, ["pt.wh", "pt.cr", "pt.tq", "pt.go"][int(absf(float(q[1]))) % 4], 0.13 * l * 0.55, 0.012)
			k.put(s, fr * Transform3D(Basis(Vector3.RIGHT, -0.62), Vector3(0, l * 0.265, l * 0.425)))
		if int(l * 10.0) % 3 != 1 and int(q[3]) == 0:
			var ring := PackedVector3Array()
			for i in 25:
				var a := TAU * i / 24.0
				ring.append(fr * Vector3(cos(a) * l * 0.215, l * (0.405 + 0.012 * sin(a * 5.0)), sin(a) * l * 0.27))
			k.tube("wo.#c2453a", ring, 0.045, 6)
	# hens under the one, a cushion under the other; the tree
	var h := Vector3(-19.4, 0, -56.0)
	for i in 9:
		var a := i * 2.4
		var p := h + Vector3(sin(a) * (0.6 + 0.24 * i), 0, 1.6 + cos(a) * (0.5 + 0.16 * i))
		k.put(hen(k, i), Transform3D(Basis(Vector3.UP, a * 1.7).scaled(Vector3.ONE * 1.15), Vector3(p.x, rise(p.x, p.z), p.z)))
	k.put(Parts.rug(k, "kl.awayo", 1.4, 2.2, "kl.brown"), Transform3D(Basis(Vector3.UP, 0.35), Vector3(0.9, rise(0.9, -56.2) + 0.03, -56.2)))
	for i in 3:
		k.put(Parts.cushion(k, ["ab.red", "rd.madder", "ab.blue"][i], 0.52, 0.52, 0.13), Transform3D(Basis(Vector3.UP, 0.35 + 0.3 * i), Vector3(0.45 + 0.5 * i, rise(0.9, -56.6) + 0.05, -56.9 + 0.2 * i)))
	k.put(Garden.bench(k, 1.9, "cal"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-28.0, rise(-28.0, -53.8), -53.8)))
	var g: RefCounted = z.grow()
	g.put("cherry", Vector3(-10.6, rise(-10.6, -53.0) - 0.05, -50.6), 0.6, 0.8)
	z.set_meta("plants_far", 1.6)
	Garden.field(z, Rect2(-28.8, -60.8, 33.2, 13.2), 0.36, func(x: float, w: float) -> Variant:
		var p := v2(x, w)
		for q: Array in LIE:
			var e := (p - v2(q[0], q[1])).rotated(float(q[4]))
			if v2(e.x / (float(q[2]) * 0.36), e.y / (float(q[2]) * 0.47)).length() < 1.0:
				return ""
		var d := 99.0
		for i in way.size() - 1:
			d = minf(d, Geometry2D.get_closest_point_to_segment(p, way[i], way[i + 1]).distance_to(p))
		if d < 0.50:
			return ""
		var u := sin(x * 0.7 + 1.3 * sin(w * 0.5)) + sin(w * 0.9 + 0.8 * sin(x * 0.4))
		var c := fposmod(sin(x * 12.99 + w * 78.23) * 43758.5, 1.0)
		if u > 1.15:
			return "poppy" if c < 0.8 else "stipa.go"
		if u > 0.75:
			return "cornlily" if c < 0.35 else ("daisy" if c < 0.7 else "stipa.go")
		if u < -1.25:
			return "clover" if c < 0.6 else "aster"
		return "stipa.go" if c < 0.20 else ("themeda" if c < 0.34 else ("tussock" if c < 0.56 else ("turf" if c < 0.92 else "poppy"))), func(x: float, w: float) -> float: return rise(x, w), 0.9)
	Garden.lamp(z, Vector3(-26.6, rise(-26.6, -52.4), -52.4), 1.6, "g.amber", "gilt", 1.2, 8.0)
	Garden.lamp(z, Vector3(3.2, rise(3.2, -52.8), -52.8), 1.6, "g.amber", "gilt", 1.2, 8.0)
	z.thing({"id": "meadow.shells", "p": Vector3(-8.6, 1.4, -56.0), "kind": "look", "reach": 4.0})
	z.thing({"id": "meadow.oldest", "p": Vector3(0.9, 1.2, -55.6), "kind": "sit", "reach": 2.6})
	z.thing({"id": "meadow.hens", "p": Vector3(-19.4, 0.6, -54.6), "kind": "look", "reach": 3.0})
	z.thing({"id": "meadow.bench", "p": Vector3(-28.0, 0.5, -53.8), "kind": "sit", "reach": 2.0})


static func rise(x: float, w: float) -> float:
	if w < -61.0 or w > -47.3 or x > 4.75 or x < -29.0:
		return 0.0
	var e := smoothstep(0.0, 2.2, minf(minf(w + 61.0, -47.3 - w), minf(4.75 - x, x + 29.0)))
	return e * (0.10 + 0.11 * sin(x * 0.42) * cos(w * 0.5) + 0.05 * sin(x * 1.1 + w * 0.8))


static func _path(k: Cd, line: PackedVector2Array, lev: Array) -> void:
	preload("res://citadel/cd_flow.gd").ribbon(k, "till", line, 0.85, lev)
