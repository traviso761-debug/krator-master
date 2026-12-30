extends RefCounted
## THE LOWER COURT (zone court, bn_z_court.gd; PLAN.md, section 3.1): 80 by 34 m between the gate and the wall that holds the upper court up. Four pairs of stone
## lanterns lead to a stair of forty-two steps, and one stands in the middle of the way that nobody lights. To the west the men the Sultan owes, to the east the
## mules, in the wall two gates to what lies under the house. All in the zone's own axes: x east, y from the court's paving up, z south, 0 the wall.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")
const C := preload("res://black_ninth/bn_court_bits.gd")
const Roof := preload("res://black_ninth/bn_roof.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const Crag := preload("res://black_ninth/bn_crag.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")

const RED := Color(1.0, 0.30, 0.16)        # a red lantern's light
const FIRE := Color(1.0, 0.62, 0.32)       # a fire's
const OIL := Color(1.0, 0.70, 0.42)        # an oil lamp's
const PIERS := [5.6, 11.3, 22.7, 28.4, 34.1, 39.4]
const AVENUE := [31.0, 26.5, 22.0, 17.5]
const NINTH := Vector2(0.0, 24.25)
const SCALE := Vector2(25.0, 8.4)          # the steelyard's middle
const KILN := Vector2(-11.6, 13.6)
const HANG := 3.86                         # how high the beam hangs: its pan, 3.62 below its end, is a hand above the stone when nobody stands on it


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return C.rect(x0, z0, x1, z1)


static func build(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	_ground(k)
	_wall(z, k, m)
	_stair(z, k)
	_owed(z, k)
	_beasts(z, k)
	_gate_side(z, k, m)
	_avenue(z, k)
	_strung(k)
	_weighing(z, k)
	_yard(z, k)


static func _ground(k: Kit) -> void:
	k.flat("yd.low", rect(-40.0, -0.36, 40.0, 34.0), 0.0)
	k.flat("yd.low", rect(-2.6, 34.0, 2.6, 46.0), 0.0)
	k.sol_floor(rect(-40.3, -0.4, 40.3, 34.1), 0.0, 0.6)
	k.sol_floor(rect(-2.9, 34.0, 2.9, 46.2), 0.0, 0.6)
	for q: Array in [[-39.7, 34.0, -30.0, 34.0, 0.0, -1.0, 1.9, 0.62, 3], [-40.0, 26.6, -40.0, 34.0, 1.0, 0.0, 1.5, 0.50, 5], [-40.0, 0.0, -29.0, 0.0, 0.0, 1.0, 1.7, 0.60, 7], [-28.0, 0.0, -20.2, 0.0, 0.0, 1.0, 1.0, 0.34, 9],
			[-14.0, 0.0, -5.2, 0.0, 0.0, 1.0, 1.1, 0.40, 11], [5.2, 0.0, 13.9, 0.0, 0.0, 1.0, 0.9, 0.36, 13], [20.4, 0.0, 33.0, 0.0, 0.0, 1.0, 0.8, 0.28, 15], [33.0, 0.0, 40.0, 0.0, 0.0, 1.0, 1.6, 0.52, 17],
			[40.0, 34.0, 40.0, 28.0, -1.0, 0.0, 1.2, 0.42, 19], [31.0, 34.0, 40.0, 34.0, 0.0, -1.0, 1.3, 0.46, 21], [-28.0, 34.0, -21.5, 34.0, 0.0, -1.0, 0.8, 0.26, 23], [21.0, 34.0, 30.0, 34.0, 0.0, -1.0, 0.7, 0.24, 25]]:
		C.bank(k, V(q[0], q[1]), V(q[2], q[3]), V(q[4], q[5]), 0.0, q[6], q[7], q[8])
	# what has been shovelled off the way, on either side of it (and between the tables of the fifth day)
	for q: Array in [[-6.4, 28.8, 1.9, 0.9, 0.42, 2], [-6.9, 21.4, 1.2, 0.62, 0.28, 4], [6.8, 25.4, 1.3, 0.62, 0.32, 6], [7.0, 21.4, 1.15, 0.60, 0.25, 8], [-27.4, 2.6, 1.7, 0.9, 0.38, 10]]:
		C.heap(k, "n.snow", W(q[0], 0.0, q[1]), q[2], q[3], q[4], q[5])


# ------------------------------------------------------------------ the wall that holds the upper court up
static func _wall(z: Node3D, k: Kit, m: RefCounted) -> void:
	k.wall("n.stone", V(-40.0, 0.0), V(40.0, 0.0), 0.35, 0.0, 7.0, [{"s": 40.0 + C.FORGE, "w": 3.6, "h": 4.2}, {"s": 40.0 + C.STORE, "w": 3.6, "h": 4.2}], {"at": V(0, 10), "revkey": "n.bas.b"})
	for s: float in [-1.0, 1.0]:
		var gate: float = C.STORE if s > 0.0 else C.FORGE
		# a foot of rough basalt, one course proud
		for q: Array in [[4.95, 17.0 - 2.32], [17.0 + 2.32, 40.0]]:
			k.taper("n.bas", rect(minf(s * q[0], s * q[1]), -0.02, maxf(s * q[0], s * q[1]), 0.34), 0.0, rect(minf(s * q[0], s * q[1]), -0.02, maxf(s * q[0], s * q[1]), 0.18), 0.86, {"top": false})
			k.bx("n.bas.b", minf(s * q[0], s * q[1]), 0.86, 0.0, maxf(s * q[0], s * q[1]), 0.97, 0.23, 0.015, "nbew")
		# piers that lean on it, a red lantern on an iron arm out of each
		for j in PIERS.size():
			var x: float = s * PIERS[j]
			k.taper("n.cut", rect(x - 0.74, -0.05, x + 0.74, 0.86), 0.0, rect(x - 0.60, -0.05, x + 0.60, 0.42), 6.24, {"top": false})
			k.bx("n.giltb", x - 0.715, 1.10, 0.0, x + 0.715, 1.135, 0.795, 0.0, "nb")
			k.sol_hull(PackedVector3Array([W(x - 0.74, 0, -0.1), W(x + 0.74, 0, -0.1), W(x - 0.74, 0, 0.86), W(x + 0.74, 0, 0.86), W(x - 0.66, 3.5, -0.1), W(x + 0.66, 3.5, -0.1), W(x - 0.66, 3.5, 0.62), W(x + 0.66, 3.5, 0.62)]))
			k.tube("n.iron", PackedVector3Array([W(x, 3.62, 0.55), W(x, 3.78, 0.90), W(x, 3.74, 1.22)]), 0.018, 5, true)
			k.put(C.lant(k, 0.16), k.at(W(x, 3.74, 1.20), j * 1.3))
			if j < PIERS.size() - 1 and j != 1:      # between two of them a length of black, the Song down it in gilt: four on either side
				O.hanging(k, m, "h.black", 2.1, 3.95, {"p": W(s * (PIERS[j] + PIERS[j + 1]) * 0.5, 5.12, 0.04), "n": 10})
		# the band of small niches, and where the gate is, the iron face that holds its lamp
		for q: Array in [[6.24, 10.66, 1], [11.96, 15.92, 2], [18.08, 22.04, 3], [23.36, 27.76, 4], [29.06, 33.46, 5], [34.76, 38.76, 6]]:
			C.niches(k, minf(s * q[0], s * q[1]), maxf(s * q[0], s * q[1]), 5.32, q[2] + (20 if s > 0.0 else 40), 0.52)
		k.lathe_z("n.giltb", W(gate, 5.80, 0.03), 0.90, 0.05, 40)      # (a black face wants something behind it that is not black)
		k.lathe_z("l.crimson", W(gate, 5.80, 0.05), 0.84, 0.05, 40)
		k.put(Crag.weathered(k, m, Masks.mask(k, m, "sleeper" if s > 0.0 else "creditor", 0.98, {"iron": true, "lod": 3})), k.at(W(gate, 5.80, 0.16)))
		k.tube("n.iron", PackedVector3Array([W(gate, 5.52, 0.30), W(gate, 5.47, 0.62), W(gate, 5.36, 0.66)]), 0.016, 5, true)
		k.put(C.lant(k, 0.10), k.at(W(gate, 5.38, 0.68)))
		k.push(k.at(W(gate, 0, 0)))
		O.frame(k, 3.6, 4.2, {"hue": "crimson", "out": 0.52})
		k.pop()
		for e: float in [-1.0, 1.0]:      # stones against the wheels of carts
			k.taper("n.bas.b", rect(gate + e * 2.12 - 0.20, 0.10, gate + e * 2.12 + 0.20, 0.50), 0.0, rect(gate + e * 2.12 - 0.12, 0.10, gate + e * 2.12 + 0.12, 0.34), 0.62)
			k.sol_box(gate + e * 2.12 - 0.20, 0.0, 0.0, gate + e * 2.12 + 0.20, 0.62, 0.48)
		Roof.parapet(k, PackedVector2Array([V(-40.0, 0.0), V(-4.25, 0.0)]) if s < 0.0 else PackedVector2Array([V(4.25, 0.0), V(40.0, 0.0)]), 7.0, 1.0, {"at": V(0, 60), "s": 0.76, "boss": 1.25, "gap": 2.6, "far": 120.0})
		k.sol_box(minf(s * 4.2, s * 40.2), 6.6, -0.50, maxf(s * 4.2, s * 40.2), 9.0, 0.16)
		k.flat("n.flag", rect(minf(s * 28.0, s * 40.0), -2.9, maxf(s * 28.0, s * 40.0), -0.40), 6.975)
	P.gates(z, "ct_store", Transform3D(Basis(Vector3.UP, PI), W(C.STORE, 0, -0.175)), 3.6, 4.2, {"near": 5.0, "speed": 0.75, "full": 1.42})
	P.gates(z, "ct_forge", Transform3D(Basis(Vector3.UP, PI), W(C.FORGE, 0, -0.175)), 3.6, 4.2, {"near": 5.0, "speed": 0.75, "full": 1.42})
	k.quad("g.ember", W(C.FORGE - 1.74, 0.012, 0.02), W(C.FORGE + 1.74, 0.012, 0.02), W(C.FORGE + 1.74, 0.012, -0.10), W(C.FORGE - 1.74, 0.012, -0.10), Vector3.UP)      # (the forge is never quite shut)


# ------------------------------------------------------------------ the stair
const UP := 7.0 / 42.0
const RUN := 0.245
const Z0 := 13.2
const HALF_WAY := 21
const REST_Y := 3.5
const REST := [5.745, 8.055]      # the landing, from its back to its front: to stand on, and to think better of it. (It was a step and a half deep, and from below nobody saw that there was one)
const POST := [7.30, 8.02]        # the two posts on its front edge, where the parapet breaks: as high as a boy, and a lamp on each


## What is on the landing: on the right hand the sticks that people have come up on, against a bar (whoever goes on leaves his; nobody has explained the oar);
## on the left a stool for the novice who takes them, and a board with a tag for each
static func _rest(k: Kit) -> void:
	k.bx("n.bas.b", -3.94, REST_Y - 0.03, REST[1] - 0.30, 3.94, REST_Y + 0.004, REST[1] - 0.22, 0.0, "b")      # (a dark line before the edge, for whoever comes down looking at the tower)
	# the bar
	for z: float in [REST[0] + 0.16, REST[1] - 0.16]:
		k.tube("n.iron", PackedVector3Array([W(3.80, REST_Y, z), W(3.80, REST_Y + 0.98, z)]), 0.016, 7, true)
		k.lathe_at("n.iron", V(3.80, z), PackedVector2Array([V(0.075, REST_Y), V(0.065, REST_Y + 0.012), V(0.0, REST_Y + 0.016)]), 12)
	k.tube("n.iron", PackedVector3Array([W(3.80, REST_Y + 0.95, REST[0] + 0.10), W(3.80, REST_Y + 0.95, REST[1] - 0.10)]), 0.013, 7, true)
	k.sol_box(3.42, REST_Y, REST[0] + 0.06, 4.0, REST_Y + 1.0, REST[1] - 0.06)
	_parasol(k, W(3.765, REST_Y, REST[0] + 0.36))
	var hues := BnPlan.EIGHT
	# (three handfuls of them, as they were put down: no two of one length, some to the left and some to the right, the short ones fallen through under the bar. In one row, all of
	# one length, they were a slatted gate off its hinges)
	for j in 22:      # (twenty-one, and the oar; with the three on the floor that is what is written on the tag)
		var t: float = [0.02, 0.055, 0.085, 0.16, 0.20, 0.235, 0.375, 0.405, 0.445, 0.475, 0.52, 0.545, 0.585, 0.62, 0.655, 0.785, 0.815, 0.845, 0.875, 0.93, 0.96, 0.985][j]
		var z := lerpf(REST[0] + 0.17, REST[1] - 0.18, t)
		var kind := [0, 1, 0, 2, 0, 1, 4, 0, 2, 6, 0, 3, 0, 1, 0, 2, 0, 1, 4, 2, 0, 1][j] as int
		var l := lerpf(0.90, 1.70, [0.10, 0.52, 0.02, 0.18, 0.60, 0.30, 0.86, 0.35, 0.62, 1.0, 0.74, 0.05, 0.92, 0.48, 0.28, 0.58, 0.97, 0.36, 0.80, 0.66, 0.42, 0.55][j])
		var lean := deg_to_rad(clampf(17.0 * sin(j * 0.57 + 1.0) - 2.5 + 5.0 * (C.h1(j, 312) - 0.5), -20.0, 15.0))
		var low := l < 1.08      # (too short for the bar: it leans on the parapet, under it)
		var foot := W(3.40 + 0.05 * float(j % 3) + 0.02 * C.h1(j, 311), REST_Y, z - 0.95 * tan(lean))
		var on_bar := W(3.780, REST_Y + 0.95, z)
		if low:
			foot = W(3.975 - l * 0.32, REST_Y, z - l * 0.90 * tan(lean))
			on_bar = W(3.975, REST_Y + l * 0.92, z)
		var d := (on_bar - foot).normalized()
		var key: String = ["n.pale", "n.reed", "n.lac", "n.plank", "n.iron2", "c.gold", "n.pale"][kind]
		var pts := PackedVector3Array()
		var rr: Array = []
		var side := d.cross(Vector3.BACK).normalized()
		if kind == 6:
			l = 1.95
		for i in 11:
			var u := i / 10.0
			var bent := (0.018 * sin(u * 9.0 + j) + 0.010 * sin(u * 21.0 + j * 2.0)) * (1.0 if kind in [0, 3] else 0.1) * minf(1.0, absf(u - 0.95 / l) * 6.0)      # (straight where it lies on the bar)
			pts.append(foot + d * l * u + Vector3.BACK * bent + side * absf(bent) * 0.4)
			rr.append([0.0125 + 0.0045 * u, 0.0115 + 0.0030 * float(i % 2), 0.0110, 0.0145 + 0.002 * sin(u * 14.0), 0.0095, 0.012, 0.0155][kind])
		k.tube(key, pts, rr, 7, true)
		var top := foot + d * l
		var B := Basis(side, d, side.cross(d))
		match kind:
			0:      # a crook, or a strip of somebody's colours
				if j % 3 == 0:
					var h := PackedVector3Array()
					for i in 8:
						var a := PI * i / 7.0
						h.append(top + Vector3.BACK * 0.045 * (1.0 - cos(a)) + d * 0.060 * sin(a))
					k.tube(key, h, 0.0150, 7, true)
				else:
					for q in 3:
						k.tube("c." + hues[(j + q * 3) % 8], PackedVector3Array([top - d * (0.10 + 0.018 * q), top - d * (0.16 + 0.018 * q) + Vector3.BACK * (0.045 - 0.040 * q) - Vector3.UP * 0.06, top - d * 0.12 + Vector3.BACK * (0.055 - 0.045 * q) - Vector3.UP * (0.22 + 0.03 * q)]), [0.013, 0.010, 0.012], 5, true)
			2:      # a ferrule, and a knob that has been turned rather often: it unscrews
				k.tube("n.giltb", PackedVector3Array([top - d * 0.20, top - d * 0.185]), 0.0135, 9, true)
				k.ball("n.giltb", top + d * 0.012, 0.021, 10)
			4:      # a pilgrim's: six rings on an iron leaf
				var leaf := PackedVector3Array()
				for i in 17:
					var a := TAU * i / 16.0
					leaf.append(top + d * (0.085 - 0.085 * cos(a)) + Vector3.BACK * 0.060 * sin(a))
				k.tube("n.iron2", leaf, 0.006, 6)
				for q: float in [-1.0, 1.0]:
					for i in 3:
						var c := top + d * (0.055 + 0.028 * i) + Vector3.BACK * q * 0.056
						var ring := PackedVector3Array()
						for h in 11:
							ring.append(c + side * 0.020 * cos(TAU * h / 10.0) - Vector3.UP * (0.018 - 0.020 * sin(TAU * h / 10.0)))
						k.tube("n.iron2", ring, 0.0028, 5)
			6:      # an oar
				var bl := k.at(Vector3.ZERO)
				k.push(Transform3D(B, top - d * 0.02))
				k.bx("n.pale", -0.011, 0.0, -0.072, 0.011, 0.52, 0.072, 0.009)
				k.bx("c.blue", -0.0118, 0.30, -0.0735, 0.0118, 0.37, 0.0735, 0.0)
				k.pop()
	# three that have slid down, and nobody has put them back
	for q: Array in [[2.72, 6.42, 3.36, 7.52, 0.013, "n.pale"], [3.02, 5.96, 3.20, 7.02, 0.012, "n.reed"], [2.40, 7.58, 3.28, 7.76, 0.014, "n.plank"]]:
		var a := W(q[0], REST_Y + float(q[4]), q[1])
		var b := W(q[2], REST_Y + float(q[4]) + (0.012 if q[5] == "n.pale" else 0.0), q[3])
		k.tube(q[5], PackedVector3Array([a, a.lerp(b, 0.35) + W(0.010, 0.002, 0), a.lerp(b, 0.7) - W(0.008, 0, 0), b]), [float(q[4]), float(q[4]) * 0.9, float(q[4]) * 0.95, float(q[4]) * 1.15], 7, true)
	# the novice's side
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), W(-3.997, REST_Y, REST[0] + 0.78)))
	k.bx("n.lac", -0.52, 0.14, 0.0, 0.52, 0.60, 0.028, 0.006, "n")
	k.bx("n.giltb", -0.52, 0.575, 0.028, 0.52, 0.586, 0.0305, 0.0, "n")
	for j in 29:
		var p := W(-0.462 + 0.066 * (j % 15) + 0.033 * floorf(j / 15.0), 0.49 - 0.21 * floorf(j / 15.0), 0.028)
		k.tube("n.iron", PackedVector3Array([p, p + W(0, 0.004, 0.022)]), 0.0025, 5, true)
		if j in [3, 17, 18]:      # (three have been asked for again)
			continue
		k.push(k.at(p + W(0.0, -0.040, 0.013)))
		k.push(Transform3D(Basis(Vector3.BACK, 0.10 * (C.h1(j, 317) - 0.5)), Vector3.ZERO))
		k.bx("n.bone", -0.013, -0.034, -0.0015, 0.013, 0.034, 0.0015, 0.0)
		for q in 1 + j % 4:
			k.bx("n.lac", -0.008 + 0.005 * q, -0.020, 0.0015, -0.0065 + 0.005 * q, 0.014, 0.0019, 0.0, "n")
		k.pop()
		k.pop()
	k.pop()
	k.put(P.stool(k), k.at(W(-3.30, REST_Y, REST[0] + 0.38), 0.4))
	k.push(k.at(W(-3.30, REST_Y + 0.43, REST[0] + 0.38), 0.55))
	k.bx("c.sack", -0.15, 0.0, -0.15, 0.15, 0.022, 0.15, 0.008, "b")
	k.pop()
	k.put(P.bowl(k, "n.brz", 0.10), k.at(W(-3.72, REST_Y, REST[0] + 0.30)))
	k.lathe_at("g.ember", V(-3.72, REST[0] + 0.30), PackedVector2Array([V(0.075, REST_Y + 0.055), V(0.05, REST_Y + 0.068), V(0.0, REST_Y + 0.072)]), 10)


## a parasol that somebody has stood there open: oiled silk on sixteen ribs, and nobody under it. Its foot at p
static func _parasol(k: Kit, p: Vector3) -> void:
	k.push(Transform3D(Basis(Vector3.BACK, 0.035) * Basis(Vector3.RIGHT, -0.05), p))
	k.tube("n.lac", PackedVector3Array([W(0, 0, 0), W(0, 1.84, 0)]), 0.0115, 8, true)
	k.tube("n.giltb", PackedVector3Array([W(0, 0.0, 0), W(0, 0.07, 0)]), 0.0135, 8, true)
	k.lathe("n.gilt", PackedVector2Array([V(0.030, 1.765), V(0.034, 1.80), V(0.016, 1.83), V(0.018, 1.86), V(0.0, 1.90)]), 10)
	k.lathe("n.lac", PackedVector2Array([V(0.0115, 1.40), V(0.028, 1.41), V(0.028, 1.45), V(0.0115, 1.46)]), 10)
	var at := func(a: float, u: float) -> Vector3:      # (between two ribs it hangs in a little)
		var rib := absf(fposmod(a / TAU * 16.0 + 0.5, 1.0) - 0.5) * 2.0
		var r_ := 0.03 + 0.54 * u
		return W(cos(a) * r_, 1.79 - 0.13 * u - 0.10 * u * u - 0.018 * u * rib * (2.0 - rib) + 0.0, sin(a) * r_)
	for q: Array in [["c.crimson", 0.0, 0.66], ["c.gold", 0.66, 0.74], ["c.crimson", 0.74, 0.95], ["c.gold", 0.95, 1.0]]:
		var rows: Array = []
		for i in (4 if float(q[2]) - float(q[1]) > 0.1 else 2):
			var u := lerpf(q[1], q[2], i / (3.0 if float(q[2]) - float(q[1]) > 0.1 else 1.0))
			var row := PackedVector3Array()
			for j in 65:
				row.append(at.call(TAU * (j % 64) / 64.0, u))
			rows.append(row)
		k.sheet(q[0], rows, true, -1.0, true)
	for j in 16:
		var a := TAU * j / 16.0
		k.tube("n.pale", PackedVector3Array([(at.call(a, 0.0) as Vector3) - W(0, 0.006, 0), (at.call(a, 0.5) as Vector3) - W(0, 0.006, 0), (at.call(a, 1.0) as Vector3) - W(0, 0.005, 0)]), 0.0035, 5)
		k.tube("n.pale", PackedVector3Array([W(cos(a) * 0.026, 1.43, sin(a) * 0.026), (at.call(a, 0.52) as Vector3) - W(0, 0.009, 0)]), 0.0028, 4)
	k.pop()


static func _wedge(k: Kit, s: float, v := 0) -> String:      # what stays in the corner of a step when a thousand feet have gone up its middle
	var nm := "ct_wedge%d_%d" % [int(s > 0.0), v]
	if not k.has_part(nm):
		var p := k.part(nm, 70.0)
		var rows: Array = []
		for r in 4:
			var t := r / 3.0
			var row := PackedVector3Array()
			for c in 6:
				var u := c / 5.0
				var x := (1.0 - u) if s < 0.0 else u      # (always from the left to the right, so that both look up)
				var from := (1.0 - x)
				var edge := 0.80 + 0.20 * sin(t * 3.0 + v * 1.9) + 0.12 * (C.h1(r, 330 + v) - 0.5)      # (three of them, and no outline twice: one wedge on fifteen treads was a stencil)
				row.append(W((x if s > 0.0 else -x) * edge, 0.085 * from * from * (1.0 - 0.55 * t) * (0.8 + 0.4 * C.h1(c + 7 * r, 340 + v)) + 0.006 - 0.010 * t, 0.275 * t * (0.86 + 0.14 * sin(x * 5.0 + v * 2.2))))
			rows.append(row)
		p.sheet("n.snow", rows, false, -1.0)
	return nm


static func _stair(z: Node3D, k: Kit) -> void:
	k.stair("n.bas", 0.0, 0.0, Z0, 8.0, UP, RUN, HALF_WAY, {"nose": "n.bas.b"})
	k.stair("n.bas", 0.0, REST_Y, REST[0], 8.0, UP, RUN, 42 - HALF_WAY, {"nose": "n.bas.b"})
	k.bx("n.bas", -4.0, 0.0, REST[0] - 0.05, 4.0, REST_Y, REST[1] - 0.031, 0.0, "bsn")
	k.sol_box(-4.0, 0.0, REST[0] - 0.05, 4.0, REST_Y, REST[1] + 0.05)
	_rest(k)
	for j in 42:
		var foot := Z0 - RUN * j if j < HALF_WAY else REST[0] - RUN * (j - HALF_WAY)
		for s: float in [-1.0, 1.0]:
			var a := C.h1(j, 70 + int(s))
			if C.h1(j, 76 + int(s)) < 0.30:
				continue
			k.put(_wedge(k, -s, int(C.h1(j, 79 + int(s)) * 3.0)), Transform3D(Basis.IDENTITY.scaled(W(0.35 + 1.05 * a * a, 0.7 + 0.8 * C.h1(j, 73 + int(s)), 0.80)), W(s * 3.99, UP * (j + 1), foot - RUN + 0.01)))
	for s: float in [-1.0, 1.0]:
		var x0 := minf(s * 4.0, s * 4.95)
		var x1 := maxf(s * 4.0, s * 4.95)
		# (it goes up with the steps, stops where they stop, and goes on: from the gate one sees that there is a place to stand)
		var g := UP / RUN
		var yl := 1.20 + (12.55 - float(REST[1])) * g
		var yh := yl + (float(REST[0]) - 0.90) * g
		C.cheek(k, "n.cut", x0, x1, PackedVector2Array([V(14.7, 0), V(14.7, 1.40), V(12.55, 1.40), V(12.55, 1.20), V(REST[1], yl), V(REST[0], yl), V(0.90, yh), V(0.90, 7.62), V(-0.46, 7.62), V(-0.46, 0)]))
		for q: Array in [["n.bas.b", 0.05, -0.015, 0.095, 12.57], ["n.giltb", 0.012, -0.26, -0.22, 12.56]]:
			var lo := float(q[2])
			var hi := float(q[3])
			C.cheek(k, q[0], x0 - float(q[1]), x1 + float(q[1]), PackedVector2Array([V(q[4], 1.20 + lo), V(q[4], 1.20 + hi), V(POST[1], yl + hi), V(POST[1], yl + lo)]))
			C.cheek(k, q[0], x0 - float(q[1]), x1 + float(q[1]), PackedVector2Array([V(POST[0], yl + lo), V(POST[0], yl + hi), V(REST[0], yl + hi), V(0.90, yh + hi), V(0.90, yh + lo), V(REST[0], yl + lo)]))
		# its two posts, and what burns on them
		k.bx("n.cut", x0 - 0.04, 2.6, POST[0], x1 + 0.04, REST_Y + 1.60, POST[1], 0.025, "b")
		k.bx("n.giltb", x0 - 0.05, REST_Y + 1.36, float(POST[0]) - 0.01, x1 + 0.05, REST_Y + 1.40, float(POST[1]) + 0.01, 0.0, "tb")
		k.bx("n.bas.b", x0 - 0.10, REST_Y + 1.60, float(POST[0]) - 0.06, x1 + 0.10, REST_Y + 1.72, float(POST[1]) + 0.06, 0.02)
		k.bx("n.bas", s * 4.475 - 0.20, REST_Y + 1.72, 7.46, s * 4.475 + 0.20, REST_Y + 1.80, 7.86, 0.015, "b")
		k.put(O.hexlamp(k, 0.0, 0.25, 0.50, "p.lant.out"), k.at(W(s * 4.475, REST_Y + 2.36, 7.66)))
		k.sol_box(x0 - 0.04, 2.6, POST[0], x1 + 0.04, REST_Y + 1.72, POST[1])
		k.bx("n.bas.b", x0 - 0.07, 1.40, 12.48, x1 + 0.07, 1.52, 14.77, 0.02)
		k.bx("n.bas", x0 - 0.10, 0.0, 12.60, x1 + 0.10, 0.22, 14.85, 0.02, "b")
		k.bx("n.bas.b", x0 - 0.07, 7.62, -0.54, x1 + 0.07, 7.74, 0.96, 0.02)
		k.sol_hull(PackedVector3Array([W(x0, 0, 14.75), W(x1, 0, 14.75), W(x0, 1.52, 14.75), W(x1, 1.52, 14.75), W(x0, 1.52, 12.5), W(x1, 1.52, 12.5), W(x0, 4.36, REST[1]), W(x1, 4.36, REST[1]), W(x0, 0, -0.4), W(x1, 0, -0.4), W(x0, 7.74, 0.95), W(x1, 7.74, 0.95), W(x0, 7.74, -0.5), W(x1, 7.74, -0.5)]))
		O.brazier(k, W(s * 4.475, 1.52, 13.70), 0.44, 0.50, false)
		# two who look down at whoever comes up
		k.put(C.lion(k), S.at(W(s * 4.475, 7.74, 0.12), -s * 0.10, 1.25))
		k.sol_box(x0, 7.7, -0.5, x1, 9.2, 0.95)
		C.heap(k, "n.snow", W(s * 4.62, 1.50, 12.80), 0.34, 0.26, 0.10, 3)


# ------------------------------------------------------------------ the west side: nine doors under one roof
static func _owed(z: Node3D, k: Kit) -> void:
	k.push(C.west())
	var ops: Array = [{"x": 0.0, "w": 1.8, "h": 2.6}]
	for j: int in [-4, -3, -2, -1, 1, 2, 3, 4]:
		var x := j * 3.3333
		ops.append({"x": x + 0.80, "w": 1.0, "h": 2.1, "jamb": 0.30})
		ops.append({"x": x - 0.72, "w": 0.90, "h": 1.0, "y": 1.10, "fill": "ct.pane", "fill_d": 0.16})
	C.front(k, -17.0, 17.0, 7.35, ops, {"t": 1.2, "back": "ct.lime"})      # (what the house paints black they whitewash, every spring)
	O.frame(k, 1.8, 2.6, {"hue": "crimson", "out": 0.40, "cloth": false})
	for j: int in [-4, -3, -2, -1, 1, 2, 3, 4]:
		var x := j * 3.3333
		k.push(k.at(W(x + 0.80, 0, 0)))
		O.frame(k, 1.0, 2.1, {"hue": "none", "out": 0.26, "hood": false})
		k.pop()
		k.push(k.at(W(x - 0.72, 0, 0)))
		O.frame(k, 0.90, 1.0, {"hue": "none", "out": 0.20, "hood": false, "y": 1.10})
		O.screen(k, "x.step", -0.45, 1.10, 0.45, 2.10, -0.13)
		for q in 3:      # (and from within: the bars he sees it through)
			k.bx("n.lac", -0.247 + 0.225 * q, 1.10, -0.235, -0.203 + 0.225 * q, 2.10, -0.195, 0.0, "tb")
		for q in 2:
			k.bx("n.lac", -0.45, 1.40 + 0.34 * q, -0.23, 0.45, 1.436 + 0.34 * q, -0.20, 0.0, "ew")
		k.pop()
		k.put(Roof.slit(k, "crimson", 0.62, 1.15, C.h1(j + 9, 11) > 0.62), k.at(W(x + 1.6667 * signf(-j), 4.95, 0.0)))
	C.lean_to(k, -15.4, 15.4, 3.86, 3.10, 2.55, {"seed": 4})
	O.beam(k, V(-15.3, 2.12), V(15.3, 2.12), 2.98, 0.24, 0.20, {"hue": "crimson", "bay": 3.3333})
	for j in 10:
		k.put(C.post(k, 2.74, 1.9), k.at(W(-15.0 + 3.3333 * j, 0, 2.12)))
	for x: float in [-10.0, 10.0]:      # what lights the gallery
		k.put(C.lant(k, 0.30), k.at(W(x, 2.98, 1.2)))
	k.put(C.lant(k, 0.20), k.at(W(-1.75, 2.98, 1.0)))
	k.put(C.lant(k, 0.20), k.at(W(1.75, 2.98, 1.0)))
	# where they sit: two benches, a table with a game on it that has been going on since they came
	for x: float in [-7.4, 6.0]:
		k.bx("n.plank", x - 0.95, 0.40, 0.42, x + 0.95, 0.46, 0.78, 0.01)
		k.sol_box(x - 0.95, 0.0, 0.42, x + 0.95, 0.43, 0.78)      # (solid a little lower than it is drawn: who sits on it is not in it)
		for s: float in [-0.75, 0.75]:
			k.bx("n.lac", x + s - 0.04, 0.0, 0.46, x + s + 0.04, 0.40, 0.74, 0.0, "tb")
	k.pop()
	P.gates(z, "ct_owed", Transform3D(Basis(Vector3.UP, PI * 0.5), W(-40.55, 0, 17)), 1.8, 2.6, {"near": 2.8, "full": 1.45})


# ------------------------------------------------------------------ the east side: beasts below, the undyed above
static func _beasts(z: Node3D, k: Kit) -> void:
	k.push(C.east())
	var ops: Array = [{"x": 0.0, "w": 2.6, "h": 2.8}]
	for x: float in [-12.6, -8.4, 4.6, 12.6]:
		ops.append({"x": x, "w": 0.62, "h": 0.70, "y": 5.10, "fill": "ct.pane", "fill_d": 0.18})
	for x: float in [-13.2, -9.9, -6.6, -3.3, 3.3, 6.6, 9.9, 13.2]:      # (a slot over every manger, for the breath of eight mules)
		ops.append({"x": x, "w": 0.42, "h": 0.30, "y": 2.75, "fill": "n.tar", "fill_d": 0.40})
	C.front(k, -17.0, 17.0, 7.35, ops, {"t": 1.2, "back": "ct.lime", "foot": 1.35})
	O.frame(k, 2.6, 2.8, {"hue": "crimson", "out": 0.44, "cloth": false})
	for x: float in [-12.6, -8.4, 4.6, 12.6]:
		k.push(k.at(W(x, 0, 0)))
		O.frame(k, 0.62, 0.70, {"hue": "none", "out": 0.20, "hood": true, "cloth": false, "y": 5.10})
		O.screen(k, "x.bars", -0.31, 5.10, 0.31, 5.80, -0.13)
		k.pop()
	# the hatch hay goes up by: two leaves, a beam with a wheel in it, a bundle that has been half way since noon
	k.push(k.at(W(9.4, 4.45, 0)))
	O.frame(k, 1.5, 1.7, {"hue": "none", "out": 0.26, "hood": false})
	for s: float in [-1.0, 1.0]:
		k.bx("n.tar", minf(s * 0.02, s * 0.75), 0.0, -0.02, maxf(s * 0.02, s * 0.75), 1.70, 0.05, 0.008, "n")
		for y: float in [0.28, 1.38]:
			k.bx("n.iron", minf(s * 0.10, s * 0.75), y, 0.05, maxf(s * 0.10, s * 0.75), y + 0.06, 0.062, 0.0, "n")
	k.bx("n.lac", -0.09, 2.05, -0.02, 0.09, 2.27, 1.55, 0.012, "n")
	k.tube("n.iron", PackedVector3Array([W(0, 2.05, 1.32), W(0, 1.86, 1.32)]), 0.02, 5)
	k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), W(0.035, 1.76, 1.32)))
	k.lathe("n.plank", PackedVector2Array([V(0.0, 0.0), V(0.13, 0.0), V(0.10, 0.035), V(0.13, 0.07), V(0.0, 0.07)]), 16)
	k.pop()
	k.tube("n.rope", PackedVector3Array([W(0.115, 1.76, 1.32), W(0.115, -2.55, 1.30)]), 0.014, 5)
	k.tube("n.rope", PackedVector3Array([W(-0.115, 1.76, 1.32), W(-0.10, -0.20, 1.33), W(-0.35, -3.35, 0.35), W(-0.36, -3.42, 0.10)]), 0.014, 5)
	k.put(C.hay(k), k.at(W(0.115, -2.98, 1.30), 0.5))
	k.push(k.at(W(0.115, -2.98, 1.30), 0.5))
	k.sol_box(-0.48, 0.0, -0.24, 0.48, 0.40, 0.24)      # (it hangs where one's forehead is)
	k.pop()
	k.pop()
	# the trough, its rail, what is thrown down for them
	k.push(k.at(W(-9.6, 0, 1.25)))
	C.trough(k, 3.6)
	k.pop()
	for x: float in [-13.4, -11.0, -8.2, -5.8]:
		k.push(k.at(W(x, 0, 0.62)))
		k.taper("n.lac", Kit.cruci(0.085, 0.085, 1, 0.018), 0.0, Kit.cruci(0.07, 0.07, 1, 0.015), 1.18, {"top": true})
		k.sol_box(-0.1, 0, -0.1, 0.1, 1.2, 0.1)
		k.pop()
	k.tube("n.plank", PackedVector3Array([W(-13.7, 1.02, 0.62), W(-5.5, 1.02, 0.62)]), 0.045, 7, true)
	for q: Array in [[-12.3, 0.62], [-7.1, 0.62]]:
		k.put(P.rope(k, 0.18), k.at(W(q[0], 1.02, q[1] + 0.045)))
	for q: Array in [[4.0, 0.62, 0.1, 0.0], [4.9, 0.66, -0.2, 0.0], [4.45, 0.62, 0.15, 0.36], [5.9, 0.90, 1.3, 0.0]]:
		k.put(C.hay(k), k.at(W(q[0], q[3], q[1]), q[2]))
	k.sol_box(3.52, 0.0, 0.10, 6.16, 0.40, 1.36)
	k.sol_box(3.95, 0.40, 0.36, 4.95, 0.75, 0.88)
	C.heap(k, "n.straw", W(3.2, 0.0, 1.3), 1.1, 0.7, 0.16, 5)
	k.put(C.lant(k, 0.24), k.at(W(1.95, 3.55, 0.50)))
	k.put(C.lant(k, 0.24, "p.oil"), k.at(W(-10.0, 3.45, 0.90)))
	for q: Array in [[1.95, 3.55, 0.52], [-10.0, 3.45, 0.92]]:
		k.tube("n.iron", PackedVector3Array([W(q[0], float(q[1]) - 0.13, 0.0), W(q[0], float(q[1]) + 0.03, float(q[2]) * 0.55), W(q[0], q[1], q[2])]), 0.016, 5, true)
	k.pop()
	P.gates(z, "ct_mules", Transform3D(Basis(Vector3.UP, -PI * 0.5), W(40.55, 0, 17)), 2.6, 2.8, {"near": 3.2, "full": 1.45, "speed": 0.9})


# ------------------------------------------------------------------ the south side: what one has come through
static func _gate_side(z: Node3D, k: Kit, m: RefCounted) -> void:
	k.push(C.south())
	C.front(k, -40.0, 40.0, 7.35, [{"x": 0.0, "w": 3.6, "h": 5.2, "jamb": 0.62}], {"t": 0.9, "back": "n.yes"})
	O.frame(k, 3.6, 5.2, {"hue": "crimson", "out": 0.60})
	k.put(Crag.weathered(k, m, Masks.mask(k, m, "unblinking", 0.80, {"iron": true, "lod": 3})), k.at(W(0, 6.66, 0.10)))
	var j := 0
	for q: Array in [[6.6, 4.85, 0.74, 1.35], [10.8, 4.85, 0.74, 1.35], [15.0, 4.85, 0.74, 1.35], [20.4, 4.85, 0.74, 1.35], [25.8, 4.85, 0.74, 1.35], [31.2, 4.85, 0.74, 1.35], [36.6, 4.85, 0.74, 1.35], [28.5, 1.95, 0.62, 1.15], [33.9, 1.95, 0.62, 1.15]]:
		for s: float in [-1.0, 1.0]:
			j += 1
			k.put(Roof.slit(k, "crimson", q[2], q[3], C.h1(j, 31) > 0.66), k.at(W(s * float(q[0]), q[1], 0.0)))
	# bridles on eight hooks, and a ninth
	k.bx("n.lac", 12.6, 1.98, 0.0, 20.6, 2.18, 0.05, 0.008, "n")
	k.bx("l.crimson", 12.6, 2.05, 0.05, 20.6, 2.11, 0.055, 0.0, "n")
	for q in 9:
		var x := 13.1 + 0.875 * q
		k.put(C.peg(k), k.at(W(x, 2.03, 0.05)))
		if q != 5:
			k.put(C.bridle(k, q % 2), k.at(W(x, 2.03, 0.05), 0.0))
	k.pop()
	P.gates(z, "ct_in", Transform3D(Basis.IDENTITY, W(0, 0, 34.45)), 3.6, 5.2, {"near": 4.6, "speed": 0.62, "full": 1.40, "rest": [0.80, 0.80]})      # (they stand ajar: what one sees from the dark is a slot of the avenue)


# ------------------------------------------------------------------ the way
static func _avenue(z: Node3D, k: Kit) -> void:
	for j in AVENUE.size():
		for s: float in [-1.0, 1.0]:
			k.put(O.stonelamp(k, "p.lant.out"), k.at(W(s * 4.5, 0, AVENUE[j]), 0.05 * (C.h1(j, int(s) + 2) - 0.5)))
			k.bx("n.bas.b", s * 4.5 - 0.52, 0.0, float(AVENUE[j]) - 0.52, s * 4.5 + 0.52, 0.03, float(AVENUE[j]) + 0.52, 0.01, "b")
	k.taper("n.bas", rect(NINTH.x - 0.80, NINTH.y - 0.80, NINTH.x + 0.80, NINTH.y + 0.80), 0.0, rect(NINTH.x - 0.72, NINTH.y - 0.72, NINTH.x + 0.72, NINTH.y + 0.72), 0.14)
	k.put(O.stonelamp(k, "ct.out"), k.at(W(NINTH.x, 0.14, NINTH.y)))
	k.sol_box(NINTH.x - 0.55, 0, NINTH.y - 0.55, NINTH.x + 0.55, 0.5, NINTH.y + 0.55)
	C.heap(k, "n.snow", W(NINTH.x - 0.42, 0.13, NINTH.y - 0.40), 0.30, 0.30, 0.09, 4)


static func _strung(k: Kit) -> void:      # red lanterns on lines, hung out like washing: never across the way itself
	for s: float in [-1.0, 1.0]:
		C.line(k, W(s * 8.2, 6.7, 33.9), W(s * 7.6, 8.0, 0.1), 1.7, 3.05)
		C.line(k, W(s * 20.6, 6.7, 33.9), W(s * 21.4, 8.0, 0.1), 2.0, 4.2)
		C.line(k, W(s * 33.0, 6.7, 33.9), W(s * 32.0, 8.0, 0.1), 2.0, 4.8, {"out": [2] if s < 0.0 else [5]})
	# and black flags in the corners, where there is wind
	O.flags(k, W(-39.9, 6.9, 9.0), W(-24.0, 8.1, 0.1), 1.2, {"w": 0.52, "h": 0.44})
	O.flags(k, W(39.9, 6.9, 9.0), W(24.0, 8.1, 0.1), 1.2, {"w": 0.52, "h": 0.44})
	O.flags(k, W(-39.9, 6.9, 25.0), W(-26.0, 6.9, 33.9), 1.1, {"w": 0.52, "h": 0.44})
	O.flags(k, W(39.9, 6.9, 25.0), W(26.0, 6.9, 33.9), 1.1, {"w": 0.52, "h": 0.44})


# ------------------------------------------------------------------ the steelyard
## three legs over a stone; a beam of iron with a pan on its short arm and a ring of iron on its long one (the beam and what hangs on it: `_beam`, a mover)
static func _weighing(z: Node3D, k: Kit) -> void:
	var c := W(SCALE.x, 0, SCALE.y)
	k.push(k.at(c))
	k.sb("n.cut", -1.75, -0.05, -1.75, 1.75, 0.13, 1.75, 0.03, "b")
	k.band("n.bas.b", rect(-1.62, -1.62, 1.62, 1.62), rect(-1.50, -1.50, 1.50, 1.50), 0.136)
	for j in 3:
		var a := TAU * j / 3.0 + PI / 6.0
		var d := W(cos(a), 0, sin(a))
		k.tube("n.lac", PackedVector3Array([d * 2.45, d * 0.10 + W(0, 4.70, 0)]), PackedFloat32Array([0.105, 0.075]), 9, true)
		k.lathe_at("n.bas", V(d.x, d.z) * 2.45, PackedVector2Array([V(0.26, 0.0), V(0.26, 0.10), V(0.18, 0.16), V(0.0, 0.16)]), 10)
		k.push(Transform3D(Basis(Quaternion(Vector3.UP, (d * -2.35 + W(0, 4.70, 0)).normalized())), d * 2.45))
		for y: float in [0.35, 1.9, 4.3]:
			k.lathe("n.iron", PackedVector2Array([V(0.106 - 0.006 * y, y), V(0.118 - 0.006 * y, y + 0.01), V(0.118 - 0.006 * y, y + 0.09), V(0.106 - 0.006 * y, y + 0.10)]), 10)
		k.pop()
		k.sol_hull(PackedVector3Array([d * 2.45 + W(-0.16, 0, -0.16), d * 2.45 + W(0.16, 0, 0.16), d * 2.45 + W(0.16, 0, -0.16), d * 2.45 + W(-0.16, 0, 0.16), d * 1.35 + W(-0.10, 2.2, -0.10), d * 1.35 + W(0.10, 2.2, 0.10),
			d * 1.35 + W(0.10, 2.2, -0.10), d * 1.35 + W(-0.10, 2.2, 0.10)]))
	k.lathe("n.rope", PackedVector2Array([V(0.13, 4.50), V(0.20, 4.54), V(0.21, 4.62), V(0.20, 4.70), V(0.13, 4.74)]), 12)
	k.lathe("n.gilt2", PackedVector2Array([V(0.10, 4.74), V(0.13, 4.82), V(0.05, 4.92), V(0.0, 5.08)]), 10)
	k.tube("n.iron", PackedVector3Array([W(0, 4.62, 0), W(0, 3.95, 0)]), 0.022, 6)
	k.put(C.lant(k, 0.14), k.at(W(1.02, 3.28, 0.62)))
	k.tube("n.ropek", PackedVector3Array([W(1.02, 3.28, 0.62), W(0.55, 3.72, 0.33)]), 0.006, 4)
	k.pop()
	# a stump beside it, where the weigher has his box
	k.lathe_at("n.pale", V(27.70, 10.60), PackedVector2Array([V(0.29, 0.0), V(0.26, 0.10), V(0.25, 0.45), V(0.0, 0.46)]), 13)
	k.sol_cyl(W(27.70, 0, 10.60), 0.27, 0.46)


## the beam, about its pivot (HANG): the pan hangs at x -0.80
static func beam(k: Kit) -> void:
	k.taper("n.iron2", rect(-0.80, -0.035, 0.0, 0.035), -0.05, rect(-0.80, -0.035, 0.0, 0.035), 0.05)
	k.tube("n.iron2", PackedVector3Array([W(-0.80, 0, 0), W(-0.70, 0, 0), W(0.10, 0.02, 0), W(2.95, 0.0, 0)]), PackedFloat32Array([0.030, 0.050, 0.052, 0.020]), 8, true)
	for j in 17:      # its notches, eight to a stone; the ninth is gilt
		k.bx("n.gilt2" if j % 9 == 8 else "n.iron", 0.30 + 0.15 * j - 0.005, 0.0, -0.045, 0.30 + 0.15 * j + 0.005, 0.055, 0.045, 0.0, "b")
	k.ball("n.gilt2", W(2.98, 0, 0), 0.045, 9)
	var ring := PackedVector3Array()
	for j in 13:
		ring.append(W(sin(TAU * j / 12.0) * 0.05, 0.07 + cos(TAU * j / 12.0) * 0.05, 0))
	k.tube("n.iron", ring, 0.012, 5)


## the pan, from the hook it hangs by: a board of 1.5 on four chains, its board 3.62 below
static func pan(k: Kit) -> void:
	k.tube("n.iron", PackedVector3Array([W(0, 0, 0), W(0, -0.26, 0)]), 0.020, 6)
	for x: float in [-1.0, 1.0]:
		for q: float in [-1.0, 1.0]:
			k.tube("n.rope", PackedVector3Array([W(0, -0.24, 0), W(x * 0.70, -3.56, q * 0.70)]), 0.014, 5)
	k.bx("n.plank", -0.76, -3.62, -0.76, 0.76, -3.55, 0.76, 0.01, "")
	for x: float in [-0.70, 0.70]:
		k.bx("n.iron", x - 0.05, -3.632, -0.77, x + 0.05, -3.538, 0.77, 0.0, "")


## the ring of iron that is pushed along until it is level
static func weight(k: Kit) -> void:
	k.tube("n.iron", PackedVector3Array([W(0, 0.06, 0), W(0, -0.20, 0)]), 0.012, 5)
	k.lathe("n.iron2", PackedVector2Array([V(0.0, -0.62), V(0.10, -0.60), V(0.155, -0.50), V(0.150, -0.36), V(0.09, -0.25), V(0.03, -0.20), V(0.0, -0.19)]), 14)
	k.lathe("n.gilt2", PackedVector2Array([V(0.157, -0.47), V(0.165, -0.455), V(0.157, -0.44)]), 14)


# ------------------------------------------------------------------ what stands about
static func _yard(z: Node3D, k: Kit) -> void:
	# the horn that calls the raids out: it is blown from the gate toward the house
	k.put(P.horn(k), k.at(W(-9.6, 0, 31.2), PI - 0.16))
	k.sol_box(-10.3, 0, 27.5, -9.0, 1.2, 31.6)
	k.put(C.stool(k), k.at(W(-9.9, 0, 32.0), 0.5))
	k.put(C.kiln(k, 2.7), k.at(W(KILN.x, 0, KILN.y), 0.5))
	# juniper for it, cut and tied; the stump it is cut on
	for q: Array in [[-13.38, 13.10, 1.66, 0.0], [-12.90, 13.22, 1.48, 0.0], [-13.13, 13.14, 1.62, 0.34]]:      # (lengthwise: the riders go by to their horses)
		k.put(twigs(k), k.at(W(q[0], q[3], q[1]), q[2]))
	k.sol_box(-13.60, 0.0, 12.44, -12.66, 0.66, 13.88)
	k.lathe_at("n.pale", V(-13.0, 14.8), PackedVector2Array([V(0.31, 0.0), V(0.27, 0.12), V(0.26, 0.44), V(0.0, 0.45)]), 13)
	k.sol_cyl(W(-13.0, 0, 14.8), 0.28, 0.45)
	# twelve stones with a ring, for twelve who ride on the ninth evening
	for j in 6:
		for r in 2:
			k.put(C.tether(k), k.at(W(-15.0 - 3.9 * j, 0, 9.6 if r == 0 else 24.2), PI if r == 0 else 0.0))
	# carts by the store, what came in on them set down by weight
	C.a_cart(k, W(30.6, 0, 3.0), 1.75)
	C.a_cart(k, W(34.2, 0, 6.2), 2.25)
	for q: Array in [[21.1, 1.2, 3, 0.2, 0.0], [21.75, 1.15, 3, 1.1, 0.0], [22.4, 1.25, 3, 2.0, 0.0], [21.4, 1.85, 0, 0.1, 0.0], [22.3, 1.95, 1, -0.1, 0.0], [21.85, 1.9, 2, 0.15, 0.27]]:
		k.put(P.sack(k, q[2]), k.at(W(q[0], q[4], q[1]), q[3]))
	k.sol_box(20.8, 0, 0.8, 22.9, 0.75, 2.3)
	for q: Array in [[24.2, 0.95, 0.0, 0.0], [25.4, 0.95, 0.05, 0.0], [24.8, 0.98, -0.04, 0.52]]:
		k.put(P.chest(k, 1.0, 0.62, 0.52, "n.plank" if q[3] > 0.0 else "n.lacr"), k.at(W(q[0], q[3], q[1]), q[2]))
	for q: Array in [[30.0, 3.05, 0, 1.75, 0.0], [31.0, 2.85, 1, 1.75, 0.0], [30.5, 3.0, 2, 1.8, 0.28]]:      # (on the first cart's bed)
		k.put(P.sack(k, q[2]), k.at(W(q[0], 0.80 + float(q[4]), q[1]), q[3]))
	# barrels for whoever has to go out again
	for q: Array in [[37.6, 2.2], [38.4, 2.5], [38.0, 3.1]]:
		k.put(barrel(k), k.at(W(q[0], 0, q[1]), float(q[0])))


static func twigs(k: Kit) -> String:
	if not k.has_part("ct_twigs"):
		var p := k.part("ct_twigs", 40.0)
		for j in 26:
			var a := j * 2.39996
			var r := 0.15 * sqrt(j / 26.0)
			var q := W(0, 0.17 + sin(a) * r, cos(a) * r)
			p.tube("ct.bark", PackedVector3Array([q + W(-0.55 - 0.08 * C.h1(j, 1), 0, 0), q * W(1, 0.98, 0.9), q + W(0.55 + 0.1 * C.h1(j, 2), 0.02 * sin(a), 0.02 * cos(a))]), 0.016 + 0.010 * C.h1(j, 3), 5, true)
		for x: float in [-0.28, 0.28]:
			p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), W(x, 0.17, 0)))
			p.lathe("n.rope", PackedVector2Array([V(0.165, -0.015), V(0.182, 0.0), V(0.165, 0.015)]), 12)
			p.pop()
	return "ct_twigs"


static func barrel(k: Kit) -> String:
	if not k.has_part("ct_barrel"):
		var p := k.part("ct_barrel", 0.0)
		p.lathe("n.plank", PackedVector2Array([V(0.25, 0.0), V(0.30, 0.18), V(0.325, 0.40), V(0.30, 0.62), V(0.25, 0.80)]), 18)
		p.lathe("n.plank", PackedVector2Array([V(0.25, 0.80), V(0.225, 0.80), V(0.225, 0.80), V(0.225, 0.76), V(0.225, 0.76), V(0.0, 0.76)]), 18)
		for q: Array in [[0.06, 0.272], [0.22, 0.308], [0.56, 0.308], [0.72, 0.272]]:
			p.lathe("n.iron2", PackedVector2Array([V(q[1], float(q[0]) - 0.022), V(float(q[1]) + 0.007, float(q[0]) - 0.02), V(float(q[1]) + 0.007, float(q[0]) + 0.02), V(q[1], float(q[0]) + 0.022)]), 18)
		p.sol_cyl(W(0, 0, 0), 0.32, 0.8)
	return "ct_barrel"


# ------------------------------------------------------------------ its lamps
static func lamps(z: Node3D) -> void:
	for j in AVENUE.size():
		for s: float in [-1.0, 1.0]:
			z.call("omni", W(s * 4.5, 1.36, AVENUE[j]), RED, 1.7, 6.5, {"spec": 0.5, "fog": 0.5})
	for s: float in [-1.0, 1.0]:      # the two fires at the foot of the stair
		z.call("omni", W(s * 4.475, 2.75, 13.75), FIRE, 3.2, 13.0, {"shadow": true, "size": 0.10, "spec": 0.5, "fog": 0.5, "live": true})
		z.call("omni", W(s * 4.36, REST_Y + 2.10, 7.66), RED, 2.1, 7.5, {"spec": 0.35, "fog": 0.4, "far": 100.0})      # on the two posts of the landing
		z.call("omni", W(s * 17.0, 4.95, 1.15), RED, 1.9, 7.5, {"spec": 0.3, "fog": 0.4})      # under the iron faces
		(z.call("omni", W(s * 30.0, 3.3, 1.9), RED, 1.4, 8.0, {"spec": 0.3, "fog": 0.4, "far": 70.0}) as Light3D).set_meta("lent", 0 if s > 0.0 else 1)      # the lanterns on the piers (lent: bn_court_week.gd carries them to whatever is going on)
	(z.call("omni", W(C.FORGE, 0.22, 0.45), Color(1.0, 0.42, 0.14), 0.9, 2.6, {"spec": 0.4, "fog": 0.6, "far": 60.0}) as Light3D).set_meta("lent", 2)      # what comes out under the forge's door
	for x: float in [7.0, 17.0, 27.0]:
		z.call("omni", W(-38.8, 2.35, x), OIL if x != 17.0 else RED, 1.5, 6.5, {"spec": 0.3, "fog": 0.4, "far": 75.0})
	z.call("omni", W(39.3, 3.2, 18.95), RED, 1.9, 8.0, {"spec": 0.3, "fog": 0.4, "far": 75.0})
	z.call("omni", W(38.6, 3.1, 7.0), OIL, 1.7, 8.5, {"spec": 0.3, "fog": 0.4, "far": 75.0})
	z.call("omni", W(SCALE.x + 1.0, 2.85, SCALE.y + 0.62), OIL, 1.7, 6.5, {"spec": 0.4, "fog": 0.4, "far": 75.0})
