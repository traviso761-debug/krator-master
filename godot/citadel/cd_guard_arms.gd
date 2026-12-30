extends RefCounted
## THE ARMOURY (second draft, 2026-12-24): a company of helmets. *His flashing eyes, his floating hair.* Six score helmets stand on rods in the dark, each as high as the head it was
## made for *(p)*; twenty-four men polish them every morning, five apiece, and nobody has worn one for a hundred and ninety years. Up the lane between them one walks toward a black
## glass in the middle of forty-eight blades, and somebody is standing in it. Over the helmets hang the horses' tails, and when a door opens they all move a little. In one corner,
## behind a canvas, stand twelve muskets; those are the ones that are used.
## (cd_z_guard.gd calls it, in its own axes: x east, z south, y 0 the floor.)
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const WARM := Color(1.0, 0.80, 0.54)
const DAY := Color(0.92, 0.96, 1.0)
const EVE := {"role": "eve", "by": 0.0}
const X0 := -3.6
const X1 := 17.0
const Z0 := -30.0
const Z1 := -16.0
const HIGH := 7.4
const LANE := 8.9                                    # the lane between the helmets, in line with the door
const GLASS := 3.10                                  # how high the middle of the black glass is
const SLOT := [5.4, -24.9, 12.4, -22.9]              # the opening in the roof: x0 z0 x1 z1 (cd_shell_guard.gd sets its lantern over it)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var P := Cd.rect2(X0, Z0, X1, Z1)
	var hole := Cd.rect2(SLOT[0], SLOT[1], SLOT[2], SLOT[3])
	var r := Rooms.dress(z, "guard.arms", {
		"bands": [[0.0, 0.14, "cu.bk", 0.02], [0.14, 0.95, "lq.bk"], [0.95, 1.0, "bron", 0.02], [1.0, 5.30, "vt.#54302d"], [5.30, 5.36, "bron", 0.02], [5.36, 99.0, "beam.k"]],
		"door": {"o": {"head": "persian", "n": 12, "orders": [[0.10, -0.05, "bron"], [0.18, 0.05, "haft"], [0.05, 0.04, "bron"]], "rev": "beam", "sill": "cu.bk"}},
		"ceil": {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "bron", "board": "beam.k", "gap": 1.95, "h": 0.40, "w": 0.28, "wells": [hole]}}, {})
	k.flat("blk", P, 0.0, true)
	k.sol_floor(P, 0.0)
	for q: Array in [[0.46, 0.49], [0.58, 0.61]]:
		k.band("bron", Cd.inset(P, q[0]), Cd.inset(P, q[1]), 0.004)
	k.flat("cu.gy", Cd.rect2(LANE - 0.62, Z0 + 0.9, LANE + 0.62, Z1), 0.005, true)      # (the lane: worn, and therefore grey)
	# the slot in the roof: its four sides
	for e in 4:
		k.on_wall(hole[e], hole[(e + 1) % 4], v2((SLOT[0] + SLOT[2]) * 0.5, (SLOT[1] + SLOT[3]) * 0.5), 0.0)
		k.quad("pt.cm", Vector3(0, HIGH - 0.02, 0), Vector3(hole[e].distance_to(hole[(e + 1) % 4]), HIGH - 0.02, 0), Vector3(hole[e].distance_to(hole[(e + 1) % 4]), HIGH + 1.7, 0), Vector3(0, HIGH + 1.7, 0), Vector3.BACK)
		k.pop()
	_glass(z, k, r)
	_ranks(z, k, r)
	_company(z, k)
	_hair(z, k)
	_pikes(z, k, r)
	_bench(z, k)
	_corner(z, k)
	var c := Vector3((SLOT[0] + SLOT[2]) * 0.5, HIGH + 1.0, (SLOT[1] + SLOT[3]) * 0.5)
	z.area(c, Vector3(0.0, -1, 0.10), SLOT[2] - SLOT[0], 2.0, DAY, 2.6, 17.0, {"role": "day", "gi": 1.3, "fog": 0.5})
	for j in 3:
		z.beam("Slot%d" % j, Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.16), c + Vector3(-2.3 + 2.3 * j, -0.6, 0)), 2.0, 1.7, 7.6, 0.8, {"k": 0.030, "dust": 0.5, "col": DAY, "round": false})
	for q: Array in [[LANE - 1.15, Z0 + 1.15], [LANE + 1.15, Z0 + 1.15], [LANE - 1.6, -18.6], [LANE + 1.6, -18.6]]:
		k.put(Parts.stand_lamp(k, 1.35, "g.amber", "bron"), Transform3D(Basis.IDENTITY, Vector3(q[0], 0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.22, 1.4)
		z.omni(Vector3(q[0], 1.62, q[1]), WARM, 1.9, 10.0, {"role": "eve", "by": 0.18, "gi": 1.4, "fog": 0.4})
	z.probe(Vector3(6.7, 3.6, -23.0), Vector3(21.0, 7.8, 14.6), {"interior": true, "box": true, "off": Vector3(2.2, -1.6, 3.4)})
	z.dust(Vector3(LANE, 3.4, -23.9), Vector3(8.0, 5.0, 3.0), 140, Color(0.9, 0.95, 1.0), 0.008)
	z.thing({"id": "guard.arms.glass", "p": Vector3(LANE, 1.7, Z0 + 0.2), "kind": "look", "reach": 5.0})
	z.thing({"id": "guard.arms.company", "p": Vector3(LANE - 1.3, 1.5, -21.7), "kind": "look", "reach": 3.0})
	z.thing({"id": "guard.arms.hair", "p": Vector3(LANE, 5.6, -24.0), "kind": "look", "reach": 7.0})
	z.thing({"id": "guard.arms.missing", "p": Vector3(X0 + 0.1, 1.9, -20.4), "kind": "look", "reach": 3.4})
	z.thing({"id": "guard.arms.pikes", "p": Vector3(2.0, 1.4, Z1 - 0.3), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the black glass, and the blades round it
static func _glass(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 0, func(_L: float) -> void:
		var x := LANE - (X0 + X1) * 0.5
		k.lathe_z("bron", Vector3(x, GLASS, 0.0), 1.075, 0.075, 96)
		k.lathe_z("obs", Vector3(x, GLASS, 0.0), 1.0, 0.085, 96)
		for j in 48:
			var a := TAU * j / 48.0
			k.put(Regalia.sword(k), Transform3D(Basis(Vector3.BACK, a), Vector3(x, GLASS, 0.035) + Basis(Vector3.BACK, a) * Vector3(0, 1.13, 0)))
			var b := a + PI / 48.0
			k.put(_leafblade(k), Transform3D(Basis(Vector3.BACK, b), Vector3(x, GLASS, 0.012) + Basis(Vector3.BACK, b) * Vector3(0, 1.52, 0))))
	k.sol_box(LANE - 1.0, 0.0, Z0, LANE + 1.0, 0.34, Z0 + 0.42)
	k.sb("cu.bk", LANE - 1.0, 0.0, Z0, LANE + 1.0, 0.34, Z0 + 0.42, 0.02)


# ------------------------------------------------------------------ blades, all alike, all at one slant; three are out
static func _ranks(z: Node3D, k: Cd, r: Dictionary) -> void:
	for e: int in [1, 3]:
		Sets.on(z, r, e, func(L: float) -> void:
			var n := 50
			for row in 3:
				var y := 1.42 + 1.26 * row
				for q: float in [0.17, 0.80]:
					k.bx("lq.bk", -L * 0.5 + 0.35, y + q, 0.0, L * 0.5 - 0.35, y + q + 0.035, 0.05, 0.005, "n")
				for j in n:
					var x := -L * 0.5 + 0.55 + (L - 1.1) * (j + 0.5) / n
					if e == 1 and x < -L * 0.5 + 3.3:      # (behind the canvas)
						continue
					if e == 3 and row == 0 and j in [18, 19, 20]:      # lent to the Envoys' House, where a door has a sentry
						k.plate("vt.#34100f", PackedVector2Array([v2(x - 0.10, y + 0.06), v2(x - 0.02, y + 0.06), v2(x + 0.27, y + 0.84), v2(x + 0.22, y + 0.90)]), 0.004)
						continue
					k.put(Regalia.sword(k), Transform3D(Basis(Vector3.BACK, -0.36), Vector3(x - 0.10, y, 0.062))))
	# north, on the long side: shields
	Sets.on(z, r, 0, func(_L: float) -> void:
		for row in 4:
			for j in 9:
				k.put(_shield(k), Transform3D(Basis.IDENTITY, Vector3(X0 + 0.95 + 0.98 * j + 0.49 * (row % 2) - (X0 + X1) * 0.5, 1.58 + 0.90 * row, 0.02))))


static func _shield(k: Cd) -> String:
	var nm := "shield"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("lq.bk", PackedVector2Array([v2(0.375, 0.006), v2(0.33, 0.030), v2(0.22, 0.066), v2(0.10, 0.085), v2(0.0, 0.088)]), 44)
	p.lathe("steel", PackedVector2Array([v2(0.405, 0.0), v2(0.405, 0.018), v2(0.385, 0.024), v2(0.368, 0.012)]), 44)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		p.lathe_at("steel", v2(cos(a) * 0.165, sin(a) * 0.165), PackedVector2Array([v2(0.036, 0.070), v2(0.034, 0.090), v2(0.016, 0.104), v2(0.0, 0.106)]), 14)
	p.pop()
	return nm


# ------------------------------------------------------------------ the company
static func _company(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 120
	for row in 6:
		for j in 20:
			var side := -1.0 if j < 14 else 1.0
			var i := 13 - j if j < 14 else j - 14
			var p := Vector3(LANE + side * (1.22 + 0.74 * i), 0.0, -21.4 - 0.94 * row)
			if row == 0 and j == 13:      # (it is on the bench)
				k.put(_rod(k), Transform3D(Basis.IDENTITY, p))
				continue
			k.put(_head_of(k, rng.randi() % 6), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.05, 0.05)), p))
	k.sol_box(LANE - 11.1, 0.0, -26.4, LANE - 0.98, 1.4, -21.15)
	k.sol_box(LANE + 0.98, 0.0, -26.4, LANE + 5.2, 1.4, -21.15)


static func _rod(k: Cd) -> String:
	var nm := "helmrod"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe("cu.bk", PackedVector2Array([v2(0.115, 0.0), v2(0.115, 0.02), v2(0.03, 0.035), v2(0.012, 0.06)]), 14)
	p.tube("iron", PackedVector3Array([Vector3(0, 0.04, 0), Vector3(0, 1.62, 0)]), 0.010, 7, true)
	return nm


## a helmet at the height of somebody's head, mail to where the shoulders would be, a horse's tail from its point
static func _head_of(k: Cd, j: int) -> String:
	var nm := "helm_%d" % j
	if k.has_part(nm):
		return nm
	var h: float = [1.44, 1.49, 1.53, 1.57, 1.60, 1.66][j]
	var p := k.piece(nm, 40.0)
	p.lathe("cu.bk", PackedVector2Array([v2(0.115, 0.0), v2(0.115, 0.02), v2(0.03, 0.035), v2(0.012, 0.06)]), 14)
	p.tube("iron", PackedVector3Array([Vector3(0, 0.04, 0), Vector3(0, h + 0.1, 0)]), 0.010, 7)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, h, 0)))
	helmet(p, j)
	p.pop()
	return nm


## the helmet alone, its rim at the origin
static func helmet(p: Cd, seed_ := 0) -> void:
	p.lathe("steel", PackedVector2Array([v2(0.128, 0.0), v2(0.131, 0.05), v2(0.114, 0.11), v2(0.071, 0.165), v2(0.026, 0.20), v2(0.012, 0.25), v2(0.0, 0.28)]), 32)
	p.lathe("bron", PackedVector2Array([v2(0.129, -0.012), v2(0.140, 0.0), v2(0.140, 0.028), v2(0.130, 0.038)]), 32)
	p.lathe("mail", PackedVector2Array([v2(0.158, -0.25), v2(0.146, -0.14), v2(0.133, -0.05), v2(0.126, 0.0)]), 28)
	p.bx("steel", -0.011, -0.13, 0.126, 0.011, 0.03, 0.142, 0.003)
	var rng := RandomNumberGenerator.new()
	rng.seed = 400 + seed_
	for i in 16:
		var a := TAU * i * 0.382
		var L := rng.randf_range(0.42, 0.66)
		var way := Vector3(cos(a) * 0.5, 0, sin(a) * 0.4 - 0.75) * rng.randf_range(0.10, 0.17)
		p.tube("hair", PackedVector3Array([Vector3(0, 0.255, 0), Vector3(way.x * 0.6, 0.31, way.z * 0.6), way + Vector3(0, 0.26, 0), way * 1.25 + Vector3(0, 0.26 - L * 0.5, 0), way * 1.32 + Vector3(0.01 * sin(i * 3.0), 0.26 - L, 0)]), [0.006, 0.013, 0.014, 0.010, 0.002], 5)


# ------------------------------------------------------------------ the floating hair
static func _hair(z: Node3D, k: Cd) -> void:
	var rows: Array = []
	for j in 8:
		var q := -29.0 + 1.28 * j
		var y := 6.62
		k.tube("iron", PackedVector3Array([Vector3(X0 + 0.1, y + 0.05, q), Vector3(X1 - 0.1, y + 0.05, q)]), 0.014, 7, true)
		var w := Cd.new()
		var rng := RandomNumberGenerator.new()
		rng.seed = 40 + j
		var n := 44
		for i in n:
			var x := lerpf(X0 + 0.4, X1 - 0.4, (i + 0.5 * (j % 2)) / n)
			var s := 0.92 + rng.randf_range(-0.10, 0.14)
			w.put(_hank(w, "wh" if j == 3 and i == 27 else "bk"), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1.25, s, 1.25)), Vector3(x, 0, 0)))
		rows.append(z.mover("Hair%d" % j, w, Transform3D(Basis.IDENTITY, Vector3(0, y, q))))
	var t := [0.0]
	z.tick(func(dt: float) -> void:
		t[0] = float(t[0]) + dt
		var now := float(t[0])
		for j in rows.size():
			var h: Node3D = rows[j]
			h.rotation.x = 0.050 * sin(now * 0.7 - j * 0.78) + 0.02 * sin(now * 0.31 + j)
			h.position.x = 0.02 * sin(now * 0.43 - j * 0.6))


## a horsetail in its cup, 1.3 m, hanging from the origin
static func _hank(k: Cd, hue: String) -> String:
	var nm := "hank_" + hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe("gilt", PackedVector2Array([v2(0.026, -0.075), v2(0.040, -0.07), v2(0.036, -0.03), v2(0.018, 0.0), v2(0.008, 0.045), v2(0.0, 0.05)]), 10)
	var rows: Array = []
	for j in 10:
		var u := j / 9.0
		var w: float = [0.026, 0.044, 0.056, 0.060, 0.058, 0.052, 0.043, 0.031, 0.017, 0.002][j]
		var m := Vector3(0.05 * sin(u * 4.2), 0, 0.045 * sin(u * 3.1 + 0.8) - 0.032)
		var row := PackedVector3Array()
		for i in 13:
			var a := TAU * i / 12.0
			var q := w * (1.0 + 0.20 * cos(a * 4.0 + u * 2.0))
			row.append(Vector3(cos(a) * q, -0.05 - 1.25 * u, sin(a) * q) + m * u)
		rows.append(row)
	p.sheet("sk." + hue, rows, true, 1.0)
	return nm


# ------------------------------------------------------------------ pikes, for a drill nobody else has kept
static func _pikes(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 2, func(_L: float) -> void:      # (x runs west there)
		var x0 := (X0 + X1) * 0.5 - 6.9
		var x1 := (X0 + X1) * 0.5 - X0 - 0.4
		k.bx("lq.bk", x0, 3.0, 0.0, x1, 3.10, 0.14, 0.01, "n")
		k.bx("cu.bk", x0, 0.0, 0.0, x1, 0.12, 0.42, 0.02, "n")
		var n := 74
		for j in n:
			k.put(_pike(k), Transform3D(Basis(Vector3.BACK, 0.004 * sin(j * 2.3)) * Basis(Vector3.RIGHT, -0.068), Vector3(lerpf(x0 + 0.1, x1 - 0.1, (j + 0.5) / n), 0.12, 0.35))))
	k.sol_box(X0, 0.0, Z1 - 0.45, 6.9, 3.0, Z1)


static func _pike(k: Cd) -> String:
	var nm := "pike"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.tube("beam", PackedVector3Array([Vector3.ZERO, Vector3(0, 4.35, 0)]), [0.019, 0.015], 8)
	p.lathe("bron", PackedVector2Array([v2(0.021, 4.24), v2(0.024, 4.27), v2(0.021, 4.36)]), 10)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 4.32, 0)))
	for s: float in [-1.0, 1.0]:
		p.face("steel", PackedVector3Array([Vector3(0, 0, 0.012), Vector3(s * 0.030, 0.07, 0), Vector3(0, 0.36, 0)]), Vector3(s * 0.4, 0, 1))
		p.face("steel", PackedVector3Array([Vector3(0, 0, -0.012), Vector3(s * 0.030, 0.07, 0), Vector3(0, 0.36, 0)]), Vector3(s * 0.4, 0, -1))
	p.pop()
	return nm


# ------------------------------------------------------------------ where they are polished
static func _bench(z: Node3D, k: Cd) -> void:
	z.prop("xanadu_common_table", Vector3(14.6, 0.0, -17.6), 0.0)
	z.prop("xanadu_common_stool", Vector3(14.2, 0.0, -18.7), 0.4)
	z.prop("xanadu_common_stool", Vector3(15.5, 0.0, -18.6), -0.3)
	z.prop("xanadu_common_chest", Vector3(16.4, 0.0, -20.2), -PI * 0.5)
	var nm := "helm_loose"
	var p := k.piece(nm, 40.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, -1.35), Vector3(0, 0.142, 0)))
	helmet(p, 9)
	p.pop()
	k.put(nm, Transform3D(Basis(Vector3.UP, 0.7), Vector3(14.35, 0.80, -17.55)))
	for q: Array in [[14.95, -17.42, 0.075, "ad.cm"], [15.16, -17.50, 0.055, "ad.br"], [15.06, -17.70, 0.05, "ad.br"]]:      # chalk, oil, and more oil
		k.put(Parts.jar(k, float(q[2]) * 2.6, q[3], q[3]), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.80, q[1])))
	for j in 3:      # cloths
		k.push(Transform3D(Basis(Vector3.UP, 0.3 + 0.9 * j), Vector3(13.95 + 0.09 * j, 0.802 + 0.012 * j, -17.75)))
		k.bx("mu.gy" if j % 2 else "mu.cm", -0.13, 0.0, -0.09, 0.13, 0.011, 0.09, 0.004)
		k.pop()
	z.thing({"id": "guard.arms.bench", "p": Vector3(14.4, 0.95, -17.6), "kind": "look", "reach": 2.2})


# ------------------------------------------------------------------ behind the canvas
static func _corner(z: Node3D, k: Cd) -> void:
	var y := 2.72
	k.tube("rope", PackedVector3Array([Vector3(13.7, y, Z0 + 0.02), Vector3(13.7, y - 0.03, -27.0), Vector3(X1 - 0.02, y, -27.0)]), 0.014, 7)
	k.tube("wood", PackedVector3Array([Vector3(13.7, 0, -27.0), Vector3(13.7, y + 0.12, -27.0)]), 0.035, 9, true)
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(13.7, 0, Z0)))
	Parts.cloth(k, "bu.#8d7c5f", 2.95, 2.55, 34, 12, func(u: float, v: float) -> Vector3:
		return Vector3(0.03 + 2.95 * u, y - 0.03 * sin(u * PI) - v * 2.55, 0.055 * sin(u * 31.0) * (0.5 + 0.7 * v)), true, true)
	k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(13.7, 0, -27.0)))
	Parts.cloth(k, "bu.#95846a", 1.75, 2.55, 22, 12, func(u: float, v: float) -> Vector3:
		return Vector3(0.05 + 1.62 * u + 0.05 * v * u, y - 0.03 * sin(u * PI) - v * 2.55, 0.06 * sin(u * 24.0) * (0.5 + 0.7 * v)), true, true)
	k.pop()
	k.sol_box(13.64, 0.0, Z0, 13.76, 2.5, -27.0)
	k.sol_box(13.7, 0.0, -27.06, 15.35, 2.5, -26.94)
	# twelve muskets in a deal rack
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(X1 - 0.02, 0, -28.45)))
	k.sb("plank", -1.35, 0.0, 0.0, 1.35, 0.10, 0.36, 0.006)
	k.bx("plank", -1.35, 0.98, 0.0, 1.35, 1.08, 0.16, 0.006)
	k.sol_box(-1.35, 0.1, 0.0, 1.35, 1.5, 0.30)
	for i in 12:
		k.put(_musket(k), Transform3D(Basis(Vector3.RIGHT, -0.13) * Basis(Vector3.UP, 0.05 * sin(i * 2.1)), Vector3(-1.21 + 0.22 * i, 0.10, 0.27)))
	k.pop()
	for q: Array in [[14.4, -29.62, 0.95, 0.46, 0.62, 0.0], [14.45, -29.58, 0.80, 0.40, 0.50, 0.46], [15.55, -29.6, 0.86, 0.50, 0.62, 0.0]]:
		k.push(Transform3D(Basis(Vector3.UP, 0.06 * sin(float(q[0]) * 9.0)), Vector3(q[0], q[5], q[1])))
		k.sb("plank", -float(q[2]) * 0.5, 0.0, -float(q[4]) * 0.5, float(q[2]) * 0.5, q[3], float(q[4]) * 0.5, 0.008)
		for s: float in [-1.0, 1.0]:
			k.bx("wood", s * float(q[2]) * 0.36 - 0.04, 0.0, float(q[4]) * 0.5, s * float(q[2]) * 0.36 + 0.04, q[3], float(q[4]) * 0.5 + 0.018, 0.003)
		k.pop()
	# the twelve hired men's own score: one stroke a morning, crossed off by the week
	k.push(Transform3D(Basis.IDENTITY, Vector3(14.5, 1.62, Z0 + 0.012)))
	k.bx("wood", -0.55, -0.32, 0.0, 0.95, 0.38, 0.016, 0.004)
	for i in 84:
		var c := i % 21
		var q := v2(-0.47 + 0.060 * c + 0.035 * (c / 7), 0.24 - 0.155 * (i / 21))
		k.bx("pt.wh", q.x - 0.0045, q.y - 0.045, 0.016, q.x + 0.0045, q.y + 0.045, 0.018, 0.0)
	k.pop()
	z.prop("xanadu_common_stool", Vector3(15.6, 0, -28.4), 0.5)
	k.put(Shed.bucket(k, "wood"), Transform3D(Basis.IDENTITY, Vector3(14.15, 0, -28.6)))
	k.put(Parts.jar(k, 0.34, "ad.#6e4a30", "ad.#6e4a30"), Transform3D(Basis.IDENTITY, Vector3(16.1, 0.0, -29.5)))
	k.bx("mu.#c9c0a8", 15.45, 0.46, -28.52, 15.72, 0.475, -28.28, 0.0)
	k.tube("iron", PackedVector3Array([Vector3(15.0, 2.95, -28.3), Vector3(15.0, 2.45, -28.3)]), 0.004, 5)
	k.tube("wood", PackedVector3Array([Vector3(13.7, 2.95, -28.3), Vector3(X1, 2.95, -28.3)]), 0.03, 8, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(15.0, 2.22, -28.3)))
	for q: Array in [[-0.07, -0.07], [0.07, -0.07], [-0.07, 0.07], [0.07, 0.07]]:
		k.tube("iron", PackedVector3Array([Vector3(q[0], 0.0, q[1]), Vector3(q[0], 0.17, q[1])]), 0.006, 5)
	k.bx("iron", -0.085, -0.02, -0.085, 0.085, 0.0, 0.085, 0.003)
	k.taper("iron", Cd.rect2(-0.085, -0.085, 0.085, 0.085), 0.17, Cd.rect2(-0.02, -0.02, 0.02, 0.02), 0.23, {"bot": true})
	k.lathe("g.flame", PackedVector2Array([v2(0.010, 0.02), v2(0.022, 0.055), v2(0.012, 0.09), v2(0.0, 0.12)]), 8)
	k.pop()
	z.omni(Vector3(15.0, 2.16, -28.3), Color(1.0, 0.74, 0.44), 0.62, 4.6, {"gi": 1.0, "fog": 0.3, "flick": 0.4})
	z.thing({"id": "guard.arms.muskets", "p": Vector3(X1 - 0.2, 1.2, -28.45), "kind": "look", "reach": 2.4})
	z.thing({"id": "guard.arms.crates", "p": Vector3(14.5, 0.8, -29.6), "kind": "open", "reach": 2.2})
	z.thing({"id": "guard.arms.score", "p": Vector3(14.7, 1.65, Z0 + 0.05), "kind": "read", "reach": 2.2})


## a musket standing on its butt, 1.42 m: iron, walnut, grease
static func _musket(k: Cd) -> String:
	var nm := "musket"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 24.0)
	p.tube("iron", PackedVector3Array([Vector3(0, 0.46, 0.012), Vector3(0, 1.42, 0.0)]), [0.016, 0.011], 9, true)
	p.tube("wood", PackedVector3Array([Vector3(0, 0.40, -0.012), Vector3(0, 0.75, -0.012), Vector3(0, 1.16, -0.014)]), [0.022, 0.018, 0.013], 8, true)
	p.tube("wood", PackedVector3Array([Vector3(0, 0.0, -0.055), Vector3(0, 0.12, -0.050), Vector3(0, 0.30, -0.030), Vector3(0, 0.42, -0.012)]), [0.034, 0.033, 0.021, 0.022], 9, true)
	p.bx("iron", -0.004, 0.0, -0.092, 0.004, 0.012, -0.018, 0.0)
	p.bx("iron", 0.014, 0.40, -0.020, 0.024, 0.52, 0.014, 0.003)
	p.tube("iron", PackedVector3Array([Vector3(0.022, 0.43, 0.006), Vector3(0.026, 0.46, 0.040), Vector3(0.024, 0.50, 0.044)]), 0.005, 6, true)
	p.tube("iron", PackedVector3Array([Vector3(0, 0.36, -0.030), Vector3(0, 0.365, -0.070), Vector3(0, 0.44, -0.066), Vector3(0, 0.45, -0.034)]), 0.003, 5)
	p.tube("wood", PackedVector3Array([Vector3(0, 0.62, -0.034), Vector3(0, 1.36, -0.022)]), 0.004, 5)
	for y: float in [0.70, 0.98, 1.15]:
		p.bx("iron", -0.018, y, -0.030, 0.018, y + 0.014, 0.018, 0.0)
	return nm


## a spear blade 0.58 m long from its socket, flat to z, point at +y; blued, with a rib
static func _leafblade(k: Cd) -> String:
	var nm := "leafblade"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var l: Array = [[0.0, 0.022], [0.06, 0.020], [0.12, 0.052], [0.24, 0.060], [0.40, 0.040], [0.58, 0.0]]
	for i in l.size() - 1:
		var a: Array = l[i]
		var b: Array = l[i + 1]
		var t := 0.016
		for s: float in [-1.0, 1.0]:
			if float(b[1]) > 0.0:
				p.quad("gilt" if i == 0 else "blued", Vector3(0, a[0], t), Vector3(s * float(a[1]), a[0], 0), Vector3(s * float(b[1]), b[0], 0), Vector3(0, b[0], t * (0.8 if i > 2 else 1.0)), Vector3(s * 0.35, 0, 1))
			else:
				p.face("blued", PackedVector3Array([Vector3(0, a[0], t * 0.8), Vector3(s * float(a[1]), a[0], 0), Vector3(0, b[0], 0)]), Vector3(s * 0.35, 0, 1))
	return nm
