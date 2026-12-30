extends RefCounted
## THE CHAIRS THAT EIGHTEEN KINGS HAVE GIVEN (2026-12-28), for the room of what was given (cd_cups_given.gd). Every one is a part of its own, standing on the ground, whoever sits in it
## looking to +z. What is cut out of one piece comes from tools/make_carved.py; the rest is turned, bent, laid and stretched here. What each of them has to be is written in
## cd_words.gd, "chair.*": if one of these changes, its note must follow. No two of them are of the same stuff.
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Beast := preload("res://citadel/cd_beast.gd")


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func throne(k: Cd, key: String) -> String:
	var nm := "thr_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	match key:
		"voth": _voth(k, p)
		"iziz": _iziz(k, p)
		"riders": _riders(k, p)
		"kimr": _kimr(k, p)
		"korona": _korona(k, p)
		"tabisti": _tabisti(k, p)
		"ria": _ria(k, p)
		"giants": _giants(k, p)
		"mepe": _mepe(k, p)
		"coyote": _coyote(k, p)
		"guari": _guari(k, p)
		"hykkousoi": _hykkousoi(k, p)
		"yuni": _yuni(k, p)
		"yonni": _yonni(k, p)
		"islander": _islander(k, p)
		"sheet":
			Beast.lay(p, "drape", "th.sheet")
			var b := p.buf("th.sheet")      # (a net of N by N points: its threads go with it)
			var n := roundi(sqrt(b.u.size()))
			for i in b.u.size():
				b.u[i] = Vector2((i / n) * 3.05 / (n - 1), (i % n) * 2.75 / (n - 1))
	return nm


## a line drawn through points without a corner in it
static func curve(pts: PackedVector3Array, n := 6) -> PackedVector3Array:
	var out := PackedVector3Array()
	var m := pts.size()
	for i in m - 1:
		var a := pts[maxi(i - 1, 0)]
		var b := pts[i]
		var c := pts[i + 1]
		var d := pts[mini(i + 2, m - 1)]
		for j in n:
			var t := float(j) / n
			out.append(0.5 * (2.0 * b + (c - a) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (3.0 * b - a - 3.0 * c + d) * t * t * t))
	out.append(pts[m - 1])
	return out


## how thick it is on the way: from one to the next as evenly
static func thick(r: Array, n: int) -> Array:
	var out: Array = []
	for i in n:
		var t := float(i) / (n - 1) * (r.size() - 1)
		var j := mini(int(t), r.size() - 2)
		out.append(lerpf(r[j], r[j + 1], t - j))
	return out


static func bent(p: Cd, key: String, pts: PackedVector3Array, r: Array, seg := 12, n := 6) -> void:
	var c := curve(pts, n)
	p.tube(key, c, thick(r, c.size()), seg, true)


## a board of any outline, its front at z1 and its back at z0
static func board(p: Cd, key: String, poly: PackedVector2Array, z0: float, z1: float) -> void:
	var l := PackedVector2Array()
	for q in poly:
		l.append(v2(q.x, -q.y))
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.prism(key, l, z0, z1, {"bot": true})
	p.pop()


## faces of one's own: rows of points, with a normal and a pair of numbers each
static func _faces(p: Cd, key: String, v: Array, nn: Array, u: Array, cols: int) -> void:
	var b := p.buf(key)
	var base := b.v.size()
	for i in v.size():
		var n: Vector3 = (p.xf.basis * (nn[i] as Vector3)).normalized()
		var t := (p.xf.basis * ((v[mini(i + 1, v.size() - 1)] as Vector3) - (v[maxi(i - 1, 0)] as Vector3))).normalized() if cols > 1 else Vector3.RIGHT
		b.v.append(p.xf * (v[i] as Vector3))
		b.n.append(n)
		b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
		b.u.append(u[i])
	for r in v.size() / cols - 1:
		for c in cols - 1:
			var a := base + r * cols + c
			for q: int in [a, a + cols, a + 1, a + 1, a + cols, a + cols + 1]:
				b.i.append(q)


## a feather: from `at` along `dir`, its face to `up`, L long, w half as broad, drooping by `bend` at its end
static func feather(p: Cd, key: String, at: Vector3, dir: Vector3, up_: Vector3, L: float, w: float, bend := 0.0, which := 0) -> void:
	var up := up_.rotated(dir, 0.42 * sin(which * 2.4 + 1.0))
	var side := dir.cross(up).normalized()
	var v: Array = []
	var nn: Array = []
	var u: Array = []
	for r in 15:
		var t := r / 14.0
		var c := at + dir * L * (t - 0.10 * bend * t * t) + up * (0.05 * L * sin(t * 2.4)) + Vector3(0, -bend * L * 0.55 * t * t * t, 0)
		var half := w * (0.16 + 0.84 * smoothstep(0.02, 0.24, t)) * pow(maxf(0.0, 1.0 - pow(maxf(0.0, t - 0.55) / 0.45, 3.0)), 0.5) if t < 1.0 else 0.002
		for s: float in [-1.0, 0.0, 1.0]:
			v.append(c + side * s * half - up * absf(s) * half * 0.22)
			nn.append((up + side * s * 0.38).normalized())
			u.append(v2(s + 4.0 * which, t))
	_faces(p, key, v, nn, u, 3)


static func ring8(r: float) -> PackedVector2Array:
	return Cd.ring(8, r, Vector2.ZERO, PI / 8.0)


# ------------------------------------------------------------------ Voth: eight sides, a sun, and a roof over the sun; and what they had to leave off is a pin with nothing on it
static func _voth(k: Cd, p: Cd) -> void:
	for q: Array in [[0.92, 0.0, 0.15], [0.76, 0.15, 0.30]]:
		p.prism("obs.k", ring8(q[0]), q[1], q[2])
		for i in 8:
			var a := ring8(float(q[0]) + 0.004)[i]
			var b := ring8(float(q[0]) + 0.004)[(i + 1) % 8]
			p.tube("gilt.2", PackedVector3Array([Vector3(a.x, float(q[2]) - 0.012, a.y), Vector3(b.x, float(q[2]) - 0.012, b.y)]), 0.010, 6)
	p.prism("gsun.s", ring8(0.47), 0.30, 0.745)
	var ap := 0.47 * cos(PI / 8.0)
	var w := 2.0 * 0.47 * sin(PI / 8.0)
	for i in 8:
		p.push(Transform3D(Basis(Vector3.UP, i * PI * 0.25), Vector3.ZERO))      # (the side to +z is where the feet hang)
		var from := absi(((i + 4) % 8) - 4)      # how far round from the front
		# a step up and a step down, raised out of a red ground
		p.quad("lq.#4a1512", Vector3(-w * 0.42, 0.35, ap + 0.004), Vector3(w * 0.42, 0.35, ap + 0.004), Vector3(w * 0.42, 0.70, ap + 0.004), Vector3(-w * 0.42, 0.70, ap + 0.004), Vector3.BACK)
		for j in 4:
			p.bx("gilt.2", -w * (0.40 - 0.10 * j), 0.36 + 0.040 * j, ap, w * (0.40 - 0.10 * j), 0.40 + 0.040 * j, ap + 0.016, 0.003, "n")
			p.bx("gilt.2", -w * (0.40 - 0.10 * j), 0.65 - 0.040 * j, ap, w * (0.40 - 0.10 * j), 0.69 - 0.040 * j, ap + 0.016, 0.003, "n")
		if from >= 2:
			var h: float = [0.0, 0.0, 1.02, 1.30, 1.58][from]
			p.bx("gsun.s", -w * 0.5, 0.745, ap - 0.045, w * 0.5, h, ap, 0.006)
			p.bx("gilt.2", -w * 0.5 - 0.008, h, ap - 0.055, w * 0.5 + 0.008, h + 0.035, ap + 0.010, 0.006)
			p.quad("lq.#4a1512", Vector3(w * 0.40, 0.80, ap - 0.0475), Vector3(-w * 0.40, 0.80, ap - 0.0475), Vector3(-w * 0.40, h - 0.05, ap - 0.0475), Vector3(w * 0.40, h - 0.05, ap - 0.0475), Vector3.FORWARD)
			for j in int((h - 0.86) / 0.105):
				var y := 0.85 + 0.105 * j
				for s in 3:
					p.bx("gilt.2", -w * (0.34 - 0.10 * s), y + 0.022 * s, ap - 0.060, w * (0.34 - 0.10 * s), y + 0.022 * (s + 1), ap - 0.046, 0.002, "s")
		# reeds that carry the roof; the two in front stand aside for the knees
		if i != 0:
			var c := Vector3(0.80 * sin(-PI / 8.0), 0.0, 0.80 * cos(-PI / 8.0))
			if i != 1:
				p.lathe_at("gilt.2", v2(c.x, c.z), PackedVector2Array([v2(0.050, 0.30), v2(0.054, 0.33), v2(0.036, 0.36), v2(0.026, 0.40), v2(0.023, 1.1), v2(0.022, 2.22), v2(0.036, 2.26), v2(0.052, 2.34)]), 12)
				for y: float in [0.72, 1.18, 1.64, 2.08]:
					p.lathe_at("obs.k", v2(c.x, c.z), PackedVector2Array([v2(0.024, y), v2(0.033, y + 0.010), v2(0.033, y + 0.030), v2(0.024, y + 0.040)]), 12)
		p.pop()
	# the roof
	for j in 6:
		var r := 1.00 - 0.155 * j
		p.prism("gsun.s" if j % 2 == 0 else "lq.#4a1512", ring8(r), 2.34 + 0.075 * j, 2.34 + 0.075 * (j + 1) + 0.002, {"bot": j == 0})
		p.sweep("gilt.2", ring8(r), PackedVector2Array([v2(0.0, 0.0), v2(0.016, 0.004), v2(0.016, 0.020), v2(0.0, 0.024)]), 2.34 + 0.075 * j + 0.050, {"closed": true})
	for i in 40:      # its eaves: tongues of gold, close together
		var a := TAU * (i + 0.5) / 40.0
		var r := 1.0 * cos(PI / 8.0) / cos(fposmod(a, PI * 0.25) - PI / 8.0) - 0.012
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(cos(a) * r, 2.345, sin(a) * r)))
		board(p, "gilt.2", PackedVector2Array([v2(-0.030, 0.0), v2(-0.030, -0.055), v2(-0.018, -0.082), v2(0.0, -0.092), v2(0.018, -0.082), v2(0.030, -0.055), v2(0.030, 0.0)]), -0.003, 0.003)
		p.pop()
	# the pin, and beside it the holes for two more
	p.bx("spru", -0.030, 2.79, -0.030, 0.030, 2.965, 0.030, 0.003)
	for s: float in [-1.0, 1.0]:
		p.lathe_at("void", v2(s * 0.115, 0.0), PackedVector2Array([v2(0.022, 2.7925), v2(0.0, 2.7925)]), 12)
	# the sun
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.965, -0.40)))
	p.bx("gsun", -0.030, -0.40, -0.035, 0.030, -0.16, -0.005, 0.004)
	for i in 32:
		var a := TAU * i / 32.0
		var u := Vector3(cos(a), sin(a), 0)
		var n := Vector3(-sin(a), cos(a), 0)
		var l: float = [0.345, 0.255][i % 2]
		var b := 0.0165
		for s: float in [1.0, -1.0]:
			p.face("gilt.2", PackedVector3Array([u * 0.165 + n * b * s, u * l, u * 0.165 + Vector3(0, 0, 0.017)]), (Vector3(0, 0, 1) + n * s * 0.9).normalized())
			p.face("gsun", PackedVector3Array([u * 0.165 + n * b * s, u * l, u * 0.165 - Vector3(0, 0, 0.017)]), (Vector3(0, 0, -1) + n * s * 0.9).normalized())
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("gsun", PackedVector2Array([v2(0.0, -0.030), v2(0.150, -0.022), v2(0.172, 0.0), v2(0.172, 0.012), v2(0.158, 0.022), v2(0.146, 0.012), v2(0.128, 0.012), v2(0.118, 0.022), v2(0.106, 0.014), v2(0.060, 0.034), v2(0.0, 0.040)]), 48)
	p.pop()
	p.pop()
	p.put_flat(Parts.cushion(k, "vt.#3a1d55", 0.60, 0.58, 0.13, "gilt.2"), Transform3D(Basis.IDENTITY, Vector3(0, 0.745, 0.01)), k)


# ------------------------------------------------------------------ Iziz: a chair of white ribs that go on upward until they meet, as their city does
static func _iziz(k: Cd, p: Cd) -> void:
	for q: Array in [[0.80, 0.0, 0.055], [0.70, 0.060, 0.115]]:
		p.lathe("cal", PackedVector2Array([v2(q[0], q[1]), v2(q[0], q[2]), v2(float(q[0]) - 0.012, float(q[2]) + 0.005)]), 48)
		p.flat("cal", Cd.ring(48, float(q[0]) - 0.012), float(q[2]) + 0.005, true)
	for j in 7:
		var z := -0.27 + 0.09 * j
		for s: float in [-1.0, 1.0]:
			var x := s * (1.0 if j % 2 == 0 else -1.0)
			bent(p, "ivo", PackedVector3Array([Vector3(-0.47 * x, 0.13, z), Vector3(-0.44 * x, 0.19, z), Vector3(-0.27 * x, 0.325, z), Vector3(0.0, 0.430, z + 0.010 * x), Vector3(0.27 * x, 0.540, z), Vector3(0.425 * x, 0.690, z), Vector3(0.462 * x, 0.830, z), Vector3(0.418 * x, 0.915, z), Vector3(0.360 * x, 0.885, z)]), [0.020, 0.022, 0.021, 0.024, 0.020, 0.018, 0.016, 0.014, 0.010], 10, 5)
		p.lathe_z("gilt.2", Vector3(0, 0.430, z + 0.040), 0.030, 0.014, 14)
	for s: float in [-1.0, 1.0]:
		p.bx("ivo", s * 0.47 - 0.035, 0.118, -0.33, s * 0.47 + 0.035, 0.150, 0.33, 0.010)
		p.tube("gilt.2", PackedVector3Array([Vector3(s * 0.360, 0.885, -0.29), Vector3(s * 0.360, 0.885, 0.29)]), 0.012, 8, true)
	# eleven ribs behind, that lean out and come together
	for i in 11:
		var x := (i - 5) / 5.0
		var e := absf(x)
		bent(p, "ivo", PackedVector3Array([Vector3(x * 0.33, 0.30, -0.285), Vector3(x * 0.345, 0.62, -0.300), Vector3(x * 0.420, 1.12, -0.345), Vector3(x * 0.452, 1.62, -0.420), Vector3(x * 0.400, 2.10, -0.510), Vector3(x * 0.270, 2.52, -0.590), Vector3(x * 0.110, 2.84, -0.645), Vector3(0.0, 3.03, -0.665)]),
			[0.019 + 0.006 * e, 0.018 + 0.006 * e, 0.017 + 0.005 * e, 0.015 + 0.004 * e, 0.013, 0.011, 0.009, 0.004], 9, 5)
	for q: Array in [[1.50, 0.450, -0.402], [1.80, 0.440, -0.455], [2.10, 0.400, -0.510], [2.38, 0.318, -0.564], [2.62, 0.226, -0.608]]:
		var hoop := PackedVector3Array()
		for c in 13:
			var x := -1.0 + c / 6.0
			hoop.append(Vector3(x * float(q[1]), float(q[0]) + 0.10 * (1.0 - x * x), float(q[2]) + 0.012))
		p.tube("gilt.2", hoop, 0.0075, 7)
	p.lathe_at("gilt.2", v2(0, -0.665), PackedVector2Array([v2(0.012, 2.93), v2(0.024, 2.955), v2(0.012, 2.985), v2(0.007, 3.06), v2(0.0, 3.13)]), 14)
	# what one leans on: orange velvet, drawn in with buttons
	var rows: Array = []
	for j in 41:
		var t := j / 40.0
		var row := PackedVector3Array()
		var y := 0.56 + 0.86 * t
		var half := lerpf(0.315, 0.395, t) * (1.0 - 0.10 * pow(t, 8.0))
		for c in 33:
			var x := -1.0 + c / 16.0
			var u := x * 3.0
			var v := t * 5.0
			var d := 9.0
			for g in 2:
				var a := u - roundf(u - 0.5 * g) - 0.5 * g
				var b := (v - roundf(v - 0.5 * g) - 0.5 * g) * 1.0
				d = minf(d, sqrt(a * a + b * b))
			var swell := 0.055 * pow(clampf((1.0 - pow(absf(x), 6.0)) * (1.0 - pow(absf(2.0 * t - 1.0), 10.0)), 0.0, 1.0), 0.5)
			row.append(Vector3(x * half, y + 0.05 * (1.0 - x * x) * t, -0.300 - 0.085 * t * t - 0.020 * t + swell * (0.62 + 0.38 * smoothstep(0.0, 0.34, d))))
		rows.append(row)
	p.sheet("vt.#983f12", rows, false, 1.0, true)
	for j in range(1, 10):
		for i in range(-2, 3):
			var x := float(i) if j % 2 == 0 else i + 0.5
			if absf(x) > 2.6:
				continue
			var t := j / 10.0
			var half := lerpf(0.315, 0.395, t)
			p.ball("gilt.2", Vector3(x / 3.0 * half, 0.56 + 0.86 * t + 0.05 * (1.0 - x * x / 9.0) * t, -0.300 - 0.085 * t * t - 0.020 * t + 0.036), 0.0085, 8)
	p.bx("ivo", -0.36, 0.475, -0.31, 0.36, 0.505, 0.33, 0.010)
	p.put_flat(Parts.cushion(k, "vt.#983f12", 0.68, 0.60, 0.14, "gilt.2"), Transform3D(Basis.IDENTITY, Vector3(0, 0.505, 0.015)), k)


# ------------------------------------------------------------------ the Beast Riders: a saddle on ribs, and nowhere to sit upright
static func _riders(k: Cd, p: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		bent(p, "maho", PackedVector3Array([Vector3(s * 0.26, 0.33, 0.80), Vector3(s * 0.315, 0.16, 0.76), Vector3(s * 0.345, 0.055, 0.56), Vector3(s * 0.350, 0.036, 0.0), Vector3(s * 0.345, 0.055, -0.56), Vector3(s * 0.315, 0.18, -0.78), Vector3(s * 0.26, 0.37, -0.82)]), [0.020, 0.032, 0.036, 0.037, 0.036, 0.032, 0.018], 12, 6)
		for j in 7:
			var z := -0.42 + 0.14 * j
			var f := 1.0 - 0.10 * absf(j - 3.0) / 3.0
			bent(p, "th.bone", PackedVector3Array([Vector3(s * 0.02, 0.612, z), Vector3(s * 0.155 * f, 0.602, z), Vector3(s * 0.280 * f, 0.500, z + 0.010), Vector3(s * 0.326 * f, 0.340, z + 0.015), Vector3(s * 0.332 * f, 0.180, z + 0.010), Vector3(s * 0.345, 0.050, z)]), [0.024, 0.023, 0.020, 0.018, 0.017, 0.020], 10, 5)
			p.tube("rope", PackedVector3Array([Vector3(s * 0.345 - 0.040, 0.040, z - 0.012), Vector3(s * 0.345, 0.078, z), Vector3(s * 0.345 + 0.040, 0.040, z + 0.012)]), 0.008, 5)
		# a stirrup, and what it hangs by
		p.strap("le.#33200f", PackedVector3Array([Vector3(s * 0.392, 0.46, 0.075), Vector3(s * 0.408, 0.36, 0.080), Vector3(s * 0.408, 0.235, 0.080)]), PackedVector3Array([Vector3(s, 0.2, 0), Vector3(s, 0, 0), Vector3(s, 0, 0)]), 0.034, 0.004)
		var hoop := PackedVector3Array()
		for c in 15:
			var a := PI * (-0.12 + 1.24 * c / 14.0)
			hoop.append(Vector3(s * 0.404, 0.158 + 0.078 * sin(a), 0.080 + 0.068 * cos(a)))
		p.tube("bron", hoop, 0.0085, 8, true)
		p.bx("bron", s * 0.404 - 0.030, 0.118, 0.014, s * 0.404 + 0.030, 0.130, 0.146, 0.003)
	p.tube("maho", PackedVector3Array([Vector3(0, 0.600, -0.60), Vector3(0, 0.612, -0.3), Vector3(0, 0.612, 0.3), Vector3(0, 0.600, 0.56)]), 0.030, 10, true)
	# the blanket under it
	Parts.cloth(p, "kl.awayo", 0.62, 1.10, 10, 26, func(u: float, v: float) -> Vector3:
		var a := (v - 0.5) * 2.75
		return Vector3(sin(a) * (0.350 + 0.022 * absf(a) / 1.37), 0.290 + cos(a) * 0.352 - 0.055 * smoothstep(1.0, 1.37, absf(a)), (u - 0.5) * 0.86 + 0.010 * sin(v * 23.0)), true)
	p.push(Transform3D(Basis.from_scale(Vector3(1.15, 1.06, 1.0)), Vector3(0, 0.032, 0)))
	Beast.lay(p, "carved.b", "th.saddle")
	p.pop()
	# the crest: held in a comb of bone behind the high end, and stiff. Three rows: short red ones, blue ones, and behind them those as long as an arm
	var c := Vector3(0, 1.07, -0.540)
	var comb := PackedVector3Array()
	for i in 17:
		var a := lerpf(-1.32, 1.32, i / 16.0)
		comb.append(c + Vector3(sin(a) * 0.245, cos(a) * 0.150 - 0.02, -0.010))
	p.tube("th.bone", comb, 0.024, 9, true)
	var lot := 0
	for q: Array in [["quill.g", 23, 1.42, 1.22, 0.36, 0.046, -0.030, 0.05], ["quill.b", 20, 1.30, 0.62, 0.12, 0.044, -0.014, 0.0], ["quill.r", 25, 1.34, 0.27, 0.02, 0.034, 0.004, 0.0]]:
		for i in int(q[1]):
			var a := lerpf(-float(q[2]), float(q[2]), i / (float(q[1]) - 1.0)) + 0.020 * sin(i * 5.1)
			var d := Vector3(sin(a), cos(a), -0.20 + 0.035 * sin(i * 3.3)).normalized()
			var up := (Vector3(0, 0.0, 1) - d * d.z).normalized()
			var l: float = float(q[3]) - float(q[4]) * absf(a) / 1.4 - 0.07 * absf(sin(i * 1.9))
			feather(p, q[0], c + Vector3(sin(a) * 0.235, cos(a) * 0.140 - 0.02, float(q[6]) - 0.004 * (i % 3)), d, up, l, q[5], q[7], lot)
			lot += 1
	for i in 15:
		var a := lerpf(-1.24, 1.24, i / 14.0)
		p.ball("gz.tq", c + Vector3(sin(a) * 0.245, cos(a) * 0.150 - 0.02, 0.016), 0.013, 8)


# ------------------------------------------------------------------ the Kimr: two tusks, and the skull of an ox
static func _kimr(k: Cd, p: Cd) -> void:
	var slab := PackedVector2Array()
	for i in 13:
		var a := TAU * i / 13.0
		slab.append(v2(cos(a) * (0.86 + 0.05 * sin(i * 2.3)), sin(a) * (0.74 + 0.05 * sin(i * 3.1 + 1.0)) - 0.02))
	p.prism("th.slab", slab, 0.0, 0.13)
	for s: float in [-1.0, 1.0]:
		bent(p, "ivo.t", PackedVector3Array([Vector3(s * 0.33, 0.06, -0.60), Vector3(s * 0.47, 0.24, -0.56), Vector3(s * 0.660, 0.420, -0.30), Vector3(s * 0.755, 0.560, 0.06), Vector3(s * 0.720, 0.760, 0.44), Vector3(s * 0.570, 1.040, 0.66), Vector3(s * 0.370, 1.330, 0.66), Vector3(s * 0.230, 1.540, 0.52)]), [0.098, 0.102, 0.100, 0.092, 0.078, 0.058, 0.036, 0.007], 18, 7)
		for t: float in [0.30, 0.37]:
			var hoop := PackedVector3Array()
			for c in 15:
				var a := TAU * c / 14.0
				hoop.append(Vector3(s * (0.56 + (t - 0.30) * 1.1), t + 0.03, -0.46 + (t - 0.30) * 1.5) + Vector3(s * 0.55 * cos(a), sin(a), -0.62 * cos(a)) * 0.108)
			p.tube("rope", hoop, 0.012, 6)
		# two posts of bog oak carry the head
		bent(p, "oak.d", PackedVector3Array([Vector3(s * 0.30, 0.10, -0.50), Vector3(s * 0.27, 0.70, -0.535), Vector3(s * 0.235, 1.30, -0.585), Vector3(s * 0.21, 1.86, -0.640)]), [0.052, 0.046, 0.043, 0.036], 10, 5)
		# horns, as long as a man
		bent(p, "horn.k", PackedVector3Array([Vector3(s * 0.36, 1.935, -0.555), Vector3(s * 0.52, 1.975, -0.545), Vector3(s * 0.76, 2.010, -0.480), Vector3(s * 0.98, 2.120, -0.360), Vector3(s * 1.08, 2.330, -0.250), Vector3(s * 1.03, 2.560, -0.200), Vector3(s * 0.93, 2.720, -0.190)]), [0.082, 0.086, 0.078, 0.064, 0.046, 0.024, 0.005], 16, 7)
	for q: Array in [[0.30, 0.36], [0.62, 0.33], [0.93, 0.31]]:
		p.tube("oak.d", PackedVector3Array([Vector3(-float(q[1]), q[0], -0.545 - 0.03 * float(q[0])), Vector3(float(q[1]), q[0], -0.545 - 0.03 * float(q[0]))]), 0.028, 8, true)
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.13), Vector3(0, 1.015, -0.505)))
	Beast.lay(p, "carved.s", "th.skull")
	p.pop()
	# the seat: a block, and the hide of the same beast thrown over it and over the bars behind
	p.bx("oak.d", -0.42, 0.13, -0.40, 0.42, 0.43, 0.26, 0.03)
	Parts.cloth(p, "fur.y", 1.10, 2.1, 35, 84, func(u: float, v: float) -> Vector3:
		var x := (u - 0.5) * 2.0
		var s := v * 2.06
		var e := 1.0 if x > 0.0 else -1.0
		# (an ox has legs, and they are on it still)
		var w := 0.455 + 0.045 * sin(v * 9.0 + e) + 0.030 * sin(v * 23.0 + 2.0 * e) + 0.016 * sin(v * 61.0 + 3.0 * e) + 0.17 * exp(-pow((v - 0.245 - 0.01 * e) / 0.040, 2.0)) + 0.18 * exp(-pow((v - 0.815 + 0.012 * e) / 0.045, 2.0))
		var at := Vector3.ZERO
		if s < 0.22:
			at = Vector3(0, 0.750 + s, -0.620)
		elif s < 0.36:
			var a := (s - 0.22) / 0.14 * PI
			at = Vector3(0, 0.970 + 0.030 * sin(a), -0.553 - 0.067 * cos(a))
		elif s < 0.80:
			at = Vector3(0, 0.970 - (s - 0.36), -0.486 + 0.03 * (s - 0.36))
		elif s < 0.92:
			var a := (s - 0.80) / 0.12 * PI * 0.5
			at = Vector3(0, 0.450 + 0.080 * (1.0 - sin(a)), -0.473 + 0.080 * (1.0 - cos(a)))
		elif s < 1.62:
			at = Vector3(0, 0.450, -0.393 + (s - 0.92))
		elif s < 1.72:
			var a := (s - 1.62) / 0.10 * PI * 0.5
			at = Vector3(0, 0.450 - 0.064 * (1.0 - cos(a)), 0.307 + 0.064 * sin(a))
		else:
			at = Vector3(0, 0.386 - (s - 1.72), 0.371 - 0.02 * (s - 1.72))
		var flat_ := smoothstep(0.84, 0.96, s) * smoothstep(1.76, 1.60, s)
		var over := maxf(0.0, absf(x) * w - 0.425)
		at.x = signf(x) * minf(absf(x) * w, 0.425 + over * (1.0 - 0.85 * flat_))
		at.y -= over * (0.95 * flat_ + 0.55 * smoothstep(0.84, 0.70, s))
		at.y = maxf(at.y, 0.142 + 0.01 * absf(x))
		return at + Vector3(0, 0.005 * sin(u * 31.0 + v * 17.0), 0.007 * sin(u * 23.0 - v * 29.0)), true, true)


# ------------------------------------------------------------------ Korona: a table mountain, and five pipes for the wind. Not a nail in it
static func _korona(_k: Cd, p: Cd) -> void:
	Beast.lay(p, "carved.k", "th.mesa")
	for a: float in [1.24, 2.38, 0.22, -1.30, -2.55]:      # (tools/make_carved.py FALLS: there is a gully for each)
		var r := pow(pow(absf(cos(a)) / 0.405, 3.0) + pow(absf(sin(a)) / 0.335, 3.0), -1.0 / 3.0) * (1.0 + 0.055 * sin(a * 3.0 + 0.7) + 0.030 * sin(a * 5.0 + 2.0))
		for j in 3:
			var b := a + 0.020 * (j - 1)
			var o := Vector3(cos(b), 0, sin(b))
			p.tube("pearl", PackedVector3Array([o * (r - 0.115) + Vector3(0, 0.452, 0), o * (r - 0.072) + Vector3(0, 0.452, 0), o * (r - 0.050) + Vector3(0, 0.436, 0), o * (r - 0.040) + Vector3(0, 0.33, 0), o * (r - 0.034 + 0.004 * j) + Vector3(0, 0.215, 0)]), 0.0032, 6, true)
	var long := [1.16, 1.46, 1.80, 1.56, 1.24]
	for i in 5:
		var r: float = [0.058, 0.064, 0.070, 0.062, 0.056][i]
		var h: float = long[i]
		p.push(Transform3D(Basis(Vector3.RIGHT, -0.10) * Basis(Vector3.BACK, -0.030 * (i - 2)), Vector3((i - 2) * 0.142, 0.16, -0.395)))
		var prof := PackedVector2Array([v2(r * 0.96, 0.0)])
		var y := 0.0
		var step := 0.30 - 0.018 * i
		var knots: Array = []
		while y + step < h - 0.05:
			y += step
			step *= 0.93
			knots.append(y)
			prof.append_array(PackedVector2Array([v2(r, y - 0.016), v2(r * 1.10, y - 0.006), v2(r * 1.10, y + 0.002), v2(r * 0.985, y + 0.009), v2(r, y + 0.030)]))
		prof.append_array(PackedVector2Array([v2(r, h), v2(r * 0.80, h), v2(r * 0.80, h - 0.16)]))
		p.lathe("bamb.o", prof, 20)
		p.lathe("void", PackedVector2Array([v2(r * 0.80, h - 0.16), v2(0.0, h - 0.16)]), 20)
		# its mouth: a notch cut to a lip, and dark behind
		var ym: float = knots[1] + 0.075
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, ym, 0)))
		p.quad("void", Vector3(-r * 0.60, -0.012, r * 0.90), Vector3(r * 0.60, -0.012, r * 0.90), Vector3(r * 0.60, 0.024, r * 0.90), Vector3(-r * 0.60, 0.024, r * 0.90), Vector3.BACK)
		p.bx("bamb.o", -r * 0.66, 0.024, r * 0.58, r * 0.66, 0.092, r * 1.05, 0.004, "n")
		p.bx("bamb.o", -r * 0.66, -0.050, r * 0.58, r * 0.66, -0.012, r * 1.05, 0.004, "n")
		for s: float in [-1.0, 1.0]:
			p.bx("bamb.o", minf(s * r * 0.58, s * r * 0.86), -0.012, r * 0.35, maxf(s * r * 0.58, s * r * 0.86), 0.024, r * 1.03, 0.003, "n")
		p.pop()
		p.pop()
	# bound twice, with a band that somebody has woven for it
	for q: Array in [[0.70, 0.36], [1.12, 0.40]]:
		var pts := PackedVector3Array()
		var nn := PackedVector3Array()
		for c in 33:
			var a := TAU * c / 32.0
			var x := signf(cos(a)) * pow(absf(cos(a)), 0.42) * (float(q[1]) + 0.02)
			var zz := signf(sin(a)) * pow(absf(sin(a)), 0.42) * 0.076
			pts.append(Vector3(x, float(q[0]) + 0.014 * sin(a * 2.0), -0.395 - 0.100 * (float(q[0]) - 0.16) + zz))
			nn.append(Vector3(cos(a) * 0.5, 0, sin(a)).normalized())
		p.strap("kl.awayo", pts, nn, 0.072, 0.006)
		for c in 5:
			p.tube("wo.#46140f", PackedVector3Array([Vector3(-float(q[1]) - 0.015, float(q[0]) - 0.03, -0.36 + 0.02 * c), Vector3(-float(q[1]) - 0.030, float(q[0]) - 0.14 - 0.02 * (c % 3), -0.36 + 0.026 * c)]), 0.0055, 5, true)


# ------------------------------------------------------------------ the Tabisti: elm and glazed tile, under a canopy, broad enough for a conversation
static func _tabisti(k: Cd, p: Cd) -> void:
	var W := 0.86
	var D := 0.50
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			Parts.turn(p, "elm", [[0.050, 0.0], [0.058, 0.02], [0.036, 0.09], [0.052, 0.13], [0.052, 0.47], [0.040, 0.50], [0.056, 0.55], [0.046, 0.62], [0.030, 0.72], [0.036, 1.00], [0.030, 1.40], [0.026, 1.72], [0.044, 1.78], [0.030, 1.82], [0.050, 1.90], [0.050, 1.96]], 16, Vector3(sx * W, 0, sz * D))
	for sz: float in [-1.0, 1.0]:
		p.bx("elm", -W, 0.36, sz * D - 0.032, W, 0.46, sz * D + 0.032, 0.008, "ew")
		p.bx("elm", -W, 0.14, sz * D - 0.022, W, 0.19, sz * D + 0.022, 0.006, "ew")
		for j in 21:
			var x := -W + 0.05 + (2.0 * W - 0.10) * j / 20.0
			Parts.turn(p, "elm", [[0.010, 0.19], [0.016, 0.23], [0.009, 0.275], [0.016, 0.32], [0.010, 0.36]], 8, Vector3(x, 0, sz * D))
	for sx: float in [-1.0, 1.0]:
		p.bx("elm", sx * W - 0.032, 0.36, -D, sx * W + 0.032, 0.46, D, 0.008, "ns")
		p.bx("elm", sx * W - 0.022, 0.14, -D, sx * W + 0.022, 0.19, D, 0.006, "ns")
		p.bx("elm", sx * W - 0.024, 0.755, -D, sx * W + 0.024, 0.800, D, 0.008, "ns")
		for j in 9:
			Parts.turn(p, "elm", [[0.011, 0.46], [0.020, 0.52], [0.011, 0.58], [0.020, 0.66], [0.011, 0.755]], 8, Vector3(sx * W, 0, -D + 0.10 + 0.10 * j))
	p.bx("elm", -W, 0.42, -D, W, 0.450, D, 0.0, "nsewb")
	# the back: tiles, in a frame that ends in a row of small arches
	p.quad("zel.b", Vector3(-W + 0.05, 0.50, -D + 0.012), Vector3(W - 0.05, 0.50, -D + 0.012), Vector3(W - 0.05, 1.42, -D + 0.012), Vector3(-W + 0.05, 1.42, -D + 0.012), Vector3.BACK)
	p.quad("elm", Vector3(W - 0.05, 0.46, -D - 0.014), Vector3(-W + 0.05, 0.46, -D - 0.014), Vector3(-W + 0.05, 1.56, -D - 0.014), Vector3(W - 0.05, 1.56, -D - 0.014), Vector3.FORWARD)
	for q: Array in [[0.46, 0.51], [1.42, 1.47], [1.555, 1.595]]:
		p.bx("elm", -W + 0.03, q[0], -D - 0.022, W - 0.03, q[1], -D + 0.030, 0.006, "ew")
	for j in 13:
		var x := -W + 0.10 + (2.0 * W - 0.20) * j / 12.0
		p.bx("gz.tq", x - 0.050, 1.482, -D - 0.010, x + 0.050, 1.543, -D + 0.018, 0.006, "n")
	# the canopy
	p.bx("elm", -W - 0.13, 1.96, -D - 0.13, W + 0.13, 2.02, D + 0.13, 0.010)
	p.quad("gz.#1c4f86", Vector3(-W + 0.03, 1.957, -D + 0.03), Vector3(W - 0.03, 1.957, -D + 0.03), Vector3(W - 0.03, 1.957, D - 0.03), Vector3(-W + 0.03, 1.957, D - 0.03), Vector3.DOWN)
	for sx: float in [-1.0, 1.0]:
		p.bx("elm", sx * (W + 0.10) - 0.025, 2.02, -D - 0.12, sx * (W + 0.10) + 0.025, 2.10, D + 0.12, 0.006, "b")
	for sz: float in [-1.0, 1.0]:
		p.bx("elm", -W - 0.12, 2.02, sz * (D + 0.10) - 0.025, W + 0.12, 2.10, sz * (D + 0.10) + 0.025, 0.006, "b")
		for j in 9:
			var x := -W - 0.02 + (2.0 * W + 0.04) * j / 8.0
			p.push(Transform3D(Basis.IDENTITY, Vector3(x, 2.095, sz * (D + 0.10))))
			board(p, "elm", PackedVector2Array([v2(-0.100, 0.0), v2(0.100, 0.0), v2(0.100, 0.03), v2(0.060, 0.080), v2(0.026, 0.105), v2(0.0, 0.165), v2(-0.026, 0.105), v2(-0.060, 0.080), v2(-0.100, 0.03)]), -0.011, 0.011)
			board(p, "gz.tq", Cd.moved(Cd.ring(12, 0.021), v2(0, 0.052)), -0.015, 0.015)
			p.pop()
	Parts.valance(p, "da.#0f4247", 2.0 * W + 0.24, 0.20, Vector3(0, 1.965, D + 0.125), "br.gold")
	for sx: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, sx * PI * 0.5), Vector3(sx * (W + 0.125), 1.965, 0)))
		Parts.valance(p, "da.#0f4247", 2.0 * D + 0.24, 0.20, Vector3.ZERO, "br.gold")
		p.pop()
	# a mattress in which somebody has sat, once, on the left
	var rows: Array = []
	for j in 25:
		var row := PackedVector3Array()
		for c in 45:
			var x := -1.0 + c / 22.0
			var zz := -1.0 + j / 12.0
			var y := 0.150 * pow(maxf(0.0, (1.0 - pow(absf(x), 12.0)) * (1.0 - pow(absf(zz), 8.0))), 0.42)
			y -= 0.058 * exp(-(pow((x * W + 0.34) / 0.20, 2.0) + pow((zz * D - 0.02) / 0.22, 2.0))) + 0.024 * exp(-(pow((x * W + 0.34) / 0.13, 2.0) + pow((zz * D - 0.36) / 0.20, 2.0)))
			row.append(Vector3(x * (W - 0.045), 0.452 + y, zz * (D - 0.045)))
		rows.append(row)
	p.sheet("rd.madder", rows, false, -1.0)
	for sx: float in [-1.0, 1.0]:
		p.put_flat(Parts.bolster(k, "da.#14243c", 0.115, 0.80, "wo.#8a6a2a"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(sx * (W - 0.155), 0.71, 0.0)), k)
	for q: Array in [[-0.36, "vt.#4c1418", 0.05], [0.06, "vt.#123a3c", -0.08], [0.44, "vt.#5e3a10", 0.06]]:
		p.put_flat(Parts.cushion(k, q[1], 0.42, 0.40, 0.13, "wo.#8a6a2a"), Transform3D(Basis(Vector3.BACK, q[2]) * Basis(Vector3.RIGHT, 1.32), Vector3(q[0], 0.785, -D + 0.135)), k)


# ------------------------------------------------------------------ the crooked coast: a block, cut as the coast is, and two steps to stand on
static func _ria(k: Cd, p: Cd) -> void:
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.18)))
	Beast.lay(p, "carved.r", "th.gilt")
	p.put_flat(Parts.cushion(k, "vt.#0f4a4e", 0.64, 0.60, 0.12, "gilt.2"), Transform3D(Basis.IDENTITY, Vector3(0, 0.480, 0.115)), k)
	p.pop()


# ------------------------------------------------------------------ the Free Giants: a cedar with a seat for one of them hewn into it, and in its shoulder a seat for whoever speaks to him
static func _giants(k: Cd, p: Cd) -> void:
	Beast.lay(p, "carved.t", "th.cedar")
	for j in 5:      # pegs to climb by
		var a := 0.06 - 0.10 * (j % 2)
		p.push(Transform3D(Basis(Vector3.UP, a), Vector3(0.66 + 0.015 * j, 0.30 + 0.29 * j, 0.17 - 0.06 * (j % 2))))
		p.tube("oak", PackedVector3Array([Vector3(0.0, 0, 0), Vector3(0.23, 0.012, 0)]), [0.026, 0.021], 9, true)
		p.pop()
	p.put_flat(Parts.cushion(k, "kl.hen", 0.33, 0.36, 0.09, "wo.#46140f"), Transform3D(Basis(Vector3.UP, 0.1), Vector3(0.66, 1.675, 0.08)), k)
	# a hide on the great seat
	Parts.cloth(p, "fur.y", 1.0, 1.1, 21, 25, func(u: float, v: float) -> Vector3:
		var x := (u - 0.5) * (0.94 + 0.09 * sin(v * 13.0) + 0.05 * sin(v * 29.0))
		var s := v * 1.04
		var y := 0.862 + 0.004 * sin(u * 25.0 + v * 9.0)
		var zz := -0.06 + s
		if zz > 0.60:
			y -= (zz - 0.60) * 0.95
			zz = 0.60 + 0.055 * sin(minf((zz - 0.60) / 0.10, 1.0) * PI * 0.5)
		return Vector3(x, y - 0.09 * exp(-(x * x / 0.09 + pow(zz - 0.16, 2.0) / 0.07)) + 0.030, zz), true, true)
	# the ring for a neck like that: twisted gold, open in front, with a knob on either end
	var turns := 34
	var core := PackedVector3Array()
	var at := Vector3(-0.31, 2.13, -0.02)
	for strand in 3:
		var pts := PackedVector3Array()
		for c in 133:
			var t := c / 132.0
			var a := PI * 0.5 + 0.34 + (TAU - 0.68) * t
			var ph := t * TAU * turns / 3.0 + TAU * strand / 3.0
			var rr := 0.262 + 0.0165 * cos(ph)
			pts.append(at + Vector3(cos(a) * rr, -sin(a) * rr, 0.05 * (1.0 - sin(a)) * 0.5 + 0.0165 * sin(ph)))
			if strand == 0 and c in [0, 132]:
				core.append(at + Vector3(cos(a) * 0.262, -sin(a) * 0.262, 0.05 * (1.0 - sin(a)) * 0.5))
		p.tube("gsun", pts, 0.0165, 7, true)
	for q: Vector3 in core:
		p.ball("gbeat", q + Vector3(signf(q.x - at.x) * -0.004, 0, 0), 0.044, 14)
	p.tube("iron", PackedVector3Array([at + Vector3(0, 0.262, -0.22), at + Vector3(0, 0.268, 0.02), at + Vector3(0, 0.300, 0.045)]), 0.011, 7, true)


# ------------------------------------------------------------------ the seven gorges: walnut, black with smoke, all of it cut with a knife
static func _mepe(_k: Cd, p: Cd) -> void:
	Beast.lay(p, "carved.m", "th.walnut")
	Parts.cloth(p, "fur.w", 0.9, 1.0, 25, 29, func(u: float, v: float) -> Vector3:
		var e := 1.0 if u > 0.5 else -1.0
		var x := (u - 0.5) * (0.70 + 0.05 * sin(v * 11.0 + e) + 0.04 * sin(v * 27.0 + 2.0 * e) + 0.02 * sin(v * 63.0 + e))
		v += 0.025 * sin(u * 19.0) * v * v + 0.018 * sin(u * 43.0) * v * v
		var s := v * 0.96
		var y := 0.486
		var zz := -0.285 + s
		if zz > 0.300:
			y -= (zz - 0.300) * 0.96
			zz = 0.300 + 0.034 * sin(minf((zz - 0.300) / 0.06, 1.0) * PI * 0.5)
		return Vector3(x, y + 0.010 * sin(u * 37.0 + 3.0 * sin(v * 13.0)) * sin(v * 41.0) - 0.020 * exp(-(x * x / 0.05 + pow(zz - 0.02, 2.0) / 0.05)), zz), true, true)


# ------------------------------------------------------------------ the Coyote people: a bench, and five feathers
static func _coyote(k: Cd, p: Cd) -> void:
	Beast.lay(p, "carved.l", "th.cotton")
	for s: float in [-1.0, 1.0]:
		bent(p, "bark.o", PackedVector3Array([Vector3(s * 0.60, 0.40, -0.190), Vector3(s * 0.615, 0.68, -0.235), Vector3(s * 0.640, 0.96, -0.285), Vector3(s * 0.625, 1.16, -0.320)]), [0.040, 0.036, 0.034, 0.028], 9, 4)
		p.tube("bark.o", PackedVector3Array([Vector3(s * 0.636, 0.93, -0.280), Vector3(s * 0.72, 1.07, -0.300), Vector3(s * 0.755, 1.21, -0.320)]), [0.026, 0.021, 0.014], 8, true)
		p.tube("rope", PackedVector3Array([Vector3(s * 0.600, 0.985, -0.245), Vector3(s * 0.690, 1.005, -0.300), Vector3(s * 0.640, 1.025, -0.345), Vector3(s * 0.585, 1.010, -0.300), Vector3(s * 0.600, 0.985, -0.245)]), 0.009, 5)
	# the board between them: a line of blue stone along it, and a step in black at each end
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.17), Vector3(0, 0.95, -0.268)))
	p.bx("th.cot", -0.71, -0.075, -0.020, 0.71, 0.075, 0.020, 0.010)
	for j in 29:
		var x := -0.42 + 0.03 * j
		p.bx("turk", x - 0.0135, -0.010, 0.014, x + 0.0135, 0.012, 0.0225, 0.002, "n")
	for s: float in [-1.0, 1.0]:
		for j in 3:
			p.bx("lacq.k", minf(s * (0.50 + 0.045 * j), s * 0.665), -0.060 + 0.030 * j, 0.014, maxf(s * (0.50 + 0.045 * j), s * 0.665), -0.032 + 0.030 * j, 0.0215, 0.0, "n")
	for i in 5:
		var x := (i - 2) * 0.200
		p.tube("strapl", PackedVector3Array([Vector3(x, 0.050, 0.022), Vector3(x, 0.100, 0.006)]), [0.014, 0.012], 8, true)
		feather(p, "quill.k", Vector3(x, 0.060, 0.004), Vector3(0.09 * (i - 2) * 0.5, 1.0, -0.03).normalized(), Vector3(0, 0.03, 1).normalized(), [0.54, 0.60, 0.66, 0.61, 0.55][i], 0.044, 0.02)
	p.pop()
	# somebody's blanket over one end, and the one cushion
	Parts.cloth(p, "kl.sadu", 0.52, 1.24, 13, 40, func(u: float, v: float) -> Vector3:
		var a := lerpf(-2.35, 1.75, v)
		var ry := 0.232 + 0.012 * sin(u * 9.0)
		var y := 0.345 + cos(a) * ry
		var zz := sin(a) * 0.282
		if absf(a) < 0.80:
			y = 0.345 + cos(0.80) * ry + 0.010
			zz = a / 0.80 * sin(0.80) * 0.282
		return Vector3(-0.735 + 0.50 * u + 0.012 * sin(v * 19.0), y, zz), true)
	p.put_flat(Parts.cushion(k, "vt.#6a2420", 0.44, 0.40, 0.13, "wo.#8a6a2a"), Transform3D(Basis(Vector3.UP, 0.05), Vector3(0.03, 0.482, 0.01)), k)


# ------------------------------------------------------------------ the Guari: stone under white lime
static func _guari(_k: Cd, p: Cd) -> void:
	Beast.lay(p, "carved.g", "th.lime")
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.15), Vector3(0, 1.19, -0.3485)))
	p.lathe("gilt.2", PackedVector2Array([v2(0.056, 0.0), v2(0.064, 0.014), v2(0.054, 0.028), v2(0.058, 0.045), v2(0.074, 0.075), v2(0.079, 0.105), v2(0.074, 0.136), v2(0.054, 0.166), v2(0.024, 0.182), v2(0.018, 0.192), v2(0.022, 0.204), v2(0.014, 0.216), v2(0.0, 0.220)]), 24)
	p.pop()


# ------------------------------------------------------------------ the Hykkousoi: mother of pearl, laid so fine that it seems wet
static func _hykkousoi(k: Cd, p: Cd) -> void:
	Beast.lay(p, "carved.h", "nacre")
	p.bx("lacq.k", -0.235, 0.462, -0.195, 0.235, 0.478, 0.215, 0.002)
	p.put_flat(Parts.cushion(k, "vt.#280a1e", 0.53, 0.47, 0.10, "wo.#7a6a50"), Transform3D(Basis.IDENTITY, Vector3(0, 0.500, 0.012)), k)


# ------------------------------------------------------------------ Yuni: eight straight rods, and one sees a waist
static func _yuni(_k: Cd, p: Cd) -> void:
	p.lathe("gz.#0e2048", PackedVector2Array([v2(0.60, 0.0), v2(0.60, 0.024), v2(0.590, 0.034), v2(0.565, 0.038)]), 56)
	p.flat("tren.y", Cd.ring(56, 0.566), 0.038, true)
	var R := 0.43
	var turn := deg_to_rad(112.0)
	for y: float in [0.055, 0.520]:
		var hoop := PackedVector3Array()
		for c in 65:
			hoop.append(Vector3(cos(TAU * c / 64.0) * R, y, sin(TAU * c / 64.0) * R))
		p.tube("brass", hoop, 0.017, 9)
	for i in 8:
		var a := TAU * i / 8.0
		var lo := Vector3(cos(a) * R, 0.055, sin(a) * R)
		var hi := Vector3(cos(a + turn) * R, 0.520, sin(a + turn) * R)
		p.tube("brass", PackedVector3Array([lo, hi]), 0.0125, 10, true)
		p.ball("brass", lo, 0.024, 10)
		p.ball("brass", hi, 0.024, 10)
	p.lathe("wal.p", PackedVector2Array([v2(0.0, 0.505), v2(0.455, 0.505), v2(0.470, 0.520), v2(0.470, 0.545), v2(0.455, 0.558), v2(0.0, 0.558)]), 48)
	p.lathe("le.#141a34", PackedVector2Array([v2(0.435, 0.556), v2(0.448, 0.580), v2(0.430, 0.612), v2(0.36, 0.640), v2(0.20, 0.655), v2(0.0, 0.650)]), 48)
	# the back: a leaf that has been cast, and covered with what had been broken
	var at := func(u: float, v: float, d: float) -> Vector3:      # u -1..1 round it, v 0..1 up it
		var wide := lerpf(0.30, 1.22, pow(sin(PI * clampf(0.12 + 0.76 * v, 0.0, 1.0)), 0.75)) * (1.0 - 0.10 * v)
		var a := u * wide
		var r := 0.455 + 0.05 * v + 0.10 * v * v + d
		return Vector3(sin(a) * r, 0.545 + v * (1.22 - 0.30 * u * u + 0.04 * sin(u * 5.0)), -cos(a) * r + 0.03)
	for side: float in [0.0, 1.0]:
		var rows: Array = []
		for j in 29:
			var row := PackedVector3Array()
			for c in 33:
				var u := -1.0 + c / 16.0
				var v := j / 28.0
				var rim := pow(clampf(1.0 - maxf(absf(u), absf(2.0 * v - 1.0) if v > 0.5 else 0.0), 0.0, 1.0) * 9.0, 0.5)
				var d := (0.024 if side > 0.5 else -0.024) * minf(rim, 1.0) + 0.012 * sin(u * 6.0) * sin(v * 7.0)
				row.append(at.call(u, v, d))
			rows.append(row)
		p.sheet("tren.y", rows, false, -1.0 if side > 0.5 else 1.0)
	var edge := PackedVector3Array()
	for c in 24:
		edge.append(at.call(-1.0, c / 24.0, 0.0))
	for c in 33:
		edge.append(at.call(-1.0 + c / 16.0, 1.0, 0.0))
	for c in 24:
		edge.append(at.call(1.0, 1.0 - (c + 1) / 24.0, 0.0))
	p.tube("gz.#0e2048", edge, 0.024, 10, true)


# ------------------------------------------------------------------ the Yonni: two seats alike to a hair, and two spears crossed behind them
static func _yonni(k: Cd, p: Cd) -> void:
	p.bx("th.ebo", -0.88, 0.0, -0.36, 0.88, 0.055, 0.34, 0.014)
	for j in 23:
		var x := -0.836 + 0.076 * j
		p.prism("th.ebo", PackedVector2Array([v2(x - 0.030, 0.338), v2(x, 0.366), v2(x + 0.030, 0.338)]), 0.008, 0.046)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis.IDENTITY, Vector3(s * 0.425, 0.055, 0.04)))
		Beast.lay(p, "carved.n", "th.ebony")
		p.pop()
		# a spear, from the foot on the one side to the head on the other
		var lo := Vector3(-s * 0.80, 0.03, -0.285)
		var hi := Vector3(s * 0.62, 2.02, -0.330 - 0.036 * s)
		var d := (hi - lo).normalized()
		p.tube("wal.o", PackedVector3Array([lo, lo.lerp(hi, 0.5) + Vector3(0, 0, -0.018 * s), hi]), 0.0165, 10, true)
		p.tube("iron", PackedVector3Array([lo - d * 0.03, lo + d * 0.16]), [0.010, 0.0195], 9, true)
		p.tube("wo.#46140f", PackedVector3Array([hi - d * 0.11, hi - d * 0.005]), 0.0205, 9, true)
		var side := d.cross(Vector3.BACK).normalized()
		var tip := hi + d * 0.34
		var prev := hi
		for j in range(1, 9):      # the blade: a leaf with a ridge, ground on both faces
			var t := j / 8.0
			var c := hi.lerp(tip, t)
			var w0 := 0.036 * pow(sin(PI * clampf((t - 0.125) * 0.90 + 0.10, 0.0, 1.0)), 0.8) if j > 1 else 0.010
			var w1 := 0.036 * pow(sin(PI * clampf(t * 0.90 + 0.10, 0.0, 1.0)), 0.8) if j < 8 else 0.0
			for f: float in [1.0, -1.0]:
				for g: float in [1.0, -1.0]:
					p.face("steel", PackedVector3Array([prev + side * g * w0, c + side * g * w1, c + Vector3(0, 0, 0.007 * f * (1.0 - t)), prev + Vector3(0, 0, 0.007 * f * (1.125 - t))]), (Vector3(0, 0, f) + side * g * 0.14).normalized())
			prev = c
		for j in 34:      # a mane under the blade
			var a := TAU * j * 0.382
			var o := (side * cos(a) + d.cross(side) * sin(a))
			var l := 0.10 + 0.09 * absf(sin(j * 2.7))
			p.tube("hair.br", PackedVector3Array([hi - d * 0.10 + o * 0.016, hi - d * 0.145 + o * (0.036 + 0.012 * (j % 3)), hi - d * (0.16 + 0.03 * (j % 2)) + o * (0.044 + 0.012 * (j % 3)) + Vector3(0, -l, 0)]), [0.0055, 0.0065, 0.0015], 4, true)
	# where they cross they are bound, and from the one to the other a hide is laced: that is the back, for both
	var c0 := Vector3(0.0, 1.150, -0.322)
	for j in 6:
		p.tube("wo.#46140f", PackedVector3Array([c0 + Vector3(-0.045, -0.028 + 0.011 * j, 0.012), c0 + Vector3(0.0, -0.020 + 0.011 * j, 0.040), c0 + Vector3(0.045, -0.028 + 0.011 * j, 0.012)]), 0.0055, 5, true)
	Parts.cloth(p, "le.#4a2f1f", 1.0, 0.5, 21, 13, func(u: float, v: float) -> Vector3:
		var y := lerpf(0.50, 0.92, v)
		var t := (y - 0.03) / 1.99
		var xl := lerpf(-0.80, 0.62, t) + 0.05
		var xr := lerpf(0.80, -0.62, t) - 0.05
		var x := lerpf(xl, xr, u)
		var pull := 0.020 * sin(u * PI * 7.0) * (absf(2.0 * v - 1.0))
		return Vector3(x, y + pull, -0.300 - 0.040 * sin(PI * u) * sin(PI * v)), true, true)
	for s: float in [-1.0, 1.0]:
		for j in 7:
			var y := 0.52 + 0.06 * j
			var t := (y - 0.03) / 1.99
			var x := lerpf(0.80, -0.62, t)
			p.tube("strapl", PackedVector3Array([Vector3(s * (x - 0.075), y, -0.296), Vector3(s * (x - 0.01), y + 0.020, -0.280), Vector3(s * (x + 0.020), y + 0.012, -0.310)]), 0.0045, 5, true)


# ------------------------------------------------------------------ an island: a drum, and a pair of horns to it. The smallest of the lot
static func _islander(_k: Cd, p: Cd) -> void:
	p.lathe("th.ebo", PackedVector2Array([v2(0.205, 0.0), v2(0.215, 0.012), v2(0.212, 0.045), v2(0.196, 0.058), v2(0.186, 0.075), v2(0.150, 0.165), v2(0.142, 0.205), v2(0.152, 0.250), v2(0.190, 0.340), v2(0.205, 0.372), v2(0.208, 0.398), v2(0.196, 0.410)]), 36)
	for y: float in [0.185, 0.205, 0.225]:
		p.lathe("rope", PackedVector2Array([v2(0.140, y - 0.008), v2(0.152, y), v2(0.140, y + 0.008)]), 36)
	# the skin, and the cords it is drawn down by
	p.lathe("th.skin", PackedVector2Array([v2(0.216, 0.345), v2(0.219, 0.392), v2(0.212, 0.410), v2(0.190, 0.418), v2(0.10, 0.414), v2(0.0, 0.412)]), 36)
	var zig := PackedVector3Array()
	for i in 37:
		var a := TAU * i / 36.0
		zig.append(Vector3(cos(a) * (0.221 if i % 2 == 0 else 0.196), 0.352 if i % 2 == 0 else 0.080, sin(a) * (0.221 if i % 2 == 0 else 0.196)))
	for i in 36:
		var a := zig[i]
		var b := zig[i + 1]
		var m := (a + b) * 0.5
		m = Vector3(m.x, 0.0, m.z).normalized() * 0.163 + Vector3(0, m.y, 0)
		p.tube("rope", PackedVector3Array([a, m, b]), 0.0042, 5)
	for s: float in [-1.0, 1.0]:
		bent(p, "horn.w", PackedVector3Array([Vector3(s * 0.035, 0.395, -0.215), Vector3(s * 0.150, 0.405, -0.235), Vector3(s * 0.330, 0.460, -0.215), Vector3(s * 0.455, 0.600, -0.150), Vector3(s * 0.480, 0.790, -0.070), Vector3(s * 0.420, 0.950, 0.000), Vector3(s * 0.345, 1.040, 0.040)]), [0.046, 0.050, 0.046, 0.038, 0.027, 0.014, 0.003], 14, 7)
	p.tube("rope", PackedVector3Array([Vector3(-0.055, 0.360, -0.250), Vector3(-0.050, 0.450, -0.240), Vector3(0.050, 0.450, -0.240), Vector3(0.055, 0.360, -0.250), Vector3(-0.055, 0.360, -0.250)]), 0.011, 6)
	p.bx("th.ebo", -0.060, 0.330, -0.250, 0.060, 0.460, -0.195, 0.012)
