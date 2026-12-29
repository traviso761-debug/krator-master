extends RefCounted
## THE OUTSIDE OF WALLS: what the house, its gate and the houses of its ward are built of where the sky sees them. A wall leans in as it rises (granite and rubble under lime, a
## hand's breadth to the metre), so everything here works on a run that leans: `Slope` for a straight one, `Drum` for a round one. Both are runs of ls_mason.gd, and M.wall, M.band, P.mould
## and P.strip take them like any other; a window drawn on one is a little narrower at its head than at its sill, as they all are in the valley.
##
##   Slope.new(a, b, y0, lean, c0, c1)   the foot runs from a to b, left to right as one stands before it; c0, c1: how much its ends draw in for a metre of height (the lean of
##                                       the wall round the corner; minus that where the corner is a hollow one)
##   window(k, run, s, y, w, h, o)       the black border, the lights, the little roof with its white cloth
##   parapet(k, run, y, o)               the head of a wall: two rows of beam ends, the dark red band between them, slabs
##   block(k, poly, y0, y1, o)           a house: its walls, its parapet, its roof
##   cone(k, c, prof, o)                 terracotta scales in courses, ribs, little dormers

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")


class Slope extends "res://longsong/ls_mason.gd".Run:
	var a := Vector3.ZERO
	var e := Vector3.RIGHT          # along
	var m := Vector3.BACK           # out of the wall, level
	var lean := 0.07
	var c0 := 0.0
	var c1 := 0.0
	var k0 := 1.0                    # what stands proud of the wall goes on round the corner (a mitre): the tangent of half its turn
	var k1 := 1.0
	var full := false                # ... and so does what lies behind its face
	var yf := 0.0

	func _init(p0: Vector2, p1: Vector2, y0: float, p_lean := 0.07, p_c0 := INF, p_c1 := INF) -> void:
		a = Vector3(p0.x, 0, p0.y)
		var d := Vector3(p1.x - p0.x, 0, p1.y - p0.y)
		L = d.length()
		e = d / L
		m = Vector3(-e.z, 0, e.x)      # (toward whoever has its beginning at the left hand)
		ds = 1e9
		yf = y0
		lean = p_lean
		c0 = p_lean if p_c0 == INF else p_c0
		c1 = p_lean if p_c1 == INF else p_c1
		k0 = c0 / lean if lean > 0.001 else 1.0
		k1 = c1 / lean if lean > 0.001 else 1.0

	func p(s: float, y: float, d: float) -> Vector3:
		var h := y - yf
		var q := d if d < 0.0 or full else 0.0
		return a + e * lerpf(c0 * h + k0 * q, L - c1 * h - k1 * q, s / L) - m * (d + lean * h) + Vector3(0, y, 0)

	func n(_s: float) -> Vector3: return (m + Vector3.UP * lean).normalized()
	func t(_s: float) -> Vector3: return e

	## where a thing stands on it: x along, y up the wall, z out
	func on(s: float, y: float, d := 0.0) -> Transform3D:
		var nn := n(s)
		return Transform3D(Basis(e, nn.cross(e), nn), p(s, y, d))


class Drum extends "res://longsong/ls_mason.gd".Run:
	var c := Vector2.ZERO
	var r := 1.0
	var a0 := 0.0
	var a1 := TAU
	var lean := 0.05
	var yf := 0.0

	## from, to: azimuths, degrees (from north, eastward); seen from outside, so s runs against them
	func _init(p_c: Vector2, p_r: float, from: float, to: float, y0: float, p_lean := 0.05, step := 5.0) -> void:
		c = p_c
		r = p_r
		a0 = deg_to_rad(from)
		a1 = deg_to_rad(to)
		L = r * (a1 - a0)
		ds = r * deg_to_rad(step)
		yf = y0
		lean = p_lean

	func at(az: float) -> float: return r * (deg_to_rad(az) - a0)

	func _dir(s: float) -> Vector3:
		var q := a0 + s / r
		return Vector3(sin(q), 0, -cos(q))

	func p(s: float, y: float, d: float) -> Vector3:
		return Vector3(c.x, y, c.y) + _dir(s) * (r - lean * (y - yf) - d)

	func n(s: float) -> Vector3: return (_dir(s) + Vector3.UP * lean).normalized()

	func t(s: float) -> Vector3:
		var q := a0 + s / r
		return Vector3(cos(q), 0, sin(q))

	func on(s: float, y: float, d := 0.0) -> Transform3D:
		var nn := n(s)
		var tt := -t(s)
		return Transform3D(Basis(tt, nn.cross(tt), nn), p(s, y, d))


static func materials(m: RefCounted) -> void:
	for q: Array in [["o.lime", Vector3(0.80, 0.765, 0.70), Vector3(0.50, 0.455, 0.385), Vector3(0.88, 0.855, 0.80), 0.55], ["o.limed", Vector3(0.70, 0.66, 0.59), Vector3(0.42, 0.37, 0.30), Vector3(0.80, 0.77, 0.70), 0.95],
			["o.red", Vector3(0.215, 0.046, 0.030), Vector3(0.135, 0.052, 0.036), Vector3(0.265, 0.060, 0.040), 0.75], ["o.saff", Vector3(0.62, 0.300, 0.068), Vector3(0.47, 0.265, 0.110), Vector3(0.70, 0.37, 0.10), 0.75]]:
		if (m.get("added") as Dictionary).has(q[0]):
			LsMats.again(m, q[0])
			continue
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/ls_coat.gdshader")
		s.set_shader_parameter("alb", m.call("tex", "wall.rubble.limewash", "albedo"))
		s.set_shader_parameter("nrm", m.call("tex", "wall.rubble.limewash", "normal"))
		s.set_shader_parameter("coat", q[1])
		s.set_shader_parameter("old", q[2])
		s.set_shader_parameter("run", q[3])
		s.set_shader_parameter("wear", q[4])
		m.call("add", q[0], {"mat": s, "gi": Color(q[1].x, q[1].y, q[1].z), "lit": 1.0})
	LsMats.variant(m, "m.black", "o.black", {"tint": Vector3(0.030, 0.027, 0.025), "rough_add": 0.1})
	LsMats.variant(m, "m.reed", "o.brush", {"tint": Vector3(0.125, 0.026, 0.020), "tile": 0.5, "nscale": 1.3, "both": false})      # the band of brushwood under a parapet: cut ends, dyed
	LsMats.variant(m, "m.limes", "o.roof", {"tint": Vector3(0.80, 0.745, 0.65), "tile": 3.8, "nscale": 0.10, "rough_mul": 0.75, "rough_add": 0.05, "macro_k": 0.9})      # lime beaten for a week by people singing, and oiled
	LsMats.variant(m, "m.terra", "o.terra", {"tint": Vector3(0.50, 0.37, 0.30), "sat": 0.50, "macro_k": 0.8})      # brick mouldings, as rain leaves them
	LsMats.variant(m, "p.pane", "o.pane", {"energy": 0.0, "skin": Vector3(0.10, 0.085, 0.065), "glow": Vector3(1.0, 0.58, 0.24)})      # a window's paper from outside: dark by day; lamps behind it at night
	LsMats.variant(m, "p.pane", "o.dark", {"energy": 0.0, "skin": Vector3(0.075, 0.066, 0.052)})
	LsMats.variant(m, "m.cone", "o.cone", {"tile": 2.6, "macro_k": 0.9, "sat": 0.62, "gain": 0.80})


## a number between 0 and 1 for a pair of numbers, always the same
static func rnd(a: int, b: int) -> float:
	return float(hash(Vector2i(a * 7919 + 13, b * 104729 + a)) & 0xfffff) / 1048575.0


# ------------------------------------------------------------------ windows
## The parts a wall is dotted with. Each stands with the middle of its sill at its origin and looks to +z.
##   w: "s" 0.80 x 1.25, "m" 1.15 x 1.75, "l" 1.60 x 2.30, "g" 2.60 x 4.20 (three lights under a deeper roof)
const SIZES := {"s": Vector2(0.80, 1.25), "m": Vector2(1.15, 1.75), "l": Vector2(1.60, 2.30), "g": Vector2(2.60, 4.20)}


static func part(k: Kit, size: String, lit: bool) -> String:
	var nm := "of_win_%s%d" % [size, int(lit)]
	if k.has_part(nm):
		return nm
	var q := k.part(nm)
	var w: float = (SIZES[size] as Vector2).x
	var h: float = (SIZES[size] as Vector2).y
	var pane := "o.pane" if lit else "o.dark"
	# the black border: wider at the foot
	var b0 := w * 0.5 + 0.30 + 0.10 * w
	var b1 := w * 0.5 + 0.20 + 0.05 * w
	var d := 0.035
	var y0 := -0.24
	var y1 := h + 0.14
	q.quad("o.black", Vector3(-b0, y0, d), Vector3(b0, y0, d), Vector3(w * 0.5, 0, d), Vector3(-w * 0.5, 0, d), Vector3.BACK)
	q.quad("o.black", Vector3(-w * 0.5, h, d), Vector3(w * 0.5, h, d), Vector3(b1, y1, d), Vector3(-b1, y1, d), Vector3.BACK)
	for e: float in [-1.0, 1.0]:
		var o: Array = [Vector3(e * b0, y0, d), Vector3(e * w * 0.5, 0, d), Vector3(e * w * 0.5, h, d), Vector3(e * b1, y1, d)]
		if e < 0.0:
			q.quad("o.black", o[0], o[1], o[2], o[3], Vector3.BACK)
		else:
			q.quad("o.black", o[1], o[0], o[3], o[2], Vector3.BACK)
		q.quad("o.black", Vector3(e * b0, y0, d), Vector3(e * b0, y0, -0.05), Vector3(e * b1, y1, -0.05), Vector3(e * b1, y1, d), Vector3(e, 0.02, 0).normalized())
	q.quad("o.black", Vector3(-b0, y0, -0.05), Vector3(b0, y0, -0.05), Vector3(b0, y0, d), Vector3(-b0, y0, d), Vector3.DOWN)
	# the lights: a frame, a bar or two, paper
	var n := {"s": 1, "m": 2, "l": 2, "g": 3}[size] as int
	q.quad(pane, Vector3(-w * 0.5, 0, 0.012), Vector3(w * 0.5, 0, 0.012), Vector3(w * 0.5, h, 0.012), Vector3(-w * 0.5, h, 0.012), Vector3.BACK)
	for i in n + 1:
		var x := lerpf(-w * 0.5 + 0.035, w * 0.5 - 0.035, float(i) / n)
		q.bx("m.beamd", x - 0.035, 0, 0.0, x + 0.035, h, 0.075, 0.0, "b")
	for y: float in ([0.0, h - 0.07] if size == "s" else [0.0, h * 0.64, h - 0.07]):
		q.bx("m.beamd", -w * 0.5, y, 0.0, w * 0.5, y + 0.07, 0.07, 0.0, "b")
	# sill, lintel, the ends of its beams, and the little roof
	q.bx("m.gran", -w * 0.5 - 0.12, -0.10, -0.05, w * 0.5 + 0.12, 0.0, 0.13, 0.012, "b")
	var out := 0.62 if size == "g" else 0.42
	var ny := h + 0.14
	for row in 2:
		var m := roundi((2.0 * b1 + 0.2 * row) / 0.21)
		for i in m:
			var x := lerpf(-b1 - 0.1 * row + 0.05, b1 + 0.1 * row - 0.05, float(i) / (m - 1))
			q.bx("m.mold" if row == 0 else "o.black", x - 0.045, ny + 0.02, 0.0, x + 0.045, ny + 0.11, out * (0.45 + 0.4 * row), 0.0, "bn")
		q.bx("m.beamd", -b1 - 0.1 * (row + 1), ny + 0.11, -0.03, b1 + 0.1 * (row + 1), ny + 0.155, out * (0.55 + 0.4 * row), 0.0, "b")
		ny += 0.135
	q.quad("m.gran", Vector3(-b1 - 0.24, ny, out + 0.05), Vector3(b1 + 0.24, ny, out + 0.05), Vector3(b1 + 0.20, ny + 0.16, 0.0), Vector3(-b1 - 0.20, ny + 0.16, 0.0), Vector3(0, 1, 0.3).normalized())
	q.quad("m.gran", Vector3(-b1 - 0.24, ny - 0.045, out + 0.05), Vector3(b1 + 0.24, ny - 0.045, out + 0.05), Vector3(b1 + 0.24, ny, out + 0.05), Vector3(-b1 - 0.24, ny, out + 0.05), Vector3.BACK)
	for e: float in [-1.0, 1.0]:
		q.face("m.gran", PackedVector3Array([Vector3(e * (b1 + 0.24), ny - 0.045, out + 0.05), Vector3(e * (b1 + 0.24), ny, out + 0.05), Vector3(e * (b1 + 0.20), ny + 0.16, 0.0), Vector3(e * (b1 + 0.20), ny - 0.045, 0.0)]), Vector3(e, 0, 0))
	# its cloth, in pleats
	var hem := PackedVector3Array()
	var head := PackedVector3Array()
	var pl := roundi((2.0 * b1 + 0.3) / 0.085)
	for i in pl + 1:
		var x := lerpf(-b1 - 0.17, b1 + 0.17, float(i) / pl)
		var f := 0.028 if i % 2 == 0 else -0.012
		hem.append(Vector3(x, ny - 0.05 - 0.27 * (1.2 if size == "g" else 1.0), out + f + 0.02))
		head.append(Vector3(x, ny - 0.045, out - 0.01))
	q.sheet("c.white", [hem, head], false, 1.0, true)
	return nm


static func window(k: Kit, run: Variant, s: float, y: float, size: String, lit := true) -> void:
	k.put(part(k, size, lit), run.on(s, y))


## a row of them between two places on a wall, `each` metres apart; h: which of them have a lamp behind them (a number between 0 and 1), by a hash of `seed`
static func windows(k: Kit, run: Variant, y: float, size: String, from: float, to: float, each: float, seed := 1, lit := 0.6, gaps := []) -> void:
	var n := maxi(1, roundi((to - from) / each))
	for i in n:
		var s := from + (to - from) * (i + 0.5) / n
		var free := true
		for g: Vector2 in gaps:
			free = free and (s < g.x or s > g.y)
		if free:
			window(k, run, s, y, size, rnd(seed, i) < lit)


# ------------------------------------------------------------------ the head of a wall
static func _bits(k: Kit) -> void:
	if k.has_part("of_ends"):
		return
	var q := k.part("of_ends")      # two metres and a half of beam ends
	for i in 10:
		var x := -1.25 + 0.25 * (i + 0.5)
		q.bx("m.mold", x - 0.055, -0.055, -0.02, x + 0.055, 0.055, 0.13, 0.0, "n")
	var b := k.part("of_boss")
	b.lathe_z("m.gilt", Vector3(0, 0, 0.0), 0.26, 0.05, 20)
	b.lathe_z("m.gilt", Vector3(0, 0, 0.05), 0.17, 0.03, 20)
	b.lathe_z("m.brzd", Vector3(0, 0, 0.081), 0.10, 0.004, 14)
	for j in 8:
		b.push(Transform3D(Basis(Vector3.BACK, TAU * j / 8.0), Vector3.ZERO))
		b.quad("m.brzd", Vector3(-0.012, 0.175, 0.0515), Vector3(0.012, 0.175, 0.0515), Vector3(0.012, 0.245, 0.0515), Vector3(-0.012, 0.245, 0.0515), Vector3.BACK)
		b.pop()


## y: the top of its slabs. o: band (its height, 0.92; 0 for a poor wall), key ("o.brush"), boss (metres between two of them, 0: none), cope ("m.gran"), s0, s1, back (it is seen from behind: how thick)
static func parapet(k: Kit, run: Variant, y: float, o := {}) -> void:
	_bits(k)
	if o.has("gaps"):
		var from: float = o.get("s0", 0.0)
		for g: Vector2 in o["gaps"]:
			parapet(k, run, y, _less(o, from, g.x))
			from = g.y
		parapet(k, run, y, _less(o, from, o.get("s1", run.L)))
		return
	if run is Slope:
		run.full = true
	_parapet(k, run, y, o)
	if run is Slope:
		run.full = false


static func _less(o: Dictionary, s0: float, s1: float) -> Dictionary:
	var q := o.duplicate()
	q.erase("gaps")
	q["s0"] = s0
	q["s1"] = s1
	return q


static func _parapet(k: Kit, run: Variant, y: float, o: Dictionary) -> void:
	var bh: float = o.get("band", 0.92)
	var s0: float = o.get("s0", 0.0)
	var s1: float = o.get("s1", run.L)
	var cope: String = o.get("cope", "m.gran")
	var t: float = o.get("back", 0.0)
	P.mould(k, cope, run, y - 0.30, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.20, 0.03), Vector2(0.20, 0.03), Vector2(0.20, 0.10), Vector2(0.20, 0.10), Vector2(-0.10 - t * 0.5, 0.30)]), [], s0, s1)
	if t > 0.0:
		for q: Array in [[-0.10 - t * 0.5, 0.0, -t - 0.10, -0.18], [-t - 0.10, -0.18, -t - 0.10, -0.30], [-t - 0.10, -0.30, -t, -0.30]]:
			var a0: Vector3 = run.p(s0, y + float(q[1]), -float(q[0]))
			var a1: Vector3 = run.p(s1, y + float(q[1]), -float(q[0]))
			var b0: Vector3 = run.p(s0, y + float(q[3]), -float(q[2]))
			var b1: Vector3 = run.p(s1, y + float(q[3]), -float(q[2]))
			var nn := (a1 - a0).cross(b0 - a0).normalized()
			if run is Slope:
				k.quad(cope, a0, a1, b1, b0, nn if nn.dot(Vector3.UP - run.n(s0)) > 0.0 else -nn)
	if bh <= 0.0:
		return
	var y1 := y - 0.30
	var y0 := y1 - 0.18 - bh - 0.18
	if run is Slope:
		var n := maxi(1, roundi((s1 - s0) / 2.5))
		for i in n:
			var s := lerpf(s0, s1, (i + 0.5) / n)
			for yy: float in [y1 - 0.09, y0 + 0.09]:
				var x: Transform3D = run.on(s, yy)
				k.put("of_ends", Transform3D(x.basis.scaled_local(Vector3((s1 - s0) / n / 2.5, 1, 1)), x.origin))
	else:
		var n := maxi(1, roundi((s1 - s0) / 0.42))
		if not k.has_part("of_end"):
			k.part("of_end").bx("m.mold", -0.06, -0.055, -0.02, 0.06, 0.055, 0.13, 0.0, "n")
		for i in n:
			for yy: float in [y1 - 0.09, y0 + 0.09]:
				k.put("of_end", run.on(lerpf(s0, s1, (i + 0.5) / n), yy))
	P.strip(k, "o.black", run, y1 - 0.18, y1, 0.012, [], s0, s1)
	P.strip(k, "o.black", run, y0, y0 + 0.18, 0.012, [], s0, s1)
	P.strip(k, o.get("key", "o.brush"), run, y0 + 0.18, y1 - 0.18, 0.06, [], s0, s1)
	P.mould(k, cope, run, y0 - 0.09, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.13, 0.02), Vector2(0.13, 0.02), Vector2(0.13, 0.09), Vector2(0.13, 0.09), Vector2(0.0, 0.10)]), [], s0, s1)
	P.mould(k, cope, run, y1 - 0.20, PackedVector2Array([Vector2(0.05, 0.0), Vector2(0.10, 0.0), Vector2(0.10, 0.0), Vector2(0.10, 0.035), Vector2(0.10, 0.035), Vector2(0.05, 0.035)]), [], s0, s1)
	var each: float = o.get("boss", 4.0)
	if each > 0.0:
		var n := maxi(1, roundi((s1 - s0) / each))
		for i in n:
			k.put("of_boss", run.on(lerpf(s0, s1, (i + 0.5) / n), y0 + 0.18 + bh * 0.5, -0.06))


## A house. poly: its outline at the TOP of its walls, clockwise as one looks down on it with north up (so each side runs left to right for whoever stands before it). o:
##   key "o.lime", lean 0.07, band / boss / cope / brush (parapet; "bare": none at all), t (how deep its openings can be, 0.4)
##   roof ("o.roof"; "" for none), sink (how far the roof lies below the slabs, 0.9), hole [x0, z0, x1, z1] (a court in it), skip [sides without a wall]
##   ops {side: [openings]}, gaps {side: [Vector2 of s]} (where the parapet has a way through)
##   rows [[side or -1 for all, y, size, metres apart, share lit, from, to]]   (from, to: metres in from either end)
## Returns its runs, one to a side.
static func block(k: Kit, poly: PackedVector2Array, y0: float, y1: float, o := {}) -> Array:
	var lean: float = o.get("lean", 0.07)
	var key: String = o.get("key", "o.lime")
	var roof: String = o.get("roof", "o.roof")
	var sink: float = o.get("sink", 0.9)
	var skip: Array = o.get("skip", [])
	var n := poly.size()
	var h := y1 - y0
	var runs: Array = []
	var foot := PackedVector2Array()
	var out: Array[Vector2] = []
	for j in n:
		var e := (poly[(j + 1) % n] - poly[j]).normalized()
		out.append(Vector2(-e.y, e.x))
	for j in n:      # the corner where two walls that lean meet, at their foot
		var a := out[(j + n - 1) % n]
		var b := out[j]
		foot.append(poly[j] + (a + b) / maxf(0.2, 1.0 + a.dot(b)) * lean * h)
	for j in n:
		var a := foot[j]
		var b := foot[(j + 1) % n]
		var e := (b - a).normalized()
		var run := Slope.new(a, b, y0, lean, (poly[j] - a).dot(e) / h, (b - poly[(j + 1) % n]).dot(e) / h)
		runs.append(run)
		if j in skip:
			continue
		M.wall(k, key, run, o.get("t", 0.4), y0, y1 - (0.0 if o.has("bare") else 0.25), (o.get("ops", {}) as Dictionary).get(j, []), {"solid": false, "revkey": o.get("rev", key), "sillkey": "m.gran"})
		if o.has("bare"):
			continue
		var pp := {"band": o.get("band", 0.92), "boss": o.get("boss", 4.0), "cope": o.get("cope", "m.gran"), "back": 0.5, "key": o.get("brush", "o.brush")}
		var gaps: Array = (o.get("gaps", {}) as Dictionary).get(j, [])
		if not gaps.is_empty():
			pp["gaps"] = gaps
		parapet(k, run, y1, pp)
		if roof != "":      # the parapet's back, seen from its own roof
			run.full = true
			k.quad(key, run.p(0.0, y1 - sink, 0.5), run.p(run.L, y1 - sink, 0.5), run.p(run.L, y1 - 0.2, 0.5), run.p(0.0, y1 - 0.2, 0.5), -run.m)
			run.full = false
	for r: Array in o.get("rows", []):
		for j in n:
			if (int(r[0]) >= 0 and int(r[0]) != j) or j in skip:
				continue
			var run: Slope = runs[j]
			var from: float = r[5] if r.size() > 5 else 1.6
			var to: float = r[6] if r.size() > 6 else from
			if run.L - from - to > 1.0:
				windows(k, run, r[1], r[2], from, run.L - to, r[3], 17 * j + int(float(r[1]) * 3.0), r[4] if r.size() > 4 else 0.6)
	if roof != "":
		var y := y1 - sink
		if not o.has("hole"):
			k.flat(roof, poly, y)
		else:
			var g: Array = o["hole"]
			var x0 := INF
			var x1 := -INF
			var z0 := INF
			var z1 := -INF
			for q in poly:
				x0 = minf(x0, q.x)
				x1 = maxf(x1, q.x)
				z0 = minf(z0, q.y)
				z1 = maxf(z1, q.y)
			for q: Array in [[x0, z0, x1, g[1]], [x0, g[3], x1, z1], [x0, g[1], g[0], g[3]], [g[2], g[1], x1, g[3]]]:
				if float(q[2]) - float(q[0]) > 0.02 and float(q[3]) - float(q[1]) > 0.02:
					k.flat(roof, box(q[0], q[1], q[2], q[3]), y)
	return runs


static func box(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	# (clockwise from above, north up: its first side is the north one, from east to west as it runs for whoever stands before it)
	return PackedVector2Array([Vector2(x1, z0), Vector2(x0, z0), Vector2(x0, z1), Vector2(x1, z1)])


# ------------------------------------------------------------------ cones
## prof: [(r, y)] from the eaves to the tip; every course is a step of scales. o: key "o.cone", course 0.55, ribs (how many, 0), rib (thick, 0.09), seg 96, vents [[y, how many, turn]]
static func cone(k: Kit, c: Vector2, prof: PackedVector2Array, o := {}) -> void:
	var key: String = o.get("key", "o.cone")
	var each: float = o.get("course", 0.55)
	var out := PackedVector2Array()
	for i in prof.size() - 1:
		var a := prof[i]
		var b := prof[i + 1]
		var n := maxi(1, roundi(a.distance_to(b) / each))
		var nn := Vector2(b.y - a.y, -(b.x - a.x)).normalized()
		for j in n:
			var p := a.lerp(b, float(j) / n)
			var q := a.lerp(b, float(j + 1) / n)
			out.append_array([p + nn * 0.075, p + nn * 0.075, q + nn * 0.015, q + nn * 0.015])
	k.lathe_at(key, c, out, o.get("seg", 96))
	var ribs: int = o.get("ribs", 0)
	if ribs > 0:
		var nm := "of_rib_%d_%d" % [int(c.x * 10.0), int(c.y * 10.0)]
		var q := k.part(nm, 0.0)
		var pts := PackedVector3Array()
		for p in prof:
			pts.append(Vector3(0, p.y + 0.05, -p.x - 0.05))
		q.tube(o.get("ribkey", "o.terra"), pts, o.get("rib", 0.10), 7, true)
		for j in ribs:
			k.put(nm, Transform3D(Basis(Vector3.UP, -TAU * j / ribs), Vector3(c.x, 0, c.y)))
	for v: Array in o.get("vents", []):
		var r := 0.0
		var sl := 1.0
		for i in prof.size() - 1:
			if float(v[0]) >= prof[i].y and float(v[0]) <= prof[i + 1].y:
				var t := inverse_lerp(prof[i].y, prof[i + 1].y, float(v[0]))
				r = lerpf(prof[i].x, prof[i + 1].x, t)
				sl = (prof[i].x - prof[i + 1].x) / maxf(0.05, prof[i + 1].y - prof[i].y)
		var nm := dormer(k, sl)
		for j in int(v[1]):
			var a := TAU * (j + float(v[2])) / int(v[1])
			k.put(nm, Transform3D(Basis(Vector3.UP, -a + PI), Vector3(c.x + sin(a) * r, v[0], c.y - cos(a) * r)))


## a little parabolic dormer on a slope that goes back `sl` metres for each it rises: air for the timbers, and doves
static func dormer(k: Kit, sl: float) -> String:
	var nm := "of_dorm_%d" % int(sl * 20.0)
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 0.0)
	var n := 10
	var f := PackedVector3Array()
	var b := PackedVector3Array()
	var g := PackedVector3Array()
	for i in n + 1:
		var u := -1.0 + 2.0 * i / n
		var y := 1.05 * (1.0 - u * u)
		f.append(Vector3(u * 0.52, y, 0.30))
		g.append(Vector3(u * 0.40, y * 0.84, 0.30))
		b.append(Vector3(u * 0.52, y, -sl * y - 0.1))
	q.sheet("o.terra", [f, b], false, 1.0, true)
	q.sheet("o.terra", [g, f], false, 1.0, true)
	q.face("o.black", _shift(g, -0.12), Vector3.BACK)
	q.bx("o.terra", -0.58, -0.10, -0.2, 0.58, 0.02, 0.42, 0.0, "")
	return nm


static func _shift(p: PackedVector3Array, d: float) -> PackedVector3Array:
	var o := PackedVector3Array()
	for q in p:
		o.append(q + Vector3(0, 0, d))
	return o


# ------------------------------------------------------------------ tiled roofs
## four slopes between a rectangle at y0 and a smaller one at y1 (which may be a line, or a point)
static func slopes(k: Kit, key: String, r0: Array, y0: float, r1: Array, y1: float) -> void:
	var a: Array = [Vector3(r0[2], y0, r0[1]), Vector3(r0[0], y0, r0[1]), Vector3(r0[0], y0, r0[3]), Vector3(r0[2], y0, r0[3])]
	var b: Array = [Vector3(r1[2], y1, r1[1]), Vector3(r1[0], y1, r1[1]), Vector3(r1[0], y1, r1[3]), Vector3(r1[2], y1, r1[3])]
	for j in 4:
		var p: Vector3 = a[j]
		var q: Vector3 = a[(j + 1) % 4]
		var r: Vector3 = b[(j + 1) % 4]
		var s: Vector3 = b[j]
		var e := (q - p).normalized()
		var up := (s - p) - e * (s - p).dot(e)
		if up.length() < 0.01:
			continue
		var n := e.cross(up).normalized()
		if n.y < 0.0:
			n = -n
		var l := up.length()
		M.q4(k, key, [p, q, r, s], [n, n, n, n], [Vector2(0, 0), Vector2(p.distance_to(q), 0), Vector2((r - p).dot(e), -l), Vector2((s - p).dot(e), -l)])


## A hipped roof over walls that end at x0..x1, z0..z1, y; h: how high. o: over (how far its eaves come out, 0.9), key ("m.tile"), steps (it goes up in so many, each with a band of
## little lights between: 1), fin (a finial at either end of the ridge: how tall, 1.6)
static func hip(k: Kit, x0: float, z0: float, x1: float, z1: float, y: float, h: float, o := {}) -> float:
	var ov: float = o.get("over", 0.9)
	var key: String = o.get("key", "m.tile")
	var steps: int = o.get("steps", 1)
	var band: float = o.get("lights", 1.1)
	var half := minf(x1 - x0, z1 - z0) * 0.5
	var cx := (x0 + x1) * 0.5
	var cz := (z0 + z1) * 0.5
	var yy := y
	if not k.has_part("of_raft"):
		k.part("of_raft").bx("m.beamd", -0.06, -0.16, -0.95, 0.06, 0.0, 0.0, 0.0, "bn")
	for q in steps:
		var a := half * (1.0 - float(q) / steps) + (ov if q == 0 else ov * 0.75)      # half its breadth at the eaves, and at its head
		var b := half * (1.0 - float(q + 1) / steps)
		var lx := (x1 - x0) * 0.5 - half
		var lz := (z1 - z0) * 0.5 - half
		var r0 := [cx - lx - a, cz - lz - a, cx + lx + a, cz + lz + a]
		var r1 := [cx - lx - b, cz - lz - b, cx + lx + b, cz + lz + b]
		var y1 := yy + h / steps
		slopes(k, key, r0, yy, r1, y1)
		# its edge: boards, the ends of rafters, and its underside
		var c := box(r0[0], r0[1], r0[2], r0[3])
		for j in 4:
			var p := c[j]
			var s := c[(j + 1) % 4]
			var e := (s - p).normalized()
			var m := Vector2(-e.y, e.x)
			k.quad("m.beamd", Vector3(p.x, yy - 0.14, p.y), Vector3(s.x, yy - 0.14, s.y), Vector3(s.x, yy, s.y), Vector3(p.x, yy, p.y), Vector3(m.x, 0, m.y))
			k.quad("m.beamd", Vector3(p.x, yy - 0.14, p.y), Vector3(s.x, yy - 0.14, s.y), Vector3(s.x - m.x * 1.5, yy - 0.05, s.y - m.y * 1.5), Vector3(p.x - m.x * 1.5, yy - 0.05, p.y - m.y * 1.5), Vector3.DOWN)
			var n := roundi(p.distance_to(s) / 0.55)
			for i in n:
				var t := p.lerp(s, (i + 0.5) / n)
				k.put("of_raft", Transform3D(Basis(Vector3(e.x, 0, e.y), Vector3.UP, Vector3(m.x, 0, m.y)), Vector3(t.x, yy - 0.12, t.y)))
		# its hips
		for j in 4:
			var f0: Vector2 = c[j]
			var c1 := box(r1[0], r1[1], r1[2], r1[3])
			k.tube("o.terra", PackedVector3Array([Vector3(f0.x, yy + 0.06, f0.y), Vector3(c1[j].x, y1 + 0.10, c1[j].y)]), 0.13, 6, true)
		yy = y1
		if q < steps - 1:      # lights, all round
			var g := [r1[0], r1[1], r1[2], r1[3]]
			for run: Slope in rect_runs(g[0], g[1], g[2], g[3], yy - 0.3):
				M.wall(k, "o.saff", run, 0.1, yy - 0.3, yy + band, [], {"solid": false})
				windows_small(k, run, yy + 0.22, band - 0.5)
			yy += band
		else:
			k.tube("o.terra", PackedVector3Array([Vector3(r1[0], yy + 0.12, r1[1]), Vector3(r1[2], yy + 0.12, r1[3])]) if absf(r1[2] - r1[0]) + absf(r1[3] - r1[1]) > 0.05 else PackedVector3Array([Vector3(cx - 0.2, yy, cz), Vector3(cx + 0.2, yy, cz)]), 0.17, 8, true)
			var fin: float = o.get("fin", 1.6)
			if fin > 0.0:
				if absf(r1[2] - r1[0]) + absf(r1[3] - r1[1]) > 1.5:
					k.put(finial(k, fin), k.at(Vector3(r1[0], yy + 0.1, r1[1])))
					k.put(finial(k, fin), k.at(Vector3(r1[2], yy + 0.1, r1[3])))
				else:
					k.put(finial(k, fin), k.at(Vector3(cx, yy + 0.05, cz)))
	return yy


static func rect_runs(x0: float, z0: float, x1: float, z1: float, y0: float, lean := 0.0) -> Array:
	var c := box(x0, z0, x1, z1)
	var out: Array = []
	for j in 4:
		if c[j].distance_to(c[(j + 1) % 4]) > 0.05:
			out.append(Slope.new(c[j], c[(j + 1) % 4], y0, lean))
	return out


## a band of small lights, one beside the other
static func windows_small(k: Kit, run: Slope, y: float, h: float) -> void:
	var n := maxi(1, roundi(run.L / 0.62))
	P.strip(k, "o.pane", run, y, y + h, 0.012)
	if not k.has_part("of_mull"):
		k.part("of_mull").bx("m.beamd", -0.05, 0.0, 0.0, 0.05, 1.0, 0.09, 0.0, "bnt")
	for i in n + 1:
		var x: Transform3D = run.on(run.L * i / n, y)
		k.put("of_mull", Transform3D(x.basis.scaled_local(Vector3(1, h, 1)), x.origin))


# ------------------------------------------------------------------ what stands on roofs
## the house's finial: an hourglass of brass between four rods, on a foot of terracotta (h: how tall)
static func finial(k: Kit, h: float, big := false) -> String:
	var nm := "of_fin%d" % int(h * 10.0)
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 0.0)
	var g := "m.gilt"
	q.lathe("o.terra", PackedVector2Array([Vector2(0.34 * h, 0), Vector2(0.30 * h, 0.05 * h), Vector2(0.16 * h, 0.10 * h), Vector2(0.13 * h, 0.16 * h)]), 24)
	q.lathe(g, PackedVector2Array([Vector2(0.17 * h, 0.16 * h), Vector2(0.17 * h, 0.16 * h), Vector2(0.17 * h, 0.19 * h), Vector2(0.17 * h, 0.19 * h), Vector2(0.0, 0.195 * h)]), 24)
	var p := PackedVector2Array()
	for i in 21:
		var u := -1.0 + i / 10.0
		p.append(Vector2(h * (0.016 + 0.094 * pow(absf(sin(u * PI * 0.5)), 1.2) * (1.0 - pow(absf(u), 9.0) * 0.55)), h * (0.45 + 0.245 * u)))
	q.lathe(g, p, 24)
	for j in 4:
		var a := TAU * (j + 0.5) / 4.0
		q.tube(g, PackedVector3Array([Vector3(sin(a) * 0.145 * h, 0.19 * h, cos(a) * 0.145 * h), Vector3(sin(a) * 0.145 * h, 0.71 * h, cos(a) * 0.145 * h)]), 0.011 * h, 6)
	q.lathe(g, PackedVector2Array([Vector2(0.0, 0.70 * h), Vector2(0.17 * h, 0.70 * h), Vector2(0.17 * h, 0.70 * h), Vector2(0.17 * h, 0.73 * h), Vector2(0.17 * h, 0.73 * h), Vector2(0.045 * h, 0.78 * h), Vector2(0.02 * h, 0.86 * h), Vector2(0.030 * h, 0.89 * h), Vector2(0.0, 1.0 * h)]), 24)
	return nm
