extends RefCounted
## THE TWO ROOMS BESIDE THE HALL (bn_z_dojo.gd). Their doors stand side by side in its east wall: weapons, and what comes of them. It saves carrying.
##   THE LONG WALL    sixteen metres of polished black, lit by one gutter of flames along its foot. Every weapon hangs on its own pale outline, so that what is
##                    out tonight is there too. Eight bays by what the thing is for; the ninth has eight empty pegs and two painted hands, and they fit
##   THE BONESETTER   the one white room: a table under one lamp of steel, a press with a shelf to each of the eight Kindnesses, eight cots, and in the
##                    ninth, with an arm in splints, the post that the novices strike

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const Relics := preload("res://black_ninth/bn_relics.gd")
const A := preload("res://black_ninth/bn_arms.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const Tread := preload("res://black_ninth/bn_tread.gd")

# the Long Wall: (9.4, -16, 16, 0)
const AX0 := 9.4
const AX1 := 16.0
const AH := 4.2
const BAY := 1.68
const Z0 := -15.50                   # the first bay's north edge; they go on southward
# the Bonesetter: (9.4, -34, 16, -17.4)
const BZ0 := -34.0
const BZ1 := -17.4
const BH := 3.6
const TABLE := Vector3(12.7, 0.0, -21.9)
const COTS := [-24.7, -27.0, -29.3, -31.6]


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)])


static func linen(m: Object) -> void:      # (washed often, never white. The course has some of it too)
	BnMats.variant(m, "c.sack", "d.linen", {"lib": "cloth.cotton.muslin", "tile": 0.45, "tint": "bfb196", "gain": 0.86, "nscale": 0.6})


static func materials(m: Object) -> void:
	linen(m)
	BnMats.variant(m, "c.sack", "d.sheet", {"lib": "cloth.cotton.muslin", "tile": 0.45, "tint": "6e3a30", "gain": 0.42, "nscale": 0.8})
	m.call("add", "d.mark", {"lib": "plaster", "tile": 0.7, "tint": "c9bda4", "gain": 0.9, "nscale": 0.3, "spec": 0.15})
	m.call("add", "d.lime", {"lib": "plaster", "tile": 1.9, "tint": "bdb29c", "gain": 0.86, "nscale": 0.7, "spec": 0.2})
	BnMats.variant(m, "h.violet", "h.arms", {"edge_w": 0.05, "edge": Vector3(0.42, 0.27, 0.09), "sway": 0.02})
	BnMats.page(m, "lend1", V(0.34, 0.46), 17, 8.0)
	BnMats.page(m, "lend2", V(0.34, 0.46), 9, 21.0)
	BnMats.page(m, "bone1", V(0.24, 0.34), 14, 33.0)
	BnMats.page(m, "bone2", V(0.24, 0.34), 14, 47.0)


## the pale shape a thing leaves on a wall: its own outline, a finger wider all round (part)
static func mark(k: Kit, nm: String, fat := 0.011) -> String:
	var name := "mark_" + nm
	if k.has_part(name):
		return name
	var src: Kit = k.parts[nm]
	var b: Object = k.part(name, 0.0).buf("d.mark")
	k.shadeless(name)
	var bv: PackedVector3Array = b.get("v")
	var bn: PackedVector3Array = b.get("n")
	var bt: PackedFloat32Array = b.get("t")
	var bu: PackedVector2Array = b.get("u")
	var bi: PackedInt32Array = b.get("i")
	for key: String in src.bufs:
		var s: Object = src.bufs[key]
		var v: PackedVector3Array = s.get("v")
		var n: PackedVector3Array = s.get("n")
		var i: PackedInt32Array = s.get("i")
		for t in range(0, i.size(), 3):
			var a := i[t]
			var c := i[t + 1]
			var d := i[t + 2]
			if n[a].z < -0.25 and n[c].z < -0.25 and n[d].z < -0.25:
				continue
			var q := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
			for j in 3:
				var e: int = [a, c, d][j]
				var o := V(n[e].x, n[e].y)
				var l := o.length()
				q[j] = V(v[e].x, v[e].y) + (o / l * fat * smoothstep(0.10, 0.55, l) if l > 0.05 else Vector2.ZERO)
			var area := ((q[1] as Vector2) - (q[0] as Vector2)).cross((q[2] as Vector2) - (q[0] as Vector2))
			if absf(area) < 2e-7:
				continue
			var base := bv.size()
			for j in 3:
				bv.append(W(q[j].x, q[j].y, 0.0016))
				bn.append(Vector3.BACK)
				for w: float in [1.0, 0.0, 0.0, 1.0]:
					bt.append(w)
				bu.append(V(q[j].x, -q[j].y))
			bi.append(base)
			bi.append(base + (2 if area > 0.0 else 1))
			bi.append(base + (1 if area > 0.0 else 2))
	b.set("v", bv)
	b.set("n", bn)
	b.set("t", bt)
	b.set("u", bu)
	b.set("i", bi)
	return name


## an open hand as a child draws one round its own, fingers up, the thumb toward -x; life size
static func hand(k: Kit, key: String, z0: float, z1: float, sx := 1.0) -> void:
	var all: Array = []
	for q: Array in [[V(-0.012, -0.020), V(0.012, 0.030), 0.043], [V(-0.030, 0.035), V(-0.040, 0.118), 0.0118], [V(-0.007, 0.045), V(-0.008, 0.137), 0.0122], [V(0.016, 0.042), V(0.022, 0.126), 0.0116], [V(0.036, 0.030), V(0.050, 0.096), 0.0100],
			[V(-0.030, -0.020), V(-0.082, 0.036), 0.0135], [V(0.004, -0.02), V(0.004, -0.09), 0.031]]:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		var r: float = q[2]
		var d := (b - a).normalized()
		var p := PackedVector2Array()
		for j in 9:
			p.append(b + d.rotated(-PI * 0.5 + PI * j / 8.0) * r)
		for j in 9:
			p.append(a + d.rotated(PI * 0.5 + PI * j / 8.0) * r * 1.06)
		all.append(p)
	var one: PackedVector2Array = all[0]
	for j in range(1, all.size()):
		one = Geometry2D.merge_polygons(one, all[j])[0]
	var out := PackedVector2Array()
	for p: Vector2 in one:
		out.append(V(p.x * sx, p.y))
	if sx < 0.0:
		out.reverse()
	O.slab(k, key, out, z0, z1)


const STEP := 0.10      # the step on which the harnesses stand


# ------------------------------------------------------------------ the Long Wall
static func long_wall(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var m: Object = z.get("mats")
	var at := V(12.7, -8.0)
	k.flat("f.board2", rect(AX0, -16.0, AX1, 0.0), 0.0)
	k.sol_floor(rect(AX0, -16.0, AX1, 0.0), 0.0, 0.5)
	# they go along the wall, and stop, and come back behind the bench; in the corners one could write
	Tread.way(k, PackedVector2Array([V(9.56, -14.93), V(11.2, -14.6), V(14.0, -13.6), V(14.15, -9.0), V(14.05, -4.2), V(13.9, -1.0)]), 0.0, 1.15)
	Tread.way(k, PackedVector2Array([V(10.9, -14.4), V(11.25, -11.0), V(11.2, -6.0), V(11.5, -2.6), V(13.6, -1.6)]), 0.0, 0.95)
	for q: Array in [[AX1 - 0.06, -15.94, -1.1, 1.5, 0.0], [AX1 - 0.06, -0.06, -1.2, -1.3, 0.0], [AX0 + 0.06, -0.06, 0.98, -1.6, STEP]]:
		Tread.corner(k, V(q[0], q[1]), q[2], q[3], q[4])
	k.wall("d.smoked", V(AX0, 0.0), V(AX0, -16.0), 0.5, 0.0, AH, [{"s": 14.95, "w": 1.6, "h": 2.6, "nosill": true}], {"at": at, "revkey": "n.lac"})
	k.wall("d.smoked", V(AX0, -16.0), V(AX1, -16.0), 0.5, 0.0, AH, [], {"at": at})
	k.wall("d.smoked", V(AX1, 0.0), V(AX0, 0.0), 0.5, 0.0, AH, [], {"at": at})
	k.wall("n.lac", V(AX1, -16.0), V(AX1, 0.0), 0.5, 0.0, AH, [], {"at": at})
	for q: Array in [[V(AX0, 0), V(AX0, -14.15)], [V(AX0, -15.75), V(AX0, -16)], [V(AX0, -16), V(AX1, -16)], [V(AX1, -16), V(AX1, 0)], [V(AX1, 0), V(AX0, 0)]]:
		k.sweep("n.bas", PackedVector2Array([q[0], q[1]]), PackedVector2Array([V(0.05, 0.0), V(0.05, 0.10), V(0.0, 0.12)]), 0.0, {"at": at})
	k.flat("d.storm", rect(AX0, -16.0, AX1, 0.0), AH, false)
	for j in 8:
		O.beam(k, V(AX0, -15.0 + 2.0 * j), V(AX1, -15.0 + 2.0 * j), AH + 0.02, 0.34, 0.26, {"hue": "violet", "bay": 2.2})
	# the wall is laid out: a gilt line round each of the nine, and one black rib between two
	for j in 10:
		var zz := Z0 + BAY * j
		k.bx("n.lac", AX1 - 0.030, 0.12, zz - 0.035, AX1, 3.80, zz + 0.035, 0.010, "e")
		k.bx("n.giltb", AX1 - 0.034, 0.12, zz - 0.006, AX1 - 0.029, 3.80, zz + 0.006, 0.0, "etb")
	for y: float in [0.34, 3.74]:
		k.bx("n.giltb", AX1 - 0.007, y - 0.005, Z0, AX1, y + 0.005, Z0 + BAY * 9.0, 0.0, "ens")
	k.bx("n.lac", AX1 - 0.075, 3.80, -16.0, AX1, 3.86, 0.0, 0.010, "ens")
	k.bx("n.giltb", AX1 - 0.080, 3.822, -16.0, AX1 - 0.074, 3.838, 0.0, 0.0, "ens")
	# what is taken along on the great raid and on the small one goes out with them: nodes of their own, for whoever minds the clock
	var great := Kit.new()
	var small := Kit.new()
	var hung := {"n": 0}
	var hang := func(j: int, u: float, v: float, nm: String, roll := 0.0, who := 0) -> void:      # who: 0 at home, 1 out for good, 2 the great raid's, 3 the small one's
		var base := Transform3D(Basis(Vector3.UP, -PI * 0.5), W(AX1, 0, Z0 + BAY * (j + 0.5)))
		var t := base * Transform3D(Basis(Vector3.BACK, roll), W(u, v, 0.0))
		k.put(mark(k, nm), t)
		var on := t * Transform3D(Basis.IDENTITY, W(0, 0, 0.022))
		if who == 0:
			k.put(nm, on)
		elif who > 1:
			var g := great if who == 2 else small
			if not g.has_part(nm):
				g.parts[nm] = k.parts[nm]
				g.part_far[nm] = 0.0
			g.put(nm, on)
		hung["n"] = int(hung["n"]) + 1
	var peg := k.part("wallpeg", 16.0)
	k.shadeless("wallpeg")
	peg.lathe_z("n.iron", W(0, 0, 0.050), 0.0075, 0.050, 8)
	peg.lathe_z("n.giltb", W(0, 0, 0.056), 0.0115, 0.008, 8)
	var pegs := func(j: int, pts: Array) -> void:
		for q: Vector2 in pts:
			k.put("wallpeg", Transform3D(Basis(Vector3.UP, -PI * 0.5), W(AX1, 0, Z0 + BAY * (j + 0.5))) * Transform3D(Basis.IDENTITY, W(q.x, q.y, 0.0)))
	# 1 what one hears     2 what one sees     3 what one does not
	for j in 8:
		var y := 0.72 + 0.375 * j
		hang.call(0, 0.0, y, A.sabre(k), 0.0 if j % 2 == 0 else PI, [0, 2, 2, 0, 1, 2, 2, 0][j])
		pegs.call(0, [V(-0.26, y - 0.028), V(0.26, y - 0.028)])
		hang.call(1, 0.0, y, A.sword(k), PI if j % 2 == 0 else 0.0, [0, 3, 0, 3, 0, 0, 1, 0][j])
		pegs.call(1, [V(-0.24, y - 0.022), V(0.24, y - 0.022)])
	hang.call(2, 0.0, 2.40, A.katar(k), -PI * 0.5)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		hang.call(2, cos(a) * 0.52, 2.40 + sin(a) * 0.52, A.dagger(k), a, [0, 3, 0, 3, 0, 3, 1, 0][j])
	for j in 6:
		hang.call(2, (float(j % 3) - 1.0) * 0.50, 0.80 + 0.36 * (j / 3), [A.katar(k), A.dagger(k)][(j + j / 3) % 2], PI * 0.5 if (j + j / 3) % 2 == 0 else 0.0)
	# 4 what is over before it is heard
	for j in 4:
		hang.call(3, 0.0, 3.36 - 0.34 * j, A.bow(k), 0.0, [2, 0, 2, 2][j])
		pegs.call(3, [V(-0.20, 3.36 - 0.34 * j + 0.004), V(0.20, 3.36 - 0.34 * j + 0.004)])
		hang.call(3, -0.57 + 0.38 * j, 1.28, A.quiver(k), -PI * 0.5, [2, 0, 2, 1][j])
		pegs.call(3, [V(-0.57 + 0.38 * j, 1.70)])
	# 5 what is said beforehand: eight shields, and the ninth's place
	for j in 9:
		hang.call(4, (float(j % 3) - 1.0) * 0.535, 3.08 - 1.02 * (j / 3), A.shield(k, 0.25), 0.0, 1 if j == 8 else [2, 0, 0][j % 3])
	# 6 what is for doors
	for j in 4:
		hang.call(5, -0.57 + 0.38 * j, 2.72, A.axe(k), PI * 0.5, [0, 0, 1, 0][j])
		hang.call(5, -0.57 + 0.38 * j, 1.32, A.mace(k), PI * 0.5)
		pegs.call(5, [V(-0.57 + 0.38 * j - 0.03, 2.92), V(-0.57 + 0.38 * j - 0.03, 1.50)])
	# 7 what is for keeping one's distance
	for j in 8:
		hang.call(6, -0.665 + 0.19 * j, 1.86, A.spear(k) if j % 2 == 0 else A.staff(k), PI * 0.5, [2, 0, 2, 0, 0, 0, 2, 0][j])
	for y: float in [1.16, 2.52]:
		k.push(k.at(W(AX1, 0, Z0 + BAY * 6.5), -PI * 0.5))
		k.bx("n.lac", -0.78, y - 0.022, 0.0, 0.78, y + 0.022, 0.020, 0.005, "n")
		k.pop()
	# 8 what is for walls
	for j in 2:
		hang.call(7, -0.38 + 0.76 * j, 3.02, A.hook(k), 0.0, [0, 3][j])
	for j in 4:
		hang.call(7, (-0.38 + 0.76 * (j % 2)), 2.16 - 0.46 * (j / 2), A.claws(k), 0.0, [3, 0, 0, 3][j])
	for j in 2:
		hang.call(7, -0.38 + 0.76 * j, 1.02, A.pot(k))
	for q: Array in [["ArmsGreat", great], ["ArmsSmall", small]]:
		var kit: Kit = q[1]
		var n: Node3D = z.call("mover", q[0], kit, Transform3D.IDENTITY)
		z.set_meta(q[0], n)
	# 9 eight pegs, and two hands. They are at the height of anybody's
	var nine := Z0 + BAY * 8.5
	for j in 8:
		pegs.call(8, [V(-0.595 + 0.17 * j, 2.60)])
	k.push(k.at(W(AX1, 0, nine), -PI * 0.5))
	for s: float in [-1.0, 1.0]:
		k.push(k.at(W(s * 0.235, 1.42, 0.0)))
		hand(k, "d.mark", 0.0, 0.0022, s)
		k.pop()
	k.pop()
	var cuffs: Array = []
	for s: float in [-1.0, 1.0]:
		var c := Kit.new()
		var pts := PackedVector3Array()
		for j in 13:
			var a := PI * j / 12.0
			pts.append(W(-cos(a) * 0.048, 0.0, sin(a) * 0.058))
		c.tube("n.iron2", pts, 0.0075, 7)
		c.tube("n.iron2", PackedVector3Array([W(-0.062, 0, 0), W(0.062, 0, 0)]), 0.006, 7, true)
		var t := k.at(W(AX1, 0, nine), -PI * 0.5) * Transform3D(Basis.IDENTITY, W(s * 0.239, 1.335, -0.052))
		cuffs.append([z.call("mover", "Cuff%d" % int(s), c, t), t])
	var st := {"t": -1.0, "held": 0.0}
	z.call("tick", func(dt: float) -> void:
		var want := 1.0 if float(st["t"]) >= 0.0 else 0.0
		if float(st["t"]) >= 0.0:
			st["t"] = float(st["t"]) - dt
		var h := move_toward(float(st["held"]), want, dt * (14.0 if want > 0.5 else 3.0))
		if h != float(st["held"]):
			st["held"] = h
			for c: Array in cuffs:
				(c[0] as Node3D).transform = (c[1] as Transform3D) * Transform3D(Basis.IDENTITY, W(0, 0, 0.056 * h)))
	z.call("use", W(AX1 - 0.05, 1.42, nine), "Put your hands in them", func(_c: Dictionary) -> bool:
		var a := _me(z)
		var to := W(AX1 - 0.52, a.y, nine)
		st["t"] = 6.0
		host.call("sound", "latch", z.transform * W(AX1, 1.4, nine), 1.0)
		var first := not bool(host.call("flag", "arms.hands", false))
		host.call("haul_in", "dojo", [a, to, to + W(0.004, 0, 0)], 6.2, {"look": W(AX1, 1.44, nine), "then": func() -> void:
			host.call("sound", "latch", z.transform * W(AX1, 1.4, nine), 0.8)
			if first:
				host.call("set_flag", "arms.hands", true)
				host.call("give", "caltrop", 1)
				host.call("toast", "Two hands", "They fit; they fit everybody. And then something in the wall has one by the wrists, for as long as it takes to think of what is behind one.\n\nIt lets go. There is a caltrop in your left hand.", 9.0)
			else:
				host.call("toast", "Two hands", "It let go a little sooner this time, or it seemed so.", 5.0)})
		return true, {"kind": "use", "id": "hands", "reach": 1.9, "name": "Two painted hands", "sub": "Under eight empty pegs", "box": [AX1 - 0.02, 1.30, nine - 0.34, AX1 + 0.01, 1.58, nine + 0.34]})
	# the gutter of flames along its foot
	k.push(k.at(W(15.22, 0, -8.0), PI * 0.5))
	k.sweep("n.iron2", PackedVector2Array([V(-7.6, 0), V(7.6, 0)]), PackedVector2Array([V(-0.095, 0.055), V(-0.105, 0.155), V(-0.095, 0.155), V(-0.085, 0.075), V(0.085, 0.075), V(0.095, 0.155), V(0.105, 0.155), V(0.095, 0.055)]), 0.0, {"at": V(0, 5)})
	k.quad("obs", W(-7.6, 0.120, 0.088), W(7.6, 0.120, 0.088), W(7.6, 0.120, -0.088), W(-7.6, 0.120, -0.088), Vector3.UP)
	for s: float in [-1.0, 1.0]:
		k.bx("n.iron2", s * 7.6 - 0.008, 0.055, -0.105, s * 7.6 + 0.008, 0.155, 0.105)
	for j in 10:
		k.bx("n.iron", -7.3 + 1.622 * j - 0.02, 0.0, -0.11, -7.3 + 1.622 * j + 0.02, 0.058, 0.11, 0.004)
	k.sol_box(-7.6, 0.0, -0.11, 7.6, 0.16, 0.11)
	for j in 28:
		var x := -7.35 + 14.7 * j / 27.0
		k.lathe_at("n.iron", V(x, 0.0), PackedVector2Array([V(0.012, 0.118), V(0.012, 0.150), V(0.007, 0.152)]), 8)
		k.put(O.flame(k, 0.024 + 0.008 * P.h1(j, 3), 0.085 + 0.045 * P.h1(j, 7)), k.at(W(x, 0.142, 0)))
	k.pop()
	# opposite, on a step of their own, eight harnesses that look at it; the ninth is a sash, folded. (The step's gilt edge faces the flames: it is the line that this
	# side of the room has in the dark, where the boards are black)
	k.sb("n.lac", AX0 + 0.04, 0.0, -13.66, 10.50, STEP, -0.04, 0.010)
	k.bx("n.giltb", 10.490, STEP - 0.034, -13.64, 10.506, STEP - 0.013, -0.045, 0.003)
	k.sol_box(AX0, 0.0, -13.66, 10.50, STEP, 0.0)
	for j in 8:
		k.put(A.harness(k, j % 3 != 1), k.at(W(10.02, STEP, -13.05 + 1.46 * j), PI * 0.5 + 0.06 * (P.h1(j, 9) - 0.5)))
		k.sol_cyl(W(10.02, 0, -13.05 + 1.46 * j), 0.27, 1.5 + STEP)
	k.push(k.at(W(10.02, STEP, -13.05 + 1.46 * 8.0), PI * 0.5))
	k.sb("n.lac", -0.22, 0.0, -0.20, 0.22, 0.34, 0.20, 0.010)
	k.bx("n.giltb", -0.224, 0.29, -0.204, 0.224, 0.302, 0.204)
	for j in 4:
		k.bx("c.violet", -0.15 + 0.004 * j, 0.34 + 0.016 * j, -0.10 + 0.005 * j, 0.15 - 0.006 * j, 0.355 + 0.016 * j, 0.10 - 0.003 * j, 0.005)
	k.pop()
	# the bench: stones, oil, a sabre half done, and the book in which one signs for it
	k.push(k.at(W(12.55, 0.0, -7.9), PI * 0.5))
	k.put(P.lowtable(k, 3.0, 0.80, 0.78), Transform3D.IDENTITY)
	k.push(k.at(W(0, 0.78, 0)))
	k.bx("d.hide", -1.40, 0.0, -0.33, 0.55, 0.006, 0.33, 0.002)
	k.put(A.sabre(k, true), Transform3D(Basis(Vector3.UP, 0.10) * Basis(Vector3.RIGHT, -PI * 0.5), W(-0.42, 0.010, 0.08)))
	for q: Array in [[-1.18, -0.20, 0.3, "n.slate"], [-0.86, -0.22, -0.1, "n.stone"], [0.30, -0.20, 0.2, "n.dry"]]:
		k.push(k.at(W(q[0], 0.006, q[1]), q[2]))
		k.bx("n.pale", -0.125, 0.0, -0.045, 0.125, 0.018, 0.045, 0.003)
		k.bx(q[3], -0.100, 0.018, -0.032, 0.100, 0.048, 0.032, 0.004)
		k.pop()
	k.lathe_at("n.brz", V(-0.10, -0.22), PackedVector2Array([V(0.0, 0.006), V(0.034, 0.006), V(0.052, 0.030), V(0.048, 0.058), V(0.022, 0.078), V(0.024, 0.092), V(0.018, 0.092), V(0.0, 0.085)]), 16)
	for q: Array in [[0.05, -0.12, 0.0], [0.11, -0.17, 0.9]]:
		k.push(k.at(W(q[0], 0.006, q[1]), q[2]))
		k.bx("n.felt", -0.06, 0.0, -0.05, 0.06, 0.012, 0.05, 0.005)
		k.pop()
	k.push(k.at(W(1.02, 0.0, 0.0), 0.05))
	k.bx("n.lac", -0.40, 0.0, -0.27, 0.40, 0.020, 0.27, 0.005)
	k.push(k.at(W(0, 0.020, 0)))
	Relics.open_book(k, 0.70, 0.48, BnMats.page(m, "lend1", V(0.34, 0.46), 17, 8.0), BnMats.page(m, "lend2", V(0.34, 0.46), 9, 21.0))
	k.pop()
	k.pop()
	O.light_butter(k, W(0.56, 0.0, -0.24), 0.0, 1.5)
	k.pop()
	k.pop()
	z.call("omni", W(12.80, 1.05, -8.46), Color(1.0, 0.74, 0.46), 1.5, 6.5, {"spec": 0.08, "fog": 0.2})
	for q: Array in [[11.75, -8.6, 0.2], [11.72, -6.9, -0.1]]:
		k.put(stool(k), k.at(W(q[0], 0.0, q[1]), q[2]))
	_grindstone(z, k, W(12.6, 0.0, -3.1))
	# racks for what is brought back in the night, and a drawer of small things
	k.push(k.at(W(12.9, 0.0, -15.98)))
	A.stand(k, 1.9, [A.spear(k), A.spear(k), A.staff(k), A.spear(k), "", A.staff(k), A.spear(k), A.spear(k)], {"n": 9, "long": 2.24})
	k.pop()
	# at the far end the house's own banner, and the wheel in iron before it
	O.hanging(k, m, "h.arms", 2.3, 3.2, {"p": W(12.7, 3.62, -0.03), "yaw": PI, "n": 14})
	k.push(k.at(W(12.7, 2.08, -0.22), PI))
	O.wheel(k, 0.86, {"thick": 0.05, "rim": "n.iron", "spoke": "n.blade2", "iron": "n.iron2", "beads": false})
	k.pop()
	var fire := Color(1.0, 0.72, 0.44)
	z.call("area", W(15.22, 0.22, -8.0), W(0.42, 1.0, 0.0), 14.8, 0.16, fire, 13.0, 9.0, {"spec": 0.5, "fog": 0.2, "att": 1.0, "name": "Gutter"})
	z.call("area", W(15.15, 0.30, -8.0), W(-1.0, 0.34, 0.0), 14.8, 0.16, fire, 6.5, 11.0, {"spec": 0.10, "fog": 0.15, "att": 0.9, "name": "GutterBack"})
	z.call("bounce", W(13.75, 2.1, -8.0), W(9.0, 4.5, 18.0), {"energy": 1.35, "prop": 0.6, "without": ["flame"], "once": true})
	z.call("probe", W(12.7, 1.6, -8.0), W(6.6, 5.24, 16.0), {"off": W(-0.8, 0.0, 0), "far": 40.0})      # (its box goes a metre below the floor: what lies in its last metre mirrors nothing)
	z.set_meta("arms_hung", hung["n"])


static func _me(z: Node3D) -> Vector3:
	return z.transform.affine_inverse() * ((z.get("host") as Node).get("walker") as Node3D).global_position


## the stone one turns with the foot; it throws sparks as long as it runs
static func _grindstone(z: Node3D, k: Kit, p: Vector3) -> void:
	var host: Node = z.get("host")
	k.push(k.at(p, 0.5))
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", -0.42, 0.56, s * 0.17 - 0.03, 0.78, 0.62, s * 0.17 + 0.03, 0.008)
		for q: Array in [[-0.36, 0.05], [0.36, 0.05], [0.72, 0.04]]:
			k.bx("n.lac", float(q[0]) - q[1] * 0.8, 0.0, s * 0.17 - 0.028, float(q[0]) + q[1] * 0.8, 0.57, s * 0.17 + 0.028, 0.006)
		k.bx("n.lac", -0.40, 0.14, s * 0.17 - 0.018, 0.74, 0.18, s * 0.17 + 0.018, 0.005)
	k.bx("n.lac", 0.44, 0.62, -0.20, 0.84, 0.66, 0.20, 0.010)      # where one sits
	k.bx("n.iron", -0.26, 0.24, -0.09, 0.26, 0.255, 0.09)      # the trough
	for s: float in [-1.0, 1.0]:
		k.bx("n.iron", -0.26, 0.255, s * 0.09 - 0.006, 0.26, 0.40, s * 0.09 + 0.006)
		k.bx("n.iron", s * 0.26 - 0.006, 0.255, -0.09, s * 0.26 + 0.006, 0.40, 0.09)
	k.quad("obs", W(-0.255, 0.37, 0.085), W(0.255, 0.37, 0.085), W(0.255, 0.37, -0.085), W(-0.255, 0.37, -0.085), Vector3.UP)
	k.bx("n.lac", 0.05, 0.05, -0.06, 0.50, 0.075, 0.06, 0.005)      # the treadle
	k.sol_box(-0.45, 0.0, -0.22, 0.86, 0.72, 0.22)
	var q := Kit.new()
	q.lathe_z("n.stone", W(0, 0, -0.040), 0.30, 0.080, 40, true)
	q.lathe_z("n.iron", W(0, 0, -0.055), 0.045, 0.110, 12, true)
	q.lathe_z("n.iron", W(0, 0, -0.21), 0.014, 0.42, 8, true)
	q.tube("n.iron", PackedVector3Array([W(0, 0, 0.205), W(0.09, 0, 0.205), W(0.09, 0, 0.245)]), 0.009, 6, true)
	var hub: Transform3D = k.xf * Transform3D(Basis.IDENTITY, W(0, 0.64, 0))
	var wheel: Node3D = z.call("mover", "Grindstone", q, hub)
	k.pop()
	var sp := GPUParticles3D.new()
	sp.name = "Sparks"
	sp.amount = 90
	sp.lifetime = 0.42
	sp.local_coords = false
	sp.emitting = false
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(-0.92, 0.42, 0.0)
	pm.spread = 13.0
	pm.initial_velocity_min = 2.2
	pm.initial_velocity_max = 4.6
	pm.gravity = Vector3(0, -7.0, 0)
	pm.scale_min = 0.5
	pm.scale_max = 1.2
	pm.particle_flag_align_y = true
	sp.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.0035, 0.055)
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.albedo_color = Color(3.2, 1.55, 0.45)
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	mt.billboard_keep_scale = true
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	qm.material = mt
	sp.draw_pass_1 = qm
	sp.transform = hub * Transform3D(Basis.IDENTITY, W(-0.05, 0.300, 0.0))
	z.add_child(sp)
	var st := {"w": 0.0, "a": 0.0}
	z.call("tick", func(dt: float) -> void:
		var w: float = st["w"]
		if w <= 0.0:
			return
		st["a"] = float(st["a"]) + w * dt
		st["w"] = maxf(0.0, w - dt * 2.6)
		wheel.transform = hub * Transform3D(Basis(Vector3.BACK, float(st["a"])), Vector3.ZERO)
		sp.emitting = float(st["w"]) > 5.0)
	z.call("use", hub * W(0.0, 0.10, 0.0), "Turn the stone", func(_c: Dictionary) -> bool:
		st["w"] = 16.0
		host.call("sound", "wheel", z.transform * hub.origin, 0.8)
		return true, {"kind": "use", "id": "stone", "reach": 1.9, "name": "A grindstone", "sub": "One sits down to it. It is the only thing here that is done sitting"})


## a stool of black wood on three legs, 0.43 high (part)
static func stool(k: Kit) -> String:
	if not k.has_part("stool43"):
		var p := k.part("stool43", 0.0)
		p.lathe("n.tar", PackedVector2Array([V(0.0, 0.392), V(0.150, 0.392), V(0.172, 0.402), V(0.172, 0.402), V(0.172, 0.420), V(0.172, 0.420), V(0.160, 0.430), V(0.05, 0.426), V(0.0, 0.424)]), 20)
		p.lathe("n.giltb", PackedVector2Array([V(0.1725, 0.407), V(0.1735, 0.411), V(0.1725, 0.415)]), 20)
		for j in 3:
			var a := TAU * j / 3.0 + 0.4
			p.tube("n.tar", PackedVector3Array([W(cos(a) * 0.085, 0.400, sin(a) * 0.085), W(cos(a) * 0.172, 0.0, sin(a) * 0.172)]), [0.019, 0.016], 7, true)
			var b := a + TAU / 3.0
			p.tube("n.tar", PackedVector3Array([W(cos(a) * 0.140, 0.150, sin(a) * 0.140), W(cos(b) * 0.140, 0.150, sin(b) * 0.140)]), 0.009, 6)
		p.sol_cyl(W(0, 0, 0), 0.16, 0.43)
	return "stool43"


# ------------------------------------------------------------------ the Bonesetter
## a cot (part): its head at the origin's wall side, 1.96 long toward +z, 0.84 wide; kind 0 made, 1 slept in, 2 stripped
static func cot(k: Kit, kind := 0, key := "n.felt") -> String:
	var nm := "cot%d%s" % [kind, "" if key == "n.felt" else key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	for s: float in [-1.0, 1.0]:
		p.bx("n.lac", s * 0.40 - 0.022, 0.27, 0.02, s * 0.40 + 0.022, 0.35, 1.96, 0.007)
		for z: float in [0.05, 1.92]:
			p.bx("n.lac", s * 0.40 - 0.030, 0.0, z - 0.030, s * 0.40 + 0.030, 0.62 if z < 1.0 else 0.42, z + 0.030, 0.008)
			p.lathe_at("n.giltb", V(s * 0.40, z), PackedVector2Array([V(0.026, 0.62 if z < 1.0 else 0.42), V(0.030, 0.635 if z < 1.0 else 0.435), V(0.0, 0.66 if z < 1.0 else 0.46)]), 8)
	for z: float in [0.05, 1.92]:
		p.bx("n.lac", -0.38, 0.27, z - 0.016, 0.38, 0.35, z + 0.016, 0.005)
	p.bx("n.lac", -0.38, 0.50, 0.036, 0.38, 0.57, 0.062, 0.006)
	for j in 9:      # its ropes
		p.tube("n.rope", PackedVector3Array([W(-0.39, 0.315, 0.16 + 0.21 * j), W(0.39, 0.315, 0.16 + 0.21 * j)]), 0.0065, 5)
	if kind == 2:
		p.bx("c.sack", -0.35, 0.325, 0.08, 0.35, 0.44, 0.50, 0.03)      # the sack, rolled up to the head
	else:
		p.bx("c.sack", -0.375, 0.325, 0.07, 0.375, 0.425, 1.90, 0.035)
	# a hard pillow
	var rows: Array = []
	if kind != 2:
		for r in 7:
			var row := PackedVector3Array()
			var t := r / 6.0 - 0.5
			for c in 9:
				var u := c / 8.0 - 0.5
				row.append(W(u * 0.52, 0.425 + 0.085 * sqrt(maxf(0.0, 1.0 - pow(absf(u) * 2.0, 3.0))) * sqrt(maxf(0.0, 1.0 - pow(absf(t) * 2.0, 3.0))), 0.24 + t * 0.26))
			rows.append(row)
		p.sheet("d.linen", rows, false, -1.0)
	rows = []
	var n := 15
	for r in n + 1:      # a blanket: made, or thrown back
		var t := r / float(n)
		var row := PackedVector3Array()
		for c in 17:
			var u := c / 16.0 * 2.0 - 1.0
			if kind == 0:
				var x := clampf(u * 0.60, -0.405, 0.405)
				var dr := maxf(0.0, absf(u) * 0.60 - 0.405)
				row.append(W(x + signf(u) * (0.012 + 0.010 * sin(t * 21.0 + u)) * minf(1.0, dr * 14.0), 0.438 + 0.006 * sin(u * 5.0 + t * 9.0) - dr, lerpf(0.52, 1.93, t)))
			else:
				var zz := lerpf(1.18, 1.94, t)
				var f := absf(sin(t * 8.5 + u * 1.7)) * 0.075 * (1.0 - t * 0.7) + 0.03 * absf(sin(u * 4.3 + t * 3.0)) * (1.0 - t)
				var dr := maxf(0.0, u * 0.66 + 0.05 * sin(t * 5.0) - 0.405)
				row.append(W(clampf(u * 0.52 + 0.10 * (1.0 - t) + 0.05 * sin(t * 5.0), -0.36, 0.415), 0.442 + f * (1.0 if dr <= 0.0 else 0.3) - dr * 1.4, zz + 0.05 * sin(u * 3.0)))
		rows.append(row)
	if kind != 2:
		p.sheet(key if kind == 0 or key != "n.felt" else "c.wool", rows, false, -1.0, true)
	else:
		for j in 4:      # folded at the foot
			p.bx("n.felt", -0.24 + 0.006 * j, 0.33 + 0.024 * j, 1.52 + 0.004 * j, 0.24 - 0.004 * j, 0.353 + 0.024 * j, 1.86 - 0.006 * j, 0.008)
	p.sol_box(-0.42, 0.0, 0.0, 0.42, 0.50, 1.96)
	return nm


## a curtain of the hall's violet on a black rail from a to b (floor points), y0 to y1, drawn a little together
static func curtain(k: Kit, key: String, a: Vector2, b: Vector2, y0: float, y1: float, seed := 0) -> void:
	k.tube("n.lac", PackedVector3Array([W(a.x, y1 + 0.035, a.y), W(b.x, y1 + 0.035, b.y)]), 0.016, 7, true)
	var d := b - a
	var L := d.length()
	d /= L
	var nn := V(-d.y, d.x)
	var rows: Array = []
	var n := int(L / 0.045)
	for r in 7:
		var t := r / 6.0
		var row := PackedVector3Array()
		for c in n + 1:
			var u := float(c) / n * L * (0.94 + 0.02 * t)
			var f := 0.038 * sin(u * 34.0 + 0.8 * sin(u * 5.0 + seed)) * (0.55 + 0.45 * t) + 0.012 * sin(u * 9.0 + t * 2.0 + seed)
			var q := a + d * u + nn * f
			row.append(W(q.x, lerpf(y1, y0, t) + 0.01 * sin(u * 17.0) * t, q.y))
		rows.append(row)
	k.sheet(key, rows, false, 1.0, true)
	var m := int(L / 0.17)
	for j in m + 1:
		var q := a + d * (0.02 + (L * 0.94 - 0.04) * j / m)
		k.push(k.at(W(q.x, y1 + 0.035, q.y), atan2(nn.x, nn.y) + PI * 0.5))
		k.tube("n.iron", PackedVector3Array([W(0, 0.022, 0), W(0, 0, 0.022), W(0, -0.030, 0.004), W(0, 0, -0.020), W(0, 0.022, 0)]), 0.0022, 4)
		k.pop()


static func bonesetter(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var m: Object = z.get("mats")
	var at := V(12.7, -26.0)
	k.flat("f.board", rect(AX0, BZ0, AX1, BZ1), 0.0)
	k.sol_floor(rect(AX0, BZ0, AX1, BZ1), 0.0, 0.5)
	k.wall("d.lime", V(AX0, BZ1), V(AX0, BZ0), 0.5, 0.0, BH, [{"s": 1.1, "w": 1.3, "h": 2.3, "nosill": true}], {"at": at, "revkey": "n.lac"})
	k.wall("d.lime", V(AX0, BZ0), V(AX1, BZ0), 0.5, 0.0, BH, [], {"at": at})
	k.wall("d.lime", V(AX1, BZ0), V(AX1, BZ1), 0.5, 0.0, BH, [], {"at": at})
	k.wall("d.lime", V(AX1, BZ1), V(AX0, BZ1), 0.5, 0.0, BH, [], {"at": at})
	k.flat("d.lime", rect(AX0, BZ0, AX1, BZ1), BH, false)
	for q: Array in [[V(AX0, BZ1), V(AX0, -17.85)], [V(AX0, -19.15), V(AX0, BZ0)], [V(AX0, BZ0), V(AX1, BZ0)], [V(AX1, BZ0), V(AX1, BZ1)], [V(AX1, BZ1), V(AX0, BZ1)]]:
		k.sweep("n.bas", PackedVector2Array([q[0], q[1]]), PackedVector2Array([V(0.04, 0.0), V(0.04, 0.14), V(0.0, 0.16)]), 0.0, {"at": at})
	for j in 8:
		O.beam(k, V(AX0, -32.75 + 2.3 * j), V(AX1, -32.75 + 2.3 * j), BH + 0.01, 0.28, 0.20, {"hue": "violet", "bay": 3.0})
	for j in 5:
		for x: float in [AX0, AX1]:
			var s := signf(12.7 - x)
			k.bx("n.lac", minf(x, x + s * 0.09), 0.0, -32.75 + 2.3 * j - 0.08, maxf(x, x + s * 0.09), BH - 0.27, -32.75 + 2.3 * j + 0.08, 0.008)
	# eight cots, and curtains between them
	for j in 4:
		for s: float in [-1.0, 1.0]:
			var x := AX0 + 0.12 if s < 0.0 else AX1 - 0.12
			var i := j * 2 + int(s > 0.0)
			k.put(cot(k, [0, 1, 0, 2, 1, 0, 0, 1][i]), k.at(W(x, 0, COTS[j]), PI * 0.5 if s < 0.0 else -PI * 0.5))
			k.push(k.at(W(x + (0.24 if s < 0.0 else -0.24), 0.0, float(COTS[j]) - 0.72), 0.0))
			if i % 3 != 1:
				k.put(stool(k), k.at(W(0, 0, 0), i * 0.7))
				if i % 2 == 0:
					k.put(P.bowl(k, "n.brz", 0.075), k.at(W(0, 0.43, 0)))
			k.pop()
	for j in 5:
		for s: float in [-1.0, 1.0]:
			var x := AX0 + 0.10 if s < 0.0 else AX1 - 0.10
			var zz := -32.75 + 2.3 * j
			var l: float = [1.95, 0.75, 1.9, 1.15, 1.95, 1.9, 0.7, 1.95, 1.3, 1.95][j * 2 + int(s > 0.0)]
			curtain(k, "c.violet", V(x, zz), V(x - s * l, zz), 0.32, 2.10, j * 3 + int(s))
			if l < 1.8:
				k.tube("n.lac", PackedVector3Array([W(x, 2.135, zz), W(x - s * 2.0, 2.135, zz)]), 0.016, 7, true)
			k.tube("n.iron", PackedVector3Array([W(x - s * 1.98, 2.135, zz), W(x - s * 1.98, BH - 0.27, zz)]), 0.006, 5)
	# THE NINTH: across the end, a lamp by his head, a post. His arm is in splints and hangs from the beam
	var bed := Transform3D(Basis.IDENTITY, W(12.7, 0.0, BZ0 + 0.10))
	k.put(cot(k, 2), bed)
	k.push(bed)
	k.bx("c.sack", -0.375, 0.331, 0.50, 0.375, 0.425, 1.90, 0.035)
	k.put(A.dummy(k, 1), Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), W(0.0, 0.535, 1.93)))
	var rows: Array = []      # and the blanket, tucked in up to what he has for a chest
	for r in 13:
		var t := r / 12.0
		var row := PackedVector3Array()
		for c in 21:
			var u := c / 20.0 * 2.0 - 1.0
			var x := u * 0.62
			var hump := 0.215 * exp(-x * x * 42.0) + (0.36 * exp(-(pow(x - 0.03, 2.0) * 60.0 + pow(t - 0.52, 2.0) * 34.0)))
			var dr := maxf(0.0, absf(x) - 0.40)
			row.append(W(clampf(x, -0.415, 0.415), 0.438 + hump + 0.010 * sin(u * 9.0 + t * 7.0) - dr, lerpf(1.02, 1.955, t)))
		rows.append(row)
	k.sheet("n.felt", rows, false, -1.0, true)
	k.pop()
	# (his upper right arm, seen from him, is the one at 0.55 round, 1.42 up)
	var sh := bed * W(0.0, 0.535, 1.93 - 1.42)
	var dir := Vector3(sin(0.55), cos(0.55), 0.0)
	for j in 5:
		var a := TAU * j / 5.0
		var sd := Vector3(cos(0.55), -sin(0.55), 0.0) * cos(a) * 0.036 + Vector3(0, 0, sin(a) * 0.036)
		k.tube("n.pale", PackedVector3Array([sh + dir * 0.13 + sd, sh + dir * 0.46 + sd]), 0.0075, 5, true)
	for q in 4:
		var o := sh + dir * (0.16 + 0.085 * q)
		var pts := PackedVector3Array()
		for c in 13:
			var a := TAU * c / 12.0
			pts.append(o + (Vector3(cos(0.55), -sin(0.55), 0.0) * cos(a) + Vector3(0, 0, sin(a))) * 0.048 + dir * 0.012 * sin(a * 2.0))
		k.tube("d.linen", pts, 0.0125, 6)
	var wrist := sh + dir * 0.43
	var hook := W(wrist.x, BH - 0.28, -32.75)
	k.tube("n.rope", PackedVector3Array([wrist + W(0, 0.04, 0), hook]), 0.0055, 5)
	k.tube("d.linen", PackedVector3Array([wrist + W(-0.05, -0.02, 0), wrist + W(-0.01, 0.065, 0), wrist + W(0.05, 0.03, 0)]), 0.012, 6)
	k.put(stool(k), k.at(W(13.50, 0, BZ0 + 1.66), 0.4))      # (beside him, not behind him: what is on the wall is his hand)
	O.light_butter(k, W(13.50, 0.43, BZ0 + 1.66), 0.0, 1.8)
	z.call("omni", W(13.46, 0.88, BZ0 + 1.74), Color(1.0, 0.74, 0.47), 2.4, 7.5, {"spec": 0.3, "fog": 0.2, "shadow": true, "att": 1.0})
	k.put(P.bowl(k, "n.brz", 0.085), k.at(W(13.42, 0.43, BZ0 + 1.84)))
	for q: Array in [[11.84, BZ0 + 1.45, 1.0, 4.6], [15.62, COTS[3] - 0.74, 0.8, 4.0]]:      # on this side of him, and at the head of the bed next to his
		k.put(stool(k), k.at(W(q[0], 0, q[1]), 0.9))
		O.light_butter(k, W(q[0], 0.43, q[1]), 0.0, 1.8)
		z.call("omni", W(float(q[0]) - 0.04, 0.94, float(q[1]) + 0.08), Color(1.0, 0.74, 0.47), q[2], q[3], {"spec": 0.2, "fog": 0.2, "att": 1.0})
	z.call("use", W(12.95, 0.95, -32.9), "Shake hands with him", func(_c: Dictionary) -> bool:
		host.call("sound", "clack", z.transform * W(12.9, 0.9, -32.9), 0.5)
		if not bool(host.call("flag", "bones.post", false)):
			host.call("set_flag", "bones.post", true)
			host.call("toast", "The ninth post", "It is a post, and it has a good grip.\n\nHe was struck eleven thousand times and gave as good as he got. Then one of the arms went. The Bonesetter would not hear of a carpenter.", 9.0)
		else:
			host.call("toast", "The ninth post", "He is mending. He says nothing.", 4.0)
		return true, {"kind": "use", "id": "post", "reach": 2.2, "name": "The ninth cot", "sub": "He has been here since the spring", "box": [12.3, 0.45, -33.9, 13.1, 1.05, -32.0]})
	_table(z, k)
	_press(z, k)
	# crutches, by size; and where the ninth would hang, a broom
	k.push(k.at(W(AX0, 0.0, -21.45), PI * 0.5))
	k.bx("n.lac", -1.80, 1.86, 0.0, 1.80, 1.94, 0.03, 0.008, "n")
	k.bx("n.giltb", -1.80, 1.896, 0.03, 1.80, 1.904, 0.034, 0.0, "n")
	for j in 9:
		var x := 1.60 - 0.40 * j
		k.lathe_z("n.iron", W(x, 1.90, 0.12), 0.011, 0.10, 8)
		if j == 8:
			k.put(P.broom(k), Transform3D(Basis(Vector3.RIGHT, PI), W(x, 1.90, 0.10)))
			continue
		var h := 1.52 - 0.105 * j
		var top := 1.945
		k.tube("n.pale", PackedVector3Array([W(x, top - h, 0.075), W(x, top - h * 0.45, 0.075)]), 0.0155, 8, true)
		for s: float in [-1.0, 1.0]:
			k.tube("n.pale", Kit.bend(PackedVector3Array([W(x + s * 0.004, top - h * 0.50, 0.075), W(x + s * 0.045, top - h * 0.36, 0.075), W(x + s * 0.052, top - 0.02, 0.075)]), 0.10, 4), 0.0105, 7)
		k.bx("n.pale", x - 0.058, top - h * 0.30 - 0.012, 0.062, x + 0.058, top - h * 0.30 + 0.012, 0.088, 0.005)
		k.tube("d.hide", PackedVector3Array([W(x - 0.085, top - 0.002, 0.075), W(x, top - 0.016, 0.075), W(x + 0.085, top - 0.002, 0.075)]), 0.020, 8, true)
		k.lathe_at("n.ropek", V(x, 0.075), PackedVector2Array([V(0.0, top - h - 0.012), V(0.022, top - h - 0.008), V(0.022, top - h + 0.040), V(0.015, top - h + 0.044)]), 9)
	k.pop()
	# the book by the door, its desk turned to the room
	k.push(k.at(W(12.05, 0.0, BZ1 - 0.42), PI))
	var desk := Relics.lectern(k)
	k.push(desk)
	Relics.open_book(k, 0.50, 0.36, BnMats.page(m, "bone1", V(0.24, 0.34), 14, 33.0), BnMats.page(m, "bone2", V(0.24, 0.34), 14, 47.0))
	k.pop()
	k.pop()
	# a kettle that is never off, in the corner
	k.push(k.at(W(15.25, 0.0, BZ1 - 0.75)))
	k.lathe("n.iron2", PackedVector2Array([V(0.0, 0.20), V(0.16, 0.22), V(0.24, 0.30), V(0.26, 0.42), V(0.26, 0.42), V(0.24, 0.42), V(0.22, 0.32), V(0.0, 0.30)]), 20)
	k.lathe("g.ember", PackedVector2Array([V(0.21, 0.36), V(0.10, 0.385), V(0.0, 0.38)]), 14)
	for j in 3:
		var a := TAU * j / 3.0
		k.tube("n.iron", PackedVector3Array([W(cos(a) * 0.20, 0.27, sin(a) * 0.20), W(cos(a) * 0.29, 0.0, sin(a) * 0.29)]), 0.014, 6)
		k.tube("n.iron", PackedVector3Array([W(cos(a) * 0.25, 0.42, sin(a) * 0.25), W(cos(a) * 0.12, 0.49, sin(a) * 0.12)]), 0.010, 6)
	k.lathe("n.brz", PackedVector2Array([V(0.0, 0.495), V(0.13, 0.50), V(0.185, 0.57), V(0.18, 0.66), V(0.11, 0.735), V(0.075, 0.745), V(0.075, 0.745), V(0.085, 0.76), V(0.02, 0.80), V(0.025, 0.825), V(0.0, 0.835)]), 22)
	k.tube("n.brz", PackedVector3Array([W(-0.15, 0.58, 0), W(-0.23, 0.62, 0), W(-0.28, 0.73, 0)]), PackedFloat32Array([0.027, 0.020, 0.012]), 8)
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(0.10, 0.73, 0), W(0.12, 0.92, 0), W(-0.12, 0.92, 0), W(-0.10, 0.73, 0)]), 0.08, 5), 0.008, 6)
	k.sol_cyl(W(0, 0, 0), 0.30, 0.8)
	k.pop()
	z.call("omni", W(15.1, 0.62, BZ1 - 0.95), Color(1.0, 0.50, 0.22), 1.1, 3.8, {"spec": 0.2, "fog": 0.1})
	z.call("use", W(AX0 + 1.1, 0.6, COTS[0]), "Lie down", func(_c: Dictionary) -> bool:
		host.call("pass_time", 6.0, "A cot", "Six hours. Somebody has put a blanket over you, and somebody has been through your bag and put everything back in another order.", func() -> void: host.call("set_flag", "bones.slept", true))
		return true, {"kind": "use", "id": "cot", "reach": 2.0, "name": "A cot", "sub": "Until somebody needs it", "box": [AX0 + 0.1, 0.3, float(COTS[0]) - 0.42, AX0 + 2.1, 0.62, float(COTS[0]) + 0.42]})
	z.call("bounce", W(13.475, 1.9625, -25.7), W(8.45, 4.225, 16.9), {"energy": 1.35, "prop": 0.7, "without": ["flame"], "once": true})
	z.call("probe", W(12.7, 1.3, -25.7), W(6.6, 4.64, 16.6), {"off": W(0, 0.3, 2.0), "far": 40.0})


## the table under its lamp: what one sees first from the door, and is meant to
static func _table(z: Node3D, k: Kit) -> void:
	k.push(k.at(TABLE))
	k.sb("n.pale", -0.40, 0.76, -1.02, 0.40, 0.83, 1.02, 0.010)
	for q: Array in [[-0.80], [0.80]]:
		k.bx("n.lac", -0.30, 0.08, q[0] - 0.05, 0.30, 0.76, q[0] + 0.05, 0.010)
		k.bx("n.lac", -0.42, 0.0, q[0] - 0.075, 0.42, 0.09, q[0] + 0.075, 0.012)
	k.bx("n.lac", -0.05, 0.30, -0.78, 0.05, 0.38, 0.78, 0.008)
	k.bx("d.hide", -0.33, 0.83, -0.96, 0.33, 0.868, 0.74, 0.016)
	k.tube("d.hide", PackedVector3Array([W(-0.26, 0.905, -0.84), W(0.26, 0.905, -0.84)]), 0.060, 12, true)
	var cloth: Array = []      # a clean sheet, with the creases of the press in it. It is red, so that it always is
	for r in 29:
		var zz := lerpf(-0.70, 0.70, r / 28.0)
		var row := PackedVector3Array()
		for c in 17:
			var x := lerpf(-0.31, 0.31, c / 16.0)
			var up := 0.0040 * exp(-pow(absf(absf(zz) - 0.35) / 0.028, 1.4)) + 0.0045 * exp(-pow(absf(zz) / 0.028, 1.4)) + 0.0040 * exp(-pow(absf(x) / 0.026, 1.4)) + 0.0030 * sin(x * 9.0 + zz * 5.0) * sin(zz * 11.0 + 1.0)
			row.append(W(x, 0.8735 + maxf(up, -0.0015) - 0.045 * smoothstep(0.296, 0.312, absf(x)), zz + 0.006 * sin(x * 14.0) * smoothstep(0.60, 0.70, absf(zz))))
		cloth.append(row)
	k.sheet("d.sheet", cloth, false, -1.0)
	# laid out in a row on the end that is free: splints, two rolls, the tongs, the dish
	for j in 3:
		k.push(k.at(W(-0.24 + 0.055 * j, 0.835, 0.88), 0.04 * j))
		k.bx("n.pale", -0.020, 0.0, -0.12, 0.020, 0.009, 0.12, 0.003)
		k.pop()
	for j in 2:
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), W(0.02 + 0.075 * j, 0.868, 0.86)))
		k.lathe("d.linen", PackedVector2Array([V(0.0, -0.05), V(0.033, -0.05), V(0.033, -0.05), V(0.033, 0.05), V(0.033, 0.05), V(0.0, 0.05)]), 14)
		k.pop()
	for s: float in [-1.0, 1.0]:
		k.tube("n.blade2", PackedVector3Array([W(0.20 + s * 0.018, 0.838, 0.76), W(0.20 + s * 0.012, 0.838, 0.86), W(0.20, 0.838, 0.98)]), 0.0032, 5)
	k.pop()
	# the stand with what has been taken out of people
	k.push(k.at(TABLE + W(0.78, 0, 0.72)))
	k.put(stool(k), Transform3D.IDENTITY)
	k.lathe_at("n.white", V(0, 0), PackedVector2Array([V(0.0, 0.434), V(0.06, 0.434), V(0.125, 0.455), V(0.13, 0.468), V(0.13, 0.468), V(0.12, 0.462), V(0.06, 0.446), V(0.0, 0.445)]), 22)
	for j in 9:
		var a := j * 2.4
		k.push(Transform3D(Basis(Vector3.UP, a + 1.2) * Basis(Vector3.BACK, 0.06), W(cos(a) * 0.045, 0.452 + 0.003 * (j % 3), sin(a) * 0.045)))
		A.quill(k, 0.05 + 0.04 * P.h1(j, 4), 0.0028)
		k.pop()
	k.pop()
	# the lamp: a cone of steel on a chain, a weight to draw it down by
	var ly := 2.02
	k.push(k.at(TABLE + W(0, ly, 0.0)))
	var lamp := k.part("bonelamp", 0.0)
	k.shadeless("bonelamp")
	lamp.lathe("n.iron2", PackedVector2Array([V(0.40, 0.0), V(0.41, 0.012), V(0.24, 0.17), V(0.085, 0.245), V(0.085, 0.245), V(0.06, 0.30), V(0.0, 0.31)]), 28)
	lamp.lathe("n.plate", PackedVector2Array([V(0.0, 0.235), V(0.085, 0.230), V(0.235, 0.158), V(0.398, 0.004)]), 28)
	lamp.lathe("n.brz", PackedVector2Array([V(0.0, 0.028), V(0.03, 0.030), V(0.055, 0.050), V(0.050, 0.072), V(0.0, 0.066)]), 14)
	for j in 3:
		var a := TAU * j / 3.0
		lamp.tube("n.iron", PackedVector3Array([W(cos(a) * 0.05, 0.06, sin(a) * 0.05), W(cos(a) * 0.16, 0.20, sin(a) * 0.16)]), 0.0035, 4)
	k.put("bonelamp", Transform3D.IDENTITY)
	k.put(O.flame(k, 0.030, 0.12), k.at(W(0, 0.066, 0)))
	k.tube("n.iron", PackedVector3Array([W(0, 0.30, 0), W(0, BH - ly - 0.02, 0)]), 0.006, 5)
	k.pop()
	z.call("spot", TABLE + W(0, ly + 0.10, 0), TABLE, Color(1.0, 0.80, 0.56), 7.5, 4.6, 58.0, {"att": 0.8, "edge": 0.7, "soft": 0.05, "shadow": true, "fog": 1.2, "spec": 0.5, "name": "BoneLamp"})
	z.call("omni", TABLE + W(0, 1.50, 0), Color(1.0, 0.80, 0.56), 1.7, 8.5, {"spec": 0.0, "fog": 0.1, "att": 0.8})


## nine shelves, three by three: one to each Kindness, and what it usually comes to. The ninth has a wad of wool in it
static func _press(z: Node3D, k: Kit) -> void:
	var cz := -20.9
	k.push(k.at(W(AX1, 0.0, cz), -PI * 0.5))
	var w := 3.6
	var hs := [0.42, 1.08, 1.74, 2.40]
	k.sb("n.lac", -w * 0.5 - 0.05, 0.0, 0.0, w * 0.5 + 0.05, 0.42, 0.42, 0.010, "n")
	k.bx("n.giltb", -w * 0.5 - 0.054, 0.36, 0.0, w * 0.5 + 0.054, 0.375, 0.424, 0.0, "n")
	for j in 6:      # drawers in the foot of it
		var x := -w * 0.5 + 0.3 + 0.6 * j
		k.bx("n.lac2", x - 0.27, 0.07, 0.42, x + 0.27, 0.33, 0.432, 0.004, "n")
		k.lathe_z("n.giltb", W(x, 0.21, 0.452), 0.014, 0.020, 10)
	k.quad("n.lac", W(-w * 0.5, 0.42, 0.012), W(w * 0.5, 0.42, 0.012), W(w * 0.5, 2.40, 0.012), W(-w * 0.5, 2.40, 0.012), Vector3.BACK)
	for x: float in [-w * 0.5, -w / 6.0, w / 6.0, w * 0.5]:
		k.bx("n.lac", x - 0.020, 0.42, 0.0, x + 0.020, 2.44, 0.36, 0.005, "n")
	for y: float in hs:
		k.bx("n.lac", -w * 0.5 - 0.02, y - 0.016, 0.0, w * 0.5 + 0.02, y + 0.016, 0.37, 0.004, "n")
		k.bx("n.giltb", -w * 0.5 - 0.02, y - 0.004, 0.37, w * 0.5 + 0.02, y + 0.004, 0.3735, 0.0, "n")
	k.sol_box(-w * 0.5 - 0.05, 0.42, 0.0, w * 0.5 + 0.05, 2.45, 0.37)
	var roll := func(x: float, y: float, zz: float, r: float, l: float, key: String, a := 0.0) -> void:
		k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.BACK, PI * 0.5), W(x, y + r, zz)))
		k.lathe(key, PackedVector2Array([V(0.0, -l * 0.5), V(r, -l * 0.5), V(r, -l * 0.5), V(r, l * 0.5), V(r, l * 0.5), V(0.0, l * 0.5)]), 14)
		k.lathe("n.ropek", PackedVector2Array([V(r * 1.01, -0.008), V(r * 1.06, 0.0), V(r * 1.01, 0.008)]), 14)
		k.pop()
	var pot := func(x: float, y: float, zz: float, s: float, key: String) -> void:
		k.push(k.at(W(x, y, zz)))
		k.lathe(key, PackedVector2Array([V(0.0, 0.0), V(0.036 * s, 0.0), V(0.052 * s, 0.03 * s), V(0.050 * s, 0.07 * s), V(0.036 * s, 0.092 * s), V(0.036 * s, 0.092 * s), V(0.042 * s, 0.10 * s), V(0.036 * s, 0.104 * s)]), 16)
		k.lathe("n.wax", PackedVector2Array([V(0.040 * s, 0.102 * s), V(0.034 * s, 0.112 * s), V(0.0, 0.116 * s)]), 14)
		k.pop()
	for j in 9:
		var cx := (float(j % 3) - 1.0) * w / 3.0
		var y: float = hs[2 - j / 3] + 0.016
		k.put(P.tag(k), k.at(W(cx + 0.40, y + 0.02 + 0.615, 0.374)))
		match j:
			0:      # the Blink: tongs, a dish, small rolls
				for q in 5:
					roll.call(cx - 0.42 + 0.085 * q, y, 0.16, 0.036, 0.15, "d.linen", PI * 0.5)
				k.lathe_at("n.white", V(cx + 0.20, 0.19), PackedVector2Array([V(0.0, y), V(0.05, y), V(0.10, y + 0.022), V(0.10, y + 0.03), V(0.0, y + 0.012)]), 18)
				for q in 5:
					k.push(Transform3D(Basis(Vector3.UP, q * 1.3), W(cx + 0.20, y + 0.018, 0.19)))
					A.quill(k, 0.07, 0.003)
					k.pop()
			1:      # the Pages: short splints for ankles
				for q in 9:
					k.push(k.at(W(cx - 0.40 + 0.05 * (q % 5), y + 0.011 * (q / 5), 0.18), 0.02 * (q % 3)))
					k.bx("n.pale", -0.019, 0.0, -0.13, 0.019, 0.010, 0.13, 0.003)
					k.pop()
				for q in 3:
					roll.call(cx + 0.14 + 0.10 * q, y, 0.16, 0.042, 0.18, "d.linen", PI * 0.5)
			2:      # the Fire Road: goose fat
				for q in 7:
					pot.call(cx - 0.42 + 0.135 * q, y, 0.13 + 0.10 * (q % 2), 1.0 + 0.25 * P.h1(q, 8), "n.white" if q % 3 != 1 else "n.brz")
			3:      # the Kettle: quilted caps for the back of the head
				for q in 4:
					k.push(k.at(W(cx - 0.36 + 0.24 * q, y, 0.19)))
					k.lathe("c.sack" if q % 2 == 0 else "c.violet", PackedVector2Array([V(0.095, 0.0), V(0.104, 0.03), V(0.092, 0.085), V(0.052, 0.125), V(0.0, 0.135)]), 18)
					k.pop()
			4:      # the Ice: blankets
				for q in 2:
					for r in 5:
						k.push(k.at(W(cx - 0.24 + 0.47 * q, y + 0.052 * r, 0.18), 0.03 * sin(r * 2.0 + q)))
						k.bx("n.felt" if (r + q) % 3 != 0 else "c.wool", -0.205, 0.0, -0.14, 0.205, 0.050, 0.14, 0.016)
						k.pop()
			5:      # the Dark: broad bands for ribs
				for q in 5:
					roll.call(cx - 0.36 + 0.18 * q, y, 0.17, 0.075, 0.24, "c.sack" if q % 2 == 0 else "d.linen", PI * 0.5)
			6:      # the Storm: long splints, for shins
				for q in 11:
					k.push(Transform3D(Basis(Vector3.UP, 0.03 * (q % 3)) , W(cx - 0.02, y + 0.012 * (q / 4), 0.09 + 0.05 * (q % 4))))
					k.bx("n.pale", -0.36, 0.0, -0.020, 0.36, 0.011, 0.020, 0.003)
					k.pop()
				for q in 2:
					roll.call(cx + 0.44, y, 0.10 + 0.12 * q, 0.045, 0.14, "d.linen", 0.0)
			7:      # the Kindness: a pillow and a bowl
				k.bx("d.linen", cx - 0.30, y, 0.06, cx + 0.10, y + 0.10, 0.32, 0.045)
				k.put(P.bowl(k, "n.white", 0.075), k.at(W(cx + 0.28, y, 0.18)))
			8:      # and for whoever has come to the end of it: wool, for the ears
				for q in 6:
					k.ball("c.wool", W(cx + 0.030 * cos(q * 1.1), y + 0.030 + 0.012 * (q % 2), 0.18 + 0.030 * sin(q * 1.1)), 0.030, 8)
	k.pop()
