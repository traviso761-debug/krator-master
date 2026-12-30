extends RefCounted
## THE ARMS OF THE HOUSE (PLAN.md, sections 2 and 4): Persian, Mughal and Tibetan steel, black lacquer, dirty gilt, violet silk. No blade of any other country.
## Each is a part and gives its name: it lies flat against z 0 as it would hang on a wall, its middle at the origin, its length along +x (the hilt at -x, the
## point at +x), and faces +z. `dummy` and `harness` stand on y 0; `rack` and `stand` are furniture (no parts) with such things on their pegs, and the ninth
## place empty. Every thorn in the house (caltrops, dart heads, the pins of turbans) is black and comes from below: `quill`.
## They use the keys of bn_mats.gd only: whoever draws them needs no table of his own.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


# ------------------------------------------------------------------ the smith's tools
## a smooth line through some points, n of them on it
static func curve(pts: Array, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	var m := pts.size() - 1
	for i in n:
		var t := float(i) / (n - 1) * m
		var j := mini(int(t), m - 1)
		out.append((pts[j] as Vector2).cubic_interpolate(pts[j + 1], pts[maxi(j - 1, 0)], pts[mini(j + 2, m)], t - j))
	return out


## a stretch of a line, from t0 to t1 of it
static func cut(mid: PackedVector2Array, t0: float, t1: float, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var t := lerpf(t0, t1, float(i) / (n - 1)) * (mid.size() - 1)
		var j := mini(int(t), mid.size() - 2)
		out.append(mid[j].lerp(mid[j + 1], t - j))
	return out


## [[t, value], ...] read at t
static func at(tab: Array, t: float) -> float:
	for j in range(1, tab.size()):
		if t <= float(tab[j][0]):
			var a: Array = tab[j - 1]
			var b: Array = tab[j]
			return lerpf(float(a[1]), float(b[1]), (t - float(a[0])) / maxf(float(b[0]) - float(a[0]), 1e-6))
	return float(tab[tab.size() - 1][1])


static func norm(mid: PackedVector2Array, j: int) -> Vector2:
	var d := (mid[mini(j + 1, mid.size() - 1)] - mid[maxi(j - 1, 0)]).normalized()
	return Vector2(-d.y, d.x)


## a round or flat body along a line in the wall's plane: hw [[t, half across], ...], ht [[t, half its thickness], ...], its middle zc off the wall
static func loft(p: Kit, key: String, mid: PackedVector2Array, hw: Array, ht: Array, zc: float, seg := 10) -> void:
	var rows: Array = []
	var m := mid.size()
	for j in m:
		var t := float(j) / (m - 1)
		var n := norm(mid, j)
		var w := maxf(at(hw, t), 0.0004)
		var h := maxf(at(ht, t), 0.0004)
		var row := PackedVector3Array()
		for s in seg + 1:
			var a := TAU * s / seg
			var q := mid[j] + n * w * cos(a)
			row.append(W(q.x, q.y, zc + h * sin(a)))
		rows.append(row)
	p.sheet(key, rows, true, 1.0)
	for e: int in [0, m - 1]:
		if at(hw, float(e) / (m - 1)) > 0.002:
			var d := norm(mid, e)
			var out := W(d.y, -d.x, 0.0) * (1.0 if e > 0 else -1.0)
			p.face(key, (rows[e] as PackedVector3Array).slice(0, seg), out)


static func _plate(p: Kit, key: String, a: PackedVector3Array, b: PackedVector3Array, want: Vector3) -> void:
	var j := a.size() / 2
	var n := (a[j + 1] - a[j - 1]).cross(b[j] - a[j])
	p.sheet(key, [a, b], false, 1.0 if n.dot(want) > 0.0 else -1.0)


## A BLADE along a line, edge on its right hand side (down, for one that lies hilt left): up [[t, from the line to the back], ...], dn [[t, from the line to the
## edge], ...]; th thick at the back. o: ridge (how far from back to edge the flat runs, .32), two (both sides sharp: a ridge down the middle)
static func blade(p: Kit, key: String, mid: PackedVector2Array, up: Array, dn: Array, zc: float, th: float, o := {}) -> void:
	var m := mid.size()
	var two: bool = o.get("two", false)
	var rg: float = 0.5 if two else o.get("ridge", 0.32)
	var back := PackedVector3Array()
	var ridge := PackedVector3Array()
	var edge := PackedVector3Array()
	var back2 := PackedVector3Array()
	var ridge2 := PackedVector3Array()
	for j in m:
		var t := float(j) / (m - 1)
		var n := norm(mid, j)
		var b := mid[j] + n * maxf(at(up, t), 0.0005)
		var e := mid[j] - n * maxf(at(dn, t), 0.0005)
		var r := b.lerp(e, rg)
		var h := th * 0.5 * (1.0 - 0.55 * t) * (1.0 if t < 0.94 else lerpf(1.0, 0.25, (t - 0.94) / 0.06))
		back.append(W(b.x, b.y, zc + (0.0 if two else h)))
		ridge.append(W(r.x, r.y, zc + h))
		edge.append(W(e.x, e.y, zc))
		back2.append(W(b.x, b.y, zc - (0.0 if two else h)))
		ridge2.append(W(r.x, r.y, zc - h))
	_plate(p, key, back, ridge, Vector3.BACK)
	_plate(p, key, ridge, edge, Vector3.BACK)
	_plate(p, key, back2, ridge2, Vector3.FORWARD)
	_plate(p, key, ridge2, edge, Vector3.FORWARD)
	if not two:
		var nn := norm(mid, m / 2)
		_plate(p, key, back, back2, W(nn.x, nn.y, 0.0))


## a radius for every point of a bent bar: [[t, r], ...] read along its length
static func taper(pts: PackedVector3Array, tab: Array) -> Array:
	var L := PackedFloat32Array([0.0])
	for j in range(1, pts.size()):
		L.append(L[j - 1] + pts[j].distance_to(pts[j - 1]))
	var out: Array = []
	for j in pts.size():
		out.append(at(tab, L[j] / maxf(L[L.size() - 1], 1e-6)))
	return out


static func dome(p: Kit, key: String, c: Vector3, r: float, h: float, seg := 12) -> void:
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c))
	p.lathe(key, PackedVector2Array([V(r, 0.0), V(r * 0.94, h * 0.45), V(r * 0.62, h * 0.86), V(0.0, h)]), seg)
	p.pop()


## a cord that hangs from one point to another
static func cord(p: Kit, key: String, a: Vector3, b: Vector3, sag: float, r := 0.0032, n := 10) -> void:
	var pts := PackedVector3Array()
	for j in n + 1:
		var t := float(j) / n
		pts.append(a.lerp(b, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t))
	p.tube(key, pts, r, 5)


## a tassel hung from a point: a knot, a head, its threads
static func tassel(p: Kit, key: String, c: Vector3, l := 0.09, r := 0.012) -> void:
	p.push(p.at(c))
	p.lathe("n.giltb", PackedVector2Array([V(0.0, -r * 1.5), V(r * 0.7, -r * 1.2), V(r * 0.75, -r * 0.5), V(0.0, 0.0)]), 8)
	p.lathe(key, PackedVector2Array([V(r * 0.8, -l), V(r * 1.05, -l * 0.94), V(r * 0.72, -l * 0.45), V(r * 0.80, -r * 2.2), V(r * 0.5, -r * 1.2)]), 9)
	p.pop()


# ------------------------------------------------------------------ the thorn
## one of the long black needles that turn up in the drains: its foot at the origin, its point at x = l (geometry, laid into whatever wears it)
static func quill(p: Kit, l := 0.14, r := 0.0034) -> void:
	p.tube("n.lac", PackedVector3Array([W(0, 0, 0), W(l * 0.18, 0, 0), W(l * 0.60, 0, 0), W(l, 0, 0)]), [r * 0.72, r, r * 0.66, r * 0.05], 6)


## a caltrop: four thorns bound at the root with gut; it stands on the floor on three of them, 0.05 high (its middle at the origin)
static func caltrop(k: Kit, l := 0.052) -> String:
	var nm := "arm_caltrop%d" % roundi(l * 1000.0)
	if not k.has_part(nm):
		var p := k.part(nm, 16.0)
		for d: Vector3 in [W(0, 1, 0), W(0.943, -0.333, 0), W(-0.471, -0.333, 0.816), W(-0.471, -0.333, -0.816)]:
			var x := d
			var z := x.cross(Vector3.UP if absf(x.y) < 0.9 else Vector3.RIGHT).normalized()
			p.push(Transform3D(Basis(x, z.cross(x), z), Vector3.ZERO))
			quill(p, l, l * 0.062)
			p.pop()
		p.ball("n.rope", Vector3.ZERO, l * 0.11, 8)
	return nm


# ------------------------------------------------------------------ what one is taught with
## THE SABRE (part), a shamshir a metre long, in its scabbard; drawn: the blade above, the empty scabbard under it. knot: a hue of silk for its cord
static func sabre(k: Kit, drawn := false, hue := "violet") -> String:
	var nm := "arm_sabre%s_%s" % ["_out" if drawn else "", hue]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var c := curve([V(-0.33, 0.006), V(-0.18, 0.0), V(-0.02, 0.002), V(0.14, 0.018), V(0.30, 0.056), V(0.44, 0.114), V(0.56, 0.190)], 40)
	var hilt := curve([V(-0.335, 0.006), V(-0.39, 0.010), V(-0.435, 0.004), V(-0.462, -0.018), V(-0.468, -0.046)], 14)
	var zc := 0.024
	p.push(p.at(W(-0.045, -0.075, 0.0)))
	if drawn:
		p.push(p.at(W(0.0, 0.052, 0.0)))
		blade(p, "n.blade2", c, [[0.0, 0.013], [0.80, 0.012], [0.94, 0.007], [1.0, 0.0004]], [[0.0, 0.014], [0.55, 0.017], [0.85, 0.015], [0.95, 0.008], [1.0, 0.0004]], zc, 0.0075)
		# a line of gold let into its back, and a cartouche by the hilt
		loft(p, "n.giltb", cut(c, 0.03, 0.20, 8), [[0.0, 0.001], [0.12, 0.0048], [0.9, 0.0048], [1.0, 0.001]], [[0.0, 0.001], [1.0, 0.001]], zc + 0.0042, 6)
	# the hilt: black horn with two gilt nails, a pommel that bends like a pistol's, a cross of gilt
	loft(p, "n.lac", hilt, [[0.0, 0.0135], [0.30, 0.0150], [0.60, 0.0140], [0.86, 0.0175], [1.0, 0.0115]], [[0.0, 0.0125], [0.6, 0.0120], [1.0, 0.0125]], zc, 10)
	loft(p, "n.giltb", cut(hilt, 0.86, 1.03, 5), [[0.0, 0.0185], [0.7, 0.0170], [1.0, 0.0080]], [[0.0, 0.0142], [1.0, 0.0070]], zc, 10)
	for t: float in [0.24, 0.52]:
		var q := cut(hilt, t, t + 0.01, 2)[0]
		dome(p, "n.giltb", W(q.x, q.y, zc + 0.0115), 0.0042, 0.003, 8)
	loft(p, "n.gilt", curve([V(-0.330, 0.084), V(-0.332, 0.048), V(-0.332, 0.006), V(-0.332, -0.036), V(-0.330, -0.072)], 13), [[0.0, 0.0085], [0.10, 0.0050], [0.40, 0.0050], [0.5, 0.0095], [0.60, 0.0050], [0.90, 0.0050], [1.0, 0.0085]], [[0.0, 0.0085], [0.10, 0.0050], [0.40, 0.0052], [0.5, 0.0150], [0.60, 0.0052], [0.90, 0.0050], [1.0, 0.0085]], zc, 9)
	loft(p, "n.gilt", PackedVector2Array([V(-0.372, 0.0085), V(-0.332, 0.006), V(-0.288, 0.003)]), [[0.0, 0.0020], [0.5, 0.0078], [1.0, 0.0014]], [[0.0, 0.0010], [0.5, 0.0040], [1.0, 0.0010]], zc + 0.0125, 6)
	if drawn:
		p.pop()
		p.push(p.at(W(-0.010, -0.056, 0.0)))
	# the scabbard: black hide over wood, a seam down it; gilt at the mouth, at two bands and over the last hand's breadth
	loft(p, "n.lac2", c, [[0.0, 0.0215], [0.5, 0.0225], [0.86, 0.0205], [0.96, 0.0150], [1.0, 0.0070]], [[0.0, 0.0125], [0.86, 0.0115], [1.0, 0.0070]], zc, 12)
	for q: Array in [[0.0, 0.075, 0.0228, 0.0142, "n.gilt"], [0.075, 0.088, 0.0245, 0.0155, "n.giltb"], [0.205, 0.245, 0.0240, 0.0145, "n.gilt"], [0.475, 0.515, 0.0240, 0.0142, "n.gilt"], [0.800, 0.812, 0.0235, 0.0142, "n.giltb"]]:
		loft(p, q[4], cut(c, q[0], q[1], 4), [[0.0, q[2]], [1.0, q[2]]], [[0.0, q[3]], [1.0, q[3]]], zc, 12)
	loft(p, "n.gilt", cut(c, 0.812, 1.012, 12), [[0.0, 0.0220], [0.55, 0.0200], [0.85, 0.0120], [1.0, 0.0040]], [[0.0, 0.0135], [0.7, 0.0120], [1.0, 0.0050]], zc, 12)
	# rings, and its cord of silk in a knot
	var ends := PackedVector3Array()
	for t: float in [0.225, 0.495]:
		var a := cut(c, t, t + 0.01, 2)
		var n := V(-(a[1] - a[0]).normalized().y, (a[1] - a[0]).normalized().x)
		var r := a[0] + n * 0.030
		dome(p, "n.gilt", W(a[0].x, a[0].y, zc + 0.013), 0.012, 0.007, 10)
		var ring := PackedVector3Array()
		for j in 13:
			ring.append(W(r.x + cos(TAU * j / 12.0) * 0.0095, r.y + sin(TAU * j / 12.0) * 0.0095, zc))
		p.tube("n.giltb", ring, 0.0020, 5)
		ends.append(W(r.x, r.y - 0.004, zc + 0.004))
	var kn := (ends[0] + ends[1]) * 0.5 + W(-0.01, -0.085 if not drawn else -0.070, 0.012)
	cord(p, "c." + hue, ends[0], kn, 0.012, 0.0038)
	cord(p, "c." + hue, ends[1], kn, 0.018, 0.0038)
	p.ball("c." + hue, kn, 0.0095, 8)
	tassel(p, "c." + hue, kn + W(-0.004, -0.004, 0.004), 0.070, 0.010)
	tassel(p, "c." + hue, kn + W(0.012, -0.002, 0.0), 0.058, 0.009)
	if drawn:
		p.pop()
	p.pop()
	return nm


## THE SWORD OF THE VIOLET STORM (part): straight, broad, both sides sharp, a trefoil on its pommel; its scabbard is violet between two ribs of iron. nailed: the
## one of the shrine, eight square nails through it and the hole for a ninth
static func sword(k: Kit, nailed := false) -> String:
	var nm := "arm_sword" + ("_nailed" if nailed else "")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var zc := 0.026
	p.push(p.at(W(-0.02, 0.0, 0.0)))
	var c := PackedVector2Array()
	for j in 13:
		c.append(V(lerpf(-0.27, 0.50, j / 12.0), 0.0))
	loft(p, "l.violet", c, [[0.0, 0.0300], [0.9, 0.0275], [1.0, 0.0200]], [[0.0, 0.0125], [1.0, 0.0110]], zc, 12)
	for s: float in [-1.0, 1.0]:      # the iron that holds it, along both edges and round the end
		var e := PackedVector3Array()
		for j in 12:
			var t := j / 11.0
			e.append(W(lerpf(-0.272, 0.488, t), s * lerpf(0.0315, 0.0285, t), zc))
		e.append(W(0.503, s * 0.018, zc))
		e.append(W(0.510, 0.0, zc))
		p.tube("n.iron", e, 0.0058, 7)
	for q: Array in [[-0.272, -0.205, 0.0345, 0.0165], [0.155, 0.172, 0.0335, 0.0155], [0.435, 0.452, 0.0320, 0.0148]]:
		loft(p, "n.gilt", PackedVector2Array([V(q[0], 0.0), V((float(q[0]) + float(q[1])) * 0.5, 0.0), V(q[1], 0.0)]), [[0.0, q[2]], [1.0, q[2]]], [[0.0, q[3]], [1.0, q[3]]], zc, 12)
	# the wheel on its mouth, a coin wide
	p.push(p.at(W(-0.2385, 0.0, zc + 0.0155)))
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("n.giltb", PackedVector2Array([V(0.026, 0.0), V(0.026, 0.003), V(0.022, 0.004), V(0.021, 0.0015), V(0.021, 0.0015), V(0.0, 0.0015)]), 20)
	p.pop()
	for j in 8:
		p.push(Transform3D(Basis(Vector3.BACK, TAU * (j + 0.5) / 8.0), Vector3.ZERO))
		p.bx("n.giltb", 0.003, -0.0013, 0.0, 0.0215, 0.0013, 0.0038, 0.0, "n")
		p.pop()
	p.pop()
	# the hilt: bound in silver wire over violet; a guard like a cloud, a trefoil
	p.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), W(0.0, 0.0, zc)))      # (its own y runs along +x)
	p.lathe("c.violet", PackedVector2Array([V(0.0125, -0.392), V(0.0145, -0.365), V(0.0155, -0.340), V(0.0135, -0.305), V(0.0130, -0.292)]), 12)
	p.pop()
	for j in 13:
		var x := lerpf(-0.388, -0.300, j / 12.0)
		loft(p, "n.iron", PackedVector2Array([V(x - 0.0014, 0.0), V(x, 0.0), V(x + 0.0014, 0.0)]), [[0.0, 0.0150], [0.5, 0.0166], [1.0, 0.0150]], [[0.0, 0.0150], [0.5, 0.0166], [1.0, 0.0150]], zc, 9)
	O.slab(p, "n.gilt", PackedVector2Array([V(-0.297, -0.046), V(-0.286, -0.052), V(-0.274, -0.044), V(-0.273, -0.020), V(-0.268, 0.0), V(-0.273, 0.020), V(-0.274, 0.044), V(-0.286, 0.052), V(-0.297, 0.046), V(-0.292, 0.026), V(-0.297, 0.0), V(-0.292, -0.026)]), zc - 0.019, zc + 0.019)
	for q: Array in [[-0.426, 0.0, 0.0205], [-0.408, 0.0185, 0.0175], [-0.408, -0.0185, 0.0175]]:
		p.push(p.at(W(q[0], q[1], zc - 0.013)))
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe("n.gilt", PackedVector2Array([V(0.0, 0.0), V(q[2], 0.0), V(q[2], 0.0), V(q[2], 0.021), V(float(q[2]) * 0.72, 0.027), V(float(q[2]) * 0.66, 0.0235), V(0.0, 0.0285)]), 14)
		p.pop()
		p.pop()
	loft(p, "n.gilt", PackedVector2Array([V(-0.405, 0.0), V(-0.395, 0.0), V(-0.386, 0.0)]), [[0.0, 0.021], [1.0, 0.017]], [[0.0, 0.016], [1.0, 0.0165]], zc, 10)
	if nailed:
		for j in 8:      # (four to each side of the wheel on its mouth; the ninth hole is under them, and empty)
			var x := -0.150 + 0.072 * j
			var y := 0.013 * (1.0 if j % 2 == 0 else -1.0)
			p.push(Transform3D(Basis(Vector3.BACK, 0.4 + j * 1.9), W(x, y, zc + 0.0115)))
			p.bx("n.iron", -0.0062, -0.0062, 0.0, 0.0062, 0.0062, 0.0065, 0.0016, "n")
			p.pop()
		p.lathe_z("n.iron2", W(0.408, 0.0, zc + 0.0105), 0.0075, 0.0022, 10)
	else:
		cord(p, "c.violet", W(-0.415, -0.035, zc), W(-0.30, -0.040, zc), 0.050, 0.0036)
		tassel(p, "c.violet", W(-0.345, -0.088, zc), 0.085, 0.011)
	p.pop()
	return nm


## THE HORSE BOW (part): strung, 1.12 m from ear to ear, horn and sinew under black lacquer, its string downward
static func bow(k: Kit, hue := "violet") -> String:
	var nm := "arm_bow_" + hue
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var zc := 0.020
	var half: Array = [V(0.0, 0.050), V(0.075, 0.056), V(0.165, 0.088), V(0.270, 0.098), V(0.375, 0.066), V(0.455, 0.002), V(0.505, -0.050), V(0.540, -0.062), V(0.562, -0.040), V(0.578, -0.012)]
	for s: float in [-1.0, 1.0]:
		var pts: Array = []
		for q: Vector2 in half:
			pts.append(V(q.x * s, q.y - 0.015))
		var c := curve(pts, 34)
		loft(p, "n.lac", c, [[0.0, 0.0125], [0.10, 0.0120], [0.18, 0.0085], [0.60, 0.0070], [0.80, 0.0075], [0.94, 0.0060], [1.0, 0.0035]], [[0.0, 0.0125], [0.12, 0.0135], [0.30, 0.0185], [0.55, 0.0170], [0.78, 0.0085], [1.0, 0.0050]], zc, 10)
		loft(p, "n.bone", cut(c, 0.925, 1.01, 6), [[0.0, 0.0068], [1.0, 0.0044]], [[0.0, 0.0085], [1.0, 0.0056]], zc, 9)
		for q: Array in [[0.200, 0.214, 0.0096], [0.300, 0.306, 0.0090], [0.640, 0.654, 0.0086], [0.915, 0.925, 0.0080]]:
			loft(p, "n.giltb", cut(c, q[0], q[1], 3), [[0.0, q[2]], [1.0, q[2]]], [[0.0, 0.0192 if float(q[0]) < 0.6 else 0.0135], [1.0, 0.0192 if float(q[0]) < 0.6 else 0.0130]], zc, 10)
		loft(p, "l." + hue, cut(c, 0.306, 0.640, 12), [[0.0, 0.0078], [1.0, 0.0078]], [[0.0, 0.0188], [1.0, 0.0150]], zc, 10)
	loft(p, "c." + hue, PackedVector2Array([V(-0.052, 0.0345), V(-0.026, 0.0350), V(0.0, 0.0350), V(0.026, 0.0350), V(0.052, 0.0345)]), [[0.0, 0.0140], [0.5, 0.0155], [1.0, 0.0140]], [[0.0, 0.0150], [0.5, 0.0170], [1.0, 0.0150]], zc, 10)
	p.tube("n.ropek", PackedVector3Array([W(-0.556, -0.056, zc), W(-0.500, -0.0705, zc), W(-0.05, -0.0705, zc), W(0.05, -0.0705, zc), W(0.500, -0.0705, zc), W(0.556, -0.056, zc)]), [0.0017, 0.0017, 0.0026, 0.0026, 0.0017, 0.0017], 5)
	return nm


## one arrow along +x, its point at x = l; the feathers of a hue, or black
static func _arrow(p: Kit, l: float, feather: String, head := true) -> void:
	p.tube("n.pale", PackedVector3Array([W(0, 0, 0), W(l * 0.5, 0, 0), W(l, 0, 0)]), 0.0038, 5)
	for j in 3:
		p.push(Transform3D(Basis(Vector3.RIGHT, TAU * j / 3.0 + 0.5), Vector3.ZERO))
		p.face(feather, PackedVector3Array([W(0.012, 0.003, 0), W(0.120, 0.003, 0), W(0.105, 0.011, 0), W(0.022, 0.016, 0)]), Vector3.BACK)
		p.pop()
	if head:
		p.push(p.at(W(l - 0.01, 0, 0)))
		quill(p, 0.075, 0.0052)
		p.pop()


## THE QUIVER (part), 0.80 long: black hide with a gilt lip, flat as a horseman wears it; eight black-feathered arrows and a ninth in white, their feathers at -x
static func quiver(k: Kit) -> String:
	if k.has_part("arm_quiver"):
		return "arm_quiver"
	var p := k.part("arm_quiver", 0.0)
	var zc := 0.032
	var c := curve([V(-0.24, 0.0), V(-0.05, 0.004), V(0.16, 0.010), V(0.40, 0.020)], 12)
	loft(p, "n.hide", c, [[0.0, 0.078], [0.12, 0.066], [0.7, 0.052], [0.95, 0.040], [1.0, 0.030]], [[0.0, 0.030], [0.7, 0.024], [1.0, 0.016]], zc, 16)
	for q: Array in [[0.0, 0.035, 0.080, 0.032], [0.30, 0.325, 0.0625, 0.0290], [0.92, 1.01, 0.044, 0.021]]:
		loft(p, "n.gilt", cut(c, q[0], q[1], 4), [[0.0, q[2]], [1.0, float(q[2]) * (0.96 if float(q[0]) < 0.9 else 0.72)]], [[0.0, q[3]], [1.0, float(q[3]) * 0.98]], zc, 16)
	for j in 9:
		var u := j / 8.0 * 2.0 - 1.0
		p.push(Transform3D(Basis(Vector3.BACK, 0.05 * u), W(-0.395 - 0.018 * absf(sin(j * 2.3)), 0.058 * u, zc + 0.012 * sin(j * 1.9))))
		_arrow(p, 0.22, "c.black" if j != 6 else "c.wool", false)
		p.pop()
	# the wheel's eight studs, the belt
	for j in 8:
		var a := TAU * j / 8.0
		dome(p, "n.giltb", W(0.055 + cos(a) * 0.036, 0.006 + sin(a) * 0.036, zc + 0.0225), 0.0055, 0.005, 8)
	dome(p, "n.iron", W(0.055, 0.006, zc + 0.0245), 0.013, 0.008, 10)
	cord(p, "n.hide", W(-0.17, 0.060, zc + 0.012), W(0.10, 0.052, zc + 0.012), -0.050, 0.0075)
	tassel(p, "c.violet", W(0.36, -0.018, zc + 0.012), 0.110, 0.013)
	return "arm_quiver"


## THE SPEAR (part), 2.2 m, a leaf of watered steel, a collar of black yak hair
static func spear(k: Kit) -> String:
	if k.has_part("arm_spear"):
		return "arm_spear"
	var p := k.part("arm_spear", 0.0)
	var zc := 0.022
	p.tube("n.lac", PackedVector3Array([W(-1.06, 0, zc), W(0.0, 0, zc), W(0.80, 0, zc)]), [0.0140, 0.0150, 0.0125], 10)
	p.tube("n.iron", PackedVector3Array([W(-1.12, 0, zc), W(-1.10, 0, zc), W(-1.02, 0, zc)]), [0.0020, 0.0100, 0.0165], 9)
	for x: float in [-0.30, -0.22, 0.10, 0.18]:
		p.tube("n.giltb", PackedVector3Array([W(x - 0.004, 0, zc), W(x, 0, zc), W(x + 0.004, 0, zc)]), 0.0168, 10)
	p.tube("c.violet", PackedVector3Array([W(-0.216, 0, zc), W(-0.06, 0, zc), W(0.096, 0, zc)]), 0.0162, 10)
	# the collar of hair, the socket, the leaf
	for j in 22:
		var a := TAU * j / 22.0
		var r := 0.030 + 0.012 * sin(j * 5.1)
		p.tube("c.fur", PackedVector3Array([W(0.800, cos(a) * 0.012, zc + sin(a) * 0.012), W(0.755, cos(a) * r * 0.9, zc + sin(a) * r * 0.55 + 0.004), W(0.700 - 0.02 * sin(j * 2.7), cos(a) * r - 0.030, zc + sin(a) * r * 0.45 + 0.003)]), [0.0050, 0.0062, 0.0010], 5)
	p.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), W(0.0, 0.0, zc)))
	p.lathe("n.gilt", PackedVector2Array([V(0.0145, 0.785), V(0.0190, 0.800), V(0.0150, 0.815), V(0.0125, 0.860), V(0.0165, 0.872), V(0.0100, 0.884)]), 12)
	O.blade(p, "n.blade2", [[0.875, 0.009], [0.915, 0.030], [0.955, 0.036], [1.030, 0.024], [1.120, 0.0004]], 1.0, 0.016)
	p.pop()
	return "arm_spear"


## THE SADDLE AXE (part), a tabar of 0.74 m: a crescent of steel with gilt let into it, a beak behind, a short dagger in its grip that nobody mentions
static func axe(k: Kit) -> String:
	if k.has_part("arm_axe"):
		return "arm_axe"
	var p := k.part("arm_axe", 0.0)
	var zc := 0.022
	p.push(p.at(W(0.0, -0.035, 0.0)))
	p.tube("n.iron", PackedVector3Array([W(-0.36, 0, zc), W(0.0, 0, zc), W(0.36, 0, zc)]), 0.0115, 10)
	p.tube("c.black", PackedVector3Array([W(-0.345, 0, zc), W(-0.25, 0, zc), W(-0.155, 0, zc)]), 0.0142, 10)
	for q: Array in [[-0.352, 0.017], [-0.150, 0.0165], [0.20, 0.0155], [0.352, 0.0170]]:
		p.tube("n.gilt", PackedVector3Array([W(float(q[0]) - 0.008, 0, zc), W(q[0], 0, zc), W(float(q[0]) + 0.008, 0, zc)]), [float(q[1]) * 0.85, q[1], float(q[1]) * 0.85], 10)
	# the crescent, edge upward: its outline out along the edge and back along the hollow
	var poly := PackedVector2Array([V(0.255, 0.012), V(0.250, 0.045), V(0.215, 0.085)])
	for j in 13:
		var t := j / 12.0
		var a := lerpf(PI * 0.80, PI * 0.20, t)
		poly.append(V(0.285 + cos(a) * 0.125, 0.052 + sin(a) * 0.098))
	poly.append_array(PackedVector2Array([V(0.340, 0.080), V(0.318, 0.045), V(0.312, 0.012)]))
	O.slab(p, "n.blade2", poly, zc - 0.0065, zc + 0.0065)
	var e0 := PackedVector3Array()
	var e1 := PackedVector3Array()
	var line := PackedVector3Array()
	for j in 19:
		var a := lerpf(PI * 0.815, PI * 0.185, j / 18.0)
		e0.append(W(0.285 + cos(a) * 0.123, 0.052 + sin(a) * 0.096, zc + 0.0065))
		e1.append(W(0.285 + cos(a) * 0.140, 0.052 + sin(a) * 0.113, zc))
		line.append(W(0.285 + cos(a) * 0.108, 0.052 + sin(a) * 0.080, zc + 0.0070))
	_plate(p, "n.blade2", e0, e1, Vector3.BACK)
	p.tube("n.giltb", line, 0.0016, 4)
	O.slab(p, "n.iron", PackedVector2Array([V(0.262, -0.010), V(0.268, -0.044), V(0.255, -0.088), V(0.290, -0.052), V(0.302, -0.010)]), zc - 0.007, zc + 0.007)
	p.bx("n.gilt", 0.246, -0.018, zc - 0.016, 0.320, 0.018, zc + 0.016, 0.004)
	cord(p, "c.violet", W(-0.352, -0.010, zc), W(-0.33, -0.012, zc), 0.075, 0.0032)
	tassel(p, "c.violet", W(-0.341, -0.082, zc), 0.060, 0.009)
	p.pop()
	return "arm_axe"


## THE MACE (part), 0.66 m: eight flanges, and the ninth is the spike on top
static func mace(k: Kit) -> String:
	if k.has_part("arm_mace"):
		return "arm_mace"
	var p := k.part("arm_mace", 0.0)
	var zc := 0.058
	p.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), W(-0.02, 0.0, zc)))
	p.lathe("n.iron", PackedVector2Array([V(0.0, -0.315), V(0.014, -0.312), V(0.019, -0.296), V(0.012, -0.280), V(0.0105, -0.270), V(0.0105, 0.150), V(0.0180, 0.158), V(0.0120, 0.170), V(0.0150, 0.190), V(0.0170, 0.250), V(0.0120, 0.300), V(0.0180, 0.306), V(0.0100, 0.316), V(0.0070, 0.330), V(0.0, 0.392)]), 12)
	p.lathe("c.black", PackedVector2Array([V(0.0128, -0.268), V(0.0140, -0.20), V(0.0128, -0.12)]), 12)
	for y: float in [-0.270, -0.118, 0.110]:
		p.lathe("n.giltb", PackedVector2Array([V(0.0120, y - 0.006), V(0.0170, y), V(0.0120, y + 0.006)]), 12)
	for j in 8:
		p.push(p.at(Vector3.ZERO, TAU * (j + 0.5) / 8.0))
		O.slab(p, "n.iron", PackedVector2Array([V(0.010, 0.178), V(0.030, 0.184), V(0.050, 0.212), V(0.044, 0.244), V(0.054, 0.262), V(0.030, 0.294), V(0.010, 0.300)]), -0.0026, 0.0026)
		p.pop()
	p.pop()
	return "arm_mace"


## THE KNIFE (part), a pesh-kabz of 0.40 m, its back as thick as a finger; bone grips, its sheath under it
static func dagger(k: Kit) -> String:
	if k.has_part("arm_dagger"):
		return "arm_dagger"
	var p := k.part("arm_dagger", 26.0)
	var zc := 0.016
	p.push(p.at(W(0.0, 0.036, 0.0)))
	var c := curve([V(-0.070, 0.0), V(0.0, -0.006), V(0.080, -0.012), V(0.150, -0.004), V(0.205, 0.016)], 22)
	blade(p, "n.blade2", c, [[0.0, 0.020], [0.25, 0.013], [0.8, 0.0055], [1.0, 0.0004]], [[0.0, 0.021], [0.22, 0.013], [0.8, 0.0055], [1.0, 0.0004]], zc, 0.0085, {"ridge": 0.42})
	loft(p, "n.bone", curve([V(-0.195, 0.004), V(-0.150, 0.002), V(-0.110, 0.0), V(-0.070, 0.0)], 9), [[0.0, 0.0185], [0.25, 0.0125], [0.7, 0.0140], [1.0, 0.0200]], [[0.0, 0.0120], [0.4, 0.0105], [1.0, 0.0115]], zc, 9)
	p.bx("n.gilt", -0.074, -0.0225, zc - 0.0125, -0.060, 0.0225, zc + 0.0125, 0.003)
	for x: float in [-0.165, -0.125, -0.092]:
		dome(p, "n.giltb", W(x, 0.002, zc + 0.0095), 0.0036, 0.0028, 7)
	p.pop()
	p.push(p.at(W(0.020, -0.038, 0.0)))
	var d := curve([V(-0.085, 0.0), V(0.0, -0.006), V(0.080, -0.012), V(0.150, -0.004), V(0.212, 0.018)], 16)
	loft(p, "l.violet", d, [[0.0, 0.0245], [0.25, 0.0175], [0.8, 0.0100], [1.0, 0.0050]], [[0.0, 0.0105], [1.0, 0.0060]], zc, 10)
	for q: Array in [[0.0, 0.13, 0.0258, 0.0118, 0.0215], [0.82, 1.015, 0.0112, 0.0085, 0.0045]]:
		loft(p, "n.gilt", cut(d, q[0], q[1], 5), [[0.0, q[2]], [1.0, q[4]]], [[0.0, q[3]], [1.0, float(q[3]) * 0.86]], zc, 10)
	p.pop()
	return "arm_dagger"


## THE FIST KNIFE (part), a katar of 0.42 m: two bars, two rungs to hold, and a blade like a wedge
static func katar(k: Kit) -> String:
	if k.has_part("arm_katar"):
		return "arm_katar"
	var p := k.part("arm_katar", 26.0)
	var zc := 0.018
	for s: float in [-1.0, 1.0]:
		loft(p, "n.gilt", PackedVector2Array([V(-0.205, s * 0.044), V(-0.10, s * 0.042), V(0.012, s * 0.041)]), [[0.0, 0.0048], [0.5, 0.0060], [1.0, 0.0075]], [[0.0, 0.0085], [1.0, 0.0120]], zc, 8)
	for x: float in [-0.085, -0.052]:
		p.tube("c.violet", PackedVector3Array([W(x, -0.040, zc), W(x, 0.0, zc), W(x, 0.040, zc)]), [0.0075, 0.0098, 0.0075], 8)
	p.bx("n.gilt", -0.004, -0.050, zc - 0.0125, 0.018, 0.050, zc + 0.0125, 0.003)
	p.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), W(0.0, 0.0, zc)))
	O.blade(p, "n.blade2", [[0.016, 0.044], [0.090, 0.032], [0.165, 0.021], [0.190, 0.0150], [0.212, 0.0004]], 1.0, 0.013)
	p.pop()
	for s: float in [-1.0, 1.0]:
		p.tube("n.giltb", PackedVector3Array([W(0.026, s * 0.030, zc + 0.0030), W(0.080, s * 0.020, zc + 0.0050), W(0.140, s * 0.004, zc + 0.0068)]), 0.0013, 4)
	return "arm_katar"


## THE SHIELD (part), 0.58 across: black hide laid on hide until it is as hard as a plate, eight bosses of dirty gilt, the ninth of iron in the middle
static func shield(k: Kit, r := 0.29) -> String:
	var nm := "arm_shield%d" % roundi(r * 1000.0)
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	var prof := PackedVector2Array([V(r * 0.97, 0.0), V(r, 0.008), V(r, 0.016), V(r * 0.965, 0.024), V(r * 0.965, 0.024)])
	for j in 9:
		var t := j / 8.0
		prof.append(V(r * 0.965 * (1.0 - t), 0.024 + r * 0.27 * sin(t * PI * 0.5)))
	p.lathe("n.lac", prof, 36)
	for q: Array in [[0.985, 0.021, 0.0055], [0.845, 0.060, 0.0026], [0.42, 0.0915, 0.0024]]:
		var ring := PackedVector3Array()
		for j in 37:
			ring.append(W(cos(TAU * j / 36.0) * r * float(q[0]), q[1], sin(TAU * j / 36.0) * r * float(q[0])))
		p.tube("n.giltb", ring, q[2], 5)
	p.pop()
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var c := W(cos(a) * r * 0.635, sin(a) * r * 0.635, 0.024 + r * 0.27 * sin((1.0 - 0.635 / 0.965) * PI * 0.5) - 0.003)
		p.push(Transform3D(Basis(W(-sin(a), cos(a), 0.0), 0.0 - 0.22), c))
		dome(p, "n.gilt", Vector3.ZERO, r * 0.085, r * 0.060, 12)
		p.pop()
	dome(p, "n.iron", W(0, 0, 0.022 + r * 0.268), r * 0.150, r * 0.090, 16)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(0, 0, 0.022 + r * 0.268)))
	p.lathe("n.giltb", PackedVector2Array([V(r * 0.185, 0.0), V(r * 0.180, 0.006), V(r * 0.150, 0.007), V(r * 0.145, 0.0)]), 20)
	p.pop()
	return nm


## CLIMBING IRONS (part), a pair, 0.40 long: a strap for the palm, four hooks and a fifth that is a thorn
static func claws(k: Kit) -> String:
	if k.has_part("arm_claws"):
		return "arm_claws"
	var p := k.part("arm_claws", 26.0)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.BACK, 0.10 * s), W(s * 0.115, 0.01 * s, 0.0)))
		p.bx("n.iron", -0.052, -0.012, 0.020, 0.052, 0.012, 0.028, 0.003)
		p.bx("n.iron", -0.046, 0.034, 0.012, 0.046, 0.052, 0.019, 0.003)
		for x: float in [-0.045, 0.045]:
			p.tube("n.hide", Kit.bend(PackedVector3Array([W(x, 0.0, 0.022), W(x * 1.25, 0.030, 0.006), W(x * 1.02, 0.078, 0.004), W(x * 0.4, 0.104, 0.010)]), 0.02, 4), 0.0058, 5)
		p.tube("n.hide", PackedVector3Array([W(-0.018, 0.104, 0.010), W(0.0, 0.112, 0.012), W(0.018, 0.104, 0.010)]), 0.0062, 5)
		for j in 4:
			var x := lerpf(-0.038, 0.038, j / 3.0)
			var q := Kit.bend(PackedVector3Array([W(x, 0.006, 0.026), W(x, -0.030, 0.060), W(x, -0.074, 0.050), W(x * 1.05, -0.098, 0.016)]), 0.05, 6)
			p.tube("n.iron", q, taper(q, [[0.0, 0.0056], [0.55, 0.0052], [0.85, 0.0036], [1.0, 0.0006]]), 6)
		p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), W(0.0, 0.048, 0.024)))
		quill(p, 0.055, 0.0032)
		p.pop()
		p.pop()
	return "arm_claws"


## HOOK AND LINE (part): forty metres of black yak hair in a coil 0.36 across, the iron with its four flukes hung before it
static func hook(k: Kit) -> String:
	if k.has_part("arm_hook"):
		return "arm_hook"
	var p := k.part("arm_hook", 0.0)
	for q: Array in [[0.150, 0.018, 0.0], [0.138, 0.030, 0.6], [0.162, 0.034, 1.2], [0.146, 0.048, 2.0], [0.134, 0.054, 2.8], [0.158, 0.056, 3.7]]:
		var pts := PackedVector3Array()
		for j in 31:
			var a := TAU * j / 30.0
			pts.append(W(cos(a) * (float(q[0]) + 0.006 * sin(a * 3.0 + float(q[2]))) - 0.02, sin(a) * (float(q[0]) * 1.12 + 0.005 * cos(a * 2.0 + float(q[2]))), float(q[1]) + 0.006 * sin(a * 2.0 + float(q[2]) * 2.0)))
		p.tube("n.ropek", pts, 0.0105, 6)
	for j in 5:      # the turns that hold it together
		var y := 0.158 - 0.014 * j
		p.tube("n.ropek", PackedVector3Array([W(-0.062, y, 0.006), W(-0.055, y + 0.004, 0.066), W(0.018, y + 0.005, 0.070), W(0.026, y, 0.006)]), 0.0088, 5)
	p.push(Transform3D(Basis(Vector3.BACK, 0.35), W(0.055, -0.020, 0.082)))
	p.tube("n.iron", PackedVector3Array([W(0, 0.115, 0), W(0, 0.0, 0), W(0, -0.120, 0)]), [0.0075, 0.0090, 0.0125], 8)
	var ring := PackedVector3Array()
	for j in 15:
		ring.append(W(cos(TAU * j / 14.0) * 0.020, 0.134 + sin(TAU * j / 14.0) * 0.020, 0))
	p.tube("n.iron", ring, 0.0045, 6)
	for j in 4:
		p.push(p.at(Vector3.ZERO, TAU * j / 4.0 + 0.4))
		var q := Kit.bend(PackedVector3Array([W(0, -0.115, 0), W(0.055, -0.140, 0), W(0.092, -0.085, 0), W(0.098, -0.035, 0)]), 0.05, 5)
		p.tube("n.iron", q, taper(q, [[0.0, 0.0105], [0.55, 0.0085], [0.85, 0.0055], [1.0, 0.0008]]), 6)
		p.pop()
	p.pop()
	return "arm_hook"


## A SMOKE POT in its net (part), hung from its cord: 0.34 high in all, its middle at the origin
static func pot(k: Kit) -> String:
	if k.has_part("arm_pot"):
		return "arm_pot"
	var p := k.part("arm_pot", 0.0)
	p.push(p.at(W(0, -0.17, 0.104)))
	p.lathe("n.earth", PackedVector2Array([V(0.0, 0.0), V(0.05, 0.0), V(0.092, 0.06), V(0.10, 0.11), V(0.082, 0.165), V(0.044, 0.195), V(0.040, 0.222), V(0.052, 0.232), V(0.052, 0.232), V(0.034, 0.224), V(0.0, 0.214)]), 18)
	p.tube("n.rope", PackedVector3Array([W(0.0, 0.21, 0.0), W(0.008, 0.26, 0.004), W(0.030, 0.272, 0.014)]), 0.005, 5)
	for j in 8:
		var a := TAU * j / 8.0
		p.tube("n.ropek", PackedVector3Array([W(sin(a) * 0.052, 0.004, cos(a) * 0.052), W(sin(a + 0.4) * 0.103, 0.09, cos(a + 0.4) * 0.103), W(sin(a) * 0.086, 0.165, cos(a) * 0.086), W(sin(a + 0.2) * 0.050, 0.205, cos(a + 0.2) * 0.050), W(sin(a) * 0.012, 0.31, cos(a) * 0.012 - 0.050), W(0.0, 0.340, -0.092)]), 0.0032, 4)
	p.pop()
	return "arm_pot"


## THE STAFF (part), 1.9 m of black wood shod with iron, worn bright where two hands go
static func staff(k: Kit) -> String:
	if k.has_part("arm_staff"):
		return "arm_staff"
	var p := k.part("arm_staff", 0.0)
	var zc := 0.020
	p.tube("n.tar", PackedVector3Array([W(-0.95, 0, zc), W(-0.4, 0, zc), W(0.4, 0, zc), W(0.95, 0, zc)]), [0.0145, 0.0160, 0.0160, 0.0145], 10, true)
	for s: float in [-1.0, 1.0]:
		p.tube("n.iron", PackedVector3Array([W(s * 0.955, 0, zc), W(s * 0.90, 0, zc), W(s * 0.84, 0, zc)]), 0.0172, 10, true)
		p.tube("n.plank", PackedVector3Array([W(s * 0.30, 0, zc), W(s * 0.24, 0, zc), W(s * 0.18, 0, zc)]), 0.0163, 10)
	p.tube("c.violet", PackedVector3Array([W(-0.03, 0, zc), W(0.0, 0, zc), W(0.03, 0, zc)]), [0.0170, 0.0182, 0.0170], 10)
	return "arm_staff"


# ------------------------------------------------------------------ what stands
## A STRIKING POST (part), on y 0, looking to +z, 1.78 m: a trunk wound with rope and sacking where it is struck, three arms at three heights going three ways, a
## leg below. kind 1: somebody has given it a turban and a tax collector's sash
static func dummy(k: Kit, kind := 0) -> String:
	var nm := "arm_dummy%d" % kind
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.lathe("n.beam", PackedVector2Array([V(0.115, 0.0), V(0.120, 0.05), V(0.108, 0.20), V(0.100, 1.0), V(0.098, 1.70), V(0.098, 1.70), V(0.080, 1.73), V(0.0, 1.745)]), 16)
	p.lathe("n.iron", PackedVector2Array([V(0.104, 0.86), V(0.112, 0.87), V(0.112, 0.91), V(0.104, 0.92)]), 16)
	p.lathe("n.bas", PackedVector2Array([V(0.300, 0.0), V(0.300, 0.05), V(0.285, 0.065), V(0.285, 0.065), V(0.118, 0.075)]), 8)
	# rope, turn upon turn, at the ribs and at the throat; it has gone dark in the middle
	for q: Array in [[0.98, 1.30, 17], [1.48, 1.60, 7]]:
		var n: int = q[2]
		for j in n:
			var y := lerpf(q[0], q[1], j / float(n - 1))
			var pts := PackedVector3Array()
			var fat := 0.004 * sin(j * 2.1)
			for c in 17:
				var a := TAU * c / 16.0
				pts.append(W(sin(a) * (0.112 + fat), y + 0.004 * sin(a + j), cos(a) * (0.112 + fat)))
			p.tube("n.rope" if j % 5 != 2 else "n.ropek", pts, 0.0105, 5)
	# a pad of sacking on the breast, split, the straw coming out
	var rows: Array = []
	for r in 6:
		var t := r / 5.0
		var row := PackedVector3Array()
		for c in 13:
			var a := lerpf(-0.95, 0.95, c / 12.0)
			var o := 0.128 + 0.030 * sin(t * PI) * cos(a * 0.9) + 0.006 * sin(c * 2.7 + r * 1.9)
			row.append(W(sin(a) * o, lerpf(1.30, 1.02, t), cos(a) * o))
		rows.append(row)
	p.sheet("c.sack", rows, false, -1.0, true)
	for j in 14:
		var a := 0.10 + 0.5 * sin(j * 1.7) * 0.5
		var y := 1.14 + 0.035 * sin(j * 2.9)
		p.tube("n.straw", PackedVector3Array([W(sin(a) * 0.150, y, cos(a) * 0.150), W(sin(a) * 0.190 + 0.01 * sin(j * 3.1), y - 0.02, cos(a) * 0.190), W(sin(a) * 0.205 + 0.03 * sin(j * 4.7), y - 0.055 - 0.02 * sin(j * 1.3), cos(a) * 0.200)]), 0.0022, 4)
	# three arms and a leg: none of them opposite another
	for q: Array in [[0.55, 1.42, 0.06, 0.40], [-0.62, 1.34, 0.02, 0.38], [0.04, 0.93, -0.03, 0.40]]:
		p.push(Transform3D(Basis(Vector3.UP, q[0]) * Basis(Vector3.RIGHT, -float(q[2])), W(0.0, q[1], 0.0)))
		p.tube("n.pale", PackedVector3Array([W(0, 0, -0.13), W(0, 0, 0.10), W(0, 0, 0.26), W(0, 0, float(q[3]) + 0.05)]), [0.020, 0.026, 0.022, 0.014], 9, true)
		p.tube("n.ropek", PackedVector3Array([W(0, 0, 0.115), W(0, 0, 0.125), W(0, 0, 0.140)]), 0.030, 9)
		p.pop()
	p.tube("n.pale", Kit.bend(PackedVector3Array([W(0.0, 0.64, 0.05), W(0.02, 0.60, 0.30), W(0.03, 0.28, 0.36)]), 0.08, 5), 0.026, 9, true)
	if kind == 1:
		for j in 5:
			var pts := PackedVector3Array()
			for c in 19:
				var a := TAU * c / 18.0
				pts.append(W(sin(a) * (0.128 + 0.018 * sin(j * 1.3)), 1.735 + 0.026 * j + 0.022 * sin(a + j * 2.1), cos(a) * (0.128 + 0.018 * sin(j * 1.3))))
			p.tube("c.crimson" if j % 2 == 0 else "c.gold", pts, 0.030, 7)
		p.lathe("c.crimson", PackedVector2Array([V(0.12, 1.86), V(0.07, 1.895), V(0.0, 1.905)]), 12)
		O.slab(p, "n.gilt", PackedVector2Array([V(-0.020, 1.40), V(0.0, 1.375), V(0.020, 1.40), V(0.020, 1.45), V(-0.020, 1.45)]), 0.118, 0.126)
	p.sol_cyl(W(0, 0, 0), 0.20, 1.8)
	return nm


## LIGHT HARNESS on its stand (part), on y 0, looking to +z, 1.70 m: a coat of black plates laced with violet, four mirrors of steel, a skirt in nine tabs (the
## ninth is not laced), a spiked cap with its curtain of rings wound in black silk
static func harness(k: Kit, mirrors := true) -> String:
	var nm := "arm_harness%d" % int(mirrors)
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	# the stand
	p.lathe("n.lac", PackedVector2Array([V(0.0, 0.0), V(0.24, 0.0), V(0.24, 0.0), V(0.24, 0.035), V(0.20, 0.055), V(0.05, 0.075), V(0.030, 0.12), V(0.028, 1.52)]), 16)
	p.bx("n.lac", -0.205, 1.365, -0.022, 0.205, 1.400, 0.022, 0.006)
	# the coat: an oval that goes in at the waist; plates in rows, each over the one below
	var prof := [[1.375, 0.150, 0.105], [1.335, 0.205, 0.128], [1.27, 0.218, 0.140], [1.18, 0.212, 0.142], [1.08, 0.196, 0.134], [0.98, 0.184, 0.126], [0.92, 0.188, 0.128]]
	var rows: Array = []
	for q: Array in prof:
		var row := PackedVector3Array()
		for c in 33:
			var a := TAU * c / 32.0
			row.append(W(sin(a) * float(q[1]), q[0], cos(a) * float(q[2])))
		rows.append(row)
	p.sheet("c.violet", rows, true, 1.0, true)
	for r in 8:
		var y := 1.345 - 0.053 * r
		var j := 0
		while j < prof.size() - 2 and float(prof[j + 1][0]) > y:
			j += 1
		var f := (float(prof[j][0]) - y) / (float(prof[j][0]) - float(prof[j + 1][0]))
		var rx := lerpf(prof[j][1], prof[j + 1][1], f) + 0.008
		var rz := lerpf(prof[j][2], prof[j + 1][2], f) + 0.008
		var n := 30
		for c in n:
			var a := TAU * (c + 0.5 * (r % 2)) / n
			if r == 0 and (absf(sin(a)) > 0.86):
				continue
			var x := W(cos(a) * rx, 0.0, -sin(a) * rz).normalized()
			_lame(p, W(sin(a) * rx, y, cos(a) * rz), x, 0.040, 0.066, "c.violet")
	# the skirt: nine tabs, five rows
	for t in 9:
		var a0 := TAU * (t + 0.5) / 9.0 + 0.35
		for r in 5:
			var y := 0.905 - 0.056 * r
			var R := V(0.205 + 0.020 * r, 0.146 + 0.018 * r)
			for c in 4:
				var a := a0 + (c - 1.5) * 0.155
				var x := W(cos(a) * R.x, 0.0, -sin(a) * R.y).normalized()
				_lame(p, W(sin(a) * R.x, y, cos(a) * R.y), x, 0.040, 0.070, "c.violet" if t != 4 else "")
	p.push(p.at(W(0.0, 0.925, 0.0)))
	var belt := PackedVector3Array()
	for c in 33:
		belt.append(W(sin(TAU * c / 32.0) * 0.206, 0.004 * sin(c * 1.3), cos(TAU * c / 32.0) * 0.146))
	p.tube("c.black", belt, 0.017, 7)
	p.pop()
	cord(p, "c.black", W(0.05, 0.925, 0.155), W(0.075, 0.60, 0.185), -0.01, 0.011)
	cord(p, "c.black", W(0.05, 0.925, 0.155), W(0.035, 0.66, 0.190), -0.01, 0.011)
	# shoulders: five rows over a curve of violet cloth
	for s: float in [-1.0, 1.0]:
		var under: Array = []
		for r in 7:
			var f := lerpf(0.10, 1.52, minf(r / 5.0, 1.0))
			var row := PackedVector3Array()
			for c in 7:
				var u := (c - 3.0) / 3.0
				row.append(W(s * (0.150 + 0.128 * sin(f)), 1.262 + 0.128 * cos(f) - (0.075 if r == 6 else 0.0), u * (0.096 + 0.010 * sin(f))))
			under.append(row)
		p.sheet("c.violet", under, false, 1.0, true)
		for r in 5:
			var f := lerpf(0.16, 1.50, minf(r / 3.4, 1.0))
			for c in 5:
				var u := (c - 2.0) / 2.0
				_lame(p, W(s * (0.150 + 0.138 * sin(f)), 1.264 + 0.138 * cos(f) - 0.050 * maxf(0.0, r - 3.4), u * (0.086 + 0.010 * sin(f))), W(0, 0, -s), 0.044, 0.062, "c.violet", minf(5.0, 1.0 / maxf(tan(f), 0.04)))
	if mirrors:      # breast, back and two sides: discs of watered steel, a gilt lip, the wheel cut into the front one
		for q: Array in [[0.0, 0.158, 0.100], [PI, 0.158, 0.100], [PI * 0.5, 0.226, 0.070], [-PI * 0.5, 0.226, 0.070]]:
			p.push(Transform3D(Basis(Vector3.UP, q[0]), W(sin(float(q[0])) * float(q[1]), 1.175, cos(float(q[0])) * float(q[1]))))
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
			var R: float = q[2]
			p.lathe("n.blade2", PackedVector2Array([V(R, 0.0), V(R * 0.7, 0.010), V(0.0, 0.017)]), 24)
			p.lathe("n.gilt", PackedVector2Array([V(R * 1.09, -0.004), V(R * 1.09, 0.006), V(R * 1.0, 0.011), V(R * 0.93, 0.006)]), 24)
			p.pop()
			if float(q[0]) == 0.0:
				for j in 8:
					p.push(Transform3D(Basis(Vector3.BACK, TAU * (j + 0.5) / 8.0), Vector3.ZERO))
					p.bx("n.giltb", 0.016, -0.0022, 0.006, R * 0.80, 0.0022, 0.0182 - 0.004, 0.0, "n")
					p.pop()
				dome(p, "n.giltb", W(0, 0, 0.014), 0.016, 0.008, 12)
			p.pop()
	# the cap, on a block wound in black
	p.push(p.at(W(0.0, 1.50, 0.0)))
	p.lathe("c.black", PackedVector2Array([V(0.0, -0.115), V(0.050, -0.110), V(0.078, -0.075), V(0.094, -0.020), V(0.098, 0.030), V(0.090, 0.06)]), 18)
	p.lathe("n.blade2", PackedVector2Array([V(0.108, 0.0), V(0.110, 0.03), V(0.100, 0.085), V(0.070, 0.135), V(0.030, 0.165), V(0.014, 0.176), V(0.010, 0.190), V(0.013, 0.198), V(0.004, 0.225), V(0.0, 0.262)]), 24)
	p.lathe("n.gilt", PackedVector2Array([V(0.112, -0.004), V(0.117, 0.004), V(0.117, 0.024), V(0.1105, 0.032)]), 24)
	for s: float in [-1.0, 1.0]:      # two sockets for plumes, one black feather left
		p.tube("n.gilt", PackedVector3Array([W(s * 0.045, 0.02, 0.108), W(s * 0.050, 0.09, 0.106)]), [0.007, 0.010], 7)
	p.sheet("c.fur", [PackedVector3Array([W(0.050, 0.09, 0.106), W(0.054, 0.09, 0.106)]), PackedVector3Array([W(0.045, 0.20, 0.110), W(0.078, 0.195, 0.108)]), PackedVector3Array([W(0.058, 0.30, 0.090), W(0.096, 0.285, 0.088)]), PackedVector3Array([W(0.088, 0.36, 0.055), W(0.094, 0.355, 0.055)])], false, 1.0, true)
	p.bx("n.iron", -0.005, -0.075, 0.112, 0.005, 0.045, 0.118, 0.001)
	for j in 4:
		var pts := PackedVector3Array()
		for c in 21:
			var a := TAU * c / 20.0
			pts.append(W(sin(a) * (0.122 + 0.007 * sin(j * 2.0)), 0.020 + 0.017 * j + 0.018 * sin(a + j * 1.9), cos(a) * (0.120 + 0.007 * sin(j * 2.0))))
		p.tube("c.silk", pts, 0.017, 7)
	var mail: Array = []      # its curtain, to the shoulders, open before the face
	for r in 5:
		var t := r / 4.0
		var row := PackedVector3Array()
		for c in 25:
			var a := lerpf(0.72, TAU - 0.72, c / 24.0)
			row.append(W(sin(a) * (0.108 + 0.045 * t + 0.006 * t * sin(a * 9.0)), -0.005 - (0.135 + 0.022 * absf(sin(a * 4.5))) * t, cos(a) * (0.108 + 0.030 * t + 0.006 * t * sin(a * 9.0))))
		mail.append(row)
	p.sheet("n.iron2", mail, false, 1.0, true)
	p.pop()
	p.sol_cyl(W(0, 0, 0), 0.26, 1.8)
	return nm


## one small plate, its upper edge at `at`, x along the row; out: how far its foot stands off; lace: a stitch of silk
static func _lame(p: Kit, at_: Vector3, x: Vector3, w: float, h: float, lace: String, out := 0.10) -> void:
	var n := x.cross(Vector3.UP).normalized()
	var y := (Vector3.UP - n * out).normalized()
	p.push(Transform3D(Basis(x, y, x.cross(y).normalized()), at_))
	p.bx("n.lac", -w * 0.5, -h, 0.0, w * 0.5, 0.0, 0.0045, 0.0016, "n")
	if lace != "":
		p.bx(lace, -w * 0.12, -h * 0.74, 0.0045, w * 0.12, -h * 0.34, 0.0068, 0.0, "n")
	p.pop()


# ------------------------------------------------------------------ where they are kept
## A WALL RACK (not a part): black lacquer against the wall (z 0), its foot on y 0, w wide, nine places one above the other for what lies along x; list: names of
## parts, from the top, up to eight; an empty name leaves its pegs bare. The ninth place is always empty: its pegs are iron. o: gap (.20), foot (.42), n (9),
## solid (true)
static func rack(k: Kit, w: float, list: Array, o := {}) -> void:
	var gap: float = o.get("gap", 0.20)
	var y0: float = o.get("foot", 0.42)
	var n: int = o.get("n", 9)
	var h := y0 + gap * n + 0.04
	var hw := w * 0.5
	var xp := hw * 0.62
	# the chest under it, the board behind, two posts with gilt lines, a cornice of three steps
	k.bx("n.bas", -hw - 0.02, 0.0, 0.0, hw + 0.02, 0.05, 0.30, 0.006, "n")
	k.bx("n.lac", -hw, 0.05, 0.0, hw, y0 - 0.10, 0.27, 0.008, "n")
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", minf(s * 0.02, s * (hw - 0.05)), 0.09, 0.27, maxf(s * 0.02, s * (hw - 0.05)), y0 - 0.14, 0.282, 0.004, "n")
		k.lathe_z("n.iron", W(s * hw * 0.5, (y0 - 0.05) * 0.5, 0.282), 0.022, 0.012, 12)
	k.bx("n.giltb", -hw - 0.005, y0 - 0.118, 0.0, hw + 0.005, y0 - 0.104, 0.276, 0.0, "ntb")
	k.quad("c.violet", W(-hw + 0.05, y0 - 0.10, 0.012), W(hw - 0.05, y0 - 0.10, 0.012), W(hw - 0.05, h + 0.03, 0.012), W(-hw + 0.05, h + 0.03, 0.012), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", s * hw - 0.05, y0 - 0.10, 0.0, s * hw + 0.05, h + 0.02, 0.085, 0.008, "n")
		k.bx("n.giltb", s * hw - 0.053, y0 - 0.06, 0.0, s * hw - 0.045, h, 0.089, 0.0, "ntb")
		k.bx("n.giltb", s * hw + 0.045, y0 - 0.06, 0.0, s * hw + 0.053, h, 0.089, 0.0, "ntb")
	for j in 3:
		k.bx("n.lac" if j != 1 else "l.violet", -hw - 0.07 - 0.035 * j, h + 0.02 + 0.045 * j, 0.0, hw + 0.07 + 0.035 * j, h + 0.065 + 0.045 * j, 0.10 + 0.035 * j, 0.006, "n")
	k.bx("n.giltb", -hw - 0.145, h + 0.125, 0.0, hw + 0.145, h + 0.137, 0.176, 0.0, "ntb")
	var pg := "arm_peg"
	if not k.has_part(pg):
		for q: Array in [["arm_peg", "n.giltb"], ["arm_pegk", "n.iron"]]:
			k.part(q[0], 24.0).tube(q[1], Kit.bend(PackedVector3Array([W(0, 0, 0.0), W(0, -0.006, 0.050), W(0, 0.022, 0.074)]), 0.03, 4), 0.0068, 7, true)
	for j in n:
		var y := h - gap * (j + 0.55)
		var nm: String = list[j] if j < list.size() and j < n - 1 else ""
		var last := j == n - 1
		k.bx("n.lac", -hw + 0.05, y - 0.050, 0.012, hw - 0.05, y - 0.030, 0.032, 0.003, "n")
		for s: float in [-1.0, 1.0]:
			k.put(pg if not last else "arm_pegk", k.at(W(s * xp * 0.62 - 0.03, y - 0.036, 0.026)))
		if nm != "":
			k.put(nm, k.at(W(0.0, y, 0.030)))
	if o.get("solid", true):
		k.sol_box(-hw - 0.05, 0.0, 0.0, hw + 0.05, h, 0.30)


## A STAND FOR LONG THINGS (not a part): spears and staves upright in a black rail against the wall, nine notches, the ninth empty; list: names of parts
static func stand(k: Kit, w: float, list: Array, o := {}) -> void:
	var n: int = o.get("n", 9)
	var hw := w * 0.5
	var L: float = o.get("long", 2.24)
	k.bx("n.lac", -hw, 0.0, 0.0, hw, 0.16, 0.26, 0.010, "n")
	k.bx("n.giltb", -hw - 0.004, 0.118, 0.0, hw + 0.004, 0.130, 0.264, 0.0, "ntb")
	k.bx("n.lac", -hw, 1.30, 0.0, hw, 1.37, 0.11, 0.008, "n")
	k.bx("l.violet", -hw + 0.02, 1.318, 0.11, hw - 0.02, 1.352, 0.114, 0.0, "n")
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", s * (hw - 0.03) - 0.03, 0.16, 0.0, s * (hw - 0.03) + 0.03, 1.30, 0.07, 0.006, "n")
	for j in n:
		var x := lerpf(-hw + 0.12, hw - 0.12, float(j) / (n - 1))
		for s: float in [-1.0, 1.0]:
			k.tube("n.iron" if j == n - 1 else "n.giltb", PackedVector3Array([W(x + s * 0.026, 1.335, 0.105), W(x + s * 0.028, 1.335, 0.150), W(x + s * 0.020, 1.335, 0.168)]), 0.0052, 6)
		var nm: String = list[j] if j < list.size() and j < n - 1 else ""
		if nm != "":
			k.put(nm, Transform3D(Basis(Vector3.RIGHT, -0.035) * Basis(Vector3.BACK, PI * 0.5), W(x, 0.10 + L * 0.5, 0.115)))
	if o.get("solid", true):
		k.sol_box(-hw, 0.0, 0.0, hw, 1.4, 0.26)


# ------------------------------------------------------------------ for the turntable
static func sample(k: Kit) -> void:
	var i := 0
	for nm: String in [sabre(k), sabre(k, true), sword(k), sword(k, true), bow(k), quiver(k), axe(k), mace(k)]:
		k.put(nm, k.at(W(-0.62 + 1.24 * (i % 2), 1.55 - 0.42 * (i / 2), 0.0)))
		i += 1
	k.put(spear(k), k.at(W(0.0, 1.95, 0.0)))
	k.put(staff(k), k.at(W(0.0, 1.84, 0.0)))


static func sample2(k: Kit) -> void:
	var x := -0.85
	for q: Array in [[dagger(k), 0.42], [katar(k), 0.46], [claws(k), 0.44], [pot(k), 0.36], [hook(k), 0.42]]:
		k.put(q[0], k.at(W(x, 1.5, 0.0)))
		x += float(q[1])
	k.put(shield(k), k.at(W(-0.60, 1.02, 0.0)))
	for j in 5:
		k.put(caltrop(k), Transform3D(Basis(Vector3.UP, j * 1.3), W(0.0 + 0.10 * j, 1.02, 0.05)))


static func sample3(k: Kit) -> void:
	k.put(dummy(k), k.at(W(-1.15, 0, 0), 0.3))
	k.put(dummy(k, 1), k.at(W(-0.35, 0, 0), -0.2))
	k.put(harness(k), k.at(W(0.50, 0, 0), 0.25))
	k.put(harness(k, false), k.at(W(1.25, 0, 0), -0.35))


static func sample4(k: Kit) -> void:
	k.push(k.at(W(-0.95, 0, 0)))
	var eight: Array = []
	for j in 8:
		eight.append(sabre(k))
	rack(k, 1.5, eight)
	k.pop()
	k.push(k.at(W(0.95, 0, 0)))
	stand(k, 1.6, [spear(k), spear(k), staff(k), spear(k), staff(k), spear(k), staff(k), spear(k)])
	k.pop()
