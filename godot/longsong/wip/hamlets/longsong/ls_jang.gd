extends RefCounted
## THE NINE CHAINS: Jang's bridge, a hundred and eighty-four metres of it, and the tower at its near end. Five chains lie under the boards, two hang at either hand. On the village's
## side they go through the tower's face, over a trunk of walnut and down into the rock, and that is a room: a harp one can walk into. The road goes through the tower over it, and over
## the road live those who look after the bridge. On the house's side there is no tower, only the rock. (All in the zone's own metres: x east, z south.)
##
##   deck(z)      how high the boards lie        on(g, x, z)   how high one stands anywhere in and about it, for whoever walks by the clock
##   ground(x, z, y)  what the village has made of the valley's ground: the bank it stands on, the foot of the tower, the rise at the far end

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const F := preload("res://longsong/ls_face.gd")
const Farm := preload("res://longsong/ls_farm.gd")
const Hearth := preload("res://longsong/ls_hearth.gd")
const Way := preload("res://longsong/ls_wayside.gd")
const A := preload("res://longsong/ls_approach.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Valley := preload("res://longsong/ls_valley.gd")

const ZN := 21.4                  # the tower's face, where the bridge begins
const ZS := 205.0                 # and where it ends
const MID := 113.2
const HALF := 91.8
const ZB := 12.6                  # the tower's back, on the square
const HX := 5.55                  # half its breadth at y 0
const LEAN := 0.055
const TOP := 4.60                 # how high the bank is, and the square on it
const ROAD := 4.78                # the floor of the passage
const CELL := -0.40               # the floor of the chains' room
const ROOM := 8.77                # the floor of the keepers' room
const HEAD := 11.45

## each chain: how far from the middle, how high over the boards; west to east, as one counts them with one's back to the river
const CH := [[-2.10, 2.25], [-1.90, 1.12], [-1.30, -0.14], [-0.65, -0.14], [0.0, -0.14], [0.65, -0.14], [1.30, -0.14], [1.90, 1.12], [2.10, 2.25]]
const IN := [-3.05, -2.40, -1.50, -0.75, 0.0, 0.75, 1.50, 2.40, 3.05]      # and where it comes down in the room
const ORDER := [5, 1, 9, 2, 8, 3, 7, 4, 6]                                    # as they have always been struck: the middle one, then from the outside in
const LINK := 0.262

const SN := "jang"


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


static func deck(zz: float) -> float:
	var t := (zz - MID) / HALF
	return 1.24 - 0.93 * t + 2.58 * t * t


static func ground(x: float, zz: float, y: float) -> float:
	# the bank: level behind its edge, and out into the fields by and by
	var edge := minf(12.6 + 1.5 * sin(x * 0.047 + 0.5) - 0.7 + 0.8 * sin(x * 0.11), 27.0 - 0.34 * x)
	edge = lerpf(12.4, edge, smoothstep(9.0, 24.0, absf(x)))
	var high := lerpf(TOP, y + 0.25, smoothstep(-6.0, -185.0, zz))
	high = lerpf(high, y, smoothstep(66.0, 138.0, absf(x)))
	var fall := smoothstep(edge + 9.6, edge, zz)
	fall = lerpf(clampf((edge + 9.6 - zz) / 9.6, 0.0, 1.0), fall, smoothstep(9.0, 12.5, absf(x - 7.0)))      # (even, where the steps go down)
	var o := y if zz > edge + 9.6 else lerpf(y, high, fall)
	# before the tower's foot, and along it to the steps
	var a := smoothstep(16.0, 10.5, absf(x - 1.0)) * smoothstep(30.0, 26.0, zz) * smoothstep(21.4, 22.2, zz)
	o = lerpf(o, -0.52, a)
	# the far end: a hump of rock that the chains are made fast in
	var r := V(x, (zz - 209.0) * 0.62).length()
	o = lerpf(o, 2.74, smoothstep(13.0, 5.6, r) * smoothstep(203.6, 205.6, zz))
	return o


static func on(g: Variant, x: float, zz: float) -> float:
	if zz >= ZN and zz <= ZS and absf(x) < 1.75:
		return deck(zz) + 0.03
	if zz > ZS and zz < 212.4 and absf(x) < 4.6:
		return 2.90
	if zz > 12.3 and zz < ZN:
		if absf(x) <= 1.6:
			return ROAD
		if x < -1.6 and x > -5.4:
			return ROOM
		if x > 1.6 and x < 5.4:
			return CELL
	if x < -5.3 and x > -6.9 and zz > 10.2 and zz < 21.2:
		return lerpf(4.6, 8.75, clampf((zz - 10.4) / 7.8, 0.0, 1.0))
	if x > 5.6 and x < 8.2 and zz > 12.0 and zz < 22.4:
		return maxf(lerpf(TOP, -0.5, clampf((zz - 12.4) / 9.6, 0.0, 1.0)), g.call("at", x, zz))
	return g.call("at", x, zz)


static func materials(m: RefCounted) -> void:
	var had: Dictionary = m.get("added")
	if had.has("ja.chain"):
		for q: String in ["ja.chain", "ja.glim"]:
			LsMats.again(m, q)
		return
	var c := ShaderMaterial.new()
	c.shader = load("res://longsong/shaders/ls_chain.gdshader")
	m.call("add", "ja.chain", {"mat": c, "gi": Color(0.06, 0.05, 0.045), "lit": 1.0})
	var w := ShaderMaterial.new()
	w.shader = load("res://longsong/shaders/ls_glimmer.gdshader")
	m.call("add", "ja.glim", {"mat": w, "gi": Color(0, 0, 0), "lit": 1.0, "cast": false})


static func build(z: Node3D, k: Kit, g: Variant) -> void:
	bridge(z, k, g)
	shell(z, k, g)
	passage(z, k)
	harp(z, k)
	home(z, k)
	flank(z, k, g)
	over_there(z, k, g)


# ------------------------------------------------------------------ iron
## a link: x across it, z along; two of them end to end are LINK apart
static func _ring(q: Kit, key: String, c: Vector3, b: Basis, l: float, w: float, r: float, seg := 5) -> void:
	var pts := PackedVector3Array()
	var h := l * 0.5 - w * 0.5
	for i in 5:
		var a := PI * i / 4.0
		pts.append(c + b * Vector3(w * 0.5 * cos(a), 0, h + w * 0.5 * sin(a)))
	for i in 5:
		var a := PI + PI * i / 4.0
		pts.append(c + b * Vector3(w * 0.5 * cos(a), 0, -h + w * 0.5 * sin(a)))
	pts.append(pts[0])
	q.tube(key, pts, r, seg)


static func links(k: Kit, n: int) -> String:      # two metres and a bit of chain
	var nm := "ja_links_%d" % n
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 40.0)
	k.shadeless(nm)      # (its shadow is the far rod's)
	for i in 8:
		var t := PI * 0.25 + PI * 0.5 * (i % 2) + 0.16 * (F.rnd(i, n) - 0.5)
		_ring(q, "fm.iron", Vector3(0, 0, LINK * (i - 3.5)), Basis(Vector3(0, 0, 1), t), 0.336, 0.112, 0.0175)
	return nm


static func link(k: Kit, wood := false) -> String:
	var nm := "ja_link%d" % int(wood)
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 45.0)
	if wood:
		_ring(q, "m.maho", Vector3.ZERO, Basis.IDENTITY, 0.36, 0.120, 0.0235, 8)
	else:
		_ring(q, "fm.iron", Vector3.ZERO, Basis.IDENTITY, 0.336, 0.112, 0.0175, 6)
	return nm


## a chain along a line, link by link, each in the middle of its own stretch; the one nearest to `wood` is of wood
static func string(k: Kit, line: PackedVector3Array, wood := Vector3.INF) -> void:
	var all := 0.0
	for i in line.size() - 1:
		all += line[i].distance_to(line[i + 1])
	var n := int(all / LINK)
	var best := -1
	var at := PackedVector3Array()
	var dir := PackedVector3Array()
	for j in n:
		var s := LINK * (j + 0.5)
		for i in line.size() - 1:
			var l := line[i].distance_to(line[i + 1])
			if s <= l or i == line.size() - 2:
				at.append(line[i].lerp(line[i + 1], s / l))
				dir.append((line[i + 1] - line[i]) / l)
				break
			s -= l
		if best < 0 or at[j].distance_to(wood) < at[best].distance_to(wood):
			best = j
	for j in n:
		var d := dir[j]
		var x := Vector3.UP.cross(d).normalized()
		var b := Basis(x, d.cross(x), d) * Basis(Vector3(0, 0, 1), PI * 0.25 + PI * 0.5 * (j % 2))
		k.put(link(k, j == best and wood != Vector3.INF), Transform3D(b, at[j]))


# ------------------------------------------------------------------ the bridge
static func boards(k: Kit, n: int) -> String:      # two metres of it
	var nm := "ja_boards_%d" % n
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 0.0)
	for i in 8:
		var zz := -0.99 + 0.25 * i
		var a := 1.44 + 0.10 * F.rnd(i, n + 61)
		var b := 1.44 + 0.10 * F.rnd(i, n + 62)
		var h := 0.006 * (F.rnd(i, n + 63) - 0.5)
		q.bx("fm.grey" if F.rnd(i, n + 64) > 0.18 else "m.plank", -a, -0.052 + h, zz, b, h, zz + 0.232, 0.006, "")
	for x: float in [-0.46, 0.46]:      # and what the wheels, the hooves and the feet go on
		q.bx("fm.grey", x - 0.19, -0.004, -1.0, x + 0.19, 0.030, 1.0, 0.008, "ns")
	return nm


static func hangers(k: Kit, n: int) -> String:      # what ties the upper chains to the lower ones, and keeps goats in: two metres of it
	var nm := "ja_hangers_%d" % n
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 78.0)
	k.shadeless(nm)
	for e: float in [-1.0, 1.0]:
		q.tube("fm.iron", PackedVector3Array([Vector3(e * 2.10, 2.25, 0), Vector3(e * 1.90, 1.12, 0.01), Vector3(e * 1.34, -0.14, 0)]), 0.0095, 5)
		for y: float in [1.12, 2.25]:
			q.lathe_at("fm.iron", V(e * (1.90 if y < 2.0 else 2.10), 0.0), PackedVector2Array([V(0.0, y - 0.03), V(0.026, y - 0.02), V(0.026, y + 0.02), V(0.0, y + 0.03)]), 6)
		# withies, crossed
		for i in 7:
			var u := -1.0 + 2.0 * i / 6.0
			for s: float in [-1.0, 1.0]:
				var a := Vector3(e * 1.38, -0.05, u)
				var b := Vector3(e * 1.89, 1.11, clampf(u + s * 0.46, -1.0, 1.0))
				q.tube("m.rope", PackedVector3Array([a, a.lerp(b, 0.5) + Vector3(e * 0.02, 0, 0.02 * sin(i * 3.0 + n)), b]), 0.0065, 4)
		q.tube("m.rope", PackedVector3Array([Vector3(e * 1.655, 0.52, -1.0), Vector3(e * 1.665, 0.51, 0.0), Vector3(e * 1.655, 0.52, 1.0)]), 0.007, 4)
	return nm


static func bridge(z: Node3D, k: Kit, _g: Variant) -> void:
	var n := 91
	var each := (ZS - ZN) / n
	for j in n:
		var a := Vector3(0, deck(ZN + each * j), ZN + each * j)
		var b := Vector3(0, deck(ZN + each * (j + 1)), ZN + each * (j + 1))
		var d := (b - a).normalized()
		var xf := Transform3D(Basis(Vector3.RIGHT, d.cross(Vector3.RIGHT), d), (a + b) * 0.5)
		k.put(boards(k, j % 4), xf)
		k.put(hangers(k, j % 3), Transform3D(Basis.IDENTITY, xf.origin))
		k.push(xf)
		k.sol_box(-1.55, -0.30, -each * 0.52, 1.55, 0.03, each * 0.52)
		for e: float in [-1.0, 1.0]:
			k.sol_box(minf(1.55 * e, 2.15 * e), -0.2, -each * 0.52, maxf(1.55 * e, 2.15 * e), 2.3, each * 0.52)
		k.pop()
		for c: Array in CH:
			k.put(links(k, j % 3), xf * Transform3D(Basis.IDENTITY, Vector3(c[0], c[1], 0)))
	for c: Array in CH:
		var pts := PackedVector3Array()
		for j in 65:
			var zz := lerpf(ZN - 0.3, ZS + 0.2, j / 64.0)
			pts.append(Vector3(c[0], deck(zz) + float(c[1]), zz))
		k.tube("ja.chain", pts, 0.040, 6)
	# flags from chain to chain, a new one whenever somebody has got home
	for j in 12:
		var z0 := 26.0 + 14.8 * j
		for e: float in ([-1.0, 1.0] if j % 3 != 1 else [1.0 if j % 2 == 0 else -1.0]):
			Farm.flags(k, Vector3(e * 2.13, deck(z0) + 2.22, z0), Vector3(e * 2.13, deck(z0 + 11.6) + 2.22, z0 + 11.6), 0.32)
	# the third board from either end gives
	var host: Node = z.get("host")
	for q: Array in [[ZN + 0.62, 1], [ZS - 0.62, 2]]:
		z.call("snare", Vector3(0, deck(q[0]) + 0.2, q[0]), Vector3(1.5, 0.9, 0.16), func() -> void:
			host.call("sound", "wood", z.global_transform * Vector3(0, deck(q[0]), q[0]), 0.9), {"again": true})


# ------------------------------------------------------------------ the tower
static func _run(j: int, y0: float) -> F.Slope:
	var p := Farm.grown(F.box(-HX, ZB, HX, ZN), -LEAN * y0)
	return F.Slope.new(p[j], p[(j + 1) % 4], y0, LEAN)


## where along such a wall a certain x (or z) lies at a height
static func _s(run: F.Slope, v: float, y: float, along_z := false) -> float:
	var mid := 0.0 if not along_z else (ZB + ZN) * 0.5
	var dir: float = run.e.x if not along_z else run.e.z
	return run.L * (0.5 + (v - mid) * dir / (run.L - 2.0 * LEAN * (y - run.yf)))


static func shell(z: Node3D, k: Kit, g: Variant) -> void:
	g.call("keep", F.box(-HX - 0.2, ZB - 0.1, HX + 0.2, ZN + 0.2), 0.1)
	var foot := -2.2
	var part := 4.36                # stone below, lime above
	var head := 8.62
	for j in 4:
		var lo := _run(j, foot)
		var hi := _run(j, part)
		var ops: Array = []
		var ops2: Array = []
		if j == 2:
			ops.append({"s": _s(lo, 3.55, 0.6), "w": 1.20, "h": 2.12, "y": CELL, "deep": 0.62})
			for c in range(2, 7):
				ops.append({"s": _s(lo, CH[c][0], 3.95), "w": 0.27, "h": part - 3.42, "y": 3.42, "deep": 0.62, "nosill": false})
			for e: float in [-1.0, 1.0]:
				ops2.append({"s": _s(hi, e * 2.00, 6.4), "w": 0.50, "h": 1.86, "y": 5.62, "deep": 0.60, "fill": "o.dark", "fill_d": 0.58})
		if j == 0 or j == 2:
			ops2.append({"s": hi.L * 0.5, "w": 3.10, "h": 3.32, "y": ROAD - 0.02, "deep": 0.55})
		M.wall(k, "fm.river", lo, 0.62, foot, part, ops, {"solid": false})
		M.wall(k, "o.lime", hi, 0.62, part, head, ops2, {"solid": false})
		P.strip(k, "m.gran", lo, part - 0.05, part + 0.06, 0.07, [] if j != 2 else [])
		var gaps: Array = []
		if j == 0 or j == 2:
			gaps = [[hi.L * 0.5 - 1.95, hi.L * 0.5 + 1.95]]
		P.strip(k, "o.red", hi, head - 0.62, head - 0.05, 0.016, gaps)
		P.strip(k, "fm.chalk", hi, head - 0.74, head - 0.62, 0.02, gaps)
	# firm: what stands at either hand of the road, and round the room below it
	for e: float in [-1.0, 1.0]:
		k.sol_box(minf(e * 1.5, e * 5.35), 3.95, ZB, maxf(e * 1.5, e * 5.35), head, ZN - 0.2)
		k.sol_box(minf(e * 3.95, e * 5.75), foot, ZB, maxf(e * 3.95, e * 5.75), 4.0, ZN)
	k.sol_box(-5.6, foot, 20.0, 2.93, 4.7, ZN + 0.05)
	k.sol_box(2.90, 1.75, 20.0, 4.2, 4.7, ZN + 0.05)
	k.sol_box(4.17, foot, 20.0, 5.6, 4.7, ZN + 0.05)
	k.sol_box(-5.6, foot, ZB, 5.6, ROAD - 0.35, 14.05)
	# the two doorways of the road: posts, a lintel of two beams, its ends painted, and stones on it
	for f: Array in [[ZN - LEAN * 6.4, 0.0], [ZB + LEAN * 6.4, PI]]:
		k.push(k.at(Vector3(0, 0, f[0]), f[1]))
		for e: float in [-1.0, 1.0]:
			k.bx("m.beamd", minf(e * 1.49, e * 1.73), ROAD - 0.1, -0.62, maxf(e * 1.49, e * 1.73), 8.06, 0.16, 0.012, "b")
			k.bx("o.red", minf(e * 1.53, e * 1.69), ROAD + 0.35, 0.16, maxf(e * 1.53, e * 1.69), 7.85, 0.172, 0.0, "n")
		k.bx("m.beamd", -2.02, 8.06, -0.62, 2.02, 8.32, 0.20, 0.015, "")
		for i in 13:
			var x := -1.86 + 0.31 * i
			k.bx("m.mold", x - 0.055, 8.32, -0.10, x + 0.055, 8.43, 0.34, 0.0, "nb")
		k.bx("m.beam", -2.10, 8.43, -0.1, 2.10, 8.50, 0.40, 0.0, "n")
		k.pop()
	# beam ends under the upper room, all the way round, and the room itself of logs
	var out := F.box(-5.35, 12.3, 5.35, 21.7)
	for j in 4:
		var a := out[j]
		var b := out[(j + 1) % 4]
		var e := (b - a).normalized()
		var m := V(-e.y, e.x)
		var L := a.distance_to(b)
		var n := int(L / 0.42)
		for i in n:
			var c := a + e * (L * (i + 0.5) / n) - m * 0.20
			k.push(Transform3D(Basis(Vector3(e.x, 0, e.y), Vector3.UP, Vector3(m.x, 0, m.y)), Vector3(c.x, 0, c.y)))
			k.bx("m.beamd" if i % 2 == 0 else "m.beam", -0.075, 8.42, -0.35, 0.075, 8.58, 0.26, 0.012, "n")
			k.quad("fm.chalk", Vector3(-0.055, 8.44, 0.2615), Vector3(0.055, 8.44, 0.2615), Vector3(0.055, 8.56, 0.2615), Vector3(-0.055, 8.56, 0.2615), Vector3.BACK)
			k.pop()
	k.prism("m.beamd", Farm.grown(out, 0.03), 8.58, 8.70, {"top": true, "bot": true})
	cabin(k)
	Farm.gable(k, Farm.STYLES[SN], out, HEAD - 0.40, "fm.shingle", 0.40)
	k.flat("fm.clay", out, HEAD + 0.10, true)
	k.prism("m.beamd", out, HEAD, HEAD + 0.10, {"top": false, "bot": false})
	for i in 5:      # what the loft is for
		k.put(Farm.logs(k, 1.6, 3 + i % 2, i % 3), Transform3D(Basis(Vector3.UP, 0.0), Vector3(-3.6 + 1.7 * i, HEAD + 0.10, 21.1)))
		k.put(Farm.logs(k, 1.6, 2 + i % 3, i % 3), Transform3D(Basis(Vector3.UP, PI), Vector3(-3.6 + 1.7 * i, HEAD + 0.10, 12.9)))
	k.put(Farm.hay(k, 1, 1.1), k.at(Vector3(2.4, HEAD + 0.10, 16.6)))
	k.put(Farm.hay(k, 2, 0.9), k.at(Vector3(3.4, HEAD + 0.10, 18.0), 1.0))
	for e: float in [-1.0, 1.0]:
		k.put(Farm.flag(k, 8.4, "c.white" if e < 0.0 else "c.maro", 0.55), Transform3D(Basis(Vector3.UP, 0.4 * e + (PI if e < 0.0 else 0.0)), Vector3(e * 6.6, TOP - 0.05, 9.6)))


## the four walls of logs, with what is open in them
static func _outer() -> Array:
	var p := F.box(-5.35, 12.3, 5.35, 21.7)
	return range(4).map(func(j: int) -> F.Slope: return F.Slope.new(p[j], p[(j + 1) % 4], 8.70, 0.0, 0.0, 0.0))


const BAY := [-1.62, 1.62, 9.28, 11.02]      # the window over the bridge: from x to x, from y to y


static func cabin(k: Kit) -> void:
	var st: Dictionary = Farm.STYLES[SN]
	var ops := [[], [], [], []]
	# north 0 (from x + to x -), west 1 (from z - to z +), south 2 (from x - to x +), east 3 (from z + to z -)
	ops[2] = [{"s": 5.35, "w": BAY[1] - BAY[0], "h": BAY[3] - BAY[2], "y": BAY[2]}]
	ops[1] = [{"s": 19.5 - 12.3, "w": 1.10, "h": 2.02, "y": ROOM}]
	var o := _outer()
	for j in 4:
		Farm.log_wall(k, st, "fm.redlog", o[j], 8.70, HEAD, ops[j])
	for q: Array in [[0, 2.95, "l"], [0, 7.75, "l"], [2, 1.75, "m"], [2, 8.95, "m"], [1, 2.6, "m"], [3, 2.4, "m"], [3, 6.6, "m"]]:
		k.put(Farm.win(k, SN, q[2], true), (o[q[0]] as F.Slope).on(q[1], 9.52, -0.075))
	# the window over the bridge stands open: five lights hung out over the boards, the two outer ones papered
	var f := Transform3D(Basis.IDENTITY, Vector3(0, BAY[2] - 0.12, 21.7))
	k.push(f)
	var hw: float = BAY[1] + 0.02
	var out := 0.62
	for i in 7:
		var x := lerpf(-hw + 0.06, hw - 0.06, i / 6.0)
		k.bx("m.beamd", x - 0.06, -0.30, -0.1, x + 0.06, -0.14, out - 0.04, 0.01, "n")
		k.quad("fm.chalk", Vector3(x - 0.045, -0.285, out - 0.038), Vector3(x + 0.045, -0.285, out - 0.038), Vector3(x + 0.045, -0.155, out - 0.038), Vector3(x - 0.045, -0.155, out - 0.038), Vector3.BACK)
	k.bx("m.beamd", -hw - 0.05, -0.14, -0.12, hw + 0.05, 0.0, out + 0.04, 0.012, "")
	k.bx("o.red", -hw, 0.0, out - 0.05, hw, 0.44, out, 0.0, "b")      # its breast
	for i in 5:
		k.bx("m.timb", -hw + 0.10 + 0.645 * i, 0.07, out, -hw + 0.10 + 0.645 * i + 0.50, 0.37, out + 0.018, 0.006, "n")
	k.bx("m.timb", -hw - 0.05, 0.44, out - 0.12, hw + 0.05, 0.52, out + 0.05, 0.01, "")
	for i in 6:
		var x := -hw + 2.0 * hw * i / 5.0
		k.bx("m.beamd", x - 0.045, 0.52, out - 0.09, x + 0.045, 1.86, out + 0.01, 0.006, "tb")
	for e: float in [-1.0, 1.0]:
		var x0 := hw * 0.6 * e
		k.quad("fm.pane", Vector3(minf(x0, hw * e), 0.52, out - 0.04), Vector3(maxf(x0, hw * e), 0.52, out - 0.04), Vector3(maxf(x0, hw * e), 1.86, out - 0.04), Vector3(minf(x0, hw * e), 1.86, out - 0.04), Vector3.BACK)
		k.quad("p.day", Vector3(maxf(x0, hw * e), 0.52, out - 0.045), Vector3(minf(x0, hw * e), 0.52, out - 0.045), Vector3(minf(x0, hw * e), 1.86, out - 0.045), Vector3(maxf(x0, hw * e), 1.86, out - 0.045), Vector3.FORWARD)
		Farm.lattice(k, "m.beamd", minf(x0, hw * e) + 0.045, maxf(x0, hw * e) - 0.045, 0.52, 1.86, out - 0.036, out - 0.010)
		Farm.lattice(k, "m.beamd", minf(x0, hw * e) + 0.045, maxf(x0, hw * e) - 0.045, 0.52, 1.86, out - 0.075, out - 0.049)
		k.bx("m.timb", minf(e * (hw - 0.03), e * (hw + 0.03)), 0.0, -0.1, maxf(e * (hw - 0.03), e * (hw + 0.03)), 1.86, out - 0.04, 0.0, "tb")      # its cheeks
	k.bx("m.beamd", -hw - 0.07, 1.86, -0.12, hw + 0.07, 1.98, out + 0.05, 0.01, "")
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0)))
	Farm.hood(k, st, hw + 0.10, 1.98, out + 0.30)
	k.pop()
	k.bx("m.plank", -hw + 0.03, 0.005, -0.32, hw - 0.03, 0.09, out - 0.05, 0.012, "b")      # one sits in it
	k.sol_box(-hw, -0.2, -0.30, hw, 0.09, out)
	k.sol_box(-hw, 0.0, out - 0.10, hw, 0.52, out + 0.02)
	for e: float in [-1.0, 1.0]:
		k.sol_box(minf(e * hw * 0.62, e * hw), 0.0, -0.1, maxf(e * hw * 0.62, e * hw), 1.95, out)
	k.pop()


# ------------------------------------------------------------------ the road through it
static func passage(z: Node3D, k: Kit) -> void:
	var z0 := ZB + LEAN * 4.8 + 0.02
	var z1 := ZN - LEAN * 4.8 - 0.02
	k.flat("fm.flag", F.box(-1.52, z0, 1.52, z1), ROAD)
	k.quad("m.gran", Vector3(-1.52, ROAD - 0.6, z0), Vector3(1.52, ROAD - 0.6, z0), Vector3(1.52, ROAD, z0), Vector3(-1.52, ROAD, z0), Vector3.FORWARD)
	k.sol_floor(F.box(-1.6, ZB - 0.1, 1.6, ZN + 0.15), ROAD, 0.45)
	# the last boards lie on the wall, over the chains
	k.bx("fm.grey", -1.52, ROAD - 0.075, z1 - 0.04, 1.52, ROAD - 0.004, ZN + 0.05, 0.006, "")
	# west: a seat in the wall, and the stones; east: a wall that has been leaned on, with the pegs
	var we := M.Flat.new(V(-1.5, z1), V(-1.5, z0), V(0, 17))
	var ea := M.Flat.new(V(1.5, z0), V(1.5, z1), V(0, 17))
	M.wall(k, "o.limed", we, 0.75, ROAD, 8.24, [{"s": z1 - 17.0, "w": 2.30, "h": 2.05, "y": ROAD, "rise": 0.35, "deep": 0.72, "fill": "o.limed"}], {"solid": false, "revkey": "o.limed"})
	M.wall(k, "o.limed", ea, 0.4, ROAD, 8.24, [], {"solid": false})
	for q: Array in [[we, 0.4], [ea, 0.0]]:      # (so high it has been rubbed dark by sacks and shoulders)
		var w: M.Flat = q[0]
		P.strip(k, "o.black", w, ROAD + 1.18, ROAD + 1.24, 0.006, [[z1 - 17.0 - 1.17, z1 - 17.0 + 1.17]] if q[1] > 0.0 else [])
	k.bx("m.chis", -2.20, ROAD, 15.87, -1.60, ROAD + 0.42, 18.13, 0.02, "bw")
	k.sol_box(-2.25, ROAD - 0.1, 15.85, -1.60, ROAD + 0.42, 18.15)
	# overhead: beams and boards, and the hooks for a lantern
	for i in 9:
		var zz := z0 + 0.35 + (z1 - z0 - 0.7) * i / 8.0
		k.bx("m.beam", -1.55, 8.06, zz - 0.10, 1.55, 8.28, zz + 0.10, 0.012, "we")
	k.flat("m.plank", F.box(-1.55, z0 - 0.02, 1.55, z1 + 0.02), 8.29, false)
	k.sol_box(-1.6, 8.28, ZB, 1.6, 8.6, ZN)
	k.put(P.lantern(k, 0.22, 0.15, 0.40), Transform3D(Basis.IDENTITY, Vector3(0, 8.06, 13.6)))
	z.call("lit", z.call("omni", Vector3(0, 7.55, 13.6), Color(1.0, 0.70, 0.40), 0.9, 7.0, {"att": 1.2, "size": 0.1, "name": "GateLamp"}), "night", 0.05)
	# stones for over there
	k.put(P.basket(k, 0.26, 0.34), Transform3D(Basis(Vector3.UP, 0.3), Vector3(-1.93, ROAD + 0.42, 17.62)))
	for i in 11:
		var a := i * 2.4
		var r := 0.055 * sqrt(i)
		k.put(Farm.stone(k, i % 4, 0.075, "m.gran" if i % 3 > 0 else "m.chis"), Transform3D(Basis(Vector3.UP, a), Vector3(-1.93 + r * cos(a), ROAD + 0.42 + 0.27 + 0.012 * (i % 3), 17.62 + r * sin(a))))
	arrow(k, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-2.205, ROAD + 1.20, 17.55)), 1.0)
	# over, and back: two rows of pegs
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(1.495, ROAD + 1.52, 16.2)))
	k.bx("m.plank", -0.56, -0.17, 0.0, 0.56, 0.17, 0.028, 0.006, "n")
	for r in 2:
		for i in 20:
			var x := -0.50 + i * 0.0526
			var out := i < (13 if r == 0 else 11)
			k.tube("m.pale" if out else "m.beamd", PackedVector3Array([Vector3(x, 0.075 - 0.15 * r, 0.02), Vector3(x, 0.083 - 0.15 * r, 0.075 if out else 0.040)]), 0.0065, 5, true)
	k.pop()
	Hearth.air(z, Vector3(0, 6.5, 17.0), Vector3(3.0, 3.5, 8.0), Color(0.42, 0.45, 0.50), 0.42)


## a board with a stone and an arrow on it: one paints what one can
static func arrow(k: Kit, xf: Transform3D, way: float) -> void:
	k.push(xf)
	k.bx("m.pale", -0.23, -0.10, 0.0, 0.23, 0.10, 0.02, 0.004, "n")
	var p := PackedVector2Array()
	for i in 12:
		p.append(V(-0.12 * way + 0.047 * cos(TAU * i / 12.0) * (1.0 + 0.12 * sin(i * 2.0)), 0.038 * sin(TAU * i / 12.0)))
	P.relief(k, "o.black", p, 0.018, 0.0215)
	P.relief(k, "o.red", PackedVector2Array([V(-0.03, -0.012), V(0.11, -0.012), V(0.11, -0.045), V(0.19, 0.0), V(0.11, 0.045), V(0.11, 0.012), V(-0.03, 0.012)]) if way > 0.0 else PackedVector2Array([V(0.03, 0.012), V(-0.11, 0.012), V(-0.11, 0.045), V(-0.19, 0.0), V(-0.11, -0.045), V(-0.11, -0.012), V(0.03, -0.012)]), 0.018, 0.0215)
	k.pop()


# ------------------------------------------------------------------ the chains' room
const DRUM := [18.15, 3.02, 0.36]      # the trunk they go over: z, y, how thick (half)


## how a chain goes in there: from the slot over the trunk to its ring in the rock
static func inside(c: int) -> PackedVector3Array:
	var x: float = IN[c]
	var r := 0.305 if c != 4 else 0.265
	var o := PackedVector3Array()
	if absf(float(CH[c][0])) < 1.6:
		o.append_array([Vector3(CH[c][0], 4.16, ZN - 0.55), Vector3(lerpf(CH[c][0], x, 0.4), 3.66, 20.0)])
	else:
		o.append(Vector3(x, 4.10, 18.95))
	var top := 1.12      # (the angles at which it meets the trunk and leaves it, from the vertical)
	for i in 4:
		var a := lerpf(0.30, -0.70, i / 3.0)
		o.append(Vector3(x, float(DRUM[1]) + (r + 0.03) * cos(a), float(DRUM[0]) + (r + 0.03) * sin(a) * top))
	o.append(Vector3(x, 0.05, 14.62))
	return o


static func at_string(c: int, y: float) -> Vector3:
	var l := inside(c)
	var a := l[-2]
	var b := l[-1]
	return a.lerp(b, (a.y - y) / (a.y - b.y))


static func harp(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var y0 := CELL
	var y1 := 4.02
	k.flat("fm.flag", F.box(-3.96, 14.4, 3.96, 20.62), y0)
	k.sol_floor(F.box(-4.0, 14.0, 4.0, ZN), y0, 0.5)
	# three walls of the river's stones
	var so := M.Flat.new(V(3.95, 20.0), V(-3.95, 20.0), V(0, 17))
	var ops: Array = [{"s": 3.95 - 3.55, "w": 1.20, "h": 2.12, "y": y0, "deep": 0.80}]
	for c in range(2, 7):
		ops.append({"s": 3.95 - float(CH[c][0]), "w": 0.27, "h": 0.94, "y": 3.42 - 0.34, "deep": 0.78})
	M.wall(k, "fm.dry", so, 0.8, y0, y1, ops, {"solid": false})
	M.wall(k, "fm.dry", M.Flat.new(V(3.95, 14.0), V(3.95, 20.0), V(0, 17)), 0.4, y0, y1, [], {"solid": false})
	M.wall(k, "fm.dry", M.Flat.new(V(-3.95, 20.0), V(-3.95, 14.0), V(0, 17)), 0.4, y0, y1, [], {"solid": false})
	# and the fourth is the bank itself
	var rows: Array = []
	for j in 15:
		var y := lerpf(y1 + 0.05, y0 - 0.1, j / 14.0)
		var l := PackedVector3Array()
		for i in 33:
			var x := lerpf(-4.05, 4.05, i / 32.0)
			var b := 0.26 * sin(x * 1.3 + y * 0.9) + 0.13 * sin(x * 3.1 - y * 2.3 + 1.0) + 0.06 * sin(x * 7.3 + y * 6.1)
			l.append(Vector3(x, y, 14.28 + b * 0.8 + 0.55 * smoothstep(0.75, y0 - 0.2, y) - 0.30 * smoothstep(2.4, 4.0, y)))
		rows.append(l)
	k.sheet("m.rock", rows, false, -1.0)
	# boards overhead on five trunks
	k.flat("m.plank", F.box(-4.0, 13.8, 4.0, 20.05), y1, false)
	for i in 5:
		var zz: float = [14.5, 15.7, 16.9, 18.95, 19.85][i]
		if i == 3:
			continue
		k.tube("m.beam", PackedVector3Array([Vector3(-4.0, y1 - 0.12, zz), Vector3(0.0, y1 - 0.135, zz + 0.02), Vector3(4.0, y1 - 0.12, zz)]), 0.135, 9)
	for e: float in [-1.0, 1.0]:      # the outer four come down through it
		k.bx("o.dark", minf(e * 2.22, e * 3.24), y1 - 0.012, 18.72, maxf(e * 2.22, e * 3.24), y1 + 0.02, 19.16, 0.0, "t")
		for x: Array in [[2.16, 18.66, 3.30, 18.74], [2.16, 19.14, 3.30, 19.22], [2.16, 18.74, 2.24, 19.14], [3.22, 18.74, 3.30, 19.14]]:
			k.bx("m.beamd", minf(e * float(x[0]), e * float(x[2])), y1 - 0.07, x[1], maxf(e * float(x[0]), e * float(x[2])), y1, x[3], 0.0, "t")
	# the trunk, in two forks; nine grooves in it, of which one is deeper
	var prof := PackedVector2Array()
	prof.append(V(0.0, -3.62))
	prof.append(V(DRUM[2], -3.62))
	for c in 9:
		var x: float = IN[c]
		var d := 0.045 if c != 4 else 0.088
		for q: Array in [[-0.115, 0.0], [-0.06, 0.75], [0.0, 1.0], [0.06, 0.75], [0.115, 0.0]]:
			prof.append(V(float(DRUM[2]) - d * float(q[1]), x + float(q[0])))
	prof.append(V(DRUM[2], 3.62))
	prof.append(V(0.0, 3.62))
	k.push(Transform3D(Basis(Vector3(0, 0, 1), -PI * 0.5), Vector3(0, DRUM[1], DRUM[0])))
	k.lathe("m.beam", prof, 22)
	k.pop()
	for e: float in [-1.0, 1.0]:
		k.taper("m.beamd", F.box(e * 3.62 - 0.17, float(DRUM[0]) - 0.21, e * 3.62 + 0.17, float(DRUM[0]) + 0.21), y0, F.box(e * 3.62 - 0.14, float(DRUM[0]) - 0.18, e * 3.62 + 0.14, float(DRUM[0]) + 0.18), float(DRUM[1]) - 0.24)
		for s: float in [-1.0, 1.0]:
			k.bx("m.beamd", e * 3.62 - 0.13, float(DRUM[1]) - 0.30, float(DRUM[0]) + s * 0.40 - 0.07, e * 3.62 + 0.13, float(DRUM[1]) + 0.12, float(DRUM[0]) + s * 0.40 + 0.07, 0.015, "")
		k.sol_box(e * 3.62 - 0.18, y0, float(DRUM[0]) - 0.22, e * 3.62 + 0.18, 3.2, float(DRUM[0]) + 0.22)
	k.sol_box(-3.6, float(DRUM[1]) - 0.3, float(DRUM[0]) - 0.3, 3.6, float(DRUM[1]) + 0.35, float(DRUM[0]) + 0.3)
	# the nine: links, one of wood in each; a ring in the rock, and over it as many holes as its turn
	for c in 9:
		string(k, inside(c), at_string(c, 1.42))
		var p := Vector3(IN[c], 0.05, 14.62)
		k.put(anchor(k), Transform3D(Basis.IDENTITY, p))
		var turn := ORDER.find(c + 1) + 1
		for i in turn:
			var col := i % 3
			k.lathe_z("o.dark", Vector3(p.x - 0.055 + 0.055 * col, 0.62 - 0.055 * (i / 3), 14.79 + 0.30 * smoothstep(0.75, -0.6, 0.62) * 0.4), 0.0145, 0.0, 9)
	k.push(Transform3D.IDENTITY)      # (one does not walk through strings)
	k.sol_hull(PackedVector3Array([Vector3(-3.95, y0, 14.0), Vector3(3.95, y0, 14.0), Vector3(-3.95, y0, 15.7), Vector3(3.95, y0, 15.7), Vector3(-3.95, 2.0, 16.55), Vector3(3.95, 2.0, 16.55), Vector3(-3.95, 3.2, 14.0), Vector3(3.95, 3.2, 14.0)]))
	k.pop()
	# what hangs on the fifth, and what stands under it because this is the driest room in Jang
	washing(k)
	for i in 9:
		var s := Vector3(-0.72 + 0.72 * (i % 3), y0 + 0.36 * (i / 3) * 0.0, 0.0)
		s = Vector3(-0.74 + 0.74 * (i % 3), y0 + 0.44 * float(i / 3), 19.62 - 0.02 * (i / 3))
		k.put(Way.sack(k, "c.wool"), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.06 * sin(i * 2.0)), s))
	k.sol_box(-1.2, y0, 19.25, 1.2, y0 + 1.25, 20.0)
	for q: Array in [[-0.10, 0.17], [0.60, 0.13]]:      # two of them are wet at one corner
		k.lathe_at("ja.wetsack" if false else "o.dark", V(float(q[0]), 19.36), PackedVector2Array([V(float(q[1]), y0 + 1.262), V(0.0, y0 + 1.268)]), 10)
	# mallet, box, bench, lamp
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(3.44, 1.45, float(DRUM[0]) - 0.10)))
	k.tube("m.timb", PackedVector3Array([Vector3(0, 0, 0.03), Vector3(0, -0.42, 0.045)]), 0.013, 6, true)
	k.push(Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5), Vector3(0, -0.44, 0.045)))
	k.lathe("m.pale", PackedVector2Array([V(0.0, -0.085), V(0.043, -0.085), V(0.047, 0.0), V(0.043, 0.085), V(0.0, 0.085)]), 12)
	k.pop()
	k.pop()
	k.put(P.chest(k, 0.86, 0.46, 0.40, "m.plank"), k.at(Vector3(-3.55, y0, 16.95), PI * 0.5))
	k.sol_box(-3.80, y0, 16.5, -3.30, y0 + 0.42, 17.4)
	for i in 5:      # some of what was in it lies on top
		k.put(link(k, true), Transform3D(Basis(Vector3.UP, 0.3 + i * 1.1) * Basis(Vector3.RIGHT, 0.10 * (i % 2)), Vector3(-3.60 + 0.10 * (i % 2), y0 + 0.445 + 0.03 * (i / 2), 16.70 + 0.13 * i)))
	k.put(P.bench(k, 1.5, "fm.grey", 0.32), k.at(Vector3(-3.70, y0, 19.0), PI * 0.5))
	k.sol_box(-3.95, y0, 18.62, -3.50, y0 + 0.44, 19.75)
	k.put(Hearth.coil(k), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-3.94, 1.55, 19.2)))
	k.put(P.lantern(k, 0.35, 0.14, 0.38), Transform3D(Basis.IDENTITY, Vector3(2.0, y1 - 0.02, 17.4)))
	z.call("omni", Vector3(2.0, 3.05, 17.4), Color(1.0, 0.66, 0.36), 0.50, 6.0, {"att": 1.1, "size": 0.1, "name": "HarpLamp"})
	# the day comes by the door and by the slots, and off the river
	z.call("lit", z.call("area", Vector3(3.55, 0.66, 20.55), Vector3(-0.35, -0.10, -1), 1.05, 1.9, Color(0.86, 0.94, 1.0), 1.5, 8.5, {"att": 1.0, "name": "DoorDay"}), "day")
	z.call("lit", z.call("area", Vector3(0, 3.55, 20.10), Vector3(0, -0.45, -1), 3.0, 0.75, Color(0.92, 0.96, 1.0), 0.8, 7.0, {"att": 1.0, "name": "SlotDay", "shadow": false}), "day")
	var gl := k.buf("ja.glim")
	for q: Array in [[Vector3(-3.95, y1 - 0.02, 20.0), V(-3.95, 0.0)], [Vector3(3.95, y1 - 0.02, 20.0), V(3.95, 0.0)], [Vector3(3.95, y1 - 0.02, 14.2), V(3.95, 5.8)], [Vector3(-3.95, y1 - 0.02, 14.2), V(-3.95, 5.8)]]:
		gl.v.append(q[0])
		gl.n.append(Vector3.DOWN)
		gl.t.append_array(PackedFloat32Array([1, 0, 0, 1]))
		gl.u.append(q[1])
	var gb := gl.v.size() - 4
	var up := (gl.v[gb + 1] - gl.v[gb]).cross(gl.v[gb + 2] - gl.v[gb]).y > 0.0
	gl.i.append_array(PackedInt32Array([gb, gb + 1, gb + 2, gb, gb + 2, gb + 3]) if up else PackedInt32Array([gb, gb + 2, gb + 1, gb, gb + 3, gb + 2]))
	host.call("with_day", "ja.glim", "energy", 0.34, 0.0)
	Hearth.air(z, Vector3(0, 1.8, 17.2), Vector3(8.2, 4.5, 6.9), Color(0.26, 0.29, 0.33), 0.22)
	z.call("bounce", Vector3(0, 1.8, 17.3), Vector3(8.8, 5.0, 7.2), {"sub": VoxelGI.SUBDIV_64, "interior": true, "energy": 1.2, "prop": 0.62})
	# to be struck
	var names := ["first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth"]
	for c in 9:
		var p := at_string(c, 1.62)
		z.call("use", p, "Strike the %s chain" % names[c], func() -> void: strike(z, c, true),
			{"id": "chain_%d" % (c + 1), "name": "The %s chain" % names[c], "sub": "from the west", "reach": 2.3, "toward": Vector3(0, 0, 1), "view": Vector3(0, 0.6, 1.6),
			"box": [p.x - 0.11, 0.9, 15.3, p.x + 0.11, 2.5, 17.1]})
	# and twice a day they are, by whoever is responsible for them
	var clock := {"on": -1, "t": 0.0}
	z.call("tick", func(dt: float) -> void:
		var h: float = host.get("sim_hour")
		if int(clock["on"]) < 0:
			if (h > 6.40 and h < 6.42 or h > 18.45 and h < 18.47):
				clock["on"] = 0
				clock["t"] = 0.0
			return
		clock["t"] = float(clock["t"]) - dt
		if float(clock["t"]) <= 0.0:
			if int(clock["on"]) >= 9:
				if h > 6.5 and h < 18.4 or h > 18.55:
					clock["on"] = -1
				return
			strike(z, int(ORDER[int(clock["on"])]) - 1, false)
			clock["on"] = int(clock["on"]) + 1
			clock["t"] = 1.05 if int(clock["on"]) != 5 else 1.9)


static func anchor(k: Kit) -> String:
	var nm := "ja_anchor"
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 40.0)
	q.bx("m.gran", -0.20, -0.75, -0.26, 0.20, -0.10, 0.10, 0.05, "b")
	_ring(q, "fm.iron", Vector3(0, -0.02, 0.02), Basis(Vector3(0, 0, 1), PI * 0.5) * Basis(Vector3.RIGHT, 0.75), 0.26, 0.20, 0.026, 7)
	q.bx("fm.iron", -0.05, -0.40, -0.05, 0.05, -0.02, 0.05, 0.012, "")
	q.bx("fm.iron", -0.15, -0.11, -0.03, 0.15, -0.05, 0.03, 0.010, "")
	return nm


static func washing(k: Kit) -> void:
	var a := Vector3(0.0, 3.60, 19.86)
	# a shirt, and two stockings, on the short stretch between the wall and the trunk
	for q: Array in [["h.wash", 0.10, 0.50, 0.78], ["h.wool2", 0.70, 0.13, 0.46], ["h.wool2", 0.88, 0.13, 0.44]]:
		var p := a.lerp(Vector3(0.0, 3.40, 18.55), float(q[1]))
		var rows: Array = []
		for j in 6:
			var row := PackedVector3Array()
			for i in 5:
				var u := i / 4.0 - 0.5
				row.append(p + Vector3(0.03 * sin(i * 2.2 + j) + (0.05 if j == 0 else 0.0) * 0.0, -float(q[3]) * j / 5.0, float(q[2]) * u * (1.0 + 0.10 * j / 5.0) * -1.0))
			rows.append(row)
		P.cloth(k, q[0], rows)


## a chain is struck. `mine`: by whoever has come in, and the house over the road takes notice
static func strike(z: Node3D, c: int, mine: bool) -> void:
	var host: Node = z.get("host")
	var turn := ORDER.find(c + 1)
	var step: int = (Valley.TUNE["then"] as Array)[turn]
	var at: Vector3 = z.global_transform * at_string(c, 1.6)
	host.call("note", "chain", at, 0.9 if mine else 0.7, Valley.pitch(step))
	z.set_meta("rung", [c, Time.get_ticks_msec()])      # (upstairs a small bell stirs: `home`)
	if not mine:
		return
	var got: Array = z.get_meta("struck", [])
	got.append(c + 1)
	while got.size() > 9:
		got.pop_front()
	z.set_meta("struck", got)
	if got == ORDER and not host.call("has", "tune_end"):
		host.call("set_flag", "tune_end")
		if host.call("has", "tune_begun"):
			host.call("toast", "The end of it", "The last one goes on for a while. It is the end of something that begins elsewhere. Overhead a chair is pushed back. Somebody up there has been waiting to hear the rest of it since they were a child.", 11.0)
		else:
			host.call("toast", "The nine chains", "The last one goes on for a while. Overhead somebody says: \"There. That is how it ends.\" After a pause: \"How does it begin?\"", 11.0)


# ------------------------------------------------------------------ over the road
static func home(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var y := ROOM
	var y1 := 11.32
	var x0 := -5.12
	var x1 := 5.12
	var z0 := 12.53
	var z1 := 21.47
	k.flat("f.wood", F.box(-5.3, 12.35, 5.3, 21.65), y)
	k.sol_floor(F.box(-5.35, 12.3, 5.35, 21.7), y, 0.30)
	# boarded inside
	var win := func(s: float, w := 0.86, h := 1.16) -> Dictionary: return {"s": s, "w": w, "h": h, "y": 9.52, "deep": 0.14, "fill": "p.day", "fill_d": 0.13}
	var n := M.Flat.new(V(x0, z0), V(x1, z0), V(0, 17))
	var s := M.Flat.new(V(x1, z1), V(x0, z1), V(0, 17))
	var w := M.Flat.new(V(x0, z1), V(x0, z0), V(0, 17))
	var e := M.Flat.new(V(x1, z0), V(x1, z1), V(0, 17))
	var kn := [win.call(5.35 - 2.95 + 5.12 - 0.0, 1.24, 1.46), win.call(5.35 - 7.75 + 5.12, 1.24, 1.46)]
	M.wall(k, "m.pale", n, 0.25, y, y1, kn, {"solid": false, "revkey": "m.plank"})
	M.wall(k, "m.pale", s, 0.25, y, y1, [{"s": 5.12, "w": BAY[1] - BAY[0], "h": BAY[3] - BAY[2], "y": BAY[2], "deep": 0.25}, win.call(5.12 - (1.75 - 5.35)), win.call(5.12 - (8.95 - 5.35))], {"solid": false, "revkey": "m.plank"})
	M.wall(k, "m.pale", w, 0.25, y, y1, [{"s": z1 - 19.5, "w": 1.10, "h": 2.02, "y": y, "deep": 0.25}, win.call(z1 - (12.3 + 2.6))], {"solid": false, "revkey": "m.plank"})
	M.wall(k, "m.pale", e, 0.25, y, y1, [win.call(21.7 - 6.6 - z0), win.call(21.7 - 2.4 - z0)], {"solid": false, "revkey": "m.plank"})
	for q: Array in [[n, 5.35 - 2.95 + 5.12, 1.24, 1.46], [n, 5.35 - 7.75 + 5.12, 1.24, 1.46], [s, 5.12 - (1.75 - 5.35), 0.86, 1.16], [s, 5.12 - (8.95 - 5.35), 0.86, 1.16], [w, z1 - 14.9, 0.86, 1.16], [e, 21.7 - 6.6 - z0, 0.86, 1.16], [e, 21.7 - 2.4 - z0, 0.86, 1.16]]:
		var f: M.Flat = q[0]
		var c := f.p(q[1], 9.52, 0.0)
		k.push(Transform3D(Basis(f.e, Vector3.UP, f.m) if f.e.cross(Vector3.UP).dot(f.m) > 0.0 else Basis(-f.e, Vector3.UP, f.m), c))
		Farm.lattice(k, "m.beamd", -float(q[2]) * 0.5, float(q[2]) * 0.5, 0.0, q[3], -0.125, -0.095)
		k.pop()
	# firm walls, with the door and the window left out
	k.sol_box(-5.5, y, 12.1, 5.5, y1, z0)
	k.sol_box(x1, y, 12.1, 5.5, y1, 21.8)
	k.sol_box(-5.5, y, z1, -1.62, y1, 21.8)
	k.sol_box(1.62, y, z1, 5.5, y1, 21.8)
	k.sol_box(-1.62, y, z1, 1.62, float(BAY[2]) - 0.02, 21.8)
	k.sol_box(-1.62, BAY[3], z1, 1.62, y1, 21.8)
	k.sol_box(-5.5, y, 12.1, x0, y1, 18.95)
	k.sol_box(-5.5, y, 20.05, x0, y1, 21.8)
	k.sol_box(-5.5, y + 2.02, 18.9, x0, y1, 20.1)
	k.sol_box(-5.5, y1, 12.1, 5.5, y1 + 0.2, 21.8)
	# overhead
	k.flat("m.plank", F.box(-5.3, 12.4, 5.3, 21.6), y1, false)
	for i in 8:
		var x := -4.55 + 1.3 * i
		k.bx("m.beam", x - 0.09, y1 - 0.20, z0, x + 0.09, y1, z1, 0.015, "tns")
	k.bx("m.beamd", x0, y1 - 0.40, 16.86, x1, y1 - 0.20, 17.12, 0.02, "we")
	k.bx("m.beamd", -1.20, y, 16.88, -1.0, y1 - 0.4, 17.08, 0.02, "tb")      # the one post
	k.sol_box(-1.22, y, 16.86, -0.98, y1, 17.10)
	# the sleeping room, behind boards
	var bx1 := 1.90
	M.wall(k, "m.plank", M.Flat.new(V(bx1, z0), V(bx1, z1), V(0, 17)), 0.05, y, y1, [{"s": 3.1, "w": 1.05, "h": 2.0, "y": y}], {"back": true, "solid": true})
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(bx1 - 0.01, y, z0 + 3.1)))
	for q: Array in [[-0.60, 0.0, -0.525, 2.06], [0.525, 0.0, 0.60, 2.06], [-0.66, 2.0, 0.66, 2.10]]:
		k.bx("m.beamd", q[0], q[1], -0.07, q[2], q[3], 0.03, 0.006, "b")
	k.pop()
	k.put(Hearth.bed(k, "c.maro"), k.at(Vector3(4.60, y, 14.4), PI * 0.5 + PI))
	k.put(Hearth.bed(k, "c.wool"), k.at(Vector3(4.60, y, 17.4), PI * 0.5 + PI))
	k.sol_box(4.1, y, 13.3, 5.12, y + 0.44, 18.5)
	k.put(P.chest(k, 1.0, 0.5, 0.5, "o.red" if false else "m.lacr"), k.at(Vector3(3.2, y, 20.9), PI))
	k.sol_box(2.7, y, 20.6, 3.7, y + 0.5, 21.4)
	k.put(Hearth.hooks(k, 1.4, ["c.wool", "c.maro", "", "c.felt"]), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(bx1 + 0.05, y + 1.75, 18.0)))
	z.call("omni", Vector3(3.5, y + 1.9, 16.6), Color(1.0, 0.80, 0.58), 0.25, 4.5, {"att": 1.0, "name": "Chamber", "shadow": false})
	# the hearth, and what is about it
	Hearth.stove(z, k, Vector3(0.62, y, 12.62), 0.0, {"name": "KeepersHearth", "e": 0.75, "r": 5.5})
	k.put(Hearth.churn(k), k.at(Vector3(-0.52, y, 12.86)))
	k.sol_cyl(Vector3(-0.52, y, 12.86), 0.14, 1.0)
	k.put(Farm.logs(k, 0.9, 3, 1), k.at(Vector3(1.40, y, 14.55), -PI * 0.5))
	k.sol_box(1.42, y, 14.1, 1.90, y + 0.55, 15.0)
	k.put(Hearth.shelf(k, 1.7, 3, 4), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x0 + 0.01, y + 1.20, 16.5)))
	k.put(Hearth.shelf(k, 1.1, 2, 9), Transform3D(Basis.IDENTITY, Vector3(0.60, y + 1.55, z0 + 0.01)))
	k.put(P.low_table(k, 1.35, 0.72, 0.34, "m.timb"), k.at(Vector3(-2.9, y, 17.9), 0.0))
	k.sol_box(-3.58, y, 17.54, -2.22, y + 0.34, 18.26)
	for q: Array in [[-3.25, 0.31, 17.85], [-2.55, 0.31, 18.0], [-2.85, 0.31, 17.7]]:
		k.put(Hearth.bowl(k), Transform3D(Basis.IDENTITY, Vector3(q[0], y + 0.34, q[2])))
	k.put(Hearth.kettle(k), Transform3D(Basis(Vector3.UP, 2.4), Vector3(-2.45, y + 0.34, 17.72)))
	for q: Array in [[-3.0, 17.05, 180.0], [-2.4, 18.75, 0.0], [-3.4, 18.72, 10.0]]:
		k.put(P.cushion(k, "c.wool"), k.at(Vector3(q[0], y, q[1]), P.face(q[2])))
	P.rug(k, Vector3(-2.9, y + 0.006, 17.9), 2.9, 2.6, 0.0)
	k.put(Hearth.wool(k), k.at(Vector3(-4.75, y, 17.75)))
	k.put(Hearth.broom(k), k.at(Vector3(-4.95, y, 20.55), PI * 0.5))
	k.put(Hearth.boots(k, true), k.at(Vector3(-4.70, y, 20.75), 0.3))
	k.put(Hearth.boots(k), k.at(Vector3(-4.35, y, 20.9), -0.2))
	k.put(Hearth.hooks(k, 1.2, ["c.wool", "", "c.felt", ""]), Transform3D(Basis(Vector3.UP, PI), Vector3(-4.4, y + 1.78, z1 - 0.005)))
	# the cousin's: along the north wall
	Hearth.cousin(z, k, k.at(Vector3(-3.95, y, 13.03), 0.0), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x0 + 0.005, y + 1.62, 18.70)), 60)
	# nine bells, each on a thread that comes up through the floor
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(bx1 - 0.012, y, 19.3)))      # (+x runs south to north here: west is at the right hand)
	k.bx("m.beamd", -1.35, 1.92, 0.0, 1.35, 2.0, 0.07, 0.008, "n")
	for c in 9:
		var x := 1.20 - 0.30 * c
		k.tube("m.rope", PackedVector3Array([Vector3(x, 0.0, 0.055), Vector3(x, 1.93, 0.055)]), 0.0022, 3)
		k.lathe_at("o.dark", V(x, 0.055), PackedVector2Array([V(0.012, 0.001), V(0.0, 0.002)]), 8)
	k.pop()
	var bells: Array = []
	for c in 9:
		var q := Kit.new()
		q.lathe("m.brass2", PackedVector2Array([V(0.030, -0.070), V(0.032, -0.066), V(0.024, -0.040), V(0.019, -0.016), V(0.009, -0.004), V(0.0, -0.002)]), 14)
		q.ball("fm.iron", Vector3(0, -0.062, 0), 0.007, 6)
		bells.append(z.call("mover", "Bell%d" % (c + 1), q, Transform3D(Basis.IDENTITY, Vector3(bx1 - 0.085, y + 1.915, 19.3 - 1.20 + 0.30 * c)), false))
	var stir := PackedFloat32Array()
	stir.resize(9)
	var seen := [0]
	z.call("tick", func(dt: float) -> void:
		var got: Array = z.get_meta("rung", [-1, 0])
		if int(got[1]) != int(seen[0]):
			seen[0] = got[1]
			if int(got[0]) >= 0:
				stir[got[0]] = 1.0
				host.call("sound", "chime", z.global_transform * (bells[got[0]] as Node3D).position, 0.25)
		var now: int = z.get_meta("crossing", 0)      # (how many of something are on the boards: ls_h_jang.gd says)
		if now > 0 and randf() < dt * 2.2 * minf(now, 6.0):
			var i := randi() % 9
			if stir[i] < 0.25:
				host.call("sound", "chime", z.global_transform * (bells[i] as Node3D).position, 0.12)
			stir[i] = maxf(stir[i], 0.7)
		for c in 9:
			if stir[c] > 0.002:
				stir[c] *= exp(-dt * 0.9)
				(bells[c] as Node3D).rotation.x = 0.55 * stir[c] * sin(Time.get_ticks_msec() * 0.011 + c))
	# its light: the valley's, and at night the hearth's and one lamp's
	z.call("lit", z.call("area", Vector3(0, 10.15, 21.35), Vector3(0, -0.15, -1), 2.9, 1.5, Color(0.80, 0.90, 1.0), 1.5, 9.5, {"att": 1.0, "name": "BayDay"}), "day")
	z.call("lit", z.call("area", Vector3(-2.4, 10.3, 12.72), Vector3(0, -0.35, 1), 1.1, 1.3, Color(1.0, 0.95, 0.86), 0.9, 6.5, {"att": 1.0, "name": "NorthDay", "shadow": false}), "day")
	z.call("lit", z.call("area", Vector3(5.0, 10.2, 17.0), Vector3(-1, -0.3, 0), 4.0, 1.0, Color(0.95, 0.95, 0.92), 0.5, 5.0, {"att": 1.0, "name": "ChamberDay", "shadow": false}), "day")
	k.put(P.lantern(k, 0.40, 0.15, 0.42), Transform3D(Basis.IDENTITY, Vector3(-2.55, y1 - 0.02, 17.9)))
	z.call("lit", z.call("omni", Vector3(-2.55, y + 1.68, 17.9), Color(1.0, 0.68, 0.38), 0.75, 6.5, {"att": 1.1, "size": 0.12, "name": "KeepersLamp"}), "night", 0.12)
	host.call("with_day", "p.day", "up", 1.0, 0.02)
	Hearth.air(z, Vector3(0, 10.05, 17.0), Vector3(10.4, 2.7, 9.1), Color(0.34, 0.30, 0.25), 0.24)
	z.call("bounce", Vector3(0, 10.05, 17.0), Vector3(10.6, 2.9, 9.3), {"sub": VoxelGI.SUBDIV_64, "interior": true, "energy": 1.2, "prop": 0.62, "more": true})
	# and a door
	P.door(z, "KeepersDoor", Transform3D(Basis(Vector3.UP, P.face(270.0)), Vector3(-5.30, y, 19.5)), 1.06, 1.98, {"one": true, "key": "m.plank", "strap": "fm.iron", "near": 1.7})


# ------------------------------------------------------------------ at its sides
static func flank(_z: Node3D, k: Kit, g: Variant) -> void:
	# west: a stair of boards up to the keepers' door
	k.push(k.at(Vector3(-6.14, TOP, 10.4), PI))
	k.stair("fm.grey", 0, 0, 0, 1.16, (8.75 - TOP) / 25.0, 7.8 / 25.0, 25, {"open": true})
	k.pop()
	var y := 8.75
	k.bx("fm.grey", -6.75, y - 0.07, 18.14, -5.36, y, 21.1, 0.01, "")
	k.sol_box(-6.75, y - 0.3, 18.1, -5.3, y, 21.1)
	for x: float in [-6.68, -5.62]:
		k.bx("m.beam", x - 0.07, y - 0.25, 18.14, x + 0.07, y - 0.07, 21.1, 0.01, "")
	for q: Array in [[-6.68, 18.3], [-6.68, 21.0]]:
		var gy: float = g.call("at", q[0], q[1])
		k.tube("m.beam", PackedVector3Array([Vector3(q[0], gy - 0.4, q[1]), Vector3(q[0] + 0.02, y - 0.2, q[1])]), [0.13, 0.10], 9)
		k.sol_cyl(Vector3(q[0], gy - 0.4, q[1]), 0.14, y - gy)
		k.tube("m.beam", PackedVector3Array([Vector3(q[0], y - 1.5, q[1]), Vector3(-5.30, y - 0.28, q[1])]), 0.06, 7)
	# its rail: posts, two bars; firm
	var pts := PackedVector3Array([Vector3(-6.70, TOP + 0.95, 10.45), Vector3(-6.70, y + 0.95, 18.2), Vector3(-6.70, y + 0.95, 21.02), Vector3(-5.40, y + 0.95, 21.02)])
	for off: float in [0.0, -0.45]:
		var l := PackedVector3Array()
		for p in pts:
			l.append(p + Vector3(0, off, 0))
		k.tube("fm.grey", l, 0.030 if off == 0.0 else 0.022, 7, true)
	for p: Vector3 in [Vector3(-6.70, TOP, 10.45), Vector3(-6.70, lerpf(TOP, y, 0.33), 13.0), Vector3(-6.70, lerpf(TOP, y, 0.66), 15.6), Vector3(-6.70, y, 18.2), Vector3(-6.70, y, 19.6), Vector3(-6.70, y, 21.02), Vector3(-5.42, y, 21.02)]:
		k.tube("fm.grey", PackedVector3Array([p - Vector3(0, 0.15, 0), p + Vector3(0, 1.02, 0)]), 0.036, 7, true)
	k.sol_hull(PackedVector3Array([Vector3(-6.78, TOP, 10.4), Vector3(-6.66, TOP, 10.4), Vector3(-6.78, TOP + 1.0, 10.4), Vector3(-6.66, TOP + 1.0, 10.4), Vector3(-6.78, y, 18.2), Vector3(-6.66, y, 18.2), Vector3(-6.78, y + 1.0, 18.2), Vector3(-6.66, y + 1.0, 18.2)]))
	k.sol_box(-6.78, y, 18.1, -6.66, y + 1.0, 21.1)
	k.sol_box(-6.78, y, 20.98, -5.3, y + 1.0, 21.1)
	# east: steps of stone down the bank to the river, a wall at their side
	k.push(k.at(Vector3(6.85, -0.50, 22.0), 0.0))
	k.stair("m.gran", 0, 0, 0, 1.7, 5.08 / 30.0, 9.6 / 30.0, 30)
	k.pop()
	g.call("keep", F.box(5.95, 12.2, 7.75, 22.3), 0.1)
	Farm.dry(k, g, PackedVector2Array([V(8.02, 11.6), V(8.02, 22.4)]), {"h": 0.85, "key": "fm.dry", "t": 0.46})
	Farm.dry(k, g, PackedVector2Array([V(5.45, 11.9), V(4.2, 11.9), V(3.1, 11.6)]), {"h": 0.95, "key": "fm.dry", "t": 0.46})
	Farm.dry(k, g, PackedVector2Array([V(-2.6, 11.6), V(-5.0, 11.9)]), {"h": 0.95, "key": "fm.dry", "t": 0.46})
	# before the room of the chains: flags on the river's gravel
	Farm.drape(k, g, "fm.flag", PackedVector2Array([V(-5.0, 21.5), V(8.3, 21.5), V(8.6, 23.6), V(6.6, 25.4), V(-4.6, 25.2)]), 0.06)
	k.bx("m.chis", 2.78, CELL - 0.35, ZN - 0.42, 4.32, CELL, ZN + 0.36, 0.02, "b")
	k.sol_box(2.7, CELL - 0.4, 20.0, 4.4, CELL, ZN + 0.36)


# ------------------------------------------------------------------ the other bank
static func over_there(z: Node3D, k: Kit, g: Variant) -> void:
	var y := deck(ZS) - 0.02
	var foot := -1.9
	g.call("keep", F.box(-5.0, ZS - 0.4, 5.0, 212.6), 0.2)
	k.taper("w.block", F.box(-5.1, ZS - 0.42, 5.1, 212.9), foot, F.box(-4.75, ZS, 4.75, 212.4), y - 0.20)
	k.bx("w.rim", -4.85, y - 0.20, ZS - 0.10, 4.85, y - 0.02, 212.5, 0.03, "b")
	k.flat("w.walk", F.box(-4.7, ZS + 0.02, 4.7, 212.4), y)
	k.sol_box(-4.95, foot, ZS - 0.2, 4.95, y, 212.6)
	# the house's lanterns carry the outer chains
	for e: float in [-1.0, 1.0]:
		var x := e * 2.0
		k.taper("w.block", F.box(x - 0.36, ZS + 0.18, x + 0.36, ZS + 0.90), y, F.box(x - 0.30, ZS + 0.24, x + 0.30, ZS + 0.84), y + 2.34)
		k.bx("w.rim", x - 0.38, y + 2.34, ZS + 0.16, x + 0.38, y + 2.46, ZS + 0.92, 0.03)
		k.sol_box(x - 0.36, y, ZS + 0.18, x + 0.36, y + 2.5, ZS + 0.90)
		k.push(k.at(Vector3(x, y + 1.20, ZS + 0.54)))
		if not k.has_part("ja_lant"):
			var q := k.part("ja_lant", 0.0)
			A.lantern_stone(q)
		k.pop()
		k.put("ja_lant", k.at(Vector3(x, y + 1.20, ZS + 0.54)))
		for c: Array in [[2.10, 2.25], [1.90, 1.12]]:      # behind them they go down into the rock
			var a := Vector3(e * float(c[0]), y + float(c[1]) + 0.02, ZS)
			var b := Vector3(e * float(c[0]), y + float(c[1]) + 0.02, ZS + 0.9)
			var d := Vector3(e * (float(c[0]) + 0.35), y + 0.10, ZS + 0.9 + 2.3 * float(c[1]))
			string(k, PackedVector3Array([a, b, d]))
			k.put(anchor(k), Transform3D(Basis(Vector3.UP, 0.0), d + Vector3(0, 0.0, 0)))
		k.sol_hull(PackedVector3Array([Vector3(e * 1.8, y, ZS + 0.9), Vector3(e * 2.6, y, ZS + 0.9), Vector3(e * 1.8, y + 2.2, ZS + 0.9), Vector3(e * 2.3, y + 2.2, ZS + 0.9), Vector3(e * 2.2, y, ZS + 6.2), Vector3(e * 2.6, y, ZS + 6.2)]))
	for i in 9:      # what weighs the rest of them down
		var x := [-4.1, -3.5, 3.6, 4.2, -4.3, 4.3, -3.7, 3.8, -4.2][i] as float
		k.put(Farm.stone(k, i % 4, 0.62, "m.gran"), Transform3D(Basis(Vector3.UP, i * 1.7), Vector3(x, y + 0.12, ZS + 1.4 + 1.35 * (i / 2))))
	z.call("lit", z.call("omni", Vector3(0, y + 2.6, ZS + 0.6), Color(1.0, 0.72, 0.42), 0.8, 8.0, {"att": 1.2, "name": "FarLamps", "shadow": false}), "night", 0.0)
	k.put(P.basket(k, 0.26, 0.34), k.at(Vector3(-2.75, y, ZS + 1.3), 0.4))
	k.sol_cyl(Vector3(-2.75, y, ZS + 1.3), 0.27, 0.4)
	for i in 9:
		var a := i * 2.4
		var r := 0.055 * sqrt(i)
		k.put(Farm.stone(k, i % 4, 0.075, "m.gran" if i % 3 > 0 else "m.chis"), Transform3D(Basis(Vector3.UP, a), Vector3(-2.75 + r * cos(a), y + 0.27 + 0.012 * (i % 3), ZS + 1.3 + r * sin(a))))
	k.tube("m.beam", PackedVector3Array([Vector3(-3.15, y, ZS + 1.3), Vector3(-3.15, y + 1.25, ZS + 1.3)]), 0.035, 7, true)
	arrow(k, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-3.115, y + 1.12, ZS + 1.3)), -1.0)
