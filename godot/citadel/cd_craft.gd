extends RefCounted
## THINGS MADE FOR THIS HOUSE (2026-12-24): what no catalogue has. Robes and turbans, the Sultan's tailor's form, debts tied in cords, dice one can sit on, a bed
## that is a barge. Each function draws a part once and returns its name (as cd_parts.gd does): foot at the origin, front to +z, unless it says otherwise.
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const DYES := ["cr", "or", "sf", "go", "li", "em", "tq", "sy", "bl", "nv", "vi", "mg", "pk", "ro"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ clothes
## a robe hung by its collar at the origin, its shoulders along x, falling to -h: a coat to the ankle, wide sleeves, a band of trim down the front and at the hem
static func robe(k: Cd, key: String, trim := "br.gold", h := 1.42) -> String:
	var nm := "robe_%s_%s_%d" % [key, trim, roundi(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var ph := rng.randf() * TAU
	var at := func(t: float, a: float, grow: float) -> Vector3:
		var half := lerpf(0.185, 0.30, pow(t, 0.8)) if t > 0.0 else 0.07
		var dep := lerpf(0.045, 0.095, t) if t > 0.0 else 0.035
		var f := 1.0 + t * (0.14 * sin(a * 7.0 + ph) + 0.07 * sin(a * 12.0 + ph * 2.0))
		return Vector3(cos(a) * (half * f + grow), -0.055 - (h - 0.055) * t if t > 0.0 else 0.0, sin(a) * (dep * (1.0 + 0.9 * t * sin(a * 7.0 + ph)) + grow))
	var rows: Array = []
	for j in 11:
		var row := PackedVector3Array()
		for i in 33:
			row.append(at.call((j - 1) / 9.0 if j > 0 else -1.0, TAU * (i % 32) / 32.0, 0.0))
		rows.append(row)
	p.sheet(key, rows, true, 1.0, true)
	var hem: Array = []
	for t: float in [0.945, 0.972, 1.0]:
		var row := PackedVector3Array()
		for i in 33:
			row.append(at.call(t, TAU * (i % 32) / 32.0, 0.005))
		hem.append(row)
	p.sheet(trim, hem, true, 1.0)
	var band: Array = []
	for j in 12:
		var row := PackedVector3Array()
		for i in 4:
			row.append(at.call(maxf(0.001, j / 11.0), PI * 0.5 - 0.16 + 0.32 * i / 3.0, 0.007))
		band.append(row)
	p.sheet(trim, band, false, 1.0)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis.from_scale(Vector3(1, 1, 0.42)), Vector3.ZERO))
		p.tube(key, PackedVector3Array([Vector3(s * 0.12, -0.075, 0), Vector3(s * 0.21, -0.13, 0), Vector3(s * 0.29, -0.31, 0.02), Vector3(s * 0.335, -0.52, 0.03), Vector3(s * 0.35, -0.70, 0.04)]), [0.055, 0.082, 0.10, 0.125, 0.15], 12, true)
		p.tube(trim, PackedVector3Array([Vector3(s * 0.348, -0.655, 0.036), Vector3(s * 0.351, -0.705, 0.041)]), [0.148, 0.156], 12)
		p.pop()
	return nm


## a turban wound and pinned, on a wooden knob: 0.24 m
static func turban(k: Cd, key: String, gem := "gz.tq") -> String:
	var nm := "turban_%s_%s" % [key, gem]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("maho", PackedVector2Array([v2(0.0, 0.0), v2(0.07, 0.0), v2(0.07, 0.015), v2(0.02, 0.03), v2(0.02, 0.06)]), 14)
	p.ball("vt.ma", Vector3(0, 0.125, 0), 0.092, 14, 0.95)
	for j in 9:
		var t := j / 8.0
		var tilt := lerpf(-0.42, 0.42, fposmod(j * 0.618, 1.0))
		var R := lerpf(0.112, 0.098, absf(t - 0.4) * 1.6)
		var pts := PackedVector3Array()
		for i in 19:
			var a := TAU * i / 18.0
			pts.append(Vector3(cos(a) * R, 0.065 + 0.012 * j + sin(tilt) * R * sin(a + j * 1.1), sin(a) * R * 1.08))
		p.tube(key, pts, 0.030, 7)
	p.lathe_z("gilt", Vector3(0, 0.125, 0.138), 0.021, 0.010, 14)
	p.ball(gem, Vector3(0, 0.125, 0.146), 0.014, 10, 1.0)
	p.tube("sk.wh", PackedVector3Array([Vector3(0, 0.14, 0.144), Vector3(0.004, 0.21, 0.150), Vector3(0.012, 0.265, 0.132), Vector3(0.022, 0.29, 0.105)]), [0.003, 0.009, 0.011, 0.001], 6, true)
	return nm


## the tailor's form for a man of two hundred kilograms, facing +z: canvas over wicker on a turned foot, and the right half of a coat tacked together on it: 1.80 m
static func form(k: Cd, cloth := "mu.#d6c8a6") -> String:
	var nm := "form_" + cloth
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("wal", PackedVector2Array([v2(0.0, 0.0), v2(0.33, 0.0), v2(0.335, 0.022), v2(0.31, 0.045), v2(0.10, 0.075), v2(0.062, 0.12), v2(0.052, 0.20), v2(0.070, 0.23), v2(0.046, 0.26), v2(0.040, 0.52), v2(0.062, 0.56), v2(0.048, 0.60), v2(0.048, 0.74)]), 24)
	# (height, half its breadth, half its depth, how far forward its middle lies, how square it is)
	const BODY := [[0.700, 0.300, 0.260, 0.00, 2.1], [0.715, 0.430, 0.390, 0.01, 2.1], [0.80, 0.500, 0.470, 0.03, 2.1], [0.92, 0.555, 0.540, 0.055, 2.1], [1.05, 0.580, 0.570, 0.070, 2.1], [1.17, 0.570, 0.535, 0.060, 2.2],
		[1.29, 0.535, 0.455, 0.035, 2.3], [1.40, 0.505, 0.375, 0.010, 2.5], [1.49, 0.480, 0.300, -0.010, 2.7], [1.555, 0.420, 0.225, -0.020, 2.6], [1.605, 0.300, 0.165, -0.022, 2.3], [1.645, 0.170, 0.128, -0.018, 2.1], [1.690, 0.105, 0.108, -0.010, 2.0], [1.750, 0.098, 0.102, 0.0, 2.0]]
	var at := func(q: Array, a: float, off: float) -> Vector3:
		var e: float = 2.0 / float(q[4])
		var x := signf(cos(a)) * pow(absf(cos(a)), e)
		var z := signf(sin(a)) * pow(absf(sin(a)), e)
		return Vector3(x * (float(q[1]) + off), float(q[0]), z * (float(q[2]) + off) + float(q[3]))
	var rows: Array = []
	for q: Array in BODY:
		var row := PackedVector3Array()
		for i in 41:
			row.append(at.call(q, TAU * (i % 40) / 40.0, 0.0))
		rows.append(row)
	p.sheet("mu.#a99a7b", rows, true, -1.0)
	p.lathe("wal", PackedVector2Array([v2(0.098, 1.748), v2(0.104, 1.756), v2(0.098, 1.770), v2(0.030, 1.778), v2(0.026, 1.795), v2(0.034, 1.812), v2(0.0, 1.826)]), 20)
	for a: float in [PI * 0.5, PI * 1.5]:      # (its seams, and the line of the girdle)
		var seam := PackedVector3Array()
		for q: Array in BODY:
			seam.append(at.call(q, a, 0.001))
		p.tube("mu.#7d6d52", seam, 0.0022, 5)
	var belt := PackedVector3Array()
	for i in 41:
		belt.append(at.call([1.10, 0.578, 0.560, 0.066, 2.15], TAU * i / 40.0, 0.002))
	p.tube("wo.#5a1c16", belt, 0.0030, 5)
	# the coat: from the middle of the back over the right shoulder to the middle of the front; open skirts
	var coat: Array = []
	const SKIRT := [[0.17, 0.690, 0.660, 0.03, 2.0], [0.34, 0.672, 0.640, 0.035, 2.0], [0.54, 0.640, 0.612, 0.045, 2.0], [0.74, 0.612, 0.588, 0.050, 2.05]]
	for j in SKIRT.size() + BODY.size() - 5:
		var q: Array = SKIRT[j] if j < SKIRT.size() else BODY[j - SKIRT.size() + 3]
		var row := PackedVector3Array()
		var low := 1.0 - smoothstep(0.55, 1.05, float(q[0]))
		for i in 49:
			var a := lerpf(-PI * 0.5 - 0.03, PI * 0.5 - 0.02 - 0.10 * low, i / 48.0)
			row.append(at.call(q, a, 0.014 + low * (0.020 * sin(a * 9.0 + 1.0) + 0.009 * sin(a * 16.0))))
		coat.append(row)
	var from: int = p.buf(cloth).v.size()
	p.sheet(cloth, coat, false, -1.0, true)
	var b := p.buf(cloth)
	var u: PackedVector2Array = b.u
	b.u = PackedVector2Array()
	for i in range(from, u.size()):      # (the threads run straight down, however the body under them swells)
		u[i] = v2(((i - from) % 49) * 0.036, -b.v[i].y)
	b.u = u
	p.tube(cloth, PackedVector3Array([Vector3(0.41, 1.525, -0.02), Vector3(0.545, 1.44, -0.015), Vector3(0.645, 1.26, 0.0), Vector3(0.690, 1.05, 0.02), Vector3(0.700, 0.86, 0.05)]), [0.105, 0.118, 0.112, 0.120, 0.138], 16)
	p.tube("mu.#e6dcc4", PackedVector3Array([Vector3(0.700, 0.90, 0.045), Vector3(0.701, 0.862, 0.05)]), [0.134, 0.131], 16)
	for j in range(1, coat.size() - 1):      # (tacked with a red thread, a stitch and a gap)
		var row: PackedVector3Array = coat[j]
		var up: PackedVector3Array = coat[j + 1]
		for q: Array in [[48, 47], [0, 1]]:
			var e: Vector3 = row[q[0]].lerp(row[q[1]], 0.7)
			var f: Vector3 = up[q[0]].lerp(up[q[1]], 0.7)
			var out := Vector3(0, 0, 0.0045 if q[0] == 48 else -0.0045)
			for s in 3:
				p.tube("wo.#5a1c16", PackedVector3Array([e.lerp(f, (s + 0.15) / 3.0) + out, e.lerp(f, (s + 0.62) / 3.0) + out]), 0.0018, 4)
	return nm


static func _hoop(r: float, y: float, n: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	for j in n:
		var a := TAU * j / (n - 1)
		out.append(Vector3(cos(a) * r, y, sin(a) * r))
	return out


## a rail w long at the origin's height, robes hung on it side by side, edge on: their colours in order round the wheel from `first`
static func robes(k: Cd, w: float, n: int, first := 0, step := 1, stuff := ["sk", "da", "vt"]) -> String:
	var nm := "robes_%d_%d_%d_%d_%s" % [roundi(w * 100), n, first, step, str(stuff[0])]
	if k.has_part(nm):
		return nm
	var made: Array = []
	for j in n:
		var h: String = DYES[posmod(first + j * step, DYES.size())]
		made.append(robe(k, "%s.%s" % [stuff[j % stuff.size()], h], ["br.gold", "br.horn", "sk.wh", "br.pang"][j % 4]))
	var p := k.piece(nm)
	p.tube("gilt", PackedVector3Array([Vector3(-w * 0.5, 0.03, 0), Vector3(w * 0.5, 0.03, 0)]), 0.014, 8, true)
	for j in n:
		var x := -w * 0.5 + w * (j + 0.5) / n
		p.put_flat(str(made[j]), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.10 * sin(j * 2.3)), Vector3(x, 0.0, 0)), k)
	return nm


# ------------------------------------------------------------------ knots
## what is owed, in cords: a rope w long, sagging, a cord for each game and its knots for the sum; the origin the rope's middle, the longest h
static func quipu(k: Cd, w: float, h: float, seed_ := 1, dyes := [], gap := 0.042) -> String:
	var nm := "quipu_%d_%d_%d" % [roundi(w * 100), roundi(h * 100), seed_]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7000 + seed_
	var sag := func(x: float) -> float: return -0.07 * w * (1.0 - pow(2.0 * x / w, 2.0))
	var rope := PackedVector3Array()
	for j in 17:
		var x := -w * 0.5 + w * j / 16.0
		rope.append(Vector3(x, sag.call(x), 0.03))
	p.tube("vt.oc" if dyes.is_empty() else str(dyes[-1]), rope, 0.011, 7, true)
	if dyes.is_empty():
		dyes = ["cr", "oc", "wh", "nv", "or", "ma", "em", "go", "pk", "bl"].map(func(q: String) -> String: return "sk." + q)
	var n := int(w / gap)
	var run := 0
	var key := ""
	for j in n:
		if run <= 0:
			run = rng.randi_range(3, 9)
			key = str(dyes[rng.randi() % dyes.size()])
		run -= 1
		var x := -w * 0.5 + w * (j + 0.5) / n
		var y: float = sag.call(x)
		var L := h * rng.randf_range(0.42, 1.0)
		var dx := rng.randf_range(-0.012, 0.012)
		p.tube(key, PackedVector3Array([Vector3(x, y, 0.042), Vector3(x + dx, y - L * 0.5, 0.036), Vector3(x + dx * 1.6, y - L, 0.030)]), 0.0036, 5, true)
		for g in 3:
			for q in rng.randi_range(0, 5):
				var t := 0.22 + 0.27 * g + 0.030 * q / maxf(0.3, L)
				if t < 0.96:
					p.ball(key, Vector3(x + dx * t * 1.3, y - L * t, 0.040 - 0.010 * t), 0.0082, 6, 1.1)
	return nm


# ------------------------------------------------------------------ dice
## a die of alabaster s wide with a lamp in it, its spots of black stone let in; it stands on its four
## `worn`: how much of its edges has gone, as a share of its side
static func die(k: Cd, s: float, glow := "g.dice", worn := 0.07) -> String:
	var nm := "die_%d_%s_%d" % [roundi(s * 100), glow, roundi(worn * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	if worn < 0.1:
		p.bx(glow, -s * 0.5, 0.0, -s * 0.5, s * 0.5, s, s * 0.5, s * worn)
	else:      # a cube on its way to being a ball
		for q: Basis in [Basis.IDENTITY, Basis(Vector3.UP, PI), Basis(Vector3.UP, PI * 0.5), Basis(Vector3.UP, -PI * 0.5), Basis(Vector3.RIGHT, -PI * 0.5), Basis(Vector3.RIGHT, PI * 0.5)]:
			p.push(Transform3D(q, Vector3(0, s * 0.5, 0)))
			var rows: Array = []
			for i in 13:
				var row := PackedVector3Array()
				for j in 13:
					var c := Vector3(j / 6.0 - 1.0, 1.0 - i / 6.0, 1.0)
					var n := pow(pow(absf(c.x), 5.0) + pow(absf(c.y), 5.0) + 1.0, 0.2)      # (a rounded cube)
					row.append(c / n * s * 0.5)
				rows.append(row)
			p.sheet(glow, rows, false, -1.0, false)
			p.pop()
	var spots := {1: [[0, 0]], 2: [[-1, -1], [1, 1]], 3: [[-1, -1], [0, 0], [1, 1]], 5: [[-1, -1], [1, 1], [-1, 1], [1, -1], [0, 0]], 6: [[-1, -1], [-1, 0], [-1, 1], [1, -1], [1, 0], [1, 1]]}
	for q: Array in [[1, Basis.IDENTITY], [6, Basis(Vector3.UP, PI)], [2, Basis(Vector3.UP, PI * 0.5)], [5, Basis(Vector3.UP, -PI * 0.5)], [3, Basis(Vector3.RIGHT, -PI * 0.5)]]:
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, s * 0.5, 0)) * Transform3D(q[1], Vector3.ZERO))
		for u: Array in spots[q[0]]:
			p.lathe_z("blk", Vector3(float(u[0]) * s * 0.25, float(u[1]) * s * 0.25, s * 0.5 - 0.004), s * 0.082, 0.010, 20)
		p.pop()
	return nm


# ------------------------------------------------------------------ the bed
## THE BARGE: a bed 5.6 m from stem to stern (z: the prow at +z) and 3.2 across, lacquered midnight, planked in gilt, a mast at its head and one great sail let down
## behind the pillows and blown forward over them; a lantern at the prow. It draws no water: it lies in two waves of white marble.
## `bed`: the Sultan's: black lacquer and old gold, no mast; it lies in two cradles of black stone (cd_z_sultan.gd hangs a mist of gauze over it)
static func barge(k: Cd, bed := false) -> String:
	var nm := "barge_bed" if bed else "barge"
	if k.has_part(nm):
		return nm
	var bolster := Parts.bolster(k, "da.#2a3358", 0.15, 1.5)
	var c1 := Parts.cushion(k, "sk.#8d8f98", 0.72, 0.52, 0.20)
	var c2 := Parts.cushion(k, "vt.nv", 0.60, 0.44, 0.18)
	var p := k.piece(nm)
	var L := 5.6
	var B := 1.60
	var wide := func(u: float) -> float: return B * pow(maxf(0.0, 1.0 - pow(absf(u), 2.6)), 0.60)
	var top := func(u: float) -> float: return 0.66 + (1.05 if u > 0.0 else 0.62) * pow(absf(u), 3.4)
	var keel := func(u: float) -> float: return 0.07 + 0.72 * pow(absf(u), 4.0)
	var at := func(u: float, v: float, out: float) -> Vector3:
		var b: float = wide.call(u)
		var y0: float = keel.call(u)
		var y1: float = top.call(u)
		return Vector3(signf(v) * (b * pow(absf(v), 0.62) + out), y0 + (y1 - y0) * pow(absf(v), 2.1), u * L * 0.5)
	var rows: Array = []
	var ins: Array = []
	for j in 41:
		var u := -1.0 + 2.0 * j / 40.0
		var row := PackedVector3Array()
		var row2 := PackedVector3Array()
		for i in 25:
			var v := -1.0 + i / 12.0
			row.append(at.call(u, v, 0.0))
			row2.append((at.call(u, v, 0.0) as Vector3) * Vector3(0.965, 1, 0.99) + Vector3(0, 0.02 * (1.0 - absf(v)), 0))
		rows.append(row)
		ins.append(row2)
	p.sheet("lq.bk", rows, false, 1.0)
	p.sheet("wal", ins, false, -1.0)
	for s: float in [-1.0, 1.0]:
		var rail := PackedVector3Array()
		for j in 49:
			var u := -1.0 + 2.0 * j / 48.0
			rail.append(at.call(u, s, -0.012))
		p.tube("gilt.2", rail, 0.034, 10, true)
		for v: float in [0.30, 0.42, 0.53, 0.63, 0.72, 0.80, 0.875]:
			var line := PackedVector3Array()
			for j in 41:
				line.append(at.call(-0.97 + 1.94 * j / 40.0, s * v, 0.004))
			p.tube("gilt.2", line, 0.0045, 5)
		# under the rail a row of small round heads, one a hand from the next
		for j in 57:
			var u := -0.84 + 1.68 * j / 56.0
			p.ball("gilt.2", at.call(u, s * 0.945, 0.004), 0.013, 8)
	# stem and stern: the one runs up into a scroll with the lantern's hook in it, the other into a smaller one
	for q: Array in [[1.0, 1.0], [-1.0, 0.62]]:
		var e := Vector3(0, top.call(q[0]), float(q[0]) * L * 0.5)
		var f: float = q[1]
		var pts := PackedVector3Array([e + Vector3(0, -0.35 * f, -float(q[0]) * 0.18 * f), e])
		for j in 26:
			var t := j / 25.0
			var a := -0.35 + t * TAU * 1.22
			var r := lerpf(0.40, 0.07, t) * f
			pts.append(e + Vector3(0, 0.62 * f + sin(a - PI * 0.5) * r * 1.05, float(q[0]) * (0.16 * f + cos(a - PI * 0.5) * r)))
		p.tube("gilt.2", pts, _taper(pts.size(), 0.050 * f, 0.014), 10, true)
	# deck, mattress, coverlet, pillows (the head is astern)
	var plan := func(lo: float, hi: float, in_: float) -> PackedVector2Array:
		var a := PackedVector2Array()
		for j in 21:
			var u := lerpf(lo, hi, j / 20.0)
			a.append(v2(maxf(0.05, float(wide.call(u)) - in_), u * L * 0.5))
		var b := PackedVector2Array(a)
		b.reverse()
		for w: Vector2 in b:
			a.append(v2(-w.x, w.y))
		return a
	p.flat("wal", plan.call(-0.93, 0.93, 0.05), 0.60)
	p.loft("mu.cm", [[plan.call(-0.74, 0.70, 0.20), 0.60], [plan.call(-0.75, 0.71, 0.14), 0.66], [plan.call(-0.75, 0.71, 0.14), 0.80], [plan.call(-0.74, 0.70, 0.18), 0.86], [plan.call(-0.72, 0.68, 0.28), 0.885]], true, {"top": true})
	p.loft("da.nv", [[plan.call(-0.20, 0.725, 0.125), 0.62], [plan.call(-0.20, 0.725, 0.120), 0.81], [plan.call(-0.195, 0.715, 0.17), 0.885], [plan.call(-0.19, 0.69, 0.28), 0.912]], true, {"top": true})
	p.loft("mu.cm", [[plan.call(-0.27, -0.19, 0.118), 0.62], [plan.call(-0.27, -0.19, 0.115), 0.82], [plan.call(-0.265, -0.195, 0.17), 0.895], [plan.call(-0.26, -0.20, 0.28), 0.925]], true, {"top": true})
	p.put_flat(bolster, Transform3D(Basis.IDENTITY, Vector3(0, 0.885, -1.78)), k)
	for q: Array in [[-0.42, -1.42, 0.08], [0.42, -1.44, -0.06]]:
		p.put_flat(c1, Transform3D(Basis(Vector3.UP, q[2]) * Basis(Vector3.RIGHT, -0.42), Vector3(q[0], 0.95, q[1])), k)
	p.put_flat(c2, Transform3D(Basis(Vector3.RIGHT, -0.36), Vector3(0.0, 1.00, -1.18)), k)
	if not bed:      # mast, yard, sail
		var zm := -1.98
		p.tube("wal", PackedVector3Array([Vector3(0, 0.3, zm), Vector3(0, 5.35, zm)]), [0.062, 0.042], 14, true)
		for y: float in [1.2, 2.6, 4.0, 5.0]:
			p.lathe_at("brass", v2(0.0, zm), PackedVector2Array([v2(0.050, y - 0.05), v2(0.070, y - 0.03), v2(0.070, y + 0.03), v2(0.048, y + 0.05)]), 16)
		p.lathe_at("brass", v2(0.0, zm), PackedVector2Array([v2(0.03, 5.34), v2(0.10, 5.40), v2(0.10, 5.46), v2(0.03, 5.52), v2(0.0, 5.66)]), 18)
		p.tube("wal", PackedVector3Array([Vector3(-2.0, 4.80, zm + 0.07), Vector3(0, 4.88, zm + 0.07), Vector3(2.0, 4.80, zm + 0.07)]), [0.026, 0.040, 0.026], 10, true)
		for s: float in [-1.0, 1.0]:
			p.ball("brass", Vector3(s * 2.02, 4.80, zm + 0.07), 0.045, 12, 1.0)
		var w := 3.7
		Parts.cloth(p, "mu.cm", w, 4.1, 26, 26, func(u: float, v: float) -> Vector3:
			var x := (u - 0.5) * w * (1.0 - 0.10 * sin(v * PI) - 0.20 * v)
			var full := 1.0 - pow(absf(2.0 * u - 1.0), 2.4) * 0.72
			var fold := 0.020 * sin(u * 46.0) * (1.0 - 0.6 * sin(v * PI))
			return Vector3(x, 4.80 + 0.08 * (1.0 - absf(2.0 * u - 1.0)) - v * 3.72 - 0.10 * sin(u * PI) * v, zm + 0.10 + 1.55 * sin(minf(1.0, v * 1.12) * PI * 0.86) * full * (1.0 - 0.45 * v) + fold), true, true)
		for s: float in [-1.0, 1.0]:      # stays, and the sheets that hold the sail's feet to the rail
			for u: float in [-0.55, 0.15, 0.62]:
				var e: Vector3 = at.call(u, s, 0.0)
				p.tube("rope", PackedVector3Array([Vector3(0, 5.30, zm), e]), 0.007, 5)
			p.tube("rope", PackedVector3Array([Vector3(s * 1.33, 1.10, zm + 0.42), at.call(-0.66, s, 0.0)]), 0.008, 5)
	# the lantern's arm
	p.tube("brass", PackedVector3Array([Vector3(0, 2.42, 2.95), Vector3(0, 2.62, 3.16), Vector3(0, 2.60, 3.36), Vector3(0, 2.50, 3.38)]), 0.012, 7, true)
	if bed:      # two cradles of black stone, cut to the hull
		for q: float in [-1.32, 1.32]:
			var u := q / (L * 0.5)
			var b: float = wide.call(u)
			var o := PackedVector2Array([v2(b * 0.80, 0.0), v2(b * 0.86, 0.10), v2(b * 0.80, 0.30)])
			for j in 13:
				var v := lerpf(0.62, -0.62, j / 12.0)
				var e: Vector3 = at.call(u, v, 0.0)
				o.append(v2(e.x, e.y + 0.012))
			o.append_array(PackedVector2Array([v2(-b * 0.80, 0.30), v2(-b * 0.86, 0.10), v2(-b * 0.80, 0.0)]))
			p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, q)))
			Parts.raised(p, "basp", o, -0.13, 0.13)
			p.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
			p.plate("basp", o, 0.13)
			p.pop()
			p.pop()
	return nm


static func _taper(n: int, a: float, b: float) -> Array:
	var out: Array = []
	for j in n:
		out.append(lerpf(a, b, float(j) / (n - 1)))
	return out


# ------------------------------------------------------------------ the council's things
## a seat of an office: a low broad throne 1.25 across, its back cut in a shape of its own (one of Cd.outline's), a gilt sign on it (part's name, or "")
static func seat_of_state(k: Cd, hue: String, head: String, sign_ := "", wood := "lq.#1b1511", line := "bron") -> String:
	var nm := "seat_%s_%s_%s" % [hue, head, sign_]
	if k.has_part(nm):
		return nm
	var bed := Parts.cushion(k, "vt." + hue, 1.06, 0.80, 0.16, line)
	var pillow := Parts.bolster(k, "vt." + hue, 0.085, 0.62, line)
	var p := k.piece(nm)
	p.sb(wood, -0.62, 0.06, -0.50, 0.62, 0.34, 0.44, 0.012)
	p.bx(line, -0.635, 0.29, -0.51, 0.635, 0.325, 0.455, 0.0, "tb")
	for q: Array in [[-0.55, -0.42], [0.55, -0.42], [-0.55, 0.37], [0.55, 0.37]]:
		p.lathe_at(line, v2(q[0], q[1]), PackedVector2Array([v2(0.0, 0.0), v2(0.05, 0.0), v2(0.055, 0.03), v2(0.035, 0.07)]), 12)
	var l := Cd.moved(Cd.outline(head, 1.22, 1.36, 8), v2(0.0, 0.32))
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0, 0.0, -0.44)))
	Parts.raised(p, wood, l, -0.04, 0.03)
	p.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.08)))
	var back := PackedVector2Array()
	for j in range(l.size() - 1, -1, -1):
		back.append(l[j] * v2(-1.0, 1.0))
	p.plate(wood, back, -0.04)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.08)))
	p.mould(line, back, Cd.prof_rope(0.075, 0.06), true)      # (the other half of the rope: one walks round behind it)
	p.pop()
	p.pop()
	p.mould(line, l, Cd.prof_rope(0.075, 0.06), true)
	p.plate("da." + hue, Cd.moved(Cd.outline(head, 0.86, 1.02, 8), v2(0.0, 0.44)), 0.045)
	p.mould(line, Cd.moved(Cd.outline(head, 0.86, 1.02, 8), v2(0.0, 0.44)), Cd.prof_rope(0.03, 0.03), true)
	p.pop()
	if sign_ != "":
		p.put_flat(sign_, Transform3D(Basis(Vector3.RIGHT, -0.10).scaled(Vector3.ONE * 0.15), Vector3(0, 1.10, -0.445)), k)
	p.put_flat(bed, Transform3D(Basis.IDENTITY, Vector3(0, 0.33, 0.0)), k)
	p.put_flat(pillow, Transform3D(Basis.IDENTITY, Vector3(0, 0.49, -0.30)), k)
	return nm


## the realm cut in stone, r across from the middle: its hills in malachite and white, the Alph let into it in silver, the city a pin of gold; its floor at 0
static func realm(k: Cd, r: float) -> String:
	var nm := "realm_%d" % roundi(r * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var nz := FastNoiseLite.new()
	nz.seed = 404
	nz.frequency = 1.15 / r
	nz.fractal_octaves = 4
	var river := func(t: float) -> Vector2:      # (from the hills in the south to the lake in the north)
		return v2(0.16 * r * sin(t * 7.0) * (1.0 - 0.5 * t) + 0.20 * r * (1.0 - t), lerpf(0.86, -0.50, t) * r)
	var high := func(q: Vector2) -> float:
		var d := 9.0
		for j in 25:
			d = minf(d, q.distance_to(river.call(j / 24.0)))
		var e := q.length() / r
		var hills := pow(clampf(0.5 + 0.9 * nz.get_noise_2d(q.x, q.y), 0.0, 1.0), 1.7)
		var south := clampf((q.y / r + 0.75) * 0.75, 0.10, 1.25)
		var lake := smoothstep(0.30, 0.46, q.distance_to(v2(0.0, -0.66 * r)) / r)
		return (0.02 + 0.30 * r * 0.55 * hills * south * smoothstep(0.03, 0.30, d / r)) * lake * (1.0 - smoothstep(0.93, 1.0, e)) + 0.004
	var nr := 26
	var na := 84
	var H: Array = []
	for i in nr + 1:
		var row := PackedVector3Array()
		for j in na + 1:
			var a := TAU * (j % na) / na
			var q := v2(cos(a), sin(a)) * r * maxf(0.002, float(i) / nr)
			row.append(Vector3(q.x, high.call(q), q.y))
		H.append(row)
	for i in nr:
		for j in na:
			var a: Vector3 = H[i][j]
			var b: Vector3 = H[i][j + 1]
			var c: Vector3 = H[i + 1][j + 1]
			var d: Vector3 = H[i + 1][j]
			var m := (a + b + c + d) * 0.25
			var n := (d - a).cross(b - a)
			if n.y < 0.0:
				n = -n
			n = n.normalized()
			var steep := n.y < 0.72
			var key := "laz" if m.y < 0.007 else ("cal" if m.y > 0.085 * r else ("gz.dg" if steep else ("gz.em" if m.y < 0.045 * r else "gz.go")))
			p.quad(key, a, b, c, d, n)
	var line := PackedVector3Array()
	for j in 40:
		var q: Vector2 = river.call(j / 39.0)
		line.append(Vector3(q.x, float(high.call(q)) + 0.004, q.y))
	p.tube("silv", line, 0.010, 6)
	p.lathe_at("gilt", river.call(0.86) + v2(0.05, 0.0), PackedVector2Array([v2(0.0, 0.085), v2(0.014, 0.06), v2(0.020, 0.045), v2(0.016, 0.03), v2(0.016, 0.0)]), 12)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for j in 19:      # pins: red where something is owed, black where somebody has not written
		var a := rng.randf() * TAU
		var q := v2(cos(a), sin(a)) * r * sqrt(rng.randf_range(0.05, 0.75))
		var y: float = high.call(q)
		p.tube("brass", PackedVector3Array([Vector3(q.x, y, q.y), Vector3(q.x, y + 0.09, q.y)]), 0.0022, 5)
		p.ball("gz.cr" if j % 4 != 3 else "blk", Vector3(q.x, y + 0.095, q.y), 0.011, 8, 1.0)
	return nm


## a counting frame w by h on a wall, foot at the origin: red lacquer, brass rods, and on each rod seven beads: jade and ivory for what there is, coral for what is owed
static func abacus(k: Cd, w: float, h: float, rods: int, seed_ := 1) -> String:
	var nm := "abacus_%d_%d_%d_%d" % [roundi(w * 100), roundi(h * 100), rods, seed_]
	if k.has_part(nm):
		return nm
	var f := clampf(h * 0.0615, 0.035, 0.16)      # (its timbers are as thick as a frame of that height wants them)
	var bar := h * 0.69
	var b := minf((bar - f) / 6.4, (h - bar - f * 1.56) / 2.6)
	var bead := {}
	for key: String in ["lq.ox", "horn", "blkw"]:
		var q := k.piece("bead_%s_%d" % [key, roundi(b * 1000)])
		var e := minf(0.018, b * 0.12)
		q.lathe(key, PackedVector2Array([v2(e, -b * 0.42), v2(b * 0.30, -b * 0.40), v2(b * 0.60, 0.0), v2(b * 0.30, b * 0.40), v2(e, b * 0.42)]), 18 if b > 0.1 else 12)
		bead[key] = "bead_%s_%d" % [key, roundi(b * 1000)]
	var p := k.piece(nm)
	var rng := RandomNumberGenerator.new()
	rng.seed = 900 + seed_
	var d := maxf(0.06, f * 1.25)
	var mid := 0.02 + d * 0.55
	for q: Array in [[-w * 0.5, 0.0, w * 0.5, f], [-w * 0.5, h - f, w * 0.5, h], [-w * 0.5, 0.0, -w * 0.5 + f, h], [w * 0.5 - f, 0.0, w * 0.5, h], [-w * 0.5, bar, w * 0.5, bar + f * 0.56]]:
		p.bx("wal", q[0], q[1], 0.02, q[2], q[3], 0.02 + d, minf(0.012, f * 0.12))
	p.bx("lq.bk", -w * 0.5 + f * 0.6, f * 0.6, 0.0, w * 0.5 - f * 0.6, h - f * 0.6, 0.026, 0.0, "n")
	for y: float in [f, h - f * 1.12]:
		p.bx("brass", -w * 0.5 + f, y, 0.03, w * 0.5 - f, y + f * 0.12, 0.024 + d, 0.0)
	for j in rods:
		var x := -w * 0.5 + f + (w - 2.0 * f) * (j + 0.5) / rods
		p.tube("brass", PackedVector3Array([Vector3(x, f * 0.9, mid), Vector3(x, h - f * 0.9, mid)]), minf(0.012, b * 0.085), 6)
		var up := rng.randi_range(0, 5)
		var red := j > rods * 0.45 and rng.randf() < 0.8
		for i in 5:
			var y := f * 1.12 + b * (i + 0.5) if i < 5 - up else bar - b * (4.5 - i)
			p.put_flat(bead["lq.ox" if red else ("horn" if i % 2 == 0 else "blkw")], Transform3D(Basis.IDENTITY, Vector3(x, y, mid)), k)
		var top := rng.randi_range(0, 2)
		for i in 2:
			p.put_flat(bead["lq.ox" if red else "blkw"], Transform3D(Basis.IDENTITY, Vector3(x, bar + f * 0.6 + b * (i + 0.5) if i < top else h - f * 1.12 - b * (1.5 - i), mid)), k)
	return nm


# ------------------------------------------------------------------ books
const SPINES := ["le.#4a2416", "le.#2b1a12", "le.#4f1c16", "le.#1f2c27", "le.#1d2433", "le.#6b5638", "le.#3a2a1c", "le.#8a7550", "le.#5b3a22", "wo.#7d6c55", "le.#241d1a"]      # (calf, goat, vellum; a few are dyed)


## a run of books w long, room high, d deep, from the origin along x, backs to +z
static func _books(p: Cd, x0: float, x1: float, y: float, d: float, room: float, rng: RandomNumberGenerator, keys: Array) -> void:
	var x := x0
	var set_ := 0
	var key := ""
	var hh := 0.3
	var t := 0.05
	while x < x1 - 0.03:
		if set_ <= 0:
			set_ = rng.randi_range(1, 7)
			key = keys[rng.randi() % keys.size()]
			hh = minf(room * 0.93, rng.randf_range(0.21, 0.36))
			t = rng.randf_range(0.030, 0.068)
		set_ -= 1
		var h2 := hh * rng.randf_range(0.985, 1.0)
		if rng.randf() < 0.035:      # (a gap, or a few laid flat)
			var n := rng.randi_range(2, 4)
			if x + 0.30 < x1:
				for q in n:
					p.bx(keys[rng.randi() % keys.size()], x + 0.012 * (q % 2), y + 0.05 * q, d * 0.20, x + 0.27, y + 0.05 * q + 0.046, d * 0.84, 0.0, "b")
				x += 0.30
			set_ = 0
			continue
		p.bx(key, x, y, d * 0.24, x + t - 0.002, y + h2, d * (0.86 + 0.03 * rng.randf()), 0.0, "bn")
		x += t


## one bay of the library's walls: w wide, h high, n shelves; `kind`: which books
static func bookcase(k: Cd, w: float, h: float, n: int, seed_: int, o := {}) -> String:
	var wood: String = o.get("wood", "oak")
	var d: float = o.get("d", 0.38)
	var nm := "bookbay_%d_%d_%d_%d_%s" % [roundi(w * 100), roundi(h * 100), n, seed_, wood]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5000 + seed_
	for s: float in [-1.0, 1.0]:
		p.bx(wood, minf(s * w * 0.5, s * (w * 0.5 - 0.035)), 0.0, 0.0, maxf(s * w * 0.5, s * (w * 0.5 - 0.035)), h, d, 0.0, "bn")
	p.bx(wood, -w * 0.5, 0.0, 0.0, w * 0.5, 0.10, d + 0.02, 0.0, "bn")
	p.bx(wood, -w * 0.5, h - 0.06, 0.0, w * 0.5, h, d + 0.04, 0.0, "n")
	p.bx("gilt", -w * 0.5, h - 0.075, d - 0.002, w * 0.5, h - 0.06, d + 0.03, 0.0, "n")
	p.quad("lq.bk", Vector3(-w * 0.5, 0.1, 0.012), Vector3(w * 0.5, 0.1, 0.012), Vector3(w * 0.5, h, 0.012), Vector3(-w * 0.5, h, 0.012), Vector3(0, 0, 1))
	var step := (h - 0.16) / n
	for i in n:
		var y := 0.10 + step * i
		if i > 0:
			p.bx(wood, -w * 0.5 + 0.03, y - 0.028, 0.012, w * 0.5 - 0.03, y, d - 0.01, 0.0, "new")
		if o.get("scrolls", false) and (i + seed_) % 3 == 0:
			var x := -w * 0.5 + 0.09
			while x < w * 0.5 - 0.06:
				for q in 3:
					if 0.045 + 0.085 * q + 0.045 < step - 0.03 and rng.randf() < 0.9:
						p.lathe_z("mu.cm", Vector3(x, y + 0.045 + 0.085 * q, d * 0.12), 0.041, d * 0.74, 10)
						p.lathe_z("maho", Vector3(x, y + 0.045 + 0.085 * q, d * 0.05), 0.015, d * 0.90, 7)
				x += 0.09
		else:
			_books(p, -w * 0.5 + 0.045, w * 0.5 - 0.045, y, d, step - 0.03, rng, o.get("keys", SPINES))
	return nm


## a wheel of books: an eight-sided press r to its faces' middle, h high, that turns on a pivot when it is pushed. `keys`: its bindings; hue: its lacquer
static func book_wheel(k: Cd, r: float, h: float, hue: String, keys: Array, seed_ := 1) -> String:
	var nm := "bookwheel_%s_%d_%d" % [hue, roundi(r * 100), seed_]
	if k.has_part(nm):
		return nm
	var w := 2.0 * r * tan(PI / 8.0) - 0.14
	var wheel := k.wheel_part("gilt", 8)
	var made: Array = []
	for j in 8:
		made.append(bookcase(k, w, h - 1.55, roundi((h - 1.55) / 0.41), seed_ * 10 + j, {"wood": "lq." + hue, "keys": keys, "d": 0.36, "scrolls": true}))
	var p := k.piece(nm)
	var ring := func(q: float) -> PackedVector2Array: return Cd.ring(8, q / cos(PI / 8.0), Vector2.ZERO, PI / 8.0)
	p.prism("lq." + hue, ring.call(r), 0.34, 0.92, {"top": true, "bot": true})
	p.prism("gilt", ring.call(r + 0.03), 0.86, 0.92, {"top": true, "bot": true})
	p.prism("gilt", ring.call(r + 0.03), 0.34, 0.40, {"top": true, "bot": true})
	p.prism("lq." + hue, ring.call(r + 0.10), h - 0.60, h - 0.42, {"top": true, "bot": true})
	p.prism("gilt", ring.call(r + 0.14), h - 0.42, h - 0.36, {"top": true, "bot": true})
	p.taper("rf.go", ring.call(r + 0.42), h - 0.38, ring.call(0.34), h + 0.62, {"top": true, "bot": true})
	p.lathe("gilt", PackedVector2Array([v2(0.34, h + 0.60), v2(0.40, h + 0.68), v2(0.22, h + 0.86), v2(0.30, h + 1.02), v2(0.10, h + 1.24), v2(0.05, h + 1.6), v2(0.0, h + 1.7)]), 24)
	for j in 8:
		var a := TAU * j / 8.0
		p.push(Transform3D(Basis(Vector3.UP, a), Vector3.ZERO))
		p.put_flat(made[j], Transform3D(Basis.IDENTITY, Vector3(0, 0.92, r - 0.34)), k)
		p.put_flat(wheel, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.18), Vector3(0, 0.63, r)), k)
		# a bar to push it by, a little bell under the eave
		p.tube("maho", PackedVector3Array([Vector3(-w * 0.36, 1.02, r + 0.02), Vector3(-w * 0.36, 1.02, r + 0.20), Vector3(w * 0.36, 1.02, r + 0.20), Vector3(w * 0.36, 1.02, r + 0.02)]), 0.022, 8, true)
		p.pop()
		p.push(Transform3D(Basis(Vector3.UP, a + PI / 8.0), Vector3.ZERO))
		var e := r / cos(PI / 8.0)
		p.tube("gilt", PackedVector3Array([Vector3(0, 0.34, e - 0.05), Vector3(0, h - 0.5, e - 0.05)]), 0.055, 10)
		p.tube("gilt", PackedVector3Array([Vector3(0, h + 0.62, 0.34), Vector3(0, h - 0.10, e * 0.62), Vector3(0, h - 0.33, e + 0.30), Vector3(0, h - 0.22, e + 0.52), Vector3(0, h - 0.02, e + 0.60)]), [0.03, 0.035, 0.035, 0.03, 0.008], 8, true)
		p.lathe_at("brass", v2(0.0, e + 0.42), PackedVector2Array([v2(0.0, h - 0.49), v2(0.05, h - 0.50), v2(0.035, h - 0.46), v2(0.02, h - 0.37), v2(0.0, h - 0.36)]), 12)
		p.pop()
	return nm


## a library ladder, its foot at the origin, leaning back (-z) to height h
static func ladder(k: Cd, h: float, lean := 0.62) -> String:
	var nm := "ladder_%d" % roundi(h * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for s: float in [-0.22, 0.22]:
		p.tube("maho", PackedVector3Array([Vector3(s, 0.05, 0), Vector3(s, h, -lean)]), 0.024, 8, true)
		p.lathe_z("brass", Vector3(s, 0.045, 0.0), 0.045, 0.03, 12)
	var n := int(h / 0.29)
	for j in range(1, n):
		var t := float(j) / n
		p.tube("maho", PackedVector3Array([Vector3(-0.22, h * t, -lean * t), Vector3(0.22, h * t, -lean * t)]), 0.016, 7)
	return nm


## an ear trumpet a metre long, its bell at the origin opening to -z: a brass flower at a lattice
static func ear(k: Cd) -> String:
	if k.has_part("ear"):
		return "ear"
	var p := k.piece("ear")
	p.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO))
	p.lathe("brass", PackedVector2Array([v2(0.17, 0.0), v2(0.12, -0.05), v2(0.075, -0.13), v2(0.045, -0.26), v2(0.028, -0.45)]), 24)
	p.lathe("brass", PackedVector2Array([v2(0.17, 0.0), v2(0.12, -0.05), v2(0.075, -0.13), v2(0.045, -0.26), v2(0.028, -0.45)]), 24, 0.0, TAU, true)
	p.pop()
	p.tube("brass", PackedVector3Array([Vector3(0, 0, 0.44), Vector3(0, -0.02, 0.60), Vector3(0.02, -0.10, 0.74), Vector3(0.05, -0.12, 0.88), Vector3(0.06, -0.08, 0.98)]), [0.028, 0.024, 0.02, 0.016, 0.013], 10, true)
	p.ball("cal", Vector3(0.06, -0.075, 0.99), 0.018, 10, 1.0)
	return "ear"


# ------------------------------------------------------------------ the eight dues
## THE EIGHT SIGNS of what the realm owes and is owed: 0 a hand (work), 1 a fleece (wool), 2 a coin, 3 a leaf (tea), 4 a stone with a vein of opal (the Fifth), 5 a drop (water by the hour),
## 6 a poppy's head (a dream, from whoever has nothing else), 7 a cone (salt). In a circle of radius s, t proud of the plane z 0; `line`: what its lines are made of
static func sign_of(k: Cd, j: int, key: String, s := 0.4, t := 0.03, line := "gilt") -> String:
	var nm := "due_%d_%s_%d_%d_%s" % [j, key, roundi(s * 100), roundi(t * 1000), line]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var put := func(poly: PackedVector2Array, what: String, z1: float) -> void:
		Parts.raised(p, what, Cd.scaled(poly, s), 0.0, z1)
	var oval := func(c: Vector2, a: float, b: float, turn: float, n: int) -> PackedVector2Array:
		var out := PackedVector2Array()
		for i in n:
			var u := TAU * i / n
			out.append(c + v2(cos(u) * a, sin(u) * b).rotated(turn))
		return out
	match j:
		0:
			put.call(PackedVector2Array([v2(-0.30, -0.90), v2(0.30, -0.90), v2(0.42, -0.40), v2(0.40, 0.02), v2(-0.40, 0.02), v2(-0.42, -0.40)]), key, t)
			for q: Array in [[-0.32, 0.36, 0.42, 0.06], [-0.11, 0.46, 0.50, 0.02], [0.11, 0.44, 0.48, -0.02], [0.32, 0.30, 0.38, -0.07]]:
				put.call(oval.call(v2(q[0], q[1]), 0.098, q[2], q[3], 14), key, t * 0.99)
			put.call(oval.call(v2(0.58, -0.18), 0.105, 0.36, -0.72, 14), key, t * 0.98)
			put.call(oval.call(v2(0.0, -0.40), 0.17, 0.17, 0.0, 16), line, t * 1.25)
		1:
			var o := PackedVector2Array()
			for i in 64:
				var u := TAU * i / 64.0
				o.append(v2(cos(u), sin(u)) * (0.74 + 0.13 * absf(sin(u * 4.0))))
			put.call(o, key, t)
			var w := PackedVector3Array()
			for i in 40:
				var u := i * 0.42
				w.append(Vector3(cos(u), sin(u), 0) * (0.06 + 0.016 * i) * s + Vector3(0, 0, t))
			p.tube(line, w, s * 0.034, 6)
		2:
			put.call(oval.call(Vector2.ZERO, 0.86, 0.86, 0.0, 40), key, t)
			put.call(oval.call(Vector2.ZERO, 0.70, 0.70, 0.0, 36), line, t * 1.2)
			put.call(oval.call(Vector2.ZERO, 0.62, 0.62, 0.0, 36), key, t * 1.35)
			put.call(PackedVector2Array([v2(-0.2, -0.2), v2(0.2, -0.2), v2(0.2, 0.2), v2(-0.2, 0.2)]), "blk", t * 1.5)
		3:
			var l := PackedVector2Array()
			for i in 13:
				l.append(v2(-0.46 * sin(PI * i / 12.0), -0.78 + 1.62 * i / 12.0))
			for i in range(1, 12):
				l.append(v2(0.46 * sin(PI * (12 - i) / 12.0), -0.78 + 1.62 * (12 - i) / 12.0))
			put.call(l, key, t)
			p.tube(line, PackedVector3Array([Vector3(0.0, -0.98 * s, t * 0.6), Vector3(0, -0.4 * s, t), Vector3(0, 0.74 * s, t)]), s * 0.026, 6)
			for i in 5:
				var y := -0.44 + 0.24 * i
				var x := 0.36 * sin(PI * (y + 0.98) / 1.62)
				for e: float in [-1.0, 1.0]:
					p.tube(line, PackedVector3Array([Vector3(0, y * s, t), Vector3(e * x * s, (y + 0.20) * s, t)]), s * 0.016, 5)
		4:      # a brown stone, split, and what runs through it
			var rim := PackedVector2Array()
			for i in 11:
				var u := TAU * i / 11.0
				rim.append(v2(cos(u) * 0.88, sin(u) * 0.68) * (0.90 + 0.10 * sin(i * 2.3 + 0.7)))
			put.call(rim, key, t)
			var vein := PackedVector2Array()
			var over: Array = []
			for i in 13:
				var x := -0.80 + 1.60 * i / 12.0
				var y := 0.17 * sin(x * 3.1 + 0.5) + 0.05 * sin(x * 9.0)
				var h := 0.024 + 0.080 * pow(sin(PI * i / 12.0), 0.7) * (0.7 + 0.3 * sin(i * 1.9))
				vein.append(v2(x, y - h))
				over.append(v2(x, y + h))
			over.reverse()
			for q: Vector2 in over:
				vein.append(q)
			put.call(vein, "opal", t * 1.3)
		6:      # a poppy's head
			var c := PackedVector2Array()
			for i in 25:
				var u := lerpf(-PI * 0.5 + 0.22, PI * 1.5 - 0.22, i / 24.0)
				c.append(v2(cos(u) * 0.45, 0.08 + sin(u) * 0.50))
			put.call(c, key, t)
			put.call(PackedVector2Array([v2(-0.40, 0.56), v2(0.40, 0.56), v2(0.50, 0.74), v2(0.31, 0.68), v2(0.16, 0.82), v2(0.0, 0.70), v2(-0.16, 0.82), v2(-0.31, 0.68), v2(-0.50, 0.74)]), line, t * 1.25)
			p.tube(line, PackedVector3Array([Vector3(0.0, -0.40 * s, t * 0.6), Vector3(0.02 * s, -0.70 * s, t * 0.6), Vector3(0.10 * s, -0.98 * s, t * 0.6)]), s * 0.050, 7)
			for e: float in [-0.24, 0.0, 0.24]:
				var rib := PackedVector3Array()
				for i in 9:
					var u := lerpf(-PI * 0.42, PI * 0.42, i / 8.0)
					rib.append(Vector3(e * cos(u) * s, (0.08 + sin(u) * 0.49) * s, t))
				p.tube(line, rib, s * 0.016, 5)
		5:
			var d := PackedVector2Array()
			for i in 25:
				var u := deg_to_rad(lerpf(28.0, -208.0, i / 24.0))
				d.append(v2(cos(u) * 0.56, -0.30 + sin(u) * 0.56))
			d.append(v2(-0.20, 0.42))
			d.append(v2(0.0, 0.94))
			d.append(v2(0.20, 0.42))
			d.reverse()
			put.call(d, key, t)
			var g := PackedVector3Array()
			for i in 9:
				var u := deg_to_rad(lerpf(200.0, 290.0, i / 8.0))
				g.append(Vector3(cos(u) * 0.36 * s, (-0.30 + sin(u) * 0.36) * s, t))
			p.tube(line, g, s * 0.030, 6)
		_:
			put.call(PackedVector2Array([v2(-0.62, -0.66), v2(0.62, -0.66), v2(0.20, 0.62), v2(0.10, 0.76), v2(-0.10, 0.76), v2(-0.20, 0.62)]), key, t)
			for y: float in [-0.44, -0.12, 0.20]:
				var x := lerpf(0.62, 0.20, (y + 0.66) / 1.28)
				p.tube(line, PackedVector3Array([Vector3(-x * s, y * s, t), Vector3(x * s, y * s, t)]), s * 0.022, 5)
			put.call(PackedVector2Array([v2(-0.80, -0.82), v2(0.80, -0.82), v2(0.80, -0.72), v2(-0.80, -0.72)]), line, t)
	return nm
