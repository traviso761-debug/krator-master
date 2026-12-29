extends RefCounted
## THE WAY UP, its lower half: the bridge over the mere, the gate, the pool the house stands in, the broad steps with the water down their middle, the forecourt, the yards for goods, the
## drill ground. (ls_approach.gd has the cliff, the stair and the terrace; ls_z_front.gd who is there and what is said.)
##
##   WHAT ONE SEES, IN ORDER. From the far end of the bridge the crown of the house stands over the gate. As one goes toward it, it sinks: at the gate there is nothing but a white wall and a
##   hole in it. Then the passage, wide and red and low in the light; and then all of it at once, head down in the water.
##
##   ONE GOES IN BY THE LEFT AND OUT BY THE RIGHT, and has the water at the right hand both ways, as one has everything here that is worth going round.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const F := preload("res://longsong/ls_face.gd")
const A := preload("res://longsong/ls_approach.gd")
const Land := preload("res://longsong/ls_land.gd")
const Flora := preload("res://longsong/ls_tree.gd")

const Y := -7.5
const PIERS := [-247.0, -237.6, -228.2, -218.8, -209.4]
const REFUGE := -228.2


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


# ------------------------------------------------------------------ stones with four corners below and four above
static func _q(k: Kit, key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, mid: Vector3) -> void:
	var n := (c - a).cross(d - b)
	if n.length_squared() < 1e-9:
		return
	n = n.normalized()
	if n.dot((a + b + c + d) * 0.25 - mid) < 0.0:
		n = -n
	k.quad(key, a, b, c, d, n)


## b, t: its corners, the same way round; skip: "t", "b", and "0" to "3" for its sides
static func hexa(k: Kit, key: String, b: Array, t: Array, skip := "") -> void:
	var mid := Vector3.ZERO
	for j in 4:
		mid += (b[j] as Vector3) + (t[j] as Vector3)
	mid /= 8.0
	for j in 4:
		if not str(j) in skip:
			_q(k, key, b[j], b[(j + 1) % 4], t[(j + 1) % 4], t[j], mid)
	if not "t" in skip:
		_q(k, key, t[0], t[1], t[2], t[3], mid)
	if not "b" in skip:
		_q(k, key, b[0], b[1], b[2], b[3], mid)


static func _off(pts: PackedVector2Array, d: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := pts.size()
	for j in n:
		var e0 := (pts[j] - pts[j - 1]).normalized() if j > 0 else (pts[1] - pts[0]).normalized()
		var e1 := (pts[j + 1] - pts[j]).normalized() if j < n - 1 else (pts[n - 1] - pts[n - 2]).normalized()
		var a := V(-e0.y, e0.x)
		var b := V(-e1.y, e1.x)
		out.append(pts[j] + (a + b) / maxf(0.3, 1.0 + a.dot(b)) * d)
	return out


## A low wall along a line. It lies on the right hand of whoever goes along it (as a map shows it: north up); `side` -1: on the left. o: t 0.46, ch (its coping, 0.15), key, cope,
## ys (how much higher or lower it stands at each point), up (how high it is solid), solid, band (so much brushwood under its coping)
static func low(k: Kit, pts: PackedVector2Array, side: float, y: float, h: float, o := {}) -> void:
	var t: float = o.get("t", 0.46)
	var ch: float = o.get("ch", 0.15)
	var a := _off(pts, 0.0)
	var b := _off(pts, t * side)
	var c := _off(pts, -0.07 * side)
	var d := _off(pts, (t + 0.07) * side)
	var ys: Array = o.get("ys", [])
	var v := func(p: Vector2, j: int, u: float) -> Vector3: return Vector3(p.x, y + u + (float(ys[j]) if not ys.is_empty() else 0.0), p.y)
	var last := pts.size() - 2
	for j in last + 1:
		var ends := ("" if j == 0 else "3") + ("" if j == last else "1")
		hexa(k, o.get("key", "o.lime"), [v.call(a[j], j, 0.0), v.call(a[j + 1], j + 1, 0.0), v.call(b[j + 1], j + 1, 0.0), v.call(b[j], j, 0.0)],
			[v.call(a[j], j, h - ch), v.call(a[j + 1], j + 1, h - ch), v.call(b[j + 1], j + 1, h - ch), v.call(b[j], j, h - ch)], "tb" + ends)
		hexa(k, o.get("cope", "m.grand"), [v.call(c[j], j, h - ch), v.call(c[j + 1], j + 1, h - ch), v.call(d[j + 1], j + 1, h - ch), v.call(d[j], j, h - ch)],
			[v.call(c[j], j, h), v.call(c[j + 1], j + 1, h), v.call(d[j + 1], j + 1, h), v.call(d[j], j, h)], ends)
		if o.has("band"):      # (brushwood, as under every parapet of the house, on both of its faces)
			var bh: float = o["band"]
			for f: Array in [[a, -0.03], [b, 0.03]]:
				var pq: PackedVector2Array = f[0]
				var en := (pq[j + 1] - pq[j]).normalized()
				var of := V(-en.y, en.x) * side * float(f[1])
				var p0: Vector3 = v.call(pq[j] + of, j, h - ch - bh)
				var p1: Vector3 = v.call(pq[j + 1] + of, j + 1, h - ch - bh)
				k.quad("o.brush", p0, p1, p1 + Vector3(0, bh, 0), p0 + Vector3(0, bh, 0), Vector3(of.x, 0, of.y).normalized())
				k.quad("o.black", p0 + Vector3(0, -0.02, 0), p1 + Vector3(0, -0.02, 0), p1 - Vector3(of.x, 0.0, of.y), p0 - Vector3(of.x, 0.0, of.y), Vector3.DOWN)
		if o.get("solid", true):
			var up: float = o.get("up", h)
			k.sol_hull(PackedVector3Array([v.call(a[j], j, -0.3), v.call(a[j + 1], j + 1, -0.3), v.call(b[j + 1], j + 1, -0.3), v.call(b[j], j, -0.3), v.call(a[j], j, up), v.call(a[j + 1], j + 1, up), v.call(b[j + 1], j + 1, up), v.call(b[j], j, up)]))


# ------------------------------------------------------------------ ground that somebody mows
## a sheet of it. h(x, z) its height, dress(x, z) -> [bare, grows, wet]
static func ground(z: Node3D, nm: String, x0: float, z0: float, x1: float, z1: float, step: float, h: Callable, dress := Callable()) -> void:
	var nx := maxi(1, ceili((x1 - x0) / step))
	var nz := maxi(1, ceili((z1 - z0) / step))
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var t := PackedInt32Array()
	for j in nz + 1:
		for i in nx + 1:
			var x := lerpf(x0, x1, float(i) / nx)
			var zz := lerpf(z0, z1, float(j) / nz)
			v.append(Vector3(x, h.call(x, zz), zz))
			n.append(Vector3(float(h.call(x - 0.4, zz)) - float(h.call(x + 0.4, zz)), 0.8, float(h.call(x, zz - 0.4)) - float(h.call(x, zz + 0.4))).normalized())
			var d: Array = dress.call(x, zz) if dress.is_valid() else [0.0, 1.0, 0.0]
			c.append(Color(d[0], 0.0, d[1], 1.0))
			uv.append(Vector2(0.0, d[2]))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			t.append_array([a, a + 1, a + nx + 2, a, a + nx + 2, a + nx + 1])
	(load("res://longsong/ls_out.gd") as GDScript).call("_mesh", z, nm, "land", v, n, c, uv, t, false)


static func swell(x: float, zz: float) -> float:
	return 0.09 * Land.noise("lawn", 95, 11.0, 2).get_noise_2d(x, zz)


# ------------------------------------------------------------------ THE BRIDGE
static func bridge(z: Node3D, k: Kit) -> void:
	A._flags(k, -3.62, -262.0, 3.62, -198.0, Y)
	for q: Array in [[-5.6, -3.62], [3.62, 5.6]]:      # (its arms open toward whoever comes)
		var e := signf(q[0] + q[1])
		var tri := PackedVector2Array([V(3.62 * e, -262.0), V(5.62 * e, -262.0), V(3.62 * e, -254.0)])
		k.flat("w.walk", tri, Y)
		k.sol_floor(tri, Y)
	for e: float in [-1.0, 1.0]:
		var run := M.Flat.new(V(4.3 * e, -252.0), V(4.3 * e, -198.4), V(20.0 * e, -225.0))
		var ops: Array = []
		for i in 5:
			ops.append({"s": 9.7 + 9.4 * i, "w": 7.6, "h": 8.15, "y": -17.2, "rise": 7.0, "nosill": true, "trim": ["m.grand", 0.50, 0.05]})
		M.wall(k, "w.block", run, 4.3, -21.8, -7.50, ops, {"solid": false})      # (no higher than the deck: the place to stand aside in goes out over it)
		# a course of longer stones under its parapet
		for q: Vector2 in [V(-252.0, -231.0), V(-225.4, -198.4)]:      # (not across the place to stand aside in)
			k.bx("m.grand", minf(4.0 * e, 4.46 * e), -7.52, q.x, maxf(4.0 * e, 4.46 * e), -7.20, q.y, 0.03, "ns")
		low(k, PackedVector2Array([V(5.6 * e, -262.0), V(3.6 * e, -254.0), V(3.6 * e, -230.6), V(4.9 * e, -229.6), V(4.9 * e, -226.8), V(3.6 * e, -225.8), V(3.6 * e, -198.5)]), -e, Y, 0.95, {"t": 0.48, "up": 1.15})
		var nook := PackedVector2Array([V(3.6 * e, -230.6), V(4.95 * e, -229.6), V(4.95 * e, -226.8), V(3.6 * e, -225.8)])
		k.flat("w.walk", nook, Y + 0.002)
		k.sol_floor(nook, Y)
		k.sb("w.rim", minf(4.52 * e, 4.9 * e), Y, -229.3, maxf(4.52 * e, 4.9 * e), Y + 0.44, -227.1, 0.03, "b")
		# what parts the water; at the middle one it goes up, and carries a place to stand aside in
		for zz: float in PIERS:
			var p0 := PackedVector2Array([V(4.2 * e, zz - 0.9), V(5.8 * e, zz - 0.32), V(5.8 * e, zz + 0.32), V(4.2 * e, zz + 0.9)])
			if zz == REFUGE:
				k.prism("w.block", p0, -21.8, -11.2, {"top": false})
				var p1 := PackedVector2Array([V(4.2 * e, zz - 2.6), V(5.52 * e, zz - 1.6), V(5.52 * e, zz + 1.6), V(4.2 * e, zz + 2.6)])
				k.taper("w.block", p0, -11.2, p1, -8.3, {"top": false})
				k.prism("m.grand", _grown(p1, 0.08), -8.3, -7.5, {"bot": true, "top": false})
			else:
				k.prism("w.block", p0, -21.8, -12.0, {"top": false})
				k.taper("m.grand", p0, -12.0, PackedVector2Array([V(4.2 * e, zz - 0.5), V(4.35 * e, zz - 0.1), V(4.35 * e, zz + 0.1), V(4.2 * e, zz + 0.5)]), -10.8)
				k.put(_post(k), k.at(Vector3(3.84 * e, Y, zz)))
	k.put(_post(k), k.at(Vector3(5.75, Y, -262.1)))
	k.put(_post(k), k.at(Vector3(-5.75, Y, -262.1)))
	# across the road's end: a bar for goats
	k.tube("m.timb", PackedVector3Array([Vector3(-5.5, Y + 0.78, -262.1), Vector3(-1.0, Y + 0.80, -262.12), Vector3(5.5, Y + 0.76, -262.1)]), 0.075, 8, true)
	k.sol_box(-5.6, Y - 0.2, -262.4, 5.6, Y + 1.3, -261.95)


static func _grown(p: PackedVector2Array, d: float) -> PackedVector2Array:
	var c := Vector2.ZERO
	for q in p:
		c += q / p.size()
	var o := PackedVector2Array()
	for q in p:
		o.append(q + Vector2(signf(q.x - c.x), signf(q.y - c.y)) * d)
	return o


## a post of the bridge, and its lantern
static func _post(k: Kit) -> String:
	if k.has_part("fr_post"):
		return "fr_post"
	var q := k.part("fr_post")
	q.bx("o.lime", -0.33, 0.0, -0.33, 0.33, 1.10, 0.33, 0.0, "tb")
	q.taper("m.grand", F.box(-0.40, -0.40, 0.40, 0.40), 1.10, F.box(-0.40, -0.40, 0.40, 0.40), 1.19, {"bot": true, "top": false})
	q.taper("m.grand", F.box(-0.40, -0.40, 0.40, 0.40), 1.19, F.box(-0.25, -0.25, 0.25, 0.25), 1.30)
	q.push(q.at(Vector3(0, 1.30, 0)))
	A.lantern_stone(q)
	q.pop()
	return "fr_post"


# ------------------------------------------------------------------ THE GREAT GATE
## Two towers and a low wall between them, with a hole in it. Over the low wall, between the towers, is just as much sky as the house's crown fills for whoever stands at the far end of the
## bridge; and ten steps on it has gone down behind the wall.
const GATE := {"x": 13.0, "in": 4.9, "z0": -197.4, "z1": -180.6, "top": 10.2, "mid": 3.4, "foot": -8.3, "lean": 0.07, "w": 7.2, "h": 8.6, "rise": 7.2, "hw": 5.8, "c0": -194.5, "c1": -183.5, "spring": -0.5, "vh": 6.5}

static func gate(z: Node3D, k: Kit, m: RefCounted) -> void:
	var g := GATE
	var yf: float = g["foot"]
	var yt: float = g["top"]
	var ym: float = g["mid"]
	var ln: float = g["lean"]
	var d := ln * (yt - ym)
	var x1: float = g["x"]
	var L := 2.0 * (x1 + ln * (yt - yf))
	var op := {"s": L * 0.5, "w": g["w"], "h": float(g["h"]) + Y - yf, "y": yf, "rise": g["rise"], "nosill": true, "trim": ["o.black", 0.62, 0.035]}
	var runs := F.block(k, F.box(-x1 - d, float(g["z0"]) - d, x1 + d, float(g["z1"]) + d), yf, ym, {"t": 0.55, "lean": ln, "ops": {0: [op], 2: [op]}, "rev": "m.grand", "bare": true, "roof": ""})
	for e: float in [-1.0, 1.0]:
		var a := minf(float(g["in"]) * e, x1 * e)
		var b := maxf(float(g["in"]) * e, x1 * e)
		F.block(k, F.box(a, g["z0"], b, g["z1"]), ym, yt, {"lean": ln, "band": 1.10, "boss": 2.7, "rows": [[0, 5.0, "m", 3.2, 0.8, 1.7], [2, 5.0, "m", 3.2, 0.8, 1.7], [1 if e > 0.0 else 3, 5.0, "s", 3.4, 0.4], [3 if e > 0.0 else 1, 5.0, "s", 3.4, 0.0]]})
		for q: Vector2 in [V(x1 - 0.7, float(g["z0"]) + 0.75), V(x1 - 0.7, float(g["z1"]) - 0.75)]:
			k.put(F.finial(k, 1.8), k.at(Vector3(q.x * e, yt - 0.06, q.y)))
	# the low wall between them, and what one walks on behind it
	var xm := float(g["in"]) + d
	for r: int in [0, 2]:
		var run: F.Slope = runs[r]
		var z0 := float(g["z0"]) - d if r == 0 else float(g["z1"]) + d
		var q := F.block(k, F.box(-xm, z0 + 0.105 if r == 0 else z0 - 0.7, xm, z0 + 0.7 if r == 0 else z0 - 0.105), ym, ym + 1.5, {"lean": ln, "skip": [1, 3, 2 - r], "band": 0.72, "boss": 2.2, "roof": ""})
		k.quad("o.lime", Vector3(-xm, ym, z0 + (0.6 if r == 0 else -0.6)), Vector3(xm, ym, z0 + (0.6 if r == 0 else -0.6)), Vector3(xm, ym + 1.35, z0 + (0.6 if r == 0 else -0.6)), Vector3(-xm, ym + 1.35, z0 + (0.6 if r == 0 else -0.6)), Vector3(0, 0, 1 if r == 0 else -1))
		if q.is_empty() or run == null:
			return
	# (the vault is higher than what lies beside it: its back stands up out of the walk like a loaf)
	var over: Array = []
	for zz: float in [float(g["z0"]) - d + 0.5, float(g["c0"]) - 0.35, float(g["c0"]) - 0.35, float(g["c1"]) + 0.35, float(g["c1"]) + 0.35, float(g["z1"]) + d - 0.5]:
		var row := PackedVector3Array()
		var up := over.size() == 2 or over.size() == 3
		for j in 33:
			var x := lerpf(-xm - 0.1, xm + 0.1, j / 32.0)
			row.append(Vector3(x, maxf(ym, float(g["spring"]) + (float(g["vh"]) + 0.3) * (1.0 - pow(x / (float(g["hw"]) + 0.35), 2.0))) if up else ym, zz))
		over.append(row)
	k.sheet("o.roof", over, false, 1.0)
	# on it, against the sky: a wheel, and in the wheel an hourglass
	k.push(k.at(Vector3(0, ym + 1.44, float(g["z0"]) - d + 0.42)))
	k.lathe("m.gran", PackedVector2Array([V(0.62, 0.0), V(0.62, 0.10), V(0.62, 0.10), V(0.50, 0.14), V(0.44, 0.24), V(0.52, 0.32), V(0.52, 0.32), V(0.52, 0.38), V(0.52, 0.38), V(0.0, 0.38)]), 8)
	k.push(k.at(Vector3(0, 0.36 + 1.20, 0)))
	P.wheel(k, 1.15, {"d": 0.20, "n": 8, "both": true, "glass": false, "hubr": 0.36, "rim": 0.16})
	k.pop()
	k.push(k.at(Vector3(0, 0.36 + 1.20 - 0.34, 0)))
	k.lathe("m.gilt", PackedVector2Array([V(0.24, 0.0), V(0.24, 0.05), V(0.24, 0.05), V(0.21, 0.07), V(0.20, 0.18), V(0.04, 0.34), V(0.20, 0.50), V(0.21, 0.61), V(0.24, 0.63), V(0.24, 0.63), V(0.24, 0.68), V(0.24, 0.68), V(0.0, 0.68)]), 24)
	k.pop()
	k.pop()
	P.tablet(k, m, Vector3(0, 2.42, float(g["z0"]) - ln * (yt - 2.42) - 0.05), 3.0, "Longsong", "What have you come to remember", PI)
	var c0: float = g["c0"]
	var c1: float = g["c1"]
	for q: Array in [[runs[0], c0], [runs[2], c1]]:
		_through(k, "w.arch", q[0], op, 0.55, q[1], yf)
	# the room inside it: once it could have been shut at both ends
	var hw: float = g["hw"]
	var ys: float = g["spring"]
	for e: float in [-1.0, 1.0]:
		var run := M.Flat.new(V(hw * e, c0), V(hw * e, c1), V(0, -189))
		var nop := {"s": 5.5, "w": 3.6, "h": 5.5, "y": Y, "rise": 3.8, "nosill": true}
		M.wall(k, "m.lime", run, 1.8, Y, ys, [nop], {"solid": false, "revkey": "o.red"})
		M.pane(k, "o.red", run, nop, 1.8)
		M.tympanum(k, "m.lime", V(0, c0 if e < 0.0 else c1), V(1, 0), V(0, -189), hw * 2.0, ys, g["vh"], Y, [{"s": hw, "w": g["w"], "h": g["h"], "y": Y, "rise": g["rise"]}], {"t": 0.3})
		k.sol_box(minf(hw * e, 14.4 * e), Y - 1, c0 - 0.1, maxf(hw * e, 14.4 * e), 2.0, c1 + 0.1)
		k.sol_box(minf(3.55 * e, 14.4 * e), Y - 1, -198.7, maxf(3.55 * e, 14.4 * e), 2.0, c0)
		k.sol_box(minf(3.55 * e, 14.4 * e), Y - 1, c1, maxf(3.55 * e, 14.4 * e), 2.0, -179.3)
		for zz: float in [c0 + 0.02, c1 - 0.02]:      # a dado, as high as a pack
			k.bx("o.red", minf(3.95 * e, hw * e), Y, zz - 0.02, maxf(3.95 * e, hw * e), Y + 1.25, zz + 0.02, 0.0, "b")
		k.sb("w.rim", minf(3.7 * e, 5.4 * e), Y, c1 - 0.55, maxf(3.7 * e, 5.4 * e), Y + 0.46, c1 - 0.02, 0.03, "b")
		# the leaves: back against the wall, where they have been for as long as anybody's grandmother can say
		k.push(k.at(Vector3((hw - 0.30) * e, Y, c0 + 0.12)))
		_leaf(k, e, 3.5, 8.3)
		k.pop()
		k.sol_box(minf((hw - 0.55) * e, hw * e), Y, c0, maxf((hw - 0.55) * e, hw * e), Y + 3.0, c0 + 3.7)
		# a plinth for a drum
		k.push(k.at(Vector3((hw + 0.62) * e, Y, -189.0)))
		k.lathe("m.gran", PackedVector2Array([V(1.42, 0.0), V(1.42, 0.10), V(1.42, 0.10), V(1.30, 0.16), V(1.26, 0.40), V(1.26, 0.40), V(1.10, 0.44), V(0.0, 0.44)]), 40)
		k.tube("m.brz", PackedVector3Array([Vector3(0, 0.4, 0), Vector3(0, 5.2, 0)]), 0.085, 10)
		k.pop()
		k.sol_cyl(Vector3((hw + 0.62) * e, Y, -189.0), 1.32, 4.6)
	for q: Array in [[c0, 1.0], [c1, -1.0]]:      # (round each arch, on the inside, a ring of stones: they were there before the lime)
		var r := M.Flat.new(V(-hw * float(q[1]), q[0]), V(hw * float(q[1]), q[0]), V(0, -189))
		M.band(k, "w.arch", r, {"s": hw, "w": g["w"], "h": g["h"], "y": Y, "rise": g["rise"]}, -0.02, 0.44, -0.05, 0.0, false, Y)
	M.vault(k, "o.saff", V(0, c0), V(0, c1), hw * 2.0, ys, g["vh"], {"n": 40})
	for zz: float in [-192.2, -189.0, -185.8]:      # ribs, timber
		_rib(k, zz, hw, ys, g["vh"])
	# and what one has at one's back
	P.tablet(k, m, Vector3(0, 2.42, float(g["z1"]) + ln * (yt - 2.42) + 0.05), 3.0, "What are you taking with you", "", 0.0)


## the passage between a leaning face and an upright one: one skin from the line of the one to the line of the other
static func _through(k: Kit, key: String, run: Variant, op: Dictionary, d: float, zp: float, y0: float) -> void:
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	for q: Array in M.line(op, float(op["s"]), 0.0, y0):
		var p: Vector3 = run.p((q[0] as Vector2).x, (q[0] as Vector2).y, d)
		a.append(p)
		b.append(Vector3(p.x, p.y, zp))
	var i := a.size() / 2
	var n := (a[i + 1] - a[i - 1]).cross(b[i] - a[i])
	k.sheet(key, [a, b], false, -1.0 if n.y > 0.0 else 1.0)


static func _rib(k: Kit, zz: float, hw: float, ys: float, h: float) -> void:
	var w := 0.17
	var d := 0.26
	var o := PackedVector3Array()
	var i0 := PackedVector3Array()
	var i1 := PackedVector3Array()
	var o1 := PackedVector3Array()
	for j in 29:
		var q := -1.0 + 2.0 * j / 28.0
		var p := V(q * hw, ys + h * (1.0 - q * q))
		var n := V(2.0 * h * q / hw, 1.0).normalized() * -d
		o.append(Vector3(p.x, p.y, zz - w))
		i0.append(Vector3(p.x + n.x, p.y + n.y, zz - w))
		i1.append(Vector3(p.x + n.x, p.y + n.y, zz + w))
		o1.append(Vector3(p.x, p.y, zz + w))
	for q: Array in [[o, i0], [i0, i1], [i1, o1]]:
		k.sheet("m.beam", [q[0], q[1]], false, -1.0)


## one of the two great leaves, folded back: planks as thick as a hand, straps, and the rings one would pull it by. e: which side. It lies along z from its hinge
static func _leaf(k: Kit, e: float, w: float, h: float) -> void:
	var n := 7
	var t := 0.11
	var top := func(zz: float) -> float: return h - 7.0 * pow((w - zz) / w, 2.0) * 0.98      # (its high side is the one that met the other)
	for j in n:
		var z0 := w * j / n + 0.008
		var z1 := w * (j + 1) / n - 0.008
		var b: Array = [Vector3(-t, 0.05, z0), Vector3(t, 0.05, z0), Vector3(t, 0.05, z1), Vector3(-t, 0.05, z1)]
		var c: Array = [Vector3(-t, top.call(z0), z0), Vector3(t, top.call(z0), z0), Vector3(t, top.call(z1), z1), Vector3(-t, top.call(z1), z1)]
		hexa(k, "m.plank", b, c, "")
	for y: float in [0.55, 2.2, 3.9]:
		if top.call(0.3) > y:
			k.bx("m.iron", -t - 0.022, y, 0.0, t + 0.022, y + 0.17, w - 0.06, 0.0, "")
		else:
			var z0 := w - w * sqrt((h - y) / 6.86) + 0.15
			k.bx("m.iron", -t - 0.022, y, z0, t + 0.022, y + 0.17, w - 0.06, 0.0, "")
	var x := -e * (t + 0.05)
	k.tube("m.brz", Kit.bend(PackedVector3Array([Vector3(x, 1.52, w - 0.42), Vector3(x, 1.20, w - 0.60), Vector3(x, 0.98, w - 0.42), Vector3(x, 1.20, w - 0.24), Vector3(x, 1.52, w - 0.42)]), 0.16, 5), 0.026, 8)
	k.lathe_z("m.brz", Vector3(0, 0, 0), 0.0, 0.0, 6)


## a long flag tied by its side to a mast (part): the mast at x 0, the cloth toward +x
static func banner(k: Kit, key: String, w: float, h: float) -> String:
	var nm := "fr_ban_%s_%d_%d" % [key, roundi(w * 100.0), roundi(h * 100.0)]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 220.0)
	var rows: Array = []
	for r in 15:
		var y := h - h * r / 14.0
		var row := PackedVector3Array()
		for c in 6:
			var u := c / 5.0
			row.append(Vector3(0.10 + u * w * (0.95 - 0.10 * sin(r * 0.9)), y - 0.10 * u * u, 0.16 * u * sin(r * 0.55 + u * 2.4) + 0.05 * u * sin(r * 1.7)))
		rows.append(row)
	P.cloth(q, key, rows)
	for r in 8:
		var y := h - h * r / 7.0
		q.tube("m.rope", PackedVector3Array([Vector3(-0.08, y, 0.0), Vector3(0.12, y - 0.01, 0.0)]), 0.008, 4)
	return nm


# ------------------------------------------------------------------ THE LONG WATER
## It lies level with the paving and is a hand deep over black stone. Nothing keeps one from stepping in it. (Everybody does it once.)
static func pool(z: Node3D, k: Kit) -> void:
	var w: float = A.POOL[0]
	var z0: float = A.POOL[1]
	var z1: float = A.POOL[2]
	var y: float = A.POOL[3]
	var c: float = A.CROSS
	var o := w + 0.55
	# the paving before the gate, down either side, across the middle, and across its far end
	for q: Array in [[-16.5, -199.0, 16.5, z0 - 0.55], [-16.5, z0 - 0.55, -o, z1 + 0.55], [o, z0 - 0.55, 16.5, z1 + 0.55], [-w, c - 1.05, w, c + 1.05]]:
		A._flags(k, q[0], q[1], q[2], q[3], Y)
	for e: float in [-1.0, 1.0]:
		k.flat("w.walk", F.box(minf(1.0 * e, 19.2 * e), z1 + 0.55, maxf(1.0 * e, 19.2 * e), A.BROAD[0]), Y)
		# the lawn's edge
		k.bx("w.block", minf(16.5 * e, 16.72 * e), Y - 0.2, -199.0, maxf(16.5 * e, 16.72 * e), Y + 0.06, A.BROAD[0], 0.015, "b")
	k.sol_box(-19.2, Y - 0.5, z1, 19.2, Y, A.BROAD[0])
	# what goes round it: long stones, no two of a length
	var rim := func(from: Vector2, to: Vector2, out: Vector2) -> void:
		var L := from.distance_to(to)
		var e := (to - from) / L
		var s := 0.0
		var j := 0
		while s < L - 0.01:
			var l := 1.7 + 1.5 * F.rnd(j, int(absf(from.x * 7.0 + from.y)))
			if L - s - l < 1.2:
				l = L - s
			var a := from + e * (s + 0.004)
			var b := from + e * (s + l - 0.004) + out * 0.55
			k.bx("w.rim", minf(a.x, b.x), Y - 0.34, minf(a.y, b.y), maxf(a.x, b.x), Y + 0.004, maxf(a.y, b.y), 0.016, "b")
			s += l
			j += 1
	for q: Array in [[z0, c - 1.6], [c + 1.6, z1]]:
		for e: float in [-1.0, 1.0]:
			rim.call(V(w * e, q[0]), V(w * e, q[1]), V(e, 0))
		rim.call(V(-o, q[0]), V(o, q[0]), V(0, -1))
		rim.call(V(-o, q[1]), V(o, q[1]), V(0, 1))
		k.flat("w.pool", F.box(-w, q[0], w, q[1]), y)
	k.sol_box(-o, Y - 0.6, z0 - 0.5, o, Y - 0.10, z1 + 0.5)
	for q: Array in [[-o, z0 - 0.55, o, z0], [-o, z1, o, z1 + 0.55], [-o, z0, -w, z1], [w, z0, o, z1], [-w, c - 1.6, w, c + 1.6]]:
		k.sol_box(q[0], Y - 0.4, q[1], q[2], Y, q[3])
	# where the water goes in: a basin under the last of the steps, and a stone over it for whoever crosses there
	k.flat("w.pool", F.box(-1.0, -51.25, 1.0, A.BROAD[0] + 0.12), y)
	for e: float in [-1.0, 1.0]:
		k.quad("w.rim", Vector3(e, Y, -51.25), Vector3(e, Y, A.BROAD[0] + 0.1), Vector3(e, Y - 0.2, A.BROAD[0] + 0.1), Vector3(e, Y - 0.2, -51.25), Vector3(-e, 0, 0))
	for j in 3:
		k.bx("w.rim", -1.0 + 0.004, Y - 0.3, lerpf(z1 + 0.55, -51.25, j / 3.0) + 0.004, 1.0 - 0.004, Y + 0.004, lerpf(z1 + 0.55, -51.25, (j + 1) / 3.0) - 0.004, 0.014, "bew")
	# (its rings: whoever steps in it, and whatever falls in it)
	var st := {"t": 0.0, "n": 0, "last": Vector3.INF, "drops": PackedVector4Array()}
	(st["drops"] as PackedVector4Array).resize(8)
	var d := PackedVector4Array()
	d.resize(8)
	st["drops"] = d
	var m: RefCounted = z.get("mats")
	var mat: ShaderMaterial = m.call("mat", "w.pool")
	var host: Node = z.get("host")
	z.set_meta("ring", func(p: Vector2, hard: float) -> void:
		var q: PackedVector4Array = st["drops"]
		q[int(st["n"]) % 8] = Vector4(p.x, p.y, st["t"], hard)
		st["n"] = int(st["n"]) + 1
		st["drops"] = q
		mat.set_shader_parameter("drops", q))
	z.call("tick", func(dt: float) -> void:
		st["t"] = fmod(float(st["t"]) + dt, 100000.0)
		mat.set_shader_parameter("now", st["t"])
		var b: Node3D = host.get("walker")
		if b == null or not bool(host.get("walk_mode")):
			return
		var p := b.global_position
		if absf(p.x) > w or p.z < z0 or p.z > z1 or p.y > Y - 0.05 or p.y < Y - 1.0:
			st["last"] = Vector3.INF
			return
		var l: Vector3 = st["last"]
		if l == Vector3.INF or l.distance_to(p) > 0.62:
			st["last"] = p
			var side := 0.10 if int(st["n"]) % 2 == 0 else -0.10
			(z.get_meta("ring") as Callable).call(V(p.x + side, p.z), 0.16)
			host.call("sound", "splash", p, 0.35))


## the lawns to either side, and the wall that keeps the ward off them
static func lawns(z: Node3D, k: Kit) -> void:
	for e: float in [-1.0, 1.0]:
		ground(z, "Lawn%d" % int(e), minf(16.6 * e, 41.0 * e), -176.2, maxf(16.6 * e, 41.0 * e), -50.0, 2.0, func(x: float, zz: float) -> float:
			return Y - 0.02 + (0.10 + swell(x, zz)) * smoothstep(16.6, 18.6, absf(x)))
		k.sol_box(minf(16.5 * e, 41.0 * e), Y - 0.6, -176.2, maxf(16.5 * e, 41.0 * e), Y + 0.02, -50.0)
		# beside the gate
		var a := PackedVector2Array([V(13.4 * e, -176.4), V(40.9 * e, -176.4)])
		low(k, a, -e, Y - 0.4, 3.9, {"t": 0.7, "ch": 0.22, "band": 0.55})
		# along the ward: its three terraces lie higher and higher behind it
		var gate_at := -112.0
		for q: Array in [[-176.4, -128.0, 3.5], [-128.0, gate_at - 2.0, 4.7], [gate_at + 2.0, -66.0, 4.7], [-66.0, -30.0, 8.6]]:
			low(k, PackedVector2Array([V(40.3 * e, q[0]), V(40.3 * e, q[1])]), -e, Y - 0.4, q[2], {"t": 0.8, "ch": 0.22, "band": 0.55})
		ward_gate(k, Vector3(40.3 * e, Y, gate_at), e)


## a door into the ward: a small gate of the same family as the great one
static func ward_gate(k: Kit, p: Vector3, e: float) -> void:
	var op := {"s": 2.35, "w": 2.3, "h": 3.3, "y": -0.4, "rise": 2.3, "nosill": true, "trim": ["o.black", 0.30, 0.03]}
	var poly := F.box(minf(p.x - 0.35 * e, p.x + 1.9 * e), p.z - 2.0, maxf(p.x - 0.35 * e, p.x + 1.9 * e), p.z + 2.0)
	var L := 4.0 + 2.0 * 0.07 * 5.7
	op["s"] = L * 0.5
	F.block(k, poly, p.y - 0.4, p.y + 5.3, {"t": 1.12, "band": 0.62, "ops": {1 if e > 0.0 else 3: [op.merged({"y": p.y - 0.4}, true)]}, "rev": "m.grand"})
	# its leaves, shut
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 * e), Vector3(p.x + 0.42 * e, p.y, p.z)))
	var n := 8
	for j in n:
		var x0 := -1.15 + 2.3 * j / n + 0.006
		var x1 := -1.15 + 2.3 * (j + 1) / n - 0.006
		var t := func(x: float) -> float: return 0.55 + 2.3 * (1.0 - pow(x / 1.15, 2.0))
		hexa(k, "m.lacr", [Vector3(x0, 0.02, -0.05), Vector3(x1, 0.02, -0.05), Vector3(x1, 0.02, 0.05), Vector3(x0, 0.02, 0.05)], [Vector3(x0, t.call(x0), -0.05), Vector3(x1, t.call(x1), -0.05), Vector3(x1, t.call(x1), 0.05), Vector3(x0, t.call(x0), 0.05)], "b")
	for y: float in [0.5, 1.5]:
		k.bx("m.iron", -1.12, y, 0.05, 1.12, y + 0.10, 0.065, 0.0, "n")
	for s: float in [-1.0, 1.0]:
		k.tube("m.brz", Kit.bend(PackedVector3Array([Vector3(0.22 * s, 1.30, 0.085), Vector3(0.12 * s, 1.17, 0.085), Vector3(0.22 * s, 1.04, 0.085), Vector3(0.32 * s, 1.17, 0.085), Vector3(0.22 * s, 1.30, 0.085)]), 0.07, 4), 0.012, 6)
	k.pop()
	k.sol_box(minf(p.x - 0.7 * e, p.x + 1.9 * e), p.y - 0.4, p.z - 2.4, maxf(p.x - 0.7 * e, p.x + 1.9 * e), p.y + 0.0, p.z + 2.4)
	k.sol_box(minf(p.x + 0.38 * e, p.x + 1.9 * e), p.y - 0.4, p.z - 2.4, maxf(p.x + 0.38 * e, p.x + 1.9 * e), p.y + 4.0, p.z + 2.4)
	for s: float in [-1.0, 1.0]:
		k.sol_box(minf(p.x - 0.76 * e, p.x + 1.9 * e), p.y - 0.4, minf(p.z + 0.86 * s, p.z + 2.4 * s), maxf(p.x - 0.76 * e, p.x + 1.9 * e), p.y + 4.0, maxf(p.z + 0.86 * s, p.z + 2.4 * s))


# ------------------------------------------------------------------ THE BROAD STEPS
## one step between two places across the way (part): its front at z 0, its foot at y 0; hollowed where people go
static func _long_step(k: Kit, nm: String, x0: float, x1: float, t: float) -> String:
	if k.has_part(nm):
		return nm
	var q := k.part(nm)
	var m := 30
	var R := A.FALL_K
	var rows: Array = []
	for j in m + 1:
		var x := lerpf(x0, x1, float(j) / m)
		var w := 0.020 * exp(-pow((absf(x) - 8.0) / 1.5, 2.0)) + 0.008 * exp(-pow((absf(x) - 3.6) / 1.2, 2.0))
		rows.append([Vector3(x, 0.0, 0.0), Vector3(x, R - 0.055, 0.0), Vector3(x, R - 0.050 - w * 0.6, -0.03), Vector3(x, R - 0.014 - w * 1.2, -0.03), Vector3(x, R - w, 0.012), Vector3(x, R - w, t * 0.6), Vector3(x, R - w * 0.2, t + 0.012)])
	for j in m:
		var acc := 0.0
		for i in 6:
			var a: Vector3 = rows[j][i]
			var b: Vector3 = rows[j + 1][i]
			var c: Vector3 = rows[j + 1][i + 1]
			var e: Vector3 = rows[j][i + 1]
			var n := (b - a).cross(e - a).normalized()
			if n.dot(Vector3(0, 1, -1)) < 0.0:
				n = -n
			var l := a.distance_to(e)
			M.q4(q, "w.step", [a, b, c, e], [n, n, n, n], [V(a.x, acc), V(b.x, acc), V(c.x, acc + l), V(e.x, acc + l)])
			acc += l
	return nm


## [z, y] of the line through the middle of every step, and where it lies level
static func broad_line() -> PackedVector2Array:
	var B := A.BROAD
	var out := PackedVector2Array([V(B[0], Y + A.FALL_K * 0.5)])
	var zz: float = B[0]
	var y := Y
	for f in 3:
		if f > 0:
			out.append(V(zz - float(B[3]) * 0.5, y))
			zz += float(B[4])
			out.append(V(zz - float(B[3]) * 0.5, y))
		zz += float(B[3]) * int(B[2])
		y += A.FALL_K * int(B[2])
	out.append(V(zz - float(B[3]) * 0.5, y))
	out.append(V(B[1], y))
	return out


static func broad(z: Node3D, k: Kit) -> void:
	var B := A.BROAD
	var R: float = A.FALL_K
	var t: float = B[3]
	var w: float = B[5]
	var zz: float = B[0]
	var y := Y
	var parts := [_long_step(k, "fr_stepw", -w, -1.34, t), _long_step(k, "fr_stepe", 1.34, w, t)]
	var fall: Array = []      # the water's own way down: (y, z)
	for f in 3:
		for j in int(B[2]):
			for nm: String in parts:
				k.put(nm, k.at(Vector3(0, y + R * j, zz + t * j)))
			fall.append_array([V(y + R * j - 0.02, zz + t * j + 0.10), V(y + R * (j + 1) - 0.11, zz + t * j + 0.10), V(y + R * (j + 1) - 0.09, zz + t * j + 0.16)])
		for e: float in [-1.0, 1.0]:
			var x0 := minf(1.0 * e, w * e)
			var x1 := maxf(1.0 * e, w * e)
			k.sol_hull(PackedVector3Array([Vector3(x0, y, zz - t * 0.5), Vector3(x1, y, zz - t * 0.5), Vector3(x0, y + R * 16, zz + t * 15.5), Vector3(x1, y + R * 16, zz + t * 15.5), Vector3(x0, y - 0.6, zz - t * 0.5), Vector3(x1, y - 0.6, zz - t * 0.5), Vector3(x0, y + R * 16 - 0.6, zz + t * 15.5), Vector3(x1, y + R * 16 - 0.6, zz + t * 15.5)]))
		zz += t * int(B[2])
		y += R * int(B[2])
		var far := float(B[4]) if f < 2 else 0.0
		for e: float in [-1.0, 1.0]:
			if far > 0.0:
				k.flat("w.walk", F.box(minf(1.34 * e, w * e), zz, maxf(1.34 * e, w * e), zz + far), y)
			k.sol_box(minf(1.0 * e, w * e), y - 0.6, zz - t * 0.5, maxf(1.0 * e, w * e), y, zz + far)
		zz += far
	# (whoever steps into the water at the foot may go up in it, and stands at the top before a stone)
	var under := broad_line()
	for j in under.size() - 1:
		var a := under[j]
		var b := under[j + 1]
		if a.distance_to(b) > 0.02:
			k.sol_hull(PackedVector3Array([Vector3(-1.0, a.y - 0.12, a.x), Vector3(1.0, a.y - 0.12, a.x), Vector3(-1.0, b.y - 0.12, b.x), Vector3(1.0, b.y - 0.12, b.x), Vector3(-1.0, a.y - 0.7, a.x), Vector3(1.0, a.y - 0.7, a.x), Vector3(-1.0, b.y - 0.7, b.x), Vector3(1.0, b.y - 0.7, b.x)]))
	# the water down the middle, and what keeps it there
	var half := 1.0
	fall.append(V(-0.09, B[1] + 0.02))
	var acc := 0.0
	for j in fall.size() - 1:
		var a: Vector2 = fall[j]
		var b: Vector2 = fall[j + 1]
		var l := a.distance_to(b)
		var n := Vector3(0, b.y - a.y, -(b.x - a.x)).normalized()
		if n.y < 0.0:
			n = -n
		M.q4(k, "w.fall", [Vector3(-half, a.x, a.y), Vector3(half, a.x, a.y), Vector3(half, b.x, b.y), Vector3(-half, b.x, b.y)], [n, n, n, n], [V(0, -acc), V(half * 2.0, -acc), V(half * 2.0, -acc - l), V(0, -acc - l)])
		acc += l
	var line := broad_line()
	for e: float in [-1.0, 1.0]:
		for j in line.size() - 1:
			var a := line[j]
			var b := line[j + 1]
			if a.distance_to(b) < 0.02:
				continue
			var x0 := half * e
			var x1 := (half + 0.34) * e
			hexa(k, "m.grand", [Vector3(x0, a.y - 0.4, a.x), Vector3(x1, a.y - 0.4, a.x), Vector3(x1, b.y - 0.4, b.x), Vector3(x0, b.y - 0.4, b.x)], [Vector3(x0, a.y + 0.20, a.x), Vector3(x1, a.y + 0.20, a.x), Vector3(x1, b.y + 0.20, b.x), Vector3(x0, b.y + 0.20, b.x)], "b13" if j > 0 and j < line.size() - 2 else "b")
			k.sol_hull(PackedVector3Array([Vector3(x0, a.y - 0.4, a.x), Vector3(x1, a.y - 0.4, a.x), Vector3(x0, b.y - 0.4, b.x), Vector3(x1, b.y - 0.4, b.x), Vector3(x0, a.y + 1.1, a.x), Vector3(x1, a.y + 1.1, a.x), Vector3(x0, b.y + 1.1, b.x), Vector3(x1, b.y + 1.1, b.x)]))
		# the walls at either side
		var pts := PackedVector2Array()
		var ys: Array = []
		for p in line:
			pts.append(V(w * e, p.x))
			ys.append(p.y)
		low(k, pts, -e, -0.35, 1.35, {"t": 1.2, "ch": 0.17, "ys": ys})
		for q: Array in [[B[0] - 0.55, Y], [B[1] + 0.55, 0.0]]:
			k.push(k.at(Vector3((w + 0.6) * e, float(q[1]), float(q[0]))))
			k.taper("o.lime", F.box(-0.95, -0.95, 0.95, 0.95), -0.3, F.box(-0.82, -0.82, 0.82, 0.82), 1.42, {"top": false})
			k.taper("m.grand", F.box(-0.93, -0.93, 0.93, 0.93), 1.42, F.box(-0.93, -0.93, 0.93, 0.93), 1.56, {"bot": true})
			_great_lantern(k)
			k.pop()
			k.sol_box((w + 0.6) * e - 0.9, float(q[1]) - 0.3, float(q[0]) - 0.9, (w + 0.6) * e + 0.9, float(q[1]) + 2.0, float(q[0]) + 0.9)
	# its beds: three steps of earth behind granite
	for e: float in [-1.0, 1.0]:
		for j in 3:
			var z0 := -50.0 + 6.67 * j
			var z1 := z0 + 6.67 if j < 2 else -30.0
			var up := Y + 2.5 * (j + 1)
			var x0 := minf((w + 1.2) * e, 40.5 * e)
			var x1 := maxf((w + 1.2) * e, 40.5 * e)
			low(k, PackedVector2Array([V(x0, z0), V(x1, z0)]), 1.0, up - 2.9, 3.15, {"t": 0.7, "ch": 0.18, "key": "w.block", "solid": j == 0, "up": 3.6})
			ground(z, "Bed%d_%d" % [int(e), j], x0, z0 + 0.6, x1, z1 + 0.1, 1.6, func(x: float, q: float) -> float: return up - 0.10 + 0.5 * swell(x, q), func(x: float, q: float) -> Array: return [0.25 + 0.5 * Land.noise("lawn", 95, 11.0, 2).get_noise_2d(q * 3.0, x * 3.0), 1.0, 0.0])
		low(k, PackedVector2Array([V(minf((w + 1.2) * e, 40.5 * e), -30.35), V(maxf((w + 1.2) * e, 40.5 * e), -30.35)]), 1.0, -0.5, 0.95, {"t": 0.35, "ch": 0.12, "key": "w.block", "up": 1.6})


## a lantern as high as a child, at the ends of the broad steps
static func _great_lantern(k: Kit) -> void:
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(1.9, 1.75, 1.9)), Vector3(0, 1.56, 0)))
	A.lantern_stone(k)
	k.pop()


# ------------------------------------------------------------------ THE FORECOURT
## where the water goes over it: from a to b, w wide; whoever walks there steps over it, or in it
static func rill(k: Kit, a: Vector2, b: Vector2, w: float, y := 0.0) -> void:
	var e := (b - a).normalized()
	var m := V(-e.y, e.x)
	var L := a.distance_to(b)
	var at := func(s: float, x: float, h: float) -> Vector3: return Vector3(a.x + e.x * s + m.x * x, y + h, a.y + e.y * s + m.y * x)
	var h := w * 0.5
	for s: float in [-1.0, 1.0]:
		k.quad("m.grand", at.call(0.0, s * h, 0.0), at.call(L, s * h, 0.0), at.call(L, s * (h - 0.09), 0.0), at.call(0.0, s * (h - 0.09), 0.0), Vector3.UP)
		k.quad("m.grand", at.call(0.0, s * (h - 0.09), 0.0), at.call(L, s * (h - 0.09), 0.0), at.call(L, s * (h - 0.10), -0.10), at.call(0.0, s * (h - 0.10), -0.10), Vector3(-m.x * s, 0, -m.y * s))
	M.q4(k, "w.run", [at.call(0.0, -h + 0.08, -0.045), at.call(0.0, h - 0.08, -0.045), at.call(L, h - 0.08, -0.045), at.call(L, -h + 0.08, -0.045)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(0, 0), V(w - 0.16, 0), V(w - 0.16, L), V(0, L)])


## a floor of fields between lines, less those that `out` names ([x0, z0, x1, z1])
static func paved(k: Kit, xs: Array, zs: Array, y: float, out: Array, key := "w.walk") -> void:
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			var cx := (float(xs[i]) + float(xs[i + 1])) * 0.5
			var cz := (float(zs[j]) + float(zs[j + 1])) * 0.5
			if not out.any(func(q: Array) -> bool: return cx > float(q[0]) and cx < float(q[2]) and cz > float(q[1]) and cz < float(q[3])):
				k.flat(key, F.box(xs[i], zs[j], xs[i + 1], zs[j + 1]), y)


static func foot(z: Node3D, k: Kit) -> void:
	var w := 0.44
	var h := w * 0.5
	var zc := -22.4
	var xr := 5.6
	var out := [[-xr - h, zc - h, xr + h, zc + h], [-h, -30.0, h, zc], [-xr - h, zc, -xr + h, -14.7], [xr - h, zc, xr + h, -15.8], [-1.0, -30.0, 1.0, -28.9]]
	paved(k, [-84.0, -60.0, -40.0, -xr - h, -xr + h, -1.0, -h, h, 1.0, xr - h, xr + h, 41.0, 60.0, 84.0], [-30.0, -28.9, zc - h, zc + h, -15.8, -14.7, -14.0], 0.0, out)
	k.sol_box(-84.0, -0.6, -30.0, 84.0, 0.0, -14.0)
	k.sol_box(-62.0, -0.6, -14.2, 62.0, 0.0, -3.0)
	rill(k, V(xr, -15.8), V(xr, zc - h + 0.09), w)
	rill(k, V(-xr, -14.7), V(-xr, zc - h + 0.09), w)
	rill(k, V(xr - h + 0.09, zc), V(h - 0.09, zc), w)
	rill(k, V(-xr + h - 0.09, zc), V(-h + 0.09, zc), w)
	rill(k, V(0, zc + h - 0.09), V(0, -28.9), w)
	for q: Array in [[-xr - h, zc - h, -xr + h, zc + h], [xr - h, zc - h, xr + h, zc + h], [-h, zc - h, h, zc + h]]:
		k.flat("w.still", F.box(q[0], q[1], q[2], q[3]), -0.046)
	# the last basin, before it goes over the edge
	for e: float in [-1.0, 1.0]:
		k.quad("m.grand", Vector3(1.0 * e, 0, -28.9), Vector3(1.0 * e, 0, -30.0), Vector3(1.0 * e, -0.3, -30.0), Vector3(1.0 * e, -0.3, -28.9), Vector3(-e, 0, 0))
		k.quad("m.grand", Vector3(1.0 * e, 0, -28.9), Vector3(h * e, 0, -28.9), Vector3(h * e, -0.3, -28.9), Vector3(1.0 * e, -0.3, -28.9), Vector3(0, 0, -1))
	k.flat("w.still", F.box(-1.0, -29.98, 1.0, -28.9), -0.088)
	k.sol_box(-1.34, -0.2, -30.1, 1.34, 1.1, -29.9)
	k.bx("m.grand", -1.34, -0.05, -30.02, -1.0, 0.20, -28.7, 0.02, "b")
	k.bx("m.grand", 1.0, -0.05, -30.02, 1.34, 0.20, -28.7, 0.02, "b")
	k.sol_box(-1.34, -0.2, -30.0, -1.0, 0.20, -28.7)
	k.sol_box(1.0, -0.2, -30.0, 1.34, 0.20, -28.7)
	for e: float in [-1.0, 1.0]:
		kiln(k, Vector3(22.0 * e, 0, -20.0), e)
		# masts with flags as long as they are
		var x := 30.0 * e
		k.taper("m.grand", F.box(x - 0.8, -26.8, x + 0.8, -25.2), 0.0, F.box(x - 0.55, -26.55, x + 0.55, -25.45), 0.55)
		k.sol_box(x - 0.7, 0, -26.7, x + 0.7, 2.0, -25.3)
		k.tube("m.timb", PackedVector3Array([Vector3(x, 0.4, -26.0), Vector3(x, 9.0, -26.0), Vector3(x, 17.0, -26.0)]), PackedFloat32Array([0.15, 0.12, 0.075]), 12)
		k.lathe_at("m.gilt", V(x, -26.0), PackedVector2Array([V(0.0, 16.95), V(0.20, 17.02), V(0.26, 17.24), V(0.12, 17.50), V(0.04, 17.65), V(0.0, 17.9)]), 14)
		k.put(banner(k, "h.saff", 1.15, 12.6), k.at(Vector3(x, 3.9, -26.0), 0.55 if e > 0.0 else PI - 0.55))
		# a bed along the foot of the rock
		var ends := 41.4 if e > 0.0 else 39.95
		low(k, PackedVector2Array([V(minf(ends * e, 60.0 * e), -14.0), V(maxf(ends * e, 60.0 * e), -14.0)]), 1.0, -0.2, 0.66, {"t": 0.4, "ch": 0.12, "key": "w.block", "up": 1.6})
		# (and along the yard, which is lower than it)
		k.bx("w.block", minf(60.14 * e, 60.62 * e), -0.2, -13.9, maxf(60.14 * e, 60.62 * e), 1.02, 0.7, 0.01, "btn")
		k.bx("m.grand", minf(60.06 * e, 60.70 * e), 1.02, -14.02, maxf(60.06 * e, 60.70 * e), 1.18, 0.7, 0.025, "")
		k.bx("w.block", minf(60.06 * e, 60.70 * e), -0.2, -14.02, maxf(60.06 * e, 60.70 * e), 1.02, -13.5, 0.02, "bt")
		k.sol_box(minf(60.06 * e, 60.70 * e), -0.2, -14.02, maxf(60.06 * e, 60.70 * e), 1.7, 0.7)
		ground(z, "Foot%d" % int(e), minf(41.0 * e, 60.5 * e), -13.8, maxf(41.0 * e, 60.5 * e), 1.1, 1.6, func(xx: float, q: float) -> float: return 0.26 + 0.05 * (q + 13.8) + 0.6 * swell(xx, q), func(_x: float, _q: float) -> Array: return [0.35, 0.9, 0.0])
		yard(k, e)
	# to get on a horse by, or off it
	for j in 3:
		k.sb("w.rim", 8.2 + 0.36 * j, 0.0, -25.0, 9.9, 0.24 * (j + 1), -23.9, 0.03, "b")
	# where one sits and looks into the still water
	for q: Array in [[-36.0, -31.0], [-26.5, -21.5], [-17.0, -12.0]]:
		k.sb("w.rim", q[0], 0.0, -17.2, q[1], 0.44, -16.7, 0.03, "b")


## an oven for juniper: whoever comes up puts a twig on it, and it has not been out since
static func kiln(k: Kit, p: Vector3, e: float) -> void:
	k.push(k.at(p, PI))
	k.lathe("m.gran", PackedVector2Array([V(1.75, 0.0), V(1.75, 0.34), V(1.75, 0.34), V(1.52, 0.40), V(1.30, 0.40)]), 40)
	k.lathe("o.limed", PackedVector2Array([V(1.42, 0.38), V(1.46, 0.80), V(1.38, 1.45), V(1.12, 2.15), V(0.74, 2.70), V(0.44, 3.05), V(0.36, 3.45), V(0.36, 4.10), V(0.36, 4.10), V(0.46, 4.16), V(0.46, 4.30), V(0.40, 4.36), V(0.40, 4.36), V(0.24, 4.36), V(0.24, 4.36), V(0.22, 3.7)]), 48)
	k.lathe("o.black", PackedVector2Array([V(0.23, 3.72), V(0.0, 3.70)]), 24)
	# its mouth
	var f := PackedVector3Array()
	var g := PackedVector3Array()
	for j in 17:
		var u := -1.0 + j / 8.0
		f.append(Vector3(u * 0.36, 0.90 + 0.64 * (1.0 - u * u), 1.84))
		g.append(Vector3(u * 0.50, 0.86 + 0.80 * (1.0 - u * u), 1.84))
	k.sheet("m.grand", [f, g], false, 1.0, true)
	var bk := PackedVector3Array()
	for q in g:
		bk.append(Vector3(q.x, q.y, 1.10))
	k.sheet("m.grand", [g, bk], false, 1.0, true)
	k.sheet("o.black", [_z(f, 1.50), f], false, 1.0, true)
	k.face("o.black", _z(f, 1.50), Vector3.BACK)
	k.bx("m.grand", -0.62, 0.74, 1.10, 0.62, 0.90, 1.96, 0.02, "")
	for j in 9:
		k.ball("g.valve", Vector3(0.25 * sin(j * 2.4), 0.925 + 0.015 * (j % 3), 1.60 + 0.045 * (j % 4)), 0.045, 7, 0.7)
	k.pop()
	k.sol_cyl(p, 1.62, 3.0)
	k.sol_box(p.x - 0.62, 0.0, p.z - 1.96, p.x + 0.62, 1.66, p.z - 1.2)
	# a heap of twigs beside it
	if e < 0.0:      # (the other one is a basket one may look into: ls_z_front.gd)
		k.put(P.basket(k, 0.42, 0.52), k.at(p + Vector3(2.35 * e, 0, -0.9)))
		k.sol_cyl(p + Vector3(2.35 * e, 0, -0.9), 0.42, 0.5)


static func _z(p: PackedVector3Array, zz: float) -> PackedVector3Array:
	var o := PackedVector3Array()
	for q in p:
		o.append(Vector3(q.x, q.y, zz))
	return o


# ------------------------------------------------------------------ THE YARDS: what the valley sends goes in on the left hand, what the house makes comes out on the right
static func yard(k: Kit, e: float) -> void:
	A._flags(k, minf(60.0 * e, 84.0 * e), -14.0, maxf(60.0 * e, 84.0 * e), 6.2, 0.0)
	# its outer wall
	low(k, PackedVector2Array([V(84.0 * e, -30.0), V(84.0 * e, 7.0)]), -e, -0.3, 3.3, {"t": 0.6, "ch": 0.2})
	# the house of goods: it stands before the rock and goes into it
	var L := 24.5 + 2.0 * 0.07 * 14.7
	var s := (absf(71.0 - (61.5 + 86.0) * 0.5))
	var mid := L * 0.5 + (s if e > 0.0 else -s)      # (its run goes from east to west, so in the east yard the door is past the middle, in the west one before it)
	var op := {"s": mid, "w": 3.6, "h": 4.4, "y": -0.2, "rise": 2.0, "nosill": true, "trim": ["o.black", 0.42, 0.03]}
	var x0 := minf(61.5 * e, 86.0 * e)
	var x1 := maxf(61.5 * e, 86.0 * e)
	var runs := F.block(k, F.box(x0, 7.0, x1, 14.4), -0.2, 14.5, {"t": 0.6, "ops": {0: [op]}, "rev": "m.grand", "skip": [2],
		"rows": [[0, 5.9, "m", 4.0, 0.5, 1.6, 1.6], [0, 9.6, "m", 4.0, 0.7, 1.6, 1.6], [1 if e < 0.0 else 3, 6.0, "s", 3.2, 0.4]]})
	_through(k, "w.arch", runs[0], op, 0.6, 9.0, -0.2)
	A._flags(k, 71.0 * e - 1.8, 5.8, 71.0 * e + 1.8, 9.0, 0.0)
	k.sol_box(minf(61.0 * e, (71.0 - 1.8) * e), -0.2, 6.0, maxf(61.0 * e, (71.0 - 1.8) * e), 5.0, 9.0)
	k.sol_box(minf((71.0 + 1.8) * e, 87.0 * e), -0.2, 6.0, maxf((71.0 + 1.8) * e, 87.0 * e), 5.0, 9.0)
	k.sol_box(71.0 * e - 1.9, 4.2, 5.8, 71.0 * e + 1.9, 6.0, 9.0)
	# over it a beam to haul by
	k.bx("m.beam", 71.0 * e - 0.14, 12.2, 3.9, 71.0 * e + 0.14, 12.55, 7.4, 0.02, "s")
	k.tube("m.rope", PackedVector3Array([Vector3(71.0 * e, 12.2, 4.3), Vector3(71.0 * e, 6.1, 4.3)]), 0.022, 6)
	k.lathe_z("m.brz", Vector3(71.0 * e, 12.02, 4.24), 0.20, 0.12, 18, true)
	k.bx("m.iron", 71.0 * e - 0.05, 5.75, 4.26, 71.0 * e + 0.05, 6.1, 4.34)


# ------------------------------------------------------------------ THE DRILL GROUND
const WAYS := [-83.7, -68.0, -52.3]      # the ways up through the seats, and half their width
const WAYW := 0.62

static func drill(z: Node3D, k: Kit) -> void:
	var c := V(-68.0, -45.0)
	k.flat("w.walk", F.box(-92.0, -62.0, -44.0, -30.0), 0.0)
	k.sol_box(-92.0, -0.6, -62.0, -44.0, 0.0, -30.0)
	# a ring let into it: who is in it is in it
	for q: Array in [[4.45, 4.75, "m.hone", 0.006], [0.0, 0.42, "m.hone", 0.006], [2.10, 2.16, "m.grand", 0.006]]:
		var o := PackedVector3Array()
		var i := PackedVector3Array()
		for j in 73:
			var a := TAU * j / 72.0
			o.append(Vector3(c.x + sin(a) * float(q[1]), q[3], c.y - cos(a) * float(q[1])))
			i.append(Vector3(c.x + sin(a) * float(q[0]), q[3], c.y - cos(a) * float(q[0])))
		k.strip(q[2], i, o)
	# three steps to sit on, with one's back to the valley and one's face to the house
	for j in 3:
		k.sb("m.grand", -88.0, 0.0, -61.6, -48.0, 0.46 * (j + 1), -58.6 - 0.95 * j + 0.0, 0.02, "b")
		for x: float in WAYS:      # (three ways up through them: two half steps before each)
			var f := -58.6 - 0.95 * j
			for i in 2:
				k.bx("m.grand", x - WAYW, 0.46 * j - 0.02, f - 0.02, x + WAYW, 0.46 * j + 0.1533 * (i + 1), f + 0.32 * (2 - i), 0.012, "bn")
	for x0: float in [-88.34, -48.0]:      # (at either end a cheek that goes up with them: nobody sits down beside the last seat)
		for j in 3:
			var b := -59.55 - 0.95 * j if j < 2 else -61.6
			k.sb("m.gran", x0, 0.0, b, x0 + 0.34, 0.46 * (j + 1) + 0.40, -58.6 - 0.95 * j, 0.012, "b" + ("" if j == 2 else "n"))
			k.bx("m.hone", x0 - 0.03, 0.46 * (j + 1) + 0.40, b - (0.03 if j == 2 else 0.0), x0 + 0.37, 0.46 * (j + 1) + 0.46, -58.57 - 0.95 * j, 0.015, "b")
	for x: float in WAYS:
		k.sol_hull(PackedVector3Array([Vector3(x - WAYW, -0.1, -57.72), Vector3(x + WAYW, -0.1, -57.72), Vector3(x - WAYW, 0.0, -57.72), Vector3(x + WAYW, 0.0, -57.72),
			Vector3(x - WAYW, 1.38, -60.62), Vector3(x + WAYW, 1.38, -60.62), Vector3(x - WAYW, -0.1, -60.62), Vector3(x + WAYW, -0.1, -60.62)]))
	low(k, PackedVector2Array([V(-91.6, -30.0), V(-91.6, -61.6), V(-44.4, -61.6), V(-44.4, -30.0)]), -1.0, -0.3, 1.9, {"t": 0.5, "ch": 0.18})
	# four posts to be struck; somebody has been striking one of them at one height
	for j in 4:
		var x := -88.6 + 0.0
		var zz := -52.0 + 5.0 * j
		if j < 3:
			k.tube("m.timb", PackedVector3Array([Vector3(x, 0, zz), Vector3(x, 1.85, zz)]), 0.12, 12, true)
		else:
			k.tube("m.timb", PackedVector3Array([Vector3(x, 0, zz), Vector3(x, 1.07, zz)]), 0.12, 12, true)
			k.tube("m.timb", PackedVector3Array([Vector3(x, 1.29, zz), Vector3(x, 1.85, zz)]), 0.12, 12, true)
		if j < 3:      # (the fourth: ls_wayside.gd)
			k.lathe_at("m.rope", V(x, zz), PackedVector2Array([V(0.125, 0.95), V(0.150, 0.98), V(0.150, 1.42), V(0.125, 1.45)]), 14)
		k.sol_cyl(Vector3(x, 0, zz), 0.16, 1.8)
	# a rack of staves
	k.push(k.at(Vector3(-46.2, 0, -44.0), -PI * 0.5))
	for x: float in [-1.5, 1.5]:
		k.bx("m.timb", x - 0.06, 0.0, -0.06, x + 0.06, 1.35, 0.06, 0.01, "b")
	for y: float in [0.35, 1.20]:
		k.bx("m.timb", -1.6, y, -0.05, 1.6, y + 0.08, 0.05, 0.01, "")
	for j in 12:
		if j == 7:      # (one is out)
			continue
		k.tube("m.pale", PackedVector3Array([Vector3(-1.32 + 0.24 * j, 0.02, 0.16), Vector3(-1.32 + 0.24 * j, 1.86, 0.0)]), 0.017, 7, true)
	k.pop()
	k.sol_box(-46.5, 0, -45.7, -45.9, 1.4, -42.3)
	# a drum on a stand, a roof of cloth for those who are too old to stand in the sun and too good to leave
	k.push(k.at(Vector3(-79.5, 0, -57.4), PI))
	k.lathe_z("c.white", Vector3(0, 1.25, 0.32), 0.62, 0.004, 32, true)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 1.25, -0.32)))
	k.lathe("m.lacr", PackedVector2Array([V(0.62, 0.0), V(0.70, 0.12), V(0.73, 0.32), V(0.70, 0.52), V(0.62, 0.64)]), 32)
	k.pop()
	for x: float in [-0.72, 0.72]:
		k.bx("m.timb", x - 0.05, 0, -0.35, x + 0.05, 1.35, 0.35, 0.01, "b")
	k.pop()
	k.sol_box(-80.3, 0, -57.9, -78.7, 2.0, -56.9)
	for x: float in [-72.6, -63.4]:
		for zz: float in [-62.9, -58.2]:
			k.tube("m.timb", PackedVector3Array([Vector3(x, 0.0, zz), Vector3(x, 3.7, zz)]), 0.055, 8, true)
			k.sol_cyl(Vector3(x, 0, zz), 0.07, 3.6)
	var rows: Array = []
	for r in 7:
		var row := PackedVector3Array()
		var u := r / 6.0
		for q in 13:
			var v := q / 12.0
			row.append(Vector3(lerpf(-73.0, -63.0, v), 3.72 - 0.42 * sin(PI * v) * (0.4 + 0.6 * sin(PI * u)) + 0.35 * (1.0 - u), lerpf(-63.2, -57.9, u)))
		rows.append(row)
	P.cloth(k, "c.saff", rows)


# ------------------------------------------------------------------ WHAT GROWS THERE
const PEARS := [21.0, 30.0]      # how far from the middle; twelve to a row

static func plant(z: Node3D, k: Kit) -> void:
	for e: float in [-1.0, 1.0]:
		for r in 2:
			for j in 12:
				var x := (float(PEARS[r]) + 0.5 * (F.rnd(j, r + 3) - 0.5)) * e
				var zz := -160.5 + 8.9 * j + 0.6 * (F.rnd(j, r + 9) - 0.5)
				var y := Y + 0.06 + swell(x, zz)
				var s := 0.92 + 0.22 * F.rnd(j * 5 + r, 11 + int(e))
				var n := (j * 3 + r + (2 if e > 0.0 else 0)) % 4
				k.put(Flora.pear(k, n), Transform3D(Basis(Vector3.UP, TAU * F.rnd(j, 31 + r)).scaled(Vector3(s, s, s)), Vector3(x, y, zz)))
				k.put(Flora.petals(k, n), Transform3D(Basis(Vector3.UP, TAU * F.rnd(j, 41 + r)), Vector3(x + 0.4, y + 0.02, zz + 0.3)))
				k.sol_cyl(Vector3(x, y - 0.1, zz), 0.17, 2.2)
				k.sol_cyl(Vector3(x, y + 1.15 * s, zz), 0.46 * s, 0.85)      # (where its limbs begin, at the height of a head: nobody goes through them)
		# the lawns, blade by blade
		for i in 12:
			for j in 63:
				var x := (17.7 + 1.96 * i) * e
				var zz := -175.0 + 2.0 * j
				k.put(Flora.grass(k, (i + j * 3) % 4), Transform3D(Basis(Vector3.UP, PI * 0.5 * ((i * 7 + j) % 4)), Vector3(x, Y - 0.02 + (0.10 + swell(x, zz)) * smoothstep(16.6, 18.6, absf(x)), zz)))
		# beside the steps: junipers, each where it liked, and grass nobody cuts
		for j in 3:
			var up := Y + 2.5 * (j + 1)
			var z0 := -50.0 + 6.67 * j
			for q: Array in [[22.6, 3.1, 2.6], [27.4, 3.7, 1.9], [33.1, 2.7, 3.2], [37.6, 3.6, 2.3]]:
				var i := int(float(q[0]))
				var x := float(q[0]) + 1.7 * (F.rnd(i, j + 60) - 0.5)
				var h := snappedf(float(q[2]) + 0.8 * F.rnd(i, j + 70), 0.8)
				k.put(Flora.juniper(k, (i + j) % 2, h), Transform3D(Basis(Vector3.UP, TAU * F.rnd(i, j + 80)), Vector3(x * e, up - 0.12, z0 + float(q[1]) + 1.0 * (F.rnd(i, j + 90) - 0.5))))
			for i in 10:
				for n in 3:
					k.put(Flora.grass(k, (i + n) % 4, 0.26, 26, "l.long", 52.0), Transform3D(Basis(Vector3.UP, 1.3 * i + n), Vector3((20.6 + 2.05 * i) * e, up - 0.12, z0 + 1.5 + 2.0 * n)))
		for i in 9:
			for n in 6:
				k.put(Flora.grass(k, (i + n) % 4, 0.26, 26, "l.long", 52.0), Transform3D(Basis(Vector3.UP, 1.3 * i + n), Vector3((42.0 + 2.05 * i) * e, 0.26, -12.8 + 2.0 * n)))
		for q: Array in [[44.5, -10.4, 2.4], [49.0, -7.2, 3.2], [56.6, -10.9, 1.6]]:
			k.put(Flora.juniper(k, int(q[0]) % 2, q[2]), Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(float(q[0]) * e, 0.22, q[1])))
		# over the ward's wall: poplars, in their first leaf
		for q: Array in [[44.4, -168.0, 0], [45.8, -163.5, 1], [44.2, -158.0, 2], [46.0, -134.0, 1], [44.6, -129.5, 0], [45.2, -97.0, 2], [44.4, -92.0, 1], [46.4, -88.0, 0], [42.9, -60.0, 2], [42.7, -55.5, 0]]:
			var zz: float = q[1]
			k.sol_cyl(Vector3(float(q[0]) * e, Land.ground(float(q[0]) * e, zz) - 0.2, zz), 0.22, 3.0)
			k.put(Flora.poplar(k, int(q[2]), 12.0 + 1.5 * int(q[2])), Transform3D(Basis(Vector3.UP, zz), Vector3(float(q[0]) * e, Land.ground(float(q[0]) * e, zz) - 0.1, zz)))
	# along the road, before the bridge
	for e: float in [-1.0, 1.0]:
		for i in 16:
			for j in 22:
				var x := (6.8 + 2.0 * i) * e
				var zz := -305.0 + 2.0 * j
				var y: float = Land.ground(x, zz)
				if absf(float(Land.ground(x + 1.0, zz)) - y) + absf(float(Land.ground(x, zz + 1.0)) - y) < 0.9 and F.rnd(i * 31 + j, 5) < 0.86:
					k.put(Flora.grass(k, (i + j) % 4, 0.26, 26, "l.long", 52.0), Transform3D(Basis(Vector3.UP, 1.3 * i + j), Vector3(x, y, zz)))
	# and what has come down on the water
	drift(z, k)


## petals on the long water: they go where the breath of the valley takes them, which is north, and are out of it again by the evening
static func drift(z: Node3D, k: Kit) -> void:
	var q := Kit.new()
	for j in 260:
		var x := -6.8 + 13.6 * F.rnd(j, 201)
		x = signf(x) * 6.85 * pow(absf(x) / 6.85, 0.45)      # (most of them along its edges)
		var zz := lerpf(A.POOL[1] + 0.2, A.POOL[2] - 0.2, F.rnd(j, 202))
		if absf(zz - A.CROSS) < 1.75:
			continue
		var a := TAU * F.rnd(j, 203)
		var u := Vector3(cos(a), 0, sin(a)) * 0.012
		var v := Vector3(-u.z, 0, u.x) * 0.8
		var c := Vector3(x, float(A.POOL[3]) + 0.004, zz)
		q.quad("t.petal", c - u, c - v, c + u, c + v, Vector3.UP)
	z.call("mover", "Petals", q, Transform3D.IDENTITY, false)


# ------------------------------------------------------------------ WHO HAS COME HERE, AND FROM WHERE
## along both copings, from the road's end as far as the third post: a stone from home. (Nobody has asked for it.)
static func stones(k: Kit) -> void:
	var keys := ["m.sand", "m.white", "m.bas", "m.tuff", "m.gran", "m.brickr", "m.shell", "m.fort", "m.alab", "m.neph", "m.grand", "m.flag"]
	for e: float in [-1.0, 1.0]:
		var zz := -260.8
		var j := 0
		while zz < -231.8:
			zz += 0.16 + 0.85 * pow(F.rnd(j, 301 + int(e)), 2.2) * lerpf(0.5, 2.6, (zz + 261.0) / 29.0)
			j += 1
			var x := lerpf(5.6, 3.6, clampf((zz + 262.0) / 8.0, 0.0, 1.0)) + 0.24 + 0.13 * (F.rnd(j, 311) - 0.5)
			if absf(zz + 247.0) < 0.5 or absf(zz + 237.6) < 0.5 or (e > 0.0 and (absf(zz + 239.6) < 0.30 or absf(zz + 235.2) < 0.36)):      # (a free place, and a kept one: ls_wayside.gd)
				continue
			var r := 0.030 + 0.050 * F.rnd(j, 321 + int(e))
			var key: String = keys[int(F.rnd(j, 331 + int(e)) * 11.99)]
			k.push(Transform3D(Basis(Vector3.UP, TAU * F.rnd(j, 341)) * Basis(Vector3.RIGHT, 0.2 * (F.rnd(j, 351) - 0.5)), Vector3(x * e, Y + 0.95, zz)))
			if j % 5 == 3:
				k.bx(key, -r * 1.3, 0.0, -r * 0.9, r * 1.3, r * 1.1, r * 0.9, r * 0.2, "b")
			else:
				k.ball(key, Vector3(0, r * 0.52, 0), r, 9, 0.55 + 0.3 * F.rnd(j, 361))
			k.pop()
	# one of them is a piece of a brick, and it has been in a fire
	k.push(Transform3D(Basis(Vector3.UP, 0.5), Vector3(3.80, Y + 0.95, -233.2)))
	k.bx("m.bricks", -0.10, 0.0, -0.055, 0.045, 0.062, 0.055, 0.006, "b")
	k.pop()


# ------------------------------------------------------------------ AFTER DARK
## [where, how strong, how far, does it fall on the house's own walls too]
const LAMPS := [
	[Vector3(5.75, Y + 1.72, -262.1), 1.6, 8.0, false], [Vector3(-3.84, Y + 1.72, -247.0), 1.4, 7.0, false], [Vector3(3.84, Y + 1.72, -218.8), 1.4, 7.0, false], [Vector3(-3.84, Y + 1.72, -209.4), 1.4, 7.0, false],
	[Vector3(-4.6, -1.8, -192.6), 1.8, 10.0, false],
	[Vector3(18.6, Y + 2.3, -50.55), 2.2, 11.0, false], [Vector3(-18.6, Y + 2.3, -50.55), 2.2, 11.0, false], [Vector3(4.45, 1.9, -18.8), 1.5, 8.0, false], [Vector3(-4.45, 1.9, -18.8), 1.5, 8.0, false],
	[Vector3(39.6, 10.4, -13.6), 1.2, 8.0, false], [Vector3(-39.6, 25.8, -7.6), 1.2, 8.0, false],
	[Vector3(5.6, 33.1, 11.3), 2.6, 11.0, true], [Vector3(-5.6, 33.1, 11.3), 2.6, 11.0, true], [Vector3(8.15, 52.9, 12.7), 3.0, 10.0, true]]

static func lamps(z: Node3D, _k: Kit) -> void:
	for j in LAMPS.size():
		var q: Array = LAMPS[j]
		var l: OmniLight3D = z.call("omni", q[0], Color(1.0, 0.70, 0.40), q[1], q[2], {"att": 1.15, "shadow": false, "fog": 0.8, "name": "Night%d" % j})
		if q[3]:
			l.light_cull_mask |= 1      # (the house's own walls are drawn by the outside, on its layer)
		z.call("lit", l, "night", 0.0)
