extends RefCounted
## THE FIRST OF THE DEAD, IN GOLD: a figure to be seen from a hundred metres and from under its hem. The State's own statue is three metres high
## and made to be; stood at sixteen it was a stack of plates with mitts on it. This one is cut for its size: a robe in deep falls, no two as
## wide, gathered at a belt; over it a second fall as far as the hip; a cloak down its back, for that is what everybody sees who has been
## let in; sleeves that hang from two raised arms; hands with all their joints. The face is the one face (sn_face.gd).
## Everything is in parts of its height: hem 0, crown of the skull 1, the crown goes on to 1.11. It looks along +z.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Face := preload("res://sanctum/sn_face.gd")
const HW := 0.058                 # half the width of its face
const EYE := 0.9410               # the face's middle


## how far cloth lies back from its own ridge at angle a: 0 on a ridge, -1 in a valley; round outside, tight inside, n falls to a round
static func fold(a: float, n: int, sd: float, warp := 1.0) -> float:
	var w := a + warp * (0.15 * sin(2.0 * a + sd) + 0.065 * sin(5.0 * a + 2.1 * sd) + 0.03 * sin(9.0 * a + 3.3 * sd))
	return pow(absf(sin(n * 0.5 * w)), 0.60) - 1.0


## level rings from the foot up, [y, half width, half depth, how deep its falls are, z]; from angle a0 to a1 (0 is +x, a quarter turn is +z)
static func _loft(p: Kit, key: String, secs: Array, h: float, m: int, n: int, sd: float, o := {}) -> Array:
	var rows: Array = []
	var a0: float = o.get("a0", 0.0)
	var a1: float = o.get("a1", TAU)
	var whole := a1 - a0 > TAU - 0.001
	for q: Array in secs:
		var row := PackedVector3Array()
		for i in m + 1:
			var a := lerpf(a0, a1, float(i % m if whole else i) / m)
			var c := cos(a)
			var s := sin(a)
			var amp := float(q[3])
			if o.has("calm"):      # (under the stole it lies flat)
				amp *= 1.0 - float(o["calm"]) * exp(-pow(angle_difference(a, PI * 0.5) / 0.30, 2.0))
			var f := 1.0 + amp * fold(a, n, sd) + amp * 0.28 * fold(a, n * 2 + 5, sd * 1.7)
			var y := float(q[0]) + float(o.get("hem", 0.0)) * (1.0 + fold(a, n, sd)) * (1.0 if q == secs[0] or q == secs[1] else 0.0)
			row.append(Vector3(signf(c) * pow(absf(c), 0.90) * float(q[1]) * f, y, signf(s) * pow(absf(s), 0.90) * float(q[2]) * f + float(q[4])) * h)
		rows.append(row)
	p.sheet(key, rows, whole, -1.0, bool(o.get("both", false)))
	return rows


## the whole of it, h high to the crown of its skull; key what it is made of
static func orans(p: Kit, h: float, key := "gold.cast") -> void:
	# the skirt: thirteen falls and what lies between them
	var skirt := [[0.0, 0.178, 0.144, 0.30, 0.0], [0.012, 0.177, 0.143, 0.30, 0.0], [0.06, 0.168, 0.135, 0.29, 0.0], [0.13, 0.158, 0.126, 0.27, 0.0], [0.21, 0.147, 0.116, 0.245, 0.0], [0.30, 0.137, 0.107, 0.215, 0.0],
		[0.39, 0.127, 0.098, 0.165, 0.0], [0.47, 0.119, 0.091, 0.14, 0.0], [0.55, 0.108, 0.082, 0.11, 0.0]]
	_loft(p, key, skirt, h, 234, 13, 0.7, {"calm": 0.75})
	# the fall over it, from the belt to the hip, its edge rising and sinking with the folds
	var over := [[0.462, 0.137, 0.110, 0.19, 0.0], [0.466, 0.138, 0.111, 0.19, 0.0], [0.50, 0.132, 0.104, 0.165, 0.0], [0.54, 0.122, 0.094, 0.13, 0.0], [0.58, 0.110, 0.082, 0.09, 0.0], [0.610, 0.101, 0.074, 0.055, 0.0], [0.630, 0.095, 0.069, 0.04, 0.0]]
	_loft(p, key, over, h, 234, 17, 2.3, {"calm": 0.75, "hem": 0.020, "both": true})
	# the belt, wound twice, and its clasp: two shut lids
	for y: float in [0.624, 0.643]:
		_loft(p, "obs", [[y, 0.094, 0.068, 0.0, 0.0], [y + 0.002, 0.1035, 0.0765, 0.0, 0.0], [y + 0.015, 0.1035, 0.0765, 0.0, 0.0], [y + 0.017, 0.094, 0.068, 0.0, 0.0]], h, 72, 1, 0.0)
	for y: float in [0.622, 0.6415, 0.661]:
		_loft(p, key, [[y, 0.094, 0.068, 0.0, 0.0], [y + 0.0006, 0.1055, 0.0785, 0.0, 0.0], [y + 0.0030, 0.1055, 0.0785, 0.0, 0.0], [y + 0.0036, 0.094, 0.068, 0.0, 0.0]], h, 72, 1, 0.0)
	# the body: falls that come together under the belt and open toward the shoulders
	var rows: Array = []
	for q: Array in [[0.652, 0.094, 0.068], [0.672, 0.098, 0.0705], [0.700, 0.104, 0.0735], [0.735, 0.111, 0.0755], [0.768, 0.1155, 0.0735], [0.795, 0.114, 0.0680], [0.815, 0.103, 0.0605], [0.830, 0.080, 0.0530], [0.842, 0.058, 0.0480], [0.850, 0.050, 0.0450]]:
		var row := PackedVector3Array()
		var t := (float(q[0]) - 0.652) / 0.198
		for i in 157:
			var a := TAU * (i % 156) / 156.0
			var c := cos(a)
			var s := sin(a)
			var d := angle_difference(PI * 0.5 if s > 0.0 else -PI * 0.5, a)
			var amp := 0.075 * (1.0 - 0.55 * t) * smoothstep(0.02, 0.34, absf(d)) * smoothstep(PI * 0.5, PI * 0.5 - 0.22, absf(d))
			var f := 1.0 + amp * (pow(absf(sin(12.0 * d / (1.0 + 1.25 * t))), 0.6) - 1.0)
			row.append(Vector3(signf(c) * pow(absf(c), 0.86) * float(q[1]) * f, q[0], signf(s) * pow(absf(s), 0.92) * float(q[2]) * f) * h)
		rows.append(row)
	p.sheet(key, rows, true, -1.0)
	# the cloak: from the shoulders behind the arms to the hem, in nine great falls, a cord along its edges
	var cloak := [[0.018, 0.212, 0.206, 0.34, -0.006], [0.024, 0.212, 0.206, 0.34, -0.006], [0.10, 0.201, 0.192, 0.33, -0.006], [0.20, 0.188, 0.175, 0.31, -0.006], [0.32, 0.174, 0.156, 0.285, -0.006], [0.44, 0.160, 0.138, 0.25, -0.006], [0.56, 0.147, 0.120, 0.21, -0.006],
		[0.66, 0.136, 0.105, 0.165, -0.006], [0.74, 0.129, 0.093, 0.12, -0.004], [0.79, 0.122, 0.082, 0.075, -0.002], [0.818, 0.107, 0.070, 0.03, 0.0], [0.836, 0.084, 0.060, 0.0, 0.0]]
	var ck := _loft(p, key, cloak, h, 168, 21, 4.1, {"a0": PI + 0.10, "a1": TAU - 0.10, "both": true})
	for e: int in [0, 168]:
		var cord := PackedVector3Array()
		for r: PackedVector3Array in ck:
			cord.append(r[e])
		p.tube(key, cord, 0.0042 * h, 7)
	var hem := PackedVector3Array()
	for v: Vector3 in ck[1]:
		hem.append(v)
	p.tube(key, hem, 0.0030 * h, 6)
	# two bands from the collar down the front, black glass between gold edges, a bar at every hand's breadth
	var zf := func(y: float) -> float:
		var z := 0.0
		for q: Array in skirt + over + [[0.660, 0.0, 0.0785, 0.0, 0.0], [0.700, 0.0, 0.0750, 0.0, 0.0], [0.735, 0.0, 0.0770, 0.0, 0.0], [0.768, 0.0, 0.0750, 0.0, 0.0], [0.795, 0.0, 0.0700, 0.0, 0.0], [0.812, 0.0, 0.0640, 0.0, 0.0]]:
			if absf(float(q[0]) - y) < 0.0001:
				z = maxf(z, float(q[2]))
		return z
	for s: float in [-1.0, 1.0]:
		var st: Array = []
		var e0 := PackedVector3Array()
		var e1 := PackedVector3Array()
		var last := 0.0
		for y: float in [0.812, 0.795, 0.768, 0.735, 0.700, 0.660, 0.610, 0.58, 0.54, 0.50, 0.462, 0.39, 0.30, 0.21, 0.13, 0.06]:
			var z: float = float(zf.call(y)) + 0.0035
			if y < 0.462:      # (it hangs clear from the edge of the upper fall)
				z = maxf(z, last - (0.462 - y) * 0.02)
			else:
				last = z
			var x := s * (0.030 + 0.012 * (0.812 - y))
			st.append(PackedVector3Array([Vector3(x - 0.0125, y, z) * h, Vector3(x, y, z + 0.0012) * h, Vector3(x + 0.0125, y, z) * h]))
			e0.append(Vector3(x - 0.0130, y, z + 0.0006) * h)
			e1.append(Vector3(x + 0.0130, y, z + 0.0006) * h)
		p.sheet("obs", st, false, -1.0, true)
		p.tube(key, e0, 0.0022 * h, 6)
		p.tube(key, e1, 0.0022 * h, 6)
		for j in e0.size() - 1:
			var n := maxi(1, roundi((e0[j] - e0[j + 1]).length() / (0.052 * h)))
			for i in n:
				p.tube(key, PackedVector3Array([e0[j].lerp(e0[j + 1], float(i) / n), e1[j].lerp(e1[j + 1], float(i) / n)]), 0.0013 * h, 4)
	_collar(p, key, h)
	for s: float in [-1.0, 1.0]:
		_arm(p, key, h, s)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, EYE, 0.012) * h))
	Face.head(p, key, HW * h, 48, 80, true)
	Parts._wear(p, key, HW * h, 0, 36)
	hood(p, key, HW * h)
	crown(p, key, HW * h)
	p.pop()


## the head and shoulders over the gate: the ancestors' bust, with a crown that can be read from under it and a hood that is shut behind.
## `at` where its plinth stands and how many times the 1.15 m of a bust it is
static func bust(k: Kit, at: Transform3D, key := "gold.cast") -> void:
	var nm := Parts.bust(k, key, false, 0, true)
	k.part_far[nm] = 0.0
	k.put(nm, at)
	k.push(at * Transform3D(Basis.IDENTITY, Vector3(0, 0.695, 0.03)))
	hood(k, key, 0.205, true)
	crown(k, key, 0.205)
	k.pop()


## the cloth from the crown to the shoulders, in one piece round the back, in pleats, a cord along either edge. long: as far as the edge of the
## shoulders themselves and down behind them to the plinth (a bust seen from under it shows the sky between a hem and what the hem does not
## reach; and with its plinth behind a parapet it hovers)
static func hood(p: Kit, key: String, hw: float, long := false) -> void:
	var rows: Array = []
	var cut := [[1.02, 0.93, 0.02, 1.36], [0.62, 1.04, -0.04, 1.47], [0.12, 1.17, -0.14, 1.55], [-0.50, 1.30, -0.20, 1.55], [-1.12, 1.40, -0.18, 1.47], [-1.66, 1.46, -0.06, 1.38], [-2.02, 1.47, 0.05, 1.34]]
	if long:
		cut.append_array([[-2.28, 1.59, 0.03, 1.42], [-2.50, 1.66, 0.01, 1.47], [-2.68, 1.69, 0.00, 1.49], [-2.81, 1.70, 0.00, 1.50]])
	for q: Array in cut:
		var row := PackedVector3Array()
		for i in 105:
			var a := lerpf(-0.16, PI + 0.16, i / 104.0)
			var c := cos(a)
			var s := sin(a)
			var f := 1.0 + 0.030 * (1.0 if i % 4 < 2 else -1.0) * smoothstep(1.05, 0.5, float(q[0]))
			row.append(Vector3(signf(c) * pow(absf(c), 0.8) * float(q[1]) * f, q[0], (-signf(s) * pow(absf(s), 0.8) * (float(q[3]) + float(q[2])) * f if s > 0.0 else -s * 0.9) + float(q[2])) * hw)
		rows.append(row)
	p.sheet(key, rows, false, -1.0, true)
	for e: int in [0, 104]:
		var cord := PackedVector3Array()
		for r: PackedVector3Array in rows:
			cord.append(r[e])
		p.tube(key, cord, 0.055 * hw, 7)
	p.tube(key, rows[rows.size() - 1], 0.030 * hw, 5)


## a collar as broad as the shoulders, four rows of black and green glass with gold between
static func _collar(p: Kit, key: String, h: float) -> void:
	var y0 := [0.788, 0.803, 0.817, 0.831, 0.843]
	var hw := [0.127, 0.119, 0.105, 0.083, 0.058]
	var hd := [0.090, 0.0825, 0.0735, 0.0625, 0.0520]
	for j in 4:
		_loft(p, ["obs", "verd", "obs", "verd"][j], [[y0[j], hw[j], hd[j], 0.0, 0.002], [y0[j + 1], hw[j + 1], hd[j + 1], 0.0, 0.002]], h, 84, 1, 0.0)
	for j in 5:
		var r := 0.0034 if j in [0, 4] else 0.0020
		var ring := PackedVector3Array()
		for i in 84:
			var a := TAU * i / 84.0
			ring.append(Vector3(signf(cos(a)) * pow(absf(cos(a)), 0.90) * float(hw[j]), y0[j], signf(sin(a)) * pow(absf(sin(a)), 0.90) * float(hd[j]) + 0.002) * h)
		p.tube(key, ring, r * h, 7, true)


## one arm, s which side: the sleeve hangs from it in folds, open at its end; a forearm comes up out of it, and a hand with the palm to the front
static func _arm(p: Kit, key: String, h: float, s: float) -> void:
	var top := [[0.088, 0.812, -0.004], [0.118, 0.806, 0.000], [0.150, 0.778, 0.008], [0.182, 0.748, 0.018], [0.210, 0.730, 0.030], [0.232, 0.738, 0.044], [0.247, 0.762, 0.056]]      # over the arm, from the shoulder
	var bot := [[0.092, 0.700, -0.004], [0.120, 0.678, 0.000], [0.152, 0.630, 0.006], [0.186, 0.574, 0.014], [0.218, 0.524, 0.022], [0.246, 0.492, 0.030], [0.270, 0.478, 0.036]]      # ... and the lowest of the cloth
	var wid := [0.050, 0.047, 0.042, 0.039, 0.038, 0.0385, 0.040]
	var m := 40
	var ring := func(t: float, grow: float) -> PackedVector3Array:
		var j := mini(int(t), top.size() - 2)
		var u := t - j
		var T := Vector3(top[j][0], top[j][1], top[j][2]).lerp(Vector3(top[j + 1][0], top[j + 1][1], top[j + 1][2]), u)
		var B := Vector3(bot[j][0], bot[j][1], bot[j][2]).lerp(Vector3(bot[j + 1][0], bot[j + 1][1], bot[j + 1][2]), u)
		var w := lerpf(wid[j], wid[j + 1], u) + grow
		var row := PackedVector3Array()
		for i in m + 1:
			var a := TAU * (i % m) / m
			var v := 0.5 - 0.5 * cos(a)      # 0 over the arm, 1 at the lowest
			var side := sin(a)
			# (as thick as the arm above, below as thin as two cloths; its falls start at the elbow and run down it)
			var thick := lerpf(1.0, 0.36, smoothstep(0.22, 0.85, v))
			var fall := (pow(absf(sin(PI * (t * 1.22 + 0.42 * v + 0.10 * s))), 0.6) - 0.62) * smoothstep(0.16, 0.62, v) * 0.62
			var P := T.lerp(B, v) + Vector3(0, 0, signf(side) * pow(absf(side), 0.72) * w * (thick + fall * (1.0 if side > 0.0 else -1.0)))
			P.y += grow * (1.0 if v < 0.5 else -1.0)
			row.append(Vector3(P.x * s, P.y, P.z) * h)
		return row
	var rows: Array = []
	for i in 49:
		rows.append(ring.call(i * 6.0 / 48.0, 0.0))
	p.sheet(key, rows, true, s, false)
	# its lining, as far as one can see up it, and the cord round its mouth
	var inner: Array = []
	for i in 17:
		inner.append(ring.call(6.0 - i * 2.6 / 16.0, -0.0035))
	p.sheet("verd", inner, true, s, false)
	var mouth: PackedVector3Array = ring.call(6.0, -0.0014)
	mouth.remove_at(m)
	p.tube(key, mouth, 0.0040 * h, 7, true)
	# the arm in it
	var E := Vector3(0.222 * s, 0.700, 0.034)
	var W := Vector3(0.262 * s, 0.858, 0.078)
	p.tube(key, PackedVector3Array([E * h, E.lerp(W, 0.35) * h, E.lerp(W, 0.75) * h, W * h, (W + (W - E).normalized() * 0.012) * h]), [0.0260 * h, 0.0245 * h, 0.0190 * h, 0.0160 * h, 0.0160 * h], 18)
	for j in 3:      # three rings on the wrist
		var q := E.lerp(W, 0.80 + 0.07 * j)
		p.tube(key, PackedVector3Array([(q - (W - E).normalized() * 0.0022) * h, (q + (W - E).normalized() * 0.0022) * h]), 0.0205 * h, 18, true)
	_hand(p, key, h, W, s)


static func _hand(p: Kit, key: String, h: float, W: Vector3, s: float) -> void:
	var u := Vector3(0.12 * s, 1.0, 0.02).normalized()
	var n := (Vector3(-0.10 * s, 0.10, 1.0) - u * u.dot(Vector3(-0.10 * s, 0.10, 1.0))).normalized()      # out of the palm
	var t := u.cross(n) * s      # (away from the head, on either side)
	# the palm
	var rows: Array = []
	for q: Array in [[-0.004, 0.0150, 0.0135], [0.008, 0.0165, 0.0115], [0.022, 0.0215, 0.0098], [0.038, 0.0238, 0.0088], [0.050, 0.0236, 0.0076], [0.0565, 0.0205, 0.0052], [0.0585, 0.0120, 0.0020]]:
		var row := PackedVector3Array()
		for i in 25:
			var a := TAU * (i % 24) / 24.0
			var c := cos(a)
			var e := sin(a)
			var hollow := 0.0022 * maxf(e, 0.0) * (1.0 - c * c) * smoothstep(0.01, 0.03, float(q[0]))      # (it is hollow, a little)
			row.append((W + u * float(q[0]) + t * signf(c) * pow(absf(c), 0.78) * float(q[1]) + n * (signf(e) * pow(absf(e), 0.85) * float(q[2]) - hollow)) * h)
		rows.append(row)
	p.sheet(key, rows, true, -s, false)
	# four fingers, each with its three joints, a little apart and a little bent
	for q: Array in [[-0.0172, 0.0525, 0.0430, -0.13, 0.0], [-0.0060, 0.0555, 0.0485, -0.035, 0.03], [0.0055, 0.0545, 0.0450, 0.055, 0.06], [0.0165, 0.0490, 0.0350, 0.17, 0.10]]:
		var P := W + u * float(q[1]) + t * float(q[0])
		var L: float = q[2]
		var pts := PackedVector3Array([(P - u * 0.010) * h, P * h])
		var rad := PackedFloat32Array([0.0058, 0.0060])
		var bend := 0.02 + float(q[4])
		for j: Array in [[0.44, 0.0054, 0.0058], [0.31, 0.0048, 0.0051], [0.25, 0.0036, 0.0036]]:
			var d := (u * cos(bend) + n * sin(bend) + t * float(q[3])).normalized()
			pts.append((P + d * L * float(j[0]) * 0.5) * h)
			rad.append(float(j[1]))
			P += d * L * float(j[0])
			pts.append(P * h)
			rad.append(float(j[2]))
			bend += 0.13 + float(q[4])
		var rr: Array = []
		for r: float in rad:
			rr.append(r * h)
		p.tube(key, pts, rr, 12, true)
		p.ball(key, P * h, 0.0037 * h, 10)
	var P := W + u * 0.012 - t * 0.0150
	var d := (u * 0.72 - t * 0.66 + n * 0.30).normalized()
	var d2 := (u * 0.90 - t * 0.38 + n * 0.34).normalized()
	p.tube(key, PackedVector3Array([P * h, (P + d * 0.018) * h, (P + d * 0.026) * h, (P + d * 0.026 + d2 * 0.012) * h, (P + d * 0.026 + d2 * 0.023) * h]), [0.0088 * h, 0.0074 * h, 0.0068 * h, 0.0062 * h, 0.0046 * h], 12, true)
	p.ball(key, (P + d * 0.026 + d2 * 0.023) * h, 0.0047 * h, 10)


## the stepped crown for something seen from below: four steps, each taller than it is set back, so that all of them show over the first one's edge.
## In units of the head's half width hw, its middle at the origin. (The one a head wears at a man's height has three, and from the ground wore a cap)
static func crown(p: Kit, key: String, hw: float) -> void:
	var c := Vector2(0, -0.32 * hw)
	for q: Array in [[0.95, 0.98, 1.44], [0.81, 1.44, 1.94], [0.65, 1.94, 2.46], [0.47, 2.46, 3.00]]:
		var r: float = q[0]
		p.prism(key, Kit.cruci(r * hw, r * hw * 1.04, 1, 0.24 * hw * r, c), float(q[1]) * hw, float(q[2]) * hw, {"bot": true})
		p.prism("obs", Kit.cruci((r + 0.012) * hw, (r * 1.04 + 0.012) * hw, 1, 0.24 * hw * r, c), (float(q[2]) - 0.135) * hw, (float(q[2]) - 0.075) * hw, {"bot": true})
	p.taper(key, Kit.cruci(0.16 * hw, 0.16 * hw, 1, 0.05 * hw, c), 3.00 * hw, Kit.cruci(0.05 * hw, 0.05 * hw, 1, 0.016 * hw, c), 3.44 * hw, {"top": true})


## (for the turntable: the bust as it stands over the gate)
static func gate_bust(k: Kit) -> void:
	bust(k, Transform3D(Basis.from_scale(Vector3.ONE * 20.0), Vector3.ZERO))
