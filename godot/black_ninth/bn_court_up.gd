extends RefCounted
## THE UPPER COURT (zone court, bn_z_court.gd; PLAN.md, section 3.1): 56 by 36 m, seven metres over the other. The wheel lies in its ground, nine metres across,
## and one goes round it with the left hand to it. To the west the quarters, to the east the dojo, to the north the terrace with its small lights and thirty
## steps to the temple; two larches that have ten days left. In the zone's axes: its paving is y 7, its south edge z 0, the terrace's foot z -36.5.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const A := preload("res://black_ninth/bn_arms.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")
const C := preload("res://black_ninth/bn_court_bits.gd")
const Roof := preload("res://black_ninth/bn_roof.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const Crag := preload("res://black_ninth/bn_crag.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")

const RED := Color(1.0, 0.30, 0.16)
const OIL := Color(1.0, 0.70, 0.42)
const Y := 7.0
const TOP := 12.0                          # the temple's floor
const FOOT := -36.5                        # the terrace's front
const PAIRS := [-4.0, -10.6, -25.6, -32.0]
const LANES := 5.7
const NINTH := Vector2(-6.4, -18.0)        # nobody lights it
const MAST := Vector2(-9.75, -3.0)         # by the parapet: seen from below it stands beside the tower, and from up here before nothing. (It was exactly in front of the porch)
const KILN := Vector2(11.2, -9.0)
const GRATE := Vector2(-17.0, -13.0)       # over the forge's fire (bn_under_rooms.gd, forge: its smoke goes up here)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return C.rect(x0, z0, x1, z1)


static func build(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	_ground(k)
	_grating(z, k)
	_wheel(k)
	_quarters(z, k, m)
	_dojo(z, k, m)
	_terrace(k)
	_steps(k, m)
	_mast(z, k, m)
	_larches(k)
	for j in PAIRS.size():
		for s: float in [-1.0, 1.0]:
			k.put(O.stonelamp(k, "p.lant.out"), k.at(W(s * LANES, Y, PAIRS[j]), 0.05 * (C.h1(j + 4, int(s) + 2) - 0.5)))
			k.bx("n.bas.b", s * LANES - 0.52, Y, float(PAIRS[j]) - 0.52, s * LANES + 0.52, Y + 0.03, float(PAIRS[j]) + 0.52, 0.01, "b")
	k.put(O.stonelamp(k, "ct.out"), k.at(W(NINTH.x, Y, NINTH.y)))
	C.heap(k, "n.snow", W(NINTH.x - 0.50, Y, NINTH.y + 0.30), 0.42, 0.36, 0.11, 2)
	k.put(C.kiln(k, 1.9), k.at(W(KILN.x, Y, KILN.y), -0.7))


static func _ground(k: Kit) -> void:
	k.band("yd.up", rect(-28.0, FOOT - 0.1, 28.0, 0.0), rect(GRATE.x - 0.98, GRATE.y - 0.98, GRATE.x + 0.98, GRATE.y + 0.98), Y)
	k.flat("yd.up", rect(-4.0, 0.0, 4.0, 0.596), Y)
	k.sol_floor(rect(-28.3, FOOT - 0.3, 28.3, 0.0), Y, 0.40)
	k.sol_floor(rect(-4.0, 0.0, 4.0, 0.60), Y, 0.40)
	for q: Array in [[-28.0, 0.0, -18.0, 0.0, 0.0, -1.0, 1.4, 0.44, 31], [-28.0, -5.6, -28.0, 0.0, 1.0, 0.0, 1.2, 0.42, 33], [14.0, 0.0, 28.0, 0.0, 0.0, -1.0, 1.3, 0.40, 35], [28.0, 0.0, 28.0, -3.6, -1.0, 0.0, 1.1, 0.38, 37],
			[-28.0, FOOT, -14.0, FOOT, 0.0, 1.0, 1.2, 0.42, 39], [14.0, FOOT, 28.0, FOOT, 0.0, 1.0, 1.3, 0.44, 41], [28.0, -30.0, 28.0, FOOT, -1.0, 0.0, 1.3, 0.46, 43]]:
		C.bank(k, V(q[0], q[1]), V(q[2], q[3]), V(q[4], q[5]), Y, q[6], q[7], q[8])


## THE ONE WARM PLACE UP HERE. The forge is under it: a kerb of four stones, nine bars, and what comes up between them. The snow keeps a yard away; whoever has
## the watch must. Somebody has stood his boots on it
static func _grating(z: Node3D, k: Kit) -> void:
	k.push(k.at(W(GRATE.x, Y, GRATE.y)))
	const A0 := 0.70
	const A1 := 1.00
	const DEEP := 0.85
	k.band("n.bas.b", rect(-A1, -A1, A1, A1), rect(-A0, -A0, A0, A0), 0.035)
	for j in 4:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * j), Vector3.ZERO))
		k.quad("n.bas.b", W(-A1, 0.0, A1), W(A1, 0.0, A1), W(A1, 0.035, A1), W(-A1, 0.035, A1), Vector3.BACK)
		k.quad("n.cinder", W(-A0, -DEEP, -A0), W(A0, -DEEP, -A0), W(A0, 0.035, -A0), W(-A0, 0.035, -A0), Vector3.BACK)
		k.bx("n.lac", A0 - 0.006, 0.030, -A1, A0 + 0.006, 0.037, -A0, 0.0, "b")      # (the joint of two of its stones)
		k.pop()
	k.flat("ct.nich", rect(-A0, -A0, A0, A0), -DEEP)
	for j in 9:
		var x := -0.60 + 0.15 * j
		k.bx("n.iron", x - 0.017, -0.045, -A0 - 0.02, x + 0.017, 0.028, A0 + 0.02, 0.004, "ns")
	for zz: float in [-0.30, 0.30]:
		k.bx("n.iron", -A0 - 0.02, -0.075, zz - 0.022, A0 + 0.02, -0.040, zz + 0.022, 0.004, "ew")
	k.put(P.pair(k, 3), k.at(W(0.24, 0.036, -1.04), 0.16))
	k.pop()
	z.call("omni", W(GRATE.x, Y + 0.42, GRATE.y), Color(1.0, 0.33, 0.10), 1.7, 4.4, {"fog": 0.5, "spec": 0.0, "att": 1.1})
	P.steam(z, "ForgeSmoke", W(GRATE.x, Y + 0.03, GRATE.y), 1.0, 3.6, {"tint": W(0.36, 0.36, 0.40), "under": W(1.0, 0.36, 0.12), "energy": 0.5, "opacity": 0.32, "speed": 0.5})


# ------------------------------------------------------------------ the wheel in the ground
## eight spokes of pale stone from the nave to the rim; the ninth is a sword of iron, its point to the temple, between two of them. All of it lies flush, but for
## the five millimetres by which stone wears faster than bronze
static func _wheel(k: Kit) -> void:
	var c := C.WHEEL
	var R := C.WHEEL_R
	var y := Y + 0.005
	var ring := func(key: String, r0: float, r1: float, up: float) -> void:
		k.band(key, C.circle(r1, 72, c), C.circle(r0, 72, c), y + up)
	ring.call("ct.pale", R - 0.52, R, 0.0)
	ring.call("n.giltb", R - 0.565, R - 0.52, 0.002)
	ring.call("n.giltb", R, R + 0.045, 0.002)
	ring.call("ct.pale", 0.44, 0.82, 0.0)
	ring.call("n.giltb", 0.82, 0.86, 0.002)
	ring.call("n.giltb", 0.40, 0.44, 0.002)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var u := V(cos(a), sin(a))
		var q := V(-u.y, u.x)
		var lie := func(key: String, r0: float, r1: float, w0: float, w1: float, off: float, up: float) -> void:
			var p0 := c + u * r0
			var p1 := c + u * r1
			k.flat(key, PackedVector2Array([p0 + q * (off - w0), p1 + q * (off - w1), p1 + q * (off + w1), p0 + q * (off + w0)]), y + up)
		lie.call("ct.pale", 0.84, R - 0.55, 0.135, 0.185, 0.0, 0.0)
		for s: float in [-1.0, 1.0]:
			var p0 := c + u * 0.86 + q * s * 0.150
			var p1 := c + u * (R - 0.56) + q * s * 0.200
			k.flat("n.giltb", PackedVector2Array([p0 - q * 0.013, p1 - q * 0.013, p1 + q * 0.013, p0 + q * 0.013]), y + 0.002)
		# a stud in the rim where each of them ends
		var b := C.circle(0.13, 14, c + u * (R - 0.26))
		k.flat("n.gilt2", b, y + 0.004)
	# the sword
	var iron := func(key: String, pts: Array, up: float) -> void:
		var q := PackedVector2Array()
		for p: Vector2 in pts:
			q.append(c + p)
		k.flat(key, q, y + up)
	iron.call("n.giltb", [V(-0.150, 0.2), V(-0.128, -4.70), V(0.0, -5.62), V(0.128, -4.70), V(0.150, 0.2)], 0.006)
	iron.call("n.iron2", [V(-0.120, 0.2), V(-0.100, -4.68), V(0.0, -5.48), V(0.100, -4.68), V(0.120, 0.2)], 0.008)
	iron.call("n.blade2", [V(-0.022, 0.1), V(-0.016, -4.80), V(0.0, -5.20), V(0.016, -4.80), V(0.022, 0.1)], 0.010)
	iron.call("n.gilt2", [V(-0.46, 0.20), V(-0.40, 0.12), V(0.40, 0.12), V(0.46, 0.20), V(0.40, 0.31), V(-0.40, 0.31)], 0.010)
	iron.call("n.iron", [V(-0.055, 0.31), V(0.055, 0.31), V(0.055, 1.08), V(-0.055, 1.08)], 0.008)
	k.flat("n.gilt2", C.circle(0.105, 12, c + V(0, 1.16)), y + 0.010)


# ------------------------------------------------------------------ the quarters' front, to the west
static func _quarters(z: Node3D, k: Kit, m: RefCounted) -> void:
	k.push(C.west(true))      # (x: metres north of the court's south edge)
	C.front(k, 0.0, -FOOT, 7.25, [{"x": -C.CHANT, "w": 2.2, "h": 3.2}, {"x": -C.COMB, "w": 1.6, "h": 2.6}], {"t": 0.35, "foot": 1.05})
	O.eave(k, PackedVector2Array([V(0.0, 0.0), V(24.9, 0.0)]), 3.92, 0.44, {"at": V(12, 50), "boss": 0.0, "gap": 0.9, "far": 60.0})
	# the chant hall: its door, a curtain of felt on either side of it, windows with somebody's red behind a few
	k.push(k.at(W(-C.CHANT, 0, 0)))
	O.frame(k, 2.2, 3.2, {"hue": "crimson", "out": 0.44, "cloth": false})
	k.pop()
	for q: Array in [[2.2, 1.45, true], [4.9, 1.45, false], [21.0, 1.45, false], [23.4, 1.45, true]]:
		k.put(Roof.slit(k, "crimson", 0.74, 1.35, q[2]), k.at(W(q[0], q[1], 0)))
	for x: float in [7.6, 18.4]:
		k.put(C.felt(k, 2.3, 2.5), k.at(W(x, 3.72, 0.10)))
	for j in 8:
		k.put(Roof.slit(k, "crimson", 0.74, 1.35, j in [1, 2, 6]), k.at(W(1.9 + 3.05 * j, 4.95, 0)))
	# a pilaster between the hall and the Comb, and the Comb: twenty-seven who sleep in rows, three of them with a light
	k.taper("n.cut", rect(24.9, -0.05, 26.1, 0.62), 0.0, rect(25.0, -0.05, 26.0, 0.30), 7.25, {"top": false})
	k.bx("n.giltb", 24.93, 1.30, 0.0, 26.07, 1.335, 0.58, 0.0, "nb")
	C.pier_body(k, 25.5, 0.60, 0.62, 0.50, 0.30, 7.25)
	k.push(k.at(W(-C.COMB, 0, 0)))
	O.frame(k, 1.6, 2.6, {"hue": "none", "out": 0.36, "cloth": false})
	k.pop()
	for r in 3:
		for j in 7:
			var x := 27.0 + 1.36 * j + (0.0 if r % 2 == 0 else 0.3)
			var y: float = [1.55, 4.0, 5.62][r]
			if x > 36.1 or r == 0 and absf(x + C.COMB) < 1.9:
				continue
			k.put(Roof.slit(k, "crimson", 0.40, 0.62, (r * 7 + j) in [5, 9, 17]), k.at(W(x, y, 0)))
	# a stone bench along the foot, worn by those who wait to be called in
	for q: Array in [[14.9, 20.2], [1.0, 6.0]]:
		k.sb("n.bas.b", q[0], 0.36, 0.20, q[1], 0.46, 0.72, 0.02, "")
		for x: float in [float(q[0]) + 0.4, float(q[1]) - 0.4]:
			k.bx("n.bas", x - 0.18, 0.0, 0.22, x + 0.18, 0.36, 0.64, 0.015, "tb")
	k.put(C.lant(k, 0.12), k.at(W(-C.CHANT - 1.55, 3.05, 0.62)))
	k.put(C.lant(k, 0.12), k.at(W(-C.CHANT + 1.55, 3.05, 0.62)))
	for s: float in [-1.0, 1.0]:
		k.tube("n.iron", PackedVector3Array([W(-C.CHANT + s * 1.55, 2.95, 0.0), W(-C.CHANT + s * 1.55, 3.09, 0.34), W(-C.CHANT + s * 1.55, 3.05, 0.64)]), 0.016, 5, true)
	k.pop()
	P.gates(z, "ct_chant", Transform3D(Basis(Vector3.UP, -PI * 0.5), W(-28.17, Y, C.CHANT)), 2.2, 3.2, {"near": 3.0, "full": 1.45, "speed": 0.9})
	P.gates(z, "ct_comb", Transform3D(Basis(Vector3.UP, -PI * 0.5), W(-28.17, Y, C.COMB)), 1.6, 2.6, {"near": 2.8, "full": 1.45})


# ------------------------------------------------------------------ the dojo's front, to the east
static func _dojo(z: Node3D, k: Kit, m: RefCounted) -> void:
	k.push(C.east(true))      # (x: the zone's z)
	C.front(k, FOOT, 0.0, 7.25, [{"x": C.DOJO, "w": 2.6, "h": 3.4}], {"t": 0.35, "foot": 1.05})
	k.push(k.at(W(C.DOJO, 0, 0)))
	O.frame(k, 2.6, 3.4, {"hue": "violet", "out": 0.46, "cloth": false})
	k.put(Crag.weathered(k, m, Masks.mask(k, m, "flatterer", 0.66, {"iron": true, "lod": 3})), k.at(W(0, 4.95, 0.09)))
	k.pop()
	# windows high up only: what is learnt in there is not to be watched
	for j in 8:
		var x := -34.4 + 3.55 * j
		if absf(x - C.DOJO) > 2.6:
			k.put(Roof.slit(k, "crimson", 0.74, 1.35, j in [0, 3, 4]), k.at(W(x, 4.95, 0)))
	k.put(Roof.slit(k, "crimson", 0.74, 1.35, true), k.at(W(-1.9, 4.95, 0)))
	# five piers, and between them black felt on poles, a wheel on each: the ninth pair of eyes nobody sees
	for x: float in [-36.0, -28.3, -20.6, -12.9]:
		k.taper("n.cut", rect(x - 0.52, -0.05, x + 0.52, 0.58), 0.0, rect(x - 0.44, -0.05, x + 0.44, 0.26), 7.25, {"top": false})
		k.bx("n.giltb", x - 0.505, 1.30, 0.0, x + 0.505, 1.335, 0.545, 0.0, "nb")
		C.pier_body(k, x, 0.52, 0.58, 0.44, 0.26, 7.25)
	for x: float in [-32.15, -16.75]:
		k.put(C.felt(k, 2.6, 2.7), k.at(W(x, 3.95, 0.10)))
	# a rack that is left out for whoever comes early, and three men of straw
	k.push(k.at(W(-24.4, 0, 0.55)))
	A.rack(k, 2.6, [A.staff(k), A.staff(k), A.spear(k), A.axe(k), A.staff(k), A.sabre(k), A.sabre(k), A.mace(k)], {"n": 9, "solid": true})
	k.pop()
	k.pop()
	for q: Array in [[24.4, -17.2, 1.9], [23.1, -19.3, 1.4], [24.6, -14.2, 2.2]]:
		k.put(A.dummy(k), k.at(W(q[0], Y, q[1]), -float(q[2])))
	for s: float in [-1.0, 1.0]:
		k.push(C.east(true))
		k.tube("n.iron", PackedVector3Array([W(C.DOJO + s * 1.85, 3.05, 0.0), W(C.DOJO + s * 1.85, 3.19, 0.34), W(C.DOJO + s * 1.85, 3.15, 0.64)]), 0.016, 5, true)
		k.put(C.lant(k, 0.12), k.at(W(C.DOJO + s * 1.85, 3.15, 0.62)))
		k.pop()
	P.gates(z, "ct_dojo", Transform3D(Basis(Vector3.UP, PI * 0.5), W(28.17, Y, C.DOJO)), 2.6, 3.4, {"near": 3.2, "full": 1.42, "speed": 0.9, "hue": "violet"})


# ------------------------------------------------------------------ the terrace the temple stands on
static func _terrace(k: Kit) -> void:
	for s: float in [-1.0, 1.0]:
		k.push(k.at(W(0, Y, FOOT)))
		k.wall("n.stone", V(minf(s * 8.0, s * 28.0), 0), V(maxf(s * 8.0, s * 28.0), 0), 0.30, 0.0, 5.0, [], {"at": V(s * 18.0, 10)})
		k.taper("n.bas", rect(minf(s * 8.0, s * 28.0), -0.02, maxf(s * 8.0, s * 28.0), 0.30), 0.0, rect(minf(s * 8.0, s * 28.0), -0.02, maxf(s * 8.0, s * 28.0), 0.18), 0.80, {"top": false})
		k.bx("n.bas.b", minf(s * 8.0, s * 28.0), 0.80, 0.0, maxf(s * 8.0, s * 28.0), 0.90, 0.22, 0.012, "nbew")
		for x: float in [8.62, 14.95, 21.3, 27.45]:
			k.taper("n.cut", rect(s * x - 0.60, -0.05, s * x + 0.60, 0.78), 0.0, rect(s * x - 0.50, -0.05, s * x + 0.50, 0.46), 4.28, {"top": false})
			k.bx("n.giltb", s * x - 0.585, 1.02, 0.0, s * x + 0.585, 1.055, 0.72, 0.0, "nb")
			C.pier_body(k, s * x, 0.60, 0.78, 0.50, 0.46, 4.28)
		for q: Array in [[9.16, 14.41], [15.49, 20.76], [21.84, 26.91]]:
			for r in 2:
				C.niches(k, minf(s * q[0], s * q[1]), maxf(s * q[0], s * q[1]), 1.16 + 1.42 * r, int(q[0]) + r * 7 + (0 if s > 0.0 else 50), 0.34 if r == 0 else 0.22)
		O.eave(k, PackedVector2Array([V(minf(s * 8.0, s * 28.0), 0.0), V(maxf(s * 8.0, s * 28.0), 0.0)]), 4.20, 0.78, {"at": V(s * 18.0, 50.0), "boss": 1.25, "gap": 1.6, "far": 70.0})
		O.eave_end(k, W(s * 8.0, 4.20, 0.0), Vector3(-s, 0, 0), 0.78)      # (from the steps one looked into the end of it)
		k.sol_box(minf(s * 8.0, s * 28.2), 0.0, -0.6, maxf(s * 8.0, s * 28.2), 5.0, 0.34)
		k.pop()
		# its flank beside the steps
		k.sol_box(minf(s * 8.0, s * 8.6), Y, -46.0, maxf(s * 8.0, s * 8.6), TOP - 0.06, FOOT)
		k.quad("n.stone", W(s * 8.0, Y, FOOT if s < 0.0 else -45.8), W(s * 8.0, Y, -45.8 if s < 0.0 else FOOT), W(s * 8.0, TOP, -45.8 if s < 0.0 else FOOT), W(s * 8.0, TOP, FOOT if s < 0.0 else -45.8), W(-s, 0, 0))


## thirty steps, twelve metres wide, between two cheeks that go up in three great blocks: a lion on the first, a lamp on the second, on the third the braziers
## of the porch (the shell's)
static func _steps(k: Kit, m: RefCounted) -> void:
	k.stair("n.bas", 0.0, Y, -36.0, 12.0, 5.0 / 30.0, 0.30, 30, {"nose": "n.bas.b"})
	k.flat("f.nflag", rect(-8.0, -45.8, 8.0, -44.94), TOP + 0.002)
	k.sol_floor(rect(-8.0, -46.1, 8.0, -44.9), TOP, 0.4)
	for s: float in [-1.0, 1.0]:
		var x0 := minf(s * 6.0, s * 8.0)
		var x1 := maxf(s * 6.0, s * 8.0)
		for q: Array in [[-39.62, -35.70, 8.72], [-42.92, -39.62, 10.38], [-45.8, -42.92, TOP]]:
			var top: float = q[2]
			var last := top == TOP
			k.bx("n.cut", x0, Y, q[0], x1, top - (0.0 if last else 0.10), q[1], 0.02, "b")
			if last:
				k.flat("f.nflag", rect(x0, q[0], x1, q[1]), TOP + 0.002)
				k.bx("n.bas.b", x0 - 0.04, TOP - 0.12, q[1], x1 + 0.04, TOP + 0.004, float(q[1]) + 0.05, 0.01, "")
			else:
				k.bx("n.bas.b", x0 - 0.05, top - 0.10, float(q[0]) + 0.001, x1 + 0.05, top, float(q[1]) + 0.05, 0.015)
			k.bx("n.giltb", x0 - 0.012, top - 0.36, q[1] - 0.2, x1 + 0.012, top - 0.325, float(q[1]) + 0.012, 0.0, "n")
			k.sol_box(x0, Y - 0.2, q[0], x1, top if last else top + 2.4, q[1])      # (nobody climbs about on the lower two)
			if last:      # and where it breaks off, a kerb of black stone
				k.bx("n.cut", x0 + 0.03, TOP, float(q[1]) - 0.24, x1 - 0.03, TOP + 0.46, float(q[1]) - 0.02, 0.02, "b")
				k.bx("n.bas.b", x0, TOP + 0.46, float(q[1]) - 0.27, x1, TOP + 0.55, float(q[1]) + 0.01, 0.015, "")
				k.sol_box(x0, TOP, float(q[1]) - 0.26, x1, TOP + 1.0, float(q[1]))
			# a panel of the house's niches in the face that looks into the court
			k.quad("n.nich", W(x0 + 0.25, maxf(Y + 0.35, top - 1.40), float(q[1]) + 0.004), W(x1 - 0.25, maxf(Y + 0.35, top - 1.40), float(q[1]) + 0.004), W(x1 - 0.25, top - 0.45, float(q[1]) + 0.004), W(x0 + 0.25, top - 0.45, float(q[1]) + 0.004), Vector3.BACK)
		k.put(C.lion(k), S.at(W(s * 7.0, 8.72, -36.75), -s * 0.12, 1.9))
		k.sol_box(x0 + 0.2, 8.6, -38.6, x1 - 0.2, 10.9, -35.9)
		k.put(O.stonelamp(k, "p.lant.out"), k.at(W(s * 7.0, 10.38, -41.2)))
		C.heap(k, "n.snow", W(s * 7.5, 8.70, -38.95), 0.55, 0.5, 0.16, 2)
		C.heap(k, "n.snow", W(s * 6.6, 10.36, -42.45), 0.50, 0.36, 0.13, 6)
	for j in 30:      # snow in the corners of the steps
		for s: float in [-1.0, 1.0]:
			if C.h1(j, 91 + int(s)) > 0.35:
				k.put((load("res://black_ninth/bn_court_low.gd") as Script).call("_wedge", k, -s, int(C.h1(j, 99 + int(s)) * 3.0)), Transform3D(Basis.IDENTITY.scaled(W(0.45 + 1.1 * C.h1(j, 95 + int(s)), 0.7 + 0.8 * C.h1(j, 97 + int(s)), 1.0)), W(s * 5.99, Y + 5.0 / 30.0 * (j + 1), -36.0 - 0.30 * j - 0.29)))


# ------------------------------------------------------------------ the mast, and what grows here
static func _mast(z: Node3D, k: Kit, m: RefCounted) -> void:
	k.push(k.at(W(MAST.x, Y, MAST.y)))
	for q: Array in [[1.35, 0.0, 0.26], [1.02, 0.26, 0.52], [0.70, 0.52, 0.80]]:
		k.prism("n.cut", Kit.cruci(q[0], q[0], 1, 0.16), q[1], float(q[2]) - 0.05, {"top": false})
		k.prism("n.bas.b", Kit.cruci(float(q[0]) + 0.03, float(q[0]) + 0.03, 1, 0.16), float(q[2]) - 0.05, q[2], {"top": true, "bot": true})
	k.sol_box(-1.35, 0, -1.35, 1.35, 0.52, 1.35)
	k.sol_cyl(W(0, 0, 0), 0.70, 3.0)
	k.taper("n.lac", Kit.cruci(0.30, 0.30, 1, 0.07), 0.80, Kit.cruci(0.24, 0.24, 1, 0.06), 2.10, {"top": true})
	k.lathe("n.lacr", PackedVector2Array([V(0.155, 0.8), V(0.135, 6.0), V(0.085, 12.4)]), 14)
	for y: float in [2.16, 2.9, 4.5, 6.1, 7.7, 9.3, 10.9, 12.1]:
		var r := lerpf(0.155, 0.085, clampf((y - 0.8) / 11.6, 0.0, 1.0)) + 0.008
		k.lathe("n.iron2" if y > 2.5 else "n.gilt2", PackedVector2Array([V(r - 0.01, y - 0.05), V(r + 0.008, y - 0.04), V(r + 0.008, y + 0.04), V(r - 0.01, y + 0.05)]), 14)
	k.lathe("n.gilt2", PackedVector2Array([V(0.09, 12.4), V(0.19, 12.45), V(0.21, 12.52), V(0.10, 12.62), V(0.14, 12.78), V(0.10, 12.95), V(0.03, 13.05), V(0.0, 13.45)]), 14)
	k.lathe("c.crimson", PackedVector2Array([V(0.245, 12.03), V(0.26, 12.05), V(0.235, 12.30), V(0.20, 12.46)]), 18)
	# one length of black down the whole of it
	var key := BnMats.variant(m, "h.black", "h.mast", {"size": V(1.15, 9.2), "sway": 0.16})
	var rows: Array = []
	for r in 15:
		var t := r / 14.0
		var row := PackedVector3Array()
		for c in 7:
			var u := c / 6.0
			row.append(W(0.12 + 1.15 * u, 11.7 - 9.2 * t - 0.10 * u * u, 0.16 * u * sin(t * 9.0 + u * 2.2) + 0.10 * u * u))
		rows.append(row)
	O.cloth(k, key, rows)
	k.pop()
	# three ropes hold it, and two lines of flags the wind cannot read
	for q: Array in [[-14.1, -2.0], [-7.5, -5.4], [-6.1, -1.2]]:
		k.tube("n.ropek", PackedVector3Array([W(MAST.x, Y + 7.7, MAST.y), W(q[0], Y + 0.12, q[1])]), 0.013, 4)
		k.push(k.at(W(q[0], Y, q[1])))
		k.taper("n.bas", rect(-0.17, -0.17, 0.17, 0.17), 0.0, rect(-0.11, -0.11, 0.11, 0.11), 0.24)
		k.pop()
	O.flags(k, W(MAST.x, Y + 11.9, MAST.y), W(-27.9, Y + 6.9, -23.5), 1.6, {"w": 0.52, "h": 0.44})
	O.flags(k, W(MAST.x, Y + 11.9, MAST.y), W(-27.9, Y + 6.9, -2.0), 1.4, {"w": 0.52, "h": 0.44})


static func _larches(k: Kit) -> void:
	for j in 2:
		var p: Vector2 = C.LARCH[j]
		var hw: float = [0.95, 1.10][j]
		k.push(k.at(W(p.x, Y, p.y)))
		k.band("n.bas.b", rect(-hw - 0.22, -hw - 0.22, hw + 0.22, hw + 0.22), rect(-hw, -hw, hw, hw), 0.10)
		k.prism("n.bas", rect(-hw - 0.22, -hw - 0.22, hw + 0.22, hw + 0.22), 0.0, 0.10, {"top": false})
		k.prism("n.bas", rect(-hw, -hw, hw, hw), 0.0, 0.10, {"top": false, "in": true})
		k.flat("ct.needles", rect(-hw, -hw, hw, hw), 0.05)
		k.sol_box(-hw - 0.22, 0, -hw - 0.22, hw + 0.22, 0.10, hw + 0.22)
		k.put(C.larch(k, [9.4, 10.8][j], j + 3), k.at(W(0, 0.03, 0), j * 1.7))
		k.sol_cyl(W(0, 0, 0), 0.28, 3.0)
		k.pop()
	# what one of them let fall is swept into an arc; the broom leans on the tree, and he will be back
	windrow(k, V(C.SWEPT.x, C.SWEPT.y), C.SWEPT.z + 0.15, atan2(C.SWEPT_TO.y, C.SWEPT_TO.x) - C.SWEPT_TO.z, atan2(C.SWEPT_TO.y, C.SWEPT_TO.x) + C.SWEPT_TO.z * 0.62, 0.62, 0.15)
	var b := W(C.LARCH[0].x + 0.52, Y + 0.10, C.LARCH[0].y + 0.66)
	var lean := (W(C.LARCH[0].x + 0.05, Y + 1.58, C.LARCH[0].y + 0.17) - b).normalized()
	k.put(P.broom(k), Transform3D(Basis(Quaternion(Vector3.UP, lean)), b))
	# and his dustpan, with what he has found among the needles: nine, and they are not the tree's
	k.push(k.at(W(C.LARCH[0].x + 1.62, Y, C.LARCH[0].y + 1.18), 0.7))
	_dustpan(k)
	k.pop()


## needles pushed together along an arc (its middle c, radius r, from the angle a0 to a1; w wide, h high)
static func windrow(k: Kit, c: Vector2, r: float, a0: float, a1: float, w: float, h: float) -> void:
	var n := maxi(8, int(absf(a1 - a0) * r / 0.22))
	var rows: Array = []
	for q in 7:
		var t := q / 6.0 - 0.5
		var row := PackedVector3Array()
		for j in n + 1:
			var u := float(j) / n
			var a := lerpf(a0, a1, u)
			var g := pow(maxf(sin(PI * u), 0.0), 0.4) * (0.8 + 0.35 * sin(u * 23.0) * sin(u * 7.0 + 1.0))
			var rr := r + t * w * (0.75 + 0.35 * sin(u * 31.0 + 0.5)) * (0.4 + 0.6 * g) + 0.05 * sin(u * 17.0)
			row.append(W(c.x + cos(a) * rr, Y - 0.012 + h * g * pow(maxf(cos(t * PI), 0.0), 0.8) * (1.0 + 0.22 * sin(u * 57.0 + q)), c.y + sin(a) * rr))
		rows.append(row)
	k.sheet("ct.needles", rows, false, 1.0)


static func _dustpan(k: Kit) -> void:
	k.bx("n.plank", -0.17, 0.004, -0.15, 0.17, 0.016, 0.15, 0.002)
	k.bx("n.plank", -0.17, 0.016, -0.15, 0.17, 0.075, -0.135, 0.002, "b")
	for s: float in [-1.0, 1.0]:
		k.taper("n.plank", rect(s * 0.17 - 0.007, -0.15, s * 0.17 + 0.007, 0.15), 0.004, rect(s * 0.17 - 0.007, -0.15, s * 0.17 + 0.007, -0.02), 0.075)
	k.tube("n.plank", PackedVector3Array([W(0, 0.05, -0.14), W(0, 0.10, -0.36)]), 0.013, 7, true)
	for j in 9:
		if j == 6:      # (the seventh can be taken: LIES)
			continue
		var a := 0.5 * (C.h1(j, 3) - 0.5)
		var p := W(-0.125 + 0.031 * j, 0.020 + 0.002 * (j % 2), 0.02 + 0.03 * (C.h1(j, 5) - 0.5))
		var d := W(sin(a), 0, cos(a)) * 0.055
		k.tube("n.iron", PackedVector3Array([p - d, p, p + d]), PackedFloat32Array([0.0022, 0.0018, 0.0004]), 4)
		k.ball("n.lacr", p - d, 0.0042, 6)


# ------------------------------------------------------------------ its lamps
static func lamps(z: Node3D) -> void:
	for j in PAIRS.size():
		for s: float in [-1.0, 1.0]:
			z.call("omni", W(s * LANES, Y + 1.36, PAIRS[j]), RED, 1.7, 6.5, {"spec": 0.5, "fog": 0.5, "far": 90.0})
	for s: float in [-1.0, 1.0]:      # the small lights in the terrace, all of them together; the lamps on the second blocks are the porch's fires' by now
		z.call("omni", W(s * 17.6, Y + 2.5, FOOT + 1.7), Color(1.0, 0.56, 0.26), 1.1, 8.5, {"spec": 0.0, "fog": 0.2, "far": 80.0})
	z.call("omni", W(-27.0, Y + 2.8, C.CHANT), RED, 1.7, 7.0, {"spec": 0.3, "fog": 0.4, "far": 75.0})
	z.call("omni", W(27.0, Y + 2.9, C.DOJO), RED, 1.7, 7.0, {"spec": 0.3, "fog": 0.4, "far": 75.0})
