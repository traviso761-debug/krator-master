extends RefCounted
## WHAT IS DONE IN THE LIBRARY (2026-12-28), for cd_z_divan.gd: a page goes over from a blue book into a red one, at a desk with two slopes; the blue books come to be mended, the red ones last;
## and overhead the Song begins at a star and winds in to the light.
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const House := preload("res://citadel/cd_house.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Ledgers := preload("res://citadel/cd_vizier_ledgers.gd")
const Works := preload("res://citadel/cd_temple_works.gd")
const BLUE := "le.#22385a"
const RED := "le.#5a1d18"
const WOOD := "wal.p"
const LINE := "ivo.t"


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## a book lying shut, its back toward +z: w by h and as thick as t, its middle at 0
static func shut(k: Cd, hide: String, w: float, h: float, t: float) -> String:
	var nm := "libshut_%s_%d_%d_%d" % [hide, int(w * 1000), int(h * 1000), int(t * 1000)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 18.0)
	p.bx("page.a", -h * 0.5 + 0.005, 0.004, -w * 0.5 + 0.006, h * 0.5 - 0.005, t - 0.004, w * 0.5 - 0.004, 0.0, "tb")
	p.bx(hide, -h * 0.5, 0.0, -w * 0.5, h * 0.5, 0.0045, w * 0.5, 0.0015)
	p.bx(hide, -h * 0.5, t - 0.0045, -w * 0.5, h * 0.5, t, w * 0.5, 0.0015)
	p.bx(hide, -h * 0.5, 0.003, w * 0.5 - 0.006, h * 0.5, t - 0.003, w * 0.5 + 0.004, 0.003)
	for x: float in [-0.32, 0.0, 0.32]:
		p.bx(hide, x * h - 0.004, 0.002, w * 0.5 + 0.002, x * h + 0.004, t - 0.002, w * 0.5 + 0.008, 0.0012)
	return nm


## a pile of them, each lying a little otherwise; it says how high it is
static func pile(k: Cd, hide: String, at: Vector3, n: int, seed_: int) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var y := 0.0
	for j in n:
		var q: Array = [[0.17, 0.25, 0.042], [0.20, 0.29, 0.055], [0.15, 0.22, 0.034]][rng.randi() % 3]
		k.put(shut(k, hide, q[0], q[1], q[2]), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.16, 0.16) + (PI if rng.randf() < 0.35 else 0.0)), at + Vector3(rng.randf_range(-0.012, 0.012), y, rng.randf_range(-0.012, 0.012))))
		y += float(q[2]) + 0.001
	return y


## THE DESK WITH TWO SLOPES. Who writes at it sits on the floor before its low side (-z) and looks to +z: on the left (+x) lies the book that is read, on the right the one that is written
static func copying(z: Node3D, k: Cd, xf: Transform3D) -> void:
	z.mats.call("like", "copy.r", "page.b", {"size": Vector2(0.19, 0.27), "edge": Vector4(0.022, 0.030, 0.020, 0.034), "pitch": 0.0150, "high": 0.0106})
	z.mats.call("like", "copy.w", "page.b", {"size": Vector2(0.19, 0.27), "edge": Vector4(0.022, 0.030, 0.020, 0.034), "pitch": 0.0150, "high": 0.0106, "written": 0.52, "fresh": 40.0})
	const W := 0.80
	const D := 0.30
	const Y0 := 0.27
	const Y1 := 0.41
	k.push(xf)
	k.sol_box(-W, 0.0, -D, W, Y1, D)
	# its two ends, cut away below, and the boards between them
	for s: float in [-1.0, 1.0]:
		var l := PackedVector2Array([v2(-D, 0.0), v2(-D + 0.09, 0.0), v2(-D + 0.12, 0.045), v2(-0.05, 0.062), v2(0.0, 0.085), v2(0.05, 0.062), v2(D - 0.12, 0.045), v2(D - 0.09, 0.0), v2(D, 0.0), v2(D, Y1 - 0.012), v2(-D, Y0 - 0.012)])
		for e: float in [-1.0, 1.0]:      # (its faces, out and in)
			k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 if e * s < 0.0 else PI * 0.5), Vector3(s * (W - 0.012) + e * s * 0.012, 0.0, 0.0)))
			var f := PackedVector2Array()
			for q in l:
				f.append(v2(q.x * (1.0 if e * s < 0.0 else -1.0), q.y))
			if e * s >= 0.0:
				f.reverse()
			k.plate(WOOD, f, 0.0)
			k.pop()
		for i in l.size() - 1:
			var a := l[i]
			var b := l[i + 1]
			k.quad(WOOD, Vector3(s * W, a.y, a.x), Vector3(s * W, b.y, b.x), Vector3(s * (W - 0.024), b.y, b.x), Vector3(s * (W - 0.024), a.y, a.x), Vector3(0, a.x - b.x, b.y - a.y).normalized())
	k.bx(WOOD, -W + 0.024, 0.075, D - 0.030, W - 0.024, Y1 - 0.02, D - 0.012, 0.0, "tew")
	# its back, toward the room: three fields of bone, brass and ebony in a frame
	for j in 3:
		var x := (j - 1) * 0.505
		k.bx("bo.khat", x - 0.205, 0.140, D - 0.0125, x + 0.205, 0.305, D - 0.0105, 0.0, "nb")
		for q: Array in [[-0.222, 0.126, 0.222, 0.132], [-0.222, 0.313, 0.222, 0.319], [-0.222, 0.126, -0.216, 0.319], [0.216, 0.126, 0.222, 0.319]]:
			k.bx(LINE, x + q[0], q[1], D - 0.0125, x + q[2], q[3], D - 0.0108, 0.0, "n")
	# the side one sits at: two flat drawers, with rings
	k.bx(WOOD, -W + 0.024, 0.115, -D + 0.012, W - 0.024, Y0 - 0.016, -D + 0.030, 0.0, "tew")
	for s: float in [-1.0, 1.0]:
		k.bx(WOOD, s * 0.40 - 0.32, 0.135, -D + 0.004, s * 0.40 + 0.32, Y0 - 0.034, -D + 0.014, 0.004, "s")
		k.lathe_z("brass", Vector3(s * 0.40, 0.193, -D - 0.004), 0.011, 0.010, 12)
		k.tube("brass", _ring_(Vector3(s * 0.40, 0.180, -D - 0.006), 0.017), 0.0022, 5)
	# the slopes, and the gutter between them
	var up := atan2(Y1 - Y0, D * 2.0)
	k.push(Transform3D(Basis(Vector3.RIGHT, -up), Vector3(0, Y0, -D)))
	var L := D * 2.0 / cos(up)
	for s: float in [-1.0, 1.0]:
		k.bx(WOOD, minf(s * 0.045, s * (W + 0.012)), -0.020, -0.012, maxf(s * 0.045, s * (W + 0.012)), 0.0, L + 0.012, 0.004, "")
		k.bx(WOOD, minf(s * 0.060, s * (W - 0.01)), 0.0, 0.012, maxf(s * 0.060, s * (W - 0.01)), 0.014, 0.026, 0.003, "b")
		for q: float in [0.060, W - 0.02]:
			k.bx(LINE, s * q - 0.0016, 0.0, 0.040, s * q + 0.0016, 0.0006, L - 0.010, 0.0, "bnsew")
		k.bx(LINE, minf(s * 0.060, s * (W - 0.02)), 0.0, L - 0.0132, maxf(s * 0.060, s * (W - 0.02)), 0.0006, L - 0.010, 0.0, "bnsew")
	k.bx("lq.#1b1511", -0.045, -0.018, -0.006, 0.045, -0.010, L + 0.006, 0.0, "b")
	# the two books
	var turn := Basis(Vector3.UP, PI)
	k.put(House.book(k, "copy_said", 0.19, 0.27, Vector2(0.026, 0.020), ["copy.r", "copy.r"], BLUE), Transform3D(turn * Basis(Vector3.UP, 0.05), Vector3(0.405, 0.001, 0.215)))
	k.put(House.book(k, "copy_so", 0.19, 0.27, Vector2(0.010, 0.034), ["copy.r", "copy.w"], RED), Transform3D(turn * Basis(Vector3.UP, -0.03), Vector3(-0.400, 0.001, 0.205)))
	for q: Array in [[0.31, 0.24, 0.4], [-0.52, 0.11, -0.3]]:      # (a string of lead in a skin of calf keeps the page)
		var s := PackedVector3Array()
		for i in 9:
			var t := i / 8.0
			s.append(Vector3(q[0] + (t - 0.5) * 0.20, 0.034 + 0.006 * sin(PI * t), q[1] + 0.020 * sin(t * 5.0 + q[2])))
		k.tube("le.#2f2219", s, 0.0062, 7, true)
	# the pen, laid down across the gutter, its nib wet
	k.tube("reedm", PackedVector3Array([Vector3(-0.085, 0.022, 0.300), Vector3(0.085, 0.024, 0.345)]), 0.0036, 6, true)
	k.tube("pt.#14120f", PackedVector3Array([Vector3(-0.086, 0.022, 0.2997), Vector3(-0.101, 0.0215, 0.2957)]), [0.0034, 0.0008], 6, true)
	k.pop()
	# the ink, and a lamp, on the ledge at the back
	for q: Array in [[-0.70, false], [-0.60, true]]:
		k.put(Ledgers.pot(k, q[1]), Transform3D(Basis(Vector3.UP, 0.6 + float(q[0])), Vector3(q[0], Y1 + 0.002, D - 0.05)))
	k.lathe_at("bron", v2(0.72, D - 0.045), PackedVector2Array([v2(0.0, Y1), v2(0.052, Y1), v2(0.050, Y1 + 0.010), v2(0.014, Y1 + 0.022), v2(0.010, Y1 + 0.12), v2(0.022, Y1 + 0.150), v2(0.0, Y1 + 0.154)]), 18)
	Parts.oil_cup(k, Vector3(0.72, Y1 + 0.246, D - 0.045), 0.92, "g.oil", "bron")
	z.omni(k.xf * Vector3(0.62, Y1 + 0.42, D - 0.10), Color(1.0, 0.77, 0.49), 0.55, 3.0, {"gi": 0.8, "fog": 0.2, "spec": 0.2, "role": "eve", "by": 0.35})
	# who writes sits on a cushion; the blue ones wait on the left, and the red ones that are done lie on the right
	k.put(Parts.cushion(k, "vt.#2a2f52", 0.68, 0.66, 0.13, "gilt.2"), Transform3D(Basis(Vector3.UP, 0.04), Vector3(0.0, 0.0, -0.72)))
	pile(k, BLUE, Vector3(1.12, 0.0, -0.02), 7, 3)
	pile(k, RED, Vector3(-1.10, 0.0, -0.10), 2, 9)
	k.sol_box(0.98, 0.0, -0.18, 1.28, 0.34, 0.14)
	z.thing({"id": "divan.copy", "p": k.xf * Vector3(0.0, 0.5, 0.0), "kind": "look", "reach": 2.4})
	k.pop()


static func _ring_(c: Vector3, r: float) -> PackedVector3Array:
	var l := PackedVector3Array()
	for i in 13:
		l.append(c + Vector3(cos(TAU * i / 12.0) * r, sin(TAU * i / 12.0) * r, 0.0))
	return l


## THE BINDER'S BENCH: who works at it stands at -z and looks to +z
static func binding(z: Node3D, k: Cd, xf: Transform3D) -> void:
	k.push(xf)
	k.put(Works.table(k, 2.1, 0.80, "scrub"), Transform3D.IDENTITY)
	k.sol_box(-1.05, 0.0, -0.40, 1.05, 0.80, 0.40)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.80, 0)))
	# a book in the frame: its sheets sewn one after another to four cords, two thirds of them so far
	k.push(Transform3D(Basis(Vector3.UP, 0.10), Vector3(-0.52, 0.0, 0.06)))
	k.bx("maho", -0.30, 0.0, -0.20, 0.30, 0.028, 0.16, 0.005, "b")
	for s: float in [-1.0, 1.0]:      # two wooden screws, and the bar that goes up and down on them
		var th := PackedVector2Array([v2(0.022, 0.028)])
		for i in 34:
			th.append(v2(0.0165 if i % 2 == 0 else 0.0205, 0.045 + 0.0115 * i))
		th.append(v2(0.012, 0.445))
		th.append(v2(0.0, 0.450))
		k.lathe_at("maho", v2(s * 0.262, 0.125), th, 12)
		k.lathe_at("scrub", v2(s * 0.262, 0.125), PackedVector2Array([v2(0.016, 0.338), v2(0.034, 0.340), v2(0.036, 0.356), v2(0.030, 0.364), v2(0.016, 0.366)]), 10)
	k.bx("maho", -0.300, 0.366, 0.105, 0.300, 0.396, 0.145, 0.006, "")
	for j in 4:
		var x := -0.105 + 0.070 * j
		k.tube("rope", PackedVector3Array([Vector3(x, 0.0, 0.125), Vector3(x, 0.366, 0.125)]), 0.0024, 5)
		k.tube("rope", PackedVector3Array([Vector3(x, 0.402, 0.105), Vector3(x + 0.004, 0.404, 0.125), Vector3(x, 0.395, 0.148), Vector3(x + 0.010, 0.352, 0.149), Vector3(x + 0.008, 0.318, 0.146)]), 0.0024, 5, true)
	for j in 13:
		k.bx("pp.wh", -0.135, 0.030 + 0.0068 * j, -0.075 + 0.001 * (j % 3), 0.135, 0.0362 + 0.0068 * j, 0.1225, 0.0016, "")
	k.bx("pp.wh", -0.137, 0.1200, -0.115, 0.133, 0.1218, 0.118, 0.0, "b")      # (the next, half laid on)
	k.tube("mu.wh", PackedVector3Array([Vector3(0.036, 0.120, 0.128), Vector3(0.10, 0.128, 0.150), Vector3(0.17, 0.060, 0.160), Vector3(0.22, 0.034, 0.10), Vector3(0.20, 0.0305, 0.0)]), 0.0009, 4)
	k.pop()
	# three in the press
	k.push(Transform3D(Basis(Vector3.UP, -0.14), Vector3(0.38, 0.0, 0.08)))
	k.bx("oak.d", -0.27, 0.0, -0.17, 0.27, 0.045, 0.17, 0.006, "b")
	var y := 0.045
	for j in 3:
		k.put(shut(k, BLUE, 0.20, 0.29, [0.052, 0.040, 0.060][j]), Transform3D(Basis(Vector3.UP, [0.02, PI - 0.03, 0.01][j]), Vector3(0, y, 0)))
		y += [0.052, 0.040, 0.060][j]
	k.bx("oak.d", -0.27, y, -0.17, 0.27, y + 0.050, 0.17, 0.006, "")
	for s: float in [-1.0, 1.0]:
		k.lathe_at("oak", v2(s * 0.215, 0.0), PackedVector2Array([v2(0.021, 0.045), v2(0.021, y + 0.12), v2(0.012, y + 0.135), v2(0.0, y + 0.136)]), 12)
		k.push(Transform3D(Basis(Vector3.UP, 0.5 * s), Vector3(s * 0.215, y + 0.050, 0)))
		k.lathe("scrub.d", PackedVector2Array([v2(0.022, 0.0), v2(0.046, 0.004), v2(0.044, 0.030), v2(0.022, 0.034)]), 8)
		k.tube("scrub.d", PackedVector3Array([Vector3(-0.115, 0.017, 0), Vector3(0.115, 0.017, 0)]), 0.012, 7, true)
		k.pop()
	k.pop()
	# paste in a bowl, and the brush; a bone to fold with, an awl, a knife, thread on a reel; skins, rolled, all of one colour
	k.lathe_at("jar", v2(-0.06, -0.12), PackedVector2Array([v2(0.0, 0.0), v2(0.055, 0.0), v2(0.082, 0.045), v2(0.086, 0.062), v2(0.078, 0.062), v2(0.070, 0.044), v2(0.0, 0.040)]), 20)
	k.lathe_at("mu.cm", v2(-0.06, -0.12), PackedVector2Array([v2(0.071, 0.046), v2(0.030, 0.049), v2(0.0, 0.052)]), 16)
	k.tube("scrub", PackedVector3Array([Vector3(-0.045, 0.052, -0.11), Vector3(0.075, 0.115, -0.05)]), 0.0065, 7, true)
	k.bx(LINE, 0.10, 0.0, -0.26, 0.26, 0.0035, -0.235, 0.0015, "b")
	k.lathe_z("scrub", Vector3(-0.22, 0.012, -0.30), 0.012, 0.070, 10)
	k.tube("steel", PackedVector3Array([Vector3(-0.22, 0.012, -0.232), Vector3(-0.22, 0.006, -0.165)]), [0.0022, 0.0004], 5, true)
	k.put(Craft.scissors(k, 0.17, "steel"), Transform3D(Basis(Vector3.UP, 0.8), Vector3(0.62, 0.006, -0.26)))
	k.lathe_at("scrub", v2(0.02, -0.31), PackedVector2Array([v2(0.0, 0.0), v2(0.026, 0.0), v2(0.026, 0.006), v2(0.012, 0.009), v2(0.012, 0.049), v2(0.026, 0.052), v2(0.026, 0.058), v2(0.0, 0.058)]), 14)
	k.lathe_at("mu.wh", v2(0.02, -0.31), PackedVector2Array([v2(0.013, 0.010), v2(0.021, 0.014), v2(0.021, 0.044), v2(0.013, 0.048)]), 14)
	for q: Array in [[0.80, 0.10, 0.034], [0.88, 0.07, 0.030], [0.84, 0.085, 0.028]]:
		var j := [0.80, 0.88, 0.84].find(q[0])
		k.push(Transform3D(Basis(Vector3.UP, 0.06 * (j - 1)), Vector3(q[0], float(q[2]) + (0.052 if j == 2 else 0.0), q[1])))
		k.lathe_z(BLUE, Vector3.ZERO, q[2], 0.0, 16)
		k.tube(BLUE, PackedVector3Array([Vector3(0, 0, -0.27), Vector3(0, 0, 0.27)]), q[2], 16, true)
		k.pop()
	k.bx(BLUE, -0.12, 0.0, 0.16, 0.10, 0.0022, 0.34, 0.0, "b")      # (one cut to size)
	k.pop()
	# a basket of the sick
	k.push(Transform3D(Basis(Vector3.UP, 0.3), Vector3(0.36, 0.0, 0.02)))
	k.lathe("wick", PackedVector2Array([v2(0.0, 0.012), v2(0.20, 0.012), v2(0.235, 0.10), v2(0.25, 0.24), v2(0.262, 0.25), v2(0.256, 0.262), v2(0.240, 0.255), v2(0.222, 0.10), v2(0.19, 0.03), v2(0.0, 0.03)]), 24)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for j in 9:
		var a := TAU * j / 9.0 * 2.0 + 0.4
		var d := 0.115 if j < 6 else 0.04
		var b := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.95 + rng.randf_range(-0.25, 0.25)) * Basis(Vector3.UP, rng.randf_range(-0.3, 0.3))
		k.put(shut(k, BLUE, [0.17, 0.15, 0.20][j % 3], [0.25, 0.22, 0.27][j % 3], [0.036, 0.030, 0.044][j % 3]), Transform3D(b, Vector3(cos(a) * d, 0.17 + 0.012 * j, sin(a) * d)))
	k.pop()
	z.thing({"id": "divan.binder", "p": k.xf * Vector3(0.0, 1.0, 0.0), "kind": "look", "reach": 2.6})
	k.pop()


## a bench to read on: a plank of walnut on two boards, a cushion tied to it. Along x
static func bench(k: Cd, w: float, hue: String) -> String:
	var nm := "libbench_%d_%s" % [int(w * 100), hue]
	if k.has_part(nm):
		return nm
	var bed := Parts.cushion(k, hue, w - 0.06, 0.40, 0.075, "gilt.2")
	var p := k.piece(nm, 50.0)
	p.bx(WOOD, -w * 0.5, 0.385, -0.215, w * 0.5, 0.425, 0.215, 0.008, "")
	for s: float in [-1.0, 1.0]:
		var x := s * (w * 0.5 - 0.14)
		p.bx(WOOD, x - 0.018, 0.0, -0.18, x + 0.018, 0.385, 0.18, 0.005, "tb")
		p.bx(WOOD, x - 0.030, 0.0, -0.20, x + 0.030, 0.035, 0.20, 0.006, "b")
	p.bx(WOOD, -w * 0.5 + 0.10, 0.155, -0.014, w * 0.5 - 0.10, 0.205, 0.014, 0.004)
	p.bx(LINE, -w * 0.5 + 0.02, 0.4035, -0.2158, w * 0.5 - 0.02, 0.4065, 0.2158, 0.0, "tbew")
	p.sol_box(-w * 0.5, 0.0, -0.2, w * 0.5, 0.43, 0.2)
	p.put_flat(bed, Transform3D(Basis.IDENTITY, Vector3(0, 0.424, 0)), k)
	return nm


## the heaven the Song is written on: one blue from edge to edge, the same the letters stand on, so that nothing is to be seen of the strip they come on. The sheet's x beyond 1 is empty
static func heaven(k: Cd, key: String, c: Vector2, r: float, eye: float, y: float, h: float) -> void:
	var b := k.buf(key)
	var n0 := b.u.size()
	k.band(key, Cd.ring(72, r, c), Cd.ring(72, eye, c), y, false)
	for i in range(n0, b.u.size()):
		var u: Vector2 = b.u[i]
		b.u[i] = v2(1.02 + (u.x + 40.0) * 133.2 / (3960.0 * h), 0.02 + (u.y + 40.0) * 133.2 / (2664.0 * h))
