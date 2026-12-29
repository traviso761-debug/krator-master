extends RefCounted
## THE GATE OF LEFT HANDS from within (zone court, bn_z_court.gd; PLAN.md, section 3.1): a passage of ten metres, dark, between a wheel as high as two men and
## the window of a clerk. Whatever can be taken hold of is on the left. The wheel has eight handles: turned as one turns a wheel, soot comes down on one (T1);
## turned the house's way a bell answers, and somebody looks to see who that is. In the zone's axes: the passage x -2.6..2.6, z 34.9..45.1.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const A := preload("res://black_ninth/bn_arms.gd")
const B := preload("res://black_ninth/bn_beds.gd")
const C := preload("res://black_ninth/bn_court_bits.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const Crag := preload("res://black_ninth/bn_crag.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")

const H := 6.6
const RED := Color(1.0, 0.30, 0.16)
const OIL := Color(1.0, 0.70, 0.42)
const HUB := Vector2(-6.9, 40.0)          # the wheel's middle
const SEEN := Vector2(-0.85, 44.30)       # the lantern over the front leaves
const UNDER := Vector2(-4.35, 38.7)       # where one stands who turns it as one turns a wheel
const DAYS := ["mande", "tyusde", "vensde", "tarsde", "phiraide", "saarde", "sande"]


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return C.rect(x0, z0, x1, z1)


static func materials(m: RefCounted) -> void:
	BnMats.variant(m, "n.lime", "ct.ghost", {"tint": "7a625a"})      # (whitened over nine times, and still to be seen)
	BnMats.variant(m, "c.fur", "ct.hair", {"tint": "9a7c68", "gain": 1.5})      # (hair as the animal had it, brown, and every ninth lock dyed: black, and in the dark, it was a hole over the way in)
	BnMats.variant(m, "f.nflag", "f.gate", {"lib": "stone.basalt.polished", "tint": "efe5dc", "gain": 1.7, "rough_mul": 1.25, "rough_add": 0.06, "worn": PackedVector4Array([Vector4(HUB.x + 2.4, HUB.y, 0.7, 0.9), Vector4(HUB.x, HUB.y + 2.4, 0.7, 0.8), Vector4(HUB.x, HUB.y - 2.4, 0.7, 0.8), Vector4(HUB.x - 2.35, HUB.y, 0.6, 0.7),
		Vector4(HUB.x + 1.7, HUB.y + 1.7, 0.7, 0.9), Vector4(HUB.x + 1.7, HUB.y - 1.7, 0.7, 0.9), Vector4(HUB.x - 1.7, HUB.y + 1.7, 0.6, 0.7), Vector4(HUB.x - 1.7, HUB.y - 1.7, 0.6, 0.7), Vector4(4.9, 42.6, 0.5, 0.9), Vector4(3.6, 40.0, 0.6, 0.8),
		Vector4(6.4, 40.2, 0.9, 0.5), Vector4(8.6, 38.4, 0.9, 0.5), Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]), "worn_n": 12})
	for d: String in DAYS:
		BnMats.sign(m, d, V(0.44, 0.17), "wood")
	BnMats.page(m, "ctout", V(0.30, 0.40), 11, 41.0)
	BnMats.page(m, "ctback", V(0.30, 0.40), 7, 43.0)
	BnMats.page(m, "ctdrum", V(1.19, 0.66), 2, 47.0, {"on": "wood", "margin": 0.12})
	m.call("add", "ct.soot", {"mat": _soot_mat(), "gi": Color(0.01, 0.01, 0.01), "cast": false})


static func build(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	_way(z, k, m)
	_wheel_room(z, k, m)
	_clerk(z, k, m)


# ------------------------------------------------------------------ the passage
static func _way(z: Node3D, k: Kit, m: RefCounted) -> void:
	# west: open to the wheel over five metres; east: the clerk's window, his door, the board
	k.wall("n.wash", V(-2.6, 34.9), V(-2.6, 45.1), 0.8, 0.0, H, [{"s": 5.1, "w": 5.0, "h": 5.4, "nosill": true}], {"at": V(0, 40), "revkey": "n.bas.b", "back": true, "backkey": "n.wash"})
	if not k.has_part("blindclerk"):      # (what stands inside this wall for the two lamps on its two sides, so that neither lights the other's room: not to be seen)
		var bl := k.part("blindclerk", 0.0)
		for q: Array in [[34.06, 0.0, 39.38, H], [39.38, 2.32, 40.62, H], [40.62, 0.0, 41.83, H], [41.83, 0.0, 43.37, 1.04], [41.83, 2.18, 43.37, H], [43.37, 0.0, 45.94, H]]:
			bl.bx("n.tar", 2.9, q[1], q[0], 3.1, q[3], q[2], 0.0, "")
	k.stands("blindclerk")
	k.put("blindclerk", Transform3D.IDENTITY)
	k.wall("n.wash", V(2.6, 34.9), V(2.6, 45.1), 0.8, 0.0, H, [{"s": 5.1, "w": 1.2, "h": 2.3, "nosill": true}, {"s": 7.7, "w": 1.5, "h": 1.10, "y": 1.06}], {"at": V(0, 40), "revkey": "n.bas.b", "back": true, "backkey": "n.wash"})
	k.wall("n.wash", V(-2.6, 45.1), V(2.6, 45.1), 0.01, 0.0, H, [{"s": 2.6, "w": 3.6, "h": 5.2, "nosill": true}], {"at": V(0, 40), "revkey": "n.bas.b", "solid": false})
	k.sol_box(-2.7, 0.0, 45.1, -1.8, H, 45.9)
	k.sol_box(1.8, 0.0, 45.1, 2.7, H, 45.9)
	k.sol_box(-1.9, 5.2, 45.1, 1.9, H, 45.9)
	for s: float in [-1.0, 1.0]:      # (the reveals of the outer opening, out to where the shell's wall begins)
		k.quad("n.bas.b", W(s * 1.8, 0, 45.12 if s > 0.0 else 45.10), W(s * 1.8, 0, 45.10 if s > 0.0 else 45.12), W(s * 1.8, 5.2, 45.10 if s > 0.0 else 45.12), W(s * 1.8, 5.2, 45.12 if s > 0.0 else 45.10), W(-s, 0, 0))
	# a foot of black stone along it, worn grey at the height of a mule's load
	for q: Array in [[-2.6, 34.9, 37.5, 1.0], [-2.6, 42.5, 45.1, 1.0], [2.6, 34.9, 39.4, -1.0], [2.6, 40.6, 45.1, -1.0]]:
		k.bx("n.bas", minf(q[0], float(q[0]) + float(q[3]) * 0.10), 0.0, q[1], maxf(q[0], float(q[0]) + float(q[3]) * 0.10), 0.86, q[2], 0.02, "b")
		k.bx("n.bas.b", minf(q[0], float(q[0]) + float(q[3]) * 0.12), 0.86, q[1], maxf(q[0], float(q[0]) + float(q[3]) * 0.12), 0.93, q[2], 0.01, "")
	# seven beams, boards over them
	k.flat("n.tar", rect(-2.7, 34.8, 2.7, 45.9), H, false)
	for j in 7:
		O.beam(k, V(-2.62, 35.6 + 1.52 * j), V(2.62, 35.6 + 1.52 * j), H - 0.02, 0.42, 0.34, {"hue": "crimson", "bay": 2.6})
	# the arch to the wheel: two posts, a lintel with the wheel on it
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", -3.42, 0.0, 40.0 + s * 2.5 - 0.10, -2.52, 5.44, 40.0 + s * 2.5 + 0.10, 0.015, "tb")
		k.bx("n.giltb", -2.535, 0.93, 40.0 + s * 2.5 - 0.075, -2.505, 5.40, 40.0 + s * 2.5 - 0.045, 0.0, "tbw")
		k.bx("n.giltb", -2.535, 0.93, 40.0 + s * 2.5 + 0.045, -2.505, 5.40, 40.0 + s * 2.5 + 0.075, 0.0, "tbw")
	k.bx("n.lac", -3.42, 5.34, 37.42, -2.50, 5.66, 42.58, 0.015, "")
	k.bx("l.crimson", -2.502, 5.42, 37.6, -2.488, 5.58, 42.4, 0.0, "w")
	# yak hair, hung close on two poles: one goes in face first, and comes out so (the first a hand's breadth beyond where the leaves end when they stand open)
	for q: Array in [[43.42, 4.4, 2.75, 1], [35.35, 4.6, 2.55, 2]]:
		k.tube("n.lac", PackedVector3Array([W(-2.6, q[1], q[0]), W(2.6, q[1], q[0])]), 0.045, 8)
		k.put(C.strips(k, 3.5, q[2], q[3], "ct.hair", "c.crimson"), k.at(W(0, q[1], q[0])))
	_hands(k)
	_board(z, k, m)
	k.put(C.lant(k, 2.85, "p.oil"), k.at(W(0.5, H - 0.05, 37.12)))
	k.put(O.hexlamp(k, 0.90, 0.12, 0.27, "p.oil"), k.at(W(SEEN.x, H, SEEN.y)))      # (and a small one over the leaves, where they do not reach it: who comes in is looked at before he can see anything)
	# the bell-pull: on the left, as everything
	k.tube("n.ropek", PackedVector3Array([W(-2.44, H - 0.3, 44.35), W(-2.44, 1.62, 44.35)]), 0.012, 5)
	k.lathe_at("n.brz", V(-2.44, 44.35), PackedVector2Array([V(0.0, 1.38), V(0.030, 1.40), V(0.022, 1.50), V(0.034, 1.58), V(0.012, 1.64)]), 10)
	k.lathe_at("c.crimson", V(-2.44, 44.35), PackedVector2Array([V(0.0, 1.12), V(0.030, 1.14), V(0.020, 1.32), V(0.010, 1.39)]), 7)
	P.gates(z, "ct_out", Transform3D(Basis.IDENTITY, W(0, 0, 45.35)), 3.6, 5.2, {"near": 4.6, "speed": 0.62, "full": 1.40})
	# and on the left leaf, outside, a face that holds the ring in its teeth
	var q := Kit.new()
	q.put(Crag.weathered(q, m, Masks.mask(q, m, "reader", 0.44, {"iron": true, "lod": 3})), q.at(W(1.02, 1.62, 0.10)))
	var ring := PackedVector3Array()
	for j in 21:
		var a := TAU * j / 20.0
		ring.append(W(1.02 + sin(a) * 0.16, 1.30 + cos(a) * 0.16, 0.19 + 0.02 * cos(a)))
	q.tube("n.iron2", ring, 0.017, 7)
	var leaf := z.get_node_or_null("ct_outL")
	var n: Node3D = z.call("mover", "ct_knocker", q, Transform3D.IDENTITY)
	if leaf != null:
		n.get_parent().remove_child(n)
		leaf.add_child(n)


## the hands of everybody who came to stay, in lime and in soot; and one right one, whitened over nine times
static func _hands(k: Kit) -> void:
	for j in 66:
		var s := -1.0 if C.h1(j, 1) < 0.42 else 1.0
		var zz := 35.2 + 9.6 * C.h1(j, 2)
		if s < 0.0 and zz > 37.2 and zz < 42.8 or s > 0.0 and (absf(zz - 40.0) < 0.95 or absf(zz - 42.6) < 1.05 or zz < 39.1):
			continue
		var y := 1.10 + 1.25 * C.h1(j, 3)
		k.put(C.hand(k, "n.lime" if j % 5 else "n.tar"), Transform3D(Basis(Vector3.UP, PI * 0.5 * -s) * Basis(Vector3.BACK, 0.8 * (C.h1(j, 4) - 0.5)).scaled(Vector3.ONE * (0.86 + 0.3 * C.h1(j, 5))), W(s * 2.594, y, zz)))
	for j in 9:      # (a child's, all of one evening)
		k.put(C.hand(k), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.BACK, 0.7 * (C.h1(j, 14) - 0.5)).scaled(Vector3.ONE * 0.58), W(-2.594, 0.98 + 0.05 * (j % 3) + 0.10 * C.h1(j, 15), 43.0 + 0.115 * j)))
	k.put(C.hand(k, "ct.ghost", true), Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.BACK, -0.06).scaled(Vector3.ONE * 1.12), W(2.593, 1.62, 44.35)))


## the board of the week: a row for each day, a split tally for each who rides, a hand of bone for today (the hand is moved: meta "today")
static func _board(z: Node3D, k: Kit, m: RefCounted) -> void:
	k.push(k.at(W(2.6, 1.12, 37.05), -PI * 0.5))
	k.bx("n.lac", -1.55, -0.08, 0.0, 1.55, 1.78, 0.05, 0.01, "n")
	k.bx("n.giltb", -1.50, -0.03, 0.05, 1.50, -0.01, 0.056, 0.0, "n")
	k.bx("n.giltb", -1.50, 1.71, 0.05, 1.50, 1.73, 0.056, 0.0, "n")
	if not k.has_part("ct_rt"):
		var p := k.part("ct_rt", 30.0)
		p.bx("n.pale", -0.013, -0.15, 0.0, 0.011, -0.004, 0.012, 0.002)
		p.tube("n.iron", PackedVector3Array([W(0, 0, -0.004), W(0, 0.004, 0.022)]), 0.003, 4)
		p = k.part("ct_rk", 30.0)
		p.bx("n.tar", -0.013, -0.15, 0.0, 0.011, -0.004, 0.012, 0.002)
		p.tube("n.iron", PackedVector3Array([W(0, 0, -0.004), W(0, 0.004, 0.022)]), 0.003, 4)
		p = k.part("ct_rc", 30.0)
		p.bx("l.crimson", -0.013, -0.15, 0.0, 0.011, -0.004, 0.012, 0.002)
		p.tube("n.iron", PackedVector3Array([W(0, 0, -0.004), W(0, 0.004, 0.022)]), 0.003, 4)
	# who goes (crimson: riders; black: those one does not see; pale: guests), and at the right whoever is not back
	var row := [[["ct_rt", 6]], [["ct_rc", 12], ["ct_rk", 5]], [["ct_rk", 8]], [["ct_rk", 7], ["ct_rt", 3]], [["ct_rt", 14]], [["ct_rk", 3], ["ct_rc", 4]], [["ct_rc", 12], ["ct_rk", 6]]]
	for j in 7:
		var y := 1.50 - 0.235 * j
		k.panel(BnMats.sign(m, DAYS[j], V(0.44, 0.17), "wood"), W(-1.34, y - 0.035, 0.058), W(-0.90, y - 0.035, 0.058), W(-0.90, y + 0.135, 0.058), W(-1.34, y + 0.135, 0.058), Vector3.BACK, V(0, 1))
		var x := -0.74
		for q: Array in row[j]:
			for n in int(q[1]):
				k.put(q[0], Transform3D(Basis(Vector3.BACK, 0.16 * (C.h1(n, j) - 0.5)), W(x, y + 0.115, 0.05)))
				x += 0.085
			x += 0.06
		if j < 6:
			k.bx("n.giltb", -1.46, y - 0.066, 0.05, 1.46, y - 0.062, 0.053, 0.0, "n")
	k.pop()
	var h := Kit.new()
	h.put(C.hand(h, "n.bone"), Transform3D(Basis(Vector3.BACK, -PI * 0.5).scaled(Vector3.ONE * 0.62), W(0, 0, 0.006)))
	var n: Node3D = z.call("mover", "ct_today", h, Transform3D(Basis(Vector3.UP, -PI * 0.5), W(2.54, 1.12 + 1.55, 37.05 - 1.44)))
	z.set_meta("today", func(d: int) -> void:
		n.position.y = 1.12 + 1.55 - 0.235 * d)


# ------------------------------------------------------------------ the wheel
static func _drum() -> Kit:
	var q := Kit.new()
	var r := 1.52
	q.lathe("n.iron2", PackedVector2Array([V(0.0, 0.10), V(0.16, 0.10), V(0.16, 0.42), V(0.30, 0.46), V(0.30, 0.52)]), 16)
	q.lathe("l.crimson", PackedVector2Array([V(0.30, 0.50), V(0.86, 0.56), V(1.30, 0.74), V(r + 0.04, 0.98)]), 48)
	q.lathe("n.giltb", PackedVector2Array([V(r + 0.04, 0.98), V(r + 0.10, 1.00), V(r + 0.10, 1.00), V(r + 0.10, 1.06), V(r + 0.10, 1.06), V(r + 0.02, 1.09)]), 48)
	q.lathe("n.mantra", PackedVector2Array([V(r, 1.08), V(r, 4.06)]), 56)
	for y: float in [1.86, 2.60, 3.34]:
		q.lathe("n.gilt2", PackedVector2Array([V(r, y - 0.05), V(r + 0.035, y - 0.03), V(r + 0.035, y + 0.03), V(r, y + 0.05)]), 48)
	q.lathe("n.giltb", PackedVector2Array([V(r + 0.02, 4.04), V(r + 0.12, 4.08), V(r + 0.12, 4.08), V(r + 0.12, 4.16), V(r + 0.12, 4.16), V(r * 0.7, 4.34), V(0.34, 4.44), V(0.12, 4.60), V(0.12, 6.5)]), 48)
	# what is written on it, on plates of black lacquer: eight round it, three high
	for t in 3:
		var y0 := 1.125 + 0.74 * t + (0.0 if t == 0 else 0.04)
		var y1 := 1.80 + 0.74 * t
		for j in 8:
			if t == 0:
				q.push(Transform3D(Basis(Vector3.UP, -TAU * j / 8.0), Vector3.ZERO))
				q.bx("n.gilt2", r - 0.01, 1.08, -0.016, r + 0.020, 3.68, 0.016, 0.0, "tb")
				q.pop()
			for s in 6:
				var a0 := TAU * (j + s / 6.0) / 8.0
				var a1 := TAU * (j + (s + 1) / 6.0) / 8.0
				var d0 := W(cos(a0), 0, sin(a0))
				var d1 := W(cos(a1), 0, sin(a1))
				var R0 := r + 0.006
				q.panel("leaf.ctdrum", d1 * R0 + W(0, y0, 0), d0 * R0 + W(0, y0, 0), d0 * R0 + W(0, y1, 0), d1 * R0 + W(0, y1, 0), (d0 + d1).normalized(), V(1.0 - (s + 1) / 6.0, 1.0 - s / 6.0))
				if s < 5:      # (one plate, though it is laid in six pieces)
					q.pid -= 1
				var b: Variant = q.buf("leaf.ctdrum")
				var e: int = b.n.size()
				b.n[e - 4] = d1
				b.n[e - 3] = d0
				b.n[e - 2] = d0
				b.n[e - 1] = d1
	# a skirt of silk round its head, the wheel's colour
	var rows: Array = []
	for a in 5:
		var t := a / 4.0
		var row := PackedVector3Array()
		for c in 121:
			var an := TAU * (c % 120) / 120.0
			var rr := r + 0.135 + 0.03 * t + (0.012 + 0.022 * t) * sin(an * 40.0)
			row.append(W(cos(an) * rr, 4.10 - 0.42 * t, sin(an) * rr))
		rows.append(row)
	q.sheet("c.crimson", rows, true, 1.0, true)
	# eight handles on a hoop: the wood of them is pale where hands have been, and it is always the wrong side
	var hoop := PackedVector3Array()
	for j in 41:
		hoop.append(W(cos(TAU * j / 40.0) * (r + 0.24), 1.03, sin(TAU * j / 40.0) * (r + 0.24)))
	q.tube("n.iron", hoop, 0.020, 6)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var d := W(cos(a), 0, sin(a))
		q.tube("n.iron", PackedVector3Array([d * (r + 0.02) + W(0, 1.03, 0), d * (r + 0.30) + W(0, 1.03, 0)]), 0.017, 6)
		q.tube("n.pale", PackedVector3Array([d * (r + 0.30) + W(0, 0.90, 0), d * (r + 0.30) + W(0, 1.03, 0), d * (r + 0.30) + W(0, 1.16, 0)]), PackedFloat32Array([0.024, 0.029, 0.024]), 8, true)
	return q


static func _wheel_room(z: Node3D, k: Kit, m: RefCounted) -> void:
	var host: Node = z.get("host")
	k.flat("f.gate", rect(-10.45, 35.15, -2.6, 44.85), 0.0)
	k.sol_floor(rect(-10.6, 35.0, -2.5, 45.0), 0.0, 0.6)
	k.wall("n.wash", V(-10.4, 35.2), V(-10.4, 44.8), 0.4, 0.0, H, [], {"at": V(-7, 40)})
	k.wall("n.wash", V(-10.4, 35.2), V(-3.4, 35.2), 0.3, 0.0, H, [{"s": 5.75, "w": 0.26, "h": 0.12, "y": 1.60, "nosill": true}], {"at": V(-7, 40), "revkey": "n.iron"})
	k.wall("n.wash", V(-10.4, 44.8), V(-3.4, 44.8), 0.3, 0.0, H, [], {"at": V(-7, 40)})
	k.flat("n.tar", rect(-10.6, 35.0, -3.2, 45.0), H, false)
	for j in 4:
		O.beam(k, V(-10.4, 36.4 + 2.4 * j), V(-3.4, 36.4 + 2.4 * j), H - 0.02, 0.44, 0.34, {"hue": "crimson", "bay": 2.4})
	k.bx("n.bas", -10.4, 0.0, 35.2, -10.28, 0.93, 44.8, 0.02, "b")
	k.bx("n.bas", -10.4, 0.0, 35.2, -3.4, 0.93, 35.32, 0.02, "b")
	k.bx("n.bas", -10.4, 0.0, 44.68, -3.4, 0.93, 44.8, 0.02, "b")
	k.bx("n.giltb", -10.4, 0.93, 35.2, -10.27, 0.96, 44.8, 0.0, "")
	k.bx("n.giltb", -10.4, 0.93, 35.2, -3.4, 0.96, 35.33, 0.0, "")
	k.bx("n.giltb", -10.4, 0.93, 44.67, -3.4, 0.96, 44.8, 0.0, "")
	# its bed: a stone with a pan of iron, and a rim one does not get one's feet under
	k.lathe_at("n.bas.b", HUB, PackedVector2Array([V(1.30, 0.0), V(1.30, 0.12), V(1.22, 0.16), V(0.46, 0.16), V(0.40, 0.12), V(0.0, 0.12)]), 32)
	k.lathe_at("n.iron2", HUB, PackedVector2Array([V(0.40, 0.12), V(0.36, 0.28), V(0.24, 0.32), V(0.0, 0.32)]), 20)
	k.sol_cyl(W(HUB.x, 0, HUB.y), 1.62, 4.4)
	var drum: Node3D = z.call("mover", "ct_drum", _drum(), Transform3D(Basis.IDENTITY, W(HUB.x, 0.0, HUB.y)))
	# butter lamps along the west wall, behind it: it stands black before them, and its rim burns
	k.bx("n.lac", -10.4, 1.30, 36.6, -10.10, 1.36, 43.4, 0.01, "w")
	k.push(k.at(W(-10.24, 1.36, 40.0), PI * 0.5))
	O.butter_rows(k, 6.4, 2, 24)
	k.pop()
	k.put(B.low(k, "p.oil", 0.62, 0.125), k.at(W(-4.05, 0, 36.0), 0.3))      # (and one at its foot, for the letters)
	k.sol_cyl(W(-4.05, 0, 36.0), 0.15, 0.66)
	# T1: over the place where one stands to turn it the way one turns a wheel, a square in the boards that is blacker than the boards
	k.bx("n.iron", UNDER.x - 0.36, H - 0.10, UNDER.y - 0.36, UNDER.x + 0.36, H - 0.03, UNDER.y - 0.28, 0.0, "")
	k.bx("n.iron", UNDER.x - 0.36, H - 0.10, UNDER.y + 0.28, UNDER.x + 0.36, H - 0.03, UNDER.y + 0.36, 0.0, "")
	k.bx("n.iron", UNDER.x - 0.36, H - 0.10, UNDER.y - 0.28, UNDER.x - 0.28, H - 0.03, UNDER.y + 0.28, 0.0, "")
	k.bx("n.iron", UNDER.x + 0.28, H - 0.10, UNDER.y - 0.28, UNDER.x + 0.36, H - 0.03, UNDER.y + 0.28, 0.0, "")
	k.flat("ct.soot", rect(UNDER.x - 0.9, UNDER.y - 0.9, UNDER.x + 0.9, UNDER.y + 0.9), 0.006)      # (who came before)
	var st := {"w": 0.0, "to": 0.0, "eye": 0.0, "was": -1.0, "bell": 0.0}
	var mine := Kit.new()
	mine.flat("ct.soot", rect(-1.25, -1.25, 1.25, 1.25), 0.0)
	var pool: Node3D = z.call("mover", "ct_fallen", mine, Transform3D(Basis(Vector3.UP, 1.1), W(UNDER.x, 0.010, UNDER.y)))
	pool.visible = bool(host.call("has", "fell.soot"))
	# the hole somebody looks through: iron slides off it, and there is a light behind the eye
	k.quad("ct.pane", W(-4.80, 1.58, 34.98), W(-4.50, 1.58, 34.98), W(-4.50, 1.74, 34.98), W(-4.80, 1.74, 34.98), Vector3.BACK)
	k.ball("n.tooth", W(-4.665, 1.658, 35.00), 0.030, 12)
	k.lathe_z("n.brz", W(-4.665, 1.658, 35.030), 0.0125, 0.003, 10)
	k.lathe_z("n.tar", W(-4.665, 1.658, 35.033), 0.0060, 0.002, 8)
	for q: Array in [[-4.80, 1.565, -4.50, 1.585], [-4.80, 1.735, -4.50, 1.755]]:
		k.bx("n.iron2", q[0], q[1], 35.2, q[2], q[3], 35.235, 0.003, "n")
	var slide := Kit.new()
	slide.bx("n.iron", -0.155, -0.078, 0.0, 0.155, 0.078, 0.018, 0.004)
	slide.ball("n.gilt2", W(0.11, 0, 0.026), 0.012, 7)
	var lid: Node3D = z.call("mover", "ct_peep", slide, Transform3D(Basis.IDENTITY, W(-4.65, 1.66, 35.206)))
	var fall := _fall(z)
	z.call("tick", func(dt: float) -> void:
		if st["w"] == 0.0 and st["to"] == 0.0 and st["eye"] == 0.0 and st["was"] == 0.0:
			return
		st["w"] = move_toward(float(st["w"]), float(st["to"]), dt * (0.9 if float(st["to"]) != 0.0 else 0.16))
		if absf(float(st["w"])) >= absf(float(st["to"])) and st["to"] != 0.0:
			st["to"] = 0.0
		drum.rotate_y(float(st["w"]) * dt)
		if float(st["bell"]) > 0.0:
			st["bell"] = float(st["bell"]) - dt
			if float(st["bell"]) <= 0.0:
				host.call("sound", "bell", z.transform * W(-1.0, 4.0, 30.0), 0.9)
				st["eye"] = 6.5
		st["eye"] = maxf(0.0, float(st["eye"]) - dt)
		var open := 1.0 if float(st["eye"]) > 0.4 else 0.0
		lid.position.x = move_toward(lid.position.x, -4.65 + 0.31 * open, dt * 0.9)
		st["was"] = absf(lid.position.x + 4.65))
	z.call("use", W(HUB.x + 1.9, 1.05, 38.95), "Turn the wheel", func(_c: Dictionary) -> bool:
		st["to"] = -0.95      # (clockwise, seen from above: as everywhere else in the world)
		host.call("sound", "wheel", z.transform * W(HUB.x, 1.0, HUB.y), 0.8)
		if bool(host.call("has", "fell.soot")):
			host.call("toast", "The wheel", "It turns this way too. There is no more soot. There will be by the ninth.", 5.0)
			return true
		host.call("set_flag", "fell.soot")
		host.call("set_flag", "hands.soot")
		pool.visible = true
		for p: GPUParticles3D in fall:
			p.restart()
			p.emitting = true
		host.call("sound", "cloth", z.transform * W(UNDER.x, 2.0, UNDER.y), 0.9)
		host.call("sound", "laugh", z.transform * W(4.5, 1.6, 42.6), 0.8)
		host.call("toast", "The wheel", "One turns a wheel with the sun, everywhere in the world, and here the ceiling comes down on one: soot, a hatful, from every lamp in the house. It is in the eyes and on both hands.\n\nBehind a wall somebody laughs, and writes something down.", 8.0)
		return true, {"kind": "use", "reach": 2.0, "name": "The bright side of a handle", "sub": "With the sun, as everywhere", "round": [0.30, 0.30, 0.30]})
	z.call("use", W(HUB.x + 1.9, 1.05, 41.10), "Turn the wheel the other way", func(_c: Dictionary) -> bool:
		st["to"] = 0.95
		st["bell"] = 1.6
		host.call("sound", "wheel", z.transform * W(HUB.x, 1.0, HUB.y), 0.8)
		host.call("set_flag", "wheel.left")
		host.call("toast", "The wheel", "It goes more easily this way. Eight turns to a prayer, and inside the wall a bell says that somebody knows how.", 5.5)
		return true, {"kind": "use", "reach": 2.0, "name": "The dark side of a handle", "sub": "Against the sun, with the left hand", "round": [0.30, 0.30, 0.30]})
	z.call("use", W(-2.44, 1.45, 44.35), "Pull the bell", func(_c: Dictionary) -> bool:
		host.call("sound", "bell", z.transform * W(4.5, 3.0, 42.0), 0.6)
		host.call("toast", "The bell-pull", "Nobody comes. Whoever pulls it is inside already.", 4.0)
		return true, {"kind": "use", "reach": 1.8, "name": "A bell-pull", "round": [0.14, 0.45, 0.35]})


## what comes down: grains, and after them a cloud that takes its time
static func _fall(z: Node3D) -> Array:
	var out: Array = []
	for j in 2:
		var g := GPUParticles3D.new()
		g.name = "Soot%d" % j
		g.amount = [260, 26][j]
		g.lifetime = [1.25, 4.5][j]
		g.one_shot = true
		g.explosiveness = [0.55, 0.80][j]
		g.emitting = false
		g.position = W(UNDER.x, [H - 0.2, 2.2][j], UNDER.y)
		g.visibility_aabb = AABB(W(-3, -7, -3), W(6, 9, 6))
		var pm := ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = [W(0.28, 0.05, 0.28), W(0.35, 1.3, 0.35)][j]
		pm.direction = W(0, -1, 0)
		pm.spread = [6.0, 80.0][j]
		pm.initial_velocity_min = [1.5, 0.15][j]
		pm.initial_velocity_max = [3.5, 0.45][j]
		pm.gravity = [W(0, -7.0, 0), W(0, -0.12, 0)][j]
		pm.damping_min = [0.0, 0.15][j]
		pm.damping_max = [0.4, 0.3][j]
		pm.scale_min = [0.5, 0.8][j]
		pm.scale_max = [1.6, 1.8][j]
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.12, 0.6, 1.0])
		fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
		var ft := GradientTexture1D.new()
		ft.gradient = fade
		if j == 1:
			pm.color_ramp = ft
		g.process_material = pm
		var qm := QuadMesh.new()
		qm.size = [V(0.030, 0.045), V(0.75, 0.75)][j]
		var sm := StandardMaterial3D.new()
		sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		sm.billboard_keep_scale = true
		sm.vertex_color_use_as_albedo = true
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.albedo_color = [Color(0.010, 0.009, 0.010, 1.0), Color(0.020, 0.018, 0.020, 0.42)][j]
		sm.roughness = 1.0
		sm.metallic_specular = 0.0
		var soft := Gradient.new()
		soft.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		var tex := GradientTexture2D.new()
		tex.gradient = soft
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = V(0.5, 0.5)
		tex.fill_to = V(1.0, 0.5)
		tex.width = 64
		tex.height = 64
		sm.albedo_texture = tex
		qm.material = sm
		g.draw_pass_1 = qm
		g.layers = z.call("layers")
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(g)
		out.append(g)
	return out


## soot on a floor: black in the middle, thrown out in a star, a boot's edge here and there. UV: metres in the zone's axes
static func _soot_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;
varying vec3 at;
varying vec3 mid;
float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y); }
uniform vec2 c = vec2(-4.35, 38.7);
uniform vec2 c2 = vec2(0.0);
void fragment() {
	vec2 d = min(length(UV - c), length(UV - c2)) == length(UV - c) ? UV - c : UV - c2;
	float r = length(d);
	float a = atan(d.y, d.x);
	float ray = vn(vec2(a * 3.0, 2.0)) * 0.30 + vn(vec2(a * 9.0, 7.0)) * 0.22;
	float grain = vn(UV * 60.0) * 0.6 + vn(UV * 23.0) * 0.4;
	float k = smoothstep(0.62 + ray, 0.10, r + 0.12 * (vn(UV * 5.0) - 0.5));
	ALPHA = clamp(k * (0.45 + 0.9 * grain), 0.0, 0.94) * smoothstep(0.88, 0.70, r);
	ALBEDO = vec3(0.010, 0.009, 0.010);
	ROUGHNESS = 0.97;
	SPECULAR = 0.05;
}
"""
	var s := ShaderMaterial.new()
	s.shader = sh
	s.render_priority = -20
	return s


# ------------------------------------------------------------------ the clerk
static func _clerk(z: Node3D, k: Kit, m: RefCounted) -> void:
	var h := 3.4
	k.flat("f.gate", rect(2.6, 35.15, 3.4, 44.85), 0.0)
	k.flat("f.board", rect(3.4, 35.15, 10.45, 44.85), 0.0)
	k.sol_floor(rect(2.5, 35.0, 10.6, 45.0), 0.0, 0.6)
	k.wall("n.wash", V(10.4, 35.2), V(10.4, 44.8), 0.4, 0.0, h, [], {"at": V(7, 40)})
	k.wall("n.wash", V(3.4, 35.2), V(10.4, 35.2), 0.3, 0.0, h, [], {"at": V(7, 40)})
	k.wall("n.wash", V(3.4, 44.8), V(10.4, 44.8), 0.3, 0.0, h, [], {"at": V(7, 40)})
	k.flat("n.tar", rect(3.2, 35.0, 10.6, 45.0), h, false)
	for j in 5:
		k.bx("n.beam", 3.4, h - 0.26, 36.0 + 2.0 * j - 0.11, 10.4, h, 36.0 + 2.0 * j + 0.11, 0.012, "tew")
	P.gates(z, "ct_tally", Transform3D(Basis(Vector3.UP, -PI * 0.5), W(3.05, 0, 40.0)), 1.2, 2.3, {"one": true, "near": 1.9, "full": 1.45, "speed": 1.2})
	k.push(k.at(W(2.6, 0, 40.0), -PI * 0.5))
	O.frame(k, 1.2, 2.3, {"hue": "none", "out": 0.26, "hood": false})
	k.pop()
	# the window: bars, a board to lay one's things on, a small roof with the house's cloth
	k.push(k.at(W(2.6, 0, 42.6), -PI * 0.5))
	O.frame(k, 1.5, 1.10, {"hue": "crimson", "out": 0.26, "hood": true, "y": 1.06})
	k.pop()
	for j in 6:
		k.tube("n.iron", PackedVector3Array([W(2.98, 1.06, 41.85 + 0.2143 * (j + 1)), W(2.98, 2.16, 41.85 + 0.2143 * (j + 1))]), 0.012, 6)
	k.tube("n.iron", PackedVector3Array([W(2.98, 1.66, 41.85), W(2.98, 1.66, 43.35)]), 0.011, 6)
	k.bx("n.plank", 2.34, 1.02, 41.80, 4.22, 1.065, 43.40, 0.012, "")
	for s: float in [41.92, 43.28]:
		k.bx("n.lac", 2.42, 0.78, s - 0.03, 2.60, 1.02, s + 0.03, 0.0, "te")
	k.put(C.lant(k, 0.07, "p.oil"), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.55), W(3.24, 2.155, 42.6)))
	# his desk behind it: the book of who goes out, the other of who came back, a balance, ink for the left hand
	k.sb("n.lac", 3.42, 0.0, 41.42, 4.24, 1.02, 41.50, 0.01, "tb")
	k.sb("n.lac", 3.42, 0.0, 43.70, 4.24, 1.02, 43.78, 0.01, "tb")
	k.bx("n.plank", 3.40, 1.02, 41.36, 4.28, 1.066, 43.84, 0.012, "")
	k.sol_box(3.42, 0.90, 41.42, 4.28, 1.12, 43.78)
	k.push(k.at(W(3.86, 1.066, 42.30), PI * 0.5))
	R.open_book(k, 0.62, 0.42, "leaf.ctout", "leaf.ctback", "n.hide", 0.045)
	k.pop()
	k.push(k.at(W(3.70, 1.066, 43.36), PI * 0.5))
	_balance(k)
	k.pop()
	k.lathe_at("n.brz", V(3.98, 41.72), PackedVector2Array([V(0.036, 1.066), V(0.040, 1.09), V(0.030, 1.12), V(0.020, 1.125), V(0.0, 1.110)]), 12)
	k.put(C.stool(k, 0.72), k.at(W(4.78, 0, 42.5), 0.2))
	k.push(k.at(W(4.02, 1.066, 41.52), 0.3))
	O.light_butter(k, Vector3.ZERO, 0.0, 1.5)
	k.pop()
	# the halves of tallies: a wall of them, and a small board by itself for those that nobody has come to fit
	k.push(k.at(W(7.0, 0.92, 44.80), PI))
	R.tallies(k, 5.6, 1.92)
	k.pop()
	k.push(k.at(W(3.42, 1.20, 37.3), PI * 0.5))
	k.bx("n.bone", -0.62, 0.0, 0.0, 0.62, 0.52, 0.025, 0.006, "n")
	for j in 9:
		k.put("ct_rt", k.at(W(-0.48 + 0.12 * j, 0.34, 0.025)))
	k.pop()
	# what is taken off guests, each in its hole
	k.push(k.at(W(10.4, 0.42, 40.2), -PI * 0.5))
	_holes(z, k, m)
	k.pop()
	# their arms, on nine pegs
	k.push(k.at(W(6.3, 0, 35.2)))
	A.rack(k, 2.4, [A.sabre(k, false, "gold"), A.sword(k), A.bow(k), A.sabre(k, false, "crimson"), A.dagger(k), A.mace(k), A.sabre(k, true, "gold"), A.katar(k)], {"n": 9, "solid": true})
	k.pop()
	# a bed, since he is never relieved
	k.push(k.at(W(9.75, 0, 43.45), PI * 0.5))
	k.sb("n.plank", -0.98, 0.0, -0.40, 0.98, 0.34, 0.40, 0.012, "b")
	k.pop()
	C.heap(k, "c.wool", W(9.75, 0.33, 43.45), 0.36, 0.92, 0.13, 3)
	k.push(k.at(W(7.0, 0, 39.9), 0.0))
	_bundle(k)
	k.pop()
	k.put(P.hanglamp(k, 0.20, 0.85), k.at(W(7.0, h - 1.12, 39.9)))
	k.put(O.flame(k, 0.055, 0.13), k.at(W(7.0, h - 1.10, 39.9)))


## somebody's bundle, undone on a low table under the lamp and laid out in the order in which it goes into the book
static func _bundle(k: Kit) -> void:
	k.flat("c.rug", rect(-1.25, -0.95, 1.25, 0.95), 0.010)
	k.sb("n.lacr", -0.74, 0.32, -0.42, 0.74, 0.37, 0.42, 0.012, "")
	k.bx("n.giltb", -0.742, 0.338, -0.422, 0.742, 0.350, 0.422, 0.0, "tb")
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.bx("n.lacr", sx * 0.64 - 0.035, 0.0, sz * 0.33 - 0.035, sx * 0.64 + 0.035, 0.32, sz * 0.33 + 0.035, 0.005, "tb")
	k.push(k.at(W(0.02, 0.371, 0.0), 0.06))
	var rows: Array = []
	for r in 9:      # the cloth it was tied in: its folds still run to the four corners
		var z := lerpf(-0.36, 0.36, r / 8.0)
		var row := PackedVector3Array()
		for c in 15:
			var x := lerpf(-0.64, 0.64, c / 14.0)
			var q := absf(x) / 0.64 - absf(z) / 0.36
			var y := 0.003 + 0.020 * exp(-q * q * 26.0) * smoothstep(0.15, 1.0, absf(x) / 0.64) + 0.004 * sin(x * 17.0 + z * 9.0) * sin(z * 21.0 - x * 5.0)
			row.append(W(x + 0.02 * sin(z * 8.0), maxf(0.002, y), z + 0.016 * sin(x * 7.0)))
		rows.append(row)
	k.sheet("c.saf", rows, false, -1.0)
	k.lathe_at("n.felt", V(-0.43, 0.02), PackedVector2Array([V(0.165, 0.012), V(0.160, 0.022), V(0.095, 0.030), V(0.088, 0.085), V(0.060, 0.118), V(0.0, 0.125)]), 16)      # a hat
	k.tube("c.crimson", _ring(V(-0.43, 0.02), 0.095, 0.040, 16), 0.006, 4)
	k.put(P.bowl(k, "n.pale", 0.075), k.at(W(-0.16, 0.010, -0.06)))
	k.push(k.at(W(0.05, 0.010, 0.10), 0.7))      # a loaf, with one bite out of it
	var loaf := PackedVector2Array([V(0.0, 0.0), V(0.066, 0.004), V(0.078, 0.022), V(0.060, 0.046), V(0.0, 0.058)])
	k.lathe("c.sack", loaf, 14, 0.35, TAU - 0.35)
	for s: float in [1.0, -1.0]:
		var cut := PackedVector3Array()
		for q: Vector2 in loaf:
			cut.append(W(q.x * cos(0.35), q.y, q.x * sin(0.35) * s))
		k.face("n.pale", cut, W(sin(0.35), 0.0, -cos(0.35) * s))
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, PI * 0.5), W(0.24, 0.052, -0.06)))      # a wheel for the hand
	k.lathe("n.mantra", PackedVector2Array([V(0.040, -0.045), V(0.040, 0.045)]), 14)
	k.lathe("n.gilt", PackedVector2Array([V(0.040, 0.045), V(0.045, 0.050), V(0.026, 0.064), V(0.0, 0.080)]), 14)
	k.lathe("n.gilt", PackedVector2Array([V(0.0, -0.060), V(0.045, -0.050), V(0.040, -0.045)]), 14)
	k.tube("n.pale", PackedVector3Array([W(0, -0.055, 0), W(0, -0.215, 0)]), PackedFloat32Array([0.009, 0.012]), 7, true)
	k.pop()
	k.tube("n.bone", _ring(V(0.27, 0.19), 0.062, 0.010, 20), 0.0065, 5)      # beads
	k.push(k.at(W(0.47, 0.012, 0.03), -0.25))      # and a letter that he has not sent off yet
	k.bx("parch", -0.055, 0.0, -0.085, 0.055, 0.018, 0.085, 0.003)
	k.bx("c.crimson", -0.057, 0.004, -0.008, 0.057, 0.021, 0.008, 0.0, "")
	k.pop()
	k.pop()
	k.tube("n.pale", PackedVector3Array([W(-0.98, 0.030, 0.66), W(0.10, 0.034, 0.72), W(0.86, 0.028, 0.69)]), PackedFloat32Array([0.015, 0.018, 0.021]), 7, true)      # his stick
	k.put(P.pair(k, 1), k.at(W(1.02, 0.012, -0.12), -0.4))


static func _ring(c: Vector2, r: float, y: float, n: int) -> PackedVector3Array:
	var o := PackedVector3Array()
	for j in n + 1:
		var a := TAU * j / n
		o.append(W(c.x + sin(a) * r, y, c.y + cos(a) * r * 0.86))
	return o


static func _balance(k: Kit) -> void:
	k.bx("n.lac", -0.16, 0.0, -0.09, 0.16, 0.05, 0.09, 0.008)
	k.lathe("n.gilt2", PackedVector2Array([V(0.030, 0.05), V(0.014, 0.08), V(0.010, 0.40), V(0.022, 0.42), V(0.0, 0.45)]), 10)
	k.push(Transform3D(Basis(Vector3.BACK, 0.13), W(0, 0.40, 0)))
	k.tube("n.gilt2", PackedVector3Array([W(-0.21, 0.0, 0), W(0, 0.02, 0), W(0.21, 0.0, 0)]), PackedFloat32Array([0.004, 0.008, 0.004]), 6, true)
	k.pop()
	for s: float in [-1.0, 1.0]:
		var top := W(s * 0.208, 0.40 + s * 0.027, 0)
		for j in 3:
			var a := TAU * j / 3.0
			k.tube("n.brz", PackedVector3Array([top, W(top.x + cos(a) * 0.075, top.y - 0.24, sin(a) * 0.075)]), 0.0018, 3)
		k.push(k.at(W(top.x, top.y - 0.262, 0)))
		k.lathe("n.brz", PackedVector2Array([V(0.0, 0.0), V(0.05, 0.006), V(0.080, 0.024), V(0.080, 0.024), V(0.048, 0.010), V(0.0, 0.004)]), 16)
		k.pop()
	k.ball("n.gilt2", W(-0.215, 0.140, 0.01), 0.018, 8)
	k.bx("n.tar", 0.185, 0.188, -0.03, 0.235, 0.198, 0.03, 0.002)


## seven across and four up, each as wide as a forearm is long: nobody has come back for any of it
static func _holes(z: Node3D, k: Kit, m: RefCounted) -> void:
	var w := 0.50
	var hh := 0.47
	var d := 0.40
	var hx := w * 3.5
	k.bx("n.lac", -hx - 0.05, -0.42, 0.0, hx + 0.05, -0.02, d, 0.012, "nb")
	k.quad("n.ox", W(-hx, 0, 0.012), W(hx, 0, 0.012), W(hx, hh * 4.0, 0.012), W(-hx, hh * 4.0, 0.012), Vector3.BACK)
	for j in 8:
		k.bx("n.lac", -hx + w * j - 0.020, -0.02, 0.0, -hx + w * j + 0.020, hh * 4.0, d, 0.004, "n")
	for r in 5:
		k.bx("n.lac", -hx - 0.020, hh * r - 0.020, 0.0, hx + 0.020, hh * r + 0.020, d + 0.012, 0.004, "n")
	k.bx("n.giltb", -hx - 0.05, hh * 4.0 + 0.020, 0.0, hx + 0.05, hh * 4.0 + 0.043, d + 0.03, 0.0, "n")
	k.sol_box(-hx - 0.05, -0.42, 0.0, hx + 0.05, hh * 4.0, d)
	var at := func(c: int, r: int, x := 0.0, zz := 0.20) -> Vector3:
		return W(-hx + w * (c + 0.5) + x, hh * r + 0.020, zz)
	# the bottom row: shoes, soles worn and not; two are a child's
	for c in 6:
		k.put(P.pair(k, [0, 1, 7, 2, 3, 4][c]), k.at(at.call(c, 0, 0.06 * (C.h1(c, 9) - 0.5), 0.09), 0.35 * (C.h1(c, 8) - 0.5)))
	k.put(P.pair(k, 2), Transform3D(Basis(Vector3.UP, 0.3).scaled(Vector3.ONE * 0.56), at.call(6, 0, -0.05, 0.16)))
	k.push(Transform3D(Basis(Vector3.UP, 0.4).scaled(Vector3.ONE * 0.85), at.call(1, 1)))      # a toy from a caravan
	R.toy_camel(k)
	k.pop()
	for j in 3:      # wheels that turned the right way, broken off their sticks
		k.push(Transform3D(Basis(Vector3.UP, 0.7 * j) * Basis(Vector3.RIGHT, PI * 0.5), at.call(0, 1, -0.13 + 0.12 * j, 0.16 + 0.05 * (j % 2)) + W(0, 0.045, 0)))
		k.lathe("n.mantra", PackedVector2Array([V(0.044, -0.05), V(0.044, 0.05)]), 14)
		k.lathe("n.gilt", PackedVector2Array([V(0.044, 0.05), V(0.050, 0.055), V(0.030, 0.07), V(0.0, 0.085)]), 14)
		k.lathe("n.gilt", PackedVector2Array([V(0.0, -0.07), V(0.050, -0.055), V(0.044, -0.05)]), 14)
		k.pop()
	k.put(P.bowl(k, "n.brz", 0.10), k.at(at.call(3, 1, -0.10, 0.22)))
	k.put(P.bowl(k, "n.pale", 0.085), k.at(at.call(3, 1, 0.115, 0.17)))
	k.put(P.sack(k, 3, "c.saf"), Transform3D(Basis(Vector3.UP, 0.5).scaled(Vector3.ONE * 0.56), at.call(2, 1, -0.02)))
	k.put(P.sack(k, 3), Transform3D(Basis(Vector3.UP, 1.9).scaled(Vector3.ONE * 0.50), at.call(5, 1, 0.05, 0.19)))
	k.put(C.bridle(k, 0), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.44), at.call(6, 1, 0.0, 0.03) + W(0, 0.395, 0)))
	var loaf := PackedVector2Array([V(0.0, 0.0), V(0.080, 0.004), V(0.096, 0.024), V(0.076, 0.052), V(0.0, 0.066)])      # bread from home: by now one could build with it
	for q: Array in [[-0.09, 0.0, 0.17, "n.pale"], [0.10, 0.0, 0.20, "c.sack"], [0.01, 0.064, 0.19, "n.slate"]]:
		k.push(k.at(at.call(4, 1, q[0], q[2]) + W(0, q[1], 0), float(q[0]) * 9.0))
		k.lathe(q[3], loaf, 14)
		k.pop()
	k.put(P.rope(k, 0.13), k.at(at.call(0, 2, 0.0, 0.05) + W(0, 0.36, 0)))
	for j in 3:      # letters, tied
		k.push(k.at(at.call(2, 2, -0.13 + 0.125 * j, 0.17 + 0.03 * (j % 2)), 0.3 * (j - 1)))
		k.bx("parch", -0.050, 0.0, -0.080, 0.050, 0.030 + 0.012 * j, 0.080, 0.003)
		k.bx("c.crimson", -0.053, 0.008, -0.010, 0.053, 0.033 + 0.012 * j, 0.010, 0.0, "")
		k.pop()
	k.put(Masks.mask(k, m, "nurse", 0.128, {"lod": 4}), Transform3D(Basis(Vector3.RIGHT, -0.22), at.call(3, 2, 0.0, 0.10) + W(0, 0.185, 0)))
	k.put(A.dagger(k), Transform3D(Basis(Vector3.BACK, PI * 0.42), at.call(4, 2, 0.03, 0.20) + W(0, 0.12, 0)).scaled_local(Vector3.ONE * 0.95))
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.66), at.call(1, 2, 0.0, 0.02) + W(0, 0.375, 0)))
	R.keys(k)
	k.pop()
	k.put(A.dagger(k), Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, -PI * 0.5), at.call(6, 2, -0.01, 0.20) + W(0, 0.004, 0)))
	k.put(A.katar(k), Transform3D(Basis(Vector3.UP, -0.35) * Basis(Vector3.RIGHT, -PI * 0.5), at.call(6, 2, 0.0, 0.10) + W(0, 0.004, 0)))
	# (the sixth of that row is empty: it was asked for)
	# the top row is one kind of thing: gloves, right hands only, fifteen
	var j := 0
	for c in 7:
		var here: int = [3, 2, 1, 3, 2, 2, 2][c]
		for i in here:
			k.put(_glove(k), Transform3D(Basis(Vector3.UP, 0.9 * (C.h1(j, 6) - 0.5)) * Basis(Vector3.RIGHT, -PI * 0.5), at.call(c, 3, 0.145 * (i - 0.5 * (here - 1)) + 0.03 * (C.h1(j, 7) - 0.5), 0.27 + 0.05 * C.h1(j, 5)) + W(0, 0.018 + 0.012 * (i % 2), 0)))
			j += 1


## a glove, a right one, empty (part; its palm on z 0, its wrist down)
static func _glove(k: Kit) -> String:
	if not k.has_part("ct_glove"):
		var p := k.part("ct_glove", 14.0)
		p.taper("n.hide", PackedVector2Array([V(-0.036, 0.0), V(0.036, 0.0), V(0.036, 0.024), V(-0.036, 0.024)]), -0.10, PackedVector2Array([V(-0.045, 0.0), V(0.045, 0.0), V(0.045, 0.030), V(-0.045, 0.030)]), 0.045, {"top": true, "bot": true})
		for q: Array in [[-0.034, 0.085, -0.10], [-0.012, 0.105, -0.03], [0.012, 0.102, 0.04], [0.034, 0.082, 0.12]]:
			p.tube("n.hide", PackedVector3Array([W(q[0], 0.035, 0.014), W(float(q[0]) + float(q[1]) * 0.5 * float(q[2]), 0.035 + float(q[1]) * 0.5, 0.020), W(float(q[0]) + float(q[1]) * float(q[2]), 0.035 + float(q[1]), 0.010)]), PackedFloat32Array([0.0125, 0.0115, 0.008]), 6, true)
		p.tube("n.hide", PackedVector3Array([W(-0.036, -0.03, 0.014), W(-0.066, 0.005, 0.020), W(-0.080, 0.045, 0.014)]), PackedFloat32Array([0.015, 0.013, 0.009]), 6, true)
	return "ct_glove"


# ------------------------------------------------------------------ its lamps
static func lamps(z: Node3D) -> void:
	var own := func(l: Light3D) -> void:
		l.set_meta("indoors", true)
	own.call(z.call("omni", W(0.5, 3.41, 37.12), OIL, 2.5, 8.0, {"att": 1.0, "spec": 0.35, "fog": 0.5, "far": 45.0, "shadow": true, "cube": true, "casts": Kit.STANDS}))      # the lantern before the inner leaves and the board
	own.call(z.call("omni", W(SEEN.x, H - 1.04, SEEN.y), OIL, 2.5, 8.0, {"att": 1.0, "spec": 0.45, "fog": 0.15, "far": 40.0, "shadow": true, "cube": true, "size": 0.03}))      # over the front leaves: their inner side, the hair from behind, and the beams
	own.call(z.call("omni", W(3.24, 1.94, 42.6), OIL, 5.2, 15.0, {"att": 1.0, "shadow": true, "cube": true, "size": 0.04, "spec": 0.25, "fog": 0.8, "far": 45.0}))      # in the clerk's window: its bars lie across the way
	own.call(z.call("omni", W(7.0, 2.15, 39.9), OIL, 4.2, 9.5, {"att": 1.0, "spec": 0.15, "fog": 0.12, "far": 40.0, "shadow": true, "cube": true, "casts": Kit.STANDS}))
	own.call(z.call("omni", W(-9.75, 2.15, 40.0), OIL, 5.0, 10.5, {"att": 1.0, "shadow": true, "cube": true, "size": 0.12, "spec": 0.4, "fog": 0.6, "far": 45.0}))      # behind the wheel
	own.call(z.call("omni", W(-4.05, 0.62, 36.0), OIL, 2.6, 7.5, {"att": 1.0, "spec": 0.2, "fog": 0.2, "far": 45.0}))      # at its foot: the letters
