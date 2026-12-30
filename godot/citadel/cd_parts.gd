extends RefCounted
## WHAT THE CITADEL IS FURNISHED WITH, beyond the catalogue's own pieces (2026-12-24): cloth, cushions, carpets, lamps, prayer wheels, feasts, finials,
## chortens, kiosks, the glyptodont. Each makes a part of the kit it is given and returns its name; its foot is at the origin, its front is +z (what
## hangs on a wall: x along the wall, y up, z out of it).
const Cd := preload("res://citadel/cd_kit.gd")
const G := "gilt"


static func v2(a: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Array in a:
		p.append(Vector2(q[0], q[1]))
	return p


## a turned thing: [(r, y)...] up its outside
static func turn(p: Cd, key: String, prof: Array, seg := 20, at := Vector3.ZERO) -> void:
	p.push(Transform3D(Basis.IDENTITY, at))
	p.lathe(key, v2(prof), seg)
	p.pop()


## a blanket folded up, w broad and d deep, as it is laid at the foot of a bed: one sees its folds in front, and that it is soft
static func folded(k: Cd, key: String, w := 0.66, d := 0.40, layers := 4, thick := 0.027) -> String:
	var nm := "folded_%s_%d_%d_%d" % [key, roundi(w * 100), roundi(d * 100), layers]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 50.0)
	var line: Array = []      # its section, from the lowest layer's back to the topmost one's: x out of the fold, y up
	for i in layers:
		var s := 1.0 if i % 2 == 0 else -1.0
		var y := thick * (i + 0.5)
		var e := d * 0.5 - 0.004 * ((i * 7) % 3)
		for q in 5:
			line.append(Vector2(s * lerpf(-e, e, q / 4.0), y))
		if i < layers - 1:
			for q in range(1, 5):
				var a := PI * q / 5.0
				line.append(Vector2(s * (e + sin(a) * thick * 0.62), y + thick * 0.5 * (1.0 - cos(a))))
	var rows: Array = []
	for i in line.size():
		var row := PackedVector3Array()
		for j in 13:
			var u := j / 12.0
			var pt: Vector2 = line[i]
			var soft := pow(absf(u * 2.0 - 1.0), 5.0)
			var y := pt.y * (1.0 - 0.10 * soft) + 0.0035 * sin(u * 9.0 + pt.x * 6.0) * pt.y / (thick * layers)
			row.append(Vector3((u - 0.5) * w, y, pt.x + 0.006 * sin(u * 7.0 + i * 0.4)))
		rows.append(row)
	p.sheet(key, rows, false, 1.0, true)
	for s: float in [-1.0, 1.0]:      # (its sides: the layers' edges)
		for i in layers:
			p.bx(key, minf(s * w * 0.499, s * w * 0.46), thick * i + 0.003, -d * 0.48, maxf(s * w * 0.499, s * w * 0.46), thick * (i + 1) - 0.004, d * 0.48, 0.008)
	return nm


# ------------------------------------------------------------------ cloth
## a wall lined with cloth in knife pleats, from x0 to x1 and y0 to y1 in the wall's own frame: each comes out `deep` over its width and goes straight back under the next
static func pleats(k: Cd, key: String, x0: float, x1: float, y0: float, y1: float, pitch := 0.14, deep := 0.046) -> void:
	var n := maxi(1, roundi((x1 - x0) / pitch))
	var p := (x1 - x0) / n
	var g := RandomNumberGenerator.new()
	g.seed = hash([key, snappedf(x0, 0.01), n])
	var edge := x0
	for i in n:
		var to := x0 + p * (i + 1) + (g.randf_range(-0.09, 0.09) * p if i < n - 1 else 0.0)
		var d := deep * g.randf_range(0.80, 1.12)
		var low := PackedVector3Array()
		var high := PackedVector3Array()
		for q: Array in [[0.0, 0.010], [0.30, 0.42 * d], [0.68, 0.84 * d], [1.0, d]]:      # (it is not flat: it is drawn over the one beneath)
			low.append(Vector3(lerpf(edge, to, q[0]), y0, float(q[1]) * 1.06 + 0.002))
			high.append(Vector3(lerpf(edge, to, q[0]), y1, q[1]))
		k.sheet(key, [low, high], false, 1.0)
		k.sheet(key, [PackedVector3Array([low[3], Vector3(to - 0.004, y0, 0.008)]), PackedVector3Array([high[3], Vector3(to - 0.004, y1, 0.008)])], false, 1.0)
		edge = to


## a cloth w by h, its head at y = 0 and its foot at -h, nx by ny; `f` (u 0..1, v 0..1) -> the point of it. UV: its picture (or metres)
static func cloth(p: Cd, key: String, w: float, h: float, nx: int, ny: int, f: Callable, metres := false, both := false) -> void:
	var P: Array = []
	for j in ny + 1:
		var row := PackedVector3Array()
		for i in nx + 1:
			row.append(f.call(float(i) / nx, float(j) / ny))
		P.append(row)
	var b := p.buf(key)
	var base := b.v.size()
	for j in ny + 1:
		for i in nx + 1:
			var r: PackedVector3Array = P[j]
			var du := r[mini(i + 1, nx)] - r[maxi(i - 1, 0)]
			var dv: Vector3 = (P[mini(j + 1, ny)] as PackedVector3Array)[i] - (P[maxi(j - 1, 0)] as PackedVector3Array)[i]
			var n := (p.xf.basis * dv.cross(du)).normalized()
			var t := (p.xf.basis * du).normalized()
			b.v.append(p.xf * r[i])
			b.n.append(n)
			b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
			b.u.append(Vector2(float(i) / nx * w, float(j) / ny * h) if metres else Vector2(p.pid + clampf(float(i) / nx, 0.001, 0.999), float(j) / ny))
	if not metres:
		p.pid += 1
	for j in ny:
		for i in nx:
			var a := base + j * (nx + 1) + i
			for tri: Array in [[a, a + 1, a + nx + 2], [a, a + nx + 2, a + nx + 1]]:
				var c := (b.v[tri[1]] - b.v[tri[0]]).cross(b.v[tri[2]] - b.v[tri[0]])
				if c.dot(b.n[tri[0]]) < 0.0:
					b.i.append_array(PackedInt32Array(tri))
				else:
					b.i.append_array(PackedInt32Array([tri[0], tri[2], tri[1]]))
	if both:
		var n0 := b.v.size()
		for q in range(base, n0):
			b.v.append(b.v[q])
			b.n.append(-b.n[q])
			b.t.append_array(PackedFloat32Array([b.t[q * 4], b.t[q * 4 + 1], b.t[q * 4 + 2], -b.t[q * 4 + 3]]))
			b.u.append(b.u[q])
		var last := b.i.size()
		for q in range(last - nx * ny * 6, last, 3):
			b.i.append_array(PackedInt32Array([b.i[q] - base + n0, b.i[q + 2] - base + n0, b.i[q + 1] - base + n0]))


## a tassel, its head at y = 0
static func tassel(p: Cd, key: String, at: Vector3, s := 1.0) -> void:
	turn(p, G, [[0.0, -0.045 * s], [0.012 * s, -0.045 * s], [0.017 * s, -0.030 * s], [0.012 * s, -0.012 * s], [0.004 * s, 0.0]], 8, at)
	turn(p, key, [[0.0, -0.15 * s], [0.021 * s, -0.15 * s], [0.017 * s, -0.09 * s], [0.010 * s, -0.045 * s]], 8, at)


## a plain curtain on rings, w wide and h high: drawn, or pushed to its left. Its foot is at y 0
static func curtain(k: Cd, key: String, w: float, h: float, open: bool) -> String:
	var nm := "curtain_%s_%d_%d_%d" % [key, int(w * 100), int(h * 100), int(open)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.tube("bron", PackedVector3Array([Vector3(-w * 0.5, h, 0), Vector3(w * 0.5, h, 0)]), 0.013, 8, true)
	var W := 0.40 if open else w - 0.03
	var folds := 8 if open else roundi(w / 0.19)
	var deep := 0.092 if open else 0.036
	var f := func(u: float, v: float) -> Vector3:
		var full := 0.55 + 0.45 * smoothstep(0.0, 0.35, v)
		var a := u * folds * TAU
		var lean := 0.06 * sin(PI * v) if open else 0.0      # (pushed aside it bellies a little)
		return Vector3(-w * 0.5 + 0.02 + W * u + lean * u + 0.014 * sin(a * 2.0 + 0.6) * full, h - 0.045 - (h - 0.075 - 0.010 * sin(a + u * 5.0)) * v, deep * full * (sin(a) + 0.22 * sin(a * 0.5 + 1.3) + 0.10 * sin(v * 5.0 + u * 11.0)))
	cloth(p, key, w * 1.5, h - 0.08, folds * 10, 14, f, true, true)
	for j in folds + 1:
		var x := -w * 0.5 + 0.02 + W * j / folds
		var ring := PackedVector3Array()
		for i in 9:
			var a := TAU * i / 8.0
			ring.append(Vector3(x, h + cos(a) * 0.024 - 0.008, sin(a) * 0.024))
		p.tube("bron", ring, 0.0035, 4)
	return nm


## a picture hung from a rod: its hem at y = 0, its rod at y = h, in the wall's frame
static func hanging(k: Cd, key: String, w: float, h: float, rod := G, way := 0.0, tail := "vt.cr") -> String:
	var nm := "hanging_%s_%d_%d" % [key, int(w * 100), int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	cloth(p, key, w, h, 14, 8, func(u: float, v: float) -> Vector3:
		return Vector3((u - 0.5) * w, h - 0.03 - v * (h - 0.03), 0.050 + 0.012 * sin(u * 19.0 + way) * (0.3 + v) + 0.010 * sin(u * 7.0 + v * 2.0)))
	p.tube(rod, PackedVector3Array([Vector3(-w * 0.5 - 0.10, h, 0.05), Vector3(w * 0.5 + 0.10, h, 0.05)]), 0.018, 8)
	for s: float in [-1.0, 1.0]:
		p.ball(rod, Vector3(s * (w * 0.5 + 0.11), h, 0.05), 0.034, 10)
		p.bx(rod, s * w * 0.42 - 0.012, h - 0.02, 0.0, s * w * 0.42 + 0.012, h + 0.02, 0.05, 0.0, "s")
		tassel(p, tail, Vector3(s * (w * 0.5 + 0.085), h - 0.02, 0.05), 1.6)
	p.tube(rod, PackedVector3Array([Vector3(-w * 0.5, 0.0, 0.052), Vector3(w * 0.5, 0.0, 0.052)]), 0.012, 6)
	return nm


## a carpet lying down, l long in z: its picture's head at -z
static func rug(k: Cd, key: String, w: float, l: float, edge := "rp.cr", fringe := "mu.cm") -> String:
	var nm := "rug_%s_%d_%d" % [key, int(w * 100), int(l * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var a := w * 0.5
	var b := l * 0.5
	var y := 0.016
	if key.get_slice(".", 0) in ["kl", "br", "ab", "rd", "wo", "felt"]:      # (woven by the metre: it goes on as it was begun, however long the piece)
		p.flat(key, Cd.rect2(-a, -b, a, b), y)
	else:
		p.panel(key, Vector3(-a, y, b), Vector3(a, y, b), Vector3(a, y, -b), Vector3(-a, y, -b), Vector3.UP)
	p.bx(edge if edge != "" else key, -a, 0.0, -b, a, y - 0.0005, b, 0.0, "tb")
	if key.begins_with("rp."):      # (a plain one has its border woven in: a stripe and a line)
		for q: Array in [[0.0, 0.055, edge], [0.105, 0.150, edge], [0.175, 0.190, fringe if fringe != "" else edge]]:
			if minf(a, b) > float(q[1]) * 2.0:
				p.band(str(q[2]), Cd.rect2(-a + float(q[0]), -b + float(q[0]), a - float(q[0]), b - float(q[0])), Cd.rect2(-a + float(q[1]), -b + float(q[1]), a - float(q[1]), b - float(q[1])), y + 0.0016, true)
	if fringe != "":
		var n := maxi(8, roundi(w / 0.045))
		for s: float in [-1.0, 1.0]:
			for j in n:
				var x := -a + w * (j + 0.5) / n
				var d := 0.004 * sin(j * 2.4)
				p.quad(fringe, Vector3(x - 0.009, y * 0.7, s * b), Vector3(x + 0.009, y * 0.7, s * b), Vector3(x + 0.005 + d, 0.005, s * (b + 0.085)), Vector3(x - 0.005 + d, 0.005, s * (b + 0.085)), Vector3.UP)
	return nm


## two falls of cloth tied back at an opening's sides, a pelmet over them: w by h, clear between. They hang at z = 0 (they fill +-0.12)
static func drapes(k: Cd, key: String, w: float, h: float, o := {}) -> String:
	var line: String = o.get("line", key)
	var rod: String = o.get("rod", G)
	var nm := "drapes_%s_%s_%d_%d%s" % [key, line, int(w * 100), int(h * 100), "" if rod == G else rod]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var tie: float = o.get("tie", clampf(h * 0.36, 0.9, 1.5))
	var full: float = o.get("full", 0.46)
	for s: float in [-1.0, 1.0]:
		cloth(p, key, w * 0.7, h, 26, 16, func(u: float, v: float) -> Vector3:
			var y := h - v * (h - 0.02)
			var t := clampf((h - y) / (h - tie), 0.0, 1.0) if y > tie else 1.0
			var wide := lerpf(w * full, w * 0.115, pow(t, 1.7)) if y > tie else lerpf(w * 0.115, w * 0.17, clampf((tie - y) / 0.5, 0.0, 1.0))
			var amp := lerpf(0.030, 0.052, t)
			var e := u if s < 0.0 else 1.0 - u      # (0 at the jamb; along the cloth one always goes to the right)
			return Vector3(s * (w * 0.5 - e * wide), y - 0.10 * sin(PI * e) * (1.0 - t) * v, amp * sin(e * TAU * 4.5 + s) + 0.02 * sin(v * 5.0 + e * 3.0)), true, true)
		var ring_ := PackedVector3Array()
		for j in 13:
			var a := TAU * j / 12.0
			ring_.append(Vector3(s * (w * 0.5 - w * 0.06 + cos(a) * w * 0.066), tie + 0.03 * sin(a), sin(a) * 0.075))
		p.tube(rod, ring_, 0.014, 6)
		if str(o.get("tail", line)) != "":
			tassel(p, str(o.get("tail", line)), Vector3(s * (w * 0.5 - w * 0.115), tie - 0.02, 0.085), 2.0)
	p.tube(rod, PackedVector3Array([Vector3(-w * 0.5, h, 0.0), Vector3(w * 0.5, h, 0.0)]), 0.022, 8)
	valance(p, line, w, float(o.get("drop", minf(0.45, h * 0.13))), Vector3(0, h + 0.03, 0.095))
	return nm


## a scalloped pelmet, its head at `at`
static func valance(p: Cd, key: String, w: float, d: float, at: Vector3, tail := "") -> void:
	var n := maxi(3, roundi(w / 0.42))
	cloth(p, key, w, d, n * 6, 3, func(u: float, v: float) -> Vector3:
		var f := absf(sin(PI * u * n))
		return at + Vector3((u - 0.5) * w, -v * d * (0.52 + 0.48 * pow(f, 0.7)), 0.012 * sin(u * TAU * n * 1.5)), true, true)
	p.tube(G, PackedVector3Array([at + Vector3(-w * 0.5, 0, 0), at + Vector3(w * 0.5, 0, 0)]), 0.013, 6)
	for j in n + 1:
		tassel(p, tail if tail != "" else key, at + Vector3((float(j) / n - 0.5) * w * 0.985, -d * 0.50, 0.004), 1.1)


## a square cushion lying on its back
static func cushion(k: Cd, key: String, w := 0.6, d := 0.6, h := 0.18, edge := G) -> String:
	var nm := "cushion_%s_%s_%d_%d_%d" % [key, edge, int(w * 100), int(d * 100), int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	_puff(p, key, w, d, h, edge)
	return nm


static func _puff(p: Cd, key: String, w: float, d: float, h: float, edge: String) -> void:
	var pw := minf(0.09, 0.028 / w)      # (its sides draw in between the corners by a finger, however big it is)
	var pd := minf(0.09, 0.028 / d)
	var at := func(u: float, v: float, up: float) -> Vector3:
		return Vector3(u * w * 0.5 * (1.0 - pw * (1.0 - v * v)), h * 0.5 + up * h * 0.5 * pow(maxf(0.0, (1.0 - u * u) * (1.0 - v * v)), 0.50), v * d * 0.5 * (1.0 - pd * (1.0 - u * u)))
	const U := [-1.0, -0.93, -0.7, -0.35, 0.0, 0.35, 0.7, 0.93, 1.0]
	for up: float in [1.0, -1.0]:
		var rows: Array = []
		for v: float in U:
			var r := PackedVector3Array()
			for u: float in U:
				r.append(at.call(u, v, up))
			rows.append(r)
		p.sheet(key, rows, false, -up)
	var seam := PackedVector3Array()
	for q: Array in [[-1, -1, 1, 0], [1, -1, 0, 1], [1, 1, -1, 0], [-1, 1, 0, -1]]:
		for j in 5:
			seam.append(at.call(q[0] + q[2] * j * 0.4, q[1] + q[3] * j * 0.4, 0.0))
	seam.append(seam[0])
	p.tube(edge, seam, 0.008, 5)
	if maxf(w, d) < 0.9:      # (a mattress has no buttons at its corners)
		for q: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
			var c: Vector3 = at.call(q[0], q[1], 0.0)
			p.ball(edge, c, 0.02, 6)


## what one sleeps on: a flat pillow w (across the bed) by d, h thick, with the hollow a head has left in it (dent: how deep, as a share of h; 0: a thin mattress or a folded sheet)
static func pillow(k: Cd, key: String, w := 0.58, d := 0.36, h := 0.10, dent := 0.42) -> String:
	var nm := "pillow_%s_%d_%d_%d" % [key, int(w * 100), int(d * 100), int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var rows: Array = []
	var ex := 0.42 if dent > 0.0 else 0.20      # (how square its corners are)
	for q: Array in [[0.80, 0.0], [0.955, 0.14], [1.0, 0.40], [0.975, 0.66], [0.90, 0.86], [0.76, 0.96], [0.58, 1.0], [0.40, 1.0], [0.22, 1.0], [0.08, 1.0], [0.0, 1.0]]:      # (the last ring is a line: so it closes, however deep the hollow)
		var row := PackedVector3Array()
		var in_ := (1.0 - float(q[0])) * minf(w, d) * 0.5
		for j in 41:
			var a := TAU * (j % 40) / 40.0
			var ca := signf(cos(a)) * pow(absf(cos(a)), ex)
			var sa := signf(sin(a)) * pow(absf(sin(a)), ex)
			var x := ca * (w * 0.5 - in_)
			var z := sa * (d * 0.5 - in_)
			var y := h * float(q[1])
			if q[1] > 0.5:
				y -= h * dent * exp(-pow(x / 0.13, 2.0) - pow(z / 0.12, 2.0))
				y += h * 0.05 * sin(x * 23.0 + 1.3) * sin(z * 19.0 + x * 7.0) * (1.0 if dent > 0.0 else 0.35)
			row.append(Vector3(x, y, z))
		rows.append(row)
	p.sheet(key, rows, true, -1.0)
	p.lie_flat(key)
	return nm


## a long round cushion along x
static func bolster(k: Cd, key: String, r := 0.13, l := 0.8, edge := G) -> String:
	var nm := "bolster_%s_%s_%d_%d" % [key, edge, int(r * 100), int(l * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(-l * 0.5, r, 0)))
	p.lathe(key, v2([[r * 0.80, 0.03], [r * 0.95, 0.055], [r, 0.12], [r * 1.02, l * 0.5], [r, l - 0.12], [r * 0.95, l - 0.055], [r * 0.80, l - 0.03]]), 18)
	p.pop()
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5 * s), Vector3(s * (l * 0.5 - 0.035), r, 0)))
		p.lathe(edge, v2([[r * 0.88, -0.012], [r * 0.90, 0.006], [r * 0.80, 0.014]]), 18)
		p.lathe(key, v2([[r * 0.80, 0.012], [r * 0.5, 0.028], [r * 0.16, 0.012]]), 18)
		p.lathe(edge, v2([[r * 0.18, 0.010], [r * 0.18, 0.03], [0.0, 0.042]]), 10)
		p.pop()
	return nm


## a banquette along a wall, in the wall's frame (call it inside on_wall): from x0 to x1, d deep: a carved front, a mattress, cushions against the wall
static func banquette(k: Cd, x0: float, x1: float, o := {}) -> void:
	var d: float = o.get("d", 0.85)
	var h: float = o.get("h", 0.26)
	var base: String = o.get("base", "carvw")
	var bed: String = o.get("bed", "vt.cr")
	var cs: Array = o.get("cushions", ["da.go", "da.bl", "sk.mg"])
	var z0: float = o.get("z", 0.0)
	var w := x1 - x0
	k.bx(base, x0, 0.0, z0, x1, h, z0 + d, 0.01, "bn")
	for q: Array in [[0.0, 0.035], [h - 0.04, h]]:
		k.bx(G, x0 - 0.004, q[0], z0, x1 + 0.004, q[1], z0 + d + 0.012, 0.004, "bn")
	var n := maxi(1, roundi(w / 1.9))
	for j in n:
		var nm := "mattress_%s_%d_%d" % [bed, int(w / n * 100), int(d * 100)]
		if not k.has_part(nm):
			var p := k.piece(nm)
			var hw := w / n * 0.5 - 0.006
			var ol := v2([[-hw + 0.05, 0.0], [hw - 0.05, 0.0], [hw, 0.05], [hw, d - 0.05], [hw - 0.05, d], [-hw + 0.05, d], [-hw, d - 0.05], [-hw, 0.05]])
			p.loft(bed, [[ol, 0.0], [Cd.scaled(ol, 1.004, Vector2(0, d * 0.5)), 0.05], [ol, 0.12], [Cd.scaled(ol, 0.965, Vector2(0, d * 0.5)), 0.152]])
			p.flat(bed, Cd.scaled(ol, 0.965, Vector2(0, d * 0.5)), 0.152)
		k.put(nm, Transform3D(Basis.IDENTITY, Vector3(x0 + w * (j + 0.5) / n, h, z0 + 0.01)))
	var m := maxi(1, floori(w / 0.72))
	for j in m:
		var c := cushion(k, str(cs[j % cs.size()]), 0.62, 0.55, 0.19)
		var lean := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(74.0)), Vector3(x0 + w * (j + 0.5) / m, h + 0.41, z0 + 0.10 + 0.012 * sin(j * 2.1))) * Transform3D(Basis(Vector3.UP, 0.05 * sin(j * 3.7)), Vector3.ZERO)
		k.put(c, lean)
	for x: float in ([x0 + 0.42, x1 - 0.42] if w > 2.4 else []):
		k.put(bolster(k, str(o.get("roll", cs[0])), 0.11, 0.62), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, h + 0.15, z0 + d * 0.52)))
	k.sol_box(x0, 0.0, z0, x1, h + 0.16, z0 + d)


# ------------------------------------------------------------------ lamps
# WHAT BURNS IN THIS HOUSE IS OIL AND WAX, AND ONE SEES IT BURN (2026-12-27). The first draft's lamps were frosted bodies that glowed all over: tulips on a wagon wheel, stars of
# coloured glass; from any distance they were a restaurant's. Now there are four kinds, each with its flame: a body of enamelled glass (the great mosque lamps), a globe of pierced
# brass, hoops with a ring of small oil glasses, and a candle in a clear bell. `glow` is a colour of lantern glass as before (g.oil, g.amber, g.sky ...); anything else that is not
# in COLOURS is a plain shade of that stuff (a lantern of cloth or clay).
const COLOURS := ["oil", "amber", "rose", "lime", "sky", "violet"]


static func _hue(glow: String) -> String:
	var q := glow.trim_prefix("g.")
	return q if glow.begins_with("g.") and q in COLOURS else ""


## a small glass of oil in a ring, and on the oil a wick: what one sees first is its flame, over the lip (seen from below a glass that shines by itself is a bulb hung head down);
## the ring stands at c
static func oil_cup(p: Cd, c: Vector3, s := 1.0, glow := "g.oil", key := G) -> void:
	var h := _hue(glow)
	turn(p, "gc." + (h if h != "" else "oil"), [[0.0, -0.072 * s], [0.017 * s, -0.070 * s], [0.026 * s, -0.050 * s], [0.035 * s, -0.016 * s], [0.041 * s, 0.022 * s], [0.049 * s, 0.050 * s]], 10, c)
	turn(p, "g.lees", [[0.0, -0.064 * s], [0.014 * s, -0.062 * s], [0.023 * s, -0.046 * s], [0.034 * s, 0.002 * s], [0.0, 0.004 * s]], 8, c)
	turn(p, "g.flame", [[0.0, 0.012 * s], [0.0088 * s, 0.028 * s], [0.0098 * s, 0.044 * s], [0.0064 * s, 0.070 * s], [0.0024 * s, 0.096 * s], [0.0, 0.112 * s]], 7, c)
	turn(p, key, [[0.0385 * s, -0.007 * s], [0.0455 * s, -0.007 * s], [0.0455 * s, 0.007 * s], [0.0385 * s, 0.007 * s], [0.0385 * s, -0.007 * s]], 12, c)


## gives what `turn` drew last with this key a picture that goes once round it (u 0..1) and from its foot (v 1) to its lip (v 0)
static func _wrap(p: Cd, key: String, from: int, rmax: float) -> void:
	var b := p.buf(key)
	var low := 0.0
	for i in range(from, b.u.size()):
		low = minf(low, b.u[i].y)
	for i in range(from, b.u.size()):
		b.u[i] = Vector2(b.u[i].x / (TAU * rmax), 1.0 - b.u[i].y / low)


## a lamp of enamelled glass of the mosque kind hung from y = 0: a neck like a trumpet, a round body, a foot, three chains; its flame about y = -drop
static func glass_lamp(k: Cd, drop := 2.0, s := 1.0, glow := "g.oil", chain := G) -> String:
	var nm := "glamp_%s_%s_%d_%d" % [glow, chain, int(drop * 100), int(s * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.shadeless(nm)
	k.shadeless(nm)
	var y := -drop
	var hue := _hue(glow)
	if hue == "":
		turn(p, glow, [[0.045 * s, y - 0.17 * s], [0.12 * s, y - 0.12 * s], [0.155 * s, y - 0.03 * s], [0.135 * s, y + 0.05 * s], [0.085 * s, y + 0.10 * s], [0.10 * s, y + 0.17 * s], [0.145 * s, y + 0.25 * s]], 20)
		turn(p, chain, [[0.147 * s, y + 0.243 * s], [0.155 * s, y + 0.25 * s], [0.147 * s, y + 0.262 * s], [0.138 * s, y + 0.255 * s]], 20)
		turn(p, chain, [[0.086 * s, y + 0.092 * s], [0.094 * s, y + 0.10 * s], [0.087 * s, y + 0.108 * s]], 20)
	else:
		var key := "ml." + hue
		var at := p.buf(key).u.size()
		turn(p, key, [[0.050 * s, y - 0.180 * s], [0.075 * s, y - 0.172 * s], [0.118 * s, y - 0.140 * s], [0.146 * s, y - 0.092 * s], [0.156 * s, y - 0.040 * s], [0.147 * s, y + 0.012 * s], [0.120 * s, y + 0.054 * s],
			[0.090 * s, y + 0.082 * s], [0.083 * s, y + 0.104 * s], [0.092 * s, y + 0.140 * s], [0.111 * s, y + 0.184 * s], [0.135 * s, y + 0.228 * s], [0.160 * s, y + 0.264 * s]], 24)
		_wrap(p, key, at, 0.160 * s)
		oil_cup(p, Vector3(0, y + 0.03 * s, 0), 1.1 * s, "g.oil", chain)      # (seen from the galleries)
		for j in 3:      # the ears that the chains go through
			var a := TAU * j / 3.0
			var d := Vector3(cos(a), 0, sin(a))
			p.tube(chain, PackedVector3Array([d * 0.140 * s + Vector3(0, y + 0.026 * s, 0), d * 0.168 * s + Vector3(0, y + 0.024 * s, 0), d * 0.176 * s + Vector3(0, y, 0), d * 0.168 * s + Vector3(0, y - 0.026 * s, 0), d * 0.150 * s + Vector3(0, y - 0.034 * s, 0)]), 0.0055 * s, 6)
	turn(p, chain, [[0.0, y - 0.215 * s], [0.055 * s, y - 0.215 * s], [0.062 * s, y - 0.20 * s], [0.040 * s, y - 0.185 * s], [0.054 * s, y - 0.176 * s]], 16)
	tassel(p, "wo.#54201a", Vector3(0, y - 0.21 * s, 0), 1.2 * s)
	var hub := Vector3(0, y + 0.75 * s, 0)
	for j in 3:
		var a := TAU * j / 3.0
		p.tube(chain, PackedVector3Array([Vector3(cos(a) * 0.170 * s, y, sin(a) * 0.170 * s), Vector3(cos(a) * 0.176 * s, y + 0.264 * s, sin(a) * 0.176 * s), hub]), 0.0045, 4)
	turn(p, chain, [[0.0, hub.y - 0.03], [0.022, hub.y - 0.01], [0.022, hub.y + 0.01], [0.0, hub.y + 0.03]], 8)
	p.tube(chain, PackedVector3Array([hub, Vector3.ZERO]), 0.005, 4)
	return nm


## hoops of flat bar one within the other, r across the widest, hung from y = 0 by thin rods, the widest at -drop: n small glasses of oil on it, fewer on the inner ones, a fringe
## of cut leaves between them, and in the middle an egg of the great running bird, as they hang one among the lamps of every hall, against spiders. o: glow, key, wheel: one wheel
## with eight spokes instead (the room of tiles, where the wheel is the point)
static func wheel_lamp(k: Cd, r := 1.2, n := 16, drop := 5.0, o := {}) -> String:
	var glow: String = o.get("glow", "g.oil")
	var key: String = o.get("key", "brass")
	var wheel: bool = o.get("wheel", false)
	var nm := "wlamp_%d_%d_%d_%s_%s%s" % [int(r * 100), n, int(drop * 100), glow, key, "_w" if wheel else ""]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	var y := -drop
	var hoops: Array = [[1.0, 0.0, 1.0], [0.66, 0.10, 0.64], [0.33, 0.19, 0.32]] if r > 0.75 else [[1.0, 0.0, 1.0], [0.52, 0.12, 0.5]]      # its share of r, how much higher (of r), its share of n
	if wheel:
		hoops = [[1.0, 0.0, 1.0], [0.52, 0.0, 0.5]]
	var hh := 0.030 + 0.011 * r
	for q: Array in hoops:
		var R: float = r * float(q[0])
		var Y: float = y + r * float(q[1])
		turn(p, key, [[R - 0.004, Y], [R + 0.004, Y], [R + 0.004, Y + hh], [R - 0.004, Y + hh], [R - 0.004, Y]], 48 if R > 0.6 else 30)
		for yy: float in [Y, Y + hh]:
			turn(p, key, [[R + 0.004, yy - 0.004], [R + 0.010, yy], [R + 0.004, yy + 0.004]], 48 if R > 0.6 else 30)
		var m := maxi(4, int(round(n * float(q[2]))))
		for j in m:
			var a := TAU * (j + 0.5) / m
			var d := Vector3(cos(a), 0, sin(a))
			oil_cup(p, d * (R + 0.050) + Vector3(0, Y + hh * 0.5, 0), 0.92 + 0.10 * r, glow, key)
			# between two glasses a leaf, cut out of the sheet, standing on the hoop
			var b := TAU * (j + 1.0) / m
			p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - b), Vector3(cos(b) * R, Y + hh, sin(b) * R)))
			var w := minf(0.034, TAU * R / m * 0.22)
			var leaf_ := PackedVector2Array([Vector2(-w * 0.35, 0.0), Vector2(w * 0.35, 0.0), Vector2(w, w * 0.9), Vector2(w * 0.55, w * 1.6), Vector2(0.0, w * 2.8), Vector2(-w * 0.55, w * 1.6), Vector2(-w, w * 0.9)])
			p.plate(key, leaf_, 0.001, {"back": true})
			p.pop()
	var spokes := 8
	var rin: float = r * (0.09 if wheel else float(hoops[-1][0]))
	var yin: float = y + (0.0 if wheel else r * float(hoops[-1][1]))
	for j in spokes:
		var a := TAU * j / float(spokes)
		var d := Vector3(cos(a), 0, sin(a))
		p.tube(key, PackedVector3Array([d * rin + Vector3(0, yin + hh * 0.5, 0), d * r + Vector3(0, y + hh * 0.5, 0)]), 0.0065 if not wheel else 0.013, 5)
		if wheel:
			p.ball(key, d * r * 0.74 + Vector3(0, y + hh * 0.5, 0), 0.026, 8)
	var top := y + r * 1.25
	var rods := 12 if r > 1.2 else 8
	for j in rods:
		var a := TAU * (j + 0.5) / float(rods)
		var d := Vector3(cos(a), 0, sin(a))
		var A := d * r + Vector3(0, y + hh, 0)
		var B := d * 0.05 + Vector3(0, top, 0)
		p.tube(key, PackedVector3Array([A, B]), 0.0038, 4)
		for t: float in [0.30, 0.62]:
			p.ball(key, A.lerp(B, t), 0.011, 6)
	turn(p, key, [[0.0, top - 0.05], [0.035, top - 0.04], [0.058, top - 0.005], [0.058, top + 0.008], [0.030, top + 0.03], [0.045, top + 0.06], [0.030, top + 0.09], [0.0, top + 0.10]], 14)
	if wheel:
		turn(p, key, [[0.0, y - r * 0.16], [r * 0.03, y - r * 0.14], [r * 0.05, y - r * 0.09], [r * 0.03, y - r * 0.05], [r * 0.09, y], [r * 0.11, y + hh * 0.5], [r * 0.09, y + hh], [0.0, y + hh * 1.3]], 18)
	elif r > 0.75:
		var ey := yin + 0.10 + r * 0.16
		p.tube(key, PackedVector3Array([Vector3(0, ey, 0), Vector3(0, top, 0)]), 0.0032, 4)
		p.ball("food.egg", Vector3(0, ey, 0), 0.066, 16, 1.26)
		turn(p, key, [[0.030, ey + 0.073], [0.020, ey + 0.082], [0.012, ey + 0.098], [0.0, ey + 0.104]], 12)
		turn(p, key, [[0.0, ey - 0.104], [0.012, ey - 0.098], [0.020, ey - 0.082], [0.030, ey - 0.073]], 12)
		tassel(p, "wo.#54201a", Vector3(0, ey - 0.10, 0), 0.9)
	p.tube(key, PackedVector3Array([Vector3(0, top + 0.09, 0), Vector3.ZERO]), 0.0075, 5)
	var up := top + 0.55
	while up < -0.25:
		p.ball(key, Vector3(0, up, 0), 0.020, 8)
		up += 0.55
	return nm


## a standing lamp h high: a turned stem on a lotus, a dish, a candle, and over it a bell of clear glass
static func stand_lamp(k: Cd, h := 1.5, glow := "g.oil", key := G) -> String:
	var nm := "stand_%s_%s_%d" % [glow, key, int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	turn(p, key, [[0.0, 0.0], [0.20, 0.0], [0.21, 0.025], [0.17, 0.05], [0.09, 0.075], [0.05, 0.13], [0.035, 0.18], [0.055, 0.22], [0.030, 0.26], [0.024, h * 0.45], [0.045, h * 0.5], [0.024, h * 0.55], [0.022, h - 0.22], [0.05, h - 0.19], [0.03, h - 0.16], [0.085, h - 0.12], [0.10, h - 0.09]], 20)
	var hue := _hue(glow)
	if hue == "":
		p.loft(key, [[Cd.fluted(0.10, 8, 0.10, 0.0, 4, true), h - 0.115], [Cd.fluted(0.155, 8, 0.14, 0.0, 4, true), h - 0.05], [Cd.fluted(0.135, 8, 0.12, 0.0, 4, true), h - 0.055]])
		turn(p, glow, [[0.03, h - 0.075], [0.078, h - 0.045], [0.098, h + 0.02], [0.092, h + 0.075], [0.058, h + 0.135], [0.047, h + 0.18], [0.056, h + 0.215], [0.076, h + 0.240], [0.071, h + 0.242], [0.050, h + 0.215], [0.040, h + 0.18], [0.0, h + 0.13]], 20)      # (a chimney of glass, open above: it had been an egg, and looked like one)
	else:
		turn(p, key, [[0.0, h - 0.060], [0.100, h - 0.052], [0.108, h - 0.040], [0.100, h - 0.034], [0.030, h - 0.036], [0.026, h - 0.012], [0.0, h - 0.012]], 20)
		turn(p, "candle", [[0.0260, h - 0.014], [0.0255, h + 0.066], [0.0235, h + 0.092], [0.0150, h + 0.090], [0.0, h + 0.082]], 12)
		turn(p, "g.flame", [[0.0, h + 0.090], [0.0105, h + 0.106], [0.0092, h + 0.130], [0.0, h + 0.180]], 8)
		turn(p, "gc." + hue, [[0.072, h - 0.040], [0.090, h - 0.010], [0.101, h + 0.050], [0.094, h + 0.120], [0.072, h + 0.190], [0.056, h + 0.235], [0.060, h + 0.262], [0.071, h + 0.280]], 20)
		turn(p, key, [[0.070, h - 0.044], [0.078, h - 0.040], [0.076, h - 0.032], [0.070, h - 0.030]], 20)
		turn(p, key, [[0.0690, h + 0.277], [0.0745, h + 0.281], [0.0690, h + 0.285], [0.0670, h + 0.281]], 18)
	p.sol_cyl(Vector3.ZERO, 0.16, h)
	return nm


## a bowl cut out of alabaster, r across half of it, hung from y = 0 on three chains, its rim at -drop: one sees the flame through the stone
static func bowl_lamp(k: Cd, r := 0.20, drop := 2.0, stone := "al.o", chain := "bron.m") -> String:
	var nm := "bowl_%s_%s_%d_%d" % [stone, chain, int(r * 100), int(drop * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	var y := -drop
	turn(p, stone, [[0.0, y - r * 0.70], [r * 0.20, y - r * 0.69], [r * 0.46, y - r * 0.62], [r * 0.72, y - r * 0.45], [r * 0.90, y - r * 0.22], [r * 0.985, y - r * 0.04], [r * 0.985, y], [r * 0.90, y + 0.002], [r * 0.80, y - r * 0.18], [r * 0.40, y - r * 0.50], [0.0, y - r * 0.56]], 30)
	turn(p, chain, [[r * 0.975, y - 0.016], [r * 1.03, y - 0.010], [r * 1.03, y + 0.008], [r * 0.985, y + 0.012]], 30)
	turn(p, chain, [[0.0, y - r * 0.80], [r * 0.09, y - r * 0.76], [r * 0.05, y - r * 0.72], [r * 0.15, y - r * 0.685]], 14)
	var hub := Vector3(0, minf(-0.06, y + r * 2.3), 0)
	for j in 3:
		var a := TAU * j / 3.0
		var at := Vector3(cos(a) * r * 1.02, y, sin(a) * r * 1.02)
		p.tube(chain, PackedVector3Array([at, hub]), 0.0036, 4)
		p.ball(chain, at + Vector3(0, 0.004, 0), 0.011, 7)
		p.ball(chain, at.lerp(hub, 0.42), 0.009, 6)
	turn(p, "g.flame", [[0.0, y + 0.002], [0.0085, y + 0.018], [0.0075, y + 0.036], [0.0, y + 0.076]], 7)
	turn(p, chain, [[0.0, hub.y - 0.026], [0.020, hub.y - 0.010], [0.020, hub.y + 0.008], [0.0, hub.y + 0.026]], 10)
	p.tube(chain, PackedVector3Array([hub, Vector3.ZERO]), 0.005, 5)
	return nm


## a lantern of horn in a frame of iron, for wherever there is straw: six panes, a hood with holes in it, its middle at -drop
static func horn_lamp(k: Cd, s := 1.0, drop := 2.0, pane := "horn.p") -> String:
	var nm := "hornlamp_%d_%d" % [int(s * 100), int(drop * 100)] + ("" if pane == "horn.p" else "_" + pane.get_slice(".", 1))
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	var fe := "iron"
	var y0 := -drop - 0.19 * s
	var y1 := -drop + 0.13 * s
	var r0 := 0.118 * s
	var r1 := 0.142 * s
	for i in 6:
		var a := TAU * i / 6.0
		var b := TAU * (i + 1) / 6.0
		var p0 := Vector3(cos(a), 0, sin(a))
		var p1 := Vector3(cos(b), 0, sin(b))
		var out := (p0 + p1).normalized()
		p.panel(pane, p1 * r0 + Vector3(0, y0, 0), p0 * r0 + Vector3(0, y0, 0), p0 * r1 + Vector3(0, y1, 0), p1 * r1 + Vector3(0, y1, 0), out)
		p.tube(fe, PackedVector3Array([p0 * r0 * 1.03 + Vector3(0, y0 - 0.012, 0), p0 * r1 * 1.03 + Vector3(0, y1 + 0.006, 0)]), 0.0065 * s, 5, true)
		p.tube(fe, PackedVector3Array([(p0 * r0).lerp(p0 * r1, 0.52) * 1.02 + Vector3(0, lerpf(y0, y1, 0.52), 0), (p1 * r0).lerp(p1 * r1, 0.52) * 1.02 + Vector3(0, lerpf(y0, y1, 0.52), 0)]), 0.0036 * s, 4)
	turn(p, fe, [[0.0, y0 - 0.016], [r0 * 1.10, y0 - 0.016], [r0 * 1.10, y0 + 0.004], [r0 * 0.90, y0 + 0.008]], 6)
	turn(p, fe, [[r1 * 0.9, y1 - 0.004], [r1 * 1.24, y1 - 0.002], [r1 * 1.22, y1 + 0.012], [r1 * 0.72, y1 + 0.062 * s], [r1 * 0.44, y1 + 0.084 * s], [r1 * 0.44, y1 + 0.125 * s], [r1 * 0.60, y1 + 0.130 * s], [r1 * 0.30, y1 + 0.165 * s], [0.0, y1 + 0.172 * s]], 18)
	for i in 9:
		var a := TAU * (i + 0.5) / 9.0
		p.ball("void", Vector3(cos(a) * r1 * 0.965, y1 + 0.038 * s, sin(a) * r1 * 0.965), 0.0085 * s, 6)
	var ring := PackedVector3Array()
	for i in 13:
		ring.append(Vector3(cos(TAU * i / 12.0) * 0.026 * s, y1 + 0.196 * s + sin(TAU * i / 12.0) * 0.026 * s, 0))
	p.tube(fe, ring, 0.0042 * s, 5)
	p.tube(fe, PackedVector3Array([Vector3(0, y1 + 0.222 * s, 0), Vector3.ZERO]), 0.0045, 5)
	return nm


## a lantern as one carries it through a house by night: waxed linen drawn over hoops of wire, a tray under it and a lid over it of tinned copper, its middle at -drop
static func linen_lamp(k: Cd, s := 1.0, drop := 2.0, shade := "linen.p", key := "copp.w") -> String:
	var nm := "linenlamp_%d_%d_%s_%s" % [int(s * 100), int(drop * 100), shade.get_slice(".", 1), key]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	var y0 := -drop - 0.17 * s
	var y1 := -drop + 0.12 * s
	var r := 0.112 * s
	var prof: Array = []
	for j in 21:      # (between two wires the cloth is drawn in a little)
		var t := j / 20.0
		prof.append([r * (1.0 - 0.045 * sin(PI * fposmod(t * 5.0, 1.0))), lerpf(y0, y1, t)])
	var from := p.buf(shade).u.size()
	turn(p, shade, prof, 26)
	_wrap(p, shade, from, r)
	turn(p, key, [[0.0, y0 - 0.036 * s], [r * 0.52, y0 - 0.036 * s], [r * 0.60, y0 - 0.029 * s], [r * 1.00, y0 - 0.022 * s], [r * 1.25, y0 - 0.012 * s], [r * 1.30, y0 - 0.003 * s], [r * 1.25, y0 + 0.003 * s], [r * 1.05, y0 - 0.005 * s],
		[r * 1.05, y0 + 0.014 * s], [r * 0.97, y0 + 0.014 * s]], 26)
	turn(p, key, [[r * 0.97, y1 - 0.013 * s], [r * 1.05, y1 - 0.013 * s], [r * 1.05, y1 + 0.009 * s], [r * 1.17, y1 + 0.013 * s], [r * 1.17, y1 + 0.021 * s], [r * 1.02, y1 + 0.028 * s], [r * 0.93, y1 + 0.056 * s], [r * 0.70, y1 + 0.082 * s],
		[r * 0.43, y1 + 0.095 * s], [r * 0.43, y1 + 0.119 * s], [r * 0.52, y1 + 0.125 * s], [r * 0.38, y1 + 0.143 * s], [r * 0.15, y1 + 0.156 * s], [0.0, y1 + 0.160 * s]], 26)
	for i in 14:      # holes for its smoke, two rows of them
		var a := TAU * i / 14.0
		p.ball("void", Vector3(cos(a) * r * 0.965, y1 + 0.043 * s, sin(a) * r * 0.965), 0.0052 * s, 5)
		if i % 2 == 0:
			p.ball("void", Vector3(cos(a + 0.22) * r * 0.80, y1 + 0.070 * s, sin(a + 0.22) * r * 0.80), 0.0052 * s, 5)
	var bail := PackedVector3Array()
	for i in 15:
		var a := PI * i / 14.0
		bail.append(Vector3(cos(a) * r * 1.10 * (1.0 - 0.10 * sin(a)), y1 + 0.016 * s + 0.218 * s * pow(sin(a), 0.62), 0.0))
	p.tube("iron", bail, 0.0042 * s, 5)
	for e: float in [-1.0, 1.0]:
		p.ball(key, Vector3(e * r * 1.10, y1 + 0.016 * s, 0.0), 0.0088 * s, 7)
	p.tube("iron", PackedVector3Array([Vector3(0, y1 + 0.232 * s, 0), Vector3.ZERO]), 0.0045, 5)
	return nm


## the lantern of gates, porches and the great stair: a small house of brass with eight sides under a ribbed dome, a pointed pane of talc in each, its middle at -drop
static func talc_lamp(k: Cd, s := 1.0, drop := 2.0, pane := "talc.p", key := "brass") -> String:
	var nm := "talclamp_%d_%d_%s_%s" % [int(s * 100), int(drop * 100), pane.get_slice(".", 1), key]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	var r := 0.130 * s
	var y0 := -drop - 0.165 * s
	var y1 := -drop + 0.110 * s
	var side := r * sin(PI / 8.0)
	var off := r * cos(PI / 8.0)
	var arch := Cd.moved(Cd.outline("persian", side * 1.62, 0.236 * s, 7), Vector2(0, y0 + 0.018 * s))
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(cos(a) * off, 0, sin(a) * off)))
		var z := -0.0035 * s
		p.panel(pane, Vector3(-side, y0, z), Vector3(side, y0, z), Vector3(side, y1, z), Vector3(-side, y1, z), Vector3.BACK)
		p.skin(key, -side, side, y0, y1, [arch], 0.0)
		p.pop()
		var b := TAU * i / 8.0
		var d := Vector3(cos(b), 0, sin(b)) * r
		p.tube(key, PackedVector3Array([d + Vector3(0, y0, 0), d + Vector3(0, y1, 0)]), 0.0052 * s, 6)
		for t: float in [0.06, 0.60, 0.94]:
			p.ball(key, d + Vector3(0, lerpf(y0, y1, t), 0), 0.0088 * s, 6, 0.7)
		p.ball("void", Vector3(cos(b) * r * 0.80, y1 + 0.066 * s, sin(b) * r * 0.80), 0.0070 * s, 6)
	turn(p, key, [[0.0, y0 - 0.074 * s], [0.007 * s, y0 - 0.070 * s], [0.015 * s, y0 - 0.056 * s], [0.007 * s, y0 - 0.043 * s], [0.022 * s, y0 - 0.034 * s], [0.026 * s, y0 - 0.028 * s], [r * 0.55, y0 - 0.022 * s], [r * 0.94, y0 - 0.013 * s],
		[r * 1.16, y0 - 0.009 * s], [r * 1.16, y0 - 0.001 * s], [r * 1.02, y0 + 0.004 * s]], 8)
	turn(p, key, [[r * 0.96, y1 - 0.002 * s], [r * 1.10, y1 + 0.001 * s], [r * 1.34, y1 + 0.010 * s], [r * 1.34, y1 + 0.016 * s], [r * 1.02, y1 + 0.030 * s], [r * 0.80, y1 + 0.036 * s]], 8)
	var dome: Array = []
	for q: Array in [[0.800, 0.034], [0.800, 0.052], [0.875, 0.066], [0.895, 0.084], [0.850, 0.106], [0.735, 0.128], [0.560, 0.146], [0.350, 0.160], [0.170, 0.170], [0.090, 0.180]]:
		dome.append([Cd.fluted(r * float(q[0]), 16, 0.055, 0.0, 4, true), y1 + float(q[1]) * s])
	p.loft(key, dome)
	turn(p, key, [[r * 0.12, y1 + 0.176 * s], [r * 0.17, y1 + 0.184 * s], [r * 0.10, y1 + 0.192 * s], [r * 0.13, y1 + 0.200 * s], [0.0, y1 + 0.212 * s]], 12)
	var ring := PackedVector3Array()
	for i in 13:
		ring.append(Vector3(cos(TAU * i / 12.0) * 0.020 * s, y1 + 0.226 * s + sin(TAU * i / 12.0) * 0.020 * s, 0))
	p.tube(key, ring, 0.0036 * s, 5)
	p.tube(key, PackedVector3Array([Vector3(0, y1 + 0.246 * s, 0), Vector3.ZERO]), 0.0045, 5)
	return nm


## a calabash with holes burnt through its skin, hung by its neck from y = 0, its belly's middle at -drop
static func gourd_lamp(k: Cd, s := 1.0, drop := 2.0) -> String:
	var nm := "gourdlamp_%d_%d" % [int(s * 100), int(drop * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	var g := "pl.gourd"
	var b := p.buf(g)
	var at := b.u.size()
	var rows := 20
	var seg := 30
	var prof: Array = []
	for j in rows + 1:
		var l := lerpf(-PI * 0.5 + 0.02, PI * 0.5 - 0.16, float(j) / rows)
		var up := smoothstep(0.25, 1.30, l)
		prof.append([(cos(l) * 0.125 * lerpf(1.0, 0.62, up) + 0.016 * up) * s, (sin(l) * lerpf(0.115, 0.185, up)) * s])
	turn(p, g, prof, seg, Vector3(0, -drop, 0))
	for i in range(at, b.u.size()):
		var j := (i - at) % (rows + 1)
		var q := (i - at) / (rows + 1)
		b.u[i] = Vector2(float(q) / seg, lerpf(-PI * 0.5 + 0.02, PI * 0.5 - 0.16, float(j) / rows) / PI)
	var neck := -drop + 0.182 * s
	turn(p, "le.#4a2f18", [[0.034 * s, neck - 0.020 * s], [0.026 * s, neck + 0.030 * s], [0.017 * s, neck + 0.055 * s], [0.0, neck + 0.060 * s]], 14)
	turn(p, "rope", [[0.030 * s, neck - 0.006 * s], [0.036 * s, neck], [0.030 * s, neck + 0.008 * s]], 14)
	p.tube("rope", PackedVector3Array([Vector3(0, neck + 0.055 * s, 0), Vector3.ZERO]), 0.005, 5)
	return nm


## a hoop of copper with n small glasses of oil standing on it, hung from y = 0 on three rods, the hoop at -drop: what a workshop, a passage or a kitchen has
static func hoop_lamp(k: Cd, r := 0.55, n := 7, drop := 2.0, key := "copp.w", glow := "g.oil") -> String:
	var nm := "hoop_%d_%d_%d_%s_%s" % [int(r * 100), n, int(drop * 100), key, glow]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	var y := -drop
	turn(p, key, [[r - 0.003, y], [r + 0.003, y], [r + 0.003, y + 0.046], [r - 0.003, y + 0.046], [r - 0.003, y]], 40)
	for yy: float in [y, y + 0.046]:
		turn(p, key, [[r + 0.003, yy - 0.004], [r + 0.008, yy], [r + 0.003, yy + 0.004]], 40)
	for j in n:
		var a := TAU * (j + 0.5) / n
		oil_cup(p, Vector3(cos(a) * (r + 0.046), y + 0.030, sin(a) * (r + 0.046)), 1.05, glow, key)
	var hub := Vector3(0, minf(-0.08, y + r * 1.5), 0)
	for j in 3:
		var a := TAU * j / 3.0
		var A := Vector3(cos(a) * r, y + 0.046, sin(a) * r)
		p.tube(key, PackedVector3Array([A, hub]), 0.0045, 5)
		p.ball(key, A.lerp(hub, 0.5), 0.012, 7)
	turn(p, key, [[0.0, hub.y - 0.034], [0.026, hub.y - 0.012], [0.026, hub.y + 0.010], [0.012, hub.y + 0.030], [0.0, hub.y + 0.034]], 12)
	p.tube(key, PackedVector3Array([hub, Vector3.ZERO]), 0.0065, 5)
	return nm


## a lamp like the cords on which people are counted here: n of dyed wool from a ring of bronze, each with its knots and at its end a small glass of oil, every one a little longer than the last,
## so that the flames wind down like a stair. harp: from a rod, side by side, as the strings of a harp stand. Hung from y = 0, their middle at -drop
static func cord_lamp(k: Cd, r := 0.5, n := 18, drop := 3.0, harp := false, key := "bron") -> String:
	var nm := "cords_%d_%d_%d_%s_%s" % [int(r * 100), n, int(drop * 100), key, "h" if harp else "s"]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	var dyes := ["wo.#5e211c", "wo.#6d4c22", "wo.#5e211c", "wo.#1f3a50"]
	var fall := r * (1.15 if harp else 2.1)
	var top := -maxf(0.16, drop - fall * 0.5 - r * 0.55)
	if harp:
		p.tube(key, PackedVector3Array([Vector3(-r - 0.05, top, 0), Vector3(r + 0.05, top, 0)]), 0.011, 8, true)
		for s: float in [-1.0, 1.0]:
			p.ball(key, Vector3(s * (r + 0.06), top, 0), 0.020, 9)
			p.tube(key, PackedVector3Array([Vector3(s * r * 0.8, top, 0), Vector3(s * 0.03, minf(-0.02, top + r * 0.8), 0)]), 0.0035, 4)
		p.tube(key, PackedVector3Array([Vector3(0, minf(-0.02, top + r * 0.8), 0), Vector3.ZERO]), 0.005, 5)
	else:
		turn(p, key, [[r - 0.008, top], [r, top - 0.008], [r + 0.008, top], [r, top + 0.008], [r - 0.008, top]], 40)
		var hub := Vector3(0, minf(-0.05, top + r * 0.9), 0)
		for j in 3:
			p.tube(key, PackedVector3Array([Vector3(cos(TAU * j / 3.0) * r, top, sin(TAU * j / 3.0) * r), hub]), 0.0035, 4)
		p.ball(key, hub, 0.018, 9)
		p.tube(key, PackedVector3Array([hub, Vector3.ZERO]), 0.005, 5)
	for j in n:
		var t := (j + 0.5) / n
		var a := TAU * t
		var at := Vector3(lerpf(-r, r, t), 0, 0) if harp else Vector3(cos(a) * r, 0, sin(a) * r)
		var y := -drop + fall * (0.5 - (pow(t, 0.62) if harp else t))
		var wool: String = dyes[(j * 3 + j / 5) % 4]
		var end := at + Vector3(0, y + 0.115, 0)
		p.tube(wool, PackedVector3Array([at + Vector3(0, top, 0), end]), 0.0040, 4)
		for i in 1 + (j * 7) % 4:      # (what is counted on them)
			p.ball(wool, at + Vector3(0, lerpf(top, end.y, 0.30 + 0.17 * i), 0), 0.0095, 6, 1.3)
		p.ball(wool, end, 0.0105, 6, 1.2)
		var side := Vector3(-sin(a), 0, cos(a)) if not harp else Vector3.BACK
		for s: float in [-1.0, 1.0]:
			p.tube(key, PackedVector3Array([end, at + side * s * 0.046 + Vector3(0, y, 0)]), 0.0022, 3)
		oil_cup(p, at + Vector3(0, y, 0), 1.0, "g.oil", key)
	return nm


## a globe of pierced brass, r from its middle to its side, hung from y = 0, its middle at -drop: a flame in it, and three rows of stars cut through the sheet
static func star_lamp(k: Cd, r := 0.32, drop := 2.0, glow := "g.oil", key := "brass") -> String:
	var hue := _hue(glow)
	if hue == "":
		hue = "oil"
	var nm := "globe_%s_%s_%d_%d" % [hue, key, int(r * 100), int(drop * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	var c := Vector3(0, -drop, 0)
	var g := "pl." + hue
	var b := p.buf(g)
	var at := b.u.size()
	var seg := 36
	var rows := 20
	var L0 := deg_to_rad(-78.0)
	var L1 := deg_to_rad(66.0)
	var prof: Array = []
	for j in rows + 1:
		var l := lerpf(L0, L1, float(j) / rows)
		prof.append([cos(l) * r, sin(l) * r])
	turn(p, g, prof, seg, c)
	for i in range(at, b.u.size()):      # (u: once round; v: the latitude, from -0.5 to 0.5)
		var j := (i - at) % (rows + 1)
		var s := (i - at) / (rows + 1)
		b.u[i] = Vector2(float(s) / seg, lerpf(L0, L1, float(j) / rows) / PI)
	for q: Array in [[0.0, 0.016], [38.0, 0.010], [-42.0, 0.010]]:      # the bands that hold the sheets together
		var l := deg_to_rad(float(q[0]))
		var R := cos(l) * r
		var Y := sin(l) * r
		var w := r * float(q[1]) * 2.0
		turn(p, key, [[R - 0.002, Y - w], [R + r * 0.022, Y - w * 0.6], [R + r * 0.022, Y + w * 0.6], [R - 0.002, Y + w]], seg, c)
	var hi := sin(L1) * r
	var lo := sin(L0) * r
	turn(p, key, [[cos(L1) * r + 0.004, hi - 0.004], [cos(L1) * r + r * 0.03, hi + r * 0.03], [r * 0.30, hi + r * 0.10], [r * 0.20, hi + r * 0.30], [r * 0.24, hi + r * 0.36], [r * 0.10, hi + r * 0.44], [r * 0.05, hi + r * 0.60], [0.0, hi + r * 0.64]], 20, c)
	turn(p, key, [[0.0, lo - r * 0.22], [r * 0.05, lo - r * 0.20], [r * 0.09, lo - r * 0.13], [r * 0.05, lo - r * 0.07], [r * 0.16, lo - r * 0.03], [cos(L0) * r + 0.003, lo + 0.004]], 18, c)
	p.tube(key, PackedVector3Array([c + Vector3(0, hi + r * 0.62, 0), Vector3.ZERO]), 0.005, 4)
	return nm


## what a lamp has written on the wall behind it: lay it on the wall's face at the height of the flame (+z out of the wall). lit: a lamp that is never put out throws light there too
static func soot(k: Cd, lit := false, h := 1.75, key := "") -> String:
	if key == "":
		key = "soot.g" if lit else "soot"
	var nm := "%s_%d" % [key, int(h * 100.0)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var a := 0.62
	p.piece_of(key, Vector3(-a, -a, 0.0), Vector3(a, -a, 0.0), Vector3(a, h, 0.0), Vector3(-a, h, 0.0), Rect2(-a, -h, a * 2.0, h + a))
	return nm


## a lamp on the wall: a leaf of gilt, an arm, a glass cup (the wall's frame, its arm at y = 0)
static func arm_lamp(k: Cd, glow := "g.oil", key := G) -> String:
	var nm := "arm_%s_%s" % [glow, key]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	var l := Cd.moved(Cd.outline("almond", 0.17, 0.52, 6), Vector2(0, -0.24))
	p.plate(key, l, 0.018)
	p.rule(key, Cd.up3(l, 0.018), Cd.up3(l, 0.0), -1.0, true)
	p.mould(key, Cd.grow(l, -0.028, true), Cd.prof_rope(0.022, 0.032), true)
	p.tube(key, Cd.bend(PackedVector3Array([Vector3(0, -0.06, 0.02), Vector3(0, -0.13, 0.15), Vector3(0, 0.0, 0.26)]), 0.10, 5), 0.013, 7)
	turn(p, key, [[0.0, -0.02], [0.05, -0.005], [0.058, 0.012], [0.03, 0.03]], 12, Vector3(0, 0, 0.26))
	if _hue(glow) == "":
		turn(p, glow, [[0.028, 0.02], [0.062, 0.06], [0.070, 0.13], [0.052, 0.19], [0.066, 0.235]], 14, Vector3(0, 0, 0.26))
	else:
		oil_cup(p, Vector3(0, 0.135, 0.26), 1.35, glow, key)
	return nm


## a row of butter lamps on a stepped stand, w long: `n` a step, three steps
## a few of them in a niche: a trough of black bronze a hand deep with sand in it, and in the sand brass cups, no two of them filled alike; one has gone out. w: how long, r: how deep
static func niche_lamps(k: Cd, w := 0.5, n := 5, r := 0.07) -> String:
	var nm := "nichelamps_%d_%d_%d" % [int(w * 100), n, int(r * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 50.0)
	k.shadeless(nm)
	var a := Cd.rect2(-w * 0.5, -r, w * 0.5, r)
	p.loft("bron.d", [[Cd.inset(a, 0.018), 0.014], [Cd.inset(a, 0.006), 0.022], [a, 0.052], [Cd.inset(a, -0.006), 0.056], [Cd.inset(a, -0.006), 0.060], [Cd.inset(a, 0.006), 0.060], [Cd.inset(a, 0.010), 0.050]], false, {"bot": false, "top": false})
	p.flat("sint", Cd.inset(a, 0.008), 0.051, true)
	for q: Vector2 in [v2([[-w * 0.5 + 0.03, -r + 0.02]])[0], v2([[w * 0.5 - 0.03, -r + 0.02]])[0], v2([[w * 0.5 - 0.03, r - 0.02]])[0], v2([[-w * 0.5 + 0.03, r - 0.02]])[0]]:
		p.ball("bron.d", Vector3(q.x, 0.010, q.y), 0.011, 8, 1.0)
	for j in n:
		var t := (j + 0.5) / n
		var big: float = [1.0, 0.82, 1.22, 0.88, 1.05][j % 5]
		var c := Vector3((t - 0.5) * w * 0.94, 0.046, r * 0.22 * sin(j * 2.7))
		turn(p, "brass", [[0.024 * big, 0.0], [0.011 * big, 0.010], [0.008 * big, 0.026 * big], [0.027 * big, 0.050 * big], [0.030 * big, 0.062 * big], [0.027 * big, 0.062 * big], [0.022 * big, 0.050 * big]], 14, c)
		var y: float = (0.052 + 0.005 * sin(j * 1.9)) * big
		turn(p, "g.lees", [[0.026 * big, y], [0.0, y + 0.001]], 12, c)
		if j != 3:
			turn(p, "g.oil", [[0.0, y], [0.0058, y + 0.007], [0.0050, y + 0.020], [0.0, y + 0.042]], 7, c)
		else:
			p.tube("sootw", PackedVector3Array([c + Vector3(0, y, 0), c + Vector3(0.004, y + 0.010, 0.002)]), 0.0016, 5)
	return nm


static func butter_lamps(k: Cd, w := 1.6, n := 9, steps := 3, key := "lq.cr", edge := G) -> String:
	var nm := "butter_%d_%d_%d%s" % [int(w * 100), n, steps, "" if key == "lq.cr" else key]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	k.shadeless(nm)
	for s in steps:
		var y := 0.62 + 0.13 * s
		var z := 0.16 - 0.16 * s
		p.bx(key, -w * 0.5, 0.0, z - 0.08, w * 0.5, y, z + 0.08, 0.004, "bn")
		p.bx(edge, -w * 0.5 - 0.004, y - 0.03, z + 0.08, w * 0.5 + 0.004, y - 0.008, z + 0.086, 0.0, "n")
		for j in n:
			var c := Vector3((float(j) + 0.5) / n * w - w * 0.5, y, z)
			turn(p, "brass", [[0.030, 0.0], [0.014, 0.012], [0.010, 0.030], [0.034, 0.058], [0.038, 0.072], [0.030, 0.070]], 10, c)
			turn(p, "g.oil", [[0.0, 0.066], [0.008, 0.072], [0.007, 0.092], [0.0, 0.116]], 6, c)
	p.sol_box(-w * 0.5, 0, -0.16 * (steps - 1) + 0.08, w * 0.5, 0.62 + 0.13 * steps, 0.24)
	return nm


# ------------------------------------------------------------------ the sacred things of a palace
## the drum of a prayer wheel r by h, its foot at y = 0; it turns about its own middle
static func drum(k: Cd, r := 0.22, h := 0.5, key := "copr") -> String:
	var nm := "pwheel_%s_%d_%d" % [key, int(r * 100), int(h * 100)]
	if k.has_part(nm):
		return nm
	drum_into(k.piece(nm), r, h, key)
	return nm


static func drum_into(p: Cd, r: float, h: float, key := "copr", seg := 32) -> void:
	turn(p, key, [[r * 0.965, h * 0.17], [r * 0.965, h * 0.83]], seg)
	for y: float in [h * 0.07, h * 0.83]:
		turn(p, G, [[r * 0.93, y], [r, y + h * 0.02], [r * 1.02, y + h * 0.05], [r, y + h * 0.08], [r * 0.93, y + h * 0.10]], seg)
	turn(p, G, [[0.0, 0.0], [r * 0.5, 0.0], [r * 0.93, h * 0.07]], seg)
	turn(p, G, [[r * 0.93, h * 0.93], [r * 0.5, h * 0.99], [r * 0.16, h * 1.01], [r * 0.12, h * 1.06], [r * 0.2, h * 1.10], [r * 0.12, h * 1.14], [0.0, h * 1.18]], seg)
	for j in 8:
		var a := TAU * j / 8
		p.push(Transform3D(Basis(Vector3.UP, a), Vector3(0, 0, 0)))
		p.bx(G, -r * 0.03, h * 0.17, r * 0.95, r * 0.03, h * 0.83, r * 1.0, 0.0, "ntb")
		p.pop()
	for j in 4:
		var a := TAU * (j + 0.5) / 4
		p.tube("wood", PackedVector3Array([Vector3(cos(a) * r * 0.5, h * 0.02, sin(a) * r * 0.5), Vector3(cos(a) * r * 1.22, h * 0.02, sin(a) * r * 1.22)]), r * 0.055, 6, true)


## a white chorten h high
static func chorten(k: Cd, h := 2.4, key := "pt.wh", trim := G) -> String:
	var nm := "chorten_%s_%d" % [key, int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var s := h / 2.4
	for q: Array in [[0.62, 0.0, 0.16, key], [0.54, 0.16, 0.22, "cv.wh"], [0.60, 0.38, 0.06, trim], [0.56, 0.44, 0.10, key], [0.49, 0.54, 0.10, key], [0.42, 0.64, 0.10, key], [0.35, 0.74, 0.08, key]]:
		p.prism(str(q[3]), Cd.cruci(q[0] * s, q[0] * s, 2, 0.06 * s), q[1] * s, (q[1] + q[2]) * s, {"bot": true})
	turn(p, key, [[0.27 * s, 0.82 * s], [0.31 * s, 0.86 * s], [0.40 * s, 1.18 * s], [0.40 * s, 1.27 * s], [0.31 * s, 1.36 * s], [0.0, 1.38 * s]], 32)
	turn(p, trim, [[0.402 * s, 1.17 * s], [0.415 * s, 1.20 * s], [0.402 * s, 1.23 * s]], 32)
	p.prism(key, Cd.cruci(0.13 * s, 0.13 * s, 1, 0.03 * s), 1.37 * s, 1.50 * s)
	var pr: Array = []
	for j in 13:
		var r := lerpf(0.125, 0.045, j / 12.0) * s
		pr.append([r * 0.80, (1.50 + 0.046 * j) * s])
		pr.append([r, (1.512 + 0.046 * j) * s])
		pr.append([r, (1.532 + 0.046 * j) * s])
	turn(p, trim, pr, 20)
	turn(p, trim, [[0.04 * s, 2.10 * s], [0.17 * s, 2.12 * s], [0.15 * s, 2.17 * s], [0.03 * s, 2.20 * s], [0.02 * s, 2.24 * s]], 20)
	turn(p, trim, [[0.0, 2.24 * s], [0.055 * s, 2.29 * s], [0.055 * s, 2.32 * s], [0.02 * s, 2.37 * s], [0.0, 2.40 * s]], 14)
	var nl := Cd.outline("persian", 0.24 * s, 0.30 * s, 5)
	for j in 4:
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * j), Vector3.ZERO) * Transform3D(Basis(Vector3.RIGHT, 0.20), Vector3(0, 0.89 * s, 0.345 * s)))
		p.mould(trim, nl, Cd.prof_rope(0.05 * s, 0.045 * s), false)
		p.plate("lq.nv", nl, 0.012 * s)
		p.pop()
	p.sol_cyl(Vector3.ZERO, 0.62 * s, h)
	return nm


## a gilt finial h high: balls on a rod, and a wheel or a crescent on them
static func finial(k: Cd, h := 1.6, key := G, wheel := true) -> String:
	var nm := "finial_%s_%d_%d" % [key, int(h * 100), int(wheel)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	turn(p, key, [[h * 0.16, 0.0], [h * 0.17, h * 0.02], [h * 0.10, h * 0.05], [h * 0.05, h * 0.09], [h * 0.035, h * 0.13], [h * 0.09, h * 0.18], [h * 0.115, h * 0.235], [h * 0.09, h * 0.29], [h * 0.03, h * 0.34], [h * 0.055, h * 0.385], [h * 0.07, h * 0.42], [h * 0.055, h * 0.455], [h * 0.02, h * 0.50], [h * 0.034, h * 0.53], [h * 0.02, h * 0.56], [h * 0.012, h * 0.62], [h * 0.008, h * (0.66 if wheel else 1.0)]], 24)
	if wheel:
		var w := Cd.new()
		var nm2 := w.wheel_part(key, 8, 0.12)
		p.put_flat(nm2, Transform3D(Basis.from_scale(Vector3.ONE * h * 0.17), Vector3(0, h * 0.82, 0)), w)
		p.put_flat(nm2, Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * h * 0.17), Vector3(0, h * 0.82, 0)), w)
	return nm


# ------------------------------------------------------------------ the table
## something to eat: what in pilaf, birds, fruit, sweets, bread, melon, soup, nuts: a dish of it r across at y = 0
## what grows on trees and in beds, each in its own shape: the half outline of it (its breadth 1), from under it over its side to its stalk; and how it differs from its neighbour
const FRUIT := {
	"pome": [[0.0, -0.60], [0.20, -0.78], [0.50, -0.82], [0.85, -0.50], [1.0, 0.02], [0.93, 0.44], [0.66, 0.75], [0.38, 0.78], [0.15, 0.62], [0.0, 0.50]],
	"orange": [[0.0, -0.93], [0.36, -0.90], [0.74, -0.64], [0.98, -0.16], [0.95, 0.30], [0.66, 0.70], [0.28, 0.88], [0.0, 0.87]],
	"plum": [[0.0, -1.10], [0.40, -1.02], [0.80, -0.66], [0.99, -0.08], [0.92, 0.44], [0.62, 0.86], [0.26, 1.02], [0.10, 0.96], [0.0, 0.90]],
	"onion": [[0.0, -0.74], [0.26, -0.74], [0.78, -0.50], [1.0, -0.06], [0.88, 0.34], [0.50, 0.66], [0.19, 0.92], [0.09, 1.26], [0.14, 1.46], [0.0, 1.42]],
	"root": [[0.0, -1.70], [0.05, -1.25], [0.22, -0.90], [0.74, -0.52], [1.0, -0.02], [0.86, 0.44], [0.42, 0.68], [0.22, 0.74], [0.18, 0.98], [0.0, 1.0]],
	"pear": [[0.0, -0.72], [0.34, -0.80], [0.82, -0.54], [1.0, -0.10], [0.88, 0.34], [0.58, 0.78], [0.42, 1.10], [0.20, 1.28], [0.0, 1.26]],
	"saff": [[0.0, -1.24], [0.14, -1.12], [0.52, -0.84], [0.92, -0.32], [0.98, 0.16], [0.70, 0.70], [0.26, 1.02], [0.14, 1.18], [0.0, 1.22]],
	"green": [[0.0, -1.08], [0.14, -1.0], [0.60, -0.76], [0.95, -0.26], [0.97, 0.20], [0.66, 0.70], [0.20, 0.98], [0.0, 1.04]],
	"bread": [[0.0, -0.17], [0.70, -0.19], [0.94, -0.12], [1.0, 0.02], [0.94, 0.15], [0.82, 0.19], [0.68, 0.12], [0.58, 0.07], [0.0, 0.09]],
	"crust": [[0.0, -0.46], [0.66, -0.48], [0.95, -0.30], [1.0, -0.02], [0.84, 0.30], [0.46, 0.52], [0.0, 0.56]],
	"nut": [[0.0, -0.96], [0.62, -0.80], [0.98, -0.20], [0.95, 0.30], [0.54, 0.84], [0.10, 1.10], [0.0, 1.12]],
	"melon": [[0.0, -0.90], [0.40, -0.86], [0.82, -0.52], [1.0, 0.0], [0.86, 0.48], [0.46, 0.84], [0.12, 0.88], [0.0, 0.84]]}
const TONE := {"pome": ["", "2", "", "3", "2", ""], "plum": ["", "", "2"], "onion": ["", "2", ""], "pear": ["", "2"], "orange": ["", "2", ""]}


## one of them, s its half breadth, its middle at c, turned as `lie` says; j says which of its kind (no two of a tree are of one colour)
static func fruit(p: Cd, what: String, c: Vector3, s: float, j := 0, lie := Basis.IDENTITY, seg := 12) -> void:
	var prof := PackedVector2Array()
	var full: float = s * (1.0 + 0.06 * sin(j * 2.9))
	var high: float = s * (1.0 + 0.08 * sin(j * 1.7 + 1.0))
	for q: Array in FRUIT[what]:
		prof.append(Vector2(float(q[0]) * full, float(q[1]) * high))
	var tones: Array = TONE.get(what, [""])
	p.push(Transform3D(lie * (Basis.from_scale(Vector3(1.28, 1.0, 0.84)) if what == "crust" else Basis.IDENTITY), c))
	p.lathe("food." + what + str(tones[j % tones.size()]), prof, seg)
	match what:
		"pome", "plum", "pear":
			var y0: float = prof[prof.size() - 1].y
			p.tube("bark.c", PackedVector3Array([Vector3(0, y0 - s * 0.05, 0), Vector3(s * 0.05, y0 + s * 0.26, 0), Vector3(s * 0.17, y0 + s * 0.50, s * 0.04)]), [s * 0.040, s * 0.032, s * 0.052], 5, true)
		"bread":      # (pricked in rings, so that it stays flat)
			for e in 3:
				for i in 5 + 6 * e:
					var a := TAU * (i + 0.3 * e) / (5 + 6 * e)
					var o := Vector3(cos(a), 0, sin(a)) * s * (0.13 + 0.17 * e) + Vector3(0, high * 0.098, 0)
					var d := s * 0.026
					p.quad("food.roast2", o + Vector3(-d, 0, -d), o + Vector3(d, 0, -d), o + Vector3(d, 0, d), o + Vector3(-d, 0, d), Vector3.UP)
			for i in 9:      # (and blistered where the fire was nearest)
				var a := j * 1.9 + i * 2.4
				var c2 := Vector3(cos(a), 0, sin(a)) * full * (0.82 + 0.02 * sin(i * 3.1 + j))
				var w := s * (0.040 + 0.040 * absf(sin(i * 1.7 + j * 2.3)))
				var l := PackedVector2Array()
				for e in 7:
					l.append(Vector2(c2.x, c2.z) + Vector2.from_angle(TAU * e / 7.0) * w * (0.75 + 0.35 * sin(e * 2.6 + i)))
				p.flat("food.roast2", l, high * 0.204)
		"orange":
			p.lathe("food.leaf", PackedVector2Array([Vector2(s * 0.17, high * 0.868), Vector2(s * 0.11, high * 0.915), Vector2(0.0, high * 0.905)]), 6)
	p.pop()


## n of them heaped: each comes to lie where it lies lowest, inside `wide` across and over the level y
static func heaped(p: Cd, what: String, n: int, wide: float, y: float, s: float, seed_: int, seg := 12) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = seed_
	var squat: float = {"bread": 0.21, "crust": 0.54, "onion": 0.86}.get(what, 0.92)
	var lain: Array = []
	for i in n:
		var r := s * g.randf_range(0.90, 1.10)
		var best := Vector3(0, INF, 0)
		for t in 70:
			var a := g.randf() * TAU
			var d := sqrt(g.randf()) * maxf(0.01, wide * 0.5 - r * 0.9)
			var c := Vector3(cos(a) * d, y + r * squat, sin(a) * d)
			for q: Array in lain:
				var o: Vector3 = q[0]
				var h := Vector2(c.x - o.x, c.z - o.z).length()
				var R := (r + float(q[1])) * 0.94
				if h < R:
					c.y = maxf(c.y, o.y + squat * sqrt(R * R - h * h))
			if c.y + d * 0.10 < best.y + Vector2(best.x, best.z).length() * 0.10:
				best = c
		lain.append([best, r])
		var roll := g.randf_range(0.0, 1.0) if what not in ["bread", "crust"] else 0.12 if what == "crust" else g.randf_range(0.04, 0.26)
		var lie := Basis(Vector3(cos(i * 2.4), 0, sin(i * 2.4)), roll * (1.9 if what in ["root", "pear", "saff", "onion"] else 1.0)) * Basis(Vector3.UP, g.randf() * TAU)
		fruit(p, what, best, r, i, lie, seg)


static func dish(k: Cd, what: String, r := 0.24, ware := "gz.wh") -> String:      # (ware: a glaze, or "ware.0" to "ware.7", the house's painted sets)
	var nm := "dish_%s_%s_%d" % [what, ware, int(r * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var g := RandomNumberGenerator.new()
	g.seed = hash(what) + int(r * 100)
	var n0: int = p.buf(ware).v.size()
	turn(p, ware, [[r * 0.5, 0.0], [r * 0.52, 0.012], [r * 0.7, 0.022], [r * 0.97, 0.045], [r, 0.050], [r * 0.97, 0.054], [r * 0.68, 0.032], [0.0, 0.028]], 24)
	if ware.begins_with("ware."):
		as_ware(p, ware, n0, r)
	turn(p, G, [[r * 0.985, 0.0475], [r * 1.006, 0.050], [r * 0.985, 0.0552]], 24)
	match what:
		"pilaf":      # turned out of its pot: a mound that has settled, saffron over the top of it, and what was browned in the butter
			var pr: Array = []
			for j in 9:
				var t := j / 8.0
				pr.append([r * 0.74 * cos(t * PI * 0.5) * (1.0 + 0.04 * sin(j * 2.3)), 0.03 + r * 0.42 * pow(sin(t * PI * 0.5), 0.86)])
			turn(p, "food.ricew", pr, 20)
			var cap: Array = []
			for q: Array in pr:
				if float(q[0]) < r * 0.46:
					cap.append([float(q[0]) * (1.0 + 0.10 * sin(float(q[0]) * 90.0)) if float(q[0]) > 0.001 else 0.0, float(q[1]) + 0.004])
			turn(p, "food.rice", cap, 20)
			for j in 40:
				var a := g.randf() * TAU
				var d := r * 0.44 * pow(g.randf(), 0.8)
				var h := 0.034 + r * 0.42 * pow(sqrt(maxf(0.0, 1.0 - pow(d / (r * 0.74), 2.0))), 0.86)
				p.push(Transform3D(Basis(Vector3.UP, a * 5.0), Vector3(cos(a) * d, h, sin(a) * d)))
				if j % 5 < 2:
					p.ball("food.ruby", Vector3.ZERO, r * 0.022, 5, 0.8)
				else:
					p.bx("food.nut" if j % 5 < 4 else "food.date", -r * 0.045, -0.002, -r * 0.012, r * 0.045, r * 0.016, r * 0.012, 0.001)
				p.pop()
		"birds":
			for j in 5:
				var a := TAU * j / 5.0
				p.push(Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * r * 0.45, 0.05, sin(a) * r * 0.45)))
				p.ball("food.roast", Vector3(0, 0.030, 0), r * 0.25, 10, 0.72)
				p.ball("food.roast", Vector3(-r * 0.20, 0.040, 0), r * 0.13, 8)
				for s: float in [-1.0, 1.0]:
					p.tube("food.roast", PackedVector3Array([Vector3(r * 0.10, 0.03, s * r * 0.16), Vector3(r * 0.24, 0.055, s * r * 0.10), Vector3(r * 0.33, 0.075, s * r * 0.05)]), [r * 0.07, r * 0.05, r * 0.02], 6, true)
				p.pop()
			for j in 12:
				var a := g.randf() * TAU
				p.ball("food.green", Vector3(cos(a) * r * g.randf_range(0.1, 0.7), 0.045, sin(a) * r * g.randf_range(0.1, 0.7)), 0.018, 5, 0.5)
		"fruit":
			var kinds: Array = [["food.pome", "food.pome", "food.pome", "food.plum"], ["food.orange"], ["food.pear", "food.pear", "food.plum"]][int(r * 100) % 3]      # (as they are picked: a tree at a time)
			for lv: Array in [[8, 0.62, 0.0], [7, 0.44, 0.09], [4, 0.24, 0.17], [1, 0.0, 0.25]]:
				for j in int(lv[0]):
					var a := TAU * (j + 4.0 * float(lv[2])) / int(lv[0])
					var s := r * g.randf_range(0.17, 0.21)
					var c := Vector3(cos(a) * r * float(lv[1]), 0.045 + s + r * float(lv[2]) * 1.5, sin(a) * r * float(lv[1]))
					var kd: String = kinds[g.randi() % kinds.size()]
					fruit(p, kd.substr(5), c, s, j + int(float(lv[2]) * 40.0), Basis(Vector3(cos(a * 3.0), 0, sin(a * 3.0)), g.randf_range(0.0, 0.8)), 9)
		"sweets":      # a tray of thin leaves and honey, cut into lozenges
			p.lathe("food.crust", PackedVector2Array([Vector2(r * 0.70, 0.030), Vector2(r * 0.70, 0.046), Vector2(0.0, 0.046)]), 28)
			for i in range(-7, 8):
				for j in range(-9, 10):
					var c := Vector2((j + 0.5 * (i & 1)) * r * 0.205, i * r * 0.118)
					if c.length() > r * 0.60:
						continue
					var u := r * 0.092
					var v := r * 0.106
					p.prism("food.crust", PackedVector2Array([c + Vector2(-u, 0), c + Vector2(0, -v), c + Vector2(u, 0), c + Vector2(0, v)]), 0.044, 0.058 + 0.003 * g.randf(), {"bot": false})
					p.ball("food.pist", Vector3(c.x, 0.060, c.y), r * 0.026, 5, 0.5)
		"bread":
			for j in 6:
				var c := Vector3(g.randf_range(-0.03, 0.03), 0.034 + 0.017 * j, g.randf_range(-0.03, 0.03))
				turn(p, "food.bread", [[r * 0.70, 0.0], [r * 0.78, 0.006], [r * 0.76, 0.015], [r * 0.60, 0.016], [r * 0.30, 0.012], [0.0, 0.014]], 18, c)
		"melon":
			# half of one, sliced where it lay: the slices lean on each other in the row they were cut in, the outer ones shorter
			var lean := deg_to_rad(52.0)
			for j in 8:
				var x := (j - 4.1) * r * 0.150
				var L := r * 0.62 * sqrt(1.0 - pow((j - 3.5) / 5.0, 2.0))
				p.push(Transform3D(Basis(Vector3.BACK, Vector3(cos(lean), sin(lean), 0.0), Vector3(-sin(lean), cos(lean), 0.0)), Vector3(x, 0.036, 0.0)))
				var A := PackedVector3Array()
				var B := PackedVector3Array()
				for i in 11:
					var t := PI * i / 10.0
					A.append(Vector3(-cos(t) * L, sin(t) * r * 0.27, r * 0.050))
					B.append(Vector3(-cos(t) * L, sin(t) * r * 0.27, -r * 0.050))
				p.rule("food.rind", A, B, -1.0)
				for s: float in [-1.0, 1.0]:
					var f := PackedVector2Array()
					for q in A:
						f.append(Vector2(q.x * 0.985, q.y * 0.97))
					for i in range(6, -1, -1):      # (where the seeds were)
						var t := PI * i / 6.0
						f.append(Vector2(-cos(t) * L * 0.72, sin(t) * r * 0.07))
					p.plate("food.melon", f, s * r * 0.049, {"back": s < 0.0})
				p.pop()
		"soup":
			turn(p, ware, [[r * 0.40, 0.03], [r * 0.62, 0.05], [r * 0.80, 0.12], [r * 0.84, 0.16], [r * 0.80, 0.162], [r * 0.74, 0.13]], 22)
			p.flat("food.soup", Cd.ring(22, r * 0.775), 0.140)
			for j in 9:
				var a := g.randf() * TAU
				p.ball("food.green" if j % 2 else "food.white", Vector3(cos(a), 0, sin(a)) * r * g.randf_range(0.1, 0.6) + Vector3(0, 0.141, 0), 0.014, 5, 0.4)
		_:      # pistachios: tan shells, a third of them sprung open and green inside
			var big := 0.0098 if r < 0.15 else 0.0125
			for j in mini(96, int(5200.0 * r * r / (big * 100.0)) + 30):
				var a := g.randf() * TAU
				var q := sqrt(g.randf())
				var at := Vector3(cos(a) * r * 0.66 * q, 0.034 + r * 0.30 * (1.0 - q) * g.randf_range(0.5, 1.0), sin(a) * r * 0.66 * q)
				var lie := Basis.from_euler(Vector3(g.randf_range(-0.7, 0.7), g.randf() * TAU, g.randf_range(-0.7, 0.7)))
				p.push(Transform3D(lie.scaled_local(Vector3(1.0, 0.66, 0.70)), at))
				p.ball("horn", Vector3.ZERO, big, 7)
				p.pop()
				if j % 3 == 0:
					p.push(Transform3D(lie.scaled_local(Vector3(0.80, 0.66, 0.26)), at))
					p.ball("food.pist", Vector3(0, big * 0.32, 0), big, 6)
					p.pop()
	return nm


## a ewer h high, a cup, a goblet
## what has just been turned about the piece's own middle gets the painting of the house's plates (cd_ware: where on it one is, in shares of its radius; on its underside 4 more)
static func as_ware(p: Cd, key: String, from: int, r: float) -> void:
	var b: Variant = p.buf(key)
	for i in range(from, b.v.size()):
		b.u[i] = Vector2(b.v[i].x, b.v[i].z) / r + (Vector2(4.0, 0.0) if b.n[i].y < -0.05 else Vector2.ZERO)


static func ewer(k: Cd, h := 0.34, key := G) -> String:
	var nm := "ewer_%s_%d" % [key, int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	turn(p, key, [[h * 0.17, 0.0], [h * 0.18, h * 0.03], [h * 0.09, h * 0.08], [h * 0.08, h * 0.12], [h * 0.20, h * 0.22], [h * 0.25, h * 0.34], [h * 0.22, h * 0.47], [h * 0.11, h * 0.58], [h * 0.065, h * 0.68], [h * 0.06, h * 0.80], [h * 0.09, h * 0.86], [h * 0.08, h * 0.90], [h * 0.03, h * 0.96], [h * 0.035, h * 0.98], [0.0, h]], 20)
	p.tube(key, Cd.bend(PackedVector3Array([Vector3(h * 0.22, h * 0.34, 0), Vector3(h * 0.40, h * 0.42, 0), Vector3(h * 0.36, h * 0.66, 0), Vector3(h * 0.48, h * 0.80, 0)]), h * 0.08, 4), h * 0.026, 7)
	p.tube(key, Cd.bend(PackedVector3Array([Vector3(-h * 0.20, h * 0.40, 0), Vector3(-h * 0.40, h * 0.52, 0), Vector3(-h * 0.34, h * 0.82, 0), Vector3(-h * 0.07, h * 0.82, 0)]), h * 0.12, 4), h * 0.018, 6)
	return nm


static func cup(k: Cd, key := G, h := 0.09) -> String:
	var nm := "cup_%s_%d" % [key, int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 25.0)
	turn(p, key, [[h * 0.30, 0.0], [h * 0.12, h * 0.08], [h * 0.10, h * 0.30], [h * 0.30, h * 0.42], [h * 0.42, h * 0.66], [h * 0.44, h], [h * 0.40, h], [h * 0.36, h * 0.66], [0.0, h * 0.5]], 14)
	return nm


## a round tray on folding legs, r across
static func tray_table(k: Cd, r := 0.42, h := 0.42, key := "brass") -> String:
	var nm := "tray_%s_%d_%d" % [key, int(r * 100), int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	turn(p, key, [[r * 0.94, h - 0.012], [r, h + 0.012], [r * 1.01, h + 0.022], [r * 0.985, h + 0.022], [r * 0.93, h], [0.0, h]], 32)
	p.flat(key, Cd.ring(32, r * 0.94), h - 0.012, false)
	for j in 6:
		var a := TAU * j / 6.0
		var b := a + TAU / 6.0 * 2.0
		p.tube("maho", PackedVector3Array([Vector3(cos(a), 0, sin(a)) * r * 0.72, Vector3(cos(b) * r * 0.72, h - 0.012, sin(b) * r * 0.72)]), 0.014, 6)
	p.sol_cyl(Vector3.ZERO, r * 0.9, h)
	return nm


## where people have gone: a paler way over a dark floor, through the points P (x, z), w metres broad
static func trodden(k: Cd, P: Array, w: float, y := 0.0) -> void:
	var line := PackedVector2Array()
	for j in P.size() - 1:
		var a: Vector2 = P[j]
		var b: Vector2 = P[j + 1]
		var a0: Vector2 = P[maxi(0, j - 1)]
		var b1: Vector2 = P[mini(P.size() - 1, j + 2)]
		for i in 8:
			line.append(a.cubic_interpolate(b, a0, b1, i / 8.0))
	line.append(P[P.size() - 1])
	var l := PackedVector3Array()
	var r := PackedVector3Array()
	for j in line.size():
		var t := (line[mini(j + 1, line.size() - 1)] - line[maxi(j - 1, 0)]).normalized()
		var n := Vector2(-t.y, t.x) * w * 0.5
		l.append(Vector3(line[j].x - n.x, y + 0.004, line[j].y - n.y))
		r.append(Vector3(line[j].x + n.x, y + 0.004, line[j].y + n.y))
	k.ribbon("worn.l", l, r)


## a stone hollowed by feet: a flat of its own in the stuff of the floor round it, level along its edges, and the polish that goes with it. r: its place (x, z). They stand
## side by side in z, facing x
static func hollow(k: Cd, key: String, r: Rect2, y: float, deep: float, uo := Vector2.ZERO, apart := 0.12, polish := "worn") -> void:
	var c := r.get_center()
	var low := func(p: Vector2) -> float:
		var q := p - c
		var u := q / (r.size * 0.5)
		var edge := pow(maxf(0.0, 1.0 - u.x * u.x), 2.0) * pow(maxf(0.0, 1.0 - u.y * u.y), 2.0)
		var two := exp(-pow((absf(q.y) - apart) / 0.115, 2.0) - pow(q.x / 0.21, 2.0))
		return deep * edge * minf(1.0, 0.62 * two + 0.62 * exp(-q.length_squared() / 0.13))
	for e in 2:
		var b: Variant = k.buf(key if e == 0 else polish)
		var n := 20
		var base: int = b.v.size()
		for j in n + 1:
			for i in n + 1:
				var p := r.position + r.size * Vector2(float(i) / n, float(j) / n)
				var h: float = low.call(p)
				var s := Vector3(float(low.call(p + Vector2(0.002, 0))) - h, 0.002, float(low.call(p + Vector2(0, 0.002))) - h).normalized()
				b.v.append(k.xf * Vector3(p.x, y - h + 0.0015 * e, p.y))
				b.n.append((k.xf.basis * s).normalized())
				var t: Vector3 = (k.xf.basis * Vector3(s.y, -s.x, 0.0)).normalized()
				b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
				b.u.append(p + uo if e == 0 else p - c)
		for j in n:
			for i in n:
				var a: int = base + j * (n + 1) + i
				b.i.append_array(PackedInt32Array([a, a + 1, a + n + 2, a, a + n + 2, a + n + 1]))


# ------------------------------------------------------------------ jars, beasts
## a big jar h high in glaze, its neck and foot of another
static func jar(k: Cd, h := 0.9, key := "gz.tq", trim := "gz.nv") -> String:
	var nm := "jar_%s_%s_%d" % [key, trim, int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	turn(p, trim, [[h * 0.17, 0.0], [h * 0.18, h * 0.02], [h * 0.17, h * 0.05], [h * 0.20, h * 0.12]], 28)
	turn(p, key, [[h * 0.20, h * 0.12], [h * 0.29, h * 0.34], [h * 0.335, h * 0.54], [h * 0.31, h * 0.70], [h * 0.22, h * 0.81]], 28)
	turn(p, G, [[h * 0.335, h * 0.53], [h * 0.345, h * 0.54], [h * 0.335, h * 0.555]], 28)
	turn(p, trim, [[h * 0.22, h * 0.81], [h * 0.16, h * 0.86], [h * 0.15, h * 0.92], [h * 0.19, h * 0.98], [h * 0.195, h], [h * 0.17, h], [h * 0.13, h * 0.92], [h * 0.12, h * 0.8]], 28)
	p.flat("obs", Cd.ring(20, h * 0.13), h * 0.86)
	p.sol_cyl(Vector3.ZERO, h * 0.33, h)
	return nm


## a jar from the coast, white and painted in blue once round: h high
static func painted_jar(k: Cd, h := 0.9, key := "ja.b") -> String:
	var nm := "pjar_%s_%d" % [key, int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	turn(p, "gz.wh", [[h * 0.165, 0.0], [h * 0.170, h * 0.02]], 36)
	var at := p.buf(key).u.size()
	turn(p, key, [[h * 0.170, h * 0.02], [h * 0.195, h * 0.12], [h * 0.275, h * 0.34], [h * 0.335, h * 0.55], [h * 0.325, h * 0.68], [h * 0.245, h * 0.79], [h * 0.165, h * 0.85], [h * 0.148, h * 0.91], [h * 0.180, h * 0.985], [h * 0.186, h]], 40)
	_wrap(p, key, at, h * 0.335)
	turn(p, "gz.wh", [[h * 0.186, h], [h * 0.168, h], [h * 0.132, h * 0.91], [h * 0.130, h * 0.82]], 36)
	p.flat("obs", Cd.ring(20, h * 0.14), h * 0.84)
	p.sol_cyl(Vector3.ZERO, h * 0.33, h)
	return nm


## the beast of the salt road: a glyptodont l long from its nose to its tail, facing +z. shell, skin: its stuffs; trim: the studs' rings
static func glyptodont(k: Cd, l := 2.4, shell := G, skin := "brz", trim := G) -> String:
	var nm := "glypt_%s_%s_%d" % [shell, skin, int(l * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var s := l / 3.0
	var R := Vector3(0.62, 0.78, 0.86) * s        # the shell: half its width, its height over its rim, half its length
	var y0 := 0.42 * s
	var rows: Array = []
	for j in 11:
		var t := j / 10.0
		var a := t * PI * 0.5
		var r := PackedVector3Array()
		for i in 33:
			var b := TAU * i / 32.0
			var q := pow(cos(a), 0.62)
			r.append(Vector3(cos(b) * R.x * q, y0 + R.y * pow(sin(a), 0.9), sin(b) * R.z * q - 0.02 * s))
		rows.append(r)
	p.sheet(shell, rows, true, -1.0)
	var rim := PackedVector3Array()
	for i in 33:
		var b := TAU * i / 32.0
		rim.append(Vector3(cos(b) * R.x * 1.01, y0, sin(b) * R.z * 1.01 - 0.02 * s))
	p.tube(trim, rim, 0.045 * s, 8)
	for i in 30:      # a fringe of bosses round the rim, and the rosettes of its plates in rows
		var b := TAU * (i + 0.5) / 30.0
		p.ball(trim, Vector3(cos(b) * R.x * 1.03, y0 + 0.01 * s, sin(b) * R.z * 1.03 - 0.02 * s), 0.055 * s, 8, 0.9)
	for lv in 7:
		var a := (lv + 0.75) / 7.6 * PI * 0.5
		var q := pow(cos(a), 0.62)
		var n := maxi(6, roundi(22.0 * q))
		for i in n:
			var b := TAU * (i + 0.5 * (lv % 2)) / n
			var c := Vector3(cos(b) * R.x * q, y0 + R.y * pow(sin(a), 0.9), sin(b) * R.z * q - 0.02 * s)
			var N := Vector3(cos(b) * q / R.x, sin(a) / R.y, sin(b) * q / R.z).normalized()
			var side := N.cross(Vector3.UP if absf(N.y) < 0.95 else Vector3.RIGHT).normalized()
			p.push(Transform3D(Basis(side, N, side.cross(N)), c))
			p.lathe(trim if (lv + i) % 3 == 0 else shell, v2([[0.086 * s, -0.012 * s], [0.078 * s, 0.012 * s], [0.046 * s, 0.016 * s], [0.020 * s, 0.032 * s], [0.0, 0.034 * s]]), 7)
			p.pop()
	p.push(Transform3D(Basis.from_scale(Vector3(1, 1, 1)), Vector3.ZERO))
	p.flat(skin, _oval(R.x * 0.97, R.z * 0.97, -0.02 * s), y0 - 0.005, false)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:      # stout legs, three toes a foot
			var c := Vector3(sx * 0.36 * s, 0, sz * 0.46 * s)
			turn(p, skin, [[0.155 * s, 0.0], [0.165 * s, 0.05 * s], [0.13 * s, 0.14 * s], [0.14 * s, 0.30 * s], [0.18 * s, 0.46 * s]], 14, c)
			for t in 3:
				p.ball(skin, c + Vector3((t - 1) * 0.085 * s, 0.035 * s, 0.13 * s), 0.05 * s, 8, 0.8)
	# the head: deep and blunt, under a cap of its own plates
	var hd := Vector3(0, y0 + 0.06 * s, R.z + 0.10 * s)
	var hr: Array = []
	for j in 8:
		var t := j / 7.0
		var z := hd.z - 0.18 * s + 0.50 * s * t
		var w: float = s * float([0.19, 0.215, 0.22, 0.205, 0.185, 0.17, 0.14, 0.0][j])
		var h2: float = s * float([0.20, 0.23, 0.235, 0.22, 0.20, 0.175, 0.13, 0.0][j])
		var r := PackedVector3Array()
		for i in 17:
			var b := TAU * i / 16.0
			r.append(Vector3(cos(b) * w, hd.y + sin(b) * h2 * (1.0 if sin(b) > 0.0 else 1.12) - 0.05 * s * t, z))
		hr.append(r)
	p.sheet(skin, hr, true, 1.0)
	for sx: float in [-1.0, 1.0]:
		p.ball("obs", Vector3(sx * 0.185 * s, hd.y + 0.06 * s, hd.z + 0.10 * s), 0.028 * s, 8)
		p.ball(skin, Vector3(sx * 0.15 * s, hd.y + 0.17 * s, hd.z - 0.09 * s), 0.055 * s, 8, 1.2)
		p.ball("obs", Vector3(sx * 0.06 * s, hd.y - 0.02 * s, hd.z + 0.305 * s), 0.024 * s, 6)
	for lv in 3:
		for i in 4 - lv:
			p.ball(trim, Vector3((i - (3 - lv) * 0.5) * 0.085 * s, hd.y + (0.215 - 0.016 * absf(i - (3 - lv) * 0.5)) * s - 0.028 * s * lv, hd.z - 0.04 * s + 0.11 * s * lv), 0.05 * s, 8, 0.6)
	# the tail, in rings
	for j in 6:
		var t := j / 5.0
		var c := Vector3(0, y0 + (0.05 - 0.17 * t) * s, -R.z - (0.02 + 0.52 * t) * s)
		p.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 - 0.35), c))
		var r := lerpf(0.17, 0.075, t) * s
		p.lathe(shell, v2([[r * 0.8, -0.05 * s], [r, -0.03 * s], [r, 0.03 * s], [r * 0.8, 0.07 * s], [0.0, 0.075 * s]]), 14)
		p.lathe(trim, v2([[r, -0.012 * s], [r * 1.10, 0.0], [r, 0.012 * s]]), 14)
		p.pop()
	p.pop()
	p.sol_box(-R.x, 0.0, -R.z, R.x, y0 + R.y, R.z + 0.4 * s)
	return nm


static func _oval(a: float, b: float, dz: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for j in 24:
		o.append(Vector2(cos(TAU * j / 24) * a, sin(TAU * j / 24) * b + dz))
	return o


# ------------------------------------------------------------------ small buildings
## a kiosk on n columns round a floor r across, its eaves at h, a dome on it. o: col, dome (keys), soffit, gores, drum, base (its plinth's height)
static func kiosk(k: Cd, r := 1.6, h := 2.6, n := 8, o := {}) -> String:
	var nm := "kiosk_%d_%d_%d_%s" % [int(r * 100), int(h * 100), n, str(o.get("name", ""))]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var col: String = o.get("col", "pt.wh")
	var gold: String = o.get("gold", G)
	var b: float = o.get("base", 0.25)
	p.prism(str(o.get("plinth", col)), Cd.ring(n, r * 1.18 / cos(PI / n), Vector2.ZERO, PI / n), 0.0, b)
	var cr := r * 0.062
	var q := Cd.new()
	var cn := q.column("twist" if o.get("twist", false) else "flute", h - b, cr, {"key": col, "gold": gold, "cap": cr * 1.9})
	for j in n:
		var a := TAU * (j + 0.5) / n
		p.put_flat(cn, Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * r, b, sin(a) * r)), q)
		p.sol_cyl(Vector3(cos(a) * r, 0, sin(a) * r), cr * 1.3, h)
	var ar: float = 2.0 * r * sin(PI / n)
	var head: String = o.get("head", "persian")
	var up := Cd.rise_of(head, ar * 0.84)
	for j in n:      # arches between them, seen from both sides
		var a := TAU * j / n
		var c := r * cos(PI / n)
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(cos(a) * c, h, sin(a) * c)))
		var hole := Cd.moved(Cd.outline(head, ar * 0.84, up + 0.5, 6), Vector2(0, -0.5))
		p.skin(str(o.get("face", col)), -ar * 0.5, ar * 0.5, 0.0, up + 0.16, [hole], cr * 0.8)
		p.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		p.skin(str(o.get("face", col)), -ar * 0.5, ar * 0.5, 0.0, up + 0.16, [hole], cr * 0.8)
		p.pop()
		var l := PackedVector3Array()
		var l2 := PackedVector3Array()
		for v in hole:
			if v.y > -0.01:
				l.append(Vector3(v.x, v.y, cr * 0.8))
				l2.append(Vector3(v.x, v.y, -cr * 0.8))
		p.rule(gold, l, l2, -1.0)
		p.pop()
	var ev := h + up + 0.16
	var ro := Cd.ring(n, r * 1.42 / cos(PI / n), Vector2.ZERO, 0.0)
	var ri := Cd.ring(n, r * 1.0 / cos(PI / n), Vector2.ZERO, 0.0)
	p.taper(str(o.get("eave", "rf.tq")), ro, ev - 0.16, ri, ev + 0.12, {"top": false, "bot": false})      # wide eaves against the sun
	p.taper(gold, ro, ev - 0.20, ro, ev - 0.16, {"top": false, "bot": false})
	p.flat(str(o.get("soffit", "pt.cr")), ro, ev - 0.20, false)
	var dr := r * 0.86
	var dh: float = o.get("drum", 0.3)
	turn(p, str(o.get("dkey", col)), [[dr * 1.02, ev + 0.10], [dr * 1.02, ev + 0.12 + dh]], n * 4)
	turn(p, gold, [[dr * 1.02, ev + 0.04 + dh], [dr * 1.08, ev + 0.08 + dh], [dr * 1.08, ev + 0.13 + dh], [dr * 0.98, ev + 0.17 + dh]], n * 4)
	var keys: Array = o.get("dome", ["gz.tq"])
	p.dome(keys, Vector3(0, ev + 0.14 + dh, 0), Cd.dome_prof(str(o.get("kind", "onion")), dr, dr * float(o.get("tall", 1.25)), 12), int(o.get("gores", n * 2)), {"lobe": o.get("lobe", 0.06), "per": 3})
	var f := Cd.new()
	p.put_flat(finial(f, r * 0.8, gold), Transform3D(Basis.IDENTITY, Vector3(0, ev + 0.10 + dh + dr * float(o.get("tall", 1.25)), 0)), f)
	return nm


## an oriel on brackets, w wide, out 0.9 m, its floor at y = 0, in the wall's frame: three lattice windows under a gilt roof
static func oriel(k: Cd, w := 2.4, h := 2.6, o := {}) -> String:
	var body: String = o.get("key", "maho")
	var ja: String = o.get("ja", "ja.k")
	var nm := "oriel_%s_%s_%d_%d" % [body, ja, int(w * 100), int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var d := 0.9
	var ol := v2([[-w * 0.5, 0.0], [-w * 0.5 + 0.35, d], [w * 0.5 - 0.35, d], [w * 0.5, 0.0]])
	for j in 4:      # brackets: the floor rides on four steps
		var t := (j + 1) / 4.0
		p.taper(body, Cd.scaled(ol, 0.30 + 0.62 * j / 4.0, Vector2(0, 0)), -0.20 * (4 - j), Cd.scaled(ol, 0.30 + 0.62 * t, Vector2(0, 0)), -0.20 * (3 - j), {"top": true, "bot": true})
	p.prism(G, Cd.scaled(ol, 1.03, Vector2.ZERO), -0.02, 0.05, {"bot": true})
	p.prism(body, ol, 0.05, 0.85, {"top": false})
	p.prism(G, Cd.scaled(ol, 1.02, Vector2.ZERO), 0.85, 0.90, {"bot": true})
	for j in 3:
		var a := ol[j]
		var b := ol[j + 1]
		var L := p.on_wall(a, b, Vector2(0, 20), 0.0)
		p.pop()
		p.push(Cd.wall_frame(a, b, (a + b) * 0.5 + Vector2((a + b).x, d) * 4.0, 0.90))
		var op := {"s": L * 0.5, "y": 0.10, "w": L - 0.30, "h": h - 1.35, "head": "cusp", "deep": 0.10, "rev": body, "fringe": G}
		p.skin(body, 0.0, L, 0.0, h - 1.0, [Cd.hole(op)])
		p.opening(op)
		p.quad(ja, Vector3(0.12, 0.05, -0.09), Vector3(L - 0.12, 0.05, -0.09), Vector3(L - 0.12, h - 1.2, -0.09), Vector3(0.12, h - 1.2, -0.09), Vector3.BACK)
		p.quad("obs", Vector3(0.02, 0.0, -0.40), Vector3(L - 0.02, 0.0, -0.40), Vector3(L - 0.02, h - 1.0, -0.40), Vector3(0.02, h - 1.0, -0.40), Vector3.BACK)
		p.pop()
	var ov := Cd.scaled(ol, 1.22, Vector2.ZERO)
	p.taper(str(o.get("roof", "rf.go")), ov, h - 0.12, Cd.scaled(ol, 0.35, Vector2.ZERO), h + 0.55, {"top": true})
	p.prism(G, ov, h - 0.18, h - 0.12, {"bot": true})
	var f := Cd.new()
	p.put_flat(finial(f, 0.7, G, false), Transform3D(Basis.IDENTITY, Vector3(0, h + 0.53, 0.16)), f)
	return nm


## a folding screen of n leaves, w wide in all, h high, standing in a zigzag along x
static func screen(k: Cd, ja := "ja.g", w := 2.4, h := 1.9, n := 4, frame := "lq.cr") -> String:
	var nm := "screen_%s_%s_%d_%d_%d" % [ja, frame, int(w * 100), int(h * 100), n]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var lw := w / n
	for j in n:
		var a := 0.30 if j % 2 == 0 else -0.30
		p.push(Transform3D(Basis(Vector3.UP, a), Vector3(-w * 0.5 + lw * (j + 0.5), 0, 0)))
		var hw := lw * 0.5 / cos(0.30)
		for s: float in [-1.0, 1.0]:
			p.bx(frame, minf(s * hw, s * (hw - 0.05)), 0.0, -0.02, maxf(s * hw, s * (hw - 0.05)), h, 0.02, 0.005)
		for q: Array in [[0.08, 0.16], [h * 0.34, h * 0.34 + 0.05], [h - 0.08, h]]:
			p.bx(frame, -hw + 0.05, q[0], -0.018, hw - 0.05, q[1], 0.018, 0.0, "ew")
		p.quad(ja, Vector3(-hw + 0.05, h * 0.34 + 0.05, 0), Vector3(hw - 0.05, h * 0.34 + 0.05, 0), Vector3(hw - 0.05, h - 0.08, 0), Vector3(-hw + 0.05, h - 0.08, 0), Vector3.BACK)
		p.bx(frame, -hw + 0.05, 0.16, -0.010, hw - 0.05, h * 0.34, 0.010, 0.0, "tbew")
		p.pop()
	p.sol_box(-w * 0.5, 0, -0.18, w * 0.5, h, 0.18)
	return nm


## a rope of beads or flowers sagging from a to b
static func garland(k: Cd, a: Vector3, b: Vector3, sag: float, keys: Array, r := 0.05) -> void:
	var L := a.distance_to(b) * 1.06
	var n := maxi(4, roundi(L / (r * 2.4)))
	for j in n + 1:
		var t := float(j) / n
		var nm := "bead_%s_%d" % [str(keys[j % keys.size()]), int(r * 1000)]
		if not k.has_part(nm):
			k.piece(nm, 50.0).ball(str(keys[j % keys.size()]), Vector3.ZERO, r, 7)
		k.put(nm, Transform3D(Basis(Vector3.UP, j * 1.3), a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)))


# ------------------------------------------------------------------ plaster in steps
## a rhombus whose sides are stairs, w by h about the origin, n steps a side, clockwise as one faces it
static func stepped(w: float, h: float, n: int) -> PackedVector2Array:
	var q: Array = []      # the quarter from the top round to the right
	for j in n:
		q.append(Vector2(w * 0.5 * (j + 0.5) / n, h * 0.5 * (n - j) / n))
		q.append(Vector2(w * 0.5 * (j + 0.5) / n, h * 0.5 * (n - j - 1) / n))
	q[q.size() - 1] = Vector2(w * 0.5 * (n - 0.5) / n, 0.0)
	var out := PackedVector2Array()
	for s: Vector2 in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1)]:
		var a := q.duplicate()
		a.pop_back()
		if s.x * s.y < 0.0:
			a.reverse()
		for p: Vector2 in a:
			out.append(p * s)
	return out


## an upright polygon standing out from the wall's face, from z0 to z1
static func raised(p: Cd, key: String, poly: PackedVector2Array, z0: float, z1: float, side := "") -> void:
	p.plate(key, poly, z1)
	var acc := 0.0
	var cw := 0.0
	for j in poly.size():
		cw += poly[j].cross(poly[(j + 1) % poly.size()])
	for j in poly.size():
		var a := poly[j]
		var b := poly[(j + 1) % poly.size()]
		var d := (b - a).normalized()
		var n := Vector2(-d.y, d.x) if cw < 0.0 else Vector2(d.y, -d.x)
		p.quad(side if side != "" else key, Vector3(a.x, a.y, z0), Vector3(b.x, b.y, z0), Vector3(b.x, b.y, z1), Vector3(a.x, a.y, z1), Vector3(n.x, n.y, 0))
		acc += a.distance_to(b)


## the Andean cross in plaster, one tray upon another, each in the next of `keys`, a gilt lip between: foot at the origin, w by h, 6 cm proud a tray
static func chakana(k: Cd, w: float, h: float, keys: Array, trays := 4, steps := 3, eye := "mi.g") -> String:
	var nm := "chak_%d_%d_%d_%d_%s" % [int(w * 100), int(h * 100), trays, steps, str(hash(keys) % 99999)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, h * 0.5, 0)))
	for j in trays:
		var f := 1.0 - float(j) / (trays + 0.35)
		var z0 := 0.0 if j == 0 else 0.055 * j - 0.01
		raised(p, "gilt", stepped(w * f, h * f, steps), z0, 0.055 * j + 0.030)
		raised(p, str(keys[j % keys.size()]), stepped(w * f - 0.05, h * f - 0.05, steps), 0.055 * j, 0.055 * j + 0.055)
	var r := minf(w, h) * 0.5 * (1.0 - float(trays) / (trays + 0.35)) + 0.10
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.055 * trays)))
	p.lathe_z("gilt", Vector3.ZERO, r, 0.05, 28)
	p.lathe_z(eye, Vector3(0, 0, 0.02), r * 0.74, 0.045, 28)
	p.pop()
	p.pop()
	return nm


## a towel, or a shirt's length of anything, hung by its middle on a peg (which is at the origin, and the wall behind it at z 0)
static func pegged(k: Cd, key: String, h := 0.62, wide := 0.30) -> String:
	var nm := "pegged_%s_%d_%d" % [key, int(h * 100), int(wide * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	cloth(p, key, wide * 1.5, h, 15, 14, func(u: float, v: float) -> Vector3:
		var t := smoothstep(0.0, 0.75, v)
		var fold := sin(u * TAU * 2.5 + 0.7) * lerpf(0.010, 0.030, t)
		return Vector3((u - 0.5) * lerpf(0.055, wide, t), 0.012 - v * h * (1.0 - 0.10 * absf(u - 0.5)) - absf(u - 0.5) * 0.12 * (1.0 - v), 0.050 + fold + 0.018 * sin(v * 5.0 + u * 2.0)), true, true)
	return nm


## a square of cloth laid over something round, r wide and with its head at y 0: its four corners hang lowest
static func over_round(k: Cd, key: String, w: float, r: float) -> void:
	cloth(k, key, w, w, 26, 26, func(u: float, v: float) -> Vector3:
		var q := Vector2(u - 0.5, v - 0.5) * w
		var d := q.length()
		if d <= r:
			return Vector3(q.x, 0.005, q.y)
		var over := d - r
		var a := q.angle()
		var o := q / d * (r + 0.008 + minf(1.0, over * 9.0) * (0.013 + 0.011 * sin(a * 11.0)) + over * 0.07)
		return Vector3(o.x, 0.005 - over * 0.97, o.y), true, true)
