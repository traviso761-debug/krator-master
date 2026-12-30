extends RefCounted
## THE YARD'S EAST AND WEST (2026-12-25, PLAN.md 2a). East, under low vaults of brick with an eye in each, THE STORE: what last year's feasts needed, and those before
## them; nobody can bring themselves to burn any of it, so everything got a sheet and a place, and stands there in the dark like people waiting to be let in. What is under
## the sheets is not said: some forty shapes one may guess at. One light: a hole in every vault, and under it a slant of dust.
## West four open workshops, each with one thing it makes too many of: eyes of glass, keys, ribs of cane, wheels.
## Axes: the yard's (cd_z_yard.gd). Also here: what is carried through the yard (sacks, baskets, buckets, carts).
const Cd := preload("res://citadel/cd_kit.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Roofs := preload("res://citadel/cd_roofs.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Shell := preload("res://citadel/cd_shell.gd")

const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const WARM := Color(1.0, 0.78, 0.50)
const X0 := 14.5                         # the front piers, the middle row, the back wall
const X1 := 22.4
const X2 := 30.3
const BACK := 29.2                       # where the back wall cuts them off: the towers of the citadel's own wall stand behind it
const Z0 := -12.0
const BAY := 5.8
const R := 5.2                           # the vaults are pieces of one ball
const CY := 2.66
const SHOPS := {"lean": 0.03, "foot": [["poly", 1.0, 0.10]], "body": "pt.#c07a2a", "frieze": {"key": "pt.nv", "h": 0.5, "line": "pt.cm", "end": "wal"}, "cap": "cu.bk", "crest": ""}

static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func mid(j: int) -> float:
	return Z0 + BAY * (j + 0.5)


static func build(z: Node3D) -> void:
	_vaults(z, z.k)
	_kept(z, z.k)
	_shops(z, z.k)


# ------------------------------------------------------------------ what is carried
const SACKED := [[0.03, 0.014], [0.52, 0.0], [0.82, 0.022], [0.96, 0.09], [1.04, 0.21], [1.06, 0.34], [1.02, 0.49], [0.95, 0.62], [0.84, 0.74], [0.67, 0.84], [0.47, 0.915], [0.29, 0.965], [0.20, 1.0], [0.25, 1.035], [0.35, 1.08], [0.43, 1.12]]
const GAPING := [[0.03, 0.014], [0.55, 0.0], [0.86, 0.022], [0.99, 0.10], [1.06, 0.26], [1.06, 0.46], [1.02, 0.64], [1.0, 0.80], [1.04, 0.90], [1.13, 0.955], [1.19, 0.93], [1.17, 0.875], [1.10, 0.885], [1.05, 0.93], [0.985, 0.945], [0.95, 0.86]]
## a sack as it is sewn and filled: it sags, the weight in it shows as lumps, folds run down from where it is tied, a seam up one side, and a mark on its belly that says what is in it.
## lies: how high its middle is over what it lies on (0: it stands)
static func _sewn(p: Cd, key: String, h: float, r: float, tied: bool, wide: float, lies: float, pips: int) -> void:
	var prof: Array = SACKED if tied else GAPING
	var skin := func(t: float, w: float, a: float, out: float) -> Vector3:
		var g := smoothstep(0.44, 0.96, t) if tied else 0.0
		var x := w * r * (1.0 + smoothstep(0.02, 0.18, t) * (0.045 * sin(a * 2.0 + h * 9.0 + t * 2.0) + 0.032 * sin(a * 3.0 - t * 6.0 + r * 40.0) + 0.014 * sin(a * 5.0 + t * 9.0))
			+ g * (0.105 * sin(a * 9.0 + 1.5 * sin(a * 2.0 + h * 5.0)) + 0.045 * sin(a * 14.0 + t * 2.0))) + out
		var q := Vector3(cos(a) * x * wide, t * h, sin(a) * x)
		if lies > 0.0:
			var m := clampf(0.5 + 0.5 * (lies - q.z) / 0.06, 0.0, 1.0)
			q.z = lerpf(lies, q.z, m) - 0.06 * m * (1.0 - m)
		return q
	var rows: Array = []
	for q: Array in prof:
		var row := PackedVector3Array()
		for i in 33:
			row.append(skin.call(q[1], q[0], TAU * (i % 32) / 32.0, 0.0))
		rows.append(row)
	# its bottom is a piece of cloth sewn in, with the threads running straight across; round its sides they run up and down, and are drawn together with the neck
	var b := p.buf(key)
	var n0 := b.v.size()
	p.sheet(key, rows.slice(0, 3), true, -1.0)
	for i in b.v.size() - n0:
		var e: Vector3 = (rows[int(i / 33.0)] as PackedVector3Array)[i % 33]
		b.u[n0 + i] = Vector2(e.x, e.z)
	n0 = b.v.size()
	p.sheet(key, rows.slice(2), true, -1.0)
	for i in b.v.size() - n0:
		b.u[n0 + i].x = TAU * r * (i % 33) / 32.0
	var seam := PackedVector3Array()
	for q: Array in prof.slice(1, 12 if tied else 9):
		seam.append(skin.call(q[1], q[0], 2.62, 0.002))
	p.tube("wick", seam, 0.0042, 5)
	var face := -1.35 if lies > 0.0 else 1.35
	for i in pips:
		var c := v2(0.0, 0.0) if i == 0 else Vector2.from_angle(TAU * i / maxi(1, pips - 1)) * 0.052
		var dot := PackedVector3Array()
		var mid: Vector3 = skin.call(0.42 + c.y / h, 1.04, face + c.x / (r * wide), 0.0)
		for e in 9:
			var o := c + Vector2.from_angle(TAU * e / 9.0) * 0.0145
			dot.append(skin.call(0.42 + o.y / h, 1.04, face + o.x / (r * wide), 0.0035))
		p.face("bu.#46201c", dot, Vector3(mid.x, 0, mid.z).normalized())


## 0 full and tied, 1 lying on its side, 2 open and full of grain, 3 one on top of two
static func sack(k: Cd, j: int) -> String:
	var nm := "sack_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	match j:
		0:
			_sewn(p, "bu.#918874", 0.74, 0.27, true, 1.0, 0.0, 4)
			p.lathe("rope", PackedVector2Array([v2(0.045, 0.722), v2(0.066, 0.732), v2(0.066, 0.748), v2(0.045, 0.758)]), 12)
		1:
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5) , Vector3(0, 0.20, -0.36)))
			_sewn(p, "bu.#867c66", 0.80, 0.25, true, 1.14, 0.20, 5)
			p.lathe("rope", PackedVector2Array([v2(0.045, 0.782), v2(0.064, 0.792), v2(0.064, 0.808), v2(0.045, 0.818)]), 12)
			p.pop()
		2:
			_sewn(p, "bu.#918874", 0.62, 0.28, false, 1.0, 0.0, 4)
			p.lathe("sd.#a98c55", PackedVector2Array([v2(0.275, 0.55), v2(0.16, 0.63), v2(0.0, 0.67)]), 14)
		_:
			for q: Array in [[0.0, 0.17, 0.0, 0.0, 0.17, 5], [0.05, 0.47, 0.03, 0.5, 0.135, 3], [0.56, 0.17, 0.05, -0.2, 0.17, 4]]:
				p.push(Transform3D(Basis(Vector3.UP, q[3]) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(q[0], q[1], float(q[2]) - 0.36)))
				_sewn(p, "bu.#7d745f" if float(q[1]) > 0.3 else "bu.#918874", 0.80, 0.22, true, 1.25, q[4], q[5])
				p.lathe("rope", PackedVector2Array([v2(0.040, 0.782), v2(0.058, 0.792), v2(0.058, 0.808), v2(0.040, 0.818)]), 12)
				p.pop()
	return nm


## a basket, heaped (what: a food of cd_mats, or a stuff's own key)
static func basket(k: Cd, what: String, r := 0.25) -> String:
	var nm := "basket_%s_%d" % [what.replace(".", "_").replace("#", ""), int(r * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var h := r * 0.95
	p.lathe("reedm", PackedVector2Array([v2(0.0, 0.0), v2(r * 0.72, 0.0), v2(r * 0.86, h * 0.4), v2(r * 0.97, h * 0.9), v2(r * 1.03, h), v2(r * 0.95, h), v2(r * 0.88, h * 0.72)]), 18)
	var rim := Cd.lay3(Cd.ring(18, r * 1.0, Vector2.ZERO), h)
	rim.append(rim[0])
	p.tube("straw", rim, 0.014, 5)
	var cloth := what.contains(".") or what == "linen"
	var key := what if cloth else "food." + what
	var grown: bool = not cloth and Parts.FRUIT.has(what)
	if grown:      # (on leaves; and each lies where it rolled to)
		if what == "bread":
			p.lathe("mu.#a2977f", PackedVector2Array([v2(r * 0.955, h * 1.0), v2(r * 0.90, h * 0.84), v2(r * 0.60, h * 0.62), v2(0.0, h * 0.60)]), 18)
		else:
			p.lathe("leafdark", PackedVector2Array([v2(r * 0.90, h * 0.74), v2(r * 0.60, h * 0.80), v2(0.0, h * 0.84)]), 14)
		var small := what == "nut"
		if what == "bread":      # (flat ones, as they come from the oven's wall: they lie in it anyhow)
			Parts.heaped(p, what, 17, r * 1.64, h * 0.68, r * 0.335, hash(nm), 20)
		else:
			Parts.heaped(p, what, 46 if small else (15 if what in ["crust", "melon"] else 21), r * 1.80, h * 0.80, r * (0.105 if small else (0.24 if what in ["crust", "melon"] else 0.185)), hash(nm), 8 if small else 12)
	elif cloth and key.get_slice(".", 0) in ["linen", "mu", "wo", "sk", "bu", "vt"]:
		_crumpled(p, key, r, h, hash(nm))
	else:
		p.lathe(key, PackedVector2Array([v2(r * 0.93, h * 0.86), v2(r * 0.66, h * 1.16), v2(r * 0.30, h * 1.34), v2(0.0, h * 1.38)]), 14)
	if not cloth and not grown:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(nm)
		for i in 16:
			var a := TAU * i * 0.382
			var d := sqrt((i + 0.5) / 16.0) * r * 0.82
			p.ball(key, Vector3(cos(a) * d, h * (1.40 - 0.52 * pow(d / r, 2.0)), sin(a) * d), r * rng.randf_range(0.15, 0.20), 8, rng.randf_range(0.8, 1.0))
	for s: float in [-1.0, 1.0]:
		p.tube("straw", PackedVector3Array([Vector3(s * r * 0.96, h * 0.86, -0.06), Vector3(s * r * 1.22, h * 1.02, -0.045), Vector3(s * r * 1.22, h * 1.02, 0.045), Vector3(s * r * 0.96, h * 0.86, 0.06)]), 0.011, 5)
	return nm


## cloth as it was dropped into the basket: ridges and hollows, and two corners of it that hang over the edge
static func _crumpled(p: Cd, key: String, r: float, h: float, seed_: int) -> void:
	var s := Vector3(seed_ % 97, (seed_ >> 7) % 89, (seed_ >> 14) % 83) * 0.13
	var fold := func(x: float, y: float) -> float:
		var u := x / r + 0.20 * sin(y / r * 4.7 + s.x)
		var v := y / r + 0.20 * sin(x / r * 4.1 + s.y)
		return 0.52 * pow(1.0 - absf(sin(u * 3.4 + v * 1.7 + s.x)), 2.2) + 0.34 * pow(1.0 - absf(sin(v * 4.3 - u * 2.3 + s.y)), 2.2) + 0.14 * pow(1.0 - absf(sin((u + v) * 7.1 + s.z)), 2.0)
	var rows: Array = []
	for i in 17:
		var d := 0.95 * (1.0 - i / 16.0)
		var row := PackedVector3Array()
		for j in 45:
			var a := TAU * (j % 44) / 44.0
			var x := cos(a) * maxf(d, 0.004) * r
			var y := sin(a) * maxf(d, 0.004) * r
			row.append(Vector3(x, h * (0.84 + 0.30 * pow(maxf(0.0, 1.0 - d * d), 0.7)) + r * 0.36 * float(fold.call(x, y)) * (1.0 - pow(d, 5.0)), y))
		rows.append(row)
	var b := p.buf(key)
	var n0 := b.v.size()
	p.sheet(key, rows, true, -1.0)
	for i in b.v.size() - n0:      # (its threads run straight, whatever the heap does)
		var e: Vector3 = (rows[int(i / 45.0)] as PackedVector3Array)[i % 45]
		b.u[n0 + i] = Vector2(e.x, e.z) * 1.25
	for q: Array in [[0.9 + s.x, 0.80, 0.62], [3.6 + s.y, 0.56, 0.40]]:
		var out := Vector3(cos(q[0]), 0, sin(q[0]))
		var on := Vector3(-out.z, 0, out.x)
		var hang: Array = []
		for i in 12:
			var t := i / 11.0
			var c := out * (r * lerpf(0.62, 1.04, minf(1.0, t / 0.36)) + 0.004) + Vector3(0, h * (1.02 + 0.10 * sin(minf(1.0, t / 0.36) * PI)) + 0.020, 0)
			if t > 0.36:
				var f := (t - 0.36) / 0.64
				c = out * (r * (1.04 + 0.05 * sin(minf(1.0, f * 3.0) * PI * 0.5) - 0.09 * f) + 0.004 + 0.014 * minf(1.0, f * 5.0)) + Vector3(0, h * (1.02 - float(q[2]) * f) + 0.020, 0)
			var row := PackedVector3Array()
			for j in 9:
				var u := j / 8.0 - 0.5
				row.append(c + on * u * r * float(q[1]) * lerpf(1.25, 0.12, pow(t, 1.4)) + out * 0.014 * sin(u * 11.0 + s.z) * minf(1.0, t * 2.0) * (1.0 - 0.5 * t))
			hang.append(row)
		p.sheet(key, hang, false, 1.0, true, true)


## squashes, as they come in from the terraces: flat, ribbed, no two of a size, each with its stump; a heap of n on the floor, about `wide` across
static func gourds(k: Cd, key: String, n := 7, wide := 0.8) -> String:
	wide = maxf(wide, 0.44 * sqrt(float(n)))      # (so much room they want, or they stand on one another like jugglers)
	var nm := "gourds_%s_%d_%d" % [key.replace(".", "_").replace("#", ""), n, int(wide * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(nm)
	# each comes to lie where it lies lowest, on the floor or on those already there (squat ones: .68 as high as wide)
	var lie: Array = []
	for i in n:
		var r := rng.randf_range(0.13, 0.20)
		var best := Vector3(0, INF, 0)
		for t in 90:
			var a := rng.randf() * TAU
			var d := sqrt(rng.randf()) * maxf(0.02, wide * 0.5 - r)
			var c := Vector3(cos(a) * d, r * 0.68, sin(a) * d)
			for q: Array in lie:
				var h := Vector2(c.x - (q[0] as Vector3).x, c.z - (q[0] as Vector3).z).length()
				var R := (r + float(q[1])) * 0.965
				if h < R:
					c.y = maxf(c.y, (q[0] as Vector3).y + 0.68 * sqrt(R * R - h * h))
			if c.y + d * 0.12 < best.y + Vector2(best.x, best.z).length() * 0.12:
				best = c
		lie.append([best, r])
		p.push(Transform3D(Basis(Vector3(cos(i * 2.4), 0, sin(i * 2.4)), rng.randf_range(-0.16, 0.16)) * Basis(Vector3.UP, rng.randf() * TAU), best))
		var rows: Array = []
		for v in 10:
			var t := lerpf(-PI * 0.5, PI * 0.5, v / 9.0)
			var row := PackedVector3Array()
			for u in 41:
				var b := TAU * u / 40.0
				var q := r * (1.0 - 0.13 * (1.0 - pow(absf(sin(b * 5.0)), 0.55)) * cos(t)) * cos(t)      # (round ribs, and a sharp furrow between one and the next)
				row.append(Vector3(cos(b) * q, r * 0.70 * sin(t) - r * 0.20 * exp(-pow(cos(t) / 0.34, 2.0)) * signf(t), sin(b) * q))
			rows.append(row)
		var skin: String = key + "2" if key.begins_with("food.squash") and i % 5 in [1, 3] else key      # (no two off one field are alike)
		var bf: Variant = p.buf(skin)
		var n0: int = (bf.u as PackedVector2Array).size()
		p.sheet(skin, rows, false, -1.0)
		for v in 10:
			for u in 41:
				bf.u[n0 + v * 41 + u] = Vector2(20.0 * i + u * 0.25, v / 9.0)
		p.tube("reedm", PackedVector3Array([Vector3(0, r * 0.44, 0), Vector3(0.006, r * 0.66, 0.004), Vector3(0.022, r * 0.82, 0.010)]), [0.020, 0.013, 0.017], 7, true)
		p.pop()
	return nm


static func bucket(k: Cd, key: String) -> String:
	var nm := "bucket_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 50.0)
	p.lathe(key, PackedVector2Array([v2(0.0, 0.015), v2(0.13, 0.015), v2(0.13, 0.0), v2(0.145, 0.0), v2(0.175, 0.32), v2(0.158, 0.32), v2(0.135, 0.03), v2(0.0, 0.03)]), 18)
	for y: float in [0.06, 0.25]:
		p.lathe("iron", PackedVector2Array([v2(0.143 + 0.094 * y, y - 0.014), v2(0.152 + 0.094 * y, y - 0.012), v2(0.152 + 0.094 * y, y + 0.012), v2(0.146 + 0.094 * y, y + 0.014)]), 18)
	p.tube("iron", PackedVector3Array([Vector3(-0.172, 0.29, 0), Vector3(-0.15, 0.36, 0.09), Vector3(0.0, 0.39, 0.15), Vector3(0.15, 0.36, 0.09), Vector3(0.172, 0.29, 0)]), 0.007, 5)
	p.flat("li.d3", Cd.ring(14, 0.160, Vector2.ZERO), 0.24)
	return nm


## a pail of oak staves: fourteen of them, none quite as broad as the next, in two hoops of ash that have been driven down until they held; the two long ones have the rope through them.
## Water in it (and in a stable what else is in the water)
static func pail(k: Cd, water := "li.d3") -> String:
	var nm := "pail_" + water
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 50.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var cuts := PackedFloat32Array([0.0])
	for j in 14:
		cuts.append(cuts[-1] + rng.randf_range(0.8, 1.2))
	for j in 14:
		var a0 := cuts[j] / cuts[-1] * TAU + 0.012
		var a1 := cuts[j + 1] / cuts[-1] * TAU - 0.012
		var ear := j == 0 or j == 7
		var top := 0.415 if ear else 0.318 + rng.randf_range(-0.003, 0.003)
		var out := rng.randf_range(-0.0015, 0.0015)
		var key: String = ["oak", "oak.d", "oak"][rng.randi() % 3]
		var ring := func(r: float, y: float) -> PackedVector3Array:
			var l := PackedVector3Array()
			for q in 4:
				var a := lerpf(a0, a1, q / 3.0)
				l.append(Vector3(cos(a) * r, y, sin(a) * r))
			return l
		var ro := 0.150 + out
		var rt := ro + 0.092 * top
		p.sheet(key, [ring.call(ro, 0.0), ring.call(rt, top)], false, -1.0)
		p.sheet(key, [ring.call(ro - 0.017, 0.0), ring.call(rt - 0.017, top)], false, 1.0)
		p.sheet(key, [ring.call(rt - 0.017, top), ring.call(rt, top)], false, -1.0)
		for e in 2:      # the two edges, which one sees where the joint has opened, and over the rim at the ears
			var a := a0 if e == 0 else a1
			var d := Vector3(cos(a), 0, sin(a))
			var side := Vector3(-sin(a), 0, cos(a)) * (-1.0 if e == 0 else 1.0)
			p.quad(key, d * (ro - 0.017), d * ro, d * rt + Vector3(0, top, 0), d * (rt - 0.017) + Vector3(0, top, 0), side)
	for q: Array in [[0.055, 0.020], [0.225, 0.022]]:
		var r := 0.1525 + 0.092 * float(q[0])
		p.lathe("wick", PackedVector2Array([v2(r, q[0]), v2(r + 0.007, float(q[0]) + 0.003), v2(r + 0.0085, float(q[0]) + float(q[1]) - 0.003), v2(r + 0.002, float(q[0]) + float(q[1]))]), 28)
	p.flat("oak.d", Cd.ring(18, 0.138, Vector2.ZERO), 0.022)
	p.flat(water, Cd.ring(20, 0.157, Vector2.ZERO), 0.232)
	var a := (cuts[0] + cuts[1]) * 0.5 / cuts[-1] * TAU
	var b := (cuts[7] + cuts[8]) * 0.5 / cuts[-1] * TAU
	var e0 := Vector3(cos(a) * 0.186, 0.385, sin(a) * 0.186)
	var e1 := Vector3(cos(b) * 0.186, 0.385, sin(b) * 0.186)
	var mid := (e0 + e1) * 0.5
	var lay := Vector3(-(e1 - e0).z, 0, (e1 - e0).x).normalized()
	p.tube("rope", PackedVector3Array([e0 + (e0 - mid).normalized() * 0.026, e0, e0.lerp(mid, 0.25) + lay * 0.10 + Vector3(0, 0.045, 0), mid + lay * 0.150 + Vector3(0, 0.020, 0), e1.lerp(mid, 0.25) + lay * 0.10 + Vector3(0, 0.045, 0), e1, e1 + (e1 - mid).normalized() * 0.026]), 0.0085, 7, true)
	for q: Array in [[e0, e0 - mid], [e1, e1 - mid]]:
		p.ball("rope", (q[0] as Vector3) + (q[1] as Vector3).normalized() * 0.030, 0.017, 8, 0.8)
	return nm


## a two-wheeled cart, its shafts toward +z (and in them, if asked for, its beast); what lies on it: wool sacks baskets mats wood ""
static func cart(k: Cd, load: String, beast := false) -> String:
	var nm := "cart_%s%s" % [load, "_b" if beast else ""]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 120.0)
	var back := -1.45 if beast else 0.0
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, back)))
	for s: float in [-1.0, 1.0]:
		var wheel := k.wheel_part("beam", 10, 0.10)
		p.put_flat(wheel, Transform3D(Basis(Vector3.UP, s * PI * 0.5).scaled(Vector3(0.78, 0.78, 0.78)), Vector3(s * 0.84, 0.78, 0)), k)
		p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(s * 0.88, 0.78, 0)))
		p.lathe("iron", PackedVector2Array([v2(0.775, -0.06), v2(0.795, -0.05), v2(0.795, 0.05), v2(0.775, 0.06)]), 32)
		p.lathe("iron", PackedVector2Array([v2(0.0, -0.13), v2(0.09, -0.12), v2(0.11, 0.0), v2(0.09, 0.12), v2(0.0, 0.13)]), 12)
		p.pop()
		p.tube("beam", PackedVector3Array([Vector3(s * 0.60, 0.86, -1.18), Vector3(s * 0.60, 0.88, 1.20), Vector3(s * 0.56, 0.80, 2.05), Vector3(s * 0.56, 0.72, 3.15 if beast else 2.70)]), [0.055, 0.055, 0.048, 0.036], 8, true)
		for j in 5:      # the sides: turned rails between boards
			p.tube("beam", PackedVector3Array([Vector3(s * 0.70, 0.96, -1.05 + 0.52 * j), Vector3(s * 0.80, 1.46, -1.08 + 0.54 * j)]), 0.020, 6)
		p.push(Transform3D(Basis(Vector3.BACK, -s * 0.20), Vector3(s * 0.80, 1.46, 0)))
		p.bx("beam", -0.025, -0.05, -1.16, 0.025, 0.06, 1.14, 0.01)
		p.pop()
	p.tube("iron", PackedVector3Array([Vector3(-0.86, 0.78, 0), Vector3(0.86, 0.78, 0)]), 0.035, 7)
	p.bx("plank", -0.72, 0.90, -1.18, 0.72, 0.95, 1.16, 0.008)
	p.bx("beam", -0.74, 0.88, 1.12, 0.74, 1.34, 1.18, 0.012)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(nm)
	match load:
		"wool":      # bales in nets, higher than they should be
			for q: Array in [[-0.32, 1.22, -0.62], [0.32, 1.24, -0.55], [-0.30, 1.24, 0.22], [0.34, 1.20, 0.30], [0.0, 1.30, 0.80], [0.02, 1.74, -0.24], [-0.14, 1.70, 0.40], [0.05, 1.72, -0.80]]:
				var sz := Vector3(0.46, 0.33, 0.50)
				p.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.3, 0.3)).scaled_local(sz), Vector3(q[0], q[1], q[2])))
				p.ball("wo.#efe6d2" if rng.randf() > 0.35 else "wo.#b98a5c", Vector3.ZERO, 1.0, 16, 1.0)
				p.pop()
				for i in 3:
					p.tube("rope", _hoop(Vector3(q[0], q[1], q[2]), sz * 1.01, (i - 1) * 0.42), 0.011, 4)
		"sacks":
			for i in 9:
				p.put_flat(sack(k, 1 if i > 2 else 0), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.5, 0.5) + (PI * 0.5 if i % 2 else 0.0)), Vector3(-0.40 + 0.40 * (i % 3), 0.95 + 0.30 * (i / 3) if i > 2 else 0.95, -0.7 + 0.62 * (i / 3))), k)
		"baskets":
			for i in 8:
				p.put_flat(basket(k, ["plum", "orange", "saff", "green"][i % 4]), Transform3D(Basis(Vector3.UP, i), Vector3(-0.36 + 0.72 * (i % 2), 0.95, -0.86 + 0.58 * (i / 2))), k)
		"mats":
			for i in 6:
				p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-0.45 + 0.30 * (i % 4) + 0.15 * (i / 4), 1.10 + 0.26 * (i / 4), 0)))
				p.lathe("reedm", PackedVector2Array([v2(0.0, -1.10), v2(0.145, -1.10), v2(0.15, 0.0), v2(0.145, 1.10), v2(0.0, 1.10)]), 14)
				p.pop()
		"wood":
			for i in 14:
				var y := 1.07 + 0.20 * (i / 5)
				p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-0.50 + 0.25 * (i % 5) + 0.12 * ((i / 5) % 2), y, rng.randf_range(-0.05, 0.05))))
				p.lathe("bark.g", PackedVector2Array([v2(0.105, -1.10), v2(0.115, 0.0), v2(0.105, 1.10)]), 9)
				p.lathe("endg", PackedVector2Array([v2(0.105, 1.10), v2(0.0, 1.10)]), 9)
				p.lathe("endg", PackedVector2Array([v2(0.0, -1.10), v2(0.105, -1.10)]), 9)
				p.pop()
	p.pop()
	if beast:
		p.put_flat(Parts.glyptodont(k, 2.5, "glyp", "hide", "glyp"), Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.35)), k)
		p.tube("leath", PackedVector3Array([Vector3(-0.56, 0.74, 1.35), Vector3(-0.36, 1.02, 1.42), Vector3(0.0, 1.08, 1.45), Vector3(0.36, 1.02, 1.42), Vector3(0.56, 0.74, 1.35)]), 0.028, 6)
		for s: float in [-1.0, 1.0]:      # (a bell on either side, a tassel on the brow)
			p.ball("brass", Vector3(s * 0.58, 0.60, 1.62), 0.045, 9)
	return nm


static func _hoop(c: Vector3, s: Vector3, u: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	var q := sqrt(maxf(0.0, 1.0 - u * u))
	for i in 13:
		var a := TAU * i / 12.0
		out.append(c + Vector3(cos(a) * s.x * q, sin(a) * s.y * q, u * s.z))
	return out


# ------------------------------------------------------------------ the vaults
static func over(x: float, w: float, cx: float, cz: float) -> float:
	return CY + sqrt(maxf(0.0, R * R - (x - cx) * (x - cx) - (w - cz) * (w - cz)))


static func _vaults(z: Node3D, k: Cd) -> void:
	k.flat("brk", Cd.rect2(X0 - 0.6, Z0 - 0.5, BACK + 0.1, Z0 + BAY * 10.0 + 0.1), 0.012)
	k.bx("cu.gy", X0 - 0.72, -0.2, Z0 - 0.5, X0 - 0.56, 0.014, Z0 + BAY * 10.0 + 0.1, 0.02, "bns")
	# one bay's vault, a hole in its crown
	var v := k.piece("shed_vault", 0.0)
	var n := 12
	for row in 2:
		var cx := (X0 + X1) * 0.5 if row == 0 else (X1 + X2) * 0.5
		var hw := (X1 - X0) * 0.5
		if row == 1:
			break
		var rows: Array = []
		for j in n + 1:
			var r := PackedVector3Array()
			for i in 4 * n + 1:
				# from the square's edge in to the eye
				var u := float(i % n) / n * 2.0 - 1.0
				var sd := (i / n) % 4
				var e: Vector2 = [v2(u, -1.0), v2(1.0, u), v2(-u, 1.0), v2(-1.0, -u)][sd]
				e = v2(e.x * hw, e.y * BAY * 0.5)
				var o := e.normalized() * 0.52
				var q := e.lerp(o, float(j) / n)
				r.append(Vector3(q.x, over(q.x, q.y, 0.0, 0.0), q.y))
			rows.append(r)
		v.sheet("haz.d", rows, true, 1.0)
	v.lathe("cu.cm", PackedVector2Array([v2(0.52, over(0.52, 0, 0, 0) - 0.03), v2(0.60, over(0.52, 0, 0, 0) - 0.07), v2(0.66, over(0.66, 0, 0, 0) + 0.01)]), 24, 0.0, TAU, true)
	v.lathe("brk", PackedVector2Array([v2(0.52, over(0.52, 0, 0, 0) - 0.03), v2(0.52, 8.21)]), 24, 0.0, TAU, true)
	# its low dome over the deck, a curb round the hole
	v.lathe("brk", PackedVector2Array([v2(2.95, 7.18), v2(2.5, 7.52), v2(1.8, 7.90), v2(1.2, 8.10), v2(0.80, 8.18)]), 40)
	v.lathe("pt.wh", PackedVector2Array([v2(0.82, 8.10), v2(0.82, 8.40), v2(0.52, 8.40), v2(0.52, 8.2)]), 24)
	for j in 10:
		for row in 2:
			k.put("shed_vault", Transform3D(Basis.IDENTITY, Vector3((X0 + X1) * 0.5 + (X1 - X0) * row, 0.0, mid(j))))
	# the arches between them, striped, and the piers
	var hx := (X1 - X0) * 0.5
	for j in 11:
		var w := Z0 + BAY * j
		for row in 2:
			var cx := (X0 + X1) * 0.5 + (X1 - X0) * row
			var l := PackedVector2Array()
			for i in 25:
				var x := -hx + 2.0 * hx * i / 24.0
				l.append(v2(cx + x, CY + sqrt(R * R - x * x - BAY * BAY * 0.25)))
			_rib(k, l, func(p: Vector2) -> Vector3: return Vector3(p.x, p.y, w), Vector3.BACK)
	for row in 3:
		var x: float = [X0, X1, BACK][row]
		var dx: float = hx if row < 2 else BACK - (X1 + X2) * 0.5
		for j in 10:
			var l := PackedVector2Array()
			for i in 19:
				var w := -BAY * 0.5 + BAY * i / 18.0
				l.append(v2(mid(j) + w, CY + sqrt(R * R - w * w - dx * dx)))
			_rib(k, l, func(p: Vector2) -> Vector3: return Vector3(x, p.y, p.x), Vector3.RIGHT, 0.40 if row == 0 else 0.36)      # (the front ones flush with the wall's face: else one sees the sky between the two)
		for j in 11:
			var w := Z0 + BAY * j
			var t := 0.44
			k.bx("cu.sl", x - t - 0.10, 0.0, w - t - 0.10, x + t + 0.10, 0.42, w + t + 0.10, 0.04, "b")
			k.bx("bk.plain", x - t, 0.42, w - t, x + t, 4.20, w + t, 0.05, "tb")
			k.bx("cu.cm", x - t - 0.09, 4.20, w - t - 0.09, x + t + 0.09, 4.42, w + t + 0.09, 0.03)
			k.sol_box(x - t - 0.05, 0.0, w - t - 0.05, x + t + 0.05, 4.4, w + t + 0.05)
	# the back wall, whitewashed long ago, and the ends
	k.push(Cd.wall_frame(v2(BACK, Z0 - 0.4), v2(BACK, Z0 + 58.4), v2(0, 17), 0.0))
	k.skin("pt.#ece5d6", 0.0, 58.8, 0.0, 7.1, [])
	k.skin("pt.#8d7f68", 0.0, 58.8, 0.0, 1.3, [], 0.012)
	k.pop()
	k.sol_box(BACK, 0.0, Z0 - 0.5, BACK + 0.6, 8.0, Z0 + 58.6)
	for e: Array in [[Z0 - 0.02, 1.0], [Z0 + 58.02, -1.0]]:
		k.push(Cd.wall_frame(v2(X0, e[0]), v2(X2, e[0]), v2(22, float(e[0]) + float(e[1])), 0.0))
		k.skin("pt.#ece5d6", 0.0, X2 - X0, 0.0, 7.1, [])
		k.pop()
		k.sol_box(X0, 0.0, minf(e[0], float(e[0]) - 0.5 * float(e[1])), X2 + 0.4, 8.0, maxf(e[0], float(e[0]) - 0.5 * float(e[1])))
	# from the yard: brick over the arches, a white band with the ends of its ties, a low wall round the deck
	k.push(Cd.wall_frame(v2(X0 - 0.40, Z0 - 0.45), v2(X0 - 0.40, Z0 + 58.45), v2(0, 17), 0.0))      # (x runs south)
	var holes: Array = []
	for j in 10:
		var h := PackedVector2Array([v2(0.45 + BAY * j + 0.44, 0.0)])
		for i in 19:
			var w := -BAY * 0.5 + BAY * i / 18.0
			if absf(w) <= BAY * 0.5 - 0.43:
				h.append(v2(0.45 + BAY * (j + 0.5) + w, CY + sqrt(R * R - w * w - hx * hx)))
		h.append(v2(0.45 + BAY * (j + 1) - 0.44, 0.0))
		h.reverse()
		holes.append(h)
	k.skin("bk.plain", 0.0, 58.9, 0.0, 6.42, holes)
	for j in 11:      # (where the arches meet, one course is laid on edge)
		k.skin("bk.uloz", 0.45 + BAY * j - 0.42, 0.45 + BAY * j + 0.42, 4.75, 6.10, [], 0.02)
	k.skin("pt.wh", 0.0, 58.9, 6.42, 7.20, [], 0.03)
	for j in 21:
		k.lathe_z("cu.bk", Vector3(1.6 + 2.8 * j, 6.81, 0.02), 0.17, 0.05, 18)
	k.bx("cu.bk", 0.0, 7.20, -0.55, 58.9, 7.32, 0.12, 0.02, "b")
	k.bx("pt.wh", 0.0, 7.30, -0.42, 58.9, 7.78, 0.03, 0.02, "b")
	k.bx("cu.bk", 0.0, 7.78, -0.48, 58.9, 7.88, 0.09, 0.02, "b")
	k.pop()
	k.flat("clay", Cd.rect2(X0 - 0.4, Z0 - 0.4, X2 + 0.5, Z0 + 58.4), 7.17)
	for q: Array in [[X0 - 0.4, Z0 - 0.45, X2 + 0.5, Z0 - 0.45, v2(22, -99)], [X0 - 0.4, Z0 + 58.45, X2 + 0.5, Z0 + 58.45, v2(22, 99)], [X2 + 0.5, Z0 - 0.45, X2 + 0.5, Z0 + 58.45, v2(99, 17)]]:
		var L := k.on_wall(v2(q[0], q[1]), v2(q[2], q[3]), q[4], -1.4)
		k.skin("brk", 0.0, L, 0.0, 7.9, [])
		k.skin("pt.wh", 0.0, L, 7.9, 9.18, [], 0.02)
		k.bx("cu.bk", 0.0, 9.18, -0.42, L, 9.28, 0.09, 0.02, "b")
		k.skin("pt.wh", 0.0, L, 8.5, 9.2, [], -0.40)
		k.pop()
	# a slant of day under every eye, and what it lights
	for j in 10:
		for row in 2:
			var c := Vector3((X0 + X1) * 0.5 + (X1 - X0) * row, 0.0, mid(j))
			z.beam("ShedEye%d%d" % [j, row], Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c + Vector3(0, 7.8, 0)), 1.0, 1.0, 7.6, 0.55, {"round": true, "col": Color(0.86, 0.93, 1.0), "dust": 0.8})
			if (j + row) % 2 == 0:
				z.spot(c + Vector3(0, 7.7, 0), c, Color(0.92, 0.96, 1.0), 5.0, 11.0, 17.0, {"role": "day", "nogi": true, "size": 0.3, "fog": 0.3})
	for j in 5:      # lamps along the middle row
		var p := Vector3(X1 - 0.70, 3.35, Z0 + BAY * (2 * j + 1))
		k.put(Parts.arm_lamp(k, "g.amber", "iron"), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(X1 - 0.45, 3.0, p.z)))
		z.omni(p, WARM, 1.5, 8.5, EVE)
	z.probe(Vector3(22.2, 3.8, 17.0), Vector3(16.6, 8.4, 59.0), {"interior": true, "box": true, "ambc": Color(0.80, 0.77, 0.72), "ambe": 0.26, "off": Vector3(-3.4, -1.4, 1.4)})


## an arch of the shed as a rib: a line in a plane, the plane's place, the way across it
static func _rib(k: Cd, l: PackedVector2Array, f: Callable, across: Vector3, half := 0.36) -> void:
	for i in l.size() - 1:
		var a: Vector3 = f.call(l[i])
		var b: Vector3 = f.call(l[i + 1])
		var ta := (l[mini(i + 1, l.size() - 1)] - l[maxi(i - 1, 0)]).normalized()
		var tb := (l[mini(i + 2, l.size() - 1)] - l[i]).normalized()
		var o: Vector3 = f.call(Vector2.ZERO)
		var na: Vector3 = (f.call(v2(ta.y, -ta.x)) - o) * 0.30
		var nb: Vector3 = (f.call(v2(tb.y, -tb.x)) - o) * 0.30
		var key := "bk.plain"
		var w := across * half
		k.quad(key, a - w + na, b - w + nb, b + w + nb, a + w + na, (na + nb).normalized())
		k.quad(key, a - w, b - w, b - w + nb, a - w + na, -across)
		k.quad(key, a + w, b + w, b + w + nb, a + w + na, across)


# ------------------------------------------------------------------ what stands under a sheet
const LINEN := ["sheet.a", "sheet.b", "sheet.c", "sheet.d"]      # undyed, washed, forgotten, and the dust of some years on it
const FLAT := ["mu.#cfc4ab", "mu.#c2b69c", "mu.#d9cfb8", "mu.#b4a88f"]      # (the same, folded away)


static func _oval(a: float, p: float) -> Vector2:
	var c := cos(a)
	var s := sin(a)
	var e := 2.0 / p
	return v2(signf(c) * pow(absf(c), e), signf(s) * pow(absf(s), e))


## A thing under a sheet. prof: from its top down to the floor, [height, half its breadth, half its depth, how square (2 round .. 6 square), its middle's x, z]; the cloth lies
## on whatever bears it and falls from there, in folds that open the farther they fall; a sheet has four corners, and they trail; between them one sees under the hem.
## o: seed, m points round, n rows, hem how high it hangs between its corners, turn where its corners are, cord [height, ..], bumps [[x, z, how high, how wide]..] (what
## stands on what stands under it), tag, far. Returns the part's name; front is +z
static func shroud(k: Cd, nm: String, prof: Array, o := {}) -> String:
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, o.get("far", 130.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(o.get("seed", hash(nm)))
	var key: String = o.get("key", LINEN[rng.randi() % 4])
	var n: int = maxi(26, int(o.get("n", 24)))
	var turn: float = o.get("turn", PI * 0.25)
	var hem: float = o.get("hem", 0.10)
	var cords: Array = o.get("cord", [])
	var bumps: Array = o.get("bumps", [])
	# the profile, walked in equal steps and rounded at its corners
	var at := PackedFloat32Array([0.0])
	for j in range(1, prof.size()):
		var a: Array = prof[j - 1]
		var b: Array = prof[j]
		at.append(at[j - 1] + sqrt(pow(float(b[0]) - float(a[0]), 2.0) + pow(float(b[1]) - float(a[1]), 2.0) + pow(float(b[2]) - float(a[2]), 2.0)))
	var L := at[at.size() - 1]
	var pick := func(s: float) -> Array:
		var j := 0
		while j < at.size() - 2 and s > at[j + 1]:
			j += 1
		var t := clampf((s - at[j]) / maxf(1e-5, at[j + 1] - at[j]), 0.0, 1.0)
		var out: Array = []
		for q in 6:
			var u: float = prof[j][q] if (prof[j] as Array).size() > q else (2.6 if q == 3 else 0.0)
			var w: float = prof[j + 1][q] if (prof[j + 1] as Array).size() > q else (2.6 if q == 3 else 0.0)
			out.append(lerpf(u, w, t))
		return out
	# how many folds go round it: one to a foot or so, not all of a size, none quite upright
	var big := 0.0
	for q: Array in prof:
		big = maxf(big, float(q[1]) + float(q[2]))
	var N := maxi(6, roundi(big * PI / 0.27))
	var m := N * 9
	var wide := [rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU]
	var phase := func(a: float, fallen: float) -> float:
		return N * a / TAU + 0.62 * sin(2.0 * a + float(wide[0])) + 0.40 * sin(5.0 * a + float(wide[1])) + 0.10 * fallen * sin(3.0 * a + float(wide[2]))
	var deep := func(a: float) -> float: return 0.72 + 0.34 * sin(3.0 * a + float(wide[3])) + 0.22 * sin(7.0 * a + float(wide[1]))
	var rows: Array = []
	var uvs: Array = []
	var fallen := 0.0
	var last := 0.0
	var ring := {}
	for j in n + 1:
		var s := L * j / n
		var st: Array = pick.call(s)
		var e := minf(0.09, L * 0.03)      # (a cloth has no sharp edges)
		var s0: Array = pick.call(maxf(0.0, s - e))
		var s1: Array = pick.call(minf(L, s + e))
		if j > 0 and j < n:
			for q in 6:
				st[q] = (float(st[q]) * 2.0 + float(s0[q]) + float(s1[q])) * 0.25
		var y: float = st[0]
		if j > 0:
			var dy := maxf(0.0, last - y)
			var steep := clampf(dy / (L / n), 0.0, 1.0)
			fallen = fallen * lerpf(0.55, 1.0, smoothstep(0.35, 0.8, steep)) + dy * smoothstep(0.45, 0.95, steep)
		last = y
		var pinch := 1.0
		for c: float in cords:
			pinch *= 1.0 - 0.20 * exp(-pow((y - c) / 0.10, 2.0))
		var row := PackedVector3Array()
		var uvr := PackedVector2Array()
		var full := minf(0.115, 0.045 + 0.055 * (float(st[1]) + float(st[2])))      # (a deep fold needs cloth to make it of)
		for i in m + 1:
			var a := TAU * (i % m) / m
			var ph: float = phase.call(a, fallen)
			var f := pow(absf(sin(PI * ph)), 0.62) - 0.62
			var open := smoothstep(0.0, 1.0, fallen)
			var d := (0.004 + full * open * float(deep.call(a)) * lerpf(1.0, pinch, 0.8)) * f + 0.045 * open
			uvr.append(v2(float(phase.call(TAU * i / m, fallen)), fallen))
			var corner := 0.0
			for c in 4:
				var g := absf(angle_difference(a, turn + PI * 0.5 * c + 0.10 * sin(c * 7.0)))
				corner = maxf(corner, exp(-pow(g / 0.26, 2.0)))
			var low := pow(clampf(1.0 - y / maxf(0.4, float(prof[0][0])), 0.0, 1.0), 5.0)
			d += low * corner * 0.17
			var u := _oval(a, st[3])
			var P := Vector3(float(st[4]) + u.x * (float(st[1]) * pinch + d), y + low * hem * (1.0 - corner) * (0.8 + 0.5 * sin(a * 3.0 + 1.0)), float(st[5]) + u.y * (float(st[2]) * pinch + d))
			if j == n:
				P.y = maxf(0.008, P.y + 0.014 * f)
			for q: Array in bumps:      # (a small thing on the big one lifts it like the pole of a tent)
				var r := v2(P.x - float(q[0]), P.z - float(q[1])).length()
				var up := float(q[2]) * pow(clampf(1.0 - r / float(q[3]), 0.0, 1.0), 1.5)
				P.y += up * smoothstep(0.25, 0.0, fallen)
			row.append(P)
		rows.append(row)
		uvs.append(uvr)
		for c: float in cords:
			if not ring.has(c) or absf(y - c) < absf(float(ring[c][0]) - c):
				ring[c] = [y, row]
	_woven(p, key, rows, uvs)
	for c: float in cords:
		var l := PackedVector3Array()
		var row: PackedVector3Array = ring[c][1]
		for i in range(0, row.size(), 2):
			l.append(row[i] * Vector3(1.012, 1.0, 1.012))
		l.append(row[0] * Vector3(1.012, 1.0, 1.012))
		p.tube("rope", l, 0.010, 5)
	if o.get("tag", true):      # what it is: written down, on the side that is turned to the wall as often as not
		var y := float(prof[0][0]) * 0.60
		var best := 0
		for j in rows.size():
			if absf((rows[j] as PackedVector3Array)[m >> 2].y - y) < absf((rows[best] as PackedVector3Array)[m >> 2].y - y):
				best = j
		var P: Vector3 = (rows[best] as PackedVector3Array)[m >> 2] + Vector3(0, 0, 0.02)
		p.tube("wo.#22324e", PackedVector3Array([P + Vector3(0.0, 0.14, -0.02), P + Vector3(0.012, 0.05, 0.004), P]), 0.003, 4)
		p.bx("parch", P.x - 0.030, P.y - 0.10, P.z, P.x + 0.030, P.y, P.z + 0.003, 0.0)
	return nm


## one of them, by its kind: what it is one may guess
static func covered(k: Cd, kind: String, j := 0) -> String:
	var q := j % 3
	var nm := "sheet_%s_%d" % [kind, q]
	match kind:
		"chair":
			return shroud(k, nm, [[1.90, 0.24, 0.02, 3.0, 0.0, -0.38], [1.88, 0.36, 0.055, 3.4, 0.0, -0.38], [1.30, 0.42, 0.10, 3.6, 0.0, -0.36], [0.94, 0.45, 0.20, 4.0, 0.0, -0.27], [0.79, 0.48, 0.42, 4.4, 0.0, -0.04], [0.72, 0.51, 0.47, 4.4, 0.0, 0.0], [0.0, 0.60, 0.56, 3.4, 0.0, 0.0]], {"seed": 11 + q, "hem": 0.13, "key": LINEN[0]})
		"drum":
			return shroud(k, nm, [[1.30, 0.02, 0.02, 2.0], [1.28, 0.52, 0.52, 2.0], [1.17, 0.63, 0.63, 2.0], [0.6, 0.67, 0.67, 2.0], [0.0, 0.78, 0.78, 2.1]], {"seed": 21 + q, "cord": [0.98] if q == 1 else []})
		"crate":
			var h: float = [1.12, 0.92, 1.46][q]
			return shroud(k, nm, [[h, 0.02, 0.02, 4.0], [h - 0.004, 0.56, 0.40, 6.0], [h - 0.06, 0.61, 0.45, 6.0], [0.0, 0.70, 0.54, 4.0]], {"seed": 31 + q, "hem": 0.16})
		"disc":
			return shroud(k, nm, [[2.58, 0.02, 0.05, 2.2], [2.54, 0.34, 0.09, 2.2], [2.34, 0.76, 0.12, 2.2], [1.98, 1.09, 0.14, 2.3], [1.32, 1.28, 0.16, 2.4], [0.7, 1.30, 0.20, 2.6], [0.0, 1.35, 0.32, 2.6]], {"seed": 41 + q, "m": 76, "n": 30, "hem": 0.20})
		"pole":
			var h: float = [2.72, 2.95, 2.56][q]
			return shroud(k, nm, [[h, 0.015, 0.015, 2.0], [h - 0.05, 0.06, 0.06, 2.0], [h - 0.42, 0.13, 0.12, 2.0], [1.25, 0.16, 0.15, 2.0], [0.25, 0.17, 0.16, 2.0], [0.0, 0.21, 0.20, 2.0]], {"seed": 51 + q, "m": 32, "n": 22, "hem": 0.12, "cord": [h - 0.62, 1.05], "tag": q == 0})
		"globe":
			return shroud(k, nm, [[1.92, 0.02, 0.02, 2.0], [1.89, 0.20, 0.20, 2.0], [1.72, 0.40, 0.40, 2.0], [1.40, 0.51, 0.51, 2.0], [0.9, 0.52, 0.52, 2.0], [0.0, 0.62, 0.62, 2.1]], {"seed": 61 + q, "cord": [0.86]})
		"boat":
			return shroud(k, nm, [[1.30, 0.05, 0.02, 2.4], [1.27, 1.05, 0.16, 2.6], [1.08, 1.62, 0.40, 3.0], [0.84, 1.82, 0.50, 3.2], [0.0, 1.95, 0.62, 3.0]], {"seed": 71 + q, "m": 84, "hem": 0.22, "cord": [0.94] if q == 0 else []})
		"table":
			var up: Array = []
			var rng := RandomNumberGenerator.new()
			rng.seed = 81 + q
			for i in 11:
				up.append([-1.75 + 0.35 * i, rng.randf_range(-0.20, 0.20), [0.42, 0.16, 0.30, 0.11, 0.52, 0.24][(i * 5 + q) % 6], rng.randf_range(0.26, 0.40)])
			return shroud(k, nm, [[0.80, 0.02, 0.01, 6.0], [0.798, 1.96, 0.46, 9.0], [0.76, 2.00, 0.50, 9.0], [0.0, 2.10, 0.60, 6.0]], {"seed": 81 + q, "m": 132, "n": 40, "hem": 0.20, "bumps": up})
		"tent":
			return shroud(k, nm, [[2.35, 0.02, 0.02, 2.0], [2.25, 0.09, 0.09, 2.0], [1.4, 0.26, 0.24, 2.0], [0.4, 0.42, 0.40, 2.1], [0.0, 0.55, 0.52, 2.1]], {"seed": 91 + q, "m": 44, "cord": [1.72, 0.72]})
		"stool":
			return shroud(k, nm, [[0.50, 0.02, 0.02, 4.0], [0.498, 0.20, 0.20, 5.0], [0.46, 0.225, 0.225, 5.0], [0.0, 0.29, 0.29, 3.6]], {"seed": 101 + q, "m": 40, "n": 14, "hem": 0.08, "tag": false})
	return shroud(k, "sheet_great", [[4.72, 0.03, 0.03, 2.0, 0.34, 0.05], [4.66, 0.34, 0.30, 2.0, 0.34, 0.05], [4.20, 0.60, 0.54, 2.3, 0.27, 0.04], [3.62, 0.72, 0.68, 2.6, 0.15, 0.0], [3.12, 1.22, 1.02, 2.6, 0.02, 0.0], [2.30, 1.66, 1.38, 2.6, -0.06, 0.0], [1.2, 1.80, 1.54, 2.6, -0.06, 0.0], [0.0, 2.06, 1.78, 2.5, 0.0, 0.0]],
		{"seed": 7, "m": 120, "n": 46, "hem": 0.0, "cord": [3.34, 1.95], "far": 200.0, "key": LINEN[2]})


## a cloth whose UVs are its own: rows of points from the top down, going round with a rising angle; closed
static func _woven(k: Cd, key: String, rows: Array, uvs: Array) -> void:
	var b := k.buf(key)
	var base := b.v.size()
	var m := rows.size()
	var n := (rows[0] as PackedVector3Array).size()
	for j in m:
		var r: PackedVector3Array = rows[j]
		var ra: PackedVector3Array = rows[maxi(j - 1, 0)]
		var rb: PackedVector3Array = rows[mini(j + 1, m - 1)]
		var uv: PackedVector2Array = uvs[j]
		for i in n:
			var du := r[i + 1 if i < n - 1 else 1] - r[i - 1 if i > 0 else n - 2]
			var dv := rb[i] - ra[i]
			var c := du.cross(dv)
			var nn := (k.xf.basis * (c if c.length() > 1e-9 else Vector3.UP)).normalized()
			var t := (k.xf.basis * (du if du.length() > 1e-6 else Vector3.RIGHT)).normalized()      # (the angle runs to the left as one stands before it: hence -1)
			b.v.append(k.xf * r[i])
			b.n.append(nn)
			b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, -1.0]))
			b.u.append(uv[i])
	for j in m - 1:
		for i in n - 1:
			var a := base + j * n + i
			for q: Array in [[a, a + 1, a + n + 1], [a, a + n + 1, a + n]]:
				var c := (b.v[q[1]] - b.v[q[0]]).cross(b.v[q[2]] - b.v[q[0]])
				if c.length() < 1e-10:
					continue
				b.i.append_array(PackedInt32Array(q) if c.dot(b.n[q[0]] + b.n[q[1]] + b.n[q[2]]) < 0.0 else PackedInt32Array([q[0], q[2], q[1]]))


## what hangs: a lamp of many arms in its bag, its neck at the origin. The bag is gathered above and below and tied; between, two rings of arms hold it out from within, and
## it goes straight from one arm's end to the next
static func _bag(k: Cd, j: int) -> String:
	var q := j % 3
	var nm := "bagged_%d" % q
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 130.0)
	var s: float = [1.0, 0.86, 1.14][q]
	var tall: float = [1.0, 1.22, 0.86][q]
	var arms: int = [8, 6, 10][q]
	# its height, how wide, how far it is a tent on its arms (0 round .. 1), how much of it is pleat
	var prof := [[0.17, 0.115, 0.0, 1.0], [0.10, 0.085, 0.0, 1.0], [0.03, 0.042, 0.0, 0.8], [0.0, 0.034, 0.0, 0.7], [-0.03, 0.042, 0.0, 0.8], [-0.12, 0.095, 0.1, 1.0], [-0.30, 0.20, 0.5, 0.75], [-0.46, 0.315, 0.9, 0.35], [-0.53, 0.36, 1.0, 0.18],
		[-0.60, 0.345, 0.9, 0.18], [-0.74, 0.40, 0.8, 0.22], [-0.90, 0.52, 0.95, 0.16], [-0.99, 0.585, 1.0, 0.12], [-1.06, 0.565, 0.95, 0.16], [-1.20, 0.43, 0.6, 0.4], [-1.36, 0.27, 0.3, 0.75], [-1.50, 0.145, 0.0, 1.0], [-1.60, 0.066, 0.0, 0.9],
		[-1.64, 0.036, 0.0, 0.7], [-1.68, 0.050, 0.0, 0.8], [-1.76, 0.095, 0.0, 1.0], [-1.83, 0.115, 0.0, 1.0]]
	var rows: Array = []
	var uvs: Array = []
	var N := 22
	var m := N * 7
	for r in prof.size() * 2 - 1:
		var a0: Array = prof[r / 2]
		var a1: Array = prof[mini(r / 2 + 1, prof.size() - 1)]
		var t := 0.5 * (r % 2)
		var y := lerpf(a0[0], a1[0], t) * tall
		var w := lerpf(a0[1], a1[1], t) * s
		var tent := lerpf(a0[2], a1[2], t)
		var pl := lerpf(a0[3], a1[3], t)
		var row := PackedVector3Array()
		var uvr := PackedVector2Array()
		for i in m + 1:
			var a := TAU * (i % m) / m
			var u := fposmod(a, TAU / arms) - PI / arms
			var chord := cos(PI / arms) / cos(u)                                            # (straight from tip to tip, and a little in)
			var ph := N * float(i) / m + 0.35 * sin(3.0 * a + q)
			var f := pow(absf(sin(PI * ph)), 0.7) - 0.6
			var ww := w * lerpf(1.0, chord * (1.0 - 0.05 * cos(u * arms)), tent) * (1.0 + (0.05 + 0.42 * pl) * f)
			row.append(Vector3(cos(a) * ww, y - 0.02 * tent * cos(u * arms * 0.5) * s, sin(a) * ww))
			uvr.append(v2(ph, 0.08 + 0.9 * pl))
		rows.append(row)
		uvs.append(uvr)
	_woven(p, ["bag.a", "bag.b", "bag.a"][q], rows, uvs)
	for y: float in [0.0, -1.64]:
		for i in 2:
			p.tube("rope", _loop(Vector3(0, y * tall - 0.008 + 0.016 * i, 0), 0.040 * s), 0.0085, 5)
	return nm


static func _loop(c: Vector3, r: float) -> PackedVector3Array:
	var l := PackedVector3Array()
	for i in 13:
		l.append(c + Vector3(cos(TAU * i / 12.0) * r, 0, sin(TAU * i / 12.0) * r))
	return l


## THE STORE. What last year's feasts needed, and the year's before: nobody can bring themselves to burn it, so each thing got its sheet and its place. Bay by bay, as
## the storekeeper has them: from the gate north
static func _kept(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 172
	var F := (X0 + X1) * 0.5 + 0.35      # the middles of the two rows
	var B := (X1 + BACK) * 0.5
	var put := func(kind: String, j: int, x: float, w: float, yaw: float, solid := Vector3(0.5, 1.2, 0.5)) -> void:      # yaw 0: its front to the yard
		k.put(covered(k, kind, j), Transform3D(Basis(Vector3.UP, -PI * 0.5 + yaw), Vector3(x, 0.014, w)))
		if solid.x > 0.0:
			k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 + yaw), Vector3(x, 0.0, w)))
			k.sol_box(-solid.x, 0.0, -solid.z, solid.x, solid.y, solid.z)
			k.pop()
	# 9: his table, the one lamp that burns by day, a chair; next to it something flat under a sheet
	var c := mid(9)
	Rooms.furnish(z, {"c": v2(F, c), "y": 0.014}, [["xanadu_works_scribe_desk", 0.9, -0.6, 90.0], ["jn_high_stool", 1.7, -0.7, 90.0], ["xanadu_common_scroll_rack", 1.2, 1.9, 180.0]], {"lacquer": "wal", "gold": "brass", "cr": "br", "cloth": "mu.cm"})
	put.call("table", 0, B, c + 0.4, 0.0, Vector3(2.0, 1.1, 0.55))
	put.call("crate", 1, B - 1.6, c - 1.9, 0.3)
	put.call("crate", 0, B + 0.4, c - 1.95, -0.1)
	# 8: drums
	c = mid(8)
	for i in 8:
		put.call("drum", i, F - 1.4 + 1.62 * (i % 3) if i < 6 else B - 0.8 + 1.7 * (i - 6), c - 1.35 + 1.75 * (i / 3) if i < 6 else c + 1.2, 0.3 * sin(i * 3.0), Vector3(0.62, 1.2, 0.62))
	for i in 6:
		put.call("stool", i, B - 1.9 + 0.62 * i, c - 1.5 + 0.04 * sin(i * 5.0), 0.1 * sin(i * 2.0), Vector3(0.24, 0.5, 0.24))
	# 7: two tables that were laid and never cleared
	c = mid(7)
	put.call("table", 1, F - 0.7, c - 0.2, 0.0, Vector3(2.0, 1.1, 0.55))
	put.call("table", 2, F + 1.4, c - 0.05, 0.0, Vector3(2.0, 1.1, 0.55))
	for i in 3:
		put.call("globe", i, B - 1.7 + 1.75 * i, c + 0.3 * sin(i * 4.0), 0.0, Vector3(0.5, 1.7, 0.5))
	# 6: one that has the bay to itself; it had to be sewn a sheet out of eleven
	c = mid(6)
	put.call("great", 0, F + 0.35, c, 0.0, Vector3(0, 0, 0))
	k.sol_cyl(Vector3(F + 0.35, 0.0, c), 1.75, 3.2)
	for i in 4:
		put.call("crate", i, B - 0.9 + 1.6 * (i % 2), c - 1.3 + 2.4 * (i / 2), 0.2 * sin(i * 3.0))
	# 5 and 4: seventeen chairs, their faces to the yard; one is smaller, and has no sheet
	for i in 17:
		var col := i / 4 if i < 12 else (i - 12) / 5 + 3
		var x: float = [16.7, 18.25, 19.8, 24.5][col]
		var w: float = mid(5) - 1.86 + 1.24 * (i % 4) if i < 12 else mid(5) - 2.0 + 1.0 * (i - 12)
		if i == 9:
			_small_chair(k, Vector3(x, 0.014, w))
			continue
		put.call("chair", i, x, w, 0.03 * sin(i * 7.0), Vector3(0.46, 1.5, 0.42))
	put.call("boat", 2, 27.6, mid(5), 0.0, Vector3(1.8, 1.1, 0.5))
	# 4: what hangs. The floor under it is kept clear, and swept
	c = mid(4)
	var q := 0
	for row in 2:
		for i in 6:
			var p := v2((F if row == 0 else B) + [-1.55, 0.0, 1.55][i % 3], c - 1.05 + 2.1 * (i / 3) + (0.25 if i % 3 == 1 else 0.0))
			var top := over(p.x, p.y, (X0 + X1) * 0.5 + (X1 - X0) * row, c)
			var y := 5.15 + 0.22 * sin(q * 2.3)
			k.put(_bag(k, q), Transform3D(Basis(Vector3.UP, q * 1.7), Vector3(p.x, y, p.y)))
			k.tube("rope", PackedVector3Array([Vector3(p.x, y, p.y), Vector3(p.x, top + 0.02, p.y)]), 0.013, 5)
			k.lathe_at("iron", p, PackedVector2Array([v2(0.0, top - 0.10), v2(0.05, top - 0.09), v2(0.10, top + 0.03)]), 10)
			q += 1
	k.put(Craft.ladder(k, 4.6, 0.6), Transform3D(Basis(Vector3.UP, 0.5), Vector3(F + 2.2, 0.014, c + 1.6)))
	# 3: five round things standing on edge, one behind the other, and what they are rolled on
	c = mid(3)
	for i in 5:
		put.call("disc", i, F - 2.0 + 0.98 * i, c + 0.10 * sin(i * 3.0), 0.04 * sin(i * 5.0), Vector3(1.25, 2.2, 0.16))
	for w: float in [-0.7, 0.7]:
		k.bx("beam.k", F - 2.5, 0.0, c + w - 0.07, F + 2.4, 0.10, c + w + 0.07, 0.015, "b")
	put.call("boat", 0, B, c - 1.2, PI * 0.5, Vector3(1.8, 1.1, 0.5))
	put.call("boat", 1, B, c + 1.0, PI * 0.5, Vector3(1.8, 1.1, 0.5))
	# 2 and 1: a wood of furled umbrellas, standards, whatever is carried upright
	for i in 44:
		var u := v2(16.35 + 0.92 * (i % 5) + 0.46 * ((i / 5) % 2), mid(1) - 2.35 + 1.05 * (i / 5))
		if absf(fposmod(u.y - Z0 + BAY * 0.5, BAY) - BAY * 0.5) < 0.75 and u.x < 16.0:
			continue
		put.call("pole", (i * 5) % 7, u.x, u.y, rng.randf() * TAU, Vector3(0, 0, 0))
	for w: float in [mid(1) - 2.7, mid(1), mid(2) - 0.4, mid(2) + 2.1]:      # (the racks they stand in)
		k.bx("beam.k", 15.95, 0.93, w - 0.04, 20.95, 1.01, w + 0.04, 0.01)
	k.sol_box(16.0, 0.0, mid(1) - 2.7, 20.9, 2.4, mid(2) + 2.2)
	for i in 6:
		put.call("tent", i, B - 1.5 + 1.5 * (i % 3), mid(1) - 1.0 + 2.2 * (i / 3) + 0.3 * sin(i * 3.0), i * 1.1, Vector3(0.45, 1.7, 0.45))
	for i in 5:
		put.call("crate", i + 1, B - 1.9 + 1.35 * (i % 3) + 0.5 * (i / 3), mid(2) - 1.1 + 1.9 * (i / 3), 0.15 * sin(i * 4.0))
	# 0: no sheets were left: trestles, boards, carts at rest; and a sheet, folded, with nothing beside it
	c = mid(0)
	k.put(cart(k, ""), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.05), Vector3(F - 0.2, 0.014, c + 1.1)))
	k.sol_box(F - 1.6, 0.0, c + 0.1, F + 2.5, 1.5, c + 2.1)
	for i in 9:
		k.push(Transform3D(Basis(Vector3.RIGHT, 0.16 + 0.012 * i), Vector3(B - 2.4 + 0.52 * i, 0.014, Z0 + 0.62)))
		k.bx("plank" if i % 3 else "beam", -0.21, 0.0, -0.022, 0.21, 3.1 + 0.3 * sin(i * 2.0), 0.022, 0.005)
		k.pop()
	for i in 4:
		k.put(k.wheel_part("beam", 10, 0.10), Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.RIGHT, -0.16) * Basis.from_scale(Vector3.ONE * 0.80), Vector3(BACK - 0.62 + 0.10 * i, 0.79, c + 1.5 - 0.26 * i)))
	for i in 5:
		k.bx(FLAT[i % 4], F + 1.02 + 0.006 * i, 0.014 + 0.034 * i, c - 1.86, F + 1.66 - 0.005 * i, 0.046 + 0.034 * i, c - 1.40 - 0.004 * i, 0.012)
	z.thing({"id": "shed.list", "p": Vector3(F + 0.9, 1.0, mid(9) - 0.6), "kind": "read", "reach": 2.0})
	z.thing({"id": "shed.tables", "p": Vector3(F - 0.7, 1.1, mid(7)), "kind": "look", "reach": 3.0})
	z.thing({"id": "shed.drums", "p": Vector3(F - 1.0, 1.1, mid(8)), "kind": "look", "reach": 3.0})
	z.thing({"id": "shed.great", "p": Vector3(F - 1.4, 1.9, mid(6)), "kind": "look", "reach": 5.0})
	z.thing({"id": "shed.chairs", "p": Vector3(17.4, 1.2, mid(5)), "kind": "look", "reach": 3.6})
	z.thing({"id": "shed.small", "p": Vector3(19.8, 0.7, mid(5) - 0.62), "kind": "look", "reach": 2.4})
	z.thing({"id": "shed.bags", "p": Vector3(F, 4.2, mid(4)), "kind": "look", "reach": 5.0})
	z.thing({"id": "shed.discs", "p": Vector3(F - 1.6, 1.5, mid(3)), "kind": "look", "reach": 3.4})
	z.thing({"id": "shed.poles", "p": Vector3(17.0, 1.6, mid(2) - 1.5), "kind": "look", "reach": 3.4})
	z.thing({"id": "shed.folded", "p": Vector3(F + 1.35, 0.2, mid(0) - 1.6), "kind": "look", "reach": 2.2})


## the one without a sheet: plain walnut, a child's
static func _small_chair(k: Cd, at: Vector3) -> void:
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.06), at))
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.bx("wal", sx * 0.19 - 0.022, 0.0, sz * 0.17 - 0.022, sx * 0.19 + 0.022, 0.30 if sz > 0.0 else 0.86, sz * 0.17 + 0.022, 0.006)
		k.bx("wal", sx * 0.19 - 0.018, 0.46, -0.17, sx * 0.19 + 0.018, 0.49, 0.19, 0.006)
		k.bx("wal", sx * 0.19 - 0.016, 0.30, 0.150, sx * 0.19 + 0.016, 0.47, 0.182, 0.004)
	k.bx("wal", -0.20, 0.28, -0.185, 0.20, 0.31, 0.19, 0.006)
	k.bx("vt.#6d1f22", -0.17, 0.31, -0.15, 0.17, 0.345, 0.16, 0.012)
	for y: float in [0.50, 0.66, 0.82]:
		k.bx("wal", -0.19, y - 0.018, -0.182, 0.19, y + 0.018, -0.160, 0.004)
	k.lathe_z("brass", Vector3(0.0, 0.74, -0.158), 0.035, 0.006, 16)
	k.sol_box(-0.22, 0.0, -0.2, 0.22, 0.85, 0.2)
	k.pop()


## a lantern of paper: 0 a ball, 1 a melon, 2 a fish's belly; its middle at the origin
static func lantern(k: Cd, hue: String, kind: int) -> String:
	var nm := "lantern_%s_%d" % [hue, kind]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var r: float = [0.24, 0.29, 0.20][kind]
	var h: float = [0.24, 0.20, 0.30][kind]
	var rows: Array = []
	for j in 13:
		var a := lerpf(-1.32, 1.32, j / 12.0)
		var row := PackedVector3Array()
		for i in 25:
			var b := TAU * i / 24.0
			var g := r * cos(a) * (1.0 - 0.05 * absf(sin(b * 6.0))) * (1.0 - 0.03 * (j % 2))
			row.append(Vector3(cos(b) * g, sin(a) * h, sin(b) * g))
		rows.append(row)
	p.sheet("ln." + hue, rows, true, -1.0)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, s * h * 0.97, 0)))
		p.lathe("lq.bk", PackedVector2Array([v2(0.0, -0.018), v2(r * 0.30, -0.018), v2(r * 0.30, 0.018), v2(0.0, 0.018)]), 12)
		p.pop()
	Parts.tassel(p, "sk." + ("go" if hue == "cr" else "cr"), Vector3(0, -h - 0.01, 0), 0.8)
	return nm


# ------------------------------------------------------------------ the workshops
const DEEP := -17.0
const OPEN := -10.6
const EYES := ["ln.#dfe0d2", "ln.#86b8ae", "ln.#dfe0d2", "ln.#8aa2c4", "ln.#cda95c", "ln.#dfe0d2", "ln.#bb8478", "ln.#bf8a4c"]      # the glass of the baths' roofs (cd_shell_bath.gd)


static func _shops(z: Node3D, k: Cd) -> void:
	var ops: Array = []
	for j in 4:      # (the east side runs south: x from its middle, -7.85)
		ops.append({"x": -21.4 + 9.0 * j + 7.85, "w": 7.9, "h": 4.7, "head": "flat", "orders": [[0.24, -0.06, "beam.k"]], "rev": "beam.k", "sill": "", "deep": 0.42, "door": true})
	Shell.block(z, Cd.rect2(-29.8, -25.9, OPEN, 10.2), 0.0, 6.4, SHOPS, {1: ops}, {"gold": "", "behind": false, "skip": [0, 2], "hole": [], "solid": false})
	k.sol_box(-29.8, 0.0, -25.9, DEEP, 6.4, 10.2)
	for j in 5:
		var w := -25.9 + 9.03 * j
		k.sol_box(DEEP, 0.0, w - 0.55, OPEN + 0.1, 6.4, w + 0.55)
	Roofs.life(z, Rect2(-29.0, -25.1, 17.6, 34.4), 5.8, 33, {"kinds": ["dry", "line", "shade", "pots", "chim", "birds"], "fill": 0.6})
	for j in 4:
		var c := -21.4 + 9.0 * j
		var a := c - 3.95
		var b := c + 3.95
		k.flat("ad.#8d7e68", Cd.rect2(DEEP, a, OPEN + 0.42, b), 0.016, true)      # (trodden clay, out over the first of the yard's stones)
		for q: Array in [[v2(DEEP, a), v2(DEEP, b), v2(0, c)], [v2(DEEP, a), v2(OPEN - 0.38, a), v2(-14, c)], [v2(DEEP, b), v2(OPEN - 0.38, b), v2(-14, c)]]:      # lime, and the wood one leans on it, black with hands
			var L := k.on_wall(q[0], q[1], q[2], 0.0)
			k.skin("pt.#cfc4ae", 0.0, L, 1.25, 5.05, [])
			k.skin("smok.w", 0.0, L, 0.0, 1.25, [], 0.02)
			k.bx("beam.k", 0.0, 1.22, 0.0, L, 1.32, 0.05, 0.01, "ew")
			k.pop()
		k.flat("smok.w", Cd.rect2(DEEP, a, OPEN - 0.36, b), 5.05, false)
		for i in 5:
			k.bx("beam.k", DEEP, 4.78, a + 0.75 + 1.6 * i - 0.09, OPEN - 0.38, 5.05, a + 0.75 + 1.6 * i + 0.09, 0.015, "tew")
		z.omni(Vector3(-13.6, 3.6, c), WARM, 1.6, 8.0, {"role": "eve", "by": 0.35, "nogi": true})
		k.put(Parts.horn_lamp(k, 1.9, 1.0), Transform3D(Basis.IDENTITY, Vector3(-13.6, 4.78, c)))
	z.probe(Vector3(-13.7, 2.5, -7.9), Vector3(6.9, 5.4, 36.6), {"interior": true, "box": true, "ambc": Color(0.80, 0.77, 0.72), "ambe": 0.46, "off": Vector3(1.0, 0.2, 0.6)})
	_glass(z, k, -21.4)
	_locks(z, k, -12.4)
	_canes(z, k, -3.4)
	_wrights(z, k, 5.6)


## a shop as Sets wants a room: 0 the wall to the north, 2 to the south, 3 the back
static func _shop(c: float) -> Dictionary:
	return {"poly": Cd.rect2(DEEP, c - 3.93, OPEN - 0.38, c + 3.93), "c": v2((DEEP + OPEN) * 0.5, c), "y": 0.016, "h": 4.8}


## a board on two brackets, x along it, and n things on it, each made where it stands
static func _board(k: Cd, l: float, y: float, n: int, what: Callable, d := 0.26) -> void:
	k.bx("wal", -l * 0.5, y - 0.035, 0.0, l * 0.5, y, d, 0.006)
	for s: float in [-1.0, 1.0]:
		k.tube("iron", PackedVector3Array([Vector3(s * l * 0.38, y - 0.03, d * 0.9), Vector3(s * l * 0.38, y - 0.24, 0.02)]), 0.010, 5, true)
	for i in n:
		k.push(Transform3D(Basis.IDENTITY, Vector3(-l * 0.5 + l * (i + 0.5) / n, y, d * 0.52)))
		what.call(i)
		k.pop()


static func _bench(z: Node3D, x: float, w: float, turn: float) -> void:
	Rooms.furnish(z, {"c": v2(x, w), "y": 0.016}, [["xanadu_common_workbench", 0.0, 0.0, turn]], {"lacquer": "wal", "gold": "iron", "cr": "br"})


## an eye for a bath's roof: glass as thick as a fist, round as it left the pipe, a rim to set it by. Faces +z, lies 0.11 deep
static func _eye(k: Cd, j: int) -> String:
	var key: String = EYES[j % 8]
	var nm := "eyeglass_" + key.replace(".", "_").replace("#", "")
	if not k.has_part(nm):
		var p := k.piece(nm, 40.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe(key, PackedVector2Array([v2(0.104, 0.0), v2(0.106, 0.016), v2(0.090, 0.030), v2(0.080, 0.054), v2(0.056, 0.084), v2(0.028, 0.099), v2(0.0, 0.103)]), 20)
		p.pop()
	return nm


## he blows the eyes of the baths, two hundred and forty of them, and every winter the frost has had a few
static func _glass(z: Node3D, k: Cd, c: float) -> void:
	# the furnace: a beehive of brick with a white-hot mouth
	z.hears("fire", Vector3(-15.85, 0.9, c - 2.45), 55.0, {"pitch": 0.6})
	k.push(Transform3D(Basis.IDENTITY, Vector3(-15.85, 0.0, c - 2.85)))
	k.lathe("bk.plain", PackedVector2Array([v2(1.02, 0.0), v2(1.04, 0.75), v2(0.92, 1.25), v2(0.62, 1.70), v2(0.34, 1.95), v2(0.28, 5.05)]), 32)
	for y: float in [0.62, 1.18]:
		var r := 1.05 if y < 1.0 else 0.95
		k.lathe("iron", PackedVector2Array([v2(r - 0.01, y - 0.03), v2(r + 0.012, y - 0.026), v2(r + 0.012, y + 0.026), v2(r - 0.03, y + 0.03)]), 32)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - 0.35), Vector3.ZERO))
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.80, 0.95)))
	k.bx("bk.plain", -0.42, -0.24, -0.20, 0.42, 0.52, 0.10, 0.02, "n")
	k.plate("g.ember", Cd.outline("round", 0.40, 0.34, 10), 0.105)
	k.mould("iron", Cd.outline("round", 0.40, 0.34, 10), Cd.prof_flat(0.0, 0.05, 0.13, 0.01), false)
	k.bx("cu.gy", -0.46, -0.10, 0.08, 0.46, -0.02, 0.34, 0.015)
	k.pop()
	k.pop()
	k.pop()
	k.sol_cyl(Vector3(-15.85, 0, c - 2.85), 1.04, 2.0)
	z.omni(Vector3(-14.5, 1.05, c - 2.3), Color(1.0, 0.46, 0.17), 1.7, 4.2, {"nogi": true})
	# his pipes, in a rack of iron; the marver, and on it what he has just laid down
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-16.86, 0.0, c - 0.95)))
	for y: float in [0.62, 1.62]:
		k.bx("iron", -0.62, y - 0.015, 0.0, 0.62, y + 0.015, 0.14, 0.004)
	for i in 8:
		k.tube("iron", PackedVector3Array([Vector3(-0.52 + 0.15 * i, 0.10, 0.12), Vector3(-0.52 + 0.15 * i, 1.72 + 0.03 * (i % 3), 0.08)]), 0.011, 6, true)
	k.pop()
	k.bx("beam.k", -14.62, 0.0, c - 0.95, -13.78, 0.80, c - 0.25, 0.03, "b")
	k.bx("iron", -14.70, 0.80, c - 1.03, -13.70, 0.85, c - 0.17, 0.008)
	k.sol_box(-14.7, 0.0, c - 1.03, -13.7, 0.86, c - 0.17)
	k.tube("iron", PackedVector3Array([Vector3(-13.35, 0.90, c - 0.95), Vector3(-14.10, 0.905, c - 0.60)]), 0.011, 6, true)
	k.push(Transform3D(Basis(Vector3.UP, 0.44) * Basis(Vector3.BACK, PI * 0.5), Vector3(-14.10, 0.935, c - 0.60)))
	k.lathe("g.ember", PackedVector2Array([v2(0.0, -0.01), v2(0.026, 0.0), v2(0.040, 0.05), v2(0.080, 0.13), v2(0.082, 0.18), v2(0.050, 0.235), v2(0.0, 0.25)]), 18)
	k.pop()
	# a piece of a dome on its trestles: the plaster is dry, half the eyes are in
	var at := Vector3(-13.55, 0.96, c + 1.55)
	k.push(Transform3D(Basis.IDENTITY, at))
	for j in 3:
		var a := TAU * j / 3.0 + 0.4
		k.tube("beam.k", PackedVector3Array([Vector3(cos(a) * 1.12, -0.95, sin(a) * 1.12), Vector3(cos(a) * 0.92, 0.0, sin(a) * 0.92)]), 0.05, 7, true)
	k.lathe("beam.k", PackedVector2Array([v2(0.84, -0.06), v2(1.12, -0.06), v2(1.12, 0.03), v2(0.84, 0.03)]), 36)
	var prof := PackedVector2Array([v2(1.10, 0.03), v2(1.08, 0.10)])
	for j in 15:
		var f := PI * 0.5 * (1.0 - j / 14.0)
		prof.append(v2(1.04 * sin(f), 0.12 + 0.86 * cos(f)))
	k.lathe("pt.wh", prof, 48)
	var n := 0
	for ring: Array in [[0.0, 1], [0.44, 6], [0.84, 11], [1.22, 15]]:
		for i in int(ring[1]):
			var f: float = ring[0]
			var a := TAU * (i + 0.5 * (n % 2)) / int(ring[1])
			var N := Vector3(sin(f) * cos(a) / 1.04, cos(f) / 0.86, sin(f) * sin(a) / 1.04).normalized()
			var P := Vector3(1.04 * sin(f) * cos(a), 0.12 + 0.86 * cos(f), 1.04 * sin(f) * sin(a))
			n += 1
			k.push(Transform3D(Basis.looking_at(-N, Vector3.UP if absf(N.y) < 0.95 else Vector3.RIGHT), P))
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
			k.lathe("pt.wh", PackedVector2Array([v2(0.150, -0.03), v2(0.146, 0.018), v2(0.118, 0.034), v2(0.100, 0.020), v2(0.096, -0.01)]), 18)
			k.pop()
			if n % 5 in [0, 1, 3]:
				k.put(_eye(k, n), Transform3D(Basis.from_scale(Vector3(0.96, 0.96, 0.8)), Vector3(0, 0, 0.004)))
			else:
				k.lathe_z("cu.bk", Vector3(0, 0, 0.002), 0.098, 0.003, 16)
			k.pop()
	k.pop()
	k.sol_cyl(at - Vector3(0, 0.96, 0), 1.1, 1.8)
	# all the others, on boards, dusty, in the order in which they were blown
	var r := _shop(c)
	Sets.on(z, r, 3, func(_l: float) -> void:
		k.push(Transform3D(Basis.IDENTITY, Vector3(-1.55, 0, 0)))
		for row in 6:
			_board(k, 3.9, 1.62 + 0.40 * row, 14, func(i: int) -> void:
				if (i * 7 + row * 5) % 19 != 4:
					k.put(_eye(k, i * 3 + row * 5), Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0, 0.108, -0.02))), 0.17)
		k.pop())
	Sets.on(z, r, 2, func(_l: float) -> void:
		for row in 4:
			_board(k, 5.2, 1.62 + 0.40 * row, 19, func(i: int) -> void:
				if (i * 5 + row * 3) % 23 != 2:
					k.put(_eye(k, i * 5 + row * 3), Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0, 0.108, -0.02))), 0.17))
	for q: Array in [[-11.9, c + 3.2, 0.2], [-12.0, c + 2.45, -0.3]]:      # crates, straw, eyes for the summer's repairs
		k.push(Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0.016, q[1])))
		k.bx("plank", -0.36, 0.0, -0.26, 0.36, 0.34, 0.26, 0.01, "bt")
		k.flat("straw", Cd.rect2(-0.34, -0.24, 0.34, 0.24), 0.27)
		for i in 6:
			k.put(_eye(k, i * 3 + 1), Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.2 * sin(i * 3.0)), Vector3(-0.22 + 0.22 * (i % 3), 0.25, -0.10 + 0.21 * (i / 3))))
		k.sol_box(-0.36, 0.0, -0.26, 0.36, 0.36, 0.26)
		k.pop()
	k.put(bucket(k, "copp"), Transform3D(Basis.IDENTITY, Vector3(-14.3, 0.0, c - 3.4)))
	z.thing({"id": "shops.glass", "p": Vector3(-13.6, 1.5, c + 1.5), "kind": "look", "reach": 3.0})
	z.thing({"id": "shops.eyes", "p": Vector3(-16.6, 2.4, c + 1.5), "kind": "look", "reach": 3.6})


## a key as long as a hand: ring, stem, and what it says to its lock
static func _key(k: Cd, j: int) -> String:
	var q := j % 7
	var nm := "key_%d" % q
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 26.0)
	var key := "brass" if q in [2, 5] else "iron"
	var h: float = [0.155, 0.125, 0.18, 0.14, 0.165, 0.115, 0.150][q]
	p.tube(key, Cd.up3(Cd.ring(12, 0.021, v2(0.0, -0.022)), 0.006), 0.0042, 5)
	p.tube(key, PackedVector3Array([Vector3(0, -0.043, 0.006), Vector3(0, -0.043 - h, 0.006)]), 0.0050, 6, true)
	for i in 2 + q % 3:
		var y := -0.043 - h + 0.004 + 0.012 * i
		var w: float = [0.030, 0.020, 0.034, 0.026][(i * 3 + q) % 4]
		p.bx(key, 0.003, y, 0.003, w, y + 0.008, 0.009, 0.0)
	return nm


## the locksmith: every door of the palace has a second key, and this is where they hang: a hundred and seventy-two, and one of the pegs is empty
static func _locks(z: Node3D, k: Cd, c: float) -> void:
	var r := _shop(c)
	Sets.on(z, r, 3, func(_l: float) -> void:
		k.bx("smok.w", -3.30, 1.42, 0.0, 3.30, 4.36, 0.035, 0.0, "n")
		for e: Array in [[-3.38, 1.34, 3.38, 1.42], [-3.38, 4.36, 3.38, 4.44], [-3.38, 1.42, -3.30, 4.36], [3.30, 1.42, 3.38, 4.36]]:
			k.bx("beam.k", e[0], e[1], 0.0, e[2], e[3], 0.07, 0.008)
		for i in 172:
			var x := -3.10 + 6.20 * (i % 22) / 21.0
			var y := 4.24 - 0.352 * (i / 22)
			k.ball("brass", Vector3(x, y, 0.045), 0.009, 6)
			if i != 109:
				k.put(_key(k, i * 3 + i / 5), Transform3D(Basis(Vector3.BACK, 0.05 * sin(i * 7.0)), Vector3(x, y + 0.006, 0.037))))
	z.area(Vector3(-15.6, 4.3, c), Vector3(-0.8, -0.6, 0.0), 5.6, 0.2, WARM, 1.1, 4.0, {"role": "eve", "by": 0.5, "nogi": true, "spec": 0.3})
	# on trestles, face down, the door of a strongroom with its back off: one key, and it moves twelve bolts
	k.push(Transform3D(Basis(Vector3.UP, 0.06), Vector3(-13.75, 0.0, c - 0.1)))
	for s: float in [-1.0, 1.0]:
		k.bx("beam.k", -0.72, 0.0, s * 0.82 - 0.09, 0.72, 0.78, s * 0.82 + 0.09, 0.02, "b")
	k.bx("iron", -0.68, 0.78, -1.15, 0.68, 0.90, 1.15, 0.015)
	k.sol_box(-0.8, 0.0, -1.2, 0.8, 0.95, 1.2)
	for e: Array in [[-0.66, -1.13, 0.66, -1.06], [-0.66, 1.06, 0.66, 1.13], [-0.66, -1.06, -0.59, 1.06], [0.59, -1.06, 0.66, 1.06]]:
		k.bx("fe.b", e[0], 0.90, e[1], e[2], 0.985, e[3], 0.004)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.90, 0)))
	k.lathe("brass", PackedVector2Array([v2(0.235, 0.0), v2(0.235, 0.030), v2(0.215, 0.036), v2(0.10, 0.036), v2(0.10, 0.060), v2(0.0, 0.060)]), 36)
	k.lathe("iron", PackedVector2Array([v2(0.045, 0.058), v2(0.045, 0.085), v2(0.0, 0.085)]), 14)
	for i in 12:      # the bolts, each with its rod from the wheel in the middle
		var a := TAU * i / 12.0 + PI / 12.0
		var d := v2(cos(a), sin(a))
		var t := minf(0.70 / maxf(1e-4, absf(d.x)), 1.17 / maxf(1e-4, absf(d.y)))
		var side := absf(d.x) * 1.17 > absf(d.y) * 0.70
		var e := d * t
		k.tube("fe.b", PackedVector3Array([Vector3(d.x * 0.20, 0.045, d.y * 0.20), Vector3(e.x * 0.80, 0.045, e.y * 0.80)]), 0.014, 7, true)
		k.push(Transform3D(Basis(Vector3.UP, 0.0 if not side else PI * 0.5), Vector3(e.x * (0.90 if side else 0.80), 0.045, e.y * (0.80 if side else 0.93))))
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		k.lathe("iron", PackedVector2Array([v2(0.0, -0.15), v2(0.028, -0.15), v2(0.032, -0.14), v2(0.032, 0.14), v2(0.028, 0.15), v2(0.0, 0.15)]), 12)
		k.pop()
		k.bx("brass", -0.05, -0.04, -0.030, 0.05, 0.040, 0.030, 0.004, "b")
		k.pop()
	k.pop()
	k.pop()
	# padlocks on a bar, as long as a hand and as long as an arm; a vice, files, the smith's stool
	Sets.on(z, r, 0, func(_l: float) -> void:
		for row in 2:
			k.tube("iron", PackedVector3Array([Vector3(-1.9, 2.95 - 0.85 * row, 0.10), Vector3(2.3, 2.95 - 0.85 * row, 0.10)]), 0.014, 6, true)
			for s: float in [-1.75, 0.2, 2.15]:
				k.tube("iron", PackedVector3Array([Vector3(s, 2.95 - 0.85 * row, 0.0), Vector3(s, 2.95 - 0.85 * row, 0.10)]), 0.012, 5)
			for i in 11:
				var s := 0.75 + 0.55 * absf(sin(i * 1.9 + row * 2.0))
				k.push(Transform3D(Basis(Vector3.UP, 0.12 * sin(i * 5.0)).scaled(Vector3.ONE * s), Vector3(-1.70 + 0.385 * i, 2.95 - 0.85 * row, 0.10)))
				k.tube("iron", PackedVector3Array([Vector3(-0.085, -0.20, 0), Vector3(-0.085, -0.04, 0), Vector3(-0.05, 0.012, 0), Vector3(0.05, 0.012, 0), Vector3(0.085, -0.04, 0), Vector3(0.085, -0.20, 0)]), 0.012, 6)
				k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, -0.23, 0)))
				k.lathe("brass" if (i + row) % 3 == 0 else "iron", PackedVector2Array([v2(0.0, -0.15), v2(0.035, -0.15), v2(0.045, -0.13), v2(0.045, 0.13), v2(0.035, 0.15), v2(0.0, 0.15)]), 14)
				k.pop()
				k.pop())
	Sets.shelves(z, r, 2, -2.9, 1.1, 2.3, ["boxes", "scrolls", "boxes", "jars"], {"d": 0.34, "wood": "wal"})
	_bench(z, -12.3, c + 2.95, 0.0)
	Rooms.furnish(z, {"c": v2(-15.9, c + 2.2), "y": 0.016}, [["xanadu_common_stool", 0.0, 0.0, 20.0]], {"lacquer": "wal", "gold": "iron", "cr": "br"})
	z.thing({"id": "shops.keys", "p": Vector3(-16.7, 2.4, c), "kind": "look", "reach": 3.6})
	z.thing({"id": "shops.peg", "p": Vector3(-16.8, 2.8, c + 3.10 - 6.20 * 21.0 / 21.0 + 0.0), "kind": "look", "reach": 2.6})
	z.thing({"id": "shops.bolts", "p": Vector3(-13.75, 1.05, c), "kind": "use", "reach": 2.4})


## a state umbrella without its cloth: forty-eight ribs of cane from one hub, and as many struts. Its hub at the origin, r wide; cloth: how many of the gores have theirs
static func _ribs(k: Cd, r: float, drop: float, n: int, cloth: int) -> String:
	var nm := "ribs_%d_%d" % [int(r * 100), cloth]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 80.0)
	var y := func(t: float) -> float: return -drop * (0.30 * t + 0.70 * t * t)
	p.lathe("wal", PackedVector2Array([v2(0.0, -0.10), v2(0.075, -0.09), v2(0.085, 0.0), v2(0.06, 0.05), v2(0.0, 0.07)]), 20)
	p.tube("beam.k", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(0, -drop - 0.62, 0)]), 0.030, 9, true)
	p.lathe("wal", PackedVector2Array([v2(0.0, -drop * 0.86 - 0.10), v2(0.07, -drop * 0.86 - 0.08), v2(0.075, -drop * 0.86), v2(0.0, -drop * 0.86 + 0.03)]), 16)
	for i in n:
		var a := TAU * i / n
		var o := Vector3(cos(a), 0, sin(a))
		var l := PackedVector3Array()
		for j in 9:
			var t := j / 8.0
			l.append(o * lerpf(0.07, r, t) + Vector3(0, y.call(t), 0))
		p.tube("lath", l, [0.0085, 0.0085, 0.008, 0.008, 0.0075, 0.007, 0.007, 0.0065, 0.006], 5, true)
		p.tube("lath", PackedVector3Array([o * 0.07 + Vector3(0, -drop * 0.86, 0), o * r * 0.56 + Vector3(0, float(y.call(0.54)) - 0.006, 0)]), 0.0055, 4)
	for q: Array in [[1.0, 0.007], [0.56, 0.005]]:
		var l := PackedVector3Array()
		for i in 73:
			l.append(Vector3(cos(TAU * i / 72.0) * r * float(q[0]), float(y.call(float(q[0]) * 0.985)), sin(TAU * i / 72.0) * r * float(q[0])))
		p.tube("lath", l, q[1], 5)
	if cloth > 0:
		var rows: Array = []
		for j in 11:
			var t := j / 10.0
			var row := PackedVector3Array()
			for i in cloth * 4 + 1:
				var a := TAU * (i / 4.0) / n
				var sag := 0.018 * t * sin(PI * fposmod(i / 4.0, 1.0))
				row.append(Vector3(cos(a) * lerpf(0.05, r * 1.004, t), float(y.call(t)) + 0.012 - sag, sin(a) * lerpf(0.05, r * 1.004, t)))
			rows.append(row)
		p.sheet("sk.#22324e", rows, false, -1.0, true)
	return nm


## who makes the umbrellas, the tents, the sieves: everything that is a hoop with something stretched over it
static func _canes(z: Node3D, k: Cd, c: float) -> void:
	var r := _shop(c)
	# overhead one that waits for its cloth; beneath it one that is getting it
	k.put(_ribs(k, 1.85, 0.62, 48, 0), Transform3D(Basis(Vector3.RIGHT, 0.10) * Basis(Vector3.UP, 0.3), Vector3(-14.35, 4.42, c - 1.35)))
	k.tube("rope", PackedVector3Array([Vector3(-14.35, 4.46, c - 1.35), Vector3(-14.35, 4.80, c - 1.35)]), 0.008, 5)
	k.put(_ribs(k, 1.25, 0.46, 32, 13), Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.RIGHT, 0.0), Vector3(-14.1, 1.62, c + 1.5)))
	k.bx("beam.k", -14.32, 0.0, c + 1.28, -13.88, 0.58, c + 1.72, 0.03, "b")
	k.sol_box(-14.7, 0.0, c + 0.9, -13.5, 1.5, c + 2.1)
	z.spot(Vector3(-13.2, 4.6, c + 0.2), Vector3(-14.2, 0.8, c + 0.9), Color(1.0, 0.94, 0.84), 3.4, 7.0, 34.0, {"role": "day", "nogi": true, "shadow": true, "size": 0.05})
	# hoops, by size, on the back wall; sieves
	Sets.on(z, r, 3, func(_l: float) -> void:
		for i in 13:
			var R := 0.92 - 0.062 * i
			k.push(Transform3D(Basis.IDENTITY, Vector3(-1.95 + 0.012 * i, 3.05 - 0.92 + R, 0.05 + 0.030 * i)))
			k.mould("lath", Cd.ring(56, R, Vector2.ZERO), Cd.prof_flat(0.0, 0.010, 0.026, 0.0), true)
			k.pop()
		for i in 10:
			var R: float = [0.27, 0.22, 0.31, 0.24, 0.20][i % 5]
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.10 + 0.70 * (i % 5), 3.78 - 0.78 * (i / 5), 0.02)))
			k.lathe("lath", PackedVector2Array([v2(R, 0.0), v2(R, 0.085), v2(R - 0.008, 0.085), v2(R - 0.008, 0.02), v2(R - 0.012, 0.012)]), 32)
			k.pop()
			k.lathe_z("gauz.sm" if i % 2 else "plait", Vector3(0.10 + 0.70 * (i % 5), 3.78 - 0.78 * (i / 5), 0.035), R - 0.008, 0.004, 28))
	# canes on end; felt in rolls; a length of the forty-fifth blue over the cutting board
	for i in 16:
		k.push(Transform3D(Basis(Vector3.RIGHT, 0.10 + 0.02 * (i % 3)), Vector3(-13.4 + 0.10 * i, 0.0, c - 3.60)))
		k.lathe("lath", PackedVector2Array([v2(0.0, 0.0), v2(0.021, 0.0), v2(0.018, 3.4 + 0.3 * (i % 3)), v2(0.0, 3.4 + 0.3 * (i % 3))]), 7)
		k.pop()
	Sets.on(z, r, 2, func(_l: float) -> void:
		for row in 3:
			k.bx("wal", -2.95, 1.44 + 0.62 * row, 0.0, 0.85, 1.48 + 0.62 * row, 0.46, 0.006)
			for i in 9:
				k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-2.72 + 0.415 * i, 1.48 + 0.62 * row + 0.150, 0.03)))
				k.lathe(["felt.w", "felt.b", "mu.cm", "felt.m", "mu.#22324e"][(i * 2 + row) % 5], PackedVector2Array([v2(0.0, 0.0), v2(0.12, 0.0), v2(0.150, 0.01), v2(0.150, 0.43), v2(0.12, 0.44), v2(0.0, 0.44)]), 16)
				k.pop()
			for s: float in [-2.9, -1.0, 0.8]:
				k.bx("beam.k", s - 0.03, 0.0 if row == 0 else 1.48 + 0.62 * (row - 1), 0.40, s + 0.03, 1.44 + 0.62 * row, 0.46, 0.006))
	k.bx("wal", -12.7, 0.70, c - 2.5, -11.6, 0.76, c + 0.2, 0.01)
	for q: Array in [[-12.6, -2.4], [-11.7, -2.4], [-12.6, 0.1], [-11.7, 0.1]]:
		k.bx("beam.k", float(q[0]) - 0.045, 0.0, c + float(q[1]) - 0.045, float(q[0]) + 0.045, 0.70, c + float(q[1]) + 0.045, 0.01, "b")
	k.sol_box(-12.7, 0.0, c - 2.5, -11.6, 0.78, c + 0.2)
	Parts.cloth(k, "sk.#141d33", 0.92, 2.9, 7, 16, func(u: float, v: float) -> Vector3:
		var s := v * 2.9
		var over_ := maxf(0.0, s - 2.36)
		return Vector3(-12.62 + 0.92 * u + 0.02 * sin(v * 9.0), 0.772 + 0.010 * (0.5 + 0.5 * sin(u * 11.0 + v * 17.0)) - over_ * 0.98, c + 0.16 - minf(s, 2.36) * 1.0 - (0.03 if over_ > 0.0 else 0.0)), true, true)
	Rooms.furnish(z, {"c": v2(-13.2, c - 1.5), "y": 0.016}, [["xanadu_common_stool", 0.0, 0.0, 20.0]], {"lacquer": "wal", "gold": "iron", "cr": "br"})
	k.put(basket(k, "wo.#cfc4ab", 0.30), Transform3D(Basis.IDENTITY, Vector3(-16.2, 0.0, c - 2.9)))
	z.thing({"id": "shops.ribs", "p": Vector3(-14.3, 3.9, c - 1.3), "kind": "look", "reach": 3.6})
	z.thing({"id": "shops.hoops", "p": Vector3(-16.6, 2.6, c + 1.9), "kind": "look", "reach": 3.0})


static func _wheel_line(r: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in 41:
		out.append(Vector3(cos(TAU * i / 40.0) * r, sin(TAU * i / 40.0) * r, 0))
	return out


static func _wrights(z: Node3D, k: Cd, c: float) -> void:
	# a cart half made, a wheel on its block, hoops, a stack of felloes
	k.put(cart(k, ""), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-15.0, 0.0, c - 1.6)))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-15.0, 0.0, c - 1.6)))
	k.sol_box(-0.95, 0.0, -1.3, 0.95, 1.5, 2.7)
	k.pop()
	k.bx("beam", -13.0, 0.0, c + 1.5, -12.0, 0.62, c + 2.5, 0.04, "b")
	k.sol_box(-13.0, 0.0, c + 1.5, -12.0, 0.8, c + 2.5)
	k.put(k.wheel_part("plank", 10, 0.10), Transform3D(Basis(Vector3.RIGHT, -PI * 0.5).scaled(Vector3.ONE * 0.80), Vector3(-12.5, 0.70, c + 2.0)))
	for i in 5:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, -0.10 - 0.02 * i), Vector3(-16.7 + 0.05 * i, 0.80, c + 2.9)))
		k.tube("iron", _wheel_line(0.80 - 0.02 * i), 0.022, 6)
		k.pop()
	for i in 4:
		k.put(k.wheel_part("beam" if i % 2 else "plank", 10, 0.10), Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * 0.62), Vector3(-16.9, 3.5, c - 2.9 + 1.55 * i)))
	_bench(z, -16.1, c + 1.2, 90.0)
	Rooms.furnish(z, {"c": v2(-11.9, c - 3.2), "y": 0.016}, [["xanadu_common_tool_rack", 0.0, -0.45, 0.0]], {"lacquer": "wal", "gold": "iron", "cr": "br"})
	var r := _shop(c)
	for i in 9:      # ash boards, seasoning
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.13 - 0.008 * i), Vector3(-15.6 + 0.24 * i, 0.0, c - 3.28)))
		k.bx("plank" if i % 3 else "beam", -0.10, 0.0, -0.03, 0.10, 3.2 + 0.35 * sin(i * 2.3), 0.012, 0.004)
		k.pop()
	Sets.on(z, r, 2, func(_l: float) -> void:
		for y: float in [1.55, 2.05]:
			_board(k, 4.4, y, 12, func(i: int) -> void:
				if (i + int(y * 2.0)) % 3 != 1:      # hubs, turned and waiting for their mortices; pots of pitch and tallow
					k.lathe("plank" if i % 2 else "beam", PackedVector2Array([v2(0.0, 0.0), v2(0.075, 0.0), v2(0.11, 0.06), v2(0.11, 0.17), v2(0.075, 0.23), v2(0.0, 0.23)]), 14)
				else:
					k.lathe("iron", PackedVector2Array([v2(0.0, 0.0), v2(0.085, 0.0), v2(0.095, 0.13), v2(0.090, 0.13), v2(0.082, 0.02)]), 14)
					k.lathe("cu.bk" if i % 2 else "soap", PackedVector2Array([v2(0.090, 0.105), v2(0.0, 0.108)]), 14)
					k.tube("plank", PackedVector3Array([Vector3(0.0, 0.10, 0.0), Vector3(0.09, 0.27, 0.05)]), 0.007, 5, true)))
	for i in 26:      # shavings
		var a := i * 2.4
		k.push(Transform3D(Basis(Vector3.UP, a * 1.3) * Basis(Vector3.RIGHT, 0.3 * sin(i * 3.0)), Vector3(-13.6 + 1.7 * cos(a) * sqrt(i / 26.0), 0.035, c + 0.4 + 1.9 * sin(a) * sqrt(i / 26.0))))
		k.lathe("straw", PackedVector2Array([v2(0.030, -0.012), v2(0.034, 0.012)]), 9, 0.0, 5.0)
		k.lathe("straw", PackedVector2Array([v2(0.030, 0.012), v2(0.034, -0.012)]), 9, 0.0, 5.0, true)
		k.pop()
	z.thing({"id": "shops.wheel", "p": Vector3(-12.5, 0.9, c + 2.0), "kind": "use", "reach": 2.0})
