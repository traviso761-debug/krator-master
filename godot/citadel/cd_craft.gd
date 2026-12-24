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


## the tailor's form for a man of two hundred and eighty kilograms: canvas over wicker, half a robe pinned to it: 1.95 m
static func form(k: Cd, cloth := "br.gold") -> String:
	var nm := "form_" + cloth
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("maho", PackedVector2Array([v2(0.0, 0.0), v2(0.34, 0.0), v2(0.34, 0.05), v2(0.08, 0.10), v2(0.045, 0.16), v2(0.045, 0.72)]), 24)
	var body := [v2(0.0, 0.70), v2(0.40, 0.72), v2(0.55, 0.84), v2(0.655, 1.04), v2(0.675, 1.18), v2(0.62, 1.38), v2(0.50, 1.56), v2(0.36, 1.70), v2(0.20, 1.79), v2(0.115, 1.83), v2(0.11, 1.93), v2(0.0, 1.95)]
	p.push(Transform3D(Basis.from_scale(Vector3(1, 1, 0.92)), Vector3.ZERO))
	p.lathe("mu.oc", PackedVector2Array(body), 40)
	var half := PackedVector2Array()
	for j in range(1, 9):
		half.append((body[j] as Vector2) + v2(0.014, 0.0))
	half.insert(0, v2(0.50, 0.40))
	half.insert(0, v2(0.54, 0.16))
	p.lathe(cloth, half, 40, 0.5, PI + 0.25)
	p.tube("sk.cr", _hoop(0.685, 1.16, 41), 0.006, 6)
	p.tube("sk.wh", PackedVector3Array([Vector3(0.10, 1.84, 0.02), Vector3(0.16, 1.80, 0.20), Vector3(0.30, 1.55, 0.44), Vector3(0.33, 1.20, 0.60), Vector3(0.31, 0.92, 0.60)]), 0.007, 6)
	p.pop()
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
static func quipu(k: Cd, w: float, h: float, seed_ := 1) -> String:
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
	p.tube("vt.oc", rope, 0.011, 7, true)
	var n := int(w / 0.042)
	var run := 0
	var hue := "cr"
	for j in n:
		if run <= 0:
			run = rng.randi_range(3, 9)
			hue = ["cr", "oc", "wh", "nv", "or", "ma", "em", "go", "pk", "bl"][rng.randi() % 10]
		run -= 1
		var x := -w * 0.5 + w * (j + 0.5) / n
		var y: float = sag.call(x)
		var L := h * rng.randf_range(0.42, 1.0)
		var key := "sk." + hue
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
static func die(k: Cd, s: float, glow := "g.dice") -> String:
	var nm := "die_%d_%s" % [roundi(s * 100), glow]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.bx(glow, -s * 0.5, 0.0, -s * 0.5, s * 0.5, s, s * 0.5, s * 0.07)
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
static func barge(k: Cd) -> String:
	var nm := "barge"
	if k.has_part(nm):
		return nm
	var bolster := Parts.bolster(k, "br.gold", 0.15, 1.5)
	var c1 := Parts.cushion(k, "sk.sy", 0.72, 0.52, 0.20)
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
	p.sheet("lq.nv", rows, false, 1.0)
	p.sheet("lq.cr", ins, false, -1.0)
	for s: float in [-1.0, 1.0]:
		var rail := PackedVector3Array()
		for j in 49:
			var u := -1.0 + 2.0 * j / 48.0
			rail.append(at.call(u, s, -0.012))
		p.tube("gilt", rail, 0.038, 10, true)
		for v: float in [0.42, 0.60, 0.76, 0.90]:
			var line := PackedVector3Array()
			for j in 41:
				line.append(at.call(-0.97 + 1.94 * j / 40.0, s * v, 0.004))
			p.tube("gilt", line, 0.007, 5)
		# a frieze of small wheels under the rail
		for j in 15:
			var u := -0.70 + 1.40 * j / 14.0
			var c: Vector3 = at.call(u, s * 0.955, 0.012)
			var e: Vector3 = at.call(u + 0.02, s * 0.955, 0.012)
			var d := (e - c).normalized()
			var n := Vector3(0, 1, 0).cross(d).normalized() * (1.0 if s > 0.0 else -1.0)
			p.push(Transform3D(Basis(Vector3.UP.cross(n).normalized(), Vector3.UP, n), c - Vector3(0, 0.035, 0)))
			p.lathe_z("gilt", Vector3.ZERO, 0.045, 0.02, 16)
			p.lathe_z("gz.tq", Vector3(0, 0, 0.012), 0.030, 0.014, 14)
			p.pop()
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
		p.tube("gilt", pts, _taper(pts.size(), 0.058 * f, 0.018), 10, true)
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
	p.flat("cedar", plan.call(-0.93, 0.93, 0.05), 0.60)
	p.loft("sk.sy", [[plan.call(-0.74, 0.70, 0.20), 0.60], [plan.call(-0.75, 0.71, 0.14), 0.66], [plan.call(-0.75, 0.71, 0.14), 0.80], [plan.call(-0.74, 0.70, 0.18), 0.86], [plan.call(-0.72, 0.68, 0.28), 0.885]], true, {"top": true})
	p.loft("br.pea", [[plan.call(-0.20, 0.725, 0.125), 0.62], [plan.call(-0.20, 0.725, 0.120), 0.81], [plan.call(-0.195, 0.715, 0.17), 0.885], [plan.call(-0.19, 0.69, 0.28), 0.912]], true, {"top": true})
	p.loft("br.gold", [[plan.call(-0.27, -0.19, 0.118), 0.62], [plan.call(-0.27, -0.19, 0.115), 0.82], [plan.call(-0.265, -0.195, 0.17), 0.895], [plan.call(-0.26, -0.20, 0.28), 0.925]], true, {"top": true})
	p.put_flat(bolster, Transform3D(Basis.IDENTITY, Vector3(0, 0.885, -1.78)), k)
	for q: Array in [[-0.42, -1.42, 0.08], [0.42, -1.44, -0.06]]:
		p.put_flat(c1, Transform3D(Basis(Vector3.UP, q[2]) * Basis(Vector3.RIGHT, -0.42), Vector3(q[0], 0.95, q[1])), k)
	p.put_flat(c2, Transform3D(Basis(Vector3.RIGHT, -0.36), Vector3(0.0, 1.00, -1.18)), k)
	# mast, yard, sail
	var zm := -1.98
	p.tube("lq.cr", PackedVector3Array([Vector3(0, 0.3, zm), Vector3(0, 5.35, zm)]), [0.062, 0.042], 14, true)
	for y: float in [1.2, 2.6, 4.0, 5.0]:
		p.lathe_at("gilt", v2(0.0, zm), PackedVector2Array([v2(0.050, y - 0.05), v2(0.070, y - 0.03), v2(0.070, y + 0.03), v2(0.048, y + 0.05)]), 16)
	p.lathe_at("gilt", v2(0.0, zm), PackedVector2Array([v2(0.03, 5.34), v2(0.10, 5.40), v2(0.10, 5.46), v2(0.03, 5.52), v2(0.0, 5.66)]), 18)
	p.tube("lq.cr", PackedVector3Array([Vector3(-2.0, 4.80, zm + 0.07), Vector3(0, 4.88, zm + 0.07), Vector3(2.0, 4.80, zm + 0.07)]), [0.026, 0.040, 0.026], 10, true)
	for s: float in [-1.0, 1.0]:
		p.ball("gilt", Vector3(s * 2.02, 4.80, zm + 0.07), 0.045, 12, 1.0)
	var w := 3.7
	Parts.cloth(p, "sk.wh", w, 4.1, 26, 26, func(u: float, v: float) -> Vector3:
		var x := (u - 0.5) * w * (1.0 - 0.10 * sin(v * PI) - 0.20 * v)
		var full := 1.0 - pow(absf(2.0 * u - 1.0), 2.4) * 0.72
		var fold := 0.020 * sin(u * 46.0) * (1.0 - 0.6 * sin(v * PI))
		return Vector3(x, 4.80 + 0.08 * (1.0 - absf(2.0 * u - 1.0)) - v * 3.72 - 0.10 * sin(u * PI) * v, zm + 0.10 + 1.55 * sin(minf(1.0, v * 1.12) * PI * 0.86) * full * (1.0 - 0.45 * v) + fold), true, true)
	for s: float in [-1.0, 1.0]:      # stays, and the sheets that hold the sail's feet to the rail
		for u: float in [-0.55, 0.15, 0.62]:
			var e: Vector3 = at.call(u, s, 0.0)
			p.tube("vt.go", PackedVector3Array([Vector3(0, 5.30, zm), e]), 0.007, 5)
		p.tube("vt.go", PackedVector3Array([Vector3(s * 1.33, 1.10, zm + 0.42), at.call(-0.66, s, 0.0)]), 0.008, 5)
	# the lantern's arm
	p.tube("brass", PackedVector3Array([Vector3(0, 2.42, 2.95), Vector3(0, 2.62, 3.16), Vector3(0, 2.60, 3.36), Vector3(0, 2.50, 3.38)]), 0.012, 7, true)
	# the waves it lies in: white marble, a hooked crest on a stair, as they are woven in the hill villages
	for s: float in [-1.0, 1.0]:
		for q: Array in [[-1.72, 0.86], [-0.62, 1.0], [0.52, 1.0], [1.60, 0.82]]:
			var g: float = q[1]
			var crest := PackedVector2Array()
			for w0: Vector2 in [v2(-0.56, 0.0), v2(0.56, 0.0), v2(0.56, 0.10), v2(0.44, 0.10), v2(0.44, 0.20), v2(0.32, 0.20), v2(0.32, 0.30), v2(0.20, 0.30), v2(0.20, 0.40), v2(-0.30, 0.40), v2(-0.30, 0.16), v2(-0.08, 0.16), v2(-0.08, 0.27), v2(-0.19, 0.27), v2(-0.19, 0.32), v2(0.0, 0.32), v2(0.0, 0.08), v2(-0.40, 0.08), v2(-0.40, 0.04), v2(-0.56, 0.04)]:
				crest.append(w0 * g)
			p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * s), Vector3(s * 1.02, 0.0, q[0])))
			if s < 0.0:      # (the crests all run toward the prow)
				var m := PackedVector2Array()
				for j in range(crest.size() - 1, -1, -1):
					m.append(crest[j] * v2(-1.0, 1.0))
				crest = m
			Parts.raised(p, "cal", crest, -0.30, 0.20)
			p.pop()
	return nm


static func _taper(n: int, a: float, b: float) -> Array:
	var out: Array = []
	for j in n:
		out.append(lerpf(a, b, float(j) / (n - 1)))
	return out
