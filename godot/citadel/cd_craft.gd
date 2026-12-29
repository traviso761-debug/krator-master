extends RefCounted
## THINGS MADE FOR THIS HOUSE (2026-12-24): what no catalogue has. Robes and turbans, the Sultan's tailor's form, debts tied in cords, dice one can sit on, a bed
## that is a barge. Each function draws a part once and returns its name (as cd_parts.gd does): foot at the origin, front to +z, unless it says otherwise.
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Beast := preload("res://citadel/cd_beast.gd")
const DYES := ["cr", "or", "sf", "go", "li", "em", "tq", "sy", "bl", "nv", "vi", "mg", "pk", "ro"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ clothes
## a robe hung on a peg by the loop of its collar, which is at the origin; it looks to +z and falls to -h. Nobody is in it: the shoulders give way, the cloth falls together into long folds,
## the sleeves hang down close beside it and are not quite alike, and in front, where the one side lies over the other, it opens lower down upon its lining (`trim`, which also binds its edges)
static func robe(k: Cd, key: String, trim := "br.gold", h := 1.42) -> String:
	var nm := "robe_%s_%s_%d" % [key, trim, roundi(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var ph := rng.randf() * TAU
	var n1 := 6.0 + rng.randi() % 3
	var lie := -1.0 if rng.randf() < 0.5 else 1.0      # which side lies over
	const WIDE := [[0.0, 0.056, 0.040], [0.030, 0.070, 0.048], [0.065, 0.104, 0.056], [0.110, 0.146, 0.064], [0.18, 0.166, 0.070], [0.35, 0.170, 0.080], [0.60, 0.186, 0.092], [1.0, 0.222, 0.110]]      # [how far down, half as wide, half as deep]
	var size := func(t: float) -> Vector2:
		for i in WIDE.size() - 1:
			if t <= float(WIDE[i + 1][0]):
				var f := smoothstep(float(WIDE[i][0]), float(WIDE[i + 1][0]), t) * 0.35 + 0.65 * (t - float(WIDE[i][0])) / (float(WIDE[i + 1][0]) - float(WIDE[i][0]))
				return Vector2(lerpf(WIDE[i][1], WIDE[i + 1][1], f), lerpf(WIDE[i][2], WIDE[i + 1][2], f))
		return Vector2(WIDE[-1][1], WIDE[-1][2])
	# u: 0..1 round it, from the front edge that lies under to the one that lies over
	var at := func(t: float, u: float, grow: float) -> Vector3:
		var gap := 0.08 + 0.34 * smoothstep(0.50, 1.0, t) * (0.8 + 0.4 * sin(ph))      # (so far apart the two edges are)
		var over := 0.34 * (1.0 - smoothstep(0.05, 0.62, t))      # (and so far the one goes past the other, on the breast)
		var a := PI * 0.5 + lie * (0.22 + lerpf(gap * 0.5 - over * 0.3, TAU - gap * 0.5 + over, u))
		var q: Vector2 = size.call(t)
		var deep := 0.045 + 0.300 * smoothstep(0.04, 0.70, t)
		var w := a + 0.16 * sin(t * 3.1 + ph)
		var s1 := sin(w * n1 + ph)
		var f := 1.0 + deep * (0.60 * (1.0 - 2.0 * pow(0.5 - 0.5 * s1, 0.62)) + 0.24 * sin(w * (n1 * 2.0 - 3.0) + ph * 2.0) + 0.16 * sin(w * 3.0 + ph * 0.7)) - deep * 0.18
		var g := grow + 0.010 * smoothstep(0.80, 1.0, u) * (1.0 - smoothstep(0.5, 0.9, t))
		return Vector3(cos(a) * (q.x * f + g) + 0.014 * t * sin(ph + t * 2.4), -h * t + (0.017 * sin(a * 2.0 + ph) + 0.008 * sin(a * 5.0)) * smoothstep(0.7, 1.0, t) + 0.018 * (1.0 - smoothstep(0.0, 0.05, t)) * absf(cos(a)),
			sin(a) * (q.y * (1.0 + (f - 1.0) * 2.1) + g))
	var T: Array = [0.0, 0.018, 0.038, 0.058, 0.080, 0.105, 0.135, 0.175, 0.225, 0.29, 0.36, 0.44, 0.52, 0.60, 0.68, 0.76, 0.84, 0.92, 1.0]
	var skin := func(who: String, u0: float, u1: float, n: int, grow: float, sg: float, t0: float, t1: float) -> void:
		var rows: Array = []
		for j in T.size():
			if float(T[j]) < t0 - 1e-4 or float(T[j]) > t1 + 1e-4:
				continue
			var row := PackedVector3Array()
			for i in n + 1:
				row.append(at.call(T[j], lerpf(u0, u1, float(i) / n), grow))
			rows.append(row)
		p.sheet(who, rows, false, sg)
	skin.call(key, 0.0, 1.0, 60, 0.0, lie, 0.0, 1.0)
	skin.call(trim, 0.0, 0.30, 18, -0.0035, -lie, 0.0, 1.0)      # (its lining, as much of it as one sees)
	skin.call(trim, 0.70, 1.0, 18, -0.0035, -lie, 0.0, 1.0)
	skin.call(key, 0.28, 0.72, 20, -0.0035, -lie, 0.30, 1.0)
	for e: float in [0.0, 1.0]:      # bound along both edges,
		var l := PackedVector3Array()
		for t: float in T:
			l.append(at.call(t, e, -0.0015))
		p.tube(trim, l, 0.0052, 6)
	var hem := PackedVector3Array()      # and round the foot
	for i in 61:
		hem.append(at.call(1.0, i / 60.0, -0.0015))
	p.tube(trim, hem, 0.0052, 6)
	var neck: Array = []      # the collar, folded down over itself
	for q: Array in [[0.004, 0.018], [0.013, 0.034], [0.022, 0.028], [0.030, 0.004], [0.031, -0.026]]:
		var row := PackedVector3Array()
		for i in 33:
			var a := PI * 0.5 + TAU * (0.085 + 0.83 * i / 32.0)
			row.append(Vector3(cos(a) * (0.056 + float(q[0])), float(q[1]) + 0.020 * absf(cos(a)) - 0.030 * smoothstep(0.72, 1.0, sin(a)), sin(a) * (0.040 + float(q[0]))))
		neck.append(row)
	p.sheet(trim, neck, false, -1.0, true)
	p.tube(trim, PackedVector3Array([Vector3(-0.020, 0.020, -0.046), Vector3(-0.012, 0.052, -0.030), Vector3(0.0, 0.060, -0.022), Vector3(0.012, 0.052, -0.030), Vector3(0.020, 0.020, -0.046)]), 0.0034, 6)
	var long := minf(0.62, h * 0.58)
	for s: float in [-1.0, 1.0]:
		var q0 := rng.randf() * TAU
		var way := PackedVector3Array()
		var m := 15
		for j in m:
			var t := j / float(m - 1)
			way.append(Vector3(s * lerpf(0.082, 0.186, smoothstep(0.0, 0.30, t)) + s * 0.007 * sin(t * 5.0 + q0), -h * 0.062 - long * t, 0.010 + 0.040 * t + 0.010 * sin(t * 6.0 + q0)))
		var rows: Array = []
		for j in m:
			var t := j / float(m - 1)
			var r := lerpf(0.020, 0.056, sqrt(smoothstep(0.0, 0.26, t))) - 0.006 * smoothstep(0.35, 0.62, t) + 0.011 * smoothstep(0.72, 1.0, t)
			var bent := exp(-pow((t - 0.50) / 0.10, 2.0))      # (the elbow is still in it)
			var row := PackedVector3Array()
			for i in 17:
				var a := TAU * i / 16.0
				var f := 1.0 + 0.17 * sin(a * 3.0 + q0 + t * 2.0) * smoothstep(0.05, 0.4, t) + 0.12 * sin(a * 5.0 + q0 * 2.0 - t * 2.0) * smoothstep(0.1, 0.5, t) - 0.20 * bent * maxf(0.0, sin(a + q0 * 0.2)) + 0.05 * sin(t * 40.0 + q0) * bent
				row.append(way[j] + Vector3(cos(a) * r * f, 0.012 * sin(a * 2.0 + q0) * t - cos(a) * s * 0.030 * (1.0 - smoothstep(0.0, 0.30, t)), sin(a) * r * 0.74 * f))
			rows.append(row)
		p.sheet(key, rows, true, 1.0)
		var inner: Array = []
		for j in [m - 1, m - 3]:
			var row := PackedVector3Array()
			for i in 17:
				var c: Vector3 = way[j]
				row.append(c + ((rows[j] as PackedVector3Array)[i] - c) * 0.93)
			inner.append(row)
		p.sheet(trim, inner, true, 1.0)
		p.tube(trim, rows[m - 1], 0.0050, 6)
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
const HOOK := Vector3(0, 2.281, 2.198)      # where a lantern hangs, under the prow's curl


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
	# stem and stern: a horn of gilt wood, cut like a twisted bundle of reeds, comes up along the keel, stands a way over the rail and rolls itself up; the one before is the bigger
	for q: Array in [[1.0, 2.55, 2.30, 0.070, 1.0], [-1.0, 1.80, 1.60, 0.050, 0.76]]:
		var d: float = q[0]
		var l := PackedVector2Array()      # (away from the middle, up)
		var rad := PackedFloat32Array()
		for j in 10:
			var u := lerpf(0.70, 0.985, j / 9.0)
			l.append(v2(u * L * 0.5, float(keel.call(u)) - 0.004))
			rad.append(lerpf(0.016, 0.052, j / 9.0) * float(q[4]))
		var y0: float = keel.call(1.0)
		var y1: float = top.call(d)
		for j in 9:
			var s := j / 8.0
			l.append(v2(L * 0.5 + 0.014 + 0.05 * s * s, lerpf(y0 + 0.03, y1 + 0.02, s)))
			rad.append(lerpf(0.056, 0.094, s) * float(q[4]))
		var h := PI * 0.5 - 0.115
		var n := 78
		for j in n:
			var s := (j + 0.5) / n
			h += float(q[1]) / n / (float(q[2]) * pow(float(q[3]) / float(q[2]), s))
			l.append(l[-1] + v2(cos(h), sin(h)) * float(q[1]) / n)
			rad.append((0.076 * pow(1.0 - s, 0.85) + 0.018) * float(q[4]))
		_reeds(p, "gilt.2", l, rad, d)
		var e: Vector2 = l[-1]
		p.ball("gilt.2", Vector3(0, e.y, d * e.x), 0.030 * float(q[4]), 12, 1.0)
		for j: int in [18, 20, 40, 42, 58, 59]:      # what binds them
			var o := (l[j + 1] - l[j - 1]).normalized()
			p.push(Transform3D(Basis(Vector3.RIGHT * d, Vector3(0, o.y, d * o.x), Vector3.RIGHT.cross(Vector3(0, o.y, d * o.x)) * d), Vector3(0, l[j].y, d * l[j].x)))
			p.lathe("bron.d", PackedVector2Array([v2(rad[j] * 0.94, -0.016), v2(rad[j] * 1.04, -0.012), v2(rad[j] * 1.09, 0.0), v2(rad[j] * 1.04, 0.012), v2(rad[j] * 0.94, 0.016)]), 26)
			p.pop()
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
	# the lantern's ring, where the stem in rolling up comes lowest
	var ring := PackedVector3Array()
	for j in 13:
		ring.append(HOOK + Vector3(0.026 * sin(TAU * j / 12.0), 0.022 + 0.026 * cos(TAU * j / 12.0), 0.0))
	p.tube("brass", ring, 0.0042, 6)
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


## a horn along a line that lies in the boat's own upright plane (out, up; d: which way out is), cut like seven reeds laid together and twisted
static func _reeds(p: Cd, key: String, l: PackedVector2Array, rad: PackedFloat32Array, d: float) -> void:
	var rows: Array = []
	var s := 0.0
	for j in l.size():
		var o := (l[mini(j + 1, l.size() - 1)] - l[maxi(j - 1, 0)]).normalized()
		if j > 0:
			s += (l[j] - l[j - 1]).length()
		var up := Vector3(0, o.x, -d * o.y)      # (square to the line, in the plane)
		var row := PackedVector3Array()
		for i in 43:
			var a := TAU * i / 42.0
			var r := rad[j] * (0.84 + 0.16 * pow(absf(cos(3.5 * (a + s * 1.15))), 0.75))
			row.append(Vector3(0, l[j].y, d * l[j].x) + (Vector3.RIGHT * cos(a) + up * sin(a)) * r)
		rows.append(row)
	p.sheet(key, rows, false, d)


static func _taper(n: int, a: float, b: float) -> Array:
	var out: Array = []
	for j in n:
		out.append(lerpf(a, b, float(j) / (n - 1)))
	return out


## the country about Erehwon cut out of slabs of stone, a slab to every contour, its foot at the origin (radius 1.88; north is -z): the scale model's own heights, lakes, rivers and
## towns (tools/make_realm.py). What lies outside the realm has been left rough
const REALM := ["rm.obs", "rm.blk", "rm.serp", "mala", "rm.jad", "rm.honey", "rm.sand", "rm.rosso", "rm.porph", "rm.white", "rm.rough", "rm.laz"]
static var country: Dictionary = {}
static func realm(k: Cd) -> String:
	if country.is_empty():
		country = JSON.parse_string(FileAccess.get_file_as_string("res://citadel/data/realm.json"))
	if k.has_part("realm"):
		return "realm"
	var p := k.piece("realm")
	for i in REALM.size():
		var b := p.buf(REALM[i])
		var from := b.v.size()
		Beast.lay(p, "realm.%d" % i, REALM[i])
		for q in range(from, b.v.size()):      # (every slab is a piece of stone of its own)
			var v: Vector3 = b.v[q]
			var n: Vector3 = b.n[q]
			if n.y > 0.5:
				b.u[q] = v2(v.x, v.z) + v2(0.37, 0.61) * roundf(v.y * 87.0)
			else:
				b.u[q] = v2(v.x * n.z - v.z * n.x, -v.y)
	for q: Dictionary in country["rivers"]:
		var line := PackedVector3Array()
		var wide: Array = []
		var m: int = (q["at"] as Array).size()
		for i in m:
			var at: Array = q["at"][i]
			line.append(Vector3(at[0], float(at[1]) + 0.0012, at[2]))
			wide.append(lerpf(0.0014, 0.0016 + 0.0016 * float(q["wide"]), clampf(i / minf(m, 40.0), 0.0, 1.0)))
		p.tube("silv", line, wide, 6)
	for q: Dictionary in country["pins"]:      # the towns: gilt for a city, white for an arcology, black for a fort, and the Orders in their colours
		var at := Vector3(q["at"][0], q["at"][1], q["at"][2])
		var kind: String = q["kind"]
		var hue: String = {"Red Monastery": "gz.cr", "The Beacon": "gilt", "Mist-Gārdan": "gz.dg", "The House of the Tempest": "gz.vi"}.get(q["name"], {"city": "gilt", "arcology": "ivo", "fort": "obs", "monastery": "gz.cr"}.get(kind, "brass"))
		var big: float = {"city": 1.5, "arcology": 1.25, "monastery": 1.0}.get(kind, 0.85)
		if kind == "arcology":
			p.lathe_at(hue, v2(at.x, at.z), PackedVector2Array([v2(0.0, at.y + 0.075), v2(0.005, at.y + 0.055), v2(0.008, at.y), v2(0.0, at.y)]), 10)
		else:
			p.tube("brass", PackedVector3Array([at, at + Vector3(0, 0.030 * big, 0)]), 0.0016, 5)
			p.ball(hue, at + Vector3(0, 0.030 * big + 0.006 * big, 0), 0.0085 * big, 12, 1.0)
	return "realm"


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


## one book as a box whose faces the shader draws (shaders/cd_tomes.gdshader): c the middle of its foot's front edge, w along the shelf, h high, d deep, turned by yaw about its own
## middle. kind: 0 lying with the leaves outward, 1 lying with the back outward, 2 in silk between two boards, 3 standing. top: is its upper face to be seen
static func _tome(p: Cd, key: String, c: Vector3, w: float, h: float, d: float, yaw: float, kind: int, nr: int, top := true) -> void:
	var u := clampi(roundi(w / 0.02), 1, 15) * 128 + nr % 128
	var hh := clampi(roundi(h / (0.025 if kind == 3 else 0.01)), 1, 15)
	var B := Basis(Vector3.UP, yaw)
	var m := c + Vector3(0, 0, -d * 0.5)
	var at := func(x: float, y: float, z: float) -> Vector3: return m + B * Vector3(x * w * 0.5, y * h, z * d * 0.5)
	for f in 4:
		if f == 1 and not top:
			continue
		var uv := Rect2(u + 0.001, (kind * 4 + mini(f, 2)) * 16 + hh + 0.001, 0.998, 0.998)
		match f:
			0: p.piece_of(key, at.call(-1.0, 0.0, 1.0), at.call(1.0, 0.0, 1.0), at.call(1.0, 1.0, 1.0), at.call(-1.0, 1.0, 1.0), uv)
			1: p.piece_of(key, at.call(-1.0, 1.0, 1.0), at.call(1.0, 1.0, 1.0), at.call(1.0, 1.0, -1.0), at.call(-1.0, 1.0, -1.0), uv)
			2: p.piece_of(key, at.call(1.0, 0.0, 1.0), at.call(1.0, 0.0, -1.0), at.call(1.0, 1.0, -1.0), at.call(1.0, 1.0, 1.0), uv)
			3: p.piece_of(key, at.call(-1.0, 0.0, -1.0), at.call(-1.0, 0.0, 1.0), at.call(-1.0, 1.0, 1.0), at.call(-1.0, 1.0, -1.0), uv)


## a shelf of them from x0 to x1: piles of lying ones, the monasteries' in their silks two and three together, a few standing, and here and there room for one that is being read
static func _tomes(p: Cd, key: String, x0: float, x1: float, y: float, d: float, room: float, rng: RandomNumberGenerator, silk := 0.36) -> void:
	var x := x0 + rng.randf_range(0.0, 0.03)
	while x < x1 - 0.11:
		var r := rng.randf()
		if r < 0.07:
			x += rng.randf_range(0.05, 0.16)
		elif r < 0.07 + silk:
			var w := rng.randf_range(0.115, 0.165)
			for col in rng.randi_range(1, 3):
				if x + w > x1:
					break
				var up := 0.0
				var goal := room * rng.randf_range(0.45, 0.97)
				while true:
					var h := rng.randf_range(0.066, 0.112)
					var last := up + h + 0.07 > goal
					_tome(p, key, Vector3(x + w * 0.5 + rng.randf_range(-0.004, 0.004), y + up, d * rng.randf_range(0.80, 0.93)), w - 0.006, h - 0.003, d * 0.72, rng.randf_range(-0.03, 0.03), 2, rng.randi() % 128, last)
					up += h
					if last:
						break
				x += w
			x += rng.randf_range(0.006, 0.03)
		elif r < 0.90:
			var w := rng.randf_range(0.155, 0.255)
			if x + w > x1:
				w = x1 - x
			var up := 0.0
			var goal := room * rng.randf_range(0.30, 0.94)
			var back := rng.randf() < 0.24
			while w > 0.10:
				var h := rng.randf_range(0.026, 0.082)
				var last := up + h + 0.03 > goal
				var wi := w * rng.randf_range(0.80, 1.0)
				_tome(p, key, Vector3(x + w * 0.5 + rng.randf_range(-0.012, 0.012), y + up, d * rng.randf_range(0.74, 0.90)), wi, h - 0.002, d * rng.randf_range(0.58, 0.68), rng.randf_range(-0.09, 0.09), 1 if back != (rng.randf() < 0.12) else 0, rng.randi() % 128, true)
				up += h
				if last:
					break
			x += w + rng.randf_range(0.004, 0.035)
		else:
			var hh := room * rng.randf_range(0.70, 0.95)
			for q in rng.randi_range(2, 6):
				var t := rng.randf_range(0.032, 0.066)
				if x + t > x1:
					break
				_tome(p, key, Vector3(x + t * 0.5, y, d * rng.randf_range(0.82, 0.88)), t - 0.003, hh * rng.randf_range(0.90, 1.0), d * 0.62, 0.0, 3, rng.randi() % 128, true)
				x += t
			x += 0.02


## one bay of the library's walls: w wide, h high, n shelves; "tome": the stuff of its books when they lie (and "silk", how many of them are the monasteries')
static func bookcase(k: Cd, w: float, h: float, n: int, seed_: int, o := {}) -> String:
	var wood: String = o.get("wood", "oak")
	var d: float = o.get("d", 0.38)
	var tome: String = o.get("tome", "")
	var nm := "bookbay_%d_%d_%d_%d_%s%s" % [roundi(w * 100), roundi(h * 100), n, seed_, wood, tome]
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
	p.quad("lq.bk" if tome == "" else "wal", Vector3(-w * 0.5, 0.1, 0.012), Vector3(w * 0.5, 0.1, 0.012), Vector3(w * 0.5, h, 0.012), Vector3(-w * 0.5, h, 0.012), Vector3(0, 0, 1))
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
						if tome == "":
							p.lathe_z("mu.cm", Vector3(x, y + 0.045 + 0.085 * q, d * 0.12), 0.041, d * 0.74, 10)
							p.lathe_z("maho", Vector3(x, y + 0.045 + 0.085 * q, d * 0.05), 0.015, d * 0.90, 7)
							continue
						var ro := rng.randf_range(0.024, 0.040)      # (a roll: the paper brown at its ends, a stick of dark wood through it; one in three has a coat of silk)
						var c := Vector3(x + rng.randf_range(-0.006, 0.006), y + ro + 0.083 * q, d * rng.randf_range(0.06, 0.16))
						p.lathe_z(["pp.#7d6746", "pp.#8f7852", "pp.#6b573a", "le.#4a2a1c", "le.#5a3f28", "wo.#5d4c34"][rng.randi() % 6], c, ro, d * 0.74, 10)
						p.lathe_z(["maho", "wal", "wal", "horn"][rng.randi() % 4], c - Vector3(0, 0, 0.02), 0.011, d * 0.86, 7)
				x += 0.09
		elif tome != "":
			_tomes(p, tome, -w * 0.5 + 0.040, w * 0.5 - 0.040, y, d, step - 0.03, rng, o.get("silk", 0.36))
		else:
			_books(p, -w * 0.5 + 0.045, w * 0.5 - 0.045, y, d, step - 0.03, rng, o.get("keys", SPINES))
	return nm


## a wheel of books: an eight-sided press r to its faces' middle, h high, that turns on a pivot when it is pushed. hue: its lacquer
static func book_wheel(k: Cd, r: float, h: float, hue: String, seed_ := 1) -> String:
	var nm := "bookwheel_%s_%d_%d" % [hue, roundi(r * 100), seed_]
	if k.has_part(nm):
		return nm
	var w := 2.0 * r * tan(PI / 8.0) - 0.14
	var wheel := k.wheel_part("gilt", 8)
	var made: Array = []
	for j in 8:
		made.append(bookcase(k, w, h - 1.55, roundi((h - 1.55) / 0.41), seed_ * 10 + j, {"wood": "lq." + hue, "tome": "tome", "silk": 0.46, "d": 0.36, "scrolls": true}))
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


## something with strings, to hang on a wall by its head: the loop of its cord is at the origin, its back to the wall (z 0), its strings to the room.
## kind 0 the short lute with its head bent back, 1 the long-necked one, 2 the fiddle that stands on a spike, its bow beside it
static func lute(k: Cd, kind: int, dark := "wal", light := "wal.p") -> String:
	var nm := "lute_%d_%s_%s" % [kind, dark, light]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 46.0)
	var L: float = [0.47, 0.35, 0.19][kind]            # the body: long, half its width, deep
	var W: float = [0.178, 0.098, 0.095][kind]
	var D: float = [0.160, 0.092, 0.190][kind]
	var N: float = [0.21, 0.70, 0.43][kind]            # the neck
	var hang: float = [0.050, 0.150, 0.170][kind]      # what is over the neck
	var F: float = D + 0.012                           # how far the strings' side stands from the wall
	var top := -hang
	var foot := top - N - L
	const PEAR := [0.13, 0.42, 0.66, 0.84, 0.95, 1.0, 0.99, 0.93, 0.82, 0.67, 0.49, 0.31, 0.17]
	if kind < 2:
		var out := PackedVector2Array()
		for i in PEAR.size():
			out.append(Vector2(-W * float(PEAR[i]), foot + L * i / 12.0))
		for i in range(PEAR.size() - 1, -1, -1):
			out.append(Vector2(W * float(PEAR[i]), foot + L * i / 12.0))
		var ribs := 11 if kind == 0 else 7
		for m in ribs:      # the bowl, of ribs as thin as a coin, dark and light
			var rows: Array = []
			for i in PEAR.size():
				var w := W * float(PEAR[i])
				var row := PackedVector3Array()
				for q in 4:
					var a := PI * (m + q / 3.0) / ribs
					row.append(Vector3(cos(a) * w, foot + L * i / 12.0, F - sin(a) * D * pow(float(PEAR[i]), 0.85)))
				rows.append(row)
			p.sheet(dark if m % 2 == 0 else light, rows, false, 1.0, true)
		p.plate("lutew", out, F)
		var rim := PackedVector3Array()
		for q in out:
			rim.append(Vector3(q.x, q.y, F))
		rim.append(rim[0])
		p.tube("horn", rim, 0.0022, 5)
		var roses: Array = [[0.0, 0.60, 0.034], [-0.082, 0.47, 0.017], [0.082, 0.47, 0.017]] if kind == 0 else [[-0.030, 0.62, 0.009], [0.030, 0.62, 0.009], [0.0, 0.70, 0.009]]
		for q: Array in roses:      # and in its face a rose, cut out of the wood itself
			var c := Vector2(q[0], foot + L * float(q[1]))
			p.plate("blk", Cd.ring(22, q[2], c), F + 0.0006)
			var ring := PackedVector3Array()
			for i in 23:
				ring.append(Vector3(c.x + cos(TAU * i / 22.0) * float(q[2]), c.y + sin(TAU * i / 22.0) * float(q[2]), F + 0.0012))
			p.tube("horn", ring, 0.0016 if kind == 0 else 0.0010, 5)
			if float(q[2]) > 0.012:
				for i in 6:
					for s: float in [-1.0, 1.0]:
						var a := TAU * i / 6.0
						var b := a + s * TAU / 3.0
						p.tube("lutew", PackedVector3Array([Vector3(c.x + cos(a) * float(q[2]), c.y + sin(a) * float(q[2]), F + 0.0010), Vector3(c.x + cos(b) * float(q[2]), c.y + sin(b) * float(q[2]), F + 0.0010)]), 0.0011, 4)
	else:
		var c := Vector3(0, foot + L * 0.5, F - W)
		p.ball(dark, c, W, 22, 0.98)
		for m in 9:      # inlaid with ribs of bone
			var arc := PackedVector3Array()
			var a := PI * (m + 0.5) / 9.0
			for i in 13:
				var e := PI * i / 12.0
				arc.append(c + Vector3(cos(a) * sin(e), cos(e) * 0.98, -sin(a) * sin(e)) * (W + 0.0008))
			p.tube("horn", arc, 0.0011, 4)
		p.lathe_z("hide", c + Vector3(0, 0, W * 0.62), 0.076, W * 0.40, 26)
		p.tube("steel", PackedVector3Array([Vector3(0, foot + 0.004, c.z), Vector3(0, foot - 0.125, c.z)]), [0.0055, 0.0030], 8, true)
	# the neck, and what is tied round it
	var back := F - 0.024
	if kind == 2:
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, top - N, F - W)))
		p.lathe(dark, PackedVector2Array([Vector2(0.013, -0.01), Vector2(0.015, 0.02), Vector2(0.012, 0.04), Vector2(0.0135, N * 0.5), Vector2(0.0145, N - 0.03), Vector2(0.019, N - 0.01), Vector2(0.020, N + 0.09), Vector2(0.012, N + 0.10), Vector2(0.016, N + 0.12), Vector2(0.007, N + 0.145), Vector2(0.0, N + 0.150)]), 14)
		for y: float in [0.012, 0.030, N - 0.02, N + 0.004, N + 0.088, N + 0.104]:
			p.lathe("horn", PackedVector2Array([Vector2(0.0135, y - 0.002), Vector2(0.0205 if y > N - 0.03 else 0.0165, y), Vector2(0.0135, y + 0.002)]), 14)
		for i in 4:
			var s := 1.0 if i % 2 == 0 else -1.0
			p.tube(light, PackedVector3Array([Vector3(-s * 0.016, N + 0.016 + 0.020 * i, 0), Vector3(s * 0.052, N + 0.016 + 0.020 * i, 0)]), 0.0036, 7, true)
			p.ball(light, Vector3(s * 0.058, N + 0.016 + 0.020 * i, 0), 0.0085, 9)
		p.pop()
	else:
		var wide := 0.0165 if kind == 0 else 0.0125
		p.bx(dark, -wide, top - N - 0.02, back, wide, top, F + 0.003, 0.005)
		p.bx("blk", -wide + 0.001, top - N - 0.03, F + 0.003, wide - 0.001, top, F + 0.0052, 0.0)
		for i in ([6, 15][kind] as int):
			var y := top - (N + (0.0 if kind == 0 else 0.05)) * (1.0 - pow(2.0, -(i + 1) / 12.0)) * (1.75 if kind == 0 else 1.55)
			if y < top - N - 0.01:
				break
			p.tube("horn", PackedVector3Array([Vector3(-wide - 0.001, y, back + 0.004), Vector3(-wide - 0.0008, y, F + 0.0058), Vector3(wide + 0.0008, y, F + 0.0058), Vector3(wide + 0.001, y, back + 0.004)]), 0.0009, 4)
		if kind == 0:      # its head is bent back, nearly to the wall
			var end := Vector3(0, top + 0.040, F - 0.150)
			var from := Vector3(0, top - 0.004, F - 0.008)
			p.tube(dark, PackedVector3Array([from, from.lerp(end, 0.5), end]), [0.0175, 0.0150, 0.0105], 6, true)
			for i in 6:
				var c := from.lerp(end, 0.16 + 0.14 * i)
				var s := 1.0 if i % 2 == 0 else -1.0
				p.tube("blk", PackedVector3Array([c - Vector3(s * 0.018, 0, 0), c + Vector3(s * 0.036, 0, 0)]), 0.0032, 6, true)
				p.ball("blk", c + Vector3(s * 0.041, 0, 0), 0.0072, 8, 1.3)
		else:
			p.bx(dark, -0.015, top, back + 0.002, 0.015, top + 0.125, F + 0.001, 0.005)
			p.bx("horn", -0.0155, top + 0.114, back + 0.001, 0.0155, top + 0.120, F + 0.002, 0.001)
			for i in 3:
				p.tube("blk", PackedVector3Array([Vector3(0, top + 0.030 + 0.032 * i, F), Vector3(0, top + 0.030 + 0.032 * i, F + 0.030)] if i != 1 else [Vector3(0.01, top + 0.062, F - 0.012), Vector3(0.042, top + 0.062, F - 0.012)]), 0.0032, 6, true)
				p.ball("blk", Vector3(0, top + 0.030 + 0.032 * i, F + 0.034) if i != 1 else Vector3(0.047, top + 0.062, F - 0.012), 0.0085, 8, 0.8)
	# the bridge and the strings
	var low := foot + L * (0.17 if kind < 2 else 0.42)
	var half: float = [0.034, 0.010, 0.010][kind]
	p.bx(dark, -half - 0.010, low - 0.005, F - 0.001, half + 0.010, low + 0.004, F + (0.009 if kind < 2 else 0.013), 0.002)
	var n: int = [9, 3, 4][kind]
	for i in n:
		var u := (i / (n - 1.0) - 0.5) * 2.0
		var z1 := F + 0.0065 if kind < 2 else F - W + 0.022
		p.tube("horn" if i % 3 else "brass", PackedVector3Array([Vector3(u * half, low if kind < 2 else foot + 0.004, F + 0.0095 if kind < 2 else F - W * 0.3), Vector3(u * half, low, F + (0.0095 if kind < 2 else 0.0135)), Vector3(u * [0.0125, 0.0070, 0.0100][kind], top - 0.002, z1)]), 0.0008, 4)
	# its cord, and its loop on the nail
	var tie := top + ([-0.012, 0.004, 0.090][kind] as float)
	var out_ := F - (0.010 if kind < 2 else W)
	for s: float in [-1.0, 1.0]:
		p.tube("wo.#7d1f2c", PackedVector3Array([Vector3(s * [0.018, 0.016, 0.018][kind], tie, out_), Vector3(s * 0.012, tie * 0.45, lerpf(out_, 0.02, 0.6)), Vector3(0.0, 0.004, 0.022)]), 0.0022, 5)
	for i in 9:      # and a tassel to it, down one side
		var a := TAU * i / 9.0
		p.tube("wo.#7d1f2c", PackedVector3Array([Vector3(0.022, tie - 0.03, out_ + 0.004), Vector3(0.022 + cos(a) * 0.006, tie - 0.055, out_ + 0.004 + sin(a) * 0.006), Vector3(0.022 + cos(a) * 0.009, tie - 0.115, out_ + 0.004 + sin(a) * 0.008)]), 0.0013, 3)
	if kind == 2:      # the bow, on the same nail
		p.tube(light, PackedVector3Array([Vector3(0.105, -0.02, 0.03), Vector3(0.120, -0.20, 0.034), Vector3(0.122, -0.46, 0.034), Vector3(0.108, -0.66, 0.03)]), [0.0045, 0.0050, 0.0050, 0.0035], 7, true)
		p.quad("horn", Vector3(0.098, -0.655, 0.026), Vector3(0.098, -0.655, 0.036), Vector3(0.096, -0.040, 0.036), Vector3(0.096, -0.040, 0.026), Vector3(-1, 0, 0))
		p.quad("horn", Vector3(0.099, -0.655, 0.036), Vector3(0.099, -0.655, 0.026), Vector3(0.097, -0.040, 0.026), Vector3(0.097, -0.040, 0.036), Vector3(1, 0, 0))
		p.tube("wo.#7d1f2c", PackedVector3Array([Vector3(0.104, -0.03, 0.03), Vector3(0.05, 0.0, 0.022), Vector3(0.0, 0.003, 0.02)]), 0.0018, 4)
	return nm


## the harp that is played kneeling: its sounding-box goes up and leans over, skin on it; the bar the strings are tied to lies below, and what is left of every string hangs down from it.
## It stands on a foot of its own at the origin, its bar toward +x
static func chang(k: Cd, dark := "wal", skin_ := "le.#6b2f22", thread := "wo.#7d1f2c") -> String:
	var nm := "chang_" + dark
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 46.0)
	p.bx(dark, -0.10, 0.0, -0.13, 0.52, 0.035, 0.13, 0.008)
	for x: float in [-0.02, 0.44]:
		p.bx(dark, x - 0.022, 0.03, -0.03, x + 0.022, 0.19, 0.03, 0.006)
	p.tube(dark, PackedVector3Array([Vector3(-0.09, 0.20, 0), Vector3(0.30, 0.205, 0), Vector3(0.60, 0.215, 0)]), [0.017, 0.015, 0.011], 9, true)
	var spine := func(t: float) -> Vector3: return Vector3(-0.030 - 0.075 * sin(PI * minf(1.0, t * 1.15)) + 0.40 * pow(t, 3.2), 0.20 + 1.02 * t - 0.10 * pow(t, 4.0), 0.0)
	var rows: Array = []
	for i in 19:
		var t := i / 18.0
		var c: Vector3 = spine.call(t)
		var d := ((spine.call(minf(1.0, t + 0.02)) as Vector3) - (spine.call(maxf(0.0, t - 0.02)) as Vector3)).normalized()
		var o := Vector3(d.y, -d.x, 0.0)      # (to where the strings are)
		var w := 0.024 + 0.052 * smoothstep(0.0, 0.75, t) * (1.0 - 0.45 * smoothstep(0.86, 1.0, t))
		var row := PackedVector3Array()
		for q in 13:
			var a := TAU * q / 12.0
			row.append(c + o * (minf(cos(a), 0.45) * w) + Vector3(0, 0, sin(a) * w * 0.80))
		rows.append(row)
	p.sheet(skin_, rows, true, -1.0, true)
	for i: int in [0, 6, 12, 18]:
		p.tube("horn", rows[i], 0.0030, 5)
	var tip: Vector3 = spine.call(1.0)
	p.ball("gilt", tip + Vector3(0.012, 0.004, 0), 0.026, 12, 0.9)
	for i in 21:
		var u := i / 20.0
		var a: Vector3 = spine.call(lerpf(0.13, 0.965, u))
		var b := Vector3(lerpf(0.02, 0.575, pow(u, 0.92)), 0.2125, 0.0)
		var w := 0.024 + 0.052 * smoothstep(0.0, 0.75, lerpf(0.13, 0.965, u))
		p.tube("brass" if i % 7 == 0 else "horn", PackedVector3Array([a + Vector3(w * 0.42, -w * 0.16, 0), b]), 0.0009, 4)
		p.ball(dark, b + Vector3(0, 0.006, 0.012), 0.0048, 6)
		p.tube(thread, PackedVector3Array([b, b + Vector3(0.002, -0.05, 0.016), b + Vector3(0.003 * sin(i * 3.0), -0.115 - 0.02 * sin(i * 1.7), 0.018)]), [0.0016, 0.0022, 0.0034], 4)
	return nm


## a knitted sock hung up to dry by its cuff: the cuff's edge at the origin, its back to z 0, the foot out to +x. l from the edge to the heel
static func sock(k: Cd, key := "kn.#6a675f", l := 0.30) -> String:
	var nm := "sock_%s_%d" % [key.replace(".", "_").replace("#", ""), int(l * 1000)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var rows: Array = []
	var way := [[0.0, 0.0], [0.01, -0.24], [0.012, -0.50], [0.0, -0.76], [0.02, -0.95], [0.13, -1.08], [0.32, -1.12], [0.52, -1.10], [0.70, -1.06], [0.82, -1.03], [0.86, -1.02]]
	var wide := [0.215, 0.205, 0.215, 0.205, 0.205, 0.195, 0.170, 0.165, 0.150, 0.100, 0.02]
	for i in 41:
		var t := i / 40.0 * (way.size() - 1)
		var j := mini(int(t), way.size() - 2)
		var c := Vector2(way[j][0], way[j][1]).lerp(Vector2(way[j + 1][0], way[j + 1][1]), t - j) * l
		var a := Vector2(way[maxi(j - 1, 0)][0], way[maxi(j - 1, 0)][1])
		var b := Vector2(way[mini(j + 2, way.size() - 1)][0], way[mini(j + 2, way.size() - 1)][1])
		var d := (b - a).normalized()
		var n := Vector2(-d.y, d.x)
		var w := lerpf(wide[j], wide[j + 1], t - j) * l
		var rib := 0.0016 if i < 9 else 0.0
		var row := PackedVector3Array()
		for q in 25:
			var e := TAU * q / 24.0
			var o := c + n * cos(e) * w
			row.append(Vector3(o.x, o.y, 0.014 + sin(e) * (0.011 + 0.004 * sin(t * 2.1)) * (w / (0.2 * l)) + rib * cos(e * 12.0)))
		rows.append(row)
	p.sheet(key, rows, true, -1.0, true)
	return nm


## a straw hat, its brim's edge at y 0, its crown up; nobody in it
static func hat(k: Cd, band := "wo.#33415e") -> String:
	var nm := "hat_" + band
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	for s: float in [1.0, -1.0]:
		var rows: Array = []
		for q: Array in [[0.192, 0.000], [0.150, 0.006], [0.112, 0.009], [0.094, 0.016], [0.090, 0.050], [0.084, 0.088], [0.066, 0.108], [0.030, 0.115], [0.0, 0.112]]:
			var row := PackedVector3Array()
			for i in 29:
				var a := TAU * i / 28.0
				var r: float = q[0]
				row.append(Vector3(cos(a) * r * 1.06, float(q[1]) + (0.012 * sin(a * 2.0 + 0.6) + 0.006 * sin(a * 3.0)) * smoothstep(0.10, 0.19, r) - (0.0 if s > 0.0 else 0.003), sin(a) * r * 0.96))
			rows.append(row)
		p.sheet("plait", rows, true, -s)
	p.lathe(band, PackedVector2Array([Vector2(0.0975, 0.017), Vector2(0.0945, 0.040)]), 28)
	return nm


## a pair of shears l long, lying flat: one strip of iron, bent round into a spring, its two ends ground to blades
static func shears(k: Cd, l := 0.17, key := "steel") -> String:
	var nm := "shears_%d_%s" % [int(l * 1000), key]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 24.0)
	for s: float in [-1.0, 1.0]:
		var bow := PackedVector3Array()
		for j in 8:
			var a := PI * 0.5 + PI * 0.5 * j / 7.0
			bow.append(Vector3(-l * 0.42 + l * 0.085 * cos(a), 0.004, s * l * 0.085 * sin(a)))
		bow.append(Vector3(-l * 0.30, 0.004, s * l * 0.062))
		bow.append(Vector3(l * 0.02, 0.004, s * l * 0.045))
		p.tube(key, bow, l * 0.016, 6)
		var y := 0.0045 + 0.0016 * s
		var edge := PackedVector2Array([Vector2(l * 0.02, s * l * 0.060), Vector2(l * 0.10, s * l * 0.074), Vector2(l * 0.50, -s * l * 0.004), Vector2(l * 0.06, -s * l * 0.012), Vector2(l * 0.02, s * l * 0.020)])
		p.flat(key, edge, y, true)
		p.flat(key, edge, y - 0.0014, false)
	return nm


## a pair of scissors l long, a little open, lying flat; tied to the one eye, if one likes, a thread
static func scissors(k: Cd, l := 0.17, key := "steel", thread := "") -> String:
	var nm := "scissors_%d_%s%s" % [int(l * 1000), key, thread]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 24.0)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, s * 0.17), Vector3(0, 0.0035 + 0.0012 * s, 0)))
		p.flat(key, PackedVector2Array([Vector2(-l * 0.06, -l * 0.030), Vector2(l * 0.10, -l * 0.036), Vector2(l * 0.52, -s * l * 0.006), Vector2(l * 0.10, l * 0.036), Vector2(-l * 0.06, l * 0.030)]), 0.0010, true)
		p.flat(key, PackedVector2Array([Vector2(-l * 0.06, -l * 0.030), Vector2(l * 0.10, -l * 0.036), Vector2(l * 0.52, -s * l * 0.006), Vector2(l * 0.10, l * 0.036), Vector2(-l * 0.06, l * 0.030)]), -0.0010, false)
		p.tube(key, PackedVector3Array([Vector3(-l * 0.04, 0, 0), Vector3(-l * 0.22, 0, s * l * 0.012)]), l * 0.022, 6)
		var eye := PackedVector3Array()
		for j in 13:
			var a := TAU * j / 12.0
			eye.append(Vector3(-l * 0.33 + l * 0.115 * cos(a), 0, s * l * 0.030 + l * 0.080 * sin(a)))
		p.tube(key, eye, l * 0.017, 6)
		p.pop()
	p.ball("brass", Vector3(0, 0.005, 0), l * 0.022, 8, 0.6)
	if thread != "":
		p.tube(thread, PackedVector3Array([Vector3(-l * 0.44, 0.006, -l * 0.02), Vector3(-l * 0.52, 0.002, -l * 0.05), Vector3(-l * 0.60, 0.001, l * 0.06), Vector3(-l * 0.72, 0.001, l * 0.02), Vector3(-l * 0.80, 0.001, l * 0.10)]), 0.0013, 5)
	return nm
