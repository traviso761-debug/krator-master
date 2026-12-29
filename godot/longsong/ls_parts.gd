extends RefCounted
## WHAT THIS HOUSE IS FURNISHED WITH: the things more than one room has, each drawn once, by whoever builds a room. All of it is static and takes the kit it is to be drawn
## with; "(part)" returns a name to `put`. Metres; what stands on a wall faces +z with the wall at z 0; what stands on a floor stands at y 0.
## Two figures run through all of it: the WHEEL of eight spokes, which is the eight houses above, and the HOURGLASS, which is what they are for (PLAN.md, section 1).

const Kit := preload("res://sanctum/sn_kit.gd")
const Mason := preload("res://longsong/ls_mason.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Script_ := preload("res://krator/kscript_plaques.gd")


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ small tools
## an outline drawn upright (x, y), thick from z0 to z1
static func slab(k: Kit, key: String, poly: PackedVector2Array, z0: float, z1: float, o := {}) -> void:
	var q := PackedVector2Array()
	for p: Vector2 in poly:
		q.append(Vector2(p.x, -p.y))
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.prism(key, q, z0, z1, {"top": true, "bot": true}.merged(o, true))
	k.pop()


static func circle(r: float, y: float, n: int, c := Vector2.ZERO) -> PackedVector3Array:
	var p := PackedVector3Array()
	for j in n + 1:
		p.append(Vector3(c.x + cos(TAU * j / n) * r, y, c.y + sin(TAU * j / n) * r))
	return p


## a cloth of rows of points whose UV runs 0..1 over all of it (its shader knows how large it is)
static func cloth(k: Kit, key: String, rows: Array) -> void:
	var b: Variant = k.buf(key)
	var base: int = b.v.size()
	var nr := rows.size()
	var m := (rows[0] as PackedVector3Array).size()
	for r in nr:
		var row: PackedVector3Array = rows[r]
		var up: PackedVector3Array = rows[mini(r + 1, nr - 1)]
		var dn: PackedVector3Array = rows[maxi(r - 1, 0)]
		for c in m:
			var du := row[mini(c + 1, m - 1)] - row[maxi(c - 1, 0)]
			var dv := up[c] - dn[c]
			var n := (k.xf.basis * dv.cross(du)).normalized()
			var T := (k.xf.basis * du).normalized()
			b.v.append(k.xf * row[c])
			b.n.append(n)
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			b.u.append(Vector2(float(c) / (m - 1), float(r) / (nr - 1)))
	for r in nr - 1:
		for c in m - 1:
			var i0 := base + r * m + c
			b.i.append_array(PackedInt32Array([i0, i0 + 1, i0 + m, i0 + 1, i0 + m + 1, i0 + m]))


## a picture on a flat face, UV 0..1 over it (a, b its foot from left to right as seen; c, d its head back). The kit's own `panel` numbers its faces in u, which a stuff
## that takes a piece of its picture (`fit`, `win`) cannot have
static func pic(k: Kit, key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	Mason.q4(k, key, [a, b, c, d], [n, n, n, n], [V(0, 1), V(1, 1), V(1, 0), V(0, 0)])


## a flat shape that stands out of a wall: poly as seen (x to the right, y up), its foot at z0, its face at z1, drawn in by b at the face
static func relief(k: Kit, key: String, poly: PackedVector2Array, z0: float, z1: float, b := 0.0) -> void:
	var q := PackedVector2Array()
	for p: Vector2 in poly:
		q.append(V(p.x, -p.y))
	var f := q
	if b > 0.0:
		var i := Geometry2D.offset_polygon(q, -b, Geometry2D.JOIN_MITER)
		if i.size() == 1 and i[0].size() == q.size():      # (the engine may begin at another corner)
			var at := 0
			for j in q.size():
				if i[0][j].distance_to(q[0]) < i[0][at].distance_to(q[0]):
					at = j
			f = PackedVector2Array()
			for j in q.size():
				f.append(i[0][(at + j) % q.size()])
			if Geometry2D.is_polygon_clockwise(f) != Geometry2D.is_polygon_clockwise(q):
				f = q
	k.push(Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0)), Vector3.ZERO))
	k.taper(key, q, z0, f, z1)
	k.pop()


## ... a ring, or with r0 0 a boss, round c
static func relief_ring(k: Kit, key: String, c: Vector2, r0: float, r1: float, z0: float, z1: float, b := 0.0, seg := 28) -> void:
	k.push(Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0)), Vector3(c.x, c.y, 0)))
	var pr := PackedVector2Array([V(r1, z0), V(r1 - b, z1), V(r1 - b, z1)])
	if r0 > 0.0:
		pr.append_array(PackedVector2Array([V(r0 + b, z1), V(r0 + b, z1), V(r0, z0)]))
	else:
		pr.append(V(0.0, z1))
	k.lathe(key, pr, seg)
	k.pop()


## a stroke of even breadth along a line of points (a wave, a spiral)
static func relief_line(k: Kit, key: String, pts: PackedVector2Array, w: float, z0: float, z1: float) -> void:
	for l: PackedVector2Array in Geometry2D.offset_polyline(pts, w * 0.5, Geometry2D.JOIN_MITER, Geometry2D.END_BUTT):
		if not Geometry2D.is_polygon_clockwise(l) or pts.size() > 0:
			relief(k, key, l, z0, z1)


static func _r(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([V(x0, y0), V(x1, y0), V(x1, y1), V(x0, y1)])


## THE SIGNS: the squares of fired clay this house sets in its walls, sixteen of them, one metre across with their frame, standing on z 0 toward +z (part). What the older
## ones mean is argued about in the Catalogue. 0 rings, 1 lozenge, 2 steps, 3 somebody, 4 water, 5 wheel, 6 hourglass, 7 mountain, 8 barley, 9 sun, 10 the way in,
## 11 star, 12 house, 13 the giant and its moon, 14 seed, 15 gate
const SIGNS := ["rings", "lozenge", "steps", "somebody", "water", "wheel", "hourglass", "mountain", "barley", "sun", "way", "star", "house", "giant", "seed", "gate"]

static func sigil(k: Kit, which: int, key := "m.terra", frame := true) -> String:
	var id := "sign_%d_%s%s" % [which, key.replace(".", ""), "" if frame else "_n"]
	if k.has_part(id):
		return id
	var p := k.part(id, 0.0)
	if frame:
		p.quad(key, Vector3(-0.5, -0.5, 0.004), Vector3(0.5, -0.5, 0.004), Vector3(0.5, 0.5, 0.004), Vector3(-0.5, 0.5, 0.004), Vector3.BACK)
		for q: Array in [[-0.49, -0.49, 0.49, -0.42], [-0.49, 0.42, 0.49, 0.49], [-0.49, -0.42, -0.42, 0.42], [0.42, -0.42, 0.49, 0.42]]:
			relief(p, key, _r(q[0], q[1], q[2], q[3]), 0.0, 0.040, 0.010)
	var d := 0.036
	var b := 0.010
	match which:
		0:
			relief_ring(p, key, V(0, 0), 0.28, 0.36, 0.0, d, b)
			relief_ring(p, key, V(0, 0), 0.15, 0.22, 0.0, d, b)
			relief_ring(p, key, V(0, 0), 0.0, 0.09, 0.0, d + 0.014, b)
		1:
			for q: float in [0.37, 0.235, 0.10]:
				var e := maxf(0.0, q - 0.075)
				if q > 0.12:
					for j in 4:
						var a := V(cos(TAU * j / 4.0), sin(TAU * j / 4.0))
						var c := V(cos(TAU * (j + 1) / 4.0), sin(TAU * (j + 1) / 4.0))
						relief(p, key, PackedVector2Array([a * q, c * q, c * e, a * e]), 0.0, d, 0.0)
				else:
					relief(p, key, PackedVector2Array([V(q, 0), V(0, q), V(-q, 0), V(0, -q)]), 0.0, d + 0.012, b)
		2:
			for q: Array in [[0.34, -0.31], [0.225, -0.09], [0.12, 0.13]]:
				relief(p, key, _r(-float(q[0]), q[1], q[0], float(q[1]) + 0.145), 0.0, d, b)
		3:
			relief_ring(p, key, V(0, 0.21), 0.0, 0.135, 0.0, d + 0.010, b)
			relief(p, key, _r(-0.25, -0.065, 0.25, 0.045), 0.0, d, b)
			relief(p, key, _r(-0.062, -0.35, 0.062, -0.065), 0.0, d, b)
		4:
			for q: float in [-0.24, 0.0, 0.24]:
				var l := PackedVector2Array()
				for j in 25:
					l.append(V(-0.36 + 0.03 * j, q + 0.055 * sin(j / 24.0 * TAU * 2.0)))
				relief_line(p, key, l, 0.075, 0.0, d)
		5:
			relief_ring(p, key, V(0, 0), 0.29, 0.37, 0.0, d, b)
			relief_ring(p, key, V(0, 0), 0.0, 0.085, 0.0, d + 0.014, b)
			for j in 8:
				var a := TAU * j / 8.0
				var u := V(cos(a), sin(a))
				var w := V(-sin(a), cos(a)) * 0.021
				relief(p, key, PackedVector2Array([u * 0.08 - w, u * 0.30 - w, u * 0.30 + w, u * 0.08 + w]), 0.0, d * 0.85, 0.0)
		6:
			relief(p, key, _r(-0.27, 0.285, 0.27, 0.36), 0.0, d, b)
			relief(p, key, _r(-0.27, -0.36, 0.27, -0.285), 0.0, d, b)
			relief(p, key, PackedVector2Array([V(-0.21, 0.255), V(0.21, 0.255), V(0.022, 0.01), V(-0.022, 0.01)]), 0.0, d, b)
			relief(p, key, PackedVector2Array([V(-0.21, -0.255), V(-0.022, -0.01), V(0.022, -0.01), V(0.21, -0.255)]), 0.0, d, b)
		7:
			relief(p, key, PackedVector2Array([V(-0.38, -0.33), V(-0.13, 0.12), V(-0.035, -0.04), V(0.075, 0.33), V(0.38, -0.33), V(0.20, -0.33), V(0.07, 0.01), V(-0.03, -0.22), V(-0.13, -0.06), V(-0.27, -0.33)]), 0.0, d, 0.0)
			relief(p, key, PackedVector2Array([V(-0.09, -0.33), V(0.045, -0.12), V(0.12, -0.33)]), 0.0, d, b)
		8:
			relief(p, key, _r(-0.020, -0.37, 0.020, 0.30), 0.0, d, 0.0)
			for j in 5:
				for e: float in [-1.0, 1.0]:
					var y := -0.17 + 0.115 * j
					relief(p, key, PackedVector2Array([V(e * 0.022, y), V(e * 0.125, y + 0.075), V(e * 0.155, y + 0.175), V(e * 0.06, y + 0.115)]), 0.0, d, 0.0)
			relief(p, key, PackedVector2Array([V(0, 0.27), V(0.042, 0.325), V(0, 0.385), V(-0.042, 0.325)]), 0.0, d, 0.0)
		9:
			relief_ring(p, key, V(0, 0), 0.0, 0.165, 0.0, d + 0.012, b)
			for j in 12:
				var a := TAU * (j + 0.5) / 12.0
				var u := V(cos(a), sin(a))
				var w := V(-sin(a), cos(a))
				relief(p, key, PackedVector2Array([u * 0.205 - w * 0.036, u * 0.375 - w * 0.012, u * 0.375 + w * 0.012, u * 0.205 + w * 0.036]), 0.0, d, 0.0)
		10:
			var l := PackedVector2Array()
			for j in 64:
				var a := TAU * j / 24.0
				l.append(V(cos(a), sin(a)) * (0.045 + 0.31 * j / 63.0))
			relief_line(p, key, l, 0.062, 0.0, d)
		11:
			var l := PackedVector2Array()
			for j in 16:
				var a := TAU * j / 16.0 + PI * 0.5
				l.append(V(cos(a), sin(a)) * (0.37 if j % 2 == 0 else 0.165))
			relief(p, key, l, 0.0, d, 0.0)
			relief_ring(p, key, V(0, 0), 0.0, 0.085, d, d + 0.022, b)
		12:
			relief(p, key, _r(-0.31, 0.165, 0.31, 0.235), 0.0, d, b)
			relief(p, key, PackedVector2Array([V(-0.29, -0.33), V(-0.24, 0.135), V(0.24, 0.135), V(0.29, -0.33), V(0.095, -0.33), V(0.075, -0.09), V(-0.075, -0.09), V(-0.095, -0.33)]), 0.0, d, 0.0)
			relief(p, key, _r(-0.10, 0.27, 0.10, 0.345), 0.0, d, b)
		13:
			relief_ring(p, key, V(-0.06, -0.05), 0.0, 0.27, 0.0, d, b, 32)
			relief_ring(p, key, V(0.25, 0.265), 0.0, 0.085, 0.0, d + 0.010, b)
			relief(p, key, _r(-0.31, -0.085, 0.19, -0.055), d, d + 0.012, 0.0)
			relief(p, key, _r(-0.31, 0.005, 0.19, 0.030), d, d + 0.012, 0.0)
		14:
			for q: Array in [[0.37, 0.235, 0.29, 0.165], [0.19, 0.10, 0.0, 0.0]]:
				var l := PackedVector2Array()
				for j in 21:
					var t := -1.0 + 2.0 * j / 20.0
					l.append(V(float(q[1]) * (1.0 - t * t), float(q[0]) * t))
				for j in 19:
					var t := 1.0 - 2.0 * (j + 1) / 20.0
					l.append(V(-float(q[1]) * (1.0 - t * t), float(q[0]) * t))
				if float(q[2]) > 0.0:
					var r := PackedVector2Array(l)
					r.append(l[0])
					relief_line(p, key, r, 0.055, 0.0, d)
				else:
					relief(p, key, l, 0.0, d + 0.010, 0.0)
		15:
			for q: float in [0.36, 0.215]:
				var l := PackedVector2Array()
				for j in 21:
					var t := -1.0 + 2.0 * j / 20.0
					l.append(V(t * q, -0.33 + (q * 1.85) * (1.0 - t * t)))
				relief_line(p, key, l, 0.066, 0.0, d)
			relief(p, key, _r(-0.055, -0.33, 0.055, -0.16), 0.0, d, b)
		16:      # (not among SIGNS: only Dzo-ling's)
			for e: float in [-1.0, 1.0]:
				var l := PackedVector2Array()
				for j in 15:
					var a := lerpf(-1.15, 1.25, j / 14.0)
					l.append(V(e * (0.055 + 0.27 * cos(a)), 0.06 + 0.27 * sin(a)))
				relief_line(p, key, l, 0.070, 0.0, d)
			relief(p, key, PackedVector2Array([V(-0.11, -0.10), V(0.11, -0.10), V(0.055, -0.36), V(-0.055, -0.36)]), 0.0, d, 0.0)
	return id


## a blind window filled with signs: `op` an opening of the run, `cols` signs of `s` metres across it, laid by hand from `seed`; `own`: the one its givers put in the middle
static func sign_field(k: Kit, run: Mason.Run, op: Dictionary, d: float, s: float, cols: int, seed_: int, own := -1, key := "m.terra") -> void:
	var c: float = op["s"]
	var y0: float = float(op.get("y", 0.0)) + 0.10
	var n := run.n(c)
	var x := Vector3.UP.cross(n)
	var way := 1.0 if x.dot(run.t(c)) > 0.0 else -1.0
	var last := -1
	for r in 40:
		var y := y0 + (r + 0.5) * s
		var any := false
		for i in cols:
			var u := (i - (cols - 1) * 0.5) * s
			if y + s * 0.5 > Mason.top(op, 0.0, absf(u) + s * 0.5) - 0.05:
				continue
			any = true
			var h := absi(hash([seed_, r, i, "sign"]))
			var w := h % 16
			if w == last or w == own:
				w = (w + 5) % 16
			if own >= 0 and i == cols / 2 and r % 3 == 1:
				w = own
			last = w
			var t := (float((h >> 8) % 100) / 100.0 - 0.5) * 0.022      # (set by hand: none quite true, none quite flush)
			k.put(sigil(k, w, key), Transform3D(Basis(x, Vector3.UP, n) * Basis(Vector3.BACK, t) * Basis.from_scale(Vector3(s, s, s) * 0.985), run.p(c + way * u, y, d - 0.004 - 0.010 * float((h >> 16) % 100) / 100.0)))
		if not any:
			break


## a round piece of such a picture, laid level (its middle c, r across half): win: how much of the picture's half breadth the disc takes
static func disc_pic(k: Kit, key: String, c: Vector3, r: float, win := 1.0, seg := 64, turn := 0.0) -> void:
	var b: Variant = k.buf(key)
	var base: int = b.v.size()
	var T := (k.xf.basis * Vector3.RIGHT).normalized()
	var N := (k.xf.basis * Vector3.UP).normalized()
	for j in seg + 1:
		var a := TAU * (j - 1) / seg
		var q := Vector2.ZERO if j == 0 else V(cos(a), sin(a))
		b.v.append(k.xf * (c + Vector3(q.x, 0, q.y) * r))
		b.n.append(N)
		b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
		b.u.append(V(0.5, 0.5) + q.rotated(turn) * 0.5 * win)
	for j in seg:
		b.i.append_array(PackedInt32Array([base, base + 1 + j, base + 1 + (j + 1) % seg]))


# ------------------------------------------------------------------ the two figures
## the wheel, upright in the plane of what faces +z, about the origin: R to its rim's outside. o: key, spoke (key), hub (key), glass (true: the hourglass in its hub), d (deep),
## rim (its breadth), n (spokes), both (its back is seen)
static func wheel(k: Kit, R: float, o := {}) -> void:
	var key: String = o.get("key", "m.gilt")
	var sk: String = o.get("spoke", key)
	var rim: float = o.get("rim", R * 0.13)
	var d: float = o.get("d", R * 0.10)
	var n: int = o.get("n", 8)
	var hub := R * float(o.get("hubr", 0.24))
	var seg := clampi(int(R * 60.0), 24, 72)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))      # (turned shapes stand up along z here)
	var prof := PackedVector2Array([V(R - rim, 0.0), V(R - rim, d * 0.55), V(R - rim, d * 0.55), V(R - rim * 0.7, d * 0.75), V(R - rim * 0.5, d), V(R - rim * 0.3, d * 0.75), V(R, d * 0.55), V(R, d * 0.55), V(R, 0.0)])
	prof.reverse()
	k.lathe(key, prof, seg)
	if o.get("both", false):
		var q := PackedVector2Array()
		for j in range(prof.size() - 1, -1, -1):
			q.append(V(prof[j].x, -prof[j].y))
		k.lathe(key, q, seg)
	k.lathe(str(o.get("hub", key)), PackedVector2Array([V(hub, -d if o.get("both", false) else 0.0), V(hub, d * 0.7), V(hub, d * 0.7), V(hub * 0.86, d * 1.0), V(hub * 0.74, d * 0.7), V(hub * 0.70, d * 0.55), V(0.0, d * 0.55)]), maxi(16, seg / 2))
	k.pop()
	for j in n:
		var a := TAU * j / n
		k.push(Transform3D(Basis(Vector3.BACK, a), Vector3.ZERO))
		var w := R * 0.045
		var z0 := -d * 0.5 if o.get("both", false) else 0.0
		k.bx(sk, -w, hub * 0.95, z0, w, R - rim * 0.8, d * 0.5, w * 0.35, "tb")
		k.push(k.at(Vector3(0, lerpf(hub, R - rim, 0.52), 0)))
		k.bx(sk, -w * 1.7, -w * 1.7, z0 * 1.2, w * 1.7, w * 1.7, d * 0.66, w * 0.6)
		k.pop()
		if o.get("lobes", true):      # (each spoke comes out through the rim)
			k.push(k.at(Vector3(0, R + rim * 0.20, 0)))
			k.bx(key, -rim * 0.34, -rim * 0.30, z0, rim * 0.34, rim * 0.34, d * 0.6, rim * 0.16)
			k.pop()
		k.pop()
	if o.get("glass", true):
		var h := hub * 0.62
		var gl := PackedVector2Array([V(-h * 0.62, h), V(h * 0.62, h), V(h * 0.10, 0), V(h * 0.62, -h), V(-h * 0.62, -h), V(-h * 0.10, 0)])
		slab(k, str(o.get("glasskey", "m.lack")), gl, d * 0.5, d * 0.62)


## an hourglass with sand in it, standing: h high, r its bulbs' radius. o: frame (key; "" none), full (0..1: how much is still above), posts, sand (key), glass (key)
static func hourglass(k: Kit, h: float, r: float, o := {}) -> void:
	var fk: String = o.get("frame", "m.brass")
	var e := h * 0.055 if fk != "" else 0.0
	var H := h - 2.0 * e
	var nk := r * float(o.get("neck", 0.07))
	var gl := PackedVector2Array()
	for j in 25:
		var t := -1.0 + 2.0 * j / 24.0
		var a := absf(t)
		var rr := nk + (r - nk) * pow(smoothstep(0.0, 0.72, a), 0.85) * (1.0 if a < 0.72 else sqrt(maxf(0.0, 1.0 - pow((a - 0.72) / 0.28, 2.6) * 0.62)))
		gl.append(V(rr, e + H * (0.5 + 0.5 * t)))
	k.lathe(str(o.get("glass", "glass")), gl, o.get("seg", 28))
	var sk: String = o.get("sand", "m.days")
	var full: float = o.get("full", 0.55)
	var top := e + H * (0.5 + 0.40 * sqrt(full))
	var up := PackedVector2Array()      # what is still above: its top sinks in the middle
	for j in 25:
		if gl[j].y >= e + H * 0.5 and gl[j].y <= top:
			up.append(V(maxf(gl[j].x - 0.006 * r / 0.1, 0.002), gl[j].y))
	if up.size() > 1:
		up.append(V(0.0, maxf(top - r * 0.40, e + H * 0.52)))
		k.lathe(sk, up, o.get("seg", 28))
	var low := e + H * 0.40 * sqrt(1.0 - full)
	var dn := PackedVector2Array([V(0.0, e + 0.002)])
	for j in 25:
		if gl[j].y <= low:
			dn.append(V(maxf(gl[j].x - 0.006 * r / 0.1, 0.0), gl[j].y))
	dn.append(V(0.0, low + r * 0.42))
	k.lathe(sk, dn, o.get("seg", 28))
	if fk == "":
		return
	for y: float in [0.0, h - e]:
		k.lathe(fk, PackedVector2Array([V(0, y), V(r * 1.22, y), V(r * 1.22, y), V(r * 1.30, y + e * 0.5), V(r * 1.22, y + e), V(r * 1.22, y + e), V(0, y + e)]), o.get("seg", 28))
	var n: int = o.get("posts", 4)
	for j in n:
		var a := TAU * (j + 0.5) / n
		var c := V(cos(a), sin(a)) * r * 1.12
		var pr := r * 0.055
		k.lathe_at(fk, c, PackedVector2Array([V(pr, e), V(pr * 1.7, e + H * 0.03), V(pr, e + H * 0.06), V(pr * 0.8, e + H * 0.30), V(pr * 0.8, e + H * 0.46), V(pr * 1.8, e + H * 0.5), V(pr * 0.8, e + H * 0.54), V(pr * 0.8, e + H * 0.70), V(pr, e + H * 0.94), V(pr * 1.7, e + H * 0.97), V(pr, e + H)]), 9)


## THE DAY, FALLING, between two heights of a zone, over the point c (shaders/ls_thread.gdshader): the same sand in whatever room draws a piece of it
static func thread(z: Variant, c: Vector2, y0: float, y1: float, nm := "Thread") -> Node3D:
	var k := Kit.new()
	k.quad("m.thread", Vector3(-0.75, y0, 0), Vector3(0.75, y0, 0), Vector3(0.75, y1, 0), Vector3(-0.75, y1, 0), Vector3.BACK)
	var n: Node3D = z.mover(nm, k, Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	for q: Node in n.get_children():
		if q is GeometryInstance3D:
			(q as GeometryInstance3D).extra_cull_margin = 1.0      # (it turns to whoever looks)
			(q as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


## what the house buries people in and marks places by: an hourglass of stone, solid (part): h high
static func stone_glass(k: Kit, h: float, key := "m.white", line := "m.gilt") -> String:
	var nm := "sglass_%d_%s" % [roundi(h * 100.0), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var r := h * 0.27
	p.prism(key, Kit.cruci(r * 1.5, r * 1.5, 2, r * 0.16), 0.0, h * 0.09, {})
	p.prism(key, Kit.cruci(r * 1.3, r * 1.3, 2, r * 0.16), h * 0.09, h * 0.15, {})
	var prof := PackedVector2Array([V(r * 1.05, h * 0.15), V(r * 1.12, h * 0.17), V(r * 1.05, h * 0.19)])
	for j in 17:
		var t := -1.0 + 2.0 * j / 16.0
		prof.append(V(r * (0.17 + 0.83 * t * t), h * (0.53 + 0.32 * t)))
	prof.append_array(PackedVector2Array([V(r * 1.05, h * 0.87), V(r * 1.12, h * 0.89), V(r * 1.05, h * 0.91), V(r * 1.05, h * 0.91), V(r * 0.5, h * 0.93), V(r * 0.16, h * 0.96), V(r * 0.05, h), V(0, h)]))
	p.lathe(key, prof, 28)
	p.lathe(line, PackedVector2Array([V(r * 0.20, h * 0.50), V(r * 0.27, h * 0.53), V(r * 0.20, h * 0.56)]), 20)
	return nm


# ------------------------------------------------------------------ lotus
static func _petal(k: Kit, w: float, h: float, out: float, key: String, line: String) -> void:
	var rows: Array = []
	var rim: Array = []
	for r in 8:
		var t := r / 7.0
		var hw := w * 0.5 * pow(maxf(0.0, 1.0 - pow(t, 2.6)), 0.55) * (0.72 + 0.45 * t * (1.0 - t) * 2.0)
		var z := out * (0.25 * t + 0.75 * pow(t, 2.4))
		var row := PackedVector3Array()
		for c in 5:
			var q := c / 2.0 - 1.0
			row.append(Vector3(hw * q, h * t, z - w * 0.16 * q * q * (1.0 - 0.4 * t)))
		rows.append(row)
		rim.append([row[0], row[4]])
	k.sheet(key, rows, false, 1.0, true)
	if line != "":
		var e := PackedVector3Array()
		for r in 8:
			e.append((rim[r][0] as Vector3) + Vector3(0, 0, 0.004))
		for r in range(6, -1, -1):
			e.append((rim[r][1] as Vector3) + Vector3(0, 0, 0.004))
		k.tube(line, e, w * 0.022, 4)


## a cup of petals (part): r at its foot, r1 at its lip, h high; its foot at y 0, opening upward. o: key, key2 (every second tier), line, n, core (the solid in it), down
static func lotus(k: Kit, r: float, r1: float, h: float, o := {}) -> String:
	var key: String = o.get("key", "m.lacr")
	var key2: String = o.get("key2", "m.verd")
	var line: String = o.get("line", "m.gilt")
	var nm := "lotus_%d_%d_%d_%s_%s" % [roundi(r * 100.0), roundi(r1 * 100.0), roundi(h * 100.0), key, key2]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var n: int = o.get("n", 12)
	p.lathe(str(o.get("core", "m.gilt")), PackedVector2Array([V(r * 0.96, 0.0), V(r * 1.0, h * 0.25), V(lerpf(r, r1, 0.35), h * 0.62), V(lerpf(r, r1, 0.62), h * 0.94), V(lerpf(r, r1, 0.62), h * 0.94), V(0.0, h * 0.94)]), 24)
	for tier in 2:
		var kk := key if tier == 0 else key2
		var hh := h * (1.0 if tier == 0 else 0.66)
		var rr := r * (1.02 if tier == 0 else 1.10)
		for j in n:
			var a := TAU * (j + 0.5 * tier) / n
			p.push(Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * rr, 0, cos(a) * rr)))
			_petal(p, TAU * lerpf(r, r1, 0.45) / n * 1.12, hh, (r1 - r) * (1.0 if tier == 0 else 0.92), kk, line)
			p.pop()
	return nm


# ------------------------------------------------------------------ the Forty
## THE COLUMN OF THE HALL: five of the old shafts leaned round one axis, foot to the left and head to the right, so that they cross at the waist, where a rope of brass has
## them, and open again: an hourglass. Over it a wheel of timber carries the roof. c: its axis; h: the underside of the beams it carries
const B_R0 := 0.98                     # the feet stand on this circle
const B_R1 := 2.72                     # ... and the heads on this
const B_RAD := 0.26
const B_TURN := 136.0                  # degrees between foot and head
const B_Y0 := 0.52
const B_WHEEL := 3.06                  # the wheel, to its outside

static func bundle(k: Kit, m: RefCounted, c: Vector2, h: float, o := {}) -> void:
	var y0 := B_Y0
	var y1 := h - 1.42
	var rad := B_RAD
	var turn := deg_to_rad(B_TURN)
	k.push(k.at(Vector3(c.x, 0, c.y), float(o.get("yaw", 0.0))))
	# what it stands on: a cut stone, and what the brooms have done to it
	if not k.has_part("forty_foot"):
		var p := k.part("forty_foot", 0.0)
		p.lathe("m.hone", PackedVector2Array([V(1.35, 0.0), V(1.35, 0.09), V(1.35, 0.09), V(1.30, 0.12), V(1.28, 0.16), V(1.30, 0.23), V(1.345, 0.30), V(1.34, 0.39), V(1.31, 0.43), V(1.31, 0.43), V(0.0, 0.45)]), 48)
		for j in 24:
			var a := TAU * j / 24.0
			p.push(Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 1.305, 0.150, cos(a) * 1.305)))
			_petal(p, 0.33, 0.255, 0.045, "m.hone", "")
			p.pop()
	k.put("forty_foot", Transform3D.IDENTITY)
	k.sol_cyl(Vector3.ZERO, 1.33, 0.45)
	var F := Vector3(B_R0, y0, 0.0)
	var H := Vector3(cos(turn) * B_R1, y1, sin(turn) * B_R1)
	var len := F.distance_to(H)
	var mk := LsMats.shaft(m, "sh.forty", len, rad, len * 0.66, {"smoke": 0.5, "hands": Vector2(0.7, 1.5), "hands_k": 0.9})
	if not k.has_part("forty_shaft"):
		var p := k.part("forty_shaft", 0.0)
		p.lathe(mk, PackedVector2Array([V(rad * 1.03, 0.0), V(rad * 1.03, len * 0.25), V(rad, len * 0.5), V(rad * 0.95, len * 0.75), V(rad * 0.90, len)]), 24)
		p.lathe("m.gilt", PackedVector2Array([V(rad * 1.30, -0.10), V(rad * 1.30, 0.0), V(rad * 1.30, 0.0), V(rad * 1.20, 0.05), V(rad * 1.05, 0.07)]), 24)
		p.lathe("m.gilt", PackedVector2Array([V(rad * 0.94, len - 0.09), V(rad * 1.12, len - 0.05), V(rad * 1.18, len), V(rad * 1.18, len), V(rad * 0.9, len + 0.03)]), 24)
	var d := (H - F).normalized()
	var fresh: Array = o.get("copies", [])      # (which of the five were made later: nobody has leaned on them)
	if not fresh.is_empty() and not k.has_part("forty_copy"):
		var mn := LsMats.shaft(m, "sh.copy", len, rad, len * 0.66, {"smoke": 0.25, "hands_k": 0.0})
		var p := k.part("forty_copy", 0.0)
		p.lathe(mn, PackedVector2Array([V(rad * 1.03, 0.0), V(rad * 1.03, len * 0.25), V(rad, len * 0.5), V(rad * 0.95, len * 0.75), V(rad * 0.90, len)]), 24)
		p.lathe("m.gilt", PackedVector2Array([V(rad * 1.30, -0.10), V(rad * 1.30, 0.0), V(rad * 1.30, 0.0), V(rad * 1.20, 0.05), V(rad * 1.05, 0.07)]), 24)
		p.lathe("m.gilt", PackedVector2Array([V(rad * 0.94, len - 0.09), V(rad * 1.12, len - 0.05), V(rad * 1.18, len), V(rad * 1.18, len), V(rad * 0.9, len + 0.03)]), 24)
	for j in 5:
		var rot := Basis(Vector3.UP, TAU * j / 5.0)
		var y := rot * d
		var x := y.cross(Vector3.FORWARD).normalized()
		k.put("forty_copy" if j in fresh else "forty_shaft", Transform3D(Basis(x, y, x.cross(y)), rot * F))
		var pts := PackedVector3Array()      # (where a body is: the first three metres of it)
		for t: float in [0.0, 0.26]:
			var q := rot * F.lerp(H, t)
			for a: Vector2 in [V(1, 0), V(0, 1), V(-1, 0), V(0, -1)]:
				pts.append(q + Vector3(a.x, 0, a.y) * rad)
		k.sol_hull(pts)
	# the waist: they are not nailed, they are tied
	var tm := 0.0
	var best := 1e9
	for j in 201:
		var q := F.lerp(H, j / 200.0)
		if Vector2(q.x, q.z).length() < best:
			best = Vector2(q.x, q.z).length()
			tm = j / 200.0
	var yw := lerpf(y0, y1, tm)
	if not k.has_part("forty_tie"):
		var p := k.part("forty_tie", 0.0)
		var rope := PackedVector3Array()
		var turns := 7
		for j in turns * 60 + 1:
			var a := TAU * j / 60.0
			var y := yw - 0.29 + 0.58 * j / (turns * 60.0)
			var r := _hull(a, y, F, H, rad) + 0.038
			rope.append(Vector3(cos(a) * r, y, sin(a) * r))
		p.tube("m.brass", rope, 0.040, 7)
		for s: float in [-1.0, 1.0]:      # and a band of gilding over and under it, let into the red
			var ring := PackedVector3Array()
			for j in 61:
				var a := TAU * j / 60.0
				var r := _hull(a, yw + s * 0.37, F, H, rad) + 0.02
				ring.append(Vector3(cos(a) * r, yw + s * 0.37, sin(a) * r))
			p.tube("m.gilt", ring, 0.034, 7)
	k.put("forty_tie", Transform3D.IDENTITY)
	# the wheel on their heads
	if not k.has_part("forty_wheel"):
		wheel_beam(k.part("forty_wheel", 0.0), B_WHEEL)
	k.put("forty_wheel", Transform3D(Basis(Vector3.UP, PI / 8.0), Vector3(0, y1, 0)))
	k.pop()


## how far out a cord round the five lies, at the angle a and the height y
static func _hull(a: float, y: float, F: Vector3, H: Vector3, rad: float) -> float:
	var q := F.lerp(H, (y - F.y) / (H.y - F.y))
	var d := Vector2(q.x, q.z).length()
	var b := fposmod(a - atan2(q.z, q.x) + PI / 5.0, TAU / 5.0) - PI / 5.0      # (from the nearest of them)
	b = absf(b)
	var g := PI / 5.0
	if b < atan2(rad * sin(g), d + rad * cos(g)):
		return d * cos(b) + sqrt(maxf(0.0, rad * rad - pow(d * sin(b), 2.0)))
	return (d * cos(g) + rad) / cos(g - b)


## a wheel of beams, level: a ring in two courses, eight spokes, the hub a turned drop; on the ring sixteen blocks go up and out to what they carry. Its foot at y 0,
## its top at 1.42
static func wheel_beam(p: Kit, R: float) -> void:
	var a := PackedVector2Array([V(R - 0.62, 0.0), V(R - 0.62, 0.40), V(R - 0.62, 0.40), V(R, 0.40), V(R, 0.40), V(R, 0.02), V(R - 0.05, 0.0), V(R - 0.05, 0.0), V(R - 0.62, 0.0)])
	a.reverse()
	p.lathe("m.lacr", a, 48)
	for y: float in [0.05, 0.31]:
		p.lathe("m.gilt", PackedVector2Array([V(R - 0.002, y - 0.022), V(R + 0.014, y - 0.012), V(R + 0.014, y + 0.012), V(R - 0.002, y + 0.022)]), 48)
	p.lathe("m.gilt", PackedVector2Array([V(R - 0.64, -0.004), V(R - 0.60, -0.018), V(R - 0.07, -0.018), V(R - 0.03, -0.004)]), 48)
	for j in 8:
		p.push(Transform3D(Basis(Vector3.UP, TAU * j / 8.0), Vector3.ZERO))
		p.bx("m.beam", -0.14, 0.05, 0.30, 0.14, 0.37, R - 0.55, 0.02, "ns")
		p.bx("m.giltm", -0.05, 0.040, 0.42, 0.05, 0.052, R - 0.64, 0.0, "t")
		p.pop()
	p.lathe("m.lacr", PackedVector2Array([V(0.0, -0.62), V(0.05, -0.60), V(0.10, -0.50), V(0.06, -0.40), V(0.17, -0.30), V(0.30, -0.14), V(0.36, 0.0), V(0.36, 0.0), V(0.36, 0.40)]), 28)
	p.lathe("m.gilt", PackedVector2Array([V(0.062, -0.43), V(0.10, -0.40), V(0.062, -0.37)]), 20)
	p.lathe("m.gilt", PackedVector2Array([V(0.35, 0.0), V(0.39, 0.03), V(0.39, 0.07), V(0.35, 0.10)]), 28)
	for j in 16:      # three blocks, each longer than the one below
		p.push(Transform3D(Basis(Vector3.UP, TAU * j / 16.0), Vector3.ZERO))
		for q in 3:
			var l := 0.30 + 0.24 * q
			p.bx(["m.verd", "m.lacr", "m.verd"][q], -0.11, 0.40 + 0.26 * q, R - 0.62 - 0.03 * q, 0.11, 0.62 + 0.26 * q, R - 0.62 + l + 0.30, 0.03)
			p.bx("m.gilt", -0.075, 0.445 + 0.26 * q, R - 0.32 + l - 0.012, 0.075, 0.575 + 0.26 * q, R - 0.32 + l + 0.012, 0.0, "n")
		p.pop()
	p.lathe("m.lacr", PackedVector2Array([V(R - 0.80, 1.18), V(R + 0.34, 1.18), V(R + 0.42, 1.22), V(R + 0.42, 1.42), V(R + 0.42, 1.42), V(R - 0.80, 1.42), V(R - 0.80, 1.42), V(R - 0.80, 1.18)]), 48)


## the capital of a pillar that is not there: a cup of petals that still holds up its beam, a foot of the old shaft, sawn, and the saw cut gilded (part). Its top at y 0
static func pendant_capital(k: Kit, m: RefCounted) -> String:
	if k.has_part("forty_cap"):
		return "forty_cap"
	var p := k.part("forty_cap", 0.0)
	var mk := LsMats.shaft(m, "sh.stub", 0.62, 0.235, 0.0, {"smoke": 0.4, "hands_k": 0.0, "plain": true})
	for q: Array in [[0.0, 0.60, "m.verd"], [0.16, 0.46, "m.lacr"]]:      # the abacus
		p.bx(q[2], -float(q[1]), -float(q[0]) - 0.16, -float(q[1]), float(q[1]), -float(q[0]), float(q[1]), 0.03)
		p.bx("m.gilt", -float(q[1]) - 0.006, -float(q[0]) - 0.045, -float(q[1]) - 0.006, float(q[1]) + 0.006, -float(q[0]) - 0.025, float(q[1]) + 0.006, 0.0, "tb")
	p.push(k.at(Vector3(0, -0.32 - 0.56, 0)))
	p.lathe("m.gilt", PackedVector2Array([V(0.24, 0.0), V(0.255, 0.14), V(0.33, 0.36), V(0.44, 0.53), V(0.44, 0.56), V(0.44, 0.56), V(0.0, 0.56)]), 24)
	for tier in 2:
		for j in 10:
			var a := TAU * (j + 0.5 * tier) / 10.0
			p.push(Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 0.25, 0, cos(a) * 0.25)))
			_petal(p, 0.225, 0.53 if tier == 0 else 0.35, 0.34, "m.lacr" if tier == 0 else "m.verd", "m.gilt")
			p.pop()
	p.lathe("m.gilt", PackedVector2Array([V(0.235, -0.05), V(0.275, -0.025), V(0.275, 0.0), V(0.24, 0.02)]), 24)
	p.pop()
	p.push(k.at(Vector3(0, -0.90 - 0.60, 0)))
	p.lathe(mk, PackedVector2Array([V(0.235, 0.0), V(0.235, 0.62)]), 24)
	p.lathe("m.gilt", PackedVector2Array([V(0.0, -0.012), V(0.10, -0.010), V(0.232, 0.0), V(0.232, 0.0), V(0.239, 0.004), V(0.239, 0.022)]), 24)
	p.pop()
	return "forty_cap"


# ------------------------------------------------------------------ light
## a card with a fire on it (part), its foot at y 0. key "flame" (a lamp's) or "flame.b" (a hearth's)
static func flame(k: Kit, w := 0.045, h := 0.10, key := "flame") -> String:
	var nm := "flame_%d_%d%s" % [roundi(w * 1000.0), roundi(h * 1000.0), key.substr(5).replace(".", "_")]
	if not k.has_part(nm):
		var p := k.part(nm, 70.0)
		k.shadeless(nm)
		p.pid = 0
		p.panel(key, Vector3(-w, 0, 0), Vector3(w, 0, 0), Vector3(w, h, 0), Vector3(-w, h, 0), Vector3.BACK, Vector2(0, 1))
	return nm


## a butter lamp (part), and lighted
static func butter(k: Kit) -> String:
	if not k.has_part("butter"):
		var p := k.part("butter", 34.0)
		p.lathe("m.brass2", PackedVector2Array([V(0, 0), V(0.034, 0), V(0.034, 0.008), V(0.012, 0.022), V(0.010, 0.040), V(0.020, 0.046), V(0.040, 0.066), V(0.046, 0.090), V(0.046, 0.090), V(0.041, 0.090), V(0.036, 0.070)]), 14)
		p.lathe("m.days", PackedVector2Array([V(0.040, 0.080), V(0.0, 0.083)]), 12)
	return "butter"


static func light_butter(k: Kit, p: Vector3, yaw := 0.0, s := 1.0) -> void:
	k.put(butter(k), Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), p))
	k.put(flame(k, 0.020, 0.062), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), p + Vector3(0, 0.080 * s, 0)))


## a stand of them that rises to the back, facing +z: w wide, so many tiers of so many; o: out (every how many is not lighted), key, y (the first tier's height)
static func butter_rows(k: Kit, w: float, tiers: int, per: int, o := {}) -> void:
	var d := 0.17
	var key: String = o.get("key", "m.lacr")
	var yb: float = o.get("y", 0.55)
	for t in tiers:
		var y := yb + 0.15 * t
		k.bx(key, -w * 0.5, 0.0 if t == 0 else y - 0.15, -d * t - d, w * 0.5, y, -d * t, 0.006, "b" if t == 0 else "")
		k.bx("m.gilt", -w * 0.5 - 0.004, y - 0.022, -d * t - d + 0.01, w * 0.5 + 0.004, y - 0.004, -d * t + 0.006, 0.0, "nb")
		for j in per:
			var p := Vector3(-w * 0.5 + w * (j + 0.5) / per, y, -d * (t + 0.5))
			if int(o.get("out", 0)) > 0 and (j * 7 + t * 5) % int(o.get("out", 0)) == 0:
				k.put(butter(k), k.at(p))
			else:
				light_butter(k, p)
	k.sol_box(-w * 0.5, 0.0, -d * tiers, w * 0.5, yb + 0.15 * (tiers - 1), 0.0)


## A PAPER LANTERN (part), hung from the origin, its cord `drop` long: r across, h high: an upright glass turned over, wide at both ends. key: p.oil, p.bone
static func lantern(k: Kit, drop := 0.8, r := 0.24, h := 0.62, key := "p.oil") -> String:
	var nm := "lant_%d_%d_%d_%s" % [roundi(drop * 100.0), roundi(r * 100.0), roundi(h * 100.0), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var y1 := -drop
	var y0 := y1 - h
	var prof := PackedVector2Array()
	for j in 15:
		var t := j / 14.0
		var q := 2.0 * t - 1.0
		prof.append(V(r * (0.52 + 0.48 * q * q), y0 + h * t))
	p.lathe(key, prof, 20)
	for e: Array in [[y1, 1.0], [y0, -1.0]]:
		var y: float = e[0]
		var s: float = e[1]
		var q := PackedVector2Array([V(0.0, y + s * 0.045), V(r * 0.55, y + s * 0.045), V(r * 1.02, y + s * 0.018), V(r * 1.06, y), V(r * 1.02, y - s * 0.018)])
		if s > 0.0:
			q.reverse()
		p.lathe("m.brassl", q, 20)
	p.lathe("m.brassl", PackedVector2Array([V(r * 0.53, y0 + h * 0.5 - 0.012), V(r * 0.56, y0 + h * 0.5), V(r * 0.53, y0 + h * 0.5 + 0.012)]), 20)
	p.tube("m.brassl", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, y1 + 0.04, 0)]), 0.006, 5)
	p.lathe("m.brassl", PackedVector2Array([V(0.0, y0 - 0.13), V(0.020, y0 - 0.115), V(0.007, y0 - 0.085), V(0.020, y0 - 0.055), V(0.004, y0 - 0.04)]), 8)
	return nm


## A WHEEL OF LAMPS (part), hung level from the origin: R across its rim, n glasses on it, `drop` down to it
static func lamp_wheel(k: Kit, R := 0.9, n := 8, drop := 2.0, key := "g.oil") -> String:
	var nm := "lwheel_%d_%d_%d" % [roundi(R * 100.0), n, roundi(drop * 100.0)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var y := -drop
	p.push(k.at(Vector3(0, y, 0)))
	var w := R * 0.055
	p.lathe("m.brassl", PackedVector2Array([V(R - w, -w * 0.5), V(R, -w * 0.7), V(R + w, -w * 0.5), V(R + w, w * 0.5), V(R, w * 0.7), V(R - w, w * 0.5), V(R - w, -w * 0.5)]), 48)
	p.lathe("m.brassl", PackedVector2Array([V(0.0, -R * 0.22), V(R * 0.03, -R * 0.20), V(R * 0.02, -R * 0.13), V(R * 0.09, -R * 0.06), V(R * 0.12, 0.0), V(R * 0.09, R * 0.06), V(R * 0.03, R * 0.10), V(R * 0.03, R * 0.42), V(R * 0.06, R * 0.45), V(R * 0.02, R * 0.50)]), 18)
	for j in 8:
		var a := TAU * j / 8.0
		p.tube("m.brassl", PackedVector3Array([Vector3(cos(a), 0, sin(a)) * R * 0.10, Vector3(cos(a), 0, sin(a)) * (R - w * 0.5)]), R * 0.014, 6)
	for j in n:
		var a := TAU * (j + 0.5) / n
		var c := Vector3(cos(a) * R, 0, sin(a) * R)
		p.push(k.at(c))
		p.lathe("m.brassl", PackedVector2Array([V(0.0, -0.10), V(0.012, -0.09), V(0.020, -0.05), V(0.050, -0.01), V(0.058, 0.012), V(0.050, 0.018)]), 14)
		p.lathe(key, PackedVector2Array([V(0.044, 0.016), V(0.050, 0.055), V(0.042, 0.105), V(0.030, 0.140)]), 14)
		p.pop()
	for j in 4:
		var a := TAU * j / 4.0
		p.tube("m.brassl", PackedVector3Array([Vector3(cos(a) * R, w * 0.5, sin(a) * R), Vector3(0, R * 0.95, 0)]), 0.006, 4)
	p.pop()
	p.tube("m.brassl", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, y + R * 0.46, 0)]), 0.010, 5)
	p.lathe("m.brassl", PackedVector2Array([V(0.0, -0.05), V(0.05, -0.045), V(0.07, -0.01), V(0.07, 0.0)]), 14)
	return nm


## a lamp that stands on the floor (part): a shaft of paper as high as one's chest on three feet
static func stand_lamp(k: Kit, h := 1.25, r := 0.17, key := "p.oil") -> String:
	var nm := "slamp_%d_%d_%s" % [roundi(h * 100.0), roundi(r * 100.0), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var f := h * 0.36
	p.lathe(key, PackedVector2Array([V(r, f), V(r, h)]), 20)
	for y: float in [f, h]:
		p.lathe("m.lack", PackedVector2Array([V(r - 0.012, y - 0.014), V(r + 0.010, y - 0.014), V(r + 0.010, y + 0.014), V(r - 0.012, y + 0.014), V(r - 0.012, y - 0.014)]), 20)
	for j in 4:
		var a := TAU * j / 4.0 + 0.4
		p.tube("m.lack", PackedVector3Array([Vector3(cos(a) * r * 1.5, 0, sin(a) * r * 1.5), Vector3(cos(a) * (r + 0.006), f, sin(a) * (r + 0.006)), Vector3(cos(a) * (r + 0.006), h, sin(a) * (r + 0.006))]), 0.010, 5)
	p.lathe("m.brassl", PackedVector2Array([V(0.0, f - 0.02), V(r, f - 0.012)]), 16)
	return nm


## a reader's lamp (part): brass, a shade of green stone cut thin
static func desk_lamp(k: Kit) -> String:
	if k.has_part("dlamp"):
		return "dlamp"
	var p := k.part("dlamp", 60.0)
	p.lathe("m.brassl", PackedVector2Array([V(0, 0), V(0.085, 0), V(0.088, 0.010), V(0.060, 0.022), V(0.016, 0.030), V(0.010, 0.060), V(0.016, 0.10), V(0.010, 0.14), V(0.010, 0.30), V(0.022, 0.31), V(0.022, 0.33), V(0.0, 0.33)]), 20)
	p.lathe("g.green", PackedVector2Array([V(0.150, 0.300), V(0.140, 0.345), V(0.105, 0.385), V(0.045, 0.405), V(0.020, 0.41)]), 24)
	p.lathe("m.brassl", PackedVector2Array([V(0.148, 0.296), V(0.156, 0.300), V(0.150, 0.307)]), 24)
	p.lathe("m.brassl", PackedVector2Array([V(0.024, 0.405), V(0.020, 0.425), V(0.008, 0.440), V(0, 0.442)]), 12)
	p.lathe("g.wax", PackedVector2Array([V(0.0, 0.335), V(0.018, 0.340), V(0.018, 0.372), V(0.0, 0.378)]), 10)
	return "dlamp"


## a glass on a bracket (part), on what faces +z
static func sconce(k: Kit, key := "g.oil") -> String:
	var nm := "sconce" if key == "g.oil" else "sconce_" + key
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 70.0)
	p.lathe_z("m.brassl", Vector3(0, 0, 0), 0.075, 0.018, 16)
	p.tube("m.brassl", Kit.bend(PackedVector3Array([Vector3(0, 0, 0.01), Vector3(0, -0.05, 0.10), Vector3(0, 0.03, 0.17)]), 0.05, 4), 0.010, 7)
	p.push(k.at(Vector3(0, 0.03, 0.17)))
	p.lathe("m.brassl", PackedVector2Array([V(0.0, -0.01), V(0.044, 0.0), V(0.056, 0.02), V(0.050, 0.026)]), 14)
	p.lathe(key, PackedVector2Array([V(0.042, 0.022), V(0.056, 0.085), V(0.046, 0.155), V(0.030, 0.20)]), 14)
	p.pop()
	return nm


## a bowl of coals on three legs, lit: r across. The lamp is the builder's
static func brazier(k: Kit, p: Vector3, r := 0.40, y := 0.72, solid := true) -> void:
	k.push(k.at(p))
	k.lathe("m.brz2", PackedVector2Array([V(0.0, y - r * 0.55), V(r * 0.35, y - r * 0.52), V(r * 0.80, y - r * 0.24), V(r * 0.98, y - 0.02), V(r * 1.10, y), V(r * 1.10, y + 0.025), V(r * 1.0, y + 0.03), V(r * 0.92, y), V(r * 0.70, y - r * 0.20)]), 28)
	k.lathe("m.bas", PackedVector2Array([V(r * 0.92, y - 0.02), V(r * 0.55, y + 0.03), V(0.0, y + 0.05)]), 20)
	for j in 9:
		var a := j * 2.4
		var q := r * 0.72 * sqrt((j + 0.5) / 9.0)
		k.ball("g.valve", Vector3(cos(a) * q, y + 0.03, sin(a) * q), 0.045 + 0.012 * sin(j * 3.0), 7, 0.7)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		var d := Vector3(cos(a), 0, sin(a))
		k.tube("m.brz", Kit.bend(PackedVector3Array([d * r * 1.12, d * r * 0.86 + Vector3(0, y * 0.42, 0), d * r * 0.98 + Vector3(0, y * 0.98, 0)]), 0.12, 4), 0.022, 7)
		k.ball("m.brz", d * r * 1.12 + Vector3(0, 0.02, 0), 0.036, 7)
	k.put(flame(k, r * 0.62, r * 1.3, "flame.b"), k.at(Vector3(0, y + 0.02, 0)))
	k.pop()
	if solid:
		k.sol_cyl(p, r * 1.1, y)


# ------------------------------------------------------------------ doors
## one leaf, hinged at x 0 and running to +x, w wide. Its head follows a parabola when `rise` is given: `full` is then the whole opening's breadth and h its height at the
## crown. o: key, strap (key), pull (true), t, plain
static func leaf(k: Kit, w: float, h: float, o := {}) -> void:
	var key: String = o.get("key", "m.lacr")
	var strap: String = o.get("strap", "m.brass")
	var t: float = o.get("t", 0.07)
	var rise: float = o.get("rise", 0.0)
	var full: float = o.get("full", w * 2.0)
	var hd := func(x: float) -> float: return h - rise * pow(1.0 - clampf(x / (full * 0.5), 0.0, 1.0), 2.0)
	var n := maxi(3, roundi(w / 0.21))
	for j in n:      # boards, each its own
		var x0 := w * j / n + 0.002
		var x1 := w * (j + 1) / n - 0.002
		var pl := PackedVector2Array([V(x0, 0.0), V(x1, 0.0)])
		if rise > 0.0:
			for q in 4:
				var x := lerpf(x1, x0, q / 3.0)
				pl.append(V(x, hd.call(x)))
		else:
			pl.append_array(PackedVector2Array([V(x1, h), V(x0, h)]))
		slab(k, key, pl, -t * 0.5, t * 0.5)
	for j in range(1, n + (0 if w > full * 0.75 else 1)):      # a strip let into every joint, and a tongue at the end where two leaves meet: a shut door shows no light
		var a := w * j / n - 0.008
		var b := w * j / n + 0.008
		slab(k, key, PackedVector2Array([V(a, 0.003), V(b, 0.003), V(b, hd.call(b) - 0.003), V(a, hd.call(a) - 0.003)]), -0.008, 0.008)
	var rails: Array = o.get("rails", [0.10, 0.5, 0.86] if h > 1.6 else [0.14, 0.82])
	var spring: float = hd.call(0.0)
	for s: float in [-1.0, 1.0]:
		var z := s * t * 0.5
		for f: float in rails:
			var y := spring * f
			var x1 := w - 0.03
			k.bx(strap, 0.0, y - 0.045, minf(z, z + s * 0.014), x1, y + 0.045, maxf(z, z + s * 0.014), 0.004)
			for c in maxi(2, int(w / 0.18)):
				k.put(stud(k), Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3((c + 0.5) * w / maxi(2, int(w / 0.18)), y, z + s * 0.013)))
		if o.get("pull", true):
			k.put(pull(k), Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(w - 0.17, minf(1.12, spring * 0.46), z + s * 0.004)))


static func stud(k: Kit) -> String:
	if not k.has_part("m_stud"):
		var p := k.part("m_stud", 20.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe("m.brass", PackedVector2Array([V(0.026, 0.0), V(0.024, 0.008), V(0.014, 0.017), V(0.0, 0.020)]), 9)
		p.pop()
	return "m_stud"


## what one pulls a door by (part): a little wheel, a ring through its hub
static func pull(k: Kit) -> String:
	if k.has_part("m_pull"):
		return "m_pull"
	var p := k.part("m_pull", 26.0)
	wheel(p, 0.105, {"key": "m.brass", "d": 0.030, "glass": false, "lobes": false})
	var pts := PackedVector3Array()
	for j in 21:
		var a := TAU * j / 20.0
		pts.append(Vector3(sin(a) * 0.075, -0.088 + cos(a) * 0.075, 0.034 + 0.010 * cos(a)))
	p.tube("m.brz", pts, 0.0105, 7)
	return "m_pull"


## A DOOR OF TWO LEAVES (or one) ON HINGES, solid when shut. xf: the middle of its foot, the wall's face at z 0 toward whoever comes; it opens away from whoever that is.
## o: rise (its head is the opening's parabola), one (a single leaf, hinged left), ring (who may pass: longsong.gd `may`), when (Callable), no (what is said to who may not:
## [title, text]), key, strap, near, t, back (how deep in the wall it hangs), open (the angle), sound
static func door(z: Variant, name: String, xf: Transform3D, w: float, h: float, o := {}) -> Dictionary:
	var host: Node = z.host
	var one: bool = o.get("one", false)
	var t: float = o.get("t", 0.07)
	var back: float = o.get("back", 0.0)
	var leaves: Array = []
	var hinge: Array = []
	for s in (1 if one else 2):
		var q := Kit.new()
		var lw := w - 0.012 if one else w * 0.5 - 0.006
		if s == 1:
			q.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		if o.has("draw"):      # (a leaf of one's own: func(kit, its width, its height), hinged at x 0)
			(o["draw"] as Callable).call(q, lw, h)
		else:
			leaf(q, lw, h, {"full": w, "rise": 0.0 if one else o.get("rise", 0.0), "t": t, "key": o.get("key", "m.lacr"), "strap": o.get("strap", "m.brass"), "rails": o.get("rails", [0.10, 0.5, 0.86] if h > 1.6 else [0.14, 0.82]), "pull": o.get("pull", true)})
		if s == 1:
			q.pop()
		q.sol_box(0.0 if s == 0 else -lw, 0.0, -t, lw if s == 0 else 0.0, h, t)
		hinge.append(xf * Transform3D(Basis.IDENTITY, Vector3((s - 0.5) * w, 0, -back)))
		leaves.append(z.mover("%s%s" % [name, "LR"[s]], q, hinge[s], true))
	var d := {"name": name, "open": 0.0, "held": 0.0, "look": 0.0, "folk": false, "side": o.get("way", 1.0), "xf": xf, "w": w}
	var may := func() -> bool:
		if o.has("when"):
			return bool((o["when"] as Callable).call())
		return not o.has("ring") or bool(host.call("may", int(o["ring"])))
	d["may"] = may
	var at_ := func(e: float) -> void:
		for s in leaves.size():
			(leaves[s] as Node3D).transform = (hinge[s] as Transform3D) * Transform3D(Basis(Vector3.UP, (1.0 - 2.0 * s) * float(d["side"]) * float(o.get("open", 1.45)) * e), Vector3.ZERO)
			for c: Node in (leaves[s] as Node).get_children():
				if c is CollisionShape3D:
					(c as CollisionShape3D).disabled = e > 0.02      # (nobody is pushed about by a door)
	z.tick(func(dt: float) -> void:
		var inv: Transform3D = (z.transform * xf).affine_inverse()
		var lp: Vector3 = inv * (host.call("eye_feet") as Vector3)
		var near: float = o.get("near", 1.9)
		var here: bool = absf(lp.x) < w * 0.5 + 0.7 and absf(lp.z + back) < near and lp.y > -1.0 and lp.y < 2.6
		d["look"] = float(d["look"]) - dt
		if float(d["look"]) <= 0.0:
			d["look"] = 0.22
			d["folk"] = host.call("someone_near", z.transform * xf, w * 0.5 + 0.5, near)
		if float(d["open"]) < 0.01 and here and not o.has("way"):      # (way: it opens to one side only: 1 away from its own +z)
			d["side"] = 1.0 if lp.z > -back else -1.0
		if d.has("force"):
			d["held"] = 0.5 if bool(d["force"]) else 0.0
		elif d["folk"] or here and bool(may.call()):
			d["held"] = 1.1
		d["held"] = maxf(0.0, float(d["held"]) - dt)
		var was: float = d["open"]
		var now := move_toward(was, 1.0 if float(d["held"]) > 0.0 else 0.0, dt * float(o.get("speed", 1.25)))
		if now == was:
			return
		if was == 0.0:
			host.call("sound", "door", z.transform * xf.origin, o.get("sound", 0.6))
		d["open"] = now
		at_.call(now * now * (3.0 - 2.0 * now)))
	z.doors.append(d)
	if o.has("no"):      # (whoever may not pass may knock)
		z.use(xf * Vector3(0, 1.25, 0.1 - back), o.get("knock", "knock"), func(_c: Dictionary) -> bool:
			host.call("sound", "knock", z.transform * xf.origin, 0.8)
			host.call("toast", (o["no"] as Array)[0], (o["no"] as Array)[1], 7.0)
			return true, {"reach": 2.4, "when": func() -> bool: return not bool(may.call()) and float(d["open"]) < 0.05, "id": "knock." + name, "name": o.get("name", "a door")})
	return d


## a case round a door or a window in a white wall, as this valley has them: the black field, broader at its foot than at its head, and over it two rows of beam ends under a
## stone. On a wall's face, x 0 its middle. o: spread, hood (false: none), key, y (its foot)
static func case(k: Kit, w: float, h: float, o := {}) -> void:
	var key: String = o.get("key", "m.black")
	var b: float = o.get("b", 0.34)
	var sp: float = o.get("spread", 0.22)
	var y0: float = o.get("y", 0.0)
	var hw := w * 0.5
	var d := 0.022
	var H := y0 + h + b * 0.75
	for s: float in [-1.0, 1.0]:
		k.face(key, PackedVector3Array([Vector3(s * hw, y0, d), Vector3(s * (hw + b + sp), y0, d), Vector3(s * (hw + b), H, d), Vector3(s * hw, H, d)]), Vector3.BACK)
		k.quad(key, Vector3(s * (hw + b + sp), y0, 0), Vector3(s * (hw + b + sp), y0, d), Vector3(s * (hw + b), H, d), Vector3(s * (hw + b), H, 0), Vector3(s, 0.1, 0))
	k.quad(key, Vector3(-hw, y0 + h, d), Vector3(hw, y0 + h, d), Vector3(hw, H, d), Vector3(-hw, H, d), Vector3.BACK)
	if y0 > 0.05:
		k.bx("m.hone", -hw - b - sp - 0.05, y0 - 0.10, 0.0, hw + b + sp + 0.05, y0, 0.12, 0.012, "n")
	if o.get("hood", true):
		eaves(k, hw + b + 0.10, H, o.get("deep", 0.42))


## two rows of beam ends under a slab, hw to either side of x 0, its foot at y
static func eaves(k: Kit, hw: float, y: float, d := 0.42, key := "m.lacr") -> void:
	if not k.has_part("beamend"):
		var p := k.part("beamend", 60.0)
		p.bx("m.verd", -0.055, -0.055, 0.0, 0.055, 0.055, 1.0, 0.0, "n")
		p.bx("m.gilt", -0.040, -0.040, 0.996, 0.040, 0.040, 1.006, 0.0, "n")
	for r in 2:
		var yy := y + 0.075 + 0.17 * r
		var dd := d * (0.55 + 0.33 * r)
		var n := maxi(3, roundi(2.0 * hw / 0.27))
		for j in n:
			k.put("beamend", Transform3D(Basis.IDENTITY.scaled(Vector3(1, 1, dd)), Vector3(-hw + 2.0 * hw * (j + 0.5) / n, yy, 0.0)))
		k.bx(key, -hw - 0.04, yy + 0.055, 0.0, hw + 0.04, yy + 0.115, dd + 0.03, 0.006, "n")
	k.bx("m.hone", -hw - 0.10, y + 0.36, 0.0, hw + 0.10, y + 0.42, d + 0.03, 0.010, "n")


# ------------------------------------------------------------------ cloth
## a hanging as large as one likes, its rod over it at y 0 (part + put). key: one of h.*; o: p, yaw, mat (what else its shader is told), n, rod ("" none), hem (true: a rod in it)
static func hanging(k: Kit, m: RefCounted, key: String, w: float, h: float, o := {}) -> void:
	var nm := "hg_%s_%d_%d" % [key, roundi(w * 100.0), roundi(h * 100.0)]
	if o.has("mat"):
		nm += "_%x" % (str(o["mat"]).hash() & 0xffff)
	var mk := LsMats.variant(m, key, nm, {"size": Vector2(w, h)}.merged(o.get("mat", {}), true))
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var rows: Array = []
		var n: int = o.get("n", clampi(ceili(h / 0.4), 6, 16))
		var mc := clampi(ceili(w / 0.22), 4, 40)
		var folds: float = o.get("folds", 0.0)
		for j in n + 1:
			var row := PackedVector3Array()
			for c in mc + 1:
				var u := float(c) / mc - 0.5
				row.append(Vector3(w * u, -h * j / n, 0.03 + 0.010 * sin(u * 9.0 + j * 0.4) + folds * sin(u * w * 14.0) * (0.35 + 0.65 * j / n)))
			rows.append(row)
		cloth(p, mk, rows)
		var rod: String = o.get("rod", "m.lack")
		if rod != "":
			for y: float in ([0.0, -h] if o.get("hem", true) else [0.0]):
				p.tube(rod, PackedVector3Array([Vector3(-w * 0.5 - 0.06, y, 0.03), Vector3(w * 0.5 + 0.06, y, 0.03)]), 0.016, 7, true)
				for s: float in [-1.0, 1.0]:
					p.ball("m.gilt", Vector3(s * (w * 0.5 + 0.072), y, 0.03), 0.026, 7)
	k.put(nm, k.at(o.get("p", Vector3.ZERO), o.get("yaw", 0.0)))


## a bar from a to b that may slope: w wide (level, across its way), h high (upright: a coping, a string along a stair)
static func slope(k: Kit, key: String, a: Vector3, b: Vector3, w: float, h: float, caps := true) -> void:
	var d := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
	var x := d.cross(Vector3.UP).normalized() * w * 0.5
	var u := Vector3(0, h * 0.5, 0)
	var l := (b - a).normalized()
	var up := x.normalized().cross(l).normalized()
	if up.y < 0.0:
		up = -up
	k.face(key, PackedVector3Array([a - x + u, b - x + u, b + x + u, a + x + u]), up)
	k.face(key, PackedVector3Array([a - x - u, b - x - u, b + x - u, a + x - u]), -up)
	k.face(key, PackedVector3Array([a + x - u, b + x - u, b + x + u, a + x + u]), x)
	k.face(key, PackedVector3Array([a - x - u, b - x - u, b - x + u, a - x + u]), -x)
	if caps:
		k.face(key, PackedVector3Array([a - x - u, a + x - u, a + x + u, a - x + u]), -d)
		k.face(key, PackedVector3Array([b - x - u, b + x - u, b + x + u, b - x + u]), d)


## the pleated valance under a beam: from x0 to x1 at height y, h deep, hung at z; its picture goes round every 0.836 h
static func valance(k: Kit, m: RefCounted, x0: float, x1: float, y: float, h: float, z: float) -> void:
	var L := x1 - x0
	var reps := maxf(1.0, roundf(L / (h * 0.80)))
	var nm := "hv_%d_%d" % [roundi(L * 100.0), roundi(h * 100.0)]
	var mk := LsMats.variant(m, "h.val", nm, {"size": Vector2(L, h), "figs": Vector2(reps, 1.0)})
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var n := maxi(12, int(L / 0.07))
		var rows: Array = []
		for r in 4:
			var t := r / 3.0
			var row := PackedVector3Array()
			for c in n + 1:
				var u := float(c) / n
				row.append(Vector3(L * (u - 0.5), -h * t, sin(u * reps * TAU * 4.0) * 0.014 * (0.35 + 0.9 * t)))
			rows.append(row)
		cloth(p, mk, rows)
	k.put(nm, k.at(Vector3((x0 + x1) * 0.5, y, z)))


## wind flags on a line from a to b that hangs through by `sag`; keys in turn
static func flags(k: Kit, a: Vector3, b: Vector3, sag: float, o := {}) -> void:
	var L := a.distance_to(b)
	var gap: float = o.get("gap", 0.62)
	var n := maxi(2, int(L / gap))
	var w: float = o.get("w", 0.46)
	var h: float = o.get("h", 0.40)
	var keys: Array = o.get("keys", ["h.saff", "h.white", "h.maro", "h.white"])
	var pts := PackedVector3Array()
	for j in n + 1:
		var t := float(j) / n
		pts.append(a.lerp(b, t) - Vector3(0, 4.0 * sag * t * (1.0 - t), 0))
	k.tube("m.rope", pts, 0.008, 4)
	for j in n:
		var key: String = keys[j % keys.size()]
		var nm := "flag_%s_%d" % [key, roundi(w * 100.0)]
		if not k.has_part(nm):
			var p := k.part(nm, 90.0)
			var rows: Array = []
			for r in 4:
				var row := PackedVector3Array()
				for c in 4:
					row.append(Vector3(w * (c / 3.0 - 0.5), -h * r / 3.0, 0.02 * sin(c * 2.0 + r)))
				rows.append(row)
			cloth(p, key, rows)
		var d := pts[j + 1] - pts[j]
		var x := d.normalized()
		var z := x.cross(Vector3.UP).normalized()
		k.put(nm, Transform3D(Basis(x, z.cross(x), z), (pts[j] + pts[j + 1]) * 0.5))


# ------------------------------------------------------------------ to sit on, to write at
## the turn (`k.at(p, yaw)`) that makes a thing's front (+z) look toward an azimuth: degrees from north, eastward. 0: north, -z; 90: east, +x; 180: south
static func face(az: float) -> float:
	return PI - deg_to_rad(az)


## one seat at each of a place's spots (`places()` of a builder: [x, y, z, azimuth]), and something solid under it. nm: a part's name; r: how broad it is solid, h: how high
static func seats(k: Kit, nm: String, at: Array, r := 0.17, h := 0.45) -> void:
	for q: Array in at:
		k.put(nm, k.at(Vector3(q[0], q[1], q[2]), face(q[3])))
		if h > 0.30:
			k.sol_cyl(Vector3(q[0], q[1], q[2]), r, h)


## a cushion (part): square, or round and high (what one sits on for an hour)
static func cushion(k: Kit, key := "c.maro", round := false) -> String:
	var nm := "cush_%s_%d" % [key, int(round)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 60.0)
	if round:
		p.lathe(key, PackedVector2Array([V(0.0, 0.0), V(0.17, 0.0), V(0.20, 0.03), V(0.205, 0.08), V(0.19, 0.13), V(0.10, 0.155), V(0.0, 0.150)]), 20)
	else:
		p.bx(key, -0.36, 0.0, -0.34, 0.36, 0.085, 0.34, 0.034)
		p.ball(key, Vector3(0, 0.083, 0), 0.016, 6, 0.5)
	return nm


## a low table (part): w by d, h high, of dark wood, its apron carved
static func low_table(k: Kit, w := 1.1, d := 0.5, h := 0.36, key := "m.maho") -> String:
	var nm := "ltab_%d_%d_%d_%s" % [roundi(w * 100.0), roundi(d * 100.0), roundi(h * 100.0), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 80.0)
	p.bx(key, -w * 0.5, h - 0.035, -d * 0.5, w * 0.5, h, d * 0.5, 0.008)
	var ap := minf(0.13, h * 0.38)
	for s: float in [-1.0, 1.0]:
		p.bx("m.carv", -w * 0.5 + 0.05, h - 0.035 - ap, minf(s * (d * 0.5 - 0.035), s * (d * 0.5 - 0.055)), w * 0.5 - 0.05, h - 0.035, maxf(s * (d * 0.5 - 0.035), s * (d * 0.5 - 0.055)), 0.0, "t")
		p.bx("m.carv", minf(s * (w * 0.5 - 0.035), s * (w * 0.5 - 0.055)), h - 0.035 - ap, -d * 0.5 + 0.05, maxf(s * (w * 0.5 - 0.035), s * (w * 0.5 - 0.055)), h - 0.035, d * 0.5 - 0.05, 0.0, "t")
		for q: float in [-1.0, 1.0]:
			p.bx(key, minf(s * (w * 0.5 - 0.02), s * (w * 0.5 - 0.075)), 0.0, minf(q * (d * 0.5 - 0.02), q * (d * 0.5 - 0.075)), maxf(s * (w * 0.5 - 0.02), s * (w * 0.5 - 0.075)), h - 0.035, maxf(q * (d * 0.5 - 0.02), q * (d * 0.5 - 0.075)), 0.008, "t")
	return nm


## a high table on trestles (part): w by d. o: key, top (key), h, shelf
static func table(k: Kit, w := 2.4, d := 0.9, o := {}) -> String:
	var key: String = o.get("key", "m.timb")
	var tk: String = o.get("top", key)
	var h: float = o.get("h", 0.76)
	var nm := "tab_%d_%d_%d_%s_%s" % [roundi(w * 100.0), roundi(d * 100.0), roundi(h * 100.0), key, tk]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var n := maxi(2, roundi(d / 0.24))
	for j in n:
		p.bx(tk, -w * 0.5, h - 0.055, -d * 0.5 + d * j / n + 0.002, w * 0.5, h, -d * 0.5 + d * (j + 1) / n - 0.002, 0.005)
	for s: float in [-1.0, 1.0]:
		var x := s * (w * 0.5 - minf(0.34, w * 0.16))
		p.bx(key, x - 0.045, h - 0.135, -d * 0.5 + 0.06, x + 0.045, h - 0.055, d * 0.5 - 0.06, 0.006, "t")
		p.bx(key, x - 0.05, 0.0, -d * 0.5 + 0.05, x + 0.05, 0.075, d * 0.5 - 0.05, 0.010)
		slab_leg(p, key, x, d, h - 0.135)
	p.bx(key, -w * 0.5 + minf(0.34, w * 0.16), 0.20, -0.025, w * 0.5 - minf(0.34, w * 0.16), 0.30, 0.025, 0.006)
	return nm


## (a trestle's upright, cut as an hourglass)
static func slab_leg(p: Kit, key: String, x: float, d: float, h: float) -> void:
	var a := d * 0.36
	var pl := PackedVector2Array()
	for j in 9:
		var t := -1.0 + 2.0 * j / 8.0
		pl.append(V(a * (0.42 + 0.58 * t * t), 0.075 + (h - 0.075) * (0.5 + 0.5 * t)))
	for j in 9:
		var t := 1.0 - 2.0 * j / 8.0
		pl.append(V(-a * (0.42 + 0.58 * t * t), 0.075 + (h - 0.075) * (0.5 + 0.5 * t)))
	p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, 0)))
	slab(p, key, pl, -0.032, 0.032)
	p.pop()


## a bench (part): l long
static func bench(k: Kit, l := 2.4, key := "m.timb", d := 0.34) -> String:
	var nm := "bench_%d_%s_%d" % [roundi(l * 100.0), key, roundi(d * 100.0)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 90.0)
	p.bx(key, -l * 0.5, 0.405, -d * 0.5, l * 0.5, 0.455, d * 0.5, 0.010)
	for s: float in [-1.0, 1.0]:
		var x := s * (l * 0.5 - minf(0.3, l * 0.16))
		slab_leg(p, key, x, d * 1.1, 0.405)
	p.bx(key, -l * 0.5 + 0.3, 0.17, -0.018, l * 0.5 - 0.3, 0.24, 0.018, 0.004)
	return nm


## a stool (part), a chair (part)
static func stool(k: Kit, key := "m.timb") -> String:
	var nm := "stool_%s" % key
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 60.0)
	p.lathe(key, PackedVector2Array([V(0.0, 0.40), V(0.15, 0.40), V(0.17, 0.415), V(0.17, 0.44), V(0.155, 0.455), V(0.0, 0.450)]), 20)
	for j in 3:
		var a := TAU * j / 3.0
		p.tube(key, PackedVector3Array([Vector3(cos(a) * 0.20, 0, sin(a) * 0.20), Vector3(cos(a) * 0.10, 0.41, sin(a) * 0.10)]), PackedFloat32Array([0.018, 0.022]), 7)
	p.lathe(key, PackedVector2Array([V(0.150, 0.150), V(0.163, 0.158), V(0.150, 0.166), V(0.142, 0.158), V(0.150, 0.150)]), 18)
	return nm


static func chair(k: Kit, key := "m.maho", seat := "c.maro") -> String:
	var nm := "chair_%s_%s" % [key, seat]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 70.0)
	for s: float in [-1.0, 1.0]:
		p.tube(key, PackedVector3Array([Vector3(s * 0.235, 0, -0.24), Vector3(s * 0.23, 0.45, -0.22), Vector3(s * 0.21, 1.06, -0.29)]), 0.021, 7, true)
		p.tube(key, PackedVector3Array([Vector3(s * 0.245, 0, 0.23), Vector3(s * 0.24, 0.66, 0.22)]), 0.020, 7, true)
		p.tube(key, Kit.bend(PackedVector3Array([Vector3(s * 0.225, 0.70, -0.245), Vector3(s * 0.25, 0.69, 0.10), Vector3(s * 0.245, 0.655, 0.25)]), 0.08, 3), 0.018, 7, true)
		p.tube(key, PackedVector3Array([Vector3(s * 0.235, 0.16, -0.24), Vector3(s * 0.245, 0.16, 0.23)]), 0.012, 6)
	p.bx(key, -0.255, 0.405, -0.25, 0.255, 0.445, 0.25, 0.010)
	if seat != "":
		p.bx(seat, -0.225, 0.445, -0.215, 0.225, 0.485, 0.225, 0.016)
	p.bx(key, -0.215, 0.98, -0.300, 0.215, 1.07, -0.268, 0.010)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.115), Vector3(0, 0.735, -0.250)))
	p.push(k.at(Vector3(0, 0.02, 0)))
	wheel(p, 0.13, {"key": key, "d": 0.024, "both": true, "glass": false, "lobes": false})
	p.pop()
	p.bx(key, -0.012, -0.25, -0.010, 0.012, -0.10, 0.012, 0.0, "tb")
	p.bx(key, -0.012, 0.14, -0.010, 0.012, 0.26, 0.012, 0.0, "tb")
	p.pop()
	return nm


# ------------------------------------------------------------------ books
const WRAPS := ["c.saff", "c.maro", "c.saff", "c.wool", "c.maro", "c.saff", "c.grey", "c.maro"]

## the end of a wrapped book as one sees it in a rack (part): boards, cloth, the tongue of silk that says what it is. Its middle at the origin, its end at z 0, going back
static func pecha(k: Kit, w := 0.15, h := 0.11, key := "c.saff", l := 0.52) -> String:
	var nm := "pecha_%d_%d_%s_%d" % [roundi(w * 100.0), roundi(h * 100.0), key, roundi(l * 100.0)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 46.0)
	p.bx(key, -w * 0.5, -h * 0.5, -l, w * 0.5, h * 0.5, 0.0, minf(h, w) * 0.14, "n")
	for s: float in [-1.0, 1.0]:
		p.bx("m.beam", -w * 0.5 - 0.004, s * (h * 0.5 - 0.004) - 0.008, -l, w * 0.5 + 0.004, s * (h * 0.5 - 0.004) + 0.008, 0.006, 0.0, "n")
	p.quad("c.white", Vector3(-w * 0.17, -h * 0.62, 0.012), Vector3(w * 0.17, -h * 0.62, 0.012), Vector3(w * 0.17, h * 0.30, 0.004), Vector3(-w * 0.17, h * 0.30, 0.004), Vector3.BACK)
	p.quad("m.gilt", Vector3(-w * 0.10, -h * 0.10, 0.0085), Vector3(w * 0.10, -h * 0.10, 0.0085), Vector3(w * 0.10, h * 0.12, 0.0068), Vector3(-w * 0.10, h * 0.12, 0.0068), Vector3.BACK)
	p.bx("c.maro" if key != "c.maro" else "c.saff", -w * 0.5 - 0.003, -h * 0.5 - 0.003, -0.10, w * 0.5 + 0.003, h * 0.5 + 0.003, -0.075, 0.006)
	return nm


## a rack of pigeonholes with wrapped books in them, on a wall: w wide, h high, d deep; o: cell [w, h], key, seed, gaps (0..1: how many are empty), base (a closed foot so high), top
static func pecha_rack(k: Kit, w: float, h: float, o := {}) -> void:
	var d: float = o.get("d", 0.50)
	var key: String = o.get("key", "m.lacr")
	var base: float = o.get("base", 0.30)
	var cell: Array = o.get("cell", [0.42, 0.29])
	var nx := maxi(1, roundi((w - 0.06) / float(cell[0])))
	var ny := maxi(1, roundi((h - base - 0.10) / float(cell[1])))
	var cw := (w - 0.06) / nx
	var ch := (h - base - 0.10) / ny
	var R := RandomNumberGenerator.new()
	R.seed = int(o.get("seed", 1)) * 7919 + nx * 31 + ny
	k.bx(key, -w * 0.5, 0.0, 0.0, w * 0.5, base, d + 0.03, 0.008, "nb")
	k.bx("m.gilt", -w * 0.5 + 0.03, base * 0.30, d + 0.028, w * 0.5 - 0.03, base * 0.36, d + 0.034, 0.0, "n")
	k.quad("m.beamd", Vector3(-w * 0.5, base, 0.006), Vector3(w * 0.5, base, 0.006), Vector3(w * 0.5, h, 0.006), Vector3(-w * 0.5, h, 0.006), Vector3.BACK)
	for i in nx + 1:
		var x := -w * 0.5 + 0.03 + cw * i
		k.bx(key, x - 0.016, base, 0.0, x + 0.016, h - 0.06, d, 0.004, "nbt")
	for j in ny + 1:
		var y := base + 0.02 + ch * j
		k.bx(key, -w * 0.5, y - 0.013, 0.0, w * 0.5, y + 0.013, d - 0.006, 0.004, "n")
	k.bx(key, -w * 0.5 - 0.05, h - 0.06, 0.0, w * 0.5 + 0.05, h, d + 0.05, 0.010, "n")
	k.bx("m.gilt", -w * 0.5 - 0.05, h - 0.040, d + 0.049, w * 0.5 + 0.05, h - 0.024, d + 0.056, 0.0, "n")
	var gaps: float = o.get("gaps", 0.06)
	for j in ny:
		for i in nx:
			if R.randf() < gaps:
				continue
			var n := R.randi_range(2, 3) if cw > 0.34 else 2 if cw > 0.26 else 1
			var bw := (cw - 0.05) / n
			var x0 := -w * 0.5 + 0.03 + cw * i + 0.025
			for q in n:
				if n > 1 and R.randf() < gaps * 0.7:
					continue
				var bh := snappedf(clampf(ch * R.randf_range(0.42, 0.74), 0.06, ch - 0.05), 0.03)
				var ww := snappedf(minf(bw - 0.012, 0.19), 0.02)
				k.put(pecha(k, ww, bh, WRAPS[R.randi() % WRAPS.size()], snappedf(d - 0.08, 0.02)), Transform3D(Basis(Vector3.UP, R.randf_range(-0.05, 0.05)), Vector3(x0 + bw * (q + 0.5), base + 0.036 + ch * j + bh * 0.5, d - 0.03 - R.randf_range(0.0, 0.05))))
	if o.get("solid", true):
		k.sol_box(-w * 0.5, 0.0, 0.0, w * 0.5, h, d)


## a case of bound books, on a wall: the shelves are drawn, the backs are a picture. o: d, key, books (key), base
static func bookcase(k: Kit, w: float, h: float, o := {}) -> void:
	var d: float = o.get("d", 0.34)
	var key: String = o.get("key", "m.maho")
	var base: float = o.get("base", 0.14)
	var n := maxi(1, roundi((h - base - 0.12) / 0.40))
	var ch := (h - base - 0.12) / n
	k.bx(key, -w * 0.5, 0.0, 0.0, w * 0.5, base, d, 0.006, "nb")
	for s: float in [-1.0, 1.0]:
		k.bx(key, minf(s * w * 0.5, s * (w * 0.5 - 0.035)), base, 0.0, maxf(s * w * 0.5, s * (w * 0.5 - 0.035)), h, d, 0.005, "nb")
	var m := maxi(1, roundi(w / 1.2))
	for i in range(1, m):
		var x := -w * 0.5 + w * i / m
		k.bx(key, x - 0.016, base, 0.0, x + 0.016, h - 0.12, d - 0.006, 0.003, "nbt")
	for j in n + 1:
		var y := base + ch * j
		k.bx(key, -w * 0.5 + 0.03, y - 0.014, 0.0, w * 0.5 - 0.03, y + 0.014, d - 0.004, 0.003, "new")
	k.bx(key, -w * 0.5 - 0.04, h - 0.12, 0.0, w * 0.5 + 0.04, h, d + 0.045, 0.012, "n")
	for j in n:      # (the picture has four shelves of books, 0.4 m each: a row of them goes on every shelf)
		var y := base + ch * j + 0.014
		var row := (j * 3 + int(o.get("seed", 0))) % 4
		var x0 := -w * 0.5 + 0.035
		var x1 := w * 0.5 - 0.035
		var u0 := 0.37 * j + 0.21 * float(o.get("seed", 0))
		var top := y + minf(ch - 0.07, 0.34)
		Mason.q4(k, str(o.get("books", "m.books")), [Vector3(x0, y, d - 0.07), Vector3(x1, y, d - 0.07), Vector3(x1, top, d - 0.07), Vector3(x0, top, d - 0.07)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK],
			[Vector2(u0, 0.4 * row + 0.385), Vector2(u0 + x1 - x0, 0.4 * row + 0.385), Vector2(u0 + x1 - x0, 0.4 * row + 0.045), Vector2(u0, 0.4 * row + 0.045)])
		k.quad("m.beamd", Vector3(x0, top, 0.004), Vector3(x1, top, 0.004), Vector3(x1, y + ch, 0.004), Vector3(x0, y + ch, 0.004), Vector3.BACK)
		k.quad("m.parch", Vector3(x0, top, 0.02), Vector3(x1, top, 0.02), Vector3(x1, top, d - 0.07), Vector3(x0, top, d - 0.07), Vector3.UP)
	if o.get("solid", true):
		k.sol_box(-w * 0.5, 0.0, 0.0, w * 0.5, h, d)


## an open book of loose leaves on its cloth, as it lies on a low table (part)
static func open_leaves(k: Kit) -> String:
	if k.has_part("oleaves"):
		return "oleaves"
	var p := k.part("oleaves", 40.0)
	p.bx("c.saff", -0.34, 0.0, -0.17, 0.34, 0.006, 0.17, 0.002)
	p.bx("m.parch", -0.27, 0.006, -0.12, 0.27, 0.026, -0.015, 0.002)
	p.bx("m.parch", -0.265, 0.006, 0.015, 0.275, 0.018, 0.118, 0.002)
	p.panel("page.f", Vector3(-0.27, 0.0268, -0.015), Vector3(0.27, 0.0268, -0.015), Vector3(0.27, 0.0268, -0.12), Vector3(-0.27, 0.0268, -0.12), Vector3.UP)
	p.panel("page.f", Vector3(-0.265, 0.0188, 0.118), Vector3(0.275, 0.0188, 0.118), Vector3(0.275, 0.0188, 0.015), Vector3(-0.265, 0.0188, 0.015), Vector3.UP)
	return "oleaves"


## a bound book lying open (part)
static func open_book(k: Kit) -> String:
	if k.has_part("obook"):
		return "obook"
	var p := k.part("obook", 40.0)
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		for r in 2:
			var row := PackedVector3Array()
			for c in 7:
				var t := c / 6.0
				row.append(Vector3(s * 0.20 * t, 0.012 + 0.030 * sin(PI * pow(t, 0.55)) * (1.0 - 0.6 * t), -0.14 + 0.28 * r))
			rows.append(row)
		p.sheet("m.parch", rows, false, s)
		p.bx("m.maho", minf(0.0, s * 0.215), 0.0, -0.152, maxf(0.0, s * 0.215), 0.010, 0.152, 0.002)
		p.panel("page.h", Vector3(minf(s * 0.03, s * 0.19), 0.0375, 0.125), Vector3(maxf(s * 0.03, s * 0.19), 0.0375, 0.125), Vector3(maxf(s * 0.03, s * 0.19), 0.0375, -0.125), Vector3(minf(s * 0.03, s * 0.19), 0.0375, -0.125), Vector3.UP)
	return "obook"


# ------------------------------------------------------------------ things that turn
const DRUM := 0.2546                   # a prayer wheel's radius: once round it is once round its picture

## a row of prayer wheels in the posts of a gallery: xs: where each stands (Transform3D: its foot, +z toward whoever walks by). A hand sets one going ([E]), and whoever
## walks past with a hand out sets the next. They go round with the sun. o: h (the axle's foot over the floor), prompt
static func prayer_wheels(z: Variant, k: Kit, name: String, xs: Array, o := {}) -> void:
	var y: float = o.get("y", 0.72)
	var q := Kit.new()
	drum(q)
	var host: Node = z.host
	var tmp: Node3D = z.mover(name + "Src", q, Transform3D.IDENTITY)
	var meshes: Array = []
	for c: Node in tmp.get_children():
		if c is MeshInstance3D:
			meshes.append(c)
	var mms: Array = []
	for mi: MeshInstance3D in meshes:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mi.mesh
		mm.instance_count = xs.size()
		var n := MultiMeshInstance3D.new()
		n.name = "%s_%s" % [name, mi.name]
		n.multimesh = mm
		n.layers = z.layers()
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		n.material_override = mi.material_override
		n.set_meta("moves", true)
		z.add_child(n)
		mms.append(mm)
	var turn := PackedFloat32Array()
	var spin := PackedFloat32Array()
	turn.resize(xs.size())
	spin.resize(xs.size())
	var place := func(j: int) -> void:
		for mm: MultiMesh in mms:
			mm.set_instance_transform(j, (xs[j] as Transform3D) * Transform3D(Basis(Vector3.UP, -turn[j]), Vector3(0, y, 0)))
	for j in xs.size():
		turn[j] = 1.7 * j
		place.call(j)
	tmp.queue_free()
	if not k.has_part("pw_axle"):
		var p := k.part("pw_axle", 60.0)
		p.tube("m.iron", PackedVector3Array([Vector3(0, y - 0.12, 0), Vector3(0, y + 1.02, 0)]), 0.014, 6)
	for x: Transform3D in xs:
		k.put("pw_axle", x)
	z.tick(func(dt: float) -> void:
		for j in xs.size():
			if spin[j] > 0.001:
				spin[j] = maxf(0.0, spin[j] - dt * (0.16 + 0.10 * spin[j]))
				turn[j] = fposmod(turn[j] + spin[j] * dt, TAU)
				place.call(j))
	z.set_meta("wheels_" + name, func(j: int, w := 5.0) -> void: spin[j] = maxf(spin[j], w))
	var by: Dictionary = z.get_meta("lines", {})      # (what is drawn round when one looks at it: the wheel as it stands at that moment)
	for j in xs.size():
		by["%s#%d" % [name, j]] = func() -> Array: return mms.map(func(mm: MultiMesh) -> Array: return [mm.mesh, z.global_transform * mm.get_instance_transform(j)])
	z.set_meta("lines", by)
	for j in xs.size():
		if o.get("use", true):
			z.use((xs[j] as Transform3D) * Vector3(0, y + 0.42, DRUM), o.get("prompt", "turn the wheel"), func(_c: Dictionary) -> bool:
				spin[j] = 5.5
				host.call("sound", "wheel", z.transform * (xs[j] as Transform3D).origin, 0.5)
				var f: Callable = o.get("then", Callable())
				if f.is_valid():
					f.call(j)
				return true, {"reach": 1.7, "id": "%s#%d" % [name, j], "name": "a prayer wheel", "boxes": [[xs[j].origin.x - DRUM, y, xs[j].origin.z - DRUM, xs[j].origin.x + DRUM, y + 0.86, xs[j].origin.z + DRUM]]})


static func drum(q: Kit, r := DRUM, h := 0.834, key := "m.wheel") -> void:
	q.lathe(key, PackedVector2Array([V(r, 0.0), V(r, h)]), 32)
	for e: Array in [[0.0, -1.0], [h, 1.0]]:
		var y: float = e[0]
		var s: float = e[1]
		var pr := PackedVector2Array([V(r * 0.99, y - s * 0.03), V(r * 1.07, y - s * 0.02), V(r * 1.09, y), V(r * 1.03, y + s * 0.025), V(r * 0.62, y + s * 0.055), V(r * 0.24, y + s * 0.085), V(0.0, y + s * 0.09)])
		if s < 0.0:
			pr.reverse()
		q.lathe("m.gilt", pr, 32)
	q.lathe("m.gilt", PackedVector2Array([V(r * 1.0, h * 0.5 - 0.012), V(r * 1.02, h * 0.5), V(r * 1.0, h * 0.5 + 0.012)]), 32)


## a great bell, hung from the origin: r its mouth, h high (its shoulder to its lip)
static func bell(k: Kit, r: float, h: float, key := "m.brz2") -> void:
	var w := r * 0.09
	k.lathe(key, PackedVector2Array([V(0.0, 0.0), V(r * 0.42, -h * 0.02), V(r * 0.62, -h * 0.08), V(r * 0.72, -h * 0.20), V(r * 0.78, -h * 0.50), V(r * 0.86, -h * 0.80), V(r * 1.0, -h * 0.97), V(r * 1.0, -h), V(r * 1.0, -h), V(r * 1.0 - w, -h), V(r * 0.80, -h * 0.80), V(r * 0.70, -h * 0.30), V(0.0, -h * 0.12)]), 40)
	for y: float in [0.20, 0.24, 0.62, 0.66, 0.86]:
		var rr := r * (0.725 + 0.12 * smoothstep(0.2, 0.86, y))
		k.lathe("m.gilt", PackedVector2Array([V(rr, -h * y - 0.012), V(rr + 0.014, -h * y), V(rr, -h * y + 0.012)]), 40)
	k.tube("m.iron", PackedVector3Array([Vector3(0, -0.02, 0), Vector3(-r * 0.12, h * 0.07, 0), Vector3(0, h * 0.15, 0), Vector3(r * 0.12, h * 0.07, 0), Vector3(0, -0.02, 0)]), r * 0.045, 7)


# ------------------------------------------------------------------ what is written
## a door's tablet: the hall's name and its line in the Order's seal script, under the sigil (krator/kscript_plaques.gd; never English). On what faces +z, its middle at p
static func tablet(k: Kit, m: RefCounted, p: Vector3, w: float, title: String, line := "", yaw := 0.0) -> void:
	var key := "sg.%x" % ((title + "|" + line).hash() & 0xffffffff)
	if not (m.get("added") as Dictionary).has(key):
		m.call("add", key, {"mat": Script_.order_sign_mat(title, line), "gi": Color(0.16, 0.10, 0.08)})
	else:
		LsMats.again(m, key)
	var mt := (m.get("added") as Dictionary)[key]["mat"] as StandardMaterial3D
	var sz := mt.albedo_texture.get_size() if mt != null and mt.albedo_texture != null else Vector2(512, 256)
	var h := w * sz.y / sz.x
	k.push(k.at(p, yaw))
	k.bx("m.lack", -w * 0.5 - 0.03, -h * 0.5 - 0.03, 0.0, w * 0.5 + 0.03, h * 0.5 + 0.03, 0.030, 0.008, "n")
	k.panel(key, Vector3(-w * 0.5, -h * 0.5, 0.0315), Vector3(w * 0.5, -h * 0.5, 0.0315), Vector3(w * 0.5, h * 0.5, 0.0315), Vector3(-w * 0.5, h * 0.5, 0.0315), Vector3.BACK)
	k.pop()


# ------------------------------------------------------------------ vessels
## a jar (part): r, h; o: lid
static func jar(k: Kit, r := 0.24, h := 0.62, key := "m.pot", lid := true) -> String:
	var nm := "jar_%d_%d_%s_%d" % [roundi(r * 100.0), roundi(h * 100.0), key, int(lid)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 70.0)
	p.lathe(key, PackedVector2Array([V(0, 0), V(r * 0.62, 0), V(r * 0.70, h * 0.05), V(r * 0.96, h * 0.38), V(r, h * 0.55), V(r * 0.90, h * 0.76), V(r * 0.62, h * 0.90), V(r * 0.60, h * 0.95), V(r * 0.70, h), V(r * 0.70, h), V(r * 0.60, h), V(r * 0.54, h * 0.92)]), 24)
	if lid:
		p.lathe("m.timb", PackedVector2Array([V(0.0, h * 1.0 - 0.005), V(r * 0.72, h * 1.0), V(r * 0.74, h + 0.018), V(r * 0.20, h + 0.030), V(r * 0.14, h + 0.055), V(0, h + 0.058)]), 20)
	return nm


## a basket (part)
static func basket(k: Kit, r := 0.28, h := 0.40, key := "m.reed") -> String:
	var nm := "bask_%d_%d" % [roundi(r * 100.0), roundi(h * 100.0)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 60.0)
	p.lathe(key, PackedVector2Array([V(0, 0), V(r * 0.72, 0), V(r * 0.80, h * 0.10), V(r, h), V(r, h), V(r * 0.95, h), V(r * 0.76, h * 0.12), V(0, h * 0.08)]), 20)
	p.tube("m.rope", circle(r * 0.985, h, 20), 0.014, 5)
	return nm


## a chest with a wheel for a lock (part), shut
static func chest(k: Kit, w := 1.1, d := 0.55, h := 0.55, key := "m.lacr") -> String:
	var nm := "chest_%d_%d_%d_%s" % [roundi(w * 100.0), roundi(d * 100.0), roundi(h * 100.0), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 70.0)
	p.bx(key, -w * 0.5, 0.05, -d * 0.5, w * 0.5, h * 0.72, d * 0.5, 0.008)
	p.bx(key, -w * 0.5 - 0.012, h * 0.72, -d * 0.5 - 0.012, w * 0.5 + 0.012, h, d * 0.5 + 0.012, 0.02)
	for s: float in [-1.0, 1.0]:
		p.bx("m.brass", minf(s * w * 0.32, s * (w * 0.32 + 0.05)), 0.05, -d * 0.5 - 0.016, maxf(s * w * 0.32, s * (w * 0.32 + 0.05)), h + 0.004, d * 0.5 + 0.016, 0.003, "b")
		p.bx(key, minf(s * (w * 0.5 - 0.10), s * w * 0.5), 0.0, -d * 0.5, maxf(s * (w * 0.5 - 0.10), s * w * 0.5), 0.05, d * 0.5, 0.004, "t")
	p.push(k.at(Vector3(0, h * 0.66, d * 0.5 + 0.004)))
	wheel(p, 0.075, {"key": "m.brass", "d": 0.022, "glass": false, "lobes": false})
	p.pop()
	return nm


## a packing case of boards on two runners (part): w along x
static func crate(k: Kit, w := 0.9, d := 0.6, h := 0.6, key := "m.pale") -> String:
	var nm := "crate_%d_%d_%d_%s" % [roundi(w * 100.0), roundi(d * 100.0), roundi(h * 100.0), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 70.0)
	for s: float in [-1.0, 1.0]:
		p.bx(key, s * w * 0.32 - 0.04, 0.0, -d * 0.5, s * w * 0.32 + 0.04, 0.05, d * 0.5, 0.004)
	var n := maxi(2, roundi((h - 0.05) / 0.16))
	for j in n:
		var y0 := 0.05 + (h - 0.05) * j / n
		p.bx(key, -w * 0.5 + 0.018, y0 + 0.003, -d * 0.5 + 0.018, w * 0.5 - 0.018, 0.05 + (h - 0.05) * (j + 1) / n - 0.003, d * 0.5 - 0.018, 0.004)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			p.bx(key, minf(sx * w * 0.5, sx * (w * 0.5 - 0.07)), 0.05, minf(sz * d * 0.5, sz * (d * 0.5 - 0.02)), maxf(sx * w * 0.5, sx * (w * 0.5 - 0.07)), h, maxf(sz * d * 0.5, sz * (d * 0.5 - 0.02)), 0.004)
			p.bx(key, minf(sx * w * 0.5, sx * (w * 0.5 - 0.02)), 0.05, minf(sz * d * 0.5, sz * (d * 0.5 - 0.07)), maxf(sx * w * 0.5, sx * (w * 0.5 - 0.02)), h, maxf(sz * d * 0.5, sz * (d * 0.5 - 0.07)), 0.004)
	return nm


## what somebody carries on their back over a pass (part): a sack, a rolled blanket across it, two straps
static func pack(k: Kit, key := "c.wool", roll := "c.maro") -> String:
	var nm := "pack_%s_%s" % [key, roll]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 60.0)
	var rows: Array = []
	for q: Array in [[0.0, 0.15, 0.10], [0.03, 0.19, 0.14], [0.18, 0.21, 0.165], [0.34, 0.19, 0.15], [0.45, 0.13, 0.10], [0.49, 0.05, 0.045]]:
		var row := PackedVector3Array()
		for j in 16:
			var a := TAU * j / 16.0
			row.append(Vector3(cos(a) * float(q[1]) * (1.0 + 0.04 * sin(a * 3.0 + float(q[0]) * 9.0)), q[0], sin(a) * float(q[2])))
		rows.append(row)
	p.sheet(key, rows, true, -1.0, false, true)
	p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0.555, -0.01)))
	p.lathe_z(roll, Vector3(0, 0, -0.26), 0.085, 0.52, 16, true)
	p.pop()
	for s: float in [-1.0, 1.0]:
		p.tube("m.rope", Kit.bend(PackedVector3Array([Vector3(s * 0.10, 0.64, 0.02), Vector3(s * 0.12, 0.44, 0.17), Vector3(s * 0.12, 0.05, 0.15)]), 0.05, 3), 0.011, 5)
	return nm


## an overshoe of felt (part): its heel at the origin, its toe along +z
static func overshoe(k: Kit, key := "c.felt") -> String:
	var nm := "oshoe_%s" % key
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 34.0)
	var rows: Array = []
	for q: Array in [[0.0, 0.020, 0.075], [0.02, 0.046, 0.090], [0.09, 0.052, 0.080], [0.17, 0.062, 0.070], [0.25, 0.058, 0.055], [0.30, 0.040, 0.035], [0.32, 0.012, 0.020]]:
		var row := PackedVector3Array()
		for j in 10:
			var a := TAU * j / 10.0
			row.append(Vector3(cos(a) * float(q[1]), maxf(0.0, float(q[2]) * (0.5 + 0.5 * sin(a))), q[0]))
		rows.append(row)
	p.sheet(key, rows, true, -1.0, true, true)
	return nm


## a basin of still water, round: r inside, its rim at h, the water a hand below. key: its stone
static func basin(k: Kit, c: Vector3, r: float, h: float, key := "m.hone", o := {}) -> void:
	k.push(k.at(c))
	var w: float = o.get("w", 0.16)
	k.lathe(key, PackedVector2Array([V(r * 0.70, 0.0), V(r * 0.74, h * 0.10), V(r * 0.86, h * 0.45), V(r + w, h * 0.88), V(r + w, h), V(r + w, h), V(r, h), V(r, h), V(r * 0.97, h - 0.16), V(r * 0.70, h - 0.24), V(0.0, h - 0.27)]), clampi(int(r * 40.0), 28, 72))
	k.flat("water", Kit.scaled(_disc(r * 0.985, 40), 1.0), h - float(o.get("low", 0.07)), true)
	k.pop()
	k.sol_cyl(c, r + w, h)


static func _disc(r: float, n: int) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in n:
		p.append(V(cos(TAU * j / n), sin(TAU * j / n)) * r)
	return p


# ------------------------------------------------------------------ a room's edges
## the foot and the head of a wall along a run (Mason's), so that nothing meets anything in a bare line: a skirting, a rail, a cornice. prof: points (out, up)
static func mould(k: Kit, key: String, run: Mason.Run, y: float, prof: PackedVector2Array, gaps := [], s0 := 0.0, s1 := -1.0) -> void:
	if s1 < 0.0:
		s1 = run.L
	var ends: Array = [Vector2(s0, s1)]
	for g: Vector2 in gaps:
		var nx: Array = []
		for e: Vector2 in ends:
			if g.y <= e.x or g.x >= e.y:
				nx.append(e)
				continue
			if g.x > e.x + 0.01:
				nx.append(Vector2(e.x, g.x))
			if g.y < e.y - 0.01:
				nx.append(Vector2(g.y, e.y))
		ends = nx
	for e: Vector2 in ends:
		var m := 1 if run.ds > 1e8 else maxi(1, ceili((e.y - e.x) / run.ds))
		var acc := 0.0
		for q in prof.size() - 1:
			var a := prof[q]
			var b := prof[q + 1]
			var l := a.distance_to(b)
			if l < 1e-5:
				continue
			var up := Vector2(b.y - a.y, -(b.x - a.x)).normalized()      # (out, up): the solid lies to the left of the way from foot to head
			for j in m:
				var x0 := lerpf(e.x, e.y, float(j) / m)
				var x1 := lerpf(e.x, e.y, float(j + 1) / m)
				var n0 := run.n(x0) * up.x + Vector3(0, up.y, 0)
				var n1 := run.n(x1) * up.x + Vector3(0, up.y, 0)
				Mason.q4(k, key, [run.p(x0, y + a.y, -a.x), run.p(x1, y + a.y, -a.x), run.p(x1, y + b.y, -b.x), run.p(x0, y + b.y, -b.x)], [n0, n1, n1, n0], [Vector2(x0, -acc), Vector2(x1, -acc), Vector2(x1, -acc - l), Vector2(x0, -acc - l)])
			acc += l
		for en in 2:      # its two ends
			var x := e.x if en == 0 else e.y
			var f := PackedVector3Array([run.p(x, y + prof[0].y, 0.0)])
			for p: Vector2 in prof:
				f.append(run.p(x, y + p.y, -p.x))
			f.append(run.p(x, y + prof[prof.size() - 1].y, 0.0))
			k.face(key, f, run.t(x) * (-1.0 if en == 0 else 1.0))


## a flat band laid on a wall along a run, from y0 to y1, d proud of it: a dado, a frieze. UV in metres, v from its own head, so that a picture stands on it whole. o: u0
static func strip(k: Kit, key: String, run: Mason.Run, y0: float, y1: float, d: float, gaps := [], s0 := 0.0, s1 := -1.0, o := {}) -> void:
	var ends: Array = [Vector2(s0, run.L if s1 < 0.0 else s1)]
	for g: Vector2 in gaps:
		var nx: Array = []
		for e: Vector2 in ends:
			if g.y <= e.x or g.x >= e.y:
				nx.append(e)
				continue
			if g.x > e.x + 0.01:
				nx.append(Vector2(e.x, g.x))
			if g.y < e.y - 0.01:
				nx.append(Vector2(g.y, e.y))
		ends = nx
	var way := 1.0 if Vector3.UP.cross(run.n(0.0)).dot(run.t(0.0)) > 0.0 else -1.0
	var u0: float = o.get("u0", 0.0)
	for e: Vector2 in ends:
		var m := 1 if run.ds > 1e8 else maxi(1, ceili((e.y - e.x) / run.ds))
		for j in m:
			var x0 := lerpf(e.x, e.y, float(j) / m)
			var x1 := lerpf(e.x, e.y, float(j + 1) / m)
			var n0 := run.n(x0)
			var n1 := run.n(x1)
			Mason.q4(k, key, [run.p(x0, y0, -d), run.p(x1, y0, -d), run.p(x1, y1, -d), run.p(x0, y1, -d)], [n0, n1, n1, n0], [V(u0 + x0 * way, y1 - y0), V(u0 + x1 * way, y1 - y0), V(u0 + x1 * way, 0), V(u0 + x0 * way, 0)])
			for y: float in [y0, y1]:
				k.quad(key, run.p(x0, y, -d), run.p(x1, y, -d), run.p(x1, y, 0.0), run.p(x0, y, 0.0), Vector3.UP if y == y1 else Vector3.DOWN)
		for x: float in [e.x, e.y]:
			k.quad(key, run.p(x, y0, -d), run.p(x, y1, -d), run.p(x, y1, 0.0), run.p(x, y0, 0.0), run.t(x) * (1.0 if x == e.y else -1.0))


static func skirting(h := 0.30, d := 0.06) -> PackedVector2Array:
	return PackedVector2Array([V(d, 0.0), V(d, h * 0.72), V(d * 0.6, h * 0.80), V(d * 0.6, h * 0.94), V(0.0, h)])


static func rail(h := 0.12, d := 0.05) -> PackedVector2Array:
	return PackedVector2Array([V(0.0, 0.0), V(d * 0.6, h * 0.12), V(d, h * 0.30), V(d, h * 0.70), V(d * 0.6, h * 0.88), V(0.0, h)])


static func cornice(h := 0.40, d := 0.28) -> PackedVector2Array:
	return PackedVector2Array([V(0.0, 0.0), V(d * 0.16, h * 0.04), V(d * 0.16, h * 0.20), V(d * 0.34, h * 0.30), V(d * 0.62, h * 0.52), V(d * 0.86, h * 0.62), V(d, h * 0.66), V(d, h * 0.94), V(d * 0.94, h), V(0.0, h)])


## a rug: a picture laid on the floor, w along x, d along z, its edges bound
static func rug(k: Kit, p: Vector3, w: float, d: float, yaw := 0.0, key := "m.rug") -> void:
	k.push(k.at(p, yaw))
	pic(k, key, Vector3(-w * 0.5, 0.012, d * 0.5), Vector3(w * 0.5, 0.012, d * 0.5), Vector3(w * 0.5, 0.012, -d * 0.5), Vector3(-w * 0.5, 0.012, -d * 0.5), Vector3.UP)
	k.bx("c.maro", -w * 0.5 - 0.012, 0.0, -d * 0.5 - 0.012, w * 0.5 + 0.012, 0.0105, d * 0.5 + 0.012, 0.004, "b")
	k.pop()
