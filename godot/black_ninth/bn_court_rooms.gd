extends RefCounted
## THE ROOMS ROUND THE LOWER COURT (zone court, bn_z_court.gd; PLAN.md, section 3.1). West, WHAT THEY ARE OWED: eight wardens of the Sultan's Road, a cell each, one
## table, a wall on which every month is scratched that nobody has paid for, and a ninth room with a good bed in it and the bolt on the outside. East, THE MULES:
## eight stalls and a ninth, swept, for nobody; and over them, for the warmth, THE SHELVES, where whoever has no dye in his wool yet lies like bread in a baker's.
## In the zone's axes: ronin x -52..-41.2, mules and shelves x 41.2..52, all z 2..32.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const A := preload("res://black_ninth/bn_arms.gd")
const B := preload("res://black_ninth/bn_beds.gd")
const C := preload("res://black_ninth/bn_court_bits.gd")
const Low := preload("res://black_ninth/bn_court_low.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")

const OIL := Color(1.0, 0.70, 0.42)
const RED := Color(1.0, 0.30, 0.16)
const BAY := 3.3333
const CELLS := [-4, -3, -2, -1, 1, 2, 3, 4]
const PART := -46.35          # the line between the cells and the room they share
const RH := 4.2
const POSTS := [3.05, 6.38, 9.71, 13.05, 18.90, 23.05, 26.38, 29.90]      # its eight columns: in the blind half of a cell's front (cells: bay(j) +- 1.67, their doors +0.55..1.55)
const HUNG := [Vector2(-46.95, 5.95), Vector2(-46.95, 12.6), Vector2(-46.95, 21.4), Vector2(-46.95, 27.4)]      # the wardens' four lanterns (x, z)
const MONTHS := [131, 131, 131, 118, 104, 97, 60, 31]
const WALL := [12.6, 21.6]    # where they are written
const TABLE := Vector2(-49.7, 17.0)
const STALL := 3.3
const HOME := [1, 1, 0, 1, 1, 1, 0, 1]      # who of the eight is in this evening
const LOFT := 4.0
const GUT := [44.86, 45.11]                 # the gutter behind the stalls: from x to x
const WELL := [50.70, 8.0, 12.9]            # the hole the stair comes up through: its x, from z to z
const PLACE := 0.72


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return C.rect(x0, z0, x1, z1)


static func bay(j: int) -> float:      # the middle of a cell
	return 17.0 - BAY * j


static func materials(m: RefCounted) -> void:
	B.materials(m)
	if (m.get("added") as Dictionary).has("felt.two"):
		BnMats.again(m, "felt.two")
	else:
		BnMats.variant(m, "n.felt", "felt.two", {"both": true})
	BnMats.page(m, "ctwage", V(0.24, 0.30), 9, 51.0)
	BnMats.page(m, "ctbill", V(0.20, 0.28), 6, 57.0)
	BnMats.page(m, "ctanswer", V(0.30, 0.22), 2, 61.0)
	BnMats.sign(m, "nainth", V(0.40, 0.20), "stone")
	BnMats.sign(m, "nainth", V(0.62, 0.24), "wood")


static func build(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	_owed(z, k, m)
	_mules(z, k, m)
	_loft(z, k, m)


# ------------------------------------------------------------------ a coat on its peg
## a coat hung up by its collar (part): the peg at the origin, 1.36 long, it looks to +z. up: its stuff; low: what it was let down into, to the breast; v: its folds;
## o: sleeves (true), cut (true: where a badge was there is a hole), long
static func coat(k: Kit, up: String, low: String, v := 0, o := {}) -> String:
	var nm := "ct_coat%d_%s_%s_%d" % [v, up.replace(".", ""), low.replace(".", ""), int(o.get("cut", false))]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var L: float = o.get("long", 1.36)
	var at := func(a: float, t: float) -> Vector3:
		var hw := lerpf(0.055, 0.235, smoothstep(0.0, 0.11, t)) + 0.075 * smoothstep(0.15, 1.0, t)
		var hd := lerpf(0.045, 0.075, smoothstep(0.0, 0.10, t)) + 0.050 * smoothstep(0.2, 1.0, t)
		var s := sin(a)
		var c := cos(a)
		var droop := 0.115 * pow(absf(s), 2.2) * (1.0 - smoothstep(0.10, 0.60, t)) * smoothstep(0.0, 0.08, t)
		var f := (0.022 * sin(7.0 * a + v * 1.9 + 1.1 * sin(3.0 * t)) + 0.011 * sin(17.0 * a + v)) * pow(t, 0.6)
		return W(s * hw + 0.02 * sin(3.0 * t + v) * t, 0.02 - t * L - droop, hd * 0.75 + c * (hd + f))
	var edge := func(a: float) -> float:
		return 0.50 + 0.022 * sin(2.0 * a + v) + 0.010 * sin(9.0 * a)
	for q: Array in ([[up, 0.0, 1.0]] if up == low else [[up, 0.0, -1.0], [low, -1.0, 1.0]]):
		var rows: Array = []
		var m := 16 if up == low else 9
		for r in m + 1:
			var row := PackedVector3Array()
			for c in 45:
				var a := TAU * c / 44.0
				var e: float = edge.call(a)
				var u := float(r) / m
				if float(q[1]) == 0.0:
					u = pow(u, 1.6)
				row.append(at.call(a, lerpf(e if float(q[1]) < 0.0 else float(q[1]), e if float(q[2]) < 0.0 else float(q[2]), u)))
			rows.append(row)
		p.sheet(q[0], rows, true, -1.0)
	if o.get("sleeves", true):
		for s: float in [-1.0, 1.0]:
			var arm := PackedVector3Array()
			for r in 8:
				var t := r / 7.0
				arm.append(W(s * (0.215 + 0.085 * sqrt(t)) + 0.008 * sin(t * 9.0 + v), -0.17 - 0.70 * t, 0.075 + 0.045 * t + 0.012 * sin(t * 7.0 + v + s)))
			p.tube(up, arm.slice(0, 5), [0.050, 0.066, 0.070, 0.072, 0.074], 9)
			p.tube(low, arm.slice(4, 8), [0.0745, 0.077, 0.080, 0.085], 9, true)
	var lap := PackedVector3Array()
	for r in 8:
		lap.append((at.call(lerpf(-0.25, 0.42, minf(1.0, r / 4.0)), 0.03 + 0.93 * r / 7.0) as Vector3) + W(0, 0, 0.006))
	p.tube(up, lap.slice(0, 5), 0.010, 5)
	p.tube(low, lap.slice(4, 8), 0.010, 5)
	if o.get("cut", false):      # the wardens' badge: they were let keep the coat
		var c: Vector3 = (at.call(-0.42, 0.26) as Vector3) + W(0, 0, 0.004)
		p.lathe_z("n.tar", c, 0.046, 0.006, 11)
		for j in 14:
			var a := TAU * j / 14.0
			p.tube("c.sack", PackedVector3Array([c + W(cos(a) * 0.040, sin(a) * 0.040, 0.006), c + W(cos(a) * 0.054, sin(a) * 0.054, 0.004)]), 0.0022, 3)
	p.tube("n.iron", PackedVector3Array([W(0, 0.0, -0.01), W(0, 0.005, 0.07), W(0, 0.035, 0.09)]), 0.009, 5, true)
	return nm


# ------------------------------------------------------------------ WHAT THEY ARE OWED
static func _owed(z: Node3D, k: Kit, m: RefCounted) -> void:
	k.flat("f.board", rect(-52.0, 2.0, -40.0, 32.0), 0.0)
	k.sol_floor(rect(-52.4, 1.6, -39.9, 32.4), 0.0, 0.6)
	k.wall("n.wash", V(-52.0, 2.0), V(-52.0, 32.0), 0.4, 0.0, RH, [], {"at": V(-49, 17)})
	k.wall("n.wash", V(-52.0, 2.0), V(-41.2, 2.0), 0.3, 0.0, RH, [], {"at": V(-49, 17)})
	k.wall("n.wash", V(-52.0, 32.0), V(-41.2, 32.0), 0.3, 0.0, RH, [], {"at": V(-49, 17)})
	k.flat("n.tar", rect(-52.2, 1.8, -41.0, 32.2), RH, false)
	for zl: float in POSTS:      # (a beam over every cell, and its column in the boards between two doors. Where the partitions meet the room it stood before every door by half)
		O.beam(k, V(-52.0, zl), V(-41.2, zl), RH - 0.01, 0.34, 0.26, {"hue": "none", "bay": 2.7})
		k.put(C.post(k, RH - 0.27, 1.9), k.at(W(PART, 0, zl)))
	for n in 8:
		var zl := 5.3333 + BAY * n
		k.sb("n.plank", PART, 0.0, zl - 0.04, -41.2, 2.40, zl + 0.04, 0.006, "b")
		k.bx("n.lac", PART, 2.40, zl - 0.07, -41.2, 2.465, zl + 0.07, 0.006, "")
	for n in 8:
		_cell(z, k, n)
	for q: Vector2 in HUNG:      # (what they see by: over the partition, one to two rooms and to the way between)
		k.put(C.lant(k, 0.62, "p.oil"), k.at(W(q.x, RH, q.y), q.y))
	# what hangs in the way in: eight half cloaks of felt, and the snow off them on the floor
	for n in 8:
		var s := -1.0 if n % 2 == 0 else 1.0
		k.put(coat(k, "n.felt", "n.felt", n % 3, {"sleeves": false, "long": 0.98}), k.at(W(-45.4 + 0.52 * n, 1.92, 17.0 + s * 1.62), 0.0 if s < 0.0 else PI))
	k.bx("n.lac", -45.75, 1.88, 15.375, -41.4, 1.96, 15.40, 0.004, "n")
	k.bx("n.lac", -45.75, 1.88, 18.60, -41.4, 1.96, 18.625, 0.004, "s")
	_wall_of_months(z, k, m)
	_table(z, k)
	_their_corner(z, k)
	_paymaster(z, k, m)


static func _cell(z: Node3D, k: Kit, n: int) -> void:
	var j: int = CELLS[n]
	var c := bay(j)
	var h := func(s: int) -> float: return C.h1(n + 3, s)
	# its back, with a curtain for a door
	for q: Array in [[c - 1.63, c + 0.595], [c + 1.505, c + 1.63]]:      # (its ends behind the posts of the door)
		k.sb("n.plank", PART - 0.05, 0.0, q[0], PART + 0.05, 2.40, q[1], 0.006, "b")
	k.bx("n.plank", PART - 0.05, 2.06, c + 0.58, PART + 0.05, 2.40, c + 1.52, 0.0, "")
	k.bx("n.lac", PART - 0.08, 2.40, c - 1.63, PART + 0.08, 2.465, c + 1.63, 0.006, "")
	k.bx("n.lac", PART - 0.07, 0.0, c + 0.55, PART + 0.07, 2.06, c + 0.60, 0.004, "b")
	k.bx("n.lac", PART - 0.07, 0.0, c + 1.50, PART + 0.07, 2.06, c + 1.55, 0.004, "b")
	B.curtain(k, ["c.stripe", "c.sack", "felt.two", "c.sack", "c.stripe", "felt.two", "c.sack", "c.stripe"][n], V(PART - 0.09, c + 0.58), V(PART - 0.09, c + 1.52), [0.92, 0.16, 0.90, 0.95, 0.18, 0.92, 0.88, 0.94][n], 2.04, {"drawn": [0.30, 0.62, 0.0, 0.45, 0.55, 0.25, 0.0, 0.40][n], "seed": float(n)})
	P.gates(z, "ct_cell%d" % n, Transform3D(Basis(Vector3.UP, PI * 0.5), W(-40.42, 0, c - 0.80)), 1.0, 2.1, {"one": true, "near": 1.25, "full": 1.45, "speed": 1.4, "sound": 0.35, "hue": "none"})
	# a bed on two boards, his coat over it, his harness as if somebody were going to inspect it
	k.sb("n.plank", -46.22, 0.24, c - 1.60, -44.18, 0.30, c - 0.80, 0.006, "")
	for x: float in [-46.1, -44.3]:
		k.bx("n.lac", x - 0.05, 0.0, c - 1.57, x + 0.05, 0.24, c - 0.83, 0.0, "tb")
	k.put(B.pallet(k, [0, 1, 0, 0, 1, 0, 2, 1][n], ["c.wool", "n.felt", "c.stripe", "c.wool", "n.felt", "c.wool", "c.stripe", "c.wool"][n]), k.at(W(-45.20, 0.30, c - 1.20)))
	k.put(coat(k, "c.horn", "c.black", n % 3, {"cut": true}), k.at(W(-43.55, 1.94, c - 1.60)))
	k.put(k.stands(C.warden(k, [0, 1, 0, 2, 0, 1, 0, 2][n])), k.at(W(-44.75, 0, c + 1.28), PI + 0.25 * (float(h.call(5)) - 0.5)))
	k.sol_cyl(W(-44.75, 0, c + 1.28), 0.26, 1.7)
	k.flat(["c.rug", "c.khal", "c.stripe"][n % 3], rect(-44.0, c - 0.55, -42.3, c + 0.45), 0.009)
	# the board under the window, where he writes to them
	k.sb("n.plank", -41.84, 0.70, c - 0.06, -41.22, 0.742, c + 1.56, 0.008, "")
	for q: float in [c + 0.02, c + 1.48]:
		k.bx("n.lac", -41.78, 0.0, q - 0.03, -41.26, 0.70, q + 0.03, 0.0, "tb")
	k.put(C.stool(k), k.at(W(-42.22, 0, c + 0.86), 0.4 * (float(h.call(2)) - 0.5)))
	k.put(B.low(k, "p.oil", 0.30, 0.085), k.at(W(-41.42, 0.742, c + 1.32), 0.3))
	k.panel("leaf.ctwage", W(-41.74, 0.746, c + 0.62), W(-41.70, 0.746, c + 0.86), W(-41.40, 0.746, c + 0.81), W(-41.44, 0.746, c + 0.57), Vector3.UP, V(0, 1))
	k.lathe_at("n.brz", V(-41.50, c + 1.02), PackedVector2Array([V(0.026, 0.742), V(0.030, 0.77), V(0.018, 0.79), V(0.0, 0.782)]), 10)
	k.push(k.at(W(-41.52, 0.742, c + 0.24), -PI * 0.5 + 0.6 * (float(h.call(8)) - 0.5)))
	_his_own(k, n)
	k.pop()


## one thing each that is not the Road's and not the house's
static func _his_own(k: Kit, n: int) -> void:
	match n:
		0:
			R.toy_camel(k)
		1:
			k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5).scaled(Vector3.ONE * 0.55), W(0.02, 0.004, -0.10)))      # (they lie; on a wall they hang)
			R.keys(k)
			k.pop()
		2:      # eight pebbles, a milestone each, and room for one
			for j in 8:
				k.ball(["n.white", "n.slate", "n.ox", "n.bas"][j % 4], W(-0.20 + 0.048 * j, 0.013, 0.02 * sin(j * 2.1)), 0.017 + 0.004 * C.h1(j, 3), 7, 0.75)
		3:      # shoes for somebody of three
			k.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.52), Vector3.ZERO))
			k.put(P.pair(k, 5), Transform3D.IDENTITY)
			k.pop()
		4:
			k.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.26), W(0, 0.33, -0.27)))
			R.camel_bells(k)
			k.pop()
		5:      # a wheel for the hand, of the kind that is turned the other way
			k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis(Vector3.UP, 0.4), W(0.10, 0.05, 0.0)))
			k.lathe("n.mantra", PackedVector2Array([V(0.044, 0.02), V(0.044, 0.11)]), 14)
			k.lathe("n.gilt", PackedVector2Array([V(0.044, 0.11), V(0.050, 0.115), V(0.030, 0.13), V(0.0, 0.15)]), 14)
			k.lathe("n.gilt", PackedVector2Array([V(0.0, 0.0), V(0.050, 0.012), V(0.044, 0.02)]), 14)
			k.tube("n.lac", PackedVector3Array([W(0, 0.0, 0), W(0, -0.17, 0)]), 0.009, 6, true)
			k.pop()
		6:      # a bird of wood that is not finished, and what has come off it
			k.ball("n.pale", W(0, 0.045, 0), 0.042, 10, 0.8)
			k.ball("n.pale", W(0.0, 0.085, 0.040), 0.024, 8)
			k.tube("n.pale", PackedVector3Array([W(0, 0.055, -0.03), W(0, 0.062, -0.11)]), PackedFloat32Array([0.022, 0.008]), 6, true)
			for j in 9:
				k.tube("n.pale", PackedVector3Array([W(0.14 * C.h1(j, 1) - 0.05, 0.004, 0.10 * C.h1(j, 2)), W(0.14 * C.h1(j, 1) - 0.03, 0.010, 0.10 * C.h1(j, 2) + 0.012), W(0.14 * C.h1(j, 1) - 0.02, 0.004, 0.10 * C.h1(j, 2) + 0.02)]), 0.0022, 3)
		7:
			k.put(P.bowl(k, "n.brz", 0.08), Transform3D.IDENTITY)
			k.put(P.coins(k, 0.04, 0.02, "n.brz"), k.at(W(0.15, 0, 0.03)))


## a stroke a month, eight and one across; a line a man; in front of each line his badge, its face to the wall
static func _wall_of_months(z: Node3D, k: Kit, m: RefCounted) -> void:
	k.push(k.at(W(-52.0, 0, 0), PI * 0.5))      # (its own axes: x from the south to the north, so -z)
	var x0 := -float(WALL[1])
	var x1 := -float(WALL[0])
	k.bx("n.ox", x0, 0.42, 0.0, x1, 3.02, 0.018, 0.0, "n")
	for q: Array in [[x0 - 0.08, 0.34, x1 + 0.08, 0.42], [x0 - 0.08, 3.02, x1 + 0.08, 3.10], [x0 - 0.08, 0.42, x0, 3.02], [x1, 0.42, x1 + 0.08, 3.02]]:
		k.bx("n.lac", q[0], q[1], 0.0, q[2], q[3], 0.05, 0.006, "n")
	for v in 3:
		if k.has_part("ct_nine%d" % v):
			continue
		var p := k.part("ct_nine%d" % v, 40.0)
		for j in 8:
			var x := 0.046 * j + 0.010 * (C.h1(j, v + 40) - 0.5)
			var a := 0.07 * (C.h1(j, v + 44) - 0.5)
			var y0 := 0.012 * C.h1(j, v + 48)
			var y1 := 0.205 + 0.018 * C.h1(j, v + 52)
			p.quad("n.lime", W(x - 0.004, y0, 0.002), W(x + 0.005, y0 - 0.004, 0.002), W(x + 0.006 + a * 0.2, y1, 0.002), W(x - 0.006 + a * 0.2, y1 + 0.004, 0.002), Vector3.BACK)
		p.quad("n.lime", W(-0.030, 0.050 + 0.02 * v, 0.003), W(-0.028, 0.040 + 0.02 * v, 0.003), W(0.360, 0.150 - 0.012 * v, 0.003), W(0.362, 0.161 - 0.012 * v, 0.003), Vector3.BACK)
	if not k.has_part("ct_one"):
		var p := k.part("ct_one", 40.0)
		p.quad("n.lime", W(-0.004, 0.0, 0.002), W(0.005, 0.0, 0.002), W(0.007, 0.21, 0.002), W(-0.005, 0.215, 0.002), Vector3.BACK)
	for r in 9:
		var y := 2.70 - 0.272 * r
		k.bx("n.lime", x0 + 0.62, y - 0.024, 0.018, x1 - 0.12, y - 0.019, 0.0195, 0.0, "n")      # (nine lines are ruled)
		k.put(C.peg(k, 0.03) if r == 8 else _badge(k), Transform3D(Basis.IDENTITY, W(x0 + 0.34, y + 0.10, 0.018)))
		if r == 8:
			continue
		var x := x0 + 0.74
		var months: int = MONTHS[r]
		for b in months / 9:
			k.put("ct_nine%d" % ((b * 2 + r) % 3), Transform3D(Basis(Vector3.BACK, 0.03 * (C.h1(b, r + 60) - 0.5)), W(x, y + 0.012 * (C.h1(b, r + 70) - 0.5), 0.018)))
			x += 0.545
		for j in months % 9:
			k.put("ct_one", Transform3D(Basis(Vector3.BACK, 0.08 * (C.h1(j, r + 80) - 0.5)), W(x + 0.046 * j, y, 0.018)))
	# a ledge under it, with a light for each of them; the ninth has not been bought
	k.bx("n.cut", x0 - 0.05, 0.0, 0.0, x1 + 0.05, 0.20, 0.27, 0.015, "nb")
	k.sol_box(x0 - 0.05, 0.0, 0.0, x1 + 0.05, 0.20, 0.27)
	for j in 9:
		var x := lerpf(x0 + 0.6, x1 - 0.6, j / 8.0)
		if j < 8:
			O.light_butter(k, W(x, 0.20, 0.14), 0.0, 1.35)
		else:
			k.put(O.butter(k), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.35), W(x, 0.20, 0.14)))
	k.pop()
	# the standard of the Road, back to front: one sees where its wheel was sewn on, and not the wheel
	k.push(k.at(W(-51.94, 3.62, 24.3), PI * 0.5))
	k.tube("n.lac", PackedVector3Array([W(-0.78, 0, 0.05), W(0.78, 0, 0.05)]), 0.022, 7, true)
	var rows: Array = []
	for r in 13:
		var t := r / 12.0
		var row := PackedVector3Array()
		for c in 21:
			var u := c / 20.0
			row.append(W(-0.70 + 1.40 * u, -2.35 * t - 0.03 * sin(PI * u), 0.055 + 0.022 * sin(u * 19.0 + 0.6 * t) * (0.4 + 0.6 * t)))
		rows.append(row)
	O.cloth(k, "c.sack", rows)
	for j in 40:
		var a := TAU * j / 40.0
		for rr: float in [0.46, 0.10]:
			if rr < 0.2 and j % 4:
				continue
			k.tube("n.tar", PackedVector3Array([W(cos(a) * rr, -1.05 + sin(a) * rr, 0.092), W(cos(a + 0.09) * rr, -1.05 + sin(a + 0.09) * rr, 0.092)]), 0.0045, 3)
		if j % 5 == 0:
			for q in 7:
				var r0 := 0.13 + 0.047 * q
				k.tube("n.tar", PackedVector3Array([W(cos(a + 0.39) * r0, -1.05 + sin(a + 0.39) * r0, 0.092), W(cos(a + 0.39) * (r0 + 0.028), -1.05 + sin(a + 0.39) * (r0 + 0.028), 0.092)]), 0.0045, 3)
	k.pop()


static func _badge(k: Kit) -> String:      # a disc of brass with its pin outward: one sees the back of it
	if not k.has_part("ct_badge"):
		var p := k.part("ct_badge", 30.0)
		p.lathe_z("n.brz", W(0, 0, 0.004), 0.085, 0.010, 22)
		p.tube("n.brz", PackedVector3Array([W(-0.055, 0.02, 0.012), W(0.0, 0.026, 0.020), W(0.055, 0.02, 0.012)]), 0.004, 5)
		p.lathe_z("n.iron", W(0, 0.045, 0.010), 0.010, 0.012, 7)
	return "ct_badge"


static func _table(z: Node3D, k: Kit) -> void:
	var t := TABLE
	k.sb("n.plank", t.x - 0.48, 0.70, t.y - 2.35, t.x + 0.48, 0.762, t.y + 2.35, 0.012, "")
	for q: float in [-2.05, 0.0, 2.05]:
		k.bx("n.lac", t.x - 0.40, 0.0, t.y + q - 0.06, t.x - 0.28, 0.70, t.y + q + 0.06, 0.008, "tb")
		k.bx("n.lac", t.x + 0.28, 0.0, t.y + q - 0.06, t.x + 0.40, 0.70, t.y + q + 0.06, 0.008, "tb")
		k.bx("n.lac", t.x - 0.44, 0.60, t.y + q - 0.05, t.x + 0.44, 0.70, t.y + q + 0.05, 0.0, "tb")
	k.bx("n.lac", t.x - 0.03, 0.22, t.y - 2.05, t.x + 0.03, 0.30, t.y + 2.05, 0.0, "ns")
	for s: float in [-1.0, 1.0]:
		k.bx("n.plank", t.x + s * 0.86 - 0.16, 0.40, t.y - 2.05, t.x + s * 0.86 + 0.16, 0.45, t.y + 2.05, 0.010, "")
		k.sol_box(t.x + s * 0.86 - 0.16, 0.0, t.y - 2.05, t.x + s * 0.86 + 0.16, 0.43, t.y + 2.05)
		for q: float in [-1.7, 1.7]:
			k.bx("n.lac", t.x + s * 0.86 - 0.13, 0.0, t.y + q - 0.05, t.x + s * 0.86 + 0.13, 0.40, t.y + q + 0.05, 0.0, "tb")
		for j in 4:      # eight bowls, not washed
			k.put(P.bowl(k, "n.pale" if (j + int(s)) % 3 else "n.brz", 0.075), k.at(W(t.x + s * 0.30, 0.762, t.y - 1.55 + 1.02 * j)))
			k.tube("n.pale", PackedVector3Array([W(t.x + s * 0.28 + 0.10, 0.768, t.y - 1.50 + 1.02 * j), W(t.x + s * 0.30 + 0.02, 0.826, t.y - 1.56 + 1.02 * j)]), 0.0045, 4, true)
	k.put(B.pot(k, 0.17, "n.iron2", false), k.at(W(t.x - 0.02, 0.762, t.y + 0.52), 0.6))
	k.put(P.bowl(k, "n.brz", 0.13), k.at(W(t.x + 0.05, 0.762, t.y + 1.2)))
	# the head of it: the only chair in the house that has arms, and a bowl turned over so that no dust gets in
	k.push(k.at(W(t.x, 0, t.y - 2.88)))
	k.sb("n.lacr", -0.33, 0.40, -0.30, 0.33, 0.46, 0.28, 0.010, "")
	k.sb("n.lacr", -0.33, 0.0, -0.34, 0.33, 1.32, -0.28, 0.012, "b")
	k.bx("n.giltb", -0.27, 0.62, -0.281, 0.27, 1.24, -0.276, 0.0, "n")
	k.bx("c.crimson", -0.25, 0.64, -0.277, 0.25, 1.22, -0.268, 0.004, "n")
	for s: float in [-1.0, 1.0]:
		k.bx("n.lacr", s * 0.30 - 0.03, 0.0, 0.22, s * 0.30 + 0.03, 0.70, 0.28, 0.006, "b")
		k.bx("n.lacr", s * 0.30 - 0.035, 0.68, -0.30, s * 0.30 + 0.035, 0.72, 0.31, 0.008, "")
	k.push(k.at(W(0, 0.46, -0.01)))
	P.cushion(k, 0.56, 0.09, "c.crimson", "n.gilt")
	k.pop()
	k.pop()
	k.push(Transform3D(Basis(Vector3.RIGHT, PI), W(t.x, 0.762 + 0.075, t.y - 1.98)))
	k.put(P.bowl(k, "n.gilt2", 0.085), Transform3D.IDENTITY)
	k.pop()
	k.panel("leaf.ctbill", W(t.x + 0.32, 0.766, t.y - 2.24), W(t.x + 0.12, 0.766, t.y - 2.26), W(t.x + 0.14, 0.766, t.y - 1.98), W(t.x + 0.34, 0.766, t.y - 1.96), Vector3.UP, V(0, 1))
	var over := P.hanglamp(k, 0.26, 1.42)
	k.shadeless(over)      # (its own bowl would leave the whole table in the dark)
	k.put(over, k.at(W(t.x, 2.40, t.y - 0.1)))
	k.put(O.flame(k, 0.06, 0.15), k.at(W(t.x, 2.43, t.y - 0.1)))


static func _their_corner(z: Node3D, k: Kit) -> void:
	# a stove, and what is kept warm on it
	var s := V(-51.15, 8.2)
	k.lathe_at("n.iron2", s, PackedVector2Array([V(0.30, 0.10), V(0.36, 0.16), V(0.38, 0.45), V(0.36, 0.78), V(0.40, 0.82), V(0.40, 0.82), V(0.40, 0.87), V(0.40, 0.87), V(0.12, 0.90), V(0.0, 0.90)]), 20)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		k.tube("n.iron", PackedVector3Array([W(s.x + cos(a) * 0.30, 0.14, s.y + sin(a) * 0.30), W(s.x + cos(a) * 0.37, 0.0, s.y + sin(a) * 0.37)]), 0.022, 6, true)
	k.tube("n.iron2", PackedVector3Array([W(s.x - 0.22, 0.86, s.y), W(s.x - 0.22, RH, s.y)]), 0.075, 12)
	k.push(k.at(W(s.x, 0.44, s.y), PI * 0.5))      # its door, not quite shut
	for j in 5:
		k.quad("g.ember", W(-0.11, -0.115 + 0.05 * j, 0.383), W(0.11, -0.115 + 0.05 * j, 0.383), W(0.11, -0.095 + 0.05 * j, 0.383), W(-0.11, -0.095 + 0.05 * j, 0.383), Vector3.BACK)
	k.bx("n.iron", -0.15, -0.16, 0.36, 0.15, -0.13, 0.40, 0.004)
	k.bx("n.iron", -0.15, 0.13, 0.36, 0.15, 0.16, 0.40, 0.004)
	k.pop()
	k.lathe_at("n.brz", V(s.x + 0.08, s.y + 0.05), PackedVector2Array([V(0.0, 0.89), V(0.14, 0.90), V(0.165, 0.97), V(0.13, 1.07), V(0.06, 1.10), V(0.05, 1.12), V(0.02, 1.13), V(0.0, 1.15)]), 18)
	k.tube("n.brz", PackedVector3Array([W(s.x + 0.22, 0.97, s.y + 0.05), W(s.x + 0.30, 1.05, s.y + 0.05), W(s.x + 0.33, 1.10, s.y + 0.05)]), PackedFloat32Array([0.022, 0.014, 0.012]), 7)
	k.sol_cyl(W(s.x, 0, s.y), 0.42, 1.0)
	P.steam(z, "OwedKettle", W(s.x + 0.33, 1.12, s.y + 0.05), 0.12, 0.55, {"energy": 0.16})
	k.sb("n.plank", -50.2, 0.36, 6.4, -49.85, 0.42, 9.6, 0.010, "")
	for q: float in [6.7, 9.3]:
		k.bx("n.lac", -50.16, 0.0, q - 0.05, -49.89, 0.36, q + 0.05, 0.0, "tb")
	# boots that have been soled so often that nothing of them is left that was issued
	for j in 8:
		k.put(P.pair(k, [0, 6, 0, 9, 0, 6, 9, 0][j]), k.at(W(-51.72, 0.0, 3.0 + 0.42 * j), PI * 0.5 + 0.12 * (C.h1(j, 9) - 0.5)))
	k.put(P.rope(k, 0.24), k.at(W(-51.98, 1.7, 4.0), PI * 0.5))
	k.put(P.rope(k, 0.20), k.at(W(-51.98, 1.6, 4.7), PI * 0.5))
	k.push(k.at(W(-49.1, 0, 2.0)))
	A.rack(k, 2.5, [A.spear(k), A.sabre(k, false, "crimson"), A.spear(k), A.bow(k), A.spear(k), A.mace(k), A.sabre(k, false, "crimson"), A.quiver(k)], {"n": 9, "solid": true})
	k.pop()
	# the ninth milestone. They were told to stand by it until they were relieved
	k.push(k.at(W(-47.35, 0, 23.67), -PI * 0.5 + 0.10))
	k.taper("n.cut", Kit.cruci(0.27, 0.17, 1, 0.04), 0.0, Kit.cruci(0.22, 0.13, 1, 0.035), 1.02, {})
	k.taper("n.cut", Kit.cruci(0.22, 0.13, 1, 0.035), 1.02, Kit.cruci(0.08, 0.05, 1, 0.012), 1.13, {"top": true})
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.04), W(0, 0.66, 0.152)))
	k.panel("sign.nainth.stone.40.20", W(-0.17, -0.09, 0), W(0.17, -0.09, 0), W(0.17, 0.09, 0), W(-0.17, 0.09, 0), Vector3.BACK, V(0, 1))
	k.pop()
	k.sol_box(-0.27, 0, -0.17, 0.27, 1.1, 0.17)
	k.pop()
	k.put(P.sack(k, 3), k.at(W(-51.5, 0, 25.5)))
	k.put(P.sack(k, 3), k.at(W(-51.55, 0, 27.6), 1.0))
	for zz: float in [25.5, 27.6]:
		k.sol_cyl(W(-51.52, 0, zz), 0.30, 0.62)


## the ninth room: a good bed, made, and the bolt on the outside
static func _paymaster(z: Node3D, k: Kit, m: RefCounted) -> void:
	var host: Node = z.get("host")
	var zl := 28.6667
	k.wall("n.wash", V(-52.0, zl - 0.09), V(PART - 0.1, zl - 0.09), 0.18, 0.0, RH, [{"s": 2.75, "w": 1.1, "h": 2.1, "nosill": true}, {"s": 4.25, "w": 0.34, "h": 0.24, "y": 1.52}], {"at": V(-49, 20), "revkey": "n.lac", "back": true, "backkey": "n.wash"})
	k.sb("n.plank", PART - 0.05, 2.40, zl + 0.09, PART + 0.05, RH, 32.0, 0.0, "tb")
	k.sb("n.plank", PART - 0.06, 0.0, zl + 0.09, PART - 0.04, 2.40, 32.0, 0.0, "tb")      # (behind the curtain of the cell next to it: boards)
	k.push(k.at(W(-49.25, 0, zl - 0.09), PI))
	O.frame(k, 1.1, 2.1, {"hue": "crimson", "out": 0.24, "hood": false})
	k.pop()
	for j in 3:
		k.tube("n.iron", PackedVector3Array([W(-47.835 + 0.085 * j, 1.52, zl - 0.02), W(-47.835 + 0.085 * j, 1.76, zl - 0.02)]), 0.009, 5)
	var st := {"open": false}
	P.gates(z, "ct_ninth", Transform3D(Basis(Vector3.UP, PI), W(-49.25, 0, zl)), 1.1, 2.1, {"one": true, "near": 1.9, "full": 1.4, "speed": 0.8, "when": func() -> bool: return st["open"]})
	# the bolt, as thick as a wrist
	var q := Kit.new()
	q.tube("n.iron2", PackedVector3Array([W(-0.46, 0, 0), W(0.46, 0, 0)]), 0.026, 9, true)
	q.tube("n.iron2", PackedVector3Array([W(-0.30, 0, 0), W(-0.30, -0.10, 0.03)]), 0.013, 6, true)
	q.ball("n.iron2", W(-0.30, -0.11, 0.033), 0.022, 7)
	var bolt: Node3D = z.call("mover", "ct_bolt", q, Transform3D(Basis(Vector3.UP, PI), W(-49.75, 1.16, zl - 0.205)))
	for x: float in [-49.60, -49.92, -50.24]:
		k.bx("n.iron", x - 0.035, 1.10, zl - 0.245, x + 0.035, 1.125, zl - 0.09, 0.003)
		k.bx("n.iron", x - 0.035, 1.195, zl - 0.245, x + 0.035, 1.22, zl - 0.09, 0.003)
		k.bx("n.iron", x - 0.035, 1.10, zl - 0.255, x + 0.035, 1.22, zl - 0.235, 0.003)
	z.call("use", W(-49.75, 1.16, zl - 0.22), "Draw the bolt", func(_c: Dictionary) -> bool:
		st["open"] = not bool(st["open"])
		host.call("sound", "latch", z.transform * bolt.position, 0.9)
		var tw := z.create_tween()
		tw.tween_property(bolt, "position:x", -50.20 if st["open"] else -49.75, 0.45).set_trans(Tween.TRANS_QUAD)
		if st["open"] and not bool(host.call("has", "seen.paymaster")):
			host.call("set_flag", "seen.paymaster")
			host.call("toast", "The ninth room", "It has been oiled this morning. It has been oiled every morning.", 4.5)
		return true, {"kind": "use", "reach": 1.9, "name": "A bolt", "sub": "On this side of the door", "round": [0.55, 0.16, 0.16]})
	# within: linen, a pen, a book with eight names in it and a space after each
	k.flat("c.rug", rect(-51.3, 29.3, -47.4, 31.3), 0.010)
	k.push(k.at(W(-51.05, 0, 30.55), PI * 0.5))
	k.sb("n.lacr", -1.05, 0.0, -0.52, 1.05, 0.40, 0.52, 0.02, "b")
	k.bx("n.giltb", -1.052, 0.30, -0.522, 1.052, 0.325, 0.522, 0.0, "tb")
	k.sb("n.lacr", 1.05, 0.0, -0.52, 1.13, 1.02, 0.52, 0.02, "b")
	k.bx("c.silk", -1.02, 0.40, -0.49, 1.03, 0.52, 0.49, 0.045, "b")
	k.bx("c.crimson", -1.03, 0.47, -0.50, 0.50, 0.545, 0.50, 0.035, "b")
	k.bx("c.saf", 0.42, 0.50, -0.505, 0.62, 0.552, 0.505, 0.020, "b")
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), W(-51.05, 0.52, 29.76)))
	P.cushion(k, 0.52, 0.11, "c.silk", "n.gilt")
	k.pop()
	k.sb("n.lacr", -47.35, 0.70, 29.9, -46.50, 0.745, 31.5, 0.010, "")
	for q2: Array in [[-47.28, 29.97], [-47.28, 31.43], [-46.58, 29.97], [-46.58, 31.43]]:
		k.bx("n.lacr", float(q2[0]) - 0.03, 0.0, float(q2[1]) - 0.03, float(q2[0]) + 0.03, 0.70, float(q2[1]) + 0.03, 0.004, "tb")
	k.put(C.stool(k), k.at(W(-47.75, 0, 30.7), PI * 0.5))
	k.put(B.low(k, "p.oil", 0.36, 0.10), k.at(W(-46.78, 0.745, 31.2)))
	k.push(k.at(W(-47.0, 0.745, 30.65), -PI * 0.5))
	R.open_book(k, 0.52, 0.36, "leaf.ctbill", "leaf.ctanswer", "c.crimson", 0.03)
	k.pop()
	k.lathe_at("n.gilt2", V(-46.80, 30.25), PackedVector2Array([V(0.034, 0.745), V(0.038, 0.78), V(0.022, 0.80), V(0.0, 0.792)]), 12)
	k.put(P.bowl(k, "n.gilt2", 0.10), k.at(W(-46.85, 0.745, 30.05)))


# ------------------------------------------------------------------ THE MULES
static func _mules(z: Node3D, k: Kit, m: RefCounted) -> void:
	var h := 3.4
	# (the yard goes on under the roof: rough flags, and straw trodden into them. Polished ones made a ballroom of it)
	k.flat("yd.mul", rect(40.0, 2.0, GUT[0], 32.0), 0.0)
	k.flat("yd.mul", rect(GUT[1], 2.0, 52.0, 32.0), 0.0)
	_gutter(k)
	k.sol_floor(rect(39.9, 1.6, 52.4, 32.4), 0.0, 0.6)
	k.wall("n.wash", V(52.0, 2.0), V(52.0, 32.0), 0.4, 0.0, LOFT + 2.9, [], {"at": V(48, 17)})
	k.wall("n.wash", V(41.2, 2.0), V(52.0, 2.0), 0.3, 0.0, LOFT + 2.9, [], {"at": V(48, 17)})
	k.wall("n.wash", V(41.2, 32.0), V(52.0, 32.0), 0.3, 0.0, LOFT + 2.9, [], {"at": V(48, 17)})
	# the floor of those above: boards on joists on two beams on posts, and a hole in it
	var w := WELL
	for r: PackedVector2Array in [rect(41.0, 1.8, w[0], 32.2), rect(w[0], 1.8, 52.2, w[1]), rect(w[0], w[2], 52.2, 32.2)]:
		k.flat("n.tar", r, h, false)
		k.flat("f.board", r, LOFT)
		k.sol_floor(r, LOFT, 0.55)
	if not k.has_part("blindloft"):
		var bl := k.part("blindloft", 0.0)
		for r: Array in [[40.6, 1.4, w[0] - 0.02, 32.6], [w[0] - 0.02, 1.4, 52.6, w[1] - 0.02], [w[0] - 0.02, w[2] + 0.02, 52.6, 32.6]]:
			bl.bx("n.tar", r[0], h + 0.2, r[1], r[2], LOFT - 0.2, r[3], 0.0, "")
	k.stands("blindloft")
	k.put("blindloft", Transform3D.IDENTITY)
	k.quad("n.beam", W(w[0], h, w[1]), W(w[0], h, w[2]), W(w[0], LOFT, w[2]), W(w[0], LOFT, w[1]), Vector3.RIGHT)
	k.quad("n.beam", W(w[0], h, w[1]), W(52.0, h, w[1]), W(52.0, LOFT, w[1]), W(w[0], LOFT, w[1]), Vector3.BACK)
	k.quad("n.beam", W(w[0], h, w[2]), W(52.0, h, w[2]), W(52.0, LOFT, w[2]), W(w[0], LOFT, w[2]), Vector3.FORWARD)
	for n in 18:
		var zz := 2.85 + 1.65 * n
		if zz > 31.5:
			break
		var hole: bool = zz > float(w[1]) - 0.1 and zz < float(w[2]) + 0.1
		k.bx("n.beam", 41.2, h - 0.20, zz - 0.07, w[0] if hole else 52.0, h, zz + 0.07, 0.008, "tew" if not hole else "tw")
	for x: float in [44.62, 48.65]:
		k.bx("n.beam", x - 0.11, h - 0.46, 2.0, x + 0.11, h - 0.20, 32.0, 0.012, "ns")
	# eight stalls with their heads to the court, where the slots are: one sees them breathe from outside
	var lines: Array = []
	for j in 4:
		lines.append(17.0 - STALL * (j + 0.5))
		lines.append(17.0 + STALL * (j + 0.5))
	for zl: float in lines:
		_post(k, W(44.62, 0, zl), h - 0.46)
		_bail(k, 41.25, 44.5, zl)
	for zl: float in [2.15, 31.85]:
		_post(k, W(44.62, 0, zl), h - 0.46)
	for n in 8:
		_stall(z, k, n)
	# THE NINTH: across the way, where one looks when one comes in
	for zl: float in [15.35, 18.65]:
		_post(k, W(48.65, 0, zl), h - 0.46)
		_bail(k, 48.75, 51.95, zl)
	for zl: float in [2.15, 7.2, 23.6, 28.4]:
		_post(k, W(48.65, 0, zl), h - 0.46)
	k.flat("f.nflag", rect(48.85, 15.42, 52.0, 18.58), 0.012)
	k.bx("n.lac", 51.45, 0.0, 15.6, 52.0, 0.62, 18.4, 0.012, "eb")
	k.bx("n.giltb", 51.44, 0.60, 15.6, 52.0, 0.635, 18.4, 0.0, "eb")
	k.sol_box(51.45, 0.0, 15.6, 52.0, 0.62, 18.4)
	C.heap(k, "ct.straw", W(50.6, 0.012, 17.0), 0.85, 1.25, 0.07, 12)
	k.push(k.at(W(51.98, 0, 17.0), -PI * 0.5))
	k.panel("sign.nainth.wood.62.24", W(-0.31, 2.02, 0.03), W(0.31, 2.02, 0.03), W(0.31, 2.26, 0.03), W(-0.31, 2.26, 0.03), Vector3.BACK, V(0, 1))
	k.bx("n.lac", -0.36, 1.98, 0.0, 0.36, 2.30, 0.026, 0.004, "n")
	k.put(C.peg(k), k.at(W(0.0, 1.66, 0.0)))
	k.put(C.bridle(k, 1), k.at(W(0.0, 1.66, 0.0)))
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", s * 0.95 - 0.12, 1.24, 0.0, s * 0.95 + 0.12, 1.28, 0.17, 0.004, "n")
		O.light_butter(k, W(s * 0.95, 1.28, 0.10), 0.0, 1.5)
	k.pop()
	k.put(R.saddle(k, 1), k.at(W(49.9, 1.02, 15.40), PI * 0.5))
	_tack(z, k)
	k.stair("n.plank", 51.35, 0.0, 14.0, 1.1, LOFT / 24.0, 0.25, 24, {"open": true})
	for x: float in [50.78, 51.92]:
		k.taper("n.lac", PackedVector2Array([V(x - 0.03, 13.7), V(x + 0.03, 13.7), V(x + 0.03, 14.1), V(x - 0.03, 14.1)]), -0.02, PackedVector2Array([V(x - 0.03, 7.90), V(x + 0.03, 7.90), V(x + 0.03, 8.30), V(x - 0.03, 8.30)]), LOFT, {"top": true})
	_rail_up(k)
	# what they have left behind them, steaming
	C.heap(k, "hl.muck", W(47.2, 0.0, 30.6), 1.1, 0.95, 0.42, 21)
	k.sol_cyl(W(47.2, 0.0, 30.6), 0.72, 0.36)
	P.steam(z, "Heap", W(47.2, 0.36, 30.6), 0.7, 0.9, {"energy": 0.10})
	for j in 26:
		C.heap(k, "ct.straw", W(45.1 + 3.2 * C.h1(j, 21), 0.0, 2.6 + 28.6 * C.h1(j, 22)), 0.25 + 0.35 * C.h1(j, 23), 0.2 + 0.3 * C.h1(j, 24), 0.018, 30 + j)


## behind eight tails: a hand and a half wide, two in a hundred down from either end to a grating in the middle, and three slabs over it where one comes in
static func _gutter(k: Kit) -> void:
	var x0: float = GUT[0]
	var x1: float = GUT[1]
	for q: Array in [[2.0, 15.32], [32.0, 18.68]]:
		var a := float(q[0])
		var b := float(q[1])
		var ya := -0.045
		var yb := ya - 0.02 * absf(b - a)
		var s := 1.0 if b > a else -1.0
		if s > 0.0:
			k.quad("n.bas.b", W(x0, yb, b), W(x1, yb, b), W(x1, ya, a), W(x0, ya, a), Vector3.UP)
			k.quad("ct.pool", W(x0 + 0.07, yb + 0.005, b), W(x1 - 0.06, yb + 0.005, b), W(x1 - 0.10, ya + 0.004, a + 2.6), W(x0 + 0.11, ya - 0.048, a + 2.6), Vector3.UP)
		else:
			k.quad("n.bas.b", W(x0, ya, a), W(x1, ya, a), W(x1, yb, b), W(x0, yb, b), Vector3.UP)
			k.quad("ct.pool", W(x0 + 0.11, ya - 0.048, a - 2.6), W(x1 - 0.10, ya - 0.048, a - 2.6), W(x1 - 0.06, yb + 0.005, b), W(x0 + 0.07, yb + 0.005, b), Vector3.UP)
		k.face("n.bas", PackedVector3Array([W(x0, ya, a), W(x0, yb, b), W(x0, 0.0, b), W(x0, 0.0, a)]), Vector3.RIGHT)
		k.face("n.bas", PackedVector3Array([W(x1, ya, a), W(x1, yb, b), W(x1, 0.0, b), W(x1, 0.0, a)]), Vector3.LEFT)
		k.quad("n.tar", W(x0, -0.40, b), W(x1, -0.40, b), W(x1, 0.0, b), W(x0, 0.0, b), Vector3(0, 0, -s))
		for j in 5:      # the grating
			k.bx("n.iron", x0, -0.030, b - s * (0.045 + 0.075 * j) - 0.011, x1, -0.012, b - s * (0.045 + 0.075 * j) + 0.011, 0.0, "ewb")
	for j in 3:
		k.bx("n.flag", x0 - 0.10, -0.06, 15.30 + 1.13 * j + 0.006, x1 + 0.10, 0.010, 15.30 + 1.13 * (j + 1) - 0.006, 0.012, "b")


## a rack for hay over the manger, under the slot it falls out of (part: its back on z 0, its middle x 0, its lower rail y 0): slats a mule can get a lip between. How
## full it is: 2, 1, 0
static func _hayrack(k: Kit, full: int) -> String:
	var nm := "ct_hayrack%d" % full
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 48.0)
	p.bx("n.beam", -1.24, -0.045, 0.0, 1.24, 0.030, 0.085, 0.010, "n")
	p.bx("n.beam", -1.24, 0.640, 0.50, 1.24, 0.705, 0.575, 0.010, "")
	for s: float in [-1.0, 1.0]:
		p.bx("n.beam", s * 1.20 - 0.032, 0.625, 0.0, s * 1.20 + 0.032, 0.690, 0.52, 0.006, "n")
	for j in 15:
		var x := -1.12 + 0.16 * j
		p.tube("n.plank", PackedVector3Array([W(x, 0.0, 0.055), W(x + 0.012 * sin(j * 2.3), 0.665, 0.535)]), 0.0155, 6)
	if full > 0:      # hay: it bulges out between the slats, and stands up over the rail where it was thrown last
		var rows: Array = []
		for r in 9:
			var row := PackedVector3Array()
			for c in 26:
				var x := lerpf(-1.16, 1.16, c / 25.0)
				var top := (0.30 + 0.12 * sin(x * 3.1 + 1.0) + 0.06 * sin(x * 7.7)) if full == 1 else (0.66 + 0.10 * sin(x * 2.6 + 0.6) + 0.05 * sin(x * 8.3))
				var n := 0.022 * sin(x * 23.0 + r * 2.1) + 0.016 * sin(x * 41.0 + r * 5.3)
				var u := r / 8.0
				if r < 5:      # (up the wall side of it is the top; down its front the slats)
					var y := lerpf(top + 0.03, 0.02, float(r) / 4.0)
					row.append(W(x, y + n * 0.6, minf(0.075 + y * 0.72, 0.60) + 0.030 + n))
				else:
					row.append(W(x, lerpf(top + 0.05, top + 0.12, (r - 4) / 4.0) + n * 1.4, lerpf(minf(0.10 + top * 0.72, 0.60), 0.0, (r - 4) / 4.0)))
			rows.append(row)
		var down := rows.slice(0, 5)
		var over: Array = [rows[8], rows[7], rows[6], rows[5], rows[0]]
		p.sheet("ct.straw", down, false, -1.0)
		p.sheet("ct.straw", over, false, -1.0)
		for j in 34:      # what has not quite made up its mind to fall
			var x := 2.2 * (C.h1(j, 401 + full) - 0.5)
			var y := (0.10 + 0.50 * C.h1(j, 402)) * (1.0 if full == 2 else 0.45)
			var q := W(x, y, 0.105 + y * 0.72)
			p.tube("ct.straw", PackedVector3Array([q, q + W(0.09 * (C.h1(j, 403) - 0.5), 0.015, 0.05), q + W(0.16 * (C.h1(j, 404) - 0.5), -0.07 - 0.10 * C.h1(j, 405), 0.075)]), 0.0032, 3)
	return nm


static func _rail_up(k: Kit) -> void:
	for zz: float in [13.1, 11.8, 10.6]:
		var y := LOFT * (14.0 - zz) / 6.0
		k.tube("n.lac", PackedVector3Array([W(50.78, y, zz), W(50.78, y + 0.98, zz)]), 0.030, 7)
	k.tube("n.lac", PackedVector3Array([W(50.78, 1.15, 13.98), W(50.78, 0.60 + 0.98, 13.1), W(50.78, 2.267 + 0.98, 10.6)]), 0.028, 7, true)
	k.tube("n.lac", PackedVector3Array([W(50.78, 0.0, 13.98), W(50.78, 1.15, 13.98)]), 0.045, 8, true)
	var pts := PackedVector3Array()
	for x: float in [50.74, 50.82]:
		pts.append_array(PackedVector3Array([W(x, 0.0, 14.0), W(x, 1.15, 14.0), W(x, LOFT, 8.0), W(x, LOFT + 1.05, 8.0)]))
	k.sol_hull(pts)


static func _post(k: Kit, p: Vector3, h: float) -> void:
	k.push(k.at(p))
	k.bx("n.bas", -0.17, 0.0, -0.17, 0.17, 0.22, 0.17, 0.02, "b")
	k.taper("n.beam", Kit.cruci(0.115, 0.115, 1, 0.025), 0.22, Kit.cruci(0.10, 0.10, 1, 0.022), h - 0.18)
	k.bx("n.beam", -0.13, h - 0.18, -0.42, 0.13, h, 0.42, 0.02, "t")
	k.sol_box(-0.16, 0.0, -0.16, 0.16, h, 0.16)
	k.pop()


static func _bail(k: Kit, x0: float, x1: float, zl: float) -> void:      # what keeps one mule's opinion from the next
	for y: float in [0.30, 0.62, 0.94]:
		k.bx("n.plank", x0, y, zl - 0.030, x1, y + 0.235, zl + 0.030, 0.010, "")
	k.bx("n.beam", x0, 0.0, zl - 0.06, x0 + 0.13, 1.42, zl + 0.06, 0.012, "b")
	k.bx("n.lac", x0, 1.19, zl - 0.050, x1, 1.26, zl + 0.050, 0.010, "")
	k.sol_box(x0, 0.0, zl - 0.06, x1, 1.26, zl + 0.06)


static func _stall(z: Node3D, k: Kit, n: int) -> void:
	var j := n - 4 if n < 4 else n - 3
	var c := 17.0 + STALL * j
	# the manger under its slot, hay in it; a ring; straw, trodden where somebody has been standing
	k.bx("n.plank", 41.2, 0.47, c - 1.42, 41.80, 0.87, c + 1.42, 0.014, "wt")
	k.bx("n.beam", 41.76, 0.83, c - 1.44, 41.86, 0.91, c + 1.44, 0.012, "")
	for s: float in [-1.3, 1.3]:
		k.bx("n.beam", 41.2, 0.0, c + s - 0.05, 41.72, 0.47, c + s + 0.05, 0.0, "wtb")
	k.sol_box(41.2, 0.0, c - 1.45, 41.86, 0.91, c + 1.45)
	k.flat("n.tar", rect(41.2, c - 1.42, 41.80, c + 1.42), 0.812)      # (under the hay)
	C.heap(k, "ct.straw", W(41.50, 0.82, c), 0.27, 1.30, 0.10 if HOME[n] else 0.04, 40 + n)
	k.put(_hayrack(k, [2, 1, 0, 2, 1, 2, 0, 1][n]), k.at(W(41.2, 1.46, c), PI * 0.5))
	k.bx("n.tar", 41.201, 2.6, c - 0.26, 41.215, 3.18, c + 0.26, 0.0, "w")
	C.heap(k, "ct.straw", W(43.2, 0.0, c), 1.30, 1.36, 0.075, 50 + n)
	k.put(C.peg(k, 0.08), k.at(W(41.86, 0.72, c + 0.9), PI * 0.5))
	if not HOME[n]:      # (out on the toll: his halter is here)
		k.put(P.rope(k, 0.16, "n.rope"), k.at(W(41.88, 0.72, c + 0.9), PI * 0.5))


static func _tack(z: Node3D, k: Kit) -> void:
	# along the east wall: eight arms for eight pack saddles, and what else a mule carries before it carries anything
	k.push(k.at(W(52.0, 0, 0), -PI * 0.5))      # (x: along the wall, southward positive; z: into the room)
	k.bx("n.lac", 19.6, 1.60, 0.0, 30.0, 1.76, 0.045, 0.006, "n")
	k.bx("n.lac", 19.6, 0.86, 0.0, 30.0, 0.98, 0.045, 0.006, "n")
	for n in 8:
		var x := 20.2 + 1.28 * n
		k.taper("n.beam", PackedVector2Array([V(x - 0.06, 0.0), V(x + 0.06, 0.0), V(x + 0.06, 0.62), V(x - 0.06, 0.62)]), 0.92, PackedVector2Array([V(x - 0.05, 0.0), V(x + 0.05, 0.0), V(x + 0.05, 0.66), V(x - 0.05, 0.66)]), 1.02, {"top": true, "bot": true})
		if HOME[n]:
			k.put(R.saddle(k, n % 3), k.at(W(x, 0.98, 0.36)))
			k.put(C.bridle(k, n % 2), k.at(W(x + 0.55, 1.68, 0.05)))
		k.put(C.peg(k), k.at(W(x + 0.55, 1.68, 0.045)))
	k.sol_box(19.7, 0.86, 0.0, 29.7, 1.48, 0.68)      # (what hangs out into the room there is at one's ribs)
	k.pop()
	# barley, water, the bench on which all of it is mended
	k.put(P.chest(k, 1.5, 0.72, 0.78, "n.plank"), k.at(W(51.55, 0, 3.4), -PI * 0.5))
	k.put(P.chest(k, 1.5, 0.72, 0.78, "n.plank"), k.at(W(51.55, 0, 5.1), -PI * 0.5))
	for q: Array in [[49.6, 2.55, 3, 0.2], [48.9, 2.6, 3, 1.4], [49.3, 3.15, 3, 2.2]]:
		k.put(P.sack(k, q[2]), k.at(W(q[0], 0, q[1]), q[3]))
	k.sol_box(48.6, 0, 2.2, 49.9, 0.6, 3.5)
	k.push(k.at(W(46.6, 0, 2.75)))
	C.trough(k, 2.4)
	k.pop()
	k.put(Low.barrel(k), k.at(W(48.15, 0, 6.6), 0.4))
	for q: Array in [[49.3, 29.6, 0.0, 0.1], [49.35, 30.2, 0.0, -0.1], [49.3, 29.9, 0.36, 0.05], [50.3, 29.7, 0.0, 1.5], [50.3, 30.4, 0.0, 1.6], [50.25, 30.1, 0.36, 1.5], [51.4, 30.0, 0.0, 0.2], [51.35, 30.7, 0.0, 0.0]]:
		k.put(C.hay(k), k.at(W(q[0], q[2], q[1]), q[3]))
	k.sol_box(48.8, 0.0, 29.3, 51.9, 0.7, 31.2)
	# his lantern who sees to them
	k.put(C.lant(k, 0.16, "p.oil"), k.at(W(46.65, 3.2, 17.6)))
	k.tube("n.iron", PackedVector3Array([W(44.74, 2.42, 8.75), W(44.92, 2.52, 8.75), W(45.10, 2.50, 8.75)]), 0.012, 6, true)      # (and one by the first stalls, on an iron arm)
	k.put(C.lant(k, 0.02, "p.oil"), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.62), W(45.09, 2.50, 8.75)))


## the beasts: rigged ones out of the caravans' pack, six at home, each with its own idea of the time
static func beasts(z: Node3D, at: Array) -> Array:
	var made: Array = []
	var sp: Node3D = KratorCaravanSpawner.make()
	sp.name = "CourtBeasts"
	z.add_child(sp)
	for q: Dictionary in at:
		var rig: Dictionary = sp.call("spawn_fauna", q.get("who", "mule"), q.get("tack", []))
		if rig.is_empty():
			break
		var root: Node3D = rig["root"]
		root.name = str(q["name"])
		(q.get("under", z) as Node).add_child(root)
		root.transform = Transform3D(Basis(Vector3.UP, float(q["yaw"])).scaled(Vector3.ONE * float(q.get("s", 1.0))), q["p"])
		root.set_meta("moves", true)
		for g: Node in root.find_children("*", "GeometryInstance3D", true, false):
			_dark(z, g as GeometryInstance3D)
			(g as GeometryInstance3D).layers = z.call("layers")
			(g as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			(g as GeometryInstance3D).visibility_range_end = 70.0
			(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # (a beast that breathes has every lamp near it draw its shadows again, sixty times a second)
		var under := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = V(1.7, 3.1)
		under.name = "Under"
		under.mesh = pm
		under.material_override = (z.get("mats") as Object).call("mat", "ct.under")
		under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		under.layers = z.call("layers")
		under.position = W(0, float(q.get("lift", 0.03)), 0)
		under.visibility_range_end = 40.0
		root.add_child(under)
		var ap: AnimationPlayer = rig["anim_player"]
		if ap != null:
			for clip: String in [str(q.get("clip", "")), str(rig["idle_clip"])]:
				if clip != "" and ap.has_animation(clip):
					ap.play(clip)
					ap.seek(float(q.get("t", 0.0)), true)
					break
		made.append({"root": root, "ap": ap, "p": q["p"], "speed": q.get("speed", 1.0)})
	return made


## no beast of this house is pale: what it wears and what it is, in the house's own light (one stuff made again for every stuff there is)
static func _dark(z: Node3D, g: GeometryInstance3D) -> void:
	if not g is MeshInstance3D or (g as MeshInstance3D).mesh == null:
		return
	var made: Dictionary = z.get_meta("coats", {})
	for i in (g as MeshInstance3D).mesh.get_surface_count():
		var was := (g as MeshInstance3D).get_active_material(i) as BaseMaterial3D
		if was == null:
			continue
		if not made.has(was):
			var m := was.duplicate() as BaseMaterial3D
			m.albedo_color = Color(was.albedo_color.r * 0.46, was.albedo_color.g * 0.415, was.albedo_color.b * 0.40, was.albedo_color.a)
			m.roughness = clampf(m.roughness, 0.60, 0.68)      # (a coat that somebody brushes: it has a line of light along its back)
			m.metallic_specular = 0.4
			made[was] = m
		(g as MeshInstance3D).set_surface_override_material(i, made[was])
	z.set_meta("coats", made)


static func live(z: Node3D, made: Array, within := 22.0) -> void:
	if made.is_empty():
		return
	var host: Node = z.get("host")
	z.call("tick", func(dt: float) -> void:
		var eye: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		for b: Dictionary in made:
			var root: Node3D = b["root"]
			if b["ap"] != null and is_instance_valid(root) and root.is_visible_in_tree() and root.position.distance_to(eye) < within:
				(b["ap"] as AnimationPlayer).advance(dt * float(b["speed"])))


static func six(z: Node3D) -> void:
	var at: Array = []
	for n in 8:
		if HOME[n]:
			var j := n - 4 if n < 4 else n - 3
			at.append({"name": "Mule%d" % n, "lift": 0.075, "p": W(43.25 + 0.15 * C.h1(n, 3), 0.03, 17.0 + STALL * j + 0.35 * (C.h1(n, 4) - 0.5)), "yaw": -PI * 0.5 + 0.22 * (C.h1(n, 5) - 0.5), "t": 3.1 * n, "speed": 0.8 + 0.3 * C.h1(n, 6), "s": 0.95 + 0.08 * C.h1(n, 7),
				"clip": ["m2m/eat", "m2m/idle_stand", "", "m2m/eat", "m2m/idle_stand", "m2m/eat", "", "m2m/idle_stand"][n]})
	live(z, beasts(z, at))


# ------------------------------------------------------------------ THE SHELVES
static func _loft(z: Node3D, k: Kit, m: RefCounted) -> void:
	var top := LOFT + 2.9
	k.flat("n.plank", rect(41.0, 1.8, 52.2, 32.2), top, false)
	for n in 9:
		var zz := 3.65 + 3.3 * n
		k.bx("n.beam", 41.2, top - 0.24, zz - 0.10, 52.0, top, zz + 0.10, 0.012, "tew")
	for zz: float in [6.95, 13.05]:
		k.push(k.at(W(47.0, LOFT, zz)))
		k.taper("n.beam", Kit.cruci(0.10, 0.10, 1, 0.022), 0.0, Kit.cruci(0.09, 0.09, 1, 0.02), 2.68, {})
		k.sol_box(-0.11, 0.0, -0.11, 0.11, 2.68, 0.11)
		k.pop()
	# a rail round the hole
	O.rail(k, V(WELL[0], WELL[1]), V(WELL[0], WELL[2]), LOFT, {"h": 1.0, "bay": 1.65})
	O.rail(k, V(WELL[0], WELL[2]), V(51.98, WELL[2]), LOFT, {"h": 1.0, "bay": 1.3, "no_first": true, "no_last": true})
	_rack(k, 51.92, -1.0, 13.5, 31.5, 0)
	_rack(k, 45.60, 1.0, 13.5, 31.5, 1)
	# at the end of the way between them, where all of them see it before they shut their eyes: a coat that has had its nine
	k.push(k.at(W(48.72, LOFT, 32.0), PI))
	k.bx("n.lac", -0.86, 0.30, 0.0, 0.86, 2.62, 0.03, 0.006, "n")
	k.bx("n.ganch", -0.80, 0.36, 0.03, 0.80, 2.56, 0.036, 0.0, "n")
	k.put(coat(k, "c.black", "c.black", 1), k.at(W(0.0, 2.18, 0.05)))
	k.bx("n.lac", -0.42, 0.42, 0.036, 0.42, 0.46, 0.24, 0.006, "n")
	O.light_butter(k, W(0.0, 0.46, 0.15), 0.0, 1.8)
	k.pop()
	# the west side: windows on the court, hay by the hatch it came in at, a board with whatever they had in their pockets
	k.bx("n.plank", 41.2, LOFT + 0.62, 3.2, 41.62, LOFT + 0.66, 11.4, 0.010, "w")
	for zz: float in [3.6, 6.0, 8.6, 11.0]:
		k.bx("n.beam", 41.2, LOFT, zz - 0.04, 41.56, LOFT + 0.62, zz + 0.04, 0.0, "wtb")
	k.sol_box(41.2, LOFT, 3.2, 41.62, LOFT + 0.66, 11.4)
	for n in 9:
		k.push(k.at(W(41.42, LOFT + 0.66, 3.7 + 0.88 * n), PI * 0.5 + 0.5 * (C.h1(n, 71) - 0.5)))
		if n < 8:
			_from_home(k, n)
		k.pop()
	for r in 3:
		for c in 3 - r:
			for q in 3:
				k.put(C.hay(k), k.at(W(41.85 + 0.62 * c + 0.30 * r, LOFT + 0.36 * r, 24.6 + 1.0 * q + 0.2 * r), 1.5 + 0.12 * (C.h1(r * 9 + c * 3 + q, 5) - 0.5)))
	k.sol_box(41.2, LOFT, 24.0, 43.7, LOFT + 1.0, 27.3)
	k.push(k.at(W(41.2, LOFT + 0.45, 26.4), PI * 0.5))      # (the hatch from within)
	k.bx("n.tar", -0.78, 0.0, 0.0, 0.78, 1.72, 0.05, 0.006, "n")
	k.bx("n.iron2", -0.82, 0.80, 0.05, 0.82, 0.88, 0.09, 0.008, "")
	k.pop()
	# brooms: nine pegs, eight brooms
	k.bx("n.lac", 43.6, LOFT + 1.40, 2.0, 49.0, LOFT + 1.50, 2.05, 0.006, "n")
	for n in 9:
		var x := 43.9 + 0.60 * n
		k.put(C.peg(k), k.at(W(x, LOFT + 1.45, 2.05)))
		if n != 6:
			k.put(P.broom(k), Transform3D(Basis(Vector3.RIGHT, -0.07) * Basis(Vector3.UP, C.h1(n, 81) * 3.0), W(x + 0.08, LOFT + 0.01, 2.24)))
	for q: Array in [[44.6, 4.2, 0.24, 0.30], [45.3, 4.5, 0.22, 0.26], [46.1, 4.1, 0.27, 0.32], [49.9, 3.0, 0.28, 0.34], [50.7, 3.4, 0.24, 0.30], [51.4, 2.7, 0.28, 0.34]]:
		k.put(B.basket(k, q[2], q[3]), k.at(W(q[0], LOFT, q[1]), float(q[0]) * 3.0))
		k.sol_cyl(W(q[0], LOFT, q[1]), float(q[2]) + 0.02, float(q[3]) + 0.04)
	for q: Array in [[49.4, 5.2], [51.5, 6.3]]:
		k.put(Low.barrel(k), k.at(W(q[0], LOFT, q[1]), 0.8))
	# wool that was wet this morning, on a line
	k.tube("n.rope", PackedVector3Array([W(42.0, LOFT + 2.15, 12.9), W(44.4, LOFT + 2.06, 12.9), W(46.9, LOFT + 2.15, 12.9)]), 0.008, 5)
	for n in 5:
		_shawl(k, W(42.65 + 0.92 * n, LOFT + 2.09, 12.9), n)
	for q: Array in [[48.72, 18.6], [48.72, 26.0]]:
		k.put(C.lant(k, 0.10, "p.oil"), k.at(W(q[0], LOFT + 2.66, q[1])))


## a rack three high with its back at x0, open to `dir`; from z0 to z1; twenty-five to a shelf. s: which of the two
static func _rack(k: Kit, x0: float, dir: float, z0: float, z1: float, s: int) -> void:
	var d := 1.92
	var x1 := x0 + dir * d
	var a := minf(x0, x1)
	var b := maxf(x0, x1)
	var tiers := [0.22, 1.02, 1.82]
	for y: float in tiers:
		var yy := LOFT + y
		k.bx("n.plank", a, yy - 0.045, z0, b, yy, z1, 0.004, "")
		k.bx("n.beam", minf(x1, x1 + dir * 0.05), yy - 0.07, z0, maxf(x1, x1 + dir * 0.05), yy + 0.055, z1, 0.008, "")
	var n := 0
	while z0 + PLACE * 5 * n <= z1 + 0.01:
		var zz := z0 + PLACE * 5 * n
		k.bx("n.beam", minf(x1 - dir * 0.02, x1 + dir * 0.09), LOFT, zz - 0.055, maxf(x1 - dir * 0.02, x1 + dir * 0.09), LOFT + 2.66, zz + 0.055, 0.010, "tb")
		k.bx("n.beam", minf(x0, x0 + dir * 0.10), LOFT, zz - 0.05, maxf(x0, x0 + dir * 0.10), LOFT + 2.66, zz + 0.05, 0.0, "tb")
		n += 1
	k.sol_box(a, LOFT, z0, b, LOFT + 2.6, z1)
	for zz: float in [z0, z1]:      # (its two ends are boarded)
		k.bx("n.plank", a + 0.004, LOFT, zz - 0.022, b - 0.004, LOFT + 2.66, zz + 0.022, 0.004, "b")
	if not k.has_part("ct_loaf"):
		var p := k.part("ct_loaf", 0.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(0, 0.075, -0.24)))
		p.lathe("c.sack", PackedVector2Array([V(0.0, 0.0), V(0.062, 0.022), V(0.077, 0.13), V(0.077, 0.35), V(0.062, 0.458), V(0.0, 0.48)]), 10)
		p.pop()
		p = k.part("ct_mine", 26.0)
		p.bx("n.pale", -0.020, -0.105, 0.0, 0.020, 0.0, 0.010, 0.002)
		p.tube("n.ropek", PackedVector3Array([W(0, 0.02, 0.0), W(0, -0.01, 0.008)]), 0.002, 3)
	for t in 3:
		var yy: float = LOFT + float(tiers[t])
		k.bx("n.felt", minf(x1 - dir * 0.07, x0 + dir * 0.06), yy, z0 + 0.06, maxf(x1 - dir * 0.07, x0 + dir * 0.06), yy + 0.035, z1 - 0.06, 0.010, "b")
		for j in 25:
			var zz := z0 + PLACE * (j + 0.5)
			var i := j + 25 * t + 75 * s
			if i == 87:      # (nobody's: bn_court_does.gd lets one lie down there)
				continue
			k.put("ct_loaf", Transform3D(Basis(Vector3.UP, 0.14 * (C.h1(i, 90) - 0.5)), W(x1 - dir * (0.19 + 0.04 * C.h1(i, 91)), yy + 0.030, zz)))
			k.put("ct_mine", k.at(W(x1 + dir * 0.055, yy + 0.03, zz + 0.1 * (C.h1(i, 92) - 0.5)), PI * 0.5 * dir))
		# one blanket to a shelf, eighteen metres of it, woven in one piece so that nobody can pull
		var rows: Array = []
		for r in 7:
			var u := pow(r / 6.0, 1.25)
			var row := PackedVector3Array()
			for c in 101:
				var v := c / 100.0
				var zz := lerpf(z0 + 0.08, z1 - 0.08, v if dir > 0.0 else 1.0 - v)
				var ph := (zz - z0) / PLACE
				var lie := pow(absf(sin(PI * ph)), 1.6)      # (where each of them has lain so long that it shows)
				var y := yy + 0.050 + 0.055 * lie * (0.6 + 0.4 * sin(ph * 2.1 + t + 3.0 * s)) * smoothstep(0.0, 0.2, u) + 0.014 * sin(ph * 9.0 + 5.0 * u + t) + 0.040 * exp(-pow((u - 0.04) / 0.06, 2.0))
				row.append(W(x1 - dir * lerpf(0.36 + 0.05 * sin(ph * 1.7 + t * 2.0 + s), d - 0.10, 1.0 - pow(1.0 - u, 1.3)), y, zz))
			rows.append(row)
		k.sheet(["c.wool", "c.stripe", "c.wool"][(t + s) % 3], rows, false, -1.0)


## what they came with. A thing each, on the board under the windows; the ninth place is wiped
static func _from_home(k: Kit, n: int) -> void:
	match n:
		0:
			k.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.7), Vector3.ZERO))
			k.put(P.pair(k, 10), Transform3D.IDENTITY)
			k.pop()
		1:
			k.put(B.jar(k, 0.09, 0.20, "n.ox", 1), Transform3D.IDENTITY)
		2:
			R.toy_camel(k)
		3:      # a spoon, his mother's
			k.tube("n.pale", PackedVector3Array([W(-0.10, 0.012, 0), W(0.02, 0.016, 0), W(0.10, 0.022, 0.01)]), PackedFloat32Array([0.006, 0.006, 0.008]), 6, true)
			k.ball("n.pale", W(-0.125, 0.012, 0), 0.028, 9, 0.35)
		4:
			k.put(P.bowl(k, "n.pale", 0.07), Transform3D.IDENTITY)
			for j in 5:
				k.ball("c.saf", W(0.022 * cos(j * 1.3), 0.050 + 0.006 * (j % 2), 0.022 * sin(j * 1.3)), 0.014, 6)
		5:      # a whistle and a knife with half a blade
			k.tube("n.bone", PackedVector3Array([W(-0.06, 0.012, 0.03), W(0.06, 0.012, 0.03)]), 0.010, 8, true)
			k.tube("n.lac", PackedVector3Array([W(-0.08, 0.012, -0.03), W(0.0, 0.012, -0.03)]), 0.011, 7, true)
			k.bx("n.blade2", 0.0, 0.006, -0.042, 0.055, 0.010, -0.018, 0.0, "")
		6:
			k.put(P.sack(k, 3, "c.crimson"), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.26), Vector3.ZERO))
		7:      # a letter that came back
			k.bx("parch", -0.07, 0.0, -0.05, 0.07, 0.008, 0.05, 0.001)
			k.lathe("l.crimson", PackedVector2Array([V(0.016, 0.008), V(0.013, 0.013), V(0.0, 0.014)]), 10)


static func _shawl(k: Kit, p: Vector3, n: int) -> void:
	k.push(k.at(p))
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		var L := 0.95 + 0.15 * C.h1(n, 95) if s > 0.0 else 0.62
		for r in 7:
			var t := r / 6.0
			var row := PackedVector3Array()
			for c in 15:
				var u := (c / 14.0 - 0.5) * s
				row.append(W(u * 0.80, 0.012 - L * t, s * (0.012 + 0.05 * t) + 0.020 * sin(u * 22.0 + n) * t))
			rows.append(row)
		O.cloth(k, "dip.0", rows)
	k.pop()


# ------------------------------------------------------------------ the lamps of all of it
static func lamps(z: Node3D) -> void:
	var own := func(l: Light3D) -> void:
		l.set_meta("indoors", true)
	own.call(z.call("omni", W(TABLE.x, 2.50, TABLE.y - 0.1), OIL, 5.4, 13.0, {"att": 1.0, "shadow": true, "cube": true, "size": 0.06, "spec": 0.3, "fog": 0.35, "far": 48.0}))
	own.call(z.call("omni", W(-51.35, 0.62, 17.0), Color(1.0, 0.62, 0.32), 1.7, 6.0, {"att": 1.0, "spec": 0.15, "fog": 0.1, "far": 40.0}))
	for q: Vector2 in HUNG:
		own.call(z.call("omni", W(q.x, RH - 0.92, q.y), OIL, 4.4, 9.5, {"att": 1.0, "spec": 0.0, "fog": 0.3, "far": 44.0}))      # (no gloss: without a shadow each of them was mirrored, through the wall, in the undersides of the windows over the gallery outside)
	own.call(z.call("omni", W(46.65, 2.55, 17.6), OIL, 5.0, 14.0, {"att": 1.0, "shadow": true, "cube": true, "size": 0.08, "spec": 0.25, "fog": 0.7, "far": 48.0}))
	# (these two throw one shadow each, that of the floor between them, which nobody sees: `blindloft`. Without it the stable's lamp lit the loft and the loft's the stable)
	own.call(z.call("omni", W(45.09, 2.06, 8.75), OIL, 3.4, 10.0, {"att": 1.0, "spec": 0.30, "fog": 0.5, "far": 48.0, "shadow": true, "cube": true, "casts": Kit.STANDS}))
	own.call(z.call("omni", W(48.72, LOFT + 2.05, 22.0), OIL, 4.6, 14.0, {"att": 1.0, "spec": 0.15, "fog": 0.3, "far": 48.0, "shadow": true, "cube": true, "casts": Kit.STANDS}))
	own.call(z.call("omni", W(48.72, LOFT + 0.95, 31.2), Color(1.0, 0.62, 0.32), 2.6, 6.5, {"att": 1.0, "spec": 0.25, "fog": 0.2, "far": 40.0}))
